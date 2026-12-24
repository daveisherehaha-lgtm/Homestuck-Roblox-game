-- Two players, part 9: the Lands, the drifting Dream Bubbles, connections and secrets. A quest is each player's own though they stand in one place; a scene is heard by
-- whoever is there and by nobody else; a bubble that goes takes whoever is in it and puts them back. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Research, Cards = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Research), require(S.Cards)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function req(pl, ...) task.wait(0.35) return ask(pl, "req", ...) end
local V = Vector3.new
local function look(pl, part, off) -- how often it went off. The arrival's own camera can still be in the way of a first press: then it is pressed again
	local pr = part:FindFirstChildOfClass("ProximityPrompt")
	for try = 1, 4 do
		local at = part.Position -- each time: consorts walk about
		ask(pl, "stand", at + (off or V(0, 0.5, 6)), at) task.wait(0.9)
		local n = ask(pl, "use", pr)
		if n > 0 then return n end
		say("     no answer from " .. pr.ObjectText .. ", press " .. try .. ": " .. ask(pl, "why", pr)) task.wait(1)
	end
	return 0
end

local Adventure, Lands, Drift, Bonds, Dreams = require(S.Adventure), require(S.Lands), require(S.Drift), require(S.Bonds), require(S.Dreams)
local L, Content = require(RS.Shared.Bonds), require(RS.Shared.Content)
local function prompt(model, action, object, n) -- the n-th prompt that says so
	for _, q in model:GetDescendants() do
		if q:IsA("ProximityPrompt") and (not action or q.ActionText == action) and (not object or q.ObjectText == object) then n = (n or 1) - 1 if n == 0 then return q.Parent end end
	end
end
local function press(pl, part) return part and look(pl, part, V(0, 0.5, 5)) or 0 end

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	pa.Bonds, pb.Bonds, pa.Secrets, pb.Secrets, pa.White, pb.White, pa.Ghosts, pb.Ghosts, pa.BondPay, pb.BondPay, pa.Adventure, pb.Adventure = {}, {}, {}, {}, {}, {}, {}, {}, 0, 0, {}, {}

	------------------------------------------------------------------ Frost and Frogs: one place, two quests
	Adventure.go(a, "lofaf") Adventure.go(b, "lofaf") task.wait(2.5)
	local F = workspace.World.Floor_lofaf
	check("both arrive, and see each other", a:GetAttribute("Floor") == "lofaf" and b:GetAttribute("Zone") == "adv_lofaf" and ask(a, "sees", b.Name) and ask(b, "sees", a.Name))
	local frog = F.Frog1.Mid
	check("a frog isn't anybody's before there is a quest", press(a, frog) == 1 and not (pa.Adventure.lofaf or {}).quest and next(pa.Adventure.lofaf.got) == nil)
	local keeper = prompt(F, "Talk", "THE FROG KEEPER")
	check("A talks to the keeper", press(a, keeper) == 1)
	req(a, "talk", 1) -- the first time it says it knows John (server/Life)
	check("and takes it on; B hasn't", req(a, "talk", 1) and pa.Adventure.lofaf.quest == "started" and not (pb.Adventure.lofaf or {}).quest)
	req(a, "talk", 0)
	check("A picks one up", press(a, frog) == 1 and pa.Adventure.lofaf.got.f1 == true)
	check("it is gone for A and still there for B", until_(3, function() return not ask(a, "prompton", frog) end) and ask(b, "prompton", frog))
	for i = 2, 5 do pa.Adventure.lofaf.got["f" .. i] = true end
	local g = pa.Grist
	press(a, keeper) req(a, "talk", 1)
	check("all five, and A is paid", pa.Adventure.lofaf.quest == "done" and pa.Grist >= g + 150, pa.Grist - g) -- a new rung can pay on top
	g = pa.Grist press(a, keeper) req(a, "talk", 1) req(a, "talk", 1)
	check("only once", pa.Grist == g)
	local long = prompt(F, "Talk", "THE ONE WITH THE LONG MEMORY")
	check("somebody tells B about two people", press(b, long) == 1 and L.has(pb, "dave_jade") and not L.has(pa, "dave_jade"))
	req(b, "talk", 0)
	check("B finds the frog that sings it wrong", press(b, prompt(F, "Listen", "A FROG IN THE CHOIR", 5)) == 1 and pb.Secrets.frogsong == true and not pa.Secrets.frogsong)

	------------------------------------------------------------------ on, and on
	Adventure.go(a, "lolar") Adventure.go(b, "lohac") task.wait(2.5)
	check("they can be in two Lands", a:GetAttribute("Floor") == "lolar" and b:GetAttribute("Floor") == "lohac")
	local W = workspace.World.Floor_lolar
	press(a, prompt(W, "Talk", "THE KEEPER OF THE TUNE")) req(a, "talk", 1) req(a, "talk", 1)
	local order = { 1, 2, 3, 4, 5 } Random.new(a.UserId):Shuffle(order)
	local NAME = { "ROSE", "GOLD", "GREEN", "BLUE", "VIOLET" }
	press(a, prompt(W, "Ring", "THE " .. NAME[order[2]] .. " CHIME"))
	for i = 1, 4 do press(a, prompt(W, "Ring", "THE " .. NAME[order[i]] .. " CHIME")) end
	check("A plays the rain its tune", pa.Adventure.lolar.got.tune == true)
	local H = workspace.World.Floor_lohac
	pb.Adventure.lohac = { quest = "started", got = {} }
	local clock = prompt(H, "Stop it at twelve", "CLOCK 1")
	ask(b, "stand", clock.Position + V(5, 0.5, 0), clock.Position) task.wait(0.5)
	until_(8, function() local t = workspace:GetServerTimeNow() / Lands.PERIOD[1] % 1 return t > 0.45 and t < 0.5 end)
	ask(b, "use", clock:FindFirstChildOfClass("ProximityPrompt"))
	check("a clock stopped at the wrong time doesn't stop", not pb.Adventure.lohac.got.c1)
	for _ = 1, 3 do
		until_(8, function() local t = workspace:GetServerTimeNow() / Lands.PERIOD[1] % 1 return t > 0.9 and t < 0.93 end)
		ask(b, "use", clock:FindFirstChildOfClass("ProximityPrompt"))
		if pb.Adventure.lohac.got.c1 then break end
	end
	check("and at twelve it does", pb.Adventure.lohac.got.c1 == true)
	check("nobody starts a session from out here by walking off", not a:GetAttribute("Run"))
	Adventure.leave(a) Adventure.leave(b) task.wait(1.5)
	check("both are home", not a:GetAttribute("Floor") and not b:GetAttribute("Zone") and not a:GetAttribute("Safe"))

	------------------------------------------------------------------ the bubbles
	Dreams.enter(a) Dreams.enter(b) task.wait(1)
	Drift.dev(1, "vriska_terezi") Drift.dev(2, "still") Drift.dev(3, "karkat_gamzee") Drift.dev("ghost", "aranea")
	local at = Drift.berths[1].c.Position
	ask(b, "stand", Content.DREAMS + V(0, 4, 8), Content.DREAMS) task.wait(0.5)
	check("A asks to listen", press(a, Drift.berths[1].model.Scene) == 1)
	check("A hears it to the end and knows", until_(20, function() return L.has(pa, "vriska_terezi") end) and not L.has(pb, "vriska_terezi"))
	ask(b, "stand", at + V(6, 3, 4), at) task.wait(0.5)
	g = pa.Grist press(a, Drift.berths[1].model.Scene)
	check("B is there the second time; A isn't paid twice", until_(20, function() return L.has(pb, "vriska_terezi") end) and pa.Grist == g, pa.Grist - g)
	local cards = 0 for _ in pa.Cards do cards += 1 end
	press(a, prompt(Drift.berths[1].model, "Pick up"))
	local after = 0 for _ in pa.Cards do after += 1 end
	check("what was left behind is one card, for A", after == cards + 1, after - cards)
	check("and is still there for B", prompt(Drift.berths[1].model, "Pick up") ~= nil and press(b, prompt(Drift.berths[1].model, "Pick up")) == 1)
	ask(a, "stand", at + V(-4, 3, 0), at) ask(b, "stand", Content.DREAMS + V(-8, 4, 6), Content.DREAMS + V(-13, 1, 4)) task.wait(0.5)
	Drift.dev(1, "go")
	check("the bubble lets go, and A with it", until_(20, function() return pa.Secrets.adrift == true end) and until_(2, function() return (a.Character:GetPivot().Position - Content.DREAMS).Magnitude < 40 end) and not pb.Secrets.adrift,
		tostring(a.Character:GetPivot().Position - Content.DREAMS) .. " " .. tostring(pa.Secrets.adrift) .. " " .. tostring(pb.Secrets.adrift))
	local ghost -- there is one in every memory now (server/Drift HOMES): this is the one at the meeting place
	for _, m in workspace.World.Floor_dreams:GetChildren() do if m.Name == "Ghost" and m.PrimaryPart and m.PrimaryPart:GetAttribute("Id") == "aranea" then ghost = m end end
	check("a ghost talks to B", ghost and press(b, ghost.PrimaryPart) == 1 and pb.Ghosts.aranea == true and not pa.Ghosts.aranea)
	req(b, "talk", 1)
	check("and tells them about somebody", L.has(pb, "vriska_aranea"))
	req(b, "talk", 0)
	Dreams.wake(a) Dreams.wake(b) task.wait(1.5)

	------------------------------------------------------------------ documents, and two of them side by side
	pa.Owned.john_O, pb.Owned.dave_O = true, true
	req(a, "select", "john", "O", true) req(b, "select", "dave", "O", true) task.wait(2)
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.4) req(a, "ready") req(b, "ready")
	check("a session starts", until_(25, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	local r = until_(10, function() return Runs.get(a) end)
	task.wait(5)
	local doc for id, x in L.list do if x.way == "doc" then doc = id break end end
	r.fid = L.list[doc].at
	local done = r.obj r.obj = "clear"
	Research.tell("furnish", r, r.here, {}) r.obj = done task.wait(0.6)
	local sheet for _, m in r.floor.model:GetDescendants() do if m.Name:match("^Bond_") then sheet = m end end
	check("a document lies on its floor", sheet ~= nil, sheet and sheet.Name)
	if sheet then
		local id = sheet.Name:sub(6)
		check("A reads it", look(a, sheet.Look) == 1 and L.has(pa, id) and not L.has(pb, id))
		check("and B can too", look(b, sheet.Look) == 1 and L.has(pb, id))
	end
	Research.tell("cleared", r, r.here)
	check("John and Dave clear a floor side by side", L.list.john_dave.way ~= "side" or L.has(pa, "john_dave") and L.has(pb, "john_dave"))
	req(a, "leave") req(b, "leave") task.wait(2)

	------------------------------------------------------------------ the hidden rooms, and who lives there
	local Life, Rooms = require(S.Life), require(S.Rooms)
	Adventure.go(a, "lowas") Adventure.go(b, "lowas") task.wait(2)
	local loft = Rooms.list.lowas
	Rooms.enter(a, "lowas") Rooms.enter(b, "lowas") task.wait(1)
	check("both in the organ loft", loft.inside[a] ~= nil and loft.inside[b] ~= nil and a:GetAttribute("Room") == "lowas" and b:GetAttribute("Room") == "lowas")
	local ans = loft.answer()
	for i, v in ans do if i < #ans then loft.do_(v) end end
	check("not solved with one valve to go", not loft.done)
	Rooms.leave(a) task.wait(0.4)
	check("A goes back up, B is still there and nothing has reset", loft.inside[a] == nil and loft.inside[b] ~= nil and #loft.answer() == 1, #loft.answer())
	Rooms.enter(a, "lowas") task.wait(0.5) loft.do_(loft.answer()[1]) task.wait(0.5)
	check("B's last valve solves it for both", loft.done and pa.Secrets.organ == true and pb.Secrets.organ == true)
	Rooms.leave(a) Rooms.leave(b) task.wait(1)
	local worried = Lands.PEOPLE.lowas.worried
	local at_ = worried.model.PrimaryPart
	a.Character:PivotTo(CFrame.new(at_.Position + Vector3.new(4, 2, 3))) b.Character:PivotTo(CFrame.new(at_.Position + Vector3.new(-4, 2, 3))) task.wait(0.3)
	Adventure.talk(a, worried) Adventure.talk(b, worried) task.wait(1)
	local stood = at_.Position
	Adventure.choose(a, 0) task.wait(2.5)
	check("they wait while B is still talking", (at_.Position - stood).Magnitude < 0.05)
	Adventure.choose(b, 0)
	check("and walk on when nobody is", until_(14, function() return (at_.Position - stood).Magnitude > 1 end))
	Life.dev("john") Life.met(a, "john") task.wait(0.3)
	check("a visitor is met by whoever talks to him", pa.Adventure.met.john and not (pb.Adventure.met or {}).john)
	Life.dev(nil)
	Adventure.leave(a) Adventure.leave(b) task.wait(1)

	------------------------------------------------------------------ what it adds up to
	g = pb.Grist
	for id in L.list do Bonds.find(a, id) end
	check("all of them pay their steps, once", pa.BondPay == #L.STEPS and L.count(pa) == #L.order, pa.BondPay)
	g = pa.Grist for id in L.list do Bonds.find(a, id) end
	check("and never again", pa.Grist == g)
	check("junk is refused", not Bonds.find(a, "nobody") and not Bonds.secret(a, "nothing"))
	check("all of it can be saved", (pcall(function() for _, p in { pa, pb } do game.HttpService:JSONEncode({ p.Bonds, p.White, p.Ghosts, p.Secrets, p.Adventure }) end end)))
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
