-- Stealing and chasing. The thief holds E on an egg in someone else's nest,
-- then carries it home slowed and glowing (everyone can see them through
-- walls). If the owner touches the thief first, the egg goes back.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Eggs = require(Shared.Eggs)
local Steal = require(Shared.Steal)
local Models = require(Shared.Models)
local PlayerData = require(script.Parent.PlayerData)
local Pets = require(Shared.Pets)

local Stealing = {}
local S = Config.Steal

local redraw -- set by init: redraws a player's island
local now -- set by init: server time

function Stealing.init(deps)
	redraw = deps.redraw
	now = deps.now
end

local function humanoidOf(player)
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid"), character
end

-- Glow + slow while carrying; back to normal after.
local function setCarrying(player, eggName)
	local humanoid, character = humanoidOf(player)
	if not character then
		return
	end
	for _, name in ipairs({ "StolenGlow", "StolenEgg" }) do
		local old = character:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	-- The stolen egg rides above the thief's head so everyone can spot them.
	local head = character:FindFirstChild("Head")
	if eggName and head then
		local egg = Models.egg(eggName, head.CFrame * CFrame.new(0, 2.6, 0), 0.8, false)
		egg.Name = "StolenEgg"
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
		weld.Part0 = head
		weld.Part1 = egg
		weld.Parent = egg
		egg.Parent = character
	end
	if eggName then
		local egg = Eggs.byName(eggName)
		local glow = Instance.new("Highlight")
		glow.Name = "StolenGlow"
		glow.FillColor = egg and Color3.fromRGB(egg.color[1], egg.color[2], egg.color[3]) or Color3.new(1, 1, 1)
		glow.FillTransparency = 0.4
		glow.OutlineColor = Color3.new(1, 1, 1)
		glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- seen through walls
		glow.Parent = character
		if humanoid then
			-- Equipped pets with a carry bonus take away part of the slowdown.
			local d = PlayerData.get(player)
			local carry = d and Pets.bonus(d).carry or 0
			local slow = Steal.carrySpeed(eggName)
			humanoid.WalkSpeed = slow + (S.NormalSpeed - slow) * carry
		end
	elseif humanoid then
		humanoid.WalkSpeed = S.NormalSpeed
	end
end

-- Send a carried egg back to its owner (tagged, or the thief fell/left).
function Stealing.returnEgg(thief, reason)
	local d = PlayerData.get(thief)
	if not d or not d.stolen then
		return
	end
	local carried = d.stolen
	d.stolen = nil
	setCarrying(thief, nil)
	local owner = Players:GetPlayerByUserId(carried.fromUserId)
	local od = owner and PlayerData.get(owner)
	if od then
		if not Steal.place(od, carried, now()) then
			local egg = Eggs.byName(carried.egg)
			od.coins += egg and egg.value or 0 -- nest refilled meanwhile: pay its value instead
		end
		od.thiefName = nil
		redraw(od)
		PlayerData.toast(owner, reason == "tag" and "You tagged " .. thief.DisplayName .. ". Egg returned!" or "Your " .. carried.egg .. " egg came back!")
		PlayerData.push(owner)
	end
	local root = thief.Character and thief.Character:FindFirstChild("HumanoidRootPart")
	if root and (reason == "tag" or reason == "zapped") then
		PlayerData.fxAll("tag", { pos = root.Position, reason = reason })
	end
	if reason == "tag" then
		PlayerData.toast(thief, "Tagged! The egg went back home.")
	elseif reason == "zapped" then
		PlayerData.toast(thief, "Zapped! The stolen egg flew back home.")
	end
	PlayerData.push(thief)
end

-- Thief reached their own nest. Returns a short message part, or nil.
function Stealing.deposit(player, d)
	if not d.stolen then
		return nil
	end
	local carried = d.stolen
	d.stolen = nil
	setCarrying(player, nil)
	local message
	if Steal.place(d, carried, now()) then
		message = "stolen " .. carried.egg .. " egg is hatching"
	else
		local egg = Eggs.byName(carried.egg)
		local coins = egg and egg.value or 0
		d.coins += coins
		message = "+" .. coins .. " for the stolen egg"
	end
	local owner = Players:GetPlayerByUserId(carried.fromUserId)
	local od = owner and PlayerData.get(owner)
	if od then
		od.thiefName = nil
		PlayerData.toast(owner, player.DisplayName .. " got away with your " .. carried.egg .. " egg")
		PlayerData.push(owner)
	end
	return message
end

-- Someone held E on an egg in a nest.
function Stealing.tryTake(player, island, index, eggName)
	local d = PlayerData.get(player)
	local ownerId = island:GetAttribute("OwnerId")
	local owner = Players:GetPlayerByUserId(ownerId)
	local od = owner and PlayerData.get(owner)
	if not d or not od then
		return
	end
	local t = now()
	local ok, reason = Steal.canSteal(d, od, t, ownerId == player.UserId)
	if not ok then
		PlayerData.toast(player, reason)
		return
	end
	local carried = Steal.take(od, index, t, ownerId, eggName)
	if not carried then
		return
	end
	d.stolen = carried
	d.stealCooldownUntil = t + S.ThiefCooldown
	od.shieldUntil = t + S.ShieldSeconds
	-- A see-through bubble over the victim's nest while the shield lasts.
	local nest = od.island and od.island:FindFirstChild("Nest")
	if nest then
		local old = od.island:FindFirstChild("ShieldDome")
		if old then
			old:Destroy()
		end
		local dome = Instance.new("Part")
		dome.Name = "ShieldDome"
		dome.Size = Vector3.new(15, 10, 15)
		dome.CFrame = nest.CFrame * CFrame.new(0, 4, 0)
		dome.Material = Enum.Material.ForceField
		dome.Color = Color3.fromRGB(91, 227, 176)
		dome.Anchored = true
		dome.CanCollide = false
		dome.CanQuery = false
		dome.CanTouch = false
		dome.CastShadow = false
		dome.Parent = od.island
		game:GetService("Debris"):AddItem(dome, S.ShieldSeconds)
	end
	od.thiefName = player.DisplayName
	setCarrying(player, carried.egg)
	redraw(od)
	PlayerData.toast(player, "Got a " .. carried.egg .. " egg! Run home before " .. owner.DisplayName .. " tags you")
	PlayerData.toast(owner, player.DisplayName .. " grabbed your " .. carried.egg .. " egg! Touch them to get it back")
	PlayerData.push(player)
	PlayerData.push(owner)
end

-- Check tags a few times a second: owner close to their thief = tagged.
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.2 then
		return
	end
	acc = 0
	for thief, d in pairs(PlayerData.all()) do
		if d.stolen then
			local owner = Players:GetPlayerByUserId(d.stolen.fromUserId)
			if owner then -- owner left the game: nobody can tag, the thief keeps it
				local a = thief.Character and thief.Character:FindFirstChild("HumanoidRootPart")
				local b = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
				if a and b and Steal.isTagged((a.Position - b.Position).Magnitude) then
					Stealing.returnEgg(thief, "tag")
				end
			end
		end
	end
end)

return Stealing
