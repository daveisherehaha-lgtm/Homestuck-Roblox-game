--[[ Character files on this side: the window you read a file in and talk to its owner from (opened from the lobby menu, the Alchemiter and the
main menu's Character Database), the slip under the objective that says what a followed file still needs here, and the echoes, which are the
database's black outlines standing on a floor. What a file holds is shared/Research; the server decides what has been found. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Keepsakes = require(Shared.Keepsakes)
local R = require(Shared.Research)
local F = require(Shared.FoeFiles)
local Exhibits = require(Shared.Exhibits)
local An = require(Shared.Ancestors)
local As = require(Shared.Ascents)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Dolls = require(script.Parent.Dolls)
local U = require(script.Parent.Underlings)
local Creatures = require(script.Parent.Creatures)
local Signs = require(script.Parent.Signs)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, TOP = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top
local U2, O = UDim2.new, UDim2.fromOffset
local W, H = 980, 604
local Files = {}

local function firstName(id) return Characters.list[id].name:match("^%S+"):upper() end
local function ink(c) c = hex(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- readable on paper

local gui = new("ScreenGui", { Name = "Files", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local behind = new("TextButton", { Name = "Behind", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.void, BackgroundTransparency = 0.35, BorderSizePixel = 0, Visible = false, Parent = gui }) -- over the main menu
behind.Activated:Connect(function() UI.close() end)
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "CHARACTER FILES", C.sylladex, function() UI.close() end)
window.Name, body.Name = "File", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("files", window)
local hsMenu
window:GetPropertyChangedSignal("Visible"):Connect(function()
	hsMenu = hsMenu or me.PlayerGui:FindFirstChild("HSMenu")
	behind.Visible = window.Visible and hsMenu ~= nil and hsMenu.Enabled
end)

------------------------------------------------------------------ left: everybody's file, and what was found of theirs
local sel, page = "john", "cast" -- page "foes" or "anc" (the ancestor archive): sel is one of theirs instead
local function keyFor() return page == "foes" and F.PREFIX .. sel or page == "anc" and An.PREFIX .. sel or sel end
local show
local tiles = {}
local tabs = {}
local tell
local grid = new("Frame", { Size = O(300, 306), Position = O(14, 48), BackgroundTransparency = 1, Parent = body },
	{ new("UIGridLayout", { CellSize = O(46, 47), CellPadding = O(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
for i, id in Characters.order do
	local b = S.button({ Name = id, Text = "", LayoutOrder = i }, function() show(id) end)
	b.Parent = grid
	tiles[id] = { b = b, init = text({ Text = Characters.list[id].initials, Size = U2(1, 0, 0, 30), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 20, Parent = b }),
		back = new("Frame", { Size = U2(1, -8, 0, 6), Position = U2(0, 4, 1, -11), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = b }) }
	tiles[id].fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = tiles[id].back })
end
local gridF = new("Frame", { Name = "Foes", Size = O(300, 306), Position = O(14, 48), BackgroundTransparency = 1, Visible = false, Parent = body },
	{ new("UIGridLayout", { CellSize = O(56, 47), CellPadding = O(5, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
local foeTiles = {}
for i, id in F.order do
	local b = S.button({ Name = id, Text = "", LayoutOrder = i }, function() show(id) end)
	b.Parent = gridF
	local ball = F.files[id] and Exhibits.byId[id].ball
	local t = { b = b, ball = ball, init = text({ Text = "", Size = U2(1, -4, 0, 30), Position = O(2, 2), TextXAlignment = CENTER, TextWrapped = true, Parent = b }),
		short = ball and "#" .. ball or Content.enemies[id].name:gsub("^The ", ""):upper(), back = new("Frame", { Size = U2(1, -8, 0, 6), Position = U2(0, 4, 1, -11), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = b }) }
	t.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = t.back })
	foeTiles[id] = t
end
local gridA = new("Frame", { Name = "Ancestors", Size = O(300, 306), Position = O(14, 48), BackgroundTransparency = 1, Visible = false, Parent = body },
	{ new("UIGridLayout", { CellSize = O(97, 74), CellPadding = O(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
local ancTiles = {}
for i, id in An.order do
	local b = S.button({ Name = id, Text = "", LayoutOrder = i }, function() show(id) end)
	b.Parent = gridA
	local t = { b = b, q = text({ Text = "?", Size = U2(1, 0, 1, -12), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 34, TextColor3 = C.dim, Parent = b }), sign = new("Frame", { Size = U2(1, 0, 1, -12), BackgroundTransparency = 1, Parent = b }),
		back = new("Frame", { Size = U2(1, -8, 0, 6), Position = U2(0, 4, 1, -11), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = b }) }
	t.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = t.back })
	Signs.draw(t.sign, id, 38, 5)
	ancTiles[id] = t
end
local visit = S.button({ Name = "Visit", Text = "GO TO THE ARCHIVE", Size = O(300, 40), Position = O(14, 306), Visible = false }, function() -- a tidy way there: the book itself is in the Trophy Hall's reading room
	local ok, m = UI.request("archive")
	if ok then UI.close() else tell(ok, m) end
end)
visit.Parent = body
for _, d in { { "cast", "CHARACTERS", "john", 14, 82 }, { "foes", "OTHERS", "imp", 100, 56 }, { "anc", "ANCESTORS", "mindfang", 160, 78 } } do
	tabs[d[1]] = S.button({ Name = "Tab_" .. d[1], Text = d[2], Size = O(d[5], 28), Position = O(d[4], 12), TextSize = 11 }, function()
		if page ~= d[1] then page = d[1] show(d[3]) end
	end)
	tabs[d[1]].Parent = body
end
S.button({ Name = "Tab_wall", Text = "THE WALL", Size = O(72, 28), Position = O(242, 12), TextSize = 11, Parent = body }, function() UI.openBonds() end) -- who is what to whom (client/Bonds)
local viewBack = new("Frame", { Size = O(300, 172), Position = O(14, 362), BackgroundColor3 = P.dream:Lerp(P.dusk, 0.45), BorderSizePixel = 0, Parent = body }) -- its own, as a tint on the figure would colour it too
local view = new("ViewportFrame", { Size = O(300, 172), Position = O(14, 362), BackgroundTransparency = 1, BorderSizePixel = 0, Ambient = Color3.fromRGB(170, 170, 180), LightColor = C.white,
	LightDirection = Vector3.new(-0.5, -1, 0.8), Parent = body }, { S.border() })
view.CurrentCamera = new("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(0, 0.5, -6.2), Vector3.zero), Parent = view })
local viewName = text({ Text = "", Size = U2(1, -16, 0, 18), Position = U2(0, 8, 1, -24), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 12, TextColor3 = P.paper, ZIndex = 2, Parent = view })
local viewLost = text({ Text = "?", Size = UDim2.fromScale(1, 0.9), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 110, TextColor3 = P.dusk, ZIndex = 2, Parent = view })
local thing
local eye = view.CurrentCamera
local ring = new("WorldModel", { Parent = view }) -- a sculpted body hangs on joints, and joints only hold in one of these
local tally = text({ Text = "", Size = O(300, 20), Position = O(14, 542), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = body })

------------------------------------------------------------------ right: the file
local X, WIDE = 330, W - 330 - 16
local name = text({ Name = "Who", Text = "", Size = O(WIDE - 174, 36), Position = O(X, 8), FontFace = S.COMIC, TextSize = 32, Parent = body })
local under = text({ Text = "", Size = O(WIDE - 174, 16), Position = O(X, 44), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = body })
local msg = text({ Text = "", Size = O(WIDE, 16), Position = O(X, 560), FontFace = S.BOLD, TextSize = 12, Parent = body })
local pays = text({ Text = "", Size = O(WIDE, 16), Position = O(X, 560), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, Parent = body })
local EXTRA = { [75] = " AND SOMETHING IN CONFIDENCE", [100] = ", A TITLE, A GOLD PLINTH AND THEIR EMOTE" }
function tell(ok, m) msg.Text, msg.TextColor3 = (m or ""):upper(), ok and C.health or C.danger end
local follow = S.button({ Name = "Follow", Text = "", Size = O(158, 36), Position = O(W - 16 - 158, 12) }, function()
	local p = UI.profile
	local key = keyFor()
	if p then tell(UI.request("track", p.Track ~= key and key)) end
end)
follow.Parent = body
local wear = S.button({ Name = "Wear", Text = "", Size = O(158, 36), Position = O(W - 16 - 158, 12) }, function()
	local p = UI.profile
	local key = keyFor()
	if p then tell(UI.request("title", p.Title ~= key and key)) end
end)
wear.Parent = body
local carry = S.button({ Name = "Carry", Text = "", Size = O(158, 26), Position = O(W - 16 - 158, 36), TextSize = 12, Visible = false }, function() -- an ancestor's heirloom
	local p = UI.profile
	if p then tell(UI.request("heirloom", p.Heirloom ~= sel and sel)) end
end)
carry.Parent = body
local bar = new("Frame", { Size = O(WIDE - 70, 16), Position = O(X, 68), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = body }, { S.border() })
local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.sylladex, BorderSizePixel = 0, Parent = bar })
for _, step in R.STEPS do
	if step.at < 100 then new("Frame", { Size = U2(0, 2, 1, 0), Position = UDim2.fromScale(step.at / 100, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 2, Parent = bar }) end
end
local pctL = text({ Text = "", Size = O(62, 24), Position = O(W - 16 - 62, 63), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.COMIC, TextSize = 24, Parent = body })
local opens = text({ Text = "", Size = O(WIDE, 16), Position = O(X, 88), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = body })

local list = new("ScrollingFrame", { Name = "Pieces", Size = O(WIDE + 8, 444), Position = O(X - 2, 110), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = body },
	{ new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }) })
local rowList = {}
local function fillRow(r, d, has, says, color)
	r.hole.BackgroundColor3 = has and C.ink or C.page
	r.f.BackgroundColor3 = has and C.white or C.paper
	r.name.Text, r.name.TextColor3, r.worth.Text = d.name, has and C.ink or C.dim, d.worth .. "%"
	r.body.Text, r.body.TextColor3 = says, color or (has and C.ink or C.dim)
end
for i, d in R.pieces do
	local f = new("Frame", { Name = d.id, Size = U2(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.white, BorderSizePixel = 0, LayoutOrder = i * 2, Parent = list },
		{ S.border(), new("UIPadding", { PaddingBottom = UDim.new(0, 7) }) })
	local hole = new("Frame", { Size = O(18, 18), Position = O(9, 8), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = f }, { S.border() }) -- a card is punched as it is filled in
	rowList[i] = { f = f, hole = hole, name = text({ Text = d.name, Size = U2(1, -110, 0, 18), Position = O(38, 7), FontFace = S.BOLD, TextSize = SZ.body, Parent = f }),
		worth = text({ Text = d.worth .. "%", Size = O(50, 18), Position = U2(1, -60, 0, 7), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, Parent = f }),
		body = text({ Text = "", Size = U2(1, -52, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = O(38, 26), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = TOP, Parent = f }) }
end
local whisper = new("Frame", { Name = "Whisper", Size = U2(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = P.void, BorderSizePixel = 0, Visible = false, LayoutOrder = 20, Parent = list },
	{ S.border(), new("UIPadding", { PaddingBottom = UDim.new(0, 8) }), text({ Name = "T", Text = "BETWEEN YOU AND THEM", Size = U2(1, -20, 0, 18), Position = O(10, 7), FontFace = S.BOLD, TextSize = SZ.body, TextColor3 = P.cyan }) })
local whisperT = whisper.T
local whispered = text({ Text = "", Size = U2(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = O(10, 27), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = TOP, TextColor3 = P.paper, Parent = whisper })
-- the ten who rise: what it takes, and what is known of it afterwards. At the end of the file while the file itself is what's missing.
local god = new("Frame", { Name = "GodTier", Size = U2(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = P.void, BorderSizePixel = 0, Visible = false, LayoutOrder = 19, Parent = list },
	{ S.border(), new("UIPadding", { PaddingBottom = UDim.new(0, 9) }) })
local godT = text({ Text = "", Size = U2(1, -180, 0, 26), Position = O(10, 6), FontFace = S.COMIC, TextSize = 22, TextColor3 = P.gold, Parent = god })
local godSteps = {}
for i in As.STEPS do
	local hole = new("Frame", { Size = O(12, 12), Position = O(12, 18 + i * 20), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = god }, { S.border(P.gold, 2) })
	godSteps[i] = { hole = hole, t = text({ Text = "", Size = U2(1, -44, 0, 18), Position = O(34, 15 + i * 20), FontFace = S.CLEAN, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = P.paper, Parent = god }) }
end
local godTold = text({ Text = "", Size = U2(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = O(10, 34), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = TOP, TextColor3 = P.paper, Parent = god })
local rise = S.button({ Name = "Rise", Text = "", Size = O(158, 26), Position = U2(1, -168, 0, 7), TextSize = 12 }, function() -- the same as lying down on the bed in the lobby
	local p, id = UI.profile, sel
	if not p then return end
	local ok, m
	if p.Selected ~= id then ok, m = UI.request("select", id, "O", true) else ok, m = UI.request("ascend") end
	if ok and p.Selected == id then UI.close() else tell(ok, m) end
end)
rise.Parent = god
local function paintGod(p, id)
	local a = As.list[id]
	god.Visible = a ~= nil
	if not a then return end
	local risen, to = As.risen(p, id), As.next(p, id)
	god.LayoutOrder = (not risen and to == "file") and 19 or 0
	godT.Text = risen and "GOD TIER" or string.format("THE ASCENT · %d OF %d", As.count(p, id), #As.STEPS)
	for i, step in As.STEPS do
		local s, has = godSteps[i], As.done(p, id, step)
		s.hole.Visible, s.t.Visible = not risen, not risen
		s.hole.BackgroundColor3 = has and P.gold or P.void
		s.t.Text, s.t.TextColor3 = As.say(p, id, step), step == to and P.paper or has and P.gold or P.paper:Lerp(P.void, 0.45)
	end
	godTold.Visible = risen
	godTold.Text = risen and a.entry .. "\n\n" .. a.trait[1] .. ": " .. a.trait[2] .. "\nRises from " .. a.place .. "." or ""
	rise.Visible = As.ready(p, id) and not me:GetAttribute("Run") and not me:GetAttribute("Match") and not me:GetAttribute("Safe")
	S.setCommand(rise, p.Selected == id and "LIE DOWN" or "BE " .. firstName(id))
end
-- the conversation, under its row while there is one to be had
local talk = new("Frame", { Name = "Talk", Size = U2(1, -14, 0, 82), BackgroundColor3 = C.pester, BorderSizePixel = 0, Visible = false, LayoutOrder = 11, Parent = list }, { S.border() })
local asks = text({ Text = "", Size = U2(1, -24, 0, 34), Position = O(12, 5), FontFace = S.BOLD, TextSize = SZ.body, TextWrapped = true, Parent = talk })
local says = {}
for i = 1, 3 do
	says[i] = S.button({ Name = "Say" .. i, Text = "", Size = O(196, 32), Position = O(10 + (i - 1) * 204, 43), TextSize = 12, TextWrapped = true }, function()
		local id = sel
		local ok, m = UI.request("answer", id, i)
		Audio.play(ok and "select" or "deny")
		if sel == id then tell(ok, m) end
	end)
	says[i].Parent = talk
end

local function where(floorId) return floorId == R.DREAMS and "the Dream Bubbles, in the ring round the meeting place" or Content.floors[floorId].name end
local function hint(p, id, piece) -- what to do about a piece that is missing
	local f = R.files[id]
	local few = " with at least 10 foes beaten"
	if piece == "place" then return "Clear a floor at " .. where(f.home) .. "."
	elseif piece == "item" then return "It's on the floor at " .. where(f.home) .. ". Look for a thread of light."
	elseif piece == "echo" then return "An outline of them is still fighting at " .. where(f.home) .. ". Beat " .. R.ECHO_KILLS .. " foes near it."
	elseif piece == "page" then return "It blew away to " .. where(f.second) .. "."
	elseif piece == "talk" then return R.has(p, id, "item") and "They want to know if you were paying attention." or "They'll talk once you've found something of theirs."
	elseif piece == "trial" then return f.trial.text .. (f.trial.kind == "clean" and few or "") .. (p.Track == id and "." or ". Counts while you're following this file.")
	elseif piece == "play" then return string.format("Clear %d floors as them (%d/%d).", R.PLAY, math.min((p.Files[id] or {}).play or 0, R.PLAY), R.PLAY)
	else return f.master.text .. (f.master.kind == "clean" and few or "") .. "." end
end
local function known(id, piece) -- what a piece says once it is there
	local f = R.files[id]
	if piece == "place" then return "You've been to " .. where(f.home) .. "."
	elseif piece == "item" then return f.item[1] .. ". " .. f.item[2]
	elseif piece == "echo" then return "You fought beside it until it settled."
	elseif piece == "page" then return f.page
	elseif piece == "talk" then return R.quirk(id, f.good)
	elseif piece == "trial" then return f.trial.text .. ". Done."
	elseif piece == "play" then return "You know what it's like, being them."
	else return f.master.text .. ". Done." end
end

local function paintFoe(p)
	for id, t in foeTiles do
		local pct, met = F.percent(p, id), F.has(p, id, "met")
		t.init.Text = met and t.short or "?"
		t.init.FontFace, t.init.TextSize = (t.ball or not met) and S.COMIC or S.BOLD, (t.ball or not met) and 20 or 9
		t.init.TextColor3 = met and C.ink or C.dim
		t.fill.Size, t.fill.BackgroundColor3 = UDim2.fromScale(pct / 100, 1), pct >= 100 and C.gold or C.ink
		local on = p.Track == F.PREFIX .. id
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = (id == sel or on) and 4 or 2, on and C.danger or C.ink
	end
	tally.Text = string.format("%d OF %d FILES COMPLETE · RED EDGE = FOLLOWING", F.complete(p), #F.order)
	local id, f, def = sel, F.files[sel], Content.enemies[sel]
	local pct, met, beaten = F.percent(p, id), F.has(p, id, "met"), F.has(p, id, "beaten")
	name.Text, name.TextColor3 = met and F.name(id):upper() or "?????", C.ink
	under.Text = (met and (def.sub or "AN UNDERLING") or "NOT MET YET"):upper() .. (pct >= 100 and " · " .. f.title or "")
	pctL.Text = pct .. "%"
	fill.BackgroundColor3 = pct >= 100 and C.gold or C.sylladex
	S.tween(fill, 0.4, { Size = UDim2.fromScale(pct / 100, 1) })
	local key = F.PREFIX .. id
	opens.Text = pct >= 100 and "COMPLETE" or F.canFollow(id) and "FOLLOW THIS FILE AND THEY WILL FIND YOU" or ""
	follow.Visible = pct < 100 and F.canFollow(id)
	follow.Text = p.Track == key and "STOP FOLLOWING" or "FOLLOW THIS FILE"
	wear.Visible = pct >= 100
	wear.Text = p.Title == key and "TAKE TITLE OFF" or "WEAR THEIR TITLE"
	local list_ = F.pieces(id)
	for i, r in rowList do
		local d = list_[i]
		r.f.Visible = d ~= nil
		if d then fillRow(r, d, F.has(p, id, d.id), F.has(p, id, d.id) and F.known(p, id, d.id) or F.hint(p, id, d.id)) end
	end
	whisper.Visible, whisperT.Text, whispered.Text = pct >= 100, "THE LAST PAGE", f.page
	pays.Text = pct < 50 and "AT 50%: " .. F.STEPS[1].grist .. " GRIST" or pct < 100 and "AT 100%: " .. F.STEPS[2].grist .. " GRIST, THE LAST PAGE AND A TITLE" or ""
	talk.Visible, viewLost.Visible = false, not met
	viewName.Text = met and "" or "NOT MET YET"
	view.ImageColor3 = beaten and C.white or P.void -- only a shape until then, like the Trophy Hall
	if thing and (thing.id ~= "foe_" .. id or not met) then thing.m:Destroy() thing = nil end
end
local function paintAnc(p)
	local done = 0
	for id, t in ancTiles do
		local pct, met = An.percent(p, id), An.has(p, id, "found")
		if pct >= 100 then done += 1 end
		t.q.Visible, t.sign.Visible = not met, met
		t.fill.Size, t.fill.BackgroundColor3 = UDim2.fromScale(pct / 100, 1), pct >= 100 and C.gold or C.ink
		local on = p.Track == An.PREFIX .. id
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = (id == sel or on) and 4 or 2, on and C.danger or C.ink
	end
	tally.Text = string.format("%d OF %d FILES COMPLETE · RED EDGE = FOLLOWING", done, #An.order)
	local id, a = sel, An.list[sel]
	local pct, met, told, key = An.percent(p, id), An.has(p, id, "found"), An.told(p, id), An.PREFIX .. id
	name.Text, name.TextColor3 = met and a.name:upper() or "?????", met and ink(a.color) or C.ink
	under.Text = met and a.role .. (pct >= 100 and " · " .. a.title or "") or "NOT DISCOVERED"
	pctL.Text = pct .. "%"
	fill.BackgroundColor3 = pct >= 100 and C.gold or C.sylladex
	S.tween(fill, 0.4, { Size = UDim2.fromScale(pct / 100, 1) })
	opens.Text = pct >= 100 and "HEIRLOOM: " .. a.heirloom.name:upper() or told and "FOLLOW THIS FILE AND YOUR NEXT SESSION GOES THERE" or ""
	follow.Visible, follow.Text = told and pct < 100, p.Track == key and "STOP FOLLOWING" or "FOLLOW THIS FILE"
	wear.Visible, wear.Text = pct >= 100, p.Title == key and "TAKE TITLE OFF" or "WEAR THEIR TITLE"
	carry.Visible, carry.Text = pct >= 100, p.Heirloom == id and "PUT HEIRLOOM AWAY" or "CARRY HEIRLOOM"
	for i, r in rowList do
		local d = An.pieces[i]
		r.f.Visible = d ~= nil and (met or i == 1)
		if not r.f.Visible then continue end
		local has = An.has(p, id, d.id)
		fillRow(r, d, has, has and An.known(p, id, d.id) or d.id == "found" and not told and "Nobody has told you anything about this one. Somebody in the archive might, once you know them better." or An.hint(p, id, d.id, Content.floors))
	end
	whisper.Visible, whisperT.Text, whispered.Text = met, "HEIRLOOM: " .. a.heirloom.name:upper(), a.heirloom.text .. (pct >= 100 and " Yours from the start of every session while you carry it." or " For finishing this file.")
	pays.Text = pct < 50 and "AT 50%: " .. An.STEPS[1].grist .. " GRIST" or pct < 100 and "AT 100%: " .. An.STEPS[2].grist .. " GRIST, A TITLE AND THE HEIRLOOM" or ""
	talk.Visible, viewLost.Visible = false, not met
	viewName.Text = met and "" or "NOT DISCOVERED"
	view.ImageColor3 = An.has(p, id, "won") and C.white or P.void
	if thing and (thing.id ~= "anc_" .. id or not met) then thing.m:Destroy() thing = nil end
end
local function paint()
	local p = UI.profile
	if not p or not p.Files then return end
	grid.Visible, gridF.Visible, gridA.Visible = page == "cast", page == "foes", page == "anc"
	carry.Visible = false
	wear.Size, wear.Position = O(158, page == "anc" and 26 or 36), O(W - 16 - 158, page == "anc" and 6 or 12) -- an ancestor's file has two buttons there
	visit.Visible = page == "anc" and not me:GetAttribute("Run") and not me:GetAttribute("Match") and not me:GetAttribute("Archive") and not behind.Visible
	local a = page == "anc" and An.has(p, sel, "won") and An.list[sel]
	viewBack.BackgroundColor3 = a and hex(a.color):Lerp(hex(a.glow), 0.35) or P.dream:Lerp(P.dusk, 0.45) -- their picture, once it is earned
	for k, b in tabs do
		b.BackgroundColor3, b.TextColor3 = k == page and C.ink or C.paper, k == page and C.paper or C.ink
		b:SetAttribute("Base", b.BackgroundColor3:ToHex())
	end
	god.Visible = false
	if page == "foes" then return paintFoe(p) elseif page == "anc" then return paintAnc(p) end
	view.ImageColor3 = C.white
	eye.CFrame = CFrame.lookAt(Vector3.new(0, 0.5, -6.2), Vector3.zero)
	for id, t in tiles do
		local pct, own = R.percent(p, id), p.Owned[id .. "_O"]
		local col = own and hex(Characters.list[id].color) or C.paper
		t.b.BackgroundColor3 = col
		t.b:SetAttribute("Base", col:ToHex())
		t.init.TextColor3 = own and S.onColor(col) or ink(Characters.list[id].color)
		t.fill.Size, t.fill.BackgroundColor3 = UDim2.fromScale(pct / 100, 1), pct >= 100 and C.gold or C.ink
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = (id == sel or p.Track == id) and 4 or 2, p.Track == id and C.danger or C.ink
	end
	tally.Text = string.format("%d OF %d FILES COMPLETE · RED EDGE = FOLLOWING", R.complete(p), #Characters.order)
	local id, c, f = sel, Characters.list[sel], R.files[sel]
	local pct = R.percent(p, id)
	name.Text, name.TextColor3 = c.name:upper(), ink(c.color)
	under.Text = c.classpect:upper() .. (pct >= 100 and " · " .. f.title or "")
	pctL.Text = pct .. "%"
	fill.BackgroundColor3 = pct >= 100 and C.gold or C.sylladex
	S.tween(fill, 0.4, { Size = UDim2.fromScale(pct / 100, 1) })
	local lock = R.lock(p, id, "O")
	opens.Text = p.Owned[id .. "_O"] and (c.forms.GT and not As.risen(p, id) and "GOD TIER: " .. As.say(p, id, As.next(p, id)) or "ALCHEMIZED"):upper()
		or ((lock and "TO ALCHEMIZE THEM: " .. lock or "READY TO ALCHEMIZE") .. (c.need and " · " .. c.need.text or "")):upper()
	paintGod(p, id)
	follow.Visible = pct < 100 or As.wanting(p, id) -- the place they rise is on their floor
	follow.Text = p.Track == id and "STOP FOLLOWING" or "FOLLOW THIS FILE"
	wear.Visible = pct >= 100 and not follow.Visible
	wear.Text = p.Title == id and "TAKE TITLE OFF" or "WEAR THEIR TITLE"
	for i, d in R.pieces do
		local has = R.has(p, id, d.id)
		rowList[i].f.Visible = true
		fillRow(rowList[i], d, has, has and known(id, d.id) or hint(p, id, d.id), has and d.id == "talk" and ink(c.color) or nil)
	end
	whisper.Visible, whisperT.Text, whispered.Text = pct >= 75, "BETWEEN YOU AND THEM", R.quirk(id, f.secret)
	pays.Text = ""
	for _, step in R.STEPS do
		if step.at > pct then pays.Text = string.format("AT %d%%: %d GRIST%s", step.at, step.grist, EXTRA[step.at] or "") break end
	end
	local ask = R.has(p, id, "item") and not R.has(p, id, "talk")
	talk.Visible = ask
	if ask then
		asks.Text = c.initials .. ": " .. R.quirk(id, f.ask[1])
		local answers = R.choices(id)
		for i, b in says do b.Text = answers[i] end
	end
	local found = R.has(p, id, "item")
	viewLost.Visible, viewName.Text = not found, found and f.item[1] or "NOT FOUND YET"
	if thing and (thing.id ~= id or not found) then thing.m:Destroy() thing = nil end
	if found and not thing then thing = { id = id, m = Keepsakes.build(id, CFrame.new(), view) } end
end
show = function(id)
	sel = id
	msg.Text = ""
	list.CanvasPosition = Vector2.zero
	paint()
end
function Files.open(id)
	local p = UI.profile
	local foe, anc = not id and p and F.of(p.Track), An.of(id) or not id and p and An.of(p.Track)
	page = anc and "anc" or foe and "foes" or "cast"
	UI.present(window)
	show(anc or foe or id or p and (p.Track or p.Selected) or "john")
	Audio.play("select", 0.7)
end
function Files.isOpen() return window.Visible end
UI.openFile = Files.open
RunService.RenderStepped:Connect(function()
	if not window.Visible then return end
	if page ~= "cast" then
		local p, body_, L = UI.profile, thing and thing.m, page == "anc" and An or F
		local met = p and L.has(p, sel, page == "anc" and "found" or "met")
		if met and not thing and Creatures.built(sel, 1) then
			body_ = U.new(sel, 1)
			body_:PivotTo(CFrame.new())
			body_.Parent = ring
			local x = page == "anc" and An.size[sel] or Exhibits.byId[sel]
			local r = math.max(x.h, x.w * 0.7)
			thing = { id = (page == "anc" and "anc_" or "foe_") .. sel, m = body_ }
			eye.CFrame = CFrame.lookAt(Vector3.new(0, x.h * 0.56, -r * 2.5), Vector3.new(0, x.h * 0.44, 0))
		end
		if body_ then body_:PivotTo(CFrame.Angles(0, math.sin(os.clock() * 0.6) * 0.8, 0)) end
		if met then viewName.Text = not body_ and "LOADING" or L.has(p, sel, page == "anc" and "won" or "beaten") and "" or page == "anc" and "THEIR PAGE IS STILL OPEN" or "MET, NOT BEATEN" end
		return
	end
	if thing then thing.m:PivotTo(CFrame.Angles(0.12, math.sin(os.clock() * 0.7) * 0.9, 0)) end
end)

------------------------------------------------------------------ the slip under the objective
local slip = new("Frame", { Name = "FileSlip", Size = O(540, 22), AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, 96), BackgroundColor3 = P.void, BackgroundTransparency = 0.12, BorderSizePixel = 0, Visible = false, Parent = UI.gui }, { S.border(P.cyan, 2) })
local slipT = text({ Text = "", Size = U2(1, -16, 1, 0), Position = O(8, 0), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 11, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = slip })
Kit.bigger(slip, 1.25)
Kit.sized(function() slip.Position = U2(0.5, 0, 0, Kit.short() and 112 or 96) end)
local function note()
	local s = me:GetAttribute("FileNote")
	slip.Visible, slipT.Text = s ~= nil and not UI.bossBar.Visible and not Kit.brawl(), s or "" -- a boss's name hangs in the same place, and nobody reads it while blows fall
end
Kit.onBrawl(note)
UI.bossBar:GetPropertyChangedSignal("Visible"):Connect(note)
me:GetAttributeChangedSignal("FileNote"):Connect(note)
note()

------------------------------------------------------------------ echoes
local function echo(mark)
	local id = mark:GetAttribute("Id")
	local d = Dolls.get(id, "O")
	if not d or not mark.Parent then return end
	local function place() if mark.Parent then Dolls.put(d, mark.CFrame, workspace) end end
	place()
	Dolls.silhouette(d, true, P.void, P.cyan)
	local tag = new("BillboardGui", { Name = "EchoTag", Size = O(230, 34), StudsOffsetWorldSpace = Vector3.new(0, 7, 0), MaxDistance = 90, LightInfluence = 0, ResetOnSpawn = false, Adornee = mark, Parent = me.PlayerGui },
		{ text({ Name = "T", Text = "", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 20, TextColor3 = P.cyan }) })
	new("UIStroke", { Color = P.void, Thickness = 2.5, Parent = tag.T })
	Kit.onBrawl(function() tag.MaxDistance = Kit.brawl() and 26 or 90 end) -- in a fight only beside it, where beating somebody counts
	local function count() tag.T.Text = mark:GetAttribute("Settled") and Characters.list[id].name:upper() or string.format("%s'S ECHO %d/%d", firstName(id), mark:GetAttribute("Near") or 0, R.ECHO_KILLS) end
	count()
	local combo = 0
	mark:GetAttributeChangedSignal("Near"):Connect(count)
	mark:GetAttributeChangedSignal("Strike"):Connect(function()
		place()
		combo = combo % 3 + 1
		Dolls.pose(d, require(script.Parent.Poses).attack(Characters.list[id].weapon, combo), 0.5)
	end)
	mark:GetAttributeChangedSignal("Settled"):Connect(function() -- the outline goes, and there they are
		count()
		tag.T.TextColor3 = P.paper
		Dolls.silhouette(d, false)
		Dolls.pose(d, "show_" .. Characters.list[id].idle, 5)
		Audio.play("select")
	end)
	mark.AncestryChanged:Connect(function()
		if mark.Parent then return end
		tag:Destroy()
		Dolls.silhouette(d, false)
		if d.model.Parent == workspace then Dolls.remove(d) end
	end)
end
CollectionService:GetInstanceAddedSignal("FileEcho"):Connect(function(m) task.spawn(echo, m) end)
for _, m in CollectionService:GetTagged("FileEcho") do task.spawn(echo, m) end

------------------------------------------------------------------ a finished file
Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "openfile" then return Files.open(d.id) end
	if kind ~= "fileDone" then return end
	local c, foe, anc = Characters.list[d.id], F.of(d.id), An.of(d.id)
	Audio.play("impact", 0.7)
	if anc then UI.title("ARCHIVE COMPLETE: " .. An.list[anc].short, An.list[anc].title, "E7C94B", 4)
	elseif foe then UI.title("FILE COMPLETE: " .. F.name(foe):upper(), F.files[foe].title, "E7C94B", 4)
	else UI.title(c.name:upper() .. "'S FILE IS COMPLETE", R.files[d.id].title, c.color, 4) end
end)

UI.onFiles = paint -- UI calls it with every new profile
paint()
return Files
