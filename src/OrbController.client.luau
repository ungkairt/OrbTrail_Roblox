local ReplicatedStorage = game:GetService("ReplicatedStorage")
local updateSegmentEvent = ReplicatedStorage:WaitForChild("UpdateSegmentCount")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = script.Parent
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local TailModule = require(script.Parent:WaitForChild("TailModule"))

local MAP_SIZE = 120
local COLLECT_RADIUS = 2.5

local orbs = {}

local function getRandomPosition()
	return Vector3.new(
		math.random(-MAP_SIZE, MAP_SIZE),
		3,
		math.random(-MAP_SIZE, MAP_SIZE)
	)
end

local function createOrb(position)
	local orb = Instance.new("Part")
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(1.5,1.5,1.5)
	orb.Material = Enum.Material.Neon
	orb.Color = Color3.fromRGB(255,200,0)
	orb.Anchored = true
	orb.CanCollide = false
	orb.Position = position or getRandomPosition()
	orb.Parent = workspace
	table.insert(orbs, orb)
end

-- เช็คระยะแทน Touched
RunService.Heartbeat:Connect(function()
	for i = #orbs, 1, -1 do
		local orb = orbs[i]
		if (humanoidRootPart.Position - orb.Position).Magnitude < COLLECT_RADIUS then
			table.remove(orbs, i)
			orb:Destroy()
			TailModule:AddSegment()
			updateSegmentEvent:FireServer(#TailModule.tailSegments)
		end
	end
end)

for i = 1, 20 do
	createOrb()
end