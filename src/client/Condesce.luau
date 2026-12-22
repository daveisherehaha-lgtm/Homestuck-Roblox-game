--[[ THE CONDESCE, Her Imperious Condescension: empress of Alternia, then of Earth (act 5 act 2: 04060 enthroned, 04061 in profile, 04067 standing,
04068 fighting; act 6: 04870 full length, 04855 the tiara, 07977 from the front, 08079_1 hovering, 08079_3 head on). Measured off 04870 and 04067,
8.6 studs from her soles to the crown of her head: a head is a seventh of that; shoulders .23, waist .10, hips .18; legs from .55 down; horns .39
more on top; the 2x3dent 1.2 of her, a fork at each end; the hair .8 of her height across, a stud over her head and down to the floor.
Signature shapes: the hair, a grey bell bigger than she is with hooks breaking out of its edge; two long straight horns; fins for ears, three spines
each; a black figure drawn in two fuchsia seams that run off her shoulders, in at the waist and out down her legs; gold up both arms. Breaks: horns,
fins, the hooks of the hair, the free arm held off her hip, the 2x3dent planted at arm's length. Asymmetry: no two bangles alike and none matching
across, the smirk pulled up on one side, one ankle in gold, weight on one leg, every lock its own. Attitude: she has already won this.
As drawn she is black all over with nothing in her eyes but the dark: only their outline is painted.

return function(T, X): T the tools of client/Underlings, X client/Exiles, for its kit. ]]

local H = require(script.Parent.Human)

return function(T, X)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, seam, spline, link, boxy, lerpKeys, ease, spring, PAPER = T.lathe, T.skin, T.seam, T.spline, T.link, T.boxy, T.lerpKeys, T.ease, T.spring, T.PAPER
	local wire, groupsOf = X.kit.wire, X.kit.groupsOf
	local function hex(h) return Color3.fromHex(h) end
	local BLACK, FUCHSIA, GOLD, HAIR = hex("0B0B0D"), hex("B4125F"), hex("F2DC00"), hex("4C4C52")
	local C = { looks = { condesce = { {} } }, moves = { "lift", "present", "rest" }, parts = {}, pose = {} }

	local shell = { color = BLACK, ink = 0.035, inkColor = hex("5C5C66") }
	local fine = { color = BLACK, ink = 0.02, inkColor = hex("5C5C66") }
	local pink, white = { color = FUCHSIA, ink = 0, facing = PAPER }, { color = hex("FFFFFF"), ink = 0, facing = PAPER }
	local gold = { color = GOLD, ink = 0.02, inkColor = hex("5E4E00"), crease = 50 }
	local hair = { color = HAIR, ink = 0.05, inkColor = hex("121214"), crease = 48 }

	------------------------------------------------------------------ her hair, as one mass: { y, half width, front, back }
	local MASS = { { 0, 3.95, 0.8, 3.3 }, { 0.8, 4.0, 0.68, 3.0 }, { 2.4, 3.95, 0.54, 2.6 }, { 4.2, 3.7, 0.48, 2.35 }, { 5.6, 3.4, 0.46, 2.2 }, { 6.8, 3.1, 0.42, 2.1 }, { 7.6, 2.85, 0.36, 2.0 },
		{ 8.3, 2.6, 0.3, 1.9 }, { 8.8, 2.3, 0.2, 1.75 }, { 9.2, 1.92, -0.3, 1.55 }, { 9.6, 1.38, -0.26, 1.25 }, { 9.9, 0.74, -0.02, 0.9 }, { 10.04, 0.26, 0.2, 0.6 } }
	local function key(n) local q = {} for i, r in MASS do q[i] = { r[1], r[n] } end return q end
	local WIDE, FRONT, BACK = key(2), key(3), key(4)
	local STRANDS = 15
	local function groove(a, y) -- 0 down the middle of a lock, 1 in the crease between two
		return (1 - math.abs(math.sin(STRANDS * a / 2 + 1.5 * math.sin(2 * a + 0.7) + 0.9 * math.sin(3 * a + 2.1) + 0.6 * math.sin(y * 0.75 + a) + 0.35 * math.sin(y * 0.33)))) ^ 2.2
	end
	local function point(a, y) -- 0 at the tip of a lock, 1 between two, in straight lines: how a hem is cut
		return 1 - math.asin(1 - groove(a, y) ^ (1 / 2.2)) * 2 / math.pi
	end
	local function mass(a, y, k) -- a: round from the front, + towards +X
		local z0, z1 = lerpKeys(FRONT, y), lerpKeys(BACK, y)
		local e = boxy(a, 2.25) * (1 - 0.2 * groove(a, y)) * (1 + 0.035 * math.sin(3 * a + y * 0.9)) * (k or 1)
		return V(math.sin(a) * lerpKeys(WIDE, y) * e, y, (z0 + z1) / 2 - math.cos(a) * (z1 - z0) / 2 * e)
	end
	local function bell(top, low, rows, n, grow) -- the hair between a height and a hem cut into points; grow(t) thickens it on its way down
		local rings = {}
		for i = 0, rows do
			local t, pts, mid = i / rows, {}, 0
			for j = 0, n - 1 do
				local a = j / n * TAU
				local y = top + (low(a) - top) * t
				pts[j + 1] = mass(a, y, grow(t))
				mid += y / n
			end
			rings[i + 1] = { cf = CF(0, mid, (lerpKeys(FRONT, mid) + lerpKeys(BACK, mid)) / 2), pts = pts }
		end
		return Sculpt.shape():loft(rings, n)
	end
	--[[ The locks that break out of it: { group, joint's parent, { x, y, z, half width }... }, read off 04870 left to right (viewer's left is +X).
	Each is a blade with a ridge along it, rooted well inside the mass, with its own hook. ]]
	local LOCKS = {
		{ "mane", { 0.7, 9.1, 0.5, 0.6 }, { 1.25, 9.85, 0.4, 0.42 }, { 1.62, 10.3, 0.35, 0.2 }, { 1.38, 10.72, 0.3, 0 } },
		{ "mane", { 1.3, 8.6, 0.6, 0.75 }, { 2.0, 9.2, 0.5, 0.5 }, { 2.5, 9.6, 0.5, 0.24 }, { 2.42, 10.1, 0.5, 0 } },
		{ "mane", { -0.1, 9.3, 0.4, 0.5 }, { -0.6, 9.95, 0.35, 0.34 }, { -1.05, 10.2, 0.3, 0.17 }, { -1.18, 10.6, 0.28, 0 } },
		{ "mane", { -1.1, 8.8, 0.5, 0.7 }, { -1.75, 9.45, 0.45, 0.45 }, { -2.35, 9.6, 0.42, 0.22 }, { -2.62, 10.05, 0.42, 0 } },
		{ "lockA", { 1.5, 8.0, 1.15, 0.9 }, { 2.75, 7.85, 0.55, 0.68 }, { 3.6, 8.0, 0.5, 0.36 }, { 4.15, 8.75, 0.5, 0 } },
		{ "lockB", { 2.0, 7.2, 1.3, 0.95 }, { 3.05, 6.5, 0.75, 0.62 }, { 3.75, 5.75, 0.55, 0.38 }, { 4.2, 4.95, 0.5, 0 } },
		{ "lockC", { 2.3, 5.2, 1.4, 1.2 }, { 3.5, 4.05, 0.85, 0.78 }, { 4.6, 3.05, 0.7, 0.36 }, { 5.6, 2.55, 0.8, 0 } },
		{ "lockD", { 2.6, 2.5, 1.4, 0.9 }, { 3.6, 1.45, 0.95, 0.6 }, { 4.35, 0.6, 0.9, 0.3 }, { 5.0, 0.1, 0.95, 0 } },
		{ "lockE", { -1.6, 8.2, 1.15, 0.86 }, { -2.7, 8.2, 0.55, 0.64 }, { -3.4, 8.6, 0.5, 0.33 }, { -3.35, 9.35, 0.5, 0 } },
		{ "lockF", { -2.0, 6.7, 1.3, 0.8 }, { -3.05, 6.0, 0.75, 0.52 }, { -3.75, 5.45, 0.6, 0.26 }, { -4.55, 5.4, 0.55, 0 } },
		{ "lockG", { -2.3, 5.0, 1.4, 1.2 }, { -3.45, 3.75, 0.85, 0.8 }, { -4.25, 2.7, 0.7, 0.38 }, { -5.05, 2.25, 0.75, 0 } },
		{ "lockH", { -2.5, 2.5, 1.4, 1.0 }, { -3.5, 1.35, 1.0, 0.66 }, { -4.2, 0.5, 0.95, 0.3 }, { -5.1, 0.25, 1.0, 0 } },
		{ "lockI", { 1.0, 3.4, 1.9, 0.9 }, { 1.5, 1.6, 2.7, 0.7 }, { 1.9, 0.45, 3.5, 0.4 }, { 2.5, 0.12, 4.6, 0 } },
		{ "lockJ", { -0.8, 3.4, 1.9, 0.9 }, { -1.1, 1.7, 2.8, 0.72 }, { -1.0, 0.45, 3.8, 0.4 }, { -1.7, 0.12, 4.9, 0 } },
	}
	local function wedge(c, face) -- a lock with its broad side to the front (or up, for the two that trail behind her): ridged, thin at both edges
		local p, w = spline(c, 14)
		local rings = {}
		for i, q in p do
			local d = (p[math.min(i + 1, #p)] - p[math.max(i - 1, 1)]).Unit
			if w[i] < 1e-3 then rings[i] = { cf = CF(q), rx = 0, ry = 0 } continue end
						local across = d:Cross(face).Unit
			local out = across:Cross(d).Unit
			if out:Dot(face) < 0 then out = -out end
			local h = w[i]
			rings[i] = { cf = CF(q), pts = { q + across * h, q + across * h * 0.45 + out * h * 0.2, q + out * h * 0.42, q - across * h * 0.55 + out * h * 0.14, q - across * h, q - out * h * 0.3 } }
		end
		return Sculpt.shape():loft(rings, 6)
	end
	local HANGS = { lockC = "fall", lockD = "fall", lockG = "fall", lockH = "fall", lockI = "fall", lockJ = "fall" } -- the rest hang off the mane

	------------------------------------------------------------------ her head
	local FACE = T.smooth({ { 7.62, 0 }, { 7.63, 0.07 }, { 7.72, 0.2 }, { 7.9, 0.38 }, { 8.1, 0.5 }, { 8.35, 0.575 }, { 8.65, 0.605 }, { 8.9, 0.6 }, { 9.06, 0.54 }, { 9.17, 0.38 }, { 9.21, 0.16 }, { 9.215, 0 } }, 2)
	local FD, FK, FZ = 0.96, 2.2, -0.05
	local function around(deg, y, out) -- on her head, deg round from the front (+ towards +X)
		local a = math.rad(deg)
		local r = lerpKeys(FACE, y) * boxy(a, FK) + (out or 0)
		return V(math.sin(a) * r, y, -math.cos(a) * r * FD + FZ)
	end
	local function drawn(pts, w, out, even) -- a brush line round her head through { deg, y }, tapered at both ends
		local ctrl = {}
		for i, q in pts do ctrl[i] = { q[1], q[2] * 40, 0, 0 } end -- degrees and heights on one scale, for the curve
		local p, list, r = spline(ctrl, 4 * (#pts - 1)), {}, {}
		for i, q in p do
			list[i] = around(q.X, q.Y / 40, out or 0.01)
			r[i] = w * (even and 1 or 0.25 + 0.75 * math.sin(math.pi * (0.04 + 0.92 * (i - 1) / (#p - 1))))
		end
		return Sculpt.shape():tube(list, r, 5)
	end

	function C.parts.condesce()
		local groups, group, add = groupsOf()

		------------------------------------------------ body: a trunk and hips, black, one smooth line
		local TOP = T.smooth({ { 5.4, 0 }, { 5.41, 0.5 }, { 5.7, 0.47 }, { 5.95, 0.455 }, { 6.25, 0.49 }, { 6.6, 0.57 }, { 6.95, 0.64 }, { 7.2, 0.64 }, { 7.38, 0.5 }, { 7.5, 0.3 }, { 7.56, 0.18 }, { 7.565, 0 } }, 2)
		local LOW = T.smooth({ { 4.2, 0 }, { 4.21, 0.42 }, { 4.42, 0.7 }, { 4.7, 0.77 }, { 5.0, 0.73 }, { 5.3, 0.61 }, { 5.55, 0.51 }, { 5.8, 0.455 }, { 5.95, 0.44 }, { 5.955, 0 } }, 2)
		local TD, TK, LD = 0.64, 2.15, 0.66
		local function bust(x, y) return 0.12 * math.exp(-((y - 6.88) / 0.26) ^ 2) * math.exp(-((math.abs(x) - 0.27) / 0.24) ^ 2) end
		local torso = group("torso", CF(0, 5.7, 0))
		local hips = group("hips", CF(0, 5.2, 0))
		add(torso, lathe(TOP, TD, 32, 0, TK):warp(function(p) return p.Z < 0 and V(p.X, p.Y, p.Z - bust(p.X, p.Y) * math.min(1, -p.Z / 0.2)) or p end), shell)
		add(hips, lathe(LOW, LD, 32, 0, TK), shell)
		local flat, front = skin(TOP, TD, TK, 0), skin(LOW, LD, TK, 0)
		local function chest(x, y) local p = flat(x, y) return V(p.X, p.Y, p.Z - bust(x, y) * math.min(1, -p.Z / 0.2)) end
		add(torso, Sculpt.shape():tube({ V(0, 7.3, 0.05), V(0, 7.55, 0.02), V(0, 7.95, -0.02) }, { 0.23, 0.185, 0.2 }, 18), shell)
		for s = -1, 1, 2 do -- her shoulders, run up into the neck
			local p, r = spline({ { s * 0.05, 7.62, 0.05, 0.13 }, { s * 0.26, 7.46, 0.04, 0.16 }, { s * 0.52, 7.32, 0.03, 0.2 }, { s * 0.74, 7.18, 0.02, 0.2 } }, 10)
			add(torso, Sculpt.shape():tube(p, r, 16), shell)
			add(torso, wire({ V(s * 0.4, 7.3, -0.29), V(s * 0.395, 7.42, -0.19), V(s * 0.39, 7.52, -0.07), V(s * 0.385, 7.545, 0.06) }, 0.042, 6), pink)
		end
		local function run(pts, n) -- a smooth line through { x, y }
			local ctrl, out = {}, {}
			for i, q in pts do ctrl[i] = { q[1], q[2], 0, 0 } end
			for i, p in (spline(ctrl, n)) do out[i] = { p.X, p.Y } end
			return out
		end
		for s = -1, 1, 2 do
			seam(add, torso, chest, run({ { s * 0.4, 7.3 }, { s * 0.34, 7.05 }, { s * 0.29, 6.7 }, { s * 0.25, 6.3 }, { s * 0.235, 5.95 }, { s * 0.27, 5.66 } }, 20), 0.004, 0.044, pink)
			seam(add, hips, front, run({ { s * 0.245, 5.88 }, { s * 0.3, 5.6 }, { s * 0.44, 5.25 }, { s * 0.6, 4.92 }, { s * 0.7, 4.58 } }, 18), 0.004, 0.042, pink)
		end
		seam(add, torso, chest, run({ { 0.6, 6.92 }, { 0.44, 6.74 }, { 0.28, 6.66 }, { 0, 6.75 }, { -0.28, 6.66 }, { -0.44, 6.74 }, { -0.6, 6.92 } }, 30), 0.004, 0.03, pink)
		do -- the gold ring round her neck
			local pts = {}
			for i = 0, 21 do local a = i / 20 * TAU pts[i + 1] = V(math.sin(a) * 0.27, 7.52 - 0.05 * math.cos(a), 0.0 - math.cos(a) * 0.26) end
			add(torso, wire(pts, 0.052, 8), gold)
		end

		------------------------------------------------ head
		local head = group("head", CF(0, 7.7, 0), "torso")
		add(head, lathe(FACE, FD, 28, FZ, FK), shell)
		local face = H.on(skin(FACE, FD, FK, FZ))

		-- eyes: a slanted leaf in outline, drawn out past the temple, a curl over it and one at the inner corner
		for s = -1, 1, 2 do
			local function m(list) local q = {} for i, p in list do q[i] = { s * p[1], p[2] } end return q end
			add(head, drawn(m({ { 7, 8.26 }, { 18, 8.42 }, { 35, 8.53 }, { 56, 8.61 }, { 80, 8.7 }, { 98, 8.8 } }), 0.05), pink)
			add(head, drawn(m({ { 7, 8.26 }, { 22, 8.255 }, { 39, 8.31 }, { 56, 8.42 }, { 70, 8.57 }, { 86, 8.65 } }), 0.042), pink)
			add(head, drawn(m({ { 9, 8.29 }, { 6, 8.23 }, { 9, 8.185 }, { 14, 8.2 }, { 13.5, 8.235 } }), 0.027), pink)
			add(head, drawn(m({ { 38, 8.51 }, { 45, 8.58 }, { 42, 8.665 }, { 34, 8.68 }, { 30, 8.635 }, { 33, 8.6 } }), 0.03), pink)
		end

		-- the mouth: lips, a row of points for teeth, higher at one end
		local LIP, up = { { 0.29, 7.96 }, { 0.17, 8.02 }, { 0.06, 7.995 }, { -0.05, 7.985 }, { -0.15, 7.93 }, { -0.24, 7.86 }, { -0.13, 7.81 }, { 0.02, 7.785 }, { 0.17, 7.83 } }, V(0, 0, 0)
		add(head, H.sheet(LIP, function(x, y, out) return face(x, y, out - 0.012) end, { thick = 0.04, step = 3, rings = 3, centre = { 0.03, 7.9 } }), { color = FUCHSIA, ink = 0, crease = 40 })
		add(head, H.sheet({ { 0.22, 7.95 }, { 0.12, 7.97 }, { 0.0, 7.945 }, { -0.1, 7.91 }, { -0.18, 7.87 }, { -0.08, 7.85 }, { 0.04, 7.835 }, { 0.15, 7.87 } }, function(x, y, out) return face(x, y, out + 0.02) end, { thick = 0.018, step = 3, rings = 2, centre = { 0.02, 7.9 } }), white)
		local teeth = {}
		for i = 0, 12 do local x = 0.18 - i * 0.027 teeth[i + 1] = face(x, 7.91 - 0.05 * i / 12 + (i % 2 == 0 and 0.03 or -0.03), 0.042) + up end
		add(head, wire(teeth, 0.0065), { color = hex("4A4A50"), ink = 0 })

		-- the tiara: a wave of gold round her brow with a prong off each crest, and her sign where the two sides meet
		local WAVE = { { 0, 8.665, 8.5 }, { 9, 8.715, 8.545 }, { 16, 8.78, 8.59 }, { 23, 8.845, 8.635 }, { 28, 8.895, 8.685 }, { 34, 8.9, 8.735 }, { 41, 8.87, 8.76 }, { 54, 8.835, 8.765 }, { 66, 8.85, 8.745 }, { 80, 8.88, 8.72 }, { 94, 8.9, 8.75 } }
		for s = -1, 1, 2 do
			local rings = {}
			for i, q in WAVE do
				local d = s * q[1]
				rings[i] = { cf = CF(around(d, (q[2] + q[3]) / 2, 0.01)), pts = { around(d, q[2], -0.02), around(d, q[2], 0.05), around(d, q[3], 0.05), around(d, q[3], -0.02) } }
			end
			add(head, Sculpt.shape():loft(rings, 4), gold)
			local function prong(list, c) add(head, H.sheet(list, function(d, y, out) return around(s * d, y, out - 0.01) end, { thick = 0.055, step = 2, rings = 2, centre = c }), gold) end
			prong({ { 27, 8.86 }, { 36, 8.96 }, { 46, 9.1 }, { 45, 8.95 }, { 42, 8.83 }, { 34, 8.78 } }, { 37, 8.87 })
			prong({ { 70, 8.84 }, { 82, 9.0 }, { 97, 9.3 }, { 98, 9.0 }, { 94, 8.8 }, { 82, 8.76 } }, { 86, 8.87 })
		end
		local at, n = around(0, 8.6, 0.05), V(0, 0.06, -1).Unit
		local gem = CFrame.lookAt(at, at + n)
		add(head, T.disc(gem, 0.105, -0.05, 0.03, 20, 0.095), { color = FUCHSIA, ink = 0.014, inkColor = hex("4A0626"), crease = 40 })
		for s = -1, 1, 2 do
			local pts = {}
			for i = 0, 8 do local a = -1.05 + 2.1 * i / 8 pts[i + 1] = gem * V(s * (0.062 - 0.034 * math.cos(a)), 0.062 * math.sin(a), -0.036) end
			add(head, wire(pts, 0.0085), white)
		end
		add(head, wire({ gem * V(-0.045, 0, -0.036), gem * V(0.045, 0, -0.036) }, 0.0085), white)

		-- fins: three spines and the web between them, rings along the bottom edge, a pearl at the root
		for s = -1, 1, 2 do
			local function fin(u, y, out) return V(s * (0.5 + u * 0.95), y, -0.16 - u * 0.12 + out) end
			add(head, H.sheet({ { 0, 8.72 }, { 0.3, 8.83 }, { 0.62, 9.0 }, { 1.12, 9.34 }, { 0.72, 8.86 }, { 0.62, 8.74 }, { 1.22, 8.88 }, { 0.72, 8.58 }, { 0.6, 8.5 }, { 0.98, 8.46 }, { 0.5, 8.3 }, { 0.2, 8.16 }, { 0, 8.18 } }, fin, { thick = 0.05, step = 3, rings = 3, centre = { 0.3, 8.52 } }),
				{ color = BLACK, ink = 0.026, inkColor = hex("5C5C66"), crease = 40 })
			for _, q in { { 0.12, 8.6, 0.98, 9.2 }, { 0.12, 8.52, 1.05, 8.82 }, { 0.12, 8.42, 0.85, 8.45 } } do
				add(head, wire({ fin(q[1], q[2], -0.012), fin((q[1] + q[3]) / 2, (q[2] + q[4]) / 2, -0.016), fin(q[3], q[4], -0.004) }, 0.01), { color = hex("5C5C66"), ink = 0 })
			end
			for i, q in { { 0.62, 8.33, 0.075 }, { 0.44, 8.24, 0.07 }, { 0.3, 8.17, 0.065 } } do
				local c, pts = fin(q[1], q[2], 0.02), {}
				for j = 0, 11 do local a = j / 10 * TAU pts[j + 1] = c + V(math.sin(a) * q[3] * 0.9, math.cos(a) * q[3], math.sin(a + i) * 0.02) end
				add(head, wire(pts, 0.02, 5), { color = GOLD, ink = 0.01, inkColor = hex("5E4E00") })
			end
			local p = fin(0.16, 8.72, -0.03)
			add(head, Sculpt.shape():blob(CF(p), 0.062, 0.062, 0.05, 12), { color = GOLD, ink = 0.01, inkColor = hex("5E4E00") })
			add(head, Sculpt.shape():blob(CF(p + V(0, 0, -0.03)), 0.044, 0.044, 0.04, 12), { color = hex("E0609C"), ink = 0 })
		end

		-- the hair on her skull: its edge comes down in two scallops with a point of forehead running up between them (08079_3)
		local LINE = { { 0, 9.26 }, { 5, 9.15 }, { 19, 8.96 }, { 32, 9.0 }, { 48, 9.12 }, { 62, 9.02 }, { 74, 8.75 }, { 84, 8.35 }, { 98, 8.0 }, { 130, 7.75 }, { 180, 7.6 } }
		local SKULL = { { 7.5, 0.36 }, { 7.9, 0.58 }, { 8.4, 0.67 }, { 8.8, 0.69 }, { 9.05, 0.65 }, { 9.25, 0.52 }, { 9.38, 0.3 }, { 9.42, 0.04 } }
		local rings = {}
		for i = 0, 9 do
			local pts, mid = {}, 0
			for j = 0, 39 do
				local d = j * 9 - 180
				local y = lerpKeys(LINE, math.abs(d))
				y += (9.42 - y) * (i / 9) ^ 0.8
				local a, r = math.rad(d), lerpKeys(SKULL, y)
				pts[j + 1] = V(math.sin(a) * r, y, -math.cos(a) * r * 0.96 - 0.03)
				mid += y / 40
			end
			rings[i + 1] = { cf = CF(0, mid - 0.1, 0), pts = pts }
		end
		add(head, Sculpt.shape():loft(rings, 40), { color = HAIR, ink = 0.03, inkColor = hex("121214") })
		for s = -1, 1, 2 do -- a lock down each side of her face, in front of the fin
			local d = s > 0 and 0 or 0.07
			add(head, H.lock({ { s * 0.56, 8.95, -0.12, 0.08 }, { s * 0.67, 8.5, -0.3, 0.12 }, { s * 0.66, 8.05 - d, -0.36, 0.12 }, { s * 0.6, 7.72 - d, -0.38, 0.075 }, { s * 0.74, 7.38 - d, -0.42, 0 } }, 0.45, V(0, 8.2, 0.2), 14), { color = HAIR, ink = 0.022, inkColor = hex("121214"), crease = 40 })
		end

		-- horns: long, nearly straight, cut in bands from red to gold (04060, 04870)
		local BANDS = { { 0.5, "F00A08" }, { 0.6, "F24A06" }, { 0.7, "F47A06" }, { 0.8, "F6A008" }, { 0.9, "F6BE0C" }, { 1.01, "F6D414" } }
		for s = -1, 1, 2 do
			local p, r = spline({ { s * 0.3, 9.12, -0.36, 0.125 }, { s * 0.38, 9.9, -0.34, 0.125 }, { s * 0.52, 10.75, -0.26, 0.11 }, { s * 0.76, 11.6, -0.12, 0.085 }, { s * (s > 0 and 1.12 or 1.02), s > 0 and 12.4 or 12.55, 0.08, 0.035 } }, 20)
			local cols = {}
			for i = 1, #p do
				for _, b in BANDS do if (i - 1) / 20 < b[1] then cols[i] = hex(b[2]) break end end
			end
			add(head, Sculpt.shape():tube(p, r, 10, 1, cols), { color = hex("F00A08"), ink = 0.026, inkColor = hex("5A0A04") })
		end

		------------------------------------------------ the hair
		local mane = group("mane", CF(0, 7.7, 0.7), "torso")
		local fall = group("fall", CF(0, 4.6, 1.2), "mane")
		add(mane, bell(10.02, function(a) return 3.0 + 1.5 * point(a, 4) + 0.45 * math.sin(a * 3 + 1) end, 16, 78, function(t) return 1 + 0.05 * math.max(0, t - 0.7) / 0.3 end), hair)
		add(fall, bell(5.0, function(a) return 0.1 + 1.5 * point(a, 0.6) + 0.06 * math.sin(a * 5) + 0.06 end, 10, 78, function(t) return 0.95 + 0.06 * t end), hair)
		local held = { mane = mane, fall = fall }
		for _, q in LOCKS do
			local name, c = q[1], q[2]
			local g = held[name]
			if not g then g = group(name, CF(c[1], c[2], c[3]), HANGS[name] or "mane") held[name] = g end
			add(g, wedge({ q[2], q[3], q[4], q[5] }, (name == "lockI" or name == "lockJ") and V(0, 1, 1) or V(0, 0.15, -1)), hair)
		end

		------------------------------------------------ arms, and what is on them
		local ARMS = {
			R = { { 0.72, 7.2, 0.02, 0.25 }, { 1.06, 6.55, 0.04, 0.195 }, { 1.32, 5.75, 0.08, 0.16 }, { 1.52, 4.92, -0.04, 0.15 }, { 1.66, 4.15, -0.22, 0.115 } },
			L = { { -0.72, 7.2, 0.02, 0.25 }, { -1.06, 6.62, 0.02, 0.195 }, { -1.36, 5.92, 0.0, 0.16 }, { -1.72, 6.12, -0.3, 0.145 }, { -2.06, 6.5, -0.56, 0.11 } },
		}
		local line = {}
		for L, ctrl in ARMS do
			local p, r = spline(ctrl, 40)
			local g1 = group("arm" .. L, CF(p[1]), "torso")
			add(g1, link(p, r, 1, 21, false, true, 12, 0), shell)
			add(g1, Sculpt.shape():blob(CF(p[1]), 0.25, 0.25, 0.25, 18), shell)
			local g2 = group("fore" .. L, CF(p[21]), "arm" .. L)
			add(g2, link(p, r, 21, 41, true, false, 12, 0), shell)
			local function on(i) -- a point and a radius anywhere along the arm, 1 to 41
				local j = math.min(math.floor(i), 40)
				return p[j]:Lerp(p[j + 1], i - j), r[j] + (r[j + 1] - r[j]) * (i - j), (p[j + 1] - p[j]).Unit
			end
			line[L] = { p = p, r = r, on = on, up = g1, low = g2 }
			local function part(i) return i < 21 and g1 or g2 end
			local function band(a, b, out, opts) -- a bangle from a to b
				local p0, r0, d0 = on(a)
				local p1, r1, d1 = on(b)
				add(part(a), Sculpt.shape():tube({ p0 - d0 * 0.005, p0, p0:Lerp(p1, 0.5), p1, p1 + d1 * 0.005 }, { r0 * 0.9, r0 + out, (r0 + r1) / 2 + out * 1.12, r1 + out, r1 * 0.9 }, 16), opts or gold)
			end
			local function stone(i, turn, w, out) -- set in a band, facing turn degrees round from the front
				local q, rr, d = on(i)
				local side = d:Cross(V(0, 0, -1)).Unit
				local o = (V(0, 0, -1) - d * d:Dot(V(0, 0, -1))).Unit * math.cos(math.rad(turn)) + side * math.sin(math.rad(turn))
				local c = q + o * (rr + out)
				add(part(i), Sculpt.shape():blob(CFrame.lookAt(c, c + d, o), w * 0.75, 0.035, w, 12), pink)
			end
			if L == "R" then
				band(8, 12.4, 0.045) stone(10.2, 0, 0.1, 0.045) stone(10.3, 52, 0.06, 0.045) stone(10.1, -52, 0.06, 0.045)
				band(13.8, 14.5, 0.03)
				band(16, 18.6, 0.035) band(19.6, 20.1, 0.03)
				band(24, 27.4, 0.05) stone(25.7, 20, 0.1, 0.05)
				band(30.6, 31.2, 0.03) band(32.4, 33, 0.03)
				band(37.6, 39, 0.045)
			else
				band(7.4, 8.2, 0.035)
				band(11, 16.4, 0.045) band(12.9, 13.25, 0.056, pink) band(14.1, 14.45, 0.056, pink)
				band(23.4, 23.9, 0.03) band(24.8, 25.3, 0.03)
				local pts = {}
				for i = 0, 70 do -- one wire wound five times round
					local j = 27 + 8.4 * i / 70
					local q, rr, d = on(j)
					local side = d:Cross(V(0, 0, -1)).Unit
					local o, a = side:Cross(d), i / 70 * TAU * 5
					pts[i + 1] = q + (side * math.cos(a) + o * math.sin(a)) * (rr + 0.012)
				end
				add(g2, wire(pts, 0.03, 5), { color = GOLD, ink = 0.012, inkColor = hex("5E4E00") })
				band(37.2, 38.8, 0.05)
			end
		end

		-- her right hand hangs open off her hip, rings on it
		do
			local w = line.R.p[41]
			local along = (w - line.R.p[37]).Unit
			local g = group("handR", CF(w), "foreR")
			local cf = CFrame.lookAt(w, w + (along + V(0.05, 0, -0.12)).Unit, V(1, 0.1, 0.25))
			local curl = { { 6, 14, 10 }, { 12, 20, 14 }, { 20, 26, 18 }, { 26, 32, 20 } }
			H.hand(add, g, cf, -1, { size = 1.02, length = 1.22, spread = 9, curl = curl, thumb = { 48, 14, 16 }, skin = fine })
			for _, q in { { 1, 0.09 }, { 3, 0.08 }, { 3, 0.13 }, { 4, 0.08 } } do -- { finger, how far along it }
				local f = q[1]
				local root = cf * CF(-(0.148 - (f - 1) * 0.099) * 1.02, 0.012, (-0.365 + math.abs(f - 2.2) * 0.018) * 1.02) * A(0, math.rad((2.4 - f) * 9), 0) * A(-math.rad(curl[f][1]), 0, 0)
				local pts = {}
				for i = 0, 11 do local a = i / 10 * TAU pts[i + 1] = root * V(math.cos(a) * 0.06, math.sin(a) * 0.06, -q[2]) end
				add(g, wire(pts, 0.016), { color = GOLD, ink = 0 })
			end
		end

		------------------------------------------------ the 2x3dent, and her left hand round it
		do
			local w = line.L.p[41]
			local hold, D = V(-2.2, 6.68, -0.68), V(-0.13, 1, 0).Unit
			local g = group("trident", CF(hold), "foreL")
			local z = -D
			local x = w - hold x = (x - z * x:Dot(z)).Unit
			local grip = CFrame.fromMatrix(hold, x, z:Cross(x), z) -- -Z up the shaft, +X back to her wrist
			add(g, Sculpt.shape():tube({ w, w:Lerp(hold, 0.6) }, { 0.115, 0.13 }, 14), shell)
			add(g, Sculpt.shape():blob(grip * CF(0.11, 0, 0), 0.1, 0.15, 0.21, 16), fine)
			for f = 0, 3 do
				local pts, r = {}, {}
				for i = 0, 9 do local th = 0.4 + 4.3 * i / 9 pts[i + 1], r[i + 1] = grip * V(math.cos(th) * 0.145, math.sin(th) * 0.145, 0.16 - f * 0.105), 0.054 - 0.018 * i / 9 end
				add(g, Sculpt.shape():tube(pts, r, 8), fine)
				if f == 1 or f == 2 then add(g, Sculpt.shape():tube({ pts[4], pts[5] }, { 0.066, 0.066 }, 10), { color = GOLD, ink = 0 }) end
			end
			add(g, Sculpt.shape():tube({ grip * V(0.12, -0.08, -0.1), grip * V(0.02, -0.17, -0.2), grip * V(-0.1, -0.14, -0.27) }, { 0.055, 0.05, 0.03 }, 8), fine)

			local tf = CFrame.fromMatrix(hold, V(0, 0, 1):Cross(D).Unit * -1, D)
			add(g, Sculpt.shape():tube({ tf * V(0, -5.2, 0), tf * V(0, -2, 0), tf * V(0, 0.6, 0), tf * V(0, 2.1, 0) }, { 0.085, 0.085, 0.085, 0.085 }, 14), gold)
			for s = -1, 1, 2 do -- a fork at each end
				local y = s > 0 and 2.05 or -5.15
				local function F(a, b, c) return { (tf * V(a, y + s * b, c or 0)).X, (tf * V(a, y + s * b, c or 0)).Y, (tf * V(a, y + s * b, c or 0)).Z } end
				local function tine(list, n)
					local ctrl = {}
					for i, q in list do ctrl[i] = F(q[1], q[2]) ctrl[i][4] = q[3] end
					local p, r = spline(ctrl, n)
					add(g, Sculpt.shape():tube(p, r, 8, 0.8), gold)
				end
				tine({ { 0, -0.1, 0.1 }, { 0.02, 0.6, 0.085 }, { -0.02, 1.2, 0.07 }, { 0.03, 1.62, 0.035 }, { 0.05, 1.86, 0 } }, 10)
				for e = -1, 1, 2 do
					tine({ { 0, 0.02, 0.09 }, { e * 0.28, 0.02, 0.1 }, { e * 0.53, 0.26, 0.1 }, { e * 0.57, 0.62, 0.085 }, { e * 0.46, 1.02, 0.065 }, { e * 0.5, 1.32, 0.035 }, { e * (e * s > 0 and 0.66 or 0.6), 1.56, 0 } }, 16)
				end
				add(g, Sculpt.shape():blob(tf * CF(0, y, 0), 0.13, 0.11, 0.13, 12), gold)
			end
			local pts = {}
			for i = 0, 120 do -- fuchsia ribbon wound up the shaft
				local a, y = i / 120 * TAU * 15, -5.0 + 6.9 * i / 120
				pts[i + 1] = tf * V(math.cos(a) * 0.092, y, math.sin(a) * 0.092)
			end
			add(g, wire(pts, 0.03, 4), pink)
		end

		------------------------------------------------ legs: the seams run all the way down; bare feet, three toes edged in fuchsia
		local LEGS = {
			R = { { 0.37, 4.72, 0, 0.4 }, { 0.6, 3.72, -0.07, 0.33 }, { 0.8, 2.72, -0.12, 0.245 }, { 0.98, 1.68, 0.0, 0.215 }, { 1.12, 0.5, 0.08, 0.115 } },
			L = { { -0.37, 4.72, 0, 0.4 }, { -0.42, 3.72, -0.03, 0.335 }, { -0.42, 2.72, -0.05, 0.25 }, { -0.44, 1.68, 0.05, 0.22 }, { -0.46, 0.5, 0.1, 0.12 } },
		}
		for L, ctrl in LEGS do
			local s = L == "R" and 1 or -1
			local p, r = spline(ctrl, 40)
			local g1 = group("leg" .. L, CF(p[1]), "hips")
			add(g1, link(p, r, 1, 21, false, true, 14, 0), shell)
			add(g1, Sculpt.shape():blob(CF(p[1]), 0.4, 0.38, 0.4, 18), shell)
			local g2 = group("shin" .. L, CF(p[21]), "leg" .. L)
			add(g2, link(p, r, 21, 41, true, false, 14, 0), shell)
			for part, q in { { 3, 22 }, { 20, 41 } } do
				local pts, w = {}, {}
				for i = q[1], q[2] do
					local f = math.rad(34 - 16 * (i - 1) / 40)
					table.insert(pts, p[i] + V(s * math.cos(f), 0, -math.sin(f)) * (r[i] + 0.002))
					table.insert(w, 0.038 - 0.012 * (i - 1) / 40)
				end
				add(part == 1 and g1 or g2, Sculpt.shape():tube(pts, w, 6), pink)
			end
			local g3 = group("foot" .. L, CF(p[41]), "shin" .. L)
			local ft = CF(p[41].X, 0, p[41].Z) * A(0, -s * (s > 0 and 0.42 or 0.2), 0)
			add(g3, T.lathe({ { 0.3, 0 }, { 0.31, 0.1 }, { 0.5, 0.118 }, { 0.62, 0.1 }, { 0.63, 0 } }, 1, 14, 0):place(CF(p[41].X, 0, p[41].Z), 1), shell)
			add(g3, Sculpt.shape():loft({ { cf = ft * CF(0, 0.13, 0.27), rx = 0, ry = 0 }, { cf = ft * CF(0, 0.15, 0.2), rx = 0.09, ry = 0.13 }, { cf = ft * CF(0, 0.22, 0.02), rx = 0.12, ry = 0.24 }, { cf = ft * CF(0, 0.17, -0.22), rx = 0.14, ry = 0.17 },
				{ cf = ft * CF(0, 0.105, -0.46), rx = 0.18, ry = 0.1 }, { cf = ft * CF(0, 0.08, -0.62), rx = 0.17, ry = 0.075 }, { cf = ft * CF(0, 0.07, -0.68), rx = 0, ry = 0 } }, 18):warp(function(q) return V(q.X, math.max(q.Y, 0.015), q.Z) end), { color = BLACK, ink = 0.026, inkColor = FUCHSIA })
			for i = -1, 1 do
				local a, b, c = ft * V(i * 0.11, 0.1, -0.5), ft * V(i * 0.15, 0.085, -0.74), ft * V(i * 0.17, 0.03, i == 0 and -1.0 or -0.92)
				add(g3, Sculpt.shape():tube({ a, a:Lerp(b, 0.6), b, c }, { 0.075, 0.075, 0.062, 0 }, 10), { color = BLACK, ink = 0.026, inkColor = FUCHSIA })
			end
			if L == "R" then -- the anklet, a ring of little flames
				local rr = {}
				for i, q in { { 0, 0 }, { 0, 0.055 }, { 1, 0.055 }, { 1, 0 } } do
					local list = {}
					for j = 0, 35 do
						local a = j / 36 * TAU
						local y = q[1] == 0 and 0.52 or 0.74 + 0.17 * math.abs((j / 36 * 5) % 1 * 2 - 1) ^ 1.4
						local c = p[41]:Lerp(p[39], math.clamp((y - 0.5) / 0.12, 0, 3))
						local e = 0.13 + q[2]
						list[j + 1] = V(c.X + math.cos(a) * e, y, c.Z + math.sin(a) * e)
					end
					rr[i] = { cf = CF(p[41].X, 0.62, p[41].Z), pts = list }
				end
				add(g3, Sculpt.shape():loft(rr, 36), gold)
			end
		end
		return groups, V(3, 9.4, 2)
	end

	------------------------------------------------------------------ motion
	--[[ She has all the time in two universes. Idle: weight on one hip, a long look from side to side, the hair moving as if she were under water.
	Walking she picks the 2x3dent up and strides. Attack: it comes down level, she draws it back and puts it through where you were. "lift": her free
	hand goes up, the hair stands out all round her and she comes off the floor; then she throws whatever she was holding. "present": the same hand
	turned over, and a look down it. Hurt: her head snaps round. Beaten: on her knees, the hair over everything. ]]
	local STEP = { lockA = 1, lockB = 1.7, lockC = 2.3, lockD = 3, lockE = 1.3, lockF = 2, lockG = 2.6, lockH = 3.4, lockI = 3.8, lockJ = 4.4 }
	local SIDE = { lockA = 1, lockB = 1, lockC = 1, lockD = 1, lockE = -1, lockF = -1, lockG = -1, lockH = -1, lockI = 0.3, lockJ = -0.3 }
	local LIFT = { up = 0.45, down = 0.45 } -- seconds to raise what she lifts, and to come down again after the throw
	function C.pose.condesce(r, dt, t)
		local P, w = {}, t + r.seed
		local go = math.clamp(r.speed / 11, 0, 1)
		local idle = 1 - go
		r.phase += dt * (0.8 + r.speed * 0.46)
		local s = math.sin(r.phase)
		local slow, breath = math.sin(w * 0.55), math.sin(w * 1.35)
		local lift, back, side = 0.1 * math.abs(math.cos(r.phase)) * go, 0, 0.05 * slow * idle
		local lean, yaw, roll = -0.1 * go, 0.12 * s * go, 0.02 * slow * idle + 0.03 * s * go
		local look = spring(r, "look", (math.noise(math.floor(w / 3.4) * 5.3, r.seed) * 1.1) * idle, dt, 18, 8)
		local nod, tilt = 0.03 + 0.02 * breath * idle, 0.05 + 0.03 * slow
		local armR, outR, foreR, handR = -0.3 * s * go + 0.02 * breath, 0.02, 0.12 * go, 0.06 * breath
		local armL, outL, foreL = 0.1 * go, 0, 0.06 * go
		local shaft, slide, turn = -0.12 * go, 0.3 * go, 0 -- the 2x3dent: tipped forward from upright, moved up along itself, swung about upright
		local leg = { L = -s * 0.6 * go, R = s * 0.6 * go }
		local shin = { L = math.min(0, -s) * 0.8 * go, R = math.min(0, s) * 0.8 * go }
		local flare, drag, kneel = 0.05 * go, go, 0

		if r.atkT then
			local k, W = t - r.atkT, r.atkW
			if k > W + 0.75 then
				r.atkT = nil
			else
				local up = ease(k / (W * 0.8)) -- brought level and drawn back
				local hit = k > W and ease((k - W) / 0.09) or 0
				local home = k > W + 0.3 and H.smooth((k - W - 0.3) / 0.45) or 0
				local on = up * (1 - home)
				shaft, slide, turn = H.mix(shaft, -1.5, on), H.mix(slide, 1.6 - 1.9 * (1 - hit) + 0.9 * hit, on), H.mix(turn, 0.1, on)
				armL, outL, foreL = H.mix(armL, -0.5 * (1 - hit) + 0.75 * hit, on), 0.12 * on, H.mix(foreL, -0.5 * (1 - hit) + 0.2 * hit, on)
				armR, outR = H.mix(armR, 0.55 * (1 - hit) - 0.55 * hit, on), 0.3 * on
				yaw += on * (0.42 * (1 - hit) - 0.45 * hit)
				lean, back = lean + on * (0.08 * (1 - hit) - 0.3 * hit), back + on * (0.25 * (1 - hit) - 0.7 * hit)
				lift -= 0.16 * hit * on
				look, nod = look * (1 - on) - on * (0.36 * (1 - hit) - 0.4 * hit), nod + 0.16 * hit * on
				leg.L, shin.L = H.mix(leg.L, 0.42 * hit, on), H.mix(shin.L, -0.35 * hit, on)
				leg.R, shin.R = H.mix(leg.R, -0.3 * hit, on), H.mix(shin.R, -0.25 * hit, on)
				flare += 0.12 * (1 - hit) * on
				drag += 1.1 * hit * on
			end
		end
		if r.act == "rest" then r.act = nil end -- stunned: she drops it all
		if r.act == "lift" or r.act == "present" then
			local k = t - r.actT
			local wait = r.act == "lift" and C.wait or 1.6 -- seconds until she throws (server/Enemies says how long: Content.enemies.condesce.hurl)
			local last = r.act == "lift" and wait + (C.n - 1) * C.gap or wait
			if k > last + LIFT.down + 0.35 then
				r.act = nil
			else
				local up = H.smooth(k / LIFT.up)
				local throw = 0
				if k > wait then -- one throw after another; her hand comes back up between them
					local q = k < last and (k - wait) % C.gap or k - last
					throw = ease(q / 0.12) * (k < last and 1 - H.smooth((q - 0.17) / (C.gap - 0.17)) or 1)
				end
				local home = k > last + 0.35 and H.smooth((k - last - 0.35) / LIFT.down) or 0
				local on = up * (1 - home)
				if r.act == "lift" then
					armR, outR, foreR, handR = H.mix(armR, 2.75 - 1.35 * throw, on), H.mix(outR, 0.28, on), H.mix(foreR, 0.35 - 0.3 * throw, on), H.mix(handR, -0.7 + 1.0 * throw, on)
					lift += (1.15 + 0.1 * math.sin(t * 5)) * on
					leg.L, leg.R, shin.L, shin.R = H.mix(leg.L, 0.14, on), H.mix(leg.R, -0.05, on), H.mix(shin.L, -0.5, on), H.mix(shin.R, -0.22, on)
					flare += on * (0.42 - 0.25 * throw)
					nod, look, lean = nod + on * (0.12 - 0.3 * throw), look * (1 - on), lean + on * (0.1 - 0.26 * throw)
					slide += 0.3 * on
				else
					armR, outR, foreR, handR = H.mix(armR, 1.0, on), H.mix(outR, 0.55, on), H.mix(foreR, 0.75, on), H.mix(handR, -0.5, on)
					look, tilt, nod = look * (1 - on) + 0.3 * on, tilt + 0.1 * on, nod - 0.08 * on
				end
			end
		end
		if r.hurtT then
			local q = (t - r.hurtT) / 0.35
			if q < 1 then
				local h = q < 0.12 and q / 0.12 or (1 - (q - 0.12) / 0.88) ^ 2
				back, lean, look, nod = back + 0.35 * h, lean + 0.12 * h, look + 0.5 * h, nod - 0.12 * h
				drag -= 0.6 * h
			else
				r.hurtT = nil
			end
		end
		if r.dieT then
			local e = ease((t - r.dieT) / 0.8)
			kneel, lean, nod, look, yaw = e, -0.42 * e, -0.55 * e, 0, 0
			leg.L, leg.R, shin.L, shin.R = 0.75 * e, 0.6 * e, -2.05 * e, -1.95 * e
			armR, outR, foreR = 0.6 * e, 0.1 * e, 0.3 * e
			shaft, slide, turn = -1.35 * e, 0, -0.9 * e
		end

		local body = CF(side, lift - 2.15 * kneel, back + 0.4 * kneel) * A(0, yaw * 0.4, 0)
		P.hips = A(lean * 0.35, 0, -roll)
		P.torso = A(lean * 0.75, yaw * 0.6, roll)
		P.head = A(nod - lean * 0.6, look - yaw * 0.7, tilt - roll)
		P.armR, P.foreR, P.handR = A(armR, 0, outR), A(foreR, 0, 0), A(handR, 0, 0)
		P.armL, P.foreL = A(armL, 0, -outL), A(foreL, 0, 0)
		-- the 2x3dent stands how she wants it, whatever her arm is doing
		local chain = body.Rotation * P.torso * P.armL * P.foreL
		P.trident = chain:Inverse() * (body.Rotation * A(0, turn, 0) * A(shaft, 0, 0)) * CF(-0.13 * slide, slide, 0)
		for _, L in { "L", "R" } do
			P["leg" .. L], P["shin" .. L] = P.hips:Inverse() * A(leg[L], 0, 0), A(shin[L], 0, 0)
			P["foot" .. L] = A(-(leg[L] + shin[L]) * (kneel > 0 and 0.1 or 0.55) - 0.5 * math.clamp(lift - 0.2, 0, 1), 0, 0)
		end
		-- the hair: always a little behind her, never quite still
		local trail = spring(r, "trail", math.clamp(0.16 * drag, -0.2, 0.34), dt, 22, 5.5)
		local sway = spring(r, "sway", -roll * 1.2 - yaw * 0.25, dt, 20, 4)
		local open = spring(r, "open", flare, dt, 26, 6)
		P.mane = P.torso:Inverse() * A(lean * 0.3 + trail * 0.45 + 0.012 * breath, yaw * 0.3, sway * 0.5 + 0.012 * math.sin(w * 0.8))
		P.fall = A(trail * 0.9 + 0.02 * math.sin(w * 0.9 - 0.8), 0, sway * 0.8 + 0.02 * math.sin(w * 0.8 - 0.9))
		for name, late in STEP do
			local d = SIDE[name]
			local wave = math.sin(w * 1.05 - late * 0.8)
			P[name] = A(trail * 0.6 + 0.05 * math.sin(w * 0.9 - late), 0.05 * wave, d * (open * (1 + 0.15 * math.sin(t * 6 + late)) + 0.055 * wave) + sway * 0.4)
		end
		return body, P
	end
	C.wait, C.gap, C.n = 1.5, 0.45, 4 -- seconds to the first throw, between throws, and how many (shared/Content condesce.hurl)
	return C
end
