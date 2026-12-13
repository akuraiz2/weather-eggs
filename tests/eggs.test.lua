-- Checks egg picking, landing spots and bag value.
local Config = require("Config")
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

-- Picking by weight: low roll gives the first type, high roll the last.
check("roll 0 picks the first egg", Eggs.pick(0).name == Config.Eggs[1].name)
check("roll near 1 picks the last egg", Eggs.pick(0.9999).name == Config.Eggs[#Config.Eggs].name)

-- Over many evenly spaced rolls, each type shows up in proportion to its weight.
local counts, n = {}, 10000
for i = 0, n - 1 do
	local e = Eggs.pick(i / n)
	counts[e.name] = (counts[e.name] or 0) + 1
end
local total = Eggs.totalWeight(Config.Eggs)
for _, e in ipairs(Config.Eggs) do
	local expected = n * e.weight / total
	check(e.name .. " drops at its weighted rate", math.abs((counts[e.name] or 0) - expected) <= 1)
end
check("rare eggs are rarer than common ones", (counts.Thunder or 0) < (counts.Rain or 0))

-- Landing spots always stay inside the field, away from the edge.
local limit = Config.Map.FieldRadius - Config.Field.EdgeMargin + 1e-9
local inside = true
for a = 0, 20 do
	for b = 0, 20 do
		local p = Eggs.fieldPoint(a / 20 * 0.9999, b / 20)
		if math.sqrt(p.x * p.x + p.z * p.z) > limit then
			inside = false
		end
	end
end
check("every egg lands inside the field", inside)

-- Bag value and space.
check("empty bag is worth 0", Eggs.bagValue({}) == 0)
check("bag value adds egg values", Eggs.bagValue({ "Rain", "Thunder" }) == 70)
check("unknown egg names count 0", Eggs.bagValue({ "Nope" }) == 0)
check("rainbow egg is found by name", Eggs.byName("Rainbow") ~= nil)
check("bag with room can carry", Eggs.canCarry({ "Rain" }, 5))
check("full bag cannot carry", not Eggs.canCarry({ "Rain", "Rain", "Rain", "Rain", "Rain" }, 5))
for _, e in ipairs(Config.Eggs) do
	check(e.name .. " has a coin value", type(e.value) == "number" and e.value > 0)
end

if failures > 0 then
	error(failures .. " test(s) failed")
end
