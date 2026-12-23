--[[ Trollian's window: who is on this server and the party you are in, the boards, the week's and the holidays' goals with the count everybody adds to, badges,
and the card others see when they look you up. shared/Social has the rules, server/Social and server/Party decide. Also the slips at the side: somebody
asks you into a party, the leader is on a gate, a badge is yours. And the boards as they hang on the terminal in the lobby. ]]

local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Progress = require(Shared.Progress)
local Skins = require(Shared.Skins)
local K = require(Shared.Social)
local Shop = require(Shared.Shop)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, TOP, RIGHT = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top, Enum.TextXAlignment.Right
local U2, O = UDim2.new, UDim2.fromOffset
local W, H = 1000, 612
local Trollian = {}

local gui = new("ScreenGui", { Name = "Trollian", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "TROLLIAN", C.danger, function() UI.close() end)
window.Name, body.Name = "TrollianWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("trollian", window)

local paint
local msg = text({ Text = "", Size = O(W - 40, 16), Position = O(16, 566), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = body })
local function tell(ok, m) msg.Text, msg.TextColor3 = type(m) == "string" and m:upper() or "", ok and C.health or C.danger Audio.play(ok and "select" or "deny") end
local function ready(p) return p and p.Stats and p.Badges ~= nil end
local function lit(b, on) -- a button that is the chosen one
	b.BackgroundColor3, b.TextColor3 = on and C.ink or C.paper, on and C.paper or C.ink
	b:SetAttribute("Base", b.BackgroundColor3:ToHex())
end
local function scroller(props)
	props.BackgroundTransparency, props.BorderSizePixel, props.ScrollBarThickness, props.ScrollBarImageColor3 = 1, 0, 6, C.ink
	props.AutomaticCanvasSize, props.CanvasSize = Enum.AutomaticSize.Y, UDim2.new()
	return new("ScrollingFrame", props, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
end
local function face(id) return "rbxthumb://type=AvatarHeadShot&w=150&h=150&id=" .. math.max(id, 1) end

------------------------------------------------------------------ the pages
local TABS, SHORT = { "here", "boards", "week", "badges", "card" }, { here = "WHO'S HERE", boards = "THE BOARDS", week = "THIS WEEK", badges = "BADGES", card = "YOUR CARD" }
local tab, tabs, pages = "here", {}, {}
for i, id in TABS do
	pages[id] = new("Frame", { Name = "Page_" .. id, Size = O(W - 28, 512), Position = O(14, 50), BackgroundTransparency = 1, Visible = false, Parent = body })
	tabs[id] = S.button({ Name = "Tab_" .. id, Text = SHORT[id], Size = O(184, 30), Position = O(14 + (i - 1) * 194, 12), TextSize = 13 }, function() Audio.play("hover") tab = id msg.Text = "" paint(true) end)
	tabs[id].Parent = body
	new("Frame", { Name = "New", Size = O(10, 10), Position = U2(1, -8, 0, -3), BackgroundColor3 = C.danger, BorderSizePixel = 0, Rotation = 45, Visible = false, ZIndex = 3, Parent = tabs[id] }, { S.border() })
end

------------------------------------------------------------------ a card
local PATTERN = { -- drawn in flat pieces, in the darker of its two colours
	plain = function(f, col) new("Frame", { Size = U2(1, 0, 0, 14), Position = U2(0, 0, 1, -14), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end,
	checks = function(f, col) for x = 0, 21 do for y = 0, 1 do if (x + y) % 2 == 0 then new("Frame", { Size = O(20, 20), Position = O(x * 20, 104 + y * 20), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end end end,
	dots = function(f, col) for i = 0, 34 do local s = 4 + (i * 7) % 4 * 3 new("Frame", { Size = O(s, s), Position = O((i * 137) % 420, (i * 59) % 136), Rotation = 45, BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end,
	slashes = function(f, col) for i = 0, 8 do new("Frame", { Size = O(18, 260), Position = O(150 + i * 38, -60), Rotation = 24, BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end,
	bars = function(f, col) for i = 0, 10 do new("Frame", { Size = U2(0, 14, 0, 30 + (i * 53) % 90), Position = U2(0, 8 + i * 40, 1, 0), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end,
}
local function token(parent, id, size, at, z) -- a badge: its sign on a square stood on its corner
	local b = K.badge[id]
	local col = hex(b.color)
	local f = new("Frame", { Name = "Token", Size = O(size, size), Position = at, BackgroundTransparency = 1, ZIndex = z, Parent = parent })
	new("Frame", { Size = UDim2.fromScale(0.72, 0.72), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z, Parent = f }, { S.border() })
	text({ Text = b.glyph, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = size * 0.5, TextColor3 = S.onColor(col), ZIndex = (z or 1) + 1, Parent = f })
	return f
end
local CW, CH = 424, 372
local function cardFrame(parent, at) -- returns the frame and a function that writes somebody on it
	local f = new("Frame", { Name = "Card", Size = O(CW, CH), Position = at, BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = parent }, { S.border(nil, 4) })
	local top = new("Frame", { Size = O(CW, 144), BorderSizePixel = 0, ClipsDescendants = true, Parent = f })
	local pat = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = top })
	new("Frame", { Size = U2(1, 0, 0, 3), Position = O(0, 144), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 3, Parent = f })
	local pic = new("ImageLabel", { Size = O(112, 112), Position = O(16, 16), BackgroundColor3 = C.paper, BorderSizePixel = 0, ZIndex = 3, Parent = f }, { S.border(nil, 3) })
	local back = new("Frame", { Size = O(CW - 156, 62), Position = O(142, 16), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 3, Parent = f })
	local name = text({ Text = "", Size = U2(1, -20, 0, 32), Position = O(10, 4), FontFace = S.COMIC, TextSize = 28, TextColor3 = C.white, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4, Parent = back })
	local under = text({ Text = "", Size = U2(1, -20, 0, 16), Position = O(10, 38), FontFace = S.BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = P.green, ZIndex = 4, Parent = back })
	local pins = new("Frame", { Size = O(CW - 156, 52), Position = O(142, 84), BackgroundTransparency = 1, ZIndex = 3, Parent = f })
	local line = text({ Text = "", Size = O(CW - 32, 18), Position = O(16, 154), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	local cells = {}
	for i, s in K.STATS do
		local c, r = (i - 1) % 3, (i - 1) // 3
		local cell = new("Frame", { Size = O(126, 42), Position = O(16 + c * 133, 178 + r * 47), BackgroundColor3 = (c + r) % 2 == 0 and C.paper or C.page, BorderSizePixel = 0, Parent = f })
		text({ Text = s[1], Size = U2(1, -12, 0, 12), Position = O(6, 4), FontFace = S.BOLD, TextSize = 10, TextColor3 = C.dim, Parent = cell })
		cells[i] = text({ Text = "", Size = U2(1, -12, 0, 24), Position = O(6, 16), FontFace = S.COMIC, TextSize = 22, Parent = cell })
	end
	local drawn
	return f, function(d)
		f.Visible = d ~= nil
		if not d then return end
		local b = K.back[d.back] or K.back.plain
		if drawn ~= b then
			drawn = b
			pat:ClearAllChildren()
			top.BackgroundColor3 = hex(b.color)
			PATTERN[b.pattern](pat, hex(b.dark))
		end
		pic.Image = face(d.id)
		name.Text, under.Text = d.name:upper(), "RUNG " .. d.rung .. (d.title and " · " .. d.title:upper() or "")
		pins:ClearAllChildren()
		for i, id in d.pins do token(pins, id, 48, O((i - 1) * 56, 2), 4) end
		line.Text = string.format("PLAYING %s%s · %d OF %d BADGES", d.handle, d.form == "GT" and ", GOD TIER" or "", d.badges, #K.badges)
		for i, v in d.stats do cells[i].Text = tostring(v) end
	end
end

------------------------------------------------------------------ who's here
local here = pages.here
local list = scroller({ Name = "List", Size = O(512, 398), Position = O(0, 0), Parent = here })
local cardF, showCard = cardFrame(here, O(536, 3))
local lookAt = me
local function ask(what, uid) local ok, m = UI.request("party", what, uid) tell(ok, m) paint() return ok end
local friend = {} -- user id -> true or false, asked once
local rows = {}
local function row(pl)
	local f = S.button({ Name = "P" .. pl.UserId, Text = "", Size = O(494, 58) }, function() lookAt = pl paint(true) end)
	f.Parent = list
	new("ImageLabel", { Size = O(46, 46), Position = O(6, 6), BackgroundColor3 = C.page, BorderSizePixel = 0, Image = face(pl.UserId), Parent = f }, { S.border() })
	local r = { f = f, name = text({ Text = "", Size = O(260, 24), Position = O(62, 6), FontFace = S.COMIC, TextSize = 21, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }),
		line = text({ Text = "", Size = O(260, 16), Position = O(62, 32), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }),
		tag = text({ Text = "", Size = O(62, 16), Position = O(326, 21), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, BackgroundTransparency = 0, Parent = f }) }
	r.act = S.button({ Name = "Act", Text = "", Size = O(90, 34), Position = O(396, 12), TextSize = 12 }, function()
		local mine = me:GetAttribute("Party")
		if pl == me then ask("leave") elseif mine and pl:GetAttribute("Party") == mine then ask("kick", pl.UserId) else ask("invite", pl.UserId) end
	end)
	r.act.Parent = f
	if pl ~= me and friend[pl.UserId] == nil then
		friend[pl.UserId] = false
		task.spawn(function() local ok, is = pcall(me.IsFriendsWithAsync, me, pl.UserId) friend[pl.UserId] = ok and is or false paint() end)
	end
	return r
end
local partyL = text({ Text = "", Size = O(512, 34), Position = O(3, 408), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = here })
local go = S.button({ Name = "Go", Text = "GO TO THE LEADER'S GATE", Size = O(246, 38), Position = O(3, 450), TextSize = 13 }, function() if ask("go") then UI.close() end end, "command")
go.Parent = here
local invite = S.button({ Name = "Invite", Text = "", Size = O(246, 38), Position = O(260, 450), TextSize = 13 }, function() -- Roblox's own window for calling friends in
	local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, me)
	if not ok or not can then return tell(false, "Roblox won't let you invite anybody from here just now.") end
	pcall(SocialService.PromptGameInvite, SocialService, me)
end, "command")
S.setCommand(invite, "INVITE FRIENDS")
S.setCommand(go, "GO TO THE LEADER")
invite.Parent = here
local host = new("Frame", { Name = "Host", Size = O(CW + 4, 100), Position = O(536, 392), BackgroundTransparency = 1, Visible = false, Parent = here })
text({ Text = "THIS PRIVATE SERVER IS YOURS", Size = U2(1, 0, 0, 16), Position = O(2, 8), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = host })
S.button({ Name = "Call", Text = "CALL EVERYBODY", Size = O(206, 38), Position = O(2, 30), TextSize = 13 }, function() ask("call") end).Parent = host
local quiet = S.button({ Name = "Quiet", Text = "", Size = O(206, 38), Position = O(218, 30), TextSize = 13 }, function() ask("quiet") end)
quiet.Parent = host

local function doing(pl)
	if pl:GetAttribute("Run") then return "IN A SESSION" elseif pl:GetAttribute("Match") then return "IN A STRIFE" elseif pl:GetAttribute("Seeking") then return "LOOKING FOR A STRIFE" end
	return pl:GetAttribute("Handle") and "PLAYING " .. pl:GetAttribute("Handle") or "JUST ARRIVED"
end
local seen = {} -- the last card fetched of each
local function paintHere(fetch)
	local mine = me:GetAttribute("Party")
	local all, n = Players:GetPlayers(), 0
	for pl, r in rows do if not pl.Parent then r.f:Destroy() rows[pl] = nil end end
	table.sort(all, function(a, b)
		local x, y = a == me and 0 or mine and a:GetAttribute("Party") == mine and 1 or friend[a.UserId] and 2 or 3, b == me and 0 or mine and b:GetAttribute("Party") == mine and 1 or friend[b.UserId] and 2 or 3
		if x ~= y then return x < y end
		return a.DisplayName < b.DisplayName
	end)
	local lead
	for i, pl in all do
		local r = rows[pl] or row(pl)
		rows[pl] = r
		local with = mine ~= nil and pl:GetAttribute("Party") == mine
		if with then n += 1 if pl:GetAttribute("PartyLead") then lead = pl end end
		r.f.LayoutOrder = i
		r.name.Text, r.line.Text = pl.DisplayName:upper(), "RUNG " .. (pl:GetAttribute("Rung") or 1) .. " · " .. doing(pl)
		local tag = with and (pl:GetAttribute("PartyLead") and "LEADER" or "PARTY") or pl == me and "YOU" or friend[pl.UserId] and "FRIEND" or ""
		r.tag.Text, r.tag.Visible = tag, tag ~= ""
		r.tag.BackgroundColor3 = with and P.green or pl == me and C.page or C.pester
		r.act.Text = pl == me and "LEAVE" or with and "TAKE OUT" or "ASK ALONG"
		r.act.Visible = pl == me and mine ~= nil or pl ~= me and (with and me:GetAttribute("PartyLead") == true or not with)
		r.f.UIStroke.Thickness, r.f.UIStroke.Color = pl == lookAt and 4 or 2, pl == lookAt and C.danger or C.ink
	end
	partyL.Text = mine and string.format("A party of %d. When %s steps on a gate, everybody else is asked along, and in a strife between teams two of you are on one side.", n, lead == me and "you, its leader," or lead and lead.DisplayName or "its leader")
		or "Ask somebody along to start a party. It holds four, and it stays together from one session to the next."
	S.enable(go, mine ~= nil and lead ~= me)
	host.Visible = me:GetAttribute("Host") == true
	quiet.Text = workspace:GetAttribute("Quiet") and "INTRUDERS: OFF" or "INTRUDERS: ON"
	if not lookAt.Parent then lookAt = me fetch = true end
	showCard(seen[lookAt])
	if fetch then
		local pl = lookAt
		task.spawn(function()
			local ok, d = UI.request("card", pl.UserId)
			if not ok then task.wait(0.3) ok, d = UI.request("card", pl.UserId) end
			if ok then seen[pl] = d if pl == lookAt then showCard(d) end end
		end)
	end
end

------------------------------------------------------------------ the boards
local boards = pages.boards
local board, got = "xp", {}
local boardB = {}
for i, b in K.boards do
	boardB[b.id] = S.button({ Name = "Board_" .. b.id, Text = b.name, Size = O(220, 48), Position = O(3, 3 + (i - 1) * 58), TextSize = 14 }, function() board = b.id Audio.play("hover") paint(true) end)
	boardB[b.id].Parent = boards
	new("Frame", { Size = U2(0, 6, 1, 0), BackgroundColor3 = hex(b.color), BorderSizePixel = 0, Parent = boardB[b.id] })
end
local boardNote = text({ Text = "", Size = O(218, 120), Position = O(3, 360), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = boards })
local boardF = new("Frame", { Size = O(732, 500), Position = O(240, 3), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = boards }, { S.border() })
local boardT = text({ Text = "", Size = O(560, 40), Position = O(16, 6), FontFace = S.COMIC, TextSize = 32, TextColor3 = C.white, Parent = boardF })
local boardL = scroller({ Name = "Rows", Size = O(724, 444), Position = O(4, 52), Parent = boardF })
boardL.ScrollBarImageColor3 = C.paper
boardL.UIListLayout.Padding = UDim.new(0, 4)
local empty = text({ Text = "", Size = O(700, 60), Position = O(16, 200), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 14, TextColor3 = C.page, TextWrapped = true, Parent = boardF })
local MEDAL = { "F2C84B", "C9C4D8", "C87A3A" }
local function by(id) for _, b in K.boards do if b.id == id then return b end end end
local function paintBoard(fetch)
	for id, b in boardB do lit(b, id == board) end
	local b, d = by(board), got[board]
	boardT.Text, boardT.TextColor3 = b.name, hex(b.color):Lerp(C.white, 0.45)
	for _, x in boardL:GetChildren() do if x:IsA("GuiObject") then x:Destroy() end end
	empty.Text = not d and "FETCHING IT..." or #d.rows == 0 and "NOBODY YET. IT COULD BE YOU." or ""
	for i, r in d and d.rows or {} do
		local mine = r.id == me.UserId
		local f = new("Frame", { Size = O(708, 44), LayoutOrder = i, BackgroundColor3 = mine and P.green or i % 2 == 0 and hex("1D1A2C") or P.dusk, BorderSizePixel = 0, Parent = boardL })
		local ink = mine and C.ink or C.white
		text({ Text = tostring(i), Size = O(50, 44), Position = O(4, 0), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = i < 4 and 30 or 22, TextColor3 = not mine and MEDAL[i] and hex(MEDAL[i]) or ink, Parent = f })
		new("ImageLabel", { Size = O(36, 36), Position = O(58, 4), BackgroundColor3 = C.page, BorderSizePixel = 0, Image = face(r.id), Parent = f })
		text({ Text = r.name, Size = O(380, 44), Position = O(106, 0), FontFace = S.BOLD, TextSize = 16, TextColor3 = ink, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		text({ Text = b.show and b.show(r.value) or tostring(r.value), Size = O(200, 44), Position = O(496, 0), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 24, TextColor3 = ink, Parent = f })
	end
	boardNote.Text = d and (d.live and "Everybody who has ever played, on every server. It is brought up to date every few minutes." or "Only who is on this server: nothing is being kept while the game isn't out.") or ""
	if fetch then
		local id = board
		task.spawn(function()
			local ok, r = UI.request("board", id)
			if not ok then task.wait(0.3) ok, r = UI.request("board", id) end
			if ok then got[id] = r if board == id and tab == "boards" then paintBoard() end end
		end)
	end
end

------------------------------------------------------------------ this week
local week = pages.week
local left = text({ Text = "", Size = O(600, 18), Position = O(3, 2), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, Parent = week })
local goalF = {}
for i = 1, 5 do -- three for the week in a row, two for a holiday under them
	local holiday = i > 3
	local w = holiday and 478 or 316
	local f = new("Frame", { Size = O(w, 136), Position = O(3 + (holiday and (i - 4) * 488 or (i - 1) * 325), holiday and 196 or 24), BackgroundColor3 = C.paper, BorderSizePixel = 0, Parent = week }, { S.border() })
	local g = { f = f, bar = new("Frame", { Size = U2(1, 0, 0, 6), BackgroundColor3 = holiday and C.danger or C.grist, BorderSizePixel = 0, Parent = f }),
		name = text({ Text = "", Size = U2(1, -24, 0, 44), Position = O(12, 14), FontFace = S.COMIC, TextSize = 20, TextWrapped = true, TextYAlignment = TOP, Parent = f }),
		num = text({ Text = "", Size = O(100, 14), Position = O(12, 78), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = f }) }
	local track = new("Frame", { Size = U2(1, -24, 0, 10), Position = O(12, 62), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = f })
	g.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.grist, BorderSizePixel = 0, Parent = track })
	g.act = S.button({ Name = "Goal" .. i, Text = "", Size = O(168, 34), Position = U2(1, -180, 1, -46), TextSize = 13 }, function() tell(UI.request("claim", g.kind, g.id)) paint() end)
	g.act.Parent = f
	goalF[i] = g
end
local holidayL = text({ Text = "", Size = O(960, 18), Position = O(3, 172), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, Parent = week })
local all = new("Frame", { Size = O(966, 154), Position = O(3, 350), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = week }, { S.border() })
text({ Text = "EVERYBODY, TOGETHER", Size = O(420, 34), Position = O(16, 6), FontFace = S.COMIC, TextSize = 28, TextColor3 = P.green, Parent = all })
local allN = text({ Text = "", Size = O(420, 40), Position = O(530, 4), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 38, TextColor3 = C.white, Parent = all })
local allT = new("Frame", { Size = O(934, 18), Position = O(16, 52), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Parent = all })
local allF = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = allT })
local marks = {}
for i, s in K.TOGETHER.steps do -- the four steps stand evenly, whatever they are
	new("Frame", { Size = O(3, 26), Position = U2(i / 4, -3, 0, -4), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 3, Parent = allT })
	marks[i] = text({ Text = string.format("%d · +%d GRIST", s, K.TOGETHER.rewards[i]), Size = O(230, 14), Position = O(16 + 934 * i / 4 - 232, 76), TextXAlignment = RIGHT, FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.page, Parent = all })
end
local allS = text({ Text = "", Size = O(730, 34), Position = O(16, 102), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.page, Parent = all })
local allB = S.button({ Name = "Together", Text = "", Size = O(188, 38), Position = O(762, 104), TextSize = 13 }, function() tell(UI.request("claim", "together")) paint() end)
allB.Parent = all
local total, live = 0, false
local function along(n) -- how far along the bar a count is
	local prev = 0
	for i, s in K.TOGETHER.steps do if n < s then return (i - 1 + (n - prev) / (s - prev)) / 4 end prev = s end
	return 1
end
local function green(b, on) b.BackgroundColor3 = on and P.green or C.paper b:SetAttribute("Base", b.BackgroundColor3:ToHex()) b.Active = on b.TextColor3 = on and C.ink or C.dim end
local function paintWeek(p, fetch)
	local s = K.weekLeft()
	left.Text = string.format("THE SAME THREE FOR EVERYBODY. NEW ONES IN %d DAYS AND %d HOURS", s // 86400, s % 86400 // 3600)
	local holiday = K.holiday()
	holidayL.Text = holiday and Skins.seasons[holiday].name .. " · " .. Skins.seasons[holiday].when:upper() or "NO HOLIDAY JUST NOW. THERE ARE FOUR IN A YEAR, AND EACH BRINGS TWO MORE AND ITS OWN CLOTHES"
	local goals = K.goals(p)
	for i, g in goalF do
		local d = goals[i]
		g.f.Visible = d ~= nil
		if not d then continue end
		g.kind, g.id = d.kind, d.id
		g.name.Text, g.num.Text = d.text:upper(), d.have .. " OF " .. d.need
		g.fill.Size, g.fill.BackgroundColor3 = UDim2.fromScale(d.have / d.need, 1), d.done and C.health or C.grist
		g.act.Text = d.claimed and "COLLECTED" or (d.done and "COLLECT " or "") .. d.reward .. " GRIST"
		green(g.act, d.done and not d.claimed)
	end
	allN.Text = tostring(total)
	S.tween(allF, 0.5, { Size = UDim2.fromScale(along(total), 1) })
	local owed = K.togetherOwed(p, total)
	local step, mine = K.togetherStep(total), p.Week and p.Week.prog.kills or 0
	for i, m in marks do m.TextColor3 = i <= step and P.green or C.page end
	allS.Text = string.format("Underlings beaten this week by everybody%s. %s", live and ", on every server" or " on this server",
		mine >= K.TOGETHER.share and string.format("You beat %d of them, so every step that is reached pays you.", mine) or string.format("Beat %d of them yourself and every step that is reached pays you. That's %d so far.", K.TOGETHER.share, mine))
	allB.Text = owed > 0 and "COLLECT " .. owed .. " GRIST" or (p.Week and p.Week.together or 0) >= #K.TOGETHER.steps and "ALL COLLECTED" or "NOTHING YET"
	green(allB, owed > 0)
	if fetch then
		task.spawn(function()
			local ok, d = UI.request("week")
			if ok then total, live = d.total, d.live if tab == "week" and UI.profile then paintWeek(UI.profile) end end
		end)
	end
end

------------------------------------------------------------------ badges
local badges = pages.badges
local badgeN = text({ Text = "", Size = O(960, 18), Position = O(3, 0), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, Parent = badges })
local badgeT = {}
for i, b in K.badges do
	local c, r = (i - 1) % 4, (i - 1) // 4
	local f = S.button({ Name = "Badge_" .. b.id, Text = "", Size = O(236, 72), Position = O(3 + c * 244, 24 + r * 81) }, function() tell(UI.request("face", "pin", b.id)) paint() end)
	f.Parent = badges
	badgeT[b.id] = { f = f, token = token(f, b.id, 56, O(6, 8)), name = text({ Text = b.name, Size = O(164, 20), Position = O(68, 8), FontFace = S.COMIC, TextSize = 17, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }),
		line = text({ Text = b.text, Size = O(164, 38), Position = O(68, 28), FontFace = S.CLEAN, TextSize = 12, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = f }) }
end
local function paintBadges(p)
	local on, n = K.face(p).pins, 0
	for _, b in K.badges do
		local t, has = badgeT[b.id], K.wears(p, b.id)
		if has then n += 1 end
		local col = has and C.white or C.page
		t.f.BackgroundColor3 = col
		t.f:SetAttribute("Base", col:ToHex())
		for _, x in t.token:GetDescendants() do
			if x:IsA("Frame") then x.BackgroundColor3 = has and hex(b.color) or C.dim:Lerp(C.page, 0.5) elseif x:IsA("TextLabel") then x.TextColor3 = has and S.onColor(hex(b.color)) or C.page end
		end
		local pinned = table.find(on, b.id) ~= nil
		t.f.UIStroke.Thickness, t.f.UIStroke.Color = pinned and 4 or 2, pinned and C.danger or C.ink
		local have = has and b.text or string.format("%s %d of %d.", b.text, math.min(Progress.stat(p, b.stat), b.n), b.n)
		t.line.Text = pinned and "ON YOUR CARD. " .. b.text or have
	end
	badgeN.Text = string.format("%d OF %d. CLICK ONE THAT'S YOURS TO PUT IT ON YOUR CARD: THREE AT A TIME", n, #K.badges)
end

------------------------------------------------------------------ your card
local mineP = pages.card
local _, showMine = cardFrame(mineP, O(3, 3))
text({ Text = "What anybody sees who looks you up. Badges are put on from their own page, and the title is chosen in FILES.", Size = O(CW, 40), Position = O(3, 390), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = mineP })
local backF = new("ScrollingFrame", { Name = "Backs", Size = O(544, 502), Position = O(443, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink, CanvasSize = UDim2.new(), Parent = mineP })
local extras = S.button({ Name = "Extras", Text = "EXTRAS", Size = O(140, 36), Position = O(3, 440), TextSize = 13, Visible = false }, function() UI.openShop() end)
extras.Parent = mineP
local backB = {}
for i, b in K.backs do
	local c, r = (i - 1) % 2, (i - 1) // 2
	local f = S.button({ Name = "Back_" .. b.id, Text = "", Size = O(256, 90), Position = O(3 + c * 266, 3 + r * 100) }, function() local ok, m = UI.request("face", "back", b.id) tell(ok, m) paint(true) end)
	f.Parent = backF
	local art = new("Frame", { Size = U2(1, 0, 0, 48), BackgroundColor3 = hex(b.color), BorderSizePixel = 0, ClipsDescendants = true, Parent = f })
	local all_ = new("Frame", { Size = O(424, 144), Position = O(0, -96), BackgroundTransparency = 1, Parent = art })
	PATTERN[b.pattern](all_, hex(b.dark))
	backB[b.id] = { f = f, art = art, name = text({ Text = b.name, Size = O(240, 20), Position = O(10, 50), FontFace = S.COMIC, TextSize = 18, Parent = f }),
		line = text({ Text = "", Size = O(240, 14), Position = O(10, 71), FontFace = S.BOLD, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = C.dim, Parent = f }) }
end
local function paintMine(p, fetch)
	local now, seen_ = K.face(p), 0
	extras.Visible = UI.canShop()
	for _, b in K.backs do
		local t, has = backB[b.id], K.has(p, b.id)
		t.f.Visible = not b.own or has or Shop.selling(b.own)
		if t.f.Visible then seen_ += 1 end
		t.line.Text = now.back == b.id and "ON YOUR CARD" or has and "YOURS" or "COMES WITH " .. (b.own and Shop.item[b.own].name or K.badge[b.badge].name)
		t.line.TextColor3 = has and C.health or C.dim
		t.art.BackgroundTransparency = has and 0 or 0.6
		local col = has and C.white or C.page
		t.f.BackgroundColor3 = col
		t.f:SetAttribute("Base", col:ToHex())
		t.f.UIStroke.Thickness, t.f.UIStroke.Color = now.back == b.id and 4 or 2, now.back == b.id and C.danger or C.ink
	end
	backF.CanvasSize = O(0, math.ceil(seen_ / 2) * 100)
	showMine(seen[me])
	if fetch or not seen[me] then
		task.spawn(function()
			local ok, d = UI.request("card", me.UserId)
			if not ok then task.wait(0.3) ok, d = UI.request("card", me.UserId) end
			if ok then seen[me] = d showMine(d) end
		end)
	end
end

------------------------------------------------------------------ writing it all in
local function news(p) -- is there anything to collect on the week's page
	for _, g in K.goals(p) do if g.done and not g.claimed then return true end end
	return K.togetherOwed(p, total) > 0
end
function paint(fetch)
	local p = UI.profile
	if not ready(p) or not window.Visible then return end
	for id, b in tabs do lit(b, id == tab) pages[id].Visible = id == tab end
	tabs.week.New.Visible = news(p)
	if tab == "here" then paintHere(fetch) elseif tab == "boards" then paintBoard(fetch) elseif tab == "week" then paintWeek(p, fetch) elseif tab == "badges" then paintBadges(p) else paintMine(p, fetch) end
end
function Trollian.open(where)
	if where and pages[where] then tab = where end
	msg.Text = ""
	UI.present(window)
	paint(true)
	Audio.play("select", 0.7)
end
UI.openTrollian = Trollian.open
do
	local set = UI.setProfile
	function UI.setProfile(p, ...) local out = set(p, ...) paint() return out end
	local soon = false
	local function later() if soon or not window.Visible then return end soon = true task.delay(0.3, function() soon = false paint() end) end
	local function watch(pl) pl.AttributeChanged:Connect(function(a) if a == "Party" or a == "PartyLead" or a == "Run" or a == "Match" or a == "Handle" or a == "Rung" or a == "Host" then later() end end) later() end
	for _, pl in Players:GetPlayers() do watch(pl) end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(pl) seen[pl] = nil task.defer(later) end)
	workspace:GetAttributeChangedSignal("Quiet"):Connect(later)
end

------------------------------------------------------------------ the terminal in the lobby: a board at a time, the week, and the count. Asked for only by somebody near enough to read it
task.spawn(function()
	local function screen(name)
		local part
		for _ = 1, 60 do part = workspace:FindFirstChild(name, true) if part then break end task.wait(1) end
		return part and new("SurfaceGui", { Name = "Screen", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, Parent = part }), part
	end
	local g, part = screen("TrollianBoard") -- 560 by 440
	local w, a = screen("TrollianWeek"), screen("TrollianAll") -- 360 by 320
	if not (g and w and a) then return end
	local function line(parent, y, h, props) props.Size, props.Position, props.Parent = props.Size or U2(1, -32, 0, h), props.Position or O(16, y), parent return text(props) end
	local head = new("Frame", { Size = U2(1, 0, 0, 54), BackgroundColor3 = C.danger, BorderSizePixel = 0, Parent = g })
	local headT = line(head, 0, 54, { Text = "", FontFace = S.COMIC, TextSize = 40, TextColor3 = C.white })
	local rowsF = {}
	for i = 1, 8 do
		local f = new("Frame", { Size = O(544, 44), Position = O(8, 60 + (i - 1) * 47), BackgroundColor3 = i % 2 == 0 and hex("1D1A2C") or P.dusk, BorderSizePixel = 0, Parent = g })
		rowsF[i] = { f = f, n = line(f, 0, 44, { Text = i .. "", Size = O(44, 44), Position = O(4, 0), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 28, TextColor3 = MEDAL[i] and hex(MEDAL[i]) or C.white }),
			name = line(f, 0, 44, { Text = "", Size = O(300, 44), Position = O(56, 0), FontFace = S.BOLD, TextSize = 22, TextColor3 = C.white, TextTruncate = Enum.TextTruncate.AtEnd }),
			v = line(f, 0, 44, { Text = "", Size = O(170, 44), Position = O(364, 0), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 28, TextColor3 = P.green }) }
	end
	line(w, 6, 34, { Text = "THIS WEEK", FontFace = S.COMIC, TextSize = 32, TextColor3 = P.gold })
	local wl = {}
	for i = 1, 3 do
		wl[i] = { t = line(w, 48 + (i - 1) * 84, 44, { Text = "", FontFace = S.BOLD, TextSize = 17, TextWrapped = true, TextColor3 = C.white, TextYAlignment = Enum.TextYAlignment.Bottom }) }
		local track = new("Frame", { Size = O(328, 14), Position = O(16, 97 + (i - 1) * 84), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Parent = w })
		wl[i].f = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = P.gold, BorderSizePixel = 0, Parent = track })
	end
	line(a, 6, 34, { Text = "EVERYBODY, TOGETHER", FontFace = S.COMIC, TextSize = 32, TextColor3 = P.green })
	local an = line(a, 52, 100, { Text = "0", TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 96, TextColor3 = C.white })
	line(a, 156, 22, { Text = "UNDERLINGS THIS WEEK", TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 18, TextColor3 = C.page })
	local at = new("Frame", { Size = O(328, 26), Position = O(16, 200), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Parent = a })
	local af = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = at })
	local as = line(a, 240, 60, { Text = "", TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 18, TextWrapped = true, TextYAlignment = TOP, TextColor3 = P.green })
	local i = 0
	while part.Parent do
		if (workspace.CurrentCamera.CFrame.Position - part.Position).Magnitude < 110 and UI.profile and not me:GetAttribute("Run") then
			i = i % #K.boards + 1
			local b = K.boards[i]
			local ok, d = UI.request("board", b.id)
			if ok then
				got[b.id] = d
				headT.Text = b.name
				for k, r in rowsF do
					local e = d.rows[k]
					r.name.Text, r.v.Text = e and e.name or "", e and (b.show and b.show(e.value) or tostring(e.value)) or ""
					r.n.TextTransparency = e and 0 or 0.7
					r.name.TextColor3 = e and e.id == me.UserId and P.green or C.white
				end
			end
			for k, q in K.goals(UI.profile) do
				if wl[k] then wl[k].t.Text, wl[k].f.Size = q.text:upper() .. " · " .. q.have, UDim2.fromScale(q.have / q.need, 1) end
			end
			task.wait(0.5)
			local yes, now_ = UI.request("week")
			if yes then
				total, live = now_.total, now_.live
				an.Text = tostring(total)
				af.Size = UDim2.fromScale(along(total), 1)
				local step = K.togetherStep(total)
				as.Text = K.TOGETHER.steps[step + 1] and string.format("%d TO THE NEXT %d GRIST FOR EVERYBODY WHO HELPED", K.TOGETHER.steps[step + 1] - total, K.TOGETHER.rewards[step + 1]) or "ALL FOUR STEPS REACHED"
			end
		end
		task.wait(9)
	end
end)

------------------------------------------------------------------ slips at the side: asked along, the leader is on a gate, a badge
local slip = new("Frame", { Name = "Slip", Size = O(300, 92), Position = U2(1, 320, 0.5, 0), BackgroundColor3 = C.paper, BorderSizePixel = 0, Visible = false, ZIndex = 7, Parent = UI.gui }, { S.border(nil, 4) })
local slipBar = new("Frame", { Size = U2(0, 8, 1, 0), BorderSizePixel = 0, ZIndex = 7, Parent = slip })
local slipT = text({ Text = "", Size = O(272, 24), Position = O(18, 6), FontFace = S.COMIC, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8, Parent = slip })
local slipS = text({ Text = "", Size = O(272, 16), Position = O(18, 30), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8, Parent = slip })
local slipArt
local queue, now = {}, nil
local function nextSlip()
	if now or #queue == 0 then return end
	now = table.remove(queue, 1)
	local mine = now
	Kit.turn(slip)
	slipT.Text, slipS.Text, slipBar.BackgroundColor3 = mine.title, mine.line, hex(mine.color)
	slip.Yes.Visible, slip.No.Visible = mine.yes ~= nil, mine.yes ~= nil
	if mine.yes then slip.Yes.Text = mine.yes end
	slip.Size = O(300, mine.yes and 92 or 64)
	if slipArt then slipArt:Destroy() slipArt = nil end
	if mine.badge then slipArt = token(slip, mine.badge, 50, O(242, 7), 8) end
	slipT.Size, slipS.Size = O(mine.badge and 220 or 272, 24), O(mine.badge and 220 or 272, mine.badge and 28 or 16)
	slip.Visible, slip.Position = true, Kit.out(300, 0.5)
	Audio.play("select", 0.6)
	S.tween(slip, 0.3, { Position = Kit.home(300, slip.Size.Y.Offset, 0.5) })
	task.delay(mine.dur, function() if now == mine then Trollian.shut() end end)
end
function Trollian.shut()
	S.tween(slip, 0.25, { Position = Kit.out(300, 0.5) })
	local was = now
	task.delay(0.3, function() if now == was then now = nil slip.Visible = false Kit.over(slip) nextSlip() end end)
end
S.button({ Name = "Yes", Text = "", Size = O(132, 30), Position = O(18, 52), TextSize = 13, ZIndex = 8 }, function()
	local mine = now
	if not mine or not mine.go then return end
	mine.go()
	Trollian.shut()
end, "command").Parent = slip
S.button({ Name = "No", Text = "NOT NOW", Size = O(116, 30), Position = O(166, 52), TextSize = 13, ZIndex = 8 }, function() if now then Trollian.shut() end end).Parent = slip
local function drop(kind) for i = #queue, 1, -1 do if queue[i].kind == kind then table.remove(queue, i) end end if now and now.kind == kind then Trollian.shut() end end
me:GetAttributeChangedSignal("Party"):Connect(function() drop("ask") if not me:GetAttribute("Party") then drop("gate") end end) -- answered already
local function answer(...) local ok, m = UI.request(...) if not ok and m then UI.toast(m:upper(), "FF5A5A") end end
Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "opentrollian" then Trollian.open(d.tab)
	elseif kind == "partyask" then
		table.insert(queue, { kind = "ask", title = d.name:upper(), line = "ASKS YOU ALONG", color = "4AC925", yes = "JOIN THEM", dur = 20, go = function() answer("party", "accept", d.id) end })
		nextSlip()
	elseif kind == "partygate" then
		drop("gate")
		if d.gate and not me:GetAttribute("Run") and not me:GetAttribute("Match") then
			table.insert(queue, 1, { kind = "gate", title = d.name:upper() .. " IS ON GATE " .. d.gate, line = d.mode, color = "9FD8FF", yes = "GO THERE", dur = 25, go = function() answer("party", "go") end })
			nextSlip()
		end
	elseif kind == "badge" and K.badge[d.id] then
		table.insert(queue, { kind = "badge", title = K.badge[d.id].name, line = "A NEW BADGE FOR YOUR CARD", color = K.badge[d.id].color, badge = d.id, dur = 4 })
		nextSlip()
	end
end)

return Trollian
