# Maps, landscapes and props

Main sources: `code/client/Moons.luau` (the kit, and Prospit and Derse), `code/client/Alternia.luau` (skies, land and the trolls' hives), `code/client/TrollLands.luau` (ten Lands on the same kit), `code/shared/Sets.luau` (server parts), `code/server/TrollGrounds.luau` (the solid half). In the repo, `Homes`, `Houses`, `Shores` and `Veil` in `src/client` carry on with it.

## What went wrong before

The project's own audit graded the old Lands C and D for four reasons, which are the four to look for in yours:

1. **Broken skies:** flat discs in burnt-out neon with black gaps between them.
2. **The same square floor** everywhere, 230 by 230, with a ruler-straight edge and nothing drawn on it.
3. **Too dark to read.**
4. **Too empty.**

And the plan that fixed all of them: a painted sky and a sculpted land **from that Land's own panels**, ground drawn up to the edge of the fight and past it, no straight edge in sight, and **one clear landmark ahead of where you land.** Fighting space, walls and cover stay the same size, so that balance doesn't move.

## Method

1. **Panels** (step 1 in `SKILL.md`). For a place you want one wide panel above all: it gives you sky, horizon, ground and landmark together.
2. **Write what each panel shows,** a line each, in the file's header. `TrollLands.luau` starts with ten of them, such as: maroon sky, flat-footed purple cloud, black fangs of rock standing in a bright red sea.
3. **Name the three things** that make it this place and no other. The sky's colour and the way its strokes go is usually one of them.
4. **Sky first,** then land, then landmark, then what stands between, then cover on the floor.
5. **Look from the landing,** at a player's eye height, before anything else. That is the picture everybody gets. Then turn round on the spot, and walk to the edges.

## Two halves: solid on the server, seen on the client

The server puts down **plain solid stones**. Each player's own machine dresses them as the real thing. That keeps cover and collisions the same for everyone, and the game still works where meshes aren't allowed: you just see the stones.

Server side:

```lua
K.dressed(realm, piece, cf, h, p, fn)
```

`fn(m)` puts the plain parts into model `m`. `cf` is where the piece stands (its middle, on the floor), `h` how tall it should be. The model gets the tag `MoonPiece` and the attributes `Realm`, `Piece` and `H`. A whole prop from `TrollGrounds.luau`, the black fangs of the Land of Pulse and Haze:

```lua
local function ahead(cf, out) -- a spot right in front of what stands at the far end
	local rel = cf.Position - out.center
	return rel.Z < -70 and math.abs(rel.X) < 45
end
local function far(cf, out) return (cf.Position - out.center).Magnitude > 80 end
local function any(rng) return A(0, rng:NextNumber(0, 6.3), 0) end
local function pillar(piece, cf, h, w, color, p) put(piece, cf, h, p, function(m) slab(V(w * h, h * 0.86, w * h), cf * CF(0, h * 0.43, 0), color, m) end) end

function G.props.pulse(cf, rng, p, out)
	if ahead(cf, out) then return end
	pillar("fang" .. rng:NextInteger(1, 2), cf * any(rng), far(cf, out) and rng:NextNumber(12, 22) or rng:NextNumber(8, 13), 0.34, "2C282C", p)
end
```

- `put` is that file's own `K.dressed("alternia", ...)`: its pieces and the kit's hives are all in one realm.
- `ahead(cf, out)` keeps the view to the landmark clear.
- Far ones are bigger than near ones.
- The solid column is slimmer than the fang (0.34 of its height), so nobody bumps into air.

Client side, `Moons.luau` looks for the tag within 700 studs of the camera, hides the plain parts (they stay solid) and stands the sculpted piece there. You write the piece:

```lua
for i = 1, 2 do
	MAKE["fang" .. i] = function(k)
		local rng, c = Random.new(i * 5), { "2C282C", "1C191C", "3A363A", "242024" }
		k:spike(CF(0, -1, 0), 6, 27, 5, c, 4, 3, rng, 0.8)
		k:spike(CF(-5, -1, 1), 4.6, 17, 5, c, -3, 3, rng, 0.8)
		k:spike(CF(5, -1, 2), 4, 12, 4, c, 3, 2, rng, 0.8)
		if i == 2 then k:spike(CF(1, -1, -5), 3.4, 9, 4, c, 0, 2, rng, 0.8) end
		return V(22, 26, 16)
	end
end
```

A piece is `MAKE.name = function(k) ... return V(width, height, depth) end`. **It stands on the origin with its front to -Z,** and the returned size is the size you drew it at. The *height* matters most: the piece is scaled by `H / size.Y`. Get it wrong and everything is the wrong size.

Each piece is built once and cloned after. So a skyline of a hundred towers is five meshes.

## The kit

`k` is a kit: a shape that you add flat faces to. Every face has its own corners, so **every edge stays hard**, which is right for buildings and rocks. Map pieces have no ink. The colours do that work.

From `Moons.luau`:

| Call | What you get |
|---|---|
| `k:face(core, col, ...)` | a flat convex shape through any number of points, seen from the side **away from** `core` |
| `k:box(cf, w, h, d, col, k, top)` | a box standing **on** `cf`. `k` tapers it; `top` colours the lid, `false` = none |
| `k:pyr(cf, r, h, n, col, col2)` | a pointed roof with n sides, two colours in turn |
| `k:round(cf, list, n)` | a turned shape from `{ height, radius, colour of the band above }` |
| `k:gable(cf, w, h, d, col, roof)` | a pitched roof |
| `k:lancet`, `k:window`, `k:strip` | things lying on a wall that faces -Z |
| `k:four(cf, fn)` | does `fn` on all four sides |
| `k:pinnacle`, `k:needle`, `k:finial`, `k:spire` | Prospit and Derse's stonework |
| `k:glow(fn)` | whatever `fn` draws gives off its own light |

`k.s` is the shape itself, so `k.s:blob(...)`, `k.s:tube(...)` and `k.s:loft(...)` work too. `k.c` is the realm's own colours.

From `Alternia.luau`:

| Call | What you get |
|---|---|
| `k:blk(x, y, z, w, h, d, o)` | a hive block: `o.arch`, `o.t` (how wide its top is), `o.lean`, `o.turn`, `o.plain`. Returns its front |
| `k:prism(cf, pts, d, col, side, back)` | any flat outline pushed back by d |
| `k:win(f, x, y, s, col)` | a round lit window on a front |
| `k:sail(col, ...)` | cloth pulled tight between corners |
| `k:pole`, `k:mill` | poles, windmills |

In these, **x runs to the right as you look at the front**, so you can copy from the panel. (The model's own +X is on your left, and the kit turns it round for you.) This is where mirror-image mistakes come from: check the first piece against the panel.

From `TrollLands.luau`: `k:spike` (rock or crystal, leaning towards its tip), `k:wave`, `k:star`, `k:flow` and `k:ribbon` (lines lying on the floor), `k:oval`, `k:arc` and `k:rose` (in the sky).

## Painting a sky

The sky is flat shapes on the inside of a ball of radius 1000. A place on it is `{ heading, height }` in degrees: heading 0 is straight ahead of the landing, right is positive, height 0 is the horizon. Smaller `r` is nearer, so it is painted on top.

| Call | What you get |
|---|---|
| `k:grade(bands, amp, seed, from)` | the sky itself: `{ top edge, colour }` from the horizon up. Every edge is a wave of height `amp`. The last band goes to 90 |
| `k:bands(rng, r, n, e0, e1, cols, w)` | n long flat streaks scattered between two heights |
| `k:band(r, h, e, len, w, col, seed)` | one of them |
| `k:puff(r, h, e, s, col, rng)` | a heaped cloud with a flat foot |
| `k:curl(r, h, e, s, col, side)` | a wisp ending in a curl |
| `k:stroke(r, h, e, pts, col)` | a brush line through `{ x, y, width }` in degrees |
| `k:patch(r, col, ...)` | any convex shape. Here `col` is a Color3; the others take a hex string |
| `k:ridge(r, e, amp, col, seed, shape)` | land far away against the sky |
| `k:stars`, `k:moons`, `k:crescent`, `k:falling` | what they say |

A whole sky, the one over Karkat's hive:

```lua
function SKY.karkat(k, rng)
	k:grade({ { 7, "642470" }, { 15, "541E64" }, { 26, "3E1A5A" }, { 90, "241552" } }, 1.6, 0)
	k:bands(rng, 985, 26, 8, 62, { "3A1A58", "4C1E62", "1C1048", "56205F" }, 2.2)
	for i, q in { { -52, 34, 2.4, 1 }, { 8, 58, 2.6, -1 }, { 50, 20, 1.8, -1 }, { -22, 16, 1.5, 1 }, { 95, 36, 2.6, 1 }, { -110, 26, 2.4, -1 }, { 160, 40, 2.8, 1 }, { 200, 20, 2, -1 } } do k:curl(960 - i, q[1], q[2], q[3], "7A0A26", q[4]) end
	k:moons({ -27, 41, 8 }, { 27, 30, 3.4 })
	k:ridge(930, 1.5, 1.6, "1C4426", 1) k:ridge(925, 0, 1.2, "245A2E", 4)
end
```

Read it as layers from the back: four bands going up from plum to dark blue; 26 streaks in four close colours; eight dark red curls, big ones overhead and small ones low; two moons; two green ridges to hide the join with the ground.

What makes a sky work:
- **Close colours in the big bands, one strong colour in the shapes.** Loud everywhere is mud.
- Clouds get **smaller and flatter towards the horizon.** That is what gives depth.
- Something in every direction. People turn round.
- A ridge at the bottom, always.
- Don't mix in Roblox's own sun and stars. The sky belongs to the Land.

## The ground

`k:land(height, colour, reach)` runs from the edge of the fighting floor (a square, 115 studs from the middle) out to the horizon. `height(x, z, d)` and `colour(x, z, y, d)` are functions you write; `d` is the distance from the middle.

```lua
function LAND.karkat(k)
	local a, b = hex("22502A"), hex("2A5E32")
	k:land(function(x, z, d) return rise(140, 420, d) * (14 + 26 * noise(x, z, 0.006)) end, function(x, z, y, d) return d // 52 % 2 == 0 and a or b end)
	for i, r in { 100, 74, 46 } do k:mark(0, 0, r - 13, r, "2A5E32", 0.06 + i * 0.01, 0.03) end
end
```

- `rise(a, b, x)` goes smoothly from 0 to 1 between a and b. Multiply by it and the ground **starts flat at the floor's edge** and climbs further out. Without it there is a step or a wall at 115 studs.
- `noise(x, z, scale, seed)`: 0.006 makes hills, 0.02 patches.
- Colours are **flat patches with edges**: stripes by distance, or two colours by the sign of a noise. No blends.

`k:mark(x, z, r0, r1, col, y, wob)` draws a ring or a patch on the floor. Each one needs its own `y`, a hundredth or so above the last, or they flicker. Marks near the middle have to stay quiet: players must see warning circles on top of them.

Drop the far ground away instead of raising it (`-rise(...)`) and you have an island, a cliff or a sea. Pulse and Haze does it at 142 studs, with noise in the distance so that the shore wanders:

```lua
function LAND.lopah(k)
	local r1, r2, a, b, c = hex("F00808"), hex("C80404"), hex("2E282C"), hex("231E22"), hex("3A2024")
	k:land(function(x, z, d) return -rise(-14, 12, d - 142 - 34 * noise(x, z, 0.013, 3)) * 9 end, function(x, z, y, d)
		if y < -7.4 then return noise(x, z, 0.011, 2) > 0.45 and r2 or r1 end
		return y < -2 and c or noise(x, z, 0.03) > 0 and a or b
	end)
	for i, q in { { -52, 34, 34 }, { 48, -20, 38 }, { 16, 70, 26 }, { -62, -50, 28 }, { 72, 60, 24 }, { -8, -36, 24 } } do k:mark(q[1], q[2], 0, q[3], i % 2 == 0 and "2A2428" or "3A3036", 0.04 + i * 0.006, 0.16) end
	for i, q in { { -70, 10, 1.1, 92, 5 }, { 64, 22, 1.9, 104, 6 }, { -30, 88, 0.2, 110, 4 }, { 40, -78, -0.2, 96, 5 }, { 96, -50, 1.4, 76, 5 }, { -98, -66, 1.7, 80, 5 }, { 18, -28, 0.7, 60, 2.6 }, { -26, 36, -0.8, 54, 2.6 } } do -- the pulse, coming up through it
		k:flow(q[1], q[2], q[3], q[4], q[5] * 1.8, "6A0A10", 0.09, i)
		k:flow(q[1], q[2], q[3], q[4], q[5], "F00A0A", 0.11, i)
	end
end
```

## Between the floor and the sky

A third function scatters pieces round the outside. It gets `put(piece, cf, k)`, `at(heading, distance, y)` (a place out there, facing the fight) and `rng`:

```lua
function FAR.lopah(put, at, rng)
	ring(rng, 30, 150, 240, function(h, d, i) put("fang" .. i % 2 + 1, at(h, d, -10) * A(0, i, 0), rng:NextNumber(0.8, 2)) end, 16)
	ring(rng, 26, 280, 620, function(h, d, i) put("fang" .. i % 2 + 1, at(h, d, -10) * A(0, i * 2, 0), rng:NextNumber(2, 4.4)) end, 8)
end
```

`ring(rng, n, r0, r1, fn, skipAhead)` places n of them all round, uneven, and leaves out `skipAhead` degrees either side of straight ahead. Use two rings, near and small, far and large. Leave the view to the landmark open.

Then register everything, in this order, at the end of the file:

```lua
Alternia.register(MAKE)
for name, paint in SKY do Alternia.paint(name, paint, LAND[name], FAR[name]) end
```

`Alternia.register` also puts each colour through the chart in `Paint`, so inside these functions **you write the panel's own colours**. The one exception is what you draw inside `k:glow`: that goes through `Paint.glowing` by hand (`shine(code)` in `TrollLands.luau`).

## The landmark

One big thing straight ahead, with a silhouette you could draw from memory. For the trolls it is their hive. Build it the way you'd build a character: masses first, then what breaks the outline (sails, poles, a slide, an umbrella), then windows. `MAKE.hive_karkat` and `MAKE.hive_gamzee` in `Alternia.luau` are short enough to read whole.

Blocks that lean, bulge and don't line up look built by a troll. Blocks in a straight stack look like a tower of boxes.

## Cover and props on the floor

- Cover is as big as what it replaces. Not bigger, not smaller.
- Two or three shapes of each prop, turned and scaled at random, are enough. One shape repeated is a pattern.
- Keep them away from the landing, the doors and the line to the landmark.
- Things people have to notice (a gate, a chest, a button) have to stand out in shape and in colour. Scenery may not look like them.
- Where a piece has a hole or an arch, the solid stand-in has one too, or people walk into glass.

**Small objects** (what the alchemiter makes, finds, card pictures) aren't meshes. `src/shared/Things.luau` and `Keepsakes.luau` build them from lists of simple parts, about two studs across:

`{ shape, size x, y, z, place x, y, z, colour, turn x, y, z, material, tilt }`

`"b"` is a block, `"s"` a ball, `"c"` a cylinder and `"w"` a wedge. At that size three to twelve parts are usually enough. The outline carries it, so exaggerate it.

## Light

Each place has a line in `LOOK` in `src/client/Arena.luau`: exposure, brightness, time, ambient, air and grade. **Painted Lands use flat light** (little haze, no exposure), because the paint has the light in it already. Set the light first and judge colours after. A different light makes every colour wrong at once.

## When a place is finished

- From the landing it looks like the panel. Put them side by side.
- There is no direction in which you see an edge, a gap or a repeat.
- You can see enemies, warnings and other players against the ground everywhere, on the darkest patch and the brightest.
- It is inside the budget in `10-performance.md`, counted from the landing and while walking.
- With meshes switched off it is still playable.
- A bot or a person has fought a whole floor there without getting stuck.
