--[[ BRO, second attempt: the one in the game since the owner approved him, 2026-12-22. (client/HumanBro is the first, not used.)

WHAT WAS WRONG, measured against act5act2 02766 (full length), 02871 (head on), 02883 (the shades) and the approved models:
  The original was better at: a blank face, solid black triangles for shades, a dark cap against white, legs planted wide with
  the sword out: one big readable shape. It was worse at: tubes for clothes, cones for hair.
  The rebuild was better at: real hands, cut cloth, planted feet. It was worse at: a nose, a mouth and brows he never has;
  sunglasses out of a shop; a narrow trunk under a big head; petals of hair; a light trick that ironed every fold flat; a slouch.
THE DIRECTION: fewer, bigger, better shapes.
  1 Face: a clean shield of a jaw and nothing on it. His shades, his cap and how he holds his head are the expression.
  2 Shades: two sharp black triangles meeting at a point, wider than his head, with the slanted light of 02883 in them.
  3 Body as measured, in heads (one head = top of the cap to the chin):
                       02766   02871   built
      chest across      .62     .70     .86
      belt across       .62     .77     .76
      thigh across      .31     .32     .38
      hem across        .54      -      .55
      sleeve's mouth    .31      -      .35
      cap across        .65     .61     .68
      chin to belt      .50    1.30    1.14   (he is bent over in 02766)
    So: a straight box of a trunk, no taper; no bare neck, the chin sits on the collar; legs one width to the knee, then the flare.
  4 Hair: short. In 02766, 02763, 02880 and 02893 it is one neat mass under the cap, stopping at the jaw, with two small points a
    tenth of a head long at the back corner. (02871 alone draws long spikes. The owner turned those down.)
  5 The shirt is cut, not painted: a thick collar, square sleeves with a turned hem, cloth pulled from the armpits and bunched on the belt.
  6 Light: real light on everything, as on Jack and the King. Whites step from skin to cloth; blacks get the house's grey line.
  7 Stance: planted wide, blade out to one side, elbow out at the other: a triangle either side of him that you see through. ]]

local Sculpt = require(script.Parent.Sculpt)
local H = require(script.Parent.Human)

local Bro = { looks = { {} } }
local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local I = CFrame.identity
local function rgb(h) return Color3.fromHex(h) end
local INK = rgb("0A0A0C")
local LIGHT, DARK, SOLE = rgb("6C6B69"), rgb("4A4A4D"), rgb("29292C") -- the two greys of his cap and shoes (02766)
local BLADE = V(-0.5, -0.72, -0.46).Unit -- which way the sword points at rest

local function lined(hex, ink, crease, soft) return { color = rgb(hex), ink = ink or 0.038, inkColor = INK, crease = crease or 38, soft = soft or 0.1 } end
local SKIN = lined("FFFDFA", 0.036, 60, 0.22)
local SHIRT = lined("DDDFE6", 0.04, 44, 0.06)
local HAIR = lined("FFFFFF", 0.03, 34, 0.1)
local CLOTH = { color = rgb("19191D"), ink = 0.034, inkColor = rgb("4A4A52"), crease = 55 }
local GLOVE = { color = rgb("121215"), ink = 0.022, inkColor = rgb("4A4A52"), crease = 45 }
local function flat(hex) return { color = rgb(hex), ink = 0 } end

------------------------------------------------------------------ sections: { y, half width, front, back, squareness }
local function sect(list)
	local rows = {}
	for i, q in list do
		local pts, mid, deep = {}, (q[4] - q[3]) / 2, (q[4] + q[3]) / 2
		for j = 0, 8 do
			local a = j / 8 * math.pi
			local b = H.boxy(a, q[5])
			pts[j + 1] = { j % 8 == 0 and 0 or math.sin(a) * b * q[2], mid - math.cos(a) * b * deep }
		end
		rows[i] = { q[1], pts }
	end
	return rows
end
local TRUNK = sect({ { 4.12, 0.6, 0.38, 0.38, 2.4 }, { 4.27, 0.67, 0.43, 0.42, 2.6 }, { 4.6, 0.675, 0.43, 0.42, 2.7 }, { 5.0, 0.7, 0.45, 0.43, 2.7 }, { 5.4, 0.745, 0.46, 0.45, 2.7 },
	{ 5.66, 0.765, 0.41, 0.44, 2.5 }, { 5.84, 0.67, 0.34, 0.4, 2.3 }, { 6.01, 0.45, 0.28, 0.34, 2.1 }, { 6.14, 0.3, 0.23, 0.28, 2 } })
local HEAD = sect({ { 6.18, 0.075, 0.5, -0.26, 2 }, { 6.23, 0.15, 0.6, -0.1, 2.1 }, { 6.37, 0.255, 0.63, 0.08, 2.05 }, { 6.56, 0.365, 0.62, 0.26, 2 }, { 6.75, 0.455, 0.6, 0.38, 2 },
	{ 6.95, 0.5, 0.585, 0.44, 2 }, { 7.15, 0.5, 0.56, 0.45, 2 }, { 7.4, 0.42, 0.46, 0.4, 2 } })
local SEAT = sect({ { 3.36, 0.3, 0.14, 0.17, 2 }, { 3.5, 0.6, 0.32, 0.35, 2.2 }, { 3.7, 0.69, 0.39, 0.44, 2.4 }, { 3.9, 0.66, 0.4, 0.42, 2.4 }, { 4.14, 0.61, 0.39, 0.39, 2.4 } })

local ARMS = {
	L = { { -0.75, 5.6, 0.02, 0.18 }, { -1.3, 5.42, 0.1, 0.195 }, { -1.87, 5.225, 0.13, 0.16 }, { -2.19, 5.15, -0.07, 0.182 }, { -2.86, 5.005, -0.49, 0.112 } },
	R = { { 0.75, 5.6, 0.02, 0.18 }, { 1.1, 5.13, -0.02, 0.195 }, { 1.457, 4.66, -0.08, 0.16 }, { 1.31, 4.85, -0.38, 0.182 }, { 1.01, 5.25, -1.005, 0.112 } },
}
local LEGS = { { 0.33, 3.72, 0.02, 0.35 }, { 0.41, 2.95, -0.03, 0.325 }, { 0.47, 2.05, -0.04, 0.31 }, { 0.52, 1.3, 0, 0.335 }, { 0.57, 0.66, 0.08, 0.4 }, { 0.59, 0.12, 0.13, 0.49 } }
Bro.LEGS, Bro.ARMS = LEGS, ARMS

local PULL = { -- the big pulls in the cloth: from the armpits towards the belt
	{ 76, 5.2, 14, 4.56, 0.24, 0.04 }, { -76, 5.2, -14, 4.6, 0.24, 0.04 }, { 116, 5.2, 172, 4.6, 0.26, 0.04 }, { -116, 5.2, -164, 4.66, 0.26, 0.04 },
}

------------------------------------------------------------------ parts
function Bro.parts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local MATTE = Enum.Material.Rubber -- cloth: smooth plastic's highlight made his trousers look wet

	------------------------------------------------ seat and belt
	local hips = group("hips", CF(0, 3.72, 0))
	add(hips, H.hull(SEAT, 4, 3, { folds = { { 46, 3.72, 6, 3.5, 0.13, 0.045 }, { -46, 3.72, -6, 3.5, 0.13, 0.045 }, { 140, 3.6, 180, 3.74, 0.14, 0.04 }, { -140, 3.6, -180, 3.74, 0.14, 0.04 } } }), CLOTH)
	local band = {}
	for i, q in { { 3.93, 0.03 }, { 3.945, 0.075 }, { 4.165, 0.075 }, { 4.18, 0.03 } } do
		local pts = {}
		for j, p in SEAT[5][2] do local v = V(p[1], 0, p[2]) v += v.Unit * q[2] pts[j] = { v.X, v.Z } end
		band[i] = { q[1], pts }
	end
	local waist = group("belt", CF(0, 4.05, 0), "hips") -- by itself, so that the buckle isn't cloth
	add(waist, H.hull(band, 1, 3), { color = DARK, ink = 0.028, inkColor = INK, crease = 40 })
	local belt = H.on(H.surface(band))
	add(waist, H.sheet({ { 0.22, 4.15 }, { 0.22, 3.965 }, { -0.22, 3.965 }, { -0.22, 4.15 } }, belt, { thick = 0.075, step = 4 }), lined("FFFFFF", 0.026, 40)) -- a plain white plate

	hips.mat = MATTE

	------------------------------------------------ the shirt
	local torso = group("torso", CF(0, 4.05, 0), "hips")
	add(torso, H.hull(TRUNK, 4, 5, { folds = PULL }):warp(function(p)
		if p.Y < 4.13 or p.Y > 5.1 then return p end
		local a = math.atan2(p.X, -p.Z)
		local k = math.clamp((p.Y - 4.13) / 0.12, 0, 1) * math.clamp(1 - (p.Y - 4.26) / 0.5, 0, 1) ^ 1.4 -- bunched where it meets the belt, gone by the ribs
		local w = math.cos(a * 8 + 0.9 * math.sin(2 * a + 1))
		return p + V(p.X, 0, p.Z).Unit * (0.02 * k * w)
	end), SHIRT)
	do -- the collar: a T-shirt's band lying round the neck, dipping in front
		local p, r = {}, {}
		for i = 0, 32 do
			local a = (i / 32 + 0.5) * TAU -- its join is at the back
			p[i + 1], r[i + 1] = V(math.sin(a) * 0.292, 6.14 - 0.05 * math.cos(a), 0.035 - math.cos(a) * 0.26), 0.046
		end
		add(torso, H.sweep(p, r, 8, { up = V(0, 1, 0), wide = 0.72, deep = 1.15, box = 3 }), lined("CDD0DA", 0.028, 45))
	end
	add(torso, H.hull(sect({ { 5.98, 0.27, 0.22, 0.26, 2 }, { 6.18, 0.25, 0.22, 0.24, 2 }, { 6.34, 0.24, 0.25, 0.22, 2 }, { 6.6, 0.24, 0.32, 0.2, 2 } }), 3, 3), lined("FFFDFA", 0.02, 60, 0.22)) -- fills the collar

	------------------------------------------------ head: nothing on it
	local head = group("head", CF(0, 6.3, -0.04), "torso")
	add(head, H.hull(HEAD, 4, 3):warp(function(p) -- the jaw climbs from his chin to his ear
			return p + V(0, 0.42 * math.clamp(p.Z + 0.3, 0, 0.6) * math.clamp((6.8 - p.Y) / 0.55, 0, 1), 0)
		end), SKIN)

	--[[ hair: one skin from temple to temple under the cap, stopping at his jaw. Its points are pushed out of that skin, not stuck on
	it, so there is no seam from any side: two small kicks at each back corner (02766, 02893) and a hem just broken into points. ]]
	local SHELL = { { 7.12, 0.545, 0.36, 0.52 }, { 6.9, 0.57, 0.36, 0.56 }, { 6.7, 0.56, 0.34, 0.56 }, { 6.5, 0.49, 0.3, 0.5 }, { 6.3, 0.39, 0.26, 0.42 }, { 6.1, 0.3, 0.2, 0.36 } }
	local function shell(deg, y, out)
		local i = 1
		while i < #SHELL - 1 and y < SHELL[i + 1][1] do i += 1 end
		local p, q = SHELL[i], SHELL[i + 1]
		local u = math.clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
		local a = math.rad(deg)
		local w, d = H.mix(p[2], q[2], u) + out, H.mix(math.cos(a) > 0 and p[3] or p[4], math.cos(a) > 0 and q[3] or q[4], u) + out
		return V(math.sin(a) * w, y, -math.cos(a) * d)
	end
	local HEM = { { 56, 6.53 }, { 72, 6.46 }, { 92, 6.53 }, { 112, 6.41 }, { 128, 6.5 }, { 148, 6.39 }, { 164, 6.48 }, { 180, 6.37 }, { 196, 6.47 }, { 216, 6.4 }, { 232, 6.51 }, { 252, 6.42 }, { 268, 6.54 }, { 288, 6.47 }, { 304, 6.54 } }
	local KICKS = { { 128, 6.8, 0.25, 22, 0.15, 0.1 }, { 136, 6.64, 0.17, 18, 0.1, 0.05 }, { 232, 6.8, 0.27, 22, 0.15, 0.07 }, { 224, 6.64, 0.16, 18, 0.1, 0.03 } } -- where, how far out, how broad, how tall, how much it lifts
	local function hem(deg)
		for i = 2, #HEM do
			local p, q = HEM[i - 1], HEM[i]
			if deg <= q[1] then return H.mix(p[2], q[2], (deg - p[1]) / (q[1] - p[1])) end
		end
		return HEM[#HEM][2]
	end
	local function skin(deg, y, low)
		local out = 0.05 * math.min(1, (y - low) / 0.07 + 0.2)
		for i = 3, #HEM - 1, 2 do out -= 0.035 * math.max(0, 1 - math.abs(deg - HEM[i][1]) / 7) * math.clamp((7 - y) / 0.4, 0, 1) end -- a parting over each notch
		local p, lift = shell(deg, y, out), 0
		local far = 0
		for _, q in KICKS do
			local k = math.max(0, 1 - math.sqrt(((deg - q[1]) / q[4]) ^ 2 + ((y - q[2]) / q[5]) ^ 2)) ^ 1.25
			far, lift = far + q[3] * k, lift + q[6] * k
		end
		return p + V(p.X, 0, p.Z).Unit * far + V(0, lift, 0)
	end
	local slices = {}
	for deg = 56, 304, 4 do
		local low, pts, core = hem(deg), {}, Vector3.zero
		for i = 0, 11 do table.insert(pts, skin(deg, 7.04 - 0.04 * i, low)) end -- down to 6.6: the kicks' tips are on this grid
		for i = 1, 3 do table.insert(pts, skin(deg, H.mix(6.6, low, i / 3), low)) end
		for i = 0, 2 do table.insert(pts, shell(deg, H.mix(low + 0.03, 7.04, i / 2), -0.24 + 0.07 * i)) end -- in to his jaw, so that you never see behind it
		for _, y in { 7.04, 6.8, low } do core += shell(deg, y, -0.03) / 3 end
		table.insert(slices, { cf = CF(core), pts = pts })
	end
	add(head, Sculpt.shape():loft(slices, 18), HAIR)
	------------------------------------------------ the shades: two black triangles, point to point
	local shades = group("shades", CF(0, 6.76, -0.6), "head")
	local function wrap(x, y, out) return V(x, y, -0.7 + 0.36 * x * x - out) end
	for s = -1, 1, 2 do
		local lens = { { s * -0.01, 6.785 }, { s * 0.74, 6.99 }, { s * 0.36, 6.53 }, { s * -0.01, 6.735 } }
		add(shades, H.sheet(lens, wrap, { thick = 0.05, step = 5, rings = 3, centre = { s * 0.36, 6.76 } }), { color = rgb("060607"), ink = 0.007, inkColor = rgb("3A3A42"), crease = 30 })
		local function top(x) return H.mix(6.785, 6.99, x / 0.74) - 0.03 end
		local function bottom(x) return (x < 0.36 and H.mix(6.735, 6.53, x / 0.36) or H.mix(6.53, 6.99, (x - 0.36) / 0.38)) + 0.04 end
		for _, g in { { 0.2, 0.1 }, { 0.36, 0.045 } } do -- the light in them, leaning the same way in both
			local lean = s * 0.08
			local x0, x1 = g[1], g[1] + g[2]
			add(shades, H.sheet({ { s * (x0 + lean), top(x0 + lean) }, { s * (x1 + lean), top(x1 + lean) }, { s * (x1 - lean), bottom(x1 - lean) }, { s * (x0 - lean), bottom(x0 - lean) } },
				function(x, y, o) return wrap(x, y, o + 0.051) end, { thick = 0.006, step = 3, rings = 1 }), flat("34343C"))
		end
		add(shades, H.sweep({ V(s * 0.66, 6.95, -0.5), V(s * 0.545, 6.93, -0.27), V(s * 0.47, 6.9, 0) }, { 0.03, 0.035, 0.03 }, 6, { up = V(0, 1, 0), wide = 0.5, box = 4 }), flat("060607"))
	end

	------------------------------------------------ the cap: a high square crown, a long peak pulled down
	local cap = group("cap", CF(0, 7.1, 0), "head")
	cap.mat = MATTE
	local CY, CZ = 7.02, -0.03
	local function crown(a, t, out) -- a from the front, t from the band (0) to the button (1)
		local f = t * math.pi / 2
		local w, y = 0.605 * math.cos(f) ^ 0.62 + out, 0.93 * math.sin(f) ^ 0.96
		local k = H.boxy(a, 2.3)
		local front = math.max(0, math.cos(a)) ^ 2
		y += 0.2 * math.max(0, math.cos(a)) * (1 - t) ^ 1.5 -- the band climbs to the peak
		w += 0.02 * front * math.sin(f * 2) -- a stiff front panel
		return V(math.sin(a) * w * k, CY + y + out * t, CZ - math.cos(a) * w * k * 1.04)
	end
	local PANEL = math.rad(48)
	local function panelled(a, t) -- the front panel stands a cloth's thickness proud of the rest
		local d = math.abs(a > math.pi and a - TAU or a)
		return d < PANEL and 0.022 * math.min(1, (1 - t) * 6) or 0
	end
	local rings, N = {}, 13
	for i = 0, N do
		local t = i / N
		if i == N then rings[i + 1] = { cf = CF(crown(0, 1, 0)), rx = 0, ry = 0 } break end
		local pts = {}
		for j = 0, 59 do local a = j / 60 * TAU pts[j + 1] = crown(a, t, panelled(a, t)) end
		rings[i + 1] = { cf = CF(0, CY + 0.7 * t, CZ), pts = pts }
	end
	add(cap, Sculpt.shape():loft(rings, 60):paint(function(c) return math.abs(math.atan2(c.X, -(c.Z - CZ))) < PANEL and LIGHT or DARK end), { color = LIGHT, ink = 0.034, inkColor = INK, crease = 32 })
	add(cap, Sculpt.shape():blob(CF(crown(0, 1, 0)) * A(math.pi / 2, 0, 0), 0.075, 0.075, 0.035, 12), { color = DARK, ink = 0.014, inkColor = INK })
	local function bill(x, y, out) return V(x, 7.255 - 0.52 * x * x - 0.2 * y - 0.16 * y * y + out, CZ - 0.545 * math.sqrt(math.max(0, 1 - (x / 0.655) ^ 2)) - y) end
	add(cap, H.sheet({ { -0.545, -0.06 }, { -0.565, 0.2 }, { -0.52, 0.42 }, { -0.41, 0.59 }, { -0.23, 0.68 }, { 0, 0.7 }, { 0.23, 0.68 }, { 0.41, 0.59 }, { 0.52, 0.42 }, { 0.565, 0.2 }, { 0.545, -0.06 } }, bill,
		{ thick = 0.055, step = 3, rings = 4, centre = { 0, 0.25 } }), { color = LIGHT, ink = 0.03, inkColor = INK, crease = 40 })

	------------------------------------------------ arms
	for L, ctrl in ARMS do
		local s = L == "L" and -1 or 1
		local _, p, frames, arm = H.limb(group, add, "arm" .. L, "fore" .. L, "torso", ctrl, 3, 14,
			{ up = V(0, 0, -1), wide = { { 0, 1 }, { 0.62, 0.95 }, { 0.75, 1.04 }, { 1, 1.12 } }, deep = { { 0, 1 }, { 0.3, 1.06 }, { 0.5, 1 }, { 0.68, 1.1 }, { 1, 0.86 } }, box = { { 0, 2 }, { 0.3, 2.3 }, { 0.5, 2.05 }, { 0.75, 2.4 }, { 1, 2.6 } }, ball0 = true }, SKIN)
		-- the sleeve: square and stiff, wider at its mouth, a turned hem as thick as a finger
		local sp, sr, n = {}, {}, 17
		for i = 1, n do
			local t = (i - 1) / (n - 1)
			sp[i] = p[1]:Lerp(p[15], t) - V(0, 0.02, 0)
			sr[i] = H.keyed({ { 0, 0.225 }, { 0.3, 0.25 }, { 0.8, 0.282 }, { 0.83, 0.284 }, { 0.85, 0.31 }, { 1, 0.314 } }, t)
		end
		local long = (sp[n] - sp[1]).Magnitude
		add(arm, H.sweep(sp, sr, 26, { up = V(0, 0, -1), ball0 = true, deep = { { 0, 1 }, { 1, 0.92 } }, box = { { 0, 2.1 }, { 0.5, 2.6 }, { 1, 3 } }, folds = {
			{ s * 100, long * 0.05, s * 36, long * 0.6, 0.14, 0.035 }, { s * 118, long * 0.35, s * 160, long * 0.78, 0.13, 0.032 }, { s * -80, long * 0.1, s * -34, long * 0.72, 0.14, 0.035 },
		} }), SHIRT)
		local d = (sp[n] - sp[n - 1]).Unit
		add(arm, H.sweep({ sp[n] - d * 0.02, sp[n] + d * 0.006 }, { 0.262, 0.262 }, 24, { up = V(0, 0, -1), deep = 0.92, box = 3 }), flat("767988")) -- the dark of its mouth
		-- the hand
		local wrist, along = p[41], (p[41] - p[38]).Unit
		local hand = group("hand" .. L, CF(wrist), "fore" .. L)
		local own = lined("FFFDFA", 0.022, 45, 0.2)
		if L == "L" then
			local at = wrist + along * 0.33
			local z = -BLADE
			local x = wrist - at
			x = (x - z * x:Dot(z)).Unit
			local grip = CFrame.fromMatrix(at, x, z:Cross(x), z)
			H.hand(add, hand, CFrame.fromMatrix(grip * V(0.36, 0.148, 0.02), -grip.ZVector, grip.YVector, grip.XVector), 1, { size = 1.2, skin = own, glove = GLOVE, spread = 0, curl = { { 58, 88, 55 }, { 60, 90, 55 }, { 62, 92, 55 }, { 64, 94, 55 } }, thumb = { 6, 62, 38 } })
			local hilt = grip * A(0, 0, math.pi / 2)
			add(hand, H.sweep({ hilt * V(0, 0, 0.8), hilt * V(0, 0, 0.77), hilt * V(0, 0, 0.68), hilt * V(0, 0, 0.66), hilt * V(0, 0, -0.4) }, { 0.06, 0.105, 0.105, 0.085, 0.085 }, 12, { up = hilt.UpVector, deep = 1.25, box = 2.4 }), GLOVE)
			for _, q in { 0.55, 0.36, -0.28 } do -- white studs down the wrap
				for s2 = -1, 1, 2 do
					add(hand, Sculpt.shape():loft({ { cf = hilt * CF(s2 * 0.08, 0, q), pts = { hilt * V(s2 * 0.08, 0.065, q), hilt * V(s2 * 0.08, 0, q + 0.065), hilt * V(s2 * 0.08, -0.065, q), hilt * V(s2 * 0.08, 0, q - 0.065) } }, { cf = hilt * CF(s2 * 0.1, 0, q), rx = 0, ry = 0 } }, 4), { color = rgb("FFFFFF"), ink = 0, crease = 20 })
				end
			end
			add(hand, H.sweep({ hilt * V(0, 0, -0.4), hilt * V(0, 0, -0.41), hilt * V(0, 0, -0.46), hilt * V(0, 0, -0.47) }, { 0.25, 0.285, 0.285, 0.25 }, 20, { up = hilt.UpVector }), GLOVE)
			local steel = {}
			for i = 0, 11 do
				local t = i / 11
				local c = hilt * CF(0, 0.2 * t * t, -0.47 - 3.75 * t)
				local w = t > 0.88 and 0.135 * (1 - t) / 0.12 or 0.15 - 0.018 * t
				steel[i + 1] = t == 1 and { cf = c, rx = 0, ry = 0 } or { cf = c, pts = { c * V(0, 0.15, 0), c * V(0.036, 0.15 - w * 0.55, 0), c * V(0.026, 0.15 - w * 1.2, 0), c * V(0, 0.15 - w * 2, 0), c * V(-0.026, 0.15 - w * 1.2, 0), c * V(-0.036, 0.15 - w * 0.55, 0) } }
			end
			add(hand, Sculpt.shape():loft(steel, 6), { color = rgb("F2F5F9"), ink = 0.028, inkColor = rgb("1C1C20"), crease = 12 })
		else
			H.hand(add, hand, CFrame.lookAt(wrist, wrist + along, V(0.62, 0.1, -0.5)), -1, { size = 1.2, skin = own, glove = GLOVE, spread = 5, curl = { { 30, 38, 24 }, { 36, 44, 28 }, { 42, 50, 30 }, { 48, 52, 32 } }, thumb = { 34, 26, 26 } })
		end
		local q0, q1 = wrist - along * 0.15, wrist + along * 0.06
		add(hand, H.sweep({ q0, q0 + along * 0.015, q1 }, { 0.135, 0.156, 0.155 }, 14, { up = frames[41].UpVector, wide = 1.1, deep = 0.9, box = 2.6 }), GLOVE)
	end

	------------------------------------------------ legs
	for _, L in { "L", "R" } do
		local s = L == "L" and -1 or 1
		local ctrl = {}
		for i, q in LEGS do ctrl[i] = { q[1] * s, q[2], q[3], q[4] } end
		local function hem(v) -- cut up over the shoe in front, down at the heel
			local f = math.clamp((0.62 - v.Y) / 0.5, 0, 1)
			return f > 0 and v + V(0, math.clamp(0.13 - v.Z, -0.55, 0.55) * 0.42 * f, 0) or v
		end
		local _, p = H.limb(group, function(g, shape, opts) g.mat = MATTE add(g, shape:warp(hem), opts) end, "leg" .. L, "shin" .. L, "hips", ctrl, 3, 24, {
			up = V(0, 0, -1), ball0 = true, box = { { 0, 2.1 }, { 0.4, 2.3 }, { 1, 2.5 } }, deep = { { 0, 1.03 }, { 0.4, 1.08 }, { 0.7, 1 }, { 1, 1.06 } }, wide = { { 0, 1 }, { 0.4, 0.96 }, { 1, 0.97 } },
			folds = { -- a few big ones: across the thigh, behind and round the knee, hanging to the hem
				{ s * -44, 0.25, s * 30, 0.95, 0.18, 0.035 }, { s * 58, 1.4, s * -24, 1.68, 0.14, 0.025 }, { 180, 1.4, s * 140, 1.8, 0.16, 0.03 },
				{ s * 34, 2.1, s * 24, 3.7, 0.19, 0.06 }, { s * -36, 2.2, s * -28, 3.7, 0.18, 0.055 }, { 180, 2.2, 176, 3.7, 0.2, 0.06 },
			} }, CLOTH)
		local ankle = p[#p - 8]
		local foot = group("foot" .. L, CF(ankle.X, 0.42, 0.1), "shin" .. L)
		local ft = CF(ankle.X, 0, -0.04)
		local function place(shape) return shape:place(ft, 1) end
		-- a clog: broad and low, two greys, three holes a side
		add(foot, place(H.loaf({ { 0.34, 0.19, 0.22, 0.08 }, { 0.22, 0.265, 0.38, 0.08 }, { -0.05, 0.29, 0.46, 0.08 }, { -0.33, 0.325, 0.39, 0.08 }, { -0.62, 0.345, 0.285, 0.08 }, { -0.88, 0.3, 0.2, 0.085 }, { -1.06, 0.2, 0.12, 0.095 }, { -1.13, 0.06, 0.045, 0.1 } }, 20, 2)):paint(function(c)
			return c.Z - ft.Z < -0.64 + 0.12 * math.abs((c.X - ft.X) / 0.34) and DARK or LIGHT
		end), { color = LIGHT, ink = 0.03, inkColor = INK, crease = 40 })
		add(foot, place(H.loaf({ { 0.39, 0.18, 0.105, 0, 4 }, { 0.29, 0.28, 0.11, 0, 4 }, { 0, 0.3, 0.11, 0, 4 }, { -0.33, 0.34, 0.11, 0, 4 }, { -0.63, 0.365, 0.11, 0, 4 }, { -0.9, 0.325, 0.11, 0.005, 4 }, { -1.1, 0.22, 0.105, 0.015, 4 }, { -1.18, 0.07, 0.08, 0.025, 4 } }, 14, 2)), { color = SOLE, ink = 0.024, inkColor = INK, crease = 40 })
		for side = -1, 1, 2 do
			for i = 0, 2 do
				local c = ft * V(side * (0.262 + i * 0.013), 0.34 - i * 0.038, -0.27 - i * 0.14)
				add(foot, Sculpt.shape():blob(CFrame.lookAt(c, c + V(side, 0.9, 0)) * A(math.pi / 2, 0, 0), 0.042, 0.042, 0.034, 8), flat("0A0A0C"))
			end
		end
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
	stance = { L = { -1.15, 0.34, 0.62 }, R = { 1.05, -0.3, -0.34 } }, track = { L = { -0.27, 0.05, 0.1 }, R = { 0.27, 0.05, -0.1 } },
	slack = 0.34, step = 0.32,
}
-- How a hand is turned: where it points and which way its back faces (right), or where the blade points and the wrist lies (left).
local function rightTurn(points, back)
	local rest = CFrame.lookAt(Vector3.zero, V(-0.38, 0.5, -0.78), V(0.62, 0.1, -0.5))
	return CFrame.lookAt(Vector3.zero, points, back) * rest:Inverse()
end
local function leftTurn(blade, arm)
	return CFrame.lookAt(Vector3.zero, blade, arm) * CFrame.lookAt(Vector3.zero, BLADE, V(-0.83, -0.17, -0.51)):Inverse()
end
local POCKET, HANG = V(0.88, 3.72, -0.06), V(-1.62, 3.66, -0.2)
local INPOCKET = rightTurn(V(-0.3, -1, -0.22), V(1, -0.2, -0.45))
local HELD = leftTurn(V(-0.62, -0.74, -0.26), V(-0.1, -0.5, -0.86)) -- standing: the blade out to the side, clear of his leg
local SHOULDERED = leftTurn(V(-0.34, 0.42, 0.84), V(0.2, 0.8, -0.5))
local GUARD_L, GUARD_R = V(-2.79, 4.92, -0.48), V(1.02, 5.17, -1.0) -- as built: the stance of 02766

local TIP = rightTurn(V(-0.3, 0.9, -0.2), V(0.6, 0, -0.8)) -- fingers up to the peak of his cap

-- Moves: { seconds, { name = value } }, the names being the ones pose() starts from. hold: the last key stays until he moves.
local MOVES = {
	shades = { { 0, { R = POCKET, rq = 1, qR = INPOCKET, hdX = 0, brow = 0 } }, { 0.4, { R = V(0.62, 5.7, -1.15), eR = V(0.9, -0.5, 0), hdX = -0.12, qR = rightTurn(V(-0.35, 0.9, 0.25), V(0.3, 0.1, -1)) } },
		{ 0.62, { R = V(0.36, 6.12, -1.02), rq = 1, hdX = -0.16, shades = -0.035 } }, { 0.86, { R = V(0.36, 6.22, -1.02), hdX = 0.07, shades = 0.012, brow = 1 } },
		{ 1.15, { R = V(0.4, 6.18, -1.06), rq = 1, eR = V(0.9, -0.5, 0), qR = rightTurn(V(-0.35, 0.9, 0.25), V(0.3, 0.1, -1)), shades = 0, smirk = 0.8 } }, { 1.5, { R = V(0.75, 5.1, -0.9), brow = 1 } }, { 2.0, { R = POCKET, eR = V(0.6, 0, 0.8), rq = 1, qR = INPOCKET, hdX = 0, smirk = 0.8, brow = 0 } }, { 2.7, { smirk = 0 } } },
	cap = { { 0, { R = POCKET, rq = 1, qR = INPOCKET, hdX = 0, hdZ = 0 } }, { 0.45, { R = V(0.85, 5.9, -1.0), eR = V(1, -0.2, 0.1), qR = TIP } },
		{ 0.7, { R = V(0.66, 6.44, -1.06), rq = 1, hdX = -0.04 } }, { 0.95, { R = V(0.66, 6.34, -1.06), hdX = -0.2, hdZ = -0.07 } }, { 1.35, { R = V(0.66, 6.34, -1.06), rq = 1, qR = TIP, eR = V(1, -0.2, 0.1), hdX = -0.2, hdZ = -0.07 } },
		{ 1.65, { R = V(0.95, 5.2, -0.9), hdX = 0, hdZ = 0 } }, { 2.1, { R = POCKET, eR = V(0.6, 0, 0.8), rq = 1, qR = INPOCKET } } },
	neck = { { 0, { hdZ = 0, chZ = 0, hdX = 0 } }, { 0.5, { hdZ = 0.3, hdX = -0.05, chZ = -0.03 } }, { 0.95, { hdZ = 0.33, hdX = 0.05 } }, { 1.4, { hdZ = -0.26, hdX = -0.1, chZ = 0.04 } }, { 1.75, { hdZ = -0.28 } }, { 2.2, { hdZ = 0, chZ = 0, hdX = 0 } } },
	-- the entrance: head down, hand on the peak; up; the sword flicks out to the side
	present = { { 0, { hdX = -0.5, hdY = 0, hdZ = 0, chX = -0.16, chY = 0.25, hipY = -0.16, R = V(0.5, 5.86, -1.2), eR = V(1, -0.3, 0.1), rq = 1, qR = TIP, L = V(-0.95, 3.8, 0.35), eL = V(-0.6, 0, 0.8), lf = 0.6, grit = 0, smirk = 0, brow = 0 } },
		{ 0.95, { hdX = -0.5, chX = -0.16, chY = 0.25, hipY = -0.16, R = V(0.5, 5.86, -1.2), L = V(-0.95, 3.8, 0.35), rq = 1, smirk = 0 } },
		{ 1.45, { hdX = 0.06, chX = 0.05, hipY = 0, R = V(0.62, 6.36, -1.1), smirk = 0.4 } }, { 1.6, { L = V(-0.7, 4.3, -0.85), chY = 0.42, eL = V(-0.6, -0.4, 0.5), lf = 0.4 } },
		{ 1.78, { L = V(-2.7, 5.0, -0.2), chY = -0.32, lf = 0, hipX = -0.12, rq = 1 } }, { 2.05, { L = GUARD_L, R = GUARD_R, eR = V(0.5, -0.8, 0.3), rq = 0, rf = 0, chY = -0.12, chX = -0.05, hdX = 0.02, hipX = -0.08, eL = V(-0.1, -0.5, 0.8), smirk = 1, brow = 1 } },
		{ 3.7, { L = GUARD_L, R = GUARD_R, rf = 0, chY = -0.14, smirk = 1, brow = 0.6 } } },
	-- he won: the sword goes up on his shoulder, he settles onto one hip and tips his cap at you
	victory = { { 0, { L = HANG, lq = 0, R = POCKET, rq = 1, qR = INPOCKET } }, { 0.3, { L = V(-1.5, 3.9, -0.5), chY = 0.16, chZ = -0.04 } }, { 0.62, { L = V(-1.55, 5.7, -0.95), eL = V(-0.8, -0.5, 0.2), lq = 0.6, qL = SHOULDERED, chY = -0.12 } },
		{ 0.95, { L = V(-0.86, 5.1, -0.92), lq = 1, chY = 0.08, chZ = 0.07, hipX = 0.15, hipZr = 0.08, hdZ = -0.1, hdX = 0.05 } }, { 1.12, { L = V(-0.86, 5.2, -0.92), eL = V(-0.8, -0.7, 0.2) } },
		{ 1.5, { smirk = 1, R = V(1.15, 5.7, -0.95), eR = V(1, -0.7, 0.1), qR = TIP } }, { 1.75, { R = V(0.9, 6.4, -1.02), rq = 1, hdX = 0.05 } },
		{ 2.0, { R = V(0.86, 6.3, -1.06), hdX = -0.24, brow = 1 } }, { 2.35, { R = V(0.86, 6.3, -1.06), rq = 1, qR = TIP, eR = V(1, -0.7, 0.1), hdX = -0.24 } }, { 2.6, { hdX = 0.06, R = V(1.25, 5.2, -0.9) } }, { 3.0, { R = POCKET, eR = V(0.6, 0, 0.8), rq = 1, qR = INPOCKET } } },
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
		hipX = 0.13 * hip + w.sway, hipY = -0.05 - 0.07 * idle - 0.02 * math.abs(hip) + w.bob - 0.12 * go - 0.3 * run, hipZ = 0, hipYaw = 0.1 * idle + w.twist, hipZr = 0.06 * hip - 0.05 * w.sway, hipXr = -0.1 * run,
		chX = 0.012 * breath * idle + 0.02 * idle - 0.05 * go - 0.42 * run, chY = -0.06 * idle - w.twist * 1.7, chZ = -0.085 * hip,
		hdX = gy - 0.012 * breath + 0.36 * run, hdY = gx * (1 - 0.6 * run), hdZ = 0.05 * hip,
		R = POCKET + V(0.02 * hip, 0.012 * breath + 0.03 * math.abs(swing), 0.05 * swing), eR = V(1, 0.1, 0.35 + 0.4 * go), rf = 1, rq = 1, qR = INPOCKET,
		L = HANG + V(0.5 * go, 0.012 * breath + 0.1 * go * math.abs(swing), -0.42 * swing), eL = V(-0.55, 0, 0.8), lf = 0.45, lq = 0.75 * idle, qL = HELD,
		smirk = 0, grit = 0, brow = 0, scowl = 0.35 * run, shades = 0,
	}

	-- in a fight his hand is out of his pocket: the stance of 02766, for a few seconds after anyone last swung
	if r.atkT or r.hurtT then r.hotT = t end
	local hot = math.clamp(H.spring(r, "hot", r.hotT and t - r.hotT < 3.5 and 1 - run or 0, dt, 60, 13), 0, 1)
	c.L, c.eL, c.lf, c.lq = c.L:Lerp(GUARD_L, hot), c.eL:Lerp(V(-0.1, -0.5, 0.8), hot), H.mix(c.lf, 0, hot), H.mix(c.lq, 0, hot)
	c.R, c.eR, c.rf, c.rq = c.R:Lerp(GUARD_R, hot), c.eR:Lerp(V(0.5, -0.8, 0.3), hot), H.mix(c.rf, 0, hot), H.mix(c.rq, 0, hot)
	c.hipY -= 0.07 * hot * idle -- 02766: planted wide, the legs all but straight
	c.chY -= 0.12 * hot
	hip *= 1 - hot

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
			c.hipZ += 0.34 * h
			c.hipY -= 0.12 * h
			c.chX += 0.36 * h
			c.chY += 0.3 * h
			c.chZ += 0.24 * h
			c.L += V(-0.35, 0.55, 0.25) * h
			c.R += V(0.35, 0.3, -0.2) * h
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
		c.R, c.eR, c.rf = c.R:Lerp(V(0.6, 4.5, -1.2), down), c.eR:Lerp(V(1, 0.2, 0.3), down), H.mix(c.rf, 1, down) -- on his knee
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
			local at = chest:Inverse() * V(-0.42, 3.98, -1.68)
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
