--[[ Dirk's two rapbots (act 6 act 2, page 6423: "His name is SQUAREWAVE... You have only built one other rapbot besides him. His
name is SAWTOOTH. You designed him to be unbeatable in a rap-off, and he is"). Sculpts and motion; client/Underlings owns them
and hands over its sculpting tools (T), so this is a function, not a table.

SQUAREWAVE (a6a2 04520 full length, 04534, 04537; a6a3 05197 his head; 04645 Dirk's drawing of the pair: rivets, seams, his hand).
Measured off 04520, 1030 px sole to cap = 6 studs: cap and its band 22% of him, 38% across; the head under it 20%; the body one
box, 40% across and 35% tall; shins two more boxes, 19% across; shoes 29% long.
Signature shapes: the box of a body; the head slung low in front of it, chin well below the shoulders; two camera lenses for
eyes; the snapback worn backwards, strap and all; box shins on ball joints over red and blue trainers. Breaks: the bandy legs
with daylight between them, the peak out behind, one hand up in a peace sign (04645). Asymmetry: that hand, one pupil wide and one
small. Attitude: an eager dog that has seen its lead (6437). The comic draws nobody's arms at this size, but he has hands to
shake (6423): they are built like his legs, out of a banded tube, a ball and a box. White, black ink, red and blue: nothing else.

SAWTOOTH (a6a3 05057 full length beside Dirk, 05197, 04964_1 his face, 04965_1 with his cloak thrown open). 12.6 studs here: he
stands 2.4 of Squarewave in 05057, a little less here so that he fits in a room. Off 05057: the hood 27% of him tall and 37%
across, wider than his shoulders (28%); the cloak runs straight down to 38% at the floor; the face 9% across, tapering to a
flat chin. Off 04965_1: the plate on his chest, thin white thighs, grey shins that flare like flared trousers, turned-down
white cuffs with a bolt, the racks (26% of him tall, 12% across, rows of 3 and 2), and claws for hands.
Signature shapes: a hood like a kite; one black slab of cloak; a long white mask with a W for a mouth; the same trainers as
Squarewave, sticking out from under. Breaks: the hood's points, the peak out of its mouth, and everything when he opens up.
Asymmetry: the cloak laps one way, one shoulder is hitched, the head tips. Attitude: he doesn't need to say anything. ]]

return function(T)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, outward, slab, plate, seam, spline, boxy = T.lathe, T.skin, T.outward, T.slab, T.plate, T.seam, T.spline, T.boxy
	local ease, spring, PAPER = T.ease, T.spring, T.PAPER
	local function rgb(h) return Color3.fromHex(h) end
	local INK = rgb("0B0B0D")
	local RED, BLUE = rgb("FF0000"), rgb("0044FF")
	local function metal(hex, w, crease) return { color = rgb(hex), ink = w or 0.05, inkColor = INK, crease = crease or 38, soft = 0.12 } end
	local function flat(hex) return { color = rgb(hex), ink = 0, facing = PAPER } end
	local LINE = { color = INK, ink = 0 }

	------------------------------------------------------------------ shapes a machine is made of
	-- A box with its edges rounded off, w across, h tall, d deep, about cf. top: how much narrower it is at the top.
	local function box(cf, w, h, d, r, top)
		local function row(y, inset, k)
			local pts, a, b, c = {}, (w / 2 - inset) * k, (d / 2 - inset) * k, r
			for q = 0, 3 do
				local sx, sz = (q == 0 or q == 3) and 1 or -1, q < 2 and 1 or -1
				for i = 0, 3 do
					local t = (q + i / 3) * math.pi / 2
					table.insert(pts, cf * V(sx * (a - c) + math.cos(t) * c, y, sz * (b - c) + math.sin(t) * c))
				end
			end
			return { cf = cf * CF(0, y * 0.5, 0), pts = pts }
		end
		local rings, k = {}, top or 1
		for i = 2, 0, -1 do local t = i / 2 * math.pi / 2 table.insert(rings, row(-h / 2 + r * (1 - math.sin(t)), r * (1 - math.cos(t)) * 0.7, 1)) end
		for i = 0, 2 do local t = i / 2 * math.pi / 2 table.insert(rings, row(h / 2 - r * (1 - math.sin(t)), r * (1 - math.cos(t)) * 0.7, k)) end
		return Sculpt.shape():loft(rings, 16)
	end
	-- A flat round thing: a cylinder along cf's -Z, from z0 out to z1.
	local function disc(cf, r, z0, z1, n, r1)
		return Sculpt.shape():loft({ { cf = cf * CF(0, 0, -z0), rx = r, ry = r }, { cf = cf * CF(0, 0, -z1), rx = r1 or r, ry = r1 or r } }, n or 24)
	end
	-- A tube through ctrl with a line round it every so often: the comic's three strokes across a metal joint.
	local function banded(ctrl, n, sides, every, col)
		local p, r = spline(ctrl, n)
		local pts, rad, cols = {}, {}, {}
		for i = 1, #p do
			table.insert(pts, p[i]) table.insert(rad, r[i]) table.insert(cols, col)
			if i > 1 and i < #p and (i - 1) % every == 0 then -- a groove: in, along, out
				local d = (p[i + 1] - p[i - 1]).Unit * 0.012
				cols[#cols] = INK
				table.insert(pts, p[i] + d) table.insert(rad, r[i] * 0.93) table.insert(cols, INK)
				table.insert(pts, p[i] + d * 2.4) table.insert(rad, r[i]) table.insert(cols, col)
			end
		end
		return Sculpt.shape():tube(pts, rad, sides, 1, cols)
	end
	--[[ Cloth: a sheet with a back and a front. at(u, v) is its middle, u and v from 0 to 1; about(p) a point on the inside of it.
	The two sides share their edge, so it closes and the ink line runs round the rim. ]]
	local function sheet(nu, nv, at, about, thick, outside, inside)
		local s, G = Sculpt.shape(), {}
		for i = 0, nu do G[i] = {} for j = 0, nv do G[i][j] = at(i / nu, j / nv) end end
		local out, inn = {}, {}
		local function vert(p, core) table.insert(s.P, p) table.insert(s.core, core) return #s.P end
		for i = 0, nu do
			out[i], inn[i] = {}, {}
			for j = 0, nv do
				local p = G[i][j]
				if i == 0 or i == nu or j == 0 or j == nv then
					out[i][j] = vert(p, p)
					inn[i][j] = out[i][j]
				else
					local N = (G[i + 1][j] - G[i - 1][j]):Cross(G[i][j + 1] - G[i][j - 1])
					N = N.Magnitude > 1e-6 and N.Unit or V(0, 1, 0)
					if N:Dot(p - about(p)) < 0 then N = -N end
					out[i][j], inn[i][j] = vert(p + N * thick / 2, p), vert(p - N * thick / 2, p)
				end
			end
		end
		for i = 0, nu - 1 do
			for j = 0, nv - 1 do
				for side, g in { out, inn } do
					local a, b, c, d = g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]
					local col = side == 1 and outside or inside
					if (i < nu / 2) == (j < nv / 2) then
						table.insert(s.T, { a, b, c, c = col }) table.insert(s.T, { a, c, d, c = col })
					else
						table.insert(s.T, { a, b, d, c = col }) table.insert(s.T, { b, c, d, c = col })
					end
				end
			end
		end
		return s
	end
	local function rivet(add, g, surf, x, y, r)
		local o = outward(surf, x, y)
		local p = surf(x, y)
		add(g, disc(CFrame.lookAt(p, p + o, math.abs(o.Y) > 0.9 and V(1, 0, 0) or V(0, 1, 0)), r, -0.03, 0.025, 8, r * 0.7), { color = rgb("B9BAC2"), ink = 0.012, inkColor = INK })
	end
	-- The trainers both of them wear (04520, 05057): blue toe, red upper, blue heel, white sole, two white laces. cf: on the
	-- floor under the ankle, toes along -Z. L long.
	local function trainer(add, g, cf, L)
		local STATIONS = { { -0.27, 0.06, 0.16, BLUE }, { -0.255, 0.11, 0.3, BLUE }, { -0.19, 0.15, 0.4, BLUE }, { -0.08, 0.165, 0.42, RED }, { 0.06, 0.17, 0.4, RED }, { 0.19, 0.175, 0.32, RED },
			{ 0.32, 0.185, 0.245, RED }, { 0.42, 0.19, 0.21, BLUE }, { 0.54, 0.185, 0.19, BLUE }, { 0.64, 0.15, 0.155, BLUE }, { 0.7, 0.09, 0.1, BLUE }, { 0.725, 0.03, 0.06, BLUE } }
		local rings, sole, deep = {}, {}, 0.055
		for i, q in STATIONS do
			local pts, under = {}, {}
			for j = 0, 19 do
				local a = j / 20 * TAU
				local k = boxy(a, 2.5)
				local x, y = math.cos(a) * k, math.sin(a) * k
				pts[j + 1] = cf * (V(x * q[2], deep * 0.6 + (y > 0 and y * (q[3] - deep * 0.6) or 0), -q[1]) * L)
				under[j + 1] = cf * (V(x * (q[2] + 0.014), y > 0 and deep or 0.001, -q[1] * 1.012) * L)
			end
			rings[i] = { cf = cf * CF(0, q[3] * 0.4 * L, -q[1] * L), pts = pts, col = q[4] }
			sole[i] = { cf = cf * CF(0, deep * 0.5 * L, -q[1] * L), pts = under }
		end
		add(g, Sculpt.shape():loft(rings, 20), { color = RED, ink = 0.028, inkColor = INK, crease = 50 })
		add(g, Sculpt.shape():loft(sole, 20), { color = rgb("FFFFFF"), ink = 0.022, inkColor = INK, crease = 40 })
		for _, q in { { 0.26, 0.288 }, { 0.36, 0.236 } } do -- laces: two fat white strokes
			local z, h = q[1], q[2]
			local p, w = {}, {}
			for i = -3, 3 do
				local x = i / 3 * 0.12
				p[i + 4], w[i + 4] = cf * (V(x, h - 2.2 * x * x, -z) * L), 0.031 * L
			end
			add(g, Sculpt.shape():tube(p, w, 6, 0.5), { color = rgb("FFFFFF"), ink = 0 })
		end
	end

	------------------------------------------------------------------ SQUAREWAVE
	local R = { looks = { squarewave = { {} }, sawtooth = { {} } }, parts = {}, pose = {}, moves = { "present" }, box = box, disc = disc, sheet = sheet } -- the last three are lent to client/Felt
	local WHITE_ = "D8D8DE" -- the game's sun takes it the rest of the way; a true white glows
	local HZ, HD = -1.12, 0.9 -- his head hangs in front of the box
	local HEAD = { { 3.42, 0 }, { 3.43, 0.5 }, { 3.5, 0.7 }, { 3.66, 0.84 }, { 3.95, 0.92 }, { 4.35, 0.94 }, { 4.72, 0.94 }, { 4.73, 0 } }
	local DOME = { { 4.88, 0 }, { 4.881, 0.99 }, { 5.2, 1.0 }, { 5.5, 0.98 }, { 5.72, 0.91 }, { 5.87, 0.78 }, { 5.96, 0.58 }, { 6.0, 0.3 }, { 6.01, 0 } }

	function R.parts.squarewave()
		local groups = {}
		local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
		local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
		local white, grey = metal(WHITE_, 0.055), metal("8E9098", 0.035)

		-- the pelvis: a bowl hung under the box, with the grille between them
		local hips = group("hips", CF(0, 2.0, 0))
		add(hips, lathe({ { 1.62, 0 }, { 1.63, 0.2 }, { 1.68, 0.38 }, { 1.78, 0.52 }, { 1.92, 0.6 }, { 1.98, 0.61 }, { 1.981, 0 } }, 0.85, 36), white)
		add(hips, lathe({ { 1.97, 0 }, { 1.971, 0.56 }, { 2.2, 0.56 }, { 2.201, 0 } }, 0.85, 36), metal("D4D5DB", 0.03))
		for i = 0, 27 do
			local a = i / 28 * TAU
			add(hips, box(CF(math.cos(a) * 0.565, 2.08, math.sin(a) * 0.565 * 0.85) * A(0, -a, 0), 0.03, 0.16, 0.026, 0.004), LINE)
		end

		-- the box
		local torso = group("torso", CF(0, 2.12, 0), "hips")
		add(torso, box(CF(0, 3.17, 0), 2.36, 2.1, 1.56, 0.1, 1.015), metal(WHITE_, 0.07))
		local function front(x, y) return V(x, y, -0.785) end
		local function back(x, y) return V(-x, y, 0.785) end
		add(torso, box(CF(0, 3.17, -0.78), 1.96, 1.7, 0.06, 0.02), metal("F6F6F9", 0.02)) -- the panel on his front, screwed on
		for sx = -1, 1, 2 do for sy = -1, 1, 2 do rivet(add, torso, function(x, y) return front(x, y) + V(0, 0, -0.025) end, sx * 0.86, 3.17 + sy * 0.73, 0.055) end end
		add(torso, box(CF(0, 3.3, 0.78), 1.3, 0.95, 0.07, 0.02), metal("D4D5DB", 0.025)) -- the vents on his back
		for i = 0, 4 do add(torso, box(CF(0, 3.62 - i * 0.16, 0.815), 0.98, 0.065, 0.03, 0.01), LINE) end
		for sx = -1, 1, 2 do for sy = -1, 1, 2 do rivet(add, torso, function(x, y) return back(x, y) + V(0, 0, 0.035) end, sx * 0.56, 3.3 + sy * 0.38, 0.04) end end
		add(torso, banded({ { 0, 3.95, 0.1, 0.52 }, { 0, 4.3, -0.12, 0.52 }, { 0, 4.32, -0.45, 0.5 }, { 0, 4.15, -0.8, 0.46 }, { 0, 4.05, -1.1, 0.4 } }, 16, 22, 3, rgb(WHITE_)), white) -- the neck, out of the top and over the edge

		-- the head
		local head = group("head", CF(0, 4.1, -0.55), "torso")
		local function face(x, y) return skin(HEAD, HD, 2.7, HZ)(x, y) end
		add(head, lathe(HEAD, HD, 52, HZ, 2.7), white)
		for s = -1, 1, 2 do -- face plates, as in Dirk's drawing of him
			seam(add, head, face, { { s * 0.86, 4.68 }, { s * 0.86, 4.4 } }, 0.004, 0.012, LINE)
			seam(add, head, face, { { s * 0.66, 3.86 }, { s * 0.64, 3.64 } }, 0.004, 0.012, LINE)
			for _, y in { 3.82, 3.68 } do rivet(add, head, face, s * 0.75, y, 0.026) end
			-- a lens: a black barrel, a hair of white round it, black glass, a white pupil
			local p = face(s * 0.47, 4.2)
			local eye = CFrame.lookAt(p, p + V(s * 0.12, -0.02, -1))
			local r = s > 0 and 0.375 or 0.36
			add(head, disc(eye, r, -0.15, 0.17, 32), { color = INK, ink = 0.02, inkColor = rgb("46464C") })
			add(head, disc(eye, r * 0.87, 0.16, 0.18, 32), flat("FFFFFF"))
			add(head, disc(eye, r * 0.8, 0.17, 0.19, 32), LINE)
			add(head, disc(eye, r * 0.52, 0.18, 0.2, 28), { color = rgb("26262B"), ink = 0 })
			add(head, disc(eye, s > 0 and r * 0.4 or r * 0.27, 0.19, 0.225, 24), flat("FFFFFF"))
			for _, q in { { 0.62, 118 }, { -0.62, 72 } } do -- light on the glass: a stroke above, a stroke below
				local gp, gr = {}, {}
				for i = 0, 6 do
					local a = math.rad(q[2] - 24 + i * 8) * (q[1] > 0 and 1 or -1)
					gp[i + 1], gr[i + 1] = eye * V(math.cos(a) * r * 0.67, math.sin(a) * r * 0.67, -0.196), 0.012 * math.sin(math.pi * (0.1 + 0.8 * i / 6))
				end
				add(head, Sculpt.shape():tube(gp, gr, 5), flat("FFFFFF"))
			end
		end
		-- the mouth is a square wave: three teeth down, four up, and the gap between them drawn in black
		plate(add, head, face, { { 0.46, 3.9 }, { -0.46, 3.9 }, { -0.44, 3.5 }, { 0.44, 3.5 } }, 0.02, LINE, { 0, 3.7 })
		local tooth = { color = rgb("F6F6F9"), ink = 0 }
		local STEP = 0.118
		for i = -1, 1 do
			local x = i * STEP * 2
			slab(add, head, face, { { x + STEP * 0.39, 3.9 }, { x - STEP * 0.39, 3.9 }, { x - STEP * 0.39, 3.762 }, { x + STEP * 0.39, 3.762 } }, 0.045, tooth)
		end
		local jaw = group("jaw", CF(0, 3.75, -1.2), "head")
		plate(add, jaw, face, { { 0.42, 3.72 }, { -0.42, 3.72 }, { -0.39, 3.52 }, { 0.39, 3.52 } }, 0.05, tooth, { 0, 3.62 })
		for i = -1.5, 1.5 do
			local x = i * STEP * 2
			slab(add, jaw, face, { { x + STEP * 0.39, 3.835 }, { x - STEP * 0.39, 3.835 }, { x - STEP * 0.39, 3.68 }, { x + STEP * 0.39, 3.68 } }, 0.054, tooth)
		end

		-- the snapback, back to front, and a little crooked
		local pivot = CF(0, 4.7, HZ)
		local tilt = pivot * A(0.05, 0, -0.05) * pivot:Inverse()
		local function addC(g, shape, opts) add(g, shape:warp(function(p) return tilt * p end), opts) end
		local red, blue = { color = RED, ink = 0.05, inkColor = INK }, { color = BLUE, ink = 0.04, inkColor = INK }
		addC(head, lathe(DOME, HD, 48, HZ, 2.7), red)
		addC(head, lathe({ { 4.62, 0 }, { 4.621, 1.09 }, { 4.65, 1.12 }, { 4.88, 1.12 }, { 4.91, 1.09 }, { 4.911, 0 } }, HD, 48, HZ, 2.7), blue)
		local dome, band = skin(DOME, HD, 2.7, HZ), skin({ { 4.6, 1.12 }, { 4.92, 1.12 } }, HD, 2.7, HZ)
		local arch = { { 0.42, 4.9 }, { 0.42, 5.08 }, { 0.37, 5.17 }, { 0.28, 5.22 }, { 0, 5.235 }, { -0.28, 5.22 }, { -0.37, 5.17 }, { -0.42, 5.08 }, { -0.42, 4.9 } }
		plate(addC, head, dome, arch, 0.03, { color = rgb("F6F6F9"), ink = 0.035, inkColor = INK }, { 0, 5.0 }) -- the gap above the strap, and his white forehead in it
		for s = -1, 1, 2 do
			slab(addC, head, band, { { s * 0.43, 4.89 }, { s * 0.43, 4.64 }, { s * 0.455, 4.64 }, { s * 0.455, 4.89 } }, 0.02, LINE)
			slab(addC, head, band, { { s * 0.47, 4.885 }, { s * 0.47, 4.645 }, { s * 0.56, 4.645 }, { s * 0.56, 4.885 } }, 0.018, { color = RED, ink = 0 })
		end
		for i = -1.5, 1.5 do addC(head, disc(CF(band(i * 0.2, 4.765)), 0.034, -0.02, 0.012, 10), LINE) end -- the holes in the strap
		addC(head, Sculpt.shape():blob(CF(0, 6.0, HZ) * A(math.pi / 2, 0, 0), 0.09, 0.09, 0.04, 12), red)
		for i = 0, 5 do -- the seams between the panels of the crown
			local a = i / 6 * TAU
			local p, r = {}, {}
			for k = 0, 9 do
				local y = 4.95 + 1.04 * k / 9
				local w = T.lerpKeys(DOME, y) * boxy(a, 2.7) + 0.002
				p[k + 1], r[k + 1] = V(math.cos(a) * w, y, math.sin(a) * w * HD + HZ), 0.013
			end
			if math.sin(a) > -0.5 then addC(head, Sculpt.shape():tube(p, r, 5), { color = rgb("9E0000"), ink = 0 }) end
		end
		local out = CF(0, 4.74, HZ) * A(0, math.pi, 0) * A(-0.06, 0, 0) -- -Z runs out along the peak, behind him
		local bp, br = {}, {}
		for i, q in { { 0.55, 0.86 }, { 0.95, 0.88 }, { 1.3, 0.84 }, { 1.6, 0.7 }, { 1.8, 0.48 }, { 1.9, 0.24 }, { 1.92, 0 } } do bp[i], br[i] = out * V(0, 0, -q[1]), q[2] end
		addC(head, Sculpt.shape():tube(bp, br, 26, 0.09):warp(function(p)
			local q = out:PointToObjectSpace(p)
			return out * V(q.X, q.Y - 0.32 * q.X * q.X, q.Z)
		end), { color = rgb("6E6E72"), ink = 0.035, inkColor = INK })

		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			-- a leg: ball, banded tube, ball, box, ball, shoe
			local hip, knee, ankle = V(s * 0.46, 1.92, 0), V(s * 1.0, 1.6, -0.26), V(s * 1.1, 0.52, -0.04)
			local leg = group("leg" .. L, CF(hip), "hips")
			add(leg, Sculpt.shape():blob(CF(hip), 0.29, 0.29, 0.29, 20), white)
			local mid = hip:Lerp(knee, 0.5)
			add(leg, banded({ { hip.X, hip.Y, hip.Z, 0.245 }, { mid.X, mid.Y + 0.05, mid.Z, 0.235 }, { knee.X, knee.Y, knee.Z, 0.225 } }, 12, 20, 3, rgb(WHITE_)), white)
			local shin = group("shin" .. L, CF(knee), "leg" .. L)
			add(shin, Sculpt.shape():blob(CF(knee), 0.3, 0.3, 0.3, 22), white)
			add(shin, box(CF(s * 1.1, 1.06, 0), 1.12, 0.92, 0.9, 0.12), metal(WHITE_, 0.06))
			add(shin, box(CF(s * 1.1, 1.0, -0.45), 0.78, 0.5, 0.05, 0.015), metal("F6F6F9", 0.016))
			for sx = -1, 1, 2 do rivet(add, shin, function(x, y) return V(x, y, -0.475) end, s * 1.1 + sx * 0.3, 1.17, 0.04) end
			add(shin, Sculpt.shape():blob(CF(ankle), 0.2, 0.2, 0.19, 18), grey)
			local foot = group("foot" .. L, CF(ankle), "shin" .. L)
			trainer(add, foot, CF(s * 1.1, 0, -0.02) * A(0, -s * 0.72, 0), 1.72)

			-- an arm, the same way
			local up = s > 0 and { V(1.2, 3.86, 0.05), V(1.66, 3.05, -0.05), V(1.78, 2.2, -0.42) } or { V(-1.2, 3.86, 0.05), V(-1.78, 3.2, -0.2), V(-1.62, 4.0, -0.95) } -- his left is up, making a peace sign
			local shoulder, elbow, wrist = up[1], up[2], up[3]
			local arm = group("arm" .. L, CF(shoulder), "torso")
			add(arm, Sculpt.shape():blob(CF(shoulder), 0.3, 0.3, 0.3, 20), white)
			local m = shoulder:Lerp(elbow, 0.5) + V(s * 0.05, 0, 0)
			add(arm, banded({ { shoulder.X, shoulder.Y, shoulder.Z, 0.19 }, { m.X, m.Y, m.Z, 0.19 }, { elbow.X, elbow.Y, elbow.Z, 0.18 } }, 12, 18, 3, rgb(WHITE_)), white)
			local fore = group("fore" .. L, CF(elbow), "arm" .. L)
			add(fore, Sculpt.shape():blob(CF(elbow), 0.23, 0.23, 0.23, 18), white)
			local along = (wrist - elbow).Unit
			local fcf = CFrame.lookAt(elbow, wrist, s > 0 and V(1, 0, 0) or V(0, 0, 1)) -- -Z down the arm, +Y the back of the hand
			local far = (wrist - elbow).Magnitude
			add(fore, box(fcf * CF(0, 0, -far * 0.56) * A(math.pi / 2, 0, 0), 0.54, far * 0.72, 0.5, 0.08), metal(WHITE_, 0.05))
			local hcf = CF(wrist + along * 0.08) * fcf.Rotation
			local hand = group("hand" .. L, CF(wrist), "fore" .. L)
			add(hand, Sculpt.shape():blob(CF(wrist), 0.15, 0.15, 0.15, 14), grey)
			add(hand, box(hcf * CF(0, 0, -0.2) * A(math.pi / 2, 0, 0), 0.4, 0.32, 0.2, 0.06), metal(WHITE_, 0.035))
			local peace = s < 0
			for f = -1, 1 do
				local b, y = hcf * CF(f * 0.135, 0, -0.34), nil
				local ctrl
				if peace and f ~= s then -- two up, spread
					local spread = (f == 0 and -s or s) * -0.16
					ctrl = { b * V(0, 0, 0), b * V(spread * 0.5, 0.01, -0.22), b * V(spread, 0.0, -0.46) }
				elseif peace then ctrl = { b * V(0, 0.02, 0), b * V(0, -0.1, -0.12), b * V(0, -0.2, 0.02) } -- and one held down
				else ctrl = { b * V(0, 0, 0), b * V(0, -0.03, -0.17), b * V(0, -0.15, -0.28) } end
				local c4 = {}
				for i, p in ctrl do c4[i] = { p.X, p.Y, p.Z, 0.074 } end
				add(hand, banded(c4, 9, 12, 3, rgb(WHITE_)), metal(WHITE_, 0.026))
				add(hand, Sculpt.shape():blob(CF(ctrl[3]), 0.076, 0.076, 0.076, 10), metal(WHITE_, 0.026))
			end
			local tb = hcf * CF(-s * (peace and -1 or 1) * 0.2, -0.02, -0.14)
			local side = -s * (peace and -1 or 1)
			local t1, t2 = tb * V(side * 0.12, -0.05, -0.12), tb * (peace and V(-side * 0.1, -0.16, -0.24) or V(side * 0.1, -0.12, -0.27))
			add(hand, banded({ { tb.X, tb.Y, tb.Z, 0.08 }, { t1.X, t1.Y, t1.Z, 0.078 }, { t2.X, t2.Y, t2.Z, 0.072 } }, 8, 12, 3, rgb(WHITE_)), metal(WHITE_, 0.026))
		end
		return groups, V(2.4, 6, 1.6)
	end

	------------------------------------------------------------------ SAWTOOTH
	local BLACK, LINING, STEEL, PALE = rgb("0B0B0D"), rgb("3A3A40"), "4C4C50", "707074"
	local HOLD = 0.78 -- how far back the racks are hinged
	-- the cloak: { height, half across, half deep }, collar to hem
	local CLOAK = { { 9.5, 0.55, 0.5 }, { 9.44, 1.1, 0.8 }, { 9.36, 1.66, 1.02 }, { 9.3, 1.84, 1.1 }, { 9.1, 1.76, 1.13 }, { 8.6, 1.74, 1.16 }, { 7.4, 1.82, 1.26 }, { 5.6, 1.96, 1.4 }, { 3.6, 2.14, 1.52 }, { 1.8, 2.32, 1.62 }, { 0.36, 2.44, 1.7 } }
	local function cloakAt(k) -- k: 0 at the collar to 1 at the hem, by height below the shoulder and by its own steps above it
		local n = 10
		local f = k * 22
		if f <= 4 then
			local i = math.min(math.floor(f), 3) + 1
			local u, a, b = f - (i - 1), CLOAK[i], CLOAK[i + 1]
			return a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u
		end
		local y = 9.1 + (0.36 - 9.1) * (f - 4) / 18
		for i = 5, n do
			local a, b = CLOAK[i], CLOAK[i + 1]
			if y >= b[1] - 1e-6 then
				local u = (a[1] - y) / (a[1] - b[1])
				return y, a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u
			end
		end
		return 0.36, 2.44, 1.7
	end
	-- the hood, round the head: { height, half across, half deep, how far the mouth of it is open }, top to neck
	local MOUTH_Z = -0.62
	local HOOD = { { 12.62, 0.05, 0.06, 0 }, { 12.52, 0.42, 0.42, 0 }, { 12.3, 0.88, 0.8, 0 }, { 12.0, 1.36, 1.1, 0 }, { 11.75, 1.68, 1.26, 0 }, { 11.52, 1.92, 1.34, 0 }, { 11.45, 1.98, 1.36, 0.6 }, { 11.32, 2.08, 1.38, 0.98 }, { 11.15, 2.2, 1.4, 1.2 },
		{ 10.9, 2.32, 1.42, 1.3 }, { 10.6, 2.12, 1.38, 1.27 }, { 10.2, 1.78, 1.28, 1.12 }, { 9.8, 1.42, 1.14, 0.92 }, { 9.5, 1.16, 1.0, 0.74 }, { 9.26, 1.02, 0.94, 0.62 } }
	local FACE = { { 8.42, 0 }, { 8.421, 0.25 }, { 8.45, 0.29 }, { 8.9, 0.385 }, { 9.5, 0.5 }, { 10.0, 0.575 }, { 10.5, 0.605 }, { 11.2, 0.62 }, { 11.201, 0 } }
	local FD = 1.02
	local function faceZ(y) return -0.72 - 0.3 * math.clamp((10.6 - y) / 2.2, 0, 1) end -- the chin juts out over his chest

	function R.parts.sawtooth()
		local groups = {}
		local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
		local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
		local white, steel, pale = metal(WHITE_, 0.05), metal(STEEL, 0.045), metal(PALE, 0.045)
		local cloth = { color = BLACK, ink = 0.055, inkColor = rgb("46464C") }

		-- the frame: a waist like a wasp's, a grey chest, the white plate down the front of it
		local TORSO = { { 5.05, 0 }, { 5.06, 0.5 }, { 5.4, 0.6 }, { 5.8, 0.62 }, { 6.3, 0.72 }, { 7.0, 0.92 }, { 7.7, 1.02 }, { 8.2, 0.94 }, { 8.5, 0.66 }, { 8.66, 0.36 }, { 8.67, 0 } }
		local torso = group("torso", CF(0, 5.0, 0))
		add(torso, lathe(T.smooth(TORSO, 3), 0.66, 36, 0, 2.4), steel)
		local chest = skin(TORSO, 0.66, 2.4, 0)
		plate(add, torso, chest, { { 0, 8.3 }, { 0.1, 8.0 }, { 0.26, 7.62 }, { 0.56, 7.3 }, { 0.6, 7.16 }, { 0.5, 7.02 }, { 0.5, 6.5 }, { 0.56, 6.12 }, { 0.6, 5.98 }, { 0.42, 5.96 }, { 0.2, 5.76 }, { 0, 5.62 },
			{ -0.2, 5.76 }, { -0.42, 5.96 }, { -0.6, 5.98 }, { -0.56, 6.12 }, { -0.5, 6.5 }, { -0.5, 7.02 }, { -0.6, 7.16 }, { -0.56, 7.3 }, { -0.26, 7.62 }, { -0.1, 8.0 } }, 0.07, white, { 0, 6.7 })
		seam(add, torso, chest, { { 0, 8.45 }, { 0, 7.9 } }, 0.05, 0.028, flat("FFFFFF"))
		for s = -1, 1, 2 do rivet(add, torso, function(x, y) return chest(x, y) + V(0, 0, -0.06) end, s * 0.36, 7.06, 0.05) rivet(add, torso, function(x, y) return chest(x, y) + V(0, 0, -0.06) end, s * 0.4, 6.14, 0.05) end
		add(torso, banded({ { 0, 8.5, 0, 0.34 }, { 0, 8.9, -0.12, 0.31 }, { 0, 9.3, -0.3, 0.3 }, { 0, 9.7, -0.42, 0.3 } }, 18, 18, 2, rgb("8E9098")), metal("8E9098", 0.035)) -- a neck of rings (04645)
		local hips = group("hips", CF(0, 5.0, 0))
		add(hips, lathe(T.smooth({ { 4.3, 0 }, { 4.31, 0.26 }, { 4.5, 0.5 }, { 4.8, 0.74 }, { 5.05, 0.8 }, { 5.2, 0.72 }, { 5.25, 0.5 }, { 5.26, 0 } }, 3), 0.7, 32, 0, 2.4), steel)

		-- the racks: folded in at his sides until the cloak opens. Built open, facing front, then turned in on their hinge.
		local EDGE = { { 0, 1.55 }, { 0.5, 1.66 }, { 1.45, 1.52 }, { 1.52, 1.0 }, { 1.44, 0.3 }, { 1.2, -0.35 }, { 0.98, -1.0 }, { 0.92, -1.6 }, { 0.8, -1.7 }, { 0.1, -1.66 }, { 0, -1.5 } }
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local hinge = CF(s * 1.32, 6.0, HOLD)
			local fold = hinge * A(0, s * math.pi / 2, 0) * hinge:Inverse()
			local pod = group("pod" .. L, hinge, "torso")
			local at = hinge * CF(s * 0.12, 0, 0)
			local function addP(shape, opts) add(pod, shape:place(fold, 1), opts) end
			local function bow(x) return 0.16 * ((x - 0.75) / 0.75) ^ 2 end -- its face is bowed
			local function layer(z, k, col)
				local pts = {}
				for i, q in EDGE do
					local a = EDGE[i % #EDGE + 1]
					for m = 0, 2 do
						local x, y = q[1] + (a[1] - q[1]) * m / 3, q[2] + (a[2] - q[2]) * m / 3
						x, y = 0.75 + (x - 0.75) * k, y * k
						table.insert(pts, at * V(s * x, y, z + bow(x)))
					end
				end
				return { cf = at * CF(s * 0.75, 0, z * 0.5), pts = pts, col = col }
			end
			addP(Sculpt.shape():loft({ layer(0.2, 0.9, rgb(STEEL)), layer(0.1, 1, rgb(STEEL)), layer(-0.24, 1, rgb(PALE)), layer(-0.3, 0.955, rgb(PALE)) }, #EDGE * 3), pale)
			for row = 0, 7 do -- rows of three and two; the tubes get smaller towards the bottom, as drawn
				local y = 1.3 - row * 0.405
				local wide = y > 0.3 and 1.46 or 1.46 + (y - 0.3) * 0.29
				local n = row % 2 == 0 and 3 or 2
				local r = 0.168 - row * 0.008
				for i = 1, n do
					local x = 0.05 + wide * (n == 3 and (i - 0.5) / 3 or i / 3)
					local h = at * CF(s * x, y, -0.29 + bow(x))
					addP(disc(h, r, -0.04, 0.02, 10), { color = rgb(STEEL), ink = 0 })
					addP(disc(h * CF(s * 0.02, 0, 0), r * 0.76, -0.04, 0.035, 10), LINE)
				end
			end
			for _, y in { 0.62, -0.42 } do -- the forks that hold it to his back
				add(torso, Sculpt.shape():tube({ hinge * V(-s * 0.8, y * 0.55, -0.5), hinge * V(-s * 0.35, y * 0.7, -0.14), hinge * V(0, y, 0) }, { 0.11, 0.12, 0.12 }, 10), steel) -- from his back to the hinge: these stay put
				addP(Sculpt.shape():tube({ hinge * V(0, y, 0), hinge * V(s * 0.3, y * 1.1, 0.08), hinge * V(s * 0.75, y * 1.25, 0.12) }, { 0.12, 0.12, 0.08 }, 10), steel)
			end
			addP(Sculpt.shape():tube({ hinge * V(0, 1.1, 0.02), hinge * V(0, -1.1, 0.02) }, { 0.15, 0.15 }, 12), pale)
		end

		-- the head: a long white mask with the snapback the right way round
		local head = group("head", CF(0, 9.35, -0.35), "torso")
		add(head, lathe(FACE, FD, 44, 0, 3.4):warp(function(p) return V(p.X, p.Y, p.Z + faceZ(p.Y)) end), white)
		local flatFace = skin(FACE, FD, 3.4, 0)
		local function mask(x, y) return flatFace(x, y) + V(0, 0, faceZ(y)) end
		for s = -1, 1, 2 do
			-- the eyes: one fat bar sagging to the middle and running off the sides of him, with a gap at the nose
			local BAR = { { 0.035, 10.2, 10.02 }, { 0.2, 10.205, 10.03 }, { 0.34, 10.26, 10.09 }, { 0.46, 10.37, 10.18 }, { 0.54, 10.5, 10.29 }, { 0.572, 10.62, 10.38 } }
			for i = 1, #BAR - 1 do
				local a, b = BAR[i], BAR[i + 1]
				slab(add, head, mask, { { s * (a[1] - 0.004), a[2] }, { s * (a[1] - 0.004), a[3] }, { s * (b[1] + 0.004), b[3] }, { s * (b[1] + 0.004), b[2] } }, 0.02, LINE)
			end
			seam(add, head, mask, { { s * 0.545, 9.94 }, { s * 0.42, 9.62 }, { s * 0.215, 9.02 }, { s * 0.12, 9.5 }, { s * 0.06, 9.72 }, { 0, 9.86 } }, 0.008, 0.024, LINE) -- his half of the W
			rivet(add, head, mask, s * 0.525, 9.98, 0.05) -- the bolt the jaw hangs on (04645)
			seam(add, head, mask, { { s * 0.4, 9.4 }, { s * 0.29, 8.62 } }, 0.003, 0.009, LINE)
			for _, y in { 9.2, 8.9, 8.6 } do rivet(add, head, mask, s * (0.33 + (y - 8.6) * 0.17 - 0.09), y, 0.022) end
			seam(add, head, mask, { { s * 0.46, 10.62 }, { s * 0.46, 10.36 } }, 0.003, 0.009, LINE)
		end
		local cz = faceZ(11) - 0.02
		local red = { color = RED, ink = 0.04, inkColor = INK }
		local CAP = { { 10.62, 0 }, { 10.621, 0.7 }, { 11.0, 0.715 }, { 11.3, 0.66 }, { 11.52, 0.52 }, { 11.66, 0.3 }, { 11.7, 0 } }
		add(head, lathe(T.smooth(CAP, 2), 1.05, 40, cz, 2.3), red)
		local out = CF(0, 10.78, cz) * A(-0.2, 0, 0) -- the peak, out through the mouth of the hood and down over his eyes
		local bp, br = {}, {}
		for i, q in { { 0.3, 0.62 }, { 0.7, 0.67 }, { 1.05, 0.65 }, { 1.35, 0.55 }, { 1.55, 0.38 }, { 1.64, 0.18 }, { 1.66, 0 } } do bp[i], br[i] = out * V(0, 0, -q[1]), q[2] end
		add(head, Sculpt.shape():tube(bp, br, 24, 0.09):warp(function(p)
			local q = out:PointToObjectSpace(p)
			return out * V(q.X, q.Y - 0.5 * q.X * q.X, q.Z)
		end), red)

		-- the hood
		local function hoodRow(v)
			local f = v * (#HOOD - 1)
			local i = math.min(math.floor(f), #HOOD - 2) + 1
			local a, b, u, q = HOOD[i], HOOD[i + 1], f - (i - 1), {}
			for k = 1, 4 do q[k] = a[k] + (b[k] - a[k]) * u end
			return q
		end
		local hz = -0.36
		local function hoodAt(u, v)
			local q = hoodRow(v)
			local w = u * 2 - 1 -- -1 and 1 at the two edges of the mouth, 0 down the back
			local side = w < 0 and -1 or 1
			local lo, hi = math.pi / 2, math.pi -- where this row stops: at the front, or as far round as the mouth is open
			if q[4] > 0 then
				for _ = 1, 18 do
					local m = (lo + hi) / 2
					if math.sin(m) * q[2] * boxy(m, 1.72) > q[4] then lo = m else hi = m end
				end
			else hi = math.pi end
			local a = math.abs(w) ^ 0.92 * hi
			local k = boxy(a, 1.72) -- pointed at the sides: under 2 the oval turns into a lens
			local x, z = math.sin(a) * q[2] * k, math.cos(a) * q[3] * k
			if z < 0 then z *= 0.86 end
			local fold = 0.03 * math.sin(a * 9 + v * 4) * math.clamp(v * 1.6 - 0.5, 0, 1)
			return V(side * x * (1 + fold), q[1] + 0.16 * math.max(0, math.cos(a)) * (1 - v), hz + z * (1 + fold))
		end
		add(head, sheet(56, 30, hoodAt, function(p) return V(0, math.min(p.Y, 12.1), hz) end, 0.09, BLACK, LINING), cloth)
		for s = -1, 1, 2 do -- the lining's folds, and the pale bits of collar at his jaw (04964_1)
			for i = 0, 2 do
				local p, r = {}, {}
				for k = 0, 8 do
					local v = 0.42 + 0.44 * k / 8
					local c = hoodAt(0.5 + s * (0.33 - i * 0.055), v)
					p[k + 1] = c + (V(0, c.Y, hz) - c).Unit * 0.09
					r[k + 1] = 0.022 * math.sin(math.pi * (0.06 + 0.88 * k / 8))
				end
				add(head, Sculpt.shape():tube(p, r, 5), { color = rgb("66666C"), ink = 0 })
			end
		end

		-- the cloak: the back of it, and the two halves of the front, each hung behind its own shoulder
		local WRAP = 0.95 -- how far round from the back, either way, the back piece goes
		add(group("cloak", CF(0, 9.2, 0.9), "torso"), sheet(24, 26, function(u, v)
			local y, w, d = cloakAt(v)
			local a = (u * 2 - 1) * WRAP
			local k = boxy(a, 2.7)
			local down = math.clamp((9 - y) / 9, 0, 1)
			local fold = 0.985 + down * 0.03 * math.sin(a * 8)
			return V(math.sin(a) * w * k * fold, y + 0.04 * math.sin(a * 5) * down, math.cos(a) * d * k * fold)
		end, function(p) return V(0, math.min(p.Y, 9.0), 0) end, 0.08, BLACK, LINING), cloth)
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local g = group("cloak" .. L, CF(s * 0.8, 9.2, 0.95), "torso")
			local lap = s > 0 and 0.13 or -0.02 -- his right half laps over the left
			local shape = sheet(28, 26, function(u, v)
				local y, w, d = cloakAt(v)
				local a = WRAP * 0.55 + u * (math.pi + lap - WRAP * 0.55)
				local k = boxy(a, 2.7)
				local down = math.clamp((9 - y) / 9, 0, 1)
				local fold = 1 + down * (0.035 * math.sin(a * 6.5 + (s > 0 and 0.4 or 1.7)) + 0.018 * math.sin(a * 13 + 1))
				local over = s > 0 and 0.05 * math.clamp((u - 0.8) * 5, 0, 1) or 0
				if s < 0 and y > 8.9 then y += 0.1 * math.clamp(w - 0.6, 0, 1) end -- one shoulder hitched
				return V(s * math.sin(a) * w * k * fold, y + 0.05 * math.sin(a * 5) * down, math.cos(a) * d * k * fold - over)
			end, function(p) return V(0, math.min(p.Y, 9.0), 0) end, 0.08, BLACK, LINING)
			add(g, shape, cloth)
		end

		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			-- arms: white rod, ball, a grey forearm that thickens, and a claw. They hang inside the cloak.
			local shoulder, elbow, wrist = V(s * 1.0, 8.0, -0.05), V(s * 1.3, 6.4, 0.0), V(s * 1.22, 4.75, -0.35)
			local arm = group("arm" .. L, CF(shoulder), "torso")
			add(arm, Sculpt.shape():blob(CF(shoulder), 0.36, 0.36, 0.36, 18), steel)
			add(arm, Sculpt.shape():tube({ shoulder, shoulder:Lerp(elbow, 0.5), elbow }, { 0.19, 0.17, 0.19 }, 16), white)
			local fore = group("fore" .. L, CF(elbow), "arm" .. L)
			add(fore, Sculpt.shape():blob(CF(elbow), 0.36, 0.36, 0.36, 20), steel)
			local function lerp(k) return elbow:Lerp(wrist, k) end
			add(fore, Sculpt.shape():tube({ lerp(0.05), lerp(0.3), lerp(0.7), lerp(0.95), lerp(1.02) }, { 0.22, 0.23, 0.3, 0.34, 0.24 }, 18), steel)
			local h = CFrame.lookAt(wrist, wrist + (wrist - elbow), V(0, 0, -1)) -- -Z on down the arm, +Y forward
			add(fore, box(h * CF(0, 0.06, -0.24) * A(math.pi / 2, 0, 0), 0.5, 0.5, 0.52, 0.1), pale) -- the wedge that closes on it
			add(fore, box(h * CF(0, 0.2, -0.62) * A(math.pi / 2, 0, 0), 0.4, 0.4, 0.16, 0.05, 0.7), steel)
			add(fore, box(h * CF(0, 0.3, -0.78) * A(math.pi / 2, 0, 0), 0.13, 0.5, 0.1, 0.03, 0.5), pale)
			local hook = {}
			for i, q in { { -0.12, -0.2, 0.17 }, { -0.36, -0.5, 0.2 }, { -0.42, -0.88, 0.19 }, { -0.24, -1.18, 0.16 }, { 0.06, -1.24, 0.12 }, { 0.2, -1.12, 0.07 } } do
				local p = h * V(0, q[1], q[2])
				hook[i] = { p.X, p.Y, p.Z, q[3] }
			end
			local hp, hr = spline(hook, 18)
			add(fore, Sculpt.shape():tube(hp, hr, 14), steel)

			-- legs: thin white thighs, shins flared like his maker's brother's trousers, a turned-down cuff with a bolt in it
			local hip, knee, ankle = V(s * 0.46, 4.75, 0), V(s * 0.82, 2.95, -0.12), V(s * 1.05, 0.92, 0)
			local leg = group("leg" .. L, CF(hip), "hips")
			add(leg, Sculpt.shape():tube({ hip, hip:Lerp(knee, 0.5), knee }, { 0.25, 0.22, 0.24 }, 16), white)
			local shin = group("shin" .. L, CF(knee), "leg" .. L)
			local function sh(k) return knee:Lerp(ankle, k) end
			add(shin, Sculpt.shape():tube({ sh(-0.16), sh(-0.13), sh(0), sh(0.3), sh(0.65), sh(0.92), sh(1.0) }, { 0.16, 0.27, 0.31, 0.37, 0.5, 0.62, 0.55 }, 24), steel)
			local foot = group("foot" .. L, CF(ankle), "shin" .. L)
			local turn = CF(s * 1.05, 0, 0) * A(0, -s * 0.62, 0)
			add(foot, lathe({ { 0.72, 0 }, { 0.721, 0.62 }, { 0.78, 0.68 }, { 1.0, 0.7 }, { 1.1, 0.66 }, { 1.12, 0.56 }, { 1.121, 0 } }, 0.96, 28):warp(function(p) return p + V(0, 0.1 * p.Z, 0) end):place(turn, 1), white)
			add(foot, disc(turn * CF(-s * 0.68, 0.9, 0) * A(0, s * math.pi / 2, 0), 0.13, -0.05, 0.05, 14), metal(STEEL, 0.03))
			trainer(add, foot, turn * CF(0, 0, 0.12), 2.55)
			-- what he flies on: kept up inside the shin until it is wanted
			local fire = group("fire" .. L, CF(turn * V(0, 0.2, 0.1)), "foot" .. L)
			local rings = {}
			for i, q in { { 0.12, 0.14, "FFF000" }, { -0.12, 0.25, "FFF000" }, { -0.35, 0.27, "FF9A00" }, { -0.62, 0.24, "FF9A00" }, { -0.85, 0.19, "FF6400" }, { -1.1, 0.13, "FF0000" }, { -1.4, 0.06, "FF0000" }, { -1.65, 0, "FF0000" } } do
				rings[i] = { cf = turn * CF(0, q[1], 0.1) * A(math.pi / 2, 0, i * 0.24), rx = q[2], ry = q[2], col = rgb(q[3]), prof = function(a) return 1 + 0.26 * math.cos(a * 5) end }
			end
			add(fire, Sculpt.shape():loft(rings, 20), { color = rgb("FF9A00"), ink = 0, facing = PAPER })
			for i = 0, 2 do -- loose tongues of it
				local a = i / 3 * TAU + s
				local b = turn * CF(math.cos(a) * 0.2, 0, 0.1 + math.sin(a) * 0.2)
				add(fire, Sculpt.shape():tube({ b * V(0, 0, 0), b * V(math.cos(a) * 0.08, -0.45, math.sin(a) * 0.08), b * V(math.cos(a) * 0.05, -0.95 - 0.15 * i, math.sin(a) * 0.05) }, { 0.04, 0.1, 0 }, 7), { color = rgb("FF2A00"), ink = 0, facing = PAPER })
			end
		end
		return groups, V(3.6, 12.6, 3.2)
	end

	------------------------------------------------------------------ what they shoot (client/FX draws these through client/Ink)
	-- One of Sawtooth's rockets, nose along -Z (04965_1: red, dark-banded, on a lick of fire).
	function R.rocket()
		local list = {}
		local function add(shape, opts) table.insert(list, { shape, opts }) end
		local red = { color = RED, ink = 0.05, inkColor = rgb("6E0000") }
		local rings = {}
		for i, q in { { 0.75, 0.2, "B00000" }, { 0.5, 0.26, "FF0000" }, { 0.05, 0.28, "4C4C50" }, { -0.1, 0.28, "FF0000" }, { -0.55, 0.26, "B00000" }, { -0.85, 0.17, "B00000" }, { -1.1, 0, "B00000" } } do
			rings[i] = { cf = CF(0, 0, q[1]), rx = q[2], ry = q[2], col = rgb(q[3]) }
		end
		add(Sculpt.shape():loft(rings, 14), red)
		for i = 0, 3 do
			local c = A(0, 0, i * math.pi / 2)
			local pts = { c * V(0, 0.2, 0.2), c * V(0, 0.52, 0.72), c * V(0, 0.52, 0.98), c * V(0, 0.18, 0.76) }
			local function side(x) local t = {} for k, p in pts do t[k] = p + c:VectorToWorldSpace(V(x, 0, 0)) end return { cf = c * CF(x * 0.4, 0.33, 0.66), pts = t } end
			add(Sculpt.shape():loft({ side(-0.03), side(0.03) }, 4), red)
		end
		add(Sculpt.shape():tube({ V(0, 0, 0.7), V(0, 0, 0.95), V(0, 0, 1.3), V(0, 0, 1.9) }, { 0.16, 0.24, 0.15, 0 }, 10, 1, { rgb("FFF000"), rgb("FF9A00"), rgb("FF6400"), rgb("FF6400") }), { color = rgb("FF9A00"), ink = 0, facing = PAPER })
		return list
	end
	-- One bar of Squarewave's: the wave he is named after, standing across the way it is going (-Z).
	function R.bar()
		local pts, x, up = {}, -2.4, false
		table.insert(pts, V(x, -0.7, 0))
		for _ = 1, 6 do
			up = not up
			table.insert(pts, V(x, up and 0.7 or -0.7, 0))
			x += 0.8
			table.insert(pts, V(x, up and 0.7 or -0.7, 0))
		end
		local s = Sculpt.shape()
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			if (b - a).Magnitude > 0.01 then
				local d = b - a
				s:merge(box(CF((a + b) / 2), math.abs(d.X) + 0.26, math.abs(d.Y) + 0.26, 0.26, 0.03))
			end
		end
		return { { s, { color = BLUE, ink = 0.07, inkColor = INK, crease = 30 } } }
	end

	------------------------------------------------------------------ motion
	--[[ SQUAREWAVE is on a beat, and he moves the way his wave does: held, then over, then held. Idle: nodding, the peace sign
	bobbing. Walk: a bandy-legged bounce. Attack: he winds back on the wind-up, then leans in with his mouth open and throws the
	bar at you off an open hand. Hurt: his head rings like a bell. Beaten: he shorts out, sits down where he is, and his head comes off. ]]
	local function sq(t, sharp) return math.clamp(math.sin(t) * (sharp or 5), -1, 1) end
	function R.pose.squarewave(r, dt, t)
		local P = {}
		local go = math.min(r.speed / 9, 1)
		r.phase += dt * (1.2 + r.speed * 0.7)
		local s, beat = math.sin(r.phase), (t + r.seed) * 5.4
		local bob = sq(beat) * (1 - 0.4 * go)
		local lift = math.abs(s) * 0.3 * go 
		local lean, twist, headX, headY, headZ, jaw = 0.1 * go, 0, 0.09 * bob, sq((t + r.seed) * 0.7, 3) * 0.22 * (1 - go), 0.05 * sq(beat / 2), 0
		if math.floor((t + r.seed) / 3.2) % 3 == 0 then jaw = math.max(0, sq(beat * 2)) * 0.7 end -- a few bars to himself
		local arm = { L = 0.1 * bob, R = 0.12 * bob - s * 0.5 * go }
		local fore, out = { L = 0.08 * bob, R = 0.25 + 0.3 * go }, { L = 0, R = 0 }
		local leg = { L = s * 0.75 * go, R = -s * 0.75 * go }
		local shin = { L = -math.max(-s, 0) * 0.9 * go, R = -math.max(s, 0) * 0.9 * go }
		local back, sink = 0, 0
		if r.act == "present" then
			local k = t - r.actT
			if k < 3 then -- hands up, a hop, and he is ready when you are
				local e = ease(k / 0.35) * (1 - ease((k - 2.4) / 0.5))
				lift += 0.7 * math.abs(math.sin(math.min(k, 1.2) / 0.6 * math.pi)) * e
				arm.R, out.R, jaw, headX = 1.9 * e, 0.5 * e, math.max(0, sq(beat * 2)) * e, headX - 0.2 * e
			else r.act = nil end
		end
		if r.atkT then
			local k, W = t - r.atkT, r.atkW
			if k < W then
				local e = ease(k / W)
				lean, twist, arm.R, fore.R, back, headX = lean - 0.22 * e, 0.45 * e, -0.9 * e, 1.2 * e, 0.35 * e, -0.2 * e
			elseif k < W + 0.45 then
				local e = 1 - ease((k - W - 0.18) / 0.27)
				lean, twist, arm.R, fore.R, back, headX, jaw = lean + 0.3 * e, -0.4 * e, 1.55 * e, 0.1, -0.5 * e, -0.25 * e, e
			else r.atkT = nil end
		end
		if r.hurtT then
			local k = (t - r.hurtT) / 0.45
			if k < 1 then
				local h = (1 - k) ^ 2
				headZ += 0.55 * h * math.cos(k * 22)
				lean -= 0.25 * h
				back += 0.3 * h
				out.L += 0.4 * h
				out.R += 0.4 * h
			else r.hurtT = nil end
		end
		local body = CF(0, lift, back) * A(-lean, 0, s * 0.07 * go)
		if r.dieT then
			local k = t - r.dieT
			local buzz = k < 0.7 and 1 - k / 0.7 or 0 -- shorting out (04539)
			local f = math.clamp((k - 0.5) / 0.3, 0, 1) ^ 2
			body = CF(math.noise(t * 40, 1) * 0.3 * buzz, -1.02 * f, 0) * A(0, 0, math.noise(t * 36, 5) * 0.5 * buzz)
			leg.L, leg.R, shin.L, shin.R = 1.05 * f, 1.2 * f, 0.35 * f, 0.2 * f
			arm.L, arm.R, fore.L, fore.R, out.L, out.R = -0.75 * f, -0.2 * f, -1.2 * f, -0.2 * f, 0.7 * buzz, 0.7 * buzz
			twist, jaw = 0, 1
			local h = math.clamp((k - 0.8) / 0.5, 0, 1) -- the head rolls off his front and stops between his feet
			P.head = CF(0, -2.0 * h * h + 0.5 * math.sin(math.pi * h), -1.25 * h) * A(-0.35 * h + math.noise(t * 40, 9) * 0.6 * buzz, 0.4 * h, 0.55 * h)
		end
		P.torso = CF(0, -0.05 * (bob + 1) * (1 - go), 0) * A(0, twist, 0) -- the beat is in his knees: the feet stay put
		P.head = P.head or A(headX, headY, headZ)
		P.jaw = CF(0, -0.1 * jaw, 0) * A(0.1 * jaw, 0, 0)
		for _, L in { "L", "R" } do
			local side = L == "L" and -1 or 1
			local a = spring(r, "arm" .. L, arm[L], dt, 260, 22)
			P["arm" .. L] = A(a, 0, side * out[L])
			P["fore" .. L] = A(fore[L], 0, 0)
			P["hand" .. L] = A(0, 0, L == "L" and 0.18 * sq(beat, 3) or 0)
			P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(shin[L], 0, 0)
			P["foot" .. L] = A(-(leg[L] + shin[L]) * 0.8, 0, 0)
		end
		return body, P
	end

	--[[ SAWTOOTH moves like his: a long slow rise and a sudden drop. Idle: a closed black slab, the head following. Moving: up off the
	floor on his shoes, tipped forward, feet trailing. Attack: the cloak is thrown open on the wind-up, the racks swing out, and he
	jolts back as each pair goes. Hurt: a hitch of the head, no more. Beaten: his jets cough, he drops on his knees with the
	cloak hanging open, and goes over backwards like a door. ]]
	local function saw(x) return x % 1 end
	function R.pose.sawtooth(r, dt, t)
		local P = {}
		local go = math.clamp((r.speed - 1.5) / 6, 0, 1)
		local fly = spring(r, "fly", go, dt, 40, 11)
		local open, jolt, headX, headZ, lean, sink = 0, 0, 0, 0.05, 0.16 * fly, 0
		local headY = math.noise(math.floor((t + r.seed) / 3) * 0.7, r.seed) * 0.7 * (1 - go)
		local breath = saw((t + r.seed) / 3.4)
		breath = breath < 0.9 and breath / 0.9 or (1 - breath) / 0.1
		if r.act == "present" then
			local k = t - r.actT
			if k < 3.7 then
				open = ease((k - 1.1) / 0.4) * (1 - ease((k - 3.1) / 0.5))
				headX, headY = 0.32 * (1 - ease((k - 0.5) / 0.5)), 0
			else r.act = nil end
		end
		if r.atkT then
			local k, W = t - r.atkT, r.atkW
			if k < W + 1.5 then
				open = math.max(open, ease(k / math.min(W, 0.5) - 0.05) * (1 - ease((k - W - 0.95) / 0.5)))
				headX, headY = -0.12 * open, 0
				local since = k - W
				if since > 0 and since < 0.8 then jolt = math.exp(-saw(since / 0.24) * 5) * 0.3 end
			else r.atkT = nil end
		end
		if r.hurtT then
			local k = (t - r.hurtT) / 0.35
			if k < 1 then
				local h = (1 - k) ^ 2
				headZ += 0.28 * h * math.cos(k * 14)
				jolt += 0.16 * h
			else r.hurtT = nil end
		end
		local up = 1.5 * fly + 0.14 * breath * (0.3 + fly)
		local body = CF(0, up, jolt) * A(-lean + jolt * 0.25, 0, 0)
		local thigh, shin, foot, jet, arms = -0.12 * fly, -0.4 * fly, 0.34 * fly, fly, open -- the jets are in his soles: they point at the floor
		if r.dieT then
			local k = t - r.dieT
			local f = math.clamp(k / 0.4, 0, 1) ^ 2
			local over = math.clamp((k - 1.35) / 0.55, 0, 1) ^ 3
			jet = k < 0.4 and math.noise(t * 30, 2) + 0.4 or 0
			open, arms, headX, headY, headZ = 0.62 * f, 0.15 * f, 0.55 * f * (1 - over), 0, 0.2 * f
			thigh, shin, foot = 0.95 * f, -1.95 * f, -0.7 * f
			body = CF(0, -2.2 * f - 0.35 * over, 0) * CF(0, 2.4, 1.2) * A(1.42 * over, 0, 0.05 * over) * CF(0, -2.4, -1.2)
		end
		P.head = A(-headX, headY, headZ)
		for _, L in { "L", "R" } do
			local side = L == "L" and -1 or 1
			local o = spring(r, "open" .. L, open, dt, 230, 21) -- cloth and racks both overshoot a little
			local sway = math.sin(t * 1.1 + side + r.seed) * 0.015 + 0.05 * fly
			P["cloak" .. L] = A(-0.05 * fly, -side * (1.5 * o + sway), 0) * A(-0.12 * o, 0, 0)
			P["cloak" .. L] = A(0, 0, side * 0.34 * o) * P["cloak" .. L]
			P["pod" .. L] = CF(0, 0, -0.1 * o) * A(0, -side * (math.pi / 2 + 0.06) * o, 0)
			local a = spring(r, "arms" .. L, arms, dt, 150, 16)
			P["arm" .. L] = A(0.12 * a, 0, side * 1.2 * a)
			P["fore" .. L] = A(0.25 * a, 0, -side * 0.75 * a)
			P["leg" .. L] = A(thigh, 0, side * 0.1 * open)
			P["shin" .. L] = A(shin, 0, 0)
			P["foot" .. L] = A(foot, 0, 0)
			local lick = 0.12 * math.noise(t * 14, side) -- drawn fire: it jumps about, it doesn't glow
			P["fire" .. L] = CF(0, 1.6 * (1 - math.clamp(jet, 0, 1)) + (jet > 0.2 and lick or 0), 0) * A(0, jet > 0.2 and math.floor(t * 12) * 1.3 or 0, 0)
		end
		P.cloak = A(0.02 + 0.1 * fly + 0.06 * open + 0.012 * math.sin(t * 1.3 + r.seed), 0, 0)
		return body, P
	end
	return R
end
