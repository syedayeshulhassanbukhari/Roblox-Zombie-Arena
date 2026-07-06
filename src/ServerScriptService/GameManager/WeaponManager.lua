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
local ServerStorage = game:GetService("ServerStorage")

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
local starterSwordName = nil
local shopToolsFolder = nil

local function isConfiguredShopTool(toolName)
	for _, config in pairs(WeaponsConfig) do
		if config.StarterToolName == toolName then
			return true
		end
	end
	return false
end

local function setupShopTools()
	shopToolsFolder = ServerStorage:FindFirstChild("ShopTools")
	if not shopToolsFolder then
		shopToolsFolder = Instance.new("Folder")
		shopToolsFolder.Name = "ShopTools"
		shopToolsFolder.Parent = ServerStorage
	end

	for _, config in pairs(WeaponsConfig) do
		if config.StarterToolName then
			local tool = StarterPack:FindFirstChild(config.StarterToolName)
				or shopToolsFolder:FindFirstChild(config.StarterToolName)
			if tool and tool:IsA("Tool") and tool.Parent ~= shopToolsFolder then
				tool.Parent = shopToolsFolder
			end
		end
	end
end

function WeaponManager.Init(coinManager, rewardManager, shopManager)
	CoinManager = coinManager
	RewardManager = rewardManager
	ShopManager = shopManager

	setupShopTools()

	for _, child in ipairs(StarterPack:GetChildren()) do
		if child:IsA("Tool") and not WeaponsConfig[child.Name] and not isConfiguredShopTool(child.Name) then
			if not starterSwordName then
				starterSwordName = child.Name
				print("[WeaponManager] Detected StarterPack sword tool: " .. starterSwordName)
			end
		end
	end

	-- Disable any built-in damage scripts in the StarterPack tools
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
		attackEvent.OnServerEvent:Connect(function(player, toolName)
			WeaponManager.ProcessAttack(player, toolName)
		end)
	end
end

-- Disable built-in sword scripts so they don't interfere with our damage system
local function isMeleeTool(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end

	local config = WeaponsConfig[tool.Name]
	if config then
		return config.Range and config.Range <= 20
	end

	return starterSwordName and tool.Name == starterSwordName
end

function WeaponManager.DisableBuiltInScripts(tool)
	if not isMeleeTool(tool) then
		return
	end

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

	local zHum = zombieModel:FindFirstChildOfClass("Humanoid") :: Humanoid?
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

	-- Update boss health bar when a boss zombie is hit
	local isBoss = false
	for _, config in pairs(ZombiesConfig) do
		if config.Boss and config.Name == zombieModel.Name then
			isBoss = true
			break
		end
	end
	if isBoss then
		local bossHealthEvent = game.ReplicatedStorage:FindFirstChild("BossHealthUpdate")
		if bossHealthEvent then
			bossHealthEvent:FireClient(player, math.max(zHum.Health, 0), zHum.MaxHealth)
		end
	end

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
		if root:IsA("Model") and root:FindFirstChildOfClass("Humanoid") then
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

	local zHum = zombieModel:FindFirstChildOfClass("Humanoid") :: Humanoid?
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

function WeaponManager.GetEquippedWeaponData(player, toolName)
	local character = player.Character
	if not character then return nil end

	-- If the client passed the tool name, prefer that.
	if toolName and WeaponsConfig[toolName] then
		return WeaponsConfig[toolName]
	end

	-- Check what tool is currently equipped
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			-- Check if it matches a config entry directly
			local config = WeaponsConfig[child.Name]
			if config then
				return config
			end
			-- If it's the detected StarterPack sword, use Wooden Bat stats
			if starterSwordName and child.Name == starterSwordName then
				return WeaponsConfig["Wooden Bat"]
			end
			-- Match purchased tools by display name or StarterPack source name
			for weaponName, config in pairs(WeaponsConfig) do
				if child.Name == config.Name or child.Name == config.StarterToolName then
					return config
				end
			end
			-- Fallback: treat any unknown tool as Wooden Bat
			return WeaponsConfig["Wooden Bat"]
		end
	end

	return nil
end

function WeaponManager.ProcessAttack(player, toolName)
	local character = player.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then return end

	local weaponData = WeaponManager.GetEquippedWeaponData(player, toolName)
	if not weaponData then return end

	-- Cooldown check
	local currentTime = os.clock()
	local lastAttack = lastAttackTimes[player.UserId] or 0
	if currentTime - lastAttack < weaponData.AttackCooldown then
		return
	end
	lastAttackTimes[player.UserId] = currentTime

	local hrp = character.HumanoidRootPart

	if weaponData.Range > 20 then
		-- Ranged weapons hit the nearest zombie in range immediately.
		local closestZombie = nil
		local closestDistance = weaponData.Range
		local zombiesFolder = Workspace:FindFirstChild("Zombies")
		if zombiesFolder then
			for _, zombie in ipairs(zombiesFolder:GetChildren()) do
				local zHrp = zombie:FindFirstChild("HumanoidRootPart") :: BasePart?
				local zHum = zombie:FindFirstChildOfClass("Humanoid") :: Humanoid?
				if zHrp and zHum and zHum.Health > 0 then
					local distance = (hrp.Position - zHrp.Position).Magnitude
					if distance <= closestDistance then
						closestDistance = distance
						closestZombie = zombie
					end
				end
			end
		end

		if closestZombie then
			WeaponManager.ApplyDamage(player, closestZombie, weaponData)
		else
			print("[WeaponManager] " .. player.Name .. " fired " .. weaponData.Name .. " but hit nothing.")
		end
		return
	end

	-- Melee weapons use a short attack window and damage on handle touch.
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
	for weaponName, weaponData in pairs(WeaponsConfig) do
		if weaponName ~= "Wooden Bat"
			and weaponData.Cost > 0
			and CoinManager.HasWeapon(player, weaponName)
		then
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

	for _, item in ipairs(player.Backpack:GetChildren()) do
		if item:IsA("Tool") and item.Name == weaponData.Name then
			item:Destroy()
		end
	end
	if player.Character then
		for _, item in ipairs(player.Character:GetChildren()) do
			if item:IsA("Tool") and item.Name == weaponData.Name then
				item:Destroy()
			end
		end
	end

	if weaponData.StarterToolName then
		local sourceTool = shopToolsFolder and shopToolsFolder:FindFirstChild(weaponData.StarterToolName)
		if not sourceTool then
			sourceTool = StarterPack:FindFirstChild(weaponData.StarterToolName)
		end
		if sourceTool and sourceTool:IsA("Tool") then
			local tool = sourceTool:Clone()
			tool.Name = weaponData.Name
			WeaponManager.DisableBuiltInScripts(tool)
			WeaponManager.SetupToolCollision(tool)
			tool.Parent = player.Backpack
			return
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
