-- Pure screen-layout rules: which HUD arrangement a screen gets and how big
-- things are. Numbers live in Config.Screen. Picked from the screen size,
-- not the device name, so a small PC window behaves like a phone.
local Config = require(script.Parent.Config)

local ScreenLayout = {}
local S = Config.Screen

-- "Desktop" | "Tablet" | "PhoneLandscape" | "PhonePortrait"
function ScreenLayout.mode(width, height)
	if height > width then
		return "PhonePortrait"
	end
	if height < S.PhoneHeight then
		return "PhoneLandscape"
	end
	if width / height < S.TabletRatio then
		return "Tablet"
	end
	return "Desktop"
end

function ScreenLayout.isPhone(mode)
	return mode == "PhoneLandscape" or mode == "PhonePortrait"
end

-- HUD scale for a screen, times the player's UI Scale setting. Never so
-- small that a side tile is too small to tap.
function ScreenLayout.scale(width, height, uiScale)
	local mode = ScreenLayout.mode(width, height)
	local m = S.Modes[mode]
	local fit = math.min(width / m.design[1], height / m.design[2])
	local base = math.clamp and math.clamp(fit, m.min, m.max) or math.max(m.min, math.min(m.max, fit))
	return math.max(S.MinTouch, base * (uiScale or 1)), mode
end

-- Scale for notifications (toasts, banners, cards): smaller on phones.
function ScreenLayout.noticeScale(width, height, uiScale)
	local scale, mode = ScreenLayout.scale(width, height, uiScale)
	return scale * S.Modes[mode].notice
end

return ScreenLayout
