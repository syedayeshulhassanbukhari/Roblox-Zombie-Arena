--[[
	Main.client.lua
	Entry point for all client-side systems.
	Initializes UI controllers and weapon controller.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Create the main ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ZombieArenaUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Wait for all RemoteEvents to exist before loading UI
ReplicatedStorage:WaitForChild("AttackZombie", 30)
ReplicatedStorage:WaitForChild("CoinUpdate", 30)
ReplicatedStorage:WaitForChild("HUDUpdate", 30)
ReplicatedStorage:WaitForChild("WaveBanner", 30)
ReplicatedStorage:WaitForChild("LevelUnlock", 30)
ReplicatedStorage:WaitForChild("BossHealthUpdate", 30)
ReplicatedStorage:WaitForChild("RequestLevelTransition", 30)
ReplicatedStorage:WaitForChild("ShopToggle", 30)
ReplicatedStorage:WaitForChild("PurchaseRequest", 30)
ReplicatedStorage:WaitForChild("PurchaseResult", 30)
ReplicatedStorage:WaitForChild("GameOver", 30)
ReplicatedStorage:WaitForChild("HitFeedback", 30)

-- Load all client modules
local clientRoot = script.Parent

local HUDController = require(clientRoot.UI.HUDController)
local WaveUI       = require(clientRoot.UI.WaveUI)
local ShopUI       = require(clientRoot.UI.ShopUI)
local GameOverUI   = require(clientRoot.UI.GameOverUI)
local WeaponController = require(clientRoot.Weapons.WeaponController)

-- Initialize UI modules with the shared ScreenGui
HUDController.Init(screenGui)
WaveUI.Init(screenGui)
ShopUI.Init(screenGui)
GameOverUI.Init(screenGui)

-- Initialize weapon controller (wires Tool.Activated → RemoteEvent)
WeaponController.Init()

-- Wire the Shop button in the HUD to open the ShopUI
local shopBtn = HUDController.GetShopButton()
if shopBtn then
	shopBtn.MouseButton1Click:Connect(function()
		ShopUI.SetVisible(true)
	end)
end

-- Show Shop button only during intermission (ShopToggle event)
local shopToggle = ReplicatedStorage:WaitForChild("ShopToggle")
shopToggle.OnClientEvent:Connect(function(isOpen)
	HUDController.ShowShopButton(isOpen)
end)

print("[Client] Zombie Arena client initialized.")
