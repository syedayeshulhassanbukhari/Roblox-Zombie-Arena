--[[
	WeaponController (Client ModuleScript)
	Detects tool activation, plays the sword attack animation,
	and fires the AttackZombie RemoteEvent to the server.
	
	The attack animation ID is stored in ReplicatedStorage.AttackAnimationId
	(set by AnimationManager on the server).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponController = {}

local player = Players.LocalPlayer
local attackEvent = nil
local attackAnimTrack = nil -- Cached AnimationTrack for the attack animation
local attackAnimId = ""
local WeaponsConfig = require(ReplicatedStorage.Shared.Config.Weapons)

-- Load or reload the attack animation for the current character
local function loadAttackAnimation()
	attackAnimTrack = nil

	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid?
	if not humanoid then return end

	-- Read the attack animation ID from the server-set StringValue
	local idValue = ReplicatedStorage:FindFirstChild("AttackAnimationId")
	if idValue and idValue.Value ~= "" then
		attackAnimId = idValue.Value
	end

	if attackAnimId == "" then return end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local animObj = Instance.new("Animation")
	animObj.AnimationId = attackAnimId

	local success, track = pcall(function()
		return animator:LoadAnimation(animObj)
	end)

	if success and track then
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = false
		attackAnimTrack = track
		print("[WeaponController] Attack animation loaded: " .. attackAnimId)
	end
end

-- Play the attack animation once per click
local function playAttackAnimation()
	if not attackAnimTrack then
		loadAttackAnimation()
	end
	if attackAnimTrack then
		if attackAnimTrack.IsPlaying then
			attackAnimTrack:Stop()
		end
		attackAnimTrack.TimePosition = 0
		attackAnimTrack:Play()
	end
end

function WeaponController.Init()
	attackEvent = ReplicatedStorage:WaitForChild("AttackZombie")

	-- Wait for the attack animation ID to be set by the server
	local idValue = ReplicatedStorage:WaitForChild("AttackAnimationId", 10)
	if idValue then
		attackAnimId = idValue.Value
		-- Re-load if the value changes later
		idValue.Changed:Connect(function(newVal)
			attackAnimId = newVal
			attackAnimTrack = nil -- Force reload on next attack
		end)
	end

	-- Reload attack animation when character respawns
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid", 10)
		task.wait(0.5) -- Wait for Animator to be created
		loadAttackAnimation()
		WeaponController.SetupCharacter(character)
	end)

	-- Setup for current character if already loaded
	if player.Character then
		task.defer(function()
			task.wait(0.5)
			loadAttackAnimation()
		end)
		WeaponController.SetupCharacter(player.Character)
	end

	-- Monitor backpack for new tools
	player.Backpack.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			WeaponController.HookTool(child)
		end
	end)

	-- Hook existing backpack tools
	for _, child in ipairs(player.Backpack:GetChildren()) do
		if child:IsA("Tool") then
			WeaponController.HookTool(child)
		end
	end
end

function WeaponController.SetupCharacter(character)
	-- Hook tools that get equipped onto the character
	character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			WeaponController.HookTool(child)
		end
	end)

	-- Hook already equipped tools
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			WeaponController.HookTool(child)
		end
	end
end

local hookedTools = {}

local function getWeaponConfig(tool)
	if not tool then
		return nil
	end

	local config = WeaponsConfig[tool.Name]
	if config then
		return config
	end

	for _, weaponConfig in pairs(WeaponsConfig) do
		if tool.Name == weaponConfig.StarterToolName then
			return weaponConfig
		end
	end

	return nil
end

local function isMeleeTool(tool)
	local config = getWeaponConfig(tool)
	if config then
		return config.Range <= 20
	end
	return true
end

function WeaponController.HookTool(tool)
	if hookedTools[tool] then return end
	hookedTools[tool] = true

	tool.Activated:Connect(function()
		-- Play the sword attack animation only for melee tools.
		if isMeleeTool(tool) then
			playAttackAnimation()
		end

		-- Fire the attack event to the server for damage processing
		if attackEvent then
			attackEvent:FireServer(tool.Name)
		end
	end)

	-- Clean up when tool is destroyed
	tool.Destroying:Connect(function()
		hookedTools[tool] = nil
	end)
end

return WeaponController
