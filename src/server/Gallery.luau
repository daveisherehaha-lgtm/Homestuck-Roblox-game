--[[ The Trophy Hall: Grandpa Harley's, as Jade walks through it (act 3, panels 00851-00854 and 00911-00917). Grey stone, black
arches with a colour behind each, striped pillars, shields and globes, the round pad in the middle, and the mantel that is half
Derse and half Prospit. The hall is grey on purpose: what stands in it is the only thing in full colour.
The server builds what everyone walks on. client/Gallery puts the exhibits out for each player from their own save
(shared/Exhibits says what stands where), so two people in the hall can each see their own collection.
Way in: the mantel by the lobby's east rail. Way out: the pad. There is one more room, and nobody is told about it. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Exhibits = require(Shared.Exhibits)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Dreams = require(script.Parent.Dreams)
local Story = require(script.Parent.Story)

local Gallery = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local O = Content.GALLERY
local SPAWN = O + V(0, 4, 5)
local DOOR = V(62.4, 0, 14) -- by the lobby's east rail
local UP = Vector3.yAxis
local WALL, STONE, DARK, LINE = hex("8F8D9B"), hex("75737F"), hex("4A4854"), K.INK
local PURPLE, GOLD = hex("8A1FB4"), hex("E8C81E")
local THICK = 2

local m = Instance.new("Model")
m.Name = "TrophyHall"
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local function light(p, color, range, bright) return K.light(p, color, range, bright * 0.3) end -- the lobby's night sky already lights everything a little
local function solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = hex(color), Material = mat or "SmoothPlastic", Parent = m }) end
local function deco(size, cf, color, mat, props) return K.part(size, cf, hex(color), mat, m, props) end

------------------------------------------------------------------ walls and arches
--[[ A wall from `from`, `len` studs along `dir`, with openings { at = middle, w, h, color, sign, side }. An arch's round top is made of
wedges, so its edge is a true curve, with the comic's black line round it and a strip of its own colour underfoot.
side: which way its sign faces (+1 or -1 along dir x up). ]]
local function wall(from, dir, len, height, gaps)
	local out = dir:Cross(UP)
	local function at(x, y) return CFrame.fromMatrix(from + dir * x + UP * y, dir, UP) end
	local function box(x0, x1, y0, y1) if x1 - x0 > 0.01 and y1 - y0 > 0.01 then solid(V(x1 - x0, y1 - y0, THICK), at((x0 + x1) / 2, (y0 + y1) / 2), WALL, "Concrete") end end
	local x = 0
	for _, g in gaps do
		local l, r, rad = g.at - g.w / 2, g.at + g.w / 2, g.w / 2
		box(x, l, 0, height)
		box(l, r, g.h, height)
		x = r
		if g.square then continue end
		local spring, n = g.h - rad, 7
		for i = 0, n - 1 do
			local a0, a1 = i / n * math.pi / 2, (i + 1) / n * math.pi / 2
			local dx, y0, y1 = rad * (math.cos(a0) - math.cos(a1)), spring + rad * math.sin(a0), spring + rad * math.sin(a1)
			for s = -1, 1, 2 do
				local mid = g.at + s * rad * (math.cos(a0) + math.cos(a1)) / 2
				box(mid - dx / 2, mid + dx / 2, y1, g.h)
				local w = Instance.new("WedgePart")
				w.Anchored, w.Color, w.Material, w.Size = true, WALL, Enum.Material.Concrete, V(THICK, y1 - y0, dx)
				w.CFrame = CFrame.fromMatrix(from + dir * mid + UP * (y0 + y1) / 2, (-UP):Cross(dir * s), -UP, dir * s)
				w.Parent = m
				local p0, p1 = V(s * rad * math.cos(a0), y0, 0), V(s * rad * math.cos(a1), y1, 0) -- the black line
				local c = at(g.at, 0) * CFrame.lookAt((p0 + p1) / 2, p1, V(0, 0, 1))
				deco(V(0.5, THICK + 0.6, (p1 - p0).Magnitude + 0.25), c, LINE)
			end
		end
		for s = -1, 1, 2 do deco(V(0.5, spring, THICK + 0.6), at(g.at + s * rad, spring / 2), LINE) end
		local strip = deco(V(g.w - 0.6, 0.12, 0.8), at(g.at, 0.06), g.color, "Neon", K.NEON)
		light(strip, hex(g.color), 22, 2.2)
		if g.sign then
			local board = deco(V(g.w + 2, 3, 0.4), at(g.at, g.h + 2.6) * CF(0, 0, g.side * (THICK / 2 + 0.3)), "090910")
			local sg = Instance.new("SurfaceGui")
			sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence = g.side > 0 and Enum.NormalId.Back or Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30, 0
			local t = Instance.new("TextLabel")
			t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, true, Enum.Font.Bangers, g.sign, hex(g.color)
			t.Parent, sg.Parent = sg, board
		end
	end
	box(x, len, 0, height)
	-- the skirting and the cornice are the comic's outlines
	local s0 = 0
	for _, g in gaps do
		if g.at - g.w / 2 > s0 then deco(V(g.at - g.w / 2 - s0, 0.5, THICK + 0.3), at((s0 + g.at - g.w / 2) / 2, 0.25), LINE) end
		s0 = g.at + g.w / 2
	end
	deco(V(len - s0, 0.5, THICK + 0.3), at((s0 + len) / 2, 0.25), LINE)
	deco(V(len, 0.5, THICK + 0.3), at(len / 2, height - 0.25), LINE)
	return out
end

local rng = Random.new(413)
local function paving(r, color) -- crazy paving: one slab, and the cracks drawn on it
	local c = O + r.at
	for _ = 1, math.floor(r.w * r.d / 90) do
		local p = c + V(rng:NextNumber(-0.47, 0.47) * r.w, 0.02, rng:NextNumber(-0.47, 0.47) * r.d)
		local a = rng:NextNumber(0, math.pi)
		for k = 0, 2 do -- three cracks meet at every corner
			local len = rng:NextNumber(3, 6.5)
			local cf = CF(p) * A(0, a + k * math.pi * 2 / 3 + rng:NextNumber(-0.35, 0.35), 0) * CF(0, 0, -len / 2)
			local far = cf * CF(0, 0, -len / 2)
			if math.abs(far.X - c.X) < r.w / 2 and math.abs(far.Z - c.Z) < r.d / 2 then deco(V(0.18, 0.06, len), cf, color) end
		end
	end
end
local function board(r, size, dark, y) -- a checkerboard laid on the floor
	local nx, nz = math.floor(r.w / size), math.floor(r.d / size)
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			if (i + j) % 2 == 0 then
				deco(V(size, 0.06, size), CF(O + r.at + V((i - (nx - 1) / 2) * size, y or 0.03, (j - (nz - 1) / 2) * size)), dark)
			end
		end
	end
end
local FLOOR = { derse = { "6A4A96", "Slate" }, felt = { "43A852", "Fabric" }, cast = { "A9B5B4", "SmoothPlastic" }, striders = { "8A7A74", "WoodPlanks" }, reading = { "5A4636", "WoodPlanks" }, secret = { "101014", "Slate" } }

------------------------------------------------------------------ furniture
local function pillar(p, h) -- wound with a stripe, as in the panels
	K.cyl(h, 3.4, CF(p + V(0, h / 2, 0)), STONE, "Concrete", m, { CanCollide = true })
	for y = 1.5, h - 1.5, 3 do
		for k = 0, 5 do
			local a = k / 6 * math.pi * 2
			deco(V(1.95, 0.9, 0.2), CF(p + V(0, y + k * 0.5 - 1.25, 0)) * A(0, a, 0) * CF(0, 0, -1.66) * A(0, 0, -0.26), DARK)
		end
	end
	for _, y in { 0.4, h - 0.4 } do K.cyl(0.8, 4.4, CF(p + V(0, y, 0)), LINE, "SmoothPlastic", m) end
end
local function globe(p, d)
	K.cyl(0.3, d * 0.8, CF(p + V(0, 0.15, 0)), DARK, "Wood", m)
	K.cyl(d * 0.7, 0.35, CF(p + V(0, d * 0.35, 0)), DARK, "Wood", m)
	local c = CF(p + V(0, d * 1.15, 0)) * A(0, p.X, 0.4)
	K.ball(d, c, hex("C9C7D2"), "SmoothPlastic", m, { CanCollide = true })
	K.cyl(0.35, d * 1.16, c * A(math.pi / 2, 0, 0), LINE, "SmoothPlastic", m)
	for i = 1, 5 do -- a few dark countries
		local a, b = i * 2.1 + p.Z, math.sin(i * 1.7) * 0.7
		deco(V(d * 0.34, d * 0.24, 0.12), c * A(b, a, 0) * CF(0, 0, -d * 0.485), DARK, nil, { Shape = Enum.PartType.Block })
	end
end
local function shield(cf, a, b) -- faces -Z: quartered, point down
	for i, q in { V(-0.75, 0.7, 0), V(0.75, 0.7, 0), V(-0.75, -0.8, 0), V(0.75, -0.8, 0) } do
		deco(V(1.5, 1.5, 0.35), cf * CF(q), (i == 1 or i == 4) and a or b, "Metal")
	end
	for s = -1, 1, 2 do
		local w = Instance.new("WedgePart")
		w.Anchored, w.CanCollide, w.CanQuery, w.CanTouch, w.Color, w.Material, w.Size = true, false, false, false, hex(s < 0 and b or a), Enum.Material.Metal, V(0.35, 1.5, 1.5)
		local x = cf.RightVector * -s
		w.CFrame = CFrame.fromMatrix((cf * CF(s * 0.75, -2.3, 0)).Position, (-cf.UpVector):Cross(x), -cf.UpVector, x)
		w.Parent = m
	end
	deco(V(0.18, 4.5, 0.42), cf * CF(0, -0.75, 0), LINE)
	deco(V(3.2, 0.18, 0.42), cf * CF(0, -0.05, 0), LINE)
	deco(V(3.3, 0.3, 0.42), cf * CF(0, 1.5, 0), LINE)
end

-- The mantel, half Derse and half Prospit, round a black opening. Faces -Z of cf; cf sits on the floor.
local function mantel(cf, w, h, parent)
	local function d(size, c, color, mat, props) return K.part(size, cf * c, color, mat, parent, props) end
	for s = -1, 1, 2 do
		local col = s > 0 and PURPLE or GOLD -- purple on the viewer's left
		local x = s * (w / 2 + 1.1)
		d(V(2.2, h, 2), CF(x, h / 2, 0), col, "SmoothPlastic", { CanCollide = true })
		d(V(2.9, 1.2, 2.6), CF(x, 0.6, 0), col:Lerp(LINE, 0.25))
		d(V(2.9, 1, 2.6), CF(x, h - 0.5, 0), col:Lerp(LINE, 0.25))
		for k = -1, 1 do d(V(0.22, h - 2.6, 0.2), CF(x + k * 0.6, h / 2, -1.04), col:Lerp(LINE, 0.45)) end -- fluting
		local half = w / 2 + 2.2
		d(V(half, 2, 2), CF(s * half / 2, h + 1, 0), col, "SmoothPlastic", { CanCollide = true })
		d(V(half + 0.7, 0.7, 3), CF(s * (half + 0.7) / 2, h + 2.35, -0.2), col:Lerp(K.PAPER, 0.25))
		d(V(half - 0.4, 0.25, 0.2), CF(s * half / 2, h + 1, -1.04), col:Lerp(LINE, 0.45))
	end
end
local function candle(p, i)
	K.cyl(0.9 + i % 3 * 0.35, 0.45, CF(p + V(0, 0.45 + i % 3 * 0.17, 0)), DARK, "SmoothPlastic", m)
	local f = K.part(V(0.22, 0.5, 0.22), CF(p + V(0, 1.3 + i % 3 * 0.35, 0)) * A(0, math.pi / 4, 0), hex("FF5A2A"), "Neon", m, K.NEON)
	if i % 3 == 0 then light(f, hex("FFB070"), 14, 1) end
end

------------------------------------------------------------------ build
local function plinth(f)
	local at, top = CF(O + f.at), 1.4
	if f.ball then -- a pool ball seen from above: solids to 8, stripes after
		local COLOR = { "E8C22A", "1F4FC4", "D8282F", "5A2A8A", "F0761E", "1E8A3E", "8A1F2A", "14141A" }
		local col = hex(COLOR[(f.ball - 1) % 8 + 1])
		top = 0.7
		K.cyl(0.7, f.d, at * CF(0, 0.35, 0), f.ball > 8 and K.PAPER or col, "SmoothPlastic", m, { CanCollide = true })
		if f.ball > 8 then deco(V(f.d * 0.52, 0.72, f.d * 0.84), at * CF(0, 0.36, 0), col) end
		K.cyl(0.3, f.d + 0.5, at * CF(0, 0.15, 0), LINE, "SmoothPlastic", m)
	else
		if f.id == "blackking" then
			K.cyl(0.9, f.d + 5, at * CF(0, 0.45, 0), DARK, "Slate", m, { CanCollide = true })
			top = 2.2
		end
		K.cyl(top, f.d, at * CF(0, top / 2, 0), STONE, "Concrete", m, { CanCollide = true })
		K.cyl(0.3, f.d + 0.5, at * CF(0, 0.15, 0), LINE, "SmoothPlastic", m)
		K.cyl(0.3, f.d + 0.3, at * CF(0, top - 0.2, 0), LINE, "SmoothPlastic", m)
	end
end
Gallery.PLINTH = { ball = 0.7, king = 2.2, plain = 1.4 } -- client/Gallery stands them on these

local function build()
	local R = Exhibits.rooms
	for id, r in R do
		local f = FLOOR[id]
		solid(V(r.w + 2, 2, r.d + 2), CF(O + r.at + V(0, id == "main" and -1 or -1.02, 0)), f and f[1] or STONE, f and f[2] or "Concrete")
		solid(V(r.w + 2, 2, r.d + 2), CF(O + r.at + V(0, r.h + 1, 0)), id == "secret" and "050506" or "4A4854", "Concrete")
	end
	paving(R.main, DARK)
	board(R.derse, 9.5, "3E2860")
	board(R.cast, 6.5, "8C9C9A")
	-- walls shared by two rooms are built once, at the taller one's height; no room's floor reaches under a neighbour's
	local X, Z = V(1, 0, 0), V(0, 0, 1)
	wall(O + V(-50, 0, -49), X, 100, 34, { { at = 16, w = 12, h = 14, color = "FF2E88", sign = "THE STRIDERS", side = 1 }, { at = 50, w = 9, h = 10, square = true },
		{ at = 84, w = 12, h = 14, color = "E7C94B", sign = "READING ROOM", side = 1 } })
	wall(O + V(-50, 0, 49), X, 100, 34, { { at = 50, w = 18, h = 18, color = "8FE0D4", sign = "THE CAST", side = -1 } })
	wall(O + V(-49, 0, -48), Z, 96, 34, { { at = 48, w = 18, h = 18, color = "FF6A1F", sign = "DERSE", side = -1 } })
	wall(O + V(49, 0, -48), Z, 96, 34, { { at = 48, w = 18, h = 18, color = "3FC45A", sign = "THE FELT", side = 1 } })
	wall(O + V(-126, 0, -39), X, 76, 30, {}) wall(O + V(-126, 0, 39), X, 76, 30, {}) wall(O + V(-127, 0, -40), Z, 80, 30, {})
	wall(O + V(50, 0, -47), X, 92, 28, {}) wall(O + V(50, 0, 47), X, 92, 28, {}) wall(O + V(143, 0, -48), Z, 96, 28, {})
	wall(O + V(-61, 0, 50), Z, 52, 24, {}) wall(O + V(61, 0, 50), Z, 52, 24, {}) wall(O + V(-62, 0, 103), X, 124, 24, {})
	wall(O + V(-62, 0, 49), X, 12, 24, {}) wall(O + V(50, 0, 49), X, 12, 24, {}) -- the cast hall is wider than the main one
	wall(O + V(-61, 0, -96), Z, 46, 24, {}) wall(O + V(-13, 0, -96), Z, 46, 24, {}) wall(O + V(-62, 0, -95), X, 50, 24, {}) wall(O + V(-62, 0, -49), X, 12, 24, {})
	wall(O + V(13, 0, -96), Z, 46, 24, {}) wall(O + V(61, 0, -96), Z, 46, 24, {}) wall(O + V(12, 0, -95), X, 50, 24, {}) wall(O + V(50, 0, -49), X, 12, 24, {})
	wall(O + V(-13, 0, -83), X, 26, 24, {})

	-- the main hall: the pad, the pillars, the mantel, shields and globes, light from nowhere in particular
	K.cyl(0.9, 17, CF(O + V(0, 0.45, 0)), DARK, "Concrete", m, { CanCollide = true })
	K.cyl(0.9, 15, CF(O + V(0, 0.75, 0)), STONE, "Concrete", m, { CanCollide = true })
	for t = 0, 1 do -- the sign on it: two triangles of line, as on the panel's pad
		for k = 0, 2 do
			local a1, a2 = math.rad(90 + t * 180 + k * 120), math.rad(90 + t * 180 + (k + 1) * 120)
			local p1, p2 = O + V(math.cos(a1) * 6, 1.22, math.sin(a1) * 6), O + V(math.cos(a2) * 6, 1.22, math.sin(a2) * 6)
			deco(V(0.22, 0.05, (p2 - p1).Magnitude), CFrame.lookAt((p1 + p2) / 2, p2), LINE)
		end
	end
	local pad = K.cyl(0.08, 3, CF(O + V(0, 1.24, 0)), hex("A6FF45"), "Neon", m, { CanQuery = true, CastShadow = false })
	light(pad, hex("A6FF45"), 14, 1)
	World.prompt(pad, "Leave", "THE LOBBY", 7).Triggered:Connect(function(pl) Gallery.leave(pl) end)
	for _, p in { V(-44, 0, -14), V(-44, 0, 14), V(44, 0, -14), V(44, 0, 14), V(-14, 0, 44), V(14, 0, 44), V(-22, 0, -44), V(22, 0, -44) } do pillar(O + p, 34) end
	mantel(CF(O + V(0, 0, -47.4)) * A(0, math.pi, 0), 9, 10, m)
	for i = 1, 9 do candle(O + V(-6.5 + i * 1.3, 12.7, -46.4), i) end
	-- the dark in the fireplace is only dark
	deco(V(9, 10, 0.4), CF(O + V(0, 5, -49)), "000000", "Neon", { CastShadow = false, Name = "FireplaceDark" }) -- client/Gallery takes it away while you are behind it
	for i, x in { -40, 40 } do
		shield(CF(O + V(x, 23, -47.8)) * A(0, math.pi, 0), "8C8A96", "5E5C68")
		shield(CF(O + V(x * 0.75, 25, 47.8)), i == 1 and "5E5C68" or "8C8A96", "A8A6B2")
		for _, z in { -30, 30 } do shield(CF(O + V(math.sign(x) * 47.8, 24, z)) * A(0, math.sign(x) * -math.pi / 2, 0), "8C8A96", "5E5C68") end
	end
	for _, g in { { V(-42, 0, -42), 5 }, { V(42, 0, -42), 4 }, { V(-41, 0, 41), 4 }, { V(41, 0, 41), 5.4 }, { V(-36, 0, 43), 3 }, { V(13, 0, -43), 3.4 } } do globe(O + g[1], g[2]) end
	local function lamp(p, color, range, bright) -- a pool of light with nothing to see it come from
		light(deco(V(0.4, 0.4, 0.4), CF(O + p), color, nil, { Transparency = 1, CastShadow = false }), hex(color), range, bright)
	end
	for _, p in { V(-25, 20, 25), V(25, 20, 25), V(-25, 20, -25), V(25, 20, -25), V(0, 24, 0) } do lamp(p, "F4F0FF", 46, 1.2) end

	-- Derse: purple towers against the back wall, and a carpet up to the King
	deco(V(44, 0.08, 7), CF(O + V(-78, 0.08, 0)), "5A2E8E", "Fabric")
	for _, s in { -1, 1 } do
		deco(V(44, 0.1, 0.4), CF(O + V(-78, 0.09, s * 3.6)), "C9A6FF", "Neon", K.NEON)
		for i, x in { -121, -117 } do K.moon("derse", "spire", CF(O + V(x, 0, s * (20 + i * 7))), 4.4, 26 - i * 6, 4.4, m, true) end
	end
	for _, p in { V(-112, 22, 8), V(-86, 20, -18), V(-98, 19, 20), V(-74, 19, 20), V(-64, 20, 0) } do lamp(p, "E8DCFF", 40, 1.3) end
	lamp(V(-100, 13, -13), "FFE8F4", 26, 2.4) -- on the Condesce, who is black on black in that corner

	-- the Felt: the whole room is the table
	for _, r in { { V(88, 1.6, 2), V(96, 0.8, -45) }, { V(88, 1.6, 2), V(96, 0.8, 45) }, { V(2, 1.6, 88), V(141, 0.8, 0) }, { V(2, 1.6, 34), V(51, 0.8, -28) }, { V(2, 1.6, 34), V(51, 0.8, 28) } } do
		solid(r[1], CF(O + r[2]), "4A2A1A", "Wood")
	end
	for _, q in { V(54, 0, -42), V(96, 0, -43), V(138, 0, -42), V(54, 0, 42), V(96, 0, 43), V(138, 0, 42) } do K.cyl(0.08, 6, CF(O + q + V(0, 0.04, 0)), hex("050505"), "SmoothPlastic", m) end
	K.ball(2.6, CF(O + V(55, 1.3, 12)), K.PAPER, "SmoothPlastic", m, { CanCollide = true }) -- the cue ball, out of the way
	for _, x in { 68, 95, 122 } do
		for _, z in { -17, 17 } do
			local l = K.cyl(1.2, 9, CF(O + V(x, 23, z)), hex("1E3A22"), "Metal", m)
			K.cyl(0.1, 7.6, CF(O + V(x, 22.36, z)), hex("FFF2D0"), "Neon", m, K.NEON)
			light(l, hex("FFE8B0"), 40, 1.5)
			deco(V(0.15, 4.6, 0.15), CF(O + V(x, 25.8, z)), "111111")
		end
	end

	-- the cast: a plinth each for the groups, and benches to look at them from
	for _, a in Exhibits.cast do
		local c = CF(O + V(a.x, 0, 92))
		K.cyl(1.2, 9, c * CF(0, 0.6, 0), STONE, "Concrete", m, { CanCollide = true })
		K.cyl(0.3, 9.5, c * CF(0, 0.15, 0), LINE, "SmoothPlastic", m)
		K.cyl(0.3, 9.3, c * CF(0, 1, 0), LINE, "SmoothPlastic", m)
		lamp(V(a.x, 16, 84), "F0FFFC", 26, 1.4)
	end
	for _, x in { -36, 36 } do
		local seat = solid(V(12, 1.4, 3.4), CF(O + V(x, 0.7, 68)), "3A3846", "Fabric")
		seat.Name = "Bench"
	end
	-- the Striders: a wall in their colours, and bare boards
	for i = 0, 5 do deco(V(6.4, 23, 0.2), CF(O + V(-53 + i * 6.4, 11.5, -93.8)), i % 2 == 0 and "D8485A" or "C23A4C") end
	for _, p in { V(-31, 17, -80), V(-50, 17, -66), V(-24, 17, -66) } do lamp(p, "FFE4DC", 32, 1.3) end
	-- the reading room
	deco(V(30, 0.08, 26), CF(O + V(37, 0.06, -72)), "7A2A3A", "Fabric")
	solid(V(9, 0.5, 4), CF(O + V(37, 3, -72)), "4A3226", "Wood")
	for _, s in { V(-4, 0, -1.6), V(4, 0, -1.6), V(-4, 0, 1.6), V(4, 0, 1.6) } do solid(V(0.5, 3, 0.5), CF(O + V(37, 1.5, -72) + s), "3A2620", "Wood") end
	globe(O + V(37, 3.2, -72), 1.5)
	-- Doc Scratch's things (03761, 03812_1): a typewriter with a page in it, his scrapbook, a bowl of sweets for visitors
	local t = CF(O + V(33.9, 3.25, -72)) * A(0, 0.35, 0)
	deco(V(1.7, 0.35, 1.5), t * CF(0, 0.18, 0.15), "C9CCD2", "Metal")
	deco(V(1.6, 0.5, 0.7), t * CF(0, 0.55, -0.3), "AEB2BA", "Metal")
	K.cyl(1.9, 0.34, t * CF(0, 0.92, -0.4) * A(0, 0, math.pi / 2), LINE, "SmoothPlastic", m)
	deco(V(1.1, 0.9, 0.03), t * CF(0, 1.3, -0.5) * A(-0.15, 0, 0), "F4F4F0")
	for row = 0, 2 do for i = 0, 6 do K.cyl(0.08, 0.15, t * CF((i - 3) * 0.2, 0.42 - row * 0.03, 0.32 + row * 0.2), LINE, "SmoothPlastic", m) end end
	local b = CF(O + V(40.1, 3.25, -71.7)) * A(0, -0.3, 0)
	deco(V(1.9, 0.5, 2.3), b * CF(0, 0.3, 0), "F4F4F0")
	for _, y in { 0.04, 0.58 } do deco(V(2.1, 0.09, 2.5), b * CF(0, y, 0), "0C0C10") end
	deco(V(0.12, 0.62, 2.5), b * CF(-1.05, 0.31, 0), "0C0C10")
	for i, c in { "E00707", "008282", "A10AE0", "4A7A00", "E07A00", "0021CB", "B52A8A", "008141" } do -- the colours on its cover
		K.cyl(0.03, 0.22 + i % 3 * 0.14, b * CF(math.sin(i * 2.4) * 0.72, 0.64, math.cos(i * 1.7) * 0.9), hex(c), "SmoothPlastic", m)
	end
	K.cyl(0.4, 1.1, CF(O + V(38.4, 3.45, -73.2)), hex("2E9A4A"), "Glass", m)
	for i = 0, 6 do K.ball(0.3, CF(O + V(38.4 + math.cos(i * 0.9) * (i == 0 and 0 or 0.3), 3.68, -73.2 + math.sin(i * 0.9) * 0.3)), hex(i % 2 == 0 and "E03A3A" or "F4F4F0"), "SmoothPlastic", m) end
	for _, p in { V(27, 15, -72), V(47, 15, -72), V(37, 15, -86) } do lamp(p, "FFF0D8", 30, 1.3) end
	-- behind the fireplace: a plinth with a name on it, and nobody on the plinth
	K.cyl(1.6, 14, CF(O + V(0, 0.8, -72)), hex("0C0C10"), "Slate", m, { CanCollide = true })
	K.cyl(0.2, 14.4, CF(O + V(0, 1.5, -72)), hex("2E9A4A"), "Neon", m, K.NEON)
	lamp(V(0, 12, -72), "3FC45A", 22, 1)
	for _, f in Exhibits.foes do plinth(f) end
end

------------------------------------------------------------------ in and out
function Gallery.enter(pl)
	if pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe") or not pl.Character then return end
	pl:SetAttribute("Safe", SPAWN) -- where falling or respawning puts you (Main, client/Main)
	pl:SetAttribute("Gallery", true) -- client/Gallery puts the exhibits out while this is set
	Place(pl.Character, CFrame.lookAt(SPAWN, SPAWN - V(0, 0, 10)))
	Data.push(pl)
	Data.toast(pl, "THE TROPHY HALL", "EDEBF0")
end
function Gallery.leave(pl, stay) -- stay: something else is about to move them (the gate button)
	if not pl:GetAttribute("Gallery") then return end
	pl:SetAttribute("Gallery", nil)
	pl:SetAttribute("Safe", nil)
	if not stay and pl.Character then Place(pl.Character, CFrame.lookAt(DOOR + V(-9, 4, 0), DOOR + V(-20, 4, 0))) end
end

function Gallery.read(pl, set, id) -- a document they have already found, to read again
	local p = Data.get(pl)
	local doc
	for _, d in Exhibits.docs do if d.set == set and d.id == id then doc = d end end
	if not p or not doc or not Exhibits.doc(p, doc) then return false, "Not found yet." end
	local from = set == "Lore" and Content.lore or set == "Cards" and Story.CARDS or Dreams.MEMORIES
	for _, e in from do if e.id == id then Net.FX:FireClient(pl, "lore", { title = e.title, text = e.text }) return true end end
	if Dreams.HIDDEN.id == id then Net.FX:FireClient(pl, "lore", { title = Dreams.HIDDEN.title, text = Dreams.HIDDEN.text }) return true end
	return false, "Not found yet."
end

function Gallery.build()
	assert(#Exhibits.docs == #Content.lore + #Story.CARDS + #Dreams.MEMORIES + 1, "a document has no place in the Trophy Hall")
	build()
	m.Parent = workspace:WaitForChild("World")
	-- the way in: the same mantel, by the lobby's east rail, with the dark behind it
	local cf = CF(DOOR) * A(0, math.pi / 2, 0)
	mantel(cf, 7, 9, m)
	local dark = K.part(V(7, 9, 0.3), cf * CF(0, 4.5, 0.3), Color3.new(), "Neon", m, { CanCollide = true, CanQuery = true, CastShadow = false })
	World.label(dark, "TROPHY HALL", "E7C94B", V(0, 9, 0))
	World.prompt(dark, "Step in", "TROPHY HALL", 10).Triggered:Connect(Gallery.enter)
end

return Gallery
