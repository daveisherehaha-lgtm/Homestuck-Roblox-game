--[[ The window for what is sold (shared/Shop). While nothing is on sale nobody can get to it: the button on the card page only shows when something is, or in Studio
with the attribute "TestShop" on the workspace. Prices come from Roblox, so the window always says what will really be asked. ]]

local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Shop)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)

local me = Players.LocalPlayer
local C, new, text, hex, SZ = S.C, S.new, S.text, S.hex, S.SIZE
local U2, O = UDim2.new, UDim2.fromOffset
local W, H = 640, 108 + #K.items * 92
local Shop = {}

local gui = new("ScreenGui", { Name = "Shop", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "EXTRAS", C.gold, function() UI.close() end)
window.Name, body.Name = "ShopWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("shop", window)

text({ Text = "None of this makes anybody stronger or gets anybody anywhere faster. Everything else in the game can be had without paying.", Size = O(W - 40, 36), Position = O(16, 10), FontFace = S.CLEAN, TextSize = 14,
	TextWrapped = true, TextColor3 = C.dim, Parent = body })
local rows, price = {}, {}
for i, d in K.items do
	local f = new("Frame", { Name = d.id, Size = O(W - 40, 82), Position = O(16, 50 + (i - 1) * 92), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = body }, { S.border() })
	local tile = new("Frame", { Size = O(82, 82), BackgroundColor3 = hex(d.color), BorderSizePixel = 0, Parent = f })
	text({ Text = d.glyph, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 44, TextColor3 = S.onColor(hex(d.color)), Parent = tile })
	text({ Text = d.name, Size = O(340, 26), Position = O(96, 8), FontFace = S.COMIC, TextSize = 22, Parent = f })
	text({ Text = d.say, Size = O(340, 40), Position = O(96, 34), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.dim, Parent = f })
	local b = S.button({ Name = "Buy", Text = "", Size = O(136, 40), Position = O(W - 190, 21), TextSize = 13 }, function()
		if K.owns(UI.profile, d.id) or not d.pass then return Audio.play("deny") end
		Market:PromptGamePassPurchase(me, d.pass)
	end)
	b.Parent = f
	rows[d.id] = b
end

local function paint()
	if not window.Visible then return end
	for _, d in K.items do
		local has = K.owns(UI.profile, d.id)
		S.setCommand(rows[d.id], has and "YOURS" or not d.pass and "NOT ON SALE" or price[d.id] and price[d.id] .. " ROBUX" or "...")
		S.enable(rows[d.id], not has and price[d.id] ~= nil)
	end
end
function Shop.can() return K.selling() or game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestShop") == true end
function Shop.open()
	if not Shop.can() then return end
	UI.present(window)
	paint()
	for _, d in K.items do
		if d.pass then task.spawn(function()
			local ok, info = pcall(Market.GetProductInfoAsync, Market, d.pass, Enum.InfoType.GamePass)
			if ok and info.IsForSale then price[d.id] = info.PriceInRobux paint() end
		end) end
	end
end
UI.openShop, UI.canShop = Shop.open, Shop.can
local was = UI.setProfile
function UI.setProfile(p) was(p) paint() end

return Shop
