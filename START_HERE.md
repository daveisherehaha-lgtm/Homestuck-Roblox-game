# START HERE: taking over SUPABURB on this PC, from another Claude account

Written 23 December 2026 by the last Claude (Opus 5.6). You are on the same PC and the same folder, on a different account: every file is here, but you can't see the old chat or its memory. This file is what isn't written anywhere else. The full handover is `NEXT_CLAUDE.md`.

## Paste this to start

> You're taking over SUPABURB, my Roblox Homestuck game, in `C:\Users\Admin\Claude Code\Homestuck Roblox game`. Read `START_HERE.md`, then what it tells you to read. Tell me briefly where things stand, then carry on with the list in it, in order.

## Read, in this order
1. `CLAUDE.md`: the owners' rules and a map of the code.
2. `NEXT_CLAUDE.md`: how the owner works, how to build and test, what went wrong before.
3. `HANDOFF.md`, last section only: what was built last, what was seen working, what wasn't.
4. `PLAN2.md`: the owner's plan, the work now. `PLAN3.md` (profiles and stickers) is built. `PLAN.md` is done.
5. When you need them: `AUDIT.md` (every map and system graded), `SCULPT_STANDARD.md` and the `supaburb-sculpt` skill (any model), `STICKERS.md` (putting the artists' stickers in), `RUNDOWN.md` (the game in plain words).

## Where git stands
- Branch `phase1/black-king-and-crew`, all committed on this PC. `main` is far behind; nothing is merged.
- The owner asked for a push on 23 December. It was started and stopped at GitHub's sign-in window. See whether it arrived: `git ls-remote --heads origin`. If the branch isn't listed, the owner has to sign in: `git push -u origin phase1/black-king-and-crew`.
- The repo on GitHub is public.

## Do this next, in order
1. **Take the 3D clothes off the older skins.** The owner said yes to this on 23 December. Nothing of it is done. They are the lines in `src/shared/Skins.luau` that have `layer = ` (listed below). Replace each layered piece with a flat shirt and/or trousers from the catalog. Leave the ordinary accessories, notes, prices and ids alone: saves keep the ids. How flat clothes are written is in the mastery outfits lower down in the same file (an example is below). Only real IDs, each looked up and its picture seen. Then photograph them (`tests/snippets/outfit-rack.luau`) and send the owner the picture.
2. **See the unseen**, from the last section of `HANDOFF.md`: Back on the main menu (one press should do), two-player part 14 again, a controller, the last windows on a phone.
3. `PLAN2.md` Stage 5 (world and exploration), then 6 (menus, progression), then 7 (performance, full testing). Ideas for Stage 5 are at the end of `HANDOFF.md`.

The owner was sent a picture of all 36 mastery outfits and may turn some down.

### The skins still in 3D clothes
```
line 89: skin("beasts", "dave", "dave_crow", { name = "MURDER OF ONE", rarity = "Rare", buy = true, color = "5A4A78", fx = "feathers", pants = 7845213321,	wear = { { "Shirt", 14231198861, { layer = 1 } }, { "Back", 99895035735682 }, { "Neck", 125278276908374 }, { "Shoulder", 78882896214972 } }, 
line 125: skin("ancestors", "vriska", "vriska_mindfang", { name = "MARQUISE SPINNERET MINDFANG", rarity = "Epic", get = ancestor("mindfang"), color = "2A6AE0", fx = "webs", idle = "smug", shirt = 14686412891, pants = 14686422494,	wear = { { "Jacket", 120264900553387, { layer = 3 } }, { "Face", 10386097167 }, { "Waist", 78491910468961 } },
line 127: skin("ancestors", "eridan", "eridan_dualscar", { name = "ORPHANER DUALSCAR", rarity = "Epic", get = ancestor("dualscar"), color = "A03AE0", fx = "bubbles", shirt = 17594119413, pants = 14686467200,	wear = { { "Jacket", 78144232672655, { layer = 3 } }, { "Face", 95813655017682 } }, 
line 131: skin("ancestors", "equius", "equius_darkleer", { name = "THE E%ECUTOR DARKLEER", rarity = "Epic", get = ancestor("darkleer"), color = "3A5AE0", shirt = 80382934370137, pants = 14686446270,	wear = { { "Jacket", 16034569930, { layer = 3 } }, { "Back", 73274117472252 }, { "Face", 17837460944 } }, 
line 135: skin("ancestors", "tavros", "tavros_summoner", { name = "THE SUMMONER", rarity = "Epic", get = ancestor("summoner"), color = "D88A2A", fx = "embers", idle = "cool", shirt = 85429842892509, pants = 14686193744,	wear = { { "Jacket", 132806654339345, { layer = 3 } }, { "Back", 88109171290351 } }, 
line 139: skin("ancestors", "karkat", "karkat_signless", { name = "THE SIGNLESS", rarity = "Epic", get = file("karkat", 75), color = "C83232", fx = "embers", idle = "gentle", pants = 17658676348,	wear = { { "Jacket", 17284154171, { layer = 3 } } }, 
line 141: skin("ancestors", "kanaya", "kanaya_dolorosa", { name = "THE DOLOROSA", rarity = "Epic", get = file("kanaya", 75), color = "2AA05A", fx = "dust", idle = "prim", shirt = 14686380984, pants = 14686386185,	wear = { { "DressSkirt", 127085883602878, { layer = 2 } } }, 
line 145: skin("ancestors", "nepeta", "nepeta_disciple", { name = "THE DISCIPLE", rarity = "Epic", get = file("nepeta", 75), color = "8AAA2A", fx = "dust", idle = "gentle", pants = 14686372354,	wear = { { "Shirt", 14836301273, { layer = 2 } }, { "Back", 122245425941900 }, { "Waist", 78588045734171 } }, 
line 175: skin("alchemy", "john", "john_wiseguy", { name = "WISE GUY SLIME SUIT", rarity = "Epic", get = card("wiseguysuit"), color = "2EC44A", fx = "cards_green",	wear = { { "Jacket", 82646954199666, { layer = 3 } }, { "Pants", 110318683618310, { layer = 1 } } }, 
line 177: skin("alchemy", "dave", "dave_aces", { name = "FOUR ACES SUITED", rarity = "Epic", get = card("fouraces"), color = "D8302E", fx = "cards", idle = "cool",	wear = { { "Jacket", 134162552321061, { layer = 3 } }, { "Pants", 100866649490560, { layer = 1 } } }, 
line 179: skin("alchemy", "rose", "rose_squiddle", { name = "VELVET SQUIDDLEKNIT DRESS", rarity = "Epic", get = card("squiddledress"), color = "9A3AE0", fx = "horrors", idle = "prim", shirt = 74333864486202,	wear = { { "DressSkirt", 109575058119377, { layer = 2 } } }, 
line 181: skin("alchemy", "jade", "jade_eclectica", { name = "DRESS OF ECLECTICA", rarity = "Epic", get = card("eclectica"), color = "5AA8F0", fx = "stars",	wear = { { "DressSkirt", 81987507848435, { layer = 2 } } }, 
line 183: skin("alchemy", "jade", "jade_threeam", { name = "THREE IN THE MORNING DRESS", rarity = "Epic", get = card("threeam"), color = "3AD850", fx = "midnight", idle = "prim", pants = 7601196569,	wear = { { "DressSkirt", 113469028376780, { layer = 2 } } }, 
line 189: skin("seasons", "dave", "dave_bones", { name = "DEAD DAVE NUMBER FOUR", rarity = "Rare", buy = true, season = "halloween", color = "F06A1E", fx = "leaves", pants = 7845213321,	wear = { { "Shirt", 81306774704836, { layer = 3 } } }, 
line 191: skin("seasons", "kanaya", "kanaya_drinker", { name = "RAINBOW DRINKER", rarity = "Epic", buy = true, season = "halloween", color = "F0F4EC", fx = "glow", idle = "prim", shirt = 14686380984, pants = 14686386185,	wear = { { "Jacket", 127233738701254, { layer = 3 } }, { "Face", 76985235498571 } }, 
line 193: skin("seasons", "karkat", "karkat_perigee", { name = "PERIGEE'S LEAST WILLING HELPER", rarity = "Rare", buy = true, season = "perigee", color = "C8322E", fx = "snow", pants = 14686269936,	wear = { { "Sweater", 113982199252382, { layer = 3 } }, { "Hat", 15532370865 } }, 
line 195: skin("seasons", "jade", "jade_perigee", { name = "HOME FOR THE HOLIDAYS", rarity = "Rare", buy = true, season = "perigee", color = "3AA84A", fx = "snow", pants = 87315457644622,	wear = { { "Sweater", 134401192315621, { layer = 3 } }, { "Hat", 101081303 } }, 
line 197: skin("seasons", "rose", "rose_perigee", { name = "KNITTED UNDER PROTEST", rarity = "Rare", buy = true, season = "perigee", color = "A85AE0", fx = "snow", idle = "prim",	wear = { { "Sweater", 107479030043683, { layer = 3 } }, { "Neck", 121538572174857 } }, 
line 211: skin("secret", "karkat", "karkat_ecto", { name = "ECTOBIOLOGIST ON DUTY", rarity = "Secret", get = stat("bonds", 20, "Find out what 20 pairs of people are to each other."), color = "4AE04A", fx = "slime", shirt = 14686249701, pants = 14686269936,	wear = { { "Jacket", 15628395409, { layer = 3 } }, { "Face", 14959896165 } }, 
```

### How a flat one is written
```lua
skin("trickster", "jane", "jane_trick", { name = "TRICKSTER JANE", rarity = "Epic", get = god("jane"), buy = true, color = "3FD2E8", fx = "candy", idle = "trick", shirt = 100754649690744, pants = 127094315872278,
skin("trickster", "roxy", "roxy_trick", { name = "TRICKSTER ROXY", rarity = "Epic", get = god("roxy"), buy = true, color = "F56AC8", fx = "candy", idle = "trick", shirt = 12320973349, pants = 12320975570,
skin("trickster", "dirk", "dirk_trick", { name = "TRICKSTER DIRK", rarity = "Epic", get = god("dirk"), buy = true, color = "FF8A1E", fx = "candy", idle = "trick", shirt = 11907062586, pants = 11907066722,
skin("trickster", "jake", "jake_trick", { name = "TRICKSTER JAKE", rarity = "Epic", get = god("jake"), buy = true, color = "4ED23C", fx = "candy", idle = "trick", shirt = 11907063494, pants = 11907067825,
skin("trickster", "john", "john_trick", { name = "TRICKSTER JOHN", rarity = "Epic", get = god("john"), buy = true, color = "6EB4FF", fx = "candy", idle = "trick", shirt = 9572817174, pants = 9512950493,
skin("trickster", "karkat", "karkat_trick", { name = "TRICKSTER KARKAT", rarity = "Epic", get = file("karkat", 100), buy = true, color = "FF5A6A", fx = "candy", idle = "trick", shirt = 8489370319, pants = 8489937164,
```

## What the owner has said about working with you
These were said to the last Claude. Treat them as how they like things, and ask if you're about to do something they'd be surprised by.
- "keep going": work through the plan without stopping to ask at every step. They are often on their phone, so send pictures and a short line now and then.
- Local commits are fine. **Ask before every push, merge, publish or rename, and never touch the Team Create place CHECKERFALL.** Never overwrite somebody's work.
- **Never turn the PC off, or let it sleep or restart.** Mute every Studio test.
- No 3D clothes. No God Tier costume pieces made by us. Don't change how players' own avatars work.
- **Never draw or generate a sticker.** The artists do that.
- Nothing for Robux gets switched on. Canon characters only. No made-up asset IDs.
- Don't say something works unless you saw it work. They notice.
- Everything finished goes in the notes, the vault and a commit, as you go: they run out of usage and swap Claudes.

## What else is on this PC
- **Obsidian vault:** `C:\Users\Admin\Documents\SUPABURB Vault`. `bash tools/vault-sync.sh` copies the notes in; `NEXT_CLAUDE.md` says how to add a session note.
- **The old chats, whole:** `C:\Users\Admin\.claude\projects\C--Users-Admin-Claude-Code-Homestuck-Roblox-game\*.jsonl`. Big: search them, don't read them. Searching for `catalog.roblox.com` shows how clothes were looked up. Next to them, `tool-results` has every Studio screenshot.
- **Backups:** `backups\` (not in git), one from before every stage.
- **Comic panels and its text index:** `references\` (not in git). `tools\comic` searches it.
- **For the friend's Claude:** `share\supaburb-modelling.zip`, a guide to modelling like this. Already given to the owner.
- `Homestuck.rbxlx`: the built game, from 23 December, with everything up to mastery, profiles and stickers in it.
- No Python, Node or `gh` here. Perl works in Git Bash, with `tools/lib.pl`.
- **Your account needs its own:** the Roblox Studio connection (MCP) for testing, and any plugins. The `supaburb-sculpt` skill comes with the repo.
- The night script that kept the screen off has ended. No test Studio of ours is open.
