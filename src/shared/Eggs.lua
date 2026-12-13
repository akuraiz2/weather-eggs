-- Pure egg rules: picking a type, where it lands, what a bag is worth.
-- No Roblox services, so tests can run outside Studio.
local Config = require(script.Parent.Config)

local Eggs = {}

function Eggs.totalWeight(list)
	local total = 0
	for _, egg in ipairs(list) do
		total += egg.weight
	end
	return total
end

-- Pick an egg type by weight. roll is a number in [0, 1).
function Eggs.pick(roll, list)
	list = list or Config.Eggs
	local target = roll * Eggs.totalWeight(list)
	local acc = 0
	for _, egg in ipairs(list) do
		acc += egg.weight
		if target < acc then
			return egg
		end
	end
	return list[#list]
end

function Eggs.byName(name)
	for _, egg in ipairs(Config.Eggs) do
		if egg.name == name then
			return egg
		end
	end
	for _, egg in ipairs(Config.EventEggs) do
		if egg.name == name then
			return egg
		end
	end
	return nil
end

-- A random point inside the field, evenly spread. u and v are numbers in [0, 1).
function Eggs.fieldPoint(u, v)
	local radius = Config.Map.FieldRadius - Config.Field.EdgeMargin
	local r = radius * math.sqrt(u)
	local a = v * 2 * math.pi
	return { x = math.cos(a) * r, z = math.sin(a) * r }
end

-- A drop list for one area: each egg's weight times its rarity's multiplier
-- for that area. Event eggs keep their weight on the field and never fall
-- anywhere else. Eggs with weight 0 are left out.
function Eggs.zoneList(list, mults, isField)
	local out = {}
	for _, egg in ipairs(list) do
		local m
		if egg.event then
			m = isField and 1 or 0
		else
			m = mults[egg.rarity] or 0
		end
		if m > 0 and egg.weight > 0 then
			local copy = table.clone and table.clone(egg) or {}
			if not table.clone then
				for k, v in pairs(egg) do
					copy[k] = v
				end
			end
			copy.weight = egg.weight * m
			table.insert(out, copy)
		end
	end
	return out
end

-- Where an egg drops and how often: { { area = "Storm Field", pct = 12.5 }, ... }
-- (share of eggs in that area that are this egg). Event eggs only come
-- during their event, so they list none.
Eggs.AreaNames = { Field = "Storm Field", Isles = "Gale Isles", Edge = "Storm's Edge" }
function Eggs.chances(eggName)
	local Z = Config.Zones
	local out = {}
	for _, key in ipairs({ "Field", "Isles", "Edge" }) do
		local mults = key == "Field" and Z.Field or Z[key].Rarity
		local list = Eggs.zoneList(Config.Eggs, mults, false)
		local total = Eggs.totalWeight(list)
		for _, egg in ipairs(list) do
			if egg.name == eggName and total > 0 then
				table.insert(out, { area = Eggs.AreaNames[key], pct = egg.weight / total * 100 })
			end
		end
	end
	return out
end

-- A random point on a square area (half width `size`, centre c, turned by
-- `facing` radians), keeping `margin` from the edge.
function Eggs.squarePoint(u, v, c, size, facing, margin)
	local h = size - (margin or 3)
	local lx, lz = (u * 2 - 1) * h, (v * 2 - 1) * h
	local cs, sn = math.cos(facing or 0), math.sin(facing or 0)
	return { x = c.x + lx * cs + lz * sn, z = c.z - lx * sn + lz * cs }
end

-- How heavy a bag is (walk speed lost) and the slowdown after the pets'
-- carry bonus, capped at Config.Zones.MaxSlow of the walk speed.
function Eggs.bagWeight(bag)
	local total = 0
	for _, name in ipairs(bag) do
		local egg = Eggs.byName(name)
		if egg then
			for _, r in ipairs(Config.Rarities) do
				if r.name == egg.rarity then
					total += r.heavy or 0
				end
			end
		end
	end
	return total
end

function Eggs.slowdown(bag, carryBonus, walk)
	local slow = Eggs.bagWeight(bag) * (1 - (carryBonus or 0))
	return math.min(slow, walk * Config.Zones.MaxSlow)
end

-- Coins for a bag of egg names.
function Eggs.bagValue(bag)
	local total = 0
	for _, name in ipairs(bag) do
		local egg = Eggs.byName(name)
		if egg then
			total += egg.value
		end
	end
	return total
end

function Eggs.canCarry(bag, bagSize)
	return #bag < bagSize
end

return Eggs
