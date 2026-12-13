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
		PlayerData.fx(player, "catch", { pos = egg.Position, egg = eggType.name })
		if eggType.rarity == "Event" then
			for _, other in ipairs(game:GetService("Players"):GetPlayers()) do
				PlayerData.toast(other, player.DisplayName .. " caught a " .. eggType.name .. " egg!")
			end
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
	-- Event eggs (Rainbow) shine a beam into the sky so everyone can race to them.
	if eggType.rarity == "Event" then
		local c = eggType.color
		local beam = Instance.new("Part")
		beam.Name = "SkyBeam"
		beam.Shape = Enum.PartType.Cylinder
		beam.Size = Vector3.new(120, 1.6, 1.6)
		beam.CFrame = egg.CFrame * CFrame.new(0, 60, 0) * CFrame.Angles(0, 0, math.rad(90))
		beam.Material = Enum.Material.Neon
		beam.Color = Color3.fromRGB(c[1], c[2], c[3])
		beam.Transparency = 0.45
		beam.Anchored = false
		beam.Massless = true
		beam.CanCollide = false
		beam.CanQuery = false
		beam.CanTouch = false
		beam.CastShadow = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = egg
		weld.Part1 = beam
		weld.Parent = beam
		beam.Parent = egg
	end

	local fall = TweenService:Create(
		egg,
		TweenInfo.new(fallSeconds or F.FallSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ CFrame = CFrame.new(x, landY, z) }
	)
	fall:Play()
	fall.Completed:Connect(function()
		if egg.Parent then
			addCatchPrompt(egg, eggType)
			PlayerData.fxAll("land", { pos = egg.Position, egg = eggType.name })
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
