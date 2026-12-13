-- Wind gusts on the narrow Storm's Edge paths (client: your character's
-- physics belong to you). While you stand on a plank path marked "Gusty",
-- a gust comes every few seconds: a warning (streaks, "GUST!") and then a
-- sideways shove. Fall off and the cloud sea takes you (and your bag).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Fx = require(script.Parent:WaitForChild("Fx"))
local player = Players.LocalPlayer
local E = Config.Zones.Edge
local WARN = 0.9 -- seconds of warning before the push
local PUSH_TIME = 0.4

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local rng = Random.new()

local function pathUnder(root)
	rayParams.FilterDescendantsInstances = { player.Character }
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -8, 0), rayParams)
	if hit and hit.Instance:GetAttribute("Gusty") then
		return hit.Instance
	end
	return nil
end

-- White streaks blowing across, so you can see which way the gust goes.
local function streaks(center, dir)
	for _ = 1, 10 do
		local s = Instance.new("Part")
		s.Anchored = true
		s.CanCollide = false
		s.CanQuery = false
		s.CanTouch = false
		s.CastShadow = false
		s.Material = Enum.Material.Neon
		s.Color = Color3.new(1, 1, 1)
		s.Transparency = 0.35
		s.Size = Vector3.new(0.15, 0.15, rng:NextNumber(3, 6))
		local start = center - dir * 14 + Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(-1, 5), rng:NextNumber(-6, 6))
		s.CFrame = CFrame.lookAt(start, start + dir)
		s.Parent = workspace
		local t = TweenService:Create(s, TweenInfo.new(WARN + PUSH_TIME, Enum.EasingStyle.Linear), {
			CFrame = CFrame.lookAt(start + dir * 30, start + dir * 31),
			Transparency = 1,
		})
		t:Play()
		t.Completed:Once(function()
			s:Destroy()
		end)
	end
end

local nextGust = 0
local pushUntil, pushDir = 0, nil

RunService.Heartbeat:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local now = os.clock()
	if pushDir and now < pushUntil then
		-- Hold the sideways speed for a moment (the humanoid would cancel a
		-- single kick straight away).
		local left = (pushUntil - now) / PUSH_TIME
		local v = root.AssemblyLinearVelocity
		local side = pushDir * (E.GustPush * left)
		local along = v - pushDir * v:Dot(pushDir)
		root.AssemblyLinearVelocity = along + side
		return
	end
	pushDir = nil

	local path = pathUnder(root)
	if not path then
		nextGust = 0
		return
	end
	if nextGust == 0 then
		nextGust = now + rng:NextNumber(E.GustEvery[1], E.GustEvery[2])
		return
	end
	if now >= nextGust - WARN and not path:GetAttribute("Warned") then
		path:SetAttribute("Warned", true)
		local dir = path.CFrame.RightVector * (rng:NextNumber() < 0.5 and -1 or 1)
		streaks(root.Position, dir)
		Fx.float(root.Position + Vector3.new(0, 4, 0), "GUST!", Color3.fromRGB(200, 235, 255), true)
		task.delay(WARN, function()
			path:SetAttribute("Warned", nil)
			if pathUnder(root) then
				pushDir = dir
				pushUntil = os.clock() + PUSH_TIME
				Fx.shake(0.25, 0.3)
				if player.Character then
					player.Character:SetAttribute("Gust", os.clock()) -- SoundFx whooshes
				end
			end
		end)
		nextGust = now + WARN + rng:NextNumber(E.GustEvery[1], E.GustEvery[2])
	end
end)
