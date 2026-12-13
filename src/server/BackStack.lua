-- Shows the eggs in a player's bag as a small stack on their back, so
-- everyone can see what they carry (rare eggs = showing off).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Models = require(ReplicatedStorage:WaitForChild("Shared").Models)
local PlayerData = require(script.Parent.PlayerData)

local BackStack = {}
local shown = {} -- [player] = signature of what is drawn

local SCALE = 0.42 -- mini eggs
local PER_ROW = 3

local function update(player, d)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local sig = table.concat(d.bag, ",") .. "|" .. tostring(character)
	if shown[player] == sig then
		return
	end
	shown[player] = sig
	local old = character and character:FindFirstChild("BackEggs")
	if old then
		old:Destroy()
	end
	if not root or #d.bag == 0 then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "BackEggs"
	for i, name in ipairs(d.bag) do
		local row = math.floor((i - 1) / PER_ROW)
		local col = (i - 1) % PER_ROW - (PER_ROW - 1) / 2
		local offset = CFrame.new(col * 0.95, -0.6 + row * 1.15, 0.9)
		local egg = Models.egg(name, root.CFrame * offset, SCALE, false)
		egg.Anchored = false
		egg.Massless = true
		egg.CanCollide = false
		egg.CanQuery = false
		egg.CanTouch = false
		for _, part in ipairs(egg:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = egg
		weld.Parent = egg
		egg.Parent = folder
	end
	folder.Parent = character
end

PlayerData.onPush = update

function BackStack.forget(player)
	shown[player] = nil
end

return BackStack
