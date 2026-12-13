-- All tuning numbers live here. Change values here, not in scripts.
local Config = {}

-- Map layout (studs). The whole map floats in the sky at BaseY.
Config.Map = {
	BaseY = 50,
	FieldRadius = 60, -- Storm Field in the middle
	FieldHeight = 4,
	IslandCount = 8, -- one island per player, so 8 players per server
	RingRadius = 150, -- distance from map centre to each island centre
	IslandRadius = 28,
	IslandHeight = 4,
	BridgeWidth = 8,
	BridgeThickness = 1,
	StormCloudHeight = 45, -- above the field
}

-- Colours as {r, g, b} so this file stays plain data.
Config.Colors = {
	Field = { 120, 132, 150 },
	Island = { 136, 170, 140 },
	Bridge = { 245, 245, 250 },
	Nest = { 156, 107, 63 },
	CloudSlot = { 235, 240, 250 },
	StormCloud = { 90, 95, 110 },
}

-- Egg types. Weight = how often it drops (higher = more common).
-- Value = coins you get when you drop it in your nest.
Config.Eggs = {
	{ name = "Rain", weight = 40, value = 10, color = { 110, 170, 230 }, rarity = "Common" },
	{ name = "Snow", weight = 30, value = 10, color = { 240, 245, 255 }, rarity = "Common" },
	{ name = "Sun", weight = 20, value = 25, color = { 255, 210, 90 }, rarity = "Uncommon" },
	{ name = "Thunder", weight = 10, value = 60, color = { 150, 110, 220 }, rarity = "Rare" },
}

-- Rainbow eggs only drop during the Rainbow event.
Config.EventEggs = {
	{ name = "Rainbow", weight = 1, value = 250, color = { 255, 120, 200 }, rarity = "Event" },
}

-- How eggs fall in the Storm Field.
Config.Field = {
	SpawnInterval = 1.5, -- seconds between drops
	MaxEggs = 18, -- most eggs lying in the field at once
	FallSeconds = 1.6, -- time to fall from the storm cloud
	DespawnSeconds = 60, -- an egg nobody catches disappears after this
	EdgeMargin = 6, -- keep eggs this far in from the field edge
	EggSize = { 2.2, 2.8, 2.2 }, -- width, height, depth
	CatchDistance = 10, -- how close you must be to catch
}

Config.StartingCoins = 0
Config.StartBagSize = 5
Config.CloudSlotsPerIsland = 3

return Config
