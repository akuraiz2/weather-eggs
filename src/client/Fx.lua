-- Client effects library. Every effect is one function; FxPlayer and the HUD
-- call these. Effects only look; the server decides everything.
-- Quality scales particle counts (lower on phones and low graphics).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eggs = require(Shared.Eggs)
local Models = require(Shared.Models)
local Icons = require(Shared.Icons)
local Config = require(Shared.Config)
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))
local Screen = require(script.Parent:WaitForChild("Screen"))

local Fx = {}
local player = Players.LocalPlayer

local INK = Color3.fromRGB(20, 15, 43)
local GOLD = Color3.fromRGB(255, 201, 60)
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local folder = Instance.new("Folder")
folder.Name = "ClientFx"
folder.Parent = workspace

-- 0.3 .. 1: how many particles to spawn. The Effects setting wins; "Auto"
-- guesses from the Roblox graphics level and the device.
function Fx.quality()
	local level = Config.EffectsQuality[PlayerSettings.get("effects")]
	if level then
		return level
	end
	local q = 0.8
	pcall(function()
		local level = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
		if level > 0 then
			q = level / 10
		end
	end)
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		q *= 0.6
	end
	return math.clamp(q, 0.3, 1)
end

function Fx.eggColors(name)
	local egg = Eggs.byName(name)
	if not egg then
		return Color3.new(1, 1, 1), INK, nil
	end
	local c, a = egg.color, egg.accent or egg.color
	return Color3.fromRGB(c[1], c[2], c[3]), Color3.fromRGB(a[1], a[2], a[3]), egg.rarity
end

-- An invisible anchored part to hang effects on.
local function anchor(pos, life)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(pos)
	p.Parent = folder
	Debris:AddItem(p, life or 2)
	return p
end

-- A burst of glowing sparkles.
function Fx.burst(pos, color, count, speed, size)
	local p = anchor(pos, 2)
	local e = Instance.new("ParticleEmitter")
	e.Texture = SPARKLE
	e.Color = ColorSequence.new(color)
	e.LightEmission = 1
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size or 0.9),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(0.35, 0.7)
	e.Speed = NumberRange.new((speed or 14) * 0.5, speed or 14)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 4
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-180, 180)
	e.Enabled = false
	e.Parent = p
	e:Emit(math.max(1, math.floor((count or 12) * Fx.quality())))
end

-- A flat ring that grows and fades (landing dust, shockwaves).
function Fx.ring(pos, color, from, to, time, transparency)
	local r = Instance.new("Part") -- a flat square (blocky style)
	r.Anchored = true
	r.CanCollide = false
	r.CanQuery = false
	r.CanTouch = false
	r.Material = Enum.Material.Neon
	r.Color = color
	r.Transparency = transparency or 0.3
	r.Size = Vector3.new(from, 0.15, from)
	r.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(math.random(0, 89)), 0)
	r.Parent = folder
	local t = time or 0.45
	TweenService:Create(r, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(to, 0.15, to),
		Transparency = 1,
	}):Play()
	Debris:AddItem(r, t + 0.1)
end

-- Text that floats up from a world point and fades.
function Fx.float(pos, message, color, big)
	if not PlayerSettings.get("popups") then
		return
	end
	local p = anchor(pos, 1.6)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, big and 220 or 160, 0, big and 56 or 40)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Adornee = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = message
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextStrokeColor3 = INK
	label.TextStrokeTransparency = 0
	label.Parent = gui
	gui.Parent = p
	local scale = Instance.new("UIScale")
	scale.Scale = 0.4
	scale.Parent = label
	TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(p, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = CFrame.new(pos + Vector3.new(0, 4, 0)),
	}):Play()
	task.delay(0.8, function()
		TweenService:Create(label, TweenInfo.new(0.6), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)
end

-- A copy of an egg flies along an arc from `from` to wherever `to()` is now.
function Fx.flyEgg(name, from, to, time, height, scale, done)
	local egg = Models.egg(name, CFrame.new(from), scale or 0.6, false)
	for _, part in ipairs(egg:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	egg.CanCollide = false
	egg.CanQuery = false
	egg.Parent = folder
	time = time or 0.35
	local start = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local a = math.min(1, (os.clock() - start) / time)
		local target = type(to) == "function" and to() or to
		if not target then
			a = 1
			target = from
		end
		local e = a * a * (3 - 2 * a) -- smooth start and end
		local pos = from:Lerp(target, e) + Vector3.new(0, math.sin(a * math.pi) * (height or 4), 0)
		egg.CFrame = CFrame.new(pos) * CFrame.Angles(0, a * 6, a * 2)
		if a >= 1 then
			conn:Disconnect()
			egg:Destroy()
			if done then
				done(target)
			end
		end
	end)
end

-- Where a character's back is (eggs fly here when caught).
function Fx.backOf(p)
	local character = (p or player).Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root and (root.CFrame * CFrame.new(0, 0, 0.9)).Position
end

-- Scale a GUI object up and back (a "bump").
function Fx.bump(guiObject, amount)
	if not guiObject then
		return
	end
	local scale = guiObject:FindFirstChild("BumpScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "BumpScale"
		scale.Parent = guiObject
	end
	scale.Scale = 1 + (amount or 0.12)
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- Coins fly from a world point to the Coins pill on the HUD.
function Fx.coinsToHud(worldPos, count)
	local gui = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("WeatherEggsHUD")
	local pill = gui and gui:FindFirstChild("Coins")
	local camera = workspace.CurrentCamera
	if not pill or not camera then
		return
	end
	local screen, onScreen = camera:WorldToViewportPoint(worldPos)
	local inset = game:GetService("GuiService"):GetGuiInset()
	local start = onScreen and Vector2.new(screen.X, screen.Y - inset.Y) or (camera.ViewportSize / 2)
	local target = pill.AbsolutePosition + Vector2.new(26, pill.AbsoluteSize.Y / 2)
	count = math.clamp(math.floor((count or 5) * Fx.quality() + 0.5), 1, 14)
	for i = 1, count do
		task.delay((i - 1) * 0.04, function()
			local coin = Icons.make("coin", UDim2.new(0, 26, 0, 26))
			if not coin then
				coin = Instance.new("Frame")
				coin.Size = UDim2.new(0, 22, 0, 22)
				coin.BackgroundColor3 = GOLD
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0.5, 0)
				corner.Parent = coin
				local stroke = Instance.new("UIStroke")
				stroke.Thickness = 3
				stroke.Color = INK
				stroke.Parent = coin
			end
			coin.AnchorPoint = Vector2.new(0.5, 0.5)
			coin.ZIndex = 30
			local spread = Vector2.new(math.random(-40, 40), math.random(-40, 20))
			coin.Position = UDim2.new(0, start.X, 0, start.Y)
			coin.Parent = gui
			local mid = start + spread
			local out = TweenService:Create(coin, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0, mid.X, 0, mid.Y),
			})
			out:Play()
			out.Completed:Wait()
			local fly = TweenService:Create(coin, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0, target.X, 0, target.Y),
				Size = UDim2.new(0, 14, 0, 14),
			})
			fly:Play()
			fly.Completed:Wait()
			coin:Destroy()
			Fx.bump(pill, 0.08)
		end)
	end
end

-- A short camera shake (strength in studs).
function Fx.shake(strength, time)
	if not PlayerSettings.get("cameraShake") then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local start = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local a = (os.clock() - start) / (time or 0.3)
		if a >= 1 or not humanoid.Parent then
			humanoid.CameraOffset = Vector3.zero
			conn:Disconnect()
			return
		end
		local s = (strength or 0.5) * (1 - a)
		humanoid.CameraOffset = Vector3.new(math.random(-100, 100) / 100 * s, math.random(-100, 100) / 100 * s, 0)
	end)
end

-- Distance from the camera (skip far-away effects).
function Fx.near(pos, range)
	local camera = workspace.CurrentCamera
	return camera and (camera.CFrame.Position - pos).Magnitude <= (range or 150)
end

-- Big text that slams onto the screen, holds, then fades (SHINY!, NEW!).
function Fx.banner(title, color, sub)
	local gui = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("WeatherEggsHUD")
	if not gui then
		return
	end
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 0, 0.32, 0)
	frame.Size = UDim2.new(0, 520, 0, sub and 120 or 90)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 40
	frame.Parent = gui
	-- Notifications are smaller on phones (Screen.noticeScale).
	local size = Screen.noticeScale
	local scale = Instance.new("UIScale")
	scale.Scale = PlayerSettings.get("reducedMotion") and size or size * 2.4
	scale.Parent = frame
	local function line(textValue, y, h, size, c)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.new(0, 0, 0, y)
		t.Size = UDim2.new(1, 0, 0, h)
		t.Font = Enum.Font.FredokaOne
		t.TextSize = size
		t.Text = textValue
		t.TextColor3 = c
		t.TextStrokeColor3 = INK
		t.TextStrokeTransparency = 0
		t.ZIndex = 41
		t.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 4
		stroke.Color = INK
		stroke.Parent = t
		return t
	end
	local a = line(title, 0, 80, 72, color)
	local b = sub and line(sub, 80, 36, 28, Color3.new(1, 1, 1))
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = size }):Play()
	task.delay(1.6, function()
		for _, t in ipairs({ a, b }) do
			if t then
				TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
				TweenService:Create(t.UIStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end
		TweenService:Create(scale, TweenInfo.new(0.4), { Scale = size * 0.8 }):Play()
		task.wait(0.45)
		frame:Destroy()
	end)
end

-- A full-screen colour flash.
function Fx.screenFlash(color, strength)
	if PlayerSettings.get("reducedMotion") then
		return
	end
	local gui = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("WeatherEggsHUD")
	if not gui then
		return
	end
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 1, 0)
	f.BackgroundColor3 = color
	f.BackgroundTransparency = 1 - (strength or 0.5)
	f.BorderSizePixel = 0
	f.ZIndex = 35
	f.Parent = gui
	TweenService:Create(f, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	Debris:AddItem(f, 0.6)
end

-- Shell pieces fly out of a cracked egg.
function Fx.shell(pos, color, count)
	for _ = 1, math.max(3, math.floor((count or 8) * Fx.quality())) do
		local piece = Instance.new("Part")
		piece.Anchored = true
		piece.CanCollide = false
		piece.CanQuery = false
		piece.CanTouch = false
		piece.Size = Vector3.new(0.7, 0.5, 0.25)
		piece.Color = color
		piece.Material = Enum.Material.SmoothPlastic
		piece.CFrame = CFrame.new(pos) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		piece.Parent = folder
		local dir = Vector3.new(math.random(-100, 100), math.random(40, 120), math.random(-100, 100)).Unit
		TweenService:Create(piece, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(pos + dir * 5 + Vector3.new(0, -1, 0)) * CFrame.Angles(math.random() * 9, math.random() * 9, 0),
			Transparency = 1,
		}):Play()
		Debris:AddItem(piece, 0.8)
	end
end

-- A quick light flash at a point.
function Fx.light(pos, color, brightness, range, time)
	local p = anchor(pos, (time or 0.5) + 0.1)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Brightness = brightness or 6
	l.Range = range or 18
	l.Parent = p
	TweenService:Create(l, TweenInfo.new(time or 0.5), { Brightness = 0 }):Play()
end

-- A vertical beam of light that fades (shiny hatch, rebirth).
function Fx.pillar(pos, color, height, time)
	local b = Instance.new("Part")
	b.Anchored = true
	b.CanCollide = false
	b.CanQuery = false
	b.CanTouch = false
	b.Material = Enum.Material.Neon
	b.Color = color
	b.Transparency = 0.2
	b.Size = Vector3.new(3, height or 60, 3)
	b.CFrame = CFrame.new(pos + Vector3.new(0, (height or 60) / 2, 0))
	b.Parent = folder
	TweenService:Create(b, TweenInfo.new(time or 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = Vector3.new(0.2, height or 60, 0.2),
		Transparency = 1,
	}):Play()
	Debris:AddItem(b, (time or 1.2) + 0.1)
end

-- Pop a model in: grows from small with an overshoot and a little hop.
-- Each part's own size and offset are remembered and put back exactly at
-- the end (ScaleTo could leave late-streamed parts 5x too big).
function Fx.popModel(model)
	if not model or not model.PrimaryPart then
		return
	end
	local base = model:GetPivot()
	local parts = {}
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			table.insert(parts, { part = p, size = p.Size, offset = base:ToObjectSpace(p.CFrame) })
		end
	end
	model:SetAttribute("Popping", true) -- PetLife leaves it alone until done
	local function place(scale, lift)
		local pivot = base + Vector3.new(0, lift, 0)
		for _, r in ipairs(parts) do
			if r.part.Parent then
				r.part.Size = r.size * scale
				r.part.CFrame = pivot * (r.offset - r.offset.Position + r.offset.Position * scale)
			end
		end
	end
	place(0.2, 0)
	local start = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not model.Parent then
			conn:Disconnect()
			return
		end
		local a = math.min(1, (os.clock() - start) / 0.45)
		-- overshoot: 0.2 -> 1.15 -> 1
		local s = a < 0.6 and (0.2 + (1.15 - 0.2) * (a / 0.6)) or (1.15 - 0.15 * ((a - 0.6) / 0.4))
		place(a >= 1 and 1 or s, a >= 1 and 0 or math.sin(a * math.pi) * 2.5)
		if a >= 1 then
			conn:Disconnect()
			model:SetAttribute("Popping", nil)
		end
	end)
end

return Fx
