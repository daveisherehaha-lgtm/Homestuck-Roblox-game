# Worked example 2: Diamonds Droog, a carapacian in a suit

From `code/client/Underlings.luau`, lines 1372 to 1454 (shape) and 2762 to 2847 (motion).

He matters because he was made after two failures. The first Droog was a tall version of a shared body. The second was one capsule with painted lapels, tucked arms and a hat from a shared `fedora()`. This one was half of the test pair that the owner approved.

## The sentence

**A slouch, a coat and a brim.** A tall man leaning back in his clothes with one hand in his pocket.

## The header

```lua
--[[ DIAMONDS DROOG (int-1 01198, 01205, 01228, 01233 full length; 01315 next to Hearts). Measured off 01228 (385 px hat
to sole): hat 16%, head and coat 51%, legs 19%. A tall egg of a head, three quarters of the coat's width, hanging forward
and set down into a coat that rounds over at the shoulders and falls straight to a flat hem at a fifth of his height. Narrow
eyes slanting down to the middle, a flat bar of a mouth. White shirt collar and tie between lapels that run down to the
first of three white heart buttons; a line down the middle. Long legs bowed out at the knee, big oval feet toed out.
The hat: a pinched crown, creased, and a wide brim curled up hard at both sides. He stands slouched, his left hand in
his pocket and the elbow out, the right hanging loose. ]]
local DD_COAT = { { 1.95, 0 }, { 1.97, 1.12 }, { 2.05, 1.24 }, { 2.25, 1.3 }, { 3.5, 1.36 }, { 4.6, 1.38 }, { 5.6, 1.34 }, { 6.3, 1.25 }, { 6.7, 1.1 }, { 6.92, 0.88 }, { 7.04, 0.55 }, { 7.08, 0 } }
local DD_HEAD = { { 6.6, 0 }, { 6.63, 0.42 }, { 6.75, 0.66 }, { 6.95, 0.84 }, { 7.3, 0.95 }, { 7.9, 0.98 }, { 8.5, 0.93 }, { 8.85, 0.8 }, { 9.02, 0.5 }, { 9.08, 0 } }
local DD_D, DD_K, DD_HD, DD_HZ = 0.66, 2.6, 0.86, -0.18
```

It names the panels, gives shares of the height, and then describes *shapes*: an egg three quarters of the coat's width, a coat that rounds at the shoulders and falls straight to a flat hem, a brim curled up hard at both sides. You could sketch him from it. That is the test of a good header.

Now read the two profiles as drawings:
- `DD_COAT` jumps to 1.12 within 0.02 studs: a **flat hem**. It widens slowly to 1.38 at y 4.6, stays there, and comes in fast from 6.7: **shoulders**. Its squareness is 2.6 and its depth 0.66, a man seen from the front and not a barrel.
- `DD_HEAD` is another profile, with its own depth (0.86, rounder) and its own z (-0.18, in front of the coat). It starts at 6.6, *inside* the coat, whose top is at 7.08. The head is set down into the collar, so there is no neck and no seam.

## The coat and what lies on it

```lua
-- the coat, round at the shoulders, flat at the hem
local torso = group("torso", CF(0, 4.6, 0))
add(torso, lathe(DD_COAT, DD_D, 52, 0, DD_K), shell)
local coat = skin(DD_COAT, DD_D, DD_K, 0)
slab(add, torso, coat, { { -0.1, 6.97 }, { 0.1, 6.97 }, { 0.075, 6.8 }, { -0.075, 6.8 } }, 0.08, chalk) -- the knot
slab(add, torso, coat, { { -0.065, 6.81 }, { 0.065, 6.81 }, { 0.14, 6.22 }, { 0, 5.96 }, { -0.14, 6.22 } }, 0.05, chalk) -- the tie
for s = -1, 1, 2 do
	slab(add, torso, coat, { { s * 0.11, 6.97 }, { s * 0.38, 7.03 }, { s * 0.2, 6.72 } }, 0.04, chalk) -- the shirt collar's point
	slab(add, torso, coat, { { s * 0.38, 7.03 }, { s * 0.64, 6.84 }, { s * 0.74, 6.42 }, { s * 0.16, 5.18 }, { s * 0.24, 6.55 } }, 0.06, shell, { { 1, 6 } }) -- a lapel
end
chalkLine(add, torso, coat, { { 0.05, 5.15 }, { 0.06, 3.6 }, { 0.07, 1.98 } }, 0.028)
for _, y in { 4.95, 4.1, 3.2 } do
	local h = {}
	for j, q in { { 0, 0.05 }, { 0.04, 0.1 }, { 0.09, 0.09 }, { 0.11, 0.04 }, { 0.06, -0.03 }, { 0, -0.1 }, { -0.06, -0.03 }, { -0.11, 0.04 }, { -0.09, 0.09 }, { -0.04, 0.1 } } do h[j] = { 0.2 + q[1], y + q[2] } end
	slab(add, torso, coat, h, 0.04, chalk, nil, { 0.2, y + 0.01 })
end
slab(add, torso, coat, { { -0.55, 4.12 }, { -1.12, 4.12 }, { -1.1, 3.86 }, { -0.57, 3.86 } }, 0.06, shell, { { 1, 2 } }) -- the pocket his hand is in
```

- `skin(DD_COAT, DD_D, DD_K, 0)` takes the same numbers as the lathe. Every slab follows the coat.
- **Order of thickness:** collar points 0.04, tie 0.05, lapels 0.06, knot 0.08. The knot sits proudest because it does on a shirt. Those hundredths are what make layers.
- **Lapels** are black on black. You see them because they stand off the coat and the slab carries its own grey ink, and because `lines = { { 1, 6 } }` runs the comic's white line right round it. Painted flat, the second Droog's lapels were gone from any angle but the front.
- **The buttons are hearts,** ten points each, set off to one side at x 0.2. A zoom found that. The first guess had been diamonds.
- **The pocket** is one slab with a line along its top edge. It is there to give the hand somewhere to go.

## The head and hat

```lua
-- the head, hanging forward and to one side
local head = group("head", CF(0, 6.9, DD_HZ), "torso")
local HP0 = CF(0, 6.9, DD_HZ)
local HP = HP0 * A(-0.09, 0, 0.05)
local function addH(g, shape, opts) add(g, shape:warp(function(p) return HP * HP0:PointToObjectSpace(p) end), opts) end
addH(head, lathe(DD_HEAD, DD_HD, 48, DD_HZ), shell)
local face = skin(DD_HEAD, DD_HD, 2, DD_HZ)
local function face2(x, y) return face(x, y) + V(0, 0, -0.012) end
for s = -1, 1, 2 do addH(head, eye(face2, s, 0.1, 0.54, 7.62, 7.76, 0.075, 0.02), chalk) end
slab(addH, head, face, { { -0.2, 7.02 }, { 0.2, 7.02 }, { 0.19, 6.93 }, { -0.19, 6.93 } }, 0.02, chalk)
local pv = CF(0, 8.78, DD_HZ) * A(-0.1, 0, 0.07)
local CH, CR = 1.3, 0.86
addH(head, Sculpt.shape():loft({ hring(pv, -0.04, 0.84, 0.78), hring(pv, -0.045, 1.68, 1.5), hring(pv, 0.0, 1.72, 1.53), hring(pv, 0.035, 1.66, 1.48), hring(pv, 0.03, 0.84, 0.78) }, 64):warp(function(p)
	local q = pv:PointToObjectSpace(p)
	local dist = math.sqrt(q.X * q.X + q.Z * q.Z)
	local t = math.clamp((dist - 0.95) / 0.77, 0, 1)
	local side = (q.X / math.max(dist, 1e-3)) ^ 2
	return pv * V(q.X, q.Y + t * t * (0.55 * side - 0.12 * (1 - side)), q.Z)
end), shell)
local rows = {}
for i, k in { { 0, 1 }, { 0.2, 1 }, { 0.5, 0.95 }, { 0.75, 0.85 }, { 0.9, 0.7 }, { 0.98, 0.45 }, { 1, 0 } } do
	rows[i] = hring(pv, k[1] * CH, CR * k[2], CR * k[2] * 0.9, function(a) return 1 - 0.3 * k[1] * math.max(0, -math.sin(a)) ^ 3 end)
end
addH(head, Sculpt.shape():loft(rows, 40):warp(function(p) -- the crease down the crown
	local q = pv:PointToObjectSpace(p)
	local u = math.clamp((q.Y / CH - 0.5) / 0.5, 0, 1)
	return pv * V(q.X, q.Y - 0.16 * CH * u * math.max(0, 1 - (q.X / (0.45 * CR)) ^ 2), q.Z)
end), shell)
local function bandProf(a) return 1 - 0.06 * math.max(0, -math.sin(a)) ^ 3 end
addH(head, Sculpt.shape():loft({ hring(pv, 0.03, CR * 1.02, CR * 0.92, bandProf), hring(pv, 0.28, CR * 1.02, CR * 0.92, bandProf) }, 40), { color = BLACK, ink = 0.03 })
hatLine(addH, head, pv, 0.28, CR * 1.03, CR * 0.93 * 0.95, 0.022)
```

**The tilt.** `HP` tips everything about the neck: forward by 0.09 and sideways by 0.05. `addH` puts each shape through it. The hat has a further tilt of its own in `pv`. Heads that sit dead straight are the quickest way to a mannequin.

**The face** is two narrow slanting eyes and a flat bar for a mouth. The mouth is a slab with four corners. It is nearly nothing, and that is him.

**The brim** is five rings: inner lower, outer lower, the edge, outer upper, inner upper. That gives it a top, a bottom and a real rim. Then the warp:

- `t` is how far out along the brim a point is, 0 at the crown and 1 at the edge;
- `side` is 1 at the left and right, 0 at the front and back;
- the point rises by `t² * (0.55 * side - 0.12 * (1 - side))`: **up hard at the sides, a little down in front and behind.** That is his brim. The square keeps it flat near the crown.

Here is the same line on the other three, which is what "each hat is its own" means in practice:

| | What the brim does | Crown height, radius |
|---|---|---|
| Droog | sides up 0.55, front and back down 0.12 | 1.3, 0.86, pinched |
| Spades | sides up 0.24, front down 0.3, back up 0.1 | 1.2, 1.0, pulled over his eyes |
| Hearts | sides up 0.1, front and back down 0.14 | 0.95, 0.9 |
| Clubs | sides up 0.2, front and back down 0.08, whole hat cocked | 1.05, 0.82, nearly flat on top |

**The crown** is seven rings. The `prof` pinches it only at the front: `1 - 0.3 * height * max(0, -sin(a))^3`. The warp presses a crease down its top. Then a band, slightly wider than the crown, and a white line round it that stops short of the back.

## Arms and legs

```lua
	-- arms: the left in his pocket with the elbow out, the right hanging loose
	local foreL = limb(group, add, "armL", "foreL", "torso", { { -1.02, 6.75, 0.05, 0.22 }, { -1.45, 6.1, 0.12, 0.21 }, { -1.75, 5.3, 0.15, 0.2 }, { -1.5, 4.55, -0.2, 0.19 }, { -0.98, 4.02, -0.42, 0.18 } }, shell)
	local foreR, p = limb(group, add, "armR", "foreR", "torso", { { 1.02, 6.75, 0.05, 0.22 }, { 1.4, 6.1, 0.08, 0.21 }, { 1.55, 5.35, 0.02, 0.2 }, { 1.58, 4.6, -0.1, 0.19 }, { 1.55, 4.0, -0.22, 0.18 } }, shell)
	local w = p[41]
	local cf = CFrame.lookAt(w, w + (w - p[36]).Unit, V(0, 0, -1))
	add(foreR, Sculpt.shape():blob(cf * CF(0, 0, -0.18), 0.1, 0.19, 0.22, 14), shell)
	for f = -1, 1 do add(foreR, Sculpt.shape():blob(cf * CF(0, f * 0.11, -0.44) * A(-0.25, 0, 0), 0.075, 0.065, 0.15, 10), shell) end
	add(foreR, Sculpt.shape():blob(cf * CF(-0.04, 0.2, -0.2) * A(0.6, 0, 0), 0.065, 0.06, 0.12, 10), shell) -- the thumb

	for s = -1, 1, 2 do -- long legs bowed out at the knee, big feet toed out
		local L = s < 0 and "L" or "R"
		local shin = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.5, 2.3, 0.02, 0.12 }, { s * 0.66, 1.6, -0.02, 0.11 }, { s * 0.75, 1.0, -0.05, 0.11 }, { s * 0.67, 0.5, -0.02, 0.11 }, { s * 0.6, 0.2, 0, 0.12 } }, shell)
		shoe(add, shin, V(s * 0.66, 0, -0.18), -s * 0.35, 0.55, 0.22, 0.15, shell)
	end
	return groups, V(3.6, 10.3, 2.6)
end
```

- **Left arm:** shoulder at x -1.02, elbow out at -1.75, and back in to -0.98 at the pocket. That triangle of background between arm and coat is the biggest thing that tells you it's Droog.
- **Right arm:** hangs nearly straight, a little clear of the coat, with a hand made for hanging: a long flat palm, two fused fingers' worth of blobs and a thumb. It isn't `fist`, because he isn't holding anything.
- **Legs** bow out at the knee (0.5, 0.75, 0.6). Straight legs under a coat are stilts.
- The feet toe out by 0.35.

## Motion

```lua
--[[ THE MIDNIGHT CREW: they walk like men in suits, not like underlings. Idle: weight shifting, the head turning to
look you over. Walk: a straight-backed stride, arms swinging. Attack: the right arm comes up and back, then down hard
(the knife or the axe with it). Hurt: knocked back a step. Death: over onto his back, hat and all. ]]
local function crewPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 10, 1)
	local idle = 1 - go
	r.phase += dt * (2 + r.speed * 0.8)
	local s = math.sin(r.phase)
	local slow = t * 1.1 + r.seed
	local lift = math.abs(math.cos(r.phase)) * 0.1 * go + math.sin(slow * 1.3) * 0.02 * idle
	local lean, yaw, roll = -0.1 * go, math.sin(slow * 0.5) * 0.06 * idle, math.sin(slow * 0.7) * 0.03 * idle + s * 0.03 * go
	local headX, headY = math.sin(slow * 0.8) * 0.04, math.sin(slow * 0.4) * 0.35 * idle
	local arm = { L = -s * 0.45 * go + 0.05 * idle, R = s * 0.45 * go + 0.05 * idle }
	local fore = { L = 0.25 * go + 0.1, R = 0.25 * go + 0.1 }
	local side = { L = 0.08, R = -0.08 }
	local leg = { L = s * 0.55 * go, R = -s * 0.55 * go }
	local shin = { L = math.min(0, s) * 0.9 * go, R = math.min(0, -s) * 0.9 * go }
	if r.kind == "diamonds" then arm.L, fore.L, side.L = 0, 0, 0 end -- his left hand stays in his pocket
```

- One pose function drives all four of the crew, and it works because the *rest poses* are different. Zero in the code is each one's own built stance: for Droog, the slouch.
- Droog's left arm is held at zero in every state of walking, or the hand would swing out of its pocket through the cloth.
- The walk is stiff-backed: arms swing 0.45 where the imp's swing 0.7.

## What to copy, and what not to

Copy the order (coat, layers, head on its own tilt, hat in its own frame, two different arms) and the habit of writing thicknesses down as layers. Don't copy `DD_COAT`, the brim or the pocket. For the next man in a suit, first find what he does that Droog doesn't.
