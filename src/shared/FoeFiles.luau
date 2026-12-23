--[[ Files on everybody who isn't playable: the underlings, Derse, the Midnight Crew, the Felt and the Striders' company. They sit beside the
characters' files (shared/Research) in the same window, and are finished differently: by meeting them, beating them well, and for the Crew and
Snowman by what you did in their story. Who was met and beaten is read from what the profile already keeps (shared/Exhibits), so nothing starts
over; only `clean`, `feat` and the milestones paid are new (p.Foes[id]). Following a file (p.Track = "foe_" .. id) brings that visitor to you.

as: the characters who can do the feat. stat: how it has to be done instead (judged in server/Research): air, low, close (12 studs), far (38),
fast (seconds since it turned up). lose: the most health you may lose while it is there, for the clean win. ]]

local Shared = script.Parent
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Exhibits = require(Shared.Exhibits)

local F = {}
F.CLOSE, F.FAR = 12, 38
F.STEPS = { { at = 50, grist = 150 }, { at = 100, grist = 400 } }

F.files = {
	imp = { title = "PEST CONTROL", stat = "air", text = "Beat one while you're off the ground",
		page = "Every one of them is wearing something from the kernelsprite, because whatever goes in there comes out again in all of them. Somebody put a harlequin in. Somebody always does." },
	ogre = { title = "GRIST PINATA", stat = "low", text = "Beat one with less than a third of your health left",
		page = "John's friends worried about him when the first ones turned up. Then he learned to swing something heavy, and after that it rained grist." },
	basilisk = { title = "WALKED RIGHT UP TO IT", stat = "close", text = "Beat one from within arm's reach",
		page = "It spits because it can't stand company. Up close it has no idea what to do with you, and looks quite hurt about it." },
	lich = { title = "THERE BEFORE IT WAS", stat = "fast", n = 15, text = "Beat one within 15 seconds of it turning up",
		page = "It vanishes the moment you reach it, and it is always rather pleased with itself. The trick is to be standing where it means to go." },
	blackking = { title = "KINGSLAYER", lose = 80, as = "trolls", text = "Beat him as one of Alternia's trolls",
		page = "Twelve trolls once fought him with twelve prototypings on his back. They won, only just, moments before the biggest meteors came down." },
	jacknoir = { title = "PAPERWORK COMPLETE", lose = 50, as = { "john", "dave" }, text = "Beat him as John or Dave. They have their reasons",
		page = "He ran the dullest office in the Kingdom, wore a silly hat because the Queen said so, and kept a knife in the desk. Everything he did afterwards was, in a way, about the hat." },
	spades = { title = "MADE MEN", crew = true, lose = 40, stat = "low", text = "Beat him with less than a third of your health left. He'd respect that",
		page = "He built a city out of nothing in a desert, with three friends and a great many knives. He would like it known that he did not enjoy any of it." },
	diamonds = { title = "WELL DRESSED", crew = true, lose = 40, stat = "fast", n = 45, text = "Beat him within 45 seconds. He hates to be kept waiting",
		page = "The only one of the four who follows a plan to the end of it. He once walked through a massacre and came out of the other side with his cuffs clean." },
	hearts = { title = "HOPELESS ROMANTIC", crew = true, lose = 40, as = { "nepeta", "meulin" }, text = "Beat him as Nepeta or Meulin. He'll want to compare notes",
		page = "He keeps a calendar on the wall of the hideout and marks up who belongs with whom. You did not see the calendar. Nobody has seen the calendar." },
	clubs = { title = "KEPT A SAFE DISTANCE", crew = true, lose = 40, stat = "far", text = "Beat him from a distance. He's full of explosives",
		page = "He is the only one of them who gets away with being kind. If there is something small and lost in the middle of a heist, he has already picked it up." },
	condesce = { title = "OUT OF HER DEPTH", lose = 60, as = { "feferi", "meenah" }, text = "Beat her as Feferi or Meenah. It's a family matter",
		page = "Every heiress before Feferi was a challenge to her, and she answered all of them. Long before that she was a girl on another world who ran away from the throne." },
	bro = { title = "LEFT THE ROOF STANDING", lose = 40, as = { "dave" }, text = "Beat him as Dave. It's what the roof is for",
		page = "He never once told the boy he was proud of him. He did leave him the good sword, in the end, stuck through something it had taken both of them to stop." },
	squarewave = { title = "DROPPED THE MIC", lose = 30, stat = "fast", n = 40, text = "Beat him within 40 seconds. He goes to pieces easily",
		page = "Dirk builds him, beats him, and builds him again. He has never won. He has also never once turned down a rematch, and that is worth writing down." },
	sawtooth = { title = "THE LAST WORD", lose = 40, as = { "dirk" }, text = "Beat him as Dirk, who never has",
		page = "Dirk set out to build a rapper that nobody could beat, and then lost to him every time. He says it doesn't bother him. He has said so quite often." },
	lilcal = { title = "DIDN'T BLINK", lose = 30, stat = "close", text = "Beat him from within arm's reach. Look at him",
		page = "Dave used to wish he wouldn't look at him like that. He is still looking. This page was blank yesterday." },
	itchy = { title = "FASTER THAN FAST", stat = "air", text = "Beat him while you're off the ground. He never is",
		page = "He always cheats. Asked about it, he was already gone, and so was the pen this was being written with." },
	doze = { title = "BEFORE HE NOTICED", stat = "fast", n = 45, text = "Beat him within 45 seconds. He won't have noticed",
		page = "The Crew captured him more than once and asked him everything they could think of. They think he was about to answer. It is hard to be sure." },
	trace = { title = "LEFT NO FOOTPRINTS", stat = "far", text = "Beat him from a distance, well off your own trail",
		page = "He has been inside the Crew's secret hideout more times than they can count. It is only secret from people who can't see where you have walked." },
	clover = { title = "LUCKIER THAN HIM", as = { "vriska" }, text = "Beat him as Vriska. Only one of them can have all the luck",
		page = "Threaten him, and the thing you threaten him with will jam. Ask him nicely, though, and he'll help. Hardly anybody has thought of asking." },
	fin = { title = "CHANGED THE FUTURE", stat = "close", text = "Beat him from within arm's reach. He'll have seen it coming",
		page = "He is always one step ahead of the Crew, and he gets to all the best heists first. He saw you read this, a little while ago." },
	die = { title = "PUT THE PIN BACK", stat = "fast", n = 60, text = "Beat him within 60 seconds, before he runs out of pins",
		page = "Each pin sends him to a world where the one it stands for is dead. He keeps one back for a special occasion, and he keeps asking for his doll." },
	crowbar = { title = "GOT PAST THE GUARD", stat = "close", text = "Beat him from within arm's reach, past his guard",
		page = "The Felt would be fifteen people running in circles without him. His own crowbar breaks the sort of thing that can't be broken, which is why somebody always wants it." },
	snowman = { title = "KEPT THE UNIVERSE", story = true,
		page = "She ruled a kingdom once, and had a certain Archagent wear a hat. Shoot her and everything there is goes with her, so nobody ever has. She enjoys that more than she lets on." },
	stitch = { title = "SEAMS FINE", stat = "close", text = "Beat him from within arm's reach, across his own table",
		page = "He has an effigy of each of them in his shop, and mends the friend by mending the doll. He has never complained about the hours. He complains about everything else." },
	sawbuck = { title = "HERE AND NOW", stat = "far", text = "Beat him from a distance. It's safer in the present",
		page = "Wound him and everyone close by lands somewhere else in time. It hurts him every time it happens, and nobody has ever apologised." },
	matchsticks = { title = "FIREPROOF", stat = "air", text = "Beat him while you're off the ground, out of the fire",
		page = "Any fire is a door to him. The Crew thought they had seen the last of him, and then somebody lit something." },
	eggs = { title = "BEAT THE CLOCK", stat = "fast", n = 60, text = "Beat him within 60 seconds of him turning up",
		page = "He sets the timer to go and help himself, and arrives, and that one sets the timer too. After ten minutes nobody can find a chair." },
	biscuits = { title = "MIND THE OVEN", from = "eggs", stat = "far", text = "Beat him from a distance. Stand clear of the door",
		page = "He thinks his oven is a time machine. What he does is wait in it. He has reached the future every time, so there is no arguing with him." },
	quarters = { title = "STOOD THEIR GROUND", stat = "low", text = "Beat him with less than a third of your health left",
		page = "He doesn't do anything strange with time. In that house, it makes him the strange one." },
	cans = { title = "BACK FROM NEXT WEEK", as = { "dave", "aradia" }, text = "Beat him as Dave or Aradia. They know the way back from next week",
		page = "He came through a wall to be here. He has punched people clean off this page of the calendar, and some of them are due back on Thursday." },
}

local TROLLS = {}
for _, id in Characters.order do local c = Characters.list[id] if c.troll and not c.group then table.insert(TROLLS, id) end end

local MANY = { imp = 25, ogre = 10, basilisk = 10, lich = 10 } -- how often is often: three times for anybody with a name
local USUAL = { { id = "met", name = "MET", worth = 10 }, { id = "beaten", name = "BEATEN", worth = 25 }, { id = "often", name = "OLD ENEMIES", worth = 20 },
	{ id = "clean", name = "HARDLY A SCRATCH", worth = 25 }, { id = "feat", name = "THE RIGHT WAY TO DO IT", worth = 20 } }
local CREW = { { id = "met", name = "MET", worth = 10 }, { id = "card", name = "THEIR CARD", worth = 20 }, { id = "beaten", name = "BEATEN", worth = 20 },
	{ id = "job", name = "A JOB FOR THE CREW", worth = 15 }, { id = "clean", name = "HARDLY A SCRATCH", worth = 20 }, { id = "feat", name = "THE RIGHT WAY TO DO IT", worth = 15 } }
local STORY = { { id = "met", name = "MET", worth = 30 }, { id = "memory", name = "A ROOM THAT SHOULD NOT BE HERE", worth = 30 }, { id = "beaten", name = "SETTLED", worth = 40 } }

F.order = {}
for _, x in Exhibits.foes do table.insert(F.order, x.id) end
function F.pieces(id) local f = F.files[id] return f.crew and CREW or f.story and STORY or USUAL end
function F.name(id) local d = Content.enemies[id] return d.title or d.name end
function F.note(id) return Exhibits.byId[id].note end
function F.many(id) return MANY[id] or 3 end
function F.lose(id) return F.files[id].lose or (MANY[id] and 0 or 30) end
function F.can(id, as) -- whether this character can do the feat
	local who = F.files[id].as
	return who == nil or table.find(who == "trolls" and TROLLS or who, as) ~= nil
end

-- Who can be sent for by following their file: the invaders (Content.invasions), and Bro, who answers a guardian strife.
local visits = {}
for _, inv in Content.invasions do
	visits[inv.enemy] = inv
	if inv.with then visits[inv.with] = inv end
end
function F.visit(id) return visits[id] end
function F.canFollow(id) return visits[id] ~= nil or id == "bro" end
local WHO = { bro = "him", imp = "one", ogre = "one", basilisk = "one", lich = "one", condesce = "her", snowman = "her" }
local function him(id) return WHO[id] or "him" end
function F.need(id, piece) -- the two that take some doing, in words
	if piece == "feat" then return F.files[id].text end
	local n = F.lose(id)
	return n == 0 and "Beat " .. him(id) .. " without being hurt from the moment it turned up" or string.format("Beat %s losing no more than %d health", him(id), n)
end
local HINT = { snowman = "Slick has a job going, once you've brought him all four cards.", blackking = "He's at the end of nearly every session." }
function F.hint(p, id, piece) -- what to do about a piece that is missing
	if piece == "met" then
		local v = visits[id]
		if HINT[id] then return HINT[id] end
		if not F.canFollow(id) then return "They turn up on most floors." end
		local first = v and v.need and "Finish a session, then follow" or "Follow"
		return first .. " this file, and " .. (id == "condesce" and "she'll" or "he'll") .. " be in your next session."
	elseif piece == "beaten" then return id == "snowman" and "Finish her game, one way or the other." or "Beat " .. him(id) .. "."
	elseif piece == "often" then return string.format("Beat %s %d times (%d/%d).", MANY[id] and "them" or him(id), F.many(id), math.min(Exhibits.wins(p, id), F.many(id)), F.many(id))
	elseif piece == "card" then return "Somebody hid it. Not in a session."
	elseif piece == "job" then return "See Slick's job through to the end."
	elseif piece == "memory" then return "There is a green one in the Dream Bubbles." end
	return F.need(id, piece) .. "."
end
local DONE = { met = "You've met.", job = "You did what they asked. More or less.", card = "It's in your deck.", memory = "You remember it now." }
function F.known(p, id, piece) -- what it says once it is there
	if piece == "beaten" then return F.note(id) elseif piece == "often" then return "Beaten " .. Exhibits.wins(p, id) .. " times." end
	return DONE[piece] or F.need(id, piece) .. ". Done."
end

function F.has(p, id, piece)
	local crew = p.Crew or {}
	if piece == "met" then return Exhibits.foe(p, id) >= 1
	elseif piece == "beaten" then return Exhibits.foe(p, id) == 2
	elseif piece == "often" then return Exhibits.wins(p, id) >= F.many(id)
	elseif piece == "card" then return crew.cards ~= nil and crew.cards[id] == true
	elseif piece == "job" then return crew.outcome ~= nil
	elseif piece == "memory" then return p.Memories ~= nil and p.Memories.felt == true end
	local got = p.Foes and p.Foes[id]
	return got ~= nil and got[piece] == true
end
function F.percent(p, id)
	local n = 0
	for _, d in F.pieces(id) do if F.has(p, id, d.id) then n += d.worth end end
	return n
end
function F.complete(p) local n = 0 for _, id in F.order do if F.percent(p, id) >= 100 then n += 1 end end return n end

F.PREFIX = "foe_" -- in p.Track and p.Title, where a character and a foe can share an id
function F.of(key) -- the foe a Track or a Title is about, if it is one
	local id = type(key) == "string" and key:match("^foe_(%a+)$")
	return id and F.files[id] and id or nil
end

do -- self-check: everybody in the hall has a whole file, and nothing asks for somebody who isn't there
	local n = 0
	for _, id in F.order do
		local f, sum = F.files[id], 0
		assert(f and f.title and f.page and Content.enemies[id], "no file on " .. id)
		for _, d in F.pieces(id) do sum += d.worth end
		assert(sum == 100, id .. "'s pieces add up to " .. sum)
		assert(f.story or (f.text and (f.stat or f.as) and (f.stat ~= "fast" or f.n)), id .. " has no feat")
		if type(f.as) == "table" then for _, as in f.as do assert(Characters.list[as], "a feat for nobody: " .. as) end end
		assert(F.percent({}, id) == 0, "an empty save knows " .. id)
		n += 1
	end
	for _ in F.files do n -= 1 end
	assert(n == 0 and #TROLLS == 12, "a file on nobody in the hall")
end

return F
