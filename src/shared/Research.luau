--[[ Character files: what there is to find out about each of the 36 characters, what a finding is worth and what it opens.
The database's files are damaged; research repairs them. Kept in profile.Files[id]; one file at a time can be followed (profile.Track),
and the next session then goes to that character's floors. Everything is found and checked by server/Research; clients only read this.
The facts are the comic's (page numbers beside each file); the words are ours. Their lines are written plainly and `quirk` types them. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)

local R = {}

-- Six of the eight can be done as anybody (75%). The last two take playing them.
R.pieces = {
	{ id = "place", worth = 10, name = "THEIR PLACE" }, { id = "item", worth = 15, name = "SOMETHING OF THEIRS" },
	{ id = "echo", worth = 15, name = "THEIR ECHO" }, { id = "page", worth = 10, name = "A MISSING PAGE" },
	{ id = "talk", worth = 15, name = "A CONVERSATION" }, { id = "trial", worth = 10, name = "IN THEIR SPIRIT" },
	{ id = "play", worth = 10, name = "IN THEIR SHOES" }, { id = "master", worth = 15, name = "AT THEIR BEST" },
}
R.PLAY = 3 -- floors cleared as them
R.STEPS = { { at = 25, grist = 100 }, { at = 50, grist = 200 }, { at = 75, grist = 400 }, { at = 100, grist = 1025 } }
R.ECHO_KILLS = 5 -- how many foes have to go down near an echo before it settles
R.ECHO_NEAR = 45

-- What it takes to alchemize them, on top of the price. Nobody loses a character they already have, and the beta kids start free.
R.NEED = {
	alpha = { pct = 45 }, troll = { pct = 50, piece = "echo" }, beforus = { pct = 60, piece = "talk" }, guardian = { pct = 75 }, GT = { pct = 75 },
}
function R.group(id) local c = Characters.list[id] return c.group or (c.troll and "troll") or "beta" end

------------------------------------------------------------------ how they type
local function swap(map) return function(s) return (s:gsub("%a", map)) end end
local function lower(s) return s:lower() end
local function upper(s) return s:upper() end
local function each(f) return function(s) return (s:gsub("%a+", f)) end end
local QUIRK = {
	john = lower, dave = function(s) return (s:lower():gsub("[%.,!']", "")) end, jade = function(s) return (s:lower():gsub("'", ""):gsub("%.", "!!")) end,
	roxy = lower, jake = function(s) return (s:gsub("[,']", "")) end,
	aradia = function(s) return (s:lower():gsub("o", "0"):gsub("[%.,']", "")) end,
	vriska = function(s) return (s:gsub("[bB]", "8"):gsub("ate", "8"):gsub("eight", "8")) end,
	karkat = upper, kanaya = function(s) return each(function(w) return w:sub(1, 1):upper() .. w:sub(2) end)((s:gsub("[%.,']", ""))) end,
	terezi = function(s) return swap({ A = "4", I = "1", E = "3" })(s:upper()) end,
	sollux = function(s) return (s:lower():gsub("s", "2"):gsub("i", "ii")) end,
	nepeta = function(s) return ":33 < " .. s:lower() end, equius = function(s) return "D --> " .. s:gsub("x", "%%") end,
	gamzee = function(s) local up = false return (s:gsub("%a", function(ch) up = not up return up and ch:upper() or ch:lower() end)) end,
	tavros = function(s) return (s:gsub("%.", ","):gsub("%a", function(ch) return ch == ch:upper() and ch:lower() or ch:upper() end)) end,
	eridan = function(s) return (s:lower():gsub("w", "ww"):gsub("v", "vv"):gsub("ing", "in")) end,
	feferi = function(s) return (s:gsub("[hH]", ")("):gsub("E", "-E")) end,
	rufioh = lower, damara = lower, mituna = function(s) return swap({ A = "4", E = "3", I = "1", O = "0", S = "5", T = "7" })(s:upper()) end,
	kankri = swap({ b = "6", B = "6", o = "9", O = "9" }), meulin = function(s) return ":33 < " .. s:upper() end, porrim = swap({ t = "+", T = "+" }),
	latula = function(s) return swap({ a = "4", i = "1", o = "0" })(s:lower()) end, aranea = swap({ b = "8", B = "8" }),
	horuss = function(s) return "8=D < " .. s end, cronus = function(s) return (s:lower():gsub("[wv]", { w = "wv", v = "vw" })) end,
	meenah = function(s) return (s:lower():gsub("h", ")(")) end,
}
function R.quirk(id, s) return QUIRK[id] and QUIRK[id](s) or s end

------------------------------------------------------------------ the feats: { how it is counted, of what, how many, what it says }
-- floor: that many on one floor. run: in one session. clean: at most that many of it by the time a floor is cleared.
local function floor(stat, n, text) return { kind = "floor", stat = stat, n = n, text = text } end
local function run(stat, n, text) return { kind = "run", stat = stat, n = n, text = text } end
local function clean(stat, n, text) return { kind = "clean", stat = stat, n = n, text = text } end
R.STATS = { "kills", "crits", "ults", "primes", "boons", "dodge", "block", "far", "air", "low", "streak", "hurt", "secs", "falls" } -- server/Research counts these

------------------------------------------------------------------ the files
-- item: what it is, and what finding it tells you. page: the missing page. ask: { question, the right answer, two wrong ones }.
-- good: what they say to the right answer. secret: the message that comes at 75%. trial: anybody. master: as them.
R.files = {
	-- pages 1908, 1933, 1896
	john = { title = "HEIR TO THE JAPE", item = { "A PAIR OF FAKE ARMS", "From the magic chest in his room. They have been put away and dropped again more times than anyone has counted." },
		page = "Terrible movies, ghosts, and programs that don't work: three things he will always be fond of. The wind in this Land has been waiting for somebody who laughs that easily.",
		ask = { "ok, quiz! what did you find in my magic chest?", "Fake arms", "A crystal ball", "A toolbox" }, good = "haha yes! you can never have too many arms.",
		secret = "Hey, I just wanted to say thanks. It's weird that somebody read all of that and still wants to hang out.",
		trial = floor("air", 5, "Beat 5 foes on one floor while you're off the ground"), master = floor("streak", 5, "As John: beat 5 foes within 4 seconds") },
	-- 2117, 2128, 2202
	rose = { title = "WELL READ, IN THE DARK", item = { "THE GRIMOIRE", "A thick book about summoning things from the furthest ring. She uses it as a laptop stand." },
		page = "She writes about wizards and is a little secretive about it. She knits, she takes people apart in conversation, and she reads the kind of book that reads you back.",
		ask = { "A simple question. What was I using my grimoire for when you found out about it?", "Holding up a laptop", "Pressing flowers", "Propping a door" }, good = "Correct. Every eldritch text deserves a practical application.",
		secret = "I notice you've gone to some trouble to understand me. I'd call it transference, but I'm rather flattered.",
		trial = floor("far", 8, "Beat 8 foes on one floor from a distance"), master = clean("hurt", 40, "As Rose: clear a floor taking no more than 40 damage") },
	-- 2212, 3737
	dave = { title = "IRONICALLY FAMOUS", item = { "SOMETHING DEAD IN AMBER", "Part of a collection. He likes weird dead things preserved in various ways, and says so to anybody who asks." },
		page = "Turntables, a makeshift darkroom, several blogs nobody is supposed to take seriously. If he tells you he doesn't care, count how long he took to say it.",
		ask = { "yo pop quiz. what do i collect", "Dead things, preserved", "Stamps", "Wizards" }, good = "damn right. you get a sticker. the sticker is also dead",
		secret = "So you read the whole thing huh. Cool. That's cool. Don't make it weird. Thanks though.",
		trial = clean("secs", 100, "Clear a floor in under 100 seconds"), master = floor("crits", 12, "As Dave: land 12 critical hits on one floor") },
	-- 2668, 2677, 2690, 2696
	jade = { title = "SHARP INTUITION", item = { "TANGLE BUDDIES", "Two squiddles holding on to each other. She has loved that show since she was very small." },
		page = "She ties coloured strings round her fingers so she won't forget things, then forgets what the strings are for. She grows a garden indoors, and falls asleep in the middle of sentences.",
		ask = { "Hey!! Do you remember how I remember stuff?", "Coloured strings on your fingers", "Notes on the fridge", "A very loud alarm" }, good = "Yes!!! See, now you can remind me what they're for.",
		secret = "I was on my own on that island for such a long time. It's really nice to have somebody visit.",
		trial = run("boons", 5, "Take 5 boons in one session"), master = floor("far", 12, "As Jade: beat 12 foes on one floor from a distance") },
	-- 6011, 6029, 6097, 6157
	jane = { title = "GUMSHOE GOURMET", item = { "A FALSE MOUSTACHE", "For going undercover. It has fooled nobody, and it is in very good condition." },
		page = "She wants to track down a felon in a dirty old hat, tells jokes from a very old book, and is certain the company she will inherit has nothing to hide.",
		ask = { "Now then, sleuth! What do I wear when I go undercover?", "A false moustache", "A bunny suit", "A colander" }, good = "Case closed! Hoo hoo hoo!",
		secret = "I had a hunch you'd stick with it. Good detectives always read the whole file.",
		trial = clean("falls", 0, "Clear a floor without falling"), master = floor("block", 10, "As Jane: block 10 blows on one floor") },
	-- 6404, 6506, 2089
	roxy = { title = "SOMETHING OUT OF NOTHING", item = { "A PERFECTLY GENERIC OBJECT", "A green cube with nothing to say for itself. When you are learning to pull things out of nothing, this is what comes first." },
		page = "She lives alone by the water, raises mutant kittens with a machine her mother left behind, and is the first to ask everybody else if they're all right.",
		ask = { "ok hotshot. what have i got WAY too many of at my place", "Mutant kittens", "Clocks", "Puppets" }, good = "omg yes. do u want one. pls take one",
		secret = "Hey u. Most ppl skip to the good part and dont read all that. Ur good ppl. Ok bye *wonk*",
		trial = floor("dodge", 6, "Dodge 6 blows on one floor"), master = floor("streak", 5, "As Roxy: beat 5 foes within 4 seconds") },
	-- 6423, 6454, 6091
	dirk = { title = "SEVERAL OF HIMSELF", item = { "A PAIR OF POINTED SHADES", "There is somebody in them: a copy of his own mind, made when he was younger, which answers his messages when he can't." },
		page = "He builds robots to rap against and always wins. He plans for everyone, tells them later, and worries most about the parts of himself he left running.",
		ask = { "Let's see if you were listening. Who answers my messages when I'm busy?", "A copy of me, in the shades", "Squarewave", "Nobody" }, good = "Right. He'd want me to add that he does it better.",
		secret = "You did the work. All of it. I had a contingency for you giving up at sixty percent. Glad I can bin it.",
		trial = clean("hurt", 60, "Clear a floor taking no more than 60 damage"), master = clean("secs", 80, "As Dirk: clear a floor in under 80 seconds") },
	-- 6020, 6087, 6914
	jake = { title = "GENTLEMAN ADVENTURER", item = { "THE SKULLTOP", "A computer you wear on your head, in the shape of a skull. It has saved him from at least one nasty knock." },
		page = "Skulls, pistols, wrestling and films about jungles. There is a good skull at the heart of any mystery, he says, and he has never once wondered if the mystery minds.",
		ask = { "What ho! And what do you find at the heart of any mystery?", "A skull", "A clue", "A butler" }, good = "By jove you've got it! Put it there chum!",
		secret = "I say! Nobody has ever looked into me this thoroughly. I feel like a lost temple! In a good way!",
		trial = floor("low", 3, "Beat 3 foes on one floor with less than a third of your health"), master = floor("low", 6, "As Jake: beat 6 foes on one floor with less than a third of your health") },
	-- 5465, 5493, 5508
	aradia = { title = "ALL RIGHT WITH ENDINGS", item = { "A WORN WHIP", "For digging in old places where the floor can't be trusted. It has been hung up very neatly." },
		page = "She was dead for a good part of her own story, first as a ghost and then as a robot. She came back with wings, and she has been in a good mood ever since.",
		ask = { "Do you know what I was, before I came back?", "A ghost, then a robot", "A queen", "A wizard" }, good = "Yes! It was very boring. This is much better.",
		secret = "I like that you kept digging. That is all archaeology is, really. Being curious about people who can't answer.",
		trial = run("ults", 3, "Use 3 ultimates in one session"), master = clean("falls", 0, "As Aradia: clear a floor without falling") },
	-- 4096, 4269, 4553
	vriska = { title = "ALL THE LUCK", item = { "A BROKEN MAGIC 8 BALL", "One of a great many. It gave the wrong answer, and she has no patience with that." },
		page = "Her favourite role is a pirate: a Marquise with more treasure than anybody. She wants to be the one who mattered. It is easier to take somebody's luck than to ask for help.",
		ask = { "Go on then. Who do I play when we're role playing? This one's easy.", "A pirate Marquise", "A dragon", "A judge" }, good = "The best one! Obviously. Keep up.",
		secret = "So you know everything about me now. Fine. Just don't go being nice about it.",
		trial = floor("crits", 10, "Land 10 critical hits on one floor"), master = floor("crits", 18, "As Vriska: land 18 critical hits on one floor") },
	-- 3894, 3899, 3908
	karkat = { title = "BEST FRIEND TO EVERYBODY", item = { "A DREADFUL ROMCOM", "It has been watched so often that the case is coming apart. He would tell you he found it like that." },
		page = "He wanted to be a threshecutioner, and practised with a sickle alone in his room. He shouts at every friend he has, every day, to make sure they are all still there.",
		ask = { "Oh good, a test. What kind of films do I like? Think hard before you insult me.", "Romantic comedies", "Horror", "Documentaries" }, good = "Fine. Yes. They are masterpieces and I will not be taking questions.",
		secret = "You read all of it. Every humiliating word. I don't know if I should thank you or have you quarantined. Thank you.",
		trial = floor("kills", 20, "Beat 20 foes on one floor"), master = floor("low", 5, "As Karkat: beat 5 foes on one floor with less than a third of your health") },
	-- 4224, 4237, 5206
	kanaya = { title = "KEEPER OF THE MATRIORB", item = { "A TUBE OF LIPSTICK", "A good colour, hardly used. Hold it the other way round and it is a chainsaw." },
		page = "She reads about rainbow drinkers just before the sun goes down, gardens in the desert daylight, and is trusted with the matriorb: the only hope her people have left.",
		ask = { "I Wonder If You Remember What I Was Trusted With", "The matriorb", "A crown", "The mind honey" }, good = "That Is Correct. I Would Like It Noted That I Was Careful With It.",
		secret = "It Is Kind Of You To Take An Interest. I Usually Do The Looking After, You See.",
		trial = floor("block", 6, "Block 6 blows on one floor"), master = floor("streak", 6, "As Kanaya: beat 6 foes within 4 seconds") },
	-- 3931, 3939, 3943
	terezi = { title = "THE LAW", item = { "SENATOR LEMONSNOUT", "A yellow scalemate with a guilty look. He was tried in her courtblock, and a coin decided it." },
		page = "She lives in the woods with a jury of plush dragons. She tells colours by their smell, and she can see a lie coming from the far end of a very long rope.",
		ask = { "Order in the court! How do I tell one colour from another?", "By the smell", "By the sound", "I ask Karkat" }, good = "The witness is telling the truth! Case dismissed!",
		secret = "I've gone over your record, and I find you guilty of being a good friend. The sentence is more of this.",
		trial = floor("dodge", 8, "Dodge 8 blows on one floor"), master = floor("dodge", 14, "As Terezi: dodge 14 blows on one floor") },
	-- 3979, 4051, 3902
	sollux = { title = "BOTH WAYS AT ONCE", item = { "A JAR OF MIND HONEY", "It comes from the bees in his computers. He knows better than anybody what happens if you eat it, so he doesn't." },
		page = "He keeps his computers in beehives and writes programs that end when the universe does. He hears the voices of people who are about to die. He would like some sleep.",
		ask = { "ok so what do you do with mind honey", "Never eat it", "Put it on toast", "Sell it" }, good = "right. do not eat the honey. nobody ever listens to that part.",
		secret = "so you got through the whole file. i would've put in more security if i thought anyone cared. thanks i guess.",
		trial = run("ults", 4, "Use 4 ultimates in one session"), master = floor("far", 14, "As Sollux: beat 14 foes on one floor from a distance") },
	-- 4058, 4195
	nepeta = { title = "KEEPER OF THE WALL", item = { "A PIECE OF THE SHIPPING WALL", "Two names in chalk with a heart between them. It has been rubbed out and drawn again. She is nearly always right." },
		page = "She lives in a cave with a very big cat and hunts for their dinner. She paints everybody she knows on the walls, with whoever she thinks would make them happy.",
		ask = { "*ac wonders what the clever visitor saw on her wall*", "Who belongs with who", "A map", "A calendar" }, good = "*ac is furry impressed and gives you a high paw!*",
		secret = "*ac has added you to the wall, under friends. it's in the good chalk.*",
		trial = floor("streak", 4, "Beat 4 foes within 4 seconds"), master = floor("kills", 25, "As Nepeta: beat 25 foes on one floor") },
	-- 4111, 5331
	equius = { title = "TOO STRONG", item = { "HALF OF A BOW", "He has never once drawn a bow without breaking it. The other half is on the floor, with all the other halves." },
		page = "He builds robots so that he will have something to fight that he can put back together. He is very polite about it. Everything he picks up breaks, and he is sorry each time.",
		ask = { "You will tell me what becomes of my bows.", "You break them", "You sell them", "You paint them" }, good = "Correct. It is exhausting being this strong.",
		secret = "I find it acceptable that you know this much about me. I would shake your hand, but we have both read about the bows.",
		trial = floor("block", 8, "Block 8 blows on one floor"), master = floor("streak", 7, "As Equius: beat 7 foes within 4 seconds") },
	-- 3913, 3918, 4023, 5260
	gamzee = { title = "HONK", item = { "A JUGGLING CLUB", "He takes one with him when he goes out. It's dangerous to leave with nothing." },
		page = "He waits by the sea for somebody who hardly ever comes home. He believes in miracles, and he is kind to everyone. Somewhere there is a pile of horns, and you should be careful near it.",
		ask = { "hey bro, what is it i believe in", "Miracles", "Science", "Nothing" }, good = "that's it my friend. they're all around you",
		secret = "a brother sat down and read all about me. that right there is a miracle",
		trial = clean("hurt", 80, "Clear a floor taking no more than 80 damage"), master = floor("low", 5, "As Gamzee: beat 5 foes on one floor with less than a third of your health") },
	-- 4002, 4274
	tavros = { title = "PUPA PAN HIMSELF", item = { "A FIDUSPAWN PLUSH", "For the game he plays with his lusus, who is small and white and has wings, and is not very good at it." },
		page = "He talks to animals, and they listen. He would like to fly off on an adventure with Pupa Pan. In his dreams he already can, and he is much braver there than he thinks.",
		ask = { "Uh, do you remember who I play fiduspawn with.", "Tinkerbull", "Vriska", "A robot" }, good = "Yeah. He's, uh, really improving.",
		secret = "Uh, wow. You finished the whole thing. I didn't think it was, that interesting. I feel kind of, confident about it now.",
		trial = floor("air", 6, "Beat 6 foes on one floor while you're off the ground"), master = floor("air", 12, "As Tavros: beat 12 foes on one floor while you're off the ground") },
	-- 4351, 4356, 4359
	eridan = { title = "PRINCE OF NOTHING MUCH", item = { "A SHODDY WAND", "One of a whole armful that fell out of his things. He says magic isn't real. He keeps the wands." },
		page = "He hunts from a wreck on the shore, with a legendary gun he won as a pirate. He wants everyone to know that he hates them, and he wants somebody to ask him why.",
		ask = { "so what do i think of magic", "You say it isn't real", "You teach it", "You're scared of it" }, good = "right. it's fake. put the wand down.",
		secret = "nobody reads the whole file. they get to the part where i'm awful and stop. well. glad you didn't.",
		trial = floor("far", 10, "Beat 10 foes on one floor from a distance"), master = floor("far", 16, "As Eridan: beat 16 foes on one floor from a distance") },
	-- 4341, 4364, 4891
	feferi = { title = "SPEAKER OF THE GLUB", item = { "A CUTTLEFISH", "Small, bright and in no danger at all. She catches them for their own good, and because they're funny." },
		page = "She has to keep an enormous thing in the deep sea well fed, because if it ever raised its voice nobody would be left. She is cheerful about it. The Dream Bubbles were her idea.",
		ask = { "Guess w)(at! W)(ose idea were the Dream Bubbles?", "Yours", "Rose's", "The horrorterrors'" }, good = "Mine! And everybody came! Glub glub glub!",
		secret = "You know what? You would have made a wonderful subject. But I would much rather have a friend.",
		trial = clean("falls", 0, "Clear a floor without falling"), master = run("ults", 5, "As Feferi: use 5 ultimates in one session") },
	-- The Beforus trolls are met in the Dream Bubbles (Openbound, 6890s to 8649). Their items follow Characters: what they carry and what their bios say.
	damara = { title = "NOT TO BE IGNORED", item = { "A PAIR OF RED NEEDLES", "She wears them in her hair. She puts them back there afterwards, and nobody asks after what." },
		page = "She answers in a language none of the others ever took the trouble to learn. They think she's quiet. She has been telling them exactly what she thinks for a very long time.",
		ask = { "nihongo... wakaru?", "Nobody ever learned your language", "You never speak", "You lost your voice" }, good = "...hai. arigatou.",
		secret = "yonda no... zenbu? ...arigatou. tomodachi.",
		trial = floor("crits", 8, "Land 8 critical hits on one floor"), master = floor("dodge", 10, "As Damara: dodge 10 blows on one floor") },
	rufioh = { title = "EVERYBODY'S FAVOURITE", item = { "AN ORANGE FEATHER", "It came off one of his wings. He'd say you can keep it. He'd say that to anybody." },
		page = "He has wings and hair like a storybook hero, and everybody likes him. He finds it very hard to tell people no, so he tells them nothing, and that has been worse every time.",
		ask = { "Hey, uh, no pressure, but what am I worst at?", "Telling people no", "Flying", "Being liked" }, good = "Ha, yeah. You got me there.",
		secret = "Hey, so, I meant to say something sooner. You're good company. There. I said a thing.",
		trial = floor("air", 5, "Beat 5 foes on one floor while you're off the ground"), master = floor("air", 12, "As Rufioh: beat 12 foes on one floor while you're off the ground") },
	mituna = { title = "HERO, IF ANYONE REMEMBERS", item = { "A CRACKED HELMET", "He wears it all the time now. The crack was there first." },
		page = "He was very powerful once, and he spent all of it at one go to save his friends. It hurt him, and he isn't the same. None of them can remember what he saved them from.",
		ask = { "Hey! Hey you! Why am I like this!", "You saved your friends", "You fell off a board", "You ate the honey" }, good = "Yes! Yes! That's right! I'm a hero!",
		secret = "You're nice. You didn't laugh. I'm gonna remember that. I'm gonna try really hard.",
		trial = run("ults", 3, "Use 3 ultimates in one session"), master = floor("hurt", 150, "As Mituna: take 150 damage on one floor and keep going") },
	kankri = { title = "FULLY INFORMED", item = { "A LIST OF PREPARED REMARKS", "Forty pages. This is the introduction." },
		page = "He has something to say about everything, and it goes on until the room is empty. On another world somebody very like him said it better, and a whole people followed him.",
		ask = { "I trust you were paying attention. Which part of my remarks did you find?", "The introduction", "The ending", "The index" }, good = "Precisely. The remaining thirty nine sections follow from it.",
		secret = "I should like to acknowledge that you listened, without interruption, to all of it. That has not happened before.",
		trial = clean("hurt", 50, "Clear a floor taking no more than 50 damage"), master = clean("falls", 0, "As Kankri: clear a floor without falling") },
	meulin = { title = "LOUD AND CLEAR", item = { "A PAIR OF CHALK HEARTS", "Two halves, one in each colour. She already knows who gets the other one." },
		page = "She matches everybody up and shouts about it. She can't hear a thing: a friend's nightmare was so loud that it took her hearing, and he has not said a word since.",
		ask = { "HEY! WHAT TOOK MY HEARING?", "A friend's nightmare", "A cannon", "Old age" }, good = "That's right! And I forgave him ages ago!",
		secret = "I shipped you with everyone in the bubble and it all worked! That never happens!",
		trial = floor("streak", 4, "Beat 4 foes within 4 seconds"), master = floor("kills", 25, "As Meulin: beat 25 foes on one floor") },
	porrim = { title = "PATIENCE OF A SAINT", item = { "A NEEDLE AND GREEN THREAD", "Everything she wears, she made. The stitching is so fine that you have to be told it's there." },
		page = "She glows, a little, in the dark. She minds everybody's clothes and everybody's troubles, and she has sat through every speech Kankri ever gave. She would like it known that she noticed.",
		ask = { "Tell me, dear. Who makes my clothes?", "You do", "Kanaya", "A shop on Beforus" }, good = "I do. And you could use a hem.",
		secret = "You've been very thorough, dear. Come and sit down. Somebody ought to look after you for a change.",
		trial = floor("block", 6, "Block 6 blows on one floor"), master = floor("block", 12, "As Porrim: block 12 blows on one floor") },
	latula = { title = "RADDEST ON BEFORUS", item = { "A SKATEBOARD WHEEL", "Worn flat on one side. That was a very long grind, or a very short one." },
		page = "She has no sense of smell and won't tell you unless you ask. Being this rad is hard work, and she never takes a day off, in case somebody needs her to be fine.",
		ask = { "Yo! What can't I do? Be honest dude!", "Smell", "Skate", "Lose" }, good = "Ha ha busted! Still totally rad though!",
		secret = "Ok real talk. Thanks for asking about the actual me. Now let's go shred something.",
		trial = floor("dodge", 7, "Dodge 7 blows on one floor"), master = clean("secs", 85, "As Latula: clear a floor in under 85 seconds") },
	-- 6890, 6902, 7934
	aranea = { title = "SHE KNOWS THE STORY", item = { "A STACK OF STORY NOTES", "Everything that happened to everybody, in order, with her own part underlined." },
		page = "She will tell you about anybody, from the beginning. Nobody ever asks about her. She wanted a story of her own, and there was a ring that could give the dead another life.",
		ask = { "I'd be delighted to know which part of my notes caught your eye.", "Your own part, underlined", "The maps", "The recipes" }, good = "Oh! You noticed. Well. I may have some bias there.",
		secret = "Thank you for listening to all of it. I'd tell you how it ends, but I think I'd like to find out.",
		trial = run("boons", 6, "Take 6 boons in one session"), master = floor("crits", 15, "As Aranea: land 15 critical hits on one floor") },
	kurloz = { title = "NOT ANOTHER WORD", item = { "AN EMPTY SPEECH BALLOON", "Cut out of paper, with a string to hold it by. He finds this very funny." },
		page = "He screamed once, in a nightmare, and it cost somebody he loved her hearing. He promised never to make another sound. He keeps that promise, and he keeps his faith too.",
		ask = { "*points at his mouth, and shrugs, and waits*", "You promised", "You forgot how", "You're shy" }, good = "*puts a hand on his heart, and bows*",
		secret = "*hands you the speech balloon. there is something on it now. it says: friend*",
		trial = floor("low", 3, "Beat 3 foes on one floor with less than a third of your health"), master = clean("hurt", 40, "As Kurloz: clear a floor taking no more than 40 damage") },
	horuss = { title = "STILL SMILING", item = { "A BRASS GEAR", "Oiled, polished and quite warm. It came out of something shaped like a horse." },
		page = "Goggles, gears, leather and horses. He has smiled for so long that people have stopped asking whether he means it. He would tell them that it takes practice.",
		ask = { "Do say. What was it that my gear came out of?", "Something shaped like a horse", "A clock", "A ship" }, good = "Splendid! You have a fine eye for a steed.",
		secret = "I find I am smiling. I don't believe I was doing it on purpose. How novel.",
		trial = floor("block", 7, "Block 7 blows on one floor"), master = floor("streak", 7, "As Horuss: beat 7 foes within 4 seconds") },
	cronus = { title = "THE CHOSEN ONE, RETIRED", item = { "A SET OF GUITAR STRINGS", "Still in the packet. He is always just about to play something." },
		page = "He used to believe he was a wizard, chosen to face somebody terrible. Then he stopped believing it, and combed his hair back, and decided to be misunderstood instead.",
		ask = { "so go on, what did i use to think i was", "A wizard, chosen for something", "A king", "A fish" }, good = "yeah. dumb, right? unless you don't think it is.",
		secret = "hey. you read the wizard part and didn't laugh. i might get those strings out after all.",
		trial = floor("far", 8, "Beat 8 foes on one floor from a distance"), master = floor("far", 14, "As Cronus: beat 14 foes on one floor from a distance") },
	-- 6653, 7971, 8649
	meenah = { title = "RAN OFF WITH THE TREASURE", item = { "A LUMP OF MOON GOLD", "Chipped off a statue of herself. There were a lot of statues." },
		page = "She was meant to be Empress. She looked at the throne, ran away to the moon, and filled it with gold. She found the game up there, and she brought it home to her friends.",
		ask = { "ok so where did i go when they wanted me on that throne", "The moon", "The bottom of the sea", "Alternia" }, good = "shell yes i did. best place i ever lived",
		secret = "fine. you did good. i'd put you in my army. you'd even get a hat",
		trial = floor("kills", 22, "Beat 22 foes on one floor"), master = floor("kills", 30, "As Meenah: beat 30 foes on one floor") },
	-- 2347, 2360, 2494
	bro = { title = "NOT EVEN BREATHING HARD", item = { "A CHEAP SWORD", "It was in the refrigerator with all the others. He keeps the good one on the roof." },
		page = "The roof is where he teaches. He leaves a note, he waits, and he is already behind you. He never says that the boy did well, but the notes keep coming.",
		ask = { "...", "He teaches on the roof", "He teaches at a school", "He doesn't teach" }, good = "*nods, once*",
		secret = "*leaves a note where you'll find it. it says: roof. now. it's the nicest one he's written*",
		trial = clean("hurt", 25, "Clear a floor taking no more than 25 damage"), master = clean("hurt", 0, "As Bro: clear a floor without being hurt at all") },
	-- 2129, 2258, 2266, 2290
	mom = { title = "WINNER OF THE REFRIGERATOR WAR", item = { "A SMALL PEWTER WIZARD", "One of a great many. She knows exactly how her daughter feels about them, and she keeps buying them." },
		page = "She put a twenty foot wizard in the hall, bought a pony, and hung a scrap of a drawing on the refrigerator as if it were a treasure. It is hard to tell when she's joking. She wasn't.",
		ask = { "Now, sweetie. What did I keep on the refrigerator?", "Something Rose drew", "A shopping list", "A photograph of a cat" }, good = "And I'd have framed it, if she'd let me.",
		secret = "Darling, you've been so attentive. I've had a very tall wizard sent round to your house.",
		trial = floor("far", 12, "Beat 12 foes on one floor from a distance"), master = clean("secs", 80, "As Mom: clear a floor in under 80 seconds") },
	-- 2690, 2751, 2757
	grandpa = { title = "EXTRAORDINAIRE", item = { "A HUNTING TROPHY", "One of a million. Jade really dislikes them. He'd want you to look at this one from the front." },
		page = "Explorer, naturalist, treasure hunter, scientist, billionaire. He taught his granddaughter everything she knows, and he still has a few stern words for her every time she leaves.",
		ask = { "Speak up, child! Who learned everything from me?", "Jade", "Dave", "Nobody" }, good = "Quite right! And she's a better shot than I am!",
		secret = "Stand up straight! There. That's the look of somebody who finishes an expedition.",
		trial = floor("primes", 2, "Beat 2 Primes on one floor"), master = floor("far", 20, "As Grandpa: beat 20 foes on one floor from a distance") },
	-- 1949, 2387, 2430
	dad = { title = "SO PROUD OF YOU", item = { "A CAN OF SHAVING CREAM", "The house has a great deal of it. A man should be ready." },
		page = "He bakes, he goes to work, and he leaves notes round the house about how proud he is. The harlequins aren't his at all. He got them because he thought his son liked them.",
		ask = { "*sets down a cake and raises an eyebrow*", "You're proud of John", "You love clowns", "You hate baking" }, good = "*straightens your collar. nods*",
		secret = "*there's a note under the cake. it says he's proud of you*",
		trial = floor("block", 10, "Block 10 blows on one floor"), master = floor("block", 20, "As Dad: block 20 blows on one floor") },
}

------------------------------------------------------------------ where they are found
local HOUSE = { bro = "dave", mom = "rose", dad = "john", grandpa = "jade" } -- guardians are at their kid's
R.DREAMS = "dreams" -- the Dream Bubbles you fall asleep into (server/Dreams), where the Beforus trolls' pages are
for id, f in R.files do
	f.id = id
	if R.group(id) == "beforus" then f.home, f.second = "dreambubble", R.DREAMS
	else
		f.route = HOUSE[id] or id
		local floors = Content.routes[f.route].floors
		f.home, f.second = floors[1], floors[2]
	end
end
function R.floors(id, usual) -- the floors of a session that follows this file
	local f = R.files[id]
	if f.route then return table.clone(Content.routes[f.route].floors) end
	local out = table.clone(usual)
	out[2] = "dreambubble"
	return out
end
function R.at(floorId) -- who lives here, and whose page is here
	local homes, pages = {}, {}
	for _, id in Characters.order do
		if R.files[id].home == floorId then table.insert(homes, id) end
		if R.files[id].second == floorId then table.insert(pages, id) end
	end
	return homes, pages
end

------------------------------------------------------------------ reading a profile
function R.has(p, id, piece)
	if piece == "place" then return (p.Clears[R.files[id].home] or 0) > 0 end -- what was cleared before there were files counts
	local got = p.Files and p.Files[id]
	if not got then return false end
	if piece == "play" then return (got.play or 0) >= R.PLAY end
	return got[piece] == true
end
function R.percent(p, id)
	local n = 0
	for _, piece in R.pieces do if R.has(p, id, piece.id) then n += piece.worth end end
	return n
end
function R.complete(p) -- how many files are finished
	local n = 0
	for id in R.files do if R.percent(p, id) >= 100 then n += 1 end end
	return n
end
function R.lock(p, id, form) -- why the file won't let you have them yet, or nil
	local group = R.group(id)
	local need = form == "GT" and R.NEED.GT or R.NEED[group]
	if not need then return end
	local have = R.percent(p, id)
	if have < need.pct then return string.format("Repair their file to %d%% (%d%%)", need.pct, have) end
	if need.piece and not R.has(p, id, need.piece) then
		return need.piece == "echo" and "Fight beside their echo" or "Get them talking"
	end
end
function R.choices(id) -- the answers in the order they are shown, and which one is right
	local ask = R.files[id].ask
	local turn = #id % 3 -- not always the first
	local out = {}
	for i = 0, 2 do out[(i + turn) % 3 + 1] = ask[i + 2] end
	return out, turn + 1
end

do -- self-check: every character has a whole file, the worths add up, and nothing asks for the impossible
	local total, free = 0, 0
	for _, piece in R.pieces do
		total += piece.worth
		if piece.id ~= "play" and piece.id ~= "master" then free += piece.worth end
	end
	assert(total == 100, "the pieces add up to 100")
	for k, need in R.NEED do assert(need.pct <= free, k .. " can be reached without owning them") end
	local titles = {}
	for _, id in Characters.order do
		local f = R.files[id]
		assert(f and f.title and #f.item == 2 and f.page and #f.ask == 4 and f.good and f.secret, "file missing something: " .. id)
		assert(not titles[f.title], "two files share a title") titles[f.title] = true
		assert(Content.floors[f.home] and (f.second == R.DREAMS or Content.floors[f.second]), "no such floor: " .. id)
		for _, feat in { f.trial, f.master } do assert(table.find(R.STATS, feat.stat) and #feat.text > 0, "feat of nothing: " .. id) end
		local list, right = R.choices(id)
		assert(#list == 3 and list[right] == f.ask[2], "the right answer: " .. id)
	end
	assert(R.quirk("terezi", "Hi there") == "H1 TH3R3" and R.quirk("tavros", "Uh, yes.") == "uH, YES," and R.quirk("cronus", "wow") == "wvowv" and R.quirk("dad", "Hm") == "Hm")
	local p = { Clears = {} }
	assert(R.percent(p, "karkat") == 0 and R.lock(p, "karkat", "O") and not R.lock(p, "john", "O"), "an old save opens nothing new, and the beta kids stay free")
	p.Clears.karkathive, p.Files = 1, { karkat = { item = true, page = true, talk = true } }
	assert(R.percent(p, "karkat") == 50 and R.lock(p, "karkat", "O") == "Fight beside their echo", "a troll needs their echo")
	p.Files.karkat.echo = true
	assert(not R.lock(p, "karkat", "O"))
	p.Files.karkat.trial, p.Files.karkat.play, p.Files.karkat.master = true, R.PLAY, true
	assert(R.percent(p, "karkat") == 100 and R.complete(p) == 1)
end

return R
