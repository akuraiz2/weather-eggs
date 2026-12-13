-- Client: shows the HUD. It never decides coins or rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eggs = require(Shared.Eggs)
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")
local toastEvent = remotes:WaitForChild("Toast")

local INK = Color3.fromRGB(20, 15, 43)
local YOLK = Color3.fromRGB(255, 201, 60)
local CREAM = Color3.fromRGB(255, 244, 220)
local EMPTY = Color3.fromRGB(60, 56, 90)

local gui = Instance.new("ScreenGui")
gui.Name = "WeatherEggsHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function round(obj, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius or UDim.new(0.5, 0)
	corner.Parent = obj
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 4
	stroke.Color = INK
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = obj
end

-- A rounded "sticker" pill with a thick outline.
local function pill(name, pos, size, color)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = color
	round(f)
	f.Parent = gui
	return f
end

local function text(parent, value, size, color)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -24, 1, 0)
	t.Position = UDim2.new(0, 12, 0, 0)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextSize = size
	t.TextColor3 = color or INK
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Text = value
	t.Parent = parent
	return t
end

local coinsPill = pill("Coins", UDim2.new(0, 16, 0, 16), UDim2.new(0, 200, 0, 52), YOLK)
local coinsText = text(coinsPill, "Coins: ...", 28)

local islandPill = pill("Island", UDim2.new(0, 16, 0, 78), UDim2.new(0, 200, 0, 40), CREAM)
local islandText = text(islandPill, "Island: ...", 20)

-- Bag: one egg-shaped slot per space, filled with the egg's colour.
local bagFrame = pill("Bag", UDim2.new(0.5, -170, 1, -96), UDim2.new(0, 340, 0, 64), INK)
local bagLabel = text(bagFrame, "Bag", 18, CREAM)
bagLabel.Size = UDim2.new(0, 70, 1, 0)
local slots = Instance.new("Frame")
slots.BackgroundTransparency = 1
slots.Position = UDim2.new(0, 80, 0, 10)
slots.Size = UDim2.new(1, -96, 1, -20)
slots.Parent = bagFrame
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 6)
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Parent = slots

local function drawBag(bag, bagSize)
	for _, child in ipairs(slots:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for i = 1, bagSize do
		local slot = Instance.new("Frame")
		slot.Size = UDim2.new(0, 30, 0, 38)
		local name = bag[i]
		local egg = name and Eggs.byName(name)
		slot.BackgroundColor3 = egg and Color3.fromRGB(egg.color[1], egg.color[2], egg.color[3]) or EMPTY
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = slot
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 2
		stroke.Color = CREAM
		stroke.Parent = slot
		slot.LayoutOrder = i
		slot.Parent = slots
	end
	bagLabel.Text = string.format("Bag %d/%d", #bag, bagSize)
	-- Widen the bar to fit bigger bags later.
	local width = 96 + bagSize * 36
	bagFrame.Size = UDim2.new(0, width, 0, 64)
	bagFrame.Position = UDim2.new(0.5, -width / 2, 1, -96)
end

-- Toast: a short message that pops up, then fades.
local toast = pill("Toast", UDim2.new(0.5, -220, 0, 90), UDim2.new(0, 440, 0, 48), CREAM)
toast.Visible = false
local toastText = text(toast, "", 22)
toastText.TextXAlignment = Enum.TextXAlignment.Center
local toastId = 0

toastEvent.OnClientEvent:Connect(function(message)
	toastId += 1
	local myId = toastId
	toastText.Text = message
	toast.Visible = true
	toast.Position = UDim2.new(0.5, -220, 0, 70)
	TweenService:Create(toast, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, -220, 0, 90) }):Play()
	task.delay(2.2, function()
		if toastId == myId then
			toast.Visible = false
		end
	end)
end)

stateEvent.OnClientEvent:Connect(function(state)
	coinsText.Text = "Coins: " .. tostring(state.coins)
	if state.island and state.island > 0 then
		islandText.Text = "Island " .. tostring(state.island)
	else
		islandText.Text = "No free island"
	end
	drawBag(state.bag or {}, state.bagSize or 0)
end)
