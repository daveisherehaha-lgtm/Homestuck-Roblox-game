--[[ Strife: player against player, and the lobby gates every mode starts from. The first player on a gate hosts it and picks the
mode; whoever joins plays that. Someone who doesn't want to stand and wait can look for a strife while they walk around (Pvp.seek):
when enough people want the same one, they are all brought to one gate.
A match gets a place of its own (World.buildFloor) far from the sessions, gives everyone the same health, and ends when one
side is left standing; past the clock everyone loses health until that happens. The rules and the pay are in shared/Duels. Each fighter is entered in Combat.enemies as a `pvp` target, so every existing attack can reach
them; Combat.foe keeps hits inside the match and off teammates. A KO is final: the fallen wake in the lobby, and everyone
gets the results when the match ends. Rewards are paid once, here, by the server. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Combat = require(script.Parent.Combat)
local B = require(Shared.Builders)
local Duels = require(Shared.Duels)

local Pvp = {}
Pvp.HP = Duels.HP
-- Every mode a lobby gate can start. Strife modes (teams) need every seat filled; the rest go with whoever is on
-- the pad (min), and their start is set by Main (Pvp.setStart), since those places live in other modules.
Pvp.MODES = {
	session = { size = 4, min = 1, wait = 20, name = "SBURB SESSION", sub = "STORY · CO-OP 1-4", color = "9FD8FF" },
	pvbots = { size = 4, min = 1, wait = 15, name = "PVBOTS", sub = "ENDLESS · 1-4", color = "F2740A" }, -- server/Runs, run.bots
	adventure = { size = 4, min = 1, wait = 10, name = "ADVENTURE", sub = "THE LANDS · 1-4", color = "7FB2FF" },
	dreams = { size = 4, min = 1, wait = 10, name = "DREAM BUBBLES", sub = "SOCIAL · 1-4", color = "D9B8FF" },
	training = { size = 4, min = 1, wait = 10, name = "ROOFTOP TRAINING", sub = "DRILLS · XP · 1-4", color = "FF8A3C" },
	duel = { size = 2, teams = 2, wait = 8, name = "1 V 1", sub = "STRIFE · 2", color = "A6FF45" },
	team = { size = 4, teams = 2, wait = 8, name = "2 V 2", sub = "STRIFE · 4", color = "39E0E0" },
	ffa3 = { size = 3, teams = 3, wait = 8, name = "FREE FOR ALL · 3", sub = "STRIFE · 3", color = "FFC94D" },
	ffa = { size = 4, teams = 4, wait = 8, name = "FREE FOR ALL · 4", sub = "STRIFE · 4", color = "FF5A5A" },
}
local ORDER = { "session", "pvbots", "adventure", "dreams", "training", "duel", "team", "ffa3", "ffa" } -- the host's menu
local PAD_R = 5
function Pvp.setStart(id, fn) Pvp.MODES[id].start = fn end

local V = Vector3.new
local function now() return os.clock() end
local matches, slots, nextId = {}, {}, 0
Pvp.matches = matches -- read-only outside this file (test scripts)

local function inMatch(pl) return pl:GetAttribute("Match") ~= nil end
Pvp.inMatch = inMatch

local function teamsLeft(m)
	local left = {}
	for _, e in m.entries do
		if e.alive then left[e.team] = true end
	end
	local n, last = 0, nil
	for t in left do n, last = n + 1, t end
	return n, last
end

------------------------------------------------------------------ spectating: the KO'd keep watching, and anyone in the lobby can join them
local function fighters(m)
	local list = {}
	for pl, e in m.entries do if e.alive and pl.Parent then table.insert(list, pl) end end
	return list
end
local function watch(pl, m)
	pl:SetAttribute("Watch", m and m.id or nil) -- client/Spectate moves the camera; the player stays where they are
	if not m then pl.ReplicationFocus = nil return end
	if m.card then Net.State:FireClient(pl, "strife", m.card) end -- who is fighting, and until when (client/Duel)
	local f = fighters(m)[1]
	pl.ReplicationFocus = f and Combat.rootOf(f) or m.floor.model.PrimaryPart -- with streaming on, the arena has to come to them
end
function Pvp.unwatch(pl) if pl:GetAttribute("Watch") then watch(pl, nil) end return true end
function Pvp.watch(pl) -- the lobby's SPECTATE post: the match with the most fighters still standing
	if inMatch(pl) or pl:GetAttribute("Run") or pl:GetAttribute("Safe") then return end
	if pl:GetAttribute("Watch") then return watch(pl, nil) end
	local best, n = nil, 0
	for _, m in matches do
		local k = #fighters(m)
		if not m.over and k > n then best, n = m, k end
	end
	if not best then return Data.toast(pl, "NOBODY IS FIGHTING RIGHT NOW.", "FF5A5A") end
	watch(pl, best)
	Data.toast(pl, "WATCHING " .. best.def.name .. " · PRESS SPECTATE AGAIN TO STOP", best.def.color)
end
task.spawn(function() -- keep each watcher's streaming focus on someone still standing
	while true do
		task.wait(1)
		for _, pl in Players:GetPlayers() do
			local m = matches[pl:GetAttribute("Watch") or ""]
			if pl:GetAttribute("Watch") and not m then watch(pl, nil) elseif m then
				local focus = pl.ReplicationFocus
				local owner = focus and Players:GetPlayerFromCharacter(focus.Parent)
				if not (owner and m.entries[owner] and m.entries[owner].alive) then watch(pl, m) end
			end
		end
	end
end)

local function toLobby(pl)
	pl:SetAttribute("Match", nil)
	pl:SetAttribute("Team", nil)
	pl:SetAttribute("Floor", nil)
	Combat.reset(pl)
	if pl.Character then
		local ff = pl.Character:FindFirstChildOfClass("ForceField")
		if ff then ff:Destroy() end
		Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN))
		Data.refreshBody(pl, true)
	end
end

local GRADE = { "S", "B", "C", "F" }
local function record(pl, win, mode) -- the strife record, in profile.Stats: fought, won (and in which mode), in a row, the most in a row
	local p = Data.get(pl)
	if not p then return nil end
	local s = p.Stats
	s.pvpstreak = win and (s.pvpstreak or 0) + 1 or 0
	s.pvpbest = math.max(s.pvpbest or 0, s.pvpstreak)
	Data.bump(pl, "pvp")
	if win then
		Data.bump(pl, "pvpwins")
		Data.bump(pl, "won_" .. mode)
	end
	return s
end
local function finish(m, winner)
	if m.over then return end -- paid exactly once
	m.over = true
	local secs = math.max(0, math.floor(now() - m.startT))
	local party, dealt = {}, 0
	for pl in m.roster do
		local t = pl.Parent and Data.tally(pl)
		if t then table.insert(party, { player = pl, kills = t.kills, dmg = t.dmg }) dealt += t.dmg end
	end
	table.sort(party, function(a, b) return a.dmg > b.dmg end)
	for _, pl in Players:GetPlayers() do
		if pl:GetAttribute("Watch") == m.id then task.delay(4.2, function() if pl:GetAttribute("Watch") == m.id then watch(pl, nil) end end) end
	end
	local again = Pvp.offer(m)
	for pl, e in m.entries do
		if not pl.Parent or e.left then continue end -- whoever walked out has already taken the loss, and isn't paid for it
		local win = e.team == winner
		local s, kos = record(pl, win, m.mode), Data.tally(pl).kills
		local grist, xp = Duels.pay(m.def.size, m.def.teams, win and 1 or m.place[pl] or 2, kos, s and s.pvpstreak or 0, m.sudden or dealt >= Duels.HP * 0.4)
		if kos > 0 then Data.bump(pl, "pvpkos", kos) end
		if Pvp.finished then Pvp.finished(pl, win, secs, Data.tally(pl).dmg) end -- set by server/Mastery
		Data.addGrist(pl, grist)
		Data.addXP(pl, xp)
		e.alive = false
		Combat.enemies[e] = nil
		local place = win and 1 or (m.place[pl] or 2)
		Net.FX:FireClient(pl, "results", { pvp = true, mode = m.def.name, win = win, seconds = secs, floors = place, total = m.def.size,
			grade = win and "A" or GRADE[math.min(place, 4)], depth = 0, me = table.clone(Data.tally(pl)), party = party, again = again,
			record = s and { wins = s.pvpwins or 0, losses = (s.pvp or 0) - (s.pvpwins or 0), streak = s.pvpstreak or 0, best = s.pvpbest or 0 } })
		if inMatch(pl) then task.delay(win and 4.2 or 1.8, toLobby, pl) end -- after the victory cinematic, like a session
	end
	task.delay(5, function()
		m.floor.model:Destroy()
		slots[m.slot] = nil
		matches[m.id] = nil
	end)
end

local function knockOut(m, pl, left)
	local e = m.entries[pl]
	if not e or not e.alive or m.over then return end
	e.alive = false
	Combat.enemies[e] = nil
	if left then
		e.left = true
		record(pl, false, m.mode)
	end
	m.out += 1
	m.place[pl] = m.def.size - m.out + 1
	local by = e.lastAttacker
	if by and by.Parent and by ~= pl then Data.tally(by, "kills", 1) end
	local text = left and (pl.DisplayName .. " left the strife.") or ((by and by ~= pl) and (by.DisplayName .. " KO'd " .. pl.DisplayName) or (pl.DisplayName .. " is out"))
	for o in m.entries do
		if o.Parent then Data.toast(o, text:upper(), m.def.color) end
	end
	if not left then -- the fallen watch the lobby, not the arena; their results come with everyone's
		pl:SetAttribute("Match", nil)
		pl:SetAttribute("Team", nil)
		pl:SetAttribute("Floor", nil)
	end
	local n, last = teamsLeft(m)
	if n <= 1 then finish(m, last) elseif not left and pl.Parent then watch(pl, m) end -- the fallen watch the rest
end

local function enter(m, pl, team, cf)
	local char = pl.Character
	local root, hum = Combat.rootOf(pl)
	if not root then return end
	local ff = Instance.new("ForceField") -- nobody can be hit before the count of three
	ff.Parent = char
	task.delay(4, ff.Destroy, ff)
	Place(char, cf)
	hum.MaxHealth, hum.Health = Pvp.HP, Pvp.HP
	local e = { pvp = true, dummy = true, player = pl, match = m.id, team = team, alive = true, root = root, hum = hum, model = char,
		radius = 1.5, def = { boss = true, name = pl.DisplayName }, stunUntil = 0, color = pl:GetAttribute("TextColor") }
	m.entries[pl] = e
	Combat.enemies[e] = true
	hum.Died:Once(function() knockOut(m, pl) end)
end

local lastLand
local function start(mode, list)
	local def = Pvp.MODES[mode]
	nextId += 1
	local slot = 1
	while slots[slot] do slot += 1 end
	slots[slot] = true
	local rng = Random.new()
	local land = Duels.arena(rng, def.size, lastLand)
	lastLand = land
	local origin = V(slot * 800, 0, -6000)
	local m = { id = "pvp" .. nextId, slot = slot, def = def, mode = mode, land = land, list = table.clone(list), entries = {}, roster = {}, place = {}, out = 0, startT = now() + 4,
		floor = World.buildFloor(land, origin, rng, true) }
	matches[m.id] = m
	local skill = {}
	for _, pl in list do local p = Data.get(pl) skill[pl] = p and Duels.skill(p.Stats) or 0 end
	local teams = Duels.teams(list, skill, def.teams, Pvp.together)
	m.card = { id = m.id, mode = def.name, ends = workspace:GetServerTimeNow() + 4.6 + Duels.CLOCK[def.size], length = Duels.CLOCK[def.size], teams = def.teams < def.size, fighters = {} }
	for _, pl in list do table.insert(m.card.fighters, { player = pl, team = teams[pl] }) end
	for _, pl in list do
		local team = teams[pl]
		m.roster[pl] = true
		Pvp.unwatch(pl)
		Pvp.seek(pl, nil)
		Data.newTally(pl)
		Combat.reset(pl)
		pl:SetAttribute("Match", m.id)
		pl:SetAttribute("Team", team)
		pl:SetAttribute("Floor", land)
		Net.State:FireClient(pl, "hud", { clear = true })
		Net.State:FireClient(pl, "strife", m.card)
	end
	local ring, beside = Duels.RING[land] or 42, {}
	task.delay(0.6, function() -- let the floor replicate before anyone lands on it
		for _, pl in list do
			local team = pl:GetAttribute("Team")
			if pl.Parent and team then
				local a = (team - 1) / def.teams * math.pi * 2
				beside[team] = (beside[team] or 0) + 1
				local side = def.teams < def.size and (beside[team] == 1 and -4 or 4) or 0 -- 2 v 2: partners stand together
				local at = origin + V(math.sin(a) * ring, 4, math.cos(a) * ring)
				local cf = CFrame.lookAt(at, V(origin.X, at.Y, origin.Z)) * CFrame.new(side, 0, 0)
				enter(m, pl, team, cf)
				Net.FX:FireClient(pl, "pvpstart", { mode = def.name, land = Content.floors[land].name, color = def.color, team = def.teams < def.size and team or nil })
			end
		end
		local n, last = teamsLeft(m) -- someone left during the drop
		if n <= 1 then return finish(m, last) end
		while not m.over do -- the clock
			task.wait(1)
			local over = workspace:GetServerTimeNow() - m.card.ends
			if over < 0 or m.over then continue end
			if not m.sudden then
				m.sudden = true
				for pl in m.entries do if pl.Parent then Net.FX:FireClient(pl, "sudden", { color = def.color }) end end
			end
			for _, e in table.clone(m.entries) do
				if e.alive and not m.over then e.hum:TakeDamage(Duels.drain(over)) end
			end
		end
	end)
end

------------------------------------------------------------------ again? (the results page)
local offers = {} -- [player] = { mode, list, yes = { [player] = true }, untilT }
function Pvp.offer(m) -- everyone from a match that has just ended, if they are all still here
	for _, pl in m.list do
		if not pl.Parent or m.entries[pl] and m.entries[pl].left then return nil end
	end
	local o = { mode = m.mode, list = m.list, yes = {}, untilT = now() + 45 }
	for _, pl in m.list do offers[pl] = o end
	return #m.list
end
function Pvp.rematch(pl)
	local o = offers[pl]
	if not o or now() > o.untilT then return false, "The others have moved on." end
	if o.going then return true end
	local n = 0
	for _, other in o.list do
		if not other.Parent or offers[other] ~= o or other:GetAttribute("Run") then return false, "The others have moved on." end
		if other == pl then o.yes[pl] = true end
		if o.yes[other] then n += 1 end
	end
	for _, other in o.list do
		Net.State:FireClient(other, "rematch", { n = n, of = #o.list })
		if other ~= pl and not o.yes[other] then Data.toast(other, pl.DisplayName:upper() .. " WANTS A REMATCH", "A6FF45") end
	end
	if n < #o.list then return true end
	o.going = true
	task.spawn(function() -- once everyone is back on their feet
		local t = now()
		local function up()
			for _, other in o.list do
				if not other.Parent or inMatch(other) or other:GetAttribute("Run") or not Combat.rootOf(other) or not other.Character:GetAttribute("CharId") then return false end
			end
			return true
		end
		while not up() and now() - t < 12 do task.wait(0.25) end
		for _, other in o.list do if offers[other] == o then offers[other] = nil end end
		if up() then return start(o.mode, o.list) end
		for _, other in o.list do if other.Parent then Data.toast(other, "NO REMATCH: SOMEBODY LEFT", "FF5A5A") end end
	end)
	return true
end

function Pvp.leave(pl) -- quitting the menu or leaving the game counts as a KO
	local m = matches[pl:GetAttribute("Match") or ""]
	if m then knockOut(m, pl, true) toLobby(pl) end
end

------------------------------------------------------------------ the lobby gates
-- Every gate is the same and plays every mode. The first player standing on one hosts it and picks the mode in the
-- queue window (request "pvpmode"); whoever steps on next joins that mode. Players beyond its seats wait for the next.
-- The gate's sign and ring take the mode's colour, so the lobby can see what each gate is about to start.
local shown, ready = {}, {}
local padState = {} -- [i] = { at, sign, ring, mode = id, order = { players in arrival order }, timer = seconds or nil }
local IDLE = "9FD8FF"
local function paint(p, title, count, color)
	if not p.sign then return end
	p.sign.title.Text, p.sign.count.Text, p.sign.title.TextColor3 = title, count, color
	if p.ring then for _, r in p.ring do r.Color = color end end
end

local function padOf(pl)
	for _, p in padState do
		if table.find(p.order, pl) then return p end
	end
	return nil
end

function Pvp.ready(pl)
	if shown[pl] then ready[pl] = not ready[pl] or nil end
end
function Pvp.stepOff(pl) -- off the gate
	if shown[pl] and not inMatch(pl) and pl.Character then Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN)) end
end
------------------------------------------------------------------ looking for a strife
local seeking, seekers, since = {}, {}, {} -- [player] = mode; and the players in the order they started
function Pvp.seek(pl, id)
	local at = table.find(seekers, pl)
	if at then table.remove(seekers, at) end
	seeking[pl], since[pl] = nil, nil
	pl:SetAttribute("Seeking", nil)
	if id == nil then return true end
	local def = type(id) == "string" and Pvp.MODES[id]
	if not def or not def.teams then return false, "Unknown mode." end
	if inMatch(pl) or pl:GetAttribute("Run") then return false, "Finish this one first." end
	seeking[pl], since[pl] = id, now()
	table.insert(seekers, pl)
	Pvp.stepOff(pl)
	local p = padOf(pl)
	if p then table.remove(p.order, table.find(p.order, pl)) end -- or they would be waiting for themself
	return true
end
local function free(pl) return not inMatch(pl) and not pl:GetAttribute("Run") and not pl:GetAttribute("Transforming") and Combat.rootOf(pl) ~= nil end
Pvp.free = free
function Pvp.gateOf(pl) -- the number of the gate somebody is standing on, and what is played there
	for i, p in padState do if table.find(p.order, pl) then return i, Pvp.MODES[p.mode].name end end
end
function Pvp.join(pl, other) -- onto the gate somebody else is on (server/Party)
	local p = padOf(other)
	if not p then return false, "They aren't on a gate." end
	if table.find(p.order, pl) then return false, "You're on it." end
	if not free(pl) then return false, "Finish this one first." end
	if #p.order >= Pvp.MODES[p.mode].size then return false, "That gate is full." end
	Pvp.seek(pl, nil)
	local was = padOf(pl)
	if was then table.remove(was.order, table.find(was.order, pl)) end
	Pvp.fetch(pl)
	if not free(pl) or not padOf(other) then return false, "They've gone." end
	p.hold = now() + 3
	table.insert(p.order, pl)
	local a = #p.order / Pvp.MODES[p.mode].size * math.pi * 2
	Place(pl.Character, CFrame.new(p.at + V(math.sin(a) * 2.5, 4, math.cos(a) * 2.5)))
	return true
end
local function gather() -- once a second: whoever wants the same strife, on different gates or on none, ends up on one gate
	for _, id in ORDER do
		local def = Pvp.MODES[id]
		if not def.teams then continue end
		local walking, gates, n = {}, {}, 0
		for _, pl in seekers do if seeking[pl] == id and free(pl) then table.insert(walking, pl) end end
		for _, p in padState do
			if p.mode == id and #p.order > 0 and #p.order < def.size then table.insert(gates, p) n += #p.order end
		end
		def.waiting = n + #walking
		for _, pl in walking do pl:SetAttribute("Seeking", def.name .. "  ·  " .. math.min(def.waiting, def.size) .. " OF " .. def.size) end
		if def.waiting < def.size or #walking == 0 and #gates < 2 then continue end
		table.sort(gates, function(a, b) return #a.order > #b.order end)
		local to = gates[1]
		for _, p in padState do if not to and #p.order == 0 then to = p end end
		if not to then continue end -- every gate is taken: next second
		local bring = {}
		for k = 2, #gates do for _, pl in gates[k].order do table.insert(bring, pl) end end
		table.move(walking, 1, #walking, #bring + 1, bring)
		to.mode, to.timer, to.hold = id, nil, now() + 3
		for _, pl in bring do
			if #to.order >= def.size then break end
			Pvp.seek(pl, nil)
			for _, p in gates do local k = p ~= to and table.find(p.order, pl) if k then table.remove(p.order, k) end end
			table.insert(to.order, pl)
			if Pvp.fetch then Pvp.fetch(pl) end -- out of the Trophy Hall, a dream... (Main)
			local a = #to.order / def.size * math.pi * 2
			Place(pl.Character, CFrame.new(to.at + V(math.sin(a) * 2.5, 4, math.cos(a) * 2.5)))
			Data.toast(pl, "STRIFE FOUND · " .. def.name, def.color)
		end
	end
end

function Pvp.setMode(pl, id)
	local p = padOf(pl)
	if not p then return false, "Stand on a strife pad first." end
	if p.order[1] ~= pl then return false, "The host picks the mode." end
	if not Pvp.MODES[id] then return false, "Unknown mode." end
	if p.mode ~= id then
		p.mode, p.timer = id, nil -- a new mode restarts the count, and everyone confirms again
		for _, o in p.order do ready[o] = nil end
	end
	return true
end

local MENU = {}
for _, id in ORDER do local d = Pvp.MODES[id] table.insert(MENU, { id = id, name = d.name, sub = d.sub, color = d.color, strife = d.teams ~= nil }) end

function Pvp.init(lobbyPads)
	for i, pad in lobbyPads do padState[i] = { at = pad.at, sign = pad.sign, ring = pad.ring, mode = ORDER[1], order = {} } end
	task.spawn(function()
		while true do
			task.wait(1)
			gather()
			for _, e in MENU do e.waiting = Pvp.MODES[e.id].waiting end
			local nowShown = {}
			for i, p in padState do
				local here = {}
				for _, pl in Players:GetPlayers() do
					local r = Combat.rootOf(pl)
					if r and not inMatch(pl) and not pl:GetAttribute("Run") then
						local d = r.Position - p.at
						if V(d.X, 0, d.Z).Magnitude < PAD_R + 1 and math.abs(d.Y) < 8 then
							if since[pl] and now() - since[pl] < 2 then continue end -- still being moved off it
							if since[pl] then Pvp.seek(pl, nil) end -- walked onto a gate: that will do instead
							here[pl] = true
						end
					end
				end
				if now() < (p.hold or 0) then for _, pl in p.order do if pl.Parent and free(pl) then here[pl] = true end end end -- just brought here
				for k = #p.order, 1, -1 do -- keep arrival order; when the host leaves, the next in line hosts
					if not here[p.order[k]] then table.remove(p.order, k) end
				end
				for pl in here do
					if not table.find(p.order, pl) then table.insert(p.order, pl) end
				end
				if #p.order == 0 then
					p.mode, p.timer = ORDER[1], nil
					paint(p, "GATE " .. i, "STEP ON · PICK A MODE", B.hex(IDLE))
					continue
				end
				local def, on = Pvp.MODES[p.mode], p.order
				local full = #on >= (def.min or def.size)
				local WAIT = def.wait
				local all = true
				local party = {}
				for k = 1, math.min(#on, def.size) do
					party[k] = { player = on[k], ready = ready[on[k]] or false }
					all = all and ready[on[k]]
				end
				if full then
					p.timer = (p.timer or WAIT) - 1
					if all then p.timer = math.min(p.timer, 3) end
				else
					p.timer = nil
				end
				local left = p.timer or WAIT
				paint(p, def.name, math.min(#on, def.size) .. " / " .. def.size .. (p.timer and ("  ·  " .. math.max(left, 0) .. "s") or ""), B.hex(def.color))
				for _, pl in on do
					nowShown[pl] = true
					local q = Data.get(pl)
					Net.State:FireClient(pl, "hud", { lobby = true, gate = i, title = "GATE " .. i .. " · " .. def.name, seats = def.size,
						need = not full and (def.min or def.size) - #on or nil, left = math.max(left, 0), wait = WAIT, party = party, modes = MENU,
						mode = p.mode, host = on[1] == pl, hostName = on[1].DisplayName, depth = p.mode == "session" and q and q.PickDepth or nil })
				end
				if full and left <= 0 then
					p.timer = nil
					local list = { table.unpack(on, 1, math.min(#on, def.size)) }
					for _, pl in list do ready[pl] = nil end
					if def.start then def.start(list) else start(p.mode, list) end
				end
			end
			for pl in shown do
				if nowShown[pl] then continue end
				ready[pl] = nil
				if pl.Parent and not pl:GetAttribute("Run") and not inMatch(pl) then Net.State:FireClient(pl, "hud", { clear = true }) end
			end
			shown = nowShown
		end
	end)
end

Players.PlayerRemoving:Connect(function(pl)
	local m = matches[pl:GetAttribute("Match") or ""]
	if m then knockOut(m, pl, true) end
	shown[pl], ready[pl], offers[pl] = nil, nil, nil
	Pvp.seek(pl, nil)
end)

return Pvp
