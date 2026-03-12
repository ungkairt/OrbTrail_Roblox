local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local character = script.Parent
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

local DISTANCE = 28
local SENSITIVITY = 0.35
local MIN_Y = -5
local MAX_Y = 75
local SIDE_OFFSET = 20

local angleX = 180
local angleY = 25
local isAltMode = false
local sideSign = -1

camera.CameraType = Enum.CameraType.Scriptable

-- Crosshair GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CameraGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = player.PlayerGui

local crossSize = 24
local crossThick = 2
local crossGap = 6

local crosshairFrame = Instance.new("Frame")
crosshairFrame.Size = UDim2.new(0, crossSize * 2, 0, crossSize * 2)
crosshairFrame.Position = UDim2.new(0.5, -crossSize, 0.5, -crossSize)
crosshairFrame.BackgroundTransparency = 1
crosshairFrame.Visible = true
crosshairFrame.Parent = screenGui

local function makeLine(w, h, x, y)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, w, 0, h)
	f.Position = UDim2.new(0.5, x, 0.5, y)
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BorderSizePixel = 0
	f.Parent = crosshairFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 2)
	c.Parent = f
	return f
end

makeLine(crossThick, crossSize - crossGap, -crossThick/2, -(crossSize - crossGap) - crossGap/2)
makeLine(crossThick, crossSize - crossGap, -crossThick/2, crossGap/2)
makeLine(crossSize - crossGap, crossThick, -(crossSize - crossGap) - crossGap/2, -crossThick/2)
makeLine(crossSize - crossGap, crossThick, crossGap/2, -crossThick/2)

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 4, 0, 4)
dot.Position = UDim2.new(0.5, -2, 0.5, -2)
dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dot.BorderSizePixel = 0
dot.Parent = crosshairFrame
local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot

UserInputService.MouseIconEnabled = false
UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
_G.isAltMode = false

UserInputService.InputBegan:Connect(function(input, gpe)
	if not gpe then
		if input.KeyCode == Enum.KeyCode.LeftAlt or input.KeyCode == Enum.KeyCode.RightAlt then
			isAltMode = not isAltMode
			_G.isAltMode = isAltMode
			UserInputService.MouseIconEnabled = isAltMode
			crosshairFrame.Visible = not isAltMode
			if isAltMode then
				local savedCFrame = camera.CFrame
				player.CameraMaxZoomDistance = DISTANCE
				player.CameraMinZoomDistance = DISTANCE
				camera.CameraType = Enum.CameraType.Custom
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				camera.CFrame = savedCFrame
			else
				player.CameraMaxZoomDistance = MAX_DISTANCE  -- คืนให้ scroll ได้
				player.CameraMinZoomDistance = MIN_DISTANCE
				camera.CameraType = Enum.CameraType.Scriptable
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
				local _, yaw, _ = camera.CFrame:ToEulerAnglesYXZ()
				angleX = math.deg(yaw) + 180
				-- sync DISTANCE จากกล้อง Roblox
				DISTANCE = math.clamp(
					(camera.CFrame.Position - humanoidRootPart.Position).Magnitude,
					MIN_DISTANCE, MAX_DISTANCE
				)
			end
		end

		-- เพิ่มกลับเข้ามา
		if input.KeyCode == Enum.KeyCode.Q then
			sideSign = sideSign * -1
		end
	end
end)

-- ค่า zoom
local MIN_DISTANCE = 10
local MAX_DISTANCE = 50

-- scroll zoom
UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		if isAltMode then return end
		DISTANCE = math.clamp(DISTANCE - input.Position.Z * 3, MIN_DISTANCE, MAX_DISTANCE)
	end
	if isAltMode then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	angleX = angleX - input.Delta.X * SENSITIVITY
	angleY = math.clamp(angleY + input.Delta.Y * SENSITIVITY, MIN_Y, MAX_Y)
end)

RunService.RenderStepped:Connect(function()
	if isAltMode then return end

	local rootPos = humanoidRootPart.Position + Vector3.new(0, 1.5, 0)
	local radX = math.rad(angleX)
	local radY = math.rad(angleY)

	local forward = Vector3.new(
		math.sin(radX) * math.cos(radY),
		math.sin(radY),
		math.cos(radX) * math.cos(radY)
	)

	local right = Vector3.new(
		math.cos(radX),
		0,
		-math.sin(radX)
	).Unit

	local sideOffset = right * SIDE_OFFSET * sideSign
	local camPos = rootPos + forward * DISTANCE + sideOffset
	local lookTarget = rootPos + sideOffset * 0.3

	camera.CFrame = CFrame.lookAt(camPos, lookTarget)
end)