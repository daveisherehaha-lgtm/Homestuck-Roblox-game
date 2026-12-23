-- Two players, part 5: character files (Research). One follows a file, both share its echo, and everything else belongs to whoever found it. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Research = require(S.Data), require(S.Combat), require(S.Research)
local F = require(RS.Shared.Research)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function req(pl, ...) task.wait(0.3) return ask(pl, "req", ...) end
local function note(pl) return pl:GetAttribute("FileNote") or "" end
local Enemies, Foes = require(S.Enemies), require(RS.Shared.FoeFiles)
local function foes(pa, pb) -- files on everybody else: a fight together, judged for each of them
	local function up(id, off, far) -- one of them, `off` from A, with B `far` away
		pa.Foes[id], pb.Foes[id], pa.Discoveries[id], pb.Discoveries[id] = nil, nil, nil, nil
		local ra, rb = a.Character.HumanoidRootPart, b.Character.HumanoidRootPart
		for _, pl in { a, b } do local h = pl.Character.Humanoid h.Health = h.MaxHealth Combat.state(pl).iframe = os.clock() + 30 end
		ask(b, "stand", ra.Position + Vector3.new(far, 0.5, 0), ra.Position) task.wait(0.6)
		local e = Enemies.spawn(id, CFrame.lookAt(ra.Position + Vector3.new(0, 3, -off), ra.Position), a:GetAttribute("Run"), { quiet = true })
		e.stunUntil = os.clock() + 1e5
		task.wait(0.2)
		e.root.CFrame = CFrame.lookAt(ra.Position + Vector3.new(0, 1, -off), ra.Position)
		return e
	end
	local function down(e, by) e.hum.Health, e.mark = 1, nil Combat.damageEnemy(e, 50, by) task.wait(0.4) end
	local function has(id) local t = {} for _, p in { pa, pb } do table.insert(t, (Foes.has(p, id, "beaten") and "b" or "-") .. (Foes.has(p, id, "clean") and "c" or "-") .. (Foes.has(p, id, "feat") and "f" or "-")) end return table.concat(t, "/") end
	down(up("basilisk", 6, 5), a)
	check("a win counts for both, up close only for who landed it", has("basilisk") == "bcf/bc-", has("basilisk"))
	down(up("lich", 6, 5), b)
	check("being quick counts for both", has("lich") == "bcf/bcf", has("lich"))
	local e = up("cans", 6, 5)
	Combat.state(b).iframe = 0 Combat.damagePlayer(b, 45) Combat.state(b).iframe = os.clock() + 30
	down(e, a)
	check("B was hurt, so only A was clean", has("cans") == "bc-/b--", has("cans"))
	local g = pb.Foes.lich.paid
	check("halfway pays once each", pa.Foes.lich.paid == 50 and g == 50 and pb.Foes.cans == nil, tostring(g))
end
local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	check("each has their own files", pa.Files ~= pb.Files and next(pa.Files) == nil and next(pb.Files) == nil)
	Data.addGrist(a, 5000) Data.addGrist(b, 5000)
	local ok, msg = req(a, "buy", "karkat", "O")
	check("a damaged file can't be alchemized", not ok and not pa.Owned.karkat_O, msg)
	ok = req(a, "track", "karkat")
	check("A follows Karkat, B follows nobody", ok and pa.Track == "karkat" and not pb.Track)

	req(a, "enter") task.wait(1.6) req(b, "enter") task.wait(1.4)
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end), tostring(a:GetAttribute("Run")) .. "/" .. tostring(b:GetAttribute("Run")))
	check("it goes to Karkat's hive for both", until_(10, function() return a:GetAttribute("Floor") == "karkathive" and b:GetAttribute("Floor") == "karkathive" end), tostring(a:GetAttribute("Floor")) .. "/" .. tostring(b:GetAttribute("Floor")))
	task.wait(3)
	local mark, thing
	for _, d in workspace:GetDescendants() do if d.Name == "Echo" then mark = d elseif d.Name == "Item_karkat" then thing = d end end
	check("the echo and his object are there for both", mark and thing and ask(a, "has", mark) and ask(b, "has", mark) and ask(a, "has", thing) and ask(b, "has", thing))
	check("both see an echo standing", ask(a, "echo") and ask(b, "echo"), tostring(ask(a, "echo")) .. "/" .. tostring(ask(b, "echo")))
	check("A's slip has both, B's only the echo", note(a):find("ECHO") and note(a):find("SOMETHING OF KARKAT'S") and note(b):find("ECHO") and not note(b):find("SOMETHING"), note(a) .. " // " .. note(b))
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 200 end

	local n = 0 -- A beats five beside the echo, B none
	until_(25, function()
		for e in Combat.enemies do
			if e.alive and not e.dummy and e.runId == a:GetAttribute("Run") and n < F.ECHO_KILLS then
				e.root.CFrame = CFrame.new(mark.Position + Vector3.new(6, 4, 0))
				e.hum.Health, e.mark = 1, nil
				Combat.damageEnemy(e, 50, a)
				n += 1 task.wait(0.3)
			end
		end
		return n >= F.ECHO_KILLS
	end)
	check("the echo settles, and both have it", until_(3, function() return F.has(pa, "karkat", "echo") and F.has(pb, "karkat", "echo") end), n .. " beaten")
	local g = pb.Grist

	local at = thing.Look.Position
	ask(a, "stand", at + Vector3.new(0, 0.5, 6), at) task.wait(1)
	check("A looks closer", ask(a, "use", thing.Look.ProximityPrompt) == 1)
	check("A has the object, B hasn't, and it's still there", F.has(pa, "karkat", "item") and not F.has(pb, "karkat", "item") and thing.Parent ~= nil)
	local list, right = F.choices("karkat")
	ok, msg = req(b, "answer", "karkat", right)
	check("B can't talk to him yet", not ok, msg)
	ask(a, "stand", at + Vector3.new(14, 0.5, 6), at) ask(b, "stand", at + Vector3.new(0, 0.5, 6), at) task.wait(1)
	check("B finds it too", ask(b, "use", thing.Look.ProximityPrompt) == 1 and F.has(pb, "karkat", "item"))
	ok, msg = req(b, "answer", "karkat", right % #list + 1)
	check("B gets it wrong, he goes quiet", not ok and not F.has(pb, "karkat", "talk"), msg)
	ok, msg = req(b, "answer", "karkat", right)
	check("and stays quiet for B", not ok and not F.has(pb, "karkat", "talk"), msg)
	ok, msg = req(a, "answer", "karkat", right)
	check("but A can still answer", ok and F.has(pa, "karkat", "talk"), msg)
	check("45% and 30%", F.percent(pa, "karkat") == 45 and F.percent(pb, "karkat") == 30, F.percent(pa, "karkat") .. "/" .. F.percent(pb, "karkat"))
	check("milestones paid once each", pa.Files.karkat.paid == 25 and pb.Files.karkat.paid == 25 and pb.Grist >= g, pa.Files.karkat.paid .. "/" .. pb.Files.karkat.paid)

	Research.find(a, "karkat", "page") -- 55%: now he can be alchemized
	foes(pa, pb)
	req(a, "leave") task.wait(2)
	check("A's slip goes with the session, B's stays", note(a) == "" and b:GetAttribute("Run") ~= nil and a:GetAttribute("Run") == nil, note(a) .. "/" .. note(b))
	ok, msg = req(a, "buy", "karkat", "O")
	check("A alchemizes Karkat", ok and pa.Owned.karkat_O and not pb.Owned.karkat_O, msg)
	req(b, "leave") task.wait(1.5)
	ok, msg = req(b, "buy", "karkat", "O")
	check("B still can't", not ok, msg)

	pa.Clears[F.files.john.home] = 1
	for _, d in F.pieces do if d.id == "play" then pa.Files.john = pa.Files.john or {} pa.Files.john.play = F.PLAY elseif d.id ~= "place" then Research.find(a, "john", d.id) end end
	Research.check(a)
	check("A's file on John is complete", F.percent(pa, "john") == 100 and pa.Files.john.paid == 100 and F.percent(pb, "john") == 0)
	ok = req(a, "title", "john")
	local bad = req(b, "title", "john")
	local function under(pl) for _, d in pl.Character:GetDescendants() do if d.Name == "Under" and d:IsA("TextLabel") then return d.Text end end return "" end
	check("A can send for Slick, not for an imp, nor for the Condesce before a session is won", req(a, "track", "foe_spades") and pa.Track == "foe_spades" and not req(a, "track", "foe_imp") and not (pb.Clears.battlefield or req(b, "track", "foe_condesce")))
	check("A wears the title, B can't", ok and not bad and under(a):find(F.files.john.title, 1, true) and not under(b):find(F.files.john.title, 1, true), under(a) .. " / " .. under(b))
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
