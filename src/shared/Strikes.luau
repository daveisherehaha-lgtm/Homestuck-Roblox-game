--[[ How a character fights with their basic attacks. Anyone listed here has their own rhythm, reach and trick; everyone else
still uses the shared numbers in server/Combat (LIGHT, GUN). The server reads the numbers and decides every hit; client/Kits
draws the same moves and reads only what it is sent. The Beta and Alpha Kids and the Alternian trolls so far.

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
  Kanaya   - a chainsaw (4224). It doesn't hit, it stays in: slow wide cuts that go on hurting whoever they catch.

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
  busy          seconds before anything else can be pressed, where that isn't `delay`
  stitch / unpick   leave a stitch / pull them all: { dmg, per = extra a stitch, range }
gap: seconds between lights. window: how long a combo waits. how: the line the character page shows.
draw: the blow that replaces the first light after `after` seconds without one. fists: { within, gap, light }: used instead of the gun on anyone that close.
temper: { dmg, gap = what each step adds to a light and takes off the wait, lose = seconds without landing one before it's gone }. ]]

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
}
for id, s in Strikes do
	for _, list in { s.light, s.heavy, s.fists and s.fists.light or {}, { s.draw } } do
		for _, b in list do assert(b.dmg, "a blow with no damage: " .. id) end
	end
	for _, b in s.heavy do assert(b.cd and b.delay, "a heavy needs a cooldown and a delay: " .. id) end
end
return Strikes
