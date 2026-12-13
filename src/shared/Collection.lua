-- Pure collection rules: shiny pets, pet stages and the pet index.
-- A pet id is the egg name, "#2"/"#3" for later stages, and "Shiny " in
-- front for shinies ("Thunder", "Shiny Thunder", "Thunder#2"). See PetCatalog.
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)
local PetCatalog = require(script.Parent.PetCatalog)

local Collection = {}
local C = Config.Collection

-- Pet id -> egg name, isShiny, stage.
function Collection.parse(id)
	return PetCatalog.parse(id)
end

function Collection.id(eggName, shiny, stage)
	return PetCatalog.id(eggName, shiny, stage)
end

-- Stage info from Config.Pets.Stages for an id (stage 1 for junk).
function Collection.stage(id)
	local _, _, stage = PetCatalog.parse(id)
	return Config.Pets.Stages[stage] or Config.Pets.Stages[1], stage
end

-- True if id names a real pet (any stage, normal or shiny).
function Collection.isPet(id)
	local name = PetCatalog.parse(id)
	return name ~= nil and Eggs.byName(name) ~= nil
end

local function families()
	local list = {}
	for _, egg in ipairs(Config.Eggs) do
		table.insert(list, egg)
	end
	for _, egg in ipairs(Config.EventEggs) do
		table.insert(list, egg)
	end
	return list
end

-- Every index entry in display order: the normal pets (each family's
-- stages 1, 2, 3), then the same again as shinies.
function Collection.entries()
	local list = {}
	for _, shiny in ipairs({ false, true }) do
		for _, egg in ipairs(families()) do
			for stage = 1, #Config.Pets.Stages do
				table.insert(list, PetCatalog.id(egg.name, shiny, stage))
			end
		end
	end
	return list
end

-- Is this hatch shiny? roll is in [0, 1). bonus = extra chance (Lucky Charm).
function Collection.rollShiny(roll, studio, bonus)
	return roll < (studio and C.StudioShinyChance or C.ShinyChance) + (bonus or 0)
end

local function has(index, id)
	for _, v in ipairs(index) do
		if v == id then
			return true
		end
	end
	return false
end
Collection.has = has

-- Numbers for the index: found, total, and which sets are complete.
--   babyDone   every normal stage-1 pet (the "full set" from before the update)
--   shinyDone  every shiny stage-1 pet
--   allDone    every normal pet at every stage
-- Index milestones: how many are reached, and the next one.
-- Returns reached, nextAt (entries needed for the next one, nil at the end).
function Collection.milestones(index)
	local found, total = Collection.progress(index)
	local every = C.Milestone.Every
	local reached = math.floor(found / every)
	local nextAt = (reached + 1) * every
	return reached, nextAt <= total and nextAt or nil
end

-- Pay any milestones reached but not yet paid (d.indexMilestones counts the
-- paid ones; it is raised before the tokens are added). Returns tokens paid.
function Collection.payMilestones(d)
	local reached = Collection.milestones(d.index or {})
	local paid = d.indexMilestones or 0
	if reached <= paid then
		return 0
	end
	d.indexMilestones = reached
	local tokens = (reached - paid) * C.Milestone.Tokens
	d.tokens = (d.tokens or 0) + tokens
	return tokens
end

-- Area unlocks: open any area the Index count has reached. Returns the
-- list of newly opened areas (Config.Unlocks rows).
function Collection.unlockAreas(d)
	d.unlocked = d.unlocked or {}
	local found = Collection.progress(d.index or {})
	local opened = {}
	for _, u in ipairs(Config.Unlocks) do
		if not d.unlocked[u.key] and found >= u.entries then
			d.unlocked[u.key] = true
			table.insert(opened, u)
		end
	end
	return opened
end

-- Can this player catch eggs in this zone ("Field", "Isle2", "Edge3")?
-- Returns ok, the locking Config.Unlocks row.
function Collection.zoneOpen(d, zone)
	for _, u in ipairs(Config.Unlocks) do
		if string.sub(zone or "", 1, #u.zone) == u.zone then
			return (d.unlocked or {})[u.key] == true, u
		end
	end
	return true, nil
end

function Collection.progress(index)
	local found, total = 0, 0
	local babyDone, shinyDone, allDone = true, true, true
	for _, id in ipairs(Collection.entries()) do
		total += 1
		local _, shiny, stage = PetCatalog.parse(id)
		if has(index, id) then
			found += 1
		else
			if not shiny then
				allDone = false
				if stage == 1 then
					babyDone = false
				end
			elseif stage == 1 then
				shinyDone = false
			end
		end
	end
	return found, total, babyDone, shinyDone, allDone
end

-- The coin bonus one entry gives (0.05 = +5%).
function Collection.entryBonus(id)
	local _, _, stage = PetCatalog.parse(id)
	return stage == 1 and C.EntryBonus or C.StageEntryBonus
end

-- Coin multiplier from the index (1 = no bonus).
function Collection.multiplier(index)
	local bonus = 0
	for _, id in ipairs(index) do
		if Collection.isPet(id) then
			bonus += Collection.entryBonus(id)
		end
	end
	local _, _, babyDone, shinyDone, allDone = Collection.progress(index)
	if babyDone then
		bonus += C.SetBonus.Normal
	end
	if shinyDone then
		bonus += C.SetBonus.Shiny
	end
	if allDone then
		bonus += C.SetBonus.AllNormal
	end
	return 1 + bonus
end

-- Add a pet to the index. Returns the one-time coin reward, or 0 if already found.
function Collection.discover(index, id)
	if has(index, id) or not Collection.isPet(id) then
		return 0
	end
	table.insert(index, id)
	local name, shiny = PetCatalog.parse(id)
	local egg = Eggs.byName(name)
	local stage = Collection.stage(id)
	return (egg and egg.value or 0) * (shiny and C.FirstFind.Shiny or C.FirstFind.Normal) * stage.rate
end

return Collection
