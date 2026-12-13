-- What players just did (catch, nest, hatch, merge, ...), so goal systems can
-- listen without the gameplay code knowing about them.
--   Activity.on(function(player, d, action, info) ... end)
--   Activity.fire(player, d, "catch", { egg = "Rain", rarity = "Common", zone = "Field" })
local Activity = {}
local listeners = {}

function Activity.on(fn)
	table.insert(listeners, fn)
end

function Activity.fire(player, d, action, info)
	for _, fn in ipairs(listeners) do
		task.spawn(fn, player, d, action, info or {})
	end
end

return Activity
