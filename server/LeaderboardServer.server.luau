local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- สร้าง RemoteEvent
local updateSegmentEvent = Instance.new("RemoteEvent")
updateSegmentEvent.Name = "UpdateSegmentCount"
updateSegmentEvent.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(function(player)
	-- leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local segments = Instance.new("IntValue")
	segments.Name = "Segments"
	segments.Value = 0
	segments.Parent = leaderstats
end)

updateSegmentEvent.OnServerEvent:Connect(function(player, count)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		leaderstats.Segments.Value = count
	end
end)