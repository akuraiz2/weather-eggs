-- Draws what a player owns on their island: eggs in the nest (with timers),
-- pets standing around, and bought clouds. Low-fi parts only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)

local IslandVisuals = {}

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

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

-- Egg-shaped part: a block shaped by a sphere mesh.
local function eggPart(name, size, color, cframe, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.CFrame = cframe
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	p.Parent = parent
	return p
end

local function ball(name, size, color, position, parent, neon)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Anchored = true
	p.CanCollide = false
	p.Size = Vector3.new(size, size, size)
	p.Color = color
	p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.Position = position
	p.Parent = parent
	return p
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
		local egg = Eggs.byName(slot.egg)
		local angle = (i - 1) / math.max(count, 1) * 2 * math.pi
		local r = count > 1 and 3.2 or 0
		local pos = nestPart.Position + Vector3.new(math.cos(angle) * r, 2.4, math.sin(angle) * r)
		local part = eggPart("Egg" .. i, Vector3.new(2.2, 2.8, 2.2), egg and rgb(egg.color) or Color3.new(1, 1, 1), CFrame.new(pos), folder)
		if egg and egg.rarity == "Rare" then
			part.Material = Enum.Material.Neon
		end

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
		if label then
			label.Text = formatTime(slot.ends - now)
		end
	end
end

-- Weather piece on a pet's head, by type.
local TOPS = {
	Rain = { color = { 70, 130, 220 }, size = 1.0, neon = false },
	Snow = { color = { 255, 255, 255 }, size = 1.1, neon = false },
	Sun = { color = { 255, 200, 40 }, size = 1.2, neon = true },
	Thunder = { color = { 190, 140, 255 }, size = 1.2, neon = true },
	Rainbow = { color = { 255, 120, 200 }, size = 1.3, neon = true },
}

-- Pets stand in a ring around the island centre, facing in.
function IslandVisuals.pets(island, pets)
	local folder = folderIn(island, "Pets")
	clear(folder)
	local ground = island:FindFirstChild("Ground")
	if not ground then
		return
	end
	local top = ground.Position.Y + Config.Map.IslandHeight / 2
	for i, name in ipairs(pets) do
		local egg = Eggs.byName(name)
		local angle = (i - 1) / Config.MaxPets * 2 * math.pi + 0.3
		local r = Config.Map.IslandRadius * 0.55
		local pos = Vector3.new(ground.Position.X + math.cos(angle) * r, top + 1.9, ground.Position.Z + math.sin(angle) * r)
		local face = CFrame.lookAt(pos, Vector3.new(ground.Position.X, pos.Y, ground.Position.Z))

		local model = Instance.new("Model")
		model.Name = name .. "Pet" .. i
		local body = eggPart("Body", Vector3.new(3, 3.6, 3), egg and rgb(egg.color) or Color3.new(1, 1, 1), face, model)
		if egg and (egg.rarity == "Rare" or egg.rarity == "Event") then
			body.Material = Enum.Material.Neon
			local light = Instance.new("PointLight")
			light.Color = body.Color
			light.Range = 10
			light.Parent = body
		end
		local black = Color3.fromRGB(20, 15, 43)
		ball("EyeL", 0.55, black, (face * CFrame.new(-0.6, 0.4, -1.35)).Position, model)
		ball("EyeR", 0.55, black, (face * CFrame.new(0.6, 0.4, -1.35)).Position, model)
		local t = TOPS[name] or TOPS.Rain
		ball("Top", t.size, rgb(t.color), pos + Vector3.new(0, 2.2, 0), model, t.neon)
		model.PrimaryPart = body
		model.Parent = folder
	end
end

-- Bought clouds become solid and coloured; empty slots stay faint white.
function IslandVisuals.clouds(island, clouds)
	local slots = island:FindFirstChild("CloudSlots")
	if not slots then
		return
	end
	for k = 1, Config.CloudSlotsPerIsland do
		local slot = slots:FindFirstChild("Slot" .. k)
		if slot then
			local weather = clouds[k]
			local color = weather and rgb(Config.CloudColors[weather]) or rgb(Config.Colors.CloudSlot)
			for _, puff in ipairs(slot:GetChildren()) do
				if puff:IsA("BasePart") then
					puff.Color = color
					puff.Transparency = weather and 0 or 0.6
				end
			end
		end
	end
end

function IslandVisuals.clearAll(island)
	for _, name in ipairs({ "NestEggs", "Pets" }) do
		local f = island:FindFirstChild(name)
		if f then
			clear(f)
		end
	end
	IslandVisuals.clouds(island, {})
end

return IslandVisuals
