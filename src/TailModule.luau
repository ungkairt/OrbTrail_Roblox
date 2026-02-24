local TailModule = {}
TailModule.tailSegments = {}
TailModule.segmentVelocities = {}

function TailModule:Initialize(character)
	self.character = character
	self.root = character:WaitForChild("HumanoidRootPart")
end

function TailModule:AddSegment()

	local spacing = 3
	local VIRTUAL_OFFSET = 3 -- จำนวนช่องว่างด้านหน้า

	local part = Instance.new("Part")
	part.Size = Vector3.new(1,1,1)
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = Color3.fromRGB(0,170,255)
	part.Anchored = true
	part.CanCollide = false
	part.Parent = workspace

	-- 🔥 index จริง + offset เสมอ
	local index = #self.tailSegments + VIRTUAL_OFFSET + 1
	local offsetDistance = spacing * index

	local spawnPosition =
		self.root.Position
	- self.root.CFrame.LookVector * offsetDistance

	part.Position = spawnPosition

	table.insert(self.tailSegments, part)
	table.insert(self.segmentVelocities, Vector3.zero)
end


function TailModule:RemoveSegment()
	if #self.tailSegments <= 0 then return end
	local last = table.remove(self.tailSegments)
	table.remove(self.segmentVelocities)
	if last then
		last:Destroy()
	end
end

return TailModule