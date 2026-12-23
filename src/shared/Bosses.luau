--[[ How every boss fight goes on after its first half, and what is said while it does. The tricks themselves are in Content.enemies and server/Enemies;
the ground's own part (rim, dark, hands, tide) is in server/BossFights, and client/BossFX draws it.

turn: { at = share of health, big, small = the page that comes up, pace = everything they do comes round this much sooner, more = numbers of their tricks that change,
	ground = what the place starts doing }. Never more health and never plain more damage: the second half asks for something else.
lines: { open, turn, fell = one of you goes down, last = nearly beaten, gone = beaten }. aside = they don't talk in the comic, or not to you: it is told, not said.
The words are ours. Trolls keep the quirk the comic gives them. ]]

local Content = require(script.Parent.Content)

local B = { list = {} }
B.LAST = 0.15 -- "nearly beaten"
-- The ground. rim: the Battlefield loses its outermost squares, one ring at each share of his health (half its width in studs once each is gone).
B.RIM = { tile = 19, at = { 0.75, 0.5, 0.25 }, left = { 95, 76, 57 }, warn = 3, dmg = 7, every = 0.5 }
-- hands: arms that turn on the floor round where the boss stood, like a clock's or a record player's. Jump them. every/warn/dur/spin(radians a second)/reach/wide
B.HANDS = { every = 14, warn = 1.4, dur = 6, spin = 0.95, reach = 46, wide = 1.6, high = 4, dmg = 0.6, cd = 1 }
-- tide: a wave the whole width of the floor goes across it. Jump it.
B.TIDE = { every = 12, warn = 1.6, speed = 36, half = 90, wide = 2.2, high = 4, dmg = 0.8 }

local function boss(id, color, turn, lines) B.list[id] = { color = color, turn = turn, lines = lines } end

boss("blackking", "E8E4F0", { at = 0.5, big = "The Reckoning", small = "Lead his own meteors onto him", ground = "rim" }, { aside = true,
	open = "He has been on this square since the beginning. He looks down, eventually.", turn = "He raises the sceptre, and the sky starts coming down.", rim = "The edge of the board is giving way. Stay in the middle.",
	fell = "He doesn't notice.", last = "His crown has slipped. Nobody is going to tell him.", gone = "The Black King is down. The board is yours." })
boss("jacknoir", "FF5A5A", { at = 0.6, big = "The Red Miles", small = "Jump them, or be somewhere else" }, { aside = true,
	open = "He was going to do paperwork today. He looks delighted.", turn = "He holds up the ring. It gets very quiet.", fell = "He wipes the sword on something. It might be your hat.",
	last = "For the first time today, he checks where the door is.", gone = "He's gone. There's a feather, and a form in triplicate." })
boss("snowman", "3FCF62", { at = 0.45, big = "Lights Out", small = "She knows this table without looking", pace = 0.85, more = { lash = { n = 4 } }, ground = "dark" }, {
	open = "You break. I'll watch.", turn = "Let's see how you play without the lights.", fell = "Corner pocket.", last = "Careful. You know what happens to everything if you sink me.", gone = "She puts her cue down, very gently, and leaves you to it." })
boss("spades", "E8E8F0", { at = 0.5, big = "He Stops Waiting", small = "More knives. Fewer jokes.", pace = 0.75, more = { wit = { most = 2, beat = 0.55 } } }, {
	open = "You're in my way, and I'm in a bad mood. Only one of those is going to change.", turn = "All right. No more waiting for it.", fell = "And stay there.",
	last = "This is a TACTICAL pause.", gone = "Tell nobody about this. I mean it." })
boss("clubs", "E8E8F0", { at = 0.5, big = "All of Them at Once", small = "He has found the other pocket", pace = 0.8, more = { bombs = { n = 6, gap = 0.25 } } }, {
	open = "Oh! Hello! Are we fighting? I brought some things!", turn = "I had more! I had SO many more!", fell = "Oh no. Was that one of mine?", last = "I don't feel very good.", gone = "I'll just... go home, then. Bye!" })
boss("hearts", "E8E8F0", { at = 0.5, big = "Racing Pulse", small = "It's going faster now. So is yours.", pace = 0.85, more = { beat = { n = 5, rest = 0.95 } } }, {
	open = "Hope you're not the emotional type.", turn = "Now you've got my heart going.", fell = "Aw. Broke.", last = "I'm fine. It's a flesh wound. I've got a lot of flesh.", gone = "That's me done. Don't make it romantic." })
boss("diamonds", "E8E8F0", { at = 0.5, big = "Loose Ends", small = "Fewer clean spots than there were", pace = 0.8, more = { holes = { n = 2, clear = 3.6 } } }, {
	open = "You're not dressed for this.", turn = "You've creased the suit. That changes things.", fell = "Somebody sweep that up.", last = "I'd planned for this. I'd planned to like it more.", gone = "He straightens his tie, and he leaves. He was never here." })
boss("lilcal", "F2A400", { at = 0.5, big = "HAA HAA", small = "Don't look away. You can't look at everything.", pace = 0.85, ground = "dark" }, { aside = true,
	open = "He is sitting down. You're nearly sure he was sitting down.", turn = "The lights go. When you find him again, he's nearer.", fell = "His face hasn't changed. It doesn't.", last = "One of his arms has come off. It's pointing at you.", gone = "He's only a puppet. He has only ever been a puppet." })
boss("squarewave", "F2740A", { at = 0.5, big = "Double Tempo", small = "He has found the fast setting", more = { }, pace = 0.7, ground = "hands" }, {
	open = "YO! I have prepared SEVERAL verses!", turn = "FASTER! My rhymes are getting FASTER!", fell = "Was it the rhyme? It was the rhyme!", last = "Bzzt. I am having a GREAT time.", gone = "GOOD GAME! Can we go again? We should go again!" })
boss("sawtooth", "F2740A", { at = 0.55, big = "The Record Turns", small = "Jump the arm when it comes round", ground = "hands", more = { barrage = 7 } }, { aside = true,
	open = "He nods, once, on the beat. That was the warning.", turn = "He drops the needle, and the floor starts to turn.", fell = "He doesn't stop the track.", last = "There are sparks. They're in time.", gone = "The beat stops. He puts out a fist for you to bump." })
local FELT = "3FCF62"
boss("itchy", FELT, { at = 0.5, big = "Too Many Laps", small = "He's leaving earlier than he arrives", pace = 0.65, ground = "hands" }, { aside = true,
	open = "He's already bored.", turn = "The clock behind him starts running too.", fell = "He was gone before you landed.", last = "He's slowing down. He's only very fast now.", gone = "Number one, out first." })
boss("cans", FELT, { at = 0.5, big = "A Whole Month", small = "He's rolling up his sleeves. He has no sleeves.", pace = 0.85, ground = "hands", more = { punch = 85 } }, { aside = true,
	open = "He looks at a calendar, then at you.", turn = "He tears off a page. Then the rest of them.", fell = "See you on Thursday.", last = "He's sitting on what used to be a wall.", gone = "Number fifteen, out. The floor thanks you." })
boss("eggs", FELT, { at = 0.5, big = "Everybody's Early", small = "There are more of him than there were", pace = 0.75, more = { copies = { every = 7, max = 6 } } }, { aside = true,
	open = "His timer is already going. It's always going.", turn = "Ding. Ding ding ding.", fell = "Several of him look sorry.", last = "The timer's nearly done, and so is he.", gone = "Ding." })
boss("biscuits", FELT, { at = 0.5, big = "Out of the Oven", small = "He's sure it worked this time", pace = 0.75, more = { oven = { wait = 1.8, radius = 15 } } }, { aside = true,
	open = "He's got the oven. He wants you to know about the oven.", turn = "He's been to the future. It was in the oven.", fell = "He checks if you're done.", last = "He'd like to get back in now.", gone = "He climbs in and shuts the door. It's an ordinary oven." })
boss("crowbar", FELT, { at = 0.5, big = "Plan B", small = "He'd rather it hadn't come to this", pace = 0.8, more = { guard = { hold = 3.4 } } }, {
	open = "Seven of us are better at this than me. They're all lost.", turn = "Fine. We do it the other way.", fell = "Nothing personal. It's a schedule.", last = "I'd like it noted that the PLAN was good.", gone = "Number seven, out. I'll walk." })
boss("sawbuck", FELT, { at = 0.5, big = "Mind the Time", small = "It goes off more easily now", more = { skip = { every = 0.12 } } }, { aside = true,
	open = "He's far too big to miss. That's the problem.", turn = "Time's coming out of him all over the place.", fell = "You'll be back. You were a moment ago.", last = "He's sure this has already happened.", gone = "Number ten, out. What time is it?" })
boss("clover", FELT, { at = 0.5, big = "Four Leaves, Four Ways", small = "His luck is coming back quicker", pace = 0.8, more = { luck = { back = 5 }, riddle = { n = 9 } } }, {
	open = "What has four leaves, and isn't scared of you? Hee hee!", turn = "Ohh, I'm feeling LUCKY!", fell = "I didn't even do that one! That just HAPPENED!", last = "That's odd. I don't usually get hit by things.", gone = "Oh well! Somebody had to be unlucky, and it's usually everybody else!" })
boss("die", FELT, { at = 0.5, big = "One Pin Left", small = "He's stopped being careful with it", pace = 0.7, more = { pins = { warn = 0.75, radius = 10 } } }, { aside = true,
	open = "He's holding a doll with your hair.", turn = "He takes all the pins out, and starts again.", fell = "He crosses you off a very long list.", last = "He's trying to remember a place where he wins.", gone = "Number six, out. There's a pin on the floor. Leave it there." })
boss("fin", FELT, { at = 0.5, big = "He's Seen This Bit", small = "He's looking further ahead", pace = 0.8, more = { ahead = { n = 5, lead = 1.15 } } }, { aside = true,
	open = "He nods as if you'd just said something. You were about to.", turn = "He starts swinging at where you'll be next week.", fell = "He'd already looked away.", last = "He doesn't like what's coming. He can see it.", gone = "Number five, out. He knew." })
boss("trace", FELT, { at = 0.5, big = "Old Footprints", small = "He's on more of your trail than before", pace = 0.8, more = { past = { keep = 3.2, dur = 7 } } }, { aside = true,
	open = "He's looking at the floor behind you.", turn = "He's found where you came in.", fell = "He knew where you'd been. Now he knows where you are.", last = "He keeps glancing back over his own shoulder.", gone = "Number three, out. You can walk where you like again." })
boss("doze", FELT, { at = 0.5, big = "Waking Up", small = "He's nearly awake. It's worse.", pace = 1, more = { windup = 1.9, speed = 8 }, ground = "hands" }, { aside = true,
	open = "He's on his way. Give him a minute.", turn = "One of his eyes is open now.", fell = "He'll hear about it tomorrow.", last = "He's starting to feel what you did at the beginning.", gone = "Number two, out. He'll fall over in a moment." })
boss("stitch", FELT, { at = 0.5, big = "On the House", small = "He sews faster when he's cross", pace = 0.75, more = { mend = { dur = 3.8 } } }, {
	open = "Stand still. I need your measurements.", turn = "Look at this. LOOK at this. I've got a hundred of these to fix.", fell = "You'll want that taken in.", last = "I can't sew this. It's all hole.", gone = "Number nine, out. You're paying for the suit." })
boss("matchsticks", FELT, { at = 0.5, big = "The Whole Box", small = "More fires, more doors", pace = 0.8, more = { fires = { n = 5, hops = 5, warn = 0.75 } } }, { aside = true,
	open = "It's got warm in here.", turn = "He strikes the rest of the box at once.", fell = "Smoke, where you were.", last = "He's flickering.", gone = "Number eleven, out. Somebody open a window." })
boss("quarters", FELT, { at = 0.5, big = "Loose Change", small = "He doesn't stop at the wall any more", pace = 0.65, more = { rush = { speed = 92, warn = 0.75 } } }, { aside = true,
	open = "Between him and you there was some furniture.", turn = "He picks up the pace, and a table.", fell = "He'll pay for that. In quarters.", last = "He's leaning on something. It's leaning too.", gone = "Number fourteen, out. Keep the change." })
boss("condesce", "FF5AB8", { at = 0.5, big = "High Tide", small = "The sea comes when she calls. Jump it.", ground = "tide", pace = 0.9, more = { hurl = { n = 6 } } }, {
	open = "u in MY house now guppy", turn = "u been splashin around in the shallow end", fell = "glub glub", last = "aint nobody laid a hand on me in a thousand sweeps", gone = "She leaves the way she came: as if it had been her idea." })
boss("mindfang", "4A8AE8", { at = 0.5, big = "All the Luck", small = "She's throwing more often now", pace = 0.7 }, {
	open = "I do hope you're gr8 at this. The last one was over so soon.", turn = "My luck has never once run out. Shall we 8oth see?", fell = "How disappointing. I'd set aside the whole evening.", last = "Now THIS is worth writing down.", gone = "8ravo. I'll 8e sure to leave you out of the journal." })
boss("dualscar", "B45AE0", { at = 0.5, big = "Rough Water", small = "The sea has started taking his side", pace = 0.75, ground = "tide" }, {
	open = "youre on my wwater, landdwweller. thats a hangin matter", turn = "evven the sea is tired of you", fell = "an nobody evven laughed", last = "this is NOT howw the ballad goes", gone = "wwrite somethin nice on it. nobody evver does" })
boss("redglare", "2FB8B0", { at = 0.5, big = "Second Hearing", small = "The witnesses are airborne", pace = 0.7 }, {
	open = "TH3 COURT 1S 1N S3SS1ON. 1T 1S 4LSO ON F1R3", turn = "TH3 PROS3CUT1ON C4LLS 4 DR4GON", fell = "NO FURTH3R QU3ST1ONS", last = "1 OBJ3CT. TO 4LL OF TH1S", gone = "C4S3 D1SM1SS3D. TH1S T1M3" })
boss("darkleer", "4A7AFF", { at = 0.5, big = "Every Arrow", small = "He was only ever told to use one", pace = 0.75 }, {
	open = "I am ordered to be here. I advise you not to be.", turn = "You make this unnecessarily difficult. I am almost grateful.", fell = "Forgive me. Or don't. It has been a long career.", last = "My aim has gone. It went once before.", gone = "Then I am relieved of duty. At last." })
boss("highblood", "B07AFF", { at = 0.5, big = "Nobody Laughed", small = "Stay close when he stops smiling", pace = 0.75 }, {
	open = "TELL ME A JOKE, LITTLE ONE.", turn = "THAT WAS NOT THE PUNCHLINE.", fell = "HA. HA. HA.", last = "I HAVE HEARD THIS ONE BEFORE.", gone = "GOOD ONE." })
boss("summoner", "E08A3A", { at = 0.5, big = "The Whole Herd", small = "He's only been calling the near ones", pace = 0.75 }, {
	open = "I've no quarrel with you. I've a lot of friends who might.", turn = "Then I'll call the ones from further off.", fell = "Get up. I'd rather you got up.", last = "I've had worse from an empress.", gone = "Well fought. Mind the bulls on your way out." })
boss("bro", "F2740A", { at = 0.5, big = "Second Verse", small = "He was going easy on you", pace = 0.75, more = { cuts = { n = 7, hang = 0.7 } } }, { aside = true,
	open = "There's a sword in the fridge. He's not in the fridge.", turn = "He takes his cap off, and puts it back on. It's serious now.", fell = "He gives you a minute. He counts it.", last = "His shades have slipped a quarter of an inch.", gone = "He nods. That's the most anybody's ever got." })

-- The two that had a turn before this file keep their own numbers; the rest get theirs.
for id, b in B.list do
	local def = Content.enemies[id]
	def.phase = def.phase or { at = b.turn.at, big = b.turn.big, small = b.turn.small }
end

-- What they are from the turn on: the same person, but for the numbers above.
function B.after(id, def)
	local T = B.list[id] and B.list[id].turn
	if not T then return def end
	local own = table.clone(def) -- whole copies all through: some of these go over a remote, which loses what is only inherited
	local function quicker(v) local c = table.clone(v) c.every *= T.pace or 1 return c end
	if def.acts then
		own.acts = {}
		for i, act in def.acts do own.acts[i] = quicker(act) end
	end
	for k, v in Content.enemies[id] do
		if type(v) == "table" and type(v.every) == "number" and k ~= "skip" and k ~= "reck" then -- Sawbuck's `every` is a share of his health
			own[k] = quicker(v)
		end
	end
	if def.zip then own.zip = def.zip * (T.pace or 1) end
	for k, v in T.more or {} do
		if type(v) ~= "table" then own[k] = v
		else
			if own[k] == def[k] then own[k] = table.clone(def[k]) end
			for f, n in v do own[k][f] = n end
		end
	end
	return own
end

do -- self-check: everybody with a health bar across the screen has a second half and something to say; every changed number was there before
	for id, def in Content.enemies do
		if def.boss and id ~= "effigy" then
			local b = assert(B.list[id], "no second half for " .. id)
			for _, k in { "open", "turn", "fell", "last", "gone" } do assert(b.lines[k] and #b.lines[k] <= 110, id .. "." .. k) end
			for k, v in b.turn.more or {} do
				assert(def[k] ~= nil, id .. " has no " .. k)
				if type(v) == "table" then for f in v do assert(def[k][f] ~= nil, id .. "." .. k .. "." .. f) end end
			end
			local after = B.after(id, def)
			assert(after.hp == def.hp and after.dmg == def.dmg and after.name == def.name, id)
		end
	end
	assert(math.abs(B.after("spades", Content.enemies.spades).wit.every - 6.75) < 1e-6 and B.after("spades", Content.enemies.spades).wit.radius == 14)
	assert(B.after("sawbuck", Content.enemies.sawbuck).skip.every == 0.12)
end

return B
