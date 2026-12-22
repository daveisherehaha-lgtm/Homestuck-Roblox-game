--[[ How a character fights with their basic attacks. Anyone listed here has their own rhythm, reach and trick; everyone else
still uses the shared numbers in server/Combat (LIGHT, GUN). The server reads the numbers and decides every hit; client/Kits
draws the same moves and reads only what it is sent. Everyone in the roster has an entry.

  John  - the pogo hammer (page 2537: a rhythmic, bouncing combo). Slow, wide and heavy. Press heavy again as he lands and he bounces.
  Dave  - four quick cuts, each echoed a beat later. His heavy stops a foe in time; the blow arrives when time does.
  Rose  - a needle in each hand (page 3712). Threads that reach where a blade can't: two stitch, the third pulls every stitch out.
  Jade  - a marksman: a shot hits harder the further it goes, the last round in the rifle folds space to the nearest foe, and
          her heavy is an aimed shot that follows its target.
  Jane  - a fork as tall as she is. Long thrusts that hurt most at the points, a heave that mends her a little, and she lets
          the fork sail, straight and true (page 9172). It comes back through everyone it went through.
  Roxy  - a laser: every shot goes through the whole line, and each one that lands steals some nothing (page 8193). Her heavy
          makes something of it: perfectly generic objects (8195), one and one more for each piece she holds.
  Dirk  - one clean stroke at a time. Rested, or straight after a flash step (6368), the first is a draw cut: longer and harder.
          His heavy goes through them to the other side, and they find out a moment later.
  Jake  - a pistol in each hand, and fisticuffs (6091, 9414) for anyone who gets close or catches him reloading. His heavy is
          flying through the air shooting two guns at once (6130).
  Karkat   - the more he lands, the angrier he gets: faster and harder, until he misses for a while or lets it all out in one spin.
  Terezi   - she wallops with the cane (3952) and hides the blade. Her heavy waits: she smells an attack coming and answers it.
  Vriska   - the Fluorite Octet (4099, 4171): eight eight-sided dice, and what they roll is what they do. Every number comes up
             once in eight throws, so nobody's luck is bad for long.
  Aradia   - the longest reach of the twelve, and the third crack drags them in. The Maid of Time leaves doomed selves behind (5904):
             her heavy stays where she struck it, and strikes there twice more without her.
  Tavros   - a jousting lance (4015): it wants a run-up. His heavy is the Boy-Skylark's (4067): up, and down point first.
  Sollux   - a psionic of his level has no use for a weapon (3977). Two eyes, two colours, two targets; his heavy picks two up.
  Nepeta   - a hunter (4056): the fastest hands of the twelve, and worst for anyone who can't see her coming. Her heavy is the pounce (5350).
  Kanaya   - a chainsaw (4224). It doesn't hit, it stays in: slow wide cuts that go on hurting whoever they catch.
  Equius   - too strong for anything but fists (4111). Few blows, enormous ones: whoever he hits goes flying into whoever is behind.
             His heavy is the bow he can't draw without breaking (4118); he throws what is left of it.
  Gamzee   - juggling clubs (3918). Every bonk sends one up, and it comes down on them a moment later. His heavy goes round the room.
  Eridan   - Ahab's Crosshairs (5075) and a grudge: each shot in a row at the same foe is worse than the last. Up close, the wand.
  Feferi   - a trident she sometimes throws (4750). Thrust, spin, and a wave that carries them off and does her friends some good.
 The Beforus trolls, from the walkaround games (pages 7163, 7208 and 7298) and what the comic says of them:
  Mituna   - he grinds in and faceplants (7208). Burnt-out psionics jump off every swing to whoever is near; his heavy is the wipe-out.
  Damara   - never without a light (7298). Her wands leave embers that go on burning; the Witch of Time makes all of it burn at once.
  Rufioh   - wings of his own (7298): in, in, and out again on the third. His heavy flies through them and takes them along.
  Kankri   - he has points, and he makes them (7163). Slow, wide, and they stop to listen. His heavy is the lecture, then the whistle (7298).
  Meulin   - claws and other people's love lives (7208). Her third ties a foe to the one nearest: what hurts one hurts both. Then she makes them kiss.
  Porrim   - unhurried, full-width passes. She can switch her glow on and off (7298), and while it is on she bites harder and it does her good.
  Latula   - tricks, and the score for them (7163). Every full combo is worth more than the last until somebody knocks her off it.
  Aranea   - she sees every fault in a person (8478). Each reading opens another, and the 8th 8reaks them. Her heavy is mind control (6826).
  Kurloz   - a mime with his mouth sewn shut (7208). His blows land where there is nothing to be seen, out of arm's reach, without a sound. Then the scream.
  Horuss   - keeps it all in (7298), and it builds up by itself like steam. Machine-steady punches, and a heavy that lets everything out at once.
  Cronus   - the wizard who gave up on it (7208). Idle bolts that find somebody anyway; his heavy barely works until he is in real trouble.
  Meenah   - pokes holes in people (6653), quickly, and takes what falls out (7968). Then: how far she can fork somebody (7851).
 The Guardians, from their fights with their own kids:
  Bro      - never where he was (2736, 2970: flash steps, and Lil Cal wherever he just left). Three cuts from three sides of one foe, ending
             back in front. His heavy leaves Cal standing there, and nobody can look away from Cal.
  Mom      - perfect aim, and the ironic housewife (2277: mopping, with a bucket that has no water in it). Whoever slips on her floor is an easy shot.
  Grandpa  - two flintlocks, so two shots, and then he loads them. The world's greatest big game hunter (2690): the bigger it is the worse it
             goes for it. His heavy is a trap.
  Dad      - artifacts of confection (1989 to 1992). Fists until there is a cake to hand; a face full of it can't hit straight.

A blow:
  dmg, knock (studs/s), stun (s)   what it does          delay   seconds from the press to the hit
  reach [arc]   everyone in front   ring [ahead]   everyone round a point   line, width   everyone along a line
  step          studs moved: up to a foe in front for a light, always for a heavy; negative steps back
  weight        how hard a foe is seen to take it (client/Creatures.flinch): 1 a light hit, 2 a heavy one
  again         the same foes are hit once more: { after, dmg, stop = held still until then, unless it is a rival }
  tip           foes at least `from` studs off (to their near side) take `more`      mend   share of full health a landed blow gives back
  flash         he goes the whole line, and the blow lands `delay` after the press     throw   it flies out and back: { speed, hold, back = damage coming home }
  drop          it falls on the nearest foe near the aim: { more = damage of each extra one, max, every }     leap   { shots, every }: fired from the air
  temper        landing it makes him angrier, up to this much; vent: spends all of that: { dmg, ring } = extra for each step
  guard         held still until an attack arrives, which does nothing and is answered: { dmg, ring, stun, knock }; none came: the blow itself
  die           thrown at the nearest foe near the aim, `ring` round where it lands: { per = damage a pip, eight = one more blow on an 8 }
  grind         it stays in whoever it caught: { n, every, dmg }, the knock comes with the last
  pull          the knock is toward the one striking     behind   extra for a foe facing away, or stunned
  loop          it happens again where it happened: { n, every, dmg }
  twin          one beam each for the two foes nearest the aim, or both for one: { every = seconds between them }
  grab          lifts up to { n } foes for { hold } seconds and drops them: { more = extra if there were two }
  dive          off the ground and onto the nearest foe within range, or `step` ahead: the blow lands as the feet do
  bowl          whoever it throws hurts anyone they hit on the way, by this much
  toss          a club goes up from the first foe hit and falls on them `after` seconds later: { after, dmg, max = in the air at once }
  first         a line that stops at the nearest foe       grudge   { per, max }: extra for each hit in a row on the same foe
  tide          a landed blow gives everyone on her side within `range` this `share` of their health
  snap          it breaks, and half of it is thrown at the nearest foe near the aim, `ring` round where it lands
  ricochet      from foe to foe: { n = hits, range }; with only one to hit, it hits them twice
  blast         everyone in front, thrown back, with no gun needed: usable while the rifle is being loaded
  spear         thrown; it stops in the first foe, then bursts: { speed, after, dmg, ring, knock }
  spark         it jumps from the first foe hit to { n } others within `range`, or back into the same one: { n, range, dmg }
  wreck         a slide as far as the first foe in the way, or the whole line; the blow lands where it ends
  burn          leaves an ember, up to { max } on one foe: { every, n = burns since the last one was left, dmg = each burn for each ember }
  hurry         all the burning still to come on whoever it hits comes now
  haul          flies the whole line and takes along up to { n } foes, then drops them: { n, dmg, ring, stun, knock }
  sermon        a ring round him that hits { n } times, `every` seconds, and holds foes still to hear it: { n, every, last, knock, stun }
  ship          ties the first foe hit to the nearest other within `range` for `dur` seconds: { range, dur, share = of all that hurts one, felt by the other }
  kiss          the pair she tied, wherever they are within the line, thrown together; or the nearest foe, thrown at her
  glow          her light comes on for this long, and her style's `lit` counts while it lasts
  ride          along the whole line, hitting each foe as she passes: { per = extra for each point of score }
  fault         opens { n } faults in whoever it hits, for { dur } seconds; the { max }th breaks them: { n, max, dur, dmg, stun }
  puppet        the nearest foe near the aim does the hitting, to everyone `ring` round them; a rival, a boss or a foe alone, to themself
  seek          a bolt that bends to the foe nearest the aim: { range, cone, speed }; a rival has to be aimed at
  steam         worth this much more for each step of pressure his style's `steam` has let build: { dmg, line, width, knock }
  hope          worth up to { dmg, stun } more, the more hurt he is
  fling         the first foe in the line, stuck and thrown over her shoulder to `back` behind her: { back, dmg, ring, knock, stun }; not a rival or a boss
  blink         he is somewhere else round the nearest foe for each blow of the combo: behind, at the side, in front: { range, cone }
  cal           Lil Cal is left where he stood, and foes `ring` round Cal are held for `dur` while he comes out behind the nearest: { range, cone, ring, dur }
  down          extra for a foe who is stunned or off their feet
  mop           leaves a slippery floor `ring` round a point `ahead`, for `dur`; walking on it is a fall, at most once in `every`: { ahead, ring, dur, dmg, stun, every }
  snare         a trap at the feet of the nearest foe, or `ahead`; it waits `dur` for one of them, and he can have `max` out: { range, cone, ahead, ring, arm, dur, max }
  frost         a face full of cake: they do `less` (a share) for `dur` seconds      splat   a blow to a frosted face frosts everyone `ring` round it: { ring, dmg }
  busy          seconds before anything else can be pressed, where that isn't `delay`
  stitch / unpick   leave a stitch / pull them all: { dmg, per = extra a stitch, range }
gap: seconds between lights. window: how long a combo waits. how: the line the character page shows.
draw: the blow that replaces the first light after `after` seconds without one. fists: { within, gap, light }: used instead of the gun on anyone that close.
steam: { every = seconds a step of pressure takes, max, punch = seconds a landed light saves }: it builds whatever he does, and only the heavy lets it out.
lit: { dmg, mend }: what each light gains while she glows. score: { dmg, max, lose }: each full combo that lands adds a point, worth `dmg` a hit; being hit loses them.
temper: { dmg, gap = what each step adds to a light and takes off the wait, lose = seconds without landing one before it's gone }.
mag, reload: a gun that isn't like the others of its kind. near: { within, more }: extra for a shot that hasn't gone far. big: { from, more }: extra for a boss, or a foe that wide.
wand: the heavy doesn't need the gun, so it doesn't wait for it to load.
run: { speed, dmg }: extra for a light struck while moving at least that fast toward the aim. ]]

local Strikes = {
	john = {
		gap = 0.45, window = 1.1,
		light = {
			{ dmg = 15, knock = 12, ring = 5, ahead = 4.5, delay = 0.17, weight = 1.4, step = 2 }, -- overhead: it lands on the ground in front of him
			{ dmg = 18, knock = 26, reach = 9, arc = -0.1, delay = 0.15, weight = 1.4 }, -- the wide sweep
			{ dmg = 30, knock = 48, ring = 8.5, delay = 0.2, weight = 2, stun = 0.2 }, -- the spin: all round him
		},
		heavy = { -- three bounces. open and close: when the next may be pressed, counted from the landing
			{ dmg = 26, knock = 30, stun = 0.4, ring = 7, ahead = 4, delay = 0.27, weight = 2, step = 4, cd = 1.1 },
			{ dmg = 26, knock = 30, stun = 0.4, ring = 8, ahead = 4, delay = 0.27, weight = 2, step = 5, cd = 1.1 },
			{ dmg = 34, knock = 65, stun = 0.5, ring = 10, ahead = 4, delay = 0.27, weight = 2.6, step = 5, cd = 1.9 },
		},
		bounce = { open = 0.12, close = 0.7 },
		how = "Slow, wide swings. HEAVY slams down: press it again as he lands to bounce, up to three times.",
	},
	dave = {
		gap = 0.22, window = 0.8,
		light = {
			{ dmg = 6, knock = 3, reach = 7.5, delay = 0.06, weight = 0.8, step = 3, again = { after = 0.2, dmg = 2 } },
			{ dmg = 6, knock = 3, reach = 7.5, delay = 0.06, weight = 0.8, step = 3, again = { after = 0.2, dmg = 2 } },
			{ dmg = 9, knock = 4, line = 10, width = 3, delay = 0.06, weight = 1, step = 5, again = { after = 0.2, dmg = 3 } }, -- the thrust
			{ dmg = 13, knock = 35, ring = 7.5, delay = 0.08, weight = 1.5 }, -- the spin
		},
		heavy = { { dmg = 10, knock = 0, stun = 0.3, reach = 9.5, delay = 0.22, weight = 1.2, step = 8, cd = 1.1,
			again = { after = 0.45, dmg = 18, knock = 45, weight = 2, stop = true } } },
		how = "Four fast cuts, each with an echo. HEAVY stops foes in time: the real blow lands a moment later.",
	},
	rose = {
		gap = 0.34, window = 1,
		light = {
			{ dmg = 9, knock = 3, line = 16, width = 2.5, delay = 0.1, weight = 0.9, stitch = true },
			{ dmg = 9, knock = 3, line = 16, width = 2.5, delay = 0.1, weight = 0.9, stitch = true },
			{ dmg = 10, knock = 18, stun = 0.35, line = 16, width = 2.5, delay = 0.3, weight = 1.6, step = -3, unpick = { per = 5, range = 26 } },
		},
		heavy = { { dmg = 28, knock = 30, stun = 0.4, line = 20, width = 4, delay = 0.28, weight = 2, cd = 1.1 } },
		how = "Fights from range. Two threads stitch a foe and the third pulls the stitches out. HEAVY is a beam of light.",
	},
	jade = {
		gap = 0.42, window = 1.1,
		light = { { dmg = 16, knock = 8, weight = 1 } },
		far = { at = 15, to = 45, up = 0.25 }, -- a light shot's damage climbs by this much between these distances
		fold = { dmg = 24, knock = 25, weight = 1.6, range = 60, cone = 0.8 }, -- the last round
		heavy = { { dmg = 40, knock = 55, stun = 0.5, range = 110, delay = 0.45, weight = 2.4, cd = 1.6, track = 0.98 } },
		how = "Shots hit harder from far away, and her last round folds space to a foe. HEAVY is an aimed shot that pierces.",
	},
	jane = {
		gap = 0.42, window = 1.1,
		light = {
			{ dmg = 13, knock = 5, line = 11, width = 3.5, delay = 0.13, weight = 1, step = 2, tip = { from = 5, more = 5 } },
			{ dmg = 13, knock = 5, line = 11, width = 3.5, delay = 0.13, weight = 1, step = 2, tip = { from = 5, more = 5 } },
			{ dmg = 22, knock = 42, stun = 0.25, reach = 9, arc = 0.2, delay = 0.17, weight = 1.7, mend = 0.01 }, -- the heave
		},
		heavy = { { dmg = 26, knock = 6, line = 32, width = 3.5, delay = 0.24, weight = 1.8, cd = 1.5, throw = { speed = 95, hold = 0.14, back = 14 } } },
		how = "Long thrusts that hurt most at the tip of the fork. HEAVY throws it, and it hits again on the way back.",
	},
	roxy = {
		gap = 0.36, window = 1.1,
		light = { { dmg = 14, knock = 5, line = 48, width = 1.5, delay = 0.05, weight = 1, steal = 3 } }, -- steal: the most nothing she can hold
		heavy = { { dmg = 20, knock = 18, stun = 0.35, ring = 6, range = 48, cone = 0.8, ahead = 16, delay = 0.5, weight = 2, cd = 1.6, busy = 0.3,
			drop = { more = 8, max = 3, every = 0.12 } } },
		how = "Her laser goes through everyone and steals nothing, up to three times. HEAVY turns it into cubes and drops them.",
	},
	dirk = {
		gap = 0.48, window = 1.2,
		draw = { after = 1.2, dmg = 26, knock = 20, line = 13, width = 6, delay = 0.16, weight = 1.8, step = 4 },
		light = {
			{ dmg = 17, knock = 5, reach = 9.5, arc = 0.1, delay = 0.18, weight = 1.2, step = 3 },
			{ dmg = 17, knock = 5, reach = 9.5, arc = 0.1, delay = 0.18, weight = 1.2, step = 3 },
			{ dmg = 26, knock = 34, line = 11, width = 6, delay = 0.24, weight = 1.7, step = 3 }, -- the cross
		},
		heavy = { { dmg = 28, knock = 14, stun = 0.4, line = 18, width = 5, delay = 0.46, weight = 2, cd = 1.2, busy = 0.26, flash = true } },
		how = "One clean cut at a time; the first after a rest is stronger. HEAVY flash steps through foes, and they feel it late.",
	},
	jake = {
		gap = 0.24, window = 0.9,
		light = { { dmg = 10, knock = 4, weight = 0.8 }, { dmg = 10, knock = 4, weight = 0.8 } }, -- right hand, left hand
		fists = { within = 4, gap = 0.3, light = {
			{ dmg = 12, knock = 3, reach = 7.5, delay = 0.08, weight = 1, step = 2 },
			{ dmg = 12, knock = 3, reach = 7.5, delay = 0.08, weight = 1, step = 2 },
			{ dmg = 22, knock = 46, stun = 0.2, reach = 7.5, delay = 0.11, weight = 1.8 }, -- the uppercut
		} },
		heavy = { { dmg = 7, knock = 5, weight = 0.9, range = 60, cone = 0.8, delay = 0.12, cd = 1.4, busy = 0.62, step = 15, leap = { shots = 6, every = 0.08 } } },
		how = "Two pistols, and fists for anyone close, even while he reloads. HEAVY leaps the way he is moving, firing both.",
	},
	karkat = {
		gap = 0.34, window = 1,
		temper = { dmg = 1.5, gap = 0.015, lose = 2.5 },
		light = {
			{ dmg = 9, knock = 3, reach = 7.5, delay = 0.09, weight = 0.9, step = 3, temper = 5 },
			{ dmg = 9, knock = 3, reach = 7.5, delay = 0.09, weight = 0.9, step = 3, temper = 5 },
			{ dmg = 15, knock = 22, reach = 8, arc = 0, delay = 0.13, weight = 1.4, step = 2, temper = 5 }, -- the overhead hook
		},
		heavy = { { dmg = 20, knock = 45, stun = 0.4, ring = 7.5, delay = 0.25, weight = 2, cd = 1.2, vent = { dmg = 5, ring = 0.6 } } },
		how = "Every hit he lands makes him angrier: faster and harder. HEAVY is a spin that lets all of it out at once.",
	},
	terezi = {
		gap = 0.3, window = 1,
		light = {
			{ dmg = 10, knock = 4, reach = 8.5, delay = 0.08, weight = 0.9, step = 3 },
			{ dmg = 10, knock = 4, reach = 8.5, delay = 0.08, weight = 0.9, step = 3 },
			{ dmg = 20, knock = 26, line = 12, width = 3, delay = 0.12, weight = 1.5, step = 4 }, -- the blade comes out
		},
		heavy = { { dmg = 26, knock = 40, stun = 0.4, line = 12, width = 4, delay = 0.6, weight = 2, cd = 1.6, guard = { dmg = 44, ring = 10, stun = 0.8, knock = 50 } } },
		how = "Quick raps of the cane, then the hidden blade. HEAVY waits for an attack: it does nothing, and she answers it.",
	},
	vriska = {
		gap = 0.34, window = 1,
		light = { -- 7 to 21, 14 on average
			{ dmg = 5, knock = 5, ring = 2.5, range = 20, cone = 0.8, ahead = 10, delay = 0.3, weight = 1, busy = 0.1, die = { per = 2 } },
			{ dmg = 5, knock = 5, ring = 2.5, range = 20, cone = 0.8, ahead = 10, delay = 0.3, weight = 1, busy = 0.1, die = { per = 2 } },
		},
		heavy = { { dmg = 14, knock = 30, stun = 0.3, ring = 6, range = 26, cone = 0.8, ahead = 13, delay = 0.45, weight = 1.8, cd = 1.4, busy = 0.25, die = { per = 4, eight = 12 } } },
		how = "Throws dice, and the number is the damage. All eight numbers come up in every eight throws. HEAVY is one big die.",
	},
	kanaya = {
		gap = 0.52, window = 1.3,
		light = {
			{ dmg = 10, knock = 6, reach = 9.5, arc = 0, delay = 0.16, weight = 1.2, step = 2, grind = { n = 2, every = 0.1, dmg = 4 } },
			{ dmg = 10, knock = 6, reach = 9.5, arc = 0, delay = 0.16, weight = 1.2, step = 2, grind = { n = 2, every = 0.1, dmg = 4 } },
			{ dmg = 14, knock = 34, reach = 9.5, arc = 0.2, delay = 0.2, weight = 1.6, step = 2, grind = { n = 3, every = 0.1, dmg = 5 } }, -- straight down
		},
		heavy = { { dmg = 10, knock = 50, line = 11, width = 5, delay = 0.24, weight = 1.6, step = 6, cd = 1.8, busy = 1, grind = { n = 6, every = 0.11, dmg = 4, last = 12 } } },
		how = "Slow, wide cuts, and the chainsaw keeps hurting whoever it catches. HEAVY drives it in and holds it there.",
	},
	equius = {
		gap = 0.62, window = 1.4,
		light = {
			{ dmg = 23, knock = 34, reach = 7, arc = 0.35, delay = 0.13, weight = 1.8, step = 3, bowl = 10 },
			{ dmg = 23, knock = 34, reach = 7, arc = 0.35, delay = 0.15, weight = 1.8, step = 8, bowl = 10 }, -- he walks after them
			{ dmg = 40, knock = 95, stun = 0.4, reach = 8.5, arc = 0.2, delay = 0.22, weight = 2.8, step = 8, bowl = 18 },
		},
		heavy = { { dmg = 36, knock = 60, stun = 0.4, ring = 3.5, range = 40, cone = 0.75, ahead = 26, delay = 0.45, weight = 2.4, cd = 1.6, busy = 0.7, snap = true } },
		how = "Slow, huge punches that knock foes into each other. HEAVY draws a bow, breaks it, and throws the pieces.",
	},
	gamzee = {
		gap = 0.5, window = 1.3,
		light = {
			{ dmg = 14, knock = 4, reach = 7, arc = 0.35, delay = 0.15, weight = 1.2, step = 2, toss = { after = 0.9, dmg = 7, max = 3 } },
			{ dmg = 14, knock = 4, reach = 7, arc = 0.35, delay = 0.15, weight = 1.2, step = 2, toss = { after = 0.9, dmg = 7, max = 3 } },
			{ dmg = 18, knock = 26, ring = 6.5, delay = 0.22, weight = 1.6, toss = { after = 0.9, dmg = 7, max = 3 } },
		},
		heavy = { { dmg = 17, knock = 16, stun = 0.3, range = 28, cone = 0.6, delay = 0.26, weight = 1.7, cd = 1.6, busy = 0.5, ricochet = { n = 4, range = 16 } } },
		how = "Lazy bonks, and each one sends a club up that falls on them later. HEAVY bounces a club from foe to foe.",
	},
	eridan = {
		gap = 0.42, window = 1.1, wand = true,
		light = { { dmg = 14, knock = 5, line = 60, width = 2, first = true, delay = 0.05, weight = 1, grudge = { per = 4, max = 3 } } },
		heavy = { { dmg = 26, knock = 70, stun = 0.4, reach = 14, arc = 0.6, delay = 0.24, weight = 2.2, cd = 1.5, busy = 0.4, blast = true } },
		how = "He holds a grudge: every shot in a row at the same foe hurts more. HEAVY is a wand blast that throws them back.",
	},
	feferi = {
		gap = 0.46, window = 1.2,
		light = {
			{ dmg = 15, knock = 5, line = 11, width = 3.5, delay = 0.13, weight = 1.1, step = 2 },
			{ dmg = 14, knock = 8, ring = 8, delay = 0.16, weight = 1.1 },
			{ dmg = 24, knock = 44, line = 18, width = 8, delay = 0.2, weight = 1.7, tide = { share = 0.02, range = 24 } }, -- the wave
		},
		heavy = { { dmg = 22, knock = 4, stun = 0.7, line = 32, width = 3, first = true, delay = 0.24, weight = 1.7, cd = 1.7, busy = 1, spear = { speed = 100, after = 0.4, dmg = 16, ring = 7, knock = 34 } } },
		how = "Thrust, spin, then a wave that also heals nearby allies. HEAVY throws the trident, which bursts where it sticks.",
	},
	aradia = {
		gap = 0.42, window = 1.1,
		light = {
			{ dmg = 12, knock = 4, line = 15, width = 3, delay = 0.17, weight = 1 },
			{ dmg = 12, knock = 4, reach = 13, arc = 0.2, delay = 0.17, weight = 1 },
			{ dmg = 20, knock = 42, line = 17, width = 4, delay = 0.18, weight = 1.6, pull = true }, -- round them, and back
		},
		heavy = { { dmg = 24, knock = 18, stun = 0.3, line = 17, width = 5, delay = 0.3, weight = 1.8, cd = 1.7, busy = 0.4, loop = { n = 2, every = 0.7, dmg = 13 } } },
		how = "Longest reach of the trolls, and the third crack drags foes in. HEAVY leaves a doomed copy that strikes twice more.",
	},
	tavros = {
		gap = 0.44, window = 1.2,
		run = { speed = 12, dmg = 7 },
		light = {
			{ dmg = 12, knock = 6, line = 12, width = 3, delay = 0.13, weight = 1.1, step = 3 },
			{ dmg = 12, knock = 8, reach = 10, arc = 0, delay = 0.13, weight = 1.1, step = 2 },
			{ dmg = 19, knock = 36, line = 14, width = 3.5, delay = 0.17, weight = 1.6, step = 4 },
		},
		heavy = { { dmg = 34, knock = 45, stun = 0.5, ring = 7, ahead = 1.5, range = 24, cone = 0.75, delay = 0.5, weight = 2.2, step = 13, cd = 1.5, dive = 3 } },
		how = "His lance hits harder while he runs at someone. HEAVY leaps up and comes down on them point first.",
	},
	sollux = {
		gap = 0.4, window = 1,
		light = {
			{ dmg = 8, knock = 3, range = 32, cone = 0.75, delay = 0.1, weight = 0.9, busy = 0.12, twin = { every = 0.09 } },
			{ dmg = 8, knock = 3, range = 32, cone = 0.75, delay = 0.1, weight = 0.9, busy = 0.12, twin = { every = 0.09 } },
		},
		heavy = { { dmg = 26, knock = 24, stun = 0.4, ring = 5, range = 32, cone = 0.6, delay = 0.18, weight = 2.2, cd = 1.7, busy = 0.85, grab = { n = 2, hold = 0.55, more = 8 } } },
		how = "Red and blue beams, one each for two foes or both for one. HEAVY lifts two foes and slams them together.",
	},
	nepeta = {
		gap = 0.2, window = 0.8,
		light = {
			{ dmg = 6, knock = 2, reach = 6.5, delay = 0.06, weight = 0.8, step = 3, behind = 4 },
			{ dmg = 6, knock = 2, reach = 6.5, delay = 0.06, weight = 0.8, step = 3, behind = 4 },
			{ dmg = 6, knock = 2, reach = 6.5, delay = 0.06, weight = 0.8, step = 3, behind = 4 },
			{ dmg = 6, knock = 2, reach = 6.5, delay = 0.06, weight = 0.8, step = 3, behind = 4 },
			{ dmg = 13, knock = 26, reach = 7, delay = 0.09, weight = 1.4, step = 3, behind = 6 }, -- both hands
		},
		heavy = { { dmg = 11, knock = 12, stun = 1, ring = 4.5, reach = 8, ahead = 2, range = 24, cone = 0.75, delay = 0.38, weight = 1.7, step = 14, cd = 1.6, busy = 0.7, dive = 2.5,
			grind = { n = 3, every = 0.09, dmg = 5, last = 7 } } },
		how = "The fastest claws. They cut deeper from behind, or while a foe is stunned. HEAVY pounces, and pins whoever it lands on.",
	},
	mituna = {
		gap = 0.42, window = 1.1,
		light = {
			{ dmg = 13, knock = 6, reach = 8, arc = 0, delay = 0.12, weight = 1.1, step = 3, spark = { n = 2, range = 12, dmg = 4 } },
			{ dmg = 13, knock = 6, reach = 8, arc = 0, delay = 0.12, weight = 1.1, step = 3, spark = { n = 2, range = 12, dmg = 4 } },
			{ dmg = 20, knock = 30, reach = 8, delay = 0.16, weight = 1.6, step = 3, spark = { n = 3, range = 14, dmg = 5 } }, -- the board comes down
		},
		heavy = { { dmg = 36, knock = 55, stun = 0.5, ring = 6.5, line = 18, width = 4, delay = 0.34, weight = 2.3, cd = 1.8, busy = 0.85, wreck = true } },
		how = "Swings his board, and stray sparks jump to other foes. HEAVY rides it into the first one in the way and wipes out.",
	},
	damara = {
		gap = 0.38, window = 1.1,
		light = {
			{ dmg = 9, knock = 3, line = 17, width = 3, delay = 0.11, weight = 0.9, burn = { every = 0.5, n = 4, dmg = 3, max = 3 } },
			{ dmg = 9, knock = 3, line = 17, width = 3, delay = 0.11, weight = 0.9, burn = { every = 0.5, n = 4, dmg = 3, max = 3 } },
			{ dmg = 13, knock = 14, line = 17, width = 5, delay = 0.14, weight = 1.2, burn = { every = 0.5, n = 4, dmg = 3, max = 3 } }, -- both wands
		},
		heavy = { { dmg = 16, knock = 20, stun = 0.6, line = 20, width = 7, delay = 0.36, weight = 2, cd = 1.9, busy = 0.45, hurry = true } },
		how = "Her wands leave embers that keep burning, up to three on a foe. HEAVY speeds up time: all of that burn happens at once.",
	},
	rufioh = {
		gap = 0.36, window = 1,
		light = {
			{ dmg = 12, knock = 4, line = 12, width = 3, delay = 0.1, weight = 1, step = 5 },
			{ dmg = 12, knock = 4, line = 12, width = 3, delay = 0.1, weight = 1, step = 5 },
			{ dmg = 21, knock = 26, reach = 11, arc = 0, delay = 0.12, weight = 1.5, step = -9 }, -- one beat of the wings, and he is out of reach
		},
		heavy = { { dmg = 10, line = 20, width = 5, delay = 0.36, weight = 1.2, cd = 1.7, busy = 0.5, haul = { n = 3, dmg = 28, ring = 6, stun = 0.5, knock = 24 } } },
		how = "Two darting jabs, then a sweep that carries him back out of reach. HEAVY flies through foes, picks them up and drops them.",
	},
	kankri = {
		gap = 0.58, window = 1.5,
		light = {
			{ dmg = 20, knock = 4, stun = 0.35, reach = 9, arc = 0, delay = 0.18, weight = 1.4, step = 2 },
			{ dmg = 20, knock = 4, stun = 0.35, reach = 9, arc = 0, delay = 0.18, weight = 1.4, step = 2 },
			{ dmg = 33, knock = 32, stun = 0.4, reach = 9.5, arc = 0.2, delay = 0.22, weight = 1.9, step = 2 }, -- and another thing
		},
		heavy = { { dmg = 5, ring = 10, delay = 0.2, weight = 0.7, cd = 2.4, busy = 1.6, sermon = { n = 6, every = 0.2, last = 18, knock = 46, stun = 0.6 } } },
		how = "Slow, wide points that make foes stop and listen. HEAVY is a lecture that holds everyone near, then blows the whistle.",
	},
	meulin = {
		gap = 0.31, window = 1,
		light = {
			{ dmg = 11, knock = 3, reach = 7.5, delay = 0.08, weight = 0.9, step = 4 },
			{ dmg = 11, knock = 3, reach = 7.5, delay = 0.08, weight = 0.9, step = 4 },
			{ dmg = 18, knock = 8, reach = 8, arc = 0.1, delay = 0.12, weight = 1.4, step = 4, ship = { range = 18, dur = 5, share = 0.4 } },
		},
		heavy = { { dmg = 34, stun = 0.6, line = 20, width = 9, delay = 0.24, weight = 2.1, cd = 1.6, busy = 0.5, kiss = true } },
		how = "Fast claws. The third ties a foe to the nearest other: hurt one and you hurt both. HEAVY throws the pair together.",
	},
	porrim = {
		gap = 0.46, window = 1.3, lit = { dmg = 5, mend = 0.015 },
		light = {
			{ dmg = 17, knock = 6, reach = 9, arc = -0.1, delay = 0.15, weight = 1.3, step = 3 },
			{ dmg = 17, knock = 6, reach = 9, arc = -0.1, delay = 0.15, weight = 1.3, step = 3 },
			{ dmg = 26, knock = 24, reach = 9.5, arc = -0.4, delay = 0.2, weight = 1.8, step = 3 }, -- all the way round
		},
		heavy = { { dmg = 26, knock = 16, stun = 0.7, ring = 10, delay = 0.28, weight = 2, cd = 2.4, busy = 0.42, glow = 4 } },
		how = "Calm, wide cuts with a chainsaw. HEAVY lights her up: it dazes everyone near, and for 4 seconds her cuts hurt more and heal her.",
	},
	latula = {
		gap = 0.36, window = 1.2, score = { dmg = 2, max = 4, lose = 5 },
		light = {
			{ dmg = 12, knock = 4, reach = 8, delay = 0.1, weight = 1, step = 4 },
			{ dmg = 12, knock = 4, reach = 8, delay = 0.1, weight = 1, step = 4 },
			{ dmg = 20, knock = 22, reach = 8.5, arc = 0, delay = 0.16, weight = 1.6, step = 4 }, -- the kickflip
		},
		heavy = { { dmg = 28, knock = 22, stun = 0.3, line = 22, width = 5, delay = 0.34, weight = 2, cd = 1.6, busy = 0.42, ride = { per = 3 } } },
		how = "Each full combo scores, and every point makes her hit harder, up to x4. Getting hit loses it. HEAVY rides straight through foes.",
	},
	aranea = {
		gap = 0.4, window = 1.2,
		light = {
			{ dmg = 10, knock = 3, line = 17, width = 4, first = true, delay = 0.13, weight = 0.9, fault = { n = 1, max = 8, dur = 6, dmg = 48, stun = 0.5 } },
			{ dmg = 10, knock = 3, line = 17, width = 4, first = true, delay = 0.13, weight = 0.9, fault = { n = 1, max = 8, dur = 6, dmg = 48, stun = 0.5 } },
			{ dmg = 14, knock = 10, line = 17, width = 5, first = true, delay = 0.15, weight = 1.2, fault = { n = 2, max = 8, dur = 6, dmg = 48, stun = 0.5 } },
		},
		heavy = { { dmg = 36, knock = 20, stun = 0.6, line = 22, ring = 7, delay = 0.32, weight = 2.1, cd = 1.8, busy = 0.45, puppet = true } },
		how = "Reads a foe from range and opens faults in them; the 8th 8reaks them. HEAVY takes over a foe and has them hit the others.",
	},
	kurloz = {
		gap = 0.48, window = 1.3,
		light = {
			{ dmg = 17, knock = 8, ring = 5, ahead = 8, delay = 0.18, weight = 1.3 },
			{ dmg = 17, knock = 8, ring = 5, ahead = 8, delay = 0.18, weight = 1.3 },
			{ dmg = 27, knock = 26, stun = 0.3, ring = 5.5, ahead = 9, delay = 0.22, weight = 1.8, pull = true }, -- a rope that isn't there, and he pulls it
		},
		heavy = { { dmg = 44, knock = 62, stun = 0.8, ring = 14, delay = 0.55, weight = 2.6, cd = 2.6, busy = 0.8 } },
		how = "Mimed blows that land out of arm's reach, in silence; the third pulls foes in. HEAVY is one scream that throws everyone back.",
	},
	horuss = {
		gap = 0.4, window = 1.1, steam = { every = 0.8, max = 5, punch = 0.4 },
		light = {
			{ dmg = 14, knock = 8, reach = 8, delay = 0.12, weight = 1.2, step = 4 },
			{ dmg = 14, knock = 8, reach = 8, delay = 0.12, weight = 1.2, step = 4 },
			{ dmg = 23, knock = 30, reach = 8.5, delay = 0.16, weight = 1.8, step = 4 },
		},
		heavy = { { dmg = 20, knock = 20, stun = 0.4, line = 10, width = 5, delay = 0.3, weight = 2, cd = 1.2, busy = 0.45, steam = { dmg = 6, line = 3, width = 0.8, knock = 8 } } },
		how = "Steady piston punches. Steam builds up inside him all the time; HEAVY lets it out, stronger and longer the more there is.",
	},
	cronus = {
		gap = 0.42, window = 1.1,
		light = {
			{ dmg = 14, knock = 5, seek = { range = 28, cone = 0.4, speed = 70 }, delay = 0.1, weight = 1 },
			{ dmg = 14, knock = 5, seek = { range = 28, cone = 0.4, speed = 70 }, delay = 0.1, weight = 1 },
			{ dmg = 22, knock = 18, seek = { range = 28, cone = 0.4, speed = 70 }, delay = 0.14, weight = 1.5 },
		},
		heavy = { { dmg = 22, knock = 18, line = 26, width = 6, delay = 0.4, weight = 1.9, cd = 1.7, busy = 0.55, hope = { dmg = 40, stun = 0.7 } } },
		how = "Lazy wand bolts that bend toward foes. HEAVY hardly works at full health; the more hurt he is, the harder his Hope hits.",
	},
	meenah = {
		gap = 0.27, window = 0.9,
		light = {
			{ dmg = 9, knock = 2, line = 10, width = 3.5, delay = 0.08, weight = 0.9, step = 3, mend = 0.005 },
			{ dmg = 9, knock = 2, line = 10, width = 3.5, delay = 0.08, weight = 0.9, step = 3, mend = 0.005 },
			{ dmg = 9, knock = 2, line = 10, width = 3.5, delay = 0.08, weight = 0.9, step = 3, mend = 0.005 },
			{ dmg = 17, knock = 18, line = 11, width = 4, delay = 0.12, weight = 1.5, step = 3, mend = 0.01 },
		},
		heavy = { { dmg = 14, line = 12, width = 4, first = true, delay = 0.2, weight = 1.4, cd = 1.6, busy = 0.7, fling = { back = 12, dmg = 28, ring = 6, knock = 20, stun = 0.6 } } },
		how = "Four quick pokes, each stealing a little life. HEAVY sticks a foe on the fork and throws them over her shoulder.",
	},
	bro = {
		gap = 0.3, window = 0.9,
		light = {
			{ dmg = 11, knock = 2, reach = 6.5, arc = 0.2, delay = 0.1, weight = 0.9, step = 4, blink = { range = 14, cone = 0.6 } },
			{ dmg = 11, knock = 2, reach = 6.5, arc = 0.2, delay = 0.1, weight = 0.9, step = 4, blink = { range = 14, cone = 0.6 } },
			{ dmg = 20, knock = 26, reach = 7, arc = 0.2, delay = 0.12, weight = 1.6, step = 4, blink = { range = 14, cone = 0.6 } },
		},
		heavy = { { dmg = 32, knock = 40, stun = 0.4, reach = 9, arc = 0, delay = 0.4, weight = 2.2, cd = 1.7, cal = { range = 24, cone = 0.7, ring = 9, dur = 1 } } },
		how = "Cuts a foe from behind, from the side, then from the front. HEAVY leaves Lil Cal in his place, and foes can't look away.",
	},
	mom = {
		gap = 0.42, window = 1.1, wand = true,
		light = { { dmg = 17, knock = 5, line = 60, width = 2, first = true, delay = 0.05, weight = 1, down = 10 } },
		heavy = { { dmg = 18, knock = 10, stun = 0.6, ring = 6, ahead = 4.5, delay = 0.3, weight = 1.7, cd = 1.6, busy = 0.5, mop = { ahead = 5, ring = 8, dur = 4.5, dmg = 5, stun = 0.8, every = 1.6 } } },
		how = "Her laser hurts more when a foe is off their feet. HEAVY is the mop: it trips them, and leaves a floor to slip on.",
	},
	grandpa = {
		gap = 0.3, window = 1, wand = true, mag = 2, reload = 1,
		light = { { dmg = 20, knock = 10, weight = 1.3 }, { dmg = 20, knock = 10, weight = 1.3 } }, -- one barrel, then the other
		near = { within = 12, more = 6 },
		big = { from = 3, more = 6 },
		heavy = { { dmg = 24, stun = 1.3, delay = 0.3, weight = 2, cd = 1.8, busy = 0.35, snare = { range = 24, cone = 0.7, ahead = 12, ring = 2.5, arm = 0.15, dur = 12, max = 2 } } },
		how = "Two big shots, then he reloads. They hurt more up close, and on big game. HEAVY sets a trap that holds whoever steps in it.",
	},
	dad = {
		gap = 0.4, window = 1.1,
		light = {
			{ dmg = 14, knock = 3, reach = 7, delay = 0.11, weight = 1.1, step = 3 },
			{ dmg = 14, knock = 3, reach = 7, delay = 0.11, weight = 1.1, step = 3 },
			{ dmg = 26, knock = 50, stun = 0.3, reach = 7.5, arc = 0.3, delay = 0.17, weight = 2, step = 4, splat = { ring = 7, dmg = 8 } }, -- the haymaker
		},
		heavy = { { dmg = 26, knock = 12, stun = 0.4, ring = 6.5, ahead = 4, delay = 0.34, weight = 2, cd = 1.6, frost = { less = 0.4, dur = 4 } } },
		how = "Jab, cross, haymaker. HEAVY is a whole cake: foes covered in it hit weakly, and the haymaker splatters it around.",
	},
}
for id, s in Strikes do
	for _, list in { s.light, s.heavy, s.fists and s.fists.light or {}, { s.draw } } do
		for _, b in list do assert(b.dmg, "a blow with no damage: " .. id) end
	end
	for _, b in s.heavy do assert(b.cd and b.delay, "a heavy needs a cooldown and a delay: " .. id) end
end
return Strikes
