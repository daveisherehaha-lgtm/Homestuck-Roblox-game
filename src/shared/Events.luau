--[[ What can happen on a floor besides its objective, and the rule a floor can come with. server/Events makes them happen; the floor card, the
objective panel and the first toast show them (client/UI).
- An event (list) is something that turns up: a danger, an offer, a job. At most one per floor.
- A twist (twists) changes how the floor plays for everybody on it, foes included. None of them is only "more health", and each gives something back.
weight: how often against the others that fit. floors: only there. need(profiles): what the party must have done first.
Nobody here is invented: the consorts, the Felt, the Crew, the terminals and the Denizens' choice are all the comic's. The words are ours. ]]

local Content = require(script.Parent.Content)

local E = { list = {}, order = {}, twists = {}, twistOrder = {} }
E.CHANCE = 0.55 -- of an event, on every floor but the last
function E.twistChance(depth) return math.min(0.25 + 0.05 * (depth - 1), 0.5) end

local function event(id, d) d.id = id E.list[id] = d table.insert(E.order, id) end
local function twist(id, d) d.id = id E.twists[id] = d table.insert(E.twistOrder, id) end

------------------------------------------------------------------ events
event("reckoning", { name = "THE RECKONING", weight = 10, color = "FF7A1F", text = "Meteors are falling. Watch the red circles." })
event("torrent", { name = "GRIST TORRENT", weight = 8, kind = true, color = "F2A400", text = "Everything here drops twice the grist." })
event("guardian", { name = "GUARDIAN STRIFE", weight = 8, color = "F2740A", text = "Someone's guardian wants a word." })
event("doomed", { name = "DOOMED TIMELINE", weight = 10, color = "C0141C", text = "Whatever you beat here gets up once more, faster. The second time it drops triple." })
event("hoard", { name = "SOMEBODY'S HOARD", weight = 9, color = "F2A400", text = "A pile of grist and a Prime sitting on it. Stand by the pile to take it, before it sinks." })
event("orders", { name = "INCOMING COMMANDS", weight = 9, kind = true, color = "4AC92B", text = "Somebody has found a terminal and is telling you what to do. Three times. It pays to listen." })
event("clock", { name = "AGAINST THE CLOCK", weight = 9, kind = true, color = "47DFF9", text = "Open the gate before the time runs out, and everybody gets another boon." })
-- The four Lands the comic gives consorts to. kind: who keeps the stall there (server/Folk)
E.CONSORTS = { lowas = "salamander", lolar = "turtle", lohac = "crocodile", lofaf = "iguana" }
event("stall", { name = "A CONSORT WITH A STALL", weight = 22, kind = true, color = "F0B020", floors = E.CONSORTS, text = "They will sell you anything, and they don't mind the fighting." })
-- Whose Land it is. Only heard, never seen: the comic draws Typheus and nobody else of these four (shared/Denizens)
E.DENIZENS = { lowas = "TYPHEUS", lolar = "CETUS", lohac = "HEPHAESTUS", lofaf = "ECHIDNA" }
event("choice", { name = "THE CHOICE", weight = 12, color = "E8E8F0", floors = E.DENIZENS, text = "Something under this Land has a question for you. Both answers cost something." })
event("felt", { name = "THE FELT ARE MEDDLING", weight = 26, color = "2E9E3A", floors = Content.HIVES, text = "Every so often one of them does his trick, to everybody. Grist pays half again." })
event("crew", { name = "THE WHOLE CREW", weight = 60, color = "E8E8F0", secret = "wholecrew", floors = Content.TROLL_FLOORS, text = "All four of them. Two at a time.",
	need = function(profiles) -- each of the four has been beaten by somebody here
		for _, id in { "spades", "clubs", "hearts", "diamonds" } do
			local ok = false
			for _, p in profiles do ok = ok or ((p.Discoveries[id] or {}).beaten or 0) > 0 end
			if not ok then return false end
		end
		return true
	end })

-- The orders somebody at a terminal can give. n: how many, more with more players (server/Events). what: the thing counted.
E.ORDER_TIME = 16
E.orders = {
	{ text = "PLAYERS: USE %d ABILITIES.", what = "cast", n = 3, each = 2 },
	{ text = "PLAYERS: DODGE %d TIMES. DON'T ASK.", what = "dodge", n = 3, each = 2 },
	{ text = "PLAYERS: HIT SOMETHING HEAVILY, %d TIMES.", what = "heavy", n = 3, each = 2 },
	{ text = "PLAYERS: DEFEAT %d UNDERLINGS.", what = "kill", n = 4, each = 2 },
	{ text = "PLAYERS: PICK UP %d PIECES OF GRIST.", what = "pick", n = 4, each = 2 },
	{ text = "PLAYERS: STAND STILL. ALL OF YOU. FOR %d SECONDS.", what = "still", n = 3, each = 0 },
	{ text = "PLAYERS: DON'T GET HURT FOR %d SECONDS.", what = "unhurt", n = 6, each = 0 },
}
-- The Felt's tricks, each the number's own. good: whether the toast is good news
E.FELT_EVERY = 13
E.felt = {
	{ n = 1, who = "ITCHY", text = "Everybody is very fast, all of a sudden.", does = "fast" },
	{ n = 2, who = "DOZE", text = "Everything is taking a while.", does = "slow" },
	{ n = 4, who = "CLOVER", text = "Luck is on. Every hit is a critical.", does = "luck" },
	{ n = 6, who = "DIE", text = "A pin went into a doll. Somebody isn't here any more.", does = "pin" },
	{ n = 7, who = "CROWBAR", text = "He broke something on purpose. Your abilities are ready.", does = "ready" },
	{ n = 9, who = "STITCH", text = "He is patching everybody up. Everybody.", does = "mend" },
	{ n = 11, who = "MATCHSTICKS", text = "Something is burning. It's the floor.", does = "fires" },
}
E.STALL = { boon = 350, food = 80, mystery = 150 } -- grist, before the depth is counted
E.CLOCK = 100 -- seconds

------------------------------------------------------------------ twists
twist("thinice", { name = "GLASS JAWS", text = "Everybody hits 35% harder here. That includes them.", gives = "Faster fights" })
twist("dark", { name = "LIGHTS OUT", text = "Nobody can see far, and neither can they. Grist pays 40% more.", floors = { derse = true, veil = true, lolar = true, locas = true, lotam = true, lotak = true, lomax = true } })
twist("swift", { name = "DOUBLE TIME", text = "Your abilities recharge 30% faster. They walk 25% faster.", floors = nil })
twist("swarm", { name = "FULL HOUSE", text = "Many more of them, half as tough." })
twist("unstable", { name = "BADLY PROTOTYPED", text = "They go off a second after you beat them. Stand clear, or let the others stand there." })
twist("loose", { name = "LOOSE GRAVITY", text = "Things are taking longer to come down." })
-- What some of them are called in a certain Land, where the Land has its own reason for it
E.LOCAL = {
	lowas = { loose = { "THE BREEZE PICKS UP", "The wind is holding you up. Things take longer to come down." } },
	lohac = { swift = { "THE GEARS RUN FAST", "Your abilities recharge 30% faster. They walk 25% faster." } },
	lolar = { dark = { "THE LIGHT GOES IN", "The rain has put the light out. Nobody can see far. Grist pays 40% more." } },
	lofaf = { thinice = { "THIN ICE", "Everybody hits 35% harder here. That includes them." } },
	derse = { dark = { "CURFEW", "The lamps are off, on orders. Nobody can see far. Grist pays 40% more." } },
	battlefield = {},
}
function E.twistText(id, floor) -- name, text
	local t, own = E.twists[id], E.LOCAL[floor] and E.LOCAL[floor][id]
	return own and own[1] or t.name, own and own[2] or t.text
end

------------------------------------------------------------------ picking
local function pick(rng, order, list, ok)
	local total = 0
	for _, id in order do if ok(list[id]) then total += list[id].weight or 10 end end
	local r = rng:NextNumber() * total
	for _, id in order do
		if ok(list[id]) then
			r -= list[id].weight or 10
			if r <= 0 then return id end
		end
	end
	return nil
end
function E.pick(rng, floor, profiles, kind) -- kind: only the friendly ones, for somebody's first sessions (Progress.first)
	return pick(rng, E.order, E.list, function(d) return (d.kind or not kind) and (not d.floors or d.floors[floor] ~= nil) and (not d.need or d.need(profiles)) end)
end
function E.pickTwist(rng, floor)
	local own = E.LOCAL[floor] and next(E.LOCAL[floor])
	if own and rng:NextNumber() < 0.5 then return own end -- the Land's own, half of the time
	local low = Content.floors[floor].mechanic == "lowgrav"
	return pick(rng, E.twistOrder, E.twists, function(d) return (not d.floors or d.floors[floor] ~= nil) and not (low and d.id == "loose") end)
end

do -- self-check: every floor has something that can happen on it, and the special ones stay where they belong
	local rng = Random.new(5)
	local beaten = { Discoveries = { spades = { beaten = 1 }, clubs = { beaten = 1 }, hearts = { beaten = 1 }, diamonds = { beaten = 1 } } }
	for f in Content.floors do
		for i = 1, 40 do
			local id = E.pick(rng, f, { { Discoveries = {} } })
			assert(id and id ~= "crew", f)
			local soft = E.pick(rng, f, {}, true)
			assert(soft and E.list[soft].kind, f)
			assert(E.pickTwist(rng, f), f)
		end
	end
	assert(E.list.crew.need({ beaten }) and not E.list.crew.need({ { Discoveries = {} } }))
	for f, own in E.LOCAL do for id in own do assert(E.twists[id], f) end end
	for _, o in E.orders do assert(string.format(o.text, 3)) end
end

return E
