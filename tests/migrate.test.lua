-- Save versions: old (v1) saves move to v2 without losing anything.
local SaveShape = require("SaveShape")

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end

local function deepEqual(a, b)
	if type(a) ~= type(b) then
		return false
	end
	if type(a) ~= "table" then
		return a == b
	end
	for k, v in pairs(a) do
		if not deepEqual(v, b[k]) then
			return false
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function copy(t)
	if type(t) ~= "table" then
		return t
	end
	local out = {}
	for k, v in pairs(t) do
		out[k] = copy(v)
	end
	return out
end

-- A late-game save from before the update (no version field).
local function v1Save()
	return {
		coins = 5478920,
		bagLevel = 10,
		speedLevel = 4,
		staminaLevel = 3,
		warmLevel = 2,
		islandTier = 2,
		luckLevel = 1,
		bought = { stormlord = true },
		nestLevel = 6,
		pets = { "Rain", "Shiny Thunder", "Eclipse", "Shiny Rainbow", "Aurora", "Rain" },
		equipped = { "Eclipse", "Shiny Rainbow" },
		passes = { vip = true },
		boosts = { coins2x = 1900000000 },
		receipts = { "abc-123", "def-456" },
		clouds = { "Rain", "Thunder" },
		nest = { { egg = "Hail", ends = 1800000100 }, { egg = "Sun", ends = 1800000200 } },
		lastSeen = 1765600000,
		streak = 35,
		lastGiftDay = 20435,
		spins = 2,
		nextSpin = 1765610000,
		index = { "Rain", "Shiny Thunder", "Eclipse", "Shiny Rainbow", "Aurora", "Thunder" },
		rebirths = 3,
	}
end

-- v1 -> v2
local old = v1Save()
local before = copy(old)
check("an old save is migrated", SaveShape.migrate(old) == "migrated")
check("it is now version " .. SaveShape.VERSION, old.version == SaveShape.VERSION)
for _, key in ipairs({ "coins", "pets", "equipped", "index", "nest", "receipts", "passes", "boosts", "bought", "clouds", "streak", "luckLevel", "islandTier", "rebirths", "spins" }) do
	check("old " .. key .. " are kept exactly", deepEqual(old[key], before[key]))
end
check("old players keep every egg area open", old.unlocked.isles == true and old.unlocked.edge == true)
check("old players skip the new-player guide", old.tutorial == SaveShape.TUTORIAL_DONE)
check("old players start with 0 tokens", old.tokens == 0)

-- Running it again changes nothing.
local once = copy(old)
check("a second run reports current", SaveShape.migrate(old) == "current")
check("a second run changes nothing", deepEqual(old, once))

-- The migrated save loads with the same pets, coins and multiplier inputs.
local d = SaveShape.toPlayer(old)
check("migrated coins load", d.coins == before.coins)
check("migrated pets load (all ids still valid)", #d.pets == #before.pets)
check("migrated index loads", #d.index == #before.index)
check("migrated equipped pets load", #d.equipped == 2)
check("migrated save is writable", d.readOnly == false)

-- Save -> load round trip keeps the new fields.
d.tokens = 42
d.tutorial = 3
d.unlocked = { isles = true, edge = false }
local target = {}
SaveShape.write(d, target)
check("write stamps the version", target.version == SaveShape.VERSION)
local back = SaveShape.toPlayer(target)
check("tokens round trip", back.tokens == 42)
check("tutorial step round trips", back.tutorial == 3)
check("area unlocks round trip", back.unlocked.isles == true and back.unlocked.edge == false)

-- A fresh profile (never played) is new, with areas locked.
local fresh = copy(SaveShape.TEMPLATE)
check("a fresh template is current", SaveShape.migrate(fresh) == "current")
local f = SaveShape.toPlayer(fresh)
check("new players start with areas locked", f.unlocked.isles == false and f.unlocked.edge == false)
check("new players start the guide", f.tutorial == 0)
local blank = { coins = 0, pets = {}, lastSeen = 0 }
check("an unversioned save that never played counts as new", SaveShape.migrate(blank) == "new" and blank.version == SaveShape.VERSION)
check("a missing save is new", SaveShape.migrate(nil) == "new")

-- An old save with no progress but a lastSeen still migrates (and gets the guide).
local idle = { coins = 0, pets = {}, lastSeen = 1765600000 }
SaveShape.migrate(idle)
check("an idle old save gets the guide", idle.tutorial == 0 and idle.unlocked.edge == true)

-- A save from a newer game version is left alone and never written.
local future = { version = SaveShape.VERSION + 1, coins = 99, pets = { "Rain" }, lastSeen = 1 }
local futureCopy = copy(future)
check("a newer save reports newer", SaveShape.migrate(future) == "newer")
check("a newer save is untouched", deepEqual(future, futureCopy))
local fd = SaveShape.toPlayer(future)
check("a newer save loads read-only", fd.readOnly == true)
local untouched = { coins = 99, version = SaveShape.VERSION + 1 }
fd.coins = 1
SaveShape.write(fd, untouched)
check("a read-only save is never written", untouched.coins == 99 and untouched.version == SaveShape.VERSION + 1)

-- Junk in the new fields is cleaned.
local junk = SaveShape.toPlayer({ version = 2, tokens = -5, tutorial = "x", unlocked = { isles = "yes" } })
check("negative tokens become 0", junk.tokens == 0)
check("a junk tutorial step becomes 0", junk.tutorial == 0)
check("only true unlocks count", junk.unlocked.isles == false)

if failures > 0 then
	error(failures .. " test(s) failed")
end
