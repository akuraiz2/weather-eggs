-- Server: owns coins and island ownership. The client only displays.
-- Phase 0: give each player an island, spawn them on it, show coins.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not spawnPoint or not root then
		return
	end
	-- RespawnLocation normally handles this; this is a fallback for the very
	-- first spawn, which can happen before the island was assigned.
	task.wait(0.1)
	if (root.Position - spawnPoint.Position).Magnitude > 20 then
		character:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, 4, 0)))
	end
end

local function onPlayerAdded(player)
	data[player] = { coins = Config.StartingCoins, island = claimIsland(player) }
	local island = data[player].island
	if island then
		player.RespawnLocation = island:FindFirstChild("SpawnPoint")
	end
	player.CharacterAdded:Connect(function(character)
		placeOnIsland(player, character)
		push(player)
	end)
	if player.Character then
		task.spawn(placeOnIsland, player, player.Character)
	end
	push(player)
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
