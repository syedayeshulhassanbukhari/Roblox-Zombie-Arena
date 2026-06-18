--[[
	WeaponManager (ModuleScript)
	Handles weapon equipping and attack processing.
	
	The starting weapon (sword) comes from StarterPack — we do NOT create it here.
	We only handle server-side damage when the client fires the "AttackZombie" event.
	
	Attack flow:
	  1. Client activates tool → fires "AttackZombie" RemoteEvent
	  2. Server validates cooldown and finds nearest zombie in range
	  3. Server applies damage (with upgrade multiplier) and awards coins on kill
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterPack = game:GetService("StarterPack")

local WeaponManager = {}
local WeaponsConfig = require(game.ReplicatedStorage.Shared.Config.Weapons)
local ZombiesConfig = require(game.ReplicatedStorage.Shared.Config.Zombies)

local lastAttackTimes = {}
local activeAttackWindows = {}
local swingHitCache = {}
local collisionHookedTools = {}
local playerToolHooked = {}
local ATTACK_WINDOW_DURATION = 0.6
local CoinManager = nil
local RewardManager = nil
local ShopManager = nil

-- Map any StarterPack sword tool to use "Wooden Bat" stats
-- The sword in StarterPack serves as the starting weapon
local starterToolName = nil -- Will be detected at runtime

function WeaponManager.Init(coinManager, rewardManager, shopManager)
	CoinManager = coinManager
	RewardManager = rewardManager
	ShopManager = shopManager

	-- Detect the starter tool name from StarterPack
	for _, child in ipairs(StarterPack:GetChildren()) do
		if child:IsA("Tool") then
			starterToolName = child.Name
			print("[WeaponManager] Detected StarterPack weapon: " .. starterToolName)
			break
		end
	end

	-- Disable any built-in damage scripts in the StarterPack sword
	-- and hook the tool handle for collision damage.
	for _, child in ipairs(StarterPack:GetChildren()) do
		if child:IsA("Tool") then
			WeaponManager.DisableBuiltInScripts(child)
			WeaponManager.SetupToolCollision(child)
		end
	end

	-- Listen for attack events from clients
	local attackEvent = game.ReplicatedStorage:FindFirstChild("AttackZombie")
	if attackEvent then
		attackEvent.OnServerEvent:Connect(function(player)
			WeaponManager.ProcessAttack(player)
		end)
	end
end

-- Disable built-in sword scripts so they don't interfere with our damage system
function WeaponManager.DisableBuiltInScripts(tool)
	for _, desc in ipairs(tool:GetDescendants()) do
		if desc:IsA("Script") and desc.Name ~= "Animate" then
			desc.Enabled = false
		end
	end
end

function WeaponManager.IsZombieModel(model)
	local zombieFolder = Workspace:FindFirstChild("Zombies")
	return zombieFolder and model and model:IsDescendantOf(zombieFolder)
end

function WeaponManager.ApplyDamage(player, zombieModel, weaponData)
	if not player or not zombieModel or not weaponData then
		return
	end

	local zHum = zombieModel:FindFirstChild("Humanoid") :: Humanoid?
	if not zHum or zHum.Health <= 0 then
		return
	end

	local damageMultiplier = 1
	if ShopManager then
		damageMultiplier = ShopManager.GetDamageMultiplier(player)
	end
	local finalDamage = math.floor(weaponData.Damage * damageMultiplier)
	zHum:TakeDamage(finalDamage)
	print("[WeaponManager] " .. player.Name .. " hit " .. zombieModel.Name .. " for " .. finalDamage .. " damage!")

	if zHum.Health <= 0 and RewardManager then
		RewardManager.AwardKillReward(player, zombieModel.Name)
	end

	local hitEvent = game.ReplicatedStorage:FindFirstChild("HitFeedback")
	if hitEvent then
		hitEvent:FireClient(player, zombieModel.Name, finalDamage)
	end
end

function WeaponManager.StartAttackWindow(player, weaponData)
	if not player or not weaponData then
		return
	end
	activeAttackWindows[player.UserId] = true
	swingHitCache[player.UserId] = {}

	task.delay(ATTACK_WINDOW_DURATION, function()
		activeAttackWindows[player.UserId] = nil
		swingHitCache[player.UserId] = nil
	end)
end

function WeaponManager.FindZombieFromHit(hit)
	local root = hit
	while root and root.Parent do
		if root:IsA("Model") and root:FindFirstChild("Humanoid") then
			local zombieFolder = Workspace:FindFirstChild("Zombies")
			if zombieFolder and root:IsDescendantOf(zombieFolder) then
				return root
			end
		end
		root = root.Parent
	end
	return nil
end

function WeaponManager.OnToolHandleTouched(tool, hit)
	if not tool or not hit or not tool.Parent or not tool.Parent:IsA("Model") then
		return
	end

	local player = Players:GetPlayerFromCharacter(tool.Parent)
	if not player then
		return
	end

	if not activeAttackWindows[player.UserId] then
		return
	end

	local weaponData = WeaponManager.GetEquippedWeaponData(player)
	if not weaponData or weaponData.Range > 20 then
		return
	end

	local zombieModel = WeaponManager.FindZombieFromHit(hit)
	if not zombieModel then
		return
	end

	local zHum = zombieModel:FindFirstChild("Humanoid") :: Humanoid?
	if not zHum or zHum.Health <= 0 then
		return
	end

	local playerCache = swingHitCache[player.UserId]
	if playerCache and playerCache[zombieModel] then
		return
	end
	if playerCache then
		playerCache[zombieModel] = true
	end

	WeaponManager.ApplyDamage(player, zombieModel, weaponData)
end

function WeaponManager.SetupToolCollision(tool)
	if collisionHookedTools[tool] then
		return
	end

	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then
		return
	end

	handle.CanTouch = true
	collisionHookedTools[tool] = true
	handle.Touched:Connect(function(hit)
		WeaponManager.OnToolHandleTouched(tool, hit)
	end)
end

function WeaponManager.GetEquippedWeaponData(player)
	local character = player.Character
	if not character then return nil end

	-- Check what tool is currently equipped
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			-- Check if it matches a config entry directly
			local config = WeaponsConfig[child.Name]
			if config then
				return config
			end
			-- If it's the StarterPack sword, use Wooden Bat stats
			if starterToolName and child.Name == starterToolName then
				return WeaponsConfig["Wooden Bat"]
			end
			-- Fallback: treat any unknown tool as Wooden Bat
			return WeaponsConfig["Wooden Bat"]
		end
	end

	return nil
end

function WeaponManager.ProcessAttack(player)
	local character = player.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then return end

	local weaponData = WeaponManager.GetEquippedWeaponData(player)
	if not weaponData then return end

	-- Cooldown check
	local currentTime = os.clock()
	local lastAttack = lastAttackTimes[player.UserId] or 0
	if currentTime - lastAttack < weaponData.AttackCooldown then
		return
	end
	lastAttackTimes[player.UserId] = currentTime

	-- Start a short attack window; hits are processed when the tool actually touches a zombie.
	WeaponManager.StartAttackWindow(player, weaponData)
	print("[WeaponManager] " .. player.Name .. " started attack with " .. weaponData.Name)
end

-- GiveAllOwnedWeapons: The starter sword comes from StarterPack automatically.
-- This function only gives ADDITIONAL purchased weapons.
function WeaponManager.HookPlayerTools(player)
	if not player or playerToolHooked[player.UserId] then
		return
	end
	playerToolHooked[player.UserId] = true

	player.Backpack.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			WeaponManager.DisableBuiltInScripts(child)
			WeaponManager.SetupToolCollision(child)
		end
	end)

	player.CharacterAdded:Connect(function(character)
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then
				WeaponManager.DisableBuiltInScripts(child)
				WeaponManager.SetupToolCollision(child)
			end
		end
		character.ChildAdded:Connect(function(child)
			if child:IsA("Tool") then
				WeaponManager.DisableBuiltInScripts(child)
				WeaponManager.SetupToolCollision(child)
			end
		end)
	end)
end

function WeaponManager.GiveAllOwnedWeapons(player)
	if not CoinManager then return end

	WeaponManager.HookPlayerTools(player)

	-- Give any purchased weapons (not the starter — StarterPack handles that)
	for weaponName, _ in pairs(WeaponsConfig) do
		if weaponName ~= "Wooden Bat" and CoinManager.HasWeapon(player, weaponName) then
			WeaponManager.GiveWeapon(player, weaponName)
		end
	end

	-- Also disable built-in scripts and hook handles on any existing tools
	task.defer(function()
		task.wait(0.5) -- Wait for StarterPack to clone into backpack
		for _, item in ipairs(player.Backpack:GetChildren()) do
			if item:IsA("Tool") then
				WeaponManager.DisableBuiltInScripts(item)
				WeaponManager.SetupToolCollision(item)
			end
		end
		if player.Character then
			for _, item in ipairs(player.Character:GetChildren()) do
				if item:IsA("Tool") then
					WeaponManager.DisableBuiltInScripts(item)
					WeaponManager.SetupToolCollision(item)
				end
			end
		end
	end)
end

function WeaponManager.GiveWeapon(player, weaponName)
	local weaponData = WeaponsConfig[weaponName]
	if not weaponData then return end

	-- Remove existing tools with the same name
	for _, item in ipairs(player.Backpack:GetChildren()) do
		if item:IsA("Tool") and item.Name == weaponName then
			item:Destroy()
		end
	end
	if player.Character then
		for _, item in ipairs(player.Character:GetChildren()) do
			if item:IsA("Tool") and item.Name == weaponName then
				item:Destroy()
			end
		end
	end

	local tool = Instance.new("Tool")
	tool.Name = weaponData.Name
	tool.RequiresHandle = true

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.CanCollide = false
	handle.CanTouch = true
	handle.Massless = true

	if weaponName == "Baseball Bat" then
		handle.Size = Vector3.new(0.5, 3.5, 0.5)
		handle.BrickColor = BrickColor.new("Bright red")
		handle.Material = Enum.Material.Wood
	elseif weaponName == "Iron Sword" then
		handle.Size = Vector3.new(0.3, 4, 0.3)
		handle.BrickColor = BrickColor.new("Ghost grey")
		handle.Material = Enum.Material.Metal
	elseif weaponName == "Assault Rifle" then
		handle.Size = Vector3.new(0.4, 0.5, 2.5)
		handle.BrickColor = BrickColor.new("Dark stone grey")
		handle.Material = Enum.Material.Metal
	end

	handle.Parent = tool
	WeaponManager.SetupToolCollision(tool)
	tool.Parent = player.Backpack
end

return WeaponManager
