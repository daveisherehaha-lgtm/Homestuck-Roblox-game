--[[ What goes on in the four Lands whether or not anybody asks it to (PLAN2 Stage 5): the consorts walk their rounds, stop when they're talked to, and
now and then all go and listen to one of them; they know some of you by sight; and now and then somebody turns up who doesn't live there.
A round is a list of places. The server says only from where, to where, since when and for how long (attributes on the model), and
client/Adventure moves them, so it is smooth; the server's own copy follows twice a second, for prompts and for talking.
Nobody walks in a Land with no one in it. Visitors come from the time, so it is the same one on every server. ]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Adventure = require(script.Parent.Adventure)
local Lands = require(script.Parent.Lands)
local Bonds = require(script.Parent.Bonds)

local Life = {}
local V, CF = Vector3.new, CFrame.new
local FLAT = V(1, 0, 1)
local rng = Random.new()

------------------------------------------------------------------ their rounds
-- stops: { x, z, seconds there, face = { x, z }, act = "hello" | "cheer" | "talk", say = what they mutter }. meet: where they stand to listen.
local function round(cx, cz, r, n, wait) -- somebody who goes round something
	local out = {}
	for i = 1, n do local a = i / n * math.pi * 2 out[i] = { cx + math.cos(a) * r, cz + math.sin(a) * r, i % 4 == 0 and wait or 0 } end
	return out
end
Life.ROUNDS = {
	lowas = {
		elder = { speed = 2, meet = { -8, -10 }, stops = { { -8, -10, 60 } } },
		lamplighter = { speed = 4.5, meet = { 7, -7 }, stops = {
			{ 10, -4, 9 }, { 17, 0, 5, face = { 22, 0 }, say = "that one's fine." }, { 9, 15, 5, face = { 11, 19 }, say = "that one's fine." }, { -9, 15, 5, face = { -11, 19 }, say = "that one's... fine." }, { 9, 15, 0 }, { 17, 0, 0 } } },
		sweeper = { speed = 3, meet = { -12, 14 }, stops = {
			{ -26, 18, 7, act = "talk", say = "sweep, sweep." }, { -29, 8, 7, act = "talk", say = "sweep." }, { -30, -4, 9, act = "talk", say = "it's back. good." }, { -29, 8, 4 } } },
		worried = { speed = 6, meet = { 9, 4 }, stops = { { 24, 20, 4 }, { 27, 9, 2, say = "oh dear." }, { 27, -4, 3, face = { 84, -52 }, say = "they're still there." }, { 27, 9, 1 } } },
		little = { speed = 9, meet = { -5, 8 }, stops = { { 4, 14, 5, act = "hello", say = "glub!" }, { -5, 13, 1 }, { 0, 28, 2, act = "cheer" }, { 6, 13, 1 } } },
	},
	lolar = {
		keeper = { speed = 1.6, meet = { -9, 20 }, stops = { { -9, 20, 20 }, { -4, 33, 14, face = { 0, 60 }, say = "Hm. Rain." }, { 5, 37, 14, face = { 0, 60 } }, { -4, 33, 6 } } },
		reader = { speed = 2, meet = { -3, 22 }, stops = { { 11, 24, 12 }, { 13, 17, 14, face = { 8, 12 }, act = "talk", say = "Rude. Quite rude." }, { 3, 16, 14, face = { 8, 12 }, say = "A hat." } } },
		tiny = { speed = 1.2, meet = { 15, 29 }, stops = { { 20, 34, 30 }, { 17, 38, 30 } } },
		casey = { speed = 5, stops = round(-62, -44, 12, 16, 4) },
	},
	lohac = {
		clerk = { speed = 9, meet = { -7, -12 }, stops = { { -7, -12, 4, act = "talk", say = "nak! up two!" }, { 8, -13, 3, act = "talk", say = "down two!" }, { 2, -4, 2, act = "talk", say = "nobody touch anything!" } } },
		trader = { speed = 5, meet = { -2, 9 }, stops = { { 17, 12, 8, act = "talk", say = "one hat! barely sat on!" }, { 6, 14, 6 }, { -6, 13, 8, act = "talk", say = "nak. no takers." }, { 6, 14, 3 } } },
		guard = { speed = 3, meet = { -21, 9 }, stops = { { -30, 44, 12 }, { -37, 40, 6, face = { -44, 40 }, say = "correct." }, { -37, 29, 6, face = { -44, 29 }, say = "correct. probably." }, { -37, 40, 2 } } },
		tiny = { speed = 11, meet = { -12, 30 }, stops = { { 4, 40, 4, act = "hello", say = "nak!" }, { -6, 42, 1 }, { 10, 46, 2, act = "cheer" }, { 0, 48, 1 } } },
	},
	lofaf = {
		keeper = { speed = 4, meet = { -8, 34 }, stops = { { -8, 34, 10 }, { -2, 23, 8, face = { 26, 4 }, say = "...four. no. five." }, { -11, 21, 8, face = { -46, 22 }, act = "talk", say = "thip? thip thip?" } } },
		knitter = { speed = 2.4, meet = { -2, 31 }, stops = { { 12, 38, 22 }, { 6, 31, 14, face = { 26, 4 }, say = "it was just there." } } },
		tiny = { speed = 9, meet = { -4, 38 }, stops = round(-2, 52, 4, 8, 3) },
	},
}
-- When they all go and listen: who talks, and what is said. The others put in a word at the end of each line.
Life.EVERY, Life.MEET = 420, 60
Life.TALES = {
	lowas = { by = "elder", word = "glub.", lines = { "gather in. it is time for the story about the wind.", "there was some wind. then there wasn't.", "one day somebody blows, very hard, and there is again.", "that is the end. it hasn't happened yet. sweep up after yourselves." } },
	lolar = { by = "keeper", word = "Hm.", lines = { "Sit. Or don't. There's time.", "The rain had a word it couldn't say, and so it said all the others.", "We listened to every one, to be polite.", "That was nine hundred years ago. I believe it's nearly finished." } },
	lohac = { by = "clerk", word = "NAK!", lines = { "minutes of the meeting! item one! time!", "there isn't any! item two!", "who bought the lava? put your hand up. put it DOWN, it's on fire!", "meeting closed! we made a profit! nobody ask in what!" } },
	lofaf = { by = "keeper", word = "thip!", lines = { "count with me. one frog.", "two frogs. the one who bites.", "three, four. five, asleep.", "and one more than that, whom nobody has met. thip. mind your feet on the way home." } },
}

------------------------------------------------------------------ the ones they know by sight (Adventure.talk says it first, once a visit). troll: any of them who isn't named
Life.KNOWS = {
	lowas = {
		elder = { john = "glub. it's you. the wind boy. you were taller in the prophecy. they always are.", vriska = "you've got a lot of eights in you. i was told about a laugh like that. i'm going to be polite, and stand further away.",
			rose = "you're from the land with the sea in it. we got one of your umbrellas once. it came out of a pipe.", jane = "you have the look of somebody who used to run a shop here. or will. glub.", troll = "you've got horns. nobody mentioned horns. are they load-bearing?" },
		lamplighter = { john = "you're the one the wind is for. it's a bit late. i'm not complaining. i am, a little.", kanaya = "glub! you're glowing. are you looking for work?", karkat = "why are you shouting? oh. that's just your face. sorry.",
			sollux = "your eyes are two different lamps. are they both... are they both supposed to do that?", troll = "horns! you could hang a lamp on each of those. think about it. there's no pressure." },
		sweeper = { john = "you brought your own hammer. do you know how many things i could sweep up after a hammer? thank you.", gamzee = "please don't drop anything sticky.", dave = "you're standing in the oil on purpose. you did it to look relaxed. i saw you check." },
		worried = { equius = "you're very big. please don't lean on the village.", gamzee = "please don't honk. please. i heard it from here last time.", bro = "is there a puppet with you? is it behind me? don't say.", dad = "oh. a hat. a respectable one. i feel better. is that cake?", john = "it's you! the imps are scared of you. can you stand there for a while? for a year?" },
		frog = { jade = "you! your boots! those are the footprints! i TOLD them it was from somewhere cold!", kanaya = "you've got a frog look about you. as if you were meant to have one and somebody lost it.", nepeta = "you're not going to pounce on it, are you? if we find it?" },
	},
	lolar = {
		keeper = { rose = "There you are. You're only nine hundred years late, and you've brought knitting. Good. It'll be a while yet.", kanaya = "She talks about you, you know. The stones do, I mean. There's one that's only your name, spelled carefully.",
			john = "The boy with the bath in his hall. We're all very sorry about that.", dave = "You may stand there and say nothing. We're used to it. The last one did it for a week.", troll = "Horns. Those will be useful for hanging something on. Not today. We'll think what." },
		reader = { rose = "Oh. Oh dear. You're her. I've read ever such a lot about you, and I should like to apologise for the part I laughed at.", roxy = "You're on the back of one of the stones! It says you can read this one. Everybody else thinks it's a cat.",
			vriska = "There's a stone about you as well. It's crossed out. Somebody carved it again next to that, and crossed it out harder.", john = "You're the one who laughed. About the bath. I've always wanted to ask what it was like." },
	},
	lohac = {
		clerk = { dave = "YOU! you're the reason there's a line on the board that only goes up! do you want to sit down? do you want MY seat? i've never used it!", karkat = "finally! somebody who talks at the right volume! NAK!", terezi = "please don't lick the board. it was bad enough last time.",
			meenah = "sold! whatever it is! you've got the look of somebody who owns it already!", troll = "horns up! horns down! everybody's an expert! can those get a signal?" },
		trader = { dave = "it's you. i'm not selling. i know how this goes. ...how much?", vriska = "no. no dice. i mean it. those dice in your hand. no.", dirk = "you've got the glasses but they're the wrong shape. are you him later, or him sideways?", equius = "don't touch the hat. you've broken two just by looking impressed." },
		guard = { aradia = "nak. you know what time it is. i can tell. you know ALL of what time it is. could you look at one of my clocks?", dave = "which one of you is this? it's for the book. i've got you down as arriving twice and leaving three times.", bro = "you haven't moved since you came in. neither have i. this is the best shift i've ever had." },
	},
	lofaf = {
		keeper = { jade = "thip! it's you! they've all sat up. look at them. they never sit up for me. how did you leave us so many and still have some over?", dave = "you came back. in the cold. you've got a frog in your pocket again. no, don't check. let it have this.",
			karkat = "i was told that you know about frogs, and that i wasn't to say so, because you'd shout. i haven't said so.", nepeta = "you can look at them. LOOK. with your eyes. from there.", john = "you're a friend of hers. you've got the same way of not noticing it's cold." },
		knitter = { jade = "oh, there you are. you nodded off in the middle of a sentence. the sentence was \"i'm not sleepy\".", dave = "you've got a scarf now. good. she said you wouldn't ask.", grandpa = "you came through once, a long time ago, with a rifle and a great deal to say. sit down. say some more of it." },
	},
}

------------------------------------------------------------------ moving
local where = {} -- c -> where they stand
local function peopled(land) for _, pl in Players:GetPlayers() do if pl:GetAttribute("Floor") == land then return true end end return false end
local function set(c, from, to, dur, face) -- all in one step, so that it arrives together
	local m = c.model
	m:SetAttribute("WA", from)
	m:SetAttribute("WB", to)
	m:SetAttribute("W0", workspace:GetServerTimeNow())
	m:SetAttribute("WD", dur)
	if face and ((face - to) * FLAT).Magnitude > 0.1 then m:SetAttribute("WF", ((face - to) * FLAT).Unit) end
	where[c] = to
end
local function put(c, at, dir)
	local root = c.model.PrimaryPart
	root.CFrame = CFrame.lookAlong(at + V(0, root.Size.Y / 2, 0), dir)
end
local function stop(c, at) -- somebody wants a word: they turn to whoever it is
	local who = Adventure.with(c)
	local to = who and who.Character and who.Character:GetPivot().Position
	set(c, at, at, 0, to)
	put(c, at, c.model:GetAttribute("WF"))
end
local function go(c, to, speed) -- true once they are there
	local from = where[c]
	local gap = (to - from) * FLAT
	if gap.Magnitude < 0.2 then return true end
	local dur, t0, dir = gap.Magnitude / speed, os.clock(), gap.Unit
	set(c, from, to, dur, to + dir)
	while true do
		local k = math.min((os.clock() - t0) / dur, 1)
		local at = from:Lerp(to, k)
		if Adventure.with(c) then stop(c, at) return false end
		put(c, at, dir)
		if k >= 1 then return true end
		task.wait(math.min(0.5, dur * (1 - k) + 0.02))
	end
end
local function mutter(c, land, text)
	for _, pl in Players:GetPlayers() do if pl:GetAttribute("Floor") == land then Net.FX:FireClient(pl, "mutter", { model = c.model, text = text }) end end
end
local function act(c, land, move) for _, pl in Players:GetPlayers() do if pl:GetAttribute("Floor") == land then Net.FX:FireClient(pl, "gesture", { model = c.model, move = move }) end end end
local called = {} -- land -> a story is on
local function linger(c, land, secs) -- stand about, until it's time or somebody comes
	local t0 = os.clock()
	while os.clock() - t0 < secs do
		if Adventure.with(c) then
			stop(c, where[c])
			repeat task.wait(0.4) until not Adventure.with(c)
			return
		end
		if called[land] then return end
		task.wait(0.4)
	end
end
local function live(land, c, r)
	local O = Content.LANDS[land]
	local function spot(q) return O + V(q[1], c.at.Y, q[2]) end
	where[c] = O + c.at
	c.model.PrimaryPart.CanCollide = false -- they'd shove you off the path otherwise
	set(c, where[c], where[c], 0, where[c] + c.model.PrimaryPart.CFrame.LookVector)
	CollectionService:AddTag(c.model, "HS_Walker")
	local i = 1
	while c.model.Parent do
		if not peopled(land) then task.wait(1) continue end
		if called[land] and r.meet then
			local tale = Life.TALES[land]
			local by = Lands.PEOPLE[land][tale.by]
			if (where[c] - spot(r.meet)).Magnitude > 0.3 then if not go(c, spot(r.meet), math.max(r.speed, 4)) then linger(c, land, 1) end continue end
			set(c, where[c], where[c], 0, c == by and O + V(0, 0, 0) or where[by] or O)
			put(c, where[c], c.model:GetAttribute("WF"))
			task.wait(0.5)
			continue
		end
		local s = r.stops[i]
		if not go(c, spot(s), r.speed) then linger(c, land, 1) continue end -- they carry on from there
		if s.face then
			set(c, where[c], where[c], 0, O + V(s.face[1], 0, s.face[2]))
			put(c, where[c], c.model:GetAttribute("WF"))
		end
		if s.act then act(c, land, s.act) end
		if s.say and rng:NextNumber() < 0.7 then mutter(c, land, s.say) end
		if s[3] > 0 then linger(c, land, s[3] * rng:NextNumber(0.7, 1.3)) end
		i = i % #r.stops + 1
	end
end
local function tell(land) -- the story, once they've had time to come over
	local tale = Life.TALES[land]
	local by = Lands.PEOPLE[land][tale.by]
	called[land] = true
	task.wait(9)
	for _, line in tale.lines do
		if not peopled(land) then break end
		act(by, land, "talk")
		mutter(by, land, line)
		task.wait(5)
		for id, r in Life.ROUNDS[land] do
			if id ~= tale.by and r.meet and rng:NextNumber() < 0.6 then mutter(Lands.PEOPLE[land][id], land, tale.word) task.wait(0.25) end
		end
		task.wait(1.6)
	end
	for id, r in Life.ROUNDS[land] do if r.meet then act(Lands.PEOPLE[land][id], land, "cheer") end end
	task.wait(1.5)
	called[land] = nil
end
Life.tell = tell

------------------------------------------------------------------ visitors: who might turn up, where, and what they say
local VISITORS = {
	{ who = "john", land = "lowas", at = { -13, 26 }, face = { 0, 60 }, hello = { "oh, hey! i was just checking that everything's still here. it is! that never happens.", { "Is this your land?", "mine" }, { "Do the pipes work?", "pipes" } },
		mine = { "i guess so? nobody really gives you a land. you just turn up and some salamanders act like you're late.", { "Do the pipes work?", "pipes" } },
		pipes = { "i got a letter out of one once. it was mostly oil. there's one over by the imps that hums, though. i never did find out why!", { "Is this your land?", "mine" } } },
	{ who = "vriska", land = "lowas", at = { 30, 46 }, face = { 0, 20 }, hello = { "Don't mind me. I'm just seeing how my favourite project is getting along.", { "What project?", "what" }, { "The salamanders are scared of you.", "scared" } },
		what = { "Making a hero out of somebody who thinks a whoopee cushion is a strategy. It's going gr8, thanks for asking.", { "The salamanders are scared of you.", "scared" } },
		scared = { "Good! That's how they know I'm important. One of them gave me a mushroom. I don't know what it wants. I'm keeping it.", { "What project?", "what" } } },
	{ who = "rose", land = "lolar", at = { -20, 34 }, face = { 0, 60 }, hello = { "If you've come about the weather, I'm told that I'm supposed to do something with it, and I'm told so by turtles.", { "Did you play the rain?", "rain" }, { "What's the wool for?", "wool" } },
		rain = { "I took the more direct approach. It involved a great deal of shouting at something in a hole. I'd recommend the chimes.", { "What's the wool for?", "wool" } },
		wool = { "So that I can find my way back. I tied it to something under the lighthouse. Do pull it, if you're the sort of person who pulls things.", { "Did you play the rain?", "rain" } } },
	{ who = "kanaya", land = "lolar", at = { 24, 14 }, face = { 0, 30 }, hello = { "Good Evening. Or Whatever It Is Here. I Had Hoped To Run Into Somebody Else. Purely By Accident.", { "Rose?", "rose" }, { "Do you like it here?", "like" } },
		rose = { "I Couldnt Say. I Brought Her A Pattern For A Cardigan. It Has Taken Me Nine Days To Decide That It Isnt Too Much.", { "Do you like it here?", "like" } },
		like = { "It Is Very Bright And Very Wet. I Am From A Desert. I Find That I Keep Looking At It.", { "Rose?", "rose" } } },
	{ who = "dave", land = "lohac", at = { 30, 34 }, face = { 0, 6 }, hello = { "sup. if you see another one of me dont tell him i was here. he knows. its a whole thing", { "What are you doing here?", "doing" }, { "How do you stop the clocks?", "clocks" } },
		doing = { "closing a loop. i left myself a note that said stand here and look relaxed. so", { "How do you stop the clocks?", "clocks" } },
		clocks = { "same way you stop anything. wait for it. then dont wait. theres a panel round the back of the big board nobody screwed down by the way. no reason", { "What are you doing here?", "doing" } } },
	{ who = "terezi", land = "lohac", at = { -20, 26 }, face = { 0, 6 }, hello = { "H3H3H3! TH1S WHOL3 PL4C3 SM3LLS OF CH3RR13S 4ND B4D D3C1S1ONS.", { "Whose?", "whose" }, { "Did you lick the board?", "lick" } },
		whose = { "H1S, MOSTLY. 1 G4V3 H1M 3XC3LL3NT 4DV1C3. 1T W4S ONLY 4 L1TTL3 B1T F4T4L.", { "Did you lick the board?", "lick" } },
		lick = { "TH3 COURT W1LL NOT 4NSW3R TH4T. TH3 L1N3 4T TH3 TOP T4ST3S L1K3 MON3Y.", { "Whose?", "whose" } } },
	{ who = "jade", land = "lofaf", at = { -20, 30 }, face = { 0, 60 }, hello = { "oh!! hi! sorry, i think i was asleep. was i talking? i do that", { "You were snoring.", "snore" }, { "Do you miss the frogs?", "frogs" } },
		snore = { "i was not! was i? that would explain why the little one is so cross with me", { "Do you miss the frogs?", "frogs" } },
		frogs = { "every day! theres a choir on the temple steps now. if you listen to all of them, one of them will let you in on something :)", { "You were snoring.", "snore" } } },
	{ who = "karkat", land = "lofaf", at = { 30, 40 }, face = { 0, 40 }, hello = { "WHAT. I'M ALLOWED TO BE HERE. IT'S A FREE FROZEN WASTELAND.", { "Are you here about the frogs?", "frogs" }, { "You look cold.", "cold" } },
		frogs = { "NO. MAYBE. SOMEBODY HAS TO CHECK THEIR SPOTS. DO YOU HAVE ANY IDEA HOW MANY PEOPLE JUST ADD FROGS TOGETHER AND HOPE?", { "How SHOULD you do it?", "how" }, { "You look cold.", "cold" } },
		how = { "COLOURS MIX. SPOTS ADD UP. FOUR SPOTS IS TOO MANY, AND YOU'RE BACK TO NONE. IT'S NOT HARD. IT TOOK ME THREE WEEKS.", { "You look cold.", "cold" } },
		cold = { "I'M NOT COLD. THIS IS MY NORMAL FACE. THE SHIVERING IS RECREATIONAL.", { "Are you here about the frogs?", "frogs" } } },
}
Life.SELF = "(you look at each other for a while. neither of you wants to be the one who asks.)"
Life.VISITORS, Life.SLOT, Life.STAY, Life.OFTEN, Life.NEED = VISITORS, 360, 220, 0.6, 4
function Life.visitorAt(n) -- which of them, if any
	local r = Random.new(n * 71 + 612)
	if r:NextNumber() > Life.OFTEN then return nil end
	return VISITORS[(n * 3 + r:NextInteger(0, 1)) % #VISITORS + 1]
end
for _, v in VISITORS do
	assert(type(v.land) == "string", "Life: a line of " .. v.who .. "'s is called land, and that is where they are")
	local g = {}
	for k, n in v do if type(n) == "table" and k ~= "at" and k ~= "face" then g[k] = n end end
	v.c = Adventure.person("visitor_" .. v.who, v.who, g)
	v.c.knows = { [v.who] = Life.SELF }
end
local here -- { model, v }
function Life.here() return here and Characters.list[here.v.who].name .. " · " .. Content.floors[here.v.land].name or nil end -- for the owners' overview
local function send(v) -- they come, or they go
	if here then here.model:Destroy() here = nil end
	if not v then return end
	local O = Content.LANDS[v.land]
	local at, to = O + V(v.at[1], 0.5, v.at[2]), O + V(v.face[1], 0.5, v.face[2])
	local m = Instance.new("Model")
	m.Name = "Visitor"
	local mark = K.part(V(1, 1, 1), CFrame.lookAt(at, to), K.PAPER, nil, m, { Transparency = 1 })
	mark:SetAttribute("Id", v.who)
	mark:SetAttribute("Ghost", true) -- one figure (client/Bonds)
	mark:SetAttribute("Living", true) -- and not a pale one
	m.PrimaryPart = mark
	v.c.model = m
	CollectionService:AddTag(mark, "DreamScene")
	World.prompt(mark, "Talk", v.c.title, 9).Triggered:Connect(function(pl)
		Adventure.talk(pl, v.c)
		Life.met(pl, v.who)
	end)
	m.Parent = workspace.World:WaitForChild("Floor_" .. v.land)
	here = { model = m, v = v }
end
function Life.met(pl, who)
	local p = Data.get(pl)
	if not p then return end
	local a = p.Adventure
	a.met = a.met or {}
	if a.met[who] then return end
	a.met[who] = true
	Data.addGrist(pl, 30)
	local n = 0
	for _ in a.met do n += 1 end
	Data.toast(pl, "SOMEBODY YOU DIDN'T EXPECT · +30 GRIST", "A6FF45")
	if n >= Life.NEED then Bonds.secret(pl, "strangers") end
	Data.push(pl)
end

------------------------------------------------------------------ loose thoughts: lights adrift over the meeting place in the Dream Bubbles. Jump: you hardly weigh anything there
local THOUGHTS = { "...WHERE DID I PUT THE OTHER SHOE", "...IF I COUNT THE STAIRS THERE'S ONE MORE EVERY TIME", "...I SHOULD HAVE SAID SOMETHING. ANYTHING. \"HELLO\"", "...THE SONG GOES UP AT THE END. OF COURSE IT DOES", "...THERE WAS CAKE AND IT WAS FINE, ACTUALLY",
	"...HE WASN'T ANGRY. HE WAS JUST LOUD", "...I NEVER FINISHED THAT DRAWING", "...IT ISN'T FLYING IF YOU'RE ASLEEP. IT IS, THOUGH", "...SHE WAVED. I THOUGHT IT WAS AT SOMEBODY ELSE", "...THE HOUSE HAD ONE MORE ROOM IN IT", "...DON'T WAKE UP YET", "...I KNEW THE ANSWER. IT WAS A FROG" }
Life.MOTES, Life.CATCH = 7, 12
local motes = {}
local function drop(i) -- somewhere over the meeting place, at a height you have to jump for
	local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(9, 25)
	local at = Content.DREAMS + V(math.cos(a) * r, rng:NextNumber(7, 15), math.sin(a) * r)
	motes[i].at, motes[i].free = at, 0
	motes[i].ball.CFrame = CF(at)
	motes[i].ball.Transparency = 0
	motes[i].light.Enabled, motes[i].dust.Enabled = true, true
end
function Life.catch(pl, i)
	local q, p = motes[i], Data.get(pl)
	if not p or q.free > 0 then return false end
	q.free = os.clock() + rng:NextNumber(5, 9)
	q.ball.Transparency, q.light.Enabled, q.dust.Enabled = 1, false, false
	Net.FX:FireClient(pl, "chime", { part = q.ball })
	local a = p.Adventure
	a.thoughts = (a.thoughts or 0) + 1
	Data.addGrist(pl, 5)
	Data.toast(pl, THOUGHTS[(a.thoughts - 1) % #THOUGHTS + 1], "C8FFE0", true)
	if a.thoughts >= Life.CATCH then Bonds.secret(pl, "thoughts") end
	Data.push(pl)
	return true
end
local function thoughts()
	local floor = workspace.World:WaitForChild("Floor_dreams")
	for i = 1, Life.MOTES do
		local ball = K.ball(1.1, CF(Content.DREAMS), Color3.fromHex(i % 2 == 0 and "4FB98A" or "C79A3A"), "Neon", floor, K.NEON)
		ball.Name = "Thought"
		motes[i] = { ball = ball, light = K.light(ball, ball.Color, 10, 0.6), dust = K.emitter(ball, ball.Color, 8, 1.4, 1, 0.25, 180), at = V(), free = 0 }
		drop(i)
	end
	while true do
		task.wait(0.12)
		for _, pl in Players:GetPlayers() do
			local root = pl:GetAttribute("Floor") == "dreams" and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if not root then continue end
			for i, q in motes do if q.free == 0 and (root.Position - q.at).Magnitude < 4.2 then Life.catch(pl, i) end end
		end
		for i, q in motes do if q.free > 0 and os.clock() > q.free then drop(i) end end
	end
end

------------------------------------------------------------------ build
function Life.build()
	for land, list in Life.ROUNDS do
		for id, r in list do
			local c = assert(Lands.PEOPLE[land][id], "Life: nobody called " .. id .. " in " .. land)
			task.spawn(live, land, c, r)
		end
		assert(Lands.PEOPLE[land][Life.TALES[land].by], "Life: nobody to tell it in " .. land)
	end
	for land, list in Life.KNOWS do
		for id, lines in list do
			local c = assert(Lands.PEOPLE[land][id], "Life: nobody called " .. id .. " in " .. land)
			c.knows = lines
		end
	end
	task.spawn(function() -- a story in each Land in turn, by the clock
		local lands = { "lowas", "lolar", "lohac", "lofaf" }
		local last
		while true do
			task.wait(1)
			local t = workspace:GetServerTimeNow()
			for i, land in lands do
				local n = math.floor((t + i * Life.EVERY / 4) / Life.EVERY)
				local into = (t + i * Life.EVERY / 4) % Life.EVERY
				if into < 5 and last ~= land .. n and not called[land] and peopled(land) then last = land .. n task.spawn(tell, land) end
			end
		end
	end)
	task.spawn(function()
		while true do
			local t = workspace:GetServerTimeNow()
			local n, into = math.floor(t / Life.SLOT), t % Life.SLOT
			if not Life.held then
				local v = into < Life.STAY and Life.visitorAt(n) or nil
				if v ~= (here and here.v) then send(v) end
			end
			task.wait(2)
		end
	end)
	task.spawn(thoughts)
end
if RunService:IsStudio() then -- for tests: somebody turns up now, and stays
	function Life.dev(who)
		Life.held = who ~= nil
		for _, v in VISITORS do if v.who == who then send(v) return v end end
		send(nil)
	end
	Life.where, Life.motes = where, motes
end
return Life
