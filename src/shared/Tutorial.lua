-- Pure rules for the new-player guide: catch → nest → hatch → equip →
-- index → merge, one step at a time. d.tutorial = steps done
-- (SaveShape.TUTORIAL_DONE = finished or skipped). No Roblox services.
local Config = require(script.Parent.Config)

local Tutorial = {}
Tutorial.DONE = 100

-- action = what finishes the step (an Activity action or "index").
-- target = where the glowing line points ("field" / "nest"), key = which
-- side button gets a dot.
Tutorial.Steps = {
	{ action = "catch", text = "Go to the Storm Field and catch a falling egg (E)", target = "field" },
	{ action = "nest", text = "Take your eggs home: press E at your nest", target = "nest" },
	{ action = "hatch", text = "Your eggs are hatching! Catch more while you wait" },
	{ action = "equip", text = "Open PETS (P) and tap a pet to take it with you", key = "PetsButton" },
	{ action = "index", text = "Open your INDEX (I): every new pet adds coins forever", key = "IndexButton" },
	{ action = "merge", text = "Hatch 3 of the same pet, then MERGE them in PETS (P)", key = "PetsButton" },
}

-- The current step (table) or nil when finished.
function Tutorial.current(d)
	local done = d.tutorial or 0
	if done >= Tutorial.DONE then
		return nil
	end
	return Tutorial.Steps[done + 1]
end

-- Count an action. Returns "step" (moved on), "done" (finished the guide) or nil.
function Tutorial.advance(d, action)
	local step = Tutorial.current(d)
	if not step or step.action ~= action then
		return nil
	end
	d.tutorial = (d.tutorial or 0) + 1
	if d.tutorial >= #Tutorial.Steps then
		d.tutorial = Tutorial.DONE
		d.tokens = (d.tokens or 0) + Config.Tokens.Tutorial
		return "done"
	end
	return "step"
end

function Tutorial.skip(d)
	d.tutorial = Tutorial.DONE
end

return Tutorial
