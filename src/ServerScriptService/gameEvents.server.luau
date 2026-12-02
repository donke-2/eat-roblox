
-- services 
local replicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- game events
local remoteGain = replicatedStorage:WaitForChild("addFat")
local remoteRebirth = replicatedStorage:WaitForChild("rebirth")
local baseAC = replicatedStorage:WaitForChild("baseAC")

-- shop events
local buyFood = replicatedStorage:WaitForChild("buyFood")
local equipEvent = replicatedStorage:WaitForChild("equip")
local toolsFolder = ServerStorage:WaitForChild("foods")

local invUpdateEvent = replicatedStorage:WaitForChild("InvUpdateEvent")

-- inventory 
local PlayerInventory = require(replicatedStorage:WaitForChild("invSys"))
local owned = PlayerInventory.owned

local activePlayers = {}

-- gameloop
remoteGain.OnServerEvent:Connect(function(player, amount)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats.Rebirths.Value > 0 then
		leaderstats.Fat.Value += amount * (1.5 ^ leaderstats.Rebirths.Value)
	else
		leaderstats.Fat.Value += amount
	end
end)

-- rebirth
remoteRebirth.OnServerEvent:Connect(function(player, rebirthReq)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats.Fat.Value > rebirthReq then
		leaderstats.Fat.Value = 0
		leaderstats.Rebirths.Value += 1
		owned[player] = {"food0"}
		
		if player.Character:FindFirstChildOfClass("Tool") then 
			player.Character:FindFirstChildOfClass("Tool"):Destroy()
		end
		
		for _, tool in pairs(player.Backpack:GetChildren()) do
			tool:Destroy()
		end
	end 
	
	invUpdateEvent:FireClient(player, owned[player])
end)

-- shop events 
-- buy food
buyFood.OnServerEvent:Connect(function(player, foodName)
	local template = toolsFolder:FindFirstChild(foodName)
	local price = template:GetAttribute("price")
	local equipped = player.Character:FindFirstChildOfClass("Tool")

	local character = player.Character
	local alreadyOwns = player.Backpack:FindFirstChild(foodName)
	if alreadyOwns then return end

	local leaderstats = player:FindFirstChild("leaderstats")

	leaderstats.Fat.Value -= price
	
	PlayerInventory.addItem(player, foodName)
	
	for _, tool in pairs(player.Backpack:GetChildren()) do
		tool:Destroy()
	end

	if equipped then
		equipped:Destroy()
	end

	local newTool = template:Clone()
	newTool.Parent = player.Backpack
end)

-- equip food
equipEvent.OnServerEvent:Connect(function(player, foodName)
	local template = toolsFolder:FindFirstChild(foodName)
	local equipped = player.Character:FindFirstChildOfClass("Tool")
		
	for _, tool in pairs(player.Backpack:GetChildren()) do
		tool:Destroy()
	end

	if equipped then
		equipped:Destroy()
	end
	
	local newTool = template:Clone()
	newTool.Parent = player.Backpack
end)

-- autoclicker
baseAC.OnServerEvent:Connect(function(player, active)
	activePlayers[player] = active

	if active then
		task.spawn(function()
			while activePlayers[player] do
				local character = player.Character
				local tool = character and character:FindFirstChildOfClass("Tool")
				if tool then
					tool:Activate()
				end
				task.wait(0.15)
			end
		end)
	end
end)

game.Players.PlayerRemoving:Connect(function(player)
	activePlayers[player] = nil
end)