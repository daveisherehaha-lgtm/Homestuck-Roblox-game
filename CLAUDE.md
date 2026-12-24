# SUPABURB: read this first

This is a Roblox fighting and roguelite game built from Homestuck: up to 4 players run Sburb sessions as canon characters.
Two people (and their Claudes) work on it together.

Read these before you change anything:
- `START_HERE.md`: what to do next, and what is on this PC.
- `NEXT_CLAUDE.md`: a handover for a fresh Claude: where things stand, how the owner works, the build and vault routines.
- `PLAN4.md`: the owner's brief for the Owner Dashboard, word for word, built. `PLAN2.md`: the second master plan, also built; its order and rules still hold. `AUDIT.md` is its Stage 1: the grades, and what to fix in which order. `PLAN.md` is the first one, done; its rules still hold. `PLAN3.md` is the owner's brief for profiles and stickers, built; `STICKERS.md` says how the artists' stickers go in (we never draw one).
- `SCULPT_STANDARD.md` and the `supaburb-sculpt` skill: required before you make or change any character model.
- `README.md`: what is in the game (lobby, 36 characters, boons, sessions, companions, menus).
- `HANDOFF.md`: where the work stands. The newest dated section overrides older ones. Add to it when you finish something.

## How the project works
- **Source of truth:** the Luau files in `src/`.
  - `src/shared` goes to ReplicatedStorage.Shared.
  - `src/server` goes to ServerScriptService.Server.
  - `src/client` goes to StarterPlayerScripts.Client.
  - File names set the script type: `*.server.luau` is a Script, `*.client.luau` is a LocalScript, and plain `*.luau` is a ModuleScript.
- **Build:** run `.\build.ps1` to write `Homestuck.rbxlx` (scripts only), or `.\build.ps1 -Out <path>` to build a test copy elsewhere. Rojo also works with `default.project.json`.
  - From an agent shell: run it with `& ".\build.ps1"` in PowerShell. `powershell -File` is blocked by the execution policy.
- **Never edit scripts inside Studio.** The next build overwrites them. Close Studio without saving before you open a new build.
- **Backups:** make one before any big change. Copy `src` into `backups/src-<date>-<reason>`.

## Rules the owners decided
- **Canon only.**
  - Only real Homestuck characters, with canon classpects, text colours, specibi and quirks.
  - God Tier exists only for John, Rose, Dave, Jade, Jane, Roxy, Dirk, Jake, Aradia and Vriska.
  - Never invent characters.
- **Avatars:** players keep their own avatar and wear the character's outfit (real catalog IDs in `src/shared/Characters.luau`).
- **Asset IDs:** use real ones only. Never make one up. When you upload something, list its ID in the code and its source file in the repo (see `companion_assets/`).
- **Balance:** don't change damage, cooldowns or hitboxes casually.
- **UI:** read the header of `src/client/Style.luau` first.
  - Comic panels, heavy ink outlines, square corners.
  - No gradients, rounded corners or soft shadows.
  - Use the 4px grid and the type scale.
  - Use the `S.*` helpers.
- **Keep what works.** Don't restart, duplicate or replace working systems, and don't reset player progress. Test both multiplayer and co-op.
- **Honesty:** don't say a feature works until you've seen it work in Studio. Write down in HANDOFF.md what you checked and what you didn't.
- **Text in chat lines:** keep it clean for Roblox's filters, e.g. Karkat swears in creative insults, not real swears.

## Map of the code
- **Server:**
  - `Main.server` handles the `Request` remote, including Studio-only `dev` commands.
  - `Runs` handles sessions, floors, the gate queue, the boss and kills.
  - `DirkRoom` builds Dirk's room, where PvBots starts and rests (`Runs` with `run.bots`; the rules are in `shared/Bots`).
  - `Pvp` runs the lobby gates and the strifes. `Mesa` and `Rooftop` build two of the places they happen in.
  - `Combat` handles damage and its `onHurt` hook.
  - `Enemies`, `World` and `Avatar` are what their names say.
  - `Data` covers profiles and DataStore saving (one server at a time holds a save, by its `_lock`).
  - `CompanionsServer` runs the companions.
  - `Exiles` is Can Town, the mail carrier and their errand, the court and the campfire in the lobby.
  - `Hangout` is Dad's study (piano, safe, inventory chest), the horn pile, the turntables and the Echeladder in the lobby.
  - `Research` runs the character files: finds, echoes, feats, what a followed file does to a session, milestones and titles.
  - `Archive` is the Ancestor Archive: how each ancestor is found, the room in the book, and the pages people step into (scenes, talk, winning). `AncestorFights` decides their moves. It listens to `Research.hook`, so that `Runs` never requires it.
  - `Cards` is the captchalogue: objects on the floors, the alchemiter, trinkets, made weapons and what a page of the album pays.
  - `Ascents` is how a God Tier is reached: the deeds, the bed on its floor and the ten trials. `GodTier` is what sets each apart in a session, and getting up once. `Combat` calls it.
  - `Reverie` is the six short games in the Dream Bubbles (`shared/Reveries` has the list and the pay, `client/Reverie` draws them). A save keeps `Reverie`.
  - `Adventure` is John's Land and every conversation in the world; `Lands` builds the other three Lands, `Folk` puts consorts down in them. `Drift` runs the Dream Bubbles that come and go, and the ghosts. `Bonds` is finding out who is what to whom, and the secrets.
  - `Boons` is what the boons do, on hooks in `Combat` (`worth`, `struck`, `casted`, `dodged`, `evaded`, `soften`, `stung`). `Events` is what happens on a floor and its twist; `Runs` calls it. `Events.force` is for tests.
  - `BossFights` is what is said in a boss fight and what the ground does in its second half; `Enemies.turn` starts that half with the numbers of `shared/Bosses`. `Audience` is three verses in front of a Denizen.
  - `Skins` is buying and wearing skins, plates and outfits. `Social` counts goals, badges, boards and cards; `Party` is parties and a private server's commands. `Shop` asks Roblox which passes somebody owns and answers every receipt (`Data.paid` keeps them; never pay anything out elsewhere).
  - `Machines` builds the Totem Lathe, the Punch Designix, the Cruxtruder and the Quest Bed in the lobby, after the comic's panels.
  - `Grounds` is what stands about on the floors of the four Lands, the Dream Bubble and the Battlefield, and the salamanders' houses. `World` calls it.
  - `Place` puts a player somewhere: always use it, never `PivotTo` by itself (a seated player took the sofa along).
  - `Pester` is the Pesterchum chatter: lines for all 36 characters.
  - `Owner` is the gate of the Owner Dashboard (F4): who may, how often, what was asked, the history. `OwnerActs` does each thing, `OwnerPlaces` is standing somewhere, looking in on a session and watching. Every action asks `shared/Owners` again.
  - `Mastery` counts each character's levels and challenges; `Stickers` gives, keeps and shows stickers.
  - `Life` is who walks about in the Lands, the stories, the visitors and the loose thoughts; `Rooms` the four hidden rooms under them.
  - `Guide` counts a new player's first steps and keeps the pinned goal.
- **Client:**
  - `Main.client` binds input and abilities.
  - `Aim` is taps on a phone, the camera lock and who a blow is meant for.
  - `UI` is the lobby side menu and its windows.
  - `Hud` is the in-fight HUD.
  - `Menu`, `MenuWorld`, `Intro` and `Database` are the main menu.
  - `FX` covers effects, cinematic pages and combat sounds.
  - `Audio` and `Settings` are what their names say.
  - `Pester` draws the Pesterchum popup.
  - `Duel` draws a strife's health bars and clock; `Spectate` is watching one.
  - `Hangout` is the piano's window, the dance floor, the sounds and the Echeladder's lettering for the server's `Hangout`; `shared/Hangout` has their numbers.
  - `Files` is the FILES window (characters, and everybody else), the slip under the objective and the echoes.
  - `Exiles` sculpts the four Exiles (`Underlings` loads it, like `Felt` and `Robots`).
  - `Scratch` sculpts Doc Scratch on the helpers in `Exiles`.
  - `Condesce` sculpts the Condesce, on the same helpers.
  - `English` sculpts Lord English, on the same helpers. He is an exhibit only (`Exhibits.arrived`), not an enemy.
  - `Forebears` is the bench and the motion for the six ancestors; `ForebearsA`, `B` and `C` hold two bodies each (the seventh is `Condesce`). `AncestorFX` draws their moves, `Archive` their figures and pictures in the room, `Signs` their signs in windows.
  - `Album` is the captchalogue album, the trinkets and the alchemiter in one window, and the slip for a new card.
  - `Bonds` is the wall of connections, the secrets page, and the people in the drifting bubbles; `Consorts` sculpts the four kinds of consort.
  - `Wardrobe` is the skins and outfits window, `SkinFX` what drifts round a skin, `Poses` the ways of standing and the emotes. `Trollian` is its window, the slips at the side and the lobby terminal's screens. `Shop` is EXTRAS (the passes), the GRIST window behind the grist bar, DONATE at the tip jar and the TOP SPENDERS board.
  - `Ascents` draws the ten trials. `GodTiers` has each God Tier's awakening, flight, victory pose and effects.
  - `Denizens` sculpts Typheus and Yaldabaoth, the only two the comic draws; `Lairs` puts them in their chambers (`server/Denizens`, `shared/Denizens`).
  - `Moons` draws Prospit and Derse: the skyline (called by `Arena`) and the look of the solid stones the server puts down with `K.moon` (`shared/Sets`).
  - `Alternia` draws the twelve trolls' home floors and `Veil` the Veil, both on `Moons`' kit. Colours in them are the comic's own; `Alternia.lit` and `Alternia.glowing` correct them for Roblox's lighting.
  - `TrollLands` paints the trolls' ten Lands and `Homes` Dave's roof, Dirk's and Jake's Land, `Houses` the homes of John, Rose, Jade, Jane, Jake and Roxy, `Shores` Light and Rain, Heat and Clockwork, Krypton and the Dream Bubble, on `Alternia`'s kit; `server/TrollGrounds` and `server/HomeGrounds` put down the solid stones they dress.
  - `BossFX` draws the ground of a boss fight's second half and of an audience.
  - `Carve` is `Sculpt.build` with patience: always build meshes through it. A client can hold about seven unfinished ones, and without it the eighth goes missing for the whole visit.
  - `ProgressUI` is GOALS, the upgrades, the boons, the first steps and the pinned goal.
  - `Kit` has what every window shares. `Kit.page` puts a window on any screen (on a phone: full width, dragged, an X that stays), `Kit.legible` makes a phone's letters readable, `Kit.sized` is for anything that depends on the screen's size. `Kit.brawl` (blows are falling) and `Kit.held` (the floor isn't over) say when to stay out of a fight's way: anything new that pops up goes through `Kit.turn`, and news from the server through `Data.news`, which wait for it.
  - `Pad` is a controller in the windows: the gold ring, B and VIEW, and the D-pad for what stands at the side in the lobby. `Menu` and `Owner` look after their own.
  - `Far` leaves out, on this screen only, the places too far away to see.
  - `Underlings` owns every sculpted body. What comes in crowds has a far version with a fifth of the triangles (`CROWDS`, `swap`).
  - `Grist` cuts the grist, on the floor and in the lobby's piles.
  - `CompanionsClient` and `Creatures` animate the companion sprites and the underlings.
  - `Mastery` is the mastery window and its ceremony, `Stand` the poses it gives, `Moves` the moves and finishers. `Profile` is the profile card, on `Cardwork`'s pieces; `Stickers` the collection, the tray and the pop-up.
  - `Owner` is the dashboard's window and its command line (`OwnerLine` reads it), `OwnerPages` the nine pages. `OwnerTag` has the shiny lettering, the nameplate over an owner and `Tag.mark(label, player)` for the badge beside a name; `OwnerNews` the arrival, announcements and messages.
- **Shared:**
  - `Owners` is the two owners, by user id: the only place to change them. `OwnerActions` is every action, what it takes and what it says, for the window and the server both.
  - `Objectives` is everything there is to do next, read from the save: the first steps, the main objective, the Lands, whoever you play, the week. A save keeps `Guide` and `Pin`.
  - `Mastery` has the levels, challenges and rewards; `Marks` the 36 signs as ink strokes; `Stickers` the list (empty until the art comes). Saves keep `Mastery`, `MasteryDay`, `Finish`, `Reach`, `Stickers`, `Quick`.
  - `Bots` holds PvBots: the pools of rooms, the bosses, the difficulty and the pay.
  - `Duels` holds the rules between players: balance, places, clock, teams and pay. Sessions never use it.
  - `Research` has the files on the 36 characters and what unlocks them, `FoeFiles` the 30 others, `Keepsakes` the objects found for them.
  - `Ancestors` has the seven ancestors: how they are found, their files, heirlooms and signs. A save keeps `Anc[id]` and `Heirloom`.
  - `Cards` has every card, code, recipe and trinket; `Things` the models of the objects. A save keeps `Cards`, `Trinkets`, `Looks` and `CardPay`.
  - `Bonds` has the 48 connections, their scenes and documents, and the 28 secrets. A save keeps `Bonds`, `White`, `Ghosts`, `BondPay`.
  - `Boons` has every boon and how a hand is dealt, `Events` every event and twist, `Bosses` every boss's second half and lines.
  - `Skins` has every skin, collection, holiday and plate. A save keeps `Skins`, `Wear`, `SkinPay`, `Plate`, `Outfits`.
  - `Social` has the goals, badges, backgrounds and boards. A save keeps `Week`, `Holiday`, `Badges`, `Face`.
  - `Shop` lists the passes, the packs of grist and the donations, and the rules to read before adding one. What has no number yet isn't on sale. A save keeps `Paid`, `Spent`, `PassPaid`.
  - `Ascents` has the five steps to a God Tier and the numbers of the trials. A save keeps `Ascent[id]`.
  - `Paint` corrects a written colour for Roblox's lighting (`lit`, `glowing`).
  - `Progress.EASE` is how much gentler somebody's first three won sessions are, step by step; `Progress.ease` picks the step (`Runs`, `Events`).
  - `Sets.part` lets thick solid parts stop the camera and shots (`CanQuery`); state it yourself to say otherwise.
  - `Strikes` holds each character's own light and heavy attacks as data (all 36); `Combat.styled` runs them.
  - `Characters` (all 36), `Companions`, `CompanionSprites`, `Content` (lands, gate, title), `Progress` (economy numbers) and `Net` (remotes).

## Testing in Studio
- **Keys (Studio only):** `]` grants grist and rung 12. `[` in a session skips to the boss; press it again to drop the boss to 5%. F4 opens the Owner Dashboard (in Studio everybody is an owner, unless `workspace.TestOwners` lists user ids).
- **From a script:**
  - Fire `ReplicatedStorage.CodexAdminRemote:FireServer("grantEverything")` or `("select", {id="jade", form="O"})`. It only exists in Studio, for the older tests.
  - `return require(game.ReplicatedStorage.Shared.OwnerBot)("reward")` on the Client of a solo copy tries every action of the dashboard, one part at a time (`tests/owner-bot.luau`).
  - Call `ReplicatedStorage:FindFirstChild("Request", true):InvokeServer(cmd, ...)`. Commands: `enter`, `ready`, `equip`, `dev`/`boss`, and so on. It's rate-limited, so wait about 1.5s between calls.
- **Player attributes:**
  - `Run` holds the current run id.
  - `CombatT` and `HitT` hold the last combat and last hit times.
  - `Companions` lists the equipped companions as "a,b".
  - The character carries `CharId`.
- **Tools:** `tools/solo.ps1` opens a muted test copy, `tools/two.ps1` runs the two-player tests, `tools/film` with `solo.ps1 -Film` is for filming (`cover/promo` cuts the videos), `tools/comic` searches the comic and downloads panels. `NEXT_CLAUDE.md` has the whole routine.
- **Testing with the Roblox Studio MCP:**
  - Studio-MCP scripts get a fresh copy of each module, so module state (profiles, runs) is empty there. Drive the game through the remotes above instead.
  - For two players, run `tests/two-players/run.ps1 -Part 1` (then 2, 3 for strifes, 4 for the lobby, 5 for the character files, 6 for the Ancestor Archive, 7 for God Tier, 8 for cards and alchemy, 9 for the Lands, the bubbles and connections, 10 for skins and outfits, 11 for Trollian, 12 with three players for a whole session and a watched strife, 15 for the owners' dashboard against an ordinary player, 16 for the games in the Dream Bubbles): it plays both through the game and prints what passed. By hand, set the Test tab to "Server & Clients".
- **Sound:** mute every test (the Studio Mute toggle, or set each Sound's Volume to 0). The owner watches videos while you work.
- **Saving:** works in the Roblox place since 24 December 2026 (API access is on), **also in a Studio playtest of it: that writes to the real saves.** So never use dev keys or the dashboard there (a test purchase gives nothing, by design); test in a copy (`tools/solo.ps1`), where the HUD says it isn't saving, which is expected.

## Working together
- **Roblox home:** "[BETA] SUPABURB" ("CHECKERFALL" until 24 December 2026), owned by the group Supa Dupa Games (980596196): universe 10790974756, place 103553484968448, Team Create on. Published privately: only the owners and collaborators can play. Never make it public without the owner's word. Roles: Supa (helladave, owner) and Dopa (DOWNRIGHTCH33KY). The older "Homestuck Codex Private" (universe 10790701639, user-owned) is Codex's copy; don't develop there.
- **Name:** in game the title is SUPABURB (`Content.TITLE`); on Roblox it is "[BETA] SUPABURB". Rename or publish only when the owner asks, each time.
- **Team Create and src/:** `src/` stays the source of truth. To put a version in: look at what is in the place first and keep a copy, then open the build in Studio and use File → Publish As → Supa Dupa Games → [BETA] SUPABURB → Overwrite. Scripts edited only in Team Create are lost at the next copy from src.
- **Git:** this folder is a git repo on `main`.
  - Built places (`*.rbxlx`) and `backups/` are not tracked. After you pull, run `build.ps1`.
  - Pull before you start. Make small commits. Say in each commit message what you checked in Studio.
  - When you edit the same file at the same time, merge by hand; don't overwrite the other person's work.
- **Uploaded assets** belong to whoever uploaded them. Private images only render in places owned by the same account or group, so a Roblox group is the long-term fix.
