--[[ Playable roster. Canon Homestuck characters ONLY: never add an invented one. Classpects, chumhandles, text colours, strife specibi and signs are canon, and
God Tier forms exist only for those who reached God Tier in the comic (John, Rose, Dave, Jade, Jane, Roxy, Dirk, Jake, Aradia, Vriska).
The rest of them get three abilities in their original form instead of an invented GT.
Guardians and Beforus trolls have no chumhandle in the comic, so their plain names are used. The comic rarely names a Beforus troll's strife
specibus either, so theirs follow what they carry or what their Alternian ancestor fought with.
gtGear: the alpha kids' God Tier suits are not in the catalog, so Builders.gear builds them in gearColors { main, dark, accent },
from the pieces each class wears in the comic's art of them ascending (checked 2026-12-20). gtSign: an aspect sign on that suit.

outfit / gtOutfit: classic Shirt/Pants (REAL catalog IDs) put on the player's OWN avatar; gtOutfit is
layered on top in GT. Every ID was looked up in the catalog and its thumbnail checked on 2026-12-18.
Trolls: Quick Dive. John and all God Tier suits: SKAIA NET. Jade: Soup's Madhouse. Dave: Sigma Rizzlers Ohio
Clothing shirt + SKAIA NET pants. Rose: Sillycon Valley shirt (no pants exist). God Tier hoods: Hivebent.
Roxy, Dirk, Jake, Mituna: SKAIA NET. Jane: NYCTO'S CESSPOOL shirt (no pants exist). Bro: AlumxX shirt + SKAIA NET pants.
Pants = 0 means "bare canon-coloured legs"; `group` picks the roster heading (beta kids and trolls need none).
need = { stat, n, text }: a Progress.stat goal that must be met before the character can be bought at all. Guardians are meant to be very hard to get.
horns: troll horn accessories (Archie's UGC Workshop), added to the player's own hats in every form.

Ability kinds (implemented in server/Combat): aoe, projectile, dash, teleport, rewind, buff, heal,
mark, luck, clones, pull, mindcontrol, shrink, chain, zone, barrage. `also` chains a second effect. `ult` = R slot,
paid with a full Aspect Vial instead of a cooldown. ]]

local C = {}

C.order = { "john", "rose", "dave", "jade", "jane", "roxy", "dirk", "jake", "aradia", "vriska", "karkat", "kanaya", "terezi",
	"sollux", "nepeta", "equius", "gamzee", "tavros", "eridan", "feferi",
	"damara", "rufioh", "mituna", "kankri", "meulin", "porrim", "latula", "aranea", "kurloz", "horuss", "cronus", "meenah",
	"bro", "mom", "grandpa", "dad" }

local KID = { skin = "F4F4F4", torso = "1C1C1C", arms = "F4F4F4", legs = "3B3B3B" }
local TROLL = { skin = "C4C4C4", torso = "1C1C1C", arms = "C4C4C4", legs = "2E2E2E" }

local function look(base, over)
	local t = table.clone(base)
	for k, v in over or {} do t[k] = v end
	return t
end

C.list = {
	john = {
		name = "John Egbert", handle = "ectoBiologist", initials = "EB", color = "0715CD",
		classpect = "Heir of Breath", specibus = "Hammerkind", weapon = "hammer", model = "zillyhoo", weaponColor = "C8C8D0",
		bio = "Prankster, Con Air devotee and reluctant leader. The Heir of Breath rides the wind of the Land of Wind and Shade.",
		price = 0, idle = "bouncy", look = KID,
		gtLook = look(KID, { torso = "1E40AF", arms = "1E40AF", legs = "1E40AF" }), gtRung = 6, gtPrice = 2500,
		outfit = { Shirt = 8493753974, Pants = 8493755497 }, gtOutfit = { Shirt = 9360014490, Pants = 9360016333, BackAccessory = "93207901610003" },
		forms = {
			O = { abilities = {
				{ name = "Pogo Slam", kind = "aoe", cd = 6, dmg = 30, radius = 11, front = true, knock = 45,
					desc = "Bounce off the Pogo Hammer and crash down on everything ahead." },
				{ name = "Windy Thing", kind = "aoe", cd = 9, dmg = 14, radius = 16, knock = 90, color = "BFDFFF",
					desc = "John's signature gust. Blasts nearby underlings away." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Breath Gale", kind = "projectile", cd = 5, dmg = 22, speed = 110, range = 90, count = 3,
					spread = 12, radius = 4, pierce = true, knock = 50, color = "7FB2FF",
					desc = "Three razor gusts that pierce through every enemy in a line." },
				{ name = "Zephyr Rush", kind = "dash", cd = 6, dist = 40, dmg = 26, width = 7,
					desc = "Ride the wind forward, carving through anything in the way." },
				{ name = "Windy Thing: Cyclone", kind = "pull", ult = true, dmg = 95, radius = 30, stun = 1.5,
					color = "BFDFFF", title = "HEIR OF BREATH",
					desc = "A cyclone drags every underling in, then hurls them skyward." },
			} },
		},
	},
	rose = {
		name = "Rose Lalonde", handle = "tentacleTherapist", initials = "TT", color = "B536DA",
		classpect = "Seer of Light", specibus = "Needlekind", weapon = "needles", model = "needlewands", weaponColor = "E9E3F0",
		bio = "Writer, knitter and armchair psychoanalyst. The Seer of Light reads the paths that lead to the best outcome.",
		price = 0, idle = "prim", look = look(KID, { legs = "1C1C1C" }),
		gtLook = look(KID, { torso = "F59E0B", arms = "F59E0B", legs = "F59E0B" }), gtRung = 6, gtPrice = 2500,
		outfit = { Shirt = 110585807971915, Pants = 0 }, gtOutfit = { Shirt = 9360067483, Pants = 9360069359, BackAccessory = "130289220525856" },
		forms = {
			O = { abilities = {
				{ name = "Needle Volley", kind = "projectile", cd = 4, dmg = 14, speed = 120, range = 80, count = 4,
					spread = 10, radius = 2.5, color = "B536DA", desc = "Four enchanted knitting needles fired in a fan." },
				{ name = "Seer's Insight", kind = "mark", cd = 12, radius = 30, mult = 1.3, dur = 8,
					desc = "See the paths ahead: nearby enemies take 30% more damage." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Light Lance", kind = "projectile", cd = 5, dmg = 40, speed = 150, range = 110, radius = 5,
					pierce = true, color = "FFC94D", desc = "A spear of pure Light that pierces the whole line." },
				{ name = "Fortune's Favour", kind = "luck", cd = 14, hits = 5, mult = 2,
					desc = "Bend fortune: your next 5 hits are guaranteed double-damage criticals." },
				{ name = "Radiant Revelation", kind = "aoe", ult = true, dmg = 80, radius = 28, stun = 2.5,
					color = "FFC94D", title = "SEER OF LIGHT",
					also = { kind = "luck", hits = 4, mult = 2, party = true, radius = 40 },
					desc = "Blinding radiance stuns the field; every ally's next 4 hits crit." },
			} },
		},
	},
	dave = {
		name = "Dave Strider", handle = "turntechGodhead", initials = "TG", color = "E00707",
		classpect = "Knight of Time", specibus = "Bladekind", weapon = "sword", model = "caledscratch", weaponColor = "D9D9E0",
		bio = "Ironic rapper and turntablist raised on rooftop strifes with Bro. The Knight of Time fights across his own loops.",
		price = 0, idle = "cool", look = KID,
		gtLook = look(KID, { torso = "B91C1C", arms = "B91C1C", legs = "B91C1C" }), gtRung = 6, gtPrice = 2500,
		outfit = { Shirt = 72509394442004, Pants = 7845213321 }, gtOutfit = { Shirt = 9681569645, Pants = 9681573526, BackAccessory = "121931585197621" },
		forms = {
			O = { abilities = {
				{ name = "Flash Step", kind = "dash", cd = 4, dist = 34, dmg = 20, width = 6,
					desc = "Strider flash-step: blink forward and slice everything you pass." },
				{ name = "Caledfwlch Flurry", kind = "aoe", cd = 7, dmg = 11, radius = 10, front = true, hits = 4,
					desc = "Four rapid cuts with the legendary (and extremely breakable) Caledfwlch." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Rewind", kind = "rewind", cd = 14, window = 3,
					desc = "Step back three seconds: your position and health return." },
				{ name = "Temporal Duplicate", kind = "clones", cd = 12, count = 1, dur = 6, dmg = 14, interval = 0.8,
					radius = 10, desc = "A future you arrives from a loop you haven't started yet." },
				{ name = "Stable Time Loop", kind = "clones", ult = true, count = 4, dur = 7, dmg = 16, interval = 0.6,
					radius = 12, title = "KNIGHT OF TIME", also = { kind = "aoe", dmg = 20, radius = 26, stun = 2 },
					desc = "Four time duplicates freeze the field and fight beside you." },
			} },
		},
	},
	jade = {
		name = "Jade Harley", handle = "gardenGnostic", initials = "GG", color = "4AC925",
		classpect = "Witch of Space", specibus = "Riflekind", weapon = "rifle", model = "hunting_rifle", weaponColor = "3A3A3A",
		bio = "Island gardener, physicist and Bec's best friend. The Witch of Space bends size and distance at will.",
		price = 0, idle = "bouncy", look = look(KID, { legs = "2F5D8C" }),
		gtLook = look(KID, { torso = "1C1C1C", arms = "1C1C1C", legs = "1C1C1C" }), gtRung = 6, gtPrice = 2500,
		outfit = { Shirt = 78773511079133, Pants = 87315457644622 }, gtOutfit = { Shirt = 8754772491, Pants = 8744764095, BackAccessory = "99924439012178" },
		forms = {
			O = { abilities = {
				{ name = "Rifle Shot", kind = "projectile", cd = 3, dmg = 34, speed = 220, range = 140, radius = 2,
					color = "4AC925", desc = "One precise, heavy rifle round." },
				{ name = "Spread Fire", kind = "projectile", cd = 7, dmg = 13, speed = 160, range = 70, count = 5,
					spread = 25, radius = 2, color = "4AC925", desc = "Five rounds fanned across the field." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Spatial Shift", kind = "teleport", cd = 5, dist = 35, also = { kind = "aoe", dmg = 24, radius = 10 },
					color = "4AC925", desc = "Fold space to teleport forward, shattering enemies at the landing." },
				{ name = "Scale Warp", kind = "shrink", cd = 14, radius = 24, dur = 7,
					desc = "Shrink nearby enemies: they deal half damage and take 50% more." },
				{ name = "Pocket Dimension", kind = "pull", ult = true, dmg = 110, radius = 34, stun = 2, color = "4AC925",
					title = "WITCH OF SPACE", desc = "Compress the space around you, crushing everything into one point." },
			} },
		},
	},
	aradia = {
		name = "Aradia Megido", handle = "apocalypseArisen", initials = "AA", color = "A10000", sign = "♈",
		classpect = "Maid of Time", specibus = "Whipkind", weapon = "whip", model = "aradia_whip", weaponColor = "5A3A1A",
		bio = "Archaeologist who hears the voices of the dead, and who came back from death cheerful. The Maid of Time.",
		price = 900, idle = "gentle", troll = true, look = TROLL,
		gtLook = look(TROLL, { torso = "B91C1C", arms = "B91C1C", legs = "B91C1C" }), gtRung = 10, gtPrice = 4000,
		outfit = { Shirt = 14547156673, Pants = 14547146778 }, gtOutfit = { Shirt = 7705255459, Pants = 7705260866 }, horns = "118273734839935",
		gtGear = { "hood" }, gearColors = { "B91C1C", "6B0A0A", "FFFFFF" }, -- every God Tier wears the hood; the catalog suit has none
		forms = {
			O = { abilities = {
				{ name = "Whip Lash", kind = "aoe", cd = 4, dmg = 22, radius = 15, front = true,
					desc = "A long-reaching crack of the whip." },
				{ name = "Voices of the Dead", kind = "clones", cd = 14, count = 2, dur = 6, dmg = 10, interval = 1,
					radius = 10, desc = "The dead answer Aradia: two spirits strike around her." },
				{ name = "Temporal Snare", kind = "aoe", ult = true, dmg = 40, radius = 22, stun = 2.5, color = "A10000",
					title = "MAID OF TIME", desc = "Time catches on itself, locking every nearby enemy in place." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Rewind", kind = "rewind", cd = 12, window = 3, desc = "Return to where you were three seconds ago." },
				{ name = "Time Halt", kind = "aoe", cd = 12, dmg = 10, radius = 22, stun = 3, color = "A10000",
					desc = "Stop the clock on everything nearby for three seconds." },
				{ name = "Zero Hour", kind = "aoe", ult = true, dmg = 70, radius = 30, stun = 4, color = "A10000",
					title = "MAID OF TIME", also = { kind = "heal", pct = 0.25, party = true, radius = 40 },
					desc = "Freeze the field and wind your allies' wounds backwards." },
			} },
		},
	},
	vriska = {
		name = "Vriska Serket", handle = "arachnidsGrip", initials = "AG", color = "005682", sign = "♏",
		classpect = "Thief of Light", specibus = "Dicekind", weapon = "dice", model = "fluorite_octet", weaponColor = "1E6FB0",
		bio = "Roleplayer, schemer and gambler armed with the Fluorite Octet. The Thief of Light steals luck for herself.",
		price = 1200, idle = "smug", troll = true, look = TROLL,
		gtLook = look(TROLL, { torso = "F59E0B", arms = "F59E0B", legs = "F59E0B" }), gtRung = 10, gtPrice = 4000,
		outfit = { Shirt = 14686412891, Pants = 14686422494 }, gtOutfit = { Shirt = 0, Pants = 9104459431 }, horns = "82804809704359",
		gtGear = { "hood", "tee" }, gearColors = { "F28C1A", "B34F00", "FFE066" }, gtSign = "☀", -- Thief of Light: orange hood, the sun on the shirt
		forms = {
			O = { abilities = {
				{ name = "Fluorite Octet", kind = "projectile", cd = 5, dmg = 6, dice = true, speed = 130, range = 80,
					count = 8, spread = 30, radius = 2.5, color = "1E6FB0",
					desc = "Roll all eight dice. Each one hits for 1x to 8x. Feeling lucky?" },
				{ name = "Mind Control", kind = "mindcontrol", cd = 18, range = 40, dur = 8,
					desc = "Seize the nearest underling's mind; it fights for you." },
				{ name = "Eight-Ball Gambit", kind = "luck", ult = true, hits = 8, mult = 2.5, title = "THIEF OF LIGHT",
					desc = "Rig the odds: your next 8 hits crit for 2.5x." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Steal Luck", kind = "luck", cd = 10, hits = 4, mult = 2.2,
					also = { kind = "mark", radius = 25, mult = 1.25, dur = 6 },
					desc = "Rob nearby enemies of their fortune and keep it for yourself." },
				{ name = "Mind Control", kind = "mindcontrol", cd = 16, range = 45, dur = 10,
					desc = "Seize the nearest underling's mind for ten seconds." },
				{ name = "Fluorite Jackpot", kind = "projectile", ult = true, dmg = 14, dice = true, count = 16,
					spread = 360, speed = 100, range = 60, radius = 4, pierce = true, color = "FFA500",
					title = "THIEF OF LIGHT", desc = "Sixteen dice burst outward in every direction." },
			} },
		},
	},
	karkat = {
		name = "Karkat Vantas", handle = "carcinoGeneticist", initials = "CG", color = "626262", sign = "♋",
		classpect = "Knight of Blood", specibus = "Sicklekind", weapon = "sickle", model = "sickle", weaponColor = "9A9AA0",
		bio = "The trolls' loud, self-appointed leader, and secretly the one holding them together. The Knight of Blood.",
		price = 700, idle = "slouch", troll = true, look = TROLL, outfit = { Shirt = 14686249701, Pants = 14686269936 }, horns = "78561305480115",
		forms = { O = { abilities = {
			{ name = "Sickle Sweep", kind = "aoe", cd = 5, dmg = 26, radius = 12, knock = 30,
				desc = "A furious full-circle sweep." },
			{ name = "Leader's Tirade", kind = "buff", cd = 16, stat = "dmg", mult = 1.3, dur = 8, party = true, radius = 40,
				desc = "An all-caps tirade that somehow rallies the team: +30% party damage." },
			{ name = "Blood Bond", kind = "heal", ult = true, pct = 0.35, party = true, radius = 40, color = "FF2020",
				title = "KNIGHT OF BLOOD", also = { kind = "buff", stat = "def", mult = 0.7, dur = 8, party = true, radius = 40 },
				desc = "The bonds of the team hold: big party heal and 30% damage reduction." },
		} } },
	},
	kanaya = {
		name = "Kanaya Maryam", handle = "grimAuxiliatrix", initials = "GA", color = "008141", sign = "♍",
		classpect = "Sylph of Space", specibus = "Lipstickkind", weapon = "lipstick", model = "lipstick_chainsaw", weaponColor = "008141",
		bio = "Fashion designer, chainsaw duelist and the trolls' steady caretaker. The Sylph of Space.",
		price = 800, idle = "prim", troll = true, look = TROLL, outfit = { Shirt = 14686380984, Pants = 14686386185 }, horns = "130654921209272",
		forms = { O = { abilities = {
			{ name = "Chainsaw Lipstick", kind = "dash", cd = 5, dist = 24, dmg = 30, width = 7,
				desc = "Rev the chainsaw and rush straight through." },
			{ name = "Sylph's Mending", kind = "heal", cd = 15, pct = 0.2, party = true, radius = 35, color = "6BFFA8",
				desc = "Heal yourself and nearby allies for 20% HP." },
			{ name = "Rainbow Drinker", kind = "buff", ult = true, stat = "lifesteal", mult = 0.3, dur = 10, color = "FFFFFF",
				title = "SYLPH OF SPACE", also = { kind = "aoe", dmg = 50, radius = 20 },
				desc = "Glow with a rainbow drinker's light: 30% lifesteal for ten seconds." },
		} } },
	},
	terezi = {
		name = "Terezi Pyrope", handle = "gallowsCalibrator", initials = "GC", color = "008282", sign = "♎",
		classpect = "Seer of Mind", specibus = "Canekind", weapon = "cane", model = "dragon_cane", weaponColor = "008282",
		bio = "A blind legislacerator in training who smells colour and tastes justice. The Seer of Mind.",
		price = 900, idle = "sniff", troll = true, look = TROLL, outfit = { Shirt = 14686395672, Pants = 14686399125 }, horns = "105587337235660",
		forms = { O = { abilities = {
			{ name = "Dragon Cane Draw", kind = "aoe", cd = 4, dmg = 24, radius = 11, front = true,
				desc = "Draw the blade hidden in the dragon cane." },
			{ name = "Scent of Guilt", kind = "mark", cd = 12, radius = 35, mult = 1.35, dur = 8,
				desc = "Smell out the guilty. Marked enemies take 35% more damage." },
			{ name = "Legislacerator's Verdict", kind = "aoe", ult = true, dmg = 60, radius = 30, execute = 2.5,
				color = "008282", title = "SEER OF MIND",
				desc = "Judgement falls. Deals far more damage the more wounded the guilty are." },
		} } },
	},
	sollux = {
		name = "Sollux Captor", handle = "twinArmageddons", initials = "TA", color = "A1A100", sign = "♊",
		classpect = "Mage of Doom", specibus = "2x3dentKind", weapon = "trident", model = "sollux_2x3dent", weaponColor = "A1A100",
		bio = "A lisping hacker whose psionics can lift a starship, haunted by the voices of the doomed. The Mage of Doom.",
		price = 1000, idle = "slouch", troll = true, look = TROLL, outfit = { Shirt = 14686224757, Pants = 14686233987 }, horns = "74969731570315",
		forms = { O = { abilities = {
			{ name = "Psionic Bolt", kind = "projectile", cd = 3, dmg = 20, speed = 170, range = 100, count = 2, spread = 6,
				radius = 2.5, colors = { "FF3B3B", "3B7BFF" }, desc = "Twin red and blue psionic bolts." },
			{ name = "Psionic Grip", kind = "aoe", cd = 11, dmg = 12, radius = 18, stun = 2, color = "3B7BFF",
				desc = "Lock nearby enemies in psionic force." },
			{ name = "Optic Blast", kind = "projectile", ult = true, dmg = 90, speed = 260, range = 160, radius = 7,
				pierce = true, colors = { "FF3B3B", "3B7BFF" }, title = "MAGE OF DOOM",
				desc = "Unleash everything behind those eyes in one piercing beam." },
		} } },
	},
	nepeta = {
		name = "Nepeta Leijon", handle = "arsenicCatnip", initials = "AC", color = "416600", sign = "♌",
		classpect = "Rogue of Heart", specibus = "Clawkind", weapon = "claws", model = "claw_gloves", weaponColor = "D0D0D8",
		bio = "Cave-dwelling hunter, roleplayer and keeper of the shipping wall. The Rogue of Heart.",
		price = 700, idle = "crouch", troll = true, look = TROLL, outfit = { Shirt = 14686364708, Pants = 14686372354 }, horns = "116323005211913",
		forms = { O = { abilities = {
			{ name = "Pounce", kind = "dash", cd = 4, dist = 28, dmg = 26, width = 6, desc = "A hunter's leap onto prey." },
			{ name = "On the Hunt", kind = "buff", cd = 14, stat = "speed", mult = 1.4, dur = 8,
				also = { kind = "luck", hits = 3, mult = 1.8 }, desc = "Move 40% faster and your next 3 hits crit." },
			{ name = "Claw Frenzy", kind = "aoe", ult = true, dmg = 14, radius = 12, hits = 7, color = "416600",
				title = "ROGUE OF HEART", desc = "Seven savage swipes in a blur." },
		} } },
	},
	equius = {
		name = "Equius Zahhak", handle = "centaursTesticle", initials = "CT", color = "000056", sign = "♐",
		classpect = "Heir of Void", specibus = "Fistkind", weapon = "fist", weaponColor = "000056",
		bio = "A roboticist so strong he breaks every bow he draws, and obsessed with hierarchy. The Heir of Void.",
		price = 1000, idle = "rigid", troll = true, look = TROLL, outfit = { Shirt = 14686441671, Pants = 14686446270 }, horns = "136489704325333",
		forms = { O = { abilities = {
			{ name = "STRONG Punch", kind = "aoe", cd = 5, dmg = 36, radius = 9, front = true, knock = 110,
				desc = "A punch with absolutely no restraint." },
			{ name = "Brute Charge", kind = "dash", cd = 7, dist = 30, dmg = 30, width = 8, knock = 80,
				desc = "Shoulder-charge through the line." },
			{ name = "Seismic Haymaker", kind = "aoe", ult = true, dmg = 120, radius = 24, knock = 140, stun = 1,
				title = "HEIR OF VOID", desc = "Punch the ground hard enough to shake the Land." },
		} } },
	},
	gamzee = {
		name = "Gamzee Makara", handle = "terminallyCapricious", initials = "TC", color = "2B0057", sign = "♑",
		classpect = "Bard of Rage", specibus = "Clubkind", weapon = "clubs", model = "deuce_clubs", weaponColor = "6A2BA8",
		bio = "A laid-back clown and follower of the Mirthful Messiahs. The Bard of Rage, if he ever wakes up.",
		price = 1100, idle = "sway", troll = true, look = TROLL, outfit = { Shirt = 14686451587, Pants = 14686457478 }, horns = "123833444966122",
		forms = { O = { abilities = {
			{ name = "Juggling Clubs", kind = "projectile", cd = 4, dmg = 16, speed = 90, range = 70, count = 3, spread = 18,
				radius = 3, color = "6A2BA8", desc = "Three juggling clubs, thrown hard." },
			{ name = "HONK", kind = "aoe", cd = 10, dmg = 8, radius = 20, stun = 1.5, color = "6A2BA8",
				desc = "HONK. Stuns everything nearby." },
			{ name = "Subjuggulator Rage", kind = "buff", ult = true, stat = "dmg", mult = 1.8, dur = 10, color = "2B0057",
				title = "BARD OF RAGE", also = { kind = "buff", stat = "lifesteal", mult = 0.15, dur = 10 },
				desc = "Sober rage: +80% damage and 15% lifesteal for ten seconds." },
		} } },
	},
	tavros = {
		name = "Tavros Nitram", handle = "adiosToreador", initials = "AT", color = "A15000", sign = "♉",
		classpect = "Page of Breath", specibus = "Lancekind", weapon = "lance", model = "jousting_lance", weaponColor = "A15000",
		bio = "A gentle fan of Pupa Pan who can commune with beasts. The Page of Breath, still finding his courage.",
		price = 700, idle = "gentle", troll = true, look = TROLL, outfit = { Shirt = 14686187033, Pants = 14686193744 }, horns = "127364729218060",
		forms = { O = { abilities = {
			{ name = "Lance Charge", kind = "dash", cd = 5, dist = 32, dmg = 28, width = 6, desc = "A jousting charge." },
			{ name = "Animal Communion", kind = "mindcontrol", cd = 18, range = 40, dur = 7,
				desc = "Talk an underling over to your side. They are beasts, after all." },
			{ name = "Breath Updraft", kind = "aoe", ult = true, dmg = 45, radius = 22, knock = 120, color = "FFE0B0",
				title = "PAGE OF BREATH", desc = "A rising wind throws every nearby enemy away." },
		} } },
	},
	eridan = {
		name = "Eridan Ampora", handle = "caligulasAquarium", initials = "CA", color = "6A006A", sign = "♒",
		classpect = "Prince of Hope", specibus = "Riflekind", weapon = "rifle", model = "ahabs_crosshairs", weaponColor = "6A006A",
		bio = "A self-styled sea prince with Ahab's Crosshairs and a lot of grudges. The Prince of Hope.",
		price = 1200, idle = "smug", troll = true, look = TROLL, outfit = { Shirt = 14686462776, Pants = 14686467200 }, horns = "75485587231108",
		forms = { O = { abilities = {
			{ name = "Science Wand", kind = "projectile", cd = 4, dmg = 22, speed = 160, range = 90, radius = 3,
				color = "6A006A", desc = "A bolt of white science." },
			{ name = "Ahab's Crosshairs", kind = "projectile", cd = 9, dmg = 50, speed = 240, range = 140, radius = 4,
				pierce = true, color = "FFFFFF", desc = "The legendary rifle fires a piercing beam." },
			{ name = "Hopebreaker Beam", kind = "projectile", ult = true, dmg = 140, speed = 300, range = 200, radius = 9,
				pierce = true, color = "FFFFFF", title = "PRINCE OF HOPE",
				desc = "Ahab's Crosshairs at full power. Destroys everything in the line." },
		} } },
	},
	feferi = {
		name = "Feferi Peixes", handle = "cuttlefishCuller", initials = "CC", color = "77003C", sign = "♓",
		classpect = "Witch of Life", specibus = "2x3dentKind", weapon = "trident", model = "psidons_entente", weaponColor = "E0B040",
		bio = "Heiress to the fuchsia throne who keeps her horrorterror lusus fed. The Witch of Life.",
		price = 1100, idle = "prim", troll = true, look = TROLL, outfit = { Shirt = 14686475789, Pants = 14686480514 }, horns = "104100703516887",
		forms = { O = { abilities = {
			{ name = "Trident Thrust", kind = "aoe", cd = 4, dmg = 24, radius = 12, front = true,
				desc = "A heiress's trident thrust." },
			{ name = "Witch's Tide", kind = "heal", cd = 14, pct = 0.22, party = true, radius = 35, color = "FF7AC6",
				desc = "Life flows back: heal yourself and allies for 22% HP." },
			{ name = "Tidal Crash", kind = "aoe", ult = true, dmg = 85, radius = 26, knock = 100, color = "FF7AC6",
				title = "WITCH OF LIFE", also = { kind = "heal", pct = 0.15, party = true, radius = 40 },
				desc = "A crushing wave that also heals your allies." },
		} } },
	},
	---------------------------------------------------------------- the alpha kids
	jane = {
		name = "Jane Crocker", handle = "gutsyGumshoe", initials = "GG", color = "00D5F2", group = "alpha",
		classpect = "Maid of Life", specibus = "Forkkind", weapon = "trident", model = "skaia_war_fork", weaponColor = "D8DCE4",
		bio = "Baker, prankster and heiress to a baked goods empire she really should have asked more questions about. The Maid of Life.",
		price = 900, idle = "prim", look = look(KID, { legs = "4A4A52" }),
		gtLook = look(KID, { torso = "CCC4B5", legs = "F4F4F4" }), gtRung = 9, gtPrice = 3500,
		outfit = { Shirt = 14124540362, Pants = 0 }, gtOutfit = { Shirt = 0, Pants = 0 }, gtGear = { "hood", "tee", "puff", "dress", "tails", "shoes" }, gearColors = { "CCC4B5", "494132", "76C34E" }, -- Maid of Life: khaki dress, dark ragged tails
		forms = {
			O = { abilities = {
				{ name = "Fork in the Road", kind = "aoe", cd = 4, dmg = 24, radius = 12, front = true, knock = 25,
					desc = "A fork the size of a person, used exactly how you would expect." },
				{ name = "Fresh Batch", kind = "heal", cd = 14, pct = 0.18, party = true, radius = 35, color = "FFD9A0",
					desc = "Cake for everyone nearby. Heals you and your allies for 18% HP." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Lifeline", kind = "chain", cd = 6, dmg = 26, jumps = 6, range = 28, stun = 0.4, color = "8BE36A",
					also = { kind = "heal", pct = 0.12, party = true, radius = 40 }, desc = "A thread of Life stings through six enemies and mends your party." },
				{ name = "Second Helping", kind = "zone", cd = 12, dmg = 8, radius = 14, dur = 6, interval = 0.5, heal = 0.025, color = "8BE36A",
					desc = "The ground blooms: allies standing in it heal, enemies wilt." },
				{ name = "Not Today", kind = "heal", ult = true, pct = 0.6, party = true, radius = 60, color = "8BE36A", title = "MAID OF LIFE",
					also = { kind = "aoe", dmg = 70, radius = 30, knock = 60 }, desc = "Life refuses to leave. A huge party heal that blasts everything else back." },
			} },
		},
	},
	roxy = {
		name = "Roxy Lalonde", handle = "tipsyGnostalgic", initials = "TG", color = "FF6FF2", group = "alpha",
		classpect = "Rogue of Void", specibus = "Riflekind", weapon = "rifle", model = "laser_gun", weaponColor = "B84FA8",
		bio = "Hacker, wizard enthusiast and the best friend any of them has. The Rogue of Void takes something out of nothing.",
		price = 900, idle = "smug", look = KID,
		gtLook = look(KID, { torso = "0F2E73", arms = "0F2E73", legs = "001856" }), gtRung = 9, gtPrice = 3500,
		outfit = { Shirt = 10841091455, Pants = 10823917944 }, gtOutfit = { Shirt = 0, Pants = 0 }, gtGear = { "hood", "suit", "pants", "cuffs", "shoes" }, gearColors = { "0F2E73", "001856", "6FA8FF" }, -- Rogue of Void: navy hood and suit, light cuffs
		forms = {
			O = { abilities = {
				{ name = "Wizard Gun", kind = "projectile", cd = 4, dmg = 17, speed = 190, range = 110, count = 3, spread = 8, radius = 2.2,
					color = "FF6FF2", desc = "Three bright rounds, fired with more accuracy than anyone expects." },
				{ name = "Fenestrated Wall", kind = "teleport", cd = 7, dist = 32, also = { kind = "aoe", dmg = 22, radius = 10 }, color = "FF6FF2",
					desc = "Step through one window and out of another, right into the fight." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Out of Sight", kind = "buff", cd = 13, stat = "def", mult = 0.4, dur = 6, color = "3B7FD9",
					also = { kind = "luck", hits = 3, mult = 2 }, desc = "Fade into the Void: take 60% less damage and your next 3 hits crit." },
				{ name = "Something from Nothing", kind = "barrage", cd = 11, dmg = 24, radius = 9, count = 7, interval = 0.16, dur = 1.3, range = 40, color = "FF6FF2",
					desc = "Objects that never existed start existing, very quickly, above your enemies." },
				{ name = "Steal the Void", kind = "pull", ult = true, dmg = 120, radius = 34, stun = 2, color = "3B7FD9", title = "ROGUE OF VOID",
					desc = "Open a hole where the battlefield used to be and close it on everyone inside." },
			} },
		},
	},
	dirk = {
		name = "Dirk Strider", handle = "timaeusTestified", initials = "TT", color = "F2A400", group = "alpha",
		classpect = "Prince of Heart", specibus = "Bladekind", weapon = "sword", model = "ninja_sword", weaponColor = "E6E9F0",
		bio = "Roboticist and swordsman who runs on several versions of himself at once. The Prince of Heart.",
		price = 1000, idle = "cool", look = look(KID, { legs = "2A2A2A" }),
		gtLook = look(KID, { torso = "7A1A33", arms = "7A1A33", legs = "F4F4F4" }), gtRung = 10, gtPrice = 4000,
		outfit = { Shirt = 7816657320, Pants = 7816660390 }, gtOutfit = { Shirt = 0, Pants = 0 }, gtGear = { "hood", "tiara", "suit", "gloves", "culottes", "shoes" }, gearColors = { "7A1A33", "55142A", "FF6FB0" }, gtSign = "♥", -- Prince of Heart: tiara in the hood, culottes, long gloves
		forms = {
			O = { abilities = {
				{ name = "Unbreakable Katana", kind = "dash", cd = 4, dist = 36, dmg = 24, width = 6,
					desc = "One clean line across the field. The sword does not break." },
				{ name = "Auto-Responder", kind = "clones", cd = 13, count = 2, dur = 6, dmg = 11, interval = 0.8, radius = 10, color = "FF3B3B",
					desc = "Your glasses call in two copies of you. They have notes on your form." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Cut the Thread", kind = "aoe", cd = 5, dmg = 26, radius = 13, front = true, execute = 1.8, color = "FF5FA2",
					desc = "Strikes the soul, not the body. Hits harder the weaker the target is." },
				{ name = "Splinter", kind = "clones", cd = 13, count = 3, dur = 7, dmg = 13, interval = 0.7, radius = 11, color = "FF5FA2",
					desc = "Three splinters of yourself step out and join in." },
				{ name = "Heartbreaker", kind = "barrage", ult = true, dmg = 50, radius = 11, count = 16, interval = 0.14, dur = 2.6, range = 50, color = "FF5FA2", title = "PRINCE OF HEART",
					desc = "Sixteen cuts from nowhere, each one aimed at whatever makes them who they are." },
			} },
		},
	},
	jake = {
		name = "Jake English", handle = "golgothasTerror", initials = "GT", color = "1F9400", group = "alpha",
		classpect = "Page of Hope", specibus = "2xPistolkind", weapon = "pistols", model = "berettas", weaponColor = "C9A227",
		bio = "Adventurer, film buff and gentleman of fisticuffs raised on an island that wanted him dead. The Page of Hope.",
		price = 900, idle = "bouncy", look = KID,
		gtLook = look(KID, { torso = "FFC928", legs = "F4F4F4" }), gtRung = 10, gtPrice = 4000,
		outfit = { Shirt = 10026807241, Pants = 10026796453 }, gtOutfit = { Shirt = 0, Pants = 0 }, gtGear = { "hood", "hoodtip", "tee", "shortcape", "belt", "briefs", "boots" }, gearColors = { "FFC928", "E05A16", "FFF3B0" }, -- Page of Hope: pointed hood, short cape, shorts, bare legs
		forms = {
			O = { abilities = {
				{ name = "Twin Pistols", kind = "projectile", cd = 3, dmg = 15, speed = 210, range = 120, count = 2, spread = 4, radius = 2.2, color = "8BE36A",
					desc = "Both barrels, straight ahead, with tremendous enthusiasm." },
				{ name = "Fisticuffs", kind = "aoe", cd = 7, dmg = 10, radius = 10, front = true, hits = 4, knock = 12,
					desc = "Put up your dukes. Four quick punches." },
			} },
			GT = { flight = true, abilities = {
				{ name = "Believe", kind = "buff", cd = 14, stat = "dmg", mult = 1.35, dur = 8, party = true, radius = 45, color = "FFE98A",
					desc = "It turns out believing in people is a weapon. +35% party damage." },
				{ name = "Hope Splitter", kind = "projectile", cd = 5, dmg = 48, speed = 170, range = 130, radius = 5, pierce = true, knock = 40, color = "FFE98A",
					desc = "A beam of white and gold that runs through the whole line." },
				{ name = "Hope Field", kind = "zone", ult = true, dmg = 28, radius = 32, dur = 7, interval = 0.4, heal = 0.02, color = "FFE98A", title = "PAGE OF HOPE",
					desc = "An enormous field of Hope nobody can switch off, including you." },
			} },
		},
	},
	---------------------------------------------------------------- Bro and Mituna
	bro = {
		name = "Bro Strider", handle = "Bro", initials = "BRO", color = "E8720C", group = "guardian",
		classpect = "Guardian", specibus = "Bladekind", weapon = "sword", model = "unbreakable_katana", weaponColor = "B8BCC8",
		bio = "Puppeteer, web entrepreneur and the fastest thing on any roof in Texas. Dave's guardian, and not an easy one to have.",
		price = 15000, need = { stat = "wins", n = 10, text = "Win 10 sessions" }, idle = "cool", look = look(KID, { torso = "F0F0F0", legs = "2A2A2A" }), outfit = { Shirt = 8198980612, Pants = 7816660390 },
		forms = { O = { abilities = {
			{ name = "Flash Step", kind = "dash", cd = 4, dist = 42, dmg = 26, width = 6,
				desc = "You were there. Now you are over here, and they are in two pieces." },
			{ name = "Smuppet Storm", kind = "projectile", cd = 7, dmg = 12, speed = 120, range = 70, count = 7, spread = 40, radius = 3, knock = 25, colors = { "FF7AC6", "5CC8F2", "FFD447" },
				desc = "Seven plush puppets, thrown hard. Nobody wants to be hit by one." },
			{ name = "Rooftop Strife", kind = "aoe", ult = true, dmg = 24, radius = 18, hits = 7, color = "FF9A3D", title = "GUARDIAN",
				desc = "A lesson taught at full speed: seven cuts from every side." },
		} } },
	},
	mituna = {
		name = "Mituna Captor", handle = "Mituna", initials = "MC", color = "A1A100", sign = "♊", group = "beforus",
		classpect = "Heir of Doom", specibus = "Psionics", weapon = "board", model = "psionics", weaponColor = "F2D600",
		bio = "Beforus's loudest skater. He burned out his own psionics saving his friends, and nobody can remember from what.",
		price = 1300, idle = "sway", troll = true, look = TROLL, outfit = { Shirt = 9680564923, Pants = 9680566677 }, horns = "74969731570315",
		forms = { O = { abilities = {
			{ name = "Kickflip", kind = "dash", cd = 4, dist = 34, dmg = 24, width = 7, knock = 45,
				desc = "Straight through them, board first." },
			{ name = "Short Circuit", kind = "chain", cd = 6, dmg = 22, jumps = 6, range = 26, stun = 0.4, color = "FFE34D",
				desc = "A stray psionic spark that jumps between six enemies and stuns each one." },
			{ name = "Burnout", kind = "barrage", ult = true, dmg = 46, radius = 12, count = 18, interval = 0.15, dur = 3, range = 50, color = "FFE34D", title = "HEIR OF DOOM",
				also = { kind = "aoe", dmg = 60, radius = 26, stun = 1.5 }, desc = "Everything he has left, all at once, the way he did it the first time." },
		} } },
	},
	---------------------------------------------------------------- the rest of the Beforus trolls (the dancestors)
	damara = {
		name = "Damara Megido", handle = "Damara", initials = "DM", color = "A10000", sign = "♈", group = "beforus",
		classpect = "Witch of Time", specibus = "Wands", weapon = "needles", model = "damara_wand", weaponColor = "E0343F",
		bio = "Quiet until she isn't. Speaks in a language the others never bothered to learn, and has been angry about it for a very long time.",
		price = 1500, idle = "slouch", troll = true, look = TROLL, outfit = { Shirt = 8490027864, Pants = 8489937164 }, horns = "118273734839935",
		forms = { O = { abilities = {
			{ name = "Twin Wands", kind = "projectile", cd = 4, dmg = 18, speed = 150, range = 95, count = 2, spread = 6, radius = 2.6, color = "FF4B4B",
				desc = "Two bolts of red light, thrown without looking up." },
			{ name = "Wind It Back", kind = "rewind", cd = 13, window = 3, desc = "Undo the last three seconds. Only yours." },
			{ name = "Slow Burn", kind = "zone", ult = true, dmg = 26, radius = 28, dur = 6, interval = 0.4, color = "A10000", title = "WITCH OF TIME",
				also = { kind = "aoe", dmg = 30, radius = 28, stun = 2.5 }, desc = "Time stops around her, and then it starts to smoulder." },
		} } },
	},
	rufioh = {
		name = "Rufioh Nitram", handle = "Rufioh", initials = "RN", color = "A15000", sign = "♉", group = "beforus",
		classpect = "Rogue of Breath", specibus = "Lancekind", weapon = "lance", model = "rufioh_lance", weaponColor = "C96A1A",
		bio = "Red mohawk, big wings and an easy smile. Everybody likes him, and he has no idea how to tell any of them no.",
		price = 1500, idle = "cool", troll = true, look = TROLL, outfit = { Shirt = 85429842892509, Pants = 11326595766 }, horns = "127364729218060",
		forms = { O = { abilities = {
			{ name = "Winged Charge", kind = "dash", cd = 5, dist = 40, dmg = 27, width = 7, knock = 35, desc = "One beat of the wings and he is through the line." },
			{ name = "Fiduspawn", kind = "clones", cd = 13, count = 2, dur = 7, dmg = 11, interval = 0.8, radius = 11, color = "FFB060",
				desc = "Two beasts hatch and fight beside you." },
			{ name = "Runaway Wind", kind = "pull", ult = true, dmg = 90, radius = 30, stun = 1.5, color = "BFDFFF", title = "ROGUE OF BREATH",
				desc = "Steals the breath out of the whole field, then gives it back all at once." },
		} } },
	},
	kankri = {
		name = "Kankri Vantas", handle = "Kankri", initials = "KV", color = "FF0000", sign = "♋", group = "beforus",
		classpect = "Seer of Blood", specibus = "Sicklekind", weapon = "sickle", model = "kankri_sickle", weaponColor = "C9C9D2",
		bio = "Has prepared a few remarks. He has always prepared a few remarks. Somewhere inside the lecture there is a very good point.",
		price = 1500, idle = "prim", troll = true, look = TROLL, outfit = { Shirt = 9572789229, Pants = 17658676348 }, horns = "78561305480115",
		forms = { O = { abilities = {
			{ name = "Opening Statement", kind = "aoe", cd = 5, dmg = 18, radius = 16, stun = 0.8, color = "FF4040",
				desc = "He begins to speak. Everyone nearby freezes, hoping it will be short." },
			{ name = "Content Warning", kind = "mark", cd = 12, radius = 34, mult = 1.35, dur = 8, desc = "Lists exactly what is wrong with each of them. They take 35% more damage." },
			{ name = "The Full Lecture", kind = "aoe", ult = true, dmg = 16, radius = 30, hits = 7, stun = 2, color = "FF0000", title = "SEER OF BLOOD",
				also = { kind = "heal", pct = 0.3, party = true, radius = 45 }, desc = "Seven points, no pauses. Your allies come out of it strangely restored." },
		} } },
	},
	meulin = {
		name = "Meulin Leijon", handle = "Meulin", initials = "ML", color = "416600", sign = "♌", group = "beforus",
		classpect = "Mage of Heart", specibus = "Clawkind", weapon = "claws", model = "meulin_claws", weaponColor = "D6DCC8",
		bio = "Matchmaker, and loud about it. She lost her hearing and kept every bit of the enthusiasm.",
		price = 1500, idle = "bouncy", troll = true, look = TROLL, outfit = { Shirt = 8795619197, Pants = 8795620761 }, horns = "116323005211913",
		forms = { O = { abilities = {
			{ name = "Glomp", kind = "dash", cd = 4, dist = 32, dmg = 25, width = 7, knock = 30, desc = "A hug at full sprint. It counts as an attack." },
			{ name = "Matchmaker", kind = "chain", cd = 7, dmg = 23, jumps = 6, range = 28, stun = 0.5, color = "FF6FB5",
				desc = "Ties six enemies together with a thread of Heart. They were made for each other." },
			{ name = "All Caps", kind = "aoe", ult = true, dmg = 100, radius = 30, knock = 90, stun = 1.5, color = "FF6FB5", title = "MAGE OF HEART",
				desc = "A shout nobody on the field, or the next field, can miss." },
		} } },
	},
	porrim = {
		name = "Porrim Maryam", handle = "Porrim", initials = "PM", color = "008141", sign = "♍", group = "beforus",
		classpect = "Maid of Space", specibus = "Lipstickkind", weapon = "lipstick", model = "porrim_lipstick", weaponColor = "0FA060",
		bio = "Tattoos, piercings and the patience of someone who has heard all of Kankri's speeches. Softly glowing, never softly spoken.",
		price = 1600, idle = "smug", troll = true, look = TROLL, outfit = { Shirt = 13013687135, Pants = 13013403574 }, horns = "130654921209272",
		forms = { O = { abilities = {
			{ name = "Cutting Remark", kind = "aoe", cd = 5, dmg = 13, radius = 11, front = true, hits = 3, desc = "Three passes of the chainsaw, made in perfect calm." },
			{ name = "Rainbow Drinker", kind = "buff", cd = 15, stat = "lifesteal", mult = 0.2, dur = 8, color = "FFFFFF", desc = "Starts to glow. 20% of the damage you deal comes back as health." },
			{ name = "Room to Breathe", kind = "pull", ult = true, dmg = 100, radius = 32, stun = 2, color = "6BFFA8", title = "MAID OF SPACE",
				also = { kind = "heal", pct = 0.2, party = true, radius = 40 }, desc = "Folds the space around everyone who needs to be somewhere else." },
		} } },
	},
	latula = {
		name = "Latula Pyrope", handle = "Latula", initials = "LP", color = "008282", sign = "♎", group = "beforus",
		classpect = "Knight of Mind", specibus = "Skateboard", weapon = "board", model = "skateboard", weaponColor = "E0343F",
		bio = "The raddest gamer on Beforus, and working very hard at it. Cannot smell a thing, will still smell trouble.",
		price = 1500, idle = "cool", troll = true, look = TROLL, outfit = { Shirt = 12437002892, Pants = 12437000977 }, horns = "105587337235660",
		forms = { O = { abilities = {
			{ name = "Grindtime", kind = "dash", cd = 4, dist = 38, dmg = 25, width = 7, knock = 30, desc = "Rides straight down the line, sparks and all." },
			{ name = "Combo Meter", kind = "luck", cd = 13, hits = 4, mult = 2, desc = "The combo is live: your next 4 hits crit." },
			{ name = "High Score", kind = "barrage", ult = true, dmg = 44, radius = 11, count = 16, interval = 0.14, dur = 2.6, range = 48, color = "3BE0E0", title = "KNIGHT OF MIND",
				desc = "Sixteen tricks in a row, and every one lands on somebody." },
		} } },
	},
	aranea = {
		name = "Aranea Serket", handle = "Aranea", initials = "AS", color = "005682", sign = "♏", group = "beforus",
		classpect = "Sylph of Light", specibus = "Dicekind", weapon = "dice", model = "aranea_dice", weaponColor = "2F8FD0",
		bio = "Knows the whole story and would love to tell you all of it, from the beginning. Keep an eye on how she wants it to end.",
		price = 1800, idle = "prim", troll = true, look = TROLL, outfit = { Shirt = 81129390460783, Pants = 11326595766 }, horns = "82804809704359",
		forms = { O = { abilities = {
			{ name = "Exposition", kind = "mark", cd = 11, radius = 34, mult = 1.35, dur = 8, desc = "Explains every weakness in detail. Enemies take 35% more damage." },
			{ name = "Gentle Suggestion", kind = "mindcontrol", cd = 17, range = 45, dur = 10, desc = "Talks the nearest enemy over to your side, from the inside." },
			{ name = "A Better Ending", kind = "heal", ult = true, pct = 0.45, party = true, radius = 60, color = "FFD84D", title = "SYLPH OF LIGHT",
				also = { kind = "aoe", dmg = 85, radius = 32, stun = 2 }, desc = "Rewrites the scene in blinding light: your party mended, theirs on the floor." },
		} } },
	},
	kurloz = {
		name = "Kurloz Makara", handle = "Kurloz", initials = "KM", color = "2B0057", sign = "♑", group = "beforus",
		classpect = "Prince of Rage", specibus = "Clubkind", weapon = "clubs", model = "kurloz_clubs", weaponColor = "D8D8E0",
		bio = "A mime with his mouth sewn shut by his own hand. He smiles, he waits, and he keeps the faith.",
		price = 1700, idle = "rigid", troll = true, look = TROLL, outfit = { Shirt = 79148275724162, Pants = 81193565617345 }, horns = "123833444966122",
		forms = { O = { abilities = {
			{ name = "Invisible Wall", kind = "aoe", cd = 6, dmg = 22, radius = 14, front = true, knock = 100, desc = "There is nothing there. They hit it anyway." },
			{ name = "Chucklevoodoos", kind = "aoe", cd = 12, dmg = 12, radius = 22, stun = 2.2, color = "A04DFF", desc = "Puts a nightmare behind every pair of eyes nearby." },
			{ name = "Not a Word", kind = "aoe", ult = true, dmg = 110, radius = 32, execute = 2, stun = 1.5, color = "A04DFF", title = "PRINCE OF RAGE",
				desc = "Complete silence. The badly wounded do not come back from it." },
		} } },
	},
	horuss = {
		name = "Horuss Zahhak", handle = "Horuss", initials = "HZ", color = "000056", sign = "♐", group = "beforus",
		classpect = "Page of Void", specibus = "Fistkind", weapon = "fist", weaponColor = "6A4A2A",
		bio = "Steampunk engineer, devoted horse enthusiast, unnervingly polite. The smile has not moved in some time.",
		price = 1600, idle = "rigid", troll = true, look = TROLL, outfit = { Shirt = 7174085467, Pants = 7174088818 }, horns = "136489704325333",
		forms = { O = { abilities = {
			{ name = "Piston Punch", kind = "aoe", cd = 5, dmg = 34, radius = 10, front = true, knock = 90, desc = "Brass, steam and far too much strength." },
			{ name = "Full Gallop", kind = "dash", cd = 7, dist = 42, dmg = 28, width = 8, knock = 60, desc = "He has been looking forward to this one." },
			{ name = "Boiler Burst", kind = "zone", ult = true, dmg = 30, radius = 26, dur = 6, interval = 0.4, color = "C9D4FF", title = "PAGE OF VOID",
				also = { kind = "buff", stat = "def", mult = 0.6, dur = 8, party = true, radius = 40 }, desc = "The machine vents everything. Scalding for them, 40% less damage taken for you." },
		} } },
	},
	cronus = {
		name = "Cronus Ampora", handle = "Cronus", initials = "CA", color = "6A006A", sign = "♒", group = "beforus",
		classpect = "Bard of Hope", specibus = "Wands", weapon = "needles", model = "cronus_wand", weaponColor = "C77BFF",
		bio = "Greased hair, unlit cigarette, a guitar he is always about to play. Once believed he was a wizard with a great destiny, then stopped believing.",
		price = 1500, idle = "cool", troll = true, look = TROLL, outfit = { Shirt = 8719885992, Pants = 8719828298 }, horns = "75485587231108",
		forms = { O = { abilities = {
			{ name = "Smooth Operator", kind = "projectile", cd = 4, dmg = 15, speed = 140, range = 90, count = 3, spread = 12, radius = 2.6, color = "C77BFF", desc = "Three bolts of magic he insists are not magic." },
			{ name = "Power Ballad", kind = "buff", cd = 15, stat = "dmg", mult = 1.3, dur = 8, party = true, radius = 40, desc = "He finally plays it. It's good. +30% party damage." },
			{ name = "The Chosen One", kind = "projectile", ult = true, dmg = 130, speed = 260, range = 180, radius = 9, pierce = true, color = "FFF1A8", title = "BARD OF HOPE",
				desc = "For one moment he believes it again, and everything in front of him pays for it." },
		} } },
	},
	meenah = {
		name = "Meenah Peixes", handle = "Meenah", initials = "MP", color = "77003C", sign = "♓", group = "beforus",
		classpect = "Thief of Life", specibus = "2x3dentKind", weapon = "trident", model = "meenah_trident", weaponColor = "E8B92E",
		bio = "Heiress who ran off to the moon rather than take the throne. Wants a fight, an army and everything shiny, in that order.",
		price = 2000, idle = "smug", troll = true, look = TROLL, outfit = { Shirt = 253433252, Pants = 7816726792 }, horns = "104100703516887",
		forms = { O = { abilities = {
			{ name = "Poke Poke", kind = "aoe", cd = 4, dmg = 11, radius = 13, front = true, hits = 3, desc = "Three quick stabs, all of them enjoyed." },
			{ name = "Shakedown", kind = "buff", cd = 14, stat = "lifesteal", mult = 0.25, dur = 8, color = "FF5CB0", desc = "Their life is yours now: 25% lifesteal for eight seconds." },
			{ name = "Royal Robbery", kind = "pull", ult = true, dmg = 125, radius = 32, stun = 1.5, color = "FF5CB0", title = "THIEF OF LIFE",
				also = { kind = "heal", pct = 0.3 }, desc = "Drags the whole field in, takes what they've got, keeps it." },
		} } },
	},
	---------------------------------------------------------------- the rest of the guardians
	mom = {
		name = "Mom Lalonde", handle = "Mom", initials = "MOM", color = "FF6FB5", group = "guardian",
		classpect = "Guardian", specibus = "Riflekind", weapon = "rifle", model = "moms_rifle", weaponColor = "E9A7D0",
		bio = "Scientist, wizard collector, and winner of every passive-aggressive war ever fought over a refrigerator door. Rose's guardian.",
		price = 18000, need = { stat = "sgrades", n = 10, text = "Earn 10 S grades" }, idle = "sway", look = look(KID, { torso = "F4F4F4", legs = "1C1C1C" }), outfit = { Shirt = 11613470219, Pants = 431141662 },
		forms = { O = { abilities = {
			{ name = "Laser Precision", kind = "projectile", cd = 3, dmg = 46, speed = 280, range = 160, radius = 3, pierce = true, color = "FF8FD0", desc = "One shot through everything in the row. Her hand is perfectly steady." },
			{ name = "Appearifier", kind = "teleport", cd = 6, dist = 40, also = { kind = "aoe", dmg = 34, radius = 13, stun = 1 }, color = "FF8FD0", desc = "Her own invention. Here, then there, with a bang." },
			{ name = "One for the Road", kind = "barrage", ult = true, dmg = 70, radius = 12, count = 18, interval = 0.14, dur = 2.8, range = 60, color = "FF6FB5", title = "GUARDIAN",
				desc = "Eighteen pink beams out of a clear sky. She finished her drink first." },
		} } },
	},
	grandpa = {
		name = "Grandpa Harley", handle = "Grandpa", initials = "GP", color = "2F8F2F", group = "guardian",
		classpect = "Guardian", specibus = "2xPistolkind", weapon = "pistols", model = "flintlocks", weaponColor = "B08A3C",
		bio = "Explorer, big game hunter and legend of the uncharted island he called home. Jade's guardian, in more ways than one.",
		price = 20000, need = { stat = "primes", n = 100, text = "Defeat 100 Primes" }, idle = "rigid", look = look(KID, { torso = "9A8560", arms = "9A8560", legs = "8A744E" }), outfit = { Shirt = 138017765670969, Pants = 72183989998259 },
		forms = { O = { abilities = {
			{ name = "Flintlock Pair", kind = "projectile", cd = 3, dmg = 30, speed = 220, range = 130, count = 2, spread = 4, radius = 2.8, color = "FFD98A", desc = "Two old pistols that have never once missed." },
			{ name = "Big Game Hunter", kind = "mark", cd = 11, radius = 45, mult = 1.6, dur = 10, desc = "Sizes up everything in sight. It all takes 60% more damage." },
			{ name = "Trophy Shot", kind = "projectile", ult = true, dmg = 220, speed = 340, range = 220, radius = 10, pierce = true, knock = 80, color = "8DF06A", title = "GUARDIAN",
				desc = "The one that goes over the mantelpiece." },
		} } },
	},
	dad = {
		name = "Dad Egbert", handle = "Dad", initials = "DAD", color = "3A4A6A", group = "guardian",
		classpect = "Guardian", specibus = "Fistkind", weapon = "fist", weaponColor = "F4F4F4",
		bio = "Businessman, baker and the strongest man in any room he enters. So proud of John that it is sometimes a physical threat.",
		price = 18000, need = { stat = "depth", n = 6, text = "Open depth 6" }, idle = "cool", look = look(KID, { torso = "F4F4F4", legs = "1C1C1C" }), outfit = { Shirt = 11838722166, Pants = 11326595766 },
		forms = { O = { abilities = {
			{ name = "Fatherly Uppercut", kind = "aoe", cd = 4, dmg = 52, radius = 11, front = true, knock = 130, desc = "For their own good." },
			{ name = "Birthday Surprise", kind = "projectile", cd = 7, dmg = 26, speed = 110, range = 75, count = 5, spread = 24, radius = 4.5, knock = 45, colors = { "FF8FB8", "FFF1D6", "8FD3FF" }, desc = "Five cakes. There are always more cakes." },
			{ name = "So Very Proud", kind = "buff", ult = true, stat = "dmg", mult = 1.7, dur = 12, party = true, radius = 60, color = "FFE98A", title = "GUARDIAN",
				also = { kind = "heal", pct = 0.5, party = true, radius = 60 }, desc = "He believes in all of you. Half your health back and +70% damage." },
		} } },
	},
}
for _, id in C.order do assert(C.list[id], "no character data for " .. id) end

-- Transformation timeline, shared so the server swaps the outfit exactly when every client's reveal effect covers it.
C.TRANSFORM = { O = { reveal = 1.4, total = 3.6 }, GT = { reveal = 2.4, total = 5.2 }, quick = { reveal = 0.25, total = 1 } }

function C.form(id, form)
	local c = C.list[id]
	return c and c.forms[form or "O"]
end

return C
