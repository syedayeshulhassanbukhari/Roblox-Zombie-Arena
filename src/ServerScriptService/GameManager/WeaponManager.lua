local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local WeaponsConfig = require(game.ReplicatedStorage.Shared.Config.Weapons)

local WeaponManager = {}
local lastAttackTimes = {}

function WeaponManager.GiveStartingWeapon(player)
	local weaponData = WeaponsConfig["Wooden Bat"]
	
	local tool = Instance.new("Tool")
	tool.Name = weaponData.Name
	tool.RequiresHandle = true
	
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.5, 3, 0.5)
	handle.BrickColor = BrickColor.new("Brown")
	handle.Material = Enum.Material.Wood
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	
	-- Roblox requires a LocalScript inside the Tool for the .Activated event to replicate to the server
	local dummyScript = Instance.new("LocalScript")
	dummyScript.Name = "ClientActivator"
	dummyScript.Parent = tool
	
	-- Handle attacks directly on the server for V1 simplicity
	tool.Activated:Connect(function()
		local character = player.Character
		if not character or not character:FindFirstChild("HumanoidRootPart") then return end
		
		local currentTime = os.clock()
		local lastAttack = lastAttackTimes[player.UserId] or 0
		
		if currentTime - lastAttack < weaponData.AttackCooldown then
			return -- Cooldown active
		end
		
		lastAttackTimes[player.UserId] = currentTime
		
		-- Find nearest zombie within range
		local hrp = character.HumanoidRootPart
		local closestZombie = nil
		local closestDistance = weaponData.Range
		
		local zombiesFolder = Workspace:FindFirstChild("Zombies")
		if zombiesFolder then
			for _, zombie in ipairs(zombiesFolder:GetChildren()) do
				local zHrp = zombie:FindFirstChild("HumanoidRootPart") :: BasePart?
				local zHum = zombie:FindFirstChild("Humanoid") :: Humanoid?
				
				if zHrp and zHum and zHum.Health > 0 then
					local distance = (hrp.Position - zHrp.Position).Magnitude
					if distance <= closestDistance then
						closestDistance = distance
						closestZombie = zombie
					end
				end
			end
		end
		
		if closestZombie then
			local zHum = closestZombie.Humanoid
			zHum:TakeDamage(weaponData.Damage)
			print("[WeaponManager] " .. player.Name .. " hit " .. closestZombie.Name .. " for " .. weaponData.Damage .. " damage!")
		end
	end)
	
	tool.Parent = player.Backpack
end

function WeaponManager.Init()
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			WeaponManager.GiveStartingWeapon(player)
		end)
	end)
end

return WeaponManager
