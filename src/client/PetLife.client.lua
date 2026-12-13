-- Makes island pets feel alive (client only, just looks): they bob, hop now
-- and then, blink, turn to face you when you're close, give off their
-- weather (drips, flakes, sun sparkles, sparks), and your own pets pop
-- "+coins" one at a time.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Hatch = require(Shared.Hatch)
local Collection = require(Shared.Collection)
local Fx = require(script.Parent:WaitForChild("Fx"))
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))

local player = Players.LocalPlayer
local INK = Color3.fromRGB(20, 15, 43)
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local state = {} -- [model] = { base, phase, nextHop, ... }; cleared when the model is removed

-- Weather particles, one emitter per pet.
local WEATHER = {
	Rain = { color = Color3.fromRGB(43, 130, 246), rate = 2, speed = { 0, 1 }, accel = Vector3.new(0, -30, 0), size = 0.25, life = 0.6 },
	Snow = { color = Color3.fromRGB(220, 240, 255), rate = 2, speed = { 0.5, 1.5 }, accel = Vector3.new(0, -2, 0), size = 0.35, life = 1.6 },
	Sun = { color = Color3.fromRGB(255, 200, 60), rate = 1.5, speed = { 1, 2 }, accel = Vector3.new(0, 1, 0), size = 0.45, life = 1.2 },
	Thunder = { color = Color3.fromRGB(255, 225, 77), rate = 3, speed = { 4, 7 }, accel = Vector3.zero, size = 0.3, life = 0.25 },
	Rainbow = { color = Color3.fromRGB(255, 150, 215), rate = 3, speed = { 1, 2 }, accel = Vector3.new(0, 1, 0), size = 0.5, life = 1.2 },
	Fog = { color = Color3.fromRGB(225, 228, 240), rate = 1.5, speed = { 0.3, 0.8 }, accel = Vector3.new(0, 0.3, 0), size = 0.9, life = 2 },
	Wind = { color = Color3.fromRGB(160, 240, 200), rate = 2, speed = { 3, 5 }, accel = Vector3.new(0, 0.5, 0), size = 0.3, life = 0.8 },
	Hail = { color = Color3.fromRGB(220, 245, 255), rate = 2, speed = { 0, 1 }, accel = Vector3.new(0, -25, 0), size = 0.3, life = 0.6 },
	Tornado = { color = Color3.fromRGB(210, 215, 225), rate = 3, speed = { 4, 6 }, accel = Vector3.new(0, 2, 0), size = 0.35, life = 0.7 },
	Eclipse = { color = Color3.fromRGB(255, 196, 40), rate = 3, speed = { 1, 2 }, accel = Vector3.new(0, 1, 0), size = 0.4, life = 1.2 },
	Cosmic = { color = Color3.fromRGB(200, 230, 255), rate = 5, speed = { 0.5, 1.5 }, accel = Vector3.zero, size = 0.3, life = 2 },
	Aurora = { color = Color3.fromRGB(150, 255, 220), rate = 4, speed = { 1, 2 }, accel = Vector3.new(0, 1.5, 0), size = 0.5, life = 1.6 },
}

-- Stage 1 and 2 pets give off a little weather; Grand (★★★) pets give off
-- their family's weather clearly, a bit bigger, with a soft light.
local function addWeather(model, name, stage)
	local w = WEATHER[name]
	if not w or not model.PrimaryPart then
		return
	end
	local e = Instance.new("ParticleEmitter")
	e.Name = "PetWeather"
	e.Texture = SPARKLE
	e.Color = ColorSequence.new(w.color)
	e.LightEmission = 0.6
	local grand = stage == 3
	e.Size = NumberSequence.new((w.size * Fx.quality() + 0.1) * (grand and 1.35 or 1))
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(w.life)
	e.Rate = w.rate * Fx.quality() * (grand and 1.8 or 0.5)
	e.Speed = NumberRange.new(w.speed[1], w.speed[2])
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = w.accel
	e.Parent = model.PrimaryPart
	if grand and not model.PrimaryPart:FindFirstChild("GrandGlow") then
		local light = Instance.new("PointLight")
		light.Name = "GrandGlow"
		light.Color = w.color
		light.Range = 8
		light.Brightness = 0.5
		light.Shadows = false
		light.Parent = model.PrimaryPart
	end
end

-- "Low" effects: other players' pets lose their rings and sparkles.
local function lowEffects(model, mine)
	local low = PlayerSettings.get("effects") == "Low" and not mine
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("ParticleEmitter") or d:IsA("Sparkles") then
			d.Enabled = not low
		elseif d:IsA("BasePart") and d.Name == "RarityRing" then
			d.LocalTransparencyModifier = low and 1 or 0
		end
	end
end

local function setup(model)
	local id = string.match(model.Name, "^(.-)Pet%d+$")
	local name, shiny, stage = Collection.parse(id)
	local eyes = {}
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and (part.Name == "Eye" or part.Name == "EyeShine") then
			table.insert(eyes, part)
		end
	end
	addWeather(model, name, stage)
	local island = model.Parent and model.Parent.Parent
	local mine = island and island:GetAttribute("OwnerId") == player.UserId
	lowEffects(model, mine)
	local s = {
		base = model:GetPivot(),
		phase = math.random() * 10,
		nextHop = os.clock() + 1 + math.random() * 4,
		hopStart = nil,
		nextBlink = os.clock() + 1 + math.random() * 3,
		eyes = eyes,
		id = id,
		rate = Hatch.petRate(id),
		shiny = shiny,
		mine = mine,
		yaw = 0,
	}
	state[model] = s
	model.AncestryChanged:Connect(function(_, parent)
		if not parent then
			state[model] = nil
		end
	end)
	return s
end

local function myIsland()
	local islands = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Islands")
	if not islands then
		return nil, nil
	end
	for _, island in ipairs(islands:GetChildren()) do
		if island:GetAttribute("OwnerId") == player.UserId then
			return island, islands
		end
	end
	return nil, islands
end

local coinTurn, nextCoin = 0, 0

RunService.RenderStepped:Connect(function(dt)
	local mine, islands = myIsland()
	if not islands then
		return
	end
	local clock = os.clock()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for _, island in ipairs(islands:GetChildren()) do
		local pets = island:FindFirstChild("Pets")
		if pets then
			for _, model in ipairs(pets:GetChildren()) do
				if model:IsA("Model") and model.PrimaryPart and not model:GetAttribute("Popping")
					and Fx.near(model.PrimaryPart.Position, 160) then
					local s = state[model] or setup(model)
					-- Hop now and then.
					if not s.hopStart and clock >= s.nextHop then
						s.hopStart = clock
					end
					local hop = 0
					if s.hopStart then
						local a = (clock - s.hopStart) / 0.4
						if a >= 1 then
							s.hopStart = nil
							s.nextHop = clock + 2 + math.random() * 3
						else
							hop = math.sin(a * math.pi) * 1.3
						end
					end
					local bob = math.sin(clock * 2 + s.phase) * 0.12
					-- Face you when you're close, else face the island centre.
					local targetYaw = 0
					if root then
						local p = s.base.Position
						local delta = root.Position - p
						if delta.Magnitude < 22 then
							local look = s.base.LookVector
							local want = Vector3.new(delta.X, 0, delta.Z).Unit
							targetYaw = math.atan2(-want.X, -want.Z) - math.atan2(-look.X, -look.Z)
							targetYaw = (targetYaw + math.pi) % (2 * math.pi) - math.pi
						end
					end
					s.yaw += (targetYaw - s.yaw) * math.min(1, dt * 6)
					model:PivotTo(s.base * CFrame.new(0, bob + hop, 0) * CFrame.Angles(0, s.yaw, 0))
					-- Blink.
					if clock >= s.nextBlink then
						for _, eye in ipairs(s.eyes) do
							eye.Transparency = 1
						end
						if clock >= s.nextBlink + 0.12 then
							for _, eye in ipairs(s.eyes) do
								eye.Transparency = 0
							end
							s.nextBlink = clock + 2 + math.random() * 4
						end
					end
				end
			end
		end
	end

	-- Your pets take turns popping their coins.
	local pets = mine and mine:FindFirstChild("Pets")
	if pets and clock >= nextCoin then
		local list = pets:GetChildren()
		if #list > 0 then
			nextCoin = clock + math.max(0.6, 4 / #list)
			coinTurn = coinTurn % #list + 1
			local model = list[coinTurn]
			local s = model and state[model]
			if s and model.PrimaryPart then
				Fx.float(model.PrimaryPart.Position + Vector3.new(0, 3.5, 0), "+" .. s.rate, s.shiny and Color3.fromRGB(255, 214, 80) or Color3.fromRGB(255, 201, 60))
			end
		end
	end
end)

PlayerSettings.changed:Connect(function(key)
	if key == "effects" then
		for model, s in pairs(state) do
			lowEffects(model, s.mine)
		end
	end
end)
