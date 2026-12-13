-- Pure map maths: where islands, bridges and spawns go. No Roblox services,
-- so tests can run outside Studio. Positions are {x, y, z} tables.
local Config = require(script.Parent.Config)

local Layout = {}

local M = Config.Map

-- Angle (radians) of island i around the ring, island 1 at angle 0.
function Layout.islandAngle(i)
	return (i - 1) / M.IslandCount * 2 * math.pi
end

function Layout.islandCenter(i)
	local a = Layout.islandAngle(i)
	return { x = math.cos(a) * M.RingRadius, y = M.BaseY, z = math.sin(a) * M.RingRadius }
end

-- Where a player stands when they spawn: on top of their island.
function Layout.spawnPoint(i)
	local c = Layout.islandCenter(i)
	return { x = c.x, y = M.BaseY + M.IslandHeight / 2 + 3, z = c.z }
end

-- Nest sits on the island, on the side facing away from the field.
function Layout.nestPoint(i)
	local a = Layout.islandAngle(i)
	local r = M.RingRadius + M.IslandRadius * 0.45
	return { x = math.cos(a) * r, y = M.BaseY + M.IslandHeight / 2 + 1, z = math.sin(a) * r }
end

-- Cloud slot k (1..CloudSlotsPerIsland) spread in an arc behind the nest, raised up.
function Layout.cloudSlotPoint(i, k)
	local a = Layout.islandAngle(i)
	local spread = 0.5 -- radians between slots
	local offset = (k - (Config.CloudSlotsPerIsland + 1) / 2) * spread
	local r = M.IslandRadius * 0.7
	local c = Layout.islandCenter(i)
	return {
		x = c.x + math.cos(a + math.pi / 2 + offset) * r,
		y = M.BaseY + M.IslandHeight / 2 + 14,
		z = c.z + math.sin(a + math.pi / 2 + offset) * r,
	}
end

-- How far the square Storm Field reaches from its centre at angle a
-- (60 straight out, about 85 towards a corner).
function Layout.fieldEdge(a)
	return M.FieldRadius / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
end

-- Bridge from the field edge to the island edge, along the island's angle.
-- It starts exactly where the square field ends, so the two never overlap
-- (overlapping flat tops flicker). Returns its middle point, length and ends.
function Layout.bridge(i)
	local a = Layout.islandAngle(i)
	local r1 = Layout.fieldEdge(a)
	local r2 = M.RingRadius - M.IslandRadius
	local y = M.BaseY + M.FieldHeight / 2 - M.BridgeThickness / 2
	local from = { x = math.cos(a) * r1, y = y, z = math.sin(a) * r1 }
	local to = { x = math.cos(a) * r2, y = y, z = math.sin(a) * r2 }
	local mid = { x = (from.x + to.x) / 2, y = y, z = (from.z + to.z) / 2 }
	return { from = from, to = to, mid = mid, length = r2 - r1 }
end

-- Rare-egg areas sit between the player islands: Gale Isle k and the
-- Storm's Edge rock past it, on the same angle.
function Layout.zoneAngle(k)
	return (k - 1) / Config.Zones.Isles.Count * 2 * math.pi + math.pi / M.IslandCount
end

function Layout.isleCenter(k)
	local a, r = Layout.zoneAngle(k), Config.Zones.Isles.Radius
	return { x = math.cos(a) * r, y = M.BaseY, z = math.sin(a) * r }
end

function Layout.edgeCenter(k)
	local a, r = Layout.zoneAngle(k), Config.Zones.Edge.Radius
	return { x = math.cos(a) * r, y = M.BaseY, z = math.sin(a) * r }
end

local function straight(a, r1, r2)
	local y = M.BaseY + M.FieldHeight / 2 - M.BridgeThickness / 2
	local from = { x = math.cos(a) * r1, y = y, z = math.sin(a) * r1 }
	local to = { x = math.cos(a) * r2, y = y, z = math.sin(a) * r2 }
	return { from = from, to = to, mid = { x = (from.x + to.x) / 2, y = y, z = (from.z + to.z) / 2 }, length = r2 - r1 }
end

-- Long bridge from the field edge to Gale Isle k.
function Layout.isleBridge(k)
	local a = Layout.zoneAngle(k)
	return straight(a, Layout.fieldEdge(a), Config.Zones.Isles.Radius - Config.Zones.Isles.Size)
end

-- Narrow plank path from Gale Isle k to its Storm's Edge rock.
function Layout.edgePath(k)
	local Z = Config.Zones
	return straight(Layout.zoneAngle(k), Z.Isles.Radius + Z.Isles.Size, Z.Edge.Radius - Z.Edge.Size)
end

function Layout.distance2D(p, q)
	local dx, dz = p.x - q.x, p.z - q.z
	return math.sqrt(dx * dx + dz * dz)
end

return Layout
