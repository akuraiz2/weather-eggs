-- Drops eggs. The storm cloud rains common eggs on the Storm Field; the far
-- Gale Isles and Storm's Edge rocks get their own slower drops, weighted
-- towards rare eggs (Config.Zones). The current weather event changes which
-- eggs fall and how fast.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Events = require(Shared.Events)
local Layout = require(Shared.Layout)
local Field = require(script.Parent.Field)
local WeatherEvents = require(script.Parent.WeatherEvents)

local rng = Random.new()
local Z = Config.Zones

local function pick(mults, isField)
	local event = WeatherEvents.current()
	local list = Eggs.zoneList(Events.eggList(event, WeatherEvents.state.eventDrops), mults, isField)
	if #list == 0 then
		return nil
	end
	local eggType = Eggs.pick(rng:NextNumber(), list)
	if eggType.event then
		WeatherEvents.state.eventDrops += 1
	end
	return eggType
end

local function dropOnField()
	local eggType = pick(Z.Field, true)
	if eggType then
		local p = Eggs.fieldPoint(rng:NextNumber(), rng:NextNumber())
		Field.drop(eggType, p.x, p.z, nil, nil, Events.eggLife(WeatherEvents.current(), eggType.name), "Field")
	end
end

-- A far area: eggs fall out of the sky (no storm cloud there), a bit slower.
local function zoneLoop(zone, centre, size, settings)
	local facing = -math.atan2(centre.z, centre.x)
	task.wait(rng:NextNumber(0, settings.Interval))
	while true do
		if Field.count(zone) < settings.MaxEggs then
			local eggType = pick(settings.Rarity, false)
			if eggType then
				local p = Eggs.squarePoint(rng:NextNumber(), rng:NextNumber(), centre, size, facing, size > 10 and 4 or 2.5)
				Field.drop(eggType, p.x, p.z, Field.top + 70, 2.2, settings.Life, zone)
			end
		end
		task.wait(settings.Interval * rng:NextNumber(0.8, 1.2))
	end
end

for k = 1, Z.Isles.Count do
	task.spawn(zoneLoop, "Isle" .. k, Layout.isleCenter(k), Z.Isles.Size, Z.Isles)
	task.spawn(zoneLoop, "Edge" .. k, Layout.edgeCenter(k), Z.Edge.Size, Z.Edge)
end

while true do
	local room = Config.Field.MaxEggs + (WeatherEvents.current() and Config.Events.ExtraRoom or 0)
	if Field.count("Field") < room then
		dropOnField()
	end
	task.wait(Events.spawnInterval(WeatherEvents.current()))
end
