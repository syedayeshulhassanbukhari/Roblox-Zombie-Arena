--[[
	CoinManager (ModuleScript)
	Manages per-player coin balances and upgrade levels.
	All data is stored in NumberValue / IntValue objects under player.CoinData folder.
]]

local CoinManager = {}

-- Lazily create or fetch the CoinData folder under a player
local function getCoinFolder(player)
	local folder = player:FindFirstChild("CoinData")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "CoinData"
		folder.Parent = player

		local coins = Instance.new("NumberValue")
		coins.Name = "Coins"
		coins.Value = 0
		coins.Parent = folder

		local highestWave = Instance.new("IntValue")
		highestWave.Name = "HighestWave"
		highestWave.Value = 0
		highestWave.Parent = folder

		-- Upgrade level trackers
		for _, upgradeName in ipairs({"HealthUpgradeLevel", "DamageUpgradeLevel", "SpeedUpgradeLevel"}) do
			local val = Instance.new("IntValue")
			val.Name = upgradeName
			val.Value = 0
			val.Parent = folder
		end

		-- Purchased weapons tracker (comma-separated string)
		local weapons = Instance.new("StringValue")
		weapons.Name = "PurchasedWeapons"
		weapons.Value = "Wooden Bat" -- Starting weapon is always owned
		weapons.Parent = folder
	end
	return folder
end

function CoinManager.InitPlayer(player)
	getCoinFolder(player)
end

function CoinManager.AddCoins(player, amount)
	local folder = getCoinFolder(player)
	local coins = folder.Coins
	coins.Value = coins.Value + amount

	-- Fire client update
	local evt = game.ReplicatedStorage:FindFirstChild("CoinUpdate")
	if evt then
		evt:FireClient(player, coins.Value)
	end
end

function CoinManager.SpendCoins(player, amount)
	local folder = getCoinFolder(player)
	local coins = folder.Coins
	if coins.Value >= amount then
		coins.Value = coins.Value - amount
		-- Fire client update
		local evt = game.ReplicatedStorage:FindFirstChild("CoinUpdate")
		if evt then
			evt:FireClient(player, coins.Value)
		end
		return true
	end
	return false
end

function CoinManager.GetCoins(player)
	local folder = getCoinFolder(player)
	return folder.Coins.Value
end

function CoinManager.GetUpgradeLevel(player, upgradeName)
	local folder = getCoinFolder(player)
	local val = folder:FindFirstChild(upgradeName .. "UpgradeLevel")
	if val then
		return val.Value
	end
	return 0
end

function CoinManager.SetUpgradeLevel(player, upgradeName, level)
	local folder = getCoinFolder(player)
	local val = folder:FindFirstChild(upgradeName .. "UpgradeLevel")
	if val then
		val.Value = level
	end
end

function CoinManager.GetHighestWave(player)
	local folder = getCoinFolder(player)
	return folder.HighestWave.Value
end

function CoinManager.SetHighestWave(player, wave)
	local folder = getCoinFolder(player)
	if wave > folder.HighestWave.Value then
		folder.HighestWave.Value = wave
	end
end

function CoinManager.HasWeapon(player, weaponName)
	local folder = getCoinFolder(player)
	local weapons = folder.PurchasedWeapons.Value
	return string.find(weapons, weaponName, 1, true) ~= nil
end

function CoinManager.UnlockWeapon(player, weaponName)
	local folder = getCoinFolder(player)
	local weapons = folder.PurchasedWeapons
	if not string.find(weapons.Value, weaponName, 1, true) then
		weapons.Value = weapons.Value .. "," .. weaponName
	end
end

-- Get all data as a table (for saving or sending to client)
function CoinManager.GetAllData(player)
	local folder = getCoinFolder(player)
	return {
		Coins = folder.Coins.Value,
		HighestWave = folder.HighestWave.Value,
		HealthUpgradeLevel = folder.HealthUpgradeLevel.Value,
		DamageUpgradeLevel = folder.DamageUpgradeLevel.Value,
		SpeedUpgradeLevel = folder.SpeedUpgradeLevel.Value,
		PurchasedWeapons = folder.PurchasedWeapons.Value,
	}
end

-- Load data from a saved table (from DataStore)
function CoinManager.LoadData(player, data)
	local folder = getCoinFolder(player)
	if data.Coins then folder.Coins.Value = data.Coins end
	if data.HighestWave then folder.HighestWave.Value = data.HighestWave end
	if data.HealthUpgradeLevel then folder.HealthUpgradeLevel.Value = data.HealthUpgradeLevel end
	if data.DamageUpgradeLevel then folder.DamageUpgradeLevel.Value = data.DamageUpgradeLevel end
	if data.SpeedUpgradeLevel then folder.SpeedUpgradeLevel.Value = data.SpeedUpgradeLevel end
	if data.PurchasedWeapons then folder.PurchasedWeapons.Value = data.PurchasedWeapons end
end

return CoinManager
