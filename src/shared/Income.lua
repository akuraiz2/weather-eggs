-- Pure income maths: pets' coins per second with every bonus applied.
local Hatch = require(script.Parent.Hatch)
local Collection = require(script.Parent.Collection)
local Rebirth = require(script.Parent.Rebirth)
local Pets = require(script.Parent.Pets)

local Income = {}

-- Total coin multiplier: index x rebirth x equipped pets x store boosts.
-- d.boostMult is set by the server from active boosts and passes (1 if none).
function Income.multiplier(d)
	local equipped = d.equipped and (1 + Pets.bonus(d).coins) or 1
	return Collection.multiplier(d.index or {}) * Rebirth.multiplier(d.rebirths) * equipped * (d.boostMult or 1)
end

-- Coins per second from earning pets (island + equipped), with bonuses.
function Income.rate(d)
	return Hatch.totalRate(d.equipped and Pets.earning(d) or d.pets) * Income.multiplier(d)
end

-- Add fractional coins, keeping the leftover fraction for next time.
-- Returns the whole coins added.
function Income.add(d, amount)
	local total = (d.coinCarry or 0) + amount
	local whole = math.floor(total)
	d.coinCarry = total - whole
	d.coins += whole
	return whole
end

return Income
