local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local FireAttack = Instance.new("RemoteEvent")
FireAttack.Name = "FireAttack"
FireAttack.Parent = ReplicatedStorage

local OrbDropped = Instance.new("RemoteEvent")
OrbDropped.Name = "OrbDropped"
OrbDropped.Parent = ReplicatedStorage

local HIT_RADIUS = 4

FireAttack.OnServerEvent:Connect(function(attacker, projectile, dropCount)
	if not projectile or not projectile.Parent then return end

	local connection
	connection = RunService.Heartbeat:Connect(function()
		if not projectile or not projectile.Parent then
			connection:Disconnect()
			return
		end

		for _, target in ipairs(Players:GetPlayers()) do
			if target == attacker then continue end
			local targetChar = target.Character
			if not targetChar then continue end
			local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
			if not targetRoot then continue end

			if (projectile.Position - targetRoot.Position).Magnitude < HIT_RADIUS then
				connection:Disconnect()
				OrbDropped:FireClient(target, dropCount)
				projectile.Anchored = true
				break
			end
		end
	end)

	task.delay(5, function()
		if connection then connection:Disconnect() end
	end)
end)