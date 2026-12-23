--[[ Three windows, and the board of spenders in the lobby. DONATE, at the tip jar. GRIST, behind the grist bar: how much there is, what it buys, where it comes from, and packs of it for Robux once they have a product.
EXTRAS: the passes (shared/Shop). While nothing is on sale nobody can get to it: the button on the card page only shows when something is, or in Studio
with the attribute "TestShop" on the workspace. Prices come from Roblox, so the window always says what will really be asked. ]]

local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Shop)
local Net = require(Shared.Net)
local Social = require(Shared.Social)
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

------------------------------------------------------------------ GRIST
local Content = require(Shared.Content)
local STUDIO = game:GetService("RunService"):IsStudio()
local GW, TOP, PACKS = 640, 246, 268 -- without the packs, and what they add
local gwin, gbody = S.window({ Size = O(GW, TOP + 28), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "GRIST", C.gold, function() UI.close() end)
gwin.Name, gbody.Name = "GristWindow", "Body"
UI.adopt("grist", gwin)
local function commas(n) return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
local function gem(at, size, color, parent) return new("Frame", { Size = O(size, size), AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Rotation = 45, BackgroundColor3 = color, BorderSizePixel = 0, Parent = parent }, { S.border() }) end

local head = new("Frame", { Size = O(GW - 32, 72), Position = O(16, 14), BackgroundColor3 = S.P.void, BorderSizePixel = 0, Parent = gbody })
gem(O(44, 36), 28, S.P.gold, head)
text({ Text = "YOU HAVE", Size = O(200, 14), Position = O(84, 10), FontFace = S.BOLD, TextSize = 12, TextColor3 = S.P.paper, Parent = head })
local have = text({ Name = "Have", Text = "", Size = O(480, 44), Position = O(84, 22), FontFace = S.COMIC, TextSize = 44, TextColor3 = S.P.gold, Parent = head })
local function label(s, y) text({ Text = s, Size = O(GW - 32, 16), Position = O(16, y), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = gbody }) end
label("SPEND IT", 100)
for i, d in {
	{ "UPGRADES", function() UI.open("upgrades") end }, { "CHARACTERS", function() UI.open("characters") end },
	{ "SKINS", function() UI.openWardrobe() end }, { "ALCHEMY", function() UI.openAlbum("make") end },
} do
	S.button({ Name = d[1], Text = d[1], Size = O(143, 40), Position = O(16 + (i - 1) * 155, 120), TextSize = 14 }, d[2]).Parent = gbody
end
label("EARN IT", 176)
text({ Text = "Foes drop it, every rung pays it, and there are new goals each day.", Size = O(GW - 200, 36), Position = O(16, 194), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Center, Parent = gbody })
S.button({ Name = "GOALS", Text = "GOALS", Size = O(143, 40), Position = O(GW - 159, 192), TextSize = 14 }, function() UI.open("goals") end).Parent = gbody

local shelf = new("Frame", { Name = "Packs", Size = O(GW, PACKS), Position = O(0, TOP), BackgroundTransparency = 1, Visible = false, Parent = gbody })
text({ Text = "OR BUY SOME", Size = O(GW - 32, 16), Position = O(16, 2), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = shelf })
local HEAP = { { 0, 0 }, { -24, 0 }, { 24, 0 }, { -12, -22 }, { 12, -22 }, { -44, 4 }, { 44, 4 }, { 0, -42 } } -- where the first, the second ... of a heap lies
local packs = {}
for i, d in K.packs do
	local f = new("Frame", { Name = d.id, Size = O(143, 192), Position = O(16 + (i - 1) * 155, 22), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = shelf }, { S.border() })
	local art = new("Frame", { Size = U2(1, 0, 0, 88), BackgroundColor3 = S.P.dusk, BorderSizePixel = 0, Parent = f })
	for j = 1, d.gems do gem(O(71 + HEAP[j][1], 64 + HEAP[j][2]), 20, hex(Content.grist[(i + j * 2) % #Content.grist + 1][2]), art) end
	text({ Text = commas(d.grist), Size = U2(1, 0, 0, 30), Position = O(0, 92), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextSize = 28, Parent = f })
	text({ Text = d.name, Size = U2(1, 0, 0, 14), Position = O(0, 122), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 11, TextColor3 = C.dim, Parent = f })
	local b = S.button({ Name = "Buy", Text = "...", Size = U2(1, -16, 0, 40), Position = O(8, 144), TextSize = 13 }, function()
		if not d.product or not price[d.id] or not (UI.profile and UI.profile.Saving or STUDIO) then return Audio.play("deny") end
		Market:PromptProductPurchase(me, d.product)
	end)
	b.Parent = f
	packs[d.id] = b
end
local small = text({ Text = "", Size = O(GW - 32, 34), Position = O(16, 224), FontFace = S.CLEAN, TextSize = 13, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.dim, Parent = shelf })
Kit.page(gwin, GW, TOP + 28 + PACKS, 40, { onClose = function() UI.close() end })

------------------------------------------------------------------ DONATE
local DW, DH = 640, 268
local dwin, dbody = S.window({ Size = O(DW, DH), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "DONATE", C.gold, function() UI.close() end)
dwin.Name, dbody.Name = "DonateWindow", "Body"
UI.adopt("donate", dwin)
text({ Text = "SUPABURB is made by two people. A donation helps them keep making it. You get nothing for it but a thank you that everybody here sees, and your name on the board in the lobby.",
	Size = O(DW - 32, 56), Position = O(16, 12), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = dbody })
local gifts = {}
for i, d in K.gifts do
	local f = new("Frame", { Name = d.id, Size = O(112, 104), Position = O(16 + (i - 1) * 124, 76), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = dbody }, { S.border() })
	text({ Text = commas(d.robux), Size = U2(1, 0, 0, 36), Position = O(0, 4), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextSize = 32, Parent = f })
	text({ Text = "ROBUX", Size = U2(1, 0, 0, 14), Position = O(0, 38), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 11, TextColor3 = C.dim, Parent = f })
	local b = S.button({ Name = "Give", Text = "...", Size = U2(1, -16, 0, 40), Position = O(8, 56), TextSize = 13 }, function()
		if not d.product or price[d.id] ~= d.robux or not (UI.profile and UI.profile.Saving or STUDIO) then return Audio.play("deny") end
		Market:PromptProductPurchase(me, d.product)
	end)
	b.Parent = f
	gifts[d.id] = b
end
local given = text({ Text = "", Size = O(DW - 32, 20), Position = O(16, 194), FontFace = S.BOLD, TextSize = 13, TextColor3 = C.dim, Parent = dbody })
Kit.page(dwin, DW, DH, 40, { onClose = function() UI.close() end })

local function paintGifts()
	if not dwin.Visible or not UI.profile then return end
	local safe = UI.profile.Saving or STUDIO
	for _, d in K.gifts do -- only ever at the price written over the button
		local ready = price[d.id] == d.robux
		gifts[d.id].Text = ready and "GIVE" or d.product and "..." or "NOT YET"
		S.enable(gifts[d.id], safe and ready)
	end
	given.Text = safe and "YOU HAVE SPENT " .. commas(UI.profile.Spent or 0) .. " ROBUX HERE, ALL TOLD." or "NOTHING IS BEING SAVED RIGHT NOW. COME BACK A LITTLE LATER."
end
function Shop.openDonate()
	if UI.fighting() or not (K.giving() or STUDIO and workspace:GetAttribute("TestShop") == true) then return end
	UI.present(dwin)
	paintGifts()
	for _, d in K.gifts do
		if d.product and not price[d.id] then task.spawn(function()
			local ok, info = pcall(Market.GetProductInfoAsync, Market, d.product, Enum.InfoType.Product)
			if ok and info.IsForSale then price[d.id] = info.PriceInRobux paintGifts() end
		end) end
	end
end
Net.FX.OnClientEvent:Connect(function(kind) if kind == "opendonate" then Shop.openDonate() end end)

------------------------------------------------------------------ the board of spenders in the lobby: asked for by whoever is near enough to read it
task.spawn(function()
	local part
	for _ = 1, 60 do part = workspace:FindFirstChild("SpenderBoard", true) if part then break end task.wait(1) end
	if not part then return end
	local g = new("SurfaceGui", { Name = "Screen", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60, LightInfluence = 0, Parent = part }) -- 384 by 424
	local bar = new("Frame", { Size = U2(1, 0, 0, 52), BackgroundColor3 = C.gold, BorderSizePixel = 0, Parent = g })
	text({ Text = Social.spent.name, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextSize = 40, TextColor3 = C.ink, Parent = bar })
	local lines = {}
	for i = 1, 8 do
		local f = new("Frame", { Size = O(368, 38), Position = O(8, 60 + (i - 1) * 41), BackgroundColor3 = i % 2 == 0 and hex("1D1A2C") or S.P.dusk, BorderSizePixel = 0, Parent = g })
		local medal = ({ "F2C84B", "C8CED8", "C98A4A" })[i]
		lines[i] = { n = text({ Text = tostring(i), Size = O(36, 38), Position = O(4, 0), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextSize = 26, TextColor3 = medal and hex(medal) or C.white, Parent = f }),
			name = text({ Text = "", Size = O(212, 38), Position = O(44, 0), FontFace = S.BOLD, TextSize = 19, TextColor3 = C.white, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }),
			v = text({ Text = "", Size = O(100, 38), Position = O(260, 0), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.COMIC, TextSize = 26, TextColor3 = C.gold, Parent = f }) }
	end
	local foot = text({ Text = "", Size = O(368, 28), Position = O(8, 392), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 14, TextColor3 = S.P.paper, Parent = g })
	while part.Parent do
		local shown = false
		if (workspace.CurrentCamera.CFrame.Position - part.Position).Magnitude < 110 and UI.profile and not me:GetAttribute("Run") then
			local ok, d = UI.request("board", "spent")
			if ok then
				shown = true
				for i, l in lines do
					local e = d.rows[i]
					l.name.Text, l.v.Text = e and e.name or "", e and commas(e.value) or ""
					l.n.TextTransparency = e and 0 or 0.7
					l.name.TextColor3 = e and e.id == me.UserId and S.P.green or C.white
				end
				foot.Text = #d.rows == 0 and "NOBODY YET" or d.live and "ROBUX SPENT HERE · NEW EVERY MINUTE" or "ROBUX SPENT · THIS SERVER ONLY"
			end
		end
		task.wait(shown and 20 or 3)
	end
end)

local function paintGrist()
	if not gwin.Visible or not UI.profile then return end
	have.Text = commas(UI.profile.Grist)
	local safe = UI.profile.Saving or STUDIO -- nobody pays for what can't be kept
	for _, d in K.packs do
		packs[d.id].Text = not d.product and "NOT ON SALE" or price[d.id] and price[d.id] .. " ROBUX" or "..."
		S.enable(packs[d.id], safe and price[d.id] ~= nil)
	end
	small.Text = safe and "It is the same grist, only sooner. It never buys a God Tier or anything that has to be earned first, and strifes ignore upgrades."
		or "Your progress isn't being saved right now, so nothing can be bought. Come back a little later."
end
function Shop.selling() return K.packing() or STUDIO and workspace:GetAttribute("TestShop") == true end
function Shop.openGrist()
	if UI.fighting() then return end
	if gwin.Visible then return UI.close() end
	shelf.Visible = Shop.selling()
	gwin.Size = O(GW, TOP + 28 + (shelf.Visible and PACKS or 0))
	UI.present(gwin)
	paintGrist()
	for _, d in K.packs do
		if d.product and not price[d.id] then task.spawn(function()
			local ok, info = pcall(Market.GetProductInfoAsync, Market, d.product, Enum.InfoType.Product)
			if ok and info.IsForSale then price[d.id] = info.PriceInRobux paintGrist() end
		end) end
	end
end
UI.openGrist = Shop.openGrist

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
function UI.setProfile(p) was(p) paint() paintGrist() paintGifts() end

return Shop
