-- Pet inventory (client display only; the server decides everything):
-- every pet you own as a tile coloured by rarity. Click a tile to equip or
-- unequip it (equipped pets follow you and give bonuses). "Equip best" and
-- "Unequip all" at the top; the small coin button on a tile sells it (tap
-- twice). With 3 of the same pet, a MERGE button shows a preview, then
-- turns them into one pet of the next stage. Opens with PETS or the P key.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rarity = require(Shared.Rarity)
local Collection = require(Shared.Collection)
local PetCatalog = require(Shared.PetCatalog)
local Hatch = require(Shared.Hatch)
local Pets = require(Shared.Pets)
local Icons = require(Shared.Icons)
local Ui = require(script.Parent:WaitForChild("Ui"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")
local petsEvent = remotes:WaitForChild("Pets")

local W, H = 640, 500
local panel = Ui.panel("Inventory", W, H, "MY PETS", Color3.fromRGB(255, 170, 200))

-- Top row: bonus summary and the two quick buttons.
local best = Ui.button(panel.body, "Equip best", Ui.MINT, UDim2.fromOffset(130, 36))
best.Position = UDim2.new(1, -270, 0, 0)
best.ZIndex = 32
local clear = Ui.button(panel.body, "Unequip all", Ui.CREAM, UDim2.fromOffset(130, 36))
clear.Position = UDim2.new(1, -132, 0, 0)
clear.ZIndex = 32
local slotsLabel = Ui.label(panel.body, "", 20)
slotsLabel.Position = UDim2.fromOffset(4, 0)
slotsLabel.Size = UDim2.new(1, -290, 0, 36)
slotsLabel.TextXAlignment = Enum.TextXAlignment.Left
slotsLabel.ZIndex = 32

local grid = Instance.new("ScrollingFrame")
grid.BackgroundTransparency = 1
grid.BorderSizePixel = 0
grid.Position = UDim2.fromOffset(0, 46)
grid.Size = UDim2.new(1, 0, 1, -46)
grid.ScrollBarThickness = 6
grid.ScrollBarImageColor3 = Ui.INK
grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
grid.CanvasSize = UDim2.new()
grid.ZIndex = 32
grid.Parent = panel.body
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingLeft = UDim.new(0, 6)
pad.PaddingBottom = UDim.new(0, 8)
pad.Parent = grid
local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.fromOffset(106, 132)
layout.CellPadding = UDim2.fromOffset(10, 22)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = grid

local state = { coins = 0, inventory = {}, equipped = {}, equipSlots = Config.Pets.EquipSlots, bonus = { coins = 0, speed = 0, carry = 0 } }

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function percent(x)
	return math.floor(x * 100 + 0.5) .. "%"
end

local STAR = "★"

-- Preview, then ask the server to merge. The server checks everything again.
local function askMerge(id)
	local info = Pets.mergeInfo({ pets = state.inventory, equipped = state.equipped, coins = state.coins }, id)
	if not info.to then
		return
	end
	local _, _, stage = PetCatalog.parse(info.to)
	local text = string.format("%d × %s  →  1 × %s %s\nEarns %s/s (the three earn %s/s now)\nCosts %s coins  ·  always works",
		info.need, PetCatalog.name(id), PetCatalog.name(info.to), string.rep(STAR, stage),
		Ui.short(info.rateAfter), Ui.short(info.rateBefore), Ui.short(info.fee))
	if info.ok then
		Ui.confirm({ title = "Merge pets?", text = text, yes = "Merge", onYes = function()
			petsEvent:FireServer("merge", id)
		end })
	else
		Ui.confirm({ title = "Not yet", text = info.why .. "\n\n" .. text, yes = "OK", color = Ui.Theme.Cream })
	end
end

local function draw()
	for _, c in ipairs(grid:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	-- Sort: equipped first, then rarest, then best earners.
	local equippedLeft = {}
	for _, id in ipairs(state.equipped) do
		equippedLeft[id] = (equippedLeft[id] or 0) + 1
	end
	local items = {}
	for _, id in ipairs(state.inventory) do
		local on = (equippedLeft[id] or 0) > 0
		if on then
			equippedLeft[id] -= 1
		end
		table.insert(items, { id = id, on = on })
	end
	table.sort(items, function(a, b)
		if a.on ~= b.on then
			return a.on
		end
		local ra, rb = Rarity.rank(Rarity.ofEgg(a.id)), Rarity.rank(Rarity.ofEgg(b.id))
		if ra ~= rb then
			return ra > rb
		end
		local pa, pb = Hatch.petRate(a.id), Hatch.petRate(b.id)
		if pa ~= pb then
			return pa > pb
		end
		return a.id < b.id
	end)

	local copies = {}
	for _, id in ipairs(state.inventory) do
		copies[id] = (copies[id] or 0) + 1
	end
	local mergeShown = {}
	local showShown = {}
	for i, item in ipairs(items) do
		local name, shiny = Collection.parse(item.id)
		local _, _, stage = PetCatalog.parse(item.id)
		stage = stage or 1
		local rarity = Rarity.ofEgg(name)
		local rc = rarity == "???" and Color3.fromRGB(200, 230, 255) or rgb(Rarity.color(rarity))
		local tile = Instance.new("TextButton")
		tile.Text = ""
		tile.AutoButtonColor = false
		tile.LayoutOrder = i
		tile.BackgroundColor3 = item.on and Color3.fromRGB(235, 255, 242) or Color3.new(1, 1, 1)
		tile.ZIndex = 33
		local stroke = Ui.round(tile, UDim.new(0, 16), item.on and 4 or 3)
		stroke.Color = item.on and Ui.MINT:Lerp(Ui.INK, 0.2) or rc:Lerp(Ui.INK, 0.25)
		Ui.juice(tile)
		tile.Parent = grid

		-- Rarity band across the top.
		local band = Instance.new("Frame")
		band.BackgroundColor3 = rc
		band.Size = UDim2.new(1, -8, 0, 18)
		band.Position = UDim2.fromOffset(4, 4)
		band.ZIndex = 34
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 10)
		bc.Parent = band
		band.Parent = tile
		local rl = Ui.label(band, string.upper(rarity) .. (stage > 1 and (" " .. string.rep(STAR, stage)) or ""), 12, rarity == "???" and Ui.INK or Color3.new(1, 1, 1), Enum.Font.GothamBlack)
		rl.Size = UDim2.fromScale(1, 1)
		rl.ZIndex = 35
		if rarity ~= "???" then
			local s = Instance.new("UIStroke")
			s.Thickness = 1.5
			s.Color = Ui.INK
			s.Parent = rl
		end

		local icon = Icons.make(Icons.forPet(name), UDim2.fromOffset(60, 60), UDim2.new(0.5, -30, 0, 24))
		if icon then
			icon.ZIndex = 34
			icon.Parent = tile
		else
			local egg = Config.Eggs[1]
			for _, list in ipairs({ Config.Eggs, Config.EventEggs }) do
				for _, e in ipairs(list) do
					if e.name == name then
						egg = e
					end
				end
			end
			local sw = Instance.new("Frame")
			sw.Size = UDim2.fromOffset(48, 48)
			sw.Position = UDim2.new(0.5, -24, 0, 30)
			sw.BackgroundColor3 = rgb(egg.color)
			sw.ZIndex = 34
			Ui.round(sw, UDim.new(0, 10), 2)
			sw.Parent = tile
		end

		local nm = Ui.label(tile, PetCatalog.name(item.id), 15, shiny and Color3.fromRGB(190, 130, 0) or Ui.INK)
		nm.Position = UDim2.fromOffset(4, 84)
		nm.Size = UDim2.new(1, -8, 0, 18)
		nm.TextScaled = true
		nm.ZIndex = 34
		local b = Pets.bonusOf(item.id)
		local info = Ui.label(tile, "+" .. Hatch.petRate(item.id) .. "/s  ·  +" .. percent(b.coins), 12, Ui.SUB, Enum.Font.GothamBold)
		info.Position = UDim2.fromOffset(4, 104)
		info.Size = UDim2.new(1, -8, 0, 16)
		info.TextScaled = true
		info.ZIndex = 34

		if item.on then
			local check = Ui.label(tile, "✓", 18, Color3.new(1, 1, 1))
			check.Size = UDim2.fromOffset(26, 26)
			check.Position = UDim2.new(0, -6, 0, -6)
			check.BackgroundTransparency = 0
			check.BackgroundColor3 = Ui.MINT
			check.ZIndex = 36
			Ui.round(check, nil, 2)
		end

		-- Showcase: the star puts this pet on the pedestal by your island's
		-- entrance (tap again to take it down). One star per kind of pet.
		if not showShown[item.id] then
			showShown[item.id] = true
			local on = state.showcase == item.id
			local star = Instance.new("TextButton")
			star.Size = UDim2.fromOffset(26, 26)
			star.Position = UDim2.new(1, -50, 0, -6)
			star.BackgroundColor3 = on and Ui.YOLK or Ui.CREAM
			star.Font = Enum.Font.GothamBold
			star.TextSize = 15
			star.TextColor3 = on and Ui.INK or Color3.fromRGB(150, 140, 175)
			star.Text = "★"
			star.ZIndex = 36
			Ui.round(star, nil, 2)
			star.Parent = tile
			star.Activated:Connect(function()
				petsEvent:FireServer("showcase", item.id)
			end)
		end

		-- Sell: tap the coin button, then tap again within 3 seconds.
		local sell = Instance.new("TextButton")
		sell.Size = UDim2.fromOffset(26, 26)
		sell.Position = UDim2.new(1, -20, 0, -6)
		sell.BackgroundColor3 = Ui.YOLK
		sell.Font = Enum.Font.FredokaOne
		sell.TextSize = 14
		sell.TextColor3 = Ui.INK
		sell.Text = "$"
		sell.ZIndex = 36
		Ui.round(sell, nil, 2)
		sell.Parent = tile
		local armed = false
		sell.Activated:Connect(function()
			if armed then
				petsEvent:FireServer("sell", item.id)
				return
			end
			armed = true
			sell.Size = UDim2.fromOffset(54, 26)
			sell.Position = UDim2.new(1, -48, 0, -6)
			sell.BackgroundColor3 = Ui.CORAL
			sell.Text = "Sell?"
			task.delay(3, function()
				if sell.Parent then
					armed = false
					sell.Size = UDim2.fromOffset(26, 26)
					sell.Position = UDim2.new(1, -20, 0, -6)
					sell.BackgroundColor3 = Ui.YOLK
					sell.Text = "$"
				end
			end)
		end)

		-- MERGE on the first tile of each pet you have 3+ of (not fully grown).
		local nextStage = Config.Pets.Stages[stage + 1]
		if nextStage and (copies[item.id] or 0) >= nextStage.merge and not mergeShown[item.id] then
			mergeShown[item.id] = true
			local merge = Ui.button(tile, "MERGE " .. string.rep(STAR, stage + 1), Ui.YOLK, UDim2.fromOffset(92, 24))
			merge.Position = UDim2.new(0.5, -46, 1, -6) -- sits on the bottom edge, under the earnings line
			merge.TextSize = 13
			merge.ZIndex = 37
			merge.Activated:Connect(function()
				askMerge(item.id)
			end)
		end

		tile.Activated:Connect(function()
			petsEvent:FireServer(item.on and "unequip" or "equip", item.id)
		end)
	end

	slotsLabel.Text = string.format("Equipped %d/%d", #state.equipped, state.equipSlots)
	local b = state.bonus
	panel.title.Text = string.format("MY PETS   %d/%d", #state.inventory, state.inventorySize or Config.Pets.InventorySize)
	panel.sub.Text = string.format("Equipped bonus:  +%s coins   ·   +%s walk speed   ·   %s less carry slowdown",
		percent(b.coins), tostring(math.floor(b.speed * 10 + 0.5) / 10), percent(b.carry))
end

local signature = ""
stateEvent.OnClientEvent:Connect(function(s)
	state.coins = s.coins or state.coins
	state.inventory = s.inventory or {}
	state.equipped = s.equipped or {}
	state.showcase = s.showcase or ""
	state.equipSlots = s.equipSlots or Config.Pets.EquipSlots
	state.inventorySize = s.inventorySize
	state.bonus = s.bonus or state.bonus
	local sig = table.concat(state.inventory, ",") .. "|" .. table.concat(state.equipped, ",") .. "|" .. state.equipSlots .. "|" .. state.showcase
	if sig ~= signature then
		signature = sig
		if panel.isOpen() then
			draw()
		end
	end
end)

panel.onOpen = draw
best.Activated:Connect(function()
	petsEvent:FireServer("best")
end)
clear.Activated:Connect(function()
	petsEvent:FireServer("clear")
end)

local petsTile = Ui.sideTile("PetsButton", "icon_pets", "PETS", "P", Color3.fromRGB(255, 150, 190), 2, function()
	panel.toggle()
end)

-- "!" dot: a merge is ready (3+ of one pet, not fully grown), or the
-- new-player guide is pointing here.
local showDot = Ui.dot(petsTile)
local function mergeReady()
	local copies = {}
	for _, id in ipairs(state.inventory) do
		copies[id] = (copies[id] or 0) + 1
	end
	for id, n in pairs(copies) do
		local _, _, stage = Collection.parse(id)
		local nextStage = Config.Pets.Stages[(stage or 1) + 1]
		if nextStage and n >= nextStage.merge then
			return true
		end
	end
	return false
end
local hudGui = Ui.hud()
local function refreshDot()
	showDot(mergeReady() or hudGui:GetAttribute("GuideKey") == "PetsButton")
end
hudGui:GetAttributeChangedSignal("GuideKey"):Connect(refreshDot)
stateEvent.OnClientEvent:Connect(refreshDot)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.P then
		panel.toggle()
	end
end)
