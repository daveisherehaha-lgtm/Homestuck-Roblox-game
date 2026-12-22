-- Two players, part 3: strifes. Finding each other, the rules between players, the clock, a rematch, and walking out. See run.ps1.
local RS, Players, Log = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("LogService")
local R = Instance.new("RemoteFunction") R.Name = "TwoR" R.Parent = RS
local errs = {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m) end end)
local t0 = os.clock()
local function say(s) print(("TWO| %5.1fs %s"):format(os.clock() - t0, s)) end
local function check(name, ok, detail) say((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and "  [" .. tostring(detail) .. "]" or "")) return ok end
local function until_(sec, fn) local t = os.clock() while os.clock() - t < sec do local v = fn() if v then return v end task.wait(0.1) end return fn() end
local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Pvp = require(S.Data), require(S.Combat), require(S.Pvp)
local Content, Duels, Progress = require(RS.Shared.Content), require(RS.Shared.Duels), require(RS.Shared.Progress)
if not until_(80, function() return #Players:GetPlayers() >= 2 end) then say("FAIL only " .. #Players:GetPlayers() .. " players came") return end
local a, b = table.unpack(Players:GetPlayers())
local function req(pl, ...) task.wait(0.25) return R:InvokeClient(pl, "req", ...) end
local function hum(pl) return pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") end
local function rungs(p, from) local g = 0 for r = from + 1, Content.rung(p.XP) do g += Progress.rungGrist(r) end return g end
local function match() return Pvp.matches[a:GetAttribute("Match") or b:GetAttribute("Match") or ""] end
local function begun(m) return until_(8, function() return m.entries[a] and m.entries[b] and not a.Character:FindFirstChildOfClass("ForceField") and not b.Character:FindFirstChildOfClass("ForceField") end) end
local function home() return until_(14, function() return not a:GetAttribute("Match") and not b:GetAttribute("Match") and Combat.rootOf(a) and Combat.rootOf(b) and Combat.rootOf(a).Position.Z > -1000 and Combat.rootOf(b).Position.Z > -1000 end) end
local function run()
	check("both are ready", until_(30, function() return Data.get(a) and Data.get(b) and hum(a) and hum(b) and a.Character:GetAttribute("CharId") and b.Character:GetAttribute("CharId") end))
	task.wait(3)
	local pa, pb = Data.get(a), Data.get(b)

	-- finding each other: A walks about, B stands on a gate
	check("nobody can look for a session this way", not req(a, "seek", "session") and not a:GetAttribute("Seeking"))
	check("A looks for a 1 v 1", req(a, "seek", "duel") and until_(3, function() return a:GetAttribute("Seeking") == "1 V 1  ·  1 OF 2" end), a:GetAttribute("Seeking"))
	task.wait(2.5)
	check("and isn't matched with themself", not match() and a:GetAttribute("Seeking") ~= nil)
	req(b, "enter") task.wait(1.6) req(b, "pvpmode", "duel")
	check("A is brought to B's gate", until_(4, function() return not a:GetAttribute("Seeking") and (Combat.rootOf(a).Position - Combat.rootOf(b).Position).Magnitude < 8 end))
	task.wait(1.2) req(a, "ready") req(b, "ready")
	local m = until_(14, match)
	if not check("the strife starts", m ~= nil) then return end
	check("in a place made for one", Duels.arenas.duel[m.land] ~= nil, m.land)
	check("both land", begun(m) ~= nil)
	local ra, rb = Combat.rootOf(a), Combat.rootOf(b)
	local gap = (ra.Position - rb.Position).Magnitude
	check("on opposite sides, on the ground", gap > 38 and math.abs(ra.Position.Y - rb.Position.Y) < 1 and ra.Position.Y > 1 and ra.Position.Y < 6, ("%.0f apart, y %.1f"):format(gap, ra.Position.Y))
	local on = 0
	for _, d in m.floor.model:GetDescendants() do if d:IsA("ProximityPrompt") and d.Enabled then on += 1 end end
	check("nothing in it can be used", on == 0, on)
	check("both see who is in it", R:InvokeClient(a, "strip") == 2 and R:InvokeClient(b, "strip") == 2)

	-- the rules
	local ea, eb = m.entries[a], m.entries[b]
	local sb = Combat.state(b)
	Combat.damageEnemy(eb, 10, a, { stun = 2 })
	local first = sb.stunUntil - os.clock()
	task.wait(0.7) Combat.damageEnemy(eb, 10, a, { stun = 2 })
	check("a stun is short, and can't be chained", first > 0.4 and first <= Duels.STUN and sb.stunUntil < os.clock(), ("%.2f"):format(first))
	local sa = Combat.state(a)
	local function hit() local h = hum(b).Health Combat.damageEnemy(eb, 40, a) return h - hum(b).Health end
	local plain = hit()
	sa.buffs.sapped = { mult = Duels.SAP, untilT = os.clock() + 2 }
	local weak = hit() sa.buffs.sapped = nil
	sa.luck = { hits = 1, mult = 2.5 }
	local lucky, after = hit(), hit()
	check("weakened, lucky, and back to normal", weak < plain and lucky > plain and lucky <= math.ceil(plain * Duels.MULT) + 1 and after == plain, table.concat({ plain, weak, lucky, after }, " "))
	hum(b).Health = 250

	-- the clock
	m.card.ends = workspace:GetServerTimeNow() + 0.5
	local ga, gb, xa, xb = pa.Grist, pb.Grist, Content.rung(pa.XP), Content.rung(pb.XP)
	hum(b).Health = 40
	check("past the clock both lose health", until_(5, function() return hum(a).Health < 250 and hum(b).Health < 40 end) ~= false, math.floor(hum(a).Health) .. "/" .. math.floor(hum(b).Health))
	check("and it ends", until_(14, function() return m.over end)) task.wait(0.4)
	check("A wins and is paid, B is paid for losing", pa.Grist - ga - rungs(pa, xa) == 175 and pb.Grist - gb - rungs(pb, xb) == 40, (pa.Grist - ga - rungs(pa, xa)) .. "/" .. (pb.Grist - gb - rungs(pb, xb)))
	check("it is on the record", pa.Stats.pvpwins == 1 and pa.Stats.pvpstreak == 1 and pa.Stats.won_duel == 1 and pb.Stats.pvp == 1 and pb.Stats.pvpstreak == 0 and not pb.Stats.pvpwins)

	-- again
	check("a rematch needs both", req(a, "rematch") and (task.wait(6) or true) and match() == nil)
	task.wait(0.5) req(b, "rematch")
	local old = m
	m = until_(20, function() local n = match() return n ~= old and n end)
	if not check("the rematch starts", m ~= nil and m ~= false) then return end
	check("somewhere else", m.land ~= old.land, old.land .. " > " .. m.land)
	check("both land again", begun(m) ~= nil)
	on = 0
	for _, d in m.floor.model:GetDescendants() do if d:IsA("ProximityPrompt") and d.Enabled then on += 1 end end
	check("nothing in this one can be used either", on == 0, on)
	check("with full health", hum(a).Health == Duels.HP and hum(b).Health == Duels.HP, hum(a).Health .. "/" .. hum(b).Health)

	-- walking out
	ga, gb, xa, xb = pa.Grist, pb.Grist, Content.rung(pa.XP), Content.rung(pb.XP)
	req(b, "leave") until_(4, function() return m.over end) task.wait(0.4)
	check("walking out pays nothing, and winning like that a quarter", pb.Grist == gb and pa.Grist - ga - rungs(pa, xa) == math.floor(150 * 1.1 / 4), (pb.Grist - gb) .. "/" .. (pa.Grist - ga - rungs(pa, xa)))
	check("and it is a loss", pb.Stats.pvp == 2 and pa.Stats.pvpstreak == 2 and pa.Stats.pvpbest == 2)
	check("no rematch is offered", not req(a, "rematch"))
	check("both are back in the lobby", home())
	task.wait(5)
	check("the arenas are gone", next(Pvp.matches) == nil)
end
local ok, err = pcall(run)
if not ok then say("FAIL the test itself: " .. tostring(err)) end
local ea, eb = R:InvokeClient(a, "errors"), R:InvokeClient(b, "errors")
check("no script errors", #errs == 0 and #ea == 0 and #eb == 0, table.concat({ errs[1] or "", ea[1] or "", eb[1] or "" }, " | "))
say("END")
