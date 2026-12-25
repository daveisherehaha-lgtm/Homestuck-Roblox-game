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

## Update, 20 December 2026 (night): Stage 7 story, PvP spectating, Stage 8 shared progression (newest: overrides the above)

**Stage 7, the Midnight Crew and Snowman (`server/Story.luau`).** Nobody tells you about it.
- Four playing cards are hidden around the game:
  - the clubs on the lobby floor near the west rail (-58, -30);
  - a diamond on the bed in the Derse dream bubble;
  - a heart behind the third hut in the salamander village (the frog-watching salamander hints at it);
  - the ace of spades on the Felt's pool table in the hidden dream room.
- With all four, the black door at (-64, 4, -40) opens on the Crew's back room: a card table, a vault, Slick, Droog, Boxcars and Deuce. They are carapacian rigs with suit badges and white ink outlines.
- Slick offers a deal and Droog gives the job: take the eight ball from the Felt's room.
- Taking it moves you to Snowman's own table (Content.FELT, one arena per fight). She says "Put it down." You can put it back, or fight her.
- She can't die. Her life holds the universe up, so `Combat.damageEnemy` stops at `e.minHp`, and at 30% she yields.
- Slick pays 100 grist if you spared her and 400 if you beat her, once. Progress is saved in `profile.Crew`.
- Dying in the fight, the "Wake up" pad, or the SBURB GATE all end the fight cleanly.

**Imps.** The Worried One's quest: 5 imps at the old pipe, 120 grist.
- Imps only chase players in the same `Zone` attribute (new; Enemies.targetPlayer reads Run or Zone) and stay leashed to the pipe.
- They come back 12 seconds after dying.
- Kill credit goes through `opts.onDeath` on the enemy. Runs still owns `Enemies.onKilled`; wrapping it broke depending on script load order.

**PvP spectating (`client/Spectate.luau`).**
- KO'd fighters now keep watching the match (`Watch` attribute, `ReplicationFocus` on a fighter still standing).
- Anyone can press the SPECTATE post at (-11, 0, 58), beside the strife pads. A strip at the top of the screen says who you're watching, with NEXT and STOP.

**Stage 8, shared progression.**
- New milestones: strife wins, dream memories, world quests, the Crew's cards. New daily: fight 2 strifes.
- Quests, memories and the Crew's payment give Echeladder XP. Imp kills count toward kill goals.
- The Salamander Consort companion now also unlocks by relighting the village lamps (`unlock.alt` secret `village`).
- Companions say a line when you arrive in the dreams, the village, the back room or Snowman's table (`places` in shared/Companions).
- Four earned emotes in the EMOTES window: GLUB, LAMPLIGHTER, THE DEAL, SLEEPWALK (`Progress.emotes`). They are procedural poses (client/Poses), checked by the server (`emote` request) and seen by everyone nearby.

**Fixed.** Lit lamps were stored by number, so a profile with only lamp 3 lit had a gap in a numbered list, which a DataStore refuses. Now they use string keys (`lit.l3`).

**Seen in Studio.** Every check ran on a muted test copy, Play solo, with test-only scripts that are not in src/.
- Stage 7: 39 of 40 pass. The miss is a test artefact: regen heals chip damage at a million HP. In the first run, imps killed the test character.
- Spectating: 5 of 5, against a stand-in match.
- Stage 8: 22 of 23 pass. The miss is correct: SLEEPWALK needs all seven memories, and the test remembered six.
- Seen on screen: the Snowman table with her dialogue and boss bar; the Crew's room after it was relit, with Slick's dialogue; the Felt's room; the card pop-up; the spectate post. No script errors in the log.

**NOT seen.**
- Spectating with two real players (it needs Studio's two-player test).
- The earned emotes' poses on screen (a pop-up covered them).
- The companion arrival lines on screen.
- Two players in the back room or the village.

**Note.** A test copy showed Studio's "Compatibility lighting is sunset, migrated to Voxel" notice, and the lobby looked darker in it. The real place will get the same migration. Check the lobby's look under Voxel or Future lighting.

## Update, 20 December 2026 (early morning): lobby, place music, canon weapons, guns that shoot (newest: overrides the above)

**Lobby (`server/World.luau`, `dressLobby`).** Only parts were added; every prompt and pad stays where it was.
- The Sburb machines are built out: a cruxite totem on the Totem Lathe, keys and a punch-card screen on the Punch Designix, the Cruxtruder's lid, crank and red 4:13 timer, the Alchemiter's arm and scanner.
- Also new: a headboard and columns at the Quest Bed, red edges on the strife deck, a rug and lamps in the lounge, 11 pools of light, and a SUPABURB comic panel over the gate (`Content.TITLE`).

**Place music (`client/Audio.luau`).** New moods for the dream bubbles, LOWAS, the Crew's room and the Felt. They are picked from the `Hideout`, `Zone` and `Floor` attributes, and only swap between "game" and the place moods. No new audio IDs.

**Canon weapons (`shared/Builders.luau`, section "canon weapon models").**
- `Characters.model` names a model; `weapon` still names the kind, so attack style, damage and hitboxes are unchanged.
- Each model is drawn piece by piece from the MSPA wiki file named in its note: grip frame, -Z toward the tip.
- Melee models have `scale` and `tilt` (forward from the hanging hand). `dual` builds one in each hand.
- Built so far:
  - The benchmark: John's Warhammer of Zillyhoo and Dave's Caledscratch.
  - Guns: Jade's hunting rifle, Roxy's laser gun, Mom's rifle, Eridan's Ahab's Crosshairs, Grandpa's flintlocks, Jake's Berettas.
  - Melee: Rose's Needlewands, Vriska's Fluorite Octet, Karkat's Sickle, Kanaya's lipstick chainsaw, Terezi's Dragon Cane (drawn), Feferi's Ψdon's Entente, Meenah's 2x3dent, Nepeta's Claw Gloves, Gamzee's Deuce Clubs, Tavros's Jousting Lance, Jane's Skaia War Fork, Bro's Unbreakable Katana, and a plain katana for Dirk.
- **Not modelled yet**, so they keep the old stand-in:
  - Aradia (the wiki has no whip art).
  - Sollux (2x3dentKind, but no weapon of his own is drawn).
  - Equius, Horuss and Dad (fists).
  - The other dancestors: Damara, Rufioh, Kankri, Meulin, Porrim, Latula, Aranea, Kurloz, Mituna, Cronus. Their kinds need their own art first. Don't copy a troll's weapon onto a dancestor.

**Guns shoot (`server/Combat.luau`, `GUN`).**
- Riflekind and 2xPistolkind light attacks fire a server projectile instead of a swing.
  - One raycast stops the shot at the first wall; `Combat.projectile` tests the hit.
- Magazine and reload: rifles 6 shots and 1.4 s, pistols 12 shots and 1.2 s. The pistols alternate hands.
- The heavy attack is a piercing shot.
- **Balance:** damage reuses the melee numbers (LIGHT 10/12/18, heavy 28). A shot hits one foe where a swing hits everyone in reach, and the magazine pays for the 50-70 stud range. Tune `GUN` together with the owner.
- What players see (`client/FX` `H.shot`, `H.reload`, the bullet branch of `H.proj`): a tracer from the gun's own Muzzle part, a flash and light, recoil poses, and the existing library sounds (`shot`, `tick`, `snap`).
- **Aiming:** each gun hangs off a `Pivot` part jointed to the hand (`Aim` weld). For each shot, the client swings that joint onto the aim, so the barrel points where the bullet goes. Players' own animation packs bend the arm their own way, so the arm pose alone didn't line the barrel up.

**Seen in Studio.** Muted test copies, Play solo, test-only scripts not in src/.
- Guns: 42 of 42 checks pass for all six gunners: models and muzzles, a hit at 30 studs, the reload, no shot during it, the heavy shot through two foes, and a wall stopping a shot.
  - Every gun's barrel measured 0.93 to 1.00 forward mid-shot, in both hands.
  - Eridan's rifle was seen level with its tracer.
- Melee: all 13 new models build and clear the floor at idle (0.30 to 1.64 studs). Twelve were seen on screen, some mid-swing.
  - Terezi's dragon head sits behind her fist and barely shows from the front.
  - A raycast confirmed the corner-wedge orientation the dice use.
- A first gun-pose clip didn't end at rest. Poses' self-check failed, and that stopped the client scripts from loading. It was fixed and the client was rechecked with no errors.

**NOT seen.**
- Guns with two players, or in PvP.
- Gun sounds by ear (tests are muted).
- The dice's pips (not drawn).
- Weapons in the character menu previews (Dolls and UI pass `model` through, but the previews weren't looked at for the new models).

## Update, 20 December 2026 (afternoon): every roster weapon modelled (newest: overrides the above)
- **Twelve more weapon models** (`src/shared/Builders.luau`, assigned in `Characters.luau`):
  - Aradia's coiled leather whip. Whipkind is hers in canon.
  - Sollux's mustard 2x3dent, with red and blue psionic light at its two ends.
  - Mituna's red and blue psionic orbs (Psionics). The colours follow Sollux's.
  - Latula's skateboard.
  - Damara's and Cronus's wands.
  - Rufioh's wooden lance.
  - Kankri's harvest sickle.
  - Meulin's claws.
  - Porrim's lipstick.
  - Aranea's six-sided dice.
  - Kurloz's stitched clubs.
- **These are not named canon weapons.** The wiki couldn't be read (Fandom refuses automated access). So each Beforan troll's model is a weapon of the kind `Characters` already gives them, in their own colours. Per the header of `Characters.luau`, those kinds follow what they carry or what their Alternian counterpart fought with. None copies a named canon item (Feferi's Entente, the Fluorite Octet, the Deuce Clubs and so on). Replace any of them if canon art turns up.
- **Fists stay empty:** Equius, Horuss and Dad fight with their fists.
- **Detail pass on older models:**
  - Karkat's sickle: grip bindings, rivet, bright inner edge.
  - Both katanas: pommel cap, guard rim, spine line.
  - Kanaya's chainsaw: the chain round the bar and its nose.
  - Nepeta's gloves: wrist strap and rivets.
  - Jane's fork: collars.
  - Vriska's dice: numbered 1 to 8.
  - Terezi's dragon head: now caps the cane above her fist.
- **Floor clearance:**
  - Rifles are now carried tilted up between shots (`hold = ANG(1.0,0,0)`); each shot still swings them onto the aim through the Pivot weld.
  - 2x3dents are shortened (half-shaft 3.0) and tilted 1.3.
- **Build:** `build.ps1` now writes `Lighting.Technology = Voxel`. Studio's new "Lighting Technology Migration" notice blocked play-testing the build.
- **Checked** in muted test copies, now driven through the Roblox Studio MCP, which works again:
  - All 33 weapon models clear the floor (33/33, lowest point above the feet).
  - No script errors.
  - Seen on screen in a lit lineup: Aradia, Vriska, Karkat, Kanaya, Terezi, Sollux, Damara, Cronus, Rufioh, Mituna, Kankri, Meulin, Porrim, Latula, Aranea, Kurloz, Eridan's carried rifle.
- **Not checked:**
  - Jane, Dirk, Bro, Nepeta, John, Rose, Dave, Jade and the guardians after this pass. Their changes are small additions.
  - Weapons mid-swing.
  - The menu previews.
  - Two players at once.
  - Both sickles and the skateboard are now turned a quarter turn about the handle (`turned()` in Builders) so they face the camera behind the player: seen in Studio from behind, all three clear the floor.

## Update, 20 December 2026 (evening): Beta Kids combat overhaul, Phase 2 (newest: overrides the above)
The owner's "Combat animation, God Tier and lobby overhaul" brief says: Dave, John, Rose and Jade first, then STOP for the owner's review.
**Do not start the Alpha Kids, trolls, God Tier outfits, lobby, Alchemiter or strife pads until the owner approves this milestone.**
- **What changed**
  - New `src/client/Kits.luau`. FX offers each swing, shot, cast and ultimate to it first. Only the four kids have kits; everyone else is unchanged.
  - Presentation only. No server file changed: damage, cooldowns, hitboxes and timing are untouched.
  - New pose clips and per-character idles and fighting stances in `Poses.luau`. Idles are looked up by CharId first, so the menu idles are unchanged.
- **The four kits**
  - **Dave (Time)**
    - Low guard, with a head nod to a beat.
    - One-handed draw cuts drawn as clock arcs with hour ticks. Each is echoed a beat later in orange.
    - The spin cut leaves afterimages.
    - Heavy: a Time dial at his feet, an afterimage, the world greys out for a moment, and time fragments hang in the air before they fall.
    - Flash Step leaves a chain of afterimages. Rewind turns the screen sepia for him, with a dial at his feet that runs backward.
    - Ultimate, about 2.3s, skippable:
      - The Time sigil rises behind him with its hands running back to twelve, and the world greys out.
      - The field becomes a clock face with one hand sweeping round it, and his duplicates arrive.
      - Then it all shatters.
  - **John (Breath)**
    - Zillyhoo propped on his shoulder, bouncing.
    - Overhead smash, golf swing, helicopter hop and a pogo heavy.
    - Air streaks, a ring of pushed air, dust, and the Breath swirl unrolling on every landing.
    - Ultimate: a tightening cyclone of streaks and lifted debris while he spins up it. The camera spirals up the funnel, then he slams down.
  - **Rose (Light)**
    - She hovers in combat and drifts back as she casts.
    - Threads of light pulled from the wands and stitched through.
    - A circle glyph that collapses and flares, and a Seer's eye that opens before rays fire.
    - Seer's Insight draws branching paths across the ground.
    - Ultimate: the lights go out, a glyph is drawn round her, then the eye opens into light across the floor.
    - Rose is the canon **Seer of Light**. The brief called her Void, which is Roxy's aspect, so her look is Light, with the darkness only as the build-up.
  - **Jade (Space)**
    - She kneels for the Rifle Shot.
    - Portal hoops on every muzzle, and a space ripple on the heavy shot.
    - Wireframe cubes that fold and unfold for Spatial Shift, and floor squares that contract for Scale Warp.
    - Ultimate: a starfield and a ruled sphere of space compressed into one point, shot as a dolly zoom.
  - Every ultimate shows a small side banner instead of the full comic page, and shades the screen only for players within 70 studs.
  - While a cinematic plays, anything standing between the camera and the caster is hidden for the caster.
  - The shared burst, vortex and blink effects are skipped for about a second when a kit has drawn its own.
- **Checked in a muted Studio test copy** (with a contact sheet of recordings, and stills):
  - All four kids' light combos and heavies.
  - Dave: Rewind, Temporal Duplicate, ultimate.
  - John: Pogo Slam, Windy Thing, ultimate.
  - Rose: Needle Volley, Seer's Insight, Fortune's Favour, ultimate.
  - Jade: Rifle Shot, Scale Warp, ultimate.
  - No script errors.
- **Not checked**
  - Dave's Caledfwlch Flurry: his Flash Step landed him on a lobby strife pad, and its queue panel covered the view.
  - Jade's Spatial Shift destination: she left the frame.
  - Breath Gale, Zephyr Rush and Light Lance.
  - Jade's ultimate after shrinking its sphere and flash.
  - The new idles and fighting stances while in combat.
  - Two players at once.
  - Hit reactions and movement (run) animations were not reworked.

## Update, 20 December 2026 (night): rooftop training, Echeladder rewards, ultimates shot as [S] pages (newest: overrides the above)
The owner liked the Beta Kids' direction ("starting to get there") and asked for three things:
- Make the ultimates cooler, more cinematic, and more their own.
- Move training out of the lobby into an area of its own.
- Let players level up from training, within a whole level system.

The other phases (God Tier, lobby rework, the rest of the roster) are still waiting for the owner's go-ahead.
- **Ultimates (`Kits.luau`)**
  - Each Beta Kid's ultimate now plays as a Homestuck [S] page, for the caster only:
    - The command is typed in their text colour, top left: "[S] DAVE: STOP TIME.", "[S] JOHN: BE THE WIND.", "[S] ROSE: SEE THE LIGHT.", "[S] JADE: MAKE SPACE.".
    - Comic focus lines close in during the wind-up.
    - On the hit, the camera holds for 0.14s while the picture goes to ink.
    - Then the move's name is lettered in.
  - The camera now also hides any scenery between it and the kid, not just enemies.
- **Training (`server/Training.luau`, `Content.TRAINING`)**
  - The lobby's Strife Deck is now a gate up to Dave and Bro's rooftop in Houston.
  - Practice imps that don't hit back stand on the roof. They are the old lobby dummies, moved.
  - The strife drill on the roof sends tougher waves; `Progress.drillWave` sets what each wave sends.
  - Each cleared wave pays `Progress.drillXP` to everyone on the roof. A drill ends when a wave's 75s runs out or the roof is empty.
  - The best wave is kept in `profile.Training.best`.
- **Echeladder (`Data.addXP`, `FX` echeladder)**
  - Every rung climbed pays `Progress.rungGrist(rung)` (25 × rung).
  - Level-up now shows a ladder card that lights rung by rung to the new one, with the grist it paid. It also names any God Tier that this rung opens.
- **Checked in a muted Studio test copy**
  - The lobby gate takes you to the rooftop (Floor "rooftop").
  - The roof is lit, with its props and skyline.
  - Wave 1 spawned 4 imps; clearing it paid XP (rung 1 to 2).
  - The rung toast showed +1875 grist across rungs 3–12.
  - The ladder card appeared and climbed.
  - Dave's and Jade's [S] pages: caption, focus lines, the lettered name on Dave's hit.
  - John's and Rose's ultimates still play, recorded (their caption corner wasn't checked).
  - No script errors.
- **Not checked**
  - Drill waves past 2, the 75s timeout, and two players on the roof.
  - The rooftop gate and floodlight after being moved off the spawn's camera line.
  - Whether the ink frame on the hit is visible to the eye. It lasts 0.14s; the recording shows a pale wash.

## Update, 20 December 2026 (late night): God Tier corrections and the lobby's strife plaza (newest: overrides the above)
- **God Tier (Phase 4)**
  - The alpha kids' invented coat/cape/boots are gone. They now wear the pieces their class wears in the comic's art of them ascending, built by `Builders.gear` (new pieces: hood, tiara, suit, tee, puff, dress, tails, shortcape, culottes, briefs, gloves, cuffs, shoes):
    - Jane, Maid of Life: khaki hood and dress, puffed sleeves, dark ragged tails.
    - Roxy, Rogue of Void: navy hood and suit, light cuffs.
    - Dirk, Prince of Heart: maroon hood with the pink tiara, culottes, long gloves, the heart on his shirt (`gtSign`).
    - Jake, Page of Hope: pointed yellow hood, short cape, red belt, shorts, bare legs.
  - **Trolls: the owner asked that Aradia's and Vriska's God Tier only swap the catalog outfit, like the beta kids. Nothing modelled.** No Vriska / Thief of Light God Tier shirt exists in the catalog (searched), so she keeps her catalog God Tier pants with orange body colour.
  - The only catalog alpha-kid God Tier item found: "Rogue of Void / Homestuck classpects (+)", shirt 12662178451 (Roxy). Not used yet; Jane, Dirk and Jake have none.
  - Uncertain: no Life, Hope or Void glyphs on the shirts; the exact shoe colours; whether Roxy wears a scarf.
- **Lobby (Phase 5)**
  - **Duplicates removed.** The Quest Bed no longer opens the characters menu (the Alchemiter does that). Lying on it ascends whoever you are playing: it buys their God Tier if the rung and grist allow, then plays the transformation. It says so if they have no canon God Tier or already have it. The select logic is one function in `Main.server` (`select`) shared by the request and the bed.
  - **Alchemiter remodelled** after the comic: a stepped plinth, a round pad with an etched hexagram, the cruxite totem on a pedestal, a pipe cluster at the back corner with an arm over the pad to a scanner head and a scan beam. Moved to (-46, 0, -6).
  - **Strife plaza (99 Nights style).** A row of six pads in the middle, each under a sign that faces the spawn and shows a live count: Dream Bubbles, Adventure, Sburb Session, 1 v 1, 2 v 2, free-for-all (4). Positions: `Content.plazaPad(i)`; `Content.GATE_PAD` is pad 3.
    - Session: `Runs` writes "n / 4 · Ns" on its sign (`Runs.sign`). The pad radius is now 5, like the others.
    - Strife: each `Pvp` pad has a home mode it resets to when empty; the host can still switch it. Its sign shows the mode and "n / size".
    - Dream Bubbles and Adventure have no prompt any more: stand on the pad 1.5s and it takes you (`Main.server`).
    - The spirograph and the spectate post moved behind the row (`Content.PLAZA`). The old pad row, dream portal, adventure gate and gate pad are gone.
- **Checked in a muted Studio test copy**
  - Jane, Dirk, Jake, Roxy God Tier, front view; Aradia and Vriska God Tier with no modelled pieces.
  - The session, 1 v 1 and free-for-all signs count a player on and off; the Adventure pad took me to the Land after standing; the Dream Bubbles pad took me to the dream; the gate button lands on the session pad.
  - Quest Bed: Karkat gets "never reached God Tier in canon"; John at rung 12 bought God Tier and transformed ("GOD TIER HEIR OF BREATH"); a second use says "already God Tier".
  - All six signs readable from the spawn; the new Alchemiter from two sides. No script errors.
- **Not checked**
  - The Quest Bed's "rung too low" message (the first try had the camera away from the prompt).
  - Two players on one pad, or a full match / session started from the new pads.
  - The God Tier backs, and Jake's bare legs after the fix.

## Update, 20 December 2026 (small hours): one gate, every mode; God Tier with nothing modelled; the rooftop rebuilt (newest: overrides the above)
The owner tested the last build and asked for three fixes: no modelled God Tier pieces anywhere, a lobby where you step on a pad and *then* pick the mode, and a rooftop that actually looks like Dave's.

**God Tier (Characters, Builders, Avatar).**
- The alpha kids' modelled God Tier pieces are gone: gtGear, gearColors and gtSign are removed. Builders and Avatar are back to how they were before 52eaf62.
- Roxy wears the catalog Rogue of Void set (by Arsen_Lupin's "Homestuck classpects"): shirt 12662178451, pants 12662181755.
- The catalog has no God Tier for Jane (Maid of Life), Dirk (Prince of Heart) or Jake (Page of Hope); it was searched by name and by creator. Like Vriska, they get the colour swap only: gtLook in their God Tier colours, gtOutfit 0. If anyone finds or uploads real outfits for them, put the IDs in gtOutfit.

**The Sburb Gates (World, Pvp, Runs, Main, UI, Content).**
- The plaza now has four identical gates (`Content.plazaPad(1..4)`). The first player on a gate hosts it and picks any of eight modes in the queue window: SBURB SESSION, ADVENTURE, DREAM BUBBLES, ROOFTOP TRAINING, 1 V 1, 2 V 2, FFA 3, FFA 4.
- The window shows two rows of mode cards, each with its colour bar and who it's for.
- Each gate's sign and rings take the chosen mode's colour, and the sign shows the count and the clock.
- Server/Pvp runs every gate (`Pvp.MODES` has size, min and wait for each mode). The co-op modes go with whoever is on the gate; strife modes need every seat filled.
- Main registers the starts for the modes outside Pvp with `Pvp.setStart`: session → `Runs.startParty`, and Adventure/Dreams/Training `.enter` for each player.
- Removed: Runs' own gate-pad queue, the solo-pad loop, and the Training gate. `Content.GATE_PAD` is gate 2, where the menu's SBURB GATE button puts you.
- New lobby dressing:
  - Dave's turntables (decks, mixer, speaker stacks, record crates) where the strife deck was.
  - Gems of all 16 grist types piled round the Alchemiter and the Cruxtruder.
  - The seven gates stacked in the sky over the plaza.

**The rooftop (Training, client Arena).**
- The roof is rebuilt after [S] Dave: Strife: a tar roof on a tall brick block with lit windows, a brick ledge with a concrete cap, the stair bulkhead, the water tank and AC units.
- In the far corner stands a red and white lattice radio mast with a light on top.
- About 25 crows sit on the ledge, the bulkhead and the tank; seven smuppets lie about the roof.
- A dark red Houston skyline surrounds it, kept below the roof in front of the sun.
- Client-side (Arena `rooftop`): a sunset LOOK, and the spiral sun (a red disc with a yellow-to-orange spiral arm, turning slowly). Sixteen crows wheel overhead, flapping and banking.
- Bug fixed on the way: the roof model was parented to `workspace`, not `workspace.World`, so the client never found the rooftop and showed lobby lighting there.
- Kept as before: the drill, the practice imps, the return pylon.
- Also restored: a stray "a" had been typed in front of line 1 of client/Kits.luau, uncommitted, which would have broken every kit.

**Checked in a muted test copy (one player):**
- Gate 2 counted me ("1 / 4 · 17s"); the window showed all eight modes, with the depth button for the session only.
- From the same gate:
  - ROOFTOP TRAINING → Floor "rooftop";
  - ADVENTURE → "lowas";
  - DREAM BUBBLES → "dreams";
  - SBURB SESSION → run "run1";
  - 1 V 1 waited for a second player.
- God Tier:
  - Roxy wore the Rogue of Void templates (12662178434 / 12662181734), with no HSGear.
  - Jane, Dirk and Jake had no HSGear, no shirt or pants, and their gtLook colours.
- Screenshots: the rooftop at sunset with the spiral sun, mast, crows and smuppets; the lobby overview with the four gates, the grist and the stacked gates; the turntables.
- No script errors.

**Not checked:**
- Two players on one gate: host hand-off, and a non-host trying to change the mode.
- A full 2 v 2 or FFA from the new gates.
- The turntables' lit edge was only checked for errors, not looked at. The saved sunset light was looked at on the final build.
- Once, an empty outlined box sat at the top of the screen for about 20 s after a gate sent me off. It came from a HUD frame, `HS.Frame`, and it cleared on its own. Not traced.

## Update, 20 December 2026 (Phase 6): every character has their own combat kit (newest: overrides the above)
- **What changed:** each of the 36 characters now draws their own swings, casts, idles and [S] ultimate. Presentation only: no damage, cooldown or hitbox changed.
  - client/KitsAlpha: Jane, Roxy, Dirk, Jake (committed before).
  - client/KitsTrolls: Aradia (O + GT), Tavros, Sollux, Karkat, Nepeta, Kanaya.
  - client/KitsTrolls2: Vriska (O + GT), Terezi, Equius, Gamzee, Eridan (rifle), Feferi.
  - client/KitsAncestors: Mituna, Damara, Rufioh, Kankri, Meulin, Porrim.
  - client/KitsAncestors2: Latula, Aranea, Kurloz, Horuss, Cronus, Meenah.
  - client/KitsGuardians: Bro, Mom (rifle), Grandpa (pistols), Dad.
  - client/KitsHelp: the drawing helpers the kit files share (rings, lettering, ink lines, the ultimate camera).
  - client/Kits loads them all from one list. A kit file is `return function(T, add)`; `add(id, {swing or shot, cast, ult, page})` checks every cast name against Characters.
- **Each kit has its own motif,** for example: Sollux fires a red and a blue line with a gap between them; Kurloz greys the world, boxes the target in mime walls and stitches a line shut; Latula grinds a rail circuit with scores popping off it; Bro rings the target with afterimages; Grandpa's pistols throw black-powder smoke and a trophy plaque.
- **Beams glow,** so dark or coloured lines over a bright sky wash out to white. Use `H.ink` (non-glowing paint) for a solid core and a soft glowing stroke round it; Sollux was fixed this way.

**Checked in a muted test copy (one player, rooftop):**
- Every light combo, heavy, both abilities and the ultimate of all 28 new kits, the trolls twice: no warnings or errors in the log.
- Frozen frames of ultimates, looked at: Kankri, Porrim, Latula, Kurloz, Horuss, Bro, Mom, Grandpa, Dad, Sollux; earlier Equius, Feferi, Terezi, Gamzee, Vriska GT, Aradia GT.
- Fixed after looking: Sollux's beam (was white), Horuss's burst (filled the screen with steam), Kankri's orbiting words (red on the red sun, now white).

**Not checked:**
- On screen: the swings and casts of most characters (they ran without errors but I only looked at ultimates); the ultimates of Tavros, Karkat, Nepeta, Kanaya, Eridan, Mituna, Damara, Rufioh, Meulin, Aranea, Cronus, Meenah.
- Horuss's last steam cut (halved again) was not rebuilt and looked at.
- Two players watching each other's kits; frame rate with four ultimates at once.

## Update, 20 December 2026 (PvE overhaul begun): the benchmark imp (newest: overrides the above)

The owner pasted the "SUPABURB — COMPLETE PvE OVERHAUL, HOMESTUCK ENEMY REPLACEMENT, BOSSES, INFINITE MODE & PLAYER PROFILES"
brief. Its order: 1 audit, 2 remove the old enemy roster + canon catalogue, 3 ONE benchmark enemy, approved by the owner before
any other is made, 4 models/rigs/animations, 5 encounters, 6 PvE progression, 7 bosses, 8 XP + achievements, 9 Infinite mode,
10 profiles, 11 testing, 12 polish. Steps 1 and most of 3 are done. Nothing in the game uses the new code yet.

### New, not wired in
- `src/client/Sculpt.luau`: builds real meshes in code with EditableMesh (loft / blob / tube / warp / paint / merge), smooth
  normals, per-face colours, and a comic ink outline (an inflated, flipped shell: grey on black parts, a darker shade on coloured
  ones). Finished meshes are turned into fixed content (`CreateDataModelContentAsync`) so the editable-mesh memory budget is not spent.
- `src/client/Underlings.luau`: `Underlings.new("imp", variant)` returns a Model: invisible `Root` at the feet plus MeshParts,
  each on a Motor6D named for its joint (head, torso, armL, armR, legL, legR) ready for animating. Built once per colour variant,
  then cloned. Variant 1 is the red-tunic imp of John's house; other numbers pick canon harlequin colours.
- The imp follows the comic panels (pages 2394-2563): black bucket head, white pill eyes with thin brow arcs, interlocking white
  triangle grin, ribbed knitted cap band, three striped cap points with yellow bells, plain tunic with two black buttons, striped
  noodle sleeves, black four-claw hands, short black legs, curled green elf shoes. About 4.9 studs tall. Builds in about 3.5 s
  (first copy only).
- Reference panels are in `references/underlings/` (gitignored, downloaded from homestuck.com with the owner's OK).

### Checked in Studio (test copy, client, photo booth)
- Front and three-quarter views match the close-up panels (act2_00500_2, act2_00636_2) well. No errors.

### Not done / next, in order
1. Finish the imp benchmark: look at it from the side and back. The arms hang a little wide and stiff; the umbrella panel
   (act2_00656) shows floppier noodle sleeves. Then give it idle / walk / attack / hurt / death motion on the Motor6Ds.
2. SHOW IT TO THE OWNER FOR APPROVAL before modelling any other enemy (the brief requires it).
3. Then, per the brief: ogre (Crude Ogre: act2_00663_2, act2_00561_3), basilisk, lich, giclops, titachnid, acheron, carapacians
   (Prospit/Derse), denizens. Look up each in the comic first; no invented monsters, no fanon. The fandom wiki and TV Tropes refuse
   tools; homestuck.com works: page scripts at `homestuck.com/assets/00NNNNHS-<hash>.js` (names in
   `assets/StandardPageView-*.js`) hold `src:"panels/act-N/xxxxx.gif"` and alt text; images at
   `https://storage.homestuck.com/story/homestuck/media/images/<src>`.
4. Wire it in: the server keeps an invisible hitbox rig and runs the AI (`src/server/Enemies.luau`); each client builds the
   sculpted body and animates it (the pattern `src/client/Creatures.luau` already uses). Replace `builders.imp/ogre/basilisk/lich`
   in `Enemies.luau` and the `C.enemies` / `C.floors` mixes in `src/shared/Content.luau`.
5. Bosses (Doc Scratch, one canon Jack Noir, Lord English as the multi-phase final boss), XP/levels (extend the Echeladder in
   `src/server/Data.luau`, don't add a second system), achievements + badges (no BadgeService code exists yet), Infinite mode with
   a server-checked best-wave record, profile redesign, PvE and Infinite results screens.

### The owner must do (Claude can't)
- Turn on "Allow Mesh / Image APIs" for the experience (Creator Dashboard or Game Settings → Security) or the sculpted enemies
  will not build in a published game. They work in Studio.
- Create any Roblox badge (e.g. for beating Lord English) in the dashboard and give its real ID.

### Testing tips for this work
- Build a test copy with `.\build.ps1 -Out <path>` and open it in a SECOND Studio; never test in the owner's open Studio.
- The Studio MCP can't fetch localhost, so to try a module edit without rebuilding, paste its source into a new ModuleScript
  from an execute_luau script on the Client and require that.
- A photo booth helps: a plain floor and wall far from the lobby, the camera pinned with `RunService:BindToRenderStep` at
  priority 100000 (the game's camera wins at lower priorities), HUD ScreenGuis disabled, Lighting post effects removed.

### Everything else the last Claude knew (so the next one starts level)
- Owner preferences: canon only, comic style; the owner tests from the SUPABURB desktop shortcut, which opens `Homestuck.rbxlx`,
  so ALWAYS run `.\build.ps1` after changes. Mute every test (the owner watches videos). Ask before downloads, posts or pushes.
- God Tier for everyone = swap to the canon God Tier OUTFIT only; never model hoods or extra parts (the owner rejected that twice).
- Lobby: one gate, step on it, then pick any mode in a menu (story, PvP, training...). The owner wants it much cooler and more Homestuck.
- Weapons: John's Zillyhoo (`src/shared/Builders.luau`) is the quality bar the owner loved; enemies must match it.
- Tools used: the Roblox Studio MCP (execute_luau on Client/Server, screen_capture, start_stop_play, list_roblox_studios);
  its scripts get fresh module copies, so drive the game through the `Request` remote and `CodexAdminRemote` (see CLAUDE.md).
  Studio-only dev keys: `]` grist + rung 12, `[` skip to boss, F4 admin panel.
- Test entry to the rooftop training: pivot the character to (-21, 4, -10), then `Request:InvokeServer("pvpmode", "training")`
  and `("ready")`. `Request:InvokeServer("dev", "ult")` fills the ultimate.
- Python and ffmpeg are not installed; Node is.
- Phase 6 (every character's own combat kit: `src/client/Kits*.luau`) is done and committed. Horuss's ultimate steam was cut
  twice but not re-checked by eye after the second cut.

## Update, 21 December 2026: the benchmark imp moves (newest: overrides the above)

Step 1 of "Not done / next" above is done. Step 2 (owner approval) is next: still NO other enemy until the owner says yes.

### Changed in `src/client/Underlings.luau`
- Sleeves: now limp, as in the umbrella panel (act2_00656). Each is a cubic Bezier that slumps off the shoulder and hangs in a
  soft C down the tunic, in two pieces: `armL/R` (shoulder) and `foreL/R` (elbow, with the hand), stripes keyed per ring so
  the pieces agree.
- Cap: each point is its own joint (`cap1-3`, riding on `head`). Variant 1's colours were mirrored against the close-up
  (act2_00636_2); now green is on the viewer's left, red in the middle, purple on the right, and the band's thirds follow
  the same layout (red across the front).
- Joints form a chain: a Motor6D with a `Chain` attribute rides on the joint it names (head on torso, fore on arm, caps on head).
- Motion, at the bottom of the file: every copy from `U.new` animates itself on `PreRender`. Move the Root (it is anchored;
  CFrame it) and the walk follows its speed. `U.attack(model, windup)`, `U.hurt(model)`, `U.die(model)` play once.
  - Idle: bouncy breath, head cocked and glancing about. Walk: skipping waddle, rocking, sleeves swinging.
  - Attack: rears back with both claws up for `windup` seconds, then a lunging double swipe down, then recovers.
  - Hurt: jolt back, head snapped back, sleeves flung. Death: knocked up, lands on its back on its head, limbs splayed, stays.
  - Forearms and cap points hang on damped springs, so they lag and wobble (that is what makes them read as floppy).
  - Pose functions are per kind (`POSES`), so the next creature gets its own motion, not the imp's.

### Checked in Studio (test copy, client, muted, photo booth)
- Front, side and back views; walking in a circle at 8 studs/s; attack, hurt and death, each from a couple of angles. No errors.
  The death pose first sank the head into the floor; fixed and re-checked.
- Not checked: more than one imp at once, performance with many, other colour variants after the band change, anything
  over the network (nothing is wired in yet).

### Fixed after seeing it in bright light
- `Sculpt.luau`: flat end caps faced a random way (their centre was its own core), which left dashed seams at the elbows and a dark
  wedge under the tunic. The cap's core is now the next ring in.
- The elbow is now a ball joint (each sleeve piece closes into a ball inside the other), the cap band's colours meet on rib
  edges instead of a jagged line, and the shoes have round heels.
- Re-checked under neutral light: turnaround, walk, claws up, swipe, death. Known: lying dead, its cap points dip into the floor.

### Testing notes from this session
- Best booth: in the TEST COPY only, disable the four game scripts (server Main + CodexAdminServer, client Main + CodexAdmin) in Edit,
  then play. Nothing then fights you for the camera or the lighting, and flaws show that the menu's dark light hides.
- The Roblox Studio MCP tools did not load in this Claude session. Talking to `%LOCALAPPDATA%\Roblox\mcp.bat` directly over
  stdio JSON-RPC works (a ~40-line Node client: initialize, then `tools/call` with `execute_luau` / `screen_capture`).
- The main menu writes the camera on RenderStepped and wins over `BindToRenderStep`, so the booth was moved to the camera
  instead: a floor and wall placed 8-11 studs in front of `CurrentCamera.CFrame`, the imp turned to show each side.
- Hot reload: set a new ModuleScript's `Source` (beside `Sculpt` in PlayerScripts.Client) from execute_luau and require it.
- Python is installed now (no Pillow). Node is installed.

## Update, 21 December 2026 (later): the imp's face and outfit redone from the comic (newest: overrides the above)

The owner liked where the imp was going but said the outfit and face didn't look like the comic's imps. They were right: the old
one had a tunic, bells and pill eyes that no comic imp has. The descriptions of those above are out of date.
Still waiting for the owner's approval; still NO other enemy until then.

### What the panels show (act2_00494 has ten imps full-length: use it as the model sheet)
- Head: black, flat under the cap, tapering to a round chin. Slanted flat-white eyes, two rows of separate white fangs.
- Cap: one huge striped point swooping to one side, a small curl under it, a medium point on the other side, a spike behind.
  Ribbed band. No bells (those are the ogres').
- Body: plain black. The only clothes on it are a pointed jester collar and two round buttons, both in the cap's main colour.
- Sleeves: thick, looping, and each a different colour. Black clawed hands, palms up. Splayed black legs, cuffed curl-toe shoes.

### Changed
- `Underlings.luau`: all of that. `U.IMPS` holds six palettes sampled from that panel (`flip` = which side the cap swoops to);
  variant 1 is the red imp. New cap joint `cap4` (the big swoop). Windup now brings the claws up on each side of the face.
- `Sculpt.luau`: `build` takes `facing`, one normal for a whole surface, so eyes and teeth light evenly and read as flat paper.

### Checked in Studio (test copy, client, muted, photo booth)
- Variants 1-3 side by side with their own panels; all six together; variant 1 from four sides; walk, windup, swipe recovery,
  hurt and death as stills. The imp's own code logged no errors. Builds in about 2.8 s (first copy only).
- Not checked: performance with many imps, anything over the network, the imp in a real fight (nothing is wired in yet).

## Update, 21 December 2026 (night): imp approved, ogre built (newest: overrides the above)

The owner APPROVED the imp on 21 December 2026 ("I LOVE THE IMP") and asked for the ogre next. The "no other enemy until then" rule
is lifted. The ogre below is built and is waiting for the owner's approval; the next enemy comes after that.

### The ogre (`U.new("ogre", variant)` in `src/client/Underlings.luau`)
- Panels, all under homestuck.com's story panels: `act-3/01081.gif` (crude ogres full length), `act-4/01583.gif` (lime ogre full
  length), `act-2/00658_2.gif` (a boot), `act-2/00641_3.gif` (jagged hem), plus the local act2_00663_2 (faces) and act2_00561_3 (cap, bells).
- `U.OGRES`: 1 = John's crude ogre (black, white tusks, purple vest, green boots), 2 = Rose's lime ogre (pale grey, black tusks and
  eyes, two-pink vest, pink boots). Three-point cap with bells, handlebar tusks, tiny eyes, huge two-colour sleeves, big fists.
- Motion (`ogrePose`): heavy breathing, stomping walk, both fists hauled overhead and slammed into the ground in front, a slight
  flinch, and a death where it totters and falls flat on its back.
- About 12.6 studs tall, close to the part-built ogre in the game now (about 11.8). No balance numbers were touched.

### Shared changes
- `Sculpt.build(list)` replaces `Shape:build(opts)`: everything on one joint is fused into one mesh plus one outline mesh.
  An ogre went from 91 parts to 22 and an imp from 46 to 24. It also lets one mesh hold every colour.
- `eye` and `drape` helpers are shared by the imp and the ogre.

### Checked in Studio (test copy, client, muted, photo booth)
- Both ogres beside their panels; the crude ogre from front, side and back; walk, windup, slam, hurt and death on video.
- Imps 1 and 3 photographed again after the shared changes: same look.
- 12 imps and 4 ogres all walking, owner's PC: 33 fps before fusing, 60 fps after (60 is the cap; worst frame 28 ms).
- No errors in the console.
- Not checked: phones or slower PCs, anything over the network, a real fight. Nothing in the game uses these models yet.
- First build of a kind takes about 3 s, so wiring in should build them while the session loads.

### Next
1. The owner's approval of the ogre. 2. The next canon enemy (basilisk, then lich), same method: panels first, compare side by side.
3. Wire the approved ones in.

## Update, 21 December 2026 (late night): ogre approved, basilisk built (newest: overrides the above)

The owner APPROVED the ogre on 21 December 2026 and asked for the basilisk. It is built and is waiting for the owner's approval; the next
enemy (lich) comes after that.

### The basilisk (`U.new("basilisk", variant)` in `src/client/Underlings.luau`)
- Panels (homestuck.com, `act-4/`): `01435.gif` (two tar basilisks full length), `01463_1.gif` and `01463_2.gif` (each one's face
  close up), `01464_2.gif` (John in the mouth of one). These are the only pages whose alt text names a basilisk in the part
  searched (most of pages 2400 to 6500).
- `U.BASILISKS`: 1 = the harlequin cap and coloured bib, 2 = the pink striped jumper and grey horns.
- Six bowed legs, splayed claws, a head twice as wide as the body, fanged grin, forked purple tongue, curled tail. Skull and jaw
  are separate, so the mouth really opens.
- Motion (`basiliskPose`): three legs down, three swinging; the body bends in an S with the tail following late. Attack rears up
  with the mouth opening wide, then whips forward to spit (the game's basilisk is already a ranged attacker; one breathes fire in
  01435). Death rolls onto its back with its legs curling in; the capped one keeps its head upright so the cap stays out of the floor.

### Shared changes
- `jesterCap` is the imp's cap as a function the basilisk wears too; `capSprings` is its motion.
- `Sculpt`: `loft` rings can give their own points (`pts`), and shapes can be scaled and moved (`place`).

### Checked in Studio (test copy, client, muted, photo booth)
- Both beside their panels; front, side and three-quarter; mouth open; walk, spit, hurt and death on video, both variants.
- Imp 1 looked at again after its cap code moved: same look. 12 imps, 4 ogres and 4 basilisks walking, owner's PC: 58 fps (cap 60).
- No errors in the console.
- Not checked: phones or slower PCs, anything over the network, a real fight. Nothing in the game uses these models yet.

### For wiring in
- The model is about 10 studs long and 5 tall, but the server's basilisk is a 2 stud box with `RADIUS` 2. Hits on the tail would
  miss, so ask the owner before changing the hitbox (balance rule).
- The spit starts 1 stud above the hitbox's middle; it should look like it leaves the mouth (about 3 up and 4 forward).

## Update, 21 December 2026 (latest): basilisk approved, lich and Jack Noir built (newest: overrides the above)

The owner APPROVED the basilisk on 21 December 2026 and asked for the lich and a remade Jack Noir together, two at a time from now on,
at the same quality. Both are built and are waiting for the owner's approval.

### The lich (`U.new("lich", variant)` in `src/client/Underlings.luau`)
- Panel (homestuck.com): `act-4/01763.gif`, two caulk liches full length in the tomb (page 3663); `01764_1.gif`, `01764_2.gif` close up.
- `U.LICHES`: 1 = beak, tuft and long tail; 2 = bare skull with only top teeth, and ragged wings.
- Motion (`lichPose`): hangs there with its hands dangling and its head cocked; creeps on high steps; throws its arms up and lifts
  off its toes, then flings them forward; cringes behind its hands; dies by dropping in a heap.

### Jack Noir (`U.new("jacknoir")`)
- The brief wants ONE canon version. This is the kids' Jack from putting on the Queen's ring (act 4) until Bec's powers reach him:
  crow's wings, harlequin's cap and rags burnt black, tentacles, one arm, scarred eye. No dog's ears or snout, no green fire.
- Panels: `act-4/01951_1.gif` and `act-5-act-2/02882.gif` (face, collar, spade), `02884.gif` and `02893.gif` (full length), `02891.gif`,
  `02892.gif`. Panels from about page 4830 on (`02930`, `03083`) show him WITH Bec's powers: don't mix them in.
- The white shine on his face and cap in 02882 is left off (most panels don't have it), except on the ribs of the cap's band.
- Motion (`jackPose`): hovers on slow wingbeats; tips over and flies when he moves; sword back over the shoulder with the wings up, then
  one big cut; drops out of the air and falls on his face.

### Shared change
- `Sculpt.build`: `facing` now only changes the lighting; the outline still follows the shape, so flat-lit parts can have one.

### Checked in Studio (test copy, client, muted, photo booth)
- Both beside their panels; front, side and back; idle, move, attack, hurt and death in stills and on video, both liches.
- 12 imps, 4 ogres, 4 basilisks, 4 liches and Jack walking, owner's PC: 57 fps (cap 60). The older ones look the same.
- No errors in the console from the finished version.
- Not checked: phones or slower PCs, anything over the network, a real fight. Nothing in the game uses these models yet.

### For wiring in
- Build every model BEFORE a fight starts (`U.new` each kind and variant once at session load): the first copy of each takes long
  enough that an attack can be over before it appears. Later copies are instant clones.
- Sizes against the server's hitboxes: the lich is about 10 studs tall (`RADIUS` 1.5); Jack is about 11 tall with the cap, hovers 0.9 up, and
  his wings span about 25 (`RADIUS` 2). Hits on wings would miss, which is probably right; ask the owner before changing any.
- The server's Jack and lich blink; they have no vanish or appear effect yet. Jack's Red Miles (02893 to 02895) are not built; they belong
  to his fight.

## Update, 21 December 2026 (handover): lich and Jack Noir approved, wiring in is next (newest: overrides the above)

The owner APPROVED the lich and Jack Noir on 21 December 2026. All five new models are now approved: imp, ogre, basilisk, lich, Jack Noir.

### Where the work stopped
- The job in hand: put all five into real fights. Only the existing code was read. NO wiring code has been written, and the game still
  shows the old enemies.
- Nothing is half-edited. `Homestuck.rbxlx` was rebuilt with the finished models. `main` is ahead of GitHub and NOT pushed: ask the owner first.

### What the existing code does (read, not changed)
- `src/server/Enemies.luau`: `builders.*` make the old part-built bodies; `buildBoss` makes Jack as an R15 humanoid. AI, hits and hitboxes
  (`RADIUS`) use the server's root part, not the visible body.
- `src/client/FX.luau` already has every event needed: `H.telegraph` (windup, `d.dur`), `H.hit` (flinch), `H.death`, `H.blink`. The first
  three call `Creatures.windup / flinch / die`, which match `U.attack / U.hurt / U.die` in `Underlings.luau`.
- `H.telegraph` sends any model with an `UpperTorso` (Jack today) to the humanoid poses instead of `Creatures`.

### Suggested plan (not tried yet)
1. Keep the server's rigs, AI, health, damage and hitboxes. On each client, `Creatures.luau` hides the old parts of an imp, ogre, basilisk,
   lich or Jack, makes a `U.new(kind, variant)` body and moves its `Root` to the server root's feet every frame.
2. Send `Creatures.windup / flinch / die` to the new body, and route Jack there too.
3. Build every kind and variant at session load (see "For wiring in" in the section above).
4. Test each kind in a real fight, then Jack's boss fight, then 2 players (Test tab, Server & Clients).

### Watch out for
- `U.new` puts the root at the FEET; the server's root is mid-body.
- The server deletes a dead enemy after 0.5 s (bosses 1.6 s), sooner than the new death moves finish. Let the client keep the body a bit longer.
- Prime enemies are scaled up (1.4, ogre 1.12) and outlined in gold. Hit flashes, that outline and `FX.luau`'s hiding of nearby enemies during
  close-ups act on the server's model, so the new body must get them too.
- Health bars float 2.5 studs above the old root and need raising. Every client must pick the same variant for the same enemy.
- `Training.luau`, `Adventure.luau`, the lobby dummies and the F4 panel spawn enemies too: check them.
- Old enemies show their grist type by colour; most new ones don't. Ask the owner whether that matters.
- Bro, Snowman and the Black King keep their old bodies for now.

### After that
Next pair of enemies, two at a time (giclops, titachnid, acheron, carapacians, denizens: find each in the comic first), then the brief's
bosses, XP, Infinite mode, achievements and profiles (order in "PvE overhaul begun" above).

### Tools
On the owner's PC, the Studio test scripts are in `backups/studio-test-tools-2026-12-21/` (not in git): `studio.js` talks to Studio, `off.luau`
stops the game scripts in the test copy, `studio2.luau` mutes and makes the photo booth, `reload.js` hot-loads the models, `show.js` poses them.
Edit `src/client/Underlings.luau` directly from now on; the old generator for it is not needed.

## Update, 21 December 2026 (night): the five new enemies are in real fights (newest: overrides the above)

Imps, ogres, basilisks, liches and Jack Noir now wear their sculpted bodies in every fight: sessions, the rooftop dummies and drill, the
village's pipe imps and the F4 panel. Bro, Snowman and the Black King keep their old bodies. No damage, cooldown or hitbox changed.

### How it works
- `server/Enemies.luau`: every enemy model gets attributes `Kind` (its id) and `Look` (1-6, random), so every client shows the same variant.
- `client/Creatures.luau`: from the moment the client starts it builds every kind and variant in the background, one at a time (13
  templates). When an enemy of a built kind appears, it hides the old parts (Transparency, also for parts that replicate later) and puts the
  sculpted body INSIDE the server's model, standing at the root's feet and facing its way. So hit flashes, the prime outline and the
  close-ups' hiding all reach it. The health bar is raised to the body's top.
- Windup, flinch and death go to `U.attack / U.hurt / U.die`. On death the body is moved out to workspace and kept 4 s, so the death move
  finishes after the server deletes its model (0.5 s; bosses 1.6 s). `FX.telegraph` asks Creatures first, so Jack goes there, not to Poses.
- Scale: the body follows the server model's scale (primes 1.4 / ogres 1.12, Scale Warp's shrink). `Underlings.luau` multiplies the joint
  offsets by `model:GetScale()`. Jack's boss build scale (1.3) is ignored; only later scaling counts.
- If a body fails to build (a published game without "Allow Mesh / Image APIs" turned on), that kind keeps its old body and a warning is printed.

### Checked in Studio (muted test copy, Play solo, one player)
- All 13 bodies built in the background on the main menu; worst frame during it 106 ms. No script errors in the log.
- Rooftop: the practice imps show the new imps, feet on the roof, facing forward, bars above the caps; hits land (360 to 320).
- A real session (Prospit, then Derse): imps, basilisks, an ogre and a lich all wore new bodies and attacked; the lich's line telegraph showed.
- Deaths: a killed imp's body stayed lying on its back after the server removed its model. Jack (F4) wore his body, chased me, attacked and
  fell. His old sword stayed visible at first (it replicated after the body went on); fixed and rechecked.
- A practice imp scaled to 1.4 on the server: the body scaled to 1.40, feet still on the floor, height exactly 1.4 times.
### NOT checked
- Two players (the Look attribute should make them agree), phones, many enemies at once in a real fight.
- Jack's windup pose close up (the roof was unlit in that test; the swing reads only as a silhouette), Jack's boss intro.
- The new grist-less colours: the old bodies showed the grist type by colour; the new ones don't (the name still says it). Ask the owner.
- The basilisk's spit still starts 1 stud above the root's middle, not at its mouth (server/Enemies attack; not touched).
- Test artefact, not a bug in play: teleporting by script from the roof straight to a gate kept the roof's `Safe` respawn, so dying in the
  session woke me on the roof. Leaving by the pylon clears it.

### Owner must do
Turn on "Allow Mesh / Image APIs" for the experience, or every enemy keeps its old body in the published game.

## Update, 21 December 2026 (late night): John's route and rare invasions, first slice of the floor expansion (newest: overrides the above)

The owner's brief ("PvBots floor expansion") means the existing Sburb session, extended, not a new mode. Started with one small, complete
route, as asked, before adding more.

### What's in
- **New floor `johnhouse` (John's House)**, from act 1 pages 2155-2191 and the model sheet act1_00290 (reference panels in
  `references/johnhouse/`, not in git). The house and yard stand on a pillar of torn rock in a sea of fog under LOWAS's night:
  - `server/World.luau` `house()`: white two-wing house with grey gabled roofs, blue windows, the salmon brick chimney, the porch, the
    balcony with its rail and the plank catwalk, Dad's white car on the driveway, the tree with the tyre swing and the mailbox.
  - `props.john`: Dad's cakes, oil puddles, and rock with a grass lip near the edge. Props skip the house's footprint; the tree and car
    stand clear of the 70-stud ring enemies spawn on.
  - `client/Arena.luau` `BUILD.johnhouse` (horizon, fog sea, Skaia) and its `LOOK`; `client/Main` weather (fog drifting).
  - Enemies: imps and one ogre (the first underlings John met there). Grist: Build and Shale.
- **Routes** (`Content.routes`, picked in `Runs.start`): John's route is John's House, then LOWAS, then Prospit, then the Battlefield. It's
  picked 70% of the time when someone plays John and 35% otherwise. If it isn't picked, the old shuffle runs unchanged.
- **Invasions** (`Content.invasions`, `Runs` `rollInvasion` and `invade`):
  - A canon visitor turns up 12-30 s into an ordinary floor. Each invasion has its own odds (rolled per floor), its own floors and its own
    condition. At most one per session.
  - First one: Jack Noir, 4% per floor, once someone in the party has finished a session. He arrives with his boss entrance at 45% of his
    usual health. Beating him gives his normal boss grist and 300 XP, and the first time a "DISCOVERY" toast.
  - He is not the session's boss: killing him doesn't end the run, and leaving through the gate is allowed.
  - Profiles have a new `Discoveries` table, `{ [id] = { seen = n, beaten = n } }`. It's added through `default()`, so old saves are fine.
- Studio-only dev command: `Request:InvokeServer("dev", "invade")` forces the first invasion now on the current floor.

### Checked in Studio (muted test copy, Play solo, John)
- The route came up (second try; the first was a normal shuffled session, so both paths run). The house looks like act1_00290 from the
  yard. No props inside the house.
- Forced invasion on John's House: Jack's boss entrance, his health bar, 1215 HP (45% of 2700 solo). Killed him; the DISCOVERY toast showed
  and the session went on (still on John's House, same run).
- Played the route through by script (pylons, kills, gate): John's House, LOWAS, Prospit, Battlefield, in that order. No script errors.
- Idle with no shield, my player was killed by the imps in about a minute: a normal session loss.
### NOT checked
- Two players; phones; the natural 4% roll (only the forced one); `Discoveries` surviving a save (DataStore is off in Studio).
- The house from every angle: the right wing's gable and porch roof were seen from the yard only. The tyre swing is a dark ring, small.
- Whether 35% John's-route-for-anyone is too often: it's a guess. Change `anyone` in `Content.routes.john`.

### Next (from the brief, in order)
More routes and rooms (Rose, Dave, Jade, then the alpha kids and troll hives), more invasions, Lil Cal (the rare encounter and the
hidden 413-defeat unlock), Squarewave and Sawtooth, then the rest of the roster. Same pattern: `Content.floors` + `props.<id>` +
`landmarks.<id>` + `BUILD.<id>`/`LOOK.<id>` + `WEATHER.<id>`. A floor without a WEATHER or LOOK entry breaks the client's ambience.

## Update, 21 December 2026 (late night): Rose's, Dave's and Jade's routes (newest: overrides the above)

Same pattern as John's route. Reference panels are in `references/rosehouse/`, `references/davehouse/` and `references/jadehouse/`
(not in git; downloaded from homestuck.com with the owner's OK).

### What's in
- **Route picking changed** (`Runs.start`): there's now one roll per session. If anyone in the party plays a kid with a route, one of
  those routes is picked at its `chance` (70%). Otherwise one route is picked at random at its `anyone` odds (35%). Before this change,
  four routes rolling separately would have taken over nearly every session.
- **`rosehouse` (Rose's House)**: the back lawn the night she entered (act 2, pages 2294-2313; act 1, page 2125).
  - Pouring rain, with the forest burning all round and meteors falling.
  - Mom's wizard statues stand on the lawn (`wizard()`), with Jaspers' mausoleum, its cat angel and the generator by the tree line.
  - The house is the white modernist block on stilts with its observatory dome (act4_01588).
  - Enemies: imps and an ogre. Route: Rose's House, LOLAR, Derse, Battlefield.
- **`daveapt` (Dave's Apartment)**: the roof after entry, on its column of girders over LOHAC's lava sea (act4_01645, matches well).
  - AC units and vent stacks with crows on them; heaps of smuppets and swords.
  - The stair hut, the alchemiter, the radio tower with its red light, the toilet Jade dropped through the roof (page 3336), a parapet.
  - The Houston sunset roof stays the Training ground; this floor doesn't copy it.
  - Enemies: imps and two ogres. Route: Dave's Apartment, LOHAC, Derse, Battlefield.
- **`jadehouse` (Jade's Island)**: the island at noon (act 3, pages 2701 and 2842-2845; act 5, pages 4889-4898).
  - Green hills down to the sea, the flat-topped volcano, bushes and the frog temple's ruins.
  - Grandpa's white tower: stepped base, banded spire, globe on top.
  - Daytime: `LOOK` clock 13.5 uses Roblox's sky.
  - Enemies: imps and two basilisks. Route: Jade's Island, LOFAF, Prospit, Battlefield.
- Jack Noir's invasion can now happen on all three new floors.
- `Arena.common` takes `bare = true`, which skips the edge rubble and the rock underneath (Dave's roof has girders instead).

### Checked in Studio (muted test copy, Play solo)
- **Routes came up:**
  - Playing Rose: Rose's House on the 1st try.
  - Playing Dave: LOFAF first (a normal shuffle), Dave's Apartment on the 2nd try.
  - Playing Jade: Jade's Island on the 1st try, both times.
- **Screenshots of every floor** from the landing and from a wide angle. Fixes made after the first look:
  - Rose's fire was too blob-like and her lawn too dark.
  - The mausoleum's pediment was wrong.
  - Jade's volcano was stepped like a cake, and her tower's windows were too big.
- No script errors.
### NOT checked
- Playing these three routes past their first floor. The later floors are the existing lands, and John's route was played through
  the same way.
- Two players; phones; the rain and ember weather in motion (still frames only); the 35% `anyone` rate with four routes.
- Sburb's first gate sits behind Jade's globe from the landing; it reads as the gate above her house.

### Next (from the brief)
The alpha kids' rooms and the troll hives, more invasions, Lil Cal, Squarewave and Sawtooth, then the rest of the roster.

## Update, 21 December 2026 (small hours): the alpha kids' homes (newest: overrides the above)
### What's in
- **Four new home floors**, each built from Act 6 panels:
  - **`janehouse` (Jane's House)**: John's house generations earlier, in autumn (act6_04129). Khaki lawns, orange trees, picket fences, the car, the tyre swing, the mailbox, the neighbours' houses and the street. There's no plank off the balcony: this is before entry. Enemies: imps and an ogre.
  - **`jakeisland` (Jake's Island)**: jungle over brown earth, vines and pumpkin patches, and Grandma's house of cracked grey stone with a gabled tower and vines down the front (act6_04216, 04240). Out in the lagoon: the frog temple with its frog on top, ball-topped columns in the water, lily pads, pink lotuses. The volcano glows behind (act6_04242). Enemies: imps, an ogre, a basilisk.
  - **`roxyhouse` (Roxy's House)**: the carapacians' white city built around the Lalonde house, under a yellow sky in wavy bands (act6_04849-04850). Blocks of floors on stilts, canals, hooded carapacians standing about (static scenery, not enemies), domes copied from the observatory. Enemies: imps and two liches.
  - **`dirkapt` (Dirk's Apartment)**: Dave's block generations on, on its girders in the sea that covers the world (act6_04840-04841). Teal sky, seagulls perched and flying, a big AC unit by the radio tower, the girders rusting towards the water. Enemies: imps, an ogre, a basilisk.
- **Routes** (3 floors; the alpha Lands aren't built yet):
  - Jane's House → Prospit → Battlefield; Jake's Island → Prospit → Battlefield.
  - Roxy's House → Derse → Battlefield; Dirk's Apartment → Derse → Battlefield.
- Jack Noir can't invade these floors: he isn't in the alpha session.
- **Shared code**:
  - World: `house(o, p, autumn)`; `lalondeHouse` (Rose's house without Jaspers' tomb); `roofBase` (stair hut, radio tower, parapet); `roofProps(gull)` builds both Dave's and Dirk's props; `crow(..., gull)`.
  - Arena: `girderColumn(bottom, rust)` and `flock(n, body, wing, rMin, rMax)` are shared by Dave's, Dirk's and the Training rooftop.
- Comic panels used are in `references/alpha/` (gitignored).

### Checked in Studio (muted test copy, Play solo)
- All four routes came up when I played their kid: Jane on the 2nd try, Jake on the 1st and 3rd, Roxy and Dirk on the 1st. The other tries were normal shuffles.
- I took a screenshot of every floor from the landing, and of Jake's lagoon and Dirk's column from outside.
- Fixes made after the first look:
  - Trees hid Jake's lagoon, so I cleared the gap.
  - Roxy's sky was plain Roblox blue, so I added yellow and cream bands and warmed the colour grade.
- Dirk's run skipped to its end showed "FLOOR 3/3, The Battlefield, Defeat The Black King", so the 3-floor routes work.
- Dave's roof re-checked after the refactor: crows, alchemiter, tower and toilet are all there.
- No script errors.
### NOT checked
- Rose's House after the `lalondeHouse` split. The server built it without errors, but I didn't screenshot it.
- Fighting through a whole alpha route; two players; phones; the leaf, pollen and spray weather in motion.
- `anyone` is still 35% with eight routes now. With no route kid in the party, about a third of sessions become a random kid's route.
- Testing gotcha: building a floor from an Edit-mode script leaves a second `World` folder in the place. Delete it before playing, or the client looks in the wrong folder and the horizon never builds.

### Next (from the brief)
The alpha Lands (LOCAH, LOMAX, LORAS, LOTAK) to slot into these routes, the troll hives, more invasions, Lil Cal, Squarewave and Sawtooth, then the rest of the roster.

## Update, 21 December 2026 (afternoon): three of the alpha Lands (newest: overrides the above)
### What's in
- **Three new Land floors**, each built from Act 6 panels:
  - **`locah` (Land of Crypts and Helium, Jane's)**: a grey world at night, bare white trees, obelisks, crypt doors in mounds of stone, and the bones of huge things lying in the dark; the landmark is a whole skeleton with a hanging jaw (act6_05543-05545). Mechanic: `lowgrav`, the existing low gravity, since the land is full of helium. Enemies: imps, two liches, an ogre.
  - **`lomax` (Land of Mounds and Xenon, Jake's)**: green mounds stepped in terraces under purple-black cloud, rings of red standing stones (a henge on the far side) and lightning (act6_05656-05658, 06204-06205). Mechanic: `rain`, the existing one: six red stones hold xenon lamps, and standing near one gives +15% damage. Enemies: imps, an ogre, a lich, a basilisk.
  - **`lotak` (Land of Tombs and Krypton, Dirk's)**: a forest of black-green spires with lit windows, silhouetted against a storm of green and orange cloud, with lightning (act6_05634-05635). Mechanic: `gust`, the existing one. Enemies: imps, two ogres, a lich.
- **Routes**: Jane's House → LOCAH → Prospit → Battlefield. Jake's Island → LOMAX → Prospit → Battlefield. Dirk's Apartment → LOTAK → Derse → Battlefield.
- **Roxy's Land of Rays and Sharks isn't built**, and her route is unchanged (Roxy's House → Derse → Battlefield). I searched the comic's alt text from page 4400 to the end and it never shows the land, so there's nothing canon to build it from.
- **New Arena helper**: `lightning(colours, every)` draws a forked bolt across the sky every few seconds.
- **New Studio-only dev command**: `Request:InvokeServer("dev", "next")` jumps to the next floor of the route (`Runs.devNext`). It sits next to `dev boss` and does nothing outside Studio.
- Panels used are in `references/alpha-lands/` (gitignored).

### Checked in Studio (muted test copy, Play solo)
- Jane's route: janehouse, then `dev next` showed "FLOOR 2/4, Land of Crypts and Helium". Screenshotted from the landing and up close. Low gravity was on (the `HS_LowGrav` force was on the character).
- Jake's route: jakeisland (2nd try), then LOMAX, FLOOR 2/4. Screenshotted.
- Dirk's route: dirkapt → LOTAK → Derse on the final build. Screenshotted.
- Fixes after the first look:
  - All three Lands were nearly black, so I raised exposure and ambient.
  - LOTAK's spires filled the whole sky, so their height now scales with distance, with neon storm clouds behind them. I tuned the cloud colours live, and the same values are in the code.
  - The skeleton was too dark to see, so the bones are a lighter blue now.
- The server builds all three Lands without errors, and LOMAX registers its 6 xenon lamps. No script errors in the console.
### NOT checked
- The LOCAH bone-colour change is only a hex value; I didn't screenshot it after the final build. I also didn't screenshot LOTAK after the final build; its values are the ones I tuned live.
- The xenon damage buff in play; fighting through a whole Land; two players; phones; the lightning and weather in motion (still frames only).
- Guardian Strife (an existing event) can spawn Bro on any floor, including the alpha Lands. I didn't change it.

### Next (from the brief)
The troll hives, more invasions, Lil Cal, Squarewave and Sawtooth, then the rest of the roster.

## Update, 21 December 2026 (evening): the 12 troll hives (newest: overrides the above)
### What's in
- **Twelve hive floors** on Alternia, `<troll>hive` (e.g. `karkathive`), built from the Act 5 Act 1 panels:
  - **Karkat** (act5_02004, 02059): grey hives like gravestones, with grid windows and red awnings. His own has a hole in it and Terezi's chalk drawings.
  - **Aradia** (act5_02239): a hive with a windmill on top, alone on green hills, with ruins all round.
  - **Tavros** (act5_02171): a hive with ramps zigzagging up the side, and a FLARP banner.
  - **Sollux** (act5_02147): a tall hive leaking honey, honeycomb puddles, bees.
  - **Nepeta** (act5_02155): a red cave lit by torches, with the four suit marks of her shipping wall, and bones.
  - **Kanaya** (act5_02329): a pale hive with jade windows at the forest's edge, her lusus's cocoon hanging beside it.
  - **Terezi** (act6_04758-04760): the treehive in a blue forest under pink leaves, scalemates on ropes, her telescope.
  - **Vriska** (act5_02205-02209): a black hive with spires and blue windows on a red crag, webs between the rocks.
  - **Equius** (act5_02233): his hive on a rock over the chasm, broken robots everywhere.
  - **Gamzee** (act5_02019, 02089): his hive alone on a sandy shore, the white sea goat on the sand, soda bottles.
  - **Eridan** (act5_02436): the wrecked teal ship on a sand island, black rocks, grey storm, purple lightning. Mechanic: `gust`.
  - **Feferi** (act5_02435): the spiral castle in a coral bed under the sea, kelp and light shafts. Mechanic: `lowgrav`.
- **Shared code**:
  - World: `trollHive(cf, s, body, window, awning)`, `pod`, `gridWindow`, `hiveRing`, `bareTree`, `boulder`, `blocksLandmark`.
  - Arena: one `alternia(opts)` builder for all 12 horizons. It has the green moon and the pink moon, sky bands, a low horizon glow, and optional hills, sea, crags, forest, neighbour hives and lightning.
- **Routes**: each troll goes hive → their dream moon → Battlefield. Aradia, Tavros, Sollux, Karkat, Nepeta and Kanaya go to Prospit (the first six signs). Terezi, Vriska, Equius, Gamzee, Eridan and Feferi go to Derse. The troll Lands aren't built yet. (Both out of date: see the last section for the moons.)
- Enemies are the usual imps, ogres, basilisks and liches. Damage and balance are unchanged.
- Panels used are in `references/hives/` (gitignored).

### Checked in Studio (muted test copy, Play solo)
- All 12 hives built on the server without errors (Edit-mode `buildFloor`). There are now 20 routes.
- Every troll's route came up when I played that troll, on the 1st to 3rd try.
- I screenshotted all 12 from the landing. Fixes after the first looks:
  - All the floors were too dark and the sky bands too bright, so I raised exposure and ambient and darkened the bands.
  - Vriska's black hive vanished against black, so every hive got a low horizon glow.
  - Eridan's wreck was too small (now 1.7x) and his storm read as black.
  - Gamzee had neighbour hives, but his hive is alone in the panel, so his ring is dunes now.
  - A neighbour hive blocked Sollux's tower, so the ring stays clear in front of the landmark.
  - Aradia's windmill blades are bigger.
- On the final build: Tavros, Kanaya, Eridan and Gamzee were screenshotted again. Gamzee's route ran hive → Derse → Battlefield with `dev next`. No script errors.
### NOT checked
- Kanaya's lighter forest colours went in after her last screenshot.
- After the final build I didn't re-screenshot Karkat, Aradia, Sollux, Nepeta, Terezi, Vriska, Equius or Feferi. They were checked with the same lighting applied live.
- The weather in motion; fighting through a hive; two players; phones.
- `anyone` is still 35% and there are 20 routes now. A party with no route character gets a random character's route about a third of the time. The owners may want that lower.

### Next (from the brief)
The troll Lands, more invasions, Lil Cal, Squarewave and Sawtooth, then the rest of the roster.

## 2026-12-21: the troll Lands

### What's in
- **Ten troll Lands**, each named in the comic (dialogue or narration) and built from its panels. Each troll's hive came into the Medium with them, so the hive stands in its Land as the landmark.
  - **Karkat: Land of Pulse and Haze** (`lopah`, page 3959; act5_02059): red ground, black jagged rock, red veins pulsing in the ground.
  - **Aradia: Land of Quartz and Melody** (`loqam`, 4089; act5_02189): her chunk of field and broken hive, giant jagged quartz all round.
  - **Tavros: Land of Sand and Zephyr** (`losaz`, 4248; act5_02348): his hive on a patch of grass in red sand, swirling yellow sky. Mechanic: `gust`.
  - **Sollux: Land of Brains and Fire** (`lobaf`, 4414; act5_02513): red ground, black sky, flames, brains adrift. Mechanic: `lava`.
  - **Nepeta: Land of Little Cubes and Tea** (`lolcat`, 4432; act5_02531): a sugar desert, sugar-cube stairs, a cat teakettle on a sugar mound. Mechanic: `slick`.
  - **Terezi: Land of Thought and Flow** (`lotaf`, 4423; act5_02522): green hills, teal sky with synapse nodes, a stone wall.
  - **Vriska: Land of Maps and Treasure** (`lomat`, 4272 and 7272; act5_02372, 02515): pink rock islands topped with green, a sunset sea, treasure chests.
  - **Equius: Land of Caves and Silence** (`locas`, 4177; act5_02277, 02283): dark blue rock full of cave mouths, water falling in glowing threads.
  - **Gamzee: Land of Tents and Mirth** (`lotam`, 4373; act5_02472): his hive and lusus on a striped platform, circus balls, tents and blue lamps, a sunburst.
  - **Feferi: Land of Dew and Glass** (`lodag`, 4366; act5_02465): her castle inside a giant glass bowl on curly grass.
- **Not built:** Kanaya's and Eridan's Lands. I searched every page from 3880 to 10030 and the comic never names or shows them. Their routes stay hive → moon → Battlefield.
- **Routes:** these ten trolls now go hive → Land → dream moon → Battlefield.
- **Code:**
  - The `alternia()` horizon builder has two new options. `skaia` swaps the two moons for Skaia. `ceiling` adds a bright sky for the daylight Lands; Sand, Cubes, Maps and Dew get lower exposure.
  - Each Land has LOOK, BUILD and WEATHER entries.
  - Enemies are the usual imps, ogres, basilisks and liches. Damage and balance are unchanged.
- **Panels:** in `references/troll-lands/` (gitignored). The page numbers above are where each Land is named.

### Checked in Studio (muted test copy, Play solo)
- All ten built on the server without errors (Edit-mode `buildFloor`). Brains and Fire has its two lava pools.
- Each Land came up as FLOOR 2/4 right after its troll's hive, using `dev next`, and I screenshotted all ten.
- Fixes after the first looks:
  - The daylight Lands were blown out, so they get lower exposure.
  - Feferi's bowl rendered black in Glass material; it's plastic now.
  - Nepeta's kettle was hidden behind her cave.
  - Terezi's sky was black instead of teal.
  - Sollux's horizon flames were boxes.
- On the final build: Little Cubes and Tea and Maps and Treasure were screenshotted again. One build earlier: Dew and Glass, Thought and Flow, and Sand and Zephyr. No script errors.

### NOT checked
- After their fixes I didn't re-screenshot Sollux's thinner horizon flames or Equius's thinner horizon waterfalls.
- Low gravity isn't used here. I didn't play `slick` on Nepeta's Land, `gust` on Tavros's, or `lava` on Sollux's (the mechanics themselves were already working on other floors).
- Fighting through a Land; two players; phones; the weather in motion.
- The four-floor troll routes are one floor longer than before, so a troll run now matches the kids' route length.

### Next (from the brief)
More invasions, Lil Cal, Squarewave and Sawtooth, then the rest of the roster.

## 2026-12-21: the Midnight Crew invade the troll routes

### What's in
- **Four new invaders**, the Midnight Crew. They were the Dersite agents in the trolls' session: Clubs Deuce watches Sollux at page 4411, Hearts Boxcars at 4450, and Diamonds Droog turns up at 4482.
  - **Spades Slick:** Jack's size, sneer, knife. HP 2400.
  - **Clubs Deuce:** tiny, mostly head and hat, unarmed. HP 1300. His canon cane isn't used because it's crude.
  - **Hearts Boxcars:** big and wide, with an axe (page 6442 has him with one). Slow, heavy hits. HP 3200.
  - **Diamonds Droog:** tall and thin, fast. HP 2200. His cigarette is left out because Roblox restricts tobacco.
- **Their look:** a black carapace head with a white shine, a black suit with white lapels, and a fedora with a white band, as drawn in the Intermission (int-1 01155, 01177, 01298) and act 5 (02510, 02549, 02581). Panels are in `references/midnight-crew/` (gitignored).
- **Where they appear:** only on the troll hives and troll Lands (22 floors). Each member has a 1.5% chance per floor, so about 6% that a troll floor gets one of them. The usual one-invasion-per-session cap applies, and each member is saved as a separate discovery.
- **Code:**
  - Client: `crewParts(pal)` and `crewPose` in `client/Underlings.luau`, one sculpt with height, width and head-size parameters, and the four kinds in Creatures' LOOKS.
  - Server: `Content.enemies` spades, clubs, hearts and diamonds (boss type, with a title card). Plain black stand-ins in `Enemies` BOSS show until the sculpt is built.
  - The stats are new numbers set between Bro's and Jack Noir's. Nothing existing was rebalanced.
- **Studio:** `dev invade <id>` now takes an invasion id, e.g. `req:InvokeServer("dev", "invade", "hearts")`.

### Checked in Studio (muted, Play solo)
- All four sculpts build on the client without errors (7.0, 5.1, 7.7 and 8.3 studs tall).
- On Vriska's hive, `dev invade` spawned each of the four, and each got its sculpted body.
- Killing them gave the DISCOVERY toast for the tracked invader. The dev command replaces the tracked invader each time, so only Droog's showed when I spawned all four at once. Real play only ever has one.
- The crew's floor list is exactly the 22 troll hive and Land floors. No script errors.

### NOT checked
- **What they look like.** Studio was minimized, so the viewport rendered black and I couldn't screenshot them. The shapes, colours, hat, lapels and weapons are unseen. Look at them before trusting this.
- The walk, attack, flinch and death poses in motion.
- Fighting one at its real (invasion) health; two players; phones.

### Next (from the brief)
Look at the crew in Studio and fix what's off, then Lil Cal, Squarewave and Sawtooth, then the rest of the roster.

## 2026-12-21: Spades Slick and Clubs Deuce re-sculpted from the panels

The first crew sculpt was one shared body with size knobs. The owner rejected it: the proportions were off, the four were hard to recognise, and it was below the Jack Noir, imp, ogre, basilisk and lich standard. **The rule from now on:** each character gets their own sculpt, measured from canon panels and built in pairs, with each one checked against its panel in Studio before the next pair starts.

### What's in (`client/Underlings.luau`)
- **Spades Slick** (`spadesParts`) is built on Jack Noir's own parts, because canon draws him as Jack's other self: Jack's almond head, his body, his stick arms (both of them) and his legs and slippers.
  - The coat is Jack's body let down to just above the knees, so the legs are about a quarter of his height as in int-1 01190.
  - Lapels, notch and button line in white.
  - Two narrow scowling eyes and a flat mouth.
  - A fedora with a brim about 45% of his height across, tipped forward, its lit side white.
  - A white crescent down the lit edge of the head and the coat.
  - A knife in his right hand.
- **Clubs Deuce** (`clubsParts`) is measured from int-1 01177 and 01192.
  - A gumdrop of a body, about 70% as wide as he is tall, with no head apart from it.
  - Two dot eyes, the lapel V and the collar.
  - A small fedora whose brim is about 80% of his body's width.
  - Stubby arms with small fists, very short legs and slippers.
- **Shared helpers:** `shine`, `fedora` (with a `lit` option), `limb` (Jack-style jointed limb), `fist` and `slipper`.
- **Hearts Boxcars and Diamonds Droog** were done the same way next (see below). The old shared `crewParts` is gone.

### Checked in Studio (muted)
- Both built on a plain stage next to Jack Noir and were compared with panels 3056, 3090, 3077 and 3092. The comparison sheet is `references/midnight-crew/compare-spades-clubs.png` (gitignored).
- On Aradia's hive, `dev invade spades` and `dev invade clubs` gave both their new bodies. Their feet sit on the floor, they stand at the right scale from the player's camera, and there were no script errors.

### NOT checked
- The attack, flinch and death poses on the new bodies. The pose code is unchanged and the joint names are the same.
- Two players; phones.

## 2026-12-21: Hearts Boxcars and Diamonds Droog, the rest of the crew

### What's in (`client/Underlings.luau`)
- **Hearts Boxcars** (`heartsParts`) is measured from int-1 01216, 01217, 01222 and 01315.
  - One great bell of a body with his head as its top. It is 11.8 studs tall, and 38% of his height across at the widest.
  - A small fedora, two scowling eyes and a frown.
  - A coat collar split at the front, a line down the middle and six white buttons.
  - The broadest white crescent of the four, the full length of his lit side.
  - His left arm stays inside the coat. The right comes out at the chest, as in 01222, and lets a double-bitted axe hang.
  - Short legs and slippers.
- **Diamonds Droog** (`diamondsParts`) is measured from int-1 01198, 01205 and 01315.
  - Tall and slim (10.3 studs): a narrow egg of a head set into sloping shoulders.
  - Narrow eyes, and the thick flat white bar under them that the panels draw.
  - The jacket V running from the neck to the point of a solid white tie, a line down the middle, and three little white heart buttons (as drawn).
  - The crescent down his lit side, a tipped fedora, arms inside the coat, and long thin legs.
- **New helpers:**
  - `patch` draws solid white shapes on a body: the tie and the buttons.
  - `chalkLine` draws tapered white lines.
  - `dense` adds more rings to a body, so painted crescents curve smoothly instead of in steps. It now applies to all four bodies and Spades' head.
- **Clean-up:** the old shared `crewParts`, `CREW_D`, `SUIT` and `EGG` were deleted. `U.CREW` now just lists one look each.

### Checked in Studio (muted)
- All four were built on a plain stage and compared detail by detail against panels 3215, 3116 and 3105. The comparison sheet is `references/midnight-crew/compare-midnight-crew.png`, and the Studio shot is `studio-midnight-crew.jpg` (both gitignored).
- What the comparison changed:
  - Hearts' axe now hangs from an arm outside the coat, with its blades upright.
  - Droog's tie is solid, his jacket shows one V, and his buttons are hearts.
  - Hearts' crescent is broader.
  - Every crescent is smoothed.
- On Aradia's hive, `dev invade` for all four gave each its new body, standing on the floor at the right scale, and there were no script errors.
- Build times are about 2 s each on first use, against Jack Noir's 4.5 s and the basilisk's 2.9 s. They are built one at a time in the background, as before.

### NOT checked
- The attack, flinch and death poses on the new bodies. The pose code is unchanged, and the joint names match.
- Two players; phones.

### Next (from the brief)
Lil Cal (413 saved defeats, validated on the server, with a special reveal), then Squarewave and Sawtooth, then the rest of the roster. Each sculpt is built from its own panels, two at a time, and compared side by side.

## 2026-12-21: Sculpt quality reset (Droog and Clubs as the test pair)

The owner rejected the crew models as below the standard of Jack Noir and the imp, ogre, basilisk and lich.

### What's in
- **`SCULPT_STANDARD.md`** (new, repo root). Read it before you sculpt anything. It covers:
  - what makes the approved models work;
  - what went wrong with the crew;
  - the rules every new model follows from now on.
- **Diamonds Droog and Clubs Deuce** were rebuilt to that standard (`client/Underlings.luau`):
  - separate head and coat masses;
  - lapels, collar, tie, buttons and pocket as real relief slabs with a white edge line;
  - no painted light crescent;
  - a hat each, shaped for him;
  - a rest pose with attitude.
- **Droog:** left hand in his pocket with the elbow out (his left arm stays put in `crewPose`), bowed legs, and a brim curled up at the sides, as in panel 01228.
- **Clubs:** a wide head bulb over a flared coat, and the hooked crowbar from panel 01208.
- **New geometry helpers:** `skin`, `outward`, `slab`, `hring`, `hatLine`, `shoe`.
- **Not changed:**
  - Jack, imp, ogre, basilisk, lich and `Sculpt.luau`.
  - Spades and Hearts still use the old crescent style. They are next, once the owner approves the test pair.

### Checked in Studio (muted, Edit stage)
- Droog and Clubs stood next to Jack and the imp, seen front, three-quarter and close up, against panels 01228 and 01192. The sheet is `references/midnight-crew/quality-test-droog-clubs.png` (gitignored).
- The idle pose ran on both in Edit, and the console showed no errors.

### NOT checked
- A live fight with them (`dev invade`).
- The attack and death poses with the new arms and crowbar.
- Two players; phones.

### Lesson
A thin blob whose thin side lies along its own axis renders inside out: `Sculpt`'s normals face away from the axis. Lay a disc's axis along the surface instead, as Clubs' eyes do.


## 2026-12-21: Spades Slick and Hearts Boxcars to the standard; the sculpt skill

### What's in
- **`.claude/skills/supaburb-sculpt/`**: a project skill, so every collaborator's Claude Code loads it after a pull. It holds:
  - the method from `SCULPT_STANDARD.md`: panels, measuring, the design pass, the build rules, the comparison loop;
  - a table of the helper toolkit;
  - the known gotchas;
  - the Studio stage snippet;
  - two panel tools: `scripts/sheet.ps1` (which now takes jpgs) and `scripts/zoom.ps1`.
- **Spades Slick** was rebuilt to the standard. He keeps Jack's body, as canon draws him. Added:
  - relief collar and notched lapels;
  - Jack's zigzag-tooth sneer (panel 01188);
  - his own snap-brim hat, tipped down at the front;
  - his left hand open;
  - oval feet.
- **Hearts Boxcars** was rebuilt to the standard:
  - two masses: a dome of a head sat on a bell coat that flares to the hem, measured off panel 01216 (hem about twice the head's width);
  - the collar's two flaps as slabs;
  - six real buttons;
  - his own small hat;
  - a slab where the axe arm comes out of the coat;
  - oval feet.
- **Removed**, now that nothing uses them: the crew's old look helpers `dense`, `shine`, `fedora`, `slipper` and `patch`. Every crew member now has a hat of his own.
- **Not changed:**
  - Jack, imp, ogre, basilisk, lich and `Sculpt.luau`.
  - Gameplay numbers, and each model's root size.

### Checked in Studio (muted, Edit stage)
- All four of the crew stood next to Jack and the imp, seen front and close up.
- Spades and Hearts were compared with panels 01190 and 01216. Sheet: `references/midnight-crew/spades-hearts-vs-panels.png` (gitignored).
- All six models build; the console showed no errors.
- The attack and death poses were driven on all four in Edit with `U.attack` and `U.die`. The wind-up raises the knife, axe and crowbar, and the death pose falls back. Shots: `crew-all-four-reset.jpg` and `crew-death-pose.jpg`.

### NOT checked
- A real invasion in Play (`dev invade` on a troll floor), so the server spawn and scale weren't seen in a live fight.
- Two players; phones.

## 2026-12-21: the Midnight Crew checked in live fights; blink landing fixed

### What's in
- **Blink fix** (`server/Enemies.luau`, `bossThink`): a boss that blinks behind you now lands with his feet level with yours. Before, his middle was put at your middle's height, so taller bosses sank into the floor for a moment after each blink (Droog 1.6 studs). It is shared code, so it covers Spades, Droog, Jack Noir, Bro and Snowman. Damage, cooldowns and blink timing are unchanged.

### Checked in Studio (muted, Play solo, real sessions on Vriska's hive and the Land of Maps and Treasure)
- `dev invade` for all four: each spawned on the floor in his sculpted body, with his boss bar.
- Each walked in, wound up behind the red circle and hit. Hits at depth 5: Spades 38, Clubs 24, Hearts 52, Droog 41.
- Seen in screenshots: Spades' and Hearts' wind-ups, and all four death poses. Droog's and Hearts' raised arms were also measured (9.6 of 10.3 studs, 11.4 of 11.8).
- Beating each one (dropped to 1 health, last hit by a normal attack) gave his DISCOVERY toast and counted as a kill.
- Blink, before and after the fix: Droog's worst sink went from 1.61 studs to 0.01. After the fix, alone on the floor, Spades was 0.01 and Jack Noir 0.06.
- No script errors from the game.

### NOT checked
- Fighting one down from full health; the random invasion roll (they were spawned with `dev invade`).
- Bro's and Snowman's blinks after the fix.
- Clubs' wind-up in a still; the flinch pose up close.
- Two players; phones.

### Testing notes
- Go through the main menu (Return) before taking screenshots, and make sure Studio isn't minimized: the 3D view renders black when it is.
- Don't `Destroy()` enemies from a test script. Companions keep hitting them, and the client logs `Creatures:88 attempt to index nil`. Anchor them out of the way instead.
- Spawn one invader at a time. Several blink to the same spot and shove each other.

### Next (from the brief)
Lil Cal, then Squarewave and Sawtooth, then the rest of the roster.

## 2026-12-22: project audit; the Black King sculpted; the Crew sculpted in their own room

Work is on the branch `phase1/black-king-and-crew`, cut from `main` (`811625c`). `main` was not touched.
Backup of `src/` from before: `backups/src-2026-12-21-before-phase1`.

### What's in
- **The Black King** (`client/Underlings.luau`: `U.KINGS`, `kingParts`, `kingPose`) replaces the block dummy. Built from the Act 4 flash on page 3701 (`act-4/01801.swf`): lobed crown with cross and barber-pole band, four different cap points, the scar, shawl and pendant, spikes, striped vest and shirt, the sword through him, his left arm a stump, a tentacle on each side, Skaia sceptre. 67,680 triangles (Jack is 68,998). His size on the server, damage, cooldowns and hitbox are unchanged.
- **The Crew's room** (`server/Story.luau`, `client/Creatures.luau`): the four now wear their sculpted bodies there, with their feet on the floor. They were black block silhouettes, the big ones sunk into it. Any server model tagged `HS_Sculpted` with a `Kind` attribute now gets dressed this way.
- **Invader intros** (`server/Runs.luau`, `client/FX.luau`): invaders spawn facing the arena and the intro films whichever way a boss faces. Cal's used to show his back.
- **Companion card** (`client/CompanionsClient.luau`): waits for the scene playing before it shows. Becsprite's card used to cover the Black King's defeat.
- **Saving** (`server/Data.luau`): a player who leaves while their data is still loading is no longer kept in memory and autosaved.

### Checked in Studio (muted, Play solo)
- Black King: intro, walk, wind-up and swing, defeat scene, card after it, results window. 60 fps in the fight on this PC. Compared with the panel, and beside Jack and an imp.
- Crew's room: all four seen; talked to Droog; left by the door.
- Lil Cal: intro from the front. Earlier the same day: spawn, hits, blinks, death, and the reveal at the 413th win.
- No script errors from the game.

### NOT checked
- The King from full health (he was dropped to 1), and his flinch up close.
- The save fix against a real leaving player: only that `Data.load` returns cleanly for a stand-in.
- Two players; phones; saving in a published place.

### Audit: what is still missing
- Block dummies: Bro and Snowman.
- Not built: Squarewave, Sawtooth, Doc Scratch, Lord English, the Condesce, the rest of the Felt, denizens, other carapacians and the Exiles.
- There is no gallery. The nearest things are the character Database, lore cards and the Discoveries counts.
- No PvBots mode starting in Dirk's room. Light and heavy attacks share timing and damage across characters. Enemy sounds are stock.
- `Data` has no lock against the same player being loaded on two servers at once.
- The F4 admin button covers part of the grist counter (owners only).

### Next
Bro and Snowman, once the owner has seen `references/black-king/comparison.png`. Then Squarewave and Sawtooth, the rest of the roster, a first gallery, and the saving, two-player and phone checks. Combat work (Phase 2) comes after those.

## 2026-12-22: Bro and Snowman sculpted; no block dummies left among the enemies

On the branch `phase1/black-king-and-crew`. `main` was not touched. Backup of `src/` from before: `backups/src-2026-12-22-before-bro-snowman`.

### What's in
- **Bro** (`client/Underlings.luau`: `U.BRO`, `broParts`, `broPose`): 53,464 triangles. From Act 5 Act 2 panels 02766, 02871, 02874, 02880, 02883 and 02892: pointed shades wider than his head, hair blades past the cap, fingerless gloves, flared trousers, sword in his left hand. He kneels on his sword when beaten.
- **Snowman** (`U.SNOWMAN`, `snowParts`, `snowPose`): 66,560 triangles. From intermission panels 01343, 01345_1 and 01347, and Act 5 Act 1 02554: the eight ball on her crown, the wide brim, slit eyes, the coat drawn in green, star specks, the whip in 16 links that uncoils and cracks. Her gun and cigarette are left out on purpose.
- `client/Creatures.luau` dresses both. Server size, health, damage, cooldowns and hitboxes are unchanged. (Jack is 68,998 triangles.)

### Checked in Studio (muted, Play solo)
- Both beside Jack and an imp, and against the panels: `references/bro-snowman/comparison.png` (this PC only).
- Bro in Dave's Apartment: intro, 7 swings, 4 blinks landing on the floor, kneel, body removed. 60 fps, worst frame 18 ms.
- Snowman on her table: the talk, intro, 8 lashes, health bar, giving up at 30%. 60 fps, worst frame 21 ms.
- Snowman again on Dave's roof: 6 blinks landing on the floor, and Dave's hits taking her health down.
- No script errors from the game.

### How it was tested, and what was NOT checked
- A test hook spawned Bro the way his event does. The random guardian event itself was not waited for.
- The hook also started Snowman's talk and fight. The eight ball in the Crew's job and the "Make me." button were not clicked.
- Both were dropped to low health, not fought down from full, and the player couldn't be hurt.
- The flinch was seen in posed stills, not up close in a fight. Snowman's crouch never plays in the story fight, because she gives up first; its whip bunches up at the floor.
- Two players; phones; saving in a published place.

### Next
Squarewave and Sawtooth, once the owner has seen the comparison sheet. Then the rest of the list in the audit above.

## 2026-12-22 (later): how human characters are made, with Bro rebuilt as the test

On the branch `phase1/black-king-and-crew`. Backup of `src/` from before: `backups/src-2026-12-22-before-human-overhaul`. The owner's bar for humans: Jack Noir, Snowman and the Black King.

### What's in
- **`client/Human.luau`**: the shared way to build and move a human (faces, hair locks, folded cloth, hands, planted feet, moves). It builds geometry and motion only; each character brings their own shapes.
- **`client/HumanBro.luau`**: Bro rebuilt from nothing with it. 67,692 triangles (Jack is 68,998). He has an idle with habits (shades, cap, neck), a walk, a run, a braking stop, an entrance, and a victory he plays when a player he was fighting goes down.
- **`client/Ink.luau`**: effects drawn in ink instead of lit up: slash, hit star, dust, speed cuts, black after-images, a brushed danger ring. No lights and no particles; most are gone in half a second. Only Bro uses them so far (`client/FX.luau`). The ring marks the same area as the old disc.
- **`client/Showcase.luau`**: a stage to look at a character from every side and play every move. Open it from the lobby: F4, then SHOWCASE: BRO. This is on the viewer's own screen only.
- `server/Enemies.luau`: the blink message also says where he lands and who he is. Health, damage, cooldowns and hitboxes are unchanged.

### Checked in Studio (muted, Play solo)
- Showcase: front, three-quarter, face and line-up views; walk, run, victory, swing, flash step and beaten buttons. Closing it put the lighting, camera and HUD back exactly.
- All poses (idle, habits, walk, run, stop, swing, flinch, entrance, victory, defeat) looked at from several sides.
- In a session at John's house: his intro, swings, blinks, kneel and exit with nothing left behind, and his victory over a downed player. 60 fps, worst frame 19 ms.
- Jack, Snowman and the Black King still spawn and stand as before. No script errors from the game.

### How it was tested, and what was NOT checked
- A test hook spawned Bro, killed him and killed the player. A fight from full health and the random guardian event were not played through.
- In the showcase, the SIDE, BACK, FEET, SHADES, CAP, NECK, ENTRANCE and HIT buttons were not pressed (the poses themselves were looked at elsewhere).
- Phones and weak devices; two players; the published place.

### Next
The owner looks at Bro. If he passes, the next humans follow the same way, two at a time, and the ink effects can replace the flat red danger discs the other enemies and the Reckoning meteors still use.

## 2026-12-22 (night): the rebuilt Bro was NOT approved; a revised one is waiting for the owner (newest: overrides the section above)

The owner turned down the rebuilt Bro from the section above: generic face, oversized head, hair stuck on, plain shirt, weak silhouette. **It is not the standard for humans.** Nothing here is committed, pushed or merged, and no other human should be started until the owner approves Bro. Backup of `src/` from before: `backups/src-2026-12-22-before-bro-redesign`.

### What's in (uncommitted)
- **`client/HumanBroRevised.luau`**: the revised Bro. Its header lists what was wrong and the design. A blank face, two sharp triangles for shades, one short mass of hair (see the update below), a thick collar, square hemmed sleeves, matte trousers and cap, a wide stance. Kept from the rebuild: hands, gloves, sword, belt, clogs, and the way he moves. New: a guard he holds for a few seconds after a swing or a hit, a stronger flinch, a kneel with the sword clear of his legs.
- **`client/Ink.luau`**: the revised Bro has his own swing (half as wide, with one line inside it) and a shorter flash step (two silhouettes, always behind him).
- **`client/Showcase.luau`**: a sunset rooftop, new light, a drawn shadow, a HIDE button, and REVISED / REBUILD buttons to compare.
- `client/Underlings.luau`: the new kind `brorevised`, and an optional material for a sculpt part.
- **The Bro you fight in the game is still the rebuild.** The original is in git at `379f646`.

### Checked in Studio (muted, Play solo)
- Showcase: HERO, FRONT, SIDE, BACK, FACE, SWORD, LINE-UP; WALK, RUN, ENTRANCE, VICTORY; SWING, FLASH STEP, HIT, BEATEN; HIDE and REVISED / REBUILD. Closing it put the lighting and camera back exactly. 59 fps. No script errors.
- The rebuild still uses its own effects.
- Shades, cap, neck, flinch and kneel looked at as frozen poses.
- Sheet: `references/human-overhaul/bro-revised-sheet.jpg` (this PC only).

### NOT checked
- The revised Bro in a real fight. He isn't wired in until the owner says so.
- FEET; turning on the spot and stopping, watched closely; his triangle count; phones and weak devices; two players.

### Known flaws
- The shirt covers part of the buckle when he bends or kneels. The knee joint shows a faint seam very close up.

### Update, later the same night: hair and body redone from the panels
The owner said "ur getting there", but the hair was far too long and spiked and the anatomy a bit off. Backup from before this pass: `backups/src-2026-12-22-before-bro-anatomy`.
- **Hair:** one skin from temple to temple, stopping at the jaw, with two small points at each back corner (02766, 02763, 02880, 02893). The long spikes of 02871 are out: the owner turned them down.
- **Body**, measured in heads from 02766 and 02871 (table in the file's header): chin on the collar instead of a bare neck, a straight box of a trunk instead of a taper, narrower shoulders and sleeves, slimmer legs that are one width to the knee and then flare, straighter knees when he stands.
- **Moves:** his hand used to drift across his face at the end of the cap tug, the shades push and the victory pose. It now holds until he lets go.
- 68,792 triangles just before the last small fix (the same number of triangles after it); Jack has 68,998.
- **Checked in Studio this pass:** showcase HERO, FRONT, FACE, BACK, LINE-UP, WALK, SWING (the arc still trails the blade), no script errors. As frozen poses: shades, cap, neck, entrance, victory, run, swing, flinch, kneel.
- **Not re-checked live this pass:** RUN, FLASH STEP, HIT, BEATEN, ENTRANCE, VICTORY. Still never checked: a real fight with him, phones, two players.
- Sheet: `references/human-overhaul/bro-panels-vs-model.jpg` (this PC only). `Homestuck-bro-test.rbxlx` is rebuilt with this version.

## 2026-12-22 (later): the owner approved the revised Bro; he is the Bro you fight now (newest: overrides the section above)

The owner said "Put him in". Committed as `2b8dc0d`, not pushed. Backup from before: `backups/src-2026-12-22-before-bro-swap`.
- `client/Underlings.luau`: the kind `bro` is built from `client/HumanBroRevised.luau`. The kind `brorevised` is gone. `client/HumanBro.luau` (the first rebuild) is still in `src/` but nothing uses it.
- `client/Ink.luau`: `KITS.bro` has the thinner swing and the shorter flash step; the old swing's drawings are removed.
- `client/Showcase.luau`: the REVISED / REBUILD buttons are gone, since there is nothing left to compare.
- Health, damage, cooldowns, speed and hitboxes were not touched.
- `Homestuck.rbxlx` is rebuilt with all this.

**Checked in Studio** (muted, Play solo, a real session on the Land of Light and Rain that rolled the Guardian Strife event by itself): he spawns from the event on the floor at the right size; walks up, holds his guard, swings with the ink arc on the blade; flash steps (9 studs); takes damage from John's hammer; kneels when beaten, disappears and leaves nothing behind; boss bar, grist and rung-up as before. The showcase opens. No script errors. A second Bro was spawned by a test hook, and the final blows were dealt by it too.
**Not checked:** beating him from full health by hand; him beating a player with the new model (his victory was only seen as frozen poses); phones; two players; the published place.


## 2026-12-22 (robots): Squarewave and Sawtooth, Dirk's rapbots

Bro is committed (`2b8dc0d`, branch `phase1/black-king-and-crew`, not pushed). The work below is committed too (`d1331ca`, not pushed). Backup of `src/` from before: `backups/src-2026-12-22-before-robots`.

- **`client/Robots.luau`** (new): both sculpts, how they move, and what they shoot. The header lists the comic panels, measurements and design. Squarewave is 48,912 triangles, Sawtooth 68,684 (Jack is 68,998). `client/Underlings.luau` hands it the sculpting tools and registers both kinds.
- **Squarewave**: 900 health, 12 damage. Throws a blue square wave at you. Shorts out when beaten, sits down, and his head rolls off.
- **Sawtooth**: 3,000 health, 24 damage. Hovers on rocket shoes. Throws his cloak open and fires five rockets in a fan, each along its own red warning line; the middle one is aimed at you. A whole volley can hurt each player once (`Combat.projectile` takes a shared `hit` table).
- **Where**: Dirk's Apartment only, as rare invaders (`Content.invasions`): Squarewave 15%, Sawtooth 5% and only after someone in the party has finished a session. They come after Lil Cal in the list, so his odds are the same.
- **Drawn shots**: `Combat.projectile` passes a `look` name; `client/FX.luau` draws it through `client/Ink.luau` (`Ink.add`, `Ink.place`, `Ink.smoke`). Other enemies' shots, damage, cooldowns and hitboxes are unchanged.

**Checked in Studio** (muted, Play solo, as Dirk, real sessions in Dirk's Apartment with the invasion chance forced to 100% in the test copy): each arrived by himself, on the floor, with his entrance; Squarewave's shot hits; he takes damage from Dirk's sword; Sawtooth flies, shows his warning lines, hits a player who stands still once per volley; both defeats, the discovery message and the reward; 60 fps with Sawtooth moving; no script errors. Both stood next to Jack and an imp. Sheet: `references/robots/robots-sheet.jpg` (this PC only).
**Found and fixed on the way:** with six rockets the middle of the fan was a gap, so standing still was safe. It is five now.
**Not checked:** the last change (Sawtooth's rack brackets moved in, so they no longer poke through his cloak) was only looked at on the stage, not in a fight; either fight from full health by hand (a test hook dealt the final blows); how fair the numbers feel; phones; two players; the published place.


## 2026-12-22 (the Felt): Itchy and Cans

The robots are committed (`d1331ca`, branch `phase1/black-king-and-crew`, not pushed). The work below is committed on top of that (`4f435e9`, not pushed). Backup of `src/` from before: `backups/src-2026-12-22-before-felt`.

- **`client/Felt.luau`** (new): both sculpts and how they move. The header lists the comic panels, measurements and design. Itchy is 32,308 triangles, Cans 64,692 (Jack is 68,998). `client/Underlings.luau` hands it the sculpting tools and registers both kinds.
- **Itchy (#1)**: 1,200 health, 10 damage, fast. Every 6 seconds or so he stops for 0.6 s with a clock face behind him (the warning), then runs a ring round you too fast to follow, leaving see-through copies of himself, and comes out of it swinging. Stunning him stops the run. The run itself does no damage.
- **Cans (#15)**: 3,600 health, 32 damage, slow. His punch throws you about 31 studs, with "CLOCK!" and a calendar that jumps from Monday 13 to Monday 20. Blocking cuts the damage as usual and halves the push. The throw stops short of whatever is behind you.
- **Where**: rare invaders in the troll hives: Itchy 3%, Cans 1.5% and only after someone in the party has finished a session. They come last in `Content.invasions`, so everyone else's odds are the same.
- **Shared code touched**: `Combat.damagePlayer` now returns the damage if it landed. Other enemies' damage, cooldowns and hitboxes are unchanged.

**Checked in Studio** (muted, Play solo, as Karkat, real sessions in his hive with the invasion chance forced to 100% in the test copy): each arrived by himself with his entrance; Itchy's clock, run, copies and hits; a stun stopping his run; Cans' punch, throw, word and calendar; a blocked punch (17 damage instead of 55, 14 studs instead of 31); both defeats; 60 fps standing in the hive; no script errors from the game. Both stood next to Jack. Sheet: `references/felt/felt-sheet.jpg` (this PC only).
**Found and fixed on the way:** being punched into a rock fired you 22 studs into the air; the greens glowed like neon in the hives; Cans' coat had a hole in it; the word was hidden behind the boss bar.
**Seen, not changed:** if a gate pylon stands between Cans and the camera, it hides part of his entrance.
**Not checked:** either fight from full health by hand (a test hook dealt the final blows); how fair the numbers feel; phones; two players; the published place.
**Studio note:** text boards set to "always on top" (`AlwaysOnTop`) do not appear in the MCP's screenshots.

## 2026-12-22 (the Felt): Eggs and Biscuits

Committed (`a312e2c`, branch `phase1/black-king-and-crew`, not pushed). Backup of `src/` from before: `backups/src-2026-12-22-before-eggs-biscuits`.

- **They arrive together**, as one invasion with one title card and one boss bar that measures both. It counts as beaten when both are down.
- **Eggs (#12)**: 1,900 health, 13 damage. He rings his egg timer ("RIIIING") and later versions of himself and Biscuits turn up to help, for up to 14 seconds. At most 4 at once, with 12% of the health and half the damage. Stun him while it rings, or while they are out, and he fumbles the timer ("FWANK!") and they all vanish. Copies give no kills and no grist.
- **Biscuits (#13)**: 2,300 health, 22 damage, slow. He climbs in his oven, where you can't see him. It rattles for 2.4 s over a red circle, then he bursts out at whoever is inside the circle. A stun gets him out early, with no burst.
- **Where**: 2.5% on the troll hives. Last in `Content.invasions`, so everyone else's odds are the same.
- **Sculpts** (`client/Felt.luau`, panels and measurements in its header): Eggs 45,272 triangles, Biscuits 50,484 (Jack is 68,998).
- **Shared code touched**: `Hud.boss` can measure two on one bar; an enemy with the attribute `Hid` has its body put away (`client/Creatures.luau`). Existing enemies' numbers are unchanged.

**Fixed on the way:** the numbers on Itchy's and Cans' hats were drawn inside out. The red warning circles of tall sculpted enemies floated about 3 studs up; they are on the floor now.

**Checked in Studio** (muted, Play solo, as Karkat, real sessions in his hive with the invasion forced in the test copy): the entrance; the ring and the copies; the oven, its circle, the burst and the door; a stun undoing each trick; their hits on an unprotected player; each beaten with a test hook, the bar staying until both were down, and the Discovery message; 60 fps; no script errors from the game. Both stood next to Jack, Itchy and Cans. Sheet: `references/felt/eggs-biscuits-sheet.jpg` (this PC only).
**Not checked:** the fight from full health by hand; how fair the numbers feel; the "FWANK!" word on screen (only that the fumble fires); blocking or dodging the oven's burst; the limit of 4 copies; the warning circles of the older enemies one by one; two players; phones; the published place.
**Worth knowing:** on "The Reckoning" floors the meteors do 80 damage to enemies too, which kills the copies in a few seconds. Enemies notice you from 140 studs, so a pair that arrives further away stands still until you come closer.

## 2026-12-22 (the Felt): Crowbar and Sawbuck

Built on top of `a312e2c` on branch `phase1/black-king-and-crew`. Not pushed. Backup of `src/` from before: `backups/src-2026-12-22-before-crowbar-sawbuck`.

- **Crowbar (#7)**: 2,600 health, 20 damage. About every 7 seconds he puts the crowbar up for 2.6 s, with a red line round him. Shots that hit him then do nothing and fly back at whoever fired them, for 80% of his damage, slow enough to dodge. Close-up attacks still land, and a stun drops the guard.
- **Sawbuck (#10)**: 4,000 health, 26 damage, slow; his attack is a belly slam round him. Each fifth of his health he loses sets time off: everyone within 30 studs is in the striped desert from the comic for 1.5 s, where they can't be hurt, then he and they are back where they stood 3 seconds before. A hit that passes two marks sets it off once.
- **Where**: rare invaders in the troll hives, each alone: Crowbar 2.5%, Sawbuck 2%. Last in `Content.invasions`, so everyone else's odds are the same.
- **Sculpts** (`client/Felt.luau`, panels and measurements in its header): Crowbar 40,440 triangles, Sawbuck 53,084 (Jack is 68,998). The desert and its sky are drawn there too (`F.desert`, `F.moons`, 26,832 together).
- **Shared code touched**: `Combat.projectile` asks whether its target is guarding (`e.guardUntil`; only Crowbar ever is). The lookup inside the Rewind ability is now `Combat.before`. Existing enemies' and players' numbers are unchanged.

**Fixed on the way:** the desert was first drawn as neon and nearly whited out the screen. Don't use neon for anything that big on a floor with bloom.

**Checked in Studio** (muted, Play solo, as Karkat, real sessions in his hive with the invasion forced in the test copy): both arrived by themselves, with their entrances; a shot at Crowbar's open side (30 damage) and into his guard (none to him, 28 to the shooter); a stun dropping the guard; Karkat's heavy attack landing through it (83); Sawbuck's jump, with the player put back on the exact spot from 3 seconds before; two marks passed at once; his slam (45 at depth 5); both defeats and Discovery messages; God Tier Dave's Rewind; 60 fps after a jump; no script errors. Both stood next to Jack. Sheet: `references/felt/crowbar-sawbuck-sheet.jpg` (this PC only).
**Not checked:** either fight from full health by hand (a test hook set health and dealt the final blows, and fired the test shots); how fair the numbers feel; real characters' own ranged attacks into the guard; the frame rate during a jump; two players, so what someone outside the jump sees; phones; the published place.

## 2026-12-22 (the Felt): Clover and Die

Built on top of Crowbar and Sawbuck, same branch. Not pushed. Backups of `src/`: `backups/src-2026-12-22-before-clover-die` and `backups/src-2026-12-22-clover-die-done`.

- **Clover (#4)**: 1,500 health, 12 damage, throws pool balls from range. He is lucky: a blow of 19 or more misses him and costs him one of the four leaves over his head. With none left everything lands for 7 seconds, then they grow back. Light attacks always land, and so does anything while he is stunned. About every 9 seconds he dances for 1.2 s with pool balls going round him, then two rings of them roll out; one ring hurts a player once at most.
- **Die (#6)**: 2,400 health, 19 damage, jabs with a pin. About every 8 seconds he puts a pin in his doll of you (1.2 s, a pin hangs over that player's head) and is gone for 2 seconds; a red ring shows where he will land, just behind that player. After landing he stands dazed for 1.8 s. A stun before the pin is in stops the whole thing.
- **Where**: rare invaders in the troll hives, each alone, 2.5% each. Last in `Content.invasions`, so everyone else's odds are the same.
- **Sculpts** (`client/Felt.luau`): Clover 33,000 triangles, Die 48,732 (Jack is 68,998). The balls, pins and leaves are drawn there too.
- **Shared code touched**: `Combat.damageEnemy` asks whether its target is lucky (only Clover has leaves). Lil Cal's blink spot is now worked out in `behind`, which Die uses too. **Bug fixed for every boss:** starting a trick did not call off a walk already under way, so they slid along while doing it; `halt` stops them. That changes how the earlier Felt's tricks play (they now stand still, as intended).

**Checked in Studio** (muted, Play solo, as Karkat, real sessions in his hive with the invasion forced in the test copy): both arrived by themselves; a 12-damage hit landing on Clover, four 28s missing, the fifth landing, the leaves back after 7 s; he keeps his distance and stands still to dance; one hit per ring (10); Die going, being out of reach, landing 3 studs behind the player, his ring (25) and daze; a stun stopping the pin; leaving the session while he was away; both defeats and Discovery messages; 60 fps in Clover's dance (worst frame 23 ms); no script errors. Sheet: `references/felt/clover-die-sheet.jpg` (this PC only).
**Not checked:** either fight from full health by hand; how fair the numbers feel; the earlier Felt's tricks again after the `halt` fix; two players; phones; the published place.

## 2026-12-22 (the Felt): Fin and Trace

Same branch, not pushed. Backup of `src/` from before: `backups/src-2026-12-22-clover-die-done`.

- **Fin (#5)**: 2,200 health, 18 damage. About every 8 seconds he sees where you are going: an orange trail runs from you to where you will be in a second if you keep moving the same way, with a red ring there, and he is there to meet you. Three times in a row, each a fresh look. Change direction and he misses. A stun stops it.
- **Trace (#3)**: 2,000 health, 16 damage. About every 10 seconds he gets on your trail for 6 seconds: the last 2.4 seconds of where you have been hang in the air in red, and a punch on any of it hurts you wherever you are now. Lead it away from him. A stun ends it.
- **Where**: rare invaders in the troll hives, each alone, 2% each. Last in `Content.invasions`, so everyone else's odds are the same.
- **Code**: `foresee` and `follow` in `server/Enemies.luau`; `rope` and the `future/bite/past/pastend/swat/felt` handlers in `client/FX.luau`. Sculpts in `client/Felt.luau`: Fin 45,024 triangles, Trace 46,572 (Jack is 68,998).

**Checked in Studio** (muted, Play solo, as Karkat, in his hive): Fin arriving by himself; running straight or standing still gets all three bites (20 each), changing direction dodges all three, a stun stops it. Trace: a blow every 1.4 s or so if you stand still, a hit landing with the player 30 studs away, no more hits once the trail was led off, a stun ends it. Both beaten; leaving the session with both tricks running leaves nothing behind; 60 fps (worst frame 46 ms); no script errors. Itchy, Eggs and Crowbar stand still during their tricks since the `halt` fix. Sheet: `references/felt/fin-trace-sheet.jpg` (this PC only).
**Not checked:** Trace arriving by himself (he was called in); a full fight by hand; how fair the numbers feel; two players; phones; the published place. Fin's brim was lifted a little and the trails dimmed after the fights: the brim was looked at again, the trails not yet.

## 2026-12-22 (the Felt): Doze and Stitch

Same branch, not pushed. Backup of `src/` from before: `backups/src-2026-12-22-fin-trace-done`.

- **Doze (#2)**: 2,400 health, slow (speed 5). Whatever you do to him reaches him 2.4 seconds later: dots hang about him until each hit lands. His one blow takes 2.6 seconds to arrive and does 40 to everyone within 13 studs. Walk out of it.
- **Stitch (#9)**: 2,300 health, 18 damage. Below 90% health, about every 13 seconds, he puts up an effigy of himself and sews for 4.5 seconds, which heals him 14% of his health. Hitting the effigy hurts him 1.75 times as much as hitting him, and stops the healing for a second. A stun ends it.
- **The effigy stands on a tailor's stand.** The comic hangs them up by the neck; that is not something to show in a Roblox game. This was Claude's decision, not the owners'.
- **Where**: rare invaders in the troll hives, each alone, 2% each. Last in `Content.invasions`, so everyone else's odds are the same.
- **Code**: `Combat.damageEnemy` handles `late` (Doze) and `effigy`; `mend` in `server/Enemies.luau`; `late/mend/mended/mendend/torn` in `client/FX.luau`. Sculpts: Doze 41,708 triangles, Stitch 52,584, the effigy 15,548.

**Checked in Studio** (muted, Play solo, as Karkat, in his hive): Stitch arriving by himself; healing 517 to 662 when left alone, losing health and not healing while the effigy is hit, a stun ending it; Doze's hits landing between 1.9 and 2.9 seconds late, the last one too; standing in his circle costs 40, walking out costs nothing; both beaten, Discovery messages; leaving with both in the middle of something leaves nothing behind; 60 fps (worst frame 22 ms); no script errors. Sawbuck's trick again after the `halt` fix. Sheet: `references/felt/doze-stitch-sheet.jpg` (this PC only).
**Not checked:** Doze arriving by himself (he was called in); a full fight by hand; how fair the numbers feel; two players; phones; the published place.

## 2026-12-22 (the Felt): Matchsticks and Quarters

Same branch, not pushed. Backup of `src/` from before: `backups/src-2026-12-22-doze-stitch-done`. All fifteen of the Felt now have a model and a fight (Snowman is in `client/Underlings`).

- **Matchsticks (#11)**: 2,600 health, 20 damage. About every 11 seconds he lights a fire under himself and three round you. The one he is coming out of roars and draws a ring for 0.9 seconds, then he steps out of it swinging (22 within 9 studs), three times. Standing in a fire burns you for 6 every half second. A stun puts them all out.
- **Quarters (#14)**: 3,000 health, 24 damage. About every 9 seconds he puts his head down and runs at where you are standing (30). The way he'll go is marked on the floor for 0.9 seconds, and he doesn't turn. A stun stops him.
- **How much of this is canon.** The comic draws only their heads and shoulders, in one photograph each (01170, 01257_3). Their coats, hands and feet are ours, cut to match the others. Matchsticks travelling by fire and carrying an extinguisher comes from search results quoting the MS Paint Adventures wiki; the wiki itself couldn't be opened. For Quarters no power could be confirmed (TV Tropes calls his minigun fanon; a quiz credits him with summoning coins), so he has none: he is muscle, as the comic says.
- **Where**: rare invaders in the troll hives, each alone, 2% each, last in `Content.invasions`.
- **Code**: `kindle` and `rush` in `server/Enemies.luau`; `fires/roar/burst/firesout/paw/rushend` in `client/FX.luau`; the flame is `F.flame` in `client/Felt.luau`. Sculpts: 44,980 and 45,800 triangles.

**Checked in Studio** (muted, Play solo, as Karkat, in his hive): both arriving by themselves; Matchsticks hitting somebody who stands still on each of his three exits, missing somebody who runs, burning somebody in the fire; Quarters hitting somebody who stands still and missing somebody who sidesteps; a stun ending either; both beaten; leaving with both in the middle of something leaves nothing behind; 59 fps with both of them and Bro there (worst frame 63 ms); no script errors. Sheet: `references/felt/matchsticks-quarters-sheet.jpg` (this PC only).
**Not checked:** a full fight by hand; how fair the numbers feel; two players; phones; the published place.

## 2026-12-22 (Phase 1): the Trophy Hall

Same branch, not pushed. Backup of `src/` from before: `backups/src-2026-12-22-felt-done`.

- **What it is**: the plan's character and enemy gallery, modelled on Grandpa Harley's hall in Act 3 (panels 00851 to 00854, 00911 to 00917). The way in is a mantelpiece at the edge of the lobby (E); the pad in the middle leads out.
- **Rooms**: the main hall (imp, ogre, basilisk, lich), Derse (Black King, Jack, the Crew), the Striders (Bro, Lil Cal, Squarewave, Sawtooth), the Felt racked like pool balls with Snowman as the eight, the cast (all 36 in five groups; Next turns the plinth), a reading room (14 documents and the companions), and a secret room behind the fireplace.
- **Unlocking**: never met = a dust sheet and "?????". Met = a black shape. Beaten = the full moving sculpt, a win count and a longer note. A board over the fireplace keeps the totals. Lil Cal changes places when nobody is looking.
- **Saved in** the existing `Discoveries`, `Lore`, `Secrets`, `Memories` and `Crew` fields. Wins now count in sessions, in the village and in the rooftop drill. Training dummies don't. Kills made before this update weren't counted anywhere, so those plinths start empty (the Black King, Crew and biscuits read older records).
- **Code**: `shared/Exhibits` (who, where, what is known), `server/Gallery` (building, door, leaving), `client/Gallery` (bodies, plates, prompts). How many bodies are out follows the frame rate, between 4 and 22.
- **Also fixed: a stuck camera.** If you respawned while a cinematic had the camera (a boss intro, an arrival), it stayed on your old body until the next death. `client/Spectate` now waits for the new body.

**Checked in Studio** (muted, Play solo): going in and out by the door, the pad and the SBURB GATE button; walking through every arch and the fireplace; dying inside; an empty, a half-full and a full save; Read, Next, and all 14 documents; a locked document being refused; Lil Cal moving; an imp, an invader and the Black King being recorded; the hall after a session; 60 fps with all fifteen of the Felt out (this PC); the camera after respawning mid-cinematic, in the lobby and in a session.
**Not checked:** two players in the hall; phones; a real save across servers (needs the published place); the rooftop drill's wins; the main menu's Database opened from inside. Some companion portraits showed blank in the first look and were not looked at again.

## 2026-12-22 (Phase 1): saves can't be overwritten by a second server

Same branch, not pushed. Backup of `src/` from before: `backups/src-2026-12-22-before-save-lock`. This was the shortcut noted at the top of `server/Data.luau`.

- **How**: loading writes a `_lock` into the save, every save renews it, leaving or shutting down takes it out. Everything goes through `UpdateAsync`. Same store and keys, so no save moves and old saves still load.
- **Changing servers quickly**: the new server waits up to 40 seconds for the old one's last save. If it's still held after that, the player is sent out with a message and nothing is written. A lock nobody has renewed for 6 minutes (a crashed server) no longer counts.
- **A server that lost its lock** stops saving and sends the player out.
- **In Studio** the lock is taken over at once. So testing on the live save while the owner of that save is in the live game will send them out of the live game.
- **Shutdown** now waits for the saves to finish (up to 25 seconds) instead of a flat 3.

**Checked** in Studio with a stand-in store that has delays, copies as JSON and refuses what the real one refuses: 17 checks with two copies of the save code as two servers (hopping, a crashed server and it coming back, rejoining at once, leaving mid-load, failed loads and saves, crossing saves, old saves), then the real game with it: a session, kills, leaving and coming back, and stopping the game.
**Not checked:** the real DataStore, which needs the published place with API access on.

## Update, 22 December 2026: two of the Exiles live in the lobby

- **The Wayward Vagabond** and **the Peregrine Mendicant** are sculpted from the act 2 to 4 panels (`client/Exiles.luau`, built like `client/Felt.luau`
  and wired into `Underlings` and `Creatures`). They are nobody's enemies, so they have no numbers and no plinth in the Trophy Hall.
- `server/Exiles.luau` puts them either side of the Pesterchum lounge: the Mayor in Can Town as he drew it, the mail carrier by her mailboxes.
  They talk through `server/Adventure`'s window. One errand, once per save: carry a letter across to the Mayor and come back (75 grist).
  Progress is `profile.Exiles.mail` (nil, "carrying", "delivered", "paid"). A dialogue node can now have `move`, which the speaker acts out.
- Their colours were judged in the lobby's light: on a plain grey stage they look too dark.
- **Checked in Studio (muted, solo):** both beside Jack and an imp; every pose; the whole errand through the real prompts, paid once; the
  salamanders' talk still works; the gate still takes you out of a conversation; about 58 fps in Can Town; no script errors.
- **Not checked:** two players, phones, a real save, and the plain stand-in bodies used where sculpts can't be drawn.
- The other two came next: see the section below.

## Update, 22 December 2026 (morning): all four Exiles are in the lobby

- **The Aimless Renegade** (CAUTION tape, act 4) and **the Windswept Questant** are sculpted in `client/Exiles.luau` next to the other two. Kinds
  `renegade` and `questant`. Panels and measurements are in that file's header.
- The Renegade is drawn with a rifle in the comic. It is left out on purpose, and he holds the gavel he made instead.
- `server/Exiles.luau`: he holds court in the corner at (48, 0, -50), with a crate marked JUDGE, a jury of shells and tape on posts. She stands at a
  campfire beside Can Town. Both only talk; no errand and nothing to pay out.
- **Checked in Studio (muted, solo):** both on the stage beside an imp, the Vagabond and the Mendicant, from front, side and back; both gestures of each; talks through the real
  prompts, down to a closing reply (not every branch); the gate afterwards; about 58 fps in the lobby with one 70 ms frame; no script errors.
- **Changed after the last lobby look:** the Questant's cloth is a shade lighter, the court lamp dimmer, and the Renegade's raised hands go higher (that pose was seen on the stage only).
- **Not checked:** two players, phones, and the plain stand-in bodies.

## Update, 22 December 2026 (morning, later): Doc Scratch receives visitors in the Trophy Hall

- **Doc Scratch** is sculpted in `client/Scratch.luau` from act 5 act 2 (03761, 03785, 03805, 03762), on the helpers `client/Exiles` now hands out as
  `kit`. Kind `docscratch`, about 26,000 triangles. Two gestures: a bow, and one hand held out to show you something.
- He stands in the reading room (`server/Exiles` has his place and his lines). His typewriter, scrapbook and bowl of sweets are on the table there
  (`server/Gallery`). He only talks: not a boss, not an exhibit, no numbers.
- He hints that the hall has one more room, and says he has changed the subject.
- **Checked in Studio (muted, solo):** on the stage beside an imp and Snowman, all round; both gestures; in through the mantel, every one of his six
  answers, and back out by the pad; about 59 fps in the room with one 80 ms frame; no script errors.
- **Not checked:** two players, phones, and the plain stand-in body.

## Update, 22 December 2026 (morning, last): two players at once, checked for the first time

- **No game code changed.** The new thing is a test you can run again: `tests/two-players/run.ps1 -Part 1` (or 2). Its header says how to start it.
  It opens a throwaway copy with a server and two players in Studio and plays them through the game by itself, muted.
- **Seen working with two players:**
  - Lobby: separate saves; changing character; two conversations at once, with two Exiles or with the same one; the letter pays only the one who carried it; the Trophy Hall alone and together.
  - Gate: the first one on hosts, and the other can't change the mode. Adventure, dreams and training take both.
  - Session: both land; both see and hurt the same enemy; the kill counts for one and the XP for both; falling and waking; the next floor; an invader; the boss; the win; leaving one at a time; one dropping out; both falling, which closes the session and leaves no enemies behind.
  - 1 v 1: equal health, damage, the KO, 150 grist to the winner and 40 to the loser, home again.
  - No script errors from the game on the server or either player.
- **Last run:** 37 of 37 checks in part 1, 16 of 16 in part 2.
- **How far that goes:** the test moves the players and deals the damage from scripts. Nobody pressed attack buttons, so aiming, dodging, animations and lag between two people are still
  unseen. The main menu was open on both screens during the runs; afterwards both were taken through it and seen side by side in the lobby.
- **Not checked:** 2 v 2 and free for all (they need 3 or 4 players, and this PC has memory for two), the Midnight Crew's room and Snowman with two, spectating somebody else's match, phones, and a published place.
- Roblox's own player list logs errors and asks for profiles non-stop during these tests, because the test players aren't real accounts. The same happens in a place with none of our code.

## Update, 22 December 2026 (afternoon): the Condesce is in the game

- **The Condesce** is sculpted in `client/Condesce.luau` from 04060, 04061, 04067, 04068, 04870, 04855, 07977 and 08079 (measurements in its header). Kind `condesce`,
  69,330 triangles with ink, against Jack Noir's 68,998.
- **Where she turns up:** a rare invader on the alpha kids' homes and Lands (3% a floor, once somebody in the party has finished a session). She is last in
  `Content.invasions`, so everyone else's odds are the same.
- **Her move, `hurl`** (`server/Enemies`, drawn by `H.hurl` in `client/FX`): she rises, lifts four pieces of the ground in red and blue, and throws them one after
  another at where somebody is standing. A ring shows each one coming down. Stunning her drops the ones she still has. If you change the timing in
  `Content.enemies.condesce.hurl`, change `C.wait`, `C.gap` and `C.n` in `client/Condesce` too.
- **Trophy Hall:** she has a plinth in the Derse room with a lamp of its own.
- **Checked in Studio (muted, solo):** on the stage beside Jack and Snowman, front, side, back and face; every pose; her entrance on Dirk's roof; the throws, their
  timing and damage; running makes all four miss by 15 studs or more; a stun mid-lift; her defeat and the message for it; her plinth. 62 fps in the fight, 56 in the hall. No script errors in the last runs.
- **Fixed on the way:** `Combat.fx` reads a field called `from` as one position. Sending a list under that name stops the loop that runs every enemy, so don't.
- **Seen, not changed:** an invader can land up to about 142 studs from a player still at the spawn, and bosses only notice you within 140. It stands there until you move.
- **Not checked:** two players, phones, the plain stand-in body, and her turning up by her own odds (she was called in with the Studio command).

## Update, 22 December 2026 (evening): Lord English is on his plinth

- **Lord English** is sculpted in `client/English.luau` from 08050, 08051 and 08076_3 (measurements in its header). Kind `english`, 69,970 triangles with ink,
  against Jack Noir's 68,998.
- **His colours change**, as they do in the comic: both eyes, the lining of the coat and the light round him go through six sets, one every 0.8 seconds. Those groups are
  modelled in white and tinted by `shine`. With "Glitches and flashes" off he holds still on the first set.
- **Where he is:** only on the plinth that already had his name on it, behind the fireplace in the Trophy Hall, and only for a player who has opened the last depth
  (`Exhibits.arrived`: `Depth` 8). Before that the plinth is empty, as it was. Only that player sees him. He roars when you walk in and when you press Look.
- **He is not an enemy.** He isn't in `Content.enemies`, isn't in the hall's counts, and turns up in no session. He has attack, hurt and death poses ready for a fight that isn't designed yet.
- **Fixed on the way:** the black sheet in the fireplace hung between you and your own camera, so the first steps into that room were a black screen. It is now
  taken away, on your screen only, while you are behind it.
- **Checked in Studio (muted, solo):** on the stage beside Jack, Snowman and the Black King; front, three-quarter, back and face; idle, wind-up, roar and the kneel. In the hall: the plinth
  empty at depth 1 and him on it at depth 8 (the test copy's "Grant everything" was set to give 8); walking in through the fireplace; his card; flashes off; the sheet coming back when you leave. 60 fps in his room. No script errors.
- **Not checked:** two players, phones, reaching depth 8 by playing, his walk, and the hurt pose. The small tear on the left hip of his trousers in 08050 isn't modelled.

## Update, 22 December 2026 (night): two Denizens, in their own chambers

- **Only two Denizens are ever drawn in the comic: Typheus and Yaldabaoth.** Echidna, Cetus, Hephaestus, Abraxas, Hemera and Nyx are only talked about, so they have no bodies here. Don't invent any.
- **Sculpted** in `client/Denizens.luau` from the full-length paintings on pages 8986 (07083) and 7897 (05994), and 08058, 08059 and 08075_1. They are the comic's size, about 100 studs tall.
  About 69,000 triangles with ink for Typheus and 55,400 for Yaldabaoth, against Jack Noir's 68,998. The line each body lies along is in `shared/Denizens.luau`, used by the sculpt and by the invisible balls that make him solid.
- **Typheus** is at the bottom of the old pipe on the Land of Wind and Shade ("Climb in"), once the errand about its imps is done.
- **Yaldabaoth** is behind a new door with a keyhole, on the left in Lord English's room behind the Trophy Hall fireplace. It opens for a save at the last depth (`Exhibits.arrived`).
- **What you can do:** walk up and "Listen". He bends down, his face gets louder, and a card says what you make of it. Only John understands Typheus. No fight, no reward, no numbers changed.
- **How it works:** `server/Denizens.luau` builds both chambers and moves players in and out (attribute `Denizen`; `Safe` is the chamber while you are in it, and what it was is handed back). `Zone` is cleared while you are inside,
  or the imps at the pipe would keep chasing. `client/Lairs.luau` builds the body when you arrive (about 2.5 seconds) and removes it when you leave. They are not in the start-up build queue.
- **Checked in Studio (muted, solo):** both doors locked and open; both chambers; idle, "Listen", the card as John and as Rose; static holding still with "Glitches and flashes" off; walking into Typheus; falling, dying and the gate button inside his chamber; both ways back. 57 to 58 fps with Typheus. No script errors.
- **Not checked:** two players in one chamber, phones, reaching either door by playing (the errand and the depth were set by a test hook), and falling or dying in Yaldabaoth's chamber (same code). There is a gap under Typheus's neck that you can walk through into his coil; it matches his shape.

## Update, 22 December 2026 (late night): Prospit and Derse

- **Both kingdoms are drawn from the comic** in `client/Moons.luau` (panels and what they show in its header): cathedral towers, the chain and the spiked planet, dream towers with the ball room, a small round moon with the
  city standing out of it on every side. Prospit alone has domes, a colonnade and Skaia close by. Derse has violet checks, its crowned banners and the horrorterrors past the edge.
- **How it works:** the server puts down plain solid stones (`K.moon` in `shared/Sets`, tag `MoonPiece`), and each player's own game dresses them with the mesh. Where meshes aren't allowed the plain stones stay.
  The skyline is `Moons.city`, built by `Arena`; nothing in it collides. Each kind of building is one mesh, made once and cloned.
- **Also used** on the lobby's and the main menu's horizon, in the two dream-bubble rooms, and for the towers in the Trophy Hall's Derse room.
- **Route correction (canon):** page 4405 draws which moon each troll dreamed on. Terezi, Vriska and Gamzee now go to Prospit, and Nepeta and Aradia to Derse. Before, the first six signs went to Prospit and the last six to Derse, which was a guess.
  Sollux dreamed on both and stays on Prospit. Aradia has no dream self left in that panel; Derse is from 5465.
- **Balance unchanged:** same enemies, low gravity and floor size. Ring props that would have stood inside the cathedral doors are left out.
- **Checked in Studio (muted, solo):** both floors in play at 58 to 59 fps, both horizons, both dream rooms, the Derse gallery room; the cathedral and a tower are solid; the edge holds you in; all three pylons on Derse; dying on Derse
  and waking as the dream self; on to the Battlefield; switching floors while the city is half built; Vriska to Prospit, Nepeta and Aradia to Derse. No script errors.
- **Not checked:** two players, phones and slower computers (about 490,000 to 580,000 triangles drawn on this PC, of which the city is about 85,000), pylons on Prospit, the plain stones on a device without meshes, and Terezi's and Gamzee's new routes.

## Update, 22 December 2026 (later): Alternia and the Veil

- **Alternia:** all twelve trolls' home floors are drawn from their own panels in `client/Alternia.luau` (panels listed in its header): each troll's hive, sky, two moons, land and neighbours. Nepeta's is the inside of her cave.
  The server puts down plain solid shapes (`dressed` in `server/World`, tag `MoonPiece`) and each player's own game dresses them, the same way as Prospit and Derse. The windmills turn.
- **Colours:** Roblox's lighting changes colours a lot, so that file takes the panel's own colour and works out what to give Roblox (`Alternia.lit`, `Alternia.glowing`, from measured charts). It only holds for the hive and Veil `LOOK` in `Arena`; don't change that LOOK without measuring again.
- **The Veil** is a new floor, `veil` (`client/Veil.luau`): black sky, the belt of cratered meteors, the lab with its spirograph seal, cloning tanks and jars, the frog temple's meteor and the trolls' meteor. Low gravity, ordinary underlings.
- **How you get there:** it is the second floor on Kanaya's and Eridan's routes (the comic never shows their Lands; the trolls hid in the Veil, 4643), so those routes are now four floors. Sessions with no route can also draw it (`Content.between`). It is not a duel arena.
- **Moved or removed:** the hole in Karkat's hive and Terezi's chalk happened later, so they now show only on his Land. Taken off the hives because the panels don't have them: Tavros's ramps and banner, Sollux's old tower, Aradia's old mound, Nepeta's old cave mouth.
- **Balance:** damage, cooldowns and enemies on the hive floors are unchanged. Props no longer stand in front of a hive's door.
- **Checked in Studio (muted, solo):** all thirteen floors looked at next to their panels; every hive and the lab is solid; the landing is clear and a pylon can always be reached; the Veil at 59 fps; Kanaya's route to Prospit through all three pylons and the gate;
  Eridan's route to the Battlefield; the Veil in random sessions; low gravity; dying in the Veil and waking as the dream self; changing floors faster than they build; back to the lobby; Karkat's Land; three floors with meshes switched off. No script errors.
- **Not checked:** two players, phones and slower computers, the other nine troll Lands after this change, a boss or invader on these floors.

## Update, 22 December 2026 (later still): the Beta Kids' combat

First part of Phase 2 A. John, Rose, Dave and Jade each have their own light and heavy attacks, in both forms. The other 32 characters still use the shared attacks, and nobody's Q/E/R abilities changed.

- **Where it is:** the numbers and rules are data in `shared/Strikes.luau` (its header explains every field). `Combat.styled` on the server runs them for any character listed there; `FX`, `Kits` and `Poses` draw them.
  To give another character a style, add an entry to `Strikes` and its look to `Kits`.
- **Numbers (base damage, before upgrades):**
  - **John**, slow and wide, .45 s a swing: 15, 18, 30. Heavy is a slam he can bounce out of twice: 26, 26, 34. The next press counts from .12 to .7 s after he lands; the ring closing on the ground shows when.
  - **Dave**, quick, .22 s a cut: 6, 6, 9 (a thrust), 13 (a spin). The first three land again .2 s later for 2, 2, 3. Heavy cuts for 10, stops the foe, then hits for 18 after .45 s.
  - **Rose**, ranged, .34 s: two threads of 9 that stitch every foe in a 16 stud line, then 10 plus 5 for each stitch. Heavy is a beam for 28, 20 studs long.
  - **Jade**, rifle, .42 s: 16 a shot, up to a quarter more from 15 to 45 studs away; the sixth round folds space to the nearest foe for 24. Heavy is an aimed shot for 40 that goes through foes.
  - Most damage a second on one foe, on paper: about 64 John, 62 Dave, 53 Rose, 44 Jade. The shared attacks give about 72 up close; Jade had about 41.
- **Against players:** the same numbers x0.6 as before. Jade gets no aim help on a rival, and Dave holds a rival for only .3 s so they can dodge the second blow.
- **For everyone:** foes are now knocked and tipped in the direction of the blow, by its weight and their size. For the four kids, a press up to .25 s early is kept for the next attack.
- The character page says in a line or two how each of the four fights.
- **Checked in Studio (muted):** every light and heavy of all four, with damage and timing read from the server and the moves watched on video; the God Tier forms against a Black King standing still; John's lights from real mouse clicks on live foes; John flying and sitting;
  a 1 v 1 with two players for all four, including dodging Dave's second blow and stunning John out of a slam; the whole of `tests/two-players` part 1; Karkat and Jake keep their old numbers. No script errors.
- **Not checked:** John's three bounces from the real V key (they work when sent quickly by script), Dave, Rose and Jade from real mouse clicks, a boss that fights back, the character page for Rose, Dave and Jade, `tests/two-players` part 2, phones, controller, slower computers, sound by ear.

## Update, 22 December 2026 (last but one): the Alpha Kids' combat

Jane, Roxy, Dirk and Jake each have their own light and heavy attacks, in both forms, built the same way as the Beta Kids'. The other 28 characters still use the shared attacks, and nobody's Q/E/R abilities changed.

- **Where it is:** numbers in `shared/Strikes.luau` (its header has the comic pages), the new moves in `SPECIAL` in `server/Combat.luau`, the look in `client/KitsAlpha.luau`.
- **Numbers (base damage, before upgrades):**
  - **Jane**, long thrusts, .42 s: 13, 13, then a heave for 22 that heals her 1% of full health. A thrust does 5 more from 5 studs out, at the tip. Heavy throws the fork: 26 on the way out, 14 on the way back. She can't attack until it is back.
  - **Roxy**, laser, .36 s: 14 to everyone in a 48 stud line. Each shot that lands steals a piece of nothing, up to three. Heavy drops a cube for 20, plus 8 for each piece. Six shots, 1.4 s to reload, as before.
  - **Dirk**, one cut at a time, .48 s: 17, 17, 26. The first cut after 1.2 s of rest, or straight after a flash step, does 26. Heavy flash steps 18 studs through foes; they take 28 at .46 s.
  - **Jake**, two pistols, .24 s: 10 a shot, twelve shots, 1.2 s to reload. Anyone within 4 studs gets fists instead, even while he reloads: 12, 12, 22. Heavy leaps the way he is moving (back if he is standing) and fires six shots of 7.
  - Most damage a second on one foe, on paper: about 58 Dirk, 58 Jake, 46 Jane, 41 Roxy. Roxy and Jane hit everyone in the line.
- **Against players:** the same numbers x0.6. Jake gets no aim help on a rival. Roxy's cubes do find one she is facing, but land half a second later where the rival was, so they can step out.
- **Three older bugs fixed on the way, for everyone:**
  - Dodging (or being pushed) while flying moved nobody: the flight force held them still. It works now (`FX.impulse` in `Main.client`).
  - Bullets flew level, so a flying gunner shot over the head of anything small. A shot that would miss only because of height now tilts, up to about 10 studs, the same as other attacks reach. It never bends sideways, and shots on level ground are unchanged.
  - A menu click could be ignored if it came within .15 s of another request, such as a character preview loading; a conversation window was then left with dead buttons. `request` in `UI` now tries once more. (`tests/two-players` part 2 found this.)
- Aimed poses now replace the stance under them instead of adding to it; before, the guns pointed at the sky. This also straightens Jade's.
- Muzzle flashes and Roxy's laser are drawn .08 s after the press (`FX.RAISED`), once the barrel is up; at .05 s they started above her head. Seen on video for Roxy, Jake, Jade and Eridan.
- **Checked in Studio (muted):** every light and heavy of all four, sent by script and again with the real mouse and V key, with damage and timing read from the server and the moves watched on video; Jake's fists; Jane's healing; both forms; all four flying; Dirk sitting; about 9 seconds each against a live Black King, with the player kept from dying;
  all four character pages; a 1 v 1 with two players for all four (Dirk's late cut and Jane's fork can be dodged, Roxy's cubes can be walked out of, a stun stops the leap and the throw); both parts of `tests/two-players`; John, Rose, Dave and Jade still work, and Karkat, Terezi and Vriska keep their old numbers. No script errors.
- **Not checked:** Jake's fists in the middle of a reload (seen up close, and right after one), God Tier clicks by hand, phones, controller, slower computers, sound by ear, how they feel to play.
- **Note for the two-player tests:** Studio overwrites `%LOCALAPPDATA%\Roblox\server.rbxl`. The owner's own file there is from 25 May 2024 and was put back afterwards.

## Update, 22 December 2026 (night): the Alternian trolls' combat

All twelve Alternian trolls have their own light and heavy attacks, built the same way as the kids'. Twenty characters are done; the twelve Beforus trolls and the four Guardians still use the shared attacks. Nobody's Q/E/R abilities changed.

- **Where it is:** numbers in `shared/Strikes.luau` (its header has the comic pages and explains every new field), the new moves in `SPECIAL` and `land` in `server/Combat.luau`, the look in `client/KitsTrolls.luau` and `client/KitsTrolls2.luau`.
- **Numbers (base damage, before upgrades):**
  - **Karkat**, .34 s: 9, 9, 15. Each hit that lands makes him angrier, up to 5: 1.5 more damage and a little faster each time, gone after 2.5 s without a hit. Heavy spends it all: a spin for 20, plus 5 for each.
  - **Terezi**, .3 s: 10, 10, 20. Heavy waits .6 s: an attack in that time does nothing and is answered for 44 all round her. If none comes she cuts for 26.
  - **Vriska**, .34 s: throws a die for 5 + 2 x the number, every number once in eight throws. Heavy is a big one for 14 + 4 x the number, and 12 more on an 8.
  - **Kanaya**, .52 s: 10, 10, 14, and the chainsaw goes on for 8, 8 and 15. Heavy holds it in: 10, five bites of 4, then 12.
  - **Aradia**, .42 s: 12 at 15 studs, 12 sweeping, then 20 that drags them in. Heavy is 24, and a doomed copy strikes the same place twice more for 13.
  - **Tavros**, .44 s: 12, 12, 19, and 7 more if he is running at them. Heavy leaps up to about 20 studs onto a foe for 34.
  - **Sollux**, .4 s: a red and a blue beam of 8 each, one for each of two foes or both for one. Heavy lifts two foes and drops them for 26, or 34 each if there are two. Bosses and rivals are hit but not lifted.
  - **Nepeta**, .2 s: 6, 6, 6, 6, 13, and 4 more (6 on the last) from behind or on a stunned foe. Heavy pounces for 11, 5, 5, 7.
  - **Equius**, .62 s: 23, 23, 40. Whoever he knocks away hurts anyone they hit, for 10 or 18. Heavy draws a bow, breaks it, and throws half for 36.
  - **Gamzee**, .5 s: 14, 14, 18, and each sends a club up that falls for 7 after .9 s (three at most). Heavy bounces a club between foes, up to four hits of 17; a lone foe is hit twice.
  - **Eridan**, rifle, .42 s: 14, and 4 more for each shot in a row on the same foe, up to 26. Six shots, 1.4 s to reload. Heavy is a wand blast in front of him, 14 studs, for 26; it works while he reloads.
  - **Feferi**, .46 s: 15, 14 all round, then a wave for 24 that heals her side 2% when it lands. Heavy throws the trident for 22; it bursts .4 s later for 16.
- **Against players:** the same numbers x0.6. A dodge now also avoids what follows from a blow (Kanaya's and Nepeta's extra bites); before, it only avoided the first. Rivals are stunned by the trident for a tenth of a second only, so they can dodge the burst.
- **Fixed on the way:**
  - Jane's fork pointed at the sky when she thrust. So did the lance and Feferi's trident. A long weapon stands about 80 degrees up from the forearm, so shoulder + elbow should stay near 0.45 to hold it level.
  - The chat window lay over the top of the side menu and took the clicks meant for MAIN MENU, CHARACTERS and COMPANIONS. On computers it now sits at the bottom right (`Main.client`), and it steps aside while a window it would cover is open (`chatAside` in `UI`). Touch screens keep it where it was.
  - Built places used Roblox's old Lua chat, so the coloured chumhandles never showed in them. `build.ps1` and `default.project.json` now set the current TextChatService. The Team Create place has its own setting: check that `TextChatService.ChatVersion` says TextChatService there.
- **Checked in Studio (muted):** every light and heavy of all twelve on still imps, with damage and timing read from the server and the moves watched on video; all twelve against moving imps and a live Jack Noir; God Tier Aradia and Vriska; Nepeta from the real mouse and V key; God Tier Aradia and Vriska the same way, on the ground and in the air; all twelve character pages;
  a 1 v 1 with two players for all twelve, with dodges, stuns and Terezi's answer; both parts of `tests/two-players`. No script errors.
- **Seen once, not explained:** in one test run the server had taken over the player's body (`GetNetworkOwner()` was nil) and its position was briefly NaN on the client. Flying did nothing for the rest of that run, for John as well.
  The steps before it were BE NEPETA on the character page, a test teleport, then God Tier Aradia. Repeating those steps, thirteen costume changes and seven teleports never brought it back. If a player says flying or dodging stopped working, look here first.
- **Not checked:** the other nine from the real mouse and V key, chat on phones, phones in general, controller, slower computers, sound by ear, how they feel to play.

## Update, 22 December 2026 (last): the Beforus trolls' combat

All twelve Beforus trolls have their own light and heavy attacks, built the same way as the others'. 32 of the 36 characters are done; only the four Guardians still use the shared attacks. Nobody's Q/E/R abilities changed.

- **Where it is:** numbers in `shared/Strikes.luau` (its header has the comic pages and explains every new field), the new moves in `SPECIAL`, `land` and `styled` in `server/Combat.luau`, the look in `client/KitsAncestors.luau` and `client/KitsAncestors2.luau`.
- **Numbers (base damage, before upgrades; the time is between lights):**
  - **Mituna**, .42 s: 13, 13, 20, and sparks of 4 or 5 jump to foes nearby (or back into the same one). Heavy rides the board into the first foe in the way, up to 18 studs, for 36.
  - **Damara**, .38 s: 9, 9, 13 at 17 studs. Each leaves an ember, up to three on a foe, burning for 3 each every half second for 2 s. Heavy is 16, and all the burn that is left happens at once.
  - **Rufioh**, .36 s: 12, 12, then 21 as he flies 9 studs back. Heavy carries up to three foes along for 10 and drops them for 28.
  - **Kankri**, .58 s: 20, 20, 33, each a short stun. Heavy holds everyone within 10 studs for six of 5, then 18. Rivals can walk out.
  - **Meulin**, .31 s: 11, 11, 18. The third ties a foe to the nearest other for 5 s: 40% of what hurts one hurts both. Heavy throws the pair together for 34 each.
  - **Porrim**, .46 s: 17, 17, 26. Heavy dazes everyone within 10 studs for 26, and for 4 s her cuts do 5 more and heal her 1.5%.
  - **Latula**, .36 s: 12, 12, 20. Every full combo adds 2 damage to each blow, up to four times; being hit loses it. Heavy rides through them for 28, plus 3 a point.
  - **Aranea**, .4 s: 10, 10, 14 at 17 studs, opening 1, 1 and 2 faults. The 8th breaks them for 48. Heavy makes one foe hit the others for 36, and hurts it for half.
  - **Kurloz**, .48 s: 17, 17, 27, landing 8 or 9 studs ahead; the third pulls foes in. Heavy is one scream for 44 within 14 studs, after .55 s.
  - **Horuss**, .4 s: 14, 14, 23. Steam builds one step every .8 s, up to 5; punches use a little of it. Heavy is 20 at 10 studs, and each step adds 6 damage and 3 studs (50 at full steam).
  - **Cronus**, .42 s: 14, 14, 22, bolts that bend to a foe within 28 studs. Heavy is 22 at full health and up to 62 when he is badly hurt.
  - **Meenah**, .27 s: 9, 9, 9, 17, healing her .5% a hit (1% on the last). Heavy forks a foe for 14 and throws them behind her for 28 to everyone there. Bosses and rivals are hit but not thrown.
- **Against players:** the same numbers x0.6. Every heavy can be dodged, and a stun during the wind-up stops it.
- **Fixed on the way:** a step back of more than 5 studs slid the player about 19, because nothing stopped them; now they stop dead (`carry` in `client/FX.luau`).
- **Checked in Studio (muted):** every light and heavy of all twelve on still imps, with damage read from the server and the moves watched on video; all twelve against moving imps and a live Jack Noir; Horuss with and without steam, Cronus healthy and hurt, Latula losing her score;
  a 1 v 1 with two players for all twelve, with dodges, stuns and Terezi's answer; the standing two-player check, both parts; all twelve character pages; Meenah and Horuss from the real mouse and V key. No script errors.
- **Not checked:** the other ten from the real mouse and V key, phones, controller, slower computers, sound by ear, how they feel to play.

## Update, 22 December 2026 (the end of the day): the four Guardians' combat, and stuns that hold

Bro, Mom, Grandpa and Dad have their own light and heavy attacks, built the same way as the others'. All 36 characters are done. Nobody's Q/E/R abilities changed.

- **Where it is:** numbers in `shared/Strikes.luau` (its header has the comic pages and explains every new field), the moves in `server/Combat.luau`, the look in `client/KitsGuardians.luau`.
- **Numbers (base damage, before upgrades; the time is between lights):**
  - **Bro**, .3 s: 11, 11, 20. He flash steps to a foe within 14 studs and cuts from behind, from the side, then from the front. Heavy is 32; Lil Cal is left standing in his place and foes within 9 studs go for Cal for a second.
  - **Mom**, .42 s: 17 at 60 studs, and 10 more to a foe who is stunned or off their feet. Heavy is the mop, 18 and a .6 s stun; the floor stays wet for 4.5 s, and whoever steps on it slips for 5 and a .8 s stun, at most every 1.6 s.
  - **Grandpa**, .3 s: two shots of 20, then a second to reload. 6 more within 12 studs, 6 more to ogres and bigger. Heavy sets a trap (two at most, 12 s): 24 and a 1.3 s stun.
  - **Dad**, .4 s: 14, 14, 26. Heavy is a cake for 26 and a .4 s stun; for 4 s a foe covered in it hits for 40% less, and the third punch splatters it for 8 to everyone within 7 studs.
- **Against players:** the same numbers x0.6, stuns halved.
- **Fixed for everyone (it makes stuns stronger than they were):** a stunned enemy that was already walking glided on to where it was going: an imp stunned for 1.3 s went 20.7 studs. Now it stops within 2 and walks on when the stun ends. Being knocked back is unchanged. One place, the stun branch of the main loop in `server/Enemies.luau`.
- **Checked in Studio (muted):** every light and heavy of all four on still imps, with damage read from the server and the moves watched on video; all four against walking imps and a live Jack Noir; imps slipping on Mom's floor; a trap waiting for an imp and catching it; Dad's cake taking an enemy's damage to 60% and giving it back after 4 s; how far a stunned imp walks, before and after the fix;
  a 1 v 1 with two players for all four, with dodges, walking off the trap and the wet floor, stuns, the cake's weaker hits and Terezi's answer; the standing two-player check, both parts; all four character pages (Grandpa's line was reworded slightly afterwards); Bro from the real mouse and V key, with the camera following his steps smoothly. No script errors.
- **Not checked:** the stun fix measured on bosses, the limit of two traps, the other three from the real mouse and V key, phones, controller, slower computers, sound by ear, how they feel to play.
- **Worth knowing:** Dad's cake straight after his haymaker misses, because the haymaker throws foes out of range. Cake first, then the punches, is the way to play him.

## Update, 22 December 2026 (night): the two session bosses, and ability bursts back

The Black King and Jack Noir, the two a session ends with, had little to them: the King hit, called imps and dropped meteors, Jack hit and blinked. Now each has moves of his own and a turn partway through. Their health and their old attacks are unchanged; everything below is on top. (The comic pages are in the comments.)

- **Where it is:** numbers in `shared/Content.luau` (the comment over `blackking` explains every field), the moves in `server/Enemies.luau` ("the two a session ends with"), the look in `client/FX.luau`. A boss needs `floor` (the middle of the ground) in `Enemies.spawn`; `Runs` passes it. The admin panel's bosses are targets that don't fight back, as before; try these with `[` in a session.
- **The Black King:**
  - **The board**, every 13 s: all squares of one colour turn red, first the colour you stand on, 1.6 s later they jump: 31 to anyone on them. Then the other colour, with 1.25 s. A third time after half health. Be on the other colour, or well off the ground. A stun doesn't stop it.
  - **The Reckoning**, from half health: a page of the comic, nobody can be hurt for 2.5 s, then the meteors he always had, every 7 s.
  - **His own meteors hurt him.** Lead one to land within 9 studs of him: 3% of his health and dazed for 2.5 s, which also stops the board.
- **Jack Noir:**
  - **Three passes on the wing**, every 9 s: a red lane for .6 s, then he flies down it: 20 each. A stun stops it.
  - **The Red Miles**, from 60% health, every 15 s: he holds up the ring for 1.2 s (a stun stops it, and he tries again 6 s later), then five red branches crawl after the nearest player for 3 s, fork, stay 1.2 s and wither. 13 a touch, at most every .8 s. Jump them or run. He stands still meanwhile, so it is the time to hit him.
  - He does all this as an invader too.
- **Fixed, an old mistake of ours:** since Matchsticks went in, his fire had replaced the burst that area abilities, Second Dawn, the pylons and ultimates share (two functions called `H.burst`). They have shown only a puff of dust since. His is `H.outburst` now and theirs is back.
- **Checked in Studio (muted):** the bursts of John's and Karkat's first abilities (the others share the same function);
  a real session from the gate to the end: the page, the meteors, the board with imps about, and winning while a board was up; the board standing still (hit once a colour) and stepping off and back (no hits); a meteor on the King (he lost 5% with the meteor's own damage, and was dazed); Jack's passes; the Miles standing still, running away (no hits), walking through a branch (hit 3 of 3) and jumping it (clear 4 of 4); a stun stopping the ring; each boss removed mid-move, with nothing left on the floor;
  Jack as an invader on Derse, passes and Miles, the Miles lying right on its floor;
  two players, both parts: the board hits only the one on that colour, then the other; neither can be hurt while the fight turns; the win counts for both. No script errors. The board and turn checks are in `tests/two-players/part1.luau` from now on.
- **Not checked:** three or four players, phones, controller, slower computers, sound by ear, and how hard they feel to a real player: the numbers may want tuning.
- **Still plain:** the Midnight Crew, Bro, Lil Cal and Snowman. They are next, then PvBots.

## Update, 22 December 2026 (late night): the Midnight Crew's fights

Spades Slick, Clubs Deuce, Hearts Boxcars and Diamonds Droog each have one trick of their own, out of the intermission, on top of the attacks they had. Their health, old attacks and blinks are unchanged. They still turn up only as rare invaders on the trolls' floors.

- **Where it is:** numbers in `shared/Content.luau` (the comment over `spades` explains every field and gives the comic pages), the moves in `server/Enemies.luau` ("the Midnight Crew"), the look in `client/FX.luau`, three new poses in `crewPose` in `client/Underlings.luau`. Damage below is before the invader's own scaling.
- **Spades Slick**, every 9 s: "WAIT FOR IT...", once, twice or three times, .75 s each, keeping close to you. Then "HATE TO CUT AND RUN!" and .45 s later one slice for 31 to everyone within 14 studs. Dodge on the line, or be out of the circle. A stun before it lands makes him lose his place. He stands still for 1.1 s afterwards.
- **Clubs Deuce**, every 9 s: three bombs, shared out among the players, 17 each within 8 studs, going off .4 s apart and 1.7 s after each is thrown. The fourth is under his own hat: he runs at you looking for it, and 2.4 s later it goes off for 24 to everyone within 11 studs, takes 6% of his health and leaves him dazed for 2.5 s. Stun him and he can't follow you, but it still goes off.
- **Hearts Boxcars**, every 10 s: three blows of the axe, each sending two rings along the floor .18 s apart, 42 studs out, 21 a blow. One jump clears both. A stun during a swing stops it and the ones after it.
- **Diamonds Droog**, every 10 s: bullet holes come up in the floor within 24 studs of you, all but up to three clean places in green. 1.8 s later he shoots at the holes for 1.3 s: 12 a hit, at most every .45 s. Stand on a clean place or leave the circle. A stun stops it.
- **Worth knowing, for anything that travels along the floor:** the server is ahead of what a player sees, so a jump timed by eye was counted as a hit. The rings are judged by where the player sees them (`SEEN` in `server/Enemies.luau`, plus their ping). Jumps made with the ring 4.5 to 10 studs away cleared all three blows; at 3 studs one of three was hit.
- **Checked in Studio (muted):** each trick standing still (it hits), and got out of: dodging Slick's slice, running from Deuce, jumping the rings, walking to a clean place; a stun during each; each of them removed mid-move, with nothing left on the floor; all four watched on video; Slick as a real invader on Karkat's floor;
  two players, both parts, with three new checks in `tests/two-players/part1.luau`: Deuce throws at both, a clean place saves the one standing in it and not the other, Slick's slice reaches both. No script errors.
- **Not checked:** the other three as real invaders on a troll floor, three or four players, a slow connection, phones, controller, slower computers, sound by ear, and how hard they feel to a real player.
- **Still plain:** Bro, Lil Cal and Snowman. They are next, then PvBots.

## Update, 22 December 2026 (night): Bro, Lil Cal and Snowman's fights

Each has moves of their own now, on top of the attacks they had. Their health is unchanged. That was the last of the plain bosses.

- **Where it is:** numbers in `shared/Content.luau` (`cuts`, `haunt`, `lash`, `rack`), the moves in `server/Enemies.luau` ("Bro, Lil Cal and Snowman"), the look in `client/FX.luau`, Cal's limp pose in `client/Underlings.luau`. Damage below is before an invader's own scaling.
- **Bro**, every 9 s: he flash-steps through you along five lines, then stands with his back to you and sees to his shades for .8 s. Then all five lines cut at once for 29. Walk off them, dodge, or stun him first and none of it happens. He stands still for 1.8 s afterwards. Lil Cal sits where Bro was standing.
- **Lil Cal**, every 9 s: he goes limp, then he is behind you. Turn to face him, or hit him, and he is only a puppet: dazed for 2.5 s and down 5% health. Otherwise he hits everyone within 9 studs for 27. Three goes, each shorter. With more than one player he takes turns.
- **Snowman**: three cracks of the whip along a marked lane, 18 each (step aside). Under 75% health she also breaks: seven numbered balls roll about the table for 6 s and come back off its rails, 16 a touch. Jump them or keep clear. `Content.roll` works out where a ball is for both the server and the players' screens.
- `Story.luau` now tells Snowman the size of her table (`e.table`), so the balls keep to it.

### Checked in Studio (muted test copy)
- Alone, standing still: every move hits. Walking off Bro's lines, facing Cal, running from Cal, and stepping aside within .3 s of each whip lane: no hits.
- A stun stops Bro. Removing any of the three in the middle of a move leaves nothing behind.
- Snowman in her own fight on the table: the balls keep inside the rails, and they go away when she gives in.
- Lil Cal as a real invader and Bro put on Dave's roof in a real session. No script errors.
- Two players, both parts of `tests/two-players`: all passed. Part 1 has two new checks (Bro's lines go through both; Cal turns up behind each).

### NOT checked
- Bro turning up by himself as the guardian event (he was put there by a test command). Jumping the balls by hand: a script that jumped at each one was still touched once in six seconds.
- 3 or 4 players, phones, a controller, the sounds by ear, how hard the fights feel.
- **Next:** PvBots (Phase 2 B), beginning in Dirk's room.

## Update, 22 December 2026 (late night): PvBots, starting in Dirk's room

A mode of its own at the gates: rooms without an end, for 1 to 4. It runs on the session code (`run.bots` in `server/Runs`), with the same floors, objectives, events, boons, enemies and invasions. This replaces the older "not a new mode" brief: the master plan asks for a dedicated mode.

- **Where it is:** the rules in `shared/Bots.luau` (pools, bosses, rivals, difficulty, pay; it checks itself on load), the room in `server/DirkRoom.luau`, what moves in it in `client/Arena.luau` (`BUILD.dirkroom`).
- **How a run goes:** Squarewave starts a rap-off in Dirk's room (page 6440). Then rooms from one pool at a time: homes first, then hives, Lands, troll Lands or the moons and the Veil, never the same pool twice running. Every fifth room is a boss. After each boss you are back in Dirk's room: full health, one dream self back.
- **Who turns up:** bosses belong to pools (the Crew and the Felt to the trolls' places, the Condesce to Roxy's, and so on). Half of the boss rooms pick a rival of somebody in the party: Bro for Dave, Sawtooth for Dirk, Jack Noir for the other beta kids, the Condesce for the other alpha kids, the Crew for the trolls. Your own home comes up four times as often.
- **In the room:** the red sendificator sells one boon per visit (250 grist, `BOON_COST`). The computer logs you off with your results. Lil Cal is the secret: fist bump him (413 grist the first time) and he follows you into the next fight.
- **Harder:** health, damage, Primes and pay go up with the room (`Bots.level`, `Bots.pay`). Every boss is measured against the room, not its own health in `Content`: 500 for Squarewave, about 1,900 at room 5, 7,000 at room 20, 25,000 at room 50, alone. Damage stops rising at three times.
- **Kept:** the furthest room cleared (`profile.Bots.best`; old saves start at 0), a new goal for it (rooms 5, 10, 20, 30), floors cleared. It does not count as a won session.
- The host's mode menu has nine cards now, five over four.

### Checked in Studio (muted test copy)
- Alone, from the gate menu: the rap-off, the gate, rooms 2 to 4 finished by their own objectives (pylons twice, a harvest; the underlings were killed by a test command), the boss, the rest, the sendificator (too poor, bought, a second try refused), Lil Cal's fist bump and him turning up 8 s into the next room, falling three times and the results, logging off with the E key and its results.
- Eleven boss rooms in a row up to room 55 (Sawtooth, Droog, Bro, Quarters, the Black King, Crowbar, the Condesce, Slick): each arrived, no script errors, about 60 frames a second. Skipping and killing were done with test commands.
- Found and fixed: the rest's gate was open while everyone was still standing on it, so the rest was skipped.
- Two players, both parts of `tests/two-players`: all passed. Part 2 has ten new checks for PvBots. Part 1 plays an ordinary session, which now starts through the same code.

### NOT checked
- A whole run played by hand, so how hard it feels, how fast it gets hard, and whether the pay is right are all open.
- 3 or 4 players, phones, a controller, the sound by ear. Saving the best room (Studio doesn't save).
- **Next:** PvP (Phase 2 C).

## Update, 22 December 2026 (late night, second): PvP, Phase 2 C

The four strife modes were there already (1 v 1, 2 v 2, free for all for 3 and 4). This makes them fair, gives them places of their own, and helps people find each other. Sessions and PvBots play exactly as before: every change to damage only counts between players.

- **Where it is:** the rules in `shared/Duels.luau` (balance, places, clock, teams, pay; it checks itself on load), the matches in `server/Pvp.luau`, the bar across the top in `client/Duel.luau`, the mesa in `server/Mesa.luau`. The roof moved out of `server/Training` into `server/Rooftop.luau`, which both use.
- **Balance, measured:** `tests/pvp-damage.luau` has everyone hit a rival with the game's own `Combat`, all at once, in 11 seconds (four runs in a row agree). Before: plain attacks did 21 to 46 a second, and ultimates did anything from 0 to 756 to a player with 250 health (Mom 756, Mituna 540, Dave 492, Dirk 480, Latula 416). After: 26 to 37 a second, ultimates that hurt 36 to 108, other abilities 60 at most.
  - `Duels.even` nudges 15 characters' plain attacks. `Duels.fair` limits each ability (45, ultimates 60 to 100, on paper), damage buffs and marks (1.4), and heals (15%, ultimates 30%).
  - Vriska's dice roll 3 to 6 against a rival instead of 1 to 8: the same on average, but no single roll ends the fight.
  - A stun lasts 0.6 s at most, and another can't take for 1.2 s after it.
  - Three things did nothing to a rival and now do: luck (up to 1.4 times the damage), mind control and shrinking (the rival's blows are 30% weaker for up to 4 s).
  - Flyers stay within reach (11 studs up) and slower in a strife.
- **Places:** the Beat Mesa (pages 5528 and 5529: the record turns and carries you, more the further out you are), the Striders' rooftop, Dirk's room (duels only; its shop, computer and Lil Cal are switched off), the Battlefield. Lands turn up now and then with 3 or 4 people. Cover is laid out the same on both sides, and it is never the same place twice running.
- **Clock:** 2:00, 2:30 or 3:00 by how many are fighting. Then sudden death: everyone loses health, faster and faster.
- **Finding each other:** KEEP LOOKING WHILE I WALK on the gate's window. When enough people want the same mode, on different gates or on none, they are brought to one gate. In 2 v 2 the most practised is paired with the least.
- **Pay:** a win is 150 (200 for three, 240 for four), 25 for each knockout, 10% more for each win in a row up to 50%. A loss is 40, more for outlasting others in a free for all. Walking out pays nothing and counts as a loss; winning without a real fight pays a quarter.
- **Record:** in `profile.Stats` (`pvp`, `pvpwins`, `pvpkos`, `pvpstreak`, `pvpbest`, `won_duel` and so on), on the results page and as two new tiles on the profile. Old saves start at 0. The results page has REMATCH, which needs everyone.

### Checked in Studio (muted test copy)
- Two real players, new part 3 of `tests/two-players`: finding each other, the match, the stun rule, weakening and luck, sudden death, pay, the record, a rematch somewhere else, walking out. All passed. Parts 1 and 2 passed as well.
- 2 v 2 and both free-for-alls from start to finish, with stand-ins for the other players: sides, no hurting your partner, places, the end.
- Found and fixed: somebody looking for a strife was matched with themself; a match decided by the clock was paid as if nobody had fought.

### NOT checked
- A real fight between two people: whether it feels fair, whether fights are long enough, and the pay. The balance numbers are for someone who stands still.
- 2 v 2 and free for all with 3 or 4 real players (this PC hasn't the memory to open them), phones, a controller, the sound by ear, God Tier flight in a strife.
- Two friends could still take turns losing for grist. Finding players on other servers needs the place published.
- **Next:** the lobby and social places (Phase 2 D).

## Update, 22 December 2026 (night): the lobby and social places, Phase 2 D (newest: overrides the sections above)

`server/Hangout` builds five places and runs them, `client/Hangout` does their sound, light and the piano window, `shared/Hangout` has the numbers both need. Everything else in the lobby stayed as it was.

- **Dad's study** (panel act-1/00071), an island at (-14, 6, 107) south of the lounge, reached by checkerboard steps through a new gap in the south rail (x -18 to -10).
  - **John's magic chest** (page 1905) opens the profile window on its INVENTORY tab.
  - **The piano** (page 1977): a window with 20 keys. Everybody near hears you. The sheet music is our own theme (`X.THEME`, the one `client/Audio` plays).
  - **Dad's safe:** playing the sheet music right opens it for 25 seconds. Looking inside pays each player once: 413 grist and the emote ENCORE (`Secrets.safe`). The only hint is a small red note on the door and what the safe says when you try the dial.
- **The horn pile** (pages 3915, 3916, 4594) at (-57, 0, 18): it honks when you walk into it. "Lie down" is a way into the Dream Bubbles without a gate or a party.
- **Dave's turntables** play one of three APM records (`X.RECORDS`, IDs in the code), or nothing. The server only says which record and since when, so everybody hears it in time. The dance floor in front moves with the record's loudness, never more than about twice a second because of flashing lights.
- **The Echeladder** (pages 2305, 2781, 3791) at (61.5, 0, -27): 50 rungs, with the comic's own names for the ones it names. It lights up to your own rung and hangs everybody's name at theirs. Climb the pale bar on its left. On top is a ceramic porkhollow (125 grist, once: `Secrets.porkhollow`). There is a railing, because holding W used to walk you off the back.
- **A window made outside `UI`** should use `UI.adopt(name, frame)` once and `UI.present(frame)` to open. Then it closes with the others, attacks are off while it is open, and Roblox's chat moves out of its way. The chat had been swallowing clicks on the right half of the keyboard.

**Checked in Studio, muted.**
- Alone: every prompt; the tune played with the mouse; the safe and the pig paying once; ENCORE; the climb to the top in about 5 seconds; three records and off; waking up in the Dream Bubbles; no script errors.
- Two players: `tests/two-players/part4.luau` is new and passes (24 checks: the other player hears notes and honks, a flood of notes is cut off, each is paid once, the record is within 0.06 s of the server's clock for both, tags move). Parts 1 to 3 were run again after it and pass in full.
- Speed on this PC, with the record playing: about 60 frames a second everywhere, the same as without the new places. They are 480 parts of the lobby's 6,681, and add about 30 draws to the view from the spawn. The study itself is the dearest view (388 draws, from its drawn outlines).

**Not checked:** a phone or a controller, more than two players, how the records and the piano sound (every test is muted), and saving the new secrets in a published place.

**Our own guesses, for the owner to change:** the colours of rungs 2 to 9, 15 and 16 (the comic doesn't show them), the three records, and what the safe and the pig pay. One canon rung name, on John's ladder, is left out because Roblox would object to it.

**Next:** Phase 3 (character research and unlock progression), when the owner says so.

## 23 December 2026: character files, Phase 3 (newest: overrides the sections above)

**Phase 3 of `PLAN.md` is built: files on all 36 characters and on the 30 others in the Trophy Hall.** The code is `shared/Research` (the 36), `shared/FoeFiles` (the 30), `shared/Keepsakes` (the objects you find), `server/Research` and `client/Files` (the FILES window, the slip under the objective, the echoes).

The main menu's Character Database already shows anyone you don't own as a corrupted file. Research is what repairs it. Every character has a **file** of eight pieces (`shared/Research`), kept in `profile.Files[id]`, and one file can be **tracked** (`profile.Track`): the next session goes to that character's floors.

| Piece | Worth | How |
|---|---|---|
| place | 10 | clear their home floor (old saves count, from `Clears`) |
| item | 15 | find a thing of theirs on that floor |
| echo | 15 | their echo stands there, as the database's black outline; fight beside it until it settles |
| page | 10 | a page about them on their second floor (Beforus trolls: in the Dream Bubbles) |
| talk | 15 | after the item, pester them from the file and give the answer that shows you were paying attention |
| trial | 10 | a feat in their spirit, as anyone |
| play | 10 | clear 3 floors as them |
| master | 15 | a harder feat as them |

- Homes: kids and trolls have their routes. Guardians are at their kid's house (Bro at Dave's, Mom at Rose's, Dad at John's, Grandpa at Jade's). Beforus trolls are in the session's Dream Bubble floor.
- To buy: alpha kids 45%; trolls 50% and their echo; Beforus trolls 60% and the talk; guardians 75% and the feat they already had; God Tier 75% as well as the rung. Nobody loses what they own. The beta kids stay free.
- Milestones at 25, 50, 75 and 100%: grist, a page of the dossier each, a secret message at 75, and a title and a gold plinth in the Trophy Hall at 100.

**The 30 others** (window tab EVERYBODY ELSE). Meetings and wins are read from what saves already keep, so nobody starts over; `profile.Foes[id]` holds only the clean win, the feat and what was paid.

| Who | Pieces |
|---|---|
| Underlings, bosses, the Felt, the Striders' company | met 10, beaten 25, beaten often 20 (3 times; imps 25, other underlings 10), hardly a scratch 25, a feat that fits them 20 |
| The Midnight Crew | met 10, their card 20, beaten 20, Slick's job 15, hardly a scratch 20, the feat 15 |
| Snowman | met 30, the hidden memory in the Dream Bubbles 30, her game finished either way 40 |

- **Hardly a scratch:** the health you may lose from the moment it turned up until it falls (`lose`; none for underlings, 30 to 80 for the rest).
- **Feats** are judged on the server when it falls: as certain characters, fast, close, far, low on health or off the ground. For the last four, only whoever landed the blow gets it. You have to be within 90 studs for either.
- **Following** a foe's file (`profile.Track = "foe_<id>"`) sends the next session to floors they belong on, and they turn up. Those who need a finished session first still do. Underlings, the Black King and Snowman can't be sent for: the first two turn up anyway, and she has her own story.
- **Pay:** 150 grist at 50%, 400 at 100% with a title, a last page (also in the Trophy Hall's Read) and a gold plate there.

**Checked in Studio, muted.**
- Alone: the window from all four ways in; right and wrong answers; locks for every group; three followed files; echoes, objects (one with the real E key) and pages; a whole session to the Black King's defeat; every floor furnished 40 times over (slowest 2.6 ms). For foes: every kind of feat both when it should and shouldn't count, a hurt breaking a clean win, Eggs and Biscuits sharing a win, ten ogres, the crew's cards and job, Slick coming when followed, titles, the gold plate. No script errors.
- Two players: `tests/two-players/part5.luau` is new and passes (31 checks).
- After it, two-player parts 1 to 4 were run again and pass in full, and the damage check between players has no errors: everybody still lands 26 to 37 a second.

**Not checked:** phones, controllers, more than two players, sound, and saving in a published place. Not played by hand: the feats that count ultimates, falls and seconds (same code as the others), and picking up the hidden memory for Snowman's file.

**Our own guesses, for the owner to change:** the shares, the locks, the grist, every title, and which feat goes with whom. The lines on the pages are written for this game, not the comic's words.

**Next:** Phase 4 (the Ancestor Archive), when the owner says so.

## 23 December 2026, later: the Ancestor Archive, Phase 4 (DONE)

Backup from before it: `backups/src-2026-12-23-before-archive`.

**Who:** the seven the plan names: Mindfang, Dualscar, the Grand Highblood, Darkleer, Redglare, the Summoner, the Condesce (she already has a body, `client/Condesce`).
The Signless, the Disciple, the Dolorosa, the Psiioniic and the Handmaid are only in the documents for now.

**Sources:** Doc Scratch's fairy tale 05953-05971, Mindfang's journal 05406-05419, 05642-05659, Aranea's summary 06902-06905. Sheets: `references/ancestors/journal.png` and `tale.png`.
The comic draws all of them as black figures with only their colours, sign and horns showing. Leave out what isn't fit for Roblox (slavery, the hanging, gore) and write our own words.

**What each one gets:** a way of being discovered (all different, some hard), an archive profile (third tab of FILES), four documents found by doing different things,
an encounter in a place of its own (you step into the page from the archive, and others in the hall may follow you in), a goal inside that fight, a picture, and one heirloom nobody else gives.
**Where:** a new room behind the reading room in the Trophy Hall, where Doc Scratch is, since he is the one who tells the tale.
**Files:** `shared/Ancestors` (data and rules), `server/Archive` (finding, paying, encounters), `server/AncestorFights` (their moves), `client/Archive` (room, tab, pictures), `client/AncestorFX`, and the bodies, two at a time.

**How it works now**

| Ancestor | Found by | Page (second document) | Goal in the fight | Heirloom |
|---|---|---|---|---|
| Mindfang | her journal in Vriska's hive | Eridan's hive | none of her dice hurt you | critical hits |
| Dualscar | three foes in a row from far off, on Eridan's floor | Vriska's hive | the last blow from arm's reach | damage, hits that leap |
| Redglare | evidence at Terezi's, then the court in the lobby | Gamzee's hive | within 100 seconds | speed, recharge |
| Darkleer | the crypt with the arrow, on Equius's floor (the other three aren't empty) | Nepeta's hive | don't strike when he can't loose the last arrow | health, armour |
| Grand Highblood | eight honks at the horn pile, once Dualscar's page is closed | Equius's hive | not fooled by the voodoos | damage for health |
| Summoner | five foes from the air on Tavros's floor with a companion, once all Mindfang left is read | Terezi's hive | the last blow off the ground | speed, a critical after a dodge |
| Condesce | clear Feferi's floor, having beaten her and closed three pages | a Dream Bubble | the beams never touch you | health, healing |

- **A file** is worth 100: discovered 10, their page 15, the research 15, the fight 30, the goal 20, won as one of their descendants 10. It pays 250 grist at 50% and 1000 in all by 100%, with a title and the heirloom. One heirloom is carried at a time and is in force from the start of every session.
- **The archive** is a room inside the book in the reading room of the Trophy Hall (FILES > ANCESTORS has a button there too). Whoever opens a page can be followed until the fight starts (their talk, or 27 seconds). Their health grows with the players. Falling puts you back in the archive while the others go on. A guest who hasn't discovered that ancestor gets the fight, not the file. LEAVE THE PAGE is in the side menu.
- **Bodies:** `client/Forebears` (bench and motion), `ForebearsA` (Mindfang, Dualscar), `B` (Redglare, Darkleer), `C` (Highblood, Summoner). They're built only when somebody first needs one, about 2 seconds each.
- **Everything is decided on the server.** Clients can ask for: the archive, following a file, a title, an heirloom. All four are checked against the save.

**Checked in Studio, muted.**
- Alone: all seven pages, every move in them, the talk, all six new bodies beside their panels and in a 24-pose sheet. Six fights to their end (not the Condesce's); both endings of Darkleer's; the gaze hurting when you look and not when you look away; dying in a page; the file window; the book.
- Alone, with plain clicks, an unimproved John would need roughly 45 to 90 seconds a fight. That is reckoned from a short burst, not from a whole fight.
- Two players: `tests/two-players/part6.luau` is new. It covers all seven discoveries, sharing a page, falling, leaving and the rewards. It passes (49 checks).
- After it, parts 1 to 5 were run again and pass in full (45, 26, 29, 24 and 31 checks), and the damage check between players has no errors.
- In part 6 one session is told it stands on each ancestor's floor in turn; only Vriska's hive was reached the real way, by following the file. The five kills from the air and the Condesce's call were handed to the archive directly, not fought.

**Not checked:** phones, controllers, more than two players, sound by ear, saving in a published place, and any whole fight played by hand against their real attacks.

**Our own guesses, for the owner to change:** all numbers, titles, heirlooms, goals and rumours. The words are written for this game, not the comic's.

**Next:** Phase 5, God Tier progression.

## 24 December 2026: God Tier progression, Phase 5 (DONE)

The design first; what was built, and what was and wasn't checked, is at the end of this section. Backup from before it: `backups/src-2026-12-24-before-godtier`. The owner is asleep and said to keep going.

**Kept:** the ten who rise in the comic and nobody else; outfits, not models (the owner's rule: God Tier is an outfit swap and the avatar system isn't to be changed); their three God Tier abilities and the numbers; whoever already owns a God Tier keeps it.

**1. Nobody buys it any more.** The grist price goes. An ascent has five steps, each checked and saved on the server (`profile.Ascent[id]`):
file at 75% (as before) · the rung (as before) · a deed of their aspect, done as them in sessions · finding where they rise · the trial.
- *Where they rise* is the comic's: John on his quest bed in the Land of Wind and Shade (4980), Vriska in the Land of Maps and Treasure, Rose, Dave, Aradia, Roxy and Dirk in the crypt of Derse's moon (5465, 9403, 7517), Jade, Jane and Jake in the crypt of Prospit's. It stands on that floor once the first three steps are done, and following them (FILES) leads there.
- *The trial* is started on the lobby's Quest Bed. You wake up in a place of your own, in God Tier, and have to earn it. Losing costs nothing.

**2. Ten trials, all different** (`server/Ascents`, drawn by `client/Ascents`, their numbers in `shared/Ascents`):
John: fly the storm's rings. Rose: see the one path that will be safe, then take it. Dave: three gears held at once by you and your own past selves. Jade: shrink the planets and carry them home. Jane: keep the garden alive. Roxy: steal what isn't there, unseen by the searchlights. Dirk: cut the one splinter with a heart in it. Jake: stand your ground and believe. Aradia: keep Jack Noir frozen, on the beat. Vriska: stop eight dice on the 8.

**3. Different in a fight:** a God Tier who falls gets up again once per session, because the death was neither heroic nor just (5530, 5751); and each of the ten has a trait of their own in God Tier. Not between players.
**4. Seen:** an ascension, a way of flying and a victory pose each. **5. Told:** a God Tier entry in their file.

**Where it is in the code**
- `shared/Ascents`: the five steps, each one's deed, place, trial, trait and entry, and the numbers both sides work a trial out from.
- `server/Ascents`: counts the deeds, puts the bed on its floor (only for somebody who has done the first three steps), runs the ten trials. A trial is judged on the server.
- `client/Ascents`: draws the trials and the slip across the top.
- `server/GodTier`: the ten traits and getting up once per session. `Combat` calls `gift`, `beaten`, `dodged` and `rise`; nothing happens outside a session or in a strife.
- `client/GodTiers`: each one's awakening, way of flying, victory pose, and the effects of the traits.
- `profile.Ascent[id] = { deed, bed, tries }`. Rising itself is still `Owned[id .. "_GT"]`, so whoever had a God Tier keeps it. Nothing is reset.
- Test: `Request "dev" "asc" { id, piece = "file|rung|deed|bed|all|forget" }`; `TestHook "asc"` tells the state of a trial and `TestHook "trait"` measures every trait (in a session, after `grantEverything`).

**Jane, Dirk and Jake keep plain colours in God Tier.** The catalog has no outfit for them, and the owner has turned down modelled hoods, capes and signs twice (see 20 December). So `PLAN.md`'s "separate God Tier models" is met by outfits, flight, poses and effects, not by new models.

**Checked in Studio (muted)**
- Alone: each of the five steps refused in turn with the right words; buying a God Tier refused; all ten trials won by a script playing them (never yet by a person); Jake's and Aradia's seen lost; John's bed found on his floor and remembered; all twelve trait checks; getting up once and not twice; the ascent in a file; the ten awakenings, flights and victory poses looked at; the damage check of all 36, unchanged.
- Two players, part 7 (new): two trials at once in separate places, one rises and the other doesn't, the bed is only for who needs it, deeds count for whoever did them, Jane mends her partner, a strife has no traits.
- A bug that test found, now fixed: leaving a trial by the session gate kept the God Tier body without having earned it.
- After Phase 5 the older two-player parts were run again: 1 (45 checks), 2 (26), 3 (29), 4 (24), 5 (31), 6 (49), all passing.

**Not checked:** a person playing the trials (they may be too hard or too easy), Jade's awakening since its extra cubes were taken out, the victory poses on the real results screen, phones, controllers, sound by ear, saving in the published place.

## 24 December 2026: trinkets, captchalogue and collections, Phase 6 (DONE)

The design first; what was built, and what was and wasn't checked, is at the end. The owner is asleep and said to keep going. Backup from before it: `backups/src-2026-12-24-before-cards`.

**One system, three uses.** Everything collected is a captchalogue card (`shared/Cards`). The album shows them, alchemy combines them, and some of them are trinkets.

- **Most cards aren't saved twice.** People, creatures, weapons, keepsakes, heirlooms, God Tiers and rare discoveries are read from what the save already knows (files, `Anc`, `Discoveries`, `Memories`, `Secrets`, `Lore`), so nobody starts from nothing. Only objects that are picked up or made are new: `profile.Cards[id] = true`.
- **Objects** are the comic's own ingredients (a pogo ride, a PDA, a wizard statue). One lies on a session floor when somebody there still lacks one from that place, like the pieces of a file.
- **Alchemy** follows the comic's rules: two or three cards, `&&` or `||`, and grist. The recipes are the ones the characters really make: 2953 to 2961 (John), 3703 to 3712 (Rose), 3721 to 3741 (Dave), 5047 to 5068 (Jade). Left out: real brands and people, alcohol, and the one with a swear for a name.
- **Codes:** every card has an eight-character code on its back. A made thing's code really is the AND or the OR of its ingredients' codes, as in the comic (2953). Typing in the code of a found object makes a copy for grist (2425, 2547: the kids send each other codes).
- **Trinkets:** two slots, each about as strong as one Common boon, carried in from the start of a session the way an heirloom is (`Progress.boons`, `Data.boons`). Some do more for the character they belong to. Never in a strife. They come from alchemy, finished files and rare discoveries. Never for Robux, never by chance.
- **Weapons** that are made are a look for whoever fights with that kind (Pogo Hammer for John, Thorns of Oglogoth for Rose). No change to damage.
- **Album:** a page per kind, silhouettes for what is missing with where to look, and pay for half a page and a whole one.
- The server decides everything: what is found, what a combination makes, what it costs, what is worn.

**Where it is in the code**
- `shared/Cards`: every card (244 on seven pages: people, creatures, weapons, keepsakes, objects, alchemy, rarities), rarities, codes and how two codes join, recipes, prices, trinkets and what a page pays. It checks itself when it loads (every recipe gives one result, every code is different).
- `shared/Things`: the models of the found and made objects, in blocks, after the comic's own icons (2953 to 2961, 3703 to 3741, 5046 to 5068). Eight new weapon looks are in `shared/Builders`.
- `server/Cards`: lays up to two objects on a floor for whoever lacks them, runs the alchemiter (`Request "alchemize"`, `"code"`), `"wear"`, `"wield"` and `"page"`, and puts worn trinkets among the boons when a session starts (`Research.tell("arm")` in `Runs`).
- `client/Album`: the window (ALBUM in the side menu, or the Holopad in the lobby), the trinket page, the alchemiter, the card that slides in when you get a new one, and the hologram over the Holopad.
- The Holopad (3465 to 3468) stands beside the Alchemiter: `World.buildLobby`.
- A save keeps `Cards`, `Trinkets`, `Looks` and `CardPay`. Old saves get them empty; nothing is reset.
- Test: `TestHook "cards"` (nothing: what I have; an id: gives it; `"wipe"`; `"wanted"`: what this floor would lay) and `"grist"`.

**A bug this found, now fixed:** Roblox's own player list lay over the top right corner, on top of the goals slip and the boon cards, and took the clicks meant for whatever button was under it. It doesn't show in Studio-MCP pictures. It is switched off in `Main.client`; the Esc menu still lists everybody.

**Prices:** objects are free to find. Making something costs 150 to 5000 grist by rarity, copying one from its code costs double. All pages together pay about 16,000 grist, once.

**The outfits that can be made** (Wise Guy Slime Suit, Four Aces Suited, the dresses) are cards only for now. Phase 8 (skins) is where they can be put on.

**Checked in Studio (muted)**
- Alone: all 67 objects and 8 weapons looked at; every page of the album; a Pogo Hammer made by mouse at the alchemiter; Fear No Anvil by its code; the hammer in John's hand; the new-card slip; objects lying on a floor; the damage check of all 36 (no errors).
- Two players, part 8 (new, 34 checks): paying once, codes shared between players, junk refused, pages paid once, a made weapon seen by the other player, one trinket to a place and two at the most, trinkets counting in a session and gone after it, never in a strife, an object staying until both have it.

**Not checked:** the trinkets' strength over a whole session by a person, the hologram since it stopped glowing, phones, controllers, sound by ear, saving in the published place.

## 24 December 2026: exploration and discovery, Phase 7 (DONE)

The design first; what was built and checked is at the end. The owner is asleep and said to keep going. Backup from before it: `backups/src-2026-12-24-before-exploration`.

**Kept:** the Dream Bubbles (six memories and the hidden one), the salamander village in the Land of Wind and Shade, the character files, the lobby's own secrets. Phase 7 adds to them.

1. **Relationship archive** (`shared/Bonds`, `server/Bonds`, `client/Bonds`): canon connections between the 36, each found in one of four ways: a scene remembered in a drifting bubble, a document lying on a session floor, somebody telling you, or two of them standing side by side in a session (two players, or one player and the other's echo). Shown as a web of string between everybody, like Nepeta's shipping wall. Pays per connection and at milestones; a pair both present in a session talk to each other.
2. **Dream Bubbles that drift** (`server/Drift`): beyond the six fixed ones, three more that change every few minutes for everybody at once: a strange place each, with a scene of two people in it, and sometimes a ghost at the meeting place who will talk. Some come rarely.
3. **Lands to walk in** (`server/Lands`): Light and Rain, Heat and Clockwork, Frost and Frogs, next to Wind and Shade, joined by their gates in the comic's order (John's leads to Rose's, hers to Dave's, his to Jade's, hers to John's). Each has its own consorts, a quest, things to look at that tell its story, a secret and something rare.
4. **Secrets** (in `shared/Bonds` too): a page of riddles that fill in as they are solved, the old ones included, and a few entries in white ink.

**Where it is in the code**
- `shared/Bonds`: the 48 connections (`B.list`, each with its `way`: scene, doc, told or side), the scenes, the documents, the 17 secrets and the five white marbles. It checks itself when it loads.
- `server/Bonds`: finding and paying (`Bonds.find`, `Bonds.secret`), documents on session floors, a few words when a session starts with two who know each other.
- `server/Lands`: LOLAR, LOHAC and LOFAF at `Content.LANDS`, on the kit in the same file. `Lands.paint` corrects every scenery colour once (`shared/Paint`), so write colours as they should look.
- `server/Drift`: three landings past the six memories, ten places (seven with scenes, three with nobody in them), twelve ghosts. What is where comes from the server's clock, so every server shows the same. `Drift.STAY` is 240 seconds.
- `server/Folk` and `client/Consorts`: the sculpted salamanders, turtles, crocodiles and iguanas (they replaced the flat ones in the village too).
- `client/Bonds`: the wall of string and the secrets page (FILES, then THE WALL), the slip for a new connection, and the people and ghosts in the bubbles, which are `Dolls` (one of each for the whole client, so only the nearest place has its people out).
- A save keeps `Bonds`, `White`, `Ghosts`, `BondPay`, and `Adventure.lolar`, `.lohac`, `.lofaf`, `.small`. Old saves get them empty.
- Two new goals: connections and secrets. The quest goal has a third step and counts the new Lands.
- Test: `TestHook "bond"` (a connection, a secret or `"all"`), `"bonds"` (what is known), `"land"` (go to one), `"drift"` (1 to 3, what it holds, or `"go"`; `"ghost"`, who), `"touch"` (stand at the nearest prompt that says so).

**Checked in Studio (muted)**
- Alone: the three Lands, the ten bubble places, a scene listened to and learnt, a ghost talked to, the wall and the secrets page. No errors in the console.
- Two players, part 9 (new): quests that are each player's own in one place, a frog gone for one and there for the other, the tune, a clock stopped early and at twelve, a scene heard only by who is there and paid once, what was left behind, a bubble letting go with somebody in it, a ghost, a document read by both, the steps paid once, junk refused.
- Two players again after these changes: parts 4 (lobby), 5 (character files) and 6 (Ancestor Archive) pass.

**Not checked**
- How rare the rare bubbles feel over hours, the stray cards and small consorts in normal play, and a document found without the test tools.
- Phones, controllers, and the sounds by ear.
- The marbles in the lobby and the study are placed but not looked at.
- Saving, which needs a published place.

## 24 December 2026: skins and cosmetic collections, Phase 8

Backup from before it: `backups/src-2026-12-24-before-skins`.

**What it is:** 63 skins in seven collections (Trickster, the guardians' beasts, the ancestors, dream and dead, alchemy outfits, holidays, things that happened). Each is real catalog clothing on the player's own avatar, with something drifting round them and sometimes another way of standing. Looks only: no skin touches damage, health, speed or reach.

- **How they are come by:** earned from what a save already knows, bought for grist, both, or on sale only during a holiday that comes back every year. Never by chance, never for Robux.
- **Plates:** finishing a collection gives a name plate worn over the head and pays once. So does having all of one character's.
- **Where:** the Wardrobifier, a cupboard in the lobby, and WARDROBE on the characters window.

**Where it is in the code**
- `shared/Skins`: every skin, collection, holiday and plate. `where` has to be the kind the catalog files the asset under, or Roblox leaves the piece off without saying so.
- `server/Skins`: buying, wearing, plates. `server/Avatar` puts the clothes on, and remembers what a player arrived in for when their own avatar can't be fetched.
- `client/SkinFX`: the 28 things that drift. `client/Poses`: the ways of standing. `client/Wardrobe`: the window.
- A save keeps `Skins`, `Wear`, `SkinPay` and `Plate`.
- Test: `TestHook "skin"`.

**A bug this found, now fixed:** when Roblox couldn't fetch a player's own avatar, taking a skin off left pieces of it on.

**Checked in Studio (muted):** alone, the window, buying, wearing, taking off, plates; with two players, part 10 (each sees the other's skin, junk refused). **Not checked:** see the list at the end of this file.

## 24 December 2026: Roblox features and community, Phase 9

**What it is:** a program called Trollian, in the side menu and on a terminal with three screens at the back of the lobby.

- **Parties:** ask somebody along, up to four. A party stays together between sessions, follows its leader to a gate with one press, and is on one side in a 2 v 2. A Roblox party that joins together is a party here on its own.
- **Boards:** Echeladder, sessions won, strifes won, deepest room, things found, and this week. They are ordered data stores, one number to a player. Studio never writes to them.
- **This week:** three goals, the same for everybody, plus two during a holiday, and a count of underlings that the whole game adds to, with four steps that pay whoever did their share.
- **Badges:** 24, three of which go on your card. **Your card:** what others see when they look you up: twelve numbers, a title, badges, and a background that badges unlock.
- **Private servers:** the owner can call everybody together and keep invaders out.
- **Friends:** INVITE FRIENDS opens Roblox's own window.

**Where it is in the code**
- `shared/Social`: goals, holidays, badges, backgrounds, boards, and the numbers. It checks itself when it loads.
- `server/Social`: counting, paying, boards, cards. `server/Party`: parties and the private server's commands.
- `client/Trollian`: the window, the slips at the side, and the three screens on the terminal (built in `World.buildLobby`).
- A save keeps `Week`, `Holiday`, `Badges` and `Face`.
- Test: `TestHook "social"` (a stat to count, or `"badges"`). A private server's owner in Studio: `workspace:SetAttribute("TestHost", userId)`.

**Only the owner can do these, and the game works without them:**
- Publish, with API access on. Until then nothing is saved and the boards show only who is there.
- Make the 24 badges on the Creator Hub and put their ids in the `roblox` field in `shared/Social`.
- Choose one board as "Active leaderboard" in the Creator Hub, so that it shows in Roblox's own player list.

**Checked in Studio (muted)**
- Alone: every page by mouse, the terminal, each kind of claim once and not twice, everything refused that should be.
- Two players, part 11 (new): goals and pay kept apart, the count shared, junk refused, badges and cards seen by the other, the board's order, a whole party from asking to leaving, a session begun and ended together, the private server's commands.

**A bug this found, now fixed:** an invitation that was already answered stayed on screen and kept the "leader is on a gate" message waiting.

**Not checked:** anything that needs a published place (boards, saving, badges on Roblox, Roblox parties, the invite window), a party of four, phones, controllers.

## 24 December 2026: what could be sold, Phase 10

**Nothing is on sale.** `shared/Shop` lists four things a pass could give, each with an empty `pass`. While it is empty no player sees any sign of them.

**What was looked up first** (24 December 2026)
- Roblox says that publishing somebody else's IP without permission breaks its terms and can cost the content and the account, whether or not it earns anything, and that giving credit doesn't change that. Pages: create.roblox.com/docs/production/publishing/ip-guidelines and /docs/ip-licensing/creators.
- Passes based on somebody's IP need a licence for sales inside a game. The licence can only be asked for once the game is public.
- Random things bought with Robux, straight or through a currency, need their odds shown and are forbidden for some players. SUPABURB has none, and grist can't be bought.
- Homestuck's own old sales FAQ (mspaintadventures.com/salesfaq.html, known only from a search result) gives no general permission to sell Homestuck things; the one exception is single drawings made to order. Nothing newer was found, nor who holds the rights today, nor anything about fan games. Whoever decides to sell something should ask them first.

**So the design is:** nothing of Homestuck's is ever behind a pass (no character, outfit, sign, name or line). Only plain patterns and plain movements, nothing that touches a fight, nothing that saves time, nothing by chance.
- **Patron:** a gold plate and a gold card background.
- **Six more emotes:** star jumps, push-ups, a salute, a shrug, a twirl, sitting down.
- **Four card backgrounds.**
- **Nine more outfit slots.** Everybody has three, free: OUTFITS in the wardrobe keeps who you are, what they wear and your plate, and puts it all back on with one press.
- **Private servers:** a setting in the Creator Hub, best free.

**Where it is in the code:** `shared/Shop` (the list, and the rules to read before filling in a pass), `server/Shop` (asks Roblox who owns what at every join; never saved), `client/Shop` (the window). Outfits are in `server/Skins` and `client/Wardrobe`; a save keeps `Outfits`. Test: `TestHook "own"`.

**Checked in Studio (muted):** outfit slots with two players (part 10), and that no player sees any sign of the shop. **Not checked:** a real purchase, because no pass exists.

## 24 December 2026: old maps, props and models redone

The owner asked for this once all ten phases were built. Backup from before it: `backups/src-2026-12-24-before-props`. Everything is after the comic's own panels; page numbers are in the code. Nothing here changes a rule, a number or a save.

- **Lobby** (`server/Machines`): Totem Lathe, Punch Designix, Cruxtruder, Quest Bed, the gates' pads and signs, the spectators' window, the Pesterchum lounge, the lore cards.
- **Floors of sessions** (`server/Grounds`): what stands about and what stands at the far end, for Wind and Shade, Heat and Clockwork, Frost and Frogs, Light and Rain, the Dream Bubble and the Battlefield. `World.buildFloor` calls `props[land]` and `marks[land]`. The suns in Light and Rain must keep adding to `out.lights`: standing by one is worth something in the rain.
- **Horizons** (`client/Arena`): dead giants and pale trees in place of windmills and lollipop lamps, trunks behind Frost and Frogs, spired castles on the Battlefield.
- **Grist** (`client/Grist`, pages 2099, 2306, 2783): five-sided gems, chalk and marble cubes, amber and tar drops, a blob of mercury. The piles in the lobby are the same.
- **The Alchemiter** (`Machines.alchemiter`, page 2521): a riveted slab, a platter with a star cut in it, and the jointed arm that reads the totem.
- **The pads that lead somewhere** (`World.pylon`): a stepped stone pad with the comic's star on it.
- **Dave's decks** (`Machines.decks`, pages 2212, 2243, 2462): the white cabinet full of records, the speakers, the sampler on its cinder blocks. `shared/Hangout` still says where the records turn and the cones beat.
- **The knight**: cut as one profile by `Sets.board`, which cuts any flat outline out of wedges.
- **Strifes on a Land's floor:** cover now stands the same for both sides.
- **The salamander village** (`server/Adventure`, with `Grounds.stump`, `glowtree`, `pyxis`): houses are hollow stumps thatched with leaves, as on page 3384.
- **John's house** (`Sets.egbert`, page 1901): in the Dream Bubbles, on the tower in the menu and on the horizons.
- **The Crew's back room and Snowman's table** (`server/Story`).
- **Shared pieces** (`shared/Sets`): all six chess pieces, gears you see through, pines, `spike`. A gear lying flat keeps its full disc, because people stand on some.

**Looked at and left alone:** the kids' houses, the alpha Lands, the trolls' floors, Prospit, Derse, the Veil, the rooftop, the Beat Mesa and Phase 7's Lands. They were already made from panels.

**A bug this found, now fixed:** a client can only hold about seven unfinished meshes. When more were wanted at the same moment, the rest were refused and stayed missing for the whole visit: an effect, a prop, in the worst case an underling. `client/Carve` waits for room and tries again, and everything that builds a mesh now goes through it. Thirty at once, in Studio: 7 made and 23 lost before, 30 made in 0.9 seconds after. `Sculpt.luau` itself was not changed.

**Checked in Studio (muted)**
- Seen alone: all six floors with their horizons, the lobby's machines, the lounge, the gates, the grist on the floor and in piles, the pads, the village, John's house, the Crew's back room.
- Two players: parts 1 to 9 and 11 after the lobby and floors were redone, then 10, 3 and 4 again at the very end. Everything passed, with no script errors.
- Seen for Phase 8 at the same time: Redglare, the Disciple, the lab coat, the cat and the dead Dave as skins, the picture in the Wardrobifier's dial, a name plate over a head (nobody sees their own), and the God Tier outfits of Dirk, Jake, Aradia and Vriska.

**Not checked:** a phone or a slow PC, four players, the spectators' window with a strife in it, the slip for a new skin.

## 23 December 2026, later: phones, slow PCs, three players

(The headings above say 24 December; the PC's own date was the 23rd. This is the newest work.)

This went through the "not checked" lists. No rule, number, save or model changed. Backup from before it: `backups/src-2026-12-23-phones`.

**Phones** (seen on Studio's simulated Galaxy A06 and iPhone 7, not on a real one)
- **Windows** (`Kit.page`): as wide as the screen, dragged up and down, with an X in the corner that stays put. Every window goes through it. On a PC nothing changed.
- **Letters** (`Kit.legible`): grow until they fill the box they were given. They were 5 to 7 points, now 8 to 11.
- **Lobby:** one MENU button and a window of big buttons instead of the list. In a session MENU has the settings and the way out.
- **Nothing on top of anything else:** Roblox's own buttons lay over the health card and BACK; the stick, Jump and attack buttons lay over windows; boons and slips lay over Dodge and Block. Slips now come up beside the abilities and take turns (`Kit.turn`, `Kit.over`).
- **The screen's size comes late** on some devices. Decide nothing by it once: use `Kit.sized(fn)`.
- The ability panels are the touch buttons, the third (God Tier's) included; an old note at the top of this file says it has none. Tapping the first was seen to work; the third was seen in place, not tapped.

**Tablets** (simulated iPad 9): the same list as a PC, health card beside it, text that fits.

**Slow PCs** (`client/Far`): every place stands in one world, and Roblox drew all of them all the time. Places far off are now left out, on your own screen only: whole cubes of 1000 studs whose middle is more than 2600 away, so nothing nearer than 1700 ever goes. A fight on John's house floor went from about 570,000 triangles and 300 draw calls to about 360,000 and 174. Scripts never notice: nothing is moved or made passable. The game's own scripts use about 30 MB; the hundreds more that Studio shows are Studio's.

**Three players** (`tests/two-players/part12`): a whole session, one going home, one falling, the boss and the pay; a strife watched by the third; STOP; a walk-out while watching; a free for all where the first to fall watches the other two. With a fourth it would also play a 2 v 2.

**Then, the last pages on a phone** (simulated Galaxy A06)
- **Piano:** an X big enough for a finger. Keys answer a tap and the notes on the stand turn green.
- **God Tier trials** (`client/Ascents`): the banner is smaller and sits under the health card; it hid the first ring. Pesterchum stays away during one.
- **Unlock page** (`client/Unlock`): bigger, one row of board at each edge, and it now covers the whole screen. BE KARKAT was tapped and worked.
- **Pesterchum** stands behind open windows on a phone.
- Afterwards the piano, the unlock page and a trial were looked at on a PC: as before. Two-player parts 2, 3, 5 and 8 passed just before these changes, 7 and 4 after them.

**Smaller things fixed**
- The credits cut off the last outfit makers. All are named now.
- The settings panel hung over the right edge of small windows.
- The outline of a notice stayed behind after the notice had faded.
- Part 9 of the tests failed once ("the bubble lets go, and A with it"). Most likely the clock refilled the bubble during the 15 seconds before it lets go, which only the Studio-only `Drift.dev` allowed. It now holds the bubble until then, and the one rerun passed. That cause was read from the code, not caught in the act: if the line fails again, look further.

**Checked in Studio (muted):** all windows, the lobby, a session, a boss, the results, a conversation, the strife bars and the new-skin slip at phone size; the lobby, the main menu, some windows, the gate and a fight at PC size; every place in the world with `Far` on. Parts 1, 4, 6, 7, 9, 10, 11 (two players) and 12 (three): no failures left, no script errors. After the very last layout changes (`Kit.sized`, the character database, the slips, the boons) only parts 1 and 4 were run again, and the database was looked at on both phones and at PC size.

**Not checked:**
- A real phone, a real slow PC, a controller.
- Four players: this PC has room for three. The 2 v 2 is written and has not been played by four clients.
- `StreamingEnabled` is off in the places `build.ps1` makes. If it is on in the Team Create place, look at the floors there once.

## 23 December 2026, last: trials and alpha sessions played through; PLAN2.md arrived (newest)

**The owner sent a second master plan: `PLAN2.md`, word for word. Nothing of it is started.** Begin with Stage 1 of its Section 14 (the audit: grades from S to D), then fix the worst first. They asked for it to begin after a compaction. `RUNDOWN.md` is the summary they asked for to pass on.

**Checked in Studio (muted)**
- All ten God Tier trials, played to their end at phone size (simulated Galaxy A06) by `tests/trials-bot.luau`, which stands and presses where a player would: ten won on the first go, the "has risen" page seen for John, no errors.
- Whole sessions fought from the first floor to the results by `tests/session-bot.luau` (walks, swings, abilities, boons, gates): Jane at depth 5; Roxy, Dirk and Jake at depth 1; one more on a random route. All won, never stuck, no errors on either side. One lost as Roxy at depth 6: the bot stands still and swings. The lost page showed as it should.
- The new `TestHook "brief"` tells a bot what the session needs next.

**Fixed:** a character said the same Pesterchum line again and again ("hella yes!!" three times in one box). The same words now wait a minute (`server/Pester`): four kill streaks in 40 seconds, one line. Two-player part 1 after it: 45 checks, all passing.

**For the audit:** the bot had everything `grantEverything` gives (rung 50, all upgrades, about 394 health). With that, depth 1 takes 90 to 130 seconds and the Black King there 15 to 35. A new player's pace was not measured.

**Not checked:** a person playing the trials (the bot knows the answers, so this says nothing about how hard they are); the alpha sessions at a new player's strength; everything in the list above this section.

## 23 December 2026: PLAN2 Stage 2, maps rebuilt

`AUDIT.md` is Stage 1 of `PLAN2.md`: every map, model, menu and system graded, with the order of work. This is Stage 2, worst first. Backup from before it: `backups/src-2026-12-23-before-plan2`.

**The trolls' ten Lands** (`client/TrollLands`, `server/TrollGrounds`): were C to D (a square slab, neon discs for a sky). Each is now painted from its own panels on the kit that made Alternia: sky, land to the horizon, the things that stand on it, and the troll's hive at the far end. Colours were read off the panels (`shared/Paint` mixes them for the game's light).

**Dave's roof, Dirk's roof, Mounds and Xenon** (`client/Homes`, `server/HomeGrounds`): the same treatment. Dave: lava, clockwork, the storeys Rose piled up, the alchemiter, crows. Dirk: the block on rusting girders, a flat blue sea, waves of teal cloud, gulls. Jake's Land: terraced hills, rings of red stones, the thread of smoke.

**How it works**
- The server puts down plain solid stones with `K.dressed(realm, piece, cf, height, parent, fn)` (`shared/Sets`); each client swaps their look for the mesh of that name. Without meshes the plain stones and the old skies stay.
- Cover is about what it was: same number of things, much the same footprints, same spots. Lava, ice, gusts and the xenon lights work as before. Damage, enemies and rewards were not touched.
- A big flat piece of sky sags in front of the ones behind it: cut it into rows (`Kit:swell`). A shape made only of light (flames, water) is allowed now (`Moons`).

**Checked in Studio (muted):** all thirteen looked at from the landing; no script errors. Whole sessions fought by the bot through Maps and Treasure (Vriska: won) and Cubes and Tea (Nepeta: lost to Jack Noir with its last life); it was never stuck on either Land. Caves and Silence draws about 48,000 triangles in 137 calls, Dave's roof about 88,000 in 145, both before any enemies.

**Not checked:** sessions on the other eight Lands and on the two roofs and Mounds; the look without meshes; a phone or slow PC.

## 23 December 2026: PLAN2 Stage 2, the kids' homes, and a sofa that froze people

**The homes of John, Rose, Jade, Jane, Jake and Roxy** (`client/Houses`, `server/HomeGrounds`), each from its panels, listed at the top of `client/Houses`:
- John: the house with its balcony, the car, the tree with the tyre, the swings, the whole lot on a pillar of striped rock over a sea of curling cloud.
- Jane: the same house and street generations earlier, in autumn, with neighbours.
- Jade: five greens of hill, broken temple stones, the lagoon, the volcano, Grandpa's white tower.
- Rose: the lawn by firelight, burning pines, Mom's wizards, Jaspers' mausoleum with the generator. Her house is the same model as Roxy's, by firelight.
- Jake: vines over brown earth, pumpkins, the fallen top of Grandma's tower, and one gap in the trees with the frog temple, the volcano and the ruin on its hill.
- Roxy: the chessboard city, her house on its struts, the observatory, carapacians and their pumpkins.
- The old props for all six are gone from `World.luau`. The old skies in `Arena` stay as the look without meshes.

**A real bug, fixed:** somebody sitting on the lobby's sofa when their session began took the sofa cushion with them and stood frozen on the floor. Every teleport of a player now goes through `server/Place`, which stands them up first. Use `Place(char, cf)`, never `char:PivotTo` by itself.

**Checked in Studio (muted):** all six looked at from the landing, no script errors. The bot cleared the first floor of all six (13 to 29 seconds each), never stuck. Started a session sitting on the sofa: landed on their feet, the sofa stayed where it was. From the landing, before any enemies: Jane 128,000 triangles in 139 calls, Jade 59,000 in 78, Roxy 85,000 in 134, Jake 170,000 in 78.

**Not checked:** John's and Rose's numbers; the look without meshes; the six on a phone or slow PC; the other places `Place` is used (Trophy Hall, trials, dreams, strifes, parties) other than by reading them, until the two-player tests are run again.

## 23 December 2026: PLAN2 Stage 2, the last weak maps

**`client/Shores.luau`** (new; its headers list the panels) paints four places on `Alternia`'s kit:
- **Light and Rain** and **Heat and Clockwork**, each twice: as a session floor, and as the place you walk about in (`lolar_walk`, `lohac_walk`: `walk = true` in `Arena`'s `hive`). `server/Lands` puts down their stones: chalk islands with ochre edges, turtle houses, the lighthouse, Rose's house in the water; the clocks' plates, red lava, ticker pillars, the grist board. Quests, talk and prompts are as they were.
- **Tombs and Krypton:** temple towers to every horizon, a paved terrace, painted lightning, Dirk's house on its lattice. Stones are in `server/HomeGrounds`; the old spires are gone from `World`.
- **The Dream Bubble:** five people's memories run together, each with its own ground and sky, white joins between them. The drifting bubbles are still there.
- The old skies in `Arena` stay as the look without meshes.

**Looked at again and left alone:** Caves and Silence, Gamzee's hive.

**Pesterchum goes behind an open window** (attribute `Window` on the player, set by `UI`, read by `Pester`). The slips at the side stay on top on purpose: they ask a question with a time limit.

**Checked in Studio (muted):** all six views looked at, no script errors. Bot sessions: Rose won through Light and Rain (no falls), Dave won through Heat and Clockwork (no falls), Dirk cleared Krypton and then lost on Derse. Two-player part 9 (the Lands): every check passed, no script errors, both Lands' quests played through. Numbers from the landing: Krypton 112,000 triangles in 81 calls, Dream Bubble 111,000 in 118, Light and Rain 105,000 as a floor.
**Heavy:** walking about in Light and Rain draws 400,000 to 530,000 triangles, over the 360,000 budget. The new sea is 17,000 of it; the turtles and the underlings by the house are most of the rest. For Stage 7.
**Not checked:** the look without meshes; a fight in the Dream Bubble (it only comes up in 1 session in 5); Pesterchum behind a window by eye.

## 23 December 2026: PLAN2 Stage 3, the fighting itself (newest)

Backup from before it: `backups/src-2026-12-23-before-stage3`.

**Boons** (`shared/Boons` data, `server/Boons` effects): about 90. Plain, pacts (strong with a cost), fusions (appear when you have both halves; marked PAIR on the card), one for each of the 12 aspects, one of their own for each of the 36 characters. Rarity: common 54, rare 28, epic 10, pact 8.

**Events and twists** (`shared/Events`, `server/Events`): eleven events, six twists, by chance (55% for an event; more twists the deeper you are). Some belong to certain places: consorts' stalls and Denizens' questions on the four Lands, the Felt in the hives, the whole Midnight Crew on troll floors once you have beaten all four. Hoard and commands go on after the gate opens, for whoever stays.

**Bosses** (`shared/Bosses`, `server/BossFights`, `client/BossFX`): every boss with a bar across the screen has a second half: a page, its own numbers (quicker or different tricks, never more health or plain damage), and lines at the start, the turn, when you fall, near the end and when beaten. Those who don't talk in the comic are narrated in brackets. Four of them change the ground:
- `rim`, the Black King: the board loses its outer ring of squares at 75, 50 and 25%. Three of his own meteors on his head is a secret.
- `hands`: two arms on the floor to jump (Squarewave, Sawtooth, Itchy, Cans, Doze). `tide`: a wave to jump (the Condesce, Dualscar). `dark`: the lights go out (Snowman, Lil Cal).

**An audience with a Denizen** (`server/Audience`, numbers in `shared/Denizens`): asked for at a pylon in his chamber. Nobody kills a Denizen; you stand three verses while he breathes, stamps and brings the roof down, and catch his words. John understands Typheus; everybody else hears noise. 800 grist once, 150 after, and a secret each.

**Five new secrets** (22 now).

**Checked in Studio (muted):**
- Boons: each that does something measured against the same blow without it (`TestHook "boonfx"`): 38 of 39, the odd one spoiled by the floor's own blast.
- Events seen: doomed, stall, hoard, commands, choice, felt, the whole crew (both pairs, secret given); twists unstable, loose, swarm, thin ice, swift, dark. The bot met reckoning, doomed, stall, hoard and commands by chance in two whole sessions (John won, Vriska won, no script errors).
- Bosses: all 26 session and invasion bosses, and the seven pages of the archive were put to 45% and turned, no script errors. The arm hits once per half turn; the lost edge hurts and the middle doesn't; the King fought through to his fall.
- Audience: both chambers. A rung 1 John with nothing bought got through Yaldabaoth by dodging, on 13 health.
- Two players: part 1 (45 checks) and the new part 13 (events, stall, choice, clock, commands, the King's edge, his meteors, the secret for both): all passed, no script errors.

**Not checked:** commands followed to all three by playing; the clock running out; giving up blood in the choice; Itchy, Clover, Die and Stitch meddling; the phone layout of the event line and the boon cards; PvBots with events and turned bosses; an audience with two people; how hard any of it feels to a person.

## 23 December 2026: PLAN2 Stage 4 (character mastery) and PLAN3 (profiles and stickers)

Backup from before it: `backups/src-2026-12-23-before-stage4`.

**Mastery** (`shared/Mastery`, `server/Mastery`, `client/Mastery`): ten levels for each of the 36, earned by playing them and by each one's own challenges. Rewards: an outfit (`<who>_mastery` in `shared/Skins`), a pose (`client/Stand`), a move (`client/Moves`), the sign as a mark (`shared/Marks`, ink strokes) and a finisher. Looks only, no power. **The owner wants no 3D (layered) clothes:** all 36 outfits are flat shirts and trousers with ordinary accessories.

**Profile** (`client/Profile`, `client/Cardwork`, `shared/Social`, `server/Social`): a card with a turning figure, badges, furthest rooms and floors, mastery, numbers; the owner of it chooses what shows.

**Stickers** (`shared/Stickers`, `server/Stickers`, `client/Stickers`; guide for artists in `STICKERS.md`): collection window, four to hand in a session (T, L3 or the touch button), six places on the profile. **`K.LIST` is empty until the artists deliver. We never draw a sticker.** Until then the window says AWAITING ARTWORK. The grey blanks in `tools/StickersTest.luau` go into test copies only.

**Saves gained:** `Mastery`, `MasteryDay`, `Finish`, `Reach`, `Bots.reached`, `Stickers`, `Quick`, and `Face.fav/hide/nums/stickers`.

**Also:** a scenery cast in `Kits` that errored far from the player; `share/supaburb-modelling` is a guide for the friend's Claude (nothing in it was run in Studio).

**Checked in Studio (muted):**
- The bot fought a session with all 36, and a second one with 18. Every kind of challenge was seen counting but the ones listed below.
- Two-player part 14: 35 of 36. The miss was a test that asked too early; the test is changed and was not run again.
- Simulated phone (Galaxy A06): sticker button, tray, pop-up, profile and sticker window all fit and scroll.
- The AWAITING ARTWORK window, in a copy without the blanks. All 36 mastery outfits looked at on the owner's avatar.

**Written, not seen working:**
- Back on the main menu. `UI.menuOpen` is true for the whole menu, so the first Backspace/B on any page was swallowed and the arrow keys in the character database did nothing. `UI.reading()` now asks whether a window is really open (`Menu`, `Database`, `UI.close`). The copy with the fix starts without errors, but my test keys ran past the menu before I could try it.
- The sticker tray now shrinks to the number of stickers in it.

**Not checked:** a controller (L3, d-pad, B); the mastery window and INPUT MAPPING on a phone; the slip for a new sticker; the switch for numbers and the background on the profile; the furthest PvBots room; challenge counts for Damara's "undone", Feferi's "mended" and blocking (Jane, Porrim, Dad); any of it saving in a published place.

**Next, in order:** 1. the two lists above. 2. Ask the owner whether the 20 older skins with 3D clothes (`layer = ` in `shared/Skins`) should be changed too. 3. PLAN2 Stage 5 (world and exploration): consorts that move about and react to who you play, a hidden room with a puzzle in each Land, rare visitors, more to do in the Dream Bubbles, companions that react to bosses and places. 4. Stage 6 (menus and progression: tutorial, objective tracker, alchemy journal, Trophy Hall, camera sensitivity). 5. Stage 7 (performance, first Light and Rain on foot, then everything tested).

## 23 December 2026: flat clothes, PLAN2 Stage 5 (the world) and Stage 6 (menus and progression)

Backups: `backups/src-2026-12-23-before-flat-clothes`, `-before-stage5`, `-before-stage6`.

**Flat clothes** (`10d80b1`): no skin has 3D clothes any more.

**The unseen list** (`885f84a`): Back on the main menu works. On a phone every window has one X (some had two). Two-player part 14: 38 of 38.

**Stage 5, the world** (`da5f989`)
- `server/Life`: consorts walk about, stop for you, gather for a story, and say something of their own to certain characters. Eight visitors turn up in the Lands. Loose thoughts drift in the Dream Bubbles (catching twelve is a secret), and there are six more ghosts.
- `server/Rooms`: four hidden puzzle rooms, one under each Land's quest map. Everybody in a room shares it; it resets when it is empty.
- Companions have something to say about Lands, bosses and friends. 28 secrets now.
- Fixed on the way: the talk window stayed open when you travelled.

**Stage 6, menus and progression**
- `shared/Objectives`: everything there is to do, read from the save; counts nothing itself. `server/Guide`: the first steps and the pin.
- **First steps**: eight short steps for a new player, in the corner where the pinned goal goes. They can be skipped, and brought back from GOALS. 150 grist, once. Somebody with progress already doesn't see them.
- **GOALS** opens on WHAT NOW: the main objective, what people in the Lands have asked for, what whoever you're playing could still prove, this week. Any line can be pinned, and stays on the screen. Something to collect goes before the pin.
- **Alchemy**: the notes say how many recipes you have made, which you have the cards for and what they cost. A near miss says so: the wrong sign, one card short, one too many (`K.near` in `shared/Cards`).
- **Trophy Hall**: the board over the mantel also counts secrets, bonds, quests and files.
- **Settings**: CAMERA SPEED, five steps, for the mouse.

**Saves gained:** `Guide`, `Pin`, `Prefs.values.camera`; from Stage 5, what `Life` and `Rooms` keep.

**For testing:** `tools/solo.ps1` puts `SessionBot` and `TrialsBot` in every copy. `TestHook` has `call`, `get` (both hand back copies), `talk` and `room`. On the simulated phone a click's x is the picture's x, and its y is the picture's y minus 58.

**Checked in Studio (muted), no script errors**
- Stage 5: all four rooms by their real doors, solved, reset; walkers, stories, visitors, thoughts, ghosts; a bot session won as Jane. Two players, part 9: all passed, with the new rooms and quests in it. (It failed four first: the keeper greets John, so the test needed one more answer.)
- Stage 6: every first step by real clicks and keys, the boon and the floor by the bot; pay, and no second pay; skip and bring back; pin; a wrong pin refused; the near miss; GOALS and the steps on a phone (Galaxy A06).

**Not checked**
- CAMERA SPEED by feel: the setting reaches Roblox, but a simulated mouse can't turn the camera. Try it by hand.
- A real controller. A save from before the first steps in a published place (Studio doesn't save).
- Stage 5's rooms on a phone; the other ghosts' conversations; the furthest PvBots room; challenge counts for Damara's "undone", Feferi's "mended" and blocking (Jane, Porrim, Dad).


## 23 December 2026: PLAN2 Stage 7, performance and testing

Backup from before it: `backups/src-2026-12-23-before-stage7`.

**The cost was the bodies, not the scenery.** An imp is 32,000 triangles, an ogre 57,000, a consort 15,000 to 20,000.
- What comes in crowds (`CROWDS` in `client/Underlings`: imp, ogre, basilisk, lich, the four consorts) is now built twice. The far one has 4 to 7 times fewer triangles and one mesh for each joint in place of two (`Shape:thin` and the `cell` of `Sculpt.build`). It takes over at 36 studs or 6.5 times its own height, sooner on a small screen.
- Not for people and bosses: their clothes and faces don't survive it (looked at). Built for all 47 kinds once, to be sure that nothing breaks.
- Light and Rain on foot, worst view: 251,000 triangles before (on the phone's low setting), 96,000 now (PC).
- Whole sessions: 135,000 to 205,000 on average, 493,000 at worst; 60 frames a second in Studio here, on a PC and a simulated phone. The server never took 50 ms over a step. This says nothing about a real phone.

**Fixed on the way**
- Phone: Pesterchum came up behind the first steps. It waits now.
- Phone: SKIP and the green button in the first steps are big enough for a thumb.
- A phone with a controller: the slip for a new card lay over your health.
- The test of part 9 went back to where the frog keeper had been; he walks about. The game was right.

**Tested (muted, no script errors)**
- Two players, all parts, today: 1 (45), 2 (26), 3 (29), 4 (24), 5 (31), 6 (49), 7 (35), 8 (36), 9 (43), 10 (41), 11 (38), 13 (24), 14 (38). Three players, part 12: 38.
- All ten God Tier trials, played to the end by the bot.
- Whole sessions won as Karkat (PC) and Jade (phone). PvBots by skipping from boss to boss, to room 45.
- On a phone: the first steps, GOALS, settings, the album and the alchemiter.

**Part 12 left 0.1 GB of memory free on this PC.** Close everything else before it, and never try four.

**Not checked**
- Real devices: a phone, a tablet, a slow PC, a controller. Four players at once.
- CAMERA SPEED by hand. Saving in a published place, with an old save too.
- Stage 5's rooms on a phone; the other ghosts' conversations; challenge counts for Damara's "undone", Feferi's "mended" and blocking (Jane, Porrim, Dad).
- PvBots played honestly past room 5: the bot was protected and rooms were skipped.

**Next:** PLAN2 is built. What is left needs the owner: the list above by hand, the artists' stickers, and whether to push.


## 23 December 2026: the Owner Dashboard

The owner's brief is `PLAN4.md`, word for word. Backup from before it: `backups/src-2026-12-23-before-dashboard`. The old F4 panel (`CodexAdmin`) is gone; everything it did is in here.

**Who:** exactly two accounts, by user id, in `shared/Owners` (checked against Roblox): helladave and DOWNRIGHTCH33KY. Same rights. The server asks that list again for every single thing. In Studio everybody is an owner, unless `workspace.TestOwners` lists ids.

**Ways in:** F4, the star in the corner (always there on a touch screen), or holding the right stick. Not while the main menu is up.

**What is in it**
- OVERVIEW, PLAYERS, TELEPORTS, SERVER, EVENTS, TESTING, GAME INFO, SETTINGS, HISTORY, and a command line at the bottom (`/boss jack`, Tab finishes a word, or just type a name or a place). 44 actions in `shared/OwnerActions`; the window and the commands are made from that one list.
- **Tests never touch a save.** Anything that starts a test puts a shield up: you play on a copy of your save, and get your own back when it ends. A gold TEST MODE strip shows for as long as it lasts. GRANT EVERYTHING outside a test does stay in the save, and asks first.
- Looking in on a session (`OwnerPlaces`): nothing there can hit you, you can't hit anything, you are no part of its rewards, and you go along to the next floor.
- Kick, keep out (for this server, up to a day), end a session, bring somebody out of one: all ask first, with a ticket the server made for exactly those words.
- HISTORY is this server's last 200 actions. It isn't saved.

**The owners' mark** (`client/OwnerTag`, `client/OwnerNews`)
- A big shiny SUPABURB OWNER plate over the head, smaller in fights. Your own you see in the lobby only. No measurable cost (16.66 ms a frame with it, 16.67 without).
- An OWNER badge beside the name in Trollian, on the card and the profile, at the gates, in a party, in a strife, on the results, while spectating, and on the Pesterchum board. Roblox's own player list can't be changed.
- A SUPABURB OWNER HAS ENTERED THE SESSION: once for each time you join, never for a respawn, a change of map, or coming back within five minutes. An owner can turn theirs off in the dashboard; any player can under SETTINGS, OWNER ARRIVALS.

**Saves gained:** `Owner` (the dashboard's settings, owners only), `Prefs.values.ownerjoin`.

**Tests:** `tests/owner-bot.luau` (one owner alone, every action) and two-player part 15 (an owner and an ordinary player).

**Checked in Studio (muted, no script errors)**
- Owner bot: 45 of 45 floors, 26 rewards, 29 of 29 on yourself, sessions 14, foes 22, trials and ancestors' pages 18, bosses 50. 23 of 23 places on foot.
- Part 15: 54 of 54. The ordinary player asks for all 44 things and gets no answer, can't make themself an owner, and 335 rubbish calls at every remote do nothing.
- Every older two-player part on this build: 1 (45), 2 (26), 3 (29), 4 (24), 5 (31), 6 (49), 7 (35), 8 (36), 9 (43), 10 (41), 11 (38), 13 (24), 14 (38), and three players, 12 (38). Part 9 failed once on stopping a clock at twelve, which is a matter of timing, and passed the second time.
- Every page on a PC, five of them on a simulated phone, the overview at 1920 x 1080.
- Left over from before, all right: the mastery counts for healing (Jane, Karkat, Kanaya, Feferi, Aranea, Kankri), for Damara's Wind It Back, and for blocking (Jane, Porrim, Dad); the ghosts' conversations and the four hidden rooms on a phone.

**Not checked**
- DOWNRIGHTCH33KY's own account, and anybody's in a published server: Studio's players have made-up ids. The rule is the same line of code for both.
- A real controller: holding the stick, LB/RB and B were simulated; moving with the d-pad couldn't be.
- Roblox's text filter on announcements and messages: it does nothing in Studio.
- The dashboard's settings being saved (Studio doesn't save), and SAVE ALL.
- Whether a prompt can be tapped by a real finger on a phone. Real devices. Four players at once. CAMERA SPEED by hand. PvBots played honestly past room 5.

**Next:** the list above needs the owners and a published place. Ask before pushing.


## 23 December 2026: the shop is ready, and the credits

The owner decided to sell, and says they have permission for Homestuck. That overrides "nothing for Robux gets switched on"; what is sold is still only the four things of `shared/Shop`, none of them Homestuck's, none of them strength.

**The shop.** (The four passes exist since the evening: see the next section.) The owner makes the passes on the Creator Hub, for the experience the game is played in, and each number goes into `pass` in `shared/Shop`. That is all it takes: an EXTRAS button then shows in the lobby's list (not in a session), in Trollian's card page as before, and the price comes from Roblox.
- Prices suggested, the owner's to choose: PATRON 199, SIX MORE EMOTES 99, FOUR CARD BACKGROUNDS 79, NINE MORE OUTFIT SLOTS 99.

**The credits.** Andrew Hussie first and biggest on the CREDITS page, and a line on the title screen for everybody.

**Checked in Studio (muted, no errors):** the title screen, the credits, the lobby's list and the shop on a PC and a simulated phone; each pass gives what it says; no EXTRAS without a pass, nor in a session. Studio with `workspace.TestShop` shows the shop; `TestHook "own"` gives a pass.
**Not checked:** a real purchase, a real price. Both need real passes and a published place.

## 23 December 2026, evening: four passes on sale, a grist shop, donations and a board of spenders

All of it at the owner's word. Backup from before: `backups/src-2026-12-23-before-grist-shop`.

**The four passes exist** on CHECKERFALL (universe 10790974756), on sale, managed pricing off. Their numbers are in `shared/Shop`: PATRON 2129224143 (199 Robux), SIX MORE EMOTES 2129989879 (99), FOUR CARD BACKGROUNDS 2129037889 (79), NINE MORE OUTFIT SLOTS 2132864341 (99). EXTRAS therefore shows for everybody from the next publish on.

**The grist bar opens a window** (`client/Shop`): what you have, what it buys, where it comes from, and four packs for Robux. Not in a session or a strife.

**Donations.** A tip jar in the lobby, between the Cruxtruder and the Wardrobifier, with five amounts. A donation gives nothing but a thank you that everybody on the server sees.

**TOP SPENDERS**, the board beside the jar: Robux spent here on grist, passes and donations. Read again every minute, and asked for every 20 seconds by whoever stands near. It is one more board of `Social` (`K.spent`), kept out of Trollian and out of every goal.
- A pass counts once, at its price when Roblox first says that somebody has it. The two owners' passes don't count.
- Everybody who spends is on it by name; there is no way to hide yet.

**The nine developer products exist** too, made at the owner's word at these prices, managed pricing off; their numbers are in `K.packs` and `K.gifts` (`shared/Shop`). Grist: 1,000 for 49, 3,000 for 129, 8,000 for 299, 20,000 for 699. Donations: 10, 50, 100, 500, 1,000. They can't be deleted, only taken off sale. If a donation's price is changed on Roblox, change `robux` as well, or its button stays off.

**Nobody pays twice, and nobody pays for nothing.** `Data.paid` keeps the last 100 receipts in the save (`Paid`) and says yes to Roblox only when the save went through. Otherwise Roblox asks again on the next visit. A save now also keeps `Spent` and `PassPaid`.

**Checked in Studio (muted, no script errors)**
- `TestHook "receipts"`, 18 checks: every pack pays what it says, once, also with three receipts at the same moment and in the middle of an owner's test; an unknown product or player is refused; a donation gives no grist; the board has it at once.
- The grist window and its five buttons on a simulated phone; the window on a PC; the jar's window on both; the bar's button gone in a session; the real prices of the four passes and the nine products read from Roblox.
- Two players: part 11 with six new checks (B donates, both are thanked, A reads it on the board) and part 15, all passing.

**Not checked:** Roblox's own purchase box, a real purchase, saving, and the board across servers. All four need the published place.
- In a test copy the box doesn't come up, for a pass or for a product, and nothing is said about it. Most likely because the copy is a loose file (place 0): since 30 May 2026 a product only sells inside the game it belongs to. So it only works in CHECKERFALL, and **the first thing to try after publishing is one press on GIVE 10.** (Tried on 24 December, next section: the box does come up. The picture tool of the Studio connection can't see Roblox's own boxes, so it may have been there all along.)

## 24 December 2026: the game is on Roblox as "[BETA] SUPABURB", privately

The owner asked for it: update the experience, save it, turn on what it needs, keep it in playtesting, and call it [BETA] SUPABURB.

**What was in the place before:** version 5, our own code from 19 December (commit `7bc146b`): all 43 scripts were found in git, so nobody's work was replaced. A copy is in `backups/checkerfall-place-v5-2026-12-23`, and Roblox keeps version 5 in the version history.

**What was done**
- The build of `27e933c` went in with File → Publish As → Overwrite. Opened again from Roblox, all 178 scripts have the same fingerprint as `src/`.
- Studio asked to let the experience use assets of ours that it had no permission for. That was allowed; without it they would be missing.
- Experience and starting place are both named "[BETA] SUPABURB". In game the title stays SUPABURB.
- On: Studio Access to API Services, Allow Mesh / Image APIs. Left off, because the game uses none of them: HTTP requests, third party sales, third party teleports, loading third party assets.
- Still private. The Creator Hub says "ready to test, only available to you and your collaborators".

**Seen working in the real place, in a Studio playtest (muted, no script errors)**
- Saving. An older save of the owner's from 19 December loaded, was written to, and was let go of at the end, with its grist, rung and character as they were.
- 785 sculpted pieces stood in the lobby.
- The grist window with its real prices, and **Roblox's own purchase box** for 1,000 grist at 49 Robux. It was closed, nothing was bought. EXTRAS says YOURS on all four passes for the owner.

**Not checked**
- The game in the Roblox app itself: everything above was in Studio. The first look should be at the sculpted bodies, which need the Mesh / Image switch there.
- A real purchase, a donation's or a pass's box, the boards across servers, phones.

**Know this**
- A Studio playtest of the real place now writes to the real saves. A *test* purchase confirmed there costs nothing but would add real grist and count for TOP SPENDERS (`Data.paid` was written for a Studio that doesn't save). **Fixed the same day:** `Data.pretend` says when a playtest has real saves, and then `server/Shop` gives nothing, counts nothing (passes too) and answers "not yet", so a real receipt is never lost. `TestHook "receipts"` has two checks for it: 20 of 20. The private game was updated with it (`9d0a92e`; opened again, all 178 scripts match). Nobody pressed Buy on a test purchase in the real place.
- One of our 39 pictures, sounds and animations doesn't load there: animation 107379796892986, the dashboard's "Comic victory" pose (`OwnerActs`), which belongs to an owner's own account and not to the group. An animation has to be uploaded again under the group. Until then Studio asks about asset permissions at every publish, and the pose does nothing.
- The place allows 60 players on a server; that was so before. Nobody has tried the lobby with more than three.
- To release it publicly Roblox still wants game details and the content questionnaire. Both are the owner's to do.
- Renaming in Experience Settings answered "New universe name is too long" and yet saved everything. The starting place had to be renamed by itself on the Creator Hub (Places).
- **The icon** is the owner's own picture: `cover/icon.png` (1024 x 1024), put on the game's page on 24 December; it passed Roblox's review. The wide thumbnail is empty.
- The Creator Hub's Game details page has Mesh / Image APIs ticked but greyed out: "You must be 13+ ID verified to access this API". If the sculpted bodies are missing in the Roblox app, look there first.
- **The preview video** (second version, 59.4 s, 1920 x 1080): `cover/trailer/supaburb-preview.mp4`, on this PC only (89 MB, not in git; `supaburb-preview-light.mp4` beside it is for phones). The owner asked for something far more cinematic and without the cover at the end. It is not on Roblox, and cannot be while the game is private: the Upload Video button on the place's Videos page is switched off and says "Uploads are disabled because this experience is not public" (seen 24 December). So it goes up at launch, by an owner: the page takes up to 100 MB and 60 s, Claude's browsers hand over 10 MB at most. Roblox allows 3 uploads a month and a refused one counts.
  - What is in it: the terminal's warning, the four silhouettes, the board falling into place, a crane shot over each of the four Lands, Prospit and Derse, six bosses with their cards, Typheus and Yaldabaoth, four awakenings, sixteen seconds of fighting, the title's own letters landing one on each note of the theme, and Lord English's plinth. All of it was filmed in a Studio test copy (bosses and floors called up with the test commands, invincible, HUD hidden). Lord English is only an exhibit in the Trophy Hall, not a fight.
  - `cover/trailer/cut.sh` holds the shots, `cover/trailer/music.py` makes the score, our own, from the theme's eight notes, with no samples; both lie on the same timeline. The takes are in `backups/trailer-takes-2026-12-24` (989 MB, `raw` and `raw2`).
  - Checked: -14 LUFS, no unmeant black or frozen frames, and no strobing (`cover/trailer/flashes.py`; an earlier cut did strobe, so run it after every change). Nobody has listened to the music yet: it was only measured.

## 24 December 2026, night: phones can fight, the Dream Bubbles rebuilt, a harsh fan's list worked through

The owner asked for: hitting on a phone without a button, shift lock, a night of playtesting and fixing, then one subagent as a sixteen-year-old Homestuck fan who thinks most games are slop, and improvements from what it says, "especially the dream bubbles area and also fighting and vfx". Allowed for the night: update the private game, push this branch, change whatever the fighting needs.

**Phones and the camera** (`client/Aim`, `shared/Prefs`)
- A tap attacks who is tapped, or the nearest; holding is a heavy. Nothing has to be pressed.
- Lock camera: Shift, a controller's right stick, or a button on a phone. **Dodge moved from Shift to C**; a save that had it on Shift follows.

**What the fan said** (out of 10, before → after a first round; its last list was worked through too, but not scored again)
Dream Bubbles 3 → 7, fighting feel 5 → 6, effects 5 → 6, bosses 6 → 7, combat UI 4 → 4.

**The Dream Bubbles**
- The Furthest Ring round them (`Arena`, "dreams"): dark, with the arms of something very big. A ghost in each of the six bubbles (`Drift` HOMES), torn-out pages instead of glowing blocks, each memory dressed as its place.
- **Six short games**, one in each memory (`shared/Reveries` has the list and the numbers, `server/Reverie` runs them, `client/Reverie` draws them): CAKE WEATHER, THE RIGHT FROG, DON'T TOUCH THE FLOOR, DREAMSELF (you fly where you look), CLOUD READING, MOVE LIKE A KNIGHT. Together or alone. Grist once a day for each (40 and 6 a point, 160 at most), 600 once for doing well in all six. A save keeps `Reverie`. No stickers and nothing for Robux in it.

**The fighting: every change to a number**
- The Aspect Vial fills at a pace (`Combat` gain: 5.5 a second, 16 at once; boons and upgrades still multiply). It was 0.35 of the damage without a limit, so a strong player cast an ultimate every few seconds. Now about every 14 seconds.
- The first floor's underlings wait until the first boons are picked, 10 seconds at most.
- Ultimate: the whole film once a floor, after that only its page round the fight.
- Damage, cooldowns, hitboxes and boss health: not changed.

**How it reads**
- Danger is one thing everywhere: ink edge, white line, dark red that fills up. Only heavy blows and criticals flash white; a hit holds both for a moment; ordinary underlings burst into grist; swings are inked crescents.
- The camera steps back from anybody taller than 9 studs, and bodies between it and you go thin. An arrow points to a boss who is off the screen. While a boss is on, messages come up over the abilities instead of over his face; "DODGED" is said over your head. A boss's page and an ultimate's take turns.
- Whoever casts stays in the picture during an ultimate (`Kits` film).
- Less glow: bloom 0.55 → 0.4, spirographs on the ground are painted, the Veil is darker.

**Checked in Studio (muted)**
- Two players: parts 1, 2, 3, 9 and the new 16 (57 checks: both in all six games, stopping, pay, waking up in the middle of one).
- Alone: all six games played by a script; whole sessions by the session bot on this and earlier builds of the night: karkat, rose, john, terezi, bro, vriska, gamzee, kanaya, roxy, dirk, aradia, dad, porrim, mom won; **jade lost twice and was losing a third time; dave lost once, at depth 7**. The bot fights everybody up close, so that says little about a person playing Jade, but watch her.
- A simulated iPhone 11: tapping, holding, the lock, the lobby, a dream game, a session.

**Not checked:** a real phone, a controller, the Roblox app, more than three players, sound by ear.

**Left from the fan's list:** boon cards stay up in the middle of a fight; thirteen buttons in the lobby are a lot; props that change one by one while a drifting bubble changes.

**On Roblox:** the build of `e737177` went into the private [BETA] SUPABURB on the morning of 24 December, on the owner's word ("update it but keep it private"). Opened again from Roblox: place version 13, all 182 scripts have the same fingerprint as `src/`, and Open Cloud says visibility PRIVATE. Version 11, which was there before, matched `9d0a92e` and is kept in `backups/supaburb-place-v11-2026-12-24` (this PC) and in Roblox's version history. The new version was not played in the real place, only in copies. To the owner "publish" sounds like making the game public: say "update the private game" instead. Studio's File menu can't be clicked in the background, so publishing needs full-screen control for a minute.

## 24 December 2026, day: a fight screen you can see through

The harsh fan gave the fight's screen 4 out of 10. The owner said yes to: no boon cards in the middle of a fight, card and badge pop-ups held until the floor ends, fewer buttons in the lobby. The same fan then said 6, and after a second round 7.

**In a fight**
- `Kit.brawl()`: blows are falling (one in the last 3 s). `Kit.held()`: a boss is up, or a blow in the last 9 s (3 s once the gate is open). What pops up asks these two, so anything new should as well (`Kit.turn` for slips, `Data.news` for messages from the server).
- **Boons** fold into a strip, "A BOON WAITING · [1] LOOK" (a tap on a phone), while blows fall, and open when it is calm. The first press only opens them, for 8 seconds; the second one picks.
- **Cards, badges, mastery, skins, bonds, and news** (goals, files, titles, challenges) wait. Afterwards the newest come one by one, and "N MORE THINGS DONE" for the rest. Nothing is lost: it is all in GOALS and FILES.
- **The objective** is two lines while blows fall. On a boss's own floor it goes, and his bar hangs in its place, so nothing covers his crown (not on a phone: the status card is there).
- **One message at a time.** What saves you is written big (`UI.warn`; so far "The edge is giving way! Stay in the middle!", `BossFights`).
- **Ultimates:** the film and its page once a floor. After that only the move and its card at the side (it used to draw the whole page every time).
- Pesterchum: two lines at most, up under the grist, gone while a page or a card is up. The hit counter is at the left edge.
- One small **MENU** button (SETTINGS, LEAVE SESSION) instead of the list.

**In the lobby:** CHARACTERS, COMPANIONS, UPGRADES, GOALS, MORE, SBURB GATE. Behind **MORE**: MAIN MENU, FILES, ALBUM, PROFILE, TROLLIAN, EMOTES, SETTINGS, EXTRAS. So the passes are one click further away; the "+" by the grist still opens the grist shop.

**Found on the way, and fixed**
- The rings over pylons and gates hid whoever stood in them: thin, see-through and overhead now (`World.spirograph`, `fine`).
- A boss met early in a visit came in as his blocky stand-in, because his body was still in the queue. The Black King, Jack and Bro are built right after the underlings, and a floor's card asks for its own boss (`foe`).
- The victory shot was taken from inside a big boss: you turn your back to him now.
- The gate window's code moved the messages into the middle of the screen in the middle of a fight.

No damage, cooldown, hitbox or health was changed.

**Checked in Studio (muted):** alone on a PC: boons folding, opening with 1 and by themselves, news waiting and coming out, both menus, a dream's buttons, a whole session by the bot with karkat (won, on an earlier build of the day), pieces of others with karkat, dave, terezi and rose (skipping to the boss), the Black King and Jack Noir, the victory. On a simulated iPhone 11: the strip and tapping it, MENU, the King and the big warning. Two players: part 1 (45 checks), part 2 (26) and part 13 (24, on a build just before the fan's second list). Parts 1 and 2 each failed once and passed the next time without a change in between: once the party had lost two dream selves instead of one, once a strife and PvBots didn't start after training. Why was not found out; if part 2 does it again, the line now says where both players were.

**Not checked:** a real phone, a controller, the Roblox app, more than two players on this version.

## 24 December 2026, evening: a first session you can win, and hits drawn like a comic

A bot that plays like a clumsy new player (`SessionBot("fresh")`: an empty save, about three clicks a second, late dodges, never a heavy) won 1 of 6 first sessions on the morning's build. With the new numbers the same bot won 7 of 10 (John, Rose and Jade; Dave lost both of his on floor 3). At four clicks a second, which is nearer to a real beginner and what the bot does now, Dave won 2 of 2. These ran while the drawing of hits was still changing; the numbers of a first session stayed as they are below.

**Every number that changed**
- **A first session** (depth 1, and nobody in it has beaten a session yet; `Progress.first`, `Progress.FIRST`): what underlings and the boss do is x0.75, and there is 1 more dream self (3 instead of 2). Its first floor has no event and no random Prime; later floors only get friendly events; no twists, no invasions (Lil Cal still comes if he was already on his way). Pay is the same. It lasts until the first win.
- **After that first win** the depth no longer goes up by itself: DEPTH 2 is there to pick, the choice is theirs. Every later new depth is picked by itself, as before.
- **Picking up grist:** from 10 studs instead of 7, and from 16 on a floor that asks for grist (whoever fights from afar left it lying about). The salamander's 20 stays.
- **Underlings' shots stop at walls and thick trees.** Bosses' shots don't.
- **An underling thrown into the air doesn't start a swing** until it is down again.
- Nothing else: no damage, cooldown, hitbox or health of any character.

**Bugs fixed**
- Falling in the same instant as the boss sent "you won" and then "you lost". A won session can't be lost now, and nothing hurts you after it (attribute `Won`, cleared in the lobby).
- The camera went through thick tree trunks, so bark filled the screen: `Sets.part` makes what is solid and thick (`CanQuery`) stop the camera and shots. Thin poles don't, or the camera would jump. Teleports don't land on treetops because of it.
- A danger circle under somebody in the air hung there and filled the screen with red. It lies on the floor now (`H.telegraph`).

**What a hit looks like**
- Beaten underlings are thrown the way they were hit and burst where they land (`Creatures.die`, `fly`). A heavy blow pushes the camera with it. Numbers grow with the weight of the blow and stand above each other when two land at once; quick blows to the same enemy add up in one growing number for half a second (`Strife.number`, `who`).
- A bent red brush stroke round the middle of the screen points at whoever hit you (`FX.from`).
- `ring` and `flash` in `client/FX`, which many effects share, were a solid glowing disc and ball. They are brush strokes and spikes now, so the floor stays visible. Chips are flat, the squares of a kill half the size.
- An ogre, basilisk, lich or imp that covers you becomes an outline in the colour of his grist, at once, with no half-way (`thin`, `b.crowd`), and is solid again as soon as he is out of the way. A boss goes thin as before.
- John's light hits are one short stroke of air; the big swirl, now with his blue in it, is for his heavies.
- A companion floats beside you as you see it, 5 studs off, so it never hangs over your face in a fight.
- In a brawl: the level-up card is half the size, low at the side and soon gone, its light is a thin line; Pesterchum closes after 3 s; an echo's label shows only from close by.

**Scores by the same harsh fan:** fighting feel 6, then 7; effects 6, 7, 8; the fight's screen 7, then 8. The last two complaints (ogres turning into outlines when they weren't in the way, a companion over your face) were fixed after that score.

**Checked in Studio (muted):**
- Two players, `tests/two-players`: part 1 (sessions, 1 v 1), part 13 (floor events) and part 3 (strifes) passed whole. Part 2 (PvBots, training, falling) missed two checks in one run and another one in the next, each of which passed in the other: it looks like the second window was slow to say where its player stood. The test waits for that now, and the third run passed whole.
- Alone, on film: John, Rose and Dave; the outline with one ogre in front of the camera (outlined) and one beside (solid); a danger circle asked for 14 studs up lying on the floor; shots stopped by a wall; the camera in front of a trunk; the King beaten while falling. No script errors.
- On a simulated iPhone 11, on a build from before the last round of changes (the growing numbers, John's strokes, the outline's colour, where a companion floats).

**Seen, not changed:** the card with an INCOMING COMMANDS order lies over the lower third of the screen for a few seconds, in the middle of a fight.

**Not checked:** a real phone, a controller, the Roblox app, more than two players on this version, sound by ear. `screen_capture` and `video_capture` leave out a BillboardGui with `AlwaysOnTop` (the damage numbers); they do draw in the window. To film them, turn it off as they appear: `workspace.DescendantAdded`.

**On Roblox:** with the owner's word the private game was updated from commit `8c0dc48` (place version 16; all 182 scripts read back from Roblox match `src`). It is still PRIVATE. What was there before (version 14, commit `e737177`) is in `backups/supaburb-place-v14-2026-12-24` and in the place's own version history.

## 24 December 2026, late: the second and third session, and two things that covered the screen

The gentler rules used to stop with somebody's first win. The same clumsy bot, started as somebody who had just won once (rung 6, no grist spent, no upgrades), then won 1 of 5. Now the rules fade out by the number of won sessions (`Progress.EASE`, `Progress.ease`; the party goes by whoever has won most; depth 1 only).

**Every number that changed**

| Sessions won so far | What enemies do | Dream selves to spare | Events and visitors |
|---|---|---|---|
| none (as before) | x0.75 | 1 | nothing on the first floor, then only friendly events; no twists, no invasions |
| one (was: full strength) | x0.82 | 1 | friendly events only; no twists, no invasions; random Primes are back |
| two (was: full strength) | x0.9 | 1 | everything |
| three or more | full | 0 | everything |

- After a win on any of these three steps the next depth is there to pick and isn't picked by itself (that was only so after the first one).
- Pay is the same. No character's damage, cooldown, health or hitbox changed.

**What the same bot did with them** (about four clicks a second, late dodges, never a heavy, no grist spent): second sessions 8 won of 10, third sessions 4 of 6. One more second session isn't counted: the bot kept Rose 22 studs from enemies, and her needles reach 16 (write `rose = 7` in `_G.many`). In one of the ten that was put right half way.

**Off the screen**
- A new companion took the whole screen for five seconds, in the middle of a fight, in a rounded card from before the game had its style. It is a slip at the side now, drawn like a new card's, and waits for a quiet moment (`unlocked` in `client/CompanionsClient`). The line of text that said the same thing a second time is gone. Lil Cal's own reveal stays, and ends in the slip.
- The big INCOMING COMMANDS card stays away while blows are falling: the order is one line at the top, and in the objective as before (`H.order` in `client/FX`). When nobody is fighting, the card comes as it did.

**Checked in Studio (muted):** both slips on a PC window, the companion's on a simulated iPhone 11 as well, the order's line in a fight; whole sessions on the iPhone 11 with this version (the fight screen there is free); two players, parts 1 and 13, passed whole; no script errors. The order's line lost a doubled "==>" after it was looked at.

**Not checked:** a real phone, a controller, the Roblox app, more than two players on this version; Lil Cal's reveal followed by the slip; how a third session feels to a person.

**On Roblox:** with the owner's word the private game was updated from commit `a8c8b21` (place version 19; all 182 scripts read back from Roblox match `src`). It is still PRIVATE. What was there before (version 17, commit `8c0dc48`) is in `backups/supaburb-place-v17-2026-12-24` and in the place's own version history.

## 24 December 2026, night: the whole game with a controller

Until now a controller could fight and use the main menu, and that was all: no window in the lobby could be opened or used, and after the opening the main menu sometimes let go of its ring, so A did nothing at all.

**What changed**
- New `client/Pad`. **VIEW** opens the menu and shuts any window, **B** shuts it too, and the X in the corner says B. The gold ring starts at the top left of every window and comes back when the window draws itself again. The owners' dashboard and the main menu keep their own handling.
- With a controller the list at the side is folded into one button, `[VIEW] MENU`, which has every command in it.
- **Boons:** the D-pad picks (left, down, right), up is the reroll, and the cards and the strip say so. They follow whatever is in your hands; before, it was decided once at the start.
- **In the lobby:** D-pad up does what the first steps ask for; right and left answer a party's invitation.
- The main menu puts its ring back when Roblox drops it (`padFocus` in `client/Menu`).
- The owners' star no longer lies on the grist on a big screen.
- No number of the fighting changed.

**Checked in Studio (muted), with Studio's own Controller Emulator on a 1920x1080 "xbox":** opening, main menu, lobby; characters, companions, upgrades, goals, profile, Trollian, settings and the gate opened, used and shut; a session started and fought in with the controller only (attack, ability, a boon looked at and picked); the first steps with D-pad up. Keyboard: lobby, a session, a boon with 1. A simulated iPhone 11: lobby, touch layout. Three players (part 12): everything passed except one line of the test itself, which still counted dream selves as before the newcomers' extra one; the line is right now and hasn't been run again. No script errors.

**Not checked:** a real controller, a PlayStation one (the letters are Xbox's), an Xbox; an invitation answered with the D-pad; the reroll with D-pad up; files, album, emotes, extras, shop, wardrobe, piano and talk with this version; the fourth session, where the help has run out; the Roblox app.

**Early testers:** `r0ckzinluv` and, since tonight, `dahliazz4uu` (both in the group; Creator Hub, Permissions, Early testers, at most 10).

**On Roblox:** with the owner's word the private game was updated from commit `a3f092e` (place version 22; all 183 scripts read back from Roblox match `src`). It is still PRIVATE. What was there before (commit `a8c8b21`) is in `backups/supaburb-place-v19-2026-12-24` and in the place's own version history. Roblox says playtesters under 16 have no access.

## 24 December 2026, late night: two bugs

**Bugs fixed**
- The dashboard's TESTING and EVENTS pages broke for an owner alone on a server (`controls` in `client/OwnerPages`: the first person offered was nobody). It was in the owner's own Roblox log.
- The turning figure in the windows could break for every character until you left: two stands asking for the same character at once kept it twice (`client/Stand`).

**Checked in Studio (muted):** all 36 characters in the mastery and wardrobe windows, the TESTING page; every part of the owner bot (floors 45 of 45, self 29 of 29, session 14, gods 18, foes 22, bosses 16; reward 25 of 26, the one was the test's own order: the rung was already 50). Two players, part 15 (the dashboard): all 56 passed on the second run; on the first, two lines about leaving the menu failed while a video was being rendered on the same PC. No script errors. **Not checked:** the turning figure with two players.

**The first promo videos** (three TikToks and a release video, with friends' avatars, jokes and captions) were thrown out by the owner the same night: see the next section.

**On Roblox:** with the owner's word the private game was updated from commit `fbe9908` on 25 December 2026 (place version 25; all 183 scripts read back from Roblox match `src`). It is still PRIVATE. What was there before (version 23, commit `a3f092e`) is in `backups/place-before-2026-12-25` and in the place's own version history. The graphics driver crashed once while Studio was open, before anything was sent; a fresh Studio went through.

## 24 December 2026, night: the films (newest)

The owner's words about the first set: no random characters, "jsut have it miine", no TikTok text, "professional and cinematic". So everything was filmed again.

**In `cover/promo`** (the mp4s are not in git; files ending in `-phone` are smaller copies)
- `supaburb-trailer-coming-soon` and `supaburb-trailer-out-now`: the release trailer, 1:43, wide, cinema shape. The same but for the last line. The second is for the day the game is public.
- `supaburb-teaser-worlds`, `supaburb-teaser-king`, `supaburb-teaser-god-tier`: upright, 25 to 28 s, filmed upright (not cropped out of the wide one).

**The rules they follow** (keep them for the next one)
- Only the owner's own avatar, and the enemies of the game. No other players, no extras, no user names.
- Nothing is written over a picture. The trailer has two short cards on black and the title; the teasers have the title only. No jokes, no captions, no picture of the game's cover.
- 24 pictures a second, one print for all of it (`look` in `cut.py`), a little grain, lamps and a lens with a focus (`F.look` in `tools/film/camera.client.luau`).
- The music is ours, from the game's theme, for an orchestra (`score.py`, `synth.py`). It reads the marks of `edits.py`, so a hit in the music is the cut in the picture. **Only measured, not heard by anybody yet.**
- Nothing has been posted anywhere.

**Learned while filming**
- Never cut film while a copy is open for filming: with the memory full the King's head and torso never finish building, and stay away for that whole visit.
- The King is black against a black sky. He needs lamps of his own (`_G.kl` in `scenes.luau`).
- Companions leave green sparks in the picture; hide them (`scenes.luau`).
- `cut.py`: `**BLEND` for a shot with small lights drifting by (made-up pictures between tear them), `soft=4` for a burst of light that flickers.
- Set the big picture size after the copy has started to play. Set before, the world stayed grey once.

**Checked:** all five films went through `flashes.py` (none over the limit; worst share of the picture 0.19, in the trailer at 76 s) and a loudness measurement (-12.9 to -14.4 LUFS, peaks at or under -1.1 dBFS). Looked at as a sheet of one picture a second, with the King's reveal and the last title at full size. No other players, no captions beyond three title cards and the ending. The older videos are in `backups/film-2026-12-24/old-videos` on this PC.

**Not checked:** how the music sounds to a person; the films on a real phone.

**Remake:** `solo.ps1 film -Film` opens the copy; `tools/film/scenes.luau` has the helpers and every take as it was staged; takes and `offsets.txt` are in `backups/film-2026-12-24/cine`; `score.py <film> x.wav`, then `cut.py <film> <takes> x.wav out.mp4 ["OUT NOW ON ROBLOX"]`; `../trailer/flashes.py` checks for strobing (24 as the last word).
