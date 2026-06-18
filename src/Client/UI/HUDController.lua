--[[
HUDController (Client ModuleScript)
Creates and manages the main HUD displaying:
- Health bar
- Coin counter
- Current wave
- Zombies remaining
- Shop button (opens during intermission)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HUDController = {}

local player = Players.LocalPlayer
local screenGui = nil
local elements = {}

-- Color palette
local COLORS = {
Background = Color3.fromRGB(20, 20, 30),
Panel = Color3.fromRGB(30, 30, 45),
HealthBar = Color3.fromRGB(76, 209, 55),
HealthBarLow = Color3.fromRGB(232, 65, 24),
CoinText = Color3.fromRGB(255, 215, 0),
WaveText = Color3.fromRGB(200, 200, 255),
ZombieText = Color3.fromRGB(255, 100, 100),
White = Color3.fromRGB(255, 255, 255),
ShopButton = Color3.fromRGB(80, 160, 255),
}

function HUDController.Init(gui)
	screenGui = gui
	HUDController.CreateHUD()
	HUDController.ConnectEvents()
	HUDController.ConnectHealthBar()
end

function HUDController.CreateHUD()
	-- ═══ BOTTOM-LEFT HUD PANEL ═══
	local hudFrame = Instance.new("Frame")
	hudFrame.Name = "HUDPanel"
	hudFrame.Size = UDim2.new(0, 280, 0, 140)
	hudFrame.Position = UDim2.new(0, 20, 1, -160)
	hudFrame.BackgroundColor3 = COLORS.Panel
	hudFrame.BackgroundTransparency = 0.3
	hudFrame.BorderSizePixel = 0
	hudFrame.Parent = screenGui

	local hudCorner = Instance.new("UICorner")
	hudCorner.CornerRadius = UDim.new(0, 12)
	hudCorner.Parent = hudFrame

	local hudStroke = Instance.new("UIStroke")
	hudStroke.Color = Color3.fromRGB(60, 60, 80)
	hudStroke.Thickness = 1
	hudStroke.Parent = hudFrame

	-- Health label
	local healthLabel = Instance.new("TextLabel")
	healthLabel.Name = "HealthLabel"
	healthLabel.Size = UDim2.new(1, -20, 0, 18)
	healthLabel.Position = UDim2.new(0, 10, 0, 10)
	healthLabel.BackgroundTransparency = 1
	healthLabel.Text = "HEALTH"
	healthLabel.TextColor3 = COLORS.White
	healthLabel.TextSize = 12
	healthLabel.Font = Enum.Font.GothamBold
	healthLabel.TextXAlignment = Enum.TextXAlignment.Left
	healthLabel.Parent = hudFrame
	elements.HealthLabel = healthLabel

	-- Health bar background
	local healthBarBg = Instance.new("Frame")
	healthBarBg.Name = "HealthBarBg"
	healthBarBg.Size = UDim2.new(1, -20, 0, 16)
	healthBarBg.Position = UDim2.new(0, 10, 0, 30)
	healthBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	healthBarBg.BorderSizePixel = 0
	healthBarBg.Parent = hudFrame

	local hbCorner = Instance.new("UICorner")
	hbCorner.CornerRadius = UDim.new(0, 6)
	hbCorner.Parent = healthBarBg

	-- Health bar fill
	local healthBarFill = Instance.new("Frame")
	healthBarFill.Name = "HealthBarFill"
	healthBarFill.Size = UDim2.new(1, 0, 1, 0)
	healthBarFill.BackgroundColor3 = COLORS.HealthBar
	healthBarFill.BorderSizePixel = 0
	healthBarFill.Parent = healthBarBg

	local hfCorner = Instance.new("UICorner")
	hfCorner.CornerRadius = UDim.new(0, 6)
	hfCorner.Parent = healthBarFill
	elements.HealthBarFill = healthBarFill

	-- Health text overlay
	local healthText = Instance.new("TextLabel")
	healthText.Name = "HealthText"
	healthText.Size = UDim2.new(1, 0, 1, 0)
	healthText.BackgroundTransparency = 1
	healthText.Text = "100 / 100"
	healthText.TextColor3 = COLORS.White
	healthText.TextSize = 11
	healthText.Font = Enum.Font.GothamBold
	healthText.Parent = healthBarBg
	elements.HealthText = healthText

	-- Coin display
	local coinLabel = Instance.new("TextLabel")
	coinLabel.Name = "CoinLabel"
	coinLabel.Size = UDim2.new(1, -20, 0, 24)
	coinLabel.Position = UDim2.new(0, 10, 0, 56)
	coinLabel.BackgroundTransparency = 1
	coinLabel.Text = "💰 0 Coins"
	coinLabel.TextColor3 = COLORS.CoinText
	coinLabel.TextSize = 18
	coinLabel.Font = Enum.Font.GothamBold
	coinLabel.TextXAlignment = Enum.TextXAlignment.Left
	coinLabel.Parent = hudFrame
	elements.CoinLabel = coinLabel

	-- Wave display
	local waveLabel = Instance.new("TextLabel")
	waveLabel.Name = "WaveLabel"
	waveLabel.Size = UDim2.new(0.5, -10, 0, 20)
	waveLabel.Position = UDim2.new(0, 10, 0, 88)
	waveLabel.BackgroundTransparency = 1
	waveLabel.Text = "Wave: 0"
	waveLabel.TextColor3 = COLORS.WaveText
	waveLabel.TextSize = 16
	waveLabel.Font = Enum.Font.GothamBold
	waveLabel.TextXAlignment = Enum.TextXAlignment.Left
	waveLabel.Parent = hudFrame
	elements.WaveLabel = waveLabel

	-- Zombies remaining
	local zombieLabel = Instance.new("TextLabel")
	zombieLabel.Name = "ZombieLabel"
	zombieLabel.Size = UDim2.new(0.5, -10, 0, 20)
	zombieLabel.Position = UDim2.new(0.5, 0, 0, 88)
	zombieLabel.BackgroundTransparency = 1
	zombieLabel.Text = "🧟 0"
	zombieLabel.TextColor3 = COLORS.ZombieText
	zombieLabel.TextSize = 16
	zombieLabel.Font = Enum.Font.GothamBold
	zombieLabel.TextXAlignment = Enum.TextXAlignment.Left
	zombieLabel.Parent = hudFrame
	elements.ZombieLabel = zombieLabel

	-- Shop button
	local shopButton = Instance.new("TextButton")
	shopButton.Name = "ShopButton"
	shopButton.Size = UDim2.new(1, -20, 0, 28)
	shopButton.Position = UDim2.new(0, 10, 0, 114)
	shopButton.BackgroundColor3 = COLORS.ShopButton
	shopButton.Text = "🛒 SHOP"
	shopButton.TextColor3 = COLORS.White
	shopButton.TextSize = 14
	shopButton.Font = Enum.Font.GothamBold
	shopButton.BorderSizePixel = 0
	shopButton.Visible = false -- Hidden until intermission
	shopButton.Parent = hudFrame

	local sbCorner = Instance.new("UICorner")
	sbCorner.CornerRadius = UDim.new(0, 8)
	sbCorner.Parent = shopButton
	elements.ShopButton = shopButton
end

function HUDController.ConnectEvents()
	-- Coin updates
	local coinEvent = ReplicatedStorage:WaitForChild("CoinUpdate")
	coinEvent.OnClientEvent:Connect(function(amount)
	HUDController.UpdateCoins(amount)
end)

-- HUD updates (wave, zombies, etc.)
local hudEvent = ReplicatedStorage:WaitForChild("HUDUpdate")
hudEvent.OnClientEvent:Connect(function(dataType, value)
if dataType == "Wave" then
	HUDController.UpdateWave(value)
elseif dataType == "ZombiesRemaining" then
	HUDController.UpdateZombies(value)
elseif dataType == "Coins" then
	HUDController.UpdateCoins(value)
end
end)

-- Hit feedback
local hitEvent = ReplicatedStorage:WaitForChild("HitFeedback")
hitEvent.OnClientEvent:Connect(function(zombieName, damage)
HUDController.ShowHitFeedback(damage)
end)
end

function HUDController.ConnectHealthBar()
	local function updateHealth()
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid?
	if not humanoid then return end

	local health = humanoid.Health
	local maxHealth = humanoid.MaxHealth
	local ratio = math.clamp(health / maxHealth, 0, 1)

	elements.HealthBarFill.Size = UDim2.new(ratio, 0, 1, 0)
	elements.HealthText.Text = math.floor(health) .. " / " .. math.floor(maxHealth)

	-- Color change when low health
	if ratio <= 0.3 then
		elements.HealthBarFill.BackgroundColor3 = COLORS.HealthBarLow
	else
		elements.HealthBarFill.BackgroundColor3 = COLORS.HealthBar
	end
end

player.CharacterAdded:Connect(function(character)
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
humanoid:GetPropertyChangedSignal("Health"):Connect(updateHealth)
humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
updateHealth()
end)

if player.Character then
	local humanoid = player.Character:FindFirstChild("Humanoid") :: Humanoid?
	if humanoid then
		humanoid:GetPropertyChangedSignal("Health"):Connect(updateHealth)
		humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
		updateHealth()
	end
end
end

function HUDController.UpdateCoins(amount)
	if elements.CoinLabel then
		elements.CoinLabel.Text = "💰 " .. tostring(amount) .. " Coins"
	end
end

function HUDController.UpdateWave(wave)
	if elements.WaveLabel then
		elements.WaveLabel.Text = "Wave: " .. tostring(wave)
	end
end

function HUDController.UpdateZombies(count)
	if elements.ZombieLabel then
		elements.ZombieLabel.Text = "🧟 " .. tostring(count)
	end
end

function HUDController.ShowShopButton(visible)
	if elements.ShopButton then
		elements.ShopButton.Visible = visible
	end
end

function HUDController.GetShopButton()
	return elements.ShopButton
end

function HUDController.ShowHitFeedback(damage)
	-- Brief floating damage number near center of screen
	local dmgLabel = Instance.new("TextLabel")
	dmgLabel.Size = UDim2.new(0, 100, 0, 30)
	dmgLabel.Position = UDim2.new(0.5, math.random(-40, 40), 0.4, math.random(-20, 20))
	dmgLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	dmgLabel.BackgroundTransparency = 1
	dmgLabel.Text = "-" .. tostring(damage)
	dmgLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
	dmgLabel.TextSize = 22
	dmgLabel.Font = Enum.Font.GothamBold
	dmgLabel.TextStrokeTransparency = 0.5
	dmgLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	dmgLabel.Parent = screenGui

	-- Animate upward and fade out
	task.spawn(function()
	for i = 1, 20 do
		dmgLabel.Position = dmgLabel.Position + UDim2.new(0, 0, 0, -2)
		dmgLabel.TextTransparency = i / 20
		dmgLabel.TextStrokeTransparency = 0.5 + (i / 40)
		task.wait(0.03)
	end
	dmgLabel:Destroy()
end)
end

return HUDController
