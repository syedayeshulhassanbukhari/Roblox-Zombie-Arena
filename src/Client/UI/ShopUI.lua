--[[
	ShopUI (Client ModuleScript)
	Displays the upgrade shop panel during intermission.
	Items are filtered and locked based on the player's current arena level.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UpgradesConfig = require(ReplicatedStorage.Shared.Config.Upgrades)
local WeaponsConfig = require(ReplicatedStorage.Shared.Config.Weapons)

local ShopUI = {}

local screenGui = nil
local shopFrame = nil
local levelLabel = nil
local currentCoins = 0
local currentLevel = 1

local upgradeButtons = {}
local weaponButtons = {}

local COLORS = {
	Panel = Color3.fromRGB(25, 25, 40),
	Header = Color3.fromRGB(40, 40, 60),
	Button = Color3.fromRGB(50, 50, 75),
	ButtonHover = Color3.fromRGB(70, 70, 100),
	Disabled = Color3.fromRGB(60, 60, 60),
	Locked = Color3.fromRGB(45, 45, 58),
	Gold = Color3.fromRGB(255, 215, 0),
	Green = Color3.fromRGB(76, 209, 55),
	Red = Color3.fromRGB(232, 65, 24),
	White = Color3.fromRGB(255, 255, 255),
	LightGray = Color3.fromRGB(180, 180, 200),
}

local function buildUpgradeList()
	local list = {}
	for key, config in pairs(UpgradesConfig) do
		table.insert(list, {
			Key = key,
			Name = config.Name,
			Desc = config.Description,
			Cost = config.Cost,
			MaxLevel = config.MaxLevel,
			RequiredLevel = config.RequiredLevel or 1,
		})
	end
	table.sort(list, function(a, b)
		if a.RequiredLevel == b.RequiredLevel then
			return a.Name < b.Name
		end
		return a.RequiredLevel < b.RequiredLevel
	end)
	return list
end

local function buildWeaponList()
	local list = {}
	for key, config in pairs(WeaponsConfig) do
		if config.Cost and config.Cost > 0 then
			local desc = tostring(config.Damage) .. " Damage"
			if config.Range and config.Range > 20 then
				desc = desc .. ", ranged"
			end
			table.insert(list, {
				Key = key,
				Name = config.Name,
				Desc = desc,
				Cost = config.Cost,
				RequiredLevel = config.RequiredLevel or 1,
			})
		end
	end
	table.sort(list, function(a, b)
		if a.RequiredLevel == b.RequiredLevel then
			return a.Cost < b.Cost
		end
		return a.RequiredLevel < b.RequiredLevel
	end)
	return list
end

local upgradeData = buildUpgradeList()
local weaponData = buildWeaponList()

function ShopUI.Init(gui)
	screenGui = gui
	ShopUI.CreateShopPanel()
	ShopUI.ConnectEvents()
end

function ShopUI.CreateShopPanel()
	shopFrame = Instance.new("Frame")
	shopFrame.Name = "ShopPanel"
	shopFrame.Size = UDim2.new(0, 460, 0, 560)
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

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 50)
	header.BackgroundColor3 = COLORS.Header
	header.BorderSizePixel = 0
	header.Parent = shopFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 16)
	headerCorner.Parent = header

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
	headerTitle.Text = "UPGRADE SHOP"
	headerTitle.TextColor3 = COLORS.White
	headerTitle.TextSize = 20
	headerTitle.Font = Enum.Font.GothamBlack
	headerTitle.TextXAlignment = Enum.TextXAlignment.Left
	headerTitle.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 36, 0, 36)
	closeBtn.Position = UDim2.new(1, -44, 0, 7)
	closeBtn.BackgroundColor3 = COLORS.Red
	closeBtn.Text = "X"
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

	levelLabel = Instance.new("TextLabel")
	levelLabel.Name = "ShopLevel"
	levelLabel.Size = UDim2.new(1, -20, 0, 20)
	levelLabel.Position = UDim2.new(0, 10, 0, 56)
	levelLabel.BackgroundTransparency = 1
	levelLabel.Text = "Arena Level 1 Shop"
	levelLabel.TextColor3 = COLORS.LightGray
	levelLabel.TextSize = 14
	levelLabel.Font = Enum.Font.GothamBold
	levelLabel.TextXAlignment = Enum.TextXAlignment.Left
	levelLabel.Parent = shopFrame

	local coinDisplay = Instance.new("TextLabel")
	coinDisplay.Name = "ShopCoins"
	coinDisplay.Size = UDim2.new(1, -20, 0, 24)
	coinDisplay.Position = UDim2.new(0, 10, 0, 78)
	coinDisplay.BackgroundTransparency = 1
	coinDisplay.Text = "Coins: " .. tostring(currentCoins)
	coinDisplay.TextColor3 = COLORS.Gold
	coinDisplay.TextSize = 16
	coinDisplay.Font = Enum.Font.GothamBold
	coinDisplay.TextXAlignment = Enum.TextXAlignment.Left
	coinDisplay.Parent = shopFrame

	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.Name = "ShopScroll"
	scrollFrame.Size = UDim2.new(1, -20, 1, -118)
	scrollFrame.Position = UDim2.new(0, 10, 0, 108)
	scrollFrame.BackgroundTransparency = 1
	scrollFrame.BorderSizePixel = 0
	scrollFrame.ScrollBarThickness = 6
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollFrame.Parent = shopFrame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scrollFrame

	local function addSection(title, layoutOrder)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -8, 0, 22)
		label.BackgroundTransparency = 1
		label.Text = title
		label.TextColor3 = COLORS.LightGray
		label.TextSize = 13
		label.Font = Enum.Font.GothamBold
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.LayoutOrder = layoutOrder
		label.Parent = scrollFrame
		return label
	end

	local order = 1
	addSection("UPGRADES", order)
	order += 1

	for _, data in ipairs(upgradeData) do
		local btn = ShopUI.CreateItemButton(scrollFrame, data.Name, data.Desc, data.Cost, "Lv 0/" .. data.MaxLevel, order)
		btn:SetAttribute("RequiredLevel", data.RequiredLevel)
		btn.MouseButton1Click:Connect(function()
			if currentLevel >= data.RequiredLevel then
				local purchaseEvent = ReplicatedStorage:FindFirstChild("PurchaseRequest")
				if purchaseEvent then
					purchaseEvent:FireServer("Upgrade", data.Key)
				end
			end
		end)
		upgradeButtons[data.Key] = btn
		order += 1
	end

	addSection("WEAPONS", order)
	order += 1

	for _, data in ipairs(weaponData) do
		local btn = ShopUI.CreateItemButton(scrollFrame, data.Name, data.Desc, data.Cost, "BUY", order)
		btn:SetAttribute("RequiredLevel", data.RequiredLevel)
		btn.MouseButton1Click:Connect(function()
			if currentLevel >= data.RequiredLevel then
				local purchaseEvent = ReplicatedStorage:FindFirstChild("PurchaseRequest")
				if purchaseEvent then
					purchaseEvent:FireServer("Weapon", data.Key)
				end
			end
		end)
		weaponButtons[data.Key] = btn
		order += 1
	end

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		scrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
	end)
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
end

function ShopUI.CreateItemButton(parent, name, desc, cost, status, layoutOrder)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, -8, 0, 52)
	btn.BackgroundColor3 = COLORS.Button
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.LayoutOrder = layoutOrder or 0
	btn.Parent = parent

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 10)
	btnCorner.Parent = btn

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

	local costLabel = Instance.new("TextLabel")
	costLabel.Name = "CostLabel"
	costLabel.Size = UDim2.new(0, 80, 0, 20)
	costLabel.Position = UDim2.new(1, -160, 0, 6)
	costLabel.BackgroundTransparency = 1
	costLabel.Text = tostring(cost)
	costLabel.TextColor3 = COLORS.Gold
	costLabel.TextSize = 13
	costLabel.Font = Enum.Font.GothamBold
	costLabel.TextXAlignment = Enum.TextXAlignment.Right
	costLabel.Parent = btn

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.Size = UDim2.new(0, 90, 0, 20)
	statusLabel.Position = UDim2.new(1, -98, 0, 16)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = status
	statusLabel.TextColor3 = COLORS.Green
	statusLabel.TextSize = 12
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.TextXAlignment = Enum.TextXAlignment.Right
	statusLabel.Parent = btn

	btn.MouseEnter:Connect(function()
		if btn.BackgroundColor3 ~= COLORS.Disabled and btn.BackgroundColor3 ~= COLORS.Locked then
			btn.BackgroundColor3 = COLORS.ButtonHover
		end
	end)
	btn.MouseLeave:Connect(function()
		if btn.BackgroundColor3 ~= COLORS.Disabled and btn.BackgroundColor3 ~= COLORS.Locked then
			btn.BackgroundColor3 = COLORS.Button
		end
	end)

	return btn
end

function ShopUI.ConnectEvents()
	local shopToggle = ReplicatedStorage:WaitForChild("ShopToggle")
	shopToggle.OnClientEvent:Connect(function(isOpen)
		ShopUI.SetVisible(isOpen)
	end)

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

	local coinEvent = ReplicatedStorage:WaitForChild("CoinUpdate")
	coinEvent.OnClientEvent:Connect(function(amount)
		currentCoins = amount
		ShopUI.UpdateCoinDisplay()
	end)

	local hudEvent = ReplicatedStorage:WaitForChild("HUDUpdate")
	hudEvent.OnClientEvent:Connect(function(dataType, value)
		if dataType == "Level" then
			currentLevel = value or 1
			ShopUI.UpdateLevelDisplay()
		end
	end)
end

function ShopUI.UpdateLevelDisplay()
	if levelLabel then
		levelLabel.Text = "Arena Level " .. tostring(currentLevel) .. " Shop"
	end
	ShopUI.RefreshAvailability()
end

function ShopUI.RefreshAvailability()
	local function refreshButton(btn, requiredLevel, defaultStatus, isOwned, isMax)
		if not btn then return end
		local statusLabel = btn:FindFirstChild("StatusLabel")
		if isOwned then
			btn.BackgroundColor3 = COLORS.Disabled
			if statusLabel then
				statusLabel.Text = "OWNED"
				statusLabel.TextColor3 = COLORS.Gold
			end
			return
		end
		if isMax then
			btn.BackgroundColor3 = COLORS.Disabled
			if statusLabel then
				statusLabel.Text = "MAX"
				statusLabel.TextColor3 = COLORS.Gold
			end
			return
		end
		if currentLevel < requiredLevel then
			btn.BackgroundColor3 = COLORS.Locked
			if statusLabel then
				statusLabel.Text = "LV " .. tostring(requiredLevel)
				statusLabel.TextColor3 = COLORS.Red
			end
			return
		end
		btn.BackgroundColor3 = COLORS.Button
		if statusLabel then
			statusLabel.Text = defaultStatus
			statusLabel.TextColor3 = COLORS.Green
		end
	end

	for _, info in ipairs(upgradeData) do
		local btn = upgradeButtons[info.Key]
		local level = 0
		refreshButton(btn, info.RequiredLevel, "Lv " .. level .. "/" .. info.MaxLevel, false, level >= info.MaxLevel)
	end

	for _, info in ipairs(weaponData) do
		local btn = weaponButtons[info.Key]
		refreshButton(btn, info.RequiredLevel, "BUY", false, false)
	end
end

function ShopUI.SetVisible(visible)
	if shopFrame then
		shopFrame.Visible = visible
		if visible then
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
			coinLabel.Text = "Coins: " .. tostring(currentCoins)
		end
	end
end

function ShopUI.UpdateFromData(data)
	if not data then return end
	currentCoins = data.Coins or 0
	currentLevel = data.CurrentLevel or currentLevel
	ShopUI.UpdateCoinDisplay()
	ShopUI.UpdateLevelDisplay()

	for _, info in ipairs(upgradeData) do
		local btn = upgradeButtons[info.Key]
		if btn then
			local level = data[info.Key .. "UpgradeLevel"] or 0
			local statusLabel = btn:FindFirstChild("StatusLabel")
			if currentLevel < info.RequiredLevel then
				btn.BackgroundColor3 = COLORS.Locked
				if statusLabel then
					statusLabel.Text = "LV " .. tostring(info.RequiredLevel)
					statusLabel.TextColor3 = COLORS.Red
				end
			elseif level >= info.MaxLevel then
				btn.BackgroundColor3 = COLORS.Disabled
				if statusLabel then
					statusLabel.Text = "MAX"
					statusLabel.TextColor3 = COLORS.Gold
				end
			else
				btn.BackgroundColor3 = COLORS.Button
				if statusLabel then
					statusLabel.Text = "Lv " .. level .. "/" .. info.MaxLevel
					statusLabel.TextColor3 = COLORS.Green
				end
			end
		end
	end

	local ownedWeapons = data.PurchasedWeapons or "Wooden Bat"
	for _, info in ipairs(weaponData) do
		local btn = weaponButtons[info.Key]
		if btn then
			local statusLabel = btn:FindFirstChild("StatusLabel")
			if currentLevel < info.RequiredLevel then
				btn.BackgroundColor3 = COLORS.Locked
				if statusLabel then
					statusLabel.Text = "LV " .. tostring(info.RequiredLevel)
					statusLabel.TextColor3 = COLORS.Red
				end
			elseif string.find(ownedWeapons, info.Key, 1, true) then
				btn.BackgroundColor3 = COLORS.Disabled
				if statusLabel then
					statusLabel.Text = "OWNED"
					statusLabel.TextColor3 = COLORS.Gold
				end
			else
				btn.BackgroundColor3 = COLORS.Button
				if statusLabel then
					statusLabel.Text = "BUY"
					statusLabel.TextColor3 = COLORS.Green
				end
			end
		end
	end
end

function ShopUI.OnPurchaseSuccess(_itemName, _newLevel, newCoins)
	currentCoins = newCoins or currentCoins
	ShopUI.UpdateCoinDisplay()

	local requestEvent = ReplicatedStorage:FindFirstChild("RequestShopData")
	if requestEvent then
		requestEvent:FireServer()
	end
end

function ShopUI.OnPurchaseFail(reason)
	print("[ShopUI] Purchase failed: " .. tostring(reason))
end

function ShopUI.GetShopFrame()
	return shopFrame
end

return ShopUI
