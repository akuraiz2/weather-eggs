-- Draws what a player owns on their island: eggs in the nest (with timers),
-- pets standing around, and bought clouds. Low-fi parts only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Models = require(Shared.Models)
local Hatch = require(Shared.Hatch)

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

-- Pets stand in a ring around the island centre, facing in.
function IslandVisuals.pets(island, pets)
	local folder = folderIn(island, "Pets")
	clear(folder)
	local ground = island:FindFirstChild("Ground")
	if not ground then
		return
	end
	local top = ground.Position.Y + Config.Map.IslandHeight / 2
	-- Leave a gap on the nest's side so pets never stand inside the nest.
	local nest = island:FindFirstChild("Nest")
	local nestAngle = nest and math.atan2(nest.Position.Z - ground.Position.Z, nest.Position.X - ground.Position.X) or 0
	local gap = 1.1 -- radians kept clear each side of the nest
	for i, name in ipairs(pets) do
		local angle = nestAngle + gap + (i - 1) / math.max(Config.MaxPets - 1, 1) * (2 * math.pi - 2 * gap)
		local r = Config.Map.IslandRadius * 0.55
		local pos = Vector3.new(ground.Position.X + math.cos(angle) * r, top + 1.8, ground.Position.Z + math.sin(angle) * r)
		local face = CFrame.lookAt(pos, Vector3.new(ground.Position.X, pos.Y, ground.Position.Z))
		local model = Models.pet(name, face)
		model.Name = name .. "Pet" .. i
		model.Parent = folder

		-- The owner can hold R to sell a pet and free its spot.
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Sell pet"
		prompt.ObjectText = name .. " (+" .. Hatch.petRate(name) .. "/sec)"
		prompt.KeyboardKeyCode = Enum.KeyCode.R
		prompt.HoldDuration = 1
		prompt.MaxActivationDistance = 8
		prompt.RequiresLineOfSight = false
		showFor(prompt, "owner")
		prompt.Parent = model.PrimaryPart
		local index, id = i, name
		prompt.Triggered:Connect(function(player)
			if IslandVisuals.onSellPet then
				IslandVisuals.onSellPet(player, island, index, id)
			end
		end)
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
