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
	hudFrame.Size = UDim2.new(0, 280, 0, 210)
	hudFrame.Position = UDim2.new(0, 20, 1, -220)
	hudFrame.BackgroundColor3 = COLORS.Panel
	hudFrame.BackgroundTransparency = 0.3
	hudFrame.BorderSizePixel = 0
	hudFrame.Parent = screenGui

    elements.HUDPanel = hudFrame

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

	local levelLabel = Instance.new("TextLabel")
	levelLabel.Name = "LevelLabel"
	levelLabel.Size = UDim2.new(1, -20, 0, 20)
	levelLabel.Position = UDim2.new(0, 10, 0, 112)
	levelLabel.BackgroundTransparency = 1
	levelLabel.Text = "Level: 1"
	levelLabel.TextColor3 = COLORS.WaveText
	levelLabel.TextSize = 16
	levelLabel.Font = Enum.Font.GothamBold
	levelLabel.TextXAlignment = Enum.TextXAlignment.Left
	levelLabel.Parent = hudFrame
	elements.LevelLabel = levelLabel

	-- Boss health bar
	local bossHealthLabel = Instance.new("TextLabel")
	bossHealthLabel.Name = "BossHealthLabel"
	bossHealthLabel.Size = UDim2.new(1, -20, 0, 18)
	bossHealthLabel.Position = UDim2.new(0, 10, 0, 136)
	bossHealthLabel.BackgroundTransparency = 1
	bossHealthLabel.Text = "BOSS HEALTH"
	bossHealthLabel.TextColor3 = COLORS.ZombieText
	bossHealthLabel.TextSize = 14
	bossHealthLabel.Font = Enum.Font.GothamBold
	bossHealthLabel.TextXAlignment = Enum.TextXAlignment.Left
	bossHealthLabel.Visible = false
	bossHealthLabel.Parent = hudFrame
	elements.BossHealthLabel = bossHealthLabel

	local bossBarBg = Instance.new("Frame")
	bossBarBg.Name = "BossHealthBarBg"
	bossBarBg.Size = UDim2.new(1, -20, 0, 16)
	bossBarBg.Position = UDim2.new(0, 10, 0, 158)
	bossBarBg.BackgroundColor3 = Color3.fromRGB(50, 20, 20)
	bossBarBg.BorderSizePixel = 0
	bossBarBg.Visible = false
	bossBarBg.Parent = hudFrame

	local bossBarCorner = Instance.new("UICorner")
	bossBarCorner.CornerRadius = UDim.new(0, 6)
	bossBarCorner.Parent = bossBarBg

	local bossBarFill = Instance.new("Frame")
	bossBarFill.Name = "BossHealthBarFill"
	bossBarFill.Size = UDim2.new(0, 0, 1, 0)
	bossBarFill.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
	bossBarFill.BorderSizePixel = 0
	bossBarFill.Parent = bossBarBg

	local bossHealthText = Instance.new("TextLabel")
	bossHealthText.Name = "BossHealthText"
	bossHealthText.Size = UDim2.new(1, 0, 1, 0)
	bossHealthText.Position = UDim2.new(0, 0, 0, 0)
	bossHealthText.BackgroundTransparency = 1
	bossHealthText.Text = ""
	bossHealthText.TextColor3 = COLORS.White
	bossHealthText.TextSize = 12
	bossHealthText.Font = Enum.Font.GothamBold
	bossHealthText.TextXAlignment = Enum.TextXAlignment.Center
	bossHealthText.TextYAlignment = Enum.TextYAlignment.Center
	bossHealthText.Parent = bossBarBg
	elements.BossHealthBar = bossBarBg
	elements.BossHealthFill = bossBarFill
	elements.BossHealthText = bossHealthText

	-- Shop button
	local shopButton = Instance.new("TextButton")
	shopButton.Name = "ShopButton"
	shopButton.Size = UDim2.new(1, -20, 0, 28)
	shopButton.Position = UDim2.new(0, 10, 0, 190)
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

	-- Level unlock popup
	local unlockOverlay = Instance.new("Frame")
	unlockOverlay.Name = "LevelUnlockOverlay"
	unlockOverlay.Size = UDim2.new(1, 0, 1, 0)
	unlockOverlay.Position = UDim2.new(0, 0, 0, 0)
	unlockOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	unlockOverlay.BackgroundTransparency = 0.5
	unlockOverlay.Visible = false
	unlockOverlay.ZIndex = 50
	unlockOverlay.Parent = screenGui
	elements.LevelUnlockOverlay = unlockOverlay

	local unlockPanel = Instance.new("Frame")
	unlockPanel.Name = "LevelUnlockPanel"
	unlockPanel.Size = UDim2.new(0, 360, 0, 180)
	unlockPanel.Position = UDim2.new(0.5, 0, 0.4, 0)
	unlockPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	unlockPanel.BackgroundColor3 = COLORS.Panel
	unlockPanel.BackgroundTransparency = 0.05
	unlockPanel.BorderSizePixel = 0
	unlockPanel.Parent = unlockOverlay

	local unlockCorner = Instance.new("UICorner")
	unlockCorner.CornerRadius = UDim.new(0, 16)
	unlockCorner.Parent = unlockPanel

	local unlockTitle = Instance.new("TextLabel")
	unlockTitle.Name = "LevelUnlockTitle"
	unlockTitle.Size = UDim2.new(1, -20, 0, 40)
	unlockTitle.Position = UDim2.new(0, 10, 0, 16)
	unlockTitle.BackgroundTransparency = 1
	unlockTitle.Text = "LEVEL 2 UNLOCKED"
	unlockTitle.TextColor3 = COLORS.White
	unlockTitle.TextSize = 26
	unlockTitle.Font = Enum.Font.GothamBlack
	unlockTitle.TextXAlignment = Enum.TextXAlignment.Center
	unlockTitle.Parent = unlockPanel
	elements.LevelUnlockTitle = unlockTitle

	local unlockText = Instance.new("TextLabel")
	unlockText.Name = "LevelUnlockText"
	unlockText.Size = UDim2.new(1, -20, 0, 60)
	unlockText.Position = UDim2.new(0, 10, 0, 70)
	unlockText.BackgroundTransparency = 1
	unlockText.Text = "You survived the boss wave. Enter Level 2 to continue!"
	unlockText.TextColor3 = COLORS.LightGray
	unlockText.TextSize = 16
	unlockText.Font = Enum.Font.Gotham
	unlockText.TextWrapped = true
	unlockText.TextXAlignment = Enum.TextXAlignment.Center
	unlockText.Parent = unlockPanel
	elements.LevelUnlockText = unlockText

	local unlockButton = Instance.new("TextButton")
	unlockButton.Name = "LevelUnlockButton"
	unlockButton.Size = UDim2.new(0, 200, 0, 44)
	unlockButton.Position = UDim2.new(0.5, 0, 1, -60)
	unlockButton.AnchorPoint = Vector2.new(0.5, 1)
	unlockButton.BackgroundColor3 = COLORS.ShopButton
	unlockButton.Text = "ENTER LEVEL 2"
	unlockButton.TextColor3 = COLORS.White
	unlockButton.TextSize = 16
	unlockButton.Font = Enum.Font.GothamBold
	unlockButton.BorderSizePixel = 0
	unlockButton.Parent = unlockPanel
	elements.LevelUnlockButton = unlockButton

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = unlockButton

	unlockButton.MouseButton1Click:Connect(function()
		HUDController.RequestLevelTransition()
	end)
end

function HUDController.ConnectEvents()
	-- Coin updates
	local coinEvent = ReplicatedStorage:WaitForChild("CoinUpdate")
	coinEvent.OnClientEvent:Connect(function(amount)
		HUDController.UpdateCoins(amount)
	end)

	-- HUD updates (wave, level, zombies, etc.)
	local hudEvent = ReplicatedStorage:WaitForChild("HUDUpdate")
	hudEvent.OnClientEvent:Connect(function(dataType, value)
		if dataType == "Wave" then
			HUDController.UpdateWave(value)
		elseif dataType == "Level" then
			HUDController.UpdateLevel(value)
		elseif dataType == "ZombiesRemaining" then
			HUDController.UpdateZombies(value)
		elseif dataType == "Coins" then
			HUDController.UpdateCoins(value)
		end
	end)

	-- Boss health updates
	local bossHealthEvent = ReplicatedStorage:WaitForChild("BossHealthUpdate")
	bossHealthEvent.OnClientEvent:Connect(function(currentHealth, maxHealth)
		HUDController.UpdateBossHealth(currentHealth, maxHealth)
	end)

	-- Level unlock notification
	local levelUnlockEvent = ReplicatedStorage:WaitForChild("LevelUnlock")
	levelUnlockEvent.OnClientEvent:Connect(function(level)
		HUDController.ShowLevelUnlock(level)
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

function HUDController.UpdateLevel(level)
	if elements.LevelLabel then
		elements.LevelLabel.Text = "Level: " .. tostring(level)
	end
end

function HUDController.UpdateZombies(count)
	if elements.ZombieLabel then
		elements.ZombieLabel.Text = "🧟 " .. tostring(count)
	end
end

function HUDController.UpdateBossHealth(currentHealth, maxHealth)
	if not elements.BossHealthBar or not elements.BossHealthFill or not elements.BossHealthLabel or not elements.BossHealthText then
		return
	end

	if maxHealth <= 0 or currentHealth <= 0 then
		elements.BossHealthBar.Visible = false
		elements.BossHealthLabel.Visible = false
		return
	end

	local ratio = math.clamp(currentHealth / maxHealth, 0, 1)
	elements.BossHealthFill.Size = UDim2.new(ratio, 0, 1, 0)
	elements.BossHealthText.Text = string.format("%d / %d", math.floor(currentHealth), math.floor(maxHealth))
	elements.BossHealthBar.Visible = true
	elements.BossHealthLabel.Visible = true
end

function HUDController.ShowLevelUnlock(level)
	if not elements.LevelUnlockOverlay or not elements.LevelUnlockTitle then
		return
	end

	elements.LevelUnlockTitle.Text = "LEVEL " .. tostring(level) .. " UNLOCKED"
	if elements.LevelUnlockText then
		elements.LevelUnlockText.Text = "You survived the boss wave. Press the button to enter Level " .. tostring(level) .. "."
	end

	if elements.LevelUnlockButton then
		elements.LevelUnlockButton.Text = "ENTER LEVEL " .. tostring(level)
		elements.LevelUnlockButton.Active = true
	end

	elements.LevelUnlockOverlay.Visible = true
end

function HUDController.HideLevelUnlock()
	if elements.LevelUnlockOverlay then
		elements.LevelUnlockOverlay.Visible = false
	end
end

function HUDController.RequestLevelTransition()
	HUDController.HideLevelUnlock()
	if elements.LevelUnlockButton then
		elements.LevelUnlockButton.Text = "ENTERING..."
		elements.LevelUnlockButton.Active = false
	end

	local requestEvent = ReplicatedStorage:FindFirstChild("RequestLevelTransition")
	if requestEvent then
		requestEvent:FireServer()
	end
end

function HUDController.ShowShopButton(visible)
	if elements.ShopButton then
		elements.ShopButton.Visible = visible
	end
end

function HUDController.HideHUD()
	if elements.HUDPanel then
		elements.HUDPanel.Visible = false
	end
end

function HUDController.ShowHUD()
	if elements.HUDPanel then
		elements.HUDPanel.Visible = true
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
