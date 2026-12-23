# SUPABURB audit (Stage 1 of PLAN2.md), 23 December 2026

Every grade below comes from looking at the thing in Studio on that day, unless the line says otherwise.
S = benchmark. A = finished. B = good, could be better. C = reads as unfinished. D = has to be rebuilt.

## The short version
- **Characters, enemies and bosses are strong.** Nothing in them needs rebuilding.
- **The maps are uneven.** Alternia, Prospit, Derse, the Veil, the Rooftop and Dirk's room are finished work. The trolls' ten Lands and some of the kids' homes are far behind them.
- **The fighting works, but a run lacks variety:** 17 plain boons, 3 floor events, nothing that changes a Land's rules beyond wind, ice and lava, and only two bosses with a second phase.
- **There is no character mastery at all.** That is Stage 4, from nothing.

## Maps

| Grade | Maps |
|---|---|
| A / A- | Prospit, Derse, the Veil, the Striders' Rooftop, Dirk's Room, Light and Rain, the hives of Karkat, Nepeta, Terezi, Vriska, Eridan |
| B+ / B | hives of Kanaya, Aradia, Equius, Feferi, Sollux, Tavros; Beat Mesa; the Battlefield; Wind and Shade; Frost and Frogs; Heat and Clockwork; Crypts and Helium; the lobby; the Dream Bubbles; the Trophy Hall; the Midnight Crew's back room; the Ancestor Archive |
| B- | Caves and Silence, the Dream Bubble floor, Gamzee's hive, Rose's House, Jake's Island, Tombs and Krypton |
| C | Quartz and Melody, Tents and Mirth, Roxy's House, Jade's Island, John's House, Maps and Treasure, Jane's House, Pulse and Haze, Brains and Fire, Sand and Zephyr; in Adventure, Light and Rain and Heat and Clockwork |
| D | Dave's Apartment, Dirk's Apartment, Mounds and Xenon, Little Cubes and Tea, Dew and Glass, Thought and Flow |

Not judged yet: the two Denizen chambers, Snowman's table and the ancestors' pages. They light themselves only during their own fights, so they need judging from inside one.

### Why the weak ones are weak
1. **Broken skies.** The trolls' Lands share one old sky: big flat discs in burnt-out neon with black gaps between them. The hives have painted skies.
2. **The same square floor.** One flat 230 by 230 slab, the same ring of props, a ruler-straight edge, no pattern on the ground.
3. **Too dark to read:** Dave's Apartment, Mounds and Xenon, Tombs and Krypton, Pulse and Haze, Caves and Silence.
4. **Too empty:** the roofs, Jade's Island, Jane's House.

### Redesign plans
Shared by all: a painted sky and a sculpted land from the comic's own panels (the way the hives are done), ground drawn to the edge of the fight and past it, no straight edge in sight, and one clear landmark ahead of where you land. The fighting space, walls and cover positions stay the same, so balance doesn't move.

| Land | Panels | What it becomes |
|---|---|---|
| Pulse and Haze | 3959 | maroon sky, purple cloud banks, black jagged rock standing in a bright red sea |
| Quartz and Melody | 4089 | ice-blue quartz mountains, violet flame-shaped ridges, a curtain of pink light |
| Sand and Zephyr | 4248 | yellow sky in long swirls, red and orange dunes, dark grass round the landing |
| Brains and Fire | 4414 | red into black sky, tall tongues of flame, brains adrift, the green stone well |
| Little Cubes and Tea | 4432 | yellow sky, white sugar hills with cat teapots on their peaks, stairs of cubes |
| Thought and Flow | 4423, 4425 | teal sky full of glowing green ovals, olive hills, castle walls, the stone wall |
| Maps and Treasure | 4272, 4416 | orange to pink sunset over a blue sea, magenta cliffs with jungle tops, rope bridges, spirograph gates |
| Caves and Silence | 4177, 4183 | a blue cavern, ringed stone floor, the round temple door and its stairs, glowing falls |
| Tents and Mirth | 4373 | a sunburst sky, striped platform, blue mountains made of tents, star balls and lamps |
| Dew and Glass | 4366 | blue and white swirls, curling candy grass, the castle in its glass bowl |
| Mounds and Xenon | act6_05656 | the same terraces, lit so that they read, under purple cloud |
| Dave's and Dirk's roofs | Rooftop | the Rooftop's own quality: skyline, vents, aerials, pipes, parapet |
| John's, Jane's, Jade's, Roxy's homes | their panels | real edges, paths, fences, gardens and streets instead of a bare slab |

## Characters, enemies and objects
- **S:** Jack Noir, the Black King, Cans.
- **A / A-:** the underlings, Snowman, the Felt, the Midnight Crew, the Condesce, Sawtooth, Lord English and the ancestors seen today (Dualscar, Redglare, Darkleer, the Highblood).
- **Seen on earlier days only:** the imp, Bro, Spades Slick, Lil Cal, Squarewave, Clover, Fin, Biscuits, Sawbuck, Mindfang, the Summoner, Doc Scratch, the Exiles, both Denizens, consorts and companions.
- **Weapons B+ / A-:** 33 of the 36 have one (Equius, Horuss and Dad use their fists) and each is its own shape. Plainest: Aranea's and Vriska's dice, the smaller pistols, the needles.
- **Player characters:** your own avatar in the character's outfit. Not to be changed.

## Animation and effects
- Each of the 36 has their own light, heavy and abilities, and the kids and guardians have their own stances.
- **B:** many of the trolls share one of eight idles, and there is nothing special for landing, being hurt or victory outside God Tier.
- Not judged frame by frame today. That belongs to Stage 3.

## Fights and runs
- **A:** the Black King and Jack Noir (warnings on the ground, a turn in the fight, their own moves).
- **B:** other bosses have good moves but only one phase.
- **C:** boons. 17, mostly plain numbers. No combinations, only one with a price.
- **C:** floor events. Three, one of them only "double grist".
- **C:** objectives. Clear the floor, then the boss.
- **Missing:** Lands that change their own rules. (Mastery and a first-time tutorial: built 23 December.)
- **Unknown:** how hard it is for a new player. Only bots and tests have played whole sessions.

## Menus
- **A / A-:** Album, Files, Goals, Settings, Characters.
- **B+:** Upgrades, the fight HUD (ability icons are by kind, so many look alike).
- **C+:** Profile (plain boxes of numbers).
- **Fault:** on a PC, Pesterchum and the slips at the side sit on top of open windows.
- Camera speed: built 23 December, for the mouse.
- Not looked at again today: Companions, Trollian, Emotes, the gate, the boon picker, the main menu. All were gone through at phone size the day before.

## Technical risks
1. **The models need "Allow Mesh / Image APIs" switched on** in the published place. Without it the skies fall back to plain ones, and most creatures lose their sculpted bodies.
2. **Uploaded pictures belong to whoever uploaded them,** so they may not show in a group's place.
3. **Never tested:** a real phone, a slow PC, a controller, four real people, saving in a published place.
4. A fight draws about 360,000 triangles and 174 draw calls (measured 23 December, after `Far.luau`). Since the far bodies (Stage 7): 135,000 to 205,000 on average. Fine on a PC. The new Lands must not push it up.
5. Some files are very long (`Underlings` and `Felt` about 3,000 lines). It works, so it stays; new work goes in new files.

## Order of work
1. The trolls' ten Lands.
2. Dave's and Dirk's roofs, Mounds and Xenon.
3. The homes of John, Jane, Jade and Roxy; Adventure's two bare Lands.
4. The B- maps, windows under Pesterchum, Profile.
5. Boons, floor events, boss phases (Stage 3).
6. Mastery: 36 tracks and 36 earned outfits (Stage 4).
7. Secrets and exploration, then the tutorial and progression, then testing (Stages 5 to 7).
