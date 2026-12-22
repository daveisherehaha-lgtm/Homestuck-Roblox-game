# SUPABURB: Homestuck on Roblox

**Open:** run `build.ps1`, then open `Homestuck.rbxlx` in Roblox Studio and press Play. (If you use Rojo, `rojo serve` with `default.project.json` works too.)
**Testing in Studio:** press `]` for 20,000 grist and Echeladder rung 12, and `[` (inside a session) to skip to the Battlefield boss (press `[` again there to drop the boss to 5% health). These keys only work in Studio; live servers refuse them.
**Saving:** publish the place and turn on *Game Settings → Security → Enable Studio Access to API Services*. Until then the HUD says progress isn't saving.

## What's in it
- **Lobby** – a checkerboard platform floating in the Medium, with Skaia below and Prospit and Derse on the horizon. It has the Alchemiter (the one place to change character), the Cruxtruder (companions), the Quest Bed (lie on it to ascend whoever you are playing to God Tier), Dave's turntables, grist piled by the machines, the Pesterchum lounge (seats and a live chumroll), the four Sburb Gates in the middle (step on one and the first player on picks the mode: Sburb Session, Adventure, Dream Bubbles, Rooftop Training, 1 v 1, 2 v 2, or free-for-all for 3 or 4; signs show the mode and the count; a spectate post under the spirograph and the seven gates stacked in the sky above). Rooftop Training is Dave and Bro's roof under the spiral sun of [S] Dave: Strife: crows, a radio mast, smuppets, practice imps and strife drills that pay Echeladder XP, 3 captchalogue lore cards and one secret.
- **36 characters, all from the comic**: the beta and alpha kids, the twelve Alternian trolls, the twelve Beforus trolls and the four Guardians (very hard to get), with canon classpects, text colours, strife specibi and troll signs. God Tier exists only for the 10 who reached it there (John, Rose, Dave, Jade, Jane, Roxy, Dirk, Jake, Aradia, Vriska); it adds flight and an Aspect ultimate. Never add invented characters.
- **Boons** – during a session you pick 1 of 3 cards (keys 1/2/3, D-pad or tap; 4 rerolls). You get one at the start, one per gate opened and one per **Prime** (a rare gold-outlined underling). They last for that session.
- **Invaders** – now and then an uninvited boss turns up on a floor: Jack Noir, the Condesce (the alpha kids' homes and Lands), the Midnight Crew (troll routes), Lil Cal, Dirk's rapbots Squarewave and Sawtooth (Dirk's Apartment), and Itchy, Cans, Crowbar, Sawbuck, Clover, Die, Fin, Trace, Doze, Stitch, Matchsticks, Quarters and the pair Eggs and Biscuits of the Felt (troll hives). Beating one for the first time is a Discovery.
- **Trophy Hall** – through the mantelpiece at the edge of the lobby: everyone you have met (a black shape) or beaten (the full moving model), all 36 characters, the documents you have found, and a room behind the fireplace.
- **The Exiles**: the Mayor in Can Town on one side of the lounge, the mail carrier on the other, and a letter that needs carrying between them. The Renegade holds court in the far corner, and the Questant keeps the campfire next to Can Town.
- **Doc Scratch**: an excellent host, in the reading room of the Trophy Hall.
- **Two Denizens**: Typheus, down the old pipe on the Land of Wind and Shade, and Yaldabaoth, behind a door with a keyhole. You can listen to them.
- **Prospit and Derse**: the golden and the purple kingdom, cathedral cities on two small moons, each chained to its planet.
- **Alternia and the Veil**: the twelve trolls' hives under two moons, and the meteor belt with its cloning labs.
- **Upgrades, goals and depths** – nine permanent upgrades bought with grist (Punch Designix), three daily goals plus lifetime milestones with rewards (Totem Lathe), and 8 depths: beat the boss to open the next, with tougher enemies, more grist and more Primes. All the numbers are in `src/shared/Progress.luau`.
- **Combat** – runs on the server. LMB does a 3-hit combo, holding LMB (or V) does a heavy attack, Shift dodges with i-frames, F blocks, and Q/E/R are abilities. The Aspect Vial fills as you deal and take damage, and a full vial pays for your ultimate. The eight kids each have their own attacks: John's bouncing slams, Rose's stitches, Dave's echoes and stopped time, Jade's rifle, Jane's thrown fork, Roxy's stolen nothing, Dirk's flash step, Jake's pistols and fists. So do the twelve Alternian trolls: Karkat gets angrier, Terezi waits and answers, Vriska rolls dice, Kanaya's chainsaw stays in, Aradia leaves a doomed copy, Tavros charges, Sollux lifts, Nepeta pounces, Equius breaks a bow, Gamzee juggles, Eridan holds a grudge, Feferi throws her trident. Ultimates, boss intros and the character showcase all play short cinematics you can skip with any key.
- **Companions** – Nannasprite, Jaspersprite, Davesprite, Becsprite, Salamander and Turtle consorts, and Lil Cal. You can equip 2 at a time, and each one has its own role and personality.
- **Sessions** – each session is 3 random Lands, then the Battlefield. Each Land floor rolls an objective (slay, harvest, or spirograph pylons) and may roll an event (Reckoning meteors, Grist Torrent, or a strife with Bro). There's a 20% chance of a Dream Bubble floor. The final boss is the Black King, or Jack Noir 20% of the time. Your party gets one dream-self life per player, plus one.

- **Opening and main menu** – a 3D checkerboard world built on each player's own screen. The first launch plays the full opening (about 30 seconds, any key skips), later ones a 3 second version; SYSTEM CONFIGURATION has REPLAY OPENING. The menu leads to the character database (locked characters are corrupted files you recover with grist), settings, key mapping and credits. MAIN MENU in the lobby brings you back.
- **Other screens** – profile and inventory, session lobby (ready up to start early), and end-of-session results with a grade. Change the title wordmark with `TITLE` and `TAGLINE` in `src/shared/Content.luau`.
- **Animation** – `src/client/Poses.luau` drives full-body player and boss clips (wind-up, strike, recover) and `src/client/Creatures.luau` drives underling walk cycles, wind-ups, flinches and deaths.

## Character looks
Outfits use real catalog IDs, already filled in `src/shared/Characters.luau` (`outfit` / `gtOutfit`, plus `horns` for trolls). To change a look, swap the IDs there. `Shirt = 0` means "use the canon colours instead".

## How the menu is put together (`src/client`)
- `Menu` – pages and navigation, and the ways in and out of the lobby. `Intro` – the opening. `Database` – the character showcase.
- `MenuWorld` – scenery, lighting, rare events, and the only camera while the menu is open. In Studio, set the `MenuEvent` attribute on Workspace to `meteor`, `stare`, `tile`, `glub`, `eye`, `cal` or `surge` to see an event now.
- `Audio` – music and ambience layers, interface sounds and character themes. `Settings` + `SettingsUI` – the one set of settings and key bindings, saved with the player (`src/shared/Prefs.luau` lists every allowed value).
- `Style` – colours and fonts. `Kit` – glitch text, pixel icons, buttons. `Dolls` – the posed characters.

## Placeholders you should swap
- **Combat sounds** are Roblox's built-in `rbxasset://sounds/*`. Replace the `SND` table in `src/client/FX.luau` with your own uploaded audio. The menu's music and sounds (`src/client/Audio.luau`) are from APM Music and Pro Sound Effects, which Roblox licenses for every experience.
- **Animations** are procedural poses (`src/client/Poses.luau`). Use uploaded animations once you have them.
