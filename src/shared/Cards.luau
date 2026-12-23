--[[ The captchalogue album: every card there is, what is on it, how it is found, and what the alchemiter makes out of two or three of them.
- Most cards are read from what a save already keeps (character files, the Trophy Hall, the Ancestor Archive), so nothing is kept twice and
  nobody starts from nothing. Only objects picked up and things made are new: p.Cards[id] = true.
- A recipe is cards joined with && or ||, and && binds first, as in the comic. They are the ones the kids really make: pages 2535 and 2953 to
  2961 (John), 3639 (a code from Davesprite, 3592), 3703 to 3712 (Rose), 3721 to 3741 (Dave), 5047 to 5068 (Jade).
- Every card has an eight-character code. A made thing's code really is the AND or the OR of the codes that went in, 6 bits to a character: the
  pogo ride's and the hammer's (2425, 2427) really do give the Pogo Hammer's. Typing a code in makes a copy, for more grist.
- Trinkets are worn two at a time, one to a place, and act as a small boon from the start of a session (Progress.boons, server/Cards). Each does
  a little more for whoever it belongs to. Never in a strife, never by chance, never for Robux.
- A weapon is only a look for whoever it was made for. Damage doesn't change.
A profile keeps p.Cards = { [id] = true }, p.Trinkets = { up to two ids }, p.Looks = { [character] = weapon card }, p.CardPay = { [page] = steps paid }.
What the objects look like is shared/Things. ]]

local Shared = script.Parent
local Characters = require(Shared.Characters)
local Progress = require(Shared.Progress)
local Research = require(Shared.Research)
local Exhibits = require(Shared.Exhibits)
local FoeFiles = require(Shared.FoeFiles)
local Ancestors = require(Shared.Ancestors)
local Content = require(Shared.Content)

local K = {}
K.list, K.order = {}, {}
K.SLOTS = 2
K.PREFIX = "tk_" -- a trinket among the boons; "tk_x_own" is the same one on the character it belongs to
K.pages = {
	{ id = "people", name = "PEOPLE" }, { id = "foes", name = "CREATURES" }, { id = "arms", name = "WEAPONS" }, { id = "keeps", name = "KEEPSAKES" },
	{ id = "objects", name = "OBJECTS" }, { id = "made", name = "ALCHEMY" }, { id = "rare", name = "RARITIES" },
}
K.rarity = {
	Common = { color = Progress.rarity.Common.color, cost = 150 }, Rare = { color = Progress.rarity.Rare.color, cost = 400 }, Epic = { color = Progress.rarity.Epic.color, cost = 1000 },
	Unique = { color = "BD2438", cost = 5000 },
}
K.STEPS = { { at = 0.5, each = 15 }, { at = 1, each = 50 } } -- what half a page and a whole one pay, for every card on it

local function add(page, id, d)
	assert(not K.list[id], "two cards called " .. id)
	d.id, d.page = id, page
	K.list[id] = d
	table.insert(K.order, id)
end

------------------------------------------------------------------ read from the rest of the save
local function first(id) return Characters.list[id].name:match("^%S+") end
for _, id in Characters.order do
	local c, g = Characters.list[id], Research.group(id)
	add("people", "p_" .. id, { name = c.name:upper(), who = id, rarity = g == "guardian" and "Epic" or c.price == 0 and "Common" or "Rare", note = c.classpect .. ". " .. c.specibus .. ".",
		where = "Become them, or repair a quarter of their file.", has = function(p) return p.Owned[id .. "_O"] == true or Research.percent(p, id) >= 25 end })
	add("arms", "w_" .. id, { name = (first(id) .. "'S " .. c.specibus):upper(), who = id, model = c.model, kind = c.weapon, color = c.weaponColor, rarity = g == "guardian" and "Epic" or c.price == 0 and "Common" or "Rare",
		note = "What " .. first(id) .. " fights with.", where = "Clear " .. Research.PLAY .. " floors as " .. first(id) .. ".", has = function(p) return Research.has(p, id, "play") end })
	local it = Research.files[id].item
	add("keeps", "k_" .. id, { name = it[1], keepsake = id, who = id, rarity = g == "guardian" and "Epic" or g == "beta" and "Common" or "Rare", note = it[2],
		where = "It is where " .. first(id) .. " is from: " .. (Content.floors[Research.files[id].home] and Content.floors[Research.files[id].home].name or "somewhere") .. ".", has = function(p) return Research.has(p, id, "item") end })
end
local HARD = { blackking = true, jacknoir = true, condesce = true, snowman = true, bro = true, lilcal = true }
for _, f in Exhibits.foes do
	add("foes", "f_" .. f.id, { name = FoeFiles.name(f.id):upper(), foe = f.id, rarity = HARD[f.id] and "Epic" or (f.room == "main") and "Common" or "Rare", note = f.note,
		where = "Beat them.", has = function(p) return Exhibits.foe(p, f.id) == 2 end })
end
for _, d in Exhibits.docs do
	add("rare", "d_" .. d.set:lower() .. "_" .. d.id, { name = d.title, doc = d, color = d.color, rarity = d.set == "Lore" and "Common" or "Rare", note = "It can be read again in the Trophy Hall.",
		where = Exhibits.hint[d.set]:sub(1, 1) .. Exhibits.hint[d.set]:sub(2):lower() .. ".", has = function(p) return Exhibits.doc(p, d) end })
end
for _, id in Characters.order do
	local c = Characters.list[id]
	if c.gtRung then
		add("rare", "g_" .. id, { name = (first(id) .. ", " .. c.classpect):upper(), who = id, form = "GT", rarity = "Epic", note = "Asleep on the right bed at the right time, and up again as this.",
			where = "Take " .. first(id) .. " through their trial.", has = function(p) return p.Owned[id .. "_GT"] == true end })
	end
end
for _, id in Ancestors.order do
	local a = Ancestors.list[id]
	add("rare", "a_" .. id, { name = a.heirloom.name:upper(), ancestor = id, color = a.color, rarity = "Epic", note = a.heirloom.text, where = "Finish a file in the Ancestor Archive.",
		has = function(p) return Ancestors.percent(p, id) >= 100 end })
end

------------------------------------------------------------------ objects: they lie about on the floors named, one or two to a floor
local J, R, D, H = { "johnhouse", "lowas" }, { "rosehouse", "lolar" }, { "daveapt", "lohac" }, { "jadehouse", "lofaf" }
local function object(id, at, name, note, rarity) add("objects", id, { name = name, thing = id, at = at, rarity = rarity or "Common", note = note }) end
object("pogo", J, "A POGO RIDE", "A green slime ghost on a spring. It has hurt everybody who ever trusted it.")
object("hammer", J, "A HAMMER", "Just a hammer. Everybody starts somewhere.")
object("ghostshirt", J, "A GHOST SHIRT", "White, with a small green ghost that is very pleased with itself.")
object("goodsuit", J, "A GOOD WHITE SUIT", "For occasions. There haven't been any so far.")
object("wiseguy", J, "THE WISE GUY BOOK", "One of a boy's favourite books: how to be clever with cards, coins and other people's patience.")
object("glasses", { "johnhouse", "jadehouse", "lowas" }, "A PAIR OF GLASSES", "Without these, certain people walk into doors.")
object("handheld", J, "A HANDHELD COMPUTER", "Small and grey. It has a stylus somewhere. It hasn't got a stylus.")
object("sledge", J, "A SLEDGEHAMMER", "For problems that a hammer only annoys.")
object("sassacre", J, "COLONEL SASSACRE'S BIG BOOK", "Jokes, japes and pranks, unabridged. Weighs as much as the joke's victim.", "Rare")
object("telescope", J, "A TELESCOPE", "Somebody took it off its tripod. The tripod is taking it badly.")
object("ectoplasm", { "lowas", "lolar", "lohac", "lofaf" }, "BLUE ECTOPLASM", "Cold, wet and slightly somebody's grandmother.", "Rare")
object("umbrella", { "johnhouse", "rosehouse", "lolar" }, "AN UMBRELLA", "It has been lying in a study for years, waiting to be somebody's weapon.")
object("razor", J, "A STRAIGHT RAZOR", "Dad's, and spotless. He'd like it back.")
object("laptop", R, "A LAPTOP", "Its battery is nearly flat. It is always nearly flat.")
object("hub", { "rosehouse", "lolar", "veil" }, "A GREEN HUB", "Power and a signal, out of the floor of a laboratory nobody was meant to find.", "Rare")
object("hairband", R, "A HAIRBAND", "Plain. It holds back hair, and nothing else that she is holding back.")
object("salamander", { "lowas", "lolar" }, "A SALAMANDER", "A code for one, anyway. The salamander has other plans today. Glub.")
object("eldritchplush", R, "AN ELDRITCH PLUSH", "Handmade: something from the furthest ring with buttons for eyes. Good for hugging.", "Rare")
object("yarn", R, "A BALL OF YARN", "Lilac. The cat has seen it.")
object("knittings", R, "SOME KNITTING", "A scarf, or a creature, or a scarf for a creature with a great many necks.")
object("pillow", { "rosehouse", "lolar", "derse" }, "A VELVET PILLOW", "One half of a war between a mother and a daughter, and very soft.")
object("squidshirt", R, "A SQUIDDLE SHIRT", "A happy purple tangle on the front. It's thinking about you.")
object("contraband", { "lohac", "derse" }, "RUBY CONTRABAND", "A frog cut out of one red stone. Frogs are against the law on Derse, and this one doubly so.", "Rare")
object("hellajeff", D, "A DRAWING OF HELLA JEFF", "Bad on purpose. It took hours.")
object("skateboard", D, "A SKATEBOARD", "Found on a roof, where nobody sensible would use one.")
object("timetables", { "lohac", "daveapt" }, "THE TIMETABLES", "Two turntables on gears. Scratch one and it is a little earlier.", "Rare")
object("computer", D, "A COMPUTER", "It glows, it hums, and there is a comic open on it that nobody understands.")
object("camera", D, "A CAMERA", "For taking pictures of dead things and your own reflection.")
object("blankcard", { "daveapt", "lohac", "johnhouse", "rosehouse", "jadehouse" }, "A BLANK CAPTCHALOGUE CARD", "A card with a picture of a card on it. Don't think about it for long.")
object("puppettux", D, "A RED PLUSH TUXEDO", "Soft, red, with a record on the chest. Formal from a distance.", "Rare")
object("crewposter", { "daveapt", "jadehouse", "derse" }, "A POSTER OF THE MIDNIGHT CREW", "Four gentlemen, four hats and no alibi.")
object("feltposter", { "daveapt", "jadehouse", "derse" }, "A POSTER OF THE FELT", "Fifteen of them, all green. The hats have numbers.")
object("gamebro", D, "A GAMEBRO MAGAZINE", "Reviews by people who like games less than you do, bro.")
object("earmuffs", H, "A PAIR OF EARMUFFS", "White and fluffy. The island is not that cold.")
object("lunchtop", H, "THE LUNCHTOP", "A lunchbox that is a computer that is a lunchbox. Something in it is still good to eat.", "Rare")
object("crystalball", { "jadehouse", "lofaf", "rosehouse" }, "A CRYSTAL BALL", "You can see everybody in it, except whoever you are looking for.", "Rare")
object("eightball", H, "A MAGIC 8 BALL", "Ask it anything. It isn't sure.")
object("portrait", H, "A PORTRAIT OF HER GRANDFATHER", "One of a great many round the house. This is one where he isn't posing with something he shot.", "Rare")
object("jadeshirt", H, "A DRESS WITH A DOG ON IT", "White, with a blue dog's head. She has more shirts than days.")
object("greensheets", { "jadehouse", "lofaf", "prospit" }, "GREEN SUN BEDSHEETS", "Little suns all over them. You sleep well under these, and somewhere else.", "Rare")

------------------------------------------------------------------ made at the alchemiter
-- made: { a, op, b, op, c }. cost: grist, or its rarity's. trinket: { on = the place it is worn, mods, text, own = who gets more, also = how much more }. weapon: whose look it is.
local function made(id, d) d.thing = d.thing or not d.weapon and id or nil add("made", id, d) end
made("w_pogohammer", { name = "POGO HAMMER", made = { "pogo", "&&", "hammer" }, weapon = "john", model = "pogo_hammer", rarity = "Rare", cost = 600, note = "It hits you and then it bounces. Sometimes the other way round." })
made("hammerhead", { name = "HAMMERHEAD POGO RIDE", made = { "pogo", "||", "hammer" }, rarity = "Rare", note = "The same two cards, joined the wrong way. Nobody can say it isn't a hammer.",
	trinket = { on = "FEET", mods = { jump = 0.35 }, text = "Jump 35% higher.", own = { "john" }, also = { speed = 0.04 } } })
made("ghostsuit", { name = "GREEN SLIME GHOST SUIT", made = { "goodsuit", "&&", "ghostshirt" }, rarity = "Common", note = "Smart, and slightly haunted at the pocket." })
made("wiseguysuit", { name = "WISE GUY SLIME SUIT", made = { "ghostsuit", "||", "wiseguy" }, rarity = "Rare", note = "Cards come out of the sleeves whether you want one or not. It's what he wears from then on." })
made("goggles", { name = "SERIOUS BUSINESS GOGGLES", made = { "glasses", "&&", "handheld" }, rarity = "Common", note = "Messages arrive on the inside of your glasses, so there's no getting away from your friends.",
	trinket = { on = "FACE", mods = { crit = 0.05 }, text = "+5% critical chance.", own = { "john" }, also = { crit = 0.02 } } })
made("w_sassacrusher", { name = "TELESCOPIC SASSACRUSHER", made = { "sledge", "||", "sassacre", "&&", "telescope" }, weapon = "john", model = "telescopic_sassacrusher", rarity = "Rare", cost = 1500, note = "Folds up small. Comes down like a library." })
made("gauntlet", { name = "REMOTE GHOST GAUNTLET", made = { "k_john", "&&", "ectoplasm", "||", "handheld" }, rarity = "Rare", note = "A big blue hand that does what your hand does, over there.",
	trinket = { on = "HAND", mods = { cdr = 0.06 }, text = "Abilities recharge 6% faster.", own = { "john" }, also = { cdr = 0.03 } } })
made("barbers", { name = "BARBER'S BEST FRIEND", made = { "umbrella", "&&", "razor" }, rarity = "Common", note = "Opens like an umbrella. Do not open it like an umbrella.",
	trinket = { on = "HAND", mods = { armor = 0.05 }, text = "Take 5% less damage.", own = { "dad" }, also = { armor = 0.03 } } })
made("w_fearnoanvil", { name = "FEAR NO ANVIL", code = "WIin189Q", weapon = "john", model = "fear_no_anvil", rarity = "Unique", cost = 5000, note = "It should have cost half a million grist. Somebody thought of making it smaller.",
	where = "Nothing you own makes this. Somebody from a future that went wrong has the code for it. Befriend him." })
made("hubtop", { name = "HUBTOP", made = { "laptop", "&&", "hub" }, rarity = "Common", note = "A laptop with its own power and its own signal. It never has to be plugged in again." })
made("hubtopband", { name = "HUBTOPBAND", made = { "hubtop", "&&", "hairband" }, rarity = "Rare", note = "The whole computer, on your head, with a green glass over one eye.",
	trinket = { on = "HEAD", mods = { aspect = 0.15 }, text = "Your Aspect Vial fills 15% faster.", own = { "rose" }, also = { aspect = 0.1 } } })
made("salamancer", { name = "HUGGABLE SOFT SALAMANCER PLUSH", made = { "salamander", "||", "eldritchplush" }, rarity = "Rare", note = "It has read forbidden books. It did not understand them. Glub.",
	trinket = { on = "POCKET", mods = { hp = 15 }, text = "+15 max health.", own = { "rose" }, also = { hp = 8 } } })
made("wizardyarn", { name = "SILKEN WIZARDBEARD YARN", made = { "k_mom", "&&", "yarn" }, rarity = "Rare", note = "Spun out of a pewter beard. It has magical properties, and it says so on the label.",
	trinket = { on = "POCKET", mods = { cdr = 0.03, aspect = 0.08 }, text = "Abilities recharge 3% faster and your Aspect Vial fills 8% faster.", own = { "rose", "mom" }, also = { cdr = 0.02 } } })
made("squiddledress", { name = "VELVET SQUIDDLEKNIT DRESS", made = { "knittings", "&&", "pillow", "||", "squidshirt" }, rarity = "Rare", note = "The most comfortable thing anybody ever went grimdark in." })
made("w_thorns", { name = "THORNS OF OGLOGOTH", made = { "w_rose", "&&", "k_rose" }, weapon = "rose", model = "thorns_of_oglogoth", rarity = "Epic", cost = 3500, note = "The needles have read the book. They whisper while you work." })
made("w_ribbitar", { name = "SCARLET RIBBITAR", made = { "w_dave", "&&", "contraband" }, weapon = "dave", model = "scarlet_ribbitar", rarity = "Epic", cost = 3500, note = "A sword with a frog in it. It's a frog sword. You can stop asking." })
made("w_sord", { name = "SORD.....", made = { "k_bro", "&&", "hellajeff" }, weapon = "dave", model = "sord", rarity = "Rare", cost = 0, note = "It costs nothing, and that's too much. It can hardly be held at all." })
made("unrealair", { name = "UNREAL AIR", made = { "skateboard", "&&", "hellajeff" }, rarity = "Rare", cost = 0, note = "It goes up. That's the only thing it does. It doesn't know about down.",
	trinket = { on = "FEET", mods = { speed = 0.05 }, text = "+5% move speed.", own = { "dave", "latula", "mituna" }, also = { speed = 0.03 } } })
made("turntop", { name = "TURNTOP", made = { "timetables", "&&", "computer" }, rarity = "Epic", note = "Time travel, and somewhere to keep your music while you do it.",
	trinket = { on = "HAND", mods = { cdr = 0.05, speed = 0.03 }, text = "Abilities recharge 5% faster. +3% move speed.", own = { "dave" }, also = { cdr = 0.03 } } })
made("vintagegamebro", { name = "VINTAGE GAMEBRO", made = { "gamebro", "&&", "timetables" }, rarity = "Common", note = "The same magazine from long ago. The jokes were already old." })
made("captcharoid", { name = "CAPTCHAROID CAMERA", made = { "camera", "&&", "blankcard" }, rarity = "Rare", note = "Takes a picture of a thing and hands you its code. Everybody else has been doing it by hand.",
	trinket = { on = "POCKET", mods = { grist = 0.15 }, text = "+15% grist in sessions.", own = { "dave" }, also = { grist = 0.1 } } })
made("fouraces", { name = "FOUR ACES SUITED", made = { "puppettux", "&&", "crewposter" }, rarity = "Rare", note = "Black on black. You feel like robbing something and playing cards about it." })
made("feltduds", { name = "FELT DUDS", made = { "puppettux", "&&", "feltposter" }, rarity = "Rare", note = "Green all over. Nobody in it has ever been on time." })
made("lunchmuffs", { name = "LUNCHMUFFS", made = { "earmuffs", "&&", "lunchtop" }, rarity = "Rare", note = "Warm ears, a full computer, and a faint smell of sandwich.",
	trinket = { on = "HEAD", mods = { aspect = 0.1, hp = 6 }, text = "Your Aspect Vial fills 10% faster. +6 max health.", own = { "jade" }, also = { aspect = 0.08 } } })
made("eclectica", { name = "DRESS OF ECLECTICA", made = { "portrait", "&&", "jadeshirt" }, rarity = "Rare", note = "Blue ruffles, blue shoes, and her grandfather's idea of colour." })
made("clearball", { name = "TRANSPARENT MAGIC 8 BALL", made = { "crystalball", "&&", "eightball" }, rarity = "Epic", note = "You can see the answer coming. It still isn't sure.",
	trinket = { on = "POCKET", mods = { reroll = 1 }, text = "One more boon reroll in every session.", own = { "vriska", "aranea" }, also = { crit = 0.02 } } })
made("soothspecs", { name = "SOOTH SPECS", made = { "crystalball", "&&", "glasses" }, rarity = "Rare", note = "Everything, everywhere, a bit purple.",
	trinket = { on = "FACE", mods = { crit = 0.04, critMult = 0.1 }, text = "+4% critical chance. Critical hits deal 10% more.", own = { "jade" }, also = { crit = 0.02 } } })
made("spectagoggles", { name = "JUNIOR COMPU-SOOTH SPECTAGOGGLES", made = { "soothspecs", "&&", "lunchtop" }, rarity = "Epic", note = "You can see everybody you know, and all their files.",
	trinket = { on = "FACE", mods = { crit = 0.06, critMult = 0.15 }, text = "+6% critical chance. Critical hits deal 15% more.", own = { "jade" }, also = { crit = 0.02 } } })
made("threeam", { name = "THREE IN THE MORNING DRESS", made = { "eclectica", "&&", "feltposter", "||", "clearball" }, rarity = "Epic", note = "Black, with a green edge and a night sky in it. It is always about that time." })
made("w_girlsbest", { name = "GIRL'S BEST FRIEND", made = { "crewposter", "&&", "w_jade" }, weapon = "jade", model = "girls_best_friend", rarity = "Epic", cost = 2500, note = "Diamonds went into it, and one of them stayed on the side." })
made("w_streetsweeper", { name = "GREEN SUN STREETSWEEPER", made = { "greensheets", "&&", "w_girlsbest" }, weapon = "jade", model = "green_sun_streetsweeper", rarity = "Unique", cost = 6000, note = "It runs on a sun. The sun hasn't been asked." })
-- given, not made
made("reminders", { name = "COLOURFUL REMINDERS", rarity = "Rare", note = "A string for every finger. One of them reminds you what the others are for.", where = "Complete three character files.", given = function(p) return Research.complete(p) >= 3 end,
	trinket = { on = "HAND", mods = { cdr = 0.05 }, text = "Abilities recharge 5% faster.", own = { "jade" }, also = { cdr = 0.03 } } })
made("wallet", { name = "DAD'S WALLET", rarity = "Rare", note = "It holds a car, several cakes and every picture of you he ever took.", where = "Complete Dad's file.", given = function(p) return Research.percent(p, "dad") >= 100 end,
	trinket = { on = "POCKET", mods = { grist = 0.12, hp = 5 }, text = "+12% grist in sessions. +5 max health.", own = { "john", "dad" }, also = { grist = 0.08 } } })
made("sash", { name = "A MAYORAL SASH", rarity = "Rare", note = "Made out of old cable by somebody who takes the office very seriously. He has made you one too.", where = "Carry the letter to Can Town, and go back about it.",
	given = function(p) return p.Exiles ~= nil and p.Exiles.mail == "paid" end, trinket = { on = "BODY", mods = { hp = 12, armor = 0.01 }, text = "+12 max health. Take 1% less damage." } })
made("scotties", { name = "TWO LICORICE SCOTTY DOGS", rarity = "Epic", note = "They were kept under a hat that was kept under a hat. They're worth more than you are.", where = "Find all four of the Midnight Crew's playing cards.",
	given = function(p) local c = p.Crew and p.Crew.cards or {} return (c.spades and c.diamonds and c.hearts and c.clubs) == true end,
	trinket = { on = "POCKET", mods = { lifesteal = 0.02 }, text = "Heal for 2% of the damage you deal." } })

------------------------------------------------------------------ codes
local SET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz?!" -- six bits each; the comic's own two codes only come out right in this order
local KNOWN = { pogo = "DQMmJLeK", hammer = "nZ7Un6BI" }
local function bits(code) local t = {} for i = 1, 8 do t[i] = SET:find(code:sub(i, i), 1, true) - 1 end return t end
local function letters(t) local s = "" for i = 1, 8 do s ..= SET:sub(t[i] + 1, t[i] + 1) end return s end
local function hash(id) -- the same for everybody, for ever
	local h, t = 7, {}
	for i = 1, #id do h = (h * 131 + id:byte(i)) % 2147483647 end
	for i = 1, 8 do h = (h * 48271 + 11) % 2147483647 t[i] = (h // 64) % 64 end
	return letters(t)
end
function K.groups(parts) -- "a || b && c" is a, or b with c: a list of lists, each in order, so that it doesn't matter which way round they went in
	local out = { { parts[1] } }
	for i = 2, #parts, 2 do
		if parts[i] == "&&" then table.insert(out[#out], parts[i + 1]) else table.insert(out, { parts[i + 1] }) end
	end
	return out
end
function K.key(parts)
	local out = {}
	for _, g in K.groups(parts) do table.sort(g) table.insert(out, table.concat(g, "&")) end
	table.sort(out)
	return table.concat(out, "|")
end
local codes, recipes = {}, {}
function K.code(id)
	local c = K.list[id]
	if not codes[id] then codes[id] = c.code or KNOWN[id] or c.made and K.combine(c.made) or hash(id) end
	return codes[id]
end
function K.combine(parts) -- the code that comes out, whether or not anything has it
	local out
	for _, g in K.groups(parts) do
		local a
		for _, id in g do
			local b = bits(K.code(id))
			if a then for i = 1, 8 do a[i] = bit32.band(a[i], b[i]) end else a = b end
		end
		if out then for i = 1, 8 do out[i] = bit32.bor(out[i], a[i]) end else out = a end
	end
	return letters(out)
end
local byCode = {}
for id, c in K.list do
	local code = K.code(id)
	assert(not byCode[code], "two cards with one code: " .. id .. ", " .. tostring(byCode[code]))
	byCode[code] = id
	if c.made then
		for i = 1, #c.made, 2 do assert(K.list[c.made[i]], "no card called " .. c.made[i]) end
		assert(not recipes[K.key(c.made)], "two things out of one recipe: " .. id)
		recipes[K.key(c.made)] = id
	end
	assert(K.rarity[c.rarity] and c.name and c.note, id)
end
function K.fromCode(code) return byCode[code] end
function K.result(parts) return recipes[K.key(parts)] end
-- How close a guess that makes nothing came: "other" (the right cards, the wrong signs), "more" (part of something with three), "less" (two of the three make something).
local function sorted(parts) local out = {} for i = 1, #parts, 2 do table.insert(out, parts[i]) end table.sort(out) return out end
local sets = {}
for _, c in K.list do if c.made then table.insert(sets, sorted(c.made)) end end
function K.near(parts)
	local mine, best = sorted(parts), nil
	for _, s in sets do
		local both = 0
		for _, id in s do if table.find(mine, id) then both += 1 end end
		if both == #s and #s == #mine then return "other" end
		if both == #mine and #s > #mine then best = "more" elseif both == #s and #s < #mine then best = best or "less" end
	end
	return best
end
function K.cost(id) local c = K.list[id] return c.cost or K.rarity[c.rarity].cost end
function K.copyCost(id) return K.list[id].code and K.cost(id) or math.max(200, K.cost(id) * 2) end -- typed in from its code instead of put together
function K.copies(id) local c = K.list[id] return c.page == "objects" or c.page == "made" and not c.given end -- what the alchemiter can make: things, not people

------------------------------------------------------------------ reading a save
function K.has(p, id)
	local c = K.list[id]
	if not c then return false end
	if c.has then return c.has(p) == true end
	return p.Cards ~= nil and p.Cards[id] == true or c.given ~= nil and c.given(p) == true
end
function K.on(page) local out = {} for _, id in K.order do if K.list[id].page == page then table.insert(out, id) end end return out end
function K.count(p, page) -- have, all; every page without one
	local n, all = 0, 0
	for id, c in K.list do if not page or c.page == page then all += 1 if K.has(p, id) then n += 1 end end end
	return n, all
end
function K.owed(p, page) -- what a page still pays, and the step it would be paid up to
	local n, all = K.count(p, page)
	local paid, sum, step = p.CardPay and p.CardPay[page] or 0, 0, 0
	for i, s in K.STEPS do if n >= math.ceil(all * s.at) then step = i if i > paid then sum += s.each * all end end end
	return sum, step
end
function K.where(id) -- for a card nobody has yet
	local c = K.list[id]
	if c.where then return c.where end
	if c.at then
		local names = {}
		for _, f in c.at do table.insert(names, Content.floors[f].name) end
		return "It is lying about somewhere: " .. table.concat(names, ", ") .. "."
	end
	return "Something the alchemiter makes."
end
function K.look(p, who) -- the model of what they carry, if they made themselves something and chose it
	local c = p.Looks and K.list[p.Looks[who]]
	return c and c.weapon == who and K.has(p, c.id) and c.model or Characters.list[who].model
end
function K.boon(p, id) -- the boon a worn trinket counts as
	local t = K.list[id].trinket
	return K.PREFIX .. id .. (t.own and table.find(t.own, p.Selected) and "_own" or "")
end

------------------------------------------------------------------ into shared/Progress: trinkets among the boons (never rolled), the album among the goals
local WORDS = { dmg = "%d%% damage", crit = "%d%% critical chance", cdr = "%d%% faster recharge", speed = "%d%% move speed", aspect = "%d%% faster Aspect Vial", grist = "%d%% grist", armor = "%d%% less damage taken" }
function K.also(id) -- what whoever it belongs to gets on top, in words
	local t = K.list[id].trinket
	if not t.own then return end
	local who, what = {}, {}
	for _, w in t.own do table.insert(who, first(w)) end
	for k, v in t.also do table.insert(what, WORDS[k] and WORDS[k]:format(math.round(v * 100)) or v .. " health") end
	return "For " .. table.concat(who, ", ") .. ": " .. table.concat(what, ", ") .. " more."
end
for id, c in K.list do
	local t = c.trinket
	if t then
		Progress.boons[K.PREFIX .. id] = { name = c.name, rarity = "Common", mods = t.mods, max = 1, text = t.text }
		if t.own then
			local mods = table.clone(t.mods)
			for k, v in t.also do mods[k] = (mods[k] or 0) + v end
			Progress.boons[K.PREFIX .. id .. "_own"] = { name = c.name, rarity = "Common", mods = mods, max = 1, text = t.text .. " " .. K.also(id) }
		end
	end
end
Progress.extra.album = function(p) return (K.count(p)) end

do -- self-check: the comic's own sum comes out, order doesn't matter, an empty save has nothing it hasn't earned
	assert(K.code("w_pogohammer") == "126GH48G", "the Pogo Hammer's code: " .. K.code("w_pogohammer"))
	assert(K.result({ "hammer", "&&", "pogo" }) == "w_pogohammer" and K.result({ "hammer", "||", "pogo" }) == "hammerhead" and not K.result({ "hammer", "&&", "hammer" }))
	assert(K.result({ "telescope", "&&", "sassacre", "||", "sledge" }) == "w_sassacrusher" and K.result({ "handheld", "||", "ectoplasm", "&&", "k_john" }) == "gauntlet")
	assert(not K.result({ "sledge", "&&", "sassacre", "||", "telescope" }), "&& binds first")
	local p = { Owned = {}, Discoveries = {}, Lore = {}, Memories = {}, Crew = {}, Clears = {}, Selected = "john" }
	assert(K.count(p) == 0 and K.owed(p, "objects") == 0, "an empty save has cards")
	p.Cards = { pogo = true, w_pogohammer = true }
	assert(K.count(p) == 2 and K.look(p, "john") == "zillyhoo")
	p.Looks = { john = "w_pogohammer", rose = "w_pogohammer" }
	assert(K.look(p, "john") == "pogo_hammer" and K.look(p, "rose") == Characters.list.rose.model)
	assert(K.boon(p, "goggles") == "tk_goggles_own" and Progress.boons.tk_goggles_own.mods.crit > Progress.boons.tk_goggles.mods.crit)
end

return K
