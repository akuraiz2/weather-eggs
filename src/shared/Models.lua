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

-- Blocky low-fi style: everything is built from small boxes.

-- A box part (anchored or welded later by the caller).
local function box(name, size, color, cframe, neon)
	return basePart({
		Name = name,
		Size = size,
		Color = color,
		CFrame = cframe,
		Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic,
	})
end

-- Spot on one face of the egg's body: side 1..4 = front, right, back, left;
-- u = across the face (-1..1), y = height (studs from the body centre).
local function faceSpot(cframe, half, side, u, y)
	local angle = (side - 1) * math.pi / 2
	local out = CFrame.Angles(0, -angle, 0)
	return cframe * out * CFrame.new(u * half * 0.7, y, -half - 0.05)
end

-- An egg made of stacked boxes. s = scale (1 = field egg size).
-- anchored = true for eggs that never move. The middle box is the root.
function Models.egg(name, cframe, s, anchored)
	s = s or 1
	local egg = Eggs.byName(name)
	local main = egg and rgb(egg.color) or Color3.new(1, 1, 1)
	local accent = egg and egg.accent and rgb(egg.accent) or INK
	local w = Config.Field.EggSize[1] * s
	local h = Config.Field.EggSize[2] * s

	local bodyCf = cframe * CFrame.new(0, -0.08 * h, 0)
	local body = box(name .. "Egg", Vector3.new(w, 0.46 * h, w), main, bodyCf)
	body.Anchored = true
	body:SetAttribute("EggType", name)
	-- Layers: bottom, upper, top (narrower = egg shape in blocks).
	attach(body, box("Layer", Vector3.new(0.72 * w, 0.16 * h, 0.72 * w), main, cframe * CFrame.new(0, -0.39 * h, 0)), anchored)
	attach(body, box("Layer", Vector3.new(0.8 * w, 0.2 * h, 0.8 * w), main, cframe * CFrame.new(0, 0.25 * h, 0)), anchored)
	attach(body, box("Layer", Vector3.new(0.5 * w, 0.14 * h, 0.5 * w), main, cframe * CFrame.new(0, 0.42 * h, 0)), anchored)

	local half = w / 2
	local dot = 0.36 * s
	if name == "Rain" then
		-- Blue drops: small boxes on every side.
		for side = 1, 4 do
			attach(body, box("Drop", Vector3.new(dot, dot * 1.4, 0.12 * s), accent, faceSpot(bodyCf, half, side, -0.5, 0.25 * h)), anchored)
			attach(body, box("Drop", Vector3.new(dot, dot * 1.4, 0.12 * s), accent, faceSpot(bodyCf, half, side, 0.55, -0.05 * h)), anchored)
		end
	elseif name == "Snow" then
		-- A blocky flake (plus sign) on each side.
		for side = 1, 4 do
			local c = faceSpot(bodyCf, half, side, 0, 0)
			attach(body, box("Flake", Vector3.new(dot * 2.4, dot * 0.55, 0.12 * s), accent, c), anchored)
			attach(body, box("Flake", Vector3.new(dot * 0.55, dot * 2.4, 0.12 * s), accent, c), anchored)
		end
	elseif name == "Sun" then
		-- An orange band around the middle.
		attach(body, box("Band", Vector3.new(w * 1.06, 0.15 * h, w * 1.06), accent, bodyCf * CFrame.new(0, 0.02 * h, 0)), anchored)
	elseif name == "Thunder" then
		-- A yellow zigzag on each side.
		for side = 1, 4 do
			for k = -1, 1 do
				local tilt = (k == 0) and -35 or 35
				local c = faceSpot(bodyCf, half, side, k * 0.55, 0) * CFrame.Angles(0, 0, math.rad(tilt))
				attach(body, box("Zig", Vector3.new(0.75 * s, 0.24 * s, 0.12 * s), accent, c, true), anchored)
			end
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

-- A pet: a box body with box feet and eyes, and its weather piece on top.
-- id is an egg name or "Shiny <name>": shiny pets get a gold halo and sparkles.
-- Static, so all anchored.
function Models.pet(id, cframe)
	local name, shiny = Collection.parse(id)
	local egg = Eggs.byName(name)
	local main = egg and rgb(egg.color) or Color3.new(1, 1, 1)
	local accent = egg and egg.accent and rgb(egg.accent) or INK

	local model = Instance.new("Model")
	model.Name = name .. "Pet"
	local body = box("Body", Vector3.new(3.2, 2.6, 3), main, cframe)
	body.Anchored = true
	body.Parent = model
	model.PrimaryPart = body

	local function add(part)
		part.Anchored = true
		part.Parent = model
		return part
	end

	-- Feet, eyes and a little top block (front of the pet is its -Z side).
	add(box("Foot", Vector3.new(0.9, 0.6, 1), main, cframe * CFrame.new(-0.85, -1.5, -0.5)))
	add(box("Foot", Vector3.new(0.9, 0.6, 1), main, cframe * CFrame.new(0.85, -1.5, -0.5)))
	add(box("Eye", Vector3.new(0.5, 0.7, 0.2), INK, cframe * CFrame.new(-0.65, 0.25, -1.55)))
	add(box("Eye", Vector3.new(0.5, 0.7, 0.2), INK, cframe * CFrame.new(0.65, 0.25, -1.55)))
	add(box("Head", Vector3.new(2.4, 0.4, 2.2), main, cframe * CFrame.new(0, 1.5, 0)))

	local topY = 1.7
	if name == "Rain" then
		add(box("Drop", Vector3.new(0.9, 0.9, 0.9), accent, cframe * CFrame.new(0, topY + 0.65, 0) * CFrame.Angles(0, 0, math.rad(45))))
		add(box("Drop", Vector3.new(0.45, 0.45, 0.45), accent, cframe * CFrame.new(0, topY + 1.35, 0)))
	elseif name == "Snow" then
		for _, deg in ipairs({ 0, 60, 120 }) do
			add(box("Flake", Vector3.new(0.25, 1.5, 0.25), accent, cframe * CFrame.new(0, topY + 0.8, 0) * CFrame.Angles(0, 0, math.rad(deg))))
		end
		add(box("Flake", Vector3.new(0.45, 0.45, 0.45), accent, cframe * CFrame.new(0, topY + 0.8, 0)))
	elseif name == "Sun" then
		add(box("Sun", Vector3.new(0.9, 0.9, 0.9), main, cframe * CFrame.new(0, topY + 0.8, 0), true))
		for k = 1, 8 do
			local a = k / 8 * 2 * math.pi
			add(box("Ray", Vector3.new(0.3, 0.3, 0.3), accent, cframe * CFrame.new(math.cos(a) * 0.85, topY + 0.8 + math.sin(a) * 0.85, 0)))
		end
	elseif name == "Thunder" then
		local bolt = { { 0.25, 1.4, 25 }, { -0.05, 0.9, -35 }, { 0.15, 0.4, 25 } }
		for _, b in ipairs(bolt) do
			add(box("Bolt", Vector3.new(0.35, 0.75, 0.3), accent, cframe * CFrame.new(b[1], topY + b[2], 0) * CFrame.Angles(0, 0, math.rad(b[3])), true))
		end
		local light = Instance.new("PointLight")
		light.Color = main
		light.Range = 10
		light.Parent = body
	else
		add(box("Gem", Vector3.new(1, 1, 1), accent, cframe * CFrame.new(0, topY + 0.7, 0) * CFrame.Angles(0, math.rad(45), 0), true))
		body.Material = Enum.Material.Neon
	end
	if shiny then
		-- A square gold halo made of four bars.
		local gold = Color3.fromRGB(255, 214, 80)
		local y = topY + 2
		add(box("Halo", Vector3.new(2.2, 0.2, 0.25), gold, cframe * CFrame.new(0, y, -1), true))
		add(box("Halo", Vector3.new(2.2, 0.2, 0.25), gold, cframe * CFrame.new(0, y, 1), true))
		add(box("Halo", Vector3.new(0.25, 0.2, 2.2), gold, cframe * CFrame.new(-1, y, 0), true))
		add(box("Halo", Vector3.new(0.25, 0.2, 2.2), gold, cframe * CFrame.new(1, y, 0), true))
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
