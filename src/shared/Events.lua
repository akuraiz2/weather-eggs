-- Pure weather-event rules: which event comes next, which eggs fall,
-- how fast nests hatch. No Roblox services, so tests can run outside Studio.
local Config = require(script.Parent.Config)

local Events = {}
local E = Config.Events

function Events.byName(name)
	for _, event in ipairs(E.List) do
		if event.name == name then
			return event
		end
	end
	return nil
end

-- Where the fixed schedule is at time t (UTC seconds). Returns a table:
-- event (running now, or nil), endsAt, nextEvent, nextAt, slot (number).
function Events.at(t, studio)
	local len = studio and E.StudioSlot or E.Slot
	local slot = math.floor(t / len)
	local start = slot * len
	local event = Events.byName(E.Cycle[slot % #E.Cycle + 1])
	local nextEvent = Events.byName(E.Cycle[(slot + 1) % #E.Cycle + 1])
	local out = { slot = slot, nextEvent = nextEvent, nextAt = start + len }
	if event and t < start + event.seconds then
		out.event = event
		out.startedAt = start
		out.endsAt = start + event.seconds
	end
	return out
end

-- How much an action moves the running event's goal forward (0 = not at all).
-- action: "catch" (info.egg, info.rarity) or "nest" (info.count).
function Events.goalStep(event, action, info, atLeast)
	local g = event and event.goal
	if not g or g.action ~= action then
		return 0
	end
	if action == "nest" then
		return info.count or 1
	end
	if g.eggs and not g.eggs[info.egg] then
		return 0
	end
	if g.minRarity and not (atLeast and atLeast(info.rarity, g.minRarity)) then
		return 0
	end
	return 1
end

local function withWeight(egg, weight)
	local copy = {}
	for k, v in pairs(egg) do
		copy[k] = v
	end
	copy.weight = weight
	return copy
end

-- The weighted egg list while an event runs (use with Eggs.pick).
-- dropped = event eggs already dropped this event.
function Events.eggList(event, dropped)
	local list = {}
	for _, egg in ipairs(Config.Eggs) do
		local boost = event and event.eggBoost and event.eggBoost[egg.name] or 1
		table.insert(list, withWeight(egg, egg.weight * boost))
	end
	if event and event.extraEggs and (dropped or 0) < (event.maxEventEggs or math.huge) then
		for _, egg in ipairs(Config.EventEggs) do
			local weight = event.extraEggs[egg.name]
			if weight then
				table.insert(list, withWeight(egg, weight))
			end
		end
	end
	return list
end

-- Seconds between egg drops.
function Events.spawnInterval(event)
	return Config.Field.SpawnInterval / (event and event.spawnSpeed or 1)
end

-- Extra nest seconds that pass each real second (0 when no speed-up).
function Events.hatchExtra(event)
	return (event and event.hatchSpeed or 1) - 1
end

-- How long a field egg lasts before it vanishes.
function Events.eggLife(event, eggName)
	if event and event.melt and event.melt.egg == eggName then
		return event.melt.seconds
	end
	return Config.Field.DespawnSeconds * (event and event.lifeMult or 1)
end

-- True if a point (dx, dz from the strike) is inside a lightning strike.
function Events.struck(event, dx, dz)
	local l = event and event.lightning
	return l ~= nil and dx * dx + dz * dz <= l.Radius * l.Radius
end

return Events
