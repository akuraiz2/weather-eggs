-- Pure rules for hatching, pets, clouds and the shop.
-- Takes plain tables (a player's data), so tests can run outside Studio.
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)
local Collection = require(script.Parent.Collection)
local Rebirth = require(script.Parent.Rebirth)

local Hatch = {}
local H = Config.Hatch
local S = Config.Shop

function Hatch.hasCloud(clouds, weather)
	for _, c in ipairs(clouds) do
		if c == weather then
			return true
		end
	end
	return false
end

-- Seconds an egg takes to hatch, given the clouds on the island.
function Hatch.seconds(eggName, clouds)
	local base = H.Seconds[eggName] or 60
	if Hatch.hasCloud(clouds, eggName) then
		return base / H.MatchSpeed
	end
	return base
end

-- Coins per second for one pet id: the egg's rate x the stage's rate
-- (Grown 4x, Grand 16x), x ShinyRate for shinies.
function Hatch.petRate(id)
	local name, shiny = Collection.parse(id)
	local rate = (H.PetRate[name] or 0) * Collection.stage(id).rate
	return shiny and rate * Config.Collection.ShinyRate or rate
end

function Hatch.totalRate(pets)
	local total = 0
	for _, name in ipairs(pets) do
		total += Hatch.petRate(name)
	end
	return total
end

-- Coins for selling a pet (before multipliers): egg value x FullSellMultiplier,
-- x the pets merged into it (3 for Grown, 9 for Grand), x ShinyRate for shinies.
function Hatch.petSellValue(id)
	local name, shiny, stage = Collection.parse(id)
	local egg = Eggs.byName(name)
	local inside = 1
	for s = 2, stage or 1 do
		inside *= Config.Pets.Stages[s].merge or 1
	end
	local coins = (egg and egg.value or 0) * H.FullSellMultiplier * inside
	return shiny and coins * Config.Collection.ShinyRate or coins
end

-- Put a new pet on the island. If the island is full, it replaces the
-- weakest pet when it earns more. Returns kept (bool), replaced id or nil,
-- and the slot the new pet took.
function Hatch.placePet(pets, id, max)
	if #pets < max then
		table.insert(pets, id)
		return true, nil, #pets
	end
	local weakest, weakestRate = nil, math.huge
	for i, pet in ipairs(pets) do
		local r = Hatch.petRate(pet)
		if r < weakestRate then
			weakest, weakestRate = i, r
		end
	end
	if weakest and Hatch.petRate(id) > weakestRate then
		local old = pets[weakest]
		pets[weakest] = id
		return true, old, weakest
	end
	return false, nil
end

-- Split a bag between free nest slots and coins: the most valuable eggs
-- go in the nest, the rest are sold now.
function Hatch.split(bag, freeSlots)
	local sorted = {}
	for i, name in ipairs(bag) do
		sorted[i] = name
	end
	table.sort(sorted, function(a, b)
		local ea, eb = Eggs.byName(a), Eggs.byName(b)
		return (ea and ea.value or 0) > (eb and eb.value or 0)
	end)
	local toNest, toSell = {}, {}
	for _, name in ipairs(sorted) do
		if #toNest < freeSlots then
			table.insert(toNest, name)
		else
			table.insert(toSell, name)
		end
	end
	return toNest, toSell
end

function Hatch.upgradeCost(kind, level)
	local u = S[kind]
	return math.floor(u.Base * u.Growth ^ level)
end

-- Everything the shop shows for one player, in display order.
-- One levelled upgrade row. cat = which shop section it shows in.
local function upgrade(list, d, id, kind, field, name, cat, describe)
	local level = d[field] or 0
	local max = S[kind].MaxLevel
	table.insert(list, {
		id = id,
		name = name,
		cat = cat,
		level = level,
		max = max,
		desc = level >= max and "Fully upgraded" or describe(level),
		price = Hatch.upgradeCost(kind, math.min(level, max - 1)),
		blocked = level >= max and "Maxed" or nil,
	})
end

-- Extra shiny chance from the Lucky Charm.
function Hatch.luckBonus(d)
	return (d.luckLevel or 0) * S.Luck.Step
end

-- Extra nest seconds per real second from the Warm Nest (0.1 = 10% faster).
function Hatch.warmExtra(d)
	return (d.warmLevel or 0) * S.Warm.Step
end

local function pct(x)
	return math.floor(x * 100 + 0.5) .. "%"
end

function Hatch.shopList(d)
	local list = {}
	local M = Config.Move
	upgrade(list, d, "bag", "Bag", "bagLevel", "Bigger Bag", "Gear", function()
		return "Carry " .. (d.bagSize + 1) .. " eggs at once (now " .. d.bagSize .. ")"
	end)
	upgrade(list, d, "speed", "Speed", "speedLevel", "Faster Shoes", "Gear", function(l)
		return "Walk speed " .. (M.WalkSpeed + l * M.SpeedStep) .. " -> " .. (M.WalkSpeed + (l + 1) * M.SpeedStep)
	end)
	upgrade(list, d, "stamina", "Stamina", "staminaLevel", "Bigger Lungs", "Gear", function(l)
		return "Stamina " .. (M.Stamina + l * M.StaminaStep) .. " -> " .. (M.Stamina + (l + 1) * M.StaminaStep) .. " (Shift runs)"
	end)
	upgrade(list, d, "nest", "Nest", "nestLevel", "Bigger Nest", "Nest", function()
		return "Hatch " .. (d.nestSize + 1) .. " eggs at once (now " .. d.nestSize .. ")"
	end)
	upgrade(list, d, "warm", "Warm", "warmLevel", "Warm Nest", "Nest", function(l)
		return "Eggs hatch " .. pct(l * S.Warm.Step) .. " -> " .. pct((l + 1) * S.Warm.Step) .. " faster"
	end)
	upgrade(list, d, "island", "Island", "islandTier", "Island Upgrade", "Island", function(l)
		local spots = Config.BasePets + l * S.Island.PetsPerTier
		return "Pet spots " .. spots .. " -> " .. (spots + S.Island.PetsPerTier) .. " + new decorations. Kept on rebirth"
	end)
	upgrade(list, d, "luck", "Luck", "luckLevel", "Lucky Charm", "Island", function(l)
		local base = Config.Collection.ShinyChance
		return "Shiny chance " .. pct(base + l * S.Luck.Step) .. " -> " .. pct(base + (l + 1) * S.Luck.Step) .. ". Kept on rebirth"
	end)
	local full = #d.clouds >= Config.CloudSlotsPerIsland
	for _, weather in ipairs(S.CloudOrder) do
		local owned = Hatch.hasCloud(d.clouds, weather)
		table.insert(list, {
			id = "cloud_" .. weather,
			name = weather .. " Cloud",
			cat = "Clouds",
			desc = weather .. " eggs hatch " .. H.MatchSpeed .. "x faster",
			price = S.Clouds[weather],
			blocked = owned and "Owned" or (full and "Slots full" or nil),
		})
	end
	local rebirths = d.rebirths or 0
	table.insert(list, {
		id = "rebirth",
		name = "Rebirth " .. (rebirths + 1),
		cat = "Rebirth",
		desc = "Reset coins, gear, clouds and pets for x"
			.. Rebirth.multiplier(rebirths + 1) .. " coins forever",
		price = Rebirth.cost(rebirths),
		confirm = true, -- the HUD asks twice
	})
	return list
end

-- Can this player buy item id? Returns ok, reason or price.
function Hatch.canBuy(d, id)
	for _, item in ipairs(Hatch.shopList(d)) do
		if item.id == id then
			if item.blocked then
				return false, item.blocked
			end
			if d.coins < item.price then
				return false, "Not enough coins"
			end
			return true, item.price
		end
	end
	return false, "Unknown item"
end

-- Apply a purchase. Call only after canBuy said yes.
function Hatch.apply(d, id, price)
	if id == "rebirth" then
		Rebirth.apply(d) -- coins go to 0, so no need to subtract
		return
	end
	d.coins -= price
	if id == "bag" then
		d.bagLevel += 1
		d.bagSize += 1
	elseif id == "nest" then
		d.nestLevel += 1
		d.nestSize += 1
	elseif id == "speed" then
		d.speedLevel = (d.speedLevel or 0) + 1
	elseif id == "stamina" then
		d.staminaLevel = (d.staminaLevel or 0) + 1
	elseif id == "warm" then
		d.warmLevel = (d.warmLevel or 0) + 1
	elseif id == "island" then
		d.islandTier = (d.islandTier or 0) + 1
	elseif id == "luck" then
		d.luckLevel = (d.luckLevel or 0) + 1
	else
		local weather = string.sub(id, 7) -- after "cloud_"
		table.insert(d.clouds, weather)
	end
end

return Hatch
