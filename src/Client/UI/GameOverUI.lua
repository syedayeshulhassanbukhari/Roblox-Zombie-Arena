--[[
	GameOverUI (Client ModuleScript)
	Displays the Game Over screen with stats:
	  - Highest Wave
	  - Coins Earned
	  - Wave Reached this run
	  - Restart button
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local GameOverUI = {}

local screenGui = nil
local gameOverFrame = nil
local player = Players.LocalPlayer

local COLORS = {
	Panel = Color3.fromRGB(15, 15, 25),
	Header = Color3.fromRGB(180, 30, 30),
	White = Color3.fromRGB(255, 255, 255),
	Gold = Color3.fromRGB(255, 215, 0),
	LightGray = Color3.fromRGB(180, 180, 200),
	Green = Color3.fromRGB(76, 209, 55),
}

function GameOverUI.Init(gui)
	screenGui = gui
	GameOverUI.CreatePanel()
	GameOverUI.ConnectEvents()
end

function GameOverUI.CreatePanel()
	-- Full screen dark overlay
	local overlay = Instance.new("Frame")
	overlay.Name = "GameOverOverlay"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	overlay.BackgroundTransparency = 0.4
	overlay.BorderSizePixel = 0
	overlay.Visible = false
	overlay.ZIndex = 10
	overlay.Parent = screenGui

	gameOverFrame = Instance.new("Frame")
	gameOverFrame.Name = "GameOverPanel"
	gameOverFrame.Size = UDim2.new(0, 360, 0, 340)
	gameOverFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	gameOverFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	gameOverFrame.BackgroundColor3 = COLORS.Panel
	gameOverFrame.BackgroundTransparency = 0.05
	gameOverFrame.BorderSizePixel = 0
	gameOverFrame.Visible = false
	gameOverFrame.ZIndex = 11
	gameOverFrame.Parent = screenGui

	local frameCorner = Instance.new("UICorner")
	frameCorner.CornerRadius = UDim.new(0, 16)
	frameCorner.Parent = gameOverFrame

	local frameStroke = Instance.new("UIStroke")
	frameStroke.Color = Color3.fromRGB(180, 30, 30)
	frameStroke.Thickness = 2
	frameStroke.Parent = gameOverFrame

	-- GAME OVER title
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0, 60)
	title.BackgroundColor3 = COLORS.Header
	title.BackgroundTransparency = 0.2
	title.Text = "💀 GAME OVER"
	title.TextColor3 = COLORS.White
	title.TextSize = 28
	title.Font = Enum.Font.GothamBlack
	title.ZIndex = 12
	title.Parent = gameOverFrame

	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 16)
	titleCorner.Parent = title

	-- Stats labels
	local statNames = {"Wave Reached", "Highest Wave", "Coins Earned"}
	local statKeys = {"WaveReached", "HighestWave", "CoinsEarned"}

	for i, name in ipairs(statNames) do
		local yPos = 80 + (i - 1) * 50

		local label = Instance.new("TextLabel")
		label.Name = "StatName_" .. statKeys[i]
		label.Size = UDim2.new(0.5, -10, 0, 22)
		label.Position = UDim2.new(0, 20, 0, yPos)
		label.BackgroundTransparency = 1
		label.Text = name
		label.TextColor3 = COLORS.LightGray
		label.TextSize = 16
		label.Font = Enum.Font.GothamBold
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 12
		label.Parent = gameOverFrame

		local value = Instance.new("TextLabel")
		value.Name = "StatValue_" .. statKeys[i]
		value.Size = UDim2.new(0.5, -20, 0, 22)
		value.Position = UDim2.new(0.5, 0, 0, yPos)
		value.BackgroundTransparency = 1
		value.Text = "0"
		value.TextColor3 = COLORS.Gold
		value.TextSize = 20
		value.Font = Enum.Font.GothamBlack
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.ZIndex = 12
		value.Parent = gameOverFrame
	end

	-- Restart hint
	local restartLabel = Instance.new("TextLabel")
	restartLabel.Name = "RestartHint"
	restartLabel.Size = UDim2.new(1, -20, 0, 30)
	restartLabel.Position = UDim2.new(0, 10, 1, -50)
	restartLabel.BackgroundTransparency = 1
	restartLabel.Text = "Respawning in 5 seconds..."
	restartLabel.TextColor3 = COLORS.LightGray
	restartLabel.TextSize = 14
	restartLabel.Font = Enum.Font.Gotham
	restartLabel.ZIndex = 12
	restartLabel.Parent = gameOverFrame
end

function GameOverUI.ConnectEvents()
	local gameOverEvent = ReplicatedStorage:WaitForChild("GameOver")
	gameOverEvent.OnClientEvent:Connect(function(stats)
		GameOverUI.Show(stats)
	end)
end

function GameOverUI.Show(stats)
	if not gameOverFrame then return end

	-- Update stats
	local waveVal = gameOverFrame:FindFirstChild("StatValue_WaveReached")
	if waveVal then waveVal.Text = tostring(stats.WaveReached or 0) end

	local highVal = gameOverFrame:FindFirstChild("StatValue_HighestWave")
	if highVal then highVal.Text = tostring(stats.HighestWave or 0) end

	local coinVal = gameOverFrame:FindFirstChild("StatValue_CoinsEarned")
	if coinVal then coinVal.Text = tostring(stats.CoinsEarned or 0) end

	-- Show overlay and panel
	local overlay = screenGui:FindFirstChild("GameOverOverlay")
	if overlay then overlay.Visible = true end
	gameOverFrame.Visible = true

	-- Auto-hide after 5 seconds (player will respawn)
	task.spawn(function()
		task.wait(5)
		GameOverUI.Hide()
	end)
end

function GameOverUI.Hide()
	if gameOverFrame then
		gameOverFrame.Visible = false
	end
	local overlay = screenGui:FindFirstChild("GameOverOverlay")
	if overlay then overlay.Visible = false end
end

return GameOverUI
