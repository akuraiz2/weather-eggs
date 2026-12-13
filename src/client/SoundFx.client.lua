-- Hooks sounds onto what already happens: the server's Fx events, your
-- state (coins, steal alerts, bag full), weather events, every UI button,
-- plus background music, rain under the storm cloud and wind on Storm's
-- Edge. Also adds two small toggles (music / sounds) at the bottom-left.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rarity = require(Shared.Rarity)
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local M = Config.Map

local function near(pos, range)
	local cam = workspace.CurrentCamera
	return pos and cam and (cam.CFrame.Position - pos).Magnitude <= range
end

-- Server effects -------------------------------------------------------------
local handlers = {}

function handlers.catch(info)
	-- Rarer eggs pop a little lower and louder.
	local rank = Rarity.rank(Rarity.ofEgg(info.egg))
	Sfx.play("catch", { pitch = 1.15 - rank * 0.05, volume = 1 + rank * 0.05 })
	if rank >= 3 then
		task.delay(0.08, function()
			Sfx.play("rare", { volume = 0.5 + rank * 0.05 })
		end)
	end
end

function handlers.drop(info)
	if info.eggs and #info.eggs > 0 then
		Sfx.play("drop")
	end
	if (info.coins or 0) > 0 then
		task.delay(0.25, function()
			Sfx.play("coins")
		end)
	end
end

function handlers.hatch(info)
	local mine = info.owner == player.UserId
	if not mine and not near(info.pos, 80) then
		return
	end
	local rank = Rarity.rank(info.rarity)
	if mine then
		Sfx.play("crack")
	else
		Sfx.at("crack", info.pos, { volume = 0.8 })
	end
	if mine then
		task.delay(0.6, function()
			if rank >= 5 then
				Sfx.play("legendary")
			elseif rank >= 3 or info.shiny then
				Sfx.play("rare")
			else
				Sfx.play("catch", { pitch = 1.3 })
			end
		end)
	end
end

function handlers.bigCatch(info)
	Sfx.play("riser", { volume = info.rarity == "???" and 1.2 or 0.9 })
	task.delay(0.9, function()
		Sfx.play("legendary")
	end)
end

function handlers.rebirth(info)
	if info.owner == player.UserId then
		Sfx.play("riser")
		task.delay(0.4, function()
			Sfx.play("rebirth")
		end)
	elseif near(info.pos, 200) then
		Sfx.at("rebirth", info.pos, { volume = 0.6 })
	end
end

function handlers.purchase()
	Sfx.play("purchase")
	task.delay(0.2, function()
		Sfx.play("coins")
	end)
end

function handlers.tag(info)
	if near(info.pos, 120) then
		Sfx.at("warn", info.pos)
	end
end

function handlers.strike(info)
	if info.pos then
		Sfx.at("thunder", info.pos, { volume = 1.2 })
	end
end

remotes:WaitForChild("Fx").OnClientEvent:Connect(function(kind, info)
	local h = handlers[kind]
	if h and type(info) == "table" then
		h(info)
	end
end)

-- Your state: coin gains, a thief alert --------------------------------------
local lastCoins, lastAlert = nil, ""
remotes:WaitForChild("State").OnClientEvent:Connect(function(state)
	local coins = state.coins or 0
	-- Big jumps (daily gift, store packs) jingle; small income ticks don't.
	if lastCoins and coins - lastCoins > math.max(100, (state.rate or 0) * 5) then
		Sfx.play("coins", { pitch = 1.1 })
	end
	lastCoins = coins
	local alert = state.alert or ""
	if alert ~= "" and alert ~= lastAlert then
		Sfx.play("warn")
	end
	lastAlert = alert
end)

-- "Bag full!" and other refusals buzz.
remotes:WaitForChild("Toast").OnClientEvent:Connect(function(text)
	if type(text) == "string" and (text:find("full") or text:find("Not enough") or text:find("can't")) then
		Sfx.play("error")
	end
end)

-- Weather events: a riser when one starts; music steps back while it runs.
local function onEvent()
	local name = ReplicatedStorage:GetAttribute("EventName")
	if name and name ~= "" then
		Sfx.play("riser", { volume = 0.7 })
		Sfx.duck(Config.Sound.EventMusicDuck)
	else
		Sfx.duck(1)
	end
end
ReplicatedStorage:GetAttributeChangedSignal("EventName"):Connect(onEvent)

-- Every button in the HUD clicks -----------------------------------------------
local hooked = setmetatable({}, { __mode = "k" })
local function hook(obj)
	if obj:IsA("GuiButton") and not hooked[obj] then
		hooked[obj] = true
		obj.Activated:Connect(function()
			Sfx.play("click")
		end)
	end
end
local playerGui = player:WaitForChild("PlayerGui")
for _, d in ipairs(playerGui:GetDescendants()) do
	hook(d)
end
playerGui.DescendantAdded:Connect(hook)

-- World loops: rain under the storm cloud, wind out on Storm's Edge -------------
local rainPart = Instance.new("Part")
rainPart.Name = "RainSound"
rainPart.Anchored = true
rainPart.CanCollide = false
rainPart.CanQuery = false
rainPart.CanTouch = false
rainPart.Transparency = 1
rainPart.Size = Vector3.new(1, 1, 1)
rainPart.Position = Vector3.new(0, M.BaseY + 8, 0)
rainPart.Parent = workspace
Sfx.loop("rain", rainPart)

-- The wind follows you while you're past the Gale Isles (louder further out).
local windPart = rainPart:Clone()
windPart.Name = "WindSound"
windPart.Parent = workspace
local wind = Sfx.loop("wind", windPart)
local windBase = Config.Sound.Loops.wind.volume
RunService.Heartbeat:Connect(function()
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp or not wind then
		return
	end
	local flat = Vector3.new(hrp.Position.X, 0, hrp.Position.Z).Magnitude
	local out = math.clamp((flat - Config.Zones.Isles.Radius) / (Config.Zones.Edge.Radius - Config.Zones.Isles.Radius), 0, 1)
	wind.Volume = windBase * out
	windPart.Position = hrp.Position + Vector3.new(0, 6, 0)
end)

-- Cloud flashes rumble (Ambience sets this attribute on each flash).
workspace:GetAttributeChangedSignal("CloudFlash"):Connect(function()
	task.delay(0.3 + math.random() * 0.6, function()
		Sfx.at("rumble", Vector3.new(0, M.BaseY + M.StormCloudHeight, 0), { volume = 1, pitch = 0.9 + math.random() * 0.2 })
	end)
end)

-- Gusts on the plank paths (ZoneWind sets this on your character).
player.CharacterAdded:Connect(function(character)
	character:GetAttributeChangedSignal("Gust"):Connect(function()
		Sfx.play("gust")
	end)
end)
if player.Character then
	player.Character:GetAttributeChangedSignal("Gust"):Connect(function()
		Sfx.play("gust")
	end)
end

-- Music --------------------------------------------------------------------------
Sfx.startMusic()

-- Two small toggles bottom-left: music and sound effects.
local gui = Ui.hud()
local row = Instance.new("Frame")
row.Name = "SoundToggles"
row.BackgroundTransparency = 1
row.AnchorPoint = Vector2.new(0, 1)
row.Position = UDim2.new(0, 14, 1, -14)
row.Size = UDim2.fromOffset(160, 36)
row.Parent = gui
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 8)
layout.Parent = row

local function toggle(label, get, set)
	local b = Ui.button(row, label, Ui.CREAM, UDim2.fromOffset(76, 36))
	b.TextSize = 15
	local function refresh()
		local on = get()
		b.BackgroundColor3 = on and Ui.MINT or Color3.fromRGB(200, 190, 210)
		b.TextTransparency = on and 0 or 0.45
	end
	b.Activated:Connect(function()
		set(not get())
		refresh()
	end)
	refresh()
end
toggle("MUSIC", Sfx.musicIsOn, Sfx.setMusic)
toggle("SFX", Sfx.effectsAreOn, Sfx.setEffects)
