-- Field eggs: drop one onto the Storm Field and let players catch it
-- (E on PC, tap on phone). The server checks bag space.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Models = require(Shared.Models)
local PlayerData = require(script.Parent.PlayerData)

local Field = {}
local M = Config.Map
local F = Config.Field

Field.folder = Instance.new("Folder")
Field.folder.Name = "FieldEggs"
Field.folder.Parent = workspace:WaitForChild("Map")

Field.top = M.BaseY + M.FieldHeight / 2
Field.cloudY = M.BaseY + M.StormCloudHeight - 6

local function addCatchPrompt(egg, eggType)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Catch"
	prompt.ObjectText = eggType.name .. " egg (" .. eggType.value .. " coins)"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = F.CatchDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = egg

	prompt.Triggered:Connect(function(player)
		if not egg.Parent then
			return -- someone else caught it first
		end
		local d = PlayerData.get(player)
		if not d then
			return
		end
		if not Eggs.canCarry(d.bag, d.bagSize) then
			PlayerData.toast(player, "Bag full! Take your eggs home to your nest.")
			return
		end
		egg:Destroy()
		table.insert(d.bag, eggType.name)
		PlayerData.push(player)
	end)
end

-- Drop an egg that falls from startY to the field at (x, z), then lasts `life` seconds.
function Field.drop(eggType, x, z, startY, fallSeconds, life)
	local landY = Field.top + F.EggSize[2] / 2
	-- Patterns are welded to the body, so tweening the body moves the whole egg.
	local egg = Models.egg(eggType.name, CFrame.new(x, startY or Field.cloudY, z), 1, false)
	egg.Parent = Field.folder

	local fall = TweenService:Create(
		egg,
		TweenInfo.new(fallSeconds or F.FallSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ CFrame = CFrame.new(x, landY, z) }
	)
	fall:Play()
	fall.Completed:Connect(function()
		if egg.Parent then
			addCatchPrompt(egg, eggType)
		end
	end)
	Field.expire(egg, (fallSeconds or F.FallSeconds) + (life or F.DespawnSeconds))
	return egg
end

-- Remove an egg after `seconds` (sooner wins if called twice).
function Field.expire(egg, seconds)
	local at = os.clock() + seconds
	local current = egg:GetAttribute("ExpiresAt")
	if current and current <= at then
		return
	end
	egg:SetAttribute("ExpiresAt", at)
	task.delay(seconds, function()
		if egg.Parent and egg:GetAttribute("ExpiresAt") == at then
			egg:Destroy()
		end
	end)
end

function Field.count()
	return #Field.folder:GetChildren()
end

-- True if a world position is over the Storm Field.
function Field.isOver(pos)
	return pos.X * pos.X + pos.Z * pos.Z <= M.FieldRadius * M.FieldRadius
end

return Field
