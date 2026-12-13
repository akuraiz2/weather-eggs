-- Draws what a player owns on their island: eggs in the nest (with timers),
-- pets standing around, and bought clouds. Low-fi parts only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Models = require(Shared.Models)

local IslandVisuals = {}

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
		local part = Models.egg(slot.egg, CFrame.new(pos), 1, true)
		part.Name = "Egg" .. i
		part.Parent = folder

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
		local angle = (i - 1) / Config.MaxPets * 2 * math.pi + 0.3
		local r = Config.Map.IslandRadius * 0.55
		local pos = Vector3.new(ground.Position.X + math.cos(angle) * r, top + 1.8, ground.Position.Z + math.sin(angle) * r)
		local face = CFrame.lookAt(pos, Vector3.new(ground.Position.X, pos.Y, ground.Position.Z))
		local model = Models.pet(name, face)
		model.Name = name .. "Pet" .. i
		model.Parent = folder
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
