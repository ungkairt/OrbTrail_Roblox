local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local character = script.Parent
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local TailModule = require(script.Parent:WaitForChild("TailModule"))

local FireAttack = ReplicatedStorage:WaitForChild("FireAttack")
local OrbDropped = ReplicatedStorage:WaitForChild("OrbDropped")

local MAX_CHARGE = 5
local SMALL_SIZE = 1.5
local BIG_SIZE = 1.5 * (5 ^ (1/3)) * 2
local SHOOT_POWER = 200

local isCharging = false
local chargeStart = 0

-- Charge bar
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AttackGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player.PlayerGui

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0, 200, 0, 16)
barBg.Position = UDim2.new(0.5, -100, 1, -60)
barBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
barBg.BorderSizePixel = 0
barBg.Visible = false
barBg.Parent = screenGui

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 8)
barCorner.Parent = barBg

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
barFill.BorderSizePixel = 0
barFill.Parent = barBg

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 8)
fillCorner.Parent = barFill

local barLabel = Instance.new("TextLabel")
barLabel.Size = UDim2.new(1, 0, 1, 0)
barLabel.BackgroundTransparency = 1
barLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
barLabel.TextSize = 11
barLabel.Font = Enum.Font.GothamBold
barLabel.Text = "CHARGE"
barLabel.Parent = barBg

local function fireOrb(isCharged)
	if #TailModule.tailSegments < 1 then return end

	local firstSegment = table.remove(TailModule.tailSegments, 1)
	table.remove(TailModule.segmentVelocities, 1)
	if not firstSegment then return end

	local orbPos = firstSegment.Position
	firstSegment:Destroy()

	local size = isCharged and BIG_SIZE or SMALL_SIZE
	local dropCount = isCharged and 5 or 1

	local projectile = Instance.new("Part")
	projectile.Shape = Enum.PartType.Ball
	projectile.Size = Vector3.new(size, size, size)
	projectile.Material = Enum.Material.Neon
	projectile.Color = isCharged
		and Color3.fromRGB(255, 100, 0)
		or Color3.fromRGB(0, 170, 255)
	projectile.CanCollide = false
	projectile.Anchored = false
	projectile.Position = orbPos
	projectile.Parent = workspace

	local direction = (mouse.Hit.Position - orbPos).Unit
	local bv = Instance.new("BodyVelocity")
	bv.Velocity = direction * SHOOT_POWER
	bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bv.Parent = projectile

	game:GetService("Debris"):AddItem(bv, 0.5)
	FireAttack:FireServer(projectile, dropCount)

	task.delay(5, function()
		if projectile and projectile.Parent then
			projectile.Anchored = true
		end
	end)
end

mouse.Button1Down:Connect(function()
	if _G.isAltMode then return end
	if #TailModule.tailSegments < 1 then return end
	isCharging = true
	chargeStart = tick()
	barBg.Visible = true
end)

mouse.Button1Up:Connect(function()
	if not isCharging then return end
	isCharging = false
	barBg.Visible = false
	barFill.Size = UDim2.new(0, 0, 1, 0)

	local chargeTime = tick() - chargeStart
	local isCharged = chargeTime >= MAX_CHARGE
	fireOrb(isCharged)
end)

RunService.RenderStepped:Connect(function()
	if not isCharging then return end
	local chargeTime = math.min(tick() - chargeStart, MAX_CHARGE)
	local ratio = chargeTime / MAX_CHARGE
	barFill.Size = UDim2.new(ratio, 0, 1, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(
		math.floor(ratio * 255),
		math.floor((1 - ratio) * 200),
		255 - math.floor(ratio * 200)
	)
end)

OrbDropped.OnClientEvent:Connect(function(dropCount)
	for i = 1, dropCount do
		if #TailModule.tailSegments == 0 then break end
		local last = table.remove(TailModule.tailSegments)
		table.remove(TailModule.segmentVelocities)
		if last then
			last.Anchored = false
			local bv = Instance.new("BodyVelocity")
			bv.Velocity = Vector3.new(
				math.random(-20, 20),
				math.random(10, 25),
				math.random(-20, 20)
			)
			bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			bv.Parent = last
			game:GetService("Debris"):AddItem(bv, 0.3)
			task.delay(3, function()
				if last and last.Parent then
					last.Anchored = true
				end
			end)
		end
	end
end)