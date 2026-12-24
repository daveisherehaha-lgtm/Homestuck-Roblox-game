-- Three or four players, part 12 (ExecuteMultiplayerTestAsync(3 or 4, {})): a whole session as one party, somebody going home, somebody falling, the boss and the pay;
-- then a strife between two of them with everybody else watching; with four, a 2 v 2. See run.ps1. Needs more memory than the others: about 2 GB a player.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Runs, Pvp = require(S.Data), require(S.Combat), require(S.Runs), require(S.Pvp)
local V = Vector3.new
if not until_(150, function() return #Players:GetPlayers() >= 3 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") say("END") return end
until_(30, function() return #Players:GetPlayers() >= 4 end) -- the fourth, if one was asked for
local all = Players:GetPlayers()
local a, b, c, d = table.unpack(all)
local N = #all
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function req(pl, ...) task.wait(0.4) return ask(pl, "req", ...) end
local function each(fn) for _, pl in all do if not fn(pl) then return false end end return true end
local function hum(pl) return pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") end
local function near(pl, at, r) local q = Combat.rootOf(pl) return q ~= nil and (q.Position - at).Magnitude < r end
local function home() return until_(16, function() return each(function(pl) return not pl:GetAttribute("Match") and not pl:GetAttribute("Run") and hum(pl) and Combat.rootOf(pl) and Combat.rootOf(pl).Position.Z > -1000 and Combat.rootOf(pl).Position.Magnitude < 400 end) end) end

local function run()
	say(N .. " players")
	check("everybody is ready", until_(40, function() return each(function(pl) return Data.get(pl) and hum(pl) and pl.Character:GetAttribute("CharId") end) end))
	local out = 0
	for _, pl in all do task.spawn(function() if ask(pl, "lobby") then out += 1 end end) end
	check("and out of the main menu", until_(90, function() return out == N end), out)

	------------------------------------------------------------------ a session
	for _, pl in all do req(pl, "enter") task.wait(1.2) end
	check("all on one gate", until_(5, function() return each(function(pl) return Pvp.gateOf(pl) ~= nil and Pvp.gateOf(pl) == Pvp.gateOf(a) end) end))
	for _, pl in all do req(pl, "ready") end
	if not check("one session holds them all", until_(40, function() return a:GetAttribute("Run") and each(function(pl) return pl:GetAttribute("Run") == a:GetAttribute("Run") end) end)) then return end
	local r = Runs.get(a)
	check("a dream self more than there are players, and one more in a first session", r.lives == N + 2 and r.ease ~= nil, r.lives)
	check("everybody lands on the floor", until_(15, function() return r.floor and each(function(pl) return near(pl, r.origin, 250) end) end))
	for _, pl in all do Combat.state(pl).iframe = os.clock() + 600 end
	local apart = math.huge
	for i, p in all do for j = i + 1, N do apart = math.min(apart, (Combat.rootOf(p).Position - Combat.rootOf(all[j]).Position).Magnitude) end end
	check("and nobody inside anybody else", apart > 1, ("%.1f"):format(apart))
	local function foe() for e in Combat.enemies do if e.runId == r.id and e.alive and not e.dummy then return e end end end
	local e = until_(30, foe)
	if check("enemies come", e ~= nil, e and e.id) then
		check("everybody sees the same one", until_(6, function() return each(function(pl) return ask(pl, "has", e.model) end) end))
		check("made for a party", e.hum.MaxHealth > e.def.hp * (1 + 0.35 * (N - 1)) - 1, math.floor(e.hum.MaxHealth) .. " against " .. e.def.hp)
		local xp = {} for _, pl in all do xp[pl] = Data.get(pl).XP end
		e.hum.Health = 1 Combat.damageEnemy(e, 10, c) task.wait(0.6)
		check("one kills it, all of them learn from it", each(function(pl) return Data.get(pl).XP > xp[pl] end))
	end
	local most = 0
	until_(14, function() local n = 0 for x in Combat.enemies do if x.runId == r.id and x.alive then n += 1 end end most = math.max(most, n) return false end)
	check("never more than twelve at a time", most > 0 and most <= 13, most)
	for _, pl in all do say("     " .. pl.Name .. " " .. ask(pl, "load")) end

	-- somebody falls, somebody goes home
	local lives = r.lives
	Combat.state(b).iframe = 0 hum(b).Health = 0
	check("B falls and wakes on the same floor", until_(14, function() return hum(b) and hum(b).Health > 0 and near(b, r.origin, 250) end) and r.lives == lives - 1 and b:GetAttribute("Run") == r.id, r.lives)
	Combat.state(b).iframe = os.clock() + 600
	Runs.devNext(a) task.wait(5)
	check("the next floor brings all of them", r.floorIdx == 2 and each(function(pl) return near(pl, r.origin, 250) end), r.floorIdx)
	req(c, "leave")
	check("C goes home, the others play on", until_(8, function() return not c:GetAttribute("Run") and near(c, V(0, 0, 0), 300) end) and Runs.get(a) == r and Runs.get(b) == r and (not d or Runs.get(d) == r))

	-- the boss, and what it pays
	Runs.devSkip(a)
	check("the last floor has its boss", until_(20, function() return r.boss and r.boss.alive end), r.boss and r.boss.id)
	if r.boss then
		task.wait(3)
		local left = {} for _, pl in all do if pl ~= c then table.insert(left, pl) end end
		local wins, cw = {}, Data.get(c).Clears.battlefield or 0
		for _, pl in left do wins[pl] = Data.get(pl).Clears.battlefield or 0 end
		r.boss.hum.Health = 1 Combat.damageEnemy(r.boss, 10, b) task.wait(1.5)
		local good = true for _, pl in left do good = good and (Data.get(pl).Clears.battlefield or 0) == wins[pl] + 1 end
		check("everybody still there has won", good)
		check("and C, who went home, hasn't", (Data.get(c).Clears.battlefield or 0) == cw)
	end
	for _, pl in all do if pl:GetAttribute("Run") then req(pl, "leave") end end
	check("all home, the session is gone", home() and Runs.get(a) == nil)
	task.wait(2)

	------------------------------------------------------------------ a strife, watched
	Pvp.watch(c)
	check("nothing to watch yet", c:GetAttribute("Watch") == nil)
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	req(a, "pvpmode", "duel") req(a, "ready") req(b, "ready")
	local m = until_(20, function() return Pvp.matches[a:GetAttribute("Match") or ""] end)
	if not check("A and B are in a strife", m ~= nil and b:GetAttribute("Match") == m.id) then return end
	check("which has begun", until_(12, function() return m.entries[a] and m.entries[b] and not a.Character:FindFirstChildOfClass("ForceField") end) ~= nil)
	local watchers = { c, d }
	for _, w in watchers do
		Pvp.watch(w)
		local s
		until_(10, function() s = ask(w, "spectate", m.floor.model) return s.on and s.fighter and s.seen and s.floor > 20 end)
		check(w.Name .. " watches: the strip is up, the camera on a fighter, who is there to see", s.on and s.fighter and s.seen, s.who .. ", camera on " .. s.subject)
		check("the place has come to them", s.floor > 20, s.floor .. " pieces")
		check("with both health bars", s.bars == 2, s.bars)
		check("and their own body still in the lobby", near(w, V(0, 0, 0), 300))
	end
	-- the one they are looking at goes down: the camera has to go somewhere
	hum(b).Health = 1 Combat.damageEnemy(m.entries[b], 50, a)
	check("it ends", until_(8, function() return m.over end))
	for _, w in watchers do
		check(w.Name .. "'s camera comes home", until_(12, function() local s = ask(w, "spectate") return not s.on and s.own end))
	end
	check("everybody is home", home())
	task.wait(3)

	------------------------------------------------------------------ and stopping early
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	req(a, "pvpmode", "duel") req(a, "ready") req(b, "ready")
	m = until_(20, function() return Pvp.matches[a:GetAttribute("Match") or ""] end)
	if check("again", m ~= nil) then
		task.wait(5) Pvp.watch(c) task.wait(2)
		check("STOP stops it", ask(c, "spectate").on and req(c, "unwatch") and until_(4, function() local s = ask(c, "spectate") return not s.on and s.own end))
		Pvp.watch(c) task.wait(1.5)
		req(a, "leave")
		check("somebody walks out while C is watching: C is let go too", until_(12, function() local s = ask(c, "spectate") return c:GetAttribute("Watch") == nil and not s.on and s.own end))
		home() task.wait(6)
	end

	------------------------------------------------------------------ three, each for themselves
	for _, pl in { a, b, c } do req(pl, "enter") task.wait(1.2) end
	req(a, "pvpmode", "ffa3") for _, pl in { a, b, c } do req(pl, "ready") end
	m = until_(20, function() return Pvp.matches[a:GetAttribute("Match") or ""] end)
	if check("free for all, three of them", m ~= nil and b:GetAttribute("Match") == m.id and c:GetAttribute("Match") == m.id) then
		until_(12, function() return m.entries[a] and m.entries[b] and m.entries[c] and not a.Character:FindFirstChildOfClass("ForceField") end)
		check("nobody is on anybody's side", m.entries[a].team ~= m.entries[b].team and m.entries[b].team ~= m.entries[c].team and m.entries[a].team ~= m.entries[c].team)
		hum(b).Health = 1 Combat.damageEnemy(m.entries[b], 50, a)
		local s
		check("the first to fall watches the other two", until_(12, function() s = ask(b, "spectate", m.floor.model) return s.on and s.fighter and s.floor > 20 end) and not m.over, s and s.who .. ", " .. s.floor .. " pieces")
		hum(c).Health = 1 Combat.damageEnemy(m.entries[c], 50, a)
		check("then it is over, and A has won", until_(6, function() return m.over end))
		check("all home, cameras too", home() and until_(12, function() return each(function(pl) local q = ask(pl, "spectate") return not q.on and q.own end) end))
		task.wait(3)
	end

	------------------------------------------------------------------ two against two
	if d then
		for _, pl in all do req(pl, "enter") task.wait(1.2) end
		req(a, "pvpmode", "team") for _, pl in all do req(pl, "ready") end
		m = until_(20, function() return Pvp.matches[a:GetAttribute("Match") or ""] end)
		if check("2 v 2", m ~= nil and each(function(pl) return pl:GetAttribute("Match") == m.id end)) then
			until_(12, function() return each(function(pl) return m.entries[pl] ~= nil and not pl.Character:FindFirstChildOfClass("ForceField") end) end)
			local side = { 0, 0 } for _, pl in all do side[m.entries[pl].team] += 1 end
			check("two on each side", side[1] == 2 and side[2] == 2, side[1] .. "/" .. side[2])
			local mate, foe1, foe2
			for _, pl in all do if pl ~= a then if m.entries[pl].team == m.entries[a].team then mate = pl elseif foe1 then foe2 = pl else foe1 = pl end end end
			local h = hum(foe1).Health Combat.damageEnemy(m.entries[foe1], 10, a)
			check("a hit on the other side counts", hum(foe1).Health < h)
			hum(foe1).Health = 1 Combat.damageEnemy(m.entries[foe1], 50, a)
			check("the first to fall watches the rest", until_(12, function() local s = ask(foe1, "spectate") return s.on and s.fighter end) and not m.over)
			hum(foe2).Health = 1 Combat.damageEnemy(m.entries[foe2], 50, mate)
			check("then it is over", until_(6, function() return m.over end))
			check("and all are home, cameras too", home() and until_(12, function() return each(function(pl) local s = ask(pl, "spectate") return not s.on and s.own end) end))
		end
	end
end
local ok, why = pcall(run)
if not ok then say("FAIL the test itself stopped: " .. tostring(why)) end
local e = {} for _, pl in all do for _, x in ask(pl, "errors") do table.insert(e, x) end end
check("no script errors", #errs == 0 and #e == 0, (table.concat(errs, " | ") .. " | " .. table.concat(e, " | ")):sub(1, 600))
say("END")
