local UserInputService = game:GetService("UserInputService")
local TailModule = require(script.Parent:WaitForChild("TailModule"))

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.Q then
		TailModule:AddSegment()
	end
	if input.KeyCode == Enum.KeyCode.E then
		TailModule:RemoveSegment()
	end
end)