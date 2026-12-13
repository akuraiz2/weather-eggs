-- Client: shows the HUD. It never decides coins or rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eggs = require(Shared.Eggs)
local Config = require(Shared.Config)
local Icons = require(Shared.Icons)
local Screen = require(script.Parent:WaitForChild("Screen")) -- layout mode and scales
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")
local toastEvent = remotes:WaitForChild("Toast")

local INK = Color3.fromRGB(20, 15, 43)
local YOLK = Color3.fromRGB(255, 201, 60)
local CREAM = Color3.fromRGB(255, 244, 220)
local EMPTY = Color3.fromRGB(60, 56, 90)

local gui = Instance.new("ScreenGui")
gui.Name = "WeatherEggsHUD"
gui.ResetOnSpawn = false
-- Keep buttons out from under phone notches and the home bar.
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")
player.PlayerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor -- the HUD is made for landscape

-- 1234 -> "1,234"; 1234567 -> "1.23M". Keeps big numbers readable.
local function short(n)
	n = math.floor(n or 0)
	local units = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" } }
	for _, u in ipairs(units) do
		if n >= u[1] then
			return string.format("%.2f", n / u[1]):gsub("%.?0+$", "") .. u[2]
		end
	end
	local s = tostring(n)
	repeat
		local k
		s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return s
end

-- Rounded corners, a thick ink outline, and a soft top-to-bottom sheen so
-- every pill and button looks like a glossy sticker.
local function round(obj, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius or UDim.new(0.5, 0)
	corner.Parent = obj
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3.5
	stroke.Color = INK
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = obj
	if not obj:FindFirstChildOfClass("UIGradient") then
		local sheen = Instance.new("UIGradient")
		sheen.Rotation = 90
		sheen.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(245, 245, 245)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(226, 226, 234)),
		})
		sheen.Parent = obj
	end
end

-- A rounded "sticker" pill with a thick outline.
local function pill(name, pos, size, color)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = color
	round(f)
	f.Parent = gui
	return f
end

local function text(parent, value, size, color)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -24, 1, 0)
	t.Position = UDim2.new(0, 12, 0, 0)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextSize = size
	t.TextColor3 = color or INK
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Text = value
	t.Parent = parent
	return t
end

local coinsPill = pill("Coins", UDim2.new(0, 16, 0, 16), UDim2.new(0, 200, 0, 52), YOLK)
local coinsText = text(coinsPill, "...", 28)

-- Put an icon at the left of a pill or button and push its text right.
local function iconLeft(holder, label, name, size)
	local icon = Icons.make(name, UDim2.new(0, size, 0, size), UDim2.new(0, 8, 0.5, -size / 2))
	if not icon then
		return
	end
	icon.ZIndex = holder.ZIndex + 1
	icon.Parent = holder
	if label then
		label.Position = UDim2.new(0, size + 14, 0, 0)
		label.Size = UDim2.new(1, -(size + 24), 1, 0)
	else
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, size + 8)
		pad.Parent = holder
	end
end
iconLeft(coinsPill, coinsText, "coin", 38)

local islandPill = pill("Island", UDim2.new(0, 16, 0, 78), UDim2.new(0, 200, 0, 40), CREAM)
local islandText = text(islandPill, "Finding your island...", 18)

local MINT = Color3.fromRGB(91, 227, 176)
local ratePill = pill("Rate", UDim2.new(0, 16, 0, 128), UDim2.new(0, 200, 0, 40), MINT)
local rateText = text(ratePill, "+0 / sec", 20)

-- Multiplier badge next to the income pill (so long numbers never clip).
local multPill = pill("Mult", UDim2.new(), UDim2.new(0, 70, 0, 40), YOLK)
local multText = text(multPill, "x1", 18)
multText.TextXAlignment = Enum.TextXAlignment.Center
multText.Position = UDim2.new(0, 6, 0, 0)
multText.Size = UDim2.new(1, -12, 1, 0)

-- Active Robux boosts: small chips with a countdown under the income pill.
local boostRow = Instance.new("Frame")
boostRow.Name = "Boosts"
boostRow.BackgroundTransparency = 1
boostRow.AutomaticSize = Enum.AutomaticSize.XY
boostRow.Size = UDim2.new()
local boostLayout = Instance.new("UIListLayout")
boostLayout.FillDirection = Enum.FillDirection.Horizontal
boostLayout.Padding = UDim.new(0, 6)
boostLayout.Parent = boostRow
local boostChips = {} -- key -> { frame, label, ends }

local nestPill = pill("NestInfo", UDim2.new(0, 16, 0, 178), UDim2.new(0, 200, 0, 40), CREAM)
local nestText = text(nestPill, "Hatching 0/3  ·  Pets 0/8", 18)

-- Bag: one egg-shaped slot per space, filled with the egg's colour.
local bagFrame = pill("Bag", UDim2.new(0.5, -170, 1, -96), UDim2.new(0, 340, 0, 64), INK)
local bagLabel = text(bagFrame, "Bag", 18, CREAM)
bagLabel.Size = UDim2.new(0, 70, 1, 0)
local slots = Instance.new("Frame")
slots.BackgroundTransparency = 1
slots.Position = UDim2.new(0, 100, 0, 10)
slots.Size = UDim2.new(1, -116, 1, -20)
slots.Parent = bagFrame
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 6)
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Parent = slots

-- "Heavy" chip above the bag: rare eggs slow you until you get them home.
local heavyPill = Instance.new("Frame")
heavyPill.Name = "Heavy"
heavyPill.AnchorPoint = Vector2.new(0.5, 1)
heavyPill.Position = UDim2.new(0.5, 0, 0, -6)
heavyPill.Size = UDim2.new(0, 190, 0, 28)
heavyPill.BackgroundColor3 = Color3.fromRGB(255, 170, 90)
heavyPill.Visible = false
round(heavyPill)
heavyPill.Parent = bagFrame
local heavyText = text(heavyPill, "", 15)
heavyText.TextXAlignment = Enum.TextXAlignment.Center
local carryBonus = 0

local bagSignature = ""
local function drawBag(bag, bagSize)
	-- Only rebuild when the bag changed (the state arrives every second).
	local sig = bagSize .. ":" .. table.concat(bag, ",")
	if sig == bagSignature then
		return
	end
	bagSignature = sig
	for _, child in ipairs(slots:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for i = 1, bagSize do
		local slot = Instance.new("Frame")
		slot.Size = UDim2.new(0, 30, 0, 38)
		local name = bag[i]
		local egg = name and Eggs.byName(name)
		slot.BackgroundColor3 = egg and Color3.fromRGB(egg.color[1], egg.color[2], egg.color[3]) or EMPTY
		local eggIcon = egg and Icons.make(Icons.forEgg(name), UDim2.new(1, 6, 1, 6), UDim2.new(0, -3, 0, -3))
		if eggIcon then
			slot.BackgroundColor3 = EMPTY
			eggIcon.ZIndex = 3
			eggIcon.Parent = slot
		end
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = slot
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 2
		stroke.Color = CREAM
		stroke.Parent = slot
		slot.LayoutOrder = i
		slot.Parent = slots
	end
	bagLabel.Text = string.format("BAG %d/%d", #bag, bagSize)
	local slow = Eggs.slowdown(bag, carryBonus, Config.Move.WalkSpeed)
	heavyPill.Visible = slow >= 0.3
	heavyText.Text = string.format("HEAVY BAG  -%s speed", (string.format("%.1f", slow):gsub("%.0$", "")))
	-- Widen the bar to fit bigger bags later.
	local width = 116 + bagSize * 36
	bagFrame.Size = UDim2.new(0, width, 0, 64)
	bagFrame.AnchorPoint = Vector2.new(0.5, 1)
	bagFrame.Position = UDim2.new(0.5, 0, 1, -20)
end

-- Toast: a short message that pops up, then fades.
-- Toasts: short messages that stack (newest on top), pop in, then fade.
local toast = Instance.new("Frame") -- holder; each message is its own pill
toast.Name = "Toasts"
toast.BackgroundTransparency = 1
toast.Size = UDim2.new(0, 440, 0, 0)
toast.AutomaticSize = Enum.AutomaticSize.Y
toast.Parent = gui
local toastList = Instance.new("UIListLayout")
toastList.Padding = UDim.new(0, 6)
toastList.HorizontalAlignment = Enum.HorizontalAlignment.Center
toastList.SortOrder = Enum.SortOrder.LayoutOrder
toastList.Parent = toast
local toastOrder = 0
local MAX_TOASTS = 3

toastEvent.OnClientEvent:Connect(function(message)
	toastOrder -= 1 -- newest first
	local items = {}
	for _, c in ipairs(toast:GetChildren()) do
		if c:IsA("Frame") then
			table.insert(items, c)
		end
	end
	table.sort(items, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = MAX_TOASTS, #items do
		items[i]:Destroy()
	end
	local item = Instance.new("Frame")
	item.Size = UDim2.new(0, 440, 0, 46)
	item.BackgroundColor3 = CREAM
	item.LayoutOrder = toastOrder
	round(item)
	local label = text(item, message, 22)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 22
	limit.Parent = label
	local pop = Instance.new("UIScale")
	pop.Scale = 0.6
	pop.Parent = item
	item.Parent = toast
	TweenService:Create(pop, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(2.4, function()
		if item.Parent then
			TweenService:Create(item, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(label, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			local stroke = item:FindFirstChildOfClass("UIStroke")
			if stroke then
				TweenService:Create(stroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
			end
			task.wait(0.32)
			item:Destroy()
		end
	end)
end)

-- Red banner (stolen egg / thief alert) and a nest shield timer.
local CORAL = Color3.fromRGB(255, 107, 107)
local alertPill = pill("Alert", UDim2.new(0.5, -260, 0, 16), UDim2.new(0, 520, 0, 52), CORAL)
alertPill.Visible = false
local alertText = text(alertPill, "", 22)
alertText.TextXAlignment = Enum.TextXAlignment.Center
alertText.TextScaled = true
local alertTextSize = Instance.new("UITextSizeConstraint")
alertTextSize.MaxTextSize = 22
alertTextSize.Parent = alertText

local shieldPill = pill("Shield", UDim2.new(0, 16, 0, 344), UDim2.new(0, 200, 0, 40), MINT)
shieldPill.Visible = false
local shieldText = text(shieldPill, "", 18)

-- Shop: a button (or Q) opens a panel; each row asks the server to buy.
local UserInputService = game:GetService("UserInputService")
local buyEvent = remotes:WaitForChild("Buy")

local shopButton = Instance.new("TextButton")
shopButton.Name = "ShopButton"
shopButton.Position = UDim2.new(0, 16, 0, 228)
shopButton.Size = UDim2.new(0, 200, 0, 48)
shopButton.BackgroundColor3 = YOLK
shopButton.Font = Enum.Font.FredokaOne
shopButton.TextSize = 24
shopButton.TextColor3 = INK
shopButton.Text = "SHOP (Q)"
iconLeft(shopButton, nil, "icon_shop", 34)
round(shopButton)
shopButton.Parent = gui

-- The coin shop: a header with your coins, section tabs, and item cards
-- with level pips. Items come from the server (Hatch.shopList).
local SHOP_W, SHOP_H = 600, 540
local SECTIONS = {
	{ key = "Gear", label = "GEAR", color = Color3.fromRGB(120, 200, 255) },
	{ key = "Nest", label = "NEST", color = Color3.fromRGB(255, 170, 120) },
	{ key = "Island", label = "ISLAND", color = Color3.fromRGB(91, 227, 176) },
	{ key = "Clouds", label = "CLOUDS", color = Color3.fromRGB(190, 160, 255) },
	{ key = "Rebirth", label = "REBIRTH", color = Color3.fromRGB(255, 120, 150) },
}
local SECTION_NOTE = {
	Gear = "Carry more, walk faster, run longer. Reset on rebirth.",
	Nest = "Hatch more eggs at once, and faster. Reset on rebirth.",
	Island = "Permanent: kept when you rebirth. More pet spots, prettier island, more shinies.",
	Clouds = "Put clouds over your island: matching eggs hatch 2x faster.",
	Rebirth = "Start over for a bigger coin multiplier forever.",
}
local ITEM_ICON = {
	bag = "icon_bag", speed = "icon_upgrade", stamina = "icon_upgrade", nest = "icon_eggs",
	warm = "egg_sun", island = "icon_pets", luck = "sparkle", rebirth = "icon_upgrade",
}
local shopSection = "Gear"

local panel = Instance.new("Frame")
panel.Name = "Shop"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.Size = UDim2.new(0, SHOP_W, 0, SHOP_H)
panel.BackgroundColor3 = CREAM
panel.Visible = false
round(panel, UDim.new(0, 26))
panel.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = panel

-- Header band.
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 70)
header.BackgroundColor3 = YOLK
round(header, UDim.new(0, 26))
header.Parent = panel
local headerIcon = Icons.make("icon_shop", UDim2.new(0, 52, 0, 52), UDim2.new(0, 14, 0.5, -26))
if headerIcon then
	headerIcon.Parent = header
end
local title = text(header, "SHOP", 34)
title.Size = UDim2.new(0, 200, 1, 0)
title.Position = UDim2.new(0, headerIcon and 74 or 20, 0, 0)

local wallet = Instance.new("Frame")
wallet.Size = UDim2.new(0, 170, 0, 42)
wallet.Position = UDim2.new(1, -240, 0.5, -21)
wallet.BackgroundColor3 = CREAM
round(wallet)
wallet.Parent = header
local walletIcon = Icons.make("coin", UDim2.new(0, 30, 0, 30), UDim2.new(0, 8, 0.5, -15))
if walletIcon then
	walletIcon.Parent = wallet
end
local walletText = text(wallet, "0", 22)
walletText.Position = UDim2.new(0, 44, 0, 0)
walletText.Size = UDim2.new(1, -52, 1, 0)

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 46, 0, 46)
close.Position = UDim2.new(1, -60, 0.5, -23)
close.BackgroundColor3 = Color3.fromRGB(255, 107, 107)
close.Font = Enum.Font.FredokaOne
close.TextSize = 24
close.TextColor3 = INK
close.Text = "X"
round(close)
close.Parent = header

-- Section tabs.
local tabs = Instance.new("Frame")
tabs.BackgroundTransparency = 1
tabs.Position = UDim2.new(0, 16, 0, 82)
tabs.Size = UDim2.new(1, -32, 0, 40)
tabs.Parent = panel
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.Padding = UDim.new(0, 8)
tabLayout.Parent = tabs
local tabButtons = {}

local note = text(panel, "", 15)
note.Font = Enum.Font.GothamMedium
note.TextColor3 = Color3.fromRGB(74, 63, 107)
note.TextXAlignment = Enum.TextXAlignment.Center
note.Position = UDim2.new(0, 16, 0, 126)
note.Size = UDim2.new(1, -32, 0, 22)

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.new(0, 16, 0, 154)
list.Size = UDim2.new(1, -32, 1, -170)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = panel
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Parent = list
local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 4)
listPad.PaddingBottom = UDim.new(0, 8)
listPad.Parent = list

local lastShop = {}
local coins = 0
local shownSignature = ""
local drawShop

local function sectionColor(key)
	for _, s in ipairs(SECTIONS) do
		if s.key == key then
			return s.color
		end
	end
	return YOLK
end

for i, s in ipairs(SECTIONS) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 98, 1, 0)
	b.LayoutOrder = i
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 17
	b.TextColor3 = INK
	b.Text = s.label
	round(b)
	b.Parent = tabs
	tabButtons[s.key] = b
	b.Activated:Connect(function()
		shopSection = s.key
		list.CanvasPosition = Vector2.zero
		drawShop()
	end)
end

-- A row of small squares: filled = levels bought.
local function pips(parent, level, max, color, pos)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Position = pos
	row.Size = UDim2.new(0, max * 16, 0, 12)
	row.Parent = parent
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 4)
	l.Parent = row
	for k = 1, max do
		local p = Instance.new("Frame")
		p.Size = UDim2.new(0, 12, 0, 12)
		p.BackgroundColor3 = k <= level and color or Color3.fromRGB(225, 220, 232)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 3)
		c.Parent = p
		local st = Instance.new("UIStroke")
		st.Thickness = 1.5
		st.Color = INK
		st.Parent = p
		p.Parent = row
	end
end

drawShop = function()
	walletText.Text = short(coins)
	for key, b in pairs(tabButtons) do
		local on = key == shopSection
		b.BackgroundColor3 = on and sectionColor(key) or Color3.fromRGB(235, 228, 214)
		b.TextTransparency = on and 0 or 0.35
	end
	note.Text = SECTION_NOTE[shopSection] or ""
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local color = sectionColor(shopSection)
	local order = 0
	for _, item in ipairs(lastShop) do
		if (item.cat or "Gear") == shopSection then
			order += 1
			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -12, 0, 84)
			card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			card.LayoutOrder = order
			round(card, UDim.new(0, 18))
			card.Parent = list

			-- Coloured icon tile.
			local tile = Instance.new("Frame")
			tile.Size = UDim2.new(0, 64, 0, 64)
			tile.Position = UDim2.new(0, 10, 0.5, -32)
			tile.BackgroundColor3 = color
			round(tile, UDim.new(0, 14))
			tile.Parent = card
			local iconName = ITEM_ICON[item.id]
				or (string.sub(item.id, 1, 6) == "cloud_" and ("cloud_" .. string.lower(string.sub(item.id, 7))))
			local icon = iconName and Icons.make(iconName, UDim2.new(0, 52, 0, 52), UDim2.new(0.5, -26, 0.5, -26))
			if icon then
				icon.Parent = tile
			end

			local left = 86
			local name = text(card, item.name, 21)
			name.Size = UDim2.new(1, -left - 150, 0, 28)
			name.Position = UDim2.new(0, left, 0, 6)
			if item.max then
				local lv = text(card, "Lv " .. item.level .. "/" .. item.max, 14, Color3.fromRGB(120, 110, 150))
				lv.Size = UDim2.new(0, 70, 0, 16)
				lv.Position = UDim2.new(0, left, 0, 36)
				pips(card, item.level, item.max, color, UDim2.new(0, left + 66, 0, 38))
			end
			local desc = text(card, item.desc, 14)
			desc.Font = Enum.Font.GothamMedium
			desc.TextWrapped = true
			desc.TextColor3 = Color3.fromRGB(74, 63, 107)
			desc.TextYAlignment = Enum.TextYAlignment.Top
			desc.Size = UDim2.new(1, -left - 150, 0, 30)
			desc.Position = UDim2.new(0, left, 0, item.max and 54 or 36)

			local canAfford = coins >= item.price
			local button = Instance.new("TextButton")
			button.Size = UDim2.new(0, 128, 0, 50)
			button.Position = UDim2.new(1, -140, 0.5, -25)
			button.Font = Enum.Font.FredokaOne
			button.TextSize = 21
			button.TextColor3 = INK
			local function idle()
				if item.blocked then
					button.Text = string.upper(item.blocked)
					button.BackgroundColor3 = Color3.fromRGB(200, 196, 210)
					button.AutoButtonColor = false
				else
					button.Text = "   " .. short(item.price)
					button.BackgroundColor3 = canAfford and YOLK or Color3.fromRGB(230, 220, 200)
					button.TextTransparency = canAfford and 0 or 0.35
				end
			end
			idle()
			round(button)
			button.Parent = card
			if not item.blocked then
				local coinIcon = Icons.make("coin", UDim2.new(0, 26, 0, 26), UDim2.new(0, 10, 0.5, -13))
				if coinIcon then
					coinIcon.Parent = button
				end
			end
			button.Activated:Connect(function()
				if item.blocked then
					return
				end
				-- Big choices (rebirth) need a second tap within 3 seconds.
				if item.confirm and button:GetAttribute("Armed") ~= true then
					button:SetAttribute("Armed", true)
					button.Text = "Sure?"
					button.BackgroundColor3 = Color3.fromRGB(255, 107, 107)
					task.delay(3, function()
						if button.Parent then
							button:SetAttribute("Armed", false)
							idle()
						end
					end)
					return
				end
				buyEvent:FireServer(item.id)
			end)
		end
	end
end

-- Panels spring open from small and shrink away when closed.
local function animatePanel(frame, uiScale, open, w, h)
	local view = workspace.CurrentCamera.ViewportSize
	local fit = math.min(1, (view.X - 32) / w, (view.Y - 40) / h)
	if open then
		frame.Visible = true
		uiScale.Scale = fit * 0.75
		TweenService:Create(uiScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit }):Play()
	else
		local t = TweenService:Create(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = fit * 0.7 })
		t:Play()
		t.Completed:Once(function()
			if uiScale.Scale <= fit * 0.71 then
				frame.Visible = false
			end
		end)
	end
end

local shopOpen = false
local function toggleShop()
	shopOpen = not shopOpen
	animatePanel(panel, scale, shopOpen, SHOP_W, SHOP_H)
	if shopOpen then
		drawShop()
	end
end

shopButton.Activated:Connect(toggleShop)
close.Activated:Connect(toggleShop)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.Q then
		toggleShop()
	end
end)

-- Coins roll up to the new number; the pill bumps on a big gain.
local shownCoins = nil
local rollId = 0
local function setCoins(target)
	if shownCoins == nil or target < shownCoins then
		shownCoins = target
		coinsText.Text = short(target)
		return
	end
	if target == shownCoins then
		return
	end
	rollId += 1
	local myId, from = rollId, shownCoins
	local gain = target - from
	if gain >= 10 then
		local bump = coinsPill:FindFirstChild("RollScale") or Instance.new("UIScale")
		bump.Name = "RollScale"
		bump.Parent = coinsPill
		bump.Scale = 1.08
		TweenService:Create(bump, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	task.spawn(function()
		local start, time = os.clock(), math.clamp(gain / 200, 0.15, 0.6)
		while rollId == myId do
			local a = math.min(1, (os.clock() - start) / time)
			shownCoins = math.floor(from + gain * (1 - (1 - a) ^ 3))
			coinsText.Text = short(shownCoins)
			if a >= 1 then
				break
			end
			task.wait()
		end
	end)
end

-- Red pulsing screen edge while someone has your egg (gold while you carry one).
local vignette = Instance.new("Frame")
vignette.Name = "Vignette"
vignette.Size = UDim2.new(1, -72, 1, -72) -- the stroke is drawn outside the frame,
vignette.Position = UDim2.new(0, 36, 0, 36) -- so inset it by its thickness
vignette.BackgroundTransparency = 1
vignette.Visible = false
vignette.ZIndex = 0
local vStroke = Instance.new("UIStroke")
vStroke.Thickness = 36
vStroke.Transparency = 0.5
vStroke.Parent = vignette
vignette.Parent = gui
local vTween
local function setVignette(alert)
	local on = alert ~= ""
	if on == vignette.Visible then
		return
	end
	vignette.Visible = on
	if vTween then
		vTween:Cancel()
		vTween = nil
	end
	if on then
		vStroke.Color = string.find(alert, "has your egg") and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(255, 201, 60)
		vStroke.Transparency = 0.8
		vTween = TweenService:Create(vStroke, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.35 })
		vTween:Play()
	end
end

local onIndex -- set by the index panel below
local onGuide -- set by the new-player guide below
stateEvent.OnClientEvent:Connect(function(state)
	coins = state.coins
	walletText.Text = short(coins)
	setCoins(state.coins)
	if state.island and state.island > 0 then
		islandText.Text = "Island " .. tostring(state.island)
			.. ((state.streak or 0) > 0 and ("  ·  Day " .. state.streak .. " streak") or "")
	else
		islandText.Text = "Server full: no free island"
	end
	if (state.carry or 0) ~= carryBonus then
		carryBonus = state.carry or 0
		bagSignature = "" -- redraw the heavy chip with the new carry bonus
	end
	drawBag(state.bag or {}, state.bagSize or 0)
	local mult = state.multiplier or 1
	local rate = state.rate or 0
	rateText.Text = "+" .. (rate >= 1000 and short(rate) or tostring(rate)) .. " / sec"
	multPill.Visible = mult > 1
	multText.Text = "x" .. (string.format("%.2f", mult):gsub("%.?0+$", ""))
	-- Boost chips: add new ones, update end times, drop finished ones.
	local boosts = state.store and state.store.boosts or {}
	for _, item in ipairs(Config.Store.Boosts) do
		local left = boosts[item.key]
		local chip = boostChips[item.key]
		if left and left > 0 then
			if not chip then
				local f = Instance.new("Frame")
				f.Size = UDim2.new(0, 132, 0, 30)
				f.BackgroundColor3 = Color3.fromRGB(item.color[1], item.color[2], item.color[3])
				round(f)
				local l = text(f, "", 14)
				l.TextXAlignment = Enum.TextXAlignment.Center
				l.Position = UDim2.new(0, 4, 0, 0)
				l.Size = UDim2.new(1, -8, 1, 0)
				f.Parent = boostRow
				chip = { frame = f, label = l, name = item.name }
				boostChips[item.key] = chip
			end
			chip.ends = os.clock() + left
		elseif chip then
			chip.frame:Destroy()
			boostChips[item.key] = nil
		end
	end
	if onIndex then
		onIndex(state)
	end
	if onGuide then
		onGuide(state)
	end
	alertPill.Visible = (state.alert or "") ~= ""
	setVignette(state.alert or "")
	alertText.Text = state.alert or ""
	shieldPill.Visible = (state.shield or 0) > 0
	shieldText.Text = "Nest shielded  " .. tostring(state.shield or 0) .. "s"
	nestText.Text = string.format("Hatching %d/%d  ·  Pets %d/%d", state.hatching or 0, state.nestSize or 0, state.pets or 0, state.maxPets or 0)
	-- Redraw the shop only when something on it changed, so buttons
	-- aren't rebuilt under your finger every second.
	lastShop = state.shop or {}
	local sig = {}
	for _, item in ipairs(lastShop) do
		table.insert(sig, item.id .. item.price .. (item.blocked or "") .. tostring(coins >= item.price))
	end
	local signature = table.concat(sig, "|")
	if panel.Visible and signature ~= shownSignature then
		shownSignature = signature
		drawShop()
	end
end)

-- Boost chips count down between state updates.
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, chip in pairs(boostChips) do
			local left = math.max(0, chip.ends - os.clock())
			chip.label.Text = string.format("%s  %d:%02d", chip.name, left // 60, left % 60)
		end
	end
end)

-- Weather event: top-right banner. Shows the running event and its time
-- left, or which event comes next. Times come from the server clock.
local Config = require(Shared.Config)
local eventPill = pill("Event", UDim2.new(1, -356, 0, 16), UDim2.new(0, 340, 0, 52), CREAM)
local eventText = text(eventPill, "", 20)
eventText.TextXAlignment = Enum.TextXAlignment.Center
eventText.TextScaled = true
eventText.TextWrapped = false -- one line: shrink to fit instead of wrapping
local eventTextSize = Instance.new("UITextSizeConstraint")
eventTextSize.MaxTextSize = 20
eventTextSize.Parent = eventText

local function eventInfo(name)
	for _, event in ipairs(Config.Events.List) do
		if event.name == name then
			return event
		end
	end
	return nil
end

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

task.spawn(function()
	while true do
		local t = workspace:GetServerTimeNow()
		local running = eventInfo(ReplicatedStorage:GetAttribute("EventName"))
		local nextName = ReplicatedStorage:GetAttribute("NextEvent")
		if running then
			local c = running.color
			eventPill.BackgroundColor3 = Color3.fromRGB(c[1], c[2], c[3])
			eventText.TextColor3 = INK
			eventText.Text = string.upper(running.name) .. "  ·  " .. clock((ReplicatedStorage:GetAttribute("EventEnds") or t) - t) .. " left"
			eventPill.Visible = true
		elseif nextName then
			eventPill.BackgroundColor3 = CREAM
			eventText.Text = "Next: " .. nextName .. "  ·  " .. clock((ReplicatedStorage:GetAttribute("NextAt") or t) - t)
			eventPill.Visible = true
		else
			eventPill.Visible = false
		end
		task.wait(0.25)
	end
end)

-- Come-back card: what pets earned while you were away and today's gift.
local rewardEvent = remotes:WaitForChild("Reward")

local card = Instance.new("Frame")
card.Name = "Reward"
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.new(0.5, 0, 0.5, 0)
card.Size = UDim2.new(0, 440, 0, 330)
card.BackgroundColor3 = CREAM
card.Visible = false
card.ZIndex = 20
round(card, UDim.new(0, 24))
card.Parent = gui

local cardScale = Instance.new("UIScale")
cardScale.Parent = card

local function cardLine(y, height, size, color)
	local t = text(card, "", size, color)
	t.Position = UDim2.new(0, 20, 0, y)
	t.Size = UDim2.new(1, -40, 0, height)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextWrapped = true
	t.ZIndex = 21
	return t
end

local cardTitle = cardLine(16, 40, 30)
local dailyIcon = Icons.make("icon_daily", UDim2.new(0, 56, 0, 56), UDim2.new(0, 14, 0, 8))
if dailyIcon then
	dailyIcon.ZIndex = 22
	dailyIcon.Parent = card
end
local cardAway = cardLine(70, 54, 19)
local cardGift = cardLine(130, 54, 19)
local cardNext = cardLine(190, 46, 15, Color3.fromRGB(110, 100, 140))

local okButton = Instance.new("TextButton")
okButton.Size = UDim2.new(0, 180, 0, 48)
okButton.Position = UDim2.new(0.5, -90, 1, -66)
okButton.BackgroundColor3 = YOLK
okButton.Font = Enum.Font.FredokaOne
okButton.TextSize = 24
okButton.TextColor3 = INK
okButton.Text = "Collect!"
okButton.ZIndex = 21
round(okButton)
okButton.Parent = card
okButton.Activated:Connect(function()
	card.Visible = false
end)

rewardEvent.OnClientEvent:Connect(function(r)
	task.delay(0.4, function()
		local Fx = require(script.Parent:WaitForChild("Fx"))
		local cam = workspace.CurrentCamera
		Fx.coinsToHud(cam.CFrame.Position + cam.CFrame.LookVector * 12, 14)
	end)
	cardTitle.Text = (r.offlineCoins or 0) > 0 and "Welcome back!" or "Daily gift!"
	if (r.offlineCoins or 0) > 0 then
		cardAway.Text = "Your pets earned " .. r.offlineCoins .. " coins while you were away (" .. r.offlineTime .. ")"
	else
		cardAway.Text = "Pets keep earning while you're away (up to " .. r.maxHours .. "h)"
	end
	if r.daily then
		-- 7-day calendar: the gift is claimed in the DAILY panel.
		cardGift.Text = r.gift or "Today's daily gift is already claimed"
		cardNext.Text = "Claim every day: day 7 is a Legendary egg. Miss a day and it starts over."
	else
		cardGift.Text = r.gift and ("Day " .. r.streak .. " streak gift: " .. r.gift) or ("Day " .. r.streak .. " streak. Today's gift is already claimed")
		cardNext.Text = "Come back tomorrow for " .. r.tomorrow .. ". Miss a day and the streak resets."
	end
	card.Visible = true
	local n = Screen.noticeScale -- smaller on phones
	cardScale.Scale = 0.6 * n
	TweenService:Create(cardScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = n }):Play()
end)

-- Index: every pet you've ever hatched. Each one boosts coins forever.
local Collection = require(Shared.Collection)
local PetCatalog = require(Shared.PetCatalog)
local GOLD = Color3.fromRGB(255, 214, 80)

local indexButton = Instance.new("TextButton")
indexButton.Name = "IndexButton"
indexButton.Position = UDim2.new(0, 16, 0, 286)
indexButton.Size = UDim2.new(0, 200, 0, 48)
indexButton.BackgroundColor3 = Color3.fromRGB(190, 160, 255)
indexButton.Font = Enum.Font.FredokaOne
indexButton.TextSize = 24
indexButton.TextColor3 = INK
indexButton.Text = "INDEX (I)"
iconLeft(indexButton, nil, "icon_pets", 34)
round(indexButton)
indexButton.Parent = gui

local indexPanel = Instance.new("Frame")
indexPanel.Name = "Index"
indexPanel.AnchorPoint = Vector2.new(0.5, 0.5)
indexPanel.Position = UDim2.new(0.5, 0, 0.5, 0)
indexPanel.Size = UDim2.new(0, 560, 0, 470)
indexPanel.BackgroundColor3 = CREAM
indexPanel.Visible = false
round(indexPanel, UDim.new(0, 24))
indexPanel.Parent = gui
local indexScale = Instance.new("UIScale")
indexScale.Parent = indexPanel

local indexTitle = text(indexPanel, "INDEX", 30)
indexTitle.Size = UDim2.new(1, -90, 0, 50)
indexTitle.Position = UDim2.new(0, 20, 0, 6)
local indexSub = text(indexPanel, "", 15)
indexSub.Font = Enum.Font.GothamMedium
indexSub.Size = UDim2.new(1, -40, 0, 22)
indexSub.Position = UDim2.new(0, 20, 0, 52)
indexSub.TextColor3 = Color3.fromRGB(74, 63, 107)

local indexClose = Instance.new("TextButton")
indexClose.Size = UDim2.new(0, 44, 0, 44)
indexClose.Position = UDim2.new(1, -58, 0, 12)
indexClose.BackgroundColor3 = CORAL
indexClose.Font = Enum.Font.FredokaOne
indexClose.TextSize = 24
indexClose.TextColor3 = INK
indexClose.Text = "X"
round(indexClose)
indexClose.Parent = indexPanel

-- Scrolls: there are more pets than fit on one screen.
local grid = Instance.new("ScrollingFrame")
grid.BackgroundTransparency = 1
grid.BorderSizePixel = 0
grid.Position = UDim2.new(0, 20, 0, 86)
grid.Size = UDim2.new(1, -30, 1, -100)
grid.ScrollBarThickness = 6
grid.ScrollBarImageColor3 = INK
grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
grid.CanvasSize = UDim2.new(0, 0, 0, 0)
grid.Parent = indexPanel
local gridPad = Instance.new("UIPadding")
gridPad.PaddingTop = UDim.new(0, 6)
gridPad.PaddingLeft = UDim.new(0, 4)
gridPad.PaddingBottom = UDim.new(0, 6)
gridPad.Parent = grid
local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 88, 0, 150)
gridLayout.CellPadding = UDim2.new(0, 8, 0, 12)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = grid

local lastIndex = {}
local function drawIndex()
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for i, id in ipairs(Collection.entries()) do
		local name, shiny = Collection.parse(id)
		local found = Collection.has(lastIndex, id)
		local egg = Eggs.byName(name)
		local tile = Instance.new("Frame")
		tile.LayoutOrder = i
		tile.BackgroundColor3 = found and Color3.fromRGB(255, 255, 255) or EMPTY
		round(tile, UDim.new(0, 16))
		if shiny and found then
			tile:FindFirstChildOfClass("UIStroke").Color = GOLD
		end
		tile.Parent = grid

		local swatch = Instance.new("Frame")
		swatch.Size = UDim2.new(0, 56, 0, 70)
		swatch.Position = UDim2.new(0.5, -28, 0, 14)
		swatch.BackgroundColor3 = found and egg and Color3.fromRGB(egg.color[1], egg.color[2], egg.color[3])
			or Color3.fromRGB(40, 36, 64)
		round(swatch)
		swatch.Parent = tile
		local petIcon = Icons.make(Icons.forPet(name), UDim2.new(0, 76, 0, 76), UDim2.new(0.5, -38, 0, 10))
		if petIcon then
			swatch.Visible = false
			if not found then
				petIcon.ImageColor3 = Color3.fromRGB(25, 22, 45) -- silhouette until found
			end
			petIcon.Parent = tile
			if shiny and found then
				local spark = Icons.make("sparkle", UDim2.new(0, 30, 0, 30), UDim2.new(1, -32, 0, 2))
				spark.Parent = tile
			end
		end

		local label = text(tile, found and PetCatalog.name(id) or "???", 15, found and INK or CREAM)
		label.Position = UDim2.new(0, 4, 0, 92)
		label.Size = UDim2.new(1, -8, 0, 46)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextWrapped = true
		if shiny and found then
			label.TextColor3 = Color3.fromRGB(180, 120, 0)
		end
	end
	local found, total, normalDone, shinyDone = Collection.progress(lastIndex)
	local C = Config.Collection
	indexTitle.Text = string.format("PET INDEX  %d/%d", found, total)
	indexSub.Text = string.format("Each new pet: +%d%% coins.  Full set: +%d%%%s.  Full shiny set: +%d%%%s.",
		math.floor(C.EntryBonus * 100 + 0.5), math.floor(C.SetBonus.Normal * 100 + 0.5), normalDone and " (done!)" or "",
		math.floor(C.SetBonus.Shiny * 100 + 0.5), shinyDone and " (done!)" or "")
end

local indexOpen = false
local function toggleIndex()
	indexOpen = not indexOpen
	animatePanel(indexPanel, indexScale, indexOpen, 560, 470)
	if indexOpen then
		drawIndex()
	end
end
indexButton.Activated:Connect(toggleIndex)
indexClose.Activated:Connect(toggleIndex)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.I then
		toggleIndex()
	end
end)

onIndex = function(state)
	local before = #lastIndex
	lastIndex = state.index or {}
	if indexPanel.Visible and #lastIndex ~= before then
		drawIndex()
	end
end

-- New-player guide: one step at a time, with a glowing line pointing the way.
-- Players who already have pets and an upgrade never see it.
local guidePill = pill("Guide", UDim2.new(0.5, -230, 1, -160), UDim2.new(0, 460, 0, 48), MINT)
guidePill.Visible = false
local guideText = text(guidePill, "", 20)
guideText.TextXAlignment = Enum.TextXAlignment.Center
guideText.TextScaled = true
local guideSize = Instance.new("UITextSizeConstraint")
guideSize.MaxTextSize = 20
guideSize.Parent = guideText

local beam = Instance.new("Beam")
beam.Color = ColorSequence.new(Color3.fromRGB(91, 227, 176))
beam.Width0 = 0.6
beam.Width1 = 0.6
beam.FaceCamera = true
beam.LightEmission = 1
beam.Segments = 1
beam.TextureSpeed = 1
beam.Parent = workspace.Terrain
local targetAttach = Instance.new("Attachment")
targetAttach.Parent = workspace.Terrain
beam.Attachment1 = targetAttach

local map = workspace:WaitForChild("Map")
local function guideStep(state)
	if (state.rebirths or 0) > 0 or ((state.pets or 0) > 0 and (state.upgrades or 0) > 0) then
		return nil
	end
	if (state.pets or 0) > 0 then
		return "Open the SHOP (Q) and buy an upgrade", nil
	end
	if (state.hatching or 0) > 0 then
		return "Your eggs are hatching! Catch more while you wait", nil
	end
	if #(state.bag or {}) > 0 then
		local island = map:FindFirstChild("Islands") and map.Islands:FindFirstChild("Island" .. tostring(state.island))
		local nest = island and island:FindFirstChild("Nest")
		return "Take your eggs home: press E at your nest", nest and nest.Position
	end
	local field = map:FindFirstChild("FieldSpawn")
	return "Go to the Storm Field and catch falling eggs (E)", field and field.Position
end

onGuide = function(state)
	local message, target = guideStep(state)
	guidePill.Visible = message ~= nil
	guideText.Text = message or ""
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if target and root then
		local a0 = root:FindFirstChild("GuideAttach") or Instance.new("Attachment")
		a0.Name = "GuideAttach"
		a0.Parent = root
		beam.Attachment0 = a0
		targetAttach.WorldPosition = target + Vector3.new(0, 3, 0)
		beam.Enabled = true
	else
		beam.Enabled = false
	end
end

-- Hide prompts that aren't for you (the server still checks every action):
-- your own eggs can't be stolen, other people's pets and nests aren't yours.
local ProximityPromptService = game:GetService("ProximityPromptService")
local function islandOf(inst)
	while inst do
		if inst:GetAttribute("OwnerId") ~= nil then
			return inst
		end
		inst = inst.Parent
	end
	return nil
end
ProximityPromptService.PromptShown:Connect(function(prompt)
	local who = prompt:GetAttribute("ShowFor")
	local island = who and islandOf(prompt)
	if not island then
		return
	end
	local mine = island:GetAttribute("OwnerId") == player.UserId
	if (who == "owner" and not mine) or (who == "others" and mine) then
		prompt.Enabled = false
	end
end)

-- Every button squishes when pressed and springs back.
local function juiceButton(button)
	if button:FindFirstChild("PressScale") then
		return
	end
	local scale = Instance.new("UIScale")
	scale.Name = "PressScale"
	scale.Parent = button
	button.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 0.92 }):Play()
	end)
	local function release()
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
	button.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.04 }):Play()
	end)
end
for _, d in ipairs(gui:GetDescendants()) do
	if d:IsA("GuiButton") then
		juiceButton(d)
	end
end
gui.DescendantAdded:Connect(function(d)
	if d:IsA("GuiButton") then
		juiceButton(d)
	end
end)

-- Layout: grouped like a Roblox simulator HUD and scaled to the screen.
--  * top-left: your money (coins, income, shield)
--  * top-right: the world (event timer, island + streak, nest)
--  * left side: big square buttons with icons (Shop, Index, Rebirth)
--  * centre top: alerts and messages; bottom centre: your bag
-- Every group scales with the screen, so phones and big monitors both fit.
local camera = workspace.CurrentCamera

local function stack(name, anchor, pos, align, padding)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.AnchorPoint = anchor
	f.Position = pos
	f.Size = UDim2.new(0, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.XY
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, padding or 10)
	l.HorizontalAlignment = align
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	f.Parent = gui
	return f
end

local topLeft = stack("TopLeft", Vector2.new(0, 0), UDim2.new(0, 14, 0, 10), Enum.HorizontalAlignment.Left, 8)
local topRight = stack("TopRight", Vector2.new(1, 0), UDim2.new(1, -14, 0, 10), Enum.HorizontalAlignment.Right, 8)
local side = stack("Side", Vector2.new(0, 0.5), UDim2.new(0, 14, 0.5, 20), Enum.HorizontalAlignment.Left, 12)
-- Side buttons sit in a 2-wide grid so 7 of them fit on short phone screens.
side:FindFirstChildOfClass("UIListLayout"):Destroy()
local sideGrid = Instance.new("UIGridLayout")
sideGrid.CellSize = UDim2.new(0, 84, 0, 84)
sideGrid.CellPadding = UDim2.new(0, 12, 0, 12)
sideGrid.FillDirectionMaxCells = 2
sideGrid.SortOrder = Enum.SortOrder.LayoutOrder
sideGrid.Parent = side

local function put(obj, parent, order, size)
	obj.Parent = parent
	obj.LayoutOrder = order
	if size then
		obj.Size = size
	end
end
put(coinsPill, topLeft, 1, UDim2.new(0, 250, 0, 60))
-- Income pill and multiplier badge side by side.
local rateRow = Instance.new("Frame")
rateRow.Name = "RateRow"
rateRow.BackgroundTransparency = 1
rateRow.AutomaticSize = Enum.AutomaticSize.XY
rateRow.Size = UDim2.new()
local rateLayout = Instance.new("UIListLayout")
rateLayout.FillDirection = Enum.FillDirection.Horizontal
rateLayout.Padding = UDim.new(0, 6)
rateLayout.SortOrder = Enum.SortOrder.LayoutOrder
rateLayout.Parent = rateRow
put(rateRow, topLeft, 2)
put(ratePill, rateRow, 1, UDim2.new(0, 174, 0, 40))
put(multPill, rateRow, 2, UDim2.new(0, 70, 0, 40))
put(boostRow, topLeft, 4)
put(shieldPill, topLeft, 3)
put(eventPill, topRight, 1, UDim2.new(0, 300, 0, 52))
put(islandPill, topRight, 2, UDim2.new(0, 210, 0, 40))
nestPill.Visible = false -- the NestCard (NestTray.client) shows the nest now
coinsText.TextSize = 30

-- Centre-top and bottom pieces scale around their own anchor.
alertPill.AnchorPoint = Vector2.new(0.5, 0)
alertPill.Position = UDim2.new(0.5, 0, 0, 10)
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 90)
guidePill.AnchorPoint = Vector2.new(0.5, 1)
guidePill.Position = UDim2.new(0.5, 0, 1, -124)

-- Square side buttons: big icon, short label, key hint on PC.
local function sideTile(button, iconName, label, key, color, order)
	button.Text = ""
	button.Size = UDim2.new(0, 84, 0, 84)
	button.BackgroundColor3 = color
	for _, c in ipairs(button:GetChildren()) do
		if c.Name == "Icon" or c:IsA("UIPadding") then
			c:Destroy()
		elseif c:IsA("UICorner") then
			c.CornerRadius = UDim.new(0, 20)
		end
	end
	local icon = Icons.make(iconName, UDim2.new(0, 56, 0, 56), UDim2.new(0.5, -28, 0, 4))
	if icon then
		icon.ZIndex = button.ZIndex + 1
		icon.Parent = button
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0, icon and 24 or 84)
	t.Position = icon and UDim2.new(0, 0, 1, -26) or UDim2.new(0, 0, 0, 0)
	t.Font = Enum.Font.FredokaOne
	t.TextSize = icon and 18 or 20
	t.Text = label
	t.TextColor3 = Color3.new(1, 1, 1)
	t.ZIndex = button.ZIndex + 2
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = INK
	stroke.Parent = t
	t.Parent = button
	if key then -- key hint only with keyboard and mouse
		local k = Instance.new("TextLabel")
		k.Name = "KeyHint"
		k.Visible = Screen.showKeys
		Screen.changed:Connect(function()
			k.Visible = Screen.showKeys
		end)
		k.Size = UDim2.new(0, 26, 0, 26)
		k.Position = UDim2.new(0, -8, 0, -8)
		k.BackgroundColor3 = CREAM
		k.Font = Enum.Font.FredokaOne
		k.TextSize = 16
		k.TextColor3 = INK
		k.Text = key
		k.ZIndex = button.ZIndex + 3
		round(k)
		k.Parent = button
	end
	put(button, side, order)
end

sideTile(shopButton, "icon_shop", "SHOP", "Q", YOLK, 1)
sideTile(indexButton, "icon_eggs", "INDEX", "I", Color3.fromRGB(190, 160, 255), 3)

local rebirthButton = Instance.new("TextButton")
rebirthButton.Name = "RebirthButton"
rebirthButton.AutoButtonColor = true
round(rebirthButton)
rebirthButton.Parent = gui
sideTile(rebirthButton, "icon_upgrade", "REBIRTH", nil, Color3.fromRGB(255, 176, 90), 5)
rebirthButton.Activated:Connect(function()
	shopSection = "Rebirth"
	if not shopOpen then
		toggleShop()
	else
		drawShop()
	end
end)

-- Scales come from the Screen module (layout mode x the UI Scale setting).
-- Notifications (toast, alert) use the smaller notice scale on phones.
for _, obj in ipairs({ topLeft, topRight, side, bagFrame, guidePill }) do
	Screen.bind(obj, "hud")
end
for _, obj in ipairs({ toast, alertPill }) do
	Screen.bind(obj, "notice")
end
-- Phones (short screens): the side grid moves up under the money pills so
-- the bottom-left stays free for the thumbstick, and tiles get smaller.
-- Tablets and PCs: the grid sits in the middle of the left edge.
-- (The full four-layout HUD comes with the redesign.)
local function rescale()
	local compact = Screen.isPhone
	sideGrid.CellSize = compact and UDim2.new(0, 76, 0, 76) or UDim2.new(0, 84, 0, 84)
	sideGrid.CellPadding = compact and UDim2.new(0, 8, 0, 8) or UDim2.new(0, 12, 0, 12)
	if compact then
		side.AnchorPoint = Vector2.new(0, 0)
		side.Position = UDim2.new(0, 14, 0, 10 + topLeft.AbsoluteSize.Y + 10)
	else
		side.AnchorPoint = Vector2.new(0, 0.5)
		side.Position = UDim2.new(0, 14, 0.5, 20)
	end
end
rescale()
Screen.changed:Connect(rescale)
topLeft:GetPropertyChangedSignal("AbsoluteSize"):Connect(rescale)
