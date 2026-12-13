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

-- Pick the next event. roll is in [0, 1). Never the same event twice in a row.
function Events.pick(roll, lastName)
	local choices = {}
	for _, event in ipairs(E.List) do
		if event.name ~= lastName or #E.List == 1 then
			table.insert(choices, event)
		end
	end
	local i = math.min(#choices, math.floor(roll * #choices) + 1)
	return choices[i]
end

-- Seconds until the next event. roll is in [0, 1).
function Events.gap(roll, studio)
	if studio then
		return E.StudioGap
	end
	return E.Gap.Min + roll * (E.Gap.Max - E.Gap.Min)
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
	return Config.Field.DespawnSeconds
end

-- True if a point (dx, dz from the strike) is inside a lightning strike.
function Events.struck(event, dx, dz)
	local l = event and event.lightning
	return l ~= nil and dx * dx + dz * dz <= l.Radius * l.Radius
end

return Events
