-- Checks come-back rules: offline earnings cap, streaks, gifts, save fields.
local Config = require("Config")
local Comeback = require("Comeback")
local SaveShape = require("SaveShape")
local C = Config.Comeback

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local now = 1800000000
-- Offline earnings.
check("new player earns nothing", Comeback.offline(10, 0, now) == 0)
check("short break earns nothing", Comeback.offline(10, now - 30, now) == 0)
check("clock in future earns nothing", Comeback.offline(10, now + 100, now) == 0)
local coins, counted = Comeback.offline(10, now - 600, now)
check("10 min at rate 10", coins == math.floor(10 * 600 * C.OfflineShare) and counted == 600)
local capped, cappedSecs = Comeback.offline(10, now - 100 * 3600, now)
check("capped at max hours", cappedSecs == C.OfflineMaxHours * 3600)
check("capped coins", capped == math.floor(10 * C.OfflineMaxHours * 3600 * C.OfflineShare))
check("no pets no coins", Comeback.offline(0, now - 600, now) == 0)

-- Streaks.
local today = Comeback.dayOf(now)
local s, new = Comeback.streak(0, -1, today)
check("first login: day 1, gift", s == 1 and new)
s, new = Comeback.streak(3, today - 1, today)
check("next day: streak grows", s == 4 and new)
s, new = Comeback.streak(5, today - 2, today)
check("missed a day: never resets", s == 6 and new)
s, new = Comeback.streak(4, today, today)
check("same day: no second gift", s == 4 and not new)
check("until tomorrow in range", Comeback.untilTomorrow(now) > 0 and Comeback.untilTomorrow(now) <= 86400)

-- Gifts.
check("day 1 gift is coins", Comeback.gift(1).coins ~= nil)
check("day 7 gift is a Legendary egg", Comeback.gift(7).egg == "Aurora")
check("day 8 cycles to day 1", Comeback.gift(8) == Comeback.gift(1))
check("gift coins minimum", Comeback.giftCoins(Comeback.gift(1), 0) == C.Daily[1].coins)
check("gift coins scale with rate", Comeback.giftCoins(Comeback.gift(1), 100) == 100 * C.Daily[1].minutes * 60)
check("egg gift pays no coins", Comeback.giftCoins(Comeback.gift(3), 100) == 0)
check("describe egg", Comeback.describe(Comeback.gift(7), 0) == "an Aurora egg")
check("duration h m", Comeback.duration(2 * 3600 + 13 * 60) == "2h 13m")
check("duration m", Comeback.duration(5 * 60 + 9) == "5m")

-- Save fields.
local p = SaveShape.toPlayer({ lastSeen = now, streak = 4, lastGiftDay = today })
check("save keeps lastSeen", p.lastSeen == now)
check("save keeps streak", p.streak == 4 and p.lastGiftDay == today)
local bad = SaveShape.toPlayer({ lastSeen = "x", streak = -5, lastGiftDay = "y" })
check("bad save cleaned", bad.lastSeen == 0 and bad.streak == 0 and bad.lastGiftDay == -1)
local out = {}
p.coins, p.pets, p.clouds, p.nest = 0, {}, {}, {}
SaveShape.write(p, out)
check("write keeps come-back fields", out.lastSeen == now and out.streak == 4 and out.lastGiftDay == today)

assert(failures == 0, failures .. " come-back check(s) failed")
