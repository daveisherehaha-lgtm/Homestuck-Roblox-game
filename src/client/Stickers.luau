--[[ Stickers on this side (shared/Stickers has the list and the rules, server/Stickers decides): the collection's window, the four to hand, and the ones
that pop up beside people's heads. Nothing here draws a sticker: Cardwork.sticker shows the artists' picture.
To hand: one key (or the left stick pressed in, or the button over the abilities on a touch screen) brings up the four for a few seconds, and 1 to 4, the
d-pad or a tap uses one. It never stops the fight: you can walk, hit and dodge with it open. ]]

local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local K = require(Shared.Stickers)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local FX = require(script.Parent.FX)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local Cardwork = require(script.Parent.Cardwork)
local Trollian = require(script.Parent.Trollian)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, RIGHT, TOP = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right, Enum.TextYAlignment.Top
local U2, O, MID = UDim2.new, UDim2.fromOffset, Vector2.new(0.5, 0.5)
local W, H = 1000, 612
local Stickers = { blocked = function() return UI.menuOpen end } -- Main.client puts its own in
local paint

------------------------------------------------------------------ the collection
local gui = new("ScreenGui", { Name = "Stickers", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "STICKERS", P.green, function() UI.close() end)
window.Name, body.Name = "StickersWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("stickers", window)

if not K.live() then -- nothing is drawn yet, and nothing here pretends to be
	local f = new("Frame", { Name = "Waiting", Size = O(760, 300), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.46), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = body }, { S.border(nil, 4) })
	text({ Text = "AWAITING ARTWORK", Size = U2(1, 0, 0, 60), Position = O(0, 34), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 52, Parent = f })
	text({ Text = "Our artists are still drawing these. When the first ones are in, you'll find them on floors, in goals and at the end of long roads, stick them on your profile, and hold them up in the middle of a session.",
		Size = O(600, 90), Position = O(80, 112), TextXAlignment = CENTER, TextYAlignment = TOP, FontFace = S.CLEAN, TextSize = 19, TextWrapped = true, TextColor3 = C.dim, Parent = f })
	local b = S.button({ Name = "Back", Text = "BACK TO YOUR PROFILE", Size = O(280, 40), Position = O(240, 226), TextSize = 14 }, function() UI.openShowcase() end, "command")
	b.Parent = f
end

local sets, sel, tab = {}, nil, "all" -- the sets that have something in them, the one picked, and the page
for _, s in K.SETS do
	for _, d in K.LIST do if d.set == s.id then table.insert(sets, s) break end end
end
local L = new("Frame", { Name = "All", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = K.live(), Parent = body })
local count = text({ Text = "", Size = O(300, 30), Position = O(14, 8), FontFace = S.COMIC, TextSize = 26, Parent = L })
local track = new("Frame", { Size = O(330, 12), Position = O(296, 18), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = L }, { S.border() })
local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = track })
local tabs = {}
for i, s in { { id = "all", name = "ALL" }, table.unpack(sets) } do
	local b = S.button({ Name = "Set_" .. s.id, Text = s.name, Size = O(80, 28), Position = O(14 + (i - 1) * 88, 44), TextSize = 11 }, function() tab = s.id Audio.play("hover") paint() end)
	b.Parent = L
	tabs[s.id] = b
end
local grid = new("ScrollingFrame", { Name = "Grid", Size = O(616, 372), Position = O(12, 82), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = L }, { new("UIGridLayout", { CellSize = O(92, 112), CellPadding = O(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
local tiles = {}
for i, d in K.LIST do
	local b = S.button({ Name = "Sticker_" .. d.id, Text = "", LayoutOrder = i }, function() sel = d.id Audio.play("hover") paint() end)
	b.Parent = grid
	new("Frame", { Size = U2(1, 0, 0, 6), BackgroundColor3 = hex(K.RARE[d.rare].color), BorderSizePixel = 0, Parent = b })
	local art = Cardwork.sticker(b, d.id, { Size = O(76, 76), Position = O(8, 12) })
	tiles[d.id] = { b = b, art = art, q = text({ Text = "?", Size = O(76, 76), Position = O(8, 12), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 44, TextColor3 = C.dim, Parent = b }),
		name = text({ Text = "", Size = O(84, 16), Position = O(4, 92), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b }),
		mark = new("Frame", { Size = O(12, 12), Position = O(76, 12), Rotation = 45, BackgroundColor3 = C.danger, BorderSizePixel = 0, ZIndex = 3, Parent = b }, { S.border() }) }
end

-- the one picked
local card = new("Frame", { Name = "Picked", Size = O(340, 452), Position = O(644, 12), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = L }, { S.border(nil, 3) })
local back = new("Frame", { Name = "Back", Size = O(340, 216), BorderSizePixel = 0, ClipsDescendants = true, Parent = card })
for i = 0, 7 do new("Frame", { Name = "Ray", Size = O(700, 26), AnchorPoint = MID, Position = O(170, 108), Rotation = i * 22.5, BorderSizePixel = 0, Parent = back }) end
local hold = new("Frame", { Size = O(180, 180), AnchorPoint = MID, Position = O(170, 108), BackgroundTransparency = 1, Parent = back })
local pop = new("UIScale", { Parent = hold })
new("Frame", { Size = O(340, 3), Position = O(0, 216), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = card })
local nameL = text({ Text = "", Size = O(312, 32), Position = O(14, 224), FontFace = S.COMIC, TextSize = 28, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
local rareL = text({ Text = "", Size = O(312, 14), Position = O(14, 257), FontFace = S.BOLD, TextSize = SZ.caption, Parent = card })
local sayL = text({ Text = "", Size = O(312, 40), Position = O(14, 278), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = TOP, Parent = card })
local howL = text({ Text = "", Size = O(312, 30), Position = O(14, 322), FontFace = S.BOLD, TextSize = SZ.caption, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = card })
local msg = text({ Text = "", Size = O(312, 12), Position = O(14, 438), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
local function ask(what, id, spot)
	local ok, m = UI.request("sticker", what, id, spot)
	msg.Text, msg.TextColor3 = type(m) == "string" and m:upper() or "", ok and C.health or C.danger
	Audio.play(ok and "select" or "deny")
	return ok
end
local handB = S.button({ Name = "Hand", Text = "", Size = O(312, 34), Position = O(14, 356), TextSize = 13 }, function() if sel then ask("hand", sel) end end, "command")
handB.Parent = card
local stickB = S.button({ Name = "Stick", Text = "", Size = O(312, 34), Position = O(14, 402), TextSize = 13 }, function() if sel then ask("stick", sel) end end)
stickB.Parent = card

-- the four
text({ Text = "TO HAND IN A SESSION", Size = O(300, 14), Position = O(14, 468), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = L })
local four = {}
for i = 1, K.QUICK do
	local b = S.button({ Name = "Four" .. i, Text = "", Size = O(74, 74), Position = O(14 + (i - 1) * 84, 486) }, function() local id = K.quick(UI.profile)[i] if id then sel = id paint() end end)
	b.Parent = L
	four[i] = { b = b, n = text({ Text = tostring(i), Size = O(18, 18), Position = O(-4, -4), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 14, BackgroundTransparency = 0, BackgroundColor3 = C.ink, TextColor3 = C.white, ZIndex = 4, Parent = b }) }
end
local keyL = text({ Text = "", Size = O(270, 60), Position = O(360, 490), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = L })
S.button({ Name = "Profile", Text = "YOUR PROFILE", Size = O(340, 36), Position = O(644, 492), TextSize = 13 }, function() UI.openShowcase() end).Parent = L
local bigNow
local function put(f, id, props) -- the one picture a frame holds
	if f:GetAttribute("Has") == id then return end
	f:SetAttribute("Has", id)
	local old = f:FindFirstChild("Sticker")
	if old then old:Destroy() end
	if id then Cardwork.sticker(f, id, props) end
end
function paint()
	local p = UI.profile
	if not window.Visible or not p or not K.live() then return end
	local n = K.count(p)
	count.Text = n .. " OF " .. #K.LIST .. " COLLECTED"
	fill.Size = UDim2.fromScale(n / #K.LIST, 1)
	for id, b in tabs do
		local on = id == tab
		b.BackgroundColor3, b.TextColor3 = on and C.ink or C.paper, on and C.paper or C.ink
		b:SetAttribute("Base", b.BackgroundColor3:ToHex())
	end
	local quick, on = K.quick(p), K.shown(p)
	sel = sel or quick[1] or K.LIST[1].id
	for id, t in tiles do
		local d, has = K.list[id], K.has(p, id)
		t.b.Visible = (tab == "all" or d.set == tab) and (has or not d.hidden)
		t.art.Visible, t.q.Visible = has, not has
		t.name.Text, t.name.TextColor3 = has and d.name or "???", has and C.ink or C.dim
		t.b.BackgroundColor3 = has and C.white or C.page
		t.b:SetAttribute("Base", t.b.BackgroundColor3:ToHex())
		t.mark.Visible = table.find(quick, id) ~= nil
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = id == sel and 4 or 2, id == sel and C.danger or C.ink
	end
	local d, has = K.list[sel], K.has(p, sel)
	local r = K.RARE[d.rare]
	local col = hex(r.color)
	back.BackgroundColor3 = has and col or C.page
	for _, x in back:GetChildren() do if x.Name == "Ray" then x.BackgroundColor3 = back.BackgroundColor3:Lerp(C.white, 0.4) end end
	put(hold, has and sel or nil, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	if bigNow ~= sel then bigNow = sel pop.Scale = 0.7 S.tween(pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back) end
	nameL.Text = has and d.name or "???"
	rareL.Text, rareL.TextColor3 = r.name .. (d.over and " · ONLY WHILE IT LASTED" or ""), col:Lerp(C.ink, 0.45)
	sayL.Text = has and d.text or "Not yours yet."
	local have, need, how = K.toward(p, d)
	howL.Text = has and "YOURS SINCE " .. os.date("%d %b %Y", p.Stickers[sel]):upper() or have and string.format("%s %d OF %d", how:upper(), math.min(have, need), need) or "GIVEN OUT AT AN EVENT"
	S.setCommand(handB, table.find(quick, sel) and "PUT IT BACK" or "KEEP IT TO HAND")
	S.enable(handB, has)
	local placed = false
	for _, id in on do placed = placed or id == sel end
	stickB.Text, stickB.Active, stickB.TextColor3 = placed and "TAKE IT OFF YOUR PROFILE" or "STICK IT ON YOUR PROFILE", has, has and C.ink or C.dim
	for i, f in four do put(f.b, quick[i], { Size = O(62, 62), Position = O(6, 6) }) end
	keyL.Text = UserInputService.PreferredInput == Enum.PreferredInput.Touch and "In a session, tap STICKERS over your abilities, then the one you want."
		or string.format("Press %s wherever you are, then %s. You can go on fighting while they're up.", Settings.label("sticker"), UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and "a way on the d-pad" or "1 to 4")
end
function Stickers.open(id)
	if id and K.list[id] then sel, tab = id, "all" end
	msg.Text = ""
	UI.present(window)
	paint()
	Audio.play("select", 0.7)
end
UI.openStickers = Stickers.open

------------------------------------------------------------------ the four, in a session
local tray = new("Frame", { Name = "StickerTray", Size = O(352, 92), AnchorPoint = Vector2.new(0.5, 1), Position = U2(0.5, 0, 1, -142), BackgroundColor3 = P.void, BackgroundTransparency = 0.08, BorderSizePixel = 0, Visible = false, ZIndex = 4, Parent = UI.gui }, { S.border(P.paper, 3) })
Kit.bigger(tray, 1.7)
local cells = {}
local close, use
for i = 1, K.QUICK do
	local b = new("TextButton", { Name = "Cell" .. i, Text = "", AutoButtonColor = false, Size = O(76, 76), Position = O(10 + (i - 1) * 85, 8), BackgroundColor3 = P.dusk, BorderSizePixel = 0, ZIndex = 4, Parent = tray })
	b.Activated:Connect(function() use(i) end)
	cells[i] = { b = b, key = text({ Text = "", Size = O(24, 20), Position = O(-5, -6), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 15, BackgroundTransparency = 0, BackgroundColor3 = P.paper, TextColor3 = P.void, ZIndex = 7, Parent = b }) }
end
local KEYS = { { Enum.KeyCode.One, Enum.KeyCode.KeypadOne, Enum.KeyCode.DPadLeft }, { Enum.KeyCode.Two, Enum.KeyCode.KeypadTwo, Enum.KeyCode.DPadUp }, { Enum.KeyCode.Three, Enum.KeyCode.KeypadThree, Enum.KeyCode.DPadRight }, { Enum.KeyCode.Four, Enum.KeyCode.KeypadFour, Enum.KeyCode.DPadDown } }
local PADS = { "<", "^", ">", "v" }
local opened = 0
function close()
	opened += 1
	tray.Visible = false
	for i in KEYS do ContextActionService:UnbindAction("HS_StickerPick" .. i) end
end
function use(i)
	local id = K.quick(UI.profile)[i]
	close()
	if not id or Stickers.blocked() then return end
	local ok, m = UI.request("sticker", "use", id)
	if not ok and type(m) == "string" then UI.toast(m:upper(), "8D7CEB", true) end
end
function Stickers.up() return tray.Visible end
function Stickers.toggle() -- the key, the left stick or the button on a touch screen
	if tray.Visible then return close() end
	local p = UI.profile
	if not p then return end
	local quick = K.quick(p)
	if #quick == 0 then
		UI.toast(not K.live() and "STICKERS: STILL BEING DRAWN" or K.count(p) == 0 and "NO STICKERS YET" or "PUT SOME TO HAND IN YOUR PROFILE", "8D7CEB", true)
		return
	end
	opened += 1
	local mine = opened
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	for i, x in cells do
		put(x.b, quick[i], { Size = O(68, 68), Position = O(4, 4), ZIndex = 5 })
		x.b.Visible = quick[i] ~= nil
		x.key.Text, x.key.Visible = pad and PADS[i] or tostring(i), quick[i] ~= nil and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch
	end
	tray.Size = O(12 + #quick * 85, 92)
	tray.Visible = true
	tray.Rotation = -2
	S.tween(tray, 0.2, { Rotation = 0 }, Enum.EasingStyle.Back)
	Audio.play("hover")
	for i, keys in KEYS do -- over the boon cards' keys while it's up, and theirs again afterwards
		if quick[i] then
			ContextActionService:BindActionAtPriority("HS_StickerPick" .. i, function(_, state)
				if state == Enum.UserInputState.Begin then task.spawn(use, i) end
				return Enum.ContextActionResult.Sink
			end, false, 3000, table.unpack(keys))
		end
	end
	task.delay(4, function() if opened == mine then close() end end)
end
local thumb = S.button({ Name = "StickerButton", Text = "STICKERS", Size = O(92, 30), AnchorPoint = Vector2.new(0.5, 1), Position = U2(0.5, 0, 1, -146), TextSize = 11, Visible = false }, function() if not Stickers.blocked() then Stickers.toggle() end end)
thumb.Parent = UI.gui
Kit.bigger(thumb, 1.7)
local function fits() -- a touch screen has no key for it. Nobody who has none to hand gets a button for nothing
	thumb.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch and UI.profile ~= nil and #K.quick(UI.profile) > 0 and not tray.Visible and not UI.menuOpen
end
tray:GetPropertyChangedSignal("Visible"):Connect(fits)
Settings.onChange(fits)

------------------------------------------------------------------ popping up
local up = {} -- character -> what is over them now
local RATE = 14 -- the shake is drawn like the comic's, not smoothly
local function sticker(d)
	local head = d.char and d.char.Parent and d.char:FindFirstChild("Head")
	if not head or not K.list[d.id] or FX.inCinematic() then return end
	local mine = d.char == me.Character
	if not mine and Settings.values.stickers == false then return end
	if up[d.char] then up[d.char]() end
	local r = K.RARE[K.list[d.id].rare]
	local side = mine and 1 or (math.random() < 0.5 and 1 or -1) -- beside the head: over it is where a fight is read
	local size = d.small and 2.9 or 3.9
	local bb = new("BillboardGui", { Name = "StickerPop", Size = U2(size, 26, size, 26), StudsOffset = Vector3.new(side * (1.7 + size * 0.5), 1.5, 2), LightInfluence = 0, MaxDistance = K.HEAR, ClipsDescendants = false, ResetOnSpawn = false, Adornee = head, Parent = gui.Parent })
	local all = new("Frame", { Size = UDim2.fromScale(0.78, 0.78), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = bb })
	local scale = new("UIScale", { Scale = 0, Parent = all })
	for i = 0, 1 do -- a burst behind it, in the colour of what it is
		local b = new("Frame", { Size = UDim2.fromScale(0.94, 0.94), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Rotation = 22 + i * 45, BackgroundColor3 = hex(r.color), BorderSizePixel = 0, Parent = all })
		new("UIStroke", { Color = C.ink, Thickness = 2, LineJoinMode = Enum.LineJoinMode.Miter, Parent = b })
	end
	new("Frame", { Name = "Tail", Size = UDim2.fromScale(0.24, 0.24), AnchorPoint = MID, Position = UDim2.fromScale(side > 0 and 0.08 or 0.92, 0.9), Rotation = 45, BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 2, Parent = all }, { S.border() })
	local panel = new("Frame", { Name = "Panel", Size = UDim2.fromScale(0.92, 0.92), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 3, Parent = all }, { S.border(nil, 3) })
	Cardwork.sticker(panel, d.id, { Size = UDim2.fromScale(0.9, 0.9), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), ZIndex = 4 })
	local how, tilt, t0, gone = math.random(3), (math.random() - 0.5) * 18, os.clock(), false
	local conn
	local function over()
		if gone then return end
		gone = true
		conn:Disconnect()
		bb:Destroy()
		if up[d.char] == over then up[d.char] = nil end
	end
	up[d.char] = over
	local life = d.small and K.SHOW * 0.75 or K.SHOW
	local calm = not Settings.values.shake
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t >= life or not head:IsDescendantOf(workspace) then return over() end
		local k, out = math.min(1, t / 0.28), math.clamp((t - life + 0.18) / 0.18, 0, 1)
		local back = 1 + 2.7 * (k - 1) ^ 3 + 1.7 * (k - 1) ^ 2 -- past its size and home again
		scale.Scale = math.max(0, back) * (1 - out)
		local beat = math.floor(t * RATE)
		local shake = calm and 0 or (beat % 2 == 0 and 1 or -1) * math.max(0, 1 - t / 0.9) * 3
		all.Rotation = tilt + shake + (how == 2 and (1 - k) * -120 or 0) + out * 30
		all.Position = UDim2.fromScale(0.5, 0.5 - (how == 3 and (1 - k) * 0.9 or 0) - (calm and 0 or math.sin(t * 5) * 0.012))
	end)
	local far = (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude
	if far < 90 then Audio.play(d.small and "hover" or "ping", math.clamp(1 - far / 90, 0.15, 1) * 0.8, 0.9 + math.random() * 0.35, 2) end
end

Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "sticker" then sticker(d)
	elseif kind == "stickernew" and K.list[d.id] then
		Trollian.slip({ kind = "sticker", title = K.list[d.id].name, line = "A NEW STICKER", color = K.RARE[K.list[d.id].rare].color, dur = 4,
			art = function(parent, at, size, z) return Cardwork.sticker(parent, d.id, { Size = O(size, size), Position = at, ZIndex = z }) end })
	end
end)
do
	local set = UI.setProfile
	function UI.setProfile(p, ...) local out = set(p, ...) paint() fits() return out end
end
task.spawn(function() while true do task.wait(0.5) if tray.Visible and Stickers.blocked() then close() end fits() end end)

return Stickers
