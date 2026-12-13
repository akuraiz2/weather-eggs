-- Pure store rules: which item a key or id is, what a boost or pass does,
-- and how many coins a coin pack gives. No Roblox services (tests run
-- outside Studio). The server grants; this only does the maths.
local Config = require(script.Parent.Config)

local Store = {}
local S = Config.Store

-- Find an item by key ("coins2x") or id. Returns item, kind
-- ("boost" | "coins" | "pass").
function Store.find(keyOrId)
	for kind, list in pairs({ boost = S.Boosts, coins = S.Coins, pass = S.Passes }) do
		for _, item in ipairs(list) do
			if item.key == keyOrId or (type(keyOrId) == "number" and item.id ~= 0 and item.id == keyOrId) then
				return item, kind
			end
		end
	end
	return nil, nil
end

-- Seconds left on a boost (0 if none).
function Store.left(d, key, now)
	local ends = d.boosts and d.boosts[key]
	return ends and math.max(0, ends - now) or 0
end

-- Add a boost; buying again while active adds more time.
function Store.addBoost(d, key, minutes, now)
	d.boosts = d.boosts or {}
	local from = math.max(now, d.boosts[key] or 0)
	d.boosts[key] = from + minutes * 60
end

-- Drop boosts that have run out (keeps saves small).
function Store.clean(d, now)
	for key, ends in pairs(d.boosts or {}) do
		if ends <= now then
			d.boosts[key] = nil
		end
	end
end

function Store.hasPass(d, key)
	return d.passes ~= nil and d.passes[key] == true
end

local function pass(key)
	return (Store.find(key))
end

-- Coin multiplier from boosts and passes (x2 coins boost, x1.5 VIP).
function Store.coinMult(d, now)
	local m = 1
	if Store.left(d, "coins2x", now) > 0 then
		m *= 2
	end
	if Store.hasPass(d, "vip") then
		m *= pass("vip").coinMult
	end
	return m
end

-- Extra nest seconds per real second (2x hatch speed = 1 extra).
function Store.hatchExtra(d, now)
	return Store.left(d, "hatch2x", now) > 0 and 1 or 0
end

-- Extra walk speed from the speed boost and the Turbo pass.
function Store.walkBonus(d, now)
	local w = 0
	if Store.left(d, "speed", now) > 0 then
		w += pass("speed").walk
	end
	if Store.hasPass(d, "turbo") then
		w += pass("turbo").walk
	end
	return w
end

function Store.staminaMult(d)
	return Store.hasPass(d, "turbo") and pass("turbo").stamina or 1
end

function Store.bagExtra(d)
	return Store.hasPass(d, "bag") and pass("bag").bag or 0
end

-- Coins a pack gives: minutes of current income, at least its minimum.
function Store.packCoins(item, ratePerSecond)
	return math.max(item.min, math.floor((ratePerSecond or 0) * item.minutes * 60))
end

-- Was this purchase already granted? (receipts keeps the last 200 ids)
function Store.seen(d, purchaseId)
	for _, id in ipairs(d.receipts or {}) do
		if id == purchaseId then
			return true
		end
	end
	return false
end

function Store.remember(d, purchaseId)
	d.receipts = d.receipts or {}
	table.insert(d.receipts, purchaseId)
	while #d.receipts > 200 do
		table.remove(d.receipts, 1)
	end
end

return Store
