--[[ The profile: the card (shared/Social), opened out. On the left, a page of a scrapbook with a photograph of their favourite character stuck in it: the
player's own avatar in that character's clothes, on a turning stand. On the right, whatever else they chose to show: title, badges, the highest floor,
mastery and three numbers. Your own can be rearranged from here; anybody's on this server can be looked at from Trollian.
Everything on it comes from the server's `card`, which leaves out what its owner hid. The stickers have their places round the photograph (SPOTS), and
nothing is drawn there until the artists have made some (shared/Stickers). ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Skins = require(Shared.Skins)
local M = require(Shared.Mastery)
local K = require(Shared.Social)
local Marks = require(Shared.Marks)
local Stick = require(Shared.Stickers)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Tag = require(script.Parent.OwnerTag)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Stand = require(script.Parent.Stand)
local Moves = require(script.Parent.Moves)
local Cardwork = require(script.Parent.Cardwork)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, RIGHT, TOP = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right, Enum.TextYAlignment.Top
local U2, O = UDim2.new, UDim2.fromOffset
local W, H = 1000, 612
local LW, LH = 424, 504 -- the scrapbook page
local RX, RW = 456, 528 -- and what is beside it
local Profile = {}

local gui = new("ScreenGui", { Name = "Profile", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "PROFILE", P.green, function() UI.close() end)
window.Name, body.Name = "ProfileWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("showcase", window)

local who, card, editing = me, nil, false -- whose it is, what the server says is on it, and whether it's being rearranged
local paint, fetch
local function first(id) return Characters.list[id].name:match("^%S+"):upper() end
local function ink(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- readable on paper
local msg = text({ Text = "", Size = O(300, 30), Position = O(RX + 228, 526), TextXAlignment = RIGHT, FontFace = S.BOLD, TextSize = 11, TextWrapped = true, Parent = body })
local function tell(ok, m) msg.Text, msg.TextColor3 = type(m) == "string" and m:upper() or "", ok and C.health or C.danger Audio.play(ok and "select" or "deny") end

------------------------------------------------------------------ the page on the left
local page = new("Frame", { Name = "Page", Size = O(LW, LH), Position = O(16, 12), BorderSizePixel = 0, ClipsDescendants = true, Parent = body }, { S.border(nil, 4) })
local paper = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = page })
local PX, PY, PW, PH = 78, 26, 268, 398 -- the photograph
new("Frame", { Size = O(PW, PH), Position = O(PX + 6, PY + 7), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 2, Parent = page })
local photo = new("Frame", { Name = "Photo", Size = O(PW, PH), Position = O(PX, PY), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 3, Parent = page }, { S.border(nil, 3) })
local stage = new("Frame", { Name = "Stage", Size = O(PW - 24, PH - 70), Position = O(12, 12), BorderSizePixel = 0, ClipsDescendants = true, Parent = photo }, { S.border() })
new("Frame", { Size = U2(1, 0, 0, 64), Position = U2(0, 0, 1, -64), BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = stage })
local sign = new("Frame", { Name = "Sign", Size = O(216, 216), AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, 12), BackgroundTransparency = 1, Parent = stage })
local bust = new("ImageLabel", { Name = "Bust", Size = O(PW - 24, PW - 24), Position = U2(0, 0, 1, -(PW - 24)), BackgroundTransparency = 1, Visible = false, ZIndex = 2, Parent = stage })
local stand = Stand.new({ parent = stage, alive = function() return window.Visible end })
local caption = text({ Text = "", Size = O(PW - 24, 32), Position = O(12, PH - 54), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 28, TextTruncate = Enum.TextTruncate.AtEnd, Parent = photo })
local wearing = text({ Text = "", Size = O(PW - 24, 14), Position = O(12, PH - 22), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = photo })
for _, t in { { PX - 26, PY - 2, -38 }, { PX + PW - 48, PY - 2, 38 } } do -- two bits of tape
	new("Frame", { Size = O(74, 20), Position = O(t[1], t[2]), Rotation = t[3], BackgroundColor3 = hex("F4E9B8"), BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 5, Parent = page }, { S.border(nil, 1) })
end
local bar = new("Frame", { Name = "Level", Size = O(PW + 60, 44), Position = O(PX - 30, PY + PH + 18), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 3, Parent = page }, { S.border() })
local barT = text({ Text = "", Size = O(PW + 40, 16), Position = O(10, 4), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.white, Parent = bar })
local pips = {}
for i = 1, M.MAX do pips[i] = new("Frame", { Size = O(28, 12), Position = O(10 + (i - 1) * 31, 25), BorderSizePixel = 0, Parent = bar }) end
-- where the stickers go: their middles, and how each is turned. Round the photograph and over its edges, never on a face
local SPOTS = { { 50, 118, -12 }, { 370, 96, 9 }, { 44, 250, 8 }, { 370, 236, -10 }, { 52, 384, -7 }, { 368, 378, 12 } }
local SPOT = 92 -- across
local stuck = new("Frame", { Name = "Stuck", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 6, Parent = page })
local stuckNow = ""

------------------------------------------------------------------ beside it: who it is, and what they show
local right = new("Frame", { Name = "Right", Size = O(RW + 6, 506), Position = O(RX, 10), BackgroundTransparency = 1, Parent = body })
local head = new("Frame", { Name = "Who", Size = O(RW, 92), Position = O(2, 2), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = right }, { S.border() })
local pic = new("ImageLabel", { Size = O(76, 76), Position = O(8, 8), BackgroundColor3 = C.paper, BorderSizePixel = 0, Parent = head }, { S.border(P.green, 2) })
local nameL = text({ Text = "", Size = O(RW - 240, 40), Position = O(98, 6), FontFace = S.COMIC, TextSize = 34, TextColor3 = C.white, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
local titleL = text({ Text = "", Size = O(RW - 112, 18), Position = O(98, 46), FontFace = S.BOLD, TextSize = 14, TextColor3 = P.green, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
local lineL = text({ Text = "", Size = O(RW - 112, 16), Position = O(98, 67), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.page, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
local rungL = text({ Text = "", Size = O(130, 40), Position = O(RW - 142, 6), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 26, TextColor3 = P.gold, Parent = head })
local shown = new("Frame", { Name = "Shown", Size = O(RW + 6, 404), Position = O(0, 104), BackgroundTransparency = 1, Parent = right },
	{ new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) }) })
local parts = {}
local function part(id, h, order, title, color)
	local f = new("Frame", { Name = id, Size = O(RW, h), LayoutOrder = order, BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = shown }, { S.border() })
	local tab = new("Frame", { Size = U2(0, 26, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0, Parent = f })
	text({ Text = title, Size = O(h, 26), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -90, TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 16, TextColor3 = S.onColor(color), Parent = tab })
	new("Frame", { Size = U2(0, 2, 1, 0), Position = O(26, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = f })
	parts[id] = f
	return f
end
local badgesF = part("badges", 84, 1, "BADGES", C.sylladex)
local tokens = new("Frame", { Size = O(220, 72), Position = O(38, 6), BackgroundTransparency = 1, Parent = badgesF })
local badgeN = text({ Text = "", Size = O(240, 34), Position = O(RW - 254, 12), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 30, Parent = badgesF })
local badgeL = text({ Text = "", Size = O(248, 30), Position = O(RW - 262, 46), TextXAlignment = RIGHT, TextYAlignment = TOP, FontFace = S.BOLD, TextSize = SZ.caption, TextWrapped = true, TextColor3 = C.dim, Parent = badgesF })

local bestF = part("best", 108, 2, "HIGHEST", C.gold)
local function rung(x, w, title) -- one of the two ladders: what was finished in big letters, how far they got under it
	text({ Text = title, Size = O(w, 14), Position = O(x, 8), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = bestF })
	return { big = text({ Text = "", Size = O(w, 46), Position = O(x, 22), FontFace = S.COMIC, TextSize = 42, Parent = bestF }),
		done = text({ Text = "", Size = O(w, 14), Position = O(x, 68), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.health, Parent = bestF }),
		far = text({ Text = "", Size = O(w, 14), Position = O(x, 84), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = bestF }) }
end
local rooms, depths = rung(40, 230, "PVBOTS"), rung(288, 230, "SESSIONS")
new("Frame", { Size = U2(0, 2, 1, -20), Position = O(276, 10), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = bestF })

local mastF = part("mastery", 108, 3, "MASTERY", C.sburb)
local mastN = text({ Text = "", Size = O(120, 46), Position = O(40, 16), FontFace = S.COMIC, TextSize = 42, Parent = mastF })
local mastL = text({ Text = "", Size = O(124, 30), Position = O(40, 64), FontFace = S.BOLD, TextSize = SZ.caption, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = mastF })
local tops = {}
for i = 1, 3 do
	local f = new("Frame", { Size = O(342, 26), Position = O(174, 9 + (i - 1) * 31), BackgroundTransparency = 1, Parent = mastF })
	local t = { f = f, sign = new("Frame", { Size = O(26, 26), BorderSizePixel = 0, Parent = f }, { S.border(), new("Frame", { Name = "In", Size = UDim2.fromScale(0.76, 0.76), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }) }),
		name = text({ Text = "", Size = O(100, 26), Position = O(36, 0), FontFace = S.COMIC, TextSize = 19, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }), pip = {} }
	for n = 1, M.MAX do t.pip[n] = new("Frame", { Size = O(16, 16), Position = O(142 + (n - 1) * 20, 5), BorderSizePixel = 0, Parent = f }) end
	tops[i] = t
end

local numF = new("Frame", { Name = "numbers", Size = O(RW, 64), LayoutOrder = 4, BackgroundTransparency = 1, Parent = shown })
parts.numbers = numF
local nums = {}
for i = 1, K.NUMS do
	local f = new("Frame", { Size = O(168, 64), Position = O((i - 1) * 180, 0), BackgroundColor3 = i == 2 and C.white or C.paper, BorderSizePixel = 0, Parent = numF }, { S.border() })
	nums[i] = { f = f, name = text({ Text = "", Size = U2(1, -20, 0, 14), Position = O(10, 6), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = f }),
		n = text({ Text = "", Size = U2(1, -20, 0, 38), Position = O(10, 20), FontFace = S.COMIC, TextSize = 34, Parent = f }) }
end
local bare = text({ Text = "", Size = O(RW, 80), LayoutOrder = 9, TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 22, TextColor3 = C.dim, TextWrapped = true, Visible = false, Parent = shown })

------------------------------------------------------------------ rearranging it
local edit = new("Frame", { Name = "Edit", Size = O(RW + 6, 506), Position = O(RX, 10), BackgroundTransparency = 1, Visible = false, Parent = body })
local function label(y, s) return text({ Text = s, Size = O(RW, 14), Position = O(2, y), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = edit }) end
local function face(what, id)
	local ok, m = UI.request("face", what, id)
	tell(ok, m)
	if ok then fetch() end
end
label(0, "WHAT OTHER PEOPLE SEE. PRESS ONE TO HIDE IT OR BRING IT BACK")
local switch = {}
for i, x in K.SECTIONS do
	local c, r = (i - 1) % 2, (i - 1) // 2
	local b = S.button({ Name = "Show_" .. x.id, Text = "", Size = O(260, 40), Position = O(2 + c * 268, 18 + r * 46) }, function() face("hide", x.id) end)
	b.Parent = edit
	switch[x.id] = { b = b, name = text({ Text = x.name, Size = O(196, 18), Position = O(10, 3), FontFace = S.COMIC, TextSize = 16, Parent = b }),
		note = text({ Text = x.note, Size = O(196, 15), Position = O(10, 21), FontFace = S.CLEAN, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = C.dim, Parent = b }),
		tag = text({ Text = "", Size = O(46, 20), Position = O(208, 10), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, BackgroundTransparency = 0, Parent = b }) }
end
local favL = label(210, "")
local favs = {}
for i, id in Characters.order do
	local ch = Characters.list[id]
	local b = S.button({ Name = "Fav_" .. id, Text = ch.initials, Size = O(38, 38), Position = O(2 + (i - 1) % 12 * 44.4, 228 + (i - 1) // 12 * 44), TextSize = 16, FontFace = S.HEAVY }, function() face("fav", id) end)
	b.Parent = edit
	new("Frame", { Size = U2(1, 0, 0, 5), Position = U2(0, 0, 1, -5), BackgroundColor3 = hex(ch.color), BorderSizePixel = 0, Parent = b })
	b.MouseEnter:Connect(function() favL.Text = ch.name:upper() end)
	b.MouseLeave:Connect(function() if favL.Text == ch.name:upper() then favL.Text = "YOUR FAVOURITE, OUT OF THE CHARACTERS YOU HAVE" end end)
	favs[id] = b
end
favL.Text = "YOUR FAVOURITE, OUT OF THE CHARACTERS YOU HAVE"
label(364, "THREE NUMBERS")
local stats = {}
for i, s in K.STATS do
	local b = S.button({ Name = "Num_" .. s[3], Text = s[1], Size = O(126, 28), Position = O(2 + (i - 1) % 4 * 134, 382 + (i - 1) // 4 * 34), TextSize = 10 }, function() face("num", s[3]) end)
	b.Parent = edit
	stats[s[3]] = b
end
label(488, Stick.live() and "STICKERS ARE PUT ON, UP TO SIX OF THEM, FROM THEIR OWN WINDOW" or "STICKERS: WAITING FOR THEIR ARTWORK")

------------------------------------------------------------------ along the bottom
local function foot(id, x, w, words, fn, kind)
	local b = S.button({ Name = id, Text = words, Size = O(w, 34), Position = O(x, 526), TextSize = 13 }, fn, kind)
	b.Parent = body
	return b
end
local change = foot("Change", RX + 2, 220, "", function() editing = not editing msg.Text = "" Audio.play("hover") paint() end, "command")
local own = { foot("Background", 14, 104, "BACKGROUND", function() UI.openTrollian("card") end), foot("Badges", 124, 84, "BADGES", function() UI.openTrollian("badges") end),
	foot("Stickers", 214, 108, "STICKERS", function() UI.openStickers() end), foot("Numbers", 328, 114, "INVENTORY", function() UI.open("profile", "items") end) }
local back = foot("Back", 14, 220, "BACK TO TROLLIAN", function() UI.openTrollian("here") end)

------------------------------------------------------------------ writing it all in
local function row(list, on, off, n) for i, p in list do p.BackgroundColor3 = i <= n and on or off end end
local drawn
local function lit(b, on, can)
	local col = on and C.ink or can == false and C.page or C.paper
	b.BackgroundColor3, b.TextColor3 = col, on and C.paper or can == false and C.dim or C.ink
	b:SetAttribute("Base", col:ToHex())
end
function paint()
	local mine, p = who == me, UI.profile
	if not window.Visible then return end
	editing = editing and mine
	right.Visible, edit.Visible = not editing, editing
	S.setCommand(change, editing and "DONE" or "MAKE IT YOURS")
	change.Visible, back.Visible = mine, not mine
	for _, b in own do b.Visible = mine end
	local d = card
	nameL.Text, pic.Image = who.DisplayName:upper(), "rbxthumb://type=AvatarHeadShot&w=150&h=150&id=" .. math.max(who.UserId, 1)
	Tag.mark(nameL, who)
	page.Visible = d ~= nil
	shown.Visible = d ~= nil
	if not d then titleL.Text, lineL.Text, rungL.Text = "", "FETCHING IT...", "" return end
	local hide = mine and not editing and d.hide or {} -- your own page is drawn as everybody else gets it
	local fav = not hide.fav and d.fav or nil
	-- the page
	local b = K.back[d.back] or K.back.plain
	if drawn ~= b then
		drawn = b
		paper:ClearAllChildren()
		page.BackgroundColor3 = hex(b.color)
		Cardwork.page(paper, b, LW, LH)
	end
	local c = fav and Characters.list[fav.who]
	local col = hex(c and c.color or "626262")
	local skin = fav and not hide.skin and fav.skin or nil
	stage.BackgroundColor3 = col:Lerp(C.ink, 0.35)
	Marks.show(sign, c and fav.who or nil, 0.09, stage.BackgroundColor3:Lerp(S.onColor(stage.BackgroundColor3), 0.22))
	bust.Visible = c == nil
	stand.view.Visible, stand.note.Visible = c ~= nil, c ~= nil
	if c then
		stand.show(fav.who, skin, not mine and who.UserId or nil, fav.look)
		caption.Text, caption.TextColor3 = c.name:upper(), ink(col)
		wearing.Text = skin and Skins.list[skin].name:upper() or c.classpect:upper()
	else
		stand.clear()
		bust.Image = "rbxthumb://type=AvatarBust&w=420&h=420&id=" .. math.max(who.UserId, 1)
		caption.Text, caption.TextColor3, wearing.Text = who.DisplayName:upper(), C.ink, "HERE IN PERSON"
	end
	local lv = c and not hide.mastery and fav.level or nil
	bar.Visible = lv ~= nil
	if lv then
		barT.Text = lv >= M.MAX and "MASTERED" or "MASTERY · LEVEL " .. lv .. " OF " .. M.MAX
		barT.TextColor3 = lv >= M.MAX and P.gold or C.white
		row(pips, lv >= M.MAX and P.gold or col:Lerp(C.white, 0.35), hex("2C2838"), lv)
	end
	-- who they are
	titleL.Text = d.title and not hide.title and "\"" .. d.title:upper() .. "\"" or "@" .. d.user:upper()
	lineL.Text = "PLAYING " .. d.handle .. (d.form == "GT" and ", GOD TIER" or "")
	rungL.Text = "RUNG " .. d.rung
	-- what they show
	badgesF.Visible = d.badges ~= nil and not hide.badges
	if badgesF.Visible then
		tokens:ClearAllChildren()
		for i, id in d.pins do Cardwork.token(tokens, id, 68, O((i - 1) * 74, 2), 2) end
		badgeN.Text = string.format("%d OF %d", d.badges, #K.badges)
		local names = {}
		for i, id in d.pins do names[i] = K.badge[id].name end
		badgeL.Text = #names > 0 and table.concat(names, " · ") or mine and "NONE PINNED YET. BADGES ARE PUT ON IN TROLLIAN" or "NONE PINNED"
	end
	bestF.Visible = d.best ~= nil and not hide.best
	if bestF.Visible then
		local x = d.best
		rooms.big.Text = x.room > 0 and "ROOM " .. x.room or "-"
		rooms.done.Text = x.room > 0 and "HIGHEST CLEARED" or "NO ROOM CLEARED YET"
		rooms.far.Text = x.reached > x.room and "HIGHEST REACHED: ROOM " .. x.reached or ""
		local floors = x.won and x.of or math.max(x.floor - 1, 0) -- the floors behind them: the one they stood on wasn't finished
		depths.big.Text = x.depth > 0 and "DEPTH " .. x.depth or "-"
		depths.done.Text = x.depth == 0 and "NO SESSION YET" or x.won and "WON, ALL " .. x.of .. " FLOORS" or string.format("%d OF %d FLOORS CLEARED", floors, x.of)
		depths.far.Text = x.depth > 0 and not x.won and string.format("HIGHEST REACHED: FLOOR %d", x.floor) or ""
		rooms.done.TextColor3 = x.room > 0 and C.health or C.dim
		depths.done.TextColor3 = x.won and C.health or C.dim
	end
	mastF.Visible = d.mastery ~= nil and not hide.mastery
	if mastF.Visible then
		mastN.Text, mastL.Text = d.mastery.total .. "/" .. #Characters.order, "MASTERED\n" .. d.mastery.levels .. " LEVELS"
		for i, t in tops do
			local x = d.mastery.top[i]
			t.f.Visible = x ~= nil or i == 1
			if not x then t.sign.BackgroundColor3, t.name.Text = C.page, "NOBODY YET" Marks.show(t.sign.In) row(t.pip, C.page, C.page, 0) continue end
			local k = hex(Characters.list[x.who].color)
			t.sign.BackgroundColor3 = k
			Marks.show(t.sign.In, x.who, 0.11, S.onColor(k))
			t.name.Text = first(x.who)
			row(t.pip, x.level >= M.MAX and C.gold or k, C.page, x.level)
		end
	end
	numF.Visible = d.nums ~= nil and #d.nums > 0 and not hide.numbers
	for i, n in nums do
		local x = d.nums and d.nums[i]
		n.f.Visible = x ~= nil
		if x then n.name.Text, n.n.Text = x[1], tostring(x[2]) end
	end
	bare.Visible = not (badgesF.Visible or bestF.Visible or mastF.Visible or numF.Visible)
	bare.Text = mine and "YOU'RE KEEPING THE REST TO YOURSELF" or "THEY'RE KEEPING THE REST TO THEMSELVES"
	if editing and p then
		for id, x in switch do
			local on = not d.hide[id]
			x.tag.Text, x.tag.BackgroundColor3, x.tag.TextColor3 = on and "SHOWN" or "HIDDEN", on and P.green or C.page, on and C.ink or C.dim
		end
		for id, f in favs do lit(f, d.fav ~= nil and d.fav.who == id, p.Owned[id .. "_O"] ~= nil) f.UIStroke.Color = d.fav and d.fav.who == id and C.danger or C.ink end
		local on = K.face(p).nums
		for id, f in stats do lit(f, table.find(on, id) ~= nil) end
	end
	-- stickers, stuck on round the photograph
	local on, key = not hide.stickers and d.stickers or {}, ""
	for i in SPOTS do key ..= (on[tostring(i)] or "") .. "," end
	if key ~= stuckNow then
		stuckNow = key
		stuck:ClearAllChildren()
		for i, at in SPOTS do
			local id = on[tostring(i)]
			if id and Stick.list[id] then Cardwork.sticker(stuck, id, { Size = O(SPOT, SPOT), AnchorPoint = Vector2.new(0.5, 0.5), Position = O(at[1], at[2]), Rotation = at[3], ZIndex = 6 }) end
		end
	end
end
local turn = 0
function fetch()
	turn += 1
	local mine, pl = turn, who
	task.spawn(function()
		local ok, d
		for try = 1, 4 do
			ok, d = UI.request("card", pl.UserId)
			if ok or turn ~= mine then break end
			task.wait(0.2 * try)
		end
		if turn ~= mine then return end
		if ok then
			local new_ = card == nil
			card = d
			paint()
			if new_ and d.fav and (d.fav.level or 0) >= 4 then -- somebody who knows them that well comes in with their move
				for _ = 1, 40 do if stand.ready() or turn ~= mine then break end task.wait(0.1) end
				if turn == mine and window.Visible and stand.ready() then stand.play("m_" .. d.fav.who, Moves.dur[d.fav.who]) end
			end
		elseif not pl.Parent then
			tell(false, "They've left.")
		end
	end)
end
Profile.fetch = function() if window.Visible then fetch() end end

function Profile.open(pl, change_)
	who, card, editing = pl or me, nil, change_ == true
	msg.Text = ""
	UI.present(window)
	paint()
	fetch()
	Audio.play("select", 0.7)
	page.Position = O(-30, 12)
	S.tween(page, 0.3, { Position = O(16, 12) })
	right.Position = O(RX + 40, 10)
	S.tween(right, 0.35, { Position = O(RX, 10) })
end
UI.openShowcase = Profile.open
do
	local set = UI.setProfile
	local soon = false
	function UI.setProfile(p, ...)
		local out = set(p, ...)
		if window.Visible and who == me and card and not soon then soon = true task.delay(0.5, function() soon = false Profile.fetch() end) end
		return out
	end
	Players.PlayerRemoving:Connect(function(pl) if pl == who and window.Visible then UI.close() end if pl == who then who = me end end)
end

return Profile
