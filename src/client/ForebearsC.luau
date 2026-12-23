--[[ THE GRAND HIGHBLOOD AND THE SUMMONER, on the bench in client/Forebears.

THE GRAND HIGHBLOOD (05414, on his throne, looking straight at you). Measured off 05414: the face is a sixth of the width of the hair and a third of the
shoulders; the arms are longer than the whole of the body above the belt; the thighs as wide as the chest. Signature shapes: the hair, a black sunburst with a
dozen long hooked arms to it; two orange horns that wander up out of it; the small skull painted in the middle of all that; a collar ribbed like a squeezebox.
Breaks: hair, horns, arms that hang past his knees. Asymmetry: the arms of the hair never match; the paint has run on one side. Attitude: still. He has all
night, and he fills the room by sitting in it.

THE SUMMONER (05658, in the air over the city). Measured off 05658, along the slant of him: the wings are three quarters of his height to a side; the horns half
of it, out past his elbows before they turn up; the waist a third of the shoulders. Signature shapes: four tan wings like a moth's, drawn round in brown, a curl
trailing off each side; bull's horns; a red crest; red lacing up both trouser legs. Breaks: everything: he is mostly outline. Asymmetry: the left wing sits lower;
one horn turns in and the other straight up; the lance hangs from one hand. Attitude: never quite landed. The comic doesn't show his eyes: they are the
eyes every grown troll there has. ]]

return function(T, F, H)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, seam, spline, plate, smooth, wire = T.lathe, T.skin, T.seam, T.spline, T.plate, T.smooth, F.wire
	local hex, shell, fine, flat = F.hex, F.shell, F.fine, F.flat

	------------------------------------------------------------------ THE GRAND HIGHBLOOD
	function F.parts.highblood()
		local groups, group, add = F.groupsOf()
		local BODY = { color = F.BLACK, ink = 0.055, inkColor = hex("4A3A6A") }
		local RIB, DEEP = { color = hex("4C1A94"), ink = 0.02, inkColor = hex("14042C"), crease = 60 }, { color = hex("1E0638"), ink = 0.04, inkColor = hex("5C2CA0"), crease = 44 }
		local MARK = flat("5A22A8")
		local HAIR = { color = hex("08080A"), ink = 0.055, inkColor = hex("443C54"), crease = 46 }
		local b = F.figure(group, add, {
			top = smooth({ { 6.9, 0 }, { 6.91, 0.96 }, { 7.4, 0.98 }, { 8.1, 1.12 }, { 9.0, 1.42 }, { 9.8, 1.6 }, { 10.3, 1.42 }, { 10.62, 0.9 }, { 10.8, 0.5 }, { 10.88, 0.3 }, { 10.885, 0 } }, 2),
			low = smooth({ { 5.75, 0 }, { 5.76, 0.9 }, { 6.1, 1.16 }, { 6.6, 1.14 }, { 7.0, 1.0 }, { 7.15, 0.95 }, { 7.155, 0 } }, 2),
			deep = 0.62, k = 2.4, waist = 7.05, hip = 6.4, trunk = BODY, seat = BODY, sleeve = BODY, thigh = BODY, shin = BODY,
			neck = { { V(0, 10.5, 0), V(0, 11.0, -0.08), V(0, 11.5, -0.2) }, { 0.55, 0.42, 0.42 } },
			arms = { R = { { 1.62, 10.0, 0, 0.56 }, { 2.02, 8.7, 0.1, 0.46 }, { 2.2, 7.35, 0.1, 0.36 }, { 2.26, 5.95, -0.04, 0.36 }, { 2.2, 4.6, -0.3, 0.25 } }, L = { { -1.62, 10.0, 0, 0.56 }, { -2.02, 8.7, 0.1, 0.46 }, { -2.2, 7.35, 0.1, 0.36 }, { -2.26, 5.95, -0.04, 0.36 }, { -2.2, 4.6, -0.3, 0.25 } } },
			legs = { R = { { 0.64, 6.2, 0, 0.74 }, { 0.84, 5.0, -0.06, 0.74 }, { 0.94, 3.6, -0.06, 0.56 }, { 1.0, 2.1, 0.04, 0.62 }, { 1.04, 0.75, 0.08, 0.5 } }, L = { { -0.64, 6.2, 0, 0.74 }, { -0.84, 5.0, -0.06, 0.74 }, { -0.94, 3.6, -0.06, 0.56 }, { -1.0, 2.1, 0.04, 0.62 }, { -1.04, 0.75, 0.08, 0.5 } } } })
		local torso, front = b.torso, b.front

		do -- the collar: nine ribs from his chin to his shoulders, split down the front, a fringe under the last (05414)
			local function round(y, r, out) -- a third of the way round each side, and on round the back
				local pts = {}
				for i = 0, 30 do local a = 0.06 + (TAU - 0.12) * i / 30 local e = T.boxy(a, 2.2) pts[i + 1] = V(math.sin(a) * (r + out) * e, y - 0.12 * math.max(0, math.cos(a)), -math.cos(a) * (r * 0.68 + out) * e - 0.02) end
				return pts
			end
			local rings = {}
			for i, q in { { 9.55, 1.3 }, { 9.6, 1.66 }, { 10.1, 1.5 }, { 10.55, 1.08 }, { 10.95, 0.66 }, { 11.0, 0.4 } } do
				local pts = {}
				for j = 0, 35 do local a = j / 36 * TAU local e = T.boxy(a, 2.2) pts[j + 1] = V(math.sin(a) * q[2] * e, q[1] - 0.12 * math.max(0, math.cos(a)), -math.cos(a) * q[2] * 0.68 * e - 0.02) end
				rings[i] = { cf = CF(0, q[1], 0), pts = pts }
			end
			add(torso, Sculpt.shape():loft(rings, 36), { color = hex("0E0418"), ink = 0.04, inkColor = hex("5C2CA0") })
			for i = 0, 8 do
				local y = 9.68 + i * 0.155
				add(torso, wire(round(y, T.lerpKeys({ { 9.6, 1.66 }, { 10.1, 1.5 }, { 10.55, 1.08 }, { 10.95, 0.66 } }, y), 0.02), 0.052, 5), RIB)
			end
			for i = 0, 40 do local a = -1.75 + 3.5 * i / 40 local e = T.boxy(a, 2.2) local x, z = math.sin(a) * 1.63 * e, -math.cos(a) * 1.63 * 0.68 * e - 0.03 local y = 9.58 - 0.12 * math.max(0, math.cos(a)) add(torso, wire({ V(x, y, z), V(x * 0.985, y - 0.24 - 0.04 * math.sin(i * 2.4), z * 0.985) }, 0.026, 4), RIB) end
		end
		F.sign(add, torso, front, "highblood", 0, 8.62, 0.78, 0.046, MARK, 0.02)
		-- the hem of the shirt, dark violet, cut to a point (05414's middle)
		plate(add, b.hips, b.lap, { { 0.72, 7.1 }, { 0, 7.12 }, { -0.72, 7.1 }, { -0.9, 6.5 }, { -0.46, 5.98 }, { 0, 5.84 }, { 0.46, 5.98 }, { 0.9, 6.5 } }, 0.09, DEEP, { 0, 6.5 })
		seam(add, b.hips, b.lap, { { 0.86, 6.62 }, { 0.2, 6.6 }, { -0.1, 6.64 }, { -0.86, 6.6 } }, 0.1, 0.022, MARK)

		-- the trousers: rings drawn all over them, no two of a size
		local seed = Random.new(612)
		for L, leg in b.leg do
			local s = L == "R" and 1 or -1
			for _, part in { { leg.up, 3, 16 }, { leg.low, 18, 30 } } do
				for n = 0, part[2] == 3 and 15 or 13 do
					local i = part[2] + 1 + (part[3] - part[2] - 2) * ((n * 0.618) % 1)
					local a, rad, pts = n / 7 * TAU + seed:NextNumber(-0.2, 0.2), ({ 0.24, 0.1, 0.17, 0.07, 0.2, 0.13 })[n % 6 + 1], {}
					for k = 0, 14 do
						local th = k / 14 * TAU
						local j = math.clamp(i + math.cos(th) * rad / 0.19, part[2], part[3])
						local f = math.min(math.floor(j), 32)
						local p, r = leg.p[f]:Lerp(leg.p[f + 1], j - f), leg.r[f] + (leg.r[f + 1] - leg.r[f]) * (j - f)
						local w = a + math.sin(th) * rad / r
						pts[k + 1] = p + V(math.sin(w), 0, -math.cos(w)) * (r + 0.012)
					end
					add(part[1], wire(pts, 0.026, 4), MARK)
				end
			end
			F.band(add, leg.low, leg, 30, 32, 0.08, DEEP)
			F.shoe(add, leg.foot, leg.ankle, -s * 0.26, { { 0.6, 0.2, 0.36, 0 }, { 0.4, 0.42, 0.86, 0 }, { 0.0, 0.46, 0.84, 0 }, { -0.5, 0.46, 0.6, 0 }, { -1.1, 0.5, 0.5, 0 }, { -1.6, 0.4, 0.42, 0 }, { -1.86, 0.12, 0.2, 0 } }, BODY)
		end
		for L, arm in b.arm do
			local s = L == "R" and 1 or -1
			for k = 0, 6 do F.band(add, arm.low, arm, 23 + k, 23 + k, 0.075 - k * 0.004, RIB) end -- striped bands on both forearms
			F.palm(add, group("hand" .. L, CF(arm.wrist), "fore" .. L), arm, s, 2.3, { { 22, 34, 28 }, { 28, 38, 30 }, { 34, 42, 32 }, { 40, 46, 34 } }, { color = F.BLACK, ink = 0.03, inkColor = hex("4A3A6A") })
		end

		------------------------------------------------ his head: a skull in grease paint
		local head = group("head", CF(0, 11.2, -0.12), "torso")
		local Z = -0.3
		local FACE = smooth({ { 10.95, 0 }, { 10.96, 0.16 }, { 11.1, 0.4 }, { 11.4, 0.58 }, { 11.75, 0.68 }, { 12.15, 0.74 }, { 12.55, 0.72 }, { 12.85, 0.52 }, { 12.98, 0.2 }, { 12.985, 0 } }, 2)
		add(head, lathe(FACE, 1, 28, Z, 2.3), { color = F.BLACK, ink = 0.03, inkColor = hex("443C54") })
		local on = H.on(skin(FACE, 1, 2.3, Z))
		local function mark(pts, opts, out, c) add(head, H.sheet(pts, function(x, y, o) return on(x, y, o + (out or 0)) end, { thick = 0.035, step = 3, rings = 3, centre = c }), opts) end
		local PAINT, VOID = flat("8E8A98"), { color = hex("050506"), ink = 0, facing = T.PAPER }
		mark({ { 0, 12.2 }, { 0.1, 12.5 }, { 0.3, 12.4 }, { 0.52, 12.44 }, { 0.62, 12.16 }, { 0.72, 12.0 }, { 0.6, 11.86 }, { 0.44, 11.62 }, { 0.42, 11.3 }, { 0.24, 11.12 }, { 0, 11.08 }, { -0.26, 11.12 }, { -0.42, 11.32 }, { -0.45, 11.62 }, { -0.62, 11.86 }, { -0.72, 12.02 }, { -0.6, 12.2 }, { -0.5, 12.46 }, { -0.3, 12.42 }, { -0.1, 12.5 } }, PAINT, 0, { 0, 11.8 })
		for s = -1, 1, 2 do
			mark({ { s * 0.09, 11.92 }, { s * 0.2, 12.12 }, { s * 0.42, 12.22 }, { s * 0.58, 12.08 }, { s * 0.5, 11.88 }, { s * 0.28, 11.8 } }, VOID, 0.03, { s * 0.34, 12.0 })
			add(head, Sculpt.shape():blob(CF(on(s * 0.32, 11.99, 0.07)), 0.05, 0.05, 0.02, 10), { color = hex("E8A21A"), ink = 0, facing = T.PAPER }) -- far back in there
			mark({ { s * 0.02, 11.74 }, { s * 0.08, 11.86 }, { s * 0.12, 11.68 } }, VOID, 0.03, { s * 0.08, 11.75 })
			add(head, H.stroke(on, s == 1 and { { 0.12, 12.44 }, { 0.2, 12.62 }, { 0.14, 12.78 }, { 0.3, 12.86 } } or { { -0.12, 12.44 }, { -0.18, 12.6 }, { -0.3, 12.72 }, { -0.24, 12.88 } }, 0.04, false, 0.012), PAINT)
		end
		add(head, H.stroke(on, { { 0.4, 11.5 }, { 0.2, 11.42 }, { 0, 11.4 }, { -0.2, 11.42 }, { -0.42, 11.52 } }, 0.028, false, 0.045), VOID)
		for i = -4, 4 do add(head, H.stroke(on, { { i * 0.082, 11.56 - 0.006 * i * i }, { i * 0.076, 11.24 } }, 0.017, false, 0.042), VOID) end
		for _, q in { { -0.33, 11.34, 0.46 }, { -0.24, 11.16, 0.3 }, { 0.3, 11.2, 0.16 } } do local p = on(q[1], q[2], 0.02) add(head, wire({ p, p - V(0, q[3] * 0.5, -0.05), p - V(0, q[3], -0.12) }, 0.024, 5), PAINT) end -- where it has run
		local HB = { { 0.25, "F03A08" }, { 0.6, "F4560A" }, { 1, "F8880E" } }
		F.horn(add, head, { { 0.42, 12.66, -0.42, 0.21 }, { 0.72, 13.2, -0.5, 0.22 }, { 1.06, 13.7, -0.46, 0.21 }, { 1.0, 14.2, -0.42, 0.2 }, { 1.34, 14.75, -0.42, 0.18 }, { 1.36, 15.3, -0.4, 0.14 }, { 1.2, 15.9, -0.36, 0 } }, HB, nil, 34)
		F.horn(add, head, { { -0.42, 12.66, -0.42, 0.21 }, { -0.76, 13.15, -0.5, 0.22 }, { -1.1, 13.66, -0.46, 0.21 }, { -1.12, 14.2, -0.42, 0.2 }, { -1.4, 14.65, -0.42, 0.18 }, { -1.36, 15.25, -0.4, 0.14 }, { -1.62, 15.8, -0.36, 0 } }, HB, nil, 34)

		-- the hair: a black sun
		local OUT = V(0, 0.05, -1)
		add(head, F.bell({ { 14.3, 1.0, -0.42, 1.0 }, { 13.8, 1.8, -0.62, 1.5 }, { 13.0, 2.3, -0.4, 1.7 }, { 12.0, 2.5, -0.04, 1.8 }, { 11.0, 2.4, 0.3, 1.75 }, { 10.2, 2.1, 0.62, 1.65 } }, { n = 64, rows = 12, cap = 0.2, k = 2.05, fold = function(a, y) return 1 + 0.09 * math.sin(a * 9 + math.sin(y * 1.4)) end, hem = function(a) return -1.0 * (1 - math.abs(math.sin(a * 6))) end }), HAIR)
		for _, q in { { { 0.02, 13.5, -0.6, 0.3 }, { 0.16, 13.1, -0.96, 0.24 }, { 0.12, 12.72, -1.1, 0.12 }, { 0.26, 12.46, -1.12, 0 } }, { { -0.2, 13.5, -0.6, 0.3 }, { -0.34, 13.14, -0.96, 0.22 }, { -0.5, 12.84, -1.04, 0.11 }, { -0.46, 12.56, -1.1, 0 } }, { { 0.4, 13.4, -0.55, 0.28 }, { 0.6, 13.0, -0.88, 0.2 }, { 0.74, 12.6, -0.96, 0 } }, { { -0.5, 13.4, -0.55, 0.28 }, { -0.74, 13.0, -0.86, 0.2 }, { -0.78, 12.56, -0.94, 0 } }, { { 0.8, 13.1, -0.5, 0.42 }, { 1.06, 12.3, -0.66, 0.36 }, { 0.94, 11.5, -0.76, 0 } }, { { -0.8, 13.1, -0.5, 0.42 }, { -1.06, 12.4, -0.66, 0.38 }, { -1.0, 11.4, -0.78, 0 } } } do add(head, F.lock(q, OUT), HAIR) end
		-- its arms, in four hinged lots: { angle round from straight up, how long, how thick, how it hooks }
		for lot, set in {
			{ { 6, 2.5, 0.5, -0.8 }, { 20, 3.4, 0.52, 1.1 }, { 35, 3.2, 0.56, -1.0 }, { 49, 4.4, 0.6, 1.4 }, { 62, 3.6, 0.56, -1.1 }, { 74, 5.0, 0.62, 1.5 } },
			{ { 86, 4.2, 0.6, -1.2 }, { 97, 5.3, 0.64, 1.6 }, { 110, 4.2, 0.6, -1.0 }, { 122, 5.0, 0.62, 1.5 }, { 136, 3.8, 0.56, -1.0 }, { 150, 3.6, 0.54, 1.0 } },
			{ { -13, 3.1, 0.5, -1.0 }, { -28, 3.0, 0.54, 0.9 }, { -43, 4.6, 0.6, -1.5 }, { -57, 3.6, 0.56, 1.1 }, { -70, 4.7, 0.6, -1.4 } },
			{ { -82, 5.5, 0.64, -1.7 }, { -94, 4.1, 0.58, 1.1 }, { -106, 5.0, 0.62, -1.4 }, { -119, 4.0, 0.58, 1.0 }, { -132, 4.7, 0.58, -1.3 }, { -148, 3.4, 0.54, 0.9 } } } do
			local g = group("ray" .. lot, CF((lot <= 2 and 1 or -1) * 0.9, lot % 2 == 1 and 13.2 or 12.0, 0.4), "head")
			for i, q in set do
				local a = math.rad(q[1])
				local d, n = V(math.sin(a), math.cos(a), 0), V(math.cos(a), -math.sin(a), 0)
				local function at(f, w) local p = V(0, 12.4, 0.2 + (i % 3) * 0.32) + d * (1.0 + q[2] * f) + n * q[4] * f * f * 1.1 return { p.X, p.Y, p.Z - f * 0.3, w } end
				add(g, F.lock({ at(0, q[3] * 1.2), at(0.22, q[3]), at(0.45, q[3] * 0.62), at(0.68, q[3] * 0.32), at(0.86, q[3] * 0.15), at(1, 0) }, OUT, 0.5), HAIR)
			end
		end
		return groups, V(4.6, 13, 3)
	end
	local TALL = { lean = 0, nod = 0, look = 0, tilt = 0, aR = -0.05, oR = 0.25, fR = 0.1, aL = -0.05, oL = 0.25, fL = 0.1, open = 0.7 }
	F.add("highblood", { stride = 0.26, glance = 0.35, falls = 1.4,
		rest = { lean = -0.1, nod = -0.06, tilt = 0.05, aR = 0.1, oR = 0.16, fR = 0.25, aL = 0.14, oL = 0.14, fL = 0.3, wide = 0.08, lR = 0.05, lL = -0.04 },
		up = { aR = 2.9, oR = 0.35, fR = 0.6, aL = 0.6, oL = 0.5, yaw = 0.35, lean = 0.2, open = 0.5 }, hit = { aR = 0.95, oR = -0.1, fR = 0.05, aL = -0.2, oL = 0.4, yaw = -0.35, lean = -0.55, back = -0.8, lR = 0.55, sR = -0.7, lL = -0.1, sL = -0.4, lift = -0.4, open = 0.2 },
		acts = {
			still = { { 0, {} }, { 0.5, TALL }, { 30, TALL } },
			laugh = { { 0, TALL }, { 0.3, { lean = 0.3, nod = 0.35, look = 0, tilt = 0, aR = 0.5, oR = 1.1, fR = 0.6, aL = 0.5, oL = 1.1, fL = 0.6, open = 1 } }, { 3.0, { lean = 0.34, nod = 0.38, look = 0, tilt = 0, aR = 0.6, oR = 1.2, fR = 0.6, aL = 0.6, oL = 1.2, fL = 0.6, open = 1 } }, { 3.6, {} } } },
		fall = { lift = -3.3, lean = -0.45, nod = -0.6, lR = 1.6, sR = -2.3, lL = 1.4, sL = -2.3, aR = 0.5, fR = 0.2, oR = 0.1, aL = 0.5, fL = 0.2, oL = 0.1 },
		extra = function(r, P, c, t, dt, go, w)
			local tr, sw, op = F.trail(r, c, dt, go, 0.7)
			local ha = r.act == "laugh" and math.sin((t - r.actT) * 17) * 0.06 or 0
			P.torso *= A(ha, 0, 0)
			P.head *= A(ha * 1.4, 0, 0)
			for i = 1, 4 do
				local d, low = i <= 2 and 1 or -1, i % 2 == 0
				P["ray" .. i] = A(tr * 0.3, 0, d * ((low and 0.16 or -0.1) * op + 0.028 * math.sin(w * 0.8 + i * 1.9)) + sw * 0.4)
			end
			P.handR, P.handL = A(0.05 * math.sin(w * 0.7), 0, 0), A(0.05 * math.sin(w * 0.7 + 1), 0, 0)
		end })

	------------------------------------------------------------------ THE SUMMONER
	function F.parts.summoner()
		local groups, group, add = F.groupsOf()
		local BODY = { color = F.BLACK, ink = 0.036, inkColor = hex("6A5844") }
		local WING, RIM = { color = hex("D7BD94"), ink = 0, facing = T.PAPER }, { color = hex("8A5600"), ink = 0 }
		local RED, SIGN = flat("E8140C"), flat("C47A08")
		local b = F.figure(group, add, {
			top = smooth({ { 5.45, 0 }, { 5.46, 0.44 }, { 5.75, 0.45 }, { 6.1, 0.56 }, { 6.5, 0.74 }, { 6.9, 0.84 }, { 7.2, 0.8 }, { 7.42, 0.54 }, { 7.54, 0.28 }, { 7.6, 0.17 }, { 7.605, 0 } }, 2),
			low = smooth({ { 4.65, 0 }, { 4.66, 0.4 }, { 4.9, 0.52 }, { 5.2, 0.53 }, { 5.5, 0.47 }, { 5.65, 0.44 }, { 5.655, 0 } }, 2),
			deep = 0.6, k = 2.3, waist = 5.6, hip = 5.15, trunk = BODY, seat = BODY, sleeve = BODY, thigh = BODY, shin = BODY,
			neck = { { V(0, 7.4, 0.03), V(0, 7.68, 0.01), V(0, 8.0, -0.03) }, { 0.26, 0.21, 0.22 } },
			arms = { R = { { 0.88, 7.12, 0, 0.25 }, { 1.06, 6.4, 0.06, 0.225 }, { 1.14, 5.7, 0.08, 0.18 }, { 1.16, 5.0, -0.02, 0.175 }, { 1.14, 4.36, -0.14, 0.125 } }, L = { { -0.88, 7.12, 0, 0.25 }, { -1.06, 6.4, 0.06, 0.225 }, { -1.14, 5.7, 0.08, 0.18 }, { -1.16, 5.0, -0.02, 0.175 }, { -1.14, 4.36, -0.14, 0.125 } } },
			legs = { R = { { 0.29, 5.0, 0, 0.33 }, { 0.35, 4.0, -0.04, 0.31 }, { 0.38, 2.95, -0.03, 0.225 }, { 0.4, 1.75, 0.06, 0.215 }, { 0.42, 0.55, 0.06, 0.14 } }, L = { { -0.29, 5.0, 0, 0.33 }, { -0.35, 4.0, -0.04, 0.31 }, { -0.38, 2.95, -0.03, 0.225 }, { -0.4, 1.75, 0.06, 0.215 }, { -0.42, 0.55, 0.06, 0.14 } } } })
		local torso, front = b.torso, b.front

		-- a short jacket, open; his sign on the shirt between; two belts, one of them loose
		for s = -1, 1, 2 do
			plate(add, torso, front, { { s * 0.26, 7.42 }, { s * 0.6, 7.3 }, { s * 0.8, 6.9 }, { s * 0.68, 6.36 }, { s * 0.52, 5.98 }, { s * 0.4, 6.08 }, { s * 0.42, 6.6 }, { s * 0.34, 7.0 } }, 0.07, BODY, { s * 0.56, 6.72 })
			seam(add, torso, front, { { s * 0.27, 7.4 }, { s * 0.35, 7.0 }, { s * 0.43, 6.6 }, { s * 0.41, 6.1 } }, 0.078, 0.016, SIGN)
			add(torso, F.lock({ { s * 0.5, 7.42, 0.05, 0.22 }, { s * 0.95, 7.5, 0.05, 0.22 }, { s * 1.22, 7.3, 0.04, 0.12 }, { s * 1.42, 7.36, 0.04, 0 } }, V(0, 1, 0), 0.35), BODY)
		end
		F.sign(add, torso, front, "summoner", 0, 6.74, 0.52, 0.034, SIGN, 0.016)
		for k, q in { { 5.42, 0.52, 0 }, { 5.2, 0.6, 0.2 } } do
			local pts = {}
			for i = 0, 30 do local a = i / 30 * TAU local e = T.boxy(a, 2.3) pts[i + 1] = V(math.sin(a) * q[2] * e, q[1] - q[3] * math.sin(a), -math.cos(a) * q[2] * 0.63 * e) end
			add(b.hips, wire(pts, k == 1 and 0.05 or 0.04, 6), { color = hex("3A2410"), ink = 0.014, inkColor = hex("8A5600") })
		end
		add(b.hips, H.sheet({ { 0.12, 5.5 }, { -0.12, 5.5 }, { -0.12, 5.34 }, { 0.12, 5.34 } }, function(x, y, o) return V(x, y, -0.37 - o) end, { thick = 0.05, step = 2, rings = 1 }), { color = hex("D8A020"), ink = 0.014, inkColor = hex("4A2C00") })

		for L, leg in b.leg do -- red lacing, hip to boot, up the front of both (05658)
			local s = L == "R" and 1 or -1
			for i = 4, 27 do
				if i == 17 or i % 2 == 1 then continue end
				local p, r = leg.p[i], leg.r[i] + 0.014
				local function at(x, y) return p + V(x, y, -math.sqrt(math.max(r * r - x * x, 0))) end
				add(i < 17 and leg.up or leg.low, wire({ at(-0.12, 0.06), at(0, 0), at(0.12, 0.06) }, 0.036, 5), RED)
			end
			F.band(add, leg.low, leg, 25, 32, 0.06, BODY)
			F.band(add, leg.low, leg, 24, 25, 0.1, { color = hex("3A2410"), ink = 0.014, inkColor = hex("8A5600") })
			F.shoe(add, leg.foot, leg.ankle, -s * 0.16, { { 0.28, 0.1, 0.24, 0 }, { 0.17, 0.18, 0.58, 0 }, { -0.02, 0.19, 0.57, 0.02 }, { -0.32, 0.2, 0.3, 0.01 }, { -0.68, 0.19, 0.19, 0 }, { -0.96, 0.12, 0.14, 0 }, { -1.12, 0.02, 0.05, 0 } }, BODY)
		end
		F.palm(add, group("handR", CF(b.arm.R.wrist), "foreR"), b.arm.R, 1, 1.12, { { 12, 22, 16 }, { 18, 26, 18 }, { 24, 32, 22 }, { 30, 36, 24 } }, fine)
		for _, arm in b.arm do F.band(add, arm.low, arm, 24, 31, 0.035, BODY) for k = 25, 30, 2 do F.band(add, arm.low, arm, k, k, 0.05, { color = hex("3A2410"), ink = 0.01, inkColor = hex("8A5600") }) end end

		------------------------------------------------ the wings: two a side, and a curl trailing off (05658)
		for s = -1, 1, 2 do
			local L = s == 1 and "R" or "L"
			local k, low = s == 1 and 1 or 0.95, s == 1 and 0 or -0.14
			local over, under = group("wing" .. L, CF(s * 0.2, 6.95 + low, 0.42), "torso"), group("hind" .. L, CF(s * 0.2, 6.75 + low, 0.46), "torso")
			local function plane(z) return function(x, y, o) return V(s * (0.2 + x * k), 6.95 + low + y * k, z + 0.03 * x * x * 0.6 + 0.1 * math.sin(x * 1.1) + o - 0.03) end end
			local function wing(g, z, pts, centre, veins)
				local map = plane(z)
				-- round the corners the comic rounds: a Catmull-Rom through them, keeping the tips
				local out = {}
				for i, q in pts do
					local n = #pts
					local p0, p1, p2, p3 = pts[(i - 2) % n + 1], q, pts[i % n + 1], pts[(i + 1) % n + 1]
					for j = 0, 3 do
						local u = j / 4
						local function c(d)
							local a, e = q[3] and 0 or (p2[d] - p0[d]) / 2, p2[3] and 0 or (p3[d] - p1[d]) / 2
							return p1[d] * (2 * u ^ 3 - 3 * u ^ 2 + 1) + a * (u ^ 3 - 2 * u ^ 2 + u) + p2[d] * (3 * u ^ 2 - 2 * u ^ 3) + e * (u ^ 3 - u ^ 2)
						end
						table.insert(out, { c(1), c(2) })
					end
				end
				add(g, H.sheet(out, map, { thick = 0.05, step = 1, rings = 4, centre = centre }), WING)
				local edge = {}
				for i, q in out do edge[i] = map(q[1], q[2], 0.025) end
				table.insert(edge, edge[1])
				add(g, wire(edge, 0.05, 5), RIM)
				for _, v in veins do for _, o in { 0.056, -0.006 } do add(g, H.stroke(map, v, 0.028, false, o), RIM) end end
			end
			wing(over, 0.42, { { 0, 0, true }, { 0.5, 1.5 }, { 0.85, 3.0 }, { 1.5, 4.5 }, { 2.25, 6.1, true }, { 2.8, 4.6 }, { 3.5, 3.2 }, { 3.7, 1.8 }, { 3.1, 0.7 }, { 1.5, 0.05 } }, { 2.0, 2.3 }, { { { 0.3, 0.3 }, { 1.3, 2.0 }, { 2.0, 4.4 } }, { { 0.4, 0.28 }, { 1.9, 1.4 }, { 3.0, 2.6 } } })
			wing(under, 0.56, { { 0, -0.1, true }, { 1.5, 0.0 }, { 2.9, -0.1 }, { 4.1, -0.7 }, { 5.6, -1.2, true }, { 4.5, -2.1 }, { 3.0, -2.3 }, { 1.7, -1.9 }, { 0.6, -1.1 } }, { 2.4, -1.05 }, { { { 0.4, -0.3 }, { 2.2, -0.9 }, { 4.3, -1.2 } } })
			wing(under, 0.5, { { 0, -0.4, true }, { 0.75, -1.2 }, { 1.15, -2.4 }, { 1.0, -3.5 }, { 0.75, -4.7, true }, { 0.3, -3.7 }, { 0.1, -2.6 }, { -0.02, -1.4 } }, { 0.5, -2.3 }, {})
			local map, pts, rad = plane(0.5), {}, {}
			local p, r = spline({ { 1.5, -0.5, 0, 0.2 }, { 2.6, -0.12, 0, 0.34 }, { 3.7, 0.2, 0, 0.25 }, { 4.7, 0.78, 0, 0.17 }, { 5.0, 1.7, 0, 0.13 }, { 4.75, 2.4, 0, 0.1 }, { 4.95, 3.0, 0, 0 } }, 24)
			for i, q in p do pts[i], rad[i] = map(q.X, q.Y, 0.02), r[i] end
			add(under, Sculpt.shape():tube(pts, rad, 8, 0.35), { color = hex("CDB184"), ink = 0.045, inkColor = hex("8A5600") })
		end

		------------------------------------------------ his head
		local head = group("head", CF(0, 7.9, 0), "torso")
		local FACE = smooth({ { 7.68, 0 }, { 7.69, 0.09 }, { 7.8, 0.27 }, { 8.0, 0.4 }, { 8.22, 0.48 }, { 8.5, 0.53 }, { 8.78, 0.53 }, { 9.0, 0.44 }, { 9.14, 0.26 }, { 9.18, 0.1 }, { 9.185, 0 } }, 2)
		add(head, lathe(FACE, 1, 26, -0.04, 2.3), { color = F.BLACK, ink = 0.026, inkColor = hex("6A5844") })
		local on = H.on(skin(FACE, 1, 2.3, -0.04))
		for s = -1, 1, 2 do
			add(head, H.sheet({ { s * 0.08, 8.4 }, { s * 0.2, 8.5 }, { s * 0.4, 8.56 }, { s * 0.36, 8.42 }, { s * 0.2, 8.36 } }, on, { thick = 0.03, step = 3, rings = 2, centre = { s * 0.23, 8.45 } }), { color = hex("F6B41A"), ink = 0, facing = T.PAPER })
			add(head, Sculpt.shape():blob(CF(on(s * 0.22, 8.45, 0.034)), 0.034, 0.045, 0.01, 10), { color = hex("7A3E00"), ink = 0 })
			add(head, H.stroke(on, { { s * 0.05, 8.52 }, { s * 0.24, 8.6 }, { s * 0.44, 8.64 } }, 0.03, false, 0.01), { color = hex("6A5844"), ink = 0 })
		end
		add(head, H.stroke(on, { { 0.2, 8.0 }, { 0.04, 7.97 }, { -0.12, 7.99 }, { -0.24, 8.05 } }, 0.02, false, 0.012), { color = hex("8A7A66"), ink = 0 })
		local HAIR, CREST = { color = hex("101012"), ink = 0.036, inkColor = hex("6A5844"), crease = 46 }, { color = hex("E0140C"), ink = 0.036, inkColor = hex("4A0402"), crease = 46 }
		add(head, F.bell({ { 9.26, 0.28, -0.3, 0.42 }, { 9.05, 0.5, -0.44, 0.58 }, { 8.7, 0.57, -0.2, 0.62 }, { 8.3, 0.52, 0.1, 0.58 }, { 8.0, 0.44, 0.16, 0.5 } }, { n = 36, rows = 8, cap = 0.06, k = 2.3, fold = function(a) return 1 + 0.03 * math.sin(a * 12) end }), HAIR)
		for i, q in { { { 0.02, 9.08, -0.42, 0.17 }, { 0.06, 9.4, -0.62, 0.15 }, { 0.0, 9.74, -0.66, 0 } }, { { -0.02, 9.18, -0.2, 0.2 }, { -0.05, 9.62, -0.26, 0.16 }, { 0.06, 10.02, -0.2, 0 } }, { { 0.0, 9.2, 0.06, 0.2 }, { 0.05, 9.66, 0.12, 0.16 }, { -0.05, 10.0, 0.26, 0 } }, { { 0.0, 9.14, 0.3, 0.2 }, { -0.04, 9.5, 0.5, 0.15 }, { 0.03, 9.74, 0.74, 0 } }, { { 0.0, 8.9, 0.48, 0.2 }, { 0.03, 9.06, 0.78, 0.14 }, { 0.0, 9.16, 1.08, 0 } } } do
			add(head, F.lock(q, V(1, 0, 0), 0.6), CREST)
		end
		local HB = { { 0.35, "E8320A" }, { 0.7, "F0600A" }, { 1, "F4A80E" } }
		F.horn(add, head, { { 0.36, 8.92, 0, 0.17 }, { 1.1, 9.12, 0.02, 0.19 }, { 1.9, 9.42, 0, 0.175 }, { 2.42, 10.0, -0.04, 0.15 }, { 2.26, 10.7, -0.08, 0.1 }, { 1.62, 11.3, -0.12, 0 } }, HB, nil, 30)
		F.horn(add, head, { { -0.36, 8.92, 0, 0.17 }, { -1.12, 8.98, 0.02, 0.19 }, { -1.96, 9.06, 0, 0.18 }, { -2.62, 9.5, -0.04, 0.15 }, { -2.82, 10.3, -0.08, 0.095 }, { -3.02, 11.1, -0.12, 0 } }, HB, nil, 30)

		------------------------------------------------ the lance, in his left hand. Its own frame: -Y the point
		do
			local arm = b.arm.L
			local hold = arm.wrist + arm.along * 0.32
			local g = group("prop", CF(hold), "foreL")
			F.fist(add, g, hold, V(0, 1, 0), arm.wrist, 1.12, fine, 0.12)
			local POLE = { color = hex("14100C"), ink = 0.032, inkColor = hex("8A6A40"), crease = 50 }
			add(g, F.bell({ { hold.Y - 0.3, 0.12, -0.12, 0.12 }, { hold.Y - 0.42, 0.36, -0.36, 0.36 }, { hold.Y - 0.5, 0.4, -0.4, 0.4 }, { hold.Y - 0.8, 0.2, -0.2, 0.2 }, { hold.Y - 2.4, 0.13, -0.13, 0.13 }, { hold.Y - 4.3, 0.015, -0.015, 0.015 } }, { n = 14, rows = 16, k = 2 }):place(CF(hold.X, 0, hold.Z), 1), POLE)
			add(g, Sculpt.shape():tube({ hold + V(0, 1.3, 0), hold + V(0, 1.2, 0), hold + V(0, 0.4, 0), hold - V(0, 0.4, 0) }, { 0, 0.12, 0.08, 0.1 }, 10), POLE)
			for i = 0, 2 do local y = hold.Y - 0.9 - i * 0.5 local pts = {} for j = 0, 12 do local a = j / 12 * TAU local w = 0.2 - i * 0.022 pts[j + 1] = V(hold.X + math.cos(a) * w, y - j * 0.02, hold.Z + math.sin(a) * w) end add(g, wire(pts, 0.024, 4), SIGN) end
		end
		return groups, V(2.8, 9, 2)
	end
	F.add("summoner", { stride = 0.12, glance = 0.9, holds = "L", falls = 0.9, swingR = 0.3, swingL = 0.3,
		rest = { lift = 0.9, lean = -0.05, aR = 0.15, oR = 0.45, fR = 0.45, aL = 0.05, oL = 0.35, fL = 0.35, px = 0.35, py = 0.3, lR = 0.18, sR = -0.45, lL = -0.1, sL = -0.25, wide = 0.05, open = 0 },
		up = { aL = -0.7, oL = 0.35, fL = 1.4, px = 1.5, py = 0, yaw = -0.5, lean = 0.05, open = 0.5 }, hit = { aL = 1.5, oL = -0.05, fL = 0.05, px = 1.55, py = 0, yaw = 0.5, lean = -0.4, back = -0.9, lL = 0.4, lR = -0.4, open = -0.5 },
		acts = {
			call = { { 0, {} }, { 0.4, { lift = 1.8, aR = 2.6, oR = 0.5, fR = 0.2, aL = 2.6, oL = 0.4, fL = 0.2, px = 2.9, lean = 0.12, nod = 0.25, look = 0, open = 0.9 } }, { 1.9, { lift = 2.0, aR = 2.65, oR = 0.5, fR = 0.15, aL = 2.65, oL = 0.4, fL = 0.15, px = 2.95, lean = 0.14, nod = 0.28, look = 0, open = 1 } }, { 2.4, {} } },
			dive = { { 0, {} }, { 0.35, { lift = 2.6, aL = -0.4, fL = 1.5, px = 1.4, py = 0, lean = 0.2, open = 1, look = 0 } }, { 0.6, { lift = 0.9, aL = 1.9, oL = -0.1, fL = 0, aR = -0.6, oR = 0.3, px = 1.57, py = 0, lean = -1.1, nod = 0.7, look = 0, lR = -1.0, sR = -0.1, lL = -1.1, sL = -0.1, open = -1 }, "snap" }, { 1.3, { lift = 0.9, aL = 1.9, oL = -0.1, fL = 0, aR = -0.6, oR = 0.3, px = 1.57, py = 0, lean = -1.1, nod = 0.7, look = 0, lR = -1.0, sR = -0.1, lL = -1.1, sL = -0.1, open = -1 } }, { 1.8, {} } } },
		fall = { lift = -2.6, lean = -0.45, nod = -0.4, lR = 1.6, sR = -2.3, lL = 1.2, sL = -2.2, aR = 0.7, fR = 0.3, oR = 0.1, aL = 0.5, oL = 0.2, fL = 0.3, px = 1.35, open = -1.2 },
		extra = function(r, P, c, t, dt, go, w)
			local tr, sw, op = F.trail(r, c, dt, go)
			r.beat = (r.beat or r.seed) + dt * (3.4 + go * 4 + math.max(op, 0) * 5) * (r.dieT and 0.1 or 1)
			local beat = math.sin(r.beat)
			local lag = math.sin(r.beat - 0.8)
			for i, L in { "R", "L" } do
				local d = i == 1 and 1 or -1
				-- open: swept forward and up. shut (a dive, or dead): folded back along him
				P["wing" .. L] = A(tr * 0.4, d * (0.3 * beat - 0.1 + 0.75 * math.min(op, 0)), d * (0.1 * math.max(op, 0) + 0.3 * math.min(op, 0)) + sw * 0.2)
				P["hind" .. L] = A(tr * 0.6, d * (0.24 * lag - 0.12 + 0.7 * math.min(op, 0)), d * (0.14 * math.max(op, 0) - 0.12 * math.min(op, 0)) + sw * 0.3)
			end
			P.hips *= CF(0, r.dieT and 0 or -0.02 * beat, 0)
			P.handR = A(0.08 * math.sin(w), 0, 0)
		end })
end
