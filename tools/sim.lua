-- Economy simulator: a steady player for 10 hours using the real rules.
-- Catches one egg every CATCH seconds (field until 5 entries, then isles),
-- walks home when the bag is full, buys the cheapest useful upgrade, merges
-- when possible and rebirths when it can. Prints when each goal is reached.
local Config = require("Config")
local SaveShape = require("SaveShape")
local Eggs = require("Eggs")
local Hatch = require("Hatch")
local Pets = require("Pets")
local Income = require("Income")
local Collection = require("Collection")
local Rebirth = require("Rebirth")

local CATCH, WALK, HOURS = 6, 25, 10
local d = SaveShape.toPlayer({})
d.coins = 0
d.bag = {}
local t, nextCatch, homeAt = 0, 0, nil
local seen, log = {}, {}
local function mark(key, text)
	if not seen[key] then
		seen[key] = true
		table.insert(log, string.format("%6.1f min  %-34s rate %s/s", t / 60, text, math.floor(Income.rate(d))))
	end
end

local function roll()
	local zone = (#d.index >= 5) and Config.Zones.Isles.Rarity or Config.Zones.Field
	local list = Eggs.zoneList(Config.Eggs, zone, true)
	return Eggs.pick(math.random(), list)
end

math.randomseed(7)
while t < HOURS * 3600 do
	t += 1
	Income.add(d, Income.rate(d))
	-- Hatch finished eggs.
	for i = #d.nest, 1, -1 do
		local slot = d.nest[i]
		if slot.ends <= t then
			table.remove(d.nest, i)
			local shiny = Collection.rollShiny(math.random(), false, 0)
			local id = Collection.id(slot.egg, shiny, 1)
			Pets.add(d, id)
			Collection.discover(d.index, id)
			Collection.payMilestones(d)
			Pets.equipBest(d)
		end
	end
	-- Catch or walk home.
	if homeAt then
		if t >= homeAt then
			local toNest, toSell = Hatch.split(d.bag, Hatch.nestCap(d) - #d.nest)
			for _, egg in ipairs(toSell) do
				d.coins += Eggs.byName(egg).value
			end
			for _, egg in ipairs(toNest) do
				table.insert(d.nest, { egg = egg, ends = t + Hatch.seconds(egg, d.clouds) })
			end
			d.bag, homeAt = {}, nil
		end
	elseif t >= nextCatch then
		table.insert(d.bag, roll().name)
		nextCatch = t + CATCH
		if #d.bag >= d.bagSize then
			homeAt = t + WALK
		end
	end
	if t % 10 ~= 0 then
		goto nextSecond -- plain Lua (this tool runs outside Roblox)
	end
	-- Merge any ready pet.
	for _, id in ipairs(d.pets) do
		if Pets.mergeInfo(d, id) and Pets.merge(d, id) then
			mark("merge", "first merge")
			break
		end
	end
	-- Buy (a few per check): rebirth first when we can, else the cheapest coin upgrade.
	local best
	for _, item in ipairs(Hatch.shopList(d, { now = t })) do
		if item.currency ~= "tokens" and Hatch.canBuy(d, item.id, { now = t }) then
			if item.id == "rebirth" then
				best = item
				break
			end
			if not best or item.price < best.price then
				best = item
			end
		end
	end
	if best then
		Hatch.apply(d, best.id, best.price, { now = t })
		if best.id == "rebirth" then
			mark("rb" .. d.rebirths, "Rebirth " .. d.rebirths)
		elseif best.id == "island" then
			mark("isl" .. d.islandTier, "Island Lv " .. (d.islandTier + 1))
		elseif string.sub(best.id, 1, 6) == "cloud_" then
			mark("cloud", "first cloud")
		end
	end
	if #d.index >= 5 then mark("idx5", "5 Index entries (Gale Isles)") end
	if #d.index >= 12 then mark("idx12", "12 Index entries (Storm's Edge)") end
	for _, n in ipairs({ 10, 100, 1000, 5000 }) do
		if Income.rate(d) >= n then mark("r" .. n, n .. " coins/s") end
	end
	if (d.tokens or 0) >= Config.Tokens.LuckPrices[1] then mark("luck", "Lucky Charm 1 affordable") end
	if t % 3600 == 0 then io.write(".") end
	::nextSecond::
end
print("")
for _, line in ipairs(log) do print(line) end
print(string.format("after %d h: %d rebirths, %d index, %d tokens, rate %d/s",
	HOURS, d.rebirths, #d.index, d.tokens or 0, math.floor(Income.rate(d))))
