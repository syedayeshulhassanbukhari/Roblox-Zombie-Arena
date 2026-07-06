--[[
	ZombieManager (ModuleScript)
	Spawns zombies using StarterPack mesh templates stored in ServerStorage.
]]

local ServerStorage = game:GetService("ServerStorage")
local StarterPack = game:GetService("StarterPack")
local Workspace = game:GetService("Workspace")

local ZombieManager = {}
local ZombieAI = require(script.Parent.Parent.NPC.ZombieAI)
local ZombiesConfig = require(game.ReplicatedStorage.Shared.Config.Zombies)

local TEMPLATE_FOLDER_NAME = "ZombieTemplates"
local LEGACY_TEMPLATE_NAMES = {
	"ZombieTemplate",
	"Zombies Template",
	"Zombis Template",
}

ZombieManager.ActiveZombies = 0
ZombieManager.OnAllZombiesDead = nil

local templateFolder = nil
local templateCache = {}

local zombieFolder = Workspace:FindFirstChild("Zombies")
if not zombieFolder then
	zombieFolder = Instance.new("Folder")
	zombieFolder.Name = "Zombies"
	zombieFolder.Parent = Workspace
end

local function getZombieHumanoid(model)
	return model:FindFirstChildOfClass("Humanoid")
end

local function moveTemplateToStorage(instance, destName)
	destName = destName or instance.Name
	if templateFolder:FindFirstChild(destName) then
		return
	end

	instance.Name = destName
	instance.Parent = templateFolder
	templateCache[destName] = instance
end

function ZombieManager.SetupTemplates()
	templateFolder = ServerStorage:FindFirstChild(TEMPLATE_FOLDER_NAME)
	if not templateFolder then
		templateFolder = Instance.new("Folder")
		templateFolder.Name = TEMPLATE_FOLDER_NAME
		templateFolder.Parent = ServerStorage
	end

	for _, config in pairs(ZombiesConfig) do
		if config.TemplateName and not templateFolder:FindFirstChild(config.TemplateName) then
			local source = StarterPack:FindFirstChild(config.TemplateName)
			if source and source:IsA("Model") then
				moveTemplateToStorage(source)
			end
		end
	end

	local spawner = StarterPack:FindFirstChild("Zombie Spawner")
	if spawner then
		local drooling = spawner:FindFirstChild("Drooling Zombie")
		if drooling and drooling:IsA("Model") then
			moveTemplateToStorage(drooling, "Drooling Zombie")
		end
		spawner:Destroy()
	end

	if not templateFolder:FindFirstChild("Zombie") then
		for _, legacyName in ipairs(LEGACY_TEMPLATE_NAMES) do
			local legacy = ServerStorage:FindFirstChild(legacyName)
			if legacy and legacy:IsA("Model") then
				moveTemplateToStorage(legacy, "Zombie")
				break
			end
		end
	end

	for _, config in pairs(ZombiesConfig) do
		if config.TemplateName then
			local template = templateFolder:FindFirstChild(config.TemplateName)
			if template then
				templateCache[config.TemplateName] = template
			else
				warn("[ZombieManager] Missing template for " .. config.Name .. ": " .. config.TemplateName)
			end
		end
	end

	print("[ZombieManager] Loaded " .. tostring(#templateFolder:GetChildren()) .. " zombie templates.")
end

local function getTemplate(templateName)
	if templateCache[templateName] then
		return templateCache[templateName]
	end

	if templateFolder then
		local template = templateFolder:FindFirstChild(templateName)
		if template then
			templateCache[templateName] = template
			return template
		end
	end

	return nil
end

local function getBossStats(level)
	if level >= 2 then
		local stats = table.clone(ZombiesConfig.FrostBoss)
		stats.Health = math.floor(stats.Health * 1.1)
		stats.Damage = math.floor(stats.Damage * 1.15)
		return stats
	end

	return table.clone(ZombiesConfig.King)
end

local function getZombieTypesForWave(waveNumber, level)
	local types = {}

	for _, config in pairs(ZombiesConfig) do
		if not config.Boss
			and level >= (config.MinLevel or 1)
			and waveNumber >= (config.MinWave or 1)
		then
			local weight = 1
			if config == ZombiesConfig.Basic then
				weight = 5
			elseif config == ZombiesConfig.Fast then
				weight = 3
			elseif config == ZombiesConfig.Tank then
				weight = 2
			end
			table.insert(types, { config = config, weight = weight })
		end
	end

	if #types == 0 then
		table.insert(types, { config = ZombiesConfig.Basic, weight = 1 })
	end

	return types
end

local function pickRandomZombieType(types)
	local totalWeight = 0
	for _, entry in ipairs(types) do
		totalWeight += entry.weight
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, entry in ipairs(types) do
		cumulative += entry.weight
		if roll <= cumulative then
			return entry.config
		end
	end

	return types[1].config
end

local function prepareClone(clone)
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
		elseif (descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript"))
			and descendant.Name ~= "Animate"
		then
			descendant:Destroy()
		end
	end
end

local function spawnZombie(zombieStats)
	local templateName = zombieStats.TemplateName or "Zombie"
	local template = getTemplate(templateName)
	if not template then
		template = getTemplate("Zombie")
	end
	if not template then
		warn("[ZombieManager] No template available for " .. tostring(zombieStats.Name))
		return false
	end

	local clone = template:Clone()
	clone.Name = zombieStats.Name

	local randomX = math.random(-30, 30)
	local randomZ = math.random(-30, 30)
	clone:PivotTo(CFrame.new(randomX, 15, randomZ))

	prepareClone(clone)
	clone.Parent = zombieFolder

	local humanoid = getZombieHumanoid(clone)
	if not humanoid then
		warn("[ZombieManager] Spawned model has no Humanoid: " .. clone.Name)
		clone:Destroy()
		return false
	end

	ZombieAI.new(clone, zombieStats)

	humanoid.Died:Connect(function()
		ZombieManager.OnZombieDied()
	end)

	return true
end

function ZombieManager.SpawnZombies(count, waveNumber, level)
	level = level or 1
	ZombieManager.ActiveZombies = count
	print("[ZombieManager] Spawning " .. count .. " zombies for Wave " .. waveNumber .. " (Level " .. level .. ")")

	local hudEvent = game.ReplicatedStorage:FindFirstChild("HUDUpdate")
	if hudEvent then
		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			hudEvent:FireClient(player, "ZombiesRemaining", count)
			hudEvent:FireClient(player, "Wave", waveNumber)
		end
	end

	if waveNumber == 5 then
		local bossStats = getBossStats(level)
		if spawnZombie(bossStats) then
			local bossHealthEvent = game.ReplicatedStorage:FindFirstChild("BossHealthUpdate")
			if bossHealthEvent then
				for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
					bossHealthEvent:FireClient(player, bossStats.Health, bossStats.Health)
				end
			end
		end

		local simpleCount = math.max(0, count - 1)
		for _ = 1, simpleCount do
			local supportStats = table.clone(ZombiesConfig.Basic)
			if level >= 2 then
				supportStats = table.clone(ZombiesConfig.Fast)
			end
			spawnZombie(supportStats)
			task.wait(0.2)
		end
		return
	end

	local zombieTypes = getZombieTypesForWave(waveNumber, level)
	for _ = 1, count do
		local zombieStats = table.clone(pickRandomZombieType(zombieTypes))
		spawnZombie(zombieStats)
		task.wait(0.2)
	end
end

function ZombieManager.OnZombieDied()
	ZombieManager.ActiveZombies -= 1
	print("[ZombieManager] Zombie died! " .. ZombieManager.ActiveZombies .. " remaining.")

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

function ZombieManager.ClearAllZombies()
	for _, zombie in ipairs(zombieFolder:GetChildren()) do
		zombie:Destroy()
	end
	ZombieManager.ActiveZombies = 0
end

ZombieManager.SetupTemplates()

return ZombieManager
