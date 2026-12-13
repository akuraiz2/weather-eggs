-- Daily calendar claims and the free lucky spin (server). The client only
-- asks; the server checks the day / cooldown, picks the prize and gives it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rewards = require(Shared.Rewards)
local Store = require(Shared.Store)
local Hatch = require(Shared.Hatch)
local Eggs = require(Shared.Eggs)
local Income = require(Shared.Income)
local PlayerData = require(script.Parent.PlayerData)
local Guard = require(script.Parent.Guard)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local dailyFn = Instance.new("RemoteFunction")
dailyFn.Name = "ClaimDaily"
dailyFn.Parent = remotes
local spinFn = Instance.new("RemoteFunction")
spinFn.Name = "Spin"
spinFn.Parent = remotes

local rng = Random.new()
local busy = {} -- one request at a time per player

local function now()
	return workspace:GetServerTimeNow()
end

-- Give one prize (daily gift or spin prize). Returns a short text.
local function give(player, d, prize)
	local t = now()
	if prize.egg then
		if #d.nest < d.nestSize then
			table.insert(d.nest, { egg = prize.egg, ends = t + Hatch.seconds(prize.egg, d.clouds) })
			if PlayerData.redraw then
				PlayerData.redraw(d)
			end
			return "A " .. prize.egg .. " egg, now in your nest!"
		end
		local egg = Eggs.byName(prize.egg)
		local coins = (egg and egg.value or 0) * Config.Hatch.FullSellMultiplier
		d.coins += coins
		return "A " .. prize.egg .. " egg (nest full, sold for " .. coins .. " coins)"
	elseif prize.coins then
		local coins = Rewards.coins(prize, Income.rate(d))
		d.coins += coins
		return "+" .. coins .. " coins!"
	elseif prize.boost then
		Store.addBoost(d, prize.boost, prize.boostMinutes, t)
		return prize.label .. " is on!"
	elseif prize.spins then
		d.spins = (d.spins or 0) + prize.spins
		return "+" .. prize.spins .. " lucky spin" .. (prize.spins > 1 and "s" or "") .. "!"
	end
	return ""
end

dailyFn.OnServerInvoke = function(player)
	local d = PlayerData.get(player)
	if not d or busy[player] or not Guard.allow(player, "ClaimDaily") then
		return { ok = false }
	end
	busy[player] = true
	local gift, day = Rewards.claim(d, now())
	local result = { ok = false, text = "Come back tomorrow!" }
	if gift then
		result = { ok = true, day = day, text = "Day " .. day .. ": " .. give(player, d, gift) }
	end
	PlayerData.push(player)
	busy[player] = nil
	return result
end

spinFn.OnServerInvoke = function(player)
	local d = PlayerData.get(player)
	if not d or busy[player] or not Guard.allow(player, "Spin") then
		return { ok = false }
	end
	busy[player] = true
	local cooldown = RunService:IsStudio() and Config.Spin.StudioFreeEvery or Config.Spin.FreeEvery
	local result = { ok = false, text = "No spins yet" }
	if Rewards.useSpin(d, now(), cooldown) then
		local index = Rewards.pick(Config.Spin.Prizes, rng:NextNumber())
		local prize = Config.Spin.Prizes[index]
		-- The prize is given now; the client shows it when the wheel stops.
		result = { ok = true, index = index, text = give(player, d, prize) }
	end
	PlayerData.push(player)
	busy[player] = nil
	return result
end

Players.PlayerRemoving:Connect(function(player)
	busy[player] = nil
end)
