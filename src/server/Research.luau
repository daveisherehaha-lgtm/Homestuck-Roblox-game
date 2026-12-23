--[[ Research on the server (shared/Research says what there is to find). It puts their things, echoes and pages on the floors, counts the feats,
hears the answers, and keeps profile.Files. Runs tells it when a floor is ready, cleared or left; Data, Combat and Runs report what players do
through Research.count. Clients are only shown things: an echo is a marker here, and client/Files draws the figure on it.
A found thing counts for whoever looks at it. An echo that settles counts for the whole party. ]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Keepsakes = require(Shared.Keepsakes)
local R = require(Shared.Research)
local F = require(Shared.FoeFiles)
local As = require(Shared.Ascents)
local Data = require(script.Parent.Data)
local Combat = require(script.Parent.Combat)

local Research = {}
Research.hook = {} -- server/Archive listens to the same things: furnish(run, here, taken), killed(run, e, pl, aloft), cleared(run), count(pl, stat, n), route(p, usual)
local listeners = {}
function Research.listen(name, f) -- the same things, for anybody else who wants to know (server/Ascents)
	listeners[name] = listeners[name] or {}
	table.insert(listeners[name], f)
end
local function tell(name, ...) -- the first answer counts, if an answer is wanted
	local f = Research.hook[name]
	local out = f and f(...)
	for _, l in listeners[name] or {} do out = l(...) or out end
	return out
end
Research.shared = R
Research.tell = tell -- for Runs (arm) and the tests
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local PAPER, CYAN = "EDEBF0", "40DDE2"
local rng = Random.new()

local function first(id) return Characters.list[id].name:match("^%S+"):upper() end
local function file(p, id) -- a profile's page for one character, made the first time something goes in it
	local f = p.Files[id] or {}
	p.Files[id] = f
	return f
end
local function say(pl, lines) Net.FX:FireClient(pl, "pester", { player = pl, lines = lines }) end
local function line(id, text, delay)
	local c = Characters.list[id]
	return { handle = c.handle, initials = c.initials, color = c.color, text = R.quirk(id, text), delay = delay }
end
local function note(text, delay) return { handle = "FILE", initials = "FILE", color = "2A6A6E", text = text, delay = delay } end

------------------------------------------------------------------ what there is left to do here, for the slip under the objective (client/Files)
local counts = setmetatable({}, { __mode = "k" }) -- player -> { floor = {}, run = {}, streak = {} }
local function counter(pl)
	local c = counts[pl]
	if not c then c = { floor = {}, run = {}, times = {}, hits = {} } counts[pl] = c end
	return c
end
local skip = RaycastParams.new() -- the ground under someone: not them, not a foe
local function aloft(pl, root, hum)
	skip.FilterDescendantsInstances = { pl.Character, Combat.enemyFolder }
	return not workspace:Raycast(root.Position, V(0, -(hum.HipHeight + root.Size.Y / 2 + 1.6), 0), skip)
end
local floors = {} -- run -> what stands on its floor: { items = { id = true }, pages, echo = id, n }
local FEW = 10 -- a clean floor only counts if there was something to fight on it

local function hunting(p) return F.of(p.Track) end -- the foe whose file they follow, if it is a foe's
local function feats(pl, p) -- what they are being measured on now: the followed file's trial, and whoever they are playing at their best
	local out = {}
	if R.files[p.Track or ""] and not R.has(p, p.Track, "trial") then table.insert(out, { id = p.Track, piece = "trial", feat = R.files[p.Track].trial }) end
	local as = pl.Character and pl.Character:GetAttribute("CharId")
	if as and R.files[as] and not R.has(p, as, "master") then table.insert(out, { id = as, piece = "master", feat = R.files[as].master }) end
	return out
end
local function slip(pl)
	local p = Data.get(pl)
	local run = pl:GetAttribute("Run")
	if not p or not run then pl:SetAttribute("FileNote", nil) return end
	local here = floors[run]
	local out = {}
	for _, id in { p.Track or false, here and here.echo or false } do
		if id and here and here.echo == id and not R.has(p, id, "echo") and #out == 0 then
			table.insert(out, string.format("%s'S ECHO IS HERE: FIGHT BESIDE IT (%d/%d)", first(id), here.n, R.ECHO_KILLS))
		end
	end
	if R.files[p.Track or ""] and here then
		if here.items[p.Track] and not R.has(p, p.Track, "item") then table.insert(out, "SOMETHING OF " .. first(p.Track) .. "'S IS HERE") end
		if here.pages[p.Track] and not R.has(p, p.Track, "page") then table.insert(out, "A PAGE ABOUT " .. first(p.Track) .. " IS HERE") end
	end
	local foe = hunting(p)
	for _, piece in foe and { "feat", "clean" } or {} do
		if not F.files[foe].story and not F.has(p, foe, piece) then table.insert(out, (F.name(foe) .. ": " .. F.need(foe, piece)):upper()) end
	end
	local c = counter(pl)
	for _, f in feats(pl, p) do
		if #out >= 2 then break end
		local feat = f.feat
		local text = feat.text:upper()
		if feat.kind ~= "clean" then text ..= string.format(" (%d/%d)", math.min(math.floor(c[feat.kind][feat.stat] or 0), feat.n), feat.n) end
		table.insert(out, text)
	end
	local more = #out < 2 and tell("slip", pl) -- server/Mastery
	if more then table.insert(out, 1, more) end
	local s = #out > 0 and table.concat(out, "  ·  ") or nil
	if pl:GetAttribute("FileNote") ~= s then pl:SetAttribute("FileNote", s) end
end

Research.slip = slip

------------------------------------------------------------------ finding things
local function milestones(pl, p, id) -- pays for how far the file has come; each step once
	local pct, f = R.percent(p, id), file(p, id)
	local paid = f.paid or 0
	local new = false
	for _, step in R.STEPS do
		if pct < step.at or paid >= step.at then continue end
		new = true
		f.paid = step.at
		Data.addGrist(pl, step.grist)
		if step.at == 100 then
			Data.toast(pl, first(id) .. "'S FILE IS COMPLETE · +" .. step.grist .. " GRIST", "E7C94B")
			Data.toast(pl, "TITLE: " .. R.files[id].title .. ". Wear it from their file.", "E7C94B")
			Net.FX:FireClient(pl, "fileDone", { id = id })
			if p.Track == id then p.Track = nil end
		else
			Data.toast(pl, string.format("%s'S FILE: %d%% REPAIRED · +%d GRIST", first(id), step.at, step.grist), "40DDE2")
			if step.at == 75 then task.delay(3, say, pl, { line(id, R.files[id].secret) }) end
		end
	end
	if new then task.spawn(Data.save, pl) end
	if not R.lock(p, id, "O") and not f.told and R.NEED[R.group(id)] and not p.Owned[id .. "_O"] then
		f.told = true
		Data.toast(pl, first(id) .. " CAN BE ALCHEMIZED NOW", "A6FF45")
	end
end
local function foePays(pl, p, id) -- the same for a foe's file: halfway, and all of it
	local pct, got, new = F.percent(p, id), p.Foes[id], false
	for _, step in F.STEPS do
		if pct < step.at or got and (got.paid or 0) >= step.at then continue end
		got = got or {}
		p.Foes[id], got.paid, new = got, step.at, true
		Data.addGrist(pl, step.grist)
		local name = F.name(id):upper()
		if step.at == 100 then
			Data.toast(pl, name .. ": FILE COMPLETE · +" .. step.grist .. " GRIST", "E7C94B")
			Data.toast(pl, "TITLE: " .. F.files[id].title .. ". Wear it from the file.", "E7C94B")
			Net.FX:FireClient(pl, "fileDone", { id = F.PREFIX .. id })
			if hunting(p) == id then p.Track = nil end
		else Data.toast(pl, name .. string.format(": FILE %d%% REPAIRED · +%d GRIST", step.at, step.grist), "40DDE2") end
	end
	if new then task.spawn(Data.save, pl) end
end
local NEAR = 90 -- how close you have to be to have been part of it
function Research.foe(list, e) -- somebody in the Trophy Hall went down, and the save already says so (Runs onKilled)
	local f = F.files[e.id]
	if not f or e.copyOf or e.dummy then return end
	for _, pl in list do
		local p = Data.get(pl)
		local root, hum = Combat.rootOf(pl)
		if not p or not root then continue end
		local dist = (root.Position - e.root.Position).Magnitude
		local new, sum = {}, 0
		local function done(piece)
			if F.has(p, e.id, piece) then return end
			p.Foes[e.id] = p.Foes[e.id] or {}
			p.Foes[e.id][piece] = true
			for _, d in F.pieces(e.id) do if d.id == piece then table.insert(new, d.name) sum += d.worth end end
		end
		if dist <= NEAR and not f.story then
			local lost = 0
			for _, h in counter(pl).hits do if h[1] >= e.born then lost += h[2] end end
			if lost <= F.lose(e.id) then done("clean") end
			local ok
			if f.as then ok = F.can(e.id, pl.Character:GetAttribute("CharId"))
			elseif f.stat == "fast" then ok = os.clock() - e.born <= f.n
			elseif pl ~= e.lastAttacker then ok = false
			elseif f.stat == "close" then ok = dist <= F.CLOSE
			elseif f.stat == "far" then ok = dist >= F.FAR
			elseif f.stat == "low" then ok = hum.Health < hum.MaxHealth / 3
			elseif f.stat == "air" then ok = aloft(pl, root, hum) end
			if ok then done("feat") end
		end
		if sum > 0 then Data.toast(pl, string.format("%s: %s · +%d%%", F.name(e.id):upper(), table.concat(new, " AND "), sum), "40DDE2") end
		local visit = F.visit(e.id)
		for _, id in visit and visit.with and { visit.enemy, visit.with } or { e.id } do foePays(pl, p, id) end
		if sum > 0 or visit then slip(pl) Data.push(pl) end
	end
end
function Research.check(pl) -- after something outside this file changed what is known (a floor counted as cleared)
	local p = Data.get(pl)
	if not p then return end
	for id in R.files do
		if R.percent(p, id) > ((p.Files[id] or {}).paid or 0) then milestones(pl, p, id) end
	end
	for _, id in F.order do foePays(pl, p, id) end
	Data.push(pl)
	slip(pl)
end
function Research.find(pl, id, piece) -- true the first time
	local p = Data.get(pl)
	if not p or R.has(p, id, piece) then return false end
	file(p, id)[piece] = true
	for _, d in R.pieces do
		if d.id == piece then Data.toast(pl, string.format("%s'S FILE · %s · +%d%%", first(id), d.name, d.worth), "40DDE2") end
	end
	milestones(pl, p, id)
	Data.push(pl)
	slip(pl)
	return true
end

------------------------------------------------------------------ feats
local function done(f, c) return f.kind ~= "clean" and (c[f.kind][f.stat] or 0) >= f.n end
function Research.count(pl, stat, n)
	if stat == "hurt" then table.insert(counter(pl).hits, { os.clock(), n }) end -- for a clean win over somebody in particular
	local p = Data.get(pl)
	if not p or not pl:GetAttribute("Run") or not floors[pl:GetAttribute("Run")] then return end
	tell("count", pl, stat, n)
	local c = counter(pl)
	if stat == "streak" then c.floor.streak, c.run.streak = math.max(c.floor.streak or 0, n), math.max(c.run.streak or 0, n)
	else c.floor[stat], c.run[stat] = (c.floor[stat] or 0) + (n or 1), (c.run[stat] or 0) + (n or 1) end
	local changed = false
	for _, f in feats(pl, p) do
		if f.feat.stat ~= stat then continue end
		changed = true
		if done(f.feat, c) then Research.find(pl, f.id, f.piece) end
	end
	if changed then slip(pl) end
end
Combat.onFeat = Research.count
Data.onBump = function(pl, stat, n)
	if stat == "crits" or stat == "ults" or stat == "primes" or stat == "boons" then Research.count(pl, stat, n) end
end

skip.FilterType = Enum.RaycastFilterType.Exclude
function Research.killed(run, e, pl) -- a foe went down; pl beat it, if anyone did
	local at = e.root.Position
	local here = floors[run.id]
	if here and here.echo and not here.settled and (at - here.at).Magnitude <= R.ECHO_NEAR then
		here.n += 1
		here.mark:SetAttribute("Near", here.n)
		if here.n >= R.ECHO_KILLS then
			here.settled = true
			here.mark:SetAttribute("Settled", true)
			local id = here.echo
			for o in run.players do
				if not o.Parent then continue end
				if Research.find(o, id, "echo") then say(o, { note("The echo comes into focus. For a moment it is just " .. Characters.list[id].name:match("^%S+") .. ", and they nod at you."), }) end
			end
			task.delay(6, function() if here.mark.Parent then here.mark:Destroy() end end)
		end
		for o in run.players do if o.Parent then slip(o) end end
	end
	local root, hum = nil, nil
	if pl then root, hum = Combat.rootOf(pl) end
	if not root then return end
	Research.count(pl, "kills", 1)
	if (at - root.Position).Magnitude >= 38 then Research.count(pl, "far", 1) end
	if hum.Health < hum.MaxHealth / 3 then Research.count(pl, "low", 1) end
	local up = aloft(pl, root, hum)
	if up then Research.count(pl, "air", 1) end
	tell("killed", run, e, pl, up)
	local c, t = counter(pl), os.clock()
	table.insert(c.times, t)
	while c.times[1] < t - 4 do table.remove(c.times, 1) end
	Research.count(pl, "streak", #c.times)
end

------------------------------------------------------------------ what stands on a floor
local function clearing(run, taken, wide) -- somewhere to put something: on the ground, with nothing in the way. wide: how much room it takes, 7 studs if not said
	local overlap = OverlapParams.new()
	overlap.FilterType, overlap.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { run.floor.model }
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { run.floor.model }
	for try = 1, 60 do
		local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(24, 82)
		local at = run.origin + V(math.cos(a) * r, 0, math.sin(a) * r)
		if (at - run.floor.spawn.Position).Magnitude < 28 then continue end
		local ok = true
		for _, o in taken do if (o - at).Magnitude < (try > 40 and 10 or 20) then ok = false break end end
		if not ok then continue end
		local hit = workspace:Raycast(at + V(0, 60, 0), V(0, -70, 0), params) -- from the sky, so never indoors or under a roof
		if not hit or math.abs(hit.Position.Y - run.origin.Y) > 1.2 or hit.Normal.Y < 0.95 then continue end
		if #workspace:GetPartBoundsInBox(CF(hit.Position + V(0, 5.2, 0)), V(wide or 7, 9, wide or 7), overlap) > 0 then continue end
		table.insert(taken, at)
		return hit.Position
	end
end
local function part(size, cf, color, mat, parent, alpha)
	local p = B.part({ Size = size, CFrame = cf, Color = B.hex(color), Material = mat, CanCollide = false, CanQuery = false, CastShadow = false, Transparency = alpha or 0, Parent = parent })
	p.CanTouch = false
	return p
end
local function stand(at, color, parent) -- a ring on the ground and a thread of light over it, so it can be seen from across a floor
	local ring = part(V(0.16, 4.4, 4.4), CF(at + V(0, 0.1, 0)) * A(0, 0, math.pi / 2), color, "Neon", parent, 0.35)
	ring.Shape = Enum.PartType.Cylinder
	local beam = part(V(34, 0.35, 0.35), CF(at + V(0, 17, 0)) * A(0, 0, math.pi / 2), color, "Neon", parent, 0.6)
	beam.Shape = Enum.PartType.Cylinder
end
local function prompt(p, action, object, dist, go)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText, pr.MaxActivationDistance, pr.RequiresLineOfSight, pr.HoldDuration = action, object, dist, false, 0.25
	pr.Parent = p
	pr.Triggered:Connect(go)
end
Research.put = { clearing = clearing, stand = stand, part = part, prompt = prompt }
local function item(id, at, parent)
	local c, f = Characters.list[id], R.files[id]
	local m = Instance.new("Model")
	m.Name = "Item_" .. id
	stand(at, c.color, m)
	Keepsakes.build(id, CF(at + V(0, 2.9, 0)) * A(0, rng:NextNumber(-0.6, 0.6), 0), m, 1.15)
	local grab = part(V(2, 2, 2), CF(at + V(0, 2.6, 0)), PAPER, "SmoothPlastic", m, 1)
	grab.Name = "Look"
	prompt(grab, "Look closer", "SOMETHING OF " .. first(id) .. "'S", 9, function(pl)
		local p = Data.get(pl)
		if not p then return end
		say(pl, { note(f.item[1] .. ". " .. f.item[2]) })
		if not Research.find(pl, id, "item") then Data.toast(pl, "ALREADY IN THEIR FILE", "40DDE2") end
	end)
	m.Parent = parent
end
function Research.page(id, at, parent) -- a loose page, standing in the air
	local c, f = Characters.list[id], R.files[id]
	local m = Instance.new("Model")
	m.Name = "Page_" .. id
	local cf = CF(at + V(0, 3, 0)) * A(0, rng:NextNumber(-0.5, 0.5), 0.08)
	stand(at, c.color, m)
	local sheet = part(V(1.9, 2.5, 0.08), cf, PAPER, "SmoothPlastic", m)
	sheet.Name = "Look"
	for i = 0, 5 do
		for s = -1, 1, 2 do part(V(i == 5 and 0.8 or 1.4, 0.08, 0.02), cf * CF(i == 5 and -0.3 or 0, 0.55 - i * 0.28, s * 0.05), "453E66", "SmoothPlastic", m) end
	end
	for s = -1, 1, 2 do part(V(1.4, 0.24, 0.02), cf * CF(0, 0.92, s * 0.05), c.color, "SmoothPlastic", m) end
	prompt(sheet, "Read", "A PAGE ABOUT " .. first(id), 9, function(pl)
		if not Data.get(pl) then return end
		if pl:GetAttribute("Run") then say(pl, { note(f.page) }) else Net.FX:FireClient(pl, "lore", { title = "ABOUT " .. first(id), text = f.page }) end -- a window would get in the way of a fight
		if not Research.find(pl, id, "page") then Data.toast(pl, "ALREADY IN THEIR FILE", "40DDE2") end
	end)
	m.Parent = parent
end
local function echo(run, here, id, at) -- a shape of them, still fighting. It stops when somebody has fought beside it for long enough.
	local mark = part(V(1, 1, 1), CF(at) * A(0, rng:NextNumber(0, 6), 0), CYAN, "Neon", run.floor.model, 1)
	mark.Name = "Echo"
	mark:SetAttribute("Id", id)
	mark:SetAttribute("Near", 0)
	stand(at, CYAN, mark)
	here.echo, here.at, here.mark = id, at, mark
	CollectionService:AddTag(mark, "FileEcho")
	task.spawn(function()
		while mark.Parent and not here.settled do
			task.wait(2.2)
			local best, d = nil, 26
			for _, e in Combat.enemiesNear(at, 26) do
				if e.runId ~= run.id or e.dummy then continue end
				local far = (e.root.Position - at).Magnitude
				if far < d then best, d = e, far end
			end
			if not best or not mark.Parent or here.settled then continue end
			local to = best.root.Position
			mark.CFrame = CFrame.lookAt(at, V(to.X, at.Y, to.Z))
			mark:SetAttribute("Strike", (mark:GetAttribute("Strike") or 0) + 1)
			task.delay(0.25, function()
				if not best.alive or not mark.Parent then return end
				Combat.fx("bolt", { from = at + V(0, 3.4, 0), to = best.root.Position, color = CYAN })
				Combat.damageEnemy(best, 16, nil, { proc = true })
			end)
		end
	end)
end

function Research.furnish(run) -- a floor is ready. Only what somebody here still needs is put out, a followed file's first.
	local here = { items = {}, pages = {}, n = 0 }
	floors[run.id] = here
	local list = {}
	for pl in run.players do
		local p = pl.Parent and Data.get(pl)
		if p then
			table.insert(list, p)
			local c = counter(pl)
			c.floor, c.times, c.hits = {}, {}, {}
			if run.floorIdx == 1 then c.run = {} end
		end
	end
	local function wanted(ids, piece, most) -- ids somebody lacks, the followed ones first and the rest in any order
		local out = {}
		for _, id in ids do
			local score = 0
			for _, p in list do if not R.has(p, id, piece) then score = math.max(score, p.Track == id and 2 or 1) end end
			if score > 0 then table.insert(out, { id = id, score = score + rng:NextNumber() * 0.9 }) end
		end
		table.sort(out, function(a, b) return a.score > b.score end)
		for i = #out, most + 1, -1 do out[i] = nil end
		return out
	end
	local taken = { run.origin }
	if run.obj ~= "boss" and run.obj ~= "rest" then
		local homes, pages = R.at(run.fid)
		for _, py in run.pylons or {} do table.insert(taken, py.pos) end
		for _, w in wanted(homes, "echo", 1) do
			local at = clearing(run, taken)
			if at then echo(run, here, w.id, at) end
		end
		for _, w in wanted(homes, "item", 2) do
			local at = clearing(run, taken)
			if at then item(w.id, at, run.floor.model) here.items[w.id] = true end
		end
		for _, w in wanted(pages, "page", 2) do
			local at = clearing(run, taken)
			if at then Research.page(w.id, at, run.floor.model) here.pages[w.id] = true end
		end
	end
	tell("furnish", run, here, taken)
	for pl in run.players do if pl.Parent then slip(pl) end end
end

function Research.cleared(run) -- the floor's gate is open: a clean floor, and a floor in somebody's shoes
	if run.obj == "rest" then return end
	tell("cleared", run, floors[run.id])
	local secs = os.clock() - run.floorStart
	for pl in run.players do
		local p = pl.Parent and Data.get(pl)
		if not p then continue end
		local c = counter(pl)
		local as = pl.Character and pl.Character:GetAttribute("CharId")
		if as and R.files[as] and not R.has(p, as, "play") then
			local f = file(p, as)
			f.play = (f.play or 0) + 1
			if f.play >= R.PLAY then
				Data.toast(pl, first(as) .. "'S FILE · IN THEIR SHOES · +10%", "40DDE2")
				milestones(pl, p, as)
			end
		end
		if run.kills >= FEW and run.obj ~= "boss" then
			for _, f in feats(pl, p) do
				if f.feat.kind == "clean" and (f.feat.stat == "secs" and secs or c.floor[f.feat.stat] or 0) <= f.feat.n then Research.find(pl, f.id, f.piece) end
			end
		end
		slip(pl)
	end
end
function Research.left(pl) -- out of a session
	counts[pl] = nil
	pl:SetAttribute("FileNote", nil)
end
function Research.over(run) floors[run.id] = nil end

local function wantsFoe(p) local foe = hunting(p) return foe and F.percent(p, foe) < 100 and foe or nil end
function Research.sentFor(list, id) -- somebody here follows this visitor's file (or his partner's), so he comes
	for _, pl in list do
		local p = Data.get(pl)
		local foe = p and wantsFoe(p)
		if foe and (foe == id or F.visit(foe) and F.visit(foe).id == id) then return true end
	end
	return false
end
function Research.route(list, usual) -- a party's floors, if anybody in it follows a file
	local follow = {}
	for _, pl in list do
		local p = Data.get(pl)
		if p and (R.files[p.Track or ""] and R.percent(p, p.Track) < 100 or wantsFoe(p)) then table.insert(follow, p.Track) end
		local way = p and tell("route", p, usual)
		if way then table.insert(follow, way) end
	end
	if #follow == 0 then return end
	local id = follow[rng:NextInteger(1, #follow)]
	if type(id) == "table" then return id end -- the archive knows the way
	if R.files[id] then return R.floors(id, usual) end
	local visit, routes = F.visit(F.of(id)), {}
	for name, route in Content.routes do
		for _, fid in route.floors do
			if visit and visit.floors[fid] or not visit and name == "dave" then table.insert(routes, route.floors) break end
		end
	end
	return table.clone(routes[rng:NextInteger(1, #routes)])
end

------------------------------------------------------------------ requests from their file (server/Main)
local quiet = setmetatable({}, { __mode = "k" }) -- player -> { id = os.clock() when they'll talk again }
local HUSH = 30
function Research.track(pl, id)
	local p = Data.get(pl)
	local foe = F.of(id)
	if id ~= false and not (type(id) == "string" and R.files[id] or foe and F.canFollow(foe)) then return false, "Unknown file." end
	if foe and F.visit(foe) and F.visit(foe).need and (p.Clears[F.visit(foe).need.clears] or 0) == 0 then return false, "Finish a session first." end
	if id and (foe and F.percent(p, foe) or R.percent(p, id)) >= 100 and (foe or not As.wanting(p, id)) then return false, "That file is complete." end
	p.Track = id or nil
	Data.push(pl)
	slip(pl)
	return true, foe and "Following. Expect a visit in your next session." or id and "Following. Your next session goes there." or "Not following anyone."
end
function Research.answer(pl, id, i)
	local p = Data.get(pl)
	if type(id) ~= "string" or not R.files[id] or type(i) ~= "number" then return false, "Unknown file." end
	if not R.has(p, id, "item") then return false, "Find something of theirs first." end
	if R.has(p, id, "talk") then return false, "You've had this conversation." end
	quiet[pl] = quiet[pl] or {}
	local wait = (quiet[pl][id] or 0) - os.clock()
	if wait > 0 then return false, string.format("They've gone quiet. Try again in %d seconds.", math.ceil(wait)) end
	local _, right = R.choices(id)
	if i ~= right then
		quiet[pl][id] = os.clock() + HUSH
		return false, "That wasn't it. They've gone quiet."
	end
	Research.find(pl, id, "talk")
	return true, R.quirk(id, R.files[id].good)
end
function Research.title(pl, id)
	local p = Data.get(pl)
	local foe = F.of(id)
	local ok = id == false or foe and F.percent(p, foe) >= 100 or type(id) == "string" and R.files[id] and R.percent(p, id) >= 100
	if not ok then return false, "Finish their file first." end
	p.Title = id or nil
	Data.push(pl)
	return true, foe and F.files[foe].title or id and R.files[id].title or "No title."
end

------------------------------------------------------------------ the pages in the Dream Bubbles, in a ring round the meeting place
function Research.dreams(parent)
	local _, pages = R.at(R.DREAMS)
	for i, id in pages do
		local a = (i - 0.5) / #pages * math.pi * 2
		Research.page(id, Content.DREAMS + V(math.cos(a) * 28, 0.1, math.sin(a) * 28), parent)
	end
end

if RunService:IsStudio() then -- shortcuts for testing (Main's "dev" command)
	function Research.dev(pl, a) -- { id, piece or "all" }
		local p = Data.get(pl)
		local foe = type(a) == "table" and F.of(a.id)
		if foe then
			local d = p.Discoveries
			local key = F.files[foe].from or foe
			if a.piece == "met" then d[key] = d[key] or { seen = 1, beaten = 0 }
			elseif a.piece == "beaten" then d[key] = { seen = 1, beaten = (d[key] and d[key].beaten or 0) + 1 }
			elseif a.piece == "all" then d[key] = { seen = 1, beaten = 50 } p.Foes[foe] = { clean = true, feat = true, paid = (p.Foes[foe] or {}).paid }
			else p.Foes[foe] = p.Foes[foe] or {} p.Foes[foe][a.piece] = true end
			Research.check(pl)
			return
		end
		if type(a) ~= "table" or not R.files[a.id] then return end
		for _, d in R.pieces do
			if a.piece ~= "all" and a.piece ~= d.id then continue end
			if d.id == "place" then p.Clears[R.files[a.id].home] = 1 elseif d.id == "play" then file(p, a.id).play = R.PLAY else file(p, a.id)[d.id] = true end
		end
		Research.check(pl)
	end
end
Players.PlayerRemoving:Connect(function(pl) counts[pl] = nil end)

return Research
