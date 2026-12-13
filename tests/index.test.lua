-- Index milestones and egg drop chances shown in the Index.
local Collection = require("Collection")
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

local entries = Collection.entries()
local function index(n)
	local out = {}
	for i = 1, n do
		out[i] = entries[i]
	end
	return out
end
local M = Config.Collection.Milestone
check("no milestone at 5 entries", Collection.milestones(index(M.Every - 1)) == 0)
local reached, nextAt = Collection.milestones(index(M.Every))
check("first milestone at 6", reached == 1 and nextAt == M.Every * 2)
local _, last = Collection.milestones(index(#entries))
check("no next milestone when the index is full", last == nil)

local d = { index = index(18), tokens = 0 }
check("old save with 18 entries catches up 3 milestones", Collection.payMilestones(d) == 3 * M.Tokens and d.tokens == 150)
check("paid milestones are not paid twice", Collection.payMilestones(d) == 0 and d.tokens == 150)
table.insert(d.index, entries[19])
check("one more entry is not a milestone yet", Collection.payMilestones(d) == 0)
for i = 20, 24 do
	table.insert(d.index, entries[i])
end
check("24 entries pays the 4th", Collection.payMilestones(d) == M.Tokens and d.indexMilestones == 4)

for _, egg in ipairs(Config.Eggs) do
	local c = Eggs.chances(egg.name)
	local ok = #c > 0
	for _, row in ipairs(c) do
		ok = ok and row.pct > 0 and row.pct <= 100
	end
	check(egg.name .. " drops somewhere with a real %", ok)
end
local field = 0
for _, egg in ipairs(Config.Eggs) do
	for _, row in ipairs(Eggs.chances(egg.name)) do
		if row.area == "Storm Field" then
			field += row.pct
		end
	end
end
check("Storm Field chances add up to 100%", math.abs(field - 100) < 0.01)

-- Area unlocks.
local newbie = { index = index(4), unlocked = { isles = false, edge = false } }
check("Gale Isles locked at 4 entries", #Collection.unlockAreas(newbie) == 0 and not Collection.zoneOpen(newbie, "Isle2"))
check("field always open", Collection.zoneOpen(newbie, "Field"))
newbie.index = index(5)
local opened = Collection.unlockAreas(newbie)
check("Gale Isles open at 5", #opened == 1 and opened[1].key == "isles" and Collection.zoneOpen(newbie, "Isle3"))
check("Storm's Edge still locked", not Collection.zoneOpen(newbie, "Edge1"))
newbie.index = index(12)
check("Storm's Edge opens at 12", #Collection.unlockAreas(newbie) == 1 and Collection.zoneOpen(newbie, "Edge4"))
check("nothing opens twice", #Collection.unlockAreas(newbie) == 0)

if failures > 0 then
	error(failures .. " test(s) failed")
end
