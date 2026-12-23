---
name: supaburb-sculpt
description: How to sculpt SUPABURB characters and creatures (code-built EditableMesh models in src/client/Underlings.luau) to the standard of the approved Jack Noir, imp, ogre, basilisk and lich models. Use this whenever you make, rebuild, fix or review any character, enemy, boss, NPC or creature model in SUPABURB, including the Midnight Crew, the Felt, Lil Cal, Squarewave and Sawtooth, denizens, carapacians, Doc Scratch, the Condesce and Lord English. Also use it when someone says a model looks generic, off-model, wrong or "not like the others", or asks to match the comic.
---

# Sculpting SUPABURB characters

SUPABURB's creatures are built in code, not imported. Each is a set of lofted shapes (`client/Sculpt.luau`) merged into one mesh plus one ink-outline mesh per joint, rigged with Motor6Ds and posed every frame (`client/Underlings.luau`). The approved models are the bar: **Jack Noir**, the **imps**, **ogres**, **basilisks** and **liches**. Anything new must stand next to them and not look worse.

Read `SCULPT_STANDARD.md` (repo root) before starting. It records what makes those models work and how an earlier batch (the first Midnight Crew) went wrong. This skill is the method that fixes it.

## Why models go wrong

The failure is rarely the polygon count. It comes from building the simplest shape that fits measured proportions:
- a body that is one capsule;
- arms tucked away;
- clothes drawn as flat lines;
- the same hat helper reused for everyone;
- a stiff upright stance.

Every one of those choices saved effort, and together they made placeholders. The owners can tell at a glance, so the method below is built to force design decisions before any code is written.

## The method

Work on **two characters at a time**, never more. That is few enough to compare each one properly against panels and benchmarks before moving on.

### 1. Gather the panels

Find full-length, face and action panels for each character. Their files are at:

`https://storage.homestuck.com/story/homestuck/media/images/panels/<act>/<file>.gif`

To find the pages, search the comic page lists for the character's name. Download them into a scratch folder; `references/` is gitignored and holds comparison sheets.

The tools in `scripts/` are PowerShell, with no other dependencies:
- **`scripts/sheet.ps1 <dir> <out.png> [cols] [cellW]`** tiles every gif, png and jpg in a folder into one labelled sheet, so you can see the panels side by side.
- **`scripts/zoom.ps1 <panel> <x> <y> <w> <h> <scale> <out.png>`** blows a region up with hard pixels, for measuring and for reading small details. The details matter: Droog's buttons turned out to be hearts, not diamonds, and Clubs carries a hooked crowbar.

### 2. Measure

Take one clean full-length panel, front or three-quarter. In pixels, from sole to crown, record:
- the height of each mass: hat, head, body or coat, legs;
- the width of each mass at its widest, as a share of total height;
- where the eyes, mouth, buttons and collar sit.

Convert to studs at the character's in-game height (an imp is about kid height; Jack is about 10.7 studs to his cap tip). Write the numbers and panel names into the character's header comment, the way the existing sculpts do.

### 3. Design pass (write it down before code)

For each character, answer these in the header comment:
- **Signature shapes:** the 3 to 5 shapes that make them recognisable in silhouette. Examples: Clubs is a wide head bulb overhanging a flared coat; Droog has a pinched crown with a brim curled up hard at the sides.
- **Silhouette breaks:** what sticks out past the body and leaves background showing. Think limbs held away from the body, a prop, hat points, wings, an elbow out.
- **Asymmetry:** what differs left to right. Think one hand in a pocket, a scar, a tilted hat, rags on one shoulder.
- **Attitude:** their rest pose from the panels. Do they slouch, hunch, hover, crouch, or does the head hang forward?
- **Face:** canon features at a size that reads at game distance.
- **Prop:** anything canon gives them that suits Roblox. Leave out cigarettes and real-world gore.

If two characters' answers come out alike, you have not looked hard enough at the panels.

### 4. Build to the standard

- **Separate masses.** The head, body or coat, shoulders, each limb, the hands, feet, hat and props are each their own volume. The approved models read well because their parts overlap and stand off each other.
- **Clothing in relief.** Lapels, collars, cuffs, pocket flaps, ties and buttons are real slabs standing off the body (`slab`). Put the comic's white line along the slab's edge. A flat painted line vanishes from the side and reads as a sticker.
- **No painted lighting.** The comic's white rim-light crescent is a 2D lighting convention. Painted onto a 3D body it turns into glare with jagged edges. Follow Jack: black shell, grey ink outline (`ink = 0.05`), and white only for drawn marks (eyes, teeth, scars, seams). Use colour only where canon has it.
- **Each look is its own.** Geometry helpers are fine (a spline tube, a lofted slab, a ring). Look helpers shared between characters (one hat function, one hand, one shoe) bring back the template problem. Write each hat crown and brim with its own numbers.
- **Built-in rest pose.** Put the lean, head tilt and limb positions into the rest geometry. The pose functions animate relative to it, so the attitude carries into idle and walk.
- **Performance.** Keep the triangle count at or below Jack's. Everything in one joint group merges into one body mesh and one ink mesh, so detail costs triangles, not parts. Templates are built once and cloned.

### 5. Compare in Studio, then fix

Rebuild, then put the new pair on a plain stage between Jack and an imp (the snippet is below). Capture these views:
- front, at game distance;
- three-quarter;
- a close-up of each face.

Then make a sheet with the panels next to the Studio shots, and check them against each other:
- **Silhouette:** would you name him from a black shape alone?
- **Proportions:** do they match the measurements?
- **Details:** is every canon detail there, the right shape, the right count?
- **Reads as finished:** does it look as finished as Jack does next to it?

Fix and repeat until the answer to all of them is yes. Then check in a live fight that the new body spawns on the floor at the right scale, that its attack and death poses work, and that the console has no errors. Show the owner the comparison sheet before starting the next pair.

## The toolkit (in `client/Underlings.luau`)

| Helper | What it gives you |
|---|---|
| `lathe(profile, squash, n, z, k)` | A body of revolution from `{ {y, radius} }`: depth = radius × squash. `k` > 2 squares the section off (Jack's coat is 2.8). |
| `skin(profile, d, k, z)` / `frontZ` | A point on a lathe's front at (x, y), for placing things on it. |
| `outward(surf, x, y)` | The surface normal there. |
| `slab(add, g, surf, pts, thick, opts, lines, centre)` | Clothing standing off the body. The outline must be star-shaped round `centre`; split a concave lapel into pieces or pick a centre that sees every point. `lines = { {from, to} }` draws the white edge. |
| `spline(ctrl, n)` + `link(...)` / `limb(group, add, up, down, parent, ctrl, opts)` | Jack's limbs: one smooth tube through `{x, y, z, radius}` points, cut into upper and lower halves that bend on a ball joint. |
| `drape(...)` | Cloth hanging on a body with a cut hem (Jack's rags). |
| `eye(face, s, x0, x1, y0, y1, tall, deep)` | A slanted leaf of an eye laid on a face. |
| `hring(pv, y, rx, rz, prof)` | A flat ring in a hat's frame `pv`. Loft rings for a brim (inner, outer, outer, inner) or a crown; warp the result to curl the brim or crease the crown. |
| `hatLine`, `chalkLine`, `curve`, `tubeOf` | White lines and tubes. |
| `shoe(...)`, `fist(...)` | A carapacian's oval foot and a fist round a grip. Use them only for characters canon draws with those exact parts. |

Every group's `add(g, shape, opts)` takes:
- `color` for the shape;
- `ink` for the outline thickness;
- `facing = PAPER` for flat white marks that should light evenly.

To tilt a whole head, warp each of its shapes about the neck. The crew sculpts do this with `addH`.

## Gotchas

- **Build through `client/Carve`, never `Sculpt.build` itself.** A client can hold about seven unfinished meshes. `Carve(list)` takes the same list and waits for room.
- **Thin discs.** A blob whose thin dimension lies along its own axis renders inside out, because Sculpt faces triangles away from the axis. Lay the disc's axis along the surface: `CFrame.lookAt(p, p + normal) * CFrame.Angles(math.pi / 2, 0, 0)`, with the thin radius as `ry`.
- **Asymmetric-looking faces.** The pose loop runs in Edit mode too, so heads turn on their idle. A face that looks asymmetric in a screenshot may just be mid-turn. Take two shots before assuming a bug.
- **Edit is wiped on rebuild.** Every rebuild replaces the place. Recreate the stage each time: save, close, build, open.
- **Mute every test.** The owner watches videos while you work.
- **Never edit scripts in Studio.** `src/` is the source of truth.
- **Keep the approved models as they are.** Don't touch Jack, imp, ogre, basilisk, lich or `Sculpt.luau` unless the owner asks.

## Stage snippet (Studio MCP, Edit datamodel)

```lua
local U = require(game.StarterPlayer.StarterPlayerScripts.Client.Underlings)
local stage = Instance.new("Model") stage.Name = "Stage" stage.Parent = workspace
local function P(size, cf, col)
	local p = Instance.new("Part") p.Anchored = true p.Size = size p.CFrame = cf
	p.Color = Color3.fromHex(col) p.Material = Enum.Material.SmoothPlastic p.Parent = stage
end
P(Vector3.new(80, 1, 40), CFrame.new(0, 999.5, 0), "E8E8EC") -- floor
P(Vector3.new(80, 40, 1), CFrame.new(0, 1020, 12), "C8C8CC") -- wall behind
game.Lighting.ClockTime = 14
for _, k in { { "jacknoir", 13 }, { "imp", 7.5 }, { "NEW_A", 3 }, { "NEW_B", -2 } } do
	local m = U.new(k[1], 1)
	m.Name = k[1] m:PivotTo(CFrame.new(k[2], 1000, 0)) m.Parent = stage
	task.wait()
end
```

Models face -Z. Put the camera at -Z looking +Z; the viewer's left is the model's +X, which is its right hand. For example, front at game distance: camera `[1, 1005.5, -10]` looking at `[1, 1004.3, 0]`.

## Recording the work

- **Header comment:** each character's header lists the panels it was measured from and the design answers.
- **HANDOFF.md:** say what you checked in Studio and what you didn't.
- **Commit message:** say what you checked in Studio.

## Humans

For any human, read section 5 of `SCULPT_STANDARD.md` first, build with `client/Human.luau`, and read the header of `client/HumanBroRevised.luau` (approved; `client/HumanBro.luau` was turned down, so don't copy it). Effects come from `client/Ink.luau`. Look at the result in the showcase (lobby, F4) and in a real fight.
