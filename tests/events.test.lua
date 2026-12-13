-- Checks the weather-event rules: picking, egg lists, hatch speed, melt, lightning.
local Config = require("Config")
local Events = require("Events")
local Eggs = require("Eggs")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local storm = Events.byName("Thunderstorm")
local heat = Events.byName("Heatwave")
local rainbow = Events.byName("Rainbow Drop")
check("events exist", storm and heat and rainbow)
check("unknown event is nil", Events.byName("Tornado") == nil)

-- Fixed UTC schedule: same answer for the same time, cycle in order.
local E = Config.Events
for _, name in ipairs(E.Cycle) do
	check("cycle event exists: " .. name, Events.byName(name) ~= nil)
end
local a = Events.at(0)
check("slot 0 starts with the first event", a.event and a.event.name == E.Cycle[1] and a.endsAt == a.event.seconds)
check("next is the second event", a.nextEvent.name == E.Cycle[2] and a.nextAt == E.Slot)
local quiet = Events.at(E.Slot - 1)
check("quiet time at the end of a slot", quiet.event == nil and quiet.nextAt == E.Slot)
local wrap = Events.at(E.Slot * #E.Cycle + 1)
check("cycle wraps around", wrap.event and wrap.event.name == E.Cycle[1])
check("studio slots are shorter", Events.at(E.StudioSlot, true).slot == 1)
check("same time, same answer", Events.at(123456).slot == Events.at(123456).slot)
local seen = {}
for i = 0, #E.Cycle - 1 do
	seen[Events.at(i * E.Slot + 1).event.name] = true
end
check("Snowfall and Aurora Night are in the cycle", seen["Snowfall"] and seen["Aurora Night"])

-- Event goals.
local snow = Events.byName("Snowfall")
check("snowfall goal counts snow", Events.goalStep(snow, "catch", { egg = "Snow" }) == 1)
check("snowfall goal ignores rain", Events.goalStep(snow, "catch", { egg = "Rain" }) == 0)
check("heatwave goal counts nest drops", Events.goalStep(heat, "nest", { count = 2 }) == 2)
local aurora = Events.byName("Aurora Night")
local Rarity = require("Rarity")
check("aurora goal needs Epic+", Events.goalStep(aurora, "catch", { egg = "Rain", rarity = "Common" }, Rarity.atLeast) == 0
	and Events.goalStep(aurora, "catch", { egg = "Tornado", rarity = "Epic" }, Rarity.atLeast) == 1)
check("no event, no goal", Events.goalStep(nil, "catch", { egg = "Snow" }) == 0)
check("snowfall eggs last longer", Events.eggLife(snow, "Rain") > Config.Field.DespawnSeconds)

-- Egg lists.
local function weightOf(list, name)
	for _, e in ipairs(list) do
		if e.name == name then
			return e.weight
		end
	end
	return 0
end
local normal = Events.eggList(nil, 0)
check("no event: base weights", weightOf(normal, "Thunder") == Eggs.byName("Thunder").weight)
check("no event: no rainbow", weightOf(normal, "Rainbow") == 0)
local stormList = Events.eggList(storm, 0)
check("storm boosts thunder", weightOf(stormList, "Thunder") > weightOf(normal, "Thunder"))
check("boost does not change Config", Eggs.byName("Thunder").weight == 10)
local stormThunder
for _, egg in ipairs(stormList) do
	if egg.name == "Thunder" then
		stormThunder = egg
	end
end
check("storm egg keeps value", stormThunder and stormThunder.value == 60)
check("rainbow drop adds rainbow", weightOf(Events.eggList(rainbow, 0), "Rainbow") > 0)
check("rainbow cap stops rainbow", weightOf(Events.eggList(rainbow, rainbow.maxEventEggs), "Rainbow") == 0)
check("rainbow pick returns rainbow", Eggs.pick(0.9999, Events.eggList(rainbow, 0)).name == "Rainbow")

-- Speeds.
check("storm spawns faster", Events.spawnInterval(storm) < Events.spawnInterval(nil))
check("no event hatch extra 0", Events.hatchExtra(nil) == 0)
check("heatwave hatch extra 1", Events.hatchExtra(heat) == 1)

-- Melt.
check("heatwave melts snow", Events.eggLife(heat, "Snow") == heat.melt.seconds)
check("heatwave keeps sun", Events.eggLife(heat, "Sun") == Config.Field.DespawnSeconds)
check("no event no melt", Events.eggLife(nil, "Snow") == Config.Field.DespawnSeconds)

-- Lightning.
check("strike hits close", Events.struck(storm, 3, 4))
check("strike misses far", not Events.struck(storm, 20, 0))
check("no lightning in heatwave", not Events.struck(heat, 0, 0))

assert(failures == 0, failures .. " event check(s) failed")
