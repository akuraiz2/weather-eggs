-- Pet shapes as plain data: every pet is a list of boxes. Models.pet turns
-- the list into parts; tests check it without Studio.
--
-- Space: studs, +Y up, the face looks at -Z, the ground is at y = GROUND.
-- The pet's pivot is the origin, so every pet stands at the same height.
-- A box: { n = name, s = {x,y,z} size, p = {x,y,z} position,
--          c = colour key or {r,g,b}, r = {x,y,z} degrees, neon = true }
-- Colour keys: main, accent (the egg's colours), light, dark, white, ink,
-- gold, cloud. The first box is the root ("Body").
--
-- Rules: boxes only; at most 28 body boxes plus the face; eyes are named
-- Eye / EyeShine (PetLife blinks them); "???" pets name their glowing boxes
-- CosmicGlow (RarityFx colour-cycles them).
local PetCatalog = require(script.Parent.PetCatalog)

local PetShapes = {}
PetShapes.GROUND = -1.8
PetShapes.MAX_BODY_PARTS = 28

local function builder()
	local b = { parts = {}, top = 0 }
	function b.add(n, s, p, c, r, neon)
		table.insert(b.parts, { n = n, s = s, p = p, c = c, r = r, neon = neon })
		local t = p[2] + s[2] / 2
		if t > b.top then
			b.top = t
		end
	end
	-- Two eyes with a white shine, on a face whose front is at z = zf.
	function b.face(x, y, zf, spread, k, eye)
		k = k or 1
		for _, sx in ipairs({ -1, 1 }) do
			local ex = x + sx * spread
			b.add("Eye", { 0.6 * k, 0.75 * k, 0.2 }, { ex, y, zf - 0.05 }, eye or "ink")
			b.add("EyeShine", { 0.22 * k, 0.22 * k, 0.1 }, { ex + 0.13 * k, y + 0.16 * k, zf - 0.16 }, "white")
		end
	end
	return b
end

local G = PetShapes.GROUND
local SIDES = { -1, 1 }
local RAINBOW = {
	{ 255, 99, 99 }, { 255, 170, 60 }, { 255, 230, 80 }, { 110, 230, 140 }, { 90, 170, 255 }, { 180, 120, 255 },
}

-- Body plans. Each builds the base boxes and returns a frame: where the
-- head, back and tail are, for the pet's own features.
local Plans = {}

-- One cube body, feet, a light cap; things go on its head.
function Plans.CUBE(b, o)
	b.add("Body", { 3.2, 2.6, 3 }, { 0, 0, 0 }, "main")
	b.add("Cap", { 2.8, 0.35, 2.6 }, { 0, 1.45, 0 }, "light")
	for _, sx in ipairs(SIDES) do
		b.add("Foot", { 1, 0.6, 1.2 }, { sx * 0.9, -1.5, -0.35 }, "dark")
	end
	b.face(0, 0.4, -1.5, 0.7, 1, o.eye)
	return { headTop = 1.62, back = 1.5 }
end

-- A wide low slab, no legs, things stuck on top.
function Plans.BLOB(b, o)
	b.add("Body", { 3.8, 1.9, 3.4 }, { 0, -0.85, 0 }, "main")
	b.add("Top", { 3.0, 0.6, 2.6 }, { 0, 0.4, 0.1 }, "light")
	b.add("Puddle", { 4.2, 0.3, 3.8 }, { 0, -1.65, 0 }, "dark")
	b.face(0, -0.45, -1.7, 0.8, 1, o.eye)
	return { headTop = 0.7 }
end

-- Floats in the air: a body with no legs; bits hang below.
function Plans.FLOAT(b, o)
	local w, h = o.w or 2.6, o.h or 2.4
	local y = -0.8 + h / 2
	b.add("Body", { w, h, w }, { 0, y, 0 }, "main")
	b.add("Cap", { w - 0.4, 0.3, w - 0.4 }, { 0, y + h / 2 + 0.1, 0 }, "light")
	b.face(0, y + h * 0.1, -w / 2, w * 0.23, w / 2.6, o.eye)
	return { headTop = y + h / 2 + 0.25, mid = y, w = w, h = h, under = -0.8 }
end

-- Four legs: body, head in front, tail at the back.
function Plans.QUAD(b, o)
	local bw, bh, bd = o.bodyW or 3.4, o.bodyH or 1.9, o.bodyD or 4.0
	local legH, legW = o.legH or 0.85, o.legW or 0.8
	local hs = o.head or 2.2
	local bodyY = G + legH - 0.1 + bh / 2
	local bodyTop = bodyY + bh / 2
	b.add("Body", { bw, bh, bd }, { 0, bodyY, 0.4 }, "main")
	for _, sx in ipairs(SIDES) do
		for _, z in ipairs({ 0.4 - bd / 2 + 0.6, 0.4 + bd / 2 - 0.6 }) do
			b.add("Leg", { legW, legH, legW }, { sx * (bw / 2 - legW / 2 - 0.05), G + legH / 2, z }, "dark")
		end
	end
	local headY = bodyTop + (o.headUp or 0.1)
	local headZ = 0.4 - bd / 2 - hs * 0.25
	b.add("Head", { hs * 1.1, hs, hs }, { 0, headY, headZ }, "main")
	local front = headZ - hs / 2
	if not o.noTail then
		b.add("Tail", { 0.5, 0.5, 1.4 }, { 0, bodyTop - 0.3, 0.4 + bd / 2 + 0.5 }, "dark", { 30, 0, 0 })
	end
	b.face(0, headY + hs * 0.08, front, hs * 0.27, hs / 2.2, o.eye)
	return {
		head = { 0, headY, headZ }, hs = hs, headTop = headY + hs / 2, front = front,
		back = bodyTop, bodyZ = { 0.4 - bd / 2, 0.4 + bd / 2 }, bodyW = bw, tailZ = 0.4 + bd / 2,
	}
end

-- Body, head on top-front, two flat wings, small feet, tail fan.
function Plans.BIRD(b, o)
	local wing = o.wing or 1
	b.add("Body", { 2.6, 2.4, 3.0 }, { 0, -0.3, 0.2 }, "main")
	b.add("Head", { 2.0, 1.8, 1.8 }, { 0, 1.4, -0.9 }, "main")
	b.add("Beak", { 0.7, 0.45, 0.7 }, { 0, 1.15, -2.1 }, "accent")
	for _, sx in ipairs(SIDES) do
		b.add("Wing", { 3.0 * wing, 0.3, 2.0 * wing }, { sx * (1.2 + 1.5 * wing), 0.4, 0.3 }, o.wingColor or "dark", { 0, 0, sx * 18 })
		b.add("Foot", { 0.5, 0.4, 0.8 }, { sx * 0.6, G + 0.2, -0.1 }, "accent")
	end
	if not o.noTail then
		b.add("Tail", { 1.8, 1.2, 0.3 }, { 0, 0.3, 1.9 }, "dark", { 35, 0, 0 })
	end
	b.face(0, 1.55, -1.8, 0.5, 0.85, o.eye)
	return { headTop = 2.3, head = { 0, 1.4, -0.9 }, wingX = 1.2 + 3 * wing, wing = wing }
end

-- A head and body segments in a wave.
function Plans.SERPENT(b, o)
	b.add("Body", { 1.8, 1.8, 1.6 }, { 0, -0.9, 0.5 }, "main")
	b.add("Head", { 2.2, 2.0, 2.4 }, { 0, 0.7, -2.2 }, "main")
	b.add("Segment", { 1.7, 1.7, 1.6 }, { 0, -0.3, -0.8 }, "main")
	b.add("Segment", { 1.5, 1.5, 1.5 }, { 0, -0.5, 1.8 }, "light")
	b.add("Segment", { 1.0, 1.0, 1.4 }, { 0, -1.3, 3.0 }, "main")
	b.face(0, 0.9, -3.4, 0.55, 0.95, o.eye)
	return {
		headTop = 1.7, head = { 0, 0.7, -2.2 },
		segs = { { -0.8, 0.55 }, { 0.5, -0.0 }, { 1.8, 0.25 }, { 3.0, -0.8 } }, -- z, top y
	}
end

-- A wide biped: torso, head, two thick arms, two legs.
function Plans.BIG(b, o)
	local tw = o.torsoW or 3.2
	local hs = o.head or 1.9
	local headZ = o.headZ or -0.1
	b.add("Body", { tw, 2.8, 2.2 }, { 0, 0.4, 0 }, "main")
	for _, sx in ipairs(SIDES) do
		b.add("Leg", { 1.1, 0.9, 1.3 }, { sx * 0.85, G + 0.45, 0 }, "dark")
		b.add("Arm", { 0.95, o.armH or 2.2, 1.0 }, { sx * (tw / 2 + 0.5), 0.2, 0 }, "dark")
	end
	local headY = 1.8 + hs / 2
	b.add("Head", { hs * 1.15, hs, hs * 1.05 }, { 0, headY, headZ }, "main")
	if not o.noBelly then
		b.add("Belly", { tw * 0.62, 1.4, 0.2 }, { 0, 0.1, -1.12 }, "light")
	end
	local front = headZ - hs * 0.525
	b.face(0, headY + 0.1, front, hs * 0.28, hs / 2.1, o.eye)
	return { headTop = headY + hs / 2, head = { 0, headY, headZ }, hs = hs, front = front, torsoW = tw }
end

-- A long body with fins and a tail (whale), or flat with big wings (ray).
function Plans.LONG(b, o)
	if o.flat then
		b.add("Body", { 3.0, 0.9, 3.4 }, { 0, -0.4, 0 }, "main")
		for _, sx in ipairs(SIDES) do
			b.add("Wing", { 2.4, 0.25, 2.6 }, { sx * 2.5, -0.2, 0.2 }, "dark", { 0, 0, sx * 15 })
		end
		b.add("Tail", { 0.3, 0.3, 3.0 }, { 0, -0.4, 3.1 }, "dark")
		b.face(0, -0.2, -1.7, 0.9, 0.8, o.eye)
		return { headTop = 0.05, back = 0.05 }
	end
	b.add("Body", { 3.0, 1.9, 4.8 }, { 0, -0.1, 0.2 }, "main")
	b.add("Belly", { 2.6, 0.3, 4.2 }, { 0, -1.1, 0.1 }, "light")
	b.add("TailStem", { 1.0, 0.8, 1.4 }, { 0, 0.0, 3.2 }, "main")
	b.add("Fluke", { 3.0, 0.3, 1.0 }, { 0, 0.15, 4.2 }, "dark")
	for _, sx in ipairs(SIDES) do
		b.add("Fin", { 1.6, 0.25, 1.1 }, { sx * 2.0, -0.6, -0.4 }, "dark", { 0, 0, -sx * 20 })
	end
	b.face(0, 0.15, -2.2, 0.95, 1, o.eye)
	return { headTop = 0.85, back = 0.85 }
end

-- The 36 pets: [egg] = { stage1, stage2, stage3 }, each { plan options,
-- features(b, frame) }. Plans must match PetCatalog.
local Pets = {}

local function rainFace(b, scale, y, z, plate, mouth, cheeks, eyes, shines)
	scale = scale or 1
	if plate then
		b.add("FacePlate", { 2.3 * scale, 1.7 * scale, 0.2 }, { 0, y + 0.2 * scale, z - 0.05 }, "plate")
	end
	for _, sx in ipairs(SIDES) do
		b.add("Eye", { 0.45 * scale, 0.8 * scale, 0.15 }, { sx * 0.65 * scale, y + 0.35 * scale, z - 0.18 }, eyes or "ink")
		b.add("EyeShine", { 0.18 * scale, 0.18 * scale, 0.1 }, { sx * 0.58 * scale, y + 0.62 * scale, z - 0.28 }, shines or "white")
	end
	if mouth then
		b.add("Mouth", { 0.5 * scale, 0.14 * scale, 0.12 }, { 0, y - 0.15 * scale, z - 0.18 }, "ink")
		for _, sx in ipairs(SIDES) do
			b.add("MouthEnd", { 0.14 * scale, 0.14 * scale, 0.12 }, { sx * 0.32 * scale, y - 0.05 * scale, z - 0.18 }, "ink")
		end
	end
	if cheeks then
		for _, sx in ipairs(SIDES) do
			b.add("Cheek", { 0.45 * scale, 0.35 * scale, 0.12 }, { sx * 1.0 * scale, y - 0.05 * scale, z - 0.18 }, "pink")
		end
	end
end

local function rainStage1(b)
	b.add("Body", { 3.2, 2.6, 3.0 }, { 0, 0, 0 }, "main")
	b.add("Cap", { 2.8, 0.35, 2.6 }, { 0, 1.45, 0 }, "light")
	for _, sx in ipairs(SIDES) do
		b.add("Nub", { 0.8, 1.3, 1.1 }, { sx * 2.0, -0.2, 0.1 }, "dark")
		b.add("Foot", { 1.0, 0.7, 1.2 }, { sx * 0.9, -1.45, -0.2 }, "dark")
	end
	b.add("GemCore", { 0.9, 1.5, 0.9 }, { 0, 2.35, 0 }, "gem", { 0, 45, 0 })
	b.add("GemTip", { 0.5, 0.5, 0.5 }, { 0, 3.35, 0 }, "gemlight", { 0, 45, 0 })
	b.add("GemShine", { 0.25, 0.7, 0.1 }, { -0.2, 2.5, -0.47 }, "white", nil, true)
	rainFace(b, 1, 0, -1.5, true, true, true)
end

local function rainStage2(b)
	b.add("Body", { 3.4, 1.9, 3.6 }, { 0, 0.15, 0.3 }, "main")
	b.add("Head", { 2.6, 2.2, 2.2 }, { 0, 1.0, -2.1 }, "main")
	for _, sx in ipairs(SIDES) do
		b.add("Ear", { 0.5, 1.5, 1.0 }, { sx * 1.55, 1.0, -2.1 }, "dark", { 0, 0, -sx * 10 })
	end
	for _, sx in ipairs(SIDES) do
		for _, z in ipairs({ -0.9, 1.4 }) do
			b.add("LegTop", { 0.9, 0.8, 0.9 }, { sx * 1.15, -0.4, z }, "dark")
			b.add("LegGlow", { 0.9, 1.0, 0.9 }, { sx * 1.15, -1.3, z }, "glow", nil, true)
		end
	end
	b.add("Tail", { 0.5, 0.5, 1.0 }, { 0, 0.5, 2.4 }, "dark", { 25, 0, 0 })
	b.add("CloudBase", { 3.6, 0.55, 2.8 }, { 0, 1.45, 0.7 }, "cloud")
	b.add("CloudMid", { 2.6, 0.5, 2.0 }, { 0, 2.15, 0.6 }, "cloud")
	b.add("CloudTop", { 1.4, 0.4, 1.0 }, { -0.3, 2.6, 0.5 }, "cloud")
	for _, sx in ipairs(SIDES) do
		for _, z in ipairs({ -0.2, 1.6 }) do
			b.add("Drip", { 0.22, 1.2, 0.22 }, { sx * 1.95, 0.6, z }, "glow", nil, true)
		end
	end
	b.add("GemCore", { 0.8, 1.3, 0.8 }, { 0, 2.8, -2.1 }, "gem", { 0, 45, 0 })
	b.add("GemTip", { 0.4, 0.4, 0.4 }, { 0, 3.5, -2.1 }, "gemlight", { 0, 45, 0 })
	b.add("GemShine", { 0.2, 0.6, 0.1 }, { -0.15, 2.9, -2.45 }, "white", nil, true)
	rainFace(b, 0.85, 1.0, -3.2, true, true, true)
end

local function rainStage3(b)
	b.add("Body", { 3.4, 3.0, 6.5 }, { 0, 1.5, 0.3 }, "navy")
	b.add("Belly", { 3.0, 0.9, 5.6 }, { 0, 0.4, -0.3 }, "cream")
	b.add("Snout", { 2.8, 2.4, 1.2 }, { 0, 1.3, -3.4 }, "navy")
	b.add("TailA", { 2.0, 2.0, 1.6 }, { 0, 2.3, 4.2 }, "navy")
	b.add("TailB", { 1.4, 1.4, 1.4 }, { 0, 3.0, 5.4 }, "navy")
	b.add("Fluke", { 3.6, 0.4, 1.5 }, { 0, 3.9, 6.0 }, "dark")
	for _, sx in ipairs(SIDES) do
		b.add("Flipper", { 0.4, 0.5, 2.2 }, { sx * 2.0, 0.7, -0.9 }, "light", { 0, 0, sx * 25 })
	end
	for _, sx in ipairs(SIDES) do
		for _, z in ipairs({ -1.4, 2.0 }) do
			b.add("Leg", { 0.55, 1.8, 0.55 }, { sx * 1.0, -0.9, z }, "glow", nil, true)
		end
	end
	b.add("CloudBase", { 3.0, 0.6, 3.2 }, { 0, 3.3, 0.8 }, "cloud")
	b.add("CloudMid", { 2.2, 0.5, 2.2 }, { 0, 3.85, 0.7 }, "cloud")
	b.add("CloudTop", { 1.3, 0.4, 1.3 }, { 0.2, 4.3, 0.6 }, "cloud")
	for _, z in ipairs({ 0.4, 1.6 }) do
		for _, sx in ipairs(SIDES) do
			b.add("Drip", { 0.22, 1.4, 0.22 }, { sx * 1.9, 2.4, z }, "glow", nil, true)
		end
	end
	b.add("HaloFront", { 4.2, 0.35, 0.6 }, { 0, 5.6, -1.5 }, "cloud")
	b.add("HaloBack", { 4.2, 0.35, 0.6 }, { 0, 5.6, 2.1 }, "cloud")
	b.add("HaloLeft", { 0.6, 0.35, 3.0 }, { -1.8, 5.6, 0.3 }, "cloud")
	b.add("HaloRight", { 0.6, 0.35, 3.0 }, { 1.8, 5.6, 0.3 }, "cloud")
	b.add("GemCore", { 0.8, 1.4, 0.8 }, { 0, 5.9, 0.3 }, "gem", { 0, 45, 0 }, true)
	b.add("GemTip", { 0.4, 0.4, 0.4 }, { 0, 6.8, 0.3 }, "gemlight", { 0, 45, 0 })
	b.add("GemShine", { 0.2, 0.7, 0.1 }, { -0.15, 6.0, -0.07 }, "white", nil, true)
	for _, sx in ipairs(SIDES) do
		b.add("Eye", { 0.5, 0.6, 0.15 }, { sx * 0.95, 1.8, -4.05 }, "ink")
		b.add("EyeShine", { 0.2, 0.2, 0.1 }, { sx * 0.85, 2.0, -4.15 }, "white")
		b.add("Cheek", { 0.5, 0.4, 0.12 }, { sx * 1.25, 1.2, -4.05 }, "pink")
	end
	b.add("Mouth", { 0.9, 0.12, 0.12 }, { 0, 1.0, -4.05 }, "ink")
end

Pets.Rain = {
	{ { custom = true }, rainStage1 },
	{ { custom = true }, rainStage2 },
	{ { custom = true }, rainStage3 },
}

Pets.Snow = {
	{ {}, function(b, f)
		for _, x in ipairs({ -0.75, 0.75 }) do
			b.add("Ice", { 0.45, 0.9, 0.45 }, { x, f.headTop + 0.4, 0 }, "accent", { 0, 45, 0 })
		end
		b.add("Ice", { 0.55, 1.3, 0.55 }, { 0, f.headTop + 0.6, 0 }, "accent", { 0, 45, 0 })
	end },
	{ { head = 2.4 }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Ear", { 0.75, 0.75, 0.4 }, { sx * 0.85, f.headTop + 0.25, f.head[3] + 0.3 }, "dark")
		end
		for _, deg in ipairs({ 0, 60, 120 }) do
			b.add("Flake", { 1.4, 0.14, 0.22 }, { 0, f.back + 0.05, 0.9 }, "accent", { 0, deg, 0 })
		end
	end },
	{ { bodyD = 4.4, head = 2.0, noTail = true }, function(b, f)
		b.add("Tail", { 1.3, 1.3, 2.6 }, { 0, f.back + 0.3, f.tailZ + 1.0 }, "light", { -35, 0, 0 })
		b.add("TailTip", { 1.1, 1.1, 0.8 }, { 0, f.back + 1.3, f.tailZ + 2.0 }, "white")
		for i, z in ipairs({ -0.6, 0.5, 1.6 }) do
			b.add("Crystal", { 0.5, 0.7 + (i % 2) * 0.4, 0.5 }, { 0, f.back + 0.35, z }, "accent", { 0, 45, 0 }, true)
		end
		for _, sx in ipairs(SIDES) do
			b.add("Ear", { 0.45, 0.95, 0.35 }, { sx * 0.65, f.headTop + 0.4, f.head[3] + 0.2 }, "dark", { 0, 0, -sx * 10 })
		end
	end },
}

Pets.Fog = {
	{ { w = 2.2, h = 2.0 }, function(b, f)
		for _, sz in ipairs(SIDES) do
			b.add("Ring", { 3.4, 0.45, 0.5 }, { 0, f.mid - 0.1, sz * 1.45 }, "cloud")
			b.add("Ring", { 0.5, 0.45, 2.4 }, { sz * 1.45, f.mid - 0.1, 0 }, "cloud")
		end
		b.add("Puff", { 0.8, 0.6, 0.8 }, { -0.45, f.under - 0.4, 0.1 }, "cloud")
		b.add("Puff", { 0.6, 0.5, 0.6 }, { 0.5, f.under - 0.6, -0.1 }, "cloud")
	end },
	{ { bodyD = 3.4, legH = 0.7, noTail = true }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Ear", { 0.5, 2.0, 0.4 }, { sx * 0.55, f.headTop + 1.0, f.head[3] + 0.3 }, "dark", { 0, 0, -sx * 8 })
		end
		b.add("Puff", { 1.3, 1.3, 1.3 }, { 0, f.back, f.tailZ + 0.4 }, "cloud")
	end },
	{ { bodyW = 3.8, bodyH = 1.3, bodyD = 3.8, legH = 0.55, legW = 0.95, head = 1.5, headUp = -0.5 }, function(b, f)
		b.add("Shell", { 3.6, 0.6, 3.6 }, { 0, f.back + 0.3, 0.4 }, "dark")
		b.add("Shell", { 2.6, 0.5, 2.6 }, { 0, f.back + 0.85, 0.4 }, "dark")
		b.add("Cloud", { 2.2, 0.7, 1.6 }, { 0, f.back + 1.45, 0.5 }, "cloud")
		b.add("Cloud", { 1.2, 0.6, 1.0 }, { 0.5, f.back + 1.95, 0.3 }, "cloud")
	end },
}

Pets.Sun = {
	{ {}, function(b)
		b.add("Ray", { 4.2, 0.4, 0.3 }, { 0, 2.3, 1.1 }, "accent")
		for _, sx in ipairs(SIDES) do
			b.add("Ray", { 0.4, 3.2, 0.3 }, { sx * 2.1, 0.7, 1.1 }, "accent")
			b.add("RayTip", { 0.55, 0.55, 0.3 }, { sx * 2.45, 2.65, 1.1 }, "main", { 0, 0, 45 }, true)
		end
		b.add("RayTip", { 0.55, 0.55, 0.3 }, { 0, 2.85, 1.1 }, "main", { 0, 0, 45 }, true)
	end },
	{ {}, function(b, f)
		b.add("Wool", { 3.6, 0.6, 3.4 }, { 0, f.back + 0.2, 0.5 }, "light")
		local h = f.head
		for _, sx in ipairs(SIDES) do
			b.add("Horn", { 0.6, 0.6, 1.3 }, { sx * 1.35, f.headTop - 0.1, h[3] + 0.3 }, "accent")
			b.add("Horn", { 0.6, 1.1, 0.6 }, { sx * 1.55, f.headTop - 0.7, h[3] - 0.4 }, "accent", { -20, 0, 0 })
		end
	end },
	{ { head = 2.5 }, function(b, f)
		local h = f.head
		local z = h[3] + 0.9
		b.add("Mane", { 3.8, 3.6, 0.6 }, { 0, h[2], z }, "accent")
		b.add("Ray", { 0.6, 1.0, 0.5 }, { 0, h[2] + 2.2, z }, "main", nil, true)
		for _, sx in ipairs(SIDES) do
			b.add("Ray", { 1.0, 0.6, 0.5 }, { sx * 2.35, h[2], z }, "main", nil, true)
			b.add("Ray", { 0.6, 0.9, 0.5 }, { sx * 1.75, h[2] + 1.75, z }, "main", { 0, 0, -sx * 40 }, true)
		end
		b.add("Tuft", { 0.7, 0.7, 0.7 }, { 0, f.back + 0.1, f.tailZ + 1.1 }, "accent")
	end },
}

Pets.Wind = {
	{ {}, function(b)
		b.add("Stem", { 0.2, 0.8, 0.2 }, { 0, 2.0, 0 }, "accent")
		b.add("Leaf", { 1.6, 0.2, 0.9 }, { 0.65, 2.45, 0 }, "accent", { 0, 0, 25 })
		b.add("Leaf", { 0.9, 0.2, 0.6 }, { -0.4, 2.35, 0 }, "light", { 0, 0, -20 })
	end },
	{ { wing = 1.1 }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("WingTip", { 1.3, 0.25, 1.4 }, { sx * (f.wingX + 0.3), 1.6, 0.7 }, "accent", { 0, 0, sx * 28 })
		end
		b.add("Crest", { 0.4, 0.9, 0.9 }, { 0, f.headTop + 0.3, -0.7 }, "accent")
	end },
	{ {}, function(b, f)
		for i = 1, 3 do
			local s = f.segs[i]
			b.add("Fin", { 0.15, 1.1, 1.0 }, { 0, s[2] + 0.45, s[1] }, "accent", nil, true)
		end
		for _, sx in ipairs(SIDES) do
			b.add("Whisker", { 1.4, 0.15, 0.15 }, { sx * 1.7, 0.4, -3.0 }, "accent", { 0, sx * 20, 0 })
		end
	end },
}

Pets.Thunder = {
	{ {}, function(b)
		for _, sx in ipairs(SIDES) do
			b.add("Bolt", { 0.35, 0.8, 0.3 }, { sx * 0.9, 2.05, 0 }, "accent", { 0, 0, sx * 20 }, true)
			b.add("Bolt", { 0.35, 0.7, 0.3 }, { sx * 1.15, 2.65, 0 }, "accent", { 0, 0, -sx * 25 }, true)
		end
	end },
	{ { noTail = true }, function(b, f)
		for _, z in ipairs({ -0.6, 0.4, 1.4 }) do
			b.add("Spike", { 0.5, 0.8, 0.5 }, { 0, f.back + 0.3, z }, "accent", { 45, 0, 0 })
		end
		b.add("Bolt", { 0.4, 1.0, 0.35 }, { 0, f.back + 0.1, f.tailZ + 0.4 }, "accent", { -30, 0, 0 }, true)
		b.add("Bolt", { 0.4, 0.9, 0.35 }, { 0, f.back + 0.85, f.tailZ + 0.9 }, "accent", { 30, 0, 0 }, true)
		for _, sx in ipairs(SIDES) do
			b.add("Ear", { 0.45, 0.85, 0.35 }, { sx * 0.7, f.headTop + 0.35, f.head[3] + 0.3 }, "dark")
		end
	end },
	{ {}, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Bolt", { 0.35, 0.9, 0.3 }, { sx * 0.8, f.headTop + 0.4, f.head[3] }, "accent", { 0, 0, sx * 20 }, true)
			b.add("Bolt", { 0.35, 0.8, 0.3 }, { sx * 1.1, f.headTop + 1.05, f.head[3] }, "accent", { 0, 0, -sx * 25 }, true)
		end
		b.add("Crack", { 0.3, 0.8, 0.15 }, { -0.15, 0.4, -1.25 }, "accent", { 0, 0, 25 }, true)
		b.add("Crack", { 0.3, 0.7, 0.15 }, { 0.1, -0.2, -1.25 }, "accent", { 0, 0, -25 }, true)
	end },
}

Pets.Hail = {
	{ {}, function(b)
		local spots = { { -1.2, 0.75, -0.6 }, { 1.0, 0.8, 0.3 }, { -0.2, 0.95, 0.9 }, { 1.7, -0.6, -1.0 } }
		for i, p in ipairs(spots) do
			b.add("Ice", { 0.6, 0.6, 0.6 }, p, i % 2 == 0 and "white" or "accent", { 45, 45, 0 })
		end
	end },
	{ { torsoW = 3.8, head = 1.6, armH = 1.9, noBelly = true }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Plate", { 1.4, 0.6, 1.4 }, { sx * (f.torsoW / 2 + 0.5), 1.45, 0 }, "accent")
		end
		b.add("Plate", { 2.6, 1.6, 0.3 }, { 0, 0.4, -1.2 }, "white")
		b.add("Ice", { 0.6, 0.6, 0.6 }, { 0, f.headTop + 0.2, f.head[3] }, "accent", { 45, 45, 0 }, true)
	end },
	{ { bodyW = 3.8, bodyH = 2.2, bodyD = 4.4, legW = 1.0, head = 2.3, headUp = -0.3 }, function(b, f)
		b.add("Horn", { 0.7, 1.5, 0.7 }, { 0, f.head[2] + 0.9, f.front - 0.2 }, "accent", { -25, 0, 0 }, true)
		b.add("Horn", { 0.5, 0.8, 0.5 }, { 0, f.headTop + 0.3, f.head[3] - 0.2 }, "accent", { -15, 0, 0 }, true)
		b.add("Armor", { 3.2, 0.4, 2.2 }, { 0, f.back + 0.2, 0.6 }, "white")
		for _, sx in ipairs(SIDES) do
			b.add("Ear", { 0.4, 0.5, 0.35 }, { sx * 0.85, f.headTop + 0.2, f.head[3] + 0.6 }, "dark")
		end
	end },
}

Pets.Tornado = {
	{ { w = 2.0, h = 2.4 }, function(b)
		-- Rings that widen upward around a small body: a pocket tornado.
		local rings = { { 0.5, -1.45, 10 }, { 1.0, -1.1, 30 }, { 2.4, -0.55, 50 }, { 3.0, 0.0, 70 }, { 3.6, 1.35, 90 } }
		for i, r in ipairs(rings) do
			b.add("Funnel", { r[1], 0.3, r[1] }, { 0, r[2], 0 }, i % 2 == 0 and "accent" or "light", { 0, r[3], 0 })
		end
	end },
	{ { bodyD = 4.2 }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Wing", { 2.3, 0.25, 1.6 }, { sx * 2.4, f.back + 0.5, 0.3 }, "accent", { 0, -sx * 20, sx * 30 })
			b.add("Horn", { 0.35, 0.85, 0.35 }, { sx * 0.6, f.headTop + 0.35, f.head[3] + 0.4 }, "light", { -25, 0, 0 })
		end
	end },
	{ { head = 1.7, headZ = -0.9, armH = 1.4 }, function(b, f)
		local tail = { { 1.4, 0.6, 1.6, 0 }, { 1.0, 1.0, 2.4, 30 }, { 0.6, 1.4, 3.1, 60 } }
		for i, t in ipairs(tail) do
			b.add("Funnel", { t[1], t[1], 0.8 }, { 0, t[2], t[3] }, i % 2 == 0 and "white" or "accent", { 0, 0, t[4] })
		end
		for _, sx in ipairs(SIDES) do
			b.add("Crest", { 0.3, 0.8, 0.6 }, { sx * 0.35, f.headTop + 0.3, f.head[3] + 0.3 }, "accent", { -30, 0, 0 })
		end
	end },
}

Pets.Aurora = {
	{ {}, function(b, f)
		local xs = { { -0.6, "main" }, { 0, "accent" }, { 0.6, "main" } }
		for i, r in ipairs(xs) do
			b.add("Ribbon", { 0.3, i == 2 and 1.1 or 0.9, 0.15 }, { r[1], f.under - 0.4, 0 }, r[2], nil, true)
		end
		b.add("Star", { 0.5, 0.5, 0.5 }, { 0, f.headTop + 0.5, 0 }, "white", { 0, 0, 45 }, true)
	end },
	{ { bodyW = 3.0, bodyD = 3.8, legH = 1.2, legW = 0.6, head = 2.0 }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Antler", { 0.3, 1.3, 0.3 }, { sx * 0.7, f.headTop + 0.6, f.head[3] }, "light", { 0, 0, -sx * 15 })
			b.add("Antler", { 0.9, 0.25, 0.25 }, { sx * 1.2, f.headTop + 0.95, f.head[3] }, "light")
			b.add("AntlerTip", { 0.25, 0.6, 0.25 }, { sx * 1.55, f.headTop + 1.3, f.head[3] }, "accent", nil, true)
		end
	end },
	{ { w = 2.4, h = 3.2 }, function(b, f)
		local cols = { "main", "accent", "main" }
		for i, x in ipairs({ -1.1, 0, 1.1 }) do
			b.add("Veil", { 1.0, 3.6 - math.abs(x) * 0.6, 0.12 }, { x, f.mid + 0.3, 1.4 }, cols[i], nil, true)
		end
		b.add("Crown", { 1.8, 0.35, 0.35 }, { 0, f.headTop + 0.2, 0 }, "white", nil, true)
		b.add("Trail", { 0.5, 0.8, 0.5 }, { 0, f.under - 0.45, 0 }, "accent", { 0, 45, 0 }, true)
	end },
}

Pets.Eclipse = {
	{ { eye = "accent" }, function(b, f)
		b.add("Crescent", { 0.4, 2.0, 0.3 }, { -1.7, f.mid, 0.5 }, "accent", nil, true)
		b.add("Crescent", { 1.2, 0.4, 0.3 }, { -1.15, f.mid + 1.25, 0.5 }, "accent", { 0, 0, -30 }, true)
		b.add("Crescent", { 1.2, 0.4, 0.3 }, { -1.15, f.mid - 1.25, 0.5 }, "accent", { 0, 0, 30 }, true)
		for _, sx in ipairs(SIDES) do
			b.add("Wisp", { 0.5, 0.7, 0.5 }, { sx * 0.5, f.under - 0.4, 0 }, "dark")
		end
	end },
	{ { eye = "accent", noTail = true }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("Wing", { 2.1, 0.2, 1.4 }, { sx * 2.4, f.back + 0.4, 0.4 }, "dark", { 0, 0, sx * 35 })
			b.add("Ear", { 0.45, 0.8, 0.35 }, { sx * 0.7, f.headTop + 0.3, f.head[3] + 0.3 }, "accent")
		end
		b.add("Crescent", { 0.8, 0.3, 0.15 }, { 0, f.headTop - 0.35, f.front - 0.05 }, "accent", nil, true)
		b.add("Tail", { 0.3, 0.3, 1.8 }, { 0, f.back + 0.4, f.tailZ + 0.6 }, "dark", { -50, 0, 0 })
	end },
	{ { eye = "accent", wing = 1.45, wingColor = "accent" }, function(b, f)
		for _, sx in ipairs(SIDES) do
			b.add("WingTip", { 2.2, 0.3, 2.2 }, { sx * (f.wingX + 0.6), 2.0, 0.6 }, "dark", { 0, 0, sx * 30 })
		end
		for i, x in ipairs({ -0.55, 0, 0.55 }) do
			b.add("Crown", { 0.3, i == 2 and 1.0 or 0.7, 0.3 }, { x, f.headTop + (i == 2 and 0.5 or 0.35), f.head[3] }, "accent", nil, true)
		end
	end },
}

Pets.Cosmic = {
	{ { w = 2.0, h = 2.0, eye = "accent" }, function(b, f)
		b.add("CosmicGlow", { 3.8, 0.15, 0.6 }, { 0, f.mid, 0 }, "accent", { 0, 0, 20 }, true)
		b.add("CosmicGlow", { 0.6, 0.6, 0.6 }, { 1.7, f.mid + 1.3, 0 }, "accent", { 45, 45, 0 }, true)
		for i = 1, 3 do
			b.add("Star", { 0.2, 0.2, 0.1 }, { -0.6 + i * 0.35, f.mid - 0.5 + (i % 2) * 0.6, 1.02 }, "white", nil, true)
		end
	end },
	{ { flat = true, eye = "accent" }, function(b)
		b.add("CosmicGlow", { 0.3, 0.12, 3.0 }, { 0, 0.1, 0.2 }, "accent", nil, true)
		for i = 1, 3 do
			b.add("Star", { 0.22, 0.12, 0.22 }, { -1.0 + i * 0.5, 0.1, -0.8 + (i % 2) * 1.6 }, "white", nil, true)
		end
		for _, sx in ipairs(SIDES) do
			b.add("Horn", { 0.4, 0.4, 0.9 }, { sx * 1.3, -0.3, -2.1 }, "dark")
		end
	end },
	{ { w = 2.8, h = 2.6, eye = "accent" }, function(b, f)
		for _, sx in ipairs(SIDES) do
			for _, z in ipairs({ -0.5, 0.9 }) do
				b.add("Tentacle", { 0.5, 1.4, 0.5 }, { sx * (f.w / 2 + 0.15), f.under - 0.25, z }, "accent", { 0, 0, sx * 35 })
			end
		end
		b.add("CosmicGlow", { 4.6, 0.15, 0.7 }, { 0, f.mid + 0.3, 0 }, "accent", { 0, 0, -15 }, true)
		b.add("CosmicGlow", { 0.8, 0.8, 0.8 }, { -2.2, f.headTop + 0.5, 0.3 }, "accent", { 45, 45, 0 }, true)
		for i = 1, 2 do
			b.add("Star", { 0.22, 0.22, 0.1 }, { -0.5 + i * 0.4, f.mid - 0.6 + i * 0.5, 1.42 }, "white", nil, true)
		end
	end },
}

Pets.Rainbow = {
	{ {}, function(b)
		for k, c in ipairs(RAINBOW) do
			b.add("Stripe", { 3.25, 0.22, 0.4 }, { 0, 1.1 - k * 0.3, 1.36 }, c, nil, true)
		end
		b.add("Gem", { 1, 1, 1 }, { 0, 2.35, 0 }, "accent", { 0, 45, 0 }, true)
	end },
	{ {}, function(b, f)
		for k = 1, 3 do
			b.add("Stripe", { f.bodyW - 0.4, 0.12, 0.5 }, { 0, f.back + 0.05, -0.4 + k * 0.6 }, RAINBOW[k * 2 - 1], nil, true)
		end
		for _, sx in ipairs(SIDES) do
			b.add("Prism", { 0.25, 1.2, 1.2 }, { sx * 1.95, f.back + 0.4, 0.4 }, sx < 0 and RAINBOW[5] or RAINBOW[3], { 45, 0, sx * 20 }, true)
			b.add("Ear", { 0.5, 0.9, 0.4 }, { sx * 1.25, f.headTop - 0.3, f.head[3] + 0.3 }, "dark", { 0, 0, sx * 20 })
		end
	end },
	{ { noTail = true }, function(b, f)
		for k = 1, 4 do
			local a = -45 + (k - 1) * 30
			local rad = math.rad(a)
			b.add("Feather", { 0.45, 2.4, 0.2 }, { math.sin(rad) * 1.1, 0.7 + math.cos(rad) * 1.1, 2.0 }, RAINBOW[k + 1], { -30, 0, -a }, true)
		end
		for i, x in ipairs({ -0.35, 0, 0.35 }) do
			b.add("Flame", { 0.3, 0.6 + (i == 2 and 0.4 or 0), 0.3 }, { x, f.headTop + 0.3, f.head[3] }, RAINBOW[i], nil, true)
		end
	end },
}

-- The shape of a pet id: { parts, top, plan, light, bodyMaterial }.
function PetShapes.build(id)
	local name, _, stage = PetCatalog.parse(id)
	local family = name and Pets[name]
	local row = family and family[stage or 1]
	local info = name and PetCatalog.info(id)
	local plan = info and info.plan or "CUBE"
	local b = builder()
	local opts = row and row[1] or {}
	local frame
	if opts.custom then
		-- Built from a literal spec (docs/art/specs): the callback owns the whole model.
		frame = {}
	else
		frame = Plans[plan](b, opts)
	end
	if row then
		row[2](b, frame)
	end
	local light
	if name == "Thunder" or name == "Rainbow" then
		light = "main"
	elseif name == "Aurora" then
		light = "accent"
	end
	local material = name == "Eclipse" and "Slate" or name == "Cosmic" and "Glass" or nil
	return { parts = b.parts, top = b.top, plan = plan, light = light, bodyMaterial = material }
end

-- Half-size of a box along x, y, z after its rotation (same order as
-- CFrame.Angles: X, then Y, then Z).
local function halfExtents(part)
	local r = part.r or { 0, 0, 0 }
	local a, b2, c = math.rad(r[1]), math.rad(r[2]), math.rad(r[3])
	local ca, sa, cb, sb, cc, sc = math.cos(a), math.sin(a), math.cos(b2), math.sin(b2), math.cos(c), math.sin(c)
	-- R = Rx * Ry * Rz
	local R = {
		{ cb * cc, -cb * sc, sb },
		{ ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb },
		{ sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb },
	}
	local h = { part.s[1] / 2, part.s[2] / 2, part.s[3] / 2 }
	local out = {}
	for i = 1, 3 do
		out[i] = math.abs(R[i][1]) * h[1] + math.abs(R[i][2]) * h[2] + math.abs(R[i][3]) * h[3]
	end
	return out
end

-- The box around a whole pet: { min = {x,y,z}, max = {x,y,z} }.
function PetShapes.bounds(parts)
	local lo, hi = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
	for _, part in ipairs(parts) do
		local h = halfExtents(part)
		for i = 1, 3 do
			lo[i] = math.min(lo[i], part.p[i] - h[i])
			hi[i] = math.max(hi[i], part.p[i] + h[i])
		end
	end
	return { min = lo, max = hi }
end

PetShapes.Plans = Plans
PetShapes.Pets = Pets
return PetShapes
