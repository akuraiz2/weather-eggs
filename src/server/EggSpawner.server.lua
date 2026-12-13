-- Drops eggs from the storm cloud onto the Storm Field. The current
-- weather event changes which eggs fall and how fast.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Events = require(Shared.Events)
local Field = require(script.Parent.Field)
local WeatherEvents = require(script.Parent.WeatherEvents)

local rng = Random.new()

local function dropEgg()
	local event = WeatherEvents.current()
	local eggType = Eggs.pick(rng:NextNumber(), Events.eggList(event, WeatherEvents.state.eventDrops))
	if eggType.rarity == "Event" then
		WeatherEvents.state.eventDrops += 1
	end
	local p = Eggs.fieldPoint(rng:NextNumber(), rng:NextNumber())
	Field.drop(eggType, p.x, p.z, nil, nil, Events.eggLife(event, eggType.name))
end

while true do
	local room = Config.Field.MaxEggs + (WeatherEvents.current() and Config.Events.ExtraRoom or 0)
	if Field.count() < room then
		dropEgg()
	end
	task.wait(Events.spawnInterval(WeatherEvents.current()))
end
