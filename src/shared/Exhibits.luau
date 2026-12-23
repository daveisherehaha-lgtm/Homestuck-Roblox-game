--[[ What stands in the Trophy Hall (server/Gallery builds the hall, client/Gallery fills it from the player's own save):
every enemy with a sculpted body, the documents scattered round the game, the sprites and consorts, and the playable cast.
Nothing here is saved: whether something is on show is read from what the profile already keeps (Discoveries, Lore,
Memories, Crew, Comps, Owned), so nobody loses or repeats anything.
Positions are studs from Content.GALLERY; look is the way an exhibit faces; h and w are the size of its dust sheet. ]]

local Shared = script.Parent
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Companions = require(Shared.Companions)
local Progress = require(Shared.Progress)
local Research = require(Shared.Research)
local Bonds = require(Shared.Bonds)

local X = {}
local V = Vector3.new
local N, S, E, W = V(0, 0, -1), V(0, 0, 1), V(1, 0, 0), V(-1, 0, 0)

-- The rooms, for the server's walls and for knowing which one you are in: centre, width (X), depth (Z), height.
X.rooms = {
	main = { at = V(0, 0, 0), w = 96, d = 96, h = 34 },
	derse = { at = V(-88, 0, 0), w = 76, d = 76, h = 30 },
	felt = { at = V(96, 0, 0), w = 92, d = 92, h = 28 },
	cast = { at = V(0, 0, 76), w = 120, d = 52, h = 24 },
	striders = { at = V(-37, 0, -72), w = 46, d = 44, h = 24 },
	reading = { at = V(37, 0, -72), w = 46, d = 44, h = 20 },
	secret = { at = V(0, 0, -66), w = 24, d = 32, h = 20 },
}
function X.roomAt(p) -- p: studs from the hall's middle
	for id, r in X.rooms do
		if math.abs(p.X - r.at.X) <= r.w / 2 + 1 and math.abs(p.Z - r.at.Z) <= r.d / 2 + 1 then return id end
	end
	return nil
end

------------------------------------------------------------------ enemies
-- note: a line about who they are and one about how to beat them. from: the id their record is kept under, if not their own.
X.foes = {
	{ id = "imp", room = "main", at = V(-25, 0, 25), look = V(1, 0, 1), d = 8, h = 6, w = 4.4,
		note = "The first thing the game sends after you, and the smallest. They wear bits of whatever went into the kernelsprite, which is why this one is dressed as a jester. One is easy. Never let it be ten." },
	{ id = "ogre", room = "main", at = V(25, 0, 25), look = V(-1, 0, 1), d = 13, h = 13, w = 10,
		note = "Slow, heavy and full of grist. Both fists go up for a whole second before they come down. That second is yours." },
	{ id = "basilisk", room = "main", at = V(-25, 0, -25), look = V(1, 0, 1), d = 13, h = 6, w = 8,
		note = "It would rather spit at you from across the floor than come over. Go to it." },
	{ id = "lich", room = "main", at = V(25, 0, -25), look = V(-1, 0, 1), d = 9, h = 9.5, w = 5,
		note = "Fights from a distance and vanishes when you get close. Watch where it comes back, and be there." },
	-- Derse
	{ id = "blackking", room = "derse", at = V(-114, 0, 0), look = E, d = 20, h = 17, w = 13,
		note = "He fights a war on the Battlefield that he was always going to win. He carries everything the players ever prototyped. When the red circles show, a meteor is on its way to them." },
	{ id = "jacknoir", room = "derse", at = V(-86, 0, -26), look = S, d = 13, h = 11, w = 6,
		note = "The Archagent of Derse, who hated the paperwork and hated the hat even more. He is never where you last saw him for more than a few seconds." },
	{ id = "spades", room = "derse", at = V(-104, 0, 28), look = N, d = 8, h = 10, w = 5,
		note = "Leader of the Midnight Crew: what the Archagent became after the trolls' session exiled him. He steps out of the dark right beside you. Hit him when he does." },
	{ id = "diamonds", room = "derse", at = V(-92, 0, 28), look = N, d = 8, h = 10.4, w = 4.6,
		note = "The Crew's second, and the only one with taste. Fast, cold and tidy. He crosses the floor quicker than any of the others." },
	{ id = "hearts", room = "derse", at = V(-80, 0, 28), look = N, d = 9, h = 12, w = 6.4,
		note = "The Crew's muscle, and a reader of romances, which you did not hear from us. The axe takes its time. Everyone near it regrets waiting." },
	{ id = "clubs", room = "derse", at = V(-68, 0, 28), look = N, d = 8, h = 5.4, w = 5,
		note = "The Crew's littlest, and the one in charge of explosives, which was nobody's best idea. He is quick, but there isn't much of him." },
	{ id = "condesce", room = "derse", at = V(-105, 0, -26), look = S, d = 12, h = 12.5, w = 8.4,
		note = "Empress of Alternia, and later of somebody else's Earth. She lifts the ground up and throws it at where you are. Be somewhere else, four times." },
	-- the Striders
	{ id = "bro", room = "striders", at = V(-31, 0, -86), look = S, d = 9, h = 8.2, w = 4.4,
		note = "Dave's guardian. The strifes on the roof were the only lessons he gave. He is always a step to one side of where you swung." },
	{ id = "squarewave", room = "striders", at = V(-53, 0, -68), look = E, d = 8, h = 6.6, w = 4,
		note = "Dirk's first rapbot. Keen, loud, and in pieces after every single battle. He keeps his distance and throws bars at you." },
	{ id = "sawtooth", room = "striders", at = V(-21, 0, -68), look = W, d = 9, h = 13, w = 5.4,
		note = "Dirk's other rapbot, built to be unbeatable. He fires five at a time from a long way off. Keep moving until all five have gone." },
	{ id = "lilcal", room = "striders", at = V(-47, 0, -86), look = S, d = 7, h = 6.6, w = 3.6,
		note = "Bro's puppet. He hardly moves while you watch him. So watch him." },
	-- the Felt, stood as a rack: 1 at the point, the 8 in the middle of the third row
	{ id = "itchy", ball = 1, note = "Fast, and nothing else. Between blows he runs rings round you. Wait for him to stop." },
	{ id = "doze", ball = 2, note = "Slow. So slow that what you do to him takes a couple of seconds to arrive. His own blow takes even longer. Don't be there for it." },
	{ id = "trace", ball = 3, note = "He sees where you have been and walks your trail. Your own footprints are the dangerous part, so don't cross them." },
	{ id = "clover", ball = 4, note = "Lucky. A big hit simply misses him and costs him a leaf. Small hits never bothered his luck enough to be dodged." },
	{ id = "fin", ball = 5, note = "He sees where you are going to be and bites there. Change your mind halfway." },
	{ id = "die", ball = 6, note = "One pin in the doll and he is somewhere else. A ring shows where he comes back. Afterwards he needs a moment to work out where that is." },
	{ id = "crowbar", ball = 7, note = "The one with the plan. While his guard is up he bats your shots straight back. Go in close." },
	{ id = "snowman", ball = 8, note = "The eight ball. Nobody pockets her: her life and the universe's are the same life. You can beat her, or you can put the ball down." },
	{ id = "stitch", ball = 9, note = "The Felt's tailor. He sews himself up on an effigy, and whatever happens to it happens to him. Hit the effigy." },
	{ id = "sawbuck", ball = 10, note = "Hurt him badly enough and everyone near him goes back a few seconds. Bring small hits, or stand far away." },
	{ id = "matchsticks", ball = 11, note = "He walks into one fire and out of another. When three are burning around you, leave." },
	{ id = "eggs", ball = 12, note = "When his timer rings there are more of him, back from a little later. They leave when he does." },
	{ id = "biscuits", ball = 13, from = "eggs", note = "He believes the oven takes him to the future. It takes him to when it is time to get out. Stand clear of the door." },
	{ id = "quarters", ball = 14, note = "The Felt's muscle. He lowers his head and runs the length of the room. A step to the side is plenty." },
	{ id = "cans", ball = 15, note = "Last ball of the rack. He hits people into next week, so most of them have not come back to complain yet." },
}
local RACK = { { 1 }, { 2, 3 }, { 4, 8, 5 }, { 6, 7, 9, 10 }, { 11, 12, 13, 14, 15 } }
local SIZE = { itchy = { 9, 4.4 }, doze = { 8.6, 6 }, trace = { 10.6, 5 }, clover = { 7, 4.4 }, fin = { 10.8, 6 }, die = { 12.6, 5 }, crowbar = { 11.6, 6.4 },
	snowman = { 10.4, 4.6 }, stitch = { 9.4, 6 }, sawbuck = { 10.6, 10 }, matchsticks = { 12, 7 }, eggs = { 10.4, 6 }, biscuits = { 10.4, 7.4 }, quarters = { 10.4, 8 }, cans = { 12.4, 10 } }
X.byId = {}
for _, f in X.foes do
	if f.ball then
		for r, row in RACK do
			local i = table.find(row, f.ball)
			if i then f.at = V(68 + (r - 1) * 13.5, 0, (i - (#row + 1) / 2) * 15.5) end
		end
		f.room, f.look, f.d, f.h, f.w = "felt", W, 9, SIZE[f.id][1], SIZE[f.id][2]
	end
	f.look = f.look.Unit
	X.byId[f.id] = f
	assert(Content.enemies[f.id] and f.at, "an exhibit of nobody: " .. f.id)
end

-- 0 never met (under its dust sheet), 1 met (only a black shape), 2 beaten (on show)
function X.foe(p, id)
	local d = p.Discoveries and p.Discoveries[X.byId[id].from or id]
	if d and (d.beaten or 0) > 0 then return 2 end
	if id == "blackking" and p.KingDefeated then return 2 end -- beaten before the hall kept count
	if id == "snowman" then
		local c = p.Crew or {}
		if c.outcome then return 2 end -- sparing her settles it as well: she can't be fought again
		if c.job then return 1 end
	end
	return d and (d.seen or 0) > 0 and 1 or 0
end
-- Lord English is nobody's exhibit and isn't counted as one: his plinth, behind the fireplace, is empty until the last depth is open.
X.english = { at = V(0, 1.6, -72), look = S }
function X.arrived(p) return (p.Depth or 1) >= Progress.MAX_DEPTH end
function X.wins(p, id)
	local d = p.Discoveries and p.Discoveries[X.byId[id].from or id]
	return d and d.beaten or 0
end

------------------------------------------------------------------ documents: found somewhere else, kept here
X.docs = { -- set: which part of the profile says it was found
	{ set = "Lore", id = "sburb", title = "SBURB", color = "6BDB52" }, { set = "Lore", id = "grist", title = "GRIST", color = "6BDB52" },
	{ set = "Lore", id = "godtier", title = "GOD TIER", color = "6BDB52" },
	{ set = "Cards", id = "clubs", title = "THE DEUCE OF CLUBS", color = "EDEBF0" }, { set = "Cards", id = "diamonds", title = "A DIAMOND", color = "BD2438" },
	{ set = "Cards", id = "hearts", title = "A HEART", color = "BD2438" }, { set = "Cards", id = "spades", title = "THE ACE OF SPADES", color = "EDEBF0" },
	{ set = "Memories", id = "egbert", title = "A HOUSE ON A HILL", color = "C8E8FF" }, { set = "Memories", id = "frogs", title = "THE FROG TEMPLE", color = "DCFFD0" },
	{ set = "Memories", id = "lohac", title = "HEAT AND CLOCKWORK", color = "FFD8C0" }, { set = "Memories", id = "derse", title = "THE PURPLE MOON", color = "E0CCFF" },
	{ set = "Memories", id = "prospit", title = "THE GOLDEN MOON", color = "FFF0C0" }, { set = "Memories", id = "battlefield", title = "THE BATTLEFIELD", color = "D8E4F4" },
	{ set = "Memories", id = "felt", title = "A ROOM THAT SHOULD NOT BE HERE", color = "6ACB6A" },
}
X.hint = { Lore = "A GREEN CARD, STANDING AT A CORNER OF THE LOBBY", Cards = "A PLAYING CARD, WHERE SOMEBODY HID IT", Memories = "A MEMORY, IN THE DREAM BUBBLES" }
function X.doc(p, d)
	local set = d.set == "Cards" and (p.Crew and p.Crew.cards) or p[d.set]
	return set ~= nil and set[d.id] == true
end

------------------------------------------------------------------ the cast, one figure at a time per group
X.cast = {
	{ title = "THE BETA KIDS", x = 48, ids = {} }, { title = "THE ALPHA KIDS", x = 24, ids = {}, group = "alpha" }, { title = "THE TROLLS", x = 0, ids = {}, group = "troll" },
	{ title = "THE BEFORUS TROLLS", x = -24, ids = {}, group = "beforus" }, { title = "THE GUARDIANS", x = -48, ids = {}, group = "guardian" },
}
for _, id in Characters.order do
	local c = Characters.list[id]
	local g = c.group or (c.troll and "troll") or nil
	for _, a in X.cast do if a.group == g then table.insert(a.ids, id) end end
end

-- what has been collected, for the board over the fireplace: { name, have, all }
function X.tally(p)
	local foes, docs, comps, cast, all = 0, 0, 0, 0, 0
	for _, f in X.foes do if X.foe(p, f.id) == 2 then foes += 1 end end
	for _, d in X.docs do if X.doc(p, d) then docs += 1 end end
	for _, id in Companions.order do if p.Comps[id] then comps += 1 end end
	for _, a in X.cast do for _, id in a.ids do all += 1 if p.Owned[id .. "_O"] then cast += 1 end end end
	return { { "FOES", foes, #X.foes }, { "DOCUMENTS", docs, #X.docs }, { "SPRITES", comps, #Companions.order }, { "CAST", cast, all },
		{ "SECRETS", Bonds.solved(p), #Bonds.secretOrder }, { "BONDS", Bonds.count(p), #Bonds.order }, { "QUESTS", Progress.stat(p, "quests"), 6 }, { "FILES", Research.complete(p), #Characters.order } }
end

do -- self-check: an empty save shows nothing, old saves keep what they had
	local p = { Discoveries = {}, Crew = {}, Lore = {}, Memories = {}, Comps = {}, Owned = {}, Files = {}, Clears = {} }
	for _, t in X.tally(p) do assert(t[2] == 0 and t[3] > 0, "an empty save has " .. t[1]) end
	p.KingDefeated, p.Crew.outcome, p.Discoveries.eggs = true, "spared", { seen = 1, beaten = 1 }
	assert(X.foe(p, "blackking") == 2 and X.foe(p, "snowman") == 2 and X.foe(p, "biscuits") == 2 and X.foe(p, "imp") == 0)
	assert(not X.arrived(p) and not X.arrived({ Depth = Progress.MAX_DEPTH - 1 }) and X.arrived({ Depth = Progress.MAX_DEPTH }))
	p.Discoveries.fin = { seen = 1, beaten = 0 }
	assert(X.foe(p, "fin") == 1 and X.tally(p)[4][3] == #Characters.order)
end

return X
