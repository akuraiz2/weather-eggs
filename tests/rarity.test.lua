-- Checks the rarity ladder: order, every egg has a real tier, odds add up.
local Config = require("Config")
local Rarity = require("Rarity")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

check("seven tiers", #Config.Rarities == 7)
check("common is lowest", Rarity.rank("Common") == 1)
check("??? is highest", Rarity.rank("???") == 7)
check("legendary beats epic", Rarity.atLeast("Legendary", "Epic") and not Rarity.atLeast("Epic", "Legendary"))
for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
	for _, egg in ipairs(list) do
		check(egg.name .. " has a known tier", Rarity.info(egg.rarity).name == egg.rarity)
	end
end
check("every tier but the event-only ones has an egg", (function()
	for _, r in ipairs(Config.Rarities) do
		local found = false
		for _, egg in ipairs(Config.Eggs) do
			if egg.rarity == r.name then
				found = true
			end
		end
		if not found then
			return false
		end
	end
	return true
end)())
check("shiny name keeps its tier", Rarity.ofEgg("Shiny Thunder") == "Rare")
local total = 0
for _, o in ipairs(Rarity.odds(Config.Eggs)) do
	total += o.percent
end
check("odds add up to 100", math.abs(total - 100) < 1e-6)

if failures > 0 then
	error(failures .. " rarity check(s) failed")
end
