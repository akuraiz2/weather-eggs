-- Merging 3 of the same pet into the next stage.
local Pets = require("Pets")
local Hatch = require("Hatch")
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
local function count(list, id)
	local n = 0
	for _, v in ipairs(list) do
		if v == id then
			n += 1
		end
	end
	return n
end
local function player(pets, coins, equipped)
	return { pets = pets, coins = coins or 1e9, equipped = equipped or {}, passes = {} }
end

local rainValue = Eggs.byName("Rain").value
local d = player({ "Rain", "Rain", "Rain", "Snow" })
local info = Pets.mergeInfo(d, "Rain")
check("preview: Rain -> Rain#2", info.ok and info.to == "Rain#2" and info.need == 3 and info.have == 3)
check("preview: fee is egg value x 10", info.fee == rainValue * 10)
check("preview: the result earns more than the three together", info.rateAfter > info.rateBefore)

local coins = d.coins
local ok, newId = Pets.merge(d, "Rain")
check("merge works", ok and newId == "Rain#2")
check("three Rain are gone, one Rain#2 added", count(d.pets, "Rain") == 0 and count(d.pets, "Rain#2") == 1)
check("other pets untouched", count(d.pets, "Snow") == 1 and #d.pets == 2)
check("fee paid", d.coins == coins - rainValue * 10)

local d2 = player({ "Rain", "Rain" })
local ok2, why = Pets.merge(d2, "Rain")
check("two copies are not enough", not ok2 and why:find("need 3") and #d2.pets == 2)

local d3 = player({ "Rain", "Rain", "Rain" }, 5)
check("can't merge without the fee", not Pets.merge(d3, "Rain") and #d3.pets == 3 and d3.coins == 5)

local d4 = player({ "Shiny Rain", "Shiny Rain", "Shiny Rain", "Rain" })
local ok4, id4 = Pets.merge(d4, "Shiny Rain")
check("shiny stays shiny", ok4 and id4 == "Shiny Rain#2" and count(d4.pets, "Rain") == 1)
check("shiny and normal don't mix", not Pets.mergeInfo(player({ "Shiny Rain", "Rain", "Rain" }), "Rain").ok)

local d5 = player({ "Rain#2", "Rain#2", "Rain#2" })
local ok5, id5 = Pets.merge(d5, "Rain#2")
check("Grown -> Grand", ok5 and id5 == "Rain#3")
check("Grand fee is egg value x 60", d5.coins == 1e9 - rainValue * 60)
check("Grand can't merge again", not Pets.mergeInfo(player({ "Rain#3", "Rain#3", "Rain#3" }), "Rain#3").ok)

-- Equipped copies: unequipped ones go first; if an equipped one is used,
-- the new pet takes its slot.
local d6 = player({ "Rain", "Rain", "Rain", "Rain" }, 1e9, { "Rain" })
Pets.merge(d6, "Rain")
check("unequipped copies merge first", d6.equipped[1] == "Rain" and count(d6.pets, "Rain#2") == 1)
local d7 = player({ "Rain", "Rain", "Rain" }, 1e9, { "Rain", "Rain" })
Pets.merge(d7, "Rain")
check("merged equipped pet is replaced by the new one", #d7.equipped == 1 and d7.equipped[1] == "Rain#2")

check("junk ids are refused", not Pets.mergeInfo(player({}), "Nope#9").ok)
Config.Features.Merge = false
check("the switch turns merging off", not Pets.mergeInfo(player({ "Rain", "Rain", "Rain" }), "Rain").ok)
Config.Features.Merge = true

-- Every family can merge both steps.
for _, egg in ipairs(Config.Eggs) do
	local p = player({ egg.name, egg.name, egg.name })
	local okA, a = Pets.merge(p, egg.name)
	p.pets = { a, a, a }
	local okB, b = Pets.merge(p, a)
	check(egg.name .. " merges to stage 3", okA and okB and b == egg.name .. "#3" and Hatch.petRate(b) > Hatch.petRate(a))
end

-- Showcase.
local sc = { pets = { "Rain", "Snow" }, equipped = {}, showcase = "" }
check("showcase an owned pet", Pets.setShowcase(sc, "Snow") and sc.showcase == "Snow")
check("cannot showcase a pet you don't own", not Pets.setShowcase(sc, "Cosmic") and sc.showcase == "Snow")
check("picking it again takes it down", Pets.setShowcase(sc, "Snow") and sc.showcase == "")
Pets.setShowcase(sc, "Rain")
table.remove(sc.pets, 1)
check("sold pet leaves the showcase", Pets.checkShowcase(sc) == "")

if failures > 0 then
	error(failures .. " test(s) failed")
end
