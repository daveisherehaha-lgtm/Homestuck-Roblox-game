-- Two players, part 15: the owners' dashboard. A is an owner, B is anybody: B asks for everything an owner can do and gets nothing, throws rubbish at every remote
-- in the game, and is then visited, watched, brought, sent, written to, healed, and shown the door. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
workspace:SetAttribute("TestOwners", "-1")
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Runs, Owner, Owners = require(S.Data), require(S.Combat), require(S.Runs), require(S.Owner), require(RS.Shared.Owners)
local List = require(RS.Shared.OwnerActions)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
if a.UserId ~= -1 then a, b = b, a end
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function own(pl, id, ...) -- as the dashboard does: the question, then yes
	task.wait(0.55)
	local ok, msg, more = ask(pl, "owner", "do", id, { ... })
	local q = more and msg
	if more then ok, msg = ask(pl, "owner", "do", id, { ... }, more.ask) end
	return ok, msg, q
end
local function near(x, y) return x.Character and y.Character and (x.Character:GetPivot().Position - y.Character:GetPivot().Position).Magnitude end
local function strip(p) return game.HttpService:JSONEncode({ p.Grist, p.XP, p.Owned, p.Comps, p.Cards, p.Badges, p.Kills, p.Mastery, p.Bonds, p.Depth, p.Skins }) end

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	check("A is an owner and B isn't", Owners.is(a) and not Owners.is(b) and until_(5, function() return a:GetAttribute("Owner") end) and b:GetAttribute("Owner") == nil)

	------------------------------------------------------------------ the nameplate, the badges and the arrival
	local mark = tostring(a.UserId) .. " shown"
	local function count(list, what) local c = 0 for _, k in list do if k == what then c += 1 end end return c end
	b.Character:PivotTo(a.Character:GetPivot() * CFrame.new(0, 0, 12))
	check("B sees the nameplate over A, and over nobody else", until_(6, function() local p = ask(b, "plates") return #p == 1 and p[1] == mark end), table.concat(ask(b, "plates"), ", "))
	check("A sees their own", until_(3, function() local p = ask(a, "plates") return #p == 1 and p[1] == mark end), table.concat(ask(a, "plates"), ", "))
	check("both heard A arrive, once", until_(10, function() return count(ask(b, "fx"), "ownerjoin") == 1 end) and count(ask(a, "fx"), "ownerjoin") == 1)
	local m = ask(b, "marks", a)
	check("B's Trollian and A's profile say OWNER, beside A only", #m >= 2 and count(m, a.DisplayName:upper()) == #m, table.concat(m, ", "))
	m = ask(b, "marks", b)
	check("and B's own profile doesn't", count(m, b.DisplayName:upper()) == 0, table.concat(m, ", "))
	a:LoadCharacterAsync()
	check("a new body has the nameplate again", until_(12, function() local p = ask(b, "plates") return p[1] == mark end), table.concat(ask(b, "plates"), ", "))
	task.wait(4)
	check("and isn't news", count(ask(b, "fx"), "ownerjoin") == 1)
	local Net = require(RS.Shared.Net)
	until_(8, function() return ask(b, "news") == 0 end)
	Net.FX:FireClient(b, "ownerjoin", { id = 1, name = "X" })
	check("another arrival shows", until_(2, function() return ask(b, "news") == 1 end))
	until_(8, function() return ask(b, "news") == 0 end)
	ask(b, "setting", "ownerjoin", false)
	Net.FX:FireClient(b, "ownerjoin", { id = 1, name = "X" }) task.wait(1)
	check("but not with OWNER ARRIVALS off", ask(b, "news") == 0)

	------------------------------------------------------------------ B, on every way in
	local before, got = strip(Data.get(b)), 0
	for _, act in List.list do
		local args = {}
		for i, t in act.takes do local c = List.choices(t[1]) args[i] = c and c[1][1] or t[1] == "player" and a.UserId or t[1] == "text" and "hello" or 1 end
		local r = table.pack(ask(b, "owner", "do", act.id, args))
		if r[1] ~= nil or r[2] ~= nil then got += 1 say("     " .. act.id .. " answered " .. tostring(r[1]) .. " " .. tostring(r[2])) end
	end
	check("B asks for all " .. #List.list .. " things and gets no answer", got == 0, got)
	check("nor any information", ask(b, "owner", "get", "info") == nil and ask(b, "owner", "get", "log") == nil and ask(b, "owner", "get", "player", a.UserId) == nil and ask(b, "owner", "set", "announce", false) == nil)
	ask(b, "claim") -- sets `Owner` on themself, on their own screen
	check("calling themself an owner changes nothing", ask(b, "owner", "get", "info") == nil and b:GetAttribute("Owner") == nil)
	ask(b, "old", "grantEverything") ask(b, "old", "heal") task.wait(0.5)
	check("nor the old panel's remote", strip(Data.get(b)) == before)
	local knocks = 0
	for _, l in Owner.log do if l.id == b.UserId and not l.ok then knocks += 1 end end
	check("and the history has B once, not a hundred times", knocks == 1, knocks)
	local n = ask(b, "fuzz")
	task.wait(1.5)
	check("rubbish at every remote (" .. tostring(n) .. " calls): no errors", #errs == 0, errs[1])
	check("and nothing gained", strip(Data.get(b)) == before)
	check("both still here, and A undisturbed", a.Parent and b.Parent and Data.get(a) ~= nil)

	------------------------------------------------------------------ A and B in the lobby
	local ok, msg, q = own(a, "goto", b.UserId)
	check("A goes to B", ok and not q and until_(3, function() return near(a, b) < 13 end), msg)
	ok, msg = own(a, "visit", "lowas") task.wait(0.8)
	ok, msg, q = own(a, "bring", b.UserId)
	check("A brings B to the Land", ok and not q and until_(4, function() return b:GetAttribute("Floor") == "lowas" and near(a, b) < 14 end), msg)
	ok, msg = own(a, "lobby", b.UserId)
	check("A puts B back in the lobby", ok and until_(4, function() return b:GetAttribute("Floor") ~= "lowas" and b.Character:GetPivot().Position.Magnitude < 300 end), msg)
	ok, msg = own(a, "map", b.UserId)
	check("A goes to B's map", ok and until_(4, function() return a.Character:GetPivot().Position.Magnitude < 300 end), msg)
	own(a, "visit", "rooftop") task.wait(0.8)
	ok, msg = own(a, "send", b.UserId, a.UserId)
	check("A sends B to somebody", ok and until_(4, function() return near(a, b) < 14 end), msg)
	own(a, "lobby") own(a, "lobby", b.UserId) task.wait(0.8)
	ask(a, "clear") ask(b, "clear")
	ok, msg = own(a, "notify", b.UserId, "Welcome to the game")
	task.wait(0.5)
	check("a message reaches B and nobody else", ok and table.find(ask(b, "fx"), "ownernote") and not table.find(ask(a, "fx"), "ownernote"), msg)
	b.Character.Humanoid.Health = 20 task.wait(0.2)
	ok, msg = own(a, "heal", b.UserId)
	check("A heals B", ok and b.Character.Humanoid.Health > 60, b.Character.Humanoid.Health)
	b.Character.Humanoid.Health = 0 task.wait(0.4)
	ok, msg = own(a, "heal", b.UserId)
	check("A gets B back up", ok and until_(6, function() local h = b.Character and b.Character:FindFirstChildOfClass("Humanoid") return h and h.Health > 0 end), msg)
	task.wait(1.5)
	local old = b.Character
	ok, msg = own(a, "unstick", b.UserId)
	check("a new body for B", ok and until_(6, function() return b.Character ~= old and b.Character and b.Character:GetAttribute("CharId") end), msg)
	task.wait(2)

	------------------------------------------------------------------ B in a session of their own
	ok, msg = ask(b, "req", "enter")
	task.wait(0.4) ask(b, "req", "solo")
	if not until_(14, function() return Runs.get(b) end) then Runs.startTest(b, "lowas", {}) Runs.get(b).test = nil end
	local r = Runs.get(b)
	check("B is in a session", until_(6, function() return b:GetAttribute("Floor") == r.fid end))
	task.wait(6.5)
	ok, msg, q = own(a, "goto", b.UserId)
	check("A looks in on it", ok and until_(5, function() return a:GetAttribute("Visit") == b.UserId and near(a, b) < 20 end), msg)
	check("and is no part of it", Runs.get(a) == nil and not r.players[a] and a:GetAttribute("Run") == nil)
	local st = Combat.state(b)
	check("nor of what B knows", st ~= nil)
	local hp = a.Character.Humanoid.Health
	Combat.damagePlayer(a, 50, nil) task.wait(0.2)
	check("nothing there can hurt A", a.Character.Humanoid.Health >= hp, a.Character.Humanoid.Health)
	local kills = r.progress
	for _ = 1, 4 do ask(a, "attack") task.wait(0.4) end
	check("and A can't do their fighting", r.progress == kills or Data.get(a).Kills == 0)
	ok, msg = own(a, "ability", 1) check("no abilities from a visitor", not ok, msg)
	task.spawn(function() Runs.devNext(b) end)
	check("A comes along to the next floor", until_(16, function() return r.floorIdx == 2 and a:GetAttribute("Floor") == r.fid and near(a, b) and near(a, b) < 40 end), tostring(a:GetAttribute("Floor")) .. " " .. tostring(near(a, b)))
	ok, msg = own(a, "lobby") check("A leaves again", ok and a:GetAttribute("Visit") == nil and until_(3, function() return near(a, b) > 500 end), msg)
	ok, msg = own(a, "spectate", b.UserId)
	check("A watches from the lobby", ok and a:GetAttribute("Eye") == b.UserId and a.Character:GetPivot().Position.Magnitude < 300, msg)
	check("the camera is on B", until_(4, function() return ask(a, "watching") == b.Name end), ask(a, "watching"))
	ok, msg = own(a, "unspectate") check("and comes back", ok and until_(4, function() return ask(a, "watching") == a.Name end), ask(a, "watching"))
	ok, msg, q = own(a, "bring", b.UserId)
	check("bringing B asks first, because of the session", q ~= nil and ok and until_(4, function() return Runs.get(b) == nil and near(a, b) < 14 end), q)

	------------------------------------------------------------------ A's tests don't touch B, or A's save
	local sa, sb = strip(Data.real(a)), strip(Data.get(b))
	own(a, "reward", "rung") own(a, "reward", "mastered") own(a, "grant")
	check("A's copy has everything", Data.shielded(a) and strip(Data.get(a)) ~= sa)
	check("A's own save and B's are as they were", strip(Data.real(a)) == sa and strip(Data.get(b)) == sb)
	own(a, "boss", "blackking") task.wait(3)
	check("a boss for A alone", Runs.get(a) and Runs.get(a).test and Runs.get(b) == nil)
	own(a, "endtest") task.wait(1)
	check("and all of it is gone again", not Data.shielded(a) and strip(Data.get(a)) == sa and Runs.get(a) == nil)

	------------------------------------------------------------------ the whole server
	ask(a, "clear") ask(b, "clear")
	ok, msg, q = own(a, "announce", "The gates open in ten minutes")
	task.wait(0.5)
	check("an announcement asks, and reaches both", q and ok and table.find(ask(a, "fx"), "ownerbanner") and table.find(ask(b, "fx"), "ownerbanner"), msg)
	ok, msg, q = own(a, "maintenance", 5) check("so does the warning of an update", q and ok, msg)
	own(b, "goto", a.UserId)
	own(a, "visit", "trophies") own(a, "send", b.UserId, a.UserId) task.wait(0.8)
	ok, msg, q = own(a, "gather")
	check("everybody back to the lobby", q and ok and until_(4, function() return a.Character:GetPivot().Position.Magnitude < 300 and b.Character:GetPivot().Position.Magnitude < 300 end), msg)
	ok, msg = own(a, "kick", a.UserId) check("an owner can't be kicked", not ok, msg)
	local id = b.UserId
	ok, msg, q = own(a, "keepout", id, 10, "Take a break")
	check("B is kept out for ten minutes", q and ok and until_(6, function() return b.Parent == nil end), msg)
	local info = ask(a, "owner", "get", "info")
	check("the list has them", info and #info.kept == 1 and info.kept[1].id == id)
	ok, msg = own(a, "letin", id) check("and A can let them back in", ok, msg)
	ok, msg = own(a, "goto", id) check("somebody who has left is a clear no", not ok, msg)
	local fails = 0
	for _, l in Owner.log do if not l.ok and l.id == a.UserId then fails += 1 end end
	check("the history has it all", #Owner.log > 30 and fails >= 1, #Owner.log)
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea = R:InvokeClient(a, "errors")
check("no script errors", #errs == 0 and #ea == 0, table.concat({ errs[1] or "", ea[1] or "" }, " | "))
say("END")
