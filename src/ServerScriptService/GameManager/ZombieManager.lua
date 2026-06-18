--[[
	ZombieManager (ModuleScript)
	Spawns zombies based on wave number, mixing types according to Memory.md:
		- Basic Zombie: Wave 1+
		- Fast Zombie: Wave 3+
		- Tank Zombie: Wave 5+
]]

local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local ZombieManager = {}
local ZombieAI = require(script.Parent.Parent.NPC.ZombieAI)
local ZombiesConfig = require(game.ReplicatedStorage.Shared.Config.Zombies)

ZombieManager.ActiveZombies = 0
ZombieManager.OnAllZombiesDead = nil

-- Create a folder to hold active zombies
local zombieFolder = Workspace:FindFirstChild("Zombies")
if not zombieFolder then
	zombieFolder = Instance.new("Folder")
	zombieFolder.Name = "Zombies"
	zombieFolder.Parent = Workspace
end

-- Determine which zombie types to spawn and their weights for a given wave
local function getZombieTypesForWave(waveNumber)
	local types = {}

	-- Basic zombies always spawn
	table.insert(types, { config = ZombiesConfig.Basic, weight = 5 })

	-- Fast zombies from wave 3+
	if waveNumber >= 3 then
		table.insert(types, { config = ZombiesConfig.Fast, weight = 3 })
	end

	-- Tank zombies from wave 5+
	if waveNumber >= 5 then
		table.insert(types, { config = ZombiesConfig.Tank, weight = 1 })
	end

	return types
end

-- Pick a random zombie type from the weighted list
local function pickRandomZombieType(types)
	local totalWeight = 0
	for _, t in ipairs(types) do
		totalWeight = totalWeight + t.weight
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, t in ipairs(types) do
		cumulative = cumulative + t.weight
		if roll <= cumulative then
			return t.config
		end
	end

	return types[1].config -- fallback
end

function ZombieManager.SpawnZombies(count, waveNumber)
	ZombieManager.ActiveZombies = count
	print("[ZombieManager] Spawning " .. count .. " zombies for Wave " .. waveNumber)

	local template = ServerStorage:FindFirstChild("ZombieTemplate")
	if not template then
		warn("[ZombieManager] CRITICAL: ZombieTemplate not found in ServerStorage!")
		return
	end

	local zombieTypes = getZombieTypesForWave(waveNumber)

	-- Fire HUD update for zombie count
	local hudEvent = game.ReplicatedStorage:FindFirstChild("HUDUpdate")
	if hudEvent then
		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			hudEvent:FireClient(player, "ZombiesRemaining", count)
			hudEvent:FireClient(player, "Wave", waveNumber)
		end
	end

	for i = 1, count do
		local zombieStats = pickRandomZombieType(zombieTypes)
		local clone = template:Clone()
		clone.Name = zombieStats.Name

		-- Random spawn position around the arena edges
		local randomX = math.random(-30, 30)
		local randomZ = math.random(-30, 30)
		clone:PivotTo(CFrame.new(randomX, 15, randomZ))

		-- Unanchor all parts and remove third-party scripts
		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = false
			elseif (descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript")) and descendant.Name ~= "Animate" then
				descendant:Destroy()
			end
		end

		clone.Parent = zombieFolder

		-- Initialize AI
		local ai = ZombieAI.new(clone, zombieStats)

		-- Listen for death
		clone.Humanoid.Died:Connect(function()
			ZombieManager.OnZombieDied()
		end)

		-- Stagger spawns
		task.wait(0.2)
	end
end

function ZombieManager.OnZombieDied()
	ZombieManager.ActiveZombies -= 1
	print("[ZombieManager] Zombie died! " .. ZombieManager.ActiveZombies .. " remaining.")

	-- Update HUD
	local hudEvent = game.ReplicatedStorage:FindFirstChild("HUDUpdate")
	if hudEvent then
		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			hudEvent:FireClient(player, "ZombiesRemaining", ZombieManager.ActiveZombies)
		end
	end

	if ZombieManager.ActiveZombies <= 0 then
		print("[ZombieManager] All zombies defeated!")
		if ZombieManager.OnAllZombiesDead then
			ZombieManager.OnAllZombiesDead()
		end
	end
end

-- Clean up all zombies (for game reset)
function ZombieManager.ClearAllZombies()
	for _, zombie in ipairs(zombieFolder:GetChildren()) do
		zombie:Destroy()
	end
	ZombieManager.ActiveZombies = 0
end

return ZombieManager
