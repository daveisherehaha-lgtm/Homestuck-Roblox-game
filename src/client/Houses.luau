--[[ The homes of John, Rose, Jade, Jane, Jake and Roxy, painted from the comic on client/Alternia's kit. Client only, nothing here collides.
Panels (page numbers are the comic's own), and what each one shows:
- johnhouse (1927, 2005, 2165, 2190, 2191): a white house, grey roofs, one salmon chimney, a balcony over the front door; the lot torn out on a
  pillar of striped brown rock; black above, a floor of dark grey cloud below, drawn as nothing but curls.
- janehouse (6031, 6032): the same house, the same car and the same tree, on khaki grass with a white fence, in the last week of autumn.
- jadehouse (2701, 2842, 2845, 4889): hills in five flat greens, a cut-off volcano, yellow and peach clouds, the frog temple's broken stones by
  the water, and Grandpa's white tower with a globe on the end of it.
- roxyhouse (6751-6753): a chessboard of white blocks standing in blue water, her house in the middle of it, a yellow sky with white in it.
- rosehouse (2258, 2299, 2313, 2886): the lawn in the rain, everything the colour of a fire seen through it, Mom's wizards, Jaspers' mausoleum.
- jakeisland (6119-6124, 6143-6148): vines over brown earth, pumpkins, the fallen top of Grandma's tower, and the frog temple out in its lagoon.
In every piece x runs to the right as you look at the front, and the front faces -Z. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Paint = require(Shared.Paint)
local B = require(Shared.Builders)
local Moons = require(script.Parent.Moons)
local Alternia = require(script.Parent.Alternia)
require(script.Parent.Homes) -- turned, beam, edged, stone, swell

local V, CF, A, hex, TAU, R90 = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2, math.pi / 2
local sin, cos, max, min, abs = math.sin, math.cos, math.max, math.min, math.abs
local Kit = Moons.Kit
local noise, rise, ring = Alternia.noise, Alternia.rise, Alternia.ring
local SKY, LAND, FAR, MAKE = {}, {}, {}, {}
local INK = hex("0A0A0C")
local function shine(code) return Paint.glowing(hex(code)) end
local function flat(k, x, z, w, d, turn, col, y) -- a rectangle lying on the floor
	local q = CF(x, y, z) * A(0, turn, 0)
	k:face(q * V(0, -40, 0), hex(col), q * V(-w / 2, 0, -d / 2), q * V(w / 2, 0, -d / 2), q * V(w / 2, 0, d / 2), q * V(-w / 2, 0, d / 2))
end
local function sweep(k, x, z, r, from, by, w, col, y) -- a curved brush line lying flat, any size
	local n = 12
	local function at(i, s) local a, t = from + by * i / n, i / n local q = r + s * w * (sin(t * math.pi) ^ 0.6 + 0.05) / 2 return V(x + cos(a) * q, y, z + sin(a) * q) end
	for i = 0, n - 1 do k:face(at(i + 0.5, 0) - V(0, 40, 0), hex(col), at(i, -1), at(i, 1), at(i + 1, 1), at(i + 1, -1)) end
end
local function fleck(k, p, s, col, rng) -- a leaf, seen from both sides
	local q = CF(p) * A(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
	for z = -1, 1, 2 do k:face(q * V(0, 0, z), col, q * V(-s, 0, 0), q * V(0, s * 0.6, 0), q * V(s, 0, 0), q * V(0, -s * 0.6, 0)) end
end

------------------------------------------------------------------ carpentry
function Kit:roof(cf, w, h, d, t, over, col, edge) -- two boards leaning on each other: cf is the foot of the gable they cover
	for s = -1, 1, 2 do
		local x, y = s * (w / 2 + over), -over * h / (w / 2)
		self:prism(cf * CF(0, 0, -over), { { 0, h }, { 0, h + t }, { x, y + t }, { x, y } }, d + 2 * over, edge, col)
	end
end
function Kit:sash(cf, w, h) -- four panes over one, in a grey frame (2190)
	self:strip(cf * CF(0, -0.45, -0.06), w + 0.9, h + 0.9, hex("A9A3A4"))
	local g = hex("2CD6F8")
	self:strip(cf * CF(0, 0, -0.12), w, h * 0.46, g)
	for x = -1, 1, 2 do for y = 0, 1 do self:strip(cf * CF(x * w * 0.26, h * (0.53 + y * 0.245), -0.12), w * 0.46, h * 0.215, g) end end
	self:box(cf * CF(0, -0.75, -0.3), w + 1.3, 0.35, 0.7, hex("B9B4B4"))
end
function Kit:door(cf, w, h)
	self:strip(cf * CF(0, 0, -0.05), w + 0.8, h + 0.4, hex("9C9A9A"))
	self:strip(cf * CF(0, 0, -0.1), w, h, hex("DADADA"))
	for x = -1, 1, 2 do for y = 0, 1 do self:strip(cf * CF(x * w * 0.13, h * (0.7 + y * 0.11), -0.15), w * 0.2, h * 0.09, hex("2CD6F8")) end end
	self:box(cf * CF(w * 0.34, h * 0.42, -0.35), 0.4, 0.5, 0.5, hex("6E6E70"))
end

------------------------------------------------------------------ the house John and Jane both grew up in
local WALL, LIGHT, SLATE, DECK = "D7D7D7", "FFFFFF", "757574", "B2B2B2"
local function front(x, y, z) return CF(-x, y, z) end
local function side(x, y, z) return CF(-x - 0.04, y, z) * A(0, R90, 0) end -- the wall on the right
local function home(k, john)
	local w, l, s, e = hex(WALL), hex(LIGHT), hex(SLATE), hex("5E5E5D")
	local function block(x0, x1, z0, z1, y, h, top)
		k:box(CF(-(x0 + x1) / 2, y, (z0 + z1) / 2), x1 - x0, h, z1 - z0, w, 1, top)
		k:strip(side(x1, y, (z0 + z1) / 2), z1 - z0, h, l)
	end
	local function wing(x0, x1, z0, z1, h, peak)
		block(x0, x1, z0, z1, 0, h)
		local g = CF(-x1 - 0.02, h, (z0 + z1) / 2) * A(0, R90, 0)
		k:gable(g, z1 - z0, peak, x1 - x0, l)
		k:roof(g, z1 - z0, peak, x1 - x0, 0.9, 1.5, s, e)
	end
	wing(-24, 2, 0, 26, 23, 10)
	wing(2, 26, 16, 38, 23, 9)
	block(2, 26, 0, 16, 0, 11.6, hex(DECK))
	if john then block(-35, -24, 6, 22, 0, 19, hex(DECK)) end
	-- the balcony: a lip, a rail, and at John's a gap in it where the plank goes out
	k:box(front(14, 11.1, 0), 24.6, 0.7, 0.7, hex("9A9A9A")) k:box(CF(-26, 11.1, 8), 0.7, 0.7, 16.4, hex("8E8E8E"))
	local white = hex("F4F4F4")
	local function rail(a, b)
		local n = math.floor((b - a).Magnitude / 1.15)
		k:beam(a + V(0, 3.3, 0), b + V(0, 3.3, 0), 0.5, white)
		for i = 0, n do local p = a:Lerp(b, i / n) k:box(CF(p), i % n == 0 and 0.6 or 0.34, 3.3, i % n == 0 and 0.6 or 0.34, white) end
	end
	rail(V(-2.5, 11.7, 0.2), V(-25.8, 11.7, 0.2))
	if john then rail(V(-25.8, 11.7, 0.8), V(-25.8, 11.7, 8)) rail(V(-25.8, 11.7, 13), V(-25.8, 11.7, 15.6)) else rail(V(-25.8, 11.7, 0.8), V(-25.8, 11.7, 15.6)) end
	-- the chimney, up the wall behind the balcony
	k:box(CF(-4.1, 11.6, 12.6), 3.6, 29, 3.6, hex("B5684A")) k:strip(CF(-5.94, 11.6, 12.6) * A(0, R90, 0), 3.6, 29, hex("DEA28D")) k:box(CF(-4.1, 40.6, 12.6), 4.4, 1, 4.4, hex("A05A40"))
	k:box(CF(-3.2, 11.6, 5), 2, 0.8, 5.6, hex("C4C4C4")) k:door(side(2, 12.4, 5), 4, 7.8)
	-- windows
	for _, x in { -18, -7 } do for _, y in { 3.4, 14.6 } do k:sash(front(x, y, -0.02), 3.8, 6.2) end end
	k:sash(front(17, 14.6, 15.98), 3.8, 6)
	for _, q in { { 3.2, 7.5 }, { 3.2, 28 }, { 14.6, 28 } } do k:sash(side(26, q[1], q[2]), 3.8, 6.2) end
	if john then k:sash(front(-29.5, 11, 5.98), 3.6, 5) else for _, y in { 3.4, 14.6 } do k:sash(CF(24.04, y, 13) * A(0, -R90, 0), 3.8, 6.2) end end
	-- the porch
	k:box(front(13, 0, -1.6), 6.2, 9, 3.2, w) k:strip(side(16.1, 0, -1.6), 3.2, 9, l) k:strip(front(13, 0, -3.24), 6.1, 9, hex(DECK))
	k:gable(front(13, 9, -3.24), 6.2, 3, 3.2, hex(DECK)) k:roof(front(13, 9, -3.2), 6.2, 3, 3.2, 0.7, 0.9, s, e)
	k:door(front(13, 0.6, -3.3), 3.9, 7.8) k:box(front(13, 0, -4.4), 6.8, 0.6, 2.6, hex("9C9C9C"))
	return V(62, 41.6, 42)
end
function MAKE.house_john(k) return home(k, true) end
function MAKE.house_jane(k) return home(k, false) end
function MAKE.plank(k) -- out over the drop, with nothing on the end of it
	k:box(CF(0, 0, 15), 4.4, 0.6, 30, hex("D8D8D8"), 1, hex("A8A8A8"))
	return V(4.4, 0.6, 30)
end
function MAKE.car(k) -- white, all of it, with the lines inked in (6032)
	local w, g = hex("FFFFFF"), hex("E2EAEE")
	local out = { { -9, 1.5 }, { 9, 1.5 }, { 9.3, 2.6 }, { 8.9, 4.6 }, { 5, 5.2 }, { -5, 5 }, { -8.8, 4.1 }, { -9.3, 2.6 } } -- - is the bonnet
	k:prism(CF(-3.9, 0, 0) * A(0, R90, 0), out, 7.8, w, w)
	for i, p in out do
		local q = out[i % #out + 1]
		for x = -1, 1, 2 do k:beam(V(x * 3.92, p[2], p[1]), V(x * 3.92, q[2], q[1]), 0.16, INK) end
		if i ~= 1 then k:beam(V(-3.9, p[2], p[1]), V(3.9, p[2], p[1]), 0.12, i % 2 == 0 and INK or hex("B8B8BC")) end
	end
	local lo, hi = { V(-3.5, 5, -4.4), V(3.5, 5, -4.4), V(3.5, 5, 6.6), V(-3.5, 5, 6.6) }, { V(-2.7, 8.2, -1.2), V(2.7, 8.2, -1.2), V(2.7, 8.2, 3.7), V(-2.7, 8.2, 3.7) }
	local core = V(0, 6, 1)
	k:face(core, w, table.unpack(hi))
	local function pane(a, b, c, d)
		local m = (a + b + c + d) / 4
		local out = (m - core).Unit
		for i, q in { { 0.88, INK }, { 0.8, g } } do
			local function f(p) return m + (p - m) * q[1] + out * i * 0.05 end
			k:face(core, q[2], f(a), f(b), f(c), f(d))
		end
	end
	for i = 1, 4 do
		local j = i % 4 + 1
		k:face(core, w, lo[i], lo[j], hi[j], hi[i])
		k:beam(lo[i], hi[i], 0.16, INK) k:beam(hi[i], hi[j], 0.16, INK)
		if i % 2 == 1 then pane(lo[i], lo[j], hi[j], hi[i]) else
			local a, b = lo[i]:Lerp(lo[j], 0.5), hi[i]:Lerp(hi[j], 0.5)
			pane(lo[i], a, b, hi[i]) pane(a, lo[j], hi[j], b)
			local x = lo[i].X > 0 and 3.95 or -3.95
			k:beam(V(x, 2, 1.1), V(x, 5, 1.1), 0.1, hex("8A8A90")) k:beam(V(x, 4.1, 2), V(x, 4.1, 3), 0.18, hex("8A8A90")) k:beam(V(x, 4.1, -2.6), V(x, 4.1, -1.6), 0.18, hex("8A8A90"))
		end
	end
	for x = -1, 1, 2 do
		for _, z in { -5.9, 6 } do k:turned(CF(x * 3.2, 1.6, z) * A(0, 0, -x * R90), { { 0, 0, INK }, { 0, 1.6, INK }, { 1, 1.6, INK }, { 1, 0.9, hex("D0D0D4") }, { 1.1, 0.8, hex("8A8A90") }, { 1.1, 0, hex("8A8A90") } }, 14) end
		for z = -1, 1, 2 do
			local q = CF(x * 2.7, 2.9, z * 9.2) * A(0, z < 0 and 0 or math.pi, 0)
			k:strip(q * CF(0, 0, -0.12), 1.7, 0.95, INK) k:strip(q * CF(0, 0.12, -0.18), 1.45, 0.7, z < 0 and w or hex("F05048"))
		end
		k:box(CF(x * 4.2, 5, -3.4), 0.9, 0.7, 0.5, w)
	end
	for z = -1, 1, 2 do local q = CF(0, 2.4, z * 9.25) * A(0, z < 0 and 0 or math.pi, 0) k:strip(q * CF(0, 0, -0.1), 2, 0.9, INK) k:strip(q * CF(0, 0.1, -0.16), 1.8, 0.7, g) end
	return V(9.3, 8.3, 18.6)
end
function MAKE.mailbox(k)
	local w = hex("FFFFFF")
	k:edged(CF(), 0.8, 3.9, 0.8, w, 0.12)
	local pts = { { -1, 0 }, { 1, 0 }, { 1, 1.1 }, { 0.7, 1.7 }, { 0, 2 }, { -0.7, 1.7 }, { -1, 1.1 } }
	k:prism(CF(0, 3.9, -1.8), pts, 3.6, w, w)
	for z = -1, 1, 2 do for i, p in pts do local q = pts[i % #pts + 1] k:beam(V(p[1], 3.9 + p[2], z * 1.8), V(q[1], 3.9 + q[2], z * 1.8), 0.13, INK) end end
	k:box(CF(-1.1, 4.8, 0), 0.14, 1.5, 0.35, hex("FA0102")) k:box(CF(-1.1, 5.8, -0.4), 0.14, 0.5, 0.9, hex("FA0102"))
	return V(2.4, 6.3, 3.7)
end

------------------------------------------------------------------ trees: orange wood, roots showing, a few leaves right at the ends
local BARK, DUSK = "D7924E", "B8743A"
local function branch(k, p, d, len, r, depth, rng, tips)
	local pts, radii, cols = { p }, { r }, { hex(BARK) }
	for i = 1, 3 do
		d = (d + V(rng:NextNumber(-0.4, 0.4), 0.16, rng:NextNumber(-0.4, 0.4))).Unit
		p += d * len / 3
		pts[i + 1], radii[i + 1], cols[i + 1] = p, r * (1 - i * 0.2), hex(i % 2 == 0 and BARK or DUSK)
	end
	k.s:tube(pts, radii, depth > 0 and 7 or 5, 1, cols)
	if depth == 0 then table.insert(tips, p) table.insert(tips, pts[3]) return end
	for j = 1, depth > 1 and 3 or 2 do
		local a = j * 2.2 + rng:NextNumber(0, 1)
		branch(k, j == 1 and pts[4] or pts[3], (d * 0.9 + V(cos(a), rng:NextNumber(-0.1, 0.5), sin(a)) * 0.8).Unit, len * 0.66, r * 0.42, depth - 1, rng, tips)
	end
end
local function tree(k, seed, h, leaves, per, size, swing)
	local rng, tips, c, d = Random.new(seed), {}, hex(BARK), hex(DUSK)
	k.s:tube({ V(0, 0, 0), V(0.2, h * 0.12, 0), V(-0.2, h * 0.3, 0.1), V(0, h * 0.48, 0) }, { h * 0.088, h * 0.058, h * 0.05, h * 0.046 }, 10, 1, { d, c, c, c })
	for i = 0, 7 do -- roots
		local a, r = i / 8 * TAU + rng:NextNumber(-0.2, 0.2), h * rng:NextNumber(0.13, 0.19)
		k.s:tube({ V(cos(a) * h * 0.04, h * 0.05, sin(a) * h * 0.04), V(cos(a) * r * 0.65, h * 0.018, sin(a) * r * 0.65), V(cos(a + 0.2) * r, -0.2, sin(a + 0.2) * r) }, { h * 0.034, h * 0.02, 0.05 }, 6, 1, { c, i % 2 == 0 and c or d, c })
	end
	for i = 0, 3 do
		local a = i / 4 * TAU + 0.5
		branch(k, V(0, h * (0.36 + i * 0.035), 0), V(cos(a) * 0.9, 0.75, sin(a) * 0.9).Unit, h * 0.3, h * 0.032, 2, rng, tips)
	end
	for i, p in tips do for j = 1, per do fleck(k, p + V(rng:NextNumber(-1, 1), rng:NextNumber(-0.8, 0.9), rng:NextNumber(-1, 1)) * h * 0.055, size * rng:NextNumber(0.7, 1.3), hex(leaves[(i * 3 + j) % #leaves + 1]), rng) end end
	if swing then -- one bough held straight out, a rope and a tyre
		k.s:tube({ V(0, h * 0.34, 0), V(-3.4, h * 0.36, -1), V(-7, h * 0.44, -2.4), V(-10, h * 0.47, -3.4) }, { 1.1, 0.85, 0.6, 0.3 }, 8, 1, { c, c, d, c })
		branch(k, V(-10, h * 0.47, -3.4), V(-0.8, 0.5, -0.3).Unit, h * 0.14, 0.32, 1, rng, tips)
		k:beam(V(-7, h * 0.44, -2.4), V(-7, 4.4, -2.4), 0.24, hex("F4F4F4"))
		local pts, radii, cols = {}, {}, {}
		for i = 0, 14 do local a = i / 14 * TAU pts[i + 1], radii[i + 1], cols[i + 1] = V(-7 + sin(a) * 1.3, 2.8 + cos(a) * 1.6, -2.4), 0.5, INK end
		k.s:tube(pts, radii, 8, 1, cols)
	end
	return V(h * 0.9, h, h * 0.9)
end
local GREEN, FALL = { "38CB49", "2CA63A", "4BDC5C" }, { "FF8A1E", "E8541E", "FFC21E", "FF1500", "E8862A" }
function MAKE.tree_john(k) return tree(k, 5, 34, GREEN, 5, 0.42, true) end
function MAKE.tree_jane(k) return tree(k, 5, 34, FALL, 6, 0.46, true) end
function MAKE.maple1(k) return tree(k, 11, 26, FALL, 16, 0.75) end
function MAKE.maple2(k) return tree(k, 23, 30, { "E8541E", "D8401E", "FF8A1E", "B83018" }, 16, 0.8) end
for i = 1, 3 do
	MAKE["leaves" .. i] = function(k) -- raked up, and not for long
		local rng = Random.new(i * 7)
		for j = 1, 3 do k.s:blob(CF(rng:NextNumber(-1.6, 1.6), 0.1, rng:NextNumber(-1.6, 1.6)) * A(0, j, 0), 2.5 - j * 0.3, 1.9 - j * 0.3, 2.3 - j * 0.2, 10, 0, nil, hex(FALL[(i + j) % 5 + 1])) end
		for j = 1, 150 do
			local a, d = j * 2.4, math.sqrt(j / 150) * 5.2
			fleck(k, V(cos(a) * d, max(0.12, 2 * (1 - (d / 3.4) ^ 2)) + rng:NextNumber(0, 0.25), sin(a) * d), rng:NextNumber(0.28, 0.5), hex(FALL[j % 5 + 1]), rng)
		end
		return V(10, 2.6, 10)
	end
end
function MAKE.fence(k) -- 38 of it, boards edge to edge (6032)
	for i = 0, 18 do k:box(CF(i * 2 - 18, 0, 0), 1.84, 5, 0.4, hex(i % 2 == 0 and "F2F2F2" or "E4E4E4")) end
	k:box(CF(0, 1, 0.35), 38, 0.5, 0.3, hex("C8C8C8")) k:box(CF(0, 3.6, 0.35), 38, 0.5, 0.3, hex("C8C8C8"))
	return V(38, 5, 0.9)
end

------------------------------------------------------------------ John's yard
local ROCK = { "A26D38", "86592C", "BF8A4E", "6D4A24", "95693B", "5C3C1C" }
function MAKE.swings(k) -- red and white poles, two seats (2005)
	local function pole(a, b, n) for i = 0, n - 1 do k:beam(a:Lerp(b, i / n), a:Lerp(b, (i + 1) / n), 0.62, hex(i % 2 == 0 and "FA0102" or "F0E4EC")) end end
	for x = -1, 1, 2 do for z = -1, 1, 2 do pole(V(x * 8.4, 0, z * 4), V(x * 7.4, 13, 0), 9) end end
	pole(V(-7.6, 13, 0), V(7.6, 13, 0), 11)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do k:beam(V(x * 3 + z * 1.3, 13, 0), V(x * 3 + z * 1.3, 3, x * 1.2), 0.16, hex("5A5A5E")) end
		k:box(CF(x * 3, 2.7, x * 1.2), 3.2, 0.4, 1.5, INK)
	end
	return V(18, 13.3, 9)
end
function MAKE.ride(k) -- a green ghost on a spring (2005)
	local pts, radii, cols = {}, {}, {}
	for i = 0, 26 do local a = i * 0.7 pts[i + 1], radii[i + 1], cols[i + 1] = V(cos(a) * 0.7, i * 0.075, sin(a) * 0.7), 0.16, INK end
	k.s:tube(pts, radii, 5, 1, cols)
	local g, d = hex("39E84A"), hex("1E9A30")
	k.s:blob(CF(0, 3.5, 0.2), 1.5, 1.5, 2, 14, 0, nil, g) k.s:blob(CF(0, 5, -0.8), 1.25, 1.2, 1.3, 14, 0, nil, g)
	k.s:tube({ V(0, 3.4, 1.8), V(0, 4, 2.8), V(0, 5, 3.2) }, { 0.8, 0.5, 0.05 }, 8, 1, { g, g, g })
	for x = -1, 1, 2 do k.s:tube({ V(x * 1.3, 3.9, -0.4), V(x * 2.1, 3.7, -0.8), V(x * 2.3, 4.2, -1.4) }, { 0.45, 0.36, 0.4 }, 7, 1, { d, d, d }) k.s:blob(CF(x * 0.5, 5.5, -1.85), 0.16, 0.3, 0.12, 8, 0, nil, INK) end
	k.s:blob(CF(0, 4.75, -1.9), 0.75, 0.34, 0.2, 10, 0, nil, hex("FFFFFF"))
	return V(4.8, 6.3, 5.4)
end
function MAKE.cake(k) -- out of the bedroom window, right way up for once (1928-1930)
	local w, s = hex("FFFFFF"), hex("D8D4D0")
	k:turned(CF(), { { 0, 2.7, hex("B8B8BC") }, { 0.2, 2.7, hex("DADADE") }, { 0.2, 2.2, s }, { 1.9, 2.2, w }, { 2, 0, w } }, 20)
	for i = 0, 11 do
		local a = i / 12 * TAU
		k.s:blob(CF(cos(a) * 2.2, 0.4, sin(a) * 2.2), 0.42, 0.36, 0.42, 7, 0, nil, w) k.s:blob(CF(cos(a) * 1.95, 2, sin(a) * 1.95), 0.38, 0.32, 0.38, 7, 0, nil, w)
		if i % 2 == 0 then k:box(CF(cos(a) * 1.2, 2, sin(a) * 1.2), 0.16, 1, 0.16, hex(i % 4 == 0 and "2CD6F8" or "F05048")) end
	end
	k:glow(function() for i = 0, 11, 2 do local a = i / 12 * TAU k:pyr(CF(cos(a) * 1.2, 3, sin(a) * 1.2), 0.16, 0.5, 4, shine("FFC81E"), shine("FF9A1E")) end end)
	return V(5.4, 3.5, 5.4)
end
for i = 1, 2 do
	MAKE["oil" .. i] = function(k) -- it gets into everything here
		for j, q in { { 0, 0, 3.6 }, { 4.2, 1.6, 1.7 }, { -3, 3, 1.2 } } do k:mark(q[1] * (i * 2 - 3), q[2], 0, q[3], "08080E", 0.05 + j * 0.006, 0.16) sweep(k, q[1] * (i * 2 - 3), q[2], q[3] * 0.62, 3.4 + i, 1.7, q[3] * 0.14, "4A4E62", 0.085) end
		return V(10, 1, 8)
	end
	MAKE["torn" .. i] = function(k) -- a piece of the lot's rim that stayed standing: striped rock under a lip of grass
		local rng = Random.new(i * 31)
		for j, q in i == 1 and { { 0, 0, 7, 6, 6 }, { 5, 1.5, 5, 3.6, 5 }, { -4.6, 1, 4, 2.6, 4 } } or { { 0, 0, 6, 8, 5.4 }, { -4.6, -1, 5, 4.6, 5 }, { 3.8, 2, 4.4, 2.4, 4.4 } } do
			local f = CF(q[1], -0.4, q[2]) * A(rng:NextNumber(-0.08, 0.08), j * 1.3, rng:NextNumber(-0.08, 0.08))
			k:stone(f, q[3], q[4], q[5], { ROCK[j], ROCK[j + 1], ROCK[j + 2] }, rng) k:stone(f * CF(0, q[4] - 0.4, 0), q[3] * 0.98, 1, q[5] * 0.98, { "38CB49", "30B440" }, rng)
		end
		return V(15, i == 1 and 6.2 or 8.2, 9)
	end
end
function MAKE.cloudbank(k) -- dark heaps with a paler edge (2191)
	local rng = Random.new(3)
	for i = 1, 8 do local a, d = i * 2.4, 5 + i * 5.4 k.s:blob(CF(cos(a) * d, 0, sin(a) * d) * A(0, a, 0), 15 - i * 0.7, 11 - i * 0.7, 18 - i, 12, 0, nil, hex(({ "4C4C4A", "565654", "434341" })[i % 3 + 1])) end
	return V(100, 11, 100)
end
function MAKE.islet(k) -- what broke off and stayed up (2190, lower right)
	k:turned(CF(), { { -52, 0, hex("5C3C1C") }, { -34, 3.4, hex("86592C") }, { -14, 6, hex("A26D38") }, { -3, 7.6, hex("6D4A24") }, { -1.4, 8.6, hex("2CA63A") }, { 0, 8.2, hex("38CB49") }, { 0.1, 0, hex("38CB49") } }, 9)
	return V(17, 52, 17)
end
function SKY.johnhouse(k, rng)
	k:grade({ { -5, "4C4C4A" }, { 0, "424240" }, { 4, "2E2E2D" }, { 9, "1C1C1C" }, { 16, "0E0E0E" }, { 90, "000000" } }, 1, 1, -24)
	for i = 1, 26 do k:puff(975 - i, i * 137.5 % 360, -4 + (i * 0.618 % 1) * 9, rng:NextNumber(2.4, 5.4), ({ "3A3A39", "303030", "444442" })[i % 3 + 1], rng) end
	for i = 1, 24 do k:curl(940 - i, i * 137.5 % 360, -3 + (i * 0.755 % 1) * 13, rng:NextNumber(1.2, 2.6), i % 3 == 0 and "6F6F6D" or "595A59", i % 2 * 2 - 1) end
	for i = 1, 90 do -- fireflies, out over the clouds
		local h, e, s = rng:NextNumber(0, 360), rng:NextNumber(-8, 22), rng:NextNumber(0.06, 0.15)
		k:patch(890, hex(i % 3 == 0 and "FFF6A0" or "E8D83A"), { h - s, e }, { h, e - s }, { h + s, e }, { h, e + s })
	end
end
local function cliff(k, bottom, rng) -- striped columns going down, thinner as they go, grass hanging over the top
	local N, L, P, rim = 60, 6, {}, {}
	for j = 0, N - 1 do rim[j] = 2 + rng:NextNumber(0, 6) + 3 * sin(j * 0.9) ^ 2 end
	for l = 0, L do
		P[l] = {}
		for j = 0, N - 1 do
			local a, t = j / N * TAU, l / L
			local c, s = cos(a), sin(a)
			local r = (115.2 / max(abs(c), abs(s)) + rim[j]) * (1 - 0.34 * t ^ 1.2) + (l > 0 and rng:NextNumber(-4, 4) or 0)
			P[l][j] = V(c * r, -0.5 + bottom * t + (l > 0 and rng:NextNumber(-7, 7) or 0), s * r)
		end
	end
	for j = 0, N - 1 do
		local n, a = (j + 1) % N, (j + 0.5) / N * TAU
		local col = ROCK[(j * 7 + math.floor(j / 4)) % 6 + 1]
		for l = 0, L - 1 do k:face(V(0, P[l][j].Y, 0), hex(l > 1 and (j + l) % 5 == 0 and ROCK[j % 6 + 1] or col):Lerp(Color3.new(0.1, 0.09, 0.08), l / L * 0.5), P[l][j], P[l][n], P[l + 1][n], P[l + 1][j]) end
		local function edge(q) return 115.1 / max(abs(cos(q)), abs(sin(q))) end
		local i0, i1 = V(cos(j / N * TAU), 0, sin(j / N * TAU)) * edge(j / N * TAU) + V(0, -0.12, 0), V(cos(n / N * TAU), 0, sin(n / N * TAU)) * edge(n / N * TAU) + V(0, -0.12, 0)
		local drop = V(0, -rng:NextNumber(1.6, 5), 0)
		k:face(V(cos(a) * 110, -60, sin(a) * 110), hex("38CB49"), i0, i1, P[0][n], P[0][j])
		k:face(V(0, -2, 0), hex(j % 2 == 0 and "2CA63A" or "30B440"), P[0][j] * 1.004, P[0][n] * 1.004, P[0][n] * 1.006 + drop, P[0][j] * 1.006 + drop)
	end
end
local function drive(k, cracks) -- the path from the door, and the drive the car stands on
	local c, line = "A09B85", "857F6A"
	k:ribbon({ { 50, 114.8, 17 }, { 49, 60, 17 }, { 47, 10, 17 }, { 45, -40, 18 }, { 44, -70, 16 } }, c, 0.05)
	k:ribbon({ { 6, -71, 6.5 }, { 8, -58, 6 }, { 18, -46, 6 }, { 32, -38, 6.5 }, { 42, -34, 9 } }, c, 0.055)
	for i = 0, 9 do flat(k, 44.6 + i * 0.55, -58 + i * 18, 16.6, 0.34, 0.03, line, 0.07) end
	for i, q in { { 11, -53, 0.7 }, { 21, -44.6, 1.2 }, { 31, -38.6, 1.3 } } do flat(k, q[1], q[2], 0.34, 6, q[3] - R90, line, 0.07) end
	if not cracks then return end
	local rng = Random.new(8)
	for i, q in { { 48, 88, 2.4 }, { 52, 30, 1.2 }, { 43, -22, 2 } } do
		local pts, a, x, z = {}, q[3], q[1], q[2]
		for j = 0, 6 do pts[j + 1] = { x, z, 0.6 * (1 - j / 7) + 0.08 } a += rng:NextNumber(-0.8, 0.8) x += cos(a) * 2.2 z += sin(a) * 2.2 end
		k:ribbon(pts, "4A463A", 0.09)
	end
end
function LAND.johnhouse(k)
	local rng = Random.new(290)
	cliff(k, -210, rng)
	drive(k, true)
	for i, q in { { -44, 44, 30 }, { -70, -20, 24 }, { 86, 40, 20 }, { 4, 78, 22 }, { 84, -40, 18 }, { -4, -8, 26 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "41D553" or "31BE42", 0.03 + i * 0.003, 0.16) end
	k:mark(0, 0, 0, 940, "4C4C4A", -128)
	for i = 1, 90 do -- the clouds are only ever drawn as curls
		local a, d = i * 2.4, 130 + math.sqrt(i / 90) * 760
		sweep(k, cos(a) * d, sin(a) * d, rng:NextNumber(14, 46) * (0.6 + d / 600), rng:NextNumber(0, 6), rng:NextNumber(1.6, 3.4) * (i % 2 * 2 - 1), rng:NextNumber(2, 5) * (0.6 + d / 500), i % 4 == 0 and "6F6F6D" or "595A59", -127.6 + i * 0.004)
	end
end
function FAR.johnhouse(put, at, rng)
	ring(rng, 9, 190, 330, function(h, d, i) put("cloudbank", at(h, d, -130) * A(0, i, 0), rng:NextNumber(1.2, 2)) end)
	for i, q in { { 62, 176, -22, 1.4 }, { -78, 190, -34, 1.2 }, { 24, 230, -14, 1.7 }, { -34, 250, 4, 1 }, { 118, 200, -8, 1.3 } } do put("islet", at(q[1], q[2], q[3]) * A(0, i, 0), q[4]) end
end

------------------------------------------------------------------ Jane's street
function SKY.janehouse(k, rng)
	k:grade({ { 3, "D6F6FF" }, { 9, "A8EDFF" }, { 18, "78E2FB" }, { 32, "50D9F7" }, { 90, "36D3F5" } }, 0.6, 1)
	for i = 1, 15 do k:puff(970 - i, i * 137.5 % 360, 7 + (i * 0.618 % 1) * 30, rng:NextNumber(1.8, 4.2), i % 3 == 0 and "E4FAFF" or "FFFFFF", rng) end
	k:ridge(905, 3.4, 1.5, "8E9A6A", 2) k:ridge(900, 2.2, 1.2, "B0823A", 5) k:ridge(895, 1.2, 0.9, "9E8D54", 8)
end
function LAND.janehouse(k)
	k:land(function(x, z, d) return -0.7 + rise(420, 900, d) * 26 * (0.6 + noise(x, z, 0.004)) end, function(x, z) return hex(noise(x, z, 0.02) > 0.2 and "A89658" or "9E8D54") end)
	drive(k)
	for i, q in { { -44, 44, 32 }, { -70, -20, 24 }, { 90, 40, 18 }, { 4, 78, 22 }, { 88, -40, 18 }, { -4, -8, 26 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "A89759" or "93824C", 0.03 + i * 0.003, 0.16) end
	local rng = Random.new(6032)
	for i = 1, 240 do -- leaves lying about
		local x, z = rng:NextNumber(-112, 112), rng:NextNumber(-112, 112)
		flat(k, x, z, rng:NextNumber(0.5, 1), rng:NextNumber(0.4, 0.7), rng:NextNumber(0, 6), FALL[i % 5 + 1], 0.1)
	end
	for _, z in { 119, 160 } do flat(k, 0, z, 1700, 7, 0, "A09B85", -0.25) for x = -14, 14 do flat(k, x * 22, z, 0.5, 7, 0, "857F6A", -0.2) end end -- pavements, the road, the line down it
	flat(k, 0, 139.5, 1700, 34, 0, "5D5A4E", -0.3) for x = -12, 12 do flat(k, x * 26, 139.5, 11, 0.9, 0, "D8C24A", -0.24) end
	flat(k, 50, 121, 17, 12, 0, "A09B85", -0.18)
end
function FAR.janehouse(put, at, rng)
	local function lot(x, z, turn, s) put("house_jane", CF(x, -0.6, z) * A(0, turn, 0), s) end
	for i, x in { -260, -150, 168, 282 } do lot(x, -96, math.pi - 0.1 * i, 1) end
	for i, x in { -215, -100, 10, 128, 240 } do lot(x, 200 + i % 2 * 8, 0, 1) end -- across the road
	for _, x in { -160, -40, 84, 200 } do lot(x, -230, math.pi + 0.2, 1) end
	for i = 0, 9 do put("fence", CF(-210 + i * 38 + (i > 4 and 40 or 0), -0.6, 172), 1) end
	ring(rng, 30, 150, 420, function(h, d, i)
		local c = at(h, d, -0.7)
		if c.Position.Z > 112 and c.Position.Z < 170 then return end
		put("maple" .. i % 2 + 1, c * A(0, i * 2, 0), rng:NextNumber(0.9, 1.4))
	end)
	put("car", CF(-96, -0.3, 132) * A(0, R90, 0), 1)
end

------------------------------------------------------------------ Jade's island
local HILL = { "89DE0E", "7ACA06", "86CB23", "74B517", "ACDE55" }
function SKY.jadehouse(k, rng)
	k:grade({ { 0, "026DFF" }, { 7, "1ED3FF" }, { 16, "14C6FF" }, { 28, "05B9FF" }, { 90, "00ADFF" } }, 0, 1, -24)
	for i = 1, 14 do k:band(985 - i, i * 137.5 % 360, 5 + (i * 0.755 % 1) * 26, rng:NextNumber(26, 60), rng:NextNumber(1, 2.4), i % 2 == 0 and "F0BC94" or "F0D450", i) end
	for i = 1, 13 do
		local h, e, s = i * 137.5 % 360, 7 + (i * 0.618 % 1) * 30, rng:NextNumber(3, 6.4)
		k:puff(965 - i * 2, h + 3, e + s * 0.5, s * 0.9, "F0BC94", rng) k:puff(964 - i * 2, h, e, s, i % 3 == 0 and "F0D450" or "F2E654", rng)
	end
	for i = 1, 24 do local h, e, s = rng:NextNumber(0, 360), rng:NextNumber(5, 24), rng:NextNumber(0.3, 0.6) k:stroke(900, h, e, { { -s * 1.6, s * 0.35, 0.03 }, { -s * 0.7, s * 0.5, s * 0.24 }, { 0, 0, s * 0.3 }, { s * 0.8, s * 0.6, s * 0.24 }, { s * 1.7, s * 0.3, 0.03 } }, "FFFFFF") end
end
local POND = V(-212, 0, -60)
function LAND.jadehouse(k)
	k:land(function(x, z, d)
		local y = rise(116, 210, d) * (12 + 30 * noise(x, z, 0.008) + 12 * noise(x, z, 0.02))
		y = y * (1 - rise(430, 600, d)) - rise(430, 640, d) * 40
		local wet = 1 - rise(56, 104, (V(x, 0, z) - POND).Magnitude)
		return y * (1 - wet) - 12 * wet
	end, function(x, z, y, d)
		if y < -14 and d > 420 or y < -6 and d < 420 then return hex(noise(x, z, 0.03) > 0 and "C58B2F" or "D9A25A") end
		return hex(HILL[math.clamp(math.floor((noise(x, z, 0.011) + 1.1) * 2.3) + 1, 1, 5)])
	end)
	k:mark(POND.X, POND.Z, 0, 92, "026DFF", -5, 0.05) k:mark(POND.X, POND.Z, 60, 66, "0A8CFF", -4.9, 0.09) k:mark(POND.X, POND.Z, 26, 30, "0A8CFF", -4.9, 0.09)
	k:mark(0, 0, 430, 960, "026DFF", -26)
	local rng = Random.new(942)
	for i = 1, 60 do local a, d = i * 2.4, rng:NextNumber(560, 900) sweep(k, cos(a) * d, sin(a) * d, rng:NextNumber(20, 60), a + 2.2, 1.4, rng:NextNumber(1.6, 4), i % 2 == 0 and "499AFF" or "2A86FF", -25.6) end
	for i, q in { { -40, 50, 42, 1 }, { 66, 34, 36, 4 }, { -76, -34, 34, 3 }, { 30, -34, 38, 1 }, { 84, -66, 26, 5 }, { -14, 98, 24, 5 }, { -90, 82, 24, 4 }, { 80, 94, 22, 1 }, { -28, -84, 26, 5 } } do k:mark(q[1], q[2], 0, q[3], HILL[q[4]], 0.03 + i * 0.004, 0.17) end
	for i = 1, 300 do -- the grass is drawn with little square tufts in it
		local a, d = i * 2.4, math.sqrt(i / 300) * 150
		local x, z, s = cos(a) * d, sin(a) * d, rng:NextNumber(0.5, 1.3)
		if max(abs(x), abs(z)) < 113 then flat(k, x, z, s, s, 0.4, i % 3 == 0 and "36A30B" or "34B800", 0.1) end
	end
end
function FAR.jadehouse(put, at, rng)
	put("volcano", at(47, 560, -14), 0.95)
	ring(rng, 26, 128, 330, function(h, d, i)
		local c = at(h, d, 0)
		if (c.Position - POND).Magnitude < 100 then return end
		put("bush" .. i % 2 + 1, c * CF(0, rise(116, 210, d) * (12 + 30 * noise(c.X, c.Z, 0.008) + 12 * noise(c.X, c.Z, 0.02)) - 1, 0), rng:NextNumber(1.4, 3))
	end)
	for i = 1, 7 do local a = i * 2.4 put("lotus" .. i % 2 + 1, CF(POND + V(cos(a) * (12 + i * 8), -4.8, sin(a) * (12 + i * 8))) * A(0, a, 0), 2.4 + i % 3 * 0.5) end
	put("ruin2", CF(-136, 4, -104) * A(0.1, 0.8, 0), 3.4) put("ruin1", CF(-160, 6, -118) * A(-0.1, 0.4, 0.14), 3.4) put("ruin3", CF(-128, 3, -16) * A(0, 1.2, 0), 3)
end
function MAKE.volcano(k) -- fluted, and cut straight across the top (2701)
	local N, rows, rng = 30, {}, Random.new(27)
	local cut = {}
	for j = 0, N - 1 do cut[j] = 1 + 0.12 * sin(j * 1.9) + rng:NextNumber(-0.05, 0.05) end
	for i, q in { { 0, 170 }, { 14, 140 }, { 40, 108 }, { 84, 84 }, { 136, 70 }, { 178, 60 }, { 188, 54 } } do
		rows[i] = {}
		for j = 0, N - 1 do local a, r = j / N * TAU, q[2] * (1 + (cut[j] - 1) * (1.5 - i * 0.15)) rows[i][j] = V(cos(a) * r, q[1] + (i > 5 and rng:NextNumber(-1.5, 1.5) or 0), sin(a) * r) end
	end
	for i = 1, #rows - 1 do for j = 0, N - 1 do
		local n = (j + 1) % N
		k:face(V(0, rows[i][j].Y, 0), hex((cut[n] < cut[j]) and "895A23" or j % 4 == 0 and "AB6E26" or "C58B2F"), rows[i][j], rows[i][n], rows[i + 1][n], rows[i + 1][j])
	end end
	local lid = {} for j = 0, N - 1 do lid[j + 1] = rows[#rows][j] end
	k:face(V(0, 0, 0), hex("6A4218"), table.unpack(lid))
	return V(340, 190, 340)
end
for i = 1, 2 do
	MAKE["bush" .. i] = function(k)
		for j, q in i == 1 and { { 0, 0, 2.1 }, { 1.9, 0.6, 1.5 }, { -1.4, 1.1, 1.3 } } or { { 0, 0, 1.7 }, { -1.7, -0.5, 1.9 }, { 0.8, 1.4, 1.2 } } do k.s:blob(CF(q[1], q[3] * 0.62, q[2]) * A(0, j, 0), q[3], q[3] * 0.86, q[3], 9, 0, function(a) return 1 + 0.07 * sin(a * 5 + j) end, hex(j == 2 and "36A30B" or "34B800")) end
		return V(6, 3.2, 5)
	end
	MAKE["lotus" .. i] = function(k) -- 2845, at the edge of it
		k:turned(CF(), { { 0, 3.6, hex("1E8A00") }, { 0.3, 3.4, hex("28AA00") }, { 0.35, 0, hex("28AA00") } }, 14)
		for j = 0, 9 do local a = j / 10 * TAU k:pyr(CF(cos(a) * 0.8, 0.3, sin(a) * 0.8) * A(0, -a, 0) * A(0, 0, j % 2 == 0 and -0.62 or -0.25), 0.62, 2.4, 4, hex(i == 1 and "A050FF" or "FF4A78"), hex(i == 1 and "8436E0" or "FF7A94")) end
		return V(7.2, 2.8, 7.2)
	end
end
local STONE = { "4B6B5A", "3F5A4C", "5E7F6A" }
function MAKE.ruin1(k) -- a finial as tall as a door, standing on its point (2845)
	local a, b, c = hex(STONE[1]), hex(STONE[2]), hex(STONE[3])
	k:turned(CF(), { { 0, 0.2, b }, { 1.8, 1, a }, { 7.6, 1, b }, { 8, 1.4, a }, { 8.3, 2.6, c }, { 9, 2.6, b }, { 9.3, 1.7, a }, { 10.2, 1.9, c }, { 11.4, 1.5, c }, { 12, 0, c } }, 8)
	return V(5.2, 12, 5.2)
end
function MAKE.ruin2(k) -- a drum sliced through, and the arm that came off it
	local a, b, c = hex(STONE[1]), hex(STONE[2]), hex(STONE[3])
	local function disc(y, r, tilt, col) return { cf = CF(0, y, 0) * A(R90, 0, 0) * A(0, tilt, 0), rx = r, ry = r, col = col } end
	k.s:loft({ disc(-0.4, 2.4, 0, a), disc(3, 2.3, 0, b), disc(6.6, 2.3, 0.55, c), disc(6.5, 1.7, 0.55, hex("2E5A3A")), disc(5.4, 1.4, 0.5, hex("2E5A3A")), disc(5.3, 0, 0.5, hex("2E5A3A")) }, 12)
	k.s:tube({ V(2, 4.6, 0), V(3.4, 5.3, 0), V(5, 5, 0), V(6, 3.6, 0), V(6.2, 0, 0) }, { 0.7, 0.75, 0.75, 0.7, 0.8 }, 7, 1, { a, b, a, c, b })
	for i = 0, 5 do local q = i / 6 * TAU k:box(CF(cos(q) * 2.3, 0.6 + i % 3 * 1.4, sin(q) * 2.3) * A(0, -q, 0), 0.34, 1, 1.3, c) end
	return V(9.4, 8, 4.8)
end
function MAKE.ruin3(k) -- something's shell, or an eye
	local a, b, c, m = hex(STONE[1]), hex(STONE[2]), hex(STONE[3]), hex("2E5A3A")
	local f = CF(0, 3, 0) * A(-1.15, 0, 0)
	k:turned(f, { { -1, 0, b }, { -1, 2.6, b }, { 0.2, 3.5, a }, { 1, 3.2, c }, { 1, 2.6, a }, { 0.2, 1.9, m }, { 0.3, 0, m } }, 16)
	k.s:tube({ V(2.6, 1, -0.6), V(4, 1.4, -0.4), V(5, 2.6, 0), V(4.4, 3.6, 0.2) }, { 1, 0.9, 0.7, 0.3 }, 7, 1, { b, a, c, a })
	k:stone(CF(-1, -0.3, 1.6), 4, 1.6, 2.6, STONE, Random.new(4))
	return V(9, 6.6, 6)
end
function MAKE.tower_jade(k) -- 4889: offices at the bottom, a spire with a globe on it at the top
	local w, g, s, d = hex("F6F6FA"), hex("DCDCE6"), hex("C2C3D0"), hex("9FA2B4")
	local function storey(y, x, h, z, taper)
		k:box(CF(0, y, 0), x, h, z, g, taper, w) k:box(CF(0, y + h - 0.7, 0), x * (taper or 1) + 1, 0.9, z * (taper or 1) + 1, w)
		k:four(CF(), function(q)
			local wide, deep = abs(q.LookVector.Z) > 0.5 and x or z, abs(q.LookVector.Z) > 0.5 and z or x
			local n = math.floor(wide / 3.4)
			for i = 0, n - 1 do
				local X = (i - (n - 1) / 2) * 3.4
				if not taper then k:strip(q * CF(X, 0, -deep / 2 - 0.05), 2.2, h - 1, w) for j = 0, math.floor((h - 3) / 3.2) do k:strip(q * CF(X, 1.4 + j * 3.2, -deep / 2 - 0.1), 1.1, 1.9, d) end end
			end
		end)
	end
	storey(0, 40, 16, 34) storey(16, 33, 12, 28)
	k:box(CF(0, 0, -17.6), 9, 11, 2.6, w) k:lancet(CF(0, 0, -18.95), 5.4, 9.6, hex("8E92A8")) k:lancet(CF(0, 0, -19), 4.4, 8.8, hex("5C6078"))
	for x = -1, 1, 2 do for z = -1, 1, 2 do k:box(CF(x * 10, 28, z * 8.4), 9, 25, 8, w, 0.72, g) for i = 0, 6 do k:strip(CF(x * 10, 29 + i * 3, z * 8.4 - 4.05 + i * 0.13), 7.4 - i * 0.3, 0.4, s) end end end
	k:box(CF(0, 28, 0), 22, 27, 18, g, 0.84, w) for i = -1, 1 do k:strip(CF(i * 2.4, 28, -9.05) * A(-0.053, 0, 0), 1.2, 25, w) end
	storey(55, 17, 7, 15, 0.9)
	for i = 0, 11 do local a = i / 12 * TAU k:box(CF(cos(a) * 9.4, 55, sin(a) * 8.6) * A(0, -a, 0), 1.6, 3.4, 0.8, s) k:beam(V(cos(a) * 9.4, 58, sin(a) * 8.6), V(cos(a) * 11, 61.5, sin(a) * 10), 0.3, d) end
	k:box(CF(0, 62, 0), 13, 3, 13, w, 0.86) k:box(CF(0, 65, 0), 10.6, 3, 10.6, g, 0.9, w)
	local list = {}
	for i = 0, 15 do table.insert(list, { 68 + i * 6.6, 4.7 - i * 0.145, i % 2 == 0 and w or g }) end
	k:turned(CF(), list, 8)
	k:turned(CF(0, 166.8, 0), { { 0, 2.5, g }, { 1.4, 4, w }, { 2.8, 4.4, s }, { 3.4, 3, w }, { 5, 2.6, w } }, 12)
	k.s:blob(CF(0, 181, 0) * A(R90, 0, 0), 11.4, 11.4, 11.4, 22, 0, nil, w)
	k:prism(CF(-2.6, 147, -1.2), { { 0, 0 }, { 5, 3 }, { 6.8, 5 }, { 6.4, 5.8 }, { 0, 3.4 } }, 2.4, w, g) -- somewhere to stand, right at the top
	for i = 0, 2 do -- the atom
		local pts = {}
		for j = 0, 16 do local a = j / 16 * TAU local x, y = cos(a) * 4.6, sin(a) * 1.7 local q = i * math.pi / 3 local X, Y = x * cos(q) - y * sin(q), x * sin(q) + y * cos(q) pts[j + 1] = V(X, 181 + Y, -math.sqrt(max(0, 11.55 ^ 2 - X * X - Y * Y))) end
		for j = 1, 16 do k:beam(pts[j], pts[j + 1], 0.44, d) end
	end
	k.s:blob(CF(0, 181, -11.4), 0.8, 0.8, 0.4, 8, 0, nil, d)
	return V(42, 192.4, 38)
end

------------------------------------------------------------------ Roxy's city
local function grooves(k, x, y, z, w, h, d, step) -- one block: light on top, a line for every floor
	local c = CF(x, y, z)
	k:box(c, w, h, d, hex("E1E1E1"), 1, hex("F6F6F6"))
	for s = -1, 1, 2 do k:strip(c * CF(s * (w / 2 + 0.03), 0, 0) * A(0, -s * R90, 0), d, h, hex("CFCFCF")) end
	for i = 1, math.floor((h - 1) / step) do k:box(c * CF(0, h - i * step, 0), w + 0.16, step * 0.07, d + 0.16, hex("B4B4B4"), 1, false) end
end
local function quarter(k, seed, lo, hi) -- a hundred across, as many blocks as will go on it, some of them on legs
	local rng = Random.new(seed)
	for i = 0, 2 do for j = 0, 2 do
		local x, z, w, d = (i - 1) * 33 + rng:NextNumber(-2, 2), (j - 1) * 33 + rng:NextNumber(-2, 2), rng:NextNumber(24, 33), rng:NextNumber(24, 33)
		local h = rng:NextNumber(lo, hi)
		if (i + j * 2 + seed) % 4 == 0 then
			for q = -1, 1, 2 do for r = -1, 1, 2 do k:box(CF(x + q * w * 0.4, 0, z + r * d * 0.4), 1.4, h * 0.5, 1.4, hex("565656")) end end
			grooves(k, x, h * 0.5, z, w, h * 0.5, d, 3.4)
		else grooves(k, x, 0, z, w, h, d, 3.4) if h > 20 and i ~= 1 then grooves(k, x + 3, h, z - 2, w * 0.6, h * 0.3, d * 0.6, 3.4) end end
	end end
	return V(104, hi, 104)
end
function MAKE.quarter1(k) return quarter(k, 1, 13, 24) end
function MAKE.quarter2(k) return quarter(k, 2, 15, 32) end
function MAKE.quarter3(k) return quarter(k, 3, 30, 66) end
function MAKE.quarter4(k) return quarter(k, 6, 44, 92) end
function MAKE.cityblock1(k) grooves(k, 0, 0, 0, 18, 15, 15, 2.5) return V(18, 15, 15) end
function MAKE.cityblock2(k) grooves(k, 0, 0, 0, 17, 13, 15, 2.5) grooves(k, 2, 13, 1, 11, 12, 10, 2.5) return V(17, 25, 15) end
function MAKE.cityblock3(k) -- on legs, the way the house is
	for x = -1, 1, 2 do for z = -1, 1, 2 do k:box(CF(x * 7.4, 0, z * 5.8), 1.2, 10, 1.2, hex("565656")) end end
	grooves(k, 0, 10, 0, 18, 12, 15, 2.5)
	return V(18, 22, 15)
end
function MAKE.lowwall(k) grooves(k, 0, 0, 0, 11, 3.2, 2.8, 1.1) return V(11, 3.2, 2.8) end
local function hooded(k, cloak, shade, skin, eye) -- 6753
	k.s:tube({ V(0, 0, 0), V(0, 1.4, 0), V(0, 3, 0), V(0, 3.9, 0) }, { 1.25, 1.05, 0.72, 0.42 }, 12, 0.8, { shade, cloak, cloak, cloak })
	k.s:blob(CF(0, 4.35, 0.05), 0.86, 0.95, 0.9, 12, 0, nil, cloak) k.s:tube({ V(0, 4.9, 0.4), V(0, 5.1, 1), V(0, 4.9, 1.5) }, { 0.6, 0.36, 0.04 }, 8, 1, { cloak, cloak, shade })
	k.s:blob(CF(0, 4.25, -0.5), 0.62, 0.7, 0.5, 10, 0, nil, skin)
	for x = -1, 1, 2 do
		k.s:blob(CF(x * 0.24, 4.35, -0.98), 0.1, 0.13, 0.06, 6, 0, nil, eye)
		k.s:tube({ V(x * 0.6, 3.3, 0), V(x * 1, 2.5, -0.3), V(x * 0.8, 2.2, -1) }, { 0.36, 0.34, 0.42 }, 8, 1, { cloak, cloak, shade }) k.s:blob(CF(x * 0.75, 2.2, -1.2), 0.24, 0.24, 0.28, 7, 0, nil, skin)
	end
	return V(2.6, 5.4, 2.8)
end
function MAKE.hooded1(k) return hooded(k, hex("9F9F9F"), hex("878787"), hex("FFFFFF"), INK) end
function MAKE.hooded2(k) return hooded(k, hex("6A6A6A"), hex("565656"), hex("101012"), hex("FFFFFF")) end
function MAKE.pumpkins(k) -- she hands them out (6753)
	for i, q in { { 0, 0, 1.9 }, { 3, 0.8, 1.5 }, { -2.8, 1, 1.4 }, { 1, -2.8, 1.3 }, { -1.6, -2.4, 1.1 }, { 0.8, 2.9, 1.2 } } do
		local c = CF(q[1], q[3] * 0.72, q[2]) * A(0, i, 0)
		k.s:blob(c * A(R90, 0, 0), q[3], q[3], q[3] * 0.76, 20, 0, function(a) return 1 + 0.05 * abs(sin(a * 5)) end, hex(i % 3 == 0 and "F0680A" or "FF780B"))
		k.s:tube({ c * V(0, q[3] * 0.62, 0), c * V(0.05, q[3] * 0.98, 0), c * V(0.3, q[3] * 1.2, 0.1) }, { q[3] * 0.24, q[3] * 0.13, q[3] * 0.12 }, 6, 1, { hex("1F9400"), hex("166B00"), hex("166B00") })
	end
	return V(8, 3.7, 7)
end
local function lalonde(k, night) -- 6752: a terrace on dark ribs, a floor set back, a floor hung out over it, and the observatory behind
	local w, l, g, dark = hex("E4E4E4"), hex("F8F8F8"), hex("9F9F9F"), hex("565656")
	local function block(x0, x1, z0, z1, y, h, top, lines)
		k:box(CF(-(x0 + x1) / 2, y, (z0 + z1) / 2), x1 - x0, h, z1 - z0, w, 1, top) k:strip(side(x1, y, (z0 + z1) / 2), z1 - z0, h, l)
		for i = 1, lines or 0 do k:box(CF(-(x0 + x1) / 2, y + i * h / (lines + 1), (z0 + z1) / 2), x1 - x0 + 0.14, 0.16, z1 - z0 + 0.14, hex("B4B4B4"), 1, false) end
	end
	local function ribbon(cf, W, lit) -- a long window: white, black, grey
		k:strip(cf * CF(0, 0, -0.06), W, 2.9, INK) k:strip(cf * CF(0, 0.3, -0.12), W - 0.6, 2.3, l) k:strip(cf * CF(0, 0.55, -0.18), W - 1.1, 1.8, INK) k:strip(cf * CF(0, 0.7, -0.24), W - 1.4, 1.5, hex(night and "3A3E50" or "9A9A9A"))
		if night and lit then k:glow(function() k:strip(cf * CF(lit * W, 0.7, -0.3), W * 0.26, 1.5, shine("FFE6A0")) k:strip(cf * CF(lit * W, 0.7, -0.33), 0.2, 1.5, shine("7A6A40")) end) end
	end
	k:box(CF(6, 0, 16), 32, 7, 24, dark) -- under the terrace: a wall in the dark, and the ribs that hold the thing up
	for i = 0, 6 do k.s:tube({ V(24 - i * 5.6, 0, 2.2), V(24.8 - i * 5.6, 3, 1.6), V(24.8 - i * 5.6, 7, 0.4) }, { 0.7, 0.6, 0.6 }, 6, 1, { INK, INK, INK }) end
	block(-26, 14, 0, 30, 7, 6, g) ribbon(front(-6, 8.6, 0), 34, 0.24)
	block(-14, 8, 8, 30, 13, 7, g, 3)
	k:strip(front(-3, 13, 7.9), 4, 6.6, INK) k:strip(front(-3, 13, 7.84), 3.6, 6.4, l) k:box(front(-4.1, 16, 7.7), 0.3, 0.4, 0.3, g)
	block(-24, -12, 18, 34, 13, 14, hex("CFCFCF")) ribbon(front(-18.5, 22, 18), 8.6)
	block(-11, 20, 3, 31, 20, 9, l) ribbon(front(4.5, 23, 3), 26, -0.2) ribbon(side(20, 23, 17), 23, 0.2)
	k:box(CF(-4.5, 29, 17), 32.4, 5.4, 29.4, hex("CFCFCF"), 0.46, hex("E4E4E4"))
	for _, q in { { 18.6, 5 }, { 18.6, 13 }, { 18.6, 21 }, { 18.6, 29 }, { 13, 5 } } do k:box(front(q[1], q[1] > 14 and 0 or 13, q[2]), 0.8, q[1] > 14 and 20 or 7, 0.8, INK) end
	local o = front(31, 0, 25)
	k:turned(o, { { 0, 7.4, w }, { 27, 7.4, g }, { 27.4, 7.8, l }, { 28.6, 7.8, g }, { 29, 7.5, hex("B4B4B4") }, { 31.4, 7.5, g }, { 31.8, 7.9, l }, { 32.8, 7.9, g }, { 33, 7.3, l } }, 24)
	k.s:blob(o * CF(0, 33, 0) * A(R90, 0, 0), 7.3, 7.3, 7.6, 24, 0, nil, l)
	local slit = {}
	for i = 0, 7 do local a = i / 7 * 1.25 + 0.05 slit[i + 1] = o * V(0, 33 + sin(a) * 7.72, -cos(a) * 7.45) end
	for i = 1, 7 do k:beam(slit[i], slit[i + 1], 1.7, hex("8A8A8A")) end
	k:strip(o * CF(0, 0, -7.34), 4, 7.2, g) k:strip(o * CF(0, 0, -7.4), 3.4, 6.8, l)
	return V(66, 40.6, 38)
end
function MAKE.house_roxy(k) return lalonde(k) end
function MAKE.house_rose(k) return lalonde(k, true) end
function SKY.roxyhouse(k, rng)
	k:grade({ { 0, "0048FF" }, { 6, "F6EBA4" }, { 90, "F4E27C" } }, 0, 1, -24)
	for i = 1, 30 do k:band(985 - i, i * 137.5 % 360, 8 + (i * 0.618 % 1) * 52, rng:NextNumber(40, 90), rng:NextNumber(0.8, 3.2), i % 4 == 0 and "F8F0C0" or "FFFFFF", i) end
	for l, q in { { 930, 13, "DCD4B0" }, { 915, 9, "BCBAB0" }, { 900, 5.6, "A09F9A" } } do -- the rest of it, as far as you can see
		local h = 0
		while h < 360 do
			local w, e = rng:NextNumber(2, 6), rng:NextNumber(0.3, 1) * q[2]
			for j = 0, 1 do k:patch(q[1], hex(q[3]), { h, -1 + (e + 1) * j / 2 }, { h + w, -1 + (e + 1) * j / 2 }, { h + w, -1 + (e + 1) * (j + 1) / 2 }, { h, -1 + (e + 1) * (j + 1) / 2 }) end
			h += w * (l == 1 and 1.4 or 1.1)
		end
	end
end
function LAND.roxyhouse(k)
	k:mark(0, 0, 0, 960, "0048FF", -16)
	local rng = Random.new(6751)
	for i = 1, 40 do local a, d = i * 2.4, 130 + i * 16 sweep(k, cos(a) * d, sin(a) * d, rng:NextNumber(14, 34), a, 1.5, 1.6, "2A74FF", -15.7) end
	k:box(CF(0, -16, 0), 230.4, 15.9, 230.4, hex("D8D8D8"), 1, false) for i = 1, 4 do k:box(CF(0, -i * 3.2, 0), 230.8, 0.3, 230.8, hex("B4B4B4"), 1, false) end
	for i = 0, 7 do for j = 0, 7 do -- the board
		if (i + j) % 2 == 0 then flat(k, i * 28.75 - 100.6, j * 28.75 - 100.6, 28.5, 28.5, 0, "E6E6E6", 0.03) end
		for q = 1, 4 do if (i * 3 + j) % 3 == 0 then flat(k, i * 28.75 - 100.6, j * 28.75 - 100.6 - 14 + q * 5.75, 28.5, 0.28, 0, (i + j) % 2 == 0 and "CFCFCF" or "BDBDBD", 0.05) end end
	end end
	for i = 0, 8 do for s = 0, 1 do flat(k, s == 0 and i * 28.75 - 115 or 0, s == 0 and 0 or i * 28.75 - 115, s == 0 and 0.5 or 229.6, s == 0 and 229.6 or 0.5, 0, "A4A4A4", 0.06) end end
end
function FAR.roxyhouse(put, at, rng)
	for i = -3, 2 do for j = -3, 2 do -- a square of city to every square of the board, water between
		local x, z = (i + 0.5) * 115, (j + 0.5) * 115
		local d = max(abs(x), abs(z))
		if d < 100 then continue end
		put("quarter" .. (d < 200 and (i + j) % 2 + 1 or (i * 2 + j) % 2 + 3), CF(x, -16, z) * A(0, rng:NextInteger(0, 3) * R90, 0), 1)
	end end
end

------------------------------------------------------------------ Rose's lawn, the night the forest burned
local DUSKY = { "684848", "583A3A", "503232", "725050" }
local function pines(k, r, e, tall, w, col, seed, fire) -- a row of them against the sky, pointed and ragged; fire: what shows between the tops
	local rng = Random.new(seed)
	local h = 0
	while h < 360 do
		local t, s = e + tall * rng:NextNumber(0.55, 1), w * rng:NextNumber(0.8, 1.25)
		if fire and rng:NextNumber() < 0.5 then
			for i, c in fire do local q = 1 - (i - 1) * 0.3 k:patch(r + 4 - i, hex(c), { h + s * 0.5 - s * 0.34 * q, e }, { h + s * 0.5 - s * 0.4 * q, e + tall * 0.55 * q }, { h + s * 0.44, e + tall * 1.05 * q }, { h + s * 0.62, e + tall * 0.6 * q }, { h + s * 0.5 + s * 0.3 * q, e + tall * 0.9 * q }, { h + s * 0.5 + s * 0.34 * q, e }) end
		end
		for i = 0, 3 do local y, q = e + (t - e) * i / 4, 1 - i / 4.4 k:patch(r, hex(col), { h - s * 0.62 * q, y - 0.3 }, { h, e + (t - e) * min(1, (i + 1.9) / 4) }, { h + s * 0.62 * q, y - 0.3 }) end
		k:patch(r, hex(col), { h - s, e - 9 }, { h + s, e - 9 }, { h + s, e + tall * 0.12 }, { h - s, e + tall * 0.12 })
		h += s * 0.86
	end
end
function SKY.rosehouse(k, rng)
	k:grade({ { 4, "7A2018" }, { 11, "682020" }, { 20, "581818" }, { 34, "440E10" }, { 90, "2A080A" } }, 1.2, 1)
	for i = 1, 34 do -- the clouds are lit from underneath, so only their bellies are drawn (page 2886)
		local h, e, s = i * 137.5 % 360, 13 + (i * 0.618 % 1) * 34, rng:NextNumber(3, 7)
		local pts = {}
		for j = 0, 8 do local t = j / 8 pts[j + 1] = { (t - 0.5) * 4 * s, -sin(t * math.pi) * s * 0.42 + t * s * 0.5, s * 0.16 * sin(t * math.pi) + 0.02 } end
		k:stroke(960 - i, h, e, pts, i % 3 == 0 and "F0301A" or i % 3 == 1 and "B81414" or "8A1010")
	end
	pines(k, 930, 0, 13, 5, "602020", 2, { "D81000", "F84000", "F8A008" })
	pines(k, 915, -1, 11, 5.6, "683830", 5, { "D81000", "F84000" })
	pines(k, 900, -2, 8, 6.4, "684848", 9)
end
function LAND.rosehouse(k)
	k:land(function(x, z, d) return -0.6 + rise(130, 420, d) * 9 * (0.5 + noise(x, z, 0.01)) end, function(x, z) return hex(noise(x, z, 0.02) > 0.1 and "684848" or "5C3E3E") end)
	for i, q in { { -30, 40, 40, "806262" }, { 62, 52, 34, "705050" }, { -78, 4, 28, "705050" }, { 34, -30, 36, "846666" }, { 88, -40, 22, "705050" }, { -10, 96, 26, "705050" }, { -86, 84, 24, "806262" } } do k:mark(q[1], q[2], 0, q[3], q[4], 0.03 + i * 0.003, 0.17) end
	local rng = Random.new(2299)
	for i = 1, 170 do -- wet grass, laid over by the rain
		local x, z = rng:NextNumber(-110, 110), rng:NextNumber(-110, 110)
		flat(k, x, z, rng:NextNumber(1.6, 5), 0.24, rng:NextNumber(-0.3, 0.3) + z * 0.004, i % 3 == 0 and "987878" or "5E4040", 0.08)
	end
	for i = 0, 13 do local t = i / 13 local x, z = 10 - 62 * t + sin(i * 1.4) * 3, 84 - 128 * t k:mark(x + (i % 2 * 2 - 1) * 0.9, z, 0, 0.75, "503434", 0.09) end -- her footprints, out to the mausoleum
end
function FAR.rosehouse(put, at, rng)
	ring(rng, 92, 126, 250, function(h, d, i) put(i % 5 < 2 and "blaze" .. i % 2 + 1 or "pine" .. i % 2 + 1, at(h, d, -1) * A(0, i, 0), rng:NextNumber(1, 1.9)) end)
end
local function pine(k, seed)
	local rng = Random.new(seed)
	k:pyr(CF(0, 0, 0), 1.3, 14, 6, hex("3A2222"), hex("482C2C"))
	for i = 0, 5 do
		local t = i / 6
		k:spike(CF(rng:NextNumber(-0.3, 0.3), 3.4 + t * 23, rng:NextNumber(-0.3, 0.3)) * A(0, i, 0), 6.6 * (1 - t * 0.78), 9 - t * 2.6, 9, { DUSKY[1 + i % 2], DUSKY[2 + i % 2], DUSKY[3] }, 0, 2, rng, 0.8)
	end
	return V(13.4, 32.8, 13.4)
end
local function tongue(k, cf, r, h, bend) -- a flame: red outside, orange in, yellow at the heart, seen from every side
	for i, c in { "D81000", "F84000", "F8A008" } do
		local q = 1 - (i - 1) * 0.27
		for s = 0, 2 do
			local f = cf * A(0, s * math.pi / 3, 0)
			for z = -1, 1, 2 do
				local o = f * V(0, 0, z * (i * 0.12 + 0.02))
				local function p(x, y) return f * V(x * r * q, y * h * q, z * i * 0.12) end
				k:face(o - f.LookVector * -z, shine(c), p(-0.7, 0), p(-1, 0.3), p(-0.5 + bend, 0.62), p(bend * 2, 1), p(0.6 + bend, 0.55), p(1, 0.26), p(0.7, 0))
			end
		end
	end
end
function MAKE.pine1(k) return pine(k, 3) end
function MAKE.pine2(k) return pine(k, 8) end
for i = 1, 2 do
	MAKE["blaze" .. i] = function(k)
		local size, rng = pine(k, 3 + i * 5), Random.new(i)
		k:glow(function() for j = 0, 9 do local a, t = j * 2.4, j / 10 tongue(k, CF(cos(a) * 5 * (1 - t * 0.85), 10 + t * 15, sin(a) * 5 * (1 - t * 0.85)) * A(0, a, 0), 2 * (1 - t * 0.3), rng:NextNumber(6, 10), rng:NextNumber(-0.3, 0.3)) end end)
		return size + V(0, 5, 0)
	end
end
function MAKE.wizard(k) -- Mom's, one of several (2258): the beard to the knees, the palm held up in front of a globe
	local s, d, l, dd = hex("887070"), hex("685050"), hex("A89090"), hex("4A3636")
	k:stone(CF(0, -0.2, 0), 5.4, 1.7, 5.4, { "604A4A", "705858" }, Random.new(1))
	k:round(CF(0, 1.4, 0), { { 0, 2.3, d }, { 0.5, 2.15, s }, { 3, 1.8, s }, { 5.4, 1.66, s }, { 6.5, 1.5, s }, { 7.2, 0.7, d } }, 18)
	for i = 0, 10 do -- folds
		local a = i / 11 * TAU + 0.2
		k:beam(V(cos(a) * 2.2, 1.6, sin(a) * 2.2), V(cos(a + 0.05) * 1.7, 6.9, sin(a + 0.05) * 1.7), 0.26, i % 2 == 0 and d or l)
	end
	k.s:blob(CF(0, 9.2, -0.1), 0.95, 1.15, 1, 12, 0, nil, l) -- the head
	k.s:tube({ V(0, 9.1, -0.7), V(0, 7.6, -1.75), V(0.1, 5.6, -2), V(-0.1, 3.9, -1.95), V(0.15, 2.7, -2.05) }, { 0.85, 1.05, 0.8, 0.5, 0.05 }, 10, 0.55, { l, hex("B8A0A0"), l, hex("B8A0A0"), l })
	for x = -1, 1, 2 do
		k.s:tube({ V(x * 0.15, 9.05, -1.05), V(x * 0.7, 8.8, -1.15), V(x * 1.05, 8.3, -1) }, { 0.22, 0.24, 0.04 }, 6, 1, { l, l, l })
		k.s:blob(CF(x * 0.36, 9.6, -0.94), 0.14, 0.12, 0.1, 6, 0, nil, dd) k:beam(V(x * 0.12, 9.78, -1.06), V(x * 0.66, 9.95, -0.88), 0.18, hex("B8A0A0"))
	end
	k:pyr(CF(0, 9.2, -1) * A(-0.2, 0, 0), 0.2, 0.7, 4, l, s)
	k:round(CF(0, 10, 0), { { 0, 1.3, d }, { 0.18, 1.36, d }, { 0.4, 1.1, s }, { 2.4, 0.55, s }, { 4.2, 0.05, l } }, 14) -- the hat
	-- one arm up with the globe behind the hand, the other away inside its sleeve
	k.s:tube({ V(1.5, 7.9, -0.1), V(2.5, 6.7, -0.9), V(2.6, 8, -1.5) }, { 0.75, 0.95, 0.7 }, 9, 1, { s, d, s }) k.s:tube({ V(2.6, 7.8, -1.5), V(2.6, 9, -1.6) }, { 0.34, 0.3 }, 7, 1, { l, l })
	k.s:blob(CF(2.6, 9.9, -1.2), 1, 1, 0.9, 12, 0, nil, hex("B8A0A0")) k.s:blob(CF(2.6, 9.5, -2), 0.36, 0.44, 0.16, 8, 0, nil, l)
	for i = -1.5, 1.5 do k:beam(V(2.6 + i * 0.18, 9.7, -2.02), V(2.6 + i * 0.28, 10.4, -2), 0.15, l) end
	k.s:tube({ V(-1.5, 7.9, -0.1), V(-2.2, 6.2, -0.5), V(-1.2, 5.4, -1.7) }, { 0.75, 0.9, 0.95 }, 9, 1, { s, s, d })
	return V(6.4, 14.2, 5.6)
end
function MAKE.tomb(k) -- Jaspers' (2299, 2313): steps, streaked stone, and the generator she dragged out to it
	local s, d, l, ink = hex("786060"), hex("584444"), hex("908080"), hex("180808")
	for i = 0, 2 do k:box(CF(0, i * 0.55, -0.4), 18 - i * 1.6, 0.55, 18 - i * 1.6, i % 2 == 0 and d or hex("685252"), 1, s) end
	k:box(CF(0, 1.65, 0), 12, 9, 12, s)
	local rng = Random.new(413)
	k:four(CF(0, 1.65, 0), function(q) for i = 0, 10 do local h = rng:NextNumber(4, 9) k:strip(q * CF(-5 + i, 9 - h, -6.04), rng:NextNumber(0.3, 0.8), h, hex(({ "685252", "887272", "5E4848" })[rng:NextInteger(1, 3)])) end end)
	for x = -1, 1, 2 do for z = -1, 1, 2 do k:box(CF(x * 6, 1.65, z * 6), 1.7, 9, 1.7, l, 1, s) k:box(CF(x * 6, 1.65, z * 6), 2.2, 0.9, 2.2, s) k:box(CF(x * 6, 9.6, z * 6), 2.2, 1, 2.2, s) end end
	k:strip(CF(0, 1.65, -6.12), 5.6, 7.6, l) k:strip(CF(0, 1.65, -6.18), 4.8, 7.2, ink) k:strip(CF(1.5, 1.65, -6.24), 1.8, 7.1, hex("483030")) -- the door stands open
	k:box(CF(0, 10.65, 0), 15, 1, 15, l, 1, s) k:gable(CF(0, 11.65, -7), 14, 3, 14, s) k:roof(CF(0, 11.65, -7), 14, 3, 14, 0.5, 0.6, d, l)
	for x = -1, 1, 2 do k:prism(CF(x * 0.7, 15.2, -5.8), { { 0, 0 }, { x * 2.6, 0.5 }, { x * 3, 1.8 }, { x * 1.6, 1.3 }, { 0, 1.2 } }, 0.35, l, s) k:pyr(CF(x * 0.42, 16.4, -5.8), 0.34, 0.8, 4, l, l) end
	k.s:blob(CF(0, 15.9, -5.8), 0.85, 0.8, 0.75, 10, 0, nil, l)
	local g = CF(-10, 0, -5) -- red and black, and running
	k:box(g * CF(0, 0.5, 0), 4.4, 2.6, 2.8, ink) k:box(g * CF(0, 3.1, 0), 4, 0.9, 2.7, hex("F03018"), 0.94) k:strip(g * CF(-0.5, 1.2, -1.46), 2.4, 1.2, hex("B8A0A0")) k:strip(g * CF(1.4, 0.9, -1.46), 1, 1.6, hex("F03018"))
	for x = -1, 1, 2 do for z = -1, 1, 2 do k:beam(g * V(x * 2.4, 0, z * 1.6), g * V(x * 2.4, 4.4, z * 1.6), 0.26, ink) end k:beam(g * V(x * 2.4, 4.4, -1.6), g * V(x * 2.4, 4.4, 1.6), 0.26, ink) k:beam(g * V(-2.4, 4.4, x * 1.6), g * V(2.4, 4.4, x * 1.6), 0.26, ink) end
	k.s:tube({ g * V(1.6, 1.4, -1.4), g * V(2.4, 0.2, -4), V(-4, 0.2, -11.4), V(-0.6, 1.9, -7.6), V(0, 1.9, -5.6) }, { 0.2, 0.2, 0.2, 0.2, 0.2 }, 6, 1, { ink, ink, ink, ink, ink })
	return V(26, 17.4, 24)
end

------------------------------------------------------------------ Jake's island: under the trees, and out over the water where they stop
local OPEN = 62 -- degrees: which way the jungle opens on the lagoon
local function gap(h) return abs((h - OPEN + 180) % 360 - 180) < 21 end
local LEAF = { "185020", "104010", "205C24", "2E6A30", "307000" }
function SKY.jakeisland(k, rng)
	k:grade({ { -1, "0058F8" }, { 6, "30A0F8" }, { 14, "0A84F8" }, { 34, "0A78F8" }, { 52, "70B8F0" }, { 90, "D4ECF8" } }, 0, 1, -24)
	k:puff(975, OPEN - 8, 5, 2.2, "FFE880", rng) k:puff(974, OPEN + 10, 6.4, 1.8, "FFD0A8", rng)
	for h = 0, 355, 5 do -- the wood itself, darker the lower down
		if gap(h + 2.5) then continue end
		for j, c in { "0A2E0C", "0E3A10", "124616", "1A5420", "246430", "307440" } do k:patch(955, hex(c), { h, -20 + j * 9 }, { h + 5, -20 + j * 9 }, { h + 5, -11 + j * 9 }, { h, -11 + j * 9 }) end
	end
	local function heap(r, h, e, s, col) -- one ragged clump
		local pts = {}
		for j = 0, 13 do local a = j / 14 * TAU local q = s * (j % 2 == 0 and 1 or 0.78) * rng:NextNumber(0.86, 1.1) pts[j + 1] = { h + cos(a) * q / cos(math.rad(min(e, 60))), e + sin(a) * q * 0.62 } end
		k:patch(r, hex(col), table.unpack(pts))
	end
	for x = -1, 1, 2 do -- the edges of the clearing, and what hangs over it
		for i = 0, 11 do heap(906 - i * 0.2, OPEN + x * (21 + rng:NextNumber(-2.5, 2)), i * 5.4 - 5, rng:NextNumber(4.5, 7), ({ "0E3C12", "1E5A26", "154A1A" })[i % 3 + 1]) end
	end
	for i = 0, 26 do local t = i % 9 / 8 - 0.5 heap(904 - i * 0.2, OPEN + t * 58, 46 + (i // 9) * 8 - (0.25 - t * t) * -10 + rng:NextNumber(-2, 2), rng:NextNumber(6, 9), ({ "1E5A26", "154A1A", "2E7838", "0E3C12" })[i % 4 + 1]) end
	for l = 0, 2 do -- leaves, in heaps: paler behind, darker in front
		for i = 1, 64 do
			local h, e = (i * 137.5 + l * 40) % 360, (i * 0.618 % 1) * 38 + 14 - l * 5
			if gap(h) then continue end
			heap(948 - l * 14 - i * 0.18, h, e, rng:NextNumber(4, 8.5), ({ { "3C8448", "2E7838" }, { "2A6A30", "1E5A26" }, { "154A1A", "0E3C12" } })[l + 1][i % 2 + 1])
		end
		for i = 1, 26 - l * 6 do
			local h = (i * 137.5 + l * 71) % 360
			if not gap(h) then local b = rng:NextNumber(-2, 2) k:stroke(936 - l * 14, h, 0, { { 0, -14, 3 }, { b * 0.3, 4, 1.7 }, { b, 18, 1.2 }, { b * 2.4, 34, 0.5 } }, ({ "1C4A20", "12381A", "0A280E" })[l + 1]) end
		end
	end
end
function LAND.jakeisland(k)
	k:land(function(x, z, d)
		local open = gap(math.deg(math.atan2(x, -z)) % 360)
		return open and -0.8 - rise(116, 190, d) * 26 or -0.8 + rise(120, 330, d) * 14 * abs(noise(x, z, 0.02)) - rise(420, 520, d) * 60
	end, function(x, z, y) return hex(y < -14 and "A86820" or y < -3 and "285008" or noise(x, z, 0.03) > 0.1 and "285008" or "1C3A0A") end)
	k:mark(0, 0, 150, 960, "0058F8", -20)
	local rng = Random.new(6119)
	for i = 1, 26 do local a = math.rad(OPEN - 90) + rng:NextNumber(-0.7, 0.7) local d = rng:NextNumber(190, 800) sweep(k, cos(a) * d, sin(a) * d, rng:NextNumber(16, 50), a + 2.2, 1.6, rng:NextNumber(1.6, 3.6), "0A78F8", -19.7) end
	for i, q in { { 56, -8, 60 }, { -52, 50, 44 }, { 20, -84, 40 }, { -90, -40, 26 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "4A2408" or "703008", 0.02 + i * 0.002, 0.18) end
	for i = 1, 400 do -- vines, over and under each other, and a lit patch where the sun gets in (6119-6122)
		local pts, x, z, a, w = {}, rng:NextNumber(-114, 114), rng:NextNumber(-114, 114), rng:NextNumber(0, TAU), rng:NextNumber(0.9, 3.1)
		local lit, turn = (V(x, 0, z) - V(34, 0, -10)).Magnitude < 62, rng:NextNumber(-0.34, 0.34)
		for j = 0, 13 do pts[j + 1] = { x, z, w * (sin((j + 0.6) / 14.2 * math.pi) ^ 0.4) } a += turn + rng:NextNumber(-0.25, 0.25) x += cos(a) * 3.6 z += sin(a) * 3.6 end
		k:ribbon(pts, (lit and { "307000", "409010", "285008", "10A000" } or { "084800", "003800", "104010", "0A5A08" })[i % 4 + 1], 0.04 + i * 0.0004)
	end
end
function FAR.jakeisland(put, at, rng)
	ring(rng, 84, 124, 270, function(h, d, i) if not gap(h) then put("jungle" .. i % 2 + 1, at(h, d, -2) * A(0, i, 0), rng:NextNumber(1.1, 1.9)) end end)
	local t = at(OPEN - 1, 290, -20)
	put("temple", t, 1.5)
	for i = 0, 7 do local a = i / 8 * TAU + 0.4 put("ruin1", t * CF(cos(a) * 74, 0, sin(a) * 74), 3) end
	for i = 1, 9 do put("lotus" .. i % 2 + 1, t * CF(-50 + i * 13 + sin(i * 3) * 9, 0.3, -60 - i % 3 * 26) * A(0, i, 0), rng:NextNumber(1.6, 2.8)) end
	put("volcano_lit", at(OPEN - 13, 620, -24), 1) put("castle", at(OPEN + 15, 560, -24), 1)
	for i = 0, 6 do put("rock", at(OPEN - 18 + i * 6.4, 420 + i % 3 * 40, -24) * A(0, i, 0), rng:NextNumber(3, 6)) end
end
function MAKE.volcano_lit(k)
	local size, r, o = MAKE.volcano(k), hex("F81800"), hex("FF5A1E")
	k:mark(0, 0, 0, 50, "F81800", 190, 0.06) k:mark(4, 0, 0, 26, "FF5A1E", 190.6, 0.1)
	for i, a in { 1.2, 1.9, 2.6 } do for j = 0, 3 do local y, q = ({ 188, 150, 110, 80 })[j + 1], ({ 57, 68, 80, 90 })[j + 1] if j < 4 - i then local y2, q2 = ({ 188, 150, 110, 80 })[j + 2], ({ 57, 68, 80, 90 })[j + 2] k:beam(V(cos(a) * q, y, -sin(a) * q), V(cos(a + 0.05) * q2, y2, -sin(a + 0.05) * q2), 9 - j * 2, j == 0 and r or o) end end end
	return size
end
function MAKE.castle(k) -- what is left of Grandma's house, on its hill (6143, 6144)
	k:round(CF(), { { 0, 170, hex("885820") }, { 50, 118, hex("A86820") }, { 104, 82, hex("C08828") }, { 128, 64, hex("C08828") }, { 129, 0, hex("A86820") } }, 14)
	local g = { "888888", "B0B0B0", "707070" }
	for i = 0, 9 do
		local a, h = i / 10 * TAU, ({ 34, 22, 40, 18, 28, 36, 20, 30, 24, 16 })[i + 1]
		k:prism(CF(cos(a) * 46, 126, sin(a) * 46) * A(0, -a - R90, 0), { { -15, 0 }, { 15, 0 }, { 15, h * 0.8 }, { 8, h * 0.66 }, { 2, h }, { -6, h * 0.72 }, { -15, h * 0.86 } }, 5, hex(g[i % 3 + 1]), hex("404040"))
	end
	return V(340, 168, 340)
end
function MAKE.rock(k)
	k:stone(CF(0, -0.4, 0), 8, 5, 7, { "C08828", "A86820", "885820" }, Random.new(6)) k:stone(CF(0, 4, 0), 6, 1.4, 5, { "80C820", "70B010" }, Random.new(7))
	return V(8, 5.4, 7)
end
function MAKE.temple(k) -- 6145, 6148: green stone in courses, a window, and the frog
	local c = { hex("285830"), hex("287040"), hex("2E6848"), hex("204A2C") }
	for i = 0, 5 do
		local w = 30 - i * 1.9
		k:box(CF(0, i * 11, 0), w, 11, w, c[i % 2 + 1], 0.96)
		k:four(CF(0, i * 11, 0), function(q) for j = -1, 1 do if (i + j) % 2 == 0 then k:strip(q * CF(j * w * 0.3, 2, -w / 2 - 0.05), w * 0.24, 6, c[3 + (i + j) % 4 // 2]) end end end)
		k:box(CF(0, i * 11 + 9.8, 0), w + 1.4, 1.4, w + 1.4, c[4])
	end
	k:strip(CF(0, 34, -14.6), 5, 11, INK) k:strip(CF(0, 0, -15.6), 8, 13, INK)
	k:box(CF(0, 66, 0), 25, 3, 25, c[3])
	k.s:blob(CF(0, 75, 1.4), 10, 8.4, 10.5, 16, 0, nil, c[2]) k.s:blob(CF(0, 83, -3.4), 8.6, 5.4, 7.4, 16, 0, nil, c[3])
	for x = -1, 1, 2 do
		k.s:blob(CF(x * 5, 87.6, -4.6), 2.7, 2.7, 2.7, 10, 0, nil, c[2]) k.s:blob(CF(x * 5.4, 87.8, -6.9), 1, 1.4, 0.6, 8, 0, nil, c[4])
		k.s:blob(CF(x * 9, 72.4, 0.6), 4.4, 4.6, 7.6, 12, 0, nil, c[3]) k.s:tube({ V(x * 6, 77, -5), V(x * 7.4, 72, -9), V(x * 6.4, 69.4, -11.6) }, { 2.2, 1.7, 2 }, 8, 1, { c[2], c[2], c[3] })
	end
	k:beam(V(-6.6, 82, -9), V(6.6, 82, -9), 0.7, c[4])
	return V(32, 90, 32)
end
for i = 1, 2 do
	MAKE["jungle" .. i] = function(k)
		local rng, b, b2 = Random.new(i * 61), hex("3E3214"), hex("2C2A10")
		local lean = i == 1 and 2.4 or -3
		k.s:tube({ V(0, -0.4, 0), V(lean * 0.1, 6, 0.4), V(lean * 0.5, 16, -0.4), V(lean, 27, 0) }, { 2.6, 1.7, 1.35, 1 }, 10, 1, { b2, b, b, b2 })
		for j = 0, 5 do local a = j / 6 * TAU + i k.s:tube({ V(cos(a) * 1.2, 3.4, sin(a) * 1.2), V(cos(a) * 3, 1, sin(a) * 3), V(cos(a) * 5, -0.3, sin(a) * 5) }, { 0.8, 0.6, 0.1 }, 6, 1, { b, b2, b2 }) end
		for j = 0, 3 do local a = j * 1.7 + i k.s:tube({ V(lean * 0.7, 19 + j, 0), V(lean + cos(a) * 4, 24 + j, sin(a) * 4), V(lean + cos(a) * 8, 27 + j, sin(a) * 8) }, { 0.8, 0.6, 0.2 }, 6, 1, { b, b, b2 }) end
		for j = 0, 7 do
			local a, d = j * 2.4, j == 0 and 0 or 7
			local s = j == 0 and 8 or rng:NextNumber(4.6, 6.6)
			k.s:blob(CF(lean + cos(a) * d, 28 + rng:NextNumber(-2.4, 2.8) + (j == 0 and 2 or 0), sin(a) * d) * A(0, j, 0), s, s * 0.56, s, 11, 0, function(q) return 1 + 0.1 * sin(q * 5 + j) end, hex(LEAF[(j + i) % 5 + 1]))
		end
		for j = 1, 70 do local a, d = j * 2.4, 4 + math.sqrt(j / 70) * 9 fleck(k, V(lean + cos(a) * d, 28 + rng:NextNumber(-4, 3.6), sin(a) * d), rng:NextNumber(0.7, 1.4), hex(j % 4 == 0 and "409010" or LEAF[j % 5 + 1]), rng) end
		for j = 0, 3 do -- creepers
			local a, l = j * 1.9 + 0.6, rng:NextNumber(9, 19)
			local x, z = lean + cos(a) * 7, sin(a) * 7
			k.s:tube({ V(x, 27, z), V(x + 0.7, 27 - l * 0.4, z), V(x - 0.4, 27 - l * 0.75, z + 0.4), V(x + 0.3, 27 - l, z) }, { 0.2, 0.2, 0.18, 0.05 }, 5, 1, { hex("0A5A08"), hex("307000"), hex("0A5A08"), hex("307000") })
		end
		return V(28, 35, 28)
	end
	MAKE["patch" .. i] = function(k) -- pumpkins in the vines, one of them always yellow (6122-6124)
		local rng = Random.new(i * 24)
		for j, q in i == 1 and { { 0, 0, 2 }, { 3.6, 1.4, 1.5 }, { -3, 2, 1.3 }, { 1.6, -3.2, 1.1 } } or { { -1, 0.4, 1.7 }, { 2.6, -1.4, 1.9 }, { -3.8, -2, 1.2 } } do
			local c = CF(q[1], q[3] * 0.72, q[2]) * A(0, j * 1.3, 0)
			local col = j == 3 and "F0E808" or "E88000"
			k.s:blob(c * A(R90, 0, 0), q[3], q[3], q[3] * 0.78, 20, 0, function(a) return 1 + 0.06 * abs(sin(a * 5)) end, hex(col))
			for s = 0, 4 do local a = s / 5 * TAU local p = {} for m = 0, 4 do local e = -0.9 + m * 0.52 p[m + 1] = c * V(cos(a) * cos(e) * q[3] * 1, sin(e) * q[3] * 0.79, sin(a) * cos(e) * q[3] * 1) end k.s:tube(p, { 0.02, 0.09, 0.1, 0.09, 0.02 }, 4, 1, { hex("B85000"), hex("B85000"), hex("B85000"), hex("B85000"), hex("B85000") }) end
			k.s:tube({ c * V(0, q[3] * 0.62, 0), c * V(0.05, q[3] * 1.05, 0), c * V(q[3] * 0.4, q[3] * 1.3, 0.1) }, { q[3] * 0.32, q[3] * 0.15, q[3] * 0.12 }, 7, 1, { hex("085800"), hex("0A6A08"), hex("189000") })
		end
		for j = 1, 6 do
			local pts, radii, cols, a = {}, {}, {}, j + i
			local p = V(cos(a) * 1.5, 0.2, sin(a) * 1.5)
			for m = 0, 6 do pts[m + 1], radii[m + 1], cols[m + 1] = p, 0.3 * (1 - m / 9), hex(j % 2 == 0 and "10A000" or "0A5A08") a += rng:NextNumber(-0.9, 0.9) p += V(cos(a) * 1.4, sin(m * 1.3 + j) * 0.22, sin(a) * 1.4) end
			k.s:tube(pts, radii, 5, 1, cols)
		end
		return V(13, 3.4, 12)
	end
end
function MAKE.sphere(k) -- 6120, 6121: the top of Grandma's tower, where it came down, and the passage Jake crawls out of
	local g = { hex("6A6A6A"), hex("585858"), hex("808080"), hex("484848") }
	local n = 20
	for i = 0, n - 1 do -- the drum: courses of little uprights
		local a = i / n * TAU
		for j = 0, 3 do k:box(CF(cos(a) * 8.6, j * 5.4, sin(a) * 8.6) * A(0, -a + R90, 0), 2.5, 5.1, 1.4, g[(i + j * 3) % 4 + 1], 0.86) end
	end
	k:round(CF(), { { 0, 8.7, g[4] }, { 22, 8.7, g[4] } }, 16)
	k:box(CF(0, 21, 0), 20, 1.6, 20, g[2]) k:box(CF(0, 22.6, 0), 23, 1.6, 23, g[1]) k:box(CF(0, 24.2, 0), 26, 2.2, 26, g[3], 1, hex("A0A0A0"))
	k.s:blob(CF(0, 39.4, 0) * A(R90, 0, 0), 14.2, 14.2, 14.2, 28, 0, nil, g[1])
	local rng = Random.new(6121)
	local function on(a, e, r) return V(cos(a) * cos(e) * r, 39.4 + sin(e) * r, sin(a) * cos(e) * r) end
	for i = 0, 27 do -- weathered pale on top, with a ragged edge
		local a, b = i / 28 * TAU, (i + 1) / 28 * TAU
		local e0, e1 = 0.55 + 0.3 * sin(i * 2.7), 0.55 + 0.3 * sin(((i + 1) % 28) * 2.7)
		for j = 0, 2 do local s, t = j / 3, (j + 1) / 3 local function up(e, q) return e + (1.5 - e) * q end k:face(V(0, 39.4, 0), hex(j == 2 and "B0B0B0" or "989898"), on(a, up(e0, s), 14.5), on(b, up(e1, s), 14.5), on(b, up(e1, t), 14.5), on(a, up(e0, t), 14.5)) end
	end
	for _, a in { -2.1, -1, 0.2, 1.9, 3.3 } do local q = CFrame.lookAt(on(a, -0.02, 14.35), on(a, -0.02, 30)) k:lancet(q * CF(0, -2.6, -0.05), 3, 6, hex("303030")) k:lancet(q * CF(0, -2.1, -0.12), 2, 5, INK) end
	for _, s in { { -1.6, 0.35 }, { -0.4, 0.1 }, { -2.7, -0.2 } } do local a, e = s[1], s[2] for j = 1, 7 do local a2, e2 = a + rng:NextNumber(-0.09, 0.13), e - rng:NextNumber(0.03, 0.12) k:beam(on(a, e, 14.36), on(a2, e2, 14.36), 0.26, hex("303030")) a, e = a2, e2 end end
	-- the passage: a length of wall on its side, broken off, dark inside
	local p = CF(4, 0, -9) * A(0, -0.62, 0) -- runs out along -Z
	k:prism(p * CF(0, 0, -21), { { -5, 0 }, { 5, 0 }, { 5, 9 }, { 3.4, 9.8 }, { 1, 9.2 }, { -2, 10.4 }, { -5, 9.4 } }, 22, g[3], g[2])
	k:strip(p * CF(0, 0, -21.1), 7, 8, hex("282828")) k:strip(p * CF(0, 0, -21.2), 5.8, 7.2, INK)
	for i = 0, 4 do k:box(p * CF(-1 + i % 2 * 2, 9.4, -18 + i * 4), 7 - i % 3, 1.4 + i % 2, 3, g[i % 3 + 1]) end
	for x = -1, 1, 2 do local q = p * CF(x * 5.06, 0, -10) local y, z = 9, 6 for j = 1, 9 do local y2, z2 = y - rng:NextNumber(0.4, 1.4), z - rng:NextNumber(-0.6, 3) k:beam(q * V(0, max(y, 0), z), q * V(0, max(y2, 0), z2), 0.2, hex("303030")) y, z = y2, z2 end end
	for i = 0, 8 do -- roots and creepers
		local a, l = i * 0.72 + 0.2, rng:NextNumber(12, 21)
		k.s:tube({ V(cos(a) * 9.6, l, sin(a) * 9.6), V(cos(a + 0.1) * 9.9, l * 0.6, sin(a + 0.1) * 9.9), V(cos(a - 0.06) * 10, l * 0.25, sin(a - 0.06) * 10), V(cos(a) * 14, -0.2, sin(a) * 14) }, { 0.12, 0.34, 0.4, 0.3 }, 6, 1, { hex("307000"), hex("104010"), hex("0A5A08"), hex("104010") })
	end
	return V(29, 53.8, 44)
end

for i = 1, 2 do MAKE["puddle" .. i] = function(k) k:mark(0, 0, 0, 5, "907878", 0.05, 0.14) k:mark(i, 0, 1.4, 1.7, "B09898", 0.06) k:mark(i, 0, 2.6, 2.8, "B09898", 0.06) k:mark(-2, i - 1, 0.6, 0.8, "B09898", 0.06) return V(11, 1, 11) end end

-- Roxy's city is drawn in six near-whites, and a lit part can't show anything paler than CF: spread them out below that.
local function spread(make)
	return function(k)
		local size = make(k)
		for _, t in k.s.T do
			local c = t.c
			if abs(c.R - c.G) + abs(c.G - c.B) < 0.02 and c.R > 0.25 then local v = min(1, 0.812 * (c.R / 0.972) ^ 1.75) t.c = Color3.new(v, v, v) end
		end
		return size
	end
end
for _, n in { "quarter1", "quarter2", "quarter3", "quarter4", "cityblock1", "cityblock2", "cityblock3", "lowwall", "house_roxy" } do MAKE[n] = spread(MAKE[n]) end
LAND.roxyhouse = spread(LAND.roxyhouse)
do -- the same house by firelight
	local make = MAKE.house_rose
	MAKE.house_rose = function(k)
		local size = make(k)
		for _, t in k.s.T do local c = t.c if abs(c.R - c.G) + abs(c.G - c.B) < 0.02 then t.c = hex("2A1414"):Lerp(hex("A08484"), c.R) end end
		return size
	end
end

Alternia.spread, Alternia.sweep, Alternia.flat, Alternia.lalonde = spread, sweep, flat, lalonde -- client/Shores paints with these too
Alternia.register(MAKE)
for name, sky in SKY do Alternia.paint(name, sky, LAND[name], FAR[name]) end
return true
