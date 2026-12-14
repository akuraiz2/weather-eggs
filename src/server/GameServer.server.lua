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
local Guard = require(script.Parent.Guard)
local IslandVisuals = require(script.Parent.IslandVisuals)
local SaveData = require(script.Parent.SaveData)
local SaveShape = require(Shared.SaveShape)
local Stealing = require(script.Parent.Stealing)
local BackStack = require(script.Parent.BackStack)
local WeatherEvents = require(script.Parent.WeatherEvents)
local Events = require(Shared.Events)
local Comeback = require(Shared.Comeback)
local Rewards = require(Shared.Rewards)
local Collection = require(Shared.Collection)
local Activity = require(script.Parent.Activity)
local Tutorial = require(Shared.Tutorial)

-- New-player guide: each step finishes on its action (catch, nest, ...).
local function tutorialAction(player, d, action)
	local result = Tutorial.advance(d, action)
	if result == "done" then
		PlayerData.toast(player, "Guide finished! +" .. Config.Tokens.Tutorial .. " Weather Tokens. Have fun!")
		PlayerData.fx(player, "goal", { tokens = Config.Tokens.Tutorial })
	end
	if result then
		PlayerData.push(player)
	end
end
Activity.on(tutorialAction)
PlayerData.TutorialEvent.OnServerEvent:Connect(function(player, what)
	local d = PlayerData.get(player)
	if not d or not Guard.allow(player, "Tutorial") then
		return
	end
	if what == "index" then
		tutorialAction(player, d, "index")
	elseif what == "skip" then
		Tutorial.skip(d)
		PlayerData.push(player)
	end
end)
local PetCatalog = require(Shared.PetCatalog)
local Income = require(Shared.Income)
local Pets = require(Shared.Pets)
local Store = require(Shared.Store)
local Settings = require(Shared.Settings)
local hatchRng = Random.new()
local RunService = game:GetService("RunService")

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
-- Index milestones: pay any reached ones (+ Weather Tokens) with a toast.
-- Also opens egg areas the Index count has reached (Config.Unlocks).
local function payMilestones(player, d)
	local tokens = Collection.payMilestones(d)
	if tokens > 0 then
		PlayerData.toast(player, "Index milestone! +" .. tokens .. " Weather Tokens")
		PlayerData.fx(player, "milestone", { tokens = tokens })
	end
	for _, area in ipairs(Collection.unlockAreas(d)) do
		PlayerData.toast(player, "New area open: " .. area.name .. "! Rarer eggs fall there.")
		PlayerData.fx(player, "unlock", { name = area.name, key = area.key })
	end
end

local function redraw(d)
	if d.island then
		IslandVisuals.nest(d.island, d.nest, now())
		IslandVisuals.pets(d.island, Pets.island(d), Pets.capacity(d))
		IslandVisuals.clouds(d.island, d.clouds)
		IslandVisuals.tier(d.island, d.islandTier or 0)
		IslandVisuals.showcase(d.island, Pets.checkShowcase(d))
	end
end
PlayerData.redraw = redraw -- the store redraws after giving pets or island tiers

Stealing.init({ redraw = redraw, now = now })
IslandVisuals.onSteal = Stealing.tryTake

-- Sell a pet for coins (owner only), multiplied like other sales.
local function sellPetCoins(d, id)
	local coins = math.floor(Hatch.petSellValue(id) * Income.multiplier(d))
	d.coins += coins
	return coins
end

IslandVisuals.onSellPet = function(player, island, index, id)
	local d = PlayerData.get(player)
	if not d or island:GetAttribute("OwnerId") ~= player.UserId then
		return
	end
	if not Pets.remove(d, id) then
		return -- pets changed since the prompt was drawn
	end
	local coins = sellPetCoins(d, id)
	redraw(d)
	PlayerData.push(player)
	PlayerData.toast(player, "Sold your " .. PetCatalog.name(id) .. " for " .. coins .. " coins")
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
	Stealing.returnEgg(player, "fell") -- a stolen egg goes back to its owner
	local d = PlayerData.get(player)
	if d and #d.bag > 0 then
		d.bag = {}
		PlayerData.toast(player, "You fell and dropped your eggs!")
		PlayerData.push(player)
	end
	task.delay(Players.RespawnTime, spawnPlayer, player)
end

local loading = {} -- players whose save is still loading

-- Come-back rewards on join: offline pet coins and the daily streak gift.
local function grantComeback(player, d)
	local t = now()
	local rate = Income.rate(d)
	local offlineCoins, offlineSeconds = Comeback.offline(rate, d.lastSeen, t)
	d.coins += offlineCoins

	local today = Comeback.dayOf(t)
	if RunService:IsStudio() and Config.Comeback.StudioNewDayEachJoin and d.lastGiftDay == today then
		d.lastGiftDay = today - 1 -- test the calendar in Studio without waiting a day
	end
	-- The daily gift is claimed by hand in the DAILY calendar (RewardsServer).
	local cal = Rewards.calendar(d, t)
	local streak = cal.ready and Rewards.nextStreak(d, t) or d.streak
	local giftText = cal.ready and ("Day " .. cal.day .. " gift is ready: open DAILY to claim it!") or nil
	d.lastSeen = t

	if offlineCoins > 0 or giftText then
		task.delay(2, function()
			if player.Parent then
				PlayerData.RewardEvent:FireClient(player, {
					offlineCoins = offlineCoins,
					offlineTime = offlineCoins > 0 and Comeback.duration(offlineSeconds) or nil,
					streak = streak,
					gift = giftText,
					tomorrow = Comeback.describe(Comeback.gift(streak + 1), rate),
					daily = true,
					maxHours = Config.Comeback.OfflineMaxHours,
				})
			end
		end)
	end
	return offlineCoins > 0 or giftText ~= nil
end

local function onPlayerAdded(player)
	if PlayerData.get(player) or loading[player] then
		return
	end
	local free = false
	for _, island in ipairs(islands:GetChildren()) do
		if island:GetAttribute("OwnerId") == 0 then
			free = true
		end
	end
	if not free then
		player:Kick("This server is full (every island is taken). Please join another server.")
		return
	end
	loading[player] = true
	local profile = SaveData.load(player)
	loading[player] = nil
	if not profile then
		if player.Parent == Players then
			player:Kick("Couldn't load your save. Please rejoin.")
		end
		return
	end

	-- Saved progress (cleaned) + things that only exist while you play.
	local d = SaveShape.toPlayer(profile.Data)
	d.bag = {} -- eggs being carried are not saved
	d.profile = profile
	d.island = claimIsland(player)
	PlayerData.create(player, d)
	task.delay(4, function() -- after the intro; old saves catch up here
		if PlayerData.get(player) == d then
			payMilestones(player, d)
			PlayerData.push(player)
		end
	end)
	local rewarded = grantComeback(player, d)
	redraw(d)

	-- Another server took this save (player joined somewhere else): stop here.
	profile.OnSessionEnd:Connect(function()
		if PlayerData.get(player) == d then
			Stealing.returnEgg(player, "left")
			PlayerData.remove(player)
			releaseIsland(d.island)
		end
		if player.Parent == Players then
			player:Kick("Your progress was opened in another server. Please rejoin.")
		end
	end)

	if d.readOnly then
		task.delay(3, PlayerData.toast, player, "This server runs an older version, so progress here won't save. Please rejoin")
	elseif SaveData.isOffline() then
		task.delay(3, PlayerData.toast, player, "Saving is off in Studio: turn on API access to keep progress")
	elseif not rewarded and (#d.pets > 0 or d.coins > 0) then
		task.delay(3, PlayerData.toast, player, "Welcome back! Progress loaded")
	end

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
	IslandVisuals.showFor(prompt, "owner")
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
		local stolenMessage = Stealing.deposit(player, d)
		if #d.bag == 0 then
			if stolenMessage then
				redraw(d)
				PlayerData.push(player)
				PlayerData.toast(player, "Got away! " .. stolenMessage)
			else
				PlayerData.toast(player, "Your bag is empty. Catch eggs in the Storm Field!")
			end
			return
		end
		-- Best eggs go into free nest slots to hatch; the rest sell now.
		local toNest, toSell = Hatch.split(d.bag, Hatch.nestCap(d) - #d.nest)
		local t = now()
		for _, name in ipairs(toNest) do
			table.insert(d.nest, { egg = name, ends = t + Hatch.seconds(name, d.clouds) })
		end
		local gained = math.floor(Eggs.bagValue(toSell) * Income.multiplier(d))
		d.coins += gained
		PlayerData.fx(player, "drop", { to = nest.Position, eggs = toNest, sold = toSell, coins = gained })
		d.bag = {}
		IslandVisuals.nest(island, d.nest, t)
		PlayerData.push(player)
		Activity.fire(player, d, "nest", { count = #toNest + #toSell })
		local parts = {}
		if #toNest > 0 then
			table.insert(parts, #toNest .. " hatching")
		end
		if #toSell > 0 then
			table.insert(parts, "+" .. gained .. " coins")
		end
		if stolenMessage then
			table.insert(parts, stolenMessage)
			redraw(d)
		end
		PlayerData.toast(player, table.concat(parts, ", "))
	end)
end

-- Every second: pets pay coins, timers tick, ready eggs hatch.
local function tick()
	local t = now()
	local extra = Events.hatchExtra(WeatherEvents.current()) -- heatwave: nests run faster
	for player, d in pairs(PlayerData.all()) do
		-- Store boosts and passes: coin multiplier, bag space, faster nests.
		Store.clean(d, t)
		d.boostMult = Store.coinMult(d, t)
		d.bagSize = Config.StartBagSize + (d.bagLevel or 0) + Store.bagExtra(d)
		Income.add(d, Income.rate(d))
		local nestExtra = extra + Store.hatchExtra(d, t) + Hatch.warmExtra(d)
		if nestExtra > 0 then
			for _, slot in ipairs(d.nest) do
				slot.ends -= nestExtra
			end
		end
		local hatched = false
		for i = #d.nest, 1, -1 do
			local slot = d.nest[i]
			if t >= slot.ends then
				local eggsFolder = d.island and d.island:FindFirstChild("NestEggs")
				local eggPart = eggsFolder and eggsFolder:FindFirstChild("Egg" .. i)
				local hatchPos = eggPart and eggPart.Position
				table.remove(d.nest, i)
				hatched = true
				local shiny = Collection.rollShiny(hatchRng:NextNumber(), RunService:IsStudio(), Hatch.luckBonus(d))
				local id = Collection.id(slot.egg, shiny)
				local found = Collection.discover(d.index, id)
				if found > 0 then
					payMilestones(player, d)
					d.coins += found
					PlayerData.toast(player, "New in your index: " .. PetCatalog.name(id) .. "! +" .. found .. " coins, +"
						.. math.floor(Config.Collection.EntryBonus * 100) .. "% coins forever")
				end
				local kept, replaced = Pets.add(d, id)
				Activity.fire(player, d, "hatch", { egg = slot.egg, id = id })
				local petIndex = nil -- where it stands on the island (nil = inventory only)
				for k, islandId in ipairs(Pets.island(d)) do
					if islandId == id then
						petIndex = k
						break
					end
				end
				if hatchPos then
					PlayerData.fxAll("hatch", {
						pos = hatchPos,
						egg = slot.egg,
						id = id,
						shiny = shiny,
						owner = player.UserId,
						island = d.island.Name,
						petIndex = kept and petIndex or nil,
						rarity = Eggs.byName(slot.egg) and Eggs.byName(slot.egg).rarity or "Common",
						newEntry = found > 0,
						rate = Hatch.petRate(id),
					})
				end
				local sellFor = function(petId)
					return sellPetCoins(d, petId)
				end
				if kept and replaced then
					local coins = sellFor(replaced)
					PlayerData.toast(player, PetCatalog.name(id) .. " hatched! Inventory full, so your " .. PetCatalog.name(replaced) .. " was sold (+" .. coins .. " coins)")
				elseif kept then
					if found == 0 then
						PlayerData.toast(player, (shiny and "SHINY! " or "") .. "Your " .. PetCatalog.name(id) .. " hatched!")
					end
				else
					local coins = sellFor(id)
					PlayerData.toast(player, "Pet inventory full of better pets: sold a " .. PetCatalog.name(id) .. " for " .. coins)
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
		d.lastSeen = t
		SaveData.write(d.profile, d) -- copy into the save; ProfileStore uploads it
		PlayerData.push(player)
	end
end

-- Pet inventory: equip, unequip, equip best, sell. The client only asks.
PlayerData.PetsEvent.OnServerEvent:Connect(function(player, action, id)
	if not Guard.allow(player, "Pets") or not Guard.isString(action, 16) then
		return
	end
	if id ~= nil and not Guard.isString(id, 40) then
		return
	end
	local d = PlayerData.get(player)
	if not d then
		return
	end
	if action == "equip" and type(id) == "string" then
		local ok, why = Pets.equip(d, id)
		if not ok then
			PlayerData.toast(player, why)
		else
			Activity.fire(player, d, "equip", { id = id })
		end
	elseif action == "unequip" and type(id) == "string" then
		Pets.unequip(d, id)
	elseif action == "best" then
		Pets.equipBest(d)
		if #(d.equipped or {}) > 0 then
			Activity.fire(player, d, "equip", {})
		end
	elseif action == "clear" then
		d.equipped = {}
	elseif action == "merge" and type(id) == "string" then
		local ok, result, info = Pets.merge(d, id)
		if not ok then
			PlayerData.toast(player, result)
		else
			local found = Collection.discover(d.index, result)
			d.coins += found
			payMilestones(player, d)
			local msg = "Merged 3 " .. PetCatalog.name(id) .. " into a " .. PetCatalog.name(result) .. "!"
			if found > 0 then
				msg ..= " New in your index: +" .. found .. " coins"
			end
			PlayerData.toast(player, msg)
			PlayerData.fx(player, "merge", { id = result, from = id, rate = info.rateAfter, found = found })
			Activity.fire(player, d, "merge", { id = result })
		end
	elseif action == "showcase" and type(id) == "string" then
		if Pets.setShowcase(d, id) then
			if d.showcase ~= "" then
				PlayerData.toast(player, PetCatalog.name(id) .. " is on your showcase pedestal!")
				PlayerData.fx(player, "showcase", { id = id })
			else
				PlayerData.toast(player, "Showcase cleared")
			end
		end
	elseif action == "sell" and type(id) == "string" then
		if Pets.remove(d, id) then
			local coins = sellPetCoins(d, id)
			PlayerData.toast(player, "Sold your " .. PetCatalog.name(id) .. " for " .. coins .. " coins")
		end
	else
		return
	end
	redraw(d)
	PlayerData.push(player)
end)

-- Settings panel: the client saves one choice at a time; only valid
-- keys and values are kept (Shared.Settings).
-- Studio-only test hook (never exists on live servers): lets Claude/Reaksa
-- set up a test from the command bar, e.g.
--   game.ServerStorage.DevTools:Invoke(userId, "givePets", "Rain", 3)
-- Bindables are shared between scripts, unlike module tables.
if RunService:IsStudio() then
	local dev = Instance.new("BindableFunction")
	dev.Name = "DevTools"
	dev.OnInvoke = function(userId, cmd, a, b)
		local p = game:GetService("Players"):GetPlayerByUserId(userId)
		local d = p and PlayerData.get(p)
		if not d then
			return "no player data"
		end
		if cmd == "givePets" and PetCatalog.parse(a) then
			for _ = 1, math.clamp(tonumber(b) or 1, 1, 10) do
				Pets.add(d, a)
			end
		elseif cmd == "coins" then
			d.coins += math.clamp(tonumber(a) or 0, 0, 1e12)
		elseif cmd == "lockAreas" then -- test the gates (the next join reopens them from the Index)
			d.unlocked = { isles = false, edge = false }
		elseif cmd == "unlockCheck" then
			payMilestones(p, d)
		elseif cmd == "activity" then -- pretend the player did something: ("activity", "catch", { egg = "Rain", ... })
			Activity.fire(p, d, a, b)
		elseif cmd == "dump" then
			return { coins = d.coins, tokens = d.tokens, pets = table.clone(d.pets), equipped = table.clone(d.equipped),
				index = #d.index, eventGoal = d.eventGoal, goals = d.goals }
		else
			return "unknown command"
		end
		redraw(d)
		PlayerData.push(p)
		return "ok"
	end
	dev.Parent = game:GetService("ServerStorage")
end

PlayerData.SettingsEvent.OnServerEvent:Connect(function(player, key, value)
	if not Guard.allow(player, "Settings") or not Guard.isString(key, 24) then
		return
	end
	local d = PlayerData.get(player)
	if d and d.settings then
		Settings.set(d.settings, key, value)
	end
end)

-- Shop: the client only asks; prices and rules are checked here.
PlayerData.BuyEvent.OnServerEvent:Connect(function(player, id)
	if not Guard.allow(player, "Buy") or not Guard.isString(id, 40) then
		return
	end
	local d = PlayerData.get(player)
	if not d then
		return
	end
	local ctx = { event = WeatherEvents.current(), now = now() }
	local ok, result = Hatch.canBuy(d, id, ctx)
	if not ok then
		PlayerData.toast(player, result)
		return
	end
	Hatch.apply(d, id, result, ctx)
	redraw(d)
	PlayerData.push(player)
	if id == "rebirth" and d.island then
		local ground = d.island:FindFirstChild("Ground")
		PlayerData.fxAll("rebirth", {
			pos = ground and ground.Position or d.island:GetPivot().Position,
			owner = player.UserId,
			rebirths = d.rebirths,
			mult = string.format("%.2f", Income.multiplier(d)):gsub("%.?0+$", ""),
		})
	end
	if id == "rebirth" then
		PlayerData.toast(player, "Reborn! You now earn x" .. string.format("%.2f", Income.multiplier(d)):gsub("%.?0+$", "") .. " coins")
	elseif id == "eventEgg" then
		PlayerData.toast(player, "A " .. (Config.Tokens.EventEgg[ctx.event.name] or "") .. " egg is in your nest!")
	elseif id == "luck" then
		PlayerData.toast(player, "Lucky Charm level " .. d.luckLevel .. "! More shinies.")
	else
		PlayerData.toast(player, "Bought!")
	end
end)

for _, island in ipairs(islands:GetChildren()) do
	setUpNest(island)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	Stealing.returnEgg(player, "left") -- a thief who leaves gives the egg back
	BackStack.forget(player)
	local d = PlayerData.get(player)
	PlayerData.remove(player)
	if d then
		releaseIsland(d.island)
		SaveData.close(d.profile, d) -- saves, then frees the save for other servers
	end
end)

WeatherEvents.start()

-- Falling off the map: once you drop well below it into the cloud sea, you
-- die and respawn on your island (onDied clears the bag).
local VOID_Y = Config.Map.BaseY - 90
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if root and humanoid and humanoid.Health > 0 and root.Position.Y < VOID_Y then
				humanoid.Health = 0
			end
		end
	end
end)

while true do
	task.wait(1)
	tick()
end
