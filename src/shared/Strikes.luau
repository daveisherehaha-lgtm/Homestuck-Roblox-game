--[[ How a character fights with their basic attacks. Anyone listed here has their own rhythm, reach and trick; everyone else
still uses the shared numbers in server/Combat (LIGHT, GUN). The server reads the numbers and decides every hit; client/Kits
draws the same moves and reads only what it is sent. The Beta Kids so far.

  John  - the pogo hammer (page 2537: a rhythmic, bouncing combo). Slow, wide and heavy. Press heavy again as he lands and he bounces.
  Dave  - four quick cuts, each echoed a beat later. His heavy stops a foe in time; the blow arrives when time does.
  Rose  - a needle in each hand (page 3712). Threads that reach where a blade can't: two stitch, the third pulls every stitch out.
  Jade  - a marksman: a shot hits harder the further it goes, the last round in the rifle folds space to the nearest foe, and
          her heavy is an aimed shot that follows its target.

A blow:
  dmg, knock (studs/s), stun (s)   what it does          delay   seconds from the press to the hit
  reach [arc]   everyone in front   ring [ahead]   everyone round a point   line, width   everyone along a line
  step          studs moved: up to a foe in front for a light, always for a heavy; negative steps back
  weight        how hard a foe is seen to take it (client/Creatures.flinch): 1 a light hit, 2 a heavy one
  again         the same foes are hit once more: { after, dmg, stop = held still until then, unless it is a rival }
  stitch / unpick   leave a stitch / pull them all: { dmg, per = extra a stitch, range }
gap: seconds between lights. window: how long a combo waits. how: the line the character page shows. ]]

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
}
for id, s in Strikes do
	for _, list in { s.light, s.heavy } do
		for _, b in list do assert(b.dmg, "a blow with no damage: " .. id) end
	end
	for _, b in s.heavy do assert(b.cd and b.delay, "a heavy needs a cooldown and a delay: " .. id) end
end
return Strikes
