-- The Pet Master Catalogue: every pet's name, shape and Index text.
-- Plain data plus small lookups, so tests run outside Studio.
--
-- A pet id is the egg name, then "#2" or "#3" for later stages, with
-- "Shiny " in front for shinies: "Rain", "Rain#2", "Shiny Rain#3".
-- Stage 1 keeps the ids from before the update, so old saves need no rename.
--
-- To add a pet family: add an egg in Config.Eggs (or EventEggs), its hatch
-- time and rate in Config.Hatch, and three rows here. Numbers (rates, merge
-- fees, sizes) live in Config.Pets.Stages.
--
-- plan = the body template in Models (CUBE, BLOB, FLOAT, QUAD, BIRD,
-- SERPENT, BIG, LONG). feature = what makes the silhouette its own.
local PetCatalog = {}

PetCatalog.Families = {
	Rain = {
		{ name = "Raindrop Sprite", plan = "CUBE", feature = "block droplet on its head",
			about = "A cube of rainwater that hops between puddles." },
		{ name = "Rain Grove", plan = "QUAD", feature = "cloud on its back, rain-streak legs",
			about = "It carries its own little rain cloud wherever it walks." },
		{ name = "Storm Whale", plan = "LONG", feature = "cloud halo ring, dripping fins",
			about = "Born from endless rain. It drifts through the sky with a storm on its back." },
	},
	Snow = {
		{ name = "Snow Puff", plan = "BLOB", feature = "crown of ice blocks",
			about = "A soft heap of snow that wears its icicles like a crown." },
		{ name = "Frost Cub", plan = "QUAD", feature = "round ears, snowflake chest",
			about = "A playful cub that leaves snowflake prints behind it." },
		{ name = "Glacier Fox", plan = "QUAD", feature = "big tail, crystal spikes along its back",
			about = "Its tail sweeps fresh snow over every path it takes." },
	},
	Fog = {
		{ name = "Mist Mote", plan = "FLOAT", feature = "ring of cloud around it",
			about = "A tiny drifting speck of morning mist." },
		{ name = "Haze Hare", plan = "QUAD", feature = "very tall ears, cloud tail",
			about = "So quick and grey you only see its ears in the fog." },
		{ name = "Fogbank Tortoise", plan = "QUAD", feature = "low wide shell with a cloud on top",
			about = "An ancient tortoise. Whole fog banks rest on its shell." },
	},
	Sun = {
		{ name = "Sunling", plan = "CUBE", feature = "square halo of sun rays",
			about = "A warm little cube that glows brighter when it's happy." },
		{ name = "Solar Ram", plan = "QUAD", feature = "curled horns made of rays",
			about = "It charges at sunrise and naps at sunset." },
		{ name = "Radiant Lion", plan = "QUAD", feature = "huge mane of ray blocks",
			about = "Its mane shines like noon. Shadows hide when it roars." },
	},
	Wind = {
		{ name = "Breeze Bud", plan = "CUBE", feature = "one leaf wing on top",
			about = "A sprout that rides the softest breeze." },
		{ name = "Wind Glider", plan = "BIRD", feature = "wide angled wings",
			about = "It can glide from one island to the next without a flap." },
		{ name = "Sky Serpent", plan = "SERPENT", feature = "ribbon fins along a wavy body",
			about = "A long ribbon of wind that coils around the clouds." },
	},
	Thunder = {
		{ name = "Thunder Bit", plan = "CUBE", feature = "two lightning-bolt horns",
			about = "A tiny cube that crackles when you pat it." },
		{ name = "Volt Hound", plan = "QUAD", feature = "spiky back, bolt tail",
			about = "It runs faster than its own thunder." },
		{ name = "Thunder Titan", plan = "BIG", feature = "bolt horns, cracked glowing chest",
			about = "When it stomps, the storm cloud answers." },
	},
	Hail = {
		{ name = "Hail Slime", plan = "BLOB", feature = "ice cubes stuck all over",
			about = "A wobbly slime that collects hailstones." },
		{ name = "Hail Golem", plan = "BIG", feature = "squat, thick ice armour plates",
			about = "Built from a whole hailstorm, block by block." },
		{ name = "Cryshorn", plan = "QUAD", feature = "rhino with a crystal horn",
			about = "Its crystal horn can split a hailstone in two." },
	},
	Tornado = {
		{ name = "Mini Cyclone", plan = "FLOAT", feature = "stacked spinning slabs",
			about = "A pocket tornado that never stops spinning." },
		{ name = "Cyclone Drake", plan = "QUAD", feature = "small dragon with swept wings",
			about = "A young drake that sleeps curled in a whirlwind." },
		{ name = "Vortex Raptor", plan = "BIG", feature = "leaning raptor with a funnel tail",
			about = "Its tail is a tornado. It steers storms with it." },
	},
	Aurora = {
		{ name = "Aurora Wisp", plan = "FLOAT", feature = "hanging ribbons of light",
			about = "A wisp of the northern lights that wandered too low." },
		{ name = "Aurora Stag", plan = "QUAD", feature = "tall block antlers",
			about = "Its antlers glow in colours nobody has named yet." },
		{ name = "Northern Spirit", plan = "FLOAT", feature = "tall veil of vertical light",
			about = "It only appears on the clearest, coldest nights." },
	},
	Eclipse = {
		{ name = "Shadow Orb", plan = "FLOAT", feature = "dark cube with a gold crescent halo",
			about = "A drop of night that floats even at noon." },
		{ name = "Eclipse Whelp", plan = "QUAD", feature = "cat body with bat wings",
			about = "It naps in shadows and wakes when the sun goes dark." },
		{ name = "Eclipse Sovereign", plan = "BIRD", feature = "huge wings, crescent crown",
			about = "It rules the moment the moon covers the sun." },
	},
	Cosmic = {
		{ name = "Star Speck", plan = "FLOAT", feature = "tiny cube with an orbiting ring",
			about = "A crumb of starlight. Nobody knows where it fell from." },
		{ name = "Orbit Ray", plan = "LONG", feature = "flat manta body, star spots",
			about = "It swims through the sky like it's the deep sea of space." },
		{ name = "Cosmic Kraken", plan = "FLOAT", feature = "block tentacles, planet ring",
			about = "Its tentacles hold tiny planets in orbit." },
	},
	Rainbow = {
		{ name = "Rainbow Cube", plan = "CUBE", feature = "rainbow stripes",
			about = "Every side of it is a different colour." },
		{ name = "Prism Pup", plan = "QUAD", feature = "prism wings",
			about = "Light splits into rainbows when it wags its tail." },
		{ name = "Rainbow Phoenix", plan = "BIRD", feature = "striped tail fan",
			about = "It appears only after the brightest Rainbow Drops." },
	},
}

local SHINY = "Shiny "
PetCatalog.MaxStage = 3

-- id -> egg name, shiny, stage (or nil for junk). Doesn't check the egg exists.
function PetCatalog.parse(id)
	if type(id) ~= "string" or #id > 40 then
		return nil, false, 1
	end
	local shiny = false
	if string.sub(id, 1, #SHINY) == SHINY then
		shiny = true
		id = string.sub(id, #SHINY + 1)
	end
	local name, stage = string.match(id, "^(.-)#(%d)$")
	if name then
		stage = tonumber(stage)
		if stage < 2 or stage > PetCatalog.MaxStage then
			return nil, shiny, 1 -- "#1" and "#9" are not valid ids
		end
		return name, shiny, stage
	end
	return id, shiny, 1
end

-- egg name, shiny, stage -> id
function PetCatalog.id(eggName, shiny, stage)
	local id = eggName
	if stage and stage > 1 then
		id = id .. "#" .. stage
	end
	return shiny and (SHINY .. id) or id
end

-- The catalogue row for an id, or nil.
function PetCatalog.info(id)
	local name, _, stage = PetCatalog.parse(id)
	local family = name and PetCatalog.Families[name]
	return family and family[stage] or nil
end

-- What players read: "Raindrop Sprite", "Shiny Storm Whale".
-- Unknown ids fall back to the id itself.
function PetCatalog.name(id)
	local info = PetCatalog.info(id)
	if not info then
		return tostring(id)
	end
	local _, shiny = PetCatalog.parse(id)
	return (shiny and SHINY or "") .. info.name
end

return PetCatalog
