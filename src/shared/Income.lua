-- Pure income maths: pets' coins per second with every bonus applied.
local Hatch = require(script.Parent.Hatch)
local Collection = require(script.Parent.Collection)
local Rebirth = require(script.Parent.Rebirth)

local Income = {}

-- Total coin multiplier (index x rebirth).
function Income.multiplier(d)
	return Collection.multiplier(d.index or {}) * Rebirth.multiplier(d.rebirths)
end

-- Coins per second from pets, with bonuses (may be fractional).
function Income.rate(d)
	return Hatch.totalRate(d.pets) * Income.multiplier(d)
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
