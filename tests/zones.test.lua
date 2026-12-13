-- Checks the rare-egg areas: drop tables by area, egg weight, pet size, layout.
local Config = require("Config")
local Eggs = require("Eggs")
local Rarity = require("Rarity")
local Layout = require("Layout")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local function share(list, floor)
	local total, rare = 0, 0
	for _, egg in ipairs(list) do
		total += egg.weight
		if Rarity.atLeast(egg.rarity, floor) then
			rare += egg.weight
		end
	end
	return rare / total
end

local all = {}
for _, e in ipairs(Config.Eggs) do
	table.insert(all, e)
end
for _, e in ipairs(Config.EventEggs) do
	table.insert(all, e)
end

local field = Eggs.zoneList(all, Config.Zones.Field, true)
local isles = Eggs.zoneList(all, Config.Zones.Isles.Rarity, false)
local edge = Eggs.zoneList(all, Config.Zones.Edge.Rarity, false)

local function has(list, name)
	for _, e in ipairs(list) do
		if e.name == name then
			return true
		end
	end
	return false
end
check("no Legendary+ on the field (except event eggs)", not has(field, "Aurora") and not has(field, "Cosmic"))
check("event eggs still fall on the field", has(field, "Rainbow"))
check("event eggs never fall far out", not has(isles, "Rainbow") and not has(edge, "Rainbow"))
check("Storm's Edge drops only Epic and up", not has(edge, "Rain") and not has(edge, "Thunder") and not has(edge, "Sun"))
check("Storm's Edge: Legendary+ is a real chase (30-50%)", share(edge, "Legendary") > 0.3 and share(edge, "Legendary") < 0.5)
check("Mythical+ is rare even on Storm's Edge", share(edge, "Mythical") < 0.12)
check("Gale Isles rarely drop Legendary", share(isles, "Legendary") < 0.015)
check("rare share grows with distance", share(field, "Rare") < share(isles, "Rare") and share(isles, "Legendary") < share(edge, "Legendary"))
check("??? only on Storm's Edge, and still rare", not has(isles, "Cosmic") and share(edge, "???") < 0.01)
check("zoneList leaves Config untouched", Config.Eggs[1].weight == 40)

check("empty bag weighs nothing", Eggs.bagWeight({}) == 0)
check("rare eggs are heavier than common", Eggs.bagWeight({ "Aurora" }) > Eggs.bagWeight({ "Rain" }))
check("pets' carry bonus lightens the bag", Eggs.slowdown({ "Aurora" }, 0.5, 16) < Eggs.slowdown({ "Aurora" }, 0, 16))
check("slowdown is capped", Eggs.slowdown({ "Cosmic", "Cosmic", "Cosmic", "Cosmic", "Cosmic" }, 0, 16) == 16 * Config.Zones.MaxSlow)

check("rarer pets are bigger", Rarity.petScale("???") > Rarity.petScale("Legendary") and Rarity.petScale("Rare") > Rarity.petScale("Common"))

-- Isle bridges must pass between the player islands without touching them.
local M = Config.Map
local clear = true
for k = 1, Config.Zones.Isles.Count do
	local a = Layout.zoneAngle(k)
	for i = 1, M.IslandCount do
		local c = Layout.islandCenter(i)
		local across = math.abs(-c.x * math.sin(a) + c.z * math.cos(a))
		local along = c.x * math.cos(a) + c.z * math.sin(a)
		-- a square island reaches at most half-width * sqrt 2 sideways
		if along > 0 and across < M.IslandRadius * 1.42 + M.BridgeWidth / 2 + 2 then
			clear = false
		end
	end
end
check("isle bridges clear the player islands", clear)
local b = Layout.isleBridge(1)
local p = Layout.edgePath(1)
check("isle bridge and edge path have length", b.length > 100 and p.length > 30)

for _ = 1, 50 do
	local c = Layout.isleCenter(2)
	local q = Eggs.squarePoint(math.random(), math.random(), c, 22, -Layout.zoneAngle(2), 4)
	if Layout.distance2D(q, c) > 18 * 1.42 + 0.01 then
		check("square points stay on the isle", false)
	end
end

if failures > 0 then
	error(failures .. " zone check(s) failed")
end
