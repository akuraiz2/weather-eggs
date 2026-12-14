-- The Pet Index (display only; the server decides everything).
-- Top: discovered count and the milestone bar (+Weather Tokens every few
-- entries). Left: All + the 12 families with counts. Middle: filters
-- (All / Normal / Shiny, rarity, search) and the grid; pets you haven't found
-- are dark silhouettes. Right: the picked pet in 3D, its stars and stage
-- chain, About text, where it drops (real %), how many you own.
-- Opens with the INDEX side button or the I key.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Collection = require(Shared.Collection)
local PetCatalog = require(Shared.PetCatalog)
local Rarity = require(Shared.Rarity)
local Eggs = require(Shared.Eggs)
local Hatch = require(Shared.Hatch)
local Icons = require(Shared.Icons)
local Models = require(Shared.Models)
local Ui = require(script.Parent:WaitForChild("Ui"))
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")
local T = Ui.Theme
local STAR = "★"
local SILHOUETTE = Color3.fromRGB(30, 26, 52)

local W, H = 920, 560
local panel = Ui.panel("PetIndex", W, H, "PET INDEX", T.Lavender)

local state = { index = {}, inventory = {}, equipped = {}, tokens = 0 }
local view = { family = "All", kind = "All", rarity = "All", search = "", picked = nil }

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end
local function frame(parent, size, pos, color)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = pos or UDim2.new()
	f.BackgroundColor3 = color or T.White
	f.BackgroundTransparency = color and 0 or 1
	f.ZIndex = 32
	f.Parent = parent
	return f
end
local function families()
	local out = {}
	for _, egg in ipairs(Config.Eggs) do
		table.insert(out, egg.name)
	end
	for _, egg in ipairs(Config.EventEggs) do
		table.insert(out, egg.name)
	end
	return out
end
local FAMILIES = families()

-- Milestone bar ----------------------------------------------------------------
local bar = frame(panel.body, UDim2.new(1, 0, 0, 26), nil, T.Cream:Lerp(T.Navy, 0.12))
Ui.round(bar, UDim.new(0.5, 0), 2)
local fill = frame(bar, UDim2.fromScale(0, 1), nil, T.Gold)
fill.ZIndex = 33
Instance.new("UICorner", fill).CornerRadius = UDim.new(0.5, 0)
local barText = Ui.label(bar, "", 14, T.Navy, Enum.Font.GothamBold)
barText.Size = UDim2.fromScale(1, 1)
barText.ZIndex = 34

-- Left: families ---------------------------------------------------------------
local left = Instance.new("ScrollingFrame")
left.BackgroundTransparency = 1
left.BorderSizePixel = 0
left.Position = UDim2.fromOffset(0, 36)
left.Size = UDim2.new(0, 150, 1, -36)
left.ScrollBarThickness = 4
left.AutomaticCanvasSize = Enum.AutomaticSize.Y
left.CanvasSize = UDim2.new()
left.ZIndex = 32
left.Parent = panel.body
local leftList = Instance.new("UIListLayout")
leftList.Padding = UDim.new(0, 6)
leftList.SortOrder = Enum.SortOrder.LayoutOrder
leftList.Parent = left
local familyButtons = {}
for i, name in ipairs({ "All", table.unpack(FAMILIES) }) do
	local b = Ui.button(left, name, T.Cream, UDim2.new(1, -10, 0, 30))
	b.TextSize = 15
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.LayoutOrder = i
	b.ZIndex = 33
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.Parent = b
	familyButtons[name] = b
	b.Activated:Connect(function()
		view.family = name
		panel.redraw()
	end)
end

-- Middle: filters and grid -----------------------------------------------------
local mid = frame(panel.body, UDim2.new(0, 480, 1, -36), UDim2.fromOffset(160, 36))
local kindButton = Ui.button(mid, "All", T.Sky, UDim2.fromOffset(100, 30))
kindButton.TextSize = 15
kindButton.ZIndex = 33
local rarityButton = Ui.button(mid, "Any rarity", T.Pink, UDim2.fromOffset(130, 30))
rarityButton.Position = UDim2.fromOffset(108, 0)
rarityButton.TextSize = 15
rarityButton.ZIndex = 33
local search = Instance.new("TextBox")
search.Size = UDim2.new(1, -250, 0, 30)
search.Position = UDim2.fromOffset(246, 0)
search.BackgroundColor3 = T.White
search.PlaceholderText = "Search pets"
search.Text = ""
search.ClearTextOnFocus = false
search.Font = Enum.Font.GothamMedium
search.TextSize = 15
search.TextColor3 = T.Navy
search.ZIndex = 33
Ui.round(search, UDim.new(0.5, 0), 2.5)
search.Parent = mid

local grid = Instance.new("ScrollingFrame")
grid.BackgroundTransparency = 1
grid.BorderSizePixel = 0
grid.Position = UDim2.fromOffset(0, 38)
grid.Size = UDim2.new(1, 0, 1, -38)
grid.ScrollBarThickness = 6
grid.ScrollBarImageColor3 = T.Navy
grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
grid.CanvasSize = UDim2.new()
grid.ZIndex = 32
grid.Parent = mid
local gpad = Instance.new("UIPadding")
gpad.PaddingTop = UDim.new(0, 6)
gpad.PaddingLeft = UDim.new(0, 6)
gpad.Parent = grid
local glayout = Instance.new("UIGridLayout")
glayout.CellSize = UDim2.fromOffset(84, 104)
glayout.CellPadding = UDim2.fromOffset(8, 8)
glayout.SortOrder = Enum.SortOrder.LayoutOrder
glayout.Parent = grid

-- Right: detail ----------------------------------------------------------------
local right = frame(panel.body, UDim2.new(0, 238, 1, -36), UDim2.new(1, -238, 0, 36), T.White)
Ui.round(right, UDim.new(0, 16), 2.5)
local vp = Instance.new("ViewportFrame")
vp.Size = UDim2.new(1, -16, 0, 150)
vp.Position = UDim2.fromOffset(8, 8)
vp.BackgroundColor3 = T.Sky:Lerp(T.White, 0.6)
vp.Ambient = Color3.fromRGB(200, 200, 210)
vp.LightColor = Color3.new(1, 1, 1)
vp.ZIndex = 33
Instance.new("UICorner", vp).CornerRadius = UDim.new(0, 12)
vp.Parent = right
local vpCam = Instance.new("Camera")
vpCam.FieldOfView = 40
vpCam.Parent = vp
vp.CurrentCamera = vpCam

local function line(y, size, color, font, h)
	local t = Ui.label(right, "", size, color or T.Navy, font)
	t.Position = UDim2.fromOffset(10, y)
	t.Size = UDim2.new(1, -20, 0, h or size + 4)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.TextYAlignment = Enum.TextYAlignment.Top
	t.ZIndex = 33
	return t
end
local dName = line(164, 20)
local dTier = line(188, 14, T.Navy, Enum.Font.GothamBold)
local dChain = line(208, 13, T.Navy, Enum.Font.GothamMedium, 34)
local dAbout = line(244, 13, Color3.fromRGB(74, 63, 107), Enum.Font.GothamMedium, 52)
local dWhere = line(298, 13, T.Navy, Enum.Font.GothamMedium, 52)
local dOwned = line(352, 13, T.Navy, Enum.Font.GothamBold, 36)

local spinModel, spinAngle = nil, 0
local function show3D(id, found)
	if spinModel then
		spinModel:Destroy() -- only the pet; the camera stays
	end
	spinModel = nil
	if not id then
		return
	end
	local ok, model = pcall(Models.pet, id, CFrame.new())
	if not ok or not model then
		return
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("ParticleEmitter") or d:IsA("Sparkles") or d:IsA("PointLight") then
			d:Destroy()
		elseif d:IsA("BasePart") and not found then
			d.Color = SILHOUETTE
			d.Material = Enum.Material.SmoothPlastic
		end
	end
	model.Parent = vp
	local _, size = model:GetBoundingBox()
	local dist = math.max(size.X, size.Y, size.Z) * 1.9 + 2
	vpCam.CFrame = CFrame.lookAt(Vector3.new(0, size.Y * 0.35, -dist), Vector3.new(0, size.Y * 0.1, 0))
	spinModel = model
end
RunService.RenderStepped:Connect(function(dt)
	if spinModel and panel.isOpen() and not PlayerSettings.get("reducedMotion") then
		spinAngle += dt * 0.8
		spinModel:PivotTo(CFrame.Angles(0, spinAngle, 0))
	end
end)

local function count(list, id)
	local n = 0
	for _, v in ipairs(list) do
		if v == id then
			n += 1
		end
	end
	return n
end

local function showDetail(id)
	view.picked = id
	if not id then
		return
	end
	local found = Collection.has(state.index, id)
	local name, shiny, stage = PetCatalog.parse(id)
	local egg = Eggs.byName(name)
	local tier = Rarity.ofEgg(name)
	show3D(id, found)
	dName.Text = found and PetCatalog.name(id) or "???"
	dName.TextColor3 = shiny and Color3.fromRGB(190, 130, 0) or T.Navy
	dTier.Text = string.upper(tier) .. "   " .. string.rep(STAR, stage) .. (shiny and "   SHINY" or "")
	dTier.TextColor3 = tier == "???" and T.Navy or rgb(Rarity.color(tier)):Lerp(T.Navy, 0.35)
	local chain = {}
	for s = 1, PetCatalog.MaxStage do
		local sid = PetCatalog.id(name, shiny, s)
		local known = Collection.has(state.index, sid)
		local label = known and PetCatalog.info(sid).name or "???"
		table.insert(chain, s == stage and ("[" .. label .. "]") or label)
	end
	dChain.Text = table.concat(chain, "  →  ")
	local info = PetCatalog.info(id)
	dAbout.Text = found and info.about or "Not found yet. Find it to read about it."
	if stage == 1 then
		local rows = {}
		for _, c in ipairs(Eggs.chances(name)) do
			table.insert(rows, string.format("%s %.1f%%", c.area, c.pct))
		end
		local where = #rows > 0 and table.concat(rows, " · ")
			or ("Only during " .. tostring(egg and egg.event or "its event"))
		dWhere.Text = "Hatch a " .. name .. " egg" .. (shiny and " (2% shiny)" or "") .. "\n" .. where
	else
		local prev = PetCatalog.id(name, shiny, stage - 1)
		dWhere.Text = "Merge 3 × " .. (Collection.has(state.index, prev) and PetCatalog.name(prev) or "???")
	end
	local owned, eq = count(state.inventory, id), count(state.equipped, id)
	local bonus = math.floor(Collection.entryBonus(id) * 100 + 0.5)
	dOwned.Text = string.format("Owned %d  ·  Equipped %d\n%s +%d%% coins forever  ·  %s/s",
		owned, eq, found and "Gives" or "Will give", bonus, Ui.short(Hatch.petRate(id)))
end

local function matches(id)
	local name, shiny = PetCatalog.parse(id)
	if view.family ~= "All" and name ~= view.family then
		return false
	end
	if view.kind == "Normal" and shiny or view.kind == "Shiny" and not shiny then
		return false
	end
	if view.rarity ~= "All" and Rarity.ofEgg(name) ~= view.rarity then
		return false
	end
	local q = string.lower(view.search)
	if q ~= "" then
		-- Search only finds pets you've discovered (names stay a surprise).
		if not Collection.has(state.index, id) or not string.find(string.lower(PetCatalog.name(id)), q, 1, true) then
			return false
		end
	end
	return true
end

function panel.redraw()
	for _, c in ipairs(grid:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	-- Counts per family (normal + shiny, all stages).
	local per = {}
	for _, id in ipairs(Collection.entries()) do
		local name = PetCatalog.parse(id)
		per[name] = per[name] or { 0, 0 }
		per[name][2] += 1
		if Collection.has(state.index, id) then
			per[name][1] += 1
		end
	end
	local found, total = Collection.progress(state.index)
	for name, b in pairs(familyButtons) do
		local c = name == "All" and { found, total } or per[name] or { 0, 0 }
		b.Text = string.format("%s  %d/%d", name, c[1], c[2])
		b.BackgroundColor3 = view.family == name and T.Gold or T.Cream
	end
	kindButton.Text = view.kind
	rarityButton.Text = view.rarity == "All" and "Any rarity" or view.rarity

	local first
	for i, id in ipairs(Collection.entries()) do
		if matches(id) then
			first = first or id
			local name, shiny, stage = PetCatalog.parse(id)
			local has = Collection.has(state.index, id)
			local tile = Instance.new("TextButton")
			tile.Text = ""
			tile.AutoButtonColor = false
			tile.LayoutOrder = i
			tile.BackgroundColor3 = has and T.White or SILHOUETTE:Lerp(T.White, 0.15)
			tile.ZIndex = 33
			local stroke = Ui.round(tile, UDim.new(0, 14), view.picked == id and 4 or 2.5)
			if shiny and has then
				stroke.Color = T.Gold:Lerp(T.Navy, 0.2)
			end
			if view.picked == id then
				stroke.Color = T.Mint:Lerp(T.Navy, 0.2)
			end
			tile.Parent = grid
			local icon = Icons.make(Icons.forPet(name), UDim2.fromOffset(52, 52), UDim2.new(0.5, -26, 0, 6))
			if icon then
				icon.ZIndex = 34
				if not has then
					icon.ImageColor3 = Color3.new(0, 0, 0)
					icon.ImageTransparency = 0.25
				end
				icon.Parent = tile
			end
			local stars = Ui.label(tile, string.rep(STAR, stage), 13, shiny and Color3.fromRGB(200, 140, 0) or T.Navy)
			stars.Position = UDim2.fromOffset(0, 56)
			stars.Size = UDim2.new(1, 0, 0, 14)
			stars.ZIndex = 34
			local nm = Ui.label(tile, has and PetCatalog.name(id) or "???", 12, has and T.Navy or T.Cream)
			nm.Position = UDim2.fromOffset(3, 72)
			nm.Size = UDim2.new(1, -6, 0, 28)
			nm.TextWrapped = true
			nm.TextScaled = true
			nm.ZIndex = 34
			tile.Activated:Connect(function()
				showDetail(id)
				panel.redraw()
			end)
		end
	end
	if not view.picked or not matches(view.picked) then
		showDetail(first)
	end

	-- Title and milestone bar.
	panel.title.Text = string.format("PET INDEX   %d/%d", found, total)
	local reached, nextAt = Collection.milestones(state.index)
	local every = Config.Collection.Milestone.Every
	if nextAt then
		local into = found - reached * every
		fill.Size = UDim2.fromScale(math.clamp(into / every, 0.02, 1), 1)
		barText.Text = string.format("Next milestone: %d/%d found  →  +%d Weather Tokens   (you have %d)",
			found, nextAt, Config.Collection.Milestone.Tokens, state.tokens)
	else
		fill.Size = UDim2.fromScale(1, 1)
		barText.Text = "Every milestone reached!   Weather Tokens: " .. state.tokens
	end
	panel.sub.Text = string.format("Each new pet: +%d%% coins forever (+%d%% for Grown and Grand).  Full sets add more.",
		math.floor(Config.Collection.EntryBonus * 100 + 0.5), math.floor(Config.Collection.StageEntryBonus * 100 + 0.5))
end

kindButton.Activated:Connect(function()
	view.kind = view.kind == "All" and "Normal" or view.kind == "Normal" and "Shiny" or "All"
	panel.redraw()
end)
local TIERS = { "All", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "???" }
rarityButton.Activated:Connect(function()
	local at = table.find(TIERS, view.rarity) or 1
	view.rarity = TIERS[at % #TIERS + 1]
	panel.redraw()
end)
search:GetPropertyChangedSignal("Text"):Connect(function()
	view.search = search.Text
	if panel.isOpen() then
		panel.redraw()
	end
end)

local tutorialEvent = remotes:WaitForChild("Tutorial")
local seen = nil -- Index count when you last opened it (the dot shows new ones)
local showDot = function() end
panel.onOpen = function()
	seen = #state.index
	showDot(false)
	tutorialEvent:FireServer("index") -- the new-player guide's Index step
	panel.redraw()
end
stateEvent.OnClientEvent:Connect(function(s)
	local before = #state.index
	state.index = s.index or state.index
	state.inventory = s.inventory or state.inventory
	state.equipped = s.equipped or state.equipped
	state.tokens = s.tokens or state.tokens
	if panel.isOpen() and #state.index ~= before then
		panel.redraw()
		seen = #state.index
	end
	seen = seen or #state.index
	showDot(#state.index > seen or Ui.hud():GetAttribute("GuideKey") == "IndexButton")
end)

-- The HUD's INDEX button and the I key.
local hud = Ui.hud()
task.spawn(function()
	local side = hud:WaitForChild("Side", 20)
	local indexButton = side and side:WaitForChild("IndexButton", 20)
	if indexButton then
		showDot = Ui.dot(indexButton)
	end
end)
hud:GetAttributeChangedSignal("GuideKey"):Connect(function()
	showDot((seen and #state.index > seen) or hud:GetAttribute("GuideKey") == "IndexButton")
end)
hud:GetAttributeChangedSignal("ToggleIndex"):Connect(function()
	panel.toggle()
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.I then
		panel.toggle()
	end
end)
