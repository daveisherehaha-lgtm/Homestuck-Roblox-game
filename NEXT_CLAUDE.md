# For the next Claude: everything you need to pick up SUPABURB

The owner wrote this handover with the previous Claude (Opus 5.5) on 2026-12-21. Read this first, then the files it points to.

## Paste this to start the new session

> You're taking over SUPABURB, my Roblox Homestuck game. Clone or pull https://github.com/daveisherehaha-lgtm/Homestuck-Roblox-game (branch `main`).
> Read `NEXT_CLAUDE.md`, then `CLAUDE.md`, then the newest sections at the bottom of `HANDOFF.md`, then `SCULPT_STANDARD.md`.
> Use the project skill `supaburb-sculpt` (in `.claude/skills/`) for every character or creature model.
> Then tell me where things stand and what's next.

## The repo

- **GitHub:** https://github.com/daveisherehaha-lgtm/Homestuck-Roblox-game, branch `main`. Everything is pushed; see `git log` for the latest commit.
- **On this PC:** `C:\Users\Admin\Claude Code\Homestuck Roblox game`.
- **Read in this order:**
  1. `CLAUDE.md`: the rules the owners set. They are binding.
  2. `HANDOFF.md`: where the work stands. The newest dated section at the bottom wins over older ones.
  3. `README.md`: what's in the game.
  4. `SCULPT_STANDARD.md`: the quality bar for models.
  5. `.claude/skills/supaburb-sculpt/SKILL.md`: the method for making models. Claude Code loads it on its own from the repo.
- **Not in git:** `references/` (comparison sheets, kept on this PC), `backups/`, and the built `*.rbxlx`. Run `build.ps1` after you pull.

## Where things stand (2026-12-21)

The current brief is the owner's master plan, in order: Phase 1 (models and places) and Phase 2 A (combat), B (PvBots) and C (PvP) are done; next is D (lobby and social). **PvBots is a mode of its own** that runs on the session code (`shared/Bots`, `run.bots` in `server/Runs`). **Between players** the rules are in `shared/Duels`; after changing anyone's attacks, run `tests/pvp-damage.luau` and keep them level.

**Done:**
- the five sculpted enemies in real fights (Jack Noir, imp, ogre, basilisk, lich);
- the kids' routes (John, Rose, Dave, Jade);
- the alpha kids' homes and three alpha Lands;
- the 12 troll hives and ten troll Lands;
- rare invasions;
- the Midnight Crew as invaders on the troll routes;
- the sculpt quality reset: all four of the crew rebuilt to the standard;
- the sculpt skill;
- the live check of all four crew members in Play;
- Lil Cal, the Black King, Bro and Snowman (branch `phase1/black-king-and-crew`). No enemy is a block dummy any more.

**Next, in order:**
1. **Bro is approved and in the fights** (2026-12-22, newest section of `HANDOFF.md`): `client/HumanBroRevised.luau` is the standard for humans. Which human comes next is the owner's call.
2. **Squarewave and Sawtooth are done** (`client/Robots.luau`, see `HANDOFF.md`): rare invaders in Dirk's Apartment. The owner has yet to look at them. **Itchy and Cans**, the pair **Eggs and Biscuits**, **Crowbar**, **Sawbuck**, **Clover**, **Die**, **Fin**, **Trace**, **Doze**, **Stitch**, **Matchsticks** and **Quarters**, of the Felt are done too (`client/Felt.luau`, newest sections of `HANDOFF.md`): rare invaders in the troll hives. The owner has yet to look at them.
3. **The rest of the roster:** (all four Exiles, Doc Scratch, the Condesce and Lord English are done: `client/Exiles`, `client/Scratch`, `client/Condesce`, `client/English`. Lord English only stands on his plinth so far: his fight is endgame work.) The two Denizens the comic draws, Typheus and Yaldabaoth, are done too (`client/Denizens`, in their own chambers); the others are never drawn, so leave them out. Prospit and Derse are done (`client/Moons`). Alternia (`client/Alternia`) and the Veil (`client/Veil`) are done too, so this list is finished. Phase 2 has begun: all 36 characters have their own attacks (`shared/Strikes`, run by `Combat.styled`). The two session bosses have their own fights (`server/Enemies`, "the two a session ends with"). The Midnight Crew have theirs too (the same file, "the Midnight Crew"). So do Bro, Lil Cal and Snowman, so no boss is plain any more. PvBots is done too (newest section of `HANDOFF.md`). Next is PvP.
4. Each new character must stand next to Jack and the imp and not look worse. Build two at a time, measured from the comic panels.

## How the owner likes to work

- **They are often on their phone, away from the PC.**
  - Send images and files with SendUserFile so they reach the phone.
  - Give a short status line every so often. They will ask "are u still going".
- **Speech:** they write casually with typos. Answer plainly and briefly.
- **Mute every Studio test.** They watch videos while you work.
- **Standing permissions they gave:** download comic panels, commit to `main`, push to GitHub, upload images to Roblox, and "anything else you need to do".
  - Publishing or renaming the Roblox experience stays theirs.
  - Never overwrite the Team Create place.
- **Model quality is what they care about most.** They rejected models that:
  - were generic capsules with painted details;
  - shared one template across characters;
  - didn't look like the comic.
  Follow the skill; don't take shortcuts.
- **Before you say a feature works, see it work in Studio.** Write what you checked and what you didn't in HANDOFF.md and in the commit message.
- **Overnight runs (only if they leave you working while they sleep):**
  - Mute the whole PC.
  - Show a black full-screen window, and keep the display and PC from sleeping (keep-awake, plus `SetThreadExecutionState` with display-required, re-asserted on a timer).
  - The screen must never turn off. This once woke them four times in a night.
  - Ask for every permission up front, before they go.

## The Obsidian vault (on this PC only)

Every finished slice also goes into their vault at `C:\Users\Admin\Documents\SUPABURB Vault`:
- Add one note in `wiki/sessions/<date>-<slug>.md` (Why, What changed, Checked and not checked, Next).
- In the same transaction, update `wiki/index.md` and `wiki/log.md`, and refresh `wiki/hot.md`.
- Copy `HANDOFF.md` over `SUPABURB Handoff.md` at the vault root.

To write it:
- Use the `claude-obsidian` save workflow (a `claude-obsidian.transaction.v1` bundle).
- `workflow apply` only runs inside WSL. On native Windows it says UNSUPPORTED_PLATFORM. Run inspect and apply both in WSL with `/mnt/c/...` paths:
  `python3 /mnt/c/Users/Admin/Downloads/claude-obsidian-main/scripts/claude-obsidian.py workflow inspect|apply <bundle> --vault "/mnt/c/Users/Admin/Documents/SUPABURB Vault"`
- Pass the inspect result's `approval_sha256` to `apply --approved-plan-sha256`.

## Build and test cycle

1. Build a test copy: `& ".\build.ps1" -Out "<scratch>\route-test.rbxlx"`. From an agent shell use PowerShell, because `powershell -File` is blocked.
2. Close the open place in Studio, reopen the new build, and run the stage script from the skill. The script needs the Edit datamodel.
3. Studio-MCP scripts get a fresh copy of each module. To check gameplay, drive the game through the remotes in `CLAUDE.md`, such as `Request:InvokeServer("dev", ...)`. Wait about 1.5s between calls.
4. Mute everything.
5. Two players: `& .\tests\two-players\run.ps1 -Part 1`, then 2 and 3 (strifes). Its header says how to start the players from the Studio MCP. It needs about 8 GB of free memory, so close other Studios first.

## What the last session learned the hard way

- A thin blob whose thin side lies along its own axis renders inside out. Lay a disc's axis along the surface, as the skill's Gotchas section shows.
- The pose loop runs in Edit mode too, so a head turned in a screenshot may just be idling.
- `sheet.ps1` used to skip jpgs; the copy in the skill takes them.
- **Panels:** `https://storage.homestuck.com/story/homestuck/media/images/panels/<act>/<file>.gif`. Zoom in before you trust a detail: Droog's buttons are hearts, and Clubs carries a hooked crowbar.
