-- Checks hatching times, pet earnings, nest splitting and the shop.
local Config = require("Config")
local Hatch = require("Hatch")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local function newPlayer(coins)
	return {
		coins = coins,
		bag = {},
		bagSize = Config.StartBagSize,
		bagLevel = 0,
		nest = {},
		nestSize = Config.StartNestSize,
		nestLevel = 0,
		pets = {},
		clouds = {},
	}
end

-- Hatch time and matching clouds.
check("rain egg takes its base time", Hatch.seconds("Rain", {}) == Config.Hatch.Seconds.Rain)
check("matching cloud makes it faster", Hatch.seconds("Rain", { "Rain" }) == Config.Hatch.Seconds.Rain / Config.Hatch.MatchSpeed)
check("other clouds don't help", Hatch.seconds("Rain", { "Sun", "Snow" }) == Config.Hatch.Seconds.Rain)
check("rare eggs take longer than common ones", Hatch.seconds("Thunder", {}) > Hatch.seconds("Rain", {}))

-- Pet earnings.
check("no pets earn nothing", Hatch.totalRate({}) == 0)
check("pet rates add up", Hatch.totalRate({ "Rain", "Thunder" }) == Config.Hatch.PetRate.Rain + Config.Hatch.PetRate.Thunder)

-- Nest split: most valuable eggs hatch, the rest sell.
local toNest, toSell = Hatch.split({ "Rain", "Thunder", "Snow", "Sun" }, 2)
check("2 free slots take 2 eggs", #toNest == 2 and #toSell == 2)
check("the rarest egg goes in the nest", toNest[1] == "Thunder" and toNest[2] == "Sun")
local n2, s2 = Hatch.split({ "Rain" }, 0)
check("a full nest sells everything", #n2 == 0 and #s2 == 1)
local n3, s3 = Hatch.split({ "Rain", "Snow" }, 5)
check("room for all: nothing is sold", #n3 == 2 and #s3 == 0)

-- Shop prices grow.
check("bag upgrade costs more each level", Hatch.upgradeCost("Bag", 1) > Hatch.upgradeCost("Bag", 0))
check("first bag upgrade costs the base", Hatch.upgradeCost("Bag", 0) == Config.Shop.Bag.Base)

-- Buying.
local poor = newPlayer(0)
local ok1, why1 = Hatch.canBuy(poor, "bag")
check("can't buy without coins", not ok1 and why1 == "Not enough coins")
local rich = newPlayer(100000)
local ok2, price = Hatch.canBuy(rich, "bag")
check("can buy with enough coins", ok2 and price == Config.Shop.Bag.Base)
Hatch.apply(rich, "bag", price)
check("bag grows by 1", rich.bagSize == Config.StartBagSize + 1 and rich.bagLevel == 1)
check("coins are spent", rich.coins == 100000 - price)

local okN, priceN = Hatch.canBuy(rich, "nest")
Hatch.apply(rich, "nest", priceN)
check("nest grows by 1", okN and rich.nestSize == Config.StartNestSize + 1)

local okC, priceC = Hatch.canBuy(rich, "cloud_Rain")
Hatch.apply(rich, "cloud_Rain", priceC)
check("rain cloud is added", okC and rich.clouds[1] == "Rain")
local okC2, whyC2 = Hatch.canBuy(rich, "cloud_Rain")
check("can't buy the same cloud twice", not okC2 and whyC2 == "Owned")
Hatch.apply(rich, "cloud_Snow", select(2, Hatch.canBuy(rich, "cloud_Snow")))
Hatch.apply(rich, "cloud_Sun", select(2, Hatch.canBuy(rich, "cloud_Sun")))
local okC3, whyC3 = Hatch.canBuy(rich, "cloud_Thunder")
check("no 4th cloud with 3 slots", not okC3 and whyC3 == "No cloud slots")

local okX, whyX = Hatch.canBuy(rich, "free_money")
check("unknown items are refused", not okX and whyX == "Unknown item")

local maxed = newPlayer(10 ^ 12)
maxed.bagLevel = Config.Shop.Bag.MaxLevel
local okM, whyM = Hatch.canBuy(maxed, "bag")
check("maxed bag can't be bought", not okM and whyM == "Maxed")

if failures > 0 then
	error(failures .. " test(s) failed")
end
