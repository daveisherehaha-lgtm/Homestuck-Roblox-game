-- Two players, part 16: the memories in the Dream Bubbles that can be dreamt again. Both are in the same game with a score each, one can stop while the other goes on,
-- the grist is paid once a day, and nobody keeps the flight. See run.ps1.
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

local Dreams, Reverie = require(S.Dreams), require(S.Reverie)
local L = require(RS.Shared.Reveries)
local function fx(pl, kind) return ask(pl, "fxseen", kind) end

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	pa.Reverie, pb.Reverie = { best = {}, day = {}, par = {} }, { best = {}, day = {}, par = {} }
	check("nobody dreams from the lobby", not a:GetAttribute("Dreaming"))
	Dreams.enter(a) Dreams.enter(b)
	check("both fall asleep", until_(12, function() return a:GetAttribute("Floor") == "dreams" and b:GetAttribute("Floor") == "dreams" end))
	task.wait(3)
	local O = workspace.World.Floor_dreams
	local stands = {}
	for _, m in O:GetChildren() do if m.Name == "ReverieStand" then stands[m:GetAttribute("Dream") or #stands + 1] = m end end
	local n = 0 for _ in stands do n += 1 end
	check("every memory has its post", n == #L.order, n)

	local function centre(id)
		local i = table.find(L.order, id)
		return Reverie.places[id]
	end
	for _, id in L.order do
		local c = centre(id)
		local g0a, g0b = pa.Grist, pb.Grist
		ask(a, "go", (c * CFrame.new(-4, 4, -13)).Position) ask(b, "go", (c * CFrame.new(5, 4, -13)).Position)
		task.wait(0.6)
		ask(a, "clear") ask(b, "clear")
		Reverie.play(id, c)
		check(id .. ": both are in it", until_(4, function() return a:GetAttribute("Dreaming") == id and b:GetAttribute("Dreaming") == id end))
		check(id .. ": both see it begin", until_(3, function() return fx(a, "reverie") == 1 and fx(b, "reverie") == 1 end))
		check(id .. ": flight only in Derse", (a:GetAttribute("Dreamself") == true) == (id == "derse"))
		Reverie.play(id, c) task.wait(0.3)
		check(id .. ": it can't be started twice", fx(a, "reverie") == 1)
		task.wait(4.5) -- let it run, as it is
		local r = Reverie.running[id]
		r.scores[a], r.scores[b] = 5, 9
		check(id .. ": B stops", req(b, "leave") and until_(2, function() return not b:GetAttribute("Dreaming") and not b:GetAttribute("Dreamself") end))
		task.wait(0.6)
		check(id .. ": and stays out, while A goes on", not b:GetAttribute("Dreaming") and a:GetAttribute("Dreaming") == id)
		r.t = r.dur - 0.2
		check(id .. ": it ends", until_(4, function() return not Reverie.running[id] and not a:GetAttribute("Dreaming") and not a:GetAttribute("Dreamself") end))
		local got = pa.Reverie.best[id]
		check(id .. ": A is paid for it, B isn't", got and got >= 3 and pa.Grist - g0a >= L.pay(got) and pb.Grist == g0b, ("%s: +%d, +%d"):format(tostring(got), pa.Grist - g0a, pb.Grist - g0b))
	end
	-- a second time the same day
	local c = centre("egbert")
	ask(a, "go", (c * CFrame.new(-4, 4, -13)).Position) task.wait(0.5)
	local g = pa.Grist
	Reverie.play("egbert", c) until_(3, function() return a:GetAttribute("Dreaming") end) task.wait(4)
	Reverie.running.egbert.scores[a] = 30
	Reverie.running.egbert.t = Reverie.running.egbert.dur - 0.1
	until_(4, function() return not Reverie.running.egbert end) task.wait(0.3)
	check("a better score counts, the grist doesn't come twice", pa.Reverie.best.egbert >= 29 and pa.Grist == g, pa.Grist - g)
	-- waking up in the middle of one
	ask(a, "go", (centre("derse") * CFrame.new(-4, 4, -13)).Position) task.wait(0.5)
	Reverie.play("derse", centre("derse")) until_(3, function() return a:GetAttribute("Dreamself") end) task.wait(1)
	Dreams.wake(a) task.wait(1.5)
	check("whoever wakes up doesn't keep flying", not a:GetAttribute("Dreamself") and not a:GetAttribute("Dreaming") and a:GetAttribute("Floor") ~= "dreams", a:GetAttribute("Floor"))
	check("all of it can be saved", (pcall(function() game.HttpService:JSONEncode(pa.Reverie) end)))
	Dreams.wake(b) task.wait(1)
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
