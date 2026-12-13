-- This player's Settings panel choices, on the client. Loaded once from the
-- server when you join, then changed by the panel (each change is saved on
-- the server, which checks it). Other scripts read and listen:
--   PlayerSettings.get("music")
--   PlayerSettings.changed:Connect(function(key, value) ... end)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = require(ReplicatedStorage:WaitForChild("Shared").Settings)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local settingsEvent = remotes:WaitForChild("Settings")
local stateEvent = remotes:WaitForChild("State")

local PlayerSettings = {}
local current = Settings.clean(nil) -- defaults until the save arrives
local changedEvent = Instance.new("BindableEvent")
PlayerSettings.changed = changedEvent.Event
PlayerSettings.loaded = false

function PlayerSettings.get(key)
	return current[key]
end

-- Change a setting here and save it on the server.
function PlayerSettings.set(key, value)
	local ok, clean = Settings.check(key, value)
	if not ok or current[key] == clean then
		return
	end
	current[key] = clean
	settingsEvent:FireServer(key, clean)
	changedEvent:Fire(key, clean)
end

-- Take the saved settings from the first state update only, so a state
-- sent just before a change can't undo it.
stateEvent.OnClientEvent:Connect(function(state)
	if PlayerSettings.loaded or type(state) ~= "table" or type(state.settings) ~= "table" then
		return
	end
	PlayerSettings.loaded = true
	for key, value in pairs(Settings.clean(state.settings)) do
		if current[key] ~= value then
			current[key] = value
			changedEvent:Fire(key, value)
		end
	end
end)

return PlayerSettings
