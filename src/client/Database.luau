--[[ CHARACTER DATABASE: the roster as files in a damaged archive, with the subject standing on the menu world's stage.
Reads Characters and the player's profile; buying and choosing go through the same server requests as the lobby's Alchemiter. ]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Marks = require(Shared.Marks)
local Progress = require(Shared.Progress)
local Research = require(Shared.Research)
local As = require(Shared.Ascents)
local B = require(Shared.Builders)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local World = require(script.Parent.MenuWorld)
local Dolls = require(script.Parent.Dolls)
local UI = require(script.Parent.UI)

local P, new, text, V, CF, A = S.P, S.new, S.text, Vector3.new, CFrame.new, CFrame.Angles
local Database = { open = false }
local W, H = 1180, 640
local PAPER = P.paper

local function aspectOf(c) return c.classpect:match(" of (%a+)$") or "Guardian" end
local function bright(c) c = S.hex(c) return S.onColor(c) == S.C.white and c:Lerp(PAPER, 0.35) or c end -- canon colours, lifted to read on the void

------------------------------------------------------------------ signature effects: one per aspect
-- orbit = { count, size, radius, height, speed, shape, wobble }, emit = { rate, lifetime, speed, size, upward pull }, beat = seconds between rings
local EFFECT = {
	Breath = { color = "BFDFFF", orbit = { 10, V(0.14, 0.14, 2.6), 5, 7, 2.4, nil, 0.5 }, emit = { 20, 2, 5, 0.2, 2 } },
	Light = { color = "FFD84D", orbit = { 8, V(0.2, 9, 0.2), 6.5, 0, 0.25, nil, 0.2 }, emit = { 34, 3, 3, 0.26, 5 } },
	Time = { color = "FF4B4B", orbit = { 12, V(0.5, 0.2, 1.3), 5.5, 0, 0.52, nil, 0 }, beat = 1 },
	Space = { color = "B8FFB0", orbit = { 5, V(1.1, 1.1, 1.1), 7, 3, 0.5, "Ball", 1.2 }, emit = { 24, 4, 0.6, 0.16, 0 } },
	Life = { color = "8DF06A", orbit = { 9, V(0.7, 0.1, 0.4), 4.6, 7, 0.9, nil, 0.8 }, emit = { 18, 3, 2, 0.3, 4 } },
	Void = { color = "5A6BFF", orbit = { 14, V(0.5, 0.5, 0.5), 7, 8, -0.7, nil, 1.6 }, beat = 2.4, inward = true },
	Heart = { color = "FF6FB5", orbit = { 6, V(0.6, 0.6, 0.6), 4.4, 2, 1.1, "Ball", 0.4 }, beat = 0.85 },
	Hope = { color = "FFF1A8", orbit = { 10, V(0.25, 0.08, 1.2), 6, 8, 0.4, nil, 0.7 }, emit = { 30, 4, 1, 0.3, -1.5 } },
	Mind = { color = "4DF0D0", orbit = { 9, V(0.15, 2, 0.15), 5, 5, 1.6, nil, 2.2 }, beat = 1.6 },
	Blood = { color = "E0343F", orbit = { 16, V(0.5, 0.18, 0.8), 5, 0.6, 0.6, nil, 0.3 }, emit = { 14, 2, 1, 0.24, -4 } },
	Rage = { color = "A04DFF", orbit = { 9, V(0.3, 2.6, 0.3), 5.4, 4, 2.8, nil, 3 }, emit = { 26, 1, 9, 0.3, 0 } },
	Doom = { color = "FFE34D", orbit = { 11, V(0.14, 1.2, 0.14), 5.2, 6, 2, nil, 2.6 }, emit = { 24, 1.4, 6, 0.2, -6 } },
	Guardian = { color = "FF9A3D", orbit = { 6, V(0.1, 0.5, 4.5), 5, 5, 3.4, nil, 0.2 }, emit = { 12, 1, 12, 0.14, 0 } },
}
for _, id in Characters.order do assert(EFFECT[aspectOf(Characters.list[id])], "no signature effect for " .. id) end

local fx -- the running effect
local function clearFx() if fx then fx.folder:Destroy() fx = nil end end
local function startFx(aspect, gt)
	clearFx()
	local e = EFFECT[aspect]
	local folder, color = new("Folder", { Name = "DatabaseFX", Parent = workspace }), B.hex(e.color)
	fx = { e = e, folder = folder, color = color, parts = {}, t0 = os.clock(), beatT = os.clock(), gt = gt }
	for i = 1, e.orbit[1] * (gt and 2 or 1) do
		fx.parts[i] = B.part({ Size = e.orbit[2], Color = color:Lerp(P.void, 0.25 + i % 3 * 0.12), Material = "Neon", Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Shape = e.orbit[6] and Enum.PartType[e.orbit[6]] or nil, Parent = folder })
	end
	if e.emit then
		local at = B.part({ Size = V(9, 0.2, 9), Transparency = 1, CanCollide = false, CanQuery = false, CFrame = World.stage * CF(0, e.emit[5] < 0 and 11 or 0.2, 0), Parent = folder })
		new("ParticleEmitter", { Rate = e.emit[1] * (gt and 2 or 1), Lifetime = NumberRange.new(e.emit[2] * 0.6, e.emit[2]), Speed = NumberRange.new(e.emit[3] * 0.4, e.emit[3]), Size = NumberSequence.new(e.emit[4], 0),
			Acceleration = V(0, e.emit[5], 0), SpreadAngle = Vector2.new(40, 40), Color = ColorSequence.new(color), LightEmission = 1, LightInfluence = 0, Parent = at })
	end
end
local function stepFx(t)
	if not fx then return end
	local e, o, age = fx.e, fx.e.orbit, t - fx.t0
	local n, alpha = #fx.parts, 1 - math.clamp(age / 0.6, 0, 1) * 0.55
	for i, p in fx.parts do
		local a = i / n * math.pi * 2 + t * o[5]
		local r = o[3] + math.sin(t * 0.9 + i * 1.7) * o[7] * 0.4
		local y = 4 + (o[4] > 0 and ((i / n * 2.6 + t * 0.12) % 1 - 0.5) * o[4] or 0) + math.sin(t * 1.3 + i) * o[7] * 0.3
		if e.inward then r *= 1.2 - (t * 0.25 + i / n) % 1 end
		p.CFrame = World.stage * CF(math.cos(a) * r, y, math.sin(a) * r) * A(0, -a, 0) * A(math.sin(t + i) * o[7] * 0.3, 0, math.cos(t * 1.2 + i) * o[7] * 0.2)
		p.Transparency = alpha
	end
	if e.beat and t - fx.beatT > e.beat then
		fx.beatT = t
		World.ring(V(0, 2.4, 0), 9, fx.color, 0.7)
	end
end

------------------------------------------------------------------ panels
local root, tiles, status, list = nil, {}, nil, nil
local L, filter = {}, nil -- the record's labels
local sel, form, doll, yaw, dragging, token, unlocking = "john", "O", nil, 0, nil, 0, false
local show

local function owned(id, f) return UI.profile ~= nil and UI.profile.Owned[id .. "_" .. f] == true end
local function integrity() -- how much of the archive has been recovered
	local have, all = 0, 0
	for _, id in Characters.order do
		for f in Characters.list[id].forms do all += 1 if owned(id, f) then have += 1 end end
	end
	return have, all
end

local function panel(x, w, title)
	local f = new("Frame", { Size = UDim2.fromOffset(w, H), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = P.void, BackgroundTransparency = 0.16, BorderSizePixel = 0, Parent = root }, { S.border(PAPER, 3) })
	local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = PAPER, BorderSizePixel = 0, Parent = f })
	text({ Text = title, Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.void, Parent = bar })
	return f
end

local function paintTiles()
	for id, t in tiles do
		local c, has = Characters.list[id], owned(id, "O")
		local col = S.hex(c.color)
		local on = id == sel
		t.b.BackgroundColor3 = has and col or P.dusk
		t.init.Text = has and c.initials or Kit.corrupt(c.initials, 0.6)
		t.init.TextColor3 = has and S.onColor(col) or P.cyan:Lerp(P.dusk, 0.35)
		t.name.Text = (has and c.name:match("^%S+") or Kit.corrupt(c.name:match("^%S+"), 0.4)):upper()
		t.name.TextColor3 = has and S.onColor(col) or P.dream
		t.edge.Color, t.edge.Thickness = on and P.green or (owned(id, "GT") and P.gold or P.void), on and 4 or 2
	end
	local have, all = integrity()
	status.Text = string.format("ARCHIVE INTEGRITY %d%%   GRIST %s", math.floor(have / all * 100), UI.profile and UI.profile.Grist or "?")
end

local function follow() -- keeps the chosen tile in view; measured on screen because the panel is scaled
	local b = tiles[sel].b
	local top, pad = b.AbsolutePosition.Y - list.AbsolutePosition.Y, b.AbsoluteSize.Y * 0.4
	local under = top + b.AbsoluteSize.Y + pad - list.AbsoluteSize.Y
	if top < pad then list.CanvasPosition += Vector2.new(0, top - pad) elseif under > 0 then list.CanvasPosition += Vector2.new(0, under) end
end

local function record() -- fills in the right-hand panel for sel/form
	local c, p = Characters.list[sel], UI.profile
	local has = owned(sel, form)
	local known = owned(sel, "O")
	local col = bright(c.color)
	L.sign.Text = c.sign and "" or c.initials
	Marks.show(L.sign.In, c.sign and sel or nil, 0.13, col)
	L.sign.TextColor3, L.bar.BackgroundColor3 = col, S.hex(c.color)
	L.name.TextColor3 = known and PAPER or P.cyan
	L.handle.TextColor3 = col
	if known then
		L.name.Text, L.class.Text = c.name:upper(), ((form == "GT" and "GOD TIER // " or "") .. c.classpect):upper()
		L.handle.Text = string.format("%s [%s]  //  %s", c.handle, c.initials, c.specibus)
		L.bio.Text = c.bio
	else -- damage is redrawn now and then by the loop below
		L.name.Text, L.class.Text = Kit.corrupt(c.name:upper(), 0.35), Kit.corrupt(c.classpect:upper(), 0.5)
		L.handle.Text = "FILE INCOMPLETE  //  SOURCE UNKNOWN"
		L.bio.Text = Kit.corrupt(c.bio, 0.45)
	end
	L.gt.Visible, L.gtNone.Visible = c.forms.GT ~= nil, c.forms.GT == nil
	L.paintO(form == "O") L.paintGT(form == "GT")
	for i, r in L.ab do
		local a = c.forms[form].abilities[i]
		r.frame.Visible = a ~= nil
		if a then
			r.key.Text = Settings.label("ability" .. i)
			r.name.Text = has and a.name:upper() or Kit.corrupt(a.name:upper(), 0.5)
			r.desc.Text = has and a.desc or "[ DATA LOST ]"
			r.name.TextColor3 = a.ult and P.gold or PAPER
		end
	end
	local want, state = nil, has and "RECOVERED" or "CORRUPTED"
	if not p then want = "WAITING FOR PROFILE"
	elseif p.Selected == sel and p.Form == form then want, state = "THIS IS YOU", "IN USE"
	elseif has then want = "BE " .. c.name:match("^%S+"):upper()
	elseif form == "O" and c.need and Progress.stat(p, c.need.stat) < c.need.n then want = string.format("%s (%d/%d)", c.need.text:upper(), Progress.stat(p, c.need.stat), c.need.n)
	elseif form == "GT" then want = known and string.format("THE ASCENT // %d OF 5", As.count(p, sel)) or "RECOVER THE NORMAL FORM FIRST"
	elseif Research.lock(p, sel, form) then want = Research.lock(p, sel, form):upper()
	else want = "RECOVER FILE // " .. c.price .. " GRIST" end
	L.action.Text = "==> " .. want
	L.file.Text = "OPEN THEIR FILE // " .. (p and Research.percent(p, sel) or 0) .. "%"
	L.paintAction(state ~= "IN USE")
	L.state.Text, L.state.TextColor3 = "STATUS: " .. state, has and P.green or P.blood
	L.msg.Text = ""
end

local function stageIt() -- puts the subject on the stage; files not yet recovered stay a shape with an outline
	token += 1
	local mine, id, f = token, sel, form
	if doll then Dolls.remove(doll) doll = nil end
	clearFx()
	local c = Characters.list[id]
	World.stageColor(bright(c.color), f == "GT")
	L.loading.Visible = true
	task.spawn(function()
		local d = Dolls.get(id, f)
		if mine ~= token or not Database.open then return end
		L.loading.Visible = d == nil
		if not d then return end
		doll, yaw = d, 0
		Dolls.put(d, World.stage, workspace)
		local has = owned(id, f)
		Dolls.silhouette(d, not has, P.void, P.cyan)
		World.ring(V(0, 2.4, 0), 14, bright(c.color), 0.6)
		if has then
			startFx(aspectOf(c), f == "GT")
			Dolls.pose(d, f == "GT" and "god_" .. id or "show_" .. c.idle, 2.4)
			Audio.cue(aspectOf(c), f == "GT")
		else
			Audio.play("glitch", 0.7)
			Kit.bars(root.Parent, 0.2, 6)
		end
	end)
end

show = function(id, f)
	if unlocking then return end
	if f == "GT" and not Characters.list[id].forms.GT then f = "O" end
	local changed = id ~= sel or f ~= form or not doll
	sel, form = id, f
	record()
	paintTiles()
	if changed then follow() stageIt() end
end

local function unlock() -- the file repairs itself in front of you
	local c, gt, aspect = Characters.list[sel], form == "GT", aspectOf(Characters.list[sel])
	local col = bright(c.color)
	local d = doll
	unlocking = true
	Audio.play("windup", 1, gt and 0.8 or 1)
	local t0 = os.clock()
	while os.clock() - t0 < (gt and 1.9 or 1.2) do
		local k = (os.clock() - t0) / (gt and 1.9 or 1.2)
		L.name.Text = Kit.corrupt(c.name:upper(), 0.9 - k * 0.8)
		if d then d.hl.OutlineColor = P.cyan:Lerp(col, k) end
		if math.random() < 0.4 then Audio.play("static", 0.25 + k * 0.4) Kit.bars(root.Parent, 0.08, 5) end
		World.shake(0.1 + k * 0.5)
		task.wait(0.09)
	end
	if Settings.values.flashes then
		local white = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPER, BorderSizePixel = 0, ZIndex = 60, Parent = root.Parent })
		S.tween(white, 0.7, { BackgroundTransparency = 1 })
		task.delay(0.8, white.Destroy, white)
	end
	Audio.play("impact")
	Audio.cue(aspect, gt)
	World.shake(gt and 2.4 or 1.4)
	World.ripple()
	World.surge(1)
	for i = 0, gt and 3 or 1 do
		task.delay(i * 0.16, function()
			World.ring(V(0, 2.4 + i * 2, 0), 26, col, 0.9)
			World.burst(V(0, 5 + i, 0), i % 2 == 0 and col or PAPER, 60)
		end)
	end
	task.delay(1.4, function() World.surge(0) end)
	unlocking = false
	if not Database.open then return end
	if d then
		Dolls.silhouette(d, false)
		startFx(aspect, gt)
		Dolls.pose(d, gt and "arrive" or "show_" .. c.idle, 2.2)
	end
	record()
	paintTiles()
	local b = L.banner
	b.name.Text, b.sub.Text = gt and c.classpect:upper() or c.name:upper(), gt and "HAS ASCENDED" or "FILE RECOVERED"
	b.frame.BackgroundColor3, b.frame.Visible, b.frame.Size = PAPER, true, UDim2.fromOffset(0, 92)
	b.bar.BackgroundColor3 = S.hex(c.color)
	S.tween(b.frame, 0.35, { Size = UDim2.fromOffset(470, 92) })
	task.delay(2.6, function() S.tween(b.frame, 0.25, { Size = UDim2.fromOffset(0, 92) }).Completed:Wait() b.frame.Visible = false end)
end

local function act()
	local p = UI.profile
	if not p or unlocking or (p.Selected == sel and p.Form == form) then return end
	local has = owned(sel, form)
	if has then
		local ok, msg = UI.request("select", sel, form, true)
		L.msg.Text, L.msg.TextColor3 = (msg or ""):upper(), ok and P.green or P.blood
		if ok then
			Audio.cue(aspectOf(Characters.list[sel]), form == "GT")
			World.ring(V(0, 2.4, 0), 20, P.green, 0.7)
			if doll then Dolls.pose(doll, "arrive", 1.6) end
			paintTiles()
		end
	elseif form == "GT" or Research.lock(p, sel, form) then
		UI.openFile(sel)
	else
		unlocking = true -- the profile update that follows must not redraw the record before the reveal does
		local id, got = sel, form
		local ok, msg = UI.request("buy", sel, form)
		if ok then task.spawn(require(script.Parent.Unlock), UI.request, id, got, function() UI.request("select", id, got, true) end) end
		unlocking = false
		if ok then unlock() else
			Audio.play("deny")
			L.msg.Text, L.msg.TextColor3 = (msg or ""):upper(), P.blood
		end
	end
end

local function step(dir) -- previous or next file
	local i = table.find(Characters.order, sel)
	Audio.play("hover")
	show(Characters.order[(i - 1 + dir) % #Characters.order + 1], form)
end

function Database.build(parent)
	root = new("Frame", { Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 16), BackgroundTransparency = 1, Visible = false, Parent = parent }) -- clear of BACK above and the status strip below
	local fit = new("UIScale", { Parent = root })
	Kit.fit(fit, W, H, 124, 60)
	function Database.gap() return (330 - W / 2) * fit.Scale end -- from the middle of the screen to where the list ends: a phone's BACK stands there
	Kit.legible(root, 1.5)
	Kit.sized(function() root.Position = UDim2.new(0.5, 0, 0.5, Kit.short() and -8 or 16) end) -- phones have a small BACK beside it instead
	local left = panel(0, 330, "CHARACTER DATABASE")
	status = text({ Text = "", Size = UDim2.new(1, -24, 0, 20), Position = UDim2.new(0, 12, 1, -26), FontFace = S.BOLD, TextSize = 12, TextColor3 = P.green, Parent = left })
	list = new("ScrollingFrame", { Size = UDim2.new(1, -4, 0, H - 62), Position = UDim2.fromOffset(0, 30), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = P.green, Selectable = false, Parent = left })
	local y = 8
	for _, g in { { nil, "BETA SESSION" }, { "alpha", "ALPHA SESSION" }, { "troll", "ALTERNIA" }, { "beforus", "BEFORUS" }, { "guardian", "GUARDIANS" } } do
		text({ Text = g[2], Size = UDim2.fromOffset(300, 16), Position = UDim2.fromOffset(13, y), FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.dream:Lerp(PAPER, 0.4), Parent = list })
		y += 20
		local n = 0
		for _, id in Characters.order do
			local c = Characters.list[id]
			if (c.group or (c.troll and "troll") or nil) == g[1] then
				local edge = S.border(P.void, 2)
				local b = new("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.fromOffset(70, 62), Position = UDim2.fromOffset(13 + n % 4 * 76, y + math.floor(n / 4) * 69), SelectionImageObject = Kit.ring, Parent = list }, { edge })
				tiles[id] = { b = b, edge = edge,
					init = text({ Text = "", Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 3), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextSize = 30, Parent = b }),
					name = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 42), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 11, Parent = b }) }
				b.MouseEnter:Connect(function() Audio.play("hover") S.tween(b, 0.12, { Rotation = -3 }) end)
				b.MouseLeave:Connect(function() S.tween(b, 0.12, { Rotation = 0 }) end)
				b.Activated:Connect(function() Audio.play("select", 0.7) show(id, form) end)
				n += 1
			end
		end
		y += math.ceil(n / 4) * 69 + 4
	end
	local room = new("UIPadding", { Parent = list })
	Kit.sized(function() -- on a phone Roblox's own buttons lie over the top of the list
		local down = Kit.short() and 68 or 0
		room.PaddingTop, list.CanvasSize = UDim.new(0, down), UDim2.fromOffset(0, y + 4 + down)
	end)

	local right = panel(W - 360, 360, "RECORD")
	L.state = text({ Text = "", Size = UDim2.fromOffset(200, 28), Position = UDim2.new(1, -210, 0, 34), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 12, Parent = right })
	L.bar = new("Frame", { Size = UDim2.fromOffset(8, 66), Position = UDim2.fromOffset(14, 66), BorderSizePixel = 0, Parent = right })
	L.sign = text({ Text = "", Size = UDim2.fromOffset(70, 28), Position = UDim2.fromOffset(14, 34), FontFace = S.COMIC, TextSize = 26, Parent = right })
	new("Frame", { Name = "In", Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = L.sign })
	L.name = text({ Text = "", Size = UDim2.fromOffset(314, 42), Position = UDim2.fromOffset(32, 62), FontFace = S.COMIC, TextSize = 40, TextScaled = true, Parent = right })
	new("UITextSizeConstraint", { MaxTextSize = 40, Parent = L.name })
	L.class = text({ Text = "", Size = UDim2.fromOffset(314, 20), Position = UDim2.fromOffset(33, 108), FontFace = S.BOLD, TextSize = 14, TextColor3 = PAPER, Parent = right })
	L.handle = text({ Text = "", Size = UDim2.fromOffset(334, 18), Position = UDim2.fromOffset(14, 140), FontFace = S.BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = right })
	L.bio = text({ Text = "", Size = UDim2.fromOffset(332, 62), Position = UDim2.fromOffset(14, 164), FontFace = S.CLEAN, TextSize = 16, TextColor3 = PAPER, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = right })
	local _
	_, L.paintO = Kit.chip({ Text = "NORMAL", Size = UDim2.fromOffset(162, 30), Position = UDim2.fromOffset(14, 236), Parent = right }, function() show(sel, "O") end)
	L.gt, L.paintGT = Kit.chip({ Text = "GOD TIER", Size = UDim2.fromOffset(162, 30), Position = UDim2.fromOffset(184, 236), Parent = right }, function() show(sel, "GT") end, P.gold)
	L.gtNone = text({ Text = "NEVER ASCENDED", Size = UDim2.fromOffset(162, 30), Position = UDim2.fromOffset(184, 236), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 12, TextColor3 = P.dream, Parent = right })
	L.ab = {}
	for i = 1, 3 do
		local f = new("Frame", { Size = UDim2.fromOffset(332, 78), Position = UDim2.fromOffset(14, 278 + (i - 1) * 82), BackgroundColor3 = P.dusk, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = right })
		L.ab[i] = { frame = f,
			key = text({ Text = "", Size = UDim2.fromOffset(34, 24), Position = UDim2.fromOffset(6, 5), BackgroundTransparency = 0, BackgroundColor3 = PAPER, TextColor3 = P.void, TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 11, TextScaled = false, Parent = f }),
			name = text({ Text = "", Size = UDim2.fromOffset(282, 24), Position = UDim2.fromOffset(48, 5), FontFace = S.BOLD, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }),
			desc = text({ Text = "", Size = UDim2.fromOffset(320, 42), Position = UDim2.fromOffset(7, 33), FontFace = S.CLEAN, TextSize = 14, TextColor3 = P.dream:Lerp(PAPER, 0.55), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = f }) }
	end
	L.msg = text({ Text = "", Size = UDim2.fromOffset(332, 30), Position = UDim2.new(0, 14, 1, -106), FontFace = S.BOLD, TextSize = 12, TextWrapped = true, Parent = right })
	L.action, L.paintAction = Kit.chip({ Text = "", Size = UDim2.fromOffset(332, 54), Position = UDim2.new(0, 14, 1, -68), TextSize = 16, Parent = right }, act)
	Database.first = L.action

	-- middle: the stage is the world itself; only small labels float over it
	L.loading = text({ Text = "RECONSTRUCTING...", Size = UDim2.fromOffset(300, 24), Position = UDim2.fromOffset(436, 300), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.PIXEL, TextSize = 12, TextColor3 = P.cyan, Visible = false, Parent = root })
	Kit.chip({ Text = "<", Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(350, 300), TextSize = 22, Parent = root }, function() step(-1) end)
	Kit.chip({ Text = ">", Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(W - 360 - 64, 300), TextSize = 22, Parent = root }, function() step(1) end)
	L.file = Kit.chip({ Text = "", Size = UDim2.fromOffset(300, 34), Position = UDim2.fromOffset(436, H - 64), TextSize = 14, Parent = root }, function() UI.openFile(sel) end)
	text({ Text = "DRAG TO TURN", Size = UDim2.fromOffset(300, 16), Position = UDim2.fromOffset(436, H - 22), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.PIXEL, TextSize = 10, TextColor3 = PAPER, TextStrokeTransparency = 0.5, Parent = root })
	local bf = new("Frame", { Size = UDim2.fromOffset(0, 92), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(575, 40), BackgroundColor3 = PAPER, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, Rotation = -2, ZIndex = 20, Parent = root }, { S.border(P.void, 4) })
	L.banner = { frame = bf, bar = new("Frame", { Size = UDim2.new(1, 0, 0, 8), BorderSizePixel = 0, ZIndex = 21, Parent = bf }),
		name = text({ Text = "", Size = UDim2.new(1, 0, 0, 50), Position = UDim2.fromOffset(0, 10), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextSize = 46, TextColor3 = P.void, ZIndex = 21, Parent = bf }),
		sub = text({ Text = "", Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 62), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 15, TextColor3 = P.blood, ZIndex = 21, Parent = bf }) }

	UserInputService.InputBegan:Connect(function(i, gp)
		if not Database.open or gp or UI.reading() then return end -- a file may be open over it
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = i.Position.X
		elseif i.KeyCode == Enum.KeyCode.Left then step(-1)
		elseif i.KeyCode == Enum.KeyCode.Right then step(1)
		elseif i.KeyCode == Enum.KeyCode.Return then act() end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			yaw += (i.Position.X - dragging) * 0.012
			dragging = i.Position.X
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = nil end
	end)
	local nextDamage = 0
	RunService.RenderStepped:Connect(function(dt)
		if not Database.open then return end
		local t = os.clock()
		stepFx(t)
		if not doll then return end
		if not dragging then yaw *= math.exp(-dt * 0.5) end -- drifts back to face you
		local cf = World.stage * A(0, yaw + math.sin(t * 0.4) * 0.12, 0)
		local has = owned(sel, form)
		if not has and not unlocking then -- a damaged file will not hold still
			if t > nextDamage then
				nextDamage = t + 0.35 + math.random() * 1.6
				if owned(sel, "O") == false then
					local c = Characters.list[sel]
					L.name.Text, L.bio.Text = Kit.corrupt(c.name:upper(), 0.35), Kit.corrupt(c.bio, 0.45)
				end
				doll.hl.OutlineColor = math.random() < 0.3 and P.blood or P.cyan
			end
			if Settings.values.flashes and (t * 7) % 5 < 0.25 then cf *= CF(math.random() * 0.9 - 0.45, 0, 0) end
		end
		Dolls.put(doll, cf, workspace)
	end)
end

function Database.show(on)
	Database.open, root.Visible = on, on
	World.clearStage(on)
	if on then
		local p = UI.profile
		doll = nil
		show(p and p.Selected or "john", p and p.Form or "O")
	else
		token += 1
		if doll then Dolls.remove(doll) doll = nil end
		clearFx()
		World.stageNeutral()
	end
end
function Database.refresh() if Database.open and not unlocking then record() paintTiles() end end

return Database
