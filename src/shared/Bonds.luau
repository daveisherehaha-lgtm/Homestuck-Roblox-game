--[[ Who is what to whom. Every connection here is the comic's; the words are ours. A save keeps Bonds[id] = true and the secrets in Secrets[key] = true.
A connection is found in one way each:
  scene  two people remembered in a drifting dream bubble (server/Drift)
  doc    something written, lying on the floor of a session (server/Bonds)
  told   somebody mentions it: a consort in the Lands, a ghost in the Dream Bubbles
  side   both of them on one session floor when it is cleared: two players, or one and the other's echo (server/Research) once it has settled
Shown by client/Bonds. The secrets are at the end: what each one hints while it is unsolved, and what it says after. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)

local B = { list = {}, order = {}, secrets = {}, secretOrder = {} }
B.PAY, B.XP, B.SECRET = 40, 30, 60 -- for each connection, and for each secret
B.STEPS = { { n = 10, grist = 300 }, { n = 20, grist = 600 }, { n = 30, grist = 1000 }, { n = 48, grist = 2500 } } -- how many are known

-- The four that trolls have names for are drawn as card suits, as they do it (page 4292 on). The rest are what humans make do with.
B.kinds = {
	heart = { name = "MATESPRITS", sign = "♥", color = "E0303A" }, diamond = { name = "MOIRAILS", sign = "♦", color = "F08AB0" },
	spade = { name = "KISMESES", sign = "♠", color = "1A1A22" }, club = { name = "IN THE MIDDLE", sign = "♣", color = "7A7A86" },
	family = { name = "FAMILY", sign = "⌂", color = "E8A020" }, friend = { name = "FRIENDS", sign = "●", color = "2A9AD8" },
	foe = { name = "BAD BLOOD", sign = "×", color = "8A2A1A" }, line = { name = "ANCESTRY", sign = "↕", color = "7A4AC0" },
}

local function bond(id, a, b, kind, name, text, way, at)
	assert(Characters.list[a] and Characters.list[b] and B.kinds[kind] and not B.list[id], id)
	B.list[id] = { id = id, a = a, b = b, kind = kind, name = name, text = text, way = way, at = at }
	table.insert(B.order, id)
end
------------------------------------------------------------------ the beta kids
bond("john_jade", "john", "jade", "family", "BROTHER AND SISTER", "They found out by way of a cloning machine. Neither of them minded at all.", "doc", "jadehouse")
bond("rose_dave", "rose", "dave", "family", "TWINS, MORE OR LESS", "Made on the same day, on the same meteor, out of the same two people. It explains the sarcasm.", "scene")
bond("john_dave", "john", "dave", "friend", "BEST BROS", "One of them sent the other a pair of sunglasses for his birthday and pretended it was a joke. It wasn't a joke.", "side")
bond("john_rose", "john", "rose", "friend", "THE FIRST TWO IN", "She put his bathtub in the hall. He forgave her, mostly. They were the first two players in the session.", "told", "lolar")
bond("dave_jade", "dave", "jade", "friend", "TWO IN THE COLD", "He went to her land to help breed a frog. It took a very long time, and he complained for less of it than you'd think.", "told", "lofaf")
bond("john_dad", "john", "dad", "family", "FATHER AND SON", "There's a note about how proud he is. There is always another note.", "doc", "johnhouse")
bond("rose_mom", "rose", "mom", "family", "A WAR OF NICE GESTURES", "Every gift was an attack, and every thank-you a reply. It turned out that only one of them was fighting.", "doc", "rosehouse")
bond("dave_bro", "dave", "bro", "family", "BROTHERS ON THE ROOF", "Swords, puppets and no explanations. It took him years to say out loud that it hadn't been all right.", "scene")
bond("jade_grandpa", "jade", "grandpa", "family", "GRANDDAUGHTER", "He was gone before she was old enough to be brought up. She kept talking to him anyway, and set the table for it.", "doc", "jadehouse")
bond("rose_kanaya", "rose", "kanaya", "heart", "THE SEER AND THE SYLPH", "It began with an instruction manual that one of them had written and the other had read too closely. They got married.", "scene")
bond("dave_karkat", "dave", "karkat", "heart", "THREE YEARS ON A METEOR", "They argued about everything there was, ran out, and noticed they were still sitting there.", "scene")
bond("dave_terezi", "dave", "terezi", "friend", "COOLKID AND THE LAW", "She sent him to his death over a coin and drew with him in chalk for years. It's hard to say which she was sorrier about.", "doc", "lohac")
bond("john_karkat", "john", "karkat", "friend", "BACKWARDS", "One of them had the whole friendship in the wrong order, starting with the shouting. The other one just thought he was funny.", "side")
bond("john_vriska", "john", "vriska", "friend", "SHE SHOWED HIM THE BED", "She told him how to become a god, and left out the part where it hurts.", "told", "lowas")
bond("jade_karkat", "jade", "karkat", "friend", "YEARS OF BAD MANNERS", "He shouted at her for most of her childhood. She waited until he was finished, and then asked him how he was.", "doc", "lofaf")
------------------------------------------------------------------ the alpha kids
bond("jane_john", "jane", "john", "family", "SOMEBODY'S NANNA", "In one universe she baked for him. In the other they are the same age, and neither knows where to put their hands.", "side")
bond("roxy_rose", "roxy", "rose", "family", "MOTHER AND DAUGHTER, EITHER WAY", "Each of them grew up missing the other. When they met it took about four seconds.", "scene")
bond("dirk_dave", "dirk", "dave", "family", "BROTHERS, FOR THE FIRST TIME", "They sat on the roof and talked. One of them needed to say it and the other needed to have heard it.", "side")
bond("jake_jade", "jake", "jade", "family", "PEN PALS ACROSS A CENTURY", "He wrote letters to a girl who would turn out to be his grandmother. She wrote back. They were very good letters.", "doc", "jakeisland")
bond("jane_roxy", "jane", "roxy", "friend", "BEST FRIENDS", "One of them knew what the other was going to be sorry about and stayed anyway.", "scene")
bond("jane_jake", "jane", "jake", "heart", "SHE NEVER QUITE SAID SO", "He asked her outright. She said no, not at all, how silly. Then she had to live next to that answer.", "doc", "janehouse")
bond("jake_dirk", "jake", "dirk", "heart", "IT WAS A LOT", "It began with a severed head and a rescue. One of them planned everything, and the other could never think how to say that he'd like to breathe.", "scene")
bond("roxy_dirk", "roxy", "dirk", "friend", "THE LAST TWO PEOPLE", "The only two humans left on a drowned Earth, talking across four hundred miles of sea. She loved him, and he couldn't. They stayed.", "doc", "roxyhouse")
------------------------------------------------------------------ the trolls
bond("karkat_gamzee", "karkat", "gamzee", "diamond", "SHOOSH", "Everybody else ran. He walked up to the most dangerous person on the meteor and patted him on the face.", "scene")
bond("karkat_terezi", "karkat", "terezi", "heart", "NEVER FILLED IN", "Neither would say which quadrant it was. By the time either of them would have, there was somebody else in the room.", "told", "ghost")
bond("karkat_sollux", "karkat", "sollux", "friend", "THE ONLY ONE WHO CAN CODE", "He has asked for help with every program he has ever written, always in the form of an insult.", "doc", "solluxhive")
bond("nepeta_equius", "nepeta", "equius", "diamond", "MEOWRAILS", "She keeps him calm and he keeps her safe. Of all the pairs on her wall, this is the one she never had to think about.", "side")
bond("nepeta_karkat", "nepeta", "karkat", "heart", "THE ONE SHE KEPT REPAINTING", "It's on the wall under four coats of paint. He knew. He never found a way to bring it up.", "doc", "nepetahive")
bond("feferi_eridan", "feferi", "eridan", "diamond", "NOT ANY MORE", "She kept him from wiping out everybody on land, night after night, until it occurred to her that she might stop.", "doc", "feferihive")
bond("feferi_sollux", "feferi", "sollux", "heart", "THE HEIRESS AND THE LOWBLOOD", "She never cared what colour he was. He never got over that somebody didn't.", "told", "ghost")
bond("kanaya_vriska", "kanaya", "vriska", "diamond", "MEDDLING", "She was forever talking her out of things. She would have liked it to be another quadrant, and one day she saw it never would be.", "doc", "kanayahive")
bond("vriska_tavros", "vriska", "tavros", "foe", "THE FLIGHT SHE GAVE HIM", "She put him in a wheelchair and spent the rest of both their lives telling him to get up.", "doc", "tavroshive")
bond("vriska_terezi", "vriska", "terezi", "friend", "SCOURGE SISTERS", "The best partners there ever were in a game nobody should have been playing. They've each hurt the other past mending, and mended.", "scene")
bond("vriska_aradia", "vriska", "aradia", "foe", "PAID BACK IN FULL", "One of them had the other killed. The other got a robot body and came round to talk about it.", "doc", "aradiahive")
bond("aradia_sollux", "aradia", "sollux", "heart", "HE STILL HEARS IT", "It was his power that did it and somebody else's will. She told him she was all right with it. She was. He wasn't.", "scene")
bond("aradia_equius", "aradia", "equius", "heart", "HE BUILT HER A HEART", "It was the wrong colour, and he had put his feelings in it without asking. She pulled it out, broke his nose, and then kissed him.", "doc", "equiushive")
bond("aradia_tavros", "aradia", "tavros", "friend", "TEAM CHARGE", "They always lost, and it was always fun, right up to the last time.", "side")
bond("terezi_gamzee", "terezi", "gamzee", "spade", "THE WRONG SPADES", "She'd always been able to smell a guilty one. This time she went back, more than once, and didn't tell anybody.", "told", "ghost")
bond("eridan_vriska", "eridan", "vriska", "spade", "SHE GOT BORED", "He thought they were the great black romance of the age. She'd forgotten they were doing that.", "doc", "vriskahive")
------------------------------------------------------------------ the first twelve
bond("vriska_meenah", "vriska", "meenah", "heart", "TWO PIRATES", "A ghost with a ship and a ghost with nothing to do. They went looking for treasure and forgot to look for it.", "scene")
bond("vriska_aranea", "vriska", "aranea", "line", "THE STORY SHE GREW UP ON", "One of them read a dead pirate's journal until it fell apart. The other is who the pirate would have been, and would love to tell you about it.", "told", "ghost")
bond("meenah_aranea", "meenah", "aranea", "friend", "ONE TALKS, ONE LEAVES", "She has heard the beginning of every story there is. She has never once stayed for the end of one.", "told", "ghost")
bond("mituna_latula", "mituna", "latula", "heart", "STILL RAD", "He isn't who he was. She has never let anybody say so in front of him.", "doc", "dreambubble")
bond("meulin_kurloz", "meulin", "kurloz", "heart", "WHY IT IS QUIET", "He had a nightmare, and cried out, and she never heard anything again. He hasn't said a word since.", "scene")
bond("rufioh_horuss", "rufioh", "horuss", "heart", "SOMEBODY SHOULD SAY SOMETHING", "One of them is very happy. The other has been trying to end it for longer than most people live.", "told", "ghost")
bond("rufioh_damara", "rufioh", "damara", "foe", "WHAT HE DID", "He left her for somebody else, and let her find out. Everything she's done since, she did after that.", "doc", "dreambubble")
bond("porrim_kankri", "porrim", "kankri", "friend", "SHE MADE HIM THAT SWEATER", "She fusses over him, and he explains to her why that's a problem. He has never taken the sweater off.", "scene")
bond("cronus_mituna", "cronus", "mituna", "foe", "NOT AS FUNNY AS HE THINKS", "He calls it teasing. Everybody else has another word for it.", "doc", "dreambubble")

assert(#B.order == B.STEPS[#B.STEPS].n, "Bonds: the last step is all of them, and there are " .. #B.order)

------------------------------------------------------------------ the documents: what is written, and in whose hand
B.docs = {
	john_jade = { "A LETTER THAT CAME IN A GREEN BOX", "jade", "Happy birthday john! I packed this one before I knew. I think I always sort of knew." },
	john_dad = { "A NOTE LEFT UNDER A CAKE", "dad", "Son, I'll be late home. Dinner is a cake. So is breakfast. I have never been more proud." },
	rose_mom = { "A REFRIGERATOR DRAWING, FRAMED", "mom", "It's a child's drawing of a cat in a frame worth more than the house. The label says it is the finest thing she owns." },
	jade_grandpa = { "A CHILD'S SCHOOLBOOK", "jade", "Today I asked Grandpa what we should have for dinner. He didn't say, so I picked. He never minds." },
	dave_terezi = { "A CHALK DRAWING, FOLDED SMALL", "terezi", "It's a drawing of two people under a gallows made of candy. Both of them are smiling. It smells of cherries." },
	jade_karkat = { "A LOG, PRINTED OUT AND KEPT", "karkat", "Fine. Yes. I'm asking how the frogs are. Tell anybody and I'll deny it in six fonts." },
	jake_jade = { "A LETTER WITH A FOREIGN STAMP", "jake", "Dear Jade, today I nearly got eaten by something the size of a church, and all I could think was: wait until she hears about this." },
	jane_jake = { "A LETTER THAT WAS NEVER SENT", "jane", "Dear Jake, when I said no, what I had meant to say was... then there are nine lines crossed out, and a recipe." },
	roxy_dirk = { "THE LAST TWO NAMES ON A LIST", "roxy", "People i can talk to today: 1. dirk. thats it thats the list. good list tho." },
	karkat_sollux = { "A FILE CALLED HELP.TXT", "karkat", "It doesn't run. It has never run. I'm sending it to you so that we can both see what a mistake looks like." },
	nepeta_karkat = { "A SCRAP OF PAINTED ROCK", "nepeta", "There are two figures and a red heart. Somebody has painted over it, and then very carefully scraped the paint off again." },
	feferi_eridan = { "A NOTE THAT HAS BEEN IN THE SEA", "feferi", "I think I'm tired, Eridan. I think I've been tired for sweeps. You'll be fine. Please be fine." },
	kanaya_vriska = { "A DRESS PATTERN, NEVER CUT", "kanaya", "It's for somebody tall with one arm. All the notes in the margin are about what she'd say if she ever saw it." },
	vriska_tavros = { "A CAMPAIGN MAP WITH A CLIFF ON IT", "vriska", "Somebody has marked the edge with an 8, and a small arrow that points down." },
	vriska_aradia = { "A BLUE HANDPRINT IN STONE", "aradia", "The stone is older than the hive. Next to it somebody has scratched: we are even now. ribbit." },
	aradia_equius = { "PLANS FOR A MECHANICAL HEART", "equius", "The colour has been changed four times. The last note says: she will dislike this. Proceed." },
	eridan_vriska = { "A SHIP'S LOG, MOSTLY COMPLAINTS", "eridan", "Third night runnin she hasnt turned up to be hated. Its just bad manners at this point." },
	mituna_latula = { "A HELMET, SIGNED ON THE INSIDE", "latula", "If you find this it belongs to the raddest person I know. Bring him home. I mean it." },
	rufioh_damara = { "A LETTER IN RED, NO ENGLISH", "damara", "It's one line long, and the pen has gone through the paper. You don't need to read it to understand it." },
	cronus_mituna = { "A SONG NOBODY ASKED FOR", "cronus", "Verse one is about himself. Verse two makes fun of a friend. Somebody else has written under it: not cool, chief." },
}

-- These say what the thing is, so nobody's typing goes on them.
B.PLAIN = { rose_mom = true, dave_terezi = true, jane_jake = true, nepeta_karkat = true, kanaya_vriska = true, vriska_tavros = true, vriska_aradia = true, aradia_equius = true, rufioh_damara = true, cronus_mituna = true }

------------------------------------------------------------------ the scenes: what two people say to each other in a bubble. set: the place it happens in (server/Drift). rare: seldom drifts by
B.scenes = {
	rose_dave = { set = "lab", { "rose", "It says here that we were made in a jar." }, { "dave", "Speak for yourself, I was made in a really cool jar." }, { "rose", "The same jar, Dave." }, { "dave", "Okay, but which side of it?" } },
	dave_bro = { set = "roof", { "dave", "It's a hundred degrees up here." }, { "bro", "..." }, { "dave", "Can we do this when it isn't a hundred degrees?" }, { "bro", "*draws*" }, { "dave", "Cool. Great talk." } },
	rose_kanaya = { set = "library", { "kanaya", "You are reading my work." }, { "rose", "I'm annotating it. There's a difference." }, { "kanaya", "In what colour?" }, { "rose", "Green. I thought you'd like to see it returned." } },
	dave_karkat = { set = "lab", { "karkat", "That is not what the film is about." }, { "dave", "Man it is exactly what the film is about." }, { "karkat", "Sit down. We are watching it again." }, { "dave", "Yeah okay." }, { "karkat", "...You could have argued more." }, { "dave", "Nah." } },
	roxy_rose = { set = "library", { "roxy", "So im like. ur mom?" }, { "rose", "In a manner of speaking. I'm also yours." }, { "roxy", "Ok. can i hug u or is that weird." }, { "rose", "I believe it would be weirder not to." } },
	jane_roxy = { set = "kitchen", { "jane", "You could have told me." }, { "roxy", "I did tell u. i told u like four times." }, { "jane", "I thought that you were pulling my leg!" }, { "roxy", "Janey. when did i ever pull ur leg about cake." } },
	jake_dirk = { set = "forest", { "dirk", "You've gone quiet." }, { "jake", "Have i? Sorry chum. Just admiring the trees." }, { "dirk", "There were eleven messages." }, { "jake", "Golly. They're very fine trees." } },
	karkat_gamzee = { set = "lab", rare = true, { "gamzee", "I can't stop, brother." }, { "karkat", "Yes you can. Look at me. Look at my stupid face." }, { "gamzee", "It is a pretty stupid face." }, { "karkat", "Shoosh." }, { "gamzee", "..." } },
	vriska_terezi = { set = "deck", { "vriska", "You flipped it wrong." }, { "terezi", "I'm blind. How would I know?" }, { "vriska", "You always know!" }, { "terezi", "Then I flipped it right." } },
	aradia_sollux = { set = "ruins", { "sollux", "I'm sorry." }, { "aradia", "You said that already." }, { "sollux", "I'll say it again tomorrow." }, { "aradia", "I know. I like that you come. You can stop being sorry whenever you want to." } },
	vriska_meenah = { set = "deck", { "meenah", "So wheres the treasure." }, { "vriska", "I told you, it's a really good map." }, { "meenah", "Its a napkin." }, { "vriska", "It's a really good napkin." } },
	meulin_kurloz = { set = "ruins", rare = true, { "kurloz", "..." }, { "meulin", "I can't hear you, silly! You know that!" }, { "kurloz", "*signs: that is why I am quiet*" }, { "meulin", "You could still say it. I'd see it." } },
	porrim_kankri = { set = "forest", { "porrim", "You've torn the sleeve again." }, { "kankri", "I would like it noted that sleeves are a construct." }, { "porrim", "Arm." }, { "kankri", "...Thank you." } },
}

------------------------------------------------------------------ reading a save
function B.has(p, id) return p.Bonds ~= nil and p.Bonds[id] == true end
function B.count(p) local n = 0 for id in p.Bonds or {} do if B.list[id] then n += 1 end end return n end
function B.of(id) -- the connections somebody has
	local out = {}
	for _, k in B.order do if B.list[k].a == id or B.list[k].b == id then table.insert(out, k) end end
	return out
end
function B.between(a, b) -- the one between these two, if there is one
	for _, k in B.order do
		local x = B.list[k]
		if x.a == a and x.b == b or x.a == b and x.b == a then return k end
	end
end
function B.owed(p) -- grist for steps passed and not paid yet, and the step it goes up to
	local n, sum, to = B.count(p), 0, p.BondPay or 0
	for i = to + 1, #B.STEPS do
		if n < B.STEPS[i].n then break end
		sum, to = sum + B.STEPS[i].grist, i
	end
	return sum, to
end
local function first(id) return Characters.list[id].name:match("^%S+") end
local LANDS = { lowas = "Wind and Shade", lolar = "Light and Rain", lohac = "Heat and Clockwork", lofaf = "Frost and Frogs" }
function B.hint(id) -- where to find it, while it isn't known
	local b = B.list[id]
	if b.way == "scene" then return (B.scenes[id].rare and "A bubble that seldom drifts" or "One of the bubbles that drift") .. " past the Dream Bubbles remembers it."
	elseif b.way == "doc" then return "Something was written down, and left at " .. Content.floors[b.at].name .. "."
	elseif b.way == "told" then return b.at == "ghost" and "A ghost in the Dream Bubbles would tell you, on a night one is there." or "Somebody who lives in the Land of " .. LANDS[b.at] .. " saw it happen."
	else return string.format("Clear a floor with both there: %s and %s, or one of them and the other's echo.", first(b.a), first(b.b)) end
end

------------------------------------------------------------------ the secrets. hint: a riddle. The old ones keep the key they were always saved under
local function secret(key, name, hint, text) B.secrets[key] = { key = key, name = name, hint = hint, text = text } table.insert(B.secretOrder, key) end
secret("lilcal", "HE WAS THERE THE WHOLE TIME", "One tile in the lobby isn't really there.", "Under the lobby, sitting very still. He followed you home.")
secret("safe", "THE SAFE", "Dad's study has something with a dial on it.", "There was a safe in the study. It had exactly what you'd expect in it, and something else.")
secret("porkhollow", "SAVING UP", "Somebody in the lobby has a slot in his back.", "A pig full of money, which is a serious way to run an economy.")
secret("calbump", "DON'T LOOK BEHIND YOU", "He is in a room in the sky over a drowned city.", "You bumped into him. You're sure he was facing the other way.")
secret("village", "A LIGHT IN THE WINDOW", "A village stopped being able to see the way home.", "All the lamps are burning in the Land of Wind and Shade.")
secret("dreamer", "EVERYTHING REMEMBERED", "Six bubbles have a path. One has a gap.", "You remember all of it now, even the room that shouldn't be there.")
secret("generic", "A PERFECTLY GENERIC OBJECT", "What does an alchemiter make out of nothing at all? Try nothing, eight times.", "The code for nothing in particular is 00000000. It makes a green cube, and it's perfect.")
secret("fourthirteen", "13 APRIL", "Beat something when the session's clock says the most important time there is.", "Four minutes and thirteen seconds. It has to be then. It's always then.")
secret("honk", "A MIRACLE", "A clown would know what to do with a pile of horns. How many times? He'd keep going.", "Honk.")
secret("pumpkin", "WHAT PUMPKIN?", "On an island there's sometimes a pumpkin. Isn't there?", "What pumpkin?")
secret("casey", "DEAR, SWEET, PRECIOUS", "A very small somebody in the Land of Light and Rain has a famous father.", "She's a salamander, she's called Casey, and she's in command here.")
secret("tongues", "FLUENT", "Four kinds of people live in four Lands. Say hello to the smallest of each.", "Glub, thip, nak and... the last one doesn't really have a spelling.")
secret("adrift", "FARTHER OUT", "Stand in a bubble while it lets go.", "It drifted off with you in it. You woke up in your own bed, or somebody's.")
secret("ghosts", "GOOD LISTENER", "The dead come and go. Have a word with eight of them.", "Eight ghosts have told you about themselves. They don't often get asked.")
secret("wholecrew", "ALL FOUR SUITS", "Send four men in hats home, one by one. They'll want to talk about it, together.", "Clubs, hearts, diamonds, spades. They came as a set, and they left as one.")
secret("reckoned", "HIS OWN MEDICINE", "The Black King brings the sky down. He hasn't thought about where he's standing.", "Three of his own meteors, on his own head. He never did look up.")
secret("audience_typheus", "THREE VERSES OF WIND", "There is somebody at the bottom of the old pipe. He'd talk, if you could stand it.", "You stood in front of him until he had finished. Hardly anybody lets him finish.")
secret("audience_yaldabaoth", "THREE VERSES OF FIRE", "The door with the keyhole. Whoever is behind it has only ever had one visitor.", "He said it all again, from the beginning, to somebody who stayed.")
secret("choice", "BOTH ANSWERS COST", "Four Lands have something asleep under them. Now and then it asks you a question.", "You answered. It was never about which answer.")
secret("frogsong", "RIBBIT", "In the Land of Frost and Frogs one frog sings a different note.", "It wasn't lost. It was waiting to see if anyone could tell.")
secret("clockwork", "RIGHT ON TIME", "In the Land of Heat and Clockwork one clock is wrong. Somebody should tell it.", "It was four minutes and thirteen seconds slow, and very embarrassed.")
secret("whiteink", "WRITTEN IN WHITE", "There are five white marbles where nobody would put a marble. Each one is a page.", "He wrote it in white, on white, so that only somebody rude enough to look would read it.")
-- PLAN2 Stage 5: a room in each Land (server/Rooms), and the people and things that come and go (server/Life)
secret("organ", "RETURN TO SENDER", "By an old pipe in Wind and Shade, it isn't only the imps that hum.", "Five pipes, all blowing at once. The wind found the door, and it was full of post.")
secret("underlight", "WHAT THE LAMP WAS LOOKING AT", "In Light and Rain there's a thread you decided not to pull. Follow it into the water, and change your mind.", "The light had been shining down there the whole time, on the one dry thing in the land.")
secret("ticks", "PLAYED IT BY EAR", "The biggest board in Heat and Clockwork has a back to it. Somebody never screwed it down.", "Three notes, four notes, five. He'd have said it was okay. He'd have meant it was good.")
secret("nursery", "NOT YET", "One frog in a choir will teach you a note. There's a doorway waiting to hear it.", "Colours mix and spots add up, and one of them has stars in it and isn't ready.")
secret("strangers", "FANCY MEETING YOU HERE", "People turn up in the Lands who don't live there. Have a word with four of them.", "They all said they were just passing. Not one of them was going anywhere.")
secret("thoughts", "SOMEBODY ELSE'S TRAIN OF THOUGHT", "Asleep, you weigh hardly anything. Jump for what's drifting by, a dozen times.", "Twelve loose thoughts, none of them yours. One was about a shoe.")

-- five entries in white ink: each belongs to a cue ball that somebody left lying about (server/Bonds)
B.WHITE = {
	{ id = "lobby", text = "You are standing on a chessboard, and it has not occurred to you to ask who is playing." },
	{ id = "study", text = "There is a safe in this house, and you've been told where. Nobody told you why it was locked from the inside." },
	{ id = "dreams", text = "The dead do not mind you walking about in their memories. They mind that you leave again." },
	{ id = "lowas", text = "They relit the lamps because you asked them to. Before that, somebody had asked them to put the lamps out." },
	{ id = "lohac", text = "Every clock here is right but one, and that one is right about something else." },
}
function B.white(p) local n = 0 for _, d in B.WHITE do if p.White and p.White[d.id] then n += 1 end end return n end
function B.solved(p) local n = 0 for key in B.secrets do if p.Secrets and p.Secrets[key] then n += 1 end end return n end
Progress.extra.bonds, Progress.extra.secrets = B.count, B.solved

do -- everything has what it needs to be found
	local ways = {}
	for id, b in B.list do
		ways[b.way] = (ways[b.way] or 0) + 1
		assert((b.way == "scene") == (B.scenes[id] ~= nil) and (b.way == "doc") == (B.docs[id] ~= nil), "Bonds: " .. id)
		assert(b.way ~= "doc" or Content.floors[b.at], "Bonds: no floor for " .. id)
		for _, line in B.scenes[id] or {} do if type(line) == "table" then assert(line[1] == b.a or line[1] == b.b, "Bonds: who is talking in " .. id) end end
	end
	for id in Characters.list do assert(#B.of(id) > 0, "Bonds: nobody for " .. id) end
	local p = { Bonds = {} }
	for i = 1, 20 do p.Bonds[B.order[i]] = true end
	local sum, to = B.owed(p)
	assert(sum == 900 and to == 2 and B.between("dave", "john") == "john_dave" and B.has(p, "john_dave"))
end
return B
