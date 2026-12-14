-- Shared UI style for panels added outside HUD.client (inventory, store):
-- the same sticker look (ink outline, soft sheen), springy panels and the
-- square side buttons. HUD.client keeps its own copies of the older pieces.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Icons = require(ReplicatedStorage:WaitForChild("Shared").Icons)
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))
local Screen = require(script.Parent:WaitForChild("Screen"))

local Ui = {}
Ui.Screen = Screen

-- The new UI palette (reference sheet 15). The HUD redesign moves every
-- panel onto these; the older names below stay until then.
Ui.Theme = {
	Navy = Color3.fromHex("2B3560"), -- outlines, title tabs
	Cream = Color3.fromHex("FFF4E0"), -- panels
	Gold = Color3.fromHex("FFD34E"),
	Mint = Color3.fromHex("45D5B5"),
	Sky = Color3.fromHex("75C8F3"),
	Pink = Color3.fromHex("F17BC2"),
	Lavender = Color3.fromHex("9A80E8"),
	White = Color3.new(1, 1, 1),
	Coral = Color3.fromRGB(255, 107, 107), -- close buttons, errors
	Off = Color3.fromRGB(200, 190, 210), -- toggles that are off
}

-- Layer order (ZIndex): HUD < panels < dialogs < notifications.
Ui.Z = { Hud = 1, Panel = 30, Dialog = 50, Notice = 60 }

-- One open panel at a time; the newest open panel or dialog closes with the
-- gamepad B button. (Not Esc: Roblox keeps Esc for its own menu, and the
-- game gets it already "processed".)
local openStack = {}
local function pushOpen(entry)
	table.insert(openStack, entry)
end
local function dropOpen(entry)
	for i = #openStack, 1, -1 do
		if openStack[i] == entry then
			table.remove(openStack, i)
		end
	end
end
UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonB then
		local top = openStack[#openStack]
		if top then
			top.close()
		end
	end
end)

-- On a gamepad, put the selection on `button` so the panel can be used
-- without a mouse.
local function selectFor(button)
	if button and UserInputService.GamepadEnabled and not Screen.showKeys then
		pcall(function()
			GuiService.SelectedObject = button
		end)
	end
end

local function motion()
	return not PlayerSettings.get("reducedMotion")
end
Ui.INK = Color3.fromRGB(20, 15, 43)
Ui.CREAM = Color3.fromRGB(255, 244, 220)
Ui.YOLK = Color3.fromRGB(255, 201, 60)
Ui.MINT = Color3.fromRGB(91, 227, 176)
Ui.CORAL = Color3.fromRGB(255, 107, 107)
Ui.LILAC = Color3.fromRGB(190, 160, 255)
Ui.EMPTY = Color3.fromRGB(60, 56, 90)
Ui.SUB = Color3.fromRGB(74, 63, 107)

function Ui.hud()
	return Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("WeatherEggsHUD")
end

function Ui.round(obj, radius, thickness)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius or UDim.new(0.5, 0)
	corner.Parent = obj
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 3.5
	stroke.Color = Ui.INK
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = obj
	local sheen = Instance.new("UIGradient")
	sheen.Rotation = 90
	sheen.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(245, 245, 245)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(226, 226, 234)),
	})
	sheen.Parent = obj
	return stroke
end

function Ui.label(parent, text, size, color, font)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = font or Enum.Font.FredokaOne
	t.TextSize = size or 18
	t.TextColor3 = color or Ui.INK
	t.Text = text or ""
	t.Size = UDim2.new(1, 0, 0, (size or 18) + 6)
	t.Parent = parent
	return t
end

-- A text button with the sticker look and a press squish.
function Ui.button(parent, text, color, size)
	local b = Instance.new("TextButton")
	b.AutoButtonColor = false
	b.BackgroundColor3 = color or Ui.YOLK
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 18
	b.TextColor3 = Ui.INK
	b.Text = text
	b.Size = size or UDim2.fromOffset(120, 40)
	Ui.round(b)
	Ui.juice(b)
	b.Parent = parent
	return b
end

function Ui.juice(button)
	local s = Instance.new("UIScale")
	s.Parent = button
	button.MouseEnter:Connect(function()
		TweenService:Create(s, TweenInfo.new(0.12), { Scale = 1.05 }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(s, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	button.MouseButton1Down:Connect(function()
		TweenService:Create(s, TweenInfo.new(0.06), { Scale = 0.92 }):Play()
	end)
	button.MouseButton1Up:Connect(function()
		TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)
end

-- A centred panel with a title, a close button and a spring open/close.
-- Returns { frame, title, sub, body, toggle(open?), isOpen() }.
function Ui.panel(name, w, h, titleText, color)
	local gui = Ui.hud()
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(w, h)
	frame.BackgroundColor3 = Ui.CREAM
	frame.Visible = false
	frame.ZIndex = 30
	Ui.round(frame, UDim.new(0, 24))
	frame.Parent = gui
	local scale = Instance.new("UIScale")
	scale.Parent = frame

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 62)
	header.BackgroundColor3 = color or Ui.LILAC
	header.ZIndex = 31
	Ui.round(header, UDim.new(0, 24))
	header.Parent = frame

	local title = Ui.label(header, titleText, 30)
	title.Position = UDim2.fromOffset(22, 0)
	title.Size = UDim2.new(1, -90, 1, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 32

	local close = Ui.button(header, "X", Ui.CORAL, UDim2.fromOffset(44, 44))
	close.Position = UDim2.new(1, -56, 0.5, -22)
	close.TextSize = 22
	close.ZIndex = 32

	local sub = Ui.label(frame, "", 15, Ui.SUB, Enum.Font.GothamMedium)
	sub.Position = UDim2.fromOffset(22, 70)
	sub.Size = UDim2.new(1, -44, 0, 22)
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextScaled = true
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 15
	subLimit.Parent = sub
	sub.ZIndex = 31

	local body = Instance.new("Frame")
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(16, 98)
	body.Size = UDim2.new(1, -32, 1, -112)
	body.ZIndex = 31
	body.Parent = frame

	local open = false
	local p = { frame = frame, title = title, sub = sub, body = body, header = header }
	function p.isOpen()
		return open
	end
	function p.toggle(want)
		if want == nil then
			want = not open
		end
		if want == open then
			return
		end
		open = want
		local view = workspace.CurrentCamera.ViewportSize
		-- Fit the screen; on phones panels may use almost all of it.
		local margin = Screen.isPhone and 12 or 32
		local fit = math.min(Screen.isPhone and 1 or Screen.scale, (view.X - margin) / w, (view.Y - margin - 8) / h)
		if open then
			pushOpen(p.entry)
			selectFor(close)
			-- Close the other big panels so they never stack.
			for _, other in ipairs(gui:GetChildren()) do
				if other ~= frame and other:IsA("Frame") and other:GetAttribute("BigPanel") and other.Visible then
					other:SetAttribute("CloseMe", os.clock())
				end
			end
			frame.Visible = true
			if motion() then
				scale.Scale = fit * 0.75
				TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit }):Play()
			else
				scale.Scale = fit
			end
			if p.onOpen then
				p.onOpen()
			end
		else
			dropOpen(p.entry)
			if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(frame) then
				GuiService.SelectedObject = nil
			end
			if not motion() then
				frame.Visible = false
				return
			end
			local t = TweenService:Create(scale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = fit * 0.7 })
			t:Play()
			t.Completed:Once(function()
				if not open then
					frame.Visible = false
				end
			end)
		end
	end
	p.entry = { close = function()
		p.toggle(false)
	end }
	frame:SetAttribute("BigPanel", true)
	frame:GetAttributeChangedSignal("CloseMe"):Connect(function()
		p.toggle(false)
	end)
	close.Activated:Connect(function()
		p.toggle(false)
	end)
	return p
end

-- A square side button like the HUD's (icon, label, key hint), placed in the
-- HUD's left button column.
function Ui.sideTile(name, iconName, label, key, color, order, onClick)
	local gui = Ui.hud()
	local side = gui:WaitForChild("Side")
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.AutoButtonColor = false
	button.Size = UDim2.fromOffset(84, 84)
	button.BackgroundColor3 = color
	Ui.round(button, UDim.new(0, 20))
	Ui.juice(button)
	local icon = Icons.make(iconName, UDim2.fromOffset(56, 56), UDim2.new(0.5, -28, 0, 4))
	if icon then
		icon.ZIndex = button.ZIndex + 1
		icon.Parent = button
	end
	local t = Ui.label(button, label, icon and 18 or 20, Color3.new(1, 1, 1))
	t.Size = UDim2.new(1, 0, 0, icon and 24 or 84)
	t.Position = icon and UDim2.new(0, 0, 1, -26) or UDim2.new()
	t.ZIndex = button.ZIndex + 2
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = Ui.INK
	stroke.Parent = t
	if key then
		-- Key hint only when playing with keyboard and mouse.
		local k = Ui.label(button, key, 16)
		k.Name = "KeyHint"
		k.Size = UDim2.fromOffset(26, 26)
		k.Position = UDim2.fromOffset(-8, -8)
		k.BackgroundTransparency = 0
		k.BackgroundColor3 = Ui.CREAM
		k.ZIndex = button.ZIndex + 3
		Ui.round(k)
		k.Visible = Screen.showKeys
		Screen.changed:Connect(function()
			k.Visible = Screen.showKeys
		end)
	end
	button.LayoutOrder = order
	button.Parent = side
	button.Activated:Connect(onClick)
	return button
end

-- A small red "!" dot on a button: only for something claimable or new.
-- Smaller on phones. Returns a function show(true/false).
function Ui.dot(button)
	local dot = Instance.new("TextLabel")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.new(1, -6, 0, 6)
	dot.BackgroundColor3 = Ui.Theme.Coral
	dot.Font = Enum.Font.FredokaOne
	dot.Text = "!"
	dot.TextColor3 = Color3.new(1, 1, 1)
	dot.ZIndex = button.ZIndex + 4
	dot.Visible = false
	Ui.round(dot, UDim.new(0.5, 0), 2.5)
	dot.Parent = button
	local function size()
		local px = Screen.isPhone and 18 or 26
		dot.Size = UDim2.fromOffset(px, px)
		dot.TextSize = Screen.isPhone and 13 or 18
	end
	size()
	Screen.changed:Connect(size)
	return function(show)
		dot.Visible = show == true
	end
end

-- A small yes/no dialog above everything else (merge, rebirth, sell...).
-- opts = { title, text, yes = "Merge", no = "Cancel", color, onYes, onNo }
function Ui.confirm(opts)
	local gui = Ui.hud()
	local shade = Instance.new("TextButton") -- dims the screen; tapping it cancels
	shade.Name = "DialogShade"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.55
	shade.ZIndex = Ui.Z.Dialog
	shade.Parent = gui

	local box = Instance.new("Frame")
	box.Name = "Dialog"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	local boxH = opts.height or 220
	box.Size = UDim2.fromOffset(opts.width or 420, boxH)
	box.BackgroundColor3 = Ui.Theme.Cream
	box.ZIndex = Ui.Z.Dialog + 1
	Ui.round(box, UDim.new(0, 22))
	box:SetAttribute("Dialog", true) -- SoundFx plays the open sound
	box.Parent = shade
	local scale = Screen.bind(box, "hud", Screen.isPhone and 1.25 or 1)

	local title = Ui.label(box, opts.title or "Are you sure?", 26)
	title.Position = UDim2.fromOffset(20, 14)
	title.Size = UDim2.new(1, -40, 0, 32)
	title.ZIndex = box.ZIndex + 1
	local body = Ui.label(box, opts.text or "", 17, Ui.SUB, Enum.Font.GothamMedium)
	body.Position = UDim2.fromOffset(20, 54)
	body.Size = UDim2.new(1, -40, 0, boxH - 130)
	body.TextWrapped = true
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.ZIndex = box.ZIndex + 1

	local entry
	local function finish(yes)
		dropOpen(entry)
		shade:Destroy()
		local fn = yes and opts.onYes or opts.onNo
		if fn then
			fn()
		end
	end
	entry = { close = function()
		finish(false)
	end }
	pushOpen(entry)

	local no = Ui.button(box, opts.no or "Cancel", Ui.Theme.Cream, UDim2.fromOffset(170, 48))
	no.Position = UDim2.new(0.5, -180, 1, -64)
	no.ZIndex = box.ZIndex + 1
	local yes = Ui.button(box, opts.yes or "Yes", opts.color or Ui.Theme.Mint, UDim2.fromOffset(170, 48))
	yes.Position = UDim2.new(0.5, 10, 1, -64)
	yes.ZIndex = box.ZIndex + 1
	no.Activated:Connect(function()
		finish(false)
	end)
	yes.Activated:Connect(function()
		finish(true)
	end)
	shade.Activated:Connect(function()
		finish(false)
	end)
	if motion() then
		local s = scale.Scale
		scale.Scale = s * 0.8
		TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = s }):Play()
	end
	selectFor(yes)
	return entry
end

-- Short number: 1234 -> "1,234", 1234567 -> "1.23M".
function Ui.short(n)
	n = math.floor(n or 0)
	for _, u in ipairs({ { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" } }) do
		if n >= u[1] then
			return (string.format("%.2f", n / u[1]):gsub("%.?0+$", "")) .. u[2]
		end
	end
	local s = tostring(n)
	repeat
		local k
		s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return s
end

return Ui
