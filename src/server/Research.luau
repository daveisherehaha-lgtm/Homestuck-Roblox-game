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
local Data = require(script.Parent.Data)
local Combat = require(script.Parent.Combat)

local Research = {}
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
	if not c then c = { floor = {}, run = {}, times = {} } counts[pl] = c end
	return c
end
local floors = {} -- run -> what stands on its floor: { items = { id = true }, pages, echo = id, n }
local FEW = 10 -- a clean floor only counts if there was something to fight on it

local function feats(pl, p) -- what they are being measured on now: the followed file's trial, and whoever they are playing at their best
	local out = {}
	if p.Track and not R.has(p, p.Track, "trial") then table.insert(out, { id = p.Track, piece = "trial", feat = R.files[p.Track].trial }) end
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
	if p.Track and here then
		if here.items[p.Track] and not R.has(p, p.Track, "item") then table.insert(out, "SOMETHING OF " .. first(p.Track) .. "'S IS HERE") end
		if here.pages[p.Track] and not R.has(p, p.Track, "page") then table.insert(out, "A PAGE ABOUT " .. first(p.Track) .. " IS HERE") end
	end
	local c = counter(pl)
	for _, f in feats(pl, p) do
		if #out >= 2 then break end
		local feat = f.feat
		local text = feat.text:upper()
		if feat.kind ~= "clean" then text ..= string.format(" (%d/%d)", math.min(math.floor(c[feat.kind][feat.stat] or 0), feat.n), feat.n) end
		table.insert(out, text)
	end
	local s = #out > 0 and table.concat(out, "  ·  ") or nil
	if pl:GetAttribute("FileNote") ~= s then pl:SetAttribute("FileNote", s) end
end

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
function Research.check(pl) -- after something outside this file changed what is known (a floor counted as cleared)
	local p = Data.get(pl)
	if not p then return end
	for id in R.files do
		if R.percent(p, id) > ((p.Files[id] or {}).paid or 0) then milestones(pl, p, id) end
	end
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
	local p = Data.get(pl)
	if not p or not pl:GetAttribute("Run") or not floors[pl:GetAttribute("Run")] then return end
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

local skip = RaycastParams.new() -- the ground under someone: not them, not a foe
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
	skip.FilterDescendantsInstances = { pl.Character, Combat.enemyFolder }
	if not workspace:Raycast(root.Position, V(0, -(hum.HipHeight + root.Size.Y / 2 + 1.6), 0), skip) then Research.count(pl, "air", 1) end
	local c, t = counter(pl), os.clock()
	table.insert(c.times, t)
	while c.times[1] < t - 4 do table.remove(c.times, 1) end
	Research.count(pl, "streak", #c.times)
end

------------------------------------------------------------------ what stands on a floor
local function clearing(run, taken) -- somewhere to put something: on the ground, with nothing in the way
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
		if #workspace:GetPartBoundsInBox(CF(hit.Position + V(0, 5.2, 0)), V(7, 9, 7), overlap) > 0 then continue end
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
			c.floor, c.times = {}, {}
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
	if run.obj ~= "boss" and run.obj ~= "rest" then
		local homes, pages = R.at(run.fid)
		local taken = { run.origin }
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
	for pl in run.players do if pl.Parent then slip(pl) end end
end

function Research.cleared(run) -- the floor's gate is open: a clean floor, and a floor in somebody's shoes
	if run.obj == "rest" then return end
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

function Research.route(list, usual) -- a party's floors, if anybody in it follows a file
	local follow = {}
	for _, pl in list do
		local p = Data.get(pl)
		if p and p.Track and R.files[p.Track] and R.percent(p, p.Track) < 100 then table.insert(follow, p.Track) end
	end
	if #follow == 0 then return end
	return R.floors(follow[rng:NextInteger(1, #follow)], usual)
end

------------------------------------------------------------------ requests from their file (server/Main)
local quiet = setmetatable({}, { __mode = "k" }) -- player -> { id = os.clock() when they'll talk again }
local HUSH = 30
function Research.track(pl, id)
	local p = Data.get(pl)
	if id ~= false and not (type(id) == "string" and R.files[id]) then return false, "Unknown file." end
	if id and R.percent(p, id) >= 100 then return false, "That file is complete." end
	p.Track = id or nil
	Data.push(pl)
	slip(pl)
	return true, id and "Following. Your next session goes there." or "Not following anyone."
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
	if id ~= false and not (type(id) == "string" and R.files[id] and R.percent(p, id) >= 100) then return false, "Finish their file first." end
	p.Title = id or nil
	Data.push(pl)
	return true, id and R.files[id].title or "No title."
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
