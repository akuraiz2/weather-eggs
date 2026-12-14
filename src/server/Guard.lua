-- Guards every client -> server remote: a per-player speed limit and
-- argument checks. Spam beyond the limit is dropped quietly.
--   if not Guard.allow(player, "Buy") then return end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RateLimit = require(ReplicatedStorage:WaitForChild("Shared").RateLimit)

local Guard = {}

-- Actions per second (and burst) for each remote.
local LIMITS = {
	Buy = { 5, 8 },
	Pets = { 5, 10 },
	StoreBuy = { 2, 3 },
	ClaimDaily = { 1, 2 },
	Spin = { 1, 2 },
	Settings = { 2, 5 },
	Tutorial = { 2, 4 },
	ClaimGoal = { 2, 4 },
}

local limiters = {}
for name, l in pairs(LIMITS) do
	limiters[name] = RateLimit.new(l[1], l[2])
end

local warned = {}

function Guard.allow(player, remoteName)
	local limiter = limiters[remoteName]
	if not limiter then
		return true
	end
	if limiter:allow(player, os.clock()) then
		return true
	end
	if not warned[player] then
		warned[player] = true
		warn("Guard: " .. player.Name .. " is sending " .. remoteName .. " too fast; extra requests are ignored")
	end
	return false
end

Guard.isString = RateLimit.isString
Guard.isNumber = RateLimit.isNumber

Players.PlayerRemoving:Connect(function(player)
	for _, limiter in pairs(limiters) do
		limiter:forget(player)
	end
	warned[player] = nil
end)

return Guard
