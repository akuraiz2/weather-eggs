-- Plays effects the server asks for (catch, landing, nest drop ...).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fx = require(script.Parent:WaitForChild("Fx"))
local PetCatalog = require(ReplicatedStorage:WaitForChild("Shared").PetCatalog)
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local fxEvent = remotes:WaitForChild("Fx")
local player = Players.LocalPlayer

local RARITY_SIZE = { Uncommon = 1.2, Rare = 1.4, Epic = 1.7, Legendary = 2, Mythical = 2.4, ["???"] = 3 }

local handlers = {}

-- You merged three pets into one of the next stage.
-- A new egg area opened (Index grew).
function handlers.unlock(info)
	Fx.banner("NEW AREA!", Color3.fromRGB(154, 128, 232), (info.name or "") .. " is open. Rarer eggs fall there!")
	Fx.screenFlash(Color3.fromRGB(154, 128, 232), 0.2)
end

function handlers.merge(info)
	if type(info.id) ~= "string" then
		return
	end
	local main = Fx.eggColors(PetCatalog.parse(info.id))
	local _, _, stage = PetCatalog.parse(info.id)
	Fx.banner(stage == 3 and "GRAND!" or "MERGED!", main, PetCatalog.name(info.id) .. "  " .. string.rep("★", stage or 2))
	Fx.screenFlash(main, 0.25)
end

-- You caught an egg: pop, sparkle, it flies onto your back.
function handlers.catch(info)
	local main, accent, rarity = Fx.eggColors(info.egg)
	local big = RARITY_SIZE[rarity] or 1
	Fx.burst(info.pos, accent, 14 * big, 16, 0.8 * big)
	Fx.ring(info.pos - Vector3.new(0, 1.2, 0), main, 1, 7 * big, 0.35, 0.4)
	Fx.float(info.pos + Vector3.new(0, 1.5, 0), "+1 " .. info.egg, main, rarity ~= nil)
	Fx.flyEgg(info.egg, info.pos, function()
		return Fx.backOf()
	end, 0.35, 3, 0.5)
end

-- An egg landed on the field: dust ring, and sparks for rare eggs.
function handlers.land(info)
	if not Fx.near(info.pos, 140) then
		return
	end
	local main, accent, rarity = Fx.eggColors(info.egg)
	local ground = info.pos - Vector3.new(0, 1.3, 0)
	Fx.ring(ground, Color3.fromRGB(235, 240, 255), 1.5, 6, 0.4, 0.55)
	if rarity and RARITY_SIZE[rarity] then
		local big = RARITY_SIZE[rarity]
		Fx.burst(info.pos, accent, 10 * big, 12, 0.7 * big)
		Fx.ring(ground, main, 2, 10 * big, 0.6, 0.2)
	end
	if rarity == "Mythical" or rarity == "???" then
		Fx.shake(0.25, 0.25)
	end
end

-- Eggs go from your back into the nest; sold eggs become coins.
function handlers.drop(info)
	local from = Fx.backOf() or info.to
	for i, name in ipairs(info.eggs or {}) do
		task.delay((i - 1) * 0.08, function()
			Fx.flyEgg(name, from, info.to + Vector3.new(0, 2.4, 0), 0.45, 6, 0.8, function(at)
				local main = Fx.eggColors(name)
				Fx.burst(at, main, 8, 8, 0.6)
				Fx.ring(at - Vector3.new(0, 0.8, 0), main, 1, 5, 0.3, 0.4)
			end)
		end)
	end
	if (info.coins or 0) > 0 then
		Fx.float(from + Vector3.new(0, 3, 0), "+" .. info.coins .. " coins", Color3.fromRGB(255, 201, 60), true)
		Fx.coinsToHud(from, #(info.sold or {}) * 2)
	end
end


-- Hatching: shell bursts, confetti, flash, the pet pops out.
-- Shiny = gold beam + SHINY! banner. Rainbow = rainbow rings.
local GOLD = Color3.fromRGB(255, 214, 80)
local RAINBOW = {
	Color3.fromRGB(255, 99, 99), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 230, 80),
	Color3.fromRGB(110, 230, 140), Color3.fromRGB(90, 170, 255), Color3.fromRGB(180, 120, 255),
}

local function findPet(islandName, id, index)
	local islands = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Islands")
	local island = islands and islands:FindFirstChild(islandName)
	local pets = island and island:FindFirstChild("Pets")
	return pets and pets:FindFirstChild(id .. "Pet" .. index)
end

function handlers.hatch(info)
	local mine = info.owner == player.UserId
	if not mine and not Fx.near(info.pos, 200) then
		return
	end
	local main, accent, rarity = Fx.eggColors(info.egg)
	local big = RARITY_SIZE[rarity] or 1
	Fx.shell(info.pos, main, 8)
	Fx.burst(info.pos, main, 18 * big, 18, 1)
	Fx.burst(info.pos, accent, 14 * big, 22, 0.8)
	Fx.light(info.pos, main, 8, 20, 0.6)
	Fx.ring(info.pos - Vector3.new(0, 1.5, 0), accent, 2, 14 * big, 0.5, 0.2)

	if rarity == "Mythical" or rarity == "???" then
		for i, c in ipairs(RAINBOW) do
			task.delay(i * 0.07, function()
				Fx.ring(info.pos - Vector3.new(0, 1.5, 0), c, 2, 26 + i * 3, 0.7, 0.25)
			end)
		end
	end
	if info.shiny then
		Fx.pillar(info.pos, GOLD, 80, 1.6)
		Fx.burst(info.pos, GOLD, 50, 26, 1.3)
		Fx.ring(info.pos - Vector3.new(0, 1.5, 0), GOLD, 2, 34, 0.8, 0.1)
		Fx.float(info.pos + Vector3.new(0, 5, 0), "SHINY!", GOLD, true)
	end

	if mine then
		Fx.float(info.pos + Vector3.new(0, 3.5, 0), PetCatalog.name(info.id) .. " +" .. tostring(info.rate) .. "/s", main, true)
		if info.shiny then
			Fx.screenFlash(GOLD, 0.45)
			Fx.shake(0.35, 0.4)
			Fx.banner("SHINY!", GOLD, PetCatalog.name(info.id) .. "  x3 coins")
		elseif info.newEntry then
			Fx.banner("NEW PET!", main, PetCatalog.name(info.id) .. " added to your index")
		elseif rarity then
			Fx.shake(0.2, 0.25)
		end
	end

	if info.petIndex then
		task.spawn(function()
			for _ = 1, 20 do -- the redrawn pet arrives a moment after this event
				local pet = findPet(info.island, info.id, info.petIndex)
				if pet then
					Fx.popModel(pet)
					return
				end
				task.wait(0.05)
			end
		end)
	end
end

-- Build-up: nest eggs wobble harder and glow in their last seconds.
local RunService = game:GetService("RunService")
local baseCFrames = {} -- kept until the egg is removed (a lost base made eggs creep up)
local glows = {}
local BUILD = 5 -- seconds of build-up
RunService.RenderStepped:Connect(function()
	local islands = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Islands")
	if not islands then
		return
	end
	local now = workspace:GetServerTimeNow()
	local clock = os.clock()
	for _, island in ipairs(islands:GetChildren()) do
		local eggs = island:FindFirstChild("NestEggs")
		if eggs then
			for _, egg in ipairs(eggs:GetChildren()) do
				local ends = egg:GetAttribute("Ends")
				local left = ends and ends - now
				if left and left < BUILD and left > -1 and Fx.near(egg.Position, 160) then
					local base = baseCFrames[egg]
					if not base then
						base = egg.CFrame
						baseCFrames[egg] = base
						egg.AncestryChanged:Connect(function(_, parent)
							if not parent then
								baseCFrames[egg] = nil
								glows[egg] = nil
							end
						end)
					end
					local k = math.clamp(1 - left / BUILD, 0, 1)
					local speed = 10 + 30 * k
					local angle = math.rad(4 + 16 * k) * math.sin(clock * speed)
					local hop = (k > 0.6) and math.abs(math.sin(clock * speed * 0.5)) * 0.35 * k or 0
					egg.CFrame = base * CFrame.new(0, hop, 0) * CFrame.Angles(angle * 0.6, 0, angle)
					local light = glows[egg]
					if not light then
						light = Instance.new("PointLight")
						light.Color = egg.Color
						light.Range = 10
						light.Parent = egg
						glows[egg] = light
					end
					light.Brightness = 3 * k * k
				end
			end
		end
	end
end)


-- Tagged (or zapped) thief: star burst and TAGGED! over their head.
function handlers.tag(info)
	if not Fx.near(info.pos, 160) then
		return
	end
	local color = info.reason == "zapped" and Color3.fromRGB(255, 225, 77) or Color3.fromRGB(255, 107, 107)
	Fx.burst(info.pos + Vector3.new(0, 2, 0), color, 30, 22, 1.1)
	Fx.ring(info.pos - Vector3.new(0, 2.5, 0), color, 2, 16, 0.5, 0.2)
	Fx.float(info.pos + Vector3.new(0, 5, 0), info.reason == "zapped" and "ZAPPED!" or "TAGGED!", color, true)
end

-- Rebirth: light column, white rings, big banner for the owner.
function handlers.rebirth(info)
	local mine = info.owner == player.UserId
	if not mine and not Fx.near(info.pos, 260) then
		return
	end
	local white = Color3.fromRGB(255, 250, 235)
	if mine then
		Fx.screenFlash(Color3.fromRGB(20, 15, 43), 0.7)
	end
	task.delay(0.25, function()
		Fx.pillar(info.pos, white, 160, 2.2)
		Fx.burst(info.pos + Vector3.new(0, 4, 0), Color3.fromRGB(255, 214, 80), 60, 34, 1.4)
		for i = 1, 3 do
			task.delay(i * 0.15, function()
				Fx.ring(info.pos + Vector3.new(0, 2.2, 0), white, 4, 50 + i * 12, 0.9, 0.15)
			end)
		end
		if mine then
			Fx.screenFlash(Color3.new(1, 1, 1), 0.8)
			Fx.shake(0.8, 0.6)
			Fx.banner("REBIRTH " .. tostring(info.rebirths), Color3.fromRGB(255, 214, 80), "x" .. tostring(info.mult) .. " coins forever")
		end
	end)
end

-- Bought something in the store: gold flash, confetti and a banner.
function handlers.purchase(info)
	local gold = Color3.fromRGB(255, 214, 80)
	Fx.screenFlash(gold, 0.35)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		Fx.burst(root.Position + Vector3.new(0, 3, 0), gold, 40, 26, 1.2)
		Fx.burst(root.Position + Vector3.new(0, 3, 0), Color3.fromRGB(255, 150, 190), 24, 22, 1)
		Fx.ring(root.Position - Vector3.new(0, 2.5, 0), gold, 3, 24, 0.6, 0.2)
	end
	Fx.banner("THANK YOU!", gold, tostring(info.name))
end

-- Someone caught a Mythical or "???" egg: everyone gets a banner.
function handlers.bigCatch(info)
	local secret = info.rarity == "???"
	local main = Fx.eggColors(info.egg)
	local color = secret and Color3.fromRGB(200, 230, 255) or main
	Fx.screenFlash(secret and Color3.new(1, 1, 1) or color, secret and 0.7 or 0.4)
	Fx.banner(secret and "? ? ?" or string.upper(info.rarity) .. "!", color, tostring(info.who) .. " caught a " .. tostring(info.egg) .. " egg!")
	if secret then
		Fx.shake(0.6, 0.8)
		-- A short glitch: the screen flickers in a few colours.
		for i, c in ipairs({ Color3.fromRGB(255, 60, 120), Color3.fromRGB(60, 220, 255), Color3.fromRGB(180, 90, 255) }) do
			task.delay(0.12 * i, Fx.screenFlash, c, 0.35)
		end
	end
end

fxEvent.OnClientEvent:Connect(function(kind, info)
	local handler = handlers[kind]
	if handler and type(info) == "table" then
		handler(info)
	end
end)
