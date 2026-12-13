-- Client: shows the HUD. It never decides coins or rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")

local INK = Color3.fromRGB(20, 15, 43)
local YOLK = Color3.fromRGB(255, 201, 60)
local CREAM = Color3.fromRGB(255, 244, 220)

local gui = Instance.new("ScreenGui")
gui.Name = "WeatherEggsHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

-- A rounded "sticker" pill with a thick outline.
local function pill(name, pos, size, color)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = color
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = f
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 4
	stroke.Color = INK
	stroke.Parent = f
	f.Parent = gui
	return f
end

local function text(parent, value, size)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -24, 1, 0)
	t.Position = UDim2.new(0, 12, 0, 0)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextSize = size
	t.TextColor3 = INK
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Text = value
	t.Parent = parent
	return t
end

local coinsPill = pill("Coins", UDim2.new(0, 16, 0, 16), UDim2.new(0, 200, 0, 52), YOLK)
local coinsText = text(coinsPill, "Coins: ...", 28)

local islandPill = pill("Island", UDim2.new(0, 16, 0, 78), UDim2.new(0, 200, 0, 40), CREAM)
local islandText = text(islandPill, "Island: ...", 20)

stateEvent.OnClientEvent:Connect(function(state)
	coinsText.Text = "Coins: " .. tostring(state.coins)
	if state.island and state.island > 0 then
		islandText.Text = "Island " .. tostring(state.island)
	else
		islandText.Text = "No free island"
	end
end)
