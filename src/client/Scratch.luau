--[[ DOC SCRATCH, the Felt's First Guardian and an excellent host (act 5 act 2: 03761 and 03785 full length, 03805 the shirt and tie, 03806 with
the coat off, 03762 from behind, 03812_1 with his book). Measured off 03761 blown up by 4: 194 of its pixels to a stud, 1360 tall.
Signature shapes: a cue ball for a head, 424 across, nearly a third of his height, sitting straight on his collar with no face at all; a white
suit coat cut long and square, wide lapels crossing low; a wedge of bright green shirt with a darker bow tie on it. Breaks: both elbows out
with the hands behind his back, so that the room shows through; feet turned right out. Asymmetry: the coat laps over to one side with the
buttons off the middle, one foot turned out further, one hand holding the other's wrist. Attitude: bolt upright, in no hurry, looking at you
without anything to do it with. The comic draws his seams in grey, and so does this.
He is nobody's enemy here: server/Exiles stands him in the Trophy Hall's reading room. X: client/Exiles, whose helpers these are. ]]

return function(T, X)
	local Sculpt, V, CF, A = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles
	local plate, seam, spline, link, ease = T.plate, T.seam, T.spline, T.link, T.ease
	local k = X.kit
	local rgb, wire = k.rgb, k.wire
	local WHITE, LINE = rgb("F4F6FF", 0.72), rgb("8E9099", 0.7)
	local GREEN, DEEP = rgb("0CF548", 0.95), rgb("1C9A22", 0.95)
	local HEAD, RAD = V(0, 5.93, -0.04), 1.09

	X.looks.docscratch = { {} }
	function X.parts.docscratch()
		local groups, group, add = k.groupsOf()
		local cloth = { color = WHITE, ink = 0.028, inkColor = rgb("85878F", 0.8), crease = 60, soft = 0.25 }
		local flat, line = { color = WHITE, ink = 0.02, inkColor = rgb("85878F", 0.8), crease = 40 }, { color = LINE, ink = 0 }
		local torso = group("torso", CF(0, 2.45, 0))

		------------------------------------------------ the coat
		local KEYS = { { 2.1, 0.7, -0.46, 0.48 }, { 2.6, 0.67, -0.44, 0.46 }, { 3.2, 0.62, -0.42, 0.42 }, { 3.8, 0.65, -0.47, 0.43 }, { 4.3, 0.7, -0.48, 0.44 }, { 4.55, 0.7, -0.44, 0.4 }, { 4.74, 0.58, -0.37, 0.33 }, { 4.9, 0.36, -0.28, 0.24 } }
		local SQ = 2.6
		local at, tube = k.wound(KEYS, SQ)
		local function hem(a) return 2.26 + 0.26 * math.max(0, 1 - math.abs(a - 6) / 8) - 0.05 * math.cos(math.rad(a)) end -- parting a little under the last button
		add(torso, tube(hem, 4.9, 0, 18), cloth)
		local function key(n, y) local q = {} for i, r in KEYS do q[i] = { r[1], r[n] } end return T.lerpKeys(q, y) end
		local function front(x, y) -- the coat's front at (x, y)
			local w, z0, z1 = key(2, y), key(3, y), key(4, y)
			return V(x, y, (z0 + z1) / 2 - (z1 - z0) / 2 * (1 - math.min(math.abs(x) / w, 0.98) ^ SQ) ^ (1 / SQ))
		end
		local edge = {}
		for i = 0, 72 do local a = i * 5 - 180 edge[i + 1] = at(a, hem(a) + 0.03, 0.006) end
		add(torso, wire(edge, 0.016), line)
		add(torso, k.along(at, { { 180, 4.6 }, { 180, 3.5 }, { 180, 2.3 } }, 0.004, 0.014), line) -- down the back

		-- the shirt in the opening of it, and its collar
		plate(add, torso, front, { { -0.31, 4.86 }, { 0.31, 4.86 }, { 0.03, 4.0 } }, 0.015, { color = GREEN, ink = 0 }, { 0.01, 4.55 })
		add(torso, T.lathe({ { 4.6, 0 }, { 4.601, 0.33 }, { 4.95, 0.34 }, { 5.06, 0.36 }, { 5.061, 0 } }, 0.86, 28, -0.02), { color = GREEN, ink = 0.02, inkColor = DEEP })
		add(torso, T.lathe({ { 4.93, 0 }, { 4.931, 0.365 }, { 5.0, 0.37 }, { 5.001, 0 } }, 0.86, 28, -0.02), { color = rgb("2BD23C", 0.95), ink = 0 })
		for s = -1, 1, 2 do
			plate(add, torso, front, { { s * 0.28, 4.86 }, { s * 0.2, 4.47 }, { s * 0.47, 4.5 }, { s * 0.42, 4.74 } }, 0.06, flat, { s * 0.34, 4.62 }) -- the collar, above the notch
			plate(add, torso, front, { { s * 0.27, 4.72 }, { 0.03, 4.02 }, { 0.05, 3.8 }, { s * 0.34, 4.0 }, { s * 0.55, 4.25 }, { s * 0.43, 4.46 }, { s * 0.24, 4.47 } }, s > 0 and 0.075 or 0.06, flat, { s * 0.3, 4.27 }) -- the lapel
		end
		seam(add, torso, front, { { 0.06, 3.84 }, { 0.09, 3.0 }, { 0.09, 2.5 } }, 0.006, 0.018, line)
		for _, y in { 3.46, 3.1 } do
			local p, o = front(-0.08, y), T.outward(front, -0.08, y)
			local c = CFrame.lookAt(p, p + o) * A(math.pi / 2, 0, 0)
			add(torso, Sculpt.shape():blob(c, 0.068, 0.03, 0.068, 14), line)
			add(torso, Sculpt.shape():blob(c * CF(0, -0.02, 0), 0.036, 0.028, 0.036, 12), { color = WHITE, ink = 0 })
		end

		-- the bow tie
		local knot = V(0, 4.68, -0.54)
		for s = -1, 1, 2 do
			local rings = {}
			for i, q in { { 0.03, 0.05, 0.04 }, { 0.16, 0.085, 0.055 }, { 0.36, 0.12, 0.05 } } do
				local x, h, d = s * q[1], q[2], q[3]
				local z = 0.1 * q[1]
				local c = knot + V(x, 0, z)
				rings[i] = { cf = CF(c), pts = { c + V(0, h, -d), c + V(0, h, d), c + V(0, -h, d), c + V(0, -h, -d) } }
			end
			add(torso, Sculpt.shape():loft(rings, 4), { color = DEEP, ink = 0.018, inkColor = rgb("0B4A10"), crease = 40 })
		end
		add(torso, Sculpt.shape():blob(CF(knot), 0.09, 0.1, 0.085, 14), { color = DEEP, ink = 0.018, inkColor = rgb("0B4A10") })

		------------------------------------------------ the cue ball
		local head = group("head", CF(0, 4.95, -0.02), "torso")
		add(head, Sculpt.shape():blob(CF(HEAD), RAD, RAD, RAD, 48), { color = rgb("F8FAFF", 0.78), ink = 0.03, inkColor = rgb("85878F", 0.8), soft = 0.4 })

		------------------------------------------------ arms, folded away behind him
		local function glove(g, c, curl) -- c: at the wrist, -Z out along the hand, +Y its back
			add(g, Sculpt.shape():blob(c * CF(0, 0, -0.13), 0.16, 0.09, 0.19, 16), flat)
			for i = 1, 5 do
				local thumb = i == 5
				local f = c * CF(thumb and -0.13 or (i - 2.5) * 0.078, 0, thumb and -0.06 or -0.26) * A(0, thumb and 0.8 or (2.5 - i) * 0.09, 0)
				local pts = {}
				for n = 0, 4 do local a = curl * n / 4 pts[n + 1] = f * V(0, -math.sin(a) * 0.07 * n, -math.cos(a) * 0.065 * n) end
				add(g, Sculpt.shape():tube(pts, { 0.045, 0.048, 0.045, 0.04, 0.018 }, 8), flat)
			end
		end
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local wrist = k.limb(group, add, "arm" .. L, "fore" .. L, "torso", { { s * 0.6, 4.52, 0, 0.21 }, { s * 1.06, 3.98, 0.12, 0.205 }, { s * 1.12, 3.44, 0.36, 0.2 }, { s * (s > 0 and 0.36 or 0.3), s > 0 and 3.3 or 3.2, s > 0 and 0.72 or 0.64, 0.155 } }, cloth)
			local h = group("hand" .. L, CF(wrist), "fore" .. L)
			glove(h, CFrame.lookAt(wrist, wrist + V(-s, s > 0 and -0.12 or 0.1, 0.05), V(0, 0.2, 1)), s > 0 and 0.9 or 0.35)
		end

		------------------------------------------------ trousers with a crease, and pointed white shoes
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local ctrl = { { s * 0.33, 2.55, 0, 0.33 }, { s * 0.36, 1.85, -0.02, 0.31 }, { s * 0.43, 1.1, 0, 0.3 }, { s * 0.52, 0.34, 0.04, 0.345 } }
			local ankle = k.limb(group, add, "leg" .. L, "shin" .. L, nil, ctrl, cloth)
			local p, r = spline(ctrl, 32)
			for part = 1, 2 do
				local pts = {}
				for i = part == 1 and 3 or 17, part == 1 and 17 or 33 do table.insert(pts, p[i] + V(s * 0.12, 0, -math.sqrt(r[i] ^ 2 - 0.12 ^ 2) - 0.004) ) end
				add(groups[#groups - 2 + part], wire(pts, 0.012), line)
			end
			local g = group("foot" .. L, CF(ankle), "shin" .. L)
			local c = CF(ankle.X, 0, ankle.Z) * A(0, -s * (s > 0 and 0.75 or 0.42), 0)
			add(g, Sculpt.shape():loft({ { cf = c * CF(0, 0.17, 0.36), rx = 0.02, ry = 0.02 }, { cf = c * CF(0, 0.17, 0.3), rx = 0.15, ry = 0.16 }, { cf = c * CF(0, 0.19, 0), rx = 0.21, ry = 0.19 },
				{ cf = c * CF(0, 0.15, -0.34), rx = 0.225, ry = 0.15 }, { cf = c * CF(0, 0.12, -0.64), rx = 0.17, ry = 0.115 }, { cf = c * CF(0, 0.09, -0.8), rx = 0.08, ry = 0.07 }, { cf = c * CF(0, 0.08, -0.84), rx = 0, ry = 0 } }, 18), cloth)
			local cap = {}
			for i = 0, 12 do local a = math.rad(-90 + i * 15) cap[i + 1] = c * V(math.sin(a) * 0.222, 0.145 + math.cos(a) * 0.152, -0.38 + 0.1 * math.cos(a)) end
			add(g, wire(cap, 0.012), line)
		end
		return groups, V(2.2, 7, 1.8)
	end

	--[[ He stands as still as a thing that has seen how this goes. Now and then the ball turns, and stops. "hello": he bows from the waist, hands
	where they are. "cheer": one hand comes out from behind him and shows you whatever it is he is talking about. ]]
	-- his right forearm's turn, from folded behind him to held out to one side with the palm up
	local OPEN = CFrame.lookAt(V(0, 0, 0), V(0.66, 0.02, -0.75), V(0.1, -1, -0.2)) * CFrame.lookAt(V(0, 0, 0), V(-0.89, -0.16, 0.42), V(0, 0.2, 1)):Inverse()
	function X.pose.docscratch(r, dt, t)
		local show, bow = 0, 0
		local q = k.gait(r, dt, t, 0.5, 0.75)
		local idle = 1 - q.go
		q.arm.L, q.arm.R = 0, 0 -- they stay behind his back when he walks
		q.look = T.spring(r, "look", 0.5 * math.noise(math.floor(q.w / 4.5) * 5.1, r.seed) * idle, dt, 14, 7)
		q.nod = 0.02 * q.breath * idle
		if r.act == "hello" or r.act == "cheer" then
			local n, long = t - r.actT, r.act == "hello" and 1.9 or 2.8
			if n < long then
				local e = ease(n / 0.5) * (1 - ease((n - long + 0.6) / 0.6))
				q.look *= 1 - e
				if r.act == "hello" then bow, q.nod = 0.42 * e, -0.1 * e
				else show, q.arm.R, q.out.R, q.look, q.roll = e, 0.35 * e, 0.3 * e, -0.28 * e, 0.02 * e end
			else r.act = nil end
		end
		local base, P = k.wear(r, t, q)
		P.foreR = CF():Lerp(OPEN, show)
		P.torso *= A(-bow, 0, 0) -- from the waist
		return base, P
	end
end
