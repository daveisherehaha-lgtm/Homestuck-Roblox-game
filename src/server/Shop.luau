--[[ Who owns which pass (shared/Shop). Asked of Roblox when somebody joins and when they have just bought one, kept in p.Own for as long as they are here, and wiped
before every use of a save. The client's word is never taken for it. Does nothing at all while no pass is filled in. ]]

local Market = game:GetService("MarketplaceService")
local K = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Shop)
local Data = require(script.Parent.Data)

local Shop = {}

function Shop.check(pl) -- yields. Whoever Roblox can't answer for has nothing extra this time, and nothing is lost by it
	for _, d in K.items do
		if d.pass then
			for try = 1, 3 do
				local ok, has = pcall(Market.UserOwnsGamePassAsync, Market, pl.UserId, d.pass)
				if ok then
					if has then Shop.give(pl, d.id) end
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

return Shop
