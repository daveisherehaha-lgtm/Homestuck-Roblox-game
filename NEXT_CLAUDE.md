# For the next Claude: everything you need to pick up SUPABURB

The owner wrote this handover with Claude. Last brought up to date on 2026-12-23 (Opus 5.6). Read this first, then the files it points to.

**On this same PC with another account? Read `START_HERE.md` first.**

## Paste this to start the new session

> You're taking over SUPABURB, my Roblox Homestuck game. Clone or pull https://github.com/daveisherehaha-lgtm/Homestuck-Roblox-game (branch `phase1/black-king-and-crew`; on this PC it is already checked out).
> Read `NEXT_CLAUDE.md`, then `CLAUDE.md`, then `PLAN2.md` (what I want now, in order; `PLAN.md` was the first plan and is done), then the newest sections at the bottom of `HANDOFF.md`, then `SCULPT_STANDARD.md`.
> Use the project skill `supaburb-sculpt` (in `.claude/skills/`) for every character or creature model.
> Then tell me where things stand and what's next.

## The repo

- **GitHub:** https://github.com/daveisherehaha-lgtm/Homestuck-Roblox-game. **The newest work is on the branch `phase1/black-king-and-crew`, pushed on 23 December at the owner's word and NOT merged: `main` is far behind it.** The repo is public. The owner said: do not merge, push or overwrite anything without approval, so ask before each push. Committing each finished piece to this branch is fine.
- **On this PC:** `C:\Users\Admin\Claude Code\Homestuck Roblox game`.
- **Read in this order:**
  1. `CLAUDE.md`: the rules the owners set. They are binding.
  2. `PLAN2.md`: the owner's second master plan, word for word: **this is the work now.** Stage 1 (the audit) is done: `AUDIT.md`. Stages 2 (maps), 3 (combat, boons, events, bosses) and 4 (mastery) and `PLAN3.md` are built. Stages 5 (the world), 6 (menus, progression) and 7 (performance, testing) are done too. **Start with the lists at the end of the last section of `HANDOFF.md`** (what is unseen). `PLAN3.md` is the owner's brief for player profiles and stickers (word for word; no sticker art is to be made by us). It took the place of the Profile redesign (7C). `STICKERS.md` says how the artists' stickers go in.
  3. `HANDOFF.md`: where the work stands. The newest dated section at the bottom wins over older ones.
  4. `README.md`: what's in the game.
  5. `SCULPT_STANDARD.md`: the quality bar for models.
  6. `.claude/skills/supaburb-sculpt/SKILL.md`: the method for making models. Claude Code loads it on its own from the repo.
- **Not in git:** `references/` (comparison sheets, panels and the comic's text index, kept on this PC), `backups/`, and the built `*.rbxlx`. Run `build.ps1` after you pull.

## Where things stand (2026-12-23)

| `PLAN.md` | State |
|---|---|
| Phase 1: models and places | Done. Every enemy is sculpted; Prospit, Derse, Alternia and the Veil are built |
| Phase 2 A: combat | Done. All 36 characters have their own attacks (`shared/Strikes`, run by `Combat.styled`); every boss has its own fight (`server/Enemies`) |
| Phase 2 B: PvBots | Done. A mode of its own on the session code (`shared/Bots`, `run.bots` in `server/Runs`) |
| Phase 2 C: PvP | Done. The rules between players are in `shared/Duels`. After changing anyone's attacks run `tests/pvp-damage.luau` and keep them level |
| Phase 2 D: lobby and social | Done. `server/Hangout`, `client/Hangout`, `shared/Hangout` |
| Phase 3: research and unlocks | Done. Files on the 36 characters (`shared/Research`) and the 30 others (`shared/FoeFiles`), run by `server/Research`, shown by `client/Files`; the last section of `HANDOFF.md` says what was and wasn't checked |
| Phase 4: Ancestor Archive | Done. `shared/Ancestors`, `server/Archive`, `server/AncestorFights`, `client/Forebears*`, `client/AncestorFX`; the last section of `HANDOFF.md` says what was and wasn't checked |
| Phase 5: God Tier | Done. Risen to, not bought: `shared/Ascents`, `server/Ascents`, `client/Ascents`, `server/GodTier`, `client/GodTiers`. No modelled costume pieces: the owner turned them down twice |
| Phase 6: trinkets and collections | Done. `shared/Cards`, `shared/Things`, `server/Cards`, `client/Album`; the last section of `HANDOFF.md` says what was and wasn't checked |
| Phase 7: Dream Bubbles, planets, relationships, secrets | Done. `shared/Bonds`, `server/Lands`, `server/Drift`, `server/Bonds`, `client/Bonds`, `client/Consorts`; the last sections of `HANDOFF.md` say what was and wasn't checked |
| Phase 8: skins and collections | Done. `shared/Skins`, `server/Skins`, `client/Wardrobe`, `client/SkinFX` |
| Phase 9: Roblox features and community | Done as far as it can be before publishing. `shared/Social`, `server/Social`, `server/Party`, `client/Trollian`. `HANDOFF.md` lists the owner's own steps |
| Phase 10: optional monetisation | Four passes, four packs of grist and five donations on sale at the owner's word. `shared/Shop` has the rules: nothing of Homestuck's behind a pass, nothing by chance |

**Done as well (asked for on 23 December, for after all the phases):** redoing the old models: maps, props and anything that looks worse than the newer work. Always from the panels. Done: the lobby's machines (`server/Machines`), the four Lands, the bubble and the Battlefield (`server/Grounds`), the salamander village, John's house, the shared pieces (`shared/Sets`), grist, the Alchemiter, the pads. The last section of HANDOFF.md says what was looked at and left alone.

Waiting on the owner, so don't start or ask again unless they bring it up:
- which human is remodelled after Bro (`client/HumanBroRevised.luau` is the approved standard for humans);
- pushing or merging the branch, publishing, renaming;
- a look at the robots and the Felt in play.

**Bots that play the game for you:** `tests/session-bot.luau` fights a whole session (`SessionBot("fresh")` is a clumsy new player: call `TestHook:Invoke("newbies")` on the Server first, then `_G.many({"john", "dave"}, {})` on the Client; results in `_G.M`, the log in `_G.L`, about 4.5 minutes for each session), `tests/trials-bot.luau` plays any God Tier trial. How to use them is at the top of each. `RUNDOWN.md` is a plain summary of the game for other people.

## How the owner likes to work

- **They are often on their phone, away from the PC.**
  - Send images and files with SendUserFile so they reach the phone.
  - Give a short status line every so often. They will ask "are u still going".
- **Speech:** they write casually with typos. Answer plainly and briefly.
- **Mute every Studio test.** They watch videos while you work.
- **Standing permissions they gave:** download comic panels and anything from official sources, commit finished pieces to the working branch, upload images to Roblox. Pushing and merging need a yes each time.
  - Publish to or rename the Roblox experience only when they ask for it, each time. They did on 24 December 2026: it is "[BETA] SUPABURB" now, private.
  - Never overwrite what is in the Team Create place without looking at it and keeping a copy first.
- **Model quality is what they care about most.** They rejected models that:
  - were generic capsules with painted details;
  - shared one template across characters;
  - didn't look like the comic.
  Follow the skill; don't take shortcuts.
- **Before you say a feature works, see it work in Studio.** Write what you checked and what you didn't in HANDOFF.md and in the commit message.
- **Overnight runs (only if they leave you working while they sleep):**
  - Mute the whole PC.
  - The owner has had a desktop PC since 23 December (one 3440x1440 monitor, sleep turned off). `tools/night.ps1` lowers the backlight, switches the monitor itself off and puts black behind it; Windows doesn't notice, so Studio keeps drawing. Any key or the mouse brings it back. Run it in the background; make a file `dark.stop` in `%TEMP%\supaburb-night` to end it.
  - On the old laptop a screen that Windows turned off kept waking, four times in a night. Don't use Windows' own display-off.
  - Ask for every permission up front, before they go.

## The Obsidian vault (on this PC only)

Every finished slice also goes into their vault at `C:\Users\Admin\Documents\SUPABURB Vault`:
- Add one note in `wiki/sessions/<date>-<slug>.md` (Why, What changed, Checked and not checked, Next).
- In the same transaction, update `wiki/index.md` and `wiki/log.md`, and refresh `wiki/hot.md`.
- Run `bash tools/vault-sync.sh`: it copies this file, `PLAN.md`, `CLAUDE.md` and `HANDOFF.md` to the vault's root. Those are copies: change the ones in the repo.
- The owner wants this kept up **while** you work, not only at the end: save what you know and commit before you start anything big, in case you run out.

To write it: plain edits to the files work (that is how the latest notes were made): the new session note, one line at the top of the list in `index.md`, one entry in `log.md`, "Last Updated" in `hot.md`. Copy the shape of the newest note.

## Build and test cycle

The tools are in `tools/`; each says how to use it at the top. Run the `.ps1` files from PowerShell with `& ".\tools\solo.ps1" name`, because `powershell -File` is blocked.

1. **Alone:** `tools/solo.ps1 <name>` builds a muted copy with `ServerStorage.TestHook` in it and opens Studio. Then, through the Studio MCP: `list_roblox_studios`, `start_stop_play`, and `user_keyboard_input` on the Client (wait 4 s, Return, wait 5 s, Return, wait 3 s) to get past the intro and the menu.
   - You wake up sitting: set `Humanoid.Sit = false`. For pictures, disable the ScreenGuis whose name has "Admin" in it.
   - Studio-MCP scripts get a fresh copy of each module, so profiles and runs look empty there. Use `game.ServerStorage.TestHook:Invoke(...)` (real modules) or the remotes in `CLAUDE.md`, about 1.5 s apart.
   - Collect errors yourself: `_G.errs = {}` and `LogService.MessageOut`.
   - `screen_capture` takes `camera_position` and `look_at_position`.
2. **Two players:** `tools/two.ps1 -Open 1`, start it as its header says, `-Wait 330`, `-Close`. Parts 1 to 11, one after the other (12 wants three players: put 3 in place of 2; four don't fit in this PC's memory, and three leave 0.1 GB: close everything else first) (4 is the lobby, 5 the files, 6 the archive, 7 God Tier, 8 the cards, 9 the Lands, 10 skins and outfits, 11 Trollian). Start `-Wait` straight after the test: it only reads logs that are newer than itself. Prompts don't show behind the main menu: part 4 leaves it first (`lobby` in `client.luau`). It needs about 8 GB of free memory, so 3 or 4 real players can't be opened on this PC: `TestHook:Invoke("four", "team" | "ffa" | "ffa3")` plays those matches with stand-ins.
   - **Phones:** before you start play, in Edit: `local D = game:GetService("StudioDeviceSimulatorService") D:SetDeviceAsync("samsung_galaxy_a06") task.wait(1) D:SetScalingModeAsync(Enum.DeviceSimulatorScalingMode.ActualResolution)`. Also `iphone_7`, `ipad_9th_generation`. It has to be set again for every place you open. A click is at the picture's x, and its y minus 58. `game.ReplicatedStorage.Audit:Invoke()` on the Client lists what is too small, cut off or off the screen; `Invoke("press", "FILES")` says where to click.
3. **Damage between players:** `require(game.ServerScriptService.PvpDamage)()` in the solo copy, 11 seconds for everybody.
4. **Close Studio when you stop testing** (`tools/solo.ps1 -Close`). Left open it makes the owner's PC lag. Never close a Studio you didn't open.
5. Finish with `build.ps1`, the notes, `tools/vault-sync.sh`, a session note and a commit.

**The comic:** `tools/comic/find.pl '(?i)words'` finds pages (`many.pl 5 'one' 'two'` looks for several things at once), `pages.pl from to` reads them, `panels.sh <folder> <pages>` downloads their panels; tile them with the sculpt skill's `sheet.ps1`.
**Edits:** `tools/lib.pl` gives Perl scripts `sl`, `sp` and `rep($text, old, new)`, which stops unless the old text is there exactly once. There is no Python or Node on this PC.

## What the last session learned the hard way

- `screen_capture` doesn't show a BillboardGui with `AlwaysOnTop`. `TestHook` has `mastery` and `sticker`; `two.ps1` goes up to part 15 (the Owner Dashboard).
- `✦ ✧ ✶ ✕ ▾` aren't in Roblox's fonts (an empty box); `★ ☆ ✓ × ▼` are. Set a label's size before it has a parent: changed afterwards, its letters can stay where they were.
- A player's `Run` attribute changes before `Runs` knows the run: whoever listens to it waits a step first.
- `UI.luau` is at Luau's limit of 200 locals: hang new things on the `UI` table.
- No 3D (layered) clothes on anybody: the owner said so.
- **Simulated clicks:** `user_mouse_input` with x and y often lands on the wrong button. Give it `instance_path` instead (no part of the path may share its name with a sibling).
- **Clicks that never arrive:** Roblox's chat window takes them. `UI.present` moves it aside.
- **Prompts in tests:** a ProximityPrompt only answers when it is on screen. Put the character by it and the camera behind them, then `InputHoldBegin`.
- A thin blob whose thin side lies along its own axis renders inside out. Lay a disc's axis along the surface, as the skill's Gotchas section shows.
- The pose loop runs in Edit mode too, so a head turned in a screenshot may just be idling.
- `sheet.ps1` used to skip jpgs; the copy in the skill takes them.
- **Panels:** `https://storage.homestuck.com/story/homestuck/media/images/panels/<act>/<file>.gif`. Zoom in before you trust a detail: Droog's buttons are hearts, and Clubs carries a hooked crowbar.
- A sculpted body in a ViewportFrame needs a WorldModel round it, or its joints fall in a heap. The bodies are built one at a time after joining, so the first look at one can take a few seconds.
- A test that kills "an imp" must pick the newest living one: a floor is full of others. A fresh spawn shield also stops a test's first hurt.
- Anything a client asks for on a timer counts against its limit of requests, and a player's own click is then refused. Reads (`READS` in `Main.server`) have a limit of their own.
- A dodge has to get you out of every follow-up as well. Test each move three ways: standing still, dodging, and stunned.
- Don't push players about from the server; their own client owns their body.
- A strife between players needs its own numbers (`shared/Duels`): abilities are tuned against crowds.
- A measuring script has to clean up after itself. Leftover stand-ins in `Combat.enemies` stopped the next run's shots and looked like a bug in the game.
- Never copy a page's words into the game: lines are written for it. Never invent characters or asset IDs, and leave out gore, cigarettes and brands.
- Seen once and never explained: the server took over the player's body, its position was NaN for a moment, and flying didn't work for the rest of that run.
