--[[ The Veil: the belt of meteors that hangs between the Lands and Derse. Client only, nothing here collides.

What the panels show (page numbers are the comic's own):
- Black sky with no stars, and grey meteors in every size: lumpy balls covered in craters, each crater a dark rim round a
  paler floor, with pale blocks and slabs half sunk in them (3667, 3668). Skaia is a small blue dot (3802).
- The lab stands on top of one: a heap of pale boxes, the biggest with a round spirograph seal on its wall (3668).
- Inside: ribbed columns coming down into glass tanks with chess pieces growing in them, screw-top jars with small
  carapacians, tanks of green slime (3671, 3673, 3789, 3790); a terminal shaped like Sburb's house, four screens in it,
  fat ribbed pipes either side (3676); round transportalizer pads with a star of triangles (3669, 3670).
- One meteor has a green temple in a crater: steps up the front, a frog on top, thin pillars round it (3809-3813).
- The trolls' meteor carries a dark grey city, all boxes, and more boxes stuck to its sides (4643).

The pieces go through client/Moons' kit like Alternia's, in the realm "veil", and their colours are mixed the same way. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Moons = require(script.Parent.Moons)
local Alternia = require(script.Parent.Alternia)

local Veil = {}
local V, CF, A, hex, TAU = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2
local sin, cos, rad = math.sin, math.cos, math.rad
local MAKE = {}

local GREY = { base = hex("7E7E7E"), low = hex("707070"), rim = hex("4C4C4C"), floor = hex("8E8E8E"), dim = hex("666666") }
local DARK = { base = hex("5A5A5A"), low = hex("505050"), rim = hex("363636"), floor = hex("666666"), dim = hex("484848") }
Moons.TONE.veil = { front = hex("A8A8A8"), side = hex("868686"), rim = hex("BEBEBE"), top = hex("C8C8C8"), dark = hex("3C3C3C") }

------------------------------------------------------------------ meteors, drawn 100 across
--[[ One crater, as drawn: a dark ring, a paler floor, and a crescent of shade inside the lip nearest the light. on(u, v, lift) gives the
place on the surface at u, v from the crater's middle; r its radius in the same measure; lx, ly which way the light comes from. ]]
local function crater(k, on, r, tone, lift, core, lx, ly, big)
	local n, m = big and 20 or 12, big and 2 or 1
	local function ring3(cx, cy, r0, r1, l0, l1, col)
		for i = 0, n - 1 do
			local a, b = i / n * TAU, (i + 1) / n * TAU
			local p, q = on(cx + cos(a) * r1, cy + sin(a) * r1, l1), on(cx + cos(b) * r1, cy + sin(b) * r1, l1)
			if r0 <= 0 then k:face(core, col, on(cx, cy, l0), p, q)
			else k:face(core, col, on(cx + cos(a) * r0, cy + sin(a) * r0, l0), p, q, on(cx + cos(b) * r0, cy + sin(b) * r0, l0)) end
		end
	end
	ring3(0, 0, r * 0.84, r, lift * 1.6, 0, tone.rim)
	for j = 1, m do
		ring3(0, 0, r * 0.84 * (j - 1) / m, r * 0.84 * j / m, lift, lift, tone.dim)
		ring3(-lx * r * 0.13, -ly * r * 0.13, r * 0.7 * (j - 1) / m, r * 0.7 * j / m, lift * 1.4, lift * 1.4, tone.floor)
	end
end
local function meteor(k, seed, n, tone, squash, spare) -- spare(dir): true where no crater may go
	local rng, s = Random.new(seed), k.s
	local craters = {}
	for i = 1, 700 do
		if #craters >= (n > 50 and 52 or 30) then break end
		local d, r = rng:NextUnitVector(), #craters < (n > 50 and 9 or 7) and rng:NextNumber(0.26, 0.42) or rng:NextNumber(0.07, 0.2)
		local ok = not (spare and spare(d))
		for _, c in craters do if math.acos(math.clamp(c.d:Dot(d), -1, 1)) < (c.r + r) * 0.96 then ok = false break end end
		if ok then table.insert(craters, { d = d, r = r }) end
	end
	local light = V(-0.5, 0.6, -0.4).Unit
	local function at(d)
		local r = 50 * (1 + 0.1 * math.noise(d.X * 1.3 + seed, d.Y * 1.3, d.Z * 1.3) + 0.05 * math.noise(d.X * 3, d.Y * 3 + seed, d.Z * 3))
		return V(d.X * r * squash.X, d.Y * r * squash.Y, d.Z * r * squash.Z)
	end
	local rows, m = {}, n // 2
	for i = 0, m do
		rows[i] = {}
		for j = 0, n - 1 do
			local a, b = i / m * math.pi, j / n * TAU
			table.insert(s.P, at(V(sin(a) * cos(b), cos(a), sin(a) * sin(b))))
			table.insert(s.core, Vector3.zero)
			rows[i][j] = #s.P
		end
	end
	for i = 0, m - 1 do
		for j = 0, n - 1 do
			local j2 = (j + 1) % n
			local a, b = (i + 0.5) / m * math.pi, (j + 0.5) / n * TAU
			local d = V(sin(a) * cos(b), cos(a), sin(a) * sin(b))
			local col = d:Dot(light) > -0.25 and tone.base or tone.low
			table.insert(s.T, { rows[i][j], rows[i][j2], rows[i + 1][j], c = col })
			table.insert(s.T, { rows[i][j2], rows[i + 1][j2], rows[i + 1][j], c = col })
		end
	end
	for _, c in craters do
		local q = CFrame.lookAt(Vector3.zero, c.d, math.abs(c.d.Y) > 0.9 and V(1, 0, 0) or V(0, 1, 0))
		local l = q:VectorToObjectSpace(light)
		local w = math.max(math.sqrt(l.X * l.X + l.Y * l.Y), 0.01)
		crater(k, function(u, v, lift)
			local d = (q * V(u, v, -1)).Unit
			return at(d) + d * lift
		end, math.tan(c.r), tone, 0.55, Vector3.zero, l.X / w, l.Y / w, c.r > 0.22)
	end
	return rng, at
end
local function stand(p, d, spin) -- upright on a meteor at p
	local side = math.abs(d.Y) > 0.9 and V(1, 0, 0) or V(0, 1, 0)
	return CFrame.lookAt(p, p + d:Cross(side), d) * A(0, spin or 0, 0)
end
local function slabs(k, rng, at, n, front, top, side, big)
	for i = 1, n do
		local d = rng:NextUnitVector()
		k:box(stand(at(d) * 0.97, d, rng:NextNumber(0, 6)) * A(rng:NextNumber(-0.25, 0.25), 0, rng:NextNumber(-0.25, 0.25)), rng:NextNumber(6, 13) * big, rng:NextNumber(4, 8) * big, rng:NextNumber(4, 6) * big, i % 2 == 0 and front or side, 1, top)
	end
end
for i, squash in { V(1, 0.9, 1.04), V(0.94, 1.06, 0.96), V(1.08, 0.86, 0.94) } do
	MAKE["rock" .. i] = function(k)
		local rng, at = meteor(k, i * 17, 32, i == 2 and DARK or GREY, squash)
		slabs(k, rng, at, 5, hex("A4A4A4"), hex("BCBCBC"), hex("8A8A8A"), 1)
		return V(100, 100, 100)
	end
end

function MAKE.trollcity(k) -- (4643)
	local rng, at = meteor(k, 88, 72, GREY, V(1, 0.94, 1), function(d) return d.Y > 0.82 end)
	local a, b, c = hex("343434"), hex("404040"), hex("2A2A2A")
	slabs(k, rng, at, 26, a, b, c, 1.15)
	for i, q in { { 0, 0, 18, 26, 16 }, { -9, 3, 9, 38, 9 }, { 7, 2, 11, 33, 10 }, { 15, -3, 8, 20, 9 }, { -17, -2, 9, 17, 10 }, { -2, -9, 12, 15, 8 }, { 10, -9, 8, 12, 7 }, { 22, 4, 7, 24, 7 }, { -24, 4, 7, 11, 8 }, { 3, 8, 12, 29, 8 }, { -10, -8, 7, 21, 6 } } do
		k:box(CF(q[1], 41, q[2]) * A(0, i % 3 * 0.12, 0), q[3], q[4], q[5], i % 2 == 0 and a or b, 1, c)
		k:box(CF(q[1] + 1, 41 + q[4], q[2]), q[3] * 0.5, 2.6, q[5] * 0.5, c, 1, b)
	end
	return V(100, 130, 100)
end

function MAKE.templerock(k) -- (3809-3813)
	local rng, at = meteor(k, 31, 72, GREY, V(1.04, 0.92, 1), function(d) return d.Y > 0.62 end)
	slabs(k, rng, at, 4, hex("A4A4A4"), hex("BCBCBC"), hex("8A8A8A"), 0.9)
	local g, l, d = hex("2E7A08"), hex("45A010"), hex("1C5404")
	k:round(CF(0, 39, 0), { { 0, 30, GREY.rim }, { 5, 31, GREY.floor }, { 5.2, 27, GREY.dim }, { 2.6, 25, GREY.dim } }, 28)
	k:round(CF(0, 41, 0), { { 0, 23, d }, { 1.6, 23, l }, { 1.7, 4, l } }, 24) -- the lily it stands on
	for i = 0, 4 do -- the tower, and its steps
		local w = 17 - i * 2.9
		k:box(CF(0, 42 + i * 6, 0), w, 6, w, i % 2 == 0 and g or d, 0.86, l)
		k:box(CF(0, 47 + i * 6, 0), w * 0.95, 1, w * 0.95, l, 1.04)
		for j = 0, 3 do k:box(CF(0, 42 + i * 6 + j * 1.5, -w * 0.5 - 1.8 + j * 0.5), 4, 1.5, 3, j % 2 == 0 and l or g) end
	end
	k.s:blob(CF(0, 75, 0.4), 4, 2.9, 4.4, 14, 0.1, nil, l) -- the frog
	k.s:blob(CF(0, 76.4, -2.6), 3.4, 1.9, 2.6, 14, 0, nil, l)
	for s = -1, 1, 2 do
		k.s:blob(CF(s * 2, 78, -2.8), 1.1, 1.1, 1.1, 10, 0, nil, hex("DCE8C0"))
		k.s:blob(CF(s * 3.8, 73.6, 0.8), 1.8, 1.8, 2.8, 10, 0, nil, g)
	end
	for i = 0, 11 do
		local a = (i + 0.5) / 12 * TAU
		k:round(CF(cos(a) * 20, 42, sin(a) * 20), { { 0, 1.3, d }, { 1, 0.8, g }, { 7, 0.8, l }, { 7.6, 1.2, g }, { 8.2, 0.7, g }, { 15, 0.7, l }, { 15.8, 1.3, d }, { 17, 1.3, l } }, 8)
	end
	return V(104, 130, 100)
end

------------------------------------------------------------------ the lab and what is in it
local function ring(k, cf, r0, r1, n, col) -- a flat ring lying on a wall that faces -Z
	for i = 0, n - 1 do
		local a, b = i / n * TAU, (i + 1) / n * TAU
		k:face(cf * V((r0 + r1) / 2 * cos((a + b) / 2), (r0 + r1) / 2 * sin((a + b) / 2), 5), col, cf * V(cos(a) * r0, sin(a) * r0, 0), cf * V(cos(a) * r1, sin(a) * r1, 0), cf * V(cos(b) * r1, sin(b) * r1, 0), cf * V(cos(b) * r0, sin(b) * r0, 0))
	end
end
function MAKE.lab(k)
	local a, b, c, d = hex("A8A8A8"), hex("8A8A8A"), hex("C4C4C4"), hex("6E6E6E")
	for i, q in { -- { x, y, z, width, height, depth }
		{ 0, 0, 2, 50, 12, 24 }, { -17, 0, -4, 20, 17, 18 }, { 18, 0, -3, 18, 14, 20 }, { 3, 12, 1, 30, 25, 20 }, { -13, 17, 3, 14, 15, 14 }, { 20, 14, 3, 13, 11, 13 },
		{ -4, 37, 3, 16, 12, 13 }, { 9, 37, 4, 11, 7, 12 }, { -20, 32, 5, 9, 7, 9 }, { -6, 49, 4, 9, 8, 8 }, { 25, 25, 5, 7, 6, 7 }, { -28, 0, 5, 9, 9, 11 }, { 28, 0, 4, 10, 7, 12 } } do
		k:box(CF(-q[1], q[2], q[3]), q[4], q[5], q[6], i % 3 == 0 and b or a, 1, c)
		k:box(CF(-q[1] - q[4] / 2 + 0.6, q[2], q[3] - 0.15), 1.4, q[5] - 0.1, q[6], d) -- the shaded corner
	end
	local s = CF(-3, 25, -9.2) -- the seal
	ring(k, s * CF(0, 0, 0.02), 0, 7.6, 32, c)
	ring(k, s * CF(0, 0, -0.1), 6.9, 7.6, 32, d)
	for i = 0, 9 do local t = i / 10 * TAU ring(k, s * CF(cos(t) * 3.3, sin(t) * 3.3, -0.12 - i * 0.012), 2.95, 3.3, 20, i % 2 == 0 and d or b) end
	for i = 0, 2 do k:box(CF(0, i * 0.8, -12 + i * 1.2), 16 - i * 2, 0.8, 6, i % 2 == 0 and c or b) end
	k:box(CF(0, 2.4, -10.2), 9, 9.4, 1, d) k:box(CF(0, 2.4, -10.4), 6.6, 8, 1, hex("2A2A2A")) k:box(CF(0, 2.4, -10.5), 0.4, 8, 1, d)
	for i, x in { -21, -14, 14, 20 } do k:strip(CF(-x, 6, i < 3 and -13.1 or -13.1), 3.4, 4.6, d) k:strip(CF(-x, 6.5, -13.2), 2.5, 3.6, hex("D8D8D8")) end
	for q = -1, 1, 2 do -- the pipes that run up its sides
		k.s:tube({ V(q * 26, 0, -6), V(q * 27, 12, -8), V(q * 23, 22, -9), V(q * 13, 27, -9), V(q * 8, 34, -6) }, { 2.2, 2.2, 2.2, 2.2, 2.2 }, 10, 1, { b, c, b, c, b })
	end
	k:round(CF(6, 57, 4), { { 0, 0.6, d }, { 9, 0.3, d } }, 6)
	k.s:blob(CF(6, 67, 4) * A(0.9, 0, 0), 4, 4, 0.8, 14, 0, nil, c)
	return V(60, 58, 34)
end

local function ribs(list, y, h, r, n, a, b)
	for i = 0, n - 1 do
		local t = y + i / n * h
		table.insert(list, { t, r, a }) table.insert(list, { t + h / n * 0.62, r, b }) table.insert(list, { t + h / n * 0.66, r * 0.93, b })
	end
	table.insert(list, { y + h, r * 0.93, a })
end
function MAKE.tank(k) -- 30 tall; the glass and what is in it belong to the server
	local a, b, c = hex("7A7A7A"), hex("555555"), hex("949494")
	local foot, head = { { 0, 5.4, b }, { 1, 5.4, a }, { 1.4, 4.9, c }, { 2.6, 4.9, b } }, { { 18.4, 4.6, b } }
	table.insert(foot, { 3, 4.5, b })
	ribs(head, 18.6, 11.4, 4.9, 8, a, b)
	k:round(CF(), foot, 18) k:round(CF(), head, 18)
	for i = 0, 5 do -- cables down through the glass, and four rails outside it
		local t = i / 6 * TAU
		k.s:tube({ V(cos(t) * 2.4, 18.6, sin(t) * 2.4), V(cos(t) * 2.8, 14, sin(t) * 2.8), V(cos(t + 0.6) * 1.2, 10.4, sin(t + 0.6) * 1.2) }, { 0.16, 0.16, 0.12 }, 5, 1, { b, b })
		if i < 4 then local u = (i + 0.5) / 4 * TAU k:box(CF(cos(u) * 4.8, 2.6, sin(u) * 4.8), 0.5, 16.2, 0.5, c) end
	end
	return V(11, 30, 11)
end
function MAKE.jar(k) -- 10 tall
	local a, b, c = hex("8A8A8A"), hex("5E5E5E"), hex("A2A2A2")
	k:round(CF(), { { 0, 3.1, b }, { 0.7, 3.2, a }, { 0.9, 2.9, a } }, 16)
	k:round(CF(), { { 8.5, 2.7, b }, { 8.7, 3, a }, { 9.1, 3, b }, { 9.2, 2.8, b }, { 9.3, 3, a }, { 9.8, 3, c }, { 10, 2.6, c } }, 16)
	return V(6.4, 10, 6.4)
end
function MAKE.slab(k)
	local a, b, c = hex("A4A4A4"), hex("868686"), hex("BEBEBE")
	k:box(CF(0, -2, 0) * A(0.1, 0, 0.22), 16, 11, 8, a, 1, c) k:box(CF(-6, -2, -3) * A(-0.12, 0.3, -0.3), 8, 9, 7, b, 1, c) k:box(CF(7, -2, 3) * A(0, 0.5, 0.1), 7, 7, 8, b, 1, a)
	return V(20, 10, 14)
end
function MAKE.pad(k)
	local a, b, c = hex("5E5E5E"), hex("444444"), hex("9A9A9A")
	k:round(CF(), { { 0, 5.5, b }, { 0.5, 5.5, a }, { 0.55, 4.8, b }, { 1, 4.8, a }, { 1.05, 0.1, a } }, 24)
	local up = CF(0, 1.16, 0) * A(math.pi / 2, 0, 0) -- a star of triangles
	for i = 0, 2 do
		local q = up * A(0, 0, i / 9 * TAU)
		for j = 0, 2 do
			local p, r = j / 3 * TAU, (j + 1) / 3 * TAU
			local u, w = V(cos(p) * 4.2, sin(p) * 4.2, 0), V(cos(r) * 4.2, sin(r) * 4.2, 0)
			local nn = (u + w).Unit * 0.16
			k:face(q * ((u + w) / 2 + V(0, 0, 4)), c, q * (u + nn), q * (w + nn), q * (w - nn), q * (u - nn))
		end
	end
	return V(11, 1.2, 11)
end
function MAKE.terminal(k) -- the house from Sburb's sign, a screen in every pane (3676)
	local a, b, c, d = hex("8C8C8C"), hex("6A6A6A"), hex("A8A8A8"), hex("2C2C30")
	k:prism(CF(0, 0, -2), { { -6, 0 }, { 6, 0 }, { 5.2, 9.6 }, { -5.2, 9.6 } }, 5, a, b)
	k:prism(CF(0, 9.4, -2.8), { { -7.4, 0 }, { 7.4, 0 }, { 7, 1.2 }, { 0, 4.4 }, { -7, 1.2 } }, 6.6, c, b)
	k:box(CF(3.6, 11, 0), 2, 3.4, 2, a, 1, c)
	for x = -1, 1, 2 do for y = 0, 1 do
		local w = y == 0 and 2.5 or 2.3
		k:prism(CF(0, 0.8 + y * 4.3, -2.2), { { x * 0.3, 0 }, { x * w * 2, 0 }, { x * w * 1.94, 3.8 }, { x * 0.3, 3.8 } }, 0.3, d, d)
		if (x + y) % 2 == 0 then k:glow(function() k:strip(CF(-x * 2.3, 1.6 + y * 4.3, -2.3), 2.6, 2, hex("585858")) end) end
	end end
	for x = -1, 1, 2 do for y = 0, 1 do -- its pipes
		local pts, r, col = {}, {}, {}
		for i = 0, 6 do pts[i + 1] = V(x * (5.4 + i * 0.9), 6.8 - y * 4 - (i / 6) ^ 2 * (6.4 - y * 4), 0.5) r[i + 1] = 1.1 col[i + 1] = i % 2 == 0 and c or b end
		k.s:tube(pts, r, 10, 1, col)
	end end
	return V(22, 14, 7)
end

------------------------------------------------------------------ the sky, and the ground: the top of the meteor you are on
function MAKE.sky(k)
	local rng = Random.new(612)
	k:grade({ { -30, "020203" }, { 30, "040406" }, { 90, "020203" } }, 2, 1, -88)
	local belt = {}
	for i = 1, 230 do -- the belt goes all the way round, and thins out away from its middle
		local h, e = rng:NextNumber(0, 360), (rng:NextNumber() ^ 1.7) * (i % 2 == 0 and 42 or -38)
		e += 9 * sin(rad(h) + 0.6)
		table.insert(belt, { h, e, rng:NextNumber(0.2, 1) ^ 2.4 * 3 + 0.2 })
	end
	table.sort(belt, function(a, b) return a[3] < b[3] end)
	for i, q in belt do
		local s, c = q[3], cos(rad(q[2]))
		local dim = 0.35 + 0.65 * math.min(s / 1.6, 1)
		local function col(x) return Color3.new(x * dim, x * dim, x * dim) end
		local function disc(dx, dy, r, tone, r2, n, wob)
			local pts = {}
			for j = 1, n do local a = j / n * TAU local d = r * (1 + (wob or 0) * sin(a * 3 + i)) pts[j] = { q[1] + (dx + cos(a) * d) / c, q[2] + dy + sin(a) * d } end
			k:patch(r2, tone, table.unpack(pts))
		end
		local near = 990 - i * 0.1
		disc(0, 0, s * 1.1, col(0.24), near, 11, 0.07) disc(0, 0, s, col(0.42), near - 1.2, 11, 0.07)
		if s > 0.6 then for j = 1, 4 do local a = i + j * 1.7 disc(cos(a) * s * 0.52, sin(a) * s * 0.52, s * (0.14 + j * 0.04), col(0.27), near - 4, 9) disc(cos(a) * s * 0.52, sin(a) * s * 0.52, s * (0.1 + j * 0.04), col(0.48), near - 5, 9) end end
		if s > 0.5 and i % 2 == 0 then k:stroke(near - 6, q[1], q[2], { { -s * 0.4, s * 0.5, s * 0.34 }, { s * 0.1, s * 0.66, s * 0.34 } }, "8A8A8A") end
	end
	local function skaia(r, size, tone) local pts = {} for j = 1, 20 do local a = j / 20 * TAU pts[j] = { -17 + cos(a) * size, 31 + sin(a) * size } end k:patch(r, hex(tone), table.unpack(pts)) end
	skaia(930, 1.7, "123E6E") skaia(928, 1.1, "3C9CE8") skaia(926, 0.5, "C8ECFF")
	return V(2000, 2000, 2000)
end
local BALL = 330
local PITS = { { 168, 60, 34 }, { -172, -40, 38 }, { 80, 172, 40 }, { -100, 165, 34 }, { 172, -90, 38 }, { -66, -172, 38 }, { 46, -168, 28 }, { -166, 70, 30 }, { -8, 168, 30 }, { 214, -10, 20 } }
function MAKE.land(k)
	local function height(x, z, d) -- flat as far as the solid floor goes, then away over the edge
		local sq = 115 * d / math.max(math.abs(x), math.abs(z), 1)
		local f = math.clamp((d - sq) / (BALL * 0.99 - sq), 0, 1)
		return -210 * (1 - math.sqrt(1 - f * f))
	end
	k:land(height, function(x, z, y, d)
		return math.noise(x * 0.012, z * 0.012, 4) > 0.05 and GREY.low or GREY.base
	end, BALL * 0.99)
	for _, p in PITS do
		crater(k, function(u, v, lift)
			local x, z = p[1] + u, p[2] + v
			return V(x, height(x, z, math.sqrt(x * x + z * z)) + lift * 4, z)
		end, p[3], GREY, 0.5, V(p[1], -400, p[2]), -0.9, -0.4, true)
	end
	for i, q in { { -46, 26, 24 }, { 52, -16, 30 }, { 24, 70, 15 }, { -66, -46, 18 }, { 74, 52, 20 }, { -20, -34, 9 }, { -82, 76, 17 }, { 22, -58, 11 }, { 66, -74, 13 }, { -30, 84, 8 } } do -- craters, worn flat enough to fight on
		local x, z, r = q[1], q[2], q[3]
		k:mark(x, z, r * 0.88, r, "4C4C4C", 0.07 + i * 0.004, 0.02)
		k:mark(x, z, 0, r * 0.88, "8E8E8E", 0.06 + i * 0.004, 0.02)
		k:mark(x - r * 0.2, z, 0, r * 0.6, "868686", 0.065 + i * 0.004, 0.02)
	end
	return V(2 * BALL, BALL, 2 * BALL)
end

for name, make in MAKE do
	Moons.MAKE[name] = function(k)
		local size, seen = make(k), {}
		local mix = name == "sky" and Alternia.glowing or Alternia.lit
		for _, t in k.s.T do
			local key = t.c:ToHex()
			seen[key] = seen[key] or mix(t.c)
			t.c = seen[key]
		end
		return size
	end
end

--[[ Everything round the floor. C: the floor's centre; still(): false once the player has moved on; bob(part, height, speed, spin) sets
something drifting. Yields. Returns false when this device won't have meshes. ]]
function Veil.round(C, parent, rng, still, bob)
	local function put(piece, cf, k)
		if not still() then error("left", 0) end
		return Moons.put("veil", piece, C * cf, k or 1, parent)
	end
	local sky = put("sky", CF())
	if not sky then return false end
	sky.Material = Enum.Material.Neon
	put("land", CF())
	local function at(h, d, y) h = rad(h) return CF(sin(h) * d, y, -cos(h) * d) end
	put("trollcity", at(40, 460, 34) * A(0.12, 0.6, -0.16), 1.9)
	put("templerock", at(-42, 400, 6) * A(0.16, -0.5, 0.12), 1.6)
	for i = 1, 40 do
		local h, d, s = i * 137.5 % 360, rng:NextNumber(230, 720), rng:NextNumber(0.08, 0.5)
		local y = (i * 0.7549 % 1 - 0.42) * 420
		if (math.abs((h + 180) % 360 - 180) < 26 and y > 10 and y < 150) or (d < 330 + s * 50 and y < -40) or (d < 520 and y < 200 and (math.abs(h - 40) < 16 or math.abs(h - 318) < 18)) then continue end -- keep the lab and the two big neighbours in the clear, and out of the ground
		local p = put("rock" .. i % 3 + 1, at(h, d + s * 60, y) * A(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0), s * (d > 450 and 1.7 or 1))
		if p and i % 3 == 0 then bob(p, 5, 0.12, 0.02) end
	end
	return true
end

return Veil
