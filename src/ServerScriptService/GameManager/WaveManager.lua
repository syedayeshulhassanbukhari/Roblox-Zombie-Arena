--[[
	WaveManager (ModuleScript)
	Controls wave progression, intermission timing, and reward distribution.
	
	Flow: Start Intermission → Start Wave → Combat → All Dead → Grant Rewards → Repeat
]]

local Players = game:GetService("Players")

local WaveManager = {}

local WavesConfig = require(game.ReplicatedStorage.Shared.Config.Waves)
local ZombieManager = require(script.Parent.ZombieManager)

local RewardManager = nil -- set via Init
local CoinManager = nil   -- set via Init

WaveManager.CurrentWave = 0
WaveManager.IsIntermission = false
WaveManager.IntermissionTime = 15 -- 15 seconds as per Memory.md

function WaveManager.Init(rewardManager, coinManager)
	RewardManager = rewardManager
	CoinManager = coinManager
end

function WaveManager.StartIntermission()
	WaveManager.IsIntermission = true
	print("[WaveManager] Intermission started! Next wave in " .. WaveManager.IntermissionTime .. " seconds.")

	-- Notify clients: show intermission banner and open shop
	local bannerEvent = game.ReplicatedStorage:FindFirstChild("WaveBanner")
	local shopToggle = game.ReplicatedStorage:FindFirstChild("ShopToggle")
	if bannerEvent then
		for _, player in ipairs(Players:GetPlayers()) do
			bannerEvent:FireClient(player, "INTERMISSION", WaveManager.IntermissionTime)
			if shopToggle then
				shopToggle:FireClient(player, true) -- Open shop
			end
		end
	end

	task.wait(WaveManager.IntermissionTime)

	-- Close shop before wave starts
	if shopToggle then
		for _, player in ipairs(Players:GetPlayers()) do
			shopToggle:FireClient(player, false)
		end
	end

	WaveManager.StartNextWave()
end

function WaveManager.StartNextWave()
	WaveManager.IsIntermission = false
	WaveManager.CurrentWave += 1
	print("[WaveManager] --- WAVE " .. WaveManager.CurrentWave .. " STARTED! ---")

	-- Update highest wave for all players
	if CoinManager then
		for _, player in ipairs(Players:GetPlayers()) do
			CoinManager.SetHighestWave(player, WaveManager.CurrentWave)
		end
	end

	-- Notify clients: show wave banner
	local bannerEvent = game.ReplicatedStorage:FindFirstChild("WaveBanner")
	if bannerEvent then
		for _, player in ipairs(Players:GetPlayers()) do
			bannerEvent:FireClient(player, "WAVE " .. WaveManager.CurrentWave, 3)
		end
	end

	local zombiesToSpawn = WavesConfig.GetZombieCount(WaveManager.CurrentWave)
	ZombieManager.SpawnZombies(zombiesToSpawn, WaveManager.CurrentWave)
end

function WaveManager.OnWaveComplete()
	print("[WaveManager] Wave " .. WaveManager.CurrentWave .. " completed!")

	-- Award wave completion reward: Wave Number × 20
	if RewardManager then
		RewardManager.AwardWaveReward(WaveManager.CurrentWave)
	end

	-- Notify clients: wave complete banner
	local bannerEvent = game.ReplicatedStorage:FindFirstChild("WaveBanner")
	if bannerEvent then
		local reward = WaveManager.CurrentWave * 20
		for _, player in ipairs(Players:GetPlayers()) do
			bannerEvent:FireClient(player, "WAVE COMPLETE! +" .. reward .. " COINS", 3)
		end
	end

	task.wait(2) -- Brief pause before intermission
	WaveManager.StartIntermission()
end

return WaveManager
