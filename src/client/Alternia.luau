--[[ Alternia, the trolls' planet, painted from the comic. Client only, nothing here collides.

What the panels show (page numbers are the comic's own):
- It is always night, and no two hives share a sky. The moons are thin crescents, a big green one and a small pink one (3904).
- A hive is a pile of charcoal blocks, some with round tops, each with a lit round window of twelve panes (3903, 3904).
- Karkat: purple sky in flat bands, dark red curling cloud, red sails on poles, green lawnrings, neighbours (3903, 3904).
- Gamzee: magenta cloud, black streaks, brown dunes and a blue sea; a yellow umbrella on the roof and a slide (3919).
- Tavros: swirling grey cloud on blue, an olive clifftop over the sea, a blue windmill (4016).
- Sollux: stars, and hexagonal green hivestems with hives stuck all over their sides; a torii on the roof (4043, 4050).
- Nepeta: the walls of her cave, dark red, with her wall comics (4055, 4056).
- Vriska and Equius: black castles on ochre pillars either side of a canyon, orange-red sky, curls of teal (4105-4109, 4133).
- Aradia: stars over dark green hills, thin spires far off, a tiered hive with ochre awnings and a windmill, dug pits (4139).
- Kanaya: a pale hive in a green oasis she planted herself, in a desert, in daylight (4223, 4229). Its outside is never drawn.
- Feferi: under the sea: blue bands, dark ridges, a black castle on a spiral mound, mauve coral (4336).
- Eridan: black cloud, magenta lightning, a broken teal ship on a sand island with black rocks (4337).
- Terezi: a hive in a giant blue tree, pink and violet leaves (6661-6663).

Everything is a piece of client/Moons' kit (built once, cloned after, dressed over the server's stones when they carry the
tag), under the realm "alternia": sky_<troll>, land_<troll>, hive_<troll>, and the scenery that goes between them. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Moons = require(script.Parent.Moons)

local Alternia = {}
local V, CF, A, hex, TAU = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2
local sin, cos, rad, abs, max, min = math.sin, math.cos, math.rad, math.abs, math.max, math.min
local Kit, MAKE = Moons.Kit, {}

Moons.TONE.alternia = { front = hex("29292B"), side = hex("39393C"), rim = hex("434347"), top = hex("353538"), dark = hex("1C1C1E") }

------------------------------------------------------------------ the sky: flat shapes painted on the inside of a ball
-- A place in the sky is { heading, height } in degrees: heading 0 is straight ahead of the landing, right is positive.
local R = 1000
local function dir(h, e, r)
	h, e = rad(h), rad(e)
	return V(sin(h) * cos(e), sin(e), -cos(h) * cos(e)) * r
end
function Kit:patch(r, col, ...) -- r: smaller is nearer, so it is painted on top
	local pts, mid = {}, Vector3.zero
	for i, q in { ... } do pts[i] = dir(q[1], q[2], r) mid += pts[i] end
	self:face(mid / #pts * 1.1, col, table.unpack(pts))
end
function Kit:grade(bands, amp, seed, from) -- the sky itself: { top edge, colour } from the horizon up, every edge a wave
	local function edge(i, h)
		if i == 0 then return from or -15 end
		if i == #bands then return 90 end
		h = rad(h)
		return bands[i][1] + amp * (sin(3 * h + i * 2.1 + seed) + 0.5 * sin(7 * h - i * 1.3 + seed))
	end
	for h = 0, 355, 5 do
		for i, b in bands do
			local a0, a1, b0, b1 = edge(i - 1, h), edge(i, h), edge(i - 1, h + 5), edge(i, h + 5)
			local n = math.ceil(((i == #bands and 90 or b[1]) - (i == 1 and (from or -15) or bands[i - 1][1]) + 2 * amp) / 7) -- the same all the way round, or the seams show
			for j = 0, n - 1 do
				local s, t = j / n, (j + 1) / n
				self:patch(R, hex(b[2]), { h, a0 + (a1 - a0) * s }, { h + 5, b0 + (b1 - b0) * s }, { h + 5, b0 + (b1 - b0) * t }, { h, a0 + (a1 - a0) * t })
			end
		end
	end
end
function Kit:stroke(r, h, e, pts, col) -- a brush line through { x, y, width } in degrees from { h, e }
	local c = cos(rad(e))
	local L, Q = {}, {}
	for i, p in pts do
		local a, b = pts[max(i - 1, 1)], pts[min(i + 1, #pts)]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local m = max(math.sqrt(dx * dx + dy * dy), 1e-4)
		local nx, ny = -dy / m * p[3] / 2, dx / m * p[3] / 2
		L[i], Q[i] = { h + (p[1] + nx) / c, e + p[2] + ny }, { h + (p[1] - nx) / c, e + p[2] - ny }
	end
	for i = 1, #pts - 1 do self:patch(r, hex(col), L[i], L[i + 1], Q[i + 1], Q[i]) end
end
function Kit:band(r, h, e, len, w, col, seed) -- a long flat streak, pointed at both ends
	local pts, n = {}, math.ceil(len / 4)
	for i = 0, n do
		local t = i / n
		pts[i + 1] = { (t - 0.5) * len, sin(t * 5 + seed) * w * 0.7 + sin(t * 13 + seed * 2) * w * 0.15, w * sin(t * math.pi) ^ 0.6 * (0.85 + 0.25 * sin(t * 17 + seed)) + 0.02 }
	end
	self:stroke(r, h, e, pts, col)
end
function Kit:bands(rng, r, n, e0, e1, cols, w)
	for i = 1, n do self:band(r - i * 0.6, i * 137.5 % 360, e0 + (e1 - e0) * ((i * 0.7549) % 1), rng:NextNumber(50, 120), rng:NextNumber(0.5, 1) * w, cols[i % #cols + 1], i * 1.9) end
end
function Kit:curl(r, h, e, s, col, side) -- a wisp of cloud that ends in a curl (3904, 4109)
	local pts = {}
	for i = 0, 9 do pts[i + 1] = { side * (i - 10) * 1.1, sin(i * 1.3) * 0.35 + (i % 3 == 0 and 0.15 or 0), 0.12 + 0.95 * sin(i / 9 * 2.2) } end
	for i = 0, 15 do
		local a, d = -math.pi / 2 + i * 0.6, 1.75 - i * 0.095
		pts[11 + i] = { side * cos(a) * d, 1.75 + sin(a) * d, 0.8 - i * 0.043 }
	end
	for _, p in pts do p[1] *= s p[2] *= s p[3] *= s end
	self:stroke(r, h, e, pts, col)
end
function Kit:puff(r, h, e, s, col, rng) -- a heaped cloud with a flat foot
	local c = cos(rad(e))
	for i = -3, 3 do
		local d = (i == 0 and 1.7 or rng:NextNumber(0.55, 1.35) * (1 - abs(i) * 0.14)) * s
		local x, pts = i * 1.05 * s, {}
		for j = 0, 9 do
			local a = j / 9 * math.pi
			pts[j + 1] = { h + (x + cos(a) * d) / c, e + sin(a) * d * (1.25 - abs(i) * 0.12) }
		end
		self:patch(r, hex(col), table.unpack(pts))
	end
	self:stroke(r - 0.5, h, e, { { -6.5 * s, 0.05, 0.02 }, { -3 * s, 0, 0.5 * s }, { 3 * s, 0, 0.5 * s }, { 8 * s, 0.3 * s, 0.02 } }, col)
end
function Kit:crescent(r, h, e, size, turn, col)
	local pts = {}
	for i = 0, 28 do
		local a = rad(22 + i / 28 * 316)
		local w = size * 0.42 * sin(a / 2) ^ 2 + 0.03
		pts[i + 1] = { cos(a + turn) * (size - w / 2), sin(a + turn) * (size - w / 2), w }
	end
	self:stroke(r, h, e, pts, col)
end
function Kit:moons(green, pink) -- the green moon, and the pink one with its speck
	self:crescent(955, green[1], green[2], green[3], -0.15, "33CC00")
	self:crescent(955, pink[1], pink[2], pink[3], 0.5, "FF00E0")
	self:crescent(955, pink[1] - pink[3] * 1.6, pink[2] - pink[3] * 0.8, 0.28, 0, "FF00E0")
end
function Kit:stars(rng, n, e0, e1, col)
	for i = 1, n do
		local h, e, s = rng:NextNumber(0, 360), e0 + (e1 - e0) * rng:NextNumber() ^ 1.3, rng:NextNumber(0.08, 0.26)
		local w = s / cos(rad(e))
		self:patch(992, hex(col), { h - w, e - s }, { h + w, e - s }, { h + w, e + s }, { h - w, e + s })
	end
end
function Kit:falling(h, e, len) -- a meteor coming down
	self:stroke(940, h, e, { { -len * 0.35, len, 0.05 }, { -len * 0.12, len * 0.35, 0.45 }, { 0, 0, 0.8 } }, "F03C10")
	self:stroke(938, h, e, { { -len * 0.1, len * 0.28, 0.05 }, { 0, 0, 0.6 }, { 0.12, -0.3, 0.1 } }, "FFD23C")
end
function Kit:ridge(r, e, amp, col, seed, shape) -- land far off, against the sky
	for j = 0, 119 do
		local function top(h)
			local a = rad(h)
			local y = sin(2 * a + seed) + 0.6 * sin(5 * a + seed * 2.3) + 0.3 * sin(11 * a + seed)
			if shape == "blocks" then y = math.noise(math.floor(h / 6) * 3.7, seed) * 5 end
			return e + amp * y
		end
		local h = j * 3
		local a, b = top(h), top(shape == "blocks" and h or h + 3)
		self:patch(r, hex(col), { h, -15 }, { h + 3, -15 }, { h + 3, b }, { h, a })
	end
end

------------------------------------------------------------------ the land: from the edge of the fight out to the sky
--[[ Every colour in this file is the panel's own. The game's light and film grade don't show a colour as it is written (darks sink,
neon burns), so each is mixed to come out right: { shows as, written as }, read off paint chips in Studio under Arena's look for the hives. ]]
local GLOWING = { { 0, 0 }, { 4, 28 }, { 16, 48 }, { 41, 64 }, { 84, 80 }, { 134, 96 }, { 181, 112 }, { 215, 128 }, { 252, 160 }, { 255, 175 } }
local LIT = { { 0, 0 }, { 5, 16 }, { 11, 32 }, { 21, 48 }, { 36, 64 }, { 51, 80 }, { 68, 96 }, { 86, 112 }, { 104, 128 }, { 142, 160 }, { 175, 192 }, { 191, 224 }, { 207, 255 }, { 255, 255 } }
local function mixed(c, chart)
	local function one(x)
		x *= 255
		for i = 2, #chart do
			local a, b = chart[i - 1], chart[i]
			if x <= b[1] then return (a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1])) / 255 end
		end
		return 1
	end
	return Color3.new(one(c.R), one(c.G), one(c.B))
end
function Alternia.lit(c) return mixed(c, LIT) end
function Alternia.glowing(c) return mixed(c, GLOWING) end
local function noise(x, z, s, seed) return math.noise(x * s, z * s, seed or 0) * 2 end
local function rise(a, b, x) local t = math.clamp((x - a) / (b - a), 0, 1) return t * t * (3 - 2 * t) end
function Kit:land(height, colour, reach) -- height(x, z, d) and colour(x, z, y, d); shared corners, so slopes are lit smoothly
	local s, N, rows = self.s, 96, {}
	for i, f in { 1, 1.08, 1.2, 1.36, 1.55, 1.8, 2.1, 2.5, 3, 3.6, 4.4, 5.4, 6.7, 8.2 } do
		rows[i] = {}
		for j = 0, N - 1 do
			local a = j / N * TAU
			local c, z = cos(a), sin(a)
			local sq = 115 / max(abs(c), abs(z))
			local r = i == 1 and sq or min(sq + (115 * f - sq) * min(1, (f - 1) * 1.4 + 0.1), reach or 950)
			if r < sq then r = sq * (1 + i * 0.004) end
			local x, w = c * r, z * r
			local y = i == 1 and -0.1 or height(x, w, r)
			table.insert(s.P, V(x, y, w))
			table.insert(s.core, V(x, y - 400, w))
			rows[i][j] = #s.P
		end
	end
	for i = 1, #rows - 1 do
		for j = 0, N - 1 do
			local k = (j + 1) % N
			local m = (s.P[rows[i][j]] + s.P[rows[i + 1][k]]) / 2
			local c = colour(m.X, m.Z, m.Y, math.sqrt(m.X * m.X + m.Z * m.Z))
			table.insert(s.T, { rows[i][j], rows[i][k], rows[i + 1][j], c = c })
			table.insert(s.T, { rows[i][k], rows[i + 1][k], rows[i + 1][j], c = c })
		end
	end
end
function Kit:mark(x, z, r0, r1, col, y, wob) -- a ring (or, with r0 = 0, a patch) of colour lying on the floor
	local function at(a, r) r *= 1 + (wob or 0) * (sin(a * 3 + x) + 0.6 * sin(a * 5 + z)) return V(x + cos(a) * r, y or 0.08, z + sin(a) * r) end
	local n = 40
	for i = 0, n - 1 do
		local a, b = i / n * TAU, (i + 1) / n * TAU
		local m = at((a + b) / 2, (r0 + r1) / 2) - V(0, 40, 0)
		if r0 == 0 then self:face(m, hex(col), at(a, r1), at(b, r1), V(x, y or 0.08, z)) else self:face(m, hex(col), at(a, r0), at(a, r1), at(b, r1), at(b, r0)) end
	end
end

------------------------------------------------------------------ hives. x runs to the right as you look at the front, y up, z back
function Kit:prism(cf, pts, d, col, side, back) -- a flat outline pushed back d; back shrinks the far face
	local x, y = 0, 0
	for _, p in pts do x += p[1] / #pts y += p[2] / #pts end
	local core, f, b = cf * V(-x, y, d / 2), {}, {}
	for i, p in pts do f[i], b[i] = cf * V(-p[1], p[2], 0), cf * V(-(x + (p[1] - x) * (back or 1)), p[2], d) end
	self:face(core, col, table.unpack(f))
	self:face(core, side, table.unpack(b))
	for i = 1, #pts do local n = i % #pts + 1 self:face(core, side, f[i], f[n], b[n], b[i]) end
end
local function outline(w, h, o)
	local x, t, s = w / 2, (o.t or 1), o.lean or 0
	if not o.arch then return { { -x, 0 }, { x, 0 }, { x * t + s, h }, { -x * t + s, h } } end
	local up, pts = min(x, h * 0.55), { { -x, 0 }, { x, 0 } }
	for i = 0, 10 do local a = i / 10 * math.pi table.insert(pts, { cos(a) * x * t + s, h - up + sin(a) * up }) end
	return pts
end
-- One block: front face at z, standing at (x, y). o: arch, t (how wide its top is), lean, turn, plain. Returns its front.
function Kit:blk(x, y, z, w, h, d, o)
	o = o or {}
	local c = self.c
	local f = CF(-x, y, z) * A(0, o.turn or 0, 0)
	local pts = outline(w, h, o)
	self:prism(f, pts, d, o.col or c.rim, o.side or c.side)
	if not o.plain then -- the face, darker inside its lit edge
		local cx, cy, inner = (o.lean or 0) / 2, h / 2, {}
		for i, p in pts do inner[i] = f * V(-(cx + (p[1] - cx) * (1 - 1.1 / w * 2)), cy + (p[2] - cy) * (1 - 1.1 / h * 2), -0.1) end
		self:face(f * V(0, cy, 5), o.face or c.front, table.unpack(inner))
	end
	return f
end
function Kit:win(f, x, y, s, col) -- twelve lit panes
	self:glow(function()
		for i = 0, 3 do for j = 0, 3 do
			if (i == 0 or i == 3) and (j == 0 or j == 3) then continue end
			local a, b, q = (i - 1.5) * s * 0.27, (j - 1.5) * s * 0.27, s * 0.112
			self:face(f * V(-x, y, 5), hex(col), f * V(-x + a - q, y + b - q, -0.25), f * V(-x + a + q, y + b - q, -0.25), f * V(-x + a + q, y + b + q, -0.25), f * V(-x + a - q, y + b + q, -0.25))
		end end
	end)
end
function Kit:sail(col, ...) -- cloth pulled tight between its corners { x, y, z }: the edges bow in
	local P, mid = {}, Vector3.zero
	for i, p in { ... } do P[i] = V(-p[1], p[2], p[3]) mid += P[i] end
	mid /= #P
	for i, p in P do
		local q = P[i % #P + 1]
		local m = ((p + q) / 2):Lerp(mid, 0.3)
		local n = (q - p):Cross(mid - p).Unit
		for s = -1, 1, 2 do self:face(mid + n * s, hex(col), p, m, mid) self:face(mid + n * s, hex(col), m, q, mid) end
	end
end
function Kit:pole(x, y0, y1, z, w, col, lean) self:box(CF(-x, y0, z) * A(0, 0, lean or 0), w, y1 - y0, w, hex(col)) end
function Kit:mill(blades, r, w, col, hooked) -- its hub at the origin, facing -Z
	for i = 1, blades do
		local q = A(0, 0, i / blades * TAU)
		local pts = hooked and { { 0, 0 }, { w * 0.5, r * 0.35 }, { w * 0.7, r * 0.7 }, { w * 1.5, r }, { -w * 0.1, r * 0.95 }, { -w * 0.5, r * 0.65 }, { -w * 0.3, r * 0.3 } }
			or { { -0.3, 0 }, { 0.3, 0 }, { w / 2, r }, { -w / 2, r } }
		self:prism(q, pts, 0.8, hex(col), hex(col))
	end
	self:box(CF(0, -1, 0.4), 2, 2, 1.6, self.c.rim)
end

function MAKE.hive_karkat(k)
	local w = "FF6A12"
	k:blk(-18, 0, -9, 20, 12, 20, { t = 0.94 })
	local f = k:blk(-18, 0, -9.2, 20, 12, 1, { t = 0.94 })
	k:win(f, -4, 5, 3.4, w) k:win(f, 4, 4.6, 3.4, w)
	f = k:blk(7, 0, -13, 31, 11.5, 25, { t = 0.97 })
	k:win(f, 11, 7, 4.2, w)
	k:prism(f * CF(4, 0, -0.2), { { -1.4, 0 }, { 1.4, 0 }, { 1.2, 5.4 }, { -1.1, 5 } }, 0.3, k.c.side, k.c.side)
	k:blk(-21, 12, -6, 22, 5.5, 15, { t = 1.14 })
	f = k:blk(-12, 11, -7, 16, 15, 14, { arch = true }) k:win(f, 1, 5, 4.6, w)
	f = k:blk(0.5, 11, -9.5, 11.5, 13.5, 14, { arch = true }) k:win(f, 0, 7.6, 3.6, w)
	f = k:blk(20, 3, -8, 12, 27, 16, { arch = true, t = 0.9, lean = -1 }) k:win(f, 0, 18.5, 4, w)
	k:blk(4, 24, -4, 36, 13, 18, { t = 0.9, lean = 1 })
	f = k:blk(-19, 27, -3, 14, 20, 14, { arch = true }) k:win(f, 0, 10.5, 3.6, w)
	f = k:blk(2, 36, 0, 22, 25, 16, { t = 0.86, lean = 1.5 }) k:win(f, -6, 18, 3.8, w)
	f = k:blk(3.5, 36, -3, 12, 16, 10, { arch = true }) k:win(f, 0, 8, 6, w)
	k:blk(17, 34, -1, 10, 12, 12, { t = 1.1 })
	k:sail("E8000C", { -20, 52, -4 }, { -2, 50, -4 }, { -11, 35, -12 })
	k:sail("E8000C", { -31, 23, -12 }, { 0, 29, -8 }, { -20, 15, -15 })
	k:sail("E8000C", { 4, 24, -10 }, { 22, 12, -14 }, { 11, 10, -19 })
	k:sail("E8000C", { 13, 47, 0 }, { 20, 47, 2 }, { 24, 44, -9 }, { 13, 43.5, -9 })
	k:pole(-31, 15, 23, -12, 0.7, "7A0008") k:pole(23.5, 34, 44, -8.6, 0.7, "7A0008") k:pole(13.5, 34, 43.5, -8.6, 0.7, "7A0008")
	return V(58, 61, 30)
end

function MAKE.hive_gamzee(k)
	local w = "D8D23C"
	local f = k:blk(-1, 0, -8, 18, 21, 18, { arch = true })
	k:prism(f * CF(0, 0, -0.15), outline(9, 14, { arch = true }), 0.2, k.c.dark, k.c.dark)
	k:blk(-9, 0, -4, 6, 17, 13, { lean = 3 })
	f = k:blk(9, 3, -9, 15, 13, 16, { lean = 3.5, t = 0.9 }) k:win(f, 0, 7, 4.6, w)
	k:blk(9, 0, -6, 9, 5, 12, { plain = true })
	f = k:blk(1, 20, -6, 22, 12, 16, { t = 0.92, lean = -1 }) k:win(f, -3, 6, 3.2, w) k:win(f, 1.4, 6, 3.2, w) k:win(f, 7, 6.4, 4.4, w)
	k:blk(-1, 31, -4, 9.5, 12, 10, { lean = 1.6, t = 0.9 })
	f = k:blk(0.4, 42, -4, 9, 12, 9, { lean = -2, t = 0.95 }) k:win(f, -0.6, 7, 4, w)
	k:pole(-1.6, 53, 58, 0, 1.6, "39393C")
	local top, gore = CF(1.6, 56, 0), { hex("C8C000"), hex("B4AC00") }
	for i = 0, 11 do -- the umbrella: twelve gores, scalloped
		local a, b = i / 12 * TAU, (i + 1) / 12 * TAU
		local function at(q, r, y) return top * V(cos(q) * r, y, sin(q) * r) end
		local core, col = top * V(0, -4, 0), gore[i % 2 + 1]
		k:face(core, col, at(a, 10.5, 0), at(b, 10.5, 0), at(b, 8.4, 4.4), at(a, 8.4, 4.4))
		k:face(core, col, at(a, 8.4, 4.4), at(b, 8.4, 4.4), at(b, 4.4, 7), at(a, 4.4, 7))
		k:face(core, col, at(a, 4.4, 7), at(b, 4.4, 7), at(0, 0, 7.8))
		k:face(top * V(0, 20, 0), hex("7E7A08"), at(a, 10.5, 0), at((a + b) / 2, 10, -1.6), at(b, 10.5, 0), at(0, 0, 2))
	end
	local a, b = V(-13, 9, -8), V(-44, 1, -12) -- the slide
	k:box(CFrame.lookAt(a, b) * A(-math.pi / 2, 0, 0), 4, (b - a).Magnitude, 0.8, hex("C2BA34"))
	return V(40, 64, 26)
end

function MAKE.hive_tavros(k)
	local w, c = "1E9AFF", k.c
	k:round(CF(0, 0, 0), { { 0, 24, c.front }, { 7, 22, c.side }, { 17, 11, c.top } }, 6)
	local f = k:blk(-6, 0, -20, 17, 15, 24, { t = 0.7, lean = 2 }) k:win(f, 0, 9, 4, w)
	f = k:blk(12, 0, -18, 15, 12, 20, { t = 0.75, lean = -2 }) k:win(f, 0, 6, 4, w)
	f = k:blk(1, 14, -9, 17, 19, 16, { t = 0.7 }) k:win(f, -3, 9, 3.6, w)
	f = k:blk(2, 31, -7, 12, 16, 13, { t = 1.08, lean = 0.6 }) k:win(f, 0.6, 9, 3.6, w)
	k:blk(2.4, 46, -6, 15, 2.4, 12, { plain = true })
	k:pole(2.4, 48, 62, 0, 1.4, "4A4A4E")
	return V(46, 62, 40)
end

function MAKE.hive_aradia(k)
	local w, c, och = "D88A1E", k.c, hex("96600C")
	local cf = A(0, 0.62, 0)
	for i = 0, 4 do -- five storeys, each with a lip
		local s, y = 44 - i * 6.4, i * 8.6
		k:box(cf * CF(0, y, 0), s, 7.2, s * 0.92, i % 2 == 0 and c.front or c.side, 0.95, c.top)
		k:box(cf * CF(0, y + 7.2, 0), s * 0.99, 1.4, s * 0.94, c.rim, 1.05, c.top)
		for q = 0, 3 do
			local d = q % 2 == 0 and s * 0.46 or s * 0.5
			for x = -1, 1 do if (x + i + q) % 2 == 0 or i == 0 then k:win(cf * A(0, q * math.pi / 2, 0) * CF(x * s * 0.27, y, -d - 0.05), 0, 3.6, 2.8, w) end end
			if i == 0 or (i + q) % 3 == 0 then -- an awning, tipped down
				local a = cf * A(0, q * math.pi / 2, 0) * CF(0, y + 6.6, -d)
				local core = a * V(0, -20, 0)
				local wide = i == 0 and s * 0.46 or s * 0.26
				for _, dn in { 0, -0.4 } do k:face(dn == 0 and core or a * V(0, 20, 0), och, a * V(-wide, dn, 0), a * V(wide, dn, 0), a * V(wide * 1.12, -2.6 + dn, -5), a * V(-wide * 1.12, -2.6 + dn, -5)) end
			end
		end
	end
	k:prism(cf * CF(0, 43, -7), outline(15, 7, { arch = true }), 14, c.side, c.rim)
	k:pole(0, 48, 64, 0, 1.4, "5A5A5E")
	return V(50, 64, 48)
end

local function castle(k, tiers, spires, w) -- storeys { x, y, width, height, lip }, towers { x, y, r, h, roof }
	local c = k.c
	for i, t in tiers do
		local f = k:blk(t[1], t[2], -t[3] * 0.36, t[3], t[4], t[3] * 0.72, { t = 0.9 + (i % 2) * 0.12, side = c.dark, col = c.front, face = c.front })
		if t[5] then -- the lip: a wide flat roof, ragged at its corners
			k:box(CF(-t[1], t[2] + t[4], 0), t[3] * 1.05 + t[5], 1.8, t[3] * 0.76 + t[5], c.dark, 0.86, c.side)
			for s = -1, 1, 2 do k:pyr(CF(-t[1] - s * (t[3] * 0.52 + t[5] * 0.5), t[2] + t[4] - 0.4, -t[3] * 0.36), 1.3, 3, 4, c.dark) end
		end
		local n = math.floor(t[3] / 9)
		for j = 1, n do k:win(f, (j - (n + 1) / 2) * t[3] / n * 0.8, t[4] * 0.5, i == 2 and 3.2 or 2.4, w) end
	end
	for _, s in spires do
		k:round(CF(-s[1], s[2], s[6] or 0), { { 0, s[3] * 0.7, c.front }, { s[4], s[3], c.front } }, 6)
		k:round(CF(-s[1], s[2] + s[4], s[6] or 0), { { 0, s[3] * 1.35, c.dark }, { s[5] * 0.35, s[3] * 0.62, c.dark }, { s[5], 0, c.dark } }, 6)
		k:win(CF(-s[1], s[2] + s[4] * 0.6, (s[6] or 0) - s[3] - 0.2), 0, 0, s[3] * 0.9, w)
	end
end
function MAKE.hive_vriska(k)
	castle(k, { { 0, 0, 34, 13, 2 }, { 1, 14.8, 30, 13, 8 }, { 0, 29.6, 21, 9, 7 }, { 2, 40.4, 13, 8, 5 }, { 2, 50, 7, 5, 2 } },
		{ { -19, 8, 2.6, 30, 15, -4 }, { 14, 28, 2.4, 20, 14, 2 }, { 20, 4, 3.2, 20, 11, -5 }, { -9, 42, 1.8, 10, 11 } }, "2E7AE0")
	for i = -1, 1 do -- the red doorways through the second storey
		k:glow(function() k:prism(CF(-i * 5 + 7, 16, -11.4), outline(3, 6, { arch = true }), 0.1, hex("D82208"), hex("D82208")) end)
	end
	return V(46, 62, 28)
end
function MAKE.hive_equius(k)
	castle(k, { { 0, 0, 32, 10, 3 }, { -1, 11.8, 27, 11, 7 }, { 3, 24.6, 20, 10, 6 }, { 5, 36.4, 11, 7, 3 } },
		{ { -24, 0, 3.4, 26, 18 }, { 5, 44, 3.2, 6, 16 }, { 14, 24, 2.2, 14, 10, 2 }, { -12, 24, 1.8, 7, 9, -2 } }, "2EA0E0")
	k:box(CF(18, 13, 0), 12, 2.4, 5, k.c.dark)
	return V(50, 66, 26)
end

local PALE = { rim = hex("BEBAB6"), front = hex("A6A29F"), side = hex("84807E"), top = hex("CCC8C4"), dark = hex("5E5A58") }
function MAKE.hive_kanaya(k)
	k.c = PALE
	local jade = "008A46"
	local function lancet(f, x, y, w, h) -- her tall pointed windows (4229)
		k:lancet(f * CF(-x, y, -0.18), w * 1.35, h * 1.1, PALE.top)
		k:glow(function() k:lancet(f * CF(-x, y + h * 0.03, -0.3), w, h, hex(jade)) end)
	end
	local f = k:blk(-14, 0, -8, 17, 26, 18, { arch = true }) lancet(f, 0, 6, 4, 13)
	f = k:blk(15, 0, -7, 16, 20, 16, { arch = true }) lancet(f, 0, 4, 4, 11)
	f = k:blk(0, 0, -11, 18, 36, 22, { t = 0.88 }) lancet(f, 0, 14, 5, 17)
	k:prism(f * CF(0, 0, -0.2), outline(6, 10, { arch = true }), 0.3, PALE.dark, PALE.side)
	f = k:blk(1, 36, -8, 13, 17, 16, { arch = true }) lancet(f, 0, 3, 3.6, 10)
	k:round(CF(-15, 18, 3), { { 0, 5.4, PALE.front }, { 18, 5, PALE.top }, { 23, 3, PALE.top }, { 26, 0, PALE.top } }, 10)
	k:sail("F05A14", { 7, 25, -8 }, { 25, 19, -7 }, { 21, 12, -17 }, { 9, 14, -18 }) -- an awning of her own sewing
	return V(48, 53, 30)
end

function MAKE.hive_feferi(k) -- a black castle on a mound that winds up out of a dish
	local c = { hex("2C2C2E"), hex("242426"), hex("1C1C1E") }
	k:round(CF(), { { 0, 26, c[3] }, { 3, 34, c[2] }, { 6, 33, c[3] }, { 6.4, 27, c[1] }, { 7, 20, c[1] } }, 18)
	for i = 0, 6 do
		local r, y = 27 - i * 2.5, 5 + i * 5
		k:round(CF(0, y, 0) * A(rad(3), i * 0.7, 0), { { 0, r, c[1] }, { 3.9, r * 0.9, c[3] }, { 4.1, r * 0.95, c[2] }, { 5.2, r * 0.93, c[3] }, { 5.4, r * 0.8, c[3] } }, 9)
		for j = 0, 13 do local a = j / 14 * TAU + i k:prism(CF(cos(a) * r * 0.92, y + 1.4, sin(a) * r * 0.92) * A(0, math.pi / 2 - a, 0) * A(0, math.pi, 0), outline(1.2, 1.8, { arch = true }), 1.4, hex("0C0C0E"), c[3]) end
	end
	k.c = { front = c[2], side = c[1], rim = c[1], top = c[3], dark = c[3] }
	local w = "FF1E78"
	local f = k:blk(0, 39, -8, 18, 11, 15, { t = 1.05 }) k:win(f, -5, 4, 2, w) k:win(f, 5, 5, 2.4, w) k:win(f, 5, 8.4, 1.6, w)
	k:box(CF(0, 50, 0), 26, 1.8, 18, c[3], 0.9)
	f = k:blk(1, 51.8, -6, 14, 8, 12, { t = 0.94 }) k:win(f, -3, 4, 2, w) k:win(f, 3, 4, 2, w)
	k:box(CF(-1, 59.8, 0), 20, 1.4, 14, c[3], 0.8)
	for _, s in { { -5, 60, 2.3, 7, 11 }, { 3, 60, 3, 5, 17 }, { -9, 52, 1.6, 8, 8 } } do
		k:round(CF(-s[1], s[2], 0), { { 0, s[3], c[1] }, { s[4], s[3], c[2] }, { s[4] + 0.6, s[3] * 1.5, c[3] }, { s[4] + s[5] * 0.4, s[3] * 0.6, c[2] }, { s[4] + s[5], 0, c[3] } }, 7)
		k:win(CF(-s[1], s[2] + s[4] * 0.6, -s[3] - 0.1), 0, 0, 1.8, w)
	end
	return V(70, 82, 70)
end

local LEAF = { hex("D25AF0"), hex("B446E0"), hex("4A2AC8"), hex("3A1EA0") }
local function leaves(k, at, r, col) k.s:blob(CF(at) * A(0, at.X, 0), r, r * 0.55, r * 0.9, 9, 0.2, function(a) return 1 + 0.16 * sin(a * 4 + at.Y) end, col) end
local function bluetree(k, h, r, rng, crown, blue, lit)
	local pts, rr = {}, {}
	for i, q in { { -2, 2.5 }, { h * 0.07, 1.5 }, { h * 0.2, 1.08 }, { h * 0.55, 1 }, { h * 0.8, 0.95 }, { h, 0.5 } } do pts[i], rr[i] = V(sin(q[1] * 0.06) * r * 0.2, q[1], 0), q[2] * r end
	local from = #k.s.T
	k.s:tube(pts, rr, 14)
	for i = from + 1, #k.s.T do k.s.T[i].c = (i // 2 % 14) % 5 == 0 and lit or blue end -- light down the bark
	for i = 0, 7 do -- roots
		local a = i / 8 * TAU + 0.3
		local d = V(cos(a), 0, sin(a))
		k.s:tube({ d * r * 0.8 + V(0, h * 0.09, 0), d * r * 2 + V(0, h * 0.02, 0), d * r * rng:NextNumber(2.8, 3.8) + V(d.Z * 3, -1, -d.X * 3) }, { r * 0.4, r * 0.3, 0 }, 6, 1, { i % 2 == 0 and blue or lit, blue })
	end
	for i = 0, crown - 1 do -- branches, with the leaves riding them
		local a = i / crown * TAU + 0.5
		local d, l = V(cos(a), 0, sin(a)), r * rng:NextNumber(3, 4.4)
		local tip = d * l + V(0, h * rng:NextNumber(0.98, 1.16), 0)
		k.s:tube({ V(0, h * 0.72, 0) + d * r * 0.6, d * l * 0.5 + V(0, h * 0.84, 0), tip }, { r * 0.34, r * 0.24, r * 0.08 }, 6, 1, { blue, lit })
		for j = 1, 3 do leaves(k, tip + V(rng:NextNumber(-1, 1), rng:NextNumber(0, 0.8), rng:NextNumber(-1, 1)) * r * 1.5, r * rng:NextNumber(1.2, 1.9), LEAF[(i + j) % 4 + 1]) end
	end
	for i = 1, 3 do leaves(k, V(rng:NextNumber(-1, 1) * r, h * 1.22 + i * r * 0.5, rng:NextNumber(-1, 1) * r), r * 2.1, LEAF[i]) end
end
function MAKE.hive_terezi(k)
	local rng = Random.new(612)
	bluetree(k, 66, 8, rng, 9, hex("4E58EC"), hex("8C92FF"))
	for i, q in { { 0, 31, 22, 6.5, 0.1 }, { 9, 38.5, 15, 5, -0.35 }, { -2, 45, 24, 9, 0 }, { 2, 57, 20, 7, 0.15 } } do -- the hive, wrapped round the trunk
		local w, h = q[3] / 2, q[4]
		local f = CF(-q[1], q[2], -11 - i % 2) * A(0, q[5], 0)
		k:prism(f, { { -w, h * 0.3 }, { -w * 0.72, 0 }, { w * 0.75, 0 }, { w, h * 0.4 }, { w * 0.7, h }, { -w * 0.8, h } }, 22, k.c.rim, k.c.front)
		k:win(f, -w * 0.4, h * 0.52, h * 0.52, "FFF01E") k:win(f, w * 0.4, h * 0.52, h * 0.52, "FFF01E")
	end
	for i = 1, 9 do k:glow(function() leaves(k, V(rng:NextNumber(-34, 34), rng:NextNumber(58, 88), rng:NextNumber(-26, 10)), 2.2, hex("DCF08C")) end) end
	return V(70, 100, 60)
end
function MAKE.bluetree(k) bluetree(k, 40, 3.2, Random.new(7), 5, hex("3440C0"), hex("5058E8")) return V(26, 52, 26) end
function MAKE.darktree(k) bluetree(k, 62, 4, Random.new(9), 6, hex("20484A"), hex("A84A6C")) return V(34, 80, 34) end

function MAKE.ship(k) -- in two halves, the stern slumped away from the rest
	local a, b, c, w = hex("00827C"), hex("006460"), hex("004A48"), "A8209C"
	local function part(cf, d, ...) k:prism(cf, { ... }, d, a, b, 0.96) end
	local bow = CF(0, 0, -8)
	part(bow, 18, { -20, 14 }, { -17, 3 }, { 8, 0 }, { 26, 6 }, { 38, 14 }, { 36, 17 }, { -20, 17 })
	k:prism(bow * CF(0, 0, 5), { { 30, 14 }, { 38, 14 }, { 56, 24 }, { 36, 18 } }, 6, a, b)
	for i, q in { { 56, 24, 60, 22 }, { 60, 22, 64, 27 }, { 64, 27, 68, 25 } } do k:box(CFrame.lookAt(V(-q[1], q[2], 0), V(-q[3], q[4], 0)) * A(-math.pi / 2, 0, 0), 1.9, 5.2, 1.9, b) end
	for i = 0, 3 do k:box(bow * CF(20 - i * 13, 4 + i * 0.4, -0.2) * A(0, 0, -0.04), 11, 0.4, 0.3, c) k:box(bow * CF(12 - i * 12, 9.6, -0.2), 12, 0.4, 0.3, c) end
	local function tier(x, y, wd, h, o) o.col, o.face, o.side = b, a, c return k:blk(x, y, -7, wd, h, 14, o) end
	local f = tier(2, 17, 34, 8, { t = 1.02 }) for i = -1, 2 do k:win(f, i * 8 - 4, 4, 3.4, w) end
	f = tier(-1, 25, 30, 9, { t = 0.94, lean = -1 }) k:win(f, 10, 4.6, 3, w) k:win(f, -10, 4.4, 3, w)
	f = tier(0, 34, 22, 11, { t = 1.05, lean = 1 }) k:win(f, 2, 5.6, 5.6, w)
	f = tier(-14, 32, 12, 18, { arch = true, lean = 1 }) k:win(f, 0, 9, 3.2, w)
	local stern = CF(35, 1, -5) * A(0, 0.2, 0.12)
	part(stern, 15, { -16, 12 }, { -9, 2 }, { 13, 0 }, { 11, 9 }, { 14, 16 }, { -10, 16 })
	k.c = { rim = b, front = a, side = c, top = c, dark = c }
	local s = k:blk(-36, 16, -4, 17, 9, 12, { t = 0.92, lean = -1 }) k:win(s, -3.6, 4.4, 2.8, w) k:win(s, 3.6, 4.6, 2.8, w)
	for _, m in { { -36, 24, 26, 0.16 }, { 2, 44, 14, 0.04 }, { 25, 16, 26, -0.03 } } do -- masts, a yard, and rigging
		local q = CF(-m[1], m[2], 0) * A(0, 0, -m[4])
		k:box(q, 1.8, m[3], 1.8, b, 0.4)
		k:box(q * CF(0, m[3] * 0.66, 0) * A(0, 0, math.pi / 2 - 0.4) * CF(0, -6.5, 0), 0.9, 13, 0.9, c)
		for x = -1, 1 do local p = V(-m[1] + x * 7, m[2], -1) local t = q * V(0, m[3] * 0.9, 0) k:box(CFrame.lookAt(p, t) * A(-math.pi / 2, 0, 0), 0.25, (t - p).Magnitude, 0.25, c) end
	end
	return V(120, 58, 20)
end

function MAKE.torii(k) -- the gate on the roof of the hivestem, all one green
	local a, b, c = hex("2E9A0A"), hex("237A08"), hex("1A5C06")
	for s = -1, 1, 2 do
		k:box(CF(s * 15, 0, 0), 7, 30, 7, b, 0.86, a)
		k:box(CF(s * 15, 0, 0), 9, 2, 9, c, 1, a)
	end
	k:box(CF(0, 23, 0), 40, 3.6, 4, b, 1, a)
	k:prism(CF(0, 30, -4.4), { { -26, 5 }, { -21, 0 }, { 21, 0 }, { 26, 5 }, { 28, 9 }, { 17, 6.4 }, { -17, 6.4 }, { -28, 9 } }, 9, a, c)
	return V(56, 39, 9)
end

local function stack(k, seed, win) -- a neighbour's hive
	local rng = Random.new(seed)
	local x, y, w = 0, 0, 24
	for i = 1, 5 do
		local h = rng:NextNumber(5, 8)
		local f = k:blk(x, y, -w * 0.38 - (i % 2), w, h, w * 0.76, { arch = i > 2 and rng:NextNumber() < 0.4, t = rng:NextNumber(0.9, 1.06), lean = rng:NextNumber(-0.8, 0.8) })
		for j = 1, w > 14 and 2 or 1 do if rng:NextNumber() < 0.8 then k:win(f, (j - (w > 14 and 1.5 or 1)) * w * 0.45, h * 0.5, 2.6, win) end end
		if i == 2 then k:blk(x + (seed % 2 == 0 and 9 or -9), y - 4, -7, 9, 13, 12, { arch = true }) end
		x += rng:NextNumber(-2.4, 2.4) y += h - 0.2 w *= rng:NextNumber(0.72, 0.86)
	end
	return V(28, y, 20)
end
for i = 1, 3 do
	MAKE["stack" .. i] = function(k) return stack(k, i * 7, "FF8A1E") end
	MAKE["redstack" .. i] = function(k) return stack(k, i * 11, "FF1E46") end
end

local function stem(k, r, h, a, b, c, dark, n) -- a hivestem: its top at the origin, going down out of sight, hives all over it
	local rng = Random.new(222)
	for i = 0, 5 do
		local p, q = i / 6 * TAU, (i + 1) / 6 * TAU
		local function at(t, y) return V(cos(t) * r, y, sin(t) * r) end
		k:face(V(0, -h / 2, 0), i % 3 == 0 and a or i % 3 == 1 and b or c, at(p, 0), at(q, 0), at(q, -h), at(p, -h))
	end
	local lid = {}
	for i = 0, 5 do lid[i + 1] = V(cos(i / 6 * TAU) * r, 0, sin(i / 6 * TAU) * r) end
	k:face(V(0, -h / 2, 0), a:Lerp(Color3.new(1, 1, 1), 0.08), table.unpack(lid))
	k.c = { rim = dark:Lerp(Color3.new(1, 1, 1), 0.08), front = dark, side = dark:Lerp(Color3.new(1, 1, 1), 0.04), top = dark, dark = dark }
	for i = 0, n - 1 do
		local a2 = (i % 6 + 0.5) / 6 * TAU
		local d = r * 0.866
		local base = CF(cos(a2) * d, -r * 0.35 - (i // 6) * r * 0.62 - rng:NextNumber(0, r * 0.3), sin(a2) * d) * A(0, -a2 - math.pi / 2, 0) * CF(rng:NextNumber(-0.3, 0.3) * r, 0, 0)
		local s = r * rng:NextNumber(0.1, 0.15)
		for j = 1, 5 do
			local w, t = s * rng:NextNumber(1, 2.6), s * rng:NextNumber(0.7, 1.4)
			local f = base * CF(rng:NextNumber(-1, 1) * s, rng:NextNumber(-1.4, 1.4) * s, -s * rng:NextNumber(0.5, 1.2))
			k:prism(f, outline(w, t, { arch = j == 2 }), s * 1.6, dark, k.c.side)
			if j % 2 == 1 then k:win(f, 0, t * 0.5, s * 0.34, "FF1E46") end
		end
	end
end
function MAKE.roofstem(k) stem(k, 190, 420, hex("2A8C08"), hex("1E6E06"), hex("165404"), hex("2C2C2E"), 18) return V(380, 420, 330) end
function MAKE.stem(k) stem(k, 60, 420, hex("237A1A"), hex("1B6420"), hex("145020"), hex("28302C"), 18) return V(120, 420, 104) end
function MAKE.farstem(k) stem(k, 34, 420, hex("0E4438"), hex("0C3A3C"), hex("0A3244"), hex("0C2C34"), 12) return V(68, 420, 60) end

function MAKE.pillar(k) -- a column of ochre rock, its top at the origin, spotted with holes
	local rng = Random.new(8)
	local c = { hex("8A5A16"), hex("74490F"), hex("5C380A") }
	for i, q in { { 0, 0, 34 }, { -22, -9, 24 }, { 20, -5, 26 }, { 4, -14, 38 }, { -10, -30, 44 }, { 15, -46, 40 } } do
		local a = i * 1.3
		local at = CF(q[1], q[2], i > 1 and sin(a) * 14 or 0) * A(rng:NextNumber(-0.03, 0.03), a, rng:NextNumber(-0.03, 0.03))
		for j, y in { 0, -52, -118 } do
			local w = q[3] * (1 + j * 0.1)
			k:round(at * CF(rng:NextNumber(-2, 2), y - 90, 0), { { 0, w * 0.66, c[(i + j) % 3 + 1] }, { 86, w * 0.6, c[2] }, { 90, w * 0.5, c[1] } }, 5)
		end
		for j = 1, 8 do
			local b = j * 2.4 + i
			local d = q[3] * 0.66
			k.s:blob(at * CF(cos(b) * d * 0.86, -8 - j * 13, sin(b) * d * 0.86) * A(0, -b, 0) * A(0, math.pi / 2, 0) * A(math.pi / 2, 0, 0), 2.4, 1.6, 3, 7, 0, nil, hex("3E2606"))
		end
	end
	return V(90, 210, 80)
end

local function crag(k, seed, a, b, hole) -- a lump of the same rock, to take cover behind
	local rng = Random.new(seed)
	for i, q in { { 0, 0, 7, 20 }, { -6, 2, 5.4, 13 }, { 5.4, -2, 5, 9 } } do
		local at = CF(q[1], -1, q[2]) * A(rng:NextNumber(-0.05, 0.05), i, rng:NextNumber(-0.05, 0.05))
		k:round(at, { { 0, q[3], b }, { q[4] * 0.45, q[3] * 0.92, a }, { q[4] - 0.8, q[3] * 0.8, a }, { q[4], q[3] * 0.66, a } }, 5)
		for j = 1, hole and 4 or 0 do
			local h = j * 1.9 + i
			k.s:blob(at * CF(cos(h) * q[3] * 0.76, q[4] * (0.15 + j * 0.17), sin(h) * q[3] * 0.76) * A(0, -h, 0) * A(0, math.pi / 2, 0) * A(math.pi / 2, 0, 0), 0.9, 0.7, 1.1, 7, 0, nil, hole)
		end
	end
	return V(18, 19, 16)
end
function MAKE.crag(k) return crag(k, 4, hex("8A5A16"), hex("6A420C"), hex("3E2606")) end
function MAKE.redcrag(k) return crag(k, 6, hex("6E1E1E"), hex("4A1010")) end

function MAKE.comics(k) -- the stretch of cave wall she keeps her shipping chart on (4055)
	k:prism(CF(0, 0, 0), { { -30, 0 }, { 32, 0 }, { 28, 22 }, { 17, 40 }, { 4, 47 }, { -10, 41 }, { -24, 24 } }, 26, hex("6E1C1C"), hex("4A1010"), 0.8)
	k:prism(CF(0, 0, -5), { { -4, 0 }, { 24, 0 }, { 22, 26 }, { 14, 40 }, { 6, 41 }, { -1, 28 } }, 8, hex("8C3030"), hex("5E1818"))
	k:prism(CF(0, 0, -4), { { -27, 0 }, { -9, 0 }, { -11, 17 }, { -18, 29 }, { -23, 20 } }, 8, hex("8C3030"), hex("5E1818"))
	local rng = Random.new(33)
	local function card(x, y, z)
		local q = CF(-x, y, z) * A(0, 0, rng:NextNumber(-0.16, 0.16))
		k:strip(q, 3, 2.7, hex("2A0C0C")) k:strip(q * CF(0, 0.3, -0.05), 2.5, 2.1, hex("C49494"))
		for i = 1, 2 do k:strip(q * CF(rng:NextNumber(-0.6, 0.6), rng:NextNumber(0.4, 1), -0.1), rng:NextNumber(0.5, 1.2), rng:NextNumber(0.5, 1.1), hex("B01414")) end
	end
	for i = 0, 8 do for j = 0, 3 do if i < 8 or j % 3 ~= 0 then card(4.4 + j * 4, 3 + i * 3.8, -5.2) end end end
	for i = 0, 4 do for j = 0, 1 do if i < 4 or j == 0 then card(-20.4 + j * 4.2 + i * 0.4, 4 + i * 4, -4.2) end end end
	return V(62, 47, 31)
end

function MAKE.topiary(k) -- cut into balls and cones, as she likes them
	k:box(CF(), 1.4, 5, 1.4, hex("5A3A1A"))
	k.s:blob(CF(0, 7, 0), 4.6, 4.2, 4.6, 12, 0, nil, hex("3C9222")) k.s:blob(CF(0, 13.4, 0), 3.4, 3.1, 3.4, 12, 0, nil, hex("4AA82A")) k.s:blob(CF(0, 18.2, 0), 2.2, 2, 2.2, 10, 0, nil, hex("5CBC36"))
	return V(9.2, 20.2, 9.2)
end
function MAKE.hedge(k)
	k:round(CF(), { { 0, 4.6, hex("2E7A1A") }, { 1, 5, hex("3C9222") }, { 8, 3.2, hex("4AA82A") }, { 14, 1.6, hex("5CBC36") }, { 19, 0, hex("5CBC36") } }, 12)
	return V(10, 19, 10)
end
function MAKE.coral(k)
	local rng, c = Random.new(5), { hex("9A4A8C"), hex("80407C") }
	local function grow(p, d, l, r, n)
		local q = p + d * l
		k.s:tube({ p, (p + q) / 2 + V(rng:NextNumber(-0.4, 0.4), 0, rng:NextNumber(-0.4, 0.4)), q }, { r, r * 0.85, n == 0 and r * 0.7 or r * 0.75 }, 6, 1, { c[n % 2 + 1], c[n % 2 + 1] })
		if n > 0 then for s = -1, 1 do grow(q, (d + V(s * 0.8 + rng:NextNumber(-0.3, 0.3), 0.2, rng:NextNumber(-0.7, 0.7))).Unit, l * 0.66, r * 0.72, n - 1) end end
	end
	grow(V(0, -0.5, 0), V(0, 1, 0), 3.4, 0.9, 3)
	return V(10, 10, 6)
end
function MAKE.rock(k) -- black, and all corners
	k:pyr(CF(0, -1, 0) * A(0, 0.3, 0.12), 7, 12, 5, hex("262626"), hex("363634"))
	k:pyr(CF(4, -1, -2) * A(0, 1, -0.3), 5, 8, 4, hex("363634"), hex("1C1C1C"))
	k:pyr(CF(-4, -1, 1) * A(0, 2, 0.5), 4.6, 7, 4, hex("2C2C2A"), hex("363634"))
	return V(16, 11, 13)
end
function MAKE.pit(k) -- where she has been digging
	local a, b, c = hex("5A4A0E"), hex("4A2E08"), hex("0A4A28")
	for i, q in { { -13, -9, 13, -9 }, { 13, -9, 13, 9 }, { 13, 9, -13, 9 }, { -13, 9, -13, -9 } } do
		local p, r = V(q[1], 0, q[2]), V(q[3], 0, q[4])
		k:face(p + r + V(0, -40, 0), c, p * 1.5, r * 1.5, r + V(0, 3, 0), p + V(0, 3, 0))
		k:face((p + r) * 4, i % 2 == 0 and a or b, p + V(0, 3, 0), r + V(0, 3, 0), r * 0.86 + V(0, 0.4, 0), p * 0.86 + V(0, 0.4, 0))
	end
	k:face(V(0, -40, 0), hex("2A1A06"), V(-11.4, 0.4, -7.9), V(11.4, 0.4, -7.9), V(11.4, 0.4, 7.9), V(-11.4, 0.4, 7.9))
	return V(39, 3, 27)
end
function MAKE.mill_tavros(k) k:mill(3, 15, 4.6, "1E90FF") return V(30, 30, 1) end
function MAKE.mill_aradia(k) k:mill(3, 13, 5, "A06A10", true) return V(28, 28, 1) end

------------------------------------------------------------------ each troll's sky and land
local SKY, LAND = {}, {}

function SKY.karkat(k, rng)
	k:grade({ { 7, "642470" }, { 15, "541E64" }, { 26, "3E1A5A" }, { 90, "241552" } }, 1.6, 0)
	k:bands(rng, 985, 26, 8, 62, { "3A1A58", "4C1E62", "1C1048", "56205F" }, 2.2)
	for i, q in { { -52, 34, 2.4, 1 }, { 8, 58, 2.6, -1 }, { 50, 20, 1.8, -1 }, { -22, 16, 1.5, 1 }, { 95, 36, 2.6, 1 }, { -110, 26, 2.4, -1 }, { 160, 40, 2.8, 1 }, { 200, 20, 2, -1 } } do k:curl(960 - i, q[1], q[2], q[3], "7A0A26", q[4]) end
	k:moons({ -27, 41, 8 }, { 27, 30, 3.4 })
	k:ridge(930, 1.5, 1.6, "1C4426", 1) k:ridge(925, 0, 1.2, "245A2E", 4)
end
function LAND.karkat(k)
	local a, b = hex("22502A"), hex("2A5E32")
	k:land(function(x, z, d) return rise(140, 420, d) * (14 + 26 * noise(x, z, 0.006)) end, function(x, z, y, d) return d // 52 % 2 == 0 and a or b end)
	for i, r in { 100, 74, 46 } do k:mark(0, 0, r - 13, r, "2A5E32", 0.06 + i * 0.01, 0.03) end
end

function SKY.gamzee(k, rng)
	k:grade({ { 9, "4A0A52" }, { 26, "380640" }, { 90, "2A0432" } }, 1.4, 2)
	k:bands(rng, 985, 34, 6, 70, { "1C1A1E", "262428", "1A0A20" }, 1.5)
	for i, q in { { -34, 11, 3 }, { 22, 9, 1.8 }, { 58, 19, 3.6 }, { -80, 15, 4 }, { 110, 10, 3 }, { 170, 14, 4 }, { -140, 9, 3 } } do k:puff(958 - i, q[1], q[2], q[3], "B4006E", rng) end
	k:moons({ -14, 45, 6.5 }, { 30, 37, 3 })
	k:ridge(930, 0.4, 0.9, "33280A", 3)
end
function LAND.gamzee(k) -- dunes to the left, the sea to the right
	local a, b, c, w1, w2 = hex("4E3E08"), hex("44360A"), hex("362A0C"), hex("16306A"), hex("1B3876")
	local function sea(x, z) return x + z * 0.25 + 26 * noise(x, z, 0.008, 3) - 92 end
	k:land(function(x, z, d)
		local s = sea(x, z)
		return s > 0 and -rise(0, 30, s) * rise(116, 126, d) * 5 or rise(130, 400, d) * rise(0, 200, -s) * (34 + 26 * noise(x, z, 0.006))
	end, function(x, z, y, d) if y < -2.5 then return noise(x, z, 0.004) > 0.15 and w2 or w1 end return y > 16 and c or (y > 4 or noise(x, z, 0.02) > 0.3) and b or a end)
	for i, q in { { -50, 20, 42 }, { 40, -50, 34 }, { 64, 60, 30 }, { -40, -66, 28 } } do k:mark(q[1], q[2], 0, q[3], "463808", 0.05 + i * 0.008, 0.12) end
end

function SKY.tavros(k, rng)
	k:grade({ { 10, "0A3A58" }, { 90, "062C4A" } }, 1.5, 1)
	k:bands(rng, 985, 26, 7, 66, { "4A4A4C", "144058", "444446", "0E3450" }, 2.6)
	for i, q in { { -40, 28, 3.4, 1 }, { 16, 44, 3, -1 }, { 48, 22, 2.6, -1 }, { -90, 32, 3.8, -1 }, { 100, 36, 3.4, 1 }, { 170, 30, 3.8, 1 }, { -150, 22, 3, 1 }, { -12, 20, 2, 1 } } do k:curl(960 - i, q[1], q[2], q[3], "525254", q[4]) end
	k:moons({ -30, 48, 6.5 }, { 34, 40, 3 })
	k:ridge(935, 0.6, 1.4, "00381C", 5)
end
function LAND.tavros(k) -- the clifftop: it stops on the left, and there is the sea
	local a, b, r1, r2 = hex("26340A"), hex("1E2A08"), hex("4A5C0C"), hex("36460A")
	local function over(x, z) return -(x + 0.35 * z) - 165 + 24 * noise(x, z, 0.02, 7) end
	k:land(function(x, z, d)
		local o = over(x, z)
		return o > 0 and -rise(0, 16, o) * 78 or rise(150, 460, d) * (22 + 30 * noise(x, z, 0.005))
	end, function(x, z, y, d)
		if over(x, z) > -14 and y < -3 then return noise(x, z, 0.05) > 0 and r1 or r2 end
		return (x + 18 * noise(x, z, 0.012)) // 46 % 2 == 0 and a or b
	end)
	for i, q in { { 30, 20, 62 }, { 34, 24, 38 }, { -56, -40, 30 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 1 and "1E2A08" or "2A3A0A", 0.05 + i * 0.01, 0.08) end
end

function SKY.sollux(k, rng)
	k:grade({ { -30, "0A2A40" }, { -8, "123A5C" }, { 8, "24425E" }, { 24, "2C4052" }, { 44, "323C46" }, { 90, "36383A" } }, 1.2, 4, -88)
	k:bands(rng, 985, 16, -26, 6, { "1A5488", "00588C", "164468" }, 2.4)
	k:stars(rng, 420, -4, 86, "A8B0B8")
	k:falling(-30, 34, 9) k:falling(36, 39, 10) k:falling(17, 48, 5) k:falling(90, 36, 9) k:falling(-120, 44, 8) k:falling(170, 40, 9)
	k:moons({ -15, 53, 5.5 }, { 56, 50, 2.6 })
end
function LAND.sollux(k) -- the roof is the land: the lines between its plates
	k:mark(0, 0, 96, 98, "1E6E06", 0.07) k:mark(0, 0, 58, 59.4, "1E6E06", 0.07)
end

function SKY.nepeta(k, rng) -- not a sky: the inside of her cave
	k:grade({ { 5, "5A1212" }, { 22, "641818" }, { 48, "4A0E0E" }, { 90, "2A0606" } }, 5, 2)
	k:bands(rng, 985, 22, 6, 70, { "7A2424", "3E0A0A", "521010", "6A1A1A" }, 7)
	for i, q in { { -62, 9 }, { -36, 24 }, { 48, 20 }, { 70, 8 }, { 118, 14 }, { -112, 18 }, { 160, 10 }, { -165, 20 }, { 28, 33 } } do -- hunting scenes, in blood
		local h, e = q[1], q[2]
		k:stroke(955, h, e, { { -5, 0, 0.3 }, { -3, 0.8, 1 }, { 0, 1, 1.5 }, { 3, 0.7, 1.1 }, { 4.6, 1.8, 0.9 }, { 5.6, 1.5, 0.2 } }, i % 2 == 0 and "A01414" or "1E0606")
		for x = -1, 1 do k:stroke(955, h, e, { { x * 2.4, 0.6, 0.45 }, { x * 2.9, -1.4, 0.3 }, { x * 3.4, -1.7, 0.15 } }, i % 2 == 0 and "A01414" or "1E0606") end
	end
	for _, q in { { -48, 34 }, { -20, 41 }, { 58, 36 }, { 100, 34 }, { -100, 38 }, { 150, 36 } } do -- windows cut in the rock, the canyon beyond
		for x = 0, 3 do for y = 0, 3 do if not ((x == 0 or x == 3) and (y == 0 or y == 3)) then
			local h, e = q[1] + (x - 1.5) * 3 / cos(rad(q[2])), q[2] + (y - 1.5) * 2.4
			k:patch(950, hex("6E4410"), { h - 1.4, e - 1 }, { h + 1.4, e - 1 }, { h + 1.4, e + 1 }, { h - 1.4, e + 1 })
		end end end
	end
end
function LAND.nepeta(k)
	local a, b = hex("5A1414"), hex("4A0E0E")
	k:land(function(x, z, d) return rise(150, 250, d) * 10 end, function(x, z) return noise(x, z, 0.012) > 0 and a or b end, 250)
	for i, q in { { -40, 34, 26, "8A0E0E" }, { 52, -20, 30, "7A0C0C" }, { 20, 70, 20, "8A0E0E" }, { -60, -50, 28, "4A0E0E" }, { 10, -50, 24, "4A0E0E" } } do k:mark(q[1], q[2], 0, q[3], q[4], 0.05 + i * 0.008, 0.16) end
end

function SKY.kanaya(k, rng) -- the only troll who lives by day (4229: the light in her window)
	k:grade({ { 6, "FFD8B0" }, { 15, "F6BE96" }, { 30, "DCB4D0" }, { 52, "C8AADC" }, { 90, "B49CD8" } }, 1.3, 3)
	k:bands(rng, 985, 26, 7, 60, { "FFF0E0", "F0A064", "E6C8E6", "FFE4C8" }, 2.2)
	k:moons({ -30, 46, 6 }, { 28, 40, 3 })
	k:ridge(935, 0.8, 1, "D09A5C", 2) k:ridge(930, 0, 0.8, "E0B070", 6)
end
function LAND.kanaya(k)
	local g1, g2, s1, s2 = hex("3E8426"), hex("347420"), hex("E8C488"), hex("DCB272")
	local function edge(x, z, d) return d + 34 * noise(x, z, 0.012, 2) end
	k:land(function(x, z, d) return rise(180, 460, d) * (16 + 34 * abs(noise(x, z, 0.006))) end, function(x, z, y, d)
		if edge(x, z, d) < 205 then return noise(x, z, 0.02) > 0 and g1 or g2 end
		return (x * 0.5 + z + 30 * noise(x, z, 0.01)) // 34 % 2 == 0 and s1 or s2
	end)
	for i, q in { { 0, 0, 34 }, { -60, 40, 24 }, { 62, -40, 26 } } do k:mark(q[1], q[2], q[3] - 7, q[3], "4A9A2E", 0.05 + i * 0.008, 0.05) end
end

function SKY.terezi(k, rng)
	k:grade({ { 8, "0E5A62" }, { 16, "24489A" }, { 34, "2A1EA8" }, { 90, "1A1090" } }, 3, 1)
	for i = 1, 60 do -- the canopy, all the way over
		local h, e, s = i * 137.5 % 360, 24 + (i * 0.7549 % 1) * 56, rng:NextNumber(3, 7)
		local pts, c = {}, cos(rad(e))
		for j = 0, 11 do local a = j / 12 * TAU local d = s * (1 + 0.22 * sin(a * 5 + i)) pts[j + 1] = { h + cos(a) * d / c * 1.3, e + sin(a) * d * 0.7 } end
		k:patch(985 - i * 0.7, ({ hex("C050E4"), hex("4A2AC8"), hex("8A3AD8"), hex("3420B0") })[i % 4 + 1], table.unpack(pts))
	end
	for i = 1, 26 do k:band(935, i * 97 % 360, 30 + i % 9 * 5, 3, 1.4, "DCF08C", i) end
	for i = 1, 40 do -- trunks behind trunks, pink light between them
		local h = i * 9 + rng:NextNumber(-2, 2)
		local w, pink = rng:NextNumber(1, 2.4), i % 3 == 0
		k:patch(930 - i * 0.3, hex(pink and "A04A6E" or "1E4A4E"), { h - w * 1.4, -12 }, { h + w * 1.4, -12 }, { h + w, 26 }, { h - w, 26 })
	end
end
function LAND.terezi(k)
	local a, b = hex("0A4E58"), hex("083E4C")
	k:land(function(x, z, d) return rise(130, 400, d) * (4 + 14 * noise(x, z, 0.01)) end, function(x, z) return noise(x, z, 0.018) > 0 and a or b end)
	for i, q in { { -46, 30, 30 }, { 50, -14, 34 }, { 8, 66, 22 } } do k:mark(q[1], q[2], 0, q[3], "0C5A5E", 0.05 + i * 0.008, 0.14) end
end

local function canyonSky(k, rng)
	k:grade({ { 5, "7A0000" }, { 12, "C00800" }, { 22, "E02000" }, { 38, "D84A00" }, { 90, "B85400" } }, 2.6, 5, -60)
	k:bands(rng, 985, 22, 4, 34, { "5A0000", "D01000", "900400", "D42800" }, 3)
	k:bands(rng, 968, 12, 24, 66, { "3A4448", "0E5464", "2A4A54" }, 3.4)
	for i, q in { { -34, 40, 3.4, 1 }, { 24, 46, 3.2, -1 }, { 52, 30, 2.6, 1 }, { -66, 28, 2.8, -1 }, { 100, 42, 3.6, 1 }, { 165, 36, 3.4, -1 }, { -130, 44, 3.4, 1 } } do k:curl(950 - i, q[1], q[2], q[3], i % 2 == 0 and "163E48" or "0E5464", q[4]) end
	k:falling(-46, 24, 5) k:falling(14, 32, 6) k:falling(60, 22, 5) k:falling(130, 28, 6)
	k:moons({ -14, 55, 5.5 }, { 40, 56, 2.6 })
	k:ridge(936, 3, 1.4, "7A0400", 2, "blocks") k:ridge(930, 0, 1.4, "4E1E08", 7, "blocks")
end
local function canyonLand(k) -- the top of a pillar; past its edge, the drop
	local a, b, c, d1, d2 = hex("7E5214"), hex("8E601A"), hex("5E3A0A"), hex("3A1808"), hex("2C1006")
	k:land(function(x, z, d)
		local o = max(abs(x), abs(z)) + 9 * noise(x, z, 0.03, 4)
		return -rise(122, 146, o) * 175 + (o < 122 and noise(x, z, 0.05) * 1 or 0)
	end, function(x, z, y, d) return y > -10 and a or y > -165 and (math.atan2(x, z) * 9 // 1 % 2 == 0 and b or c) or noise(x, z, 0.01) > 0 and d1 or d2 end)
	for i, q in { { -44, 30, 34 }, { 48, -22, 38 }, { 24, 72, 24 }, { -58, -58, 26 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "74490F" or "8A5C18", 0.05 + i * 0.008, 0.12) end
end
SKY.vriska, SKY.equius, LAND.vriska, LAND.equius = canyonSky, canyonSky, canyonLand, canyonLand

function SKY.aradia(k, rng)
	k:grade({ { 5, "14605E" }, { 11, "14505A" }, { 20, "1A3E50" }, { 34, "1E3040" }, { 90, "24405E" } }, 0.8, 2)
	k:bands(rng, 985, 14, 38, 72, { "14488A", "184E94", "1A3858" }, 4)
	k:stars(rng, 380, 6, 56, "A0B8B8")
	for i = 1, 70 do -- the hivestems of a city, far off
		local h, w = i * 5.14 + rng:NextNumber(-2, 2), rng:NextNumber(0.25, 0.55)
		local top = rng:NextNumber(5, 15)
		k:patch(945, hex(i % 2 == 0 and "0E5E3E" or "125A4C"), { h - w, -4 }, { h + w, -4 }, { h + w, top }, { h - w, top })
	end
	k:moons({ -28, 47, 6 }, { 30, 42, 2.8 })
	k:ridge(935, 2, 1.6, "065028", 3) k:ridge(930, 0.6, 1.4, "064420", 6)
end
function LAND.aradia(k)
	local a, b, c = hex("053A1C"), hex("064420"), hex("065028")
	k:land(function(x, z, d) return rise(140, 420, d) * (20 + 40 * noise(x, z, 0.005)) end, function(x, z, y, d) return y > 26 and c or noise(x, z, 0.008) > 0 and b or a end)
	k:mark(0, -84, 0, 38, "04280E", 0.05, 0.05)
	for i, q in { { -46, 26, 36 }, { 50, 40, 30 } } do k:mark(q[1], q[2], 0, q[3], "064420", 0.05 + i * 0.008, 0.1) end
end

function SKY.eridan(k, rng)
	k:grade({ { 5, "343436" }, { 10, "161616" }, { 18, "050505" }, { 28, "1E1E20" }, { 40, "0A0A0A" }, { 90, "101012" } }, 1.6, 3)
	for i = 1, 34 do -- shelves of cloud
		local dark = i % 3
		k:puff(985 - i, i * 137.5 % 360, 8 + (i * 0.7549 % 1) * 48, rng:NextNumber(2.4, 5), ({ "2A2A2C", "1A1A1C", "222224" })[dark + 1], rng)
	end
	for i, q in { { -36, 5 }, { -58, 14 }, { 34, 9 }, { 66, 4 }, { 120, 12 }, { -130, 7 }, { 180, 10 } } do -- lightning, and it stays (4337)
		local pts, x, y = {}, 0, 11
		for j = 0, 7 do pts[j + 1] = { x, y, 0.5 - j * 0.04 } x += (j % 2 == 0 and 1 or -0.7) * rng:NextNumber(0.8, 2.2) y -= rng:NextNumber(0.8, 2) end
		k:stroke(945 - i, q[1], q[2], pts, "FF00F0")
	end
	k:crescent(990, -20, 58, 6, -0.15, "1E5A0E")
end
function LAND.eridan(k) -- an island of sand
	local a, b, w, w2 = hex("AE7420"), hex("8A5A18"), hex("1E3C6C"), hex("16305A")
	local function shore(x, z, d) return d - 178 - 44 * noise(x, z, 0.012, 9) end
	k:land(function(x, z, d) return -rise(-26, 26, shore(x, z, d)) * rise(116, 140, d) * 14 end, function(x, z, y, d) return y < -8 and (noise(x, z, 0.03) > 0 and w or w2) or noise(x, z, 0.02) > 0.2 and b or a end)
	for i, q in { { -46, 36, 34 }, { 52, -10, 38 }, { 6, 74, 26 }, { -58, -52, 28 }, { 60, 66, 20 } } do k:mark(q[1], q[2], q[3] * 0.55, q[3], "8A5A18", 0.05 + i * 0.008, 0.14) end
end

function SKY.feferi(k, rng)
	k:grade({ { 14, "1C50D4" }, { 26, "1A5AE0" }, { 42, "1C66EA" }, { 90, "2478F0" } }, 1.2, 2)
	k:bands(rng, 985, 26, 14, 62, { "4468C4", "3A5EC0", "3C74E4" }, 1.5)
	k:ridge(945, 7.5, 1.8, "04304E", 1) k:ridge(938, 4, 1.4, "0A3E5E", 4) k:ridge(930, 0.4, 0.9, "0C4A5C", 7)
end
function LAND.feferi(k)
	local a, b = hex("0E524E"), hex("0C4A4A")
	k:land(function(x, z, d) return rise(130, 420, d) * (8 + 26 * noise(x, z, 0.007)) end, function(x, z) return noise(x, z, 0.012) > 0 and a or b end)
	for i, q in { { -44, 34, 34 }, { 52, -20, 36 }, { 12, 72, 24 } } do k:mark(q[1], q[2], 0, q[3], "0C4A4A", 0.05 + i * 0.008, 0.12) end
end

for name, paint in SKY do
	MAKE["sky_" .. name] = function(k) paint(k, Random.new(413)) return V(2 * R, 2 * R, 2 * R) end
	MAKE["land_" .. name] = function(k) LAND[name](k) return V(2 * R, 100, 2 * R) end
end

for name, make in MAKE do
	local chart = name:sub(1, 4) == "sky_" and GLOWING or LIT
	Moons.MAKE[name] = function(k)
		local size, seen = make(k), {}
		for _, t in k.s.T do
			local key = t.c:ToHex()
			seen[key] = seen[key] or mixed(t.c, chart)
			t.c = seen[key]
		end
		return size
	end
end

------------------------------------------------------------------ what stands between the fight and the horizon
local FAR = {}
-- put(piece, cf, k); at(heading, distance, y): a spot out there, its front towards the fight
local function ring(rng, n, r0, r1, fn, skipAhead)
	for i = 1, n do
		local h = (i + rng:NextNumber(-0.3, 0.3)) / n * 360 - 180
		if skipAhead and abs(h) < skipAhead then continue end
		fn(h, rng:NextNumber(r0, r1), i)
	end
end
function FAR.karkat(put, at, rng)
	ring(rng, 18, 175, 330, function(h, d, i) put("stack" .. i % 3 + 1, at(h, d, 2 + rise(140, 420, d) * 8), rng:NextNumber(1.6, 2.6)) end, 14)
	return
end
function FAR.aradia(put, at, rng)
	ring(rng, 7, 150, 200, function(h, d) put("pit", at(h, d, 3) * A(0, rng:NextNumber(-0.6, 0.6), 0), rng:NextNumber(0.9, 1.4)) end, 20)
end
function FAR.tavros(put, at, rng)
	ring(rng, 5, 240, 330, function(h, d, i) if h > 0 then put("stack" .. i % 3 + 1, at(h, d, 14), 1.6) end end)
end
function FAR.sollux(put, at, rng)
	put("roofstem", CF(0, -0.35, 0) * A(0, math.pi / 6, 0), 1)
	for i, q in { { -34, 330, -12 }, { 30, 300, -52 }, { 62, 380, 26 }, { -70, 300, -60 }, { 112, 320, -20 }, { -120, 340, 10 }, { 165, 330, -44 } } do put("stem", at(q[1], q[2], q[3]) * A(0, i, 0), 1) end
	ring(rng, 20, 520, 760, function(h, d, i) put("farstem", at(h, d, rng:NextNumber(-110, 60)) * A(0, i, 0), rng:NextNumber(0.9, 1.5)) end)
end
function FAR.kanaya(put, at, rng)
	ring(rng, 22, 140, 185, function(h, d, i) put(i % 2 == 0 and "topiary" or "hedge", at(h, d, 0), rng:NextNumber(1, 1.9)) end, 18)
end
function FAR.terezi(put, at, rng)
	ring(rng, 22, 150, 230, function(h, d, i) put(i % 3 == 0 and "bluetree" or "darktree", at(h, d, 0) * A(0, i, 0), rng:NextNumber(1.1, 1.7)) end, 12)
	ring(rng, 22, 260, 380, function(h, d, i) put("darktree", at(h, d, 0) * A(0, i, 0), rng:NextNumber(1.6, 2.3)) end)
end
local function canyon(mine, theirs)
	return function(put, at, rng)
		put("pillar", at(0, 118, -8), 1.15)
		put("pillar", at(38, 300, 6), 1.5) put(theirs, at(38, 292, 4), 1.35) -- the neighbour, across the drop
		ring(rng, 20, 220, 420, function(h, d, i) if abs(h - 38) > 9 then put("pillar", at(h, d, rng:NextNumber(-70, 34)) * A(0, i, 0), rng:NextNumber(1, 1.5)) end end, 9)
	end
end
FAR.vriska, FAR.equius = canyon("hive_vriska", "hive_equius"), canyon("hive_equius", "hive_vriska")
function FAR.eridan(put, at, rng)
	ring(rng, 16, 128, 175, function(h, d, i) put("rock", at(h, d, -1) * A(0, i, 0), rng:NextNumber(0.9, 2.4)) end)
end
function FAR.feferi(put, at, rng)
	ring(rng, 44, 128, 270, function(h, d, i) put("coral", at(h, d, 0) * A(0, i, 0), rng:NextNumber(1.2, 2.6)) end, 8)
end

--[[ Everything round one hive's floor. C: the floor's centre; still(): false once the player has moved on. Yields. Returns
false when this device won't have meshes, so the caller can put up something plainer. ]]
function Alternia.round(troll, C, parent, rng, still)
	local function put(piece, cf, k)
		if not still() then error("left", 0) end
		return Moons.put("alternia", piece, C * cf, k or 1, parent)
	end
	local inside = troll == "nepeta" -- the walls of a cave are a good deal nearer than the sky
	local sky = put("sky_" .. troll, CF(), inside and 0.26 or 1)
	if not sky then return false end
	sky.Material, sky.CastShadow = Enum.Material.Neon, false
	put("land_" .. troll, CF())
	if FAR[troll] then
		FAR[troll](put, function(h, d, y)
			local p = dir(h, 0, d) + V(0, y, 0)
			return CFrame.lookAt(p, V(0, y, 0))
		end, rng)
	end
	return true
end

return Alternia
