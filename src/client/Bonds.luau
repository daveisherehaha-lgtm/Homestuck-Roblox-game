--[[ Who is what to whom, drawn (shared/Bonds says what there is, server/Bonds decides what has been found).
THE WALL: all 36 pinned up with string between them, the way Nepeta keeps hers. A string nobody has followed yet is a grey one with a question
mark on it; clicking it says where to look. SECRETS: the riddles, and what they turned out to be. Opened from the character files.
Also here: the slip when a connection is found, and the people in the Dream Bubbles (server/Drift): two of them saying what they said, or a ghost.
Dolls are shared by the whole client (client/Dolls), so only the nearest mark has its people out. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local L = require(Shared.Bonds)
local R = require(Shared.Research)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Dolls = require(script.Parent.Dolls)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, TOP = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top
local U2, O = UDim2.new, UDim2.fromOffset
local W, H = 980, 604
local WALL = 660
local Bonds = {}
local function first(id) return Characters.list[id].name:match("^%S+"):upper() end
local function ink(c) c = hex(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- readable on paper

local function tint(b, c) b.BackgroundColor3 = c b:SetAttribute("Base", c:ToHex()) end -- a button goes back to its Base when the pointer leaves it

local gui = new("ScreenGui", { Name = "Bonds", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "CONNECTIONS", C.sylladex, function() UI.close() end)
window.Name, body.Name = "BondsWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("bonds", window)

local page, sel, who = "wall", "john_dave", nil
local paint
local tabs = {}
for i, d in { { "wall", "THE WALL", 120 }, { "secrets", "SECRETS", 120 } } do
	tabs[d[1]] = S.button({ Name = "Tab_" .. d[1], Text = d[2], Size = O(d[3], 28), Position = O(14 + (i - 1) * 128, 12) }, function() page = d[1] paint() end)
	tabs[d[1]].Parent = body
end
local back = S.button({ Name = "Back", Text = "CHARACTER FILES", Size = O(150, 28), Position = O(W - 16 - 150, 12) }, function() UI.openFile() end)
back.Parent = body
local count = text({ Name = "Count", Text = "", Size = O(380, 28), Position = O(280, 12), FontFace = S.BOLD, TextSize = SZ.body, TextColor3 = C.dim, Parent = body })

------------------------------------------------------------------ the wall
local wall = new("Frame", { Name = "Wall", Size = O(WALL, 504), Position = O(14, 48), BackgroundColor3 = P.dusk:Lerp(P.dream, 0.14), BorderSizePixel = 0, ClipsDescendants = true, Parent = body }, { S.border() })
local AT = { -- where each of them is pinned: families near each other, and no string under somebody else's picture if it can be helped
	dad = { 34, 40 }, mom = { 34, 150 }, bro = { 34, 262 }, grandpa = { 34, 372 }, john = { 118, 66 }, rose = { 112, 178 }, dave = { 128, 288 }, jade = { 112, 396 },
	jane = { 200, 30 }, roxy = { 196, 126 }, dirk = { 214, 236 }, jake = { 200, 460 }, karkat = { 318, 196 }, terezi = { 300, 300 }, gamzee = { 396, 268 }, sollux = { 386, 104 },
	aradia = { 476, 60 }, feferi = { 300, 88 }, eridan = { 330, 26 }, nepeta = { 300, 392 }, equius = { 412, 372 }, tavros = { 520, 150 }, vriska = { 470, 214 }, kanaya = { 232, 336 },
	meenah = { 560, 270 }, aranea = { 626, 200 }, mituna = { 566, 60 }, latula = { 626, 36 }, cronus = { 624, 118 }, rufioh = { 560, 380 }, horuss = { 626, 326 }, damara = { 626, 440 },
	meulin = { 300, 472 }, kurloz = { 388, 460 }, porrim = { 470, 462 }, kankri = { 548, 468 },
}
local strings, pins, knots = {}, {}, {}
local function room(p, q) -- where on a string its knot goes: as near the middle as leaves it clear of every picture and every other knot
	local best, most = (p + q) / 2, -1e9
	for i = 0, 32 do
		local t = 0.5 + (i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * 0.02
		local at = p:Lerp(q, t)
		local gap = 1e9
		for _, c in AT do gap = math.min(gap, math.max(math.abs(c[1] - at.X) - 36, math.abs(c[2] - at.Y) - 33)) end
		for _, k in knots do gap = math.min(gap, math.max(math.abs(k.X - at.X), math.abs(k.Y - at.Y)) - 26) end
		if gap >= 0 then best = at break elseif gap > most then best, most = at, gap end
	end
	table.insert(knots, best)
	return best
end
for _, id in L.order do
	local b = L.list[id]
	local p, q = Vector2.new(AT[b.a][1], AT[b.a][2]), Vector2.new(AT[b.b][1], AT[b.b][2])
	local d = q - p
	local mid = (p + q) / 2
	local cord = new("Frame", { Name = "String_" .. id, Size = O(d.Magnitude, 2), Position = O(mid.X, mid.Y), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = math.deg(math.atan2(d.Y, d.X)), BorderSizePixel = 0, ZIndex = 2, Parent = wall })
	local tie = room(p, q)
	local knot = S.button({ Name = "Knot_" .. id, Text = "?", Size = O(22, 22), Position = O(tie.X - 11, tie.Y - 11), TextSize = 14, ZIndex = 4 }, function() sel, who = id, nil Audio.play("select", 0.6) paint() end)
	knot.Parent = wall
	strings[id] = { cord = cord, knot = knot }
end
for _, id in Characters.order do
	local c, at = Characters.list[id], AT[id]
	local pin = S.button({ Name = "Pin_" .. id, Text = "", Size = O(46, 40), Position = O(at[1] - 23, at[2] - 20), ZIndex = 5 }, function() who = who ~= id and id or nil Audio.play("select", 0.6) paint() end)
	pin.Parent = wall
	text({ Text = c.initials, Size = U2(1, 0, 0, 24), Position = O(0, 1), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 18, TextColor3 = ink(c.color), ZIndex = 6, Parent = pin })
	text({ Text = first(id), Size = U2(1, 0, 0, 12), Position = O(0, 25), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 8, TextColor3 = C.dim, ZIndex = 6, Parent = pin })
	pins[id] = pin
end

------------------------------------------------------------------ what one of them is
local X, WIDE = 14 + WALL + 14, W - WALL - 44
local card = new("Frame", { Name = "Card", Size = O(WIDE, 504), Position = O(X, 48), BackgroundTransparency = 1, Parent = body })
local two = {}
for i = 0, 1 do
	local f = new("Frame", { Size = O(108, 74), Position = O(i * (WIDE - 108), 0), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = card }, { S.border() })
	two[i + 1] = { f = f, a = text({ Text = "", Size = U2(1, 0, 0, 46), Position = O(0, 4), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 36, Parent = f }),
		b = text({ Text = "", Size = U2(1, 0, 0, 16), Position = O(0, 52), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = f }) }
end
local sign = text({ Name = "Sign", Text = "", Size = O(WIDE - 216, 74), Position = O(108, 0), TextXAlignment = CENTER, FontFace = S.HEAVY, TextSize = 34, Parent = card })
local kind = text({ Text = "", Size = O(WIDE, 18), Position = O(0, 86), FontFace = S.BOLD, TextSize = SZ.caption, Parent = card })
local name = text({ Name = "Name", Text = "", Size = O(WIDE, 60), Position = O(0, 104), FontFace = S.COMIC, TextSize = 26, TextWrapped = true, TextYAlignment = TOP, Parent = card })
local words = text({ Name = "Words", Text = "", Size = O(WIDE, 130), Position = O(0, 168), TextSize = SZ.heading, TextWrapped = true, TextYAlignment = TOP, Parent = card })
local steps = {}
for i in L.STEPS do steps[i] = text({ Text = "", Size = O(WIDE, 18), Position = O(0, 408 + i * 20), FontFace = S.BOLD, TextSize = 12, Parent = card }) end
local legend, row = new("Frame", { Size = O(WIDE, 96), Position = O(0, 312), BackgroundTransparency = 1, Parent = card }), 0
for _, k in { "heart", "diamond", "spade", "club", "family", "friend", "foe", "line" } do
	local used = false
	for _, b in L.list do used = used or b.kind == k end
	if used then
		local d = L.kinds[k]
		text({ Text = d.sign .. "  " .. d.name, Size = O(WIDE / 2, 18), Position = O(row % 2 * WIDE / 2, math.floor(row / 2) * 20 + 4), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = ink(d.color), Parent = legend })
		row += 1
	end
end

------------------------------------------------------------------ the secrets
local ROW, PER = 46, math.ceil(#L.secretOrder / 2)
local list = new("ScrollingFrame", { Name = "Secrets", Size = O(W - 20, 504), Position = O(14, 48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = O(0, PER * ROW + 2), Visible = false, Parent = body })
local rows, SW = {}, (W - 32 - 12) / 2
for i, key in L.secretOrder do
	local f = new("Frame", { Name = key, Size = O(SW, math.min(50, ROW - 4)), Position = O(2 + (i - 1) // PER * (SW + 12), 2 + (i - 1) % PER * ROW), BorderSizePixel = 0, Parent = list }, { S.border(C.ink, 2) })
	rows[key] = { f = f, n = text({ Text = "", Size = O(SW - 20, 18), Position = O(10, 0), FontFace = S.COMIC, TextSize = 16, Parent = f }),
		t = text({ Text = "", Size = O(SW - 20, 26), Position = O(10, 16), TextSize = SZ.caption, TextWrapped = true, TextYAlignment = TOP, Parent = f }) }
end

------------------------------------------------------------------ painting
function paint()
	local p = UI.profile
	if not p or not window.Visible then return end
	wall.Visible, card.Visible, list.Visible = page == "wall", page == "wall", page == "secrets"
	for id, t in tabs do tint(t, id == page and C.sylladex or C.white) end
	if page == "secrets" then
		count.Text = string.format("%d OF %d SOLVED", L.solved(p), #L.secretOrder)
		for key, r in rows do
			local s, done = L.secrets[key], p.Secrets[key] == true
			r.f.BackgroundColor3 = done and C.white or C.page
			r.n.Text, r.n.TextColor3 = done and s.name or "?????", done and C.ink or C.dim
			r.t.Text, r.t.TextColor3 = done and s.text or s.hint .. (key == "whiteink" and string.format(" (%d of %d)", L.white(p), #L.WHITE) or ""), done and C.ink or C.dim
		end
		return
	end
	local n = L.count(p)
	count.Text = string.format("%d OF %d CONNECTIONS KNOWN", n, #L.order)
	for id, s in strings do
		local b, has = L.list[id], L.has(p, id)
		local d = L.kinds[b.kind]
		local mine = who == nil or b.a == who or b.b == who
		local col = has and hex(d.color) or Color3.fromRGB(150, 146, 172)
		if has and b.kind == "spade" then col = C.paper end -- black string doesn't show on this wall
		s.cord.BackgroundColor3, s.cord.Size = col, O(s.cord.Size.X.Offset, has and 4 or 2)
		s.cord.BackgroundTransparency = mine and (has and 0 or 0.35) or 0.88
		s.knot.Visible, s.knot.Text = mine, has and d.sign or "?"
		s.knot.TextColor3 = has and ink(d.color) or C.dim
		tint(s.knot, sel == id and C.sylladex or has and C.white or C.page)
	end
	for id, pin in pins do tint(pin, who == id and C.sylladex or C.white) end
	local b, has = L.list[sel], L.has(p, sel)
	for i, id in { b.a, b.b } do two[i].a.Text, two[i].a.TextColor3, two[i].b.Text = Characters.list[id].initials, ink(Characters.list[id].color), first(id) end
	local d = L.kinds[b.kind]
	sign.Text, sign.TextColor3 = has and d.sign or "?", has and ink(d.color) or C.dim
	kind.Text, kind.TextColor3 = has and d.name or "NOT KNOWN YET", has and ink(d.color) or C.dim
	name.Text, words.Text = has and b.name or "SOMETHING BETWEEN THEM", has and b.text or L.hint(sel)
	words.TextColor3 = has and C.ink or C.dim
	for i, s in L.STEPS do steps[i].Text, steps[i].TextColor3 = string.format("%s %d KNOWN · +%d GRIST", n >= s.n and "■" or "□", s.n, s.grist), n >= s.n and C.health or C.dim end
end
function Bonds.open(what) -- a connection, "secrets", or nothing for wherever it was left
	if L.list[what] then page, sel, who = "wall", what, nil elseif what == "secrets" or what == "wall" then page = what end
	UI.present(window)
	paint()
	Audio.play("select", 0.7)
end
UI.openBonds = Bonds.open
UI.onBonds = paint

------------------------------------------------------------------ the slip for a new one
local pop = new("Frame", { Name = "NewBond", Size = O(286, 64), Position = U2(1, 300, 0.52, 88), BackgroundColor3 = C.paper, BorderSizePixel = 0, Visible = false, ZIndex = 6, Parent = UI.gui }, { S.border(C.ink, 4) })
local popSign = text({ Text = "", Size = O(50, 64), Position = O(4, 0), TextXAlignment = CENTER, FontFace = S.HEAVY, TextSize = 30, ZIndex = 7, Parent = pop })
local popWho = text({ Text = "", Size = O(224, 16), Position = O(56, 8), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, ZIndex = 7, Parent = pop })
local popName = text({ Text = "", Size = O(224, 34), Position = O(56, 24), FontFace = S.COMIC, TextSize = 16, TextWrapped = true, TextYAlignment = TOP, ZIndex = 7, Parent = pop })
local queue, showing = {}, false
local function slip()
	if showing then return end
	showing = true
	while #queue > 0 do
		local b = L.list[table.remove(queue, 1)]
		local d = L.kinds[b.kind]
		popSign.Text, popSign.TextColor3 = d.sign, ink(d.color)
		popWho.Text, popName.Text = first(b.a) .. " AND " .. first(b.b) .. " · +" .. L.PAY, b.name
		Kit.turn(pop)
		pop.Position, pop.Visible = Kit.out(286, 0.52, 88), true
		TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = Kit.home(286, 64, 0.52, 88) }):Play()
		Audio.play("sparkle", 0.5)
		task.wait(3.6)
		TweenService:Create(pop, TweenInfo.new(0.25), { Position = Kit.out(286, 0.52, 88) }):Play()
		task.wait(0.3)
		pop.Visible = false
		Kit.over(pop)
	end
	showing = false
end

------------------------------------------------------------------ the people in the bubbles
local NEAR, MOST = 130, 4 -- how far off somebody is still drawn, and how many marks at once
local outs = {} -- mark -> { mark, dolls = {}, talking }
local function clear(out)
	for _, d in out.dolls do
		Dolls.silhouette(d, false)
		if d.dead then d.dead:Destroy() d.dead = nil end
		if d.model.Parent == workspace then Dolls.remove(d) end
	end
	if out.bubble then out.bubble:Destroy() end
	outs[out.mark] = nil
end
local function blank(d) -- the dead have no eyes to speak of: two white blanks over whatever face the avatar has
	local head = d.model:FindFirstChild("Head")
	if not head or d.dead then return end
	d.dead = new("Folder", { Name = "Blank", Parent = d.model })
	for x = -1, 1, 2 do
		local e = new("Part", { Name = "Eye", Size = Vector3.new(0.27, 0.36, 0.08), Color = Color3.new(1, 1, 1), Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Massless = true, Parent = d.dead },
			{ new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }) })
		e.CFrame = head.CFrame * CFrame.new(x * 0.21, 0.12, -head.Size.Z / 2 - 0.01)
		new("WeldConstraint", { Part0 = head, Part1 = e, Parent = e })
	end
end
local function bring(mark) -- the two of a scene, facing each other with their shoulders to you; or a ghost, on its own, with a pale edge
	local id = mark:GetAttribute("Id")
	local mine = { mark = mark, dolls = {} }
	outs[mark] = mine
	local cast = mark:GetAttribute("Ghost") and { id } or { L.list[id].a, L.list[id].b }
	for i, one in cast do
		local d = Dolls.get(one, "O")
		if outs[mark] ~= mine or not mark.Parent then return end
		if not d then continue end
		local taken = false
		for _, o in outs do taken = taken or o ~= mine and o.dolls[one] ~= nil end
		if taken then continue end
		mine.dolls[one] = d
		local floor = mark.CFrame * CFrame.new(0, -0.5, 0)
		Dolls.put(d, #cast == 1 and floor or floor * CFrame.new(i == 1 and 2.7 or -2.7, 0, 0) * CFrame.Angles(0, (i == 1 and 1 or -1) * math.pi * 0.36, 0), workspace)
		if #cast == 1 and not mark:GetAttribute("Living") then
			d.hl.FillTransparency = 0.82
			Dolls.silhouette(d, true, P.paper, Color3.fromRGB(210, 255, 226))
			blank(d)
		end
	end
end
local function speak(d) -- what they say, one line at a time over whoever is saying it
	local s = L.scenes[d.id]
	for _ = 1, 40 do if outs[d.mark] and next(outs[d.mark].dolls) then break end task.wait(0.05) end
	local mine = outs[d.mark]
	if not s or not mine or mine.mark ~= d.mark or mine.talking then return end
	mine.talking = true
	for _, line in s do
		if type(line) ~= "table" then continue end
		local doll, c = mine.dolls[line[1]], Characters.list[line[1]]
		if outs[d.mark] ~= mine then return end
		if mine.bubble then mine.bubble:Destroy() mine.bubble = nil end
		if doll then
			local say = R.quirk(line[1], line[2])
			mine.bubble = new("BillboardGui", { Name = "Said", Size = O(300, 84), StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0), LightInfluence = 0, MaxDistance = 90, ResetOnSpawn = false, Adornee = doll.root, Parent = me.PlayerGui }, {
				new("Frame", { Size = U2(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.96), BackgroundColor3 = C.white, BorderSizePixel = 0 }, {
					S.border(C.ink, 3), new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }),
					text({ Text = say, Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 14, TextColor3 = ink(c.color) }) }) })
			Dolls.pose(doll, "show_" .. c.idle, 2.4)
			Audio.play("type", 0.4)
		end
		task.wait(2.8)
	end
	if mine.bubble then mine.bubble:Destroy() mine.bubble = nil end
	mine.talking = nil
end
task.spawn(function()
	while true do
		task.wait(0.5)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local near = {}
		if root and me:GetAttribute("Floor") then -- the Dream Bubbles, and the Lands' visitors (server/Life)
			for _, mark in CollectionService:GetTagged("DreamScene") do
				if not mark:IsDescendantOf(workspace) then continue end
				local d = (mark.Position - root.Position).Magnitude
				if d < NEAR + (outs[mark] and 8 or 0) then table.insert(near, { mark, d }) end
			end
		end
		table.sort(near, function(a, b) return a[2] < b[2] end)
		local keep = {}
		for i = 1, math.min(#near, MOST) do keep[near[i][1]] = true end
		for mark, o in table.clone(outs) do if not keep[mark] then clear(o) end end
		for i = 1, math.min(#near, MOST) do if not outs[near[i][1]] then bring(near[i][1]) break end end -- one at a time: each is an avatar to fetch
	end
end)

Net.FX.OnClientEvent:Connect(function(name_, d)
	if name_ == "bond" then table.insert(queue, d.id) task.spawn(slip)
	elseif name_ == "scene" then speak(d) end
end)
return Bonds
