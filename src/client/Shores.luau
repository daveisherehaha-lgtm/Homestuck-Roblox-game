--[[ Light and Rain, Heat and Clockwork, Tombs and Krypton and the Dream Bubble, painted from the comic on client/Alternia's kit. The first two are done twice:
as floors of a session, and as the places you walk about in (server/Lands), which share everything but what lies on the ground. Client only, nothing collides.
Panels (page numbers are the comic's own), and what each one shows:
- lolar (3423, 3488, 8249, 8250): bright day. A pale blue sky with light slanting through it, heaped yellow clouds edged in pink, each raining a few
  threads of colour; white chalk in smooth humps on ochre cliffs; the rain running off them in ribbons; a sea marbled cyan, blue, grey and lime.
- lohac (4639, 4640, 4675, 5099): a black floor ruled in orange, gratings with the red showing through, dark pillars of the market's figures standing in
  cogs, a black board of grist. Outside, grey stone, a flat red sea, black smoke. Dave on it (4924): gears, lava, skeletal skyscrapers melting.
- lotak and dreambubble: at their own headings below. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Paint = require(Shared.Paint)
local B = require(Shared.Builders)
local Moons = require(script.Parent.Moons)
local Alternia = require(script.Parent.Alternia)
require(script.Parent.TrollLands)
require(script.Parent.Homes) -- the cog in the sky, turned shapes and beams
require(script.Parent.Houses) -- Rose's house

local V, CF, A, hex, TAU, R90 = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2, math.pi / 2
local sin, cos, max, min, abs = math.sin, math.cos, math.max, math.min, math.abs
local ring, flat, sweep, noise, rise = Alternia.ring, Alternia.flat, Alternia.sweep, Alternia.noise, Alternia.rise
local SKY, LAND, FAR, MAKE = {}, {}, {}, {}
local function shine(code) return Paint.glowing(hex(code)) end
local function edge(a) return 1 / max(abs(cos(a)), abs(sin(a))) end -- how much further a square reaches at this angle than a circle

------------------------------------------------------------------ Light and Rain
local OCHRE = { "C0A050", "CCAC56", "B0924A", "BC9C4E" }
local RUN = { "40E0F8", "F8B0F0", "F8F040", "FCFCFC", "08B8F8" } -- the colours the rain comes in
local function blob(k, x, z, a, b, turn, col, y, seed) -- a smooth lopsided pool lying flat
	local pts, n = {}, a > 15 and y > 0 and 40 or 14
	for i = 0, n - 1 do
		local t = i / n * TAU
		local q = 1 + 0.2 * sin(t * 2 + seed) + 0.13 * sin(t * 3 + seed * 2.7)
		local u, w = cos(t) * a * q, sin(t) * b * q
		pts[i] = V(x + u * cos(turn) - w * sin(turn), y, z + u * sin(turn) + w * cos(turn))
	end
	for i = 0, n - 1 do k:face(V(x, y - 40, z), hex(col), V(x, y, z), pts[i], pts[(i + 1) % n]) end
end
local pool_ = blob
local function sea(k, y, r0, from, rng) -- bright as drawn, which only a thing that shines can be here
	local function blob(kit, x, z, a, b, turn, col, ...) pool_(kit, x, z, a, b, turn, shine(col):ToHex(), ...) end
	k:mark(0, 0, r0, 960, shine("20C0F8"):ToHex(), y)
	local function pool(x, z, d, s, i)
		local up, turn, seed = 1 + d * 0.012, rng:NextNumber(0, 6), rng:NextNumber(0, 9)
		if i % 5 < 2 then
			blob(k, x, z, s * 1.14 + 0.8, s * 0.7 + 0.8, turn, "D4F040", y + 0.03 * up, seed) blob(k, x, z, s * 1.08, s * 0.64, turn, i % 2 == 0 and "B4B6BC" or "C4C8D0", y + 0.05 * up, seed)
		elseif i % 5 < 4 then blob(k, x, z, s * 1.2, s * 0.5, turn, i % 2 == 0 and "08A4F0" or "58E8F8", y + 0.02 * up, seed)
		else blob(k, x, z, s * 1.05, s * 0.4, turn, "F0F060", y + 0.03 * up, seed) blob(k, x, z, s, s * 0.34, turn, "28D4F8", y + 0.05 * up, seed) end
	end
	if from < 100 then for i = 1, 130 do local a, d = i * 2.4, math.sqrt(i / 130) * 108 pool(cos(a) * d * min(edge(a), 1.2), sin(a) * d * min(edge(a), 1.2), 0, rng:NextNumber(5, 11), i) end end
	for i = 1, 230 do
		local t = (i / 230) ^ 1.7
		local a, d = i * 2.4, max(from, 128) + 20 + t * 720
		pool(cos(a) * d, sin(a) * d, d, rng:NextNumber(9, 17) + t * 54, i)
	end
	for i = 1, 150 do -- and the light on it, in long scratches
		local t = (i / 150) ^ 1.4
		local a, d = i * 2.399 + 1, max(from, 128) + 24 + t * 760
		sweep(k, cos(a) * d * 0.2, sin(a) * d * 0.2, d * 0.8, a, (16 + t * 50) / d, 0.7 + t * 5, shine(({ "F8F040", "F8C0F0", "FCFCFC", "F8F040" })[i % 4 + 1]):ToHex(), y + 0.08 * (1 + d * 0.012))
	end
end
local function heap(k, rng, r, h, e, s, rain) -- a cloud: pink behind, yellow, lime where it is thin, orange in its folds, a flat white foot, and what falls out of it
	local c = cos(math.rad(e))
	local shape = rng:NextInteger(1, 1e6)
	k:puff(r, h + s * 0.42 / c, e + s * 0.12, s * 1.04, "F8CCF4", Random.new(shape))
	k:puff(r - 1, h, e, s, "F8F000", Random.new(shape))
	k:puff(r - 2, h - s * 1.5 / c, e, s * 0.55, "E4F828", rng)
	for i = 1, 6 do
		local x, y, q = (i - 3.4) * s * 0.95, s * rng:NextNumber(0.3, 1), s * rng:NextNumber(0.16, 0.36)
		k:stroke(r - 4, h, e, { { x - q * 1.6, y, 0.04 }, { x - q * 0.7, y + q * 0.75, q * 0.3 }, { x + q * 0.4, y + q * 0.5, q * 0.42 }, { x + q * 0.8, y - q * 0.5, 0.04 } }, i % 3 == 0 and "D8F020" or "F8B400")
	end
	k:stroke(r - 5, h, e, { { -7.4 * s, -0.06 * s, 0.03 }, { -2 * s, -0.12 * s, 0.24 * s }, { 4 * s, -0.1 * s, 0.2 * s }, { 8.6 * s, 0.1 * s, 0.03 } }, "FCF4FC")
	if not rain then return end
	for i = 1, 20 do
		local x, y = (i / 20 - 0.5) * 6.6 * s, e - 0.1
		local w, stop = rng:NextNumber(0.05, 0.12), rng:NextNumber(-2, e * 0.5)
		while y > stop do
			local l = rng:NextNumber(0.8, 3.4)
			k:stroke(r - 8, h, 0, { { x * c, y, w }, { x * c, y - l, w } }, ({ "FCFCFC", "F8C0F0", "F8F060", "78E8F8", "FCFCFC" })[rng:NextInteger(1, 5)])
			y -= l + rng:NextNumber(0, 0.7)
		end
	end
end
function SKY.lolar(k, rng)
	k:grade({ { -0.6, "40E0F8" }, { 5, "B0ECFA" }, { 12, "A0E4F8" }, { 22, "88D8F8" }, { 36, "74CCF8" }, { 90, "5CC0F6" } }, 0, 1, -24)
	for i = 1, 22 do -- light, slanting
		local h, e, w = i * 16.4 + rng:NextNumber(-4, 4), rng:NextNumber(24, 40), rng:NextNumber(1.4, 5)
		k:stroke(985, h, e, { { 9, 10, w }, { 0, 0, w }, { -9, -10, w }, { -18, -20, w * 0.8 } }, i % 2 == 0 and "B8F0FC" or "9CE2FA")
	end
	for i = 1, 40 do k:puff(972 - i * 0.3, i * 137.5 % 360, -0.6, rng:NextNumber(0.4, 1.1), i % 3 == 0 and "E4F020" or "F4E820", rng) end -- a hedge of them along the horizon
	for i = 1, 15 do heap(k, rng, 960 - i * 9, i * 137.5 % 360, 5 + (i * 0.618 % 1) * 27, rng:NextNumber(1.8, 3.2) + (i * 0.618 % 1) * 2.6, i % 2 == 0) end
	for i = 1, 26 do local h, e, s = rng:NextNumber(0, 360), rng:NextNumber(9, 40), rng:NextNumber(0.14, 0.4) k:patch(820, hex("F8F000"), { h - s, e }, { h, e - s * 0.8 }, { h + s, e }, { h, e + s * 0.8 }) end -- crumbs of cloud
end
local function shore(m, a) return m + 5 * sin(a * 5 + 1) + 3 * sin(a * 11) end -- an edge that isn't straight
function LAND.lolar(k)
	local rng = Random.new(3423)
	k:glow(function() sea(k, -22, 120, 132, rng) end)
	local N, rows = 84, {}
	for i, q in { { 0, -0.1 }, { 15, -0.2 }, { 21, -1.6 }, { 23, -9 }, { 27, -17 }, { 31, -23 } } do
		rows[i] = {}
		for j = 0, N - 1 do
			local a = j / N * TAU
			local r = 115 * min(edge(a), 1.3) + (i == 1 and 0 or shore(q[1], a) + (i > 3 and rng:NextNumber(-2.4, 2.4) or 0))
			if i == 1 then r = 115 * edge(a) elseif i == 2 then r = max(r, 115 * edge(a) + 0.5) end
			rows[i][j] = V(cos(a) * r, q[2], sin(a) * r)
		end
	end
	for i = 1, #rows - 1 do for j = 0, N - 1 do
		local n = (j + 1) % N
		k:face(V(0, i < 3 and -400 or rows[i][j].Y - 20, 0), hex(i < 3 and (j % 7 < 3 and "E4E4E8" or "D8D8DE") or OCHRE[(j * j * 5 // 3) % 4 + 1]), rows[i][j], rows[i][n], rows[i + 1][n], rows[i + 1][j])
	end end
	for i, q in { { -40, 46, 44 }, { 62, 30, 38 }, { -76, -34, 36 }, { 30, -40, 42 }, { 82, -70, 30 }, { -14, 98, 26 }, { -92, 84, 26 }, { 82, 92, 24 }, { -24, -84, 30 } } do -- humps of chalk too low to matter
		blob(k, q[1], q[2], min(q[3], 113 - abs(q[1]) < 10 and 20 or q[3]) * 0.8, q[3] * 0.56, i * 1.3, "CACAD2", 0.02 + i * 0.004, i) blob(k, q[1] - 1.6, q[2] - 1.6, q[3] * 0.72, q[3] * 0.49, i * 1.3, i % 2 == 0 and "F0F0F4" or "E8E8EE", 0.06 + i * 0.004, i)
	end
	for _, pts in { { { 12, -84 }, { 30, -66 }, { 52, -46 }, { 70, -24 }, { 92, -14 }, { 114.8, -12 } }, { { -16, -84 }, { -34, -58 }, { -64, -36 }, { -78, -4 }, { -90, 22 }, { -114.8, 30 } } } do -- where it runs
		for s = 1, 7 do
			local line, off = {}, (s - 4) * 1.5
			for i, p in pts do
				local a, b = pts[max(i - 1, 1)], pts[min(i + 1, #pts)]
				local d = V(b[1] - a[1], 0, b[2] - a[2]).Unit
				local w = 0.45 + 0.55 * (i - 1) / (#pts - 1)
				if i == #pts then d = V(d.X < 0 and -1 or 1, 0, 0) end
				line[i] = { p[1] - d.Z * off * w, p[2] + d.X * off * w, (1.1 + (s * 3 + i) % 3 * 0.34) * w }
			end
			k:glow(function() k:ribbon(line, shine(RUN[(s * 2) % 5 + 1]):ToHex(), 0.12 + s * 0.002) end)
		end
	end
end
function LAND.lolar_walk(k) k:glow(function() sea(k, -0.18, 116, 60, Random.new(3488)) end) end
local function isles(put, at, y)
	for i, q in { { 26, 300, 1.1 }, { -22, 380, 1.5 }, { 58, 420, 1.7 }, { -60, 290, 0.9 }, { -104, 360, 1.4 }, { 98, 330, 1.2 }, { 142, 410, 1.6 }, { -150, 330, 1.2 }, { 8, 620, 2.4 }, { -40, 700, 2.8 }, { 176, 520, 2 } } do put("isle" .. i % 2 + 1, at(q[1], q[2], y) * A(0, i * 1.7, 0), q[3]) end
end
function FAR.lolar(put, at, rng)
	put("spill", CFrame.lookAt(V(112, 0.14, -12), V(200, 0.14, -12)), 1)
	put("spill", CFrame.lookAt(V(-112, 0.14, 30), V(-200, 0.14, 30)), 1)
	put("isle1", at(-36, 262, -22) * A(0, 0.6, 0), 1.7) put("house_rain", at(-36, 262, 2.4) * A(0, -0.5, 0), 0.95) -- Rose's, white in this light (3488)
	isles(put, at, -22)
	ring(rng, 22, 0, 1, function(h, _, i)
		local a = math.rad(h)
		if abs(h) < 16 then return end
		put("chalk" .. i % 3 + 1, CF(sin(a) * 121 * min(edge(a), 1.28), -0.8, -cos(a) * 121 * min(edge(a), 1.28)) * A(0, i * 1.9, 0), rng:NextNumber(0.9, 1.7))
	end)
end
function FAR.lolar_walk(put, at, rng)
	isles(put, at, -0.4)
	ring(rng, 12, 130, 190, function(h, d, i) put("chalk" .. i % 3 + 1, at(h, d, -1) * A(0, i, 0), rng:NextNumber(1, 2.2)) end)
end
for i, list in {
	{ { 0, 0, 7, 7.4, 6 }, { 6.6, 1, 4.6, 4.4, 4.2 }, { -5.8, -1.6, 4, 3, 3.6 } },
	{ { -1, 0, 6, 4.6, 7 }, { 5.4, 2, 4.6, 6.4, 4.4 }, { 1, -5.2, 3.6, 2.4, 3 } },
	{ { 0, 0, 8.4, 3.8, 5.6 }, { -6, 1.4, 4.4, 5.2, 4.2 } },
} do
	MAKE["chalk" .. i] = function(k) -- smooth humps, the light on their shoulders (3488)
		for _, q in list do k.s:blob(CF(q[1], 0, q[2]), q[3], q[4], q[5], 16, 0, nil, hex("D0D0D6")) k:glow(function() k.s:blob(CF(q[1] - q[3] * 0.12, q[4] * 0.16, q[2] - q[5] * 0.12), q[3] * 0.86, q[4] * 0.9, q[5] * 0.86, 16, 0, nil, shine("F4F4F6")) end) end
		return V(18, 7.4, 14)
	end
end
for i = 1, 2 do
	MAKE["isle" .. i] = function(k) -- the same on its ochre cliff
		local N, rows, rng = 26, {}, Random.new(i * 88)
		for r, q in { { -3, 33 }, { 5, 31 }, { 12, 30 }, { 14.4, 31.6 } } do
			rows[r] = {}
			for j = 0, N - 1 do local a = j / N * TAU local d = q[2] * (1 + 0.14 * sin(a * 2 + i) + 0.09 * sin(a * 5 + i * 2)) + (r < 4 and rng:NextNumber(-1.6, 1.6) or 0) rows[r][j] = V(cos(a) * d, q[1], sin(a) * d * 0.8) end
		end
		for r = 1, 3 do for j = 0, N - 1 do local n = (j + 1) % N k:face(V(0, rows[r][j].Y, 0), hex(OCHRE[(j * j * 7 // 3) % 4 + 1]), rows[r][j], rows[r][n], rows[r + 1][n], rows[r + 1][j]) end end
		for j = 0, N - 1 do k:face(V(0, -20, 0), hex("DCDCE2"), rows[4][j], rows[4][(j + 1) % N], V(0, 15, 0)) end
		for j, q in { { -10, 4, 16, 13 }, { 11, -3, 13, 9 }, { 2, 13, 12, 7 }, { -19, -7, 8, 5 }, { 20, 9, 7, 5 } } do
			if j <= (i == 1 and 5 or 4) then k.s:blob(CF(q[1], 14, q[2]), q[3], q[4] * (i == 1 and 0.6 or 1.2), q[3] * 0.8, 16, 0, nil, hex("D0D0D6")) k:glow(function() k.s:blob(CF(q[1] - 1.6, 15.4, q[2] - 1.4), q[3] * 0.86, q[4] * (i == 1 and 0.55 or 1.12), q[3] * 0.68, 16, 0, nil, shine("F4F4F6")) end) end
		end
		return V(66, 28, 54)
	end
end
function MAKE.spill(k) -- the ribbons going over the edge: blue, then pink, then yellow by the time they land
	local path = { { 0, 0 }, { 14, 0 }, { 24, -0.4 }, { 30, -2.4 }, { 33.6, -7 }, { 35.6, -14 }, { 36.6, -22 } }
	for s = 0, 8 do
		local x = (s - 4) * 1.3
		for i = 1, #path - 1 do
			local a, b, w = path[i], path[i + 1], 1 + (i - 1) * 0.07
			local cols = i < 4 and RUN or i == 4 and { "F8B0F0", "40E0F8", "F8C8F4", "FCFCFC" } or i == 5 and { "F8B0F0", "F8E060", "F8C8F4" } or { "F8F040", "F8E020", "FCFCB0" }
			k:glow(function() k:face(V(x, -30, 0), shine(cols[(s * 2 + (i > 3 and 0 or i // 3)) % #cols + 1]), V((x - 0.68) * w, a[2], -a[1]), V((x + 0.68) * w, a[2], -a[1]), V((x + 0.68) * (w + 0.07), b[2], -b[1]), V((x - 0.68) * (w + 0.07), b[2], -b[1])) end)
		end
	end
	return V(10, 22, 37)
end
function MAKE.house_rain(k) return Alternia.lalonde(k) end
function MAKE.shellhouse(k) -- a turtle's shell, made into somewhere to live: plates, a rim, a round door
	local pink, pale, deep, ink = hex("F070C0"), hex("F8A8DC"), hex("C04898"), hex("381830")
	k:turned(CF(), { { 0, 6.9, deep }, { 1.1, 6.9, pale }, { 1.5, 6.2, pink }, { 3.4, 5.6, pink }, { 5, 4.2, pink }, { 6, 2.3, pale }, { 6.4, 0, pale } }, 20)
	local function plate(a, y, r, s) -- five sides, standing off the shell
		local q = CF(sin(a) * r, y, cos(a) * r)
		q = CFrame.lookAt(q.Position, q.Position + V(sin(a) * r, y * 1.1 - 1, cos(a) * r)) * A(-R90, 0, 0)
		k:turned(q, { { -0.3, s, deep }, { 0.16, s * 0.96, deep }, { 0.3, s * 0.74, pale }, { 0.34, 0, y > 5 and pale or pink } }, 6)
	end
	plate(0, 6.3, 0.05, 1.7)
	for i = 0, 5 do plate(i / 6 * TAU + R90 / 3, 4.9, 4.1, 1.5) end
	for i = 0, 9 do local a = i / 10 * TAU + 0.314 if abs((a - math.pi + math.pi) % TAU - math.pi) > 0.5 then plate(a, 2.7, 5.8, 1.35) end end
	k:box(CF(0, 0, -5.4), 4.4, 3.6, 3.4, pale) k.s:tube({ V(-2, 0, -7.1), V(-1.9, 2.6, -7.1), V(-1, 3.9, -7.1), V(1, 3.9, -7.1), V(1.9, 2.6, -7.1), V(2, 0, -7.1) }, { 0.42, 0.42, 0.42, 0.42, 0.42, 0.42 }, 7, 1, { deep, deep, deep, deep, deep, deep })
	k:lancet(CF(0, 0, -7.16), 3.4, 3.8, ink)
	k:glow(function() k:strip(CF(0, 1.9, -7.2), 1.1, 1.1, shine("F8D040")) end)
	k:box(CF(0, 0, -8), 3.4, 0.3, 1.8, hex("D8D8DE"))
	return V(14, 6.6, 15)
end
function MAKE.lighthouse(k) -- white, on a foot of chalk; the light it is all for at the top
	local w, g, pink, deep = hex("F0F0F4"), hex("B8B8C2"), hex("F070C0"), hex("C04898")
	k.s:blob(CF(1.4, 0, 0.6), 7.4, 2.4, 6.6, 14, 0, nil, hex("D0D0D6"))
	k:turned(CF(), { { 0, 4.6, g }, { 1.4, 4.3, g }, { 1.4, 3.9, w }, { 8, 3.5, w }, { 8, 3.7, g }, { 8.8, 3.7, g }, { 8.8, 3.4, w }, { 16, 3, w }, { 16, 3.2, g }, { 16.8, 3.2, g }, { 16.8, 2.95, w }, { 24, 2.6, w }, { 25.6, 4.8, g }, { 26.6, 4.8, g }, { 26.6, 0, g } }, 18)
	for i = 0, 9 do local a = i / 10 * TAU k:beam(V(cos(a) * 4.5, 26.6, sin(a) * 4.5), V(cos(a) * 4.5, 28.6, sin(a) * 4.5), 0.22, g) local b = a + TAU / 10 k:beam(V(cos(a) * 4.5, 28.5, sin(a) * 4.5), V(cos(b) * 4.5, 28.5, sin(b) * 4.5), 0.24, w) end
	k:glow(function() k:turned(CF(0, 26.6, 0), { { 0, 2.3, shine("F8E040") }, { 5, 2.3, shine("F8E040") }, { 5, 0, shine("F8E040") } }, 10) end)
	for i = 0, 4 do local a = i / 5 * TAU k:box(CF(cos(a) * 2.5, 26.6, sin(a) * 2.5), 0.4, 5, 0.4, g) end
	k:turned(CF(0, 31.6, 0), { { 0, 3.6, deep }, { 0.6, 3.6, pink }, { 1.8, 2.7, pink }, { 3, 0.5, pink }, { 4.4, 0.36, deep }, { 5, 0, deep } }, 14)
	for i, y in { 11, 19.4 } do k:lancet(CF(0, y, -3.55 + i * 0.22), 1.1, 2.2, hex("381830")) end
	k:box(CF(0, 0, -4), 3, 5.4, 1.4, g) k:lancet(CF(0, 0.2, -4.76), 2, 4.4, hex("381830"))
	return V(14, 36.6, 13)
end

------------------------------------------------------------------ Heat and Clockwork
local STONE, DARK, INKY = "4A4646", "302C2C", "1A1818"
function SKY.lohac(k, rng)
	k:grade({ { -3.4, "F80000" }, { -1.2, "B00000" }, { 1.4, "740000" }, { 4.5, "540000" }, { 9, "380000" }, { 16, "240000" }, { 26, "120000" }, { 90, "050000" } }, 0.14, 1, -24)
	for i, q in { { -52, 17, 13, 16, "1C0606" }, { 46, 24, 20, 18, "180404" }, { 104, 12, 13, 12, "200606" }, { -112, 21, 19, 16, "1A0404" }, { 162, 15, 16, 14, "1C0606" }, { 14, 11, 8, 12, "240808" }, { -84, 6, 8, 12, "280A0A" }, { 74, 7, 7, 10, "280A0A" }, { -160, 9, 9, 12, "240808" } } do k:cog(985 - i * 9, q[1], q[2], q[3], q[4], q[5], "300000") end
	for i = 1, 13 do -- slabs of smoke, lit from underneath (5099)
		local h, e, s = i * 137.5 % 360, 13 + (i * 0.618 % 1) * 24, rng:NextNumber(0.8, 1.5)
		for j = 0, 6 do
			local w = (17 - j * 2) * s
			local x, y = h + rng:NextNumber(-3, 3) * s, e - j * 0.72 * s
			k:stroke(880 - j - i * 0.1, x, y, { { -w, 0, 0.1 }, { -w * 0.7, 0.05, 0.9 * s }, { w * 0.6, -0.05, 0.9 * s }, { w, 0, 0.1 } }, j % 2 == 0 and "302626" or "241C1C")
			if j % 2 == 1 or j == 6 then k:stroke(878 - j - i * 0.1, x, y - 0.44 * s, { { -w * 0.7, 0, 0.03 }, { -w * 0.1, 0, 0.16 }, { w * 0.6, 0.05, 0.03 } }, "A00808") end
		end
	end
	for i = 1, 170 do -- sparks
		local h, e, s = rng:NextNumber(0, 360), rng:NextNumber(0, 34), rng:NextNumber(0.05, 0.16)
		k:patch(860, hex(i % 3 == 0 and "F8A020" or "F03010"), { h - s, e }, { h, e - s }, { h + s, e }, { h, e + s })
	end
end
local function lava(k, y, rng)
	k:glow(function()
		k:mark(0, 0, 0, 260, shine("F80800"):ToHex(), y) k:mark(0, 0, 260, 960, shine("F80000"):ToHex(), y)
		for i = 1, 130 do
			local t = (i / 130) ^ 1.3
			local a, d = i * 2.4, 170 + t * 720
			sweep(k, cos(a) * d * 0.3, sin(a) * d * 0.3, d * 0.7, a, (24 + t * 70) / d, 1 + t * 8, shine(({ "F84818", "F88018", "B00000", "F84818", "700000" })[i % 5 + 1]):ToHex(), y + 0.4 + t * 2)
		end
	end)
end
local function deck(k, half) -- the ground is one cog: teeth all round, and the lava a long way under them
	local N, core = 96, V(0, -300, 0)
	for j = 0, N - 1 do
		local a, b = j / N * TAU, (j + 1) / N * TAU
		local tooth = j % 6 < 3
		local r = tooth and 186 or 168
		local function p(t, q, y) return V(cos(t) * q, y, sin(t) * q) end
		k:face(core, hex(STONE), p(a, half * edge(a), -0.1), p(b, half * edge(b), -0.1), p(b, 164, -0.1), p(a, 164, -0.1))
		k:face(core, hex(DARK), p(a, 164, -0.1), p(b, 164, -0.1), p(b, r, -0.1), p(a, r, -0.1))
		k:face(V(0, -8, 0), hex(j % 2 == 0 and "241C1C" or "2C2020"), p(a, r, -0.1), p(b, r, -0.1), p(b, r, -15), p(a, r, -15))
		k:face(V(0, -26, 0), hex("5A0C08"), p(a, r, -15), p(b, r, -15), p(b, r - 14, -30), p(a, r - 14, -30))
		if j % 6 == 0 or j % 6 == 3 then k:face(p(a, 177, -8) + (tooth and 1 or -1) * V(-sin(a), 0, cos(a)), hex("201818"), p(a, 168, -0.1), p(a, 186, -0.1), p(a, 186, -15), p(a, 168, -15)) end
		if j % 6 == 1 then k:turned(CF(p((a + b) / 2, 172, -0.1)), { { 0, 2, hex(INKY) }, { 0.5, 1.8, hex("5C5654") }, { 0.7, 0, hex("5C5654") } }, 6) end
	end
	for i = 0, 15 do local a = i / 16 * TAU if edge(a) * half < 146 then sweep(k, 0, 0, 158, a - 0.12, 0.24, 1.4, INKY, 0) end end
end
local function grate(k, x, z, r) -- iron bars, and what is under them (4675)
	k:mark(x, z, 0, r + 1.6, INKY, 0.05) k:mark(x, z, r, r + 1, "5C5654", 0.07)
	k:glow(function()
		for i = -4, 4 do
			local u = i / 4.6 * r
			local w = math.sqrt(r * r - u * u) - 0.6
			for s = -1, 1, 2 do if w > 1.6 then flat(k, x + s * w / 2, z + u, w - 0.8, r * 0.1, 0, shine(i % 2 == 0 and "8C1408" or "A81C0A"):ToHex(), 0.08) end end
		end
	end)
end
function LAND.lohac(k)
	deck(k, 115) lava(k, -70, Random.new(5099))
	k:glow(function() -- ruled in orange, on the slant
		for c = -9, 9 do
			local q = c * 24 + 6
			local x0, x1 = max(-114, q - 114), min(114, q + 114)
			local l = (x1 - x0) * 1.4142
			if l > 8 then for s = -1, 1, 2 do flat(k, (x0 + x1) / 2, s * (q - (x0 + x1) / 2), l, 0.42, s * math.pi / 4, shine("F89018"):ToHex(), s > 0 and 0.03 or 0.035) end end
		end
	end)
	for i, q in { { -44, 36, 15 }, { 56, 14, 12 }, { -70, -44, 13 }, { 40, -56, 14 }, { 82, 76, 11 }, { -88, 88, 10 } } do grate(k, q[1], q[2], q[3]) end
	for i = 0, 17 do local a = i / 18 * TAU flat(k, cos(a) * 25.6, sin(a) * 25.6, 4.4, 4, -a, DARK, 0.045) end -- a wheel let into the middle of it
	k:mark(0, 0, 18, 24, DARK, 0.05) k:mark(0, 0, 0, 5, DARK, 0.05)
	for i = 0, 4 do local a = i / 5 * TAU flat(k, cos(a) * 11, sin(a) * 11, 14, 2.6, -a, DARK, 0.048) end
end
function LAND.lohac_walk(k)
	local rng = Random.new(4640)
	deck(k, 112) lava(k, -70, Random.new(5099))
	k:glow(function() -- the pools between the plates, turning over
		for i = 1, 64 do
			local x, z = (i % 2 * 2 - 1) * rng:NextNumber(34, 96), rng:NextNumber(-96, 96)
			sweep(k, x, z, rng:NextNumber(5, 14), rng:NextNumber(0, 6), rng:NextNumber(1, 2.4), rng:NextNumber(0.6, 2), shine(({ "F84818", "F89018", "B00000" })[i % 3 + 1]):ToHex(), -1.96 + i * 0.0005)
		end
	end)
end
local function works(put, at, turn)
	for i, q in { { 46, 330, 1.7 }, { -78, 400, 2.2 }, { 102, 390, 2.1 }, { -132, 350, 1.8 }, { 168, 460, 2.5 }, { 16, 560, 2.7 }, { -38, 480, 2.2 } } do
		put("skeleton" .. i % 2 + 1, at(q[1], q[2], -72) * A(0, i * 0.4, 0), q[3])
		turn(put("cogwheel", at(q[1] + 9, q[2] - 70, -56 + i % 3 * 30) * A(0, 0.3, 0), q[3] * 0.9), i % 2 == 0 and 0.09 or -0.09)
	end
	for i, q in { { -20, 270, 74, 0.8 }, { 32, 240, 104, 0.62 }, { 76, 290, 60, 0.9 }, { -58, 300, 116, 1 }, { 128, 270, 90, 0.8 }, { -110, 280, 70, 0.8 }, { -168, 300, 100, 0.9 } } do put("hangcog", at(q[1], q[2], q[3]) * A(0.05, i, 0.04), q[4]) end
	for i, q in { { -8, 236 }, { 60, 226 }, { -96, 232 }, { 148, 240 } } do put("ticker", at(q[1], q[2], -70), 2.7) end
end
function FAR.lohac(put, at) works(put, at, Alternia.turning) end
FAR.lohac_walk = FAR.lohac
for i = 1, 2 do
	MAKE["skeleton" .. i] = function(k) -- what is left of a tower: frames, half the floors, all of it running down into the lava
		local rng, c, d, hot = Random.new(i * 4924), hex("2C2020"), hex("1C1414"), hex("A81808")
		local w, floors = i == 1 and 17 or 13, i == 1 and 11 or 14
		local function lean(y) return sin(y * 0.016 + i) * 7 - sin(i) * 7 end
		for x = -1, 1 do for z = -1, 1 do
			if x == 0 and z == 0 then continue end
			local top = floors - rng:NextInteger(0, 5)
			for f = 0, top - 1 do k:beam(V(x * w + lean(f * 13), f * 13, z * w), V(x * w + lean(f * 13 + 13), f * 13 + 13.4, z * w), 2.6 - f * 0.08, f == 0 and hot or f == 1 and hex("601010") or c) end
		end end
		for f = 1, floors do
			local y, gone = f * 13, f > floors - 4
			for s = -1, 1, 2 do
				if not gone or rng:NextNumber() < 0.5 then k:beam(V(-w + lean(y), y, s * w), V(w + lean(y), y + (gone and rng:NextNumber(-5, 2) or 0), s * w), 1.8, d) end
				if not gone or rng:NextNumber() < 0.5 then k:beam(V(s * w + lean(y), y, -w), V(s * w + lean(y), y, w), 1.8, d) end
			end
			if not gone and rng:NextNumber() < 0.6 then k:box(CF(lean(y), y - 0.6, 0), w * 2, 1.2, w * 2, f < 3 and hex("481010") or d) end
			for _ = 1, 2 do -- it hangs off the edges as it goes
				local x, h = rng:NextNumber(-w, w) + lean(y), rng:NextNumber(3, 9)
				k:face(V(x, y - 1, 0), f < 5 and hot or c, V(x - 1.3, y, -w - 0.9), V(x + 1.3, y, -w - 0.9), V(x + 0.3, y - h, -w - 0.9), V(x - 0.3, y - h, -w - 0.9))
			end
		end
		k:turned(CF(), { { -1, w * 1.9, hot }, { 2, w * 1.5, hot }, { 5, w * 1.2, hex("601010") }, { 7, 0, hex("601010") } }, 14)
		return V(w * 2, floors * 13, w * 2)
	end
end
function MAKE.hangcog(k) -- lying flat in the air on a gold chain, red underneath (5099)
	local c, d, under, gold = hex("3A3434"), hex("282020"), hex("880808"), hex("D8A818")
	k:turned(CF(), { { -14, 9, under }, { -5, 20, under }, { -4, 40, d }, { 4, 40, c }, { 4, 31, d }, { 4.6, 31, d }, { 4.6, 0, d } }, 28)
	for i = 0, 15 do local a = i / 16 * TAU k:box(CF(cos(a) * 43, -4, sin(a) * 43) * A(0, -a, 0), 9, 8, 7, c) end
	for i = 0, 4 do local a = i / 5 * TAU k:box(CF(cos(a) * 17, 4.6, sin(a) * 17) * A(0, -a, 0), 24, 1.2, 4, c) end
	k:turned(CF(0, 4.6, 0), { { 0, 6, c }, { 3, 6, c }, { 3, 0, c } }, 12)
	for i = 0, 40 do k:box(CF(0, 7 + i * 7, 0) * A(0, i % 2 * R90, 0), 3.2, 8, 1, gold) end
	return V(90, 20, 90)
end
function MAKE.ticker(k) -- a pillar of the market's figures, going up out of a cog (4640)
	local c, d = hex("3C3838"), hex("282424")
	k:turned(CF(), { { 0, 6.4, d }, { 3.4, 6.4, c }, { 3.4, 5.4, d }, { 4.4, 5.4, c }, { 4.4, 0, c } }, 18)
	for i = 0, 11 do local a = i / 12 * TAU k:box(CF(cos(a) * 6.9, 0, sin(a) * 6.9) * A(0, -a, 0), 2, 3.4, 1.9, c) end
	k:glow(function()
		k:turned(CF(0, 4.4, 0), { { 0, 4, shine("5C1C1C") }, { 38, 4, shine("481414") }, { 38, 0, shine("481414") } }, 20)
		local rng = Random.new(4640)
		for i = 0, 9 do
			local q = CF(0, 0, 0) * A(0, (i + 0.5) / 10 * TAU, 0)
			for j = 0, 46 do
				local w = rng:NextNumber(0.5, 1.9)
				if rng:NextNumber() < 0.86 then k:strip(q * CF((1.9 - w) / 2, 5.4 + j * 0.78, -4.05), w, 0.34, shine(j % 9 == 4 and "F8A088" or "C08078")) end
			end
		end
	end)
	k:turned(CF(0, 42.4, 0), { { 0, 5, d }, { 1.4, 5, c }, { 1.4, 0, c } }, 18)
	return V(16, 43.8, 16)
end
function MAKE.gristboard(k) -- black, and every kind of grist on it, cut like a gem
	k:box(CF(0, 0, 0), 30, 12.4, 1.4, hex("101010")) k:edged(CF(0, -0.3, 0.1), 31, 13, 1.2, hex("282424"), 0.3)
	local cols = { "F8D820", "20C8F0", "C060D8", "30C030", "F04020", "2050E8", "A8A8B0", "F8F8F8", "E060B0", "F09020", "18A890", "8828D0" }
	k:glow(function()
		for r = 0, 3 do for c = 0, 7 do
			local q, col = CF(-12.4 + c * 3.5 + r % 2 * 0.6, 2.3 + r * 2.7, -0.76) * A(0, 0, (r * 3 + c) % 5 * 0.24 - 0.5), hex(cols[(r * 5 + c * 7) % 12 + 1])
			local out = {}
			for i = 0, 5 do local a = i / 6 * TAU out[i] = q * V(cos(a) * 0.86, sin(a) * 1.12, 0) end
			for i = 0, 5 do k:face(q * V(0, 0, 4), Paint.glowing(col:Lerp(i < 2 and Color3.new(1, 1, 1) or Color3.new(), i % 3 * 0.18 + 0.04)), out[i], out[(i + 1) % 6], q * V(0.1, 0.16, -0.3)) end
		end end
	end)
	for x = -1, 1, 2 do k:beam(V(x * 12, 12, 0.6), V(x * 12, 20, 0.6), 0.7, hex("383232")) end
	return V(31, 20, 2)
end

------------------------------------------------------------------ Tombs and Krypton: temple towers to every horizon, close as trees, and a storm over them that never moves on (6: 05634, 05635)
local function fork(k, rng, r, h, e, down, len, w, col, depth) -- lightning, painted: a crooked line that splits
	local pts, x, y = {}, 0, 0
	for i = 0, 7 do
		pts[i + 1] = { x, y, w * (1 - i / 9) + 0.03 }
		if depth > 0 and i > 0 and rng:NextNumber() < 0.42 then fork(k, rng, r, h + x / cos(math.rad(e)), e + y, down + rng:NextNumber(-1.1, 1.1), len * 0.55, w * 0.5, col, depth - 1) end
		local a = down + rng:NextNumber(-0.75, 0.75)
		x += sin(a) * len / 7 y -= cos(a) * len / 7
	end
	k:stroke(r, h, e, pts, col)
end
function SKY.lotak(k, rng)
	k:grade({ { 1, "48C070" }, { 9, "28A050" }, { 17, "209040" }, { 25, "389838" }, { 32, "607828" }, { 39, "8C6420" }, { 47, "A84C10" }, { 58, "C04808" }, { 70, "702808" }, { 90, "301008" } }, 2.6, 5, -24)
	for i = 1, 20 do -- torn cloud, dark above, lit green below
		local h, e, s = i * 137.5 % 360, 30 + (i * 0.618 % 1) * 34, rng:NextNumber(2.6, 5.4)
		for j = 0, 2 do k:stroke(960 - i - j * 0.2, h + j * 3, e - j * 2.2, { { -s * 3, rng:NextNumber(-1, 1), 0.1 }, { -s, 0.6, s * 0.7 }, { s * 1.2, -0.4, s * 0.5 }, { s * 3.4, rng:NextNumber(-1, 1), 0.1 } }, ({ "2A1208", "5A2A0C", "40601C", "E07018" })[(i + j) % 4 + 1]) end
	end
	for i, h in { -150, -96, -38, 34, 88, 140 } do -- where it strikes behind the city, the air goes white
		for j, q in { { 11, 7, "58C880" }, { 7.4, 4.8, "A8E8B8" }, { 4.4, 3, "F0FCF0" } } do k:oval(940 - i - j * 0.3, h, 7, q[1], q[2], i * 0.5, q[3]) end
		fork(k, rng, 925 - i, h + rng:NextNumber(-14, 14), 46, rng:NextNumber(-0.2, 0.2), 40, 0.34, "D8FFF4", 1)
		fork(k, rng, 930 - i, h + rng:NextNumber(-20, 20), 58, rng:NextNumber(-1.2, 1.2), 30, 0.2, "58E8C0", 2)
		fork(k, rng, 930 - i, h + rng:NextNumber(-20, 20), 52, rng:NextNumber(-1.6, 1.6), 26, 0.14, "90D850", 2)
	end
end
function LAND.lotak(k) -- a paved terrace high up among them; past its edge there is only the red at the bottom
	local rng, core = Random.new(5634), V(0, -400, 0)
	local function at(a, q, y) return V(cos(a) * q, y, sin(a) * q) end
	for j = 0, 63 do
		local a, b = j / 64 * TAU, (j + 1) / 64 * TAU
		local function step(y, m0, m1, col, down)
			k:face(core, hex(col), at(a, m0 * edge(a), y), at(b, m0 * edge(b), y), at(b, m1 * edge(b), y), at(a, m1 * edge(a), y))
			k:face(V(0, y - 3, 0), hex(j % 2 == 0 and "143230" or "0F2A29"), at(a, m1 * edge(a), y), at(b, m1 * edge(b), y), at(b, m1 * edge(b), y - down), at(a, m1 * edge(a), y - down))
		end
		step(-0.1, 115, 121, "3A6A62", 6) step(-6.1, 121, 130, "28504C", 9) step(-15.1, 130, 142, "1C3C3A", 60)
	end
	k:glow(function() k:mark(0, 0, 120, 960, shine("481008"):ToHex(), -190) k:mark(0, 0, 120, 330, shine("781C08"):ToHex(), -189) end)
	for i = -5, 5 do for j = -5, 5 do -- flagstones, some of them carved
		local x, z = i * 20.6, j * 20.6
		flat(k, x, z, 19.6, 19.6, 0, ({ "2C524E", "274A47", "315A54" })[(i * 7 + j * 5) % 3 + 1], 0.02)
		if (i * 3 + j * 11) % 7 == 0 and abs(i) < 5 and abs(j) < 5 then
			flat(k, x, z, 15, 15, 0, "1E3E3C", 0.035) flat(k, x, z, 13.6, 13.6, 0, "3A6860", 0.05) flat(k, x, z, 9, 9, math.pi / 4, "1E3E3C", 0.065) flat(k, x, z, 7.4, 7.4, math.pi / 4, "467A70", 0.08) k:mark(x, z, 0, 2, "1E3E3C", 0.095)
		end
	end end
	for i = 1, 12 do -- cracks, with something green a long way down them
		local a, d = i * 2.4, 30 + i * 6.4
		local x, z, t, pts = cos(a) * d, sin(a) * d, rng:NextNumber(0, 6), {}
		for j = 0, 6 do pts[j + 1] = { x, z, 0.9 * (1 - j / 7) + 0.06 } t += rng:NextNumber(-0.9, 0.9) x += cos(t) * 4 z += sin(t) * 4 end
		k:ribbon(pts, "0C2020", 0.11)
		for _, p in pts do p[3] *= 0.4 end
		k:glow(function() k:ribbon(pts, shine("38F088"):ToHex(), 0.12) end)
	end
end
function FAR.lotak(put, at, rng)
	put("perch", at(-26, 250, -190), 1.1) -- where he lives, on its lattice, the one pale thing for miles (05634)
	ring(rng, 34, 152, 205, function(h, d, i) if abs(h) > 9 and abs(h + 26) > 9 then put("shikhara" .. i % 3 + 1, at(h, d, -92), rng:NextNumber(1.4, 1.8)) end end)
	ring(rng, 44, 240, 360, function(h, d, i) if abs(h + 26) > 5 then put("farspire" .. i % 2 + 1, at(h, d, -112), rng:NextNumber(1.9, 2.6)) end end)
	ring(rng, 52, 430, 640, function(h, d, i) put("farspire" .. i % 2 + 1, at(h, d, -140), rng:NextNumber(2.6, 4)) end)
end
for i = 1, 3 do
	MAKE["shikhara" .. i] = function(k) -- storeys under heavy cornices, then the crown: ribbed, curving in to a point, smaller ones clinging to its foot
		local wall, dark, trim, lit = hex(({ "123634", "10302F", "163C38" })[i]), hex("0A2220"), hex("245450"), hex("34726A")
		local r, n, body = ({ 9.6, 8.4, 10.4 })[i], ({ 8, 12, 8 })[i], ({ 9, 11, 7 })[i]
		local list, y = {}, 0
		local step = 62 / body
		for s = 1, body do
			table.insert(list, { y, r, s % 2 == 0 and wall or dark }) table.insert(list, { y + step * 0.72, r, wall })
			table.insert(list, { y + step * 0.74, r * 1.09, trim }) table.insert(list, { y + step * 0.92, r * 1.09, trim }) table.insert(list, { y + step * 0.94, r, dark })
			y += step
		end
		for s = 0, 9 do -- the crown
			local t = s / 9
			local q = r * ((1 - t ^ 1.25) * 0.94 + 0.05)
			table.insert(list, { y + t * 30, q * 1.06, s % 2 == 0 and trim or wall }) table.insert(list, { y + t * 30 + 1.6, q, wall })
		end
		table.insert(list, { y + 33, 1.5, lit }) table.insert(list, { y + 34.4, 0.5, lit }) table.insert(list, { y + 38, 0, lit })
		k:turned(A(0, math.pi / n, 0), list, n)
		for j = 0, 3 do -- the smaller ones, and a rib up every side
			local a = j * R90 + (n == 8 and math.pi / 4 or 0)
			k:turned(CF(cos(a) * r * 0.86, 50, sin(a) * r * 0.86), { { 0, 3.4, wall }, { 10, 3.4, trim }, { 11, 3.8, trim }, { 12, 3.2, wall }, { 18, 2.2, trim }, { 22, 0.7, lit }, { 24, 0, lit } }, 6)
			local q = A(0, j * R90, 0)
			for s = 0, 5 do local t, u = s / 6, (s + 1) / 6 local z0, z1 = r * ((1 - t ^ 1.25) * 0.94 + 0.05) + 0.5, r * ((1 - u ^ 1.25) * 0.94 + 0.05) + 0.5 k:beam(q * V(0, y + t * 30, -z0), q * V(0, y + u * 30, -z1), 1.7 - t, trim) end
			for s = 0, body - 1 do -- balconies, and here and there somebody's light
				local b = q * CF(0, s * step + step * 0.12, -r * 0.93)
				k:strip(b * CF(0, 0, -0.32), r * 0.52, step * 0.46, hex("061413"))
				if (s * 5 + j * 3 + i) % 11 < 2 then k:glow(function() k:strip(b * CF(0, step * 0.06, -0.4), r * 0.3, step * 0.3, shine("30E080")) end) end
			end
		end
		return V(22, 100, 22)
	end
end
for i = 1, 2 do
	MAKE["farspire" .. i] = function(k) -- the same from further off: a jagged edge against the storm is all that is left of the carving
		local a, b, c, list = hex("0C2625"), hex("12302F"), hex("183E3B"), { { 0, 8.8, hex("0C2625") } }
		for s = 1, 9 do table.insert(list, { s * 7 - 1, 8.8, s % 2 == 0 and a or b }) table.insert(list, { s * 7, 9.7, c }) end
		for s = 0, 6 do local t = s / 6 local q = 8.8 * ((1 - t ^ (i == 1 and 1.35 or 1.1)) * 0.94 + 0.05) table.insert(list, { 64 + t * 30, q * 1.08, s % 2 == 0 and c or b }) table.insert(list, { 66 + t * 30, q * 0.94, b }) end
		table.insert(list, { 104, 0, c })
		k:turned(A(0, math.pi / 8, 0), list, 8)
		return V(19, 100, 19)
	end
end
function MAKE.perch(k) -- Dirk's top floors on a lattice that goes red towards the bottom
	local tan, side, roof, steel = hex("BCA48D"), hex("A17E5E"), hex("938474"), hex("8A8A8A")
	for l = 0, 11 do
		local c = steel:Lerp(hex("B03010"), (1 - l / 11) ^ 0.7)
		for s = -1, 1, 2 do
			for _, z in { -1, 1 } do k:box(CF(s * 15, l * 17, z * 15), 2.4, 17.2, 2.4, c) end
			for _, q in { CF(0, 0, s * 15), A(0, R90, 0) * CF(0, 0, s * 15) } do k:beam(q * V(-15, l * 17, 0), q * V(15, l * 17 + 17, 0), 1.5, c) k:beam(q * V(15, l * 17, 0), q * V(-15, l * 17 + 17, 0), 1.5, c) k:beam(q * V(-15, l * 17 + 17, 0), q * V(15, l * 17 + 17, 0), 1.5, c) end
		end
	end
	k:box(CF(0, 204, 0), 48, 19, 40, tan, 1, roof) k:box(CF(-30, 204, -6), 16, 16, 24, side, 1, roof) k:box(CF(-30, 220, -2), 9, 7, 9, tan, 1, roof)
	for i = -1, 1 do k:strip(CF(i * 14, 210, -20.1), 4, 6, hex("7693A1")) end
	k:box(CF(10, 223, 6), 9, 6, 8, steel) k:box(CF(12, 223, -8), 0.9, 34, 0.9, hex("4A4A4A")) for i = 1, 4 do k:box(CF(12, 226 + i * 6, -8), 5 - i, 0.5, 0.5, hex("4A4A4A")) end
	k:glow(function() k:box(CF(12, 257, -8), 1.8, 1.8, 1.8, shine("F83020")) end)
	return V(60, 258, 40)
end
function MAKE.sarcophagus(k) -- the lid not quite shut
	local a, b, c, d = hex("1E4442"), hex("2E5E58"), hex("437C72"), hex("12302E")
	k:box(CF(), 5.6, 0.5, 10.6, d) k:box(CF(0, 0.5, 0), 4.9, 1.9, 9.8, a)
	for z = -3, 3 do for s = -1, 1, 2 do k:box(CF(s * 2.5, 0.6, z * 1.5), 0.3, 1.7, 0.7, b) end end
	for s = -1, 1, 2 do k:strip(CF(0, 0.8, s * 4.94) * A(0, s > 0 and math.pi or 0, 0), 2.6, 1.2, d) k:box(CF(0, 0.9, s * 4.95), 0.9, 0.9, 0.24, c) end
	k:glow(function() k:box(CF(0, 2.4, 0), 4.8, 0.16, 9.7, shine("38F088")) end)
	local lid = CF(0.34, 2.56, -0.2) * A(0, 0.05, 0)
	k:box(lid, 5.6, 0.4, 10.6, b) k:box(lid * CF(0, 0.4, 0), 5, 0.4, 10, c, 0.9)
	k:box(lid * CF(0, 0.8, 0.8), 1.8, 0.24, 5.4, a, 0.8) k:turned(lid * CF(0, 0.8, -3), { { 0, 1, a }, { 0.3, 0.9, a }, { 0.3, 0, a } }, 10) k:box(lid * CF(0, 0.8, -0.9), 3.6, 0.22, 0.8, a, 0.8) -- whoever it is, very simply
	return V(5.8, 3.5, 10.8)
end

------------------------------------------------------------------ the Dream Bubble: several people's memories run together, each with its own ground and its own sky
-- Space, as Calliope dreamt it (7515); the white of a bedroom with a troll's blue tree growing through it (6775, 6777); an orange evening by the water
-- (7287); a green hill with a path on it (5495); plum-coloured rock (7286, 7288). Bearings run from straight ahead, to the right.
local PARTS = {
	{ -72, -4, "space" }, { -4, 62, "white" }, { 62, 132, "dusk" }, { 132, 212, "green" }, { 212, 288, "plum" },
}
local function seam(i, t) return math.rad(PARTS[i][1] + 7 * sin(t * 5 + i * 2) + 4 * sin(t * 11 + i) + t * 5) end -- where one memory stops, t of the way out to the walls
local function which(x, z) -- whose memory is this
	local a = math.atan2(x, -z)
	local t = max(abs(x), abs(z)) / 115
	for i = 1, 5 do
		local from, to = seam(i, t), seam(i % 5 + 1, t) + (i == 5 and TAU or 0)
		for _, q in { a - TAU, a, a + TAU } do if q >= from and q < to then return PARTS[i][3], min(q - from, to - q) * t * 115 end end
	end
end
local SOIL = { space = { "08080C" }, white = { "D4D4D8", "CCCCD2" }, dusk = { "C46A20", "B85A18", "D07C2C" }, green = { "58B848", "4EAC42", "64C452" }, plum = { "7E1C58", "8C2262", "701850" } }
function SKY.dreambubble(k, rng)
	local AIR = {
		space = { { 90, "000004" } }, white = { { 14, "F4F2F2" }, { 34, "ECE6E4" }, { 90, "E0D2CA" } }, dusk = { { 3, "F89038" }, { 9, "F8A830" }, { 18, "F8C028" }, { 90, "F8DC20" } },
		green = { { 6, "B0ECF8" }, { 18, "80DCF8" }, { 90, "58C8F4" } }, plum = { { 5, "C04878" }, { 14, "8C2C68" }, { 26, "601C50" }, { 90, "3C1038" } },
	}
	local function side(i, e) return PARTS[i][1] + 5 * sin(e * 0.09 + i * 2) + 2.5 * sin(e * 0.23 + i) end
	for i = 1, 5 do
		local n, air = 14, AIR[PARTS[i][3]]
		for j = 0, 18 do
			local e0, e1 = -24 + j * 6, -24 + (j + 1) * 6
			local col = air[#air][2]
			for _, q in air do if (e0 + e1) / 2 < q[1] then col = q[2] break end end
			for c = 0, n - 1 do
				local function p(u, e) local a, b = side(i, e), side(i % 5 + 1, e) + (i == 5 and 360 or 0) return { a + (b - a) * u / n, e } end
				k:patch(990, hex(col), p(c, e0), p(c + 1, e0), p(c + 1, e1), p(c, e1))
			end
			k:patch(984, hex("FCFCFC"), { side(i, e0) - 0.35, e0 }, { side(i, e0) + 0.35, e0 }, { side(i, e1) + 0.35, e1 }, { side(i, e1) - 0.35, e1 }) -- the join
		end
	end
	for i = 1, 260 do -- stars in every colour, a drift of them brighter than the rest
		local h, e = rng:NextNumber(-70, -6), rng:NextNumber(-4, 80)
		if i % 2 == 0 then e = 6 + (h + 70) * 0.75 + rng:NextNumber(-7, 7) end
		if h > side(2, e) - 1 or h < side(1, e) + 1 then continue end
		local s = rng:NextNumber(0.06, 0.24)
		k:patch(970, hex(({ "FCFCFC", "78E8F8", "F8A0E0", "A0F060", "F8E070" })[rng:NextInteger(1, 5)]), { h - s, e }, { h, e - s }, { h + s, e }, { h, e + s })
	end
	for i, q in { { -26, 38, 9, 4, "10343C" }, { -20, 44, 6, 3, "1C5058" }, { -34, 31, 7, 3, "381840" }, { -15, 49, 5, 2.4, "183C14" }, { -40, 24, 5, 2, "28123C" } } do k:oval(980 - i * 0.4, q[1], q[2], q[3], q[4], 0.65, q[5]) end
	for i, q in { { 0, 0, 6, "601000" }, { 0, 0, 5.5, "F83008" }, { -1.4, 1.6, 1.6, "981000" }, { 1.8, -0.6, 2, "B01800" }, { -0.6, -2.8, 1.3, "F88820" }, { 2, 2.6, 0.9, "F88820" }, { -3.2, -0.8, 0.9, "701000" } } do k:oval(960 - i, -52 + q[1], 22 + q[2], q[3], q[3] * 0.94, 0, q[4]) end
	for i, q in { { 78, 12, 3 }, { 104, 17, 4 }, { 122, 9, 2.4 } } do k:band(955 - i, q[1], q[2], q[3] * 5, q[3] * 0.4, "F87830", i) end
	for i, q in { { 76, 4 }, { 88, 7 }, { 112, 5 } } do k:patch(950 - i, hex("A83C18"), { q[1] - 5, -3 }, { q[1] + 5, -3 }, { q[1] + 3.4, q[2] }, { q[1] - 3, q[2] + 0.4 }) end -- the rocks on the far shore
	for i, q in { { 150, 13, 3 }, { 176, 20, 4 }, { 200, 11, 2.6 } } do k:puff(950 - i, q[1], q[2], q[3], "F8F8F8", rng) end
	for i, q in { { 226, 14, 4 }, { 252, 22, 5 }, { 276, 12, 4 } } do k:curl(950 - i, q[1], q[2], q[3] * 0.8, "D05C8C", i % 2 * 2 - 1) end
	for i = 1, 26 do -- the skin of the bubble, high up, catching the light
		local h, e = i * 137.5 % 360, 52 + (i * 0.618 % 1) * 24
		k:band(900 - i, h, e, rng:NextNumber(18, 46), rng:NextNumber(0.3, 0.9), ({ "F8B8E8", "A0F0F8", "E8F8A0", "FCFCFC", "D0B8F8" })[i % 5 + 1], i)
	end
end
function LAND.dreambubble(k)
	local rng, T = Random.new(6775), { 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.12, 1.3, 1.55, 1.9, 2.4, 3.1, 4.2, 5.8, 8.2 }
	for i = 1, 5 do
		local what, n = PARTS[i][3], 16
		local cols = SOIL[what]
		local function p(u, t)
			local q = min(t, 1.6)
			local from, to = seam(i, q), seam(i % 5 + 1, q) + (i == 5 and TAU or 0)
			local a = from + (to - from) * u / n
			local out = rise(1.02, 2.4, t) * sin(u / n * math.pi) ^ 0.7
			local r = t <= 1 and t * 115 * edge(a - R90) or 115 * edge(a - R90) + (t - 1) * 115 * (1.4 - 0.4 * edge(a - R90))
			local x, z = sin(a) * r, -cos(a) * r
			local y = what == "green" and out * (26 + 16 * noise(x, z, 0.012, 3)) or what == "dusk" and (t < 3 and out * (9 + 8 * noise(x, z, 0.02, 5)) or -6) or what == "plum" and math.floor(out * (5 + 3 * noise(x, z, 0.012, 9))) * 9 or 0
			return V(x, (t <= 1 and 0.03 or 0) + y, z)
		end
		for j = 1, #T - 1 do for u = 0, n - 1 do
			local a, b, c, d = p(u, T[j]), p(u + 1, T[j]), p(u + 1, T[j + 1]), p(u, T[j + 1])
			local m = (a + c) / 2
			local col = what == "dusk" and T[j] >= 2.4 and (j % 2 == 0 and "2890A0" or "38A8B4") or cols[math.clamp(math.floor((noise(m.X, m.Z, 0.017, i) + 1) * #cols / 2) + 1, 1, #cols)]
			k:face(m - V(0, 60, 0), hex(col), a, b, c, d)
		end end
		for j = 1, 10 do -- the join, drawn white
			local function s(t, w) local a = seam(i, t) local r = t * 115 * edge(a - R90) return V(sin(a) * r + cos(a) * w, 0.07, -cos(a) * r + sin(a) * w) end
			local a, b = (j - 1) / 10, j / 10
			k:glow(function() k:face(V(0, -90, 0), shine("F4F4F8"), s(a, -0.5), s(a, 0.5), s(b, 0.5), s(b, -0.5)) end)
		end
	end
	local function only(what, x, z, gap) local w, d = which(x, z) return w == what and d > (gap or 2) and max(abs(x), abs(z)) < 113 end
	for i = 1, 900 do -- what lies about on each: stars, tufts, pencil strokes, seams in the rock, ripples
		local x, z = rng:NextNumber(-112, 112), rng:NextNumber(-112, 112)
		local what, d = which(x, z)
		if d < 4 then continue end
		if what == "space" then
			local s, c = rng:NextNumber(0.2, 0.7), ({ "FCFCFC", "78E8F8", "F8A0E0", "A0F060", "F8E070" })[i % 5 + 1]
			k:glow(function() flat(k, x, z, s, s, 0.8, shine(c):ToHex(), 0.05) end)
		elseif what == "green" and i % 2 == 0 then flat(k, x, z, rng:NextNumber(0.5, 1.4), rng:NextNumber(0.4, 0.8), i, i % 4 == 0 and "88DC68" or "3C9438", 0.05)
		elseif what == "white" and i % 7 == 0 then flat(k, x, z, rng:NextNumber(2, 6), 0.3, 0.2 + rng:NextNumber(-0.3, 0.3), i % 2 == 0 and "404044" or "9A9AA2", 0.05)
		elseif what == "dusk" and i % 3 == 0 then sweep(k, x, z, rng:NextNumber(4, 9), rng:NextNumber(0, 6), 1.2, rng:NextNumber(0.4, 0.9), i % 2 == 0 and "E09038" or "984410", 0.05) end
	end
	k:glow(function() -- the rings Calliope and hers sat in the middle of
		for i, r in { 13, 21, 31, 44, 60, 78 } do
			for j = 0, 59 do
				local a, b = j / 60 * TAU, (j + 1) / 60 * TAU
				local cx, cz = -58, -78
				if only("space", cx + cos((a + b) / 2) * r, cz + sin((a + b) / 2) * r, 3) then
					local w = 0.8 + i * 0.35
					local function q(t, s) return V(cx + cos(t) * s, 0.06, cz + sin(t) * s) end
					k:face(V(cx, -40, cz), shine("F4F4F8"), q(a, r - w), q(a, r + w), q(b, r + w), q(b, r - w))
				end
			end
		end
	end)
	for i, q in { { 58, -64, 15 }, { 30, -34, 9 } } do -- the discs on her floor (6775)
		if only("white", q[1], q[2], q[3]) then for j = 0, 3 do k:mark(q[1], q[2], q[3] * (1 - j * 0.24) - 0.7, q[3] * (1 - j * 0.24), "8E8E98", 0.06) end end
	end
	for i = 0, 26 do -- the path over the hill
		local t = i / 26
		local x, z = -4 + sin(t * 5) * 16 + t * 6, 34 + t * 80
		if only("green", x, z, 5) then k:mark(x, z, 0, 5.4, "C8B848", 0.06 + i * 0.0004, 0.06) end
	end
	for i = -4, 4 do -- seams in the plum rock, ruled across each other (7288)
		for s = -1, 1, 2 do
			for j = -30, 30 do
				local x, z = -64 + j * 3.2 * 0.8, i * 22 + s * j * 3.2 * 0.6
				if only("plum", x, z, 3) then flat(k, x, z, 3.4, 1.1, -s * 0.6435, "B43478", s > 0 and 0.05 or 0.055) end
			end
		end
	end
end
function FAR.dreambubble(put, at, rng)
	put("bluetree", at(24, 142, 0) * A(0, 0.3, 0), 2.4) put("bluetree", at(50, 170, 0) * A(0, 2.6, 0), 2)
	put("curlstair", at(39, 156, 0) * A(0, 0.4, 0), 2)
	for i, q in { { 76, 230, 1.5 }, { 100, 250, 2 }, { 118, 210, 1.2 } } do put("mesa", at(q[1], q[2], -7) * A(0, i, 0), q[3]) end
	for i = 1, 11 do local h = 136 + i * 6.4 put("bush" .. i % 2 + 1, at(h, 150 + i * 37 % 60, 6), rng:NextNumber(1.6, 3)) end
	for i, q in { { 224, 158, 1.6 }, { 244, 170, 2.2 }, { 266, 160, 1.7 }, { 254, 260, 3.4 }, { 232, 250, 2.8 } } do put("plumrock" .. i % 2 + 1, at(q[1], q[2], -2) * A(0, i * 1.3, 0), q[3]) end
end
function MAKE.bluetree(k) -- 6777: bent blue boughs, blossom in purple handfuls
	local b, d, f, g = hex("5868F0"), hex("3C48C0"), hex("C050F4"), hex("9430D0")
	local rng = Random.new(6777)
	local function bough(from, to, sag, r0, r1, buds)
		local mid = (from + to) / 2 + V(rng:NextNumber(-1, 1), sag, rng:NextNumber(-1, 1))
		k.s:tube({ from, from:Lerp(mid, 0.6), mid, mid:Lerp(to, 0.5), to }, { r0, r0 * 0.86, (r0 + r1) / 2, r1 * 1.1, r1 }, 7, 1, { d, b, b, b, d })
		for i = 1, buds or 0 do
			local p = mid:Lerp(to, rng:NextNumber(0.1, 1.05)) + V(rng:NextNumber(-2, 2), rng:NextNumber(-1.4, 1.6), rng:NextNumber(-2, 2))
			for _ = 1, 3 do k.s:blob(CF(p + V(rng:NextNumber(-0.9, 0.9), rng:NextNumber(-0.7, 0.7), rng:NextNumber(-0.9, 0.9))), rng:NextNumber(0.5, 1), rng:NextNumber(0.4, 0.8), rng:NextNumber(0.5, 1), 7, 0, nil, rng:NextNumber() < 0.6 and f or g) end
		end
	end
	k.s:tube({ V(0, -0.5, 0), V(0.4, 3, 0.2), V(-1, 8, 0), V(-0.4, 13, 0.6), V(1.6, 18, 0) }, { 3, 1.9, 1.6, 1.4, 1 }, 10, 1, { d, b, b, b, b })
	for i = 0, 4 do local a = i * 1.26 k.s:tube({ V(cos(a) * 0.8, 1, sin(a) * 0.8), V(cos(a) * 3.4, 0.4, sin(a) * 3.4), V(cos(a + 0.3) * 6, -0.3, sin(a + 0.3) * 6) }, { 1.1, 0.6, 0.1 }, 6, 1, { d, d, d }) end
	bough(V(-1, 8.6, 0), V(-14, 16, 2), 2.4, 1, 0.24, 6) bough(V(-0.6, 12, 0.4), V(12, 17, -3), 2, 0.95, 0.24, 6) bough(V(1.6, 17.6, 0), V(-7, 26, -2), 1, 0.8, 0.2, 6)
	bough(V(1.6, 17.6, 0), V(11, 25.4, 3), 1, 0.8, 0.2, 6) bough(V(-0.8, 10, 0), V(3, 17, 12), 1.8, 0.8, 0.2, 5) bough(V(-0.4, 14, 0.6), V(-4, 19, -12), 1.6, 0.8, 0.2, 5)
	return V(27, 28, 26)
end
function MAKE.curlstair(k) -- white steps going round and up to nothing (6775)
	local w, g, ink = hex("E8E8EC"), hex("B4B4BC"), hex("7C7C86")
	for i = 0, 13 do
		local a = i / 14 * 3.6
		local q = A(0, a, 0) * CF(0, 0, -8)
		k:box(q, 7, 1.3 + i * 1.3, 2.6, i % 2 == 0 and g or w, 1, w) k:box(q * CF(0, 1.2 + i * 1.3, -1.2), 7.1, 0.16, 0.2, ink)
		k:box(q * CF(3.4, 1.3 + i * 1.3, 0), 0.3, 3.4, 0.3, ink)
		if i < 13 then k:beam(q * V(3.4, 4.7 + i * 1.3, 0), A(0, (i + 1) / 14 * 3.6, 0) * V(3.4, 6 + i * 1.3, -8), 0.5, w) end
	end
	return V(24, 22, 24)
end
function MAKE.mesa(k)
	k:turned(CF(), { { 0, 26, hex("8C3414") }, { 6, 21, hex("A84018") }, { 14, 17, hex("BC5020") }, { 15, 18, hex("8C3414") }, { 24, 15, hex("BC5020") }, { 26, 16, hex("CC6428") }, { 31, 14.4, hex("CC6428") }, { 32, 0, hex("D87C38") } }, 9)
	return V(52, 32, 52)
end
for i = 1, 2 do
	MAKE["plumrock" .. i] = function(k) -- slabs shoved up on edge, a green mop on top of one (7286)
		local rng, cols = Random.new(i * 7286), { "8C2262", "701850", "A82C74", "5C1444" }
		for j = 1, 5 do k:stone(CF(cos(j * 2.4) * j * 1.7, -1, sin(j * 2.4) * j * 1.7) * A(rng:NextNumber(-0.2, 0.2), j, rng:NextNumber(-0.24, 0.24)), 13 - j, (i == 1 and 22 or 15) - j * 1.6, 9 - j * 0.6, cols, rng) end
		for j = 1, 6 do k.s:blob(CF(cos(j) * 3, (i == 1 and 18.6 or 12) + sin(j * 2), sin(j) * 3), 2.4, 1.4, 2.2, 8, 0, nil, hex(j % 2 == 0 and "88A020" or "607814")) end
		return V(24, i == 1 and 21 or 14, 24)
	end
end

for _, n in { "chalk1", "chalk2", "chalk3", "isle1", "isle2", "lighthouse" } do MAKE[n] = Alternia.spread(MAKE[n]) end
LAND.lolar = Alternia.spread(LAND.lolar)
SKY.lolar_walk, SKY.lohac_walk = SKY.lolar, SKY.lohac
Alternia.register(MAKE)
for name, sky in SKY do Alternia.paint(name, sky, LAND[name], FAR[name]) end
return true
