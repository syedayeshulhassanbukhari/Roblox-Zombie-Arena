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

function ZombieManager.SpawnZombies(count, waveNumber)
	ZombieManager.ActiveZombies = count
	print("[ZombieManager] Spawning " .. count .. " physical zombies for Wave " .. waveNumber)
	
	local template = ServerStorage:FindFirstChild("ZombieTemplate")
	if not template then
		warn("[ZombieManager] CRITICAL ERROR: ZombieTemplate not found in ServerStorage! The wave cannot progress.")
		return
	end
	
	-- For V1 we just spawn Basic zombies to test the AI
	local zombieStats = ZombiesConfig.Basic
	
	for i = 1, count do
		local clone = template:Clone()
		clone.Name = zombieStats.Name
		
		-- Simple random spawn offset around origin (since we don't have SpawnGates set up yet)
		local randomX = math.random(-30, 30)
		local randomZ = math.random(-30, 30)
		clone:PivotTo(CFrame.new(randomX, 15, randomZ))
		
		-- Automatically unanchor all parts to prevent floating zombies,
		-- and destroy third-party scripts to avoid LoadUnownedAsset errors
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
		
		-- Listen for death to trigger the OnZombieDied callback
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
	
	if ZombieManager.ActiveZombies <= 0 then
		print("[ZombieManager] All physical zombies defeated!")
		if ZombieManager.OnAllZombiesDead then
			ZombieManager.OnAllZombiesDead()
		end
	end
end

return ZombieManager
