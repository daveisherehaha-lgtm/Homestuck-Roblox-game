--[[ LORD ENGLISH, who is already here. Panels: 08050 (full length, from the front), 08051 (from below, roaring), 08076_1 and 08076_3 (the face),
08075_2 (the same face, younger). Measured off 08050, 12 studs from the floor to the crown of his skull: the skull a quarter of that high and a
fifth wide; the trunk a third wide and hardly narrower at the waist; fists as big as the head; the coat 1.05 high over a hump, 1.6 across its tails.
Signature shapes: a bare skull hung in front of the hump, not on top of it; the coat, an arch of stripes over the head and down to two tails that
blow out sideways; both fists up; one leg of gold with a rubber foot. Breaks: fists, tails, the hollow between the legs, the notch in the lapels.
Asymmetry: the gold leg and the gold fang on his right, one tail low and one kicked up, eyes that never match, the torn trouser legs.
Attitude: braced, knees out, about to bring the roof down. The spots on his cheekbones stay red; everything else that is coloured keeps changing.

What changes is painted white and tinted as he moves (LOOKS, read off the frames of 08050 and 08051): both eyes, the two stripes of the lining
(groups linA*, linB*), and the light round him, which is the outline of his coat and fists.

return function(T, X): T the tools of client/Underlings, X client/Exiles, for its kit. ]]

local H = require(script.Parent.Human)

return function(T, X)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local link, spline, boxy, lerpKeys, ease, spring, PAPER = T.link, T.spline, T.boxy, T.lerpKeys, T.ease, T.spring, T.PAPER
	local kit = X.kit
	local wire, groupsOf = kit.wire, kit.groupsOf
	local function hex(h) return Color3.fromHex(h) end
	local E = { looks = { english = { {} } }, moves = { "roar" }, parts = {}, pose = {} }

	local SKIN, LINE, SKULL, JAW = hex("147500"), hex("0B4400"), hex("0A4A02"), hex("053000")
	local COAT, TAIL, INSIDE, WHITE = hex("2DD739"), hex("24C231"), hex("0C3910"), hex("FFFFFF")
	local GOLD, RED = hex("FFC600"), hex("E00000")
	-- his right eye, his left, stripe A, stripe B, the light round him
	local LOOKS = {}
	for i, q in { { "E00000", "FFE700", "FFE700", "A651FF", "008641" }, { "008641", "4040FF", "FFE700", "0B0B0B", "FF6400" }, { "A651FF", "0B0B0B", "FF6400", "008641", "4040FF" },
		{ "FF6400", "FFE700", "E00000", "4040FF", "008641" }, { "E00000", "FFE700", "A651FF", "FFE700", "A651FF" }, { "4040FF", "008641", "0B0B0B", "FFE700", "FFE700" } } do
		LOOKS[i] = {}
		for k, h in q do LOOKS[i][k] = hex(h) end
	end

	local flesh = { color = SKIN, soft = 0.45, ink = 0.045, inkColor = hex("0A3800") }
	local bone = { color = SKULL, soft = 0.3, ink = 0.035, inkColor = hex("021800") }
	local mark = { color = LINE, ink = 0 }
	local lit = { color = WHITE, soft = 0.55, ink = 0 }
	local cloth = { color = COAT, soft = 0.45, ink = 0.12, inkColor = WHITE }

	--[[ Cloth from a grid of points, G[i][j]: two faces and an edge all round. out(p): the way its right side faces there.
	Each side has a colour of its own. ]]
	local function sheet(G, thick, out, right, wrong)
		local s, n, m = Sculpt.shape(), #G, #G[1]
		local ids = { {}, {} }
		for i = 1, n do
			ids[1][i], ids[2][i] = {}, {}
			for j = 1, m do
				local p = G[i][j]
				local N = (G[i][math.min(j + 1, m)] - G[i][math.max(j - 1, 1)]):Cross(G[math.min(i + 1, n)][j] - G[math.max(i - 1, 1)][j])
				local o = out(p)
				N = N.Magnitude > 1e-6 and N.Unit or o.Unit
				if N:Dot(o) < 0 then N = -N end
				local core = p
				if i == 1 or i == n or j == 1 or j == m then core = p:Lerp(G[math.clamp(i, 2, math.max(n - 1, 2))][math.clamp(j, 2, math.max(m - 1, 2))], 0.4) end
				for f = 1, 2 do
					table.insert(s.P, p + N * thick / 2 * (f == 1 and 1 or -1))
					table.insert(s.core, core)
					ids[f][i][j] = #s.P
				end
			end
		end
		local function quad(a, b, c, d, col) table.insert(s.T, { a, b, c, c = col }) table.insert(s.T, { a, c, d, c = col }) end
		for f = 1, 2 do
			local g = ids[f]
			for i = 1, n - 1 do for j = 1, m - 1 do quad(g[i][j], g[i][j + 1], g[i + 1][j + 1], g[i + 1][j], f == 1 and right or wrong) end end
		end
		local a, b = ids[1], ids[2]
		for i = 1, n - 1 do for _, j in { 1, m } do quad(a[i][j], a[i + 1][j], b[i + 1][j], b[i][j], right) end end
		for j = 1, m - 1 do for _, i in { 1, n } do quad(a[i][j], a[i][j + 1], b[i][j + 1], b[i][j], right) end end
		return s
	end
	local function through(list, t) -- a smooth line through points, t from 0 to 1
		local f = math.clamp(t, 0, 1) * (#list - 1)
		local i = math.min(math.floor(f), #list - 2)
		local u = f - i
		local b, c = list[i + 1], list[i + 2]
		local a, d = list[i] or b * 2 - c, list[i + 3] or c * 2 - b
		return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u ^ 2 + (3 * b - a - 3 * c + d) * u ^ 3)
	end
	local function run(ctrl, n) -- { x, y, z, radius }: points and radii
		return spline(ctrl, n)
	end
	-- A body from { y, half width, front, back }: at(a, y) round it (+ towards +X from the front), front(x, y) on its face.
	local function mass(keys, k)
		local w, f, b = {}, {}, {}
		for i, q in keys do w[i], f[i], b[i] = { q[1], q[2] }, { q[1], q[3] }, { q[1], q[4] } end
		local function at(a, y)
			local z0, z1, e = lerpKeys(f, y), lerpKeys(b, y), boxy(a, k)
			return V(math.sin(a) * lerpKeys(w, y) * e, y, (z0 + z1) / 2 - math.cos(a) * (z1 - z0) / 2 * e)
		end
		local function front(x, y)
			local z0, z1 = lerpKeys(f, y), lerpKeys(b, y)
			local u = math.min(math.abs(x) / lerpKeys(w, y), 0.995)
			return V(x, y, (z0 + z1) / 2 - (z1 - z0) / 2 * (1 - u ^ k) ^ (1 / k))
		end
		return at, front
	end
	local function smoothed(keys, n) -- the same table, run through a curve
		local out = {}
		for i = 0, (#keys - 1) * n do
			local q = {}
			for c = 1, 4 do
				local col = {}
				for j, r in keys do col[j] = r[c] end
				q[c] = through(col, i / ((#keys - 1) * n))
			end
			out[i + 1] = q
		end
		return out
	end
	local function solid(at, y0, y1, rows, n, bump)
		local rings = {}
		for i = 0, rows do
			local y, pts = y0 + (y1 - y0) * i / rows, {}
			for j = 0, n - 1 do
				local a = j / n * TAU - math.pi
				local p = at(a, y)
				pts[j + 1] = bump and bump(p, a, y) or p
			end
			rings[i + 1] = { cf = CF((pts[1] + pts[n // 2 + 1]) / 2), pts = pts }
		end
		return Sculpt.shape():loft(rings, n)
	end
	local function hump(x, w) return math.exp(-(x / w) ^ 2) end
	local function step(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end

	local BODY = smoothed({ { 4.9, 1.72, -1.2, 1.2 }, { 5.6, 1.9, -1.3, 1.3 }, { 6.3, 1.98, -1.28, 1.4 }, { 7.0, 2.08, -1.36, 1.55 }, { 7.7, 2.16, -1.52, 1.7 }, { 8.4, 2.14, -1.5, 1.8 }, { 9.1, 2.0, -1.24, 1.85 },
		{ 9.9, 1.76, -0.84, 1.8 }, { 10.7, 1.42, -0.42, 1.65 }, { 11.3, 1.02, -0.05, 1.4 }, { 11.75, 0.45, 0.25, 1.0 } }, 3)
	local HEAD = smoothed({ { 9.92, 0.72, -2.46, -0.95 }, { 10.06, 0.8, -2.52, -0.75 }, { 10.3, 0.86, -2.47, -0.5 }, { 10.58, 0.93, -2.38, -0.25 }, { 10.85, 0.98, -2.36, -0.05 }, { 11.12, 1.06, -2.44, 0.05 },
		{ 11.42, 1.05, -2.36, 0.05 }, { 11.7, 0.92, -2.16, -0.06 }, { 11.92, 0.66, -1.9, -0.3 }, { 12.05, 0.28, -1.55, -0.7 } }, 3)

	--[[ The coat, one half of it: from the edge that frames him (E), over the shoulder, to the middle of his back. Rows down from the top of the arch.
	Each row is a curve through four points. ]]
	local ROWS = {
		{ V(0, 12.42, -0.95), V(0, 12.8, -0.45), V(0, 12.78, 0.4), V(0, 12.3, 1.15) },
		{ V(0.82, 12.14, -0.98), V(1.75, 12.42, -0.35), V(1.3, 12.3, 0.8), V(0, 11.95, 1.65) },
		{ V(1.26, 11.45, -1.0), V(2.85, 11.72, -0.3), V(2.3, 11.55, 1.15), V(0, 11.15, 2.0) },
		{ V(1.5, 10.5, -1.04), V(3.35, 10.7, -0.45), V(2.85, 10.5, 1.45), V(0, 10.15, 2.28) },
		{ V(1.72, 9.3, -1.14), V(3.2, 9.35, -0.66), V(2.9, 9.2, 1.55), V(0, 9.0, 2.38) },
		{ V(1.94, 8.05, -1.2), V(3.0, 8.05, -0.82), V(2.85, 7.9, 1.55), V(0, 7.75, 2.32) },
		{ V(2.12, 7.05, -1.16), V(3.1, 6.95, -0.76), V(3.0, 6.7, 1.6), V(0, 6.45, 2.32) },
		{ V(2.55, 6.25, -1.04), V(3.5, 6.2, -0.5), V(3.4, 5.5, 1.8), V(0, 5.2, 2.5) },
		{ V(3.2, 5.62, -0.82), V(4.1, 5.5, 0.1), V(3.75, 4.0, 2.15), V(0, 4.1, 2.8) },
	}
	local function coatAt(s, u) -- s down the edge, u away from it
		local four = {}
		for c = 1, 4 do
			local list = {}
			for i, r in ROWS do list[i] = r[c] end
			four[c] = through(list, s)
		end
		return through(four, u)
	end
	-- how wide the lining is turned out, down the edge: up to the notch, and on from it
	local TURN = { { 0, 0.4 }, { 0.12, 0.44 }, { 0.3, 0.72 }, { 0.42, 1.12 }, { 0.425, 0.5 }, { 0.52, 1.0 }, { 0.75, 1.04 }, { 0.9, 0.86 }, { 1, 0.7 } }
	-- the tails: a lower edge, lined, and an upper one, from inside the coat to the tip
	local TAILS = {
		R = { { V(2.7, 6.1, -0.98), V(3.9, 5.2, -0.72), V(5.4, 4.86, -0.2), V(7.0, 4.78, 0.4), V(8.4, 4.46, 0.8), V(9.6, 3.95, 0.9) },
			{ V(2.8, 7.3, -0.5), V(4.4, 7.1, 0.35), V(5.9, 6.65, 0.95), V(7.3, 6.0, 1.25), V(8.5, 5.1, 1.2), V(9.62, 4.0, 0.92) } },
		L = { { V(-2.7, 6.1, -0.98), V(-3.8, 5.5, -0.74), V(-5.2, 5.28, -0.3), V(-6.5, 5.62, 0.2), V(-7.9, 6.95, 0.6), V(-9.2, 8.7, 0.7) },
			{ V(-2.8, 7.3, -0.5), V(-4.3, 7.0, 0.35), V(-5.6, 7.35, 0.95), V(-6.9, 7.6, 1.2), V(-8.1, 7.95, 1.05), V(-9.22, 8.74, 0.72) } },
	}

	function E.parts.english()
		local groups, group, add = groupsOf()
		local hips = group("hips", CF(0, 4.9, 0))
		local torso = group("torso", CF(0, 5.5, 0))

		------------------------------------------------ the trunk, cut the way 08050 draws it
		local round, front = mass(BODY, 2.3)
		local function under(x) return 7.72 - 0.34 * math.sin(math.pi * math.min(math.abs(x) / 2.0, 1)) end -- the bottom of the chest
		local function relief(x, y)
			local u = math.abs(x)
			local chest = 0.2 * step((y - under(x)) / 0.16) * hump(y - 8.15, 0.85) * (1 - 0.9 * hump(x, 0.16)) * step((1.95 - u) / 0.6)
			local rib = 0.09 * step((y - (6.86 - 0.3 * hump(u - 1.5, 0.5))) / 0.1) * step((under(x) - y) / 0.12) * step((1.9 - u) / 0.5)
			local belly = 0
			for _, q in { { 6.48, 0.26 }, { 5.92, 0.24 }, { 5.45, 0.2 } } do belly += 0.12 * hump(y - q[1], q[2]) * hump(u - 0.44, 0.33) end
			return chest + rib + belly
		end
		local function cut(x, y) local p = front(x, y) return V(p.X, p.Y, p.Z - relief(x, y)) end
		add(torso, solid(round, 4.9, 11.75, 44, 36, function(p, a, y) return math.cos(a) > 0 and V(p.X, p.Y, p.Z - relief(p.X, y) * step(math.cos(a) * 3)) or p end), flesh)
		local function draw(g, pts, w, even)
			local list, r = {}, {}
			local ctrl = {}
			for i, q in pts do ctrl[i] = V(q[1], q[2], 0) end
			local n = 7 * (#pts - 1)
			for i = 0, n do
				local q = through(ctrl, i / n)
				list[i + 1] = cut(q.X, q.Y) - V(0, 0, 0.005)
				r[i + 1] = w * (even and 1 or 0.3 + 0.7 * math.sin(math.pi * (0.06 + 0.88 * i / n)))
			end
			add(g, Sculpt.shape():tube(list, r, 5), mark)
		end
		draw(torso, { { 0.02, 8.78 }, { 0.05, 8.3 }, { 0, 7.74 } }, 0.05)
		draw(torso, { { 0.0, 9.35 }, { -0.1, 9.2 }, { -0.04, 9.05 } }, 0.045)
		for s = -1, 1, 2 do
			draw(torso, { { 0, 7.72 }, { s * 0.55, 7.5 }, { s * 1.1, 7.4 }, { s * 1.55, 7.5 }, { s * 1.9, 7.68 } }, 0.055)
			draw(torso, { { 0, 6.92 }, { s * 0.6, 6.88 }, { s * 1.15, 6.72 }, { s * 1.6, 6.86 }, { s * 1.85, 7.02 } }, 0.05)
			draw(torso, { { s * 0.86, 6.7 }, { s * 0.8, 6.3 }, { s * 0.86, 5.95 }, { s * 0.76, 5.5 } }, 0.045)
			draw(torso, { { 0, 6.15 }, { s * 0.4, 6.1 }, { s * 0.78, 6.18 } }, 0.042)
		end
		draw(torso, { { 0, 6.66 }, { -0.03, 6.4 }, { 0, 6.18 } }, 0.042)
		draw(torso, { { 1.8, 8.95 }, { 1.4, 8.78 }, { 1.15, 8.72 }, { 1.05, 8.4 }, { 1.08, 8.1 } }, 0.04) -- veins, one shoulder's nothing like the other's
		draw(torso, { { 1.15, 8.7 }, { 0.95, 8.5 }, { 0.85, 8.3 } }, 0.034)
		draw(torso, { { -1.75, 9.15 }, { -1.35, 9.2 }, { -1.05, 8.95 } }, 0.04)
		draw(torso, { { -1.55, 9.15 }, { -1.62, 8.85 }, { -1.48, 8.65 } }, 0.034)
		for s = -1, 1, 2 do -- braces
			local G = {}
			for i = 0, 16 do
				local y = 9.4 - 4.05 * i / 16
				local x = lerpKeys({ { 5.3, 1.26 }, { 6.75, 1.24 }, { 8.3, 1.72 }, { 9.4, 1.62 } }, y)
				local row = {}
				for j = 0, 4 do local q = cut(s * (x + (j - 2) * 0.082), y) row[j + 1] = q - V(-s * 0.02, 0, 0.05) end
				G[i + 1] = row
			end
			add(torso, sheet(G, 0.08, function() return V(0, 0, -1) end, hex("20A628"), hex("20A628")), { color = hex("20A628"), ink = 0.025, inkColor = hex("0B4400") })
		end

		------------------------------------------------ the skull: it hangs in front of him
		local head = group("head", CF(0, 10.4, -0.4), "torso")
		local skullAt, face = mass(HEAD, 2.35)
		local EYES = { { 0.46, 10.83, 0.34, 0.33, 0.14 }, { -0.47, 10.87, 0.36, 0.34, 0.24 } } -- x, y, half width, half height, how far it slants
		local function dent(x, y)
			local d = 0
			for _, q in EYES do d += 0.15 * hump(math.sqrt(((x - q[1]) / (q[3] * 1.3)) ^ 2 + ((y - q[2]) / (q[4] * 1.3)) ^ 2), 0.85) end
			local u = math.abs(x)
			d -= 0.2 * hump(y - (11.2 + 0.1 * u), 0.13) * step((1.05 - u) / 0.4) * (1 - 0.55 * hump(x, 0.14)) -- the brow, pinched in the middle
			d -= 0.07 * hump(y - 10.12, 0.12) * step((0.8 - u) / 0.3) -- where the teeth are rooted
			return d
		end
		local function mask(x, y) local p = face(x, y) return V(x, y, p.Z + dent(x, y)) end
		add(head, solid(skullAt, 9.92, 12.05, 26, 36, function(p, a, y) return math.cos(a) > 0 and V(p.X, p.Y, p.Z + dent(p.X, y) * step(math.cos(a) * 3)) or p end), bone)
		add(head, Sculpt.shape():tube({ V(0, 10.6, -0.6), V(0, 10.1, 0.0), V(0, 9.6, 0.5) }, { 0.75, 0.8, 0.95 }, 20), flesh) -- his neck
		for s = -1, 1, 2 do -- cheekbones, knobs on the end of an arch, and the spots on them
			local p, r = run({ { s * 0.5, 10.28, -2.0, 0.24 }, { s * 0.8, 10.36, -1.98, 0.32 }, { s * 1.06, 10.42, -1.82, 0.37 }, { s * 1.16, 10.5, -1.4, 0.26 }, { s * 0.98, 10.66, -0.9, 0.12 } }, 16)
			add(head, Sculpt.shape():tube(p, r, 14):merge(Sculpt.shape():blob(CF(p[1]), 0.2, 0.2, 0.2, 12)), bone)
			local o = V(s * 0.5, 0.06, -0.86).Unit
			local c = V(s * 1.07, 10.42, -1.8) + o * 0.31
			add(head, Sculpt.shape():blob(CFrame.lookAt(c, c + o) * A(0, 0, s * 0.45) * A(math.pi / 2, 0, 0), 0.25, 0.13, 0.19, 18), { color = RED, soft = 0.4, ink = 0 })
			-- nose: two slits that meet
			local list = {}
			for i, q in { { 0.02, 10.72 }, { 0.09, 10.55 }, { 0.13, 10.42 }, { 0.06, 10.44 } } do list[i] = mask(s * q[1], q[2]) - V(0, 0, 0.012) end
			add(head, Sculpt.shape():tube(list, { 0.02, 0.045, 0.05, 0 }, 6), { color = hex("010800"), ink = 0 })
		end
		for i, q in EYES do -- the eyes: a lens set in the socket, lopsided, the inner corner lower
			local g = group(i == 1 and "eyeR" or "eyeL", CF(q[1], q[2], -2.2), "head")
			local s = q[1] > 0 and 1 or -1
			local G, W = {}, {}
			for ring = 0, 5 do
				local a, b = {}, {}
				for j = 0, 24 do
					local th, f = j / 24 * TAU, ring / 5
					local w = 1 - 0.13 * math.max(0, math.sin(th)) * (1 + s * math.cos(th) * -0.9)
					local x, y = q[1] + math.cos(th) * q[3] * w * f, q[2] + math.sin(th) * q[4] * w * f + s * math.cos(th) * f * q[5] * 0.32
					local p = mask(x, y)
					a[j + 1] = V(p.X, p.Y, p.Z - 0.02 - 0.09 * math.sqrt(1 - (f * 0.98) ^ 2))
					local k = 1 + 0.17 * f
					local e = mask(q[1] + (x - q[1]) * k, q[2] + (y - q[2]) * k)
					b[j + 1] = e - V(0, 0, 0.012)
				end
				G[ring + 1], W[ring + 1] = a, b
			end
			local ahead = function() return V(0, 0, -1) end
			add(g, sheet(G, 0.03, ahead, WHITE, WHITE), { color = WHITE, ink = 0, facing = PAPER })
			add(head, sheet(W, 0.02, ahead, hex("021200"), hex("021200")), { color = hex("021200"), ink = 0 })
			local c = mask(q[1] - s * 0.1, q[2] - 0.05) - V(0, 0, 0.135)
			add(head, Sculpt.shape():blob(CFrame.lookAt(c, c - V(0, 0, 1)) * A(math.pi / 2, 0, 0), 0.062, 0.025, 0.062, 14), { color = WHITE, ink = 0, facing = PAPER })
		end
		add(head, Sculpt.shape():blob(CF(0, 9.98, -1.72), 0.66, 0.34, 0.66, 20), { color = hex("020A00"), ink = 0 }) -- the dark in his mouth
		local jaw = group("jaw", CF(0, 10.12, -0.95), "head")
		local JAWS = smoothed({ { 9.16, 0.42, -2.36, -1.5 }, { 9.24, 0.54, -2.42, -1.3 }, { 9.45, 0.64, -2.44, -1.05 }, { 9.7, 0.74, -2.42, -0.85 }, { 9.86, 0.77, -2.36, -0.75 } }, 3)
		local jawAt, chin = mass(JAWS, 3.2)
		add(jaw, solid(jawAt, 9.16, 9.86, 7, 40), { color = JAW, ink = 0.035, inkColor = hex("021800") })
		do -- a floor to the mouth, dark, so an open jaw is hollow
			local rings = {}
			for i, k in { 0.86, 0 } do
				local pts = {}
				for j = 0, 39 do local p = jawAt(j / 40 * TAU - math.pi, 9.86) pts[j + 1] = V(p.X * k, 9.868 + 0.01 * i, -1.55 + (p.Z + 1.55) * k) end
				rings[i] = { cf = CF(0, 9.7, -1.55), pts = pts }
			end
			add(jaw, Sculpt.shape():loft(rings, 40), { color = hex("020A00"), ink = 0 })
		end
		local function tooth(g, p, down, w, long, opts, hook)
			local side = V(1, 0, 0)
			local tip = p + V(hook or 0, down * long, 0.03)
			local mid = p:Lerp(tip, 0.5) + V((hook or 0) * -0.25, 0, -0.03)
			local rings = {}
			for i, q in { { p - V(0, down * 0.09, 0), 0.85 }, { p, 1 }, { mid, 0.68 } } do
				rings[i] = { cf = CF(q[1]) * A(math.pi / 2, 0, 0), rx = w * q[2], ry = w * q[2] * 0.8 }
			end
			rings[4] = { cf = CF(tip), rx = 0, ry = 0 }
			add(g, Sculpt.shape():loft(rings, 7), opts)
		end
		local ivory = { color = hex("2B8A17"), ink = 0.014, inkColor = hex("021800") }
		for _, q in { { 0.64, 0.1, 0.16 }, { 0.24, 0.085, 0.2 }, { 0.09, 0.075, 0.17 }, { -0.06, 0.08, 0.2 }, { -0.21, 0.08, 0.17 }, { -0.35, 0.075, 0.15 }, { -0.66, 0.1, 0.17 } } do
			tooth(head, face(q[1], 9.97) + V(0, 0, 0.05), -1, q[2], q[3], ivory)
		end
		tooth(head, face(0.43, 10.08) - V(0, 0, 0.02), -1, 0.115, 0.5, { color = GOLD, ink = 0.02, inkColor = hex("6A4A00") }, -0.05) -- the one that is gold
		tooth(head, face(-0.5, 10.02) - V(0, 0, 0.0), -1, 0.11, 0.36, ivory, 0.03)
		for _, q in { { 0.56, 0.09, 0.15 }, { 0.32, 0.08, 0.13 }, { 0.16, 0.075, 0.16 }, { 0.0, 0.075, 0.13 }, { -0.14, 0.075, 0.16 }, { -0.29, 0.08, 0.14 }, { -0.62, 0.09, 0.16 } } do
			tooth(jaw, chin(q[1], 9.84) + V(0, 0, 0.09), 1, q[2], q[3], ivory)
		end

		------------------------------------------------ the coat, and the lining turned out round its edge
		local coat = group("coat", CF(0, 9, 0.5), "torso")
		local stripes = { [""] = { group("linA", CF(0, 9, 0.5), "coat"), group("linB", CF(0, 9, 0.5), "coat") } }
		local MID = V(0, 8.6, 0.3)
		for side = -1, 1, 2 do
			local function flip(p) return V(p.X * side, p.Y, p.Z) end
			local function away(p) local d = p - MID return V(d.X, d.Y * 0.6, d.Z) + V(0, 0.01, 0) end
			local G = {}
			for i = 0, 25 do
				local row = {}
				for j = 0, 15 do
					local p = coatAt(i / 25, j / 15)
					if j > 7 and i > 10 then p += (p - V(0, p.Y, 0.3)).Unit * 0.12 * math.sin(j * 1.8) * step((i - 10) / 10) end -- it hangs in folds behind
					row[j + 1] = flip(p)
				end
				G[i + 1] = row
			end
			add(coat, sheet(G, 0.14, away, COAT, INSIDE), cloth)
			-- stripes, as long along the edge as they are in the panel
			local edge, long = {}, 0
			for i = 0, 200 do
				if i > 0 then long += (coatAt(i / 200, 0) - coatAt((i - 1) / 200, 0)).Magnitude end
				edge[i + 1] = long
			end
			local n = 15
			local function where(d) -- the s that is d along the edge
				for i = 2, 201 do if edge[i] >= d then return (i - 2 + (d - edge[i - 1]) / (edge[i] - edge[i - 1])) / 200 end end
				return 1
			end
			for c = 0, n - 1 do
				local s0, s1 = where(long * c / n), where(long * (c + 1) / n)
				local g = {}
				for i = 0, 4 do
					local row = {}
					local s = s0 + (s1 - s0) * i / 4
					local e = coatAt(s, 0)
					local wide = lerpKeys(TURN, s)
					local u = 0
					repeat u += 0.004 until (coatAt(s, u) - e).Magnitude >= wide or u > 0.6
					for j = 0, 4 do
						local p = coatAt(s, u * j / 4)
						if j == 0 then p += (p - coatAt(s, 0.04)).Unit * 0.12 end -- round the edge of the coat
						local o = away(p).Unit
						row[j + 1] = flip(p) + flip(o) * (0.12 + 0.05 * math.sin(math.pi * j / 4))
					end
					g[i + 1] = row
				end
				add(stripes[""][(c + (side > 0 and 0 or 1)) % 2 + 1], sheet(g, 0.12, away, WHITE, WHITE), lit)
			end
		end
		-- the light round him goes up in flames off his shoulders, no two alike (08050)
		for i, q in {
			{ { 0.1, 12.5, 0.2, 0.5 }, { -0.5, 13.2, 0.25, 0.4 }, { -0.6, 14.1, 0.3, 0.2 }, { -0.95, 14.7, 0.3, 0.1 }, { -0.75, 15.5, 0.3, 0 } },
			{ { 1.3, 12.2, 0.2, 0.6 }, { 1.5, 12.9, 0.25, 0.44 }, { 1.25, 13.6, 0.3, 0.24 }, { 0.85, 14.4, 0.3, 0 } },
			{ { 0.5, 12.5, 0.4, 0.4 }, { 0.62, 13.1, 0.42, 0.24 }, { 0.36, 13.7, 0.42, 0 } },
			{ { 2.3, 11.6, 0.2, 0.6 }, { 2.75, 12.3, 0.22, 0.4 }, { 2.55, 12.9, 0.25, 0.2 }, { 2.75, 13.4, 0.25, 0 } },
			{ { 3.1, 10.7, 0.2, 0.5 }, { 3.75, 11.3, 0.2, 0.32 }, { 3.65, 11.8, 0.2, 0.15 }, { 3.9, 12.3, 0.2, 0 } },
			{ { -1.2, 12.3, 0.2, 0.5 }, { -1.65, 12.9, 0.25, 0.34 }, { -1.5, 13.5, 0.3, 0.16 }, { -1.75, 13.9, 0.3, 0 } },
			{ { -2.1, 11.8, 0.2, 0.55 }, { -2.6, 12.4, 0.2, 0.36 }, { -2.5, 13.0, 0.22, 0.18 }, { -2.85, 13.6, 0.22, 0 } },
			{ { -3.0, 10.8, 0.2, 0.5 }, { -3.7, 11.4, 0.2, 0.34 }, { -3.75, 12.0, 0.2, 0.16 }, { -3.55, 12.6, 0.2, 0 } },
		} do
			local b = q[1]
			local g = group("aura" .. i, CF(b[1], b[2], b[3]), "coat")
			g.mat = Enum.Material.Neon
			add(g, H.lock(q, 0.28, V(b[1], b[2] - 1, b[3] + 2), 16), { color = WHITE, ink = 0, facing = PAPER })
		end
		for L, q in TAILS do
			local s = L == "R" and 1 or -1
			local t = group("tail" .. L, CF(s * 3, 6.4, -0.3), "coat")
			local la, lb = group("linAtail" .. L, CF(s * 3, 6.4, -0.3), "tail" .. L), group("linBtail" .. L, CF(s * 3, 6.4, -0.3), "tail" .. L)
			local function on(u, v)
				local a, b = through(q[1], u), through(q[2], u)
				local p = a:Lerp(b, v)
				return p + V(0, 0, 0.32 * math.sin(v * math.pi) * math.sin(u * 7) * (1 - u))
			end
			local G = {}
			for i = 0, 20 do
				local row = {}
				for j = 0, 6 do row[j + 1] = on(i / 20, j / 6) end
				G[i + 1] = row
			end
			local ahead = function() return V(0, 0.3, -1) end
			add(t, sheet(G, 0.13, ahead, TAIL, TAIL), cloth)
			for c = 0, 9 do
				local g = {}
				for i = 0, 4 do
					local row, u = {}, 0.04 + 0.955 * (c + i / 4) / 10
					local tall = math.max((through(q[2], u) - through(q[1], u)).Magnitude, 0.02)
					local v = math.min(1, lerpKeys({ { 0, 0.72 }, { 0.5, 0.62 }, { 0.8, 0.52 }, { 1, 0.4 } }, u) / tall)
					for j = 0, 3 do row[j + 1] = on(u, v * j / 3 * 1.02 - 0.02) + V(0, 0, -0.12) end
					g[i + 1] = row
				end
				add((c + (s > 0 and 1 or 0)) % 2 == 0 and la or lb, sheet(g, 0.13, ahead, WHITE, WHITE), lit)
			end
		end

		------------------------------------------------ sleeves, cuffs, fists
		for s = -1, 1, 2 do
			local L = s > 0 and "R" or "L"
			local up = s > 0 and 0 or 0.12
			local p, r = run({ { s * 1.95, 10.25, 0.45, 1.1 }, { s * 3.3, 9.62, 0.3, 1.36 }, { s * 4.3, 7.95 + up, -0.2, 1.12 }, { s * 5.0, 8.15 + up, -0.85, 1.02 }, { s * 5.62, 8.82 + up, -1.3, 1.02 } }, 40)
			local g1 = group("arm" .. L, CF(p[1]), "torso")
			add(g1, link(p, r, 1, 21, false, true, 18, 0), cloth)
			add(g1, Sculpt.shape():blob(CF(p[1]), r[1], r[1], r[1], 14), cloth)
			local g2 = group("fore" .. L, CF(p[21]), "arm" .. L)
			add(g2, link(p, r, 21, 41, true, false, 18, 0), cloth)
			local w, d = p[41], (p[41] - p[37]).Unit
			local cf = CFrame.lookAt(w, w + d, V(0, 0, -1))
			local a, b = group("linAcuff" .. L, CF(w), "fore" .. L), group("linBcuff" .. L, CF(w), "fore" .. L)
			for i = 0, 11 do -- the cuff: turned back, a stripe a twelfth of the way round
				local g = {}
				for k, q in { { 0.75, 1.06 }, { 0.3, 1.2 }, { -0.12, 1.28 }, { -0.36, 1.26 }, { -0.42, 1.12 }, { -0.3, 0.94 } } do
					local row = {}
					for j = 0, 3 do
						local th = (i + j / 3) / 12 * TAU + q[1] * 0.25
						row[j + 1] = cf * V(math.cos(th) * q[2], math.sin(th) * q[2], q[1])
					end
					g[k] = row
				end
				add(i % 2 == 0 and a or b, sheet(g, 0.12, function(q) return q - w + d * 0.1 end, WHITE, WHITE), lit)
			end
			local hand = group("hand" .. L, CF(w), "fore" .. L)
			add(hand, Sculpt.shape():tube({ w - d * 0.5, w, w + d * 0.35, w + d * 0.6 }, { 0.8, 0.78, 0.68, 0.6 }, 18), flesh)
			-- a fist of his own: four fingers rolled up over a slab of a palm, the thumb locked across them. -Z the way the arm points, -Y the palm's side
			local to = V(s * 0.3, 0.93, -0.16).Unit
			local f = CFrame.lookAt(w + d * 0.45, w + d * 0.45 + to, V(s * 0.45, 0.1, 0.85))
			local own = { color = SKIN, soft = 0.45, ink = 0.05, inkColor = hex("0A3800") }
			local rings = {}
			for i, q in { { 0.35, 0.5, 0.45, 0 }, { 0.05, 0.72, 0.56, 0 }, { -0.4, 0.95, 0.62, 0.02 }, { -0.95, 1.06, 0.56, 0.08 }, { -1.35, 1.02, 0.4, 0.12 }, { -1.5, 0.8, 0.2, 0.12 } } do
				rings[i] = { cf = f * CF(0, q[4], q[1]), rx = q[2], ry = q[3], prof = function(a) return boxy(a, 2.8) end }
			end
			add(hand, Sculpt.shape():loft(rings, 18), own)
			for i = 1, 4 do
				local x, k = -s * (0.78 - (i - 1) * 0.52), ({ 0.98, 1.06, 1, 0.86 })[i] -- the first finger is the one nearest his thumb
				local list, rr = run({ { 0, 0.5, -1.02, 0.26 }, { 0, 0.42, -1.48 * k, 0.34 }, { 0, -0.28, -1.72 * k, 0.33 }, { 0, -0.86, -1.36 * k, 0.33 }, { 0, -0.92, -0.72 * k, 0.29 }, { 0, -0.62, -0.42, 0.22 } }, 11)
				for j, v in list do list[j] = f * V(x * (1 - 0.05 * j / 12), v.Y, v.Z) end
				add(hand, Sculpt.shape():tube(list, rr, 8), own)
			end
			local list, rr = run({ { -s * 0.7, -0.05, -0.1, 0.36 }, { -s * 1.02, -0.62, -0.32, 0.35 }, { -s * 0.84, -1.14, -0.62, 0.32 }, { -s * 0.3, -1.3, -0.84, 0.29 }, { s * 0.12, -1.22, -0.92, 0.2 }, { s * 0.22, -1.18, -0.93, 0 } }, 15)
			for j, v in list do list[j] = f * v end
			add(hand, Sculpt.shape():tube(list, rr, 10), own)
		end

		------------------------------------------------ trousers, or what is left of them
		local paper = { color = WHITE, ink = 0.05, inkColor = hex("9AA8A0") }
		local PELVIS = smoothed({ { 3.75, 0.9, -0.75, 0.95 }, { 4.1, 1.85, -1.15, 1.35 }, { 4.6, 2.2, -1.36, 1.5 }, { 5.2, 2.12, -1.42, 1.5 }, { 6.0, 2.06, -1.4, 1.5 } }, 3)
		local hipAt = mass(PELVIS, 2.4)
		do
			local rings = {}
			for i = 0, 12 do
				local pts = {}
				for j = 0, 47 do
					local a = j / 48 * TAU - math.pi
					local top = 5.98 - 0.66 * step(math.cos(a) * 1.15)
					pts[j + 1] = hipAt(a, 3.75 + (top - 3.75) * i / 12)
				end
				rings[i + 1] = { cf = CF(0, 3.75 + 2 * i / 12, 0.05), pts = pts }
			end
			add(hips, Sculpt.shape():loft(rings, 48), paper)
		end
		local function leg(L, ctrl, hem)
			local p, r = run(ctrl, 40)
			local g1 = group("leg" .. L, CF(p[1]), "hips")
			add(g1, link(p, r, 1, 21, false, true, 20, 0), flesh)
			local rings, n = {}, 32
			for i = 0, 12 do
				local pts = {}
				for j = 0, n - 1 do
					local th = j / n * TAU
					local f = 1 + (hem(th) - 1) * i / 12
					local k = math.min(math.floor(f), 39)
					local c = p[k]:Lerp(p[k + 1], f - k)
					local d = (p[k + 1] - p[k]).Unit
					local x = d:Cross(V(0, 0, 1)).Unit
					pts[j + 1] = c + (x * math.cos(th) + x:Cross(d) * math.sin(th)) * (r[k] + 0.1 + 0.05 * i / 12)
				end
				local k = math.clamp(math.floor(1 + 15 * i / 12), 1, 40)
				rings[i + 1] = { cf = CF(p[k]), pts = pts }
			end
			add(g1, Sculpt.shape():loft(rings, n), paper)
			return p, r, g1
		end
		local function tears(seed, a, b) -- a torn edge: where the cloth stops, along the leg, round it
			return function(th)
				local j = th / TAU * 9
				local f = math.abs((j + 0.3 * math.sin(j * 2.1 + seed)) % 1 * 2 - 1)
				return a + b * (0.5 + 0.5 * math.sin(math.floor(j) * 2.7 + seed)) * f + 1.2 * math.sin(th + seed)
			end
		end
		-- his right: the thigh, and a leg of gold on a rubber foot
		local p = leg("R", { { 1.15, 4.7, 0, 1.12 }, { 2.25, 4.1, -0.4, 1.06 }, { 3.12, 3.45, -0.6, 0.86 }, { 3.45, 3.2, -0.6, 0.78 }, { 3.55, 3.0, -0.6, 0.74 } }, tears(1, 11.5, 7))
		local peg = group("shinR", CF(p[21]), "legR")
		do
			local gold = { color = GOLD, ink = 0.045, inkColor = hex("7A5200"), crease = 40 }
			local top, low = V(3.36, 3.62, -0.6), V(3.95, 0, -0.42)
			local axis = (low - top).Unit
			local frame = CFrame.lookAt(top, low, V(0, 0, -1))
			local long = (low - top).Magnitude
			local function ringed(list, n, g, opts)
				local rings = {}
				for i, q in list do rings[i] = { cf = frame * CF(0, 0, -q[1]), rx = q[2], ry = q[2] } end
				add(g, Sculpt.shape():loft(rings, n), opts)
			end
			ringed({ { -0.36, 0.6 }, { -0.16, 0.98 }, { -0.1, 1.04 }, { 0.3, 1.02 }, { 0.36, 0.94 } }, 14, peg, { color = hex("FFE000"), ink = 0.045, inkColor = hex("7A5200"), crease = 40 })
			ringed({ { 0.3, 0.92 }, { 0.92, 0.9 }, { 0.92, 0.84 }, { 1.7, 0.66 }, { 2.4, 0.52 }, { 3.0, 0.45 }, { 3.02, 0.3 } }, 14, peg, gold)
			for i = 0, 13 do -- stones set round it
				local col = ({ "E00000", "FFE000", "A651FF", "FFE000", "FF6400", "A651FF", "FF6400" })[i % 7 + 1]
				local th = (i + 0.5) / 14 * TAU
				local o = frame:VectorToWorldSpace(V(math.cos(th), math.sin(th), 0))
				local c = frame * V(math.cos(th) * 0.9, math.sin(th) * 0.9, -0.63)
				local f = CFrame.lookAt(c, c + o, axis)
				local rings = {}
				for k, q in { { 0.04, 0.18, 0.19 }, { -0.05, 0.18, 0.19 }, { -0.09, 0.11, 0.12 } } do
					rings[k] = { cf = f * CF(0, 0, q[1]), pts = { f * V(q[2], q[3], q[1]), f * V(-q[2], q[3], q[1]), f * V(-q[2], -q[3], q[1]), f * V(q[2], -q[3], q[1]) } }
				end
				add(peg, Sculpt.shape():loft(rings, 4), { color = hex(col), ink = 0.02, inkColor = hex("7A5200"), crease = 30 })
			end
			ringed({ { 2.92, 0 }, { 2.92, 0.46 }, { 3.05, 0.52 }, { 3.35, 0.54 }, { long - 0.12, 0.5 }, { long - 0.02, 0.36 }, { long, 0 } }, 20, peg, { color = hex("18A618"), ink = 0.045, inkColor = hex("0A4A08") })
		end
		-- his left: his own
		local q, qr = leg("L", { { -1.15, 4.7, 0, 1.12 }, { -2.05, 4.2, -0.4, 1.08 }, { -2.72, 3.35, -0.62, 0.92 }, { -2.98, 2.25, -0.25, 0.86 }, { -3.05, 1.0, 0.05, 0.56 } }, tears(4, 13.5, 8))
		local shin = group("shinL", CF(q[21]), "legL")
		add(shin, link(q, qr, 21, 41, true, false, 20, 0), flesh)
		local foot = group("footL", CF(q[41]), "shinL")
		do
			local ft = CF(q[41].X, 0, q[41].Z) * A(0, 0.95, 0)
			add(foot, Sculpt.shape():loft({ { cf = ft * CF(0, 0.35, 0.75), rx = 0, ry = 0 }, { cf = ft * CF(0, 0.42, 0.6), rx = 0.34, ry = 0.38 }, { cf = ft * CF(0, 0.66, 0.2), rx = 0.52, ry = 0.72 }, { cf = ft * CF(0, 0.66, -0.2), rx = 0.56, ry = 0.7 },
				{ cf = ft * CF(0, 0.46, -0.8), rx = 0.62, ry = 0.46 }, { cf = ft * CF(0, 0.34, -1.35), rx = 0.72, ry = 0.34 }, { cf = ft * CF(0, 0.28, -1.65), rx = 0.62, ry = 0.24 }, { cf = ft * CF(0, 0.26, -1.75), rx = 0, ry = 0 } }, 24)
				:warp(function(v) return V(v.X, math.max(v.Y, 0.02), v.Z) end), flesh)
			for i = -1, 1 do
				local a, b, c = ft * V(i * 0.4, 0.32, -1.35), ft * V(i * 0.52, 0.34, -1.95), ft * V(i * 0.6, 0.16, i == 0 and -2.6 or -2.42)
				add(foot, Sculpt.shape():tube({ a, a:Lerp(b, 0.5), b, b:Lerp(c, 0.5), c }, { 0.3, 0.29, 0.27, 0.2, 0 }, 14), flesh)
			end
		end

		return groups, V(6, 12.8, 5)
	end

	------------------------------------------------------------------ how he moves
	local Prefs = script.Parent:FindFirstChild("Settings")
	Prefs = Prefs and require(Prefs)
	local function shine(r, t) -- the colours move on: steady, and not at all for somebody who has flashes off
		local look = Prefs and Prefs.values.flashes == false and 1 or math.floor(t / 0.8) % #LOOKS + 1
		if r.look == look then return end
		r.look = look
		local c = LOOKS[look]
		for _, j in r.order do
			local n = j.name
			local body = n == "eyeR" and c[1] or n == "eyeL" and c[2] or n:sub(1, 4) == "linA" and c[3] or n:sub(1, 4) == "linB" and c[4] or n:sub(1, 4) == "aura" and c[5] or nil
			local glows = n == "coat" or n == "tailR" or n == "tailL" or n == "armR" or n == "armL" or n == "foreR" or n == "foreL"
			for _, m in j.motors do
				if body then m.Part1.Color = body elseif glows and not m.Part1.CastShadow then m.Part1.Color = c[5] end
			end
		end
	end

	--[[ LORD ENGLISH does not fidget. A breath that lifts the whole of him, the skull swinging slowly from one of you to the next, the tails and fists
	never quite still. "roar": down into it, then up, fists apart and the jaw as wide as it goes (08051). Struck, he hardly notices. ]]
	function E.pose.english(r, dt, t)
		shine(r, t)
		local q = kit.gait(r, dt, t, 0.34, 0.42)
		local idle = 1 - q.go
		q.breath = math.sin(q.w * 1.1)
		q.look = spring(r, "look", 0.5 * math.clamp(math.noise(math.floor(q.w / 3.6) * 5.1, r.seed) * 2.4, -1, 1) * idle, dt, 14, 6)
		q.nod = 0.03 * q.breath
		q.roll += 0.02 * math.sin(q.w * 0.55) * idle
		local open, wide = 0.1 + 0.05 * q.breath, 0
		for _, L in { "L", "R" } do
			local k = L == "L" and 0 or 1.7
			q.arm[L] = q.arm[L] * 0.4 + 0.03 * math.sin(q.w * 1.1 + k)
			q.fore[L] = 0.035 * math.sin(q.w * 1.9 + k)
			q.out[L] = 0.04 * q.breath
		end
		if r.atkT then -- both fists go up and come down together
			local k, W = t - r.atkT, r.atkW
			local up, down = 0, 0
			if k < W then up = ease(k / W)
			elseif k < W + 0.16 then local e = (k - W) / 0.16 up, down = 1 - e, e
			elseif k < W + 0.8 then down = 1 - ease((k - W - 0.16) / 0.64)
			else r.atkT = nil end
			for _, L in { "L", "R" } do q.arm[L] += 0.75 * up + 0.35 * down q.fore[L] += 0.3 * up - 1.25 * down end
			q.lean += 0.13 * up - 0.3 * down
			q.nod += 0.16 * up - 0.12 * down
			open += 0.35 * up + 0.2 * down
			wide = 0.3 * up
		end
		if r.act == "roar" then
			local k = t - r.actT
			if k < 2.6 then
				local dip = math.sin(math.clamp(k / 0.5, 0, 1) * math.pi) * (k < 0.5 and 1 or 0)
				local e = ease((k - 0.4) / 0.25) * (1 - ease((k - 2.0) / 0.6))
				local shake = 0.02 * math.sin(k * 47) * e
				q.look *= 1 - e
				q.nod = -0.2 * dip + 0.34 * e + shake
				q.lean += -0.14 * dip + 0.13 * e
				q.lift -= 0.25 * dip
				open = 0.1 + 0.62 * e + shake
				wide = 0.42 * e
				for _, L in { "L", "R" } do q.arm[L] = -0.2 * dip + 0.45 * e q.fore[L] = 0.15 * e + shake * 2 end
			else r.act = nil end
		end
		if r.dieT then -- to one knee, and the head goes down
			local e = ease((t - r.dieT) / 1.1)
			q.lift, q.lean, q.nod, open = q.lift - 1.1 * e, q.lean - 0.32 * e, q.nod - 0.3 * e, open * (1 - e)
			for _, L in { "L", "R" } do q.arm[L] -= 0.7 * e q.fore[L] -= 0.5 * e end
		end
		q.out.L += wide q.out.R += wide
		local root, P = kit.wear(r, t, q)
		P.jaw = A(-open, 0, 0)
		local flap = 0.05 * math.sin(q.w * 1.7) + 0.03 * math.sin(q.w * 3.1 + 1)
		P.tailR = A(0, spring(r, "tr", flap - 0.25 * q.go - wide * 0.3, dt, 40, 5), 0.05 * math.sin(q.w * 1.3))
		P.tailL = A(0, spring(r, "tl", -flap * 0.8 + 0.25 * q.go + wide * 0.3, dt, 40, 5), 0.05 * math.sin(q.w * 1.45 + 2))
		for i = 1, 8 do P["aura" .. i] = A(0, 0, 0.13 * math.sin(q.w * 2.3 + i * 1.9) + 0.06 * math.sin(q.w * 4.1 + i)) end
		if r.dieT then P.legL, P.shinL = A(0.45 * ease((t - r.dieT) / 1.1), 0, 0), A(-0.9 * ease((t - r.dieT) / 1.1), 0, 0) end
		return root, P
	end

	return E
end
