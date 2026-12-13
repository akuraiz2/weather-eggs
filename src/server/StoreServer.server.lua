-- Robux store (server). Developer products go through ProcessReceipt; each
-- purchase id is remembered in the save so it is never granted twice.
-- Game passes are checked when you join and when you buy one in game.
-- Items whose id is still 0 can be "bought" for free in Studio (testing).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Store = require(Shared.Store)
local Income = require(Shared.Income)
local Pets = require(Shared.Pets)
local PlayerData = require(script.Parent.PlayerData)

local buyEvent = Instance.new("RemoteEvent")
buyEvent.Name = "StoreBuy"
buyEvent.Parent = ReplicatedStorage:WaitForChild("Remotes")

local function now()
	return workspace:GetServerTimeNow()
end

-- A gold "VIP" tag over VIP players' heads.
local function vipTag(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	local d = PlayerData.get(player)
	if not head or not d or not Store.hasPass(d, "vip") or head:FindFirstChild("VipTag") then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "VipTag"
	gui.Size = UDim2.fromOffset(70, 26)
	gui.StudsOffset = Vector3.new(0, 2.6, 0)
	gui.MaxDistance = 80
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = Color3.fromRGB(255, 201, 60)
	t.Font = Enum.Font.FredokaOne
	t.TextSize = 18
	t.Text = "VIP"
	t.TextColor3 = Color3.fromRGB(20, 15, 43)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = t
	local s = Instance.new("UIStroke")
	s.Thickness = 2.5
	s.Color = Color3.fromRGB(20, 15, 43)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = t
	t.Parent = gui
	gui.Parent = head
end

local function grant(player, item, kind, test)
	local d = PlayerData.get(player)
	if not d then
		return false
	end
	-- Free Studio grants are marked so they are never saved.
	d.testGrants = d.testGrants or {}
	d.testGrants[item.key] = test or nil
	if kind == "boost" then
		Store.addBoost(d, item.key, item.minutes, now())
		PlayerData.toast(player, item.name .. " is on for " .. item.minutes .. " minutes!")
	elseif kind == "coins" then
		local coins = Store.packCoins(item, Income.rate(d))
		d.coins += coins
		PlayerData.toast(player, item.name .. ": +" .. coins .. " coins!")
	elseif kind == "bundle" then
		local coins = Store.applyBundle(d, item, Income.rate(d), now())
		if item.pet then
			Pets.add(d, item.pet)
		end
		if PlayerData.redraw then
			PlayerData.redraw(d)
		end
		PlayerData.toast(player, item.name .. " unlocked!" .. (coins > 0 and (" +" .. coins .. " coins") or ""))
	elseif kind == "pass" then
		d.passes = d.passes or {}
		d.passes[item.key] = true
		PlayerData.toast(player, "You own " .. item.name .. "! " .. item.desc)
		vipTag(player)
	end
	PlayerData.fx(player, "purchase", { name = item.name, kind = kind })
	PlayerData.push(player)
	return true
end

-- Developer products. Return NotProcessedYet until the player's save is
-- loaded, so Roblox retries instead of losing the purchase.
MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local d = player and PlayerData.get(player)
	if not d then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if Store.seen(d, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local item, kind = Store.find(receipt.ProductId)
	if not item or kind == "pass" then
		warn("Store: unknown product id " .. tostring(receipt.ProductId))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not grant(player, item, kind) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	Store.remember(d, receipt.PurchaseId)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
	if not bought then
		return
	end
	local item, kind = Store.find(passId)
	if item and kind == "pass" then
		grant(player, item, kind)
	end
end)

-- On join: check which passes the player owns (re-checked every join, so a
-- refunded pass goes away).
local function checkPasses(player)
	local d
	for _ = 1, 60 do
		d = PlayerData.get(player)
		if d or not player.Parent then
			break
		end
		task.wait(0.5)
	end
	if not d then
		return
	end
	d.passes = d.passes or {}
	-- Items with no real id yet can't have been bought for real: drop any
	-- left over from old Studio tests.
	for _, list in ipairs({ Config.Store.Passes, Config.Store.Boosts }) do
		for _, item in ipairs(list) do
			if item.id == 0 then
				d.passes[item.key] = nil
				if d.boosts then
					d.boosts[item.key] = nil
				end
			end
		end
	end
	for _, item in ipairs(Config.Store.Passes) do
		if item.id ~= 0 then
			local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, item.id)
			if ok then
				d.passes[item.key] = owns or nil
			end
		end
	end
	PlayerData.push(player)
	vipTag(player)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		vipTag(player)
	end)
	checkPasses(player)
end)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(checkPasses, p)
end

-- The store panel asks to buy: prompt the real purchase, or grant for free
-- in Studio while the id is still 0.
buyEvent.OnServerEvent:Connect(function(player, key)
	if type(key) ~= "string" then
		return
	end
	local item, kind = Store.find(key)
	if not item then
		return
	end
	local d = PlayerData.get(player)
	if kind == "pass" and d and Store.hasPass(d, key) then
		PlayerData.toast(player, "You already own " .. item.name)
		return
	end
	if d then
		local ok, why = Store.canBuy(d, item, os.time())
		if not ok then
			PlayerData.toast(player, why)
			return
		end
	end
	if item.id == 0 then
		if RunService:IsStudio() and Config.Store.StudioFreeTest then
			grant(player, item, kind, true)
			PlayerData.toast(player, "(Studio test: free and not saved. Add the real id in Config.Store)")
		else
			PlayerData.toast(player, item.name .. " is coming soon!")
		end
		return
	end
	if kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(player, item.id)
	else
		MarketplaceService:PromptProductPurchase(player, item.id)
	end
end)
