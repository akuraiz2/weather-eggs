-- New-player guide steps.
local Config = require("Config")
local Tutorial = require("Tutorial")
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

check("same 'done' number as the save", Tutorial.DONE == SaveShape.TUTORIAL_DONE)
local d = { tutorial = 0, tokens = 0 }
check("starts at catch", Tutorial.current(d).action == "catch")
check("wrong action does nothing", Tutorial.advance(d, "hatch") == nil and d.tutorial == 0)
check("catch moves on", Tutorial.advance(d, "catch") == "step" and Tutorial.current(d).action == "nest")
for _, a in ipairs({ "nest", "hatch", "equip", "index" }) do
	Tutorial.advance(d, a)
end
check("last step is merge", Tutorial.current(d).action == "merge")
check("merge finishes the guide", Tutorial.advance(d, "merge") == "done" and Tutorial.current(d) == nil)
check("finishing pays tokens once", d.tokens == Config.Tokens.Tutorial and Tutorial.advance(d, "merge") == nil)
local s = { tutorial = 2 }
Tutorial.skip(s)
check("skip ends the guide", Tutorial.current(s) == nil)

if failures > 0 then
	error(failures .. " test(s) failed")
end
