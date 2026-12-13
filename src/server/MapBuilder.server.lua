-- Builds the whole low-fi map from parts when the server starts.
-- Change sizes and colours in Shared/Config, not here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Layout = require(Shared.Layout)

local M = Config.Map

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function v3(p)
	return Vector3.new(p.x, p.y, p.z)
end

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		p[k] = v
	end
	return p
end

-- Blocky low-fi style: platforms are square slabs. `facing` turns the slab
-- (e.g. towards the map centre). Returns the top slab (the walkable part).
local DIRT = Color3.fromRGB(150, 110, 80)
local function slab(name, center, radius, height, color, parent, facing, chunky)
	local cf = CFrame.new(center) * CFrame.Angles(0, facing or 0, 0)
	local top = part({
		Name = name,
		Size = Vector3.new(radius * 2, height, radius * 2),
		CFrame = cf,
		Color = color,
		Parent = parent,
	})
	if chunky then
		-- Floating-island look: smaller dirt blocks stepping down underneath.
		for k, f in ipairs({ 0.8, 0.55, 0.3 }) do
			part({
				Name = name .. "Under" .. k,
				Size = Vector3.new(radius * 2 * f, height * 1.2, radius * 2 * f),
				CFrame = cf * CFrame.new(0, -height * (0.5 + 1.2 * k) + height * 0.6, 0),
				Color = k == 1 and color:Lerp(DIRT, 0.6) or DIRT,
				CanCollide = false,
				CastShadow = false,
				Parent = parent,
			})
		end
	end
	return top
end

-- A blocky cloud: a few overlapping cubes.
local function cloud(name, center, scale, color, parent)
	local model = Instance.new("Model")
	model.Name = name
	local offsets = { { 0, 0, 0, 1 }, { 1.1, -0.2, 0, 0.8 }, { -1.1, -0.2, 0, 0.8 }, { 0.4, 0.5, 0.6, 0.7 } }
	for idx, o in ipairs(offsets) do
		part({
			Name = "Puff" .. idx,
			Size = Vector3.new(1, 0.75, 1) * (scale * o[4]),
			Position = center + Vector3.new(o[1], o[2], o[3]) * scale,
			Color = color,
			CanCollide = false,
			CastShadow = false,
			Parent = model,
		})
	end
	model.Parent = parent
	return model
end

local old = workspace:FindFirstChild("Map")
if old then
	old:Destroy()
end

local map = Instance.new("Folder")
map.Name = "Map"

-- Storm Field in the middle, with the storm cloud above it.
local fieldCenter = Vector3.new(0, M.BaseY, 0)
slab("StormField", fieldCenter, M.FieldRadius, M.FieldHeight, rgb(Config.Colors.Field), map, 0, true)
local stormCloud = cloud("StormCloud", fieldCenter + Vector3.new(0, M.StormCloudHeight, 0), 22, rgb(Config.Colors.StormCloud), map)
-- Dark flat underside so the cloud reads as heavy from the field below.
part({
	Name = "Underside",
	Size = Vector3.new(44, 3, 26),
	Position = fieldCenter + Vector3.new(0, M.StormCloudHeight - 8.5, 0),
	Color = rgb(Config.Colors.StormCloud):Lerp(Color3.new(0, 0, 0), 0.45),
	CanCollide = false,
	CastShadow = false,
	Parent = stormCloud,
})

-- A few square puddles on the field; they ripple when eggs land (client).
local puddles = Instance.new("Folder")
puddles.Name = "Puddles"
puddles.Parent = map
local fieldTop = M.BaseY + M.FieldHeight / 2
for k, p in ipairs({ { -30, 18, 9 }, { 26, -34, 7 }, { 38, 22, 6 }, { -14, -40, 8 }, { 8, 40, 5 } }) do
	part({
		Name = "Puddle" .. k,
		Size = Vector3.new(p[3], 0.1, p[3] * 0.8),
		CFrame = CFrame.new(p[1], fieldTop + 0.05, p[2]) * CFrame.Angles(0, math.rad(k * 17), 0),
		Color = Color3.fromRGB(110, 150, 210),
		Material = Enum.Material.Glass,
		Transparency = 0.35,
		Reflectance = 0.15,
		CanCollide = false,
		CastShadow = false,
		Parent = puddles,
	})
end

local islands = Instance.new("Folder")
islands.Name = "Islands"
islands.Parent = map

for i = 1, M.IslandCount do
	local island = Instance.new("Model")
	island.Name = "Island" .. i
	island:SetAttribute("Index", i)
	island:SetAttribute("OwnerId", 0)

	local c = Layout.islandCenter(i)
	local facing = math.atan2(-c.x, -c.z) -- square islands turn to face the field
	local base = slab("Ground", v3(c), M.IslandRadius, M.IslandHeight, rgb(Config.Colors.Island), island, facing, true)
	island.PrimaryPart = base

	-- Nest: a wooden box with a darker inside, like the reference sheet.
	local nest = slab("Nest", v3(Layout.nestPoint(i)), 5.5, 2, rgb(Config.Colors.Nest), island, facing)
	nest.Material = Enum.Material.Wood
	local inside = slab("NestInside", v3(Layout.nestPoint(i)) + Vector3.new(0, 0.95, 0), 4.5, 0.2, rgb(Config.Colors.NestInside), island, facing)
	inside.Material = Enum.Material.Wood
	inside.CanCollide = false

	local slots = Instance.new("Folder")
	slots.Name = "CloudSlots"
	slots.Parent = island
	for k = 1, Config.CloudSlotsPerIsland do
		local slot = cloud("Slot" .. k, v3(Layout.cloudSlotPoint(i, k)), 4, rgb(Config.Colors.CloudSlot), slots)
		for _, puff in ipairs(slot:GetChildren()) do
			puff.Transparency = 0.6 -- empty slot until a cloud is bought
		end
	end

	-- Each island has its own SpawnLocation. Neutral = false so random
	-- spawns skip it; the server points the owner at it with RespawnLocation.
	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Name = "SpawnPoint"
	spawnPoint.Anchored = true
	spawnPoint.Neutral = false
	spawnPoint.AllowTeamChangeOnTouch = false
	spawnPoint.CanCollide = false
	spawnPoint.Transparency = 1
	spawnPoint.Size = Vector3.new(6, 1, 6)
	local sp = Layout.spawnPoint(i)
	spawnPoint.Position = Vector3.new(sp.x, M.BaseY + M.IslandHeight / 2 + 0.5, sp.z)
	spawnPoint.Parent = island

	-- Owner name sign above the nest.
	local sign = Instance.new("BillboardGui")
	sign.Name = "OwnerSign"
	sign.Size = UDim2.new(0, 220, 0, 40)
	sign.StudsOffset = Vector3.new(0, 8, 0)
	sign.AlwaysOnTop = false
	sign.Adornee = nest
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.2
	label.Text = "Free island"
	label.Parent = sign
	sign.Parent = island

	-- Bridge from the field to this island.
	local b = Layout.bridge(i)
	part({
		Name = "Bridge" .. i,
		Size = Vector3.new(M.BridgeWidth, M.BridgeThickness, b.length),
		CFrame = CFrame.lookAt(v3(b.mid), v3(b.to)),
		Color = rgb(Config.Colors.Bridge),
		Parent = map,
	})

	island.Parent = islands
end

-- One SpawnLocation in the field; the server moves each player to their island.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "FieldSpawn"
spawn.Anchored = true
spawn.Neutral = true
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Size = Vector3.new(6, 1, 6)
spawn.Position = fieldCenter + Vector3.new(0, M.FieldHeight / 2 + 0.5, 0)
spawn.Parent = map

-- Soft daytime sky so rare glowing eggs stand out later.
Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.OutdoorAmbient = Color3.fromRGB(150, 160, 180)

-- Glow and haze: neon parts bloom, the distance fades softly into sky blue.
local function effect(className, props)
	local e = Lighting:FindFirstChild(className) or Instance.new(className)
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Parent = Lighting
	return e
end
effect("BloomEffect", { Intensity = 0.6, Size = 24, Threshold = 1.5 })
effect("SunRaysEffect", { Intensity = 0.04, Spread = 0.6 })
effect("Atmosphere", {
	Density = 0.28,
	Offset = 0.15,
	Color = Color3.fromRGB(199, 225, 255),
	Decay = Color3.fromRGB(120, 150, 200),
	Glare = 0.2,
	Haze = 1.2,
})

-- The template's baseplate and spawn would catch players who fall off; the
-- map floats over a sea of clouds instead (client), and falling kills.
for _, name in ipairs({ "Baseplate", "SpawnLocation" }) do
	local leftover = workspace:FindFirstChild(name)
	if leftover then
		leftover:Destroy()
	end
end

map.Parent = workspace
