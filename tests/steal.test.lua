-- Checks the stealing rules: who can steal, timers carried, shields, tags.
local Config = require("Config")
local Steal = require("Steal")
local S = Config.Steal

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local function player()
	return { nest = {}, nestSize = 3, coins = 0 }
end

local t = 1000
local thief, victim = player(), player()
victim.nest = { { egg = "Sun", ends = t + 40 }, { egg = "Rain", ends = t + 5 } }

check("you can't steal your own egg", not Steal.canSteal(thief, victim, t, true))
check("a fresh thief can steal", Steal.canSteal(thief, victim, t, false))

local carried = Steal.take(victim, 1, t, 42)
check("the stolen egg leaves the victim's nest", #victim.nest == 1 and victim.nest[1].egg == "Rain")
check("the stolen egg keeps its hatch time left", carried.egg == "Sun" and carried.remaining == 40)
check("the egg remembers its owner", carried.fromUserId == 42)
check("taking a missing slot gives nothing", Steal.take(victim, 9, t, 42) == nil)

thief.stolen = carried
check("you can't carry two stolen eggs", not Steal.canSteal(thief, victim, t, false))
thief.stolen = nil
thief.stealCooldownUntil = t + S.ThiefCooldown
local ok, why = Steal.canSteal(thief, player(), t, false)
check("thief cooldown blocks a quick second steal", not ok and why:find("Wait") ~= nil)
check("cooldown ends", Steal.canSteal(thief, player(), t + S.ThiefCooldown, false))

local shielded = player()
shielded.shieldUntil = t + S.ShieldSeconds
local ok2, why2 = Steal.canSteal(player(), shielded, t, false)
check("a shielded nest can't be robbed", not ok2 and why2:find("shielded") ~= nil)

-- Placing a carried egg: time left continues, full nests refuse.
local home = player()
check("carried egg fits in a nest with room", Steal.place(home, carried, t + 10))
check("hatch time continues where it left off", home.nest[1].ends == t + 10 + 40)
home.nest = { {}, {}, {} }
check("a full nest refuses the egg", not Steal.place(home, carried, t))

-- Speed and tagging.
check("carrying slows you down", Steal.carrySpeed("Sun") < S.NormalSpeed)
check("a rain egg slows you even more", Steal.carrySpeed("Rain") < Steal.carrySpeed("Sun"))
check("close enough counts as a tag", Steal.isTagged(S.TagDistance))
check("too far is not a tag", not Steal.isTagged(S.TagDistance + 0.5))

-- A thief who saw a different egg takes nothing.
local v2 = player()
v2.nest = { { egg = "Rain", ends = t + 30 } }
check("wrong expected egg takes nothing", Steal.take(v2, 1, t, 2, "Thunder") == nil and #v2.nest == 1)
check("right expected egg is taken", Steal.take(v2, 1, t, 2, "Rain") ~= nil and #v2.nest == 0)

if failures > 0 then
	error(failures .. " test(s) failed")
end
