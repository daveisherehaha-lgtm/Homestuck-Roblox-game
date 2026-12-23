---
name: supaburb-modelling
description: How to model characters, creatures, people, clothes, props, landscapes and skies for SUPABURB in Luau code (EditableMesh, lofted shapes, ink outlines) so that they match the approved ones. Use this whenever you make, rebuild, fix, animate, colour, grade or review any model, map, sky or prop in SUPABURB, when somebody says a model looks generic, plastic, stiff, off-model, wrong or "not like the others", or when you are asked to match a comic panel. Read it before writing any sculpting code.
---

# Modelling for SUPABURB

SUPABURB is a Roblox game built from Homestuck. Nothing in it is modelled in Blender or bought: its creatures, people, cities and skies are written as Luau code that builds meshes when the game runs. This guide is the method behind the ones the owner approved. You have none of that history, so the reasons are written down along with the rules.

**The bar:** a new model stands next to the approved ones and does not look worse. The approved ones are Jack Noir, the imps, ogres, basilisks and liches, the Midnight Crew, Snowman and the Black King, and, for people, Bro as built in `src/client/HumanBroRevised.luau`.

## What is in this folder

| File | Read it when |
|---|---|
| this file | always, first |
| `references/01-sculpt-api.md` | before writing any shape: every function of `Sculpt`, with real signatures |
| `references/02-toolkit.md` | for the helpers built on top (lathe, slab, plate, drape, link, limb, people's tools), with their code |
| `references/03-example-creature-imp.md` | first worked example, a creature |
| `references/04-example-suited-droog.md` | second, a carapacian in a suit |
| `references/05-example-human-bro.md` | third, a human |
| `references/06-faces-hair-hands-clothes-props.md` | when you reach one of those parts |
| `references/07-rig-pose-animation.md` | joints, signs, rest pose, idle, walk, attack, hurt, death |
| `references/08-maps-landscapes-props.md` | skies, lands, buildings, cover and small props |
| `references/09-colour-ink-lighting.md` | choosing any colour or material |
| `references/10-performance.md` | triangle counts and other limits |
| `references/11-gotchas.md` | when something looks broken, and once before you start |
| `references/12-studio-testing.md` | looking at the result, and the comparison sheet |
| `references/13-checklist.md` | grading, before you show anybody |
| `scripts/` | `sheet.ps1` (tile pictures), `zoom.ps1` (measure a panel), `comic/` (find and download panels) |
| `code/` | snapshots of the source files this guide leans on |

**The files in `code/` are snapshots for reading. If the repo has its own copy of a file, the repo's copy wins**: read that one, and never copy a snapshot over it. Line numbers and numbers in this guide come from the snapshots. `code/README.md` says what each file is.

If the repo also has `SCULPT_STANDARD.md` or a skill called `supaburb-sculpt`, they are the shorter originals of this. Where they or the project's `CLAUDE.md` disagree with this guide, they win.

## The rules that don't bend

These are the owners' decisions, not advice.

1. **Canon only.** Only real Homestuck characters, as the comic draws them. Never invent a character. If the comic only draws part of somebody, say in the header which parts are ours.
2. **God Tier exists only for** John, Rose, Dave, Jade, Jane, Roxy, Dirk, Jake, Aradia and Vriska.
3. **Players keep their own Roblox avatar** and wear real catalog clothes. Never sculpt clothes, hoods, capes or costume pieces for a player's avatar: the owner has turned that down more than once. Sculpted clothing is for characters the game itself puts there (enemies, bosses, story characters).
4. **No cigarettes, alcohol, gore or real brands,** even where the comic has them. Snowman has no cigarette, and Renegade holds his gavel and not a rifle. Leave the thing out, or use another prop that is also canon.
5. **Approved models are left alone.** Don't touch them, or `Sculpt.luau`, unless the owner asks. "While I'm here" is how a benchmark gets lost.
6. **Two characters at a time, at most.** Then show the owner and wait. Comparing properly takes attention, and four at once is how the first Midnight Crew went wrong.
7. **Compare with the panels and show the owner before moving on.** Not from memory, not from the numbers: pictures side by side.
8. **Say what you saw and what you didn't.** Don't call something finished that you haven't looked at in Studio.
9. **Never copy the comic's words or pictures into the game or the repo.** Panels are for measuring. They stay in `references/comic` or a scratch folder, which git ignores.
10. **Make a backup of `src` before a big change** (`backups/src-<date>-<reason>`), and edit files in `src/`, never scripts inside Studio: the next build wipes those.

## Why models go wrong

It is almost never the number of polygons. It is **building the simplest shape that fits the measurements.** The history is short and worth knowing, because each mistake felt reasonable while it was being made.

**The first Midnight Crew.** Four characters came out of one shared body function with size knobs: taller, wider, smaller. They were the same person four times. Rejected.

**The second Midnight Crew.** Each was measured carefully off the panels, and then:
- head and coat were one lathe, so each body was one capsule. In canon Clubs is a wide head bulb overhanging a flared coat and Droog is a narrow head on a coat with real shoulders: two masses, not one;
- arms were tucked against the body, legs hung straight down, so all four were black bars with hats;
- lapels, collars and ties were flat patches painted on, which vanish from the side;
- the comic's white rim light was painted on triangle by triangle. In 3D it turned into plastic glare with jagged edges;
- one `fedora()` made the same hat at four sizes, and one fist and one slipper gave everyone the same hands and feet. That is the shared template again, hidden inside helpers;
- they stood stiff and symmetric, with faces of tiny dots and slits.

They were measured but not designed. Nobody had asked what makes each one recognisable. The fix was to stop, write down why, and rebuild two (Droog and Clubs) as a test pair. When the owner approved those, the other two followed.

**The first Bro** (`HumanBro.luau`, still in the repo, unused; don't copy it) was the opposite mistake: a lot of skill spent on the wrong details. He had modelled hands, cut cloth and planted feet, and he also had a nose, a mouth and brows that he never has in the comic, a big head on a narrow trunk, glasses that looked like they came out of a shop, a slouch, and hair made of separate petals stuck on his head. The second Bro has fewer, bigger, better shapes and a blank face. He is the approved one. On the way his hair came out too long as well, because its length was taken from the one panel that draws it wild instead of the four that draw it short.

**The first imp** was built from memory of what an imp looks like. It had a tunic, bells and pill-shaped eyes that no panel shows. It was redone from one panel that has ten of them full length.

**The trolls' Lands** shared one sky made of big flat discs in burnt-out neon, on the same square slab with a ruler-straight edge. They read as a prototype whatever stood on them. They were rebuilt from their own panels: a painted sky, ground that runs out to the horizon, and one landmark ahead.

What they have in common: a shortcut was taken at the design stage and then hidden under good workmanship. The method below puts the design where it can't be skipped.

## The method

### 1. Look

Get panels before you have an opinion. For each character you want:
- one or two **full-length** panels, front or three-quarter, to measure from;
- one or two **close-ups of the face**;
- one or two **in action**, for attitude and for the back, the hands and the prop;
- **anything next to somebody else**, for height.

`scripts/comic/find.pl` finds pages by a word in their text, `scripts/comic/panels.sh` downloads the panels, and `scripts/sheet.ps1` tiles them on one labelled sheet. `references/12-studio-testing.md` has the commands. Then look at the sheet, all of it, and write down which panels agree. **Take a proportion from most of the panels, never from the wildest one.**

Zoom before you trust a detail (`scripts/zoom.ps1`). Droog's buttons turned out to be hearts, not diamonds. Clubs carries a hooked crowbar. You will not guess these.

If a character is drawn in several styles, choose one as the source and say so in the header.

### 2. Measure

Take one clean full-length panel. In pixels, from the sole to the crown:
- the height of every mass (hat, head, coat, legs), as a share of the whole;
- the width of every mass at its widest, as a share of the whole height;
- how high the eyes, mouth, buttons, collar, belt and hem sit;
- where the widest point of each mass is. A bulb that is widest a third of the way down is a different head from one widest in the middle.

For people, measure in **heads** (top of the hat to the chin) from two or three panels, and put them in a small table with what you built in the last column. Bro's header has one.

Convert to studs at the character's height in the game: 1 unit in the code is 1 stud. An imp is about 4.9 (a kid's height), Bro 7.8, Jack 10.7 to his cap tip, Droog 10.3, Hearts 11.8, Clubs 4.9, the Black King 14.5.

Write the panel names and the numbers in the header comment. They are what the next Claude checks your work against.

### 3. Design, in writing, before any code

Answer these in the header comment. This step is the one that was missing when things failed.

- **Signature shapes:** the three to five shapes that would let you name them from a black silhouette.
- **Silhouette breaks:** what sticks out of the body and leaves background showing. An elbow out, a hat point, a prop held clear, legs apart.
- **Asymmetry:** what differs left to right. One hand in a pocket, a tilted hat, a scar, rags on one shoulder.
- **Attitude:** how they stand when nothing is happening, from the panels. Slouch, hunch, hover, planted. In one sentence, who is this?
- **Face:** what the comic really draws, and how big it must be to read at fighting distance. Also what it does *not* draw: leave that out.
- **Prop:** something canon gives them that suits Roblox.
- **Decisions:** where the panel can't be copied into 3D, what you do instead and why.

Here is a real one, from Droog. It is short because it is specific:

> A tall egg of a head, three quarters of the coat's width, hanging forward and set down into a coat that rounds over at the shoulders and falls straight to a flat hem at a fifth of his height. [...] The hat: a pinched crown, creased, and a wide brim curled up hard at both sides. He stands slouched, his left hand in his pocket and the elbow out, the right hanging loose.

If two characters' answers come out alike, you haven't looked hard enough at the panels. Go back to step 1.

### 4. Build, biggest first

Order: the big masses, then the pose, then clothing, then the face, then small things. Look at it in Studio after the big masses. If the silhouette is wrong, no detail will save it.

- **Separate masses.** Head, body or coat, shoulders, each limb, hands, feet, hat and props are each a volume of their own with their own ink. The approved models look rich because parts overlap and stand off each other.
- **Clothing in relief.** A lapel, a cuff, a pocket flap, a tie, a button is a real thin slab standing off the body, because a painted line is gone from the side. Under an ink outline, the step in the surface draws itself.
- **No painted lighting.** Rim light, shine and shadow in a panel are how a flat drawing says "round". The model is round already. Paint only what is really a different colour: stripes, a sock, a scar.
- **Each look is its own.** Helpers that make *geometry* are shared (a tube, a slab, a ring). Helpers that make a *look* are not: no `hat()`, `hand()` or `shoe()` used on everybody. Four hats in the crew are four sets of numbers and four warps.
- **The attitude is in the geometry.** Build the lean, the head tilt and the bent arms into the rest shape. The pose code moves things from there, so the attitude is still there when they walk.
- **Fewer, bigger shapes** beat many small ones, on people above all. If a detail can't be read at fighting distance, it costs triangles and gives noise.
- **Nothing on a face that the comic leaves blank.**

Start from the worked example nearest to your character and read why each mass is what it is. Then write your own numbers. Copying Droog's numbers for another carapacian gives you Droog in a costume.

### 5. Compare, then fix the worst thing first

Build, put the new model on a stage between Jack and an imp, and take: front at fighting distance, three-quarter, side, back, and the face close up. Put the shots on one sheet with the panels, and ask in this order:

1. **Silhouette:** filled in black, would you name them?
2. **Proportions:** do they match the numbers you wrote down?
3. **Attitude:** is this how they stand?
4. **Details:** is each canon detail there, in the right shape and the right count?
5. **Finish:** next to Jack, does it look as finished?

Write down what is wrong, worst first, and fix from the top. A wrong proportion is a design fault: go back to the numbers, don't add detail over it. Compare again. Expect several rounds; the approved ones took them.

Then look at it moving, and in a real fight on a dark Land and a bright one. Lighting changes a character a lot.

### 6. Know when it is finished

It is finished when all of these are true, and not before:
- every line of `references/13-checklist.md` is a yes, from pictures you have actually looked at;
- you can't name anything on the sheet that is worse than the benchmark next to it;
- the triangle count is at or under the ceiling (Jack: 68,998 with ink);
- it spawns on the floor at the right height, attacks, is hurt and dies properly in a live fight, with no errors in the console;
- the header says which panels it comes from, what was measured, and what is our own;
- the owner has seen the sheet and said yes.

"It matches the measurements" is not on that list. That was true of the version that was thrown away.

## The way of thinking, in one paragraph

You are not translating a drawing into geometry. You are asking what the drawing is *about*: Droog is a slouch and a hat brim, Clubs is a head with feet, the imp is a cap with an imp under it, Bro is a straight box of a man with nothing on his face. Say that in a sentence, build that sentence first at the right size, and make everything else support it. When a choice is open, take the one that makes this character less like the last one you made.

## Hooking a new one up

New characters go in a file of their own (`Underlings.luau` is already very long). `references/02-toolkit.md` ends with the file's shape, and `references/07-rig-pose-animation.md` with where it is registered. Record what you did in `HANDOFF.md`: what you checked in Studio, what you didn't, and what is your own guess.
