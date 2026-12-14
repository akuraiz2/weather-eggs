-- Weather Token shop: Lucky Charm and the event egg; rebirth pays tokens.
local Config = require("Config")
local Hatch = require("Hatch")
local Events = require("Events")
local Rebirth = require("Rebirth")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local function player(tokens)
	return { coins = 1e9, tokens = tokens, luckLevel = 0, bagLevel = 0, bagSize = 5, nestLevel = 0, nestSize = 3,
		speedLevel = 0, staminaLevel = 0, warmLevel = 0, islandTier = 0, clouds = {}, nest = {}, bag = {}, pets = {}, rebirths = 0 }
end

local d = player(0)
check("lucky charm not sold for coins", not Hatch.canBuy(d, "luck"))
d.tokens = 150
local ok, price = Hatch.canBuy(d, "luck")
check("lucky charm 1 costs 150 tokens", ok and price == 150)
Hatch.apply(d, "luck", price)
check("tokens spent, level up, coins untouched", d.tokens == 0 and d.luckLevel == 1 and d.coins == 1e9)
d.tokens = 1e6
for _ = 2, Config.Shop.Luck.MaxLevel do
	Hatch.apply(d, "luck", select(2, Hatch.canBuy(d, "luck")))
end
check("lucky charm maxes out", not Hatch.canBuy(d, "luck") and d.luckLevel == Config.Shop.Luck.MaxLevel)

local e = player(500)
check("no event egg without an event", not Hatch.canBuy(e, "eventEgg"))
local ctx = { event = Events.byName("Rainbow Drop"), now = 100 }
local okE, priceE = Hatch.canBuy(e, "eventEgg", ctx)
check("rainbow egg costs 200 tokens", okE and priceE == 200)
Hatch.apply(e, "eventEgg", priceE, ctx)
check("event egg goes into the nest", #e.nest == 1 and e.nest[1].egg == "Rainbow" and e.tokens == 300)
e.nest = { {}, {}, {} }
check("full nest blocks the event egg", not Hatch.canBuy(e, "eventEgg", ctx))
for _, name in ipairs(Config.Events.Cycle) do
	check("event has a shop egg: " .. name, Config.Tokens.EventEgg[name] ~= nil)
end

local r = player(10)
Rebirth.apply(r)
check("rebirth pays tokens", r.tokens == 10 + Config.Tokens.Rebirth)

-- +3 Nest Slots pass.
check("nest cap without the pass", Hatch.nestCap({ nestSize = 4 }) == 4)
check("nest cap with the pass", Hatch.nestCap({ nestSize = 4, passes = { nest3 = true } }) == 7)

if failures > 0 then
	error(failures .. " test(s) failed")
end
