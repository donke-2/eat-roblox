local shop = game.ReplicatedStorage:WaitForChild("tpShop")
local destination = workspace:WaitForChild("destination")

shop.OnServerEvent:Connect(function(player)
	local character = player.Character
	if character then
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = destination.CFrame + Vector3.new(0, 3, 0)
		end
	end
end)