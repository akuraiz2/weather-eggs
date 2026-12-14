-- Checks shiny pets, the index, rebirth and income maths.
local Config = require("Config")
local Collection = require("Collection")
local Rebirth = require("Rebirth")
local Income = require("Income")
local Hatch = require("Hatch")
local SaveShape = require("SaveShape")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

-- Pet ids.
local n, s = Collection.parse("Shiny Thunder")
check("parse shiny", n == "Thunder" and s)
n, s = Collection.parse("Rain")
check("parse normal", n == "Rain" and not s)
check("id round trip", Collection.id("Sun", true) == "Shiny Sun")
check("shiny is a pet", Collection.isPet("Shiny Rainbow"))
check("junk is not a pet", not Collection.isPet("Shiny Banana") and not Collection.isPet(5))
local KINDS = #Config.Eggs + #Config.EventEggs
check("3 stages, normal and shiny, per egg", #Collection.entries() == KINDS * 2 * 3)
check("shiny rate x3", Hatch.petRate("Shiny Thunder") == Hatch.petRate("Thunder") * Config.Collection.ShinyRate)
check("shiny roll low", Collection.rollShiny(0.001))
check("shiny roll high", not Collection.rollShiny(0.5))
check("studio shiny more often", Collection.rollShiny(0.2, true))

-- Index.
local index = {}
check("empty index x1", Collection.multiplier(index) == 1)
local reward = Collection.discover(index, "Rain")
check("first find pays", reward == 10 * Config.Collection.FirstFind.Normal)
check("second find pays nothing", Collection.discover(index, "Rain") == 0)
check("shiny first find pays more", Collection.discover(index, "Shiny Rain") == 10 * Config.Collection.FirstFind.Shiny)
check("2 entries bonus", math.abs(Collection.multiplier(index) - (1 + 2 * Config.Collection.EntryBonus)) < 1e-9)
for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
	for _, egg in ipairs(list) do
		Collection.discover(index, egg.name)
	end
end
local found, total, normalDone, shinyDone = Collection.progress(index)
check("normal set done", found == KINDS + 1 and total == KINDS * 6 and normalDone and not shinyDone)
check("set bonus added", math.abs(Collection.multiplier(index) - (1 + (KINDS + 1) * 0.05 + 0.25)) < 1e-9)

-- Rebirth.
check("rebirth cost grows", Rebirth.cost(1) == Rebirth.cost(0) * Config.Rebirth.Growth)
check("rebirth mult", Rebirth.multiplier(2) == 2)
local d = SaveShape.toPlayer({ coins = Rebirth.cost(0), bagLevel = 3, nestLevel = 2, warmLevel = 2, islandTier = 2, luckLevel = 1, pets = { "Thunder" }, clouds = { "Sun" }, index = { "Thunder" }, streak = 4 })
d.bag = { "Rain" }
check("rebirth in shop", Hatch.canBuy(d, "rebirth"))
Hatch.apply(d, "rebirth", Rebirth.cost(0))
check("rebirth resets", d.coins == 0 and d.bagLevel == 0 and d.bagSize == Config.StartBagSize and #d.pets == 0 and #d.clouds == 0 and #d.bag == 0)
check("rebirth keeps index and streak", #d.index == 1 and d.streak == 4 and d.rebirths == 1)
check("rebirth resets warm nest", d.warmLevel == 0)
check("rebirth keeps island and luck", d.islandTier == 2 and d.luckLevel == 1)
-- New coin upgrades.
local u = SaveShape.toPlayer({ coins = 10 ^ 9 })
check("island upgrade in shop", Hatch.canBuy(u, "island"))
Hatch.apply(u, "island", Hatch.upgradeCost("Island", 0))
check("lucky charm is not sold for coins", not Hatch.canBuy(u, "luck"))
u.luckLevel = 1 -- earned with tokens now
Hatch.apply(u, "warm", Hatch.upgradeCost("Warm", 0))
check("upgrades level up", u.islandTier == 1 and u.luckLevel == 1 and u.warmLevel == 1)
check("luck raises shiny chance", Collection.rollShiny(Config.Collection.ShinyChance + 0.005, false, Hatch.luckBonus(u)))
check("warm nest speeds hatching", Hatch.warmExtra(u) == Config.Shop.Warm.Step)
local saved = {}
SaveShape.write(u, saved)
local back = SaveShape.toPlayer(saved)
check("new upgrades save", back.islandTier == 1 and back.luckLevel == 1 and back.warmLevel == 1)
u.islandTier = Config.Shop.Island.MaxLevel
check("island upgrade maxes out", not Hatch.canBuy(u, "island"))
local poor = SaveShape.toPlayer({ coins = 10 })
check("rebirth needs coins", not Hatch.canBuy(poor, "rebirth"))

-- Income.
local rich = { pets = { "Thunder", "Shiny Rain" }, index = {}, rebirths = 1 }
check("income rate", Income.rate(rich) == (8 + 3) * 1.5)
rich.coins = 0
Income.add(rich, 0.6)
Income.add(rich, 0.6)
check("fractions carry over", rich.coins == 1 and math.abs(rich.coinCarry - 0.2) < 1e-9)

-- Full island: better pets replace the weakest.
local pets = {}
for i = 1, Config.MaxPets do
	pets[i] = i == 1 and "Rain" or "Thunder"
end
local kept, old = Hatch.placePet(pets, "Sun", Config.MaxPets)
check("better pet replaces weakest", kept and old == "Rain" and pets[1] == "Sun")
kept, old = Hatch.placePet(pets, "Rain", Config.MaxPets)
check("worse pet is not kept", not kept and old == nil)
kept = Hatch.placePet({}, "Rain", Config.MaxPets)
check("room: pet added", kept)

-- Speed and stamina upgrades.
local mover = SaveShape.toPlayer({ coins = 100000, speedLevel = 2, staminaLevel = 99 })
check("speed level kept", mover.speedLevel == 2)
check("stamina level clamped", mover.staminaLevel == Config.Shop.Stamina.MaxLevel)
check("stamina maxed in shop", not Hatch.canBuy(mover, "stamina"))
check("speed buyable", Hatch.canBuy(mover, "speed"))
Hatch.apply(mover, "speed", Hatch.upgradeCost("Speed", 2))
check("speed level up", mover.speedLevel == 3)
mover.pets = { "Thunder", "Aurora" }
mover.equipped = { "Aurora" }
Rebirth.apply(mover)
check("rebirth resets speed and stamina", mover.speedLevel == 0 and mover.staminaLevel == 0)
check("rebirth removes pets and equipped pets", #mover.pets == 0 and #mover.equipped == 0)

-- Selling pets.
check("sell value normal", Hatch.petSellValue("Thunder") == 60 * Config.Hatch.FullSellMultiplier)
check("sell value shiny", Hatch.petSellValue("Shiny Thunder") == 60 * Config.Hatch.FullSellMultiplier * Config.Collection.ShinyRate)

-- Save.
local p = SaveShape.toPlayer({ pets = { "Shiny Sun", "Rain" }, index = { "Shiny Sun", "Shiny Sun", "Fake" }, rebirths = 2 })
check("save keeps shiny pet", p.pets[1] == "Shiny Sun")
check("index cleaned and old pets added", #p.index == 2 and Collection.has(p.index, "Rain"))
check("save keeps rebirths", p.rebirths == 2)
local out = {}
p.lastSeen, p.streak, p.lastGiftDay = 0, 0, -1
SaveShape.write(p, out)
check("write index and rebirths", #out.index == 2 and out.rebirths == 2)

assert(failures == 0, failures .. " collection check(s) failed")
