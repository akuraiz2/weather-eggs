-- Nest card (top-right HUD group): one tile per nest slot. Each hatching egg
-- shows its picture, a progress bar in its rarity colour and the time left;
-- empty slots are faded so you can see how much room is left at a glance.
-- Display only: the server hatches the eggs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eggs = require(Shared.Eggs)
local Rarity = require(Shared.Rarity)
local Icons = require(Shared.Icons)
local Ui = require(script.Parent:WaitForChild("Ui"))

local stateEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("State")
local gui = Ui.hud()
local topRight = gui:WaitForChild("TopRight")

local COLS = 3
local TILE_W, TILE_H, GAP = 64, 70, 6
local READY = Color3.fromRGB(91, 227, 176)

local card = Instance.new("Frame")
card.Name = "NestCard"
card.BackgroundColor3 = Ui.CREAM
card.Size = UDim2.fromOffset(COLS * (TILE_W + GAP) - GAP + 20, 120)
Ui.round(card, UDim.new(0, 18))
card.LayoutOrder = 3
card.Parent = topRight

local title = Ui.label(card, "NEST", 18)
title.Position = UDim2.fromOffset(12, 6)
title.Size = UDim2.new(0.5, 0, 0, 22)
title.TextXAlignment = Enum.TextXAlignment.Left
local petsLabel = Ui.label(card, "", 14, Ui.SUB, Enum.Font.GothamBold)
petsLabel.Position = UDim2.new(0.5, 0, 0, 8)
petsLabel.Size = UDim2.new(0.5, -12, 0, 20)
petsLabel.TextXAlignment = Enum.TextXAlignment.Right

local grid = Instance.new("Frame")
grid.BackgroundTransparency = 1
grid.Position = UDim2.fromOffset(10, 34)
grid.Size = UDim2.new(1, -20, 1, -44)
grid.Parent = card
local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.fromOffset(TILE_W, TILE_H)
layout.CellPadding = UDim2.fromOffset(GAP, GAP)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = grid

local hint = Ui.label(card, "Bring eggs home to hatch them", 12, Ui.SUB, Enum.Font.GothamMedium)
hint.AnchorPoint = Vector2.new(0, 1)
hint.Position = UDim2.new(0, 0, 1, -6)
hint.Visible = false

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	if seconds >= 3600 then
		return string.format("%dh %02dm", seconds // 3600, (seconds % 3600) // 60)
	end
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Tiles live between redraws; each RenderStepped only moves bars and text.
local tiles = {}
local signature = ""

local function makeTile(i, slot)
	local tile = Instance.new("Frame")
	tile.LayoutOrder = i
	tile.BackgroundColor3 = slot and Color3.new(1, 1, 1) or Color3.fromRGB(236, 228, 210)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = tile
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = slot and 2.5 or 1.5
	stroke.Transparency = slot and 0 or 0.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tile.Parent = grid

	if not slot then
		stroke.Color = Ui.SUB
		local plus = Ui.label(tile, "+", 24, Ui.SUB)
		plus.Size = UDim2.fromScale(1, 1)
		plus.TextTransparency = 0.55
		return { frame = tile }
	end

	local egg = Eggs.byName(slot.egg)
	local rarity = Rarity.ofEgg(slot.egg)
	local rc = rarity == "???" and Color3.fromRGB(200, 230, 255) or rgb(Rarity.color(rarity))
	stroke.Color = rc:Lerp(Ui.INK, 0.35)

	local icon = Icons.make(Icons.forEgg(slot.egg), UDim2.fromOffset(40, 40), UDim2.new(0.5, -20, 0, 4))
	if icon then
		icon.Parent = tile
	elseif egg then
		local sw = Instance.new("Frame")
		sw.Size = UDim2.fromOffset(26, 32)
		sw.Position = UDim2.new(0.5, -13, 0, 8)
		sw.BackgroundColor3 = rgb(egg.color)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = sw
		sw.Parent = tile
	end

	local time = Ui.label(tile, "", 13, Ui.INK, Enum.Font.GothamBlack)
	time.Position = UDim2.fromOffset(0, 42)
	time.Size = UDim2.new(1, 0, 0, 14)

	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = Color3.fromRGB(224, 216, 236)
	bar.Position = UDim2.new(0, 6, 1, -13)
	bar.Size = UDim2.new(1, -12, 0, 7)
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0.5, 0)
	bc.Parent = bar
	bar.Parent = tile
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = rc
	fill.Size = UDim2.fromScale(0, 1)
	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0.5, 0)
	fc.Parent = fill
	fill.Parent = bar

	return { frame = tile, slot = slot, time = time, fill = fill, stroke = stroke, rc = rc, ready = false }
end

local function redraw(nest, nestSize)
	for _, t in ipairs(tiles) do
		t.frame:Destroy()
	end
	tiles = {}
	-- On phones (short screens) show only the full slots plus one free one,
	-- so the card doesn't cover the right side of the screen.
	local shown = nestSize
	if workspace.CurrentCamera.ViewportSize.Y < 560 then
		shown = math.min(nestSize, math.max(#nest + 1, COLS))
	end
	for i = 1, shown do
		local tile = makeTile(i, nest[i])
		table.insert(tiles, tile)
		-- New eggs pop into their tile.
		if nest[i] then
			local s = Instance.new("UIScale")
			s.Scale = 0.6
			s.Parent = tile.frame
			TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end
	local rows = math.max(1, math.ceil(shown / COLS))
	local empty = #nest == 0
	hint.Visible = empty
	card.Size = UDim2.fromOffset(COLS * (TILE_W + GAP) - GAP + 20, 44 + rows * (TILE_H + GAP) - GAP + (empty and 18 or 0))
end

stateEvent.OnClientEvent:Connect(function(state)
	local nest = state.nest or {}
	local nestSize = state.nestSize or 0
	title.Text = string.format("NEST  %d/%d", #nest, nestSize)
	petsLabel.Text = string.format("Pets %d/%d", state.pets or 0, state.maxPets or 0)
	local parts = { tostring(nestSize) }
	for _, slot in ipairs(nest) do
		table.insert(parts, slot.egg .. "@" .. math.floor(slot.ends))
	end
	local sig = table.concat(parts, "|")
	if sig ~= signature then
		signature = sig
		redraw(nest, nestSize)
	else
		-- Same eggs, but the end time can move (weather events, 2x hatch).
		for i, slot in ipairs(nest) do
			if tiles[i] and tiles[i].slot then
				tiles[i].slot = slot
			end
		end
	end
end)

local nextUpdate = 0
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	if now < nextUpdate then
		return
	end
	nextUpdate = now + 0.1
	local t = workspace:GetServerTimeNow()
	for _, tile in ipairs(tiles) do
		local slot = tile.slot
		if slot then
			local left = slot.ends - t
			local total = math.max(1, slot.total or 1)
			local p = math.clamp(1 - left / total, 0, 1)
			tile.fill.Size = UDim2.fromScale(p, 1)
			if left <= 0 then
				if not tile.ready then
					tile.ready = true
					tile.time.Text = "READY!"
					tile.time.TextColor3 = Color3.fromRGB(30, 150, 100)
					tile.fill.BackgroundColor3 = READY
					tile.stroke.Color = READY:Lerp(Ui.INK, 0.2)
				end
			else
				tile.time.Text = clock(left)
			end
		end
	end
end)
