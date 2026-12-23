# Faces, hair, hands, clothes and props

Signatures are in `01` and `02`. This is how to decide.

## Faces

- **Draw what the comic draws, bigger than you think.** Jack's zigzag grin is a third of his face; the imp's is half its head. At fighting distance a small face is a blank one. The second Midnight Crew's dots and slits were correct to the panel and couldn't be seen.
- **Leave out what the comic leaves out.** Bro has no nose, mouth or brows. Adding them made him a stranger.
- **White marks are marks:** `{ color = WHITE, ink = 0, facing = PAPER }`. On a black head they need no outline, and even light keeps them white from every side.
- **Lay them on the head's surface,** never on a flat plane in front of it. Use `skin(...)` or `frontZ(...)` with the head's own numbers. From the side, an eye on a plane floats.
- **A hair of clearance** (0.01 to 0.02 studs) stops flicker. Droog's eyes use `face(x, y) + V(0, 0, -0.012)`.
- **Eyes can be asymmetric.** Jack has a scar over one and a slit for the other. If the panel has it, it is a gift.

Kinds that exist already, as places to look: `eye` leaves (imp, Droog), flat discs (Clubs), a `decal` mouth with a zigzag tube across it (Jack), cones for teeth (imp), camera lenses from `disc` (Squarewave), a hollow made of a darker shape with `facing = SHADE` (the lich's eye holes).

**A mouth of zigzag teeth,** from Jack: a white oval by `decal`, then a thin black tube running up and down across it.

```lua
add(head, decal(function(p, q, out) return face(-0.03 + p, 7.02 + q - p * 0.12, out) end, 0.32, 0.125, 0.015), chalk)
local zp, zr = {}, {}
for i = 0, 12 do
	local x = -0.27 + i * 0.045
	zp[i + 1], zr[i + 1] = face(-0.03 + x, 7.02 - x * 0.12 + (i % 2 == 0 and 0.055 or -0.055), 0.02), 0.016
end
add(head, Sculpt.shape():tube(zp, zr, 5), { color = BLACK, ink = 0 }) -- the teeth meet in a zigzag
```

## Hair

In the order you should try them:

1. **One skin, with the points pushed out of it** (Bro). For short hair or hair under a hat. No seams, reads as one mass, holds up from behind.
2. **A shell plus flat tapering locks** (`H.lock`), each rooted *inside* the skull. For longer or wilder hair. A lock is a blade with a ridge, `{ x, y, z, half width }` to a tip.

Never cones, petals or leaves stuck on the outside: they read as ears or feathers. The first Bro shows it.

Rules for both:
- Decide the **mass** first. Squint at the panel: what is the one shape? Build that. Then break its edge.
- Points are uneven in length and spacing, and they lean the same way, as if cut and blown.
- Take the length from most of the panels.
- Hair needs an underside or a way back in, or you see the inside of the head from below.

## Hands

- A carapacian's hand when it holds something is a round fist: palm, four knuckles, a thumb over the top. Not holding anything, it is a long flat paddle with a thumb (Droog's right).
- The Exiles have small palms with four fingers that come to points.
- An imp has a black palm and four hooked claws.
- A person has `H.hand`: write the curl for each finger. A resting hand curls more from the first finger to the last (Bro: 30, 36, 42, 48 degrees at the first joint). A fist is all about the same.
- **The two hands do different things.** Always.
- A hand is not small. If you can't see it at fighting distance, compare with the panel again.
- If you can't draw a hand holding a thing convincingly, build the frame from the thing: `held(p, dir, wrist)` or Bro's `grip`.

## Clothes

The three rules:

1. **Clothes are wider than the body and have an end.** A cuff, a hem, a turned edge, a step in the radius. A colour change on a limb isn't a sleeve.
2. **They have thickness.** `slab` for small pieces, `plate` for wide ones, `drape` for loose cloth over a body, `sheet` (Robots) for cloth with an inside, `wound` (Exiles) for a robe whose front and back differ.
3. **They fold where they are pulled,** at the armpit, elbow, crotch and knee, and hang plain in between.

How thick the layers were on characters about ten studs tall:

| Piece | Out from the body |
|---|---|
| shirt collar's point | 0.04 |
| tie, buttons | 0.04 to 0.05 |
| lapel, pocket flap | 0.06 |
| a knot, a buckle | 0.08 |
| Jack's lower rags, upper rags | 0.05, 0.10 |

**Rags** are `drape` with an uneven hem. Jack wears two layers whose notches don't line up, each with its own ink, and three loose shreds standing off the shoulders as flattened tubes. One layer with a zigzag edge looks like a paper crown.

**Stripes and patterns** are painted, because they really are a colour. Line them up with the mesh (`01`, under `paint`), or build the shape so that its corners run along the edge of the pattern, the way `Felt.luau` does for a stripe over a hat.

**Folds as lines:** on a black or flat-coloured robe a fold can be a thin tube laid on the cloth, starting where it is gathered. Use few.

**Hats** follow what they do on the head: tipped, pulled down, too small, cocked. Own frame, own numbers, own warp. The brim passes behind the head as well: look from the back.

**For players there are no sculpted clothes at all.** They wear their own avatar and real catalog items. The owner turned modelled costume pieces down more than once. This section is only for characters the game puts in the world.

## Props

- Something canon gives them and Roblox allows. Clubs's crowbar with its hook, Spades's knife, Jack's long sword, Bro's katana, Hearts's axe. Leave out cigarettes, bottles and brands. Snowman's gun and Renegade's rifle were left out too. (Player characters whose canon weapon is a gun do have one in this game. That is the owners' decision and a separate system.)
- **A prop is a silhouette break.** Hold it away from the body.
- **It is made of parts:** grip, guard, blade; or bar, hook, claw. Each with its own section. A blade has an edge and a back.
- **It has a direction.** The angle of the blade is one of the first things you see. Write it as a constant at the top (Bro's `BLADE`), because the hand, the pose and the effects all need it.
- Dark steel on a black character needs a lighter ink: 121214 with 7C7C84 on Jack's sword.
- A held thing goes in the hand's group, so it moves with it.
- Check that it clears the leg in the walk and the floor in the attack. Bro's pose tips the blade up before it goes into the ground.
