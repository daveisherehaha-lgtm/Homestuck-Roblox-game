# Gotchas

What you see, why, and what to do. Every one of these happened here, or is a direct result of how the code works.

## Shapes

| You see | Why | Do |
|---|---|---|
| a flat disc is black, or you look through it | a `blob` thin along its own axis: its core is in the plane of the disc, so there is no outside | lay the axis along the surface: `CFrame.lookAt(p, p + normal) * CFrame.Angles(math.pi / 2, 0, 0)`, with the thin radius as `ry`. Or use `disc` |
| part of a surface is inside out after a warp | `warp` moves points, not cores | smaller warp, `place` for whole things, or build it nearer to its final shape |
| a loft twists like a sweet wrapper | the rings' points start at different places or go round different ways | same start, same direction, exactly `n` points in every `pts` |
| a cloth with an inside shows the wrong side | the lining's cores are on the wrong side of it | the lining needs cores *outside* it. `Robots.luau`'s `sheet` does it for you |
| a slab folds over itself | its outline isn't star-shaped round `centre` | another centre, or two slabs |
| a slab cuts through the chest | too wide for flat pieces | `plate` |
| a hem or a flat bottom has gone round | `smooth` over a corner, or rings too far apart there | two rings 0.02 apart at the corner |
| stripes have teeth | paint follows triangles | make the number of sides a multiple of the stripes (66 sides, 22 ribs) |
| a tip of hair or cloth is cut off square | the tip falls between two points | move it onto the grid, or add a row there |
| numbers or letters read backwards | written in model space, where +X is the viewer's left | flip x. The reader's right is the wearer's left |
| flicker between two surfaces | they lie in one plane | a hundredth of a stud apart |
| a mark sinks into the head | placed with another profile or `z` than the lathe's | the same profile, squash, `k` and `z` for both |

## Building

| You see | Why | Do |
|---|---|---|
| "no EditableMesh", or one model is missing for the whole visit | the client holds about seven unfinished meshes | `Carve(list)`, never `Sculpt.build` |
| plain blocks where characters should be | mesh APIs are off in that place's settings | Game Settings, Security, "Allow Mesh / Image APIs". Only the owner changes a published place |
| a group won't build | more than 20,000 triangles in one mesh | two groups on one joint |
| it is there on the second try and not the first | something is used before the build is done. `Carve` and `U.new` wait | `task.spawn`, or build ahead |
| a window with a model in it is empty | sculpted bodies in a ViewportFrame need a WorldModel round them | put a `WorldModel` in the frame, the model in that |
| changes don't show | Studio runs the old build | close it, build, open again. Edit mode's stage is gone each time |

## Look

| You see | Why | Do |
|---|---|---|
| plastic glare with torn edges | painted rim light | take it out, model the edge |
| black shape without edges | black ink on black | leave `inkColor` out and it picks grey |
| folds you made don't show | `soft` too high | 0.05 to 0.25 |
| wet-looking trousers | SmoothPlastic's highlight | `mat = Enum.Material.Rubber` |
| glass is black | `Glass` under these skies | plastic with Transparency |
| a whole Land is white, or its colours burn | neon written as the panel's colour | `Paint.glowing` |
| a Land is muddy | charts applied twice, or haze on a painted Land | once; the flat light the painted Lands use |
| a white line vanishes on neon | bloom | 7E7E82 |
| it looks right on the stage and wrong in the lobby | another light | judge it where it will be seen |
| a hole in clothing where the arm goes in | the coat ends before the arm's first ring | start the arm inside the body |

## Pose and motion

| You see | Why | Do |
|---|---|---|
| leans back when it should lean forward | + tips a body back and swings a hanging limb forward | see the table of signs in `07` |
| knee bends the wrong way | knees take -x | |
| the face looks crooked in a screenshot | the pose loop runs in Edit mode; the head is mid-turn | take a second shot before "fixing" it |
| the hand comes out of the pocket when he walks | the arm still swings | hold that arm at zero, as Droog's is |
| the dead sink into the floor or hang above it | the death pose wasn't checked against the hat or the head | look from the side, move `body` up or down |
| a limb pops when it bends | built perfectly straight, or no ball at the joint | a slight bend at rest; `limb` or `link` |
| feet slide | legs on a sine, on a person | `H.walk` and `H.legs` |
| nothing moves far away | more than 220 studs from the camera | correct |
| a prop pokes through a cloak or the floor | only seen from the front | side and back, through the whole attack |

## In the game

| You see | Why | Do |
|---|---|---|
| it stands in the floor or floats | the body is placed by the server root's size and hip height | soles at y = 0; check the server model's `HipHeight` |
| a warning circle floats above the ground | it was put at the wrong height | check one attack of each kind against the floor |
| the sculpt is there, and so is the old block body | another kind's name | `Kind` on the server's model = the name in `U.NAME` |
| a map piece is far too big or small | the size the piece returns doesn't match how it was drawn | the height in `return V(w, h, d)` is what it is scaled by |
| a hive is mirrored | x to the right in Alternia's kit, model +X to the left | check against the panel |
| people get stuck on air | the solid stand-in is wider than the piece | slimmer stand-in |
| `AlwaysOnTop` labels are missing in a screenshot | the MCP's capture leaves them out | look in Studio itself |
| the screenshot is black | Studio is minimised | open its window |

## Working

- **Another Claude may be editing the same file.** Pull first, small commits, merge by hand. `Underlings.luau` is where you will meet: put new characters in their own file and touch only the few lines that load it.
- **The repo's `.gitignore` has `references/`** for downloaded comic panels, which stay out of git. It matches *every* folder with that name, this skill's too. To commit the skill you need `git add -f`.
- **`powershell -File` may be blocked** by the machine's policy. `& ".\build.ps1"` works.
- **Don't trust a summary of an old session for numbers.** Read the file.
