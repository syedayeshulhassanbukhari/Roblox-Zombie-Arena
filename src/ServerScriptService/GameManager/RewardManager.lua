--[[
	RewardManager (ModuleScript)
	Centralized reward logic for zombie kills and wave completions.
]]

local Players = game:GetService("Players")

local RewardManager = {}

local CoinManager -- set via Init
local ZombiesConfig = require(game.ReplicatedStorage.Shared.Config.Zombies)

-- Map zombie display names back to config keys for reward lookup
local zombieNameToKey = {}
for key, data in pairs(ZombiesConfig) do
	zombieNameToKey[data.Name] = key
end

function RewardManager.Init(coinManager)
	CoinManager = coinManager
end

-- Award coins when a player kills a zombie
function RewardManager.AwardKillReward(player, zombieName)
	local key = zombieNameToKey[zombieName]
	if key then
		local reward = ZombiesConfig[key].Reward
		CoinManager.AddCoins(player, reward)
		print("[RewardManager] " .. player.Name .. " earned " .. reward .. " coins for killing " .. zombieName)
	else
		-- Fallback: 5 coins for unknown zombie types
		CoinManager.AddCoins(player, 5)
		print("[RewardManager] " .. player.Name .. " earned 5 coins (fallback) for killing " .. zombieName)
	end
end

-- Award wave completion bonus to all players
function RewardManager.AwardWaveReward(waveNumber)
	local reward = waveNumber * 20
	for _, player in ipairs(Players:GetPlayers()) do
		CoinManager.AddCoins(player, reward)
		print("[RewardManager] " .. player.Name .. " earned " .. reward .. " coins for completing Wave " .. waveNumber)
	end
end

return RewardManager
