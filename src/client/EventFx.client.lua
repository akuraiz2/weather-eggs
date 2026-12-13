-- Weather event visuals (client only): a big announcement, weather around
-- the camera (storm rain, heat shimmer, snowfall), Aurora Night's dark sky
-- and light ribbons, a rainbow arc in the sky, jagged
-- lightning with flash and shake, and a countdown pulse before events.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Fx = require(script.Parent:WaitForChild("Fx"))
local fxEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Fx")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local YELLOW = Color3.fromRGB(255, 225, 77)

local function eventInfo(name)
	for _, e in ipairs(Config.Events.List) do
		if e.name == name then
			return e
		end
	end
	return nil
end

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- A box that follows the camera; weather particles fall around you.
local weatherBox = Instance.new("Part")
weatherBox.Name = "WeatherBox"
weatherBox.Anchored = true
weatherBox.CanCollide = false
weatherBox.CanQuery = false
weatherBox.CanTouch = false
weatherBox.Transparency = 1
weatherBox.Size = Vector3.new(90, 1, 90)
weatherBox.Parent = workspace

local function emitter(props)
	local e = Instance.new("ParticleEmitter")
	e.Texture = SPARKLE
	e.Enabled = false
	e.EmissionDirection = Enum.NormalId.Bottom
	e.LightEmission = 0.4
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Parent = weatherBox
	return e
end

local rain = emitter({
	Color = ColorSequence.new(Color3.fromRGB(170, 200, 255)),
	Size = NumberSequence.new(0.12),
	Lifetime = NumberRange.new(1, 1.4),
	Speed = NumberRange.new(70, 90),
	Rate = 600,
	Squash = NumberSequence.new(-3), -- long streaks
	Transparency = NumberSequence.new(0.3),
})
local heat = emitter({
	Color = ColorSequence.new(Color3.fromRGB(255, 190, 90)),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.5), NumberSequenceKeypoint.new(1, 0) }),
	Lifetime = NumberRange.new(3, 5),
	Speed = NumberRange.new(9, 13), -- drift down from above, then float back up
	Acceleration = Vector3.new(0, 4, 0),
	Rate = 60,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 1) }),
})
local glitter = emitter({
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 99, 99)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 230, 80)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(90, 200, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 120, 255)),
	}),
	Size = NumberSequence.new(0.4),
	Lifetime = NumberRange.new(3, 4),
	Speed = NumberRange.new(4, 8),
	Rate = 40,
	LightEmission = 1,
})

local snow = emitter({
	Color = ColorSequence.new(Color3.fromRGB(240, 248, 255)),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.25) }),
	Lifetime = NumberRange.new(5, 7),
	Speed = NumberRange.new(5, 8),
	Acceleration = Vector3.new(1.5, 0, 0.8), -- a soft sideways drift
	RotSpeed = NumberRange.new(-60, 60),
	Rate = 120,
	LightEmission = 0.2,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
})

-- Aurora Night: the sky goes dark blue and slow ribbons of light (rows of
-- thin neon boxes) wave high above the map.
local auroraFolder = nil
local auroraStart = 0
local AURORA = { Color3.fromRGB(110, 240, 200), Color3.fromRGB(150, 128, 232), Color3.fromRGB(117, 200, 243) }
local function showAurora(on)
	if on and not auroraFolder then
		auroraFolder = Instance.new("Folder")
		auroraFolder.Name = "AuroraRibbons"
		for r = 1, 3 do
			for i = 0, 23 do
				local p = Instance.new("Part")
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.CastShadow = false
				p.Material = Enum.Material.Neon
				p.Color = AURORA[r]
				p.Size = Vector3.new(26, 22 + r * 4, 1)
				p.Transparency = 1
				p:SetAttribute("Row", r)
				p:SetAttribute("Step", i)
				p.Parent = auroraFolder
				TweenService:Create(p, TweenInfo.new(3), { Transparency = 0.55 + r * 0.08 }):Play()
			end
		end
		auroraStart = os.clock()
		auroraFolder.Parent = workspace
	elseif not on and auroraFolder then
		local f = auroraFolder
		auroraFolder = nil
		for _, p in ipairs(f:GetChildren()) do
			TweenService:Create(p, TweenInfo.new(2), { Transparency = 1 }):Play()
		end
		Debris:AddItem(f, 2.2)
	end
end
RunService.Heartbeat:Connect(function()
	if not auroraFolder then
		return
	end
	local t = os.clock() - auroraStart
	for _, p in ipairs(auroraFolder:GetChildren()) do
		local r, i = p:GetAttribute("Row"), p:GetAttribute("Step")
		local x = (i - 12) * 24
		local z = -180 + r * 70 + math.sin(i * 0.45 + t * 0.35 + r) * 30
		local y = 230 + r * 18 + math.sin(i * 0.3 + t * 0.5) * 8
		p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, math.cos(i * 0.45 + t * 0.35 + r) * 0.6, 0)
	end
end)

-- Night sky for Aurora Night (tweens the clock and dims the light).
local dayLight = { ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness, OutdoorAmbient = Lighting.OutdoorAmbient }
local function setNight(on)
	local goal = on and { ClockTime = 21.5, Brightness = math.max(0.6, dayLight.Brightness * 0.45), OutdoorAmbient = Color3.fromRGB(110, 120, 170) }
		or dayLight
	TweenService:Create(Lighting, TweenInfo.new(3), goal):Play()
end

RunService.RenderStepped:Connect(function()
	weatherBox.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 30, 0))
end)

-- Rainbow arc over the field: bands of small neon parts on a half circle.
local RAINBOW = {
	Color3.fromRGB(255, 99, 99), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 230, 80),
	Color3.fromRGB(110, 230, 140), Color3.fromRGB(90, 170, 255), Color3.fromRGB(180, 120, 255),
}
local arc -- a Model built around (0,0,0), then placed once over the map
-- The arc stands still in the sky (it used to turn with your camera, which
-- looked odd): a big half circle spanning the whole map, set back so it frames
-- the Storm Field from most islands.
local ARC_FRAME = CFrame.new(0, Config.Map.BaseY - 30, -40) * CFrame.Angles(0, math.rad(20), 0)
local function showArc(on)
	if arc then
		local old = arc
		arc = nil
		for _, p in ipairs(old:GetChildren()) do
			if p:IsA("BasePart") then
				TweenService:Create(p, TweenInfo.new(1.5), { Transparency = 1 }):Play()
			end
		end
		Debris:AddItem(old, 1.6)
	end
	if not on then
		return
	end
	arc = Instance.new("Model")
	arc.Name = "RainbowArc"
	local segments = math.floor(28 * Fx.quality()) + 8
	local first
	for band, color in ipairs(RAINBOW) do
		local radius = 235 - band * 7
		for i = 0, segments - 1 do
			local a0 = i / segments * math.pi
			local a1 = (i + 1) / segments * math.pi
			local p0 = Vector3.new(math.cos(a0) * radius, math.sin(a0) * radius, 0)
			local p1 = Vector3.new(math.cos(a1) * radius, math.sin(a1) * radius, 0)
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = color
			part.Transparency = 1
			part.Size = Vector3.new(7, 7, (p1 - p0).Magnitude + 0.6)
			part.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
			part.Parent = arc
			first = first or part
			TweenService:Create(part, TweenInfo.new(2), { Transparency = 0.35 }):Play()
		end
	end
	arc.WorldPivot = CFrame.new()
	arc:PivotTo(ARC_FRAME)
	arc.Parent = workspace
end

-- Brighter sun rays in a heatwave.
local sunRays = Lighting:FindFirstChildOfClass("SunRaysEffect")
local normalRays = sunRays and sunRays.Intensity or 0.04

local current = nil
local function onEventChanged()
	local event = eventInfo(ReplicatedStorage:GetAttribute("EventName"))
	rain.Enabled = event ~= nil and event.name == "Thunderstorm"
	heat.Enabled = event ~= nil and event.name == "Heatwave"
	glitter.Enabled = event ~= nil and event.name == "Rainbow Drop"
	snow.Enabled = event ~= nil and event.name == "Snowfall"
	snow.Rate = 120 * Fx.quality()
	local night = event ~= nil and event.night == true
	if night ~= (auroraFolder ~= nil) then
		setNight(night)
	end
	showAurora(night)
	rain.Rate = 600 * Fx.quality()
	if sunRays then
		TweenService:Create(sunRays, TweenInfo.new(2), {
			Intensity = (event and event.name == "Heatwave") and 0.25 or normalRays,
		}):Play()
	end
	showArc(event ~= nil and event.name == "Rainbow Drop")
	if event and (not current or current ~= event.name) then
		Fx.screenFlash(rgb(event.color), 0.35)
		Fx.banner(string.upper(event.name), rgb(event.color), event.text)
		Fx.shake(0.3, 0.4)
	elseif not event and current then
		Fx.banner("CLEAR SKIES", Color3.fromRGB(200, 230, 255), "The " .. current .. " is over")
	end
	current = event and event.name or nil
end
ReplicatedStorage:GetAttributeChangedSignal("EventName"):Connect(onEventChanged)
onEventChanged()

-- Lightning: jagged bolt, flash, scorch ring; shake if it's close to you.
fxEvent.OnClientEvent:Connect(function(kind, info)
	if kind ~= "strike" or type(info) ~= "table" then
		return
	end
	local pos, top = info.pos, info.top
	local points = { Vector3.new(pos.X, top, pos.Z) }
	local steps = 7
	for i = 1, steps - 1 do
		local y = top - (top - pos.Y) * i / steps
		table.insert(points, Vector3.new(pos.X + math.random(-40, 40) / 10, y, pos.Z + math.random(-40, 40) / 10))
	end
	table.insert(points, pos)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		for _, width in ipairs({ 0.6, 1.8 }) do
			local seg = Instance.new("Part")
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.Material = Enum.Material.Neon
			seg.Color = width < 1 and Color3.new(1, 1, 1) or YELLOW
			seg.Transparency = width < 1 and 0 or 0.5
			seg.Size = Vector3.new(width, width, (b - a).Magnitude)
			seg.CFrame = CFrame.lookAt((a + b) / 2, b)
			seg.Parent = workspace
			TweenService:Create(seg, TweenInfo.new(0.35), { Transparency = 1 }):Play()
			Debris:AddItem(seg, 0.4)
		end
	end
	Fx.light(pos + Vector3.new(0, 4, 0), YELLOW, 10, 50, 0.5)
	Fx.burst(pos + Vector3.new(0, 1, 0), YELLOW, 24, 30, 1)
	Fx.ring(pos + Vector3.new(0, 0.2, 0), Color3.fromRGB(40, 30, 60), 2, 16, 2.5, 0.3) -- scorch
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local dist = root and (root.Position - pos).Magnitude or math.huge
	if dist < 45 then
		Fx.shake(dist < 15 and 0.9 or 0.4, 0.35)
		Fx.screenFlash(Color3.new(1, 1, 1), dist < 15 and 0.6 or 0.25)
	end
end)

-- Countdown: the event pill shakes each second in the last 10 seconds.
task.spawn(function()
	while true do
		task.wait(1)
		local nextAt = ReplicatedStorage:GetAttribute("NextAt")
		local left = nextAt and nextAt - workspace:GetServerTimeNow()
		if left and left > 0 and left <= 10 and ReplicatedStorage:GetAttribute("NextEvent") then
			local gui = player.PlayerGui:FindFirstChild("WeatherEggsHUD")
			local pill = gui and gui:FindFirstChild("Event", true)
			Fx.bump(pill, 0.1)
		end
	end
end)
