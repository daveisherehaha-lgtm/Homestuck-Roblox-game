--[[ Fills the Trophy Hall (server/Gallery) from this player's own save: shared/Exhibits says what stands where and whether
it has been met or beaten. Never met: a dust sheet. Met but not beaten: the black shape of him. Beaten: the whole thing, moving.
Only the bodies you could see are out, nearest first, and as many as this machine carries at a good frame rate (cap, which finds its own level between FEW and MANY).
Everything here is local and goes away when you leave. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Companions = require(Shared.Companions)
local Sprites = require(Shared.CompanionSprites)
local X = require(Shared.Exhibits)
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local Sculpt = require(script.Parent.Sculpt)
local U = require(script.Parent.Underlings)
local Creatures = require(script.Parent.Creatures)
local Dolls = require(script.Parent.Dolls)
local Research = require(Shared.Research)
local FoeFiles = require(Shared.FoeFiles)
local Database = require(script.Parent.Database)

local Gallery = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local O, P = Content.GALLERY, S.P
local FEW, MANY, NEAR = 4, 22, 92 -- bodies out at once, and how far away one can be seen
local me = Players.LocalPlayer
local cap, beat, judged = 10, 1 / 60, 0
game:GetService("RunService").Heartbeat:Connect(function(dt) beat += (math.min(dt, 0.2) - beat) * 0.04 end)
local hall -- { folder, foes, cast, ... } while you are inside

------------------------------------------------------------------ signs
local function sign(size, cf, ppx) -- a black panel with the menu's paper edge; returns the frame to write on
	local part = K.part(size, cf, P.void, nil, hall.folder, { CastShadow = false })
	local sg = S.new("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = ppx or 50, LightInfluence = 0, MaxDistance = 90, Parent = part })
	local f = S.new("Frame", { Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = sg }, { S.border(P.paper, 4) })
	return f, part
end
local function line(f, y, h, font, color, text)
	return S.text({ Size = UDim2.new(1, -16, h, 0), Position = UDim2.new(0, 8, y, 0), FontFace = font, TextScaled = true, TextColor3 = color, Text = text or "", TextXAlignment = Enum.TextXAlignment.Center, Parent = f })
end
local function prompt(part, action, object, dist, fn)
	local pr = S.new("ProximityPrompt", { ActionText = action, ObjectText = object, MaxActivationDistance = dist, RequiresLineOfSight = false, Parent = part })
	pr.Triggered:Connect(fn)
	return pr
end

------------------------------------------------------------------ the dust sheet
local sheet
local function sheetOf(f, cf) -- one drawn sheet, stretched to whoever is under it
	if sheet == nil then
		local ok, built = pcall(function()
			local rings = { { cf = CF(0, 1, 0), rx = 0, ry = 0 } }
			for _, r in { { 0.985, 0.09, 0 }, { 0.93, 0.17, 0 }, { 0.86, 0.19, 0.01 }, { 0.79, 0.25, 0.02 }, { 0.72, 0.36, 0.03 }, { 0.6, 0.4, 0.05 }, { 0.42, 0.42, 0.08 }, { 0.22, 0.45, 0.1 }, { 0.06, 0.5, 0.12 }, { 0, 0.52, 0.13 } } do
				local k = r[3]
				table.insert(rings, { cf = CF(0, r[1], 0) * A(math.pi / 2, 0, 0), rx = r[2], ry = r[2] * 0.86,
					prof = function(a) return 1 + k * (math.sin(a * 9) + 0.5 * math.sin(a * 5 + 1.3)) end }) -- the folds open out towards the floor
			end
			return require(script.Parent.Carve)({ { Sculpt.shape():loft(rings, 72), { color = S.hex("B4B2C0"), ink = 0.008 } } })
		end)
		sheet = ok and built or false
		if not ok then warn("[Gallery] couldn't draw a dust sheet: " .. tostring(built)) end
	end
	local size = V(f.w, f.h, f.w)
	local m = Instance.new("Model")
	if sheet then
		for _, pair in { { sheet.body, sheet.offset }, { sheet.ink, sheet.inkOffset } } do
			local p = pair[1]:Clone()
			p.Size, p.CFrame, p.Anchored = p.Size * size, cf * CF(pair[2] * size), true
			p.Parent = m
		end
	else -- meshes not allowed here: a plain block under a cloth
		K.part(V(f.w * 0.7, f.h, f.w * 0.7), cf * CF(0, f.h / 2, 0), P.paper, "Fabric", m)
	end
	return m
end

------------------------------------------------------------------ enemies
local function flat(body) -- only his shape: solid black with a pale edge, like the cast you don't have yet
	for _, p in body:GetDescendants() do if p:IsA("BasePart") then p.Color, p.Material = Color3.new(), Enum.Material.SmoothPlastic end end
	S.new("Highlight", { FillTransparency = 1, OutlineColor = P.paper, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = body })
end

-- Lil Cal does not stay on his plinth. He moves whenever nobody is looking, to somewhere he would like to be found.
local CAL = { { at = V(-47, 1.4, -86), yaw = math.pi }, { at = V(-3.6, 13, -46.2), yaw = math.pi }, { at = V(-36, 1.4, 68), yaw = 0 }, { at = V(56, 0.05, 41), yaw = -0.8 },
	{ at = V(37, 3.25, -74.6), yaw = math.pi }, { at = V(-122, 0.05, -33), yaw = math.pi * 1.3 }, { at = V(42, 6.5, -42), yaw = math.pi * 0.8 } }
local function unseen(pos)
	local cam = workspace.CurrentCamera
	local d = pos - cam.CFrame.Position
	return d.Magnitude > 25 and cam.CFrame.LookVector:Dot(d.Unit) < 0.2 or d.Magnitude > 120
end

local function base(f)
	local top = f.ball and 0.7 or f.id == "blackking" and 2.2 or 1.4
	return CFrame.lookAt(O + f.at + V(0, top, 0), O + f.at + V(0, top, 0) + f.look)
end
local function drop(e) if e.body then e.body:Destroy() e.body = nil end end

local function paint(e, p) -- writes the plate for what this save knows
	local f, def = e.f, Content.enemies[e.f.id]
	local state = X.foe(p, f.id)
	if state ~= e.state then
		drop(e)
		if e.sheet then e.sheet:Destroy() e.sheet = nil end
		if state == 0 then e.sheet = sheetOf(f, e.cf) e.sheet.Parent = hall.folder end
		e.state = state
	end
	local wins = X.wins(p, f.id)
	local number = f.ball and "No. " .. f.ball .. " · " or ""
	e.name.Text = state == 0 and number .. "?????" or number .. (def.title or def.name):upper()
	e.name.TextColor3 = state == 2 and P.gold or P.paper
	e.sub.Text = state == 0 and "NOT MET YET" or state == 1 and "MET, NOT BEATEN" or f.id == "snowman" and (p.Crew.outcome == "spared" and "SPARED" or "SHE YIELDED") or wins > 0 and "BEATEN " .. wins .. (wins == 1 and " TIME" or " TIMES") or "BEATEN"
	if FoeFiles.percent(p, f.id) >= 100 then e.sub.Text = FoeFiles.files[f.id].title end
	e.sub.TextColor3 = FoeFiles.percent(p, f.id) >= 100 and P.gold or P.paper
	e.prompt.Enabled, e.prompt.ObjectText = state > 0, (def.title or def.name):upper()
end

local function foe(f)
	local e = { f = f, cf = base(f), state = -1 }
	local r = f.d / 2 + 0.9
	local panel, part = sign(V(f.ball and 5 or 6, 2.1, 0.25), CFrame.lookAt(O + f.at + f.look * r + V(0, 1.7, 0), O + f.at + f.look * (r + 5) + V(0, 1.7, 0)) * A(0.5, 0, 0), 50)
	K.part(V(0.35, 1.2, 0.35), CF(O + f.at + f.look * (r - 0.25) + V(0, 0.6, 0)), P.void, nil, hall.folder)
	e.name, e.sub = line(panel, 0.08, 0.54, S.COMIC, P.paper), line(panel, 0.64, 0.26, S.BOLD, P.paper)
	e.prompt = prompt(part, "Read", "", 9, function()
		local def = Content.enemies[f.id]
		UI.lore((def.title or def.name), (def.sub and def.sub .. "\n\n" or "") .. (e.state == 2 and f.note or "Beat " .. (f.id == "condesce" and "her" or "them") .. " first, and the rest gets written down.")
			.. (FoeFiles.percent(UI.profile, f.id) >= 100 and "\n\n" .. FoeFiles.files[f.id].page or ""))
	end)
	return e
end

local function bodies() -- which of them are out: the nearest few, a body only once its meshes exist
	local eye = workspace.CurrentCamera.CFrame.Position
	if os.clock() > judged then
		judged = os.clock() + 1
		cap = math.clamp(cap + (beat > 1 / 32 and -2 or beat < 1 / 48 and 1 or 0), FEW, MANY)
	end
	local room = X.roomAt(eye - O)
	local list = {}
	for _, e in hall.foes do
		if e.state > 0 then
			if e.f.id == "lilcal" and (not e.spot or (os.clock() > e.moveT and unseen(e.cf.Position))) then
				local n = e.spot
				repeat n = math.random(#CAL) until n ~= e.spot
				if not e.spot then n = 1 end
				if unseen(O + CAL[n].at) or not e.spot then
					e.spot, e.moveT = n, os.clock() + 20
					e.cf = CF(O + CAL[n].at) * A(0, CAL[n].yaw, 0)
					if e.body then e.body:PivotTo(e.cf) end
				end
			end
			e.dist = (e.cf.Position - eye).Magnitude
			if e.dist < NEAR and (e.dist < 45 or X.roomAt(e.cf.Position - O) == room or room == "main" and e.dist < 75) then table.insert(list, e) else drop(e) end
		end
	end
	local lord = hall.lord -- only to somebody already in there with him
	local at = me.Character and me.Character.PrimaryPart
	local inside = room == "secret" or at ~= nil and X.roomAt(at.Position - O) == "secret"
	hall.dark = hall.dark or workspace:FindFirstChild("FireplaceDark", true)
	if hall.dark then hall.dark.LocalTransparencyModifier = inside and 1 or 0 end -- it would hang between you and your own camera
	if lord.state > 0 and inside then -- the camera comes in after you do
		lord.dist = 0
		table.insert(list, lord)
	else drop(lord) end
	table.sort(list, function(a, b) return a.dist - (a.body and 4 or 0) < b.dist - (b.body and 4 or 0) end) -- the one that is out stays out until another is clearly nearer
	for i, e in list do
		if i > cap then drop(e)
		elseif not e.body and Creatures.built(e.f.id, 1) then
			e.body = U.new(e.f.id, 1)
			if e.state == 1 then flat(e.body) end
			e.body:PivotTo(e.cf)
			e.body.Parent = hall.folder
			if e == lord then U.play(e.body, "roar") end
			return -- one a step
		end
	end
end

------------------------------------------------------------------ the cast
local function seat(a, step) -- puts the next member of the group on its plinth
	a.i = (a.i - 1 + (step or 0)) % #a.def.ids + 1
	a.turn += 1
	local mine, id, c = a.turn, a.def.ids[a.i], Characters.list[a.def.ids[a.i]]
	local p = UI.profile
	local own, gt = p.Owned[id .. "_O"] == true, p.Owned[id .. "_GT"] == true
	local color = S.onColor(c.color) == S.C.white and S.hex(c.color):Lerp(P.paper, 0.35) or S.hex(c.color)
	a.name.Text, a.name.TextColor3 = c.name:upper(), color
	local whole = Research.percent(p, id) >= 100
	a.sub.Text = whole and Research.files[id].title or own and (c.classpect .. (gt and " · GOD TIER" or "")):upper() or "NOT ALCHEMIZED YET"
	a.sub.TextColor3 = whole and P.gold or P.paper
	a.gold.Transparency = whole and 0 or 1 -- a finished file earns them a gold plinth
	for i, t in a.names do
		local have = p.Owned[a.def.ids[i] .. "_O"]
		t.Text = (i == a.i and "> " or "") .. Characters.list[a.def.ids[i]].name:upper()
		t.TextColor3 = i == a.i and P.green or Research.percent(p, a.def.ids[i]) >= 100 and P.gold or have and P.paper or S.C.dim
	end
	if a.doll then Dolls.remove(a.doll) a.doll = nil end
	task.spawn(function()
		local doll = Dolls.get(id, own and gt and "GT" or "O")
		if not doll or not hall or a.turn ~= mine then return end
		a.doll = doll
		Dolls.put(doll, a.cf, hall.folder)
		Dolls.silhouette(doll, not own, P.void, P.paper)
	end)
end
local function alcove(def)
	local a = { def = def, i = 1, turn = 0, names = {}, cf = CF(O + V(def.x, 1.2, 92)) }
	local wall = sign(V(18, 13, 0.3), CF(O + V(def.x, 10, 101.6)), 30)
	line(wall, 0.03, 0.14, S.COMIC, P.gold, def.title)
	local rows, cols = 6, #def.ids > 6 and 2 or 1
	for i = 1, #def.ids do
		a.names[i] = S.text({ Size = UDim2.new(1 / cols, -16, 0.1, 0), Position = UDim2.new(((i - 1) // rows) / cols, 8, 0.24 + ((i - 1) % rows) * 0.12, 0), FontFace = S.BOLD, TextScaled = true, Text = "",
			TextXAlignment = Enum.TextXAlignment.Center, Parent = wall })
	end
	local panel, part = sign(V(7, 2.2, 0.25), CF(O + V(def.x, 1.8, 86.4)) * A(0.5, 0, 0), 50)
	a.name, a.sub = line(panel, 0.08, 0.54, S.COMIC, P.paper), line(panel, 0.64, 0.26, S.BOLD, P.paper)
	a.gold = K.cyl(0.34, 9.6, CF(O + V(def.x, 1, 92)), P.gold, "Neon", hall.folder, { Transparency = 1 })
	prompt(part, "Next", def.title, 10, function() seat(a, 1) end)
	return a
end

------------------------------------------------------------------ the reading room
local function frame(cf, w, h) -- a picture frame round a sign
	K.part(V(w + 0.7, h + 0.7, 0.2), cf * CF(0, 0, 0.1), S.hex("6E6C78"), "Wood", hall.folder)
	return sign(V(w, h, 0.25), cf, 50)
end
local function document(d, cf)
	local panel, part = frame(cf, 4.6, 5)
	local r = { d = d, card = S.new("Frame", { Size = UDim2.new(0.6, 0, 0.44, 0), Position = UDim2.fromScale(0.2, 0.08), BorderSizePixel = 0, BackgroundColor3 = P.dusk, Parent = panel }, { S.border(P.paper, 3) }) }
	r.mark = line(r.card, 0.1, 0.8, S.COMIC, P.void, "")
	r.title = S.text({ Size = UDim2.new(1, -16, 0.36, 0), Position = UDim2.new(0, 8, 0.58, 0), FontFace = S.BOLD, TextSize = 20, TextWrapped = true, TextColor3 = P.paper, Text = "", TextXAlignment = Enum.TextXAlignment.Center, Parent = panel })
	r.prompt = prompt(part, "Read", d.title, 7, function() Net.Request:InvokeServer("document", d.set, d.id) end)
	return r
end
local MARK = { clubs = "♣", diamonds = "♦", hearts = "♥", spades = "♠" }
local function portrait(id, cf)
	local def, art = Companions.list[id], Sprites[id]
	local panel = frame(cf, 4.6, 5.6)
	local bg = S.new("Frame", { Size = UDim2.new(1, -16, 0.72, 0), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = S.hex("8FE0D4"), BorderSizePixel = 0, Parent = panel })
	return { id = id, def = def, bg = bg, art = S.new("ImageLabel", { Size = UDim2.new(1, -16, 1, -12), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, Image = art and art.idle or "", ScaleType = Enum.ScaleType.Fit, Parent = bg }),
		name = S.text({ Size = UDim2.new(1, -12, 0.24, -8), Position = UDim2.new(0, 6, 0.76, 0), FontFace = S.BOLD, TextSize = 17, TextWrapped = true, TextColor3 = P.paper, Text = "", TextXAlignment = Enum.TextXAlignment.Center, Parent = panel }) }
end

------------------------------------------------------------------ in and out
local function refresh()
	local p = UI.profile
	if not hall or not p then return end
	for _, e in hall.foes do paint(e, p) end
	local here = X.arrived(p)
	hall.lord.state, hall.lord.light.Enabled, hall.lord.prompt.ObjectText = here and 2 or 0, here, here and "LORD ENGLISH" or "AN EMPTY PLINTH"
	if here then Creatures.built("english", 1) end -- next in line, so he is ready before you find the way in
	for _, r in hall.docs do
		local got = X.doc(p, r.d)
		r.card.BackgroundColor3 = got and S.hex(r.d.color) or P.dusk
		r.mark.Text = got and (r.d.set == "Cards" and MARK[r.d.id] or r.d.set == "Lore" and "i" or "*") or "?"
		r.mark.TextColor3 = got and P.void or S.C.dim
		r.title.Text = got and r.d.title or X.hint[r.d.set]
		r.title.TextColor3 = got and P.paper or S.hex("9A94B4")
		r.prompt.Enabled = got
	end
	for _, c in hall.comps do
		local got = p.Comps[c.id] == true
		c.art.ImageColor3 = got and S.C.white or P.void
		c.name.Text = got and c.def.name:upper() or c.def.unlock.type == "secret" and "?????" or c.def.unlock.text:upper()
		c.name.TextColor3 = got and P.gold or S.hex("9A94B4")
	end
	for i, t in X.tally(p) do
		hall.counts[i].Text = string.format("%s %d/%d", t[1], t[2], t[3])
		hall.counts[i].TextColor3 = t[2] >= t[3] and P.green or P.paper
	end
end

local function open()
	local folder = Instance.new("Folder")
	folder.Name = "TrophyExhibits"
	hall = { folder = folder, foes = {}, docs = {}, comps = {}, cast = {}, counts = {} }
	local mine = hall
	folder.Parent = workspace
	local top = sign(V(15, 6.4, 0.3), CF(O + V(0, 18.6, -47.4)) * A(0, math.pi, 0), 40)
	line(top, 0.04, 0.4, S.COMIC, P.gold, "THE TROPHY HALL")
	for i = 1, 8 do
		hall.counts[i] = S.text({ Size = UDim2.new(0.5, -20, 0.115, 0), Position = UDim2.new((i - 1) % 2 * 0.5, 10, 0.46 + (i - 1) // 2 * 0.13, 0), FontFace = S.BOLD, TextScaled = true, TextColor3 = P.paper, Text = "",
			TextXAlignment = Enum.TextXAlignment.Center, Parent = top })
	end
	for _, f in X.foes do table.insert(hall.foes, foe(f)) end
	for i, d in X.docs do -- seven on the back wall, seven memories on the west one
		table.insert(hall.docs, document(d, i <= 7 and CF(O + V(37 + (4 - i) * -6.1, 7, -93.6)) * A(0, math.pi, 0) or CF(O + V(14.4, 7, -72 + (i - 11) * -5.9)) * A(0, -math.pi / 2, 0)))
	end
	for i, id in Companions.order do table.insert(hall.comps, portrait(id, CF(O + V(59.6, 7, -72 + (i - 4) * 5.9)) * A(0, math.pi / 2, 0))) end
	-- behind the fireplace
	local plate, part = sign(V(7, 2.2, 0.25), CF(O + V(0, 2.6, -64)) * A(0, math.pi, 0) * A(0.5, 0, 0), 50)
	line(plate, 0.08, 0.54, S.COMIC, S.hex("3FC45A"), "LORD ENGLISH")
	line(plate, 0.64, 0.26, S.BOLD, P.paper, "HE IS ALREADY HERE.")
	local at = CFrame.lookAt(O + X.english.at, O + X.english.at + X.english.look)
	local lamp = K.part(V(0.4, 0.4, 0.4), at * CF(0, 9, -9.5), P.void, nil, folder, { Transparency = 1, CastShadow = false })
	hall.lord = { f = { id = "english" }, cf = at, state = 0, light = S.new("PointLight", { Color = S.hex("FFF4E0"), Range = 24, Brightness = 0.25, Enabled = false, Parent = lamp }) }
	hall.lord.prompt = prompt(part, "Look", "AN EMPTY PLINTH", 9, function()
		if mine.lord.state > 0 then
			if mine.lord.body then U.play(mine.lord.body, "roar") end
			return UI.lore("LORD ENGLISH", "You opened the deepest session there is, and he is on his plinth. He didn't arrive. He has been here since before the hall was built, and it took you this long to be able to see it.\n\nThere is nothing you can do to him in this room. He knows that too.")
		end
		UI.lore("AN EMPTY PLINTH", "There is a name on it, and nobody on it. The dust on top has been stepped in, by something much too big for the door. The footprints lead away. There aren't any leading in.")
	end)
	refresh()
	task.spawn(function()
		while not UI.profile do task.wait(0.2) end
		if hall ~= mine then return end
		refresh()
		for _, def in X.cast do
			local a = alcove(def)
			table.insert(mine.cast, a)
			seat(a)
			if hall ~= mine then return end
		end
	end)
	task.spawn(function()
		while hall == mine do
			bodies()
			for _, a in hall.cast do -- the menu's Database borrows the same figures
				if a.doll and a.doll.model.Parent ~= folder and not Database.open then Dolls.put(a.doll, a.cf, folder) end
			end
			task.wait(0.12)
		end
	end)
end
local function close()
	local h = hall
	if not h then return end
	hall = nil
	for _, a in h.cast do if a.doll then Dolls.remove(a.doll) end end
	h.folder:Destroy()
end

local function sync() if me:GetAttribute("Gallery") then if not hall then open() end else close() end end
me:GetAttributeChangedSignal("Gallery"):Connect(sync)
Net.State.OnClientEvent:Connect(function(kind) if kind == "profile" and hall then task.defer(refresh) end end)
task.spawn(sync)

return Gallery
