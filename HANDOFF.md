# SUPABURB: where the work stands (2026-12-20)

Goal: bring the whole game up to the standard of the main menu (black/white comic panels, Bangers lettering, lime highlights,
void/purple worlds, spirographs, checkerboards).

## How to work on it
- Edit the Luau files in `src/`, then run `.\build.ps1` to make `Homestuck.rbxlx`. Never edit scripts inside Studio: the build overwrites them.
- Close Studio WITHOUT saving before opening a new build.
- Canon Homestuck characters only. Players keep their own avatar and wear the character's shirt and pants. Do not change damage,
  cooldowns or hitboxes casually. Real catalog and audio IDs only. Read the header of `src/client/Style.luau` before touching UI.

## Done
- Menu, arenas and skies for all lands, aspect effects, damage numbers, ultimate comic panels.
- Comic HUD (`src/client/Hud.luau`), windows and side menu in the menu style. Checked in the lobby.

## Written but NOT checked on screen
- `src/client/Unlock.luau`: the page shown when a character is bought.
- `src/client/FX.luau`: first-landing introduction, pull through the gate, boss page, victory and defeat pages.
- `src/client/Hud.luau`: cooldowns, low health, boss health bar and party panel during a real fight.
- Main Menu now steps the player off the gate; results return to the lobby behind a checkerboard wipe.

## Known problem
- Once, after a session was started behind the open main menu, the camera stayed in the lobby for a while when the next session began.
  Main Menu now leaves the gate first, which should prevent it. Not retested.

## Left
- Test all of the above, then phone size, controller and two or more players.
- Credits page (`src/client/Menu.luau`): add the newer outfit makers listed in `src/shared/Characters.luau`.
- README still says 22 characters; there are 36.

## Update, 19 December 2026 (newest: this overrides anything older above)

`Homestuck.rbxlx` was rebuilt at 00:29 on 19 December and matches `src/`.

Done and seen working in Studio: unlock page with the player's own avatar (lobby Characters window), landing intro,
fight HUD, low-health red edge, boss page and boss bar, victory page, results window, return to lobby, defeat page,
phone fight layout (status card moves to the top left on touch).

Changed but not looked at since: boss outline in the boss intro, shorter land title, boon cards cleared on victory,
unlock page when buying from the main menu's character database, credits text.

Known problems, in order:
1. Phones: God Tier characters have no ultimate button. Roblox allows 7 ContextActionService touch buttons and the game
   binds 8, so HS_Ability3 gets none. Making the HUD ability panels tappable is the right idea, but
   ContextActionService:CallFunction is not allowed for game scripts. The tap must call the ability handler in
   Main.client.luau directly, and the stock Q/E touch buttons should then be dropped.
2. Phones: the boon cards cover some of the right-hand touch buttons (Heavy, Dodge, Block).
3. Results window after a real loss: the avatar picture on the left is empty (its WorldModel has no children). It
   was fine after a win. The cause is not confirmed; check the preview request limit and the dead character first.
4. Lobby: the glowing ball above the Cruxtruder covers the middle of the "CRUXTRUDER - COMPANIONS" sign. Raise the sign.

Never tested: two or more real players, controller, sound by ear, the ultimate slot when fully charged.
## Update, 19 December 2026 evening (newest: overrides the above)

Codex (ChatGPT) worked on a COPY: `Documents\Codex\2026-12-19\con\work\Homestuck-codex-copy`, published privately as
"Homestuck Codex Private" (universe 10790701639). It started from the 00:29 build, so it never had the 4 phone/results fixes.
Its newest cloud state is saved locally as `backups\codex-cloud-latest.rbxlx`.

Merged into `src/` (backup of src before the merge: `backups\src-2026-12-19-before-codex-merge`):
- `client/CodexAdmin.client.luau` + `server/CodexAdminServer.server.luau`: F4 admin panel (Studio, or the developers in OWNER_USER_IDS: 266002121 helladave, 3992502386 DOWNRIGHTCH33KY). Server validated.
- `shared/CompanionSprites.luau`, `client/CompanionsClient.luau`, `shared/Builders.luau`: companions as 2D sprite billboards.
- `shared/Companions.luau` (harder salamander/davesprite unlocks), `server/Data.luau` (fires `companionUnlock` reveal), `server/CompanionsServer.luau`.
- `client/UI.luau`: 3-way merged (4 fixes + Codex sprite cards in the companion menu).
- Fixed: `UI.showChar` crashed opening a GT outfit from the bag while a no-GT character was selected.
Checked in Studio: build starts, menu loads, admin panel grants everything, no script errors.

Companion art FIXED (19 Dec, later): all 7 use real Homestuck sprites, re-uploaded under the Supa Dupa Games group so they load in its game (IDs in shared/CompanionSprites.luau,
source PNGs in companion_assets/). Lil Cal alternates walk/walk2. Billboards are now sized in studs, no box outline.
Seen in Studio: lobby (all 7) and the Companions menu cards. ContentProvider:PreloadAsync reports Failure for these
private images even though they draw fine; check GetAssetFetchStatus while on screen instead.
Pesterchum chatter DONE: server/Pester.luau (lines for all 36 characters in canon quirks; fires on big hits, low health
(calls a teammate within 120 studs by name), 3-kill streaks, boss arrival, and calm lobby moments with the companion answering).
client/Pester.luau draws it; hidden whenever the HUD is (menus, cinematics). Hooks: Combat.onHurt, Runs kill + boss spawn.
Seen in Studio: hit line, companion exchange, quirk escaping. 2-player test (Server & Clients, Jade + Sollux): teammate call-out and boss lines both seen on both screens.
NOT seen: the 3-kill streak line. Boon-card overlap FIXED: the popup hides while the boon cards (ProgressUI "BoonOffer") are up and returns, lines kept, once one is picked. Seen in Studio.
The admin panel uses its own purple look, not Style.luau. The Codex victory animation (107379796892986) is not wired in.
4-fix session stopped before testing: reroll button position and the empty avatar picture after a real loss.

## Update, 20 December 2026: renamed to SUPABURB

The in-game name is now SUPABURB. It lives in one place, `Content.TITLE` (`src/shared/Content.luau`). The main-menu letter
tiles (`MenuWorld.buildLetters`) and the intro's title drop read it, so they now show 8 tiles. The tiles centre themselves from `#word`.
The intro plays one theme note per letter, so `Audio.THEME` went from 11 notes to 8 and still ends on the high note. The credits
now say "eight-note theme". The README, CLAUDE.md and this file's headings were updated too. The Roblox experience is still called
"CHECKERFALL"; the owner renames it.
Seen in Studio (muted test copy, Play solo): the intro ran into the main menu, the title reads SUPABURB on 8 alternating tiles,
centred on an even arc, and the console shows no errors (only the usual DataStore note). NOT seen: the tiles while
they fall, or the new 8-note theme by ear.

## Update, 20 December 2026: Strife (PvP) (newest: overrides the above)

New: `server/Pvp.luau`. There are four identical STRIFE PADs in the lobby, next to the training deck. The first player on a
pad hosts it and picks the mode from the menu in the queue window: 1 V 1, 2 V 2, FREE FOR ALL · 3 or FREE FOR ALL · 4.
Anyone who steps on joins that mode. The match is fought on a random land floor at z -6000.
- Everyone gets 250 HP and fights on the same numbers. No rung, upgrades, boons or crits, and ability damage is scaled ×0.6.
  Companion assists are off during a match.
- A KO is final: the fallen player wakes in the lobby. Leaving the game, FORFEIT STRIFE, or falling off the arena also count as KOs.
- Results: win +150 grist / +120 XP, loss +40 / +40, paid once by the server. Stats `pvp` and `pvpwins` are bumped.
How it hooks into combat: players in a match are entered in `Combat.enemies` as `pvp` targets. `Combat.foe(e, by)` decides
who may hit whom, so every existing ability works against rivals. `Combat.sameSide` keeps party heals and buffs on teammates.
Base: `backups/src-2026-12-19-before-pvp`.

Seen working in Studio:
- 1 v 1 with 2 real clients (Server & Clients): pads and queue, the match start, damage numbers (light 6/7/11, heavy 17),
  the KO toast and credit, rewards, the STRIFE WON results, the return to the lobby with normal health, and the arena cleanup.
  That test found the Jaspersprite heal-in-PvP bug, which is now fixed.
- After the redesign to generic pads (1 player only): the host's mode menu, a mode change resizing the seats, the gate's own window unchanged, no errors.
- 20 Dec, after the redesign and the SUPABURB merge: a 1 v 1 with 2 clients. A Studio-only test script was put in the
  test copy only, never in src/. It drove Player1's heavies through `Combat.handleAction` and all 12 checks passed:
  match start on pad 1, opposite teams, 250 HP, the landing shield, 17 damage per heavy, the KO, the loser leaving the
  match, the winner back in the lobby with normal health, the arena removed, and no rival entries left. Player1 saw
  STRIFE WON in the STRIFE RESULTS window. The Roblox Studio MCP was down (protocol error), so the check went through a test script.
NOT seen: 2 v 2, free-for-all 3/4, teammates not hurting each other, a host leaving the pad, and the loser's results
screen (in the test, Player2 still had the main menu open). These need 3 or 4 clients. Spectating and a rematch button
don't exist yet. Roblox's default health regen (1%/s) also runs during matches, so a KO takes slightly more than 250 damage.

## Update, 20 December 2026: Dream Bubbles (Stage 5 begun) (newest: overrides the above)

New: `server/Dreams.luau`, a social world at `Content.DREAMS` (0, 0, 9000). The lobby has a DREAM BUBBLES portal at (54, 0, 14),
right of the spawn: "Fall asleep" puts you there, and the gold slab in the middle ("Wake up") brings you back. While you're there your
`Floor` attribute is "dreams", so the client dresses a green sky full of other bubbles (`Arena` BUILD.dreams, plus particles and low
gravity in `Main.client`). Layout: a meeting island (board, spirograph, 8 benches) and six memory bubbles on floating checkerboard
stairs: John's house, the Frog Temple, LOHAC, Derse, Prospit and the Battlefield. Each one holds a memory fragment ("Remember"): it
shows a card the first time and pays 60 grist. A seventh, hidden room (green felt, a cue ball and an eight ball: a hint for the
Felt/Snowman story later) sits under the missing step on the Battlefield stair. Finding all 7 pays 500 grist and sets
`Secrets.dreamer`. They're saved in the new profile field `Memories`. Falling off puts you back at the meeting place, and so does dying
asleep. The SBURB GATE button wakes you first.
Seen in Studio (muted test copy, Play solo, a test-only script not in src/): 18/18 checks. They cover the world being built,
the portal prompt, pressing E on it for real, standing on all six stairs, all 7 memories paying 920 grist once and no more,
the secret flag, falling off, respawning asleep, and waking. I looked at the meeting place, five of the bubbles and the hidden room on
screen. The first look found every island floor glowing white (the rim was a full neon disc); that's fixed and was seen fixed.
No script errors in the Studio log.
NOT seen: two players there together, the card popups when several memories arrive at once (only the newest shows), personal
dream spaces, events, NPCs. Not built yet: personal spaces, group events, ghosts/NPCs. Stage 4 still lacks spectating.

## Update, 20 December 2026: Adventure foundation (Stage 6 begun) (newest: overrides the above)

New: `server/Adventure.luau` and `client/Adventure.luau`. There's a second lobby portal at (-56, 0, 14), left of the spawn: "ADVENTURE · LAND
OF WIND AND SHADE". "Go through" puts you in a salamander village at `Content.ADVENTURE` (9000, 0, 0). Its model is named Floor_lowas
and the `Floor` attribute is "lowas", so the client dresses the existing LOWAS horizon around it. The village has a plaza lamp, 7 huts,
small lamps, an oil sea to the north, the old pipe and a gate back to the lobby.
Consorts: 6 salamanders (the same PNG sprite as the salamander companion), each with a "Talk" prompt. The server runs every conversation:
a node's text plus up to 3 choices, and a choice is refused unless you're within 16 studs and it belongs to the node you were shown. The
client draws the comic-panel TALK window (`UI.talk`) and sends `Request("talk", i)`. Writing: consorts speak in lower case and say glub.
The Eldest's opening line changes once the quest is done.
First quest: the Lamplighter asks you to relight the three far lamps (by the oil, the old pipe and the rocks). It pays 150 grist once.
Progress is in the new profile field `Adventure` ({quest, lit, glubbed}). The relit lamps show lit only on your own screen. Secret: say
"Glub." to the very small salamander.
Shared change: Dreams and Adventure both set a `Safe` attribute (a Vector3). Falling off (client/Main) and respawning (Main) return you
there instead of the lobby, and the SBURB GATE button and leaving clear it.
Talking sprites: every companion/consort sprite can have a `talk` frame in CompanionSprites (mouth open). While one speaks,
`CompanionsClient.talk` flips to that frame. With no frame, it squashes the sprite from the top like a jaw. NO talk frames are uploaded
yet, so it's always the squash for now. Upload mouth-open PNGs to the group, put the IDs in CompanionSprites as `talk =`, and keep the
source PNG in companion_assets/.
Also fixed: the turtle consort's description said Land of Frost and Frogs. Canon is Light and Rain (LOFAF's consorts are iguanas).
Its unlock condition is unchanged.
Seen in Studio (muted test copy, Play solo, test-only scripts not in src/): 20/20 checks. They cover taking the quest by pressing E and
clicking the dialogue button by hand, the three lamps, the reward paid once, a choice refused from 40 studs, the glub secret, a bad
choice index ignored, falling off and respawning in the land, not being able to fall asleep from the land, leaving, and Dreams still
working with `Safe`. Seen on screen: the TALK window, the consort sprites, and the lamps lit after the fix (they were blowing out white
before). No script errors in the log.
NOT seen: the jaw squash moving (a still screenshot can't show it), pressing E on the lobby gate itself (the test entered by script after
20 s), and two players in the village. Not built yet: more lands, consort shops, encounters/imps, and the quest journal.
