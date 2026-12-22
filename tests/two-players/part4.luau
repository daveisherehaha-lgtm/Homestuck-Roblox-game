-- Two players, part 4: the lobby's own places (Hangout). The piano, Dad's safe, the record, the horn pile, the Echeladder. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local Data = require(game.ServerScriptService:WaitForChild("Server").Data)
local X, Progress = require(RS.Shared.Hangout), require(RS.Shared.Progress)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function ask(pl, ...) return R:InvokeClient(pl, ...) end
local function count(pl, kind) local n = 0 for _, k in ask(pl, "heard") do if k:match("^%a+") == kind then n += 1 end end return n end
local function hush() ask(a, "clear") ask(b, "clear") end
local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	local place = workspace.World.Hangout
	local safe, decks, pile
	for _, d in place:GetDescendants() do
		if d:IsA("ProximityPrompt") then
			if d.ObjectText == "DAD'S SAFE" then safe = d elseif d.ObjectText == "TURNTABLES" then decks = d elseif d.ObjectText == "HORN PILE" then pile = d end
		end
	end
	check("the prompts are there", safe and decks and pile)

	-- the piano: A plays, B stands beside the safe
	local bench, dial = X.PIANO.Position + Vector3.new(0, 3, -6), Vector3.new(-23, 9, 95.6)
	ask(a, "stand", bench, X.PIANO.Position) ask(b, "stand", dial, Vector3.new(-31, 9, 95.6)) task.wait(0.6)
	hush()
	for _, n in { 0, 3, 7, 10 } do ask(a, "fire", "note", n) task.wait(0.15) end
	task.wait(0.4)
	check("B hears A's four notes, A isn't sent their own", count(b, "note") == 4 and count(a, "note") == 0, count(b, "note") .. "/" .. count(a, "note"))
	hush()
	ask(b, "fire", "note", 0) task.wait(0.4)
	local far = count(a, "note")
	for _, n in { -1, 20, 1.5, "x", 0 / 0 } do ask(a, "fire", "note", n) end
	ask(a, "burst", 60) task.wait(0.6)
	check("bad notes are dropped, a flood is cut off", count(b, "note") >= 10 and count(b, "note") <= 16, count(b, "note") .. " of 60")
	check("nobody plays from across the room", far == 0, far)
	check("half a tune opens nothing", safe.ActionText == "Try the dial")
	task.wait(1.2) hush()
	for _, n in X.THEME do ask(a, "fire", "note", n) task.wait(0.15) end
	check("the whole tune opens the safe", until_(2, function() return safe.ActionText == "Look inside" end))
	task.wait(0.3)
	check("both hear the door", count(a, "safe") == 1 and count(b, "safe") == 1)
	local ga, gb = pa.Grist, pb.Grist
	check("B looks inside", ask(b, "use", safe) == 1) task.wait(0.3)
	check("B is paid, A is not yet", pb.Grist - gb == 413 and pa.Grist == ga and pb.Secrets.safe and not pa.Secrets.safe, (pb.Grist - gb) .. "/" .. (pa.Grist - ga))
	ask(b, "use", safe) task.wait(0.3)
	check("only once", pb.Grist - gb == 413, pb.Grist - gb)
	ask(b, "stand", dial + Vector3.new(3, 0, 8), X.PIANO.Position) ask(a, "stand", dial, Vector3.new(-31, 9, 95.6)) task.wait(0.5)
	ask(a, "use", safe) task.wait(0.3)
	check("A has their own share", pa.Grist - ga == 413 and pa.Secrets.safe, pa.Grist - ga)

	-- the record: both at the decks, then A again after a while
	local by = X.DESK.Position
	ask(a, "stand", (X.DESK * CFrame.new(-3, 3, -4)).Position, by) ask(b, "stand", (X.DESK * CFrame.new(3, 3, -6)).Position, by) task.wait(0.6)
	check("A puts a record on", ask(a, "use", decks) == 1 and until_(2, function() return place:GetAttribute("Record") == 1 end), place:GetAttribute("Record"))
	local ta, tb
	until_(12, function() ta, tb = ask(a, "deck"), ask(b, "deck") return ta and tb end)
	task.wait(4)
	ta, tb = ask(a, "deck"), ask(b, "deck") -- each: how far their copy is from where the server's clock says it should be
	check("it plays for both, in time", ta and tb and math.abs(ta) < 0.3 and math.abs(tb) < 0.3, ("%.2f / %.2f s off"):format(ta or 99, tb or 99))
	check("the floor is lit for both", ask(a, "lit") > 0 and ask(b, "lit") > 0, ask(a, "lit") .. "/" .. ask(b, "lit"))
	ask(b, "use", decks) task.wait(1.2) ask(b, "use", decks) task.wait(1.2) ask(b, "use", decks) task.wait(0.6)
	check("B lifts the needle, and it goes dark for both", place:GetAttribute("Record") == 0 and ask(a, "lit") == 0 and ask(b, "lit") == 0, place:GetAttribute("Record"))

	-- the horn pile
	hush()
	ask(b, "stand", Vector3.new(-49, 3, 18), Vector3.new(-57, 3, 18)) ask(a, "stand", Vector3.new(-46, 3, 24), Vector3.new(-57, 3, 18)) task.wait(0.5)
	check("B lies down", ask(b, "use", pile) == 1)
	check("B dreams, A is still here", until_(8, function() return b:GetAttribute("Floor") == "dreams" end) and a:GetAttribute("Floor") ~= "dreams", tostring(b:GetAttribute("Floor")) .. "/" .. tostring(a:GetAttribute("Floor")))
	check("A heard the honk", count(a, "honk") >= 1, count(a, "honk"))

	-- the Echeladder
	for _, pl in { a, b } do
		local seen = ask(pl, "tags")
		check(pl.Name .. " sees both names on the ladder", seen[a.DisplayName:upper()] and seen[b.DisplayName:upper()])
	end
	local ya = ask(b, "tags")[a.DisplayName:upper()]
	Data.addXP(a, 5000) task.wait(1)
	local rung, now = a:GetAttribute("Rung"), ask(b, "tags")[a.DisplayName:upper()]
	check("A climbs, and B sees the tag move up", now and ya and now > ya + 1, ("rung %s, %.1f > %.1f"):format(tostring(rung), ya or 0, now or 0))
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
