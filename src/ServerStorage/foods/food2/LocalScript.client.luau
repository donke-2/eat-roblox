local remoteEvent = game.ReplicatedStorage:WaitForChild("addFat")
local tool = script.Parent
local debounce = false

tool.Activated:Connect(function()
	if debounce then return end
	debounce = true

	remoteEvent:FireServer()

	task.wait(0.1)
	debounce = false
end)