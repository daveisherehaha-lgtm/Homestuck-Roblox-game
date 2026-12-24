--[[ Sessions: party up on the Sburb Gate, then play 3 randomized Land floors (objective + optional event
drawn from hand-made pools) and finish on the Battlefield against the Black King (or, rarely, Jack Noir).
Each player brings a dream self: the party shares one extra life per player, plus one.
PvBots (run.bots, shared/Bots) plays on the same floors without an end: a boss every fifth room, then a rest in Dirk's room. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)
local Exhibits = require(Shared.Exhibits)
local Bots = require(Shared.Bots)
local Social = require(Shared.Social)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local Boons = require(script.Parent.Boons)
local CS = require(script.Parent.CompanionsServer)
local Pester = require(script.Parent.Pester)
local Research = require(script.Parent.Research)
local Events = require(script.Parent.Events)

local Runs = {}
local runs, slots, nextId = {}, {}, 0
local V = Vector3.new
local function now() return os.clock() end

local gristByName = {}
for _, g in Content.grist do gristByName[g[1]] = g end

local function members(run)
	local t = {}
	for pl in run.players do
		if pl.Parent then table.insert(t, pl) end
	end
	return t
end
local function count(run)
	return #members(run)
end
local function level(run) -- how hard it is and what it pays: the depth of a session, or the room of a PvBots run
	return run.bots and Bots.level(run.bots.room) or Progress.depth(run.depth)
end

local function hud(run)
	local f = Content.floors[run.fid]
	local text = run.objText or ""
	if run.target then text ..= string.format("  (%d/%d)", math.min(run.progress, run.target), run.target) end
	local markers, on = {}, Events.status(run)
	if run.gateOpen then
		text = run.obj == "rest" and run.objText or "RETURN GATE OPEN · step into the spirograph at the centre"
		markers = { run.gatePos }
	elseif run.pylons then
		for _, py in run.pylons do
			if not py.done then table.insert(markers, py.pos) end
		end
	end
	for _, pl in members(run) do
		Net.State:FireClient(pl, "hud", { floor = f.name, objective = text, idx = run.bots and run.bots.room or run.floorIdx, total = not run.bots and #run.floors or nil,
			done = run.gateOpen, boss = run.obj == "boss", lives = run.lives, depth = not run.bots and run.depth or nil, on = on, markers = markers })
	end
end

local function clearFloor(run)
	for e in Combat.enemies do
		if e.runId == run.id then
			e.alive = false
			Combat.enemies[e] = nil
			e.model:Destroy()
		end
	end
	for id in run.orbs do
		for _, pl in members(run) do Net.FX:FireClient(pl, "gristpick", { id = id }) end
	end
	run.orbs = {}
	Events.clear(run)
	if run.floor then run.floor.model:Destroy() end
	run.floor = nil
end

------------------------------------------------------------------ boons: offers queue up per player until they choose
local offers = setmetatable({}, { __mode = "k" }) -- player -> { queue = { {id, id, id}, ... }, rerolls }
local rng = Random.new()
local function pushOffer(pl)
	local o = offers[pl]
	Net.State:FireClient(pl, "boons", { offer = o and o.queue[1], more = o and math.max(#o.queue - 1, 0) or 0, rerolls = o and o.rerolls or 0, have = Data.boons(pl) })
end
local function roll(pl, rich) return Progress.rollBoons(rng, Data.boons(pl), pl.Character and pl.Character:GetAttribute("CharId"), rich) end
local function offerBoon(pl, rich) -- rich: nothing common on the table
	local o = offers[pl]
	if not o then return end
	table.insert(o.queue, roll(pl, rich))
	pushOffer(pl)
end
function Runs.deal(pl, three) -- a set hand, for whoever deals one (tests)
	if not offers[pl] then return end
	table.insert(offers[pl].queue, 1, three)
	pushOffer(pl)
end
function Runs.waiting(pl) return offers[pl] and #offers[pl].queue or 0 end
function Runs.takeBoon(pl, i)
	local o = offers[pl]
	local id = o and o.queue[1] and type(i) == "number" and o.queue[1][i]
	if not id then return false, "No boon to take." end
	table.remove(o.queue, 1)
	local have, b = Data.boons(pl), Progress.boons[id]
	have[id] = (have[id] or 0) + 1
	for k, waiting in o.queue do -- offers rolled before this was taken must not repeat a one-time boon
		if (b.max or b.needs) and table.find(waiting, id) then o.queue[k] = roll(pl) end
	end
	Data.refreshBody(pl)
	Data.bump(pl, "boons")
	Combat.fx("boon", { char = pl.Character, color = b.color or Progress.rarity[b.rarity].color })
	pushOffer(pl)
	return true
end
function Runs.reroll(pl)
	local o = offers[pl]
	if not o or not o.queue[1] or o.rerolls < 1 then return false, "No rerolls left." end
	o.rerolls -= 1
	o.queue[1] = roll(pl)
	pushOffer(pl)
	return true
end
local function endBoons(pl) -- the session is over for this player
	Research.left(pl)
	offers[pl] = nil
	Data.clearBoons(pl)
	Boons.over(pl)
	Data.refreshBody(pl)
	pushOffer(pl)
end

local function toLobby(pl)
	endBoons(pl)
	Combat.state(pl).hist = {} -- Rewind must not cross a teleport
	pl:SetAttribute("Run", nil)
	pl:SetAttribute("Won", nil)
	pl:SetAttribute("Floor", nil)
	Net.State:FireClient(pl, "hud", { clear = true })
	if pl.Character then Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN)) end
end

local function clearSpot(run) -- a point on the enemy ring (70 studs out, or the room's own), away from the spawn and from every player
	local pos
	local ring = run.floor.ring or 70
	for _ = 1, 8 do
		local a = run.rng:NextNumber(0, math.pi * 2)
		pos = run.origin + V(math.cos(a) * ring, 4, math.sin(a) * ring)
		local clear = (run.floor.spawn.Position - pos).Magnitude > ring * 0.64 -- players may not have landed yet
		for _, pl in members(run) do
			local r = Combat.rootOf(pl)
			if r and (r.Position - pos).Magnitude < ring * 0.36 then clear = false end
		end
		if clear then break end
	end
	return pos
end

local function placeAtSpawn(run, pl, i, shield)
	if pl.Character and run.floor then
		Combat.state(pl).hist = {}
		local ff = Instance.new("ForceField") -- landing shield (TakeDamage skips it); outlasts the 3.4s arrival flyover
		ff.Parent = pl.Character
		task.delay(shield or 4.5, ff.Destroy, ff)
		local at = run.floor.spawn * CFrame.new((i or 1) * 4 - 6, 0, 0)
		-- the waking dream self scatters whatever waits at the spawn; enemies otherwise camp it and drain every life
		for _, e in Combat.enemiesNear(at.Position, 30) do
			if e.runId == run.id then
				Combat.fx("blink", { pos = e.root.Position, color = "B07AFF" })
				e.model:PivotTo(CFrame.new(clearSpot(run) + V(0, e.def.boss and 2 or 0, 0)))
				e.stunUntil = math.max(e.stunUntil, now() + 2)
			end
		end
		Place(pl.Character, at)
	end
end
Runs.placeAtSpawn = placeAtSpawn

function Runs.each() return runs end -- every session there is, by id: to look at (server/Owner)
function Runs.get(pl)
	return runs[pl:GetAttribute("Run") or ""]
end

-- Everything the results screen shows. Party rows are sorted by damage, so the first one is the MVP.
local function sendResults(run, pl, win)
	local secs = math.floor(now() - run.startT)
	local party = {}
	for p in run.roster do
		local t = p.Parent and Data.tally(p)
		if t then table.insert(party, { player = p, kills = t.kills, dmg = t.dmg }) end
	end
	table.sort(party, function(a, b) return a.dmg > b.dmg end)
	local me = Data.tally(pl)
	if run.bots then -- a run of rooms has no end to reach, only how far you got
		local cleared, p = run.bots.cleared, Data.get(pl)
		Net.FX:FireClient(pl, "results", { bots = true, win = win, seconds = secs, floors = cleared, grade = Bots.grade(cleared), best = p and p.Bots.best or cleared,
			record = run.record[pl], me = table.clone(me), party = party })
		task.spawn(Data.save, pl)
		return
	end
	Net.FX:FireClient(pl, "results", { win = win, boss = run.boss and run.boss.def.name, at = win and run.boss and run.boss.root.Position or nil,
		seconds = secs, floors = win and #run.floors or run.floorIdx - 1, total = #run.floors, grade = Content.grade(win, secs, me.falls), depth = run.depth, opened = run.opened and run.opened[pl],
		me = table.clone(me), party = party })
end

local function endRun(run)
	clearFloor(run)
	Research.over(run)
	for _, pl in members(run) do toLobby(pl) end
	slots[run.slot] = nil
	runs[run.id] = nil
end

local function weighted(rng, tbl)
	local total = 0
	for _, w in tbl do total += w end
	local r = rng:NextNumber() * total
	for k, w in tbl do
		r -= w
		if r <= 0 then return k end
	end
	return next(tbl)
end

local function scale(run)
	local n = count(run)
	local d = level(run)
	if run.bots then return (1 + 0.35 * (n - 1)) * d.hp, d.dmg end -- the room is already in it
	return (1 + 0.35 * (n - 1) + 0.15 * (run.floorIdx - 1)) * d.hp, (1 + 0.1 * (run.floorIdx - 1)) * d.dmg * (run.ease and run.ease.dmg or 1)
end

local function spawnUnderling(run, id, forcePrime, at)
	local f = Content.floors[run.fid]
	local pos = at or clearSpot(run)
	local hp, dmg = scale(run)
	local _, soft = Events.crowd(run)
	hp *= soft
	local g = gristByName[f.grist[run.rng:NextInteger(1, #f.grist)]] or Content.grist[1]
	local prime = forcePrime
	if prime == nil then prime = not (run.ease and run.ease.bare and run.floorIdx == 1) and run.rng:NextNumber() < level(run).prime end
	if prime then
		for _, pl in members(run) do Data.toast(pl, "A PRIME HAS ARRIVED. Beat it for a boon.", "F2A400") end
	end
	return Enemies.spawn(id or weighted(run.rng, run.bots and Bots.mix(f.enemies, run.bots.room) or f.enemies), CFrame.new(pos), run.id, { grist = g, hpScale = hp, dmgScale = dmg, prime = prime })
end

local function clearRoom(run) -- a PvBots room is done: it counts from here, and it pays
	local b, boss = run.bots, run.bots.plan.kind == "boss"
	b.cleared = b.room
	local grist, xp = Bots.pay(b.room)
	if boss then
		local g, x = Bots.bossPay(b.room)
		grist, xp = grist + g, xp + x
	end
	for _, pl in members(run) do
		local p = Data.get(pl)
		if not p then continue end
		p.FloorsCleared += 1
		if run.fid ~= "battlefield" then p.Clears[run.fid] = (p.Clears[run.fid] or 0) + 1 end -- that one counts won sessions
		if b.cleared > p.Bots.best then
			p.Bots.best = b.cleared
			run.record[pl] = true
		end
		Data.bump(pl, "floors")
		Data.checkUnlocks(pl)
		Data.earn(pl, grist)
		Data.addXP(pl, xp)
		Research.check(pl)
	end
end

local function openGate(run)
	if run.gateOpen or run.hold then return end -- hold: an event isn't done with them (server/Events)
	run.gateOpen = true
	Research.cleared(run)
	run.gateFrom = now() + (run.boss and 3 or 0) -- time to pick up what a boss dropped, for whoever beat him standing here
	if run.bots then clearRoom(run) end
	run.gatePos = run.origin + V(0, 0, 0)
	World.spirograph(run.gatePos + V(0, 8, 0), { 3, 5, 7 }, run.floor.model, "9FE8FF", true)
	for _, pl in members(run) do Data.toast(pl, "OBJECTIVE COMPLETE · RETURN GATE OPEN", "6BDB52") offerBoon(pl) end
	hud(run)
end

------------------------------------------------------------------ invasions (Content.invasions)
local CAL_WINS = 413 -- beat Lil Cal this many times, over any number of sessions, and he is yours. The game never says so.
local function discover(pl, inv, field) -- counts a sighting or a win; true the first time
	local p = Data.get(pl)
	if not p then return false end
	local d = p.Discoveries[inv.id] or { seen = 0, beaten = 0 }
	p.Discoveries[inv.id] = d
	d[field] += 1
	return d[field] == 1
end

local function record(list, e, field) -- the Trophy Hall (shared/Exhibits) keeps everyone these players have met and beaten, wherever it was
	if not Exhibits.byId[e.id] or e.invasion or e.copyOf or e.dummy then return end
	for _, pl in list do
		if discover(pl, e, field) and field == "beaten" then Data.news(pl, "NEW IN THE TROPHY HALL · " .. e.def.name:upper(), "E7C94B") end
	end
end

function Runs.quiet() return false end -- a private server can keep them out (server/Party)
local function invade(run, idx, inv)
	if run.floorIdx ~= idx or not runs[run.id] or run.gateOpen then return end
	local n, d = count(run), level(run)
	local at = clearSpot(run) + V(0, 2, 0)
	local face = CFrame.lookAt(at, V(run.origin.X, at.Y, run.origin.Z)) -- facing the arena
	local function opts() return { floor = run.origin, hpScale = (1 + 0.6 * (n - 1)) * d.hp * inv.hp, dmgScale = (1 + 0.1 * (n - 1)) * d.dmg, grist = Content.grist[16] } end
	local mate
	if inv.with then -- the second of a pair, beside the first and inside the ring
		local o = opts()
		o.quiet, o.bar = true, true
		mate = Enemies.spawn(inv.with, face * CFrame.new(-7, 0, -3), run.id, o)
		mate.stunUntil = now() + 4 -- the intro is for both
	end
	local o = opts()
	o.title, o.sub, o.mate = inv.title, inv.sub, mate
	run.invader = Enemies.spawn(inv.enemy, face, run.id, o)
	run.invader.invasion = inv
	if mate then run.invader.mate, mate.mate, mate.invasion = mate, run.invader, inv end
	for _, pl in members(run) do
		Data.toast(pl, inv.toast, "FF5A5A")
		discover(pl, inv, "seen")
	end
end

local function rollInvasion(run, idx)
	if run.invaded or run.ease and run.ease.quiet and not run.calComes or Runs.quiet() then return end
	for _, inv in Content.invasions do
		if run.calComes and inv.id == "lilcal" then -- somebody fist bumped him, and now he is coming along
			run.calComes, run.invaded = nil, true
			task.delay(run.rng:NextNumber(8, 16), invade, run, idx, inv)
			return
		end
	end
	run.sent = nil -- whoever somebody here is following the file of, if this is his sort of place
	for _, inv in Content.invasions do if inv.floors[run.fid] and Research.sentFor(members(run), inv.id) then run.sent = inv.id break end end
	for _, inv in Content.invasions do
		if not inv.floors[run.fid] or run.sent and run.sent ~= inv.id then continue end
		local ok = not inv.need
		for _, pl in members(run) do
			local p = Data.get(pl)
			if p and inv.need and (p.Clears[inv.need.clears] or 0) > 0 then ok = true end
		end
		if ok and (run.sent == inv.id or run.rng:NextNumber() < inv.chance) then
			run.invaded = true
			task.delay(run.rng:NextNumber(12, 30), invade, run, idx, inv)
			return
		end
	end
end

------------------------------------------------------------------ Dirk's room (server/DirkRoom): what can be done there between fights
local function roomOpen(run) -- the fight is over, or this is a rest: the prompts come on
	local room = run.floor and run.floor.room
	if not room then return end
	for _, k in { "send", "cal", "off" } do room[k].Enabled = true end
end
local function furnish(run)
	local room, sent, bumped = run.floor.room, {}, false
	if not room then return end
	for _, k in { "send", "cal", "off" } do room[k].Enabled = false end
	local function here(pl) return Runs.get(pl) == run end
	room.send.Triggered:Connect(function(pl) -- one boon each, each time you're here
		local p = Data.get(pl)
		if not here(pl) or not p then return end
		if sent[pl] then return Data.toast(pl, "It isn't a microwave. One thing at a time.", "E81414") end
		if p.Grist < Bots.BOON_COST then return Data.toast(pl, "Sending for a boon takes " .. Bots.BOON_COST .. " grist.", "E81414") end
		sent[pl] = true
		Data.addGrist(pl, -Bots.BOON_COST)
		Combat.fx("burst", { pos = room.send.Parent.Position, radius = 7, color = "FF3A3A" })
		offerBoon(pl)
	end)
	room.cal.Triggered:Connect(function(pl) -- the room's secret
		local p = Data.get(pl)
		if not here(pl) or not p or bumped then return end
		bumped = true
		if not p.Secrets.calbump then
			p.Secrets.calbump = true
			Data.addGrist(pl, 413)
			Data.toast(pl, "He held his fist out first. +413 grist", "F2740A")
		end
		run.calComes, run.invaded = true, false
		for _, o in members(run) do Data.toast(o, "LIL CAL is coming with you.", "FF5A5A") end
	end)
	room.off.Triggered:Connect(function(pl) -- stop while you're ahead; whoever is left goes on
		if not here(pl) then return end
		run.players[pl] = nil
		sendResults(run, pl, true)
		toLobby(pl)
		if count(run) == 0 then endRun(run) else hud(run) end
	end)
end

local function loadFloor(run, idx)
	clearFloor(run)
	local plan = run.bots and run.bots.plan
	if plan then run.floors[idx] = plan.fid end
	run.floorIdx, run.fid = idx, run.floors[idx]
	run.gateOpen, run.mult, run.progress, run.target, run.pylons, run.boss = false, 1, 0, nil, nil, nil
	run.invader, run.gateFrom = nil, 0
	run.floorStart, run.kills, run.gristTotal = now(), 0, 0
	run.lastSpawn, run.lastGust, run.lastLava = 0, now(), 0
	local f = Content.floors[run.fid]
	run.floor = World.buildFloor(run.fid, run.origin, run.rng)
	furnish(run)
	local n = count(run)
	for _, pl in members(run) do
		pl:SetAttribute("Floor", run.fid)
		Combat.state(pl).dawnUsed = nil
		local p = Data.get(pl)
		if p and run.bots then p.Bots.reached = math.max(p.Bots.reached or 0, run.bots.room) elseif p then Social.reached(p, run.depth, idx, #run.floors) end -- how far they have ever been
	end
	task.delay(0.6, function() -- give the new floor a moment to replicate before anyone lands on it
		if run.floorIdx ~= idx or not runs[run.id] then return end
		for i, pl in members(run) do placeAtSpawn(run, pl, i, idx == 1 and 6.2 or nil) end -- the first landing also introduces the player
	end)

	local obj
	local boss = plan and plan.boss
	if not plan and run.fid == "battlefield" then boss = run.rng:NextNumber() < 0.2 and "jacknoir" or "blackking" end
	if run.test and run.test.boss and idx == #run.floors then boss = run.test.boss end
	if boss then
		obj = "boss"
		local id, d = boss, level(run)
		local own = plan and Bots.BOSS_HP * plan.weight / Content.enemies[id].hp or 1 -- PvBots brings bosses of every size: all are measured against the room
		run.objText = string.format(plan and plan.kind == "rap" and "Win the rap-off against %s" or Content.objectives.boss, Content.enemies[id].name)
		if run.floor.room then run.floor.room.tv("RAP-OFF!", "SQUAREWAVE vs EVERYBODY", "F2740A") end
		task.delay(4.8, function() -- after the arrival flyover, so the boss gets its own entrance
			if run.floorIdx ~= idx or not runs[run.id] then return end
			run.boss = Enemies.spawn(id, CFrame.new(run.origin + V(0, 6, run.floor.room and -14 or -30)) * CFrame.Angles(0, math.pi, 0), run.id, -- facing the party
				{ floor = run.origin, hpScale = (1 + 0.6 * (n - 1)) * d.hp * own, dmgScale = (1 + 0.1 * (n - 1)) * d.dmg * (run.ease and run.ease.dmg or 1), grist = Content.grist[16] })
			record(members(run), run.boss, "seen")
			local i = 0
			for pl in run.players do -- after the boss intro, one at a time
				task.delay(4 + i * 1.8, Pester.say, pl, "boss", true)
				i += 1
			end
		end)
	elseif plan and plan.kind == "rest" then
		obj = "rest"
		run.objText = "Catch your breath. The gate goes on from here"
		run.lives = math.min(run.lives + 1, run.livesMax)
		run.invaded = false -- somebody may turn up in the next set of rooms too
		run.gateOpen, run.gatePos, run.gateFrom = true, run.origin, now() + 4 -- everyone is still standing on the last room's gate, which was right here
		World.spirograph(run.origin + V(0, 3, 0), { 3, 5 }, run.floor.model, "F2740A")
		run.floor.room.tv(run.bots.cleared .. " ROOMS", "DOWN. HARDER FROM HERE.", "2A9CF4")
		roomOpen(run)
		for _, pl in members(run) do
			Data.refreshBody(pl, true)
			Data.toast(pl, "You can rest here. Dream selves: " .. run.lives, "B07AFF")
			task.spawn(Data.save, pl)
		end
	elseif run.test and run.test.look then
		obj = "look"
		run.objText = "Look around. Nobody is here but you"
	elseif run.fid == "dreambubble" then
		obj = "memories"
	else
		obj = ({ "slay", "harvest", "gate" })[run.rng:NextInteger(1, 3)]
		local bro = run.fid == "daveapt" and Research.sentFor(members(run), "bro") -- somebody is following his file
		Events.plan(run, bro and "guardian")
		rollInvasion(run, idx)
	end
	run.obj = obj
	if obj == "slay" then
		run.target = 10 + 4 * n
		run.objText = string.format(Content.objectives.slay, run.target)
	elseif obj == "harvest" then
		run.target = 100 + 40 * n
		run.objText = string.format(Content.objectives.harvest, run.target)
	elseif obj == "gate" or obj == "memories" then
		run.pylons, run.target = {}, 3
		run.objText = string.format(Content.objectives[obj], 3)
		for i = 1, 3 do
			local a = i / 3 * math.pi * 2 + run.rng:NextNumber(-0.4, 0.4)
			local pos = run.origin + V(math.cos(a) * 55, 0, math.sin(a) * 55)
			World.pylon(pos, run.floor.model, obj == "memories" and "FFD6E8" or "9FD8FF")
			table.insert(run.pylons, { pos = pos, charge = 0 })
		end
	end
	Research.furnish(run)
	for _, pl in members(run) do
		Net.FX:FireClient(pl, "floorcard", { name = f.name, idx = run.bots and run.bots.room or idx, total = not run.bots and #run.floors or nil, rest = obj == "rest", foe = boss or nil, objective = run.objText,
			on = Events.card(run), origin = run.origin, spawn = run.floor.spawn })
	end
	hud(run)
end

local function begin(list, extra) -- everything a session and a PvBots run have in common
	if not extra.test then for _, pl in list do Data.shield(pl, false) end end -- this one counts, so an owner who was testing plays it on their own save (server/OwnerActs)
	nextId += 1
	local slot = 1
	while slots[slot] do slot += 1 end
	slots[slot] = true
	local run = { depth = 1, id = "run" .. nextId, slot = slot, origin = V(slot * 800, 0, 4000), players = {}, rng = Random.new(),
		floors = {}, lives = #list + 1, livesMax = #list + 1, orbs = {}, orbN = 0, startT = now(), roster = {}, record = {} }
	for k, v in extra do run[k] = v end
	if not extra.bots and not extra.test then
		local profiles = {}
		for _, pl in list do table.insert(profiles, Data.get(pl)) end
		run.ease = Progress.ease(run.depth, profiles)
		if run.ease then run.lives += run.ease.lives run.livesMax = run.lives end
	end
	for _, pl in list do
		run.roster[pl] = true -- unlike players, keeps whoever falls along the way
		Data.newTally(pl)
		run.players[pl] = true
		pl:SetAttribute("Run", run.id)
		pl:SetAttribute("Won", nil)
		Research.tell("arm", pl) -- the heirloom they carry (server/Archive) and the trinkets they wear (server/Cards)
		Data.refreshBody(pl, true)
		offers[pl] = { queue = {}, rerolls = Data.mod(pl, "reroll") }
	end
	runs[run.id] = run
	loadFloor(run, 1)
	run.calm = now() + 16.5
	task.delay(6.2, function() -- a first boon to build on, once the arrival flyover is done
		for _, pl in members(run) do offerBoon(pl) end
	end)
end

Events.api.offer, Events.api.hud, Events.api.spot, Events.api.foe, Events.api.members, Events.api.scale, Events.api.invade = offerBoon, hud, clearSpot, spawnUnderling, members, scale, invade
function Events.api.rich(pl) offerBoon(pl, true) end
function Events.api.seen(run, e) record(members(run), e, "seen") end
function Events.api.drop(run, pos, amount, grist) -- grist on the floor, for whoever gets there
	run.orbN += 1
	local id = run.id .. ":" .. run.orbN
	amount = math.floor(amount * run.mult * level(run).grist + 0.5)
	run.orbs[id] = { pos = pos, amount = amount }
	for _, pl in members(run) do Net.FX:FireClient(pl, "grist", { id = id, pos = pos, amount = amount, color = grist[2] }) end
end

function Runs.startBots(list) begin(list, { bots = Bots.start() }) end
-- An owner's test session (server/Owner, which puts their test shield up first): one player, on this floor and one more after it. test: { boss: who is
-- waiting on the last floor, look: nobody is, event and twist: what is going on on the first }
function Runs.startTest(pl, fid, test)
	begin({ pl }, { depth = 1, floors = (test.boss or test.look) and { fid } or { fid, "battlefield" }, test = test, force = (test.event or test.twist) and { test.event, test.twist } or nil })
end

local function start(list)
	local rng = Random.new()
	local lands = table.clone(Content.lands)
	table.move(Content.between, 1, #Content.between, #lands + 1, lands)
	for i = #lands, 2, -1 do
		local j = rng:NextInteger(1, i)
		lands[i], lands[j] = lands[j], lands[i]
	end
	local floors = { lands[1], lands[2], lands[3], "battlefield" }
	if rng:NextNumber() < 0.2 then floors[2] = "dreambubble" end
	-- One roll for a route: a party member's own kid's route if anyone's playing one, else any route at the lower odds.
	local all, homes = {}, {}
	for _, route in Content.routes do
		table.insert(all, route)
		for _, pl in list do
			local id = pl.Character and pl.Character:GetAttribute("CharId")
			if id and (Content.kin[id] or id) == route.kid then table.insert(homes, route) break end
		end
	end
	local pool = #homes > 0 and homes or all
	local route = pool[rng:NextInteger(1, math.max(#pool, 1))]
	if route and rng:NextNumber() < (#homes > 0 and route.chance or route.anyone) then floors = table.clone(route.floors) end
	floors = Research.route(list, floors) or floors -- somebody is following a character's file: that is where this goes
	local depth = Progress.MAX_DEPTH -- a party plays at the depth of whoever picked the gentlest one
	for _, pl in list do
		local p = Data.real(pl)
		depth = math.min(depth, p and p.PickDepth or 1)
	end
	begin(list, { depth = depth, floors = floors })
end

local function sweep(run) -- the rest fall with their boss, so nobody gets hurt behind the results screen
	for e in Combat.enemies do
		if e.runId == run.id then
			e.alive = false
			Combat.enemies[e] = nil
			Combat.fx("death", { pos = e.root.Position, color = e.color, model = e.model })
			task.delay(0.5, e.model.Destroy, e.model)
		end
	end
end

local function bossDown(run) -- PvBots: the run goes on through the gate
	sweep(run)
	for _, pl in members(run) do
		local p = Data.get(pl)
		if p and run.boss.id == "blackking" then
			p.KingDefeated = true
			Data.checkUnlocks(pl)
		end
	end
	if run.floor.room then run.floor.room.tv("YOU WIN", "THE GATE IS OPEN. GO SEE WHAT ELSE IS OUT THERE.", "3E9A1E") end
	openGate(run)
	roomOpen(run)
end

local function victory(run)
	local king = run.boss and run.boss.id == "blackking"
	run.opened, run.won = {}, true
	for _, pl in members(run) do pl:SetAttribute("Won", true) end -- nothing more can hurt them (Combat.damagePlayer): somebody who fell in the same instant as the King was told they had lost
	sweep(run)
	Research.cleared(run)
	for _, pl in members(run) do
		local p = Data.get(pl)
		if p then
			p.Clears.battlefield = (p.Clears.battlefield or 0) + 1
			if king then p.KingDefeated = true end
			Social.reached(p, run.depth, #run.floors, #run.floors, true)
			if run.depth == p.Depth and p.Depth < Progress.MAX_DEPTH then
				p.Depth += 1
				if not run.ease then p.PickDepth = p.Depth end -- after a gentle one, going deeper is up to them
				run.opened[pl] = p.Depth
			end
			Data.bump(pl, "wins")
			if #members(run) > 1 then Data.bump(pl, "together") end
			if Content.grade(true, math.floor(now() - run.startT), Data.tally(pl).falls) == "S" then Data.bump(pl, "sgrades") end
			Data.checkUnlocks(pl)
		end
		Data.earn(pl, (king and 500 or 800) * Progress.depth(run.depth).grist)
		Data.addXP(pl, 500)
		if offers[pl] then offers[pl].queue = {} pushOffer(pl) end -- nothing left to spend a boon on
		sendResults(run, pl, true)
		task.spawn(Data.save, pl)
	end
	task.delay(25, function() -- the results screen has its own return button; this catches whoever is away
		if runs[run.id] then endRun(run) end
	end)
end

local function nextFloor(run)
	if run.bots then -- the room was counted when its gate opened (clearRoom)
		local kids = {}
		for _, pl in members(run) do table.insert(kids, pl.Character and pl.Character:GetAttribute("CharId")) end
		Bots.advance(run.rng, run.bots, kids)
		return loadFloor(run, run.floorIdx + 1)
	end
	for _, pl in members(run) do
		local p = Data.get(pl)
		if p then
			p.FloorsCleared += 1
			p.Clears[run.fid] = (p.Clears[run.fid] or 0) + 1
			Data.bump(pl, "floors")
			Data.checkUnlocks(pl)
		end
		Data.earn(pl, 60 * run.floorIdx * Progress.depth(run.depth).grist)
		Data.addXP(pl, 80 * run.floorIdx)
		Research.check(pl)
	end
	loadFloor(run, run.floorIdx + 1)
end

Enemies.onKilled = function(e)
	local run = runs[e.runId]
	if not run then -- the village's imps and the rooftop drill
		if e.lastAttacker then record({ e.lastAttacker }, e, "beaten") Research.foe({ e.lastAttacker }, e) end
		return
	end
	run.kills += 1
	Research.killed(run, e, e.lastAttacker)
	record(members(run), e, "beaten")
	if not e.invasion then Research.foe(members(run), e) end -- before a victory clears away what the fight cost
	if e.lastAttacker then
		Boons.beaten(e.lastAttacker, e)
		local p = Data.get(e.lastAttacker)
		if p then
			p.Kills += 1
			Data.bump(e.lastAttacker, "kills")
			Pester.kill(e.lastAttacker)
		end
		Data.tally(e.lastAttacker, "kills", 1)
	end
	if e.prime then
		for _, pl in members(run) do
			Data.bump(pl, "primes")
			offerBoon(pl)
		end
	end
	Events.killed(run, e)
	local drops = e.def.boss and 6 or (e.prime and 4 or 1)
	for _ = 1, drops do
		run.orbN += 1
		local id = run.id .. ":" .. run.orbN
		local pos = e.root.Position + V(run.rng:NextNumber(-3, 3), 0, run.rng:NextNumber(-3, 3))
		local amount = math.floor(e.def.grist * (e.prime and 5 or 1) / drops * run.mult * (e.worth or 1) * level(run).grist + 0.5)
		run.orbs[id] = { pos = pos, amount = math.max(1, amount) }
		for _, pl in members(run) do
			Net.FX:FireClient(pl, "grist", { id = id, pos = pos, amount = amount, color = e.grist[2] })
		end
	end
	for _, pl in members(run) do Data.addXP(pl, e.def.grist * 1.5) end
	if run.obj == "slay" then run.progress = run.kills end
	if e == run.boss then if run.bots then bossDown(run) else victory(run) end end
	if e.invasion and not (e.mate and e.mate.alive) then -- a pair goes together
		run.invader = nil
		if e.invasion.done then e.invasion.done() end
		for _, pl in members(run) do
			Data.addXP(pl, 300)
			if discover(pl, e.invasion, "beaten") then
				Data.toast(pl, "DISCOVERY · " .. (e.invasion.both or e.def.name) .. " turned up uninvited, and you sent " .. (e.invasion.whom or e.invasion.both and "them" or "him") .. " packing.", "FFD700")
			end
			local p = Data.get(pl)
			if p and e.id == "lilcal" and p.Discoveries.lilcal.beaten == CAL_WINS then -- players who found him in the lobby get the scene too
				p.Comps.lilcal = true
				Net.FX:FireClient(pl, "calReveal", {})
				Combat.state(pl).iframe = os.clock() + 11 -- the scene covers the screen
				Data.push(pl)
				task.spawn(Data.save, pl)
			end
		end
	end
	if e.invasion then Research.foe(members(run), e) end
	hud(run)
end

function Runs.onDeath(pl)
	local run = Runs.get(pl)
	if not run or run.won then return end
	Data.tally(pl, "falls", 1)
	Research.count(pl, "falls", 1)
	if run.lives > 0 then
		run.lives -= 1
		Data.toast(pl, "You wake as your dream self. Dream selves left: " .. run.lives, "B07AFF")
	else
		run.players[pl] = nil
		endBoons(pl)
		pl:SetAttribute("Run", nil)
		pl:SetAttribute("Floor", nil)
		Net.State:FireClient(pl, "hud", { clear = true })
		sendResults(run, pl, false)
		if count(run) == 0 then endRun(run) end
	end
	hud(run)
end

function Runs.leave(pl)
	local run = Runs.get(pl)
	if not run then return end
	run.players[pl] = nil
	toLobby(pl)
	if count(run) == 0 then endRun(run) end
end

function Runs.finish(run) endRun(run) end -- everybody in it back to the lobby, now (server/Owner)

function Runs.devSkip(pl) -- Studio-only testing shortcut: jump to the final floor; again there, weaken the boss
	local run = Runs.get(pl)
	if not run then return end
	if run.boss and run.boss.alive then
		run.boss.hum.Health = math.min(run.boss.hum.Health, run.boss.hum.MaxHealth * 0.05)
	elseif run.bots then
		repeat Bots.advance(run.rng, run.bots, {}) until run.bots.plan.kind == "boss"
		loadFloor(run, run.floorIdx + 1)
	elseif run.floorIdx ~= #run.floors then
		loadFloor(run, #run.floors)
	end
end

function Runs.devNext(pl) -- Studio-only: straight to the next floor of the route, to look at it
	local run = Runs.get(pl)
	if run and run.bots then nextFloor(run) elseif run and run.floorIdx < #run.floors then loadFloor(run, run.floorIdx + 1) else return end
	return true
end

function Runs.devInvade(pl, id) -- Studio-only: an invasion (the first, or the one with this id), now, on this floor
	local run = Runs.get(pl)
	if not run or run.obj == "boss" or run.obj == "rest" then return end
	for _, inv in Content.invasions do
		if inv.id == (id or Content.invasions[1].id) then
			run.invaded = true
			invade(run, run.floorIdx, inv)
		end
	end
end

function Runs.devPrime(pl) -- Studio-only: a Prime right now
	local run = Runs.get(pl)
	if not run then return end
	local e = spawnUnderling(run, "imp", true)
	e.hum.Health = 1
end

function Runs.enterGate(pl)
	if Runs.get(pl) or not pl.Character then return end
	Place(pl.Character, CFrame.new(Content.GATE_PAD + V(0, 4, 0)))
end

Players.PlayerRemoving:Connect(function(pl)
	local run = Runs.get(pl)
	if run then
		run.players[pl] = nil
		if count(run) == 0 then endRun(run) end
	end
end)

------------------------------------------------------------------ floor loop
-- Sessions start from the lobby gates (server/Pvp, mode "session"), which hold the queue.
Runs.startParty = start

-- The first floor waits while anybody still has their first boon to pick (ten seconds at the most): they used to be hit from behind the cards.
local function choosing(run, list, t)
	if not run.calm or t >= run.calm then return false end
	if t < run.calm - 10 then return true end
	for _, pl in list do if offers[pl] and #offers[pl].queue > 0 then return true end end
	run.calm = nil
	return false
end

task.spawn(function()
	while true do
		task.wait(0.25)
		local t = now()
		for _, run in runs do
			if not run.floor or run.obj == "look" then continue end
			local list = members(run)
			local n = #list
			for _, pl in list do Boons.tick(pl, run.gateOpen) end
			-- grist pickup
			for id, orb in run.orbs do
				for _, pl in list do
					local r = Combat.rootOf(pl)
					if r and (r.Position - orb.pos).Magnitude <= math.max(CS.pickupRadius(pl), run.obj == "harvest" and 16 or 0) then -- somebody who fights from afar leaves it lying all over the place
						run.orbs[id] = nil
						Data.earn(pl, orb.amount)
						Events.picked(run)
						run.gristTotal += orb.amount
						for _, o in list do Net.FX:FireClient(o, "gristpick", { id = id, player = pl }) end
						break
					end
				end
			end
			if run.obj == "harvest" then run.progress = run.gristTotal end
			-- pylons / memory fragments
			if run.pylons then
				for _, py in run.pylons do
					if py.done then continue end
					for _, pl in list do
						local r = Combat.rootOf(pl)
						if r and (r.Position - py.pos).Magnitude < 8 then
							py.charge += run.obj == "memories" and 3 or 0.25
							break
						end
					end
					if py.charge >= 3 then
						py.done = true
						run.progress += 1
						Combat.fx("burst", { pos = py.pos + V(0, 2, 0), radius = 12, color = "9FD8FF" })
						if run.obj == "memories" then
							for _, pl in list do
								Data.addGrist(pl, 50)
								Data.toast(pl, "A memory drifts past: a session that never made it this far.", "FFD6E8")
							end
						end
						hud(run)
					end
				end
			end
			if not run.gateOpen and run.target and run.progress >= run.target then openGate(run) end
			-- keep pressure on until the objective is met
			if (not run.gateOpen or Events.staying(run)) and run.obj ~= "memories" and run.obj ~= "boss" and t - run.lastSpawn > 1.2 and not choosing(run, list, t) then
				local alive = 0
				for e in Combat.enemies do if e.runId == run.id then alive += 1 end end
				if alive < math.floor(math.min(12, 4 + 2 * n) * Events.crowd(run)) then
					run.lastSpawn = t
					spawnUnderling(run)
				end
			end
			Events.tick(run, t, list)
			-- land mechanics
			local f = Content.floors[run.fid]
			if f.mechanic == "gust" and t - run.lastGust > 9 then
				run.lastGust = t
				local a = run.rng:NextNumber(0, math.pi * 2)
				local dir = V(math.cos(a), 0, math.sin(a))
				for _, pl in list do Net.FX:FireClient(pl, "gust", { dir = dir }) end
				for e in Combat.enemies do
					if e.runId == run.id and not e.def.boss then e.root.AssemblyLinearVelocity = dir * 45 + V(0, 10, 0) end
				end
			elseif f.mechanic == "lava" and t - run.lastLava > 0.5 then
				run.lastLava = t
				for _, pl in list do
					local r = Combat.rootOf(pl)
					if r then
						for _, pool in run.floor.lava do
							local d = r.Position - pool.pos
							if V(d.X, 0, d.Z).Magnitude < pool.r and d.Y < 6 then Combat.damagePlayer(pl, 6) end
						end
					end
				end
			elseif f.mechanic == "rain" then
				for _, pl in list do
					local r = Combat.rootOf(pl)
					if r then
						for _, lp in run.floor.lights do
							if (r.Position - lp).Magnitude < 18 then
								local st = Combat.state(pl)
								local b = st.buffs.dmg
								if not b or b.untilT < t or b.mult <= 1.15 then st.buffs.dmg = { mult = 1.15, untilT = t + 0.5 } end
								break
							end
						end
					end
				end
			end
			-- return gate
			if run.gateOpen and t >= run.gateFrom then
				for _, pl in list do
					local r = Combat.rootOf(pl)
					if r and (r.Position - run.gatePos).Magnitude < 8 then
						nextFloor(run)
						break
					end
				end
			end
		end
	end
end)

return Runs
