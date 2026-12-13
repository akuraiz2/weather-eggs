-- Runs the weather-event schedule. Every few minutes an event starts
-- (thunderstorm, heatwave, rainbow drop), changes the rules for a while,
-- then ends. The HUD reads the attributes on ReplicatedStorage.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Events = require(Shared.Events)
local PlayerData = require(script.Parent.PlayerData)
local Field = require(script.Parent.Field)
local Stealing = require(script.Parent.Stealing)
local Activity = require(script.Parent.Activity)
local Rarity = require(Shared.Rarity)

local WeatherEvents = {}
WeatherEvents.state = { event = nil, eventDrops = 0 }

local rng = Random.new()
local studio = RunService:IsStudio()
local started = false

local function now()
	return workspace:GetServerTimeNow()
end

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

function WeatherEvents.current()
	return WeatherEvents.state.event
end

-- A soft colour tint over the whole screen while an event runs.
local tint = Instance.new("ColorCorrectionEffect")
tint.Name = "EventTint"
tint.Parent = Lighting

local function setTint(event)
	local goal = event and { TintColor = rgb(event.color):Lerp(Color3.new(1, 1, 1), 0.84), Brightness = -0.015 }
		or { TintColor = Color3.new(1, 1, 1), Brightness = 0 }
	TweenService:Create(tint, TweenInfo.new(2), goal):Play()
end

local function toastAll(text)
	for _, player in ipairs(Players:GetPlayers()) do
		PlayerData.toast(player, text)
	end
end

local function rootOf(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- Keep a point inside the field so dropped eggs land on it.
local function clampToField(x, z)
	local max = Config.Map.FieldRadius - Config.Field.EdgeMargin
	local r = math.sqrt(x * x + z * z)
	if r > max then
		return x / r * max, z / r * max
	end
	return x, z
end

-- Lightning: a yellow ring warns, then a bolt hits. Anyone inside drops
-- their newest egg; a thief loses the stolen egg.
local function strike(event)
	local l = event.lightning
	local x, z
	local onField = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local root = rootOf(player)
		if root and Field.isOver(root.Position) then
			table.insert(onField, root.Position)
		end
	end
	if #onField > 0 and rng:NextNumber() < l.NearPlayerChance then
		local pos = onField[rng:NextInteger(1, #onField)]
		x, z = clampToField(pos.X + rng:NextNumber(-4, 4), pos.Z + rng:NextNumber(-4, 4))
	else
		local p = Eggs.fieldPoint(rng:NextNumber(), rng:NextNumber())
		x, z = p.x, p.z
	end

	local yellow = rgb(Eggs.byName("Thunder").accent)
	local ring = Instance.new("Part")
	ring.Name = "LightningWarning"
	ring.Size = Vector3.new(l.Radius * 2, 0.3, l.Radius * 2)
	ring.CFrame = CFrame.new(x, Field.top + 0.2, z)
	ring.Material = Enum.Material.Neon
	ring.Color = yellow
	ring.Transparency = 0.7
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Parent = Field.folder.Parent
	TweenService:Create(ring, TweenInfo.new(l.Warn), { Transparency = 0.15 }):Play()
	task.wait(l.Warn)
	ring:Destroy()

	-- The bolt itself is drawn by each client (jagged, flash, shake): see EventFx.
	PlayerData.fxAll("strike", { pos = Vector3.new(x, Field.top, z), top = Field.top + Config.Map.StormCloudHeight })

	for _, player in ipairs(Players:GetPlayers()) do
		local root = rootOf(player)
		local d = PlayerData.get(player)
		if root and d and Events.struck(event, root.Position.X - x, root.Position.Z - z) then
			if d.stolen then
				Stealing.returnEgg(player, "zapped")
			elseif #d.bag > 0 then
				local name = table.remove(d.bag)
				local a = rng:NextNumber() * 2 * math.pi
				local ex, ez = clampToField(root.Position.X + math.cos(a) * 6, root.Position.Z + math.sin(a) * 6)
				Field.drop(Eggs.byName(name), ex, ez, root.Position.Y + 4, 0.5)
				PlayerData.toast(player, "Zapped! You dropped a " .. name .. " egg.")
				PlayerData.push(player)
			end
		end
	end
end

-- Event goals and catch tokens, per player, for the running event only.
-- d.eventGoal = { event, startedAt, have, need, done, catchTokens }
local function goalFor(d, s)
	local g = d.eventGoal
	if not g or g.startedAt ~= s.startedAt then
		local goal = s.event.goal
		g = { event = s.event.name, text = goal and goal.text, need = goal and goal.count or 0, tokens = goal and goal.tokens or 0,
			have = 0, done = false, catchTokens = 0, startedAt = s.startedAt }
		d.eventGoal = g
	end
	return g
end

Activity.on(function(player, d, action, info)
	local s = WeatherEvents.state
	if not s.event then
		return
	end
	local g = goalFor(d, s)
	local changed = false
	if action == "catch" and g.catchTokens < Config.Events.MaxCatchTokens then
		local add = math.min(Config.Events.TokenPerCatch, Config.Events.MaxCatchTokens - g.catchTokens)
		g.catchTokens += add
		d.tokens = (d.tokens or 0) + add
		changed = true
	end
	if not g.done then
		local step = Events.goalStep(s.event, action, info, Rarity.atLeast)
		if step > 0 then
			g.have = math.min(g.need, g.have + step)
			changed = true
			if g.have >= g.need then
				g.done = true
				d.tokens = (d.tokens or 0) + g.tokens
				PlayerData.toast(player, "Event goal done! +" .. g.tokens .. " Weather Tokens")
				PlayerData.fx(player, "goal", { tokens = g.tokens, text = g.text })
			end
		end
	end
	if changed then
		PlayerData.push(player)
	end
end)

local function runEvent(event, startedAt, endsAt)
	local s = WeatherEvents.state
	s.event = event
	s.startedAt = startedAt
	s.eventDrops = 0
	ReplicatedStorage:SetAttribute("EventName", event.name)
	ReplicatedStorage:SetAttribute("EventEnds", endsAt)
	for _, player in ipairs(Players:GetPlayers()) do
		local d = PlayerData.get(player)
		if d then
			goalFor(d, s)
			PlayerData.push(player)
		end
	end
	setTint(event)
	toastAll(event.name .. "! " .. event.text)

	-- Heatwave: snow eggs already on the field start melting too.
	if event.melt then
		for _, egg in ipairs(Field.folder:GetChildren()) do
			if egg:GetAttribute("EggType") == event.melt.egg then
				Field.expire(egg, event.melt.seconds)
			end
		end
	end

	while now() < endsAt do
		if event.lightning then
			task.spawn(strike, event)
			task.wait(event.lightning.Every)
		else
			task.wait(1)
		end
	end

	s.event = nil
	s.startedAt = nil
	ReplicatedStorage:SetAttribute("EventName", nil)
	ReplicatedStorage:SetAttribute("EventEnds", nil)
	setTint(nil)
	toastAll("The " .. event.name .. " is over.")
	for _, player in ipairs(Players:GetPlayers()) do
		PlayerData.push(player) -- the event egg leaves the token shop
	end
end

-- Start the schedule (once). Called by GameServer. The schedule comes from
-- UTC time (Events.at), so every server agrees and the countdown never jumps.
function WeatherEvents.start()
	if started then
		return
	end
	started = true
	task.spawn(function()
		local lastSlot = nil
		while true do
			local at = Events.at(now(), studio)
			ReplicatedStorage:SetAttribute("NextEvent", at.nextEvent and at.nextEvent.name)
			ReplicatedStorage:SetAttribute("NextAt", at.nextAt)
			if at.event and at.slot ~= lastSlot then
				lastSlot = at.slot
				ReplicatedStorage:SetAttribute("NextEvent", nil)
				runEvent(at.event, at.startedAt, at.endsAt)
			else
				task.wait(0.5)
			end
		end
	end)
end

return WeatherEvents
