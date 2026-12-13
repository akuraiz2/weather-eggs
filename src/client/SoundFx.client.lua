-- Hooks sounds onto what already happens: the server's Fx events, your
-- state (coins, steal alerts, bag full), weather events, every UI button,
-- plus background music and wind on Storm's Edge. Kept sparse on purpose:
-- only your own actions and big moments make sound. Also adds two small toggles (music / sounds) at the bottom-left.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rarity = require(Shared.Rarity)
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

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
	if rank >= 5 then -- only Legendary and up get a sting
		task.delay(0.08, function()
			Sfx.play("rare")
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
	if not mine then
		return -- other people's hatches stay quiet
	end
	Sfx.play("crack")
	if rank >= 5 or info.shiny then
		task.delay(0.6, function()
			Sfx.play(rank >= 5 and "legendary" or "rare")
		end)
	end
end

function handlers.bigCatch(info)
	if info.rarity == "???" then
		Sfx.play("legendary")
	end
end

function handlers.rebirth(info)
	if info.owner == player.UserId then
		Sfx.play("rebirth")
	end
end

-- Merge: the soft chime, a little higher for a Grand pet, plus a second
-- soft note for Grand ones. Music dips under it.
function handlers.merge(info)
	local grand = type(info.id) == "string" and info.id:find("#3$") ~= nil
	Sfx.dip(0.8)
	Sfx.play("merge", { pitch = grand and 1.15 or 1.0 })
	if grand then
		task.delay(0.18, function()
			Sfx.play("merge", { pitch = 1.3, volume = 0.7 })
		end)
	end
end

-- Index milestone: the same soft chime, a touch brighter, music dips.
function handlers.milestone()
	Sfx.dip(0.8)
	Sfx.play("merge", { pitch = 1.1 })
	task.delay(0.16, function()
		Sfx.play("merge", { pitch = 1.25, volume = 0.6 })
	end)
end

handlers.goal = handlers.milestone -- event, daily and weekly goals
handlers.unlock = handlers.milestone -- a new egg area opened

function handlers.purchase()
	Sfx.play("purchase")
end

function handlers.tag(info)
	if near(info.pos, 60) then
		Sfx.at("warn", info.pos, { volume = 0.7 })
	end
end

function handlers.strike(info)
	if info.pos then
		Sfx.at("thunder", info.pos)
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
	if lastCoins and coins - lastCoins > math.max(1000, (state.rate or 0) * 60) then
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

-- Weather events: the music steps back a little while one runs.
local function onEvent()
	local name = ReplicatedStorage:GetAttribute("EventName")
	Sfx.duck((name and name ~= "") and Config.Sound.EventMusicDuck or 1)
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
-- Panels (shop, store, pets...) make a soft "open" sound when they appear.
local function hookPanel(obj)
	if obj:IsA("Frame") and obj:GetAttribute("Dialog") and not hooked[obj] then
		hooked[obj] = true
		Sfx.play("open") -- dialogs appear already visible
		return
	end
	if obj:IsA("Frame") and (obj:GetAttribute("BigPanel") or obj.Name == "Shop") and not hooked[obj] then
		hooked[obj] = true
		obj:GetPropertyChangedSignal("Visible"):Connect(function()
			if obj.Visible then
				Sfx.play("open")
			end
		end)
	end
end
local oldHook = hook
hook = function(obj)
	oldHook(obj)
	hookPanel(obj)
end
for _, d in ipairs(playerGui:GetDescendants()) do
	hook(d)
end
playerGui.DescendantAdded:Connect(hook)

-- World loop: wind out on Storm's Edge only (no constant rain bed).
-- The wind follows you while you're past the Gale Isles (louder further out).
local windPart = Instance.new("Part")
windPart.Name = "WindSound"
windPart.Anchored = true
windPart.CanCollide = false
windPart.CanQuery = false
windPart.CanTouch = false
windPart.Transparency = 1
windPart.Size = Vector3.new(1, 1, 1)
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
row.Size = UDim2.fromOffset(160, 36)
-- In the top-left stack (under the money), clear of the phone thumbstick.
local topLeft = gui:WaitForChild("TopLeft", 10)
row.LayoutOrder = 9
row.Parent = topLeft or gui
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 8)
layout.Parent = row

-- Music and sounds follow the saved settings (these pills move into the
-- Settings panel in the HUD redesign).
local apply = { music = Sfx.setMusic, sfx = Sfx.setEffects }
local refreshers = {}
local function toggle(label, key)
	local b = Ui.button(row, label, Ui.CREAM, UDim2.fromOffset(76, 36))
	b.TextSize = 15
	local function refresh()
		local on = PlayerSettings.get(key)
		b.BackgroundColor3 = on and Ui.MINT or Color3.fromRGB(200, 190, 210)
		b.TextTransparency = on and 0 or 0.45
	end
	refreshers[key] = refresh
	b.Activated:Connect(function()
		PlayerSettings.set(key, not PlayerSettings.get(key))
	end)
	refresh()
end
toggle("MUSIC", "music")
toggle("SFX", "sfx")
for key, set in pairs(apply) do
	set(PlayerSettings.get(key))
end
PlayerSettings.changed:Connect(function(key, value)
	if apply[key] then
		apply[key](value)
	end
	if refreshers[key] then
		refreshers[key]()
	end
end)
