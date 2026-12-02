local DataStoreService = game:GetService("DataStoreService")
local playerDataStore = DataStoreService:GetDataStore("playerData")
local Players = game:GetService("Players")

local ServerStorage = game:GetService("ServerStorage")
local PlayerInventory = require(game:GetService("ReplicatedStorage"):WaitForChild("invSys"))
local owned = PlayerInventory.owned

local replicatedStorage = game:GetService("ReplicatedStorage")
local invUpdateEvent = replicatedStorage:WaitForChild("InvUpdateEvent")

-- leaderstats
game.Players.PlayerAdded:Connect(function(player)
	-- create leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	
	local fat = Instance.new("IntValue")
	fat.Name = "Fat"
	fat.Value = 0
	fat.Parent = leaderstats

	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Value = 0
	rebirths.Parent = leaderstats
	
	owned[player] = {}
	
	local equipped = "food0"

	-- fetching player datastore based off player id
	local success, savedData = pcall(function()
		return playerDataStore:GetAsync(player.UserId)
	end)
	
	task.wait(1.5)
	
	if success and savedData then
		fat.Value = savedData.fat or 0
		rebirths.Value = savedData.rebirths or 0
		owned[player] = savedData.owned or {}
		equipped = savedData.equippedSave or "food0"
	end

	if not success then
		warn("Failed to fetch data for " .. player.Name .. ": " .. tostring(savedData))
	end
	
	task.wait(1.1)
	local backpack = player:WaitForChild("Backpack")

	local newTool = ServerStorage.foods:WaitForChild(equipped):Clone()
	newTool.Parent = backpack
	
	invUpdateEvent:FireClient(player, owned[player])
end)

-- Data Saving 
-- data saving function
local function savePlayerData(player)
	if not player:FindFirstChild("leaderstats") then return end
	local equipped = "food0"
	local backpackTool = player.Backpack:FindFirstChildOfClass("Tool")
	local character = player.Character
	local charTool = backpackTool or (character and character:FindFirstChildOfClass("Tool"))

	if backpackTool then
		equipped = backpackTool.Name
	elseif charTool then
		equipped = charTool.Name
	end

	local dataToSave = {
		fat = player.leaderstats.Fat.Value,
		rebirths = player.leaderstats.Rebirths.Value,
		owned = owned[player],
		equippedSave = equipped
	}

	local success, errorMessage = pcall(function()
		playerDataStore:SetAsync(tostring(player.UserId), dataToSave)
	end)

	if not success then
		warn("Failed to save data for " .. player.Name .. ": " .. tostring(errorMessage))
	end
end

-- player leave
Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
end)

-- if game crash 
game:BindToClose(function()
	for _, player in pairs(Players:GetPlayers()) do
		savePlayerData(player)
	end
end)

-- auto save
task.spawn(function()
	while true do
		task.wait(300)
		for _, player in pairs(Players:GetPlayers()) do
			savePlayerData(player)
		end
	end
end)

