local S = game.ServerScriptService:WaitForChild("Server")
local Data, Combat, Enemies, Runs, Story = require(S.Data), require(S.Combat), require(S.Enemies), require(S.Runs), require(S.Story)
local f = Instance.new("BindableFunction") f.Name = "TestHook" f.Parent = game.ServerStorage
f.OnInvoke = function(cmd, a, b, ...)
	if cmd == "call" then return require(S[a])[b](...) -- a: a module, b: a function of it. (require from the command bar would make a second copy of the module)
	elseif cmd == "get" then return require(S[a])[b] -- a table of it
	elseif cmd == "talk" then require(S.Adventure).talk(game.Players:GetPlayers()[1], require(S.Lands).PEOPLE[a][b]) return -- a: a Land; b: who. ("get" and "call" hand over copies: a person has to be looked up in here)
	elseif cmd == "room" then -- a: a Land; b: what to do in its hidden room
		local R = require(S.Rooms).list[a]
		if b == "is" then return { done = R.done, open = R.m.Panel.CanCollide == false, answer = R.answer(), inside = next(R.inside) ~= nil } end
		return R[b](...)
	end
	local pl = game.Players:GetPlayers()[1]
	local p = Data.get(pl)
	if cmd == "mastery" then return require(S.Mastery).dev(pl, a, b) -- a: who; b: points, 1 to 5 for a challenge, or "all"
	elseif cmd == "sticker" then return require(S.Stickers).give(pl, a) -- a: an id of tools/StickersTest
	elseif cmd == "four" then -- a: mode. Me and stand-ins, through the game's own Pvp (its rematch starts a match for a given list)
		local RS = game.ReplicatedStorage
		local Net, Pvp, Duels = require(RS.Shared.Net), require(S.Pvp), require(RS.Shared.Duels)
		local FX, State = Net.FX, Net.State
		if typeof(FX) == "Instance" then
			local function wrap(r) return { FireClient = function(_, to, k, ...) if typeof(to) == "Instance" and k ~= "strife" and k ~= "results" then r:FireClient(to, k, ...) end end, FireAllClients = function(_, ...) r:FireAllClients(...) end, OnServerEvent = r.OnServerEvent } end
			Net.FX, Net.State = wrap(FX), wrap(State)
		end
		local out, list, size = {}, { pl }, Pvp.MODES[a].size
		local function check(n, ok, d) table.insert(out, (ok and "ok   " or "FAIL ") .. a .. ": " .. n .. (d and "  [" .. tostring(d) .. "]" or "")) end
		for i = 2, size do
			local c = Instance.new("Model") c.Name = "Stand" .. i
			local r = Instance.new("Part") r.Name, r.Size = "HumanoidRootPart", Vector3.new(2, 2, 1) r.Parent = c c.PrimaryPart = r
			local hum = Instance.new("Humanoid") hum.RequiresNeck, hum.HipHeight = false, 2 hum.Parent = c c:SetAttribute("CharId", "dave")
			c:PivotTo(CFrame.new(0, 10, 0)) c.Parent = workspace
			local at = {}
			list[i] = { Character = c, Parent = workspace, Name = c.Name, DisplayName = c.Name, UserId = -i, GetAttribute = function(_, k) return at[k] end, SetAttribute = function(_, k, v) at[k] = v end }
		end
		Pvp.offer({ mode = a, list = list, entries = {} })
		for _, p in list do Pvp.rematch(p) end
		local t = os.clock() local m repeat task.wait(0.1) m = Pvp.matches[pl:GetAttribute("Match") or ""] until m or os.clock() - t > 5
		if not m then return "FAIL no match" end
		task.wait(5)
		local C, where, side = m.floor.model:GetAttribute("Center"), {}, {}
		local near = 1e9
		for i, p in list do
			local at = p.Character.PrimaryPart.Position - C
			local k = p:GetAttribute("Team") side[k] = side[k] or {} table.insert(side[k], p)
			table.insert(where, ("%d:%.0f,%.1f,%.0f"):format(k, at.X, at.Y, at.Z))
			for j = 1, i - 1 do if list[j]:GetAttribute("Team") ~= k then near = math.min(near, (list[j].Character.PrimaryPart.Position - C - at).Magnitude) end end
		end
		check("everyone lands on " .. m.land, near > 25, table.concat(where, "  "))
		local function kill(p, by) local e = m.entries[p] e.hum.Health = 1 Combat.damageEnemy(e, 200, by) task.wait(0.4) end
		local won = p.Stats.pvpwins or 0
		if Pvp.MODES[a].teams < size then
			local mine = side[pl:GetAttribute("Team")] local other = side[3 - pl:GetAttribute("Team")]
			check("two on each side", #mine == 2 and #other == 2)
			local mate = mine[1] == pl and mine[2] or mine[1]
			local function swing(at) -- a real heavy attack at someone stood right in front of me
				at.Character:PivotTo(pl.Character:GetPivot() * CFrame.new(0, 0, -4)) task.wait(0.2)
				local h = at.Character.Humanoid.Health
				Combat.state(pl).lastHeavy = 0
				Combat.handleAction(pl, "heavy", pl.Character:GetPivot().LookVector) task.wait(1)
				return h - at.Character.Humanoid.Health
			end
			local d1 = swing(mate) mate.Character:PivotTo(CFrame.new(C + Vector3.new(30, 3, 0)))
			local d2 = swing(other[1])
			check("a swing goes through a partner and hits a rival", d1 == 0 and d2 > 0, d1 .. "/" .. d2)
			kill(other[1], pl) check("one down doesn't end it", not m.over)
			kill(mate, other[2]) check("one each down doesn't either", not m.over)
			kill(other[2], pl)
		else
			check("everyone for themself", #side == size)
			for i = 2, size do check("still going", not m.over) kill(list[i], pl) end
			check("places count down", m.place[list[2]] == size and m.place[list[size]] == 2)
		end
		check("it ends, and I won", m.over and (p.Stats.pvpwins or 0) == won + 1)
		task.wait(5.5) check("I am home, the arena is gone", not pl:GetAttribute("Match") and next(Pvp.matches) == nil and pl.Character:GetPivot().Position.Z > -1000)
		for i = 2, size do list[i].Character:Destroy() end
		return table.concat(out, "\n")
	end
	if cmd == "skin" then -- a: what. "own": b is mine to buy or wear without earning it. "state": b
		local K = require(game.ReplicatedStorage.Shared.Skins)
		if a == "earn" then -- everything any skin asks for, all at once
			for _, id in K.order do p.Skins[id] = K.list[id].cost and true or nil end
			Data.push(pl)
		elseif a == "grist" then p.Grist = b Data.push(pl)
		elseif a == "try" then K.list[b].cost = nil K.list[b].get = { text = "", has = function() return true end } p.Wear[p.Selected] = b require(S.Avatar).apply(pl) -- on, whether or not it is earned
		elseif a == "plate" then p.SkinPay[b] = true p.Plate = b require(S.Avatar).apply(pl)
		end
		local own = {}
		for _, id in K.order do if K.has(p, id) then table.insert(own, id) end end
		return ("grist=%d plate=%s skin=%s worn=%s own=%d"):format(p.Grist, tostring(p.Plate), tostring(pl.Character:GetAttribute("Skin")), tostring(p.Wear[p.Selected]), #own)
	end
	if cmd == "tour" then local W = require(S.World) if _G.T then _G.T:Destroy() end local o = W.buildFloor(a, Vector3.new(20000, 0, 0), Random.new(b or 5)) _G.T = o.model pl:SetAttribute("Safe", o.spawn.Position) pl:SetAttribute("Floor", a) pl.Character:PivotTo(o.spawn) return "at " .. a end
	if cmd == "asc" then -- a: what. b: to what. The trial I am in: where things are, so a script can play it
		local g = require(S.Ascents).peek(pl)
		local m = p.Ascent[p.Selected] or {}
		if a == "lives" and g then g.lives = b return end
		return ("%s lives=%s n=%s t=%.1f tries=%s form=%s owned=%s deed=%s bed=%s sel=%s"):format(tostring(pl:GetAttribute("Zone")), g and g.lives or "-", g and tostring(g.n) or "-", g and g.t0 and g:t() or -1, g and g.tries or "-", tostring(pl.Character:GetAttribute("Form")), tostring(p.Owned[p.Selected .. "_GT"]), tostring(m.deed), tostring(m.bed), p.Selected)
	end
	if cmd == "trait" then -- in a session: every God Tier's trait measured against the same blow from somebody without one. Needs grantEverything first
		local out = {}
		local function be(id, form) p.Selected, p.Form = id, form pl.Character:SetAttribute("CharId", id) pl.Character:SetAttribute("Form", form) Combat.reset(pl) end
		local was, wasForm = p.Selected, p.Form
		local rnd, fx = math.random, Combat.fx
		local root = pl.Character.HumanoidRootPart
		local seen = {}
		Combat.fx = function(k, d) if k == "gift" or k == "godrise" then seen[d.id] = (seen[d.id] or 0) + 1 end return fx(k, d) end
		local function foe(dist, hp) local e = Enemies.spawn("imp", root.CFrame * CFrame.new(0, 1, -dist), pl:GetAttribute("Run"), { quiet = true }) e.floor = Vector3.new(20000, 0, 0) e.stunUntil = os.clock() + 1e5 e.hum.MaxHealth, e.hum.Health = 4000, 4000 * (hp or 1) e.root.Anchored = true return e end
		local function hit(e, n) local sum, worst = 0, 0 for _ = 1, n or 1 do local h = e.hum.Health Combat.damageEnemy(e, 100, pl, {}) local d = h - e.hum.Health sum += d worst = math.max(worst, d) e.hum.Health = h end return sum, worst end
		local function check(n, ok, d) table.insert(out, (ok and "ok   " or "FAIL ") .. n .. "  [" .. tostring(d) .. "]") end
		-- crits are chance: read the plain blow as the smallest of twelve
		local function plain(e) local least = 1e9 for _ = 1, 12 do least = math.min(least, (hit(e))) end return least end
		be("karkat", "O") local far, near, low = foe(60), foe(3), foe(6, 0.2)
		local base = plain(near)
		be("jade", "GT") check("jade: 60 studs off hits a quarter harder", math.abs(plain(far) / base - 1.25) < 0.03 and plain(near) / base < 1.03, plain(far) / base)
		be("dirk", "GT") check("dirk: a foe on its last quarter", math.abs(plain(low) / base - 1.25) < 0.03 and plain(near) == base, plain(low) / base)
		be("rose", "GT") local fresh = foe(8) local first = hit(fresh) check("rose: the first blow is a crit, the rest are not all", first >= base * 1.45 and plain(fresh) == base, first / base)
		be("roxy", "GT") Combat.state(pl).quietT = os.clock() - 4 local a1 = hit(near) check("roxy: out of nowhere, once", a1 >= base * 1.45 and plain(near) == base and seen.roxy == 1, a1 / base)
		be("vriska", "GT") local got = {} for i = 1, 16 do got[i] = hit(near) end check("vriska: the eighth and the sixteenth", got[8] >= base * 1.95 and got[16] >= base * 1.95 and seen.vriska == 2, got[8] / base .. " " .. got[16] / base)
		be("john", "GT") near.root.Anchored = false near.stunUntil = 0 Combat.dodged(pl, Combat.state(pl), root) check("john: a dodge throws them back", near.root.AssemblyLinearVelocity.Magnitude > 40 and seen.john == 1, near.root.AssemblyLinearVelocity.Magnitude) near.root.Anchored = true
		be("dave", "GT") local st = Combat.state(pl) st.cds[1] = os.clock() + 5 Combat.dodged(pl, st, root) check("dave: a second off", math.abs(st.cds[1] - os.clock() - 4) < 0.1, st.cds[1] - os.clock())
		local hum = pl.Character.Humanoid
		be("jane", "GT") hum.Health = hum.MaxHealth * 0.5 local h0 = hum.Health local dead = foe(5) dead.hum.Health = 1 Combat.damageEnemy(dead, 100, pl, {}) check("jane: a beaten foe mends her", math.abs((hum.Health - h0) / hum.MaxHealth - 0.04) < 0.01, (hum.Health - h0) / hum.MaxHealth)
		be("aradia", "GT") local one, two = foe(45), foe(48) two.root.CFrame = one.root.CFrame * CFrame.new(5, 0, 0) one.hum.Health = 1 local t0 = two.hum.Health Combat.damageEnemy(one, 100, pl, {}) task.wait(0.6) check("aradia: it strikes once more", two.hum.Health < t0, t0 - two.hum.Health)
		be("jake", "GT") local s2 = Combat.state(pl) s2.iframe = 0 hum.Health = hum.MaxHealth local x1 = Combat.damagePlayer(pl, 20) hum.Health = hum.MaxHealth * 0.3 local x2 = Combat.damagePlayer(pl, 20) check("jake: a quarter less when low", x1 and x2 and x2 / x1 < 0.8, tostring(x1) .. "/" .. tostring(x2))
		hum.Health = 10 Combat.damagePlayer(pl, 5000) check("gets up once", hum.Health > hum.MaxHealth * 0.45 and seen.jake == 1, hum.Health)
		Combat.state(pl).iframe = 0 hum.Health = 1e3 be("karkat", "O") hum.Health = hum.MaxHealth Combat.state(pl).iframe = 0
		check("and not twice, and not without it", not Combat.rise(pl, Combat.state(pl), root, hum), "")
		for e in Combat.enemies do if e.hum.MaxHealth == 4000 then e.model:Destroy() end end
		Combat.fx = fx
		be(was, wasForm)
		return table.concat(out, "\n")
	end
	if cmd == "anc" then
 -- a: id. How far an ancestor's file is
		local An = require(game.ReplicatedStorage.Shared.Ancestors)
		return ("%d%% %s told=%s track=%s title=%s heirloom=%s"):format(An.percent(p, a), game.HttpService:JSONEncode(p.Anc[a] or {}), tostring(An.told(p, a)), tostring(p.Track), tostring(p.Title), tostring(p.Heirloom))
	end
	if cmd == "page" then -- a: id. Steps into an ancestor's page; false: leaves the one you are in
		local Ar = require(S.Archive)
		if a then p.Anc[a] = p.Anc[a] or {} p.Anc[a].found = true Ar.enter(pl) task.wait(0.3) Ar.step(pl, a) return tostring(pl:GetAttribute("Zone")) end
		for _, q in workspace.World:GetDescendants() do if q.Name == "Out" and q:FindFirstChildOfClass("ProximityPrompt") then q:Destroy() end end
		Ar.leave(pl) return "left"
	elseif cmd == "begin" then -- the fight in the page I am in, without the talk
		local _, inside, begin = require(S.Archive).peek()
		if not inside[pl] then return "not in a page" end
		begin(inside[pl]) return "begun"
	elseif cmd == "act" then -- a: which of a page's moves, now. The one in the page I am in
		for e in Combat.enemies do if e.alive and e.def.acts and e.runId == pl:GetAttribute("Zone") then e.lastAct = 0 for _, Q in e.def.acts do e.acted = e.acted or {} e.acted[Q.id] = Q.id == a and -999 or os.clock() + 60 end return "asked" end end return "nobody"
	end
	if cmd == "foe" then -- a: id. The same for a foe's file
		local F = require(game.ReplicatedStorage.Shared.FoeFiles)
		local has = {}
		for _, d in F.pieces(a) do if F.has(p, a, d.id) then table.insert(has, d.id) end end
		return ("%d%% [%s] paid=%s wins=%d track=%s"):format(F.percent(p, a), table.concat(has, " "), tostring((p.Foes[a] or {}).paid), (p.Discoveries[a] or {}).beaten or 0, tostring(p.Track))
	elseif cmd == "forget" then p.Foes[a], p.Discoveries[a] = nil, nil
	elseif cmd == "spare" then Story.spare(pl, p) return "spared"
	elseif cmd == "place" then -- a: id. b: how far off. Puts the newest of them there
		local new
		for e in Combat.enemies do if e.id == a and e.alive and (not new or e.born > new.born) then new = e end end
		if new then new.root.CFrame = pl.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -b) end return new and "there" or "none"
	elseif cmd == "file" then -- a: id. How far a file is, and what is in it
		local R = require(game.ReplicatedStorage.Shared.Research)
		return ("%d%% %s track=%s title=%s owned=%s"):format(R.percent(p, a), game.HttpService:JSONEncode(p.Files[a] or {}), tostring(p.Track), tostring(p.Title), tostring(p.Owned[a .. "_O"]))
	elseif cmd == "clearfloor" then -- the objective is met now, by the game's own clock. a: count this many kills first
		local run = Runs.get(pl) if not run then return "no run" end
		run.kills = math.max(run.kills, a or 0) run.target = 0
		local t = os.clock() repeat task.wait(0.05) until run.gateOpen or os.clock() - t > 3
		return ("%s open=%s kills=%d"):format(run.fid, tostring(run.gateOpen), run.kills)
	elseif cmd == "gate" then Runs.enterGate(pl) return "gate"
	elseif cmd == "brief" then -- what a bot needs to play the session, as JSON. a: true shows it on workspace's Brief attribute, for the Client, until the session ends
		local function xyz(v) return { math.floor(v.X * 10) / 10, math.floor(v.Y * 10) / 10, math.floor(v.Z * 10) / 10 } end
		local function brief()
			local run = Runs.get(pl) if not run or not run.floor then return nil end
			local o = { fid = run.fid, idx = run.floorIdx, of = #run.floors, floors = run.floors, obj = run.obj, event = run.event, inv = run.invader and run.invader.id, have = run.progress, want = run.target, open = run.gateOpen, lives = run.lives, foes = {}, orbs = {}, pylons = {}, o = xyz(run.origin), kills = run.kills }
			if run.gateOpen and run.gatePos then o.gate = xyz(run.gatePos) end
			for e in Combat.enemies do if e.runId == run.id and e.alive and not e.dummy then table.insert(o.foes, { e.id, xyz(e.root.Position), math.floor(e.hum.Health) }) end end
			for _, b in run.orbs do if #o.orbs < 12 then table.insert(o.orbs, xyz(b.pos)) end end
			for _, y in run.pylons or {} do if not y.done then table.insert(o.pylons, xyz(y.pos)) end end
			return game.HttpService:JSONEncode(o)
		end
		if a then task.spawn(function() local miss = 0 while miss < 40 do local b = brief() workspace:SetAttribute("Brief", b) miss = b and 0 or miss + 1 task.wait(0.15) end end) end
		return brief()
	elseif cmd == "newbies" then -- (a: how they start instead, { XP = 700, Clears = { battlefield = 1 } } is somebody's second) every session from here on is somebody's first: the save is emptied before each one, the bot is told what it needs, and what hurt is counted ("hurts" reads it)
		_G.hurts = {}
		local plain = Combat.damagePlayer
		function Combat.damagePlayer(who, n, ...)
			local got = plain(who, n, ...)
			if got then
				local f, l = debug.info(2, "sl")
				local near, nd = "?", 1e9 for e in Combat.enemies do local d = (e.root.Position - who.Character.HumanoidRootPart.Position).Magnitude if d < nd then near, nd = (e.prime and "prime " or "") .. e.id, d end end
				local k = ("%s:%d %s"):format(tostring(f):match("[^%.]+$") or "?", l, near)
				local h = _G.hurts[k] or { 0, 0, 0 } h[1] += 1 h[2] += got h[3] = math.max(h[3], got) _G.hurts[k] = h
			end
			return got
		end
		local new = { Grist = 0, XP = 0, Kills = 0, FloorsCleared = 0, KingDefeated = false, Depth = 1, PickDepth = 1 }
		task.spawn(function()
			local was = "?"
			while true do
				local r = pl:GetAttribute("Run")
				if r ~= was then was = r
					if r then task.wait(3) f:Invoke("brief", true)
					else for k, v in new do p[k] = v end for _, k in { "Upgrades", "Clears", "Stats", "Files", "Ascent" } do p[k] = {} end for k, v in a or {} do p[k] = type(v) == "table" and table.clone(v) or v end Data.push(pl) Data.refreshBody(pl, true) end
				end
				task.wait(0.3)
			end
		end)
		return "ok"
	elseif cmd == "hurts" then
		local l = {} for k, h in _G.hurts or {} do table.insert(l, { h[2], ("%6d  %3d times, most %d  %s"):format(h[2], h[1], h[3], k) }) end
		table.sort(l, function(x, y) return x[1] > y[1] end)
		for i, v in l do l[i] = v[2] end
		return table.concat(l, "\n")
	elseif cmd == "feats" then -- which feats have been noticed since this was last asked
		local Q = require(S.Research)
		if not _G.Feats then
			local real = Q.count
			Q.count = function(who, stat, n) _G.Feats[stat] = (stat == "streak" and math.max(_G.Feats[stat] or 0, n)) or (_G.Feats[stat] or 0) + (n or 1) return real(who, stat, n) end
			Combat.onFeat = Q.count
		end
		local old = _G.Feats or {} _G.Feats = {}
		return game.HttpService:JSONEncode(old)
	elseif cmd == "furnish" then -- every floor that has something for a file, b times each: does it all find somewhere to stand, and how long does that take
		local R, Q, W = require(game.ReplicatedStorage.Shared.Research), require(S.Research), require(S.World)
		local ids, out, files, clears, worst, n = {}, {}, p.Files, p.Clears, 0, 0
		for id in require(game.ReplicatedStorage.Shared.Content).floors do table.insert(ids, id) end
		table.sort(ids)
		p.Files, p.Clears = {}, {}
		for _, id in ids do
			local homes, pages = R.at(id)
			local want = math.min(#homes, 1) + math.min(#homes, 2) + math.min(#pages, 2)
			if want == 0 or (a and a ~= id) then continue end
			for k = 1, b or 3 do
				local O = Vector3.new(20000, 0, 0)
				local run = { id = "furnish", players = { [pl] = true }, origin = O, fid = id, floorIdx = 2, obj = "slay", floor = W.buildFloor(id, O, Random.new(k)) }
				local t = os.clock() Q.furnish(run) worst = math.max(worst, os.clock() - t)
				local got = 0
				for _, m in run.floor.model:GetChildren() do if m.Name == "Echo" or m.Name:find("^Item_") or m.Name:find("^Page_") then got += 1 end end
				n += 1
				if got ~= want then table.insert(out, ("%s #%d: %d of %d"):format(id, k, got, want)) end
				Q.over(run) run.floor.model:Destroy() task.wait()
			end
		end
		p.Files, p.Clears = files, clears
		pl:SetAttribute("FileNote", nil)
		return ("%d floors, slowest %.1f ms, missing: %s"):format(n, worst * 1000, #out == 0 and "none" or table.concat(out, "; "))
	end
	if cmd == "hpf" then for e in Combat.enemies do if e.id == a then e.hum.Health = e.hum.MaxHealth * b end end return end
	if cmd == "state" then local o = {} for e in Combat.enemies do if e.def.boss then table.insert(o, ("%s hp%.2f busy=%s phase=%s stun%.1f at %.0f,%.0f"):format(e.id, e.hum.Health / e.hum.MaxHealth, tostring(e.busy), tostring(e.phase), math.max(0, e.stunUntil - os.clock()), e.root.Position.X, e.root.Position.Z)) end end return table.concat(o, "; ") end
	if cmd == "last" then for e in Combat.enemies do if e.id == a then e[b] = -1e3 end end return end
	if cmd == "def" then local C = require(game.ReplicatedStorage.Shared.Content) for k, v in b do C.enemies[a.id][a.of][k] = v end return "def" end
	if cmd == "scales" then local o = {} for e in Combat.enemies do if not e.dummy then table.insert(o, ("%s %.2f"):format(e.id, e.dmgScale)) end end return table.concat(o, ", ") end
	if cmd == "boonfx" then -- in a session: every boon that does something, measured against the same blow without it. Needs grantEverything first
		local out, bad = {}, 0
		local L = require(game.ReplicatedStorage.Shared.Boons)
		local SB = require(S.Boons)
		local root, hum = pl.Character.HumanoidRootPart, pl.Character.Humanoid
		local have = Data.boons(pl)
		local kept = table.clone(have)
		local mid = root.CFrame
		root.Anchored = true
		local made = {}
		local function set(...) for id in have do have[id] = nil end for _, id in { ... } do have[id] = 1 end local st = Combat.state(pl) st.bn, st.luck, st.iframe, st.aspect, st.swing, st.blocking, st.buffs, st.cds = nil, nil, 0, 0, nil, false, {}, {} hum.MaxHealth = 400 hum.Health = 400 return st end
		local function foe(dist, hp) local e = Enemies.spawn("imp", mid * CFrame.new(0, 1, -dist), pl:GetAttribute("Run"), { quiet = true }) e.floor = Vector3.new(20000, 0, 0) e.stunUntil = os.clock() + 1e5 e.hum.MaxHealth, e.hum.Health = 100000, 100000 * (hp or 1) e.root.Anchored = true table.insert(made, e) return e end
		local function clear() for _, e in made do e.alive = false Combat.enemies[e] = nil e.model:Destroy() end table.clear(made) end
		local function hit(e, amount) local h = e.hum.Health Combat.damageEnemy(e, amount or 100, pl, {}) local d = h - e.hum.Health e.hum.Health = h return d end
		local function plain(e, n) local least = 1e9 for _ = 1, n or 14 do least = math.min(least, hit(e)) end return least end -- crits are chance
		local function check(n, ok, d) if not ok then bad += 1 end table.insert(out, (ok and "ok   " or "FAIL ") .. n .. "  [" .. tostring(d) .. "]") end
		local function near(x, want) return math.abs(x - want) < 0.04 end
		for e in Combat.enemies do if e.runId == pl:GetAttribute("Run") then e.alive = false Combat.enemies[e] = nil e.model:Destroy() end end
		local mod = Data.mod
		Data.mod = function(q, k) local n = 0 for id, c in Data.boons(q) do n += (require(game.ReplicatedStorage.Shared.Progress).boons[id].mods[k] or 0) * c end return n end -- no upgrades, only what is being measured
		for _, x in pl.Character:GetChildren() do if x:IsA("ForceField") then x:Destroy() end end -- the shield of the first seconds
		local busy = true
		task.spawn(function() while busy do for e in Combat.enemies do if e.runId == pl:GetAttribute("Run") and not table.find(made, e) and e.hum.MaxHealth ~= 100000 then e.alive = false Combat.enemies[e] = nil e.model:Destroy() end end task.wait() end end) -- the floor keeps sending more
		local ok, err = pcall(function()
			local far = foe(60, 0.6)
			set() local base = plain(far)
			set("opener") local fresh = foe(62) check("opener", near(plain(fresh) / base, 1.35) and near(plain(far) / base, 1), plain(fresh) / base)
			set("closer") local low = foe(64, 0.2) check("closer", near(plain(low) / base, 1.3) and near(plain(far) / base, 1), plain(low) / base)
			set("duelist") local one = foe(6, 0.6) check("duelist: one close", near(plain(one) / base, 1.3), plain(one) / base)
			local two = foe(7, 0.6) check("duelist: two close", near(plain(one) / base, 1), plain(one) / base)
			set("crowd") check("crowd: two close", near(plain(one) / base, 1.14), plain(one) / base)
			local st = set("climb") for _ = 1, 40 do hit(far) end check("climb: at its top", near(plain(far) / base, 1.35), plain(far) / base)
			Combat.damagePlayer(pl, 10) check("climb: and over", plain(far, 3) / base < 1.06, st.bn.roll)
			st = set("afterword") Combat.casted(pl, st, root, 1, {}, "FFFFFF") st.swing = "light" local a1 = hit(far) task.wait(0.35) local a2 = plain(far) check("afterword: one swing", a1 / base > 1.75 and near(a2 / base, 1), a1 / base .. " " .. a2 / base)
			st = set("heavyhand") st.swing = "heavy" local h1 = plain(far) st.swing = "light" local h2 = plain(far) check("heavyhand", near(h1 / base, 1.8) and near(h2 / base, 0.75), h1 / base .. " " .. h2 / base)
			set("perfect") local n = 0 for _ = 1, 40 do if hit(far) >= base * 1.45 then n += 1 end end check("perfect: a quarter at least", n >= 10 and n < 24, n)
			set("as_light") local sure, not_ = 0, 0 while os.clock() % 4 > 0.05 do task.wait() end for _ = 1, 20 do if hit(far) >= base * 1.45 then sure += 1 end end task.wait(1.2) for _ = 1, 20 do if hit(far) >= base * 1.45 then not_ += 1 end end check("light: one second in four", sure == 20 and not_ < 12, sure .. " " .. not_)
			set("as_blood") hum.Health = 100 check("blood: at a quarter health", near(plain(far) / base, 1.3), plain(far) / base)
			st = set("as_hope") check("hope: vial empty", near(plain(far, 6) / base, 1), "") st.aspect = 60 st.ultLock = os.clock() + 2 check("hope: vial over half", near(plain(far) / base, 1.22), plain(far) / base)
			st = set("as_mind") st.iframe = os.clock() + 1 Combat.damagePlayer(pl, 10) check("mind: dodged one", near(plain(far) / base, 1.5), plain(far) / base)
			st = set("as_void") hit(far) st.bn.hurtT, st.bn.voidT = 0, os.clock() - 5 local v1 = hit(far) local v2 = plain(far) check("void: once", v1 / base > 2.4 and near(v2 / base, 1), v1 / base .. " " .. v2 / base)
			set("as_rage") for _ = 1, 7 do SB.beaten(pl, far) end check("rage: five at most", near(plain(far) / base, 1.45), plain(far) / base)
			st = set("moneytalks") local tally = Data.tally(pl) local g = tally.grist tally.grist = 1200 check("moneytalks: 1200 grist", near(plain(far) / base, 1.2), plain(far) / base) tally.grist = g
			st = set("kindle", "eye") have.eye = 20 st.cds[1] = os.clock() + 5 hit(far) check("kindle: half a second", math.abs(st.cds[1] - os.clock() - 4.5) < 0.1, st.cds[1] - os.clock())
			set("as_heart") local w0 = far.hum.Health for _ = 1, 100 do Combat.damageEnemy(far, 10, pl, {}) end local s0 = w0 - far.hum.Health task.wait(0.4) local s1 = w0 - far.hum.Health far.hum.Health = w0 check("heart: about a tenth on top", s1 / s0 > 1.03 and s1 / s0 < 1.2, s1 / s0)
			set("as_doom") w0 = far.hum.Health for _ = 1, 5 do Combat.damageEnemy(far, 100, pl, {}) end s0 = w0 - far.hum.Health task.wait(4.3) s1 = w0 - far.hum.Health far.hum.Health = w0 check("doom: a quarter on top", near(s1 / s0, 1.25), s1 / s0)
			set("nightshift") hum.Health = 100 hit(far, 100) check("nightshift: heals when low", hum.Health > 105, hum.Health) hum.Health = 300 hit(far) check("nightshift: not when well", hum.Health == 300, hum.Health)
			set("potluck") hum.Health = 100 SB.beaten(pl, far) check("potluck", hum.Health == 104, hum.Health)
			set("briar") w0 = one.hum.Health Combat.damagePlayer(pl, 10) check("briar", w0 - one.hum.Health >= 20, w0 - one.hum.Health) task.wait(0.35)
			st = set("immovable") st.blocking = true w0 = one.hum.Health Combat.damagePlayer(pl, 40) check("immovable: blocked 40", w0 - one.hum.Health >= 36, w0 - one.hum.Health) st.blocking = false
			st = set("lookback") st.blocking = true check("lookback: a block stops nothing", Combat.damagePlayer(pl, 40) == 40, "") st.blocking = false
			set("hourglass") check("hourglass: a fifth more", Combat.damagePlayer(pl, 50) == 60, "")
			st = set("twoplaces") w0 = one.hum.Health Combat.dodged(pl, st, root) task.wait(0.8) check("twoplaces", w0 - one.hum.Health >= 45, w0 - one.hum.Health)
			set("ember", "arc", "wildfire") have.arc = 5 one.burnUntil, two.burnUntil = nil, nil hit(one) check("wildfire: the other one burns", (two.burnUntil or 0) > os.clock(), "")
			set("volatile", "ember", "chain") task.wait(2.2) two.burnUntil = nil w0 = two.hum.Health local dead = foe(6) dead.hum.Health = 1 Combat.damageEnemy(dead, 50, pl, {}) check("chain: twice as hard, and alight", w0 - two.hum.Health >= 44 and (two.burnUntil or 0) > os.clock(), w0 - two.hum.Health)
			st = set("as_time") for s = 1, 4 do st.cds[1], st.cds[2] = os.clock() + 9, os.clock() + 9 Combat.casted(pl, st, root, 1, {}, "FFFFFF") end check("time: the other one is ready", st.cds[2] <= os.clock() + 0.01 and st.cds[1] > os.clock() + 8, st.cds[2] - os.clock())
			st = set("speeddial") n = 0 for _ = 1, 200 do st.cds[1] = os.clock() + 9 Combat.casted(pl, st, root, 1, {}, "FFFFFF") if st.cds[1] <= os.clock() then n += 1 end end check("speeddial: one in four", n > 30 and n < 72, n)
			st = set("as_breath") one.root.Anchored = false Combat.casted(pl, st, root, 1, {}, "FFFFFF") check("breath: off me and faster", one.root.AssemblyLinearVelocity.Magnitude > 35 and hum.WalkSpeed > 20, hum.WalkSpeed) one.root.Anchored = true
			local pulled = foe(20, 0.6) pulled.root.Anchored = false st = set("as_space") Combat.casted(pl, st, root, 1, {}, "FFFFFF") local v = pulled.root.AssemblyLinearVelocity check("space: towards me", v:Dot((root.Position - pulled.root.Position).Unit) > 25, v.Magnitude) pulled.root.Anchored = true
			st = set("as_life") hum.Health = 100 SB.tick(pl) task.wait(1) SB.tick(pl) check("life: a hundredth a second", hum.Health > 106 and hum.Health < 111, hum.Health) -- 1% a second is the body's own
			st = set("borrowed") hum.Health = 200 SB.tick(pl) task.wait(1) SB.tick(pl) local b1 = hum.Health hum.Health = 80 task.wait(0.6) SB.tick(pl) check("borrowed: bleeds, not to death", b1 < 197 and b1 > 188 and hum.Health >= 79.9, b1 .. " " .. hum.Health)
			st = set("quake", "aftershock") have.overflow = 1 st.aspect = 0 check("aftershock: half as strong again", mod ~= nil and Data.mod(pl, "quake") == 1.5, Data.mod(pl, "quake"))
			-- every character's own: the ability it names does the thing it says
			local char, wasId = pl.Character, pl.Character:GetAttribute("CharId")
			for id, o in L.OWN do
				char:SetAttribute("CharId", id)
				st = set("own_" .. id)
				hum.Health = 100 st.cds[o[1]] = os.clock() + 9
				w0 = one.hum.Health one.stunUntil = 0
				Combat.casted(pl, st, root, 3 - o[1], {}, "FFFFFF")
				local early = st.bn and (st.bn.furyT or st.bn.guardT) or st.luck or st.aspect > 0 or hum.Health ~= 100
				Combat.casted(pl, st, root, o[1], {}, "FFFFFF")
				if o[2] == "quick" then SB.beaten(pl, far) elseif o[2] == "burst" then task.wait(0.4) end
				local did = ({ crit = st.luck ~= nil, vial = st.aspect == 10, rush = hum.WalkSpeed > 22, guard = Combat.soften(pl, st) == 0.65, heal = hum.Health == 124, burst = w0 - one.hum.Health >= 30,
					fury = st.bn.furyT ~= nil, quick = math.abs(st.cds[o[1]] - os.clock() - 7.5) < 0.5, stun = one.stunUntil > os.clock() })[o[2]]
				if early or not did then check("own: " .. id .. " " .. o[2], false, tostring(early) .. " " .. tostring(did)) end
				one.stunUntil = os.clock() + 1e5
			end
			char:SetAttribute("CharId", wasId)
			check("every character's own one was tried", true, 36)
		end)
		Data.mod = mod
		busy = false
		clear() set() for id, c in kept do have[id] = c end
		root.Anchored = false
		Data.refreshBody(pl, true)
		return (ok and bad .. " failed" or "BROKE " .. tostring(err)) .. "\n" .. table.concat(out, "\n")
	end
	if cmd == "event" then -- a: an event of shared/Events, b: a twist. From the next floor on; none: leave it to chance again
		require(S.Events).force = (a or b) and { a, b } or nil
		return "next: " .. tostring(a) .. " " .. tostring(b)
	end
	if cmd == "lair" then -- a: a denizen. Straight into his chamber; b: and asks him for an audience. false: how the audience is going
		if not a then local o = {} for id, x in require(S.Audience).live do table.insert(o, id .. " said " .. x.said) end return table.concat(o, " ") end
		local at = require(game.ReplicatedStorage.Shared.Denizens).list[a].at
		pl:SetAttribute("Safe", at + Vector3.new(0, 4, -92)) pl:SetAttribute("Denizen", a) require(S.Place)(pl.Character, CFrame.lookAt(at + Vector3.new(0, 4, -92), at + Vector3.new(0, 4, 0)))
		if b then for _, q in workspace.World["Lair_" .. a]:GetDescendants() do if q:IsA("ProximityPrompt") and q.ActionText:find("audience") then require(S.Audience).ask(pl, a, q.Parent) end end end
		return "in"
	end
	if cmd == "boss" then -- a: any boss, on the floor I am on, entrance and all. b: its health from the start, as a share
		local run, r = Runs.get(pl), Combat.rootOf(pl)
		local o = run.origin
		local e = Enemies.spawn(a, CFrame.lookAt(o + Vector3.new(0, 6, -20), Vector3.new(r.Position.X, o.Y + 6, r.Position.Z)), run.id, { floor = o })
		if b then e.hum.Health = e.hum.MaxHealth * b end
		return "in comes " .. a
	end
	if cmd == "next" then Runs.devNext(pl) return "on" end
	if cmd == "ev" then local r = Runs.get(pl) local ev = r and r.ev or {} return ("%s/%s shown=%s hold=%s lives=%s gate=%s prog=%s/%s boons=%d"):format(tostring(r and r.event), tostring(r and r.twist), tostring(ev.shown), tostring(r and r.hold), tostring(r and r.lives), tostring(r and r.gateOpen), tostring(r and r.progress), tostring(r and r.target), Runs.waiting(pl)), ev end
	if cmd == "give" then Data.boons(pl)[a] = b or 1 Data.refreshBody(pl) return "has " .. a end -- a boon, now
	if cmd == "deal" then Runs.deal(pl, a) return "dealt" end -- a = three boon ids: the cards on the table
	if cmd == "log" then
		if not _G.HitLog then
			local real = Combat.damageEnemy
			Combat.damageEnemy = function(e, amount, by, o)
				local h = e.hum.Health
				real(e, amount, by, o)
				if h ~= e.hum.Health then table.insert(_G.HitLog, { os.clock(), e.id, amount, h - e.hum.Health, e.tag }) end
			end
		end
		local old = _G.HitLog or {}
		_G.HitLog = {}
		local t0, out, sum = old[1] and old[1][1] or 0, {}, 0
		for _, h in old do sum += h[3] table.insert(out, ("%.2f %s%s %g(%d)"):format(h[1] - t0, h[2], tostring(h[5] or ""), h[3], h[4])) end
		return ("base sum %.1f over %.2fs: "):format(sum, old[1] and old[#old][1] - t0 or 0) .. table.concat(out, ", ")
	elseif cmd == "at" then -- b = { x, z, hp, tag }, still and in front of the player
		local r = pl.Character.HumanoidRootPart
		local cf = CFrame.lookAlong(r.Position, r.CFrame.LookVector * Vector3.new(1, 0, 1)) * CFrame.new(b[1], 3, -b[2])
		local e = Enemies.spawn(a, CFrame.lookAt(cf.Position, r.Position), pl:GetAttribute("Run") or "x", { quiet = true })
		e.floor = Vector3.new(20000, 0, 0)
		e.stunUntil, e.tag = os.clock() + 1e5, b[4]
		if b[3] then e.hum.MaxHealth, e.hum.Health = b[3], b[3] end
		return "ok"
	elseif cmd == "wipe" then local n = 0 for e in Combat.enemies do if not e.dummy then e.alive = false Combat.enemies[e] = nil e.model:Destroy() n += 1 end end return "wiped " .. n
	elseif cmd == "imps" then p.Adventure.impQuest = a Data.push(pl) return "imps " .. tostring(a)
	elseif cmd == "depth" then p.Depth = a Data.push(pl) return "depth " .. a end
	if cmd == "trophies" then -- a = beaten, seen or none, for everyone but the ids in b
		local X = require(game.ReplicatedStorage.Shared.Exhibits)
		p.Discoveries = {}
		if a ~= "none" then for i, f in X.foes do p.Discoveries[f.id] = { seen = 1, beaten = (a == "beaten" or (a == "mixed" and i % 2 == 0)) and i or 0 } end end
		for i, d in X.docs do local on = a == "beaten" or nil if d.set == "Cards" then p.Crew.cards = p.Crew.cards or {} p.Crew.cards[d.id] = on else p[d.set][d.id] = on end end
		Data.push(pl) return "set " .. a
	elseif cmd == "killin" then for e in Combat.enemies do if e.id == a and (b == "run") == (e.runId == pl:GetAttribute("Run")) and (b ~= "dummy") == (not e.dummy) then e.hum.Health = 1 Combat.damageEnemy(e, 10, pl) return "hit " .. a .. " of " .. tostring(e.runId) end end return "none"
	elseif cmd == "exiles" then if a then p.Exiles = {} end return game.HttpService:JSONEncode(p.Exiles or {}) .. " grist=" .. p.Grist
	elseif cmd == "store" then
		local S = require(game.ServerStorage.FakeStore)
		if a == "save" then Data.save(pl) elseif a == "back" then Data.release(pl) local free = S.data["u" .. pl.UserId]._lock == nil Data.load(pl) Data.push(pl) return "let go " .. tostring(free) end
		local d = S.data["u" .. pl.UserId]
		return game:GetService("HttpService"):JSONEncode({ writes = S.writes, lock = d and d._lock, d = d })
	elseif cmd == "cards" then -- a: nil what I have, "wipe", or an id to be given; b with it takes it away
		local C = require(S.Cards)
		if a == "wipe" then p.Cards, p.Trinkets, p.Looks, p.CardPay = {}, {}, {}, {} Data.push(pl)
		elseif a == "wanted" then local r = Runs.get(pl) return r and table.concat(C.wanted(r), ",") or "no run"
		elseif a then if b then p.Cards[a] = nil Data.push(pl) else C.give(pl, a) end end
		local t = {} for id in p.Cards do table.insert(t, id) end table.sort(t)
		return game.HttpService:JSONEncode({ cards = t, worn = p.Trinkets, looks = p.Looks, pay = p.CardPay, boons = Data.boons(pl), grist = p.Grist })
	elseif cmd == "grist" then p.Grist = a Data.push(pl) return p.Grist
	elseif cmd == "disc" then return game.HttpService:JSONEncode(p.Discoveries)
	elseif cmd == "info" then return ("run=%s floor=%s kills=%d"):format(tostring(pl:GetAttribute("Run")), tostring(pl:GetAttribute("Floor")), p.Kills)
	elseif cmd == "enemies" then
		local t = {}
		for e in Combat.enemies do if not e.dummy then table.insert(t, ("%s hp=%d/%d alive=%s y=%.1f"):format(e.id, e.hum.Health, e.hum.MaxHealth, tostring(e.alive), e.root.Position.Y)) end end
		return table.concat(t, "; ")
	elseif cmd == "kill" then
		local new
		for e in Combat.enemies do if e.id == a and e.alive and not e.copyOf and (not new or e.born > new.born) then new = e end end
		if not new then return "none" end
		new.hum.Health = 1 new.mark = nil Combat.damageEnemy(new, 10, pl)
		return ("%s %s"):format(a, new.alive and "is still up" or "is down")
	elseif cmd == "force" then -- Dirk's route every time, and this invasion every time
		local C = require(game.ReplicatedStorage.Shared.Content)
		for k, r in C.routes do r.chance, r.anyone = k == (b or "dirk") and 1 or 0, k == (b or "dirk") and 1 or 0 end
		for _, i in C.invasions do i.chance = i.id == a and 1 or 0 if i.id == a then i.need = nil end end
		return "forced " .. a
	elseif cmd == "invade" then Runs.devInvade(pl, a) return "invaded"
	elseif cmd == "shoot" then for e in Combat.enemies do if e.id == a then local r = pl.Character.HumanoidRootPart local d = e.root.Position - r.Position Combat.projectile({ from = r.Position, dir = d.Unit, speed = 120, range = 90, radius = 1, color = Color3.new(0,1,1), dmg = b or 10, owner = pl }) return ("shot, hp %d guard=%s"):format(e.hum.Health, tostring(e.guardUntil and e.guardUntil > os.clock())) end end return "none"
	elseif cmd == "guardnow" then for e in Combat.enemies do if e.id == a then e.lastGuard = b or -1e9 return "ok" end end
	elseif cmd == "big" then for e in Combat.enemies do if e.id == a then local h = e.hum.Health Combat.damageEnemy(e, b or 28, pl) return ("%d -> %d leaves=%s"):format(h, e.hum.Health, tostring(e.leaves)) end end
	elseif cmd == "pinnow" then for e in Combat.enemies do if e.id == a then e.lastPin = -1e9 e.lastRiddle = -1e9 e.lastMend = -1e9 e.lastFires = -1e9 e.lastRush = -1e9 e.lastAhead = -1e9 e.lastPast = -1e9 e.lastZip = -1e9 e.lastRing = -1e9 e.lastOven = -1e9 e.lastGuard = -1e9 return ("stun=%.1f busy=%s"):format(e.stunUntil - os.clock(), tostring(e.busy)) end end
	elseif cmd == "where" then for e in Combat.enemies do if e.id == a then local p = e.root.Position return ("%.1f %.1f %.1f hp=%d stun=%.1f busy=%s imm=%s leaves=%s"):format(p.X, p.Y, p.Z, e.hum.Health, e.stunUntil - os.clock(), tostring(e.busy), tostring(e.dummyImmune), tostring(e.leaves)) end end return "gone"
	elseif cmd == "me" then local r = pl.Character.HumanoidRootPart return ("%.1f %.1f %.1f hp=%d iframe=%.1f"):format(r.Position.X, r.Position.Y, r.Position.Z, r.Parent.Humanoid.Health, Combat.state(pl).iframe - os.clock())
	elseif cmd == "clearunder" then
		for e in Combat.enemies do if not e.def.boss and not e.dummy then e.root.Anchored = true e.root.CFrame += Vector3.new(0, 300, 0) end end
	elseif cmd == "hurt" then local r, h = Combat.rootOf(pl) local before = h.Health Combat.damagePlayer(pl, a or 10) return ("%d -> %d"):format(before, h.Health)
	elseif cmd == "ungod" then Combat.state(pl).iframe = 0
	elseif cmd == "god" then Combat.state(pl).iframe = os.clock() + (a or 60)
	elseif cmd == "stun" then for e in Combat.enemies do if e.id == a then e.stunUntil = os.clock() + (b or 60) end end
	elseif cmd == "knock" then p.Crew.cards = { clubs = true, diamonds = true, hearts = true, spades = true } Story.knock(pl) return "knocked"
	elseif cmd == "felt" then p.Crew.job = "eightball" p.Crew.outcome = nil Story.takeBall(pl) return "table" elseif cmd == "fight" then Story.fight(pl) return "fight" elseif cmd == "hp" then for e in Combat.enemies do if e.id == a then e.hum.Health = e.hum.MaxHealth * b return "set" end end return "none" elseif cmd == "guardian" then local r = pl.Character.HumanoidRootPart Enemies.spawn("bro", CFrame.lookAt(r.Position + Vector3.new(0, 4, -18), r.Position + Vector3.new(0, 4, 0)), pl:GetAttribute("Run") or "x", { grist = require(game.ReplicatedStorage.Shared.Content).grist[1] }) return "bro" elseif cmd == "leaver" then -- a player object that has already left: what does load do with it?
		local gone = Instance.new("Folder") local before = Data.get(gone)
		local ok, r = pcall(Data.load, setmetatable({}, { __index = { Parent = nil, UserId = 1, Name = "Gone" } }))
		return tostring(ok) .. " " .. tostring(r)
	elseif cmd == "bond" then require(S.Bonds).dev(pl, a) return a -- a: a connection, a secret, or "all" (shared/Bonds)
	elseif cmd == "bonds" then -- what is known, in short
		local L = require(game.ReplicatedStorage.Shared.Bonds)
		local s = {} for k in p.Secrets do table.insert(s, k) end table.sort(s)
		return ("%d of %d known, %d secrets [%s], white %d, paid %s"):format(L.count(p), #L.order, L.solved(p), table.concat(s, " "), L.white(p), tostring(p.BondPay))
	elseif cmd == "social" then -- a: a stat to count (b times), "badges" to look for new ones, or nothing: what the week and the card say
		if a == "badges" then require(S.Social).told(pl) elseif a then Data.bump(pl, a, b or 1) Data.push(pl) end
		return game.HttpService:JSONEncode({ week = p.Week, holiday = p.Holiday or 0, face = p.Face, badges = p.Badges, total = require(S.Social).total() })
	elseif cmd == "receipts" then -- grist that is bought (server/Shop, Data.paid): each pack, twice over, in the middle of a test and with nobody there
		local K, Shop, out, g = require(game.ReplicatedStorage.Shared.Shop), require(S.Shop), {}, function() return Data.get(pl).Grist end
		local YES, NO = Enum.ProductPurchaseDecision.PurchaseGranted, Enum.ProductPurchaseDecision.NotProcessedYet
		local function check(n, ok, d) table.insert(out, (ok and "ok   " or "FAIL ") .. n .. "  [" .. tostring(d) .. "]") end
		local function buy(product, id, who) return Shop.receipt({ ProductId = product, PurchaseId = id, PlayerId = who or pl.UserId }) end
		local was, tag = {}, tostring(os.clock())
		for i, d in K.packs do was[i] = d.product d.product = 900 + i end
		local gifts = {} for i, d in K.gifts do gifts[i] = d.product d.product = 950 + i end
		local spent = function() return Data.get(pl).Spent or 0 end
		local s0, g0 = spent(), g()
		check("a donation gives no grist, and counts once", Shop.receipt({ ProductId = 952, PurchaseId = tag .. "g", PlayerId = pl.UserId, CurrencySpent = 50 }) == YES
			and Shop.receipt({ ProductId = 952, PurchaseId = tag .. "g", PlayerId = pl.UserId, CurrencySpent = 50 }) == YES and spent() == s0 + 50 and g() == g0, spent() - s0)
		Shop.receipt({ ProductId = 901, PurchaseId = tag .. "h", PlayerId = pl.UserId, CurrencySpent = 49 })
		check("grist that is bought counts too, at what was paid", spent() == s0 + 99, spent() - s0)
		local row for _, r in require(S.Social).board("spent") do if r.id == pl.UserId then row = r end end
		check("and the board has it at once", row ~= nil and row.value == spent(), row and row.value)
		for i, d in K.gifts do d.product = gifts[i] end
		for i, d in K.packs do
			local a = g()
			check(d.name .. " pays " .. d.grist, buy(900 + i, tag .. i) == YES and g() == a + d.grist, g() - a)
			check("the same receipt again pays nothing, and is granted", buy(900 + i, tag .. i) == YES and g() == a + d.grist, g() - a)
		end
		local a = g()
		Data.shield(pl, true) buy(901, tag .. "t") check("in the middle of a test it is there", g() == a + 1000, g() - a)
		Data.shield(pl, false) check("and kept after it", g() == a + 1000, g() - a)
		check("still once", buy(901, tag .. "t") == YES and g() == a + 1000, g() - a)
		check("an unknown product is not swallowed", buy(5, tag .. "u") == NO and g() == a + 1000)
		check("nor one for somebody who isn't here", buy(901, tag .. "v", 1) == NO)
		local get, n = Data.get(pl), 0
		for _ = 1, 3 do task.spawn(function() if buy(902, tag .. "w") == YES then n += 1 end end) end task.wait(0.5)
		check("three at the same moment pay once", n == 3 and g() == a + 4000, g() - a)
		check("the list of receipts stays short", #get.Paid <= 100, #get.Paid)
		local a2, s2, paid = g(), spent(), #get.Paid
		get._noSave = nil -- as in a Studio playtest of the Roblox place, where the saves are real
		local r1, r2 = buy(901, tag .. "x"), Shop.receipt({ ProductId = K.gifts[2].product, PurchaseId = tag .. "y", PlayerId = pl.UserId, CurrencySpent = 50 })
		get._noSave = true
		check("a test purchase beside real saves gives nothing and is left waiting", r1 == NO and r2 == NO and g() == a2 and spent() == s2 and #get.Paid == paid, g() - a2)
		check("and a purchase after it pays as ever", buy(901, tag .. "z") == YES and g() == a2 + 1000, g() - a2)
		for i, d in K.packs do d.product = was[i] end
		return table.concat(out, "\n")
	elseif cmd == "own" then require(S.Shop).give(pl, a, b == false) return game.HttpService:JSONEncode(p.Own) -- a: a pass of shared/Shop, b: false takes it away
	elseif cmd == "land" then require(S.Adventure).go(pl, a) return tostring(pl:GetAttribute("Floor")) -- a: lowas, lolar, lohac, lofaf
	elseif cmd == "adv" then return game.HttpService:JSONEncode(p.Adventure)
	elseif cmd == "drift" then -- a: landing 1 to 3 or "ghost". b: what it holds, or "go" to let it drift off
		require(S.Drift).dev(a, b)
		return a ~= "ghost" and tostring(require(S.Drift).berths[a].id) or "ghost"
	elseif cmd == "touch" then -- a: part of a prompt's action, b: of its object. Presses the nearest one there is, wherever it stands
		local best, far = nil, 1e9
		for _, q in workspace:GetDescendants() do
			if q:IsA("ProximityPrompt") and q.ActionText:find(a, 1, true) and (not b or q.ObjectText:find(b, 1, true)) then
				local d = (q.Parent.Position - pl.Character:GetPivot().Position).Magnitude
				if d < far then best, far = q, d end
			end
		end
		if not best then return "no such prompt" end
		pl.Character:PivotTo(CFrame.new(best.Parent.Position + Vector3.new(0, 2, 4))) task.wait(0.3)
		_G.touched = best
		return best:GetFullName() .. " " .. best.ActionText .. " / " .. best.ObjectText
	elseif cmd == "spawn" then
		local r = pl.Character.HumanoidRootPart
		local e = Enemies.spawn(a, CFrame.lookAt(r.Position + Vector3.new(b or 0, 4, -14), r.Position), pl:GetAttribute("Run") or "x", { quiet = true })
		e.stunUntil = os.clock() + 1e5 return "spawned"
	end
end