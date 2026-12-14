-- Pure stealing rules. Takes plain tables, so tests can run outside Studio.
local Config = require(script.Parent.Config)
local Hatch = require(script.Parent.Hatch)

local Steal = {}
local S = Config.Steal

-- Can `thief` steal from `victim` right now? Returns ok, reason.
function Steal.canSteal(thief, victim, now, sameUser)
	if sameUser then
		return false, "That's your own egg"
	end
	if thief.stolen then
		return false, "You're already carrying a stolen egg"
	end
	if now < (thief.stealCooldownUntil or 0) then
		return false, string.format("Wait %ds before stealing again", math.ceil(thief.stealCooldownUntil - now))
	end
	if now < (victim.shieldUntil or 0) then
		return false, string.format("Their nest is shielded for %ds", math.ceil(victim.shieldUntil - now))
	end
	return true
end

-- Take slot index i out of the victim's nest. Returns what the thief carries.
-- expectedEgg (optional): the egg the thief saw; if the slot changed, nothing is taken.
function Steal.take(victim, i, now, victimUserId, expectedEgg)
	if type(i) ~= "number" or i < 1 or i > #victim.nest then
		return nil -- egg already hatched or was taken a moment ago
	end
	if expectedEgg and victim.nest[i].egg ~= expectedEgg then
		return nil -- the nest changed under the thief's hand
	end
	local slot = table.remove(victim.nest, i)
	return {
		egg = slot.egg,
		remaining = math.max(0, slot.ends - now), -- hatch time left travels with the egg
		fromUserId = victimUserId,
	}
end

-- Walk speed while carrying a stolen egg of this type.
function Steal.carrySpeed(eggName)
	if eggName == "Rain" then
		return S.CarrySpeed - S.RainSlowExtra
	end
	return S.CarrySpeed
end

-- Put a carried egg into a nest if there's room. Returns true if it fit.
function Steal.place(owner, carried, now)
	if #owner.nest >= Hatch.nestCap(owner) then
		return false
	end
	table.insert(owner.nest, { egg = carried.egg, ends = now + carried.remaining })
	return true
end

function Steal.isTagged(distance)
	return distance <= S.TagDistance
end

return Steal
