-- Two players, part 13: what happens on a floor (shared/Events), the boons, and how a boss fight turns (shared/Bosses), when there are two of you. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Events, Boons = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Events), require(RS.Shared.Boons)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function req(pl, ...) task.wait(0.35) return ask(pl, "req", ...) end
local V = Vector3.new
local function use(pl, action) -- presses the prompt that says so
	local pr for _, d in Runs.get(pl).floor.model:GetDescendants() do if d:IsA("ProximityPrompt") and d.ActionText:find(action, 1, true) then pr = d end end
	if not pr then return -1 end
	local at = pr.Parent.Position
	for _ = 1, 4 do
		ask(pl, "stand", at + (V(at.X, 0, at.Z) - V(800, 0, 4000)).Unit * -5 + V(0, 1, 0), at) task.wait(0.8)
		local n = ask(pl, "use", pr)
		if n > 0 then return n end
		say("     no answer from " .. action .. ": " .. ask(pl, "why", pr)) task.wait(0.8)
	end
	return 0
end
local function wipe(id) for e in Combat.enemies do if e.runId == id and not e.dummy and not e.def.boss then e.alive = false Combat.enemies[e] = nil e.model:Destroy() end end end
local function gods(s) for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + s end end

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	Events.force = { "none" }
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	task.wait(4)
	local r = Runs.get(a)
	r.floors = { r.floors[1], "lowas", "lowas", "lowas", "lowas", "battlefield" }
	pa.Grist, pb.Grist = 50000, 50000
	local function to(event, twist) Events.force = { event, twist } Runs.devNext(a) task.wait(1) gods(600) end

	------------------------------------------------------------------ the choice: one answers for both
	to("choice")
	r.lives = 2
	local wa, wb = Runs.waiting(a), Runs.waiting(b)
	check("both are asked", until_(14, function() return r.ev and r.ev.model and r.ev.model.Parent end))
	wipe(r.id)
	check("A gives up a dream self", use(a, "Give up a dream self") == 1 and r.lives == 1, r.lives)
	check("and both get a strong boon", Runs.waiting(a) >= wa + 1 and Runs.waiting(b) >= wb + 1, Runs.waiting(a) - wa .. "/" .. Runs.waiting(b) - wb)
	check("it is asked only once", r.ev.model.Parent == nil and pa.Secrets.choice and pb.Secrets.choice)

	------------------------------------------------------------------ the stall: each has their own purse
	to("stall") task.wait(4) wipe(r.id)
	wa, wb = Runs.waiting(a), Runs.waiting(b)
	local ga, gb = pa.Grist, pb.Grist
	check("A buys a boon, and only A pays", use(a, "Buy a boon") == 1 and pa.Grist < ga and Runs.waiting(a) == wa + 1 and Runs.waiting(b) == wb and pb.Grist >= gb, (pa.Grist - ga) .. "/" .. (pb.Grist - gb))
	ga = pa.Grist
	use(a, "Buy a boon")
	check("one each: not A again", pa.Grist >= ga and Runs.waiting(a) == wa + 1)
	check("but B can", use(b, "Buy a boon") == 1 and Runs.waiting(b) == wb + 1)

	------------------------------------------------------------------ against the clock, with the lights out
	to("clock", "dark") task.wait(1)
	check("the lights are out for both", a:GetAttribute("Twist") == "dark" and b:GetAttribute("Twist") == "dark")
	wa, wb = Runs.waiting(a), Runs.waiting(b)
	r.kills, r.target = math.max(r.kills or 0, 1), 0
	check("in time: a boon each", until_(5, function() return r.ev.won end) and Runs.waiting(a) > wa and Runs.waiting(b) > wb, Runs.waiting(a) - wa .. "/" .. Runs.waiting(b) - wb)

	------------------------------------------------------------------ incoming commands: more to do for two, and both are paid
	to("orders") wipe(r.id)
	check("the first command comes", until_(12, function() return r.ev.now end), r.ev.now and r.ev.now.text)
	local o = r.ev.now
	check("it asks more of two", o and r.ev.want == o.n + o.each, r.ev.want)
	ga, gb = pa.Grist, pb.Grist
	r.ev.n, r.ev.calm = 1e4, os.clock() - 1e4
	check("followed: both are paid", until_(2, function() return r.ev.got == 1 end) and pa.Grist > ga and pb.Grist > gb, (pa.Grist - ga) .. "/" .. (pb.Grist - gb))

	------------------------------------------------------------------ a boss, for two
	to("none")
	local king = until_(12, function() return r.boss end)
	check("the Black King comes", king and king.id == "blackking" and king.hum.MaxHealth > king.def.hp * 1.5, king and math.floor(king.hum.MaxHealth))
	check("nobody is still in the dark", a:GetAttribute("Twist") == nil and b:GetAttribute("Twist") == nil)
	task.wait(5)
	king.hum.Health = king.hum.MaxHealth * 0.74
	check("the edge goes", until_(8, function() return king.rim == 95 end), king.rim)
	king.stunUntil = os.clock() + 4
	Combat.state(b).iframe = 0
	b.Character:PivotTo(CFrame.new(king.floor + V(103, 4, 60))) a.Character:PivotTo(CFrame.new(king.floor + V(30, 4, 60)))
	local hb = b.Character.Humanoid.Health
	task.wait(1.4)
	check("whoever stands where it was is hurt", b.Character.Humanoid.Health < hb - 5, math.floor(hb) .. " -> " .. math.floor(b.Character.Humanoid.Health))
	gods(600)
	king.hum.Health = king.hum.MaxHealth * 0.49
	check("he turns, once, for both", until_(12, function() return king.phase end))
	local n = 0
	for _ = 1, 260 do -- lead his meteors onto him, one each
		for _, pl in { a, b } do pl.Character:PivotTo(CFrame.new(king.root.Position.X + (pl == a and 4 or -4), king.floor.Y + 4, king.root.Position.Z + 3)) end
		task.wait(0.15) n = king.backfires or 0
		if n >= 3 then break end
	end
	check("his own meteors hit him", n >= 3, n)
	Combat.damageEnemy(king, 1e7, a, {})
	check("beaten, and the secret is both of theirs", until_(5, function() return pa.Secrets.reckoned and pb.Secrets.reckoned end))
	check("both have it on record", until_(3, function() return (pa.Discoveries.blackking or {}).beaten == 1 and (pb.Discoveries.blackking or {}).beaten == 1 end))
end
local ok, err = pcall(run)
Events.force = nil
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
