-- Checks the pet inventory: equipping, island pets, bonuses, full inventory.
local Config = require("Config")
local Pets = require("Pets")
local Income = require("Income")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local d = { pets = { "Rain", "Rain", "Thunder", "Aurora" }, equipped = {}, index = {}, rebirths = 0 }
check("3 slots by default", Pets.slots(d) == Config.Pets.EquipSlots)
check("pass adds slots", Pets.slots({ passes = { slots = true } }) == Config.Pets.EquipSlots + Config.Pets.PassExtraSlots)
check("equip owned pet", Pets.equip(d, "Aurora"))
check("can't equip a pet you don't have", not Pets.equip(d, "Cosmic"))
check("can't equip the same pet twice if you own one", not Pets.equip(d, "Aurora"))
check("equip two of a kind you own twice", Pets.equip(d, "Rain") and Pets.equip(d, "Rain"))
check("slots are full", not Pets.equip(d, "Thunder"))
check("equipped pets leave the island", #Pets.island(d) == 1 and Pets.island(d)[1] == "Thunder")
check("earning = island + equipped", #Pets.earning(d) == 4)
local b = Pets.bonus(d)
check("bonus adds up", math.abs(b.coins - (Config.Pets.Bonus.Legendary.coins + 2 * Config.Pets.Bonus.Common.coins)) < 1e-9)
check("equipped bonus raises income", Income.multiplier(d) > 1)
check("unequip", Pets.unequip(d, "Rain") and #d.equipped == 2)
Pets.remove(d, "Aurora")
check("selling an equipped pet unequips it", #d.equipped == 1 and d.equipped[1] == "Rain")
Pets.equipBest(d)
check("equip best picks the rarest first", d.equipped[1] == "Thunder")

-- Island shows at most MaxPets, best first.
local many = { pets = {}, equipped = {} }
for i = 1, Config.MaxPets + 3 do
	many.pets[i] = i == 1 and "Aurora" or "Rain"
end
check("island capped", #Pets.island(many) == Config.BasePets)
many.islandTier = 2
check("island upgrades add spots", #Pets.island(many) == Config.BasePets + 2 * Config.Shop.Island.PetsPerTier)
many.islandTier = 99
check("spots never pass the pedestals", #Pets.island(many) == Config.MaxPets)
many.islandTier = 0
check("island best first", Pets.island(many)[1] == "Aurora")

-- Full inventory: a better pet replaces the weakest, a worse one doesn't fit.
local full = { pets = {}, equipped = {} }
for i = 1, Config.Pets.InventorySize do
	full.pets[i] = "Rain"
end
local kept, replaced = Pets.add(full, "Sun")
check("better pet replaces the weakest", kept and replaced == "Rain")
kept = Pets.add(full, "Rain")
check("worse pet does not fit", not kept)

-- Junk equipped lists get cleaned.
local junk = { pets = { "Rain" }, equipped = { "Rain", "Rain", "Cosmic" } }
Pets.fix(junk)
check("fix keeps only owned pets", #junk.equipped == 1)

if failures > 0 then
	error(failures .. " pet check(s) failed")
end
