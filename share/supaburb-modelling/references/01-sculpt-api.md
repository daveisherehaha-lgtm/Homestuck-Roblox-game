# The Sculpt API, every function

Source: `src/client/Sculpt.luau` (snapshot: `code/client/Sculpt.luau`). It is 269 lines. Read it once in full; everything else rests on it.

`Sculpt` turns lists of rings into meshes with an ink outline. It runs on the client only.

## Space and units

- 1 unit = 1 stud. Sculpt at the real size in the game.
- Models **face -Z**. Up is +Y. The soles are at y = 0.
- +X is the character's own right hand, which is on the **viewer's left** when you look at them from the front.
- Angles round a body are easiest as "degrees from the front, + towards +X": `math.atan2(x, -z)`.

## The two halves

1. **Shapes** are plain tables of points and triangles. Making and changing them costs almost nothing and touches no Roblox objects.
2. **`Sculpt.build`** turns a list of shapes into two MeshParts: the body, and the ink. It is slow (it waits on Roblox), and the memory for it is limited. In the game you call it through `Carve` (below).

A shape has three fields, which you will need for tricks:
- `s.P`: the points (Vector3);
- `s.T`: the triangles, `{ a, b, c, c = Color3 or nil }`, with a, b and c being places in `P`;
- `s.core`: one "inside" point for each point.

**Cores are how it knows inside from outside.** You never choose the winding of a triangle. Before building, every triangle is turned to face away from the average of its three cores. For a ring, the core is the ring's centre, which is why lofts just work, and why some flat things don't (see `blob`).

## Making shapes

### `Sculpt.shape()`
An empty shape. All the methods below return the shape itself, so they chain:

```lua
Sculpt.shape():loft(rings, 32):warp(fn):paint(fn)
```

One shape can hold several lofts, blobs and tubes. They share options and ink colour, not vertices.

### `shape:loft(rings, n)`
The one everything else is made of. Joins cross-sections into a closed surface. `n` is the number of points round each ring (default 16).

A ring is a table:

| Field | Meaning |
|---|---|
| `cf` | CFrame. The ring lies in its **XY plane**, so its Z axis runs along the shape |
| `rx`, `ry` | radii along the frame's X and Y |
| `prof` | optional `fn(theta) -> scale`, multiplies both radii at that angle |
| `pts` | optional: the ring's own `n` points, in model space. Then `rx`, `ry` and `prof` are ignored, and `cf` is only the point inside |
| `col` | optional Color3 for the band from this ring to the next |

- `rx = 0, ry = 0` and no `pts` makes a **tip**: a single point. Use it to close an end smoothly.
- An end that isn't a tip is **capped** with a flat fan.
- `pts` must have exactly `n` entries, all rings starting at the same place and going the same way round, or the surface twists.
- Points go round as `cos(theta)` on X and `sin(theta)` on Y.

A four-sided blade, from Jack's sword:

```lua
local steel = {}
for i, b in { { 0.5, 0.17 }, { 2.6, 0.18 }, { 4.0, 0.17 }, { 4.6, 0.12 }, { 5.1, 0 } } do -- along, half width
	local c = grip * CF(0, 0.17 - b[2], -b[1])
	steel[i] = b[2] == 0 and { cf = c, rx = 0, ry = 0 } or { cf = c, pts = { c * V(0, b[2], 0), c * V(0.045, 0, 0), c * V(0, -b[2], 0), c * V(-0.045, 0, 0) } }
end
add(hand, Sculpt.shape():loft(steel, 4), { color = rgb("121214"), ink = 0.03, inkColor = rgb("7C7C84") })
```

Why it is good: a flat blade built from a round section would be a stick. Four points per ring with two of them close together gives an edge, a back and two faces. The `0.17 - b[2]` shift keeps the back straight and brings the edge up to meet it.

**Rings lying flat.** For a body you want rings round the Y axis, so turn the frame: `CF(0, y, z) * A(math.pi / 2, 0, 0)`. Then in `prof(theta)`: 0 is +X, 90 degrees is the back (+Z), and **the front is where `math.sin(theta)` is -1**. So `math.max(0, -math.sin(a))` means "only at the front". Droog's hat pinches its crown that way.

### `shape:blob(cf, rx, ry, rz, n, bias, prof, col)`
An ellipsoid along the frame's **Z axis**: radii `rx`, `ry`, half-length `rz`. `bias` above 0 fattens the -Z end into an egg. Use it for palms, knuckles, thumbs, eyes, buttons, feet.

It uses `math.max(6, math.floor(n * 0.6))` steps along its length, so `n = 8` to `10` is plenty for a finger and 14 to 20 for a palm.

**The trap:** never make it thin along its own axis. The cores are on the axis, so a disc with a tiny `rz` has no clear outside and comes out inside out. Lay the axis along the surface and make `ry` the thin one. From Clubs's eyes:

```lua
local at = face(s * 0.6, 2.42)
addH(head, Sculpt.shape():blob(CFrame.lookAt(at, at + outward(face, s * 0.6, 2.42)) * A(math.pi / 2, 0, 0), 0.1, 0.035, 0.12, 14), chalk)
```

`lookAt` points -Z out of the face; the quarter turn puts the *Y* axis along that line, so 0.035 is the thickness and 0.1 by 0.12 is the oval you see.

### `shape:tube(points, radii, n, flatten, cols)`
A tube through points with a radius at each. For limbs, horns, cap points, wires, seams, collars. `n` defaults to 10. `flatten` squashes the section (0.72 for a slipper, 0.35 for a rag). `cols` colours each segment, for stripes. A radius of 0 is a tip.

It carries its frame along from point to point so that the tube doesn't twist. You feed it from `spline` (toolkit), hardly ever by hand:

```lua
local p, r = spline(ctrl, 30)
Sculpt.shape():tube(p, r, 18, flat, stripes(#p, col[1], col[2], every))
```

## Changing shapes

### `shape:warp(fn)`
Moves every point: `fn(position) -> new position`. Bellies, brows, flat soles, hat brims, tilted heads, cut hems. This is where a lathe stops looking like a lathe.

It moves points and **not cores**. So a big warp (more than about the body's own radius) can carry a surface past its own core and turn it inside out. For moving a whole thing, use `place`.

A flat sole, from the Exiles' feet, is one line: `function(p) return V(p.X, math.max(p.Y, 0.01), p.Z) end`.

### `shape:place(cf, k)`
Scales by `k` about the origin, then moves by `cf`. Points and cores. `k` is not optional: pass 1. Used to build a thing in its own frame and then put it on the body (Bro's shoes; the harlequin's cap on somebody else's head).

### `shape:paint(fn)`
`fn(centre) -> Color3 or nil`, called once for each triangle. Hard edges, never a gradient. nil keeps the colour it had. Paint **after** warping if the colour goes by the final place.

Edges follow triangles, so **line the stripes up with the mesh**. The imp's cap band has 66 sides and 22 ribs, three columns to a rib, and the edges are clean. With 64 sides the same band has teeth.

### `shape:merge(other)`
Adds another shape's points and triangles to this one. Use it to put several pieces under one set of options (a palm and its claws).

## Building

### `Sculpt.build(list)`
`list` is `{ { shape, opts }, { shape, opts }, ... }`. Everything in the list that moves together becomes **one** mesh, and all its outlines **one** more. Returns:

```lua
{ body = MeshPart, offset = Vector3, ink = MeshPart or nil, inkOffset = Vector3 or nil }
```

A mesh is centred on itself, so `offset` is where its middle was in your space: put the part at `frame * CFrame.new(offset)`. The rig does this for you.

Options for each shape:

| Option | Default | Meaning |
|---|---|---|
| `color` | white | for triangles that weren't painted |
| `ink` | 0.06 | thickness of the outline in studs. 0 = none |
| `inkColor` | by itself | grey `70, 70, 76` for near-black things, else the colour at 55% |
| `facing` | none | one normal for the whole surface: lit evenly, so it reads as flat paper. Eyes, teeth, chalk lines |
| `crease` | 180 (smooth) | degrees: an edge sharper than this stays hard. 38 for metal, 44 to 60 for cloth and skin |
| `soft` | 0 | 0 to 1: how far the light is evened out. 0.06 to 0.25 for cloth and skin |

- The outline is the same surface pushed out along its smooth normals and turned inside out. So it is as wide as `ink` says at any size, and very thin pieces need a thin ink or they become all outline.
- `facing` only changes the lighting. The outline still follows the shape.
- If a shape has `crease` or `soft`, those normals are used and `facing` does nothing. Use one or the other.
- Bodies cast shadows; ink doesn't. Neither collides, can be touched, or is hit by rays.
- Every part is SmoothPlastic with its colours on the faces. A group can ask for another material (`g.mat`, see the toolkit).
- It throws "no EditableMesh" when the client's memory for unfinished meshes is used up, or when the place has "Allow Mesh / Image APIs" switched off.

### `Carve(list)`: use this one
`src/client/Carve.luau` takes the same list and returns the same table, but builds at most four at once and waits and tries again (60 tries) when there is no room.

```lua
local Carve = require(script.Parent.Carve)
local built = Carve({ { shape, { color = rgb("0B0B0D"), ink = 0.05 } } })
```

It exists because a client can hold about seven unfinished meshes. Before it, the eighth thing being built was refused, and stayed missing for the whole visit.

### `Sculpt.darker(c, k)`
The colour with each channel times `k`. The house's ink for coloured parts is `darker(c, 0.7)`.

### `Sculpt.V`, `Sculpt.CF`, `Sculpt.TAU`
Short names: `Vector3.new`, `CFrame.new`, two pi. Most files define their own at the top:

```lua
local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
```

The rest of this guide uses those names without saying so again.

## Counting triangles before you build

For R rings of n points: `2 * n * (R - 1)` for the sides, `n` for each flat cap, and a tip end costs `n` instead of `2 * n`. Double everything that has ink.

| Shape | Triangles without ink |
|---|---|
| lathe, 12 rings of 48, tips at both ends | 48 × (2 × 11 - 2) = 960 |
| `blob` with n = 16 | 16 × 16 = 256 |
| `blob` with n = 10 | 10 × 10 = 100 |
| limb of 41 points, 14 sides, before its ball joint | 14 × 80 = 1,120 |
| `slab` with 5 corners | 20 |

One mesh holds at most **20,000 triangles**. A joint that needs more has to be split into two groups at the same joint (the Black King's shawl is a mesh of its own for that reason).
