-- Pet catalogue and pet stages.
local Config = require("Config")
local PetCatalog = require("PetCatalog")
local Collection = require("Collection")
local Hatch = require("Hatch")
local Pets = require("Pets")
local Rarity = require("Rarity")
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

-- Every egg has exactly 3 catalogue rows with a name, plan and text,
-- and every name is used once.
local plans = { CUBE = true, BLOB = true, FLOAT = true, QUAD = true, BIRD = true, SERPENT = true, BIG = true, LONG = true }
local seen, count = {}, 0
for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
	for _, egg in ipairs(list) do
		local family = PetCatalog.Families[egg.name]
		check(egg.name .. " has a family", family ~= nil and #family == #Config.Pets.Stages)
		for stage, row in ipairs(family or {}) do
			count += 1
			check(egg.name .. " stage " .. stage .. " is complete", type(row.name) == "string" and plans[row.plan] and type(row.about) == "string" and type(row.feature) == "string")
			check(row.name .. " is the only pet with its name", not seen[row.name])
			seen[row.name] = true
		end
	end
end
check("36 pets in the catalogue", count == 36)
for name in pairs(PetCatalog.Families) do
	check("family " .. name .. " has an egg", Eggs.byName(name) ~= nil)
end

-- Ids.
local n, s, st = PetCatalog.parse("Shiny Rain#3")
check("parse a shiny stage-3 id", n == "Rain" and s == true and st == 3)
n, s, st = PetCatalog.parse("Thunder")
check("old ids are stage 1", n == "Thunder" and s == false and st == 1)
check("id round trip", PetCatalog.id("Rain", true, 2) == "Shiny Rain#2" and PetCatalog.id("Rain", false, 1) == "Rain")
check("#1 is not a valid id", not Collection.isPet("Rain#1"))
check("#4 is not a valid id", not Collection.isPet("Rain#4"))
check("stage ids are pets", Collection.isPet("Rain#2") and Collection.isPet("Shiny Cosmic#3"))
check("unknown family is not a pet", not Collection.isPet("Lava#2"))
check("junk is not a pet", not Collection.isPet(42) and not Collection.isPet(string.rep("x", 60)))

-- Names.
check("old id shows its new name", PetCatalog.name("Rain") == "Raindrop Sprite")
check("shiny grand name", PetCatalog.name("Shiny Rain#3") == "Shiny Storm Whale")
check("unknown id falls back to itself", PetCatalog.name("Lava") == "Lava")

-- Stage numbers.
check("grown earns 4x", Hatch.petRate("Thunder#2") == Hatch.petRate("Thunder") * 4)
check("grand earns 16x", Hatch.petRate("Thunder#3") == Hatch.petRate("Thunder") * 16)
check("shiny grand earns 16x x shiny", Hatch.petRate("Shiny Rain#3") == 16 * Config.Collection.ShinyRate)
check("grown sells for the 3 pets inside it", Hatch.petSellValue("Rain#2") == Hatch.petSellValue("Rain") * 3)
check("grand sells for the 9 pets inside it", Hatch.petSellValue("Rain#3") == Hatch.petSellValue("Rain") * 9)
check("stage keeps the family rarity", Rarity.ofEgg("Shiny Eclipse#3") == "Mythical")
check("grown equip bonus is 1.5x", math.abs(Pets.bonusOf("Aurora#2").coins - Pets.bonusOf("Aurora").coins * 1.5) < 1e-9)

-- Index: the 24 old entries give exactly the bonus they gave before.
local old = {}
for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
	for _, egg in ipairs(list) do
		table.insert(old, egg.name)
		table.insert(old, "Shiny " .. egg.name)
	end
end
local kinds = #old / 2
local before = 1 + #old * 0.05 + 0.25 + 0.5 -- the pre-update formula, both sets done
check("old full index keeps its multiplier", math.abs(Collection.multiplier(old) - before) < 1e-9)
local index = { "Rain" }
check("a stage-2 entry adds +3%", math.abs(Collection.multiplier({ "Rain", "Rain#2" }) - Collection.multiplier(index) - 0.03) < 1e-9)
check("a first stage-2 find pays 4x", Collection.discover(index, "Rain#2") == 10 * Config.Collection.FirstFind.Normal * 4)
local all = {}
for _, id in ipairs(Collection.entries()) do
	table.insert(all, id)
end
local found, total, baby, shiny, allDone = Collection.progress(all)
check("72 entries in all", total == kinds * 6 and found == total)
check("every set done", baby and shiny and allDone)
local expected = 1 + kinds * 2 * 0.05 + kinds * 4 * 0.03 + 0.25 + 0.5 + 0.5
check("full index multiplier", math.abs(Collection.multiplier(all) - expected) < 1e-9)

if failures > 0 then
	error(failures .. " test(s) failed")
end
