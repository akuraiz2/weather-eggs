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
local Goals = require(Shared.Goals)
local PlayerData = require(script.Parent.PlayerData)
local Guard = require(script.Parent.Guard)
local Activity = require(script.Parent.Activity)
local WeatherEvents = require(script.Parent.WeatherEvents)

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
		if #d.nest < Hatch.nestCap(d) then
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

-- Daily and weekly goals --------------------------------------------------

local goalFn = Instance.new("RemoteFunction")
goalFn.Name = "ClaimGoal"
goalFn.Parent = remotes

local function incomeCoins(d, minutes)
	return math.floor(Income.rate(d) * 60 * (minutes or 0))
end

-- Pay what the reset auto-claimed (finished goals you forgot to claim).
local function refresh(player, d)
	local out = Goals.refresh(d, now())
	if out.tokens > 0 or out.incomeMinutes > 0 then
		d.coins += incomeCoins(d, out.incomeMinutes)
		PlayerData.toast(player, "Goals you finished were claimed for you: +" .. out.tokens .. " Weather Tokens")
		PlayerData.fx(player, "goal", { tokens = out.tokens })
		PlayerData.push(player)
	end
end

goalFn.OnServerInvoke = function(player, kind, id)
	local d = PlayerData.get(player)
	if not d or busy[player] or not Guard.allow(player, "ClaimGoal")
		or (kind ~= "daily" and kind ~= "weekly" and kind ~= "all")
		or (kind ~= "all" and not Guard.isString(id, 20)) then
		return { ok = false }
	end
	busy[player] = true
	refresh(player, d)
	local r, why = Goals.claim(d, now(), kind, id)
	local result = { ok = false, text = why }
	if r then
		local coins = incomeCoins(d, r.incomeMinutes)
		d.coins += coins
		result = { ok = true, text = "+" .. r.tokens .. " Weather Tokens" .. (coins > 0 and (" and +" .. coins .. " coins") or "") }
		PlayerData.fx(player, "goal", { tokens = r.tokens })
	end
	PlayerData.push(player)
	busy[player] = nil
	return result
end

-- Count what players do. "event" = took part in an event (once per event).
Activity.on(function(player, d, action, info)
	local t = now()
	local s = WeatherEvents.state
	local moved = false
	if s.event and d.goalEventSeen ~= s.startedAt then
		d.goalEventSeen = s.startedAt
		moved = Goals.track(d, t, "event", {}) or moved
	end
	info.event = s.event ~= nil
	moved = Goals.track(d, t, action, info) or moved
	if moved then
		PlayerData.push(player)
	end
end)

-- On join and at each new day / week: pay forgotten finished goals.
Players.PlayerAdded:Connect(function(player)
	for _ = 1, 40 do
		local d = PlayerData.get(player)
		if d then
			task.delay(6, refresh, player, d)
			return
		end
		task.wait(0.5)
	end
end)
task.spawn(function()
	while true do
		task.wait(30)
		for _, player in ipairs(Players:GetPlayers()) do
			local d = PlayerData.get(player)
			if d then
				refresh(player, d)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	busy[player] = nil
end)
