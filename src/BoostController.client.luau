local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")

local TailModule = require(script.Parent:WaitForChild("TailModule"))

local BOOST_SPEED = 32
local NORMAL_SPEED = 16
local BOOST_COST_RATE = 8
local boosting = false

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		boosting = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		boosting = false
	end
end)

RunService.RenderStepped:Connect(function(deltaTime)
	if boosting and #TailModule.tailSegments > 1 then
		humanoid.WalkSpeed = BOOST_SPEED
		if math.random() < deltaTime * BOOST_COST_RATE then
			TailModule:RemoveSegment()
		end
	else
		humanoid.WalkSpeed = NORMAL_SPEED
	end
end)