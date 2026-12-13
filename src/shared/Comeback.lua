-- Pure come-back rules: offline pet earnings and the daily streak gift.
-- Times are unix seconds. No Roblox services, so tests can run outside Studio.
local Config = require(script.Parent.Config)

local Comeback = {}
local C = Config.Comeback
local DAY = 86400

-- Coins pets earned while away, and the seconds counted (after the cap).
function Comeback.offline(rate, lastSeen, now)
	if type(lastSeen) ~= "number" or lastSeen <= 0 or now <= lastSeen then
		return 0, 0
	end
	local away = now - lastSeen
	if away < C.OfflineMinSeconds then
		return 0, 0
	end
	local counted = math.min(away, C.OfflineMaxHours * 3600)
	return math.floor(rate * counted * C.OfflineShare), counted
end

-- Day number (UTC) for a unix time.
function Comeback.dayOf(t)
	return math.floor(t / DAY)
end

-- Seconds until the next UTC day starts.
function Comeback.untilTomorrow(t)
	return (Comeback.dayOf(t) + 1) * DAY - t
end

-- Today's streak after logging in. Returns newStreak, isNewDay.
function Comeback.streak(streak, lastGiftDay, today)
	streak = type(streak) == "number" and streak or 0
	if lastGiftDay == today then
		return math.max(1, streak), false -- already got today's gift
	end
	if lastGiftDay == today - 1 then
		return streak + 1, true
	end
	return 1, true -- first gift, or a day was missed
end

-- The gift for a streak day (cycles every #Daily days).
function Comeback.gift(streak)
	return C.Daily[((math.max(1, streak) - 1) % #C.Daily) + 1]
end

-- Coins for a coin gift, scaled by the player's pet rate.
function Comeback.giftCoins(gift, rate)
	if not gift.coins then
		return 0
	end
	return math.max(gift.coins, math.floor(rate * (gift.minutes or 0) * 60))
end

-- Short text for a gift, e.g. "400 coins" or "a Rainbow egg".
function Comeback.describe(gift, rate)
	if gift.egg then
		return (gift.egg:match("^[AEIOU]") and "an " or "a ") .. gift.egg .. " egg"
	end
	return Comeback.giftCoins(gift, rate) .. " coins"
end

-- "2h 13m" or "5m".
function Comeback.duration(seconds)
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	if h > 0 then
		return h .. "h " .. m .. "m"
	end
	return m .. "m"
end

return Comeback
