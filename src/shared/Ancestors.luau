--[[ THE ANCESTOR ARCHIVE: who is in it, what there is to find out about them, and the rules (server/Archive does the finding and paying, client/Archive
draws it). Everything they did comes from Doc Scratch's fairy tale (05953-05971), Mindfang's journal (05406-05419, 05642-05659) and what Aranea has to
say about them all (06902-06905); the words are this game's own. What isn't fit for this game is left out.

A profile keeps p.Anc[id] = { found, page, work = how much of the work is done, won = times, goal, heir, paid }, and p.Heirloom = the one it carries.
  found  each is discovered in a way of its own (server/Archive says how). Nobody is told what the hard ones are.
  page   something they wrote or left, on the floor named by `second`
  work   `n` of `stat` (the names Research.count uses), in sessions, once they are found
  won    their page was stepped into, and they were beaten in it
  goal   something to do inside that fight
  heir   beating them as the one who came after (`heirs`)
All of it gives the heirloom, which is a boon you start every session with. One at a time. ]]

local A = {}
A.PREFIX = "anc_"
A.STEPS = { { at = 50, grist = 250 }, { at = 100, grist = 750 } }
A.pieces = { { id = "found", name = "DISCOVERED", worth = 10 }, { id = "page", name = "WHAT THEY LEFT", worth = 15 }, { id = "work", name = "THE RESEARCH", worth = 15 },
	{ id = "won", name = "THEIR PAGE, CLOSED", worth = 30 }, { id = "goal", name = "HOW IT SHOULD HAVE GONE", worth = 20 }, { id = "heir", name = "IN THE FAMILY", worth = 10 } }
A.order = { "mindfang", "dualscar", "redglare", "darkleer", "highblood", "summoner", "condesce" }

A.size = { mindfang = { h = 9.2, w = 4.6 }, dualscar = { h = 10.4, w = 6 }, redglare = { h = 9.2, w = 4.6 }, darkleer = { h = 10.2, w = 5.6 }, highblood = { h = 16, w = 11 }, summoner = { h = 13, w = 11.5 }, condesce = { h = 12, w = 7 } } -- their bodies (client/Forebears), in studs: for cameras and plinths

A.list = {
	mindfang = { name = "Marquise Spinneret Mindfang", short = "MINDFANG", sign = "scorpio", color = "005682", glow = "2A9AE0", heirs = { "vriska", "aranea" }, floor = "vriskahive", second = "eridanhive",
		role = "PIRATE. KEPT A JOURNAL", title = "THE MARQUISE",
		rumor = "A pirate's journal has been handed down in Vriska's family. She keeps it lying about in her hive.",
		found = { "THE JOURNAL", "A black book with a blue sign burned into the cover. She commanded a fleet, she saw with seven pupils in one eye, and she owned a set of eight-sided dice that decided most of her battles for her. She wrote all of it down, mostly so that somebody would one day be jealous." },
		page = { "A PAGE ABOUT A RIVAL", "It was left on a rival's old wreck, where the rival would find it. She lists every ship of his she has taken, then every ship she plans to take, and signs it with a kiss. He seems to have kept it." },
		stat = "crits", n = 88, text = "Land 88 critical hits in sessions. She'd call it luck",
		last = "Her oracle told her how it would end: on the lance of somebody she loved. She thought it over, and went to meet him anyway. The last entry is quite cheerful.",
		foe = "Commander of the Alternian seas, for as long as her luck held.",
		goal = "Beat her without one of her dice hurting you", hint = "Every die shows its number. Keep out of the big ones, and look away when the eye opens.",
		heirloom = { name = "Fluorite Octet", text = "+8% critical chance. Critical hits deal 25% more.", mods = { crit = 0.08, critMult = 0.25 } } },
	dualscar = { name = "Orphaner Dualscar", short = "DUALSCAR", sign = "aquarius", color = "6A006A", glow = "C050E0", heirs = { "eridan", "cronus" }, floor = "eridanhive", second = "vriskahive",
		role = "PIRATE. HER GREATEST RIVAL", title = "THE ORPHANER",
		rumor = "Eridan's rifle came off a wreck, and it was somebody's before that. Shoot like its first owner did: three foes in a row on Eridan's floor, every one from far off.",
		found = { "A NAME ON A RIFLE", "Scratched into the stock, twice, by a careful hand. He hunted the great beasts of the sea to keep something much bigger fed, and he hunted Mindfang because he couldn't stop thinking about her." },
		page = { "A LETTER, NOT SENT", "It is addressed to the Empress. It gets more and more hopeful for a page and a half, and then it is crossed out. Mindfang had it in her desk. Nobody knows how, and he never did find out." },
		stat = "far", n = 60, text = "Beat 60 foes in sessions from a distance. He never went near them either",
		last = "He went to the Grand Highblood to tell on Mindfang, and tried to begin with a joke. It was not a good joke. That is the end of his story.",
		foe = "Terror of the seas. Unlucky in love, and in comedy.",
		goal = "Finish him from within arm's reach, where a rifle is no use", hint = "The line follows you, and then it stops. Move when it stops. Lightning marks the deck first.",
		heirloom = { name = "Ahab's Crosshairs", text = "+6% damage. Hits have a 10% chance to leap to another enemy.", mods = { dmg = 0.06, arc = 0.1 } } },
	redglare = { name = "Neophyte Redglare", short = "REDGLARE", sign = "libra", color = "008282", glow = "20D0D0", heirs = { "terezi", "latula" }, floor = "terezihive", second = "gamzeehive",
		role = "LEGISLACERATOR. RODE A DRAGON", title = "THE PROSECUTION",
		rumor = "Terezi still has the head off her cane. It's evidence. There is a court in the lobby that has never once had a real case.",
		found = { "EXHIBIT A", "The head of a cane, carved as a dragon. She rode a real one, white and as big as a ship. The two of them burned Mindfang's whole fleet in one night and brought its captain in alive." },
		page = { "NOTES FOR THE PROSECUTION", "Every charge is numbered, and there are a great many numbers. At the bottom she has written that a case like this one can't be lost. It is underlined. It is the last line in the book." },
		stat = "streak", n = 12, text = "Beat 12 foes with no more than four seconds between any two of them. Swift justice",
		last = "She had the evidence, the law and the dragon. Mindfang had the crowd, and could get inside its head. The court found for the crowd.",
		foe = "Law on this side, and a dragon on the other.",
		goal = "Win within 100 seconds. She believes in a speedy trial", hint = "The dragon's shadow comes first. There is always a gap between its passes, so find it.",
		heirloom = { name = "Dragon-Headed Cane", text = "+6% move speed. Abilities recharge 6% faster.", mods = { speed = 0.06, cdr = 0.06 } } },
	darkleer = { name = "The E%ecutor Darkleer", short = "DARKLEER", sign = "sagittarius", color = "000056", glow = "4A6AF0", heirs = { "equius", "horuss" }, floor = "equiushive", second = "nepetahive",
		role = "ARCHER. BANISHED FOR MISSING", title = "THE EXILE",
		rumor = "Mindfang's journal has a map in it. Four stones on Equius's floor, one sign on each, and the arrow is the one to open. The rest are not empty.",
		found = { "THE CRYPT WITH THE ARROW", "It holds a workbench, a very good set of tools, and nobody. He built Mindfang a new arm as strong as the one she lost, and he looked after the white oracle for her when she couldn't bear to." },
		page = { "A DRAWING ON A CAVE WALL", "Two figures, a long way apart, and an arrow that points at the ground. The other one kept her leggings and her life. He is meant to have had perfect aim." },
		stat = "taken", n = 1200, text = "Take 1200 damage in sessions, and carry on. He'd call that a start",
		last = "He was the best shot on the planet and was told to shoot somebody who had only ever written things down. He couldn't. They sent him away for it. He mopes, but he has never said that he was wrong.",
		foe = "He had one order left to carry out, and he couldn't.",
		goal = "When he can't loose the last arrow, lower your weapon too", hint = "Arrows come in straight lines, and the roof comes down where you're standing. At the end, watch what he does. Then do the same.",
		heirloom = { name = "The Last Arrow", text = "+20 max health. Take 5% less damage.", mods = { hp = 20, armor = 0.05 } } },
	highblood = { name = "The Grand Highblood", short = "THE GRAND HIGHBLOOD", sign = "capricorn", color = "2B0057", glow = "8A3AF0", heirs = { "gamzee", "kurloz" }, floor = "gamzeehive", second = "equiushive",
		role = "SUBJUGGLATOR. DIDN'T LAUGH", title = "A TOUGH AUDIENCE",
		rumor = "Somebody told him a joke once. Learn how that went, and then go and honk where the horns are. Honk eight times. See who laughs.",
		found = { "A LAUGH FROM UNDER THE HORNS", "It is much too low to be any horn in the pile. He ruled over everybody the Empress didn't want to deal with herself, from a hall he'd painted from floor to ceiling. Bring him bad news, or a bad joke, and he'd add you to the decorations." },
		page = { "A LIST OF JOKES", "Left with somebody who does what he is told. Every one is crossed out but the last, and beside the last it says: ask him again when he has stopped shaking." },
		stat = "low", n = 25, text = "Beat 25 foes in sessions with less than a third of your health left. Get used to being afraid",
		last = "The people he ruled weren't only afraid of what he would do. He could put the fear straight into their heads. It is quite a thing to find out that you have been brave the whole time.",
		foe = "Tell him a joke. Go on.",
		goal = "Don't be taken in by his voodoos once", hint = "When there are four of him, three are laughing. Stand by the one who isn't. The rings on the floor can be jumped.",
		heirloom = { name = "War Paint", text = "+12% damage, but 10 less max health.", mods = { dmg = 0.12, hp = -10 } } },
	summoner = { name = "The Summoner", short = "THE SUMMONER", sign = "taurus", color = "A15000", glow = "FF9A30", heirs = { "tavros", "rufioh" }, floor = "tavroshive", second = "terezihive",
		role = "LED THE REBELLION. HAD WINGS", title = "THE REBELLION",
		rumor = "The last pages of the journal are about him. Read all that Mindfang left, take a companion to Tavros's floor, and beat five foes there from the air. Everybody said that he couldn't fly, too.",
		found = { "A WING FROM THE STORM", "Thin as paper and longer than you are. Trolls don't have wings. He was born with a pair, grew up hiding, and one day came out with every beast on the planet behind him." },
		page = { "WANTED", "The Empire's own poster, kept in a prosecutor's files. They have drawn him with no wings, because nobody was allowed to say that he had any. Somebody has put them back in with a brown crayon." },
		stat = "air", n = 40, text = "Beat 40 foes in sessions while you're off the ground",
		last = "He got nearer to winning than anybody ever had. The Empress answered by sending every grown troll off the planet, for good. That's why there were only children there when the game came. She lost a world because of him.",
		foe = "Every beast on the planet came when he called.",
		goal = "Land the last blow while you're off the ground", hint = "The herd leaves gaps. When he goes up, look for his shadow.",
		heirloom = { name = "Borrowed Wings", text = "+10% move speed. Your next hit after a dodge is a critical.", mods = { speed = 0.1, afterimage = 1 } } },
	condesce = { name = "Her Imperious Condescension", short = "THE CONDESCE", sign = "pisces", color = "77003C", glow = "FF3E9A", heirs = { "feferi", "meenah" }, floor = "feferihive", second = "dreambubble",
		role = "EMPRESS. STILL AROUND", title = "NEXT IN LINE",
		rumor = "Close three of the others' pages, and beat her when she comes for you. Then clear Feferi's floor. She'll have noticed.",
		found = { "A CALL FROM HER SHIP", "The line is red, and so is everything on it. She was an heiress who beat an empress, and then nobody ever beat her. She has worn out planets. She would like to know who has been reading about her." },
		page = { "THE HELMSMAN'S LOG", "Her ship was the fastest there has ever been, because of who was wired into it. She kept him alive for a very long time with one touch of her hand. The log has a single line, over and over, and it is the date." },
		stat = "kills", n = 612, text = "Beat 612 foes in sessions. She has beaten more",
		last = "When the end came she was a long way off, looking for another world. She turned the ship round and it still took her too long. All of her people were gone, and she went to work for the one who had ended them.",
		foe = "She outlived everybody else in this archive.",
		goal = "Don't let the ship's beams touch you", hint = "Red and blue go round the bridge together. Jump them, or keep ahead of them.",
		heirloom = { name = "Borrowed Time", text = "+15 max health. Heal for 2% of the damage you deal.", mods = { hp = 15, lifesteal = 0.02 } } },
}

-- Their signs, as strokes { { x, y }... } inside a square from -1 to 1. UI and stone are both cut from these.
local function arc(cx, cy, rx, ry, from, to, n)
	local t = {}
	for i = 0, n do local a = math.rad(from + (to - from) * i / n) t[i + 1] = { cx + math.cos(a) * rx, cy + math.sin(a) * ry } end
	return t
end
A.signs = {
	scorpio = { { { -0.95, 0.5 }, { -0.8, 0.72 }, { -0.62, 0.5 }, { -0.62, -0.6 } }, { { -0.62, 0.5 }, { -0.42, 0.74 }, { -0.2, 0.5 }, { -0.2, -0.6 } },
		{ { -0.2, 0.5 }, { 0.02, 0.74 }, { 0.24, 0.5 }, { 0.24, -0.4 }, { 0.42, -0.68 }, { 0.7, -0.6 }, { 0.9, -0.2 } }, { { 0.64, -0.3 }, { 0.92, -0.14 }, { 1, -0.46 } } },
	aquarius = { { { -0.95, 0.1 }, { -0.55, 0.5 }, { -0.3, 0.12 }, { 0.12, 0.5 }, { 0.36, 0.12 }, { 0.78, 0.5 }, { 0.98, 0.2 } }, { { -0.95, -0.5 }, { -0.55, -0.1 }, { -0.3, -0.48 }, { 0.12, -0.1 }, { 0.36, -0.48 }, { 0.78, -0.1 }, { 0.98, -0.4 } } },
	libra = { { { -0.9, -0.6 }, { 0.9, -0.6 } }, { { -0.9, -0.1 }, { -0.3, -0.1 } }, arc(0, 0.25, 0.46, 0.46, 230, -50, 12), { { 0.3, -0.1 }, { 0.9, -0.1 } } },
	sagittarius = { { { -0.8, -0.8 }, { 0.78, 0.78 } }, { { 0.05, 0.8 }, { 0.8, 0.8 }, { 0.8, 0.05 } }, { { -0.62, 0.02 }, { 0.02, -0.62 } } },
	capricorn = { { { -0.9, 0.7 }, { -0.6, 0.55 }, { -0.35, -0.35 }, { -0.05, 0.5 }, { 0.2, 0.62 }, { 0.34, 0.3 }, { 0.34, -0.35 }, { 0.2, -0.75 }, { -0.1, -0.85 } }, arc(0.6, -0.22, 0.28, 0.28, 180, -180, 12) },
	taurus = { arc(0, -0.3, 0.52, 0.52, 0, 360, 16), arc(0, 0.86, 0.72, 0.64, 180, 360, 12) },
	pisces = { arc(-1.05, 0, 0.55, 0.9, 65, -65, 10), arc(1.05, 0, 0.55, 0.9, 115, 245, 10), { { -0.62, 0 }, { 0.62, 0 } } },
}

------------------------------------------------------------------ what a save knows
function A.of(track) -- "anc_mindfang" -> "mindfang", if there is one
	local id = type(track) == "string" and track:match("^" .. A.PREFIX .. "(.+)$")
	return id and A.list[id] and id or nil
end
function A.has(p, id, piece)
	local a = (p.Anc or {})[id]
	if not a then return false end
	if piece == "work" then return (a.work or 0) >= A.list[id].n elseif piece == "won" then return (a.won or 0) > 0 end
	return a[piece] == true
end
function A.percent(p, id)
	local n = 0
	for _, d in A.pieces do if A.has(p, id, d.id) then n += d.worth end end
	return n
end
function A.count(p, piece) -- how many of them have it (nil: finished)
	local n = 0
	for _, id in A.order do if piece and A.has(p, id, piece) or not piece and A.percent(p, id) >= 100 then n += 1 end end
	return n
end
function A.told(p, id) -- whether this save has reason to have heard the rumour: each leads on to the next
	if A.has(p, id, "found") or id == "mindfang" then return true end
	if id == "highblood" then return A.has(p, "dualscar", "won") end -- the joke
	if id == "summoner" then return A.has(p, "mindfang", "won") end -- the last pages
	if id == "condesce" then return A.count(p, "won") >= 3 end
	return A.has(p, "mindfang", "found") -- the journal has something to say about everybody else
end
function A.hint(p, id, piece, floors) -- floors: Content.floors
	local a = A.list[id]
	if piece == "found" then return a.rumor
	elseif not A.has(p, id, "found") then return "?"
	elseif piece == "page" then return "Somebody else has it now. Look for a thread of light at " .. floors[a.second].name .. "."
	elseif piece == "work" then return string.format("%s (%d/%d).", a.text, math.floor((p.Anc[id].work or 0)), a.n)
	elseif piece == "won" then return "Their page in the archive is open. Step into it. " .. a.hint
	elseif piece == "goal" then return a.goal .. "."
	else return "Win as " .. (a.heirNames or "one of their own") .. "." end
end
function A.known(p, id, piece)
	local a = A.list[id]
	if piece == "found" then return a.found[1] .. ". " .. a.found[2]
	elseif piece == "page" then return a.page[1] .. ". " .. a.page[2]
	elseif piece == "work" then return a.text .. ". Done."
	elseif piece == "won" then return a.last
	elseif piece == "goal" then return a.goal .. ". Done."
	else return "Somebody who shares their sign has settled it." end
end
do -- "Vriska or Aranea"
	local Characters = require(script.Parent.Characters)
	for _, a in A.list do
		local n = {}
		for i, id in a.heirs do n[i] = Characters.list[id].name:match("^%S+") end
		a.heirNames = table.concat(n, " or ")
	end
end

return A
