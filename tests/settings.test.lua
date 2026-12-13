-- Settings panel choices: defaults, checks, and saving.
local Config = require("Config")
local Settings = require("Settings")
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

local s = Settings.clean(nil)
for key, spec in pairs(Config.Settings) do
	check(key .. " has its default", s[key] == spec.default)
end
check("music can be turned off", Settings.set(s, "music", false) and s.music == false)
check("a bool setting rejects text", not Settings.set(s, "sfx", "off") and s.sfx == true)
check("unknown keys are rejected", not Settings.set(s, "coins", 1e9) and s.coins == nil)
check("ui scale snaps to the slider steps", Settings.set(s, "uiScale", 1.07) and s.uiScale == 1.05)
check("ui scale out of range is rejected", not Settings.set(s, "uiScale", 3) and s.uiScale == 1.05)
check("NaN ui scale is rejected", not Settings.set(s, "uiScale", 0 / 0))
check("effects accepts a listed level", Settings.set(s, "effects", "Low") and s.effects == "Low")
check("effects rejects other text", not Settings.set(s, "effects", "Ultra") and s.effects == "Low")

local junk = Settings.clean({ music = "yes", uiScale = 99, effects = 5, otherPets = false, hacker = true })
check("junk values fall back to defaults", junk.music == true and junk.uiScale == 1 and junk.effects == "Auto")
check("good values are kept", junk.otherPets == false)
check("unknown keys are dropped", junk.hacker == nil)

local d = SaveShape.toPlayer({ version = 2, settings = { music = false, uiScale = 0.9 } })
local saved = {}
SaveShape.write(d, saved)
local back = SaveShape.toPlayer(saved)
check("settings save and load", back.settings.music == false and back.settings.uiScale == 0.9 and back.settings.sfx == true)
check("old saves get default settings", SaveShape.toPlayer({}).settings.cameraShake == true)

if failures > 0 then
	error(failures .. " test(s) failed")
end
