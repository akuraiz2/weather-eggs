-- Walking and running. Walk speed comes from the Speed upgrade; hold Shift
-- (or the phone RUN button) to run while stamina lasts. Running widens the
-- camera a little and kicks up dust. While carrying a stolen egg the server
-- controls your speed, so running is off.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Eggs = require(ReplicatedStorage.Shared.Eggs)
local Fx = require(script.Parent:WaitForChild("Fx"))
local stateEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("State")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local M = Config.Move

local speedLevel, staminaLevel, speedBonus, staminaMult = 0, 0, 0, 1
local bag, carryBonus = {}, 0
stateEvent.OnClientEvent:Connect(function(state)
	-- Rare eggs are heavy: they slow you down until you get them home.
	bag = state.bag or {}
	carryBonus = state.bonus and state.bonus.carry or 0
	speedLevel = state.speedLevel or 0
	-- Equipped pets + store boosts/passes add walk speed; Turbo doubles stamina.
	speedBonus = (state.bonus and state.bonus.speed or 0) + (state.store and state.store.walk or 0)
	staminaMult = state.store and state.store.stamina or 1
	staminaLevel = state.staminaLevel or 0
end)

local function maxStamina()
	return (M.Stamina + staminaLevel * M.StaminaStep) * staminaMult
end

local stamina = maxStamina()
local held = false
local tired = false -- ran out: wait until you let go before running again
local lastRun = 0
local nextDust = 0

ContextActionService:BindAction("Sprint", function(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		held = true
	elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
		held = false
		tired = false
	end
	return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("Sprint", "RUN")
ContextActionService:SetPosition("Sprint", UDim2.new(1, -190, 1, -120))

-- Stamina bar above the bag (only shows when not full).
local gui = player:WaitForChild("PlayerGui"):WaitForChild("WeatherEggsHUD")
local bar = Instance.new("Frame")
bar.Name = "Stamina"
bar.AnchorPoint = Vector2.new(0.5, 1)
bar.Position = UDim2.new(0.5, 0, 1, -96)
bar.Size = UDim2.new(0, 260, 0, 16)
bar.BackgroundColor3 = Color3.fromRGB(20, 15, 43)
bar.Visible = false
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.5, 0)
corner.Parent = bar
local fill = Instance.new("Frame")
fill.Size = UDim2.new(1, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(91, 227, 176)
fill.Parent = bar
corner:Clone().Parent = fill
local barScale = Instance.new("UIScale")
barScale.Parent = bar
bar.Parent = gui

local fov = 70
RunService.RenderStepped:Connect(function(dt)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return
	end
	local carrying = character:FindFirstChild("StolenEgg") ~= nil
	local moving = humanoid.MoveDirection.Magnitude > 0.1
	local running = held and not tired and moving and not carrying and stamina > 0
	local top = maxStamina()
	if running then
		stamina = math.max(0, stamina - M.Drain * dt)
		lastRun = os.clock()
		if stamina <= 0 then
			tired = true
		end
	elseif os.clock() - lastRun > M.RegenDelay then
		stamina = math.min(top, stamina + M.Regen * dt)
	end

	if not carrying then
		local walk = M.WalkSpeed + speedLevel * M.SpeedStep + speedBonus
		walk -= Eggs.slowdown(bag, carryBonus, walk)
		humanoid.WalkSpeed = running and walk * M.SprintMultiplier or walk
	end

	-- Camera widens while running.
	local wantFov = running and 80 or 70
	fov += (wantFov - fov) * math.min(1, dt * 8)
	camera.FieldOfView = fov

	-- Dust puffs at your feet.
	if running and os.clock() >= nextDust and humanoid.FloorMaterial ~= Enum.Material.Air then
		nextDust = os.clock() + 0.2
		Fx.ring(root.Position - Vector3.new(0, 2.8, 0), Color3.fromRGB(240, 240, 250), 0.5, 3.5, 0.35, 0.5)
	end

	-- Bar.
	local v = camera.ViewportSize
	barScale.Scale = math.clamp(math.min(v.X / 1280, v.Y / 760), 0.55, 1.15)
	bar.Visible = stamina < top - 0.5
	fill.Size = UDim2.new(stamina / top, 0, 1, 0)
	fill.BackgroundColor3 = tired and Color3.fromRGB(255, 107, 107) or Color3.fromRGB(91, 227, 176)
end)
