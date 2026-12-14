-- Settings panel (⚙) and the speaker button, top-left under the money.
-- Speaker: mute everything / unmute back to your Music and SFX choices
-- (sets the HUD attribute "Muted"; SoundFx listens). Settings: each row
-- saves through PlayerSettings (the server checks every value).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Ui = require(script.Parent:WaitForChild("Ui"))
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))

local T = Ui.Theme
local gui = Ui.hud()

-- Top-left row: speaker + Settings.
local row = Instance.new("Frame")
row.Name = "SoundToggles"
row.BackgroundTransparency = 1
row.Size = UDim2.fromOffset(200, 36)
row.LayoutOrder = 9
local topLeft = gui:WaitForChild("TopLeft", 10)
row.Parent = topLeft or gui
local rowLayout = Instance.new("UIListLayout")
rowLayout.FillDirection = Enum.FillDirection.Horizontal
rowLayout.Padding = UDim.new(0, 8)
rowLayout.Parent = row

local speaker = Ui.button(row, "♪ ON", T.Mint, UDim2.fromOffset(72, 36))
speaker.TextSize = 15
local function drawSpeaker()
	local muted = gui:GetAttribute("Muted") == true
	speaker.Text = muted and "♪ OFF" or "♪ ON"
	speaker.BackgroundColor3 = muted and Color3.fromRGB(200, 190, 210) or T.Mint
end
speaker.Activated:Connect(function()
	gui:SetAttribute("Muted", not gui:GetAttribute("Muted"))
	drawSpeaker()
end)
drawSpeaker()

local open = Ui.button(row, "⚙ Settings", T.Cream, UDim2.fromOffset(112, 36))
open.TextSize = 15

-- Panel ---------------------------------------------------------------------
local panel = Ui.panel("Settings", 520, 500, "SETTINGS", T.Sky)
panel.sub.Text = "Saved to your account. These change this game only, not Roblox's own graphics."

local list = Instance.new("Frame")
list.BackgroundTransparency = 1
list.Size = UDim2.fromScale(1, 1)
list.ZIndex = 32
list.Parent = panel.body
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local refreshers = {}
local function rowFrame(order, label, hint)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 44)
	f.LayoutOrder = order
	f.BackgroundColor3 = T.White
	f.ZIndex = 33
	Ui.round(f, UDim.new(0, 12), 2)
	f.Parent = list
	local name = Ui.label(f, label, 17)
	name.Position = UDim2.fromOffset(14, 2)
	name.Size = UDim2.new(1, -190, 0, 24)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.ZIndex = 34
	local sub = Ui.label(f, hint, 12, Ui.SUB, Enum.Font.GothamMedium)
	sub.Position = UDim2.fromOffset(14, 24)
	sub.Size = UDim2.new(1, -190, 0, 16)
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.ZIndex = 34
	return f
end

local function toggleRow(order, key, label, hint)
	local f = rowFrame(order, label, hint)
	local b = Ui.button(f, "", T.Mint, UDim2.fromOffset(92, 32))
	b.Position = UDim2.new(1, -102, 0.5, -16)
	b.TextSize = 15
	b.ZIndex = 34
	local function refresh()
		local on = PlayerSettings.get(key)
		b.Text = on and "ON" or "OFF"
		b.BackgroundColor3 = on and T.Mint or Color3.fromRGB(210, 200, 220)
	end
	b.Activated:Connect(function()
		PlayerSettings.set(key, not PlayerSettings.get(key))
	end)
	refreshers[key] = refresh
	refresh()
end

local function choiceRow(order, key, label, hint)
	local f = rowFrame(order, label, hint)
	local options = Config.Settings[key].options
	local b = Ui.button(f, "", T.Sky, UDim2.fromOffset(120, 32))
	b.Position = UDim2.new(1, -130, 0.5, -16)
	b.TextSize = 15
	b.ZIndex = 34
	local function refresh()
		b.Text = tostring(PlayerSettings.get(key))
	end
	b.Activated:Connect(function()
		local at = table.find(options, PlayerSettings.get(key)) or 1
		PlayerSettings.set(key, options[at % #options + 1])
	end)
	refreshers[key] = refresh
	refresh()
end

local function sliderRow(order, key, label, hint)
	local f = rowFrame(order, label, hint)
	local spec = Config.Settings[key]
	local minus = Ui.button(f, "–", T.Cream, UDim2.fromOffset(36, 32))
	minus.Position = UDim2.new(1, -170, 0.5, -16)
	minus.ZIndex = 34
	local value = Ui.label(f, "", 16)
	value.Position = UDim2.new(1, -130, 0, 0)
	value.Size = UDim2.fromOffset(76, 44)
	value.ZIndex = 34
	local plus = Ui.button(f, "+", T.Cream, UDim2.fromOffset(36, 32))
	plus.Position = UDim2.new(1, -50, 0.5, -16)
	plus.ZIndex = 34
	local function refresh()
		value.Text = math.floor(PlayerSettings.get(key) * 100 + 0.5) .. "%"
	end
	minus.Activated:Connect(function()
		PlayerSettings.set(key, math.max(spec.min, PlayerSettings.get(key) - spec.step))
	end)
	plus.Activated:Connect(function()
		PlayerSettings.set(key, math.min(spec.max, PlayerSettings.get(key) + spec.step))
	end)
	refreshers[key] = refresh
	refresh()
end

toggleRow(1, "music", "Music", "Calm background music")
toggleRow(2, "sfx", "Sound effects", "Chimes, coins, catches")
sliderRow(3, "uiScale", "UI size", "Makes buttons and panels bigger or smaller")
choiceRow(4, "effects", "Game effects", "Particles and sparkles. Auto picks for your device")
toggleRow(5, "cameraShake", "Camera shake", "Shakes on lightning and big moments")
toggleRow(6, "otherPets", "Show other pets", "Other players' pets following them")
toggleRow(7, "reducedMotion", "Reduced motion", "No flashes, no bouncing panels")
toggleRow(8, "popups", "Coin pop-ups", "Floating +coins numbers")

PlayerSettings.changed:Connect(function(key)
	if refreshers[key] then
		refreshers[key]()
	end
end)
open.Activated:Connect(function()
	panel.toggle()
end)
