--[[ The mastery window (shared/Mastery): all 36 down the left, the one picked in the middle with their five challenges, the outfit at the end of it on a
turning stand, and the ten things their levels give along the bottom, to put on from there. Anybody's can be looked at, had or not.
With it: the slip for a new level, and what happens when somebody has got to the end (the page in a session, the unlocking after it).
Opened from the characters window, from the wardrobe's MASTERED page and from the slip. The server (server/Mastery) decides everything. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local K = require(Shared.Mastery)
local Marks = require(Shared.Marks)
local Skins = require(Shared.Skins)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Stand = require(script.Parent.Stand)
local Strife = require(script.Parent.Strife)
local Moves = require(script.Parent.Moves)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, RIGHT, TOP = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right, Enum.TextYAlignment.Top
local U2, O = UDim2.new, UDim2.fromOffset
local W, H = 1000, 612
local MID, WIDE, SIDE = 352, 352, 268 -- the middle column, and the stand at the right
local Mastery = {}

local gui = new("ScreenGui", { Name = "Mastery", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "CHARACTER MASTERY", C.gold, function() UI.close() end)
window.Name, body.Name = "MasteryWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("mastery", window)

local function ink(c) c = hex(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- readable on paper
local function first(who) return Characters.list[who].name:match("^%S+"):upper() end
local function ready(p) return p and p.Owned and p.Stats end
local sel, prize = "john", K.MAX -- who, and which of the ten
local paint, msg
local function tell(ok, m) msg.Text, msg.TextColor3 = (m or ""):upper(), ok and C.health or C.danger Audio.play(ok and "select" or "deny") end

------------------------------------------------------------------ left: everybody
local tally = text({ Text = "", Size = O(320, 18), Position = O(14, 10), FontFace = S.BOLD, TextSize = 12, Parent = body })
local tiles = {}
for i, id in Characters.order do
	local c = Characters.list[id]
	local b = S.button({ Name = id, Text = "", Size = O(50, 62), Position = O(14 + (i - 1) % 6 * 54, 34 + (i - 1) // 6 * 68) }, function() Audio.play("hover") Mastery.look(id) end)
	b.Parent = body
	tiles[id] = { b = b,
		ini = text({ Text = c.initials, Size = U2(1, 0, 0, 28), Position = O(0, 2), TextXAlignment = CENTER, FontFace = S.HEAVY, TextSize = 22, Parent = b }),
		name = text({ Text = first(id), Size = U2(1, 0, 0, 12), Position = O(0, 29), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, Parent = b }),
		at = text({ Text = "", Size = U2(1, 0, 0, 12), Position = O(0, 41), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, Parent = b }),
		fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.gold, BorderSizePixel = 0,
			Parent = new("Frame", { Size = U2(1, 0, 0, 7), Position = U2(0, 0, 1, -7), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = b }) }) }
end
text({ Text = "Play as somebody and they get better at it: foes, floors, bosses, strifes, and most of all their five challenges. The tenth level needs all five. None of it makes anybody stronger.",
	Size = O(322, 74), Position = O(14, 446), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextColor3 = C.dim, TextYAlignment = TOP, Parent = body })
local finish = S.button({ Name = "Finish", Text = "", Size = O(320, 32), Position = O(14, 528), TextSize = 12 }, function()
	tell(UI.request("finish", UI.profile.Finish == false))
	msg.Text = ""
	paint()
end)
finish.Parent = body

------------------------------------------------------------------ the middle: how far, and what is left to do
local mid = new("Frame", { Name = "Middle", Size = O(WIDE, 380), Position = O(MID, 8), BackgroundTransparency = 1, Parent = body })
local name = text({ Text = "", Size = O(WIDE - 110, 32), FontFace = S.COMIC, TextSize = 28, TextTruncate = Enum.TextTruncate.AtEnd, Parent = mid })
local under = text({ Text = "", Size = O(WIDE, 14), Position = O(0, 33), FontFace = S.BOLD, TextSize = SZ.caption, TextTruncate = Enum.TextTruncate.AtEnd, Parent = mid })
local level = text({ Text = "", Size = O(108, 32), Position = O(WIDE - 108, 0), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 28, Parent = mid })
local pips = {}
for i = 1, K.MAX do
	local f = new("Frame", { Size = O(32, 16), Position = O((i - 1) * 35.4, 54), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = mid }, { S.border() })
	pips[i] = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.gold, BorderSizePixel = 0, Parent = f })
end
local toGo = text({ Text = "", Size = O(WIDE, 14), Position = O(0, 76), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = mid })
local five = {}
for i = 1, 5 do
	local f = new("Frame", { Name = "Challenge" .. i, Size = O(WIDE - 2, 48), Position = O(1, 98 + (i - 1) * 55), BackgroundColor3 = C.white, BorderSizePixel = 0, ClipsDescendants = false, Parent = mid }, { S.border() })
	local bar = new("Frame", { Size = U2(1, 0, 0, 6), Position = U2(0, 0, 1, -6), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = f })
	five[i] = { f = f,
		tick = text({ Text = "", Size = O(34, 42), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 24, BackgroundTransparency = 0, Parent = f }),
		say = text({ Text = "", Size = O(WIDE - 112, 40), Position = O(42, 1), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, Parent = f }),
		n = text({ Text = "", Size = O(62, 40), Position = O(WIDE - 70, 1), TextXAlignment = RIGHT, FontFace = S.BOLD, TextSize = 12, Parent = f }),
		fill = new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = bar }) }
end

------------------------------------------------------------------ right: the outfit at the end of it
local X = W - SIDE - 14
local side = new("Frame", { Name = "Outfit", Size = O(SIDE, 380), Position = O(X, 8), BackgroundTransparency = 1, Parent = body })
local stage = new("Frame", { Name = "Stage", Size = O(SIDE - 4, 292), Position = O(2, 3), BackgroundColor3 = C.ink, BorderSizePixel = 0, ClipsDescendants = true, Parent = side }, { S.border() })
local ground = new("Frame", { Size = U2(1, 0, 0, 58), Position = U2(0, 0, 1, -58), BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = stage })
local sign = new("Frame", { Name = "Sign", Size = O(200, 200), AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, 14), BackgroundTransparency = 1, Parent = stage })
local stand = Stand.new({ parent = stage, alive = function() return window.Visible end })
local stamp = text({ Name = "Stamp", Text = "LOCKED", Size = O(150, 44), AnchorPoint = Vector2.new(0.5, 0.5), Position = U2(0.5, 0, 0, 218), Rotation = -9, TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 34, TextColor3 = C.white,
	BackgroundTransparency = 0, BackgroundColor3 = C.danger, ZIndex = 5, Parent = stage })
S.border(C.ink, 3).Parent = stamp
local wears = text({ Text = "", Size = O(SIDE - 4, 24), Position = O(2, 302), FontFace = S.COMIC, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, Parent = side })
local note = text({ Text = "", Size = O(SIDE - 4, 54), Position = O(2, 327), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, Parent = side })

------------------------------------------------------------------ along the bottom: the ten, and the one picked
local LABEL = { mark = "MARK", grist = "GRIST", title = "TITLE", move = "MOVE", plate = "PLATE", victory = "VICTORY", finish = "FINISHER", back = "CARD", skin = "OUTFIT" }
local cells = {}
for i, r in K.REWARDS do
	local last = i == K.MAX
	local b = S.button({ Name = "Reward" .. i, Text = "", Size = O(last and 79 or 57, 66), Position = O(MID + (i - 1) * 61, 396) }, function() prize = i msg.Text = "" Audio.play("hover") paint() end)
	b.Parent = body
	cells[i] = { b = b,
		n = text({ Text = i, Size = U2(1, 0, 0, 40), Position = O(0, 4), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = last and 36 or 30, Parent = b }),
		name = text({ Text = LABEL[r.id], Size = U2(1, 0, 0, 14), Position = U2(0, 0, 1, -19), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, Parent = b }) }
end
local card = new("Frame", { Name = "Reward", Size = O(626, 84), Position = O(MID + 1, 474), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = body }, { S.border() })
local rName = text({ Text = "", Size = O(420, 24), Position = O(12, 8), FontFace = S.COMIC, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
local rText = text({ Text = "", Size = O(420, 40), Position = O(12, 34), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = TOP, Parent = card })
local go
local function play() stand.play("m_" .. sel, Moves.dur[sel]) end
local ACT = { -- what the button under each does. (p: the save, has: is it theirs) -> its words, whether it can be pressed, what it does
	mark = function(_, has) return has and "IT'S ON YOUR NAME" or nil end,
	grist = function(_, has) return has and "PAID" or nil end,
	title = function(p, has) local key = K.TITLE .. sel return has and (p.Title == key and "TAKE IT OFF" or "WEAR IT"), true, function() tell(UI.request("title", p.Title ~= key and key)) end end,
	move = function() return "SEE IT", true, play end,
	victory = function() return "SEE IT", true, play end,
	plate = function(p, has) local key = K.TITLE .. sel return has and (p.Plate == key and "TAKE IT OFF" or "WEAR IT"), true, function() tell(UI.request("plate", key)) end end,
	finish = function(p, has) return has and (p.Finish == false and "TURN THEM ON" or "TURN THEM OFF"), true, function() tell(UI.request("finish", p.Finish == false)) end end,
	back = function(p, has) local key = K.TITLE .. sel local on = p.Face and p.Face.back == key return has and (on and "TAKE IT OFF" or "USE IT"), true, function() tell(UI.request("face", "back", on and "plain" or key)) end end,
	skin = function(p, has) local key = sel .. "_mastery" local on = p.Wear[sel] == key return has and (on and "TAKE IT OFF" or "WEAR IT"), true, function() tell(UI.request("dress", sel, not on and key or nil)) end end,
}
go = S.button({ Name = "Go", Text = "", Size = O(168, 40), Position = O(446, 12), TextSize = 14 }, function()
	local p = UI.profile
	if not ready(p) then return end
	local words, can, act = ACT[K.REWARDS[prize].id](p, K.level(p, sel) >= prize)
	if words and can then msg.Text = "" act() paint() end
end)
go.Parent = card
msg = text({ Text = "", Size = O(168, 26), Position = O(446, 55), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, TextWrapped = true, Parent = card })

------------------------------------------------------------------ writing it all in
local revealing = false
function paint()
	local p = UI.profile
	if not ready(p) or not window.Visible then return end
	tally.Text = string.format("%d OF 36 MASTERED · %d OF %d LEVELS", K.total(p), K.levels(p), 36 * K.MAX)
	for id, t in tiles do
		local col, at, have = hex(K.color(id)), K.level(p, id), p.Owned[id .. "_O"]
		local done = at >= K.MAX
		local base = done and col or have and C.white or C.page
		t.b.BackgroundColor3 = base
		t.b:SetAttribute("Base", base:ToHex())
		t.ini.TextColor3 = done and S.onColor(col) or ink(col)
		t.name.TextColor3, t.at.TextColor3 = done and S.onColor(col) or C.ink, done and S.onColor(col) or C.dim
		t.at.Text = done and "★" or at .. "/" .. K.MAX
		t.fill.Size = UDim2.fromScale((at + K.toward(p, id) * (done and 0 or 1)) / K.MAX, 1)
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = id == sel and 4 or 2, id == sel and C.danger or C.ink
	end
	finish.Text = "FINISHERS: " .. (p.Finish == false and "OFF" or "ON")
	local d, c = K.list[sel], Characters.list[sel]
	local col, at = hex(c.color), K.level(p, sel)
	local frac, left = K.toward(p, sel)
	name.Text, name.TextColor3 = c.name:upper(), ink(col)
	under.Text, under.TextColor3 = c.classpect:upper() .. (at >= K.at("title") and " · " .. d.title or ""), C.dim
	level.Text = at >= K.MAX and "MASTERED" or "LEVEL " .. at
	for i, f in pips do
		f.BackgroundColor3 = i == K.MAX and C.gold or col
		f.Size = UDim2.fromScale(i <= at and 1 or i == at + 1 and frac or 0, 1)
	end
	local todo = 5 - K.challenges(p, sel)
	toGo.Text = at >= K.MAX and d.say or not p.Owned[sel .. "_O"] and "YOU HAVEN'T ALCHEMIZED " .. first(sel) .. " YET." or
		at == K.MAX - 1 and left <= 0 and string.format("THE LAST LEVEL IS WAITING FOR %d MORE CHALLENGE%s.", todo, todo == 1 and "" or "S") or string.format("%d MORE FOR LEVEL %d · A CHALLENGE IS WORTH %d", left, at + 1, K.CHALLENGE)
	for i, r in five do
		local ch, n, need, done = d.five[i], K.has(p, sel, i), K.need(sel, i), K.done(p, sel, i)
		r.tick.Text, r.tick.BackgroundColor3 = done and "✓" or i, done and col or C.page
		r.tick.TextColor3 = S.onColor(r.tick.BackgroundColor3)
		r.say.Text, r.say.TextColor3 = ch.text .. ".", done and C.dim or C.ink
		r.n.Text = done and "DONE" or ch.how == "clean" and "NOT YET" or n .. "/" .. need
		r.n.TextColor3 = done and C.health or C.dim
		r.fill.BackgroundColor3, r.fill.Size = done and C.health or col, UDim2.fromScale(n / need, 1)
	end
	local skin = Skins.list[sel .. "_mastery"]
	local has = K.owns(p, sel, "skin")
	stand.show(sel, skin.id)
	if not revealing then
		stamp.Visible = not has
		stage.BackgroundColor3, ground.BackgroundColor3 = col:Lerp(C.ink, has and 0.45 or 0.75), col:Lerp(C.ink, 0.88)
		stand.view.ImageColor3 = has and C.white or Color3.fromRGB(150, 150, 165)
	end
	Marks.show(sign, sel, 0.09, stage.BackgroundColor3:Lerp(col:Lerp(C.white, 0.2), 0.3)) -- mixed, not see-through: the strokes lie over each other
	wears.Text, note.Text = skin.name, skin.note
	for i, x in cells do
		local mine = at >= i
		local base = mine and (i == K.MAX and C.gold or col) or C.paper
		x.b.BackgroundColor3 = base
		x.b:SetAttribute("Base", base:ToHex())
		x.n.TextColor3, x.name.TextColor3 = mine and S.onColor(base) or C.dim, mine and S.onColor(base) or C.dim
		x.b.UIStroke.Thickness, x.b.UIStroke.Color = i == prize and 4 or 2, i == prize and C.danger or C.ink
	end
	local r, mine = K.REWARDS[prize], at >= prize
	rName.Text = string.format("LEVEL %d · %s", prize, r.id == "title" and d.title or r.id == "skin" and skin.name or r.name)
	rText.Text = r.id == "skin" and "Theirs alone. It can't be bought, traded or found: this is the only way to it." or r.text
	local words, can = ACT[r.id](p, mine)
	go.Text = words or "NOT YET"
	S.enable(go, words and can and true or false)
	local green = words and can and P.green or C.paper
	go.BackgroundColor3 = green
	go:SetAttribute("Base", green:ToHex())
end
function Mastery.look(id)
	if K.list[id] then sel = id end
	stand.yaw, msg.Text = 0.35, ""
	paint()
end
function Mastery.open(id) -- a character, or nobody for whoever they are being
	Mastery.look(id or UI.profile and UI.profile.Selected)
	UI.present(window)
	paint()
	Audio.play("select", 0.7)
end
UI.openMastery = Mastery.open

------------------------------------------------------------------ the end of it: the stamp comes off
local function free() return not me:GetAttribute("Run") and not me:GetAttribute("Match") and not me:GetAttribute("Transforming") end
function Mastery.reveal(id)
	prize, revealing = K.MAX, true
	local col = hex(K.color(id))
	stamp.Visible, stamp.Rotation, stamp.Position = true, -9, U2(0.5, 0, 0, 218)
	stage.BackgroundColor3, stand.view.ImageColor3 = C.ink, Color3.fromRGB(20, 20, 26)
	Mastery.open(id)
	task.spawn(function()
		for _ = 1, 40 do if stand.ready() or not window.Visible then break end task.wait(0.1) end
		task.wait(0.4)
		for i = 1, 9 do stamp.Position = U2(0.5, i % 2 == 0 and 5 or -5, 0, 218) task.wait(0.045) end
		Audio.play("select")
		Strife.sound("thunder", 0.4, 1.5)
		S.tween(stamp, 0.7, { Position = U2(0.5, 60, 1, 60), Rotation = 48 }, Enum.EasingStyle.Quad)
		stage.BackgroundColor3 = C.white
		stand.view.ImageColor3 = C.white
		task.wait(0.07)
		S.tween(stage, 0.5, { BackgroundColor3 = col:Lerp(C.ink, 0.45) })
		stand.yaw = 0
		play()
		task.wait(0.75)
		stamp.Rotation, stamp.Position, stamp.Visible, revealing = -9, U2(0.5, 0, 0, 218), false, false
		paint()
	end)
end

------------------------------------------------------------------ a new level, at the side
local pop = S.button({ Name = "MasteryLevel", Text = "", Size = O(300, 78), Position = U2(1, 320, 0.5, 0), Visible = false, ZIndex = 6 }, function() end)
pop.Parent = UI.gui
pop.UIStroke.Thickness = 4
local popN = text({ Text = "", Size = O(66, 66), Position = O(6, 6), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 44, BackgroundTransparency = 0, Parent = pop })
S.border().Parent = popN
local popTop = text({ Text = "", Size = O(212, 16), Position = O(82, 7), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = pop })
local popName = text({ Text = "", Size = O(212, 22), Position = O(82, 23), FontFace = S.COMIC, TextSize = 20, Parent = pop })
local popText = text({ Text = "", Size = O(212, 28), Position = O(82, 45), FontFace = S.CLEAN, TextSize = 12, TextWrapped = true, TextYAlignment = TOP, Parent = pop })
local popId
pop.Activated:Connect(function() if popId and free() then Mastery.open(popId) end end)
local waiting, popping, ended = {}, false, {}
local function popNext()
	if popping then return end
	popping = true
	while #waiting > 0 do
		local d = table.remove(waiting, 1)
		local col = hex(K.color(d.id))
		popId = d.id
		popN.Text, popN.BackgroundColor3, popN.TextColor3 = d.level, col, S.onColor(col)
		popTop.Text, popName.Text, popText.Text = first(d.id) .. "'S MASTERY", d.reward, d.text
		Kit.turn(pop)
		pop.Position, pop.Visible = Kit.out(300, 0.5), true
		Audio.play("select", 0.7)
		S.tween(pop, 0.3, { Position = Kit.home(300, 78, 0.5) })
		task.wait(3.4)
		S.tween(pop, 0.25, { Position = Kit.out(300, 0.5) })
		task.wait(0.3)
		pop.Visible = false
		Kit.over(pop)
	end
	popping = false
end
Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "masteryUp" then
		table.insert(waiting, d)
		task.spawn(popNext)
	elseif kind == "masteredPage" then Strife.page({ big = "Mastered", small = Characters.list[d.id].name, color = hex(K.color(d.id)), hold = 1.9 })
	elseif kind == "mastered" then
		if #ended > 0 then table.insert(ended, d.id) return end
		table.insert(ended, d.id)
		task.spawn(function() -- the rest of it waits until they are back in the lobby with nothing open
			while #ended > 0 do
				local calm = 0
				while calm < 4 do task.wait(0.5) calm = free() and not UI.menuOpen and calm + 1 or 0 end
				Mastery.reveal(ended[1])
				table.remove(ended, 1)
			end
		end)
	end
end)
local was = UI.setProfile
function UI.setProfile(p)
	was(p)
	paint()
end

return Mastery
