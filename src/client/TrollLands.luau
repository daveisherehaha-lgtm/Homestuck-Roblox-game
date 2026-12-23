--[[ The trolls' ten Lands in the Medium, painted from the comic on client/Alternia's kit. Client only, nothing here collides.
Panels (page numbers are the comic's own), and what each one shows:
- lopah, Pulse and Haze (3959): maroon sky, flat-footed purple cloud, black fangs of rock standing in a bright red sea. His hive wears patches.
- loqam, Quartz and Melody (4089): curved mountains of pale blue quartz, violet flames behind them, a curtain of pink light; her torn-off field.
- losaz, Sand and Zephyr (4248): a yellow sky in long curling strokes, red ridges, dunes marked like a map, dark grass round the hive.
- lobaf, Brains and Fire (4414): black going up into red, S-shaped tongues of flame, brains adrift, the end of the green hivestem.
- lolcat, Little Cubes and Tea (4432): a yellow sky, white mounds with a teapot on every peak, stairs of sugar cubes.
- lotaf, Thought and Flow (4423, 4425): a teal sky of long bright ovals, olive hills with walls on them, a broken grey wall.
- lomat, Maps and Treasure (4272, 4416): sunset over the sea with charts drawn on it, compass roses, magenta rock, jungle on top, bridges.
- locas, Caves and Silence (4177, 4183): a blue cavern, rings in the floor like water, stairs to a round door, falls that shine.
- lotam, Tents and Mirth (4373): stripes of brown light, a striped drum to stand on, tents as big as mountains, lamps, balls with stars.
- lodag, Dew and Glass (4366): rings of white and blue light on black, grass in every direction, striped curls, the castle in its bowl. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Paint = require(Shared.Paint)
local B = require(Shared.Builders)
local Moons = require(script.Parent.Moons)
local Alternia = require(script.Parent.Alternia)

local Lands = {}
local V, CF, A, hex, TAU = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2
local sin, cos, rad, abs, max, min = math.sin, math.cos, math.rad, math.abs, math.max, math.min
local Kit = Moons.Kit
local noise, rise, ring, outline = Alternia.noise, Alternia.rise, Alternia.ring, Alternia.outline
local SKY, LAND, FAR, MAKE = {}, {}, {}, {}
local function shine(code) return Paint.glowing(hex(code)) end -- for what is drawn inside Kit:glow

------------------------------------------------------------------ shapes the kit didn't have
function Kit:oval(r, h, e, a, b, tilt, col, from, to) -- in the sky: a by b degrees; from and to cut it to an arc of a ring b wide
	local pts, c = {}, cos(rad(e))
	for i = 0, 19 do
		local q = i / 20 * TAU
		local x, y = cos(q) * a, sin(q) * b
		pts[i + 1] = { h + (x * cos(tilt) - y * sin(tilt)) / c, e + x * sin(tilt) + y * cos(tilt) }
	end
	self:patch(r, hex(col), table.unpack(pts))
end
function Kit:arc(r, h, e, a, b, from, sweep, w, col) -- a brush line along part of an oval
	local pts, n = {}, math.ceil(abs(sweep) * 5)
	for i = 0, n do
		local t = i / n
		local q = from + sweep * t
		pts[i + 1] = { cos(q) * a, sin(q) * b, w * (sin(t * math.pi) ^ 0.5 * 0.9 + 0.1) }
	end
	self:stroke(r, h, e, pts, col)
end
function Kit:rose(r, h, e, a, b, col) -- a compass rose lying flat in the air
	for _, k in { 1, 0.86, 0.5 } do self:arc(r, h, e, a * k, b * k, 0, TAU, k == 1 and 0.4 or 0.22, col) end
	for i = 0, 15 do
		local q, l = i / 16 * TAU, i % 4 == 0 and 0.98 or i % 2 == 0 and 0.8 or 0.55
		self:stroke(r, h, e, { { cos(q) * a * 0.16, sin(q) * b * 0.16, i % 4 == 0 and 0.5 or 0.24 }, { cos(q) * a * l, sin(q) * b * l, 0.03 } }, col)
	end
end
function Kit:ribbon(pts, col, y) -- a brush line lying on the floor, through { x, z, width }
	local L, Q = {}, {}
	for i, p in pts do
		local a, b = pts[max(i - 1, 1)], pts[min(i + 1, #pts)]
		local d = V(b[1] - a[1], 0, b[2] - a[2]).Unit * p[3] / 2
		local function keep(v) return V(math.clamp(v.X, -114.8, 114.8), y or 0.07, math.clamp(v.Z, -114.8, 114.8)) end
		L[i], Q[i] = keep(V(p[1] - d.Z, 0, p[2] + d.X)), keep(V(p[1] + d.Z, 0, p[2] - d.X))
	end
	for i = 1, #pts - 1 do self:face((L[i] + Q[i + 1]) / 2 - V(0, 40, 0), hex(col), L[i], L[i + 1], Q[i + 1], Q[i]) end
end
function Kit:flow(x, z, turn, len, w, col, y, seed) -- one of those, wandering, pointed at both ends
	local pts, n = {}, math.ceil(len / 7)
	for i = 0, n do
		local t = i / n
		local a, b = (t - 0.5) * len, sin(t * 5 + seed) * len * 0.09 + sin(t * 11 + seed * 2) * len * 0.03
		pts[i + 1] = { x + a * cos(turn) - b * sin(turn), z + a * sin(turn) + b * cos(turn), w * sin(t * math.pi) ^ 0.7 + 0.1 }
	end
	self:ribbon(pts, col, y)
end
function Kit:spike(cf, r, h, n, cols, bend, segs, rng, power, flat) -- rock or crystal: hard faces, leaning over towards its tip
	local rows = {}
	for i = 0, segs do
		local t, row = i / segs, {}
		for j = 0, n - 1 do
			local a = (j + 0.5) / n * TAU
			local q = r * (1 - t) ^ (power or 1) * (i == segs and 1 or rng:NextNumber(0.84, 1.12))
			row[j + 1] = cf * V(cos(a) * q + bend * t * t, h * t, sin(a) * q * (flat or 1))
		end
		rows[i + 1] = row
	end
	for i = 1, segs do
		local t = (i - 0.5) / segs
		local core = cf * V(bend * t * t, h * t, 0)
		for j = 1, n do
			local a, b, c, d = rows[i][j], rows[i][j % n + 1], rows[i + 1][j % n + 1], rows[i + 1][j]
			local col = hex(cols[(j + (rng:NextNumber() < 0.25 and 1 or 0)) % #cols + 1])
			if i == segs then self:face(core, col, a, b, d) else self:face(core, col, a, b, c, d) end
		end
	end
end
function Kit:wave(cf, pts, col) -- a flat brush line standing up, through { x, y, width }, seen from both sides
	local L, Q = {}, {}
	for i, p in pts do
		local a, b = pts[max(i - 1, 1)], pts[min(i + 1, #pts)]
		local d = V(b[1] - a[1], b[2] - a[2], 0).Unit * p[3] / 2
		L[i], Q[i] = cf * V(p[1] - d.Y, p[2] + d.X, 0), cf * V(p[1] + d.Y, p[2] - d.X, 0)
	end
	for i = 1, #pts - 1 do
		local m = (L[i] + Q[i + 1]) / 2
		for s = -1, 1, 2 do self:face(m + cf.LookVector * s * 5, col, L[i], L[i + 1], Q[i + 1], Q[i]) end
	end
end
function Kit:star(cf, r, col) -- five points, on a face that looks along -Z
	local function at(i, q) local a = i / 10 * TAU + TAU / 4 return cf * V(cos(a) * q, sin(a) * q, 0) end
	local mid = {}
	for i = 0, 4 do
		self:face(cf * V(0, 0, 5), col, at(i * 2 - 1, r * 0.46), at(i * 2, r), at(i * 2 + 1, r * 0.46))
		mid[i + 1] = at(i * 2 + 1, r * 0.46)
	end
	self:face(cf * V(0, 0, 5), col, table.unpack(mid))
end
local drifting = {} -- whatever hangs in the air here
game:GetService("RunService").Heartbeat:Connect(function()
	local t = os.clock()
	for p, q in drifting do
		if p.Parent then p.CFrame = q.at * CF(0, sin(t * q.rate + q.seed) * q.amp, 0) * A(0, t * (q.spin or 0) + sin(t * q.rate * 0.6 + q.seed) * 0.1, 0) else drifting[p] = nil end
	end
end)
local function adrift(p, amp, rate, spin) if p then drifting[p] = { at = p.CFrame, amp = amp, rate = rate, spin = spin, seed = p.Position.X } end end

------------------------------------------------------------------ Pulse and Haze
function SKY.lopah(k, rng)
	k:grade({ { 5, "6E5454" }, { 10, "6A4848" }, { 16, "673E3E" }, { 23, "643030" }, { 32, "611E1E" }, { 44, "5F0E0E" }, { 90, "5A0202" } }, 0.35, 0)
	k:bands(rng, 985, 20, 5, 40, { "704E4E", "5C2424", "6A3434" }, 0.8)
	for i, q in { { -44, 6, 3 }, { -20, 8, 1.8 }, { 26, 6.5, 2.8 }, { 52, 9, 2 }, { 84, 6, 3.4 }, { -80, 8, 3.2 }, { 128, 7, 3 }, { -128, 6, 3.4 }, { 176, 8, 3 } } do k:puff(960 - i, q[1], q[2], q[3], i % 2 == 0 and "8A3CC4" or "9D47D9", rng) end
	k:ridge(935, 1.4, 1.3, "3A1C1C", 2)
	for i = 1, 60 do -- fangs all along the horizon
		local h, w, t = i * 6 + rng:NextNumber(-2, 2), rng:NextNumber(0.8, 2.4), rng:NextNumber(3, 9)
		k:patch(930 - i * 0.1, hex(i % 3 == 0 and "2E2020" or "1C1416"), { h - w, -6 }, { h + w, -6 }, { h + w * 0.5, t * 0.5 }, { h + rng:NextNumber(-0.4, 0.4), t }, { h - w * 0.5, t * 0.4 })
	end
end
function LAND.lopah(k)
	local r1, r2, a, b, c = hex("F00808"), hex("C80404"), hex("2E282C"), hex("231E22"), hex("3A2024")
	k:land(function(x, z, d) return -rise(-14, 12, d - 142 - 34 * noise(x, z, 0.013, 3)) * 9 end, function(x, z, y, d)
		if y < -7.4 then return noise(x, z, 0.011, 2) > 0.45 and r2 or r1 end
		return y < -2 and c or noise(x, z, 0.03) > 0 and a or b
	end)
	for i, q in { { -52, 34, 34 }, { 48, -20, 38 }, { 16, 70, 26 }, { -62, -50, 28 }, { 72, 60, 24 }, { -8, -36, 24 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "2A2428" or "3A3036", 0.04 + i * 0.006, 0.16) end
	for i, q in { { -70, 10, 1.1, 92, 5 }, { 64, 22, 1.9, 104, 6 }, { -30, 88, 0.2, 110, 4 }, { 40, -78, -0.2, 96, 5 }, { 96, -50, 1.4, 76, 5 }, { -98, -66, 1.7, 80, 5 }, { 18, -28, 0.7, 60, 2.6 }, { -26, 36, -0.8, 54, 2.6 } } do -- the pulse, coming up through it
		k:flow(q[1], q[2], q[3], q[4], q[5] * 1.8, "6A0A10", 0.09, i)
		k:flow(q[1], q[2], q[3], q[4], q[5], "F00A0A", 0.11, i)
	end
end
function FAR.lopah(put, at, rng)
	ring(rng, 30, 150, 240, function(h, d, i) put("fang" .. i % 2 + 1, at(h, d, -10) * A(0, i, 0), rng:NextNumber(0.8, 2)) end, 16)
	ring(rng, 26, 280, 620, function(h, d, i) put("fang" .. i % 2 + 1, at(h, d, -10) * A(0, i * 2, 0), rng:NextNumber(2, 4.4)) end, 8)
end
for i = 1, 2 do
	MAKE["fang" .. i] = function(k)
		local rng, c = Random.new(i * 5), { "2C282C", "1C191C", "3A363A", "242024" }
		k:spike(CF(0, -1, 0), 6, 27, 5, c, 4, 3, rng, 0.8)
		k:spike(CF(-5, -1, 1), 4.6, 17, 5, c, -3, 3, rng, 0.8)
		k:spike(CF(5, -1, 2), 4, 12, 4, c, 3, 2, rng, 0.8)
		if i == 2 then k:spike(CF(1, -1, -5), 3.4, 9, 4, c, 0, 2, rng, 0.8) end
		return V(22, 26, 16)
	end
end
function MAKE.hive_lopah(k) -- his hive with half the colours of somebody else's paint on it, and a hole through the top
	local rng, plain = Random.new(41), Kit.blk
	k.blk = function(self, x, y, z, w, h, d, o)
		local f = plain(self, x, y, z, w, h, d, o)
		if h < 5 then return f end
		for i = 1, 2 do
			local cx, cy, q = rng:NextNumber(-0.3, 0.3) * w, h * rng:NextNumber(0.25, 0.7), {}
			for j = 0, 5 do local a = j / 6 * TAU + 0.4 q[j + 1] = f * V(-math.clamp(cx + cos(a) * w * rng:NextNumber(0.12, 0.26), -w * 0.42, w * 0.42), math.clamp(cy + sin(a) * h * rng:NextNumber(0.14, 0.34), 0.6, h * 0.8), -0.12 - i * 0.03) end
			self:face(f * V(0, cy, 5), hex(({ "0063FF", "006900", "FFB400", "FF8A10", "0080FF", "E2000C" })[rng:NextInteger(1, 6)]), table.unpack(q))
		end
		return f
	end
	local size = Alternia.MAKE.hive_karkat(k)
	for i, q in { { -5, 43, 2.6 }, { -3.4, 44.6, 2 }, { -6.4, 41.4, 1.6 } } do k.s:blob(CF(-q[1], q[2], -1.4 - i * 0.2), q[3], q[3], 0.4, 9, 0, nil, hex("0A0A0C")) end
	return size
end

------------------------------------------------------------------ Quartz and Melody
local ICE = { "85E3FD", "51BEFB", "AEEBFF", "C1F1FE", "5FC4F6", "86CFFF" }
function SKY.loqam(k, rng)
	k:grade({ { 8, "4AA0F0" }, { 13, "4A78F0" }, { 18, "8A48E0" }, { 22, "B860EC" }, { 27, "D070F0" }, { 32, "A850E4" }, { 40, "7038DC" }, { 52, "441CD3" }, { 66, "2D08B2" }, { 90, "1A0154" } }, 1.4, 1)
	k:bands(rng, 985, 20, 18, 36, { "E58CF8", "8A44E8", "C268F0" }, 1.8)
	for i = 1, 150 do -- the curtain: every streak falls from the top of the sky and stops where it likes
		local h, w, e = i * 2.4 + rng:NextNumber(-1, 1), rng:NextNumber(0.2, 0.9), rng:NextNumber(26, 58)
		k:patch(970 - i * 0.1, hex(({ "0C0024", "220163", "5A3AE0", "714DEB", "12003C" })[rng:NextInteger(1, 5)]), { h - w * 0.2, e }, { h + w * 0.2, e }, { h + w * 1.4, 74 }, { h - w * 1.4, 74 })
	end
	for i = 1, 40 do -- violet flames of rock
		local h, w, t = i * 9 + rng:NextNumber(-3, 3), rng:NextNumber(3, 6), rng:NextNumber(9, 24)
		local s = rng:NextNumber() < 0.5 and -1 or 1
		k:patch(940 - i * 0.1, hex(i % 3 == 0 and "5A3CE8" or "4254FF"), { h - w, 2 }, { h + w, 2 }, { h + w * 0.8, t * 0.45 }, { h + s * w * 0.7, t }, { h - w * 0.6, t * 0.5 })
	end
	k:ridge(930, 6, 2.4, "3E9CF2", 3) k:ridge(925, 3, 2, "5CC4F8", 7)
end
function LAND.loqam(k)
	k:land(function(x, z, d) return -rise(116, 150, d) * 12 + rise(170, 520, d) * (20 + 46 * noise(x, z, 0.006)) end, function(x, z, y, d)
		return hex(ICE[math.floor((noise(x, z, 0.02) + 1) * 3 + (x + z) * 0.01) % 6 + 1])
	end)
	for i, q in { { -84, 70, 44 }, { 92, 46, 40 }, { 86, -84, 46 }, { -96, -46, 38 }, { 10, 104, 36 }, { -40, -104, 34 } } do k:mark(q[1], q[2], 0, q[3], ICE[i], 0.04 + i * 0.004, 0.2) end
	k:mark(0, -14, 0, 84, "0A4826", 0.08, 0.055) k:mark(2, -16, 0, 78, "006A32", 0.1, 0.055) -- her field, torn off with the hive
	for i, q in { { -30, 14, 22 }, { 34, -34, 26 }, { 14, 34, 16 }, { -38, -50, 20 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "0A7A3C" or "005D2C", 0.115 + i * 0.005, 0.14) end
end
function FAR.loqam(put, at, rng)
	ring(rng, 16, 150, 200, function(h, d, i) put("peak_loqam" .. i % 3 + 1, at(h, d, -16) * A(0, i * 1.7, 0), rng:NextNumber(0.5, 0.95)) end, 20)
	ring(rng, 20, 250, 420, function(h, d, i) put("peak_loqam" .. i % 3 + 1, at(h, d, -20) * A(0, i * 2.3, 0), rng:NextNumber(1.2, 2.1)) end, 6)
end
for i = 1, 3 do
	MAKE["peak_loqam" .. i] = function(k) -- a wave of crystal about to break
		local rng = Random.new(i * 13)
		k:spike(CF(0, 0, 0), 34, 96, 6, ICE, i * 11 - 6, 5, rng, 1.5, 0.8)
		k:spike(CF(-26, 0, 8), 22, 48, 5, ICE, -14, 4, rng, 1.4)
		k:spike(CF(28, 0, -6), 20, 40, 5, ICE, 15, 4, rng, 1.4)
		k:spike(CF(6, 0, -24), 16, 30, 5, ICE, 4, 3, rng, 1.3)
		return V(100, 96, 80)
	end
	MAKE["shard" .. i] = function(k) -- the same stuff, small enough to stand behind
		local rng = Random.new(i * 7)
		k:spike(CF(0, -0.5, 0) * A(0, 0, 0.1 * (i - 2)), 3.4, 17, 6, ICE, 2, 3, rng, 0.7)
		k:spike(CF(-3.4, -0.5, 1) * A(0, 0, 0.4), 2.4, 10, 5, ICE, 0, 2, rng, 0.7)
		k:spike(CF(3.6, -0.5, -0.6) * A(0, 0, -0.42), 2.2, 9, 5, ICE, 0, 2, rng, 0.7)
		if i > 1 then k:spike(CF(0.6, -0.5, -3.4) * A(-0.4, 0, 0), 1.8, 7, 5, ICE, 0, 2, rng, 0.7) end
		return V(12, 17, 9)
	end
end
function MAKE.vine(k) -- what is left of the garden, curling
	for i, q in { { 0, 1, 1 }, { 2.4, 0.7, -1 }, { -2.2, 0.8, -1 } } do
		local p, r = {}, {}
		for j = 0, 13 do
			local t = j / 13
			local a, d = t * 7, (1 - t) * 3 * q[2] + 0.3
			p[j + 1] = t < 0.4 and V(q[1] + sin(t * 6) * q[3], t * 18 * q[2], i - 2) or V(q[1] + q[3] * (sin(2.4) + d - cos(a - 2.8) * d), 7.2 * q[2] + sin(a - 2.8) * d + 1.6, i - 2)
			r[j + 1] = 0.55 * (1 - t * 0.7)
		end
		k.s:tube(p, r, 6, 1, { hex("06401E"), hex("0A5A2A"), hex("06401E"), hex("0A5A2A"), hex("06401E"), hex("0A5A2A"), hex("06401E"), hex("0A5A2A"), hex("06401E"), hex("0A5A2A"), hex("06401E"), hex("0A5A2A"), hex("06401E"), hex("0A5A2A") })
	end
	return V(10, 12, 4)
end

------------------------------------------------------------------ Sand and Zephyr
function SKY.losaz(k, rng)
	k:grade({ { 7, "F09400" }, { 16, "F2A606" }, { 30, "F4B408" }, { 90, "F5BE08" } }, 1.4, 2)
	k:bands(rng, 985, 34, 8, 66, { "FFEA00", "E89200", "FFDC00", "F0A000" }, 1.7)
	for i, q in { { -46, 24, 5, 1 }, { 6, 38, 5.5, -1 }, { 44, 22, 4.6, -1 }, { 84, 34, 5.4, 1 }, { -88, 36, 5.6, -1 }, { 126, 24, 5, 1 }, { -132, 26, 5.4, 1 }, { 172, 36, 5.6, -1 }, { -24, 54, 5, 1 }, { 70, 56, 5, -1 }, { -110, 58, 5, 1 }, { 160, 60, 5, 1 } } do k:curl(962 - i, q[1], q[2], q[3], i % 3 == 0 and "E08A00" or "FFEA00", q[4]) end
	for i, q in { { -24, 15, 70, 1.6 }, { 30, 12, 60, 1.3 }, { 80, 16, 80, 1.7 }, { -84, 13, 70, 1.4 }, { 140, 14, 80, 1.5 }, { -150, 16, 70, 1.6 }, { 6, 20, 50, 1.2 }, { -52, 19, 54, 1.4 }, { 56, 21, 50, 1.3 } } do k:band(950 - i, q[1], q[2], q[3], q[4], i % 3 == 0 and "E88E00" or "FFEA00", i * 2.7) end
	for i, q in { { -20, 14, 2.6, 1 }, { 34, 17, 3, -1 }, { 96, 15, 3, 1 }, { -100, 16, 3, -1 }, { 160, 15, 3, 1 } } do k:curl(938 - i, q[1], q[2], q[3], "FFEA00", q[4]) end
	k:ridge(930, 5.6, 1.3, "A70001", 1) k:ridge(926, 4.2, 1.2, "8B0A00", 4) k:ridge(922, 2.8, 1.2, "C42B15", 6) k:ridge(918, 1.4, 1, "A23012", 9)
end
function LAND.losaz(k)
	local set = { hex("D44B00"), hex("AE4E00"), hex("8F5A08"), hex("735600"), hex("8F4310"), hex("C05A08") }
	k:land(function(x, z, d) return rise(125, 460, d) * (16 + 36 * noise(x, z, 0.006)) end, function(x, z, y, d) return set[math.floor(6 * noise(x, z, 0.0045, 2) + y * 0.06 + d * 0.006) % 6 + 1] end)
	for i, q in { { -60, 60, 58 }, { 66, 34, 54 }, { 20, 96, 40 }, { -86, -30, 44 }, { 92, -58, 42 } } do -- dunes, drawn like a map
		k:mark(q[1], q[2], 0, q[3], "AE4E00", 0.04 + i * 0.004, 0.14) k:mark(q[1], q[2], 0, q[3] * 0.72, "8F5A08", 0.065 + i * 0.004, 0.16) k:mark(q[1], q[2], 0, q[3] * 0.4, "735600", 0.09 + i * 0.004, 0.18)
	end
	for i, q in { { -30, 30, 0.3, 150, 7 }, { 40, 68, -0.2, 140, 8 }, { 10, 0, 0.1, 170, 5 }, { -70, 100, 0, 90, 6 }, { 80, 4, 1.3, 90, 6 } } do k:flow(q[1], q[2], q[3], q[4], q[5], "D44B00", 0.115, i * 1.3) end
	k:mark(0, -92, 0, 47, "2A3A00", 0.12, 0.03) k:mark(0, -92, 0, 43, "153000", 0.14, 0.03)
end
function FAR.losaz(put, at, rng)
	for i = 0, 120 do -- the ragged edge of the grass
		local a = i / 121 * TAU
		local x, z = cos(a) * 45, -92 + sin(a) * 45
		if z > -114 and i % 2 == 0 then put("tuft_dark", CF(x, 0, z) * A(0, i, 0), rng:NextNumber(0.8, 1.2)) end
	end
	ring(rng, 14, 190, 420, function(h, d, i) put("dune" .. i % 2 + 1, at(h, d, 4 + d * 0.02) * A(0, i, 0), rng:NextNumber(1.6, 3.4)) end, 10)
end
for i = 1, 2 do
	MAKE["dune" .. i] = function(k) -- one long side, one steep, striped by the wind
		local c = i == 1 and { "D44B00", "C05A08", "AE4E00", "8F4310" } or { "A23012", "C42B15", "D44B00", "AE4E00" }
		local n = 14
		local function at(x, t) local h = 9 * sin(t * math.pi) ^ 0.8 * cos(x / 15 * math.pi / 2) ^ 1.2 return V(x, h, (t < 0.68 and t * 20 or 13.6 + (t - 0.68) * 14) - 10 + x * x * 0.03) end
		for a = 0, n - 1 do for b = 0, 7 do
			local x0, x1 = (a / n - 0.5) * 30, ((a + 1) / n - 0.5) * 30
			local p = { at(x0, b / 8), at(x1, b / 8), at(x1, (b + 1) / 8), at(x0, (b + 1) / 8) }
			k:face((p[1] + p[3]) / 2 - V(0, 30, 0), hex(c[(b + (a // 5)) % 4 + 1]), table.unpack(p))
		end end
		return V(30, 9, 18)
	end
end
local function tuft(k, c)
	for i = 0, 8 do
		local a, h = i * 2.4, 3 + i % 4 * 0.9
		k:wave(CF(cos(a) * i * 0.2, -0.2, sin(a) * i * 0.2) * A(0, a, 0), { { 0, 0, 0.7 }, { 0.3, h * 0.55, 0.5 }, { 1.4, h, 0.05 } }, hex(c[i % #c + 1]))
	end
	return V(5, 5, 5)
end
function MAKE.tuft_dark(k) return tuft(k, { "153000", "2A3A00", "0C2200" }) end
function MAKE.tuft_green(k) return tuft(k, { "14A205", "0F8E01", "226C00" }) end

------------------------------------------------------------------ Brains and Fire
function SKY.lobaf(k, rng)
	k:grade({ { 6, "000000" }, { 10, "0A0100" }, { 14, "180200" }, { 18, "240300" }, { 22, "300400" }, { 27, "3C0500" }, { 32, "4B0600" }, { 38, "5E0800" }, { 46, "740A00" }, { 56, "8C0C00" }, { 90, "A50E00" } }, 0.4, 1)
	for i = 1, 26 do -- fire a long way off
		local h, t, s = i * 13.8 + rng:NextNumber(-4, 4), rng:NextNumber(7, 20), i % 2 == 0 and 1 or -1
		for j, c in { "6A0000", "B30000", "E40000" } do
			local w = (5.4 - j * 1.4) * t / 14
			k:stroke(945 - i * 0.4 - j * 2, h, -4, { { 0, 0, w * 1.7 }, { s * 1.4, t * 0.3, w * 1.2 }, { -s * 0.8, t * 0.58, w * 0.8 }, { s * 0.6, t * (1.08 - j * 0.1), 0.05 } }, c)
		end
	end
	k:ridge(925, 0.6, 1.3, "E40000", 2) k:ridge(920, -1, 1, "FF0000", 5)
end
function LAND.lobaf(k)
	local a, b, c, r = hex("1C0606"), hex("2E0808"), hex("B30000"), hex("FF0000")
	k:land(function(x, z, d) return rise(130, 300, d) * (4 + 14 * noise(x, z, 0.012)) end, function(x, z, y, d)
		local n = noise(x, z, 0.01, 5) + d * 0.0032
		return n > 1.35 and r or n > 1 and c or n > 0.6 and b or a
	end)
	for i, q in { { -56, 40, 40 }, { 54, -14, 42 }, { 12, 78, 30 }, { -66, -48, 32 }, { 82, 74, 30 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "3A0A0A" or "240606", 0.04 + i * 0.006, 0.18) end
	for i, q in { { -92, 20, 1.4, 130, 9 }, { 94, -10, 1.7, 140, 9 }, { 30, 104, 0.1, 120, 8 }, { -54, -96, 0.1, 80, 7 }, { 36, 34, 0.6, 74, 3 }, { -34, -8, -0.6, 70, 3 } } do
		k:flow(q[1], q[2], q[3], q[4], q[5] * 1.7, "8A0000", 0.085, i) k:flow(q[1], q[2], q[3], q[4], q[5], "F01000", 0.105, i)
	end
end
function FAR.lobaf(put, at, rng)
	ring(rng, 26, 132, 190, function(h, d, i) put("tongue" .. i % 2 + 1, at(h, d, -4), rng:NextNumber(0.9, 2)) end, 16)
	ring(rng, 22, 230, 420, function(h, d, i) put("tongue" .. i % 2 + 1, at(h, d, -6), rng:NextNumber(2.4, 4.6)) end, 7)
	for i = 1, 34 do local d = rng:NextNumber(125, 420) adrift(put("brain", at(i * 137.5 % 360 - 180, d, rng:NextNumber(26, 40 + d * 0.4)) * A(rng:NextNumber(-0.3, 0.3), i, rng:NextNumber(-0.3, 0.3)), rng:NextNumber(0.5, 1.2) * d / 160), rng:NextNumber(1.5, 4), rng:NextNumber(0.3, 0.6)) end
end
for i = 1, 2 do
	MAKE["tongue" .. i] = function(k) -- a flame as the panel draws one: an S, three reds deep, two sheets crossed
		local s = i == 1 and 1 or -1
		k:glow(function()
			for q = 0, 1 do for j, c in { "8A0000", "C40000", "FF1206" } do
				local w, h = 1.25 - j * 0.28, 1.06 - j * 0.09
				k:wave(A(0, q * 1.2, 0) * CF(s * q * 3, 0, -j * 0.5), { { 0, -1, 17 * w }, { s * 3, 6 * h, 12 * w }, { s * 4, 12 * h, 8.4 * w }, { -s * 0.6, 19 * h, 6 * w }, { -s * 2, 25 * h, 4 * w }, { s * 1.6, 34 * h, 0.1 } }, shine(c))
			end end
		end)
		return V(20, 34, 16)
	end
end
function MAKE.brain(k)
	local a, b = hex("F2CDCF"), hex("C98F95")
	local function on(u, v, side) return V(side * (0.5 + abs(cos(u) * sin(v)) * 4), 0.6 + cos(v) * 4.4, sin(u) * sin(v) * 6.4) end
	for side = -1, 1, 2 do
		k.s:blob(CF(side * 2.2, 0.6, 0), 2.4, 4.3, 6.2, 14, 0.12, function(t) return 1 + 0.045 * sin(t * 9) end, a)
		for i = 0, 5 do -- the folds
			local p, r = {}, {}
			for j = 0, 9 do
				local u, v = -1.3 + i * 0.52 + sin(j * 1.9 + i) * 0.17, 0.22 + j * 0.23
				p[j + 1] = on(u, v, side) * 1.02 r[j + 1] = 0.26
			end
			k.s:tube(p, r, 5, 1, { b, b, b, b, b, b, b, b, b, b })
		end
	end
	k.s:blob(CF(0, -3, 4), 2.4, 1.6, 2, 9, 0, nil, b) k.s:tube({ V(0, -2.6, 2), V(0, -4.6, 3), V(0, -6.4, 2.4) }, { 1, 0.8, 0.4 }, 7, 1, { b, b, b })
	return V(10, 11, 13)
end
function MAKE.stub(k) -- the end of his hivestem, his hive still in the side of it
	local a, b, c, d = hex("226F04"), hex("164E00"), hex("1A5C02"), hex("0E3A00")
	local r, h, rng = 27, 62, Random.new(4)
	local function at(i, q, y) local t = (i + 0.5) / 6 * TAU return V(cos(t) * q, y, sin(t) * q) end
	for i = 0, 5 do
		local lo, hi = ({ 0, 3, -2, 4, 1, -3 })[i + 1], ({ 0, 3, -2, 4, 1, -3 })[(i + 1) % 6 + 1]
		k:face(V(0, 20, 0), ({ a, b, c })[i % 3 + 1], at(i, r, 0), at(i + 1, r, 0), at(i + 1, r, h + hi), at(i, r, h + lo))
		k:face(V(0, 0, 0), hex("349410"), at(i, r, h + lo), at(i + 1, r, h + hi), at(i + 1, r * 0.8, h + hi - 1), at(i, r * 0.8, h + lo - 1))
		k:face(at(i + 0.5, 60, h), d, at(i, r * 0.8, h + lo - 1), at(i + 1, r * 0.8, h + hi - 1), at(i + 1, r * 0.76, h - 7), at(i, r * 0.76, h - 7))
	end
	k:face(V(0, 0, 0), d, at(0, r * 0.78, h - 6), at(1, r * 0.78, h - 6), at(2, r * 0.78, h - 6), at(3, r * 0.78, h - 6), at(4, r * 0.78, h - 6), at(5, r * 0.78, h - 6))
	for i = 1, 26 do -- cells, inside; and the rot climbing up from the ground
		local q, t = 3 + i * 0.6, i * 2.4
		k:pyr(CF(cos(t) * q, h - 6.2, sin(t) * q), 2.6, 0.7, 6, c, b)
		local s = i / 26 * TAU
		k.s:blob(CF(cos(s) * r * 0.93, rng:NextNumber(0, 5), sin(s) * r * 0.93), rng:NextNumber(3, 5), rng:NextNumber(2, 6), rng:NextNumber(3, 5), 8, 0, nil, d)
	end
	k:prism(CF(0, 20, -r * 0.866 - 0.2), { { -13, 5 }, { -9, 0 }, { 8, -1 }, { 13, 4 }, { 14, 15 }, { 7, 20 }, { -4, 19 }, { -13, 15 } }, 1, hex("0A1C02"), d)
	local z = -r * 0.866
	local f = k:blk(-1, 20, z - 8, 21, 8, 10, { t = 0.94 }) k:win(f, -6, 4, 2.8, "FF1E46") k:win(f, 5.6, 4.2, 2.8, "FF1E46")
	f = k:blk(-5, 28, z - 6, 9, 9, 8, { t = 0.9, lean = -1 }) k:win(f, 0, 4.4, 2.6, "FF1E46")
	k:blk(6, 28, z - 5, 8, 6, 7, { t = 1.06, lean = 1.5 })
	k:blk(-1, 13, z - 5, 12, 7, 8, { t = 1.2 })
	return V(56, 66, 56)
end

------------------------------------------------------------------ Little Cubes and Tea
function SKY.lolcat(k, rng)
	k:grade({ { 6, "FFFA10" }, { 12, "FCF200" }, { 19, "F6E600" }, { 28, "F1DA00" }, { 40, "ECCE00" }, { 90, "E7C000" } }, 0.4, 1)
	for i, q in { { -30, 26, 2 }, { 20, 36, 1.7 }, { 48, 24, 1.5 }, { -70, 30, 2.2 }, { 96, 28, 2 }, { -120, 24, 2.2 }, { 150, 32, 2 }, { -8, 48, 1.6 }, { -165, 26, 2 } } do k:puff(960 - i, q[1], q[2], q[3], "FFFF3C", rng) end
	k:ridge(935, 2.6, 1.6, "D6D6D2", 3) k:ridge(930, 1, 1.4, "E8E8E6", 6)
end
function LAND.lolcat(k)
	local a, b, c = hex("CFCFD2"), hex("C6C6CC"), hex("B4B4C0")
	k:land(function(x, z, d) return rise(125, 380, d) * (14 + 26 * noise(x, z, 0.007)) end, function(x, z, y, d) return y > 18 and a or noise(x, z, 0.014) > 0 and b or c end)
	for i, q in { { -54, 42, 44 }, { 56, -10, 46 }, { 14, 80, 32 }, { -68, -46, 36 }, { 84, 78, 30 }, { -10, -30, 30 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "B2B2C0" or "CACAD0", 0.04 + i * 0.006, 0.12) end
	for i, q in { { -20, 60, 0.4, 130, 3 }, { 34, 26, -0.3, 150, 3 }, { -50, -10, 0.2, 120, 2.6 }, { 60, -70, 0.1, 110, 3 } } do k:flow(q[1], q[2], q[3], q[4], q[5], "9A9AAE", 0.09, i) end
end
function FAR.lolcat(put, at, rng)
	ring(rng, 10, 165, 230, function(h, d, i)
		local s, base = rng:NextNumber(0.8, 1.3), at(h, d, -2)
		put("mound", base, s) put("teapot", base * CF(0, 58 * s, 0) * A(0, rng:NextNumber(-0.8, 0.8), 0), s * 0.9)
	end, 22)
	ring(rng, 14, 300, 460, function(h, d, i)
		local s, base = rng:NextNumber(1.6, 2.6), at(h, d, -4)
		put("mound_far", base, s) put("teapot_far", base * CF(0, 58 * s, 0) * A(0, rng:NextNumber(-1, 1), 0), s * 0.8)
	end, 6)
	for i, h in { -58, 64, 118, -128 } do put("sugarstair", at(h, 134, -0.5) * A(0, math.pi, 0), 1.7) end
end
local function mound(k, a, b)
	k:round(CF(), { { 0, 42, b }, { 4, 34, a }, { 12, 25, a }, { 24, 17.5, a }, { 36, 13, a }, { 46, 10.4, a }, { 53, 9, a }, { 57, 7, a }, { 58.6, 4, a }, { 58.6, 0, a } }, 18)
	return V(84, 58.6, 84)
end
function MAKE.mound(k) return mound(k, hex("C4C4CA"), hex("CFCFD2")) end
function MAKE.mound_far(k) return mound(k, hex("A8A8B4"), hex("B4B4BE")) end
local function teapot(k, body, blush, trim, cats) -- the spout to its left, the handle to its right, as they sit on the page
	local prof = { { 0, 5.4 }, { 1.4, 7.6 }, { 4, 9.2 }, { 7, 9.8 }, { 10, 9 }, { 12.6, 6.8 }, { 14, 4.8 } }
	local function radius(y) for i = 2, #prof do if y <= prof[i][1] then local a, b = prof[i - 1], prof[i] return a[2] + (b[2] - a[2]) * (y - a[1]) / (b[1] - a[1]) end end return 4.8 end
	k:round(CF(), { { 0, 5.4, trim }, { 1.4, 7.6, trim }, { 2.2, 8.2, body }, { 4, 9.2, body }, { 7, 9.8, body }, { 10, 9, blush }, { 12.6, 6.8, blush }, { 14, 4.8, trim }, { 14.6, 5, trim }, { 15, 4.4, body }, { 16.4, 2.6, body }, { 17, 0.9, trim }, { 17.4, 0.9, trim }, { 18.2, 1.7, trim }, { 19.4, 1.4, trim }, { 20, 0, trim } }, 18)
	k.s:tube({ V(8, 5, 0), V(12, 7, 0), V(14.4, 11, 0), V(16.4, 14.4, 0) }, { 2.8, 2, 1.3, 1.1 }, 8, 1, { trim, trim, trim, trim })
	k.s:tube({ V(-7.4, 12, 0), V(-12, 13.6, 0), V(-15, 11, 0), V(-14.4, 7, 0), V(-11, 4.4, 0), V(-8.6, 4, 0) }, { 0.8, 0.9, 0.9, 0.9, 0.8, 0.8 }, 7, 1, { trim, trim, trim, trim, trim, trim })
	if cats then for side = 0, 1 do -- two of them, one a kitten, tails up
		local function on(x, y) local r = radius(y) return A(0, side * math.pi, 0) * V(-x, y, -math.sqrt(max(r * r - x * x, 1)) - 0.12) end
		local core = V(0, 6, 0)
		local function blot(x, y, w, h) local p = {} for i = 0, 11 do local a = i / 12 * TAU p[i + 1] = on(x + cos(a) * w, y + sin(a) * h) end k:face(core, trim, table.unpack(p)) end
		for _, q in { { -2.6, 2, 1 }, { 2.4, 2, 0.72 } } do
			local x, y, s = q[1], q[2], q[3]
			blot(x, y + 1.9 * s, 1.5 * s, 2.2 * s) blot(x, y + 5 * s, 1.35 * s, 1.15 * s)
			for e = -1, 1, 2 do k:face(core, trim, on(x + e * 1.3 * s, y + 5.2 * s), on(x + e * 1.35 * s, y + 7.2 * s), on(x + e * 0.3 * s, y + 6 * s)) k:face(core, body, on(x + e * 0.8 * s, y + 5.1 * s), on(x + e * 0.35 * s, y + 5.4 * s), on(x + e * 0.3 * s, y + 4.9 * s)) end
			local t = {}
			for i = 0, 8 do local a = i / 8 t[i + 1] = on(x - (1.2 + sin(a * 4.4) * 1.3) * s, y + (0.6 + a * 6.2) * s) end
			k.s:tube(t, { 0.3, 0.3, 0.3, 0.28, 0.26, 0.24, 0.22, 0.2, 0.1 }, 5, 1, { trim, trim, trim, trim, trim, trim, trim, trim, trim })
		end
	end end
	return V(32, 20, 20)
end
function MAKE.teapot(k) return teapot(k, hex("CFCFCF"), hex("CBA0AC"), hex("0E0E10"), true) end
function MAKE.teapot_far(k) return teapot(k, hex("B0B0BA"), hex("A4A4B0"), hex("9292A0")) end
function MAKE.sugarstair(k) -- they climb away from you (+Z), every step a cube
	local rng, c, lid = Random.new(3), { hex("9C9CB0"), hex("8A8AA0"), hex("AAAABC") }, hex("D2D2D6")
	for z = 0, 4 do for x = -1, 1 do for y = 0, z do
		if y < z - 1 and x == 0 then continue end
		k:box(CF(x * 3.05 + rng:NextNumber(-0.1, 0.1), y * 3.02, z * 3.05 - 6) * A(0, rng:NextNumber(-0.05, 0.05), 0), 2.9, 2.9, 2.9, c[rng:NextInteger(1, 3)], 0.96, lid)
	end end end
	return V(9, 15, 15)
end
function MAKE.sugarheap(k)
	local rng, c = Random.new(9), { hex("9C9CB0"), hex("8A8AA0"), hex("AAAABC") }
	for i, q in { { 0, 0, 0 }, { -3.4, 0, 0.8 }, { 3.2, 0, -0.6 }, { 0.4, 0, 3.4 }, { -1.4, 3, 0.8 }, { 1.8, 3, 1 }, { 0.2, 6, 0.8 }, { 4.6, 0, 3 }, { -4.8, 0, -2.6 } } do k:box(CF(q[1], q[2], q[3]) * A(0, rng:NextNumber(-0.7, 0.7), 0), 3, 3, 3, c[i % 3 + 1], 0.96, hex("D2D2D6")) end
	return V(13, 9, 9)
end

------------------------------------------------------------------ Thought and Flow
function SKY.lotaf(k, rng)
	k:grade({ { 14, "027058" }, { 90, "027B60" } }, 1.4, 1)
	k:bands(rng, 985, 46, 8, 74, { "088B5A", "03A468", "077E5E", "088B5A" }, 1.5)
	for i, q in { { -30, 30, 9 }, { 22, 22, 6 }, { 50, 40, 10 }, { 4, 52, 9 }, { -66, 46, 10 }, { -78, 20, 6 }, { 92, 24, 7 }, { 118, 48, 11 }, { 150, 26, 8 }, { -118, 30, 9 }, { -150, 50, 10 }, { 184, 38, 9 }, { -10, 15, 3.4 }, { 40, 13, 3 }, { -48, 13, 3.4 }, { 70, 12, 3 }, { 170, 14, 4 }, { -100, 13, 3 } } do -- ideas, each one brighter to its middle
		local t = -0.35 + (i % 3) * 0.12
		local r = 965 - i
		for j, c in { "088B5A", "03A468", "0ABA78", "12DA8F", "3AF0AC" } do -- a flat face sags in from the ball, so the next one has to clear it
			local s = q[3] * (1.35 - j * 0.24)
			k:oval(r, q[1], q[2], s, s * 0.36, t, c)
			r = r * cos(rad(s)) - 1
		end
		k:arc(964 - i, q[1], q[2], q[3] * 1.6, q[3] * 0.62, t + 0.5, 3.4, 0.5, "03A468") k:arc(964 - i, q[1], q[2], q[3] * 1.8, q[3] * 0.72, t + 3.4, 2.6, 0.4, "088B5A")
	end
	k:ridge(940, 3.6, 1.4, "2F5645", 1) k:ridge(935, 2, 1.4, "A2A400", 4) k:ridge(930, 0.5, 1.1, "88C100", 8)
end
function LAND.lotaf(k)
	local g1, g2, o1, o2, d1 = hex("0A7931"), hex("097032"), hex("88A800"), hex("88C100"), hex("325347")
	k:land(function(x, z, d) return rise(130, 430, d) * (20 + 44 * noise(x, z, 0.0062)) end, function(x, z, y, d)
		if d < 170 + 30 * noise(x, z, 0.02) then return noise(x, z, 0.02) > 0 and g1 or g2 end
		local n = 3 * noise(x, z, 0.007, 4) + y * 0.03
		return n // 1 % 3 == 0 and d1 or n // 1 % 3 == 1 and o1 or o2
	end)
	for i, q in { { -56, 40, 44 }, { 58, -16, 44 }, { 16, 80, 32 }, { -70, -52, 34 }, { 88, 72, 28 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "0C863A" or "076A2C", 0.04 + i * 0.006, 0.14) end
	for i, q in { { 40, 30, 0.9, 200, 6 }, { -50, -10, 1.3, 170, 5 } } do k:flow(q[1], q[2], q[3], q[4], q[5] + 2, "4A2A32", 0.08, i * 2) k:flow(q[1], q[2], q[3], q[4], q[5], "723F47", 0.1, i * 2) end
end
function FAR.lotaf(put, at, rng)
	ring(rng, 9, 250, 400, function(h, d, i) put("keep", at(h, d, 14 + d * 0.03) * A(0, rng:NextNumber(-0.4, 0.4), 0), rng:NextNumber(1.4, 2.4)) end, 12)
	ring(rng, 16, 130, 190, function(h, d, i) put(i % 3 == 0 and "rampart" or "greyrock", at(h, d, 0) * A(0, rng:NextNumber(-0.5, 0.5), 0), rng:NextNumber(1, 1.8)) end, 20)
end
function MAKE.rampart(k) -- a length of wall somebody knocked the corner off (4425), a scalloped line along the foot of it
	local a, b, c, d = hex("6D6D6D"), hex("585858"), hex("454545"), hex("9A9A9A")
	local tops = { 6.4, 8.8, 9.4, 11.6, 12, 12, 11.4, 9 }
	for i, h in tops do
		local x = (i - 4.5) * 3.2
		k:box(CF(x, 0, 0) * A(0, 0, (i % 3 - 1) * 0.008), 3.24, h, 3, a, 1, d)
		k:box(CF(x, h, 0) * A(0, i, 0), 1.6 + i % 2, 0.7, 2.2, b, 0.7, a)
	end
	for s = 0, 1 do
		local f = A(0, s * math.pi, 0) * CF(0, 0, -1.56)
		for y = 1, 5 do for i = 0, 5 do
			local x = (i - 2.5) * 4.2 + y % 2 * 2
			local top = tops[math.clamp(math.floor((s == 0 and x or -x) / 3.2 + 5), 1, 8)]
			if y * 2 + 1.4 < top and (i * 3 + y * 5) % 4 ~= 0 and abs(x) < 11 then k:strip(f * CF(x, y * 2 + 1.4, 0), 3, 0.18, c) k:strip(f * CF(x + 1.5, y * 2 + 1.4, 0), 0.18, 1.9, c) end
		end end
		for i = 0, 11 do for j = 0, 4 do local p, q = j / 5 * math.pi, (j + 1) / 5 * math.pi local x = (i - 5.5) * 2.1 k:face(f * V(x, 1, 5), d, f * V(x + cos(p), 1.6 - sin(p) * 0.9, -0.02), f * V(x + cos(q), 1.6 - sin(q) * 0.9, -0.02), f * V(x + cos(q) * 0.72, 1.6 - sin(q) * 0.6, -0.02), f * V(x + cos(p) * 0.72, 1.6 - sin(p) * 0.6, -0.02)) end end
	end
	return V(26, 12.7, 3)
end
function MAKE.greyrock(k)
	local rng, c = Random.new(6), { "525252", "454545", "5E5E5E", "4C4C4C" }
	k:spike(CF(0, -0.6, 0), 6, 9, 7, c, 1, 3, rng, 0.42) k:spike(CF(5.4, -0.6, -1.6), 3.2, 4.6, 6, c, 0, 2, rng, 0.42)
	return V(16, 8.4, 11)
end
function MAKE.keep(k) -- a town of walls on a hilltop, gold-green like the hill
	local a, b, c = hex("A2A400"), hex("88A800"), hex("6E7E10")
	for i, q in { { 0, 0, 16, 22 }, { -13, 1, 12, 15 }, { 12, 2, 13, 13 }, { 3, -7, 20, 9 }, { -20, -2, 9, 9 }, { 21, -3, 8, 8 } } do
		k:box(CF(q[1], -6, q[2]), q[3], q[4] + 6, 9, i % 2 == 0 and b or a, 0.94, c)
		local n = math.floor(q[3] / 3)
		for j = 1, n do k:box(CF(q[1] + (j - (n + 1) / 2) * q[3] / n * 0.94, q[4], q[2] - 3.4), 1.6, 1.8, 1.6, i % 2 == 0 and b or a) end
		k:strip(CF(q[1], q[4] * 0.45, q[2] - 4.55), 1.6, 3, c)
	end
	return V(50, 24, 20)
end

------------------------------------------------------------------ Maps and Treasure
function SKY.lomat(k, rng)
	k:grade({ { 3, "FFE0A8" }, { 6, "FFD0A0" }, { 10, "FFBC9C" }, { 15, "FFA69C" }, { 21, "FF9494" }, { 28, "FF8C8A" }, { 36, "FF9674" }, { 46, "FFA455" }, { 58, "FFB030" }, { 90, "FABA20" } }, 0.3, 1)
	k:bands(rng, 985, 26, 4, 34, { "FFC8A4", "FF9A98", "FFB4A0", "FF8890" }, 0.7)
	for i = 1, 16 do -- coastlines, inked on the sky
		local h, e, s, pts = i * 137.5 % 360, 40 + i * 0.7549 % 1 * 34, rng:NextNumber(5, 10), {}
		for j = 0, 30 do local a = j / 30 * TAU local d = s * (1 + 0.26 * sin(a * 3 + i) + 0.14 * sin(a * 7 + i * 2) + 0.07 * sin(a * 13)) pts[j + 1] = { cos(a) * d * 1.4, sin(a) * d * 0.7, 0.26 } end
		k:stroke(965 - i, h, e, pts, "D88C2C")
		for j = 1, 5 do k:stroke(964 - i, h, e, { { -s * 0.5 + j, -s * 0.1, 0.1 }, { -s * 0.4 + j, s * 0.12, 0.2 }, { -s * 0.3 + j, -s * 0.1, 0.1 } }, "D88C2C") end
	end
	for i = 0, 11 do k:band(966, i * 30, 56, 40, 0.24, "DC9430", i) end
	k:rose(955, -42, 13, 8, 2.6, "B82A7E") k:rose(954, 46, 11, 4.6, 1.4, "D0508E") k:rose(953, 4, 36, 4.4, 1.7, "3A8EA6") k:rose(952, 110, 14, 8, 2.6, "B82A7E") k:rose(951, -120, 12, 6, 2, "C83C86") k:rose(950, 175, 16, 7, 2.4, "3A8EA6")
	k:ridge(935, 0.8, 0.9, "D88A86", 3)
end
function LAND.lomat(k) -- the flat top of an island: past the edge, the cliff, and then the sea
	local r1, r2, r3 = hex("A91E69"), hex("8C1852"), hex("66083B")
	local g1, g2 = hex("5A7004"), hex("698402")
	local s1, s2, s3, s4 = hex("1C6C84"), hex("2C8298"), hex("C08478"), hex("DC9C80")
	k:land(function(x, z, d)
		local o = max(abs(x), abs(z)) + 12 * noise(x, z, 0.03, 4)
		return -rise(122, 142, o) * 52
	end, function(x, z, y, d)
		if y < -50 then local n = noise(x, z, 0.02) + (d - 460) / 160 return n > 0.6 and s4 or n > 0 and s3 or noise(x, z * 3, 0.03) > 0.25 and s2 or s1 end
		if y < -3 then return ({ r1, r2, r3 })[math.floor(math.atan2(x, z) * 8) % 3 + 1] end
		return noise(x, z, 0.04) > 0 and g1 or g2
	end)
	for i, q in { { -58, 42, 44 }, { 58, -12, 44 }, { 14, 82, 32 }, { -72, -52, 34 }, { 88, 76, 28 }, { 84, -84, 30 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "6E8A00" or "566A04", 0.04 + i * 0.006, 0.14) end
	k:mark(0, 0, 0, 40, "D8A45A", 0.085, 0.1) k:mark(0, 0, 0, 34, "E8BA72", 0.095, 0.1) -- a clearing of sand
	for i, q in { { 0, 60, 1.57, 110, 13 }, { -60, 0, 0.1, 110, 10 }, { 58, -34, -0.6, 120, 10 } } do k:flow(q[1], q[2], q[3], q[4], q[5], "E8BA72", 0.1, i) end
	for s = -1, 1, 2 do k:ribbon({ { -40, 24 + s * 6, 2.6 }, { -52, 24 - s * 6, 2.6 } }, "B01414", 0.12 + s * 0.004) end -- X
	for i = 0, 8 do local t = i / 9 k:ribbon({ { -36 + t * 60, 22 - t * 50 + sin(t * 6) * 8, 1.2 }, { -33 + t * 60, 20 - t * 50 + sin(t * 6 + 0.4) * 8, 1.2 } }, "B01414", 0.13) end
end
function FAR.lomat(put, at, rng)
	ring(rng, 15, 215, 420, function(h, d, i) put("isle" .. i % 2 + 1, at(h, d, -53) * A(0, i * 1.3, 0), rng:NextNumber(0.7, 1.7)) end, 13)
	ring(rng, 26, 118, 132, function(h, d, i) put("bush" .. i % 2 + 1, at(h, d, -1) * A(0, i, 0), rng:NextNumber(1, 1.9)) end, 24)
	ring(rng, 12, 116, 128, function(h, d, i) put("palm", at(h, d, 0) * A(0, i * 2, 0), rng:NextNumber(1, 1.6)) end, 26)
	for i, h in { -72, 78, 140 } do put("isle1", at(h, 222, -53), 1.02) put("bridge", at(h, 164, -1) * A(0, math.pi / 2, 0), 1) end
end
local function bush(k, seed, r)
	local rng, c = Random.new(seed), { hex("6E8A00"), hex("5A7004"), hex("80A100"), hex("4C6204") }
	for i = 1, 11 do
		local a, d = i * 2.4, r * math.sqrt(i / 11) * 0.8
		local s = r * rng:NextNumber(0.3, 0.46)
		k.s:blob(CF(cos(a) * d, r * 0.62 - d * 0.45 + s * 0.2, sin(a) * d) * A(0, i, 0), s, s * 0.8, s, 8, 0, function(t) return 1 + 0.13 * sin(t * 5 + i) end, c[i % 4 + 1])
	end
end
local function palm(k, cf, h)
	local w, l, l2 = hex("832E00"), hex("106300"), hex("2A7E08")
	k.s:tube({ cf * V(0, -1, 0), cf * V(h * 0.05, h * 0.4, 0), cf * V(h * 0.16, h * 0.8, 0), cf * V(h * 0.24, h, 0) }, { h * 0.07, h * 0.05, h * 0.042, h * 0.03 }, 7, 1, { w, hex("712200"), w, w })
	local top = cf * CF(h * 0.24, h, 0)
	for i = 0, 8 do
		local q = top * A(0, i / 9 * TAU, 0) * A(0.25, 0, 0)
		k:wave(q * A(0, math.pi / 2, 0), { { 0, 0, h * 0.03 }, { h * 0.18, h * 0.1, h * 0.1 }, { h * 0.36, h * 0.03, h * 0.09 }, { h * 0.5, -h * 0.13, 0.05 } }, i % 2 == 0 and l or l2)
		local e = q * A(0, math.pi / 2, 0)
		for s = -1, 1, 2 do k:face(e * V(h * 0.2, -9, 0), i % 2 == 0 and l2 or l, e * V(0, 0, 0), e * V(h * 0.18, h * 0.1, 0), e * V(h * 0.2, h * 0.05, s * h * 0.09)) k:face(e * V(h * 0.2, -9, 0), i % 2 == 0 and l or l2, e * V(h * 0.18, h * 0.1, 0), e * V(h * 0.5, -h * 0.13, 0), e * V(h * 0.34, -h * 0.03, s * h * 0.09)) end
	end
end
function MAKE.palm(k) palm(k, CF(), 18) return V(18, 20, 18) end
for i = 1, 2 do
	MAKE["bush" .. i] = function(k) bush(k, i * 3, 7) return V(14, 8, 14) end
	MAKE["isle" .. i] = function(k)
		local rng = Random.new(i * 21)
		local c = { "A91E69", "8C1852", "66083B", "7C1048" }
		for j, q in { { 0, 0, 30, 46 }, { -20, 8, 20, 34 }, { 22, -6, 18, 28 } } do
			if i == 2 and j == 3 then continue end
			k:round(CF(q[1], 0, q[2]) * A(0, j, 0), { { -4, q[3] * 1.05, hex(c[3]) }, { q[4] * 0.3, q[3] * 0.86, hex(c[j % 2 + 1]) }, { q[4] * 0.6, q[3] * 0.92, hex(c[2]) }, { q[4], q[3] * 0.98, hex(c[1]) }, { q[4], 0, hex("5A7004") } }, 7)
			for f = 0, 8 do local a = f / 9 * TAU + j k:spike(CF(q[1] + cos(a) * q[3] * 0.84, -4, q[2] + sin(a) * q[3] * 0.84), q[3] * 0.24, q[4] * rng:NextNumber(0.5, 0.96) + 4, 5, c, 0, 2, rng, 0.35) end
			local from = #k.s.P
			bush(k, i * j + 2, q[3] * 1.06)
			for p = from + 1, #k.s.P do k.s.P[p] += V(q[1], q[4] - 1, q[2]) k.s.core[p] += V(q[1], q[4] - 1, q[2]) end
			palm(k, CF(q[1] + q[3] * 0.3, q[4] + q[3] * 0.4, q[2] - q[3] * 0.4) * A(0, j * 2, 0), 17) palm(k, CF(q[1] - q[3] * 0.5, q[4] + q[3] * 0.25, q[2]) * A(0, j * 3 + 1, 0), 14)
		end
		return V(90, 80, 70)
	end
end
function MAKE.plinth(k) -- the rock her castle came down on, and what grows round its foot
	local rng, c = Random.new(17), { "A91E69", "8C1852", "66083B", "7C1048" }
	k:round(CF(), { { -1, 33, hex(c[3]) }, { 4, 29, hex(c[1]) }, { 8, 30, hex(c[2]) }, { 11, 31, hex("5A7004") }, { 11, 0, hex("5A7004") } }, 11)
	for i = 0, 13 do local a = i / 14 * TAU k:spike(CF(cos(a) * 28, -1, sin(a) * 28), 6, rng:NextNumber(6, 11.6), 5, c, 0, 2, rng, 0.35) end
	for i = 0, 15 do
		local a, from = i / 16 * TAU + 0.2, #k.s.P
		bush(k, i + 3, 6)
		for p = from + 1, #k.s.P do local d = V(cos(a) * 27, 9.4, sin(a) * 27) k.s.P[p] += d k.s.core[p] += d end
	end
	return V(68, 14, 68)
end
function MAKE.bridge(k) -- along X, 90 long, sagging
	local w, d = hex("832E00"), hex("5E2000")
	local function y(x) return -7 * cos(x / 45 * math.pi / 2) end
	for i = -22, 22 do k:box(CF(i * 2, y(i * 2), 0) * A(0, i % 3 * 0.03, 0.12 * sin(i / 22 * 1.5)), 1.6, 0.5, 7, i % 2 == 0 and w or d) end
	for s = -1, 1, 2 do
		for h = 1, 2 do local p, r = {}, {} for i = 0, 12 do local x = (i / 12 - 0.5) * 90 p[i + 1] = V(x, y(x) + h * 2, s * 3.6) r[i + 1] = 0.22 end k.s:tube(p, r, 5, 1, { d, d, d, d, d, d, d, d, d, d, d, d, d }) end
		for i = -5, 5 do local x = i * 9 k:box(CF(x, y(x), s * 3.6), 0.6, abs(i) == 5 and 8 or 4.6, 0.6, w) end
	end
	return V(90, 12, 8)
end
function MAKE.chest(k)
	local a, b, g = hex("7A2E08"), hex("5A1E04"), hex("E8A818")
	k:box(CF(0, 0, 0), 6, 3.2, 4, a, 1.04, b)
	for _, x in { -2.8, 0, 2.8 } do k:box(CF(x, 0, 0), 0.6, 3.4, 4.3, g, 1.04) end
	local lid = CF(0, 3.2, 2) * A(-0.9, 0, 0)
	local pts = {}
	for i = 0, 6 do local t = i / 6 * math.pi pts[i + 1] = { cos(t) * 2.1 - 2.1, sin(t) * 1.6 } end
	k:prism(lid * CF(-3.1, 0, 0) * A(0, math.pi / 2, 0) * A(0, math.pi, 0), pts, 6.2, a, b)
	k:box(CF(0, 1.9, -2.2), 1.2, 1.5, 0.3, g)
	k:glow(function() for i = 1, 22 do local t = i * 2.4 local r = math.sqrt(i / 22) k:pyr(CF(cos(t) * r * 2.6, 3 + (1 - r) * 1.2, sin(t) * r * 1.6 - 0.1) * A(0.3, i, 0.2), 0.55, 0.3, 8, shine("FFD21E"), shine("F2A800")) end end)
	return V(6.4, 6, 5)
end

------------------------------------------------------------------ Caves and Silence
local DEEP = { "005982", "005377", "004869", "003C5C", "002D4F" }
function SKY.locas(k, rng) -- the roof is lost in the dark; the walls are columns of rock
	k:grade({ { 14, "060C1C" }, { 24, "02050C" }, { 90, "000000" } }, 1, 2)
	for lay, c in { { "0A1428", "0C192F" }, { "11203A", "0C192F" } } do
		for i = 0, 71 do
			local h, t = i * 5 + lay * 2, 15 - lay * 4 + 5 * abs(sin(i * 1.7 + lay)) + rng:NextNumber(0, 3)
			k:patch(955 - lay * 10 - i * 0.05, hex(c[i % 2 + 1]), { h - 2.9, -8 }, { h + 2.9, -8 }, { h + 2.5, t - 2 }, { h + 1, t }, { h - 1.2, t - 0.4 }, { h - 2.6, t - 2.4 })
			if i % 2 == lay % 2 then k:patch(944 - lay * 10 - i * 0.05, hex(i % 4 == 0 and "163050" or "081224"), { h - 0.4, -6 }, { h + 0.3, -6 }, { h + 0.1, t - 3 }, { h - 0.2, t - 4 }) end
			if i % 5 == lay then for j = 0, 1 do local e = 4 + j * 4 + rng:NextNumber(0, 2) k:oval(932 - lay * 10, h + rng:NextNumber(-1.4, 1.4), e, 0.7, 1.1, 0, "02060E") end end -- openings, up in the wall
		end
	end
	k:ridge(920, 1, 0.8, "003C5C", 3)
end
function LAND.locas(k) -- the floor is rings within rings, as if something had been dropped in it
	k:land(function(x, z, d) return -rise(120, 170, d) * 3 + rise(230, 440, d) * (26 + 16 * noise(x, z, 0.01)) end, function(x, z, y, d)
		return hex(DEEP[({ 3, 1, 4, 2, 5, 3 })[math.floor((d + 16 * noise(x, z, 0.008)) / 17) % 6 + 1]])
	end)
	for i, q in { { 140, "003C5C" }, { 122, "005377" }, { 106, "004869" }, { 92, "002D4F" }, { 80, "005377" }, { 66, "003C5C" }, { 54, "005982" }, { 40, "004869" }, { 28, "0A6A94" }, { 14, "004869" } } do
		local r = q[1]
		if r > 112 then continue end
		k:mark(0, -8, 0, r, q[2], 0.035 + i * 0.008, 0.022)
	end
	for i = 1, 26 do local a, r = i * 2.4, 22 + i * 3.4 k:mark(cos(a) * r, -8 + sin(a) * r, 0, 1.8 + i % 3, "02101E", 0.13, 0.1) end -- little holes
end
function FAR.locas(put, at, rng)
	ring(rng, 18, 150, 240, function(h, d, i) put(i % 2 == 0 and "cavemouth" or "stalagmite", at(h, d, -3), rng:NextNumber(1.2, 2.2)) end, 16)
	for i, q in { { -34, 210 }, { 30, 190 }, { 74, 170 }, { -80, 180 }, { 128, 200 }, { -136, 190 }, { 172, 230 } } do put("fall", at(q[1], q[2], 0), rng:NextNumber(1.6, 2.4)) end
	put("rounddoor", at(52, 300, -2), 1.5) put("rounddoor", at(-104, 300, -2), 1.5)
	for i = 1, 40 do put("stalactite", at(i * 137.5 % 360, 60 + i * 6, 150 + i % 5 * 12), rng:NextNumber(1, 2.4)) end
end
function MAKE.stalagmite(k)
	local rng = Random.new(5)
	for i, q in { { 0, 0, 4.6, 22, 1 }, { 5, 1, 3.4, 13, 0.5 }, { -4.6, -1, 3.6, 15, -0.6 }, { 1, -4.4, 2.6, 8, 0 } } do k:spike(CF(q[1], -1, q[2]), q[3], q[4], 7, { "004869", "003C5C", "005377", "002D4F" }, q[5], 4, rng, 0.9) end
	return V(16, 21, 12)
end
function MAKE.stalactite(k) k:spike(A(math.pi, 0, 0), 9, 46, 6, { "0C192F", "11203A", "0A1428" }, 2, 4, Random.new(3), 1.2) return V(18, 46, 18) end
function MAKE.cavemouth(k)
	local rng = Random.new(2)
	k:spike(CF(0, -1, 2), 14, 17, 9, { "004869", "003C5C", "005377", "00406A" }, 0, 4, rng, 0.45, 0.8)
	local function arch(z, w, h, col) local pts = {} for i = 0, 10 do local a = i / 10 * math.pi pts[i + 1] = V(cos(a) * w, sin(a) * h, z) end k:face(V(0, 2, z + 5), hex(col), table.unpack(pts)) end
	arch(-10.6, 7, 10.4, "005F88") arch(-10.8, 5.4, 8.6, "021226") arch(-10.9, 3.4, 5.6, "01060E")
	return V(28, 16, 24)
end
function MAKE.fall(k)
	k:glow(function()
		for i, q in { { 0, 2.6, "0E8E92" }, { -0.9, 0.5, "00F7FF" }, { 0.7, 0.8, "00D8E8" }, { 0.1, 0.3, "9AFFFF" }, { 1.5, 0.3, "00F7FF" } } do
			k:wave(CF(0, 0, -i * 0.15), { { q[1] - 1, 70, q[2] * 1.6 }, { q[1] - 0.3, 60, q[2] }, { q[1], 30, q[2] }, { q[1], 8, q[2] * 1.1 }, { q[1] * 1.4, 0, q[2] * 1.9 } }, shine(q[3]))
		end
		for i, r in { 7, 5, 3 } do local c = shine(({ "075E66", "0E8E92", "00E0EE" })[i]) for j = 0, 19 do local a, b = j / 20 * TAU, (j + 1) / 20 * TAU k:face(V(0, -20, 0), c, V(cos(a) * r, 0.1 * i, sin(a) * r * 0.8), V(cos(b) * r, 0.1 * i, sin(b) * r * 0.8), V(cos(b) * (r - 0.8), 0.1 * i, sin(b) * (r - 0.8) * 0.8), V(cos(a) * (r - 0.8), 0.1 * i, sin(a) * (r - 0.8) * 0.8)) end end
	end)
	return V(14, 70, 12)
end
function MAKE.rounddoor(k) -- 4183: the stair, the arch, and the great round lid over it
	local a, b, c, d = hex("005377"), hex("004869"), hex("003C5C"), hex("002D4F")
	k:box(CF(0, 0, 8), 74, 26, 20, c, 0.94, a) k:box(CF(0, 26, 10), 60, 14, 18, b, 0.9, a) k:box(CF(0, 40, 12), 40, 12, 14, c, 0.8, a)
	for i = 0, 11 do k:box(CF(0, 0, -26 + i * 2.2), 16 - i * 0.3, 1.2 + i * 1.1, 2.3, i % 2 == 0 and b or a, 1, a) end
	local function disc(y, z, r, col, sq) local pts = {} for i = 0, 23 do local t = i / 24 * TAU pts[i + 1] = V(cos(t) * r, y + sin(t) * r * (sq or 1), z) end k:face(V(0, y, z + 6), col, table.unpack(pts)) end
	k:prism(CF(0, 13, -3.2), outline(17, 17, { arch = true }), 3, a, d) k:prism(CF(0, 13, -3.5), outline(12, 14, { arch = true }), 0.4, hex("01060E"), d)
	k:prism(CF(0, 32, -1), outline(30, 26, { arch = true }), 6, b, d)
	disc(44, -1.2, 11.6, a) disc(44, -1.3, 10.4, d)
	for i = 0, 11 do local t = i / 12 * TAU local m = V(cos(t) * 5.2, 44 + sin(t) * 5.2, -1.45) for j = 0, 15 do local p, q = j / 16 * TAU, (j + 1) / 16 * TAU k:face(m + V(0, 0, 5), a, m + V(cos(p) * 4.8, sin(p) * 4.8, 0), m + V(cos(q) * 4.8, sin(q) * 4.8, 0), m + V(cos(q) * 4.4, sin(q) * 4.4, 0), m + V(cos(p) * 4.4, sin(p) * 4.4, 0)) end end
	return V(74, 58, 46)
end

------------------------------------------------------------------ Tents and Mirth
function SKY.lotam(k, rng) -- stripes of brown light, all of them meeting overhead
	local set = { "411800", "1C2200", "312900", "523100", "181700", "5A3100", "392900", "310800", "343201", "473100", "211E00", "4A2400" }
	local h, i = 0, 0
	while h < 360 do
		local w = i % 47 == 46 and 360 - h or min(rng:NextNumber(4, 11), 360 - h)
		local c = hex(set[i % #set + 1])
		for j = 0, 6 do
			local e0, e1 = -14 + j * 14.8, -14 + (j + 1) * 14.8
			k:patch(1000, c:Lerp(hex("7A4600"), max(0, 0.34 - j * 0.09)), { h, e0 }, { h + w, e0 }, { h + w, e1 }, { h, e1 })
		end
		h += w i += 1
	end
	k:ridge(930, 2, 2, "2A1A50", 4) k:ridge(925, 0.4, 1.6, "3A1E60", 7)
end
function LAND.lotam(k) -- the top of a striped drum, its sides going down among the tents
	local o1, o2, p = hex("F53F00"), hex("FF7800"), { hex("5A1E78"), hex("6E2A86"), hex("3E4A24"), hex("3A2A70") }
	k:land(function(x, z, d) return -rise(115, 124, max(abs(x), abs(z))) * 74 + rise(200, 460, d) * (24 + 20 * noise(x, z, 0.01)) end, function(x, z, y, d)
		if y > -73 and d < 190 then return (math.atan2(x, z) * 14 - y * 0.03) // 1 % 2 == 0 and o1 or o2 end
		return p[math.floor(noise(x, z, 0.02) * 2 + y * 0.05) % 4 + 1]
	end)
	for i = -7, 7 do -- the cloth, in wide bent stripes
		local pts = {}
		for j = 0, 14 do local t = j / 14 pts[j + 1] = { -115 + t * 230, i * 30 + (t - 0.5) * 90 + 10 * sin(t * 4 + i * 0.2), 13 } end
		k:ribbon(pts, "E8260E", 0.06)
	end
	for s = 0, 3 do local c, q = cos(s * math.pi / 2), sin(s * math.pi / 2) k:ribbon({ { 112 * c - 114.8 * q, 112 * q + 114.8 * c, 5 }, { 112 * c + 114.8 * q, 112 * q - 114.8 * c, 5 } }, "FFA01E", 0.09) end -- its hem
end
function FAR.lotam(put, at, rng)
	ring(rng, 15, 175, 240, function(h, d, i) put("bigtop" .. i % 2 + 1, at(h, d, -76) * A(0, i, 0), rng:NextNumber(1.2, 2)) end, 12)
	ring(rng, 22, 290, 480, function(h, d, i) put("bigtop" .. i % 2 + 1, at(h, d, -66) * A(0, i, 0), rng:NextNumber(2.2, 3.6)) end)
	ring(rng, 12, 136, 200, function(h, d, i) adrift(put("starball", at(h, d, rng:NextNumber(-10, 34)), rng:NextNumber(1, 2)), 3, rng:NextNumber(0.4, 0.7), rng:NextNumber(-0.2, 0.2)) end, 14)
end
for i = 1, 2 do
	MAKE["bigtop" .. i] = function(k) -- canvas hauled up a pole and pegged out, blue at the top and purple in the folds
		local prof = { { 0, 24 }, { 7, 17.4 }, { 15, 12.6 }, { 25, 8.4 }, { 36, 4.8 }, { 46, 2 }, { 51, 0.7 } }
		local cols = { { "8A2A9E", "5A1E78" }, { "6A3AA8", "46287E" }, { "3E56B4", "2E3C8C" }, { "2E78C4", "24589C" }, { "38A0DC", "2A78B4" }, { "50C0F0", "3490C8" } }
		local n = 14
		for j = 1, #prof - 1 do for a = 0, n - 1 do
			local function at(q, p) local t = q / n * TAU local r = p[2] * (q % 2 == 0 and 1.12 or 0.86) return V(cos(t) * r, p[1] - (q % 2 == 0 and 0 or 0.8), sin(t) * r) end
			k:face(V(0, prof[j][1] - 4, 0), hex(cols[j][(a + (i == 1 and 0 or j)) % 2 + 1]), at(a, prof[j]), at(a + 1, prof[j]), at(a + 1, prof[j + 1]), at(a, prof[j + 1]))
		end end
		k:box(CF(0, 50, 0), 0.8, 10, 0.8, hex("1A2438"))
		k:glow(function() k.s:blob(CF(0, 61, 0), 1.9, 1.9, 1.9, 10, 0, nil, shine("9AF0FF")) for a = 0, 7 do k:pyr(CF(0, 61, 0) * A(0, 0, a / 8 * TAU), 0.5, 4.6, 3, shine("40C0FF")) end end)
		return V(54, 66, 54)
	end
end
function MAKE.starball(k)
	k.s:blob(CF(0, 5, 0), 5, 5, 5, 20, 0, nil, hex("F55010"))
	for s = 0, 1 do
		local f = A(0, s * math.pi, 0) * CF(0, 5, -4.6)
		for i = 0, 4 do -- the star, wrapped a little round it
			local function at(j, r) local a = j / 10 * TAU + TAU / 4 local x, y = cos(a) * r, sin(a) * r return f * V(x, y, 4.6 - math.sqrt(25.8 - r * r)) end
			k:face(V(0, 5, 0), hex("FFA83C"), at(i * 2 - 1, 1.4), at(i * 2, 3.2), at(i * 2 + 1, 1.4)) k:face(V(0, 5, 0), hex("FFA83C"), at(i * 2 - 1, 1.4), at(i * 2 + 1, 1.4), f * V(0, 0, -0.5))
		end
	end
	return V(10, 10, 10)
end
for i, c in { { "2E78C4", "E8E0F4" }, { "8A2A9E", "50C0F0" }, { "F53F00", "FFC040" } } do
	MAKE["tent" .. i] = function(k) -- a small one, striped, its door tied back
		local n, a, b = 12, hex(c[1]), hex(c[2])
		local prof = { { 0, 7.4 }, { 5.4, 7 }, { 5.2, 8 }, { 8, 5 }, { 11.4, 2.4 }, { 15, 0.4 } }
		for j = 1, #prof - 1 do for q = 0, n - 1 do
			local function at(x, p) local t = (x - 0.5) / n * TAU - TAU / 4 return V(cos(t) * p[2], p[1] - (j == 2 and 0 or 0), sin(t) * p[2]) end
			k:face(V(0, prof[j][1] - (j >= 3 and 3 or 0), 0), q == 0 and j == 1 and hex("120A1C") or q % 2 == 0 and a or b, at(q, prof[j]), at(q + 1, prof[j]), at(q + 1, prof[j + 1]), at(q, prof[j + 1]))
			if j == 3 then local x, y, z = at(q, prof[3]), at(q + 1, prof[3]), at(q + 0.5, { 3.9, 8 }) k:face(V(0, 4, 0), q % 2 == 0 and b or a, x, y, z) end -- the scalloped edge
		end end
		k:box(CF(0, 15, 0), 0.3, 3, 0.3, hex("2A2A3A")) k:face(V(0, 17, 5), b, V(0.1, 18, 0), V(3, 17.2, 0), V(0.1, 16.4, 0)) k:face(V(0, 17, -5), b, V(0.1, 18, 0), V(3, 17.2, 0), V(0.1, 16.4, 0))
		return V(16, 18, 16)
	end
end
function MAKE.lamp(k)
	local d = hex("1E2436")
	k:box(CF(), 2, 0.8, 2, d, 0.8) k:box(CF(0, 0.8, 0), 0.5, 11, 0.5, d, 0.8) k:box(CF(0, 11.6, 0), 1.4, 0.5, 1.4, d)
	k:glow(function() k.s:blob(CF(0, 13.4, 0), 1.3, 1.3, 1.3, 10, 0, nil, shine("9AF0FF")) for a = 0, 7 do k:pyr(CF(0, 13.4, 0) * A(0, 0, a / 8 * TAU), 0.34, 3, 3, shine("40C0FF")) end end)
	return V(2, 16.4, 2)
end

------------------------------------------------------------------ Dew and Glass
function SKY.lodag(k, rng)
	k:grade({ { 5, "1C4C9A" }, { 11, "143A86" }, { 20, "0C2666" }, { 34, "081A4A" }, { 90, "040A20" } }, 1, 3)
	k:stars(rng, 160, 12, 80, "88B8E8")
	for i, q in { { -36, 28, 11, 1 }, { 4, 44, 12, -1 }, { 40, 26, 11, 1 }, { 76, 42, 13, -1 }, { -76, 40, 12, 1 }, { 112, 24, 11, 1 }, { -112, 26, 11, -1 }, { 148, 44, 13, 1 }, { -150, 42, 12, -1 }, { 184, 24, 11, 1 }, { -16, 15, 6, 1 }, { 22, 16, 6, -1 }, { 60, 62, 11, 1 }, { -50, 62, 11, -1 }, { 180, 64, 11, 1 }, { -58, 20, 8, -1 }, { 58, 18, 7, 1 }, { 92, 14, 6, -1 }, { -92, 14, 7, 1 }, { 130, 13, 6, 1 }, { -132, 14, 7, -1 }, { 166, 13, 6, -1 }, { 20, 32, 8, 1 }, { -18, 32, 7, -1 } } do -- rings of light, many strands to each
		local s = q[3]
		for j = 1, 9 do
			local a = s * (0.34 + j * 0.075)
			k:arc(965 - i * 2 - j * 0.15, q[1] + sin(j * 2) * 0.4, q[2] + cos(j * 3) * 0.4, a, a * 0.92, i * 1.9 + j * 0.24 * q[4], q[4] * (5.8 - j * 0.2), s * 0.075, ({ "FFFFFF", "33CCFF", "CCFFFF", "1A66D8", "EEFFFF", "2A8CEC", "88E4FF", "FFFFFF", "1A66D8" })[j])
		end
		k:arc(964 - i * 2, q[1] + q[4] * s * 1.2, q[2] - s * 0.6, s * 1.5, s * 0.8, q[4] > 0 and 1.8 or 1.2, q[4] * 2.4, s * 0.1, "44CCEE") -- the tail of it, trailing off
	end
	k:ridge(935, 2.4, 1.4, "4E6E44", 2) k:ridge(930, 1, 1.2, "3A6A2A", 6)
end
function LAND.lodag(k)
	local a, b, c, d = hex("14A205"), hex("109002"), hex("1E7A02"), hex("3A6A2A")
	k:land(function(x, z, e) return rise(128, 420, e) * (12 + 26 * noise(x, z, 0.007)) end, function(x, z, y, e) return e > 420 and d or e > 280 and c or noise(x, z, 0.02) > 0 and a or b end)
	for i, q in { { -56, 42, 44 }, { 58, -14, 46 }, { 14, 82, 32 }, { -72, -50, 36 }, { 86, 76, 30 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "16AC06" or "0F8A01", 0.04 + i * 0.006, 0.12) end
	for i = 1, 90 do -- flowers no bigger than dew
		local t, r = i * 2.4, 11 * math.sqrt(i)
		k:mark(cos(t) * r, sin(t) * r, 0, 0.5 + i % 3 * 0.16, ({ "CCFFFF", "FF9AD8", "FFFFFF", "4AD8F0", "FFE06A" })[i % 5 + 1], 0.11, 0.1)
	end
end
function FAR.lodag(put, at, rng)
	ring(rng, 90, 114, 150, function(h, d, i) put("tuft_green", at(h, d, -0.4) * A(0, i, 0), rng:NextNumber(1, 2.2)) end)
	ring(rng, 22, 126, 230, function(h, d, i) put("curl" .. i % 4 + 1, at(h, d, 0) * A(0, rng:NextNumber(-0.8, 0.8), 0), rng:NextNumber(1, 2.4)) end, 22)
	ring(rng, 14, 250, 400, function(h, d, i) put("curl" .. i % 4 + 1, at(h, d, 8) * A(0, rng:NextNumber(-0.6, 0.6), 0), rng:NextNumber(2.6, 4.4)) end, 8)
end
for i, c in { { "E8301A", "FFB0A0" }, { "1890A0", "8AE8F0" }, { "E080D0", "FFE0F8" }, { "D8C8A0", "FFF8E0" } } do
	MAKE["curl" .. i] = function(k) -- a blade that has rolled itself up, candy-striped
		local p, r, col, s = {}, {}, {}, i % 2 == 0 and 1 or -1
		for j = 0, 30 do
			local t = j / 30
			if t < 0.4 then p[j + 1] = V(s * (2.6 * (t / 0.4) ^ 2 - 2.6), t / 0.4 * 9 - 0.6, 0)
			else local a, d = (t - 0.4) / 0.6 * 8.4, 3.6 * (1 - (t - 0.4) / 0.6 * 0.86) p[j + 1] = V(s * (3.6 - cos(a) * d), 8.6 + sin(a) * d, (t - 0.4) * 0.8) end
			r[j + 1] = 1.05 * (1 - t * 0.62)
			col[j + 1] = hex(c[j % 4 == 0 and 2 or 1])
		end
		k.s:tube(p, r, 9, 1, col)
		return V(11, 12.6, 3)
	end
end
function MAKE.bowlrim(k) -- the lip of the bowl and the line round its foot, on a bowl 96 across standing at the origin
	local c, d = hex("C8C0F4"), hex("8C84D8")
	local function hoop(y, r, w, col) local p, q, n = {}, {}, {} for i = 0, 40 do local a = i / 40 * TAU p[i + 1] = V(cos(a) * r, y, sin(a) * r) q[i + 1] = w n[i + 1] = col end k.s:tube(p, q, 6, 1, n) end
	hoop(80, 20, 1, c) hoop(78.4, 21.6, 0.5, d) hoop(66, 37.4, 0.35, c)
	return V(44, 80, 44)
end

------------------------------------------------------------------
Alternia.register(MAKE)
for name, paint in SKY do Alternia.paint(name, paint, LAND[name], FAR[name]) end

return Lands
