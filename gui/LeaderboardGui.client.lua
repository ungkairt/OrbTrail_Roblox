local Players = game:GetService("Players")
local player = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LeaderboardGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player.PlayerGui

local isCollapsed = false
local ROW_HEIGHT = 36
local HEADER_HEIGHT = 44
local MAX_PLAYERS = 10
local WIDTH = 260

-- Frame หลัก
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, WIDTH, 0, HEADER_HEIGHT + ROW_HEIGHT * MAX_PLAYERS + 12)
frame.Position = UDim2.new(1, -(WIDTH + 20), 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(8, 8, 18)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 170, 255)
stroke.Thickness = 1.5
stroke.Transparency = 0.2
stroke.Parent = frame

-- Gradient พื้นหลัง
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 15, 35)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 5, 15)),
})
gradient.Rotation = 135
gradient.Parent = frame

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
header.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
header.BackgroundTransparency = 0.3
header.BorderSizePixel = 0
header.Parent = frame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 14)
headerCorner.Parent = header

local headerGradient = Instance.new("UIGradient")
headerGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 180, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 80, 180)),
})
headerGradient.Rotation = 90
headerGradient.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "LEADERBOARD"
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- ปุ่มพับ
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 32, 0, 32)
toggleBtn.Position = UDim2.new(1, -40, 0.5, -16)
toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.BackgroundTransparency = 0.8
toggleBtn.BorderSizePixel = 0
toggleBtn.Text = "▲"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = header

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = toggleBtn

-- listFrame
local listFrame = Instance.new("Frame")
listFrame.Size = UDim2.new(1, -16, 1, -(HEADER_HEIGHT + 8))
listFrame.Position = UDim2.new(0, 8, 0, HEADER_HEIGHT + 4)
listFrame.BackgroundTransparency = 1
listFrame.ClipsDescendants = true
listFrame.Parent = frame

-- พับ/펼
toggleBtn.MouseButton1Click:Connect(function()
	isCollapsed = not isCollapsed
	if isCollapsed then
		frame:TweenSize(
			UDim2.new(0, WIDTH, 0, HEADER_HEIGHT),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quart,
			0.3,
			true
		)
		toggleBtn.Text = "▼"
	else
		frame:TweenSize(
			UDim2.new(0, WIDTH, 0, HEADER_HEIGHT + ROW_HEIGHT * MAX_PLAYERS + 12),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quart,
			0.3,
			true
		)
		toggleBtn.Text = "▲"
	end
end)

local RANK_COLORS = {
	Color3.fromRGB(255, 215, 0),   -- ทอง
	Color3.fromRGB(200, 200, 210), -- เงิน
	Color3.fromRGB(205, 120, 50),  -- ทองแดง
}

local function updateLeaderboard()
	for _, child in ipairs(listFrame:GetChildren()) do
		if child.Name == "Row" then child:Destroy() end
	end

	local playerList = Players:GetPlayers()
	table.sort(playerList, function(a, b)
		local aVal = a:FindFirstChild("leaderstats") and a.leaderstats.Segments.Value or 0
		local bVal = b:FindFirstChild("leaderstats") and b.leaderstats.Segments.Value or 0
		return aVal > bVal
	end)

	for i = 1, math.min(MAX_PLAYERS, #playerList) do
		local p = playerList[i]
		local segments = p:FindFirstChild("leaderstats") and p.leaderstats.Segments.Value or 0
		local isMe = p == player

		local row = Instance.new("Frame")
		row.Name = "Row"
		row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT - 4)
		row.Position = UDim2.new(0, 0, 0, (i - 1) * ROW_HEIGHT)
		row.BackgroundColor3 = isMe and Color3.fromRGB(0, 220, 100) or Color3.fromRGB(255, 255, 255)
		row.BackgroundTransparency = isMe and 0.7 or 0.9
		row.BorderSizePixel = 0
		row.Parent = listFrame

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		rowCorner.Parent = row

		-- เส้นขอบซ้ายถ้าเป็นตัวเอง
		if isMe then
			local leftBar = Instance.new("Frame")
			leftBar.Size = UDim2.new(0, 3, 1, -6)
			leftBar.Position = UDim2.new(0, 0, 0, 3)
			leftBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
			leftBar.BorderSizePixel = 0
			leftBar.Parent = row
			local lbCorner = Instance.new("UICorner")
			lbCorner.CornerRadius = UDim.new(0, 4)
			lbCorner.Parent = leftBar
		end

		-- อันดับ
		local rank = Instance.new("TextLabel")
		rank.Size = UDim2.new(0, 32, 1, 0)
		rank.Position = UDim2.new(0, 6, 0, 0)
		rank.BackgroundTransparency = 1
		rank.TextColor3 = RANK_COLORS[i] or Color3.fromRGB(160, 160, 180)
		rank.Text = "#" .. i
		rank.TextSize = 13
		rank.Font = Enum.Font.GothamBold
		rank.Parent = row

		-- ชื่อ
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, -90, 1, 0)
		nameLabel.Position = UDim2.new(0, 38, 0, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.TextColor3 = isMe and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 235)
		nameLabel.Text = p.Name
		nameLabel.TextSize = 13
		nameLabel.Font = Enum.Font.Gotham
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		nameLabel.Parent = row

		-- คะแนน + icon
		local scoreLabel = Instance.new("TextLabel")
		scoreLabel.Size = UDim2.new(0, 50, 1, 0)
		scoreLabel.Position = UDim2.new(1, -54, 0, 0)
		scoreLabel.BackgroundTransparency = 1
		scoreLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
		scoreLabel.Text = segments .. " orb"
		scoreLabel.TextSize = 12
		scoreLabel.Font = Enum.Font.GothamBold
		scoreLabel.TextXAlignment = Enum.TextXAlignment.Right
		scoreLabel.Parent = row
	end
end

while true do
	updateLeaderboard()
	task.wait(1)
end