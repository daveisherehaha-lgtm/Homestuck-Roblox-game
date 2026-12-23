--[[ REDGLARE AND DARKLEER, on the bench in client/Forebears.

NEOPHYTE REDGLARE (05418 full length, the cane held behind her; 05649 in the crowd; 5956 the collar, close). Measured off 05418, soles to horn tips: head and hair
.27 of her, half as wide again as her shoulders; waist .52 up; the tabard down to .06. Signature shapes: the two red wedges where her eyes would be; the collar
standing open in a V, edged teal; the teal dome of her sign on her stomach; a red tabard to her boots, cut in strips, over teal legs. Breaks: horns, the
flicks at the ends of her hair, elbows, the cane. Asymmetry: the jacket buttons over to one side with a black seam all the way down; one horn is bigger than
the other; the cane is all on her right. Attitude: feet planted, one shoulder forward: the case is closed.

THE EXECUTOR DARKLEER (05656 on his hands and knees; 5959 only a shape as wide as a door). Measured off 05656: each upper arm is as wide as his head, the shoulders
three heads across; the hair falls as far as the floor there. Signature shapes: arms; two horns ending in arrowheads; curtains of straight black hair either
side of his face; square shades, broken, with the crack running up his forehead to the arrow there; a row of gritted teeth. Breaks: arms held off his body,
hair, horns, the bow. Asymmetry: the sign is on his left shoulder only, the cracks aren't a pair, one lens has lost its corner. Attitude: head down
between his shoulders, too strong for whatever he is about to touch. ]]

return function(T, F, H)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, seam, spline, plate, smooth, wire = T.lathe, T.skin, T.seam, T.spline, T.plate, T.smooth, F.wire
	local hex, shell, fine, flat = F.hex, F.shell, F.fine, F.flat
	local WHITE = flat("FFFFFF")

	------------------------------------------------------------------ REDGLARE
	function F.parts.redglare()
		local groups, group, add = F.groupsOf()
		local RED, TEAL = { color = hex("D80A0A"), ink = 0.032, inkColor = hex("3A0202"), crease = 50 }, { color = hex("007C80"), ink = 0.032, inkColor = hex("002A2C") }
		local EDGE, LINE = flat("00898C"), { color = F.BLACK, ink = 0, facing = T.PAPER }
		local HAIR, MASK = { color = hex("201F1F"), ink = 0.045, inkColor = hex("6A6864"), crease = 46 }, { color = hex("0E0E10"), ink = 0.025, inkColor = hex("6A6864") }
		local b = F.figure(group, add, {
			top = smooth({ { 4.7, 0 }, { 4.71, 0.44 }, { 5.0, 0.43 }, { 5.35, 0.47 }, { 5.7, 0.57 }, { 6.05, 0.62 }, { 6.3, 0.62 }, { 6.5, 0.48 }, { 6.62, 0.26 }, { 6.67, 0.16 }, { 6.675, 0 } }, 2),
			low = smooth({ { 3.75, 0 }, { 3.76, 0.42 }, { 3.98, 0.6 }, { 4.25, 0.62 }, { 4.55, 0.53 }, { 4.8, 0.45 }, { 4.92, 0.43 }, { 4.925, 0 } }, 2),
			deep = 0.64, k = 2.2, waist = 4.9, hip = 4.35, trunk = RED, seat = TEAL, sleeve = TEAL, cuff = TEAL, thigh = TEAL, shin = TEAL,
			shape = function(p) return p.Z < 0 and V(p.X, p.Y, p.Z - 0.11 * math.exp(-((p.Y - 5.95) / 0.27) ^ 2) * math.exp(-((math.abs(p.X) - 0.26) / 0.25) ^ 2) * math.min(1, -p.Z / 0.2)) or p end,
			neck = { { V(0, 6.5, 0.0), V(0, 6.68, 0.0), V(0, 6.8, 0.0), V(0, 7.05, -0.04) }, { 0.36, 0.27, 0.185, 0.19 } },
			arms = { R = { { 0.7, 6.28, 0, 0.21 }, { 0.86, 5.66, 0.04, 0.18 }, { 0.96, 5.02, 0.05, 0.16 }, { 0.98, 4.42, -0.02, 0.15 }, { 0.98, 3.86, -0.12, 0.115 } }, L = { { -0.7, 6.28, 0, 0.21 }, { -0.86, 5.66, 0.04, 0.18 }, { -0.96, 5.02, 0.05, 0.16 }, { -0.98, 4.42, -0.02, 0.15 }, { -0.98, 3.86, -0.12, 0.115 } } },
			legs = { R = { { 0.31, 4.15, 0, 0.34 }, { 0.37, 3.3, -0.03, 0.29 }, { 0.42, 2.4, -0.03, 0.215 }, { 0.44, 1.4, 0.05, 0.2 }, { 0.46, 0.5, 0.06, 0.13 } }, L = { { -0.31, 4.15, 0, 0.34 }, { -0.37, 3.3, -0.03, 0.29 }, { -0.42, 2.4, -0.03, 0.215 }, { -0.44, 1.4, 0.05, 0.2 }, { -0.46, 0.5, 0.06, 0.13 } } } })
		local torso, front, back = b.torso, b.front, b.back

		-- the jacket: black where the collar is open, two teal bars, the seam it buttons on, two white buttons (05418, 5956)
		plate(add, torso, front, { { 0.24, 6.54 }, { 0, 6.58 }, { -0.24, 6.54 }, { -0.13, 6.32 }, { 0, 6.12 }, { 0.13, 6.32 } }, 0.012, shell, { 0, 6.36 })
		for _, y in { 6.1, 5.98 } do
			for s = -1, 1, 2 do if y > 6 or s == 1 then seam(add, torso, front, y > 6 and { { s * 0.52, y + 0.02 }, { s * 0.04, y - 0.01 } } or { { 0.54, y }, { -0.36, y } }, 0.012, 0.034, EDGE) end end
		end
		seam(add, torso, front, { { -0.4, 6.13 }, { -0.42, 5.7 }, { -0.38, 5.3 }, { -0.33, 4.72 } }, 0.016, 0.022, LINE)
		for i = 0, 1 do local p, o = front(-0.31, 5.84 - i * 0.16), T.outward(front, -0.31, 5.84 - i * 0.16) add(torso, Sculpt.shape():blob(CFrame.lookAt(p + o * 0.02, p + o), 0.036, 0.036, 0.022, 10), { color = hex("F4F4F4"), ink = 0.01, inkColor = hex("3A0202") }) end
		-- the scales on her stomach: a teal dome on a teal bar, ringed in black
		local function dome(r, y0, drop) local q = {} for i = 0, 12 do local a = i / 12 * math.pi q[i + 1] = { math.cos(a) * r, y0 + math.sin(a) * r * 0.95 } end table.insert(q, { -r, y0 - drop }) table.insert(q, { r, y0 - drop }) return q end
		plate(add, torso, front, dome(0.31, 5.36, 0.12), 0.02, { color = F.BLACK, ink = 0 }, { 0, 5.38 })
		plate(add, torso, front, dome(0.23, 5.36, 0.14), 0.035, TEAL, { 0, 5.38 })
		do -- a band right round her under it, and the black one below
			for _, q in { { 5.21, 5.06, 0.034, TEAL }, { 5.06, 4.98, 0.04, { color = F.BLACK, ink = 0 } }, { 4.98, 4.84, 0.034, TEAL } } do
				local rings = {}
				for i, y in { q[1], q[1], q[2], q[2] } do
					local r, pts = T.lerpKeys({ { 4.7, 0.44 }, { 5.0, 0.43 }, { 5.35, 0.47 } }, y) + ((i == 1 or i == 4) and -0.03 or q[3]), {}
					for j = 0, 29 do local a = j / 30 * TAU local e = T.boxy(a, 2.2) pts[j + 1] = V(math.cos(a) * r * e, y, math.sin(a) * r * 0.64 * e + (math.sin(a) > 0 and 0.01 or -0.01)) end
					rings[i] = { cf = CF(0, y, 0), pts = pts }
				end
				add(torso, Sculpt.shape():loft(rings, 30), q[4])
			end
		end
		-- the collar: two leaves standing off her neck, teal along the edge
		for s = -1, 1, 2 do
			local function leaf(x, y, o) local u = (y - 6.1) / 0.95 return V(s * (x + 0.02), y, -0.42 + 0.3 * u ^ 1.4 - 0.06 * math.sin(u * 3) + x * 0.45 - o) end
			add(torso, H.sheet({ { 0.03, 6.12 }, { 0.2, 6.5 }, { 0.36, 6.86 }, { 0.52, 7.1 }, { 0.66, 6.9 }, { 0.64, 6.6 }, { 0.42, 6.38 } }, leaf, { thick = 0.06, step = 3, rings = 3, centre = { 0.42, 6.66 } }), RED)
			for _, o in { 0.066, -0.008 } do add(torso, H.stroke(leaf, { { 0.07, 6.16 }, { 0.23, 6.5 }, { 0.39, 6.84 }, { 0.53, 7.05 } }, 0.026, true, o), EDGE) end
		end

		-- the tabard: strips of it, front, back and one each side
		local skirtF, skirtB = group("skirtF", CF(0, 4.72, -0.2), "hips"), group("skirtB", CF(0, 4.72, 0.2), "hips")
		local function strip(g, a0, a1, low, flare, opts, trim)
			local rings, edge = {}, { {}, {} }
			for i = 0, 11 do
				local u = i / 11
				local y = 4.8 + (low - 4.8) * u
				local r = T.lerpKeys({ { 0, 0.47 }, { 0.12, 0.6 }, { 0.2, 0.66 }, { 1, 0.7 + flare } }, u)
				local outer, inner = {}, {}
				for j = 0, 9 do
					local a = a0 + (a1 - a0) * (j / 9) * (1 - 0.02 * u)
					local e = T.boxy(a, 2.2) * (1 + 0.03 * u * math.sin(a * 8))
					local function at(o) return V(math.sin(a) * (r * e + o), y - (i == 11 and 0.05 * math.sin(a * 5) or 0), -math.cos(a) * (r * 0.68 * e + o)) end
					outer[j + 1], inner[10 - j] = at(0.055), at(0.0)
					if j == 0 then edge[1][i + 1] = at(0.065) elseif j == 9 then edge[2][i + 1] = at(0.065) end
				end
				table.move(inner, 1, 10, 11, outer)
				local m = (a0 + a1) / 2
				rings[i + 1] = { cf = CF(math.sin(m) * r * 0.9, y, -math.cos(m) * r * 0.62), pts = outer }
			end
			add(g, Sculpt.shape():loft(rings, 20), opts)
			for _, k in trim or {} do add(g, wire(edge[k], 0.022, 5), LINE) end
		end
		strip(skirtF, -0.18, 0.62, 0.62, 0.2, RED, { 1 }) strip(skirtF, -0.78, -0.26, 0.7, 0.24, RED, { 2 })
		strip(skirtF, 0.9, 1.45, 0.95, 0.28, RED) strip(skirtF, -1.5, -1.05, 0.95, 0.28, RED)
		strip(skirtB, 1.75, 3.05, 0.6, 0.36, { color = hex("A80606"), ink = 0.032, inkColor = hex("3A0202"), crease = 50 }) strip(skirtB, 3.22, 4.5, 0.6, 0.36, { color = hex("A80606"), ink = 0.032, inkColor = hex("3A0202"), crease = 50 })

		-- red gloves to the elbow, red boots
		for L, arm in b.arm do
			F.band(add, arm.low, arm, 20, 32, 0.035, RED)
			F.band(add, arm.low, arm, 19, 21, 0.065, RED)
		end
		F.palm(add, group("handL", CF(b.arm.L.wrist), "foreL"), b.arm.L, -1, 1.05, { { 30, 40, 30 }, { 34, 44, 32 }, { 38, 48, 34 }, { 42, 52, 36 } }, { color = hex("D80A0A"), ink = 0.022, inkColor = hex("3A0202") })
		for L, leg in b.leg do
			local s = L == "R" and 1 or -1
			F.band(add, leg.low, leg, 26, 32, 0.06, RED)
			F.band(add, leg.low, leg, 25, 27, 0.1, RED)
			F.shoe(add, leg.foot, leg.ankle, -s * 0.16, { { 0.26, 0.1, 0.24, 0 }, { 0.16, 0.17, 0.55, 0 }, { -0.02, 0.18, 0.54, 0.03 }, { -0.3, 0.18, 0.26, 0.02 }, { -0.6, 0.18, 0.17, 0 }, { -0.82, 0.12, 0.13, 0 }, { -0.95, 0.03, 0.06, 0 } }, RED)
		end

		------------------------------------------------ her head
		local head = group("head", CF(0, 6.95, 0), "torso")
		local FACE = smooth({ { 6.72, 0 }, { 6.73, 0.07 }, { 6.82, 0.2 }, { 7.0, 0.36 }, { 7.22, 0.47 }, { 7.5, 0.54 }, { 7.8, 0.55 }, { 8.02, 0.48 }, { 8.16, 0.28 }, { 8.2, 0.1 }, { 8.205, 0 } }, 2)
		add(head, lathe(FACE, 0.96, 26, -0.05, 2.2), MASK)
		local on = H.on(skin(FACE, 0.96, 2.2, -0.05))
		local GLARE = { color = hex("F20A0A"), ink = 0.014, inkColor = hex("4A0000"), facing = T.PAPER }
		for s = -1, 1, 2 do
			add(head, H.sheet({ { s * 0.05, 7.42 }, { s * 0.2, 7.55 }, { s * 0.38, 7.64 }, { s * 0.58, 7.72 }, { s * 0.46, 7.52 }, { s * 0.3, 7.39 }, { s * 0.16, 7.36 } }, function(x, y, o) return on(x, y, o + 0.03) end, { thick = 0.05, step = 3, rings = 2, centre = { s * 0.3, 7.53 } }), GLARE)
		end
		add(head, H.stroke(on, { { -0.09, 7.43 }, { 0, 7.46 }, { 0.09, 7.43 } }, 0.02, true, 0.05), { color = hex("F20A0A"), ink = 0 })
		add(head, H.sheet({ { 0.22, 7.13 }, { 0.08, 7.19 }, { -0.08, 7.18 }, { -0.22, 7.1 }, { -0.06, 7.07 }, { 0.1, 7.08 } }, function(x, y, o) return on(x, y, o) end, { thick = 0.02, step = 3, rings = 2 }), WHITE) -- the teeth (05649)
		for i = -2, 2 do add(head, H.stroke(on, { { i * 0.07 + 0.01, 7.19 }, { i * 0.07, 7.07 } }, 0.008, true, 0.026), { color = F.BLACK, ink = 0 }) end
		local HORN = { { 0.35, "E8320A" }, { 0.7, "F0600A" }, { 1, "F4A80E" } }
		F.horn(add, head, { { 0.34, 8.02, -0.05, 0.13 }, { 0.44, 8.4, -0.05, 0.085 }, { 0.6, 8.86, -0.05, 0 } }, HORN, nil, 12)
		F.horn(add, head, { { -0.36, 8.02, -0.05, 0.15 }, { -0.54, 8.46, -0.05, 0.1 }, { -0.8, 9.02, -0.05, 0 } }, HORN, nil, 12)
		-- a heavy bob: round over the skull, out at the jaw, and every end of it flicked
		add(head, F.bell({ { 8.38, 0.4, -0.42, 0.5 }, { 8.18, 0.68, -0.6, 0.72 }, { 7.85, 0.86, -0.5, 0.86 }, { 7.4, 0.94, -0.16, 0.9 }, { 7.0, 1.02, 0.04, 0.88 }, { 6.72, 1.06, 0.12, 0.84 } }, { n = 60, rows = 11, cap = 0.1, k = 2.15, fold = function(a, y) return 1 + 0.05 * math.sin(a * 10 + math.sin(y * 3)) end, hem = function(a) return -0.3 * (1 - math.abs(math.sin(a * 5 + 0.3))) end }), HAIR)
		local FR = V(0, 0.15, -1)
		for _, q in { { { 0.06, 8.14, -0.5, 0.19 }, { 0.26, 7.96, -0.66, 0.17 }, { 0.5, 7.7, -0.62, 0.1 }, { 0.66, 7.46, -0.56, 0 } }, { { -0.02, 8.14, -0.5, 0.2 }, { -0.24, 7.98, -0.66, 0.17 }, { -0.48, 7.76, -0.62, 0.11 }, { -0.68, 7.58, -0.54, 0 } }, { { 0.02, 8.16, -0.52, 0.12 }, { 0.04, 7.94, -0.66, 0.1 }, { -0.04, 7.72, -0.68, 0 } },
			{ { 0.6, 7.86, -0.36, 0.24 }, { 0.78, 7.3, -0.42, 0.24 }, { 0.82, 6.9, -0.44, 0.15 }, { 1.14, 6.72, -0.4, 0 } }, { { -0.6, 7.86, -0.36, 0.24 }, { -0.78, 7.36, -0.42, 0.25 }, { -0.8, 6.96, -0.44, 0.16 }, { -1.12, 6.66, -0.38, 0 } },
			{ { 0.7, 7.2, -0.1, 0.26 }, { 0.98, 6.88, -0.12, 0.2 }, { 1.36, 6.94, -0.1, 0 } }, { { -0.7, 7.3, -0.1, 0.26 }, { -1.0, 7.04, -0.12, 0.2 }, { -1.42, 7.14, -0.1, 0 } }, { { 0.72, 7.8, 0.1, 0.24 }, { 0.98, 7.56, 0.05, 0.16 }, { 1.24, 7.62, 0, 0 } }, { { -0.72, 7.7, 0.1, 0.24 }, { -1.0, 7.5, 0.05, 0.15 }, { -1.22, 7.6, 0, 0 } },
			{ { 0.62, 6.96, 0.5, 0.3 }, { 0.86, 6.6, 0.55, 0.2 }, { 1.22, 6.5, 0.6, 0 } }, { { -0.62, 6.96, 0.5, 0.3 }, { -0.9, 6.56, 0.55, 0.2 }, { -1.2, 6.4, 0.6, 0 } } } do add(head, F.lock(q, FR), HAIR) end
		add(head, F.lock({ { -0.02, 8.3, 0.0, 0.2 }, { -0.08, 8.6, 0.06, 0.13 }, { 0.1, 8.78, 0.1, 0 } }, FR), HAIR) -- the one that won't lie down (05649)

		------------------------------------------------ the cane: white, a dragon's head for a handle. Its own frame: +Y the head's end
		do
			local arm = b.arm.R
			local hold = arm.wrist + arm.along * 0.3
			local g = group("prop", CF(hold), "foreR")
			F.fist(add, g, hold, V(0, 1, 0), arm.wrist, 1.05, { color = hex("D80A0A"), ink = 0.022, inkColor = hex("3A0202") }, 0.1)
			local BONE = { color = hex("F2F2F4"), ink = 0.026, inkColor = hex("3A3A42"), crease = 44 }
			local function R(x, y, z) return hold + V(x, y, z) end
			add(g, Sculpt.shape():tube({ R(0, 0.95, 0), R(0, -2, 0), R(0, -3.35, 0), R(0, -3.45, 0) }, { 0.075, 0.062, 0.05, 0 }, 10), BONE)
			local function face(z, y, o) return R(0.1 - o, y, z) end
			add(g, H.sheet({ { 0.12, 0.86 }, { 0.24, 1.16 }, { 0.16, 1.42 }, { -0.1, 1.5 }, { -0.42, 1.36 }, { -0.86, 1.16 }, { -0.5, 1.08 }, { -0.2, 1.0 }, { -0.08, 0.86 } }, face, { thick = 0.2, step = 3, rings = 2, centre = { -0.04, 1.18 } }), BONE) -- skull and beak
			for _, q in { { { 0.0, 1.02, 0.09 }, { -0.36, 0.86, 0.06 }, { -0.62, 0.92, 0 } }, { { 0.14, 1.36, 0.1 }, { 0.42, 1.68, 0.07 }, { 0.5, 2.1, 0 } }, { { 0.02, 1.44, 0.09 }, { 0.12, 1.84, 0.06 }, { 0.08, 2.24, 0 } }, { { 0.2, 1.1, 0.09 }, { 0.46, 1.02, 0.065 }, { 0.6, 1.2, 0.045 }, { 0.48, 1.34, 0 } } } do -- jaw, horns, the curl behind
				local ctrl = {}
				for i, p in q do ctrl[i] = { hold.X, hold.Y + p[2], hold.Z + p[1], p[3] } end
				local p, r = spline(ctrl, 12)
				add(g, Sculpt.shape():tube(p, r, 8), BONE)
			end
			for s = -1, 1, 2 do add(g, wire({ R(s * 0.108, 1.24, -0.34), R(s * 0.108, 1.3, -0.06) }, 0.034, 5), { color = hex("E00808"), ink = 0 }) end
		end
		return groups, V(2.4, 8.4, 1.6)
	end
	F.add("redglare", { stride = 0.44, glance = 0.7, holds = "R", falls = 0.8,
		rest = { lean = 0.02, yaw = 0.12, look = -0.05, aR = 0.45, oR = 0.42, fR = 0.35, px = 0, py = 0.3, aL = -0.15, oL = 0.5, fL = 0.9, tL = 0.6, wide = 0.09, lR = 0.08, lL = -0.08 },
		up = { aR = 2.4, oR = 0.35, fR = 0.7, px = 0.9, py = 0, yaw = 0.3, lean = 0.12 }, hit = { aR = 1.0, oR = -0.1, fR = 0.1, px = -1.3, py = 0.1, yaw = -0.4, lean = -0.24, back = -0.5, lR = 0.4, sR = -0.3, lL = -0.2 },
		acts = { point = { { 0, {} }, { 0.3, { aL = 1.65, oL = 0.05, tL = 0, fL = 0.0, yaw = -0.3, look = 0, lean = -0.1, aR = 0.2, oR = 0.8, px = 0.4, lL = 0.3, sL = -0.2, lR = -0.2 }, "snap" }, { 1.9, { aL = 1.65, oL = 0.05, tL = 0, fL = 0.0, yaw = -0.3, look = 0, lean = -0.12, aR = 0.2, oR = 0.8, px = 0.4, lL = 0.3, sL = -0.2, lR = -0.2 } }, { 2.4, {} } } },
		fall = { lift = -2.2, lean = -0.3, nod = -0.35, lR = 1.5, sR = -2.2, lL = 0.3, sL = -1.8, aR = 0.8, fR = 0.7, px = 0.1, aL = 0.5, fL = 0.5, oL = 0.1 },
		extra = function(r, P, c, t, dt, go, w)
			local tr, sw = F.trail(r, c, dt, go)
			local step = math.max(c.lR, c.lL, 0)
			P.skirtF = P.hips:Inverse() * A(step * 0.7 - tr * 0.2, 0, sw * 0.4)
			P.skirtB = P.hips:Inverse() * A(math.min(c.lR, c.lL, 0) * 0.6 + tr * 0.4 + 0.012 * math.sin(w), 0, sw * 0.5)
			P.handL = A(0.05 * math.sin(w), 0, 0)
		end })

	------------------------------------------------------------------ DARKLEER
	function F.parts.darkleer()
		local groups, group, add = F.groupsOf()
		local BODY = { color = F.BLACK, ink = 0.045, inkColor = hex("33457E") }
		local BLUE, GREY = flat("0A1EB0"), { color = hex("2C2C30"), ink = 0.02, inkColor = hex("08080A") }
		local HAIR = { color = hex("0A0A0C"), ink = 0.032, inkColor = hex("4A4A52"), crease = 46 }
		local GLOW = { color = hex("FFFFFF"), ink = 0, facing = T.PAPER }
		local b = F.figure(group, add, {
			top = smooth({ { 4.6, 0 }, { 4.61, 0.72 }, { 4.95, 0.74 }, { 5.4, 0.92 }, { 5.95, 1.24 }, { 6.5, 1.44 }, { 6.95, 1.36 }, { 7.25, 0.95 }, { 7.42, 0.5 }, { 7.48, 0.3 }, { 7.485, 0 } }, 2),
			low = smooth({ { 3.85, 0 }, { 3.86, 0.6 }, { 4.15, 0.76 }, { 4.5, 0.78 }, { 4.8, 0.73 }, { 4.9, 0.7 }, { 4.905, 0 } }, 2),
			deep = 0.62, k = 2.5, waist = 4.8, hip = 4.4, trunk = BODY, seat = BODY, sleeve = BODY, thigh = BODY, shin = BODY,
			neck = { { V(0, 7.2, 0.0), V(0, 7.45, -0.1), V(0, 7.75, -0.24) }, { 0.52, 0.42, 0.36 } },
			arms = { R = { { 1.36, 6.72, 0, 0.6 }, { 1.76, 5.95, 0.02, 0.6 }, { 1.98, 5.1, 0.02, 0.4 }, { 2.08, 4.2, -0.06, 0.5 }, { 2.04, 3.3, -0.2, 0.25 } }, L = { { -1.36, 6.72, 0, 0.6 }, { -1.76, 5.95, 0.02, 0.6 }, { -1.98, 5.1, 0.02, 0.4 }, { -2.08, 4.2, -0.06, 0.5 }, { -2.04, 3.3, -0.2, 0.25 } } },
			legs = { R = { { 0.42, 4.25, 0, 0.46 }, { 0.56, 3.4, -0.04, 0.44 }, { 0.62, 2.5, -0.03, 0.29 }, { 0.68, 1.5, 0.08, 0.32 }, { 0.7, 0.45, 0.06, 0.18 } }, L = { { -0.42, 4.25, 0, 0.46 }, { -0.56, 3.4, -0.04, 0.44 }, { -0.62, 2.5, -0.03, 0.29 }, { -0.68, 1.5, 0.08, 0.32 }, { -0.7, 0.45, 0.06, 0.18 } } } })
		local torso, front, back = b.torso, b.front, b.back

		-- the strap of a vest, the chest under it, and blue where one muscle ends and the next begins (05656)
		for s = -1, 1, 2 do
			plate(add, torso, front, { { s * 0.05, 6.72 }, { s * 0.7, 6.9 }, { s * 1.16, 6.6 }, { s * 1.12, 6.1 }, { s * 0.6, 5.82 }, { s * 0.06, 5.98 } }, 0.1, BODY, { s * 0.58, 6.36 })
			seam(add, torso, front, { { s * 1.14, 6.12 }, { s * 0.62, 5.8 }, { s * 0.05, 5.95 } }, 0.05, 0.03, BLUE)
			for i = 0, 1 do seam(add, torso, front, { { s * 0.58, 5.42 - i * 0.34 }, { s * 0.3, 5.36 - i * 0.34 }, { s * 0.04, 5.42 - i * 0.34 } }, 0.012, 0.024, BLUE) end
		end
		seam(add, torso, front, { { 0, 5.9 }, { 0, 4.72 } }, 0.012, 0.022, BLUE)
		do -- a belt with a plate on it
			local rings = {}
			for i, q in { { 4.86, 0.7 }, { 4.88, 0.8 }, { 4.62, 0.82 }, { 4.6, 0.7 } } do
				local pts = {}
				for j = 0, 29 do local a = j / 30 * TAU local e = T.boxy(a, 2.5) pts[j + 1] = V(math.cos(a) * q[2] * e, q[1], math.sin(a) * q[2] * 0.63 * e) end
				rings[i] = { cf = CF(0, q[1], 0), pts = pts }
			end
			add(b.hips, Sculpt.shape():loft(rings, 30), GREY)
			add(b.hips, H.sheet({ { 0.2, 4.92 }, { -0.2, 4.92 }, { -0.24, 4.74 }, { -0.2, 4.56 }, { 0.2, 4.56 }, { 0.24, 4.74 } }, function(x, y, o) return V(x, y, -0.5 - o) end, { thick = 0.08, step = 2, rings = 2 }), { color = hex("8C919C"), ink = 0.02, inkColor = hex("1A1A20") })
		end
		for L, arm in b.arm do
			local s = L == "R" and 1 or -1
			local p = arm.p
			-- the ball of the shoulder over the top of the arm, the fork of the biceps, the long line down the forearm
			add(arm.up, Sculpt.shape():blob(CF(p[1] + V(s * 0.12, 0.1, 0)) * A(math.pi / 2, 0, 0), 0.68, 0.66, 0.6, 20), BODY)
			local function on(i, a, out) return p[i] + V(math.sin(a) * (arm.r[i] + out), 0, -math.cos(a) * (arm.r[i] + out)) end
			add(arm.up, wire({ on(6, -s * 1.3, 0.02), on(7, -s * 0.6, 0.05), on(8, 0, 0.04), on(7, s * 0.7, 0.05), on(6, s * 1.3, 0.03) }, 0.03, 5), BLUE)
			add(arm.up, wire({ on(8, 0, 0.012), on(11, s * 0.2, 0.012), on(14, s * 0.1, 0.012) }, 0.026, 5), BLUE)
			add(arm.low, wire({ on(18, -s * 0.9, 0.012), on(20, -s * 0.2, 0.012), on(24, s * 0.2, 0.012), on(29, 0, 0.012) }, 0.028, 5), BLUE)
			F.band(add, arm.low, arm, 28, 32, 0.07, GREY) -- the wraps on his wrists
			for k = 28, 32, 2 do F.band(add, arm.low, arm, k, k, 0.095, GREY) end
			if L == "R" then
				F.palm(add, group("handR", CF(arm.wrist), "foreR"), arm, 1, 1.9, { { 38, 48, 36 }, { 42, 52, 38 }, { 46, 54, 40 }, { 50, 56, 40 } }, fine)
			else -- his sign, white, on that shoulder and no other
				local c, R = p[1] + V(s * 0.12, 0.1, 0), 0.69
				local face = CFrame.lookAt(c, c + V(-0.5, 0.22, -1))
				local function at(x, y) return face * V(-x, y, -math.sqrt(math.max(R * R - x * x - y * y, 0.01)) - 0.02) end
				for _, q in { { { 0.3, -0.24 }, { 0.0, 0.0 }, { -0.26, 0.26 } }, { { 0.06, 0.26 }, { -0.12, 0.28 }, { -0.28, 0.28 } }, { { -0.28, 0.28 }, { -0.29, 0.12 }, { -0.28, -0.06 } }, { { 0.2, 0.06 }, { 0.06, -0.08 }, { -0.1, -0.26 } } } do
					local pts = {}
					for i, k in q do pts[i] = at(-k[1], k[2]) end
					add(arm.up, wire(pts, 0.05, 6), GLOW)
				end
			end
		end
		for L, leg in b.leg do
			local s = L == "R" and 1 or -1
			F.band(add, leg.low, leg, 24, 32, 0.07, BODY)
			F.band(add, leg.low, leg, 23, 25, 0.12, GREY)
			for i = 0, 1 do F.band(add, leg.up, leg, 15 - i, 15 - i, 0.05, GREY) end
			F.shoe(add, leg.foot, leg.ankle, -s * 0.22, { { 0.36, 0.14, 0.26, 0 }, { 0.22, 0.25, 0.56, 0 }, { 0.0, 0.27, 0.56, 0 }, { -0.34, 0.29, 0.38, 0 }, { -0.7, 0.3, 0.3, 0 }, { -0.98, 0.22, 0.22, 0 }, { -1.12, 0.06, 0.1, 0 } }, BODY)
		end

		------------------------------------------------ his head, hung forward
		local head = group("head", CF(0, 7.65, -0.16), "torso")
		local FACE = smooth({ { 7.34, 0 }, { 7.35, 0.24 }, { 7.45, 0.42 }, { 7.7, 0.53 }, { 8.0, 0.57 }, { 8.35, 0.6 }, { 8.65, 0.58 }, { 8.85, 0.42 }, { 8.93, 0.14 }, { 8.935, 0 } }, 2)
		local Z = -0.34
		add(head, lathe(FACE, 1, 26, Z, 2.7), { color = F.BLACK, ink = 0.03, inkColor = hex("4A4A52") })
		local on = H.on(skin(FACE, 1, 2.7, Z))
		-- the shades: two plates, a bar, white round the edge; the left lens has lost a corner
		for s = -1, 1, 2 do
			local out = s == 1 and { { 0.07, 8.12 }, { 0.47, 8.12 }, { 0.5, 7.98 }, { 0.46, 7.87 }, { 0.1, 7.87 }, { 0.06, 7.98 } } or { { -0.08, 8.12 }, { -0.36, 8.12 }, { -0.4, 8.04 }, { -0.5, 8.04 }, { -0.48, 7.87 }, { -0.1, 7.87 }, { -0.06, 7.98 } }
			local function lens(x, y, o) return on(x, y, o + 0.04) end
			add(head, H.sheet(out, lens, { thick = 0.07, step = 3, rings = 2 }), { color = hex("101014"), ink = 0 })
			local ring = table.clone(out)
			table.insert(ring, out[1])
			add(head, H.stroke(on, ring, 0.026, true, 0.115), GLOW)
			add(head, H.stroke(on, { { s * 0.09, 7.82 }, { s * 0.47, 7.82 } }, 0.012, true, 0.05), GLOW)
			add(head, wire({ on(s * 0.49, 8.0, 0.07), on(s * 0.56, 8.02, 0.02), V(s * 0.6, 8.04, Z + 0.1) }, 0.035, 6), { color = hex("101014"), ink = 0 })
		end
		-- the crack, up out of both lenses to the arrow (05656): not a pair
		for _, q in { { { 0.36, 8.13 }, { 0.38, 8.42 }, { 0.5, 8.42 }, { 0.44, 8.56 }, { 0.36, 8.62 }, { 0.38, 8.74 } }, { { 0.38, 8.42 }, { 0.26, 8.46 }, { 0.24, 8.7 }, { 0.16, 8.82 } }, { { -0.24, 8.13 }, { -0.26, 8.44 }, { -0.14, 8.48 }, { -0.16, 8.66 }, { -0.12, 8.84 } }, { { -0.26, 8.44 }, { -0.44, 8.4 }, { -0.46, 8.5 }, { -0.36, 8.58 }, { -0.4, 8.7 }, { -0.33, 8.78 } } } do add(head, H.stroke(on, q, 0.02, true, 0.012), GLOW) end
		add(head, H.stroke(on, { { 0.0, 8.86 }, { 0.02, 8.64 } }, 0.034, true, 0.014), GLOW)
		add(head, H.stroke(on, { { 0.15, 8.76 }, { 0.02, 8.62 }, { -0.12, 8.74 } }, 0.034, true, 0.014), GLOW)
		for i = 0, 3 do -- teeth
			local x = 0.18 - i * 0.12
			add(head, H.sheet({ { x + 0.055, 7.66 }, { x - 0.055, 7.66 }, { x, 7.57 } }, on, { thick = 0.02, step = 2, rings = 1 }), GLOW)
			if i < 3 then add(head, H.sheet({ { x - 0.115, 7.56 }, { x - 0.005, 7.56 }, { x - 0.06, 7.65 } }, on, { thick = 0.02, step = 2, rings = 1 }), GLOW) end
		end
		for s = -1, 1, 2 do -- the horns: arrows, the whole length of them
			local HB = { { 0.4, "E8320A" }, { 0.75, "F0600A" }, { 1, "F09A0C" } }
			local tip = s == 1 and V(1.62, 10.1, -0.36) or V(-1.74, 10.24, -0.36)
			F.horn(add, head, { { s * 0.38, 8.66, -0.3, 0.17 }, { s * 0.82, 9.04, -0.32, 0.17 }, { s * 1.2, 9.52, -0.34, 0.125 }, { tip.X - s * 0.1, tip.Y - 0.16, -0.36, 0.1 } }, HB)
			local d = (tip - V(s * 1.2, 9.52, -0.34)).Unit
			local n = V(-d.Y, d.X, 0)
			local c = tip - d * 0.14
			add(head, H.sheet({ { 0, 0.3 }, { 0.3, -0.24 }, { 0, -0.1 }, { -0.3, -0.24 } }, function(x, y, o) return c + n * x + d * y + V(0, 0, 0.08 - o) end, { thick = 0.16, step = 3, rings = 2, centre = { 0, 0 } }), { color = hex("F09A0C"), ink = 0.028, inkColor = hex("5A1A04"), crease = 40 })
		end
		-- the hair: straight, black, parted, and never cut
		add(head, F.bell({ { 9.02, 0.42, -0.62, 0.2 }, { 8.84, 0.64, -0.72, 0.42 }, { 8.5, 0.72, -0.36, 0.54 }, { 8.0, 0.74, -0.14, 0.58 }, { 7.6, 0.76, -0.06, 0.58 } }, { n = 44, rows = 9, cap = 0.06, k = 2.4, fold = function(a) return 1 + 0.03 * math.sin(a * 14) end }), HAIR)
		local OUT = V(0, 0, -1)
		for _, q in { { { 0.46, 8.82, -0.7, 0.16 }, { 0.76, 8.5, -0.76, 0.17 }, { 0.82, 7.7, -0.84, 0.17 }, { 0.78, 6.4, -0.98, 0.17 }, { 0.68, 5.2, -1.02, 0.14 }, { 0.68, 4.4, -1.0, 0 } }, { { -0.46, 8.82, -0.7, 0.16 }, { -0.76, 8.5, -0.76, 0.17 }, { -0.81, 7.7, -0.84, 0.17 }, { -0.74, 6.5, -0.98, 0.17 }, { -0.7, 5.5, -1.02, 0.14 }, { -0.62, 4.75, -1.0, 0 } },
			{ { 0.7, 8.5, -0.5, 0.18 }, { 0.84, 7.7, -0.6, 0.19 }, { 0.92, 6.6, -0.92, 0.16 }, { 0.86, 5.7, -0.98, 0 } }, { { -0.7, 8.5, -0.5, 0.18 }, { -0.84, 7.7, -0.6, 0.19 }, { -0.94, 6.8, -0.92, 0.16 }, { -0.98, 5.9, -0.98, 0 } } } do add(head, F.lock(q, OUT, 0.3), HAIR) end
		local mane = group("mane", CF(0, 7.9, 0.4), "head")
		add(mane, F.bell({ { 8.2, 0.7, 0.1, 0.62 }, { 7.2, 0.94, 0.3, 1.1 }, { 6.0, 1.04, 0.7, 1.24 }, { 4.6, 1.0, 0.66, 1.2 }, { 3.6, 0.9, 0.62, 1.12 } }, { n = 48, rows = 12, cap = 0.05, k = 2.4, fold = function(a, y) return 1 + 0.045 * math.sin(a * 13) end, hem = function(a) return -1.1 * (1 - math.abs(math.sin(a * 6.5 + 0.2))) + 0.3 * math.sin(a) end }), HAIR)

		------------------------------------------------ the bow, in his left hand: blue, and strung with light. Its own frame: standing up, -Z the way it shoots
		do
			local arm = b.arm.L
			local hold = arm.wrist + arm.along * 0.55
			local g = group("prop", CF(hold), "foreL")
			F.fist(add, g, hold, V(0, 1, 0), arm.wrist, 1.95, fine, 0.12)
			local BOW, TIP = { color = hex("0A28D8"), ink = 0.034, inkColor = hex("020A4A"), crease = 46 }, { color = hex("2E7CFF"), ink = 0.02, inkColor = hex("020A4A") }
			for s = -1, 1, 2 do
				local p, r = spline({ { hold.X, hold.Y + s * 0.3, hold.Z, 0.16 }, { hold.X, hold.Y + s * 1.0, hold.Z - 0.32, 0.17 }, { hold.X, hold.Y + s * 2.0, hold.Z - 0.18, 0.13 }, { hold.X, hold.Y + s * 2.7, hold.Z + 0.42, 0.085 }, { hold.X, hold.Y + s * 2.95, hold.Z + 0.3, 0 } }, 20)
				add(g, Sculpt.shape():tube(p, r, 8, 0.6), BOW)
				add(g, H.sheet({ { -0.5, 0.84 * s }, { -0.86, 1.3 * s }, { -0.34, 1.5 * s }, { -0.14, 1.2 * s } }, function(z, y, o) return hold + V(0.07 - o, y, z) end, { thick = 0.14, step = 2, rings = 2 }), TIP)
			end
			add(g, Sculpt.shape():tube({ hold + V(0, 0.45, 0), hold, hold - V(0, 0.45, 0) }, { 0.17, 0.13, 0.17 }, 10), GREY)
			local str = group("string", CF(hold + V(0, 0, 0.42)), "prop")
			for s = -1, 1, 2 do add(str, wire({ hold + V(0, 0, 0.42), hold + V(0, s * 2.7, 0.42) }, 0.018, 4), { color = hex("8FC4FF"), ink = 0 }) end
			-- the arrow, there when he draws: 5959's, all head
			local arrow = group("arrow", CF(hold + V(0, 0, 0.42)), "prop")
			add(arrow, wire({ hold + V(0, 0, 0.42), hold + V(0, 0, -1.7) }, 0.05, 6), BOW)
			add(arrow, H.sheet({ { -2.2, 0 }, { -1.5, 0.52 }, { -1.36, 0.36 }, { -1.74, 0 }, { -1.36, -0.36 }, { -1.5, -0.52 } }, function(z, y, o) return hold + V(0.06 - o, y, z) end, { thick = 0.12, step = 3, rings = 1, centre = { -1.94, 0 } }), TIP)
		end
		return groups, V(4.4, 9, 2)
	end
	local AIM = { aL = 1.5, oL = 0.25, fL = 0, aR = 1.45, oR = 0.2, tR = 1.1, fR = 1.5, px = 0, py = 0, yaw = 0.7, look = -0.55, lean = 0, nod = -0.05, tilt = 0, lR = -0.25, lL = 0.3, wide = 0.12 }
	local function but(over) local q = table.clone(AIM) for k, v in over do q[k] = v end return q end
	F.add("darkleer", { stride = 0.36, glance = 0.6, holds = "L", falls = 0.9, swingL = 0.4,
		rest = { lean = -0.16, nod = -0.12, aR = 0.2, oR = 0.14, fR = 0.35, aL = 0.3, oL = 0.2, fL = 0.35, px = 0.25, py = 0.35, wide = 0.1, lR = 0.06, lL = -0.04 },
		up = { aR = 2.6, oR = 0.45, fR = 1.1, yaw = 0.4, lean = 0.16, back = 0.2 }, hit = { aR = 0.85, oR = -0.05, fR = 0.15, yaw = -0.35, lean = -0.45, back = -0.6, lR = 0.4, sR = -0.6, lL = 0.1, sL = -0.4, lift = -0.25 },
		acts = {
			draw = { { 0, {} }, { 0.3, but({ fR = 0.5, aR = 1.6, oR = -0.5 }) }, { 0.8, AIM }, { 6, AIM }, { 6.5, {} } },
			loose = { { 0, AIM }, { 0.07, but({ fR = 1.9, oR = 0.75, back = 0.15 }), "snap" }, { 0.4, but({ fR = 1.6, oR = 0.7 }) }, { 0.9, {} } },
			pound = { { 0, {} }, { 0.45, { aR = 2.9, oR = 0.2, fR = 0.5, aL = 2.7, oL = 0.3, fL = 0.5, px = 1.4, lean = 0.25, nod = 0.2, back = 0.2 } }, { 0.75, { aR = 2.95, oR = 0.2, fR = 0.5, aL = 2.75, oL = 0.3, fL = 0.5, px = 1.4, lean = 0.27, nod = 0.2, back = 0.2 } }, { 0.85, { aR = 0.75, oR = 0, fR = 0.1, aL = 0.7, oL = 0.1, fL = 0.1, px = 1.4, lean = -0.75, nod = 0.2, lift = -0.9, lR = 0.9, sR = -1.5, lL = 0.5, sL = -1.2, back = -0.3 }, "snap" }, { 1.4, { aR = 0.75, fR = 0.1, aL = 0.7, fL = 0.1, px = 1.4, lean = -0.72, lift = -0.9, lR = 0.9, sR = -1.5, lL = 0.5, sL = -1.2 } }, { 2.0, {} } },
			last = { { 0, {} }, { 0.7, but({ fR = 1.2 }) }, { 1.6, AIM }, { 60, but({ lean = 0.02 }) } } },
		fall = { lift = -2.35, lean = -0.6, nod = -0.45, lR = 1.6, sR = -2.3, lL = 1.4, sL = -2.3, aR = 0.75, oR = 0.0, fR = 0.1, aL = 0.75, oL = 0.0, fL = 0.1, px = 1.35, py = 0.4 },
		extra = function(r, P, c, t, dt, go, w)
			local tr, sw = F.trail(r, c, dt, go)
			P.mane = A(-c.nod * 0.7 - c.lean * 0.3 + tr * 0.4 + 0.012 * math.sin(w), 0, sw * 0.6)
			P.handR = A(0.06 * math.sin(w * 0.9), 0, 0)
			local q = (r.act == "draw" or r.act == "last") and math.clamp((t - r.actT - 0.35) / 0.4, 0, 1) or 0
			P.arrow = q > 0.05 and CF(0, 0, 1.0 * q) or CF(0, -400, 0) -- put away under the floor until he wants it
			P.string = CF(0, 0, 0.5 * q)
		end })
end
