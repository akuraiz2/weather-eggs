-- Plays effects the server asks for (catch, landing, nest drop ...).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fx = require(script.Parent:WaitForChild("Fx"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local fxEvent = remotes:WaitForChild("Fx")
local player = Players.LocalPlayer

local RARITY_SIZE = { Uncommon = 1.2, Rare = 1.5, Event = 2.2 }

local handlers = {}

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
	if rarity then
		local big = RARITY_SIZE[rarity]
		Fx.burst(info.pos, accent, 10 * big, 12, 0.7 * big)
		Fx.ring(ground, main, 2, 10 * big, 0.6, 0.2)
	end
	if rarity == "Event" then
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

fxEvent.OnClientEvent:Connect(function(kind, info)
	local handler = handlers[kind]
	if handler and type(info) == "table" then
		handler(info)
	end
end)
