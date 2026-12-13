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

function SaveData.close(profile, d)
	if profile then
		SaveData.write(profile, d)
		profile:EndSession()
	end
end

return SaveData
