--[[ MINDFANG AND DUALSCAR, on the bench in client/Forebears.

MARQUISE SPINNERET MINDFANG (05652 nearly full length, 05648 against the crowd, 05657 her hand, 05656 her foot). Measured off 05652: the hair is half as
wide again as her shoulders and comes down past her waist; the waist is a third of the hair; the skirt of the coat is three times the waist at the floor.
Signature shapes: a storm of brown-black hair with hooks breaking out of its sides; a coat cut close to under the ribs and then all the way out to the
floor, drawn in blue seams with one row of ticks where it buttons; the two eyes, one orange, one red behind glass; the grin with two long teeth.
Breaks: horns, hooks of hair, the split in the coat with a red shoe in it, the arm held out. Asymmetry: one horn hooks over and the other ends in a
pincer; no two eyes alike; her left arm is the one Darkleer made her (05657), grey, in plates, with the white oracle sat in its hand. Attitude: weight
back, chin down, looking up at you: she already knows how this goes.

ORPHANER DUALSCAR (05408, from the collar down; the comic never shows his face). Measured off 05408, 7.5 studs from his collar to the deck there: chest .24 of
that across, waist .17, the cape four times as wide as he is. Signature shapes: a collar of jagged violet blades standing off his neck like coral; the cape,
one huge violet shape thrown out to one side; trousers in pinstripes stuffed into black boots; the blue rifle, a kite of a thing with a barb on the end.
Breaks: collar, cape, fins, zigzag horns, the rifle. Asymmetry: all the cape is on his right, all the rifle on his left. Attitude: shoulders back, fists
closed, posing for somebody who isn't looking. The horns, the fins and the streak in his hair are the ones his descendant has; the two scars are his name. ]]

return function(T, F, H)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, seam, spline, plate, smooth, lerpKeys, wire = T.lathe, T.skin, T.seam, T.spline, T.plate, T.smooth, T.lerpKeys, F.wire
	local hex, shell, fine, flat = F.hex, F.shell, F.fine, F.flat
	local HORNS = { { 0.3, "E8320A" }, { 0.55, "F05A0A" }, { 0.78, "F2860C" }, { 1, "F4B00E" } }
	local WHITE = { color = hex("FFFFFF"), ink = 0, facing = T.PAPER }

	------------------------------------------------------------------ MINDFANG
	function F.parts.mindfang()
		local groups, group, add = F.groupsOf()
		local BLUE, SEAM = { color = hex("0B4C9C"), ink = 0, facing = T.PAPER }, { color = hex("1450E6"), ink = 0, facing = T.PAPER }
		local HAIR, MASK = { color = hex("26221E"), ink = 0.05, inkColor = hex("6A5F54"), crease = 46 }, { color = hex("1A1714"), ink = 0.025, inkColor = hex("6A5F54") }
		local COAT = { color = F.BLACK, ink = 0.04, inkColor = hex("4A5A78") }
		local STEEL, DARK = { color = hex("8C919C"), ink = 0.022, inkColor = hex("2A2C34"), crease = 40 }, { color = hex("3A3D46"), ink = 0.015, inkColor = hex("15161A") }
		local b = F.figure(group, add, {
			top = smooth({ { 4.62, 0 }, { 4.63, 0.44 }, { 4.95, 0.42 }, { 5.25, 0.45 }, { 5.6, 0.56 }, { 5.95, 0.64 }, { 6.25, 0.63 }, { 6.45, 0.5 }, { 6.58, 0.28 }, { 6.64, 0.16 }, { 6.645, 0 } }, 2),
			low = smooth({ { 3.5, 0 }, { 3.51, 0.44 }, { 3.8, 0.66 }, { 4.1, 0.7 }, { 4.4, 0.6 }, { 4.7, 0.47 }, { 4.85, 0.42 }, { 4.855, 0 } }, 2),
			deep = 0.66, k = 2.15, waist = 4.85, hip = 4.3, trunk = COAT, seat = COAT, sleeve = COAT, cuff = COAT, thigh = shell, shin = shell,
			shape = function(p) return p.Z < 0 and V(p.X, p.Y, p.Z - 0.15 * math.exp(-((p.Y - 5.86) / 0.27) ^ 2) * math.exp(-((math.abs(p.X) - 0.28) / 0.25) ^ 2) * math.min(1, -p.Z / 0.2)) or p end,
			neck = { { V(0, 6.4, 0.04), V(0, 6.65, 0.01), V(0, 7.0, -0.04) }, { 0.23, 0.18, 0.19 } },
			arms = { R = { { 0.7, 6.24, 0.02, 0.23 }, { 0.86, 5.6, 0.04, 0.19 }, { 0.95, 4.95, 0.04, 0.165 }, { 0.98, 4.3, -0.02, 0.15 }, { 0.98, 3.72, -0.12, 0.115 } } },
			legs = { R = { { 0.32, 3.95, 0, 0.38 }, { 0.38, 3.1, -0.03, 0.3 }, { 0.42, 2.25, -0.05, 0.215 }, { 0.44, 1.3, 0.03, 0.19 }, { 0.46, 0.45, 0.08, 0.11 } },
				L = { { -0.32, 3.95, 0, 0.38 }, { -0.36, 3.1, -0.05, 0.3 }, { -0.4, 2.25, -0.1, 0.215 }, { -0.42, 1.3, -0.02, 0.19 }, { -0.44, 0.45, 0.04, 0.11 } } } })
		local torso, front = b.torso, b.front

		-- the coat's skirt: gores from the hips to the floor, split up the middle and left of it, brown inside
		local SPLIT = 0.12
		local function gore(a, y) -- folds that open towards the hem, and the split pulled in
			local open = math.clamp((4.2 - y) / 4.2, 0, 1)
			local split = math.clamp((2.75 - y) / 2.2, 0, 1)
			return 1 + 0.055 * open * math.sin(a * 7 + 0.6) - 0.62 * split ^ 0.7 * math.exp(-((a > math.pi and a - TAU or a) - SPLIT) ^ 2 / (0.05 + 0.12 * split))
		end
		local skirt = group("skirt", CF(0, 4.55, 0), "hips")
		local bell, on = F.bell({ { 4.75, 0.47, -0.32, 0.32 }, { 4.4, 0.62, -0.42, 0.44 }, { 3.9, 0.83, -0.56, 0.62 }, { 3.0, 1.14, -0.8, 0.98 }, { 1.8, 1.5, -1.06, 1.45 }, { 0.8, 1.86, -1.28, 1.95 }, { 0.12, 2.14, -1.42, 2.4 } },
			{ n = 72, rows = 16, k = 2.05, fold = gore, hem = function(a) return -0.05 * math.sin(a * 7 + 0.6) end })
		add(skirt, bell, COAT)
		for _, q in { { 0.36, 0.034 }, { 0.74, 0.05 }, { 1.25, 0.034 }, { 2.1, 0.04 }, { -0.42, 0.034 }, { -0.8, 0.055 }, { -1.3, 0.034 }, { -2.1, 0.04 } } do
			local pts = {}
			for i = 0, 22 do local y = 4.62 - 4.4 * i / 22 pts[i + 1] = on(q[1] * (0.75 + 0.25 * i / 22), y, 0.012) end
			add(skirt, wire(pts, q[2], 5), SEAM)
		end
		do -- the edges of the split, and the ticks down one of them where it buttons
			for s = -1, 1, 2 do
				local pts = {}
				for i = 0, 18 do local y = 4.62 - 4.45 * i / 18 pts[i + 1] = on(SPLIT * math.clamp(i / 5, 0, 1) + s * (0.012 + 0.36 * math.clamp((2.75 - y) / 2.2, 0, 1) ^ 0.7), y, 0.016) end
				add(skirt, wire(pts, 0.03, 5), SEAM)
				if s == 1 then for i = 1, 17 do local p = pts[i + 1] add(skirt, wire({ p + V(0.01, 0, -0.012), p + V(0.13, 0.015, -0.0) }, 0.02, 4), SEAM) end end
			end
		end

		-- the bodice: a V of collar with points on it, two arrow-headed curves over a line under the ribs (05652)
		seam(add, torso, front, { { 0.53, 5.36 }, { 0.36, 5.24 }, { 0.16, 5.18 }, { 0, 5.17 }, { -0.16, 5.18 }, { -0.36, 5.24 }, { -0.53, 5.36 } }, 0.01, 0.03, SEAM)
		for s = -1, 1, 2 do
			seam(add, torso, front, { { s * 0.42, 6.44 }, { s * 0.27, 6.15 }, { s * 0.1, 5.88 }, { s * 0.03, 5.6 }, { s * 0.02, 5.2 } }, 0.012, 0.034, SEAM)
			seam(add, torso, front, { { s * 0.27, 6.15 }, { s * 0.33, 5.98 }, { s * 0.12, 5.86 } }, 0.012, 0.024, SEAM)
			local c = {}
			for i = 0, 9 do local th = -0.2 + 2.75 * i / 9 c[i + 1] = { s * (0.33 + 0.17 * math.cos(th)), 5.58 - 0.17 * math.sin(th) } end
			seam(add, torso, front, c, 0.012, 0.026, SEAM)
			local q = c[1]
			plate(add, torso, front, { { q[1] - s * 0.075, q[2] - 0.01 }, { q[1] + s * 0.02, q[2] + 0.13 }, { q[1] + s * 0.07, q[2] - 0.02 } }, 0.02, SEAM, { q[1], q[2] + 0.03 })
			for i = 0, 2 do seam(add, torso, front, { { s * (0.44 - i * 0.055), 6.06 + i * 0.02 }, { s * (0.43 - i * 0.055), 5.95 + i * 0.02 } }, 0.012, 0.014, SEAM) end
			plate(add, torso, front, { { s * 0.12, 6.52 }, { s * 0.4, 6.46 }, { s * 0.52, 6.2 }, { s * 0.3, 6.16 }, { s * 0.1, 5.98 }, { s * 0.03, 6.2 } }, 0.05, COAT, { s * 0.27, 6.3 }) -- the collar's leaves
		end
		F.sign(add, torso, front, "mindfang", 0.3, 5.78, 0.3, 0.02, BLUE, 0.014)

		-- shoulders: a puffed cap over each, cut in points, a blue scroll on it. The left one ends there
		for s = -1, 1, 2 do
			local g = s == 1 and b.arm.R.up or group("armL", CF(-0.7, 6.24, 0.02), "torso")
			local tilt = CF(s * 0.74, 6.2, 0.02) * A(0, 0, s * 0.42)
			local rings = {}
			for i, q in { { 0.36, 0 }, { 0.34, 0.14 }, { 0.22, 0.3 }, { 0.04, 0.37 }, { -0.16, 0.38 }, { -0.3, 0.36 } } do
				local pts = {}
				for j = 0, 23 do local a = j / 24 * TAU pts[j + 1] = tilt * V(math.cos(a) * q[2], q[1] - (i == 6 and 0.16 * math.abs((j / 24 * 7) % 1 * 2 - 1) or 0), math.sin(a) * q[2]) end
				rings[i] = i == 1 and { cf = tilt * CF(0, q[1], 0), rx = 0, ry = 0 } or { cf = tilt * CF(0, q[1], 0), pts = pts }
			end
			add(g, Sculpt.shape():loft(rings, 24), COAT)
			local scroll = {}
			for i = 0, 16 do
				local u = i / 16
				local th, r = 1.2 + u * 6.4, 0.1 * (1 - u * 0.75)
				local x, y = -s * 0.2 + math.cos(th) * r * 1.1, 0.02 + math.sin(th) * r
				scroll[i + 1] = tilt * V(x, y, -math.sqrt(math.max(0.395 ^ 2 - x * x, 0.01)))
			end
			table.insert(scroll, 1, tilt * V(s * 0.3, 0.1, -0.26))
			add(g, wire(scroll, 0.022, 5), SEAM)
			if s == -1 then -- her new arm: a socket, a strut, plates, and the wrist
				local ctrl = { { -0.76, 6.05, 0.02, 0.16 }, { -0.9, 5.55, 0.04, 0.16 }, { -0.96, 5.0, 0.04, 0.13 }, { -0.98, 4.4, -0.02, 0.14 }, { -0.98, 3.8, -0.1, 0.105 } }
				local p, r = spline(ctrl, 32)
				add(g, Sculpt.shape():tube({ p[1], p[9], p[17] }, { 0.085, 0.085, 0.085 }, 10), DARK)
				local fore = group("foreL", CF(p[17]), "armL")
				add(fore, Sculpt.shape():tube({ p[17], p[25], p[33] }, { 0.08, 0.08, 0.08 }, 10), DARK)
				local limb = { p = p, r = r, wrist = p[33], along = (p[33] - p[30]).Unit }
				for i, q in { { 4, 8, 0.02 }, { 10, 14, 0.03 }, { 19, 24, 0.05 }, { 25, 28, 0.03 }, { 29, 32, 0.03 } } do F.band(add, i <= 2 and g or fore, limb, q[1], q[2], q[3], STEEL) end
				add(fore, Sculpt.shape():blob(CF(p[17]) * A(0, math.pi / 2, 0), 0.17, 0.17, 0.2, 16), STEEL)
				add(fore, Sculpt.shape():blob(CF(p[17]) * A(0, math.pi / 2, 0), 0.07, 0.07, 0.24, 12), DARK)
				for k = -1, 1, 2 do add(fore, wire({ p[18] + V(0, 0, -0.17), p[24] + V(k * 0.04, 0, -0.2) }, 0.012, 4), DARK) end
				-- the hand, turned up, and what it was asked to mind
				local hand = group("handL", CF(p[33]), "foreL")
				local at = CFrame.lookAt(p[33], p[33] + limb.along, V(0, 0.2, 1))
				H.hand(add, hand, at, 1, { size = 1.05, length = 1.25, spread = 12, curl = { { 8, 26, 24 }, { 12, 28, 24 }, { 16, 30, 26 }, { 20, 34, 28 } }, thumb = { 58, 30, 24 }, skin = STEEL })
				for f = 1, 4 do add(hand, Sculpt.shape():blob(at * CF(-(0.148 - (f - 1) * 0.099) * 1.05, 0.055, -0.36), 0.045, 0.03, 0.045, 8), DARK) end
				add(hand, Sculpt.shape():blob(at * CF(0, -0.42, -0.36), 0.36, 0.36, 0.36, 24), { color = hex("F4F4F6"), ink = 0.02, inkColor = hex("5C5C66") })
			end
		end
		F.palm(add, group("handR", CF(b.arm.R.wrist), "foreR"), b.arm.R, 1, 1, { { 8, 16, 12 }, { 14, 22, 16 }, { 24, 30, 20 }, { 34, 38, 24 } }, fine)
		F.band(add, b.arm.R.low, b.arm.R, 28, 31, 0.05, COAT)
		F.band(add, b.arm.R.low, b.arm.R, 27, 28, 0.056, SEAM)

		-- her shoes: red, with a point and a heel (05656)
		for L, g in b.leg do F.shoe(add, g.foot, g.ankle, L == "R" and -0.16 or 0.2, { { 0.3, 0.1, 0.2, 0.0 }, { 0.2, 0.14, 0.5, 0.0 }, { 0.0, 0.15, 0.52, 0.1 }, { -0.3, 0.16, 0.24, 0.05 }, { -0.62, 0.15, 0.13, 0.0 }, { -0.82, 0.09, 0.09, 0.0 }, { -0.98, 0.01, 0.05, 0.0 } },
			{ color = hex("D8080E"), ink = 0.03, inkColor = hex("4A0206"), crease = 50 }) end

		------------------------------------------------ her head
		local head = group("head", CF(0, 6.9, 0), "torso")
		local FACE = smooth({ { 6.66, 0 }, { 6.67, 0.06 }, { 6.76, 0.18 }, { 6.94, 0.36 }, { 7.15, 0.47 }, { 7.4, 0.54 }, { 7.7, 0.57 }, { 7.95, 0.54 }, { 8.12, 0.38 }, { 8.18, 0.12 }, { 8.185, 0 } }, 2)
		add(head, lathe(FACE, 0.95, 26, -0.05, 2.2), MASK)
		local on2 = H.on(skin(FACE, 0.95, 2.2, -0.05))
		local function mark(pts, opts, out, c) add(head, H.sheet(pts, function(x, y, o) return on2(x, y, o + (out or 0)) end, { thick = 0.03, step = 3, rings = 2, centre = c }), opts) end
		mark({ { 0.07, 7.36 }, { 0.2, 7.5 }, { 0.36, 7.66 }, { 0.47, 7.84 }, { 0.42, 7.62 }, { 0.3, 7.45 }, { 0.16, 7.35 } }, SEAM, 0, { 0.26, 7.5 }) -- the shadow over each eye, then the eye
		mark({ { 0.09, 7.33 }, { 0.2, 7.43 }, { 0.35, 7.53 }, { 0.38, 7.47 }, { 0.26, 7.36 }, { 0.14, 7.3 } }, { color = hex("F6A21A"), ink = 0, facing = T.PAPER }, 0.02, { 0.24, 7.42 })
		add(head, Sculpt.shape():blob(CF(on2(0.235, 7.41, 0.055)), 0.024, 0.05, 0.012, 10), { color = F.BLACK, ink = 0 })
		mark({ { -0.07, 7.4 }, { -0.22, 7.56 }, { -0.4, 7.64 }, { -0.53, 7.68 }, { -0.44, 7.55 }, { -0.42, 7.44 }, { -0.2, 7.34 } }, SEAM, 0, { -0.27, 7.5 })
		mark({ { -0.08, 7.33 }, { -0.14, 7.42 }, { -0.28, 7.49 }, { -0.41, 7.48 }, { -0.44, 7.42 }, { -0.34, 7.33 }, { -0.18, 7.28 } }, { color = hex("F00C10"), ink = 0, facing = T.PAPER }, 0.024, { -0.27, 7.39 })
		add(head, H.stroke(on2, { { 0.29, 7.19 }, { 0.2, 7.09 }, { 0.06, 7.04 }, { -0.08, 7.05 }, { -0.2, 7.1 }, { -0.32, 7.08 } }, 0.02, false, 0.012), WHITE)
		mark({ { 0.235, 7.13 }, { 0.17, 7.09 }, { 0.2, 6.91 } }, WHITE, 0.01) mark({ { -0.09, 7.07 }, { -0.17, 7.1 }, { -0.15, 6.9 } }, WHITE, 0.01)

		-- horns: one hooks over, the other ends in a pincer
		F.horn(add, head, { { 0.34, 8.0, 0.02, 0.14 }, { 0.5, 8.45, 0.03, 0.135 }, { 0.72, 8.85, 0.02, 0.115 }, { 0.72, 9.2, -0.02, 0.085 }, { 0.44, 9.3, -0.05, 0.05 }, { 0.24, 9.1, -0.06, 0 } }, HORNS)
		F.horn(add, head, { { -0.34, 8.0, 0.02, 0.14 }, { -0.47, 8.4, 0.02, 0.13 }, { -0.52, 8.72, 0.0, 0.14 }, { -0.76, 8.94, -0.02, 0.1 }, { -0.8, 9.22, -0.04, 0.055 }, { -0.62, 9.42, -0.05, 0 } }, HORNS)
		F.horn(add, head, { { -0.51, 8.62, 0.0, 0.11 }, { -0.38, 8.84, 0.0, 0.085 }, { -0.32, 9.08, -0.02, 0.05 }, { -0.42, 9.3, -0.04, 0 } }, { { 0.4, "F2860C" }, { 1, "F4B00E" } }, nil, 12)

		-- the hair: a crown of it, a fall down her back, and hooks out of both
		local cap = F.bell({ { 8.32, 0.42, -0.42, 0.5 }, { 8.12, 0.74, -0.6, 0.86 }, { 7.8, 0.98, -0.5, 1.06 }, { 7.35, 1.12, -0.3, 1.14 }, { 6.8, 1.2, -0.06, 1.16 }, { 6.2, 1.26, 0.16, 1.14 } }, { n = 60, rows = 12, cap = 0.12, k = 2.1,
			fold = function(a, y) return 1 + 0.07 * math.sin(a * 11 + math.sin(y * 2.1)) end, hem = function(a) return (math.cos(a) > 0.5 and 1.5 or 0) * math.clamp((math.cos(a) - 0.5) * 3, 0, 1) - 0.5 * math.abs(math.sin(a * 5.5)) end })
		add(head, cap, HAIR)
		local FR, UPW = V(0, 0.1, -1), V(0, 1, -0.6)
		for _, q in { { { 0.0, 8.05, -0.5, 0.2 }, { 0.2, 7.86, -0.68, 0.17 }, { 0.44, 7.6, -0.66, 0.1 }, { 0.62, 7.3, -0.62, 0 } }, { { -0.05, 8.05, -0.5, 0.22 }, { -0.28, 7.9, -0.68, 0.18 }, { -0.56, 7.66, -0.62, 0.1 }, { -0.68, 7.2, -0.6, 0 } },
			{ { 0.55, 7.8, -0.42, 0.24 }, { 0.72, 7.2, -0.5, 0.24 }, { 0.7, 6.55, -0.6, 0.17 }, { 0.56, 5.9, -0.68, 0 } }, { { -0.55, 7.8, -0.42, 0.24 }, { -0.76, 7.1, -0.5, 0.25 }, { -0.7, 6.3, -0.62, 0.18 }, { -0.42, 5.8, -0.72, 0.1 }, { -0.3, 6.0, -0.78, 0 } },
			{ { 0.5, 8.1, 0, 0.3 }, { 1.0, 8.3, 0, 0.2 }, { 1.3, 8.62, 0, 0 } }, { { -0.6, 8.1, 0, 0.3 }, { -1.05, 8.4, 0, 0.18 }, { -1.02, 8.86, 0, 0 } } } do add(head, F.lock(q, FR), HAIR) end
		local mane = group("mane", CF(0, 7.3, 0.5), "head")
		local fall = F.bell({ { 7.5, 0.9, 0.2, 1.1 }, { 6.6, 1.3, 0.22, 1.3 }, { 5.6, 1.5, 0.3, 1.42 }, { 4.6, 1.42, 0.4, 1.46 }, { 3.9, 1.2, 0.5, 1.4 } }, { n = 60, rows = 14, cap = 0.05, k = 2.2,
			fold = function(a, y) return 1 + 0.075 * math.sin(a * 9 + 1.2 * math.sin(y * 1.3)) end, hem = function(a) return -1.7 * (1 - math.abs(math.sin(a * 4.5 + 0.4))) ^ 1.3 + 0.55 + 0.35 * math.sin(a) end })
		add(mane, fall, HAIR)
		local side = { hookA = group("hookA", CF(1.0, 7.0, 0.5), "mane"), hookB = group("hookB", CF(-1.0, 7.0, 0.5), "mane"), hookC = group("hookC", CF(1.0, 5.2, 0.7), "mane"), hookD = group("hookD", CF(-1.0, 5.2, 0.7), "mane") }
		for _, q in { { "hookA", { 0.8, 7.3, 0.4, 0.4 }, { 1.45, 7.36, 0.35, 0.28 }, { 1.86, 7.72, 0.3, 0.13 }, { 1.72, 8.06, 0.3, 0 } }, { "hookA", { 1.0, 6.7, 0.5, 0.4 }, { 1.7, 6.5, 0.42, 0.26 }, { 2.15, 6.72, 0.4, 0 } },
			{ "hookB", { -0.8, 7.4, 0.4, 0.38 }, { -1.5, 7.5, 0.35, 0.26 }, { -2.0, 7.34, 0.3, 0 } }, { "hookB", { -1.0, 6.7, 0.5, 0.42 }, { -1.72, 6.36, 0.42, 0.3 }, { -2.16, 6.5, 0.38, 0.15 }, { -2.06, 6.86, 0.36, 0 } },
			{ "hookC", { 1.1, 5.7, 0.6, 0.46 }, { 1.72, 5.2, 0.55, 0.3 }, { 2.2, 5.1, 0.5, 0 } }, { "hookC", { 1.0, 4.7, 0.8, 0.44 }, { 1.5, 4.0, 0.75, 0.3 }, { 1.44, 3.4, 0.7, 0.14 }, { 1.12, 3.3, 0.7, 0 } },
			{ "hookD", { -1.1, 5.8, 0.6, 0.46 }, { -1.76, 5.4, 0.55, 0.32 }, { -2.06, 4.9, 0.5, 0.15 }, { -1.84, 4.62, 0.5, 0 } }, { "hookD", { -1.0, 4.6, 0.8, 0.44 }, { -1.4, 3.8, 0.75, 0.3 }, { -1.85, 3.36, 0.72, 0 } } } do
			add(side[q[1]], F.lock({ table.unpack(q, 2) }, FR), HAIR)
		end
		for _, q in { { { 0.2, 8.2, 0.3, 0.3 }, { 0.1, 8.56, 0.5, 0.2 }, { 0.3, 8.8, 0.7, 0 } }, { { -0.3, 8.2, 0.5, 0.3 }, { -0.5, 8.45, 0.9, 0.2 }, { -0.3, 8.5, 1.3, 0 } } } do add(head, F.lock(q, UPW), HAIR) end
		return groups, V(2.6, 8.4, 2)
	end
	F.add("mindfang", { stride = 0.42, glance = 0.8, falls = 0.9, swingL = 0.35,
		rest = { lean = 0.05, nod = -0.1, tilt = 0.07, roll = -0.03, aR = 0.1, oR = 0.34, fR = 0.5, aL = 0.5, oL = 0.16, fL = 1.15, lR = 0.1, lL = -0.08, wide = 0.05 },
		up = { aR = 2.5, oR = 0.5, fR = 0.9, yaw = 0.35, lean = 0.1, look = -0.2, open = 0.25 }, hit = { aR = 0.75, oR = -0.15, fR = 0.1, yaw = -0.4, lean = -0.3, back = -0.5, lL = 0.35, sL = -0.3, open = 0.1 },
		acts = { gaze = { { 0, {} }, { 0.35, { lean = 0.12, nod = 0.1, tilt = 0, look = 0, aR = 0.5, oR = 0.9, fR = 0.6, aL = 1.5, oL = 0.3, fL = 0.9, lift = 0.35, open = 0.7 } },
			{ 2.3, { lean = -0.12, nod = -0.05, tilt = 0, look = 0, aR = 0.8, oR = 1.0, fR = 0.5, aL = 1.7, oL = 0.2, fL = 0.7, lift = 0.45, open = 0.9 } }, { 2.9, {} } } },
		fall = { lift = -2.2, lean = -0.3, nod = -0.6, lR = 1.5, sR = -2.2, lL = 1.2, sL = -2.3, aR = 0.5, oR = 0.1, fR = 0.3, aL = 0.6, fL = 1.0 },
		extra = function(r, P, c, t, dt, go, w)
			local tr, sw, op = F.trail(r, c, dt, go)
			P.skirt = P.hips:Inverse() * A(tr * 0.5, 0, sw * 0.5 + 0.012 * math.sin(w))
			P.handR, P.handL = A(0.08 * math.sin(w * 1.1), 0, 0), A(0.15, 0, 0)
			P.mane = A(tr * 0.6 - c.nod * 0.6 + op * 0.18 + 0.015 * math.sin(w * 0.9), 0, sw * 0.6)
			for i, n in { "hookA", "hookB", "hookC", "hookD" } do P[n] = A(tr * 0.3, 0, (i % 2 == 1 and 1 or -1) * (op * 0.45 + 0.05 * math.sin(w * 1.2 + i * 1.7)) + sw * 0.4) end
		end })

	------------------------------------------------------------------ DUALSCAR
	function F.parts.dualscar()
		local groups, group, add = F.groupsOf()
		local CAPE, VEST, COLLAR = { color = hex("4B0052"), ink = 0.045, inkColor = hex("1C0020"), crease = 44 }, { color = hex("6A006E"), ink = 0.03, inkColor = hex("22002A"), crease = 50 }, { color = hex("5C0062"), ink = 0.032, inkColor = hex("1C0020"), crease = 40 }
		local STRIPE, GOLD = flat("6A0A70"), { color = hex("F2DC00"), ink = 0.016, inkColor = hex("5E4E00") }
		local RIFLE, RDARK = { color = hex("1C2CF0"), ink = 0.03, inkColor = hex("060A4A"), crease = 40 }, { color = hex("0E1690"), ink = 0.02, inkColor = hex("060A4A"), crease = 40 }
		local b = F.figure(group, add, {
			top = smooth({ { 4.9, 0 }, { 4.91, 0.56 }, { 5.2, 0.56 }, { 5.6, 0.64 }, { 6.05, 0.8 }, { 6.5, 0.88 }, { 6.8, 0.82 }, { 7.0, 0.58 }, { 7.12, 0.32 }, { 7.18, 0.18 }, { 7.185, 0 } }, 2),
			low = smooth({ { 4.15, 0 }, { 4.16, 0.5 }, { 4.4, 0.62 }, { 4.75, 0.62 }, { 5.05, 0.56 }, { 5.2, 0.54 }, { 5.205, 0 } }, 2),
			deep = 0.6, k = 2.4, waist = 5.1, hip = 4.7, trunk = shell, seat = shell, sleeve = shell, thigh = shell, shin = shell,
			neck = { { V(0, 6.95, 0.04), V(0, 7.25, 0.01), V(0, 7.6, -0.03) }, { 0.28, 0.23, 0.24 } },
			arms = { R = { { 0.92, 6.72, 0.02, 0.27 }, { 1.1, 6.0, 0.06, 0.235 }, { 1.18, 5.3, 0.08, 0.19 }, { 1.2, 4.65, 0.0, 0.18 }, { 1.2, 4.05, -0.1, 0.13 } }, L = { { -0.92, 6.72, 0.02, 0.27 }, { -1.1, 6.0, 0.06, 0.235 }, { -1.18, 5.3, 0.08, 0.19 }, { -1.2, 4.65, 0.0, 0.18 }, { -1.2, 4.05, -0.1, 0.13 } } },
			legs = { R = { { 0.36, 4.6, 0, 0.37 }, { 0.42, 3.65, -0.03, 0.34 }, { 0.46, 2.7, -0.03, 0.25 }, { 0.48, 1.6, 0.04, 0.24 }, { 0.5, 0.5, 0.06, 0.16 } }, L = { { -0.36, 4.6, 0, 0.37 }, { -0.42, 3.65, -0.03, 0.34 }, { -0.46, 2.7, -0.03, 0.25 }, { -0.48, 1.6, 0.04, 0.24 }, { -0.5, 0.5, 0.06, 0.16 } } } })
		local torso, front, back = b.torso, b.front, b.back

		-- the waistcoat: a yoke with a zigzag through it, cut away over the ribs, two points at the bottom (05408)
		plate(add, torso, front, { { 0.7, 6.82 }, { 0.3, 6.96 }, { 0, 6.86 }, { -0.3, 6.96 }, { -0.7, 6.82 }, { -0.78, 6.4 }, { -0.7, 6.02 }, { -0.36, 6.06 }, { 0, 5.98 }, { 0.36, 6.06 }, { 0.7, 6.02 }, { 0.78, 6.4 } }, 0.055, VEST, { 0, 6.45 })
		for _, y in { 6.5, 6.34 } do
			local pts = {}
			for i = 0, 10 do pts[i + 1] = { 0.7 - i * 0.14, y + (i % 2 == 0 and 0.05 or -0.05) } end
			seam(add, torso, front, pts, 0.06, 0.028, { color = F.BLACK, ink = 0 })
		end
		for s = -1, 1, 2 do
			plate(add, torso, front, { { s * 0.62, 5.62 }, { s * 0.3, 5.7 }, { s * 0.24, 5.5 }, { s * 0.12, 5.0 }, { s * 0.3, 4.86 }, { s * 0.55, 4.95 }, { s * 0.6, 5.25 } }, 0.05, VEST, { s * 0.42, 5.3 })
			seam(add, torso, front, { { s * 0.34, 6.06 }, { s * 0.27, 5.86 }, { s * 0.3, 5.7 } }, 0.05, 0.045, VEST)
			plate(add, torso, back, { { s * 0.74, 6.8 }, { s * 0.06, 6.9 }, { s * 0.06, 5.0 }, { s * 0.54, 5.0 }, { s * 0.6, 5.7 } }, 0.05, VEST, { s * 0.36, 6.0 })
			local flap = {} -- its tails over the hips
			for i, q in { { 0.58, 5.12 }, { 0.12, 5.12 }, { 0.1, 4.72 }, { 0.3, 4.36 }, { 0.5, 4.7 }, { 0.62, 4.5 } } do flap[i] = { s * q[1], q[2] } end
			plate(add, b.hips, b.lap, flap, 0.055, VEST, { s * 0.36, 4.86 })
		end
		F.sign(add, torso, front, "dualscar", 0, 5.62, 0.3, 0.022, flat("C050E0"), 0.02)

		-- pinstripes, down to the boots
		for L, leg in b.leg do
			for _, part in { { leg.up, 2, 17 }, { leg.low, 17, 24 } } do
				for k = 0, 9 do
					local a, pts = k / 10 * TAU, {}
					for i = part[2], part[3] do table.insert(pts, leg.p[i] + V(math.cos(a), 0, math.sin(a)) * (leg.r[i] + 0.004)) end
					add(part[1], wire(pts, 0.026, 4), STRIPE)
				end
			end
			local s = L == "R" and 1 or -1
			local cuff = {} -- the boot's turned-down top
			for i, q in { { 0.24, 2.36 }, { 0.36, 2.3 }, { 0.35, 1.96 }, { 0.27, 1.9 } } do
				local ring = {}
				for j = 0, 21 do local a = j / 22 * TAU ring[j + 1] = V(leg.p[24].X + math.cos(a) * q[1], q[2] - (i == 3 and 0.12 * math.max(0, -math.sin(a)) or 0), leg.p[24].Z + math.sin(a) * q[1]) end
				cuff[i] = { cf = CF(leg.p[24].X, q[2], leg.p[24].Z), pts = ring }
			end
			add(leg.low, Sculpt.shape():loft(cuff, 22), shell)
			F.band(add, leg.low, leg, 31, 32, 0.05, GOLD)
			F.shoe(add, leg.foot, leg.ankle, -s * 0.24, { { 0.32, 0.12, 0.3, 0 }, { 0.2, 0.2, 0.62, 0 }, { 0.0, 0.21, 0.6, 0.03 }, { -0.3, 0.22, 0.36, 0.02 }, { -0.66, 0.23, 0.26, 0 }, { -0.98, 0.16, 0.2, 0 }, { -1.14, 0.03, 0.08, 0 } }, shell)
		end

		-- a gold chain, a bangle on each wrist, a ring on each hand
		do
			local pts = {}
			for i = 0, 16 do local a = -1.5 + 3 * i / 16 local q = front(math.sin(a) * 0.52, 7.0 - 0.3 * math.cos(a) ^ 2) pts[i + 1] = q + V(0, 0, -0.075) end
			add(torso, wire(pts, 0.036, 6), GOLD)
		end
		for L, arm in b.arm do
			local s, zig = L == "R" and 1 or -1, {}
			for i = 0, 24 do local a = i / 24 * TAU zig[i + 1] = arm.p[29] + V(math.cos(a) * (arm.r[29] + 0.02), (i % 2 == 0 and 0.045 or -0.045), math.sin(a) * (arm.r[29] + 0.02)) end
			add(arm.low, wire(zig, 0.03, 5), GOLD)
			if L == "R" then -- the left one is made with the rifle
				local hand = group("handR", CF(arm.wrist), "foreR")
				local at = F.fist(add, hand, arm.wrist + arm.along * 0.32, V(0.1, 0, -1), arm.wrist, 1.15, fine, 0.12)
				add(hand, wire({ at * V(-0.16, 0.12, 0.1), at * V(-0.2, 0, 0.1), at * V(-0.16, -0.12, 0.1) }, 0.03, 5), GOLD)
			end
			-- a leaf of violet over each shoulder
			for i, q in { { 0.02, 0.5, 0.36 }, { 0.12, 0.34, 0.3 } } do
				add(torso, F.lock({ { s * 0.55, 7.06 - q[1], 0.0, 0.3 }, { s * 0.95, 7.0 - q[1], 0.0, q[3] }, { s * 1.24, 6.72 - q[1], 0, 0.2 }, { s * (1.4 + i * 0.02), 6.62 - q[1] + q[2] * 0.3, 0, 0 } }, V(0, 1, 0.1), 0.3), COLLAR)
			end
		end

		-- the collar: blades of it, all round but the front (05408)
		for _, q in { { 0.42, 0.3, 1.55, 8.02, 0.02 }, { 0.5, 0.1, 1.96, 7.4, -0.2 }, { 0.46, 0.36, 1.42, 8.78, 0.3 }, { 0.3, 0.46, 0.9, 8.9, 0.62 }, { 0.1, 0.5, 0.26, 8.5, 0.9 } } do
			for s = -1, 1, 2 do
				local k = s == 1 and 1 or 0.93
				add(torso, F.lock({ { s * q[1], 6.86, q[2], 0.26 }, { s * (q[1] * 0.4 + q[3] * 0.5) * k, 7.34, q[2] * 0.8 + q[5] * 0.2, 0.25 }, { s * q[3] * 0.84 * k, 7.0 + (q[4] - 7) * 0.72, q[2] * 0.4 + q[5] * 0.6, 0.15 }, { s * q[3] * k, q[4], q[5], 0 } }, V(-s * 0.2, 0.2, -1), 0.28), COLLAR)
			end
		end

		-- the cape: off both shoulders and all away to his right, long enough to lie on the deck
		local cape = group("cape", CF(0.1, 6.9, 0.36), "torso")
		local tail = group("tail", CF(0.6, 3.6, 0.95), "cape")
		local function folds(t, y) return 0.1 * math.sin(t * 9 + 0.6) * math.clamp((7.2 - y) / 4, 0.1, 1) end
		add(cape, F.cape({ { 7.02, 0.78, -0.74, 0.2, 0.42 }, { 6.7, 1.06, -0.92, 0.22, 0.56 }, { 6.0, 1.7, -0.98, 0.34, 0.76 }, { 5.0, 2.42, -0.96, 0.42, 0.98 }, { 4.2, 2.86, -0.92, 0.46, 1.14 }, { 3.4, 3.12, -0.9, 0.5, 1.28 } }, { n = 30, fold = folds }), CAPE)
		add(tail, F.cape({ { 3.62, 3.08, -0.88, 0.5, 1.24 }, { 2.6, 3.3, -0.92, 0.56, 1.4 }, { 1.4, 3.5, -1.0, 0.64, 1.6 }, { 0.5, 3.72, -1.1, 0.7, 1.86 }, { 0.1, 3.9, -1.2, 0.72, 2.2 } }, { n = 30, fold = folds, hem = function(t) return 0.1 + 0.16 * math.sin(t * 7) + (t > 0.7 and 0.3 or 0) end }), CAPE)

		------------------------------------------------ his head: what his descendant has, and the two scars
		local head = group("head", CF(0, 7.5, 0), "torso")
		local FACE = smooth({ { 7.3, 0 }, { 7.31, 0.09 }, { 7.42, 0.27 }, { 7.62, 0.42 }, { 7.85, 0.5 }, { 8.15, 0.56 }, { 8.45, 0.57 }, { 8.7, 0.5 }, { 8.86, 0.3 }, { 8.9, 0.1 }, { 8.905, 0 } }, 2)
		add(head, lathe(FACE, 1, 26, -0.04, 2.3), shell)
		local on = H.on(skin(FACE, 1, 2.3, -0.04))
		local function mark(pts, opts, out, c) add(head, H.sheet(pts, function(x, y, o) return on(x, y, o + (out or 0)) end, { thick = 0.03, step = 3, rings = 2, centre = c }), opts) end
		for s = -1, 1, 2 do
			mark({ { s * 0.08, 8.08 }, { s * 0.2, 8.17 }, { s * 0.42, 8.26 }, { s * 0.36, 8.12 }, { s * 0.22, 8.05 } }, { color = hex("F6B41A"), ink = 0, facing = T.PAPER }, 0, { s * 0.24, 8.13 })
			add(head, Sculpt.shape():blob(CF(on(s * 0.23, 8.12, 0.034)), 0.03, 0.042, 0.01, 10), { color = hex("6A006E"), ink = 0 })
			add(head, H.stroke(on, { { s * 0.05, 8.2 }, { s * 0.24, 8.27 }, { s * 0.46, 8.36 } }, 0.03, false, 0.01), { color = F.LINE, ink = 0 })
			-- a fin where an ear would be
			local function fin(u, y, o) return V(s * (0.48 + u * 0.8), y, -0.06 + u * 0.24 + o) end
			add(head, H.sheet({ { 0, 8.42 }, { 0.34, 8.56 }, { 0.92, 8.74 }, { 0.6, 8.36 }, { 0.95, 8.22 }, { 0.54, 8.06 }, { 0.66, 7.8 }, { 0.3, 7.86 }, { 0, 7.9 } }, fin, { thick = 0.05, step = 2, rings = 2, centre = { 0.24, 8.2 } }), { color = hex("3A0040"), ink = 0.024, inkColor = hex("8A3A90"), crease = 40 })
			for _, q in { { 0.86, 8.68 }, { 0.88, 8.22 }, { 0.6, 7.84 } } do add(head, wire({ fin(0.06, 8.18, -0.012), fin(q[1], q[2], -0.012) }, 0.014, 4), flat("A050B0")) end
		end
		for i = 0, 1 do add(head, H.stroke(on, { { 0.36 - i * 0.15, 8.56 }, { 0.14 - i * 0.15, 8.16 }, { -0.1 - i * 0.15, 7.74 } }, 0.034, false, 0.03), flat("C878D8")) end -- one and two
		add(head, H.stroke(on, { { 0.2, 7.58 }, { 0.06, 7.64 }, { -0.1, 7.62 }, { -0.24, 7.54 } }, 0.02, false, 0.012), { color = hex("9A9AA2"), ink = 0 })
		mark({ { 0.14, 7.62 }, { 0.09, 7.63 }, { 0.11, 7.52 } }, WHITE, 0.01) mark({ { -0.13, 7.61 }, { -0.18, 7.59 }, { -0.16, 7.5 } }, WHITE, 0.01)
		-- hair swept back off his brow, the violet streak through the middle of it
		local HAIR = { color = hex("121014"), ink = 0.045, inkColor = hex("54505C"), crease = 44 }
		add(head, F.bell({ { 9.02, 0.36, -0.36, 0.5 }, { 8.8, 0.62, -0.58, 0.7 }, { 8.5, 0.68, -0.34, 0.8 }, { 8.1, 0.62, 0.02, 0.8 }, { 7.6, 0.5, 0.14, 0.66 } }, { n = 40, rows = 9, cap = 0.08, k = 2.2, fold = function(a) return 1 + 0.05 * math.sin(a * 9) end, hem = function(a) return -0.2 * math.abs(math.sin(a * 4)) end }), HAIR)
		for i, q in { { { 0.0, 8.7, -0.5, 0.17 }, { 0.02, 9.12, -0.5, 0.17 }, { 0.0, 9.36, -0.02, 0.13 }, { 0.05, 9.3, 0.6, 0 } }, { { 0.26, 8.66, -0.5, 0.18 }, { 0.34, 9.0, -0.4, 0.17 }, { 0.42, 9.16, 0.1, 0.12 }, { 0.5, 9.04, 0.7, 0 } }, { { -0.26, 8.66, -0.5, 0.18 }, { -0.33, 9.02, -0.42, 0.17 }, { -0.4, 9.2, 0.05, 0.12 }, { -0.5, 9.12, 0.66, 0 } },
			{ { 0.5, 8.5, -0.3, 0.17 }, { 0.68, 8.62, 0.1, 0.17 }, { 0.72, 8.5, 0.6, 0.1 }, { 0.7, 8.6, 1.0, 0 } }, { { -0.5, 8.5, -0.3, 0.17 }, { -0.68, 8.6, 0.1, 0.17 }, { -0.74, 8.46, 0.6, 0.1 }, { -0.74, 8.52, 1.0, 0 } } } do
			add(head, F.lock(q, V(0, 1, -0.5)), i == 1 and { color = hex("6A006E"), ink = 0.04, inkColor = hex("22002A"), crease = 44 } or HAIR)
		end
		for s = -1, 1, 2 do -- the horns: a bolt of lightning each
			F.horn(add, head, { { s * 0.4, 8.72, 0, 0.15 }, { s * 0.72, 9.16, 0.02, 0.145 }, { s * 1.0, 9.3, 0.02, 0.13 }, { s * 0.98, 9.72, 0.0, 0.115 }, { s * 1.24, 9.98, 0, 0.085 }, { s * 1.2, 10.34, -0.02, 0.045 }, { s * 1.34, 10.62, -0.04, 0 } }, HORNS, nil, 30)
		end

		------------------------------------------------ the rifle, in his left hand. Its own frame: -Y the muzzle, -Z the top of it
		do
			local arm = b.arm.L
			local hold = arm.wrist + arm.along * 0.32
			local g = group("prop", CF(hold), "foreL")
			F.fist(add, g, hold, V(0, 1, 0), arm.wrist, 1.15, fine, 0.12)
			local function R(x, y, z) return hold + V(x, y, z) end
			local function side(pts, thick, opts, c) add(g, H.sheet(pts, function(z, y, o) return R(thick / 2 - o, y, z) end, { thick = thick, step = 2, rings = 2, centre = c }), opts) end
			side({ { -0.16, 0.5 }, { 0.1, 0.42 }, { 0.3, 0.9 }, { 0.52, 1.5 }, { 0.06, 1.62 }, { -0.1, 1.1 } }, 0.2, RIFLE, { 0.12, 1.1 }) -- the stock
			side({ { -0.34, 0.6 }, { -0.1, 0.62 }, { 0.12, 0.3 }, { 0.2, -0.5 }, { 0.62, -1.02 }, { 0.12, -0.92 }, { 0.0, -1.5 }, { -0.28, -1.5 }, { -0.42, -0.4 } }, 0.28, RIFLE, { -0.12, -0.4 }) -- the body, with the long fin under it
			add(g, Sculpt.shape():tube({ R(0, -1.4, -0.14), R(0, -2.2, -0.14), R(0, -3.0, -0.14) }, { 0.1, 0.075, 0.07 }, 10), RIFLE)
			add(g, Sculpt.shape():loft({ { cf = CF(R(0, -2.86, -0.14)) * A(math.pi / 2, 0, 0), rx = 0.07, ry = 0.07 }, { cf = CF(R(0, -3.0, -0.14)) * A(math.pi / 2, 0, 0), rx = 0.24, ry = 0.3 }, { cf = CF(R(0, -3.3, -0.14)) * A(math.pi / 2, 0, 0), rx = 0.17, ry = 0.24 }, { cf = CF(R(0, -3.86, -0.14)) * A(math.pi / 2, 0, 0), rx = 0, ry = 0 } }, 6), RIFLE) -- the barb
			add(g, Sculpt.shape():tube({ R(0, 0.5, -0.66), R(0, 0.36, -0.66), R(0, 0.3, -0.66), R(0, -0.76, -0.66), R(0, -0.82, -0.66), R(0, -1.02, -0.66) }, { 0.15, 0.15, 0.095, 0.095, 0.15, 0.15 }, 14), RDARK) -- the sight
			for _, y in { 0.1, -0.56 } do add(g, wire({ R(0, y, -0.6), R(0, y, -0.34) }, 0.05, 6), RDARK) end
			for i = 0, 2 do add(g, wire({ R(-0.15, -0.1 - i * 0.26, -0.3), R(-0.15, -0.26 - i * 0.26, 0.02) }, 0.022, 4), flat("8AA0FF")) add(g, wire({ R(0.15, -0.1 - i * 0.26, -0.3), R(0.15, -0.26 - i * 0.26, 0.02) }, 0.022, 4), flat("8AA0FF")) end
		end
		return groups, V(3, 9, 2)
	end
	-- px 0 has the muzzle straight down; half a turn less puts it level in front of him
	local LEVEL = 1.57
	F.add("dualscar", { stride = 0.42, glance = 1, holds = "L", falls = 0.8, swingL = 0.3,
		rest = { lean = 0.06, nod = 0.08, aR = -0.05, oR = 0.26, fR = 0.25, aL = 0.1, oL = 0.22, fL = 0.3, px = 0.5, py = 0.5, wide = 0.1, lR = 0.1, lL = -0.06 },
		up = { aL = -0.5, oL = 0.7, fL = 0.9, yaw = -0.5, lean = 0.08, px = 1.2, py = -0.9, look = 0.2, open = 0.2 }, hit = { aL = 1.1, oL = 0.1, fL = 0.1, yaw = 0.5, lean = -0.25, back = -0.5, px = 1.5, py = 0.7, lR = 0.4, sR = -0.3, open = 0.5 },
		acts = {
			aim = { { 0, {} }, { 0.25, { aL = 1.35, oL = -0.2, fL = 0.35, aR = 1.25, oR = -0.45, fR = 0.5, px = LEVEL, py = 0, yaw = 0.25, lean = -0.03, look = 0, nod = 0, tilt = 0.12, lR = 0.3, sR = -0.15, lL = -0.25 } },
				{ 1.7, { aL = 1.35, oL = -0.2, fL = 0.35, aR = 1.25, oR = -0.45, fR = 0.5, px = LEVEL, py = 0, yaw = 0.25, lean = -0.03, look = 0, nod = 0, tilt = 0.12, lR = 0.3, sR = -0.15, lL = -0.25 } }, { 2.2, {} } },
			kick = { { 0, { aL = 1.35, oL = -0.2, fL = 0.35, aR = 1.25, oR = -0.45, fR = 0.5, px = LEVEL, py = 0, yaw = 0.25 } }, { 0.06, { aL = 1.65, oL = -0.1, fL = 0.7, aR = 1.5, oR = -0.3, fR = 0.8, px = LEVEL + 0.4, back = 0.45, lean = 0.2, yaw = 0.25, open = 0.8 }, "snap" }, { 0.5, { aL = 1.0, fL = 0.4, aR = 0.8, px = 1.2, py = 0.2 } }, { 0.9, {} } },
			call = { { 0, {} }, { 0.4, { aR = 2.9, oR = 0.25, fR = 0.1, lean = 0.15, nod = 0.3, look = 0, open = 0.8 } }, { 1.7, { aR = 2.95, oR = 0.2, fR = 0.05, lean = 0.17, nod = 0.32, look = 0, open = 1 } }, { 2.2, {} } } },
		fall = { lift = -2.4, lean = -0.4, nod = -0.5, lR = 1.6, sR = -2.3, lL = 0.4, sL = -1.9, aR = 0.7, fR = 0.4, aL = 0.4, px = 0.9, py = 0.4 },
		extra = function(r, P, c, t, dt, go, w)
			local tr, sw, op = F.trail(r, c, dt, go)
			local wind = 0.05 * math.sin(w * 1.1) + 0.03 * math.sin(w * 2.3)
			P.cape = A(tr * 0.7 + op * 0.3, 0, sw * 0.4 + 0.1 * op + wind * 0.5)
			P.tail = A(tr * 0.9 + op * 0.45 + wind, 0, sw * 0.4 + op * 0.12 + wind * 0.8)
		end })
end
