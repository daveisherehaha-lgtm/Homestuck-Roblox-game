-- Two players, part 10: skins. What is bought is paid for once and is nobody else's; what has to be earned can't be bought early; one is seen by the other, with what drifts
-- round it; it stays on in a session and in a strife and changes no numbers in either; a whole collection pays once and gives a plate. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Research, Skins = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Research), require(S.Skins)
local K = require(RS.Shared.Skins)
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
	pa.Grist, pb.Grist = 50000, 1000
	local function skinOn(pl) return pl.Character and pl.Character:GetAttribute("Skin") end
	local function pieces(pl) local n = 0 for _, x in pl.Character:GetChildren() do if x:IsA("Accessory") then n += 1 end end return n end

	------------------------------------------------------------------ the shop
	local usual = pieces(a)
	check("nobody wears what they haven't got", not req(a, "dress", "john", "john_salamander") and skinOn(a) == nil)
	check("B can't pay for one", not req(b, "skin", "john_salamander") and pb.Grist == 1000 and not K.has(pb, "john_salamander"))
	check("A buys it", req(a, "skin", "john_salamander") and pa.Grist == 50000 - K.price("john_salamander") and K.has(pa, "john_salamander"), pa.Grist)
	local g = pa.Grist
	check("not twice", not req(a, "skin", "john_salamander") and pa.Grist == g)
	check("one that has to be earned first isn't for sale yet", not req(a, "skin", "john_trick") and not K.has(pa, "john_trick") and pa.Grist == g)
	check("nor one that is only ever earned", not req(a, "skin", "rose_grimdark") and not req(a, "skin", "john_dream") and pa.Grist == g)
	check("nor one for somebody A hasn't got", not pa.Owned.eridan_O and not req(a, "skin", "eridan_horse") and pa.Grist == g)
	for id, s in K.seasons do -- out of its season nobody can have one, in it they can
		for _, x in K.on("seasons") do
			if K.list[x].season == id and K.list[x].who == "john" and not K.inSeason(id) then check("out of season: " .. x, not req(a, "skin", x) and pa.Grist == g) end
		end
	end
	local junk
	for _, j in { { "skin" }, { "skin", {} }, { "skin", 7 }, { "skin", "nothing" }, { "dress" }, { "dress", {}, {} }, { "dress", "john", "dave_crow" }, { "dress", "nobody", "john_salamander" }, { "plate" }, { "plate", {} }, { "plate", "beasts" }, { "plate", "w_john" } } do junk = junk or req(a, table.unpack(j)) end
	check("junk gets nowhere", not junk and pa.Grist == g and next(pa.SkinPay) == nil and next(pa.Wear) == nil)

	------------------------------------------------------------------ worn, and seen
	check("A puts it on", req(a, "dress", "john", "john_salamander") and until_(8, function() return skinOn(a) == "john_salamander" end))
	check("with its pieces", until_(4, function() return pieces(a) == usual + #K.list.john_salamander.wear end), usual .. " and then " .. pieces(a))
	ask(a, "go", V(0, 4, 30)) ask(b, "go", V(5, 4, 30)) task.wait(1.5)
	local s = ask(b, "skin", a)
	check("B sees it, and what drifts round it", s.id == "john_salamander" and s.n > 0, s.n .. " pieces")
	local own = ask(b, "skin", b)
	check("and none round B", own.id == nil and skinOn(b) == nil)
	check("A tries one on that isn't theirs: only a picture", req(a, "preview", "karkat", "O", "karkat_crab") and skinOn(a) == "john_salamander")

	------------------------------------------------------------------ a whole collection
	for _, id in K.plates.w_john.ids do pa.Skins[id] = true end
	pa.Owned.john_GT, pa.Cards.wiseguysuit = true, true -- what two of them are earned with
	local pay = K.plates.w_john
	check("one short of the lot pays nothing", K.count(pa, pay.ids) == #pay.ids - 1 and not req(a, "plate", "w_john") and pa.SkinPay.w_john == nil)
	K.list.john_dream.get.has = function(p) return p == pa end -- the dream one comes from his file, which part 5 is about
	g = pa.Grist
	check("the lot pays, once", req(a, "plate", "w_john") and pa.Grist == g + pay.pay * #pay.ids and pa.Plate == "w_john" and pa.SkinPay.w_john == true, pa.Grist - g)
	check("B sees the plate", until_(5, function() local x = ask(b, "skin", a) return x.plate and x.plate:find("ectoBiologist", 1, true) ~= nil end))
	check("off, and on again, for nothing", req(a, "plate", "w_john") and pa.Plate == nil and req(a, "plate", "w_john") and pa.Plate == "w_john" and pa.Grist == g + pay.pay * #pay.ids)
	check("B has no plate to wear", not req(b, "plate", "w_john") and pb.Plate == nil)

	------------------------------------------------------------------ a session: it stays on, it does nothing, and nobody changes in the middle
	local hum = a.Character.Humanoid
	local hp, speed, jump = hum.MaxHealth, hum.WalkSpeed, hum.JumpHeight
	req(a, "dress", "john") until_(6, function() return skinOn(a) == nil end) task.wait(0.5)
	hum = a.Character.Humanoid
	check("off again, and nothing but looks was different", skinOn(a) == nil and pieces(a) == usual and hum.MaxHealth == hp and hum.WalkSpeed == speed and math.abs(hum.JumpHeight - jump) < 0.05, table.concat({ tostring(skinOn(a)), pieces(a), usual, hum.MaxHealth, hp, hum.WalkSpeed, speed, hum.JumpHeight, jump }, " "))
	check("back on", req(a, "dress", "john", "john_trick") and until_(8, function() return skinOn(a) == "john_trick" end))
	check("an outfit is kept", req(a, "outfit", "keep", 1) and pa.Outfits["1"].who == "john" and pa.Outfits["1"].skin == "john_trick" and pa.Outfits["1"].plate == pa.Plate)
	check("taken off, and all put on again at once", req(a, "dress", "john") and until_(8, function() return skinOn(a) == nil end) and req(a, "outfit", "wear", 1) and until_(12, function() return skinOn(a) == "john_trick" and not a:GetAttribute("Transforming") end))
	local odd
	for _, n in { 0, 1.5, 4, 13, -1, "1", {} } do if req(a, "outfit", "keep", n) or req(a, "outfit", "wear", n) then odd = tostring(n) end end
	check("three are everybody's, and no more", odd == nil and not req(a, "outfit", "wear", 2), odd)
	check("what comes with a pass isn't had by asking", not req(a, "plate", "patron") and not req(a, "face", "back", "patron") and not req(a, "face", "back", "polka") and not req(a, "emote", "pushup") and next(pa.Own) == nil)
	pa.Own.slots, pa.Own.patron = true, true
	check("and is with it", req(a, "outfit", "keep", 12) and req(a, "face", "back", "patron"))
	pa.Own = {}
	check("and is gone again without", not req(a, "outfit", "wear", 12) and require(RS.Shared.Social).face(pa).back == "plain")
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	task.spawn(req, a, "ready") req(b, "ready")
	check("they start together", until_(40, function() return a:GetAttribute("Run") and a:GetAttribute("Run") == b:GetAttribute("Run") end))
	task.wait(4)
	for _, pl in { a, b } do Combat.state(pl).iframe = os.clock() + 400 end
	check("A still has it on", skinOn(a) == "john_trick")
	check("and is as strong as B, who is in the usual clothes", a.Character.Humanoid.MaxHealth == b.Character.Humanoid.MaxHealth and math.abs(a.Character.Humanoid.WalkSpeed - b.Character.Humanoid.WalkSpeed) < 0.01, a.Character.Humanoid.MaxHealth .. "/" .. b.Character.Humanoid.MaxHealth)
	check("nobody changes in there", not req(a, "dress", "john", "john_salamander") and not req(a, "dress", "john") and not req(a, "plate", "w_john") and pa.Wear.john == "john_trick" and pa.Plate == "w_john")
	a:SetAttribute("CombatT", workspace:GetServerTimeNow() + 60) task.wait(1.2)
	s = ask(b, "skin", a)
	check("nothing drifts in a fight", s.id == "john_trick" and s.n == 0, s.n)
	a:SetAttribute("CombatT", 0)
	req(a, "leave") req(b, "leave")
	until_(20, function() return not a:GetAttribute("Run") and not b:GetAttribute("Run") and a.Character and b.Character and a.Character:FindFirstChild("Humanoid") and a.Character:GetAttribute("CharId") end)
	task.wait(3)
	check("and it is still on afterwards", skinOn(a) == "john_trick")
	a:LoadCharacter() -- what a death does
	check("and after coming back", until_(12, function() return skinOn(a) == "john_trick" end) and until_(5, function() local x = ask(b, "skin", a) return x.plate ~= nil end))

	------------------------------------------------------------------ a strife
	task.wait(1)
	req(a, "enter") task.wait(1.4) req(b, "enter") task.wait(1.2)
	req(a, "pvpmode", "duel") task.wait(0.3) req(a, "ready") req(b, "ready")
	check("a strife begins", until_(20, function() return a:GetAttribute("Match") and a:GetAttribute("Match") == b:GetAttribute("Match") end))
	task.wait(4)
	check("it is on in there too, and worth nothing", skinOn(a) == "john_trick" and a.Character.Humanoid.MaxHealth == b.Character.Humanoid.MaxHealth and not req(a, "dress", "john"))
	req(a, "leave") req(b, "leave") task.wait(1)
	check("all of it can be saved", (pcall(function() for _, p in { pa, pb } do game.HttpService:JSONEncode({ p.Skins, p.Wear, p.SkinPay, p.Plate }) end end)))
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
