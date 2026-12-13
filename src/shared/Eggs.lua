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
