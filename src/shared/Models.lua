-- Builds low-fi eggs and pets from parts, matching the reference sheet.
-- Eggs: the body is the root; patterns are welded to it, so moving the body
-- (tweening its CFrame) moves the whole egg.
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)
local Collection = require(script.Parent.Collection)

local Models = {}

local INK = Color3.fromRGB(20, 15, 43)

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function basePart(props)
	local p = Instance.new("Part")
	p.CanCollide = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		p[k] = v
	end
	return p
end

local function ellipsoid(name, size, color, cframe)
	local p = basePart({ Name = name, Size = size, Color = color, CFrame = cframe })
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- Attach a detail part to a root: welded if the root moves, anchored if not.
local function attach(root, part, anchored)
	part.Anchored = anchored
	part.Massless = true
	part.Parent = root
	if not anchored then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = part
	end
	return part
end

local function ball(size, color, cframe, neon)
	return basePart({
		Name = "Dot",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(size, size, size),
		Color = color,
		CFrame = cframe,
		Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic,
	})
end

local function block(size, color, cframe, neon)
	return basePart({
		Name = "Bit",
		Size = size,
		Color = color,
		CFrame = cframe,
		Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic,
	})
end

-- Point on an egg's surface: angle around it, height from -1 (bottom) to 1 (top).
local function surface(rx, ry, angle, h)
	local k = math.sqrt(math.max(0, 1 - h * h))
	return Vector3.new(math.cos(angle) * rx * k, h * ry, math.sin(angle) * rx * k)
end

-- An egg. s = scale (1 = field egg size). anchored = true for eggs that never move.
function Models.egg(name, cframe, s, anchored)
	s = s or 1
	local egg = Eggs.byName(name)
	local main = egg and rgb(egg.color) or Color3.new(1, 1, 1)
	local accent = egg and egg.accent and rgb(egg.accent) or INK
	local size = Vector3.new(Config.Field.EggSize[1], Config.Field.EggSize[2], Config.Field.EggSize[3]) * s
	local rx, ry = size.X / 2, size.Y / 2

	local body = ellipsoid(name .. "Egg", size, main, cframe)
	body.Anchored = true
	body:SetAttribute("EggType", name)

	if name == "Rain" or name == "Snow" then
		-- Drops (rain) or flakes (snow): dots spread around the shell.
		local spots = { { 0, 0.4 }, { 1.3, -0.1 }, { 2.6, 0.45 }, { 3.9, -0.25 }, { 5.2, 0.2 }, { 0.7, -0.55 } }
		for _, spot in ipairs(spots) do
			local pos = surface(rx * 0.97, ry * 0.97, spot[1], spot[2])
			attach(body, ball((name == "Rain" and 0.45 or 0.38) * s, accent, cframe * CFrame.new(pos)), anchored)
		end
	elseif name == "Sun" then
		-- An orange band around the middle.
		local h = -0.05
		local width = 2 * rx * math.sqrt(1 - h * h) * 1.03
		local band = basePart({
			Name = "Band",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.5 * s, width, width),
			Color = accent,
			CFrame = cframe * CFrame.new(0, h * ry, 0) * CFrame.Angles(0, 0, math.rad(90)),
		})
		attach(body, band, anchored)
	elseif name == "Thunder" then
		-- A yellow zigzag: short bars tilted up and down around the middle.
		local count = 8
		for i = 1, count do
			local angle = (i - 0.5) / count * 2 * math.pi
			local pos = surface(rx * 0.99, ry, angle, 0)
			local tilt = (i % 2 == 0) and 40 or -40
			local cf = cframe
				* CFrame.new(pos)
				* CFrame.Angles(0, -angle + math.pi / 2, 0)
				* CFrame.Angles(0, 0, math.rad(tilt))
			attach(body, block(Vector3.new(0.95 * s, 0.32 * s, 0.2 * s), accent, cf, true), anchored)
		end
		local light = Instance.new("PointLight")
		light.Color = main
		light.Range = 10
		light.Brightness = 1.5
		light.Parent = body
	elseif egg and egg.rarity == "Event" then
		body.Material = Enum.Material.Neon
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = main
		sparkles.Parent = body
	end
	return body
end

-- A pet: squat egg body, feet, eyes, and its weather piece on top. Static, so all anchored.
-- id is an egg name or "Shiny <name>": shiny pets get a gold halo and sparkles.
function Models.pet(id, cframe)
	local name, shiny = Collection.parse(id)
	local egg = Eggs.byName(name)
	local main = egg and rgb(egg.color) or Color3.new(1, 1, 1)
	local accent = egg and egg.accent and rgb(egg.accent) or INK

	local model = Instance.new("Model")
	model.Name = name .. "Pet"
	local body = ellipsoid("Body", Vector3.new(3.4, 3, 3.4), main, cframe)
	body.Anchored = true
	body.Parent = model
	model.PrimaryPart = body

	local function add(part)
		part.Anchored = true
		part.Parent = model
		return part
	end

	-- Feet and eyes (front of the pet is its -Z side).
	add(ball(0.9, main, cframe * CFrame.new(-0.75, -1.35, -0.7)))
	add(ball(0.9, main, cframe * CFrame.new(0.75, -1.35, -0.7)))
	add(ball(0.6, INK, cframe * CFrame.new(-0.6, 0.25, -1.5)))
	add(ball(0.6, INK, cframe * CFrame.new(0.6, 0.25, -1.5)))

	local topY = 1.95
	if name == "Rain" then
		add(ball(1.0, accent, cframe * CFrame.new(0, topY, 0)))
		add(block(Vector3.new(0.55, 0.55, 0.55), accent, cframe * CFrame.new(0, topY + 0.55, 0) * CFrame.Angles(0, 0, math.rad(45))))
	elseif name == "Snow" then
		for _, deg in ipairs({ 0, 60, 120 }) do
			add(block(Vector3.new(0.25, 1.5, 0.25), accent, cframe * CFrame.new(0, topY + 0.3, 0) * CFrame.Angles(0, 0, math.rad(deg))))
		end
		add(ball(0.5, accent, cframe * CFrame.new(0, topY + 0.3, 0)))
	elseif name == "Sun" then
		add(ball(0.95, main, cframe * CFrame.new(0, topY + 0.2, 0), true))
		for i = 1, 6 do
			local a = i / 6 * 2 * math.pi
			add(ball(0.42, accent, cframe * CFrame.new(math.cos(a) * 0.75, topY + 0.2 + math.sin(a) * 0.75, 0)))
		end
	elseif name == "Thunder" then
		local bolt = {
			{ 0.25, 0.95, 25 },
			{ -0.05, 0.45, -35 },
			{ 0.15, -0.05, 25 },
		}
		for _, b in ipairs(bolt) do
			add(block(Vector3.new(0.35, 0.75, 0.3), accent, cframe * CFrame.new(b[1], topY + b[2], 0) * CFrame.Angles(0, 0, math.rad(b[3])), true))
		end
		local light = Instance.new("PointLight")
		light.Color = main
		light.Range = 10
		light.Parent = body
	else
		add(ball(1.1, accent, cframe * CFrame.new(0, topY, 0), true))
		body.Material = Enum.Material.Neon
	end
	if shiny then
		local gold = Color3.fromRGB(255, 214, 80)
		local halo = basePart({
			Name = "Halo",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.25, 2.6, 2.6),
			Color = gold,
			Material = Enum.Material.Neon,
			CFrame = cframe * CFrame.new(0, topY + 1.6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		})
		add(halo)
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = gold
		sparkles.Parent = body
		model.Name = "Shiny" .. model.Name
	end
	return model
end

-- Two-tone cloud colours: main for the top puffs, shade for the lower ones.
function Models.cloudColors(weather)
	local c = Config.CloudColors[weather]
	if not c then
		local plain = rgb(Config.Colors.CloudSlot)
		return plain, plain
	end
	return rgb(c.main), rgb(c.shade)
end

return Models
