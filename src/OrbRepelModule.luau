local OrbRepelModule = {}

local REPEL_RADIUS = 2   -- ระยะที่จะเริ่มผลักกัน
--local REPEL_STRENGTH = 0.3 -- ความแรงในการผลัก
local REPEL_STRENGTH = 0.5
function OrbRepelModule:Update(tailSegments)
	for i, segA in ipairs(tailSegments) do
		for j, segB in ipairs(tailSegments) do
			if i == j then continue end

			local diff = segA.Position - segB.Position
			local dist = diff.Magnitude

			if dist < REPEL_RADIUS and dist > 0 then
				local pushDir = diff.Unit
				local strength = (REPEL_RADIUS - dist) / REPEL_RADIUS * REPEL_STRENGTH
				segA.Position = segA.Position + pushDir * strength
			end
		end
	end
end

return OrbRepelModule