-- Checks the map maths: islands, bridges, spawns, nests, cloud slots.
local Config = require("Config")
local Layout = require("Layout")
local M = Config.Map

local failures = 0
local function check(name, cond)
	if cond then
		print("ok   " .. name)
	else
		failures += 1
		print("FAIL " .. name)
	end
end
local function near(a, b)
	return math.abs(a - b) < 1e-6
end

-- Islands sit on the ring and never touch each other or the field.
local minGap = math.huge
for i = 1, M.IslandCount do
	local c = Layout.islandCenter(i)
	check("island " .. i .. " is on the ring", near(Layout.distance2D(c, { x = 0, z = 0 }), M.RingRadius))
	for j = i + 1, M.IslandCount do
		local d = Layout.distance2D(c, Layout.islandCenter(j))
		if d < minGap then
			minGap = d
		end
	end
end
check("islands don't overlap each other", minGap > 2 * M.IslandRadius)
check("islands don't touch the field", M.RingRadius - M.IslandRadius > M.FieldRadius)

-- Bridges span exactly the gap between field edge and island edge.
for i = 1, M.IslandCount do
	local b = Layout.bridge(i)
	check("bridge " .. i .. " length is positive", b.length > 0)
	check("bridge " .. i .. " starts at the field edge", near(Layout.distance2D(b.from, { x = 0, z = 0 }), Layout.fieldEdge(Layout.islandAngle(i))))
	check(
		"bridge " .. i .. " ends at its island edge",
		near(Layout.distance2D(b.to, Layout.islandCenter(i)), M.IslandRadius)
	)
	check("bridge " .. i .. " top is level with the field top", near(b.mid.y + M.BridgeThickness / 2, M.BaseY + M.FieldHeight / 2))
end

-- Spawn, nest and cloud slots are on their own island.
for i = 1, M.IslandCount do
	local c = Layout.islandCenter(i)
	check("spawn " .. i .. " is on its island", Layout.distance2D(Layout.spawnPoint(i), c) < M.IslandRadius)
	check("nest " .. i .. " is on its island", Layout.distance2D(Layout.nestPoint(i), c) + 6 <= M.IslandRadius)
	check("spawn " .. i .. " is above the ground", Layout.spawnPoint(i).y > M.BaseY + M.IslandHeight / 2)
	for k = 1, Config.CloudSlotsPerIsland do
		check(
			"cloud slot " .. i .. "." .. k .. " is over its island",
			Layout.distance2D(Layout.cloudSlotPoint(i, k), c) < M.IslandRadius
		)
	end
end

-- Egg table is usable.
local total = 0
for _, e in ipairs(Config.Eggs) do
	total += e.weight
	check("egg " .. e.name .. " has a colour", type(e.color) == "table" and #e.color == 3)
end
check("egg weights add up to more than 0", total > 0)

if failures > 0 then
	error(failures .. " test(s) failed")
end
