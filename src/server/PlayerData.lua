-- Shared server state for every player: coins, bag, island.
-- Both GameServer and EggSpawner use this module, so there is one copy of the data.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerData = {}

local data = {} -- [player] = { coins, bag = {egg names}, bagSize, island }

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local stateEvent = Instance.new("RemoteEvent")
stateEvent.Name = "State"
stateEvent.Parent = remotes
local toastEvent = Instance.new("RemoteEvent")
toastEvent.Name = "Toast"
toastEvent.Parent = remotes
remotes.Parent = ReplicatedStorage

function PlayerData.create(player, fields)
	data[player] = fields
	return fields
end

function PlayerData.get(player)
	return data[player]
end

function PlayerData.remove(player)
	data[player] = nil
end

-- Send the player's current state to their HUD.
function PlayerData.push(player)
	local d = data[player]
	if not d then
		return
	end
	local bag = {}
	for i, name in ipairs(d.bag) do
		bag[i] = name
	end
	stateEvent:FireClient(player, {
		coins = d.coins,
		bag = bag,
		bagSize = d.bagSize,
		island = d.island and d.island:GetAttribute("Index") or 0,
	})
end

-- Short message on the player's screen.
function PlayerData.toast(player, text)
	toastEvent:FireClient(player, text)
end

return PlayerData
