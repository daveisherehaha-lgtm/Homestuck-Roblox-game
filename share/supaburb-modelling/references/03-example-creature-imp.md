# Worked example 1: an imp

From `code/client/Underlings.luau`, lines 124 to 283 (shape) and 2330 to 2414 (motion). The code is exact. The commentary explains choices; where the source's own comments give the reason, that is the reason.

## The sentence

**A huge striped jester's cap with a small black imp under it.** The body is only the core. The cap, the claws and the sleeves do the work.

## What the panel gave

One panel, act2_00494, has the imps standing in a living room full length. From it, as the file's header records: a pitch-black boxy body about a kid's height, hunched, legs planted wide; a black bowl of a head, flat on top and round at the chin; slanted white eyes and a grin of fangs; a ribbed cap with one huge swoop, a little curl, a side point that flicks out and a spike behind; a pointed collar with two buttons on the bare belly; fat noodle sleeves, a colour each; black claws; curl-toed slippers with a jagged cuff.

It replaced an imp made from memory, with a tunic, bells and pill eyes. The bells are the ogres'. No panel shows the tunic.

## Colours: find the rule, not just the values

```lua
--[[ Six imps standing in John's living room (act2_00494), colours taken off the panel: { base, stripe } for each cap
point. The rest of the outfit follows from the cap, as drawn: the collar and buttons match the big swoop, the sleeve on
the swoop's side matches the side point, the other sleeve matches the back spike, and the shoes match the little curl.
flip: 1 = the swoop goes to the viewer's left, -1 = to their right. ]]
local function two(a, b) return { rgb(a), rgb(b) } end
U.IMPS = {
	{ flip = 1, main = two("F40C0C", "FF5400"), side = two("CF23E8", "D84FEC"), small = two("29A01C", "37BB28"), back = two("F2980A", "FFB400") },
	{ flip = -1, main = two("03FC52", "03FEAC"), side = two("B9F01F", "CEF234"), small = two("5015B1", "561ADF"), back = two("02D8F0", "44EEFE") },
	{ flip = -1, main = two("FC9001", "FDF903"), side = two("F22792", "F450AA"), small = two("12A25A", "23C76D"), back = two("B9F01F", "CEF234") },
	{ flip = 1, main = two("D84AF5", "F84CFF"), side = two("519DF7", "73C2FD"), small = two("D18C02", "E0A030"), back = two("F01CA0", "FF50C0"),
		collar = rgb("FED701"), shoe = rgb("0AD649") }, -- the one drawn breaking the rule
	{ flip = -1, main = two("A803F9", "FE00FB"), side = two("496BEB", "519DF7"), small = two("A86420", "C0752A"), back = two("FC038E", "FD01B3") },
	{ flip = -1, main = two("C8E60A", "9CF014"), side = two("E04038", "F0604E"), small = two("1C88A4", "30A4BE"), back = two("18DC20", "3CFF3C") },
}
```

The colours are sampled off the panel. But look at the comment: the *rest* of the outfit follows from the cap. Collar and buttons match the swoop, each sleeve matches a cap point, shoes match the little curl. Finding that rule means six different imps from six short lines, and each still looks designed. The fourth breaks the rule in the panel, so it breaks it here too.

`flip` mirrors the cap. A room of imps doesn't look like one imp copied.

## The head: a bowl

```lua
local PAPER = V(0, 0.8, -0.6) -- eyes and teeth all catch the light the same way: flat white on black, as drawn
local HZ, HEAD_D = -0.24, 0.88 -- the head juts forward of the body: they stand hunched
local HEAD = {} -- a bowl: flat across the top where the cap sits, tapering to a round chin
for i = 0, 16 do
	local u = math.cos(i / 16 * math.pi / 2) -- 1 at the chin, 0 at the brim; rings crowd together at the chin
	HEAD[i + 1] = { 3.02 - u * 1.15, 1.1 * math.sqrt(math.max(0, 1 - u ^ 2.3)) }
end
for _, h in { { 3.2, 1.08 }, { 3.32, 0.9 }, { 3.36, 0 } } do table.insert(HEAD, h) end
```

- It is a bowl and not a ball, because the cap sits on a flat top. The radius follows `sqrt(1 - u^2.3)`: a little squarer than an ellipse, so the jaw stays wide under the grin.
- `u = cos(...)` crowds the rings at the chin, where the curve is tightest. Even spacing would put triangles in the flat part and leave the chin in facets.
- `HZ = -0.24` pushes the whole head forward of the body. That one number is the hunch.

```lua
-- head, hung at the neck
local head = group("head", CF(0, 2.2, 0), "torso")
add(head, lathe(HEAD, HEAD_D, 32, HZ), { color = BLACK, ink = 0.04 })
local function face(x, y) return V(x, y, frontZ(HEAD, HEAD_D, x, y) + HZ) end
-- eyes: slanted white leaves, pointed at both ends, low and thin at the nose, high and fat outside
for s = -1, 1, 2 do
	add(head, eye(face, s, 0.12, 0.86, 2.6, 2.87, 0.1, 0.035), { color = WHITE, ink = 0, facing = PAPER })
end
-- the grin: a wide row of fangs hanging down, a smaller row coming up between them, curling up at the corners
local teeth = Sculpt.shape()
for row = 0, 1 do
	local n = row == 0 and 7 or 6
	for i = 0, n - 1 do
		local x = (i - (n - 1) / 2) * 0.2
		local small = 1 - 0.35 * (math.abs(x) / 0.6) ^ 2
		local base = (row == 0 and 2.44 or 2.06) + 0.13 * (x / 0.6) ^ 2
		local tip = row == 0 and base - 0.25 * small or base + 0.21 * small
		local a, b = face(x, base) - V(0, 0, 0.005), face(x, tip) - V(0, 0, 0.01)
		teeth:loft({ { cf = CFrame.lookAt(a, b), rx = 0.092 * small, ry = 0.03 }, { cf = CF(b), rx = 0, ry = 0 } }, 4)
	end
end
add(head, teeth, { color = WHITE, ink = 0, facing = PAPER })
```

- **Eyes** go through `eye`, on the head's own surface, low and thin at the nose, high and fat outside: they slant. `ink = 0` and `facing = PAPER`, because they are drawn marks. An outline would shrink them and shading would turn them grey.
- **Teeth** are four-sided cones in a row of seven and a row of six between them. `small` shrinks them towards the corners, and the `x^2` in `base` curls the grin up. All thirteen are one shape, so one entry in the list. The grin takes half the head, because it has to read across a room.

## The cap

```lua
-- John's cap, as the imps wear it (built to an imp's head, then scaled by k and moved to `at` for anyone else's).
local function jesterCap(group, add, head, pal, at, k)
	local m = pal.flip -- +X is the viewer's left
	-- the cap's band: a puffy knitted roll, 22 ribs light and dark, coloured by whichever point stands over it
	local band = {}
	for i = 0, 8 do
		local puff = 1.1 + 0.11 * math.sin(math.pi * i / 8) - 0.03 * i / 8
		table.insert(band, { cf = CF(0, 2.96 + i * 0.05, HZ) * A(math.pi / 2, 0, 0), rx = puff, ry = puff * HEAD_D,
			prof = function(a) return 1 + 0.02 * math.cos(a * 22) end })
	end
	add(head, Sculpt.shape():loft(band, 66):paint(function(c)
		local rib = math.floor(((math.atan2((c.Z - HZ) / HEAD_D, c.X * m) + math.pi) / TAU) * 22) -- rib 5 is dead front, 11 is the swoop's side
		local col = pal[(rib >= 3 and rib < 8) and "main" or (rib >= 8 and rib < 14) and "small" or (rib >= 14 and rib < 19) and "back" or "side"]
		return col[rib % 2 + 1]
	end):place(at, k), { color = pal.main[1], ink = 0.035, inkColor = ink(pal.main[1]) })
	add(head, lathe({ { 3.25, 1.05 }, { 3.36, 1.0 }, { 3.42, 0.7 }, { 3.44, 0 } }, HEAD_D, 24, HZ):place(at, k), { color = pal.main[1], ink = 0 }) -- closes the cap between the points
	--[[ The points, no bells (only ogres wear those). Each { x, y, z, radius } runs from the band to a sharp tip; x is
	towards the swoop's side. One huge swoop fills the cap and droops over; a little curl hooks out from under it; the
	side point stands up and flicks outward; a plain spike pokes up behind. ]]
	local POINTS = {
		{ "cap4", "main", 3, 0.88, { { 0, 3.3, 0, 1.0 }, { -0.1, 3.8, 0.02, 0.86 }, { 0.12, 4.3, 0.02, 0.66 }, { 0.66, 4.52, 0, 0.46 }, { 1.24, 4.28, -0.05, 0.31 }, { 1.62, 3.82, -0.1, 0.15 }, { 1.85, 3.45, -0.12, 0 } } },
		{ m > 0 and "cap3" or "cap1", "small", 3, 0.95, { { 0.7, 3.3, -0.3, 0.38 }, { 0.92, 3.55, -0.36, 0.28 }, { 1.2, 3.62, -0.4, 0.18 }, { 1.4, 3.45, -0.42, 0.1 }, { 1.42, 3.2, -0.42, 0 } } },
		{ m > 0 and "cap1" or "cap3", "side", 3, 0.9, { { -0.66, 3.3, -0.12, 0.48 }, { -0.8, 3.72, -0.14, 0.4 }, { -0.96, 4.12, -0.15, 0.36 }, { -1.3, 4.3, -0.16, 0.25 }, { -1.68, 4.22, -0.17, 0.12 }, { -2.0, 4.05, -0.18, 0 } } },
		{ "cap2", "back", 3, 0.8, { { -0.42, 3.4, 0.5, 0.42 }, { -0.56, 4.1, 0.55, 0.42 }, { -0.64, 4.7, 0.56, 0.3 }, { -0.72, 5.3, 0.55, 0 } } },
	}
	for _, pt in POINTS do
		local name, col, every, flat, ctrl = pt[1], pal[pt[2]], pt[3], pt[4], pt[5]
		for _, c in ctrl do c[1], c[3] = c[1] * m, c[3] + HZ end
		local p, r = spline(ctrl, 30)
		add(group(name, CF(at * (p[1] * k)), "head"), Sculpt.shape():tube(p, r, 18, flat, stripes(#p, col[1], col[2], every)):place(at, k), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
	end
end
```

- **The band** is nine rings with a slight puff, and `prof` gives it 22 ribs. It has **66 sides for 22 ribs**, so the paint's edges fall on the mesh's own columns and come out straight.
- **The four points** are four different splines. Each has its own number of control points, its own flatness and its own destination. The swoop starts with a radius of 1.0, filling the whole cap, and drops over the side. This is where the silhouette is made. Four copies turned by 90 degrees would have been quicker and dead.
- Each point is **its own group**, on the head. So each can lag and sag on its own spring when the imp bounces.
- `at` and `k` let the same cap sit on somebody else who really wears John's cap. It is the same object in the comic. That is the only good reason to share a look.

## The body

```lua
local TZ, TORSO_D, BOXY = 0.08, 0.74, 2.7
local TORSO = { { 0.88, 0 }, { 0.89, 0.62 }, { 0.95, 0.76 }, { 1.1, 0.85 }, { 1.4, 0.88 }, { 1.75, 0.86 }, { 2.05, 0.8 }, { 2.3, 0.68 }, { 2.48, 0.5 }, { 2.58, 0.28 }, { 2.6, 0 } }
	-- the body: black and boxy, hung at the waist
	local torso = group("torso", CF(0, 1.1, 0))
	add(torso, lathe(TORSO, TORSO_D, 32, TZ, BOXY), { color = BLACK, ink = 0.04 })
	--[[ The collar: a jester's, lying over the shoulders, its hem cut in points: a notch under the chin, a long point
	either side of it, up over each arm, and the same again behind. ]]
	local HEM = { { 0, 0.72 }, { 30, 1 }, { 82.5, 0.62 }, { 142.5, 0.95 }, { 180, 0.7 } } -- degrees from the front, length
	add(torso, drape(TORSO, TORSO_D, function() return TZ end, BOXY, HEM, 2.52, 1.0, 0.05, 48, 10), { color = collar, ink = 0.035, inkColor = ink(collar) })
	for _, y in { 1.42, 1.13 } do -- two buttons on the bare black belly, in the collar's colour
		add(torso, Sculpt.shape():blob(CF(0, y, TZ - lerpKeys(TORSO, y) * TORSO_D), 0.125, 0.085, 0.06, 14), { color = collar, ink = 0 })
	end
```

- `BOXY` is 2.7, so the torso is a soft box. At 2 it is an egg.
- The first two entries, `{ 0.88, 0 }, { 0.89, 0.62 }`, close the bottom flat.
- **The collar is cloth, not paint.** `drape` lays it on the torso, 0.05 clear, with its hem in points: a notch under the chin, a long point either side, up over each arm. The ink finds its edge by itself.
- Two buttons are two blobs, thin along *Y* of their frame.

## Arms

```lua
--[[ Arms: fat striped noodles, one colour each. They leave the shoulder sideways and loop round so the claws come
back in front of the body. Two pieces, a ball joint at the elbow, so the lower half can flop behind the upper. ]]
local SLEEVE = { V(0.55, 2.2, 0.08), V(1.75, 2.5, 0.05), V(2.05, 1.6, -0.3), V(1.3, 1.55, -0.62) } -- a cubic Bezier, right arm
for s = -1, 1, 2 do
	local col = s == m and pal.side or pal.back
	local function at(t)
		local u = 1 - t
		local q = SLEEVE[1] * u ^ 3 + SLEEVE[2] * (3 * u * u * t) + SLEEVE[3] * (3 * u * t * t) + SLEEVE[4] * t ^ 3
		return V(s * q.X, q.Y, q.Z)
	end
	local function piece(i0, i1) -- rings i0..i1 of 24; stripes keyed to the ring so the two pieces agree where they overlap
		local p, r, c = {}, {}, {}
		for i = i0, i1 do
			table.insert(p, at(i / 24))
			local past = i0 > 0 and 12 - i or i1 < 24 and i - 12 or 0 -- rings beyond the elbow close into a ball inside the other piece
			table.insert(r, 0.235 * math.sqrt(1 - (math.max(past, 0) * 0.3) ^ 2))
			table.insert(c, col[math.floor(i / 3) % 2 + 1])
		end
		return Sculpt.shape():tube(p, r, 16, 1, c)
	end
	local L = s < 0 and "L" or "R"
	add(group("arm" .. L, CF(at(0)), "torso"), piece(0, 15), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
	local arm = group("fore" .. L, CF(at(0.5)), "arm" .. L)
	add(arm, piece(9, 24), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
	-- the hand: a black palm turned up, four thick hooked claws curling up out of it
	local palm = at(1) + V(-s * 0.16, -0.02, -0.04)
	local hand = Sculpt.shape():blob(CF(palm) * A(0, math.pi / 2, 0), 0.2, 0.17, 0.26, 14)
	for c = -1.5, 1.5 do
		local cp, cr = curve(9, function(t)
			return palm + V(c * (0.13 + 0.09 * t) - s * 0.1 * t ^ 2, 0.04 + t * 0.44, -0.04 - math.sin(t * math.pi * 0.75) * 0.17), t == 1 and 0 or 0.078 * (1 - t ^ 1.3)
		end)
		hand:merge(Sculpt.shape():tube(cp, cr, 8))
	end
	add(arm, hand, { color = BLACK, ink = 0.03 })
end
```

- The sleeve is a Bezier that leaves the shoulder **sideways**, loops round and brings the claws back in front. Straight arms hanging down would touch the body and close the gaps. The loop leaves two holes of background, and they are half of what you recognise.
- Two pieces overlap at the elbow, and each closes in a ball inside the other. Stripes are keyed to the ring number, `math.floor(i / 3)`, so both pieces agree where they overlap.
- The hand is a turned-up palm and four fat hooked claws, merged into one shape. Curled up, they catch the light against a black body.

## Legs

```lua
	-- legs: black, planted wide, in curl-toed elf slippers with a jagged ankle cuff
	for s = -1, 1, 2 do
		local leg = group(s < 0 and "legL" or "legR", CF(s * 0.5, 1.05, 0.05))
		local p, r = spline({ { s * 0.48, 1.12, 0.06, 0.27 }, { s * 0.66, 0.78, -0.02, 0.2 }, { s * 0.76, 0.3, 0.04, 0.17 } }, 10)
		add(leg, Sculpt.shape():tube(p, r, 14), { color = BLACK, ink = 0.04 })
		local foot = CF(s * 0.76, 0, 0.04) * A(0, -s * 0.35, 0) -- toes turned out
		local ctrl = { { 0, 0.2, 0.36, 0 }, { 0, 0.19, 0.24, 0.2 }, { 0, 0.2, 0.02, 0.29 }, { 0, 0.18, -0.3, 0.24 }, { 0, 0.17, -0.58, 0.15 }, { 0, 0.27, -0.82, 0.105 }, { 0, 0.46, -0.86, 0.085 }, { 0, 0.55, -0.7, 0.07 }, { 0, 0.46, -0.6, 0 } }
		for _, c in ctrl do local q = foot * V(c[1], c[2], c[3]) c[1], c[2], c[3] = q.X, q.Y, q.Z end
		local sp, sr = spline(ctrl, 40)
		add(leg, Sculpt.shape():tube(sp, sr, 16, 0.72), { color = shoe, ink = 0.035, inkColor = ink(shoe) })
		local cuff = {}
		for i, h in { { 0.3, 0.2 }, { 0.38, 0.22 }, { 0.46, 0.27 }, { 0.54, 0.32 } } do
			cuff[i] = { cf = foot * CF(0, h[1], 0) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2], prof = i == 4 and function(a) return 1 + 0.16 * math.cos(a * 6) end or nil }
		end
		add(leg, Sculpt.shape():loft(cuff, 36), { color = shoe, ink = 0.03, inkColor = ink(shoe) })
	end
	return groups, V(3.4, 5, 2.4)
end
```

- Planted wide, `s * 0.48` at the hip to `s * 0.76` at the foot, toes turned out by 0.35.
- The slipper is one spline tube, flattened to 0.72, whose toe curls back over itself. The control points are written in the foot's own frame and then turned.
- The jagged cuff is a `prof` on the last ring only: `1 + 0.16 * cos(6a)`.
- The function returns the groups and the size of the invisible root, `V(3.4, 5, 2.4)`.

## Motion

```lua
--[[ IMP: small, quick and silly. Idle: a bouncy breath, the head cocked and glancing about. Walk: a skipping
waddle on its stubby legs, rocking side to side, the sleeves trailing. Attack: rears back with both claws up and out, then
a lunging double swipe down. Hurt: a jolt backwards, head snapped back, sleeves flung. Death: knocked up off its
feet and onto its back, limbs splayed (the grist burst is the caller's). ]]
local function impPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 9, 1)
	r.phase += dt * (2.5 + r.speed * 1.1)
	local ph, s = r.phase, math.sin(r.phase)
	local idle = 1 - go

	-- locomotion (x: pitch, + swings a hanging limb forward and tips the body back; z: roll)
	local lift = math.abs(math.cos(ph)) * 0.32 * go + (math.sin(t * 3.1 + r.seed) * 0.5 + 0.5) * 0.04 * idle
	local lean, rock, yaw, fwd = -0.16 * go, s * 0.13 * go, s * 0.08 * go, 0
	local arm = { L = -s * 0.7 * go + math.sin(t * 1.4 + r.seed) * 0.06 * idle, R = s * 0.7 * go + math.sin(t * 1.4 + r.seed + 1) * 0.06 * idle }
	local armOut = 0.1 * go + 0.03 * idle
	local leg = { L = s * 0.75 * go, R = -s * 0.75 * go }
	local headX = math.sin(t * 3.1 + r.seed + 0.6) * 0.04 * idle + math.sin(ph * 2) * 0.05 * go
	local headY = math.sin(t * 0.55 + r.seed) * 0.35 * idle -- glancing about
	local headZ = math.sin(t * 0.8 + r.seed * 2) * 0.12 * idle -- head cocked, curious
	local torsoX = math.sin(t * 3.1 + r.seed) * 0.03 * idle

	-- attack: claws up and back over the head for the windup, then down in a lunge, then a short recovery
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local up, w = 0, 1
		if k < W then
			local e = ease(k / W)
			up, lean, fwd, headX = 1.05 * e, lean + 0.28 * e, 0.25 * e, headX + 0.2 * e
		elseif k < W + 0.13 then
			local e = (k - W) / 0.13
			up, lean, fwd, headX = 1.05 - 1.35 * e, 0.28 - 0.78 * e, 0.25 - 0.95 * e, 0.2 - 0.45 * e
			lift += math.sin(e * math.pi) * 0.25
		elseif k < W + 0.5 then
			w = 1 - ease((k - W - 0.13) / 0.37)
			up, lean, fwd, headX = -0.3 * w, lean - 0.5 * w, -0.7 * w, headX - 0.25 * w
		else
			r.atkT, w = nil, 0
		end
		arm.L, arm.R = arm.L * (1 - w) + up, arm.R * (1 - w) + up
		armOut += 0.65 * math.clamp(up / 1.05, 0, 1) -- thrown up and out in front, wide of the face; the swipe brings them down and in
	end
	-- hurt: a quick jolt backwards that eases off
	if r.hurtT then
		local k = (t - r.hurtT) / 0.4
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			lean, fwd, headX = lean + 0.45 * h, fwd + 0.55 * h, headX + 0.5 * h
			arm.L, arm.R, armOut = arm.L + 0.9 * h, arm.R + 0.9 * h, armOut + 0.55 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, fwd) * CF(0, 0.25, 0) * A(lean, yaw, rock) * CF(0, -0.25, 0)
	-- death: up off its feet, over onto its back, a half turn, limbs splayed; then it lies still
	if r.dieT then
		local k = math.min((t - r.dieT) / 0.7, 1)
		local e = ease(k)
		-- lands on the back of its big head, not through it
		body = CF(0, math.sin(k * math.pi) * 1.3 + 1.15 * e, 0.9 * e) * A(1.5 * e, 0.5 * e, 0.25 * e)
		arm.L, arm.R, armOut = 1.1 * e, 1.1 * e, 1.1 * e
		leg.L, leg.R = 0.9 * e, 0.5 * e
		headX, headY, headZ, torsoX = 0.4 * e, 0, 0.3 * e, 0
		lift = math.sin(k * math.pi) * 1.3
	end

	P.torso = A(torsoX, 0, 0)
	P.head = A(headX, headY, headZ)
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		P["leg" .. L] = A(leg[L], 0, 0)
		P["arm" .. L] = A(arm[L], 0, side * armOut)
		-- the forearm only follows 70% of the swing (it sags) and late (it flops)
		local wx, wz = arm[L] + lean, side * armOut + rock
		P["fore" .. L] = A(spring(r, "fx" .. L, wx * 0.7, dt, 110, 7) - wx, 0, spring(r, "fz" .. L, wz * 0.7, dt, 110, 7) - wz)
	end
	-- cap points: dragged by the head's tilt, and lagging the body's bounce (up = they droop, down = they lift)
	r.lastLift = r.lastLift or lift
	local vy = (lift - r.lastLift) / math.max(dt, 1 / 240)
	r.lastLift = lift
	local hx, hz = lean + torsoX + headX, rock + headZ
	local droop = math.clamp(vy * 0.12, -0.5, 0.5)
	capSprings(r, P, dt, hx, hz, droop)
	return body, P
end
```

What to take from it:

- **The comment first.** "Small, quick and silly." Every number after it serves that: a fast phase (`2.5 + speed * 1.1`), a high bounce (0.32), a wide leg swing (0.75).
- **Idle is never still, and never a loop you can see.** Four sines of different speeds, each offset by the imp's own seed: breath, glancing, cocked head, arms.
- **The attack is long, short, long.** Wind up for `W` seconds, which the *server* gives, so that the picture is an honest warning. The strike takes 0.13 s. Recovery eases out by `W + 0.5`.
- **Hurt snaps and relaxes:** 12% of the time to get there, then a squared ease back.
- **Death lands on something.** The comment says "on the back of its big head, not through it". Check a death pose against the floor: heads and hats go through it easily.
- **Follow-through is cheap.** Forearms aim for 70% of the swing on a loose spring, so they arrive late and go past. The cap's points hang on springs of different stiffness, and the big swoop is the slowest because it is the heaviest.

## What to copy, and what not to

Copy the reasoning: the one-sentence idea, a rule for the colours, the gaps, one group for each thing that should lag. Don't copy the bowl head, the noodle arms or the cap onto anything that isn't drawn with them.
