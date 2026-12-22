--[[ PvBots: rooms without end, starting in Dirk's room. Pure data and rules; server/Runs plays them on the same floors,
enemies, events and invasions as a session.

How a run goes: Squarewave jumps you in Dirk's room for a rap-off (act 6 act 2, page 6440). Beat him and the gate opens on
rooms drawn from one pool of places at a time. Every fifth room is a boss. After each boss you are back in Dirk's room to
rest, send for a boon or call it a day, and then on to the next five, which are harder and from another pool. It ends when
the party is out of dream selves. The furthest room anyone has cleared is kept in profile.Bots.best. ]]

local Content = require(script.Parent.Content)

local B = {}
B.EVERY = 5 -- a boss every this many rooms
B.HOME = "dirkroom"
B.BOON_COST = 250 -- the sendificator's price in grist: one boon each, each time you are in the room

------------------------------------------------------------------ the places
B.pools = {
	homes = { "johnhouse", "rosehouse", "daveapt", "jadehouse", "janehouse", "jakeisland", "roxyhouse", "dirkapt" },
	hives = { "karkathive", "aradiahive", "tavroshive", "solluxhive", "nepetahive", "kanayahive", "terezihive", "vriskahive", "equiushive", "gamzeehive", "eridanhive", "feferihive" },
	lands = { "lowas", "lohac", "lofaf", "lolar", "locah", "lomax", "lotak" },
	trollLands = { "loqam", "losaz", "lobaf", "lopah", "lolcat", "lotaf", "lomat", "locas", "lotam", "lodag" },
	space = { "prospit", "derse", "veil", "lowas", "lohac", "lofaf", "lolar" },
}
B.poolOdds = { homes = 3, hives = 3, lands = 3, trollLands = 2, space = 2 } -- the first five rooms are always homes
B.BUBBLE = 0.06 -- the chance that a room is a dream bubble instead: nothing in it wants to fight

------------------------------------------------------------------ the bosses
-- fid: where they are met (nil: anywhere in the pool). pools: which sets of rooms they can end. from: the first room they can be in.
-- weight: their health against the usual for that room (their own health in Content is for sessions).
local CREW, FELT = { hives = true, trollLands = true }, { hives = true, trollLands = true }
B.bosses = {
	{ id = "bro", fid = "daveapt", pools = { homes = true, lands = true }, from = 5, weight = 0.85 },
	{ id = "sawtooth", fid = "dirkapt", pools = { homes = true, space = true }, from = 5, weight = 1 },
	{ id = "jacknoir", fid = "battlefield", pools = { homes = true, lands = true, space = true }, from = 10, weight = 1.1 },
	{ id = "blackking", fid = "battlefield", pools = { lands = true, trollLands = true, space = true }, from = 10, weight = 1.3 },
	{ id = "condesce", fid = "roxyhouse", pools = { homes = true, lands = true, space = true }, from = 15, weight = 1.25 },
	{ id = "clubs", pools = CREW, from = 5, weight = 0.75 },
	{ id = "spades", pools = CREW, from = 5, weight = 1 },
	{ id = "diamonds", pools = CREW, from = 5, weight = 0.95 },
	{ id = "hearts", pools = CREW, from = 5, weight = 1.1 },
	{ id = "crowbar", pools = FELT, from = 5, weight = 1 },
	{ id = "matchsticks", pools = FELT, from = 5, weight = 1 },
	{ id = "quarters", pools = FELT, from = 10, weight = 1.1 },
	{ id = "sawbuck", pools = FELT, from = 10, weight = 1.2 },
	{ id = "cans", pools = FELT, from = 10, weight = 1.2 },
}
B.BOSS_HP = 1250 -- the usual, before the room's own scaling (level)

-- Who comes for whom: half of the boss rooms are one of these, if anybody in the party is playing them. Dave's guardian and Dirk's
-- unbeatable rapbot; Jack, who went after the beta kids; the Condesce, who has the alpha kids' Earth; the Crew, the trolls' own Dersites.
B.rivals = { john = { "jacknoir" }, rose = { "jacknoir" }, jade = { "jacknoir" }, dave = { "bro" }, dirk = { "sawtooth" },
	jane = { "condesce" }, jake = { "condesce" }, roxy = { "condesce" } }
for _, t in { "karkat", "aradia", "tavros", "sollux", "nepeta", "kanaya", "terezi", "vriska", "equius", "gamzee", "eridan", "feferi" } do
	B.rivals[t] = { "spades", "clubs", "hearts", "diamonds" }
end
B.RIVAL = 0.5
B.HOME_PULL = 4 -- how much likelier a room is when it is the home of somebody in the party

------------------------------------------------------------------ how hard, and what it pays
function B.level(room) -- the same fields as Progress.depth, so Runs can use either
	local r = room - 1
	return { hp = 1 + 0.1 * r + 0.006 * r * r, dmg = math.min(1 + 0.05 * r, 3), grist = 1 + 0.05 * r, prime = math.min(0.05 + 0.01 * r, 0.25) }
end
function B.pay(room) return math.min(40 + 10 * room, 250), math.min(60 + 10 * room, 300) end -- grist and XP for clearing a room
function B.bossPay(room) return 200 + 20 * room, 200 + 10 * room end
function B.grade(cleared) return cleared >= 20 and "S" or cleared >= 15 and "A" or cleared >= 10 and "B" or cleared >= 5 and "C" or "F" end
function B.mix(enemies, room) -- the floor's own underlings, with more of the big ones the further you are
	local out = table.clone(enemies)
	local more = math.min(room / 8, 3)
	for id, w in out do if id ~= "imp" then out[id] = w * (1 + more) end end
	return out
end

------------------------------------------------------------------ what comes next
local function draw(rng, weights)
	local keys, total = {}, 0
	for k, w in weights do table.insert(keys, k) total += w end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b) end) -- the same draw for the same seed
	local r = rng:NextNumber() * total
	for _, k in keys do
		r -= weights[k]
		if r <= 0 then return k end
	end
	return keys[#keys]
end
local function homeOf(kid) local r = Content.routes[kid] return r and r.floors[1] end

-- st: { room, plan, pool, seen = { fid = the room it was last in } }; kids: the characters the party is playing. Moves st on and returns the new plan:
-- { kind = "rap"/"room"/"boss"/"rest", fid, boss, weight }.
function B.start() return { room = 1, cleared = 0, seen = {}, plan = { kind = "rap", fid = B.HOME, boss = "squarewave", weight = 0.4 } } end
function B.advance(rng, st, kids)
	if st.plan.kind == "boss" then
		st.plan = { kind = "rest", fid = B.HOME }
		return st.plan
	end
	st.room += 1
	if st.room == 2 or st.plan.kind == "rest" then -- a new set of rooms
		local odds = table.clone(B.poolOdds)
		if st.pool then odds[st.pool] = nil end
		st.pool = st.room == 2 and "homes" or draw(rng, odds)
	end
	local pool = B.pools[st.pool]
	local function place()
		local w = {}
		for _, fid in pool do
			if st.room - (st.seen[fid] or -99) < 5 then continue end
			w[fid] = 1
			for _, kid in kids do if homeOf(kid) == fid then w[fid] = B.HOME_PULL end end
		end
		return draw(rng, w)
	end
	local plan
	if st.room % B.EVERY == 0 then
		local own, any = {}, {}
		for i, b in B.bosses do
			if st.room < b.from or b.id == st.lastBoss then continue end
			if b.pools[st.pool] then any[i] = b.fid and st.room - (st.seen[b.fid] or -99) < 4 and 0.2 or 1 end -- rather not straight back to a place we just left
			for _, kid in kids do if table.find(B.rivals[kid] or {}, b.id) then own[i] = 1 end end
		end
		local b = B.bosses[draw(rng, next(own) and rng:NextNumber() < B.RIVAL and own or any)]
		st.lastBoss = b.id
		plan = { kind = "boss", fid = b.fid or place(), boss = b.id, weight = b.weight }
	else
		plan = { kind = "room", fid = rng:NextNumber() < B.BUBBLE and "dreambubble" or place() }
	end
	st.seen[plan.fid] = st.room
	st.plan = plan
	return plan
end

do -- self-check: every place and boss exists, a long run never repeats itself or gets stuck, bosses and rests come when they should
	for _, pool in B.pools do for _, fid in pool do assert(Content.floors[fid], "no such floor: " .. fid) end end
	for _, b in B.bosses do assert(Content.enemies[b.id] and (not b.fid or Content.floors[b.fid]), "bad boss: " .. b.id) end
	for seed = 1, 20 do
		local rng, st, last = Random.new(seed), B.start(), nil
		for _ = 1, 120 do
			local p = B.advance(rng, st, seed % 2 == 0 and { "dave", "karkat" } or {})
			assert(Content.floors[p.fid], "nowhere to go")
			assert((p.kind == "boss") == (st.room % B.EVERY == 0 and p.kind ~= "rest"), "a boss every five rooms")
			assert(p.kind ~= "room" or p.fid ~= last or p.fid == "dreambubble", "the same room twice running")
			assert(p.kind ~= "boss" or p.boss, "a boss room needs a boss")
			last = p.fid
		end
		assert(st.room == 101, "a rest for every five rooms, and it isn't one of them")
	end
	assert(B.level(1).hp == 1 and B.level(20).hp > 4 and B.level(99).dmg == 3, "levels")
end

return B
