local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = script.Parent
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local TailModule = require(script.Parent:WaitForChild("TailModule"))
local OrbRepelModule = require(script.Parent:WaitForChild("OrbRepelModule"))
TailModule:Initialize(character)

local STIFFNESS = 0.08      -- ลดลง = ตามช้าลง นุ่มขึ้น
local DAMPING = 0.85        -- เพิ่มขึ้น = หยุดสั่นไวขึ้น
local HISTORY_SPACING = 10  -- ลดลง = orb แต่ละตัวชิดกันขึ้นดูเป็นสายมากขึ้น
local LEAD_OFFSET = 3
local BEHIND_DISTANCE = 4

local positionHistory = {}

-- สร้าง leadPart
local leadPart = Instance.new("Part")
leadPart.Size = Vector3.new(1,1,1)
leadPart.Anchored = true
leadPart.CanCollide = false
leadPart.Transparency = 1
leadPart.Name = "TailLeadPart"
leadPart.Position = humanoidRootPart.Position - humanoidRootPart.CFrame.LookVector * BEHIND_DISTANCE
leadPart.Parent = workspace

TailModule.leadPart = leadPart

local INITIAL_SEGMENT_COUNT = 5
for i = 1, INITIAL_SEGMENT_COUNT do
	TailModule:AddSegment()
end

RunService.RenderStepped:Connect(function(deltaTime)
	-- อัปเดต leadPart ก่อน
	local behindPosition = humanoidRootPart.Position - humanoidRootPart.CFrame.LookVector * BEHIND_DISTANCE
	local moveForce = (behindPosition - leadPart.Position) * 0.12
	leadPart.Position = leadPart.Position + moveForce

	-- บันทึก leadPart แทน humanoidRootPart
	table.insert(positionHistory, 1, leadPart.Position)

	local HEAD_OFFSET = 3
	local maxHistory = (#TailModule.tailSegments + HEAD_OFFSET) * HISTORY_SPACING
	if #positionHistory > maxHistory then
		table.remove(positionHistory)
	end

	for i, segment in ipairs(TailModule.tailSegments) do
		local historyIndex = i * HISTORY_SPACING
		local targetPos = positionHistory[historyIndex]

		if targetPos then
			local currentPos = segment.Position
			local velocity = TailModule.segmentVelocities[i]

			local force = (targetPos - currentPos) * STIFFNESS
			velocity += force * (deltaTime * 60) -- normalize ตาม framerate
			velocity *= DAMPING
			currentPos += velocity * (deltaTime * 60)

			TailModule.segmentVelocities[i] = velocity
			segment.Position = currentPos
		end
	end
	OrbRepelModule:Update(TailModule.tailSegments)
end)