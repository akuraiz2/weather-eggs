-- Field eggs: drop one onto the Storm Field and let players catch it
-- (E on PC, tap on phone). The server checks bag space.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Models = require(Shared.Models)
local Rarity = require(Shared.Rarity)
local Collection = require(Shared.Collection)
local PlayerData = require(script.Parent.PlayerData)
local Activity = require(script.Parent.Activity)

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
		local open, lock = Collection.zoneOpen(d, egg:GetAttribute("Zone"))
		if not open then
			PlayerData.toast(player, "Discover " .. lock.entries .. " pets in your Index to open the " .. lock.name .. "!")
			return
		end
		if not Eggs.canCarry(d.bag, d.bagSize) then
			PlayerData.toast(player, "Bag full! Take your eggs home to your nest.")
			return
		end
		PlayerData.fx(player, "catch", { pos = egg.Position, egg = eggType.name })
		if Rarity.atLeast(eggType.rarity, "Legendary") then
			-- Everyone hears about big catches; Mythical and "???" get a banner.
			for _, other in ipairs(game:GetService("Players"):GetPlayers()) do
				PlayerData.toast(other, player.DisplayName .. " caught a " .. eggType.rarity .. " " .. eggType.name .. " egg!")
			end
			if Rarity.atLeast(eggType.rarity, "Mythical") then
				PlayerData.fxAll("bigCatch", { who = player.DisplayName, egg = eggType.name, rarity = eggType.rarity })
			end
		end
		local zone = egg:GetAttribute("Zone") or "Field"
		egg:Destroy()
		table.insert(d.bag, eggType.name)
		PlayerData.push(player)
		Activity.fire(player, d, "catch", { egg = eggType.name, rarity = eggType.rarity, zone = zone })
	end)
end

-- Drop an egg that falls from startY to the field at (x, z), then lasts
-- `life` seconds. zone = which area it belongs to ("Field", "Isle2", ...).
function Field.drop(eggType, x, z, startY, fallSeconds, life, zone)
	local landY = Field.top + F.EggSize[2] / 2
	-- Patterns are welded to the body, so tweening the body moves the whole egg.
	local egg = Models.egg(eggType.name, CFrame.new(x, startY or Field.cloudY, z), 1, false)
	egg:SetAttribute("Zone", zone or "Field")
	egg.Parent = Field.folder
	-- Legendary and up shine a beam into the sky (wider for higher tiers) so
	-- everyone can race to them.
	if Rarity.atLeast(eggType.rarity, "Legendary") then
		local c = eggType.rarity == "???" and { 200, 230, 255 } or Rarity.color(eggType.rarity)
		local width = ({ Legendary = 1.4, Mythical = 2.2, ["???"] = 3.2 })[eggType.rarity] or 1.4
		local beam = Instance.new("Part")
		beam.Name = "SkyBeam"
		beam.Size = Vector3.new(width, 160, width)
		beam.CFrame = egg.CFrame * CFrame.new(0, 80, 0)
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

-- Eggs lying in one area (or everywhere when zone is nil).
function Field.count(zone)
	if not zone then
		return #Field.folder:GetChildren()
	end
	local n = 0
	for _, egg in ipairs(Field.folder:GetChildren()) do
		if egg:GetAttribute("Zone") == zone then
			n += 1
		end
	end
	return n
end

-- True if a world position is over the Storm Field.
function Field.isOver(pos)
	return pos.X * pos.X + pos.Z * pos.Z <= M.FieldRadius * M.FieldRadius
end

return Field
