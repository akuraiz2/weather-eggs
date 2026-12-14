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
-- Your own island: a soft green wall around its edge that fades out going
-- up, seen only by you (MyIsland.client).
Config.MyIsland = {
	Color = { 91, 227, 176 },
	Height = 22, -- studs
	Strength = 0.8, -- 0 = invisible, 1 = solid at the bottom
	Pulse = 2.5, -- seconds per gentle breath (off with Reduced motion)
}

Config.Colors = {
	Field = { 104, 138, 112 }, -- storm grass, a bit darker than the islands
	FieldEdge = { 132, 128, 140 }, -- stone border
	Island = { 126, 196, 120 },
	IslandGrassDark = { 98, 168, 96 },
	Dirt = { 150, 110, 80 },
	Bridge = { 186, 132, 84 }, -- wooden planks
	BridgeRope = { 112, 78, 50 },
	Nest = { 200, 135, 77 }, -- rim
	NestInside = { 139, 90, 43 },
	CloudSlot = { 235, 240, 250 },
	StormCloud = { 90, 95, 110 },
}

-- Rarity tiers, lowest to highest. Each tier looks and sounds louder than
-- the one before. "???" is the secret top tier.
-- petScale = how big the pet is (1 = normal). heavy = walk speed lost for
-- each egg of this tier in your bag (rare eggs are heavy to carry home).
Config.Rarities = {
	{ name = "Common", color = { 200, 206, 220 }, petScale = 1, heavy = 0 },
	{ name = "Uncommon", color = { 96, 222, 120 }, petScale = 1.08, heavy = 0.3 },
	{ name = "Rare", color = { 70, 160, 255 }, petScale = 1.18, heavy = 0.8 },
	{ name = "Epic", color = { 178, 92, 255 }, petScale = 1.3, heavy = 1.5 },
	{ name = "Legendary", color = { 255, 196, 40 }, petScale = 1.45, heavy = 2.5 },
	{ name = "Mythical", color = { 255, 70, 120 }, petScale = 1.6, heavy = 3.5 },
	{ name = "???", color = { 30, 20, 60 }, petScale = 1.8, heavy = 5 },
}

-- Egg types. Weight = how often it drops (higher = more common).
-- Value = coins you get when you drop it in your nest.
Config.Eggs = {
	{ name = "Rain", weight = 40, value = 10, color = { 135, 216, 255 }, accent = { 43, 130, 246 }, rarity = "Common" },
	{ name = "Snow", weight = 30, value = 10, color = { 255, 255, 255 }, accent = { 191, 230, 255 }, rarity = "Common" },
	{ name = "Fog", weight = 25, value = 14, color = { 206, 210, 224 }, accent = { 132, 140, 168 }, rarity = "Common" },
	{ name = "Sun", weight = 20, value = 25, color = { 255, 215, 90 }, accent = { 255, 138, 0 }, rarity = "Uncommon" },
	{ name = "Wind", weight = 14, value = 35, color = { 160, 240, 200 }, accent = { 36, 168, 128 }, rarity = "Uncommon" },
	{ name = "Thunder", weight = 10, value = 60, color = { 142, 92, 255 }, accent = { 255, 225, 77 }, rarity = "Rare" },
	{ name = "Hail", weight = 6, value = 90, color = { 196, 236, 255 }, accent = { 70, 140, 220 }, rarity = "Rare" },
	{ name = "Tornado", weight = 3, value = 160, color = { 150, 165, 175 }, accent = { 178, 92, 255 }, rarity = "Epic" },
	{ name = "Aurora", weight = 0.9, value = 400, color = { 70, 225, 190 }, accent = { 190, 110, 255 }, rarity = "Legendary" },
	{ name = "Eclipse", weight = 0.2, value = 1500, color = { 40, 30, 50 }, accent = { 255, 196, 40 }, rarity = "Mythical" },
	{ name = "Cosmic", weight = 0.03, value = 10000, color = { 25, 15, 55 }, accent = { 120, 220, 255 }, rarity = "???" },
}

-- Rainbow eggs only drop during the Rainbow event.
Config.EventEggs = {
	{ name = "Rainbow", weight = 1, value = 250, color = { 255, 120, 200 }, accent = { 255, 255, 255 }, rarity = "Mythical", event = true },
}

-- How eggs fall in the Storm Field.
-- Where eggs drop. Each area multiplies the egg weights by rarity, so the
-- far, risky places drop the rare eggs. Event eggs only fall on the field.
--   Gale Isles: 4 islands at the end of long bridges between player islands.
--   Storm's Edge: small rocks past each isle on narrow plank paths with no
--   rails, where wind gusts can push you off.
-- Egg areas open for new players as their Index grows (old saves have them
-- open already). The Index is kept through rebirth, so areas never re-lock.
Config.Unlocks = {
	{ key = "isles", zone = "Isle", entries = 5, name = "Gale Isles" },
	{ key = "edge", zone = "Edge", entries = 12, name = "Storm's Edge" },
}

Config.Zones = {
	Field = { Common = 1, Uncommon = 0.8, Rare = 0.2, Epic = 0.03, Legendary = 0, Mythical = 0, ["???"] = 0 },
	Isles = {
		Count = 4,
		Radius = 255, -- map centre to each isle centre
		Size = 22, -- half width of an isle
		MaxEggs = 4, -- per isle
		Interval = 6, -- seconds between drops on each isle
		Life = 50,
		Rarity = { Common = 0.15, Uncommon = 0.6, Rare = 1.4, Epic = 1.5, Legendary = 0.4, Mythical = 0.03, ["???"] = 0 },
	},
	Edge = {
		Radius = 352,
		Size = 8,
		PathWidth = 3.5,
		-- Only Epic and up: about 57% Epic, 34% Legendary, 8% Mythical and
		-- 0.3% "???". One egg per rock at a time, so a rare one never waits
		-- behind a common one.
		MaxEggs = 1, -- per rock
		Interval = 35,
		Life = 45,
		Rarity = { Common = 0, Uncommon = 0, Rare = 0, Epic = 1, Legendary = 2, Mythical = 2, ["???"] = 0.6 },
		GustEvery = { 4, 8 }, -- seconds between gusts on the plank path
		GustPush = 30, -- sideways push (studs/second)
	},
	MaxSlow = 0.5, -- heavy eggs slow you by at most this share of your walk speed
}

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
Config.StartNestSize = 3 -- eggs that can hatch at the same time
Config.BasePets = 8 -- pet spots on a new island (your best unequipped pets stand there)
Config.MaxPets = 16 -- pedestals built per island; Island upgrades unlock the extra ones

-- Pet inventory and equipping. Equipped pets follow you and give a bonus
-- by rarity: coins = extra coin share (0.05 = +5%), speed = extra walk speed,
-- carry = share of the stolen-egg slowdown taken away.
Config.Pets = {
	InventorySize = 60,
	EquipSlots = 3,
	PassExtraSlots = 2, -- from the "+2 Pet Slots" game pass
	ShinyBonus = 1.5, -- shiny pets give this much more coin bonus
	MaxCarry = 0.8,
	-- Pet stages (names and looks in PetCatalog). Merge `merge` copies of the
	-- same pet into one of the next stage, paying egg value x `fee` coins.
	-- rate = coins/s vs a stage-1 pet, bonus = equip bonus multiplier,
	-- scale = extra size on top of the rarity size.
	Stages = {
		{ name = "Baby", stars = 1, rate = 1, bonus = 1, scale = 1 },
		{ name = "Grown", stars = 2, rate = 4, bonus = 1.5, scale = 1.25, merge = 3, fee = 10 },
		{ name = "Grand", stars = 3, rate = 16, bonus = 2, scale = 1.6, merge = 3, fee = 60 },
	},
	Bonus = {
		Common = { coins = 0.02, speed = 0, carry = 0 },
		Uncommon = { coins = 0.04, speed = 0.5, carry = 0 },
		Rare = { coins = 0.07, speed = 1, carry = 0.05 },
		Epic = { coins = 0.12, speed = 1.5, carry = 0.1 },
		Legendary = { coins = 0.2, speed = 2, carry = 0.2 },
		Mythical = { coins = 0.35, speed = 3, carry = 0.3 },
		["???"] = { coins = 0.6, speed = 4, carry = 0.5 },
	},
}

-- Hatching: seconds to hatch, sped up by a matching cloud on your island.
-- PetRate = coins per second each hatched pet earns.
Config.Hatch = {
	Seconds = { Rain = 30, Snow = 35, Fog = 45, Sun = 70, Wind = 90, Thunder = 150, Hail = 180, Tornado = 240, Aurora = 360, Eclipse = 600, Cosmic = 900, Rainbow = 150 },
	MatchSpeed = 2, -- a matching cloud makes hatching this many times faster
	PetRate = { Rain = 1, Snow = 1, Fog = 2, Sun = 3, Wind = 5, Thunder = 8, Hail = 12, Tornado = 20, Aurora = 40, Eclipse = 90, Cosmic = 400, Rainbow = 25 },
	FullSellMultiplier = 2, -- island full of pets: a hatched egg sells for value x this
}

-- Shop prices. Upgrades cost Base x Growth^level.
Config.Shop = {
	Bag = { Base = 120, Growth = 1.75, MaxLevel = 10 },
	Nest = { Base = 300, Growth = 1.95, MaxLevel = 6 },
	Speed = { Base = 200, Growth = 1.7, MaxLevel = 8 }, -- faster walking
	Stamina = { Base = 150, Growth = 1.6, MaxLevel = 8 }, -- longer sprints
	-- Kept through rebirth:
	Island = { Base = 20000, Growth = 4, MaxLevel = 4, PetsPerTier = 2 }, -- +2 pet spots and a prettier island
	-- Lucky Charm: +1% shiny chance each level. Not sold for coins (coins can
	-- be bought with Robux, which would make it a paid luck boost). Earned
	-- with Weather Tokens instead; levels from before the update are kept.
	Luck = { MaxLevel = 5, Step = 0.01 },
	-- Reset by rebirth:
	Warm = { Base = 600, Growth = 1.9, MaxLevel = 5, Step = 0.1 }, -- nests hatch +10% faster each
	Clouds = { Rain = 150, Snow = 150, Fog = 250, Sun = 400, Wind = 700, Thunder = 1200, Hail = 2500, Tornado = 5000, Aurora = 9000 },
	CloudOrder = { "Rain", "Snow", "Fog", "Sun", "Wind", "Thunder", "Hail", "Tornado", "Aurora" },
}

-- Colours from the reference sheet (main = top puffs, shade = lower puffs).
Config.CloudColors = {
	Rain = { main = { 140, 167, 201 }, shade = { 94, 120, 158 } },
	Snow = { main = { 255, 255, 255 }, shade = { 230, 243, 255 } },
	Sun = { main = { 255, 247, 194 }, shade = { 255, 229, 122 } },
	Thunder = { main = { 106, 75, 168 }, shade = { 68, 47, 117 } },
	Fog = { main = { 222, 226, 236 }, shade = { 176, 182, 200 } },
	Wind = { main = { 200, 250, 225 }, shade = { 120, 210, 170 } },
	Hail = { main = { 220, 244, 255 }, shade = { 140, 190, 235 } },
	Aurora = { main = { 140, 245, 215 }, shade = { 170, 120, 250 } },
	Tornado = { main = { 190, 200, 210 }, shade = { 120, 130, 145 } },
}
Config.CloudSlotsPerIsland = 3

-- Stealing: take a hatching egg from someone's nest, carry it home slowed
-- and glowing. The owner tags you (touches you) to send it back.
Config.Steal = {
	HoldSeconds = 1.5, -- hold E this long to steal
	NormalSpeed = 16, -- Roblox default walk speed
	CarrySpeed = 12, -- walk speed while carrying a stolen egg
	RainSlowExtra = 3, -- a stolen rain egg rains on you: even slower
	ShieldSeconds = 45, -- after a theft, the victim's nest is safe this long
	ThiefCooldown = 20, -- seconds before the same thief can steal again
	TagDistance = 7, -- the owner touching the thief within this many studs tags them
}

-- Weather events: every few minutes the sky changes the rules for a while.
-- Add an event by adding a row; the server and HUD read this list.
Config.Events = {
	-- Fixed schedule from UTC time: every server shows the same countdown.
	-- Each slot starts with its event, then quiet time until the next slot.
	Slot = 240, -- seconds per slot (4 minutes)
	StudioSlot = 75, -- in Studio, slots are short so you can test them
	Cycle = { "Thunderstorm", "Snowfall", "Heatwave", "Rainbow Drop", "Thunderstorm", "Aurora Night" },
	ExtraRoom = 8, -- more eggs may lie on the field during an event
	TokenPerCatch = 1, -- every egg caught during an event gives this many Weather Tokens
	MaxCatchTokens = 30, -- at most this many per event
	List = {
		{
			name = "Thunderstorm",
			seconds = 60,
			color = { 142, 92, 255 },
			text = "Thunder eggs pour down! Dodge the lightning.",
			eggBoost = { Thunder = 8 }, -- weight multiplier for these eggs
			spawnSpeed = 1.5, -- eggs fall this much faster
			lightning = { Every = 2.5, Warn = 1.5, Radius = 8, NearPlayerChance = 0.6 },
			goal = { text = "Catch 3 Thunder eggs", action = "catch", eggs = { Thunder = true }, count = 3, tokens = 20 },
		},
		{
			name = "Snowfall",
			seconds = 60,
			color = { 117, 200, 243 },
			text = "Snow and Hail eggs everywhere, and they last longer!",
			eggBoost = { Snow = 6, Hail = 4 },
			lifeMult = 1.6, -- field eggs last this much longer
			goal = { text = "Catch 3 Snow or Hail eggs", action = "catch", eggs = { Snow = true, Hail = true }, count = 3, tokens = 20 },
		},
		{
			name = "Heatwave",
			seconds = 60,
			color = { 255, 138, 0 },
			text = "Nests hatch 2x faster! Snow eggs melt fast.",
			eggBoost = { Sun = 5 },
			hatchSpeed = 2, -- nest timers run this much faster
			melt = { egg = "Snow", seconds = 8 }, -- these field eggs vanish quickly
			goal = { text = "Drop 2 eggs in your nest", action = "nest", count = 2, tokens = 20 },
		},
		{
			name = "Rainbow Drop",
			seconds = 45,
			color = { 255, 120, 200 },
			text = "Rainbow eggs are falling! Grab one!",
			extraEggs = { Rainbow = 15 }, -- event eggs added with this weight
			maxEventEggs = 5, -- at most this many rainbow eggs per drop
			goal = { text = "Catch a Rainbow egg", action = "catch", eggs = { Rainbow = true }, count = 1, tokens = 25 },
		},
		{
			name = "Aurora Night",
			seconds = 60,
			color = { 110, 220, 200 },
			text = "Night falls. Aurora eggs land on the Gale Isles!",
			eggBoost = { Aurora = 8 }, -- Legendary: only falls on the isles and the edge
			night = true,
			goal = { text = "Catch an Epic or rarer egg", action = "catch", minRarity = "Epic", count = 1, tokens = 25 },
		},
	},
}

-- Come-back rewards: pets keep earning while you're away (capped), and a
-- daily gift calendar. Missing a day never resets it (next gift in the list).
Config.Comeback = {
	OfflineMaxHours = 4, -- pets earn for at most this long while you're away
	OfflineShare = 0.5, -- offline pets earn this share of their normal rate
	OfflineMinSeconds = 60, -- shorter breaks don't show a reward
	StudioNewDayEachJoin = true, -- in Studio, every join counts as the next day (to test streaks)
	-- 7-day calendar: claim one gift a day from the DAILY panel. Missing a
	-- day never resets it. Coin gifts pay at least `coins`, or
	-- `minutes` of your pets' earnings if that is more.
	Daily = {
		{ coins = 500, minutes = 10, label = "Coins" },
		{ spins = 1, label = "Free spin" },
		{ egg = "Hail", label = "Hail egg" },
		{ coins = 2000, minutes = 30, label = "Big coins" },
		{ boost = "coins2x", boostMinutes = 15, label = "2x coins 15m" },
		{ spins = 2, label = "2 spins" },
		{ egg = "Aurora", label = "Legendary egg" },
	},
}

-- Lucky spin: free only (never sold for Robux). One free spin every
-- FreeEvery seconds, plus spins from the daily calendar. weight = chance;
-- the panel shows each prize's odds.
Config.Spin = {
	FreeEvery = 8 * 3600,
	StudioFreeEvery = 20, -- quicker in Studio, for testing
	Prizes = {
		{ label = "Coins", coins = 200, minutes = 5, weight = 30, color = { 255, 214, 90 } },
		{ label = "Sun egg", egg = "Sun", weight = 20, color = { 255, 170, 90 } },
		{ label = "Big coins", coins = 1000, minutes = 20, weight = 16, color = { 255, 201, 60 } },
		{ label = "2x hatch", boost = "hatch2x", boostMinutes = 10, weight = 12, color = { 255, 150, 190 } },
		{ label = "Thunder egg", egg = "Thunder", weight = 10, color = { 142, 92, 255 } },
		{ label = "2x coins", boost = "coins2x", boostMinutes = 10, weight = 7, color = { 91, 227, 176 } },
		{ label = "Tornado egg", egg = "Tornado", weight = 4, color = { 150, 165, 175 } },
		{ label = "Aurora egg", egg = "Aurora", weight = 1, color = { 70, 225, 190 } },
	},
}

-- Collection: a hatched pet can be shiny (rare, earns more). The index
-- records every pet you've ever hatched; each entry boosts your coins forever.
-- Switches for the new systems, so a problem after release can be turned
-- off without rolling back (old code would drop merged pets).
Config.Features = {
	Merge = true,
}

Config.Collection = {
	ShinyChance = 0.02, -- 1 in 50 hatches
	StudioShinyChance = 0.25, -- in Studio, shinies are common so you can test them
	ShinyRate = 3, -- a shiny pet earns this many times more
	EntryBonus = 0.05, -- +5% coins per stage-1 index entry (normal or shiny)
	StageEntryBonus = 0.03, -- +3% per stage-2 or stage-3 entry
	-- Extra for finishing a set: Normal = every stage-1 pet, Shiny = every
	-- shiny stage-1 pet, AllNormal = every pet at every stage.
	SetBonus = { Normal = 0.25, Shiny = 0.5, AllNormal = 0.5 },
	FirstFind = { Normal = 5, Shiny = 20 }, -- one-time coins = egg value x this x stage rate
	-- Index milestones: every `Every` entries pays `Tokens` Weather Tokens once.
	Milestone = { Every = 6, Tokens = 50 },
}

-- Rebirth: give up coins, upgrades, clouds and pets for a permanent coin
-- multiplier. The index, streak and rebirth count are kept.
-- Weather Tokens: earned only (events, goals, Index milestones, rebirth).
-- Never sold for Robux, and no Robux item gives or speeds them up.
Config.Tokens = {
	Rebirth = 50, -- each rebirth pays this many
	Tutorial = 30, -- finishing the new-player guide
	LuckPrices = { 150, 250, 400, 600, 900 }, -- Lucky Charm level 1..5 (kept through rebirth)
	-- The running event's egg, straight into your nest. Price by rarity.
	EventEgg = { Thunderstorm = "Thunder", Snowfall = "Hail", Heatwave = "Sun", ["Rainbow Drop"] = "Rainbow", ["Aurora Night"] = "Aurora" },
	EggPrice = { Common = 60, Uncommon = 80, Rare = 100, Epic = 140, Legendary = 180, Mythical = 200 },
}

-- Daily and weekly goals (in the DAILY panel). Daily: 3 a day, the same for
-- everyone, picked from the pool by the date. Forgiving: finished goals you
-- forgot to claim are paid at the reset; nothing is lost for missing a day.
-- action: "catch" (with rarity / event / zone filters), "hatch", "merge",
-- "event" (took part in an event), "dailyAll" (finished all daily goals).
Config.Goals = {
	DailyCount = 3,
	AllDailyBonus = 15, -- tokens for finishing all 3
	Daily = {
		{ id = "catch25", text = "Catch 25 eggs", action = "catch", count = 25, tokens = 10, incomeMinutes = 10 },
		{ id = "hatch3", text = "Hatch 3 eggs", action = "hatch", count = 3, tokens = 10 },
		{ id = "rare3", text = "Catch 3 Rare or better eggs", action = "catch", minRarity = "Rare", count = 3, tokens = 15 },
		{ id = "event3", text = "Catch 3 eggs during an event", action = "catch", duringEvent = true, count = 3, tokens = 15 },
		{ id = "isle1", text = "Catch an egg on the Gale Isles", action = "catch", zone = "Isle", count = 1, tokens = 15 },
		{ id = "merge1", text = "Merge a pet", action = "merge", count = 1, tokens = 20 },
	},
	Weekly = {
		{ id = "catch300", text = "Catch 300 eggs", action = "catch", count = 300, tokens = 60 },
		{ id = "hatch30", text = "Hatch 30 eggs", action = "hatch", count = 30, tokens = 60 },
		{ id = "events8", text = "Take part in 8 events", action = "event", count = 8, tokens = 60 },
		{ id = "merge5", text = "Merge 5 pets", action = "merge", count = 5, tokens = 80 },
		{ id = "daily3", text = "Finish all daily goals on 3 days", action = "dailyAll", count = 3, tokens = 80 },
	},
}

Config.Rebirth = {
	Base = 150000, -- coins needed for the first rebirth (sim: ~1 h for a steady player)
	Growth = 3.5, -- each rebirth costs this many times more
	Boost = 0.5, -- each rebirth adds +0.5x coins (x1.5, x2, x2.5 ...)
}

-- Moving: walk speed grows with the Speed upgrade. Hold Shift (or the
-- phone Sprint button) to run faster while stamina lasts.
Config.Move = {
	WalkSpeed = 16,
	SpeedStep = 1.5, -- walk speed added per Speed level
	SprintMultiplier = 1.6, -- running = walk speed x this
	Stamina = 100, -- stamina at level 0
	StaminaStep = 25, -- stamina added per Stamina level
	Drain = 30, -- stamina used per second while running
	Regen = 22, -- stamina back per second while not running
	RegenDelay = 0.8, -- seconds after running before stamina comes back
}

-- UI icons: one image (assets/icons/atlas.png) holds every icon. Upload it
-- once to Roblox and paste its id here, e.g. "rbxassetid://1234567890".
-- Empty = the HUD uses plain coloured shapes instead.
Config.Icons = {
	Atlas = "rbxassetid://132123286992668",
}

-- Robux store. id = the Developer Product or Game Pass id from the Creator
-- Hub (Monetization). 0 = not set up yet: in Studio buying it just grants it
-- so you can test; in a live game it says "coming soon".
-- Never put luck, spins, eggs, tokens or any random reward in here: paid
-- random items need extra Roblox rules (tests/store.test.lua checks this).
Config.Store = {
	StudioFreeTest = true,
	-- Boosts last an hour and stack (buying again adds another hour).
	Boosts = {
		{ key = "coins2x", id = 0, robux = 79, name = "2x Coins", desc = "Double coins from everything for 1 hour (stacks)", minutes = 60, color = { 255, 201, 60 } },
		{ key = "hatch2x", id = 0, robux = 59, name = "2x Hatch Speed", desc = "Every nest hatches twice as fast for 1 hour (stacks)", minutes = 60, color = { 255, 150, 190 } },
	},
	Coins = {
		-- coins = this many minutes of your current income, but at least `min`.
		{ key = "sack", id = 0, robux = 99, name = "Coin Sack", minutes = 60, min = 50000 },
		{ key = "vault", id = 0, robux = 249, name = "Coin Vault", minutes = 240, min = 250000, tag = "BEST VALUE" },
		{ key = "treasury", id = 0, robux = 499, name = "Storm Treasury", minutes = 720, min = 1000000 },
	},
	-- Bundles: several things in one product. once = one per player.
	-- ends = unix time the offer leaves the store (limited items).
	Bundles = {
		{
			key = "starter", id = 0, robux = 149, once = true, name = "Starter Pack",
			desc = "1 hour 2x coins + 2x hatch, 2 hours of coins, +1 Island tier",
			boosts = { coins2x = 60, hatch2x = 60 }, coinMinutes = 120, coinMin = 60000, islandTier = 1,
			color = { 91, 227, 176 },
		},
		{
			key = "stormlord", id = 0, robux = 399, once = true, name = "Storm Lord Pack",
			desc = "A Shiny Rainbow Cube pet (earns x3) and 2 hours of 2x coins",
			pet = "Shiny Rainbow", boosts = { coins2x = 120 },
			ends = 1801440000, -- 1 Feb 2027 00:00 UTC
			color = { 170, 120, 250 },
		},
	},
	Passes = {
		{ key = "vip", id = 0, robux = 249, name = "VIP", desc = "x1.5 coins forever + gold VIP tag", coinMult = 1.5 },
		{ key = "slots", id = 0, robux = 199, name = "+2 Pet Slots", desc = "Equip 5 pets instead of 3" },
		{ key = "bag", id = 0, robux = 149, name = "Mega Bag", desc = "+5 bag space forever", bag = 5 },
		{ key = "turbo", id = 0, robux = 129, name = "Turbo Shoes", desc = "+6 walk speed and 2x stamina forever", walk = 6, stamina = 2 },
		{ key = "nest3", id = 0, robux = 149, name = "+3 Nest Slots", desc = "Hatch 3 more eggs at once forever", nest = 3 },
	},
}

-- Sounds and music (client). Ids are free Roblox library audio (APM Music,
-- Pro Sound Effects, Daily Sounds). Swap an id here to change a sound.
-- volume is per sound; pitch > 1 plays it higher and faster.
Config.Sound = {
	MusicVolume = 0.25,
	SfxVolume = 0.6,
	-- Only two songs, alternating (owner's choice, keep it this way):
	-- Morning Mood (Grieg, "Peer Gynt Suite No.1") and Classic Easter (AXS Music,
	-- the Grow a Garden theme). Ids from a fan list: check both play in Studio.
	Music = { 1846088038, 1836009208 },
	EventMusicDuck = 0.7, -- music volume share during weather events
	Sfx = {
		catch = { id = 106984966606682, volume = 0.6 }, -- cartoon pop
		coins = { id = 130378474223829, volume = 0.4, gap = 0.12 }, -- soft tick, at most one per 0.12 s
		drop = { id = 86074928120719, volume = 0.45 },
		crack = { id = 9113959343, volume = 0.5 },
		rare = { id = 1840076509, volume = 0.45 }, -- short sting
		merge = { id = 1840076509, volume = 0.35 }, -- soft chime (same family as rare; real pick in step E5)
		legendary = { id = 9047103106, volume = 0.5 },
		rebirth = { id = 1839982934, volume = 0.6 },
		purchase = { id = 9047214582, volume = 0.5 },
		thunder = { id = 91289467382888, volume = 0.5 },
		error = { id = 91501650514390, volume = 0.3 },
		click = { id = 122966251252708, volume = 0.5 }, -- UI tap
		open = { id = 111764646352235, volume = 0.45 }, -- UI toggle: panels open/close
		gust = { id = 119573908217733, volume = 0.45 },
		warn = { id = 80890994815283, volume = 0.35 },
	},
	Loops = {
		wind = { id = 9125742262, volume = 0.3 }, -- only out on Storm's Edge
	},
}

-- Player settings (the Settings panel). Saved per player; the server only
-- accepts these keys and values. effects "Auto" = pick from the device.
Config.Settings = {
	music = { kind = "bool", default = true },
	sfx = { kind = "bool", default = true },
	uiScale = { kind = "number", min = 0.8, max = 1.2, step = 0.05, default = 1 },
	effects = { kind = "choice", options = { "Auto", "Low", "Medium", "High" }, default = "Auto" },
	cameraShake = { kind = "bool", default = true },
	otherPets = { kind = "bool", default = true }, -- show other players' pets
	reducedMotion = { kind = "bool", default = false }, -- no flashes, slams or panel springs
	popups = { kind = "bool", default = true }, -- floating "+25" numbers
}
-- Screen layouts (HUD). One HUD, four arrangements picked from the screen
-- size in pixels: PhonePortrait (taller than wide), PhoneLandscape (short),
-- Tablet (squarish), Desktop. design = the size where scale is 1.
-- notice = extra size for toasts, banners and cards (smaller on phones).
-- MinTouch = smallest scale that keeps an 84 px tile >= 44 px to tap.
Config.Screen = {
	PhoneHeight = 600, -- landscape screens shorter than this are phones
	TabletRatio = 1.45, -- width / height below this is a tablet
	Modes = {
		Desktop = { design = { 1280, 760 }, min = 0.7, max = 1.15, notice = 1 },
		Tablet = { design = { 1180, 820 }, min = 0.65, max = 1.05, notice = 0.9 },
		PhoneLandscape = { design = { 1280, 700 }, min = 0.55, max = 0.8, notice = 0.72 },
		PhonePortrait = { design = { 700, 1280 }, min = 0.55, max = 0.8, notice = 0.72 },
	},
	MinTouch = 0.53,
}

-- How many particles each Effects level spawns (Auto keeps the old device guess).
Config.EffectsQuality = { Low = 0.35, Medium = 0.7, High = 1 }

-- Cinematic touches: a short fly-over when you join, and area titles.
Config.Cinematic = {
	IntroSeconds = 7, -- the join fly-over (any key or click skips it)
	IntroInStudio = true, -- set false to skip the intro while testing in Studio
	AreaTitles = true, -- "STORM FIELD" / "YOUR ISLAND" when you walk in
}

return Config
