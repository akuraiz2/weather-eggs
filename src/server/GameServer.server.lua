-- Server: islands, spawning, and dropping eggs in your nest for coins.
-- The client only displays; every rule is checked here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

Players.CharacterAutoLoads = false -- we spawn players ourselves, on their island

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Hatch = require(Shared.Hatch)
local PlayerData = require(script.Parent.PlayerData)
local IslandVisuals = require(script.Parent.IslandVisuals)

local function now()
	return workspace:GetServerTimeNow()
end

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
		IslandVisuals.clearAll(island)
	end
end

-- Redraw everything the player owns on their island.
local function redraw(d)
	if d.island then
		IslandVisuals.nest(d.island, d.nest, now())
		IslandVisuals.pets(d.island, d.pets)
		IslandVisuals.clouds(d.island, d.clouds)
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
		bag = {}, -- egg names being carried
		bagSize = Config.StartBagSize,
		bagLevel = 0,
		nest = {}, -- { egg = name, ends = server time it hatches }
		nestSize = Config.StartNestSize,
		nestLevel = 0,
		pets = {}, -- egg names of hatched pets
		clouds = {}, -- weather names of bought clouds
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
		-- Best eggs go into free nest slots to hatch; the rest sell now.
		local toNest, toSell = Hatch.split(d.bag, d.nestSize - #d.nest)
		local t = now()
		for _, name in ipairs(toNest) do
			table.insert(d.nest, { egg = name, ends = t + Hatch.seconds(name, d.clouds) })
		end
		local gained = Eggs.bagValue(toSell)
		d.coins += gained
		d.bag = {}
		IslandVisuals.nest(island, d.nest, t)
		PlayerData.push(player)
		local parts = {}
		if #toNest > 0 then
			table.insert(parts, #toNest .. " hatching")
		end
		if #toSell > 0 then
			table.insert(parts, "+" .. gained .. " coins")
		end
		PlayerData.toast(player, table.concat(parts, ", "))
	end)
end

-- Every second: pets pay coins, timers tick, ready eggs hatch.
local function tick()
	local t = now()
	for player, d in pairs(PlayerData.all()) do
		d.coins += Hatch.totalRate(d.pets)
		local hatched = false
		for i = #d.nest, 1, -1 do
			local slot = d.nest[i]
			if t >= slot.ends then
				table.remove(d.nest, i)
				hatched = true
				if #d.pets < Config.MaxPets then
					table.insert(d.pets, slot.egg)
					PlayerData.toast(player, "Your " .. slot.egg .. " egg hatched!")
				else
					local egg = Eggs.byName(slot.egg)
					local coins = (egg and egg.value or 0) * Config.Hatch.FullSellMultiplier
					d.coins += coins
					PlayerData.toast(player, "Island full of pets: sold a " .. slot.egg .. " egg for " .. coins)
				end
			end
		end
		if d.island then
			if hatched then
				redraw(d)
			else
				IslandVisuals.nestTimers(d.island, d.nest, t)
			end
		end
		PlayerData.push(player)
	end
end

-- Shop: the client only asks; prices and rules are checked here.
PlayerData.BuyEvent.OnServerEvent:Connect(function(player, id)
	local d = PlayerData.get(player)
	if not d or type(id) ~= "string" then
		return
	end
	local ok, result = Hatch.canBuy(d, id)
	if not ok then
		PlayerData.toast(player, result)
		return
	end
	Hatch.apply(d, id, result)
	if d.island then
		IslandVisuals.clouds(d.island, d.clouds)
	end
	PlayerData.push(player)
	PlayerData.toast(player, "Bought!")
end)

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

while true do
	task.wait(1)
	tick()
end
