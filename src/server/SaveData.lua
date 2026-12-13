-- Loads and saves player progress with ProfileStore (Lib/ProfileStore.luau,
-- Apache 2.0, by loleris). ProfileStore saves on its own every few minutes,
-- on leave, and when the server shuts down, and stops two servers from
-- writing the same player at once.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileStore = require(script.Parent.Lib.ProfileStore)
local SaveShape = require(ReplicatedStorage:WaitForChild("Shared").SaveShape)

local SaveData = {}

local store = ProfileStore.New("WeatherEggs_v1", SaveShape.TEMPLATE)

-- Returns the profile, or nil if the player left or loading failed.
function SaveData.load(player)
	local profile = store:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		return nil
	end
	profile:AddUserId(player.UserId) -- lets Roblox delete it on a data request
	-- Update old saves first: Reconcile would otherwise stamp the current
	-- version on them and the migration would never run.
	local status = SaveShape.migrate(profile.Data)
	if status == "migrated" then
		print("SaveData: moved " .. player.Name .. "'s save to version " .. SaveShape.VERSION)
	elseif status == "newer" then
		warn("SaveData: " .. player.Name .. "'s save is from a newer game version; it won't be written here")
	end
	profile:Reconcile() -- fills in fields added after this save was made
	if player.Parent ~= Players then
		profile:EndSession()
		return nil
	end
	return profile
end

-- True when saving can't reach Roblox (Studio without API access).
function SaveData.isOffline()
	return ProfileStore.DataStoreState == "NoAccess" or ProfileStore.DataStoreState == "NoInternet"
end

function SaveData.write(profile, d)
	if profile and profile.Data then
		SaveShape.write(d, profile.Data)
	end
end

-- Save now and wait until Roblox has a copy where isSaved(savedData) is true
-- (for example: it contains a purchase id). Returns true once it's saved,
-- false if it didn't happen within `timeout` seconds.
function SaveData.confirm(profile, d, isSaved, timeout)
	if not profile or d.readOnly then
		return false
	end
	SaveData.write(profile, d)
	local function done()
		return profile.LastSavedData ~= nil and isSaved(profile.LastSavedData)
	end
	if done() then
		return true
	end
	profile:Save()
	local deadline = os.clock() + (timeout or 15)
	while os.clock() < deadline do
		if not profile:IsActive() then
			return false
		end
		if done() then
			return true
		end
		task.wait(0.25)
	end
	return false
end

function SaveData.close(profile, d)
	if profile then
		SaveData.write(profile, d)
		profile:EndSession()
	end
end

return SaveData
