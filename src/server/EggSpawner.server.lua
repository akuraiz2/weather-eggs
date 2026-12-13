-- Drops eggs from the storm cloud onto the Storm Field. Players catch them
-- with a prompt (E on PC, tap on phone). The server checks bag space.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local PlayerData = require(script.Parent.PlayerData)

local map = workspace:WaitForChild("Map")
local M = Config.Map
local F = Config.Field

local folder = Instance.new("Folder")
folder.Name = "FieldEggs"
folder.Parent = map

local rng = Random.new()
local fieldTop = M.BaseY + M.FieldHeight / 2

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- Low-fi egg: a block shaped by an egg-like sphere mesh. Rarer = more effects.
local function makeEgg(eggType)
	local egg = Instance.new("Part")
	egg.Name = eggType.name .. "Egg"
	egg.Size = Vector3.new(F.EggSize[1], F.EggSize[2], F.EggSize[3])
	egg.Anchored = true
	egg.CanCollide = false
	egg.Material = Enum.Material.SmoothPlastic
	egg.Color = rgb(eggType.color)
	egg:SetAttribute("EggType", eggType.name)

	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = egg

	if eggType.rarity == "Rare" or eggType.rarity == "Event" then
		egg.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Color = egg.Color
		light.Range = 12
		light.Brightness = 2
		light.Parent = egg
	end
	if eggType.rarity == "Event" then
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = egg.Color
		sparkles.Parent = egg
	end
	return egg
end

local function addCatchPrompt(egg, eggType)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Catch"
	prompt.ObjectText = eggType.name .. " egg (" .. eggType.value .. " coins)"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = F.CatchDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = egg

	prompt.Triggered:Connect(function(player)
		if not egg.Parent then
			return -- someone else caught it first
		end
		local d = PlayerData.get(player)
		if not d then
			return
		end
		if not Eggs.canCarry(d.bag, d.bagSize) then
			PlayerData.toast(player, "Bag full! Take your eggs home to your nest.")
			return
		end
		egg:Destroy()
		table.insert(d.bag, eggType.name)
		PlayerData.push(player)
	end)
end

local function dropEgg()
	local eggType = Eggs.pick(rng:NextNumber())
	local p = Eggs.fieldPoint(rng:NextNumber(), rng:NextNumber())
	local landY = fieldTop + F.EggSize[2] / 2
	local startY = M.BaseY + M.StormCloudHeight - 6

	local egg = makeEgg(eggType)
	egg.CFrame = CFrame.new(p.x, startY, p.z)
	egg.Parent = folder

	local fall = TweenService:Create(
		egg,
		TweenInfo.new(F.FallSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ CFrame = CFrame.new(p.x, landY, p.z) }
	)
	fall:Play()
	fall.Completed:Connect(function()
		if egg.Parent then
			addCatchPrompt(egg, eggType)
		end
	end)

	task.delay(F.FallSeconds + F.DespawnSeconds, function()
		if egg.Parent then
			egg:Destroy()
		end
	end)
end

while true do
	if #folder:GetChildren() < F.MaxEggs then
		dropEgg()
	end
	task.wait(F.SpawnInterval)
end
