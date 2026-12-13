-- Remote speed limits and argument checks.
local RateLimit = require("RateLimit")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local limit = RateLimit.new(2, 3) -- 2 per second, bursts of 3
local okCount = 0
for _ = 1, 10 do
	if limit:allow("p1", 0) then
		okCount += 1
	end
end
check("a burst stops at the burst size", okCount == 3)
check("another player has their own limit", limit:allow("p2", 0))
check("still blocked a moment later", not limit:allow("p1", 0.2))
check("allowed again after waiting", limit:allow("p1", 0.6))
local later = 0
for _ = 1, 10 do
	if limit:allow("p1", 100) then
		later += 1
	end
end
check("a long wait refills only up to the burst", later == 3)
limit:forget("p1")
check("forgetting a player resets them", limit:allow("p1", 100))

check("good string", RateLimit.isString("bag", 40))
check("empty string rejected", not RateLimit.isString("", 40))
check("long string rejected", not RateLimit.isString(string.rep("a", 41), 40))
check("non-string rejected", not RateLimit.isString({}, 40) and not RateLimit.isString(5, 40))
check("good number", RateLimit.isNumber(1, 0, 2))
check("NaN rejected", not RateLimit.isNumber(0 / 0, -1e9, 1e9))
check("infinity rejected", not RateLimit.isNumber(math.huge, -math.huge, math.huge))
check("out of range rejected", not RateLimit.isNumber(3, 0, 2))

if failures > 0 then
	error(failures .. " test(s) failed")
end
