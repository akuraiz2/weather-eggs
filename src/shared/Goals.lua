-- Pure rules for daily and weekly goals. No Roblox services (tests run
-- outside Studio). d.goals is saved:
--   { day, have = { id = n }, claimed = { id = true }, allPaid,
--     week, weekHave = { id = n }, weekClaimed = { id = true } }
-- Days are UTC; weeks start on Monday.
local Config = require(script.Parent.Config)
local Rarity = require(script.Parent.Rarity)

local Goals = {}
local G = Config.Goals
local DAY = 86400

function Goals.dayOf(t)
	return math.floor(t / DAY)
end
function Goals.weekOf(t)
	return math.floor((Goals.dayOf(t) + 3) / 7) -- 1 Jan 1970 was a Thursday
end

-- Today's daily goals: DailyCount goals from the pool, the same for everyone.
function Goals.dailyFor(day)
	local pool = {}
	for i, g in ipairs(G.Daily) do
		pool[i] = g
	end
	local out = {}
	local seed = day
	for _ = 1, math.min(G.DailyCount, #pool) do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local k = seed % #pool + 1
		table.insert(out, table.remove(pool, k))
	end
	return out
end

local function find(list, id)
	for _, g in ipairs(list) do
		if g.id == id then
			return g
		end
	end
	return nil
end

-- Does this action count for goal g? info: egg, rarity, zone, event (bool).
local function counts(g, action, info)
	if g.action ~= action then
		return false
	end
	if g.minRarity and not Rarity.atLeast(info.rarity or "Common", g.minRarity) then
		return false
	end
	if g.duringEvent and not info.event then
		return false
	end
	if g.zone and string.sub(info.zone or "", 1, #g.zone) ~= g.zone then
		return false
	end
	return true
end

-- Rewards from a list of goals: tokens and income minutes.
local function pay(out, g)
	out.tokens += (g.tokens or 0)
	out.incomeMinutes += (g.incomeMinutes or 0)
	table.insert(out.goals, g.text)
end

-- Bring d.goals up to date for time t. Finished goals that weren't claimed
-- before a reset are paid now. Returns { tokens, incomeMinutes, goals }.
function Goals.refresh(d, t)
	local out = { tokens = 0, incomeMinutes = 0, goals = {} }
	local s = type(d.goals) == "table" and d.goals or {}
	d.goals = s
	s.have = type(s.have) == "table" and s.have or {}
	s.claimed = type(s.claimed) == "table" and s.claimed or {}
	s.weekHave = type(s.weekHave) == "table" and s.weekHave or {}
	s.weekClaimed = type(s.weekClaimed) == "table" and s.weekClaimed or {}
	local day, week = Goals.dayOf(t), Goals.weekOf(t)
	if s.day ~= day then
		if s.day then
			for _, g in ipairs(Goals.dailyFor(s.day)) do
				if (s.have[g.id] or 0) >= g.count and not s.claimed[g.id] then
					pay(out, g)
				end
			end
			if Goals.allDone(s, s.day) and not s.allPaid then
				out.tokens += G.AllDailyBonus
			end
		end
		s.day, s.have, s.claimed, s.allPaid = day, {}, {}, false
	end
	if s.week ~= week then
		if s.week then
			for _, g in ipairs(G.Weekly) do
				if (s.weekHave[g.id] or 0) >= g.count and not s.weekClaimed[g.id] then
					pay(out, g)
				end
			end
		end
		s.week, s.weekHave, s.weekClaimed = week, {}, {}
	end
	d.tokens = (d.tokens or 0) + out.tokens
	return out
end

function Goals.allDone(s, day)
	for _, g in ipairs(Goals.dailyFor(day or s.day)) do
		if (s.have[g.id] or 0) < g.count then
			return false
		end
	end
	return true
end

-- Count an action. Returns true if any goal moved.
function Goals.track(d, t, action, info)
	Goals.refresh(d, t)
	local s = d.goals
	local moved = false
	local wasAll = Goals.allDone(s)
	for _, g in ipairs(Goals.dailyFor(s.day)) do
		if counts(g, action, info or {}) and (s.have[g.id] or 0) < g.count then
			s.have[g.id] = (s.have[g.id] or 0) + 1
			moved = true
		end
	end
	for _, g in ipairs(G.Weekly) do
		if counts(g, action, info or {}) and (s.weekHave[g.id] or 0) < g.count then
			s.weekHave[g.id] = (s.weekHave[g.id] or 0) + 1
			moved = true
		end
	end
	if moved and not wasAll and Goals.allDone(s) then
		Goals.track(d, t, "dailyAll", {}) -- counts once per day for the weekly goal
	end
	return moved
end

-- Claim a finished goal ("daily" or "weekly", id, or "all" for the bonus).
-- Returns { tokens, incomeMinutes } or nil, reason.
function Goals.claim(d, t, kind, id)
	Goals.refresh(d, t)
	local s = d.goals
	if kind == "all" then
		if s.allPaid or not Goals.allDone(s) then
			return nil, "Not yet"
		end
		s.allPaid = true
		d.tokens += G.AllDailyBonus
		return { tokens = G.AllDailyBonus, incomeMinutes = 0 }
	end
	local list = kind == "weekly" and G.Weekly or Goals.dailyFor(s.day)
	local have = kind == "weekly" and s.weekHave or s.have
	local claimed = kind == "weekly" and s.weekClaimed or s.claimed
	local g = find(list, id)
	if not g then
		return nil, "Unknown goal"
	end
	if claimed[id] then
		return nil, "Already claimed"
	end
	if (have[id] or 0) < g.count then
		return nil, "Not finished yet"
	end
	claimed[id] = true
	d.tokens += g.tokens
	return { tokens = g.tokens, incomeMinutes = g.incomeMinutes or 0 }
end

-- What the DAILY panel shows.
function Goals.view(d, t)
	Goals.refresh(d, t)
	local s = d.goals
	local function rows(list, have, claimed)
		local out = {}
		for _, g in ipairs(list) do
			table.insert(out, {
				id = g.id, text = g.text, have = math.min(have[g.id] or 0, g.count), need = g.count,
				tokens = g.tokens, incomeMinutes = g.incomeMinutes, claimed = claimed[g.id] == true,
			})
		end
		return out
	end
	return {
		daily = rows(Goals.dailyFor(s.day), s.have, s.claimed),
		weekly = rows(G.Weekly, s.weekHave, s.weekClaimed),
		allDone = Goals.allDone(s),
		allPaid = s.allPaid == true,
		allBonus = G.AllDailyBonus,
		resetIn = (s.day + 1) * DAY - t,
		weekResetIn = ((s.week + 1) * 7 - 3) * DAY - t,
	}
end

-- A clean copy for saving (only numbers and true, known ids).
function Goals.clean(saved)
	if type(saved) ~= "table" then
		return {}
	end
	local function counts(tbl)
		local out = {}
		if type(tbl) == "table" then
			for k, v in pairs(tbl) do
				if type(k) == "string" and #k <= 20 and type(v) == "number" and v >= 0 and v < 1e6 then
					out[k] = math.floor(v)
				end
			end
		end
		return out
	end
	local function flags(tbl)
		local out = {}
		if type(tbl) == "table" then
			for k, v in pairs(tbl) do
				if type(k) == "string" and #k <= 20 and v == true then
					out[k] = true
				end
			end
		end
		return out
	end
	return {
		day = type(saved.day) == "number" and math.floor(saved.day) or nil,
		week = type(saved.week) == "number" and math.floor(saved.week) or nil,
		have = counts(saved.have), claimed = flags(saved.claimed), allPaid = saved.allPaid == true,
		weekHave = counts(saved.weekHave), weekClaimed = flags(saved.weekClaimed),
	}
end

return Goals
