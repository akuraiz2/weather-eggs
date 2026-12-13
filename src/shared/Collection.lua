-- Pure collection rules: shiny pets and the pet index.
-- A pet id is an egg name ("Thunder") or "Shiny " + egg name ("Shiny Thunder").
local Config = require(script.Parent.Config)
local Eggs = require(script.Parent.Eggs)

local Collection = {}
local C = Config.Collection
local PREFIX = "Shiny "

-- Pet id -> egg name, isShiny.
function Collection.parse(id)
	if type(id) ~= "string" then
		return nil, false
	end
	if string.sub(id, 1, #PREFIX) == PREFIX then
		return string.sub(id, #PREFIX + 1), true
	end
	return id, false
end

function Collection.id(eggName, shiny)
	return shiny and (PREFIX .. eggName) or eggName
end

-- True if id names a real pet (normal or shiny).
function Collection.isPet(id)
	local name = Collection.parse(id)
	return name ~= nil and Eggs.byName(name) ~= nil
end

-- Every index entry in display order: normal set, then shiny set.
function Collection.entries()
	local list = {}
	for _, shiny in ipairs({ false, true }) do
		for _, egg in ipairs(Config.Eggs) do
			table.insert(list, Collection.id(egg.name, shiny))
		end
		for _, egg in ipairs(Config.EventEggs) do
			table.insert(list, Collection.id(egg.name, shiny))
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

-- Numbers for the index: found, total, and whether each set is complete.
function Collection.progress(index)
	local found, total = 0, 0
	local normalDone, shinyDone = true, true
	for _, id in ipairs(Collection.entries()) do
		total += 1
		local _, shiny = Collection.parse(id)
		if has(index, id) then
			found += 1
		elseif shiny then
			shinyDone = false
		else
			normalDone = false
		end
	end
	return found, total, normalDone, shinyDone
end

-- Coin multiplier from the index (1 = no bonus).
function Collection.multiplier(index)
	local found, _, normalDone, shinyDone = Collection.progress(index)
	local bonus = found * C.EntryBonus
	if normalDone then
		bonus += C.SetBonus.Normal
	end
	if shinyDone then
		bonus += C.SetBonus.Shiny
	end
	return 1 + bonus
end

-- Add a pet to the index. Returns the one-time coin reward, or 0 if already found.
function Collection.discover(index, id)
	if has(index, id) or not Collection.isPet(id) then
		return 0
	end
	table.insert(index, id)
	local name, shiny = Collection.parse(id)
	local egg = Eggs.byName(name)
	return (egg and egg.value or 0) * (shiny and C.FirstFind.Shiny or C.FirstFind.Normal)
end

return Collection
