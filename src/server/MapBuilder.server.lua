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

-- A flat disc: a cylinder turned so its round face points up.
local function disc(name, center, radius, height, color, parent)
	return part({
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, radius * 2, radius * 2),
		CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Parent = parent,
	})
end

-- A puffy cloud: a few overlapping balls.
local function cloud(name, center, scale, color, parent)
	local model = Instance.new("Model")
	model.Name = name
	local offsets = { { 0, 0, 0, 1 }, { 1.1, -0.2, 0, 0.8 }, { -1.1, -0.2, 0, 0.8 }, { 0.4, 0.5, 0.6, 0.7 } }
	for idx, o in ipairs(offsets) do
		part({
			Name = "Puff" .. idx,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(1, 1, 1) * (scale * o[4]),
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
disc("StormField", fieldCenter, M.FieldRadius, M.FieldHeight, rgb(Config.Colors.Field), map)
cloud("StormCloud", fieldCenter + Vector3.new(0, M.StormCloudHeight, 0), 22, rgb(Config.Colors.StormCloud), map)

local islands = Instance.new("Folder")
islands.Name = "Islands"
islands.Parent = map

for i = 1, M.IslandCount do
	local island = Instance.new("Model")
	island.Name = "Island" .. i
	island:SetAttribute("Index", i)
	island:SetAttribute("OwnerId", 0)

	local base = disc("Ground", v3(Layout.islandCenter(i)), M.IslandRadius, M.IslandHeight, rgb(Config.Colors.Island), island)
	island.PrimaryPart = base

	-- Nest: a wooden ring (rim) with a darker inside, like the reference sheet.
	local nest = disc("Nest", v3(Layout.nestPoint(i)), 6, 2, rgb(Config.Colors.Nest), island)
	nest.Material = Enum.Material.Wood
	local inside = disc("NestInside", v3(Layout.nestPoint(i)) + Vector3.new(0, 0.95, 0), 4.9, 0.2, rgb(Config.Colors.NestInside), island)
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

map.Parent = workspace
