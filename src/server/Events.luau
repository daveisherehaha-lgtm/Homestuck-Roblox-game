--[[ Makes what is written in shared/Events happen: the event a floor rolled and the twist it came with. Runs calls plan (while it builds a floor),
tick (four times a second), killed, picked and status, and hands over what it alone can do in Events.api: offer (a boon for one player), hand (three given
boons), hud, spot (a free place on the ring), foe (one more underling), drop (grist on the floor), invade, members, scale. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local B = require(Shared.Builders)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)
local List = require(Shared.Events)
local Combat = require(script.Parent.Combat)
local Data = require(script.Parent.Data)
local Enemies = require(script.Parent.Enemies)
local Folk = require(script.Parent.Folk)
local World = require(script.Parent.World)
local Bonds = require(script.Parent.Bonds)
require(script.Parent.Boons) -- its hooks on Combat come first; the ones below call them

local V, CF, FLAT = Vector3.new, CFrame.new, Vector3.new(1, 0, 1)
local Events = { api = {}, force = nil } -- force = { event, twist }: tests
local api = Events.api
local now = os.clock
local live = {} -- run id -> run, while its floor has an event or a twist

local function tell(run, text, color) for _, pl in api.members(run) do Data.toast(pl, text, color) end end
local function flash(at, r, color) Combat.fx("burst", { pos = at, radius = r, color = color }) end
local function of(e) return live[e.runId] end -- the run a foe belongs to, if its floor has anything on
local function mine(pl) return live[pl:GetAttribute("Run") or ""] end

------------------------------------------------------------------ what each event does. start(run, ev), tick(run, ev, t, list), killed(run, ev, e), status(run, ev) -> a few words
local DO = {}
DO.torrent = { start = function(run) run.mult *= 2 end }
DO.reckoning = { tick = function(run, ev, t, list)
	if t - (ev.last or run.floorStart) < 6 or run.gateOpen then return end
	ev.last = t
	for _, pl in list do
		local r = Combat.rootOf(pl)
		if r then Combat.meteor(r.Position + V(run.rng:NextNumber(-10, 10), -2.5, run.rng:NextNumber(-10, 10))) end
	end
end }
DO.guardian = { tick = function(run, ev, t, list)
	if ev.done or t - run.floorStart < 15 then return end
	ev.done = true
	local hp, dmg = api.scale(run)
	api.seen(run, Enemies.spawn("bro", CF(run.origin + V(0, 6, 0)), run.id, { hpScale = hp, dmgScale = run.bots and dmg or nil, grist = Content.grist[1] }))
end }

DO.doomed = { killed = function(run, ev, e)
	if e.again or e.def.boss or e.prime or e.copyOf then return end
	local at, grist = e.root.CFrame, e.grist
	Combat.fx("telegraph", { kind = "circle", pos = at.Position, radius = 4, dur = 1.1 })
	task.delay(1.1, function()
		if live[run.id] ~= run or run.ev ~= ev or run.gateOpen then return end
		flash(at.Position, 6, "C0141C")
		local hp, dmg = api.scale(run)
		local o = Enemies.spawn(e.id, at, run.id, { grist = grist, hpScale = hp * 0.6, dmgScale = dmg, name = "Doomed " .. e.def.name })
		o.again, o.worth = true, 3
		o.haste = 1.3
		local h = Instance.new("Highlight")
		h.FillTransparency, h.FillColor, h.OutlineColor, h.DepthMode, h.Parent = 0.55, B.hex("C0141C"), B.hex("C0141C"), Enum.HighlightDepthMode.Occluded, o.model
	end)
end }

DO.hoard = {
	start = function(run, ev) ev.left, ev.need = 60, 4 end,
	tick = function(run, ev, t, list)
		if ev.over then return end
		if not ev.at then
			if t - run.floorStart < 6 then return end
			ev.at, ev.from, ev.got = api.spot(run) * FLAT + run.origin * V(0, 1, 0), t, 0
			local dir = (run.origin - ev.at) * FLAT
			ev.at += dir.Unit * math.min(dir.Magnitude, 22) -- in from the edge
			local m = Instance.new("Model")
			m.Name = "Hoard"
			for i = 1, 26 do -- a pile: big ones underneath, small ones on top and rolled away
				local k, a = i / 26, i * 2.4
				local g = Content.grist[(i * 5) % #Content.grist + 1]
				local s = 2.3 - 1.3 * k
				local gem = B.part({ Name = "Gem", Size = V(s, s, s), CFrame = CF(ev.at + V(math.cos(a) * (3.4 - 2.9 * k), s * 0.4 + 2.6 * k, math.sin(a) * (3.4 - 2.9 * k))) * CFrame.Angles(i * 0.7, i, i * 0.4),
					Color = g[2], Material = "Neon", CanCollide = false, CanQuery = false, Parent = m })
				gem:SetAttribute("Grist", g[2])
				gem:AddTag("HS_Grist")
			end
			m.Parent, ev.model, ev.rest = run.floor.model, m, m:GetPivot()
			for i = 1, 2 do api.foe(run, nil, false, ev.at + V(i * 8 - 12, 4, 0)) end
			api.foe(run, nil, true, ev.at + V(0, 4, 4))
			tell(run, "SOMEBODY'S HOARD is on the floor, and it's sinking.", "F2A400")
		end
		local near = 0
		for _, pl in list do
			local r = Combat.rootOf(pl)
			if r and ((r.Position - ev.at) * FLAT).Magnitude < 9 then near += 1 end
		end
		if near > 0 then ev.got += 0.25 if ev.got % 1 == 0 then flash(ev.at + V(0, 2, 0), 5, "F2A400") end end
		local gone = math.clamp((t - ev.from) / ev.left, 0, 1)
		ev.model:PivotTo(ev.rest - V(0, gone * 5, 0))
		if ev.got >= ev.need then
			ev.over, ev.won = true, true
			ev.model:Destroy()
			flash(ev.at + V(0, 2, 0), 16, "F2A400")
			for i = 1, 10 + 4 * #list do api.drop(run, ev.at + V(run.rng:NextNumber(-9, 9), 1, run.rng:NextNumber(-9, 9)), 16, Content.grist[i % #Content.grist + 1]) end
			for _, pl in list do api.offer(pl) end
			tell(run, "THE HOARD IS YOURS. It was somebody's. Not any more.", "F2A400")
		elseif gone >= 1 then
			ev.over = true
			ev.model:Destroy()
			tell(run, "The hoard sank. It happens to money.", "9A9AA8")
		end
	end,
	status = function(run, ev) return ev.won and "YOURS" or ev.over and "SUNK" or ev.at and math.ceil(ev.left - (now() - ev.from)) .. " SECONDS" or nil end,
}

DO.orders = {
	start = function(run, ev) ev.done, ev.got, ev.nextT = 0, 0, now() + 8 end,
	tick = function(run, ev, t, list)
		if ev.done >= 3 and not ev.now then return end
		local o = ev.now
		if not o then
			if t < ev.nextT then return end
			repeat o = List.orders[run.rng:NextInteger(1, #List.orders)] until o ~= ev.last
			ev.now, ev.last, ev.n, ev.want, ev.till, ev.calm = o, o, 0, o.n + o.each * (#list - 1), t + List.ORDER_TIME, t
			for _, pl in list do Net.FX:FireClient(pl, "order", { text = string.format(o.text, ev.want), n = ev.done + 1, secs = List.ORDER_TIME }) end
			return
		end
		if o.what == "still" or o.what == "unhurt" then -- time spent doing as told: everybody has to
			local broke = false
			for _, pl in list do
				local r = Combat.rootOf(pl)
				if o.what == "still" and r and (r.AssemblyLinearVelocity * FLAT).Magnitude > 3 then broke = true end
				if o.what == "unhurt" and workspace:GetServerTimeNow() - (pl:GetAttribute("HitT") or 0) < 0.5 then broke = true end
			end
			if broke then ev.calm = t end
			ev.n = t - ev.calm
		end
		local won = ev.n >= ev.want
		if not won and t < ev.till then return end
		ev.now, ev.done, ev.nextT = nil, ev.done + 1, t + 2.5
		if won then
			ev.got += 1
			for _, pl in list do Data.earn(pl, 60) end
			tell(run, "COMMAND FOLLOWED. +60 grist" .. (run.gateOpen and ev.done < 3 and ". The gate can wait, if you want the rest." or ""), "4AC92B")
		else tell(run, "Nobody did as they were told. Fair enough.", "9A9AA8") end
		if ev.done >= 3 then
			if ev.got == 3 then
				for _, pl in list do api.offer(pl) end
				tell(run, "ALL THREE. Whoever is typing is delighted with you.", "4AC92B")
			end
		end
	end,
	count = function(run, ev, what, n) if ev.now and ev.now.what == what then ev.n += n or 1 end end,
	killed = function(run, ev) if ev.now and ev.now.what == "kill" then ev.n += 1 end end,
	status = function(run, ev) return ev.now and string.format("%d/%d", math.min(math.floor(ev.n), ev.want), ev.want) or ev.done >= 3 and ev.got .. " OF 3 FOLLOWED" or ev.done .. "/3" end,
}

DO.clock = {
	start = function(run, ev) ev.till = run.floorStart + List.CLOCK + 6 end, -- the arrival flyover doesn't count
	tick = function(run, ev, t, list)
		if ev.over then return end
		if run.gateOpen then
			ev.over, ev.won = true, true
			for _, pl in list do api.offer(pl) end
			tell(run, "IN TIME. Another boon for everybody.", "47DFF9")
		elseif t > ev.till then
			ev.over = true
			tell(run, "Too late. The clock doesn't mind, it never did.", "9A9AA8")
		end
	end,
	status = function(run, ev) return ev.won and "IN TIME" or ev.over and "TOO LATE" or math.max(math.ceil(ev.till - now()), 0) .. " SECONDS" end,
}

local function price(run, n) return math.floor(n * Progress.depth(run.depth).grist / 10 + 0.5) * 10 end
DO.stall = { start = function(run, ev)
	local kind = List.CONSORTS[run.fid] or "salamander"
	local a = run.rng:NextNumber(0, math.pi * 2)
	local at = run.origin + V(math.cos(a), 0, math.sin(a)) * 46
	local cf = CFrame.lookAt(at, V(run.origin.X, at.Y, run.origin.Z))
	local m = Instance.new("Model")
	m.Name = "Stall"
	local function P(size, off, color, props)
		local p = B.part({ Size = size, CFrame = cf * off, Color = color, Parent = m })
		for k, v in props or {} do p[k] = v end
		return p
	end
	local wood, dark = "9A6A3A", "5A3A1E"
	P(V(11, 0.5, 3), CF(0, 3, 0), wood) -- the counter: a plank over two crates, a striped cloth on poles over it
	for _, x in { -4.2, 4.2 } do
		P(V(2.2, 2.8, 2.4), CF(x, 1.4, 0), wood)
		for _, y in { 0.3, 1.4, 2.5 } do P(V(2.3, 0.2, 2.5), CF(x, y, 0), dark) end
	end
	for _, x in { -5.2, 5.2 } do P(V(0.4, 9, 0.4), CF(x, 4.5, 1.2), dark) end
	for i = 0, 7 do
		P(V(1.44, 0.25, 4.6), CF(-5.04 + i * 1.44, 8.9, -0.2) * CFrame.Angles(-0.22, 0, 0), i % 2 == 0 and Folk.COLOR[kind] or "F4F0E4", { CanCollide = false })
		P(V(1.44, 0.9, 0.2), CF(-5.04 + i * 1.44, 7.95, -2.42), i % 2 == 0 and Folk.COLOR[kind] or "F4F0E4", { CanCollide = false })
	end
	for i, g in { 3, 9, 14, 6 } do -- what is on it: grist, and three captchalogue cards
		local c = Content.grist[g][2]
		local gem = P(V(0.8, 0.8, 0.8), CF(-4.6 + i * 0.55, 3.6 + i % 2 * 0.2, -0.6 + i % 2 * 0.9), c, { Material = Enum.Material.Neon, CanCollide = false })
		gem:SetAttribute("Grist", c)
		gem:AddTag("HS_Grist")
	end
	for i = 0, 2 do
		P(V(1.1, 1.5, 0.08), CF(1.7 + i * 1.3, 4.05, 0.3) * CFrame.Angles(-0.2, 0, 0), "F4F4F8", { CanCollide = false })
		P(V(0.8, 0.9, 0.04), CF(1.7 + i * 1.3, 4.1, 0.24) * CFrame.Angles(-0.2, 0, 0), ({ "2A9CF4", "4AC92B", "F2740A" })[i + 1], { CanCollide = false })
	end
	P(V(2.6, 1.3, 2.2), CF(-0.7, 0.65, 2.9), wood) -- a crate to stand on
	P(V(2.7, 0.2, 2.3), CF(-0.7, 1.2, 2.9), dark)
	Folk.new(kind, "Shopkeeper", cf * CF(-0.7, 1.3, 2.7), 1.1, run.rng:NextInteger(1, 4)).Parent = m
	m.Parent = run.floor.model
	local used = {}
	local function sell(id, x, action, what, cost, give)
		local hold = P(V(0.6, 0.6, 0.6), CF(x, 4.2, -1.6), dark, { Transparency = 1, CanCollide = false })
		local q = World.prompt(hold, action, what .. " · " .. cost .. " GRIST", 7)
		q.Triggered:Connect(function(pl)
			local p = Data.get(pl)
			if mine(pl) ~= run or not p then return end
			used[pl] = used[pl] or {}
			if used[pl][id] then return Data.toast(pl, "One each. There's a queue. You can't see it, but there is.", "9A9AA8") end
			if p.Grist < cost then return Data.toast(pl, "That's " .. cost .. " grist. You have " .. p.Grist .. ".", "E81414") end
			used[pl][id] = true
			Data.addGrist(pl, -cost)
			flash(hold.Position, 5, Folk.COLOR[kind])
			give(pl)
		end)
	end
	sell("food", -3.6, "Eat something", "WARM FOOD", price(run, List.STALL.food), function(pl)
		local _, hum = Combat.rootOf(pl)
		if hum then hum.Health = hum.MaxHealth end
		Combat.fx("heal", { char = pl.Character })
	end)
	sell("boon", 0, "Buy a boon", "THE GOOD STUFF", price(run, List.STALL.boon), function(pl) api.offer(pl) end)
	sell("mystery", 3.6, "Buy what's in the bag", "A BAG", price(run, List.STALL.mystery), function(pl)
		local r = run.rng:NextNumber()
		if r < 0.35 then Data.toast(pl, "It's a boon! It was in a bag this whole time.", "4AC92B") api.offer(pl)
		elseif r < 0.7 then
			local g = price(run, 260)
			Data.earn(pl, g)
			Data.toast(pl, "There's " .. g .. " grist in it. Somebody priced this wrong.", "F2A400")
		else
			Data.toast(pl, "There's an underling in it. No refunds.", "E81414")
			if not run.gateOpen then api.foe(run, "imp", true, cf * V(0, 5, -8)) end
		end
	end)
end }

DO.choice = {
	start = function(run, ev)
		local who = List.DENIZENS[run.fid]
		task.delay(9, function()
			if live[run.id] ~= run or run.ev ~= ev or not run.floor then return end
			ev.model = Instance.new("Model")
			ev.model.Name = "Choice"
			ev.model.Parent = run.floor.model
			for _, pl in api.members(run) do Net.FX:FireClient(pl, "order", { text = who .. ": WHAT WOULD YOU GIVE UP?", secs = 5, voice = true }) end
			local function answer(x, color, action, what, f)
				local at = run.origin + V(x, 0, 0)
				World.spirograph(at + V(0, 6, 0), { 3, 4.5 }, ev.model, color)
				local base = World.pylon(at, ev.model, color)
				World.prompt(base, action, what, 9).Triggered:Connect(function(pl)
					if mine(pl) ~= run or ev.over then return end
					if not f(pl) then return end
					ev.over = true
					flash(at + V(0, 3, 0), 16, color)
					ev.model:Destroy()
					for _, o in api.members(run) do Bonds.secret(o, "choice") end
				end)
			end
			answer(-16, "B07AFF", "Give up a dream self", "A STRONG BOON FOR EVERYBODY", function(pl)
				if run.lives < 1 then Data.toast(pl, "There isn't one left to give.", "E81414") return false end
				run.lives -= 1
				for _, o in api.members(run) do api.rich(o) end
				tell(run, who .. " takes one of your dream selves, and keeps their side of it.", "B07AFF")
				return true
			end)
			answer(16, "F2A400", "Give up some blood", "A DREAM SELF FOR THE PARTY", function()
				for _, o in api.members(run) do
					local _, hum = Combat.rootOf(o)
					if hum then hum.Health = math.max(1, hum.Health * 0.35) end
				end
				run.lives = math.min(run.lives + 1, run.livesMax + 1)
				tell(run, who .. " takes it, and lets somebody sleep a little longer. Dream selves: " .. run.lives, "F2A400")
				return true
			end)
			api.hud(run)
		end)
	end,
	status = function(run, ev) return ev.over and "ANSWERED" or nil end,
}

local FELT = {}
function FELT.fast(run, ev, list) ev.haste, ev.hasteT = 1.5, now() + 7 for _, pl in list do Events.pace(pl, 1.4, 7) end end
function FELT.slow(run, ev, list) ev.haste, ev.hasteT = 0.5, now() + 6 for _, pl in list do Events.pace(pl, 0.7, 6) end end
function FELT.luck(run, ev) ev.luckT = now() + 7 end
function FELT.pin(run)
	local best
	for e in Combat.enemies do if e.runId == run.id and e.alive and not e.def.boss and (not best or e.hum.Health > best.hum.Health) then best = e end end
	if best then flash(best.root.Position, 6, "2E9E3A") best.hum.Health = 0 end
end
function FELT.ready(run, ev, list)
	for _, pl in list do
		local st = Combat.state(pl)
		for slot = 1, 3 do if (st.cds[slot] or 0) > now() then st.cds[slot] = now() Net.FX:FireClient(pl, "cd", { slot = slot, cd = 0 }) end end
	end
end
function FELT.mend(run, ev, list)
	for e in Combat.enemies do if e.runId == run.id and e.alive then e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + e.hum.MaxHealth * 0.3) end end
	for _, pl in list do
		local _, hum = Combat.rootOf(pl)
		if hum then hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.3) Combat.fx("heal", { char = pl.Character }) end
	end
end
function FELT.fires(run, ev, list)
	for i = 0, 4 + #list do
		task.delay(i * 0.35, function()
			if run.gateOpen or not run.floor then return end
			local at = run.origin + V(run.rng:NextNumber(-45, 45), 0.5, run.rng:NextNumber(-45, 45))
			local pl = list[i + 1] -- the first few are for you
			local r = pl and Combat.rootOf(pl)
			if r then at = r.Position - V(0, 2.5, 0) end
			Combat.fx("telegraph", { kind = "circle", pos = at + V(0, 2.4, 0), radius = 8, dur = 1.3 })
			task.delay(1.3, function()
				flash(at + V(0, 2, 0), 8, "FF7A1F")
				for _, o in Combat.playersNear(at, 8) do Combat.damagePlayer(o, 18) end
				for _, e in Combat.enemiesNear(at, 8) do Combat.damageEnemy(e, 60, nil, { knock = 25 }) end
			end)
		end)
	end
end
DO.felt = {
	start = function(run, ev) run.mult *= 1.5 ev.nextT = now() + 8 end,
	tick = function(run, ev, t, list)
		if t < ev.nextT or run.gateOpen then return end
		ev.nextT = t + List.FELT_EVERY
		local f
		repeat f = List.felt[run.rng:NextInteger(1, #List.felt)] until f ~= ev.last
		ev.last = f
		tell(run, string.format("%s, number %d. %s", f.who, f.n, f.text), "2E9E3A")
		FELT[f.does](run, ev, list)
	end,
	status = function(run, ev) return ev.last and ev.last.who or nil end,
}

DO.crew = {
	start = function(run, ev)
		run.hold, run.invaded = true, true -- the gate waits for them, and nobody else drops by
		local function pair(id, a, b, title, sub, toast, last)
			return { id = id, enemy = a, with = b, hp = 0.3, title = title, sub = sub, both = title, toast = toast, floors = {}, done = last }
		end
		local second = pair("crew2", "spades", "diamonds", "SLICK & DROOG", "The boss, and the one with the plan.", "SPADES SLICK and DIAMONDS DROOG would like to finish this.", function()
			run.hold = nil
			for _, pl in api.members(run) do
				api.rich(pl)
				Data.earn(pl, 413)
				Bonds.secret(pl, "wholecrew")
			end
			tell(run, "THE WHOLE CREW, sent home on foot. +413 grist", "FFD700")
		end)
		local first = pair("crew1", "clubs", "hearts", "DEUCE & BOXCARS", "The one with the bombs and the one with the axe.", "CLUBS DEUCE and HEARTS BOXCARS are here. That's half of them.", function()
			task.delay(4, function() if live[run.id] == run and run.ev == ev then api.invade(run, run.floorIdx, second) end end)
		end)
		task.delay(10, function() if live[run.id] == run and run.ev == ev then api.invade(run, run.floorIdx, first) end end)
	end,
}

------------------------------------------------------------------ what Runs calls
function Events.plan(run, special) -- special: an event somebody has already arranged
	local profiles = {}
	for _, pl in api.members(run) do table.insert(profiles, Data.get(pl)) end
	local force = run.force or Events.force -- run.force: an owner's test session (Runs.startTest)
	local ease = run.ease or {}
	local bare = ease.bare and run.floorIdx == 1
	run.event = force and force[1] or special or not force and not bare and run.rng:NextNumber() < List.CHANCE and List.pick(run.rng, run.fid, profiles, ease.kind) or nil
	run.twist = force and force[2] or not force and not ease.kind and run.rng:NextNumber() < List.twistChance(run.bots and math.ceil(run.bots.room / 4) or run.depth) and List.pickTwist(run.rng, run.fid) or nil
	run.ev = run.event and {} or nil
	if run.event or run.twist then live[run.id] = run end
	if run.twist == "dark" then run.mult *= 1.4 end
	local d = run.event and DO[run.event]
	if d and d.start then d.start(run, run.ev) end
	for _, pl in api.members(run) do pl:SetAttribute("Twist", run.twist) end
end
function Events.clear(run) -- the floor is going, or the session is
	live[run.id] = nil
	run.event, run.twist, run.ev, run.hold = nil, nil, nil, nil
	for _, pl in Players:GetPlayers() do if pl:GetAttribute("Run") == run.id then pl:SetAttribute("Twist", nil) end end
end
function Events.tick(run, t, list)
	local d = run.event and DO[run.event]
	if not d or not run.ev then return end
	if d.tick then d.tick(run, run.ev, t, list) end
	local s = d.status and run.ev and d.status(run, run.ev)
	if s ~= run.ev.shown then
		run.ev.shown = s
		api.hud(run)
	end
end
function Events.status(run) -- for the objective panel: the event's name and how it stands, the twist's name
	if not run.event and not run.twist then return nil end
	local e = run.event and List.list[run.event]
	return { event = e and e.name, color = e and e.color, state = run.ev and run.ev.shown, order = run.ev and run.ev.now and string.format(run.ev.now.text, run.ev.want) or nil, twist = run.twist and List.twistText(run.twist, run.fid) or nil }
end
function Events.card(run) -- for the floor card: { name, text } of each
	local out = {}
	if run.event then table.insert(out, List.list[run.event]) end
	if run.twist then local n, x = List.twistText(run.twist, run.fid) table.insert(out, { name = n, text = x, color = "B07AFF" }) end
	return #out > 0 and out or nil
end
function Events.killed(run, e)
	local d = run.event and DO[run.event]
	if d and d.killed then d.killed(run, run.ev, e) end
	if run.twist == "unstable" and not e.def.boss and not run.gateOpen then
		local at = e.root.Position
		Combat.fx("telegraph", { kind = "circle", pos = at, radius = 9, dur = 1 })
		task.delay(1, function()
			if live[run.id] ~= run then return end
			flash(at, 9, "B07AFF")
			for _, pl in Combat.playersNear(at, 9) do Combat.damagePlayer(pl, 14) end
			for _, o in Combat.enemiesNear(at, 9) do Combat.damageEnemy(o, 45, nil, { knock = 30, dir = o.root.Position - at }) end
		end)
	end
end
function Events.staying(run) -- the gate is open, but there is more here for whoever stays: the floor keeps sending foes
	local ev = run.ev
	return ev and (run.event == "orders" and ev.done < 3 or run.event == "hoard" and not ev.over) or false
end
function Events.picked(run) if run.event == "orders" then DO.orders.count(run, run.ev, "pick") end end
function Events.crowd(run) return run.twist == "swarm" and 1.7 or 1, run.twist == "swarm" and 0.5 or 1 end -- how many at a time, how tough

------------------------------------------------------------------ what it does to the fighting
local function told(pl, what)
	local run = mine(pl)
	if run and run.event == "orders" and run.ev then DO.orders.count(run, run.ev, what) end
end
local casted, dodged, worth = Combat.casted, Combat.dodged, Combat.worth
function Combat.casted(pl, st, root, slot, a, color)
	casted(pl, st, root, slot, a, color)
	told(pl, "cast")
	local run = mine(pl)
	if run and run.twist == "swift" and not a.ult and (st.cds[slot] or 0) > now() then
		st.cds[slot] = now() + (st.cds[slot] - now()) * 0.7
		Net.FX:FireClient(pl, "cd", { slot = slot, cd = st.cds[slot] - now() })
	end
end
function Combat.dodged(pl, st, root)
	dodged(pl, st, root)
	told(pl, "dodge")
end
function Combat.worth(pl, e, opts, st, mult, crit)
	mult, crit = worth(pl, e, opts, st, mult, crit)
	local run = of(e)
	if not run or opts.flat then return mult, crit end
	if run.twist == "thinice" and not opts.proc then mult *= 1.35 end
	if run.ev and (run.ev.luckT or 0) > now() and not crit then return mult * (1.5 + Data.mod(pl, "critMult")), true end
	if st.swing == "heavy" and not opts.proc and run.event == "orders" and now() - (st.toldT or 0) > 0.25 then
		st.toldT = now()
		told(pl, "heavy")
	end
	return mult, crit
end
table.insert(Combat.damageHooks, function(pl, amount)
	local run = mine(pl)
	return run and run.twist == "thinice" and amount * 1.35 or amount
end)
function Enemies.pace(e) -- how fast a foe walks here
	local run = of(e)
	if not run then return 1 end
	local ev = run.ev
	return (e.haste or 1) * (run.twist == "swift" and 1.25 or 1) * (ev and ev.hasteT and ev.hasteT > now() and ev.haste or 1)
end
function Enemies.sight(e) local run = of(e) return run and run.twist == "dark" and not e.def.boss and (e.hum.Health < e.hum.MaxHealth and 80 or 46) or nil end
function Events.pace(pl, mult, dur) -- one of the Felt changes how fast somebody is
	local st = Combat.state(pl)
	st.buffs.speed = { mult = mult, untilT = now() + dur }
	local _, hum = Combat.rootOf(pl)
	if not hum then return end
	hum.WalkSpeed = Data.speed(pl) * mult
	task.delay(dur, function() if hum.Parent and not st.blocking and (st.buffs.speed == nil or st.buffs.speed.untilT <= now()) then hum.WalkSpeed = Data.speed(pl) end end)
end

return Events
