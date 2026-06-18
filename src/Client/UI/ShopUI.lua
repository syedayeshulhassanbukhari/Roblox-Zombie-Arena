--[[
	ShopUI (Client ModuleScript)
	Displays the upgrade shop panel during intermission.
	
	Layout (per Memory.md):
	  - Health Upgrade: +20 Max Health, 100 coins, max 5
	  - Damage Upgrade: +10% Damage, 150 coins, max 5
	  - Speed Upgrade: +2 WalkSpeed, 120 coins, max 5
	  - Weapon purchases: Baseball Bat (100), Iron Sword (250), Assault Rifle (1000)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ShopUI = {}

local screenGui = nil
local shopFrame = nil
local player = Players.LocalPlayer
local currentCoins = 0

-- Upgrade data (mirrors server config)
local upgradeData = {
	{ Key = "Health", Name = "Health Upgrade", Desc = "+20 Max Health", Cost = 100, MaxLevel = 5 },
	{ Key = "Damage", Name = "Damage Upgrade", Desc = "+10% Damage", Cost = 150, MaxLevel = 5 },
	{ Key = "Speed", Name = "Speed Upgrade", Desc = "+2 WalkSpeed", Cost = 120, MaxLevel = 5 },
}

local weaponData = {
	{ Key = "Baseball Bat", Name = "Baseball Bat", Desc = "25 Damage", Cost = 100 },
	{ Key = "Iron Sword", Name = "Iron Sword", Desc = "40 Damage", Cost = 250 },
	{ Key = "Assault Rifle", Name = "Assault Rifle", Desc = "10 Damage, 8 RPS", Cost = 1000 },
}

local upgradeButtons = {}
local weaponButtons = {}

local COLORS = {
	Panel = Color3.fromRGB(25, 25, 40),
	Header = Color3.fromRGB(40, 40, 60),
	Button = Color3.fromRGB(50, 50, 75),
	ButtonHover = Color3.fromRGB(70, 70, 100),
	Disabled = Color3.fromRGB(60, 60, 60),
	Gold = Color3.fromRGB(255, 215, 0),
	Green = Color3.fromRGB(76, 209, 55),
	Red = Color3.fromRGB(232, 65, 24),
	White = Color3.fromRGB(255, 255, 255),
	LightGray = Color3.fromRGB(180, 180, 200),
}

function ShopUI.Init(gui)
	screenGui = gui
	ShopUI.CreateShopPanel()
	ShopUI.ConnectEvents()
end

function ShopUI.CreateShopPanel()
	-- Main shop frame (centered, hidden by default)
	shopFrame = Instance.new("Frame")
	shopFrame.Name = "ShopPanel"
	shopFrame.Size = UDim2.new(0, 420, 0, 520)
	shopFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	shopFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	shopFrame.BackgroundColor3 = COLORS.Panel
	shopFrame.BackgroundTransparency = 0.05
	shopFrame.BorderSizePixel = 0
	shopFrame.Visible = false
	shopFrame.Parent = screenGui

	local shopCorner = Instance.new("UICorner")
	shopCorner.CornerRadius = UDim.new(0, 16)
	shopCorner.Parent = shopFrame

	local shopStroke = Instance.new("UIStroke")
	shopStroke.Color = Color3.fromRGB(80, 80, 120)
	shopStroke.Thickness = 2
	shopStroke.Parent = shopFrame

	-- Header
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 50)
	header.BackgroundColor3 = COLORS.Header
	header.BorderSizePixel = 0
	header.Parent = shopFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 16)
	headerCorner.Parent = header

	-- Fix bottom corners of header
	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 16)
	headerFix.Position = UDim2.new(0, 0, 1, -16)
	headerFix.BackgroundColor3 = COLORS.Header
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	local headerTitle = Instance.new("TextLabel")
	headerTitle.Size = UDim2.new(1, -60, 1, 0)
	headerTitle.Position = UDim2.new(0, 15, 0, 0)
	headerTitle.BackgroundTransparency = 1
	headerTitle.Text = "🛒 UPGRADE SHOP"
	headerTitle.TextColor3 = COLORS.White
	headerTitle.TextSize = 20
	headerTitle.Font = Enum.Font.GothamBlack
	headerTitle.TextXAlignment = Enum.TextXAlignment.Left
	headerTitle.Parent = header

	-- Close button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 36, 0, 36)
	closeBtn.Position = UDim2.new(1, -44, 0, 7)
	closeBtn.BackgroundColor3 = COLORS.Red
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = COLORS.White
	closeBtn.TextSize = 18
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.BorderSizePixel = 0
	closeBtn.Parent = header

	local closeBtnCorner = Instance.new("UICorner")
	closeBtnCorner.CornerRadius = UDim.new(0, 8)
	closeBtnCorner.Parent = closeBtn

	closeBtn.MouseButton1Click:Connect(function()
		ShopUI.SetVisible(false)
	end)

	-- Coin display in shop
	local coinDisplay = Instance.new("TextLabel")
	coinDisplay.Name = "ShopCoins"
	coinDisplay.Size = UDim2.new(1, -20, 0, 24)
	coinDisplay.Position = UDim2.new(0, 10, 0, 56)
	coinDisplay.BackgroundTransparency = 1
	coinDisplay.Text = "💰 " .. tostring(currentCoins) .. " Coins"
	coinDisplay.TextColor3 = COLORS.Gold
	coinDisplay.TextSize = 16
	coinDisplay.Font = Enum.Font.GothamBold
	coinDisplay.TextXAlignment = Enum.TextXAlignment.Left
	coinDisplay.Parent = shopFrame

	-- ═══ UPGRADES SECTION ═══
	local upgradeTitle = Instance.new("TextLabel")
	upgradeTitle.Size = UDim2.new(1, -20, 0, 22)
	upgradeTitle.Position = UDim2.new(0, 10, 0, 86)
	upgradeTitle.BackgroundTransparency = 1
	upgradeTitle.Text = "— UPGRADES —"
	upgradeTitle.TextColor3 = COLORS.LightGray
	upgradeTitle.TextSize = 13
	upgradeTitle.Font = Enum.Font.GothamBold
	upgradeTitle.Parent = shopFrame

	local yOffset = 112
	for i, data in ipairs(upgradeData) do
		local btn = ShopUI.CreateItemButton(shopFrame, data.Name, data.Desc, data.Cost, "Lv 0/" .. data.MaxLevel, yOffset)
		btn.MouseButton1Click:Connect(function()
			local purchaseEvent = ReplicatedStorage:FindFirstChild("PurchaseRequest")
			if purchaseEvent then
				purchaseEvent:FireServer("Upgrade", data.Key)
			end
		end)
		upgradeButtons[data.Key] = btn
		yOffset = yOffset + 60
	end

	-- ═══ WEAPONS SECTION ═══
	local weaponTitle = Instance.new("TextLabel")
	weaponTitle.Size = UDim2.new(1, -20, 0, 22)
	weaponTitle.Position = UDim2.new(0, 10, 0, yOffset + 5)
	weaponTitle.BackgroundTransparency = 1
	weaponTitle.Text = "— WEAPONS —"
	weaponTitle.TextColor3 = COLORS.LightGray
	weaponTitle.TextSize = 13
	weaponTitle.Font = Enum.Font.GothamBold
	weaponTitle.Parent = shopFrame

	yOffset = yOffset + 30
	for i, data in ipairs(weaponData) do
		local btn = ShopUI.CreateItemButton(shopFrame, data.Name, data.Desc, data.Cost, "BUY", yOffset)
		btn.MouseButton1Click:Connect(function()
			local purchaseEvent = ReplicatedStorage:FindFirstChild("PurchaseRequest")
			if purchaseEvent then
				purchaseEvent:FireServer("Weapon", data.Key)
			end
		end)
		weaponButtons[data.Key] = btn
		yOffset = yOffset + 60
	end
end

function ShopUI.CreateItemButton(parent, name, desc, cost, status, yPos)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, -20, 0, 52)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = COLORS.Button
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = parent

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 10)
	btnCorner.Parent = btn

	-- Item name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "ItemName"
	nameLabel.Size = UDim2.new(0.55, 0, 0, 20)
	nameLabel.Position = UDim2.new(0, 12, 0, 6)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = name
	nameLabel.TextColor3 = COLORS.White
	nameLabel.TextSize = 14
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = btn

	-- Description
	local descLabel = Instance.new("TextLabel")
	descLabel.Name = "ItemDesc"
	descLabel.Size = UDim2.new(0.55, 0, 0, 16)
	descLabel.Position = UDim2.new(0, 12, 0, 28)
	descLabel.BackgroundTransparency = 1
	descLabel.Text = desc
	descLabel.TextColor3 = COLORS.LightGray
	descLabel.TextSize = 11
	descLabel.Font = Enum.Font.Gotham
	descLabel.TextXAlignment = Enum.TextXAlignment.Left
	descLabel.Parent = btn

	-- Cost
	local costLabel = Instance.new("TextLabel")
	costLabel.Name = "CostLabel"
	costLabel.Size = UDim2.new(0, 80, 0, 20)
	costLabel.Position = UDim2.new(1, -160, 0, 6)
	costLabel.BackgroundTransparency = 1
	costLabel.Text = "💰 " .. tostring(cost)
	costLabel.TextColor3 = COLORS.Gold
	costLabel.TextSize = 13
	costLabel.Font = Enum.Font.GothamBold
	costLabel.TextXAlignment = Enum.TextXAlignment.Right
	costLabel.Parent = btn

	-- Status label (level or "BUY")
	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.Size = UDim2.new(0, 70, 0, 20)
	statusLabel.Position = UDim2.new(1, -78, 0, 16)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = status
	statusLabel.TextColor3 = COLORS.Green
	statusLabel.TextSize = 12
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.TextXAlignment = Enum.TextXAlignment.Right
	statusLabel.Parent = btn

	-- Hover effect
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = COLORS.ButtonHover
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundColor3 = COLORS.Button
	end)

	return btn
end

function ShopUI.ConnectEvents()
	-- Shop toggle
	local shopToggle = ReplicatedStorage:WaitForChild("ShopToggle")
	shopToggle.OnClientEvent:Connect(function(isOpen)
		ShopUI.SetVisible(isOpen)
	end)

	-- Purchase results
	local purchaseResult = ReplicatedStorage:WaitForChild("PurchaseResult")
	purchaseResult.OnClientEvent:Connect(function(successOrType, ...)
		if successOrType == "ShopData" then
			local data = ...
			ShopUI.UpdateFromData(data)
		elseif successOrType == true then
			local itemName, newLevel, newCoins = ...
			ShopUI.OnPurchaseSuccess(itemName, newLevel, newCoins)
		elseif successOrType == false then
			local reason = ...
			ShopUI.OnPurchaseFail(reason)
		end
	end)

	-- Coin updates
	local coinEvent = ReplicatedStorage:WaitForChild("CoinUpdate")
	coinEvent.OnClientEvent:Connect(function(amount)
		currentCoins = amount
		ShopUI.UpdateCoinDisplay()
	end)
end

function ShopUI.SetVisible(visible)
	if shopFrame then
		shopFrame.Visible = visible
		if visible then
			-- Request fresh data from server
			local requestEvent = ReplicatedStorage:FindFirstChild("RequestShopData")
			if requestEvent then
				requestEvent:FireServer()
			end
		end
	end
end

function ShopUI.UpdateCoinDisplay()
	if shopFrame then
		local coinLabel = shopFrame:FindFirstChild("ShopCoins")
		if coinLabel then
			coinLabel.Text = "💰 " .. tostring(currentCoins) .. " Coins"
		end
	end
end

function ShopUI.UpdateFromData(data)
	if not data then return end
	currentCoins = data.Coins or 0
	ShopUI.UpdateCoinDisplay()

	-- Update upgrade button levels
	for _, info in ipairs(upgradeData) do
		local btn = upgradeButtons[info.Key]
		if btn then
			local level = data[info.Key .. "UpgradeLevel"] or 0
			local statusLabel = btn:FindFirstChild("StatusLabel")
			if statusLabel then
				if level >= info.MaxLevel then
					statusLabel.Text = "MAX"
					statusLabel.TextColor3 = COLORS.Gold
					btn.BackgroundColor3 = COLORS.Disabled
				else
					statusLabel.Text = "Lv " .. level .. "/" .. info.MaxLevel
					statusLabel.TextColor3 = COLORS.Green
				end
			end
		end
	end

	-- Update weapon buttons
	local ownedWeapons = data.PurchasedWeapons or "Wooden Bat"
	for _, info in ipairs(weaponData) do
		local btn = weaponButtons[info.Key]
		if btn then
			local statusLabel = btn:FindFirstChild("StatusLabel")
			if statusLabel then
				if string.find(ownedWeapons, info.Key, 1, true) then
					statusLabel.Text = "OWNED"
					statusLabel.TextColor3 = COLORS.Gold
					btn.BackgroundColor3 = COLORS.Disabled
				else
					statusLabel.Text = "BUY"
					statusLabel.TextColor3 = COLORS.Green
				end
			end
		end
	end
end

function ShopUI.OnPurchaseSuccess(itemName, newLevel, newCoins)
	currentCoins = newCoins or currentCoins
	ShopUI.UpdateCoinDisplay()

	-- Re-request full data to refresh buttons
	local requestEvent = ReplicatedStorage:FindFirstChild("RequestShopData")
	if requestEvent then
		requestEvent:FireServer()
	end
end

function ShopUI.OnPurchaseFail(reason)
	-- Brief red flash feedback (could be enhanced)
	print("[ShopUI] Purchase failed: " .. tostring(reason))
end

function ShopUI.GetShopFrame()
	return shopFrame
end

return ShopUI
