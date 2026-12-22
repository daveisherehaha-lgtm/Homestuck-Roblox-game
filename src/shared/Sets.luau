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

------------------------------------------------------------------ chess pieces: stacks of { height, diameter }
local BASE = { { 0.5, 3 }, { 0.35, 2.5 }, { 0.25, 2 } }
local STACK = {
	pawn = { { 1.5, 1.1 }, { 0.25, 1.8 } }, rook = { { 2.2, 1.7 }, { 0.3, 2.3 }, { 0.7, 2.4 } }, bishop = { { 2.4, 1.2 }, { 0.25, 1.9 }, { 0.2, 1.4 } },
	queen = { { 3, 1.3 }, { 0.25, 2.1 }, { 0.6, 1.5 }, { 0.35, 2 } }, king = { { 3.3, 1.4 }, { 0.25, 2.2 }, { 0.7, 1.6 }, { 0.3, 2.1 } }, knight = { { 0.5, 1.8 } },
}
function K.piece(kind, scale, color, cf, parent, solid)
	local m = Instance.new("Model")
	m.Name = kind
	local props = { CanCollide = solid == true }
	local y = 0
	for _, set in { BASE, STACK[kind] } do
		for _, s in set do
			cyl(s[1] * scale, s[2] * scale, cf * CF(0, (y + s[1] / 2) * scale, 0), color, "Marble", m, props)
			y += s[1]
		end
	end
	local function top(size, off, rot) return part(size * scale, cf * CF(off * scale) * (rot or CF()), color, "Marble", m, props) end
	if kind == "pawn" then ball(1.7 * scale, cf * CF(0, (y + 0.6) * scale, 0), color, "Marble", m, props)
	elseif kind == "bishop" then
		ball(1.6 * scale, cf * CF(0, (y + 0.6) * scale, 0), color, "Marble", m, props)
		ball(0.5 * scale, cf * CF(0, (y + 1.6) * scale, 0), color, "Marble", m)
	elseif kind == "rook" then
		for i = 0, 3 do top(V(0.7, 0.6, 0.5), V(math.cos(i * math.pi / 2) * 0.85, y + 0.25, math.sin(i * math.pi / 2) * 0.85), A(0, -i * math.pi / 2 + math.pi / 2, 0)) end
	elseif kind == "queen" then
		for i = 0, 7 do ball(0.5 * scale, cf * CF(math.cos(i * math.pi / 4) * 0.8 * scale, (y + 0.2) * scale, math.sin(i * math.pi / 4) * 0.8 * scale), color, "Marble", m) end
		ball(0.8 * scale, cf * CF(0, (y + 0.4) * scale, 0), color, "Marble", m)
	elseif kind == "king" then
		top(V(0.4, 1.6, 0.4), V(0, y + 0.8, 0))
		top(V(1.2, 0.4, 0.4), V(0, y + 1, 0))
	elseif kind == "knight" then -- neck, head, muzzle, ears: it looks along -Z
		top(V(1.1, 2.4, 1.3), V(0, y + 1, 0.1), A(0.25, 0, 0))
		top(V(1, 1.1, 2.3), V(0, y + 2.2, -0.6), A(-0.35, 0, 0))
		top(V(0.25, 0.6, 0.3), V(-0.3, y + 2.95, 0.3)) top(V(0.25, 0.6, 0.3), V(0.3, y + 2.95, 0.3))
		top(V(0.3, 2, 0.6), V(0, y + 1.7, 0.85), A(0.2, 0, 0))
	end
	m.WorldPivot = cf
	m.Parent = parent
	return m
end

------------------------------------------------------------------ a Sburb spirograph drawn with curved beams; turning its one part turns it all
function K.spirograph(cf, r, off, n, width, color, alpha, parent)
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
			b.Width0, b.Width1, b.FaceCamera = width, width, true
			b.Color, b.Transparency, b.LightEmission, b.LightInfluence = ColorSequence.new(color), NumberSequence.new(alpha or 0.15), 1, 0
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

function K.house(at, parent) -- every session ends up looking like this: a house on far too much tower, and the first gate above it
	local y = 0
	for i = 1, 8 do
		local w, h = 15 - i * 0.7 + (i % 3) * 1.5, 7 + i % 2 * 2
		part(V(w, h, w * 0.8), at * CF((i % 3 - 1) * 1.2, y + h / 2, 0) * A(0, i * 0.12, 0), i % 2 == 0 and Color3.fromRGB(214, 210, 222) or Color3.fromRGB(150, 146, 168), "Concrete", parent)
		part(V(w + 1.2, 0.6, w * 0.8 + 1.2), at * CF((i % 3 - 1) * 1.2, y + h, 0) * A(0, i * 0.12, 0), K.INK, "Slate", parent)
		if i % 2 == 1 then part(V(1.8, 2.4, 0.3), at * CF(2.5 - i * 0.4, y + h / 2, -w * 0.42) * A(0, i * 0.12, 0), K.GOLD, "Neon", parent, NEON) end
		y += h + 0.6
	end
	local h = at * CF(0, y, 0)
	part(V(17, 9, 12), h * CF(0, 4.5, 0), K.PAPER, "SmoothPlastic", parent)
	for s = -1, 1, 2 do part(V(18.5, 0.8, 8.6), h * CF(0, 11.2, s * 3.4) * A(s * 0.72, 0, 0), Color3.fromRGB(58, 72, 130), "Slate", parent) end
	for _, w in { V(-5, 5, -6.1), V(5, 5, -6.1) } do part(V(2.8, 3, 0.2), h * CF(w), K.GOLD, "Neon", parent, NEON) end
	part(V(2.4, 5, 0.2), h * CF(0, 2.5, -6.1), B.hex("BD2438"), "Wood", parent)
	part(V(1.8, 5, 1.8), h * CF(5.5, 14, 2), Color3.fromRGB(120, 60, 60), "Brick", parent)
	K.light(part(V(1, 1, 1), h * CF(0, 8, -10), K.GOLD, nil, parent, { Transparency = 1 }), K.GOLD, 40, 1.4)
	return K.spirograph(h * CF(0, 34, 0) * A(math.pi / 2, 0, 0), 7, 5, 7, 0.35, K.GREEN, 0.35, parent)
end

function K.gear(cf, d, color, hub, parent, thick, solid) -- a wheel whose axle runs along Z
	local m = Instance.new("Model")
	local t, props = thick or 2, { CanCollide = solid == true }
	part(V(t, d, d), cf * A(0, math.pi / 2, 0), color, "Metal", m, { Shape = Enum.PartType.Cylinder, CanCollide = solid == true })
	part(V(t * 1.2, d * 0.4, d * 0.4), cf * A(0, math.pi / 2, 0), hub, "Metal", m, { Shape = Enum.PartType.Cylinder })
	local teeth = math.clamp(math.floor(d * 0.8), 8, 18)
	for i = 1, teeth do part(V(d * 0.11, d * 0.11, t), cf * A(0, 0, i / teeth * math.pi * 2) * CF(0, d / 2 + d * 0.04, 0), color, "Metal", m, props) end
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

function K.pine(cf, h, color, snow, parent, solid) -- layered, like something cut out of card
	cyl(h * 0.3, h * 0.09, cf * CF(0, h * 0.15, 0), Color3.fromRGB(64, 46, 44), "Wood", parent, { CanCollide = solid == true })
	for i = 0, 3 do
		local w, y = h * (0.52 - i * 0.12), h * (0.28 + i * 0.18)
		cyl(h * 0.13, w, cf * CF(0, y, 0), color, "Grass", parent)
		cyl(h * 0.035, w * 0.94, cf * CF(0, y + h * 0.08, 0), snow, "Snow", parent)
	end
	cyl(h * 0.16, h * 0.06, cf * CF(0, h, 0), snow, "Snow", parent)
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
local STONE = { prospit = { B.hex("F0AA14"), B.hex("FFD23C") }, derse = { B.hex("7A1EC8"), B.hex("A83CEC") } }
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

return K
