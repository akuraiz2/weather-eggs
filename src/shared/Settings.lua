-- Pure settings rules: defaults and checks for the Settings panel choices
-- (the list lives in Config.Settings). The server keeps only valid values,
-- so a hacked client can't save junk. No Roblox services (tests run outside Studio).
local Config = require(script.Parent.Config)

local Settings = {}

-- Is this value allowed for this key? Returns ok, cleanValue.
function Settings.check(key, value)
	local spec = type(key) == "string" and Config.Settings[key]
	if not spec then
		return false, nil
	end
	if spec.kind == "bool" then
		return type(value) == "boolean", value
	elseif spec.kind == "number" then
		if type(value) ~= "number" or value ~= value or value < spec.min or value > spec.max then
			return false, nil
		end
		-- Snap to the slider steps (0.8, 0.85, ...).
		local snapped = spec.min + math.floor((value - spec.min) / spec.step + 0.5) * spec.step
		return true, math.floor(math.min(spec.max, snapped) * 100 + 0.5) / 100
	elseif spec.kind == "choice" then
		for _, option in ipairs(spec.options) do
			if value == option then
				return true, value
			end
		end
	end
	return false, nil
end

-- A full, valid settings table from anything (saved data, nil, junk).
function Settings.clean(saved)
	saved = type(saved) == "table" and saved or {}
	local out = {}
	for key, spec in pairs(Config.Settings) do
		local ok, value = Settings.check(key, saved[key])
		if ok then
			out[key] = value
		else
			out[key] = spec.default
		end
	end
	return out
end

-- Change one setting. Returns true if it was valid and stored.
function Settings.set(settings, key, value)
	local ok, clean = Settings.check(key, value)
	if ok then
		settings[key] = clean
	end
	return ok
end

return Settings
