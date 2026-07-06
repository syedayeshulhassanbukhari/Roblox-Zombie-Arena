local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ZombieAI = {}
ZombieAI.__index = ZombieAI

-- AI Configuration constants
local DETECTION_RANGE = 100
local ATTACK_RANGE = 4
local ATTACK_COOLDOWN = 1
local PATH_RECALC_TIME = 1.5 -- Seconds

function ZombieAI.new(zombieModel, stats)
	local self = setmetatable({}, ZombieAI)
	
	self.Model = zombieModel
	self.Humanoid = zombieModel:FindFirstChildOfClass("Humanoid")
	if not self.Humanoid then
		self.Humanoid = zombieModel:WaitForChild("Humanoid", 5)
	end
	if not self.Humanoid then
		error("[ZombieAI] No Humanoid found for zombie: " .. zombieModel.Name)
	end
	
	-- Get root part with fallbacks
	local rootPart = zombieModel:FindFirstChild("HumanoidRootPart")
		or zombieModel.PrimaryPart
		or zombieModel:FindFirstChild("Torso")
		or zombieModel:FindFirstChild("UpperTorso")
	
	if not rootPart then
		warn("[ZombieAI] No root part found for zombie: " .. zombieModel.Name)
		-- Use first BasePart as fallback
		for _, part in ipairs(zombieModel:GetDescendants()) do
			if part:IsA("BasePart") then
				rootPart = part
				break
			end
		end
	end
	
	self.HumanoidRootPart = rootPart
	self.Stats = stats
	
	-- Prevent player network ownership from causing physics stuttering
	if self.HumanoidRootPart then
		self.HumanoidRootPart:SetNetworkOwner(nil)
	end
	
	-- Apply stats
	self.Humanoid.MaxHealth = stats.Health
	self.Humanoid.Health = stats.Health
	self.Humanoid.WalkSpeed = stats.WalkSpeed
	
	self.LastAttackTime = 0
	self.CurrentTarget = nil
	self.IsActive = true
	self.Path = PathfindingService:CreatePath({
		AgentRadius = 2,
		AgentHeight = 5,
		AgentCanJump = true,
		AgentCanClimb = false,
		WaypointSpacing = 4,
	})
	
	-- Cleanup on death
	self.Humanoid.Died:Connect(function()
		self.IsActive = false
		task.wait(2)
		self.Model:Destroy()
	end)
	
	-- Start AI loop
	task.spawn(function()
		self:AILoop()
	end)
	
	return self
end

function ZombieAI:GetClosestPlayer()
	local closestPlayer = nil
	local shortestDistance = DETECTION_RANGE
	
	if not self.HumanoidRootPart then return nil end
	
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
			local hrp = player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp then
				local distance = (self.HumanoidRootPart.Position - hrp.Position).Magnitude
				if distance < shortestDistance then
					shortestDistance = distance
					closestPlayer = player
				end
			end
		end
	end
	
	return closestPlayer
end

function ZombieAI:Attack(targetPlayer)
	local currentTime = os.clock()
	if currentTime - self.LastAttackTime >= ATTACK_COOLDOWN then
		self.LastAttackTime = currentTime
		print("[ZombieAI] " .. self.Model.Name .. " attacked " .. targetPlayer.Name .. " for " .. self.Stats.Damage .. " damage!")
		
		local humanoid = targetPlayer.Character and targetPlayer.Character:FindFirstChild("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid:TakeDamage(self.Stats.Damage)
		end
	end
end

function ZombieAI:AILoop()
	while self.IsActive do
		self.CurrentTarget = self:GetClosestPlayer()
		
		if self.CurrentTarget and self.CurrentTarget.Character and self.CurrentTarget.Character:FindFirstChild("HumanoidRootPart") and self.HumanoidRootPart then
			local targetPos = self.CurrentTarget.Character.HumanoidRootPart.Position
			local distance = (self.HumanoidRootPart.Position - targetPos).Magnitude
			
			if distance <= ATTACK_RANGE then
				-- Stop moving and attack
				self.Humanoid:MoveTo(self.HumanoidRootPart.Position)
				self:Attack(self.CurrentTarget)
				task.wait(0.2)
			else
				-- Pathfind to player
				local success, errorMessage = pcall(function()
					self.Path:ComputeAsync(self.HumanoidRootPart.Position, targetPos)
				end)
				
				if success and self.Path.Status == Enum.PathStatus.Success then
					local waypoints = self.Path:GetWaypoints()
					
					for i, waypoint in ipairs(waypoints) do
						if not self.IsActive then break end
						if i == 1 then continue end -- Skip start position
						
						if waypoint.Action == Enum.PathWaypointAction.Jump then
							self.Humanoid.Jump = true
						end
						
						self.Humanoid:MoveTo(waypoint.Position)
						
						local reached = false
						local connection
						connection = self.Humanoid.MoveToFinished:Connect(function()
							reached = true
						end)
						
						local timeWaited = 0
						while not reached and timeWaited < 2 do
							task.wait(0.1)
							timeWaited += 0.1
							
							-- Responsive path recalculation: check if player moved while we are walking
							if self.CurrentTarget and self.CurrentTarget.Character and self.CurrentTarget.Character:FindFirstChild("HumanoidRootPart") and self.HumanoidRootPart then
								local newTargetPos = self.CurrentTarget.Character.HumanoidRootPart.Position
								if (newTargetPos - targetPos).Magnitude > 5 then
									break
								end
								
								if (self.HumanoidRootPart.Position - newTargetPos).Magnitude <= ATTACK_RANGE then
									break
								end
							else
								break
							end
						end
						
						connection:Disconnect()
						
						-- If we broke out early because the player moved or we reached the target, break the waypoint loop to recompute
						if not reached then
							break
						end
					end
				else
					-- If path fails, try moving directly
					self.Humanoid:MoveTo(targetPos)
					task.wait(0.5)
				end
			end
		else
			-- Idle behavior if no player found
			if self.HumanoidRootPart then
				self.Humanoid:MoveTo(self.HumanoidRootPart.Position)
			end
			task.wait(1)
		end
	end
end

return ZombieAI
