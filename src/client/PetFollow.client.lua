-- Equipped pets follow their owner (client only, looks only). The server
-- sets each player's "Equipped" attribute ("Rain,Shiny Thunder"); every
-- client builds small copies of those pets and walks them along behind.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Models = require(Shared.Models)

local SCALE = 0.55
local FOOT = 1.8 * SCALE -- body centre to the bottom of the feet
local RANGE = 250 -- only animate followers this close to the camera

local folder = Instance.new("Folder")
folder.Name = "Followers"
folder.Parent = workspace

local camera = workspace.CurrentCamera
local followers = {} -- player -> { text, pets = { { model, pos, yaw, phase } } }

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function clear(entry)
	for _, f in ipairs(entry.pets) do
		f.model:Destroy()
	end
	entry.pets = {}
end

local function build(player)
	local entry = followers[player] or { text = "", pets = {} }
	followers[player] = entry
	local text = player:GetAttribute("Equipped") or ""
	if text == entry.text and #entry.pets > 0 then
		return
	end
	clear(entry)
	entry.text = text
	for id in string.gmatch(text, "[^,]+") do
		local ok, model = pcall(Models.pet, id, CFrame.new(0, -500, 0))
		if ok and model then
			local grow = model:GetScale() -- rarer pets are bigger
			model:ScaleTo(grow * SCALE)
			model:SetAttribute("Foot", FOOT * grow)
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CanCollide = false
					p.CanQuery = false
					p.CanTouch = false
				end
			end
			model.Parent = folder
			table.insert(entry.pets, { model = model, pos = nil, yaw = 0, phase = math.random() * 6 })
		end
	end
end

local function watch(player)
	build(player)
	player:GetAttributeChangedSignal("Equipped"):Connect(function()
		build(player)
	end)
end
for _, p in ipairs(Players:GetPlayers()) do
	watch(p)
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(player)
	local entry = followers[player]
	if entry then
		clear(entry)
		followers[player] = nil
	end
end)

-- Where follower k of n stands, behind the owner in a little fan.
local function slot(k, n)
	local spread = math.min(1.2, 0.5 * (n - 1))
	local a = n > 1 and (-spread / 2 + spread * (k - 1) / (n - 1)) or 0
	local dist = 5 + (k % 2) * 0.8
	return Vector3.new(math.sin(a) * dist, 0, math.cos(a) * dist)
end

RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	local camPos = camera.CFrame.Position
	for player, entry in pairs(followers) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and #entry.pets > 0 then
			local far = (root.Position - camPos).Magnitude > RANGE
			local moving = humanoid.MoveDirection.Magnitude > 0.1
			local flat = CFrame.new(root.Position) * CFrame.Angles(0, select(2, root.CFrame:ToOrientation()), 0)
			rayParams.FilterDescendantsInstances = { character, folder }
			for k, f in ipairs(entry.pets) do
				local want = flat:PointToWorldSpace(slot(k, #entry.pets))
				if not f.pos or far or (f.pos - want).Magnitude > 40 then
					f.pos = want -- first frame, far away, or fell behind: snap
				else
					f.pos = f.pos:Lerp(want, math.min(1, dt * 7))
				end
				if not far then
					-- Stand on whatever is below (island, bridge, field).
					local hit = workspace:Raycast(f.pos + Vector3.new(0, 4, 0), Vector3.new(0, -12, 0), rayParams)
					local floorY = hit and hit.Position.Y or (root.Position.Y - humanoid.HipHeight - root.Size.Y / 2)
					local hop = moving and math.abs(math.sin(t * 10 + f.phase)) * 0.7 or math.sin(t * 2 + f.phase) * 0.08
					local look = moving and humanoid.MoveDirection or (root.Position - f.pos)
					local wantYaw = math.atan2(-look.X, -look.Z)
					local diff = (wantYaw - f.yaw + math.pi) % (2 * math.pi) - math.pi
					f.yaw += diff * math.min(1, dt * 8)
					f.model:PivotTo(CFrame.new(f.pos.X, floorY + (f.model:GetAttribute("Foot") or FOOT) + hop, f.pos.Z) * CFrame.Angles(0, f.yaw, 0))
				else
					f.model:PivotTo(CFrame.new(f.pos.X, -500, f.pos.Z))
				end
			end
		end
	end
end)
