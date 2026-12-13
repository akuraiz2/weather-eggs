-- Pure rules for the 7-day daily calendar and the free lucky spin.
-- Times are unix seconds; d is a player's data table. No Roblox services,
-- so tests run outside Studio. The server gives the prizes.
local Config = require(script.Parent.Config)

local Rewards = {}
local DAY = 86400

local function dayOf(t)
	return math.floor(t / DAY)
end
Rewards.dayOf = dayOf

-- Daily calendar ----------------------------------------------------------
-- d.streak = days claimed in total (never resets), d.lastGiftDay = UTC day of
-- the last claim. The next gift is always the next day in the list, even
-- after a break: nothing is lost for missing a day.

function Rewards.canClaim(d, now)
	return d.lastGiftDay ~= dayOf(now)
end

-- The day count you'd have after claiming today (missed days don't matter).
function Rewards.nextStreak(d, now)
	if d.lastGiftDay == dayOf(now) then
		return math.max(1, d.streak or 1)
	end
	return (d.streak or 0) + 1
end

-- Calendar day 1-7 for a streak.
function Rewards.calendarDay(streak)
	return ((math.max(1, streak) - 1) % #Config.Comeback.Daily) + 1
end

-- Claim today's gift. Returns the gift table and its calendar day, or nil.
function Rewards.claim(d, now)
	if not Rewards.canClaim(d, now) then
		return nil
	end
	d.streak = Rewards.nextStreak(d, now)
	d.lastGiftDay = dayOf(now)
	local day = Rewards.calendarDay(d.streak)
	return Config.Comeback.Daily[day], day
end

-- What the calendar panel shows: which day is next (or today's, if claimed).
function Rewards.calendar(d, now)
	local ready = Rewards.canClaim(d, now)
	local streak = ready and Rewards.nextStreak(d, now) or math.max(1, d.streak or 1)
	return { day = Rewards.calendarDay(streak), ready = ready, streak = d.streak or 0 }
end

-- Lucky spin ---------------------------------------------------------------
-- d.nextSpin = unix time the free spin is ready, d.spins = extra spins owned.

function Rewards.spinReady(d, now)
	return (d.spins or 0) > 0 or now >= (d.nextSpin or 0)
end

-- Seconds until the free spin (0 = ready now).
function Rewards.freeIn(d, now)
	return math.max(0, (d.nextSpin or 0) - now)
end

-- Use a spin: the free one first, then an extra one. Returns true if spent.
function Rewards.useSpin(d, now, cooldown)
	if now >= (d.nextSpin or 0) then
		d.nextSpin = now + cooldown
		return true
	end
	if (d.spins or 0) > 0 then
		d.spins -= 1
		return true
	end
	return false
end

-- Pick a prize index from a weighted list. roll is in [0, 1).
function Rewards.pick(list, roll)
	local total = 0
	for _, p in ipairs(list) do
		total += p.weight
	end
	local at = roll * total
	for i, p in ipairs(list) do
		at -= p.weight
		if at < 0 then
			return i
		end
	end
	return #list
end

-- Chance of each prize, 0-1, in list order.
function Rewards.odds(list)
	local total = 0
	for _, p in ipairs(list) do
		total += p.weight
	end
	local out = {}
	for i, p in ipairs(list) do
		out[i] = p.weight / total
	end
	return out
end

-- Coins for a coin prize: at least `coins`, or `minutes` of income.
function Rewards.coins(prize, rate)
	if not prize.coins then
		return 0
	end
	return math.max(prize.coins, math.floor((rate or 0) * (prize.minutes or 0) * 60))
end

return Rewards
