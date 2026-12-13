-- Animated rarity effects (client only, looks only) for anything tagged
-- "RarityFx" by Models.rarityAura (Legendary and up):
--  * Legendary: a gold square ring that pulses under it
--  * Mythical: three crystals orbiting it
--  * "???": orbiting stars in shifting colours, its "CosmicGlow" parts cycle
--    through colours, and it glitches (jitters and flickers) now and then
-- Only effects near the camera are animated.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarity = require(Shared.Rarity)

local camera = workspace.CurrentCamera
local folder = Instance.new("Folder")
folder.Name = "RarityFx"
folder.Parent = workspace

local RANGE = 220
local active = {} -- root -> state

local function cube(color, size)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = Vector3.new(size, size, size)
	p.Parent = folder
	return p
end

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function setup(root)
	local rarity = root:GetAttribute("Rarity")
	local s = root:GetAttribute("FxScale") or 1
	local state = { rarity = rarity, s = s, parts = {}, glows = {}, phase = math.random() * 6, nextGlitch = os.clock() + 2 }
	if rarity == "Legendary" then
		local ring = cube(rgb(Rarity.color("Legendary")), 1)
		ring.Size = Vector3.new(4 * s, 0.12, 4 * s)
		ring.Transparency = 0.4
		state.ring = ring
		table.insert(state.parts, ring)
	elseif rarity == "Mythical" then
		for k = 1, 3 do
			local c = cube(k == 2 and Color3.new(1, 1, 1) or rgb(Rarity.color("Mythical")), 0.45 * s)
			table.insert(state.parts, c)
		end
	elseif rarity == "???" then
		for k = 1, 5 do
			table.insert(state.parts, cube(Color3.new(1, 1, 1), (0.3 + (k % 2) * 0.15) * s))
		end
		local model = root:FindFirstAncestorOfClass("Model") or root
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "CosmicGlow" then
				table.insert(state.glows, d)
			end
		end
		for _, d in ipairs(root:GetChildren()) do
			if d:IsA("BasePart") and d.Name == "CosmicGlow" then
				table.insert(state.glows, d)
			end
		end
	end
	active[root] = state
end

local function teardown(root)
	local state = active[root]
	if state then
		for _, p in ipairs(state.parts) do
			p:Destroy()
		end
		active[root] = nil
	end
end

for _, root in ipairs(CollectionService:GetTagged("RarityFx")) do
	setup(root)
end
CollectionService:GetInstanceAddedSignal("RarityFx"):Connect(setup)
CollectionService:GetInstanceRemovedSignal("RarityFx"):Connect(teardown)

local function animate(root, state, t, camPos)
	local pos = root.Position
	local near = (pos - camPos).Magnitude < RANGE
	for _, p in ipairs(state.parts) do
		p.Transparency = near and (p == state.ring and p.Transparency or 0) or 1
	end
	if not near then
		return
	end
	local s = state.s
	local a = t + state.phase
	if state.ring then
		local pulse = (a * 0.8) % 1
		state.ring.Size = Vector3.new((3 + pulse * 3) * s, 0.12, (3 + pulse * 3) * s)
		state.ring.Transparency = 0.3 + pulse * 0.7
		state.ring.CFrame = CFrame.new(pos - Vector3.new(0, 1.4 * s, 0)) * CFrame.Angles(0, a * 0.5, 0)
	elseif state.rarity == "Mythical" then
		for k, p in ipairs(state.parts) do
			local ang = a * 1.6 + k * (2 * math.pi / 3)
			p.CFrame = CFrame.new(pos + Vector3.new(math.cos(ang) * 2.4 * s, math.sin(a * 2 + k) * 0.6 * s, math.sin(ang) * 2.4 * s))
				* CFrame.Angles(a * 2, a * 3, 0)
		end
	elseif state.rarity == "???" then
		local hue = (a * 0.15) % 1
		for k, p in ipairs(state.parts) do
			local ang = -a * 1.1 + k * (2 * math.pi / #state.parts)
			local r = (2.2 + math.sin(a * 1.3 + k) * 0.5) * s
			p.Color = Color3.fromHSV((hue + k * 0.17) % 1, 0.55, 1)
			p.CFrame = CFrame.new(pos + Vector3.new(math.cos(ang) * r, math.cos(a + k) * 1.2 * s, math.sin(ang) * r)) * CFrame.Angles(a, a * 1.5, 0)
		end
		for _, g in ipairs(state.glows) do
			g.Color = Color3.fromHSV(hue, 0.7, 1)
		end
		-- Glitch: a quick jitter and flicker every few seconds.
		if t >= state.nextGlitch then
			state.nextGlitch = t + 1.5 + math.random() * 3
			for _, p in ipairs(state.parts) do
				p.Transparency = 1
			end
			for _, g in ipairs(state.glows) do
				g.Color = math.random() < 0.5 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
			end
		end
	end
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local camPos = camera.CFrame.Position
	for root, state in pairs(active) do
		if not root.Parent then
			teardown(root)
		else
			animate(root, state, t, camPos)
		end
	end
end)
