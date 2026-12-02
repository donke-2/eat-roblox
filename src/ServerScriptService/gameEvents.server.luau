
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
remoteGain.OnServerEvent:Connect(function(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local amount = player.Character:FindFirstChildOfClass("Tool"):GetAttribute("power")
	if leaderstats.Rebirths.Value > 0 then
		leaderstats.Fat.Value += amount * (1.5 ^ leaderstats.Rebirths.Value)
	else
		leaderstats.Fat.Value += amount
	end
end)

-- rebirth
remoteRebirth.OnServerEvent:Connect(function(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local backpack = player:FindFirstChildOfClass("Backpack")

	local fat = leaderstats:FindFirstChild("Fat")
	local rebirths = leaderstats:FindFirstChild("Rebirths")

	local cost = 50000 * 3^(player.leaderstats.Rebirths.Value)
	if fat.Value < cost then 
		return end

	local starterFood = toolsFolder:FindFirstChild("food0")

	fat.Value = 0
	rebirths.Value += 1
	owned[player] = {"food0"}

	local equipped = player.Character:FindFirstChildOfClass("Tool")
	if equipped then
		equipped:Destroy()
	end

	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") then
			item:Destroy()
		end
	end

	starterFood:Clone().Parent = backpack
	invUpdateEvent:FireClient(player, owned[player])
end)

-- shop events 
-- buy food
buyFood.OnServerEvent:Connect(function(player, foodName)
	if typeof(foodName) ~= "string" then return end

	local inventory = owned[player]
	local template = toolsFolder:FindFirstChild(foodName)
	local price = template:GetAttribute("price")
	local leaderstats = player:FindFirstChild("leaderstats")
	local fat = leaderstats and leaderstats:FindFirstChild("Fat")
	local backpack = player:FindFirstChildOfClass("Backpack")
	local character = player.Character

	if fat.Value < price then 
		return end

	local newTool = template:Clone()

	fat.Value -= price
	PlayerInventory.addItem(player, foodName)

	local equipped = character:FindFirstChildOfClass("Tool")
	if equipped then
		equipped:Destroy()
	end

	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") then
			item:Destroy()
		end
	end

	newTool.Parent = backpack
	invUpdateEvent:FireClient(player, inventory)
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