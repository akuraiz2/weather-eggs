-- Pure rate limiting (a "token bucket"): each key may act `rate` times per
-- second, with short bursts up to `burst`. Times are passed in, so tests run
-- outside Studio. The server uses this through Guard.
local RateLimit = {}
RateLimit.__index = RateLimit

function RateLimit.new(rate, burst)
	return setmetatable({ rate = rate, burst = burst or rate, keys = {} }, RateLimit)
end

-- True if `key` may act now (and uses up one action).
function RateLimit:allow(key, now)
	local b = self.keys[key]
	if not b then
		b = { left = self.burst, at = now }
		self.keys[key] = b
	end
	b.left = math.min(self.burst, b.left + (now - b.at) * self.rate)
	b.at = now
	if b.left >= 1 then
		b.left -= 1
		return true
	end
	return false
end

function RateLimit:forget(key)
	self.keys[key] = nil
end

-- Argument checks for remotes: never trust what a client sends.
function RateLimit.isString(v, maxLen)
	return type(v) == "string" and #v > 0 and #v <= (maxLen or 64)
end

-- A real number (not NaN or infinity) between lo and hi.
function RateLimit.isNumber(v, lo, hi)
	return type(v) == "number" and v == v and v > -math.huge and v < math.huge and v >= lo and v <= hi
end

return RateLimit
