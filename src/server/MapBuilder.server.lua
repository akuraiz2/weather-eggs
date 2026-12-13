-- Builds the whole low-fi map from parts when the server starts.
-- Change sizes and colours in Shared/Config, not here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Layout = require(Shared.Layout)
local Decor = require(script.Parent:WaitForChild("MapDecor"))
local rng = Random.new(20261213) -- fixed seed: the same map every time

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
local DIRT = Color3.fromRGB(Config.Colors.Dirt[1], Config.Colors.Dirt[2], Config.Colors.Dirt[3])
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
		-- A darker grass lip just under the top edge gives the slab depth.
		part({
			Name = name .. "Lip",
			Size = Vector3.new(radius * 2 + 0.8, 1.2, radius * 2 + 0.8),
			CFrame = cf * CFrame.new(0, height / 2 - 1.1, 0),
			Color = color:Lerp(Color3.new(0, 0, 0), 0.18),
			CanCollide = false,
			Parent = parent,
		})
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
-- The storm cloud: a big heap of boxes in four layers, dark and flat at the
-- bottom (heavy with rain), grey in the middle and bright, billowing boxes
-- on top where the sun hits. The client turns it, flashes it, and adds mist,
-- swirling wisps and lightning (Ambience).
local stormCloud = Instance.new("Model")
stormCloud.Name = "StormCloud"
do
	local cloudRng = Random.new(4242)
	local centre = fieldCenter + Vector3.new(0, M.StormCloudHeight, 0)
	local base = rgb(Config.Colors.StormCloud)
	local layers = {
		{ y = -7, count = 12, spread = 38, size = { 16, 24 }, h = { 5, 7 }, color = base:Lerp(Color3.new(0, 0, 0), 0.35) },
		{ y = -1, count = 14, spread = 32, size = { 16, 26 }, h = { 10, 14 }, color = base:Lerp(Color3.fromRGB(200, 205, 225), 0.2) },
		{ y = 8, count = 10, spread = 22, size = { 14, 22 }, h = { 10, 14 }, color = base:Lerp(Color3.fromRGB(200, 205, 225), 0.45) },
		{ y = 16, count = 5, spread = 10, size = { 12, 18 }, h = { 9, 12 }, color = Color3.fromRGB(205, 210, 230) },
	}
	local n = 0
	for _, layer in ipairs(layers) do
		for k = 1, layer.count do
			n += 1
			local a = (k / layer.count) * 2 * math.pi + cloudRng:NextNumber(-0.3, 0.3)
			local r = layer.spread * math.sqrt(cloudRng:NextNumber(0.15, 1))
			local size = cloudRng:NextNumber(layer.size[1], layer.size[2])
			local tint = cloudRng:NextNumber(-0.06, 0.06)
			part({
				Name = "Puff" .. n,
				Size = Vector3.new(size, cloudRng:NextNumber(layer.h[1], layer.h[2]), size * cloudRng:NextNumber(0.8, 1.2)),
				CFrame = CFrame.new(centre + Vector3.new(math.cos(a) * r * 1.15, layer.y + cloudRng:NextNumber(-1.5, 1.5), math.sin(a) * r * 0.85))
					* CFrame.Angles(0, cloudRng:NextNumber(0, math.pi / 2), 0),
				Color = tint > 0 and layer.color:Lerp(Color3.new(1, 1, 1), tint) or layer.color:Lerp(Color3.new(0, 0, 0), -tint),
				CanCollide = false,
				CastShadow = false,
				Parent = stormCloud,
			})
		end
	end
	-- Dark flat underside so the cloud reads as heavy from the field below.
	part({
		Name = "Underside",
		Size = Vector3.new(76, 3, 52),
		Position = centre + Vector3.new(0, -9.5, 0),
		Color = base:Lerp(Color3.new(0, 0, 0), 0.5),
		CanCollide = false,
		CastShadow = false,
		Parent = stormCloud,
	})
end
stormCloud.Parent = map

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

-- Field dressing: a low stone wall round the edge (gaps where bridges come
-- in), grass tufts, and rocks just outside the area where eggs land.
local fieldDecor = Instance.new("Folder")
fieldDecor.Name = "FieldDecor"
fieldDecor.Parent = map
local R = M.FieldRadius
local stone = rgb(Config.Colors.FieldEdge)
-- True if a field-edge point sits where a Gale Isle bridge leaves the field
-- (the wall and rocks leave a gap there).
local function onIsleBridge(pos)
	for k = 1, Config.Zones.Isles.Count do
		local a = Layout.zoneAngle(k)
		local along = pos.X * math.cos(a) + pos.Z * math.sin(a)
		local across = math.abs(-pos.X * math.sin(a) + pos.Z * math.cos(a))
		if along > 0 and across < M.BridgeWidth / 2 + 2 then
			return true
		end
	end
	return false
end
for side = 0, 3 do
	local turn = CFrame.Angles(0, side * math.pi / 2, 0)
	for _, span in ipairs({ { -R + 7, -6 }, { 6, R - 7 } }) do
		local u = span[1]
		while u < span[2] - 0.5 do
			local len = math.min(span[2] - u, rng:NextNumber(3, 5))
			local cf = turn * CFrame.new(u + len / 2, fieldTop + 0.6, R - 0.8)
			local h, tint = rng:NextNumber(1.1, 1.5), rng:NextNumber(0, 0.12)
			if not onIsleBridge(cf.Position) then
				part({
					Name = "Wall",
					Size = Vector3.new(len - 0.15, h, 1.6),
					CFrame = cf,
					Color = stone:Lerp(Color3.new(1, 1, 1), tint),
					Parent = fieldDecor,
				})
			end
			u += len
		end
	end
	for _ = 1, 2 do
		local cf = turn * CFrame.new(rng:NextNumber(16, 44) * (rng:NextNumber() < 0.5 and -1 or 1), fieldTop, R - 4)
		local size = rng:NextNumber(0.7, 1.1)
		if not onIsleBridge(cf.Position) then
			Decor.rock(fieldDecor, cf, size, rng)
		end
	end
end
local tuftColor = rgb(Config.Colors.Field):Lerp(Color3.new(0, 0, 0), 0.15)
for _ = 1, 40 do
	Decor.tuft(fieldDecor, CFrame.new(rng:NextNumber(-R + 3, R - 3), fieldTop, rng:NextNumber(-R + 3, R - 3)), tuftColor)
end

local bridgeDecor = Instance.new("Folder")
bridgeDecor.Name = "BridgeDecor"
bridgeDecor.Parent = map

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
	sign.StudsOffset = Vector3.new(0, 15, 0) -- above the pets' nameplates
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

	-- Island dressing (in a Decor folder so game code never trips on it).
	-- Local frame: +Z points at the field (the bridge side), -Z at the nest.
	local decor = Instance.new("Folder")
	decor.Name = "Decor"
	decor.Parent = island
	local top = CFrame.new(c.x, M.BaseY + M.IslandHeight / 2, c.z) * CFrame.Angles(0, facing, 0)
	local edge = M.IslandRadius - 1.5
	Decor.tree(decor, top * CFrame.new(-20, 0, -20), rng:NextNumber(1, 1.15), "round", rng)
	Decor.tree(decor, top * CFrame.new(20, 0, -20), rng:NextNumber(0.95, 1.1), "pine", rng)
	Decor.tree(decor, top * CFrame.new(-21, 0, 16), rng:NextNumber(0.9, 1.05), "pine", rng)
	Decor.tree(decor, top * CFrame.new(21, 0, 17), rng:NextNumber(0.95, 1.1), "round", rng)
	local function at(x, z)
		return (top * CFrame.new(x, 0, z)).Position
	end
	Decor.fence(decor, at(-edge, -edge), at(edge, -edge))
	Decor.fence(decor, at(-edge, -edge), at(-edge, edge))
	Decor.fence(decor, at(edge, -edge), at(edge, edge))
	Decor.fence(decor, at(-edge, edge), at(-7, edge))
	Decor.fence(decor, at(edge, edge), at(7, edge))
	Decor.lamp(decor, top * CFrame.new(-5.6, 0, edge - 1.5))
	Decor.lamp(decor, top * CFrame.new(5.6, 0, edge - 1.5))
	-- Pet pedestals: two rows of four either side of the middle path, best
	-- pets at the back by the nest. IslandVisuals puts the pets on them.
	local pedestals = Instance.new("Folder")
	pedestals.Name = "Pedestals"
	pedestals.Parent = island
	-- Spots 1-8 are the inner rows; 9-16 (unlocked by Island upgrades) the outer ones.
	for k = 1, Config.MaxPets do
		local side = (k % 2 == 1) and -1 or 1
		local outer = k > 8
		local row = math.floor(((outer and k - 8 or k) - 1) / 2)
		local at = top * CFrame.new(side * (outer and 19 or 13), 0, -8 + row * 6)
		local pedestal = part({
			Name = "Pedestal" .. k,
			Size = Vector3.new(4, 1.2, 4),
			CFrame = at * CFrame.new(0, 0.6, 0),
			Color = Color3.fromRGB(196, 190, 205),
			Parent = pedestals,
		})
		part({
			Name = "Trim",
			Size = Vector3.new(4.3, 0.3, 4.3),
			CFrame = at * CFrame.new(0, 0.15, 0),
			Color = Color3.fromRGB(150, 150, 165),
			CanCollide = false,
			Parent = pedestal,
		})
		part({
			Name = "Cap",
			Size = Vector3.new(3.4, 0.2, 3.4),
			CFrame = at * CFrame.new(0, 1.3, 0),
			Color = Color3.fromRGB(226, 222, 232),
			CanCollide = false,
			Parent = pedestal,
		})
	end
	Decor.rock(decor, top * CFrame.new(-23, 0, -2), rng:NextNumber(0.8, 1.1), rng)
	Decor.rock(decor, top * CFrame.new(23.5, 0, -6), rng:NextNumber(0.6, 0.9), rng)
	local placed = 0
	while placed < 22 do
		local x, z = rng:NextNumber(-25, 25), rng:NextNumber(-25, 25)
		local band = math.max(math.abs(x), math.abs(z))
		if band > 20.5 and not (z > 0 and math.abs(x) < 9) then
			Decor.flower(decor, top * CFrame.new(x, 0, z), rng)
			placed += 1
		end
	end
	local grassDark = rgb(Config.Colors.IslandGrassDark)
	for _ = 1, 26 do
		local x, z = rng:NextNumber(-25, 25), rng:NextNumber(-25, 25)
		if math.abs(x) + math.abs(z) > 6 then
			Decor.tuft(decor, top * CFrame.new(x, 0, z), grassDark)
		end
	end

	-- Wooden rope bridge from the field to this island. The deck starts
	-- exactly at the field edge and ends at the island edge (no overlap).
	local b = Layout.bridge(i)
	local deck = part({
		Name = "Bridge" .. i,
		Size = Vector3.new(M.BridgeWidth, M.BridgeThickness, b.length),
		CFrame = CFrame.lookAt(v3(b.mid), v3(b.to)),
		Color = rgb(Config.Colors.Bridge),
		Material = Enum.Material.WoodPlanks,
		Parent = map,
	})
	Decor.bridgeRails(bridgeDecor, deck, M.BridgeWidth, b.length)
	-- An arch where the bridge meets the field, a little way in from the edge.
	local dir = (v3(b.to) - v3(b.from)).Unit
	local archAt = v3(b.from) - dir * 6 + Vector3.new(0, M.BridgeThickness / 2, 0)
	Decor.arch(fieldDecor, CFrame.lookAt(archAt, archAt + dir), M.BridgeWidth, "STORM FIELD", "ISLAND " .. i)

	island.Parent = islands
end

-- Rare-egg areas (Config.Zones). Gale Isles: windy teal islands at the end
-- of long bridges between the player islands. Storm's Edge: dark rocks with
-- glowing crystals past each isle, on a narrow plank path with no rails
-- (the client blows gusts across it). The local frame of each area has +X
-- pointing away from the map centre.
local zones = Instance.new("Folder")
zones.Name = "Zones"
zones.Parent = map
local Z = Config.Zones
local isleGrass = Color3.fromRGB(116, 186, 160)
local edgeStone = Color3.fromRGB(74, 66, 104)
local crystalColors = { Color3.fromRGB(255, 196, 40), Color3.fromRGB(255, 70, 120), Color3.fromRGB(178, 92, 255), Color3.fromRGB(120, 220, 255) }
for k = 1, Z.Isles.Count do
	local a = Layout.zoneAngle(k)
	local facing = -a
	local out = Vector3.new(math.cos(a), 0, math.sin(a))

	-- Gale Isle.
	local ic = Layout.isleCenter(k)
	local isle = slab("Isle" .. k, v3(ic), Z.Isles.Size, M.IslandHeight, isleGrass, zones, facing, true)
	isle:SetAttribute("AreaTitle", "GALE ISLE")
	isle:SetAttribute("AreaSub", "Rare and Epic eggs fall here. Carry them home!")
	local top = CFrame.new(ic.x, M.BaseY + M.IslandHeight / 2, ic.z) * CFrame.Angles(0, facing, 0)
	for _, spot in ipairs({ { -15, -15 }, { -15, 15 }, { 15, -16 }, { 15, 16 } }) do
		Decor.tree(zones, top * CFrame.new(spot[1], 0, spot[2]), rng:NextNumber(0.9, 1.1), "pine", rng)
	end
	for _ = 1, 3 do
		Decor.rock(zones, top * CFrame.new(rng:NextNumber(-17, 17), 0, (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(10, 18)), rng:NextNumber(0.7, 1.2), rng)
	end
	for _ = 1, 14 do
		Decor.tuft(zones, top * CFrame.new(rng:NextNumber(-19, 19), 0, rng:NextNumber(-19, 19)), isleGrass:Lerp(Color3.new(0, 0, 0), 0.2))
	end
	Decor.lamp(zones, top * CFrame.new(-Z.Isles.Size + 2, 0, M.BridgeWidth / 2 + 2), 6)
	Decor.lamp(zones, top * CFrame.new(-Z.Isles.Size + 2, 0, -M.BridgeWidth / 2 - 2), 6)

	-- Long bridge from the field, with an arch at the field end.
	local b = Layout.isleBridge(k)
	local deck = part({
		Name = "IsleBridge" .. k,
		Size = Vector3.new(M.BridgeWidth, M.BridgeThickness, b.length),
		CFrame = CFrame.lookAt(v3(b.mid), v3(b.to)),
		Color = rgb(Config.Colors.Bridge),
		Material = Enum.Material.WoodPlanks,
		Parent = map,
	})
	Decor.bridgeRails(bridgeDecor, deck, M.BridgeWidth, b.length)
	local archAt = v3(b.from) - out * 6 + Vector3.new(0, M.BridgeThickness / 2, 0)
	Decor.arch(fieldDecor, CFrame.lookAt(archAt, archAt + out), M.BridgeWidth, "STORM FIELD", "GALE ISLE  ·  RARE EGGS")
	local archCf = CFrame.lookAt(archAt, archAt + out)
	Decor.gate(zones, archCf * CFrame.new(0, 0, -2), M.BridgeWidth, Config.Unlocks[1])
	for _, side in ipairs({ -1, 1 }) do
		Decor.banner(fieldDecor, archCf * CFrame.new(side * (M.BridgeWidth / 2 + 4.5), 0, 1.5), Color3.fromRGB(154, 128, 232))
	end
	-- Arrival sign: back to the field, on to Storm's Edge.
	Decor.sign(zones, top * CFrame.new(-Z.Isles.Size + 6, 0, M.BridgeWidth / 2 + 5), {
		{ "STORM'S EDGE", 0 },
		{ "STORM FIELD", math.pi },
	})
	for _, spot in ipairs({ { 8, -17 }, { -6, 17 } }) do
		Decor.crystals(zones, top * CFrame.new(spot[1], 0, spot[2]), rng:NextNumber(0.9, 1.2), rng)
	end

	-- Narrow plank path out to Storm's Edge: no rails, an arch with a warning.
	local p = Layout.edgePath(k)
	local path = part({
		Name = "EdgePath" .. k,
		Size = Vector3.new(Z.Edge.PathWidth, M.BridgeThickness, p.length),
		CFrame = CFrame.lookAt(v3(p.mid), v3(p.to)),
		Color = rgb(Config.Colors.Bridge):Lerp(Color3.new(0, 0, 0), 0.25),
		Material = Enum.Material.WoodPlanks,
		Parent = map,
	})
	path:SetAttribute("Gusty", true)
	local pathArch = v3(p.from) - out * 2.5 + Vector3.new(0, M.BridgeThickness / 2, 0)
	Decor.arch(zones, CFrame.lookAt(pathArch, pathArch + out), Z.Edge.PathWidth + 2, "GALE ISLE", "STORM'S EDGE  ·  WINDY!")
	Decor.gate(zones, CFrame.lookAt(pathArch, pathArch + out) * CFrame.new(0, 0, -1.5), Z.Edge.PathWidth + 2, Config.Unlocks[2])

	-- Storm's Edge rock with glowing crystals.
	local ec = Layout.edgeCenter(k)
	local rock = slab("Edge" .. k, v3(ec), Z.Edge.Size, M.IslandHeight, edgeStone, zones, facing, true)
	rock.Material = Enum.Material.Slate
	rock:SetAttribute("AreaTitle", "STORM'S EDGE")
	rock:SetAttribute("AreaSub", "Legendary eggs and rarer. Mind the wind!")
	local rtop = CFrame.new(ec.x, M.BaseY + M.IslandHeight / 2, ec.z) * CFrame.Angles(0, facing, 0)
	for n, spot in ipairs({ { 6, 6 }, { 6, -6 }, { -6, 6.5 }, { 2, -6.5 } }) do
		local color = crystalColors[n]
		local h = rng:NextNumber(3, 5.5)
		local crystal = part({
			Name = "Crystal",
			Size = Vector3.new(1.2, h, 1.2),
			CFrame = rtop * CFrame.new(spot[1], h / 2, spot[2]) * CFrame.Angles(math.rad(rng:NextNumber(-12, 12)), rng:NextNumber(0, 3), math.rad(rng:NextNumber(-12, 12))),
			Color = color,
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = zones,
		})
		local glow = Instance.new("PointLight")
		glow.Color = color
		glow.Range = 10
		glow.Brightness = 1.2
		glow.Parent = crystal
	end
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

-- Scenery: far-away islands (some with waterfalls) all around, and small
-- floating rock chunks between the islands (the client bobs them).
local scenery = Instance.new("Folder")
scenery.Name = "Scenery"
scenery.Parent = map
for k = 0, 9 do
	local a = (k + 0.5) / 10 * 2 * math.pi + rng:NextNumber(-0.12, 0.12)
	local r = rng:NextNumber(430, 560) -- past Storm's Edge
	Decor.farIsland(scenery, Vector3.new(math.cos(a) * r, M.BaseY + rng:NextNumber(-30, 55), math.sin(a) * r), rng:NextNumber(34, 72), rng)
end
local floaters = Instance.new("Folder")
floaters.Name = "Floaters"
floaters.Parent = map
for k = 0, 23 do
	local a = (math.floor(k / 3) + 0.5) / M.IslandCount * 2 * math.pi + rng:NextNumber(-0.15, 0.15)
	local r = rng:NextNumber(85, 250)
	-- Keep the floating rocks off the Gale Isle bridges.
	for z = 1, Config.Zones.Isles.Count do
		local d = (a - Layout.zoneAngle(z) + math.pi) % (2 * math.pi) - math.pi
		if math.abs(d) < 0.14 then
			a += d >= 0 and 0.2 or -0.2
		end
	end
	Decor.floater(floaters, Vector3.new(math.cos(a) * r, M.BaseY + rng:NextNumber(-22, 28), math.sin(a) * r), rng:NextNumber(0.7, 2), rng)
end

-- Bright afternoon light with soft shadows and a little colour grading.
Lighting.ClockTime = 14.5
Lighting.GeographicLatitude = 30
Lighting.Brightness = 2.6
Lighting.OutdoorAmbient = Color3.fromRGB(150, 160, 185)
Lighting.Ambient = Color3.fromRGB(70, 75, 95)
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.4
Lighting.ShadowSoftness = 0.3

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
effect("Sky", { SunAngularSize = 16, MoonAngularSize = 8, StarCount = 0, CelestialBodiesShown = true })
-- Base grade (EventFx has its own EventTint for weather events).
local grade = Lighting:FindFirstChild("Grade") or Instance.new("ColorCorrectionEffect")
grade.Name = "Grade"
grade.Saturation = 0.12
grade.Contrast = 0.06
grade.Brightness = 0.01
grade.TintColor = Color3.fromRGB(255, 250, 244)
grade.Parent = Lighting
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
