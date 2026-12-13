-- Pure rules for hatching, pets, clouds and the shop.
-- Takes plain tables (a player's data), so tests can run outside Studio.
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)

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

function Hatch.petRate(name)
	return H.PetRate[name] or 0
end

function Hatch.totalRate(pets)
	local total = 0
	for _, name in ipairs(pets) do
		total += Hatch.petRate(name)
	end
	return total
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
function Hatch.shopList(d)
	local list = {}
	local bagMax = d.bagLevel >= S.Bag.MaxLevel
	table.insert(list, {
		id = "bag",
		name = "Bigger bag",
		desc = bagMax and "Bag is as big as it gets" or ("Carry " .. (d.bagSize + 1) .. " eggs"),
		price = Hatch.upgradeCost("Bag", d.bagLevel),
		blocked = bagMax and "Maxed" or nil,
	})
	local nestMax = d.nestLevel >= S.Nest.MaxLevel
	table.insert(list, {
		id = "nest",
		name = "Bigger nest",
		desc = nestMax and "Nest is as big as it gets" or ("Hatch " .. (d.nestSize + 1) .. " eggs at once"),
		price = Hatch.upgradeCost("Nest", d.nestLevel),
		blocked = nestMax and "Maxed" or nil,
	})
	local full = #d.clouds >= Config.CloudSlotsPerIsland
	for _, weather in ipairs(S.CloudOrder) do
		local owned = Hatch.hasCloud(d.clouds, weather)
		table.insert(list, {
			id = "cloud_" .. weather,
			name = weather .. " cloud",
			desc = weather .. " eggs hatch " .. H.MatchSpeed .. "x faster",
			price = S.Clouds[weather],
			blocked = owned and "Owned" or (full and "No cloud slots" or nil),
		})
	end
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
	d.coins -= price
	if id == "bag" then
		d.bagLevel += 1
		d.bagSize += 1
	elseif id == "nest" then
		d.nestLevel += 1
		d.nestSize += 1
	else
		local weather = string.sub(id, 7) -- after "cloud_"
		table.insert(d.clouds, weather)
	end
end

return Hatch
