-- Checks the 7-day calendar and the free lucky spin.
local Config = require("Config")
local Rewards = require("Rewards")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local DAY = 86400
local t = 100 * DAY + 500
local d = { streak = 0, lastGiftDay = -1 }
check("new player can claim", Rewards.canClaim(d, t))
local gift, day = Rewards.claim(d, t)
check("first claim is day 1", day == 1 and gift == Config.Comeback.Daily[1])
check("only one claim a day", not Rewards.canClaim(d, t + 3600) and Rewards.claim(d, t + 3600) == nil)
for k = 2, 7 do
	gift, day = Rewards.claim(d, t + (k - 1) * DAY)
end
check("day 7 is the big gift", day == 7 and gift.egg == "Aurora")
gift, day = Rewards.claim(d, t + 7 * DAY)
check("after day 7 the calendar starts again", day == 1 and d.streak == 8)
gift, day = Rewards.claim(d, t + 9 * DAY)
check("missing a day never resets: next day in the list", day == 2 and d.streak == 9)
local cal = Rewards.calendar(d, t + 9 * DAY)
check("calendar shows today claimed", cal.ready == false and cal.day == 2)
cal = Rewards.calendar(d, t + 20 * DAY)
check("calendar after a long break: next day ready", cal.ready and cal.day == 3)

-- Spin.
local s = { spins = 0, nextSpin = 0 }
check("first spin is free", Rewards.spinReady(s, t) and Rewards.useSpin(s, t, 100))
check("free spin has a cooldown", not Rewards.spinReady(s, t + 50) and Rewards.freeIn(s, t + 50) == 50)
s.spins = 1
check("extra spins skip the wait", Rewards.useSpin(s, t + 50, 100) and s.spins == 0)
check("no spins left", not Rewards.useSpin(s, t + 60, 100))
local P = Config.Spin.Prizes
check("pick low roll = first prize", Rewards.pick(P, 0) == 1)
check("pick top roll = last prize", Rewards.pick(P, 0.99999) == #P)
local odds = Rewards.odds(P)
local sum = 0
for _, o in ipairs(odds) do
	sum += o
end
check("odds add up to 100%", math.abs(sum - 1) < 1e-9)
check("Aurora egg is the rarest prize", odds[#P] < 0.02)
check("coin prize scales with income", Rewards.coins(P[1], 10) == math.max(P[1].coins, 10 * P[1].minutes * 60))

if failures > 0 then
	error(failures .. " reward check(s) failed")
end
