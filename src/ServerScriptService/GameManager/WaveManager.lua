local WaveManager = {}

local WavesConfig = require(game.ReplicatedStorage.Shared.Config.Waves)
local ZombieManager = require(script.Parent.ZombieManager)

WaveManager.CurrentWave = 0
WaveManager.IsIntermission = false
WaveManager.IntermissionTime = 15

function WaveManager.StartIntermission()
	print("[WaveManager] Intermission started! Next wave in " .. WaveManager.IntermissionTime .. " seconds.")
	WaveManager.IsIntermission = true
	
	-- Simulation of intermission wait (shortened for testing to 3s)
	task.wait(3) 
	
	WaveManager.StartNextWave()
end

function WaveManager.StartNextWave()
	WaveManager.IsIntermission = false
	WaveManager.CurrentWave += 1
	print("[WaveManager] --- WAVE " .. WaveManager.CurrentWave .. " STARTED! ---")
	
	local zombiesToSpawn = WavesConfig.GetZombieCount(WaveManager.CurrentWave)
	ZombieManager.SpawnZombies(zombiesToSpawn, WaveManager.CurrentWave)
end

function WaveManager.OnWaveComplete()
	print("[WaveManager] Wave " .. WaveManager.CurrentWave .. " completed!")
	-- TODO: Reward manager should grant wave completion coins here
	
	WaveManager.StartIntermission()
end

return WaveManager
