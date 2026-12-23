# Worked example 3: Bro, a human

From `code/client/HumanBroRevised.luau`, built with `code/client/Human.luau`. **This is the approved standard for people.** `HumanBro.luau` in the repo is the one that was turned down. Don't copy from it.

## Why people need another way

A black carapacian is mostly outline. You see a silhouette and some ink, so smooth lathes work. A pale person is all surface. Light shows every curve, and a stack of smooth lathes comes out as balloons tied together. So people are made of **drawn sections with corners in them**, clothes are separate and wider than the body, and cloth has folds where it is pulled.

## The header: criticise first, then decide

```lua
--[[ BRO, second attempt: the one in the game since the owner approved him, 2026-12-22. (client/HumanBro is the first, not used.)

WHAT WAS WRONG, measured against act5act2 02766 (full length), 02871 (head on), 02883 (the shades) and the approved models:
  The original was better at: a blank face, solid black triangles for shades, a dark cap against white, legs planted wide with
  the sword out: one big readable shape. It was worse at: tubes for clothes, cones for hair.
  The rebuild was better at: real hands, cut cloth, planted feet. It was worse at: a nose, a mouth and brows he never has;
  sunglasses out of a shop; a narrow trunk under a big head; petals of hair; a light trick that ironed every fold flat; a slouch.
THE DIRECTION: fewer, bigger, better shapes.
  1 Face: a clean shield of a jaw and nothing on it. His shades, his cap and how he holds his head are the expression.
  2 Shades: two sharp black triangles meeting at a point, wider than his head, with the slanted light of 02883 in them.
  3 Body as measured, in heads (one head = top of the cap to the chin):
                       02766   02871   built
      chest across      .62     .70     .86
      belt across       .62     .77     .76
      thigh across      .31     .32     .38
      hem across        .54      -      .55
      sleeve's mouth    .31      -      .35
      cap across        .65     .61     .68
      chin to belt      .50    1.30    1.14   (he is bent over in 02766)
    So: a straight box of a trunk, no taper; no bare neck, the chin sits on the collar; legs one width to the knee, then the flare.
  4 Hair: short. In 02766, 02763, 02880 and 02893 it is one neat mass under the cap, stopping at the jaw, with two small points a
    tenth of a head long at the back corner. (02871 alone draws long spikes. The owner turned those down.)
  5 The shirt is cut, not painted: a thick collar, square sleeves with a turned hem, cloth pulled from the armpits and bunched on the belt.
  6 Light: real light on everything, as on Jack and the King. Whites step from skin to cloth; blacks get the house's grey line.
  7 Stance: planted wide, blade out to one side, elbow out at the other: a triangle either side of him that you see through. ]]
```

This is the best design note in the project. Look at its order:

1. **What was wrong,** measured against named panels, and what each earlier version did *better*. The old rough model had one thing the careful one had lost: a single big readable shape.
2. **The direction in one line:** fewer, bigger, better shapes.
3. **A table in heads,** two panels next to each other and what was built. He is wide: chest 0.86, belt 0.76. The first one was a narrow trunk under a big head, and no detail could have fixed that. Where a panel can't be trusted, the note says why (he is bent over in 02766).
4. **Decisions that say what not to do.** Nothing on the face. No taper. No bare neck.

## Materials, decided once

```lua
local INK = rgb("0A0A0C")
local LIGHT, DARK, SOLE = rgb("6C6B69"), rgb("4A4A4D"), rgb("29292C") -- the two greys of his cap and shoes (02766)
local BLADE = V(-0.5, -0.72, -0.46).Unit -- which way the sword points at rest

local function lined(hex, ink, crease, soft) return { color = rgb(hex), ink = ink or 0.038, inkColor = INK, crease = crease or 38, soft = soft or 0.1 } end
local SKIN = lined("FFFDFA", 0.036, 60, 0.22)
local SHIRT = lined("DDDFE6", 0.04, 44, 0.06)
local HAIR = lined("FFFFFF", 0.03, 34, 0.1)
local CLOTH = { color = rgb("19191D"), ink = 0.034, inkColor = rgb("4A4A52"), crease = 55 }
local GLOVE = { color = rgb("121215"), ink = 0.022, inkColor = rgb("4A4A52"), crease = 45 }
local function flat(hex) return { color = rgb(hex), ink = 0 } end
```

- Skin, shirt and hair are three *different* near-whites. If they are all FFFFFF, the shirt runs into the arm.
- Skin has a high `crease` (60) and some `soft` (0.22): gentle planes. Hair has a low crease (34): it is cut. The shirt is between.
- Blacks aren't black: 19191D for cloth with a 4A4A52 line, or he'd be a hole.
- `g.mat = Enum.Material.Rubber` on hips, legs and cap. Smooth plastic's highlight made his trousers look wet. Rubber takes it away.

## Sections

```lua
------------------------------------------------------------------ sections: { y, half width, front, back, squareness }
local function sect(list)
	local rows = {}
	for i, q in list do
		local pts, mid, deep = {}, (q[4] - q[3]) / 2, (q[4] + q[3]) / 2
		for j = 0, 8 do
			local a = j / 8 * math.pi
			local b = H.boxy(a, q[5])
			pts[j + 1] = { j % 8 == 0 and 0 or math.sin(a) * b * q[2], mid - math.cos(a) * b * deep }
		end
		rows[i] = { q[1], pts }
	end
	return rows
end
local TRUNK = sect({ { 4.12, 0.6, 0.38, 0.38, 2.4 }, { 4.27, 0.67, 0.43, 0.42, 2.6 }, { 4.6, 0.675, 0.43, 0.42, 2.7 }, { 5.0, 0.7, 0.45, 0.43, 2.7 }, { 5.4, 0.745, 0.46, 0.45, 2.7 },
	{ 5.66, 0.765, 0.41, 0.44, 2.5 }, { 5.84, 0.67, 0.34, 0.4, 2.3 }, { 6.01, 0.45, 0.28, 0.34, 2.1 }, { 6.14, 0.3, 0.23, 0.28, 2 } })
local HEAD = sect({ { 6.18, 0.075, 0.5, -0.26, 2 }, { 6.23, 0.15, 0.6, -0.1, 2.1 }, { 6.37, 0.255, 0.63, 0.08, 2.05 }, { 6.56, 0.365, 0.62, 0.26, 2 }, { 6.75, 0.455, 0.6, 0.38, 2 },
	{ 6.95, 0.5, 0.585, 0.44, 2 }, { 7.15, 0.5, 0.56, 0.45, 2 }, { 7.4, 0.42, 0.46, 0.4, 2 } })
local SEAT = sect({ { 3.36, 0.3, 0.14, 0.17, 2 }, { 3.5, 0.6, 0.32, 0.35, 2.2 }, { 3.7, 0.69, 0.39, 0.44, 2.4 }, { 3.9, 0.66, 0.4, 0.42, 2.4 }, { 4.14, 0.61, 0.39, 0.39, 2.4 } })
```

`sect` turns `{ y, half width, front, back, squareness }` into the half-sections that `H.hull` wants. Front and back are separate numbers, because a person isn't the same depth both ways: look at `HEAD`, where the chin is 0.5 forward and -0.26 back (it starts in front of the neck), and the skull is nearly even.

Read `TRUNK` as a drawing, in half widths: 0.67 at the belt, 0.70, 0.745, 0.765 at the chest, then shoulders in quickly to the collar. Squareness is 2.7 through the body, 2 at the neck. "A straight box of a trunk."

## Trunk and belt

```lua
------------------------------------------------ seat and belt
local hips = group("hips", CF(0, 3.72, 0))
add(hips, H.hull(SEAT, 4, 3, { folds = { { 46, 3.72, 6, 3.5, 0.13, 0.045 }, { -46, 3.72, -6, 3.5, 0.13, 0.045 }, { 140, 3.6, 180, 3.74, 0.14, 0.04 }, { -140, 3.6, -180, 3.74, 0.14, 0.04 } } }), CLOTH)
local band = {}
for i, q in { { 3.93, 0.03 }, { 3.945, 0.075 }, { 4.165, 0.075 }, { 4.18, 0.03 } } do
	local pts = {}
	for j, p in SEAT[5][2] do local v = V(p[1], 0, p[2]) v += v.Unit * q[2] pts[j] = { v.X, v.Z } end
	band[i] = { q[1], pts }
end
local waist = group("belt", CF(0, 4.05, 0), "hips") -- by itself, so that the buckle isn't cloth
add(waist, H.hull(band, 1, 3), { color = DARK, ink = 0.028, inkColor = INK, crease = 40 })
local belt = H.on(H.surface(band))
add(waist, H.sheet({ { 0.22, 4.15 }, { 0.22, 3.965 }, { -0.22, 3.965 }, { -0.22, 4.15 } }, belt, { thick = 0.075, step = 4 }), lined("FFFFFF", 0.026, 40)) -- a plain white plate

hips.mat = MATTE

------------------------------------------------ the shirt
local torso = group("torso", CF(0, 4.05, 0), "hips")
add(torso, H.hull(TRUNK, 4, 5, { folds = PULL }):warp(function(p)
	if p.Y < 4.13 or p.Y > 5.1 then return p end
	local a = math.atan2(p.X, -p.Z)
	local k = math.clamp((p.Y - 4.13) / 0.12, 0, 1) * math.clamp(1 - (p.Y - 4.26) / 0.5, 0, 1) ^ 1.4 -- bunched where it meets the belt, gone by the ribs
	local w = math.cos(a * 8 + 0.9 * math.sin(2 * a + 1))
	return p + V(p.X, 0, p.Z).Unit * (0.02 * k * w)
end), SHIRT)
do -- the collar: a T-shirt's band lying round the neck, dipping in front
	local p, r = {}, {}
	for i = 0, 32 do
		local a = (i / 32 + 0.5) * TAU -- its join is at the back
		p[i + 1], r[i + 1] = V(math.sin(a) * 0.292, 6.14 - 0.05 * math.cos(a), 0.035 - math.cos(a) * 0.26), 0.046
	end
	add(torso, H.sweep(p, r, 8, { up = V(0, 1, 0), wide = 0.72, deep = 1.15, box = 3 }), lined("CDD0DA", 0.028, 45))
end
add(torso, H.hull(sect({ { 5.98, 0.27, 0.22, 0.26, 2 }, { 6.18, 0.25, 0.22, 0.24, 2 }, { 6.34, 0.24, 0.25, 0.22, 2 }, { 6.6, 0.24, 0.32, 0.2, 2 } }), 3, 3), lined("FFFDFA", 0.02, 60, 0.22)) -- fills the collar
```

- `H.hull(TRUNK, 4, 5, { folds = PULL })`: the folds run from the **armpits towards the belt**, because that is where a T-shirt is pulled. There are four of them. Cloth that isn't pulled is left alone.
- The `warp` bunches the shirt just above the belt, in uneven waves, gone by the ribs.
- The belt is a **group of its own**, so that the buckle isn't cloth-coloured rubber.
- The collar is a band of its own lying round the neck, dipping in front. The chin comes down onto it. With a bare neck showing, he looked like a doll with its head on a stick.

## Head and hair

```lua
------------------------------------------------ head: nothing on it
local head = group("head", CF(0, 6.3, -0.04), "torso")
add(head, H.hull(HEAD, 4, 3):warp(function(p) -- the jaw climbs from his chin to his ear
		return p + V(0, 0.42 * math.clamp(p.Z + 0.3, 0, 0.6) * math.clamp((6.8 - p.Y) / 0.55, 0, 1), 0)
	end), SKIN)

--[[ hair: one skin from temple to temple under the cap, stopping at his jaw. Its points are pushed out of that skin, not stuck on
it, so there is no seam from any side: two small kicks at each back corner (02766, 02893) and a hem just broken into points. ]]
local SHELL = { { 7.12, 0.545, 0.36, 0.52 }, { 6.9, 0.57, 0.36, 0.56 }, { 6.7, 0.56, 0.34, 0.56 }, { 6.5, 0.49, 0.3, 0.5 }, { 6.3, 0.39, 0.26, 0.42 }, { 6.1, 0.3, 0.2, 0.36 } }
local function shell(deg, y, out)
	local i = 1
	while i < #SHELL - 1 and y < SHELL[i + 1][1] do i += 1 end
	local p, q = SHELL[i], SHELL[i + 1]
	local u = math.clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
	local a = math.rad(deg)
	local w, d = H.mix(p[2], q[2], u) + out, H.mix(math.cos(a) > 0 and p[3] or p[4], math.cos(a) > 0 and q[3] or q[4], u) + out
	return V(math.sin(a) * w, y, -math.cos(a) * d)
end
local HEM = { { 56, 6.53 }, { 72, 6.46 }, { 92, 6.53 }, { 112, 6.41 }, { 128, 6.5 }, { 148, 6.39 }, { 164, 6.48 }, { 180, 6.37 }, { 196, 6.47 }, { 216, 6.4 }, { 232, 6.51 }, { 252, 6.42 }, { 268, 6.54 }, { 288, 6.47 }, { 304, 6.54 } }
local KICKS = { { 128, 6.8, 0.25, 22, 0.15, 0.1 }, { 136, 6.64, 0.17, 18, 0.1, 0.05 }, { 232, 6.8, 0.27, 22, 0.15, 0.07 }, { 224, 6.64, 0.16, 18, 0.1, 0.03 } } -- where, how far out, how broad, how tall, how much it lifts
local function hem(deg)
	for i = 2, #HEM do
		local p, q = HEM[i - 1], HEM[i]
		if deg <= q[1] then return H.mix(p[2], q[2], (deg - p[1]) / (q[1] - p[1])) end
	end
	return HEM[#HEM][2]
end
local function skin(deg, y, low)
	local out = 0.05 * math.min(1, (y - low) / 0.07 + 0.2)
	for i = 3, #HEM - 1, 2 do out -= 0.035 * math.max(0, 1 - math.abs(deg - HEM[i][1]) / 7) * math.clamp((7 - y) / 0.4, 0, 1) end -- a parting over each notch
	local p, lift = shell(deg, y, out), 0
	local far = 0
	for _, q in KICKS do
		local k = math.max(0, 1 - math.sqrt(((deg - q[1]) / q[4]) ^ 2 + ((y - q[2]) / q[5]) ^ 2)) ^ 1.25
		far, lift = far + q[3] * k, lift + q[6] * k
	end
	return p + V(p.X, 0, p.Z).Unit * far + V(0, lift, 0)
end
local slices = {}
for deg = 56, 304, 4 do
	local low, pts, core = hem(deg), {}, Vector3.zero
	for i = 0, 11 do table.insert(pts, skin(deg, 7.04 - 0.04 * i, low)) end -- down to 6.6: the kicks' tips are on this grid
	for i = 1, 3 do table.insert(pts, skin(deg, H.mix(6.6, low, i / 3), low)) end
	for i = 0, 2 do table.insert(pts, shell(deg, H.mix(low + 0.03, 7.04, i / 2), -0.24 + 0.07 * i)) end -- in to his jaw, so that you never see behind it
	for _, y in { 7.04, 6.8, low } do core += shell(deg, y, -0.03) / 3 end
	table.insert(slices, { cf = CF(core), pts = pts })
end
add(head, Sculpt.shape():loft(slices, 18), HAIR)
```

**The head** is a hull with one warp: the jaw climbs from the chin to the ear. There are no features. His shades, his cap and how he holds his head are the expression.

**The hair** is the part to study, because hair is where people go wrong most:

- It is **one skin** from temple to temple under the cap. The first version's petals were each a separate leaf stuck to the skull, and read as ears.
- `SHELL` is its shape by height. `HEM` is the cut edge, a list of heights by angle, up and down by about a tenth of a stud, so that the edge breaks into points. `skin` also pulls a shallow parting in over each notch.
- `KICKS` push the skin itself *out* into two small points at each back corner. Pushed out, there is no seam from any side.
- The kicks' tips are **on the grid** of points (every 4 degrees, every 0.04 studs). A tip that falls between points gets cut off flat.
- The last three points of each slice go back in to the jaw, so you never see behind it.
- Its length comes from four panels that agree. A fifth draws long spikes, and the version made from that was turned down.

## Shades and cap

```lua
------------------------------------------------ the shades: two black triangles, point to point
local shades = group("shades", CF(0, 6.76, -0.6), "head")
local function wrap(x, y, out) return V(x, y, -0.7 + 0.36 * x * x - out) end
for s = -1, 1, 2 do
	local lens = { { s * -0.01, 6.785 }, { s * 0.74, 6.99 }, { s * 0.36, 6.53 }, { s * -0.01, 6.735 } }
	add(shades, H.sheet(lens, wrap, { thick = 0.05, step = 5, rings = 3, centre = { s * 0.36, 6.76 } }), { color = rgb("060607"), ink = 0.007, inkColor = rgb("3A3A42"), crease = 30 })
	local function top(x) return H.mix(6.785, 6.99, x / 0.74) - 0.03 end
	local function bottom(x) return (x < 0.36 and H.mix(6.735, 6.53, x / 0.36) or H.mix(6.53, 6.99, (x - 0.36) / 0.38)) + 0.04 end
	for _, g in { { 0.2, 0.1 }, { 0.36, 0.045 } } do -- the light in them, leaning the same way in both
		local lean = s * 0.08
		local x0, x1 = g[1], g[1] + g[2]
		add(shades, H.sheet({ { s * (x0 + lean), top(x0 + lean) }, { s * (x1 + lean), top(x1 + lean) }, { s * (x1 - lean), bottom(x1 - lean) }, { s * (x0 - lean), bottom(x0 - lean) } },
			function(x, y, o) return wrap(x, y, o + 0.051) end, { thick = 0.006, step = 3, rings = 1 }), flat("34343C"))
	end
	add(shades, H.sweep({ V(s * 0.66, 6.95, -0.5), V(s * 0.545, 6.93, -0.27), V(s * 0.47, 6.9, 0) }, { 0.03, 0.035, 0.03 }, 6, { up = V(0, 1, 0), wide = 0.5, box = 4 }), flat("060607"))
end
```

Two triangles, wider than his head, meeting at a point. They are flat stock bent round the face (`H.sheet` through `wrap`), with a real edge. The slanted bars are the light *drawn* in the lenses of panel 02883, thin sheets that lean the same way in both. That is a drawn mark and not painted lighting: it belongs to the glasses.

```lua
------------------------------------------------ the cap: a high square crown, a long peak pulled down
local cap = group("cap", CF(0, 7.1, 0), "head")
cap.mat = MATTE
local CY, CZ = 7.02, -0.03
local function crown(a, t, out) -- a from the front, t from the band (0) to the button (1)
	local f = t * math.pi / 2
	local w, y = 0.605 * math.cos(f) ^ 0.62 + out, 0.93 * math.sin(f) ^ 0.96
	local k = H.boxy(a, 2.3)
	local front = math.max(0, math.cos(a)) ^ 2
	y += 0.2 * math.max(0, math.cos(a)) * (1 - t) ^ 1.5 -- the band climbs to the peak
	w += 0.02 * front * math.sin(f * 2) -- a stiff front panel
	return V(math.sin(a) * w * k, CY + y + out * t, CZ - math.cos(a) * w * k * 1.04)
end
local PANEL = math.rad(48)
local function panelled(a, t) -- the front panel stands a cloth's thickness proud of the rest
	local d = math.abs(a > math.pi and a - TAU or a)
	return d < PANEL and 0.022 * math.min(1, (1 - t) * 6) or 0
end
local rings, N = {}, 13
for i = 0, N do
	local t = i / N
	if i == N then rings[i + 1] = { cf = CF(crown(0, 1, 0)), rx = 0, ry = 0 } break end
	local pts = {}
	for j = 0, 59 do local a = j / 60 * TAU pts[j + 1] = crown(a, t, panelled(a, t)) end
	rings[i + 1] = { cf = CF(0, CY + 0.7 * t, CZ), pts = pts }
end
add(cap, Sculpt.shape():loft(rings, 60):paint(function(c) return math.abs(math.atan2(c.X, -(c.Z - CZ))) < PANEL and LIGHT or DARK end), { color = LIGHT, ink = 0.034, inkColor = INK, crease = 32 })
add(cap, Sculpt.shape():blob(CF(crown(0, 1, 0)) * A(math.pi / 2, 0, 0), 0.075, 0.075, 0.035, 12), { color = DARK, ink = 0.014, inkColor = INK })
local function bill(x, y, out) return V(x, 7.255 - 0.52 * x * x - 0.2 * y - 0.16 * y * y + out, CZ - 0.545 * math.sqrt(math.max(0, 1 - (x / 0.655) ^ 2)) - y) end
add(cap, H.sheet({ { -0.545, -0.06 }, { -0.565, 0.2 }, { -0.52, 0.42 }, { -0.41, 0.59 }, { -0.23, 0.68 }, { 0, 0.7 }, { 0.23, 0.68 }, { 0.41, 0.59 }, { 0.52, 0.42 }, { 0.565, 0.2 }, { 0.545, -0.06 } }, bill,
	{ thick = 0.055, step = 3, rings = 4, centre = { 0, 0.25 } }), { color = LIGHT, ink = 0.03, inkColor = INK, crease = 40 })
```

The crown is a hand-written surface: a front panel that stands a cloth's thickness proud of the rest and is painted the lighter grey, a band that climbs to the peak, a button on top. The peak is a sheet that bows down at its sides.

## Arms, sleeves, hands

```lua
------------------------------------------------ arms
for L, ctrl in ARMS do
	local s = L == "L" and -1 or 1
	local _, p, frames, arm = H.limb(group, add, "arm" .. L, "fore" .. L, "torso", ctrl, 3, 14,
		{ up = V(0, 0, -1), wide = { { 0, 1 }, { 0.62, 0.95 }, { 0.75, 1.04 }, { 1, 1.12 } }, deep = { { 0, 1 }, { 0.3, 1.06 }, { 0.5, 1 }, { 0.68, 1.1 }, { 1, 0.86 } }, box = { { 0, 2 }, { 0.3, 2.3 }, { 0.5, 2.05 }, { 0.75, 2.4 }, { 1, 2.6 } }, ball0 = true }, SKIN)
	-- the sleeve: square and stiff, wider at its mouth, a turned hem as thick as a finger
	local sp, sr, n = {}, {}, 17
	for i = 1, n do
		local t = (i - 1) / (n - 1)
		sp[i] = p[1]:Lerp(p[15], t) - V(0, 0.02, 0)
		sr[i] = H.keyed({ { 0, 0.225 }, { 0.3, 0.25 }, { 0.8, 0.282 }, { 0.83, 0.284 }, { 0.85, 0.31 }, { 1, 0.314 } }, t)
	end
	local long = (sp[n] - sp[1]).Magnitude
	add(arm, H.sweep(sp, sr, 26, { up = V(0, 0, -1), ball0 = true, deep = { { 0, 1 }, { 1, 0.92 } }, box = { { 0, 2.1 }, { 0.5, 2.6 }, { 1, 3 } }, folds = {
		{ s * 100, long * 0.05, s * 36, long * 0.6, 0.14, 0.035 }, { s * 118, long * 0.35, s * 160, long * 0.78, 0.13, 0.032 }, { s * -80, long * 0.1, s * -34, long * 0.72, 0.14, 0.035 },
	} }), SHIRT)
	local d = (sp[n] - sp[n - 1]).Unit
	add(arm, H.sweep({ sp[n] - d * 0.02, sp[n] + d * 0.006 }, { 0.262, 0.262 }, 24, { up = V(0, 0, -1), deep = 0.92, box = 3 }), flat("767988")) -- the dark of its mouth
	-- the hand
	local wrist, along = p[41], (p[41] - p[38]).Unit
	local hand = group("hand" .. L, CF(wrist), "fore" .. L)
```

- `H.limb` with `wide`, `deep` and `box` as *keys along the arm*: the forearm is wider and squarer near the wrist, rounder at the elbow. That is what keeps it from being a pipe.
- The sleeve is a second sweep over the first, covering about a third of the arm, wider at its mouth, squareness going from 2.1 to 3. The step in radius from 0.284 to 0.31 at 85% is a **turned hem**. Then a dark disc inside its mouth, so you look into a sleeve and not at a lid.
- Folds start at the shoulder and run towards the hem.

```lua
	if L == "L" then
		local at = wrist + along * 0.33
		local z = -BLADE
		local x = wrist - at
		x = (x - z * x:Dot(z)).Unit
		local grip = CFrame.fromMatrix(at, x, z:Cross(x), z)
		H.hand(add, hand, CFrame.fromMatrix(grip * V(0.36, 0.148, 0.02), -grip.ZVector, grip.YVector, grip.XVector), 1, { size = 1.2, skin = own, glove = GLOVE, spread = 0, curl = { { 58, 88, 55 }, { 60, 90, 55 }, { 62, 92, 55 }, { 64, 94, 55 } }, thumb = { 6, 62, 38 } })
		local hilt = grip * A(0, 0, math.pi / 2)
	else
		H.hand(add, hand, CFrame.lookAt(wrist, wrist + along, V(0.62, 0.1, -0.5)), -1, { size = 1.2, skin = own, glove = GLOVE, spread = 5, curl = { { 30, 38, 24 }, { 36, 44, 28 }, { 42, 50, 30 }, { 48, 52, 32 } }, thumb = { 34, 26, 26 } })
	end
	local q0, q1 = wrist - along * 0.15, wrist + along * 0.06
	add(hand, H.sweep({ q0, q0 + along * 0.015, q1 }, { 0.135, 0.156, 0.155 }, 14, { up = frames[41].UpVector, wide = 1.1, deep = 0.9, box = 2.6 }), GLOVE)
end
```

- `H.hand` does the joints. The left is a fist round a grip; the right is loose, with every finger bent a little more than the one before. Two hands doing the same thing is a mannequin.
- For the fist, the frame comes from the *blade's direction* and the wrist. The hand follows from what it holds.
- The gloves are an option of the same `H.hand`, fingers cut off, plus a band round the wrist.

## Legs and shoes

```lua
	------------------------------------------------ legs
	for _, L in { "L", "R" } do
		local s = L == "L" and -1 or 1
		local ctrl = {}
		for i, q in LEGS do ctrl[i] = { q[1] * s, q[2], q[3], q[4] } end
		local function hem(v) -- cut up over the shoe in front, down at the heel
			local f = math.clamp((0.62 - v.Y) / 0.5, 0, 1)
			return f > 0 and v + V(0, math.clamp(0.13 - v.Z, -0.55, 0.55) * 0.42 * f, 0) or v
		end
		local _, p = H.limb(group, function(g, shape, opts) g.mat = MATTE add(g, shape:warp(hem), opts) end, "leg" .. L, "shin" .. L, "hips", ctrl, 3, 24, {
			up = V(0, 0, -1), ball0 = true, box = { { 0, 2.1 }, { 0.4, 2.3 }, { 1, 2.5 } }, deep = { { 0, 1.03 }, { 0.4, 1.08 }, { 0.7, 1 }, { 1, 1.06 } }, wide = { { 0, 1 }, { 0.4, 0.96 }, { 1, 0.97 } },
			folds = { -- a few big ones: across the thigh, behind and round the knee, hanging to the hem
				{ s * -44, 0.25, s * 30, 0.95, 0.18, 0.035 }, { s * 58, 1.4, s * -24, 1.68, 0.14, 0.025 }, { 180, 1.4, s * 140, 1.8, 0.16, 0.03 },
				{ s * 34, 2.1, s * 24, 3.7, 0.19, 0.06 }, { s * -36, 2.2, s * -28, 3.7, 0.18, 0.055 }, { 180, 2.2, 176, 3.7, 0.2, 0.06 },
			} }, CLOTH)
		local ankle = p[#p - 8]
		local foot = group("foot" .. L, CF(ankle.X, 0.42, 0.1), "shin" .. L)
		local ft = CF(ankle.X, 0, -0.04)
		local function place(shape) return shape:place(ft, 1) end
		-- a clog: broad and low, two greys, three holes a side
		add(foot, place(H.loaf({ { 0.34, 0.19, 0.22, 0.08 }, { 0.22, 0.265, 0.38, 0.08 }, { -0.05, 0.29, 0.46, 0.08 }, { -0.33, 0.325, 0.39, 0.08 }, { -0.62, 0.345, 0.285, 0.08 }, { -0.88, 0.3, 0.2, 0.085 }, { -1.06, 0.2, 0.12, 0.095 }, { -1.13, 0.06, 0.045, 0.1 } }, 20, 2)):paint(function(c)
			return c.Z - ft.Z < -0.64 + 0.12 * math.abs((c.X - ft.X) / 0.34) and DARK or LIGHT
		end), { color = LIGHT, ink = 0.03, inkColor = INK, crease = 40 })
		add(foot, place(H.loaf({ { 0.39, 0.18, 0.105, 0, 4 }, { 0.29, 0.28, 0.11, 0, 4 }, { 0, 0.3, 0.11, 0, 4 }, { -0.33, 0.34, 0.11, 0, 4 }, { -0.63, 0.365, 0.11, 0, 4 }, { -0.9, 0.325, 0.11, 0.005, 4 }, { -1.1, 0.22, 0.105, 0.015, 4 }, { -1.18, 0.07, 0.08, 0.025, 4 } }, 14, 2)), { color = SOLE, ink = 0.024, inkColor = INK, crease = 40 })
		for side = -1, 1, 2 do
			for i = 0, 2 do
				local c = ft * V(side * (0.262 + i * 0.013), 0.34 - i * 0.038, -0.27 - i * 0.14)
				add(foot, Sculpt.shape():blob(CFrame.lookAt(c, c + V(side, 0.9, 0)) * A(math.pi / 2, 0, 0), 0.042, 0.042, 0.034, 8), flat("0A0A0C"))
			end
		end
	end
	return groups, V(2.4, 7.8, 1.6)
end
```

- One width to the knee, then the flare. The hem is cut by a warp, up over the shoe in front and down at the heel. A level hem looks like a pipe on a block.
- Folds: across the thigh, behind the knee, hanging to the hem. "A few big ones."
- The shoe is two `H.loaf`s, upper and sole, built at the origin and put in place.
- He stands with feet well apart and the blade out to one side, so there is a triangle of background on either side of him.

## Movement

```lua
------------------------------------------------------------------ movement
--[[ HOW BRO MOVES. He never hurries and never fidgets like a person who is waiting; he is only ever still or already gone.
Standing: weight on one hip, one hand in his pocket, the sword hanging; every so often the weight changes hips, he pushes
his shades up, tugs his cap or looks at something. He looks at you, not past you. Walking: long and loose, all in the hips, the
hand still in the pocket. Running: bent over with both arms left behind him (the Strife flash). Stopping: he sinks into it. The
sword swing is as it always was; his feet now stay on the floor under it. Beaten: down on a knee, the sword stood in the ground. ]]
local GAIT = {
	walk = 7.5, run = 15, stride = { 5.6, 10.5 }, lift = { 0.3, 0.75 }, bob = { 0.06, 0.15 }, sway = { 0.13, 0.04 }, twist = { 0.2, 0.13 },
	stance = { L = { -1.15, 0.34, 0.62 }, R = { 1.05, -0.3, -0.34 } }, track = { L = { -0.27, 0.05, 0.1 }, R = { 0.27, 0.05, -0.1 } },
	slack = 0.34, step = 0.32,
}
```

Again a paragraph about *him* comes first: "He never hurries and never fidgets like a person who is waiting; he is only ever still or already gone." Then the numbers for `H.walk` that say so. His habits (pushing up his shades, tugging the cap, rolling his neck) are key-framed moves in a table. `07-rig-pose-animation.md` goes through it.

## The checks a person needs that a creature doesn't

- Cover the hat and glasses. Is the head still a head, with a jaw?
- Turn him to the side. Does the shirt have a front and a back, or is he a plank?
- Look at him from behind. Hair, collar, sleeve hems and heels have to be finished there too.
- Do the clothes end somewhere, with an edge, or do they just change colour?
- Is there anything on the face that the comic doesn't draw?
