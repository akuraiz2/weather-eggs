-- Server: owns coins and island ownership. The client only displays.
-- Phase 0: give each player an island, spawn them on it, show coins.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

Players.CharacterAutoLoads = false -- we spawn players ourselves, on their island

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local stateEvent = Instance.new("RemoteEvent")
stateEvent.Name = "State"
stateEvent.Parent = remotes
remotes.Parent = ReplicatedStorage

local islands = workspace:WaitForChild("Map"):WaitForChild("Islands")

local data = {} -- [player] = { coins = number, island = Model }

local function push(player)
	local d = data[player]
	if d then
		stateEvent:FireClient(player, {
			coins = d.coins,
			island = d.island and d.island:GetAttribute("Index") or 0,
		})
	end
end

local function claimIsland(player)
	for i = 1, Config.Map.IslandCount do
		local island = islands:FindFirstChild("Island" .. i)
		if island and island:GetAttribute("OwnerId") == 0 then
			island:SetAttribute("OwnerId", player.UserId)
			island.OwnerSign.Label.Text = player.DisplayName .. "'s island"
			return island
		end
	end
	return nil -- server full; Roblox max players should match IslandCount
end

local function releaseIsland(island)
	if island then
		island:SetAttribute("OwnerId", 0)
		island.OwnerSign.Label.Text = "Free island"
	end
end

local function placeOnIsland(player, character)
	local d = data[player]
	if not d or not d.island then
		return
	end
	local spawnPoint = d.island:FindFirstChild("SpawnPoint")
	if spawnPoint then
		character:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, 4, 0)))
	end
end

-- We spawn characters ourselves (CharacterAutoLoads is off), so every spawn
-- happens after the island is known: load, then move onto the island.
local function spawnPlayer(player)
	if not player.Parent or not data[player] then
		return
	end
	player:LoadCharacter() -- returns once the character is in the world
	if player.Character then
		placeOnIsland(player, player.Character)
	end
	push(player)
end

local function onPlayerAdded(player)
	if data[player] then
		return
	end
	data[player] = { coins = Config.StartingCoins, island = claimIsland(player) }
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then
			humanoid.Died:Connect(function()
				task.delay(Players.RespawnTime, spawnPlayer, player)
			end)
		end
	end)
	task.spawn(spawnPlayer, player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
	local d = data[player]
	if d then
		releaseIsland(d.island)
	end
	data[player] = nil
end)
