--[[ The consorts: the people of the four Lands (server/Adventure, server/Lands). Measured off the panels, a kid being 5.4 studs tall.

SALAMANDERS, Wind and Shade (3384 full length, 3501_1 the face, 3538 with the bunny). 3.4 tall. Signature shapes: one thick finger of a body
that bends over into the head without a neck; a wide flat mouth right round the front of it; eyes stood on top like two buttons. Breaks: the
overhang of the face, the tail, one arm. Attitude: leaning back to look up at you. Yellow, a paler chin and front, orange round the eyes.
The second look is the one with a cowl on (4822): Casey, or the Viceroy, depending who you ask.

TURTLES, Light and Rain (4629's villages; the walkaround sprite in companion_assets). 3.2 tall. Signature shapes: a domed shell worn like a
rucksack, banded plates down the front, a bald round head on a bent neck with a hooked beak. Pink, green round the eyes.

CROCODILES, Heat and Clockwork (4639 and 4640, the stock exchange). 4.6 tall. Signature shapes: a snout as long as the rest of the body is wide
twice over, a grin of teeth all the way along it, a bump at the nose, three spikes at the back of the skull; no shoulders at all. Red, an
orange front, light blue round the eyes.

IGUANAS, Frost and Frogs (5531 for the colours, 8974 for the shape). 3.9 tall. Signature shapes: a short pointed muzzle held up, a frill of
spines from the brow to the tail, the skin hanging under the chin, a long tail that curls. Blue, a lighter jaw, yellow round the eyes.

They talk with their jaws (the "talk" move), hop to say hello and hop twice when they're pleased. X: client/Exiles, for its kit. ]]

return function(T, X)
	local Sculpt, V, CF, A = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles
	local spline, link, lerpKeys, ease = T.spline, T.link, T.lerpKeys, T.ease
	local k = X.kit
	local rgb, wire = k.rgb, k.wire
	local S = Sculpt.shape
	local WHITE, BLACK, MOUTH = rgb("FFFFFF", 0.9), Color3.fromHex("0B0B0D"), rgb("5A1420", 0.8)
	table.insert(X.moves, "talk")

	local function upright(keys, n) -- a body: rings lying flat. keys: { y, z, half width, half depth }
		local rings = {}
		for i, q in keys do rings[i] = { cf = CF(0, q[1], q[2]) * A(math.pi / 2, 0, 0), rx = q[3], ry = q[4] } end
		return S():loft(rings, n or 28)
	end
	local function ahead(keys, n) -- a head: rings standing up, back to front. keys: { z, y, half width, half height }
		local rings = {}
		for i, q in keys do rings[i] = { cf = CF(0, q[2], q[1]), rx = q[3], ry = q[4] } end
		return S():loft(rings, n or 28)
	end
	local function lip(keys, line, from, w) -- the mouth, drawn round a head where the line is. line: its height at z
		local pts = {}
		local function edge(z)
			local c, y, rx, ry = {}, 0, 0, 0
			for i, q in keys do c[i] = { q[1], q } end
			for i = 1, #keys - 1 do
				local a, b = keys[i], keys[i + 1]
				if z <= a[1] and z >= b[1] then
					local f = (a[1] - z) / math.max(a[1] - b[1], 1e-6)
					y, rx, ry = a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f
				end
			end
			local d = math.clamp((line(z) - y) / math.max(ry, 1e-3), -1, 1)
			return rx * math.sqrt(1 - d * d)
		end
		local tip = keys[#keys][1] + 0.02
		for i = 0, 14 do local z = from + (tip - from) * math.sin(i / 14 * math.pi / 2) pts[i + 1] = V(edge(z) + 0.004, line(z), z) end
		for i = 13, 0, -1 do local q = pts[i + 1] table.insert(pts, V(-q.X, q.Y, q.Z)) end
		return wire(pts, w), edge
	end
	local function eye(add, g, at, dir, r, ring) -- a button: the ring, the white, the pupil, the light in it
		local c = CFrame.lookAt(at, at + dir)
		add(g, S():blob(c, r, r, r, 16), { color = ring, ink = 0.02 })
		add(g, S():blob(c * CF(0, 0, -r * 0.42), r * 0.76, r * 0.76, r * 0.76, 14), { color = WHITE, ink = 0, facing = T.PAPER })
		add(g, S():blob(c * CF(0, 0, -r * 0.8), r * 0.5, r * 0.5, r * 0.5, 12), { color = BLACK, ink = 0 })
		add(g, S():blob(c * CF(-r * 0.16, r * 0.18, -r * 1.2), r * 0.17, r * 0.17, r * 0.17, 8), { color = WHITE, ink = 0, facing = T.PAPER })
	end
	-- Legs like stumps, feet with three toes, little arms with three fingers: every one of them has these, in its own sizes.
	local function limbs(group, add, o)
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local hip, w = o.hip, o.leg
			local ankle = k.limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * hip[1], hip[2], 0.02, w * 1.15 }, { s * hip[1] * 1.04, hip[2] * 0.62, -0.02, w }, { s * hip[1] * 1.08, 0.16, 0, w * 0.86 } }, o.skin)
			local f = group("foot" .. L, CF(ankle), "shin" .. L)
			local at = CF(ankle.X, 0, ankle.Z) * A(0, -s * 0.22, 0)
			add(f, S():blob(at * CF(0, 0.07, -0.08), w * 1.15, 0.11, w * 1.5, 14):warp(function(p) return V(p.X, math.max(p.Y, 0.01), p.Z) end), o.skin)
			for i = -1, 1 do
				local toe = at * A(0, -i * 0.42, 0)
				add(f, S():tube({ toe * V(0, 0.07, -w * 0.9), toe * V(0, 0.07, -w * 1.7), toe * V(0, 0.05, -w * 2.15) }, { w * 0.42, w * 0.36, w * 0.12 }, 8), o.skin)
			end
			local sh, arm = o.shoulder, o.arm
			local wrist, dir = k.limb(group, add, "arm" .. L, "fore" .. L, "torso", { { s * sh[1], sh[2], sh[3], arm }, { s * (sh[1] + 0.16), sh[2] - o.reach * 0.45, sh[3] - 0.12, arm * 0.92 }, { s * (sh[1] + 0.06), sh[2] - o.reach * 0.86, sh[3] - 0.42, arm * 0.8 } }, o.skin)
			local h = group("hand" .. L, CF(wrist), "fore" .. L)
			local c = CFrame.lookAt(wrist, wrist + dir, V(s, 0.2, 0))
			for i = -1, 1 do
				local d = c * A(0, -i * 0.5, 0)
				add(h, S():tube({ d * V(0, 0, 0.02), d * V(0, 0, -arm * 1.5), d * V(0, -0.02, -arm * 2.5) }, { arm * 0.62, arm * 0.46, arm * 0.2 }, 8), o.skin)
			end
		end
	end
	local function tail(group, add, ctrl, opts) -- in two pieces, so the end can lag
		local p, r = spline(ctrl, 24)
		local a = group("tail", CF(p[1]), "torso")
		add(a, link(p, r, 1, 13, false, true, 12, 0), opts)
		local b = group("tip", CF(p[13]), "tail")
		add(b, link(p, r, 13, 25, true, false, 12, 0), opts)
		return a, b, p, r
	end
	local function above(line, z0) return function(p) return p.Z < z0 and V(p.X, math.max(p.Y, line(p.Z)), p.Z) or p end end
	local function below(line) return function(p) return V(p.X, math.min(p.Y, line(p.Z) - 0.012), p.Z) end end

	------------------------------------------------------------------ SALAMANDERS
	X.looks.salamander = { {}, { cowl = true } }
	function X.parts.salamander(look)
		local groups, group, add = k.groupsOf()
		local YEL, PALE, EDGE, ORANGE = rgb("FFE04A", 0.86), rgb("FFF46E", 0.88), rgb("FFA800", 0.8), rgb("FF7A1A", 0.86)
		local skin = { color = YEL, ink = 0.035, inkColor = EDGE }
		local torso = group("torso", CF(0, 0.6, 0))
		add(torso, upright({ { 0.36, 0.02, 0, 0 }, { 0.37, 0.02, 0.36, 0.34 }, { 0.5, 0.02, 0.56, 0.52 }, { 0.85, 0.02, 0.66, 0.62 }, { 1.35, 0.03, 0.64, 0.58 }, { 1.9, 0.05, 0.6, 0.54 }, { 2.35, 0.08, 0.6, 0.54 }, { 2.75, 0.1, 0.5, 0.44 }, { 2.8, 0.1, 0, 0 } })
			:paint(function(c) return c.Z < -0.12 - c.X * c.X * 0.5 and PALE or nil end), skin)
		local head = group("head", CF(0, 2.45, 0.05), "torso")
		local H = { { 0.68, 2.72, 0, 0 }, { 0.6, 2.72, 0.32, 0.3 }, { 0.36, 2.74, 0.62, 0.52 }, { 0, 2.78, 0.78, 0.57 }, { -0.42, 2.76, 0.84, 0.54 }, { -0.8, 2.7, 0.79, 0.46 }, { -1.06, 2.64, 0.56, 0.33 }, { -1.17, 2.6, 0.24, 0.15 }, { -1.2, 2.6, 0, 0 } }
		local function line(z) return 2.66 - 0.05 * math.clamp(-z, 0, 1) end
		add(head, ahead(H):warp(above(line, 0)), skin)
		local jaw = group("jaw", CF(0, 2.6, 0.02), "head")
		add(jaw, ahead(H):warp(function(p) return V(p.X, p.Y, math.min(p.Z, 0.1) * 1.012) end):warp(below(line)), { color = PALE, ink = 0.03, inkColor = EDGE })
		add(jaw, (lip(H, line, -0.12, 0.018)), { color = EDGE, ink = 0 })
		for s = -1, 1, 2 do eye(add, head, V(s * 0.6, 3.22, -0.44), V(s * 0.35, 0.16, -1), 0.2, ORANGE) end
		limbs(group, add, { hip = { 0.36, 0.62 }, leg = 0.2, shoulder = { 0.52, 1.86, -0.12 }, arm = 0.135, reach = 0.95, skin = skin })
		tail(group, add, { { 0, 0.62, 0.42, 0.3 }, { 0.04, 0.34, 0.86, 0.22 }, { 0.12, 0.22, 1.22, 0.13 }, { 0.2, 0.34, 1.5, 0 } }, skin)
		if look.cowl then -- a scrap of Rose's knitting: a collar, and the hood of it stood up behind his eyes
			local PUR, DEEP = rgb("7A2AA0", 0.8), rgb("3E1458", 0.8)
			local wool = { color = PUR, ink = 0.03, inkColor = DEEP }
			add(torso, upright({ { 1.55, 0.04, 0, 0 }, { 1.56, 0.04, 0.78, 0.72 }, { 1.9, 0.05, 0.72, 0.66 }, { 2.22, 0.07, 0.66, 0.6 }, { 2.23, 0.07, 0, 0 } }), wool)
			add(head, ahead({ { 0.95, 2.95, 0, 0 }, { 0.8, 2.9, 0.34, 0.36 }, { 0.5, 2.8, 0.74, 0.68 }, { 0.1, 2.78, 0.9, 0.7 }, { -0.12, 2.78, 0.93, 0.7 }, { -0.13, 2.78, 0, 0 } }), wool)
			add(head, S():tube({ V(0, 3.1, 0.7), V(0, 3.45, 0.95), V(0, 3.5, 1.3) }, { 0.3, 0.16, 0 }, 10), wool)
		end
		return groups, V(1.7, 3.4, 1.7)
	end

	------------------------------------------------------------------ TURTLES
	X.looks.turtle = { {} }
	function X.parts.turtle()
		local groups, group, add = k.groupsOf()
		local PINK, PALE, LINE, EDGE, SHELL, GREEN = rgb("F556D2", 0.86), rgb("FFA0EA", 0.86), rgb("FFC8F4", 0.88), rgb("C23AA6", 0.8), rgb("FF7ADF", 0.84), rgb("1F9A2C", 0.9)
		local skin, soft = { color = PINK, ink = 0.035, inkColor = EDGE }, { color = PALE, ink = 0.03, inkColor = EDGE }
		local torso = group("torso", CF(0, 0.55, 0))
		local B_ = { { 0.36, 0.02, 0, 0 }, { 0.37, 0.02, 0.4, 0.34 }, { 0.5, 0, 0.66, 0.5 }, { 0.95, -0.02, 0.8, 0.6 }, { 1.45, 0, 0.76, 0.56 }, { 1.85, 0.03, 0.62, 0.46 }, { 2.05, 0.05, 0.42, 0.34 }, { 2.06, 0.05, 0, 0 } }
		add(torso, upright(B_), soft)
		local function ring(y) -- the front of him at a height
			local w, z, d = {}, {}, {}
			for i, q in B_ do w[i], z[i], d[i] = { q[1], q[3] }, { q[1], q[2] }, { q[1], q[4] } end
			return lerpKeys(w, y), lerpKeys(z, y), lerpKeys(d, y)
		end
		for _, y in { 0.74, 1.06, 1.38, 1.68 } do -- the plates down his front
			local pts, rx, z, rz = {}, ring(y)
			for i = -7, 7 do local a = i / 7 * 1.15 pts[i + 8] = V(math.sin(a) * (rx + 0.005), y - 0.05 * math.cos(a), z - math.cos(a) * (rz + 0.005)) end
			add(torso, wire(pts, 0.024), { color = LINE, ink = 0 })
		end
		-- the shell: a dome on his back, a rim round it, and the seams between its plates
		local C = CF(0, 1.22, 0.34)
		add(torso, S():blob(C * CF(0, 0, 0.06) * A(-math.pi / 2, 0, 0), 1.0, 0.62, 1.02, 30):warp(function(p) return V(p.X, p.Y, math.max(p.Z, 0.3)) end), { color = SHELL, ink = 0.035, inkColor = EDGE })
		local rim = {}
		for i = 0, 32 do local a = i / 32 * math.pi * 2 rim[i + 1] = C * V(math.cos(a) * 1.0, math.sin(a) * 1.02, -0.02) end
		add(torso, wire(rim, 0.11, 10), skin)
		local function on(x, y) return C * V(x, y, 0.07 + 0.62 * math.sqrt(math.max(0, 1 - x * x - (y / 1.02) ^ 2))) end
		local hexa = {}
		for i = 0, 6 do local a = i / 6 * math.pi * 2 + math.pi / 6 hexa[i + 1] = on(math.cos(a) * 0.42, math.sin(a) * 0.46) end
		add(torso, wire(hexa, 0.022), { color = LINE, ink = 0 })
		for i = 1, 6 do
			local a, pts = i / 6 * math.pi * 2 + math.pi / 6, {}
			for j = 0, 5 do local r = 0.44 + j * 0.1 pts[j + 1] = on(math.cos(a) * r, math.sin(a) * r * 1.04) end
			add(torso, wire(pts, 0.022), { color = LINE, ink = 0 })
		end
		-- a neck that bends forward, a bald head, a hook of a beak
		add(torso, S():tube({ V(0, 1.75, 0.04), V(0, 2.1, -0.06), V(0, 2.42, -0.22) }, { 0.42, 0.36, 0.38 }, 18), skin)
		local head = group("head", CF(0, 2.2, -0.12), "torso")
		local H = { { 0.5, 2.68, 0, 0 }, { 0.44, 2.68, 0.26, 0.26 }, { 0.2, 2.7, 0.55, 0.5 }, { -0.14, 2.72, 0.66, 0.58 }, { -0.48, 2.68, 0.63, 0.53 }, { -0.8, 2.58, 0.47, 0.42 }, { -1.02, 2.46, 0.27, 0.28 }, { -1.14, 2.36, 0.1, 0.13 }, { -1.16, 2.34, 0, 0 } }
		local function line(z) return 2.5 + 0.06 * math.sin(math.clamp(-z, 0, 1) * 3) - 0.24 * math.clamp((-z - 0.75) / 0.4, 0, 1) ^ 2 end -- it curls down over the end of his chin
		add(head, ahead(H):warp(above(line, -0.05)), skin)
		local jaw = group("jaw", CF(0, 2.44, -0.1), "head")
		add(jaw, ahead(H):warp(function(p) return V(p.X * 0.95, p.Y, math.min(p.Z, 0) * 0.86) end):warp(below(line)), skin)
		add(head, (lip(H, line, -0.2, 0.017)), { color = EDGE, ink = 0 })
		for s = -1, 1, 2 do eye(add, head, V(s * 0.5, 3.02, -0.5), V(s * 0.4, 0.1, -1), 0.17, GREEN) end
		limbs(group, add, { hip = { 0.42, 0.55 }, leg = 0.24, shoulder = { 0.66, 1.62, -0.06 }, arm = 0.15, reach = 0.85, skin = skin })
		tail(group, add, { { 0, 0.55, 0.42, 0.2 }, { 0, 0.34, 0.78, 0.14 }, { 0.03, 0.24, 1.04, 0.08 }, { 0.06, 0.26, 1.22, 0 } }, skin)
		return groups, V(2, 3.2, 1.9)
	end

	------------------------------------------------------------------ CROCODILES
	X.looks.crocodile = { {} }
	function X.parts.crocodile()
		local groups, group, add = k.groupsOf()
		local RED, FRONT, EDGE, BLUE = rgb("FF1E12", 0.84), rgb("FF5220", 0.86), rgb("A8001A", 0.8), rgb("18B8E8", 0.92)
		local skin = { color = RED, ink = 0.038, inkColor = EDGE }
		local torso = group("torso", CF(0, 0.75, 0))
		add(torso, upright({ { 0.48, 0.02, 0, 0 }, { 0.49, 0.02, 0.36, 0.34 }, { 0.65, 0.02, 0.56, 0.54 }, { 1.1, 0.03, 0.62, 0.6 }, { 1.8, 0.05, 0.55, 0.52 }, { 2.6, 0.08, 0.47, 0.45 }, { 3.3, 0.08, 0.45, 0.44 }, { 3.75, 0.06, 0.42, 0.42 }, { 3.8, 0.06, 0, 0 } })
			:paint(function(c) return c.Z < -0.1 - c.X * c.X * 0.6 and FRONT or nil end), skin)
		local head = group("head", CF(0, 3.45, 0.06), "torso")
		-- the skull drops to a long straight snout and rises again at the nose
		local H = { { 0.66, 3.86, 0, 0 }, { 0.56, 3.86, 0.3, 0.28 }, { 0.3, 3.88, 0.52, 0.48 }, { -0.08, 3.9, 0.58, 0.52 }, { -0.42, 3.82, 0.5, 0.42 }, { -0.8, 3.72, 0.39, 0.3 }, { -1.4, 3.66, 0.34, 0.24 }, { -1.95, 3.66, 0.35, 0.25 }, { -2.25, 3.68, 0.31, 0.26 }, { -2.42, 3.66, 0.16, 0.15 }, { -2.46, 3.66, 0, 0 } }
		local function line(z) return 3.62 - 0.03 * math.sin(math.clamp(-z, 0, 2.4) * 2.6) end
		add(head, ahead(H):warp(above(line, -0.1)), skin)
		local jaw = group("jaw", CF(0, 3.58, -0.05), "head")
		local J = { { 0.12, 3.6, 0, 0 }, { 0.08, 3.6, 0.36, 0.2 }, { -0.42, 3.6, 0.44, 0.3 }, { -0.8, 3.6, 0.37, 0.24 }, { -1.4, 3.6, 0.32, 0.18 }, { -1.95, 3.6, 0.32, 0.17 }, { -2.22, 3.6, 0.24, 0.13 }, { -2.34, 3.6, 0, 0 } }
		add(jaw, ahead(J):warp(below(line)), { color = FRONT, ink = 0.034, inkColor = EDGE })
		local _, top = lip(H, line, -0.3, 0.01)
		local _, low = lip(J, function() return 3.6 end, -0.3, 0.01)
		for s = -1, 1, 2 do -- teeth: the top ones hang, the bottom ones stand between them
			for i = 0, 11 do
				local z = -0.62 - i * 0.15
				add(head, S():tube({ V(s * (top(z) - 0.03), line(z) + 0.05, z), V(s * (top(z) + 0.005), line(z) - 0.12, z) }, { 0.055, 0 }, 6), { color = WHITE, ink = 0.01, inkColor = MOUTH, facing = T.PAPER })
				local z2 = z - 0.075
				add(jaw, S():tube({ V(s * (low(z2) - 0.04), line(z2) - 0.06, z2), V(s * (low(z2) - 0.02), line(z2) + 0.1, z2) }, { 0.05, 0 }, 6), { color = WHITE, ink = 0.01, inkColor = MOUTH, facing = T.PAPER })
			end
			add(head, S():blob(CF(s * 0.16, 3.93, -2.2), 0.12, 0.1, 0.15, 12), skin) -- the nose
			eye(add, head, V(s * 0.38, 4.36, -0.28), V(s * 0.55, 0.08, -1), 0.2, BLUE)
		end
		for i, q in { { 4.28, 0.42, 0.34 }, { 3.98, 0.6, 0.38 }, { 3.66, 0.56, 0.3 } } do -- the spikes behind his skull
			add(i < 3 and head or torso, S():tube({ V(0, q[1], q[2] - 0.16), V(0, q[1] + 0.06, q[2] + q[3]) }, { 0.17, 0 }, 8), skin)
		end
		limbs(group, add, { hip = { 0.34, 0.75 }, leg = 0.21, shoulder = { 0.44, 2.6, -0.06 }, arm = 0.13, reach = 1.1, skin = skin })
		local a, b, p, r = tail(group, add, { { 0, 0.8, 0.42, 0.36 }, { 0.05, 0.42, 1.0, 0.27 }, { 0.16, 0.24, 1.7, 0.17 }, { 0.34, 0.3, 2.4, 0 } }, skin)
		for i = 4, 20, 4 do -- a ridge along it
			add(i < 13 and a or b, S():tube({ p[i] + V(0, r[i] * 0.6, -0.05), p[i] + V(0, r[i] + 0.17, 0.12) }, { 0.09, 0 }, 7), skin)
		end
		return groups, V(1.6, 4.6, 2)
	end

	------------------------------------------------------------------ IGUANAS
	X.looks.iguana = { {} }
	function X.parts.iguana()
		local groups, group, add = k.groupsOf()
		local BLU, LIGHT, EDGE, YEL = rgb("2478E0", 0.92), rgb("4AA0FF", 0.95), rgb("10408A", 0.8), rgb("FFE800", 0.9)
		local skin, fin = { color = BLU, ink = 0.035, inkColor = EDGE }, { color = LIGHT, ink = 0.025, inkColor = EDGE }
		local torso = group("torso", CF(0, 0.7, 0))
		add(torso, upright({ { 0.44, 0.02, 0, 0 }, { 0.45, 0.02, 0.32, 0.32 }, { 0.6, 0.02, 0.5, 0.5 }, { 1.05, -0.02, 0.58, 0.58 }, { 1.6, 0.02, 0.5, 0.48 }, { 2.2, 0.1, 0.4, 0.38 }, { 2.7, 0.12, 0.36, 0.36 }, { 3.0, 0.08, 0.32, 0.32 }, { 3.05, 0.08, 0, 0 } })
			:paint(function(c) return c.Z < -0.08 - c.X * c.X * 0.6 and LIGHT or nil end), skin)
		local head = group("head", CF(0, 2.8, 0.08), "torso")
		local H = { { 0.56, 3.14, 0, 0 }, { 0.48, 3.14, 0.24, 0.24 }, { 0.24, 3.16, 0.44, 0.42 }, { -0.1, 3.18, 0.5, 0.45 }, { -0.46, 3.16, 0.43, 0.37 }, { -0.8, 3.14, 0.31, 0.27 }, { -1.08, 3.14, 0.18, 0.17 }, { -1.2, 3.14, 0, 0 } }
		local function line(z) return 3.02 + 0.06 * math.clamp(-z, 0, 1.2) end -- it turns up at the end
		add(head, ahead(H):warp(above(line, -0.05)), skin)
		local jaw = group("jaw", CF(0, 3.0, -0.02), "head")
		add(jaw, ahead(H):warp(function(p) return V(p.X * 0.95, p.Y, math.min(p.Z, 0.02) * 0.95) end):warp(below(line)), fin)
		add(jaw, (lip(H, line, -0.15, 0.015)), { color = EDGE, ink = 0 })
		add(jaw, S():loft({ { cf = CF(0, 2.86, -0.62), rx = 0.05, ry = 0.04 }, { cf = CF(0, 2.7, -0.42), rx = 0.07, ry = 0.2 }, { cf = CF(0, 2.6, -0.2), rx = 0.07, ry = 0.3 }, { cf = CF(0, 2.72, 0.02), rx = 0.05, ry = 0.2 } }, 12), fin) -- the skin under his chin
		for s = -1, 1, 2 do
			eye(add, head, V(s * 0.36, 3.5, -0.34), V(s * 0.6, 0.06, -1), 0.165, YEL)
			add(head, S():blob(CF(s * 0.44, 3.02, 0.12), 0.07, 0.15, 0.15, 12), fin) -- the round scale on his cheek
		end
		local function spine(g, at, dir, h, w) add(g, S():tube({ at - dir * 0.08, at + dir * h * 0.6, at + dir * h + V(0, 0, h * 0.35) }, { w, w * 0.6, 0 }, 7), fin) end
		for i = 0, 4 do local a = -0.5 + i * 0.42 spine(head, V(0, 3.17 + math.cos(a) * 0.4, 0.02 + math.sin(a) * 0.42), V(0, math.cos(a), math.sin(a)), 0.3 + 0.1 * math.sin(i / 4 * math.pi), 0.09) end
		for i = 0, 6 do local y = 2.72 - i * 0.29 spine(torso, V(0, y, lerpKeys({ { 0.6, 0.52 }, { 1.05, 0.55 }, { 1.6, 0.49 }, { 2.2, 0.46 }, { 2.7, 0.46 } }, y)), V(0, 0.45, 0.89), 0.3 - i * 0.022, 0.085) end
		limbs(group, add, { hip = { 0.3, 0.7 }, leg = 0.17, shoulder = { 0.38, 2.16, -0.02 }, arm = 0.11, reach = 1.0, skin = skin })
		local a, b, p, r = tail(group, add, { { 0, 0.75, 0.38, 0.3 }, { -0.04, 0.36, 0.95, 0.21 }, { -0.2, 0.22, 1.6, 0.14 }, { -0.55, 0.5, 2.15, 0.08 }, { -0.8, 0.95, 2.05, 0 } }, skin)
		for i = 4, 19, 3 do spine(i < 13 and a or b, p[i] + V(0, r[i], 0), V(0, 1, 0), 0.2 - i * 0.005, 0.06) end
		return groups, V(1.5, 3.9, 1.8)
	end

	------------------------------------------------------------------ how they carry themselves
	-- Never quite still: a sway, a look round, the tail a beat behind. own: { how far they sway, how quick, how far the jaw drops }
	local function manner(own)
		return function(r, dt, t)
			local q = k.gait(r, dt, t, 0.8, 1.3)
			local idle, hop, jaw = 1 - q.go, 0, 0
			local w = q.w * own[2]
			q.roll += own[1] * math.sin(w) * idle
			q.look = T.spring(r, "look", 0.6 * math.noise(math.floor(q.w / 3.1) * 5.1, r.seed) * idle, dt, 60, 9)
			q.nod = 0.05 * math.sin(w * 2) * idle
			q.arm.L, q.arm.R = q.arm.L + 0.1 * math.sin(w), q.arm.R - 0.1 * math.sin(w)
			if r.act then
				local n = t - r.actT
				if r.act == "talk" then
					if n < 2.6 then jaw = own[3] * math.abs(math.sin(n * 13)) * (0.6 + 0.4 * math.sin(n * 5)) q.nod -= 0.06 q.look *= 0.2 else r.act = nil end
				else
					local hops = r.act == "cheer" and 3 or 1
					if n < hops * 0.42 then
						local f = n % 0.42 / 0.42
						hop = 0.75 * 4 * f * (1 - f)
						jaw = own[3] * 0.8
						q.out.L, q.out.R = 0.9, 0.9
						if hops == 3 then q.arm.L, q.arm.R = 2.2, 2.2 else q.arm.R = 2.4 end
					else r.act = nil end
				end
			end
			q.lift += hop
			local base, P = k.wear(r, t, q)
			P.jaw = A(-jaw, 0, 0)
			local swing = T.spring(r, "tail", 0.35 * math.sin(w * 0.9 + 0.6) + q.s * 0.4 * q.go, dt, 50, 6)
			P.tail, P.tip = A(-hop * 0.4, swing, 0), A(-hop * 0.3, swing * 0.9, 0)
			return base, P
		end
	end
	X.pose.salamander = manner({ 0.05, 2.1, 0.32 })
	X.pose.turtle = manner({ 0.025, 1.1, 0.2 })
	X.pose.crocodile = manner({ 0.035, 1.7, 0.3 })
	X.pose.iguana = manner({ 0.03, 2.4, 0.26 })
end
