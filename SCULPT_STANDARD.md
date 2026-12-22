# SUPABURB sculpt standard

This is the bar every new character model must meet: the approved Jack Noir, imp, ogre, basilisk and lich models in `src/client/Underlings.luau`. It was written on 2026-12-21, after the first Midnight Crew models fell short of that bar.

## 1. What makes the approved models work

I measured these from the code and from a Studio lineup with the crew (`references/midnight-crew/benchmark-vs-crew.jpg`).

- **The silhouette breaks out of the body.**
  - Jack has wings wider than he is tall, a cap with four points, tentacles curled at the ends, and a sword held out at an angle.
  - The imp has a cap swoop bigger than its head, curls either side, claws held out, and legs planted wide.
  - Every one has gaps of background between limbs and body. You can name them from a black shape alone.
- **They are built from many separate masses.** The body is only the core. Each feature is its own volume with its own ink:
  - Jack's rags are draped cloth with a jagged hem, standing off the body.
  - The collar is a ribbed ring sitting on top.
  - The crown is a zigzag tube.
  - Each cap point is a spline tube.
  - The teeth are a zigzag tube; the scar is a tapered stroke.
- **They are asymmetric.**
  - Jack has one arm and a stump, rags on one shoulder only, a scar over one eye, and cap points that all differ.
  - Each imp's sleeves are a different colour.
- **They stand in a built-in attitude, not straight upright.**
  - Jack hovers with his toes down and his knees bent, his head hanging in front of his body.
  - The imp crouches, the ogre hunches, the lich stoops.
- **The faces are big and say who they are.** Jack's zigzag grin is a third of his face; the imp's grin is half its head.
- **The materials are clean.**
  - Black shell with a grey ink line, and colour only where the comic has it.
  - White only for graphic marks: eyes, teeth, scars, crown lines.
  - No painted lighting.
- **Every shape was measured from named panels** and written into the header comment.

## 2. What went wrong with the Midnight Crew

- **One column per body.** Each crew member was a single lathe, so head and coat were one capsule. In canon the crew have separate masses:
  - Clubs is a wide head bulb overhanging a flared coat.
  - Droog is a narrow head on a coat with real shoulders.
- **No silhouette breaks.**
  - Arms were tucked against the body or hidden in it, and the legs hung straight down.
  - All four read as black bars with hats.
- **Flat detail instead of shapes.** Lapels, collars and the tie were white lines and patches painted on the surface. They have no relief and vanish from the side.
- **Painted lighting.** The comic's white "rim light" crescent was painted triangle by triangle onto the body.
  - In 3D it looks like plastic glare, and its edges came out jagged.
  - It is lighting, not part of the costume. Jack, the benchmark, has none.
- **Shared templates.**
  - One `fedora()` helper made the same hat four times at four sizes.
  - `limb()`, `fist()` and `slipper()` gave them the same arms, hands and feet.
  - This was the "generic template" problem again, just hidden in helpers.
- **No attitude.** They stood stiff and symmetric, with their faces as tiny dots and slits.
- **Measured, but not designed.** I took proportions from the panels and then built the simplest shape that fit them. I never asked what makes each one recognisable.

## 3. The pipeline changes

1. **Design pass before code.** For each character, write down:
   - their 3 to 5 signature shapes;
   - their silhouette breaks;
   - their asymmetry;
   - their rest attitude, from the panels.
2. **Separate masses.** Head, body or coat, shoulders, limbs, hands, feet, hat and props are each their own volume with ink.
3. **Clothing is relief.** Lapels, collars, cuffs and hat bands are real thin slabs standing off the body. The grey ink line draws them, as on Jack.
4. **No painted lighting.** Use Jack's material rule: black shell, grey ink, white only for graphic marks.
5. **No shared look-helpers.** Every hat, hand and foot is shaped for its own character. Helpers may build geometry (a lofted slab, a spline tube), but never a whole look.
6. **A rest pose with attitude.** Every character gets a lean, a tilt, limbs off the body, and a prop where canon has one.
7. **A review gate.** Show a new model next to Jack and the imp, at game distance and close up, front and three-quarter, before it ships.

## 4. Assets and scripts this changes

- **`src/client/Underlings.luau`, crew section:**
  - Delete `shine`, `dense` and `fedora`.
  - Keep `limb` (geometry only).
  - Replace `fist` and `slipper` with per-character hands and feet.
  - Add a `slab` helper for relief.
  - Rebuild `clubsParts` and `diamondsParts` first as the test pair, then Spades and Hearts.
- **`crewPose`:** it already poses from the rest pose, so a rest pose with attitude carries into idle and walk.
- **Not touched:** `jackParts`, `impParts`, `ogreParts`, `basiliskParts`, `lichParts`, and `Sculpt.luau`.

## Performance

- Every model still builds into one body mesh and one ink mesh per joint, so there are few parts.
- Triangle counts stay at or below Jack's. Each model is built once and its copies are clones.

## 5. Humans

Humans go wrong differently from creatures: smooth tubes make them mannequins. `client/Human.luau` holds the building tools. **Bro in `client/HumanBroRevised.luau` is the approved human** (2026-12-22); the owner turned down the first one, `client/HumanBro.luau`. Fix the design before adding detail: fewer, bigger shapes, and nothing on a face the comic leaves blank. The bar is Jack, Snowman and the Black King.

- **Head:** planes, not an egg. Brow, cheek, jaw and chin each turn a corner, but only draw the features the comic draws. Bro has none.
- **Hair:** one skin with its points pushed out of it (Bro, `HumanBroRevised`), or flat tapering locks that start inside the skull. Never cones or leaves stuck on: they read as ears. Take its length from most of the panels, not from the wildest one.
- **Clothes:** their own colour, cut and hem, wider than the body inside. Folds only where cloth pulls: armpit, elbow, crotch, knee.
- **Stance:** weight on one leg, hips and shoulders tilted against each other, two hands doing different things.
- **Movement:** feet stay planted, the body stops before the clothes and hair do, and each character has habits of their own.
- **Shared code is for building and moving only.** Faces, hair, clothes and habits are made for each character.
- **Effects** use `client/Ink.luau`: solid shapes with an ink line, taken from the real path of the blade. The white is a mid grey in neon; any paler and the game's bloom hides the ink line.
- **Look at it in a real fight as well as on the stage.** The night lands light a character very differently.
