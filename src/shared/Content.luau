--[[ Hand-authored content pools that sessions draw from. Randomness only picks among these. ]]

local C = {}

-- Title screen wordmark and tagline.
C.TITLE, C.TAGLINE = "SUPABURB", "A CO-OP SESSION FOR 1 TO 4 PLAYERS"

C.LOBBY_SPAWN = Vector3.new(0, 4, 20)
-- The Sburb Gates: four identical pads in a row between the spawn and PLAZA, under signs that face the spawn (99 Nights
-- style). Step on one and pick a mode (server/Pvp). PLAZA, behind them, holds the spirograph and the spectate post.
C.PLAZA = Vector3.new(0, 0, -30)
function C.plazaPad(i) -- 1..4, left to right as seen from the spawn
	return Vector3.new(-21 + (i - 1) * 14, 0, -10)
end
C.GATE_PAD = C.plazaPad(2) -- where the menu's SBURB GATE button puts you
C.DREAMS = Vector3.new(0, 0, 9000) -- server/Dreams builds the Dream Bubbles around this
C.ADVENTURE = Vector3.new(9000, 0, 0) -- server/Adventure: the salamander village on LOWAS
C.LANDS = { lowas = C.ADVENTURE, lolar = Vector3.new(9000, 0, 3000), lohac = Vector3.new(9000, 0, 5800), lofaf = Vector3.new(9000, 0, -3000) } -- and the other three (server/Lands), in the comic's order
C.CREW = Vector3.new(-9000, 0, 0) -- server/Story: the Midnight Crew's back room
C.FELT = Vector3.new(-9000, 0, 3000) -- server/Story: Snowman's table (one per fight, side by side along X)
C.TRAINING = Vector3.new(0, 0, -9000) -- server/Training: Dave and Bro's rooftop
C.GALLERY = Vector3.new(9000, 0, -9000) -- server/Gallery: the Trophy Hall
C.ARCHIVE = Vector3.new(9000, 0, -12000) -- server/Archive: the Ancestor Archive, inside the book in the reading room
C.COURT = Vector3.new(48, 0, -50) -- server/Exiles: the Aimless Renegade's, in the lobby
C.PAGES = Vector3.new(-9000, 0, -12000) -- and the ancestors' own pages (one per fight, side by side along X)

function C.rung(xp)
	return math.min(50, math.floor(math.sqrt((xp or 0) / 40)) + 1)
end
function C.rungXP(rung) -- xp needed to reach `rung`
	return (rung - 1) ^ 2 * 40
end
for r = 2, 50 do -- self-check: exactly rungXP(r) reaches rung r, one XP less does not
	assert(C.rung(C.rungXP(r)) == r and C.rung(C.rungXP(r) - 1) == r - 1, "rung maths broken at " .. r)
end

-- Session grade: a clear starts at 100; slow runs and lost lives cost points.
function C.grade(win, seconds, falls)
	if not win then return "F" end
	local score = 100 - math.max(0, seconds - 480) / 15 - falls * 12
	return score >= 95 and "S" or score >= 80 and "A" or score >= 60 and "B" or "C"
end
assert(C.grade(true, 300, 0) == "S" and C.grade(true, 300, 1) == "A" and C.grade(true, 4000, 5) == "C" and C.grade(false, 1, 0) == "F", "grades")

-- Canon grist types; colours are approximations.
C.grist = {
	{ "Build", "3FA9F5" }, { "Shale", "6B5B7B" }, { "Amber", "FFB03A" }, { "Rust", "A0522D" },
	{ "Chalk", "E8E4D8" }, { "Tar", "2A2A2A" }, { "Garnet", "9B1B30" }, { "Ruby", "E0115F" },
	{ "Amethyst", "9966CC" }, { "Cobalt", "2050C0" }, { "Marble", "D8D0E0" }, { "Mercury", "B0B8C0" },
	{ "Quartz", "F0E8F0" }, { "Uranium", "7CFC00" }, { "Diamond", "B9F2FF" }, { "Gold", "FFD700" },
}

-- Underlings. hp/dmg scale with party size in Runs.
C.enemies = {
	imp = { name = "Imp", hp = 45, dmg = 9, speed = 18, range = 5, windup = 0.35, cd = 1.2, grist = 6, hip = 1.6 },
	ogre = { name = "Ogre", hp = 240, dmg = 26, speed = 11, range = 11, aoe = 12, windup = 1.0, cd = 3, grist = 30, hip = 4.5 },
	basilisk = { name = "Basilisk", hp = 100, dmg = 14, speed = 13, range = 55, ranged = true, windup = 0.6, cd = 2.5, grist = 15, hip = 1.4 },
	lich = { name = "Lich", hp = 140, dmg = 18, speed = 12, range = 45, ranged = true, blink = 7, windup = 0.8, cd = 3, grist = 22, hip = 3 },
	-- The two a session ends with have a turn in the fight (phase: the share of health it comes at, and what the page says; server/Enemies turn).
	-- The Black King plays the board (board: seconds between, how many colours in a row, one more after his turn, warning for the first and for the rest,
	-- seconds between them, times his damage) and then calls the Reckoning: a meteor for everybody every `reck.every` seconds. One that comes down within `reck.near` of
	-- him hurts him by that share of his health and leaves him dazed: "the meteors from the king's own reckoning would be turned against him" (page 4495).
	-- Jack flies through you (stoop: seconds between, passes, warning, speed, how far past you, how wide he is, times his damage, seconds between
	-- passes; [S] Descend, 3840), and after his turn holds up the ring (miles: seconds between, seconds before they come and a stun stops them, how
	-- many, seconds they grow and then stay, speed, how fast they turn, times his damage, seconds before they can hurt the same person again; 6849-6850).
	blackking = { name = "The Black King", hp = 3600, dmg = 34, speed = 12, range = 16, aoe = 18, windup = 1.1, cd = 2.6,
		grist = 600, boss = true, summon = true, board = { every = 13, n = 2, warn = 1.6, again = 1.25, rest = 1, dmg = 0.9 },
		phase = { at = 0.5, big = "The Reckoning", small = "Lead his own meteors onto him" }, reck = { every = 7, near = 9, daze = 2.5, share = 0.03 }, title = "THE BLACK KING", sub = "Dersite monarch, sovereign of the Battlefield", hip = 0 },
	jacknoir = { name = "Jack Noir", hp = 2700, dmg = 22, speed = 26, range = 8, windup = 0.4, cd = 1.4, blink = 4,
		stoop = { every = 9, n = 3, warn = 0.6, speed = 100, past = 14, wide = 4, dmg = 0.9, rest = 0.2 },
		phase = { at = 0.6, big = "The Red Miles", small = "Jump them, or be somewhere else" },
		miles = { every = 15, wait = 1.2, n = 5, grow = 3, stay = 1.2, speed = 26, turn = 1.4, dmg = 0.6, cd = 0.8 },
		grist = 800, boss = true, title = "JACK NOIR", sub = "Archagent of Derse. He has had enough.", hip = 0 },
	-- On top of the eight shots in a ring (server/Enemies lash, rack). `every`: seconds between; `dmg`: times her damage.
	--   lash: her whip, the black inches (3245), aimed at where you stand (how many, seconds of warning and between, how far it reaches, how wide, how long she stands there after).
	--   rack: she breaks, and the seven balls that go in before her roll about the table off its rails (from this share of her health; seconds of warning and
	--   of rolling; their speed at first and size; seconds between two hits on the same person).
	snowman = { name = "Snowman", hp = 2200, dmg = 20, speed = 22, range = 9, windup = 0.5, cd = 1.6, blink = 6, eightball = true,
		lash = { every = 7, n = 3, warn = 0.75, gap = 0.45, reach = 34, wide = 4, dmg = 0.9, rest = 0.9 },
		rack = { every = 16, at = 0.75, warn = 1.2, dur = 6, speed = 30, radius = 1.8, dmg = 0.8, cd = 0.7 },
		grist = 0, boss = true, title = "SNOWMAN", sub = "The Felt's eight ball. Last into the pocket.", hip = 0 },
	-- The Midnight Crew, the trolls' session's Dersite agents: invaders only (Content.invasions). Each has one trick of his own out of the intermission
	-- (server/Enemies wit, bombs, heartbeat, holes). `every`: seconds between; `dmg`: times his damage.
	--   Slick is after the right one-liner, "wait for it... wait for it..." (3193-3195), and then it is one slice for everybody (wit: how many times he
	--   may put it off, how long each is, seconds from the line to the slice, how far it reaches, how fast he follows you meanwhile, how long he stands there after).
	--   Deuce: bombs out of the battledrobe (3092), and one under his hat (3158) that he forgets (bombs: how many, seconds before the first, between them, in the
	--   air and on the floor, their reach; then the hat: seconds, reach, times his damage, how fast he runs about, its share of his health, seconds dazed).
	--   Boxcars: "Your heart is what you're beating" (3121): two rings along the floor with each blow of the axe, jumped together (beat: how many blows,
	--   seconds before the first and between, seconds between the two rings, their speed and reach).
	--   Droog: "Predestined bullet holes are convenient. Gives you something to aim for." (3132). The holes come first, and he shoots where they are (holes:
	--   seconds of warning and of shooting, how wide, how many clean places and how big, seconds between hits on the same person).
	spades = { name = "Spades Slick", hp = 2400, dmg = 22, speed = 26, range = 8, windup = 0.4, cd = 1.3, blink = 4,
		wit = { every = 9, most = 3, beat = 0.75, cue = 0.45, radius = 14, speed = 20, dmg = 1.4, rest = 1.1 },
		grist = 500, boss = true, title = "SPADES SLICK", sub = "Leader of the Midnight Crew. Does his own dirty work.", hip = 0 },
	clubs = { name = "Clubs Deuce", hp = 1300, dmg = 14, speed = 22, range = 6, windup = 0.35, cd = 1.1,
		bombs = { every = 9, n = 3, wait = 0.5, gap = 0.4, fly = 0.6, fuse = 1.1, radius = 8, dmg = 1.2, hat = 2.4, hatRadius = 11, hatDmg = 1.7, hatSpeed = 15, share = 0.06, daze = 2.5 },
		grist = 250, boss = true, title = "CLUBS DEUCE", sub = "The Midnight Crew's littlest. He's trying his best.", hip = 0 },
	hearts = { name = "Hearts Boxcars", hp = 3200, dmg = 30, speed = 16, range = 10, aoe = 10, windup = 0.9, cd = 2.4,
		beat = { every = 10, n = 3, wait = 1, rest = 1.25, gap = 0.18, speed = 30, reach = 42, dmg = 0.7 },
		grist = 500, boss = true, title = "HEARTS BOXCARS", sub = "The Midnight Crew's muscle. Brought his axe.", hip = 0 },
	diamonds = { name = "Diamonds Droog", hp = 2200, dmg = 24, speed = 28, range = 8, windup = 0.35, cd = 1.2, blink = 3,
		holes = { every = 10, warn = 1.8, dur = 1.3, radius = 24, n = 3, clear = 4, dmg = 0.5, cd = 0.45 },
		grist = 450, boss = true, title = "DIAMONDS DROOG", sub = "The Midnight Crew's second. Cold, calm, well dressed.", hip = 0 },
	-- Bro's puppet: barely walks, but every time you look away he is behind you (act 2, pages 2464-2499).
	-- haunt: he is never where you left him, and always behind you (2498-2504). Seconds he lies limp first, how far behind you he turns up, how long you have to
	-- turn round, each time; his reach and times his damage if you don't; seconds dazed and the share of his health it costs him if you do.
	lilcal = { name = "Lil Cal", hp = 1100, dmg = 18, speed = 9, range = 7, windup = 0.5, cd = 1.5, blink = 2.6,
		haunt = { every = 9, limp = 0.6, back = 5, wait = { 1.3, 1.05, 0.85 }, reach = 9, dmg = 1.5, daze = 2.5, share = 0.05 },
		grist = 200, boss = true, title = "LIL CAL", sub = "Bro's puppet. He has been here the whole time.", hip = 0 },
	-- Dirk's rapbots (act 6 act 2, page 6423): one keen and easily broken, one "unbeatable". client/Robots draws them and what they shoot.
	squarewave = { name = "Squarewave", hp = 900, dmg = 12, speed = 20, range = 38, ranged = true, look = "bar", windup = 0.45, cd = 1.6,
		grist = 150, boss = true, title = "SQUAREWAVE", sub = "Dirk's rapbot. He is so ready for this.", hip = 0 },
	sawtooth = { name = "Sawtooth", hp = 3000, dmg = 24, speed = 15, range = 42, ranged = true, barrage = 5, windup = 0.9, cd = 3.2,
		grist = 600, boss = true, title = "SAWTOOTH", sub = "Dirk's other rapbot. Nobody has beaten him yet.", hip = 0 },
	-- Two of the Felt, the mob the Midnight Crew went after (the intermission): client/Felt draws them.
	-- Itchy is fast (zip: seconds between his runs round you); Cans hits people into next week (punch: how hard you are thrown, studs/s).
	itchy = { name = "Itchy", hp = 1200, dmg = 10, speed = 34, range = 6, windup = 0.3, cd = 0.9, zip = 6,
		grist = 250, boss = true, title = "ITCHY", sub = "The Felt's number one. He was here before you were.", hip = 0 },
	cans = { name = "Cans", hp = 3600, dmg = 32, speed = 13, range = 11, windup = 1.0, cd = 2.8, punch = 70,
		grist = 500, boss = true, title = "CANS", sub = "The Felt's fifteen. He hits people into next week.", hip = 0 },
	-- Eggs and Biscuits come as a pair. copies: his timer brings more of him (seconds between, how many at once, seconds they last, and their share of his
	-- health and strength). oven: Biscuits hides in it and bursts out (seconds between, seconds inside, how far it reaches, times his damage).
	eggs = { name = "Eggs", hp = 1900, dmg = 13, speed = 17, range = 7, windup = 0.55, cd = 1.5, copies = { every = 9, max = 4, life = 14, hp = 0.12, dmg = 0.5 },
		grist = 300, boss = true, title = "EGGS", sub = "The Felt's twelve. There is about to be more of him.", hip = 0 },
	biscuits = { name = "Biscuits", hp = 2300, dmg = 22, speed = 11, range = 9, windup = 0.9, cd = 2.4, oven = { every = 10, wait = 2.4, radius = 13, dmg = 1.4 },
		grist = 300, boss = true, title = "BISCUITS", sub = "The Felt's thirteen. He thinks the oven is a time machine.", hip = 0 },
	-- Crowbar bats shots back while his guard is up (guard: seconds between, seconds it lasts, and the share of his strength they come back with): go in close, or
	-- stun him. Hurt Sawbuck and time goes off (skip: each time he loses this much of himself, how far round him it reaches, how many seconds back
	-- everyone lands, and how long it lasts).
	crowbar = { name = "Crowbar", hp = 2600, dmg = 20, speed = 18, range = 9, windup = 0.6, cd = 1.5, guard = { every = 7, hold = 2.6, dmg = 0.8 },
		grist = 400, boss = true, title = "CROWBAR", sub = "The Felt's seven. The one with the plan, and the crowbar.", hip = 0 },
	sawbuck = { name = "Sawbuck", hp = 4000, dmg = 26, speed = 10, range = 10, aoe = 12, windup = 1.0, cd = 2.8, skip = { every = 0.2, radius = 30, back = 3, dur = 1.5 },
		grist = 500, boss = true, title = "SAWBUCK", sub = "The Felt's ten. Hurt him and everybody goes back in time.", hip = 0 },
	-- Clover is lucky (luck: anything that would do `big` or more misses him and costs him a leaf; out of leaves he can be hit by anything until they are
	-- `back`, in seconds; smaller blows were always beneath his luck's notice). riddle: pool balls thrown out in two rings (seconds between, how many, their share of
	-- his strength). Die sticks a pin in his doll and is gone (pins: seconds between, seconds of warning, seconds away, seconds the ring shows where he
	-- will land, how far that reaches, times his damage, and how long he then stands there wondering where he is).
	clover = { name = "Clover", hp = 1500, dmg = 12, speed = 21, range = 32, ranged = true, looks = { "ball1", "ball2", "ball3", "ball5" }, windup = 0.55, cd = 1.7,
		luck = { leaves = 4, big = 19, back = 7 }, riddle = { every = 9, n = 7, dmg = 0.8 },
		grist = 300, boss = true, title = "CLOVER", sub = "The Felt's four. Too lucky for anything big to hit him.", hip = 0 },
	die = { name = "Die", hp = 2400, dmg = 19, speed = 16, range = 9, windup = 0.6, cd = 1.6, pins = { every = 8, wait = 1.2, gone = 1.1, warn = 0.9, radius = 9, dmg = 1.3, daze = 1.8 },
		grist = 350, boss = true, title = "DIE", sub = "The Felt's six. He has a doll, and a pin with your name on it.", hip = 0 },
	-- Fin sees where you are going (ahead: seconds between, how many bites, how far ahead in seconds he looks, how far a bite reaches, times his damage).
	-- Trace follows where you have been (past: seconds between, how long he is on your trail, how many seconds of it there are, how near him it has to
	-- come, times his damage, seconds between blows). Both are server/Enemies foresee and follow.
	fin = { name = "Fin", hp = 2200, dmg = 18, speed = 18, range = 9, windup = 0.55, cd = 1.6, ahead = { every = 8, n = 3, lead = 1, radius = 6, dmg = 1.1 },
		grist = 320, boss = true, title = "FIN", sub = "The Felt's five. He has already seen where you're going.", hip = 0 },
	trace = { name = "Trace", hp = 2000, dmg = 16, speed = 18, range = 8, windup = 0.5, cd = 1.5, past = { every = 10, dur = 6, keep = 2.4, reach = 4, dmg = 1, cd = 1 },
		grist = 320, boss = true, title = "TRACE", sub = "The Felt's three. He knows everywhere you've been.", hip = 0 },
	-- Doze is slow: what you do to him reaches him `late` seconds after (server/Combat), and his one blow is a long time coming.
	-- Stitch sews himself up (mend: seconds between, how long he takes over it, how much of his health it is worth) on an effigy he hangs up beside
	-- him: hurting that hurts him `effigy` times as much, and he gets nothing done while it swings (server/Enemies mend).
	doze = { name = "Doze", hp = 2400, dmg = 40, speed = 5, range = 11, aoe = 13, windup = 2.6, cd = 2.4, late = 2.4,
		grist = 280, boss = true, title = "DOZE", sub = "The Felt's two. Take your time. He does.", hip = 0 },
	stitch = { name = "Stitch", hp = 2300, dmg = 18, speed = 13, range = 8, windup = 0.6, cd = 1.6, mend = { every = 13, dur = 4.5, heal = 0.14 },
		grist = 320, boss = true, title = "STITCH", sub = "The Felt's nine. Tailor. Mind the effigy.", hip = 0 },
	effigy = { name = "Effigy", hp = 100, dmg = 0, speed = 0, range = 0, windup = 1, cd = 1, effigy = 1.75, grist = 0, boss = true, title = "", sub = "", hip = 0 },
	-- Matchsticks goes about by fire (fires: seconds between, how many round you, how many times he comes out of one, warning, how far a swing out of one
	-- reaches, times his damage; how near one burns, and how much). Quarters has no trick to him, only weight (rush: seconds between, warning, speed, how far
	-- past you he goes, how wide he is, times his damage). server/Enemies kindle and rush.
	matchsticks = { name = "Matchsticks", hp = 2600, dmg = 20, speed = 14, range = 10, windup = 0.7, cd = 1.7,
		fires = { every = 11, n = 3, hops = 3, warn = 0.9, radius = 9, dmg = 1.1, near = 3, burn = 0.3 },
		grist = 350, boss = true, title = "MATCHSTICKS", sub = "The Felt's eleven. Fire is just a door to him.", hip = 0 },
	quarters = { name = "Quarters", hp = 3000, dmg = 24, speed = 13, range = 10, aoe = 9, windup = 0.8, cd = 1.9,
		rush = { every = 9, warn = 0.9, speed = 78, past = 14, wide = 5, dmg = 1.25 },
		grist = 340, boss = true, title = "QUARTERS", sub = "The Felt's fourteen. Muscle.", hip = 0 },
	-- Her Imperious Condescension. hurl: she lifts pieces of the ground and throws them (seconds between, how many, seconds before the first, seconds between
	-- throws, seconds in the air, how far each reaches, times her damage). client/Condesce C.wait, C.gap and C.n are the same numbers.
	condesce = { name = "The Condesce", hp = 4200, dmg = 24, speed = 17, range = 11, windup = 0.65, cd = 1.8,
		hurl = { every = 10, n = 4, wait = 1.5, gap = 0.45, fly = 0.9, radius = 7, dmg = 1.1 },
		grist = 700, boss = true, title = "THE CONDESCE", sub = "Empress of Alternia. Earth was next.", hip = 0 },
	-- The ancestors, on their pages in the archive (server/Archive) and nowhere else. `acts`: what each does besides an ordinary blow, and the sources
	-- for it: server/AncestorFights. every: seconds between (late: a longer wait for the first); warn: seconds of warning; dmg: times their damage.
	mindfang = { name = "Mindfang", hp = 2300, dmg = 19, speed = 23, range = 9, windup = 0.45, cd = 1.4, blink = 9,
		acts = { { id = "dice", every = 9, warn = 1.5, dmg = 1 }, { id = "gaze", every = 15, late = 4, warn = 1.9, reach = 70, dmg = 1.2 } },
		grist = 0, boss = true, title = "MARQUISE SPINNERET MINDFANG", sub = "Commander of the Alternian seas, for as long as her luck held.", hip = 0 },
	dualscar = { name = "Dualscar", hp = 2300, dmg = 20, speed = 17, range = 9, windup = 0.55, cd = 1.6,
		acts = { { id = "aim", every = 7.5, n = 3, follow = 0.8, warn = 0.45, gap = 0.3, reach = 84, dmg = 1.2 }, { id = "storm", every = 16, late = 3, rows = 5, warn = 1.2, gap = 0.45, dmg = 0.9 } },
		grist = 0, boss = true, title = "ORPHANER DUALSCAR", sub = "Terror of the seas. Unlucky in love, and in comedy.", hip = 0 },
	redglare = { name = "Redglare", hp = 2200, dmg = 18, speed = 25, range = 8, windup = 0.4, cd = 1.2,
		acts = { { id = "lunge", every = 8, n = 3, warn = 0.55, gap = 0.25, dmg = 0.9 }, { id = "dragon", every = 14, late = 2, n = 3, warn = 1.6, gap = 0.9, dmg = 1.3 } },
		grist = 0, boss = true, title = "NEOPHYTE REDGLARE", sub = "Law on this side, and a dragon on the other.", hip = 0 },
	darkleer = { name = "Darkleer", hp = 2900, dmg = 24, speed = 14, range = 10, windup = 0.7, cd = 1.8,
		acts = { { id = "volley", every = 7, n = 5, sets = 2, fan = 0.24, warn = 0.85, gap = 0.35, reach = 74, dmg = 1 }, { id = "roof", every = 15, late = 3, waves = 4, warn = 1.1, gap = 0.6, dmg = 0.9 } },
		grist = 0, boss = true, title = "THE E%ECUTOR DARKLEER", sub = "He had one order left to carry out, and he couldn't.", hip = 0 },
	highblood = { name = "The Grand Highblood", hp = 3600, dmg = 28, speed = 13, range = 14, aoe = 13, windup = 0.95, cd = 2.2,
		acts = { { id = "honk", every = 9, n = 3, warn = 1, gap = 0.75, speed = 27, reach = 60, dmg = 0.7 }, { id = "terror", every = 17, warn = 3.4, near = 9, dmg = 1.2, rest = 1.6 } },
		grist = 0, boss = true, title = "THE GRAND HIGHBLOOD", sub = "Tell him a joke. Go on.", hip = 0 },
	summoner = { name = "The Summoner", hp = 3000, dmg = 22, speed = 24, range = 11, windup = 0.5, cd = 1.4,
		acts = { { id = "dive", every = 8, n = 2, warn = 1, gap = 0.5, radius = 8, dmg = 1.1 }, { id = "herd", every = 14, late = 2, n = 2, lanes = 7, warn = 1.7, gap = 0.9, dmg = 1.2 } },
		grist = 0, boss = true, title = "THE SUMMONER", sub = "Every beast on the planet came when he called.", hip = 0 },
	-- cuts: flash steps, with Lil Cal left where he was (2736, 2970). He goes through where you are from all sides, adjusts his shades, and only then does it hurt
	-- (seconds before the first, how many, between them, from the last to the hurt, how wide, how far each side of you, times his damage, how long he stands there after).
	bro = { name = "Bro", hp = 1400, dmg = 22, speed = 30, range = 8, windup = 0.35, cd = 1.0, blink = 3,
		cuts = { every = 9, wait = 0.35, n = 5, gap = 0.13, hang = 0.8, wide = 3.4, reach = 20, dmg = 1.3, rest = 1.8 },
		grist = 350, boss = true, title = "BRO", sub = "Guardian strife. Ironic, but not a joke.", hip = 0 },
}

--[[ Floors. mechanic: gust (wind pushes everyone), lava (pools burn), slick (low friction ground),
rain (fog; light pylons buff damage), lowgrav (dream-moon float), none. ]]
C.floors = {
	lowas = { name = "Land of Wind and Shade", ground = "2A3D70", accent = "7FB2FF", mat = "Slate", fog = "1B2540", fogEnd = 360,
		ambient = "5A6A9A", props = "wind", mechanic = "gust", enemies = { imp = 5, basilisk = 2, ogre = 1 },
		grist = { "Build", "Shale", "Cobalt" } },
	lohac = { name = "Land of Heat and Clockwork", ground = "504C4C", accent = "FF6A1F", mat = "SmoothPlastic", fog = "3A1208", fogEnd = 320,
		ambient = "A0503A", props = "clock", mechanic = "lava", enemies = { imp = 4, ogre = 2, lich = 1 },
		grist = { "Rust", "Garnet", "Amber" } },
	lofaf = { name = "Land of Frost and Frogs", ground = "C4D6EA", accent = "6BDB52", mat = "Snow", fog = "C8D8E8", fogEnd = 300,
		ambient = "A8B8D0", props = "frost", mechanic = "slick", enemies = { imp = 5, basilisk = 1, ogre = 1, lich = 1 },
		grist = { "Chalk", "Diamond", "Uranium" } },
	lolar = { name = "Land of Light and Rain", ground = "DFDFF0", accent = "FFC94D", mat = "SmoothPlastic", fog = "1A1A24", fogEnd = 170,
		ambient = "4A4A60", props = "light", mechanic = "rain", enemies = { imp = 4, lich = 2, basilisk = 1 },
		grist = { "Amethyst", "Quartz", "Mercury" } },
	prospit = { name = "Prospit", ground = "D4840E", accent = "FFF2B0", mat = "SmoothPlastic", fog = "FFE9A8", fogEnd = 500,
		ambient = "D8B860", props = "prospit", mechanic = "lowgrav", enemies = { imp = 4, lich = 1, basilisk = 2 },
		grist = { "Gold", "Amber", "Build" } },
	derse = { name = "Derse", ground = "5A2A94", accent = "B07AFF", mat = "SmoothPlastic", fog = "1E0F33", fogEnd = 340,
		ambient = "6A4A9A", props = "derse", mechanic = "lowgrav", enemies = { imp = 3, ogre = 1, lich = 2 },
		grist = { "Amethyst", "Tar", "Shale" } },
	dreambubble = { name = "Dream Bubble", ground = "F9F9FF", accent = "FFFFFF", mat = "SmoothPlastic", fog = "E8D8FF", fogEnd = 260,
		ambient = "C8B8E8", props = "bubble", mechanic = "lowgrav", enemies = {}, grist = { "Quartz" } },
	-- John's house just after entry: the yard on its pillar of rock in the fog, LOWAS's oil seeping in (act 1, pages 2155-2191).
	-- Only imps and an ogre: the first underlings John met there.
	johnhouse = { name = "John's House", ground = "54F764", accent = "36C2F2", mat = "SmoothPlastic", fog = "14141C", fogEnd = 380,
		ambient = "8A8AA0", props = "john", mechanic = "none", enemies = { imp = 6, ogre = 1 }, grist = { "Build", "Shale" } },
	-- Rose's back lawn the night she entered: rain, the forest burning, Mom's wizard statues, Jaspers' tomb (act 2, pages 2294-2313).
	rosehouse = { name = "Rose's House", ground = "8D7171", accent = "B536DA", mat = "SmoothPlastic", fog = "1A1C22", fogEnd = 300,
		ambient = "8A8EA0", props = "rose", mechanic = "none", enemies = { imp = 5, ogre = 1 }, grist = { "Build", "Amethyst" } },
	-- Dave's roof after entry, on its column of girders over the lava (act 4, pages 3545, 3718). Crows on everything.
	daveapt = { name = "Dave's Apartment", ground = "A5988A", accent = "E00707", mat = "SmoothPlastic", fog = "2A0A06", fogEnd = 420,
		ambient = "A07060", props = "dave", mechanic = "none", enemies = { imp = 5, ogre = 2 }, grist = { "Build", "Rust" } },
	-- Jade's island before entry: green hills, the volcano, the frog temple's ruins, Grandpa's tower (act 3, pages 2842-2845).
	jadehouse = { name = "Jade's Island", ground = "8FF512", accent = "4AC925", mat = "SmoothPlastic", fog = "BFE6FF", fogEnd = 700,
		ambient = "C0D8B0", props = "jade", mechanic = "none", enemies = { imp = 4, basilisk = 2 }, grist = { "Build", "Chalk" } },
	-- The alpha kids' homes (act 6). Jane's is John's house generations earlier, in autumn (act6_04129).
	janehouse = { name = "Jane's House", ground = "AF9F6E", accent = "00D5F2", mat = "SmoothPlastic", fog = "E8DCC0", fogEnd = 600,
		ambient = "B0A890", props = "jane", mechanic = "none", enemies = { imp = 5, ogre = 1 }, grist = { "Build", "Cobalt" } },
	-- Jake's island: jungle, vines, pumpkins and Grandma's stone house (act6_04216-04233); the frog temple out in the lagoon.
	jakeisland = { name = "Jake's Island", ground = "563512", accent = "1F9B1F", mat = "SmoothPlastic", fog = "BFE6FF", fogEnd = 650,
		ambient = "8AA080", props = "jake", mechanic = "none", enemies = { imp = 4, ogre = 1, basilisk = 1 }, grist = { "Build", "Uranium" } },
	-- Roxy's world: the carapacians' white city built around the Lalonde house, under a yellow sky (act6_04849-04850).
	roxyhouse = { name = "Roxy's House", ground = "A8A8A8", accent = "FF6FF2", mat = "SmoothPlastic", fog = "F2E6B8", fogEnd = 520,
		ambient = "B0AA98", props = "roxy", mechanic = "none", enemies = { imp = 4, lich = 2 }, grist = { "Build", "Mercury" } },
	-- Dirk's apartment: Dave's block, generations on, on its girders in the sea that covers the world (act6_04840-04841).
	dirkapt = { name = "Dirk's Apartment", ground = "A5988A", accent = "F2A400", mat = "SmoothPlastic", fog = "40C8D8", fogEnd = 520,
		ambient = "80A8B0", props = "dirk", mechanic = "none", enemies = { imp = 4, ogre = 1, basilisk = 1 }, grist = { "Build", "Garnet" } },
	-- Inside it: where PvBots begins (shared/Bots). server/DirkRoom builds it, so there are no props to scatter, and nothing here is on a route.
	dirkroom = { name = "Dirk's Room", ground = "F2F2F4", accent = "F2740A", mat = "SmoothPlastic", fog = "40C8D8", fogEnd = 520,
		ambient = "C8CCD0", props = "dirk", mechanic = "none", enemies = { imp = 1 }, grist = { "Build", "Garnet" } },
	-- The alpha Lands (act 6). Roxy's, the Land of Rays and Sharks, is never shown in the comic, so it isn't built.
	-- Crypts and Helium: grey, night, white trees, giant skeletons; the helium makes everything float (act6_05543).
	locah = { name = "Land of Crypts and Helium", ground = "5A5A60", accent = "00D5F2", mat = "Slate", fog = "3A3A40", fogEnd = 360,
		ambient = "707078", props = "crypts", mechanic = "lowgrav", enemies = { imp = 4, lich = 2, ogre = 1 }, grist = { "Shale", "Marble", "Quartz" } },
	-- Mounds and Xenon: green terraced mounds, red standing stones, xenon lamps that sharpen you (act6_05656, 06205).
	lomax = { name = "Land of Mounds and Xenon", ground = "22742A", accent = "C8E0FF", mat = "SmoothPlastic", fog = "120A20", fogEnd = 360,
		ambient = "405A48", props = "mounds", mechanic = "rain", enemies = { imp = 4, ogre = 1, lich = 1, basilisk = 1 }, grist = { "Uranium", "Garnet", "Build" } },
	-- Tombs and Krypton: a forest of black-green spires under green and orange lightning; gusts howl through (act6_05634).
	lotak = { name = "Land of Tombs and Krypton", ground = "395A58", accent = "3CFF8A", mat = "SmoothPlastic", fog = "0E1E14", fogEnd = 340,
		ambient = "3A5A48", props = "tombs", mechanic = "gust", enemies = { imp = 4, ogre = 2, lich = 1 }, grist = { "Tar", "Uranium", "Garnet" } },
	-- The troll hives on Alternia (act 5 act 1): each troll's home floor.
	-- Karkat: grey hives with red awnings under a purple sky (act5_02004, 02059).
	karkathive = { name = "Karkat's Hive", ground = "3E6B46", accent = "626262", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "5A5060", props = "karkat", mechanic = "none", enemies = { imp = 5, ogre = 1 }, grist = { "Build", "Tar" } },
	-- Aradia: a windmill hive alone on the hills, ruins all round (act5_02239).
	aradiahive = { name = "Aradia's Hive", ground = "105737", accent = "A10000", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "4A6058", props = "aradia", mechanic = "none", enemies = { imp = 4, lich = 1, ogre = 1 }, grist = { "Build", "Garnet" } },
	-- Tavros: ramps all the way up (act5_02171).
	tavroshive = { name = "Tavros's Hive", ground = "42511D", accent = "A15000", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "5A6048", props = "tavros", mechanic = "none", enemies = { imp = 4, ogre = 1, basilisk = 1 }, grist = { "Build", "Amber" } },
	-- Sollux: a hive leaking honey, bees everywhere (act5_02147).
	solluxhive = { name = "Sollux's Hive", ground = "469E18", accent = "A1A100", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "5A5848", props = "sollux", mechanic = "none", enemies = { imp = 5, basilisk = 1 }, grist = { "Build", "Gold" } },
	-- Nepeta: a red cave lit by torches, the shipping wall (act5_02155).
	nepetahive = { name = "Nepeta's Cave", ground = "742E2E", accent = "416600", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "604040", props = "nepeta", mechanic = "none", enemies = { imp = 4, ogre = 1, lich = 1 }, grist = { "Build", "Garnet" } },
	-- Kanaya: a pale hive by the forest, the cocoon beside it (act5_02329).
	kanayahive = { name = "Kanaya's Hive", ground = "5A9842", accent = "008141", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "4A5A50", props = "kanaya", mechanic = "none", enemies = { imp = 4, lich = 2 }, grist = { "Build", "Uranium" } },
	-- Terezi: the treehive in the blue forest, scalemates on ropes (act6_04758).
	terezihive = { name = "Terezi's Hive", ground = "1D6972", accent = "008282", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "5A5A90", props = "terezi", mechanic = "none", enemies = { imp = 4, ogre = 1, basilisk = 1 }, grist = { "Build", "Chalk" } },
	-- Vriska: a black hive on a red crag, webs between the rocks (act5_02205).
	vriskahive = { name = "Vriska's Hive", ground = "936C2E", accent = "005682", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "704040", props = "vriska", mechanic = "none", enemies = { imp = 4, ogre = 1, lich = 1 }, grist = { "Build", "Cobalt" } },
	-- Equius: on the cliff over the chasm, broken robots (act5_02233).
	equiushive = { name = "Equius's Hive", ground = "936C2E", accent = "000056", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "5A5048", props = "equius", mechanic = "none", enemies = { imp = 4, ogre = 2 }, grist = { "Build", "Mercury" } },
	-- Gamzee: by the shore under a purple sky, the sea goat on the sand (act5_02019).
	gamzeehive = { name = "Gamzee's Hive", ground = "695A18", accent = "2B0057", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "6A5A60", props = "gamzee", mechanic = "none", enemies = { imp = 5, ogre = 1 }, grist = { "Build", "Amethyst" } },
	-- Eridan: a wrecked ship on a sand island in a storm (act5_02436).
	eridanhive = { name = "Eridan's Hive", ground = "BF8A3C", accent = "6A006A", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "4A4A58", props = "eridan", mechanic = "gust", enemies = { imp = 4, basilisk = 1, lich = 1 }, grist = { "Build", "Amethyst" } },
	-- Feferi: the coral castle under the sea; everything floats (act5_02435).
	feferihive = { name = "Feferi's Hive", ground = "256C69", accent = "77003C", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "3A6A70", props = "feferi", mechanic = "lowgrav", enemies = { imp = 4, lich = 1, basilisk = 1 }, grist = { "Build", "Ruby" } },
	-- The troll Lands (act 5 act 1). Kanaya's and Eridan's are never named or shown in the comic, so they aren't built.
	-- Karkat's: red ground, black jagged rock, purple haze (act5_02059).
	lopah = { name = "Land of Pulse and Haze", ground = "4B4449", accent = "626262", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "8A5060", props = "pulse", mechanic = "none", enemies = { imp = 4, ogre = 1, lich = 1 }, grist = { "Garnet", "Tar", "Ruby" } },
	-- Aradia's: giant jagged quartz around her chunk of field (act5_02189).
	loqam = { name = "Land of Quartz and Melody", ground = "99FFFF", accent = "A10000", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "8AA8C8", props = "quartz", mechanic = "none", enemies = { imp = 4, lich = 1, basilisk = 1 }, grist = { "Quartz", "Diamond", "Garnet" } },
	-- Tavros's: red sand under a swirling yellow sky; the wind blows (act5_02348).
	losaz = { name = "Land of Sand and Zephyr", ground = "A17418", accent = "A15000", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "C8A070", props = "sand", mechanic = "gust", enemies = { imp = 4, ogre = 1, basilisk = 1 }, grist = { "Amber", "Rust", "Gold" } },
	-- Sollux's: flames and floating brains; the fire burns (act5_02513).
	lobaf = { name = "Land of Brains and Fire", ground = "461D1D", accent = "A1A100", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "8A4030", props = "brains", mechanic = "lava", enemies = { imp = 4, ogre = 1, lich = 1 }, grist = { "Ruby", "Amber", "Gold" } },
	-- Nepeta's: a sugar desert, cat teakettles, stairs of sugar cubes; sugar is slippery (act5_02531).
	lolcat = { name = "Land of Little Cubes and Tea", ground = "F0F0FF", accent = "416600", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "D0D0C0", props = "cubes", mechanic = "slick", enemies = { imp = 5, ogre = 1 }, grist = { "Quartz", "Chalk", "Uranium" } },
	-- Terezi's: green hills under a teal sky of synapses, a stone wall (act5_02522).
	lotaf = { name = "Land of Thought and Flow", ground = "1D8E4E", accent = "008282", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "5A9A8A", props = "thought", mechanic = "none", enemies = { imp = 4, lich = 2 }, grist = { "Chalk", "Uranium", "Cobalt" } },
	-- Vriska's: pink rock islands in a sunset sea, treasure (act5_02372, 02515).
	lomat = { name = "Land of Maps and Treasure", ground = "74870D", accent = "005682", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "C89A8A", props = "maps", mechanic = "none", enemies = { imp = 4, ogre = 1, basilisk = 1 }, grist = { "Gold", "Cobalt", "Amber" } },
	-- Equius's: dark blue rock full of caves, water falling in glowing threads (act5_02277, 02283).
	locas = { name = "Land of Caves and Silence", ground = "006481", accent = "000056", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "4A6A8A", props = "caves", mechanic = "none", enemies = { imp = 4, ogre = 2 }, grist = { "Mercury", "Cobalt", "Tar" } },
	-- Gamzee's: a striped platform, circus balls, tents and blue lamps (act5_02472).
	lotam = { name = "Land of Tents and Mirth", ground = "FF6518", accent = "2B0057", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "9A7AA8", props = "tents", mechanic = "none", enemies = { imp = 5, ogre = 1 }, grist = { "Amethyst", "Amber", "Ruby" } },
	-- Feferi's: her castle in a giant glass bowl on curly grass (act5_02465).
	lodag = { name = "Land of Dew and Glass", ground = "2EB310", accent = "77003C", mat = "SmoothPlastic", fog = "101018", fogEnd = 600,
		ambient = "9AC8B8", props = "dew", mechanic = "none", enemies = { imp = 4, lich = 1, basilisk = 1 }, grist = { "Diamond", "Quartz", "Ruby" } },
	-- The Veil: the belt of meteors before Derse, neutral ground, with the labs on it and hardly any pull (act 4, pages 3667-3678; act4_01768).
	veil = { name = "The Veil", ground = "6E6E74", accent = "9A9AAA", mat = "SmoothPlastic", fog = "000000", fogEnd = 900,
		ambient = "9494A0", props = "veil", mechanic = "lowgrav", enemies = { imp = 4, ogre = 1, lich = 1, basilisk = 1 }, grist = { "Shale", "Uranium", "Mercury" } },
	mesa = { name = "The Beat Mesa", ground = "17141A", accent = "FF3A1A", mat = "SmoothPlastic", fog = "3A0604", fogEnd = 900, -- only to strife on (shared/Duels)
		ambient = "A05040", props = "none", mechanic = "none", enemies = { imp = 1 }, grist = { "Build" } },
	roof = { name = "The Striders' Rooftop", ground = "77706A", accent = "FF8A3C", mat = "Concrete", fog = "E8602A", fogEnd = 700,
		ambient = "C8845E", props = "none", mechanic = "none", enemies = { imp = 1 }, grist = { "Build" } },
	battlefield = { name = "The Battlefield", ground = "F0F0F0", accent = "FFFFFF", mat = "SmoothPlastic", fog = "8FC8F0", fogEnd = 600,
		ambient = "A0C0E0", props = "battlefield", mechanic = "none", enemies = { imp = 1 }, grist = { "Build", "Gold", "Diamond" } },
}
C.lands = { "lowas", "lohac", "lofaf", "lolar", "prospit", "derse" }
C.between = { "veil" } -- also in the draw for a session with no route, but not one of the arenas players duel in (server/Pvp takes C.lands)

--[[ Routes: a kid's own path through the session, home first. Runs picks one when its kid is in the party (or now and
then anyway); otherwise the floors are shuffled from C.lands as before. ]]
C.routes = {
	john = { kid = "john", chance = 0.7, anyone = 0.35, floors = { "johnhouse", "lowas", "prospit", "battlefield" } },
	rose = { kid = "rose", chance = 0.7, anyone = 0.35, floors = { "rosehouse", "lolar", "derse", "battlefield" } },
	dave = { kid = "dave", chance = 0.7, anyone = 0.35, floors = { "daveapt", "lohac", "derse", "battlefield" } },
	jade = { kid = "jade", chance = 0.7, anyone = 0.35, floors = { "jadehouse", "lofaf", "prospit", "battlefield" } },
	-- The alpha kids: home, their Land, the moon they dream on. Roxy's Land is never shown in the comic, so she goes straight to Derse.
	jane = { kid = "jane", chance = 0.7, anyone = 0.35, floors = { "janehouse", "locah", "prospit", "battlefield" } },
	jake = { kid = "jake", chance = 0.7, anyone = 0.35, floors = { "jakeisland", "lomax", "prospit", "battlefield" } },
	roxy = { kid = "roxy", chance = 0.7, anyone = 0.35, floors = { "roxyhouse", "derse", "battlefield" } },
	dirk = { kid = "dirk", chance = 0.7, anyone = 0.35, floors = { "dirkapt", "lotak", "derse", "battlefield" } },
	-- The trolls: hive, Land, then the moon their dreamself was on (page 4405 draws all twelve: Tavros, Karkat, Kanaya, Terezi, Vriska and
	-- Gamzee on Prospit; Nepeta, Equius, Eridan and Feferi on Derse; Sollux on both. Aradia had none left by then, and was raised from Derse's crypt, 5465).
	-- Kanaya and Eridan have no Land: the comic never names or shows theirs. All the trolls hid in the Veil afterwards (4643, 4644), so theirs go through it.
	aradia = { kid = "aradia", chance = 0.7, anyone = 0.35, floors = { "aradiahive", "loqam", "derse", "battlefield" } },
	tavros = { kid = "tavros", chance = 0.7, anyone = 0.35, floors = { "tavroshive", "losaz", "prospit", "battlefield" } },
	sollux = { kid = "sollux", chance = 0.7, anyone = 0.35, floors = { "solluxhive", "lobaf", "prospit", "battlefield" } },
	karkat = { kid = "karkat", chance = 0.7, anyone = 0.35, floors = { "karkathive", "lopah", "prospit", "battlefield" } },
	nepeta = { kid = "nepeta", chance = 0.7, anyone = 0.35, floors = { "nepetahive", "lolcat", "derse", "battlefield" } },
	kanaya = { kid = "kanaya", chance = 0.7, anyone = 0.35, floors = { "kanayahive", "veil", "prospit", "battlefield" } },
	terezi = { kid = "terezi", chance = 0.7, anyone = 0.35, floors = { "terezihive", "lotaf", "prospit", "battlefield" } },
	vriska = { kid = "vriska", chance = 0.7, anyone = 0.35, floors = { "vriskahive", "lomat", "prospit", "battlefield" } },
	equius = { kid = "equius", chance = 0.7, anyone = 0.35, floors = { "equiushive", "locas", "derse", "battlefield" } },
	gamzee = { kid = "gamzee", chance = 0.7, anyone = 0.35, floors = { "gamzeehive", "lotam", "prospit", "battlefield" } },
	eridan = { kid = "eridan", chance = 0.7, anyone = 0.35, floors = { "eridanhive", "veil", "derse", "battlefield" } },
	feferi = { kid = "feferi", chance = 0.7, anyone = 0.35, floors = { "feferihive", "lodag", "derse", "battlefield" } },
}

-- Nobody has seen the Beforus trolls' homes or the guardians' own sessions, so they go where the one they belong to went
C.kin = { damara = "aradia", rufioh = "tavros", mituna = "sollux", kankri = "karkat", meulin = "nepeta", porrim = "kanaya", latula = "terezi", aranea = "vriska", kurloz = "gamzee", horuss = "equius",
	cronus = "eridan", meenah = "feferi", bro = "dave", mom = "rose", grandpa = "jade", dad = "john" }

--[[ Invasions: rare canon visitors who turn up partway through a floor. At most one per session; each has its own odds,
the floors it can happen on and what the party must have done first. Seen and beaten counts are kept in each
profile's Discoveries, so the first meeting is announced once. chance is rolled per floor; hp is a share of a boss's
usual health (an invader is a detour, not the session's boss, so beating it doesn't end the run). ]]
local TROLL_FLOORS, HIVES = {}, {} -- every troll's hive and Land; the hives alone, which are on Alternia
for _, t in { "karkat", "aradia", "tavros", "sollux", "nepeta", "kanaya", "terezi", "vriska", "equius", "gamzee", "eridan", "feferi" } do
	for _, f in C.routes[t].floors do
		if f ~= "prospit" and f ~= "derse" and f ~= "battlefield" and f ~= "veil" then TROLL_FLOORS[f] = true end
		if f:sub(-4) == "hive" then HIVES[f] = true end
	end
end
local ALPHA_FLOORS = {} -- the alpha kids' homes and Lands
for _, k in { "jane", "jake", "roxy", "dirk" } do
	for _, f in C.routes[k].floors do
		if f ~= "prospit" and f ~= "derse" and f ~= "battlefield" then ALPHA_FLOORS[f] = true end
	end
end
C.HIVES, C.TROLL_FLOORS = HIVES, TROLL_FLOORS -- shared/Events
C.invasions = {
	{ id = "jacknoir", enemy = "jacknoir", chance = 0.04, hp = 0.45,
		floors = { johnhouse = true, rosehouse = true, daveapt = true, jadehouse = true, lowas = true, lohac = true, lofaf = true, lolar = true, prospit = true, derse = true },
		need = { clears = "battlefield" }, -- someone in the party has finished a session
		toast = "JACK NOIR is loose on this floor. He doesn't care whose session it is." },
	-- The Midnight Crew were the Dersite agents in the trolls' session (act 5 act 1, pages 4407-4482), so they only turn up there.
	{ id = "spades", enemy = "spades", chance = 0.015, hp = 0.45, floors = TROLL_FLOORS,
		toast = "SPADES SLICK is on this floor. The Midnight Crew's leader does his own dirty work." },
	{ id = "clubs", enemy = "clubs", chance = 0.015, hp = 0.45, floors = TROLL_FLOORS,
		toast = "CLUBS DEUCE has wandered onto this floor. He looks lost. Don't let that fool you." },
	{ id = "hearts", enemy = "hearts", chance = 0.015, hp = 0.45, floors = TROLL_FLOORS,
		toast = "HEARTS BOXCARS is here, and he brought his axe." },
	{ id = "diamonds", enemy = "diamonds", chance = 0.015, hp = 0.45, floors = TROLL_FLOORS,
		toast = "DIAMONDS DROOG has arrived. He already looks bored of you." },
	-- Lil Cal keeps to places the comic puts him: the Striders' two apartments, Dave's Land, and Derse, where his dream self is
	-- (act 4, page 3599). Likelier than the rest because beating him is counted (server/Runs CAL_WINS).
	{ id = "lilcal", enemy = "lilcal", chance = 0.08, hp = 0.45, floors = { daveapt = true, dirkapt = true, lohac = true, derse = true },
		toast = "There is a puppet on this floor. It wasn't there a second ago." },
	-- Dirk's robots live with him. Sawtooth is usually away on tour (page 6423), so he is the rare one. After Lil Cal, so his odds stay as they were.
	{ id = "squarewave", enemy = "squarewave", chance = 0.15, hp = 0.45, floors = { dirkapt = true },
		toast = "SQUAREWAVE wants a rap-off. He will not take no for an answer." },
	{ id = "sawtooth", enemy = "sawtooth", chance = 0.05, hp = 0.45, floors = { dirkapt = true }, need = { clears = "battlefield" },
		toast = "SAWTOOTH is back from his tour. This isn't a friendly visit." },
	-- The Felt's mansion is on Alternia, so they come to the hives and nowhere else. Last in the list, so everyone else's odds stay as they were.
	{ id = "itchy", enemy = "itchy", chance = 0.03, hp = 0.45, floors = HIVES,
		toast = "ITCHY just ran through here. Twice. The Felt's number one is on this floor." },
	{ id = "cans", enemy = "cans", chance = 0.015, hp = 0.45, floors = HIVES, need = { clears = "battlefield" },
		toast = "CANS came in through the wall. There was a door." },
	{ id = "eggs", enemy = "eggs", with = "biscuits", chance = 0.025, hp = 0.35, floors = HIVES, -- a pair: beaten when both are
		title = "EGGS & BISCUITS", sub = "The Felt's twelve and thirteen. One has a timer, the other has an oven.", both = "Eggs and Biscuits",
		toast = "EGGS and BISCUITS are on this floor. Something is about to ring." },
	{ id = "crowbar", enemy = "crowbar", chance = 0.025, hp = 0.45, floors = HIVES,
		toast = "CROWBAR is on this floor. He has a plan, and you aren't in it." },
	{ id = "sawbuck", enemy = "sawbuck", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "SAWBUCK is on this floor. Hitting him is going to cost you some time." },
	{ id = "clover", enemy = "clover", chance = 0.025, hp = 0.45, floors = HIVES,
		toast = "CLOVER is dancing around on this floor. He knows a riddle about you." },
	{ id = "die", enemy = "die", chance = 0.025, hp = 0.45, floors = HIVES,
		toast = "DIE is on this floor. He has a doll of you, more or less." },
	{ id = "fin", enemy = "fin", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "FIN is on this floor. He knew you would be here." },
	{ id = "trace", enemy = "trace", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "TRACE is on this floor. He followed you in." },
	{ id = "doze", enemy = "doze", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "DOZE is on this floor. He set out for it last week." },
	{ id = "stitch", enemy = "stitch", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "STITCH is on this floor. He makes house calls." },
	{ id = "matchsticks", enemy = "matchsticks", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "MATCHSTICKS is on this floor. Something is burning." },
	{ id = "quarters", enemy = "quarters", chance = 0.02, hp = 0.45, floors = HIVES,
		toast = "QUARTERS is on this floor. Mind the furniture." },
	-- The Condesce took the alpha kids' Earth and then came after their session, so she only turns up there. whom: how the message about beating her puts it.
	{ id = "condesce", enemy = "condesce", chance = 0.03, hp = 0.45, floors = ALPHA_FLOORS, need = { clears = "battlefield" }, whom = "her",
		toast = "THE CONDESCE is on this floor. She thinks she owns it. She probably does." },
}

C.objectives = {
	slay = "Defeat %d underlings",
	harvest = "Harvest %d grist",
	gate = "Activate the %d spirograph pylons",
	memories = "Find %d memory fragments",
	boss = "Defeat %s",
}


C.lore = {
	{ id = "sburb", title = "SBURB", text = "A game that doesn't just change the world. It ends it, and asks you to build the next one." },
	{ id = "grist", title = "GRIST", text = "The stuff underlings are made of. Spend it at the Alchemiter to make anything, including a new you." },
	{ id = "godtier", title = "GOD TIER", text = "Die on your Quest Bed while dreaming and you wake as what your title always meant." },
}

-- Where something rolling about a table has got to: dist along dir from p, turned back by the rails half.X and half.Z either side of mid.
local function fold(x, h)
	x = (x + h) % (4 * h)
	return (x > 2 * h and 4 * h - x or x) - h
end
function C.roll(p, dir, dist, mid, half)
	return Vector3.new(mid.X + fold(p.X - mid.X + dir.X * dist, half.X), p.Y, mid.Z + fold(p.Z - mid.Z + dir.Z * dist, half.Z))
end
function C.rolled(speed, dur, t) return speed * (t - 0.375 * t * t / dur) end -- how far in t seconds, slowing down

return C
