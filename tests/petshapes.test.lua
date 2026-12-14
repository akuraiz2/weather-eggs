-- The 36 pet shapes: complete, blocky, standing on the ground, all different.
local PetShapes = require("PetShapes")
local PetCatalog = require("PetCatalog")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local KEYS = {
	main = true, accent = true, light = true, dark = true, white = true, ink = true,
	gold = true, cloud = true, navy = true, cream = true, plate = true, pink = true,
	gem = true, gemlight = true, glow = true,
}
local TOUCHES = { CUBE = true, BLOB = true, QUAD = true, BIG = true, BIRD = true, SERPENT = true }
local G = PetShapes.GROUND
local seen = {}
local count = 0

for egg, rows in pairs(PetCatalog.Families) do
	check(egg .. " has 3 shapes", PetShapes.Pets[egg] and #PetShapes.Pets[egg] == 3)
	for stage = 1, 3 do
		local id = PetCatalog.id(egg, false, stage)
		local ok, shape = pcall(PetShapes.build, id)
		check(id .. " builds", ok)
		if ok then
			count += 1
			local label = id .. " (" .. rows[stage].name .. ")"
			check(label .. " uses the catalogue plan", shape.plan == rows[stage].plan)
			check(label .. " root is Body", shape.parts[1].n == "Body")
			local eyes, shines, body, colours = 0, 0, 0, true
			for _, p in ipairs(shape.parts) do
				if p.n == "Eye" then
					eyes += 1
				elseif p.n == "EyeShine" then
					shines += 1
				elseif p.n ~= "FacePlate" and p.n ~= "Mouth" and p.n ~= "MouthEnd" and p.n ~= "Cheek" then
					body += 1
				end
				local c = p.c
				if not (KEYS[c] or (type(c) == "table" and #c == 3)) then
					colours = false
				end
			end
			check(label .. " has a face", eyes == 2 and shines == 2)
			check(label .. " uses " .. body .. " boxes (5-" .. PetShapes.MAX_BODY_PARTS .. ")", body >= 5 and body <= PetShapes.MAX_BODY_PARTS)
			check(label .. " colours are known", colours)
			local box = PetShapes.bounds(shape.parts)
			check(label .. " is not under the ground", box.min[2] >= G - 0.06)
			if TOUCHES[shape.plan] then
				check(label .. " stands on the ground", box.min[2] <= G + 0.06)
			end
			local size = {}
			for i = 1, 3 do
				size[i] = string.format("%.1f", box.max[i] - box.min[i])
			end
			local sig = shape.plan .. " " .. table.concat(size, "x")
			check(label .. " has its own silhouette (" .. sig .. ")", not seen[sig])
			seen[sig] = label
			if egg == "Cosmic" then
				local glow = false
				for _, p in ipairs(shape.parts) do
					glow = glow or p.n == "CosmicGlow"
				end
				check(label .. " has CosmicGlow parts", glow)
			end
		end
	end
end
check("36 pets built", count == 36)
check("shiny pets build", #PetShapes.build("Shiny Rain#3").parts == #PetShapes.build("Rain#3").parts)
check("unknown ids still build", #PetShapes.build("Nope").parts > 0)

if failures > 0 then
	error(failures .. " test(s) failed")
end
