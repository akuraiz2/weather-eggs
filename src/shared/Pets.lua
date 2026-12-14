-- Pure pet inventory rules. d.pets is every pet you own (up to
-- Config.Pets.InventorySize). d.equipped is the pets following you (up to
-- your equip slots); they give rarity bonuses. Your best other pets stand on
-- your island's pedestals (up to Config.MaxPets). Equipped and island pets
-- both earn coins; the rest wait in your inventory.
-- No Roblox services, so tests run outside Studio.
local Config = require(script.Parent.Config)
local Hatch = require(script.Parent.Hatch)
local Rarity = require(script.Parent.Rarity)
local Collection = require(script.Parent.Collection)
local PetCatalog = require(script.Parent.PetCatalog)
local Eggs = require(script.Parent.Eggs)

local Pets = {}
local P = Config.Pets

local function count(list, id)
	local n = 0
	for _, v in ipairs(list) do
		if v == id then
			n += 1
		end
	end
	return n
end

local function removeOne(list, id)
	for i, v in ipairs(list) do
		if v == id then
			table.remove(list, i)
			return true
		end
	end
	return false
end

local function byRate(a, b)
	local ra, rb = Hatch.petRate(a), Hatch.petRate(b)
	if ra ~= rb then
		return ra > rb
	end
	return a < b
end

-- How many pets you can equip.
function Pets.slots(d)
	return P.EquipSlots + ((d.passes and d.passes.slots) and P.PassExtraSlots or 0)
end

-- Make d.equipped valid: only pets you own, never more than you own of each,
-- and no more than your slots.
function Pets.fix(d)
	d.equipped = d.equipped or {}
	local fixed = {}
	for _, id in ipairs(d.equipped) do
		if #fixed < Pets.slots(d) and count(fixed, id) < count(d.pets, id) then
			table.insert(fixed, id)
		end
	end
	d.equipped = fixed
end

-- Owned pets that are not equipped.
-- Showcase: one owned pet shown big on the pedestal by your island's
-- entrance. d.showcase = pet id or "" (none). Cleared when it's no longer owned.
function Pets.setShowcase(d, id)
	if id == "" or id == d.showcase then
		d.showcase = "" -- picking it again takes it down
		return true
	end
	if count(d.pets, id) == 0 then
		return false
	end
	d.showcase = id
	return true
end

function Pets.checkShowcase(d)
	local id = d.showcase or ""
	if id ~= "" and count(d.pets, id) == 0 then
		d.showcase = ""
	end
	return d.showcase or ""
end

function Pets.unequipped(d)
	local rest = {}
	for _, id in ipairs(d.pets) do
		table.insert(rest, id)
	end
	for _, id in ipairs(d.equipped or {}) do
		removeOne(rest, id)
	end
	return rest
end

-- How many pets stand on your island (Island upgrades add spots).
function Pets.capacity(d)
	local tier = math.min(d.islandTier or 0, Config.Shop.Island.MaxLevel)
	return math.min(Config.MaxPets, Config.BasePets + tier * Config.Shop.Island.PetsPerTier)
end

-- The pets standing on your island: your best unequipped pets.
function Pets.island(d)
	local rest = Pets.unequipped(d)
	table.sort(rest, byRate)
	local out = {}
	for i = 1, math.min(Pets.capacity(d), #rest) do
		out[i] = rest[i]
	end
	return out
end

-- Every pet that earns coins: island pets plus equipped pets.
function Pets.earning(d)
	local out = Pets.island(d)
	for _, id in ipairs(d.equipped or {}) do
		table.insert(out, id)
	end
	return out
end

-- Add a new pet. If the inventory is full it replaces the weakest pet when
-- it earns more. Returns kept, replaced id or nil.
function Pets.add(d, id)
	if #d.pets < P.InventorySize then
		table.insert(d.pets, id)
		return true, nil
	end
	local unequipped = Pets.unequipped(d)
	local weakest, weakestRate = nil, math.huge
	for _, pet in ipairs(unequipped) do
		local r = Hatch.petRate(pet)
		if r < weakestRate then
			weakest, weakestRate = pet, r
		end
	end
	if weakest and Hatch.petRate(id) > weakestRate then
		removeOne(d.pets, weakest)
		table.insert(d.pets, id)
		return true, weakest
	end
	return false, nil
end

-- Remove one pet with this id, preferring an unequipped copy.
function Pets.remove(d, id)
	if count(d.pets, id) == 0 then
		return false
	end
	removeOne(d.pets, id)
	Pets.fix(d)
	return true
end

function Pets.equip(d, id)
	Pets.fix(d)
	if count(d.pets, id) <= count(d.equipped, id) then
		return false, "You don't have a free " .. tostring(id) .. " pet"
	end
	if #d.equipped >= Pets.slots(d) then
		return false, "All " .. Pets.slots(d) .. " slots are full. Unequip a pet first"
	end
	table.insert(d.equipped, id)
	return true
end

function Pets.unequip(d, id)
	return removeOne(d.equipped or {}, id)
end

-- Equip your strongest pets (by bonus first, then coins).
function Pets.equipBest(d)
	local all = {}
	for _, id in ipairs(d.pets) do
		table.insert(all, id)
	end
	table.sort(all, function(a, b)
		local ra, rb = Rarity.rank(Rarity.ofEgg(a)), Rarity.rank(Rarity.ofEgg(b))
		if ra ~= rb then
			return ra > rb
		end
		return byRate(a, b)
	end)
	d.equipped = {}
	for i = 1, math.min(Pets.slots(d), #all) do
		d.equipped[i] = all[i]
	end
end

-- What merging this pet would do, and whether you can:
-- { ok, why, from, to, need, have, fee, rateBefore, rateAfter }.
-- 3 of the exact same pet (shiny stays shiny) become 1 of the next stage.
-- It always works; the fee is egg value x the next stage's fee.
function Pets.mergeInfo(d, id)
	local name, shiny, stage = PetCatalog.parse(id)
	if not name then
		return { ok = false, why = "That isn't a pet" }
	end
	if stage >= PetCatalog.MaxStage then
		return { ok = false, why = PetCatalog.name(id) .. " is fully grown", from = id }
	end
	local nextStage = P.Stages[stage + 1]
	local to = PetCatalog.id(name, shiny, stage + 1)
	local egg = Eggs.byName(name)
	local info = {
		from = id,
		to = to,
		need = nextStage.merge,
		have = count(d.pets, id),
		fee = math.floor((egg and egg.value or 0) * nextStage.fee),
		rateBefore = Hatch.petRate(id) * nextStage.merge,
		rateAfter = Hatch.petRate(to),
	}
	if not Config.Features.Merge then
		info.why = "Merging is switched off for now"
	elseif info.have < info.need then
		info.why = "You need " .. info.need .. " " .. PetCatalog.name(id) .. " pets (you have " .. info.have .. ")"
	elseif (d.coins or 0) < info.fee then
		info.why = "Merging costs " .. info.fee .. " coins"
	end
	info.ok = info.why == nil
	return info
end

-- Merge: removes 3 copies (unequipped ones first), takes the fee, adds the
-- next-stage pet. If a merged copy was equipped, the new pet takes its slot.
-- Returns ok, new id or reason, info.
function Pets.merge(d, id)
	local info = Pets.mergeInfo(d, id)
	if not info.ok then
		return false, info.why, info
	end
	Pets.fix(d)
	local free = count(d.pets, id) - count(d.equipped, id)
	local fromEquipped = math.max(0, info.need - free)
	for _ = 1, info.need do
		removeOne(d.pets, id)
	end
	for _ = 1, fromEquipped do
		removeOne(d.equipped, id)
	end
	d.coins -= info.fee
	table.insert(d.pets, info.to)
	if fromEquipped > 0 then
		table.insert(d.equipped, info.to)
	end
	Pets.fix(d)
	return true, info.to, info
end

-- The bonus one pet gives while equipped: { coins = 0.1 (= +10%), speed =
-- extra walk speed, carry = share of the stolen-egg slowdown removed }.
function Pets.bonusOf(id)
	local name, shiny = Collection.parse(id)
	local b = P.Bonus[Rarity.ofEgg(name)] or P.Bonus.Common
	local stage = Collection.stage(id).bonus
	return {
		coins = b.coins * stage * (shiny and P.ShinyBonus or 1),
		speed = b.speed,
		carry = b.carry,
	}
end

-- Total bonus from everything equipped (carry is capped at P.MaxCarry).
function Pets.bonus(d)
	local total = { coins = 0, speed = 0, carry = 0 }
	for _, id in ipairs(d.equipped or {}) do
		local b = Pets.bonusOf(id)
		total.coins += b.coins
		total.speed += b.speed
		total.carry += b.carry
	end
	total.carry = math.min(total.carry, P.MaxCarry)
	return total
end

return Pets
