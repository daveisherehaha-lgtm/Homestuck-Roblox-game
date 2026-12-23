-- Two players, part 8: cards, alchemy and trinkets. What one finds the other still can; what is made is paid for once and is nobody else's; a weapon somebody made is
-- seen by the other; trinkets count in a session, never in a strife, and are gone afterwards. See run.ps1.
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
local K = require(RS.Shared.Cards)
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

local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and a.Character and b.Character and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	local ina, inb
	task.spawn(function() ina = ask(a, "lobby") end) inb = ask(b, "lobby")
	check("both leave the main menu", until_(10, function() return ina ~= nil end) and ina and inb)
	local pa, pb = Data.get(a), Data.get(b)
	pa.Grist, pb.Grist = 5000, 5000

	------------------------------------------------------------------ the alchemiter
	local ok, why = req(a, "alchemize", { "pogo", "&&", "hammer" })
	check("nothing comes of cards you haven't got", not ok and pa.Grist == 5000, why)
	Cards.give(a, "pogo") Cards.give(a, "hammer") Cards.give(b, "pogo")
	check("A makes a Pogo Hammer, and pays for it", req(a, "alchemize", { "pogo", "&&", "hammer" }) and K.has(pa, "w_pogohammer") and pa.Grist == 5000 - K.cost("w_pogohammer"), pa.Grist)
	local g = pa.Grist
	check("not twice", not req(a, "alchemize", { "hammer", "&&", "pogo" }) and pa.Grist == g)
	check("B has none of it", not K.has(pb, "w_pogohammer") and pb.Grist == 5000 and not req(b, "alchemize", { "pogo", "&&", "hammer" }) and not req(b, "wield", "w_pogohammer"))
	check("the other way round makes the other thing", req(a, "alchemize", { "pogo", "||", "hammer" }) and K.has(pa, "hammerhead"))
	check("B can type the code A read out, and pays more", req(b, "code", K.code("w_pogohammer")) and K.has(pb, "w_pogohammer") and pb.Grist == 5000 - K.copyCost("w_pogohammer") and K.copyCost("w_pogohammer") > K.cost("w_pogohammer"), pb.Grist)
	pb.Grist = 3
	check("nobody makes what they can't pay for", not req(b, "code", K.code("hammerhead")) and not K.has(pb, "hammerhead") and pb.Grist == 3)
	for _, junk in { { "x" }, { { "pogo", "&&" } }, { { "pogo", "drop", "hammer" } }, { { {}, "&&", {} } }, { { pogo = 1 } }, { 7 } } do ok = ok or req(a, "alchemize", table.unpack(junk)) end
	check("junk gets nowhere", not ok and not req(a, "code", string.rep("A", 5000)) and not req(a, "page", {}) and not req(a, "wear", 1) and not req(a, "wield", {}))
	check("a page that isn't half full pays nothing", not req(a, "page", "objects"))
	for i, id in K.on("objects") do if i <= 20 then Cards.give(a, id) end end
	g = pa.Grist
	local half = K.owed(pa, "objects")
	check("half a page pays once", half > 0 and req(a, "page", "objects") and pa.Grist == g + half and not req(a, "page", "objects") and pa.Grist == g + half, half)

	------------------------------------------------------------------ worn and carried
	check("A carries it, and B sees it in their hand", req(a, "wield", "w_pogohammer") and until_(6, function() local w = a.Character and a.Character:FindFirstChild("Weapon") return w and #w:GetDescendants() > 0 and ask(b, "has", w) end) and pa.Looks.john == "w_pogohammer")
	check("A wears a trinket", req(a, "wear", "hammerhead") and pa.Trinkets[1] == "hammerhead")
	for _, id in { "unrealair", "salamancer", "turntop" } do Cards.give(a, id) end
	check("one to a place: the new one takes the old one's", req(a, "wear", "unrealair") and #pa.Trinkets == 1 and pa.Trinkets[1] == "unrealair")
	check("two at the most", req(a, "wear", "salamancer") and #pa.Trinkets == 2 and not req(a, "wear", "turntop") and #pa.Trinkets == 2)
	check("off and on again", req(a, "wear", "unrealair") and req(a, "wear", "hammerhead") and table.find(pa.Trinkets, "hammerhead") ~= nil and #pa.Trinkets == 2)
	local hum = a.Character.Humanoid
	local hp0, jump0 = hum.MaxHealth, hum.JumpHeight
	check("they do nothing in the lobby", next(Data.boons(a)) == nil, hp0 .. " health, jump " .. jump0)

	------------------------------------------------------------------ a session
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	task.wait(4)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 400 end
	hum = a.Character.Humanoid
	check("A's trinkets count", hum.MaxHealth == hp0 + 15 and math.abs(hum.JumpHeight / jump0 - 1.35) < 0.02, hum.MaxHealth .. " health, jump " .. hum.JumpHeight)
	check("B's don't: B has none", next(Data.boons(b)) == nil and math.abs(b.Character.Humanoid.JumpHeight - jump0) < 0.01)
	check("nobody changes over, or makes anything, in a session", not req(a, "wear", "hammerhead") and not req(a, "wield", "w_pogohammer") and not req(a, "alchemize", { "pogo", "||", "skateboard" }) and not req(b, "code", K.code("hammerhead")))
	local r = Runs.get(a)
	local floor = r.floor.model
	for _, id in K.on("objects") do pa.Cards[id], pb.Cards[id] = true, true end
	for _, d in floor:GetChildren() do if d.Name:match("^Card_") then d:Destroy() end end
	check("nothing is laid out for people who have it all", #Cards.wanted(r) == 0)
	pa.Cards.glasses, pb.Cards.glasses, pb.Cards.wiseguy = nil, nil, nil
	r.fid = "johnhouse"
	local w = Cards.wanted(r) table.sort(w)
	check("what either of them lacks is", table.concat(w, ",") == "glasses,wiseguy", table.concat(w, ","))
	local done = r.obj r.obj = "clear"
	Research.tell("furnish", r, r.here, {}) r.obj = done task.wait(0.6)
	local c = floor:FindFirstChild("Card_glasses")
	local both, onlyB = c and c.Look, floor:FindFirstChild("Card_wiseguy")
	check("they are there, on the floor", both ~= nil and onlyB ~= nil)
	if both and onlyB then
		check("A captchalogues it", look(a, both) == 1 and pa.Cards.glasses == true)
		check("and it stays for B", c.Parent ~= nil and not pb.Cards.glasses and look(b, both) == 1 and pb.Cards.glasses == true)
		check("then it is gone", until_(2, function() return c.Parent == nil end))
		check("the one only B lacked goes when B has it", look(b, onlyB.Look) == 1 and pb.Cards.wiseguy == true and until_(2, function() return onlyB.Parent == nil end))
	end
	req(a, "leave") req(b, "leave")
	until_(20, function() return not a:GetAttribute("Run") and not b:GetAttribute("Run") and a.Character and b.Character and a.Character:FindFirstChild("Humanoid") and a.Character:GetAttribute("CharId") end)
	task.wait(3)
	hum = a.Character.Humanoid
	check("back in the lobby it has worn off", hum.MaxHealth == hp0 and math.abs(hum.JumpHeight - jump0) < 0.05 and next(Data.boons(a)) == nil, hum.MaxHealth .. " health, jump " .. hum.JumpHeight)
	check("and is still worn, for next time", #pa.Trinkets == 2)

	------------------------------------------------------------------ a strife
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	req(a, "pvpmode", "duel") task.wait(0.3) req(a, "ready") req(b, "ready")
	check("a strife begins", until_(20, function() return a:GetAttribute("Match") and a:GetAttribute("Match") == b:GetAttribute("Match") end))
	task.wait(4)
	local ha, hb = a.Character.Humanoid, b.Character.Humanoid
	check("no trinket counts in it", ha.MaxHealth == hb.MaxHealth and math.abs(ha.JumpHeight - hb.JumpHeight) < 0.01 and next(Data.boons(a)) == nil, ha.MaxHealth .. "/" .. hb.MaxHealth)
	check("the hammer is still a Pogo Hammer", a.Character:FindFirstChild("Weapon") ~= nil and pa.Looks.john == "w_pogohammer")
	req(a, "leave") req(b, "leave") task.wait(1)
	check("all of it can be saved", (pcall(function() for _, p in { pa, pb } do game.HttpService:JSONEncode({ p.Cards, p.Trinkets, p.Looks, p.CardPay }) end end)))
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
