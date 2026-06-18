local Players = game:GetService("Players")

local GameManager = script.Parent
local WaveManager = require(GameManager.WaveManager)
local ZombieManager = require(GameManager.ZombieManager)
local WeaponManager = require(GameManager.WeaponManager)

print("[GameLoop] Initializing Zombie Arena Core Loop...")

WeaponManager.Init()

-- Connect the managers
ZombieManager.OnAllZombiesDead = function()
	WaveManager.OnWaveComplete()
end

-- Wait for a player to join before starting
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		
		-- Set Health
		humanoid.MaxHealth = 100
		humanoid.Health = 100
		
		-- Handle Death
		humanoid.Died:Connect(function()
			print("[GameLoop] Player " .. player.Name .. " has died! GAME OVER.")
			-- TODO: Trigger Game Over UI and reset game
		end)
	end)

	-- Start the first intermission or wave immediately
	if WaveManager.CurrentWave == 0 then
		print("[GameLoop] Player " .. player.Name .. " joined! Starting game loop...")
		
		-- Small delay to let the player load in properly
		task.wait(2)
		
		WaveManager.StartIntermission()
	end
end)
