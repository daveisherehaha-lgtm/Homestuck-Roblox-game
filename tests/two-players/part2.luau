-- Two players, part 2: one Exile with two visitors, adventure, dreams and training together, strife pay, and a whole party falling.
-- See run.ps1 for how to start it. Prints one line per check to the server's output: "TWO| ok" or "TWO| FAIL".
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Runs, Pvp, Exiles, Gallery, Adventure = require(S.Data), require(S.Combat), require(S.Runs), require(S.Pvp), require(S.Exiles), require(S.Gallery), require(S.Adventure)
local Content = require(RS.Shared.Content)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local both = { a, b }
local function req(pl, ...) task.wait(0.25) return R:InvokeClient(pl, "req", ...) end
local function go(pl, pos) R:InvokeClient(pl, "go", pos) task.wait(0.4) end
local function run() say("part two")
	until_(20, function() return Data.get(a) and Data.get(b) end)
	local pa, pb = Data.get(a), Data.get(b)
	until_(25, function() return a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end)
	task.wait(3)
	local function toGate() req(a, "enter") task.wait(1.6) req(b, "enter") until_(6, function() return Pvp.gateOf(a) and Pvp.gateOf(b) end) task.wait(1.4) end
	local function pos(pl) local r = Combat.rootOf(pl) return r and r.Position end
	-- one Exile, two visitors
	local who = {} for _, c in Exiles.PEOPLE do who[c.id] = c end
	local wv = who.vagabond
	for i, pl in both do go(pl, (wv.model:GetPivot() * CFrame.new(i * 3 - 4.5, 0, -5)).Position) R:InvokeClient(pl, "clear") end
	until_(5, function() for _, pl in both do if (pos(pl) - wv.model:GetPivot().Position).Magnitude > 9 then return false end end return true end) -- a slow window tells the server late where its player is
	Adventure.talk(a, wv) Adventure.talk(b, wv) task.wait(0.4)
	req(a, "talk", 1) req(b, "talk", 0) task.wait(0.4)
	check("two people can talk to one Exile", #R:InvokeClient(a, "talks") == 2 and #R:InvokeClient(b, "talks") == 1, #R:InvokeClient(a, "talks") .. "/" .. #R:InvokeClient(b, "talks"))
	req(a, "talk", 0)
	-- the three quiet modes, together
	for _, m in { { "adventure", "lowas" }, { "dreams", "dreams" }, { "training", "rooftop" } } do
		toGate() req(a, "pvpmode", m[1]) task.wait(0.3) req(a, "ready") req(b, "ready")
		until_(14, function() return a:GetAttribute("Floor") == m[2] and b:GetAttribute("Floor") == m[2] end) task.wait(1.5)
		check(m[1] .. " takes both to the same place", a:GetAttribute("Floor") == m[2] and b:GetAttribute("Floor") == m[2] and pos(a) and pos(b) and (pos(a) - pos(b)).Magnitude < 60 and R:InvokeClient(a, "sees", b.Name) and R:InvokeClient(b, "sees", a.Name), tostring(a:GetAttribute("Floor")) .. "/" .. tostring(b:GetAttribute("Floor")))
	end
	-- the pay for a strife, with rung-ups counted, and watching one's own match after the KO
	toGate() req(a, "pvpmode", "duel") task.wait(0.3) req(a, "ready") req(b, "ready")
	until_(16, function() return a:GetAttribute("Match") and a:GetAttribute("Match") == b:GetAttribute("Match") end)
	local m = Pvp.matches[a:GetAttribute("Match") or ""]
	if check("a strife starts straight from training", m ~= nil, ("match %s/%s run %s/%s floor %s/%s"):format(tostring(a:GetAttribute("Match")), tostring(b:GetAttribute("Match")), tostring(a:GetAttribute("Run")), tostring(b:GetAttribute("Run")), tostring(a:GetAttribute("Floor")), tostring(b:GetAttribute("Floor")))) then
		check("training is over for both", not a:GetAttribute("Safe") and not b:GetAttribute("Safe"))
		until_(6, function() return m.entries[a] and m.entries[b] end) task.wait(4.5)
		local rg = require(RS.Shared.Progress).rungGrist
		local ga, gb, ra, rb = pa.Grist, pb.Grist, Content.rung(pa.XP), Content.rung(pb.XP)
		local function up(p, from) local g = 0 for r = from + 1, Content.rung(p.XP) do g += rg(r) end return g end
		Combat.damageEnemy(m.entries[a], 300, b) -- a win without a real fight only pays a quarter
		m.entries[a].hum.Health = 1 Combat.damageEnemy(m.entries[a], 50, b)
		until_(6, function() return m.over end) task.wait(0.5)
		check("this time B wins: 150 and 25 for the winner, 40 for the loser", pb.Grist - gb == 175 + up(pb, rb) and pa.Grist - ga == 40 + up(pa, ra), ("A +%d (rung-ups %d), B +%d (rung-ups %d)"):format(pa.Grist - ga, up(pa, ra), pb.Grist - gb, up(pb, rb)))
		until_(14, function() return not a:GetAttribute("Match") and not b:GetAttribute("Match") and pos(a) and pos(b) and pos(a).Z > -1000 and pos(b).Z > -1000 end)
		check("both home, nobody stuck watching", pos(a).Z > -1000 and pos(b).Z > -1000 and not a:GetAttribute("Watch") and not b:GetAttribute("Watch"), tostring(a:GetAttribute("Watch")) .. "/" .. tostring(b:GetAttribute("Watch")))
	end
	-- PvBots: the rap-off, a room, a boss, the rest in Dirk's room, and one of them logging off
	local function where() -- for a check that fails: who is where, and what they are in
		local s = {}
		for _, pl in both do table.insert(s, ("%s at %s run %s floor %s match %s gate %s hp %s"):format(pl.Name, tostring(pos(pl)), tostring(pl:GetAttribute("Run")), tostring(pl:GetAttribute("Floor")), tostring(pl:GetAttribute("Match")), tostring(pl:GetAttribute("Gate")), tostring(pl.Character and pl.Character:FindFirstChild("Humanoid") and pl.Character.Humanoid.Health))) end
		return table.concat(s, " / ")
	end
	task.wait(1) toGate() say("     at the gate: " .. where()) req(a, "pvpmode", "pvbots") task.wait(0.3) req(a, "ready") req(b, "ready")
	until_(20, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end)
	local pv = Runs.get(a)
	if check("PvBots starts for both in Dirk's room", pv ~= nil and pv.bots ~= nil and a:GetAttribute("Floor") == "dirkroom" and b:GetAttribute("Floor") == "dirkroom", where()) then
		local function beat() until_(8, function() return pv.boss end) task.wait(0.3) for _, pl in both do Combat.state(pl).iframe = os.clock() + 60 end
			pv.boss.hum.Health = 1 Combat.damageEnemy(pv.boss, 10, a) task.wait(0.4) end
		until_(8, function() return pv.boss end)
		check("Squarewave is tougher for two", math.abs(pv.boss.hum.MaxHealth - 800) < 1, pv.boss.hum.MaxHealth)
		local ga, gb = pa.FloorsCleared, pb.FloorsCleared
		beat()
		check("beating him counts for both and opens the gate", pv.gateOpen and pv.bots.cleared == 1 and pa.FloorsCleared == ga + 1 and pb.FloorsCleared == gb + 1)
		task.wait(3.2) go(a, pv.origin + Vector3.new(0, 4, 0))
		until_(6, function() return pv.bots.room == 2 end) task.wait(1.6)
		check("one of them takes both to the next room", a:GetAttribute("Floor") == pv.fid and b:GetAttribute("Floor") == pv.fid and pv.fid ~= "dirkroom" and (pos(a) - pos(b)).Magnitude < 60, pv.fid)
		req(a, "dev", "boss") until_(9, function() return pv.boss end)
		check("room five is a boss", pv.bots.room == 5 and pv.boss ~= nil, pv.boss and pv.boss.id)
		pv.lives = 1 beat() task.wait(3.2) go(b, pv.origin + Vector3.new(0, 4, 0))
		until_(6, function() return pv.obj == "rest" end) task.wait(1.6)
		check("then a rest, with a dream self back", pv.obj == "rest" and pv.lives == 2 and a:GetAttribute("Floor") == "dirkroom" and b:GetAttribute("Floor") == "dirkroom", pv.lives)
		task.wait(3.5)
		check("nobody falls through the rest", pv.obj == "rest" and pv.floor.room.off.Enabled)
		check("both have room 5 as their best", pa.Bots.best == 5 and pb.Bots.best == 5, pa.Bots.best .. "/" .. pb.Bots.best)
		req(a, "leave") task.wait(1)
		check("A leaves, B's run goes on", not a:GetAttribute("Run") and Runs.get(b) == pv and pv.floor ~= nil)
		req(b, "leave") task.wait(1)
		check("the run closes behind B", not b:GetAttribute("Run") and pv.floor == nil)
	end
	-- everyone falls
	task.wait(1) toGate() req(a, "ready") req(b, "ready")
	until_(28, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end)
	local r = Runs.get(a)
	if check("a session starts", r ~= nil) then
		until_(12, function() return r.floor and pos(a) and pos(b) and (pos(a) - r.origin).Magnitude < 250 and (pos(b) - r.origin).Magnitude < 250 end)
		task.wait(1.5) r.lives = 0
		b.Character.Humanoid.Health = 0 task.wait(1)
		check("with no dream selves left B is out and A plays on", not b:GetAttribute("Run") and a:GetAttribute("Run") == r.id and r.floor ~= nil, where())
		a.Character.Humanoid.Health = 0 task.wait(1)
		check("when A falls too the session closes", not a:GetAttribute("Run") and r.floor == nil)
		check("both wake in the lobby", until_(12, function() return pos(a) and pos(b) and a.Character.Humanoid.Health > 0 and b.Character.Humanoid.Health > 0 and pos(a).Magnitude < 400 and pos(b).Magnitude < 400 end))
		local left = 0 for e in Combat.enemies do if e.runId == r.id then left += 1 end end
		check("none of its enemies are left behind", left == 0, left)
	end
	local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
	check("no script errors on A's screen", #ea == 0, table.concat(ea, " | "):sub(1, 400)) check("no script errors on B's screen", #eb == 0, table.concat(eb, " | "):sub(1, 400))
	go(a, Content.LOBBY_SPAWN + Vector3.new(-3, 0, 0)) go(b, Content.LOBBY_SPAWN + Vector3.new(3, 0, -6))
end
local ok, why = pcall(run)
if not ok then say("FAIL the test itself stopped: " .. tostring(why)) end
check("no script errors on the server", #errs == 0, table.concat(errs, " | "):sub(1, 600))
say("END")
