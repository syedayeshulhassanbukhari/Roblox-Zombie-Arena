local Waves = {}

function Waves.GetZombieCount(waveNumber, level)
	level = level or 1

	if level == 1 then
		if waveNumber == 1 then
			return 5
		elseif waveNumber == 2 then
			return 8
		elseif waveNumber == 3 then
			return 12
		elseif waveNumber == 4 then
			return 16
		elseif waveNumber == 5 then
			-- Boss wave: 1 boss + 10 supporting simple zombies
			return 11
		else
			return waveNumber * 5
		end
	elseif level == 2 then
		if waveNumber == 1 then
			return 10
		elseif waveNumber == 2 then
			return 16
		elseif waveNumber == 3 then
			return 22
		elseif waveNumber == 4 then
			return 28
		elseif waveNumber == 5 then
			-- Tougher boss wave for Level 2
			return 14
		else
			return waveNumber * 6
		end
	else
		return waveNumber * 5
	end
end

return Waves
