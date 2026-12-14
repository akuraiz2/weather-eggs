-- Pure rebirth rules: cost, multiplier, and what a rebirth resets.
local Config = require(script.Parent.Config)

local Rebirth = {}
local R = Config.Rebirth

function Rebirth.cost(rebirths)
	return math.floor(R.Base * R.Growth ^ (rebirths or 0))
end

function Rebirth.multiplier(rebirths)
	return 1 + (rebirths or 0) * R.Boost
end

-- Reset progress, keep the index, streak and rebirth count (+1).
function Rebirth.apply(d)
	d.rebirths = (d.rebirths or 0) + 1
	d.tokens = (d.tokens or 0) + Config.Tokens.Rebirth
	d.coins = 0
	d.coinCarry = 0
	d.bagLevel = 0
	d.speedLevel = 0
	d.staminaLevel = 0
	d.warmLevel = 0 -- islandTier and luckLevel are kept
	d.bagSize = Config.StartBagSize
	d.nestLevel = 0
	d.nestSize = Config.StartNestSize
	d.clouds = {}
	d.pets = {}
	d.equipped = {} -- equipped pets are pets too: they go with the rest
	d.showcase = "" -- the showcased pet goes too
	d.nest = {}
	d.bag = {}
end

return Rebirth
