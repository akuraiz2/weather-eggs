-- What gets saved, and how saved data turns back into a player's state.
-- Pure tables only, so tests can run outside Studio.
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)
local Collection = require(script.Parent.Collection)
local Pets = require(script.Parent.Pets)
local Settings = require(script.Parent.Settings)
local Goals = require(script.Parent.Goals)

local SaveShape = {}

-- Save versions. Adding a field with a default needs no new version
-- (ProfileStore's Reconcile fills it in). Bump VERSION only when old data
-- must be changed, and add a step to SaveShape.migrate.
--   1 = before the big update (no `version` field)
--   2 = pet stages, tokens, area unlocks, tutorial, settings
SaveShape.VERSION = 2
SaveShape.TUTORIAL_DONE = 100

SaveShape.TEMPLATE = {
	version = SaveShape.VERSION, -- new profiles start on the current version
	tokens = 0, -- Weather Tokens (earned only, never sold)
	indexMilestones = 0, -- Index milestones already paid
	goals = {}, -- daily / weekly goal progress (Goals.clean)
	unlocked = { isles = false, edge = false }, -- egg areas opened (kept through rebirth)
	tutorial = 0, -- last new-player guide step done (TUTORIAL_DONE = finished)
	showcase = "", -- pet id on the showcase pedestal ("" = none; reset with pets)
	settings = {}, -- the player's Settings panel choices
	coins = 0,
	bagLevel = 0,
	speedLevel = 0,
	staminaLevel = 0,
	warmLevel = 0,
	islandTier = 0, -- kept through rebirth
	luckLevel = 0, -- kept through rebirth
	bought = {}, -- one-per-player store bundles already bought
	nestLevel = 0,
	pets = {}, -- every pet owned (pet ids)
	equipped = {}, -- pet ids following you (a subset of pets)
	passes = {}, -- game passes owned (cached; the server re-checks on join)
	boosts = {}, -- store boosts: name -> unix time it ends
	receipts = {}, -- developer product purchase ids already granted
	clouds = {}, -- weather names
	nest = {}, -- { egg = name, ends = unix time it hatches }
	lastSeen = 0, -- unix time of the last save (for offline earnings)
	streak = 0, -- daily gift streak
	lastGiftDay = -1, -- UTC day number of the last daily gift
	spins = 0, -- extra lucky spins owned
	nextSpin = 0, -- unix time the free spin is ready
	index = {}, -- pet ids ever hatched (kept through rebirth)
	rebirths = 0,
}

local function clampInt(n, lo, hi)
	if type(n) ~= "number" or n ~= n then
		return lo
	end
	return math.clamp and math.clamp(math.floor(n), lo, hi) or math.max(lo, math.min(hi, math.floor(n)))
end

-- Bring an old save up to date, in place, before anything else reads it.
-- Safe to run more than once. Returns:
--   "new"      a fresh profile (never played)
--   "migrated" an old save was updated
--   "current"  already up to date
--   "newer"    made by a newer game version: don't touch it or write it
function SaveShape.migrate(data)
	if type(data) ~= "table" then
		return "new"
	end
	local v = data.version
	if type(v) ~= "number" then
		if (tonumber(data.lastSeen) or 0) <= 0 then
			data.version = SaveShape.VERSION -- never played: nothing to move
			return "new"
		end
		v = 1 -- every v1 save has lastSeen (the server writes it each second)
	end
	if v > SaveShape.VERSION then
		return "newer"
	end
	if v == SaveShape.VERSION then
		return "current"
	end
	if v < 2 then
		-- v1 -> v2. Pet ids stay as they are: today's ids ("Rain",
		-- "Shiny Rain") are the stage-1 pets. Players from before the update
		-- keep every egg area open and skip the new-player guide.
		data.unlocked = { isles = true, edge = true }
		local played = (type(data.pets) == "table" and #data.pets > 0)
			or (tonumber(data.coins) or 0) > 0
			or (tonumber(data.rebirths) or 0) > 0
		data.tutorial = played and SaveShape.TUTORIAL_DONE or 0
		if type(data.tokens) ~= "number" then
			data.tokens = 0
		end
	end
	data.version = SaveShape.VERSION
	return "migrated"
end

local function knownEgg(name)
	return type(name) == "string" and Eggs.byName(name) ~= nil
end

-- Saved data -> the fields a player's state needs. Bad or old values are
-- cleaned, so a broken save can't crash the game or give free stuff.
function SaveShape.toPlayer(saved)
	saved = type(saved) == "table" and saved or {}
	local bagLevel = clampInt(saved.bagLevel, 0, Config.Shop.Bag.MaxLevel)
	local nestLevel = clampInt(saved.nestLevel, 0, Config.Shop.Nest.MaxLevel)
	local nestSize = Config.StartNestSize + nestLevel
	local nestRoom = nestSize + ((type(saved.passes) == "table" and saved.passes.nest3 == true) and 3 or 0)

	local pets = {}
	for _, name in ipairs(type(saved.pets) == "table" and saved.pets or {}) do
		if Collection.isPet(name) and #pets < Config.Pets.InventorySize then
			table.insert(pets, name)
		end
	end

	local clouds = {}
	for _, weather in ipairs(type(saved.clouds) == "table" and saved.clouds or {}) do
		if Config.Shop.Clouds[weather] and #clouds < Config.CloudSlotsPerIsland then
			local dup = false
			for _, c in ipairs(clouds) do
				if c == weather then
					dup = true
				end
			end
			if not dup then
				table.insert(clouds, weather)
			end
		end
	end

	local nest = {}
	for _, slot in ipairs(type(saved.nest) == "table" and saved.nest or {}) do
		if type(slot) == "table" and knownEgg(slot.egg) and type(slot.ends) == "number" and #nest < nestRoom then
			table.insert(nest, { egg = slot.egg, ends = slot.ends })
		end
	end

	local index = {}
	for _, id in ipairs(type(saved.index) == "table" and saved.index or {}) do
		if Collection.isPet(id) and not Collection.has(index, id) then
			table.insert(index, id)
		end
	end
	for _, id in ipairs(pets) do -- pets from before the index existed
		if not Collection.has(index, id) then
			table.insert(index, id)
		end
	end

	local equipped = {}
	for _, id in ipairs(type(saved.equipped) == "table" and saved.equipped or {}) do
		if type(id) == "string" then
			table.insert(equipped, id)
		end
	end
	local boosts = {}
	if type(saved.boosts) == "table" then
		for name, ends in pairs(saved.boosts) do
			if type(name) == "string" and type(ends) == "number" and ends == ends then
				boosts[name] = ends
			end
		end
	end
	local receipts = {}
	for _, id in ipairs(type(saved.receipts) == "table" and saved.receipts or {}) do
		if type(id) == "string" and #receipts < 200 then
			table.insert(receipts, id)
		end
	end
	local passes = {}
	if type(saved.passes) == "table" then
		for name, owned in pairs(saved.passes) do
			if type(name) == "string" and owned == true then
				passes[name] = true
			end
		end
	end
	local bought = {}
	if type(saved.bought) == "table" then
		for k, v in pairs(saved.bought) do
			if type(k) == "string" and v == true then
				bought[k] = true
			end
		end
	end
	local unlocked = type(saved.unlocked) == "table" and saved.unlocked or {}
	local result = {
		-- A save from a newer game version is used but never written back.
		readOnly = type(saved.version) == "number" and saved.version > SaveShape.VERSION,
		tokens = clampInt(saved.tokens, 0, 1e9),
		indexMilestones = clampInt(saved.indexMilestones, 0, 1000),
		goals = Goals.clean(saved.goals),
		unlocked = { isles = unlocked.isles == true, edge = unlocked.edge == true },
		tutorial = clampInt(saved.tutorial, 0, SaveShape.TUTORIAL_DONE),
		showcase = type(saved.showcase) == "string" and #saved.showcase <= 40 and saved.showcase or "",
		settings = Settings.clean(saved.settings),
		equipped = equipped,
		passes = passes,
		boosts = boosts,
		receipts = receipts,
		index = index,
		rebirths = clampInt(saved.rebirths, 0, 1000),
		coins = math.max(0, math.floor(type(saved.coins) == "number" and saved.coins == saved.coins and saved.coins or 0)),
		bagLevel = bagLevel,
		speedLevel = clampInt(saved.speedLevel, 0, Config.Shop.Speed.MaxLevel),
		staminaLevel = clampInt(saved.staminaLevel, 0, Config.Shop.Stamina.MaxLevel),
		warmLevel = clampInt(saved.warmLevel, 0, Config.Shop.Warm.MaxLevel),
		islandTier = clampInt(saved.islandTier, 0, Config.Shop.Island.MaxLevel),
		luckLevel = clampInt(saved.luckLevel, 0, Config.Shop.Luck.MaxLevel),
		bought = bought,
		bagSize = Config.StartBagSize + bagLevel,
		nestLevel = nestLevel,
		nestSize = nestSize,
		pets = pets,
		clouds = clouds,
		nest = nest,
		lastSeen = type(saved.lastSeen) == "number" and saved.lastSeen == saved.lastSeen and saved.lastSeen or 0,
		streak = clampInt(saved.streak, 0, 100000),
		lastGiftDay = type(saved.lastGiftDay) == "number" and math.floor(saved.lastGiftDay) or -1,
		spins = clampInt(saved.spins, 0, 1000),
		nextSpin = type(saved.nextSpin) == "number" and saved.nextSpin == saved.nextSpin and saved.nextSpin or 0,
	}
	Pets.fix(result) -- drop equipped pets you don't own
	return result
end

-- Player state -> the save table (written in place, as ProfileStore expects).
function SaveShape.write(d, target)
	if d.readOnly then
		return -- never overwrite a save from a newer game version
	end
	target.version = SaveShape.VERSION
	target.tokens = d.tokens or 0
	target.indexMilestones = d.indexMilestones or 0
	target.goals = Goals.clean(d.goals)
	target.unlocked = { isles = (d.unlocked and d.unlocked.isles) == true, edge = (d.unlocked and d.unlocked.edge) == true }
	target.tutorial = d.tutorial or 0
	target.showcase = d.showcase or ""
	target.settings = Settings.clean(d.settings)
	target.coins = d.coins
	target.bagLevel = d.bagLevel
	target.speedLevel = d.speedLevel or 0
	target.staminaLevel = d.staminaLevel or 0
	target.warmLevel = d.warmLevel or 0
	target.islandTier = d.islandTier or 0
	target.luckLevel = d.luckLevel or 0
	local bought = {}
	for k, v in pairs(d.bought or {}) do
		if v and not (d.testGrants or {})[k] then
			bought[k] = true
		end
	end
	target.bought = bought
	target.nestLevel = d.nestLevel
	local pets, clouds, nest = {}, {}, {}
	for i, v in ipairs(d.pets) do
		pets[i] = v
	end
	for i, v in ipairs(d.clouds) do
		clouds[i] = v
	end
	for i, s in ipairs(d.nest) do
		nest[i] = { egg = s.egg, ends = s.ends }
	end
	target.pets = pets
	local equipped, receipts, boosts, passes = {}, {}, {}, {}
	for i, v in ipairs(d.equipped or {}) do
		equipped[i] = v
	end
	for i, v in ipairs(d.receipts or {}) do
		receipts[i] = v
	end
	-- Free Studio test grants (d.testGrants) are never saved: Studio uses the
	-- real data store, so they would otherwise leak into real saves.
	local test = d.testGrants or {}
	for k, v in pairs(d.boosts or {}) do
		if not test[k] then
			boosts[k] = v
		end
	end
	for k, v in pairs(d.passes or {}) do
		if not test[k] then
			passes[k] = v
		end
	end
	target.equipped = equipped
	target.receipts = receipts
	target.boosts = boosts
	target.passes = passes
	target.clouds = clouds
	target.nest = nest
	local index = {}
	for i, v in ipairs(d.index or {}) do
		index[i] = v
	end
	target.index = index
	target.rebirths = d.rebirths or 0
	target.lastSeen = d.lastSeen or 0
	target.streak = d.streak or 0
	target.lastGiftDay = d.lastGiftDay or -1
	target.spins = d.spins or 0
	target.nextSpin = d.nextSpin or 0
end

return SaveShape
