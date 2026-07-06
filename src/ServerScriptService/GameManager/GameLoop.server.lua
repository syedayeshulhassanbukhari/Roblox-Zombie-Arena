--[[
	GameLoop (ServerScript)
	Master game script that:
	  1. Creates all RemoteEvents
	  2. Initializes all managers
	  3. Handles player join/spawn/death
	  4. Starts the wave loop
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ═══════════════════════════════════════════════
-- 1. CREATE ALL REMOTE EVENTS
-- ═══════════════════════════════════════════════
local remoteNames = {
	"AttackZombie",    -- Client→Server: player attacks
	"CoinUpdate",     -- Server→Client: sync coin balance
	"HUDUpdate",      -- Server→Client: update HUD data
	"WaveBanner",     -- Server→Client: show wave/intermission text
	"LevelUnlock",    -- Server→Client: level unlock popup
	"BossHealthUpdate", -- Server→Client: boss health bar updates
	"RequestLevelTransition", -- Client→Server: request move to next level
	"PurchaseRequest", -- Client→Server: buy upgrade/weapon
	"PurchaseResult",  -- Server→Client: purchase outcome
	"ShopToggle",     -- Server→Client: open/close shop
	"GameOver",       -- Server→Client: game over stats
	"HitFeedback",    -- Server→Client: damage number feedback
	"RequestShopData", -- Client→Server: request shop state
}

for _, name in ipairs(remoteNames) do
	if not ReplicatedStorage:FindFirstChild(name) then
		local evt = Instance.new("RemoteEvent")
		evt.Name = name
		evt.Parent = ReplicatedStorage
	end
end

print("[GameLoop] Remote events created.")

-- ═══════════════════════════════════════════════
-- 2. REQUIRE AND INITIALIZE ALL MANAGERS
-- ═══════════════════════════════════════════════
local GameManager = script.Parent

local CoinManager = require(GameManager.CoinManager)
local RewardManager = require(GameManager.RewardManager)
local ShopManager = require(GameManager.ShopManager)
local DataManager = require(GameManager.DataManager)
local WeaponManager = require(GameManager.WeaponManager)
local WaveManager = require(GameManager.WaveManager)
local ZombieManager = require(GameManager.ZombieManager)
local AnimationManager = require(GameManager.AnimationManager)

-- Initialize managers with dependencies
RewardManager.Init(CoinManager)
WaveManager.Init(RewardManager, CoinManager)
ShopManager.Init(CoinManager, WaveManager)
DataManager.Init(CoinManager)
WeaponManager.Init(CoinManager, RewardManager, ShopManager)
AnimationManager.Init()
DataManager.SetupAutoSave()

local gameStarted = false
local unlockedLevels = {
	[1] = true,
	[2] = false,
	[3] = false,
	[4] = false,
}

local function startGame()
	if gameStarted then
		return
	end
	gameStarted = true
	WaveManager.CurrentLevel = 1
	WaveManager.CurrentWave = 0
	WaveManager.IsIntermission = false
	WaveManager.Level2Unlocked = unlockedLevels[2]
	print("[GameLoop] Game started at Level 1")
	WaveManager.StartIntermission()
end

WaveManager.OnLevelUnlocked = function(level)
	print("[GameLoop] Level unlocked: " .. tostring(level))
	unlockedLevels[level] = true
end

print("[GameLoop] All managers initialized.")

-- ═══════════════════════════════════════════════
-- 3. CONNECT ZOMBIE MANAGER → WAVE MANAGER
-- ═══════════════════════════════════════════════
ZombieManager.OnAllZombiesDead = function()
	WaveManager.OnWaveComplete()
end

-- ═══════════════════════════════════════════════
-- 4. HANDLE SHOP DATA REQUESTS
-- ═══════════════════════════════════════════════
local requestShopData = ReplicatedStorage:FindFirstChild("RequestShopData")
if requestShopData then
	requestShopData.OnServerEvent:Connect(function(player)
		local data = ShopManager.GetShopData(player)
		local resultEvent = ReplicatedStorage:FindFirstChild("PurchaseResult")
		if resultEvent then
			resultEvent:FireClient(player, "ShopData", data)
		end
	end)
end

local requestLevelTransition = ReplicatedStorage:FindFirstChild("RequestLevelTransition")
if requestLevelTransition then
	requestLevelTransition.OnServerEvent:Connect(function(player)
		print("[GameLoop] Level transition requested by " .. player.Name)
		WaveManager.EnterLevel2()
	end)
end

-- ═══════════════════════════════════════════════
-- 5. HANDLE PLAYER JOIN / SPAWN / DEATH
-- ═══════════════════════════════════════════════

Players.PlayerAdded:Connect(function(player)
	-- Initialize coin data
	CoinManager.InitPlayer(player)

	-- Load saved data from DataStore
	DataManager.LoadPlayerData(player)

	startGame()

	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")

		-- Apply base stats
		humanoid.MaxHealth = 100
		humanoid.Health = 100

		-- Apply saved upgrades (health, speed)
		task.wait(0.1) -- Wait for humanoid to fully initialize
		ShopManager.ApplyAllUpgrades(player)

		-- Apply sword animations to all character states
		AnimationManager.ApplyToCharacter(character)

		-- Give all owned weapons
		WeaponManager.GiveAllOwnedWeapons(player)

		-- Send initial HUD data
		local hudEvent = ReplicatedStorage:FindFirstChild("HUDUpdate")
		if hudEvent then
			hudEvent:FireClient(player, "Coins", CoinManager.GetCoins(player))
			hudEvent:FireClient(player, "Level", WaveManager.CurrentLevel)
			hudEvent:FireClient(player, "Wave", WaveManager.CurrentWave)
			hudEvent:FireClient(player, "ZombiesRemaining", ZombieManager.ActiveZombies)
		end
		local coinEvent = ReplicatedStorage:FindFirstChild("CoinUpdate")
		if coinEvent then
			coinEvent:FireClient(player, CoinManager.GetCoins(player))
		end

		-- Handle player death → Game Over
		humanoid.Died:Connect(function()
			print("[GameLoop] " .. player.Name .. " has died! GAME OVER.")

			-- Save data
			DataManager.SavePlayerData(player)

			-- Send game over stats
			local gameOverEvent = ReplicatedStorage:FindFirstChild("GameOver")
			if gameOverEvent then
				gameOverEvent:FireClient(player, {
					HighestWave = CoinManager.GetHighestWave(player),
					CoinsEarned = CoinManager.GetCoins(player),
					WaveReached = WaveManager.CurrentWave,
				})
			end

			-- Reset game state after a delay
			task.wait(5)
			WaveManager.CurrentWave = 0
			ZombieManager.ClearAllZombies()

			-- Respawn the player
			player:LoadCharacter()

			-- Restart wave loop after respawn
			task.wait(2)
			if not WaveManager.IsIntermission then
				WaveManager.StartIntermission()
			end
		end)
	end)
end)

print("[GameLoop] Zombie Arena ready! Waiting for players...")
