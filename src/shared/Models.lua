-- Builds low-fi eggs and pets from parts, matching the reference sheet.
-- Eggs: the body is the root; patterns are welded to it, so moving the body
-- (tweening its CFrame) moves the whole egg.
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)
local Collection = require(script.Parent.Collection)
local Rarity = require(script.Parent.Rarity)
local CollectionService = game:GetService("CollectionService")

local Models = {}
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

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

-- Rarity aura on a root part (egg body or pet body). Each tier is louder:
-- Uncommon sparkles, Rare blue glow, Epic swirling aura, Legendary gold,
-- Mythical and "???" also get client animation (orbiting crystals, colour
-- cycling, glitches) through the "RarityFx" tag (see RarityFx.client).
function Models.rarityAura(root, rarityName, s)
	s = s or 1
	local rank = Rarity.rank(rarityName)
	if rank <= 1 then
		return
	end
	local c = Rarity.color(rarityName)
	local color = Color3.fromRGB(c[1], c[2], c[3])
	if rarityName == "???" then
		color = Color3.fromRGB(200, 230, 255)
	end
	local e = Instance.new("ParticleEmitter")
	e.Name = "RarityAura"
	e.Texture = SPARKLE
	e.Color = ColorSequence.new(color)
	e.LightEmission = 1
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, (0.25 + rank * 0.07) * s), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new(0.15)
	e.Lifetime = NumberRange.new(0.8, 1.4)
	e.Rate = ({ 0, 2, 4, 8, 10, 14, 20 })[rank]
	e.Speed = NumberRange.new(0.6, 1.6 + rank * 0.2)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, 1 + rank * 0.3, 0)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Parent = root
	-- A soft glow from Epic up (Rare glowing too washed out full islands).
	if rank >= 4 then
		local light = Instance.new("PointLight")
		light.Name = "RarityLight"
		light.Color = color
		light.Range = (3 + rank * 1.5) * s
		light.Brightness = 0.3 + rank * 0.12
		light.Shadows = false
		light.Parent = root
	end
	if rank >= 4 then
		-- A softer, bigger swirl around Epic and up.
		local swirl = e:Clone()
		swirl.Name = "RaritySwirl"
		swirl.Texture = "rbxasset://textures/particles/smoke_main.dds"
		swirl.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2 * s), NumberSequenceKeypoint.new(1, 2.2 * s) })
		swirl.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 1) })
		swirl.Rate = rank * 1.5
		swirl.LightEmission = 0.6
		swirl.Parent = root
	end
	if rank >= 5 then
		root:SetAttribute("Rarity", rarityName)
		root:SetAttribute("FxScale", s)
		CollectionService:AddTag(root, "RarityFx")
	end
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
	elseif name == "Fog" then
		-- Two soft grey bands wrapped around, like mist.
		attach(body, box("Mist", Vector3.new(w * 1.05, 0.07 * h, w * 1.05), accent, bodyCf * CFrame.new(0, 0.12 * h, 0)), anchored)
		attach(body, box("Mist", Vector3.new(w * 0.86, 0.07 * h, w * 0.86), accent, cframe * CFrame.new(0, 0.25 * h, 0)), anchored)
		attach(body, box("Mist", Vector3.new(w * 0.78, 0.06 * h, w * 0.78), accent, cframe * CFrame.new(0, -0.39 * h, 0)), anchored)
	elseif name == "Wind" then
		-- Slanted gust stripes on each side.
		for side = 1, 4 do
			for k = -1, 1, 2 do
				local c = faceSpot(bodyCf, half, side, k * 0.3, k * 0.06 * h) * CFrame.Angles(0, 0, math.rad(-20))
				attach(body, box("Gust", Vector3.new(0.95 * s, 0.16 * s, 0.12 * s), accent, c), anchored)
			end
		end
	elseif name == "Hail" then
		-- Little ice cubes sticking out, and a frosty cap.
		for side = 1, 4 do
			attach(body, box("Ice", Vector3.new(0.4 * s, 0.4 * s, 0.25 * s), accent, faceSpot(bodyCf, half, side, -0.45, 0.12 * h) * CFrame.Angles(0, 0, math.rad(45))), anchored)
			attach(body, box("Ice", Vector3.new(0.3 * s, 0.3 * s, 0.25 * s), accent, faceSpot(bodyCf, half, side, 0.5, -0.12 * h) * CFrame.Angles(0, 0, math.rad(45))), anchored)
		end
		attach(body, box("Cap", Vector3.new(0.56 * w, 0.06 * h, 0.56 * w), Color3.new(1, 1, 1), cframe * CFrame.new(0, 0.5 * h, 0)), anchored)
	elseif name == "Aurora" then
		-- Glowing purple and mint ribbons, and a soft light.
		attach(body, box("Ribbon", Vector3.new(w * 1.05, 0.08 * h, w * 1.05), accent, bodyCf * CFrame.new(0, 0.08 * h, 0), true), anchored)
		attach(body, box("Ribbon", Vector3.new(w * 0.86, 0.06 * h, w * 0.86), Color3.fromRGB(255, 255, 255), cframe * CFrame.new(0, 0.3 * h, 0), true), anchored)
		attach(body, box("Ribbon", Vector3.new(w * 0.78, 0.06 * h, w * 0.78), accent, cframe * CFrame.new(0, -0.36 * h, 0), true), anchored)
		local light = Instance.new("PointLight")
		light.Color = accent
		light.Range = 14
		light.Brightness = 2
		light.Parent = body
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = main
		sparkles.Parent = body
	elseif name == "Tornado" then
		-- A grey funnel: rings that get wider towards the top, purple debris.
		for k = 0, 3 do
			local f = 0.6 + k * 0.17
			attach(body, box("Ring", Vector3.new(w * f, 0.07 * h, w * f), accent:Lerp(main, 0.35), cframe * CFrame.new(0, (-0.35 + k * 0.22) * h, 0) * CFrame.Angles(0, math.rad(k * 22), 0)), anchored)
		end
		for side = 1, 4 do
			attach(body, box("Debris", Vector3.new(0.3 * s, 0.3 * s, 0.2 * s), accent, faceSpot(bodyCf, half, side, 0.5, 0.18 * h) * CFrame.Angles(0, 0, math.rad(30)), true), anchored)
		end
	elseif name == "Eclipse" then
		-- A dark egg with a glowing gold corona round the middle.
		body.Material = Enum.Material.Slate
		attach(body, box("Corona", Vector3.new(w * 1.12, 0.1 * h, w * 1.12), accent, bodyCf * CFrame.new(0, 0.04 * h, 0), true), anchored)
		attach(body, box("Corona", Vector3.new(w * 0.9, 0.06 * h, w * 0.9), Color3.fromRGB(255, 120, 60), cframe * CFrame.new(0, 0.33 * h, 0), true), anchored)
		for side = 1, 4 do
			attach(body, box("Moon", Vector3.new(0.55 * s, 0.55 * s, 0.1 * s), Color3.fromRGB(255, 240, 200), faceSpot(bodyCf, half, side, 0, -0.1 * h), true), anchored)
		end
	elseif name == "Cosmic" then
		-- Deep space: a dark body full of little stars, with a glowing core
		-- band the client colour-cycles ("CosmicGlow").
		body.Material = Enum.Material.Glass
		body.Reflectance = 0.2
		for side = 1, 4 do
			for k = 1, 3 do
				attach(body, box("Star", Vector3.new(0.14, 0.14, 0.08) * s, Color3.new(1, 1, 1), faceSpot(bodyCf, half, side, (k - 2) * 0.6, ((k * 37) % 5 - 2) * 0.07 * h), true), anchored)
			end
		end
		attach(body, box("CosmicGlow", Vector3.new(w * 1.06, 0.1 * h, w * 1.06), accent, bodyCf * CFrame.new(0, 0.05 * h, 0), true), anchored)
		attach(body, box("CosmicGlow", Vector3.new(w * 0.56, 0.08 * h, w * 0.56), accent, cframe * CFrame.new(0, 0.47 * h, 0), true), anchored)
	elseif name == "Rainbow" then
		body.Material = Enum.Material.Neon
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = main
		sparkles.Parent = body
	end
	Models.rarityAura(body, egg and egg.rarity or "Common", s)
	return body
end

-- A pet: a chunky box critter with a lighter belly and cap, big shiny eyes,
-- rosy cheeks, ears, a tail, and its weather piece on top.
-- id is an egg name or "Shiny <name>": shiny pets get a gold halo and sparkles.
-- Static, so all anchored. Eyes are named "Eye"/"EyeShine" (PetLife blinks them).
local WHITE = Color3.new(1, 1, 1)
local CHEEK = Color3.fromRGB(255, 140, 170)
local MOUTH = Color3.fromRGB(70, 40, 70)

function Models.pet(id, cframe)
	local name, shiny = Collection.parse(id)
	local egg = Eggs.byName(name)
	local main = egg and rgb(egg.color) or Color3.new(1, 1, 1)
	local accent = egg and egg.accent and rgb(egg.accent) or INK
	local light = main:Lerp(WHITE, 0.45)
	local dark = main:Lerp(Color3.new(0, 0, 0), 0.22)
	if name == "Snow" or name == "Fog" or name == "Hail" then
		dark = main:Lerp(accent, 0.55) -- pale pets get coloured feet so they don't look grey
	end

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
	local function at(x, y, z)
		return cframe * CFrame.new(x, y, z)
	end

	-- Body shape: a lighter cap on top and a belly patch on the front (-Z).
	add(box("Cap", Vector3.new(2.8, 0.35, 2.6), light, at(0, 1.45, 0)))
	add(box("Belly", Vector3.new(1.9, 1.2, 0.2), light, at(0, -0.55, -1.55)))
	-- Feet, ears, tail.
	add(box("Foot", Vector3.new(1, 0.6, 1.2), dark, at(-0.9, -1.5, -0.35)))
	add(box("Foot", Vector3.new(1, 0.6, 1.2), dark, at(0.9, -1.5, -0.35)))
	add(box("Ear", Vector3.new(0.7, 0.7, 0.5), dark, at(-1.15, 1.8, 0.4) * CFrame.Angles(0, 0, math.rad(15))))
	add(box("Ear", Vector3.new(0.7, 0.7, 0.5), dark, at(1.15, 1.8, 0.4) * CFrame.Angles(0, 0, math.rad(-15))))
	add(box("Tail", Vector3.new(0.6, 0.6, 0.8), dark, at(0, -0.6, 1.75) * CFrame.Angles(math.rad(30), 0, 0)))
	-- Face: big eyes with a white shine, cheeks and a small smile.
	for _, x in ipairs({ -0.7, 0.7 }) do
		add(box("Eye", Vector3.new(0.6, 0.75, 0.2), INK, at(x, 0.4, -1.55)))
		add(box("EyeShine", Vector3.new(0.22, 0.22, 0.1), WHITE, at(x + 0.13, 0.56, -1.66)))
		add(box("Cheek", Vector3.new(0.5, 0.25, 0.12), CHEEK, at(x * 1.55, 0.0, -1.53)))
	end
	add(box("Mouth", Vector3.new(0.5, 0.14, 0.1), MOUTH, at(0, 0.02, -1.55)))

	local topY = 1.65
	if name == "Rain" then
		add(box("Drop", Vector3.new(0.9, 0.9, 0.9), accent, at(0, topY + 0.65, 0) * CFrame.Angles(0, 0, math.rad(45))))
		add(box("Drop", Vector3.new(0.45, 0.45, 0.45), accent, at(0, topY + 1.35, 0)))
	elseif name == "Snow" then
		for _, deg in ipairs({ 0, 60, 120 }) do
			add(box("Flake", Vector3.new(0.25, 1.5, 0.25), accent, at(0, topY + 0.8, 0) * CFrame.Angles(0, 0, math.rad(deg))))
		end
		add(box("Flake", Vector3.new(0.45, 0.45, 0.45), accent, at(0, topY + 0.8, 0)))
	elseif name == "Fog" then
		-- A little cloud hat.
		add(box("Puff", Vector3.new(1.4, 0.6, 1.1), WHITE, at(0, topY + 0.45, 0)))
		add(box("Puff", Vector3.new(0.8, 0.55, 0.8), WHITE, at(-0.5, topY + 0.85, 0)))
		add(box("Puff", Vector3.new(0.7, 0.5, 0.7), accent:Lerp(WHITE, 0.5), at(0.45, topY + 0.8, 0.1)))
	elseif name == "Sun" then
		add(box("Sun", Vector3.new(0.9, 0.9, 0.9), main, at(0, topY + 0.8, 0), true))
		for k = 1, 8 do
			local a = k / 8 * 2 * math.pi
			add(box("Ray", Vector3.new(0.3, 0.3, 0.3), accent, at(math.cos(a) * 0.85, topY + 0.8 + math.sin(a) * 0.85, 0)))
		end
	elseif name == "Wind" then
		-- A pinwheel on a stick.
		add(box("Stick", Vector3.new(0.15, 1, 0.15), MOUTH, at(0, topY + 0.5, 0)))
		for k = 0, 3 do
			add(box("Blade", Vector3.new(0.55, 0.2, 0.12), k % 2 == 0 and accent or WHITE,
				at(0, topY + 1.05, -0.1) * CFrame.Angles(0, 0, math.rad(k * 90)) * CFrame.new(0.3, 0, 0)))
		end
	elseif name == "Thunder" then
		local bolt = { { 0.25, 1.4, 25 }, { -0.05, 0.9, -35 }, { 0.15, 0.4, 25 } }
		for _, b in ipairs(bolt) do
			add(box("Bolt", Vector3.new(0.35, 0.75, 0.3), accent, at(b[1], topY + b[2], 0) * CFrame.Angles(0, 0, math.rad(b[3])), true))
		end
		local glow = Instance.new("PointLight")
		glow.Color = main
		glow.Range = 10
		glow.Parent = body
	elseif name == "Hail" then
		-- A crown of ice cubes.
		for k = 0, 3 do
			local a = k / 4 * 2 * math.pi + math.pi / 4
			add(box("Ice", Vector3.new(0.5, 0.5, 0.5), accent, at(math.cos(a) * 0.7, topY + 0.35, math.sin(a) * 0.7) * CFrame.Angles(math.rad(45), math.rad(45), 0)))
		end
		add(box("Ice", Vector3.new(0.6, 0.6, 0.6), WHITE, at(0, topY + 0.75, 0) * CFrame.Angles(math.rad(45), math.rad(45), 0)))
	elseif name == "Aurora" then
		-- A glowing ribbon arch and a star; the body shimmers.
		for k = -2, 2 do
			add(box("Ribbon", Vector3.new(0.4, 0.4, 0.4), k % 2 == 0 and accent or main,
				at(k * 0.45, topY + 0.6 + (2 - math.abs(k)) * 0.25, 0), true))
		end
		add(box("Star", Vector3.new(0.5, 0.5, 0.5), WHITE, at(0, topY + 1.45, 0) * CFrame.Angles(0, 0, math.rad(45)), true))
		local glow = Instance.new("PointLight")
		glow.Color = accent
		glow.Range = 12
		glow.Brightness = 1.5
		glow.Parent = body
	elseif name == "Tornado" then
		-- A little spinning funnel hat.
		for k = 0, 3 do
			add(box("Funnel", Vector3.new(0.5 + k * 0.3, 0.3, 0.5 + k * 0.3), k % 2 == 0 and WHITE or accent:Lerp(WHITE, 0.4), at(0, topY + 0.25 + k * 0.32, 0) * CFrame.Angles(0, math.rad(k * 25), 0)))
		end
	elseif name == "Eclipse" then
		-- A dark moon with a gold ring of light.
		add(box("Moon", Vector3.new(1, 1, 1), Color3.fromRGB(30, 22, 40), at(0, topY + 0.85, 0)))
		for k = 0, 7 do
			local a = k / 8 * 2 * math.pi
			add(box("Corona", Vector3.new(0.28, 0.28, 0.28), accent, at(math.cos(a) * 0.85, topY + 0.85 + math.sin(a) * 0.85, 0.1), true))
		end
		body.Material = Enum.Material.Slate
	elseif name == "Cosmic" then
		-- A tiny planet with a ring, stars on the body, colour-cycling glow.
		add(box("CosmicGlow", Vector3.new(0.9, 0.9, 0.9), accent, at(0, topY + 0.9, 0) * CFrame.Angles(0, math.rad(45), math.rad(20)), true))
		add(box("CosmicGlow", Vector3.new(2, 0.12, 0.5), accent, at(0, topY + 0.9, 0) * CFrame.Angles(0, 0, math.rad(20)), true))
		for k = 1, 6 do
			add(box("Star", Vector3.new(0.16, 0.16, 0.1), WHITE, at(((k * 53) % 25) / 10 - 1.2, ((k * 31) % 17) / 10 - 0.9, 1.52), true))
		end
		body.Material = Enum.Material.Glass
	else
		-- Rainbow (and any event pet): rainbow stripes on the back and a gem.
		local stripes = {
			Color3.fromRGB(255, 99, 99), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 230, 80),
			Color3.fromRGB(110, 230, 140), Color3.fromRGB(90, 170, 255), Color3.fromRGB(180, 120, 255),
		}
		for k, c in ipairs(stripes) do
			add(box("Stripe", Vector3.new(3.25, 0.22, 0.4), c, at(0, 1.1 - k * 0.3, 1.36), true))
		end
		add(box("Gem", Vector3.new(1, 1, 1), accent, at(0, topY + 0.7, 0) * CFrame.Angles(0, math.rad(45), 0), true))
		local glow = Instance.new("PointLight")
		glow.Color = main
		glow.Range = 10
		glow.Parent = body
	end
	Models.rarityAura(body, egg and egg.rarity or "Common", 1)
	if shiny then
		-- A square gold halo made of four bars.
		local gold = Color3.fromRGB(255, 214, 80)
		local y = topY + 2
		add(box("Halo", Vector3.new(2.2, 0.2, 0.25), gold, at(0, y, -1), true))
		add(box("Halo", Vector3.new(2.2, 0.2, 0.25), gold, at(0, y, 1), true))
		add(box("Halo", Vector3.new(0.25, 0.2, 2.2), gold, at(-1, y, 0), true))
		add(box("Halo", Vector3.new(0.25, 0.2, 2.2), gold, at(1, y, 0), true))
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = gold
		sparkles.Parent = body
		model.Name = "Shiny" .. model.Name
	end
	-- Rarer pets are bigger. Grow from the body centre, then lift so the
	-- feet stay on the ground where they were.
	local grow = Rarity.petScale(egg and egg.rarity or "Common") * Collection.stage(id).scale
	if grow ~= 1 then
		local low = 0
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") then
				low = math.min(low, cframe:PointToObjectSpace(p.Position).Y - p.Size.Y / 2)
			end
		end
		model:ScaleTo(grow)
		model:PivotTo(model:GetPivot() * CFrame.new(0, -low * (grow - 1), 0))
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
