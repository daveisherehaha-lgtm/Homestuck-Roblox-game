# Snapshots, for reading

Exact copies of source files, taken on 23 December 2026, for a Claude whose repo may not have them yet. **If the repo has its own copy, the repo's copy wins.** Don't copy these over it, and don't put this folder into the game: most of these files load others that aren't here (`Underlings` alone needs `Robots`, `Felt`, `Exiles` and more), so they don't run by themselves. If something is missing from your repo, pull the newest version.

| File | In the repo | Read it for |
|---|---|---|
| `client/Sculpt.luau` | `src/client/` | the mesh builder. Read all of it |
| `client/Carve.luau` | `src/client/` | the queue in front of it |
| `client/Underlings.luau` | `src/client/` | the creature tools, the approved creatures and carapacians, the rig and all their motion |
| `client/Human.luau` | `src/client/` | tools for people: sections, folds, hands, walking |
| `client/HumanBroRevised.luau` | `src/client/` | the approved human |
| `client/Moons.luau` | `src/client/` | the building kit, Prospit and Derse, and how pieces are put in the world |
| `client/Alternia.luau` | `src/client/` | skies, land, hives |
| `client/TrollLands.luau` | `src/client/` | ten Lands on that kit |
| `shared/Paint.luau` | `src/shared/` | the colour charts |
| `shared/Sets.luau`, `shared/Builders.luau` | `src/shared/` | plain parts for the server |
| `server/TrollGrounds.luau` | `src/server/` | the solid half of the trolls' Lands |

Where to look in `client/Underlings.luau` (line numbers of this snapshot):

| Lines | What |
|---|---|
| 47 to 122 | numbers, curves, lathe, eye, drape |
| 124 to 283 | imps |
| 522 to 538, 650 to 685 | link, hoop, decal, sail, tubeOf |
| 836 to 1012 | Jack Noir |
| 1020 to 1101 | limb, fist, chalkLine, skin, outward, slab, hring, hatLine, shoe |
| 1284 to 1370 | Clubs Deuce |
| 1372 to 1454 | Diamonds Droog |
| 1919 to 1969 | plate, seam, smooth, held |
| 2166 to 2305 | which files join in, rig, `U.new`, `U.attack` and the others |
| 2307 to 2414 | springs, easing, the imp's motion |
| 2762 to 2847 | the Crew's motion |
| 3071 to 3105 | the list of poses and the loop |
