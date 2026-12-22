--[[ The Exiles: the carapacians left on Earth long after the end of it (acts 2 to 4). None of them wants a fight: they stand about in the
places they were given (server/Exiles, in the lobby). Measured off the panels at one scale, 167.6 panel pixels (blown up by 3) to a stud.

THE WAYWARD VAGABOND (00666 and 00724 full length, 00684 and 01039_3 the face, 00719 nearly from the front, 01362_3). 905 tall, the hood 565
wide: two thirds of his height. Signature shapes: a hood folded like a paper hat, a point out in front, a point behind and one at each side;
the black slit under it with a round white eye and a tired little line below; a cloak wound round him that comes to one long corner. Breaks:
the hood, the beak of a jaw, legs like wire, the can. Asymmetry: the corner of the cloak on one side, the sash, one hand full. Attitude: head
pushed out in front of him, about to ask what that is. The sash is black with a label off a jar round it: MAYO, and an R he chalked on himself.

THE PEREGRINE MENDICANT (00892 and 01128_2 full length, 00894, 01039_2 and 01116 the face, 01039_4 the sword, 01120). 1118 tall without the
cap. Signature shapes: a round hood that runs back into a horn and hangs; two black eyes with a line under each, in a white face behind a
window of cloth; a tall narrow cloak in long upright folds; a mail carrier's cap with a gold bird. Breaks: the horn, the cap's peak, the sword
through her wraps, the parcel. Asymmetry: the parcel in one arm, the sword on the other side, the cap a little off straight. Attitude: she has
walked a long way with this and is going to deliver it. ]]

return function(T)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local link, spline, boxy, lathe, box, disc, plate, skin, outward = T.link, T.spline, T.boxy, T.lathe, T.box, T.disc, T.plate, T.skin, T.outward
	local lerpKeys, ease, spring, PAPER = T.lerpKeys, T.ease, T.spring, T.PAPER
	-- Written as the panels have them, and k takes each to where the lobby's light gives the panel's colour back (judged there, not on a grey stage).
	local function rgb(h, k) local c = Color3.fromHex(h) k = k or 0.8 return Color3.new(math.min(c.R * k, 1), math.min(c.G * k, 1), math.min(c.B * k, 1)) end
	local BLACK, GREY, BONE = Color3.fromHex("0B0B0D"), Color3.fromHex("46464C"), rgb("E7E7E7", 0.95)
	local E = { looks = { vagabond = { {} }, mendicant = { {} } }, moves = { "hello", "cheer" }, parts = {}, pose = {} }

	local function groupsOf()
		local groups = {}
		local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
		local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
		return groups, group, add
	end
	local function limb(group, add, up, down, parent, ctrl, opts)
		local p, r = spline(ctrl, 32)
		add(group(up, CF(p[1]), parent), link(p, r, 1, 17, false, true, 10, 0), opts)
		local low = group(down, CF(p[17]), up)
		add(low, link(p, r, 17, 33, true, false, 10, 0), opts)
		return p[33], (p[33] - p[31]).Unit
	end
	local function foot(add, g, at, yaw, len, w, h, opts) -- a flat-bottomed oval
		local cf = CF(at.X, 0, at.Z) * A(0, yaw, 0) * CF(0, 0, -len * 0.3)
		add(g, Sculpt.shape():blob(cf * CF(0, h * 0.5, 0), w, h * 0.6, len / 2, 16):warp(function(p) return V(p.X, math.max(p.Y, 0.01), p.Z) end), opts)
	end
	-- A carapacian's hand: a small palm and four fingers that come to points. h: at the wrist, -Z out along the arm, +Y its back.
	local function hand(add, g, h, size, curl, opts)
		add(g, Sculpt.shape():blob(h * CF(0, 0, -0.11 * size), 0.13 * size, 0.075 * size, 0.17 * size, 12), opts)
		for i = 1, 4 do
			local thumb = i == 4
			local c = h * CF((thumb and -0.1 or (i - 2) * 0.075) * size, 0, (thumb and -0.06 or -0.22) * size) * A(-0.2, thumb and 0.9 or (2 - i) * 0.22, 0)
			local pts, rad = {}, { 0.045, 0.045, 0.036, 0 }
			for k = 0, 3 do
				local a = curl * k / 3 * 1.6
				pts[k + 1] = c * V(0, -math.sin(a) * 0.09 * k * size, -math.cos(a * 0.6) * 0.1 * k * size)
				rad[k + 1] *= size
			end
			add(g, Sculpt.shape():tube(pts, rad, 7), opts)
		end
	end
	local function wire(points, w, sides)
		local r = {}
		for i = 1, #points do r[i] = w end
		return Sculpt.shape():tube(points, r, sides or 5)
	end

	--[[ Cloth wound round a body. keys: { y, half width, front z, back z }. at(a, y): the point a degrees round from the front (+ towards his
	right hand, +X). tube(low, high, out): the cloth between two hems, each a height or a function of a. ]]
	local function wound(keys, k)
		local w, f, b = {}, {}, {}
		for i, q in keys do w[i], f[i], b[i] = { q[1], q[2] }, { q[1], q[3] }, { q[1], q[4] } end
		local function at(a, y, out)
			local t = math.rad(a)
			local rx, z0, z1 = lerpKeys(w, y), lerpKeys(f, y), lerpKeys(b, y)
			local e = boxy(t, k)
			return V(math.sin(t) * (rx * e + (out or 0)), y, (z0 + z1) / 2 - math.cos(t) * ((z1 - z0) / 2 * e + (out or 0)))
		end
		local function height(h, a) return type(h) == "function" and h(a) or h end
		local function tube(low, high, out, rows, col)
			local rings, n = {}, 48
			for i = 0, rows do
				local pts, mid = {}, 0
				for j = 0, n - 1 do
					local a = j / n * 360 - 180
					local y0, y1 = height(low, a), height(high, a)
					pts[j + 1] = at(a, y0 + (y1 - y0) * i / rows, out)
					mid += pts[j + 1].Y / n
				end
				rings[i + 1] = { cf = CF(0, mid, (lerpKeys(f, mid) + lerpKeys(b, mid)) / 2), pts = pts, col = col }
			end
			return Sculpt.shape():loft(rings, n)
		end
		return at, tube
	end
	local function along(at, pts, out, w) -- a fold: a line laid on the cloth through { degrees, y }
		local ctrl = {}
		for i, q in pts do ctrl[i] = { q[1], q[2], 0, 0 } end
		local p, list = spline(ctrl, 8 * (#pts - 1)), {}
		for i, q in p do list[i] = at(q.X, q.Y, out) end
		return wire(list, w)
	end
	local function hemmed(keys) -- a hem's height from { degrees, y }, -180 to 180
		return function(a) return lerpKeys(keys, (a + 180) % 360 - 180) end
	end

	------------------------------------------------------------------ THE WAYWARD VAGABOND
	local TAN, SEAM, SHADE = rgb("887C67", 0.78), rgb("B4A98F", 0.9), rgb("5F5546", 0.6)
	local function cloth(w) return { color = TAN, ink = w or 0.045, inkColor = SHADE, crease = 38, soft = 0.25 } end
	local fold = { color = SEAM, ink = 0 }
	-- Rings with a corner in front, at each side and behind: { front, right side, back }, as points. bulge rounds the edges between.
	local function folded(list, bulge)
		local function corner(q, c) return c == 0 and q[1] or c == 1 and q[2] or c == 2 and q[3] or V(-q[2].X, q[2].Y, q[2].Z) end
		local function on(q, a) -- a: 0 front, 1 his right, 2 behind, 3 his left
			a %= 4
			local e = math.floor(a)
			local u, p, r = a - e, corner(q, e), corner(q, (e + 1) % 4)
			local out = (p + r) / 2 - (q[1] + q[3]) / 2
			return p:Lerp(r, u) + out * V(1, 0, 1) * (bulge or 0.12) * 4 * u * (1 - u)
		end
		local rings = {}
		for i, q in list do
			local pts = {}
			for j = 0, 31 do pts[j + 1] = on(q, j / 8) end
			rings[i] = { cf = CF((q[1] + q[3]) / 2), pts = pts, col = q.col }
		end
		return Sculpt.shape():loft(rings, 32), function(a, v, out) -- v: along the rings, from 1
			local i = math.clamp(math.floor(v), 1, #list - 1)
			local p = on(list[i], a):Lerp(on(list[i + 1], a), v - i)
			local mid = (list[i][1] + list[i][3]):Lerp(list[i + 1][1] + list[i + 1][3], v - i) / 2
			return p + ((p - mid) * V(1, 0, 1)).Unit * (out or 0.01) + V(0, i == 1 and (out or 0.01) or 0, 0)
		end
	end
	local function foldOn(at, a0, v0, a1, v1, w, out)
		local pts = {}
		for i = 0, 12 do pts[i + 1] = at(a0 + (a1 - a0) * i / 12, v0 + (v1 - v0) * i / 12, out or 0.012) end
		return wire(pts, w or 0.026)
	end
	local LETTERS = { -- in units of the letter's height, from its left foot
		M = { { { 0, 0 }, { 0.1, 1 }, { 0.36, 0.35 }, { 0.62, 1 }, { 0.72, 0 } } },
		A = { { { 0, 0 }, { 0.32, 1 }, { 0.64, 0 } }, { { 0.12, 0.38 }, { 0.52, 0.38 } } },
		Y = { { { 0, 1 }, { 0.3, 0.5 }, { 0.6, 1 } }, { { 0.3, 0.5 }, { 0.3, 0 } } },
		O = { { { 0.3, 0 }, { 0.04, 0.25 }, { 0.04, 0.75 }, { 0.3, 1 }, { 0.56, 0.75 }, { 0.56, 0.25 }, { 0.3, 0 } } },
		R = { { { 0, 0 }, { 0.02, 1 }, { 0.44, 0.92 }, { 0.46, 0.6 }, { 0.04, 0.46 }, { 0.54, 0 } } },
	}

	function E.parts.vagabond()
		local groups, group, add = groupsOf()
		local tar = { color = BLACK, ink = 0.022, inkColor = GREY }
		local torso = group("torso", CF(0, 1.7, 0))
		local at, tube = wound({ { 0.9, 1.0, -0.84, 0.87 }, { 1.52, 0.98, -0.83, 0.86 }, { 2.0, 0.95, -0.82, 0.81 }, { 2.6, 0.9, -0.82, 0.72 }, { 3.19, 0.8, -0.8, 0.55 }, { 3.6, 0.68, -0.72, 0.38 }, { 4.05, 0.46, -0.5, 0.25 } }, 2.4)
		-- the wrap underneath, straight along the bottom, and the one over it that ends in a corner
		add(torso, tube(1.5, 3.0, -0.05, 5), cloth(0.03))
		local hem = hemmed({ { -180, 1.95 }, { -100, 1.7 }, { -25, 1.6 }, { 48, 0.95 }, { 128, 2.45 }, { 160, 2.5 }, { 180, 1.95 } })
		add(torso, tube(hem, 4.05, 0, 12), cloth())
		local edge = {}
		for i = 0, 60 do local a = -180 + i * 6 edge[i + 1] = at(a, hem(a) + 0.03, 0.02) end
		add(torso, wire(edge, 0.042, 6), fold)
		for i = 0, 6 do local a = 138 + i * 11 add(torso, along(at, { { a, 1.54 }, { a, 2.1 } }, -0.045, 0.022), fold) end
		for _, q in { { { 126, 1.97 }, { 70, 2.55 }, { 20, 3.19 } }, { { 84, 1.36 }, { 48, 1.9 }, { 12, 2.5 } }, { { 150, 2.52 }, { 104, 3.0 }, { 60, 3.55 } },
			{ { 20, 3.19 }, { -40, 3.0 }, { -100, 2.5 }, { -165, 2.05 } }, { { 12, 2.5 }, { -45, 2.25 }, { -90, 1.74 } }, { { -30, 3.6 }, { -90, 3.2 }, { -170, 2.8 } }, { { 165, 2.6 }, { 172, 3.3 }, { 178, 3.9 } } } do
			add(torso, along(at, q, 0.012, 0.024), fold)
		end

		-- the sash: over his right shoulder and down to his left hip; the label is wound round it
		local function mid(a) return 2.88 + 0.86 * math.cos(math.rad(a - 78)) end
		local function strip(a0, a1, half, out, n)
			local rings = {}
			for i = 0, n do
				local a = a0 + (a1 - a0) * i / n
				local y = mid(a)
				local p = at(a, y)
				local o = (at(a, y, 1) - p).Unit
				local go = (at(a - 2, mid(a - 2)) - at(a + 2, mid(a + 2))).Unit
				local up = o:Cross(go).Unit
				if up.Y < 0 then up = -up end
				rings[i + 1] = { cf = CF(p), pts = { p + up * half - o * 0.05, p + up * half + o * out, p - up * half + o * out, p - up * half - o * 0.05 } }
			end
			return Sculpt.shape():loft(rings, 4)
		end
		add(torso, strip(-180, 178, 0.13, 0.05, 72), { color = BLACK, ink = 0.02, inkColor = GREY, crease = 50 })
		add(torso, strip(26, -56, 0.235, 0.085, 24), { color = rgb("C4C4C4", 0.9), ink = 0.022, inkColor = rgb("6E6E6E"), crease = 50, soft = 0.5 })
		local a = 17 -- degrees round, falling as the word runs to the reader's right
		for i, c in { "M", "A", "Y", "O", "R" } do
			local tall, wide = c == "R" and 0.32 or 0.25, 15.5
			for _, stroke in LETTERS[c] do
				local pts = {}
				for k = 1, #stroke - 1 do
					for u = 0, 3 do
						local x, y = stroke[k][1] + (stroke[k + 1][1] - stroke[k][1]) * u / 3, stroke[k][2] + (stroke[k + 1][2] - stroke[k][2]) * u / 3
						local d = a - x * wide
						table.insert(pts, at(d, mid(d) + (y - 0.5) * tall, 0.095))
					end
				end
				add(torso, wire(pts, c == "R" and 0.026 or 0.019), { color = c == "R" and rgb("FF5A36", 0.85) or rgb("7E2A2A"), ink = 0 })
			end
			a -= 14
		end

		------------------------------------------------ the hood
		local head = group("head", CF(0, 3.75, 0), "torso")
		local cap, capAt = folded({
			{ V(0, 5.42, -0.74), V(0.07, 5.42, -0.66), V(0, 5.42, -0.58) },
			{ V(0, 4.82, -2.3), V(1.42, 4.74, -0.62), V(0, 5.02, 1.12) },
			{ V(0, 4.73, -2.12), V(1.32, 4.64, -0.62), V(0, 4.92, 1.0) },
			{ V(0, 4.3, -0.95), V(0.82, 4.12, -0.45), V(0, 4.12, 0.36) },
			{ V(0, 3.72, -0.55), V(0.58, 3.7, -0.2), V(0, 3.72, 0.3) },
		}, 0.1)
		add(head, cap, cloth(0.05))
		local rim = {}
		for i = 0, 64 do rim[i + 1] = capAt(i / 16, 2.5, 0.0) end
		add(head, wire(rim, 0.05, 6), fold)
		for _, q in { { 2.0, 1.1, 0.62, 2 }, { 1.62, 1.3, 1.05, 2 }, { 2.35, 1.1, 3.4, 2 }, { 2.75, 1.4, 2.95, 2 }, { 1.4, 2.95, 0.7, 3.95 }, { 1.7, 3.1, 1.1, 4.4 }, { 2.4, 3.0, 3.2, 4.0 }, { 2.15, 3.1, 2.8, 4.4 } } do
			add(head, foldOn(capAt, q[1], q[2], q[3], q[4]), fold)
		end
		local jaw, jawAt = folded({
			{ V(0, 4.0, -1.78), V(0.84, 3.95, -0.72), V(0, 3.95, 0.0), col = SHADE },
			{ V(0, 4.09, -2.02), V(1.0, 3.98, -0.72), V(0, 3.96, 0.2) },
			{ V(0, 3.6, -1.46), V(0.76, 3.62, -0.55), V(0, 3.7, 0.24) },
			{ V(0, 3.2, -0.92), V(0.46, 3.28, -0.3), V(0, 3.5, 0.2) },
		}, 0.12)
		add(head, jaw, cloth(0.05))
		local lip = {}
		for i = 0, 64 do lip[i + 1] = jawAt(i / 16, 2, 0.0) end
		add(head, wire(lip, 0.036, 6), fold)
		for _, v in { 2.45, 2.95, 3.5 } do
			for s = -1, 1, 2 do add(head, foldOn(jawAt, s * 0.02, v, s * 1.5, v - 0.35, 0.022), fold) end
		end
		add(head, Sculpt.shape():blob(CF(0, 4.34, -0.98), 0.74, 0.46, 0.68, 24), { color = BLACK, ink = 0 })
		for s = -1, 1, 2 do -- the eyes: a round white one and the line under it
			local p = V(s * 0.27, 4.42, -1.56)
			local c = CFrame.lookAt(p, p + V(s * 0.32, 0.05, -1))
			add(head, disc(c, 0.115, -0.04, 0.03, 18), { color = rgb("FFFFFF", 0.95), ink = 0, facing = PAPER })
			local under = {}
			for i = 0, 6 do local t = (i / 6 - 0.5) * 1.9 under[i + 1] = c * V(math.sin(t) * 0.115, -0.085 - math.cos(t) * 0.075, -0.035) end
			add(head, wire(under, 0.017), { color = rgb("FFFFFF", 0.95), ink = 0, facing = PAPER })
		end

		------------------------------------------------ arms, a can, legs
		local wrist, dir = limb(group, add, "armR", "foreR", "torso", { { 0.5, 3.4, -0.1, 0.1 }, { 1.2, 2.85, -0.12, 0.095 }, { 1.32, 2.42, -0.5, 0.09 }, { 1.12, 2.3, -1.05, 0.085 } }, tar)
		local h = group("handR", CF(wrist), "foreR")
		hand(add, h, CFrame.lookAt(wrist, wrist + dir, V(1, 0.2, 0)), 1.1, 0.75, tar)
		local can = CF(0.93, 2.36, -1.36)
		add(h, lathe({ { -0.3, 0 }, { -0.299, 0.25 }, { -0.26, 0.27 }, { 0.26, 0.27 }, { 0.299, 0.25 }, { 0.3, 0 } }, 1, 24):place(can, 1), { color = rgb("9A9A9C", 0.85), ink = 0.03, inkColor = rgb("4A4A4E"), crease = 50 })
		add(h, lathe({ { -0.17, 0 }, { -0.169, 0.282 }, { 0.17, 0.282 }, { 0.171, 0 } }, 1, 24):place(can, 1), { color = rgb("D8D8D4", 0.85), ink = 0, crease = 50 })
		local x = 0.36
		for _, c in { "Y", "A", "M" } do -- YAM: the word goes round it
			for _, stroke in LETTERS[c] do
				local pts = {}
				for k = 1, #stroke - 1 do for u = 0, 2 do
					local sx, sy = stroke[k][1] + (stroke[k + 1][1] - stroke[k][1]) * u / 2, stroke[k][2] + (stroke[k + 1][2] - stroke[k][2]) * u / 2
					local t = (x - sx * 0.2) / 0.27
					table.insert(pts, can * V(math.sin(t) * 0.29, (sy - 0.5) * 0.2, -math.cos(t) * 0.29))
				end end
				add(h, wire(pts, 0.013), { color = rgb("A03030"), ink = 0 })
			end
			x -= 0.2
		end
		wrist, dir = limb(group, add, "armL", "foreL", "torso", { { -0.5, 3.4, -0.1, 0.1 }, { -1.18, 2.9, 0.02, 0.095 }, { -1.36, 2.35, -0.1, 0.09 }, { -1.3, 1.88, -0.42, 0.085 } }, tar)
		hand(add, group("handL", CF(wrist), "foreL"), CFrame.lookAt(wrist, wrist + dir, V(-1, 0.3, 0)), 1.1, 0.3, tar)
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local ankle = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.46, 1.62, 0.0, 0.075 }, { s * 0.48, 1.15, -0.05, 0.068 }, { s * 0.48, 0.65, -0.02, 0.066 }, { s * 0.5, 0.16, 0.1, 0.07 } }, tar)
			foot(add, group("foot" .. L, CF(ankle), "shin" .. L), ankle, -s * 0.22, 0.95, 0.19, 0.27, tar)
		end
		return groups, V(2.2, 5.4, 2.6)
	end

	------------------------------------------------------------------ THE PEREGRINE MENDICANT
	local ASH, RIB, SOOT = rgb("868C9A", 0.86), rgb("B4B8C4", 0.95), rgb("4C4C54", 0.7)
	local function wool(w) return { color = ASH, ink = w or 0.045, inkColor = SOOT, crease = 60, soft = 0.25 } end
	local rib = { color = RIB, ink = 0 }
	local HY, HZ, HW, HH, HD = 5.5, -1.2, 0.94, 0.9, 0.95 -- the ball of her hood: its middle and its radii
	local function face(x, y) return V(x, y, HZ - HD * math.sqrt(math.max(0.001, 1 - (x / HW) ^ 2 - ((y - HY) / HH) ^ 2))) end
	local function window(w, low, high, flat) -- an opening: flat along the bottom, arched over the top
		local t = { { -w, low }, { 0, low }, { w, low } }
		for i = 1, 9 do
			local a = i / 10 * math.pi
			table.insert(t, { math.cos(a) * w, flat + (high - flat) * math.sin(a) ^ 0.7 })
		end
		return t
	end

	-- The Regisword, point down from the hilt at the origin; a king's crown and cross for a pommel.
	local function regisword(add, g, cf)
		local iron = { color = BLACK, ink = 0.022, inkColor = rgb("9A9AA0") }
		local function put(s, o) add(g, s:place(cf, 1), o or iron) end
		put(Sculpt.shape():loft({ { cf = CF(0, -0.1, 0) * A(math.pi / 2, 0, 0), rx = 0.11, ry = 0.035 }, { cf = CF(0, -1.9, 0) * A(math.pi / 2, 0, 0), rx = 0.08, ry = 0.028 }, { cf = CF(0, -2.3, 0), rx = 0, ry = 0 } }, 4))
		for s = -1, 1, 2 do
			local p, r = spline({ { 0, 0, 0, 0.075 }, { s * 0.2, -0.05, 0, 0.07 }, { s * 0.36, 0.06, 0, 0.06 }, { s * 0.46, 0.22, 0, 0.0 } }, 10)
			put(Sculpt.shape():tube(p, r, 8))
		end
		put(Sculpt.shape():blob(CF(0, 0, 0), 0.1, 0.11, 0.09, 12))
		put(lathe({ { 0, 0 }, { 0.001, 0.05 }, { 0.55, 0.055 }, { 0.6, 0.1 }, { 0.65, 0.1 }, { 0.8, 0.13 }, { 0.86, 0.06 }, { 0.861, 0 } }, 1, 12))
		put(box(CF(0, 1.0, 0), 0.07, 0.3, 0.06, 0.012)) put(box(CF(0, 1.04, 0), 0.24, 0.08, 0.06, 0.012))
	end

	function E.parts.mendicant()
		local groups, group, add = groupsOf()
		local shell = { color = BONE, ink = 0.022, inkColor = rgb("8C8C90"), soft = 0.3 }
		local torso = group("torso", CF(0, 1.8, 0))
		local at, tube = wound({ { 1.3, 0.9, -0.79, 0.71 }, { 1.7, 0.88, -0.78, 0.72 }, { 2.7, 0.86, -0.74, 0.76 }, { 3.6, 0.81, -0.76, 0.72 }, { 4.4, 0.7, -0.78, 0.55 }, { 4.9, 0.55, -0.76, 0.35 }, { 5.35, 0.4, -0.66, 0.12 } }, 2.3)
		add(torso, tube(1.72, 3.2, -0.05, 5), wool(0.03))
		local hem = hemmed({ { -180, 1.95 }, { -128, 1.72 }, { -118, 1.4 }, { -50, 1.76 }, { -22, 1.52 }, { 0, 1.62 }, { 22, 1.52 }, { 50, 1.76 }, { 118, 1.36 }, { 128, 1.72 }, { 180, 1.95 } })
		add(torso, tube(hem, 5.35, 0, 14), wool())
		local edge = {}
		for i = 0, 72 do local a = -180 + i * 5 edge[i + 1] = at(a, hem(a) + 0.03, 0.02) end
		add(torso, wire(edge, 0.036, 6), rib)
		for s = -1, 1, 2 do
			local d = s < 0 and 0.12 or 0
			for _, q in { { { 127, 1.6 }, { 127, 2.6 }, { 111, 3.67 }, { 97, 4.15 }, { 69, 4.5 } }, { { 83, 1.6 }, { 92, 2.8 }, { 78, 3.55 }, { 53, 4.0 } }, { { 50, 1.8 }, { 53, 2.8 }, { 23, 3.55 } },
				{ { 69, 4.5 }, { 40, 4.0 }, { 14, 3.45 } }, { { 69, 4.5 }, { 95, 4.85 }, { 130, 5.1 } } } do
				local pts = {}
				for i, c in q do pts[i] = { s * c[1], c[2] + d } end
				add(torso, along(at, pts, 0.012, 0.03), rib)
			end
			for _, y in { 3.62, 2.9, 2.15 } do add(torso, along(at, { { s * 126, y + d }, { s * 150, y + d - 0.03 }, { s * 178, y + 0.06 } }, 0.012, 0.024), rib) end
		end
		regisword(add, torso, CF(at(104, 3.0, 0.1)) * A(0.42, 0, 0) * A(0, math.pi / 2, 0) * CF(0, 0.25, 0))
		local belt, thick = {}, {} -- the turn of cloth it is pushed through goes right round her, and over the blade
		for i = 0, 72 do
			local a = i * 5
			local over = 0.13 * math.exp(-((a - 97) / 20) ^ 2)
			belt[i + 1], thick[i + 1] = at(a, 2.72 - 0.2 * math.cos(math.rad(a - 97)), 0.02 + over), 0.085
		end
		add(torso, Sculpt.shape():tube(belt, thick, 7, 1), wool(0.022))

		------------------------------------------------ the hood: a ball in front, a horn behind, one tube
		local head = group("head", CF(0, 5.0, -0.45), "torso")
		local rings, n = {}, 32
		for i = 0, 9 do
			local t = i / 9 * math.pi / 2
			rings[i + 1] = { cf = CF(0, HY, HZ - math.cos(t) * HD), rx = HW * math.sin(t), ry = HH * math.sin(t) }
		end
		local HORN = { { 0, HY, HZ, 0.92 }, { 0, 5.68, -0.75, 0.93 }, { 0, 5.96, -0.2, 0.7 }, { 0, 6.17, 0.3, 0.47 }, { 0, 5.93, 0.82, 0.35 }, { 0, 5.42, 1.06, 0.22 }, { 0, 4.98, 1.06, 0.12 } }
		local p, r = spline(HORN, 40)
		for i = 2, #p do
			local d = (p[math.min(i + 1, #p)] - p[i - 1]).Unit
			rings[#rings + 1] = { cf = CFrame.lookAt(p[i], p[i] - d, V(1, 0, 0)) * A(0, 0, math.pi / 2), rx = r[i] * 1.0, ry = r[i] * 0.98 }
		end
		-- the ends of the horn hang on their own joint, from ring CUT on
		local CUT = 10 + 21
		local front, tail = {}, {}
		for i, q in rings do if i <= CUT + 1 then table.insert(front, q) end if i >= CUT - 1 then table.insert(tail, q) end end
		table.insert(tail, { cf = CF(0, 4.86, 1.05), rx = 0, ry = 0 })
		add(head, Sculpt.shape():loft(front, n), wool(0.05))
		local horn = group("horn", CF(rings[CUT].cf.Position), "head")
		for i, q in tail do if i <= 2 then tail[i] = { cf = q.cf, rx = q.rx * 1.015, ry = q.ry * 1.015 } end end
		add(horn, Sculpt.shape():loft(tail, n), wool(0.05))
		for _, i in { 15, 20, 25, 29, 34, 39, 43, 47 } do
			local q, pts = rings[i], {}
			for j = 0, 28 do local a = j / 28 * TAU pts[j + 1] = q.cf * V(math.cos(a) * (q.rx * (i > CUT and 1.0 or 1) + 0.012), math.sin(a) * (q.ry + 0.012), 0.05 * math.sin(a * 2)) end
			add(i > CUT and horn or head, wire(pts, 0.028), rib)
		end
		-- the window in it, her face behind, and the wrap over her mouth
		plate(add, head, face, window(0.66, 5.3, 5.9, 5.52), 0.02, { color = rgb("5E5E62"), ink = 0 }, { 0, 5.55 })
		plate(add, head, face, window(0.54, 5.33, 5.74, 5.52), 0.045, { color = rgb("F2F2F2", 0.9), ink = 0, facing = PAPER }, { 0, 5.5 })
		local frame, over = window(0.69, 5.28, 5.93, 5.52), {}
		for i, q in frame do
			local w = frame[i % #frame + 1]
			for u = 0, 3 do local x, y = q[1] + (w[1] - q[1]) * u / 4, q[2] + (w[2] - q[2]) * u / 4 table.insert(over, face(x, y) + outward(face, x, y) * 0.045) end
		end
		table.insert(over, over[1])
		add(head, wire(over, 0.062, 7), { color = ASH, ink = 0.02, inkColor = SOOT })
		for i, y in { 5.12, 4.95, 4.8 } do
			local pts, w = {}, 0.64 - i * 0.1
			for k = 0, 14 do local x = -w + 2 * w * k / 14 pts[k + 1] = face(x, y + 0.05 * (x / w) ^ 2) + V(0, 0, -0.01) end
			add(head, wire(pts, 0.026), rib)
		end
		for s = -1, 1, 2 do
			local q = face(s * 0.2, 5.5)
			local c = CFrame.lookAt(q, q + outward(face, s * 0.2, 5.5)) * CF(0, 0, -0.05)
			add(head, Sculpt.shape():blob(c * A(math.pi / 2, 0, 0), 0.075, 0.03, 0.065, 14), { color = BLACK, ink = 0 })
			add(head, wire({ c * V(-0.06, -0.12, -0.005), c * V(0.06, -0.12, -0.005) }, 0.012), { color = BLACK, ink = 0 })
		end

		------------------------------------------------ the mail cap
		local seat = CF(0, 6.24, -1.1) * A(-0.06, 0, 0.09)
		local hat = group("hat", CF(0, 6.2, -1.1), "head")
		local function put(s, o) add(hat, s:place(seat, 1), o) end
		local navy = { color = rgb("37366F", 1.15), ink = 0.04, inkColor = rgb("16162E"), soft = 0.2 }
		put(lathe({ { -0.12, 0 }, { -0.119, 0.68 }, { 0.2, 0.7 }, { 0.201, 0 } }, 1.0, 36), { color = rgb("262A48", 1.1), ink = 0.035, inkColor = rgb("10101E"), crease = 50 })
		put(lathe({ { 0.14, 0 }, { 0.141, 0.68 }, { 0.3, 0.84 }, { 0.46, 0.9 }, { 0.6, 0.84 }, { 0.68, 0.55 }, { 0.7, 0 } }, 1.0, 36):warp(function(q) return V(q.X, q.Y + 0.1 * math.clamp(-q.Z, -1, 1), q.Z) end), navy)
		-- the peak: half a ring that dips as it goes out
		local peak = {}
		for i = 0, 6 do
			local k = i / 6
			local pts = {}
			for j = 0, 23 do
				local up = j < 12
				local t = up and j / 11 or (23 - j) / 11
				local a = math.rad(-78 + 156 * t)
				local rad = 0.64 + 0.5 * k * math.cos(a * 0.92) ^ 0.6
				pts[j + 1] = V(math.sin(a) * rad, -0.05 - 0.2 * k ^ 1.4 + (up and 0.03 or -0.03), -math.cos(a) * rad)
			end
			peak[i + 1] = { cf = CF(0, -0.05 - 0.2 * k ^ 1.4, -0.4 - 0.3 * k), pts = pts }
		end
		put(Sculpt.shape():loft(peak, 24), { color = rgb("444147", 1.1), ink = 0.03, inkColor = rgb("1C1C20"), crease = 50 })
		-- the bird: a body, a head with a beak, and a wing up behind
		local gold, B = { color = rgb("F0D010", 0.86), ink = 0.018, inkColor = rgb("6A5A08") }, CF(0, 0.38, -0.89) * A(-0.12, 0, 0)
		for _, q in { { { 0.02, -0.02 }, { 0.24, 0.02 }, { 0.12, 0.09 }, { 0.02, 0.1 }, { -0.12, 0.06 }, { -0.22, 0.0 }, { -0.1, -0.06 } }, { { 0.02, 0.04 }, { 0.14, 0.2 }, { 0.0, 0.15 }, { -0.1, 0.05 } }, { { 0.0, -0.03 }, { 0.1, -0.14 }, { -0.02, -0.1 }, { -0.08, -0.03 } } } do
			local a, b, c = {}, {}, V(0, 0, 0)
			for i, e in q do a[i], b[i] = B * V(e[1], e[2], 0.03), B * V(e[1], e[2], -0.035) c += b[i] / #q end
			put(Sculpt.shape():loft({ { cf = CF(c) * CF(0, 0, 0.06), pts = a }, { cf = CF(c), pts = b } }, #q), gold)
		end

		------------------------------------------------ the parcel in one arm, a letter in the other hand, legs
		local wrist, dir = limb(group, add, "armL", "foreL", "torso", { { -0.42, 4.5, -0.1, 0.12 }, { -1.12, 3.85, -0.05, 0.11 }, { -1.18, 3.2, -0.5, 0.1 }, { -0.6, 2.98, -1.22, 0.09 } }, shell)
		local h = group("handL", CF(wrist), "foreL")
		hand(add, h, CFrame.lookAt(wrist, wrist + dir, V(0, -1, 0.1)), 1.2, 0.1, shell)
		local at1 = CF(-0.5, 3.4, -1.24) * A(0, 0.22, 0.05)
		add(h, box(at1, 0.78, 0.72, 0.72, 0.03), { color = rgb("1272CC", 1), ink = 0.035, inkColor = rgb("08305C"), crease = 40 })
		add(h, box(at1 * CF(0.04, 0.37, -0.08) * A(0, 0.2, 0), 0.34, 0.03, 0.22, 0.008), { color = rgb("F0F0F0", 0.9), ink = 0.012, inkColor = rgb("08305C"), crease = 40 })
		wrist, dir = limb(group, add, "armR", "foreR", "torso", { { 0.42, 4.5, -0.1, 0.12 }, { 1.1, 3.9, -0.12, 0.11 }, { 1.24, 3.35, -0.5, 0.1 }, { 1.08, 3.5, -1.12, 0.085 } }, shell)
		h = group("handR", CF(wrist), "foreR")
		hand(add, h, CFrame.lookAt(wrist, wrist + dir, V(0.9, 0.4, 0)), 1.2, 0.7, shell)
		local letter = CF(1.0, 3.78, -1.38) * A(0.15, 0.1, -0.18)
		local torn = { { 0.42, -0.26 }, { 0.42, 0.2 }, { 0.3, 0.24 }, { 0.24, 0.16 }, { 0.1, 0.27 }, { -0.42, 0.27 }, { -0.42, -0.26 } }
		local a, b = {}, {}
		for i, e in torn do a[i], b[i] = letter * V(e[1], e[2], 0.012), letter * V(e[1], e[2], -0.012) end
		add(h, Sculpt.shape():loft({ { cf = letter * CF(0, 0, 0.02), pts = a }, { cf = letter * CF(0, 0, -0.02), pts = b } }, #torn), { color = rgb("B49E74", 1.1), ink = 0.018, inkColor = rgb("5E5032"), crease = 40 })
		add(h, box(letter * CF(-0.28, 0.14, -0.014), 0.17, 0.17, 0.012, 0.004), { color = rgb("2C96D8"), ink = 0, crease = 40 })
		for i = 0, 2 do add(h, box(letter * CF(0.08, 0.02 - i * 0.075, -0.014), 0.34 - i * 0.06, 0.018, 0.008, 0.002), { color = rgb("5E5032"), ink = 0, crease = 40 }) end
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local ankle = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.4, 1.85, 0.0, 0.1 }, { s * 0.42, 1.3, -0.05, 0.09 }, { s * 0.42, 0.75, -0.03, 0.08 }, { s * 0.44, 0.16, 0.08, 0.075 } }, shell)
			foot(add, group("foot" .. L, CF(ankle), "shin" .. L), ankle, -s * 0.2, 0.95, 0.2, 0.24, shell)
		end
		return groups, V(2, 7, 2.4)
	end

	------------------------------------------------------------------ motion
	local function gait(r, dt, t, reach, quick)
		local go = math.clamp(r.speed / 9, 0, 1)
		r.phase += dt * (1.2 + r.speed * quick)
		local s, w = math.sin(r.phase), t + r.seed
		return { go = go, s = s, w = w, breath = math.sin(w * 1.5), lift = 0.09 * math.abs(math.cos(r.phase)) * go, back = 0, lean = -0.05 * go, roll = 0.04 * s * go, twist = 0.05 * s * go, nod = 0, look = 0,
			arm = { L = 0.3 * s * go, R = -0.12 * s * go }, fore = { L = 0, R = 0 }, out = { L = 0.02, R = 0.02 }, leg = { L = -s * reach * go, R = s * reach * go } }
	end
	local function wear(r, t, q)
		if r.hurtT then
			local k = t - r.hurtT
			if k < 0.4 then q.nod += 0.2 * (1 - k / 0.4) else r.hurtT = nil end
		end
		local P = { torso = CF(0, 0.02 * q.breath * (1 - q.go), 0) * A(0, q.twist, 0), head = A(q.nod, q.look, -q.roll), hat = q.hat, horn = q.horn }
		for _, L in { "L", "R" } do
			local side = L == "L" and -1 or 1
			P["arm" .. L], P["fore" .. L] = A(q.arm[L], 0, side * q.out[L]), A(q.fore[L], 0, 0)
			P["leg" .. L], P["shin" .. L] = A(q.leg[L], 0, 0), A(-math.max(0, -q.leg[L]) * 0.9, 0, 0)
			P["foot" .. L] = A(-q.leg[L] * 0.5, 0, 0)
		end
		return CF(0, q.lift, q.back) * A(q.lean, 0, q.roll), P
	end
	-- Where somebody looks when nothing is going on: a new direction every few seconds, got to quickly and then held.
	local function glance(r, dt, w, every, far) return spring(r, "look", far * (math.noise(math.floor(w / every) * 7.3, r.seed) * 2), dt, 40, 10) end

	--[[ THE WAYWARD VAGABOND looks at everything, cocks his head at it, and shifts from foot to foot. "hello": his free arm goes up and he waves it.
	"cheer": both of them, and he hops. ]]
	function E.pose.vagabond(r, dt, t)
		local q = gait(r, dt, t, 0.62, 0.95)
		local idle = 1 - q.go
		q.look, q.nod = glance(r, dt, q.w, 2.3, 0.75) * idle, (0.05 * q.breath + 0.1 * math.max(0, math.noise(math.floor(q.w / 2.3), 3))) * idle
		q.roll += 0.03 * math.sin(q.w * 0.8) * idle
		q.fore.L = 0.12 * math.sin(q.w * 1.9) * idle
		if r.act == "hello" or r.act == "cheer" then
			local k, long = t - r.actT, r.act == "hello" and 2 or 2.6
			if k < long then
				local e = ease(k / 0.25) * (1 - ease((k - long + 0.4) / 0.4))
				q.arm.L, q.out.L, q.fore.L = 2.1 * e, 0.35 * e, (0.5 + 0.45 * math.sin(k * 15)) * e
				q.nod, q.look = 0.1 * e, 0
				if r.act == "cheer" then
					q.arm.R, q.fore.R, q.out.R = 0.75 * e, 0.3 * e, 0.45 * e
					q.lift += 0.55 * math.abs(math.sin(k * 7)) * e
					q.leg.L, q.leg.R = -0.35 * math.abs(math.sin(k * 7)) * e, 0.35 * math.abs(math.sin(k * 7)) * e
				end
			else r.act = nil end
		end
		return wear(r, t, q)
	end

	--[[ THE PEREGRINE MENDICANT stands straight and waits, looks down at the letter and up again; the horn of her hood swings a beat late.
	"hello": a nod, and the letter held out. "cheer": the cap goes up. ]]
	function E.pose.mendicant(r, dt, t)
		local q = gait(r, dt, t, 0.55, 0.8)
		local idle = 1 - q.go
		local reads = math.floor(q.w / 3.4) % 3 == 1 and 1 or 0
		q.look = glance(r, dt, q.w, 3.4, 0.5) * idle * (1 - reads) - spring(r, "read", 0.34 * reads * idle, dt, 40, 10)
		q.nod = -spring(r, "down", 0.2 * reads * idle, dt, 40, 10) + 0.02 * q.breath
		q.arm.L = 0.04 * q.s * q.go -- the parcel stays where it is
		if r.act == "hello" or r.act == "cheer" then
			local k = t - r.actT
			if k < 2.2 then
				local e = ease(k / 0.3) * (1 - ease((k - 1.7) / 0.5))
				q.arm.R, q.fore.R, q.look = 0.45 * e, 0.25 * e, 0
				q.nod = -0.26 * math.sin(math.clamp(k / 0.7, 0, 1) * math.pi)
				if r.act == "cheer" then q.hat = CF(0, 0.45 * math.sin(math.clamp(k / 0.9, 0, 1) * math.pi), 0) * A(0.2 * e, 0, 0) end
			else r.act = nil end
		end
		q.horn = A(spring(r, "hornX", -q.nod * 0.9 - 0.12 * q.go * math.abs(q.s), dt, 45, 4), spring(r, "hornY", -q.look * 0.6, dt, 45, 4), 0)
		return wear(r, t, q)
	end

	return E
end
