-- Marks your own island: a soft green wall around the edge of its ground
-- that fades out going up, so you always know which island is your base.
-- Only you see it. Four thin invisible boxes carry a SurfaceGui with a
-- vertical gradient (solid-ish at the bottom, gone at the top).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))

local player = Players.LocalPlayer
local C = Config.MyIsland
local COLOR = Color3.fromRGB(C.Color[1], C.Color[2], C.Color[3])

local folder -- the current glow (nil when you have no island)
local pulses = {}

local function face(wall, side)
	local gui = Instance.new("SurfaceGui")
	gui.Face = side
	gui.LightInfluence = 0
	gui.Brightness = 2.5
	gui.PixelsPerStud = 8
	gui.Adornee = wall
	gui.Parent = wall
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = COLOR
	fill.Parent = gui
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90 -- top to bottom
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), -- top: gone
		NumberSequenceKeypoint.new(0.55, 1 - C.Strength * 0.4),
		NumberSequenceKeypoint.new(1, 1 - C.Strength), -- bottom: strongest
	})
	fade.Parent = fill
	table.insert(pulses, fill)
end

local function build(island)
	if folder then
		folder:Destroy()
		folder = nil
	end
	table.clear(pulses)
	local ground = island and island:FindFirstChild("Ground")
	if not ground then
		return
	end
	folder = Instance.new("Folder")
	folder.Name = "MyIslandGlow"
	local size = ground.Size
	local top = size.Y / 2 + C.Height / 2
	local sides = {
		{ CFrame.new(0, top, -size.Z / 2), size.X },
		{ CFrame.new(0, top, size.Z / 2), size.X },
		{ CFrame.new(-size.X / 2, top, 0) * CFrame.Angles(0, math.pi / 2, 0), size.Z },
		{ CFrame.new(size.X / 2, top, 0) * CFrame.Angles(0, math.pi / 2, 0), size.Z },
	}
	for _, s in ipairs(sides) do
		local wall = Instance.new("Part")
		wall.Name = "Glow"
		wall.Anchored = true
		wall.CanCollide = false
		wall.CanQuery = false
		wall.CanTouch = false
		wall.CastShadow = false
		wall.Transparency = 1
		wall.Size = Vector3.new(s[2], C.Height, 0.05)
		wall.CFrame = ground.CFrame * s[1]
		wall.Parent = folder
		face(wall, Enum.NormalId.Front)
		face(wall, Enum.NormalId.Back)
	end
	folder.Parent = workspace
end

-- Find your island; islands are handed out after you join.
local function refresh()
	local islands = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Islands")
	local mine
	if islands then
		for _, island in ipairs(islands:GetChildren()) do
			if island:GetAttribute("OwnerId") == player.UserId then
				mine = island
			end
		end
	end
	local current = folder and folder:GetAttribute("Island")
	if (mine and mine.Name) ~= current then
		build(mine)
		if folder then
			folder:SetAttribute("Island", mine.Name)
		end
	end
end

task.spawn(function()
	while true do
		refresh()
		task.wait(2)
	end
end)

-- A slow, gentle breath.
task.spawn(function()
	while true do
		local calm = PlayerSettings.get("reducedMotion")
		for _, fill in ipairs(pulses) do
			TweenService:Create(fill, TweenInfo.new(C.Pulse, Enum.EasingStyle.Sine), {
				BackgroundTransparency = calm and 0 or 0.25,
			}):Play()
		end
		task.wait(C.Pulse)
		for _, fill in ipairs(pulses) do
			TweenService:Create(fill, TweenInfo.new(C.Pulse, Enum.EasingStyle.Sine), { BackgroundTransparency = 0 }):Play()
		end
		task.wait(C.Pulse)
	end
end)
