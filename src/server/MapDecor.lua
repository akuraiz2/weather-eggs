-- Blocky decoration pieces for the map: trees, lamps, fences, rocks, flowers,
-- bridges, arches, waterfalls and far-away islands. MapBuilder places them.
-- Every piece is boxes only (the game's low-fi style) and anchored.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local Decor = {}

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local WOOD = Color3.fromRGB(122, 84, 56)
local WOOD_DARK = Color3.fromRGB(92, 62, 42)
local STONE = rgb(Config.Colors.FieldEdge)
local LEAVES = { Color3.fromRGB(88, 178, 92), Color3.fromRGB(70, 156, 84), Color3.fromRGB(116, 196, 100) }
local PINE = { Color3.fromRGB(52, 132, 96), Color3.fromRGB(64, 150, 104) }
local BLOOMS = {
	Color3.fromRGB(255, 120, 150), Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(180, 140, 255), Color3.fromRGB(120, 200, 255),
}
local LANTERN = Color3.fromRGB(255, 214, 130)
local WATER = Color3.fromRGB(120, 200, 255)

function Decor.part(props)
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
local part = Decor.part

local function deco(name, size, cf, color, parent, extra)
	local p = part({
		Name = name,
		Size = size,
		CFrame = cf,
		Color = color,
		CanCollide = false,
		CastShadow = true,
		Parent = parent,
	})
	if extra then
		for k, v in pairs(extra) do
			p[k] = v
		end
	end
	return p
end

-- cf = a point on the ground. kind "round" or "pine". s = scale.
function Decor.tree(parent, cf, s, kind, rng)
	s = s or 1
	local m = Instance.new("Model")
	m.Name = "Tree"
	local trunkH = 5 * s
	deco("Trunk", Vector3.new(1.6, trunkH, 1.6) * Vector3.new(s, 1, s), cf * CFrame.new(0, trunkH / 2, 0), WOOD, m, { CanCollide = true })
	if kind == "pine" then
		for k, w in ipairs({ 6, 4.6, 3.2, 1.8 }) do
			deco("Leaves", Vector3.new(w, 2, w) * s, cf * CFrame.new(0, trunkH + (k - 0.6) * 1.8 * s, 0) * CFrame.Angles(0, math.rad(k * 20), 0), PINE[k % 2 + 1], m)
		end
	else
		local c = LEAVES[rng:NextInteger(1, #LEAVES)]
		deco("Leaves", Vector3.new(6.5, 4, 6.5) * s, cf * CFrame.new(0, trunkH + 1.6 * s, 0), c, m)
		deco("Leaves", Vector3.new(4.5, 2.5, 4.5) * s, cf * CFrame.new(0.4 * s, trunkH + 4.4 * s, -0.3 * s) * CFrame.Angles(0, math.rad(25), 0), c:Lerp(Color3.new(1, 1, 1), 0.12), m)
		deco("Leaves", Vector3.new(3, 2.4, 3) * s, cf * CFrame.new(-2.6 * s, trunkH + 0.6 * s, 1.4 * s), c:Lerp(Color3.new(0, 0, 0), 0.1), m)
		-- A couple of fruit.
		for _ = 1, 2 do
			deco("Fruit", Vector3.new(0.6, 0.6, 0.6) * s, cf * CFrame.new(rng:NextNumber(-2.6, 2.6) * s, trunkH + rng:NextNumber(0.2, 2.6) * s, -3.3 * s), Color3.fromRGB(255, 110, 110), m)
		end
	end
	m.Parent = parent
	return m
end

-- A lamp post with a glowing lantern.
function Decor.lamp(parent, cf, height)
	height = height or 7
	local m = Instance.new("Model")
	m.Name = "Lamp"
	deco("Post", Vector3.new(0.7, height, 0.7), cf * CFrame.new(0, height / 2, 0), WOOD_DARK, m, { CanCollide = true })
	deco("Cap", Vector3.new(1.6, 0.4, 1.6), cf * CFrame.new(0, height + 1.6, 0), WOOD_DARK, m)
	local lantern = deco("Lantern", Vector3.new(1.2, 1.4, 1.2), cf * CFrame.new(0, height + 0.7, 0), LANTERN, m, { Material = Enum.Material.Neon, CastShadow = false })
	local light = Instance.new("PointLight")
	light.Color = LANTERN
	light.Range = 14
	light.Brightness = 1.2
	light.Shadows = false
	light.Parent = lantern
	m.Parent = parent
	return m
end

function Decor.rock(parent, cf, s, rng)
	local m = Instance.new("Model")
	m.Name = "Rock"
	local grey = Color3.fromRGB(150, 150, 160):Lerp(Color3.fromRGB(110, 112, 125), rng:NextNumber())
	deco("Stone", Vector3.new(3, 2, 2.6) * s, cf * CFrame.new(0, 0.8 * s, 0) * CFrame.Angles(0, rng:NextNumber(0, 3), math.rad(8)), grey, m, { CanCollide = true })
	deco("Stone", Vector3.new(1.8, 1.4, 1.6) * s, cf * CFrame.new(1.8 * s, 0.5 * s, 0.6 * s) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), grey:Lerp(Color3.new(1, 1, 1), 0.1), m)
	m.Parent = parent
	return m
end

-- A little flower: a stem and a bloom.
function Decor.flower(parent, cf, rng)
	local c = BLOOMS[rng:NextInteger(1, #BLOOMS)]
	deco("Stem", Vector3.new(0.2, 0.8, 0.2), cf * CFrame.new(0, 0.4, 0), Color3.fromRGB(70, 150, 70), parent, { CastShadow = false })
	deco("Bloom", Vector3.new(0.6, 0.35, 0.6), cf * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), c, parent, { CastShadow = false })
end

-- A grass tuft: two thin blades.
function Decor.tuft(parent, cf, color)
	deco("Tuft", Vector3.new(0.25, 0.9, 0.25), cf * CFrame.new(0, 0.45, 0) * CFrame.Angles(0, 0, math.rad(12)), color, parent, { CastShadow = false })
	deco("Tuft", Vector3.new(0.25, 0.7, 0.25), cf * CFrame.new(0.3, 0.35, 0.1) * CFrame.Angles(0, 0, math.rad(-15)), color, parent, { CastShadow = false })
end

-- A straight fence from a to b (points on the ground), posts every ~5 studs.
function Decor.fence(parent, a, b)
	local m = Instance.new("Model")
	m.Name = "Fence"
	local len = (b - a).Magnitude
	local n = math.max(1, math.floor(len / 5 + 0.5))
	local frame = CFrame.lookAt(a, b)
	for k = 0, n do
		deco("Post", Vector3.new(0.6, 3, 0.6), frame * CFrame.new(0, 1.5, -len * k / n), WOOD, m, { CanCollide = true })
	end
	for _, y in ipairs({ 1.2, 2.4 }) do
		deco("Rail", Vector3.new(0.3, 0.35, len), frame * CFrame.new(0, y, -len / 2), WOOD_DARK, m, { CanCollide = true })
	end
	m.Parent = parent
	return m
end

-- A wooden rope bridge. `deck` is the walkable part (MapBuilder makes it);
-- this adds posts, rails and supports along it.
function Decor.bridgeRails(parent, deck, width, length)
	local m = Instance.new("Model")
	m.Name = "BridgeRails"
	local top = deck.CFrame * CFrame.new(0, deck.Size.Y / 2, 0)
	local n = math.max(2, math.floor(length / 7 + 0.5))
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (width / 2 + 0.2)
		for k = 0, n do
			local z = -length / 2 + length * k / n
			deco("Post", Vector3.new(0.7, 3.6, 0.7), top * CFrame.new(x, 1.3, z), WOOD_DARK, m, { CanCollide = true })
		end
		deco("Rope", Vector3.new(0.3, 0.3, length), top * CFrame.new(x, 2.8, 0), rgb(Config.Colors.BridgeRope), m, { CanCollide = true })
		deco("Rope", Vector3.new(0.25, 0.25, length), top * CFrame.new(x, 1.5, 0), rgb(Config.Colors.BridgeRope), m, { CanCollide = true })
	end
	-- Cross beams underneath.
	for k = 0, n do
		local z = -length / 2 + length * k / n
		deco("Beam", Vector3.new(width + 1.2, 0.6, 0.8), top * CFrame.new(0, -deck.Size.Y - 0.25, z), WOOD_DARK, m, { CastShadow = false })
	end
	m.Parent = parent
	return m
end

-- A wooden arch over a path. cf = ground point, facing along the path.
-- frontText faces where cf looks; backText faces the other way.
function Decor.arch(parent, cf, width, frontText, backText, color)
	local m = Instance.new("Model")
	m.Name = "Arch"
	local h = 9
	for _, side in ipairs({ -1, 1 }) do
		deco("Pillar", Vector3.new(1.4, h, 1.4), cf * CFrame.new(side * (width / 2 + 0.8), h / 2, 0), STONE, m, { CanCollide = true })
		deco("PillarCap", Vector3.new(2, 0.6, 2), cf * CFrame.new(side * (width / 2 + 0.8), h + 0.3, 0), STONE:Lerp(Color3.new(1, 1, 1), 0.2), m)
	end
	local board = deco("Board", Vector3.new(width + 4, 2.6, 0.6), cf * CFrame.new(0, h - 0.4, 0), WOOD, m)
	for _, info in ipairs({ { Enum.NormalId.Front, frontText }, { Enum.NormalId.Back, backText } }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = info[1]
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.Text = info[2]
		label.TextColor3 = color or Color3.fromRGB(255, 244, 220)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 4
		stroke.Color = Color3.fromRGB(20, 15, 43)
		stroke.Parent = label
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.12, 0)
		pad.PaddingBottom = UDim.new(0.12, 0)
		pad.Parent = label
		label.Parent = gui
		gui.Parent = board
	end
	m.Parent = parent
	return m
end

local function boardText(board, face, text, size)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = Color3.fromRGB(255, 244, 220)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.fromRGB(20, 15, 43)
	stroke.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.15, 0)
	pad.PaddingBottom = UDim.new(0.15, 0)
	pad.PaddingLeft = UDim.new(0.06, 0)
	pad.PaddingRight = UDim.new(0.06, 0)
	pad.Parent = label
	label.Parent = gui
	gui.Parent = board
end

-- A locked-area gate: a glowing wall across a bridge with a sign. The
-- server leaves it open (CanCollide off, see-through); each client closes
-- it only for players who haven't opened the area (AreaGates.client).
function Decor.gate(parent, cf, width, unlock)
	local wall = part({
		Name = "AreaGate",
		Size = Vector3.new(width + 1, 9, 0.6),
		CFrame = cf * CFrame.new(0, 4.5, 0),
		Color = Color3.fromRGB(154, 128, 232),
		Material = Enum.Material.Neon,
		Transparency = 1,
		CanCollide = false,
		CastShadow = false,
		Parent = parent,
	})
	wall:SetAttribute("Area", unlock.key)
	wall:SetAttribute("Entries", unlock.entries)
	game:GetService("CollectionService"):AddTag(wall, "AreaGate")
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "GateSign"
		gui.Face = face
		gui.PixelsPerStud = 30
		gui.LightInfluence = 0
		gui.Enabled = false
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 0.4)
		label.Position = UDim2.fromScale(0, 0.3)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.Text = "Discover " .. unlock.entries .. " pets to open the " .. unlock.name
		label.TextColor3 = Color3.fromRGB(255, 244, 224)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = Color3.fromRGB(20, 15, 43)
		stroke.Parent = label
		label.Parent = gui
		gui.Parent = wall
	end
	return wall
end

-- A direction sign: a post with arrow boards. arrows = { { text, yawRadians }, ... }
-- (yaw is turned from cf's look direction; each board points that way).
function Decor.sign(parent, cf, arrows)
	local m = Instance.new("Model")
	m.Name = "DirectionSign"
	local h = 5 + #arrows * 1.6
	deco("Post", Vector3.new(0.6, h, 0.6), cf * CFrame.new(0, h / 2, 0), WOOD_DARK, m, { CanCollide = true })
	deco("Cap", Vector3.new(1, 0.4, 1), cf * CFrame.new(0, h + 0.2, 0), WOOD_DARK, m)
	for i, a in ipairs(arrows) do
		local y = h - 1 - (i - 1) * 1.6
		local turn = cf * CFrame.new(0, y, 0) * CFrame.Angles(0, a[2], 0)
		-- Board sticks out sideways (local +X) so the text reads from both faces.
		local board = deco("Board", Vector3.new(6, 1.2, 0.3), turn * CFrame.new(3.3, 0, 0), WOOD, m)
		deco("Tip", Vector3.new(0.85, 0.85, 0.3), turn * CFrame.new(6.3, 0, 0) * CFrame.Angles(0, 0, math.rad(45)), WOOD, m)
		boardText(board, Enum.NormalId.Front, a[1])
		boardText(board, Enum.NormalId.Back, a[1])
	end
	m.Parent = parent
	return m
end

-- A tall banner: a pole with a hanging cloth (two colours) and a gold top.
function Decor.banner(parent, cf, color, trim)
	local m = Instance.new("Model")
	m.Name = "Banner"
	deco("Pole", Vector3.new(0.5, 11, 0.5), cf * CFrame.new(0, 5.5, 0), WOOD_DARK, m, { CanCollide = true })
	deco("Bar", Vector3.new(3.4, 0.35, 0.35), cf * CFrame.new(1.4, 10.4, 0), WOOD_DARK, m)
	deco("Top", Vector3.new(0.8, 0.8, 0.8), cf * CFrame.new(0, 11.3, 0) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(255, 211, 78), m)
	deco("Cloth", Vector3.new(2.8, 4.6, 0.15), cf * CFrame.new(1.5, 7.8, 0), color, m)
	deco("Trim", Vector3.new(2.8, 0.5, 0.2), cf * CFrame.new(1.5, 5.3, 0), trim or Color3.fromRGB(255, 244, 224), m)
	deco("Stripe", Vector3.new(0.6, 3.2, 0.2), cf * CFrame.new(1.5, 8.1, 0), trim or Color3.fromRGB(255, 244, 224), m)
	m.Parent = parent
	return m
end

-- A cluster of square crystal columns (purple by default), softly glowing.
function Decor.crystals(parent, cf, s, rng, color)
	s = s or 1
	color = color or Color3.fromRGB(154, 128, 232)
	local m = Instance.new("Model")
	m.Name = "Crystals"
	local spots = { { 0, 0, 3.2 }, { 0.9, 0.4, 2.1 }, { -0.8, 0.6, 1.6 }, { 0.2, -0.9, 1.2 } }
	for i, c in ipairs(spots) do
		local h = c[3] * s * (0.85 + rng:NextNumber() * 0.3)
		local w = (i == 1 and 0.9 or 0.6) * s
		local tilt = CFrame.Angles(math.rad(c[2] * 14), 0, math.rad(-c[1] * 14))
		deco("Crystal", Vector3.new(w, h, w), cf * CFrame.new(c[1] * s, 0, c[2] * s) * tilt * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, math.rad(45), 0),
			i == 1 and color or color:Lerp(Color3.new(1, 1, 1), 0.25), m, { Material = Enum.Material.Glass, Transparency = 0.15 })
	end
	local core = m:FindFirstChild("Crystal")
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 8 * s
	light.Brightness = 0.6
	light.Shadows = false
	light.Parent = core
	m.Parent = parent
	return m
end

-- Water spilling off an edge. cf = the lip point, looking out over the edge.
function Decor.waterfall(parent, cf, width, drop)
	local m = Instance.new("Model")
	m.Name = "Waterfall"
	deco("Stream", Vector3.new(width, 0.3, 8), cf * CFrame.new(0, 0.1, 4), WATER, m, { Material = Enum.Material.Glass, Transparency = 0.25, CastShadow = false })
	local fall = deco("Fall", Vector3.new(width, drop, 1), cf * CFrame.new(0, -drop / 2, -0.6), WATER, m, { Material = Enum.Material.Neon, Transparency = 0.35, CastShadow = false })
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
	mist.Color = ColorSequence.new(Color3.fromRGB(230, 245, 255))
	mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 6) })
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	mist.Lifetime = NumberRange.new(2, 3)
	mist.Speed = NumberRange.new(2, 4)
	mist.Rate = 6
	mist.EmissionDirection = Enum.NormalId.Bottom
	mist.Parent = fall
	m.Parent = parent
	return m
end

-- A far-away decorative island: chunky dirt steps, grass top, trees, maybe a
-- waterfall. Not reachable; it's there so the sky feels full.
function Decor.farIsland(parent, center, size, rng)
	local m = Instance.new("Model")
	m.Name = "FarIsland"
	local grass = rgb(Config.Colors.Island)
	local dirt = rgb(Config.Colors.Dirt)
	local spin = CFrame.new(center) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
	part({ Name = "Top", Size = Vector3.new(size, 4, size * 0.8), CFrame = spin, Color = grass, CanCollide = false, Parent = m })
	part({ Name = "Lip", Size = Vector3.new(size + 0.8, 1.2, size * 0.8 + 0.8), CFrame = spin * CFrame.new(0, -1.2, 0), Color = rgb(Config.Colors.IslandGrassDark), CanCollide = false, Parent = m })
	for k, f in ipairs({ 0.8, 0.55, 0.32, 0.15 }) do
		part({
			Name = "Under",
			Size = Vector3.new(size * f, 5, size * 0.8 * f),
			CFrame = spin * CFrame.new(rng:NextNumber(-1, 1) * k, -2 - k * 4.5, rng:NextNumber(-1, 1) * k),
			Color = k == 1 and grass:Lerp(dirt, 0.6) or dirt:Lerp(Color3.new(0, 0, 0), k * 0.06),
			CanCollide = false,
			CastShadow = false,
			Parent = m,
		})
	end
	local ground = spin * CFrame.new(0, 2, 0)
	for _ = 1, math.floor(size / 12) do
		local x, z = rng:NextNumber(-0.38, 0.38) * size, rng:NextNumber(-0.3, 0.3) * size
		Decor.tree(m, ground * CFrame.new(x, 0, z), rng:NextNumber(0.9, 1.5), rng:NextNumber() < 0.4 and "pine" or "round", rng)
	end
	if rng:NextNumber() < 0.6 then
		Decor.waterfall(m, ground * CFrame.new(0, -0.1, size * 0.4) * CFrame.Angles(0, math.pi, 0), 4, 26)
	end
	m.Parent = parent
	return m
end

-- A small floating rock chunk (the client bobs these).
function Decor.floater(parent, center, s, rng)
	local m = Instance.new("Model")
	m.Name = "Floater"
	local spin = CFrame.new(center) * CFrame.Angles(0, rng:NextNumber(0, 3), 0)
	part({ Name = "Grass", Size = Vector3.new(4, 1, 4) * s, CFrame = spin, Color = rgb(Config.Colors.Island), CanCollide = false, CastShadow = false, Parent = m })
	part({ Name = "Dirt", Size = Vector3.new(3, 2, 3) * s, CFrame = spin * CFrame.new(0, -1.4 * s, 0), Color = rgb(Config.Colors.Dirt), CanCollide = false, CastShadow = false, Parent = m })
	part({ Name = "Dirt", Size = Vector3.new(1.6, 1.6, 1.6) * s, CFrame = spin * CFrame.new(0.3 * s, -3 * s, 0), Color = rgb(Config.Colors.Dirt):Lerp(Color3.new(0, 0, 0), 0.15), CanCollide = false, CastShadow = false, Parent = m })
	if rng:NextNumber() < 0.5 then
		Decor.tuft(m, spin * CFrame.new(0.5 * s, 0.5 * s, 0), Color3.fromRGB(80, 160, 80))
	end
	m.Parent = parent
	return m
end

return Decor
