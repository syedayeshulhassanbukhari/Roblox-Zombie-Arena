--[[
	DataManager (ModuleScript)
	Saves and loads player data via Roblox DataStoreService.
	
	Saved data:
		- Coins
		- HighestWave
		- HealthUpgradeLevel, DamageUpgradeLevel, SpeedUpgradeLevel
		- PurchasedWeapons
	
	Not saved:
		- Current Health, Current Wave, Active Match State
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local DataManager = {}

local CoinManager -- set via Init
local DATA_STORE_NAME = "ZombieArenaV1"
local playerDataStore = nil

-- Attempt to get the DataStore (may fail in Studio without API access)
local success, err = pcall(function()
	playerDataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)
end)
if not success then
	warn("[DataManager] Could not access DataStore: " .. tostring(err))
end

function DataManager.Init(coinManager)
	CoinManager = coinManager
end

function DataManager.LoadPlayerData(player)
	if not playerDataStore then
		print("[DataManager] DataStore not available, using default data.")
		return
	end

	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return playerDataStore:GetAsync(key)
	end)

	if success and data then
		CoinManager.LoadData(player, data)
		print("[DataManager] Loaded data for " .. player.Name)
	else
		print("[DataManager] No saved data for " .. player.Name .. " (new player)")
	end
end

function DataManager.SavePlayerData(player)
	if not playerDataStore then
		print("[DataManager] DataStore not available, skipping save.")
		return
	end

	local data = CoinManager.GetAllData(player)
	local key = "Player_" .. player.UserId

	local success, err = pcall(function()
		playerDataStore:SetAsync(key, data)
	end)

	if success then
		print("[DataManager] Saved data for " .. player.Name)
	else
		warn("[DataManager] Failed to save data for " .. player.Name .. ": " .. tostring(err))
	end
end

-- Auto-save on player leaving
function DataManager.SetupAutoSave()
	Players.PlayerRemoving:Connect(function(player)
		DataManager.SavePlayerData(player)
	end)

	-- Save all players on game shutdown
	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			DataManager.SavePlayerData(player)
		end
	end)
end

return DataManager
