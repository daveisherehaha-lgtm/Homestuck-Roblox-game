-- Two players, part 7: God Tier. Two trials at once, side by side; who rises and who doesn't; then a session with one God Tier in it: whose deeds count, whose bed it is,
-- the traits that touch somebody else, getting up once, and a strife, where none of that happens. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Research, Ascents = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Research), require(S.Ascents)
local As = require(RS.Shared.Ascents)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function req(pl, ...) task.wait(0.35) return ask(pl, "req", ...) end
local V = Vector3.new
local function look(pl, part, off) -- how often it went off. The arrival's own camera can still be in the way of a first press: then it is pressed again
	local at, pr = part.Position, part:FindFirstChildOfClass("ProximityPrompt")
	for try = 1, 4 do
		ask(pl, "stand", at + (off or V(0, 0.5, 6)), at) task.wait(0.9)
		local n = ask(pl, "use", pr)
		if n > 0 then return n end
		say("     no answer from " .. pr.ObjectText .. ", press " .. try .. ": " .. ask(pl, "why", pr)) task.wait(1)
	end
	return 0
end
local function named(root, name) for _, d in root:GetDescendants() do if d.Name == name then return d end end end

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	local function form(pl) return pl.Character and pl.Character:GetAttribute("Form") end

	------------------------------------------------------------------ the way there
	check("nobody can buy one, however rich", (function() pa.Grist = 999999 local ok = req(a, "buy", "john", "GT") return not ok and not pa.Owned.john_GT and pa.Grist == 999999 end)())
	check("or simply put it on", not req(a, "select", "john", "GT") and form(a) == "O")
	local ok, why = req(b, "ascend")
	check("the bed says what is missing", not ok and tostring(why):find("75%", 1, true), why)
	Ascents.dev(a, { id = "vriska", piece = "all" }) Ascents.dev(b, { id = "john", piece = "all" })
	check("one player's steps are not the other's", As.ready(pa, "vriska") and not As.ready(pb, "vriska") and As.ready(pb, "john") and not As.ready(pa, "john"))
	check("A plays Vriska", req(a, "select", "vriska", "O", true) and until_(12, function() return a.Character and a.Character:GetAttribute("CharId") == "vriska" and not a:GetAttribute("Transforming") end))
	task.wait(1)

	------------------------------------------------------------------ two trials at once
	local r1, r2
	task.spawn(function() r1 = { req(a, "ascend") } end) r2 = { req(b, "ascend") } until_(4, function() return r1 end)
	local ga, gb = Ascents.peek(a), Ascents.peek(b)
	if not check("both lie down at the same moment", r1[1] and r2[1] and ga and gb, tostring(r1[2]) .. " / " .. tostring(r2[2])) then return end
	task.wait(1.5)
	check("each has a place of their own", ga.slot ~= gb.slot and (a.Character:GetPivot().Position - b.Character:GetPivot().Position).Magnitude > 300 and not ask(a, "sees", b.Name))
	check("each wears what they are trying on, and owns none of it", form(a) == "GT" and form(b) == "GT" and not pa.Owned.vriska_GT and not pb.Owned.john_GT)
	check("nobody lies down twice", not req(a, "ascend") and Ascents.peek(a) == ga)
	until_(12, function() return ga.t0 and gb.t0 end)
	local D = As.vriska
	local lives = gb.lives
	for i = 1, D.n do -- stand by each die, and strike when it shows the 8
		if ga.gone or ga.won then break end
		ask(a, "go", ga.o + D.spot(i) + V(0, 3, 0)) task.wait(0.5)
		local t = ga:t() + 0.1
		while D.face(i, t) ~= 8 or D.face(i, t + 0.05) ~= 8 do t += 0.02 end
		while ga:t() < t do task.wait() end
		table.insert(ga.acts, t + 0.02)
		until_(1, function() return ga.n >= i or ga.gone end)
	end
	check("A stops all eight dice", ga.won, "n " .. tostring(ga.n) .. ", lives " .. tostring(ga.lives))
	check("B's trial goes on", Ascents.peek(b) == gb and not gb.won, "lives " .. lives .. " -> " .. gb.lives)
	check("A rises", until_(12, function() return pa.Owned.vriska_GT and not Ascents.peek(a) and form(a) == "GT" and not a:GetAttribute("Transforming") end) and pa.Form == "GT")
	check("B doesn't", not pb.Owned.vriska_GT and not pb.Owned.john_GT)
	check("B wakes up: as they were, and may try again", req(b, "leave") and until_(5, function() return not Ascents.peek(b) and form(b) == "O" and not b:GetAttribute("Zone") end) and As.ready(pb, "john") and not pb.Owned.john_GT)
	check("and is back in the lobby with A", until_(4, function() return (a.Character:GetPivot().Position - b.Character:GetPivot().Position).Magnitude < 200 end))
	check("going to the gate wakes you up too", req(b, "ascend") and Ascents.peek(b) ~= nil and (function() task.wait(1) req(b, "enter") return until_(4, function() return not Ascents.peek(b) and form(b) == "O" end) end)())
	ok = req(a, "ascend") check("A has nothing left to prove", not ok)

	------------------------------------------------------------------ a session: A in God Tier, B not
	Ascents.dev(b, { id = "john", piece = "forget" })
	for _, s in { "file", "rung", "deed" } do Ascents.dev(b, { id = "john", piece = s }) end
	task.wait(1.5)
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	task.wait(4)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 400 end
	local r = Runs.get(a)
	local floor = r.floor.model
	local function borrow(fid) for _, d in floor:GetChildren() do if d.Name:match("^Bed_") then d:Destroy() end end r.fid = fid Research.tell("furnish", r, r.here, {}) task.wait(0.6) end
	borrow("lowas")
	local bed = named(floor, "Bed_john")
	local slab = bed and bed:FindFirstChildWhichIsA("ProximityPrompt", true)
	check("John's bed is there for the one who needs it", bed ~= nil and not named(floor, "Bed_vriska"))
	check("A can look, and it isn't theirs", slab and look(a, slab.Parent) == 1 and not (pa.Ascent.john and pa.Ascent.john.bed))
	check("B finds it", slab and look(b, slab.Parent, V(0, 0.5, -6)) == 1 and pb.Ascent.john.bed == true and As.next(pb, "john") == "trial", As.next(pb, "john"))

	local function foe(by, dist, hp) -- one that stands still
		local e = Enemies.spawn("imp", CFrame.new(by.Character.HumanoidRootPart.Position + V(0, 4, 0)), r.id, { quiet = true })
		e.stunUntil = os.clock() + 1e5
		task.wait(0.1)
		e.root.Anchored = true e.root.CFrame = CFrame.new(by.Character.HumanoidRootPart.Position + V(0, 2, -dist))
		if hp then e.hum.MaxHealth, e.hum.Health = hp, hp end
		return e
	end
	local function be(pl, id, f) Data.get(pl).Selected, Data.get(pl).Form = id, f pl.Character:SetAttribute("CharId", id) pl.Character:SetAttribute("Form", f) end
	be(a, "aradia", "O") pa.Owned.aradia_O, pb.Owned.aradia_O = true, true
	local da, db = pa.Ascent.aradia and pa.Ascent.aradia.deed or 0, pb.Ascent.aradia and pb.Ascent.aradia.deed or 0
	local e = foe(a, 8) e.hum.Health = 1 Combat.damageEnemy(e, 50, a) task.wait(0.3)
	check("a foe A beats as Aradia counts for A's Aradia, not B's", pa.Ascent.aradia.deed == da + 1 and (pb.Ascent.aradia and pb.Ascent.aradia.deed or 0) == db, pa.Ascent.aradia.deed .. "/" .. db)
	be(a, "jane", "GT")
	b.Character:PivotTo(a.Character:GetPivot() * CFrame.new(6, 0, 0)) ask(b, "go", a.Character:GetPivot().Position + V(6, 0, 0)) task.wait(0.5)
	local hb = b.Character.Humanoid
	hb.Health = hb.MaxHealth * 0.4
	local h0 = hb.Health
	e = foe(a, 8) h0 = hb.Health e.hum.Health = 1 Combat.damageEnemy(e, 50, a)
	check("Jane's health is catching: B mends when A beats a foe", hb.Health > h0 + hb.MaxHealth * 0.035, (hb.Health - h0) / hb.MaxHealth)
	h0 = hb.Health e = foe(a, 8) h0 = hb.Health e.hum.Health = 1 Combat.damageEnemy(e, 50, b)
	check("but not when B does", hb.Health - h0 < hb.MaxHealth * 0.02, (hb.Health - h0) / hb.MaxHealth)
	be(a, "vriska", "GT") be(b, "john", "O")
	Combat.state(a).eighth = 0
	e = foe(a, 8, 1e6)
	for i = 1, 7 do Combat.damageEnemy(e, 10, i % 2 == 0 and a or b) end
	check("B's blows don't count towards her eighth", Combat.state(a).eighth == 3, Combat.state(a).eighth)
	for x in Combat.enemies do if x.alive and x.def and not x.def.boss then x.root.Anchored = true x.root.CFrame += V(0, 400, 0) end end

	Combat.state(a).iframe = 0 Combat.damagePlayer(a, 5000)
	local ha = a.Character.Humanoid
	check("A gets up again, half mended", ha.Health > 0 and math.abs(ha.Health / ha.MaxHealth - 0.5) < 0.05, ha.Health / ha.MaxHealth)
	Combat.state(b).iframe = 0 Combat.damagePlayer(b, 5000) task.wait(0.4)
	check("B, who isn't one, doesn't", not (b.Character and b.Character:FindFirstChild("Humanoid") and b.Character.Humanoid.Health > 0))
	task.wait(2.6)
	Combat.state(a).iframe = 0 Combat.damagePlayer(a, 5000) task.wait(0.4)
	check("and A not a second time", not (a.Character and a.Character:FindFirstChild("Humanoid") and a.Character.Humanoid.Health > 0))
	task.wait(4) req(a, "leave") req(b, "leave")
	until_(20, function() return not a:GetAttribute("Run") and not b:GetAttribute("Run") and a.Character and b.Character and a.Character:FindFirstChild("Humanoid") and b.Character:FindFirstChild("Humanoid") and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end)
	task.wait(3)

	------------------------------------------------------------------ a strife: even on purpose
	check("A is still God Tier in the lobby", form(a) == "GT", form(a))
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	req(a, "pvpmode", "duel") task.wait(0.3) req(a, "ready") req(b, "ready")
	check("a strife begins", until_(20, function() return a:GetAttribute("Match") and a:GetAttribute("Match") == b:GetAttribute("Match") end))
	task.wait(5)
	local st = Combat.state(a) st.eighth = 7
	local mult = Combat.gift(a, { hum = { Health = 1, MaxHealth = 10 }, root = b.Character.HumanoidRootPart, radius = 1 }, {}, st, 1, false)
	check("no trait in it", mult == 1 and st.eighth == 7, mult)
	check("and no getting up", not Combat.rise(a, st, a.Character.HumanoidRootPart, a.Character.Humanoid))
	req(a, "leave") req(b, "leave") task.wait(1)
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
