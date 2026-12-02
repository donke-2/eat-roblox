local owned = {}

local function addItem(player, item)

	if table.find(owned[player], item) then
		return
	end

	table.insert(owned[player], item)
end

return {
	owned = owned,
	addItem = addItem,
}