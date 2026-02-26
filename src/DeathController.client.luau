local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = script.Parent
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local TailModule = require(script.Parent:WaitForChild("TailModule"))

local DEATH_COOLDOWN = false

-- รอให้ TailController สร้าง leadPart ก่อน
local leadPart = workspace:WaitForChild("TailLeadPart")

local function spawnDeathOrb(position)
	local orb = Instance.new("Part")
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(1.5,1.5,1.5)
	orb.Material = Enum.Material.Neon
	orb.Color = Color3.fromRGB(255, 100, 0)
	orb.Anchored = false
	orb.CanCollide = false
	orb.Position = position
	orb.Parent = workspace

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = Vector3.new(
		math.random(-20,20),
		math.random(5,25),
		math.random(-20,20)
	)
	bodyVelocity.MaxForce = Vector3.new(1e5,1e5,1e5)
	bodyVelocity.Parent = orb

	game:GetService("Debris"):AddItem(bodyVelocity, 0.2)
end

local function explodeIntoOrbs()
	for _, segment in ipairs(TailModule.tailSegments) do
		spawnDeathOrb(segment.Position)
		segment:Destroy()
	end
	TailModule.tailSegments = {}
	TailModule.segmentVelocities = {}
end

local function checkSelfCollision()
	for _, segment in ipairs(TailModule.tailSegments) do
		if (humanoidRootPart.Position - segment.Position).Magnitude < 2 then
			return true
		end
	end
	return false
end

--[[
RunService.Heartbeat:Connect(function()
	if DEATH_COOLDOWN then return end
	if checkSelfCollision() then
		DEATH_COOLDOWN = true
		explodeIntoOrbs()
		task.delay(1, function()
			DEATH_COOLDOWN = false
		end)
	end
end)
]]