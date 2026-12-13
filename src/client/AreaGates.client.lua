-- Locked-area gates (client only). The server's gates are open for
-- everyone; this closes them (solid, glowing, with a sign) for you only if
-- you haven't opened that area yet. The server also refuses catches there.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local stateEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("State")
local unlocked = nil -- unknown until the first state

local function apply(gate)
	if not unlocked then
		return
	end
	local locked = unlocked[gate:GetAttribute("Area")] ~= true
	gate.CanCollide = locked
	for _, gui in ipairs(gate:GetChildren()) do
		if gui:IsA("SurfaceGui") then
			gui.Enabled = locked
		end
	end
	local goal = locked and 0.7 or 1
	if gate.Transparency ~= goal then
		TweenService:Create(gate, TweenInfo.new(locked and 0 or 1.2), { Transparency = goal }):Play()
	end
end

stateEvent.OnClientEvent:Connect(function(s)
	if s.unlocked then
		unlocked = s.unlocked
		for _, gate in ipairs(CollectionService:GetTagged("AreaGate")) do
			apply(gate)
		end
	end
end)
CollectionService:GetInstanceAddedSignal("AreaGate"):Connect(apply)
