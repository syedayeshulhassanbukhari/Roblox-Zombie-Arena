--[[
	WaveUI (Client ModuleScript)
	Displays large wave banners in the center of the screen.
	Examples: "WAVE 1", "INTERMISSION", "WAVE COMPLETE! +100 COINS"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WaveUI = {}

local screenGui = nil
local bannerLabel = nil

function WaveUI.Init(gui)
	screenGui = gui

	-- Create banner label (centered, large text, hidden by default)
	bannerLabel = Instance.new("TextLabel")
	bannerLabel.Name = "WaveBanner"
	bannerLabel.Size = UDim2.new(0.8, 0, 0, 60)
	bannerLabel.Position = UDim2.new(0.5, 0, 0.2, 0)
	bannerLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	bannerLabel.BackgroundTransparency = 1
	bannerLabel.Text = ""
	bannerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	bannerLabel.TextSize = 42
	bannerLabel.Font = Enum.Font.GothamBlack
	bannerLabel.TextStrokeTransparency = 0.3
	bannerLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	bannerLabel.Visible = false
	bannerLabel.Parent = screenGui

	-- Listen for wave banner events
	local bannerEvent = ReplicatedStorage:WaitForChild("WaveBanner")
	bannerEvent.OnClientEvent:Connect(function(text, duration)
		WaveUI.ShowBanner(text, duration)
	end)
end

function WaveUI.ShowBanner(text, duration)
	if not bannerLabel then return end
	duration = duration or 3

	bannerLabel.Text = text
	bannerLabel.Visible = true
	bannerLabel.TextTransparency = 0
	bannerLabel.TextStrokeTransparency = 0.3

	-- Determine color based on content
	if string.find(text, "WAVE") and string.find(text, "COMPLETE") then
		bannerLabel.TextColor3 = Color3.fromRGB(255, 215, 0) -- Gold for completion
	elseif string.find(text, "INTERMISSION") then
		bannerLabel.TextColor3 = Color3.fromRGB(100, 200, 255) -- Blue for intermission
	else
		bannerLabel.TextColor3 = Color3.fromRGB(255, 80, 80) -- Red for wave start
	end

	-- Scale-in animation
	bannerLabel.TextSize = 20
	task.spawn(function()
		for i = 20, 42, 2 do
			bannerLabel.TextSize = i
			task.wait(0.02)
		end
	end)

	-- Auto-hide after duration
	task.spawn(function()
		task.wait(duration)

		-- Fade out
		for i = 0, 10 do
			bannerLabel.TextTransparency = i / 10
			bannerLabel.TextStrokeTransparency = 0.3 + (i / 15)
			task.wait(0.05)
		end

		bannerLabel.Visible = false
	end)
end

return WaveUI
