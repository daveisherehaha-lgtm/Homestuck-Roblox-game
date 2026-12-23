--[[ The rules of a Strife (server/Pvp plays them): what every ability is worth against a rival, how the characters are evened out,
where people fight, how long, and what it pays. Pure data and arithmetic. Nothing here touches sessions or PvBots.

Why: abilities are tuned against crowds of underlings. Against one player with 250 health some ultimates did three times that and
others did nothing, and one character's plain attacks did twice another's. tests/pvp-damage.luau measures everyone with the game's
own Combat; run it again after changing a character. ]]

local D = {}
D.HP = 250
D.SCALE = 0.6 -- every hit on a rival, before anything below

------------------------------------------------------------------ the characters
-- Plain attacks landed without a break did 21 to 46 a second. These bring them to about 26 to 37; whoever isn't here was already between.
-- Those who hit from far away are left a little lower on purpose.
D.even = { john = 0.8, latula = 0.82, vriska = 0.92, dave = 0.95, porrim = 0.95, kankri = 1.25, feferi = 1.18, nepeta = 1.15, kanaya = 1.12, mom = 1.12, rufioh = 1.12, cronus = 1.1, jade = 1.05, jane = 1.08, sollux = 1.05 }

------------------------------------------------------------------ the abilities
D.CAP, D.ULT, D.ULT_MIN = 45, 100, 60 -- the most an ability and an ultimate can do to one rival who stands and takes all of it; and the least an ultimate that hurts does
D.MULT = 1.4 -- damage buffs, marks and luck go no higher
D.HEAL, D.ULT_HEAL = 0.15, 0.3 -- of full health, all told
D.STUN, D.STUN_FREE = 0.6, 1.2 -- the longest stun, and how long after one before another can take
D.SAP = 0.7 -- control over a rival: they can't be steered or shrunk, so for D.SAP_FOR seconds they hit for this much instead
D.SAP_FOR = 4

function D.estimate(a) -- what one rival takes from all of it, point blank
	local d = a.dmg or 0
	if a.kind == "aoe" then d *= (a.hits or 1) * (1 + (a.execute or 0) * 0.5)
	elseif a.kind == "projectile" then
		local n, s = a.count or 1, a.spread or 0
		local arc = 2 * math.deg(math.asin(math.min((1.5 + (a.radius or 2)) / 6, 1))) -- how wide a fan of shots still hits someone 6 studs away
		d *= (a.dice and 4.5 or 1) * (s <= arc and n or math.min(n, math.ceil(n * arc / s)))
	elseif a.kind == "clones" then d *= a.count * math.ceil(a.dur / a.interval)
	elseif a.kind == "zone" then d *= math.ceil(a.dur / a.interval)
	elseif a.kind == "barrage" then d *= a.count end
	return d * D.SCALE + (a.also and D.estimate(a.also) or 0)
end

local fair = {}
function D.fair(a, id, part) -- the same ability as it works on a rival, in `id`'s hands (every ability belongs to one character). part: what its first half is multiplied by, for the second
	if fair[a] then return fair[a] end
	local b = table.clone(a)
	local n = D.estimate(a)
	local most = a.ult and D.ULT or D.CAP
	part = part or n > most and most / n or a.ult and n > 0 and n < D.ULT_MIN and D.ULT_MIN / n or 1
	if a.dmg then b.dmg = a.dmg * part / (D.even[id] or 1) end -- even is for plain attacks only
	if a.dice then b.dice = { 3, 6 } end -- the same on average as 1 to 8, without the roll that ends it
	local heal = a.ult and D.ULT_HEAL or D.HEAL
	if a.pct then b.pct = math.min(a.pct, heal) end
	if a.heal then b.heal = math.min(a.heal, D.HEAL / math.ceil(a.dur / a.interval)) end
	if a.kind == "mark" or a.kind == "luck" or a.kind == "buff" and a.stat == "dmg" then b.mult = math.min(a.mult, D.MULT) end
	if a.also then b.also = D.fair(a.also, id, part) end
	fair[a] = b
	return b
end

------------------------------------------------------------------ the places
-- Weights. A duel stays close; more people get more room, and the Lands (their cover laid out the same on both sides).
D.arenas = {
	duel = { mesa = 3, roof = 3, dirkroom = 3, battlefield = 1 },
	many = { mesa = 3, roof = 3, battlefield = 3, lowas = 0.5, lohac = 0.5, lofaf = 0.5, lolar = 0.5, prospit = 0.5, derse = 0.5 },
}
D.RING = { mesa = 42, roof = 36, dirkroom = 22 } -- how far from the middle everyone starts (42 anywhere else)
function D.arena(rng, size, last) -- never the same place twice running
	local set, list, sum = size == 2 and D.arenas.duel or D.arenas.many, {}, 0
	for id, w in set do if id ~= last then table.insert(list, id) sum += w end end
	table.sort(list)
	local at = rng:NextNumber() * sum
	for _, id in list do at -= set[id] if at <= 0 then return id end end
	return list[#list]
end

------------------------------------------------------------------ the clock
D.CLOCK = { [2] = 120, [3] = 150, [4] = 180 } -- seconds, by how many are fighting; then sudden death
function D.drain(over) return 4 + math.floor(over / 5) * 4 end -- health everyone loses each second, `over` seconds past the clock: done within half a minute

------------------------------------------------------------------ teams, and the pay
function D.skill(stats) return (stats.pvpwins or 0) / ((stats.pvp or 0) + 4) end
function D.teams(list, skill, teams, same) -- { [player] = team }: a side each, or the best with the least practised. same(a, b): these two came together, so they stay together
	local out, order = {}, table.clone(list)
	if teams < #list then table.sort(order, function(a, b) return skill[a] > skill[b] end) end
	for i, pl in order do out[pl] = teams == #list and i or ({ 1, 2, 2, 1 })[(i - 1) % 4 + 1] end
	for _, a in same and teams == 2 and #list == 4 and list or {} do
		for _, b in list do
			if a == b or out[a] == out[b] or not same(a, b) then continue end
			for _, c in list do -- whoever was with a goes over to b's old side
				if c ~= a and out[c] == out[a] and not same(a, c) then out[c], out[b] = out[b], out[a] return out end
			end
		end
	end
	return out
end

local WIN = { [2] = 150, [3] = 200, [4] = 240 }
D.KO = 25
-- place: 1 won. streak: wins in a row, this one included. fought: whether enough damage was done to call it a fight.
function D.pay(size, teams, place, kos, streak, fought)
	local grist, xp
	if place == 1 then
		grist, xp = WIN[size] * (1 + 0.1 * math.clamp(streak - 1, 0, 5)), 120
	else
		grist, xp = 40, 40
		if teams > 2 then grist += (size - place) * 25 xp += (size - place) * 15 end -- outlasting someone counts for something
	end
	grist += kos * D.KO
	if not fought then grist, xp = grist * 0.25, xp * 0.25 end
	return math.floor(grist), math.floor(xp)
end

do -- the rules hold for everyone in the game
	local Characters = require(script.Parent.Characters)
	for id in D.even do assert(Characters.list[id], "Duels.even: nobody is called " .. id) end
	for id, c in Characters.list do
		for _, f in c.forms do
			for _, a in f.abilities do
				local n = D.estimate(D.fair(a, id)) * (D.even[id] or 1)
				assert(n <= (a.ult and D.ULT or D.CAP) + 0.01 and not (a.ult and n > 0 and n < D.ULT_MIN - 0.01), id .. ": " .. a.name .. " is not fair")
			end
		end
	end
	local pals = D.teams({ "a", "b", "c", "d" }, { a = 9, b = 5, c = 4, d = 1 }, 2, function(x, y) return x .. y == "ab" or x .. y == "ba" end) -- a with d and b with c, but for that
	assert(pals.a == pals.b and pals.c == pals.d and pals.a ~= pals.c, "who came together stays together")
	assert(D.pay(2, 2, 1, 1, 1, true) == 175 and D.pay(4, 4, 2, 0, 0, true) == 90 and D.pay(2, 2, 1, 0, 1, false) == 37)
end

return D
