-- Two players, part 1: profiles, talking, the errand, the Trophy Hall, a co-op session to its boss, a 1 v 1, and somebody dropping out.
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
local function run() say("players " .. a.Name .. " " .. b.Name)
	check("both profiles load", until_(20, function() return Data.get(a) and Data.get(b) end))
	local pa, pb = Data.get(a), Data.get(b)
	check("profiles are separate tables", pa ~= pb and pa.Exiles ~= pb.Exiles)
	check("both are dressed", until_(25, function() return a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end), a.Character and a.Character:GetAttribute("CharId"))
	task.wait(3)

	-- choosing a character
	local before = a.Character:GetAttribute("CharId")
	local other for id in pb.Owned do local base = id:match("^(.*)_O$") if base and base ~= pb.Selected then other = base break end end
	local ok, msg = req(b, "select", other, "O", true)
	until_(15, function() return b.Character and b.Character:GetAttribute("CharId") == other and not b:GetAttribute("Transforming") end)
	check("B changes character, A does not", ok and b.Character:GetAttribute("CharId") == other and a.Character:GetAttribute("CharId") == before, tostring(msg) .. " " .. tostring(a.Character:GetAttribute("CharId")) .. "/" .. tostring(b.Character:GetAttribute("CharId")))

	-- the Exiles: two conversations at once, and an errand that belongs to one of them
	local who = {} for _, c in Exiles.PEOPLE do who[c.id] = c end
	local function by(pl, c) go(pl, (c.model:GetPivot() * CFrame.new(0, 0, -5)).Position) end
	by(a, who.mendicant) by(b, who.renegade)
	R:InvokeClient(a, "clear") R:InvokeClient(b, "clear")
	Adventure.talk(a, who.mendicant) Adventure.talk(b, who.renegade) task.wait(0.5)
	local ta, tb = R:InvokeClient(a, "talks"), R:InvokeClient(b, "talks")
	check("each player sees only their own conversation", #ta == 1 and #tb == 1 and ta[1] ~= tb[1], table.concat(ta, ",") .. " / " .. table.concat(tb, ","))
	req(b, "talk", 1) task.wait(0.4)
	check("A's window is left alone when B answers", #R:InvokeClient(a, "talks") == 1 and #R:InvokeClient(b, "talks") == 2)
	req(a, "talk", 0) req(b, "talk", 0)
	pa.Exiles.mail = "carrying"
	local ga, gb = pa.Grist, pb.Grist
	Exiles.deliver(a, pa) Exiles.pay(a, pa) Exiles.pay(a, pa) Exiles.pay(b, pb)
	check("the letter pays A once and B nothing", pa.Grist - ga == 75 and pb.Grist == gb and pb.Exiles.mail == nil, (pa.Grist - ga) .. "/" .. (pb.Grist - gb))

	-- the Trophy Hall
	Gallery.enter(a) task.wait(2)
	check("A is in the hall, B is not", a:GetAttribute("Gallery") and not b:GetAttribute("Gallery") and a.Character:GetPivot().Position.X > 8000 and b.Character:GetPivot().Position.X < 1000)
	Gallery.enter(b) task.wait(2.5)
	local sa, sb = R:InvokeClient(a, "sees", b.Name), R:InvokeClient(b, "sees", a.Name)
	check("in the hall together they can see each other", sa and sb)
	Gallery.leave(a) task.wait(1)
	check("A leaves, B stays", not a:GetAttribute("Gallery") and b:GetAttribute("Gallery") and b.Character:GetPivot().Position.X > 8000)

	-- a session for two, from the gate
	local function toGate() req(a, "enter") task.wait(1.6) req(b, "enter") task.wait(1.4) end
	toGate()
	check("the gate takes B out of the hall", not b:GetAttribute("Gallery"))
	req(a, "ready") req(b, "ready")
	check("one session holds both", until_(28, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end), tostring(a:GetAttribute("Run")) .. "/" .. tostring(b:GetAttribute("Run")))
	local r = Runs.get(a)
	if not r then return end
	check("four dream selves for a party of two: three, and one more in a first session", r.lives == 4 and r.ease == require(RS.Shared.Progress).EASE[0], r.lives)
	until_(12, function() return r.floor and Combat.rootOf(a) and Combat.rootOf(b) and (Combat.rootOf(a).Position - r.origin).Magnitude < 250 and (Combat.rootOf(b).Position - r.origin).Magnitude < 250 end)
	check("both land on the floor", (Combat.rootOf(a).Position - r.origin).Magnitude < 250 and (Combat.rootOf(b).Position - r.origin).Magnitude < 250)
	local function foe() for e in Combat.enemies do if e.runId == r.id and e.alive and not e.dummy then return e end end end
	local e = until_(25, foe)
	if check("enemies come", e ~= nil, e and e.id) then
		check("both see the same enemy", R:InvokeClient(a, "has", e.model) and R:InvokeClient(b, "has", e.model))
		local ka, kb, xa, xb = pa.Kills, pb.Kills, pa.XP, pb.XP
		local h = e.hum.Health
		Combat.damageEnemy(e, 5, a) local h1 = e.hum.Health Combat.damageEnemy(e, 5, b) local h2 = e.hum.Health
		check("both can hurt it", h1 < h and h2 < h1, h .. ">" .. h1 .. ">" .. h2)
		e.hum.Health = 1 Combat.damageEnemy(e, 10, b) task.wait(0.6)
		check("the kill is B's, the XP is for both", pb.Kills == kb + 1 and pa.Kills == ka and (pa.XP ~= xa) and (pb.XP ~= xb), (pa.Kills - ka) .. "/" .. (pb.Kills - kb))
	end
	a.Character.Humanoid.Health = 0
	until_(12, function() return a.Character and a.Character:FindFirstChildOfClass("Humanoid") and a.Character.Humanoid.Health > 0 and Combat.rootOf(a) and (Combat.rootOf(a).Position - r.origin).Magnitude < 250 end)
	check("A falls, wakes on the same floor, B carries on", r.lives == 3 and a:GetAttribute("Run") == r.id and b:GetAttribute("Run") == r.id and (Combat.rootOf(a).Position - r.origin).Magnitude < 250, r.lives)
	Runs.devNext(a) task.wait(5)
	check("the next floor brings both", r.floorIdx == 2 and (Combat.rootOf(a).Position - r.origin).Magnitude < 250 and (Combat.rootOf(b).Position - r.origin).Magnitude < 250, r.floorIdx)
	Runs.devInvade(a, "spades") task.wait(5)
	local inv for x in Combat.enemies do if x.runId == r.id and x.invasion then inv = x end end
	check("an invader turns up for both", inv and R:InvokeClient(a, "has", inv.model) and R:InvokeClient(b, "has", inv.model), inv and inv.id)
	if inv then inv.hum.Health = 1 Combat.damageEnemy(inv, 10, a) task.wait(1)
		check("beating him is recorded for both", pa.Discoveries.spades and pb.Discoveries.spades and (pa.Discoveries.spades.beaten or 0) > 0 and (pb.Discoveries.spades.beaten or 0) > 0) end
	Runs.devSkip(a)
	check("the last floor has its boss", until_(20, function() return r.boss and r.boss.alive end), r.boss and r.boss.id)
	if r.boss then
		task.wait(3)
		-- the Black King's board: one of them on a pale square, one on a dark one, both standing still
		local king = r.boss
		if king.id ~= "blackking" then
			king.stunUntil = os.clock() + 60
			king = require(S.Enemies).spawn("blackking", CFrame.new(r.origin + Vector3.new(0, 6, -40)), r.id, { quiet = true, floor = r.origin })
		end
		go(a, r.origin + Vector3.new(9.5, 4, 47.5)) go(b, r.origin + Vector3.new(28.5, 4, 47.5))
		local ah, bh = a.Character.Humanoid, b.Character.Humanoid
		ah.Health, bh.Health = ah.MaxHealth, bh.MaxHealth
		king.lastSummon, king.lastBoard, king.stunUntil = os.clock(), -1e3, 0
		until_(6, function() return ah.Health < ah.MaxHealth or bh.Health < bh.MaxHealth end)
		local la, lb = ah.Health < ah.MaxHealth, bh.Health < bh.MaxHealth
		check("the board hits the one on that colour, not the other", la ~= lb, tostring(la) .. "/" .. tostring(lb))
		check("then the other colour's turn", until_(4, function() return ah.Health < ah.MaxHealth and bh.Health < bh.MaxHealth end), math.floor(ah.Health) .. "/" .. math.floor(bh.Health))
		until_(3, function() return not king.busy end)
		ah.Health, bh.Health = ah.MaxHealth, bh.MaxHealth
		king.hum.Health = king.hum.MaxHealth * 0.49
		check("at half health the fight turns, and neither can be hurt while it does", until_(5, function() return king.phase end) and Combat.state(a).iframe > os.clock() + 1 and Combat.state(b).iframe > os.clock() + 1)
		task.wait(2.6)
		if king ~= r.boss then king.alive = false Combat.enemies[king] = nil king.model:Destroy() else king.stunUntil = os.clock() + 60 end
		-- the Midnight Crew with two to fight: who Deuce throws at, who Droog's clean spot saves, who Slick's slice reaches
		for x in Combat.enemies do if x.runId == r.id and x ~= r.boss then x.alive = false Combat.enemies[x] = nil x.model:Destroy() end end
		local seen, real = {}, Combat.fx
		Combat.fx = function(kind, d) seen[kind] = seen[kind] or {} table.insert(seen[kind], d) return real(kind, d) end
		local function crew(id, last)
			ah.Health, bh.Health = ah.MaxHealth, bh.MaxHealth
			local e = require(S.Enemies).spawn(id, CFrame.new(r.origin + Vector3.new(20, 6, 30)), r.id, { quiet = true, floor = r.origin })
			e[last], e.stunUntil = -1e3, 0
			return e
		end
		local function gone(e) if e.root.Parent then e.alive = false Combat.enemies[e] = nil e.model:Destroy() end end
		go(a, r.origin + Vector3.new(0, 4, 47.5)) go(b, r.origin + Vector3.new(40, 4, 47.5))
		local e = crew("clubs", "lastBombs")
		until_(5, function() return seen.bomb and #seen.bomb >= 2 end)
		local n = { 0, 0 } for _, d in seen.bomb or {} do n[(d.to - Combat.rootOf(a).Position).Magnitude < 12 and 1 or 2] += 1 end
		check("Deuce throws at both of them", n[1] > 0 and n[2] > 0, n[1] .. "/" .. n[2])
		gone(e) task.wait(2)
		go(a, r.origin + Vector3.new(18, 4, 47.5)) go(b, r.origin + Vector3.new(22, 4, 47.5))
		e = crew("diamonds", "lastHoles")
		until_(5, function() return seen.holes end)
		if seen.holes then
			local d = seen.holes[1]
			go(a, d.clean[1] + Vector3.new(0, 3, 0))
			local out = false for _, c in d.clean do if (c - Combat.rootOf(b).Position).Magnitude < d.clear + 4 then out = true end end
			if out then go(b, d.pos + Vector3.new(0, 3, 0)) end
			until_(4, function() return bh.Health < bh.MaxHealth end) task.wait(0.8)
			check("the clean spot saves the one in it, not the other", ah.Health == ah.MaxHealth and bh.Health < bh.MaxHealth, math.floor(ah.Health) .. "/" .. math.floor(bh.Health))
		else check("Droog marks the floor", false) end
		gone(e) task.wait(0.5)
		go(a, r.origin + Vector3.new(18, 4, 34)) go(b, r.origin + Vector3.new(24, 4, 34))
		e = crew("spades", "lastWit")
		until_(6, function() return ah.Health < ah.MaxHealth and bh.Health < bh.MaxHealth end)
		check("Slick's slice reaches both", seen.witcue and ah.Health < ah.MaxHealth and bh.Health < bh.MaxHealth, math.floor(ah.Health) .. "/" .. math.floor(bh.Health))
		gone(e) task.wait(0.5)
		-- Bro cuts through both of them; Lil Cal takes turns, and turning round on him is his trouble, not theirs
		go(a, r.origin + Vector3.new(0, 4, 47.5)) go(b, r.origin + Vector3.new(30, 4, 47.5))
		e = crew("bro", "lastCuts")
		until_(5, function() return ah.Health < ah.MaxHealth and bh.Health < bh.MaxHealth end)
		check("Bro's lines go through both", seen.cutall and ah.Health < ah.MaxHealth and bh.Health < bh.MaxHealth, math.floor(ah.Health) .. "/" .. math.floor(bh.Health))
		gone(e) task.wait(0.5)
		e = crew("lilcal", "lastHaunt")
		until_(8, function() return seen.hauntoff or seen.caught end)
		local whom = {} for _, d in seen.peek or {} do whom[d.who] = true end
		check("Lil Cal turns up behind each of them", whom[a.Character] and whom[b.Character], #(seen.peek or {}))
		gone(e)
		Combat.fx = real
		local wa, wb = pa.Clears.battlefield or 0, pb.Clears.battlefield or 0
		r.boss.hum.Health = 1 Combat.damageEnemy(r.boss, 10, a) task.wait(1.5)
		check("the win counts for both", (pa.Clears.battlefield or 0) == wa + 1 and (pb.Clears.battlefield or 0) == wb + 1)
	end
	req(a, "leave") task.wait(1)
	check("A goes home, B is still in the session", not a:GetAttribute("Run") and b:GetAttribute("Run"))
	req(b, "leave") task.wait(1)
	check("the session closes when both have gone", not b:GetAttribute("Run"))

	-- a strife
	toGate()
	req(a, "pvpmode", "duel") req(b, "pvpmode", "team") task.wait(0.3)
	req(a, "ready") req(b, "ready")
	check("a 1 v 1 starts, and only the host picked it", until_(16, function() return a:GetAttribute("Match") and a:GetAttribute("Match") == b:GetAttribute("Match") end), tostring(a:GetAttribute("Match")))
	local m = Pvp.matches[a:GetAttribute("Match") or ""]
	if m then
		check("the mode is the host's", m.def.name == "1 V 1", m.def.name)
		until_(6, function() return m.entries[a] and m.entries[b] end) task.wait(4.5)
		check("both have the same health", a.Character.Humanoid.MaxHealth == b.Character.Humanoid.MaxHealth, a.Character.Humanoid.MaxHealth .. "/" .. b.Character.Humanoid.MaxHealth)
		local hb, ha = b.Character.Humanoid.Health, a.Character.Humanoid.Health
		Combat.damageEnemy(m.entries[b], 20, a) task.wait(0.3)
		check("A can hurt B", b.Character.Humanoid.Health < hb and a.Character.Humanoid.Health == ha, hb .. ">" .. b.Character.Humanoid.Health)
		local qa, qb, ra, rb = pa.Grist, pb.Grist, Content.rung(pa.XP), Content.rung(pb.XP)
		local function rungs(p, from) local g = 0 for r = from + 1, Content.rung(p.XP) do g += require(RS.Shared.Progress).rungGrist(r) end return g end
		Combat.damageEnemy(m.entries[b], 300, a) -- a win without a real fight only pays a quarter
		m.entries[b].hum.Health = 1 Combat.damageEnemy(m.entries[b], 50, a)
		until_(6, function() return m.over end) task.wait(0.5)
		check("the winner is paid 150 and 25 for the knockout, the loser 40, once", m.over and pa.Grist - qa == 175 + rungs(pa, ra) and pb.Grist - qb == 40 + rungs(pb, rb), (pa.Grist - qa) .. "/" .. (pb.Grist - qb) .. " of which rung-ups " .. rungs(pa, ra) .. "/" .. rungs(pb, rb))
		until_(12, function() return not a:GetAttribute("Match") and not b:GetAttribute("Match") and b.Character and Combat.rootOf(b) and Combat.rootOf(b).Position.Z > -1000 and Combat.rootOf(a).Position.Z > -1000 end)
		check("both are back in the lobby", Combat.rootOf(a) and Combat.rootOf(a).Position.Z > -1000 and Combat.rootOf(b) and Combat.rootOf(b).Position.Z > -1000)
	end

	-- somebody drops out in the middle
	task.wait(3) toGate() req(a, "ready") req(b, "ready")
	until_(28, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end)
	local r2 = Runs.get(a)
	if check("a second session starts", r2 ~= nil) then
		task.wait(4)
		local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
		check("no script errors on A's screen", #ea == 0, table.concat(ea, " | "):sub(1, 400)) check("no script errors on B's screen", #eb == 0, table.concat(eb, " | "):sub(1, 400))
		b:Kick("test over") task.wait(4)
		check("B drops out, A's session goes on", Runs.get(a) == r2 and r2.floor ~= nil and #Players:GetPlayers() == 1)
	end
end
local ok, why = pcall(run)
if not ok then say("FAIL the test itself stopped: " .. tostring(why)) end
check("no script errors on the server", #errs == 0, table.concat(errs, " | "):sub(1, 600))
say("END")
