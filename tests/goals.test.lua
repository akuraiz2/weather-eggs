-- Daily and weekly goals: same goals for everyone, forgiving resets.
local Config = require("Config")
local Goals = require("Goals")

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
local t = 20000 * DAY + 3600 -- some Monday-ish day
local today = Goals.dailyFor(Goals.dayOf(t))
check("3 daily goals", #today == Config.Goals.DailyCount)
check("no repeats in a day", today[1].id ~= today[2].id and today[2].id ~= today[3].id and today[1].id ~= today[3].id)
check("same goals for everyone", Goals.dailyFor(20000)[1].id == Goals.dailyFor(20000)[1].id)
local differs = false
for k = 1, 10 do
	if Goals.dailyFor(20000 + k)[1].id ~= today[1].id then
		differs = true
	end
end
check("goals change from day to day", differs)

-- Fake a day where all goals are simple catches for the tests.
local d = { tokens = 0 }
Goals.refresh(d, t)
local v = Goals.view(d, t)
check("view has 3 daily and 5 weekly", #v.daily == 3 and #v.weekly == #Config.Goals.Weekly)
check("reset times in range", v.resetIn > 0 and v.resetIn <= DAY and v.weekResetIn > 0 and v.weekResetIn <= 7 * DAY)

for _ = 1, 300 do
	Goals.track(d, t, "catch", { egg = "Thunder", rarity = "Rare", zone = "Isle1", event = true })
end
for _ = 1, 5 do
	Goals.track(d, t, "hatch", {})
	Goals.track(d, t, "merge", {})
end
v = Goals.view(d, t)
local allFinished = true
for _, row in ipairs(v.daily) do
	allFinished = allFinished and row.have == row.need
end
check("every daily goal can be finished", allFinished and v.allDone)
check("progress never passes the goal", v.weekly[1].have == v.weekly[1].need)
local first = v.daily[1]
local r = Goals.claim(d, t, "daily", first.id)
check("claim pays tokens", r and r.tokens == first.tokens and d.tokens == first.tokens)
check("cannot claim twice", Goals.claim(d, t, "daily", first.id) == nil)
check("all-done bonus", Goals.claim(d, t, "all") and d.tokens == first.tokens + Config.Goals.AllDailyBonus)
check("cannot claim unknown goal", Goals.claim(d, t, "daily", "nope") == nil)
local w = Goals.claim(d, t, "weekly", "catch300")
check("weekly claim pays", w and w.tokens == 60)
check("finished all daily goals counts toward the weekly", d.goals.weekHave.daily3 == 1)

-- Forgiving reset: the two unclaimed daily goals are paid next day.
local before = d.tokens
local out = Goals.refresh(d, t + DAY)
check("unclaimed finished goals paid at the reset", out.tokens == v.daily[2].tokens + v.daily[3].tokens and d.tokens == before + out.tokens)
check("new day starts fresh", (d.goals.have[v.daily[2].id] or 0) == 0)
check("week progress kept inside the week or reset at week end",
	Goals.weekOf(t + DAY) ~= Goals.weekOf(t) or d.goals.weekHave.hatch30 == 5)

-- Unfinished goals pay nothing.
local lazy = { tokens = 0 }
Goals.track(lazy, t, "hatch", {})
local lazyOut = Goals.refresh(lazy, t + 8 * DAY)
check("unfinished goals pay nothing", lazyOut.tokens == 0)

-- Clean keeps only good data.
local c = Goals.clean({ day = 5, have = { catch25 = 3, bad = "x" }, claimed = { hatch3 = true, junk = 1 }, weekHave = {}, weekClaimed = {} })
check("clean keeps numbers and flags", c.day == 5 and c.have.catch25 == 3 and c.have.bad == nil and c.claimed.hatch3 and c.claimed.junk == nil)

if failures > 0 then
	error(failures .. " test(s) failed")
end
