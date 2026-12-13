-- Checks the store maths: finding items, boosts stacking, passes, packs, receipts.
local Config = require("Config")
local Store = require("Store")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local item, kind = Store.find("coins2x")
check("find a boost by key", item and kind == "boost")
check("unknown key finds nothing", Store.find("free_robux") == nil)
check("id 0 never matches a receipt", Store.find(0) == nil)

local d = { boosts = {}, passes = {}, receipts = {} }
check("no boost: x1 coins", Store.coinMult(d, 100) == 1)
Store.addBoost(d, "coins2x", 15, 100)
check("boost doubles coins", Store.coinMult(d, 100) == 2)
Store.addBoost(d, "coins2x", 15, 200)
check("buying again adds time", Store.left(d, "coins2x", 100) == 30 * 60)
check("boost runs out", Store.coinMult(d, 100 + 30 * 60 + 1) == 1)
Store.clean(d, 100 + 30 * 60 + 1)
check("clean drops old boosts", d.boosts.coins2x == nil)

d.passes.vip = true
check("VIP x1.5", Store.coinMult(d, 0) == 1.5)
d.passes.turbo = true
check("turbo adds walk speed", Store.walkBonus(d, 0) == 4)
check("turbo doubles stamina", Store.staminaMult(d) == 2)
d.passes.bag = true
check("mega bag adds 5", Store.bagExtra(d) == 5)

local pouch = Store.find("pouch")
check("pack gives at least its minimum", Store.packCoins(pouch, 0) == pouch.min)
check("pack scales with income", Store.packCoins(pouch, 1000) == 1000 * pouch.minutes * 60)

check("new receipt not seen", not Store.seen(d, "abc"))
Store.remember(d, "abc")
check("receipt remembered", Store.seen(d, "abc"))
for i = 1, 250 do
	Store.remember(d, "r" .. i)
end
check("receipts capped at 200", #d.receipts == 200)

local SaveShape = require("SaveShape")
if SaveShape.write then
	local saved = {}
	local ok, err = pcall(SaveShape.write, {
		coins = 0, bag = {}, pets = {}, index = {}, clouds = {}, nest = {}, equipped = {}, receipts = {},
		passes = { vip = true, slots = true }, boosts = { coins2x = 999 }, testGrants = { vip = true, coins2x = true },
	}, saved)
	if not ok then
		print(err)
	end
	check("Studio test grants are not saved", ok and saved.passes and saved.passes.vip == nil and saved.passes.slots == true and saved.boosts.coins2x == nil)
end

if failures > 0 then
	error(failures .. " store check(s) failed")
end
