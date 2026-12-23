--[[ Character mastery: getting good with one person in particular. All 36 have their own track, apart from the Echeladder and from their file (shared/Research).
- Ten levels. Points come from fighting as them: foes, floors, bosses, sessions won and strifes (AWARD), and most of all from their five challenges, which are made
  of their own abilities. About five sessions and the challenges take somebody all the way; nothing here has to be repeated for its own sake.
- The tenth level needs all five challenges as well as the points. What it gives is an outfit nobody can buy (shared/Skins, set "mastery").
- For show, all of it: titles, plates, a move, a background, what is left of a foe. Nothing here makes anybody stronger.
A profile keeps p.Mastery[id] = { xp, c = { [n] = how much of challenge n }, paid = the last level paid out }, and p.Finish = false to go without the finishers.
The server counts (server/Mastery); the window (client/Mastery) reads the same numbers.

A challenge: { how, n, text, ... }
  felled    foes beaten with ability `ab`                       caught    the most foes one use of `ab` touches
  burst     the most foes one use of `ab` beats                 mended    health `ab` gives back, theirs and their friends', in one session
  undone    the most health one use of `ab` brings back         after     foes beaten within `secs` of using `ab`
  under     foes beaten while they are `state`: mark, luck (a hit that luck decided), stun            buffed   foes beaten while `stat` is up from their own ability
  turned    foes beaten by somebody they have talked round      swing     foes beaten with a "light" or a "heavy" (`which`)
  count     `stat` counted by server/Research, on one floor     clean     a floor cleared with no more than n of `stat` (hurt, falls, secs)
  `on`: only on that floor. Where `best` is set (HOW) it is the best single try that counts; everything else adds up and is kept. ]]

local Shared = script.Parent
local Characters = require(Shared.Characters)

local M = { list = {} }
function M.color(id) return Characters.list[id].color end
M.MAX = 10
M.AT = { 100, 220, 360, 520, 700, 900, 1120, 1360, 1620, 2000 } -- points for each level
M.CHALLENGE = 160 -- for each of the five
M.AWARD = {
	kill = 1, killCap = 25, -- on one floor
	prime = 5, floor = 20, step = 4, -- a floor, and this much more for each one before it
	boss = 40, win = 60, depth = 0.1, -- a tenth more for each depth past the first
	strife = 15, strifeWin = 30, strifes = 6, -- so many strifes a day, and only real ones
}
M.HOW = { caught = { best = true }, burst = { best = true }, undone = { best = true }, mended = { best = true }, count = { best = true }, clean = { once = true },
	felled = {}, after = {}, under = {}, buffed = {}, turned = {}, swing = {} }

-- What each level gives. grist is paid the moment the level is reached; the rest is there to be put on
M.REWARDS = {
	{ id = "mark", name = "THEIR MARK", text = "Their sign beside their name, for everybody to see." },
	{ id = "grist", name = "GRIST", grist = 250, text = "250 grist." },
	{ id = "title", name = "TITLE", text = "A title to wear under your name." },
	{ id = "move", name = "THEIR MOVE", text = "A move of their own, in EMOTES." },
	{ id = "plate", name = "NAMEPLATE", text = "A plate for your name, in the wardrobe." },
	{ id = "grist", name = "GRIST", grist = 600, text = "600 grist." },
	{ id = "victory", name = "VICTORY", text = "Their move when you win, too." },
	{ id = "finish", name = "FINISHER", text = "What they leave behind when a foe goes down." },
	{ id = "back", name = "BACKGROUND", text = "A background for your profile." },
	{ id = "skin", name = "THE OUTFIT", text = "Theirs, and nobody can buy it." },
}
local AT = {} -- reward id -> its level
for i, r in M.REWARDS do if r.id ~= "grist" then AT[r.id] = i end end

------------------------------------------------------------------ the 36. title, the sign on their plate, what their foes leave behind (client/SkinFX ART), and the five
local function felled(ab, n, text) return { how = "felled", ab = ab, n = n, text = text } end
local function caught(ab, n, text) return { how = "caught", ab = ab, n = n, text = text } end
local function burst(ab, n, text) return { how = "burst", ab = ab, n = n, text = text } end
local function mended(ab, n, text) return { how = "mended", ab = ab, n = n, text = text } end
local function undone(ab, n, text) return { how = "undone", ab = ab, n = n, text = text } end
local function after(ab, secs, n, text) return { how = "after", ab = ab, secs = secs, n = n, text = text } end
local function under(state, n, text) return { how = "under", state = state, n = n, text = text } end
local function buffed(stat, n, text) return { how = "buffed", stat = stat, n = n, text = text } end
local function turned(n, text) return { how = "turned", n = n, text = text } end
local function swing(which, n, text) return { how = "swing", which = which, n = n, text = text } end
local function count(stat, n, text, on) return { how = "count", stat = stat, n = n, text = text, on = on } end
local function clean(stat, n, on, text) return { how = "clean", stat = stat, n = n, on = on, text = text } end
local function who(id, d) assert(Characters.list[id], "nobody called " .. id) d.id = id M.list[id] = d end

who("john", { title = "THE PRANKSTER'S GAMBIT", art = "card", say = "You have the wind behind you and a hammer in front. That was always the plan.", five = {
	felled({ "Pogo Slam", "Zephyr Rush" }, 40, "Beat 40 foes with Pogo Slam (or Zephyr Rush)"),
	caught({ "Windy Thing", "Windy Thing: Cyclone" }, 6, "Blow 6 foes about with one Windy Thing"),
	swing("heavy", 30, "Beat 30 foes with the hammer's bounce, on HEAVY"),
	count("air", 8, "Beat 8 foes on one floor while you're off the ground"),
	clean("hurt", 80, "lowas", "Clear the Land of Wind and Shade taking no more than 80 damage") } })
who("rose", { title = "COMPLACENCY, OVERCOME", art = "star", say = "You read ahead. It turns out that this is allowed.", five = {
	felled({ "Needle Volley", "Light Lance" }, 40, "Beat 40 foes with Needle Volley (or Light Lance)"),
	under("mark", 25, "Beat 25 foes that Seer's Insight has seen through (or with Fortune's Favour)"),
	count("far", 10, "Beat 10 foes on one floor from a distance"),
	swing("light", 30, "Beat 30 foes with the needles alone, on LIGHT"),
	clean("falls", 0, "lolar", "Clear the Land of Light and Rain without falling") } })
who("dave", { title = "ON TIME, EVERY TIME", art = "gear", say = "There are a lot of dead Daves in this. You aren't one of them.", five = {
	after({ "Flash Step", "Rewind" }, 2, 25, "Beat 25 foes within 2 seconds of a Flash Step (or a Rewind)"),
	felled({ "Caledfwlch Flurry", "Temporal Duplicate", "Stable Time Loop" }, 40, "Beat 40 foes with Caledfwlch Flurry (or with yourself, from later)"),
	swing("heavy", 25, "Beat 25 foes with the cut that lands when time does, on HEAVY"),
	count("dodge", 8, "Dodge 8 blows on one floor"),
	clean("secs", 100, "lohac", "Clear the Land of Heat and Clockwork in under 100 seconds") } })
who("jade", { title = "NOT EVEN ASLEEP", art = "leaf", say = "Every shot, from further away than anybody thought you were.", five = {
	felled({ "Rifle Shot", "Spatial Shift" }, 40, "Beat 40 foes with Rifle Shot (or Spatial Shift)"),
	caught({ "Spread Fire", "Pocket Dimension" }, 4, "Hit 4 foes with one Spread Fire (or Pocket Dimension)"),
	swing("heavy", 25, "Beat 25 foes with the shot that follows them, on HEAVY"),
	count("far", 14, "Beat 14 foes on one floor from a distance"),
	clean("hurt", 80, "lofaf", "Clear the Land of Frost and Frogs taking no more than 80 damage") } })

who("jane", { title = "CASE CLOSED", art = "sweet", say = "Nobody in your party has gone hungry, or stayed dead.", five = {
	felled({ "Fork in the Road", "Lifeline" }, 40, "Beat 40 foes with Fork in the Road (or Lifeline)"),
	mended({ "Fresh Batch", "Lifeline", "Second Helping", "Not Today" }, 200, "Give back 200 health with Fresh Batch in one session (or with any God Tier cure)"),
	swing("heavy", 25, "Beat 25 foes by letting go of the fork, on HEAVY"),
	count("block", 8, "Block 8 blows on one floor"),
	clean("falls", 0, "locah", "Clear the Land of Crypts and Helium without falling") } })
who("roxy", { title = "NOTHING TO SEE HERE", art = "star", say = "They never saw you come in. They're missing a few other things as well.", five = {
	felled({ "Wizard Gun", "Something from Nothing" }, 40, "Beat 40 foes with the Wizard Gun (or Something from Nothing)"),
	after({ "Fenestrated Wall", "Out of Sight" }, 3, 20, "Beat 20 foes within 3 seconds of a Fenestrated Wall (or of going Out of Sight)"),
	swing("heavy", 25, "Beat 25 foes with perfectly generic objects, on HEAVY"),
	count("dodge", 7, "Dodge 7 blows on one floor"),
	clean("secs", 120, "derse", "Clear Derse in under 120 seconds") } })
who("dirk", { title = "THE LEAST SPLINTERED", art = "ember", say = "One clean line. All of you agree on it, which never happens.", five = {
	caught({ "Unbreakable Katana", "Cut the Thread" }, 4, "Cut through 4 foes with one Unbreakable Katana (or Cut the Thread)"),
	felled({ "Auto-Responder", "Splinter" }, 20, "Have 20 foes beaten by the Auto-Responder (or by Splinters)"),
	swing("light", 30, "Beat 30 foes with the drawn sword, on LIGHT"),
	count("streak", 5, "Beat 5 foes within 4 seconds"),
	clean("hurt", 80, "lotak", "Clear the Land of Tombs and Krypton taking no more than 80 damage") } })
who("jake", { title = "LEADING MAN", art = "spark", say = "There's a scene like this in every film you love. You did it better.", five = {
	felled({ "Twin Pistols", "Hope Splitter" }, 40, "Beat 40 foes with the Twin Pistols (or Hope Splitter)"),
	caught({ "Fisticuffs", "Hope Field" }, 4, "Catch 4 foes with one bout of Fisticuffs (or one Hope Field)"),
	swing("heavy", 20, "Beat 20 foes while flying through the air firing both guns, on HEAVY"),
	count("low", 4, "Beat 4 foes on one floor with less than a third of your health"),
	clean("falls", 0, "lomax", "Clear the Land of Mounds and Xenon without falling") } })

who("aradia", { title = "KEEPER OF THE DIG", art = "wisp", say = "Everything ends. You were there for a lot of it, taking notes.", five = {
	felled({ "Whip Lash", "Time Halt" }, 35, "Beat 35 foes with Whip Lash (or Time Halt)"),
	felled({ "Voices of the Dead", "Zero Hour" }, 20, "Have 20 foes beaten by the Voices of the Dead (or by Zero Hour)"),
	under("stun", 20, "Beat 20 foes that are stopped where they stand"),
	swing("heavy", 20, "Beat 20 foes with the selves your HEAVY leaves behind"),
	clean("secs", 110, "loqam", "Clear the Land of Quartz and Melody in under 110 seconds") } })
who("vriska", { title = "ALL EIGHT OF THEM", art = "bit", say = "It was never luck. You'd like everyone to say it with you.", five = {
	felled({ "Fluorite Octet", "Fluorite Jackpot" }, 48, "Beat 48 foes with the Fluorite Octet"),
	turned(8, "Have 8 foes beaten by somebody whose mind you've got hold of"),
	under("luck", 32, "Beat 32 foes on luck you rigged"),
	swing("heavy", 24, "Beat 24 foes with the dice of your HEAVY"),
	clean("hurt", 88, "lomat", "Clear the Land of Maps and Treasure taking no more than 88 damage") } })
who("karkat", { title = "THRESHECUTIONER, FIRST CLASS", art = "drop", say = "You passed the exam. You also wrote it, sat it and shouted at it.", five = {
	caught({ "Sickle Sweep" }, 5, "Catch 5 foes in one Sickle Sweep"),
	buffed("dmg", 25, "Beat 25 foes while a Leader's Tirade is still ringing in everybody's ears"),
	mended({ "Blood Bond" }, 100, "Give back 100 health with Blood Bond in one session"),
	swing("heavy", 20, "Beat 20 foes by letting all of the temper out at once, on HEAVY"),
	clean("falls", 0, "lopah", "Clear the Land of Pulse and Haze without falling") } })
who("kanaya", { title = "COUTURE AND CARNAGE", art = "mote", say = "Cut on the bias, finished by hand, and running on petrol.", five = {
	caught({ "Chainsaw Lipstick" }, 4, "Go through 4 foes with one Chainsaw Lipstick"),
	mended({ "Sylph's Mending" }, 160, "Give back 160 health with Sylph's Mending in one session"),
	buffed("lifesteal", 15, "Beat 15 foes while you glow"),
	swing("light", 30, "Beat 30 foes with slow, wide cuts, on LIGHT"),
	clean("falls", 0, "veil", "Clear the Veil without falling") } })
who("terezi", { title = "JUSTICE HAS A NOSE", art = "ember", say = "The court has heard enough. The court could smell it from here.", five = {
	felled({ "Dragon Cane Draw" }, 40, "Beat 40 foes with a Dragon Cane Draw"),
	under("mark", 30, "Beat 30 foes that reek of guilt"),
	burst({ "Legislacerator's Verdict" }, 4, "Find 4 foes guilty with one Legislacerator's Verdict"),
	count("dodge", 10, "Dodge 10 blows on one floor"),
	clean("secs", 110, "lotaf", "Clear the Land of Thought and Flow in under 110 seconds") } })
who("sollux", { title = "SYSTEM ADMINISTRATOR", art = "spark", say = "Two of everything: two eyes, two colours, two ways this could have gone.", five = {
	felled({ "Psionic Bolt" }, 40, "Beat 40 foes with Psionic Bolts"),
	caught({ "Psionic Grip" }, 5, "Hold 5 foes with one Psionic Grip"),
	caught({ "Optic Blast" }, 4, "Put one Optic Blast through 4 foes"),
	swing("heavy", 20, "Beat 20 foes by knocking them together, on HEAVY"),
	clean("hurt", 80, "lobaf", "Clear the Land of Brains and Fire taking no more than 80 damage") } })
who("nepeta", { title = "THE BIGGEST GAME", art = "leaf", say = "You waited, and you wiggled a little, and then you had them.", five = {
	felled({ "Pounce" }, 35, "Beat 35 foes with a Pounce"),
	buffed("speed", 20, "Beat 20 foes while you're On the Hunt"),
	burst({ "Claw Frenzy" }, 4, "Beat 4 foes with one Claw Frenzy"),
	count("kills", 20, "Beat 20 foes on one floor"),
	clean("secs", 110, "lolcat", "Clear the Land of Little Cubes and Tea in under 110 seconds") } })
who("equius", { title = "IMPECCABLE SERVICE", art = "drop", say = "You have broken everything you ever touched, and never once by accident today.", five = {
	felled({ "STRONG Punch" }, 40, "Beat 40 foes with a STRONG Punch"),
	caught({ "Brute Charge" }, 4, "Shoulder 4 foes aside in one Brute Charge"),
	burst({ "Seismic Haymaker" }, 4, "Beat 4 foes with one Seismic Haymaker"),
	swing("heavy", 20, "Beat 20 foes with the two halves of a bow, on HEAVY"),
	clean("falls", 0, "locas", "Clear the Land of Caves and Silence without falling") } })
who("gamzee", { title = "HEADLINER", art = "mote", say = "It was a miracle, every time, and it took a great deal of practice.", five = {
	felled({ "Juggling Clubs" }, 40, "Beat 40 foes with Juggling Clubs"),
	caught({ "HONK" }, 6, "Stun 6 foes with one HONK"),
	buffed("dmg", 18, "Beat 18 foes in one Subjuggulator Rage after another"),
	swing("light", 30, "Beat 30 foes with a bonk, on LIGHT"),
	clean("hurt", 90, "lotam", "Clear the Land of Tents and Mirth taking no more than 90 damage") } })
who("tavros", { title = "HE CAN FLY", art = "feather", say = "You believed in yourself for about four seconds. It was plenty.", five = {
	felled({ "Lance Charge" }, 35, "Beat 35 foes with a Lance Charge"),
	turned(8, "Have 8 foes beaten by a friend you've made"),
	caught({ "Breath Updraft" }, 6, "Lift 6 foes with one Breath Updraft"),
	count("air", 10, "Beat 10 foes on one floor while you're off the ground"),
	clean("falls", 0, "losaz", "Clear the Land of Sand and Zephyr without falling") } })
who("eridan", { title = "SCIENCE, DEFINITELY", art = "spark", say = "It isn't magic. You've been over this with everybody.", five = {
	felled({ "Science Wand" }, 40, "Beat 40 foes with the Science Wand"),
	caught({ "Ahab's Crosshairs" }, 3, "Put one shot of Ahab's Crosshairs through 3 foes"),
	burst({ "Hopebreaker Beam" }, 4, "Beat 4 foes with one Hopebreaker Beam"),
	count("far", 14, "Beat 14 foes on one floor from a distance"),
	clean("hurt", 80, "eridanhive", "Defend Eridan's own shipwreck, taking no more than 80 damage") } })
who("feferi", { title = "THE EMPRESS WE DESERVED", art = "drop", say = "Everybody lives. It's a policy, and you've been very firm about it.", five = {
	felled({ "Trident Thrust" }, 40, "Beat 40 foes with a Trident Thrust"),
	mended({ "Witch's Tide" }, 160, "Give back 160 health with Witch's Tide in one session"),
	caught({ "Tidal Crash" }, 6, "Catch 6 foes in one Tidal Crash"),
	swing("heavy", 22, "Beat 22 foes with a trident well thrown, on HEAVY"),
	clean("falls", 0, "lodag", "Clear the Land of Dew and Glass without falling") } })

-- Nobody ever saw the Beforus trolls' Lands. Their last challenge is somewhere that belongs to who they turned into
who("damara", { title = "OUT OF PATIENCE", art = "ember", say = "They asked you to smile more. You gave it some thought.", five = {
	felled({ "Twin Wands" }, 40, "Beat 40 foes with the Twin Wands"),
	undone({ "Wind It Back" }, 40, "Take back 40 health with one Wind It Back"),
	burst({ "Slow Burn" }, 4, "Beat 4 foes with one Slow Burn"),
	swing("heavy", 20, "Beat 20 foes by calling in every ember, on HEAVY"),
	clean("hurt", 60, "aradiahive", "Clear the ruins where Aradia lives, taking no more than 60 damage") } })
who("rufioh", { title = "MAIN CHARACTER", art = "feather", say = "Somewhere there's an opening theme with you running in it.", five = {
	caught({ "Winged Charge" }, 4, "Fly through 4 foes with one Winged Charge"),
	felled({ "Fiduspawn" }, 20, "Have 20 foes beaten by what comes out of a Fiduspawn egg"),
	caught({ "Runaway Wind" }, 6, "Take 6 foes' breath away with one Runaway Wind"),
	swing("heavy", 22, "Beat 22 foes by taking them along for the flight, on HEAVY"),
	count("air", 9, "In Tavros's hive, beat 9 foes while you're off the ground", "tavroshive") } })
who("mituna", { title = "STILL LANDS IT", art = "spark", say = "You remembered how. All of it, just for a minute.", five = {
	felled({ "Kickflip" }, 35, "Beat 35 foes with a Kickflip"),
	caught({ "Short Circuit" }, 5, "Jump one Short Circuit through 5 foes"),
	burst({ "Burnout" }, 5, "Beat 5 foes with one Burnout"),
	swing("heavy", 20, "Beat 20 foes by falling off the board into them, on HEAVY"),
	count("streak", 5, "In Sollux's hive, beat 5 foes within 4 seconds", "solluxhive") } })
who("kankri", { title = "IN CONCLUSION", art = "bit", say = "You finished your point. People are saying that it was a good one.", five = {
	caught({ "Opening Statement" }, 5, "Have 5 foes stop and listen to one Opening Statement"),
	under("mark", 28, "Beat 28 foes who had been given a Content Warning"),
	mended({ "The Full Lecture" }, 90, "Give back 90 health with The Full Lecture in one session"),
	swing("heavy", 20, "Beat 20 foes with the long version, on HEAVY"),
	clean("falls", 0, "karkathive", "Clear Karkat's hive without falling, and tell him how it's done") } })
who("meulin", { title = "THEY WERE MADE FOR EACH OTHER", art = "star", say = "Every one of them ended up with somebody. Mostly on top of somebody.", five = {
	felled({ "Glomp" }, 35, "Beat 35 foes with a Glomp"),
	caught({ "Matchmaker" }, 5, "Tie 5 foes together with one Matchmaker"),
	caught({ "All Caps" }, 7, "Be heard by 7 foes with one All Caps"),
	swing("heavy", 20, "Beat 20 foes by making them kiss, on HEAVY"),
	count("kills", 22, "Beat 22 foes in Nepeta's hive", "nepetahive") } })
who("porrim", { title = "AFTER DARK", art = "mote", say = "You didn't hurry. You have never had to.", five = {
	felled({ "Cutting Remark" }, 40, "Beat 40 foes with a Cutting Remark"),
	buffed("lifesteal", 20, "Beat 20 foes while you glow"),
	caught({ "Room to Breathe" }, 6, "Move 6 foes somewhere else with one Room to Breathe"),
	swing("light", 30, "Beat 30 foes with one unhurried pass after another, on LIGHT"),
	count("block", 8, "Block 8 blows in Kanaya's hive", "kanayahive") } })
who("latula", { title = "HIGH SCORE HOLDER", art = "star", say = "Your name is in all ten places. It is spelled differently in each of them.", five = {
	caught({ "Grindtime" }, 4, "Ride over 4 foes in one Grindtime"),
	under("luck", 30, "Beat 30 foes while the Combo Meter is live"),
	burst({ "High Score" }, 5, "Beat 5 foes with one High Score"),
	count("dodge", 9, "Dodge 9 blows on one floor"),
	clean("secs", 95, "terezihive", "Clear Terezi's hive in under 95 seconds") } })
who("aranea", { title = "THE UNABRIDGED EDITION", art = "card", say = "You told the whole story, and this time you were in it.", five = {
	under("mark", 30, "Beat 30 foes you've already explained"),
	turned(8, "Have 8 foes beaten by somebody who took a Gentle Suggestion"),
	mended({ "A Better Ending" }, 110, "Give back 110 health with A Better Ending in one session"),
	swing("heavy", 18, "Beat 18 foes by having one of them do it, on HEAVY"),
	count("crits", 12, "Land 12 critical hits in Vriska's hive", "vriskahive") } })
who("kurloz", { title = "STANDING OVATION", art = "bit", say = "Not a sound from anybody in the house.", five = {
	caught({ "Invisible Wall" }, 4, "Walk 4 foes into one Invisible Wall"),
	under("stun", 22, "Beat 22 foes who are still having the nightmare"),
	burst({ "Not a Word" }, 4, "Silence 4 foes with one Not a Word"),
	swing("light", 30, "Beat 30 foes in mime, on LIGHT"),
	clean("hurt", 50, "gamzeehive", "Clear Gamzee's hive taking no more than 50 damage") } })
who("horuss", { title = "RUNS LIKE CLOCKWORK", art = "gear", say = "Every part of it is moving, and every part of it is smiling.", five = {
	felled({ "Piston Punch" }, 40, "Beat 40 foes with a Piston Punch"),
	caught({ "Full Gallop" }, 4, "Gallop through 4 foes at once"),
	burst({ "Boiler Burst" }, 4, "Beat 4 foes with one Boiler Burst"),
	swing("heavy", 22, "Beat 22 foes with everything the boiler has saved up, on HEAVY"),
	count("streak", 5, "In Equius's hive, beat 5 foes within 4 seconds", "equiushive") } })
who("cronus", { title = "SOLD OUT TONIGHT", art = "star", say = "They stayed for the whole set. One of them even asked for another.", five = {
	felled({ "Smooth Operator" }, 40, "Beat 40 foes with Smooth Operator"),
	buffed("dmg", 24, "Beat 24 foes during a Power Ballad"),
	caught({ "The Chosen One" }, 4, "Put The Chosen One through 4 foes"),
	swing("heavy", 20, "Beat 20 foes with whatever hope there is left, on HEAVY"),
	count("far", 12, "Beat 12 foes in Eridan's shipwreck from a distance", "eridanhive") } })
who("meenah", { title = "PAID IN FULL", art = "bit", say = "You ran away from a crown and came back with everybody else's.", five = {
	felled({ "Poke Poke" }, 40, "Beat 40 foes with a Poke Poke"),
	buffed("lifesteal", 22, "Beat 22 foes during a Shakedown"),
	caught({ "Royal Robbery" }, 6, "Rob 6 foes with one Royal Robbery"),
	swing("heavy", 22, "Beat 22 foes by throwing them over your shoulder, on HEAVY"),
	count("kills", 22, "Beat 22 foes in Feferi's palace", "feferihive") } })

who("bro", { title = "NEVER SAW HIM MOVE", art = "feather", say = "Whoever they were fighting, he left a while ago.", five = {
	after({ "Flash Step" }, 1.5, 40, "Beat 40 foes within a second and a half of a Flash Step"),
	caught({ "Smuppet Storm" }, 5, "Hit 5 foes with one Smuppet Storm"),
	burst({ "Rooftop Strife" }, 5, "Beat 5 foes with one Rooftop Strife"),
	swing("heavy", 25, "Beat 25 foes while they were looking at Cal, on HEAVY"),
	clean("hurt", 20, "daveapt", "Clear your own roof taking no more than 20 damage") } })
who("mom", { title = "STEADY HAND", art = "star", say = "One shot, one ball gown, not a hair out of place.", five = {
	caught({ "Laser Precision" }, 4, "Put one shot of Laser Precision through 4 foes"),
	after({ "Appearifier" }, 3, 30, "Beat 30 foes within 3 seconds of using the Appearifier"),
	burst({ "One for the Road" }, 5, "Beat 5 foes with One for the Road"),
	swing("heavy", 22, "Beat 22 foes with the mop, on HEAVY"),
	count("far", 14, "Beat 14 foes outside your own house from a distance", "rosehouse") } })
who("grandpa", { title = "OVER THE MANTELPIECE", art = "leaf", say = "You looked it square in the eye. There's a plaque and everything.", five = {
	felled({ "Flintlock Pair" }, 50, "Beat 50 foes with the Flintlock Pair"),
	under("mark", 40, "Beat 40 foes a Big Game Hunter has sized up"),
	burst({ "Trophy Shot" }, 4, "Beat 4 foes with one Trophy Shot"),
	swing("heavy", 22, "Beat 22 foes with a trap well laid, on HEAVY"),
	count("far", 16, "Beat 16 foes on your own island from a distance", "jadehouse") } })
who("dad", { title = "EMPLOYEE OF THE CENTURY", art = "sweet", say = "You were home by six, there was cake, and you never raised your voice.", five = {
	felled({ "Fatherly Uppercut" }, 50, "Beat 50 foes with a Fatherly Uppercut"),
	caught({ "Birthday Surprise" }, 5, "Surprise 5 foes with one Birthday Surprise"),
	buffed("dmg", 30, "Beat 30 foes while you are So Very Proud"),
	swing("heavy", 20, "Beat 20 foes with a faceful of cake, on HEAVY"),
	count("block", 14, "Block 14 blows outside your own front door", "johnhouse") } })

------------------------------------------------------------------ reading a save
function M.of(p, id) return p.Mastery and p.Mastery[id] or nil end
function M.has(p, id, n) -- how much of a challenge there is: 0 to its n (a clean floor is done or it isn't)
	local m, c = M.of(p, id), M.list[id].five[n]
	return math.min(m and m.c and m.c[tostring(n)] or 0, c.how == "clean" and 1 or c.n)
end
function M.need(id, n) local c = M.list[id].five[n] return c.how == "clean" and 1 or c.n end
function M.done(p, id, n) return M.has(p, id, n) >= M.need(id, n) end
function M.challenges(p, id) local n = 0 for i in M.list[id].five do if M.done(p, id, i) then n += 1 end end return n end
function M.xp(p, id) local m = M.of(p, id) return m and m.xp or 0 end
function M.level(p, id) -- the tenth has to wait for the challenges
	local xp, n = M.xp(p, id), 0
	for i, at in M.AT do if xp >= at then n = i end end
	return n == M.MAX and M.challenges(p, id) < #M.list[id].five and M.MAX - 1 or n
end
function M.toward(p, id) -- how far into the next level, 0 to 1, and the points it takes from here
	local xp, n = M.xp(p, id), M.level(p, id)
	if n >= M.MAX then return 1, 0 end
	local from, to = n > 0 and M.AT[n] or 0, M.AT[n + 1]
	return math.clamp((xp - from) / (to - from), 0, 1), math.max(0, to - xp)
end
function M.owns(p, id, reward) return M.level(p, id) >= AT[reward] end
function M.at(reward) return AT[reward] end
function M.mastered(p, id) return M.level(p, id) >= M.MAX end
function M.total(p) local n = 0 for id in M.list do if M.mastered(p, id) then n += 1 end end return n end
function M.levels(p) local n = 0 for id in M.list do n += M.level(p, id) end return n end

M.TITLE = "m_" -- p.Title = "m_john": a mastery title, not the one from his file
function M.titled(key) return type(key) == "string" and key:sub(1, 2) == M.TITLE and M.list[key:sub(3)] or nil end

do -- self-check
	local names = {}
	for _, c in Characters.list do for _, f in c.forms do for _, a in f.abilities do names[a.name] = true end end end
	local titles, texts = {}, {}
	for _, id in Characters.order do
		local d = M.list[id]
		assert(d and #d.five == 5, "no five challenges for " .. id)
		assert(not titles[d.title], "one title twice: " .. d.title)
		titles[d.title] = true
		local mine = {}
		for _, f in Characters.list[id].forms do for _, a in f.abilities do mine[a.name] = true end end
		for i, c in d.five do
			assert(M.HOW[c.how] and c.n and not texts[id .. c.text], "challenge " .. i .. " of " .. id)
			for _, a in c.ab or {} do assert(mine[a], id .. " can't do " .. a) end
			texts[id .. c.text] = true
		end
	end
	assert(#M.AT == M.MAX and #M.REWARDS == M.MAX, "ten of each")
	local p = { Mastery = { john = { xp = 5000, c = {} } } }
	assert(M.level(p, "john") == 9 and M.level(p, "rose") == 0, "the tenth waits for the challenges")
	p.Mastery.john.c = { ["1"] = 40, ["2"] = 6, ["3"] = 30, ["4"] = 8, ["5"] = 1 }
	assert(M.mastered(p, "john") and M.owns(p, "john", "skin") and M.total(p) == 1 and M.toward(p, "john") == 1, "and then it is all theirs")
	p.Mastery.john.xp = 160
	assert(M.level(p, "john") == 1 and math.abs(M.toward(p, "john") - 0.5) < 0.01, "halfway to the second")
end

return M
