-- Checks that saves load back correctly and that broken saves are cleaned.
local Config = require("Config")
local SaveShape = require("SaveShape")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

-- A new player gets the starting values.
local fresh = SaveShape.toPlayer(SaveShape.TEMPLATE)
check("new player starts with 0 coins", fresh.coins == 0)
check("new player has the starting bag", fresh.bagSize == Config.StartBagSize)
check("new player has the starting nest", fresh.nestSize == Config.StartNestSize)
check("a missing save behaves like a new player", SaveShape.toPlayer(nil).coins == 0)

-- Save then load gives the same progress back.
local d = {
	coins = 1234,
	bagLevel = 2,
	nestLevel = 1,
	pets = { "Rain", "Thunder" },
	clouds = { "Sun" },
	nest = { { egg = "Sun", ends = 1800000000 } },
}
local saved = {}
SaveShape.write(d, saved)
local back = SaveShape.toPlayer(saved)
check("coins come back", back.coins == 1234)
check("bag upgrades come back", back.bagLevel == 2 and back.bagSize == Config.StartBagSize + 2)
check("nest upgrades come back", back.nestSize == Config.StartNestSize + 1)
check("pets come back", #back.pets == 2 and back.pets[2] == "Thunder")
check("clouds come back", back.clouds[1] == "Sun")
check("hatching eggs keep their timer", back.nest[1].egg == "Sun" and back.nest[1].ends == 1800000000)
check("the save is a copy, not the live list", saved.pets ~= d.pets)

-- Broken or cheated saves are cleaned.
local bad = SaveShape.toPlayer({
	coins = -50,
	bagLevel = 999,
	nestLevel = "lots",
	pets = { "Rain", "Dragon", "Rain", "Rain", "Rain", "Rain", "Rain", "Rain", "Rain", "Rain" },
	clouds = { "Rain", "Rain", "Lava", "Snow", "Sun", "Thunder" },
	nest = { { egg = "Rain", ends = "soon" }, { egg = "Rain", ends = 5 } },
})
check("negative coins become 0", bad.coins == 0)
check("bag level is capped", bad.bagLevel == Config.Shop.Bag.MaxLevel)
check("a junk nest level becomes 0", bad.nestLevel == 0)
check("unknown pets are dropped and pets are capped", #bad.pets == Config.MaxPets)
check("duplicate and unknown clouds are dropped", #bad.clouds == 3 and bad.clouds[1] == "Rain" and bad.clouds[2] == "Snow")
check("nest slots with bad timers are dropped", #bad.nest == 1)

if failures > 0 then
	error(failures .. " test(s) failed")
end
