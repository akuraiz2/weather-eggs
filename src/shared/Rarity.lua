-- Pure rarity rules: the tier ladder from Common to "???", each tier's colour
-- and how loud its effects are. No Roblox services, so tests run outside Studio.
local Config = require(script.Parent.Config)

local Rarity = {}

-- Tier info by name, and its rank (1 = Common ... 7 = "???").
local byName = {}
for i, r in ipairs(Config.Rarities) do
	byName[r.name] = r
	r.rank = i
end

function Rarity.list()
	return Config.Rarities
end

function Rarity.info(name)
	return byName[name] or Config.Rarities[1]
end

function Rarity.rank(name)
	local r = byName[name]
	return r and r.rank or 1
end

-- {r, g, b} for a tier name.
function Rarity.color(name)
	return Rarity.info(name).color
end

-- How big a pet of this tier is, and how heavy its egg is to carry.
function Rarity.petScale(name)
	return Rarity.info(name).petScale or 1
end

function Rarity.heavy(name)
	return Rarity.info(name).heavy or 0
end

-- At least this tier? ("Rare", "Legendary") -> true / false
function Rarity.atLeast(name, floor)
	return Rarity.rank(name) >= Rarity.rank(floor)
end

-- The rarity of an egg or pet name (shiny prefix allowed).
function Rarity.ofEgg(eggName)
	if type(eggName) ~= "string" then
		return Config.Rarities[1].name
	end
	eggName = eggName:gsub("^Shiny ", ""):gsub("#%d+$", "")
	for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
		for _, egg in ipairs(list) do
			if egg.name == eggName then
				return egg.rarity
			end
		end
	end
	return Config.Rarities[1].name
end

-- Odds of each egg in a drop list, as percentages that add up to 100.
function Rarity.odds(list)
	local total = 0
	for _, egg in ipairs(list) do
		total += egg.weight
	end
	local out = {}
	for _, egg in ipairs(list) do
		table.insert(out, { name = egg.name, rarity = egg.rarity, percent = total > 0 and egg.weight / total * 100 or 0 })
	end
	return out
end

return Rarity
