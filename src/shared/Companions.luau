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
	},
	jaspersprite = {
		name = "Jaspersprite", rarity = "Rare", role = "Healer", move = "float", personality = "curl",
		color = "2A2438", glow = "B536DA",
		desc = "Rose's late cat Jaspers, prototyped into her kernelsprite. Devoted, cryptic, and fond of naps.",
		ability = "Purr: heals you 6% every 6s. Nine Lives: a 25% burst heal when you fall below 35% (30s cooldown).",
		unlock = { type = "clear", floor = "lolar", text = "Clear a Land of Light and Rain floor." },
		lines = { "Meow.", "Purrr.", "..." },
	},
	salamander = {
		name = "Salamander Consort", rarity = "Common", role = "Scout", move = "ground", personality = "hop",
		color = "4FA3A5", glow = "9FE6E8",
		desc = "A consort from the Land of Wind and Shade. Small, earnest, and easily excited.",
		ability = "Doubles your grist pickup range.",
		unlock = { type = "runs", count = 6, text = "Clear 6 floors in any session." },
		lines = { "!", "?!", "!!" },
	},
	turtle = {
		name = "Turtle Consort", rarity = "Uncommon", role = "Shell", move = "ground", personality = "hop",
		color = "5E8C3A", glow = "B5E08A",
		desc = "A consort from the Land of Frost and Frogs. Calm, patient, sturdy.",
		ability = "You take 12% less damage.",
		unlock = { type = "clear", floor = "lofaf", text = "Clear a Land of Frost and Frogs floor." },
		lines = { "...", "Hm.", "!" },
	},
	davesprite = {
		name = "Davesprite", rarity = "Epic", role = "Striker", move = "float", personality = "hover",
		color = "F58A1F", glow = "FFC27A",
		desc = "A Dave from a doomed timeline, prototyped with a crow. Orange, feathery, and done with apple juice.",
		ability = "Dives at the nearest enemy every 3s for solid damage.",
		unlock = { type = "rung", rung = 15, text = "Reach Echeladder rung 15." },
		lines = { "sup", "no apple juice. none.", "on it" },
	},
	becsprite = {
		name = "Becsprite", rarity = "Legendary", role = "Guardian", move = "float", personality = "sit",
		color = "F4F4F4", glow = "4AC925",
		desc = "Jade's guardian dog Bec, prototyped with her dream self. First guardian power, endless loyalty.",
		ability = "Intercept: when one hit would take over 15% of your HP, Bec teleports in and halves it (20s).",
		unlock = { type = "king", text = "Defeat the Black King." },
		lines = { "*woof*", "*growl*", "*bark*" },
	},
	lilcal = {
		name = "Lil Cal", rarity = "Secret", role = "Decoy", move = "ground", personality = "stare",
		color = "F2F2F2", glow = "FF4040",
		desc = "Bro's puppet. He has been here the whole time.",
		ability = "Every 15s, nearby enemies can't stop staring at Cal and attack him instead for 4s.",
		unlock = { type = "secret", key = "lilcal", text = "??? Somewhere in the lobby, beneath your feet." },
		lines = { "...", "...", "..." },
	},
}

return C

