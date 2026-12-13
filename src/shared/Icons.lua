-- UI icons cut from the reference sheet into one atlas (assets/icons/atlas.png,
-- 128 px cells, 8 per row). Icons.make returns an ImageLabel, or nil when the
-- atlas isn't uploaded yet (callers then keep their plain shapes).
local Config = require(script.Parent.Config)

local Icons = {}
local CELL = 128
local ORDER = {
	"icon_eggs", "icon_pets", "icon_shop", "icon_bag", "icon_upgrade", "icon_daily", "egg_rain", "egg_snow",
	"egg_sun", "egg_thunder", "pet_rain", "pet_snow", "pet_sun", "pet_thunder", "cloud_rain", "cloud_snow",
	"cloud_sun", "cloud_thunder", "coin", "sparkle",
}
local cells = {}
for i, name in ipairs(ORDER) do
	cells[name] = { ((i - 1) % 8) * CELL, math.floor((i - 1) / 8) * CELL }
end

-- Icons with no picture of their own borrow a white one and get tinted.
local TINTED = {
	egg_rainbow = { "egg_snow", { 255, 150, 215 } },
	pet_rainbow = { "pet_snow", { 255, 150, 215 } },
	egg_fog = { "egg_snow", { 206, 210, 224 } },
	pet_fog = { "pet_snow", { 206, 210, 224 } },
	egg_wind = { "egg_snow", { 160, 240, 200 } },
	pet_wind = { "pet_snow", { 160, 240, 200 } },
	egg_hail = { "egg_snow", { 196, 236, 255 } },
	pet_hail = { "pet_snow", { 196, 236, 255 } },
	egg_aurora = { "egg_snow", { 70, 225, 190 } },
	pet_aurora = { "pet_snow", { 70, 225, 190 } },
	cloud_fog = { "cloud_snow", { 206, 210, 224 } },
	cloud_wind = { "cloud_snow", { 160, 240, 200 } },
	cloud_hail = { "cloud_snow", { 196, 236, 255 } },
	cloud_aurora = { "cloud_snow", { 70, 225, 190 } },
	egg_tornado = { "egg_snow", { 150, 165, 175 } },
	pet_tornado = { "pet_snow", { 150, 165, 175 } },
	cloud_tornado = { "cloud_snow", { 150, 165, 175 } },
	egg_eclipse = { "egg_snow", { 70, 55, 85 } },
	pet_eclipse = { "pet_snow", { 70, 55, 85 } },
	egg_cosmic = { "egg_snow", { 60, 40, 120 } },
	pet_cosmic = { "pet_snow", { 60, 40, 120 } },
}

function Icons.ready()
	return Config.Icons.Atlas ~= ""
end

-- Icon name for an egg or pet ("egg_thunder", "pet_rainbow").
function Icons.forEgg(eggName)
	return "egg_" .. string.lower(eggName or "")
end
function Icons.forPet(eggName)
	return "pet_" .. string.lower(eggName or "")
end

function Icons.has(name)
	return cells[name] ~= nil or TINTED[name] ~= nil
end

-- Make an ImageLabel showing icon `name`. Returns nil if there's no atlas.
function Icons.make(name, size, position)
	if not Icons.ready() or not Icons.has(name) then
		return nil
	end
	local tint
	if TINTED[name] then
		name, tint = TINTED[name][1], TINTED[name][2]
	end
	local img = Instance.new("ImageLabel")
	img.Name = "Icon"
	img.BackgroundTransparency = 1
	img.Image = Config.Icons.Atlas
	img.ImageRectOffset = Vector2.new(cells[name][1], cells[name][2])
	img.ImageRectSize = Vector2.new(CELL, CELL)
	img.ScaleType = Enum.ScaleType.Fit
	img.Size = size or UDim2.new(0, 32, 0, 32)
	img.Position = position or UDim2.new(0, 0, 0, 0)
	if tint then
		img.ImageColor3 = Color3.fromRGB(tint[1], tint[2], tint[3])
	end
	return img
end

return Icons
