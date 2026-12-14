-- Draws what a player owns on their island: eggs in the nest (with timers),
-- pets standing around, and bought clouds. Low-fi parts only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Models = require(Shared.Models)
local Hatch = require(Shared.Hatch)
local Rarity = require(Shared.Rarity)
local Collection = require(Shared.Collection)
local PetCatalog = require(Shared.PetCatalog)

local IslandVisuals = {}

-- Set by GameServer: called when someone holds F on an egg in a nest,
-- and when the owner holds R on a pet to sell it.
IslandVisuals.onSteal = nil
IslandVisuals.onSellPet = nil

-- The HUD hides prompts that aren't for you: "owner" = only the island's
-- owner sees it, "others" = everyone but the owner. The server still checks.
local function showFor(prompt, who)
	prompt:SetAttribute("ShowFor", who)
end
IslandVisuals.showFor = showFor

local function folderIn(island, name)
	local f = island:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = island
	end
	return f
end

local function clear(folder)
	for _, child in ipairs(folder:GetChildren()) do
		child:Destroy()
	end
end

local function formatTime(seconds)
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Eggs sitting in the nest, each with a countdown above it.
function IslandVisuals.nest(island, nest, now)
	local folder = folderIn(island, "NestEggs")
	clear(folder)
	local nestPart = island:FindFirstChild("Nest")
	if not nestPart then
		return
	end
	local count = #nest
	for i, slot in ipairs(nest) do
		local angle = (i - 1) / math.max(count, 1) * 2 * math.pi
		local r = count > 1 and 3.2 or 0
		local pos = nestPart.Position + Vector3.new(math.cos(angle) * r, 2.4, math.sin(angle) * r)
		-- Details are welded (not anchored) so the client can wobble the whole egg.
		local part = Models.egg(slot.egg, CFrame.new(pos), 1, false)
		part.Name = "Egg" .. i
		part:SetAttribute("Ends", slot.ends) -- server time it hatches (client builds up to it)
		part.Parent = folder

		-- Anyone but the owner can hold E to steal it (the server checks who).
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Steal"
		prompt.ObjectText = slot.egg .. " egg"
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.HoldDuration = Config.Steal.HoldSeconds
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		showFor(prompt, "others")
		prompt.Parent = part
		local index, eggName = i, slot.egg
		prompt.Triggered:Connect(function(player)
			if IslandVisuals.onSteal then
				IslandVisuals.onSteal(player, island, index, eggName)
			end
		end)

		local gui = Instance.new("BillboardGui")
		gui.Name = "Timer"
		gui.Size = UDim2.new(0, 70, 0, 26)
		gui.StudsOffset = Vector3.new(0, 2.6, 0)
		gui.Adornee = part
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.2
		label.Text = formatTime(slot.ends - now)
		label.Parent = gui
		gui.Parent = part
	end
end

-- Update only the countdown text (cheap, runs every second).
function IslandVisuals.nestTimers(island, nest, now)
	local folder = island:FindFirstChild("NestEggs")
	if not folder then
		return
	end
	for i, slot in ipairs(nest) do
		local part = folder:FindFirstChild("Egg" .. i)
		local label = part and part:FindFirstChild("Timer") and part.Timer:FindFirstChild("Label")
		if part then
			part:SetAttribute("Ends", slot.ends)
		end
		if label then
			label.Text = formatTime(slot.ends - now)
		end
	end
end

-- Island pets stand on pedestals (built by MapBuilder), facing the middle
-- path. Each pedestal's trim glows in the pet's rarity colour, and a small
-- nameplate shows its name, rarity and coins per second.
local INK = Color3.fromRGB(20, 15, 43)
local EMPTY_TRIM = Color3.fromRGB(150, 150, 165)

local function nameplate(model, id)
	local name, shiny = Collection.parse(id)
	local rarity = Rarity.ofEgg(name)
	local c = Rarity.color(rarity)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Nameplate"
	gui.Size = UDim2.fromOffset(130, 36)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4.4 * model:GetScale(), 0) -- bigger pets, higher plate
	gui.MaxDistance = 26 -- only up close, so a full island doesn't turn into a wall of text
	gui.LightInfluence = 0
	local function line(text, y, h, size, color, font)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(0, y)
		t.Size = UDim2.new(1, 0, 0, h)
		t.Font = font or Enum.Font.FredokaOne
		t.TextSize = size
		t.TextColor3 = color
		t.Text = text
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 2
		stroke.Color = INK
		stroke.Parent = t
		t.Parent = gui
	end
	line(PetCatalog.name(id), 0, 18, 16, shiny and Color3.fromRGB(255, 214, 80) or Color3.new(1, 1, 1))
	line(string.upper(rarity) .. "  ·  +" .. Hatch.petRate(id) .. "/s", 18, 16, 11,
		rarity == "???" and Color3.fromRGB(200, 230, 255) or Color3.fromRGB(c[1], c[2], c[3]), Enum.Font.GothamBold)
	gui.Parent = model.PrimaryPart
end

function IslandVisuals.pets(island, pets, capacity)
	capacity = capacity or Config.BasePets
	local folder = folderIn(island, "Pets")
	clear(folder)
	local ground = island:FindFirstChild("Ground")
	local pedestals = island:FindFirstChild("Pedestals")
	if not ground or not pedestals then
		return
	end
	for i = 1, Config.MaxPets do
		local pedestal = pedestals:FindFirstChild("Pedestal" .. i)
		local trim = pedestal and pedestal:FindFirstChild("Trim")
		local id = pets[i]
		-- Spots past your capacity are locked until an Island upgrade.
		local locked = i > capacity
		if pedestal then
			pedestal.Transparency = locked and 0.75 or 0
			pedestal.CanCollide = not locked
			for _, piece in ipairs(pedestal:GetChildren()) do
				if piece:IsA("BasePart") then
					piece.Transparency = locked and 0.8 or 0
				end
			end
		end
		if trim then
			local c = id and Rarity.color(Rarity.ofEgg(id))
			trim.Color = c and Color3.fromRGB(c[1], c[2], c[3]) or EMPTY_TRIM
			trim.Material = id and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
		if pedestal and id then
			local top = pedestal.Position + Vector3.new(0, pedestal.Size.Y / 2 + 1.8, 0)
			-- Face the island's middle path (local x = 0).
			local rel = ground.CFrame:PointToObjectSpace(top)
			local target = ground.CFrame:PointToWorldSpace(Vector3.new(0, rel.Y, rel.Z))
			local model = Models.pet(id, CFrame.lookAt(top, Vector3.new(target.X, top.Y, target.Z)))
			model.Name = id .. "Pet" .. i
			model.Parent = folder
			nameplate(model, id)

			-- The owner can hold R to sell a pet and free its spot.
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Sell pet"
			prompt.ObjectText = PetCatalog.name(id) .. " (+" .. Hatch.petRate(id) .. "/sec)"
			prompt.KeyboardKeyCode = Enum.KeyCode.R
			prompt.HoldDuration = 1
			prompt.MaxActivationDistance = 8
			prompt.RequiresLineOfSight = false
			showFor(prompt, "owner")
			prompt.Parent = model.PrimaryPart
			local index = i
			prompt.Triggered:Connect(function(player)
				if IslandVisuals.onSellPet then
					IslandVisuals.onSellPet(player, island, index, id)
				end
			end)
		end
	end
end

-- Bought clouds become solid and two-tone; empty slots stay faint white.
-- Puffs 2 and 3 are the lower ones, so they get the shade colour.
function IslandVisuals.clouds(island, clouds)
	local slots = island:FindFirstChild("CloudSlots")
	if not slots then
		return
	end
	for k = 1, Config.CloudSlotsPerIsland do
		local slot = slots:FindFirstChild("Slot" .. k)
		if slot then
			local weather = clouds[k]
			local main, shade = Models.cloudColors(weather)
			for _, puff in ipairs(slot:GetChildren()) do
				if puff:IsA("BasePart") then
					local lower = puff.Name == "Puff2" or puff.Name == "Puff3"
					puff.Color = lower and shade or main
					puff.Transparency = weather and 0 or 0.6
				end
			end
		end
	end
end

-- Island upgrade decorations. Each tier adds to the last:
-- 1 flower beds, 2 crystal lamps, 3 floating crystals, 4 golden rim and arch.
local Decor = require(script.Parent.MapDecor)
local GOLD = Color3.fromRGB(255, 205, 70)
local CRYSTAL = { Color3.fromRGB(120, 220, 255), Color3.fromRGB(190, 140, 255), Color3.fromRGB(255, 150, 210) }
function IslandVisuals.tier(island, tier)
	local folder = folderIn(island, "TierDecor")
	if folder:GetAttribute("Tier") == tier then
		return
	end
	folder:SetAttribute("Tier", tier)
	clear(folder)
	local ground = island:FindFirstChild("Ground")
	if not ground or tier <= 0 then
		return
	end
	local top = ground.CFrame * CFrame.new(0, ground.Size.Y / 2, 0)
	local R = Config.Map.IslandRadius
	local rng = Random.new(island.Name:len() * 31 + tier)
	local function box(name, size, cf, color, neon)
		return Decor.part({
			Name = name, Size = size, CFrame = cf, Color = color, CanCollide = false,
			Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic, Parent = folder,
		})
	end
	-- 1: flower beds along both sides.
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -4, 5 }) do
			local bed = top * CFrame.new(side * (R - 4), 0, z)
			box("Bed", Vector3.new(4, 0.6, 7), bed * CFrame.new(0, 0.3, 0), Color3.fromRGB(122, 84, 56))
			box("Soil", Vector3.new(3.4, 0.2, 6.4), bed * CFrame.new(0, 0.65, 0), Color3.fromRGB(92, 62, 42))
			for k = -1, 1 do
				for j = -1, 1, 2 do
					Decor.flower(folder, bed * CFrame.new(j * 0.8, 0.7, k * 2), rng)
				end
			end
		end
	end
	if tier >= 2 then
		-- 2: glowing crystal lamps on the four corners.
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local base = top * CFrame.new(sx * (R - 3), 0, sz * (R - 3))
				box("LampPost", Vector3.new(1, 5, 1), base * CFrame.new(0, 2.5, 0), Color3.fromRGB(70, 66, 90))
				local c = CRYSTAL[(sx + sz) % 3 + 1]
				local gem = box("Crystal", Vector3.new(1.6, 2.4, 1.6), base * CFrame.new(0, 6.2, 0) * CFrame.Angles(0, math.rad(45), 0), c, true)
				local light = Instance.new("PointLight")
				light.Color = c
				light.Range = 14
				light.Brightness = 0.8
				light.Parent = gem
			end
		end
	end
	if tier >= 3 then
		-- 3: big crystals floating over the island.
		for k = 1, 4 do
			local a = (k - 0.5) / 4 * math.pi * 2
			local c = CRYSTAL[k % 3 + 1]
			local cf = top * CFrame.new(math.cos(a) * (R - 6), 16 + k % 2 * 3, math.sin(a) * (R - 6)) * CFrame.Angles(math.rad(20), a, math.rad(15))
			box("FloatCrystal", Vector3.new(2.4, 4.5, 2.4), cf, c, true)
			box("FloatRock", Vector3.new(3.2, 1.4, 3.2), cf * CFrame.new(0, -2.8, 0), Color3.fromRGB(120, 112, 140))
		end
	end
	if tier >= 4 then
		-- 4: a golden rim round the island and a golden arch at the entrance.
		local w = R * 2 + 0.6
		for _, info in ipairs({ { 0, R, w, 0.6 }, { 0, -R, w, 0.6 }, { R, 0, 0.6, w }, { -R, 0, 0.6, w } }) do
			box("GoldRim", Vector3.new(info[3], 0.5, info[4]), top * CFrame.new(info[1], 0.1, info[2]), GOLD, true)
		end
		Decor.arch(folder, top * CFrame.new(0, 0, R - 1), 10, "GOLDEN ISLAND", "GOLDEN ISLAND", GOLD)
	end
end

-- Showcase pedestal by the entrance (left of the path): a tall stepped
-- block with a gold trim; the chosen pet stands on top, a little bigger.
-- id "" = an empty pedestal with a "Showcase" sign.
function IslandVisuals.showcase(island, id)
	local ground = island:FindFirstChild("Ground")
	if not ground then
		return
	end
	local folder = folderIn(island, "Showcase")
	if folder:GetAttribute("Id") == id and #folder:GetChildren() > 0 then
		return -- already showing this
	end
	clear(folder)
	folder:SetAttribute("Id", id)
	local base = ground.CFrame * CFrame.new(-9, ground.Size.Y / 2, 17)
	local function block(name, size, y, color, neon)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = base * CFrame.new(0, y, 0)
		p.Color = color
		p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.Parent = folder
		return p
	end
	block("ShowBase", Vector3.new(5, 0.8, 5), 0.4, Color3.fromRGB(150, 140, 175))
	block("ShowColumn", Vector3.new(3.6, 2.6, 3.6), 2.1, Color3.fromRGB(226, 222, 232))
	block("ShowTrim", Vector3.new(4.2, 0.35, 4.2), 3.5, GOLD, id ~= "")
	local top = block("ShowTop", Vector3.new(4.4, 0.4, 4.4), 3.85, Color3.fromRGB(196, 190, 205))
	if id == "" then
		return
	end
	local at = top.Position + Vector3.new(0, 0.2 + 1.8, 0)
	local look = (ground.CFrame * CFrame.new(-9, 0, 40)).Position
	local ok, model = pcall(Models.pet, id, CFrame.lookAt(at, Vector3.new(look.X, at.Y, look.Z)))
	if ok and model then
		model:ScaleTo(model:GetScale() * 1.25)
		model.Name = "ShowcasePet"
		model.Parent = folder
		nameplate(model, id)
		local star = Instance.new("BillboardGui")
		star.Size = UDim2.fromOffset(140, 26)
		star.StudsOffsetWorldSpace = Vector3.new(0, 1.2, 0)
		star.Adornee = top
		star.MaxDistance = 90
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.Text = "★ SHOWCASE ★"
		label.TextColor3 = GOLD
		label.TextStrokeTransparency = 0.3
		label.Parent = star
		star.Parent = folder
	end
end

function IslandVisuals.clearAll(island)
	for _, name in ipairs({ "NestEggs", "Pets", "Showcase" }) do
		local f = island:FindFirstChild(name)
		if f then
			clear(f)
		end
	end
	IslandVisuals.clouds(island, {})
	IslandVisuals.pets(island, {}, Config.BasePets)
	IslandVisuals.tier(island, 0)
end

return IslandVisuals
