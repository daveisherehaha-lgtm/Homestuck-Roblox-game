# The toolkit

These helpers sit on top of `Sculpt`. They are **local functions inside files**, not a library you can require:

- the creature tools are in `src/client/Underlings.luau` (snapshot in `code/client/`), and `Underlings` hands them to other files in a table (`T`);
- the box, disc and cloth sheet are in `src/client/Robots.luau`, handed on the same way;
- people's tools are a real module, `src/client/Human.luau`: `local H = require(script.Parent.Human)`.

Everything below is copied from the source. Short names: `V` = `Vector3.new`, `CF` = `CFrame.new`, `A` = `CFrame.Angles`, `TAU` = two pi, `rgb(hex)` = `Color3.fromHex`.

## The two you write in every `parts` function

```lua
local groups = {}
local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
```

A **group** is everything that moves together: one body mesh and one ink mesh on one joint. `joint` is a CFrame at the pivot, in the same space as the shapes; `parent` is the *name* of the group it rides on (nil = the whole body).

And the two sets of options that nearly every black-shelled character uses:

```lua
local shell = { color = BLACK, ink = 0.05 }                    -- BLACK is 0B0B0D, WHITE is FFFFFF
local chalk = { color = WHITE, ink = 0, facing = PAPER }       -- a drawn mark: PAPER is V(0, 0.8, -0.6)
```

`SHADE = V(0, -1, 0)` is `PAPER`'s opposite, for dark flat things that must never catch the light (eye holes, wings).

## Numbers and curves

```lua
local function stripes(n, a, b, every)
	local t = {}
	for i = 1, n do t[i] = (math.floor((i - 1) / (every or 2)) % 2 == 0) and a or b end
	return t
end
local function curve(n, fn)
	local p, r = {}, {}
	for i = 0, n do p[i + 1], r[i + 1] = fn(i / n) end
	return p, r
end
-- A smooth curve through control points { x, y, z, radius } (Catmull-Rom), as n + 1 points and radii for a tube.
local function spline(ctrl, n)
	return curve(n, function(t)
		local f = t * (#ctrl - 1)
		local i = math.min(math.floor(f), #ctrl - 2)
		local u, q = f - i, {}
		local a, b, c, d = ctrl[math.max(i, 1)], ctrl[i + 1], ctrl[i + 2], ctrl[math.min(i + 3, #ctrl)]
		for k = 1, 4 do
			q[k] = 0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u ^ 2 + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u ^ 3)
		end
		return V(q[1], q[2], q[3]), math.max(q[4], 0)
	end)
end
-- Straight-line lookup in { { at, value }, ... }, sorted by at.
local function lerpKeys(keys, x)
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if x <= b[1] then return a[2] + (b[2] - a[2]) * math.max(0, x - a[1]) / (b[1] - a[1]) end
	end
	return keys[#keys][2]
end
-- Radius scale that squares a circle off: k = 2 is round, higher is boxier.
local function boxy(a, k) return (math.abs(math.cos(a)) ^ k + math.abs(math.sin(a)) ^ k) ^ (-1 / k) end
```

- **`stripes(n, a, b, every)`**: a list of colours for a tube, changing every so many segments (2 if you don't say).
- **`curve(n, fn)`**: `fn(t)` returns a point and a radius for t from 0 to 1; gives back `n + 1` points and radii.
- **`spline(ctrl, n)`**: the workhorse. Control points are `{ x, y, z, radius }`, and the curve goes *through* every one. Four to six points make a limb. Give the elbow a slightly bigger radius than the forearm and the limb stops being a noodle.
- **`lerpKeys(keys, x)`**: straight-line lookup in `{ { at, value }, ... }`, sorted by `at`. For a profile, a hem, a reach.
- **`boxy(a, k)`**: how far to push a circle towards a square at angle `a`. `k = 2` is round. Coats are 2.6 to 2.8.

## Bodies

```lua
-- A lathe: rings round the Y axis (at depth z) from a profile { {y, radius}, ... }, depth = radius * squash.
local function lathe(profile, squash, n, z, k)
	local rings = {}
	for _, h in profile do
		table.insert(rings, { cf = CF(0, h[1], z or 0) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2] * squash, prof = k and function(a) return boxy(a, k) end or nil })
	end
	return Sculpt.shape():loft(rings, n)
end
-- Where a round lathe's front surface is at (x, y), before its depth offset: for sitting a face on it.
local function frontZ(profile, squash, x, y)
	return -squash * math.sqrt(math.max(0, lerpKeys(profile, y) ^ 2 - x * x))
end
```

**`lathe(profile, squash, n, z, k)`** is a body of revolution from `{ { y, radius }, ... }`. Depth is radius × `squash`. `z` moves it forward or back. `k` squares its section off.

How to write a profile that looks like something:
- Start and end with radius 0, so it closes: `{ 1.95, 0 }, { 1.97, 1.12 }, { 2.05, 1.24 }`. The jump from 0 to 1.12 within 0.02 is a **flat hem**. Spread it out and you get a round bottom, which reads as a bean.
- Put rings close together where the surface turns a corner, far apart where it runs straight.
- Two masses are two lathes. Never run a head and a coat in one profile.

**`frontZ(profile, squash, x, y)`** is how far forward a *round* lathe's surface is at (x, y), before its own `z`. For anything boxy use `skin`.

```lua
-- A lathe profile run through a smooth curve, m steps to each stretch of it (its two closing points stay as they are).
local function smooth(profile, m)
	local ctrl = {}
	for i = 2, #profile - 1 do ctrl[i - 1] = { profile[i][1], 0, 0, profile[i][2] } end
	local p, r = spline(ctrl, (#ctrl - 1) * m)
	local out = { profile[1] }
	for i = 1, #p do table.insert(out, { p[i].X, r[i] }) end
	table.insert(out, profile[#profile])
	return out
end
```

**`smooth(profile, m)`** runs a profile through a curve, `m` steps to each stretch. Good for soft things (a hat's crown, a belly). Don't use it on a profile with a hem, or the hem goes round.

## Putting things on a surface

```lua
local function skin(prof, d, k, z)
	return function(x, y)
		local R = lerpKeys(prof, y)
		local u = math.min(math.abs(x) / R, 0.999)
		return V(x, y, (z or 0) - d * R * (1 - u ^ k) ^ (1 / k))
	end
end
local function outward(surf, x, y)
	local e = 0.01
	return (surf(x, y + e) - surf(x, y - e)):Cross(surf(x + e, y) - surf(x - e, y)).Unit
end
```

**`skin(prof, d, k, z)`** returns `surf(x, y)`: the point on the front of a lathe there. Give it the same profile, squash, `k` and `z` as the lathe. **`outward(surf, x, y)`** is the direction straight out of it. Everything below is laid through a `surf`, which is why clothes follow the body without sinking in.

```lua
local function slab(add, g, surf, pts, thick, opts, lines, centre, lw)
	local n = #pts
	local cx, cy = 0, 0
	if centre then cx, cy = centre[1], centre[2] else for _, q in pts do cx += q[1] / n cy += q[2] / n end end
	local base, top = {}, {}
	for i, q in pts do
		local p, o = surf(q[1], q[2]), outward(surf, q[1], q[2])
		base[i], top[i] = p - o * 0.02, p + o * thick
	end
	local c, o = surf(cx, cy), outward(surf, cx, cy)
	add(g, Sculpt.shape():loft({ { cf = CF(c - o * 0.02), pts = base }, { cf = CF(c + o * thick), pts = top } }, n), opts)
	for _, run in lines or {} do
		local path, i = {}, run[1]
		repeat
			local a, b = top[(i - 1) % n + 1], top[i % n + 1]
			for k = 0, 3 do table.insert(path, a:Lerp(b, k / 4)) end
			i += 1
		until (i - 1) % n == (run[2] - 1) % n
		table.insert(path, top[(run[2] - 1) % n + 1])
		local r = {}
		for k = 1, #path do r[k] = (lw or 0.024) * math.sin(math.pi * (0.03 + 0.94 * (k - 1) / (#path - 1))) end
		add(g, Sculpt.shape():tube(path, r, 6), { color = WHITE, ink = 0, facing = PAPER })
	end
end
```

**`slab(add, g, surf, pts, thick, opts, lines, centre, lw)`** is clothing in relief. The outline `pts` is `{ { x, y }, ... }`.
- The outline has to be **star-shaped round `centre`**: from there you can see every corner. If not, pick another centre or cut the shape in two. A concave lapel with its centre in the wrong place folds over itself.
- `lines = { { 1, 5 } }` runs the comic's white line along the top edge from corner 1 to corner 5. Use it only where the panel draws the line.
- Pass `addH` (below) in place of `add` for things on a tilted head.
- Thickness: 0.04 to 0.08 studs on a ten-stud character.

```lua
--[[ plate(): slab() for anything big enough to feel the body's curve: the outline is run in close steps and the face laid
down in rings, so a coat front bends round her instead of cutting through. seam(): a line of one width laid on a surface. ]]
local function plate(add, g, surf, pts, thick, opts, centre)
	local c, edge = centre, {}
	for i, a in pts do
		local b = pts[i % #pts + 1]
		for k = 0, 4 do table.insert(edge, { a[1] + (b[1] - a[1]) * k / 5, a[2] + (b[2] - a[2]) * k / 5 }) end
	end
	local at, o = surf(c[1], c[2]), outward(surf, c[1], c[2])
	local core = CF(at - o * 0.5)
	local rings = { { cf = CF(at + o * thick), rx = 0, ry = 0 } }
	for k = 1, 6 do
		local f, ring = math.min(k, 5) / 5, {}
		for i, q in edge do
			local x, y = c[1] + (q[1] - c[1]) * f, c[2] + (q[2] - c[2]) * f
			ring[i] = surf(x, y) + outward(surf, x, y) * (k == 6 and -0.03 or thick)
		end
		rings[k + 1] = { cf = core, pts = ring }
	end
	add(g, Sculpt.shape():loft(rings, #edge), opts)
end
local function seam(add, g, surf, pts, out, w, opts)
	local p, r = {}, {}
	for i = 1, #pts - 1 do
		local n = math.max(2, math.ceil((V(pts[i + 1][1], pts[i + 1][2]) - V(pts[i][1], pts[i][2])).Magnitude / 0.08))
		for k = 0, i == #pts - 1 and n or n - 1 do
			local x, y = pts[i][1] + (pts[i + 1][1] - pts[i][1]) * k / n, pts[i][2] + (pts[i + 1][2] - pts[i][2]) * k / n
			table.insert(p, surf(x, y) + outward(surf, x, y) * out)
			table.insert(r, w)
		end
	end
	add(g, Sculpt.shape():tube(p, r, 6), opts)
end
```

**`plate(add, g, surf, pts, thick, opts, centre)`** is `slab` for anything wide enough to feel the body's curve (a coat front, a shirt panel). A slab goes straight from edge to edge and would cut through the chest. `centre` is required. It costs about 60 triangles for each corner, so don't use it for buttons.

**`seam(add, g, surf, pts, out, w, opts)`** is a line of one width on a surface.

```lua
-- A line of chalk on a lathe's front: surf(x, y) a point on it; pts { {x, y}, ... } run through straight, tapered at both ends.
local function chalkLine(add, g, surf, pts, w)
	local p, r = curve(4 * #pts, function(t)
		local f = 1 + t * (#pts - 1)
		local i = math.min(math.floor(f), #pts - 1)
		local a, b, u = pts[i], pts[i + 1], f - math.min(math.floor(f), #pts - 1)
		return surf(a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u), w * math.sin(math.pi * (0.06 + 0.88 * t))
	end)
	add(g, Sculpt.shape():tube(p, r, 6), { color = WHITE, ink = 0, facing = PAPER })
end
```

**`chalkLine(add, g, surf, pts, w)`** is a white line that tapers at both ends, like the comic's: coat fronts, creases.

```lua
-- A flat oval lying on a surface: surf(p, q, out) is the point p across and q up from its middle, out studs clear.
local function decal(surf, rp, rq, out)
	local core = CF(surf(0, 0, -0.3))
	local rings = { { cf = CF(surf(0, 0, out)), rx = 0, ry = 0 } }
	for k = 1, 3 do
		local pts = {}
		for j = 0, 19 do local a = j / 20 * TAU pts[j + 1] = surf(math.cos(a) * rp * k / 3, math.sin(a) * rq * k / 3, out) end
		rings[k + 1] = { cf = core, pts = pts }
	end
	return Sculpt.shape():loft(rings, 20)
end
```

**`decal(surf, rp, rq, out)`** lays a flat oval on a face. Its `surf` is different from the others: `surf(p, q, out)`, measured from the oval's own middle.

## Limbs

```lua
--[[ One link of a chain cut from a long tube (points p, radii r), covering rings j0 to j1. An end with a joint (ball0,
ball1) closes in a ball round it, so neighbouring links bend without a gap. grow: how far clear (clothes over a body). ]]
local function link(p, r, j0, j1, ball0, ball1, n, grow, cols)
	local pts, rad, col = {}, {}, {}
	local function put(q, w, i) table.insert(pts, q) table.insert(rad, w) table.insert(col, cols and cols[i] or false) end
	local function ball(j, dir)
		local R, at, list = r[j] + grow, p[j], {}
		local d = (p[j + dir] - at).Unit
		for i = 1, 6 do local a = i / 6 * math.pi / 2 list[i] = { at + d * math.sin(a) * R, math.cos(a) * R } end
		list[6][2] = 0
		return list
	end
	if ball0 then local b = ball(j0, -1) for i = 6, 1, -1 do put(b[i][1], b[i][2], math.max(j0 - i, 1)) end end
	for i = j0, j1 do put(p[i], r[i] > 0 and r[i] + grow or 0, i) end
	if ball1 then for i, b in ball(j1, 1) do put(b[1], b[2], math.min(j1 + i - 1, #p)) end end
	return Sculpt.shape():tube(pts, rad, n, 1, cols and col)
end
```

```lua
--[[ A limb, Jack's way: a smooth tube through ctrl cut at the middle into an upper and a lower half that bend on a ball.
Names the halves up/down, the lower riding on the upper. Returns the points, so a hand or a shoe can hang off the end. ]]
local function limb(group, add, up, down, parent, ctrl, opts)
	local p, r = spline(ctrl, 40)
	add(group(up, CF(p[1]), parent), link(p, r, 1, 21, false, true, 14, 0), opts)
	local low = group(down, CF(p[21]), up)
	add(low, link(p, r, 21, 41, true, false, 14, 0), opts)
	return low, p
end
```

**`limb(group, add, up, down, parent, ctrl, opts)`** makes one smooth tube through `ctrl` and cuts it in the middle into two groups that bend on a ball. It returns the lower group and the 41 points; the joint is at point 21.

Why one tube and a cut, and not two tubes: the two halves agree exactly in the rest pose, so there is no step at the elbow. The balls close the gap when it bends.

To hang a hand on the end, take a direction from the last points and build a frame:

```lua
local foreR, p = limb(group, add, "armR", "foreR", "torso", ctrl, shell)
local w = p[41]
local cf = CFrame.lookAt(w, w + (w - p[36]).Unit, V(0, 0, -1))
```

**`link(p, r, j0, j1, ball0, ball1, n, grow, cols)`** is the piece underneath: rings `j0` to `j1` of a long tube, with a ball on either end. Use it for more than two links (tentacles, a whip, a neck) or for clothes over a limb (`grow` = how far clear of it).

```lua
-- A thin sheet, a wing: at(t) gives its front edge and its trailing edge, t from 0 at the body to 1 at the tip.
local function sail(n, at, thick)
	local rings = {}
	for i = 0, n do
		local a, b = at(i / n)
		local before, after = at(math.max(i - 1, 0) / n), at(math.min(i + 1, n) / n)
		local N = (b - a):Cross(after - before).Unit * thick
		local function q(k, w) return a:Lerp(b, k) + N * w end
		rings[i + 1] = { cf = CF((a + b) / 2), pts = { a, q(0.3, 1), q(0.7, 0.6), b, q(0.7, -0.6), q(0.3, -1) } }
	end
	return Sculpt.shape():loft(rings, 6)
end
local function tubeOf(ctrl, n, sides, flat) -- a limb straight from control points
	local p, r = spline(ctrl, n)
	return Sculpt.shape():tube(p, r, sides, flat)
end
```

**`tubeOf(ctrl, n, sides, flat)`** is a spline tube in one call. **`sail(n, at, thick)`** is a thin sheet between a front and a trailing edge: Jack's feathers.

```lua
-- A frame at p for something held: -Z along dir, +X back towards the wrist.
local function held(p, dir, wrist)
	local z = -dir.Unit
	local x = wrist - p
	x = (x - z * x:Dot(z)).Unit
	return CFrame.fromMatrix(p, x, z:Cross(x), z)
end
```

**`held(p, dir, wrist)`** is a frame for something in a hand: -Z along the thing, +X back towards the wrist.

## Cloth

```lua
--[[ Cloth lying on a body made by lathe(profile, squash, _, zAt, k), with a hem cut in points. hem: { { degrees from the
front, share of long }, ... }. Built as a plain tube, then wrapped onto the body, out studs clear of it. ]]
local function drape(profile, squash, zAt, k, hem, top, long, out, n, rows)
	local rings = {}
	for i = 0, rows do rings[i + 1] = { cf = CF(0, top - long * i / rows, 0) * A(math.pi / 2, 0, 0), rx = 1, ry = 1 } end
	return Sculpt.shape():loft(rings, n):warp(function(p)
		if p.X * p.X + p.Z * p.Z < 0.01 then return V(0, p.Y, zAt(p.Y)) end -- the cap centres, inside the body
		local a = math.atan2(p.Z, p.X)
		local y = top - (top - p.Y) * lerpKeys(hem, math.deg(math.acos(math.clamp(-math.sin(a), -1, 1))))
		local r = (lerpKeys(profile, y) + out) * boxy(a, k)
		return V(math.cos(a) * r, y, math.sin(a) * r * squash + zAt(y))
	end)
end
```

**`drape(profile, squash, zAt, k, hem, top, long, out, n, rows)`** hangs cloth on a lathe. `zAt` is a **function** of y (for a body that leans). `hem` is `{ { degrees from the front, share of long }, ... }` from 0 to 180, the same on both sides. `out` is how far clear of the body it stands. Uneven hem numbers make rags; even ones make a jester's collar.

A cloth with a real inside (a cloak, a skirt you can see into) comes from `Robots.luau`:

```lua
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
```

**`sheet(nu, nv, at, about, thick, outside, inside)`**: `at(u, v)` is the middle of the cloth, `about(p)` a point on its inner side. `outside` and `inside` are two colours. The edges are shared, so the ink line runs round the rim.

And from `Exiles.luau`, for cloth wound round a body whose front and back differ:

```lua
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
```

**`wound(keys, k)`** takes `{ y, half width, front z, back z }` and returns `at(degrees, y, out)` and `tube(low, high, out, rows, col)`. The two hems can be numbers or functions of the angle.

## Hard things

```lua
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
```

**`box(cf, w, h, d, r, top)`** is a box with rounded edges, *centred* on `cf`. **`disc(cf, r, z0, z1, n, r1)`** is a flat cylinder out along `cf`'s -Z, from `z0` to `z1`. Use `disc` for camera lenses, bolts, badges. It has a proper inside, so it doesn't have a thin blob's problem. Metal looks right with `crease = 38, soft = 0.12`.

```lua
-- A closed ring of tube round cf's Z axis, R across to the middle of the tube, r thick; cols alternate along it.
local function hoop(cf, R, r, m, cols)
	local p, w, c = {}, {}, {}
	for i = 0, m + 1 do -- one past the start, so its two ends sit inside each other
		local a = math.pi / 2 + i / m * TAU
		p[i + 1], w[i + 1], c[i + 1] = cf * V(math.cos(a) * R, math.sin(a) * R, 0), r, cols and cols[math.floor(i / 2) % #cols + 1] or false
	end
	return Sculpt.shape():tube(p, w, 12, 1, cols and c)
end
```

**`hoop(cf, R, r, m, cols)`** is a ring of tube round `cf`'s Z axis.

## Hats

```lua
local function hring(pv, y, rx, rz, prof) return { cf = pv * CF(0, y, 0) * A(math.pi / 2, 0, 0), rx = rx, ry = rz, prof = prof } end
local function hatLine(add, g, pv, y, rx, rz, w) -- the white line round a hat band, open at the back
	local p, r = curve(40, function(t)
		local a = math.rad(-165 + 330 * t)
		return pv * V(math.sin(a) * rx, y, -math.cos(a) * rz), w * math.sin(math.pi * (0.02 + 0.96 * t))
	end)
	add(g, Sculpt.shape():tube(p, r, 6), { color = WHITE, ink = 0, facing = PAPER })
end
```

**`hring(pv, y, rx, rz, prof)`** is one flat ring at height y in the hat's own frame `pv`. A brim is five rings: inner, outer, outer edge, outer, inner. A crown is seven, narrowing to a tip. Then warp it in `pv`'s space. `04-example-suited-droog.md` takes one apart.

**There is no hat function, and there must not be one.** There was, and it made the same hat four times.

## Faces

```lua
-- A slanted leaf of an eye laid on a face: from x0 (nose) to x1, y0 to y1, tall high; s = which side.
local function eye(face, s, x0, x1, y0, y1, tall, deep)
	local rings = {}
	for i = 0, 16 do
		local t = i / 16
		local x, mid = s * (x0 + (x1 - x0) * t), y0 + (y1 - y0) * t
		local h = tall * math.sin(math.pi * t ^ 1.35)
		local lo, hi = face(x, mid - h * 1.15), face(x, mid + h * 0.55)
		if h < tall * 0.04 then
			rings[i + 1] = { cf = CF(face(x, mid)), rx = 0, ry = 0 }
		else
			local up = (hi - lo).Unit
			rings[i + 1] = { cf = CFrame.fromMatrix((lo + hi) / 2, up, up:Cross(V(1, 0, 0)).Unit), rx = (hi - lo).Magnitude / 2, ry = deep }
		end
	end
	return Sculpt.shape():loft(rings, 8)
end
```

**`eye(face, s, x0, x1, y0, y1, tall, deep)`** is a slanted leaf from the nose side (`x0`, `y0`) to the outside (`x1`, `y1`). `s` is the side, -1 or 1. The `1.35` makes it fatter towards the outside. It fits characters with that kind of eye. Clubs has dots, Doc Scratch has nothing: don't use it because it is there.

**Tilting a head.** Build the head upright, then turn every shape on it about the neck as you add it:

```lua
local HP0 = CF(0, 6.9, DD_HZ)              -- the neck
local HP = HP0 * A(-0.09, 0, 0.05)         -- the neck, tipped
local function addH(g, shape, opts) add(g, shape:warp(function(p) return HP * HP0:PointToObjectSpace(p) end), opts) end
```

Now `addH` puts the skull, eyes, mouth and hat on at one tilt, and you still write their numbers as if the head were straight.

## Fists and shoes

`fist(add, g, grip, k, opts)` and `shoe(add, g, at, yaw, len, w, h, opts)` are in `Underlings.luau`, lines 1029 to 1034 and 1094 to 1101 of the snapshot. They are the carapacians' round fist and oval foot, because the comic draws those the same on them. They are not for anybody else.

## People: `H.` (client/Human.luau)

People are pale, so you see their planes, and a stack of smooth lathes comes out as balloons. These tools draw sections with corners in them and let cloth fold.

| Function | What it does |
|---|---|
| `H.hull(rows, up, round, o)` | a trunk, head or pelvis from half-sections, `{ { y, { {x, z}, ... } }, ... }`, front to back on the +X side, mirrored. `up`, `round`: steps between rows and points. `o.folds`, `o.tilt(y)`, `o.col(y)` |
| `H.surface(rows, back)` | the hull's own surface as `surf(x, y)` |
| `H.on(surf)` | turns a `surf(x, y)` into `map(x, y, out)`, standing off along the normal |
| `H.sweep(p, r, n, o)` | a section carried along a line. `o.up` (which way its front faces), `o.wide`, `o.deep`, `o.box` (numbers or keys over 0 to 1), `o.folds`, `o.from`, `o.to`, `o.ball0`, `o.ball1`, `o.col(t)`. Returns the shape **and** its frames |
| `H.limb(group, add, up, down, parent, ctrl, at, n, o, opts)` | a sweep cut at `ctrl[at]`. Returns lower group, points, frames, upper group, radii. `o.steps` is points per stretch (10) |
| `H.sheet(outline, map, o)` | something cut from flat stock and bent: `o.thick`, `o.step`, `o.rings`, `o.centre`. Star-shaped round the centre |
| `H.stroke(map, pts, w, even, out)` | a drawn line on a surface, tapered unless `even` |
| `H.lock(ctrl, thick, from, n)` | one tapering lock of hair with a ridge, `{ x, y, z, half width }` |
| `H.loaf(list, n, up)` | a shoe, sections `{ z, half width, height, lift, squareness }`, flat underneath |
| `H.hand(add, g, at, side, o)` | palm, four jointed fingers and a thumb: `o.size`, `o.length`, `o.spread`, `o.curl` (4 × 3 degrees), `o.thumb`, `o.skin`, `o.glove`, `o.gloveFinger` |
| `H.skinOf(p, r, frames, o)` | the outside of a sweep, `map(degrees, t, out)`, to draw on a sleeve |
| `H.line(ctrl, n)` | the same curve as `spline` |
| `H.keyed(v, t, default)`, `H.boxy(a, k)`, `H.foldAt(list, ang, v, R)` | lookups |

A **fold** is `{ a0, v0, a1, v1, width, height }`: a ridge from one place to another, `a` in degrees from the front (+ towards +X), `v` in studs up a hull or along a sweep. Negative height is a valley. It swells in the middle and dies at both ends, as cloth does.

The movement half of the module (`H.walk`, `H.legs`, `H.arm`, `H.reach`, `H.move`, `H.glance`, `H.spring`) is in `07-rig-pose-animation.md`.

Every person brings their own sections, hair, clothes and way of moving. The module's header says it: nothing in it is a look.

## The shape of a new character's file

The Exiles, Felt, Condesce and the ancestors are done this way. **This skeleton was checked against the source by name and argument order, but it has not been run.** The body in it is a placeholder: what goes there is your design.

```lua
--[[ WHO (panels: which one full length, which the face, which the back).
Measured off <panel> (<pixels> sole to crown = <studs> here): <each mass, height and width as shares>.
Signature shapes: ... Breaks: ... Asymmetry: ... Attitude: ... Ours, not the comic's: ... ]]

return function(T)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, plate, spline, link = T.lathe, T.skin, T.plate, T.spline, T.link
	local ease, spring, PAPER = T.ease, T.spring, T.PAPER
	local function rgb(h) return Color3.fromHex(h) end

	local N = { looks = { kindname = { {} } }, moves = {}, parts = {}, pose = {} }

	function N.parts.kindname(pal)
		local groups = {}
		local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
		local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
		-- the masses, biggest first
		return groups, V(3, 8, 2.4) -- the invisible root's size: about the body's width, its height, its depth
	end

	function N.pose.kindname(r, dt, t)
		local P = {}
		-- P[joint name] = CFrame, how far it has turned from the rest pose
		return CFrame.identity, P
	end
	return N
end
```

What is in `T` when `Underlings` calls it: `Sculpt, lathe, skin, outward, plate, seam, spline, link, boxy, lerpKeys, box, disc, sheet, smooth, PAPER, ease, spring` (the table is called `TALK`). `slab` is given to `Robots` and `Felt` only; if you want it, add it to the table. The later files also get `Exiles` as a second argument, `X`, for its kit: `X.kit` holds `rgb, groupsOf, limb, wire, wound, along, gait, wear`.
