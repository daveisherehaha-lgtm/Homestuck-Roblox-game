--[[ Human: how people are built and moved (client only). The creatures' way (client/Underlings) is a stack of smooth lathes
under an ink line: right for black carapaces, where all you see is the outline, and wrong for anyone pale, who comes out
as a set of balloons. A person here is made of drawn sections with planes in them, and stands on their own feet.

  THE BODY
  hull    a trunk, a head, a pelvis: half a cross-section per height, drawn by hand, mirrored and run through a curve
  sweep   a limb or a sleeve: a section carried along a line, with its own width, depth and squareness at every point
  limb    a sweep cut at the elbow or the knee into two halves that bend on a ball
  folds   cloth: ridges and valleys laid over a hull or a sweep by angle and height, so a sleeve is not a pipe
  sheet   anything cut from flat stock and curved: a cap's peak, a lens, a buckle, a strap (real edges, both faces)
  lock    one lock of hair: a tapered blade with a ridge down it. A haircut is many, all rooted in a shell of hair
  loaf    a shoe: sections along its length with a flat bottom
  hand    a palm, four jointed fingers and a thumb, curled as told; bare or in a cut-off glove

  THE MOVEMENT
  reach   two-bone reach: puts a hand or a foot exactly where it is told
  walk    planted feet: a foot on the floor stays where it is while the body goes over it, so nothing slides; starting,
          stopping, turning on the spot and shifting weight all come out of where the feet are
  spring, ease, blend

Nothing here is a look: no shared face, hair, shoe or walk. Each person brings their own sections, cloth and a table of
how they move (see client/HumanBro, the first). ]]

local Sculpt = require(script.Parent.Sculpt)

local H = {}
local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local I = CFrame.identity

------------------------------------------------------------------ helpers
local function cat(a, b, c, d, u) return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u * u * u) end
-- A number, or keys { {t, value}, ... } looked up in straight lines.
local function keyed(v, t, default)
	if v == nil then return default end
	if type(v) == "number" then return v end
	if t <= v[1][1] then return v[1][2] end
	for i = 1, #v - 1 do
		local a, b = v[i], v[i + 1]
		if t <= b[1] then return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1]) end
	end
	return v[#v][2]
end
H.keyed = keyed
local function boxy(a, k) return (math.abs(math.cos(a)) ^ k + math.abs(math.sin(a)) ^ k) ^ (-1 / k) end
H.boxy = boxy

-- A smooth line through { x, y, z, radius } points: n + 1 points and radii.
function H.line(ctrl, n)
	local p, r = {}, {}
	for i = 0, n do
		local f = i / n * (#ctrl - 1)
		local k = math.min(math.floor(f), #ctrl - 2)
		local u, q = f - k, {}
		local a, b, c, d = ctrl[math.max(k, 1)], ctrl[k + 1], ctrl[k + 2], ctrl[math.min(k + 3, #ctrl)]
		for j = 1, 4 do q[j] = cat(a[j] or 0, b[j] or 0, c[j] or 0, d[j] or 0, u) end
		p[i + 1], r[i + 1] = V(q[1], q[2], q[3]), math.max(q[4], 0)
	end
	return p, r
end

--[[ Folds: { a0, v0, a1, v1, width, height }: a line in the cloth from (a0, v0) to (a1, v1), a in degrees from the front
(+ towards +X), v up a hull or along a sweep. It swells in the middle and dies at its ends. Height below 0 is a valley. ]]
local function foldAt(list, ang, v, R)
	local sum = 0
	for _, f in list do
		local ax, ay = 0, f[2]
		local bx, by = math.rad(f[3] - f[1]) * R, f[4]
		local px = (ang - math.rad(f[1]) + math.pi) % TAU - math.pi
		px *= R
		local dx, dy = bx - ax, by - ay
		local t = math.clamp(((px - ax) * dx + (v - ay) * dy) / math.max(dx * dx + dy * dy, 1e-6), 0, 1)
		local d = math.sqrt((px - ax - dx * t) ^ 2 + (v - ay - dy * t) ^ 2) / f[5]
		if d < 1 then sum += f[6] * (1 - d) ^ 1.15 * math.sin(math.pi * (0.12 + 0.76 * t)) end
	end
	return sum
end
H.foldAt = foldAt

------------------------------------------------------------------ bodies
--[[ rows: { { y, { {x, z}, ... } }, ... }, each half a section from the middle of the front to the middle of the back (+X side);
the other half is its mirror. up / round: how many steps between rows and between points (1 = as drawn, in flat planes).
o.folds as above; o.tilt = fn(y) -> CFrame moves whole sections (a neck leaning forward). ]]
function H.hull(rows, up, round, o)
	o = o or {}
	local rings = {}
	for i = 1, #rows - 1 do
		local a, b, c, d = rows[math.max(i - 1, 1)], rows[i], rows[i + 1], rows[math.min(i + 2, #rows)]
		for k = 0, i == #rows - 1 and up or up - 1 do
			local u = k / up
			local y, half = b[1] + (c[1] - b[1]) * u, {}
			for j = 1, #b[2] do
				half[j] = V(cat(a[2][j][1], b[2][j][1], c[2][j][1], d[2][j][1], u), 0, cat(a[2][j][2], b[2][j][2], c[2][j][2], d[2][j][2], u))
			end
			local loop = table.clone(half)
			for j = #half - 1, 2, -1 do table.insert(loop, V(-half[j].X, 0, half[j].Z)) end
			local mid = V(0, y, (half[1].Z + half[#half].Z) / 2)
			local R = 0
			for _, q in half do R += (q - V(0, 0, mid.Z)).Magnitude / #half end
			local place, pts = o.tilt and o.tilt(y) or I, {}
			for j = 1, #loop do
				local q0, q1, q2, q3 = loop[(j - 2) % #loop + 1], loop[j], loop[j % #loop + 1], loop[(j + 1) % #loop + 1]
				for h = 0, round - 1 do
					local q = cat(q0, q1, q2, q3, h / round)
					if o.folds then
						local out = q - V(0, 0, mid.Z)
						q += out.Unit * foldAt(o.folds, math.atan2(out.X, -out.Z), y, R)
					end
					table.insert(pts, place * V(q.X, y, q.Z))
				end
			end
			table.insert(rings, { cf = place * CF(mid), pts = pts, col = o.col and o.col(y) })
		end
	end
	return Sculpt.shape():loft(rings, #rings[1].pts)
end
-- The hull's own surface, for laying things on it: (x, y) -> the point on its front (or back) there.
function H.surface(rows, back)
	return function(x, y)
		local i = 1
		while i < #rows - 1 and y > rows[i + 1][1] do i += 1 end
		local b, c = rows[i], rows[i + 1]
		local a, d = rows[math.max(i - 1, 1)], rows[math.min(i + 2, #rows)]
		local u = math.clamp((y - b[1]) / (c[1] - b[1]), 0, 1)
		local pts = {}
		for j = 1, #b[2] do pts[j] = V(cat(a[2][j][1], b[2][j][1], c[2][j][1], d[2][j][1], u), 0, cat(a[2][j][2], b[2][j][2], c[2][j][2], d[2][j][2], u)) end
		local ax, m = math.abs(x), #pts
		for k = 1, m - 1 do
			local j = back and m - k or k
			local p, q = pts[back and j + 1 or j], pts[back and j or j + 1]
			if ax <= q.X or k == m - 1 then
				local before, after = pts[back and math.min(j + 2, m) or math.max(j - 1, 1)], pts[back and math.max(j - 1, 1) or math.min(j + 2, m)]
				if k == 1 then before = V(-q.X, 0, q.Z) end
				local f = math.clamp((ax - p.X) / math.max(q.X - p.X, 1e-4), 0, 1)
				return V(x, y, cat(before.Z, p.Z, q.Z, after.Z, f))
			end
		end
		return V(x, y, 0)
	end
end
-- surf(x, y) -> map(x, y, out), out studs clear of it along its normal.
function H.on(surf)
	return function(x, y, out)
		local e = 0.01
		local n = (surf(x, y + e) - surf(x, y - e)):Cross(surf(x + e, y) - surf(x - e, y))
		if n.Z > 0 and surf(x, y).Z < 0 then n = -n end
		return surf(x, y) + n.Unit * out
	end
end

--[[ A section carried along points p with radii r. o: up (which way its 0 degrees faces: the front), wide / deep / box
(scale across, scale front to back, squareness; numbers or keys over t 0..1), folds (v = studs along), from / to (which
points), ball0 / ball1 (close that end in a ball, for a joint), col = fn(t) -> Color3. ]]
function H.sweep(p, r, n, o)
	o = o or {}
	local N, up, frames, len, rings = #p, o.up or V(0, 0, -1), {}, { 0 }, {}
	for i = 1, N do
		local d = (p[math.min(i + 1, N)] - p[math.max(i - 1, 1)]).Unit
		if math.abs(d:Dot(up)) > 0.98 then up = d:Cross(V(1, 0, 0)).Unit end
		frames[i] = CFrame.lookAt(p[i], p[i] + d, up)
		up = frames[i].UpVector
		if i > 1 then len[i] = len[i - 1] + (p[i] - p[i - 1]).Magnitude end
	end
	local function ring(i, along, k)
		local cf, t, pts = frames[i] * CF(0, 0, -along), (i - 1) / (N - 1), {}
		if r[i] * k < 1e-4 then table.insert(rings, { cf = cf, rx = 0, ry = 0, col = o.col and o.col(t) }) return end
		local w, d, b = keyed(o.wide, t, 1), keyed(o.deep, t, 1), keyed(o.box, t, 2)
		for j = 0, n - 1 do
			local a = j / n * TAU
			local q = r[i] * boxy(a, b)
			if o.folds then q += foldAt(o.folds, math.pi / 2 - a, len[i], r[i]) end
			pts[j + 1] = cf * V(math.cos(a) * q * w * k, math.sin(a) * q * d * k, 0)
		end
		table.insert(rings, { cf = cf, pts = pts, col = o.col and o.col(t) })
	end
	local i0, i1 = o.from or 1, o.to or N
	if o.ball0 then for j = 5, 1, -1 do local a = j / 5 * math.pi / 2 ring(i0, -math.sin(a) * r[i0], j == 5 and 0 or math.cos(a)) end end
	for i = i0, i1 do ring(i, 0, 1) end
	if o.ball1 then for j = 1, 5 do local a = j / 5 * math.pi / 2 ring(i1, math.sin(a) * r[i1], j == 5 and 0 or math.cos(a)) end end
	return Sculpt.shape():loft(rings, n), frames
end
--[[ A limb cut at its bend (at: which of ctrl's points is the elbow or knee) into groups up and down. Returns the lower
group, the line's points and its frames, so a hand can go on the end. ]]
function H.limb(group, add, up, down, parent, ctrl, at, n, o, opts)
	local m = o.steps or 10
	local p, r = H.line(ctrl, (#ctrl - 1) * m)
	local j = (at - 1) * m + 1
	local a, b = table.clone(o), table.clone(o)
	a.to, a.ball0, a.ball1 = j, o.ball0, true
	b.from, b.ball0 = j, true
	local top = group(up, CF(p[1]), parent)
	local s1 = H.sweep(p, r, n, a)
	add(top, s1, opts)
	local low = group(down, CF(p[j]), up)
	local s2, frames = H.sweep(p, r, n, b)
	add(low, s2, opts)
	return low, p, frames, top, r
end

--[[ A piece cut from flat stock: outline { {x, y}, ... } laid through map(x, y, out) -> point, from out = 0 to o.thick. Star-shaped
round o.centre (or its middle). o.step: steps along each edge; o.rings: from the middle out. Both faces and a real edge. ]]
function H.sheet(outline, map, o)
	local cx, cy, step, m = 0, 0, o.step or 3, o.rings or 3
	if o.centre then cx, cy = o.centre[1], o.centre[2] else for _, q in outline do cx += q[1] / #outline cy += q[2] / #outline end end
	local edge = {}
	for i, a in outline do
		local b = outline[i % #outline + 1]
		for k = 0, step - 1 do table.insert(edge, { a[1] + (b[1] - a[1]) * k / step, a[2] + (b[2] - a[2]) * k / step }) end
	end
	local s, n, T = Sculpt.shape(), #edge, o.thick
	local function put(x, y, out, f)
		table.insert(s.P, map(x, y, out))
		table.insert(s.core, map(cx + (x - cx) * f, cy + (y - cy) * f, T / 2))
		return #s.P
	end
	local rows = {}
	for _, side in { T, 0 } do
		local c = put(cx, cy, side, 1)
		local row = {}
		for k = 1, m do
			local f, ring = k / m, {}
			for i, q in edge do ring[i] = put(cx + (q[1] - cx) * f, cy + (q[2] - cy) * f, side, k == m and 0.9 or 1) end
			for i = 1, n do
				local i2 = i % n + 1
				if k == 1 then table.insert(s.T, { c, ring[i], ring[i2] })
				else table.insert(s.T, { row[i], ring[i], ring[i2] }) table.insert(s.T, { row[i], ring[i2], row[i2] }) end
			end
			row = ring
		end
		table.insert(rows, row)
	end
	local a, b = rows[1], rows[2]
	for i = 1, n do
		local i2 = i % n + 1
		table.insert(s.T, { a[i], b[i], b[i2] })
		table.insert(s.T, { a[i], b[i2], a[i2] })
	end
	return s
end

-- A drawn line laid on a surface: map as for sheet, pts { {x, y}, ... } run through straight, w wide, tapered unless even.
function H.stroke(map, pts, w, even, out)
	local p, r, all, long = {}, {}, 0, {}
	for i = 1, #pts - 1 do -- measured on the surface: x may be studs or degrees
		local a, b, L = pts[i], pts[i + 1], 0
		for k = 0, 3 do L += (map(H.mix(a[1], b[1], (k + 1) / 4), H.mix(a[2], b[2], (k + 1) / 4), 0) - map(H.mix(a[1], b[1], k / 4), H.mix(a[2], b[2], k / 4), 0)).Magnitude end
		long[i] = L
		all += L
	end
	local far = 0
	for i = 1, #pts - 1 do
		local a, b, L = pts[i], pts[i + 1], long[i]
		local n = math.max(1, math.ceil(L / 0.08))
		for k = i == 1 and 0 or 1, n do
			local t = (far + L * k / n) / all
			table.insert(p, map(H.mix(a[1], b[1], k / n), H.mix(a[2], b[2], k / n), out or 0.004))
			table.insert(r, w * (even and 1 or math.sin(math.pi * (0.06 + 0.88 * t))))
		end
		far += L
	end
	return Sculpt.shape():tube(p, r, 5)
end

--[[ A lock of hair through ctrl { x, y, z, half width }, a blade with a ridge along it: thick is the ridge's height as a share of
the width; from is the middle of the head, which the ridge faces away from. ]]
function H.lock(ctrl, thick, from, n)
	local p, w = H.line(ctrl, n or 9)
	local rings = {}
	-- one way across for the whole lock: taken at each point it turns over where a lock points straight away from the head
	local away = (p[#p // 2 + 1] - from).Unit + V(0, 0.8, 0)
	local across = (p[#p] - p[1]):Cross(away).Unit
	for i, q in p do
		local d = (p[math.min(i + 1, #p)] - p[math.max(i - 1, 1)]).Unit
		if w[i] < 1e-3 then rings[i] = { cf = CF(q), rx = 0, ry = 0 } continue end
		local side = (across - d * across:Dot(d)).Unit
		local out = side:Cross(d)
		rings[i] = { cf = CF(q), pts = { q + side * w[i], q + out * w[i] * thick, q - side * w[i], q - out * w[i] * thick * 0.45 } }
	end
	return Sculpt.shape():loft(rings, 4)
end

-- A shoe in its own frame (-Z the toe, sole at y = 0): sections { z, half width, height, sole's lift, squareness }.
function H.loaf(list, n, up)
	local rings, ctrl = {}, {}
	for i, q in list do ctrl[i] = { q[2], q[3], q[4] or 0, q[5] or 2.4 } end
	for i = 1, #list - 1 do
		for k = 0, i == #list - 1 and up or up - 1 do
			local u, c = k / up, {}
			for j = 1, 4 do c[j] = cat(ctrl[math.max(i - 1, 1)][j], ctrl[i][j], ctrl[i + 1][j], ctrl[math.min(i + 2, #list)][j], u) end
			local z, pts = list[i][1] + (list[i + 1][1] - list[i][1]) * u, {}
			for j = 0, n - 1 do
				local a = j / n * TAU
				local b = boxy(a, c[4])
				pts[j + 1] = V(math.cos(a) * b * c[1], c[3] + math.max(math.sin(a) * b, -0.02) * c[2], z)
			end
			table.insert(rings, { cf = CF(0, c[3] + c[2] * 0.3, z), pts = pts })
		end
	end
	return Sculpt.shape():loft(rings, n)
end

--[[ A hand in frame at: wrist at the origin, fingers along -Z, its back up +Y, the thumb on the side * +X side. o:
  size, length (of the fingers), spread (degrees between them)
  curl = { {a, b, c} x 4 } degrees each joint is bent, first finger first; thumb = { across, down, bend }
  skin, skinInk; glove = opts for a glove with its fingers cut off, or nil. ]]
function H.hand(add, g, at, side, o)
	local k = o.size or 1
	local skin, glove = o.skin, o.glove or o.skin
	local function P(x, y, z) return at * V(x * side * k, y * k, z * k) end
	-- the palm: narrow at the wrist, widest over the knuckles, thicker on the thumb's side
	local rings = {}
	for _, q in { { 0.05, 0.1, 0.082 }, { -0.03, 0.112, 0.088 }, { -0.1, 0.15, 0.098 }, { -0.2, 0.192, 0.098 }, { -0.3, 0.2, 0.088 }, { -0.365, 0.196, 0.07 }, { -0.39, 0.17, 0.045 } } do
		local pts = {}
		for j = 0, 13 do
			local a = j / 14 * TAU
			local b = boxy(a, 3)
			local x, y = math.cos(a) * b * q[2], math.sin(a) * b * q[3]
			if y < 0 then y *= 1 + 0.35 * math.max(0, x / q[2]) end -- the ball of the thumb
			pts[j + 1] = P(x, y, q[1])
		end
		table.insert(rings, { cf = CF(P(0, 0, q[1])), pts = pts })
	end
	add(g, Sculpt.shape():loft(rings, 14), glove)
	local long = { 0.92, 1.05, 0.97, 0.76 }
	local function digit(root, turn, bends, bones, w, cut)
		local cf, pts, rad = root * turn, {}, {}
		local function put(p, r) table.insert(pts, p) table.insert(rad, r * k) end
		put((cf * CF(0, 0, 0.05 * k)).Position, w)
		local cutAt
		for i, L in bones do
			cf *= A(-math.rad(bends[i]), 0, 0)
			local r = w * (1 - 0.1 * (i - 1))
			put((cf * CF(0, 0.004 * k, -L * 0.14 * k)).Position, r * 1.06) -- a knuckle
			put((cf * CF(0, 0, -L * 0.5 * k)).Position, r * 0.93)
			if i == 1 then cutAt = #pts end
			put((cf * CF(0, 0, -L * 0.86 * k)).Position, r * 0.99)
			cf *= CF(0, 0, -L * k)
		end
		local r = w * (1 - 0.1 * (#bones - 1))
		put(cf.Position, r * 0.9)
		put((cf * CF(0, -0.004 * k, -0.026 * k)).Position, r * 0.62)
		put((cf * CF(0, -0.004 * k, -0.036 * k)).Position, 0)
		add(g, H.sweep(pts, rad, 8, { up = root.UpVector, box = 2.7 }), skin)
		if o.glove and cut then -- the glove's cut finger, standing a little clear of his own
			local q, s = {}, {}
			for i = 1, cutAt do q[i], s[i] = pts[i], rad[i] + 0.012 * k end
			table.insert(q, pts[cutAt] + (pts[cutAt + 1] - pts[cutAt]) * 0.25)
			table.insert(s, rad[cutAt] + 0.018 * k)
			add(g, H.sweep(q, s, 8, { up = root.UpVector, box = 2.7 }), o.gloveFinger or glove)
		end
	end
	for f = 1, 4 do
		local x = 0.148 - (f - 1) * 0.099
		local L = long[f] * (o.length or 1)
		local root = at * CF(x * side * k, 0.012 * k, (-0.365 + math.abs(f - 2.2) * 0.018) * k)
		digit(root, A(0, -math.rad((2.4 - f) * (o.spread or 5)) * side, 0), o.curl[f], { 0.17 * L, 0.125 * L, 0.095 * L }, f == 4 and 0.047 or 0.053, true)
	end
	local th = o.thumb or { 40, 25, 25 }
	digit(at * CF(0.13 * side * k, -0.035 * k, -0.1 * k), A(-math.rad(th[2]), -math.rad(th[1]) * side, 0), { 0, th[3], th[3] * 0.8 }, { 0.15, 0.12, 0.09 }, 0.06, true)
end

-- The outside of a sweep (same p, r, frames and o as it was made with): map(degrees from the front, t, out), for drawing on.
function H.skinOf(p, r, frames, o)
	local N, len = #p, { 0 }
	for i = 2, N do len[i] = len[i - 1] + (p[i] - p[i - 1]).Magnitude end
	return function(deg, t, out)
		local f = math.clamp(t, 0, 1) * (N - 1) + 1
		local i = math.min(math.floor(f), N - 1)
		local a = math.pi / 2 - math.rad(deg)
		local function ring(j)
			local u = (j - 1) / (N - 1)
			local q = r[j] * boxy(a, keyed(o.box, u, 2))
			if o.folds then q += foldAt(o.folds, math.pi / 2 - a, len[j], r[j]) end
			return frames[j] * V(math.cos(a) * (q * keyed(o.wide, u, 1) + out), math.sin(a) * (q * keyed(o.deep, u, 1) + out), 0)
		end
		return ring(i):Lerp(ring(i + 1), f - i)
	end
end

------------------------------------------------------------------ movement
function H.ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end -- fast in, soft landing
function H.smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
function H.mix(a, b, k) return a + (b - a) * k end
-- A damped spring per key, kept on the rig r, sub-stepped so a slow frame can't blow it up. Low c overshoots: follow-through.
function H.spring(r, key, target, dt, k, c)
	local st = r.springs[key]
	if not st then st = { x = target, v = target * 0 } r.springs[key] = st end
	local n = math.ceil(dt * 200)
	local h = dt / n
	for _ = 1, n do
		st.v += (k * (target - st.x) - c * st.v) * h
		st.x += st.v * h
	end
	return st.x
end

--[[ A move: { { time, { name = value, ... } }, ... } in seconds. Returns every named value at k, eased between its own keys (a
name may skip keys), and whether the move is over. Values are numbers, Vector3s or CFrames. ]]
function H.move(keys, k)
	local out, names = {}, {}
	for _, q in ipairs(keys) do for n in q[2] do names[n] = true end end
	for n in names do
		local a, b
		for _, q in ipairs(keys) do
			if q[2][n] ~= nil then
				if q[1] <= k then a = q elseif not b then b = q end
			end
		end
		if not a then out[n] = b[2][n]
		elseif not b then out[n] = a[2][n]
		else
			local u, x, y = H.smooth((k - a[1]) / (b[1] - a[1])), a[2][n], b[2][n]
			out[n] = type(x) == "number" and x + (y - x) * u or x:Lerp(y, u)
		end
	end
	return out, k >= keys[#keys][1]
end

local function facing(dir, pole) -- a frame down a bone with its bend to one side
	local x = dir:Cross(pole).Unit
	return CFrame.fromMatrix(Vector3.zero, x, dir, x:Cross(dir))
end
--[[ Two bones from root to target: upper and lower are the bones as built (rest vectors), restPole the side they bend to
there, pole the side to bend to now. Returns both bones' turns from rest, in the space the vectors are in. ]]
function H.reach(root, upper, lower, target, pole, restPole)
	local a, b, d = upper.Magnitude, lower.Magnitude, target - root
	local D, dir = math.clamp(d.Magnitude, math.abs(a - b) + 0.05, a + b - 0.004), d.Unit
	local side = pole - dir * pole:Dot(dir)
	side = side.Magnitude > 1e-3 and side.Unit or dir:Cross(V(1, 0, 0)).Unit
	local ca = math.clamp((a * a + D * D - b * b) / (2 * a * D), -1, 1)
	local mid = dir * (ca * a) + side * (math.sqrt(1 - ca * ca) * a)
	return facing(mid.Unit, side) * facing(upper.Unit, restPole):Inverse(), facing((dir * D - mid).Unit, side) * facing(lower.Unit, restPole):Inverse()
end

-- The rig's joints by name (r.J[name].at = where it was built), once.
function H.joints(r)
	if not r.J then
		r.J = {}
		for _, j in r.order do r.J[j.name] = j end
	end
	return r.J
end

--[[ WALK. Works out where both feet are, from how the root really moved. m, how this person walks:
  walk, run          studs a second at which they are properly walking, properly running
  stride             { walking, running }: studs covered by a left and a right step together
  lift, bob, sway, twist   { walking, running }
  stance / track     where the feet go standing / moving: { L = { x, z, yaw }, R = ... }
  slack, step        how far a standing foot may be from its place before it steps, and how long that step takes
A foot on the floor is held in the world until it is picked up again. Returns r.walk: go and run (0 to 1), feet, phase,
turn (radians a second), acc (studs/s², its own space), landT (when it last appeared somewhere new). ]]
function H.walk(r, dt, t, m)
	local root, s = r.root.CFrame, r.scale or 1
	local here, look = root.Position, root.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	local turnCF = A(0, yaw, 0)
	local w = r.walk
	local function home(L, go)
		local a, b = m.stance[L], m.track[L]
		return V(H.mix(a[1], b[1], go), 0, H.mix(a[2], b[2], go)), H.mix(a[3], b[3], go)
	end
	local function plant(f, L, go)
		local h, y = home(L, go)
		f.pos, f.yaw, f.up, f.h, f.pitch, f.t0 = here + turnCF * (h * s), yaw + y, false, 0, 0, nil
	end
	if not w then
		w = { here = here, yaw = yaw, vel = Vector3.zero, acc = Vector3.zero, turn = 0, phase = 0, go = 0, run = 0, feet = { L = {}, R = {} }, landT = -10 }
		for L, f in w.feet do plant(f, L, 0) end
		r.walk = w
	end
	local moved = (here - w.here) * V(1, 0, 1)
	local jump = moved.Magnitude > math.max(3, 60 * dt) * s
	w.here = here
	local vel = jump and Vector3.zero or moved / dt / s
	local before = w.vel
	w.vel += (vel - w.vel) * math.min(1, dt * 11)
	w.acc += (turnCF:VectorToObjectSpace(w.vel - before) / dt - w.acc) * math.min(1, dt * 7)
	local dy = (yaw - w.yaw + math.pi) % TAU - math.pi
	w.yaw = yaw
	w.turn += ((jump and 0 or dy / dt) - w.turn) * math.min(1, dt * 9)
	local speed = w.vel.Magnitude
	if jump then w.landT, w.vel, w.acc, w.go, w.run = t, Vector3.zero, Vector3.zero, 0, 0 end
	w.moving = speed > (w.moving and 0.7 or 1.2)
	w.go += ((w.moving and H.smooth(speed / m.walk) or 0) - w.go) * math.min(1, dt * 10)
	w.run += (H.smooth((speed - m.walk) / (m.run - m.walk)) - w.run) * math.min(1, dt * 9)
	local function pick(q) return H.mix(q[1], q[2], w.run) end
	local stride = pick(m.stride) * math.clamp(speed / m.walk, 0.45, 1)
	local duty = H.mix(0.62, 0.36, w.run)
	if w.moving then w.phase = (w.phase + speed * dt / stride) % 1 end
	w.duty = duty
	local ahead = speed > 0.01 and w.vel.Unit or Vector3.zero
	for L, f in w.feet do
		local h, y = home(L, w.go)
		local want = here + turnCF * (h * s)
		if jump or (f.pos - want).Magnitude > (stride * 0.6 + 1.4) * s then plant(f, L, w.go) end
		if w.moving then
			local k = (w.phase + (L == "L" and 0.5 or 0)) % 1
			f.t0 = nil
			if k < duty then
				f.up, f.h = false, 0
				local q = k / duty
				f.pitch = q < 0.16 and 0.32 * (1 - q / 0.16) * (1 - w.run) or q > 0.58 and -H.mix(0.62, 0.8, w.run) * ((q - 0.58) / 0.42) ^ 1.4 or 0
			else
				if not f.up then f.up, f.from, f.fromYaw = true, f.pos, f.yaw end
				local p = (k - duty) / (1 - duty)
				local e = H.smooth(p)
				local land = want + (w.vel * ((1 - k) * stride / math.max(speed, 0.1)) + ahead * (stride * duty * 0.5)) * s
				f.pos = f.from:Lerp(land, e)
				f.yaw = f.fromYaw + (((yaw + y - f.fromYaw) + math.pi) % TAU - math.pi) * e
				f.h = pick(m.lift) * math.sin(math.pi * p ^ 0.85)
				f.pitch = p < 0.6 and H.mix(-0.62, 0.1, p / 0.6) - 0.7 * w.run * math.sin(math.pi * p / 0.6) or H.mix(0.1, 0.32 * (1 - w.run), (p - 0.6) / 0.4)
			end
		else
			local other = w.feet[L == "L" and "R" or "L"]
			if f.up and not f.t0 then f.t0, f.from, f.fromYaw, f.h0, f.p0 = t, f.pos, f.yaw, f.h, f.pitch end -- stopped in mid-stride: finish the step
			local off = math.abs((yaw + y - f.yaw + math.pi) % TAU - math.pi)
			if not f.up and not other.up and ((f.pos - want).Magnitude > m.slack * s or off > 0.45) then
				f.up, f.t0, f.from, f.fromYaw, f.h0, f.p0 = true, t, f.pos, f.yaw, 0, 0
			end
			if f.up then
				local p = math.clamp((t - f.t0) / m.step, 0, 1)
				local e = H.smooth(p)
				f.pos = f.from:Lerp(want, e)
				f.yaw = f.fromYaw + (((yaw + y - f.fromYaw) + math.pi) % TAU - math.pi) * e
				f.h = f.h0 * (1 - e) + m.lift[1] * 0.55 * math.sin(math.pi * p)
				f.pitch = f.p0 * (1 - e) - 0.25 * math.sin(math.pi * math.min(1, p * 1.4))
				if p >= 1 then f.up, f.t0, f.h, f.pitch = false, nil, 0, 0 end
			else
				f.pitch *= math.max(0, 1 - dt * 14)
			end
		end
		local at = root:PointToObjectSpace(f.pos) / s
		f.at = V(at.X, f.h, at.Z)
		f.turn = f.yaw - yaw
	end
	-- the body over the feet: up over each planted foot walking, down onto it running
	local a = (w.phase - duty / 2) * TAU
	w.swing = math.cos(w.phase * TAU) * w.go -- + the right foot is out in front
	w.sway = pick(m.sway) * math.cos(a) * w.go
	w.bob = m.bob[1] * math.cos(2 * a) * w.go * (1 - w.run) - m.bob[2] * math.cos(2 * a) * w.run
	w.twist = pick(m.twist) * w.swing
	return w
end

--[[ Puts the legs onto the feet. body and P.hips must already be set. ankle: height of the ankle over the sole; ball: how far
in front of it the foot rolls. feet[L] = { at, turn, pitch }. knees: which way they point, as a turn from the front. ]]
function H.legs(r, P, body, feet, ankle, ball, knees)
	local J = H.joints(r)
	local hipsCF = body * CF(J.hips.at) * (P.hips or I) * CF(-J.hips.at)
	for _, L in { "L", "R" } do
		local f = feet[L]
		local hip, knee, foot = J["leg" .. L].at, J["shin" .. L].at, J["foot" .. L].at
		local flat = A(0, f.turn, 0)
		local pivot = V(0, 0, f.pitch < 0 and -ball or 0.25) -- rolls over its ball, rocks on its heel
		local target = f.at + flat * (pivot + A(f.pitch, 0, 0) * (V(0, ankle, 0) - pivot))
		local pole = A(0, f.turn * 0.6 + (knees and knees[L] or 0), 0) * V(0, 0.15, -1)
		local r1, r2 = H.reach(hipsCF * hip, knee - hip, foot - knee, target, pole, V(0, 0, -1))
		P["leg" .. L] = hipsCF.Rotation:Inverse() * r1
		P["shin" .. L] = r1:Inverse() * r2
		P["foot" .. L] = r2:Inverse() * flat * A(f.pitch, 0, 0)
	end
end

--[[ One arm. To reach: at = where the wrist goes, elbow = which way the elbow points, both seen from the chest as built; turn =
how the hand is turned from rest (nil: it follows the forearm). Returns three turns seen from the chest: arm, forearm, hand. ]]
function H.arm(r, L, at, elbow, turn)
	local J = H.joints(r)
	local sh, el, wr = J["arm" .. L].at, J["fore" .. L].at, J["hand" .. L].at
	local line = (wr - sh).Unit
	local bend = el - sh
	local r1, r2 = H.reach(sh, el - sh, wr - el, at, elbow, (bend - line * bend:Dot(line)).Unit)
	return r1, r2, turn or r2
end
function H.setArm(P, L, r1, r2, r3)
	P["arm" .. L], P["fore" .. L], P["hand" .. L] = r1, r1:Inverse() * r2, r2:Inverse() * r3
end

--[[ Where to look, a head's turn from the chest: { yaw, pitch }. People don't pan: they hold, then flick to the next thing.
who: a point in the world worth looking at, or nil. ]]
function H.glance(r, dt, t, who, wide)
	local g = r.glance
	if not g then g = { next = 0, x = 0, y = 0 } r.glance = g end
	if who then
		local q = r.root.CFrame:PointToObjectSpace(who) / (r.scale or 1)
		g.x = math.clamp(math.atan2(-q.X, -q.Z), -1.15, 1.15)
		g.y = math.clamp(math.atan2(q.Y - 6.4, math.sqrt(q.X * q.X + q.Z * q.Z)), -0.45, 0.4)
		if math.abs(math.atan2(-q.X, -q.Z)) > 2.2 then g.x = 0 end -- behind: don't crane
	elseif t > g.next then
		g.next = t + 1.6 + math.random() * 3.2
		local rest = math.random() < 0.4
		g.x, g.y = rest and 0 or (math.random() * 2 - 1) * wide, rest and 0 or (math.random() - 0.6) * 0.16
	end
	return H.spring(r, "gx", g.x, dt, 130, 17), H.spring(r, "gy", g.y, dt, 130, 17)
end

return H
