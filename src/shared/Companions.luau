--[[ Companions: sprites and consorts from the comic. Each has one distinct job (server/CompanionsServer)
and one personality (client/CompanionsClient). Max equipped is C.MAX. ]]

local C = {}
C.MAX = 2
C.order = { "nannasprite", "jaspersprite", "salamander", "turtle", "davesprite", "becsprite", "lilcal" }
C.rarityColor = { Common = "B8C4D6", Uncommon = "6BDB52", Rare = "3FA9F5", Epic = "B536DA", Legendary = "FFC94D", Secret = "E00707" }

C.list = {
	nannasprite = {
		name = "Nannasprite", rarity = "Common", role = "Guide", move = "float", personality = "bob",
		color = "E8F0FF", glow = "9EC9FF",
		desc = "John's Nanna, prototyped with a harlequin doll. Knows far more about the game than she lets on.",
		ability = "Points toward your current objective and heals your party 4% every 10s.",
		unlock = { type = "free", text = "Available from the start." },
		lines = { "Hoo hoo hoo!", "Hoo hoo!", "This way, dear." },
		places = { dreams = "Hoo hoo! I've been here before, dear. Mind the stairs.", lowas = "Oh, the little salamanders! Be polite and they may bake you something.", crew = "These gentlemen are trouble, dear. Hoo hoo.", felt = "Goodness. Don't touch anything you can't put back.", lolar = "So much rain, dear! Rose will have forgotten her coat.", lohac = "Hoo hoo! It's like an oven. I do miss my oven.", lofaf = "Wrap up warm, dear. Oh, frogs! How lovely." }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "Oh, this one's trouble, dear. Mind your head.", blackking = "That's him, dear. The one all of this was about. Stand up straight.", jacknoir = "I know that hat. Behind you, dear! Always behind you.", lilcal = "I never did like that doll. Hoo.", condesce = "Oh. HER. I was brought up by her, dear. Hit her for me." }, -- when somebody big turns up; any: for the rest
		friends = { john = "There's my grandson. You've grown! Or I've shrunk.", dad = "Hoo hoo! You've still got your hat on indoors.", jane = "You've my nose, dear. And my jokes.", jade = "You've your grandfather's teeth, dear." }, -- when that is who you are
	},
	jaspersprite = {
		name = "Jaspersprite", rarity = "Rare", role = "Healer", move = "float", personality = "curl",
		color = "2A2438", glow = "B536DA",
		desc = "Rose's late cat Jaspers, prototyped into her kernelsprite. Devoted, cryptic, and fond of naps.",
		ability = "Purr: heals you 6% every 6s. Nine Lives: a 25% burst heal when you fall below 35% (30s cooldown).",
		unlock = { type = "clear", floor = "lolar", text = "Clear a Land of Light and Rain floor." },
		lines = { "Meow.", "Purrr.", "..." },
		places = { dreams = "Meow. I like it here.", lowas = "...Meow?", crew = "Hssss.", felt = "Mrrow!", lolar = "Meow! Home. It's wet.", lohac = "Mrrrow. Hot feet.", lofaf = "...Is anybody going to eat those?" }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "Hsss!", blackking = "MRRROW.", snowman = "...", doze = "Purrr. I like this one." }, -- when somebody big turns up; any: for the rest
		friends = { rose = "Meow! Rose. I have a secret for you. It's meow.", mom = "Purrrrr. You built me such a big grave.", nepeta = "...Meow? You're very large for a cat.", roxy = "Meow. You smell of other cats." }, -- when that is who you are
	},
	salamander = {
		name = "Salamander Consort", rarity = "Common", role = "Scout", move = "ground", personality = "hop",
		color = "4FA3A5", glow = "9FE6E8",
		desc = "A consort from the Land of Wind and Shade. Small, earnest, and easily excited.",
		ability = "Doubles your grist pickup range.",
		unlock = { type = "runs", count = 6, alt = "village", text = "Clear 6 floors in any session, or help the salamander village relight its lamps." },
		lines = { "!", "?!", "!!" },
		places = { dreams = "?!", lowas = "!!! (home!)", crew = "...", felt = "!!", lolar = "?! (so bright)", lohac = "!!! (hot hot hot)", lofaf = "?? (cold cold cold)" }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "!!!", blackking = "?!?!?!", eggs = "?! ?! ?!" }, -- when somebody big turns up; any: for the rest
		friends = { john = "!! (it's him!)" }, -- when that is who you are
	},
	turtle = {
		name = "Turtle Consort", rarity = "Uncommon", role = "Shell", move = "ground", personality = "hop",
		color = "5E8C3A", glow = "B5E08A",
		desc = "A consort from the Land of Light and Rain. Calm, patient, sturdy.",
		ability = "You take 12% less damage.",
		unlock = { type = "clear", floor = "lofaf", text = "Clear a Land of Frost and Frogs floor." },
		lines = { "...", "Hm.", "!" },
		places = { dreams = "Hm. Peaceful.", lowas = "...Dark. Not like home.", crew = "...", felt = "Hm.", lolar = "Ah. Home. Listen to that.", lohac = "Hm. Too quick for me.", lofaf = "Hm. Slow. I approve." }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "Hm. Large.", blackking = "Hm. He's older than me.", doze = "Finally. Somebody sensible." }, -- when somebody big turns up; any: for the rest
		friends = { rose = "Hm. You're she, aren't you. Take your time." }, -- when that is who you are
	},
	davesprite = {
		name = "Davesprite", rarity = "Epic", role = "Striker", move = "float", personality = "hover",
		color = "F58A1F", glow = "FFC27A",
		desc = "A Dave from a doomed timeline, prototyped with a crow. Orange, feathery, and done with apple juice.",
		ability = "Dives at the nearest enemy every 3s for solid damage.",
		unlock = { type = "rung", rung = 15, text = "Reach Echeladder rung 15." },
		lines = { "sup", "no apple juice. none.", "on it" },
		places = { dreams = "been here. didnt like it then either", lowas = "this place is so cool. like actually cool. it is freezing", crew = "oh great its these guys", felt = "dont look at the clock too long", lolar = "wow its like the inside of a snow globe that hates you", lohac = "home sweet flaming home", lofaf = "nope. cold. wings dont like it. nope" }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "ok this guy", blackking = "in my timeline we didnt get this far. so. no pressure", jacknoir = "this dude again. its always this dude", bro = "...hey", lilcal = "no. no no no. not him", squarewave = "is he rapping. is that a robot and is he rapping", cans = "he hits people into next week. been there. its fine" }, -- when somebody big turns up; any: for the rest
		friends = { dave = "sup. dont make it weird", bro = "hey. you look. yeah. hey", john = "good to see you alive man. you wouldnt believe how often youre not", jade = "hey harley. no im not cold. shut up", rose = "you got old. i mean you got to. its a compliment" }, -- when that is who you are
	},
	becsprite = {
		name = "Becsprite", rarity = "Legendary", role = "Guardian", move = "float", personality = "sit",
		color = "F4F4F4", glow = "4AC925",
		desc = "Jade's guardian dog Bec, prototyped with her dream self. First guardian power, endless loyalty.",
		ability = "Intercept: when one hit would take over 15% of your HP, Bec teleports in and halves it (20s).",
		unlock = { type = "king", text = "Defeat the Black King." },
		lines = { "*woof*", "*growl*", "*bark*" },
		places = { dreams = "*sniff*", lowas = "*woof*", crew = "*growl*", felt = "*GROWL*", lolar = "*shakes everything off, on you*", lohac = "*pant pant*", lofaf = "*woof!* *rolls in it*" }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "*growl*", blackking = "*GROWL*", jacknoir = "*GROWL* *GROWL*", biscuits = "*sniff* *sniff* *wag*" }, -- when somebody big turns up; any: for the rest
		friends = { jade = "*WOOF!* *wag* *wag* *wag*", grandpa = "*woof!* *sits, very straight*", jake = "*sniff* ... *wag*" }, -- when that is who you are
	},
	lilcal = {
		name = "Lil Cal", rarity = "Secret", role = "Decoy", move = "ground", personality = "stare",
		color = "F2F2F2", glow = "FF4040",
		desc = "Bro's puppet. He has been here the whole time.",
		ability = "Every 15s, nearby enemies can't stop staring at Cal and attack him instead for 4s.",
		unlock = { type = "secret", key = "lilcal", text = "??? Somewhere in the lobby, beneath your feet." },
		lines = { "...", "...", "..." },
		places = { dreams = "...", lowas = "...", crew = "...", felt = "...", lolar = "...", lohac = "...", lofaf = "..." }, -- said on arriving (client/CompanionsClient)
		bosses = { any = "...", bro = "...!", lilcal = "... ...", squarewave = "..." }, -- when somebody big turns up; any: for the rest
		friends = { bro = "...!", dirk = "...!", dave = "... (he's so happy to see you.)" }, -- when that is who you are
	},
}

return C

