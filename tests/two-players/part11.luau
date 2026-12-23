-- Two players, part 11: parties, the boards, the goals of the week and the holidays, the count everybody adds to, badges, and the card one sees of the other. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Research, Social, Pvp = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Research), require(S.Social), require(S.Pvp)
local K = require(RS.Shared.Social)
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
	check("both have a week", until_(5, function() return pa.Week and pb.Week and pa.Week.n == K.week() end))

	------------------------------------------------------------------ goals: one's progress is one's own, and is paid once
	local goal = K.weekly(K.week())[1]
	local g = pa.Grist
	check("nothing to collect yet", not req(a, "claim", "week", goal.id) and pa.Grist == g)
	Data.bump(a, goal.stat, goal.n)
	check("A does the week's first, and is paid", req(a, "claim", "week", goal.id) and pa.Grist == g + goal.reward, pa.Grist - g)
	check("once", not req(a, "claim", "week", goal.id) and pa.Grist == g + goal.reward)
	check("B has none of that", (pb.Week.prog[goal.stat] or 0) == 0 and not req(b, "claim", "week", goal.id))
	local before = Social.total()
	Data.bump(a, "kills", K.TOGETHER.steps[1] - before + 5) Data.bump(b, "kills", 3)
	check("both count towards everybody's number", Social.total() == K.TOGETHER.steps[1] + 8, Social.total())
	g = pb.Grist
	check("B hasn't done a share of it, so isn't paid", not req(b, "claim", "together") and pb.Grist == g)
	Data.bump(b, "kills", K.TOGETHER.share)
	check("and now is, once", req(b, "claim", "together") and pb.Grist == g + K.TOGETHER.rewards[1] and not req(b, "claim", "together") and pb.Grist == g + K.TOGETHER.rewards[1])
	pb.Week.n -= 1
	Data.bump(b, "crits", 1)
	check("a new week starts from nothing", pb.Week.n == K.week() and pb.Week.prog.kills == nil and next(pb.Week.claimed) == nil and pb.Week.together == 0)
	local bad
	for _, j in { { "claim", "week" }, { "claim", "week", {} }, { "claim", "holiday", 7 }, { "claim", {}, {} }, { "face" }, { "face", "back", {} }, { "face", "back", "god" }, { "face", "pin", "god" }, { "face", "x", "strife" }, { "board" }, { "board", {} },
		{ "board", "nothing" }, { "card" }, { "card", "x" }, { "card", 0 }, { "party" }, { "party", {} }, { "party", "invite" }, { "party", "invite", a.UserId }, { "party", "accept", b.UserId }, { "party", "kick", b.UserId }, { "party", "go" }, { "party", "call" }, { "party", "quiet" } } do
		if req(a, table.unpack(j)) then bad = j[1] .. " " .. tostring(j[2]) end
	end
	check("junk gets nowhere", bad == nil, bad)

	------------------------------------------------------------------ badges, the card and the boards
	pa.Stats.pvpwins, pa.XP, pb.XP = 1, 5000, 9000
	Social.told(a)
	check("A's badge is told, once", pa.Badges.strife == true and pb.Badges.strife == nil)
	check("A puts it on the card, with its background", req(a, "face", "pin", "strife") and req(a, "face", "back", "strife"))
	local _, card = req(b, "card", a.UserId)
	check("B looks A up and sees both", type(card) == "table" and card.back == "strife" and card.pins[1] == "strife" and card.name == a.DisplayName and #card.stats == #K.STATS)
	pa.Stats.pvpwins = 0
	_, card = req(b, "card", a.UserId)
	check("what isn't A's any more isn't shown", card.back == "plain" and #card.pins == 0)
	local _, d = req(a, "board", "xp")
	check("the board has both, the better first", d and #d.rows == 2 and d.rows[1].id == b.UserId and d.rows[1].value == 9000 and d.rows[2].id == a.UserId and d.live == false, d and #d.rows)

	------------------------------------------------------------------ a donation (server/Shop), and the board of spenders by the tip jar
	local ShopK, Shop = require(RS.Shared.Shop), require(S.Shop)
	local gift, was = ShopK.gifts[2], ShopK.gifts[2].product
	gift.product = 777
	local ga, gb = pa.Grist, pb.Grist
	ask(a, "clear") ask(b, "clear")
	local function give() return Shop.receipt({ ProductId = 777, PurchaseId = "two-gift", PlayerId = b.UserId, CurrencySpent = 50 }) end
	check("B donates 50, and the same receipt again is only granted", give() == Enum.ProductPurchaseDecision.PurchaseGranted and give() == Enum.ProductPurchaseDecision.PurchaseGranted and pb.Spent == 50 and (pa.Spent or 0) == 0, pb.Spent)
	check("nobody gets grist for it", pa.Grist == ga and pb.Grist == gb)
	check("both see the thank you", until_(4, function() return table.find(ask(a, "fx"), "toast") and table.find(ask(b, "fx"), "toast") end) ~= nil)
	_, d = req(a, "board", "spent")
	check("A finds B on the board of spenders", d and #d.rows == 1 and d.rows[1].id == b.UserId and d.rows[1].value == 50, d and #d.rows)
	check("and reads it in the lobby", until_(26, function() return ask(a, "spenders") == b.DisplayName .. " 50" end), ask(a, "spenders"))
	gift.product = was

	------------------------------------------------------------------ a party
	check("A asks B along", req(a, "party", "invite", b.UserId))
	check("B sees it", until_(4, function() return ask(b, "slip") == a.DisplayName:upper() end))
	check("asking twice does nothing", not req(a, "party", "invite", b.UserId))
	check("B joins", req(b, "party", "accept", a.UserId) and a:GetAttribute("Party") ~= nil and a:GetAttribute("Party") == b:GetAttribute("Party") and a:GetAttribute("PartyLead") == true and not b:GetAttribute("PartyLead"))
	check("one invitation is good for one time", not req(b, "party", "accept", a.UserId))
	check("only the leader puts people out", not req(b, "party", "kick", a.UserId) and b:GetAttribute("Party") ~= nil)
	check("nowhere to follow to yet", not req(b, "party", "go"))
	ask(b, "go", V(0, 4, 30))
	req(a, "enter")
	check("A is on a gate", until_(5, function() return Pvp.gateOf(a) end), Pvp.gateOf(a))
	check("B is told which", until_(6, function() local s = ask(b, "slip") return s and s:find("GATE " .. Pvp.gateOf(a), 1, true) ~= nil end), ask(b, "slip"))
	check("and goes there", req(b, "party", "go") and until_(4, function() return Pvp.gateOf(b) == Pvp.gateOf(a) end) and (b.Character:GetPivot().Position - a.Character:GetPivot().Position).Magnitude < 9)
	check("not twice", not req(b, "party", "go"))
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	task.wait(3)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 400 end
	check("still a party in there", a:GetAttribute("Party") == b:GetAttribute("Party") and not req(b, "party", "go"))
	workspace:SetAttribute("TestHost", a.UserId)
	check("a private server's owner can't call people out of a session", not req(a, "party", "call") and a:GetAttribute("Run") ~= nil)
	req(a, "leave") req(b, "leave")
	until_(20, function() return not a:GetAttribute("Run") and not b:GetAttribute("Run") and a.Character and b.Character and a.Character:FindFirstChild("Humanoid") and b.Character:FindFirstChild("HumanoidRootPart") end)
	task.wait(3)
	check("and a party afterwards", a:GetAttribute("Party") ~= nil and a:GetAttribute("Party") == b:GetAttribute("Party"))
	ask(b, "go", V(-45, 4, 40)) task.wait(0.5)
	check("the owner calls everybody together", req(a, "party", "call") and until_(4, function() return (b.Character:GetPivot().Position - a.Character:GetPivot().Position).Magnitude < 14 end))
	check("B isn't the owner", not req(b, "party", "call") and not req(b, "party", "quiet"))
	check("the owner keeps intruders out, and lets them in again", req(a, "party", "quiet") and Runs.quiet() == true and req(a, "party", "quiet") and Runs.quiet() == false)
	check("B leaves, and that is the end of it", req(b, "party", "leave") and a:GetAttribute("Party") == nil and b:GetAttribute("Party") == nil and not a:GetAttribute("PartyLead"))
	check("all of it can be saved", (pcall(function() for _, p in { pa, pb } do game.HttpService:JSONEncode({ p.Week, p.Holiday, p.Badges, p.Face }) end end)))
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
