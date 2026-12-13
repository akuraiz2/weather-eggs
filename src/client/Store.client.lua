-- Robux store panel (display only; the server grants). Sections: special
-- offers (one-time and limited bundles), timed boosts, coin packs (sized to
-- your income) and forever passes.
-- Opens with the STORE side button or the B key.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Store = require(Shared.Store)
local Icons = require(Shared.Icons)
local Ui = require(script.Parent:WaitForChild("Ui"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")
local buyEvent = remotes:WaitForChild("StoreBuy")

local W, H = 660, 520
local panel = Ui.panel("Store", W, H, "STORE", Ui.YOLK)
panel.sub.Text = "Offers are one per player  ·  Boosts stack time  ·  Passes last forever"

local list = Instance.new("ScrollingFrame")
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.Size = UDim2.fromScale(1, 1)
list.ScrollBarThickness = 6
list.ScrollBarImageColor3 = Ui.INK
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.ZIndex = 32
list.Parent = panel.body
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 10)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingLeft = UDim.new(0, 6)
pad.PaddingRight = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 10)
pad.Parent = list

local state = { rate = 0, store = { boosts = {}, passes = {} } }
local refreshers = {}

-- Prices come live from Roblox (Creator Hub), so price tests and regional
-- prices show the right number. Config `robux` is only the fallback for
-- Studio tests (id = 0) or when Roblox can't be reached.
local livePrice = {}
local function price(item)
	return "R$ " .. tostring(livePrice[item.key] or item.robux)
end
local function fetchPrices(onDone)
	local function each(items, infoType)
		for _, item in ipairs(items) do
			if item.id and item.id ~= 0 then
				task.spawn(function()
					local ok, info = pcall(function()
						return MarketplaceService:GetProductInfoAsync(item.id, infoType)
					end)
					if ok and info and info.PriceInRobux then
						livePrice[item.key] = info.PriceInRobux
						onDone()
					end
				end)
			end
		end
	end
	local S = Config.Store
	each(S.Boosts, Enum.InfoType.Product)
	each(S.Coins, Enum.InfoType.Product)
	each(S.Bundles, Enum.InfoType.Product)
	each(S.Passes, Enum.InfoType.GamePass)
end
local order = 0
local function nextOrder()
	order += 1
	return order
end

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function header(text)
	local t = Ui.label(list, text, 22)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Size = UDim2.new(1, 0, 0, 28)
	t.LayoutOrder = nextOrder()
	t.ZIndex = 33
end

local function row(parent, item, color, iconName)
	local card = Instance.new("Frame")
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.ZIndex = 33
	Ui.round(card, UDim.new(0, 16), 3)
	card.Parent = parent

	local chip = Instance.new("Frame")
	chip.Size = UDim2.fromOffset(56, 56)
	chip.Position = UDim2.new(0, 10, 0.5, -28)
	chip.BackgroundColor3 = color
	chip.ZIndex = 34
	Ui.round(chip, UDim.new(0, 14), 2.5)
	chip.Parent = card
	local icon = Icons.make(iconName, UDim2.fromOffset(46, 46), UDim2.fromOffset(5, 5))
	if icon then
		icon.ZIndex = 35
		icon.Parent = chip
	end

	local name = Ui.label(card, item.name, 20)
	name.Position = UDim2.fromOffset(78, 10)
	name.Size = UDim2.new(1, -200, 0, 24)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.ZIndex = 34
	local desc = Ui.label(card, item.desc or "", 14, Ui.SUB, Enum.Font.GothamMedium)
	desc.Position = UDim2.fromOffset(78, 36)
	desc.Size = UDim2.new(1, -200, 0, 32)
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextYAlignment = Enum.TextYAlignment.Top
	desc.TextWrapped = true
	desc.ZIndex = 34

	local buy = Ui.button(card, price(item), Ui.MINT, UDim2.fromOffset(104, 42))
	buy.Position = UDim2.new(1, -116, 0.5, -21)
	buy.ZIndex = 35
	table.insert(refreshers, function()
		buy.Text = price(item) -- rows with OWNED / ENDED overwrite this after
	end)
	buy.Activated:Connect(function()
		buyEvent:FireServer(item.key)
	end)
	return card, desc, buy
end

-- A small coloured ribbon in a card's top-right corner.
local function ribbon(card, text, color)
	local r = Ui.label(card, text, 12, Ui.INK, Enum.Font.GothamBlack)
	r.AutomaticSize = Enum.AutomaticSize.X
	r.Size = UDim2.fromOffset(0, 20)
	r.AnchorPoint = Vector2.new(1, 0)
	r.Position = UDim2.new(1, -10, 0, -10)
	r.BackgroundTransparency = 0
	r.BackgroundColor3 = color
	r.ZIndex = 36
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 8)
	p.PaddingRight = UDim.new(0, 8)
	p.Parent = r
	Ui.round(r, UDim.new(0.5, 0), 2)
	return r
end

local function timeLeft(seconds)
	seconds = math.max(0, math.floor(seconds))
	local d, h, m = seconds // 86400, (seconds % 86400) // 3600, (seconds % 3600) // 60
	if d > 0 then
		return d .. "d " .. h .. "h"
	end
	return h .. "h " .. m .. "m"
end

-- Special offers: one-time and limited bundles, big cards on top.
header("SPECIAL OFFERS")
local bundleIcons = { starter = "icon_daily", stormlord = "pet_rainbow" }
for _, item in ipairs(Config.Store.Bundles) do
	local card, desc, buy = row(list, item, rgb(item.color), bundleIcons[item.key] or "sparkle")
	card.Size = UDim2.new(1, 0, 0, 96)
	card.BackgroundColor3 = rgb(item.color):Lerp(Color3.new(1, 1, 1), 0.82)
	card.LayoutOrder = nextOrder()
	desc.Size = UDim2.new(1, -200, 0, 50)
	local tag = ribbon(card, item.ends and "LIMITED" or "ONE TIME", item.ends and Ui.CORAL or Ui.YOLK)
	table.insert(refreshers, function()
		local bought = state.store.bought and state.store.bought[item.key]
		local ended = item.ends and workspace:GetServerTimeNow() >= item.ends
		if item.ends and not ended then
			tag.Text = "LIMITED  ·  ends in " .. timeLeft(item.ends - workspace:GetServerTimeNow())
		elseif ended then
			tag.Text = "ENDED"
		end
		buy.Text = bought and "OWNED" or ended and "ENDED" or price(item)
		buy.BackgroundColor3 = (bought or ended) and Ui.CREAM or Ui.MINT
		buy.Active = not (bought or ended)
	end)
end

-- Timed boosts.
header("BOOSTS")
local boostIcons = { coins2x = "coin", hatch2x = "icon_eggs", speed = "icon_upgrade" }
for _, item in ipairs(Config.Store.Boosts) do
	local card, desc = row(list, item, rgb(item.color), boostIcons[item.key] or "sparkle")
	card.Size = UDim2.new(1, 0, 0, 78)
	card.LayoutOrder = nextOrder()
	local base = item.desc .. "  ·  " .. item.minutes .. " min"
	table.insert(refreshers, function()
		local left = state.store.boosts and state.store.boosts[item.key]
		if left and left > 0 then
			desc.Text = base .. "\nActive: " .. string.format("%d:%02d", left // 60, left % 60) .. " left"
			desc.TextColor3 = Color3.fromRGB(40, 150, 90)
		else
			desc.Text = base
			desc.TextColor3 = Ui.SUB
		end
	end)
end

-- Coin packs: show what you'd get right now.
header("COIN PACKS")
local packs = Instance.new("Frame")
packs.BackgroundTransparency = 1
packs.Size = UDim2.new(1, 0, 0, 150)
packs.LayoutOrder = nextOrder()
packs.ZIndex = 33
packs.Parent = list
local packLayout = Instance.new("UIGridLayout")
packLayout.CellSize = UDim2.new(1 / 3, -8, 0, 146)
packLayout.CellPadding = UDim2.fromOffset(10, 0)
packLayout.Parent = packs
for i, item in ipairs(Config.Store.Coins) do
	local card = Instance.new("Frame")
	card.BackgroundColor3 = Color3.fromRGB(255, 248, 225)
	card.ZIndex = 33
	Ui.round(card, UDim.new(0, 16), 3)
	card.Parent = packs
	local icon = Icons.make("coin", UDim2.fromOffset(34 + i * 8, 34 + i * 8), UDim2.new(0.5, -(17 + i * 4), 0, 6))
	if icon then
		icon.ZIndex = 34
		icon.Parent = card
	end
	if item.tag then
		ribbon(card, item.tag, Ui.CORAL)
	end
	local name = Ui.label(card, item.name, 17)
	name.Position = UDim2.fromOffset(0, 66)
	name.ZIndex = 34
	local amount = Ui.label(card, "", 15, Color3.fromRGB(190, 130, 0), Enum.Font.GothamBlack)
	amount.Position = UDim2.fromOffset(0, 86)
	amount.ZIndex = 34
	local buy = Ui.button(card, price(item), Ui.MINT, UDim2.new(1, -20, 0, 30))
	buy.Position = UDim2.new(0, 10, 1, -38)
	buy.TextSize = 16
	buy.ZIndex = 35
	buy.Activated:Connect(function()
		buyEvent:FireServer(item.key)
	end)
	table.insert(refreshers, function()
		amount.Text = "+" .. Ui.short(Store.packCoins(item, state.rate)) .. " coins"
		buy.Text = price(item)
	end)
end

-- Forever passes.
header("PASSES")
local passIcons = { vip = "sparkle", slots = "icon_pets", bag = "icon_bag", turbo = "icon_upgrade" }
local passColors = {
	vip = Ui.YOLK,
	slots = Color3.fromRGB(255, 150, 190),
	bag = Color3.fromRGB(120, 190, 255),
	turbo = Ui.MINT,
}
for _, item in ipairs(Config.Store.Passes) do
	local card, _, buy = row(list, item, passColors[item.key] or Ui.LILAC, passIcons[item.key] or "sparkle")
	card.Size = UDim2.new(1, 0, 0, 78)
	card.LayoutOrder = nextOrder()
	table.insert(refreshers, function()
		local owned = state.store.passes and state.store.passes[item.key]
		buy.Text = owned and "OWNED" or price(item)
		buy.BackgroundColor3 = owned and Ui.CREAM or Ui.MINT
		buy.Active = not owned
	end)
end

local note = Ui.label(list, "Purchases help keep Weather Eggs growing. Thank you!", 13, Ui.SUB, Enum.Font.GothamMedium)
note.LayoutOrder = nextOrder()
note.ZIndex = 33

local function refresh()
	for _, f in ipairs(refreshers) do
		f()
	end
end

stateEvent.OnClientEvent:Connect(function(s)
	state.rate = s.rate or state.rate
	state.store = s.store or state.store
	if panel.isOpen() then
		refresh()
	end
end)
panel.onOpen = refresh
fetchPrices(function()
	if panel.isOpen() then
		refresh()
	end
end)
-- Countdowns tick while the store is open.
task.spawn(function()
	while true do
		task.wait(1)
		if panel.isOpen() then
			refresh()
		end
	end
end)

Ui.sideTile("StoreButton", "coin", "STORE", "B", Ui.YOLK, 4, function()
	panel.toggle()
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.B then
		panel.toggle()
	end
end)
