--[[ Prospit and Derse, the two kingdoms the dreamers wake up in, drawn from the comic. Client only, nothing here collides.

What the panels show (page numbers are the comic's own):
- Both are cathedral cities, the same architecture in two colours: pinnacles, gables, lancet windows, flying buttresses.
  Prospit is yellow into orange (2929, 2932, 3687), Derse magenta into blue (4403, 4404, 7558). The sky behind is black.
- The moon is a small ball with the city standing straight out of it on every side, so the spires lean away from you
  (2947, 3679). A chain of huge links joins it to its planet, a spiked five-lobed ball with two pairs of thin towers (2932, 3687).
- The dreamers sleep in towers far taller than the rest: a stepped base, a collar of crossed gables in the darker colour,
  a banded round shaft, and a room in the ball at the top with pointed windows (2928, 2929).
- Only Prospit has domes and a colonnaded square (6110, 6111) and gold banners with a white five-sided shield (3680, 6111).
  Derse's sign is a five-sided shield with two towers and a crown (4209); its floors are violet checks (7465).

Each building is one mesh (client/Sculpt), built the first time it is needed and cloned after that, so a whole skyline is
about a hundred parts. The colours are painted on: lit stone, stone, and the dark of windows and recesses.

The server puts down plain solid stones (shared/Sets K.moon) tagged MoonPiece; dress() swaps their look for the real thing
when this player is near. If meshes aren't allowed on a device the plain stones simply stay. ]]

local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Sculpt = require(script.Parent.Sculpt)

local Moons = {}
local V, CF, A, hex, TAU = Vector3.new, CFrame.new, CFrame.Angles, B.hex, math.pi * 2
local R90, R180 = math.pi / 2, math.pi

-- lit stone, stone, shade, the dark of a window, and the collar of the dream tower
local TONE = {
	prospit = { light = hex("FFD21E"), mid = hex("F7AE0A"), shade = hex("F08E08"), deep = hex("B85806"), collar = hex("F27C0C") },
	derse = { light = hex("BE3CF6"), mid = hex("8E1EDC"), shade = hex("6414C8"), deep = hex("260A78"), collar = hex("4A1CE0") },
	derse_low = { light = hex("7A2CB4"), mid = hex("5C1C98"), shade = hex("42128C"), deep = hex("1C0858"), collar = hex("34149C") }, -- in a Dream Bubble, which has more light in it than Derse
}
Moons.TONE = TONE

------------------------------------------------------------------ stonework: flat faces, each with its own corners, so every edge stays hard
local Kit = {}
Kit.__index = Kit
Moons.Kit = Kit -- client/Alternia and client/Veil add their own shapes to it
local function kit(tone) return setmetatable({ s = Sculpt.shape(), lit = Sculpt.shape(), c = tone }, Kit) end
function Kit:glow(fn) -- what fn draws gives off its own light: lit windows
	self.s, self.lit = self.lit, self.s
	fn()
	self.s, self.lit = self.lit, self.s
end

function Kit:face(core, col, ...) -- a flat convex shape, seen from the side away from core
	local pts, base = { ... }, #self.s.P
	for i, p in pts do self.s.P[base + i], self.s.core[base + i] = p, core end
	for i = 2, #pts - 1 do table.insert(self.s.T, { base + 1, base + i, base + i + 1, c = col }) end
end
function Kit:box(cf, w, h, d, col, k, top) -- standing on cf; k tapers it, top colours the lid (false = no lid)
	k = k or 1
	local x, z, core = w / 2, d / 2, cf * V(0, h / 2, 0)
	local lo = { V(-x, 0, -z), V(x, 0, -z), V(x, 0, z), V(-x, 0, z) }
	for i = 1, 4 do
		local a, b = lo[i], lo[i % 4 + 1]
		self:face(core, col, cf * a, cf * b, cf * V(b.X * k, h, b.Z * k), cf * V(a.X * k, h, a.Z * k))
	end
	if top ~= false then self:face(core, top or col, cf * V(-x * k, h, -z * k), cf * V(x * k, h, -z * k), cf * V(x * k, h, z * k), cf * V(-x * k, h, z * k)) end
end
function Kit:pyr(cf, r, h, n, col, col2) -- a pointed roof; r reaches its corners
	for i = 0, n - 1 do
		local a, b = (i + 0.5) / n * TAU, (i + 1.5) / n * TAU
		self:face(cf * V(0, h * 0.2, 0), i % 2 == 0 and col or col2 or col, cf * V(math.cos(a) * r, 0, math.sin(a) * r), cf * V(math.cos(b) * r, 0, math.sin(b) * r), cf * V(0, h, 0))
	end
end
function Kit:lancet(cf, w, h, col) -- a pointed window lying on a wall that faces -Z
	local x = w / 2
	self:face(cf * V(0, h / 2, 1), col, cf * V(-x, 0, 0), cf * V(-x, h * 0.62, 0), cf * V(-x * 0.62, h * 0.84, 0), cf * V(0, h, 0), cf * V(x * 0.62, h * 0.84, 0), cf * V(x, h * 0.62, 0), cf * V(x, 0, 0))
end
function Kit:strip(cf, w, h, col)
	local x = w / 2
	self:face(cf * V(0, h / 2, 1), col, cf * V(-x, 0, 0), cf * V(x, 0, 0), cf * V(x, h, 0), cf * V(-x, h, 0))
end
function Kit:window(cf, w, h, out) -- the dark, its bright surround and one mullion; out = how far the wall is from cf
	self:lancet(cf * CF(0, -h * 0.04, -out - 0.05), w * 1.32, h * 1.12, self.c.light)
	self:lancet(cf * CF(0, 0, -out - 0.14), w, h, self.c.deep)
	self:strip(cf * CF(0, 0, -out - 0.2), w * 0.12, h * 0.9, self.c.mid)
end
function Kit:gable(cf, w, h, d, col, roof) -- a pitched roof: its front face at cf looking -Z, running back d
	local x, core = w / 2, cf * V(0, h * 0.3, d / 2)
	self:face(core, col, cf * V(-x, 0, 0), cf * V(x, 0, 0), cf * V(0, h, 0))
	self:face(core, col, cf * V(-x, 0, d), cf * V(x, 0, d), cf * V(0, h, d))
	for s = -1, 1, 2 do self:face(core, roof or col, cf * V(s * x, 0, 0), cf * V(0, h, 0), cf * V(0, h, d), cf * V(s * x, 0, d)) end
end
function Kit:round(cf, list, n) -- a turned shape: { height, radius, colour of the band above }
	local rings = {}
	for i, q in list do rings[i] = { cf = cf * CF(0, q[1], 0) * A(R90, 0, 0), rx = q[2], ry = q[2], col = q[3] } end
	self.s:loft(rings, n or 12)
end
function Kit:four(cf, fn) for i = 0, 3 do fn(cf * A(0, i * R90, 0)) end end
function Kit:finial(cf, s) -- the little stone flower on top of everything
	self:pyr(cf, s * 0.34, s * 1.5, 4, self.c.light)
	self:box(cf * CF(0, s * 0.62, 0) * A(0, 0.78, 0), s * 0.95, s * 0.24, s * 0.24, self.c.light)
	self:box(cf * CF(0, s * 0.62, 0) * A(0, 0.78, 0), s * 0.24, s * 0.24, s * 0.95, self.c.light)
end
function Kit:pinnacle(cf, w, h) -- a buttress's top
	self:box(cf, w, h * 0.42, w, self.c.light, 1, false)
	self:box(cf * CF(0, h * 0.42, 0), w * 1.24, h * 0.05, w * 1.24, self.c.mid)
	self:pyr(cf * CF(0, h * 0.47, 0), w * 0.68, h * 0.53, 4, self.c.light, self.c.mid)
end
function Kit:needle(cf, r, h, crockets) -- an eight-sided spire with stone leaves up its edges
	local c = self.c
	self:pyr(cf, r, h, 8, c.light, c.mid)
	for i = 0, 7, 2 do
		local a = (i + 0.5) / 8 * TAU
		for j = 1, crockets do
			local k = j / (crockets + 1)
			local at = cf * CF(math.cos(a) * r * (1 - k), h * k, math.sin(a) * r * (1 - k)) * A(0, -a, -1.1)
			self:pyr(at, r * 0.13, r * 0.42, 3, c.light)
		end
	end
	self:finial(cf * CF(0, h * 0.97, 0), r * 0.55)
end
function Kit:spire(cf, w, h, crockets) -- a whole tower: buttressed shaft, open stage, needle
	local c = self.c
	self:box(cf, w * 1.18, h * 0.035, w * 1.18, c.shade)
	self:box(cf * CF(0, h * 0.035, 0), w * 0.8, h * 0.445, w * 0.8, c.mid, 1, false)
	self:four(cf, function(q)
		self:box(q * CF(w * 0.42, 0, w * 0.42), w * 0.3, h * 0.3, w * 0.3, c.light, 1, c.shade)
		self:box(q * CF(w * 0.4, h * 0.3, w * 0.4), w * 0.23, h * 0.16, w * 0.23, c.light, 1, false)
		self:pinnacle(q * CF(w * 0.4, h * 0.46, w * 0.4), w * 0.2, h * 0.17)
		self:window(q * CF(0, h * 0.09, 0), w * 0.34, h * 0.33, w * 0.4)
		self:gable(q * CF(0, h * 0.48, -w * 0.43), w * 0.56, h * 0.1, w * 0.3, c.light, c.shade)
		self:box(q * CF(w * 0.27, h * 0.48, w * 0.27), w * 0.11, h * 0.17, w * 0.11, c.light, 1, false)
		self:pyr(q * CF(w * 0.27, h * 0.65, w * 0.27), w * 0.09, h * 0.08, 4, c.light)
		self:window(q * CF(0, h * 0.51, 0), w * 0.2, h * 0.13, w * 0.265)
	end)
	self:box(cf * CF(0, h * 0.48, 0), w * 0.53, h * 0.18, w * 0.53, c.mid, 1, c.shade)
	self:needle(cf * CF(0, h * 0.66, 0), w * 0.3, h * 0.33, crockets or 4)
end

------------------------------------------------------------------ the buildings, each stood on the origin with its front to -Z
local MAKE = {}
Moons.MAKE = MAKE

function MAKE.spire(k) k:spire(CF(), 6, 32, 5) return V(6, 32, 6) end -- the size it is drawn at: { width, height, depth }

function MAKE.twins(k) -- two of unequal height on one foot, joined by a bridge (2932, 7558)
	k:box(CF(), 24, 12, 14, k.c.mid, 1, k.c.shade)
	k:four(CF(), function(q) k:window(q * CF(0, 2, 0), 3, 8, (q.LookVector.X ^ 2 > 0.5) and 12 or 7) end)
	k:spire(CF(-6.4, 8, 0), 10, 84, 6)
	k:spire(CF(6.8, 8, 1), 8.4, 62, 5)
	k:box(CF(0.4, 34, 0), 9, 2.4, 3, k.c.light)
	for s = -1, 1 do k:pinnacle(CF(0.4 + s * 2.6, 36.4, 0), 0.9, 6) end
	return V(24, 92, 14)
end

function MAKE.nave(k) -- a long church with flying buttresses, a spire over its crossing
	local c = k.c
	k:box(CF(), 15, 34, 58, c.mid, 1, false)
	k:gable(CF(0, 34, -29), 16.4, 13, 58, c.light, c.shade)
	k:box(CF(), 31, 15, 54, c.shade, 1, c.mid)
	k:window(CF(0, 3, 0), 7.5, 28, 29)
	k:window(CF(0, 3, 0) * A(0, R180, 0), 7.5, 28, 29)
	for s = -1, 1, 2 do
		for i = -2, 2 do
			local at = CF(s * 17, 0, i * 12)
			k:box(at, 3, 22, 2.6, c.light, 1, c.shade)
			k:pinnacle(at * CF(0, 22, 0), 2, 13)
			local from, to = V(s * 16, 21, i * 12), V(s * 7.5, 30, i * 12) -- the flyer
			k:box(CFrame.lookAt(from, to) * A(-R90, 0, 0), 1.3, (to - from).Magnitude, 1.7, c.light)
			if i < 2 then
				local w = CF(0, 0, i * 12 + 6) * A(0, s * -R90, 0)
				k:window(w * CF(0, 3, 0), 5, 10, 15.5)
				k:window(w * CF(0, 18, 0), 5, 14, 7.5)
			end
		end
	end
	k:spire(CF(0, 30, 6), 8, 56, 4)
	return V(37, 86, 58)
end

function MAKE.front(k) -- the west front: five gabled bays between piers, three doors, a rose window, two towers behind (page 3687's city; 1668's Derse)
	local c = k.c
	for i = 0, 2 do k:box(CF(0, i * 0.7, 0), 62 - i * 2, 0.7, 25 - i * 1.6, i % 2 == 0 and c.mid or c.light) end
	local y = 2.1
	for i, b in { { -23, 9.4, 27 }, { -12.4, 11, 38 }, { 0, 14, 52 }, { 12.4, 11, 38 }, { 23, 9.4, 27 } } do
		local x, w, h = b[1], b[2], b[3]
		k:box(CF(x, y, 0), w, h, 17, c.mid, 1, false)
		k:gable(CF(x, y + h, -8.9), w + 0.8, w * 0.95, 17.8, c.light, c.shade)
		k:lancet(CF(x, y + h + 0.6, -9.05), w * 0.4, w * 0.6, c.deep)
		k:box(CF(x, y + h - 1.2, 0), w + 0.4, 1.2, 18.2, c.light)
		if i ~= 3 then
			local d = (i == 1 or i == 5) and 5 or 6.4 -- a door with its arches, then the long window over it
			k:lancet(CF(x, y, -8.6), d * 1.45, h * 0.42, c.light)
			k:lancet(CF(x, y, -8.72), d * 1.2, h * 0.385, c.shade)
			k:lancet(CF(x, y, -8.84), d * 0.95, h * 0.35, c.light)
			k:lancet(CF(x, y, -8.96), d * 0.74, h * 0.31, c.deep)
			k:gable(CF(x, y + h * 0.4, -9.3), d * 1.5, h * 0.12, 0.8, c.light)
			k:window(CF(x, y + h * 0.58, 0), d * 0.72, h * 0.34, 8.5)
		end
		k:finial(CF(x, y + h + w * 0.93, -8.4), 1.6)
	end
	for j, q in { { 1.5, 23, "light" }, { 1.3, 21.4, "shade" }, { 1.1, 19.8, "light" }, { 0.9, 18.2, "shade" }, { 0.7, 16.6, "deep" } } do
		k:lancet(CF(0, y, -8.5 - j * 0.12), 8 * q[1], q[2], c[q[3]])
	end
	k:gable(CF(0, y + 22, -9.6), 12.6, 8, 1, c.light)
	local rose = CF(0, y + 38.5, -8.6)
	local rim, dark = {}, {}
	for i = 1, 16 do local a = i / 16 * TAU rim[i], dark[i] = rose * V(math.cos(a) * 5.9, math.sin(a) * 5.9, 0), rose * V(math.cos(a) * 5, math.sin(a) * 5, -0.12) end
	k:face(rose * V(0, 0, 1), c.light, table.unpack(rim))
	k:face(rose * V(0, 0, 1), c.deep, table.unpack(dark))
	for i = 1, 8 do k:strip(rose * CF(0, 0, -0.2) * A(0, 0, i / 8 * TAU), 0.5, 5, c.mid) end
	for _, p in { { 28.4, 30, 11 }, { 18, 40, 14 }, { 7.4, 55, 18 } } do
		for s = -1, 1, 2 do
			k:box(CF(s * p[1], y, -8.4), 2.6, p[2] * 0.55, 4.4, c.light, 1, c.shade)
			k:box(CF(s * p[1], y + p[2] * 0.55, -8), 2.1, p[2] * 0.45, 3, c.light, 1, c.shade)
			for q = 1, 3 do k:box(CF(s * p[1], y + p[2] * q * 0.24, -8.4), 3, 0.5, 4.8, c.mid) end
			k:pinnacle(CF(s * p[1], y + p[2], -8), 1.9, p[3])
		end
	end
	for s = -1, 1, 2 do k:spire(CF(s * 12.4, 20, 3), 11, s == 1 and 86 or 94, 7) end -- never quite a pair
	return V(62, 114, 25)
end

function MAKE.dome(k) -- Prospit only: the domed churches round the square (6110)
	local c = k.c
	k:box(CF(), 30, 17, 30, c.mid, 1, c.shade)
	k:box(CF(0, 17, 0), 31.4, 1.6, 31.4, c.light)
	k:four(CF(), function(q)
		k:gable(q * CF(0, 18.6, -16.4), 16, 5, 12, c.light, c.shade)
		k:lancet(q * CF(0, 0, -15.1), 5, 11, c.deep)
		for i = -3, 3 do if i ~= 0 then k:box(q * CF(i * 4.2, 0, -15.8), 1.7, 17, 1.6, c.light, 0.9, false) end end
	end)
	k:round(CF(0, 18.6, 0), { { 0, 11.6, c.shade }, { 11, 11.6, c.light }, { 11, 12.8, c.light }, { 12.4, 12.8, c.light }, { 12.5, 11, c.mid } }, 24)
	for i = 1, 16 do
		local q = CF(0, 18.6, 0) * A(0, i / 16 * TAU, 0)
		k:box(q * CF(0, 0, -11.9), 1, 11, 1, c.light, 1, false)
		if i % 2 == 0 then k:lancet(q * A(0, TAU / 32, 0) * CF(0, 2, -11.8), 2.2, 7, c.deep) end
	end
	local cap, rings = Sculpt.shape(), {}
	for i = 0, 9 do
		local a = i / 9 * 1.44
		rings[i + 1] = { cf = CF(0, 30.4 + math.sin(a) * 13.6, 0) * A(R90, 0, 0), rx = 11.2 * math.cos(a), ry = 11.2 * math.cos(a), col = c.mid }
	end
	cap:loft(rings, 32):paint(function(p) return math.floor((math.atan2(p.Z, p.X) / TAU + 1) * 32) % 4 == 0 and c.light or nil end) -- its ribs
	k.s:merge(cap)
	k:round(CF(0, 43.4, 0), { { 0, 2.6, c.light }, { 1, 2.6, c.shade }, { 5, 2, c.light }, { 5.6, 2.8, c.light }, { 6, 2.4, c.mid }, { 9.4, 0 } }, 10)
	k:finial(CF(0, 52, 0), 2)
	return V(31.4, 55, 31.4)
end

function MAKE.arcade(k) -- Prospit only: a length of the square's colonnade, two deep, statues along the top (6111)
	local c = k.c
	k:box(CF(), 40, 1.6, 13, c.mid)
	for i = -3, 3 do
		for z = -1, 1, 2 do
			k:box(CF(i * 5.8, 1.6, z * 4), 2.8, 1, 2.8, c.light)
			k:round(CF(i * 5.8, 2.6, z * 4), { { 0, 1.15, c.light }, { 15, 0.95, c.light }, { 15.2, 1.6, c.light }, { 16, 1.7, c.light } }, 8)
		end
	end
	k:box(CF(0, 18.6, 0), 40, 3.4, 11.4, c.mid)
	k:box(CF(0, 22, 0), 41, 1.2, 13, c.light, 1, c.shade)
	for i = -3, 3 do
		k:box(CF(i * 5.8, 23.2, -5), 1.7, 1, 1.7, c.light)
		k:round(CF(i * 5.8, 24.2, -5), { { 0, 0.8, c.light }, { 2.6, 0.45, c.light }, { 3.2, 0.7, c.light }, { 3.9, 0.55, c.light }, { 4.4, 0 } }, 7)
	end
	return V(41, 28.6, 13)
end

function MAKE.dream(k) -- a dreamer's tower (2928, 2929; Rose's in [S] Descend)
	local c = k.c
	k:box(CF(), 74, 20, 74, c.mid, 0.98, c.shade)
	k:box(CF(0, 20, 0), 60, 20, 60, c.light, 0.96, c.shade)
	k:box(CF(0, 40, 0), 46, 54, 46, c.light, 0.72, c.mid)
	k:four(CF(), function(q)
		k:box(q * CF(0, 0, -33), 26, 30, 18, c.light, 1, false) -- a wing with its own roof
		k:gable(q * CF(0, 30, -42), 26, 11, 24, c.light, c.shade)
		for i = -1, 1 do k:lancet(q * CF(i * 7, 8, -42.1), 3, 9, c.deep) end
		for i = -1, 1 do k:lancet(q * CF(i * 5, 20, -42.1), 2.2, 6, c.shade) end
		k:box(q * CF(27, 20, -27), 14, 15, 14, c.light, 1, false)
		k:gable(q * CF(27, 35, -34), 14, 7, 14, c.light, c.shade)
		k:box(q * CF(0, 30, -21), 19, 58, 12, c.light, 0.78, c.mid) -- the ribs up the middle
		k:box(q * CF(0, 40, -24), 8, 30, 12, c.mid, 0.8, c.shade)
		for i = -2, 2 do if i ~= 0 then k:lancet(q * CF(i * 10.5, 24, -30.2), 2.4, 7, c.shade) end end
		for _, x in { -30, -22, 22, 30 } do k:lancet(q * CF(x, 6, -37.1), 2.4, 7, c.shade) end
		k:box(q * CF(0, 88, -13), 19, 15, 16, c.collar, 1.06, false) -- the collar: four gabled boxes crossed
		k:gable(q * CF(0, 103, -21.4), 20.2, 8, 22, c.collar, c.shade)
	end)
	k:box(CF(0, 88, 0), 27, 21, 27, c.collar, 1, c.shade)
	k:box(CF(0, 109, 0), 21, 3, 21, c.light)
	k:box(CF(0, 112, 0), 17, 3, 17, c.mid)
	local bands = {}
	for i = 0, 22 do bands[i + 1] = { 115 + i * 5.4, 7.4 - i * 0.16, i % 4 < 2 and c.light or (i % 4 == 2 and c.mid or c.shade) } end -- banded all the way up
	k:round(CF(), bands, 16)
	k:round(CF(0, 233, 0), { { 0, 4.4, c.light }, { 2, 8, c.light }, { 3.4, 8.4, c.shade }, { 4, 7, c.light }, { 5.4, 10, c.light }, { 7, 10.4, c.shade }, { 7.6, 9, c.shade } }, 16)
	k.s:blob(CF(0, 254, 0) * A(R90, 0, 0), 15.5, 15.5, 15.5, 24, 0, nil, c.light) -- the room
	k:four(CF(0, 254, 0), function(q)
		for _, w in { { 3.4, 9, "collar", 0 }, { 2.3, 6.8, "deep", 0.5 } } do -- a pointed window, bent to the ball
			local pts = {}
			for _, p in { { -1, -0.5 }, { -1, 0.12 }, { -0.6, 0.36 }, { 0, 0.5 }, { 0.6, 0.36 }, { 1, 0.12 }, { 1, -0.5 } } do
				local d = V(p[1] * w[1] / 2, p[2] * w[2] - 1.2, -15.2).Unit
				table.insert(pts, q * (d * (15.75 + w[4] * 0.3)))
			end
			k:face(q.Position, c[w[3]], table.unpack(pts))
		end
	end)
	return V(84, 269.5, 84)
end

function MAKE.planet(k) -- radius 100, the chain's end facing -Z: five lobes, spires all over, the dark heart the chain comes out of
	local c, r = k.c, Random.new(612)
	local function lobes(dir) -- how far out the ground is that way
		local a = math.atan2(dir.Y, dir.X)
		return 79 + 13 * math.cos(a * 5 - R90) * (1 - dir.Z ^ 2)
	end
	local ball = Sculpt.shape():blob(CF(), 1, 1, 1, 30)
	ball:warp(function(p) local d = p.Unit return d * lobes(d) end)
	ball:paint(function(p) return p.Unit.Z < -0.86 and c.deep or (p.Unit.Z < -0.6 and c.collar or c.shade) end)
	k.s:merge(ball)
	local n = 1700
	for i = 0, n - 1 do -- spread evenly over the ball
		local z = 1 - 2 * (i + 0.5) / n
		local a, q = i * 2.399963, math.sqrt(1 - z * z)
		local d = V(math.cos(a) * q, math.sin(a) * q, z)
		local up = (d + V(r:NextNumber(-0.16, 0.16), r:NextNumber(-0.16, 0.16), r:NextNumber(-0.16, 0.16))).Unit
		local at = CFrame.lookAt(d * (lobes(d) - 2), d * (lobes(d) - 2) + up) * A(-R90, 0, 0) * A(0, i, 0)
		local h = r:NextNumber(8, 17) + (i % 29 == 0 and 15 or 0)
		local heart = z < -0.8
		k:pyr(at, h * 0.2 + 1, heart and h * 0.6 or h, 4, heart and c.collar or (i % 3 == 0 and c.mid or c.light), heart and c.deep or (i % 3 == 0 and c.shade or c.mid))
	end
	for _, t in { { -12, 44, 0 }, { -5, 40, 5 }, { 7, 44, 0 }, { 14, 40, 5 } } do -- the two pairs of towers, a bead on each
		k:box(CF(t[1], 78, t[3]), 5, t[2], 5, c.light, 0.86, c.shade)
		k:pyr(CF(t[1], 78 + t[2], t[3]), 3, 5, 4, c.light, c.mid)
		k.s:blob(CF(t[1], 84.5 + t[2], t[3]), 2, 2, 2, 8, 0, nil, c.light)
	end
	return V(200, 200, 200)
end

function MAKE.moon(k) -- the same for the moon seen from far away: a smaller ball with two dreamers' towers standing off it (3679)
	local c, r = k.c, Random.new(413)
	k.s:blob(CF(), 78, 78, 78, 18, 0, nil, c.shade)
	for i = 0, 359 do
		local z = 1 - 2 * (i + 0.5) / 360
		local a, q = i * 2.399963, math.sqrt(1 - z * z)
		local d = V(math.cos(a) * q, math.sin(a) * q, z)
		local h = r:NextNumber(14, 28)
		k:pyr(CFrame.lookAt(d * 74, d * 80) * A(-R90, 0, 0), h * 0.4, h, 4, z < -0.8 and c.collar or c.light, c.mid)
	end
	for _, a in { 0.35, -1.15 } do
		local at = CF() * A(0, 0, a) * CF(0, 74, 0)
		k:box(at, 22, 34, 22, c.light, 0.6, c.mid)
		k:box(at * CF(0, 32, 0), 19, 12, 19, c.collar)
		k:round(at * CF(0, 42, 0), { { 0, 5, c.light }, { 30, 4.4, c.mid }, { 60, 3.8, c.light }, { 92, 3, c.light } }, 8)
		k.s:blob(at * CF(0, 142, 0), 11, 11, 11, 14, 0, nil, c.light)
	end
	return V(200, 200, 200)
end

function MAKE.skaia(k) -- radius 100: a blue ball wound round with white cloud, every bank ending in a curl (page 3568's Skaia)
	local blue, white, r = hex("1C4E92"), hex("8CA2B4"), Random.new(7)
	k.s:blob(CF(), 98, 98, 98, 40, 0, nil, blue)
	for i = 0, 33 do
		local z = 1 - 2 * (i + 0.5) / 34
		local a, q = i * 2.399963, math.sqrt(1 - z * z)
		local out = V(math.cos(a) * q, math.sin(a) * q, z)
		local x = out:Cross(V(0.1, 1, 0.2)).Unit
		local y = out:Cross(x)
		local size, way, from = r:NextNumber(0.2, 0.34), i % 2 == 0 and 1 or -1, r:NextNumber(0, TAU)
		local pts, rad = {}, {}
		for j = 0, 30 do -- winds outwards, swells into the bank, then trails off
			local t = j / 30
			local th, w = from + way * t * 9.5, size * (0.12 + 0.88 * t)
			pts[j + 1] = (out + x * math.cos(th) * w + y * math.sin(th) * w).Unit * 98
			rad[j + 1] = 1.2 + 7.2 * math.sin(math.min(t * 1.12, 1) * math.pi) ^ 0.8 * (0.4 + 0.6 * t)
		end
		k.s:tube(pts, rad, 6, 0.8, table.create(31, white))
	end
	return V(200, 200, 200)
end

function MAKE.link(k) -- one link, 20 long, lying along Z
	local pts, rad = {}, {}
	for i = 0, 24 do
		local a = i / 24 * TAU
		pts[i + 1] = V(math.cos(a) * 4.6, 0, math.sin(a) * 4.6 + (math.sin(a) >= 0 and 1 or -1) * 3.6)
		rad[i + 1] = 1.8
	end
	k.s:tube(pts, rad, 8, 1)
	k.s:paint(function(p) return p.Y > 0.5 and k.c.collar or (p.Y > -0.7 and k.c.collar:Lerp(k.c.deep, 0.35) or k.c.deep) end)
	return V(12.8, 3.6, 20)
end

function MAKE.rail(k) -- balustrade, 23 long (3680, 7558)
	local c = k.c
	k:box(CF(), 23, 0.8, 2.2, c.shade)
	k:box(CF(0, 3.4, 0), 23, 0.7, 1.9, c.light)
	for i = -4, 4 do k:box(CF(i * 2.1, 0.8, 0), 1.1, 1.3, 1.1, c.light, 0.5, false) k:box(CF(i * 2.1, 2.1, 0), 0.55, 1.3, 0.55, c.light, 2, false) end
	k:box(CF(11.5, 0, 0), 2.6, 5, 2.6, c.light)
	k:box(CF(11.5, 5, 0), 3.1, 0.6, 3.1, c.mid)
	k:pyr(CF(11.5, 5.6, 0), 1.5, 5, 4, c.light, c.mid)
	return V(26, 10.6, 3.1)
end

function MAKE.banner(k, realm) -- 6 by 17, hanging from its top edge
	local c, gold = k.c, realm == "prospit"
	local ink, white = hex("16121C"), hex("F2F0F4")
	local function flat(z, col, pts) for i, p in pts do pts[i] = V(p[1], p[2], -z) end k:face(V(0, -8, 5), col, table.unpack(pts)) end
	flat(0, gold and c.shade or c.deep, { { -3, 0 }, { 3, 0 }, { 3, -13.4 }, { 0, -17 }, { -3, -13.4 } })
	flat(0.08, gold and c.light or c.shade, { { -2.3, 0 }, { 2.3, 0 }, { 2.3, -13 }, { 0, -15.8 }, { -2.3, -13 } })
	if gold then
		flat(0.16, white, { { -1.7, -4.6 }, { 0, -3.6 }, { 1.7, -4.6 }, { 1.2, -7 }, { -1.2, -7 } }) -- the white shield, point up, and its cross on a bar
		flat(0.24, ink, { { -0.22, -4.4 }, { 0.22, -4.4 }, { 0.22, -5.9 }, { -0.22, -5.9 } })
		flat(0.24, ink, { { -0.75, -4.9 }, { 0.75, -4.9 }, { 0.75, -5.3 }, { -0.75, -5.3 } })
		flat(0.24, ink, { { -0.75, -6.15 }, { 0.75, -6.15 }, { 0.75, -6.55 }, { -0.75, -6.55 } })
	else
		flat(0.16, c.light, { { -1.7, -5.4 }, { 1.7, -5.4 }, { 1.5, -7.4 }, { 0, -8.8 }, { -1.5, -7.4 } })
		for s = -1, 1, 2 do flat(0.16, c.light, { { s * 0.7 - 0.4, -5.5 }, { s * 0.7 - 0.4, -3 }, { s * 0.7, -2.2 }, { s * 0.7 + 0.4, -3 }, { s * 0.7 + 0.4, -5.5 } }) end
		for x = -1, 1 do flat(0.24, white, { { x * 0.62 - 0.38, -7.2 }, { x * 1.05, -5.8 }, { x * 0.62 + 0.38, -7.2 } }) end
		flat(0.24, white, { { -1, -7.2 }, { 1, -7.2 }, { 0.9, -7.7 }, { -0.9, -7.7 } })
	end
	return V(6, 17, 0.3)
end

------------------------------------------------------------------ built once, cloned after
local ready = {} -- "prospit/spire" -> { part, offset, size }, or false when this device won't have meshes
local function template(realm, piece)
	local key = realm .. "/" .. piece
	while ready[key] == "busy" do task.wait() end
	if ready[key] == nil then
		ready[key] = "busy"
		local ok, err = pcall(function()
			local k = kit(TONE[realm])
			local size = MAKE[piece](k, realm == "derse_low" and "derse" or realm)
			local bright = #k.s.T == 0 -- nothing to it but light: a flame, falling water
			if bright then k.s, k.lit = k.lit, k.s end
			local built = require(script.Parent.Carve)({ { k.s, { ink = 0 } } })
			built.body.CastShadow = false -- a whole city's shadows cost more than they show
			if bright then built.body.Material = Enum.Material.Neon end
			built.body.Name = piece
			local made = { part = built.body, offset = built.offset, size = size }
			if #k.lit.T > 0 then
				local lit = require(script.Parent.Carve)({ { k.lit, { ink = 0 } } })
				lit.body.CastShadow, lit.body.Material, lit.body.Name = false, Enum.Material.Neon, piece .. "Lit"
				made.lit, made.litOffset = lit.body, lit.offset
			end
			ready[key] = made
		end)
		if not ok then warn("[Moons] " .. key .. ": " .. tostring(err)) ready[key] = false end
	end
	return ready[key]
end

-- A building stood at cf, k times the size it is drawn at. Returns nil when meshes aren't allowed. May take a moment the first time.
function Moons.put(realm, piece, cf, k, parent)
	local t = template(realm, piece)
	if not t then return nil end
	local p = t.part:Clone()
	p.Size *= k
	p.CFrame = cf * CF(t.offset * k)
	if t.lit then
		local w = t.lit:Clone()
		w.Size *= k
		w.CFrame = cf * CF(t.litOffset * k)
		w.Parent = p
	end
	p.Parent = parent
	return p
end

-- The chain and what is on the end of it. from: where it leaves the ground; at: the planet's centre; r: its radius; w: a link's width.
function Moons.planet(realm, from, at, r, w, parent)
	local dir = (at - from).Unit
	local aim = CFrame.lookAt(at, from)
	local got = Moons.put(realm, "planet", aim, r / 100, parent)
	if not got then return nil end
	local k = w / 12.8
	local step, len = 14.4 * k, (at - from).Magnitude - r * 0.72
	for i = 0, math.floor(len / step) do
		Moons.put(realm, "link", CFrame.lookAt(from + dir * (i * step), at) * A(0, 0, i % 2 * R90), k, parent)
	end
	return got
end

-- The kingdom seen from very far off, d across: the planet, its chain and its moon. stand: plain parts shown until it is ready.
function Moons.far(realm, at, d, parent, stand)
	task.spawn(function()
		local moon = at + V(d * 0.95, d * 0.8, -d * 0.2)
		if not Moons.planet(realm, moon, at, d / 2, d * 0.07, parent) then return end
		Moons.put(realm, "moon", CFrame.lookAt(moon, at), d * 0.0016, parent)
		for _, p in stand do p:Destroy() end
	end)
end

--[[ The city round a session's floor: a paved square on top of the moon, its balustrade, then the streets falling away on
every side, each building square to the ball it stands on. C: the floor's centre; still(): false once the player has moved on. ]]
local BALL = 420
function Moons.city(realm, C, parent, rng, still)
	local gold = realm == "prospit"
	local function ground(x, z) -- a spot on the ball, upright there, front towards the square
		local d = math.sqrt(x * x + z * z)
		local up = V(x, math.sqrt(BALL * BALL - d * d), z).Unit
		local at = V(0, -BALL - 6, 0) + up * BALL
		local inward = V(-x, 0, -z).Unit
		return CFrame.lookAt(at, at + (inward - up * inward:Dot(up)).Unit, up)
	end
	local function put(piece, cf, k)
		if not still() then error("left", 0) end
		return Moons.put(realm, piece, C * cf, k, parent)
	end
	for side = 0, 3 do -- the balustrade, just past the walls
		for i = -4, 5 do put("rail", A(0, side * R90, 0) * CF(i * 23 - 11.5, -0.4, -119), 1) end
	end
	if not put("dream", ground(-104, -196), 0.86) then return false end
	put("dream", ground(196, -150), 0.8)
	if gold then -- the square's colonnade, curving round behind the landing and away
		for i = -4, 4 do
			local a = R90 + i * 0.29
			if math.abs(i) > 0 then put("arcade", CFrame.lookAt(V(math.cos(a) * 168, -10, math.sin(a) * 168), V(0, -10, 0)), 1.12) end
		end
	end
	local near = gold and { "twins", "dome", "nave", "twins", "spire", "dome", "nave", "spire" } or { "twins", "nave", "spire", "twins", "spire", "nave", "twins", "spire" }
	local far = { "spire", "twins", "spire", "nave", "spire" }
	for ring, set in { near, near, far, far } do
		local n = ({ 24, 30, 36, 36 })[ring]
		for i = 1, n do
			local a = (i + ring * 0.5) / n * TAU + rng:NextNumber(-0.05, 0.05)
			local x, z = math.cos(a), math.sin(a)
			local d = 116 / math.max(math.abs(x), math.abs(z)) * 0.5 + 58 + ({ 32, 68, 112, 166 })[ring] + rng:NextNumber(-7, 7)
			local at = V(x, 0, z) * d
			if (at - V(-104, 0, -196)).Magnitude < 58 or (at - V(196, 0, -150)).Magnitude < 54 then continue end -- the dreamers' towers
			if gold and z > 0.3 and ring <= 2 then continue end -- the colonnade
			if math.abs(at.X) < 46 and at.Z < 0 and ring == 1 then continue end -- the landmark
			if math.abs(at.X - 40) < 34 and at.Z < -150 then continue end -- the chain
			local piece = set[rng:NextInteger(1, #set)]
			local k = ({ spire = 3.4, twins = 1.15, nave = 1.05, dome = 1.35 })[piece] * rng:NextNumber(0.8, 1.25) * (1 + ring * 0.1)
			put(piece, ground(at.X, at.Z) * CF(0, -3, 0) * A(0, piece == "nave" and rng:NextInteger(0, 3) * R90 or rng:NextNumber(-0.3, 0.3), 0), k)
		end
		task.wait()
	end
	return true
end

------------------------------------------------------------------ the server's stones, dressed when you are near
local NEAR = 700
local turning = {} -- windmills
game:GetService("RunService").RenderStepped:Connect(function()
	for p, q in turning do
		if p.Parent then p.CFrame = q.at * A(0, 0, os.clock() * q.rate) * q.off else turning[p] = nil end
	end
end)
local function dress(m)
	local realm, piece = m:GetAttribute("Realm"), m:GetAttribute("Piece")
	local t = template(realm, piece)
	if not t or not m.Parent then return end
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.Transparency = 1 end end -- still solid, still there for everyone
	local k, rate = m:GetAttribute("H") / t.size.Y, m:GetAttribute("Turn")
	local made = Moons.put(realm, piece, m:GetPivot(), k, m)
	if made and rate then turning[made] = { at = m:GetPivot(), rate = rate, off = CF(t.offset * k) } end
	if piece == "front" then
		for s = -1, 1, 2 do -- the kingdom's banners either side of the doors
			local k = m:GetAttribute("H") / t.size.Y
			Moons.put(realm, "banner", m:GetPivot() * CF(s * 18 * k, 33 * k, -11 * k), k * 1.05, m)
		end
	end
end
task.spawn(function()
	while task.wait(0.3) do
		local cam = workspace.CurrentCamera.CFrame.Position
		for _, m in CollectionService:GetTagged("MoonPiece") do
			if m:GetAttribute("Dressed") or not m:IsDescendantOf(workspace) or (m:GetPivot().Position - cam).Magnitude > NEAR then continue end
			m:SetAttribute("Dressed", true) -- only on this client
			dress(m)
		end
	end
end)

return Moons
