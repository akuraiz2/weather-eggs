-- DAILY: tabs for the 7-day calendar (one gift a day you play; missing a day
-- never resets it), daily goals and weekly goals (paid in Weather Tokens).
-- SPIN: a free lucky wheel (one free spin every 8 hours, plus calendar
-- spins). The server picks the prize; the wheel just lands on it.
-- Both open from side buttons, which show a red dot when something is ready.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rewards = require(Shared.Rewards)
local Icons = require(Shared.Icons)
local Ui = require(script.Parent:WaitForChild("Ui"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State")
local claimFn = remotes:WaitForChild("ClaimDaily")
local spinFn = remotes:WaitForChild("Spin")

local state = { daily = { day = 1, ready = false, streak = 0 }, spin = { freeIn = 0, extra = 0 } }
local stateAt = os.clock()

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function timeText(s)
	s = math.max(0, math.floor(s))
	local h, m, sec = s // 3600, (s % 3600) // 60, s % 60
	if h > 0 then
		return string.format("%dh %02dm", h, m)
	end
	return string.format("%d:%02d", m, sec)
end

local function prizeIcon(p)
	if p.egg then
		return "egg_" .. string.lower(p.egg)
	elseif p.spins then
		return "sparkle"
	elseif p.boost == "hatch2x" then
		return "icon_eggs"
	end
	return "coin"
end

-- A red "!" dot on a side button.
local function badge(button)
	local dot = Ui.label(button, "!", 18, Color3.new(1, 1, 1))
	dot.Size = UDim2.fromOffset(28, 28)
	dot.Position = UDim2.new(1, -18, 0, -10)
	dot.BackgroundTransparency = 0
	dot.BackgroundColor3 = Ui.CORAL
	dot.ZIndex = button.ZIndex + 5
	dot.Visible = false
	Ui.round(dot, nil, 2.5)
	return dot
end

-- DAILY ---------------------------------------------------------------------
local DAYS = Config.Comeback.Daily
local daily = Ui.panel("Daily", 700, 440, "DAILY", Ui.MINT)
local SUBS = {
	Calendar = "A gift every day you play. Missing a day never resets it: you just get the next one.",
	Daily = "New goals every day (same for everyone). Forgot to claim? They're paid for you at the reset.",
	Weekly = "Bigger goals for the whole week. Weather Tokens buy Lucky Charm and event eggs in SHOP.",
}

-- Tabs: Calendar | Daily goals | Weekly goals.
local tabRow = Instance.new("Frame")
tabRow.BackgroundTransparency = 1
tabRow.Size = UDim2.new(1, 0, 0, 36)
tabRow.ZIndex = 32
tabRow.Parent = daily.body
local tabList = Instance.new("UIListLayout")
tabList.FillDirection = Enum.FillDirection.Horizontal
tabList.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabList.Padding = UDim.new(0, 8)
tabList.Parent = tabRow
local pages, tabButtons, tabDots = {}, {}, {}
local currentTab = "Calendar"
local drawGoals
local function showTab(key)
	currentTab = key
	for k, page in pairs(pages) do
		page.Visible = k == key
		tabButtons[k].BackgroundColor3 = k == key and Ui.MINT or Ui.CREAM
	end
	daily.sub.Text = SUBS[key]
	if key ~= "Calendar" and drawGoals then
		drawGoals()
	end
end
for i, t in ipairs({ { "Calendar", "CALENDAR" }, { "Daily", "DAILY GOALS" }, { "Weekly", "WEEKLY GOALS" } }) do
	local b = Ui.button(tabRow, t[2], Ui.CREAM, UDim2.fromOffset(170, 34))
	b.TextSize = 16
	b.LayoutOrder = i
	b.ZIndex = 33
	tabButtons[t[1]] = b
	local dot = Ui.label(b, "!", 14, Color3.new(1, 1, 1))
	dot.Size = UDim2.fromOffset(20, 20)
	dot.Position = UDim2.new(1, -12, 0, -8)
	dot.BackgroundTransparency = 0
	dot.BackgroundColor3 = Ui.CORAL
	dot.ZIndex = 36
	dot.Visible = false
	Ui.round(dot, nil, 2)
	tabDots[t[1]] = dot
	local page = Instance.new("Frame")
	page.BackgroundTransparency = 1
	page.Position = UDim2.fromOffset(0, 46)
	page.Size = UDim2.new(1, 0, 1, -46)
	page.ZIndex = 32
	page.Visible = false
	page.Parent = daily.body
	pages[t[1]] = page
	b.Activated:Connect(function()
		showTab(t[1])
	end)
end

local row = Instance.new("Frame")
row.BackgroundTransparency = 1
row.Size = UDim2.new(1, 0, 0, 150)
row.ZIndex = 32
row.Parent = pages.Calendar
local rowLayout = Instance.new("UIListLayout")
rowLayout.FillDirection = Enum.FillDirection.Horizontal
rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
rowLayout.Padding = UDim.new(0, 8)
rowLayout.Parent = row

local tiles = {}
for i, gift in ipairs(DAYS) do
	local big = i == #DAYS
	local tile = Instance.new("Frame")
	tile.Size = UDim2.fromOffset(big and 104 or 82, 140)
	tile.LayoutOrder = i
	tile.ZIndex = 33
	Ui.round(tile, UDim.new(0, 16), 3)
	tile.Parent = row
	local dayLabel = Ui.label(tile, "DAY " .. i, 15)
	dayLabel.Position = UDim2.fromOffset(0, 6)
	dayLabel.ZIndex = 34
	local icon = Icons.make(prizeIcon(gift), UDim2.fromOffset(big and 60 or 50, big and 60 or 50), UDim2.new(0.5, big and -30 or -25, 0, 30))
	if icon then
		icon.ZIndex = 34
		icon.Parent = tile
	end
	local name = Ui.label(tile, gift.label, 12, Ui.SUB, Enum.Font.GothamBold)
	name.Position = UDim2.new(0, 4, 1, -40)
	name.Size = UDim2.new(1, -8, 0, 32)
	name.TextWrapped = true
	name.ZIndex = 34
	local check = Ui.label(tile, "✓", 40, Color3.fromRGB(40, 170, 100))
	check.Size = UDim2.fromScale(1, 1)
	check.ZIndex = 36
	tiles[i] = { frame = tile, check = check, big = big }
end

local claimButton = Ui.button(pages.Calendar, "CLAIM", Ui.YOLK, UDim2.fromOffset(220, 54))
claimButton.AnchorPoint = Vector2.new(0.5, 0)
claimButton.Position = UDim2.new(0.5, 0, 0, 162)
claimButton.TextSize = 24
claimButton.ZIndex = 33
local dailyNote = Ui.label(pages.Calendar, "", 15, Ui.SUB, Enum.Font.GothamBold)
dailyNote.Position = UDim2.fromOffset(0, 222)
dailyNote.ZIndex = 33

local function drawDaily()
	local cal = state.daily
	for i, t in ipairs(tiles) do
		local done = i < cal.day or (i == cal.day and not cal.ready)
		local today = i == cal.day and cal.ready
		t.frame.BackgroundColor3 = today and Ui.YOLK or (t.big and Color3.fromRGB(220, 200, 255) or Color3.new(1, 1, 1))
		t.frame.BackgroundTransparency = done and 0.45 or 0
		t.check.Visible = done
	end
	if cal.ready then
		claimButton.Text = "CLAIM DAY " .. cal.day
		claimButton.BackgroundColor3 = Ui.YOLK
		claimButton.AutoButtonColor = true
	else
		local left = Rewards.dayOf(workspace:GetServerTimeNow()) * 86400 + 86400 - workspace:GetServerTimeNow()
		claimButton.Text = "NEXT IN " .. timeText(left)
		claimButton.BackgroundColor3 = Ui.CREAM
	end
end

claimButton.Activated:Connect(function()
	if not state.daily.ready then
		return
	end
	claimButton.Text = "..."
	local ok, result = pcall(function()
		return claimFn:InvokeServer()
	end)
	if ok and result and result.ok then
		Sfx.play(result.day == #DAYS and "legendary" or "rare")
		dailyNote.Text = result.text
		dailyNote.TextColor3 = Color3.fromRGB(40, 150, 90)
		state.daily.ready = false
		drawDaily()
	elseif ok and result and result.text then
		dailyNote.Text = result.text
	end
end)
-- Goals pages: one card per goal with a progress bar and a CLAIM button.
local claimGoalFn = remotes:WaitForChild("ClaimGoal")
local goalLists = {}
for _, key in ipairs({ "Daily", "Weekly" }) do
	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Size = UDim2.fromScale(1, 1)
	list.ScrollBarThickness = 5
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ZIndex = 32
	list.Parent = pages[key]
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 8)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = list
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.Parent = list
	goalLists[key] = list
end

local function claimGoal(kind, id, button)
	button.Text = "..."
	local ok, result = pcall(function()
		return claimGoalFn:InvokeServer(kind, id)
	end)
	if not (ok and result and result.ok) then
		button.Text = "CLAIM"
	end
end

local function goalCard(parent, order, text, have, need, reward, claimed, onClaim)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -16, 0, 64)
	card.LayoutOrder = order
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.ZIndex = 33
	Ui.round(card, UDim.new(0, 14), 2.5)
	card.Parent = parent
	local title = Ui.label(card, text, 17)
	title.Position = UDim2.fromOffset(14, 6)
	title.Size = UDim2.new(1, -190, 0, 22)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 34
	local barBg = Instance.new("Frame")
	barBg.Position = UDim2.fromOffset(14, 34)
	barBg.Size = UDim2.new(1, -300, 0, 16)
	barBg.BackgroundColor3 = Color3.fromRGB(230, 224, 240)
	barBg.ZIndex = 34
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(0.5, 0)
	barBg.Parent = card
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(math.clamp(have / need, 0, 1), 1)
	fill.BackgroundColor3 = have >= need and Ui.MINT or Ui.YOLK
	fill.ZIndex = 35
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0.5, 0)
	fill.Parent = barBg
	local count = Ui.label(card, have .. "/" .. need, 14, Ui.SUB, Enum.Font.GothamBold)
	count.Position = UDim2.new(1, -280, 0, 32)
	count.Size = UDim2.fromOffset(70, 20)
	count.ZIndex = 34
	local rew = Ui.label(card, reward, 14, Ui.SUB, Enum.Font.GothamBold)
	rew.Position = UDim2.new(1, -210, 0, 8)
	rew.Size = UDim2.fromOffset(90, 48)
	rew.TextWrapped = true
	rew.ZIndex = 34
	local done = have >= need
	local b = Ui.button(card, claimed and "CLAIMED" or (done and "CLAIM" or "GO"), claimed and Ui.CREAM or (done and Ui.YOLK or Ui.CREAM), UDim2.fromOffset(104, 44))
	b.Position = UDim2.new(1, -114, 0.5, -22)
	b.TextSize = 17
	b.ZIndex = 34
	if done and not claimed then
		b.Activated:Connect(function()
			onClaim(b)
		end)
	elseif not done then
		b.Activated:Connect(function()
			daily.toggle(false) -- GO: back to the game
		end)
	end
	return card
end

local function rewardText(g)
	return "+" .. g.tokens .. " tokens" .. (g.incomeMinutes and ("\n+" .. g.incomeMinutes .. " min coins") or "")
end

drawGoals = function()
	local g = state.goals
	for _, key in ipairs({ "Daily", "Weekly" }) do
		for _, c in ipairs(goalLists[key]:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
	end
	if not g then
		return
	end
	for i, row in ipairs(g.daily) do
		goalCard(goalLists.Daily, i, row.text, row.have, row.need, rewardText(row), row.claimed, function(b)
			claimGoal("daily", row.id, b)
		end)
	end
	local doneCount = 0
	for _, row in ipairs(g.daily) do
		doneCount += row.have >= row.need and 1 or 0
	end
	goalCard(goalLists.Daily, 10, "Finish all 3 goals", doneCount, #g.daily, "+" .. g.allBonus .. " tokens", g.allPaid, function(b)
		claimGoal("all", nil, b)
	end)
	local reset = Ui.label(goalLists.Daily, "New goals in " .. timeText(g.resetIn - (os.clock() - stateAt)), 14, Ui.SUB, Enum.Font.GothamBold)
	reset.Size = UDim2.new(1, -16, 0, 22)
	reset.LayoutOrder = 20
	reset.ZIndex = 33
	for i, row in ipairs(g.weekly) do
		goalCard(goalLists.Weekly, i, row.text, row.have, row.need, rewardText(row), row.claimed, function(b)
			claimGoal("weekly", row.id, b)
		end)
	end
	local wreset = Ui.label(goalLists.Weekly, "New week in " .. timeText(g.weekResetIn - (os.clock() - stateAt)), 14, Ui.SUB, Enum.Font.GothamBold)
	wreset.Size = UDim2.new(1, -16, 0, 22)
	wreset.LayoutOrder = 20
	wreset.ZIndex = 33
end

-- Something ready to claim in a goals list?
local function goalsReady(kind)
	local g = state.goals
	if not g then
		return false
	end
	for _, row in ipairs(g[kind] or {}) do
		if row.have >= row.need and not row.claimed then
			return true
		end
	end
	return kind == "daily" and g.allDone and not g.allPaid
end

daily.onOpen = function()
	dailyNote.Text = "Days claimed: " .. (state.daily.streak or 0)
	drawDaily()
	showTab(currentTab)
end

-- SPIN ----------------------------------------------------------------------
local PRIZES = Config.Spin.Prizes
local N = #PRIZES
local spin = Ui.panel("Spin", 660, 440, "LUCKY SPIN", Ui.LILAC)
spin.sub.Text = "Free spin every 8 hours. Spins can't be bought: earn them from the 7-day rewards."

local R = 140 -- wheel radius
local holder = Instance.new("Frame")
holder.BackgroundTransparency = 1
holder.Size = UDim2.fromOffset(R * 2 + 20, R * 2 + 20)
holder.Position = UDim2.fromOffset(0, 0)
holder.ZIndex = 32
holder.Parent = spin.body

local wheel = Instance.new("Frame")
wheel.AnchorPoint = Vector2.new(0.5, 0.5)
wheel.Position = UDim2.fromScale(0.5, 0.5)
wheel.Size = UDim2.fromOffset(R * 2, R * 2)
wheel.BackgroundColor3 = Color3.fromRGB(255, 236, 200)
wheel.ZIndex = 33
Ui.round(wheel, UDim.new(0.5, 0), 4)
wheel.Parent = holder

-- Prize i sits at angle (i-1) * step, clockwise from the top.
local step = 360 / N
for i, p in ipairs(PRIZES) do
	local a = math.rad((i - 1) * step)
	local dir = Vector2.new(math.sin(a), -math.cos(a))
	-- A divider line between this prize and the next.
	local half = math.rad((i - 0.5) * step)
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Size = UDim2.fromOffset(4, R * 0.98)
	line.Position = UDim2.new(0.5, math.sin(half) * R * 0.49, 0.5, -math.cos(half) * R * 0.49)
	line.Rotation = (i - 0.5) * step
	line.BackgroundColor3 = Ui.INK
	line.BorderSizePixel = 0
	line.ZIndex = 34
	line.Parent = wheel
	-- The prize tile near the rim, icon only (the odds list names it).
	local spoke = Instance.new("Frame")
	spoke.AnchorPoint = Vector2.new(0.5, 0.5)
	spoke.Size = UDim2.fromOffset(R * 0.4, R * 0.4)
	spoke.Position = UDim2.new(0.5, dir.X * R * 0.68, 0.5, dir.Y * R * 0.68)
	spoke.Rotation = (i - 1) * step
	spoke.BackgroundColor3 = rgb(p.color)
	spoke.ZIndex = 35
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = spoke
	local st = Instance.new("UIStroke")
	st.Thickness = 2.5
	st.Color = Ui.INK
	st.Parent = spoke
	spoke.Parent = wheel
	local icon = Icons.make(prizeIcon(p), UDim2.fromScale(0.8, 0.8), UDim2.fromScale(0.1, 0.1))
	if icon then
		icon.ZIndex = 36
		icon.Parent = spoke
	end
end
local hub = Instance.new("Frame")
hub.AnchorPoint = Vector2.new(0.5, 0.5)
hub.Position = UDim2.fromScale(0.5, 0.5)
hub.Size = UDim2.fromOffset(46, 46)
hub.BackgroundColor3 = Ui.YOLK
hub.ZIndex = 37
Ui.round(hub, UDim.new(0, 12), 3.5)
hub.Parent = wheel
-- The pointer at the top (does not spin).
local pointer = Instance.new("Frame")
pointer.AnchorPoint = Vector2.new(0.5, 0.5)
pointer.Position = UDim2.new(0.5, 0, 0, 10)
pointer.Size = UDim2.fromOffset(24, 24)
pointer.Rotation = 45
pointer.BackgroundColor3 = Ui.CORAL
pointer.ZIndex = 40
Ui.round(pointer, UDim.new(0, 4), 3)
pointer.Parent = holder

-- Right side: spin button, status and the odds list.
local side = Instance.new("Frame")
side.BackgroundTransparency = 1
side.Position = UDim2.fromOffset(R * 2 + 36, 0)
side.Size = UDim2.new(1, -(R * 2 + 36), 1, 0)
side.ZIndex = 32
side.Parent = spin.body
local spinButton = Ui.button(side, "SPIN!", Ui.YOLK, UDim2.new(1, 0, 0, 56))
spinButton.TextSize = 26
spinButton.ZIndex = 33
local spinNote = Ui.label(side, "", 15, Ui.SUB, Enum.Font.GothamBold)
spinNote.Position = UDim2.fromOffset(0, 62)
spinNote.Size = UDim2.new(1, 0, 0, 40)
spinNote.TextWrapped = true
spinNote.ZIndex = 33
local oddsTitle = Ui.label(side, "ODDS", 16)
oddsTitle.Position = UDim2.fromOffset(0, 106)
oddsTitle.TextXAlignment = Enum.TextXAlignment.Left
oddsTitle.ZIndex = 33
local odds = Rewards.odds(PRIZES)
for i, p in ipairs(PRIZES) do
	local line = Ui.label(side, string.format("%s  ·  %s%%", p.label, (string.format("%.1f", odds[i] * 100):gsub("%.0$", ""))), 13, Ui.SUB, Enum.Font.GothamMedium)
	line.Position = UDim2.fromOffset(18, 128 + (i - 1) * 20)
	line.Size = UDim2.new(1, -18, 0, 18)
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.ZIndex = 33
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(12, 12)
	dot.Position = UDim2.fromOffset(0, 131 + (i - 1) * 20)
	dot.BackgroundColor3 = rgb(p.color)
	dot.ZIndex = 33
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(0, 3)
	dc.Parent = dot
	dot.Parent = side
end

local spinning = false
local function spinsText()
	local free = math.max(0, state.spin.freeIn - (os.clock() - stateAt))
	local extra = state.spin.extra or 0
	if free <= 0 then
		return true, "Free spin ready!" .. (extra > 0 and ("  (+" .. extra .. " extra)") or "")
	elseif extra > 0 then
		return true, extra .. " spin" .. (extra > 1 and "s" or "") .. " left. Free spin in " .. timeText(free)
	end
	return false, "Next free spin in " .. timeText(free)
end
local function drawSpin()
	if spinning then
		return
	end
	local ready, text = spinsText()
	spinButton.Text = ready and "SPIN!" or "WAIT"
	spinButton.BackgroundColor3 = ready and Ui.YOLK or Ui.CREAM
	spinNote.Text = text
	spinNote.TextColor3 = Ui.SUB
end

spinButton.Activated:Connect(function()
	if spinning or not spinsText() then
		return
	end
	spinning = true
	spinButton.Text = "..."
	local ok, result = pcall(function()
		return spinFn:InvokeServer()
	end)
	if not (ok and result and result.ok) then
		spinning = false
		drawSpin()
		return
	end
	-- Land prize `index` under the pointer after a few full turns.
	local base = wheel.Rotation - wheel.Rotation % 360
	local target = base + 360 * 5 + (360 - (result.index - 1) * step) % 360 + (math.random() - 0.5) * step * 0.5
	local start, total = wheel.Rotation, 4
	local t0 = os.clock()
	local lastTick = math.floor(start / step)
	while true do
		local k = math.min(1, (os.clock() - t0) / total)
		local e = 1 - (1 - k) ^ 3 -- ease out
		wheel.Rotation = start + (target - start) * e
		local tickAt = math.floor(wheel.Rotation / step)
		if tickAt ~= lastTick then
			lastTick = tickAt
			Sfx.play("click", { volume = 0.6, pitch = 0.9 + k * 0.4 })
		end
		if k >= 1 then
			break
		end
		task.wait()
	end
	local prize = PRIZES[result.index]
	Sfx.play((prize.egg == "Aurora" or prize.egg == "Tornado") and "legendary" or "rare")
	spinNote.Text = "You won: " .. result.text
	spinNote.TextColor3 = Color3.fromRGB(40, 150, 90)
	local pop = TweenService:Create(hub, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, true), { Size = UDim2.fromOffset(62, 62) })
	pop:Play()
	task.wait(2)
	spinning = false
	drawSpin()
end)
spin.onOpen = drawSpin

-- Side buttons with "ready" dots --------------------------------------------
local dailyTile = Ui.sideTile("DailyButton", "icon_daily", "DAILY", "G", Ui.MINT, 6, function()
	daily.toggle()
end)
local spinTile = Ui.sideTile("SpinButton", "sparkle", "SPIN", "H", Ui.LILAC, 7, function()
	spin.toggle()
end)
local dailyDot, spinDot = badge(dailyTile), badge(spinTile)

game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.G then
		daily.toggle()
	elseif input.KeyCode == Enum.KeyCode.H then
		spin.toggle()
	end
end)

stateEvent.OnClientEvent:Connect(function(s)
	if s.daily then
		state.daily = s.daily
	end
	if s.spin then
		state.spin = s.spin
		stateAt = os.clock()
	end
	if s.goals then
		local sig = function(g)
			local parts = {}
			for _, list in ipairs({ g.daily, g.weekly }) do
				for _, r in ipairs(list) do
					table.insert(parts, r.id .. r.have .. tostring(r.claimed))
				end
			end
			return table.concat(parts, ",") .. tostring(g.allPaid)
		end
		local changed = not state.goals or sig(state.goals) ~= sig(s.goals)
		state.goals = s.goals
		if changed and daily.isOpen() and currentTab ~= "Calendar" then
			drawGoals()
		end
	end
end)

-- Refresh dots and open panels once a second (countdowns).
task.spawn(function()
	while true do
		local dReady, wReady = goalsReady("daily"), goalsReady("weekly")
		dailyDot.Visible = state.daily.ready == true or dReady or wReady
		tabDots.Calendar.Visible = state.daily.ready == true
		tabDots.Daily.Visible = dReady
		tabDots.Weekly.Visible = wReady
		spinDot.Visible = (spinsText())
		if daily.isOpen() then
			drawDaily()
		end
		if spin.isOpen() then
			drawSpin()
		end
		task.wait(1)
	end
end)
