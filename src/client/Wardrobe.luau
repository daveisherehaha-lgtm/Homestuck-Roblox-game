--[[ The Wardrobifier's window: every skin there is (shared/Skins), a page to a collection, with the picked one on a turning stand beside them, on the
player's own avatar, whether it's theirs yet or not. A page for the week's three, a page for the plates that whole collections give, and the slip that
says a new one has been earned. Opened from the characters window and from the machine in the lobby. The server (server/Skins) decides everything.
The small pictures are the catalog's own thumbnails, so a page of them costs the server nothing; only the big one is a dressed avatar. ]]

local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Cards = require(Shared.Cards)
local K = require(Shared.Skins)
local Shop = require(Shared.Shop)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Poses = require(script.Parent.Poses)
local SkinFX = require(script.Parent.SkinFX)

local me = Players.LocalPlayer
local C, P, new, text, hex, SZ = S.C, S.P, S.new, S.text, S.hex, S.SIZE
local CENTER, TOP, RIGHT = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top, Enum.TextXAlignment.Right
local U2, O, V = UDim2.new, UDim2.fromOffset, Vector3.new
local W, H = 1000, 612
local LEFT = 624 -- the tiles; the one on the stand has the rest
local Wardrobe = {}

local gui = new("ScreenGui", { Name = "Wardrobe", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local window, body = S.window({ Size = O(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, Active = true, Parent = gui }, "THE WARDROBIFIER", C.pester, function() UI.close() end)
window.Name, body.Name = "WardrobeWindow", "Body"
Kit.page(window, W, H, 40, { onClose = function() UI.close() end })
UI.adopt("wardrobe", window)

local function ink(c) c = hex(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- readable on paper
local function first(who) return Characters.list[who].name:match("^%S+"):upper() end
local tab, sel = "week", K.featured()[1]
local msg, paint, show
local fresh = {} -- earned since their page was last read
local function tell(ok, m) msg.Text, msg.TextColor3 = (m or ""):upper(), ok and C.health or C.danger Audio.play(ok and "select" or "deny") end
local function ready(p) return p and p.Owned and p.Stats and p.Skins ~= nil end

------------------------------------------------------------------ which skins a page has
local function inSeasonNow() local out = {} for _, id in K.order do local d = K.list[id] if d.season and K.inSeason(d.season) then table.insert(out, id) end end return out end
local function on(page)
	if page == "week" then
		local out = K.featured()
		for _, id in inSeasonNow() do table.insert(out, id) end
		return out
	elseif page:sub(1, 2) == "w_" then return K.of(page:sub(3)) end
	return K.on(page)
end

------------------------------------------------------------------ the pages along the top
local SHORT = { week = "THIS WEEK", trickster = "SUGAR RUSH", beasts = "MENAGERIE", ancestors = "ANCESTRAL", dreams = "ASLEEP", alchemy = "ALCHEMIZED", seasons = "HIGH DAYS", secret = "HAPPENED", plates = "PLATES", outfits = "OUTFITS" }
local TABS = { "week" }
for _, s in K.sets do table.insert(TABS, s.id) end
table.insert(TABS, "plates")
table.insert(TABS, "outfits")
local tabs = {}
local function turn(to)
	for id in fresh do if tab == K.list[id].set then fresh[id] = nil end end
	tab = to
	msg.Text = ""
	if to ~= "plates" and to ~= "outfits" and not table.find(on(to), sel) then
		sel = on(to)[1]
		for _, id in on(to) do if fresh[id] then sel = id end end
	end
end
for i, id in TABS do
	tabs[id] = S.button({ Name = "Tab_" .. id, Text = SHORT[id], Size = O(94, 28), Position = O(14 + (i - 1) * 97, 12), TextSize = 11 }, function()
		Audio.play("hover")
		turn(id)
		paint()
	end)
	tabs[id].Parent = body
	new("Frame", { Name = "New", Size = O(10, 10), Position = U2(1, -8, 0, -3), BackgroundColor3 = C.danger, BorderSizePixel = 0, Rotation = 45, Visible = false, ZIndex = 3, Parent = tabs[id] }, { S.border() })
end

------------------------------------------------------------------ a page of tiles
local say = text({ Text = "", Size = O(LEFT - 20, 32), Position = O(14, 48), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextColor3 = C.dim, Parent = body })
local grid = new("ScrollingFrame", { Name = "Grid", Size = O(LEFT - 6, 424), Position = O(12, 86), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = body },
	{ new("UIGridLayout", { CellSize = O(144, 160), CellPadding = O(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
local function picture(d) -- the piece that says the most about it
	local best = d.wear[1]
	for _, w in d.wear do if w[1] == "Back" then best = w break end end
	for _, w in d.wear do if w[1] == "Jacket" or w[1] == "DressSkirt" or w[1] == "Sweater" then best = w break end end
	return string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", best and best[2] or d.shirt)
end
local tiles = {}
local function tile(id)
	local d = K.list[id]
	local col = hex(d.color)
	local b = S.button({ Name = id, Text = "" }, function() show(id) end)
	b.Parent = grid
	local back = new("Frame", { Size = U2(1, -8, 0, 84), Position = O(4, 4), BackgroundColor3 = col:Lerp(C.ink, 0.45), BorderSizePixel = 0, ClipsDescendants = true, Parent = b })
	text({ Text = first(d.who), Size = U2(1, -6, 0, 26), Position = U2(0, 4, 1, -26), FontFace = S.COMIC, TextSize = 24, TextColor3 = col:Lerp(C.white, 0.35), TextStrokeTransparency = 0.2, ZIndex = 2, Parent = back })
	local under = d.shirt and #d.wear > 0 and new("ImageLabel", { Size = O(66, 66), Position = O(0, -4), BackgroundTransparency = 1, Image = string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", d.shirt), ScaleType = Enum.ScaleType.Fit, Parent = back }) or nil
	local art = new("ImageLabel", { Size = O(84, 84), Position = U2(1, -86, 0, 0), BackgroundTransparency = 1, Image = picture(d), ScaleType = Enum.ScaleType.Fit, Parent = back })
	new("Frame", { Name = "Rarity", Size = U2(1, 0, 0, 6), Position = U2(0, 0, 1, -6), BackgroundColor3 = hex(K.rarity[d.rarity]), BorderSizePixel = 0, ZIndex = 3, Parent = b })
	text({ Text = d.name, Size = U2(1, -12, 0, 34), Position = O(6, 91), FontFace = S.COMIC, TextSize = 16, TextWrapped = true, TextYAlignment = TOP, Parent = b })
	return { b = b, art = art, under = under, back = back, col = col,
		line = text({ Text = "", Size = U2(1, -12, 0, 26), Position = O(6, 127), FontFace = S.BOLD, TextSize = 10, TextWrapped = true, TextColor3 = C.dim, TextYAlignment = TOP, Parent = b }),
		new = text({ Text = "NEW", Size = O(32, 14), Position = O(6, 6), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, TextColor3 = C.white, BackgroundTransparency = 0, BackgroundColor3 = C.danger, ZIndex = 6, Visible = false, Parent = b }),
		off = text({ Text = "-25%", Size = O(38, 14), Position = O(6, 6), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 10, BackgroundTransparency = 0, BackgroundColor3 = P.green, ZIndex = 5, Visible = false, Parent = b }) }
end

------------------------------------------------------------------ the foot of a page: how much of it is there, and what the whole of it pays
local foot = new("Frame", { Size = O(LEFT - 14, 56), Position = O(14, 518), BackgroundTransparency = 1, Parent = body })
local tally = text({ Text = "", Size = O(LEFT - 200, 18), FontFace = S.BOLD, TextSize = 12, Parent = foot })
local bar = new("Frame", { Size = O(LEFT - 200, 14), Position = O(1, 21), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = foot }, { S.border() })
local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.pester, BorderSizePixel = 0, Parent = bar })
local pays = text({ Text = "", Size = O(LEFT - 200, 16), Position = O(0, 38), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = foot })
local function plate(id) local ok, m = UI.request("plate", id) tell(ok, m) paint() end
local collect = S.button({ Name = "Collect", Text = "COLLECT", Size = O(168, 38), Position = O(LEFT - 186, 1), TextSize = 14 }, function() plate(tab) end)
collect.Parent = foot

------------------------------------------------------------------ the plates: every collection's, then every character's
local plateF = new("ScrollingFrame", { Name = "Plates", Size = O(LEFT - 6, 486), Position = O(12, 86), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = body },
	{ new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
local rows = {}
local function row(id, i)
	local d = K.plates[id]
	local col = hex(d.color)
	local f = new("Frame", { Name = id, Size = O(LEFT - 26, 62), BackgroundColor3 = C.white, BorderSizePixel = 0, LayoutOrder = i, Parent = plateF }, { S.border() })
	local face = text({ Text = d.left .. " " .. Characters.list[d.who or "john"].handle .. " " .. d.right, Size = O(206, 26), Position = O(10, 18), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 14, TextColor3 = S.onColor(col), BackgroundTransparency = 0,
		BackgroundColor3 = col, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	S.border().Parent = face
	text({ Text = d.name, Size = O(224, 20), Position = O(230, 8), FontFace = S.COMIC, TextSize = 18, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	local line = text({ Text = "", Size = O(224, 26), Position = O(230, 29), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextWrapped = true, TextYAlignment = TOP, Parent = f })
	local go = S.button({ Name = "Go", Text = "", Size = O(126, 34), Position = U2(1, -138, 0, 14), TextSize = 12 }, function()
		local p = UI.profile
		if K.gotPlate(p, id) or K.whole(p, id) then plate(id) else tab = id sel = K.plates[id].ids[1] paint() end
	end)
	go.Parent = f
	rows[id] = { f = f, face = face, line = line, go = go }
end
do
	local i = 0
	for _, s in K.sets do i += 1 row(s.id, i) end
	for _, who in Characters.order do if K.plates["w_" .. who] then i += 1 row("w_" .. who, i) end end
	row("patron", 0)
end

------------------------------------------------------------------ outfits: who, in what, with which plate, to put on again with one press
local outF = plateF:Clone()
outF:ClearAllChildren()
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = outF })
new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6), Parent = outF })
outF.Name, outF.Parent = "Outfits", body
local slots = {}
for n = 1, Shop.MORE do
	local f = new("Frame", { Name = "Slot" .. n, Size = O(LEFT - 26, 62), BackgroundColor3 = C.white, BorderSizePixel = 0, LayoutOrder = n, Parent = outF }, { S.border() })
	local tag = text({ Text = n .. "", Size = O(62, 62), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 30, TextColor3 = C.white, BackgroundTransparency = 0, BackgroundColor3 = C.ink, Parent = f })
	local top = text({ Text = "", Size = O(250, 22), Position = O(74, 9), FontFace = S.COMIC, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	local low = text({ Text = "", Size = O(250, 16), Position = O(74, 33), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	local function ask(what) return function() local ok, m = UI.request("outfit", what, n) tell(ok, m) paint() end end
	local wear = S.button({ Name = "Wear", Text = "PUT IT ON", Size = O(112, 34), Position = U2(1, -250, 0, 14), TextSize = 12 }, ask("wear"))
	local keep = S.button({ Name = "Keep", Text = "KEEP THIS HERE", Size = O(122, 34), Position = U2(1, -132, 0, 14), TextSize = 12 }, ask("keep"))
	wear.Parent, keep.Parent = f, f
	slots[n] = { f = f, tag = tag, top = top, low = low, wear = wear }
end
local function paintOutfits(p)
	for n, s in slots do
		local o = (p.Outfits or {})[tostring(n)]
		s.f.Visible = n <= Shop.slots(p)
		s.top.Text = o and Characters.list[o.who].name .. (o.form == "GT" and " · God Tier" or "") or "Empty"
		s.top.TextColor3 = o and C.ink or C.dim
		s.low.Text = o and ((o.skin and K.list[o.skin] and K.list[o.skin].name or "The usual clothes") .. (o.plate and K.plates[o.plate] and " · " .. K.plates[o.plate].name or "")):upper() or "NOTHING KEPT HERE YET"
		local col = o and hex(Characters.list[o.who].color) or C.dim
		s.tag.BackgroundColor3, s.tag.TextColor3 = col, S.onColor(col)
		s.wear.Visible = o ~= nil
	end
end

------------------------------------------------------------------ right: the one on the stand
local X, WIDE = LEFT + 14, W - LEFT - 14 - 14
local side = new("Frame", { Name = "Picked", Size = O(WIDE, 526), Position = O(X, 48), BackgroundTransparency = 1, Parent = body })
local stage = new("Frame", { Size = O(WIDE - 4, 292), Position = O(2, 3), BackgroundColor3 = C.ink, BorderSizePixel = 0, ClipsDescendants = true, Parent = side }, { S.border() })
local floor = new("Frame", { Size = U2(1, 0, 0, 58), Position = U2(0, 0, 1, -58), BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = stage })
local big = text({ Text = "", Size = U2(1, 0, 0, 110), Position = O(0, -8), TextXAlignment = CENTER, FontFace = S.HEAVY, TextSize = 104, TextTransparency = 0.65, Parent = stage })
local view = new("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(165, 165, 175), LightColor = C.white, LightDirection = V(-0.5, -1, 0.8), ZIndex = 2, Parent = stage })
local world = new("WorldModel", { Parent = view })
local cam = new("Camera", { FieldOfView = 34, CFrame = CFrame.lookAt(V(0, 0.9, -13), V(0, 0.15, 0)), Parent = view })
view.CurrentCamera = cam
local note = text({ Text = "", Size = U2(1, -16, 0, 14), Position = U2(0, 8, 1, -20), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.white, ZIndex = 3, Parent = stage })
local chip = text({ Text = "", Size = O(84, 18), Position = O(8, 8), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = SZ.caption, BackgroundTransparency = 0, ZIndex = 3, Parent = stage })
local name = text({ Text = "", Size = O(WIDE - 4, 52), Position = O(2, 302), FontFace = S.COMIC, TextSize = 24, TextWrapped = true, TextYAlignment = TOP, Parent = side })
local who = text({ Text = "", Size = O(WIDE - 4, 14), Position = O(2, 328), FontFace = S.BOLD, TextSize = SZ.caption, Parent = side })
local noteL = text({ Text = "", Size = O(WIDE - 4, 70), Position = O(2, 346), FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextYAlignment = TOP, Parent = side })
local how = text({ Text = "", Size = O(WIDE - 4, 44), Position = O(2, 418), FontFace = S.BOLD, TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Bottom, Parent = side })
local act = S.button({ Name = "Act", Text = "", Size = O(WIDE - 4, 40), Position = O(2, 470) }, function()
	local p, d = UI.profile, K.list[sel]
	if not ready(p) then return end
	if K.has(p, sel) then tell(UI.request("dress", d.who, not K.worn(p, d.who) and sel or K.worn(p, d.who).id ~= sel and sel or nil))
	else tell(UI.request("skin", sel)) end
	paint()
end, "command")
act.Parent = side
msg = text({ Text = "", Size = O(WIDE - 4, 16), Position = O(X + 2, 565), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = body })

local shown -- { id, model, motors, fx }
local kept, keptOrder = {}, {} -- the last dozen, so that going back to one is at once
local yaw, dragging, wanted = 0.35, nil, 0
view.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = i.Position.X end end)
UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then yaw += (i.Position.X - dragging) * 0.012 dragging = i.Position.X end
end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = nil end end)
local function clear()
	if not shown then return end
	if shown.fx then shown.fx.destroy() end
	if shown.model then shown.model.Parent = nil end
	shown = nil
end
local function stand(id) -- the player's own avatar, wearing it
	if shown and shown.id == id then return end
	clear()
	shown = { id = id, motors = {} }
	wanted += 1
	local mine, token, d = shown, wanted, K.list[id]
	note.Text = "FINDING IT IN YOUR SIZE..."
	task.spawn(function()
		if not kept[id] then
			local ok, m
			for try = 1, 4 do -- quick clicks can hit the server's request limit
				ok, m = UI.request("preview", d.who, "O", id)
				if token ~= wanted then return end
				if ok then break end
				task.wait(0.25 * try)
				if token ~= wanted then return end
			end
			if not ok or not m then note.Text = "IT WON'T COME OUT OF THE WARDROBE." mine.failed = true return end
			kept[id] = m:Clone()
			local hand = kept[id]:FindFirstChild("RightHand")
			local c = Characters.list[d.who]
			if hand then B.weapon(c.weapon, hex(c.weaponColor), hand, UI.profile and Cards.look(UI.profile, d.who) or c.model) end
			table.insert(keptOrder, id)
			if #keptOrder > 12 then local old = table.remove(keptOrder, 1) kept[old]:Destroy() kept[old] = nil end
		end
		if shown ~= mine then return end
		mine.model = kept[id]
		mine.model:PivotTo(CFrame.new())
		mine.model.Parent = world
		for joint, part in Poses.JOINTS do
			local at = mine.model:FindFirstChild(part)
			mine.motors[joint] = at and at:FindFirstChild(joint)
		end
		mine.fx = d.fx and SkinFX.new(d.fx, world)
		note.Text = "DRAG TO TURN"
	end)
end
me.CharacterAppearanceLoaded:Connect(function() for id, m in kept do if not shown or shown.id ~= id then m:Destroy() kept[id] = nil table.remove(keptOrder, table.find(keptOrder, id)) end end end)
RunService.RenderStepped:Connect(function()
	if not window.Visible or not side.Visible or not shown or not shown.model then return end
	local t, d = os.clock(), K.list[shown.id]
	local at = CFrame.Angles(0, yaw + math.sin(t * 0.5) * 0.25, 0)
	shown.model:PivotTo(at)
	local pose = Poses.idle(d.idle or Characters.list[d.who].idle, t)
	for joint, motor in shown.motors do motor.Transform = pose[joint] or CFrame.identity end
	if shown.fx then
		local parts, cfs = shown.fx.step(t, at, 1, cam.CFrame.Position)
		for i, p in parts do p.CFrame = cfs[i] end
	end
end)

------------------------------------------------------------------ writing it all in
local function paintSide(p)
	local d, c = K.list[sel], Characters.list[K.list[sel].who]
	local col, has, worn = hex(d.color), K.has(p, sel), K.worn(p, d.who)
	stand(sel)
	stage.BackgroundColor3, floor.BackgroundColor3 = col:Lerp(C.ink, 0.5), col:Lerp(C.ink, 0.88)
	big.Text, big.TextColor3 = first(d.who), col:Lerp(C.white, 0.2)
	big.TextSize = #big.Text > 7 and 82 or 104
	local rare = hex(K.rarity[d.rarity])
	chip.Text, chip.BackgroundColor3, chip.TextColor3 = d.rarity:upper(), rare, S.onColor(rare)
	name.Text = d.name
	local two = name.TextBounds.Y > 30 and 24 or 0
	who.Position, noteL.Position = O(2, 328 + two), O(2, 346 + two)
	who.Text, who.TextColor3 = c.name:upper() .. " · " .. K.set(d.set).name, ink(c.color)
	noteL.Text = d.note
	local why, price = K.where(p, sel), d.cost and K.price(sel)
	if has then how.Text, how.TextColor3 = worn == d and "THEY HAVE IT ON." or "IT'S YOURS.", C.health
	elseif why then how.Text, how.TextColor3 = why:upper(), C.danger
	elseif not p.Owned[d.who .. "_O"] then how.Text, how.TextColor3 = "ALCHEMIZE " .. first(d.who) .. " FIRST.", C.danger
	else how.Text, how.TextColor3 = p.Grist < price and string.format("%d GRIST TO GO.", price - p.Grist) or price < d.cost and "A QUARTER OFF THIS WEEK." or d.season and "ONLY OUT FOR " .. K.seasons[d.season].name .. "." or "", C.dim end
	local can = has or not why and p.Owned[d.who .. "_O"] and p.Grist >= (price or math.huge)
	S.setCommand(act, has and (worn == d and "TAKE IT OFF" or "WEAR IT") or price and price .. " GRIST" or "NOT YET")
	S.enable(act, can and true or false)
	fresh[sel] = nil
end
local function paintPlates(p)
	for id, r in rows do
		local d = K.plates[id]
		local n, paid = K.count(p, d.ids), K.gotPlate(p, id)
		if d.own then r.f.Visible = paid end
		r.face.Text = d.left .. " " .. Characters.list[d.who or p.Selected].handle .. " " .. d.right
		r.face.TextTransparency = (paid or n == #d.ids) and 0 or 0.55
		r.face.BackgroundTransparency = r.face.TextTransparency
		r.line.Text = paid and "YOURS" or string.format("%d OF %d · PAYS %d GRIST AND THIS PLATE", n, #d.ids, d.pay * #d.ids)
		r.go.Text = paid and (p.Plate == id and "TAKE IT OFF" or "WEAR IT") or n == #d.ids and "COLLECT" or "SEE THEM"
		local base = (not paid and n == #d.ids or p.Plate == id) and P.green or C.paper
		r.go.BackgroundColor3 = base
		r.go:SetAttribute("Base", base:ToHex())
	end
end
function paint()
	local p = UI.profile
	if not ready(p) or not window.Visible then return end
	local new_ = {}
	for id in fresh do new_[K.list[id].set] = true end
	for k, b in tabs do
		b.BackgroundColor3, b.TextColor3 = k == tab and C.ink or C.paper, k == tab and C.paper or C.ink
		b:SetAttribute("Base", b.BackgroundColor3:ToHex())
		b.New.Visible = new_[k] == true or k == "plates" and (function() for id in K.plates do if not p.SkinPay[id] and K.whole(p, id) then return true end end return false end)()
	end
	local outfits = tab == "outfits"
	local plates = tab == "plates"
	outF.Visible = outfits
	grid.Visible, foot.Visible, plateF.Visible = not plates and not outfits, not plates and not outfits and tab ~= "week", plates
	local set = K.set(tab)
	say.Text = outfits and "What you have on now, kept under a number: who you are, what they're wearing and the plate round your name." or plates and "Wear one round your name for everybody to see. A whole collection gives one, and so does everything that one person has." or tab == "week" and "Three things a quarter cheaper until the week turns over, and whatever holiday it happens to be." or set and set.say or "Everything there is for " .. Characters.list[tab:sub(3)].name .. "."
	paintSide(p)
	if plates then return paintPlates(p) end
	if outfits then return paintOutfits(p) end
	local list = on(tab)
	local cheap = K.featured()
	for _, t in tiles do t.b.Visible = false end
	for i, id in list do
		local t = tiles[id] or tile(id)
		tiles[id] = t
		local d, has = K.list[id], K.has(p, id)
		local why = K.where(p, id)
		t.b.LayoutOrder, t.b.Visible = i, true
		for _, a in { t.art, t.under or nil } do a.ImageColor3 = has and C.white or Color3.fromRGB(185, 185, 195) end
		t.back.BackgroundColor3 = has and t.col:Lerp(C.ink, 0.35) or t.col:Lerp(C.ink, 0.7)
		local worn = K.worn(p, d.who)
		t.line.Text = has and (worn == d and "● WEARING IT" or "YOURS") or why and (d.season and K.seasons[d.season].name or why:upper()) or K.price(id) .. " GRIST"
		t.line.TextColor3 = has and C.health or why and C.dim or C.ink
		t.new.Visible, t.off.Visible = fresh[id] == true, not has and table.find(cheap, id) ~= nil
		local col = has and C.white or C.page
		t.b.BackgroundColor3 = col
		t.b:SetAttribute("Base", col:ToHex())
		t.b.UIStroke.Thickness, t.b.UIStroke.Color = id == sel and 4 or 2, id == sel and C.danger or C.ink
	end
	if tab == "week" then return end
	local d = K.plates[tab]
	local n, all, ids = K.count(p, list), K.count(p), #list
	tally.Text = string.format("%d OF %d HERE · %d OF %d IN ALL", n, ids, all, #K.order)
	fill.BackgroundColor3 = n >= ids and C.gold or C.pester
	S.tween(fill, 0.4, { Size = UDim2.fromScale(n / ids, 1) })
	collect.Visible = d ~= nil and n >= ids
	pays.Text = d and (p.SkinPay[tab] and "THE PLATE IS YOURS" or string.format("ALL OF THEM: %d GRIST AND A PLATE FOR YOUR NAME", d.pay * #d.ids)) or ""
	if collect.Visible then
		collect.Text = p.SkinPay[tab] and (p.Plate == tab and "TAKE THE PLATE OFF" or "WEAR THE PLATE") or "COLLECT " .. d.pay * #d.ids
		local base = p.SkinPay[tab] and C.paper or P.green
		collect.BackgroundColor3 = base
		collect:SetAttribute("Base", base:ToHex())
	end
end
function show(id)
	sel = id
	msg.Text = ""
	yaw = 0.35
	paint()
end
function Wardrobe.open(where) -- a character, a skin, a page, or nothing for wherever it was left
	if K.list[where] then turn(K.list[where].set) sel = where
	elseif Characters.list[where or ""] then
		local ids = K.of(where)
		if #ids > 0 then
			tab, sel = "w_" .. where, ids[1]
			local worn = UI.profile and ready(UI.profile) and K.worn(UI.profile, where)
			if worn then sel = worn.id end
		end
	elseif where then turn(where)
	elseif tab:sub(1, 2) == "w_" then turn("week") end
	msg.Text = ""
	UI.present(window)
	paint()
	Audio.play("select", 0.7)
end
UI.openWardrobe = Wardrobe.open
Net.FX.OnClientEvent:Connect(function(kind, d) if kind == "openwardrobe" then Wardrobe.open(d.who) end end)

------------------------------------------------------------------ the screen on the machine: one skin after another
task.spawn(function()
	local dial
	for _ = 1, 60 do dial = workspace:FindFirstChild("Wardrobifier", true) if dial then break end task.wait(1) end
	if not dial then return end
	local g = new("SurfaceGui", { Name = "Dial", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 0, Parent = dial })
	local art = new("ImageLabel", { Size = O(110, 110), Position = O(8, 10), BorderSizePixel = 0, Parent = g })
	local top = text({ Text = "", Size = O(124, 24), Position = O(124, 14), FontFace = S.BOLD, TextSize = 17, TextColor3 = P.green, Parent = g })
	local low = text({ Text = "", Size = O(122, 82), Position = O(124, 40), FontFace = S.COMIC, TextSize = 21, TextWrapped = true, TextYAlignment = TOP, TextColor3 = P.paper, Parent = g })
	local rng = Random.new()
	while dial.Parent do
		if (workspace.CurrentCamera.CFrame.Position - dial.Position).Magnitude < 120 then
			local d = K.list[K.order[rng:NextInteger(1, #K.order)]]
			pcall(ContentProvider.PreloadAsync, ContentProvider, { picture(d) })
			art.Image, art.BackgroundColor3 = picture(d), hex(d.color):Lerp(C.ink, 0.3)
			top.Text, low.Text = first(d.who), d.name
		end
		task.wait(4)
	end
end)

------------------------------------------------------------------ a new one, as it is earned
local pop = S.button({ Name = "NewSkin", Text = "", Size = O(300, 78), Position = U2(1, 320, 0.38, 0), Visible = false, ZIndex = 6 }, function() end)
pop.Parent = UI.gui
pop.UIStroke.Thickness = 4
local popArt = new("ImageLabel", { Size = O(66, 66), Position = O(6, 6), BorderSizePixel = 0, Parent = pop }, { S.border() })
text({ Text = "NEW IN THE WARDROBE", Size = O(210, 16), Position = O(82, 7), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = pop })
local popName = text({ Text = "", Size = O(212, 48), Position = O(82, 24), FontFace = S.COMIC, TextSize = 19, TextWrapped = true, TextYAlignment = TOP, Parent = pop })
local popId
pop.Activated:Connect(function() if popId and not me:GetAttribute("Run") and not me:GetAttribute("Match") then Wardrobe.open(popId) end end)
local known, waiting, popping = nil, {}, false
local function popNext()
	if popping then return end
	popping = true
	while #waiting > 0 do
		popId = table.remove(waiting, 1)
		local d = K.list[popId]
		if #waiting >= 4 then popName.Text = #waiting + 1 .. " NEW THINGS TO WEAR" table.clear(waiting)
		else popName.Text = d.name .. (d.cost and "\n" .. d.cost .. " GRIST" or "") end
		popArt.Image, popArt.BackgroundColor3 = picture(d), hex(d.color):Lerp(C.ink, 0.35)
		Kit.turn(pop)
		pop.Position, pop.Visible = Kit.out(300, 0.38), true
		Audio.play("select", 0.6)
		S.tween(pop, 0.3, { Position = Kit.home(300, 78, 0.38) })
		task.wait(3)
		S.tween(pop, 0.25, { Position = Kit.out(300, 0.38) })
		task.wait(0.3)
		pop.Visible = false
		Kit.over(pop)
	end
	popping = false
end
local due = false
local function look() -- what a save can now wear, or can now buy that had to be earned first, against what it could before
	if due then return end
	due = true
	task.delay(known and 0.6 or 0, function()
		due = false
		local p = UI.profile
		if not ready(p) then return end
		local first_ = known == nil
		known = known or {}
		for _, id in K.order do
			if not known[id] and K.list[id].get and K.earned(p, id) then
				known[id] = true
				if not first_ then fresh[id] = true table.insert(waiting, id) end
			end
		end
		paint()
		if #waiting > 0 then task.spawn(popNext) end
	end)
end
local was = UI.setProfile
function UI.setProfile(p)
	was(p)
	look()
end

return Wardrobe
