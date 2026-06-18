--[[
	AnimationManager (ModuleScript)
	Discovers sword animations from StarterPack > "Sword Animations" folder
	and applies them to the player's character Animate script.
	
	Animation mapping:
	  "Sword Idle"    → idle
	  "Sword Idle1"   → idle (secondary)
	  "Sword Walk"    → walk
	  "Sword Run"     → run
	  "Sword Block"   → stored for future use
	  "Sword Slashes" → attack (sent to client via ReplicatedStorage)
]]

local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local StarterPack = game:GetService("StarterPack")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationManager = {}

-- Map folder model names to Animate script state names
local STATE_MAP = {
	["Sword Idle"]  = "idle",
	["Sword Idle1"] = "idle",
	["Sword Walk"]  = "walk",
	["Sword Run"]   = "run",
}

-- Discovered animation IDs grouped by state
-- e.g. { idle = {"rbxassetid://...", "rbxassetid://..."}, walk = {...} }
local discoveredAnimations = {}
local attackAnimationId = nil
local blockAnimationId = nil

function AnimationManager.Init()
	AnimationManager.DiscoverAnimations()

	-- Store the attack animation ID in ReplicatedStorage so the client can read it
	local attackIdValue = ReplicatedStorage:FindFirstChild("AttackAnimationId")
	if not attackIdValue then
		attackIdValue = Instance.new("StringValue")
		attackIdValue.Name = "AttackAnimationId"
		attackIdValue.Parent = ReplicatedStorage
	end
	attackIdValue.Value = attackAnimationId or ""

	print("[AnimationManager] Initialization complete.")
end

function AnimationManager.DiscoverAnimations()
	local folder = StarterPack:FindFirstChild("Sword Animations")
	if not folder then
		warn("[AnimationManager] 'Sword Animations' folder not found in StarterPack!")
		return
	end

	print("[AnimationManager] Found 'Sword Animations' folder. Discovering animations...")

	for _, model in ipairs(folder:GetChildren()) do
		local animId = AnimationManager.ExtractAnimationId(model)

		if animId then
			local stateName = STATE_MAP[model.Name]

			if stateName then
				-- It's a movement state animation (idle, walk, run)
				if not discoveredAnimations[stateName] then
					discoveredAnimations[stateName] = {}
				end
				table.insert(discoveredAnimations[stateName], animId)
				print("[AnimationManager] '" .. model.Name .. "' → " .. stateName .. " (" .. animId .. ")")

			elseif model.Name == "Sword Slashes" then
				attackAnimationId = animId
				print("[AnimationManager] '" .. model.Name .. "' → attack (" .. animId .. ")")

			elseif model.Name == "Sword Block" then
				blockAnimationId = animId
				print("[AnimationManager] '" .. model.Name .. "' → block (" .. animId .. ")")
			end
		else
			warn("[AnimationManager] Could not extract animation from: " .. model.Name)
		end
	end

	print("[AnimationManager] Discovered " .. AnimationManager.CountAnimations() .. " animations total.")
end

-- Extract an animation ID from a model's AnimSaves or Animation objects
function AnimationManager.ExtractAnimationId(model)
	-- Method 1: Look for Animation objects with a valid AnimationId
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("Animation") and desc.AnimationId ~= "" then
			return desc.AnimationId
		end
	end

	-- Method 2: Look for KeyframeSequences and register them to get a usable ID
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("KeyframeSequence") then
			local success, id = pcall(function()
				return KeyframeSequenceProvider:RegisterKeyframeSequence(desc)
			end)
			if success and id then
				return id
			end
		end
	end

	return nil
end

-- Apply the discovered animations to a player's character Animate script
function AnimationManager.ApplyToCharacter(character)
	-- Wait for the Animate script to be added by Roblox
	local animate = character:WaitForChild("Animate", 10)
	if not animate then
		warn("[AnimationManager] Animate script not found on " .. character.Name)
		return
	end

	-- Small delay to let the default Animate script initialize first
	task.wait(0.2)

	for stateName, animIds in pairs(discoveredAnimations) do
		local stateValue = animate:FindFirstChild(stateName)

		if stateValue then
			-- Remove all existing Animation children under this state
			for _, child in ipairs(stateValue:GetChildren()) do
				if child:IsA("Animation") then
					child:Destroy()
				end
			end

			-- Add our sword animations
			for i, id in ipairs(animIds) do
				local anim = Instance.new("Animation")
				anim.Name = stateName .. "Anim" .. tostring(i)
				anim.AnimationId = id
				anim.Parent = stateValue

				-- Set weight for multiple animations in the same state
				-- (e.g. two idle variants)
				local weight = Instance.new("NumberValue")
				weight.Name = "Weight"
				weight.Value = 10
				weight.Parent = anim
			end

			print("[AnimationManager] Applied " .. #animIds .. " animation(s) to '" .. stateName .. "' state.")
		else
			-- Create the state if it doesn't exist
			local newState = Instance.new("StringValue")
			newState.Name = stateName
			newState.Parent = animate

			for i, id in ipairs(animIds) do
				local anim = Instance.new("Animation")
				anim.Name = stateName .. "Anim" .. tostring(i)
				anim.AnimationId = id
				anim.Parent = newState

				local weight = Instance.new("NumberValue")
				weight.Name = "Weight"
				weight.Value = 10
				weight.Parent = anim
			end

			print("[AnimationManager] Created and applied '" .. stateName .. "' state.")
		end
	end
end

function AnimationManager.GetAttackAnimationId()
	return attackAnimationId
end

function AnimationManager.GetBlockAnimationId()
	return blockAnimationId
end

function AnimationManager.CountAnimations()
	local count = 0
	for _, ids in pairs(discoveredAnimations) do
		count = count + #ids
	end
	if attackAnimationId then count = count + 1 end
	if blockAnimationId then count = count + 1 end
	return count
end

return AnimationManager
