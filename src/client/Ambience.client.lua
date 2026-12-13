-- World ambience (client only, looks only): the storm cloud turns, rains and
-- flashes; wind streaks drift over the field; puddles ripple when eggs land;
-- island undersides bob with cloud wisps beneath; bridges dip when walked on
-- and sparkle; a sea of blocky clouds scrolls far below the map.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Fx = require(script.Parent:WaitForChild("Fx"))
local fxEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Fx")
local player = Players.LocalPlayer

local M = Config.Map
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local Q = Fx.quality()

-- The map streams in and out, so parts are picked up by scan() (bottom of
-- the file) whenever they appear, and dropped when they go away.
local map = workspace:WaitForChild("Map")

local folder = Instance.new("Folder")
folder.Name = "Ambience"
folder.Parent = workspace

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function block(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = props.Parent or folder
	return p
end

local fieldTop = M.BaseY + M.FieldHeight / 2
local updaters = {} -- functions(t, dt) run every frame
local start = os.clock()

---------------------------------------------------------------------------
-- Storm cloud: slow turn and breathing, rain underneath, flashes inside.
local cloudCenter = Vector3.new(0, M.BaseY + M.StormCloudHeight, 0)
local puffs = {} -- part -> { offset = CFrame from the centre, color }
local function cloudFrame(t)
	return CFrame.new(cloudCenter + Vector3.new(0, math.sin(t * 0.6) * 0.4, 0)) * CFrame.Angles(0, t * 0.04, 0)
end
table.insert(updaters, function(t)
	local frame = cloudFrame(t)
	for puff, info in pairs(puffs) do
		puff.CFrame = frame * info.offset
	end
end)

local rainBox = block({
	Name = "StormRain",
	Transparency = 1,
	Size = Vector3.new(70, 1, 44),
	CFrame = CFrame.new(cloudCenter - Vector3.new(0, 10, 0)),
})
local rain = Instance.new("ParticleEmitter")
rain.Texture = SPARKLE
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Color = ColorSequence.new(Color3.fromRGB(170, 200, 255))
rain.LightEmission = 0.3
rain.Size = NumberSequence.new(0.12)
rain.Squash = NumberSequence.new(-3)
rain.Speed = NumberRange.new(45, 55)
rain.Lifetime = NumberRange.new(0.7, 0.75) -- just long enough to reach the field
rain.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.8, 0.4), NumberSequenceKeypoint.new(1, 1) })
rain.Rate = math.floor(220 * Q)
rain.Parent = rainBox
table.insert(updaters, function(t)
	rainBox.CFrame = CFrame.new(cloudCenter - Vector3.new(0, 10, 0)) * CFrame.Angles(0, t * 0.04, 0)
end)

-- Soft mist rolling off the cloud's base: big faint puffs that blur the
-- box edges so it reads as a cloud, not a rock.
local mist = Instance.new("ParticleEmitter")
mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
mist.Color = ColorSequence.new(Color3.fromRGB(150, 155, 175))
mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 10), NumberSequenceKeypoint.new(1, 22) })
mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(1, 1) })
mist.Lifetime = NumberRange.new(5, 8)
mist.Speed = NumberRange.new(0.5, 2)
mist.SpreadAngle = Vector2.new(180, 180)
mist.Rotation = NumberRange.new(0, 360)
mist.RotSpeed = NumberRange.new(-8, 8)
mist.Rate = math.max(2, math.floor(7 * Q))
mist.Parent = rainBox

-- A ring of small cloud wisps swirling round the storm, faster than the
-- cloud turns, bobbing up and down.
local wisps = {}
for k = 1, math.floor(18 * Q) do
	local size = 6 + math.random() * 6
	local w = block({
		Name = "StormWisp",
		Size = Vector3.new(size, size * 0.7, size),
		Color = Color3.fromRGB(150, 155, 175):Lerp(Color3.fromRGB(215, 220, 235), math.random()),
		Transparency = 0.15,
	})
	table.insert(wisps, { part = w, a = k / 18 * 2 * math.pi, r = 46 + math.random() * 14, y = -6 + math.random() * 12, phase = math.random() * 6 })
end
table.insert(updaters, function(t)
	for _, w in ipairs(wisps) do
		local a = w.a + t * 0.12
		w.part.CFrame = CFrame.new(cloudCenter + Vector3.new(math.cos(a) * w.r * 1.1, w.y + math.sin(t * 0.8 + w.phase) * 1.5, math.sin(a) * w.r * 0.8))
			* CFrame.Angles(0, -a, 0)
	end
end)

-- Lightning under the cloud: a short zigzag of neon boxes that flickers.
local function bolt()
	local a = math.random() * 2 * math.pi
	local from = cloudCenter + Vector3.new(math.cos(a) * 25, -10, math.sin(a) * 18)
	local dir = Vector3.new(math.random() - 0.5, -0.6, math.random() - 0.5).Unit
	local pts = { from }
	for _ = 1, 5 do
		local last = pts[#pts]
		table.insert(pts, last + dir * (4 + math.random() * 4) + Vector3.new(math.random() * 6 - 3, -math.random() * 2, math.random() * 6 - 3))
	end
	local parts = {}
	for i = 1, #pts - 1 do
		local p1, p2 = pts[i], pts[i + 1]
		table.insert(parts, block({
			Name = "Bolt",
			Size = Vector3.new(0.5, 0.5, (p2 - p1).Magnitude),
			CFrame = CFrame.lookAt((p1 + p2) / 2, p2),
			Color = Color3.fromRGB(215, 225, 255),
			Material = Enum.Material.Neon,
		}))
	end
	task.delay(0.08, function()
		for _, p in ipairs(parts) do
			p.Transparency = 0.6
		end
		task.wait(0.06)
		for _, p in ipairs(parts) do
			p.Transparency = 0
		end
		task.wait(0.08)
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	end)
end

local flashLight = Instance.new("PointLight")
flashLight.Color = Color3.fromRGB(210, 225, 255)
flashLight.Range = 60
flashLight.Brightness = 0
flashLight.Shadows = false
flashLight.Parent = rainBox

local function cloudFlash()
	local strength = 0.5 + math.random() * 0.5
	if math.random() < 0.6 then
		bolt()
	end
	workspace:SetAttribute("CloudFlash", os.clock()) -- SoundFx rumbles
	for i = 1, math.random(1, 2) do -- one or two quick flickers
		flashLight.Brightness = 6 * strength
		for puff, info in pairs(puffs) do
			puff.Color = info.color:Lerp(Color3.fromRGB(225, 235, 255), 0.55 * strength)
		end
		task.wait(0.06)
		local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(flashLight, info, { Brightness = 0 }):Play()
		for puff, p in pairs(puffs) do
			TweenService:Create(puff, info, { Color = p.color }):Play()
		end
		task.wait(i == 1 and 0.18 or 0)
	end
end

task.spawn(function()
	while true do
		task.wait(5 + math.random() * 5)
		cloudFlash()
	end
end)

---------------------------------------------------------------------------
-- Field: wind streaks drift across in one direction, swaying a little.
local WIND = Vector3.new(1, 0, 0.35).Unit
local SIDE = Vector3.new(-WIND.Z, 0, WIND.X)
local streakColor = rgb(Config.Colors.Field):Lerp(Color3.new(1, 1, 1), 0.65)
local streaks = {}
for i = 1, math.max(3, math.floor(8 * Q)) do
	local p = block({ Name = "Wind" .. i, Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.15, 0)
	a0.Parent = p
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.15, 0)
	a1.Parent = p
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(streakColor)
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	trail.Lifetime = 0.9
	trail.LightEmission = 0.4
	trail.FaceCamera = true
	trail.Parent = p
	local s = { part = p, trail = trail }
	function s.reset()
		s.trail.Enabled = false
		s.side = (math.random() * 2 - 1) * M.FieldRadius * 0.85
		s.along = -M.FieldRadius - math.random() * 40
		s.height = 1 + math.random() * 3
		s.speed = 18 + math.random() * 10
		s.phase = math.random() * 10
	end
	s.reset()
	s.along -= math.random() * 80 -- stagger the first wave
	table.insert(streaks, s)
end
table.insert(updaters, function(t, dt)
	for _, s in ipairs(streaks) do
		s.along += s.speed * dt
		if s.along > M.FieldRadius then
			s.reset()
		end
		local inside = s.along > -M.FieldRadius
		local pos = WIND * s.along + SIDE * (s.side + math.sin(t * 2 + s.phase) * 1.5)
		s.part.Position = Vector3.new(pos.X, fieldTop + s.height + math.sin(t * 3 + s.phase) * 0.4, pos.Z)
		if inside and not s.trail.Enabled then
			s.trail:Clear()
			s.trail.Enabled = true
		end
	end
end)

-- Puddles ripple when an egg lands near one.
fxEvent.OnClientEvent:Connect(function(kind, info)
	local puddles = map:FindFirstChild("Puddles")
	if kind ~= "land" or not puddles or type(info) ~= "table" or typeof(info.pos) ~= "Vector3" then
		return
	end
	if not Fx.near(info.pos, 140) then
		return
	end
	for _, puddle in ipairs(puddles:GetChildren()) do
		local d = Vector3.new(puddle.Position.X - info.pos.X, 0, puddle.Position.Z - info.pos.Z).Magnitude
		if d < puddle.Size.X * 0.5 + 6 then
			local c = Color3.fromRGB(190, 215, 255)
			Fx.ring(puddle.Position + Vector3.new(0, 0.1, 0), c, 0.5, puddle.Size.X * 0.9, 0.6, 0.3)
			task.delay(0.15, Fx.ring, puddle.Position + Vector3.new(0, 0.1, 0), c, 0.5, puddle.Size.X * 0.6, 0.5, 0.45)
		end
	end
end)

---------------------------------------------------------------------------
-- Islands: undersides bob (±0.3, 6s cycle, own phase); wisps drift below.
-- Only the non-collidable dirt blocks move, so the ground stays where the
-- server has it.
local bobbers = {} -- part -> { base, phase }
table.insert(updaters, function(t)
	for p, b in pairs(bobbers) do
		p.CFrame = b.base + Vector3.new(0, math.sin(t * math.pi * 2 / 6 + b.phase) * 0.3, 0)
	end
end)

local wisps = {}
local wispIslands = {} -- island model -> true once it has wisps
local function addWisps(island, ground)
	wispIslands[island] = true
	for k = 1, (Q > 0.5 and 3 or 1) do
		local size = 6 + math.random() * 6
		local w = block({
			Name = "Wisp",
			Size = Vector3.new(size, size * 0.4, size * 0.7),
			Color = Color3.fromRGB(245, 248, 255),
			Transparency = 0.45,
		})
		table.insert(wisps, {
			part = w,
			center = ground.Position - Vector3.new(0, 14 + k * 3, 0),
			radius = 10 + math.random() * 10,
			speed = (0.08 + math.random() * 0.06) * (k % 2 == 0 and -1 or 1),
			phase = math.random() * math.pi * 2,
		})
	end
end
table.insert(updaters, function(t)
	for _, w in ipairs(wisps) do
		local a = t * w.speed + w.phase
		w.part.CFrame = CFrame.new(w.center + Vector3.new(math.cos(a) * w.radius, math.sin(t * 0.5 + w.phase), math.sin(a) * w.radius))
			* CFrame.Angles(0, -a, 0)
		w.part.Transparency = 0.45 + 0.3 * (0.5 + 0.5 * math.sin(t * 0.4 + w.phase))
	end
end)

---------------------------------------------------------------------------
-- Bridges: sparkle dust along them, and a springy dip under your feet.
local bridges = {} -- part -> { base, offset, vel }
local function addBridge(p)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = SPARKLE
	dust.Color = ColorSequence.new(Color3.fromRGB(255, 245, 210))
	dust.LightEmission = 0.8
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 0) })
	dust.Transparency = NumberSequence.new(0.2)
	dust.Lifetime = NumberRange.new(1.5, 2.5)
	dust.Speed = NumberRange.new(0.5, 1.5)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Acceleration = Vector3.new(0, 0.8, 0)
	dust.Rate = 4 * Q
	dust.Shape = Enum.ParticleEmitterShape.Box
	dust.Parent = p
	bridges[p] = { base = p.CFrame, offset = 0, vel = 0 }
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
local standingOn = nil
table.insert(updaters, function(_, dt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local now = nil
	if root then
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -5, 0), rayParams)
		now = hit and hit.Instance or nil
	end
	if now ~= standingOn and now and bridges[now] then
		bridges[now].vel -= 4 -- landing kick
	end
	standingOn = now
	dt = math.min(dt, 1 / 20)
	for p, b in pairs(bridges) do
		local target = (p == standingOn) and -0.2 or 0
		b.vel += ((target - b.offset) * 120 - b.vel * 9) * dt -- spring
		b.offset += b.vel * dt
		if math.abs(b.offset) > 0.001 or math.abs(b.vel) > 0.001 then
			p.CFrame = b.base + Vector3.new(0, b.offset, 0)
		end
	end
end)

---------------------------------------------------------------------------
-- Cloud sea far below: big blocky clouds scroll slowly and wrap around.
local SEA_Y = M.BaseY - 78 -- far enough down that falling feels like falling
local SEA_R = 420
local seaDrift = Vector3.new(3, 0, 1)
local sea = {}
for i = 1, math.floor(60 * Q) do
	local size = 30 + math.random() * 50
	local c = block({
		Name = "SeaCloud",
		Size = Vector3.new(size, size * 0.3, size * (0.6 + math.random() * 0.4)),
		Color = Color3.fromRGB(240, 244, 252):Lerp(Color3.fromRGB(200, 212, 235), math.random()),
		Transparency = 0.05,
	})
	table.insert(sea, {
		part = c,
		pos = Vector3.new((math.random() * 2 - 1) * SEA_R, SEA_Y - math.random() * 18, (math.random() * 2 - 1) * SEA_R),
		bob = math.random() * math.pi * 2,
	})
end
table.insert(updaters, function(t, dt)
	for _, s in ipairs(sea) do
		local p = s.pos + seaDrift * dt
		if p.X > SEA_R then
			p -= Vector3.new(SEA_R * 2, 0, 0)
		end
		if p.Z > SEA_R then
			p -= Vector3.new(0, 0, SEA_R * 2)
		end
		s.pos = p
		s.part.Position = p + Vector3.new(0, math.sin(t * 0.3 + s.bob) * 1.5, 0)
	end
end)

---------------------------------------------------------------------------
-- Floating rock chunks bob gently, each on its own beat.
local floaters = {} -- model -> { base, phase, amp }
table.insert(updaters, function(t)
	for m, f in pairs(floaters) do
		m:PivotTo(f.base + Vector3.new(0, math.sin(t * 0.5 + f.phase) * f.amp, 0))
	end
end)

-- Birds: small flocks of blocky birds circling the map, wings flapping.
local birds = {}
local BIRD = Color3.fromRGB(250, 250, 255)
for flock = 1, (Q > 0.5 and 3 or 1) do
	local centre = Vector3.new(math.random(-120, 120), M.BaseY + 40 + flock * 12, math.random(-120, 120))
	local radius = 120 + flock * 50
	local speed = (0.05 + flock * 0.012) * (flock % 2 == 0 and -1 or 1)
	for k = 1, 4 do
		local body = block({ Name = "Bird", Size = Vector3.new(0.7, 0.5, 1.4), Color = BIRD })
		local wingL = block({ Name = "Wing", Size = Vector3.new(1.6, 0.15, 0.8), Color = BIRD })
		local wingR = block({ Name = "Wing", Size = Vector3.new(1.6, 0.15, 0.8), Color = BIRD })
		table.insert(birds, {
			body = body, wingL = wingL, wingR = wingR,
			centre = centre, radius = radius + k * 4, speed = speed,
			phase = k * 0.06, flap = math.random() * 6, lift = k * 1.5,
		})
	end
end
table.insert(updaters, function(t)
	for _, b in ipairs(birds) do
		local a = t * b.speed + b.phase
		local pos = b.centre + Vector3.new(math.cos(a) * b.radius, b.lift + math.sin(t * 0.7 + b.flap) * 2, math.sin(a) * b.radius)
		local ahead = b.centre + Vector3.new(math.cos(a + 0.01 * math.sign(b.speed)) * b.radius, pos.Y - b.centre.Y, math.sin(a + 0.01 * math.sign(b.speed)) * b.radius)
		local cf = CFrame.lookAt(pos, ahead)
		local flap = math.sin(t * 9 + b.flap) * 0.6
		b.body.CFrame = cf
		b.wingL.CFrame = cf * CFrame.Angles(0, 0, flap) * CFrame.new(-0.9, 0, 0)
		b.wingR.CFrame = cf * CFrame.Angles(0, 0, -flap) * CFrame.new(0.9, 0, 0)
	end
end)

---------------------------------------------------------------------------
-- Pick up map parts as they stream in; forget the ones that streamed out.
local function scan()
	local function forget(list)
		for p in pairs(list) do
			if not p.Parent then
				list[p] = nil
			end
		end
	end
	forget(puffs)
	forget(bobbers)
	forget(bridges)
	forget(floaters)
	local floatFolder = map:FindFirstChild("Floaters")
	for _, m in ipairs(floatFolder and floatFolder:GetChildren() or {}) do
		if m:IsA("Model") and not floaters[m] then
			floaters[m] = { base = m:GetPivot(), phase = math.random() * 6, amp = 0.6 + math.random() }
		end
	end

	local storm = map:FindFirstChild("StormCloud")
	if storm then
		local frame = cloudFrame(os.clock() - start)
		for _, p in ipairs(storm:GetChildren()) do
			if p:IsA("BasePart") and not puffs[p] then
				puffs[p] = { offset = frame:ToObjectSpace(p.CFrame), color = p.Color }
			end
		end
	end
	for _, p in ipairs(map:GetChildren()) do
		if p:IsA("BasePart") then
			if p.Name:find("Under") and not bobbers[p] then
				bobbers[p] = { base = p.CFrame, phase = 0 }
			elseif p.Name:match("^Bridge%d+$") and not bridges[p] then
				addBridge(p)
			end
		end
	end
	local list = {}
	for p in pairs(bridges) do
		table.insert(list, p)
	end
	rayParams.FilterDescendantsInstances = list

	local islands = map:FindFirstChild("Islands")
	for _, island in ipairs(islands and islands:GetChildren() or {}) do
		local phase = (island:GetAttribute("Index") or 1) * 1.7
		for _, p in ipairs(island:GetChildren()) do
			if p:IsA("BasePart") and p.Name:find("Under") and not bobbers[p] then
				bobbers[p] = { base = p.CFrame, phase = phase }
			end
		end
		local ground = island:FindFirstChild("Ground")
		if ground and not wispIslands[island] then
			addWisps(island, ground)
		end
	end
end

task.spawn(function()
	while true do
		scan()
		task.wait(2)
	end
end)


RunService.RenderStepped:Connect(function(dt)
	local t = os.clock() - start
	for _, update in ipairs(updaters) do
		update(t, dt)
	end
end)
