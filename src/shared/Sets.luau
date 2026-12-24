--[[ Set pieces shared by the menu world, the arenas and the server's floors: chess pieces, Sburb spirographs, gears,
floating islands, the house on its tower. Everything is placed in world space and parented where the caller says. ]]

local CollectionService = game:GetService("CollectionService")
local B = require(script.Parent.Builders)

local K = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local NEON = { CastShadow = false }
K.NEON = NEON
K.GREEN, K.PAPER, K.INK, K.GOLD, K.DUSK = B.hex("A6FF45"), B.hex("EDEBF0"), Color3.fromRGB(19, 18, 28), B.hex("E7C94B"), B.hex("29253D")

function K.part(size, cf, color, mat, parent, props)
	local p = { Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", CanCollide = false, CanQuery = false, CanTouch = false, Parent = parent }
	for k, v in props or {} do p[k] = v end
	-- what is solid and wide enough to hide somebody also stops the camera and a shot; a thin pole would only make the camera jump
	if p.CanCollide and not (props and props.CanQuery ~= nil) and size.X + size.Y + size.Z - math.max(size.X, size.Y, size.Z) >= 6 and math.min(size.X, size.Y, size.Z) >= 2.5 then p.CanQuery = true end
	return B.part(p)
end
local part = K.part
function K.cyl(h, d, cf, color, mat, parent, props) -- standing cylinder
	local p = part(V(h, d, d), cf * A(0, 0, math.pi / 2), color, mat, parent, props)
	p.Shape = Enum.PartType.Cylinder
	return p
end
function K.ball(d, cf, color, mat, parent, props)
	local p = part(V(d, d, d), cf, color, mat, parent, props)
	p.Shape = Enum.PartType.Ball
	return p
end
local cyl, ball = K.cyl, K.ball
function K.light(p, color, range, bright)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = color, range, bright, p
	return l
end

------------------------------------------------------------------ a flat shape cut out of a board: pts are { x, y } round its edge, in the plane of cf's Z (x runs along -Z) and Y
function K.board(pts, thick, cf, scale, color, mat, parent, props)
	local area, ring = 0, {}
	for i, p in pts do local q = pts[i % #pts + 1] area += p[1] * q[2] - q[1] * p[2] end
	for i = 1, #pts do ring[i] = pts[area > 0 and i or #pts + 1 - i] end
	local function side(a, b, c) return (b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1]) end
	local function wedges(p, q, r) -- any triangle is two right-angled ones back to back
		local a, b, c = cf * V(0, p[2] * scale, -p[1] * scale), cf * V(0, q[2] * scale, -q[1] * scale), cf * V(0, r[2] * scale, -r[1] * scale)
		local ab, ac, bc = (b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude
		if ab > ac and ab > bc then a, c = c, a elseif ac > bc then a, b = b, a end -- a: the corner across from the longest side
		local right = (c - a):Cross(b - a)
		if right.Magnitude < 1e-6 then return end
		right = right.Unit
		local back = (c - b).Unit
		local up = back:Cross(right).Unit
		local h = math.abs((b - a):Dot(up))
		for _, w in { { a, b, right, back }, { a, c, -right, -back } } do
			local p2 = part(V(thick * scale, h, math.abs((w[2] - w[1]):Dot(back))), CFrame.fromMatrix((w[1] + w[2]) / 2, w[3], up, w[4]), color, mat, parent, props)
			p2.Shape = Enum.PartType.Wedge
		end
	end
	while #ring > 3 do -- cut off one corner after another
		local cut
		for i = 1, #ring do
			local a, b, c = ring[(i - 2) % #ring + 1], ring[i], ring[i % #ring + 1]
			if side(a, b, c) > 0 then
				local clear = true
				for _, p in ring do
					if p ~= a and p ~= b and p ~= c and side(a, b, p) >= 0 and side(b, c, p) >= 0 and side(c, a, p) >= 0 then clear = false break end
				end
				if clear then wedges(a, b, c) cut = i break end
			end
		end
		if not cut then break end
		table.remove(ring, cut)
	end
	wedges(ring[1], ring[2], ring[3])
end

------------------------------------------------------------------ chess pieces, turned: a foot, a stem that narrows, a collar, and each its own head
local FOOT = { { 0.34, 3 }, { 0.1, 2.76 }, { 0.22, 2.84 }, { 0.16, 2.4 }, { 0.14, 2.05 }, { 0.14, 1.86 } } -- { height, diameter }, 1.1 high
local STEM = { pawn = { 1.5, 1.1, 1.8, 0.25 }, rook = { 2.2, 1.7, 2.3, 0.3 }, bishop = { 2.4, 1.2, 1.9, 0.45 }, queen = { 3, 1.3, 2.1, 0.25 }, king = { 3.3, 1.4, 2.2, 0.25 }, knight = { 0.5, 1.8 } } -- stem's height and width, collar's width and height
function K.piece(kind, scale, color, cf, parent, solid)
	local m = Instance.new("Model")
	m.Name = kind
	local props = { CanCollide = solid == true }
	local y = 0
	local dark = color:Lerp(Color3.new(), 0.45)
	local function slice(h, d, c) cyl(h * scale, d * scale, cf * CF(0, (y + h / 2) * scale, 0), c or color, "Marble", m, props) y += h end
	local function top(size, off, rot, shape, c) return part(size * scale, cf * CF(off * scale) * (rot or CF()), c or color, "Marble", m, { CanCollide = solid == true, Shape = shape or Enum.PartType.Block }) end
	local function round(d, h, c) return ball(d * scale, cf * CF(0, h * scale, 0), c or color, "Marble", m, props) end
	for _, f in FOOT do slice(f[1], f[2]) end
	local st = STEM[kind]
	if kind == "knight" then slice(0.5, 1.8)
	else
		local n = scale > 5 and 14 or 6
		for i = 1, n do slice(st[1] / n, st[2] * (1.42 - 0.5 * math.sin((i - 0.5) / n * math.pi / 2))) end
		slice(st[4] * 0.36, st[3] * 0.82) slice(st[4] * 0.64, st[3])
	end
	if kind == "pawn" then
		round(1.7, y + 0.6)
	elseif kind == "bishop" then
		for _, q in { { 0.2, 1.2 }, { 0.3, 1.5 }, { 0.4, 1.66 }, { 0.3, 1.5 }, { 0.25, 1.2 }, { 0.2, 0.8 } } do slice(q[1], q[2]) end
		round(0.5, y + 0.15)
		top(V(0.16, 1, 1.5), V(0.42, y - 0.55, 0), A(0, 0, -0.6), nil, dark) -- the cut in his hat
	elseif kind == "rook" then
		slice(0.35, 2.05) slice(0.35, 2.4)
		for i = 0, 5 do local a = i * math.pi / 3 top(V(0.74, 0.6, 0.42), V(math.cos(a) * 0.96, y + 0.28, math.sin(a) * 0.96), A(0, -a + math.pi / 2, 0)) end
		slice(0.06, 1.5, dark)
	elseif kind == "queen" then
		for i = 1, 4 do slice(0.24, 1.25 + i * 0.2) end
		for i = 0, 7 do local a = i * math.pi / 4 top(V(0.4, 0.62, 0.3), V(math.cos(a) * 0.88, y + 0.2, math.sin(a) * 0.88), A(0, -a + math.pi / 2, 0) * A(0.22, 0, 0), Enum.PartType.Wedge) end
		slice(0.2, 1.4) round(1.2, y) round(0.6, y + 0.75)
	elseif kind == "king" then
		for i = 1, 4 do slice(0.25, 1.35 + i * 0.18) end
		slice(0.2, 1.7) slice(0.14, 1.2)
		top(V(0.34, 1.6, 0.34), V(0, y + 0.72, 0))
		top(V(1.15, 0.36, 0.34), V(0, y + 0.95, 0))
		for _, x in { -1, 1 } do top(V(0.2, 0.56, 0.36), V(x * 0.56, y + 0.95, 0)) end
		top(V(0.56, 0.2, 0.36), V(0, y + 1.52, 0))
	else -- the knight looks along -Z: chest, an arched neck with its mane, a long head
		local HORSE = { { -1.15, 0 }, { -1.36, 0.8 }, { -1.34, 1.7 }, { -1.1, 2.5 }, { -0.66, 3.1 }, { -0.22, 3.38 }, { 0.02, 3.98 }, { 0.3, 3.3 }, { 0.72, 2.98 }, { 1.36, 2.36 }, { 1.78, 1.92 },
			{ 1.72, 1.5 }, { 1.36, 1.36 }, { 0.92, 1.66 }, { 0.42, 1.72 }, { 0.34, 1.34 }, { 0.72, 0.8 }, { 1, 0.36 }, { 1.02, 0 } }
		local at = cf * CF(0, y * scale, 0)
		K.board(HORSE, 0.82, at, scale, color, "Marble", m, props)
		if scale > 1.2 then
			local fat = {} -- the same shape, smaller and thicker: the cheeks and the round of the neck
			for i, q in HORSE do fat[i] = { (q[1] - 0.02) * 0.84 + 0.02, i > 4 and i < 9 and math.min(q[2], 3.3) * 0.9 or q[2] * 0.9 + 0.02 } end
			K.board(fat, 1.2, at, scale, color, "Marble", m, props)
			for i = 0, 5 do -- the mane, down the back of the neck
				local a = i / 5
				top(V(1.02, 0.42, 0.3), V(0, y + 0.6 + a * 2.5, 1.36 - math.max(0, a - 0.35) ^ 1.6 * 1.5), A(-0.12 - math.max(0, a - 0.3) * 1.1, 0, 0), nil, color:Lerp(dark, 0.3))
			end
		end
		for _, x in { -1, 1 } do
			top(V(0.2, 0.24, 0.36), V(x * 0.55, y + 2.5, -0.62), A(-0.7, 0, 0), nil, dark)
			top(V(0.16, 0.14, 0.16), V(x * 0.4, y + 1.84, -1.56), nil, nil, dark)
			top(V(0.1, 0.07, 0.7), V(x * 0.4, y + 1.66, -1.36), A(-0.32, 0, 0), nil, dark)
		end
	end
	m.WorldPivot = cf
	m.Parent = parent
	return m
end

------------------------------------------------------------------ a Sburb spirograph drawn with curved beams; turning its one part turns it all
function K.spirograph(cf, r, off, n, width, color, alpha, parent, paint) -- paint: drawn on the ground, where people fight on it, so it doesn't shine
	local core = part(V(0.2, 0.2, 0.2), cf, color, nil, parent, { Transparency = 1 })
	for i = 1, n do
		local a = i / n * math.pi * 2
		local c, at = V(math.cos(a) * off, math.sin(a) * off, 0), {}
		for q = 0, 3 do
			local t = q * math.pi / 2 + a
			at[q] = Instance.new("Attachment")
			at[q].CFrame = CFrame.fromMatrix(c + V(math.cos(t), math.sin(t), 0) * r, V(-math.sin(t), math.cos(t), 0), V(math.cos(t), math.sin(t), 0))
			at[q].Parent = core
		end
		for q = 0, 3 do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = at[q], at[(q + 1) % 4]
			b.CurveSize0, b.CurveSize1, b.Segments = r * 0.5523, r * 0.5523, 12
			b.Width0, b.Width1, b.FaceCamera = width, width, not paint
			b.Color, b.Transparency, b.LightEmission, b.LightInfluence = ColorSequence.new(color), NumberSequence.new(alpha or 0.15), paint and 0 or 1, 0
			b.Parent = core
		end
	end
	return core
end

function K.glow(cf, size, color, alpha, parent, bright) -- a soft disc that always faces the camera
	local p = part(V(1, 1, 1), cf, color, nil, nil, { Transparency = 1 })
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.LightInfluence, bb.Brightness, bb.MaxDistance = UDim2.fromScale(size, size), 0, bright or 1, math.huge
	bb:SetAttribute("Scenery", true) -- part of the place: cinematics hide labels, never the sky
	local im = Instance.new("ImageLabel")
	im.Size, im.BackgroundTransparency, im.Image, im.ImageColor3, im.ImageTransparency = UDim2.fromScale(1, 1), 1, "rbxasset://textures/particles/smoke_main.dds", color, alpha
	im.Parent, bb.Parent, p.Parent = bb, p, parent
	return im
end
function K.emitter(p, color, rate, life, speed, size, spread, props)
	local e = Instance.new("ParticleEmitter")
	e.Color, e.Rate, e.Lifetime, e.Speed = ColorSequence.new(color), rate, NumberRange.new(life * 0.6, life), NumberRange.new(speed * 0.5, speed)
	e.Size, e.SpreadAngle, e.LightEmission, e.LightInfluence = NumberSequence.new(size), Vector2.new(spread, spread), 0.9, 0
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(0.8, 0.45), NumberSequenceKeypoint.new(1, 1) })
	for k, v in props or {} do e[k] = v end
	e.Parent = p
	return e
end

------------------------------------------------------------------ places
function K.island(cf, w, color, rock, rng, parent) -- a tuft of ground with rock hanging under it
	cyl(1.6, w, cf * CF(0, -0.8, 0), color, "Slate", parent)
	for i = 1, 4 do
		local k = 1 - i / 5
		part(V(w * k * 0.8, w * 0.2, w * k * 0.8), cf * CF(rng:NextNumber(-1, 1) * w * 0.05, -1.4 - i * w * 0.15, rng:NextNumber(-1, 1) * w * 0.05) * A(0, i * 0.7, rng:NextNumber(-0.1, 0.1)), rock:Lerp(Color3.new(0.03, 0.03, 0.06), i * 0.14), "Slate", parent)
	end
end

-- John's house, after the panel of it on its pillar (page 1901): two gables joined at a corner, grey roofs, blue windows, the balcony with
-- the railing, a chimney of brick. c: the ground in front of the door, which looks along -Z
function K.egbert(c, parent, solid)
	local PAPER, ROOF, GREY, SKY = K.PAPER, B.hex("8A8A94"), B.hex("B8B8C2"), B.hex("2EB8F0")
	local BLOCK = solid and { CanCollide = true, CanQuery = true } or nil
	local function wing(h, w, d, tall) -- a gable end at -Z
		part(V(w, tall, d), h * CF(0, tall / 2, 0), PAPER, nil, parent, BLOCK)
		for s = -1, 1, 2 do
			part(V(d, w * 0.42, w / 2), h * CF(s * w / 4, tall + w * 0.21, 0) * A(0, s * -math.pi / 2, 0), PAPER, nil, parent).Shape = Enum.PartType.Wedge
			part(V(w * 0.7, 0.5, d + 1.6), h * CF(s * w * 0.27, tall + w * 0.215, 0) * A(0, 0, s * -0.698), ROOF, "Slate", parent)
		end
		part(V(w + 0.3, 0.4, d + 0.3), h * CF(0, 0.2, 0), GREY, "Slate", parent)
	end
	local function window(at, w, t)
		part(V(w + 0.7, t + 0.7, 0.2), at, GREY, nil, parent)
		part(V(w, t, 0.3), at, SKY, "Neon", parent, NEON)
		part(V(0.2, t, 0.36), at, GREY, nil, parent)
		part(V(w, 0.2, 0.36), at * CF(0, t * 0.1, 0), GREY, nil, parent)
	end
	local a = c * CF(7, 0, 8)
	wing(a, 9, 11, 9)
	wing(c * CF(-4.5, 0, 10) * A(0, math.pi / 2, 0), 8, 13, 8)
	window(a * CF(-1.9, 6.6, -5.55), 1.8, 2.4) window(a * CF(1.9, 6.6, -5.55), 1.8, 2.4) window(a * CF(2, 2.6, -5.55), 1.8, 2.4)
	window(c * CF(-7.4, 5.6, 5.95), 1.7, 2.2) window(c * CF(-7.4, 2.4, 5.95), 1.7, 2.2)
	part(V(2.2, 4.2, 0.3), a * CF(-1.6, 2.1, -5.6), GREY, nil, parent) -- the front door and its step
	part(V(1.7, 3.8, 0.36), a * CF(-1.6, 1.9, -5.62), PAPER, nil, parent)
	K.ball(0.3, a * CF(-1, 1.9, -5.9), K.GOLD, "Metal", parent)
	part(V(3, 0.5, 2), a * CF(-1.6, 0.25, -6.6), GREY, "Concrete", parent, BLOCK)
	part(V(6, 0.4, 4), c * CF(-0.6, 4.6, 4.4), GREY, nil, parent, BLOCK) -- the balcony
	for i = 0, 8 do part(V(0.2, 1.6, 0.2), c * CF(-3.4 + i * 0.7, 5.5, 2.5), PAPER, nil, parent) end
	part(V(6.2, 0.25, 0.35), c * CF(-0.6, 6.3, 2.5), PAPER, nil, parent)
	for _, x in { -3.4, 2.2 } do part(V(0.4, 4.4, 0.4), c * CF(x, 2.2, 2.6), PAPER, nil, parent) end
	part(V(1.8, 16, 1.8), c * CF(1.4, 8, 8.4), B.hex("B0604A"), "Brick", parent)
	part(V(2.3, 0.7, 2.3), c * CF(1.4, 16, 8.4), GREY, "Concrete", parent)
end
function K.house(at, parent) -- every session ends up looking like this: a house on far too much tower, and the first gate above it
	local y = 0
	for i = 1, 8 do
		local w, h = 15 - i * 0.7 + (i % 3) * 1.5, 7 + i % 2 * 2
		part(V(w, h, w * 0.8), at * CF((i % 3 - 1) * 1.2, y + h / 2, 0) * A(0, i * 0.12, 0), i % 2 == 0 and Color3.fromRGB(214, 210, 222) or Color3.fromRGB(150, 146, 168), "Concrete", parent)
		part(V(w + 1.2, 0.6, w * 0.8 + 1.2), at * CF((i % 3 - 1) * 1.2, y + h, 0) * A(0, i * 0.12, 0), K.INK, "Slate", parent)
		local f = at * CF((i % 3 - 1) * 1.2, y, 0) * A(0, i * 0.12, 0) * CF(0, 0, -w * 0.4)
		for x = -1, 1, 2 do -- windows, somebody up on every third floor, and the stairs that go back and forth up the front of it
			part(V(2, 2.4, 0.3), f * CF(x * w * 0.3, h * 0.62, 0), Color3.fromRGB(110, 106, 130), nil, parent)
			part(V(1.4, 1.8, 0.4), f * CF(x * w * 0.3, h * 0.62, 0), i % 3 == 1 and K.GOLD or Color3.fromRGB(46, 184, 240), "Neon", parent, NEON)
		end
		local dir = i % 2 == 0 and 1 or -1
		part(V(math.sqrt(w * w * 0.64 + h * h), 0.5, 2), f * CF(0, h / 2, -1.2) * A(0, 0, dir * math.atan2(h, w * 0.8)), Color3.fromRGB(184, 180, 200), "Concrete", parent)
		part(V(2.6, 0.5, 2.4), f * CF(dir * w * 0.44, h, -1.2), Color3.fromRGB(184, 180, 200), "Concrete", parent)
		y += h + 0.6
	end
	local h = at * CF(0, y, 0)
	part(V(25, 1, 17), h * CF(0.5, 0.2, 1), B.hex("3E9A4A"), "Grass", parent)
	K.egbert(h * CF(0, 0.7, -6), parent)
	K.light(part(V(1, 1, 1), h * CF(0, 8, -10), K.GOLD, nil, parent, { Transparency = 1 }), K.GOLD, 40, 1.4)
	return K.spirograph(h * CF(0, 34, 0) * A(math.pi / 2, 0, 0), 7, 5, 7, 0.35, K.GREEN, 0.35, parent)
end

function K.gear(cf, d, color, hub, parent, thick, solid) -- a wheel whose axle runs along Z: rim, spokes and hub, so you see through it. Lying flat (something to stand on) it is a full disc
	local m = Instance.new("Model")
	local t, props = thick or 2, { CanCollide = solid == true }
	local teeth = math.clamp(math.floor(d * 0.8), 8, 18)
	local function disc(d2, t2, c) part(V(t2, d2, d2), cf * A(0, math.pi / 2, 0), c, "Metal", m, { Shape = Enum.PartType.Cylinder, CanCollide = solid == true }) end
	local w = d * 0.13 -- how broad the rim is
	if math.abs(cf.LookVector.Y) > 0.7 then
		disc(d, t, color)
		disc(d * 0.74, t + 0.06, color:Lerp(hub, 0.35))
	else
		local n = math.max(teeth, 12)
		for i = 1, n do part(V(math.tan(math.pi / n) * d * 1.02, w, t * 0.86), cf * A(0, 0, i / n * math.pi * 2) * CF(0, d / 2 - w / 2, 0), color, "Metal", m, props) end
	end
	local spokes = d > 24 and 6 or 5
	for i = 1, spokes do part(V(d * 0.1, d * 0.36, t * 0.6 + 0.1), cf * A(0, 0, i / spokes * math.pi * 2) * CF(0, d * 0.24, 0), color:Lerp(hub, 0.2), "Metal", m, props) end
	disc(d * 0.34, t * 1.1, color)
	disc(d * 0.2, t * 1.3, hub)
	for i = 1, teeth do part(V(d * 0.1, d * 0.12, t), cf * A(0, 0, i / teeth * math.pi * 2) * CF(0, d / 2 + d * 0.035, 0), color, "Metal", m, props) end
	m.WorldPivot = cf
	m.Parent = parent
	return m
end

function K.frog(cf, s, color, parent, solid) -- a squatting stone frog that looks along -Z
	local function e(size, off, c) return B.ellipsoid(size * s, c or color, cf * CF(off * s), parent) end
	e(V(8, 6, 8.4), V(0, 2.8, 0)).CanCollide = solid == true
	e(V(6.6, 4.4, 5.6), V(0, 5, -2.2))
	for x = -1, 1, 2 do
		e(V(3, 4.4, 5.4), V(x * 4, 1.8, 1.2)) -- haunches
		e(V(1.5, 3.4, 1.6), V(x * 2.6, 1.4, -3.4)) -- forelegs
		e(V(2.6, 0.7, 2.6), V(x * 2.9, 0.3, -4.4))
		ball(2.4 * s, cf * CF(V(x * 1.8, 7.1, -2.6) * s), K.PAPER, "SmoothPlastic", parent)
		ball(1.2 * s, cf * CF(V(x * 1.9, 7.2, -3.5) * s), K.INK, "SmoothPlastic", parent)
	end
	part(V(4.6, 0.25, 0.3) * s, cf * CF(V(0, 4.5, -4.9) * s), color:Lerp(Color3.new(0, 0, 0), 0.5), nil, parent)
end

function K.spike(cf, w, h, color, mat, parent, props) -- a square pyramid standing on cf: four corner wedges (the corner their slopes rise to is +X -Z)
	for q = 0, 3 do
		part(V(w / 2, h, w / 2), cf * A(0, q * math.pi / 2, 0) * CF(-w / 4, h / 2, w / 4), color, mat, parent, props).Shape = Enum.PartType.CornerWedge
	end
end
function K.pine(cf, h, color, snow, parent, solid) -- skirts of branches, one over another, with snow lying on them when it is near enough to see
	cyl(h * 0.34, h * 0.08, cf * CF(0, h * 0.17, 0), Color3.fromRGB(64, 46, 44), "Wood", parent, { CanCollide = solid == true })
	for i = 0, 2 do
		local w, at = h * (0.5 - i * 0.12), cf * CF(0, h * (0.2 + i * 0.23), 0) * A(0, i * 0.8, 0)
		K.spike(at, w, h * 0.38, color:Lerp(Color3.new(), 0.18 - i * 0.09), "SmoothPlastic", parent, NEON)
		if solid then K.spike(at * CF(0, h * 0.125, 0), w * 0.74, h * 0.29, snow, "SmoothPlastic", parent, NEON) end
	end
	if not solid then K.spike(cf * CF(0, h * 0.86, 0) * A(0, 1.6, 0), h * 0.13, h * 0.2, snow, "SmoothPlastic", parent, NEON) end
end

function K.column(cf, h, d, color, parent, solid) -- classical, usually broken
	local props = { CanCollide = solid == true }
	part(V(d * 1.7, d * 0.35, d * 1.7), cf * CF(0, d * 0.17, 0), color, "Marble", parent, props)
	cyl(h, d, cf * CF(0, h / 2 + d * 0.3, 0), color, "Marble", parent, props)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		cyl(h * 0.96, d * 0.2, cf * CF(math.cos(a) * d * 0.46, h / 2 + d * 0.3, math.sin(a) * d * 0.46), color:Lerp(Color3.new(0, 0, 0), 0.12), "Marble", parent)
	end
	part(V(d * 1.5, d * 0.4, d * 1.5), cf * CF(0, h + d * 0.45, 0), color, "Marble", parent, props)
end

function K.tower(cf, h, d, color, glowing, royal, parent, solid) -- royal: Prospit's gold domes; otherwise Derse's purple spikes
	local props = { CanCollide = solid == true }
	local dark = color:Lerp(Color3.new(0, 0, 0), 0.3)
	if royal then
		cyl(h, d, cf * CF(0, h / 2, 0), color, "Metal", parent, props)
		for i = 1, 3 do cyl(d * 0.14, d * 1.2, cf * CF(0, h * i / 3, 0), dark, "Metal", parent) end
		ball(d * 1.15, cf * CF(0, h + d * 0.25, 0), color:Lerp(K.PAPER, 0.35), "Metal", parent)
		cyl(d, d * 0.12, cf * CF(0, h + d * 1.2, 0), dark, "Metal", parent)
		ball(d * 0.26, cf * CF(0, h + d * 1.75, 0), glowing, "Neon", parent, NEON)
	else
		part(V(d, h, d), cf * CF(0, h / 2, 0), color, "Slate", parent, props)
		for i = 1, 4 do -- steps into a needle
			part(V(d * (0.95 - i * 0.2), h * 0.14, d * (0.95 - i * 0.2)), cf * CF(0, h * (1 + (i - 0.5) * 0.14), 0) * A(0, i * math.pi / 4, 0), dark, "Slate", parent)
		end
		for x = -1, 1, 2 do part(V(d * 0.16, h * 0.3, d * 0.16), cf * CF(x * d * 0.52, h * 1.02, d * 0.52 * x), dark, "Slate", parent) end
	end
	for i = 1, 3 do -- lit windows on the two sides people see
		local w = V(d * 0.16, h * 0.1, d * 1.04)
		part(royal and w or V(d * 0.16, h * 0.12, d * 1.03), cf * CF((i % 2 - 0.5) * d * 0.4, h * (i / 4 + 0.04), 0), glowing, "Neon", parent, NEON)
	end
end

--[[ A building on Prospit or Derse ("spire" or "front"), h tall on a w by d foot, its front to -Z. This is only the plain solid stone, which
is what fights touch; each player's own client/Moons gives it the comic's look (and leaves it as it is where meshes aren't allowed). ]]
local STONE = { prospit = { B.hex("F0AA14"), B.hex("FFD23C") }, derse = { B.hex("7A1EC8"), B.hex("A83CEC") }, derse_low = { B.hex("5C1C98"), B.hex("7A2CB4") } }
function K.moon(realm, piece, cf, w, h, d, parent, solid)
	local m, c, props = Instance.new("Model"), STONE[realm], { CanCollide = solid == true, CastShadow = false }
	m.Name = "MoonPiece"
	part(V(w, h * 0.5, d), cf * CF(0, h * 0.25, 0), c[1], nil, m, props)
	part(V(w * 0.55, h * 0.3, d * 0.55), cf * CF(0, h * 0.65, 0), c[2], nil, m, props)
	part(V(w * 0.2, h * 0.2, d * 0.2), cf * CF(0, h * 0.9, 0), c[1], nil, m, props)
	m.WorldPivot = cf
	m:SetAttribute("Realm", realm)
	m:SetAttribute("Piece", piece)
	m:SetAttribute("H", h)
	CollectionService:AddTag(m, "MoonPiece")
	m.Parent = parent
	return m
end

-- A solid stand-in, put together by fn(m), that each player's client/Moons dresses as the real thing (and leaves as it is where meshes aren't allowed).
function K.dressed(realm, piece, cf, h, p, fn)
	local m = Instance.new("Model")
	m.Name = "MoonPiece"
	fn(m)
	m.WorldPivot = cf
	m:SetAttribute("Realm", realm)
	m:SetAttribute("Piece", piece)
	m:SetAttribute("H", h)
	CollectionService:AddTag(m, "MoonPiece")
	m.Parent = p
	return m
end

return K
