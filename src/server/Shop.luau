--[[ Who owns which pass, and the grist that is bought (shared/Shop). Asked of Roblox when somebody joins and when they have just bought one, kept in p.Own for as long as they are here, and wiped
before every use of a save. The client's word is never taken for it. Does nothing at all while no pass is filled in.
Grist is a developer product: Roblox hands over a receipt, here or on the next visit, and again until it hears that it was granted. Data.paid keeps the receipts. ]]

local Market = game:GetService("MarketplaceService")
local K = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Shop)
local Data = require(script.Parent.Data)
local Owners = require(game:GetService("ReplicatedStorage").Shared.Owners)
local Players = game:GetService("Players")

local Shop = {}

-- A pass counts for the board of spenders once, the first time Roblox says that it is theirs. Not for the two owners: whoever makes a pass has it for nothing.
local function counted(pl, d)
	local p = Data.real(pl)
	if not p or Owners.IDS[pl.UserId] or Data.pretend(pl) or p.PassPaid and p.PassPaid[d.id] then return end
	local ok, info = pcall(Market.GetProductInfoAsync, Market, d.pass, Enum.InfoType.GamePass)
	p = Data.real(pl)
	if not ok or not p or p.PassPaid and p.PassPaid[d.id] then return end
	p.PassPaid = p.PassPaid or {}
	p.PassPaid[d.id] = true
	p.Spent = (p.Spent or 0) + (info.PriceInRobux or 0)
end
function Shop.check(pl) -- yields. Whoever Roblox can't answer for has nothing extra this time, and nothing is lost by it
	for _, d in K.items do
		if d.pass then
			for try = 1, 3 do
				local ok, has = pcall(Market.UserOwnsGamePassAsync, Market, pl.UserId, d.pass)
				if ok then
					if has then Shop.give(pl, d.id) counted(pl, d) end
					break
				end
				task.wait(try * 2)
			end
		end
	end
end

function Shop.give(pl, id, off)
	local p = Data.get(pl)
	if not p or not K.item[id] then return end
	p.Own = p.Own or {}
	p.Own[id] = not off or nil
	Data.push(pl)
end

Market.PromptGamePassPurchaseFinished:Connect(function(pl, pass, bought)
	if not bought then return end
	for _, d in K.items do
		if d.pass == pass then Shop.give(pl, d.id) Data.toast(pl, "THANK YOU. " .. d.name .. " IS YOURS.", "F2C84B") end
	end
end)

local function commas(n) return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
function Shop.receipt(info) -- yields
	local NOT_YET, d = Enum.ProductPurchaseDecision.NotProcessedYet, K.packOf(info.ProductId)
	if not d then warn("[Shop] no pack for product", info.ProductId) return NOT_YET end
	local pl, t0 = Players:GetPlayerByUserId(info.PlayerId), os.clock()
	while pl and pl.Parent and not Data.get(pl) and os.clock() - t0 < 60 do task.wait(0.5) end -- a receipt from the last visit comes before the save does
	if not pl or not pl.Parent then return NOT_YET end
	if Data.pretend(pl) then -- "not yet", so that a real receipt that turns up here is still waiting in the game
		Data.toast(pl, "THE PURCHASE BOX WORKS. A TEST PURCHASE GIVES NOTHING HERE.", "F2C84B")
		return NOT_YET
	end
	local robux = info.CurrencySpent or d.robux or 0
	local kept, new = Data.paid(pl, info.PurchaseId, d.grist or 0, robux)
	if new and not d.grist then
		for _, o in Players:GetPlayers() do Data.toast(o, pl.DisplayName .. " DONATED " .. commas(robux) .. " ROBUX. THANK YOU.", "F2C84B") end
	elseif new then Data.toast(pl, "+" .. commas(d.grist) .. " GRIST. THANK YOU.", "F2C84B") end
	return kept and Enum.ProductPurchaseDecision.PurchaseGranted or NOT_YET
end
Market.ProcessReceipt = Shop.receipt

return Shop
