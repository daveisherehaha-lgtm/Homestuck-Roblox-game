--[[ BRO, Dave's guardian: the first person built with client/Human, and the bar for the rest.

  Drawn from act5act2 02766 (full length in colour), 02871 (head on), 02763 (from below), 02874 (the glove), 02880 (the
  lunge), 02883 (the shades), 02892 (from behind) and the two Strife flashes with Dave (act3 00836, 00871: his silhouette,
  the hem of his trousers, how he comes and goes).

  Measured: 7.75 studs; cap and head a quarter of him; the face an upside-down triangle, 0.6 as wide as it is tall; the
  shades wider than his head; shoulders twice his head's width and sloping; belt just under half way up.
  Signature: the shades' points; hair flicking back past the cap in blades; square-cut sleeves; trousers belling out over
  his shoes; the long pale sword. Asymmetry: left-handed; the hair falls differently each side; one crease set per side.
  Attitude: in no hurry at all. The weight is on one hip, the sword hangs, and then he is behind you.
  Face: shades, a line of a mouth, and brows that do the talking over the frames. ]]

local Sculpt = require(script.Parent.Sculpt)
local H = require(script.Parent.Human)

local Bro = { looks = { {} } }
local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local I = CFrame.identity
local function rgb(h) return Color3.fromHex(h) end

local INK = rgb("0B0B0D")
local GREY, DARK, SOLE = rgb("7C7B78"), rgb("555557"), rgb("3C3C3F")
local BLADE = V(-0.5, -0.72, -0.46).Unit -- which way the sword points at rest

local function lined(hex, ink, crease, soft) return { color = rgb(hex), ink = ink or 0.034, inkColor = INK, crease = crease or 38, soft = soft or 0.3 } end
local SKIN = lined("FFFFFF", 0.034, 40, 0.38)
local SHIRT = lined("DADCE4", 0.036, 50, 0.52)
local HAIR = lined("FCFBF7", 0.024, 46, 0.3)
local CLOTH = { color = rgb("1A1A1F"), ink = 0.036, inkColor = INK, crease = 60, soft = 0.85 } -- the trousers
local GLOVE = { color = rgb("17171A"), ink = 0.024, inkColor = rgb("50505A"), crease = 45 }
local function flat(hex) return { color = rgb(hex), ink = 0 } end
local LINE = flat("0B0B0D") -- a drawn line
local CREASE = flat("4A4C56") -- a crease in the shirt
local STITCH = flat("55555E") -- a seam on black

------------------------------------------------------------------ sections, front to back, half of him
local TRUNK = { -- the shirt, tucked in and bloused over the belt
	{ 3.60, { { 0, -0.36 }, { 0.22, -0.355 }, { 0.41, -0.31 }, { 0.54, -0.19 }, { 0.585, 0 }, { 0.54, 0.19 }, { 0.41, 0.31 }, { 0.22, 0.355 }, { 0, 0.35 } } },
	{ 3.80, { { 0, -0.43 }, { 0.24, -0.43 }, { 0.47, -0.375 }, { 0.62, -0.22 }, { 0.665, 0 }, { 0.62, 0.23 }, { 0.47, 0.385 }, { 0.24, 0.44 }, { 0, 0.42 } } },
	{ 4.12, { { 0, -0.405 }, { 0.24, -0.4 }, { 0.45, -0.345 }, { 0.585, -0.2 }, { 0.625, 0 }, { 0.585, 0.21 }, { 0.45, 0.35 }, { 0.24, 0.39 }, { 0, 0.355 } } },
	{ 4.55, { { 0, -0.43 }, { 0.28, -0.445 }, { 0.52, -0.38 }, { 0.675, -0.21 }, { 0.72, 0 }, { 0.675, 0.23 }, { 0.52, 0.4 }, { 0.28, 0.43 }, { 0, 0.38 } } },
	{ 4.95, { { 0, -0.455 }, { 0.32, -0.5 }, { 0.61, -0.42 }, { 0.79, -0.22 }, { 0.84, 0.02 }, { 0.79, 0.26 }, { 0.61, 0.43 }, { 0.32, 0.47 }, { 0, 0.41 } } },
	{ 5.22, { { 0, -0.41 }, { 0.34, -0.43 }, { 0.66, -0.35 }, { 0.86, -0.19 }, { 0.92, 0.02 }, { 0.86, 0.23 }, { 0.66, 0.38 }, { 0.34, 0.45 }, { 0, 0.41 } } },
	{ 5.42, { { 0, -0.32 }, { 0.29, -0.335 }, { 0.57, -0.25 }, { 0.76, -0.12 }, { 0.82, 0.04 }, { 0.76, 0.2 }, { 0.55, 0.31 }, { 0.29, 0.385 }, { 0, 0.37 } } },
	{ 5.58, { { 0, -0.25 }, { 0.17, -0.245 }, { 0.32, -0.175 }, { 0.41, -0.07 }, { 0.43, 0.05 }, { 0.41, 0.17 }, { 0.32, 0.27 }, { 0.17, 0.33 }, { 0, 0.33 } } },
	{ 5.66, { { 0, -0.215 }, { 0.12, -0.2 }, { 0.22, -0.14 }, { 0.27, -0.05 }, { 0.285, 0.05 }, { 0.27, 0.15 }, { 0.22, 0.23 }, { 0.12, 0.28 }, { 0, 0.29 } } },
}
local HEAD = { -- chin to crown: chin, the turn of the jaw, cheekbones, sockets, brow
	{ 5.79, { { 0, -0.52 }, { 0.08, -0.515 }, { 0.13, -0.47 }, { 0.155, -0.38 }, { 0.15, -0.27 }, { 0.12, -0.17 }, { 0.08, -0.1 }, { 0.04, -0.07 }, { 0, -0.07 } } },
	{ 5.86, { { 0, -0.625 }, { 0.115, -0.61 }, { 0.185, -0.54 }, { 0.225, -0.41 }, { 0.235, -0.24 }, { 0.2, -0.09 }, { 0.14, 0 }, { 0.07, 0.04 }, { 0, 0.05 } } },
	{ 6.00, { { 0, -0.625 }, { 0.14, -0.605 }, { 0.25, -0.52 }, { 0.325, -0.34 }, { 0.355, -0.1 }, { 0.325, 0.08 }, { 0.24, 0.2 }, { 0.12, 0.25 }, { 0, 0.26 } } },
	{ 6.18, { { 0, -0.615 }, { 0.17, -0.595 }, { 0.315, -0.5 }, { 0.425, -0.27 }, { 0.465, 0 }, { 0.435, 0.18 }, { 0.33, 0.34 }, { 0.17, 0.41 }, { 0, 0.42 } } },
	{ 6.40, { { 0, -0.605 }, { 0.2, -0.59 }, { 0.385, -0.5 }, { 0.51, -0.26 }, { 0.545, 0.02 }, { 0.515, 0.24 }, { 0.4, 0.42 }, { 0.2, 0.5 }, { 0, 0.51 } } },
	{ 6.60, { { 0, -0.555 }, { 0.19, -0.54 }, { 0.37, -0.465 }, { 0.5, -0.27 }, { 0.545, 0.02 }, { 0.525, 0.26 }, { 0.42, 0.45 }, { 0.21, 0.54 }, { 0, 0.55 } } },
	{ 6.80, { { 0, -0.63 }, { 0.2, -0.61 }, { 0.385, -0.51 }, { 0.51, -0.28 }, { 0.55, 0.02 }, { 0.53, 0.27 }, { 0.42, 0.47 }, { 0.21, 0.56 }, { 0, 0.57 } } },
	{ 7.05, { { 0, -0.61 }, { 0.2, -0.59 }, { 0.38, -0.49 }, { 0.5, -0.27 }, { 0.54, 0.02 }, { 0.52, 0.27 }, { 0.41, 0.47 }, { 0.21, 0.55 }, { 0, 0.56 } } },
	{ 7.25, { { 0, -0.45 }, { 0.16, -0.44 }, { 0.3, -0.36 }, { 0.4, -0.2 }, { 0.43, 0.02 }, { 0.41, 0.2 }, { 0.32, 0.36 }, { 0.16, 0.43 }, { 0, 0.44 } } },
}
local SEAT = { -- the trousers from the crotch to the belt
	{ 2.62, { { 0, -0.12 }, { 0.12, -0.12 }, { 0.22, -0.1 }, { 0.28, -0.05 }, { 0.3, 0 }, { 0.28, 0.06 }, { 0.22, 0.12 }, { 0.12, 0.14 }, { 0, 0.14 } } },
	{ 2.80, { { 0, -0.27 }, { 0.2, -0.3 }, { 0.42, -0.28 }, { 0.58, -0.17 }, { 0.64, 0.01 }, { 0.58, 0.2 }, { 0.42, 0.33 }, { 0.2, 0.34 }, { 0, 0.29 } } },
	{ 3.10, { { 0, -0.37 }, { 0.22, -0.37 }, { 0.47, -0.33 }, { 0.66, -0.19 }, { 0.72, 0.01 }, { 0.66, 0.23 }, { 0.47, 0.41 }, { 0.22, 0.44 }, { 0, 0.38 } } },
	{ 3.40, { { 0, -0.385 }, { 0.22, -0.38 }, { 0.44, -0.33 }, { 0.6, -0.19 }, { 0.65, 0 }, { 0.6, 0.21 }, { 0.44, 0.37 }, { 0.22, 0.41 }, { 0, 0.38 } } },
	{ 3.74, { { 0, -0.375 }, { 0.22, -0.37 }, { 0.42, -0.325 }, { 0.56, -0.2 }, { 0.605, 0 }, { 0.56, 0.2 }, { 0.42, 0.325 }, { 0.22, 0.37 }, { 0, 0.365 } } },
}
-- { angle, y } to { angle, y }, width, height. Pulled from the armpits, bunched over the belt, slack down the back.
local FOLDS = {
	{ 62, 5.02, 18, 4.72, 0.13, 0.05 }, { 70, 4.8, 30, 4.42, 0.12, 0.045 }, { -58, 5.05, -14, 4.8, 0.13, 0.05 }, { -72, 4.72, -34, 4.3, 0.12, 0.05 },
	{ 66, 4.9, 26, 4.56, 0.08, -0.04 }, { -64, 4.88, -24, 4.54, 0.08, -0.04 },
	{ 48, 3.74, 58, 4.3, 0.12, 0.06 }, { 28, 3.72, 20, 4.12, 0.09, 0.045 }, { -18, 3.72, -30, 4.06, 0.09, 0.04 }, { -46, 3.74, -60, 4.36, 0.13, 0.06 },
	{ 39, 3.76, 40, 4.2, 0.07, -0.04 }, { -38, 3.74, -44, 4.16, 0.07, -0.04 },
	{ 96, 3.76, 88, 4.4, 0.12, 0.05 }, { -100, 3.76, -90, 4.5, 0.12, 0.05 }, { 130, 3.76, 150, 4.3, 0.14, 0.06 }, { -128, 3.76, -152, 4.4, 0.14, 0.06 }, { 176, 3.76, 180, 4.2, 0.12, 0.05 },
	{ 120, 5.0, 168, 4.66, 0.14, 0.05 }, { -120, 5.0, -166, 4.6, 0.14, 0.05 },
}

local ARMS = {
	L = { { -0.84, 5.2, 0.02, 0.17 }, { -1.3, 5.02, 0.09, 0.205 }, { -1.75, 4.81, 0.11, 0.155 }, { -2.02, 4.75, -0.06, 0.172 }, { -2.58, 4.64, -0.4, 0.1 } },
	R = { { 0.84, 5.2, 0.02, 0.17 }, { 1.12, 4.78, 0, 0.205 }, { 1.4, 4.38, -0.06, 0.155 }, { 1.28, 4.54, -0.31, 0.172 }, { 1.02, 4.88, -0.84, 0.1 } },
}
local LEGS = { { 0.36, 3.31, 0.02, 0.385 }, { 0.43, 2.62, -0.05, 0.345 }, { 0.5, 1.9, -0.08, 0.285 }, { 0.54, 1.22, 0, 0.3 }, { 0.59, 0.62, 0.08, 0.385 }, { 0.62, 0.12, 0.13, 0.5 } }
Bro.LEGS, Bro.ARMS = LEGS, ARMS

------------------------------------------------------------------ parts
function Bro.parts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end

	------------------------------------------------ trousers' seat and belt
	local hips = group("hips", CF(0, 3.3, 0))
	add(hips, H.hull(SEAT, 4, 3, { folds = { { 40, 2.95, 8, 2.8, 0.1, 0.04 }, { -40, 2.95, -8, 2.8, 0.1, 0.04 }, { 150, 2.9, 180, 3.1, 0.12, 0.04 }, { -150, 2.9, -180, 3.1, 0.12, 0.04 } } }), CLOTH)
	local seat = H.on(H.surface(SEAT))
	add(hips, H.stroke(seat, { { 0.02, 3.5 }, { 0.03, 3.1 }, { 0, 2.86 } }, 0.012), STITCH) -- fly
	for s = -1, 1, 2 do add(hips, H.stroke(seat, { { s * 0.3, 3.52 }, { s * 0.4, 3.36 }, { s * 0.56, 3.26 } }, 0.013), STITCH) end -- pockets
	local band = {}
	for _, q in { { 3.545, 0.02 }, { 3.55, 0.05 }, { 3.745, 0.05 }, { 3.75, 0.02 } } do
		local pts = {}
		for j, p in SEAT[5][2] do local v = V(p[1], 0, p[2]) v += v.Unit * q[2] pts[j] = { v.X, v.Z } end
		table.insert(band, { q[1], pts })
	end
	add(hips, H.hull(band, 1, 3), { color = DARK, ink = 0.024, inkColor = INK, crease = 40 })
	local belt = H.on(H.surface(band))
	add(hips, H.sheet({ { 0.2, 3.765 }, { 0.2, 3.53 }, { -0.2, 3.53 }, { -0.2, 3.765 } }, belt, { thick = 0.04, step = 4 }), lined("F4F4F6", 0.022, 40, 0.4)) -- the plain white buckle
	add(hips, H.sheet({ { 0.145, 3.72 }, { 0.145, 3.575 }, { -0.145, 3.575 }, { -0.145, 3.72 } }, function(x, y, o) return belt(x, y, o + 0.035) end, { thick = 0.012, step = 3 }), { color = rgb("D3D4DA"), ink = 0.007, inkColor = INK, crease = 40, soft = 0.4 })
	for _, x in { 0.42, -0.42 } do
		add(hips, H.sheet({ { x + 0.035, 3.78 }, { x + 0.035, 3.51 }, { x - 0.035, 3.51 }, { x - 0.035, 3.78 } }, belt, { thick = 0.03, step = 2, rings = 1 }), { color = rgb("1C1C20"), ink = 0.012, inkColor = rgb("4A4A52"), crease = 40 })
	end

	------------------------------------------------ shirt and neck
	local torso = group("torso", CF(0, 3.62, 0), "hips")
	add(torso, H.hull(TRUNK, 4, 4, { folds = FOLDS }), SHIRT)
	local front, back = H.on(H.surface(TRUNK)), H.on(H.surface(TRUNK, true))
	for _, q in {
		{ { 0.6, 4.86 }, { 0.44, 4.7 }, { 0.3, 4.62 } }, { { -0.6, 4.84 }, { -0.42, 4.68 }, { -0.26, 4.6 } }, -- drag from the armpits
		{ { 0.36, 3.7 }, { 0.37, 3.92 }, { 0.41, 4.16 } }, { { -0.35, 3.7 }, { -0.38, 3.9 }, { -0.42, 4.1 } }, { { 0.1, 3.7 }, { 0.09, 3.86 } },
	} do add(torso, H.stroke(front, q, 0.012, false, 0.006), CREASE) end
	for _, q in { { { 0.5, 4.95 }, { 0.32, 4.72 }, { 0.2, 4.62 } }, { { -0.5, 4.95 }, { -0.3, 4.7 } }, { { 0.3, 3.72 }, { 0.26, 4.0 }, { 0.16, 4.2 } }, { { -0.3, 3.72 }, { -0.24, 4.06 } } } do
		add(torso, H.stroke(back, q, 0.012, false, 0.006), CREASE)
	end
	do -- the neckband: a flat rib, lower in front
		local p, r = {}, {}
		for i = 0, 28 do
			local a = i / 28 * TAU
			p[i + 1], r[i + 1] = V(math.sin(a) * 0.268, 5.665 - 0.03 * math.cos(a), 0.035 - math.cos(a) * 0.245), 0.04
		end
		add(torso, H.sweep(p, r, 8, { up = V(0, 1, 0), wide = 0.75, deep = 1.15, box = 3 }), lined("CDCFD8", 0.022, 45, 0.25))
	end
	local NECK = {}
	for i, q in { { 5.5, 1.25, 0.02 }, { 5.62, 1.05, 0 }, { 5.8, 0.95, -0.03 }, { 6.12, 0.98, -0.09 } } do
		local pts = {}
		for j, p in { { 0, -0.2 }, { 0.1, -0.19 }, { 0.18, -0.11 }, { 0.205, 0.03 }, { 0.14, 0.18 }, { 0, 0.21 } } do pts[j] = { p[1] * q[2], p[2] * q[2] + q[3] } end
		NECK[i] = { q[1], pts }
	end
	add(torso, H.hull(NECK, 3, 3), SKIN)

	------------------------------------------------ head
	local head = group("head", CF(0, 5.9, -0.04), "torso")
	add(head, H.hull(HEAD, 3, 3), SKIN)
	local face = H.on(H.surface(HEAD))
	-- the nose: one wedge, a plane each side of the bridge
	add(head, Sculpt.shape():loft({
		{ cf = CF(0, 6.52, -0.52), pts = { V(0.02, 6.52, -0.61), V(0.05, 6.51, -0.53), V(-0.05, 6.51, -0.53), V(-0.02, 6.52, -0.61) } },
		{ cf = CF(0, 6.42, -0.55), pts = { V(0.025, 6.42, -0.69), V(0.075, 6.42, -0.57), V(-0.075, 6.42, -0.57), V(-0.025, 6.42, -0.69) } },
		{ cf = CF(0, 6.31, -0.55), pts = { V(0.034, 6.305, -0.735), V(0.095, 6.3, -0.58), V(-0.095, 6.3, -0.58), V(-0.034, 6.305, -0.735) } },
		{ cf = CF(0, 6.26, -0.55), pts = { V(0.024, 6.262, -0.7), V(0.075, 6.255, -0.58), V(-0.075, 6.255, -0.58), V(-0.024, 6.262, -0.7) } },
	}, 4), { color = rgb("FFFFFF"), ink = 0.013, inkColor = INK, crease = 20, soft = 0.25 })

	-- the mouth, in two halves so a corner can lift; and teeth, kept inside his head until he needs them
	for s = -1, 1, 2 do
		local m = group(s > 0 and "mouthR" or "mouthL", CF(0, 6.085, -0.63), "head")
		add(m, H.stroke(face, { { 0, 6.085 }, { s * 0.06, 6.083 }, { s * 0.135, 6.076 } }, 0.0155, true, 0.006), LINE)
		if s > 0 then add(m, H.stroke(face, { { 0.128, 6.1 }, { 0.146, 6.055 } }, 0.011, false, 0.006), LINE) end
	end
	local grit = group("grit", CF(0, 6.085, -0.6), "head")
	add(grit, H.sheet({ { -0.15, 6.125 }, { 0.15, 6.14 }, { 0.165, 6.09 }, { 0.12, 6.03 }, { -0.12, 6.035 }, { -0.16, 6.085 } }, face, { thick = 0.014, step = 3 }), LINE)
	for i = -2, 2 do
		local x = i * 0.052
		add(grit, H.sheet({ { x - 0.022, 6.118 }, { x + 0.022, 6.12 }, { x + 0.022, 6.05 }, { x - 0.022, 6.05 } }, function(a, b, o) return face(a, b, o + 0.012) end, { thick = 0.008, step = 1, rings = 1 }), { color = rgb("FFFFFF"), ink = 0, soft = 0.8 })
	end
	for s = -1, 1, 2 do -- brows, just clear of the frames
		local b = group(s > 0 and "browR" or "browL", CF(s * 0.28, 6.72, -0.58), "head")
		add(b, H.sheet({ { s * 0.1, 6.665 }, { s * 0.12, 6.7 }, { s * 0.36, 6.77 }, { s * 0.54, 6.79 }, { s * 0.36, 6.725 } }, face, { thick = 0.05, step = 2, rings = 1, centre = { s * 0.28, 6.72 } }), LINE)
	end

	-- the shades: a frame wrapped round his face, darker lenses set in it, arms running back into his hair
	local shades = group("shades", CF(0, 6.6, -0.6), "head")
	local function wrap(x, y, out) return V(x * (1 + out * 0.4), y, -0.725 + 0.34 * x * x + 0.05 * math.abs(x) - out) end
	for s = -1, 1, 2 do
		local function rim(k) -- the lens outline, shrunk about its middle
			local out, mx, my = {}, 0.46, 6.52
			for i, q in { { 0.0, 6.6 }, { 0.09, 6.605 }, { 0.42, 6.655 }, { 0.97, 6.83 }, { 0.72, 6.5 }, { 0.56, 6.32 }, { 0.42, 6.235 }, { 0.26, 6.33 }, { 0.12, 6.49 }, { 0.0, 6.525 } } do
				out[i] = { s * (mx + (q[1] - mx) * k), my + (q[2] - my) * k }
			end
			return out
		end
		add(shades, H.sheet(rim(1), wrap, { thick = 0.055, step = 3, rings = 4, centre = { s * 0.46, 6.5 } }), { color = rgb("0A0A0C"), ink = 0.008, inkColor = rgb("34343C"), crease = 40 })
		local lens = rim(0.84)
		table.remove(lens, 10) table.remove(lens, 1)
		add(shades, H.sheet(lens, function(x, y, o) return wrap(x, y, o + 0.052) end, { thick = 0.012, step = 3, rings = 3, centre = { s * 0.46, 6.5 } }), { color = rgb("1D1D25"), ink = 0, crease = 40 })
		for _, g in { { 0.3, 0.085 }, { 0.43, 0.035 } } do -- the light in them, two slanted cuts
			local x, w = g[1], g[2]
			local cut = s > 0 and { { x, 6.4 }, { x + w, 6.4 }, { x + w + 0.13, 6.61 }, { x + 0.13, 6.59 } } or { { -x - w - 0.13, 6.4 }, { -x - 0.13, 6.4 }, { -x, 6.6 }, { -x - w, 6.6 } }
			add(shades, H.sheet(cut, function(a, b, o) return wrap(a, b, o + 0.06) end, { thick = 0.008, step = 2, rings = 1 }), flat("5B5B68"))
		end
		add(shades, H.sweep({ V(s * 0.84, 6.755, -0.47), V(s * 0.72, 6.73, -0.3), V(s * 0.63, 6.7, -0.05), V(s * 0.58, 6.66, 0.2) }, { 0.035, 0.04, 0.04, 0.03 }, 6, { up = V(0, 1, 0), wide = 0.5, box = 4 }), LINE)
	end

	-- hair: a shell round the back of the skull, then locks out of it
	local SHELL = {}
	for i, q in { { 6.0, 0.66, 0.06 }, { 6.14, 0.9, 0.03 }, { 6.4, 1.09, 0.01 }, { 6.7, 1.13, 0 }, { 7.0, 1.12, 0 } } do
		local pts = {}
		for j, p in HEAD[6][2] do pts[j] = { p[1] * q[2], p[2] < 0 and math.max(p[2], -0.3) * 0.75 or p[2] * q[2] + q[3] } end
		SHELL[i] = { q[1], pts }
	end
	add(head, H.hull(SHELL, 2, 2), HAIR)
	local mid = V(0, 6.55, 0)
	local LOCKS = { -- each side its own; { x, y, z, half width } from the scalp to the tip
		R = {
			{ { 0.5, 6.98, -0.2, 0.13 }, { 0.565, 6.6, -0.26, 0.125 }, { 0.53, 6.28, -0.3, 0.075 }, { 0.45, 6.02, -0.34, 0 } }, -- the sideburn
			{ { 0.44, 6.86, -0.04, 0.22 }, { 0.7, 6.9, 0.24, 0.27 }, { 0.9, 7.06, 0.52, 0.16 }, { 1.04, 7.42, 0.74, 0 } }, -- the blade past the cap
			{ { 0.44, 6.5, 0.04, 0.25 }, { 0.66, 6.44, 0.36, 0.27 }, { 0.86, 6.54, 0.68, 0.16 }, { 1.04, 6.9, 0.92, 0 } },
			{ { 0.34, 6.2, 0.12, 0.2 }, { 0.48, 6.02, 0.4, 0.2 }, { 0.6, 5.94, 0.64, 0.12 }, { 0.76, 6.0, 0.86, 0 } },
			{ { 0.26, 6.68, 0.4, 0.28 }, { 0.34, 6.58, 0.76, 0.27 }, { 0.42, 6.6, 1.04, 0.16 }, { 0.46, 6.86, 1.32, 0 } },
			{ { 0.2, 6.2, 0.36, 0.23 }, { 0.26, 5.96, 0.6, 0.2 }, { 0.3, 5.82, 0.8, 0.12 }, { 0.38, 5.8, 1.0, 0 } },
		},
		L = {
			{ { 0.5, 6.98, -0.2, 0.13 }, { 0.565, 6.6, -0.26, 0.12 }, { 0.53, 6.3, -0.3, 0.07 }, { 0.46, 6.08, -0.35, 0 } },
			{ { 0.44, 6.82, -0.02, 0.24 }, { 0.7, 6.8, 0.28, 0.28 }, { 0.92, 6.9, 0.55, 0.16 }, { 1.1, 7.2, 0.8, 0 } },
			{ { 0.42, 6.42, 0.06, 0.23 }, { 0.6, 6.3, 0.36, 0.24 }, { 0.78, 6.3, 0.66, 0.14 }, { 0.96, 6.5, 0.9, 0 } },
			{ { 0.32, 6.16, 0.16, 0.18 }, { 0.42, 5.96, 0.38, 0.17 }, { 0.52, 5.86, 0.58, 0.1 }, { 0.62, 5.82, 0.8, 0 } },
			{ { 0.28, 6.56, 0.4, 0.27 }, { 0.36, 6.4, 0.72, 0.25 }, { 0.42, 6.36, 0.98, 0.15 }, { 0.48, 6.52, 1.24, 0 } },
		},
	}
	local function root(q) -- start it inside the shell, so it grows out of his hair and is not stuck on it
		local a = q[1]
		a[1], a[2], a[3], a[4] = a[1] * 0.55, a[2] + (mid.Y - a[2]) * 0.3, a[3] * 0.55, a[4] * 1.1
		return q
	end
	for L, set in LOCKS do
		for i, q in set do
			if i > 1 then root(q) end
			if L == "L" then for _, c in q do c[1] = -c[1] end end
			add(head, H.lock(q, 0.5, mid), HAIR)
		end
	end
	for _, q in { { { -0.02, 6.74, 0.44, 0.27 }, { -0.04, 6.7, 0.8, 0.24 }, { -0.06, 6.76, 1.06, 0.13 }, { -0.1, 7.0, 1.28, 0 } }, { { -0.06, 6.26, 0.38, 0.23 }, { -0.1, 6.0, 0.62, 0.19 }, { -0.12, 5.86, 0.82, 0.11 }, { -0.18, 5.84, 1.02, 0 } } } do
		add(head, H.lock(root(q), 0.5, mid), HAIR)
	end

	------------------------------------------------ the cap: six panels, a band, a long flat peak
	local cap = group("cap", CF(0, 7.0, 0), "head")
	local CY, CZ = 6.9, -0.015
	local function crown(a, t, out) -- a from the front, t from the band (0) up to the button (1)
		local w = H.keyed({ { 0, 0.665 }, { 0.18, 0.685 }, { 0.42, 0.665 }, { 0.62, 0.59 }, { 0.78, 0.47 }, { 0.9, 0.31 }, { 0.97, 0.15 }, { 1, 0 } }, t) + out
		local y = CY + H.keyed({ { 0, 0 }, { 0.18, 0.18 }, { 0.42, 0.43 }, { 0.62, 0.62 }, { 0.78, 0.745 }, { 0.9, 0.82 }, { 0.97, 0.85 }, { 1, 0.86 } }, t) + out * t
		local seam = math.abs((math.deg(a) / 60) % 1 - 0.5) * 2 -- 0 on a panel's middle, 1 on a seam
		w += (0.018 * (1 - seam ^ 3) - 0.004) * math.min(1, t * 4)
		local k = H.boxy(a, 2.35)
		local tilt = 0.1 * math.cos(a) * (1 - t) -- the band sits higher at the front
		return V(math.sin(a) * w * k, y + tilt, CZ - math.cos(a) * w * k * 1.03)
	end
	local rings = {}
	for i = 0, 11 do
		local t = i / 11
		if i == 11 then rings[i + 1] = { cf = CF(crown(0, 1, 0)), rx = 0, ry = 0 } break end
		local pts = {}
		for j = 0, 35 do pts[j + 1] = crown(j / 36 * TAU, t, 0) end
		rings[i + 1] = { cf = CF(0, CY + 0.86 * t * 0.8, CZ), pts = pts }
	end
	add(cap, Sculpt.shape():loft(rings, 36):paint(function(c)
		local a = math.abs(math.deg(math.atan2(c.X, -(c.Z - CZ))))
		return a < 60 and GREY or DARK
	end), { color = GREY, ink = 0.03, inkColor = INK, crease = 50 })
	local function onCap(x, y, out) return crown(math.rad(x), y, out) end
	for _, a in { 0, 60, 120, 180, 240, 300 } do add(cap, H.stroke(onCap, { { a, 0.13 }, { a, 0.4 }, { a, 0.7 }, { a, 0.96 } }, (a == 60 or a == 300) and 0.013 or 0.008, true), (a == 60 or a == 300) and LINE or flat("2E2E30")) end
	do -- the band
		local pts = {}
		for i = 0, 40 do pts[i + 1] = { i * 9, 0.13 } end
		local p, r = {}, {}
		for i, q in pts do p[i], r[i] = onCap(q[1], q[2], 0.004), 0.009 end
		add(cap, Sculpt.shape():tube(p, r, 5), flat("2E2E30"))
	end
	for _, a in { 30, -30, 90, -90 } do -- eyelets
		local p = onCap(a, 0.62, 0.004)
		local n = (p - V(0, 7.2, CZ)).Unit
		add(cap, Sculpt.shape():blob(CFrame.lookAt(p, p + n) * A(math.pi / 2, 0, 0), 0.026, 0.026, 0.014, 8), LINE)
	end
	add(cap, Sculpt.shape():blob(CF(crown(0, 1, 0)) * A(math.pi / 2, 0, 0), 0.07, 0.07, 0.034, 12), { color = DARK, ink = 0.012, inkColor = INK })
	local function bill(x, y, out) -- x across, y forward of the band: curved down at the sides, a touch down towards its edge
		return V(x, 7.01 - 0.34 * x * x - 0.1 * y - 0.08 * y * y + out, -0.44 - y)
	end
	local shape_ = { { -0.6, 0 }, { -0.625, 0.22 }, { -0.6, 0.46 }, { -0.52, 0.66 }, { -0.38, 0.81 }, { -0.2, 0.89 }, { 0, 0.915 }, { 0.2, 0.89 }, { 0.38, 0.81 }, { 0.52, 0.66 }, { 0.6, 0.46 }, { 0.625, 0.22 }, { 0.6, 0 } }
	add(cap, H.sheet(shape_, bill, { thick = 0.05, step = 2, rings = 3, centre = { 0, 0.35 } }), { color = GREY, ink = 0.026, inkColor = INK, crease = 40 })
	for _, k in { 0.9, 0.78 } do
		local pts = {}
		for i = 3, 11 do pts[i - 2] = { shape_[i][1] * k, 0.12 + (shape_[i][2] - 0.12) * k } end
		add(cap, H.stroke(function(x, y, o) return bill(x, y, o + 0.05) end, pts, 0.007, true), flat("3C3C3E"))
	end

	------------------------------------------------ arms
	for L, ctrl in ARMS do
		local s = L == "L" and -1 or 1
		local fore, p, frames, arm, r = H.limb(group, add, "arm" .. L, "fore" .. L, "torso", ctrl, 3, 14,
			{ up = V(0, 0, -1), wide = { { 0, 1 }, { 0.5, 1 }, { 0.62, 0.95 }, { 0.75, 1.02 }, { 1, 1.12 } }, deep = { { 0, 1 }, { 0.3, 1.06 }, { 0.5, 1 }, { 0.68, 1.08 }, { 1, 0.86 } }, box = { { 0, 2 }, { 0.3, 2.3 }, { 0.5, 2.05 }, { 0.75, 2.4 }, { 1, 2.6 } }, ball0 = true }, SKIN)
		-- the sleeve: wide, cut square, hanging off the shoulder with folds in it
		local sp, sr = {}, {}
		for i = 1, 15 do
			local t = (i - 1) / 14
			sp[i] = p[1]:Lerp(p[15], t) - V(0, 0.045 - 0.02 * t, 0)
			sr[i] = H.keyed({ { 0, 0.27 }, { 0.3, 0.315 }, { 0.7, 0.355 }, { 1, 0.395 } }, t)
		end
		local long = (sp[15] - sp[1]).Magnitude
		add(arm, H.sweep(sp, sr, 22, { up = V(0, 0, -1), ball0 = true, wide = { { 0, 1 }, { 1, 0.98 } }, deep = { { 0, 1 }, { 1, 0.9 } }, box = { { 0, 2 }, { 0.5, 2.3 }, { 1, 2.8 } }, folds = {
			{ s * 100, long * 0.05, s * 40, long * 0.55, 0.1, 0.04 }, { s * 60, long * 0.3, s * 20, long, 0.1, 0.045 }, { s * 120, long * 0.4, s * 150, long, 0.1, 0.045 },
			{ s * -90, long * 0.2, s * -40, long * 0.8, 0.11, 0.05 }, { s * 85, long * 0.55, s * 88, long, 0.08, -0.035 }, { 180, long * 0.3, 180, long, 0.1, 0.04 },
		} }), SHIRT)
		-- inside the sleeve: a dark mouth, so the arm comes out of something
		local d = (sp[15] - sp[14]).Unit
		add(arm, H.sweep({ sp[15] - d * 0.02, sp[15] + d * 0.006 }, { 0.335, 0.335 }, 20, { up = V(0, 0, -1), deep = 0.9, box = 2.8 }), flat("8B8E9B"))
		do -- the stitched hem
			local hem, w = {}, {}
			local cf = CFrame.lookAt(sp[14], sp[14] + d, V(0, 0, -1))
			for i = 0, 28 do
				local a = i / 28 * TAU
				local b = H.boxy(a, 2.7) * 0.398
				hem[i + 1], w[i + 1] = cf * V(math.cos(a) * b * 0.98, math.sin(a) * b * 0.9, -0.0), 0.008
			end
			add(arm, Sculpt.shape():tube(hem, w, 4), CREASE)
		end
		-- the hand
		local wrist, along = p[41], (p[41] - p[38]).Unit
		local hand = group("hand" .. L, CF(wrist), "fore" .. L)
		if L == "L" then
			-- round the sword: the grip runs across the palm, under the knuckles
			local at = wrist + along * 0.3
			local z = -BLADE
			local x = wrist - at
			x = (x - z * x:Dot(z)).Unit
			local grip = CFrame.fromMatrix(at, x, z:Cross(x), z)
			local palm = CFrame.fromMatrix(grip * V(0.33, 0.135, 0.02), -grip.ZVector, grip.YVector, grip.XVector)
			H.hand(add, hand, palm, 1, { size = 1.06, skin = lined("FFFFFF", 0.02, 40, 0.38), glove = GLOVE, spread = 0, curl = { { 58, 88, 55 }, { 60, 90, 55 }, { 62, 92, 55 }, { 64, 94, 55 } }, thumb = { 6, 62, 38 } })
			local hilt = grip * A(0, 0, math.pi / 2) -- turned in his hand, so the flat of the blade is what you see from the front
			add(hand, H.sweep({ hilt * V(0, 0, 0.74), hilt * V(0, 0, 0.71), hilt * V(0, 0, 0.62), hilt * V(0, 0, 0.6), hilt * V(0, 0, -0.38) }, { 0.06, 0.095, 0.095, 0.075, 0.075 }, 12, { up = hilt.UpVector, deep = 1.25, box = 2.4 }), GLOVE)
			for i, q in { 0.5, 0.36, 0.22, -0.18, -0.3 } do -- the white studs down the wrap
				for s2 = -1, 1, 2 do
					add(hand, Sculpt.shape():loft({ { cf = hilt * CF(s2 * 0.07, 0, q), pts = { hilt * V(s2 * 0.07, 0.05, q), hilt * V(s2 * 0.07, 0, q + 0.05), hilt * V(s2 * 0.07, -0.05, q), hilt * V(s2 * 0.07, 0, q - 0.05) } }, { cf = hilt * CF(s2 * 0.088, 0, q), rx = 0, ry = 0 } }, 4), { color = rgb("FFFFFF"), ink = 0, crease = 20, soft = 0.4 })
				end
			end
			add(hand, H.sweep({ hilt * V(0, 0, -0.375), hilt * V(0, 0, -0.385), hilt * V(0, 0, -0.43), hilt * V(0, 0, -0.44) }, { 0.235, 0.265, 0.265, 0.235 }, 20, { up = hilt.UpVector }), GLOVE)
			local steel = {}
			for i = 0, 11 do
				local t = i / 11
				local c = hilt * CF(0, 0.16 * t * t, -0.44 - 3.7 * t)
				local w = t > 0.88 and 0.115 * (1 - t) / 0.12 or 0.13 - 0.017 * t
				steel[i + 1] = t == 1 and { cf = c, rx = 0, ry = 0 } or { cf = c, pts = { c * V(0, 0.13, 0), c * V(0.03, 0.13 - w * 0.55, 0), c * V(0.022, 0.13 - w * 1.2, 0), c * V(0, 0.13 - w * 2, 0), c * V(-0.022, 0.13 - w * 1.2, 0), c * V(-0.03, 0.13 - w * 0.55, 0) } }
			end
			add(hand, Sculpt.shape():loft(steel, 6), { color = rgb("F4F6F8"), ink = 0.024, inkColor = rgb("2A2A2E"), crease = 12 })
			add(hand, H.sweep({ hilt * V(0, 0.01, -0.45), hilt * V(0, 0.01, -0.6) }, { 0.14, 0.135 }, 10, { up = hilt.UpVector, wide = 0.4, box = 3 }), { color = rgb("A9A9AF"), ink = 0.016, inkColor = INK, crease = 40 })
		else
			local palm = CFrame.lookAt(wrist, wrist + along, V(0.62, 0.1, -0.5)) -- back of the hand out and forward
			H.hand(add, hand, palm, -1, { size = 1.06, skin = lined("FFFFFF", 0.02, 40, 0.38), glove = GLOVE, spread = 5, curl = { { 28, 34, 22 }, { 34, 42, 26 }, { 40, 48, 28 }, { 46, 50, 30 } }, thumb = { 34, 26, 26 } })
		end
		-- the glove's cuff and its strap
		local q0, q1 = wrist - along * 0.13, wrist + along * 0.05
		add(hand, H.sweep({ q0, q0 + along * 0.015, q1 }, { 0.112, 0.128, 0.13 }, 14, { up = frames[41].UpVector, wide = 1.1, deep = 0.9, box = 2.6 }), GLOVE)
		add(hand, H.sweep({ q0 + along * 0.05, q0 + along * 0.1 }, { 0.137, 0.137 }, 14, { up = frames[41].UpVector, wide = 1.1, deep = 0.9, box = 2.6 }), { color = DARK, ink = 0.012, inkColor = INK, crease = 40 })
	end

	------------------------------------------------ legs
	for _, L in { "L", "R" } do
		local s = L == "L" and -1 or 1
		local ctrl = {}
		for i, q in LEGS do ctrl[i] = { q[1] * s, q[2], q[3], q[4] } end
		local function hem(v) -- cut up over the shoe in front, down at the heel
			local f = math.clamp((0.62 - v.Y) / 0.5, 0, 1)
			return f > 0 and v + V(0, math.clamp(0.13 - v.Z, -0.5, 0.5) * 0.44 * f, 0) or v
		end
		local cloth
		local shin, p, frames, thigh, rad = H.limb(group, function(g, shape, opts) add(g, shape:warp(hem), opts) end, "leg" .. L, "shin" .. L, "hips", ctrl, 3, 20, (function(o) cloth = o return o end)({
			up = V(0, 0, -1), ball0 = true, box = { { 0, 2.1 }, { 0.4, 2.2 }, { 1, 2.4 } }, deep = { { 0, 1.03 }, { 0.4, 1.08 }, { 0.7, 1 }, { 1, 1.08 } }, wide = { { 0, 1 }, { 0.4, 0.96 }, { 1, 0.96 } },
			folds = {
				{ s * -30, 0.15, s * 30, 0.6, 0.13, 0.045 }, { s * 60, 0.3, s * 10, 0.9, 0.12, 0.04 }, -- from the crotch, across the thigh
				{ 60, 1.1, -10, 1.34, 0.11, 0.05 }, { -60, 1.14, 10, 1.4, 0.11, 0.05 }, { 180, 1.2, 150, 1.5, 0.12, 0.06 }, { 180, 1.36, 210, 1.62, 0.12, 0.05 }, -- the knee
				{ 30, 1.7, 14, 3.0, 0.12, 0.05 }, { -34, 1.8, -20, 3.0, 0.12, 0.05 }, { 92, 1.6, 80, 3.0, 0.13, 0.055 }, { -92, 1.6, -80, 3.0, 0.13, 0.055 }, { 180, 1.9, 176, 3.0, 0.13, 0.05 }, -- hanging to the hem
				{ 60, 2.5, 10, 2.36, 0.1, 0.05 }, { -56, 2.42, -6, 2.6, 0.1, 0.05 }, { 130, 2.5, 176, 2.62, 0.1, 0.045 },
			} }), CLOTH)
		local on = H.skinOf(p, rad, frames, cloth)
		local function skin(x, y, o) return hem(on(x, y, o)) end
		for _, q in { -- drawn on: the outside seam, pulls at the hip, creases at the knee, the fall to the hem
			{ thigh, { { s * 90, 0.05 }, { s * 92, 0.4 } }, 0.011, true }, { shin, { { s * 92, 0.4 }, { s * 90, 0.99 } }, 0.011, true },
			{ thigh, { { s * 10, 0.05 }, { s * 34, 0.12 } }, 0.015 }, { thigh, { { s * 4, 0.1 }, { s * 26, 0.19 } }, 0.013 },
			{ shin, { { 52, 0.41 }, { 6, 0.44 } }, 0.014 }, { shin, { { -48, 0.43 }, { -8, 0.47 } }, 0.014 }, { shin, { { 214, 0.42 }, { 160, 0.46 } }, 0.015 }, { shin, { { 146, 0.45 }, { 190, 0.51 } }, 0.014 },
			{ shin, { { 26, 0.62 }, { 18, 0.8 }, { 20, 0.97 } }, 0.015 }, { shin, { { -30, 0.6 }, { -26, 0.92 } }, 0.014 }, { shin, { { 150, 0.64 }, { 146, 0.95 } }, 0.015 }, { shin, { { 206, 0.7 }, { 210, 0.96 } }, 0.013 },
		} do add(q[1], H.stroke(skin, q[2], q[3], q[4], 0.006), STITCH) end
		do -- the stitched hem
			local line = {}
			for i = 0, 24 do line[i + 1] = { i * 15, 0.975 } end
			local a, b = {}, {}
			for i, q in line do a[i], b[i] = skin(q[1], q[2], 0.006), 0.009 end
			add(shin, Sculpt.shape():tube(a, b, 4), STITCH)
		end
		local ankle = p[#p - 8]
		local foot = group("foot" .. L, CF(ankle.X, 0.42, 0.1), "shin" .. L)
		local ft = CF(ankle.X, 0, -0.04)
		local function place(shape) return shape:place(ft, 1) end
		-- upper, toe, sole: a rubber clog, higher over the foot, open at the heel but for a strap
		add(foot, place(H.loaf({ { 0.3, 0.17, 0.2, 0.07 }, { 0.2, 0.235, 0.34, 0.07 }, { -0.05, 0.255, 0.42, 0.07 }, { -0.3, 0.285, 0.36, 0.07 }, { -0.55, 0.3, 0.265, 0.07 }, { -0.78, 0.262, 0.185, 0.075 }, { -0.94, 0.17, 0.11, 0.085 }, { -1.0, 0.05, 0.04, 0.09 } }, 18, 2)):paint(function(c)
			return c.Z - ft.Z < -0.6 + 0.1 * math.abs((c.X - ft.X) / 0.3) and DARK or GREY
		end), { color = GREY, ink = 0.026, inkColor = INK, crease = 40 })
		add(foot, place(H.loaf({ { 0.35, 0.16, 0.09, 0.0, 4 }, { 0.26, 0.25, 0.095, 0, 4 }, { 0, 0.265, 0.095, 0, 4 }, { -0.3, 0.3, 0.095, 0, 4 }, { -0.56, 0.32, 0.095, 0, 4 }, { -0.8, 0.285, 0.095, 0.005, 4 }, { -0.98, 0.19, 0.09, 0.015, 4 }, { -1.05, 0.06, 0.07, 0.025, 4 } }, 14, 2)), { color = SOLE, ink = 0.022, inkColor = INK, crease = 40 })
		for side = -1, 1, 2 do
			for i = 0, 2 do -- three holes a side
				local c = ft * V(side * (0.228 + i * 0.012), 0.3 - i * 0.035, -0.24 - i * 0.125)
				add(foot, Sculpt.shape():blob(CFrame.lookAt(c, c + V(side, 0.9, 0)) * A(math.pi / 2, 0, 0), 0.036, 0.036, 0.03, 8), LINE)
			end
		end
		do -- the ridge where the toe begins
			local q, w = {}, {}
			for i = 0, 14 do
				local a = math.rad(8 + 164 * i / 14)
				local b = H.boxy(a, 2.4)
				q[i + 1], w[i + 1] = ft * V(math.cos(a) * b * 0.302, 0.07 + math.sin(a) * b * 0.25, -0.6 + 0.1 * math.abs(math.cos(a))), 0.016
			end
			add(foot, Sculpt.shape():tube(q, w, 6), LINE)
		end
	end
	-- 02871 has his head at three quarters of his trunk: smaller than it was drawn above, on longer legs
	local ON_HEAD = { head = true, cap = true, shades = true, mouthL = true, mouthR = true, grit = true, browL = true, browR = true }
	local neck, k = V(0, 5.74, -0.03), 0.92
	for _, g in groups do
		if g.name:match("^leg") or g.name:match("^shin") or g.name:match("^foot") then continue end
		local small = ON_HEAD[g.name]
		local cf = small and CF(neck * (1 - k) + V(0, 0.18, 0)) or CF(0, 0.18, 0)
		for _, q in g.shapes do q[1]:place(cf, small and k or 1) end
		g.joint = CF(cf * (g.joint.Position * (small and k or 1)))
	end
	return groups, V(2.4, 7.8, 1.6)
end

------------------------------------------------------------------ movement
--[[ HOW BRO MOVES. He never hurries and never fidgets like a person who is waiting; he is only ever still or already gone.
Standing: weight on one hip, one hand in his pocket, the sword hanging; every so often the weight changes hips, he pushes
his shades up, tugs his cap or looks at something. He looks at you, not past you. Walking: long and loose, all in the hips, the
hand still in the pocket. Running: bent over with both arms left behind him (the Strife flash). Stopping: he sinks into it. The
sword swing is as it always was; his feet now stay on the floor under it. Beaten: down on a knee, the sword stood in the ground. ]]
local GAIT = {
	walk = 7.5, run = 15, stride = { 5.6, 10.5 }, lift = { 0.3, 0.75 }, bob = { 0.06, 0.15 }, sway = { 0.13, 0.04 }, twist = { 0.2, 0.13 },
	stance = { L = { -0.7, 0.3, 0.6 }, R = { 0.6, -0.26, -0.22 } }, track = { L = { -0.27, 0.05, 0.1 }, R = { 0.27, 0.05, -0.1 } },
	slack = 0.3, step = 0.3,
}
-- How a hand is turned: where it points and which way its back faces (right), or where the blade points and the wrist lies (left).
local function rightTurn(points, back)
	local rest = CFrame.lookAt(Vector3.zero, V(-0.38, 0.5, -0.78), V(0.62, 0.1, -0.5))
	return CFrame.lookAt(Vector3.zero, points, back) * rest:Inverse()
end
local function leftTurn(blade, arm)
	return CFrame.lookAt(Vector3.zero, blade, arm) * CFrame.lookAt(Vector3.zero, BLADE, V(-0.83, -0.17, -0.51)):Inverse()
end
local POCKET, HANG = V(0.88, 3.66, -0.02), V(-1.16, 3.76, -0.1)
local INPOCKET = rightTurn(V(-0.3, -1, -0.22), V(1, -0.2, -0.45))
local SHOULDERED = leftTurn(V(-0.34, 0.42, 0.84), V(0.2, 0.8, -0.5))
local GUARD_L, GUARD_R = V(-2.58, 4.82, -0.4), V(1.02, 5.06, -0.84) -- as built: the stance of 02766

-- Moves: { seconds, { name = value } }, the names being the ones pose() starts from. hold: the last key stays until he moves.
local MOVES = {
	shades = { { 0, { R = POCKET, rq = 1, qR = INPOCKET, hdX = 0, brow = 0 } }, { 0.4, { R = V(0.62, 5.7, -1.15), eR = V(0.9, -0.5, 0), hdX = -0.12, qR = rightTurn(V(-0.35, 0.9, 0.25), V(0.3, 0.1, -1)) } },
		{ 0.62, { R = V(0.36, 6.12, -1.02), rq = 1, hdX = -0.16, shades = -0.035 } }, { 0.86, { R = V(0.36, 6.22, -1.02), hdX = 0.07, shades = 0.012, brow = 1 } },
		{ 1.15, { R = V(0.4, 6.18, -1.06), rq = 1, shades = 0, smirk = 0.8 } }, { 1.5, { R = V(0.75, 5.1, -0.9), brow = 1 } }, { 2.0, { R = POCKET, eR = V(0.6, 0, 0.8), rq = 1, qR = INPOCKET, hdX = 0, smirk = 0.8, brow = 0 } }, { 2.7, { smirk = 0 } } },
	cap = { { 0, { R = POCKET, rq = 1, qR = INPOCKET, hdX = 0, hdZ = 0 } }, { 0.45, { R = V(0.85, 5.9, -1.0), eR = V(1, -0.2, 0.1), qR = rightTurn(V(-0.3, 0.9, -0.2), V(0.6, 0, -0.8)) } },
		{ 0.7, { R = V(0.56, 6.42, -1.12), rq = 1, hdX = -0.04 } }, { 0.95, { R = V(0.52, 6.32, -1.12), hdX = -0.2, hdZ = -0.07 } }, { 1.35, { R = V(0.52, 6.32, -1.12), rq = 1, hdX = -0.2, hdZ = -0.07 } },
		{ 1.65, { R = V(0.95, 5.2, -0.9), hdX = 0, hdZ = 0 } }, { 2.1, { R = POCKET, eR = V(0.6, 0, 0.8), rq = 1, qR = INPOCKET } } },
	neck = { { 0, { hdZ = 0, chZ = 0, hdX = 0 } }, { 0.5, { hdZ = 0.3, hdX = -0.05, chZ = -0.03 } }, { 0.95, { hdZ = 0.33, hdX = 0.05 } }, { 1.4, { hdZ = -0.26, hdX = -0.1, chZ = 0.04 } }, { 1.75, { hdZ = -0.28 } }, { 2.2, { hdZ = 0, chZ = 0, hdX = 0 } } },
	-- the entrance: head down, hand on the peak; up; the sword flicks out to the side
	present = { { 0, { hdX = -0.5, hdY = 0, hdZ = 0, chX = -0.16, chY = 0.25, hipY = -0.16, R = V(0.5, 5.86, -1.2), eR = V(1, -0.3, 0.1), rq = 1, qR = rightTurn(V(-0.3, 0.9, -0.2), V(0.6, 0, -0.8)), L = V(-0.95, 3.8, 0.35), eL = V(-0.6, 0, 0.8), lf = 0.6, grit = 0, smirk = 0, brow = 0 } },
		{ 0.95, { hdX = -0.5, chX = -0.16, chY = 0.25, hipY = -0.16, R = V(0.5, 5.86, -1.2), L = V(-0.95, 3.8, 0.35), rq = 1, smirk = 0 } },
		{ 1.45, { hdX = 0.06, chX = 0.05, hipY = 0, R = V(0.62, 6.36, -1.1), smirk = 0.4 } }, { 1.6, { L = V(-0.7, 4.3, -0.85), chY = 0.42, eL = V(-0.6, -0.4, 0.5), lf = 0.4 } },
		{ 1.78, { L = V(-2.7, 5.0, -0.2), chY = -0.32, lf = 0, hipX = -0.12, rq = 1 } }, { 2.05, { L = GUARD_L, R = GUARD_R, eR = V(0.5, -0.8, 0.3), rq = 0, rf = 0, chY = -0.12, chX = -0.05, hdX = 0.02, hipX = -0.08, eL = V(-0.1, -0.5, 0.8), smirk = 1, brow = 1 } },
		{ 3.7, { L = GUARD_L, R = GUARD_R, rf = 0, chY = -0.14, smirk = 1, brow = 0.6 } } },
	-- he won: the sword goes up on his shoulder, he settles onto one hip and tips his cap at you
	victory = { { 0, { L = HANG, lq = 0, R = POCKET, rq = 1, qR = INPOCKET } }, { 0.3, { L = V(-1.5, 3.9, -0.5), chY = 0.16, chZ = -0.04 } }, { 0.62, { L = V(-1.55, 5.7, -0.95), eL = V(-0.8, -0.5, 0.2), lq = 0.6, qL = SHOULDERED, chY = -0.12 } },
		{ 0.95, { L = V(-0.86, 5.1, -0.92), lq = 1, chY = 0.08, chZ = 0.07, hipX = 0.15, hipZr = 0.08, hdZ = -0.1, hdX = 0.05 } }, { 1.12, { L = V(-0.86, 5.2, -0.92), eL = V(-0.8, -0.7, 0.2) } },
		{ 1.5, { smirk = 1, R = V(0.85, 5.7, -1.0), eR = V(1, -0.2, 0.1), qR = rightTurn(V(-0.3, 0.9, -0.2), V(0.6, 0, -0.8)) } }, { 1.75, { R = V(0.56, 6.42, -1.12), rq = 1, hdX = 0.05 } },
		{ 2.0, { R = V(0.52, 6.28, -1.14), hdX = -0.24, brow = 1 } }, { 2.35, { R = V(0.52, 6.28, -1.14), rq = 1, hdX = -0.24 } }, { 2.6, { hdX = 0.06, R = V(0.95, 5.6, -1.2) } }, { 3.0, { R = POCKET, eR = V(0.6, 0, 0.8), rq = 1, qR = INPOCKET } } },
}
MOVES.victory.hold = true
Bro.moves = { "shades", "cap", "neck", "present", "victory" }
local FIDGETS = { "shades", "neck", "cap", "shades" }

function Bro.pose(r, dt, t)
	local P, J = {}, H.joints(r)
	r.person = true
	local w = H.walk(r, dt, t, GAIT)
	local go, run, idle = w.go, w.run, 1 - w.go
	local busy = r.atkT or r.hurtT or r.dieT

	-- weight, breath and eyes
	r.shift = r.shift or { side = 1, next = t + 3 }
	if t > r.shift.next then r.shift.side, r.shift.next = -r.shift.side, t + 4.5 + math.random() * 5 end
	local hip = H.spring(r, "hip", r.shift.side * idle, dt, 14, 6.5)
	local breath = math.sin(t * 1.7 + r.seed)
	if t > (r.nextLook or 0) then -- who is nearest?
		r.nextLook, r.who = t + 0.4, nil
		local best = 45
		for _, pl in game:GetService("Players"):GetPlayers() do
			local head = pl.Character and pl.Character:FindFirstChild("Head")
			local d = head and (head.Position - r.root.Position).Magnitude
			if d and d < best then best, r.who = d, head end
		end
	end
	-- whoever he was fighting went down in front of him: he has won
	local foe = r.who and r.who.Parent and r.who.Parent:FindFirstChildOfClass("Humanoid")
	if foe and foe.Health > 0 then r.foe, r.foeT = foe, t end
	if r.foe and r.foe.Health <= 0 and t - r.foeT < 1.5 and not r.dieT then
		r.foe, r.act, r.actT, r.actW = nil, "victory", t + 0.5, 0
	end
	local gx, gy = H.glance(r, dt, t, r.lookAt or (r.who and r.who.Parent and r.who.Position), 0.5)

	local swing = w.swing
	local c = {
		hipX = 0.13 * hip + w.sway, hipY = -0.05 - 0.02 * math.abs(hip) + w.bob - 0.12 * go - 0.3 * run, hipZ = 0, hipYaw = 0.1 * idle + w.twist, hipZr = 0.06 * hip - 0.05 * w.sway, hipXr = -0.1 * run,
		chX = 0.012 * breath * idle + 0.02 * idle - 0.05 * go - 0.42 * run, chY = -0.06 * idle - w.twist * 1.7, chZ = -0.085 * hip,
		hdX = gy - 0.012 * breath + 0.36 * run, hdY = gx * (1 - 0.6 * run), hdZ = 0.05 * hip,
		R = POCKET + V(0.02 * hip, 0.012 * breath + 0.03 * math.abs(swing), 0.05 * swing), eR = V(0.6, 0, 0.8), rf = 1, rq = 1, qR = INPOCKET,
		L = HANG + V(-0.06 * go, 0.012 * breath + 0.1 * go * math.abs(swing), -0.42 * swing), eL = V(-0.55, 0, 0.8), lf = 0.45, lq = 0, qL = I,
		smirk = 0, grit = 0, brow = 0, scowl = 0.35 * run, shades = 0,
	}

	-- starting, stopping, turning: he leans where he is going, and the head gets there first
	c.chX += H.spring(r, "lean", math.clamp(w.acc.Z * 0.007, -0.22, 0.3), dt, 60, 9)
	c.chZ += H.spring(r, "bank", math.clamp(-w.acc.X * 0.005 + w.turn * run * 0.05, -0.3, 0.3), dt, 60, 9)
	c.hdY += math.clamp(w.turn * 0.11, -0.5, 0.5)
	c.chY += math.clamp(w.turn * 0.05, -0.25, 0.25)
	c.hipY += math.min(0, H.spring(r, "sink", -math.clamp(w.acc.Z * 0.005, 0, 0.3) * idle, dt, 80, 9))
	local fell = (t - w.landT) / 0.42
	if fell < 1 then -- out of a flash step: he arrives low
		local q = (1 - fell) ^ 2
		c.hipY -= 0.5 * q
		c.chX -= 0.4 * q
		c.hdX += 0.3 * q
		c.L += V(-0.5, 0.35, 0.5) * q
	end

	-- a move, laid over whatever he was doing; a fidget when he has been left alone long enough
	r.nextFidget = r.nextFidget or t + 4 + math.random() * 5
	if (w.moving or busy) and not r.act then r.nextFidget = t + 3.5 + math.random() * 4 end
	if not r.act and t > r.nextFidget then r.act, r.actT, r.actW = FIDGETS[math.random(#FIDGETS)], t, 0 end
	if r.act and MOVES[r.act] then
		local keys = MOVES[r.act]
		local v, over = H.move(keys, t - r.actT)
		local stop = busy or (w.moving and t - r.actT > 0.3) or (over and not keys.hold)
		r.actW = math.clamp((r.actW or 0) + (stop and -dt * 5 or dt * 6), 0, 1)
		if r.act == "present" and not stop then r.actW = 1 end -- he is found in it
		for n, x in v do
			if n == "hdX" or n == "hdY" or n == "hdZ" then x = x + c[n] * 0.35 end
			c[n] = type(x) == "number" and H.mix(c[n], x, r.actW) or c[n]:Lerp(x, r.actW)
		end
		if stop and r.actW <= 0 then r.act, r.nextFidget = nil, t + 7 + math.random() * 7 end
	end

	-- the sword swing, the flinch and the end are drawn as turns of the arms, over all that
	local fk, arm, side, fore = run, { L = -0.75, R = -1.5 }, { L = 0.35, R = 0.1 }, { L = 0, R = -0.9 }
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local a, z, f, l, y, q = 0, 0, 0, 0, 0, 1
		if k < W then
			local e = H.ease(k / W)
			a, z, f, l, y = 2.35 * e, 0.25 * e, 0.45 * e, 0.1 * e, 0.55 * e
			c.hipZ += 0.16 * e
		elseif k < W + 0.09 then
			local e = (k - W) / 0.09
			a, z, f, l, y = 2.35 - 2.0 * e, 0.25 + 0.75 * e, 0.45 - 0.45 * e, 0.1 - 0.38 * e, 0.55 - 1.35 * e
			c.hipZ += 0.16 - 0.5 * e
			c.hipY -= 0.28 * e
		elseif k < W + 0.6 then
			q = 1 - H.ease((k - W - 0.2) / 0.4)
			a, z, l, y = 0.35 * q, 1.0 * q, -0.28 * q, -0.8 * q
			c.hipZ -= 0.34 * q
			c.hipY -= 0.28 * q
		else
			r.atkT, q = nil, 0
		end
		q *= math.min(1, k / 0.08) -- into it from wherever his arms were
		arm.L, side.L, fore.L = H.mix(arm.L, a, q), H.mix(side.L, z, q), H.mix(0, f, q)
		arm.R, side.R, fore.R = H.mix(arm.R, -0.35, q), H.mix(0.1, 0, q), H.mix(-0.9, 0, q)
		fk = math.max(fk, q)
		c.chX, c.hipYaw, c.chY = H.mix(c.chX, l, q), H.mix(c.hipYaw, y * 0.35, q), H.mix(c.chY, y * 0.65, q)
		c.hdX, c.hdY = H.mix(c.hdX, -l * 0.7, q), H.mix(c.hdY, -y * 0.75, q) -- his eyes never leave you
		c.grit, c.scowl = q, q
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.34
		if k < 1 then
			local h = k < 0.15 and k / 0.15 or (1 - (k - 0.15) / 0.85) ^ 2
			c.hipZ += 0.3 * h
			c.chX += 0.24 * h
			c.chZ += 0.2 * h
			c.hdX -= 0.16 * h
			c.hdY += 0.3 * h
			c.grit, c.scowl = math.max(c.grit, h > 0.25 and 1 or 0), 1
		else
			r.hurtT = nil
		end
	end
	local feet = { L = w.feet.L, R = w.feet.R }
	local down = r.dieT and H.smooth((t - r.dieT) / 0.42) or 0
	if r.dieT then
		local f = H.ease((t - r.dieT - 0.4) / 0.6)
		fk *= 1 - down
		for n, x in { hipX = -0.05, hipY = -1.5, hipZ = 0.1, hipYaw = 0, hipZr = 0, hipXr = 0.06, chX = -0.2 - 0.06 * f, chY = 0, chZ = 0, hdX = -0.1 - 0.42 * f, hdY = 0, hdZ = 0, grit = 1 - f, scowl = 1, smirk = 0 } do c[n] = H.mix(c[n], x, down) end
		c.R, c.eR, c.rf = c.R:Lerp(V(0.62, 3.75, -0.95), down), c.eR:Lerp(V(1, 0.2, 0.3), down), H.mix(c.rf, 1, down) -- on his knee
		local function lay(f0, at, turn, pitch)
			local lift = 0.35 * math.sin(math.pi * down)
			return { at = f0.at:Lerp(at, down) + V(0, lift, 0), turn = H.mix(f0.turn, turn, down), pitch = H.mix(f0.pitch, pitch, down) }
		end
		feet = { R = lay(w.feet.R, V(0.55, 0, -0.75), -0.15, 0), L = lay(w.feet.L, V(-0.5, 0.05, 1.05), 0.05, -1.15) }
	end

	-- lay it on the bones
	local body = CF(c.hipX, c.hipY, c.hipZ) * A(0, c.hipYaw, 0)
	P.hips = A(c.hipXr, 0, c.hipZr)
	P.torso = A(c.chX - c.hipXr, c.chY, c.chZ - c.hipZr)
	P.head = A(c.hdX, math.clamp(c.hdY - c.chY - c.hipYaw, -1.2, 1.2), c.hdZ)
	H.legs(r, P, body, feet, 0.42, 0.6, { L = 0.12, R = -0.12 })
	local chest = body * CF(J.hips.at) * P.hips * CF(-J.hips.at) * CF(J.torso.at) * P.torso * CF(-J.torso.at)
	for _, L in { "L", "R" } do
		local q1, q2, q3 = H.arm(r, L, c[L], c["e" .. L])
		q3 = I:Lerp(q2, L == "L" and c.lf or c.rf):Lerp(L == "L" and c.qL or c.qR, L == "L" and c.lq or c.rq)
		if L == "R" and c.rf < 1 and c.rq == 0 and r.act == "present" then q3 = q2 end
		local s1 = A(arm[L], 0, side[L])
		local s2 = s1 * A(fore[L], 0, 0)
		if down > 0 and L == "L" then -- both hands' weight on a sword stood in the floor
			local at = chest:Inverse() * V(-0.62, 3.98, -1.0)
			local d1, d2 = H.arm(r, "L", at, V(-0.9, -0.5, 0.1))
			local d3 = chest.Rotation:Inverse() * leftTurn(V(0.02, -1, 0.02), V(0.15, 0, -1))
			q1, q2, q3 = q1:Lerp(d1, down), q2:Lerp(d2, down), q3:Lerp(d3, down)
		end
		q1, q2, q3 = q1:Lerp(s1, fk), q2:Lerp(s2, fk), q3:Lerp(s2, fk)
		if L == "L" and down == 0 then -- the blade is longer than his arm is high: tip it up before it goes into the floor
			local hand = chest * (J.armL.at + q1 * (J.foreL.at - J.armL.at) + q2 * (J.handL.at - J.foreL.at))
			local d = chest.Rotation * q3 * BLADE
			local need = math.clamp((0.12 - hand.Y) / 4.45, -1, 0.5)
			if d.Y < need then
				local axis = V(d.X - 0.06, 0, d.Z - 0.1):Cross(V(0, 1, 0)).Unit
				q3 = chest.Rotation:Inverse() * CFrame.fromAxisAngle(axis, math.asin(need) - math.asin(math.max(d.Y, -1))) * chest.Rotation * q3
			end
		end
		H.setArm(P, L, q1, q2, q3)
	end

	-- the face: teeth slide out of his head when they are wanted, a corner lifts, the brows talk
	local grit = c.grit > 0.5
	P.grit = CF(0, 0, grit and 0 or 0.4)
	P.mouthR = CF(0, 0, grit and 0.3 or 0) * A(0, 0, 0.42 * c.smirk)
	P.mouthL = CF(0, 0, grit and 0.3 or 0) * A(0, 0, -0.04 * c.smirk)
	P.browR = CF(0, 0.085 * c.brow - 0.01 * c.scowl, 0) * A(0, 0, 0.14 * c.brow + 0.16 * c.scowl)
	P.browL = CF(0, -0.012 * c.scowl, 0) * A(0, 0, -0.16 * c.scowl)
	P.shades = CF(0, c.shades, 0)
	return body, P
end

return Bro
