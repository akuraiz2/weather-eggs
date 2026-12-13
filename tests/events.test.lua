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

-- Never the same event twice in a row.
for _, roll in ipairs({ 0, 0.3, 0.6, 0.99 }) do
	check("no repeat after storm, roll " .. roll, Events.pick(roll, "Thunderstorm").name ~= "Thunderstorm")
end
check("first pick works", Events.pick(0.5, nil) ~= nil)

check("gap in range low", Events.gap(0) == Config.Events.Gap.Min)
check("gap in range high", Events.gap(0.999) <= Config.Events.Gap.Max)
check("studio gap", Events.gap(0.5, true) == Config.Events.StudioGap)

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
