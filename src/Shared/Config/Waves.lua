local Waves = {}

function Waves.GetZombieCount(waveNumber)
	if waveNumber == 1 then
		return 5
	elseif waveNumber == 2 then
		return 8
	elseif waveNumber == 3 then
		return 12
	elseif waveNumber == 4 then
		return 16
	elseif waveNumber == 5 then
		return 20
	else
		return waveNumber * 5
	end
end

return Waves
