--[[ THE ANCESTORS, as Mindfang's journal and Doc Scratch's tale draw them: near-black figures picked out in one or two colours of their own, orange
horns, and nothing in the dark but their eyes. This file has the bench they are all cut on (a trunk, limbs, locks, cloth that hangs, signs laid on a
chest) and how they move; every measurement, garment, head of hair and face is each one's own, in ForebearsA (Mindfang, Dualscar), ForebearsB (Redglare,
Darkleer) and ForebearsC (the Grand Highblood, the Summoner). The Condesce has her own file.

return function(T, X): T the tools of client/Underlings, X client/Exiles, for its kit.

Motion. A pose is a table of channels; a person has a `rest`, and moves that are keys { seconds, channels }: anything a key leaves out is where it was
standing. Channels: lift back side (the whole body), lean yaw roll, nod look tilt (head), aR oR tR fR and aL oL tL fL (arm forward, arm out, arm turned,
elbow), lR sR lL sL (thigh forward, knee back), wide (feet apart), px py pz (what they hold, however the arm is), open (hair, wings or cape spread). ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local An = require(Shared.Ancestors)
local H = require(script.Parent.Human)

return function(T, X)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local spline, link, boxy, lerpKeys, lathe, skin, spring, PAPER = T.spline, T.link, T.boxy, T.lerpKeys, T.lathe, T.skin, T.spring, T.PAPER
	local wire = X.kit.wire
	local F = { looks = {}, moves = { "rest" }, parts = {}, pose = {}, groupsOf = X.kit.groupsOf, wire = wire }
	local function hex(h) return Color3.fromHex(h) end
	F.hex, F.BLACK, F.LINE = hex, hex("0B0B0D"), hex("5C5C66")
	F.shell = { color = F.BLACK, ink = 0.035, inkColor = F.LINE }
	F.fine = { color = F.BLACK, ink = 0.02, inkColor = F.LINE }
	function F.flat(c) return { color = hex(c), ink = 0, facing = PAPER } end -- a drawn mark: the same colour from every side

	------------------------------------------------------------------ the bench
	--[[ A trunk and four limbs. s: top, low (lathe profiles), deep, k; waist, hip (joint heights); neck = points and radii; arms, legs = { R, L } controls
	{ x, y, z, radius }; and what each part is made of: trunk, seat, sleeve, cuff, thigh, shin. ]]
	function F.figure(group, add, s)
		local b = { hips = group("hips", CF(0, s.hip, 0)), torso = group("torso", CF(0, s.waist, 0)), arm = {}, leg = {} }
		add(b.hips, lathe(s.low, s.deep, 26, 0, s.k), s.seat)
		local top = lathe(s.top, s.deep, 28, 0, s.k)
		add(b.torso, s.shape and top:warp(s.shape) or top, s.trunk)
		add(b.torso, Sculpt.shape():tube(s.neck[1], s.neck[2], 16), s.throat or F.shell)
		local flat = skin(s.top, s.deep, s.k, 0)
		b.front = function(x, y) local p = flat(x, y) return s.shape and s.shape(p) or p end
		b.back = function(x, y) local p = flat(x, y) return V(p.X, p.Y, -p.Z) end
		b.lap = skin(s.low, s.deep, s.k, 0)
		for L, ctrl in s.arms do
			local p, r = spline(ctrl, 32)
			local up = group("arm" .. L, CF(p[1]), "torso")
			add(up, link(p, r, 1, 17, false, true, 12, 0), s.sleeve)
			add(up, Sculpt.shape():blob(CF(p[1]), r[1], r[1], r[1], 16), s.sleeve)
			local low = group("fore" .. L, CF(p[17]), "arm" .. L)
			add(low, link(p, r, 17, 33, true, false, 12, 0), s.cuff or s.sleeve)
			b.arm[L] = { p = p, r = r, up = up, low = low, wrist = p[33], along = (p[33] - p[30]).Unit }
		end
		for L, ctrl in s.legs do
			local p, r = spline(ctrl, 32)
			local up = group("leg" .. L, CF(p[1]), "hips")
			add(up, link(p, r, 1, 17, false, true, 14, 0), s.thigh)
			add(up, Sculpt.shape():blob(CF(p[1]), r[1], r[1] * 0.96, r[1], 16), s.thigh)
			local low = group("shin" .. L, CF(p[17]), "leg" .. L)
			add(low, link(p, r, 17, 33, true, false, 14, 0), s.shin or s.thigh)
			b.leg[L] = { p = p, r = r, up = up, low = low, ankle = p[33], foot = group("foot" .. L, CF(p[33]), "shin" .. L) }
		end
		return b
	end
	function F.band(add, g, limb, i, j, out, opts) -- something round a limb, from ring i to ring j of its 33
		local p, r = limb.p, limb.r
		local pts, rad = { p[i] }, { r[i] * 0.9 }
		for k = i, j do table.insert(pts, p[k] + (p[math.min(k + 1, 33)] - p[math.max(k - 1, 1)]).Unit * 0.004) table.insert(rad, r[k] + out) end
		table.insert(pts, p[j] + (p[j] - p[j - 1]).Unit * 0.008) table.insert(rad, r[j] * 0.9)
		add(g, Sculpt.shape():tube(pts, rad, 16), opts)
	end
	function F.shoe(add, g, at, yaw, list, opts) add(g, H.loaf(list, 14, 3):place(CF(at.X, 0, at.Z) * A(0, yaw, 0), 1), opts) end
	-- A fist round something. hold: the middle of the grip; way: along what is held; wrist: where the arm ends. k: size
	function F.fist(add, g, hold, way, wrist, k, opts, wrap)
		local z = -way.Unit
		local x = wrist - hold
		x = (x - z * x:Dot(z)).Unit
		local at = CFrame.fromMatrix(hold, x, z:Cross(x), z)
		add(g, Sculpt.shape():tube({ wrist, wrist:Lerp(hold, 0.55) }, { 0.12 * k, 0.14 * k }, 12), opts)
		add(g, Sculpt.shape():blob(at * CF(0.12 * k, 0, 0), 0.11 * k, 0.16 * k, 0.23 * k, 14), opts)
		for f = 0, 3 do
			local pts, r = {}, {}
			for i = 0, 8 do local th = 0.4 + 4.2 * i / 8 pts[i + 1], r[i + 1] = at * V(math.cos(th) * (wrap or 0.15) * k, math.sin(th) * (wrap or 0.15) * k, (0.17 - f * 0.112) * k), (0.058 - 0.018 * i / 8) * k end
			add(g, Sculpt.shape():tube(pts, r, 7), opts)
		end
		add(g, Sculpt.shape():tube({ at * V(0.12 * k, -0.09 * k, -0.1 * k), at * V(0.02 * k, -0.18 * k, -0.2 * k), at * V(-0.1 * k, -0.15 * k, -0.27 * k) }, { 0.058 * k, 0.052 * k, 0.03 * k }, 7), opts)
		return at
	end
	function F.palm(add, g, limb, side, k, curl, opts, turn, thumb) -- an open hand at the end of an arm. turn: which way its back faces
		local w = limb.wrist
		H.hand(add, g, CFrame.lookAt(w, w + limb.along, turn or V(side, 0.1, 0.2)), -side, { size = k, length = 1.2, spread = 9, curl = curl, thumb = thumb or { 46, 14, 16 }, skin = opts })
	end
	function F.sign(add, g, surf, id, cx, cy, size, w, opts, out) -- their sign, laid on a front
		for _, stroke in An.signs[An.list[id].sign] do
			local pts = {}
			for i, q in stroke do pts[i] = { cx - q[1] * size / 2, cy + q[2] * size / 2 } end -- + x is their own right: the viewer's left
			T.seam(add, g, surf, pts, out or 0.012, w, opts)
		end
	end
	function F.horn(add, g, ctrl, bands, opts, n) -- bands: { up to how far along, colour }...
		local p, r = spline(ctrl, n or 22)
		local cols = {}
		for i = 1, #p do for _, b in bands do if (i - 1) / (#p - 1) <= b[1] + 1e-6 then cols[i] = hex(b[2]) break end end end
		add(g, Sculpt.shape():tube(p, r, 10, 1, cols), opts or { color = hex(bands[1][2]), ink = 0.028, inkColor = hex("5A1A04") })
	end
	function F.lock(ctrl, face, ridge) -- a blade of hair with its broad side towards face, ridged, thin at both edges
		local p, w = spline(ctrl, 4 * (#ctrl - 1))
		local rings, h = {}, ridge or 0.42
		for i, q in p do
			local d = (p[math.min(i + 1, #p)] - p[math.max(i - 1, 1)]).Unit
			if w[i] < 1e-3 then rings[i] = { cf = CF(q), rx = 0, ry = 0 } continue end
			local across = d:Cross(face).Unit
			local out = across:Cross(d).Unit
			if out:Dot(face) < 0 then out = -out end
			local k = w[i]
			rings[i] = { cf = CF(q), pts = { q + across * k, q + across * k * 0.45 + out * k * h * 0.5, q + out * k * h, q - across * k * 0.55 + out * k * h * 0.35, q - across * k, q - out * k * h * 0.7 } }
		end
		return Sculpt.shape():loft(rings, 6)
	end
	--[[ A round thing that hangs, open to being any shape: rows { y, half width, front z, back z } from the top down. o.n points round, o.k squareness,
	o.fold(a, y) -> scale, o.hem(a) -> how much longer it is there, o.cap closes the top. Returns the shape and the point at (a, y): a from the front, + to +X ]]
	function F.bell(rows, o)
		local up = {}
		for i = #rows, 1, -1 do table.insert(up, rows[i]) end
		local function key(n) local q = {} for i, r in up do q[i] = { r[1], r[n] } end return q end
		local W, Z0, Z1 = key(2), key(3), key(4)
		local top, low, n = rows[1][1], rows[#rows][1], o.n or 56
		local function at(a, y, out)
			local e = boxy(a, o.k or 2.1) * (o.fold and o.fold(a, y) or 1)
			local z0, z1 = lerpKeys(Z0, y), lerpKeys(Z1, y)
			return V(math.sin(a) * (lerpKeys(W, y) * e + (out or 0)), y, (z0 + z1) / 2 - math.cos(a) * ((z1 - z0) / 2 * e + (out or 0)))
		end
		local rings = {}
		local m = o.rows or 14
		if o.cap then rings[1] = { cf = CF(0, top + o.cap, (rows[1][3] + rows[1][4]) / 2), rx = 0, ry = 0 } end
		for i = 0, m do
			local pts, mid = {}, 0
			for j = 0, n - 1 do
				local a = j / n * TAU
				local y = top + (low + (o.hem and o.hem(a) or 0) - top) * i / m
				pts[j + 1] = at(a, y)
				mid += y / n
			end
			table.insert(rings, { cf = CF(0, mid, (lerpKeys(Z0, mid) + lerpKeys(Z1, mid)) / 2), pts = pts })
		end
		return Sculpt.shape():loft(rings, n), at
	end
	--[[ A sheet of cloth down somebody's back: rows { y, right edge x, left edge x, z at the edges, z in the middle }, n across. fold(t, y) in studs, t from 1 at
	the right edge to -1 at the left; hem(t): how much lower the bottom row hangs there. ]]
	function F.cape(rows, o)
		local rings, n = {}, o.n or 24
		for i, q in rows do
			local outer, inner, last = {}, {}, i == #rows
			for j = 0, n do
				local t = 1 - 2 * j / n
				local x = q[3] + (q[2] - q[3]) * (t + 1) / 2
				local y = q[1] + (last and o.hem and o.hem(t) or 0)
				local z = q[4] + (q[5] - q[4]) * math.sqrt(math.max(0, 1 - t * t)) + (o.fold and o.fold(t, q[1]) or 0)
				outer[j + 1], inner[n + 1 - j] = V(x, y, z), V(x * 0.985, y, z - (o.thick or 0.07))
			end
			table.move(inner, 1, #inner, #outer + 1, outer)
			rings[i] = { cf = CF((q[2] + q[3]) / 2, q[1], q[4] + (q[5] - q[4]) * 0.6), pts = outer }
		end
		return Sculpt.shape():loft(rings, (n + 1) * 2)
	end
	function F.edge(pts, w, opts, add, g) add(g, wire(pts, w, 5), opts) end

	------------------------------------------------------------------ motion
	local HOME = {}
	local ZERO = { lift = 0, back = 0, side = 0, lean = 0, yaw = 0, roll = 0, nod = 0, look = 0, tilt = 0, aR = 0, oR = 0, tR = 0, fR = 0, aL = 0, oL = 0, tL = 0, fL = 0,
		lR = 0, sR = 0, lL = 0, sL = 0, wide = 0, px = 0, py = 0, pz = 0, open = 0 }
	F.people = {} -- kind -> { rest, stride, up, hit, acts = { name = keys }, fall, extra(r, P, c, body, t, dt), glance }
	local function over(c, keys, k) -- lays a list of keys over the channels; false once it has run out
		local n = #keys
		if k >= keys[n][1] then return false end
		local i = 1
		while k >= keys[i + 1][1] do i += 1 end
		local a, b = keys[i], keys[i + 1]
		local u = math.clamp((k - a[1]) / math.max(b[1] - a[1], 1e-3), 0, 1)
		u = b[3] == "snap" and H.ease(u) or H.smooth(u)
		for ch, was in c do
			local from, to = a[2][ch] or was, b[2][ch] or was
			if from ~= was or to ~= was then c[ch] = from + (to - from) * u end
		end
		return true
	end
	function F.add(kind, person)
		F.looks[kind], F.people[kind] = { {} }, person
		for name in person.acts do if not table.find(F.moves, name) then table.insert(F.moves, name) end end
		for ch, v in ZERO do if person.rest[ch] == nil then person.rest[ch] = v end end
		F.pose[kind] = function(r, dt, t)
			local w, c = t + r.seed, table.clone(person.rest)
			local go = math.clamp(r.speed / 10, 0, 1)
			local idle = 1 - go
			r.phase += dt * (0.7 + r.speed * person.stride)
			local s, breath, slow = math.sin(r.phase), math.sin(w * 1.3), math.sin(w * 0.6)
			-- standing: breath and weight. walking: thighs and knees, the arms against them
			c.lift += (0.11 * math.abs(math.cos(r.phase)) - 0.05) * go
			c.side += 0.05 * slow * idle
			c.lean += -0.08 * go + 0.012 * breath
			c.yaw += 0.1 * s * go
			c.roll += 0.015 * slow * idle + 0.03 * s * go
			c.look += (math.noise(math.floor(w / 3.1) * 4.7, r.seed) * (person.glance or 1)) * idle
			c.look = spring(r, "look", c.look, dt, 20, 8)
			c.nod += 0.02 * breath
			c.aR += -0.3 * s * go * (person.swingR or 1) + 0.02 * breath
			c.aL += 0.3 * s * go * (person.swingL or 1) + 0.02 * breath
			c.lR += 0.62 * s * go
			c.lL += -0.62 * s * go
			c.sR += math.min(0, s) * 0.85 * go
			c.sL += math.min(0, -s) * 0.85 * go
			if r.atkT then
				local W = r.atkW
				if not over(c, { { 0, HOME }, { W * 0.75, person.up }, { W, person.up }, { W + 0.1, person.hit, "snap" }, { W + 0.38, person.hit }, { W + 0.85, HOME } }, t - r.atkT) then r.atkT = nil end
			end
			if r.act == "rest" then r.act = nil end
			if r.act then
				local keys = person.acts[r.act]
				if not keys or not over(c, keys, t - r.actT) then r.act = nil end
			end
			local kick = 0
			if r.hurtT then
				local q = (t - r.hurtT) / 0.35
				if q < 1 then
					kick = q < 0.12 and q / 0.12 or (1 - (q - 0.12) / 0.88) ^ 2
					c.back += 0.35 * kick
					c.lean += 0.14 * kick
					c.nod -= 0.2 * kick
					c.look += 0.35 * kick
				else r.hurtT = nil end
			end
			if r.dieT then over(c, { { 0, HOME }, { person.falls or 0.8, person.fall, "snap" }, { 1e9, person.fall } }, t - r.dieT) end

			local P = {}
			local body = CF(c.side, c.lift, c.back) * A(0, c.yaw * 0.4, 0)
			P.hips = A(c.lean * 0.3, 0, -c.roll)
			P.torso = A(c.lean * 0.8, c.yaw * 0.6, c.roll)
			P.head = A(c.nod - c.lean * 0.6, c.look - c.yaw * 0.7, c.tilt - c.roll)
			for i, L in { "R", "L" } do
				local d = i == 1 and 1 or -1
				P["arm" .. L] = A(c["a" .. L], 0, d * c["o" .. L]) * A(0, d * c["t" .. L], 0)
				P["fore" .. L] = A(c["f" .. L], 0, 0)
				P["leg" .. L] = P.hips:Inverse() * A(c["l" .. L], 0, d * c.wide)
				P["shin" .. L] = A(c["s" .. L], 0, 0)
				P["foot" .. L] = A(-(c["l" .. L] + c["s" .. L]) * 0.7, 0, -d * c.wide)
			end
			if person.holds then -- whatever the arm is doing, it points where it is meant to
				local chain = body.Rotation * P.torso * P["arm" .. person.holds] * P["fore" .. person.holds]
				P.prop = chain:Inverse() * (body.Rotation * A(0, c.py, 0) * A(c.px, 0, 0) * A(0, 0, c.pz))
			end
			person.extra(r, P, c, t, dt, go, w, kick)
			return body, P
		end
	end
	-- What hangs, hangs late: how far something trails, sways and spreads, on springs of its own
	function F.trail(r, c, dt, go, k)
		k = k or 1
		return spring(r, "tr", math.clamp(0.22 * go - c.lean * 0.6, -0.3, 0.45) * k, dt, 24, 5.5), spring(r, "sw", (-c.roll * 1.2 - c.yaw * 0.3) * k, dt, 20, 4), spring(r, "op", c.open, dt, 30, 6)
	end

	for _, file in { "ForebearsA", "ForebearsB", "ForebearsC" } do require(script.Parent[file])(T, F, H) end
	return F
end
