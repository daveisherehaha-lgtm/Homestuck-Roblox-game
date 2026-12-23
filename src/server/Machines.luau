--[[ The machines of the lobby, after the comic's own drawings: the Totem Lathe (pages 2052, 2105, 2109), the Punch Designix (2420, 3461), the Cruxtruder
(2056, 2070) and a Quest Bed (4980, 4981). Then the rest of what stands there: the transportalizers of Jade's tower (2751), a fenestrated wall (2855), and John's
living room (1957, 1979, 2002). Measured against John, who stands about 5 studs: the lathe is two and a half of him high and three long.
Each is built facing -Z round the frame it is given, so the viewer's left is +X. They return the part that carries the prompt.
The look: pale steel, black lines along the edges as the comic inks them, and green only where the comic has it. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)

local M = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local STEEL, PALE, INK, GREEN, CRUXITE = "B8BFCC", "DCE0E8", "2A2E38", "6BDB52", "63C7E6"

local function block(size, cf, color, m, mat) return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = m }) end
local function deco(size, cf, color, m, mat) local p = block(size, cf, color, m, mat) p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false return p end
local function cyl(h, d, cf, color, m, mat) return B.part({ Shape = Enum.PartType.Cylinder, Size = V(h, d, d), CFrame = cf * A(0, 0, math.pi / 2), Color = color, Material = mat or "SmoothPlastic", Parent = m }) end
local function rod(l, d, cf, color, m, mat) return B.part({ Shape = Enum.PartType.Cylinder, Size = V(l, d, d), CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = m }) end -- lying along X
local function mass(size, cf, m, color, bottom) -- a volume with its edges inked: the four uprights and the rim, and the foot if asked
	local p = block(size, cf, color or PALE, m, "Metal")
	local x, y, z, t = size.X / 2, size.Y / 2, size.Z / 2, 0.14
	for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do deco(V(t, size.Y + t, t), cf * CF(sx * x, 0, sz * z), INK, m) end end
	for _, sy in bottom and { 1, -1 } or { 1 } do
		for _, s in { -1, 1 } do
			deco(V(size.X + t, t, t), cf * CF(0, sy * y, s * z), INK, m)
			deco(V(t, t, size.Z + t), cf * CF(s * x, sy * y, 0), INK, m)
		end
	end
	return p
end
local function frame(w, h, cf, m) -- a thin inked rectangle on a face: a hatch, a panel. cf: its middle, -Z out of the face
	for _, s in { -1, 1 } do
		deco(V(w, 0.07, 0.05), cf * CF(0, s * h / 2, 0), INK, m)
		deco(V(0.07, h, 0.05), cf * CF(s * w / 2, 0, 0), INK, m)
	end
end
local function wheel(r, cf, m, spokes) -- a handwheel, its axle along Z
	local n = 12
	for i = 1, n do
		local a = i / n * math.pi * 2
		deco(V(r * 0.2, r * 0.56, r * 0.22), cf * A(0, 0, a) * CF(r, 0, 0), INK, m, "Metal")
	end
	for i = 1, spokes or 5 do deco(V(r * 0.16, r, r * 0.16), cf * A(0, 0, i / (spokes or 5) * math.pi * 2) * CF(0, r / 2, 0), INK, m, "Metal") end
	rod(r * 0.5, r * 0.44, cf * A(0, math.pi / 2, 0), PALE, m, "Metal")
end
local function sheet(part, face, ppx)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Parent = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, ppx or 40, 0, part
	return g
end
local function emblem(size, cf, m, color) -- Sburb's spirograph on a face: circles round a middle. cf: -Z out of the face
	local p = deco(V(size, size, 0.05), cf, PALE, m)
	p.Transparency = 1
	local px = size * 40
	local g = sheet(p, Enum.NormalId.Front)
	for i = 1, 12 do
		local a = i / 12 * math.pi * 2
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.62, 0.62)
		f.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.17, 0.5 + math.sin(a) * 0.17)
		f.BackgroundTransparency = 1
		local c, s = Instance.new("UICorner"), Instance.new("UIStroke")
		c.CornerRadius, c.Parent = UDim.new(0.5, 0), f
		s.Thickness, s.Color, s.Parent = math.max(1, px * 0.012), B.hex(color or GREEN), f
		f.Parent = g
	end
	return p
end
local function dials(w, h, cf, m) -- the black plates with white dots and a white square that all of them have
	deco(V(w, h, 0.1), cf, "101014", m)
	deco(V(w * 0.2, h * 0.62, 0.06), cf * CF(w * 0.33, 0, -0.06), "F4F6FA", m)
	for i, d in { 0.26, 0.4 } do rod(0.06, h * d, cf * CF(w * (0.06 - i * 0.16 + 0.04), -h * 0.08, -0.07) * A(0, math.pi / 2, 0), "F4F6FA", m).CanCollide = false end
end

------------------------------------------------------------------ Dave's decks (2212, 2243, 2462). shared/Hangout knows where the records and the speakers' cones are: leave those where they stand
function M.decks(at, m)
	local BODY, DECK, DARK = "C4C6D0", "8E929E", "46464F"
	mass(V(11, 0.4, 4.4), at * CF(0, 0.2, 0), m, BODY)
	mass(V(10.6, 0.3, 4.1), at * CF(0, 0.55, 0), m, BODY)
	mass(V(10.2, 2.2, 1.6), at * CF(0, 1.8, 1), m, BODY)
	for _, q in { { 4.3, 1.6 }, { -4.85, 0.5 } } do mass(V(q[2], 2.2, 3.7), at * CF(q[1], 1.8, 0), m, BODY) end -- the panels each side of the records
	mass(V(10.8, 0.5, 4.2), at * CF(0, 3.2, 0), m, BODY, true)
	deco(V(8.1, 2.2, 0.1), at * CF(-0.55, 1.8, -0.2), "141418", m)
	local rng = Random.new(2243)
	local SPINES = { "D8202E", "2A5AD8", "2EA84A", "F0C020", "F0F0F2", "18181C", "F07A1A", "F0F0F2", "D8202E", "2A9AD0" }
	local x = -4.55
	while x < 3.4 do -- every record he owns, spine out
		local w = rng:NextNumber(0.12, 0.24)
		deco(V(w - 0.03, rng:NextNumber(1.85, 2.08), 1.5), at * CF(x + w / 2, 1.72, -0.95 + rng:NextNumber(-0.06, 0.06)), SPINES[rng:NextInteger(1, #SPINES)], m)
		x += w
	end
	for _, sx in { -2.8, 2.8 } do
		mass(V(3.3, 0.5, 3.1), at * CF(sx, 3.7, 0), m, DECK)
		cyl(0.08, 2.8, at * CF(sx, 3.98, 0), "D8DAE2", m, "Metal")
		for i = 1, 24 do local a = i / 24 * math.pi * 2 deco(V(0.07, 0.05, 0.07), at * CF(sx + math.cos(a) * 1.35, 4.02, math.sin(a) * 1.35), INK, m) end -- the dots round the platter
		cyl(0.12, 2.6, at * CF(sx, 4.02, 0), "0C0C10", m)
		for _, d in { 2.2, 1.7, 1.25 } do deco(V(0.01, 0.01, 0.01), at * CF(sx, 4, 0), INK, m) local r = cyl(0.125, d, at * CF(sx, 4.022, 0), d == 1.7 and "17171D" or "24242C", m) r.CanCollide = false end
		cyl(0.13, 0.8, at * CF(sx, 4.03, 0), sx < 0 and "E02A2A" or "E8E8EE", m)
		cyl(0.2, 0.09, at * CF(sx, 4.08, 0), "D8DAE2", m, "Metal")
		-- the arm: a post in the corner, a bent tube, the head on the record; then the pitch slider and the button
		cyl(0.34, 0.5, at * CF(sx - 1.32, 4.1, 1.15), "D8DAE2", m, "Metal")
		deco(V(0.1, 0.1, 1.5), at * CF(sx - 1.3, 4.26, 0.42), "E8EAF0", m, "Metal")
		deco(V(0.1, 0.1, 0.62), at * CF(sx - 1.16, 4.24, -0.55) * A(0, -0.5, 0), "E8EAF0", m, "Metal")
		deco(V(0.22, 0.14, 0.34), at * CF(sx - 0.98, 4.18, -0.88) * A(0, -0.5, 0), INK, m)
		deco(V(0.12, 0.05, 1), at * CF(sx - 1.5, 3.98, -0.9), INK, m)
		deco(V(0.24, 0.12, 0.12), at * CF(sx - 1.5, 4.02, -0.75), "E8EAF0", m)
		deco(V(0.3, 0.1, 0.3), at * CF(sx + 1.4, 3.99, -1.3), "E02A2A", m)
		-- the leads, looping up off the back and down behind
		for k = 0, 1 do
			local last
			for i = 0, 8 do
				local a = i / 8 * math.pi
				local p = at * V(sx - 0.7 + k * 1.4, 3.6 + math.sin(a) * 1.05, 1.5 + (1 - math.cos(a)) * 0.6)
				if last then deco(V(0.13, 0.13, (p - last).Magnitude + 0.06), CFrame.lookAt((p + last) / 2, p), INK, m) end
				last = p
			end
			deco(V(0.13, 3.6, 0.13), at * CF(sx - 0.7 + k * 1.4, 1.8, 2.7), INK, m)
		end
	end
	mass(V(1.9, 0.6, 3.1), at * CF(0, 3.75, 0), m, DECK) -- the mixer
	for r = 0, 3 do for k = -1, 1 do deco(V(0.2, 0.16, 0.2), at * CF(k * 0.52, 4.1, 1.15 - r * 0.42), (r + k) % 3 == 0 and "E02A2A" or INK, m) end end
	for k = -1, 1 do
		deco(V(0.07, 0.03, 0.9), at * CF(k * 0.52, 4.07, -0.75), INK, m)
		deco(V(0.3, 0.14, 0.16), at * CF(k * 0.52, 4.12, -0.75 + k * 0.2), "F2F2F6", m)
	end
	deco(V(1.1, 0.03, 0.07), at * CF(0, 4.07, -1.36), INK, m) deco(V(0.16, 0.14, 0.3), at * CF(0.2, 4.12, -1.36), "F2F2F6", m)
	-- two sleeves he drew himself, left on the end of it
	for i, q in { { 4.75, -1.2, 0.2 }, { 4.85, -0.4, -0.35 } } do
		local s = deco(V(1, 0.05, 1), at * CF(q[1], 3.5 + i * 0.05, q[2]) * A(0, q[3], 0), "B89A6A", m)
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.Font, t.TextScaled, t.Text, t.TextColor3 = UDim2.fromScale(1, 0.5), 1, Enum.Font.PermanentMarker, true, "DAVE", B.hex(i == 1 and "D8202E" or "2EA84A")
		t.Parent = sheet(s, Enum.NormalId.Top, 60)
	end
	-- the speakers (2462): a dark box, a big ribbed cone in each, a row of knobs, four feet
	for _, sx in { -7, 7 } do
		for h = 0, 1 do
			local box = at * CF(sx, 1.4 + h * 2.8, 0.3)
			block(V(2.6, 2.8, 2.4), box, DARK, m)
			for _, s in { -1, 1 } do
				deco(V(0.1, 2.8, 0.1), box * CF(s * 1.28, 0, -1.2), "8A8A96", m)
				deco(V(2.6, 0.1, 0.1), box * CF(0, s * 1.38, -1.2), "8A8A96", m)
			end
			local up = box * CF(0, -0.2, -1.21)
			rod(0.12, 2.1, up * A(0, math.pi / 2, 0), "A8AAB6", m, "Metal").CanCollide = false
			rod(0.14, 1.9, up * A(0, math.pi / 2, 0), "141418", m).CanCollide = false
			for k = 0, 4 do cyl(0.1, 0.16, box * CF(-0.8 + k * 0.4, 1.08, -1.22) * A(math.pi / 2, 0, 0), k == 4 and "E02A2A" or "D8DAE2", m).CanCollide = false end
		end
	end
	-- the sampler on its cinder blocks, wired to the rest
	local side = at * CF(11.2, 0, -0.4) * A(0, -0.25, 0)
	for i = 0, 2 do
		mass(V(2.6, 1.1, 2), side * CF(0, 0.55 + i * 1.12, 0), m, "BCBEC8")
		for _, s in { -1, 1 } do deco(V(0.8, 0.66, 0.06), side * CF(s * 0.6, 0.55 + i * 1.12, -1.0), "17171D", m) end
	end
	local mpc = side * CF(0, 4.05, 0) * A(-0.38, 0, 0)
	mass(V(2.7, 0.6, 2.3), mpc, m, "2A52C8")
	deco(V(1, 0.06, 0.6), mpc * CF(0.6, 0.32, 0.65), "9AF04A", m, "Neon")
	for r = 0, 3 do for k = 0, 3 do deco(V(0.26, 0.1, 0.26), mpc * CF(-0.95 + k * 0.33, 0.33, -0.85 + r * 0.33), "D8DAE2", m) end end
	for k = 0, 3 do deco(V(0.18, 0.12, 0.18), mpc * CF(0.3 + k * 0.26, 0.33, -0.2), k == 0 and "E02A2A" or "101014", m) end
	for k = 0, 1 do
		local a, b = side * V(-1.1 + k * 0.4, 3.7, 1.1), at * V(5.4, 3.4 - k * 0.5, 1.6)
		local last
		for i = 0, 8 do
			local t = i / 8
			local p = a:Lerp(b, t) - V(0, math.sin(t * math.pi) * (2.2 - k * 0.6), 0)
			if last then deco(V(0.13, 0.13, (p - last).Magnitude + 0.05), CFrame.lookAt((p + last) / 2, p), INK, m) end
			last = p
		end
	end
end

------------------------------------------------------------------ Alchemiter (2521): a riveted slab, a platter with a star cut in it on a double rim, and at one corner the arm that reads the totem with a red light
function M.alchemiter(at, m)
	local W, H = 21, 3
	mass(V(W, H, W), at * CF(0, H / 2, 0), m, nil, true)
	for k = 0, 3 do -- two rows of rivets and a seam on every side
		local side = at * A(0, k * math.pi / 2, 0)
		deco(V(W, 0.08, 0.05), side * CF(0, 0.7, -W / 2 - 0.02), INK, m)
		for i = 0, 25 do deco(V(0.14, 0.14, 0.08), side * CF((i - 12.5) * 0.79, H - 0.45, -W / 2 - 0.01), INK, m) end
	end
	-- the inner plate, its corners cut off, and what stands on it: pucks at the corners, wedges between them holding the platter up
	local c = at * CF(-0.9, H, -0.9)
	for _, q in { { 17.4, 13.4 }, { 13.4, 17.4 } } do
		deco(V(q[1] + 0.2, 0.14, q[2] + 0.2), c * CF(0, 0.05, 0), INK, m)
		deco(V(q[1], 0.2, q[2]), c * CF(0, 0.08, 0), "B8BCC8", m)
	end
	for k = 0, 3 do
		local a = c * A(0, k * math.pi / 2, 0)
		mass(V(2.4, 1.6, 2.2), a * CF(0, 0.8, -6.9), m)
		deco(V(2.4, 0.07, 1.7), a * CF(0, 1.1, -8.1) * A(0.7, 0, 0), INK, m)
		for _, x in { -3.4, 3.4 } do
			cyl(0.8, 1.7, a * CF(x, 0.4, -7.7), PALE, m, "Metal")
			deco(V(0.05, 0.05, 0.05), a * CF(x, 0.8, -7.7), INK, m)
			local r = cyl(0.1, 1.8, a * CF(x, 0.5, -7.7), INK, m) r.CanCollide = false
			cyl(0.1, 1.5, a * CF(x, 0.86, -7.7), "B8BCC8", m)
		end
	end
	cyl(0.5, 13.6, c * CF(0, 1.5, 0), STEEL, m, "Metal")
	cyl(0.14, 14.9, c * CF(0, 1.8, 0), INK, m)
	cyl(0.4, 14.7, c * CF(0, 2.05, 0), PALE, m, "Metal")
	cyl(0.12, 14.9, c * CF(0, 2.28, 0), INK, m)
	local pad = cyl(1, 15.4, c * CF(0, 2.85, 0), PALE, m, "Metal")
	cyl(0.1, 15.6, c * CF(0, 3.32, 0), INK, m)
	cyl(0.1, 15.2, c * CF(0, 3.36, 0), "B8BCC8", m)
	local function star(n, r, step, turn, w) -- a star polygon: every point joined to the one `step` further on
		for i = 0, n - 1 do
			local a, b = (i / n) * math.pi * 2 + turn, ((i + step) / n) * math.pi * 2 + turn
			local p, q = c * V(math.cos(a) * r, 3.44, math.sin(a) * r), c * V(math.cos(b) * r, 3.44, math.sin(b) * r)
			deco(V(w, 0.05, (q - p).Magnitude), CFrame.lookAt((p + q) / 2, q), "9AA0AE", m)
		end
	end
	star(12, 6.7, 4, 0, 0.16) star(12, 5.2, 3, 0.26, 0.13) star(8, 2.6, 3, 0, 0.12)
	-- the pedestal in the corner, and the totem on it with its lathe cuts
	local t = at * CF(8, H, 3)
	for i, q in { { 1.5, 3.6 }, { 1.2, 3.5 }, { 0.7, 3.8 } } do
		local y = ({ 0.75, 2.1, 3.05 })[i]
		cyl(q[1], q[2], t * CF(0, y, 0), PALE, m, "Metal")
		cyl(0.1, q[2] + 0.12, t * CF(0, y + q[1] / 2, 0), INK, m)
	end
	local totem = cyl(3.4, 1.7, t * CF(0, 5.1, 0), CRUXITE, m, "Ice")
	totem.CanCollide = false
	for i, y in { -1.1, -0.5, 0.2, 0.9, 1.3 } do cyl(0.2, i % 2 == 0 and 1.96 or 1.4, totem.CFrame * CF(y, 0, 0) * A(0, 0, -math.pi / 2), i % 2 == 0 and "8FE4FF" or "2F8FB0", m, "Ice").CanCollide = false end
	-- the arm: a post, two long tubes on ringed joints, a wrist, and the reader
	local function tube(a, b, d)
		local cf = CFrame.lookAt((a + b) / 2, b) * A(0, math.pi / 2, 0)
		local l = (b - a).Magnitude
		rod(l, d, cf, PALE, m, "Metal")
		for _, s in { -1, 1 } do for k = 0, 2 do rod(0.12, d + 0.14, cf * CF(s * (l / 2 - 0.4 - k * 0.32), 0, 0), k == 1 and STEEL or INK, m).CanCollide = false end end
	end
	local function joint(p, d) B.ball(d, STEEL, CF(p), m).Anchored = true end
	local post, elbow, wrist, hand = at * V(8.4, H, 8.2), at * V(8.4, 18.6, 9.4), at * V(9.4, 17.4, 0.6), at * V(9, 9.4, -2.4)
	local neck = at * V(8.4, 11, 8.2)
	tube(post, neck, 1.7) joint(neck, 1.7)
	tube(neck, elbow, 1.5) joint(elbow, 1.8)
	tube(elbow, wrist, 1.4) joint(wrist, 1.6)
	tube(wrist, hand, 0.9) joint(hand, 1.1)
	local eye = totem.Position
	local gun = CFrame.lookAt(hand, eye)
	mass(V(0.9, 0.9, 1.6), gun * CF(0, 0, -0.5), m, INK)
	rod(1.2, 0.3, gun * CF(0, 0, -1.8) * A(0, math.pi / 2, 0), STEEL, m, "Metal")
	local far = (eye - hand).Magnitude - 0.85
	local ray = deco(V(0.12, 0.12, far - 2.3), gun * CF(0, 0, -2.3 - (far - 2.3) / 2), "FF2A2A", m, "Neon")
	ray.CastShadow = false
	return pad
end

------------------------------------------------------------------ Totem Lathe: cabinets and motor on the left, the arm with the chisels over the work, the tailstock on its rails on the right
function M.lathe(at, m)
	-- the bed the tailstock runs on
	block(V(11.4, 0.9, 4.6), at * CF(-3.4, 0.45, 0), PALE, m, "Metal")
	mass(V(10.8, 0.6, 3.6), at * CF(-3.4, 1.2, 0), m)
	for _, z in { -1, 1 } do mass(V(10.4, 0.5, 0.9), at * CF(-3.4, 1.75, z), m, STEEL) end
	mass(V(0.9, 2.1, 5), at * CF(-9.1, 1.05, 0), m)
	-- the tall column, and the lower cabinet beside it with the motor on top
	local column = mass(V(3, 11.4, 4.2), at * CF(2.6, 5.7, 0), m, nil, true)
	mass(V(3.3, 3, 4.5), at * CF(2.6, 1.5, -0.1), m)
	mass(V(3, 6.6, 3.8), at * CF(5.7, 3.3, 0), m, nil, true)
	local f = at * CF(2.6, 0, -2.13)
	for i = -2, 2 do deco(V(0.1, 0.9, 0.05), f * CF(i * 0.26 + 0.4, 10.7, 0), INK, m) end -- slots, a screen, a dial, three switches, hatches
	frame(2.2, 1.6, f * CF(0, 9.2, 0), m)
	deco(V(2, 1.4, 0.05), f * CF(0, 9.2, 0.01), "C6CFD8", m)
	rod(0.1, 1, f * CF(0.4, 7.7, 0) * A(0, math.pi / 2, 0), INK, m).CanCollide = false
	rod(0.14, 0.74, f * CF(0.4, 7.7, 0) * A(0, math.pi / 2, 0), PALE, m).CanCollide = false
	rod(0.12, 0.3, f * CF(-0.8, 7.9, 0) * A(0, math.pi / 2, 0), INK, m).CanCollide = false
	deco(V(3, 0.07, 0.05), f * CF(0, 6.8, 0), INK, m)
	frame(1.8, 1, f * CF(0, 6, 0), m)
	for i = -1, 1 do deco(V(0.18, 0.34, 0.06), f * CF(i * 0.42, 6, 0), INK, m) end
	frame(2.2, 1.7, f * CF(0, 4.3, 0), m)
	frame(2.2, 1.9, f * CF(0, 1.7, -0.22), m)
	local g = at * CF(5.7, 0, -1.93)
	emblem(2.1, g * CF(0, 5.2, 0), m)
	dials(2.4, 0.95, g * CF(0, 3.5, 0), m)
	deco(V(3, 0.07, 0.05), g * CF(0, 1.9, 0), INK, m)
	deco(V(0.95, 1.25, 0.1), at * CF(4.5, 6.9, -0.9) * A(-0.12, 0.1, 0.06), "E0202C", m) -- the card in its slot
	deco(V(0.62, 0.66, 0.12), at * CF(4.5, 7, -0.9) * A(-0.12, 0.1, 0.06), "F4F6FA", m)
	block(V(2.5, 1.6, 2.6), at * CF(5.6, 7.4, 0.2), "101014", m) -- the motor: black, a neck under a wider head
	block(V(3.1, 2.6, 3.2), at * CF(5.7, 9.4, 0), "101014", m)
	for _, sy in { -0.45, 0.45 } do
		rod(0.08, 0.56, at * CF(5.1, 9.4 + sy, -1.63) * A(0, math.pi / 2, 0), "F4F6FA", m).CanCollide = false
		rod(0.1, 0.36, at * CF(5.1, 9.4 + sy, -1.64) * A(0, math.pi / 2, 0), "101014", m).CanCollide = false
	end
	rod(0.08, 0.6, at * CF(6.5, 9.7, -1.63) * A(0, math.pi / 2, 0), "F4F6FA", m).CanCollide = false
	-- the arm: a long beam, the housing under it, and at its end the tool with three chisels
	mass(V(13.2, 1.9, 5), at * CF(1.2, 12.3, 0), m, nil, true)
	for i = -2, 2 do deco(V(0.09, 1, 0.05), at * CF(1.6 + i * 0.42, 12.3, -2.53), INK, m) end
	frame(2.3, 1.1, at * CF(1.6, 12.3, -2.53), m)
	mass(V(5.6, 2.4, 3.6), at * CF(-1.7, 10.15, 0), m, nil, true)
	dials(2.5, 1.1, at * CF(-0.6, 10.3, -1.83), m)
	for i, d in { 0.5, 0.2 } do rod(0.08, d, at * CF(-2.4 - i * 0.35, 10.6 - i * 0.25, -1.83) * A(0, math.pi / 2, 0), INK, m).CanCollide = false end
	mass(V(1.7, 3.4, 3.4), at * CF(-4.1, 9.65, 0), m, nil, true)
	rod(0.5, 1.1, at * CF(-3.4, 8.7, -1.9) * A(0, math.pi / 2, 0), INK, m, "Metal")
	rod(0.54, 0.6, at * CF(-3.4, 8.7, -1.92) * A(0, math.pi / 2, 0), PALE, m, "Metal")
	deco(V(1.5, 0.2, 0.2), at * CF(-4.2, 9, -2.1) * A(0, 0, -0.35), INK, m)
	rod(0.6, 0.34, at * CF(-4.9, 9.27, -2.1) * A(0, 0, -0.35), INK, m).CanCollide = false
	mass(V(1.1, 0.7, 1.1), at * CF(-3.7, 7.6, 0), m, STEEL)
	for i = -1, 1 do
		deco(V(0.24, 1.1, 0.3), at * CF(-3.7 + i * 0.34, 6.95 - (i == 0 and 0.15 or 0), 0), INK, m, "Metal")
		deco(V(0.12, 0.4, 0.16), at * CF(-3.7 + i * 0.34, 6.25 - (i == 0 and 0.15 or 0), 0), "9AA4B4", m, "Metal")
	end
	-- the table with its two wheels, the spindle, the totem being cut, the tailstock
	mass(V(5.4, 1.3, 3.2), at * CF(-1.7, 2.65, 0), m, STEEL)
	mass(V(6.4, 0.75, 4.4), at * CF(-1.7, 3.65, 0), m, nil, true)
	wheel(0.95, at * CF(-2.9, 2.8, -2.75), m)
	wheel(0.62, at * CF(-0.8, 2.2, -2.2), m)
	mass(V(1.3, 0.9, 1.6), at * CF(0.1, 4.45, 0), m)
	rod(2.1, 1.5, at * CF(0.1, 5.5, 0), PALE, m, "Metal")
	for _, x in { -0.55, -0.8 } do rod(0.1, 1.54, at * CF(x, 5.5, 0), INK, m) end
	local x = -1
	for _, d in { 1.5, 1.25, 1, 1.35, 1.6, 1.3, 0.95, 1.2, 1.5 } do -- the totem, half way to being something
		rod(0.36, d, at * CF(x - 0.18, 5.5, 0), CRUXITE, m, "Ice").CanCollide = false
		x -= 0.36
	end
	rod(3.4, 0.8, at * CF(-5.9, 5.5, 0), PALE, m, "Metal")
	for _, k in { -4.35, -4.6 } do rod(0.12, 1.2, at * CF(k, 5.5, 0), INK, m) end
	mass(V(2.3, 0.8, 3), at * CF(-7, 2.4, 0), m)
	mass(V(1.5, 2.2, 2), at * CF(-7, 3.8, 0), m)
	rod(2.2, 1.7, at * CF(-7, 5.4, 0), PALE, m, "Metal")
	for _, k in { -5.9, -8.1 } do rod(0.12, 1.74, at * CF(k, 5.4, 0), INK, m) end
	rod(0.9, 0.4, at * CF(-8.5, 5.4, 0), INK, m, "Metal")
	wheel(1.25, at * CF(-8.9, 5.4, 0) * A(0, math.pi / 2, 0), m)
	return column
end

------------------------------------------------------------------ Punch Designix: a desk with a sloping console on it, and somebody's home computer wired in
function M.designix(at, m)
	for _, s in { -1, 1 } do
		mass(V(1.1, 5.4, 4.4), at * CF(s * 4.7, 2.7, 0.4), m, nil, true)
		emblem(2.7, at * CF(s * 5.3, 3.5, 0.5) * A(0, -s * math.pi / 2, 0), m)
	end
	block(V(8.4, 2.6, 0.6), at * CF(0, 4, 1.8), PALE, m, "Metal")
	deco(V(8.4, 0.14, 0.7), at * CF(0, 2.7, 1.8), INK, m)
	local shelf = mass(V(11.4, 0.8, 3.4), at * CF(0, 5.6, -1.2), m, nil, true)
	-- the console: a step up from the shelf, then the slope
	mass(V(10.6, 1, 3.4), at * CF(0, 6.4, 1.2), m)
	local slope = at * CF(0, 7.95, 1.1) * A(math.rad(-38), 0, 0) -- +Y of this frame is out of the panel, +Z up it
	mass(V(10.6, 0.5, 4.5), slope, m, nil, true)
	for _, s in { -1, 1 } do block(V(0.5, 2.6, 2.1), at * CF(s * 5.04, 7.4, 1.9), PALE, m, "Metal") end
	block(V(10.6, 3.6, 0.5), at * CF(0, 7.6, 2.75), PALE, m, "Metal")
	for i, x in { 4.7, 3.6, 2.9, -4.6 } do mass(V(i == 4 and 1.4 or 0.55, 0.5, 0.6), slope * CF(x, 0.3, 2.1), m) end -- the bumps along its top
	local on = slope * CF(0, 0.27, 0) * A(math.pi / 2, 0, 0) -- lying on the panel: +X left, +Y up it, -Z out of it
	local function put(x, y) return on * CF(x, -y, 0) end -- y counts down from its middle
	frame(3, 0.6, put(3.2, -1.1), m) -- the slot a card goes in
	deco(V(2.4, 0.16, 0.12), put(3.2, -1.1), "101014", m)
	deco(V(1, 0.1, 0.55), put(3.2, -1.1) * CF(0, 0, -0.3), "E0202C", m)
	local card = deco(V(3.1, 1.3, 0.1), put(3.2, 0.95), "C6CFD8", m) -- the picture of what it will punch
	frame(3.3, 1.5, put(3.2, 0.95), m)
	local g = sheet(card, Enum.NormalId.Front)
	local holes = Random.new(612)
	for r = 0, 3 do for c = 0, 11 do
		if holes:NextNumber() < 0.45 then
			local h = Instance.new("Frame")
			h.Size, h.Position, h.BackgroundColor3, h.BorderSizePixel, h.Parent = UDim2.fromOffset(6, 8), UDim2.fromOffset(6 + c * 10, 5 + r * 11), B.hex("5A6472"), 0, g
		end
	end end
	for i, c in { "E8202C", "8A92A0" } do -- the two buttons, each on a plate of its own
		frame(1.4, 1.1, put(1.8 - i * 1.6, 0.5), m)
		rod(0.3, 0.62, put(1.8 - i * 1.6, 0.5) * A(0, math.pi / 2, 0), c, m).CanCollide = false
	end
	for i = 0, 1 do deco(V(0.18, 1, 0.12), put(-0.2 - i * 0.45, -1.1), INK, m) end
	frame(3.4, 2, put(-3.2, -0.4), m) -- the bay on the right, with its lid off
	deco(V(3.2, 1.8, 0.06), put(-3.2, -0.4), "9AA4B4", m)
	deco(V(2.2, 0.5, 0.3), put(-2.9, -0.5) * A(0, 0, 0.1), "101014", m)
	deco(V(0.1, 1.4, 0.2), put(-4.4, -0.4), INK, m)
	local kb = at * CF(-3, 6.3, -1.9) * A(math.rad(-8), math.rad(10), 0) -- the computer, on the shelf
	mass(V(4, 0.6, 2.7), kb, m, "ECE8DC")
	deco(V(3.8, 0.1, 1.6), kb * CF(0, 0.32, -0.4), "1C1C22", m)
	for r = 0, 3 do for c = 0, 10 do deco(V(0.25, 0.12, 0.25), kb * CF(1.55 - c * 0.31 - (r % 2) * 0.1, 0.4, 0.2 - r * 0.33), "E4E4E8", m) end end
	for i = 0, 4 do deco(V(0.3, 0.06, 0.2), kb * CF(1 - i * 0.5, 0.33, 0.95), INK, m) end
	for i = -1, 2 do -- the wires from the bay down to it: three pieces each
		local a, d = put(-2.9 - i * 0.4, -0.2) * V(0, 0, -0.2), kb * V(-i * 0.4, 0.3, 1.2)
		local b, c = a + V(0, 0.5, 0) + (d - a) * 0.3, d + V(0, 0.9, 0)
		for _, w in { { a, b }, { b, c }, { c, d } } do deco(V(0.14, 0.14, (w[2] - w[1]).Magnitude + 0.1), CFrame.lookAt((w[1] + w[2]) / 2, w[2]), i == 1 and "BD2438" or INK, m) end
	end
	return shelf
end

------------------------------------------------------------------ Cruxtruder: a riveted block, a rounded one on it with a screen on every side, and the pipe with its wheel
function M.cruxtruder(at, m)
	mass(V(13, 0.8, 13), at * CF(0, 0.4, 0), m, STEEL)
	local base = mass(V(11.4, 2.4, 11.4), at * CF(0, 2, 0), m)
	for k = 0, 3 do
		local side = at * A(0, k * math.pi / 2, 0)
		deco(V(11.4, 0.07, 0.05), side * CF(0, 1.35, -5.72), INK, m)
		for i = -4, 4 do deco(V(0.16, 0.16, 0.08), side * CF(i * 1.2, 2.8, -5.72), INK, m) end -- rivets
		-- a screen in its own sloping box
		mass(V(2.9, 1.9, 1.6), side * CF(0, 4.15, -4.5), m)
		local s = side * CF(0, 4.25, -5.36)
		frame(2.3, 1.3, s, m)
		local glass = deco(V(2.2, 1.2, 0.08), s, "0C0C10", m)
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.Font, t.TextScaled, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, Enum.Font.Code, true, "4:13", B.hex("FF3B3B")
		t.Parent = sheet(glass, Enum.NormalId.Front, 50)
		-- the rounded block: two boxes through each other and a post at every corner
		cyl(2.6, 3.2, side * CF(-2.4, 4.5, -2.4), PALE, m, "Metal")
		cyl(0.09, 3.26, side * CF(-2.4, 5.1, -2.4), INK, m)
		cyl(0.12, 3.24, side * CF(-2.4, 5.8, -2.4), INK, m)
	end
	for _, s in { V(8, 2.6, 4.8), V(4.8, 2.6, 8) } do
		block(s, at * CF(0, 4.5, 0), PALE, m, "Metal")
		deco(V(s.X + 0.06, 0.09, s.Z + 0.06), at * CF(0, 5.1, 0), INK, m)
		deco(V(s.X + 0.04, 0.12, s.Z + 0.04), at * CF(0, 5.8, 0), INK, m)
	end
	block(V(7.6, 0.4, 7.6), at * CF(0, 6, 0), PALE, m, "Metal")
	for i = 1, 14 do local a = i / 14 * math.pi * 2 deco(V(0.14, 0.08, 0.14), at * CF(math.cos(a) * 2.7, 6.22, math.sin(a) * 2.7), INK, m) end
	-- the pipe
	cyl(0.3, 4.5, at * CF(0, 6.3, 0), INK, m, "Metal")
	cyl(4, 4.2, at * CF(0, 8.2, 0), PALE, m, "Metal")
	for _, y in { 9.1, 9.3 } do cyl(0.06, 4.24, at * CF(0, y, 0), INK, m) end
	cyl(0.4, 3.7, at * CF(0, 10.3, 0), INK, m, "Metal")
	cyl(1.2, 4.2, at * CF(0, 11, 0), PALE, m, "Metal")
	for _, y in { 10.45, 10.9, 11.55 } do cyl(0.08, 4.25, at * CF(0, y, 0), INK, m) end
	emblem(3, at * CF(0, 11.63, 0) * A(math.pi / 2, 0, 0), m)
	rod(0.9, 0.36, at * CF(-2.4, 8.4, 0), INK, m, "Metal")
	wheel(1, at * CF(-2.95, 8.4, 0) * A(0, math.pi / 2, 0), m)
	return base
end

------------------------------------------------------------------ Quest Bed: a slab of a bed on a round cliff, four thin spires at its corners with a stone on each
function M.questbed(at, m)
	local LIGHT, MID, DARK = "3F86E8", "2A62BE", "1C4690"
	cyl(1.1, 19, at * CF(0, 0.55, 0), MID, m, "Slate")
	cyl(0.24, 19.3, at * CF(0, 1.15, 0), LIGHT, m, "Slate")
	for i = 0, 26 do -- the band that winds round its side
		local a = i / 26 * math.pi * 2
		deco(V(2.4, 0.2, 0.4), at * A(0, a, 0) * CF(0, 0.25 + i / 26 * 0.7, -9.5) * A(0, 0, 0.03), LIGHT, m, "Slate")
	end
	local b = at * CF(0, 1.25, 0)
	block(V(7.4, 0.6, 11.4), b * CF(0, 0.3, 0), DARK, m, "Slate")
	local bed = block(V(6.4, 1.5, 10.4), b * CF(0, 1.2, 0), LIGHT, m, "Slate")
	for _, e in { { V(6.8, 0.36, 0.5), V(0, 1.95, 5.1) }, { V(6.8, 0.36, 0.5), V(0, 1.95, -5.1) }, { V(0.5, 0.36, 10.4), V(3.15, 1.95, 0) }, { V(0.5, 0.36, 10.4), V(-3.15, 1.95, 0) } } do block(e[1], b * CF(e[2]), MID, m, "Slate") end
	emblem(4.4, b * CF(0, 1.99, -0.6) * A(math.pi / 2, 0, 0), m, "BFE0FF")
	-- the headboard: a wave along the top, higher to one side
	block(V(7, 2.4, 0.9), b * CF(0, 1.8, 5.6), MID, m, "Slate")
	for i, h in { 0.9, 1.6, 2.3, 1.9, 1.2, 1.5, 0.8 } do
		block(V(1.02, h, 0.9), b * CF(-3.5 + i - 0.5, 3 + h / 2, 5.6), MID, m, "Slate")
		cyl(0.92, 1.02, b * CF(-3.5 + i - 0.5, 3 + h, 5.6) * A(math.pi / 2, 0, 0), LIGHT, m, "Slate")
	end
	for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do
		local p = b * CF(sx * 3.9, 0, sz * 5.9)
		for i, d in { 1, 0.74, 0.5, 0.3 } do
			cyl(3.6, d, p * CF(0, i * 3.6 - 1.8, 0), i % 2 == 0 and LIGHT or MID, m, "Slate")
		end
		B.ball(0.95, "9AA0AC", p * CF(0, 14.7, 0), m).Material = Enum.Material.Slate
	end end
	for i, c in { { 6.2, 2, 0.5 }, { -6.4, -3, 1.9 }, { 5.6, -5, 2.6 }, { -5.8, 4.6, 0.2 } } do -- cracks in the stone
		deco(V(0.1, 0.05, 1.8), at * CF(c[1], 1.29, c[2]) * A(0, c[3], 0), DARK, m)
		deco(V(0.1, 0.05, 1), at * CF(c[1], 1.29, c[2]) * A(0, c[3] + 0.9, 0) * CF(0, 0, -0.6 - i * 0.05), DARK, m)
	end
	return bed
end

------------------------------------------------------------------ Transportalizer: three stone steps in a round, and triangles cut into the top. Returns the parts that take a gate's colour
local GLYPH = {} -- line by line, in studs from the middle
do
	local function tri(a, b, c) for _, l in { { a, b }, { b, c }, { c, a } } do table.insert(GLYPH, l) end end
	local P = function(x, y) return V(x, 0, y) * 0.0235 end
	for _, c in { { 0, -80 }, { -78, 57 }, { 78, 57 } } do
		tri(P(c[1] - 76, c[2]), P(c[1] + 26, c[2] - 71), P(c[1] + 26, c[2] + 71))
		tri(P(c[1] + 76, c[2]), P(c[1] - 26, c[2] - 71), P(c[1] - 26, c[2] + 71))
	end
	tri(P(0, -100), P(-88, 66), P(88, 66))
	tri(P(-38, -10), P(38, -10), P(0, 60))
end
function M.transportalizer(at, m)
	local STONE, LIP = "8E8E9A", "3C3C48"
	for i, s in { { 0.5, 11.6 }, { 0.3, 10.7 }, { 0.3, 10.1 } } do
		local y = ({ 0.25, 0.65, 0.95 })[i]
		cyl(s[1], s[2], at * CF(0, y, 0), STONE, m, "Slate")
		deco(V(0.1, s[2] + 0.12, s[2] + 0.12), at * CF(0, y + s[1] / 2 - 0.06, 0) * A(0, 0, math.pi / 2), LIP, m).Shape = Enum.PartType.Cylinder
	end
	local lit = {}
	local rim = deco(V(0.1, 12.1, 12.1), at * CF(0, 0.06, 0) * A(0, 0, math.pi / 2), "9FD8FF", m, "Neon")
	rim.Shape = Enum.PartType.Cylinder
	table.insert(lit, rim)
	for _, l in GLYPH do
		local a, b = at * (l[1] + V(0, 1.12, 0)), at * (l[2] + V(0, 1.12, 0))
		table.insert(lit, deco(V(0.13, 0.07, (b - a).Magnitude + 0.1), CFrame.lookAt((a + b) / 2, b), "9FD8FF", m, "Neon"))
	end
	return lit
end

------------------------------------------------------------------ A fenestrated wall: a white plate of a frame, riveted, with grey hoses looping out of its edges. cf: the middle, -Z the front
function M.fenestra(w, h, cf, m, panes, glass)
	local WHITE, HOSE, t = panes and "D4D8E0" or "8E94A4", panes and "A4AAB4" or "5E6472", 0.8 -- darker over a gate, whose own light falls on it
	for _, s in { -1, 1 } do
		block(V(w + t * 2, t, 0.7), cf * CF(0, s * (h + t) / 2, 0), WHITE, m)
		block(V(t, h, 0.7), cf * CF(s * (w + t) / 2, 0, 0), WHITE, m)
		for i = 0, math.floor(w / 1.4) do deco(V(0.13, 0.13, 0.08), cf * CF(-w / 2 + i * w / math.floor(w / 1.4), s * (h / 2 + t * 0.72), -0.36), HOSE, m) end
		for i = 0, math.floor(h / 1.4) do deco(V(0.13, 0.13, 0.08), cf * CF(s * (w / 2 + t * 0.72), -h / 2 + i * h / math.floor(h / 1.4), -0.36), HOSE, m) end
	end
	local function loop(at, r) -- a half ring, out along +X of its frame
		for i = 0, 5 do
			local a = (i + 0.5) / 6 * math.pi - math.pi / 2
			rod(r * 0.56, r * 0.42, at * A(0, 0, a) * CF(r, 0, 0) * A(0, 0, math.pi / 2), i % 2 == 0 and WHITE or HOSE, m).CanCollide = false
		end
	end
	for _, s in { -1, 1 } do
		for i = 1, 2 do loop(cf * CF(s * (w / 2 + t), (i - 1.5) * h * 0.48, 0) * A(0, s < 0 and math.pi or 0, 0), h * 0.13) end
	end
	local top = math.max(2, math.floor(w / 3.2))
	for i = 1, top do loop(cf * CF((i - (top + 1) / 2) * w / top, h / 2 + t, 0) * A(0, 0, math.pi / 2), math.min(0.95, h * 0.13)) end
	if panes then
		block(V(0.3, h, 0.4), cf * CF(0, 0, 0), WHITE, m)
		block(V(w, 0.3, 0.4), cf * CF(0, 0, 0), WHITE, m)
	end
	local pane = block(V(w, h, 0.14), cf * CF(0, 0, 0.05), glass or "22242C", m)
	pane.CastShadow = false
	return pane
end

------------------------------------------------------------------ John's living room: his sofa, high at the middle of the back with arms that roll over, the checked rug, the table with its lamp
function M.rug(w, d, cf, m) -- a border, and squares of two greys on the slant
	deco(V(w, 0.1, d), cf * CF(0, 0.05, 0), "3A3A44", m)
	deco(V(w - 0.8, 0.12, d - 0.8), cf * CF(0, 0.06, 0), "9A9AA4", m)
	local s = 2
	for x = 0, math.floor((w - 1.2) / s) - 1 do for z = 0, math.floor((d - 1.2) / s) - 1 do
		if (x + z) % 2 == 0 then deco(V(s, 0.14, s), cf * CF(-(math.floor((w - 1.2) / s) - 1) * s / 2 + x * s, 0.07, -(math.floor((d - 1.2) / s) - 1) * s / 2 + z * s), "6A6A76", m) end
	end end
end
function M.sofa(cf, m, color, seats) -- cf: on the floor under it, the seats look along -Z
	local dark = B.hex(color):Lerp(Color3.new(), 0.22)
	local w = seats * 3
	block(V(w + 1.2, 1.2, 4), cf * CF(0, 0.85, 0.3), dark, m)
	for _, x in { -1, 1 } do for _, z in { -1.2, 1.8 } do cyl(0.4, 0.6, cf * CF(x * (w / 2 + 0.2), 0.2, z), INK, m) end end
	deco(V(w, 0.1, 0.06), cf * CF(0, 0.3, -1.72), INK, m)
	deco(V(w, 0.1, 0.06), cf * CF(0, 1.36, -1.72), INK, m)
	deco(V(w + 1.2, 0.1, 0.06), cf * CF(0, 0.7, 2.32), INK, m)
	for i = 1, seats do -- cushions, and the seat itself just under their tops
		local x = (i - (seats + 1) / 2) * 3
		local seat = Instance.new("Seat")
		seat.Anchored, seat.Size, seat.CFrame, seat.Color, seat.Material = true, V(2.9, 0.8, 3), cf * CF(x, 1.7, -0.3), B.hex(color), Enum.Material.SmoothPlastic
		seat.TopSurface, seat.Parent = Enum.SurfaceType.Smooth, m
		rod(2.9, 0.8, cf * CF(x, 1.7, -1.8), color, m) -- its rounded front
		deco(V(0.06, 0.84, 3.4), cf * CF(x + 1.48, 1.7, -0.45), INK, m)
	end
	local n = seats * 2 -- the back, higher in the middle, a roll along the top
	for i = 1, n do
		local x = (i - (n + 1) / 2) * w / n
		local h = 3 + math.cos(x / (w / 2) * 1.25) * 1.1
		block(V(w / n + 0.02, h - 0.4, 1), cf * CF(x, 0.6 + (h - 0.4) / 2, 1.75) * A(-0.08, 0, 0), color, m)
		deco(V(w / n + 0.04, 0.08, 0.06), cf * CF(x, h - 0.25, 1.2) * A(0, 0, math.sin(x / (w / 2) * 1.25) * -0.34), INK, m)
		rod(w / n + 0.12, 1.05, cf * CF(x, 0.35 + h, 1.86) * A(0, 0, math.sin(x / (w / 2) * 1.25) * -0.34), color, m)
	end
	for _, s in { -1, 1 } do -- the arms: a slab, a roll along it with a spiral of piping on its end
		block(V(1.2, 2.2, 4.2), cf * CF(s * (w / 2 + 0.65), 1.5, 0.2), color, m)
		rod(4.4, 1.7, cf * CF(s * (w / 2 + 0.8), 2.75, 0.2) * A(0, math.pi / 2, 0), color, m)
		for i, d in { 1.76, 1.5, 0.5, 0.34 } do rod(0.06 + i * 0.03, d, cf * CF(s * (w / 2 + 0.8), 2.75, -2.02) * A(0, math.pi / 2, 0), i % 2 == 1 and INK or color, m).CanCollide = false end
		for _, y in { 0.42, 1.9 } do deco(V(1.24, 0.09, 0.06), cf * CF(s * (w / 2 + 0.65), y, -1.92), INK, m) end
		for _, k in { -0.58, 0.58 } do deco(V(0.09, 1.5, 0.06), cf * CF(s * (w / 2 + 0.65) + k, 1.16, -1.92), INK, m) end
		deco(V(0.06, 0.09, 4.2), cf * CF(s * (w / 2 + 1.27), 0.42, 0.2), INK, m)
		deco(V(0.06, 0.09, 4.2), cf * CF(s * (w / 2 + 1.27), 2.1, 0.2), INK, m)
	end
end
function M.lamptable(cf, m) -- two shelves on thin legs, and the lamp with a shade of leaves
	for _, y in { 2.6, 0.9 } do block(V(2.6, 0.2, 2.6), cf * CF(0, y, 0), INK, m, "Wood") end
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do block(V(0.2, 2.6, 0.2), cf * CF(x * 1.1, 1.3, z * 1.1), INK, m, "Wood") end end
	cyl(0.3, 1.1, cf * CF(0, 2.85, 0), "C9A227", m, "Metal")
	cyl(1.8, 0.3, cf * CF(0, 3.8, 0), "C9A227", m, "Metal")
	for i = 0, 9 do -- the shade: ten panes in a dome, lead between them
		local r = cf * CF(0, 5.2, 0) * A(0, i / 10 * math.pi * 2, 0)
		local p = deco(V(0.9, 1.2, 0.1), r * CF(0, -0.18, -1.15) * A(0.75, 0, 0), i % 2 == 0 and "F2C04A" or "7CC46A", m, "Neon")
		if i == 0 then local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = B.hex("FFE0B0"), 20, 1, p end
		deco(V(0.07, 1.3, 0.14), r * A(0, math.pi / 10, 0) * CF(0, -0.18, -1.2) * A(0.75, 0, 0), INK, m)
	end
	cyl(0.3, 0.7, cf * CF(0, 5.7, 0), "C9A227", m, "Metal")
end
function M.cake(cf, m) -- one of Dad's, two tiers with icing that has run, and a slice gone from it
	cyl(0.12, 2.6, cf * CF(0, 0.06, 0), "F4F6FA", m)
	for i, t in { { 0.8, 2.1, 0.5 }, { 0.65, 1.5, 1.2 } } do
		cyl(t[1], t[2], cf * CF(0, t[3], 0), "F6EFE2", m)
		cyl(0.16, t[2] + 0.1, cf * CF(0, t[3] + t[1] / 2, 0), "4C8AE0", m)
		for k = 0, 11 do
			local a = k / 12 * math.pi * 2
			deco(V(0.2, 0.2 + (k * 5 % 4) * 0.09, 0.12), cf * A(0, a, 0) * CF(0, t[3] + t[1] / 2 - 0.16 - (k * 5 % 4) * 0.045, -t[2] / 2 - 0.02), "4C8AE0", m)
		end
		if i == 2 then for k = 0, 4 do local p = cf * A(0, k / 5 * math.pi * 2, 0) * CF(0.45, 1.85, 0) deco(V(0.09, 0.5, 0.09), p, "F4F6FA", m) deco(V(0.1, 0.16, 0.1), p * CF(0, 0.34, 0), "FFB43C", m, "Neon") end end
	end
end
function M.computer(cf, m) -- on a table: the screen (returned, its front to -Z), the box under it, keys and a mouse
	block(V(3.6, 0.8, 2.6), cf * CF(0, 0.4, 0.6), "9298A6", m)
	deco(V(1.2, 0.12, 0.06), cf * CF(-0.9, 0.5, -0.72), INK, m)
	deco(V(0.2, 0.2, 0.08), cf * CF(1.4, 0.4, -0.72), "6BDB52", m, "Neon")
	mass(V(4.8, 3.4, 0.7), cf * CF(0, 2.7, 0.3) * A(0.08, 0, 0), m, "9298A6", true)
	mass(V(3, 2.4, 1.4), cf * CF(0, 2.6, 1.2) * A(0.08, 0, 0), m, "9298A6", true)
	for i = -2, 2 do deco(V(1.8, 0.08, 0.05), cf * CF(0, 2.6 + i * 0.3, 1.92) * A(0.08, 0, 0), INK, m) end -- vents
	local s = block(V(4.3, 2.8, 0.1), cf * CF(0, 2.74, -0.08) * A(0.08, 0, 0), "1A1A1A", m)
	block(V(3.2, 0.2, 1.1), cf * CF(0.2, 0.12, -1.7), INK, m)
	for r = 0, 2 do for c = 0, 9 do deco(V(0.24, 0.08, 0.24), cf * CF(1.6 - c * 0.31, 0.25, -1.4 - r * 0.3), "F4F6FA", m) end end
	block(V(0.45, 0.24, 0.7), cf * CF(-1.9, 0.12, -1.6), "F4F6FA", m)
	return s
end

------------------------------------------------------------------ A captchalogue card, standing on a corner: two corners cut, a red edge, something in the middle
function M.card(cf, m)
	local W, H = 2, 2.6
	local p = block(V(W, H, 0.12), cf, "F4F6FA", m)
	for _, s in { -1, 1 } do
		deco(V(0.14, H, 0.16), cf * CF(s * W / 2, 0, 0), "FF067C", m)
		deco(V(W + 0.14, 0.14, 0.16), cf * CF(0, s * H / 2, 0), "FF067C", m)
		deco(V(0.5, 0.18, 0.17), cf * CF(W / 2 - 0.14, H / 2 - 0.14, 0) * A(0, 0, -math.pi / 4), "FF067C", m)
		deco(V(1.2, 1.2, 0.06), cf * CF(0, 0.12, s * 0.06), "FFD6E8", m)
		emblem(1.1, cf * CF(0, 0.12, s * 0.1) * A(0, s > 0 and math.pi or 0, 0), m, "FF067C")
	end
	return p
end

return M
