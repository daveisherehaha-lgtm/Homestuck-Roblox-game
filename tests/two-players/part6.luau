-- Two players, part 6: the Ancestor Archive. How each ancestor is found (in a session and in the lobby), then two players inside one page: who gets what when it
-- closes, what happens to somebody who falls, and the ways out. The floors are borrowed: one session, told that it is standing on each ancestor's floor in turn. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Research, Archive = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Research), require(S.Archive)
local An = require(RS.Shared.Ancestors)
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
	local function has(id, piece) return (An.has(pa, id, piece) and "A" or "-") .. (An.has(pb, id, piece) and "B" or "-") end
	check("nobody knows any of them", next(pa.Anc) == nil and next(pb.Anc) == nil and pa.Anc ~= pb.Anc)
	check("only the journal can be followed yet", not req(a, "track", "anc_redglare") and not req(a, "track", "anc_nobody") and req(a, "track", "anc_mindfang"))
	check("no heirloom and no title without a file", not req(a, "heirloom", "mindfang") and not req(a, "title", "anc_mindfang") and pa.Heirloom == nil)

	------------------------------------------------------------------ a session
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	check("following her leads to Vriska's hive", until_(10, function() return a:GetAttribute("Floor") == "vriskahive" and b:GetAttribute("Floor") == "vriskahive" end), a:GetAttribute("Floor"))
	task.wait(2.5)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 400 end
	local r = Runs.get(a)
	local floor = r.floor.model
	local function borrow(fid) -- what the floor before had goes first, or two prompts could stand side by side
		for _, d in floor:GetChildren() do if d.Name:match("^Journal_") or d.Name:match("^AncPage_") or d.Name:match("^Evidence_") or d.Name:match("^Crypt_") then d:Destroy() end end
		r.fid = fid Research.hook.furnish(r, r.here, {}) task.wait(0.6)
	end
	local book = named(floor, "Journal_mindfang")
	check("the journal lies in her hive", book ~= nil)
	check("A reads it", book and look(a, book.Look) == 1 and has("mindfang", "found") == "A-", has("mindfang", "found"))
	check("B reads it too", book and look(b, book.Look, V(0, 0.5, -6)) == 1 and has("mindfang", "found") == "AB", has("mindfang", "found"))
	local n
	check("that tells them of four others, not of the last three", An.told(pa, "dualscar") and An.told(pa, "redglare") and An.told(pa, "darkleer") and not An.told(pa, "highblood") and not An.told(pa, "summoner") and not An.told(pa, "condesce"))
	borrow("eridanhive")
	local pageM = named(floor, "AncPage_mindfang")
	check("her page is at her rival's", pageM and look(a, pageM.Look) == 1 and has("mindfang", "page") == "A-", has("mindfang", "page"))

	local function shot(by, far) -- somebody beats an imp that far away
		local root = by.Character.HumanoidRootPart
		local e = Enemies.spawn("imp", CFrame.new(root.Position + V(0, 4, 0)), r.id, { quiet = true })
		e.stunUntil = os.clock() + 1e5
		task.wait(0.1)
		e.root.Anchored = true e.root.CFrame = CFrame.new(root.Position + V(0, 2, -far))
		task.wait(0.05)
		e.hum.Health = 1 Combat.damageEnemy(e, 50, by) task.wait(0.3)
	end
	shot(a, 45) shot(a, 45) shot(a, 6) shot(a, 45) shot(a, 45)
	check("two good shots, a close one and two more: not him yet", has("dualscar", "found") == "--")
	shot(a, 45)
	check("three in a row on his descendant's floor", has("dualscar", "found") == "A-", has("dualscar", "found"))
	for _ = 1, 3 do shot(b, 45) end
	check("and B by B's own", has("dualscar", "found") == "AB")

	borrow("terezihive")
	local cane = named(floor, "Evidence_redglare")
	check("evidence at Terezi's", cane and look(a, cane.Look) == 1 and (pa.Anc.redglare or {}).proof == true and has("redglare", "found") == "--")

	borrow("equiushive")
	local crypts = {}
	for _, d in floor:GetChildren() do local id = d.Name:match("^Crypt_(.+)") if id then crypts[id] = d end end
	check("four crypts", crypts.darkleer and crypts.mindfang and crypts.highblood and crypts.dualscar)
	local function slab(m) for _, d in m:GetDescendants() do if d:IsA("ProximityPrompt") then return d.Parent end end end
	local function stand(s) return s.CFrame:VectorToWorldSpace(V(0, 0, -6)) end
	local s = slab(crypts.mindfang)
	local function guards() local k = 0 for e in Combat.enemies do if e.id == "ogre" and e.alive and e.runId == r.id and os.clock() - e.born < 2.5 and (e.root.Position - s.Position).Magnitude < 26 then k += 1 end end return k end -- the floor has ogres of its own
	n = guards()
	local opened = look(a, s, stand(s))
	local m = guards()
	check("the wrong one is not empty", opened == 1 and m > n and has("darkleer", "found") == "--", n .. " -> " .. m)
	s = slab(crypts.darkleer)
	check("the arrow is his", look(a, s, stand(s)) == 1 and has("darkleer", "found") == "A-", has("darkleer", "found"))

	r.fid = "tavroshive"
	local real = a:GetAttribute("Companions")
	a:SetAttribute("Companions", "casey")
	local e0 = { root = { Position = a.Character:GetPivot().Position } }
	for _ = 1, 5 do Research.hook.killed(r, e0, a, true) end
	check("the last one stays quiet until her page is closed", has("summoner", "found") == "--")
	pa.Anc.mindfang.won = 1
	for _ = 1, 4 do Research.hook.killed(r, e0, a, true) end
	Research.hook.killed(r, e0, a, false)
	check("four from the air and one from the ground", has("summoner", "found") == "--")
	Research.hook.killed(r, e0, a, true)
	check("five from the air, with a friend along", has("summoner", "found") == "A-", has("summoner", "found"))
	pa.Anc.mindfang.won = nil
	a:SetAttribute("Companions", real)

	r.fid = "feferihive"
	Research.hook.cleared(r) task.wait(3)
	check("no call from her ship for a stranger", has("condesce", "found") == "--")
	for i, id in { "dualscar", "redglare", "darkleer" } do pa.Anc[id] = pa.Anc[id] or {} pa.Anc[id].won = 1 end
	pa.Discoveries.condesce = pa.Discoveries.condesce or {} pa.Discoveries.condesce.beaten = 1
	Research.hook.cleared(r)
	check("she calls whoever has beaten her and closed three pages", until_(5, function() return has("condesce", "found") == "A-" end), has("condesce", "found"))
	for _, id in { "dualscar", "redglare", "darkleer" } do pa.Anc[id].won = nil end

	pa.Anc.mindfang.work = 0 -- the blows above were lucky now and then
	Research.hook.count(a, "crits", 87)
	local w = An.has(pa, "mindfang", "work") Research.hook.count(a, "crits", 1)
	check("88 lucky hits, A's alone", not w and has("mindfang", "work") == "A-")
	task.spawn(req, b, "leave") req(a, "leave") task.wait(2)
	check("both are home", not a:GetAttribute("Run") and not b:GetAttribute("Run"))

	------------------------------------------------------------------ the lobby
	local world, honked = workspace.World, false
	pb.Anc.dualscar.won = 1 -- so that B has heard of the joke
	task.spawn(function()
		local pile for _, d in world.Hangout:GetDescendants() do if d:IsA("ProximityPrompt") and d.ObjectText == "HORN PILE" then pile = d.Parent end end
		for _ = 1, 11 do
			if not pile or An.has(pb, "highblood", "found") then break end
			ask(b, "go", pile.Position + V(0, 7, 0)) task.wait(1.75)
		end
		pb.Anc.dualscar.won = nil
		honked = true
	end)
	local judge for _, d in world:GetDescendants() do if d:IsA("ProximityPrompt") and d.ObjectText == "THE COURT" then judge = d.Parent end end
	check("the court hears the case", judge and look(a, judge, judge.CFrame:VectorToWorldSpace(V(0, 0.5, -5))) == 1 and has("redglare", "found") == "A-", has("redglare", "found"))
	until_(25, function() return honked end)
	check("eight honks", has("highblood", "found") == "-B", has("highblood", "found"))

	------------------------------------------------------------------ the archive and a page
	check("in, from the lobby", req(a, "archive") and req(b, "archive") and a:GetAttribute("Archive") and b:GetAttribute("Archive"))
	local slots, inside, begin = Archive.peek()
	pb.Anc.mindfang = nil
	Archive.step(b, "mindfang") task.wait(0.3)
	check("a blank page lets nobody in", not inside[b] and next(slots) == nil)
	Archive.step(a, "mindfang") task.wait(0.6)
	Archive.step(b, "mindfang") task.wait(0.8)
	local pg = inside[a]
	check("A opens it, B can follow", pg and inside[b] == pg and a:GetAttribute("Zone") == b:GetAttribute("Zone"))
	local hp = pg.e.hum.MaxHealth
	begin(pg) task.wait(5)
	check("she has more health for two", math.abs(pg.e.hum.MaxHealth / hp - 1.6) < 0.01, hp .. " -> " .. pg.e.hum.MaxHealth)
	check("the menu says how to leave", ask(a, "pagemenu") and ask(b, "pagemenu"))
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 300 end
	Combat.state(b).iframe = 0 Combat.damagePlayer(b, 5000)
	check("B falls: back in the archive, the fight goes on", until_(9, function() return not inside[b] and b.Character and b.Character:FindFirstChild("Humanoid") and b.Character.Humanoid.Health > 0 and (b.Character:GetPivot().Position - a.Character:GetPivot().Position).Magnitude > 500 end) and b:GetAttribute("Archive") and inside[a] == pg and not pg.over)
	Archive.step(b, "mindfang") task.wait(0.3)
	check("nobody can follow once it has started", not inside[b])
	pg.e.struck(a, "dice")
	local g = pa.Grist
	pg.e.hum.Health = 1 Combat.damageEnemy(pg.e, 50, a) task.wait(1)
	check("A closes it, without the extra: a die hit A", has("mindfang", "won") == "A-" and has("mindfang", "goal") == "--" and pa.Grist > g, has("mindfang", "won") .. " " .. has("mindfang", "goal"))
	check("and is turned out of it by itself", until_(10, function() return not inside[a] end) and a:GetAttribute("Archive") and until_(3, function() return next(slots) == nil end))

	Archive.find(b, "mindfang", "found") task.wait(0.3)
	Archive.step(b, "mindfang") task.wait(0.4) Archive.step(a, "mindfang") task.wait(0.8)
	pg = inside[b]
	begin(pg) task.wait(4.6)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 300 end
	pg.e.hum.Health = 1 Combat.damageEnemy(pg.e, 50, b) task.wait(1)
	check("a clean win counts for both, whoever lands it", has("mindfang", "won") == "AB" and has("mindfang", "goal") == "AB" and pa.Anc.mindfang.won == 2, has("mindfang", "won") .. " " .. has("mindfang", "goal"))
	check("the way out is on the floor", look(b, pg.arena.Out, V(0, 3, -4)) == 1 and not inside[b] and inside[a] == pg)
	check("LEAVE is the page first, then the archive", req(a, "leave") and not inside[a] and a:GetAttribute("Archive"))

	Archive.step(b, "highblood") task.wait(0.6)
	pg = inside[b]
	check("each opens their own", pg ~= nil and pg.id == "highblood")
	Archive.step(a, "highblood") task.wait(0.6)
	begin(pg) task.wait(4.6)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 300 end
	pg.e.hum.Health = 1 Combat.damageEnemy(pg.e, 50, a) task.wait(0.8)
	check("a guest has the fight, not the file", has("highblood", "won") == "-B" and pa.Anc.highblood == nil)
	req(a, "leave") req(b, "leave") task.wait(0.4)
	check("nothing is left open", next(slots) == nil and next(inside) == nil)

	------------------------------------------------------------------ what it is worth
	Archive.find(a, "mindfang", "heir")
	check("A's file on her is complete", An.percent(pa, "mindfang") == 100 and pa.Anc.mindfang.paid == 100 and pa.Heirloom == "mindfang", An.percent(pa, "mindfang"))
	check("the title is A's, not B's", req(a, "title", "anc_mindfang") and not req(b, "title", "anc_mindfang"))
	check("so is the heirloom", not req(b, "heirloom", "mindfang") and req(a, "heirloom", false) and pa.Heirloom == nil and req(a, "heirloom", "mindfang"))
	Archive.leave(a) Archive.leave(b) task.wait(1)
	check("out into the reading room", not a:GetAttribute("Archive") and a:GetAttribute("Gallery"))
	for _, pl in { a, b } do if pl:GetAttribute("Gallery") then require(S.Gallery).leave(pl) end end
	task.wait(0.6)
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	task.spawn(req, a, "ready") req(b, "ready")
	until_(40, function() return a:GetAttribute("Run") and b:GetAttribute("Run") end)
	check("the heirloom is in A's session from the start, not in B's", Data.boons(a).anc_mindfang == 1 and Data.boons(b).anc_mindfang == nil)
	req(a, "leave") req(b, "leave") task.wait(0.5)
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
