--[[
	ShopManager (ModuleScript)
	Handles upgrade and weapon purchases from the client.
	Validates coin balance, level requirements, max levels, and applies effects.
]]

local ShopManager = {}

local CoinManager
local WaveManager
local UpgradesConfig = require(game.ReplicatedStorage.Shared.Config.Upgrades)
local WeaponsConfig = require(game.ReplicatedStorage.Shared.Config.Weapons)

function ShopManager.Init(coinManager, waveManager)
	CoinManager = coinManager
	WaveManager = waveManager

	local purchaseEvent = game.ReplicatedStorage:FindFirstChild("PurchaseRequest")
	if purchaseEvent then
		purchaseEvent.OnServerEvent:Connect(function(player, purchaseType, itemName)
			if purchaseType == "Upgrade" then
				ShopManager.HandleUpgradePurchase(player, itemName)
			elseif purchaseType == "Weapon" then
				ShopManager.HandleWeaponPurchase(player, itemName)
			end
		end)
	end
end

function ShopManager.GetCurrentLevel()
	if WaveManager then
		return WaveManager.CurrentLevel or 1
	end
	return 1
end

function ShopManager.IsLevelUnlocked(requiredLevel)
	return ShopManager.GetCurrentLevel() >= (requiredLevel or 1)
end

function ShopManager.HandleUpgradePurchase(player, upgradeName)
	local config = UpgradesConfig[upgradeName]
	if not config then
		warn("[ShopManager] Unknown upgrade: " .. tostring(upgradeName))
		ShopManager.SendResult(player, false, "Unknown upgrade")
		return
	end

	if not ShopManager.IsLevelUnlocked(config.RequiredLevel) then
		ShopManager.SendResult(player, false, "Requires Level " .. tostring(config.RequiredLevel))
		return
	end

	local currentLevel = CoinManager.GetUpgradeLevel(player, upgradeName)
	if currentLevel >= config.MaxLevel then
		ShopManager.SendResult(player, false, "Max level reached")
		return
	end

	local cost = config.Cost
	if not CoinManager.SpendCoins(player, cost) then
		ShopManager.SendResult(player, false, "Not enough coins")
		return
	end

	local newLevel = currentLevel + 1
	CoinManager.SetUpgradeLevel(player, upgradeName, newLevel)
	ShopManager.ApplyUpgradeEffect(player, upgradeName, newLevel)

	print("[ShopManager] " .. player.Name .. " purchased " .. config.Name .. " (Level " .. newLevel .. ")")
	ShopManager.SendResult(player, true, upgradeName, newLevel, CoinManager.GetCoins(player))
end

function ShopManager.HandleWeaponPurchase(player, weaponName)
	local config = WeaponsConfig[weaponName]
	if not config then
		ShopManager.SendResult(player, false, "Unknown weapon")
		return
	end

	if config.Cost <= 0 then
		ShopManager.SendResult(player, false, "Not for sale")
		return
	end

	if not ShopManager.IsLevelUnlocked(config.RequiredLevel) then
		ShopManager.SendResult(player, false, "Requires Level " .. tostring(config.RequiredLevel))
		return
	end

	if CoinManager.HasWeapon(player, weaponName) then
		ShopManager.SendResult(player, false, "Already owned")
		return
	end

	if not CoinManager.SpendCoins(player, config.Cost) then
		ShopManager.SendResult(player, false, "Not enough coins")
		return
	end

	CoinManager.UnlockWeapon(player, weaponName)

	local WeaponManager = require(script.Parent.WeaponManager)
	WeaponManager.GiveWeapon(player, weaponName)

	print("[ShopManager] " .. player.Name .. " purchased weapon: " .. weaponName)
	ShopManager.SendResult(player, true, weaponName, 0, CoinManager.GetCoins(player))
end

function ShopManager.ApplyUpgradeEffect(player, upgradeName, level)
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end

	if upgradeName == "Health" then
		local bonusHealth = UpgradesConfig.Health.PerLevel * level
		humanoid.MaxHealth = 100 + bonusHealth
		humanoid.Health = humanoid.MaxHealth
	elseif upgradeName == "Speed" then
		local bonusSpeed = UpgradesConfig.Speed.PerLevel * level
		humanoid.WalkSpeed = 16 + bonusSpeed
	end
end

function ShopManager.ApplyAllUpgrades(player)
	local healthLevel = CoinManager.GetUpgradeLevel(player, "Health")
	local speedLevel = CoinManager.GetUpgradeLevel(player, "Speed")

	if healthLevel > 0 then
		ShopManager.ApplyUpgradeEffect(player, "Health", healthLevel)
	end
	if speedLevel > 0 then
		ShopManager.ApplyUpgradeEffect(player, "Speed", speedLevel)
	end
end

function ShopManager.GetShopData(player)
	local data = CoinManager.GetAllData(player)
	data.CurrentLevel = ShopManager.GetCurrentLevel()
	return data
end

function ShopManager.SendResult(player, success, ...)
	local evt = game.ReplicatedStorage:FindFirstChild("PurchaseResult")
	if evt then
		evt:FireClient(player, success, ...)
	end
end

function ShopManager.GetDamageMultiplier(player)
	local level = CoinManager.GetUpgradeLevel(player, "Damage")
	return 1 + (UpgradesConfig.Damage.PerLevel * level)
end

return ShopManager
