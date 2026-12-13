-- Server: islands, spawning, and dropping eggs in your nest for coins.
-- The client only displays; every rule is checked here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

Players.CharacterAutoLoads = false -- we spawn players ourselves, on their island

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local PlayerData = require(script.Parent.PlayerData)

local islands = workspace:WaitForChild("Map"):WaitForChild("Islands")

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
	local d = PlayerData.get(player)
	if not d or not d.island then
		return
	end
	local spawnPoint = d.island:FindFirstChild("SpawnPoint")
	if spawnPoint then
		character:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, 4, 0)))
	end
end

-- We spawn characters ourselves, so every spawn happens after the island is known.
local function spawnPlayer(player)
	if not player.Parent or not PlayerData.get(player) then
		return
	end
	player:LoadCharacter() -- returns once the character is in the world
	if player.Character then
		placeOnIsland(player, player.Character)
	end
	PlayerData.push(player)
end

local function onDied(player)
	local d = PlayerData.get(player)
	if d and #d.bag > 0 then
		d.bag = {}
		PlayerData.toast(player, "You fell and dropped your eggs!")
		PlayerData.push(player)
	end
	task.delay(Players.RespawnTime, spawnPlayer, player)
end

local function onPlayerAdded(player)
	if PlayerData.get(player) then
		return
	end
	PlayerData.create(player, {
		coins = Config.StartingCoins,
		bag = {},
		bagSize = Config.StartBagSize,
		island = claimIsland(player),
	})
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then
			humanoid.Died:Connect(function()
				onDied(player)
			end)
		end
	end)
	task.spawn(spawnPlayer, player)
end

-- Each nest gets a prompt. Only the island's owner can drop eggs in it.
local function setUpNest(island)
	local nest = island:FindFirstChild("Nest")
	if not nest then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Drop eggs"
	prompt.ObjectText = "Nest"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = nest

	prompt.Triggered:Connect(function(player)
		local d = PlayerData.get(player)
		if not d then
			return
		end
		if island:GetAttribute("OwnerId") ~= player.UserId then
			PlayerData.toast(player, "That's not your nest")
			return
		end
		if #d.bag == 0 then
			PlayerData.toast(player, "Your bag is empty. Catch eggs in the Storm Field!")
			return
		end
		local gained = Eggs.bagValue(d.bag)
		local count = #d.bag
		d.coins += gained
		d.bag = {}
		PlayerData.push(player)
		PlayerData.toast(player, string.format("+%d coins for %d egg%s", gained, count, count == 1 and "" or "s"))
	end)
end

for _, island in ipairs(islands:GetChildren()) do
	setUpNest(island)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
	local d = PlayerData.get(player)
	if d then
		releaseIsland(d.island)
	end
	PlayerData.remove(player)
end)
