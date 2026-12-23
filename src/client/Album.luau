--[[ The captchalogue album: a tile for every card there is, a page to a kind, with the picked one large beside them; the trinkets you can wear; and
the alchemiter, laid out like the comic's (page 2953): cards in a row with && or || between them, and what comes out, with its price, before
you pay for it. Opened from the lobby menu and from the punch designix by the Alchemiter. It also shows each new card as it comes in, wherever
you are. What there is to find is shared/Cards; the server (server/Cards) decides everything. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Exhibits = require(Shared.Exhibits)
local Keepsakes = require(Shared.Keepsakes)
local Things = require(Shared.Things)
local K = require(Shared.Cards)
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
local CENTER, TOP, RIGHT = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top, Enum.TextXAlignment.Right
local U2, O, V = UDim2.new, UDim2.fromOffset, Vector3.new
local W, H = 980, 604
local LEFT = 612 -- the width of the cards; the picked one has the rest
local Album = {}

local gui = new("ScreenGui", { Name = "Album", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "CAPTCHALOGUE ALBUM", C.sylladex, function() UI.close() end)
window.Name, body.Name = "AlbumWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("album", window)

local function ink(c) c = hex(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- readable on paper
local sel, tab = "pogo", "objects"
local msg, paint, show
local function tell(ok, m) msg.Text, msg.TextColor3 = (m or ""):upper(), ok and C.health or C.danger Audio.play(ok and "select" or "deny") end

------------------------------------------------------------------ a picture of a card
local function model(c, parent) -- the thing itself, if it is one. Its size, and whether it is something held (those lie along their own length)
	if c.thing then return Things.build(c.thing, CFrame.new(), parent) end
	if c.keepsake then return Keepsakes.build(c.keepsake, CFrame.new(), parent) end
	if c.model then
		local who = Characters.list[c.weapon or c.who]
		local m, hand = Instance.new("Model"), Instance.new("Part")
		hand.Name, hand.Size, hand.Transparency, hand.Anchored, hand.Parent = "RightHand", V(0.2, 0.2, 0.2), 1, true, m
		B.weapon(who.weapon, hex(who.weaponColor), hand, c.model)
		for _, l in m:GetDescendants() do if l:IsA("Light") then l:Destroy() end end
		m.Parent = parent
		return m, true
	end
end
local function aim(cam, m, held, zoom) -- in front of an object; beside a weapon, which then lies corner to corner
	local cf, size = m:GetBoundingBox()
	if held then
		local d = math.max(size.Y, size.Z) / math.tan(math.rad(cam.FieldOfView / 2)) * 0.5 * (zoom or 1) + size.X
		cam.CFrame = CFrame.lookAt(cf.Position + V(d, 0, 0), cf.Position) * CFrame.Angles(0, 0, math.rad(size.Z > size.Y * 1.6 and 38 or 0))
	else
		cam.CFrame = CFrame.lookAt(cf.Position + V(0, 0.5, -(math.max(size.X, size.Y) * 1.95 * (zoom or 1) + size.Z / 2)), cf.Position)
	end
end
local function viewport(props) -- lit from the front, like the character files
	props.BackgroundTransparency, props.BorderSizePixel, props.Ambient, props.LightColor, props.LightDirection = props.BackgroundTransparency or 1, 0, Color3.fromRGB(170, 170, 180), C.white, V(-0.5, -1, 0.8)
	local v = new("ViewportFrame", props)
	v.CurrentCamera = new("Camera", { FieldOfView = 30, Parent = v })
	return v
end
local function mark(c, parent, size) -- for a card with nobody's object on it: letters, a number, a sign
	if c.ancestor then return Signs.draw(new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = parent }), c.ancestor, size * 1.1, 5) end
	local who = c.who and Characters.list[c.who]
	local ball = c.foe and Exhibits.byId[c.foe].ball
	local word = who and who.initials or ball and tostring(ball) or c.foe and c.name:gsub("^THE ", ""):sub(1, 4) or "..."
	text({ Text = word, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = size * (#word > 3 and 0.6 or 0.9), TextColor3 = who and ink(who.color) or c.color and ink(c.color) or C.ink, Parent = parent })
	if c.form == "GT" then text({ Text = "GOD TIER", Size = U2(1, 0, 0, 10), Position = U2(0, 0, 1, -14), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 9, TextColor3 = C.dim, Parent = parent }) end
end
local function notch(parent, px, color) -- the stepped corner every captchalogue card has
	for i = 0, 1 do
		new("Frame", { Size = O(px * (2 - i), px), Position = U2(1, -px * (2 - i), 0, i * px), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 4, Parent = parent })
		new("Frame", { Size = O(px + 2, 2), Position = U2(1, -px * (2 - i), 0, (i + 1) * px), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 5, Parent = parent })
		new("Frame", { Size = O(2, px + 2), Position = U2(1, -px * (2 - i), 0, i * px), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 5, Parent = parent })
	end
end

------------------------------------------------------------------ tiles: made the first time their page is opened, a few to a frame
local tiles, grids, queue = {}, {}, {}
local function draw(id) -- what is on a tile, once it is there to be seen
	local c, t = K.list[id], tiles[id]
	t.drawn = true
	if c.thing or c.keepsake or c.model then
		local v = viewport({ Size = U2(1, -4, 1, -14), Position = O(2, 4), Parent = t.b })
		local m, held = model(c, v)
		aim(v.CurrentCamera, m, held)
		t.art = v
	else
		t.art = new("Frame", { Size = U2(1, 0, 1, -10), BackgroundTransparency = 1, Parent = t.b })
		mark(c, t.art, 30)
	end
end
local function tile(id, parent, order, click)
	local c = K.list[id]
	local b = S.button({ Name = id, Text = "", LayoutOrder = order }, click)
	b.Parent = parent
	new("Frame", { Name = "Rarity", Size = U2(1, 0, 0, 7), Position = U2(0, 0, 1, -7), BackgroundColor3 = hex(K.rarity[c.rarity].color), BorderSizePixel = 0, ZIndex = 3, Parent = b })
	notch(b, 6, C.paper)
	return { b = b, q = text({ Text = "?", Size = U2(1, 0, 1, -8), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 30, TextColor3 = C.dim, Parent = b }),
		new = text({ Text = "NEW", Size = O(30, 13), Position = O(2, 2), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, TextColor3 = C.white, BackgroundTransparency = 0, BackgroundColor3 = C.danger, ZIndex = 6, Visible = false, Parent = b }) }
end
local function grid(page) -- the cards of a page
	if grids[page] then return grids[page] end
	local g = new("ScrollingFrame", { Name = page, Size = O(LEFT - 6, 452), Position = O(12, 48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = body },
		{ new("UIGridLayout", { CellSize = O(66, 82), CellPadding = O(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
	grids[page] = g
	for i, id in K.on(page) do tiles[id] = tile(id, g, i, function() show(id) end) end
	return g
end
RunService.Heartbeat:Connect(function()
	for _ = 1, 3 do
		local job = table.remove(queue, 1)
		if job then job() else break end
	end
end)

------------------------------------------------------------------ the pages along the top
local tabs = {}
local fresh = {} -- new since their page was last read
local function turn(to) -- to another page, with something of it picked
	if to == "make" then UI.guided("album") end
	for id in fresh do if tab == K.list[id].page then fresh[id] = nil end end
	tab = to
	msg.Text = ""
	local p, first = UI.profile, nil
	for _, id in K.order do
		local c = K.list[id]
		if c.page == to or to == "wear" and c.trinket then
			first = first or id
			if p and p.Cards and K.has(p, id) then first = id break end
		end
	end
	if to == "wear" and p and p.Trinkets and p.Trinkets[1] then first = p.Trinkets[1] end
	sel = first or sel
end
local TABS = table.clone(K.pages)
table.insert(TABS, { id = "wear", name = "TRINKETS" })
table.insert(TABS, { id = "make", name = "ALCHEMITER" })
for i, d in TABS do
	tabs[d.id] = S.button({ Name = "Tab_" .. d.id, Text = d.name, Size = O(102, 28), Position = O(14 + (i - 1) * 106, 12), TextSize = 11 }, function()
		Audio.play("hover")
		turn(d.id)
		paint()
	end)
	tabs[d.id].Parent = body
end

local foot = new("Frame", { Size = O(LEFT - 14, 60), Position = O(14, 508), BackgroundTransparency = 1, Parent = body })
local tally = text({ Text = "", Size = O(LEFT - 200, 18), FontFace = S.BOLD, TextSize = 12, Parent = foot })
local bar = new("Frame", { Size = O(LEFT - 200, 16), Position = O(1, 22), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = foot }, { S.border() })
local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.sylladex, BorderSizePixel = 0, Parent = bar })
new("Frame", { Size = U2(0, 2, 1, 0), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 2, Parent = bar })
local pays = text({ Text = "", Size = O(LEFT - 200, 16), Position = O(0, 42), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = foot })
local collect = S.button({ Name = "Collect", Text = "COLLECT", Size = O(168, 38), Position = O(LEFT - 186, 1), TextSize = 14 }, function() tell(UI.request("page", tab)) end)
collect.Parent = foot

------------------------------------------------------------------ right: the picked card
local X, WIDE = LEFT + 14, W - LEFT - 14 - 14
local side = new("Frame", { Name = "Card", Size = O(WIDE, 516), Position = O(X, 48), BackgroundTransparency = 1, Parent = body })
local viewBack = new("Frame", { Size = O(WIDE - 4, 196), Position = O(2, 3), BackgroundColor3 = P.dream:Lerp(P.dusk, 0.45), BorderSizePixel = 0, Parent = side }, { S.border() })
local view = viewport({ Size = UDim2.fromScale(1, 1), Parent = viewBack })
local ring = new("WorldModel", { Parent = view })
local eye = view.CurrentCamera
local viewMark = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = viewBack })
local viewLost = text({ Text = "?", Size = UDim2.fromScale(1, 0.96), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 110, TextColor3 = P.dusk, ZIndex = 2, Parent = viewBack })
local codeL = text({ Text = "", Size = O(110, 18), Position = U2(1, -114, 1, -22), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 13, BackgroundTransparency = 0, BackgroundColor3 = C.paper, ZIndex = 3, Parent = viewBack })
local name = text({ Text = "", Size = O(WIDE - 4, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = O(2, 206), FontFace = S.COMIC, TextSize = 25, TextWrapped = true, TextYAlignment = TOP, Parent = side })
local facts = new("Frame", { Size = O(WIDE - 4, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Position = O(2, 262), Parent = side }, { new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }) })
local rare = text({ Text = "", Size = O(200, 18), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = SZ.caption, BackgroundTransparency = 0, LayoutOrder = 1, Parent = facts })
local function para(order, size, font, color) return text({ Text = "", Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = font, TextSize = size, TextWrapped = true, TextYAlignment = TOP, TextColor3 = color, LayoutOrder = order, Parent = facts }) end
local noteL, wearL, alsoL, madeL = para(2, 15, S.CLEAN), para(3, 14, S.BOLD, C.health), para(4, 13, S.BOLD, C.dim), para(5, 12, S.BOLD, C.dim)
local act = S.button({ Name = "Act", Text = "WEAR IT", Size = O(WIDE - 4, 38), Position = O(2, 476), Visible = false, TextSize = 15 }, function()
	local c = K.list[sel]
	tell(UI.request(c.trinket and "wear" or "wield", sel))
end)
act.Parent = side
msg = text({ Text = "", Size = O(W - 28, 16), Position = O(14, 558), TextXAlignment = RIGHT, FontFace = S.BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = body })

local shown -- { id, m, held, spin } : what stands in the large picture
local function clear()
	if shown and shown.m then shown.m:Destroy() end
	shown = nil
	viewMark:ClearAllChildren()
end
local function big(id, has)
	if shown and shown.id == id and shown.has == has then return end
	clear()
	shown = { id = id, has = has }
	viewLost.Visible = not has
	if not has then return end
	local c, mine = K.list[id], shown
	local m, held = model(c, view)
	if m then
		shown.m, shown.held = m, held
		aim(eye, m, held, 0.95)
		local cf = m:GetBoundingBox()
		m.WorldPivot = CFrame.new(cf.Position)
		shown.home = m.WorldPivot
	elseif c.who then
		task.spawn(function()
			local d = Dolls.get(c.who, c.form or "O") -- the server dresses them; it may take a moment
			if not d or shown ~= mine then return end
			local copy = d.model:Clone()
			for _, x in copy:GetDescendants() do if x:IsA("Highlight") or x:IsA("BillboardGui") then x:Destroy() end end
			copy:PivotTo(CFrame.new())
			copy.Parent = ring
			mine.m, mine.home = copy, CFrame.new()
			eye.CFrame = CFrame.lookAt(V(0, 0.8, -12.5), V(0, 0.1, 0))
		end)
	elseif c.foe then
		mine.foe = c.foe -- sculpted when it is ready: see below
	else
		mark(c, viewMark, 96)
	end
end
RunService.RenderStepped:Connect(function()
	if not window.Visible or not shown or not side.Visible then return end
	if shown.foe and not shown.m and Creatures.built(shown.foe, 1) then
		local m, x = U.new(shown.foe, 1), Exhibits.byId[shown.foe]
		m:PivotTo(CFrame.new())
		m.Parent = ring
		local r = math.max(x.h, x.w * 0.7)
		shown.m, shown.home = m, CFrame.new()
		eye.CFrame = CFrame.lookAt(V(0, x.h * 0.56, -r * 2.4), V(0, x.h * 0.47, 0))
	end
	if shown.m then shown.m:PivotTo(shown.home * CFrame.Angles(0, math.sin(os.clock() * 0.7) * (shown.held and 0.5 or 0.8), 0)) end
end)

------------------------------------------------------------------ the alchemiter
local bench = new("Frame", { Name = "Bench", Size = O(LEFT - 14, 510), Position = O(14, 48), BackgroundTransparency = 1, Visible = false, Parent = body })
local slots, ops = { false, false, false }, { "&&", "&&" }
local strip = new("Frame", { Size = O(LEFT - 18, 158), Position = O(2, 3), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = bench }, { S.border() })
local cell, opBtn = {}, {}
local mix
local function parts() -- what is laid out, as the server wants it; nil if it is no use yet
	local list = {}
	for i = 1, 3 do
		if slots[i] then
			if #list > 0 then table.insert(list, ops[i - 1]) end
			table.insert(list, slots[i])
		end
	end
	return #list >= 3 and list or nil
end
for i = 1, 4 do -- three cards and what they make
	local x = 10 + (i - 1) * 150 + (i == 4 and 4 or 0)
	local b = S.button({ Name = "Slot" .. i, Text = "", Size = O(96, 96), Position = O(x, 10), BackgroundColor3 = C.paper }, function()
		if i < 4 and slots[i] then slots[i] = false mix() end
	end)
	b.Parent = strip
	cell[i] = { b = b, view = viewport({ Size = U2(1, -8, 1, -8), Position = O(4, 4), Parent = b }), t = text({ Text = i == 3 and "+" or "", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 34, TextColor3 = C.page, Parent = b }),
		code = text({ Text = "", Size = O(120, 16), Position = O(x - 12, 112), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 13, TextColor3 = C.dim, Parent = strip }) }
	if i <= 2 then
		opBtn[i] = S.button({ Name = "Op" .. i, Text = "&&", Size = O(40, 40), Position = O(x + 103, 38), TextSize = 18, TextColor3 = C.grist }, function()
			ops[i] = ops[i] == "&&" and "||" or "&&"
			mix()
		end)
		opBtn[i].Parent = strip
	elseif i == 3 then
		text({ Text = "=", Size = O(40, 40), Position = O(x + 103, 38), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 28, TextColor3 = C.grist, Parent = strip })
	end
end
local outName = text({ Text = "", Size = O(LEFT - 200, 20), Position = O(10, 133), FontFace = S.BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = strip })
local makeB = S.button({ Name = "Make", Text = "MAKE IT", Size = O(150, 40), Position = O(LEFT - 170, 170) }, function()
	local list = parts()
	if not list then return end
	local ok, m, id = UI.request("alchemize", list)
	tell(ok, m)
	if ok and id then Audio.play("impact", 0.6) slots = { false, false, false } mix() end
end, "command")
makeB.Parent = bench
local codeBox = new("TextBox", { Name = "Code", Text = "", PlaceholderText = "OR TYPE A CODE", Size = O(196, 34), Position = O(4, 173), BackgroundColor3 = P.void, TextColor3 = P.green, PlaceholderColor3 = C.dim, FontFace = S.BOLD, TextSize = 16,
	ClearTextOnFocus = false, BorderSizePixel = 0, Parent = bench }, { S.border() })
local asked -- the code whose price has just been told
local codeB = S.button({ Name = "CodeGo", Text = "PUNCH IT", Size = O(110, 34), Position = O(208, 173) }, function()
	local code = codeBox.Text:gsub("%s", "")
	local id = K.fromCode(code)
	local p = UI.profile
	if id and K.copies(id) and p and not K.has(p, id) and asked ~= code then -- the price first, then the second press pays it
		asked = code
		tell(true, string.format("%s. A copy takes %d grist. Punch it again to pay.", K.list[id].name, K.copyCost(id)))
		return
	end
	asked = nil
	tell(UI.request("code", code))
end)
codeB.Parent = bench
local pickHead = text({ Text = "", Size = O(LEFT - 20, 16), Position = O(4, 218), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = bench })
local pick = new("ScrollingFrame", { Name = "Pick", Size = O(LEFT - 8, 268), Position = O(0, 238), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = bench },
	{ new("UIGridLayout", { CellSize = O(60, 72), CellPadding = O(7, 7), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
local picks = {}
local function put(id) -- into the first empty place, or out of the one it is in
	local at = table.find(slots, id)
	if at then slots[at] = false else
		local free = table.find(slots, false)
		if free then slots[free] = id end
	end
	Audio.play("hover")
	mix()
end
local function picture(c_, id, dark) -- what is in one of the four places
	if c_.id ~= id then
		c_.view:ClearAllChildren()
		c_.view.CurrentCamera = new("Camera", { FieldOfView = 30, Parent = c_.view })
		c_.id = id
		if id then
			local m, held = model(K.list[id], c_.view)
			if m then aim(c_.view.CurrentCamera, m, held) end
		end
	end
	c_.view.ImageColor3 = dark and P.void or C.white
end
local NEAR = { other = "THOSE BELONG TOGETHER, BUT NOT LIKE THAT. TRY THE OTHER SIGN.", more = "THAT IS THE START OF SOMETHING. IT WANTS ONE MORE CARD.", less = "TWO OF THOSE GET ALONG. ONE OF THEM IS IN THE WAY." }
function mix()
	local p = UI.profile
	if not p then return end
	for i = 1, 3 do
		picture(cell[i], slots[i] or nil)
		cell[i].t.Visible = not slots[i]
		cell[i].code.Text = slots[i] and K.code(slots[i]) or ""
	end
	for i = 1, 2 do opBtn[i].Text = ops[i] end
	local list = parts()
	local id = list and K.result(list)
	local have = id and K.has(p, id)
	picture(cell[4], id or nil)
	cell[4].t.Visible, cell[4].t.Text = list ~= nil and not id, "?"
	cell[4].code.Text = list and K.combine(list) or ""
	outName.Text = not list and "PUT IN TWO CARDS, OR THREE. && MAKES A THING THAT IS BOTH, || ONE THAT IS EITHER."
		or not id and (NEAR[K.near(list)] or "IT WOULD MAKE SOMETHING. NOBODY COULD SAY WHAT.") or K.list[id].name .. (have and " · YOU HAVE ONE" or " · " .. K.cost(id) .. " GRIST")
	outName.Size = O(LEFT - (list and 40 or 30), 20)
	outName.TextSize = list and 14 or 11
	S.enable(makeB, list ~= nil and not have)
	for cid, t in picks do t.b.UIStroke.Thickness, t.b.UIStroke.Color = table.find(slots, cid) and 4 or 2, table.find(slots, cid) and C.danger or C.ink end
end

-- beside it: what else can be made, and as much of how as your own cards tell you
local notes = new("ScrollingFrame", { Name = "Notes", Size = O(WIDE + 6, 510), Position = O(X, 48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink, Visible = false,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = body },
	{ new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
local notesHead = text({ Text = "RECIPE NOTES", Size = U2(1, -14, 0, 24), FontFace = S.COMIC, TextSize = 22, LayoutOrder = -200, Parent = notes })
local rows = {}
for i, id in K.on("made") do
	if not K.list[id].made then continue end
	local f = new("TextButton", { Name = id, Text = "", AutoButtonColor = false, Size = U2(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.white, BorderSizePixel = 0, LayoutOrder = i, Parent = notes }, { S.border(), new("UIPadding", { PaddingBottom = UDim.new(0, 7), PaddingTop = UDim.new(0, 5), PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 8) }) })
	rows[id] = { f = f, name = text({ Text = "", Size = U2(1, 0, 0, 17), FontFace = S.BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }),
		how = text({ Text = "", Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = O(0, 18), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = f }) }
	f.Activated:Connect(function() -- lays out the ones you have
		local p, n = UI.profile, 0
		slots = { false, false, false }
		for k = 1, #K.list[id].made, 2 do if K.has(p, K.list[id].made[k]) then n += 1 slots[n] = K.list[id].made[k] end end
		Audio.play("select", 0.7)
		mix()
	end)
end
local function paintBench(p)
	local n = 0
	for i, id in K.order do
		local c = K.list[id]
		if not (c.thing or c.keepsake or c.model) then continue end
		local has = K.has(p, id)
		if has then
			n += 1
			if not picks[id] then
				local t = tile(id, pick, i, function() put(id) end)
				picks[id], t.q.Visible = t, false
				table.insert(queue, function()
					local v = viewport({ Size = U2(1, -4, 1, -12), Position = O(2, 3), Parent = t.b })
					local m, held = model(c, v)
					aim(v.CurrentCamera, m, held)
				end)
			end
		end
		if picks[id] then picks[id].b.Visible = has end
	end
	pickHead.Text = n == 0 and "YOU HAVE NOTHING TO PUT IN YET. OBJECTS LIE ABOUT ON THE FLOORS OF A SESSION, UNDER A THREAD OF LIGHT." or "YOUR CARDS: " .. n .. " · " .. p.Grist .. " GRIST"
	local made, every = 0, 0
	for id, r in rows do
		local c, have, known, all = K.list[id], K.has(p, id), 0, 0
		every += 1
		if have then made += 1 end
		local words = {}
		for k, v in c.made do
			if k % 2 == 1 then
				all += 1
				if K.has(p, v) then known += 1 table.insert(words, K.list[v].name) else table.insert(words, "?") end
			else table.insert(words, have and v or "+") end
		end
		r.name.Text = have and c.name or known == all and "??? · YOU HAVE THE CARDS · " .. K.cost(id) .. " GRIST" or "???"
		r.how.Text = table.concat(words, "  ")
		r.f.BackgroundColor3 = not have and known == all and P.green or C.white
		r.f.LayoutOrder = have and 100 + all or known == all and -100 or -known
		r.f.Visible = have or known > 0
	end
	notesHead.Text = string.format("RECIPE NOTES · %d OF %d MADE", made, every)
	mix()
end

------------------------------------------------------------------ the trinkets: what is worn, and all there are
local wearF = new("Frame", { Name = "Wear", Size = O(LEFT - 14, 510), Position = O(14, 48), BackgroundTransparency = 1, Visible = false, Parent = body })
local worn = {}
local SLATE = P.dream:Lerp(P.dusk, 0.45)
for i = 1, K.SLOTS do
	local f = S.button({ Name = "Worn" .. i, Text = "", Size = O(291, 74), Position = O(2 + (i - 1) * 303, 3), BackgroundColor3 = P.void }, function()
		local p = UI.profile
		if p and p.Trinkets[i] then show(p.Trinkets[i]) end
	end)
	f:SetAttribute("Hover", "29253D")
	f.Parent = wearF
	worn[i] = { f = f, view = viewport({ Size = O(64, 64), Position = O(5, 5), Parent = f }), n = text({ Text = "", Size = O(208, 34), Position = O(76, 6), FontFace = S.COMIC, TextSize = 17, TextColor3 = P.paper, TextWrapped = true, Parent = f }),
		t = text({ Text = "", Size = O(208, 28), Position = O(76, 41), FontFace = S.BOLD, TextSize = 11, TextColor3 = P.green, TextWrapped = true, TextYAlignment = TOP, Parent = f }) }
end
text({ Text = "TWO AT A TIME, ONE TO A PLACE. THEY COUNT FROM THE START OF EVERY SESSION, AND NEVER IN A STRIFE.", Size = O(LEFT - 20, 16), Position = O(2, 86), FontFace = S.BOLD, TextSize = 10, TextColor3 = C.dim, Parent = wearF })
local tlist = new("ScrollingFrame", { Name = "List", Size = O(LEFT - 6, 404), Position = O(0, 106), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = wearF },
	{ new("UIGridLayout", { CellSize = O(291, 56), CellPadding = O(10, 7), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
local trow = {}
for i, id in K.on("made") do
	local c = K.list[id]
	if not c.trinket then continue end
	local b = S.button({ Name = id, Text = "", LayoutOrder = i }, function() show(id) end)
	b.Parent = tlist
	new("Frame", { Size = U2(0, 7, 1, 0), BackgroundColor3 = hex(K.rarity[c.rarity].color), BorderSizePixel = 0, Parent = b })
	trow[id] = { b = b, view = viewport({ Size = O(52, 52), Position = O(9, 2), BackgroundTransparency = 0, BackgroundColor3 = SLATE, Parent = b }), q = text({ Text = "?", Size = O(52, 52), Position = O(9, 2), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 28, TextColor3 = C.dim, Parent = b }),
		n = text({ Text = "", Size = O(222, 28), Position = O(64, 3), FontFace = S.BOLD, TextSize = 11, TextWrapped = true, Parent = b }), t = text({ Text = "", Size = O(222, 24), Position = O(64, 30), FontFace = S.CLEAN, TextSize = 12, TextWrapped = true, TextYAlignment = TOP, TextColor3 = C.dim, Parent = b }) }
end
local function paintWear(p)
	for i, w in worn do
		local id = p.Trinkets[i]
		local c = id and K.list[id]
		if w.id ~= id then
			w.id = id
			w.view:ClearAllChildren()
			w.view.CurrentCamera = new("Camera", { FieldOfView = 30, Parent = w.view })
			if id then aim(w.view.CurrentCamera, model(c, w.view)) end
		end
		w.n.Text, w.t.Text = c and c.name or "NOTHING WORN HERE", c and c.trinket.on .. " · " .. c.trinket.text or ""
	end
	for id, t in trow do
		local c, has = K.list[id], K.has(p, id)
		if has and not t.drawn then
			t.drawn = true
			table.insert(queue, function() aim(t.view.CurrentCamera, model(c, t.view)) end)
		end
		t.view.Visible, t.q.Visible = has, not has
		t.n.Text, t.n.TextColor3 = has and c.name or "???", has and C.ink or C.dim
		t.t.Text = has and c.trinket.on .. " · " .. c.trinket.text or c.given and c.where or c.trinket.on .. " · MADE AT THE ALCHEMITER"
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = (id == sel or table.find(p.Trinkets, id)) and 4 or 2, table.find(p.Trinkets, id) and C.danger or C.ink
	end
end

------------------------------------------------------------------ painting
local function paintCard(p) -- the picked one, large
	local c, has = K.list[sel], K.has(p, sel)
	big(sel, has)
	name.Text, name.TextColor3 = has and c.name or "?????", has and (c.who and ink(Characters.list[c.who].color) or C.ink) or C.dim
	codeL.Visible, codeL.Text = has, K.code(sel)
	local r = K.rarity[c.rarity]
	rare.Text, rare.BackgroundColor3, rare.TextColor3 = (c.rarity == "Unique" and "ONE OF A KIND" or c.rarity:upper()) .. (c.trinket and " TRINKET" or c.weapon and " WEAPON" or " CARD"), hex(r.color), S.onColor(r.color)
	noteL.Text = has and c.note or K.where(sel) .. ((sel == "w_fearnoanvil" and p.Comps.davesprite) and " Davesprite wrote it down for you: " .. K.code(sel) or "")
	wearL.Visible, alsoL.Visible = has and (c.trinket or c.weapon) ~= nil, has and c.trinket ~= nil and c.trinket.own ~= nil
	wearL.Text = c.trinket and c.trinket.on .. ": " .. c.trinket.text or c.weapon and "How " .. Characters.list[c.weapon].name:match("^%S+") .. "'s " .. Characters.list[c.weapon].specibus .. " looks. It hits like the usual one." or ""
	alsoL.Text = c.trinket and K.also(sel) or ""
	local words = {}
	if has and c.made then for k, v in c.made do table.insert(words, k % 2 == 1 and K.list[v].name or v) end end
	madeL.Visible, madeL.Text = #words > 0, table.concat(words, " ")
	facts.Position = O(2, 212 + (name.TextBounds.Y > 30 and 52 or 27))
	act.Visible = has and (c.trinket or c.weapon) ~= nil
	act.Text = c.trinket and (table.find(p.Trinkets, sel) and "TAKE IT OFF" or "WEAR IT") or c.weapon and (p.Looks[c.weapon] == sel and "PUT THE USUAL ONE BACK" or "CARRY IT") or ""
	fresh[sel] = nil
end
function paint()
	local p = UI.profile
	if not p or not p.Cards then return end
	for k, b in tabs do
		b.BackgroundColor3, b.TextColor3 = k == tab and C.ink or C.paper, k == tab and C.paper or C.ink
		b:SetAttribute("Base", b.BackgroundColor3:ToHex())
	end
	local cards = tab ~= "make" and tab ~= "wear"
	bench.Visible, notes.Visible, wearF.Visible, foot.Visible, side.Visible = tab == "make", tab == "make", tab == "wear", cards, tab ~= "make"
	if cards then grid(tab) end
	for k, g in grids do g.Visible = k == tab end
	if tab == "make" then return paintBench(p) end
	paintCard(p)
	if tab == "wear" then return paintWear(p) end
	for _, id in K.on(tab) do
		local t, has = tiles[id], K.has(p, id)
		if has and not t.drawn then t.drawn = true table.insert(queue, function() draw(id) end) end
		if t.art then t.art.Visible = has end
		t.q.Visible, t.new.Visible = not has, fresh[id] == true
		local col = has and C.white or C.page
		t.b.BackgroundColor3 = col
		t.b:SetAttribute("Base", col:ToHex())
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = id == sel and 4 or 2, id == sel and C.danger or C.ink
	end
	local n, all = K.count(p, tab)
	local total, every = K.count(p)
	tally.Text = string.format("%d OF %d ON THIS PAGE · %d OF %d IN THE ALBUM", n, all, total, every)
	fill.BackgroundColor3 = n >= all and C.gold or C.sylladex
	S.tween(fill, 0.4, { Size = UDim2.fromScale(n / all, 1) })
	local owed, step = K.owed(p, tab)
	local next_ = K.STEPS[step + 1]
	pays.Text = next_ and string.format("%s: %d GRIST", next_.at < 1 and "HALF THE PAGE" or "THE WHOLE PAGE", next_.each * all) or "THE PAGE IS FULL"
	collect.Visible, collect.Text = owed > 0, "COLLECT " .. owed
	collect.BackgroundColor3 = P.green
	collect:SetAttribute("Base", P.green:ToHex())
end
function show(id)
	sel = id
	msg.Text = ""
	paint()
end
function Album.open(where) -- a page, a card, or nothing for wherever it was left
	local c = K.list[where]
	turn(c and c.page or where or tab)
	if c then sel = where end
	msg.Text = ""
	UI.present(window)
	paint()
	Audio.play("select", 0.7)
end
UI.openAlbum = Album.open

------------------------------------------------------------------ a new card, as it comes in
local pop = new("Frame", { Name = "NewCard", Size = O(286, 78), Position = U2(1, 300, 0.52, 0), BackgroundColor3 = C.paper, BorderSizePixel = 0, Visible = false, ZIndex = 6, Parent = UI.gui }, { S.border(C.ink, 4) })
local popBack = new("Frame", { Size = O(66, 66), Position = O(6, 6), BackgroundColor3 = C.white, BorderSizePixel = 0, Parent = pop }, { S.border() })
notch(popBack, 6, C.paper)
local popBar = new("Frame", { Size = U2(1, 0, 0, 7), Position = U2(0, 0, 1, -7), BorderSizePixel = 0, ZIndex = 3, Parent = popBack })
local popTop = text({ Text = "CAPTCHALOGUED", Size = O(200, 16), Position = O(82, 7), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = pop })
local popName = text({ Text = "", Size = O(196, 48), Position = O(82, 24), FontFace = S.COMIC, TextSize = 19, TextWrapped = true, TextYAlignment = TOP, Parent = pop })
local known, waiting, popping = nil, {}, false
local function popNext()
	if popping then return end
	popping = true
	while #waiting > 0 do
		local id = table.remove(waiting, 1)
		if #waiting >= 5 then -- a whole heap of them: one line for the lot
			popTop.Text, popName.Text = "CAPTCHALOGUED", #waiting + 1 .. " NEW CARDS"
			table.clear(waiting)
		else
			popTop.Text, popName.Text = K.list[id].page == "made" and (K.list[id].given and "YOU ARE GIVEN" or "ALCHEMIZED") or "CAPTCHALOGUED", K.list[id].name
		end
		local c = K.list[id]
		popBar.BackgroundColor3 = hex(K.rarity[c.rarity].color)
		local art
		if c.thing or c.keepsake or c.model then
			art = viewport({ Size = U2(1, -4, 1, -12), Position = O(2, 3), Parent = popBack })
			local m, held = model(c, art)
			aim(art.CurrentCamera, m, held)
		else
			art = new("Frame", { Size = U2(1, 0, 1, -8), BackgroundTransparency = 1, Parent = popBack })
			mark(c, art, 30)
		end
		Kit.turn(pop)
		pop.Position, pop.Visible = Kit.out(286, 0.52), true
		Audio.play("select", 0.6)
		S.tween(pop, 0.3, { Position = Kit.home(286, 78, 0.52) })
		task.wait(2.3)
		S.tween(pop, 0.25, { Position = Kit.out(286, 0.52) })
		task.wait(0.3)
		pop.Visible = false
		Kit.over(pop)
		art:Destroy()
	end
	popping = false
end
local due = false
local function look() -- compares the save that just came in with what was known. At most twice a second: grist arrives far more often than cards
	if due then return end
	due = true
	task.delay(known and 0.5 or 0, function()
		due = false
		local p = UI.profile
		if not p or not p.Cards then return end
		local first = known == nil
		known = known or {}
		for _, id in K.order do
			if not known[id] and K.has(p, id) then
				known[id] = true
				if not first then fresh[id] = true table.insert(waiting, id) end
			end
		end
		if window.Visible then paint() end
		if #waiting > 0 then task.spawn(popNext) end
	end)
end
local was = UI.setProfile
function UI.setProfile(p)
	was(p)
	look()
end
------------------------------------------------------------------ over the holopad: something that can be made. A blue ghost of it, if you haven't
task.spawn(function()
	local drum = workspace:FindFirstChild("Holopad", true)
	for _ = 1, 60 do
		if drum then break end
		task.wait(1)
		drum = workspace:FindFirstChild("Holopad", true)
	end
	if not drum then return end
	local ids, i, m, until_, home = {}, 0, nil, 0, nil
	for _, id in K.on("made") do if K.list[id].made then table.insert(ids, id) end end
	Random.new():Shuffle(ids)
	RunService.Heartbeat:Connect(function()
		local near = (workspace.CurrentCamera.CFrame.Position - drum.Position).Magnitude < 90
		if m and (not near or os.clock() > until_) then m:Destroy() m = nil end
		if not near then return end
		if not m then
			i = i % #ids + 1
			until_ = os.clock() + 7
			m = model(K.list[ids[i]], nil)
			local have = UI.profile and UI.profile.Cards and K.has(UI.profile, ids[i])
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow = true, false, false, false
					if not have and p.Transparency < 1 then p.Material, p.Color, p.Transparency = Enum.Material.SmoothPlastic, P.cyan:Lerp(p.Color, 0.4), 0.3 end
				end
			end
			local cf, size = m:GetBoundingBox()
			m.WorldPivot = CFrame.new(cf.Position)
			m:ScaleTo(m:GetScale() * 3 / math.max(size.X, size.Y, size.Z))
			home = drum:GetAttribute("Over")
			m.Parent = workspace
		end
		m:PivotTo(CFrame.new(home + V(0, math.sin(os.clock() * 1.4) * 0.12, 0)) * CFrame.Angles(0, os.clock() * 0.9, 0))
	end)
end)
Net.FX.OnClientEvent:Connect(function(kind, d) if kind == "openalbum" then Album.open(d.page) end end)

return Album
