--[[ Unprompted Pesterchum chatter. Characters talk on their own when something happens to them, in their canon typing quirk:
a big hit, low health (calling a nearby teammate by name if there is one), a kill streak, a boss arriving, and quiet moments
in the lobby where they talk to their companion and it answers. Nothing here comes from the player; clients only draw it
(client/Pester). Lines are written with the quirk already applied. {ally} = a nearby teammate's character, {pet} = companion.
Guardians and Beforus trolls have no chumhandle, so the popup uses their names. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Companions = require(Shared.Companions)
local Combat = require(script.Parent.Combat)

local L = {
	john = { hit = { "ow!! jeez!", "hey, quit it!" }, low = "uh oh. this is going really badly.", help = "{ally} help me out over here!!",
		streak = { "WINDY THING, YEAH!", "haha, take that!" }, boss = "oh man, that's a big guy. ok. we can do this!", pet = "hey {pet}, you hanging in there?" },
	rose = { hit = "That was rude.", low = "I would like to file a complaint about my current health.", help = "{ally}, I could use some assistance. Soon, ideally.",
		streak = "How very cathartic.", boss = "Ah. The obligatory final antagonist. Let's be thorough.", pet = "{pet}, I'd love to hear your thoughts on all this." },
	dave = { hit = { "ok ow", "cool cool cool getting hit is cool" }, low = "health bar looking real minimalist right now", help = "{ally} yo a little help would be ironic and also actually needed",
		streak = "slicked it", boss = "big dude incoming. this is fine. i am the definition of chill", pet = "{pet} you seeing this or what" },
	jade = { hit = { "ow ow ow!!", "hey!! >:(" }, low = "im not doing so great!!", help = "{ally}!!! help me please!!",
		streak = { "yay!!! :D", "bang bang!!" }, boss = "woah thats a huge one!! ok lets go!!", pet = "{pet}!! whos a good companion!! :D" },
	jane = { hit = "Hoo! That smarts!", low = "Oh dear, this is really quite dire.", help = "{ally}, a spot of help would be most appreciated!",
		streak = "Case closed! Hoo hoo!", boss = "Now that is one criminal I intend to apprehend.", pet = "{pet}, would you care for some cake later?" },
	roxy = { hit = "ow wtf", low = "lol im kinda dyin here", help = "{ally} plz help ur girl out!!!",
		streak = "hella yes!! ;)", boss = "omg that thing is ginormus", pet = "{pet} ur doin amazin sweetie" },
	dirk = { hit = "Noted.", low = "Health is low. Recalculating.", help = "{ally}. Assistance. Now would be optimal.",
		streak = "Clean.", boss = "There it is. Let's be efficient about this.", pet = "{pet}. Status report." },
	jake = { hit = "Golly, that stung!", low = "By jove, I'm in a spot of bother here!", help = "{ally}! A hand, old chum!",
		streak = "Jolly good shot if I do say so myself!", boss = "Now THAT is a proper adventure!", pet = "Tally ho, {pet}!" },
	aradia = { hit = "0w", low = "i think i might die again", help = "{ally} c0uld y0u help me 0ut here", streak = "ribbit", boss = "0h this l00ks fun", pet = "{pet} isnt this exciting" },
	vriska = { hit = "Ugh, 8ack off!", low = "This is not going according to plan. Yet. ::::(", help = "{ally}, get over here and help me 8efore I get upset!",
		streak = "Too easy. ::::)", boss = "Finally, something worth my time.", pet = "{pet}, try to keep up." },
	karkat = { hit = "OW. OW. YOU GRUBSUCKING SHAMEGLOBE.", low = "THIS IS THE WORST THING THAT HAS EVER HAPPENED, AND I'VE SEEN A LOT.", help = "{ally} GET OVER HERE AND HELP ME YOU INCOMPETENT WASTE OF A CHUMHANDLE.",
		streak = "THERE. WAS THAT SO HARD.", boss = "OH GOOD. A GIANT THING THAT WANTS US DEAD. MY FAVOURITE.", pet = "{pet}, STOP STARING AT ME." },
	kanaya = { hit = "That Was Uncalled For", low = "I Seem To Be In Some Trouble", help = "{ally} I Would Appreciate Your Help Right Now",
		streak = "That Went Rather Well", boss = "Well That Is Certainly Large", pet = "{pet} Do Try To Stay Close" },
	terezi = { hit = "H3Y! RUD3!", low = "1 SM3LL MY OWN DOOM >:[", help = "{ally} G3T OV3R H3R3 4ND H3LP M3!",
		streak = "JUST1C3 S3RV3D >:]", boss = "TH4T TH1NG SM3LLS GU1LTY", pet = "{pet} YOU SM3LL L1K3 4 GOOD COMP4N1ON" },
	sollux = { hit = "ow. 2eriou2ly.", low = "ii'm kiind of 2crewed here", help = "{ally} help me out over here, ii'm not kiddiing",
		streak = "2wee, that'2 how you do iit", boss = "oh great, a biig one. ju2t perfect", pet = "{pet}, you're not completely u2ele22" },
	nepeta = { hit = ":33 < ow!", low = ":33 < im not feline so good!", help = ":33 < {ally} help me out!!",
		streak = ":33 < pounce pounce!", boss = ":33 < *ac sizes up the big scary beast*", pet = ":33 < {pet} is the purrfect companion!" },
	equius = { hit = "D --> Unacceptable", low = "D --> I am perspiring profusely", help = "D --> {ally}, I require assistance",
		streak = "D --> STRONG", boss = "D --> A worthy foe at last", pet = "D --> {pet}, maintain your posture" },
	gamzee = { hit = "WhOa, OuCh", low = "ThInGs ArE gEtTiNg KiNdA dArK", help = "{ally}, HeLp A bRoThEr OuT", streak = "HoNk :o)", boss = "WhOa, ThAt Is SoMe MiRaClE sIzE", pet = "HeY {pet}, yOu ArE a MiRaClE" },
	tavros = { hit = "uH, oW,", low = "i, uHHH, dON'T FEEL SO GOOD,", help = "{ally}, cOULD YOU, uH, hELP,", streak = "oH, i DID IT,", boss = "tHAT IS, uHHH, vERY BIG,", pet = "{pet}, yOU'RE DOING GREAT," },
	eridan = { hit = "wwhat the hell", low = "this is all goin wwrong", help = "{ally} help me out here wwill you", streak = "that wwas easy", boss = "fine. lets take this thing dowwn", pet = "{pet} try to keep up wwould you" },
	feferi = { hit = "O)(! Ow!", low = "I'm not doing so glubbing well!", help = "{ally}! Pleas-E )(elp me!", streak = "38D S)(ORE T)(ING!", boss = "W)(OA, t)(at is a big fis)(!", pet = "{pet}, you are SO cute! 38)" },
	damara = { hit = "itai.", low = "...", help = "{ally}. tasukete.", streak = "ha.", boss = "ooki.", pet = "..." },
	rufioh = { hit = "ow, man", low = "uh, this isn't great", help = "uh, {ally}? little help?", streak = "hey, nice", boss = "woah, ok, that's a lot", pet = "{pet}, you're doing awesome" },
	mituna = { hit = "4UGH!!", low = "7H1S 1S 4 V3RY B4D 7H1NG", help = "{ally} H3LP M3 0U7!!", streak = "SH3LLS H3LL Y3S", boss = "B1G 0N3!!", pet = "{pet} 1S MY B3S7 FR13ND" },
	kankri = { hit = "Excuse me, that was extremely tactless.", low = "I'd like t9 raise s9me c9ncerns a69ut my current state.", help = "{ally}, I'd appreciate it if y9u c9uld help me.",
		streak = "That is n9t s9mething I enj9yed d9ing.", boss = "Trigger warning: an en9rm9us creature.", pet = "{pet}, h9w are y9u feeling a69ut all this?" },
	meulin = { hit = ":33 < OW!!", low = ":33 < THIS IS NOT GOOD!!", help = ":33 < {ally}!! HELP!!", streak = ":33 < YAY!!", boss = ":33 < OMG LOOK AT THAT!!", pet = ":33 < {pet} IS SO CUTE!!" },
	porrim = { hit = "+hat stung.", low = "+his is no+ going well.", help = "{ally}, a li++le help, please.", streak = "Tha+'s +he spiri+.", boss = "Le+'s show i+ how i+'s done.", pet = "{pet}, s+ay close, dear." },
	latula = { hit = "0w, not r4d", low = "th1s 1s t0t4lly b0gus", help = "{ally} h3lp m3 0ut d00d", streak = "r4d!!", boss = "wh04, b1g b0ss t1m3", pet = "{pet} y0ur3 s0 r4d" },
	aranea = { hit = "Oh my, that hurt.", low = "This is 8ecoming rather concerning.", help = "{ally}, I could use your help!", streak = "Splendid!", boss = "Fascinating. Let me tell you a8out this creature...", pet = "{pet}, did you know..." },
	kurloz = { hit = "*silent wince*", low = "*motions urgently*", help = "*points at {ally}*", streak = "*silent applause*", boss = "*stares*", pet = "*pats {pet}*" },
	horuss = { hit = "8=D < Ouch", low = "8=D < I am not well", help = "8=D < {ally}, assistance please", streak = "8=D < Splendid", boss = "8=D < What a magnificent beast", pet = "8=D < {pet}, you are a noble steed" },
	cronus = { hit = "wvhat the hell", low = "this is goin bad", help = "{ally}, help me out, chief", streak = "wvas that cool or wvhat", boss = "big guy. no problem.", pet = "hey {pet}, wvanna see somethin cool" },
	meenah = { hit = "-Excuse me?!", low = "this is not shore good", help = "{ally} get over )(ere!", streak = "reel-y n)(ice", boss = "bring it on, you big fis)(", pet = "{pet} you better be keepin up" },
	bro = { hit = "...", low = "...", help = "*nods at {ally}*", streak = "*flashsteps*", boss = "*adjusts shades*", pet = "*fistbumps {pet}*" },
	mom = { hit = "Ow! Honestly.", low = "Sweetie, Mother is in trouble.", help = "{ally}, darling, a hand?", streak = "Marvelous!", boss = "Oh, how dreadful. Let's.", pet = "Isn't {pet} just precious?" },
	grandpa = { hit = "Blast!", low = "I'm not as spry as I used to be!", help = "{ally}! Some assistance!", streak = "Ha! Splendid!", boss = "A worthy quarry at last!", pet = "Steady on, {pet}." },
	dad = { hit = "*adjusts fedora*", low = "*straightens tie*", help = "*looks to {ally}*", streak = "*nods approvingly*", boss = "*takes a puff of his pipe*", pet = "*pats {pet} on the head*" },
}
for id in Characters.list do assert(L[id], "Pester lines missing for " .. id) end -- every playable character can talk

local Pester = {}
local nextLine = setmetatable({}, { __mode = "k" }) -- player -> os.clock() when they may speak again
local said = setmetatable({}, { __mode = "k" }) -- the last line each player's character said, and when
local kills = setmetatable({}, { __mode = "k" }) -- player -> { t = first kill of the streak, n }

local function pick(v) return type(v) == "table" and v[math.random(#v)] or v end

local function charOf(pl)
	local id = pl.Character and pl.Character:GetAttribute("CharId")
	return id, id and Characters.list[id]
end

local function nearestMate(pl) -- the closest other player within shouting distance, with a character
	local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local best, bestD = nil, 120
	for _, o in Players:GetPlayers() do
		local r = o ~= pl and o.Character and o.Character:FindFirstChild("HumanoidRootPart")
		local d = r and (r.Position - root.Position).Magnitude
		if d and d < bestD then best, bestD = o, d end
	end
	return best
end

-- match the speaker's casing: KARKAT shouts names, john types them lowercase
local function fill(text, key, name)
	if not text:find(key, 1, true) then return text end
	local rest = text:gsub(key, "")
	if not rest:find("%l") then name = name:upper() elseif not rest:find("%u") then name = name:lower() end
	return (text:gsub(key, name))
end

local function send(pl, lines)
	Combat.fx("pester", { player = pl, lines = lines })
end

function Pester.say(pl, kind, force)
	local now = os.clock()
	if not force and (nextLine[pl] or 0) > now then return end
	local id, c = charOf(pl)
	local set = id and L[id]
	if not set then return end
	local key, mate = kind, nil
	if kind == "low" then
		mate = nearestMate(pl)
		if mate then key = "help" end
	end
	local text = pick(set[key])
	if not text then return end
	if mate then
		local _, mc = charOf(mate)
		text = fill(text, "{ally}", mc and mc.name:match("^%S+") or mate.DisplayName)
	end
	local old = said[pl]
	if not force and old and old.text == text and now - old.t < 60 then return end -- the same words again so soon read as a fault
	said[pl] = { text = text, t = now }
	nextLine[pl] = now + 9
	send(pl, { { handle = c.handle, initials = c.initials, color = c.color, text = text } })
end

function Pester.kill(pl)
	local now = os.clock()
	local k = kills[pl]
	if not k or now - k.t > 6 then k = { t = now, n = 0 } kills[pl] = k end
	k.n += 1
	if k.n == 3 then Pester.say(pl, "streak") end
end

function Pester.petChat(pl) -- the character says something to their companion and it answers
	local id, c = charOf(pl)
	local comp = string.split(pl:GetAttribute("Companions") or "", ",")[1]
	local def = Companions.list[comp]
	if not (id and def) then return end
	nextLine[pl] = os.clock() + 9
	send(pl, {
		{ handle = c.handle, initials = c.initials, color = c.color, text = fill(L[id].pet, "{pet}", def.name) },
		{ handle = def.name, initials = def.name:sub(1, 2):upper(), color = def.glow or def.color, text = pick(def.lines), delay = 1.6 },
	})
end

-- big hits and low health come from Combat; it calls this after the damage lands
Combat.onHurt = function(pl, amount, hum)
	if hum.Health <= 0 then return end
	if hum.Health < hum.MaxHealth * 0.3 then Pester.say(pl, "low")
	elseif amount >= hum.MaxHealth * 0.18 then Pester.say(pl, "hit") end
end

task.spawn(function() -- quiet moments: now and then someone talks to their companion
	while true do
		task.wait(20)
		local t = workspace:GetServerTimeNow()
		for _, pl in Players:GetPlayers() do
			local calm = t - (pl:GetAttribute("CombatT") or 0) > 20 and t - (pl:GetAttribute("HitT") or 0) > 20
			if calm and pl:GetAttribute("Companions") and math.random() < 0.3 then Pester.petChat(pl) end
		end
	end
end)

return Pester
