--[[ Dave's roof, Dirk's roof and Jake's Land, painted from the comic on client/Alternia's kit. Client only, nothing here collides.
Panels (page numbers are the comic's own), and what each one shows:
- daveapt (3545, 3718, 3336): the top of a tan block on grey girders, black above, a sea of lava red into orange below; a grey plant with four
  fans, a lattice mast; crows, swords, puppets, a skateboard; later the storeys Rose piled on, blocks and stairs on bare columns.
- dirkapt (6743, 6744): the same block, empty, rusting into a flat blue sea under heavy waves of teal cloud. Gulls. Nothing else in the world.
- lomax, Mounds and Xenon (act 6: 05656, 05657, 06204, 06205): hills cut into terraces, rings of blood-red standing stones, violet cloud, one
  thread of smoke. The panels are near black: every colour here is the panel's, lifted until it can be fought in. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Paint = require(Shared.Paint)
local B = require(Shared.Builders)
local Moons = require(script.Parent.Moons)
local Alternia = require(script.Parent.Alternia)
require(script.Parent.TrollLands) -- the ribbons, spikes and waves

local V, CF, A, hex, TAU, R90 = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2, math.pi / 2
local sin, cos, max = math.sin, math.cos, math.max
local Kit = Moons.Kit
local noise, rise, ring = Alternia.noise, Alternia.rise, Alternia.ring
local SKY, LAND, FAR, MAKE = {}, {}, {}, {}
local function shine(code) return Paint.glowing(hex(code)) end

------------------------------------------------------------------ shapes the kit didn't have
function Kit:turned(cf, list, n) -- Kit:round for shapes with flat steps: a level ring has no outside, so each is tilted a hair
	local out, up = {}, 0
	for i, q in list do
		local was = list[i - 1]
		if was and was[1] == q[1] then up += math.abs(q[2] - was[2]) * 0.03 + 0.005 end
		out[i] = { q[1] + up, q[2], q[3] }
	end
	self:round(cf, out, n)
end
function Kit:beam(a, b, w, col) self:box(CFrame.lookAt(a, b) * A(-R90, 0, 0), w, (b - a).Magnitude, w, col) end
function Kit:edged(cf, w, h, d, col, t) -- a white machine's block, with the comic's black line round it
	local ink = hex("0A0A0C")
	t = t or 0.16
	self:box(cf, w, h, d, col)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do self:box(cf * CF(x * w / 2, 0, z * d / 2), t, h, t, ink) end
		self:box(cf * CF(x * w / 2, h - t / 2, 0), t, t, d + t, ink)
		self:box(cf * CF(0, h - t / 2, x * d / 2), w + t, t, t, ink)
	end
end
function Kit:fan(cf, r, blade) -- lying flat, looking up: a dark well, its rim and the blades
	self:turned(cf, { { 0, r, hex("4A453F") }, { r * 0.16, r, hex("A39C92") }, { r * 0.16, r * 0.86, hex("2A2624") }, { r * 0.16, 0, hex("2A2624") } }, 14)
	for i = 0, 6 do
		local q, up = cf * CF(0, r * 0.24, 0) * A(0, i / 7 * TAU, 0), cf.UpVector * -9
		self:face(q.Position + up, hex(blade or "8B847B"), q * V(0, 0, 0), q * V(r * 0.1, 0, r * 0.8), q * V(r * 0.34, 0, r * 0.72))
	end
	self:turned(cf, { { r * 0.1, r * 0.16, hex("635C54") }, { r * 0.3, r * 0.16, hex("635C54") }, { r * 0.3, 0, hex("635C54") } }, 8)
end
function Kit:stone(cf, w, h, d, cols, rng) -- a rough upright: eight corners round, four rows, nothing quite straight
	local rows, mid = {}, cf * V(0, h / 2, 0)
	for i = 0, 3 do
		local t, row = i / 3, {}
		for j = 0, 5 do
			local a = (j + 0.5) / 6 * TAU
			local k = (1 - t * 0.16) * rng:NextNumber(0.88, 1.1)
			row[j + 1] = cf * V(math.clamp(cos(a) * 1.25, -1, 1) * w / 2 * k, h * t + (i == 3 and rng:NextNumber(-0.05, 0.03) * h or 0), math.clamp(sin(a) * 1.25, -1, 1) * d / 2 * k)
		end
		rows[i + 1] = row
	end
	for i = 1, 3 do for j = 1, 6 do self:face(mid, hex(cols[(i + j * 2 + rng:NextInteger(0, 1)) % #cols + 1]), rows[i][j], rows[i][j % 6 + 1], rows[i + 1][j % 6 + 1], rows[i + 1][j]) end end
	self:face(mid, hex(cols[1]), table.unpack(rows[4]))
end
function Kit:terrace(cf, r, h, n, seed, treads, risers) -- a hill cut into steps, every step following the one below, nearly
	local N = 34
	local function p(i, j, y)
		local a, t = j / N * TAU, i / n
		local q = r * (1 - t ^ 1.15) * (1 + 0.13 * sin(a * 2 + seed + i * 0.09) + 0.08 * sin(a * 5 + seed * 2 - i * 0.16)) + (i < n and 0.02 * r or 0)
		return cf * V(cos(a) * q, y, sin(a) * q)
	end
	for i = 0, n - 1 do
		local y0, y1 = i / n * h, (i + 1) / n * h
		for j = 0, N - 1 do
			self:face(cf * V(0, y0, 0), hex(risers[i % #risers + 1]), p(i, j, y0 - (i == 0 and 2 or 0)), p(i, j + 1, y0 - (i == 0 and 2 or 0)), p(i, j + 1, y1), p(i, j, y1))
			self:face(cf * V(0, y0 - 50, 0), hex(treads[(i + (noise(j, i, 0.31, seed) > 0.2 and 1 or 0)) % #treads + 1]), p(i, j, y1), p(i, j + 1, y1), p(i + 1, j + 1, y1), p(i + 1, j, y1))
		end
	end
end
function Kit:cog(r, h, e, s, n, col, hole) -- a wheel far off, against the sky
	local pts, m, c = {}, {}, cos(math.rad(e))
	for i = 0, 19 do local a = i / 20 * TAU pts[i + 1] = { h + cos(a) * s / c, e + sin(a) * s } m[i + 1] = { h + cos(a) * s * 0.42 / c, e + sin(a) * s * 0.42 } end
	self:patch(r, hex(col), table.unpack(pts))
	for i = 0, n - 1 do
		local a, q = i / n * TAU, {}
		for k, o in { { -0.13, 0.94 }, { 0.13, 0.94 }, { 0.08, 1.17 }, { -0.08, 1.17 } } do q[k] = { h + cos(a + o[1] * 14 / n) * s * o[2] / c, e + sin(a + o[1] * 14 / n) * s * o[2] } end
		self:patch(r, hex(col), table.unpack(q))
	end
	self:patch(r - 8, hex(hole), table.unpack(m))
	for i = 0, 2 do self:stroke(r - 14, h, e, { { cos(i * 1.047) * s * -0.5, sin(i * 1.047) * s * -0.5, s * 0.1 }, { cos(i * 1.047) * s * 0.5, sin(i * 1.047) * s * 0.5, s * 0.1 } }, col) end
end
function Kit:swell(r, e, amp, down, col, seed) -- a bank of cloud with a heaving top, in rows: one tall flat piece would sag in front of the next
	local function top(h) local a = math.rad(h) return e + amp * (sin(2 * a + seed) + 0.55 * sin(5 * a + seed * 2.3) + 0.2 * sin(9 * a + seed)) end
	local n = math.ceil(down / 5)
	for h = 0, 357, 3 do
		local a, b = top(h), top(h + 3)
		for j = 0, n - 1 do self:patch(r, hex(col), { h, a - j / n * (a - e + down) }, { h + 3, b - j / n * (b - e + down) }, { h + 3, b - (j + 1) / n * (b - e + down) }, { h, a - (j + 1) / n * (a - e + down) }) end
	end
end
local turning = {} -- wheels, about their own axle
function Alternia.turning(p, speed) if p then turning[p] = { p.CFrame, speed } end end
game:GetService("RunService").Heartbeat:Connect(function()
	local t = os.clock()
	for p, q in turning do if p.Parent then p.CFrame = q[1] * A(0, 0, t * q[2]) else turning[p] = nil end end
end)

------------------------------------------------------------------ the block both of them live on top of
local WALL, SHADE, ROOF, RIM = "BCA48D", "A17E5E", "938474", "A9957F"
local function flat(k, x, z, w, d, turn, col, y) -- a square of something lying on the roof
	local q = CF(x, y, z) * A(0, turn, 0)
	k:face(q * V(0, -40, 0), hex(col), q * V(-w / 2, 0, -d / 2), q * V(w / 2, 0, -d / 2), q * V(w / 2, 0, d / 2), q * V(-w / 2, 0, d / 2))
end
local function block(k, bottom, rust, depth)
	local rng = Random.new(612)
	for face = 0, 3 do -- the walls, torn off along the bottom
		local f, col = A(0, face * R90, 0) * CF(0, 0, -115.4), hex(face % 2 == 0 and WALL or SHADE)
		local cut = {}
		for i = 0, 22 do cut[i] = -46 + rng:NextNumber(-3, 3) + sin(i * 1.7 + face) * 2 end
		for i = 0, 21 do
			local x0, x1 = -115.4 + i * 10.491, -115.4 + (i + 1) * 10.491
			k:face(f * V(0, -20, 60), col, f * V(x0, -0.1, 0), f * V(x1, -0.1, 0), f * V(x1, cut[i + 1], 0), f * V(x0, cut[i], 0))
		end
		for i, x in { -78, -30, 34, 82 } do
			local w = f * CF(x, -30, 0)
			k:box(w * CF(0, 0, -0.3), 9, 15, 1, hex("635147"))
			k:strip(w * CF(0, 1, -0.95), 7, 6, hex("7693A1")) k:strip(w * CF(0, 7.6, -0.95), 7, 6, hex("86A6B4"))
			for b = 0, 4 do local q = f * CF(x + 16 + (b % 3) * 4.4, -14 - (b % 2) * 2.4 - (i % 2) * 12, -0.12) k:strip(q, 4, 1.8, hex(face % 2 == 0 and "A78F78" or "8C6B4E")) end
		end
	end
	k:face(V(0, 0, 0), hex("4A3A2E"), V(-115, -42, -115), V(115, -42, -115), V(115, -42, 115), V(-115, -42, 115))
	local steel, low = hex("636363"), hex(rust)
	local levels = math.ceil((-40 - bottom) / 38)
	for l = 0, levels - 1 do
		local y, c = -40 - l * 38, steel:Lerp(low, (l / max(levels - 1, 1)) ^ (depth or 1.4))
		local dark = c:Lerp(Color3.new(), 0.28)
		for _, x in { -104, -36, 36, 104 } do
			for _, z in { -104, -36, 36, 104 } do
				if math.abs(x) == 36 and math.abs(z) == 36 then continue end
				k:box(CF(x, y - 38, z), 7, 38.1, 7, c)
			end
		end
		for s = -1, 1, 2 do
			k:box(CF(0, y - 4, s * 104), 208, 5, 5, dark) k:box(CF(s * 104, y - 4, 0), 5, 5, 208, dark)
			for b = -1, 1 do
				local d = (b + l) % 2 == 0 and 1 or -1
				k:beam(V(b * 70 - 34, y - (d > 0 and 36 or 2), s * 104), V(b * 70 + 34, y - (d > 0 and 2 or 36), s * 104), 4, dark)
				k:beam(V(s * 104, y - (d > 0 and 36 or 2), b * 70 - 34), V(s * 104, y - (d > 0 and 2 or 36), b * 70 + 34), 4, dark)
			end
		end
	end
	-- the roof: strips of felt, patches over the leaks, the shade along the foot of its rim
	for i, q in { { -62, 40, 46 }, { 56, -28, 50 }, { 22, 84, 32 }, { -78, -62, 38 }, { 84, 66, 30 }, { -8, -16, 34 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "9A8B7A" or "8B7C6C", 0.03 + i * 0.004, 0.18) end
	for i = -2, 2 do flat(k, 0, i * 46 + 8, 229, 0.55, 0, "776A5C", 0.07) end
	for i = 0, 5 do for j = -2, 1 do flat(k, -92 + i * 38 + (j % 2) * 17, j * 46 + 31, 0.5, 46, 0, "7E7061", 0.072) end end
	for i, q in { { -44, 62, 22, 15, 0.1, "7A6D60" }, { 60, 18, 18, 24, -0.2, "81736A" }, { -84, -18, 16, 20, 0.05, "9F907E" }, { 34, -58, 24, 13, 0.3, "7A6D60" }, { 92, -86, 16, 18, 0, "9F907E" }, { -20, 100, 28, 11, 0.06, "81736A" } } do
		flat(k, q[1], q[2], q[3] + 1, q[4] + 1, q[5], "5E5247", 0.076 + i * 0.003) flat(k, q[1], q[2], q[3], q[4], q[5], q[6], 0.09 + i * 0.003)
	end
	for _, q in { { 70, 94 }, { -100, 52 }, { 100, -30 } } do -- drains
		flat(k, q[1], q[2], 5, 5, 0, "4A4038", 0.08) for i = -1, 1 do flat(k, q[1] + i * 1.3, q[2], 0.5, 4, 0, "938474", 0.1) end
		k:flow(q[1] * 0.86, q[2] * 0.86, math.atan2(q[2], q[1]), 34, 3.4, "7F7264", 0.066, q[1])
	end
	for i, q in { { 14, 40, 0.5 }, { -56, 6, 2.2 }, { 78, -6, 1.2 }, { -30, -74, 2.8 } } do -- cracks
		local pts, a, x, z = {}, q[3], q[1], q[2]
		for j = 0, 7 do pts[j + 1] = { x, z, 0.7 * (1 - j / 8) + 0.08 } a += rng:NextNumber(-0.9, 0.9) x += cos(a) * 3.4 z += sin(a) * 3.4 end
		k:ribbon(pts, "544940", 0.12)
	end
	for s = -1, 1, 2 do flat(k, 0, s * 111.4, 229, 5, 0, "7E7163", 0.13) flat(k, s * 111.4, 0, 5, 229, 0, "7E7163", 0.13) end
end

------------------------------------------------------------------ Dave's
function SKY.daveapt(k, rng)
	k:grade({ { -7, "FF3200" }, { -0.4, "FF1E00" }, { 1.6, "5A0A00" }, { 4, "2E0400" }, { 8, "180100" }, { 14, "0B0000" }, { 90, "000000" } }, 0.12, 1, -24)
	for i, q in { { -64, 19, 11, 14, "2A0A06" }, { 58, 22, 20, 16, "1A0504" }, { 108, 10, 12, 12, "220806" }, { -118, 20, 19, 16, "1C0604" }, { 168, 14, 15, 14, "1E0705" }, { -20, 9, 7, 12, "240906" }, { 26, 7, 5, 10, "2A0A06" }, { -88, 6, 8, 12, "2A0A06" } } do k:cog(985 - i * 9, q[1], q[2], q[3], q[4], q[5], "070000") end -- the clockwork the Land is made of
	for i = 1, 150 do -- sparks
		local h, e, s = rng:NextNumber(0, 360), rng:NextNumber(0.5, 34), rng:NextNumber(0.05, 0.16)
		k:patch(890, hex(i % 3 == 0 and "FFB020" or "E83A08"), { h - s, e }, { h, e - s }, { h + s, e }, { h, e + s })
	end
end
function LAND.daveapt(k)
	block(k, -300, "A82312", 1.1)
	k:glow(function() -- lava, brighter underneath you
		for _, q in { { 0, 190, "FF6A0C" }, { 190, 330, "FF5200" }, { 330, 560, "FF4400" }, { 560, 960, "FF3600" } } do k:mark(0, 0, q[1], q[2], shine(q[3]):ToHex(), -300) end
	end)
end
function FAR.daveapt(put, at, rng)
	put("storeys", CF(-104, -46, -196) * A(0, math.pi + 0.5, 0), 1)
	for i, q in { { 48, 330, 1.7 }, { 84, 420, 2.4 }, { -74, 400, 2.2 }, { -120, 340, 1.8 }, { 140, 380, 2.1 }, { 178, 440, 2.6 }, { 14, 560, 2.4 }, { -40, 620, 3 } } do
		put("clocktower", at(q[1], q[2], -304), q[3])
		local p = put("cogwheel", at(q[1] + 6, q[2] - 60, -270 + i % 3 * 24) * A(0, 0.2, 0), q[3])
		if p then turning[p] = { p.CFrame, i % 2 == 0 and 0.09 or -0.09 } end
	end
end
function MAKE.cogwheel(k)
	local c, d = hex("6A2A14"), hex("3E140C")
	for i = 0, 13 do k:prism(A(0, 0, i / 14 * TAU) * CF(0, 0, -5), { { -5, 40 }, { 5, 40 }, { 3.4, 51 }, { -3.4, 51 } }, 10, c, d) end
	k:turned(A(R90, 0, 0), { { -5, 0, c }, { -5, 42, d }, { 5, 42, c }, { 5, 0, c } }, 28)
	for i = 0, 4 do k:beam(V(0, 0, -5.4), V(cos(i / 5 * TAU) * 34, sin(i / 5 * TAU) * 34, -5.4), 4, hex("8A3A1A")) end
	k:turned(A(R90, 0, 0), { { -9, 0, c }, { -9, 9, d }, { 9, 9, c }, { 9, 0, c } }, 12)
	return V(102, 102, 18)
end
function MAKE.clocktower(k) -- brick, standing in it to the knees
	local c, d, e = hex("4A1810"), hex("34100A"), hex("6A2414")
	k:box(CF(), 40, 26, 40, d) k:box(CF(0, 26, 0), 30, 90, 30, c, 0.86) k:box(CF(0, 116, 0), 34, 6, 34, e) k:box(CF(0, 122, 0), 22, 26, 22, d) k:pyr(CF(0, 148, 0), 18, 20, 4, e, c)
	k:four(CF(), function(q) k:glow(function() for y = 0, 3 do k:lancet(q * CF(0, 36 + y * 19, -15.3 + y * 0.4), 5, 11, shine("FF8A14")) end end) end)
	return V(40, 168, 40)
end
function MAKE.storeys(k) -- what Rose piled up over his head: blocks, stairs and bare columns (3718)
	local a, b, t, g, w = hex(WALL), hex(SHADE), hex(ROOF), hex("636363"), hex("7693A1")
	local function box(x, y, z, W, h, d)
		local f = CF(x, y, z)
		k:box(f, W, h, d, b, 1, t)
		k:strip(f * CF(0, 0, -d / 2 - 0.1), W - 0.2, h, a)
		for i = 0, math.floor(W / 14) - 1 do for j = 0, math.floor(h / 20) - 1 do
			local q = f * CF((i - (math.floor(W / 14) - 1) / 2) * 13, 7 + j * 19, -d / 2)
			k:box(q * CF(0, 0, 0), 5.4, 8.6, 0.9, hex("635147")) k:strip(q * CF(0, 0.7, -0.6), 4, 7, w)
		end end
	end
	for _, x in { -24, 0, 24 } do for _, z in { -20, 20 } do k:box(CF(x, -250, z), 5, 252, 5, hex("745854")) end end
	for i = 0, 5 do for s = -1, 1, 2 do k:beam(V(-24, -14 - i * 40, s * 20), V(24, -50 - i * 40, s * 20), 3, hex("8A4038")) k:beam(V(24, -14 - i * 40, s * 20), V(-24, -50 - i * 40, s * 20), 3, hex("745854")) end end
	box(0, 0, 0, 60, 34, 50) box(-14, 34, 6, 30, 30, 34) box(20, 34, 10, 16, 58, 24)
	for i = 0, 6 do k:box(CF(4 + i * 3, 34 + i * 4.4, -12), 3.2, 4.6, 10, b, 1, t) end
	box(-20, 64, 0, 22, 62, 26) box(6, 70, -6, 24, 22, 24)
	for _, q in { { 0, 92, -10, 46 }, { 12, 92, -10, 46 }, { 22, 92, 4, 46 }, { -4, 92, 8, 46 } } do k:box(CF(q[1], q[2], q[3]), 3, q[4], 3, g) end
	box(16, 110, 4, 34, 20, 30) for i = 0, 5 do k:box(CF(-8 + i * 2.4, 126 + i * 3, -10), 3, 3.2, 8, b, 1, t) end
	box(-2, 138, 0, 66, 24, 48) k:box(CF(-2, 162, 0), 72, 5, 54, b, 1, t) k:box(CF(-2, 167, 0), 52, 9, 36, a, 1, t)
	return V(72, 426, 54)
end

------------------------------------------------------------------ Dirk's
function SKY.dirkapt(k, rng)
	k:grade({ { -0.4, "0051F7" }, { 1.6, "00DEE9" }, { 3.6, "00D6E0" }, { 6, "00CAD5" }, { 9, "00BFC9" }, { 90, "00A5B5" } }, 0, 1, -24)
	for i, q in { { 56, 4.4, "11C3D3", 1.2 }, { 46, 4, "30D1DF", 3.1 }, { 38, 3.8, "00A5B5", 5.6 }, { 30, 3.4, "1EC9D8", 0.7 }, { 21, 3, "00ADB6", 2.4 } } do k:swell(990 - i * 8, q[1], q[2], i == 5 and 22 or 20, q[3], q[4]) end
	for i, q in { { 11.4, "00B4BE" }, { 8.6, "00BFC9" }, { 6, "00CAD5" }, { 3.8, "00D6E0" }, { 1.8, "00DEE9" }, { -0.4, "0051F7" } } do k:swell(944 - i * 5, q[1], i == 6 and 0 or 0.25, q[1] + 6, q[2], i) end
	for i = 1, 12 do k:band(916 - i, i * 137.5 % 360, 22 + (i * 0.7549 % 1) * 26, rng:NextNumber(26, 60), rng:NextNumber(0.5, 1.1), i % 2 == 0 and "30D1DF" or "11C3D3", i) end
	for i = 1, 46 do -- gulls a long way out
		local h, e, s = rng:NextNumber(0, 360), rng:NextNumber(2, 30), rng:NextNumber(0.25, 0.7)
		k:stroke(900, h, e, { { -s * 1.6, s * 0.35, 0.03 }, { -s * 0.7, s * 0.5, s * 0.3 }, { 0, 0, s * 0.34 }, { s * 0.8, s * 0.6, s * 0.3 }, { s * 1.7, s * 0.3, 0.03 } }, "FFFFFF")
	end
end
function LAND.dirkapt(k)
	block(k, -200, "995529", 1.2)
	for i, q in { { 0, 260, "0A5CF7" }, { 260, 960, "0051F7" } } do k:mark(0, 0, q[1], q[2], q[3], -200) end
	local rng = Random.new(7)
	for i = 1, 90 do -- the sea catching the light
		local a, d = i * 2.4, rng:NextNumber(140, 860)
		local x, z, w = cos(a) * d, sin(a) * d, rng:NextNumber(8, 26) * (0.6 + d / 500)
		flat(k, x, z, w, w * 0.07, 0, i % 3 == 0 and "5A9CFF" or "2A74FF", -199.4)
	end
end
function FAR.dirkapt() end

------------------------------------------------------------------ what stands on both roofs
function MAKE.roofunit(k) -- the grey plant with four fans on it (6744)
	local a, b, c = hex("8B847B"), hex("6D655D"), hex("A39C92")
	k:box(CF(), 31, 1.4, 23, hex("544E48")) k:box(CF(0, 1.4, 0), 30, 13.6, 22, a, 1, hex("81766E")) k:box(CF(0, 15, 0), 31, 1, 23, c, 1, hex("81766E"))
	for s = -1, 1, 2 do
		local f = A(0, s < 0 and 0 or math.pi, 0) * CF(0, 0, -11.1)
		for i = 0, 2 do -- doors, creased from corner to corner
			local q = f * CF((i - 1) * 9.6, 2.4, 0)
			k:strip(q, 9, 11.6, b)
			k:face(q * V(0, 5, 5), c, q * V(-4.1, 0.4, -0.1), q * V(4.1, 0.4, -0.1), q * V(0, 5.8, -0.1)) k:face(q * V(0, 5, 5), hex("7B736A"), q * V(-4.1, 11.2, -0.1), q * V(4.1, 11.2, -0.1), q * V(0, 5.8, -0.1))
		end
		local g = A(0, s * R90, 0) * CF(0, 0, -15.1)
		for i = 0, 9 do k:strip(g * CF(0, 2.6 + i * 1.15, 0), 20, 0.6, b) end
	end
	for x = -1, 1, 2 do for z = -1, 1, 2 do k:fan(CF(x * 7.2, 16, z * 5.4), 4.8) end end
	return V(31, 17, 23)
end
function MAKE.acbox(k)
	local a, b, c = hex("8B847B"), hex("6D655D"), hex("A39C92")
	k:box(CF(), 10.4, 0.7, 8.4, hex("544E48")) k:box(CF(0, 0.7, 0), 10, 5, 8, a, 1, hex("81766E"))
	for i = 0, 3 do local f = A(0, i * R90, 0) * CF(0, 0, i % 2 == 0 and -4.06 or -5.06) for j = 0, 5 do k:strip(f * CF(0, 1.4 + j * 0.68, 0), i % 2 == 0 and 8.6 or 6.6, 0.36, b) end end
	k:fan(CF(-1.4, 5.7, 0), 3) k:box(CF(3.4, 5.7, 0), 2, 1.4, 5, c)
	k:beam(V(5, 2, 2.6), V(8, 2, 2.6), 0.8, c) k:beam(V(8, 2.3, 2.6), V(8, -0.4, 2.6), 0.8, c)
	return V(13, 7, 9)
end
function MAKE.vent1(k) -- a stack in a tin hat
	local a, b, c = hex("8B847B"), hex("6D655D"), hex("A39C92")
	k:turned(CF(), { { 0, 1.9, hex("544E48") }, { 0.6, 1.9, a }, { 0.6, 1.2, a }, { 3, 1.2, b }, { 3.3, 1.4, b }, { 3.6, 1.2, a }, { 7, 1.2, a }, { 7, 0, hex("2A2624") } }, 12)
	k:four(CF(0, 6.9, 0), function(q) k:box(q * CF(0, 0, 1), 0.24, 1.2, 0.24, b) end)
	k:turned(CF(0, 8, 0), { { 0, 0, b }, { 0, 2.2, c }, { 1.1, 0, c } }, 12)
	return V(4.4, 9.1, 4.4)
end
function MAKE.vent2(k) -- one that bends over, and its two small brothers
	local a, b = hex("8B847B"), hex("6D655D")
	k.s:tube({ V(0, 0, 0), V(0, 3, 0), V(0, 5.6, 0), V(0, 7.2, -0.7), V(0, 7.7, -2.2), V(0, 7.2, -3.6), V(0, 6.2, -4) }, { 1, 1, 1, 1, 1, 1, 1.25 }, 10, 1, { a, a, b, a, b, a, b })
	k.s:blob(CF(0, 5.95, -4.05), 0.95, 0.2, 0.95, 10, 0, nil, hex("1C1A18"))
	k:turned(CF(), { { 0, 1.8, b }, { 0.5, 1.8, b }, { 0.5, 0, b } }, 10)
	for i, q in { { 2.6, 0.6, 4.4 }, { 3.8, -0.8, 3.1 } } do k:turned(CF(q[1], 0, q[2]), { { 0, 0.5, a }, { q[3], 0.5, a }, { q[3], 0.75, b }, { q[3] + 0.4, 0.75, b }, { q[3] + 0.4, 0, hex("2A2624") } }, 8) end
	return V(7, 9.1, 6.6)
end
function MAKE.mast(k) -- the lattice behind the plant, black against whatever the sky is
	local a, b, H, N = hex("2E2A2E"), hex("443E44"), 96, 12
	local function at(i, y) local w = 4.6 * (1 - y / H * 0.72) return V((i == 1 or i == 2) and w or -w, y, (i == 2 or i == 3) and w or -w) end
	for i = 1, 4 do
		local j = i % 4 + 1
		k:beam(at(i, 0), at(i, H), 0.8, a)
		for s = 0, N - 1 do
			local y0, y1 = s * H / N, (s + 1) * H / N
			k:beam(at(i, y1), at(j, y1), 0.45, b) k:beam(at(s % 2 == 0 and i or j, y0), at(s % 2 == 0 and j or i, y1), 0.4, b)
		end
	end
	k:box(CF(0, H, 0), 4, 1, 4, a) k:box(CF(0, H + 1, 0), 0.7, 17, 0.7, a)
	for i = 0, 5 do local q = CF(0, H - 14 + (i % 2) * 9, 0) * A(0, i / 6 * TAU, 0) k:box(q * CF(0, 0, -4.4), 1.5, 8, 0.9, b) k:beam(q * V(0, 4, 0), q * V(0, 4, -4.2), 0.5, a) end -- aerials
	k:glow(function() k:turned(CF(0, H + 18, 0), { { 0, 0, shine("FF2A10") }, { 0.9, 1.1, shine("FF2A10") }, { 2, 0, shine("FF7A40") } }, 8) end)
	return V(11, 116, 11)
end
function MAKE.hut(k) -- the way down
	k:box(CF(), 16, 12, 12, hex(SHADE), 1, hex(RIM)) k:strip(CF(0, 0, -6.06), 15.9, 12, hex(WALL))
	k:box(CF(0, 12, 0), 17, 1, 13, hex(RIM), 1, hex(ROOF))
	k:box(CF(2.6, 0, -6), 5.6, 9.4, 0.7, hex("635147")) k:strip(CF(2.6, 0, -6.45), 4.4, 8.6, hex("2E2420"))
	for i = 0, 3 do k:box(CF(2.6, 6 - i * 2, -6.2 + i * 0.05), 4.4, 0.4, 0.5, hex("4E3E36")) end -- stairs going down in the dark
	for _, q in { { -5, 8 }, { -3.4, 6.9 }, { -5.6, 5.8 }, { -4, 2.6 }, { -2.6, 1.5 } } do k:strip(CF(q[1], q[2], -6.12), 1.9, 0.9, hex("A78F78")) end
	k:box(CF(5.6, 9.2, -6.3), 1.4, 0.8, 1, hex("4A4038"))
	k:glow(function() k:strip(CF(5.6, 9.3, -6.86), 1, 0.5, shine("FFD890")) end)
	return V(17, 13, 13)
end
function MAKE.alchemiter(k) -- white, round pad, keys, and the arm that looks down at it (3637)
	local w, g, ink = hex("E8E8EC"), hex("C4C4CC"), hex("121214")
	k:edged(CF(0, 0, 0), 18, 2.6, 14, w) k:edged(CF(0, 0, 0), 14, 2.8, 17, w)
	for i = 0, 10 do for s = -1, 1, 2 do k:strip(CF(i * 1.2 - 6, 1.9, s * 8.56) * A(0, s < 0 and 0 or math.pi, 0), 0.24, 0.24, ink) end end
	k:turned(CF(-0.6, 2.8, 1), { { 0, 6.2, ink }, { 0.25, 6.2, g }, { 1, 5.8, w }, { 2, 5.8, ink }, { 2.2, 5.9, ink }, { 2.2, 5.6, w }, { 2.25, 0, w } }, 28)
	for i = 0, 11 do local a, b = i / 12 * TAU, (i + 5) / 12 * TAU k:beam(V(cos(a) * 5.2 - 0.6, 5.1, sin(a) * 5.2 + 1), V(cos(b) * 5.2 - 0.6, 5.1, sin(b) * 5.2 + 1), 0.13, hex("9A9AA6")) end
	local desk = CF(-0.6, 2.7, -7.2) * A(-0.5, 0, 0)
	k:edged(desk, 11, 0.9, 3, w)
	k:glow(function() for i = 0, 3 do for j = 0, 1 do k:face(desk * V(i * 2.4 - 3.6, -5, 0), shine("7AF01E"), desk * V(i * 2.4 - 4.6, 1, j * 1.2 - 1), desk * V(i * 2.4 - 2.6, 1, j * 1.2 - 1), desk * V(i * 2.4 - 2.6, 1, j * 1.2 - 0.2), desk * V(i * 2.4 - 4.6, 1, j * 1.2 - 0.2)) end end end)
	k:turned(CF(7.6, 2.6, 6), { { 0, 1.1, w }, { 9, 1.1, ink }, { 9.3, 1.1, w }, { 18, 1.1, ink }, { 18.3, 1.1, w }, { 18.3, 0, w } }, 12) -- the post
	k:edged(CF(6.4, 13, 5) * A(0, 0.75, 0), 5, 2.4, 2.6, w) k:turned(CF(9.2, 14.2, 7.4) * A(R90, 0, 0), { { -1, 0, ink }, { -1, 1.3, ink }, { 1, 1.3, ink }, { 1, 0, ink } }, 10)
	k:turned(CF(1.6, 10.4, 2.4), { { 0, 0, ink }, { 0, 0.9, ink }, { 0.7, 1.3, ink }, { 2, 1.3, w }, { 2, 2.6, w }, { 6, 2.4, w }, { 7.2, 1.4, ink }, { 7.2, 1.7, ink }, { 8.8, 1.7, ink }, { 8.8, 0, ink } }, 14)
	k:turned(CF(-7.6, 2.6, 5.4), { { 0, 1.7, w }, { 3, 1.7, ink }, { 3.3, 1.9, w }, { 4.4, 1.9, ink }, { 4.7, 1.9, w }, { 4.7, 0, w } }, 12)
	return V(20, 21, 18)
end
function MAKE.toilet(k) -- it came through the roof with a note (3336)
	local w, g = hex("E8E8EC"), hex("C4C4CC")
	k:edged(CF(), 4.2, 1, 5.4, w, 0.12)
	k:turned(CF(0, 1, -0.8) * A(0, 0, 0), { { 0, 0.9, g }, { 0.9, 0.8, w }, { 1.8, 1.6, w }, { 2.2, 1.7, w }, { 2.2, 1.2, g }, { 1.7, 0, hex("8AB4D8") } }, 14)
	k:edged(CF(0, 1.4, 1.5), 3.4, 3.4, 1.4, w, 0.12) k:edged(CF(0, 4.8, 1.5), 3.7, 0.4, 1.7, w, 0.12)
	k:edged(CF(0, 3.1, 0.7) * A(-0.12, 0, 0), 3, 3.2, 0.3, w, 0.1)
	k:edged(CF(1.8, 0, -3.2) * A(0, 0.4, 0), 1.8, 0.7, 1.4, hex("26C83C"), 0.1)
	return V(5, 5.4, 7)
end
local function bird(k, cf, s, gull, peck)
	local c, d = hex(gull and "F0F2F4" or "141216"), hex(gull and "9AA4AE" or "26222C")
	local beak, neck = hex(gull and "F2B41E" or "3A3438"), peck and V(0, 0.55, -1.35) or V(0, 1.75, -0.8)
	k.s:blob(cf * CF(0, 1.05 * s, 0) * A(peck and -0.25 or 0.3, 0, 0), 0.5 * s, 0.5 * s, 1 * s, 9, 0, nil, c)
	k.s:tube({ cf * V(0, 1.2 * s, -0.5 * s), cf * (neck * s) }, { 0.36 * s, 0.32 * s }, 7, 1, { c, c })
	k.s:blob(cf * CF(neck * s), 0.38 * s, 0.36 * s, 0.42 * s, 8, 0, nil, c)
	k:pyr(cf * CF(neck * s) * CF(0, -0.03 * s, -0.32 * s) * A(-R90 - (peck and 0.7 or 0.1), 0, 0), 0.17 * s, 0.75 * s, 4, beak)
	for x = -1, 1, 2 do
		k:prism(cf * CF(x * 0.52 * s, 1.1 * s, -0.5 * s) * A(0, R90, 0), { { 0.1 * s, 0.3 * s }, { -1.6 * s, 0.05 * s }, { -1.9 * s, -0.25 * s }, { -0.5 * s, -0.42 * s }, { 0.1 * s, -0.2 * s } }, 0.1 * s, d, d)
		k:beam(cf * V(x * 0.2 * s, 0, 0), cf * V(x * 0.2 * s, 0.75 * s, 0.1 * s), 0.1 * s, beak)
		k:box(cf * CF(x * 0.2 * s, 0, -0.14 * s), 0.24 * s, 0.05 * s, 0.4 * s, beak)
	end
	k:beam(cf * V(0, 0.95 * s, 0.8 * s), cf * V(0, 0.65 * s, 1.7 * s), 0.34 * s, c)
end
for n, gull in { crow = false, gull = true } do
	MAKE[n .. 1] = function(k) bird(k, CF(), 1, gull) return V(1.2, 2.2, 3.2) end
	MAKE[n .. 2] = function(k) bird(k, CF(), 1, gull, true) return V(1.2, 1.7, 3.6) end
end
local PLUSH = { "FFE600", "FF8A1E", "3AD03A", "8A4AE0", "2A6AF0", "F2A0B8" }
for i = 1, 3 do
	MAKE["heap" .. i] = function(k) -- puppets, blades, the board: whatever was up here when it all came down (3336)
		local rng = Random.new(i * 21)
		for j = 1, 5 do
			local a, d = j * 1.26 + i, rng:NextNumber(0.6, 3.4)
			local q = CF(cos(a) * d, j > 3 and 0.9 or 0, sin(a) * d) * A(0, a * 2, 0) * A(rng:NextNumber(-0.3, 1.3), 0, rng:NextNumber(-0.5, 0.5))
			local c = hex(PLUSH[(i * 2 + j) % 6 + 1])
			k.s:blob(q * CF(0, 0.8, 0), 0.75, 0.95, 0.65, 9, 0, nil, c) k.s:blob(q * CF(0, 2.1, 0), 0.72, 0.7, 0.7, 9, 0, nil, c)
			for s = -1, 1, 2 do
				k.s:tube({ q * V(s * 0.6, 1.2, 0), q * V(s * 1.3, 0.9, -0.2), q * V(s * 1.6, 0.2, 0) }, { 0.24, 0.22, 0.26 }, 6, 1, { c, c, c })
				k.s:tube({ q * V(s * 0.35, 0.2, 0), q * V(s * 0.6, -0.1, -0.8), q * V(s * 0.6, 0.1, -1.4) }, { 0.28, 0.24, 0.3 }, 6, 1, { c, c, c })
				k.s:blob(q * CF(s * 0.28, 2.25, -0.62), 0.17, 0.17, 0.12, 7, 0, nil, hex("F4F4F6")) k.s:blob(q * CF(s * 0.28, 2.25, -0.74), 0.08, 0.08, 0.06, 6, 0, nil, hex("0A0A0C"))
			end
		end
		for j = 1, i == 2 and 3 or 2 do -- swords, one standing where it stuck
			local q = j == 1 and CF(3, -0.5, -1.6) * A(0.16, i, 0.12) or CF(rng:NextNumber(-3, 3), 0.25, rng:NextNumber(-4, 4)) * A(0, rng:NextNumber(0, 6), 0) * A(R90, 0, 0)
			k:prism(q * CF(0, 0, -0.08), { { -0.3, 0 }, { 0.3, 0 }, { 0.3, 4.6 }, { -0.1, 5.2 }, { -0.3, 5 } }, 0.16, hex("D8DEE6"), hex("8E98A6"))
			local hilt = j == 1 and q * CF(0, 0, 0) or q
			if j == 1 then hilt = q * CF(0, 5, 0) k:box(q * CF(0, 4.2, 0), 1.9, 0.26, 0.5, hex("2A2A2E")) k:box(hilt * CF(0, -0.6, 0), 0.4, 2, 0.4, hex("C22020")) else k:box(q * CF(0, -0.2, 0), 1.9, 0.26, 0.5, hex("2A2A2E")) k:box(q * CF(0, -2.1, 0), 0.4, 2, 0.4, hex("1C1C20")) end
		end
		if i == 1 then -- the board
			local q = CF(-3.6, 0.55, 2.2) * A(0, 0.6, 0)
			k:prism(q * A(R90, 0, 0) * CF(0, 0, -0.1), { { -0.9, -2.2 }, { -0.5, -2.9 }, { 0.5, -2.9 }, { 0.9, -2.2 }, { 0.9, 2.2 }, { 0.5, 2.9 }, { -0.5, 2.9 }, { -0.9, 2.2 } }, 0.2, hex("F06A1E"), hex("A8420E"))
			for z = -1, 1, 2 do for x = -1, 1, 2 do k.s:blob(q * CF(x * 0.7, -0.3, z * 1.8), 0.16, 0.28, 0.28, 8, 0, nil, hex("E8D060")) end end
		end
		return V(10, 6, 10)
	end
end

------------------------------------------------------------------ Mounds and Xenon
local TREAD, RISER, RED = { "0E6A14", "0B5C10", "127A18" }, { "054009", "043207" }, { "9A0A06", "7C0604", "600403", "860804" }
function SKY.lomax(k, rng)
	k:grade({ { 5, "24105A" }, { 10, "1A0A46" }, { 18, "120634" }, { 30, "0B0322" }, { 48, "060114" }, { 90, "03000A" } }, 1.2, 2)
	for i = 1, 46 do k:puff(985 - i, i * 137.5 % 360, 5 + (i * 0.7549 % 1) * 44, rng:NextNumber(2.6, 6), ({ "1C0C4A", "120632", "2C1670", "0A021E" })[i % 4 + 1], rng) end
	for i = 1, 20 do k:band(935 - i, i * 137.5 % 360, 6 + (i * 0.5698 % 1) * 36, rng:NextNumber(20, 50), rng:NextNumber(0.6, 1.8), i % 3 == 0 and "4A2AA8" or "381E8A", i * 1.3) end -- where something is alight behind them
	k:ridge(905, 6.4, 2.2, "0A2A10", 2) k:ridge(900, 3.4, 1.8, "0C3A12", 5)
end
function LAND.lomax(k)
	k:land(function(x, z, d) return -rise(116, 150, d) * 5 + rise(180, 620, d) * (34 + 56 * noise(x, z, 0.005)) end, function(x, z, y, d)
		local n = noise(x, z, 0.018)
		return hex(y > 0 and (n > 0 and "0A4E10" or "083E0C") or n > 0 and "0C5E12" or "0A500F")
	end)
	local function steps(cx, cz, r, n, wob, y0) -- the lines where one terrace drops to the next
		for i = 0, n - 1 do
			local q = r * (1 - i / n)
			k:mark(cx, cz, 0, q, "043207", y0 + i * 0.014, wob) k:mark(cx, cz, 0, q - 1.3, i % 2 == 0 and "0E6614" or "0C5A11", y0 + 0.007 + i * 0.014, wob)
		end
	end
	steps(0, 6, 96, 5, 0.07, 0.04) steps(-86, 84, 20, 2, 0.12, 0.045) steps(88, -74, 19, 2, 0.12, 0.045) steps(90, 80, 17, 2, 0.12, 0.045) steps(-92, -62, 16, 2, 0.12, 0.045)
	k:ribbon({ { 0, 114, 7 }, { -5, 84, 8 }, { 5, 50, 7 }, { -3, 14, 8 }, { 4, -24, 7 }, { 0, -62, 9 } }, "3A4A1A", 0.16)
	k:ribbon({ { 0, 114, 5 }, { -5, 84, 6 }, { 5, 50, 5 }, { -3, 14, 6 }, { 4, -24, 5 }, { 0, -62, 7 } }, "4A5C22", 0.17)
end
function FAR.lomax(put, at, rng)
	ring(rng, 13, 172, 230, function(h, d, i) put("terrace" .. i % 3 + 1, at(h, d, -8) * A(0, i * 2, 0), rng:NextNumber(1, 1.6)) end, 14)
	ring(rng, 17, 330, 620, function(h, d, i) put("terrace" .. i % 3 + 1, at(h, d, -4) * A(0, i * 1.3, 0), rng:NextNumber(2.4, 4.2)) end)
	for i, q in { { -34, 150, 1.7 }, { 40, 156, 1.9 }, { 76, 144, 1.5 }, { -92, 150, 1.8 }, { 128, 150, 1.6 }, { -146, 152, 1.7 } } do
		for j = 0, 4 do local c = at(q[1], q[2], -4) * A(0, j / 5 * TAU, 0) put("trilithon", c * CF(0, 0, -15 * q[3]) , q[3]) end
	end
	put("smoke", at(22, 300, 30), 1)
end
for i = 1, 3 do MAKE["terrace" .. i] = function(k) k:terrace(CF(), 40, 26, 6 + i * 2, i * 2.3, TREAD, RISER) return V(92, 28, 92) end end
function MAKE.trilithon(k) -- two uprights and what lies across them, none of it square (06205)
	local rng = Random.new(6205)
	k:stone(CF(-3, -0.5, 0) * A(0, 0.1, -0.03), 3.2, 10, 2.8, RED, rng) k:stone(CF(3, -0.5, 0) * A(0, -0.16, 0.04), 3.4, 10, 2.6, RED, rng)
	k:stone(CF(4.9, 10.3, 0) * A(0, 0, R90 - 0.03), 2.5, 9.8, 3.1, RED, rng)
	return V(10, 11.6, 3.4)
end
for i = 1, 2 do
	MAKE["xenon" .. i] = function(k) -- a stone with the gas alight in it
		local rng = Random.new(i * 54)
		k:stone(CF(0, -0.4, 0) * A(0, 0, 0.05 * (i * 2 - 3)), 3.4, 5.8, 2.7, RED, rng) k:stone(CF(2.3, -0.4, 0.5) * A(0, 1, -0.24), 1.6, 2.5, 1.5, RED, rng)
		k:glow(function()
			for j, c in { "7AA8FF", "C8E0FF", "FFFFFF" } do
				local s = 1.5 - j * 0.36
				k:turned(CF((i * 2 - 3) * -0.28, 5.2 + j * 0.16, 0), { { 0, 0, shine(c) }, { 0.7 * s, 1.05 * s, shine(c) }, { 1.7 * s, 0.7 * s, shine(c) }, { 3.4 * s, 0, shine(c) } }, 8)
			end
		end)
		return V(6, 9, 4)
	end
end
function MAKE.smoke(k) -- somebody's fire, and the thread going up from it (05656)
	local pts = {}
	for i = 0, 26 do pts[i + 1] = { sin(i * 0.62) * (1 + i * 0.09), i * 8, 1 + i * 0.05 } end
	k:wave(CF(), pts, hex("8E8E94"))
	k:glow(function() for i = 0, 2 do k:pyr(CF(i * 1.4 - 1.4, -1, -1), 1.6, 5 - i, 4, shine("FF7A14"), shine("FFC81E")) end end)
	return V(14, 210, 4)
end

Alternia.register(MAKE)
for name, sky in SKY do Alternia.paint(name, sky, LAND[name], FAR[name]) end
return true
