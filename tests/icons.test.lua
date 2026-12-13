-- Checks the icon atlas map: every egg and pet has an icon.
local Config = require("Config")
local Icons = require("Icons")
local fails = 0
local function check(name, cond)
	print((cond and "ok   " or "FAIL ") .. name)
	if not cond then
		fails += 1
	end
end
for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
	for _, egg in ipairs(list) do
		check("egg icon " .. egg.name, Icons.has(Icons.forEgg(egg.name)))
		check("pet icon " .. egg.name, Icons.has(Icons.forPet(egg.name)))
	end
end
for _, w in ipairs(Config.Shop.CloudOrder) do
	check("cloud icon " .. w, Icons.has("cloud_" .. string.lower(w)))
end
check("no atlas = no icon", Config.Icons.Atlas ~= "" or Icons.make("coin") == nil)
assert(fails == 0, fails .. " icon check(s) failed")
