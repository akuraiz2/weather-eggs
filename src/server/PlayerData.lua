-- Shared server state for every player: coins, bag, nest, pets, clouds, island.
-- Every server script uses this module, so there is one copy of the data.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Hatch = require(Shared.Hatch)
local Events = require(Shared.Events)
local Goals = require(Shared.Goals)
local Config = require(Shared.Config)
local Income = require(Shared.Income)
local Pets = require(Shared.Pets)
local Store = require(Shared.Store)
local Rewards = require(Shared.Rewards)

local PlayerData = {}

local data = {} -- [player] = see GameServer onPlayerAdded for the fields

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(name)
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local stateEvent = remote("State")
local toastEvent = remote("Toast")
PlayerData.BuyEvent = remote("Buy") -- client asks to buy; server decides
PlayerData.RewardEvent = remote("Reward") -- server shows the come-back card
PlayerData.PetsEvent = remote("Pets") -- client asks to equip / unequip / sell pets
local fxEvent = remote("Fx") -- server asks clients to play an effect
PlayerData.SettingsEvent = remote("Settings") -- client saves one Settings panel choice
PlayerData.TutorialEvent = remote("Tutorial") -- client: opened the Index ("index") or "skip"
remotes.Parent = ReplicatedStorage

function PlayerData.create(player, fields)
	data[player] = fields
	return fields
end

function PlayerData.get(player)
	return data[player]
end

function PlayerData.all()
	return data
end

function PlayerData.remove(player)
	data[player] = nil
end

local function copy(list)
	local out = {}
	for i, v in ipairs(list) do
		out[i] = v
	end
	return out
end

-- The red banner text, or "" when there's nothing urgent.
function PlayerData.alert(d)
	if d.stolen then
		return "You have a stolen " .. d.stolen.egg .. " egg! Get it to your nest"
	end
	if d.thiefName then
		return d.thiefName .. " has your egg! Touch them to get it back"
	end
	return ""
end

-- Send the player's current state to their HUD.
function PlayerData.push(player)
	local d = data[player]
	if not d then
		return
	end
	local t = workspace:GetServerTimeNow()
	stateEvent:FireClient(player, {
		daily = Rewards.calendar(d, t),
		spin = { freeIn = math.ceil(Rewards.freeIn(d, t)), extra = d.spins or 0 },
		coins = d.coins,
		tokens = d.tokens or 0,
		tutorial = d.tutorial or 0,
		unlocked = { isles = (d.unlocked or {}).isles == true, edge = (d.unlocked or {}).edge == true },
		goals = Goals.view(d, t),
		indexMilestones = d.indexMilestones or 0,
		eventGoal = d.eventGoal and ReplicatedStorage:GetAttribute("EventName") == d.eventGoal.event and {
			text = d.eventGoal.text, have = d.eventGoal.have, need = d.eventGoal.need,
			tokens = d.eventGoal.tokens, done = d.eventGoal.done,
		} or nil,
		settings = d.settings, -- the client reads this once, when you join
		bag = copy(d.bag),
		bagSize = d.bagSize,
		island = d.island and d.island:GetAttribute("Index") or 0,
		rate = math.floor(Income.rate(d) * 10 + 0.5) / 10,
		multiplier = math.floor(Income.multiplier(d) * 100 + 0.5) / 100,
		index = copy(d.index or {}),
		rebirths = d.rebirths or 0,
		upgrades = (d.bagLevel or 0) + (d.nestLevel or 0) + (d.speedLevel or 0) + (d.staminaLevel or 0) + (d.warmLevel or 0) + #(d.clouds or {}),
		speedLevel = d.speedLevel or 0,
		staminaLevel = d.staminaLevel or 0,
		pets = #Pets.island(d),
		maxPets = Pets.capacity(d),
		islandTier = d.islandTier or 0,
		inventory = copy(d.pets),
		inventorySize = Config.Pets.InventorySize,
		equipped = copy(d.equipped or {}),
		showcase = d.showcase or "",
		equipSlots = Pets.slots(d),
		bonus = Pets.bonus(d),
		store = (function()
			local t = workspace:GetServerTimeNow()
			local boosts = {}
			for _, item in ipairs(Config.Store.Boosts) do
				local left = Store.left(d, item.key, t)
				if left > 0 then
					boosts[item.key] = math.ceil(left)
				end
			end
			local passes = {}
			for k, v in pairs(d.passes or {}) do
				passes[k] = v
			end
			local bought = {}
			for k, v in pairs(d.bought or {}) do
				bought[k] = v
			end
			return { boosts = boosts, passes = passes, bought = bought, walk = Store.walkBonus(d, t), stamina = Store.staminaMult(d) }
		end)(),
		hatching = #d.nest,
		-- Each nest slot for the HUD: egg, when it hatches (server clock) and
		-- how long it takes in total (for the progress bar).
		nest = (function()
			local out = {}
			for i, slot in ipairs(d.nest) do
				out[i] = { egg = slot.egg, ends = slot.ends, total = Hatch.seconds(slot.egg, d.clouds) }
			end
			return out
		end)(),
		carry = Pets.bonus(d).carry,
		nestSize = Hatch.nestCap(d),
		clouds = copy(d.clouds),
		shop = Hatch.shopList(d, { event = Events.byName(ReplicatedStorage:GetAttribute("EventName") or "") }),
		alert = PlayerData.alert(d),
		streak = d.streak or 0,
		shield = math.max(0, math.ceil((d.shieldUntil or 0) - workspace:GetServerTimeNow())),
	})
	-- Everyone's client draws your followers from this attribute.
	local equippedText = table.concat(d.equipped or {}, ",")
	if player:GetAttribute("Equipped") ~= equippedText then
		player:SetAttribute("Equipped", equippedText)
	end
	if PlayerData.onPush then
		PlayerData.onPush(player, d)
	end
end

-- Play an effect on one player's screen (see src/client/Fx.lua for kinds).
function PlayerData.fx(player, kind, info)
	if player.Parent then
		fxEvent:FireClient(player, kind, info)
	end
end

-- Play an effect for everyone (things all players should see).
function PlayerData.fxAll(kind, info)
	fxEvent:FireAllClients(kind, info)
end

-- Called after each push; set by BackStack to show eggs on the player's back.
PlayerData.onPush = nil

-- Short message on the player's screen.
function PlayerData.toast(player, text)
	if player.Parent then -- skip players who already left
		toastEvent:FireClient(player, text)
	end
end

return PlayerData
