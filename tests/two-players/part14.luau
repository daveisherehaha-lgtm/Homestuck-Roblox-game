-- Two players, part 14: somebody's mastery as the other sees it, one's profile looked up by the other, and stickers (on the blank cards of tools/StickersTest). See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Mastery, Stickers = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Mastery), require(S.Stickers)
local K, M, Skins, Social = require(RS.Shared.Stickers), require(RS.Shared.Mastery), require(RS.Shared.Skins), require(RS.Shared.Social)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function req(pl, ...) task.wait(0.35) return ask(pl, "req", ...) end
local V = Vector3.new

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)

	------------------------------------------------------------------ mastery
	check("nobody wears what isn't earned", not req(a, "dress", "john", "john_mastery"), "john_mastery")
	Mastery.dev(a, "john", "all")
	check("A has mastered John and B hasn't", M.level(pa, "john") == M.MAX and M.level(pb, "john") == 0)
	check("the ceremony is A's alone", until_(15, function() return ask(a, "window", "Mastery") end) and not ask(b, "window", "Mastery"))
	ask(a, "shut")
	local ok, why = req(a, "dress", "john", "john_mastery")
	check("A puts the outfit on", ok, why)
	check("and B sees it on A", until_(15, function() local s = ask(b, "skin", a) return s.id == "john_mastery" end), ask(b, "skin", a).id)
	check("still not B's", not req(b, "dress", "john", "john_mastery"))
	check("the mark is by A's name, not by B's", until_(8, function() return ask(b, "marked", a) end) and not ask(a, "marked", b))

	------------------------------------------------------------------ profiles
	check("A makes the page theirs", req(a, "face", "fav", "john") and req(a, "face", "back", "strife") == false and req(a, "face", "num", "kills"))
	Stickers.check(a)
	check("A has the blank everybody has", K.has(pa, "testa"))
	check("and sticks it on", req(a, "sticker", "stick", "testa", 3) and K.shown(pa)["3"] == "testa")
	Social.reached(pa, 2, 3, 4)
	local _, d = req(b, "card", a.UserId)
	check("B looks A up", type(d) == "table" and d.fav.who == "john" and d.fav.level == M.MAX and d.stickers["3"] == "testa" and d.best.depth == 2 and d.best.floor == 3 and not d.best.won)
	for _, id in { "best", "mastery", "stickers", "badges", "title", "fav", "numbers" } do req(a, "face", "hide", id) end
	_, d = req(b, "card", a.UserId)
	check("what A hides is never sent to B", d.best == nil and d.mastery == nil and d.stickers == nil and d.badges == nil and d.title == nil and d.fav == nil and d.nums == nil)
	_, d = req(a, "card", a.UserId)
	check("A still sees all of it", d.best ~= nil and d.mastery ~= nil and d.stickers ~= nil and d.fav ~= nil and d.hide.best == true)
	for _, id in { "best", "mastery", "stickers", "badges", "title", "fav", "numbers" } do req(a, "face", "hide", id) end
	_, d = req(b, "card", a.UserId)
	check("and shows it again", d.best ~= nil and d.stickers["3"] == "testa")
	local seen = ask(b, "profile", a)
	check("B's window is A's page", seen and seen:find("JOHN EGBERT", 1, true) and seen:find("DEPTH 2", 1, true) and not seen:find("MAKE IT YOURS", 1, true), seen and seen:sub(1, 220))
	check("B can't change it from there", not req(b, "face", "fav", "vriska") or pa.Face.fav == "john")
	ask(b, "shut")

	------------------------------------------------------------------ stickers
	Stickers.check(b)
	Stickers.give(a, "testd")
	check("only A was given that one", K.has(pa, "testd") and not K.has(pb, "testd"))
	ask(b, "go", (a.Character:GetPivot() * CFrame.new(0, 0, 14)).Position)
	task.wait(1)
	check("A holds one up", req(a, "sticker", "use", "testd"))
	check("B sees it, over A", until_(1.5, function() return ask(b, "pop") == a.Name end), ask(b, "pop"))
	check("not twice at once", not req(a, "sticker", "use", "testa"))
	check("B can't use A's", not req(b, "sticker", "use", "testd"))
	task.wait(K.WAIT)
	check("it's gone by itself", ask(b, "pop") == nil and ask(a, "pop") == nil)
	ask(b, "set", "stickers", false)
	check("B has turned other people's off", req(a, "sticker", "use", "testa") and (task.wait(0.4) or true) and ask(b, "pop") == nil and ask(a, "pop") == a.Name)
	check("but not B's own", req(b, "sticker", "use", "testa") and until_(1, function() return ask(b, "pop") == b.Name end))
	ask(b, "set", "stickers", true)
	task.wait(K.WAIT)
	ask(b, "go", a.Character:GetPivot().Position + V(0, 5, K.HEAR + 60)) task.wait(0.3)
	local far = (b.Character:GetPivot().Position - a.Character:GetPivot().Position).Magnitude
	check("far away nobody is told", req(a, "sticker", "use", "testd") and (task.wait(0.4) or true) and ask(b, "pop") == nil, far)
	local bad
	for _, j in { { "use" }, { "use", {} }, { "use", "zzz" }, { "hand", 4 }, { "stick", "testa", "1" }, { "stick", "testa", -1 }, { "stick", "testa", 1.5 }, { "stick", "testa", 1e9 }, { {} }, {} } do if req(a, "sticker", table.unpack(j)) then bad = tostring(j[1]) .. " " .. tostring(j[2]) end end
	check("junk gets nowhere", bad == nil, bad)

	------------------------------------------------------------------ in a session
	ask(b, "go", V(0, 4, 30))
	req(a, "enter") req(b, "enter")
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	task.wait(4)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 400 end
	check("the furthest floor is written down for both", pa.Reach ~= nil and pb.Reach ~= nil and pb.Reach.floor == 1, pb.Reach and pb.Reach.depth .. "/" .. pb.Reach.floor)
	ask(a, "clear") ask(b, "clear")
	local root = a.Character.PrimaryPart
	local e = Enemies.spawn("imp", CFrame.new(root.Position + V(0, 3, -9)), a:GetAttribute("Run"), { quiet = true })
	task.wait(1.2) e.hum.Health = 1 Combat.damageEnemy(e, 50, a)
	check("both see what A leaves behind", until_(3, function() return ask(b, "fxseen", "finisher") > 0 end) and ask(a, "fxseen", "finisher") > 0)
	check("A turns it off", req(a, "finish", false) and pa.Finish == false)
	ask(a, "clear") ask(b, "clear")
	e = Enemies.spawn("imp", CFrame.new(root.Position + V(0, 3, -9)), a:GetAttribute("Run"), { quiet = true })
	task.wait(1.2) e.hum.Health = 1 Combat.damageEnemy(e, 50, a) task.wait(1)
	check("and nobody does", ask(b, "fxseen", "finisher") == 0 and ask(a, "fxseen", "finisher") == 0)
	local r = Runs.get(a)
	local boss = Enemies.spawn("blackking", CFrame.new(root.Position + V(0, 6, -40)), r.id, {})
	boss.hum.WalkSpeed = 0
	local was = r.boss r.boss = boss
	task.wait(5) -- its entrance is a cinematic of 3.7 s on every screen, and nobody is shown a sticker during one (client/Stickers)
	local ok2, why2 = req(b, "sticker", "use", "testa")
	check("B holds one up in front of a boss", ok2, why2)
	local wide = until_(1.2, function() return ask(a, "popwide") end)
	check("a smaller one", wide and wide < 3.5, wide)
	task.wait(K.WAIT)
	check("and has to wait longer for the next", not req(b, "sticker", "use", "testa"))
	r.boss = was boss.alive = false Combat.enemies[boss] = nil boss.model:Destroy()
	req(a, "leave") req(b, "leave")
	until_(20, function() return not a:GetAttribute("Run") and not b:GetAttribute("Run") end)
	task.wait(3)

	------------------------------------------------------------------ one of them goes while the other is looking
	ask(b, "profile", a)
	a:Kick("test")
	task.wait(2)
	local gone = ask(b, "req", "card", a.UserId)
	check("somebody who has gone can't be looked up", not gone)
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local eb = R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #eb == 0, table.concat({ errs[1] or "", eb[1] or "" }, " | "))
say("END")
