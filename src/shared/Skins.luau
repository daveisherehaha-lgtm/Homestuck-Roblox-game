--[[ Skins: other outfits for the 36, in eight collections, and the plates worn round a name.
- A skin is real catalog clothing and accessories (every ID looked up and its picture checked, 23 December 2026) on the player's OWN avatar, like the usual outfit
  (server/Avatar): the player's hair, face and body stay. Added to that are what drifts round them (client/SkinFX) and sometimes another way of standing.
- Looks only. No skin touches damage, health, speed or reach, and a strife is the same with or without one.
- How each is come by: `get` is earned by something a save already knows, so nobody has to do it twice; `cost` is bought for grist; a skin with both has to be earned
  first and then bought; `season` can be bought only while the holiday lasts, and the holiday comes back every year. Nothing here is chance and nothing is for Robux.
A profile keeps p.Skins = { [id] = true } for what was bought, p.Wear = { [character] = skin }, p.SkinPay = { [set, or "w_" .. character] = true }, p.Plate.
wear = { { where, asset, { pos, turn, size, layer } } }: `where` is an Enum.AccessoryType; it has to be the kind the catalog files the asset under, or Roblox leaves the piece off without a word;
a layer makes it layered clothing, higher over lower.
bare = true takes the player's own hats and the rest off, all but the hair, for what covers the whole head. ]]

local Shared = script.Parent
local Characters = require(Shared.Characters)
local Progress = require(Shared.Progress)
local Research = require(Shared.Research)
local Ancestors = require(Shared.Ancestors)
local Cards = require(Shared.Cards)
local Shop = require(Shared.Shop)
local Mastery = require(Shared.Mastery)

local K = { list = {}, order = {} }

K.sets = {
	{ id = "trickster", name = "SUGAR RUSH", color = "F58CC8", say = "Somebody licked something they were told not to lick. Everything is wonderful and nothing can be discussed.", left = "✿", right = "✿" },
	{ id = "beasts", name = "THE MENAGERIE", color = "6FA64A", say = "Whoever they were raised by, or are followed about by, or secretly are.", left = "◆", right = "◆" },
	{ id = "ancestors", name = "ANCESTRAL AWAKENING", color = "B8860B", say = "What they wore in the old stories. Every troll has somebody in the old stories.", left = "❖", right = "❖" },
	{ id = "dreams", name = "ASLEEP AND OTHERWISE", color = "9C90E8", say = "What you have on when you wake up on a moon, or when you don't wake up.", left = "☁", right = "☁" },
	{ id = "alchemy", name = "THE WARDROBIFIER", color = "2ED65A", say = "Three days in the Medium, one alchemiter, and nobody's guardian to tell them no.", left = "♦", right = "♦" },
	{ id = "seasons", name = "HIGH DAYS", color = "D8483A", say = "Each one is only out for its holiday. The holiday comes round again next year, and so do they.", left = "★", right = "★" },
	{ id = "secret", name = "THINGS THAT HAPPENED", color = "8A8A96", say = "These aren't outfits so much as consequences.", left = "●", right = "●" },
	{ id = "mastery", name = "MASTERED", color = "F2C84B", say = "One each, and only for whoever got to the end of them. They aren't for sale, and they never will be.", left = "◉", right = "◉" },
}
K.rarity = {}
for id, r in Progress.rarity do K.rarity[id] = r.color end
K.rarity.Secret = "BD2438"
K.rarity.Mastery = "F2C84B"

------------------------------------------------------------------ holidays, by the date where the server is (UTC). from and to: month * 100 + day
K.seasons = {
	halloween = { name = "HALLOWEEN", when = "15 October to 5 November", from = 1015, to = 1105 },
	perigee = { name = "TWELFTH PERIGEE'S EVE", when = "10 December to 6 January", from = 1210, to = 106 },
	fourthirteen = { name = "13 APRIL", when = "6 to 20 April", from = 406, to = 420 },
	sixtwelve = { name = "12 JUNE", when = "5 to 19 June", from = 605, to = 619 },
}
function K.inSeason(id, t)
	local s, d = K.seasons[id], os.date("!*t", t or os.time())
	local n = d.month * 100 + d.day
	if s.from <= s.to then return n >= s.from and n <= s.to end
	return n >= s.from or n <= s.to -- over the new year
end

------------------------------------------------------------------ what earns one
local function first(who) return Characters.list[who].name:match("^%S+") end
local function god(who) return { text = "Reach God Tier as " .. first(who) .. ".", has = function(p) return p.Owned[who .. "_GT"] == true end } end
local function file(who, n) return { text = string.format("Repair %d%% of %s's file.", n, first(who)), has = function(p) return Research.percent(p, who) >= n end } end
local function ancestor(id) return { text = "Read " .. Ancestors.list[id].short .. "'s own page in the Ancestor Archive.", has = function(p) return Ancestors.has(p, id, "page") end } end
local function card(id) return { text = "Make " .. Cards.list[id].name .. " on the alchemiter.", has = function(p) return Cards.has(p, id) end } end
local function ghost(id) return { text = "Talk to " .. first(id) .. "'s ghost in a drifting Dream Bubble.", has = function(p) return p.Ghosts ~= nil and p.Ghosts[id] == true end } end
local function secret(key, text) return { text = text, has = function(p) return p.Secrets ~= nil and p.Secrets[key] == true end } end
local function stat(key, n, text) return { text = text, has = function(p) return Progress.stat(p, key) >= n end } end

local PRICE = { Common = 800, Rare = 2500, Epic = 6000 }
local function skin(set, who, id, d)
	assert(not K.list[id], "two skins called " .. id)
	assert(Characters.list[who], "a skin for nobody: " .. id)
	assert(d.get or d.buy, id .. " can't be come by")
	d.id, d.set, d.who, d.wear, d.color = id, set, who, d.wear or {}, d.color or Characters.list[who].color
	d.cost = d.buy and PRICE[d.rarity] or nil
	K.list[id] = d
	table.insert(K.order, id)
end

------------------------------------------------------------------ SUGAR RUSH: the four who really did it, and two who would never forgive you
skin("trickster", "jane", "jane_trick", { name = "TRICKSTER JANE", rarity = "Epic", get = god("jane"), buy = true, color = "3FD2E8", fx = "candy", idle = "trick", shirt = 100754649690744, pants = 127094315872278,
	wear = { { "Hat", 79358638656742 } }, note = "She's baking everybody a baby. Nobody has asked what that means." })
skin("trickster", "roxy", "roxy_trick", { name = "TRICKSTER ROXY", rarity = "Epic", get = god("roxy"), buy = true, color = "F56AC8", fx = "candy", idle = "trick", shirt = 12320973349, pants = 12320975570,
	wear = { { "Hat", 80477113686372 } }, note = "Wonk. She has never been this happy, and is starting to find it suspicious." })
skin("trickster", "dirk", "dirk_trick", { name = "TRICKSTER DIRK", rarity = "Epic", get = god("dirk"), buy = true, color = "FF8A1E", fx = "candy", idle = "trick", shirt = 11907062586, pants = 11907066722,
	wear = { { "Hat", 128352153261948 } }, note = "He is smiling. It took a magic lollipop and it's the worst thing anyone has seen." })
skin("trickster", "jake", "jake_trick", { name = "TRICKSTER JAKE", rarity = "Epic", get = god("jake"), buy = true, color = "4ED23C", fx = "candy", idle = "trick", shirt = 11907063494, pants = 11907067825,
	wear = { { "Hat", 121303237410338 } }, note = "Everyone wants to marry him, and he keeps saying yes. What pumpkin?" })
skin("trickster", "john", "john_trick", { name = "TRICKSTER JOHN", rarity = "Epic", get = god("john"), buy = true, color = "6EB4FF", fx = "candy", idle = "trick", shirt = 9572817174, pants = 9512950493,
	wear = { { "Waist", 113549233272717 } }, note = "It never happened. If it had, you couldn't have told the difference for a good ten minutes." })
skin("trickster", "karkat", "karkat_trick", { name = "TRICKSTER KARKAT", rarity = "Epic", get = file("karkat", 100), buy = true, color = "FF5A6A", fx = "candy", idle = "trick", shirt = 8489370319, pants = 8489937164,
	wear = {}, note = "His blood tastes of cherry. He has asked you not to know that, in a voice you've never heard him use, nicely." })

------------------------------------------------------------------ THE MENAGERIE
skin("beasts", "dave", "dave_crow", { name = "MURDER OF ONE", rarity = "Rare", buy = true, color = "5A4A78", fx = "feathers", pants = 7845213321,
	wear = { { "Shirt", 14231198861, { layer = 1 } }, { "Back", 99895035735682 }, { "Neck", 125278276908374 }, { "Shoulder", 78882896214972 } }, note = "They come to his window because he leaves the good crisps out. He says he doesn't." })
skin("beasts", "rose", "rose_cat", { name = "MISTRESS OF JASPERS", rarity = "Rare", buy = true, color = "B536DA", fx = "stars", shirt = 74333864486202,
	wear = { { "Hat", 12171960190 }, { "Waist", 16319397291 } }, note = "He had one thing to tell her, and it was meow. She has been thinking about it since the funeral." })
skin("beasts", "jade", "jade_dog", { name = "GOOD DOG, BEST FRIEND", rarity = "Rare", buy = true, color = "4AC925", fx = "guardian", shirt = 111542714184996, pants = 87315457644622,
	wear = { { "Hat", 17629108689 }, { "Waist", 17837854990 } }, note = "She'd fetch that. She won't, she has some dignity. She really wants to, though." })
skin("beasts", "roxy", "roxy_cat", { name = "A CAT AT THE END OF THE WORLD", rarity = "Rare", buy = true, color = "FF6FF2", fx = "stars", shirt = 105504684754756, pants = 10823917944,
	wear = { { "Hat", 18701010018 }, { "Waist", 16319418279 } }, note = "Four hundred years after everybody else, somebody has to keep the cats company." })
skin("beasts", "dirk", "dirk_gull", { name = "KING OF THE GULLS", rarity = "Rare", buy = true, color = "F2A400", fx = "feathers_white", shirt = 12271227043, pants = 7816660390,
	wear = { { "Back", 85357556259836 }, { "Hat", 105674302197831 } }, note = "One flat, one ocean and a great many seagulls. It has been a formative friendship." })
skin("beasts", "john", "john_salamander", { name = "PROUD FATHER", rarity = "Rare", buy = true, color = "F0C83C", fx = "bubbles", shirt = 95022787933919, pants = 8493755497,
	wear = { { "Back", 116985879431131 } }, note = "Her name is Casey, she's a viceroy, and she'd like to be carried." })
skin("beasts", "karkat", "karkat_crab", { name = "RAISED BY A CRAB", rarity = "Rare", buy = true, color = "E0403A", shirt = 122035569025599, pants = 14686269936,
	wear = { { "Hat", 113773234039971 } }, note = "Crabdad used to scream at him every morning. You can hear the family resemblance." })
skin("beasts", "terezi", "terezi_dragon", { name = "SHE HATCHED IT HERSELF", rarity = "Rare", buy = true, color = "D83A2E", fx = "embers", shirt = 72923303761088, pants = 14686399125,
	wear = { { "Back", 16808925198 }, { "Waist", 73866302359555 } }, note = "It taught her to see before it was even out of the egg. Everything smells of red." })
skin("beasts", "vriska", "vriska_spider", { name = "SOMEBODY HAS TO FEED HER", rarity = "Rare", buy = true, color = "2A9AE0", fx = "webs", shirt = 81129390460783, pants = 14686422494,
	wear = { { "Back", 94734413819270 } }, note = "Eight legs, one enormous mother, and a chore that nobody ever offered to help with." })
skin("beasts", "nepeta", "nepeta_cat", { name = "AC POUNCES", rarity = "Rare", buy = true, color = "7AA01E", idle = "crouch", shirt = 121319036206084, pants = 14686372354,
	wear = { { "Hat", 12171960190 }, { "Back", 125774793160896 }, { "Back", 131948402172170 } }, note = "The mighty huntress wears what she caught. What she caught was a really good nap." })
skin("beasts", "sollux", "sollux_bee", { name = "TWO SWARMS", rarity = "Rare", buy = true, color = "F0C000", fx = "bees", shirt = 17625126600, pants = 14686233987,
	wear = { { "Back", 12383183160 }, { "Hat", 9244238585 } }, note = "They do the computing and he feeds them. It's the only arrangement he's never been miserable about." })
skin("beasts", "kanaya", "kanaya_moth", { name = "MOTHERGRUB'S OWN", rarity = "Rare", buy = true, color = "DDE8DC", fx = "dust", shirt = 14686380984, pants = 14686386185,
	wear = { { "Back", 94111543331204 }, { "Hat", 11492267232 } }, note = "She was brought up in the desert by the last thing keeping her people alive. No pressure." })
skin("beasts", "tavros", "tavros_bull", { name = "SOMETHING FROM A STORY", rarity = "Rare", buy = true, color = "C87A2A", fx = "stars", shirt = 85429842892509, pants = 14686193744,
	wear = { { "Back", 88109171290351 }, { "Waist", 89936225159129 } }, note = "Tinkerbull was very small, and could fly, and believed in him. Two out of three is a lot." })
skin("beasts", "eridan", "eridan_horse", { name = "SKYHORSE", rarity = "Rare", buy = true, color = "8A3AD8", fx = "bubbles", shirt = 72111391339754, pants = 14686467200,
	wear = { { "Shoulder", 13462773123 }, { "Hat", 17837707077 } }, note = "It flew him to every murder, and never once said that it was tired." })
skin("beasts", "feferi", "feferi_cuttle", { name = "EVERY LAST CUTTLEFISH", rarity = "Rare", buy = true, color = "F03A8C", fx = "bubbles", shirt = 100197483975917, pants = 14686480514,
	wear = { { "Hat", 13152740866 } }, note = "She has rescued so many that some of them have started to rescue each other." })
skin("beasts", "equius", "equius_horse", { name = "THE FINEST OF BEASTS", rarity = "Rare", buy = true, color = "3A4AC8", bare = true, shirt = 80382934370137, pants = 14686446270,
	wear = { { "Hat", 121615384309646 }, { "Waist", 80742548627272 } }, note = "It's a tasteful and noble portrait of a horse. He is wearing it. He'll need a towel." })
skin("beasts", "gamzee", "gamzee_goat", { name = "WAITING BY THE SEA", rarity = "Rare", buy = true, color = "7A3AC8", fx = "bubbles", shirt = 70919217867991, pants = 14686457478,
	wear = { { "Hat", 83991940271890 }, { "Waist", 76170510835752 } }, note = "His goat was at sea, mostly. He kept a plate for it." })

------------------------------------------------------------------ ANCESTRAL AWAKENING: seven are in the Archive; the others left less behind
skin("ancestors", "vriska", "vriska_mindfang", { name = "MARQUISE SPINNERET MINDFANG", rarity = "Epic", get = ancestor("mindfang"), color = "2A6AE0", fx = "webs", idle = "smug", shirt = 14686412891, pants = 14686422494,
	wear = { { "Jacket", 120264900553387, { layer = 3 } }, { "Face", 10386097167 }, { "Waist", 78491910468961 } }, note = "She has the diary. She has read the diary until the diary fell apart. Now she has the coat." })
skin("ancestors", "eridan", "eridan_dualscar", { name = "ORPHANER DUALSCAR", rarity = "Epic", get = ancestor("dualscar"), color = "A03AE0", fx = "bubbles", shirt = 17594119413, pants = 14686467200,
	wear = { { "Jacket", 78144232672655, { layer = 3 } }, { "Face", 95813655017682 } }, note = "Two scars, one ship, and a joke that got him executed." })
skin("ancestors", "terezi", "terezi_redglare", { name = "NEOPHYTE REDGLARE", rarity = "Epic", get = ancestor("redglare"), color = "E0302E", fx = "embers", idle = "rigid", shirt = 11702918952, pants = 11702920972,
	wear = { { "Back", 98800900036494 }, { "Face", 15010636710 } }, note = "She put a pirate in the dock. It was going very well, right up to the audience." })
skin("ancestors", "equius", "equius_darkleer", { name = "THE E%ECUTOR DARKLEER", rarity = "Epic", get = ancestor("darkleer"), color = "3A5AE0", shirt = 80382934370137, pants = 14686446270,
	wear = { { "Jacket", 16034569930, { layer = 3 } }, { "Back", 73274117472252 }, { "Face", 17837460944 } }, note = "He was told to shoot one last arrow, and looked down it, and didn't." })
skin("ancestors", "gamzee", "gamzee_highblood", { name = "THE GRAND HIGHBLOOD", rarity = "Epic", get = ancestor("highblood"), color = "8A3AF0", fx = "paint", idle = "rigid", shirt = 70919217867991, pants = 14686457478,
	wear = { { "Back", 90571982047381 }, { "Face", 101760371535677 } }, note = "His court was painted in every colour there is. It wasn't paint." })
skin("ancestors", "tavros", "tavros_summoner", { name = "THE SUMMONER", rarity = "Epic", get = ancestor("summoner"), color = "D88A2A", fx = "embers", idle = "cool", shirt = 85429842892509, pants = 14686193744,
	wear = { { "Jacket", 132806654339345, { layer = 3 } }, { "Back", 88109171290351 } }, note = "The first of them with wings. He raised an army out of everybody who'd ever been told to know their place." })
skin("ancestors", "feferi", "feferi_condesce", { name = "HER IMPERIOUS CONDESCENSION", rarity = "Epic", get = ancestor("condesce"), color = "F03A9A", fx = "psionic_pink", idle = "smug", shirt = 114071533887148, pants = 92165867048274,
	wear = { { "Hat", 17837701704 } }, note = "It fits. She took it off again, looked at it for a while, and put it at the back of the cupboard." })
skin("ancestors", "karkat", "karkat_signless", { name = "THE SIGNLESS", rarity = "Epic", get = file("karkat", 75), color = "C83232", fx = "embers", idle = "gentle", pants = 17658676348,
	wear = { { "Jacket", 17284154171, { layer = 3 } } }, note = "He remembered a kinder world, and said so to anyone who'd listen, and they made him stop." })
skin("ancestors", "kanaya", "kanaya_dolorosa", { name = "THE DOLOROSA", rarity = "Epic", get = file("kanaya", 75), color = "2AA05A", fx = "dust", idle = "prim", shirt = 14686380984, pants = 14686386185,
	wear = { { "DressSkirt", 127085883602878, { layer = 2 } } }, note = "She found somebody else's child in a crater, and ran away with him, and that's how all of it began." })
skin("ancestors", "sollux", "sollux_psiioniic", { name = "THE PSIIONIIC", rarity = "Epic", get = file("sollux", 75), color = "F0D000", fx = "psionic", shirt = 9680564923, pants = 9680566677,
	wear = { { "Face", 14959905905 } }, note = "He was strong enough to pull a ship across the sky, and so that's what they used him for." })
skin("ancestors", "nepeta", "nepeta_disciple", { name = "THE DISCIPLE", rarity = "Epic", get = file("nepeta", 75), color = "8AAA2A", fx = "dust", idle = "gentle", pants = 14686372354,
	wear = { { "Shirt", 14836301273, { layer = 2 } }, { "Back", 122245425941900 }, { "Waist", 78588045734171 } }, note = "She wrote down every word he said, on the wall of a cave, in whatever she had." })
skin("ancestors", "aradia", "aradia_handmaid", { name = "THE HANDMAID", rarity = "Epic", get = file("aradia", 75), color = "4AE02A", fx = "clockwork", idle = "sway", shirt = 78561887759738, pants = 106372410197498,
	wear = { { "Back", 129525745768633 } }, note = "She worked for somebody very polite for a very long time, and she was trying to hand in her notice." })

------------------------------------------------------------------ ASLEEP AND OTHERWISE: the moons' night clothes, and the dead
local PROSPIT = { { "Hat", 125439594863496 } }
local DERSE = { { "Hat", 133659898189760 } }
for _, d in {
	{ "john", true, "He slept through most of it. When he woke up he was on a gold moon, and it was already on fire." },
	{ "jade", true, "She has been awake here since she was small. She knows all of their names." },
	{ "jane", true, "She thought that it was only a nice dream about a town." },
	{ "jake", true, "He talks in his sleep. In his sleep he also wrestles." },
	{ "rose", false, "She writes on the walls and won't look up at the sky, because it talks." },
	{ "dave", false, "He was awake the whole time. He had his music on, so that he couldn't hear them." },
	{ "roxy", false, "She sleepwalks. It got a nice carapacian lady very upset." },
	{ "dirk", false, "Both of him are always awake. It's as tiring as it sounds." },
} do
	local who, sun, note = d[1], d[2], d[3]
	skin("dreams", who, who .. "_dream", { name = (sun and "PROSPITIAN " or "DERSITE ") .. first(who):upper(), rarity = "Common", get = file(who, 40), color = sun and "F0C83C" or "8A3AD8", fx = sun and "prospit" or "derse", idle = "adrift",
		shirt = sun and 122747108390088 or 108405922403908, pants = sun and 121076858397891 or 99511118557222, wear = sun and PROSPIT or DERSE, note = note })
end
skin("dreams", "vriska", "vriska_ghost", { name = "GONE TREASURE HUNTING", rarity = "Rare", get = ghost("vriska"), color = "4AA8E8", fx = "dream", idle = "adrift", bare = true, shirt = 14686412891, pants = 14686422494,
	wear = { { "Hat", 78542340377142 }, { "Back", 105065337668541 } }, note = "White eyes, a crew, and an afterlife to rob. She'd like it known that she's fine." })
skin("dreams", "aradia", "aradia_ghost", { name = "0KAY WITH IT", rarity = "Rare", get = stat("memories", 7, "Remember everything in the Dream Bubbles."), color = "C83A3A", fx = "dream", idle = "adrift", bare = true, shirt = 14547156673, pants = 14547146778,
	wear = { { "Hat", 106084702757844 } }, note = "She was dead for ages before anyone thought to ask her about it. She was very calm." })
skin("dreams", "sollux", "sollux_ghost", { name = "HALF OF HIM", rarity = "Rare", get = secret("ghosts", "Talk to eight ghosts in the drifting Dream Bubbles."), color = "E0C020", fx = "dream", idle = "adrift", bare = true, shirt = 12271322344, pants = 12271324005,
	wear = { { "Hat", 134755194336163 } }, note = "One of his eyes is dead and the other one isn't. He says that's typical." })

------------------------------------------------------------------ THE WARDROBIFIER: what the kids really made, off the alchemiter (shared/Cards)
skin("alchemy", "john", "john_wiseguy", { name = "WISE GUY SLIME SUIT", rarity = "Epic", get = card("wiseguysuit"), color = "2EC44A", fx = "cards_green",
	wear = { { "Jacket", 82646954199666, { layer = 3 } }, { "Pants", 110318683618310, { layer = 1 } } }, note = "Cards come out of the sleeves whether you want one or not." })
skin("alchemy", "dave", "dave_aces", { name = "FOUR ACES SUITED", rarity = "Epic", get = card("fouraces"), color = "D8302E", fx = "cards", idle = "cool",
	wear = { { "Jacket", 134162552321061, { layer = 3 } }, { "Pants", 100866649490560, { layer = 1 } } }, note = "Black on black. He looks as if he's about to rob something and be extremely fair about it." })
skin("alchemy", "rose", "rose_squiddle", { name = "VELVET SQUIDDLEKNIT DRESS", rarity = "Epic", get = card("squiddledress"), color = "9A3AE0", fx = "horrors", idle = "prim", shirt = 74333864486202,
	wear = { { "DressSkirt", 109575058119377, { layer = 2 } } }, note = "The most comfortable thing anybody ever went grimdark in." })
skin("alchemy", "jade", "jade_eclectica", { name = "DRESS OF ECLECTICA", rarity = "Epic", get = card("eclectica"), color = "5AA8F0", fx = "stars",
	wear = { { "DressSkirt", 81987507848435, { layer = 2 } } }, note = "Blue ruffles and blue shoes, out of a portrait of somebody else entirely." })
skin("alchemy", "jade", "jade_threeam", { name = "THREE IN THE MORNING DRESS", rarity = "Epic", get = card("threeam"), color = "3AD850", fx = "midnight", idle = "prim", pants = 7601196569,
	wear = { { "DressSkirt", 113469028376780, { layer = 2 } } }, note = "It is always about that time." })

------------------------------------------------------------------ HIGH DAYS
skin("seasons", "john", "john_pumpkin", { name = "WHAT PUMPKIN?", rarity = "Rare", buy = true, season = "halloween", color = "F08A1E", fx = "leaves", bare = true, shirt = 70594814340315, pants = 8493755497,
	wear = { { "Hat", 14714870398 } }, note = "There was a pumpkin here a minute ago." })
skin("seasons", "dave", "dave_bones", { name = "DEAD DAVE NUMBER FOUR", rarity = "Rare", buy = true, season = "halloween", color = "F06A1E", fx = "leaves", pants = 7845213321,
	wear = { { "Shirt", 81306774704836, { layer = 3 } } }, note = "There are a few of him lying about. He thought that somebody ought to make it festive." })
skin("seasons", "kanaya", "kanaya_drinker", { name = "RAINBOW DRINKER", rarity = "Epic", buy = true, season = "halloween", color = "F0F4EC", fx = "glow", idle = "prim", shirt = 14686380984, pants = 14686386185,
	wear = { { "Jacket", 127233738701254, { layer = 3 } }, { "Face", 76985235498571 } }, note = "She only ever read about them. Then she died, got up, and glowed in the dark with rage." })
skin("seasons", "karkat", "karkat_perigee", { name = "PERIGEE'S LEAST WILLING HELPER", rarity = "Rare", buy = true, season = "perigee", color = "C8322E", fx = "snow", pants = 14686269936,
	wear = { { "Sweater", 113982199252382, { layer = 3 } }, { "Hat", 15532370865 } }, note = "It's a holiday about a monstrous lusus coming down your chimney. Humans took the fun out of it." })
skin("seasons", "jade", "jade_perigee", { name = "HOME FOR THE HOLIDAYS", rarity = "Rare", buy = true, season = "perigee", color = "3AA84A", fx = "snow", pants = 87315457644622,
	wear = { { "Sweater", 134401192315621, { layer = 3 } }, { "Hat", 101081303 } }, note = "She hung a stocking up for the dog. The dog brought back a whole tree." })
skin("seasons", "rose", "rose_perigee", { name = "KNITTED UNDER PROTEST", rarity = "Rare", buy = true, season = "perigee", color = "A85AE0", fx = "snow", idle = "prim",
	wear = { { "Sweater", 107479030043683, { layer = 3 } }, { "Neck", 121538572174857 } }, note = "Her mother has framed the pattern. It's a very aggressive frame." })
skin("seasons", "john", "john_birthday", { name = "THIRTEEN YEARS OLD TODAY", rarity = "Rare", buy = true, season = "fourthirteen", color = "3AD860", fx = "confetti", idle = "bouncy", shirt = 79460465099973, pants = 8493755497,
	wear = { { "Hat", 5199296786 } }, note = "A young man stands in his bedroom. It's his birthday, and there is so much cake." })
skin("seasons", "karkat", "karkat_wriggling", { name = "WRIGGLING DAY", rarity = "Rare", buy = true, season = "sixtwelve", color = "8A8A96", fx = "confetti", shirt = 139077854836371, pants = 14686269936,
	wear = { { "Hat", 12860031776 } }, note = "He has told everybody not to do anything, and is furious that nobody did." })

------------------------------------------------------------------ THINGS THAT HAPPENED
skin("secret", "rose", "rose_grimdark", { name = "GRIMDARK", rarity = "Secret", get = stat("secrets", 10, "Solve ten secrets."), color = "6A2AB8", fx = "horrors", idle = "grim", body = "5C5866", pants = 9284876484, shirt = 74333864486202,
	wear = { { "Back", 5644420617 } }, note = "She went to ask the gods of the outer dark one question, and brought the voice back with her." })
skin("secret", "aradia", "aradia_bot", { name = "ARADIABOT", rarity = "Secret", get = stat("primes", 100, "Defeat 100 Primes."), color = "5A7AF0", fx = "sparks", idle = "rigid", body = "9A9AA2", shirt = 12321713364, pants = 12321716936,
	note = "Equius built her a body. He built in a chip that would make her like him. She found the chip." })
skin("secret", "dave", "dave_sprite", { name = "DAVESPRITE", rarity = "Secret", get = secret("fourthirteen", "Defeat something at 4:13 on the session's clock."), color = "FF9A1E", fx = "sprite", idle = "adrift", body = "FFA53A", shirt = 111340443716843,
	wear = { { "Back", 80046916895669 } }, note = "He came back from the future that went wrong, put himself in a sprite with a dead bird, and made it look easy." })
skin("secret", "karkat", "karkat_ecto", { name = "ECTOBIOLOGIST ON DUTY", rarity = "Secret", get = stat("bonds", 20, "Find out what 20 pairs of people are to each other."), color = "4AE04A", fx = "slime", shirt = 14686249701, pants = 14686269936,
	wear = { { "Jacket", 15628395409, { layer = 3 } }, { "Face", 14959896165 } }, note = "He made everybody in a machine, in one afternoon, and then found out what it was that he'd got wrong." })

------------------------------------------------------------------ MASTERED: one each, for the tenth level of their mastery (shared/Mastery). Never sold, never found.
-- What they would have on if they had won at being themselves. All 36 share the ring of ten pips on the floor (client/SkinFX), so that anybody can see what it took.
local function master(who, name, note, wear, shirt, pants) -- flat printed clothes only, no layered ones: the owner's rule for these
	local d = { name = name, rarity = "Mastery", get = { text = "Level ten of " .. first(who) .. "'s mastery.", has = function(p) return Mastery.mastered(p, who) end },
		fx = "m_" .. who, shirt = shirt or nil, pants = pants, wear = wear, note = note }
	skin("mastery", who, who .. "_mastery", d)
end
master("john", "THE GREAT EGBERT", "Pick a card. No, not that one. That one's stuck to a bucket.",
	{ { "Hat", 94953371875574 }, { "Shoulder", 17418920089 } }, 122236576813647, 7467786950)
master("rose", "WIZARDRY, UNABRIDGED", "She wrote four hundred pages about wizards as a sort of joke. The robe isn't a joke.",
	{ { "Hat", 17383030383 }, { "Back", 124112367885648 }, { "Waist", 121976590479168 } }, 79609742959886, 114707651218289)
master("dave", "AN ACTUAL KNIGHT", "It took him this long to look it up. He kept the headphones, because he isn't an animal.",
	{ { "Back", 131462664172355 }, { "Hat", 16526234952 } }, 18512895150, 18512895230)
master("jade", "KEEPER OF THE LAST FROG", "There's a whole universe in the cape. She hemmed it herself, and lost a needle in it somewhere.",
	{ { "Hat", 97461204617892 }, { "Back", 107459450054116 } }, 101238509, 101239358)
master("jane", "PRIVATE AND CONFIDENTIAL", "She has worked out who did it. She'd like everybody in the drawing room, and nobody near the cake.",
	{ { "Hat", 107216331320647 }, { "Waist", 88299024367985 } }, 5382520653, 6653707578)
master("roxy", "SHE WAS NEVER HERE", "Lights off, goggles down, in through the skylight, out with your lunch.",
	{ { "Neck", 98697548025315 }, { "Hat", 139860915380619 }, { "Back", 17832571151 } }, 6209664768, 16183079048)
master("dirk", "THE LAST SWORDSMAN ON EARTH", "He was, technically, for sixteen years. There was a lot of sea, and nobody to tell him the hat was too much.",
	{ { "Hat", 94881454376093 }, { "Back", 127079733947853 } }, 140094232624936, 12713419107)
master("jake", "MATINEE IDOL", "The scarf does nothing for the cold. It does a great deal for the scene where he jumps off the aeroplane.",
	{ { "Hat", 108016234438320 }, { "Front", 106119899629338 } }, 114681132323869, 18482980377)
master("aradia", "WHAT LIES BENEATH", "She always wanted to dig for things. The things she digs for sometimes sit up, and they get on very well.",
	{ { "Hat", 113634388638669 }, { "Waist", 90619652864169 }, { "Shoulder", 17589905667 } }, 89813257899233, 6579098508)
master("vriska", "THE HOUSE ALWAYS WINS", "You can check the dice. She'd love you to check the dice.",
	{ { "Hat", 109439438050202 }, { "Shoulder", 133031670103067 }, { "Back", 8783429183 }, { "Waist", 18512660103 } }, 11671392249, 11960246495)
master("karkat", "THRESHECUTIONER", "It fits. He has been practising the face that goes with it since he was four sweeps old.",
	{ { "Hat", 104964256853138 }, { "Shoulder", 123041285968657 }, { "Back", 115180320219775 } }, 72318792226002, 5439840950)
master("kanaya", "MAISON MARYAM", "Every seam is hers. The scissors are bigger than they need to be, and she won't be taking questions.",
	{ { "Neck", 108726507545357 }, { "Back", 119521727399466 } }, 11705622737, 127239045252199)
master("terezi", "HER TYRANNY PRESIDES", "The wig smells of vanilla and the robe smells of victory. Court is in session wherever she sits down.",
	{ { "Hat", 15047796605 }, { "Neck", 76403068895384 }, { "Back", 6788116513 } }, 17419732752, 9777633420)
master("sollux", "ROOT ACCESS", "He built the whole thing out of spare parts in one night, and he's already sick of it.",
	{ { "Back", 118933646517155 } }, 114633619844564, 136106626372677)
master("nepeta", "HUNTRESS OF HEARTS", "She has a wall for this. The arrows are to help it along.",
	{ { "Back", 135347473924224 }, { "Shoulder", 102141761014582 }, { "Hat", 17562555636 } }, 14876178074, 80968773216282)
master("equius", "THE PERFECT BUTLER", "He has been given orders. He has been given orders, and a tray. He'll need that towel.",
	{ { "Neck", 116468231836194 }, { "Front", 122100418294530 }, { "Shoulder", 123023373641597 } }, 6113999017, 6177082042)
master("gamzee", "MIRTHFUL MAJESTY", "Every carnival has somebody at the head of it. He got there by standing still while it formed up behind him.",
	{ { "Hat", 72102982225944 }, { "Neck", 77341467731733 } }, 17076444516, 17076380910)
master("tavros", "PUPA PAN HIMSELF", "He never grew up, he learned to fly, and he crowed about it. Quietly, and then a bit louder.",
	{ { "Hat", 85048379211159 }, { "Back", 119017229573018 } }, 100806601018169, 130613357314424)
master("eridan", "HIS ROYAL HIGHNESS, ACTUALLY", "He told you he was royalty. He'd like it noted that he told you.",
	{ { "Back", 120256142292363 }, { "Hat", 12660372393 } }, 133056533488018, 129882662676887)
master("feferi", "EMPRESS OF THE GLUB", "The crown grew on her, over some years, in a reef she's fond of. It has a few tenants.",
	{ { "Hat", 101655174147878 }, { "Neck", 18151618871 }, { "Shoulder", 81588809147892 } }, false, 166270853)
master("damara", "THE HOUR SHE WAS OWED", "The coat was a present to herself. So was the clock. It's stopped at the moment she stopped being nice.",
	{ { "Back", 128514317319940 } }, 116725116669160, 7579006532)
master("rufioh", "SEASON ONE, EPISODE ONE", "The scarf moves even when there's no wind. He practised standing where there might be some.",
	{ { "Hat", 15838892499 }, { "Back", 139526328004743 } }, 17293487170, 11848466154)
master("mituna", "PRO TOUR", "He wears the helmet now. He says it's for the look of it, and Latula says that it's for his head.",
	{ { "Hat", 76053808332378 }, { "Back", 74111915319694 } }, 17586566201, 130345072068423)
master("kankri", "VALEDICTORIAN", "He was given three minutes for the speech. That was in the spring.",
	{ { "Hat", 126963640997747 }, { "Back", 13007252559 } }, 6332040854, 5083269989)
master("meulin", "NUMBER ONE FAN", "She's in the front row of everybody's love life, with a light in each hand.",
	{ { "Hat", 7852124988 }, { "Waist", 14475222902 } }, 84873486642860, 119318579678760)
master("porrim", "MOTH TO NOBODY'S FLAME", "She made the wings out of what was left when she'd finished the gown. There was exactly enough. There always is.",
	{ { "Neck", 17688805981 }, { "Back", 73959220325001 } }, 72855953889597, 124433761494058)
master("latula", "INSERT COIN", "Rad enough that it needed a chain. The chain has a controller on it. The controller works.",
	{ { "Face", 78725067910307 }, { "Neck", 88713813628956 } }, 111547560409223, 12284686878)
master("aranea", "PROFESSOR EMERITA", "Office hours are all of them. She's bringing a chain so that nobody walks off with the good part.",
	{ { "Back", 18388716407 }, { "Face", 18959455115 } }, 132104252497936, 13105082728)
master("kurloz", "THE BARON OF QUIET", "You can hear every bone in it rattle, except that you can't.",
	{ { "Hat", 112313328253774 }, { "Back", 88031002306578 } }, 103300974488289, 11427821475)
master("horuss", "CHIEF ENGINEER OF HIMSELF", "It has two boilers, eleven gauges and one mood, and the mood is delighted.",
	{ { "Hat", 81495327132624 }, { "Back", 137918266067397 } }, 114240021517642, 85256880486323)
master("cronus", "ONE NIGHT ONLY", "He can really play it, is the annoying thing.",
	{ { "Back", 102425071276238 } }, 131909608875032, 93829637821311)
master("meenah", "ALL HERS NOW", "She didn't want to be empress. She only wanted the money, the hat, the coat, and for everybody to do as they were told.",
	{ { "Neck", 118367620399785 }, { "Hat", 101876888137997 } }, 103298031232741, 2597732744)
master("bro", "THE MAN HOLDING THE STRINGS", "White, pressed, and without a mark on it. That's how you know he won.",
	{ { "Shoulder", 16708445640 }, { "Back", 108870341452065 } }, 12217027202, 10702061077)
master("mom", "BLACK TIE LABORATORY", "She came straight from the party, or she's going straight to one. The satellite is hers.",
	{ { "Neck", 5132738983 }, { "Back", 83199913796404 } }, 6669252959, 170850349)
master("grandpa", "THE ONE THAT DIDN'T GET AWAY", "He'll tell you how he came by it. Sit down first, and get yourself something to eat.",
	{ { "Hat", 118078213555447 }, { "Back", 99226957988817 } }, 340240417, 5712016970)
master("dad", "HEAD OF THE KITCHEN", "The cake is still warm. He's proud of the cake, and he's prouder of you.",
	{ { "Hat", 12316320068 }, { "Shoulder", 6934184520 }, { "Back", 1016164480 } }, 14908492747, 11722775839)

------------------------------------------------------------------ reading a save
function K.earned(p, id) local d = K.list[id] return d.get ~= nil and d.get.has(p) end
function K.has(p, id)
	local d = K.list[id]
	if not d then return false end
	return d.cost ~= nil and p.Skins ~= nil and p.Skins[id] == true or d.cost == nil and d.get.has(p)
end
function K.worn(p, who) -- the skin somebody has on, if it's still theirs to wear
	local id = p.Wear and p.Wear[who]
	return id and K.list[id] and K.list[id].who == who and K.has(p, id) and K.list[id] or nil
end
function K.on(set) local out = {} for _, id in K.order do if K.list[id].set == set then table.insert(out, id) end end return out end
function K.of(who) local out = {} for _, id in K.order do if K.list[id].who == who then table.insert(out, id) end end return out end
function K.count(p, ids) local n = 0 for _, id in ids or K.order do if K.has(p, id) then n += 1 end end return n end
function K.set(id) for _, s in K.sets do if s.id == id then return s end end end

-- three a week cost a quarter less, the same three for everybody. They are never the only way to get anything.
K.OFF = 0.75
local pool = {}
for _, id in K.order do if K.list[id].cost and not K.list[id].season then table.insert(pool, id) end end
function K.featured(week)
	local rng, left, out = Random.new((week or os.time() // 604800) * 31 + 8), table.clone(pool), {}
	for i = 1, 3 do out[i] = table.remove(left, rng:NextInteger(1, #left)) end
	return out
end
function K.price(id) return math.floor(K.list[id].cost * (table.find(K.featured(), id) and K.OFF or 1)) end
function K.where(p, id) -- what stands between a save and a skin, or nil if nothing does but the price
	local d = K.list[id]
	if d.get and not d.get.has(p) then return d.get.text end
	if d.season and not K.inSeason(d.season) then return "Comes back for " .. K.seasons[d.season].name .. ", " .. K.seasons[d.season].when .. "." end
end

------------------------------------------------------------------ whole collections, and the plates they give
Progress.extra.skins = function(p) return (K.count(p)) end
K.PAY = { set = 250, who = 400 } -- grist for every skin in it
K.plates = {}
for _, s in K.sets do K.plates[s.id] = { id = s.id, name = s.name, left = s.left, right = s.right, color = s.color, ids = K.on(s.id), pay = K.PAY.set } end
for _, who in Characters.order do
	local ids = {}
	for _, id in K.of(who) do if K.list[id].set ~= "mastery" then table.insert(ids, id) end end -- as it was before there was mastery: nobody's plate got further away
	if #ids >= 2 then K.plates["w_" .. who] = { id = "w_" .. who, who = who, name = first(who):upper() .. "'S WHOLE WARDROBE", left = "★", right = "★", color = Characters.list[who].color, ids = ids, pay = K.PAY.who } end
end
for _, who in Characters.order do -- the fifth level of somebody's mastery
	local m = Mastery.list[who]
	K.plates[Mastery.TITLE .. who] = { id = Mastery.TITLE .. who, mastery = who, name = m.title, left = "◆", right = "◆", color = Mastery.color(who), ids = {}, pay = 0 }
end
K.plates.patron = { id = "patron", name = "PATRON", left = "★", right = "★", color = "F2C84B", ids = {}, pay = 0, own = "patron" } -- not a collection's: it comes with a pass (shared/Shop)
function K.whole(p, id) return not K.plates[id].own and not K.plates[id].mastery and K.count(p, K.plates[id].ids) == #K.plates[id].ids end
function K.gotPlate(p, id) local d = K.plates[id] if d.own then return Shop.owns(p, d.own) elseif d.mastery then return Mastery.owns(p, d.mastery, "plate") end return p.SkinPay ~= nil and p.SkinPay[id] == true end
function K.plated(p) return p.Plate and K.plates[p.Plate] and K.gotPlate(p, p.Plate) and K.plates[p.Plate] or nil end -- the one they wear


do -- self-check
	local p = { Owned = { jane_GT = true }, Skins = {}, Wear = {}, SkinPay = {}, Cards = {}, Stats = {}, Secrets = {}, Clears = {}, Files = {} }
	assert(K.where(p, "jane_trick") == nil and K.where(p, "roxy_trick") ~= nil, "a trickster has to have been a god first")
	assert(not K.has(p, "jane_trick"), "earned isn't bought")
	p.Skins.jane_trick, p.Wear.jane = true, "jane_trick"
	assert(K.has(p, "jane_trick") and K.worn(p, "jane").id == "jane_trick" and K.worn(p, "dave") == nil, "bought is worn")
	p.Wear.dave = "jane_trick"
	assert(K.worn(p, "dave") == nil, "nobody wears somebody else's")
	local function at(m, d) return os.time({ year = 2026, month = m, day = d, hour = 12 }) end
	assert(K.inSeason("perigee", at(12, 25)) and K.inSeason("perigee", at(1, 2)) and not K.inSeason("perigee", at(2, 1)) and K.inSeason("halloween", at(10, 31)) and not K.inSeason("halloween", at(4, 13)), "holidays")
	local f = K.featured(5)
	assert(f[1] ~= f[2] and f[2] ~= f[3] and f[1] ~= f[3], "three different ones")
	assert(#K.on("mastery") == #Characters.order and not K.list.john_mastery.cost and not K.has(p, "john_mastery") and not K.gotPlate(p, "m_john"), "one each, and never sold")
	for _, s in K.sets do assert(#K.on(s.id) > 0, "an empty collection: " .. s.id) end
end

return K
