-- Screen layouts for real device sizes (Roblox viewport pixels).
local ScreenLayout = require("ScreenLayout")
local Config = require("Config")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local cases = {
	{ "1080p PC", 1920, 1020, "Desktop" },
	{ "laptop", 1366, 705, "Desktop" },
	{ "iPad 4:3", 1024, 768, "Tablet" },
	{ "iPad Air", 1180, 820, "Tablet" },
	{ "phone landscape", 844, 390, "PhoneLandscape" },
	{ "small phone landscape", 667, 375, "PhoneLandscape" },
	{ "phone portrait", 390, 844, "PhonePortrait" },
}
for _, c in ipairs(cases) do
	local mode = ScreenLayout.mode(c[2], c[3])
	check(c[1] .. " is " .. c[4], mode == c[4])
	local s = ScreenLayout.scale(c[2], c[3], 1)
	check(c[1] .. ": a side tile stays tappable (>= 44 px)", 84 * s >= 44)
	check(c[1] .. ": even at 80% UI scale", 84 * ScreenLayout.scale(c[2], c[3], 0.8) >= 44)
end

local pc = ScreenLayout.noticeScale(1920, 1020, 1) / ScreenLayout.scale(1920, 1020, 1)
local phone = ScreenLayout.noticeScale(844, 390, 1) / ScreenLayout.scale(844, 390, 1)
check("notifications shrink more on phones than on PC", phone < pc)
check("notifications on a phone are smaller than the phone HUD", ScreenLayout.noticeScale(844, 390, 1) < ScreenLayout.scale(844, 390, 1))
check("UI Scale makes the HUD bigger", ScreenLayout.scale(1920, 1020, 1.2) > ScreenLayout.scale(1920, 1020, 1))
check("UI Scale never shrinks below tappable", ScreenLayout.scale(667, 375, 0.8) >= Config.Screen.MinTouch)
check("isPhone", ScreenLayout.isPhone("PhonePortrait") and not ScreenLayout.isPhone("Tablet"))

if failures > 0 then
	error(failures .. " test(s) failed")
end
