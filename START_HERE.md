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
- Branch `phase1/black-king-and-crew`, all committed. Pushed to GitHub on 23 December at the owner's word, up to `27e933c` (the shop); what came after is only on this PC. `main` is far behind; nothing is merged.
- The owner is signed in to GitHub on this PC, so pushing works. Ask before each one.
- The repo on GitHub is public.

## Do this next, in order
**Done on 23 December:** flat clothes on the older skins, the unseen list, `PLAN2.md` Stages 5, 6 and 7, and the Owner Dashboard. The details are in the last sections of `HANDOFF.md`.

1. The "Not checked" list at the end of `HANDOFF.md`. Most of it needs real devices and the owner.
2. Ask the owner what comes next: `PLAN2.md` and the Owner Dashboard (`PLAN4.md`) are built.

The owner was sent a picture of all 36 mastery outfits and may turn some down.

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
- Local commits are fine. **Ask before every push, merge, publish or rename.** The Roblox place ([BETA] SUPABURB, once CHECKERFALL) was updated on 24 December because the owner asked for it; the next time needs a new yes. Never overwrite somebody's work.
- **Never turn the PC off, or let it sleep or restart.** Mute every Studio test.
- No 3D clothes. No God Tier costume pieces made by us. Don't change how players' own avatars work.
- **Never draw or generate a sticker.** The artists do that.
- For Robux only what the owner said yes to: the four passes, grist packs and donations (`shared/Shop`). Canon characters only. No made-up asset IDs.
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
