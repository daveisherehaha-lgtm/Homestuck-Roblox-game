--[[ Strife: player against player. Three pads on the lobby's plaza (1 v 1, 2 v 2, free for all): the first
player on a pad hosts it and may switch its mode (a free-for-all for 3, say); whoever joins plays that mode.
A match borrows a land floor (World.buildFloor) far from the sessions, gives everyone the same health, and ends when one
side is left standing. Each fighter is entered in Combat.enemies as a `pvp` target, so every existing attack can reach
them; Combat.foe keeps hits inside the match and off teammates. A KO is final: the fallen wake in the lobby, and everyone
gets the results when the match ends. Rewards are paid once, here, by the server. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Combat = require(script.Parent.Combat)
local B = require(Shared.Builders)

local Pvp = {}
Pvp.HP = 250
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
local REWARD = { win = { grist = 150, xp = 120 }, lose = { grist = 40, xp = 40 } }
local ARENAS = table.clone(Content.lands)
table.insert(ARENAS, "battlefield")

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
		pl.Character:PivotTo(CFrame.new(Content.LOBBY_SPAWN))
		Data.refreshBody(pl, true)
	end
end

local GRADE = { "S", "B", "C", "F" }
local function finish(m, winner)
	if m.over then return end -- paid exactly once
	m.over = true
	local secs = math.floor(now() - m.startT)
	local party = {}
	for pl in m.roster do
		local t = pl.Parent and Data.tally(pl)
		if t then table.insert(party, { player = pl, kills = t.kills, dmg = t.dmg }) end
	end
	table.sort(party, function(a, b) return a.dmg > b.dmg end)
	for _, pl in Players:GetPlayers() do
		if pl:GetAttribute("Watch") == m.id then task.delay(4.2, function() if pl:GetAttribute("Watch") == m.id then watch(pl, nil) end end) end
	end
	for pl, e in m.entries do
		if not pl.Parent then continue end
		local win = e.team == winner
		local r = win and REWARD.win or REWARD.lose
		Data.addGrist(pl, r.grist)
		Data.addXP(pl, r.xp)
		Data.bump(pl, "pvp")
		if win then Data.bump(pl, "pvpwins") end
		e.alive = false
		Combat.enemies[e] = nil
		local place = win and 1 or (m.place[pl] or 2)
		Net.FX:FireClient(pl, "results", { pvp = true, mode = m.def.name, win = win, seconds = secs, floors = place, total = m.def.size,
			grade = win and "A" or GRADE[math.min(place, 4)], depth = 0, me = table.clone(Data.tally(pl)), party = party })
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
	char:PivotTo(cf)
	hum.MaxHealth, hum.Health = Pvp.HP, Pvp.HP
	local e = { pvp = true, dummy = true, player = pl, match = m.id, team = team, alive = true, root = root, hum = hum, model = char,
		radius = 1.5, def = { boss = true, name = pl.DisplayName }, stunUntil = 0, color = pl:GetAttribute("TextColor") }
	m.entries[pl] = e
	Combat.enemies[e] = true
	hum.Died:Once(function() knockOut(m, pl) end)
end

local function start(mode, list)
	local def = Pvp.MODES[mode]
	nextId += 1
	local slot = 1
	while slots[slot] do slot += 1 end
	slots[slot] = true
	local rng = Random.new()
	local land = ARENAS[rng:NextInteger(1, #ARENAS)]
	local origin = V(slot * 800, 0, -6000)
	local m = { id = "pvp" .. nextId, slot = slot, def = def, entries = {}, roster = {}, place = {}, out = 0, startT = now() + 4,
		floor = World.buildFloor(land, origin, rng) }
	matches[m.id] = m
	for i, pl in list do
		local team = def.teams == def.size and i or (i - 1) % 2 + 1
		m.roster[pl] = true
		Pvp.unwatch(pl)
		Data.newTally(pl)
		Combat.reset(pl)
		pl:SetAttribute("Match", m.id)
		pl:SetAttribute("Team", team)
		pl:SetAttribute("Floor", land)
		Net.State:FireClient(pl, "hud", { clear = true })
	end
	task.delay(0.6, function() -- let the floor replicate before anyone lands on it
		for i, pl in list do
			local team = pl:GetAttribute("Team")
			if pl.Parent and team then
				local a = (team - 1) / def.teams * math.pi * 2
				local side = def.teams < def.size and (i <= 2 and -4 or 4) or 0 -- 2 v 2: partners stand together
				local at = origin + V(math.sin(a) * 42, 4, math.cos(a) * 42)
				local cf = CFrame.lookAt(at, V(origin.X, at.Y, origin.Z)) * CFrame.new(side, 0, 0)
				enter(m, pl, team, cf)
				Net.FX:FireClient(pl, "pvpstart", { mode = def.name, land = Content.floors[land].name, color = def.color, team = def.teams < def.size and team or nil })
			end
		end
		local n, last = teamsLeft(m) -- someone left during the drop
		if n <= 1 then finish(m, last) end
	end)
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
function Pvp.stepOff(pl)
	if shown[pl] and not inMatch(pl) and pl.Character then pl.Character:PivotTo(CFrame.new(Content.LOBBY_SPAWN)) end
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
for _, id in ORDER do local d = Pvp.MODES[id] table.insert(MENU, { id = id, name = d.name, sub = d.sub, color = d.color }) end

function Pvp.init(lobbyPads)
	for i, pad in lobbyPads do padState[i] = { at = pad.at, sign = pad.sign, ring = pad.ring, mode = ORDER[1], order = {} } end
	task.spawn(function()
		while true do
			task.wait(1)
			local nowShown = {}
			for i, p in padState do
				local here = {}
				for _, pl in Players:GetPlayers() do
					local r = Combat.rootOf(pl)
					if r and not inMatch(pl) and not pl:GetAttribute("Run") then
						local d = r.Position - p.at
						if V(d.X, 0, d.Z).Magnitude < PAD_R + 1 and math.abs(d.Y) < 8 then here[pl] = true end
					end
				end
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
	shown[pl], ready[pl] = nil, nil
end)

return Pvp
