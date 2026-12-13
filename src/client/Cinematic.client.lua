-- Cinematic touches (client only, looks only):
--  * a join fly-over: letterbox bars, the camera sweeps over the map, the
--    game title comes in, then it lands on your character and the HUD fades in
--  * area titles when you walk into the Storm Field or onto an island
--  * a soft dark vignette round the screen edges
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Screen = require(script.Parent:WaitForChild("Screen"))

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local C = Config.Cinematic
local M = Config.Map
local INK = Color3.fromRGB(20, 15, 43)
local CREAM = Color3.fromRGB(255, 244, 220)

local gui = Instance.new("ScreenGui")
gui.Name = "Cinematic"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5 -- over the HUD
gui.Parent = player:WaitForChild("PlayerGui")

local function label(parent, size, font, textSize, color)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = size
	t.Font = font
	t.TextSize = textSize
	t.TextColor3 = color or CREAM
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = INK
	stroke.Parent = t
	t.Parent = parent
	return t
end

---------------------------------------------------------------------------
-- Vignette: four soft dark edges (gradients, no image needed).
local vignette = Instance.new("Frame")
vignette.Name = "Vignette"
vignette.BackgroundTransparency = 1
vignette.Size = UDim2.fromScale(1, 1)
vignette.ZIndex = 0
vignette.Parent = gui
for _, e in ipairs({
	{ UDim2.fromScale(1, 0.18), UDim2.fromScale(0, 0), 90 },
	{ UDim2.fromScale(1, 0.18), UDim2.fromScale(0, 0.82), -90 },
	{ UDim2.fromScale(0.14, 1), UDim2.fromScale(0, 0), 0 },
	{ UDim2.fromScale(0.14, 1), UDim2.fromScale(0.86, 0), 180 },
}) do
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = Color3.fromRGB(10, 8, 30)
	f.Size = e[1]
	f.Position = e[2]
	f.Active = false
	local g = Instance.new("UIGradient")
	g.Rotation = e[3]
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = f
	f.Parent = vignette
end

---------------------------------------------------------------------------
-- Area titles: a big name with thin lines either side, fades in and out.
local area = Instance.new("Frame")
area.Name = "AreaTitle"
area.BackgroundTransparency = 1
area.AnchorPoint = Vector2.new(0.5, 0)
area.Position = UDim2.fromScale(0.5, 0.17)
area.Size = UDim2.fromOffset(600, 80)
area.Parent = gui
local areaName = label(area, UDim2.new(1, 0, 0, 52), Enum.Font.FredokaOne, 44)
local areaSub = label(area, UDim2.new(1, 0, 0, 24), Enum.Font.GothamBold, 18, Color3.fromRGB(230, 225, 255))
areaSub.Position = UDim2.fromOffset(0, 54)
areaSub:FindFirstChildOfClass("UIStroke").Thickness = 2
local lines = {}
for _, x in ipairs({ 0, 1 }) do
	local line = Instance.new("Frame")
	line.BorderSizePixel = 0
	line.BackgroundColor3 = CREAM
	line.AnchorPoint = Vector2.new(x, 0.5)
	line.Position = UDim2.new(x, 0, 0, 26)
	line.Size = UDim2.fromOffset(90, 3)
	line.Parent = area
	table.insert(lines, line)
end
local areaScale = Instance.new("UIScale")
areaScale.Parent = area

local function setAreaAlpha(a)
	areaName.TextTransparency = a
	areaSub.TextTransparency = a
	areaName:FindFirstChildOfClass("UIStroke").Transparency = a
	areaSub:FindFirstChildOfClass("UIStroke").Transparency = a
	for _, l in ipairs(lines) do
		l.BackgroundTransparency = a
	end
end
setAreaAlpha(1)

local areaToken = 0
local function showArea(name, sub)
	areaToken += 1
	local token = areaToken
	areaName.Text = name
	areaSub.Text = sub or ""
	local width = math.max(260, #name * 26)
	for _, l in ipairs(lines) do
		l.Size = UDim2.fromOffset(0, 3)
		TweenService:Create(l, TweenInfo.new(0.6, Enum.EasingStyle.Quint), { Size = UDim2.fromOffset((600 - width) / 2 - 16, 3) }):Play()
	end
	local n = Screen.noticeScale -- smaller on phones
	areaScale.Scale = 1.15 * n
	TweenService:Create(areaScale, TweenInfo.new(0.6, Enum.EasingStyle.Quint), { Scale = n }):Play()
	local alpha = Instance.new("NumberValue")
	alpha.Value = 1
	alpha.Changed:Connect(function(v)
		if token == areaToken then
			setAreaAlpha(v)
		end
	end)
	TweenService:Create(alpha, TweenInfo.new(0.5), { Value = 0 }):Play()
	task.delay(2.6, function()
		if token == areaToken then
			TweenService:Create(alpha, TweenInfo.new(0.8), { Value = 1 }):Play()
		end
		task.delay(1, alpha.Destroy, alpha)
	end)
end

local function areaAt(pos)
	local edge = M.FieldRadius
	if math.abs(pos.X) <= edge and math.abs(pos.Z) <= edge and pos.Y > M.BaseY - 5 then
		return "field"
	end
	local zones = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zones")
	for _, ground in ipairs(zones and zones:GetChildren() or {}) do
		if ground:IsA("BasePart") and ground:GetAttribute("AreaTitle") then
			local rel = ground.CFrame:PointToObjectSpace(pos)
			local half = ground.Size.X / 2
			if math.abs(rel.X) <= half and math.abs(rel.Z) <= half and rel.Y > -5 then
				return ground
			end
		end
	end
	local islands = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Islands")
	for _, island in ipairs(islands and islands:GetChildren() or {}) do
		local ground = island:FindFirstChild("Ground")
		if ground then
			local rel = ground.CFrame:PointToObjectSpace(pos)
			if math.abs(rel.X) <= M.IslandRadius and math.abs(rel.Z) <= M.IslandRadius and rel.Y > -5 then
				return island
			end
		end
	end
	return nil
end

local introPlaying = false
local function watchAreas()
	local last = nil
	while true do
		task.wait(0.4)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and C.AreaTitles and not introPlaying then
			local now = areaAt(root.Position)
			if now and now ~= last then
				if now == "field" then
					showArea("STORM FIELD", "Catch falling eggs, then carry them home")
				elseif now:GetAttribute("AreaTitle") then
					showArea(now:GetAttribute("AreaTitle"), now:GetAttribute("AreaSub") or "")
				else
					local owner = Players:GetPlayerByUserId(now:GetAttribute("OwnerId") or 0)
					if owner == player then
						showArea("YOUR ISLAND", "Drop eggs in your nest to hatch pets")
					elseif owner then
						showArea(string.upper(owner.DisplayName) .. "'S ISLAND", "Hold E on their nest to steal an egg")
					else
						showArea("ISLAND " .. tostring(now:GetAttribute("Index") or ""), "Nobody lives here yet")
					end
				end
			end
			last = now or last
		end
	end
end

---------------------------------------------------------------------------
-- Join fly-over.
local function letterbox()
	local bars = {}
	for _, top in ipairs({ true, false }) do
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Color3.new(0, 0, 0)
		bar.Size = UDim2.fromScale(1, 0.12)
		bar.AnchorPoint = Vector2.new(0, top and 1 or 0)
		bar.Position = UDim2.fromScale(0, top and 0 or 1)
		bar.ZIndex = 10
		bar.Parent = gui
		TweenService:Create(bar, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {
			Position = UDim2.fromScale(0, top and 0.12 or 0.88),
		}):Play()
		table.insert(bars, { frame = bar, top = top })
	end
	return function()
		for _, b in ipairs(bars) do
			local t = TweenService:Create(b.frame, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(0, b.top and 0 or 1),
			})
			t:Play()
			t.Completed:Once(function()
				b.frame:Destroy()
			end)
		end
	end
end

local function titleCard()
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.42)
	holder.Size = UDim2.fromOffset(700, 160)
	holder.ZIndex = 11
	holder.Parent = gui
	local title = label(holder, UDim2.new(1, 0, 0, 100), Enum.Font.FredokaOne, 92, Color3.new(1, 1, 1))
	title.Text = "WEATHER EGGS"
	title.ZIndex = 12
	title:FindFirstChildOfClass("UIStroke").Thickness = 6
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 150)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 60)),
	})
	grad.Parent = title
	local sub = label(holder, UDim2.new(1, 0, 0, 30), Enum.Font.GothamBold, 22)
	sub.Position = UDim2.fromOffset(0, 108)
	sub.Text = "CATCH  ·  HATCH  ·  COLLECT"
	sub.ZIndex = 12
	local hint = label(gui, UDim2.new(1, 0, 0, 24), Enum.Font.GothamMedium, 16, Color3.fromRGB(220, 220, 235))
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.Position = UDim2.new(0.5, 0, 0.88, -10)
	hint.Text = UserInputService.TouchEnabled and "Tap to skip" or "Click or press any key to skip"
	hint.ZIndex = 12
	hint:FindFirstChildOfClass("UIStroke").Thickness = 1.5

	local scale = Instance.new("UIScale")
	scale.Scale = 0.85
	scale.Parent = holder
	for _, t in ipairs({ title, sub }) do
		t.TextTransparency = 1
		t:FindFirstChildOfClass("UIStroke").Transparency = 1
	end
	task.delay(0.8, function()
		TweenService:Create(scale, TweenInfo.new(1.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		for _, t in ipairs({ title, sub }) do
			TweenService:Create(t, TweenInfo.new(0.8), { TextTransparency = 0 }):Play()
			TweenService:Create(t:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.8), { Transparency = 0 }):Play()
		end
	end)
	return function()
		for _, t in ipairs({ title, sub, hint }) do
			TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
			TweenService:Create(t:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.4), { Transparency = 1 }):Play()
		end
		task.delay(0.5, function()
			holder:Destroy()
			hint:Destroy()
		end)
	end
end

local function playIntro()
	if RunService:IsStudio() and not C.IntroInStudio then
		return
	end
	introPlaying = true
	local hud = player.PlayerGui:WaitForChild("WeatherEggsHUD", 10)
	if hud then
		hud.Enabled = false
	end
	local hideBars = letterbox()
	local hideTitle = titleCard()

	-- The map streams in around your character, so wait for it (and ask for
	-- the middle of the map) before the camera flies over.
	camera.CameraType = Enum.CameraType.Scriptable
	local focus = Vector3.new(0, M.BaseY + 12, 0)
	camera.CFrame = CFrame.lookAt(Vector3.new(-200, M.BaseY + 100, -90), focus)
	local waitStart = os.clock()
	while not player.Character and os.clock() - waitStart < 10 do
		task.wait(0.1)
	end
	pcall(function()
		player:RequestStreamAroundAsync(Vector3.new(0, M.BaseY, 0), 4)
	end)
	local start = os.clock()
	local skipped = false
	local skipConn = UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
			skipped = true
		end
	end)
	while not skipped and os.clock() - start < C.IntroSeconds do
		local a = (os.clock() - start) / C.IntroSeconds
		local ease = a * a * (3 - 2 * a)
		local angle = math.rad(200) + ease * math.rad(70)
		local radius = 230 - ease * 60
		local height = M.BaseY + 95 - ease * 40
		camera.CFrame = CFrame.lookAt(Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius), focus)
		RunService.RenderStepped:Wait()
	end
	skipConn:Disconnect()
	hideTitle()

	-- Land behind your character, then hand the camera back.
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if root then
		local target = root.CFrame * CFrame.new(0, 6, 14)
		local landing = TweenService:Create(camera, TweenInfo.new(skipped and 0.6 or 1.4, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
			CFrame = CFrame.lookAt(target.Position, root.Position + Vector3.new(0, 2, 0)),
		})
		landing:Play()
		landing.Completed:Wait()
	end
	camera.CameraType = Enum.CameraType.Custom
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		camera.CameraSubject = humanoid
	end
	hideBars()
	if hud then
		hud.Enabled = true
	end
	introPlaying = false
end

task.spawn(watchAreas)
task.spawn(playIntro)
