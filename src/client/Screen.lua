-- The screen right now: layout mode, HUD scale, notification scale and
-- whether to show key hints. Recomputed when the window, the UI Scale
-- setting or the input device changes. Rules in Shared.ScreenLayout.
--   Screen.mode        "Desktop" | "Tablet" | "PhoneLandscape" | "PhonePortrait"
--   Screen.scale       HUD scale (includes the UI Scale setting)
--   Screen.noticeScale toasts, banners, cards (smaller on phones)
--   Screen.showKeys    true when playing with keyboard and mouse
--   Screen.changed     fires after any of these change
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ScreenLayout = require(ReplicatedStorage:WaitForChild("Shared").ScreenLayout)
local PlayerSettings = require(script.Parent:WaitForChild("PlayerSettings"))

local Screen = {}
local changedEvent = Instance.new("BindableEvent")
Screen.changed = changedEvent.Event

-- Keyboard and mouse? Uses PreferredInput (updates when the player switches
-- devices); older clients fall back to "has a keyboard and no touch".
local function keyboardFirst()
	local ok, preferred = pcall(function()
		return UserInputService.PreferredInput
	end)
	if ok and preferred ~= nil then
		return preferred == Enum.PreferredInput.KeyboardAndMouse
	end
	return UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
end

local function update()
	local view = workspace.CurrentCamera.ViewportSize
	if view.X < 2 or view.Y < 2 then
		return -- the camera isn't ready yet
	end
	local ui = PlayerSettings.get("uiScale") or 1
	local scale, mode = ScreenLayout.scale(view.X, view.Y, ui)
	Screen.mode = mode
	Screen.scale = scale
	Screen.noticeScale = ScreenLayout.noticeScale(view.X, view.Y, ui)
	Screen.isPhone = ScreenLayout.isPhone(mode)
	Screen.showKeys = keyboardFirst()
	Screen.size = view
	changedEvent:Fire()
end

Screen.mode, Screen.scale, Screen.noticeScale, Screen.isPhone, Screen.showKeys = "Desktop", 1, 1, false, true
update()

local function watchCamera(camera)
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
end
watchCamera(workspace.CurrentCamera)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	watchCamera(workspace.CurrentCamera)
	update()
end)
PlayerSettings.changed:Connect(function(key)
	if key == "uiScale" then
		update()
	end
end)
pcall(function()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(update)
end)

-- Keep a UIScale on `guiObject` in step with the HUD scale (or the
-- notification scale), times `extra`.
function Screen.bind(guiObject, kind, extra)
	local s = guiObject:FindFirstChild("ScreenScale") or Instance.new("UIScale")
	s.Name = "ScreenScale"
	s.Parent = guiObject
	local function apply()
		s.Scale = (kind == "notice" and Screen.noticeScale or Screen.scale) * (extra or 1)
	end
	apply()
	local conn = Screen.changed:Connect(apply)
	guiObject.Destroying:Connect(function()
		conn:Disconnect()
	end)
	return s
end

return Screen
