--[[ What each of the owners' actions does (shared/OwnerActions says what there is, server/Owner decides who may). do_[id](pl, ...) gets arguments that are
already checked: a player is a player who is here, a place is a real place. It returns ok, and what to tell the owner. ask[id](pl, ...) returns the
question to put first when an action would interrupt or lose something, or nil if there's nothing to ask.

TESTS happen to the owner alone. `tested` puts their shield up (server/Data.shield): they go on with a copy of their save, which END THE TEST throws
away. The things tested are the game's own: real sessions, real rewards, real trials. ]]

local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Companions = require(Shared.Companions)
local Cards = require(Shared.Cards)
local Stick = require(Shared.Stickers)
local MasteryK = require(Shared.Mastery)
local SocialK = require(Shared.Social)
local BondsK = require(Shared.Bonds)
local Bots = require(Shared.Bots)
local Skins = require(Shared.Skins)
local Owners = require(Shared.Owners)
local Events = require(Shared.Events)
local List = require(Shared.OwnerActions)
local Data = require(script.Parent.Data)
local Avatar = require(script.Parent.Avatar)
local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local Runs = require(script.Parent.Runs)
local Party = require(script.Parent.Party)
local Social = require(script.Parent.Social)
local Stickers = require(script.Parent.Stickers)
local Mastery = require(script.Parent.Mastery)
local Bonds = require(script.Parent.Bonds)
local Research = require(script.Parent.Research)
local Archive = require(script.Parent.Archive)
local Ascents = require(script.Parent.Ascents)
local Places = require(script.Parent.OwnerPlaces)

local Acts, ask = {}, {}
local kept = {} -- user id -> { until when (os.time), name }: who is being kept out of this server
local own = setmetatable({}, { __mode = "k" }) -- player -> true: their shield went up for a test session, and comes down with it
local V, CF = Vector3.new, CFrame.new
local PRACTICE = "admin" -- the run id of the practice enemies: nobody's, so they never look at anybody

local function name(o) return o.DisplayName end
local function body(pl) local r, h = Combat.rootOf(pl) return r, h end
local NOBODY = "You have no body just now. Try again in a moment."

------------------------------------------------------------------ the shield
local function tested(pl) if not Data.shielded(pl) then Data.shield(pl, true) pl:SetAttribute("Testing", true) end end
local function unshield(pl)
	own[pl] = nil
	if not Data.shield(pl, false) and not pl:GetAttribute("Testing") then return end
	pl:SetAttribute("Testing", nil)
	Combat.reset(pl)
	if pl.Character then Avatar.apply(pl) end
end
Acts.unshield = unshield
local function safe(pl) -- may they help themself here? In the lobby and in a test, but never where somebody else is playing for real
	if pl:GetAttribute("Match") then return false, "Not in a strife." end
	local run = Runs.get(pl)
	if run and not run.test then return false, "This is a real session. Start a test session for that." end
	if pl:GetAttribute("Visit") then return false, "You're only looking in. Go back to the lobby first." end
	if not body(pl) then return false, NOBODY end
	return true
end
local function clearPractice() -- the practice enemies, and nobody else's
	local n = 0
	for e in table.clone(Combat.enemies) do
		if e.runId ~= PRACTICE or e.pvp then continue end
		n += 1
		e.alive = false
		Combat.enemies[e] = nil
		e.model:Destroy()
	end
	return n
end
local function free(pl) -- ready for a test of its own: out of wherever they are, unless that is a fight with others in it
	local why = Places.why(pl)
	if why then return false, why end
	Places.lobby(pl)
	return true
end
local function session(pl, fid, test)
	local ok, why = free(pl)
	if not ok then return false, why end
	if not Data.shielded(pl) then tested(pl) own[pl] = true end
	Runs.startTest(pl, fid, test)
	return true
end
local function leaving(pl) -- the question for anything that would take them out of a real session
	local run = Runs.get(pl)
	if run and not run.test then return "You're in the middle of a session. This takes you out of it, and it doesn't wait for you." end
end

------------------------------------------------------------------ players
local function inSession(o) local run = Runs.get(o) return run and not run.test and string.format("%s is in a session (%s). This takes them out of it for good.", name(o), Places.at(o).text) end
Acts["goto"] = function(pl, o)
	if o == pl then return false, "You're already there." end
	local why = Places.why(pl)
	if why then return false, why end
	return Places.beside(pl, o)
end
ask["goto"] = leaving
function Acts.map(pl, o)
	local why = Places.why(pl)
	if why then return false, why end
	if o == pl and not Runs.get(pl) then return Places.enter(pl, Places.at(pl).id or "lobby") end
	if o == pl then Runs.placeAtSpawn(Runs.get(pl), pl) return true, "The start of this floor." end
	return Places.map(pl, o)
end
function ask.map(pl, o) return o ~= pl and leaving(pl) or nil end
local function to(o, target) -- somebody, beside somebody else
	local why = Places.why(o)
	if why then return false, why end
	local at = Places.at(target)
	if not Places.open(at) then return false, name(target) .. " is somewhere nobody can be brought (" .. at.text .. ")." end
	return Places.beside(o, target)
end
function Acts.bring(pl, o)
	if o == pl then return false, "You're already here." end
	local ok, why = to(o, pl)
	if not ok then return false, why end
	Data.toast(o, "AN OWNER CALLED YOU OVER", "A6FF45")
	return true, name(o) .. " is beside you."
end
function ask.bring(_, o) return inSession(o) end
function Acts.send(_, o, target)
	if o == target then return false, "That's the same person twice." end
	local ok, why = to(o, target)
	if not ok then return false, why end
	Data.toast(o, "AN OWNER SENT YOU TO " .. name(target):upper(), "A6FF45")
	return true, name(o) .. " is beside " .. name(target) .. "."
end
function ask.send(_, o) return inSession(o) end
function Acts.lobby(pl, o)
	o = o or pl
	local why = Places.why(o)
	if why then return false, why end
	Places.lobby(o)
	if o ~= pl then Data.toast(o, "AN OWNER BROUGHT YOU BACK TO THE LOBBY", "A6FF45") end
	return true, o == pl and "You're in the lobby." or name(o) .. " is in the lobby."
end
function ask.lobby(pl, o) if o and o ~= pl then return inSession(o) end return leaving(pl) end
function Acts.spectate(pl, o)
	if o == pl then return false, "That's you." end
	return Places.watch(pl, o)
end
function Acts.unspectate(pl) Places.unwatch(pl) return true, "Your own camera again." end
function Acts.heal(pl, o)
	o = o or pl
	if o:GetAttribute("Match") then return false, "Not in a strife: both sides fight on the same health." end
	local _, hum = body(o)
	if hum then
		hum.Health = hum.MaxHealth
		return true, name(o) .. " is at full health."
	end
	if not Data.get(o) then return false, name(o) .. " is still loading." end
	o:LoadCharacterAsync() -- Main puts them back where they were
	return true, name(o) .. " is back on their feet."
end
function Acts.unstick(pl, o)
	o = o or pl
	if o:GetAttribute("Match") then return false, "Not in a strife: a new body would leave the old one's place in it empty." end
	if not Data.get(o) then return false, name(o) .. " is still loading." end
	o:SetAttribute("Transforming", nil)
	Combat.reset(o)
	o:LoadCharacterAsync() -- without dying, so it costs nothing
	return true, name(o) .. " has a new body."
end
local function filtered(pl, text) -- Roblox's own filter, which everything one player writes for another has to go through
	local ok, res = pcall(function() return TextService:FilterStringAsync(text, pl.UserId, Enum.TextFilterContext.PublicChat):GetNonChatStringForBroadcastAsync() end)
	if ok then return res end
	return RunService:IsStudio() and text or nil
end
local UNFILTERED = "Roblox's text filter didn't answer, so nothing was sent. Try again in a moment."
function Acts.notify(pl, o, text)
	local say = filtered(pl, text)
	if not say then return false, UNFILTERED end
	Net.FX:FireClient(o, "ownernote", { from = name(pl), text = say })
	return true, "Sent to " .. name(o) .. ": " .. say
end
function Acts.stays(pl, o) return Owners.IDS[o.UserId] ~= nil or o == pl end
local function off(pl, o, how, reason)
	if Acts.stays(pl, o) then return false, "Owners can't be kicked." end
	local say = reason and filtered(pl, reason)
	if reason and not say then return false, UNFILTERED end
	local who = name(o)
	o:Kick(how .. (say and "\n" .. say or "") .. "\nYour progress is saved.") -- PlayerRemoving writes it (server/Main)
	return true, who
end
function Acts.kick(pl, o, reason)
	local ok, m = off(pl, o, "An owner took you off this server.", reason)
	return ok, ok and m .. " has been kicked." or m
end
function ask.kick(pl, o) return not Acts.stays(pl, o) and "Kick " .. name(o) .. " (@" .. o.Name .. ") off this server?" .. (Runs.get(o) and " They are in a session." or "") end
function Acts.keepout(pl, o, minutes, reason)
	local id, who = o.UserId, name(o)
	local ok, m = off(pl, o, "You can't be on this server for the next " .. minutes .. " minutes.", reason)
	if not ok then return false, m end
	kept[id] = { untilT = os.time() + minutes * 60, name = who }
	return true, who .. " is kept out for " .. minutes .. " minutes."
end
function ask.keepout(pl, o, minutes) return not Acts.stays(pl, o) and "Kick " .. name(o) .. " (@" .. o.Name .. ") and keep them off this server for " .. minutes .. " minutes?" end
function Acts.letin(_, id)
	local k = kept[id]
	if not k then return false, "They aren't being kept out." end
	kept[id] = nil
	return true, k.name .. " may come back."
end
function Acts.kept() -- for the dashboard, and without anybody whose time is up
	local out = {}
	for id, k in kept do if k.untilT <= os.time() then kept[id] = nil else table.insert(out, { id = id, name = k.name, left = k.untilT - os.time() }) end end
	return out
end
function Acts.arrive(pl) -- true if they were turned away again
	local k = kept[pl.UserId]
	if not k or k.untilT <= os.time() then return false end
	pl:Kick("You can't be on this server for another " .. math.ceil((k.untilT - os.time()) / 60) .. " minutes.")
	return true
end

------------------------------------------------------------------ places
function Acts.visit(pl, id)
	local p = List.place[id]
	if p.kind == "floor" then
		local ok, why = session(pl, p.key, { look = true })
		return ok, ok and Content.floors[p.key].name .. ". Nobody is here but you." or why
	end
	local why = Places.why(pl)
	if why then return false, why end
	return Places.enter(pl, id)
end
ask.visit = leaving

------------------------------------------------------------------ the server
local function banner(d) Net.FX:FireAllClients("ownerbanner", d) end
function Acts.announce(pl, text)
	local say = filtered(pl, text)
	if not say then return false, UNFILTERED end
	banner({ kind = "news", text = say, from = name(pl) })
	return true, "Everybody has seen: " .. say
end
function ask.announce(_, text) return string.format("Show this to all %d on this server?\n%s", #Players:GetPlayers(), text) end
function Acts.maintenance(_, minutes)
	banner({ kind = "update", text = string.format("THIS SERVER CLOSES FOR AN UPDATE IN %d MINUTE%s. FINISH WHAT YOU'RE DOING: YOUR PROGRESS IS SAVED.", minutes, minutes == 1 and "" or "S") })
	return true, "Everybody has been told: " .. minutes .. " minutes."
end
function ask.maintenance(_, minutes) return string.format("Tell all %d on this server that it closes for an update in %d minute%s?", #Players:GetPlayers(), minutes, minutes == 1 and "" or "s") end
function Acts.saveall()
	local n, not_ = 0, 0
	for _, o in Players:GetPlayers() do
		local p = Data.real(o)
		if p and not p._noSave then n += 1 task.spawn(Data.save, o) elseif p then not_ += 1 end
	end
	if n == 0 then return false, "Nobody's progress can be saved on this server" .. (RunService:IsStudio() and ": Studio has no saves here." or ".") end
	return true, "Saving " .. n .. (n == 1 and " player" or " players") .. (not_ > 0 and "; " .. not_ .. " can't be saved on this server" or "") .. "."
end
function Acts.gather()
	local fighting, moved = 0, 0
	for _, run in table.clone(Runs.each()) do Runs.finish(run) end
	for _, o in Players:GetPlayers() do
		if o:GetAttribute("Match") then fighting += 1 continue end
		if Places.why(o) then continue end
		Places.lobby(o)
		moved += 1
		Data.toast(o, "AN OWNER CALLED EVERYBODY BACK TO THE LOBBY", "A6FF45")
	end
	return true, moved .. (moved == 1 and " player is" or " players are") .. " in the lobby" .. (fighting > 0 and ", and " .. fighting .. " are finishing a strife." or ".")
end
function ask.gather()
	local runs, n = 0, 0
	for _, run in Runs.each() do runs += 1 for _ in run.players do n += 1 end end
	return "Bring everybody back to the lobby?" .. (runs > 0 and string.format(" It ends %d session%s with %d player%s in, for good.", runs, runs == 1 and "" or "s", n, n == 1 and "" or "s") or "")
end
local function runOf(id) return Runs.each()[id] end
function Acts.endsession(_, id)
	local run = runOf(id)
	if not run then return false, "That session is already over." end
	for o in run.players do if o.Parent and not run.test then Data.toast(o, "AN OWNER ENDED THE SESSION", "A6FF45") end end
	Runs.finish(run)
	return true, "The session is over."
end
function ask.endsession(_, id)
	local run = runOf(id)
	if not run or run.test then return nil end
	local who = {}
	for o in run.players do table.insert(who, name(o)) end
	return "End the session of " .. table.concat(who, ", ") .. "? They go back to the lobby, and it can't be picked up again."
end
function Acts.quiet() return true, Party.quiet() and "Nobody will drop in on a session here." or "Anybody might drop in on a session again." end

------------------------------------------------------------------ tests: things that happen in a session
local function mine(pl) local run = Runs.get(pl) return run and run.test and run or nil end
local NONE = "You need a test session for that. Start one with TEST A FLOOR or BOSS FIGHT."
function Acts.floor(pl, fid, event, twist)
	local only = event and Events.list[event].floors
	if only and not only[fid] then
		local some = {}
		for f in only do table.insert(some, Content.floors[f].name) end
		table.sort(some)
		return false, Events.list[event].name .. " never happens there. Try " .. some[1] .. "."
	end
	local ok, why = session(pl, fid, { event = event, twist = twist })
	return ok, ok and "A test session on " .. Content.floors[fid].name .. "." or why
end
ask.floor = leaving
function Acts.encounter(pl, id)
	local inv
	for _, x in Content.invasions do if x.id == id then inv = x end end
	local run, wait = mine(pl), 0
	if not run or run.obj == "boss" or run.obj == "look" or run.gateOpen then
		local floors = {}
		for fid in inv.floors do table.insert(floors, fid) end
		table.sort(floors)
		local ok, why = session(pl, floors[math.random(#floors)], {})
		if not ok then return false, why end
		wait = 7 -- once the arrival is over
	end
	run = mine(pl)
	task.delay(wait, function() if Runs.get(pl) == run then Runs.devInvade(pl, id) end end)
	return true, (inv.both or Content.enemies[inv.enemy].name) .. (wait > 0 and " will be here in a moment." or " is here.")
end
ask.encounter = leaving
function Acts.boss(pl, id)
	local fid -- where PvBots meets them, or the first of the floors they visit, or the Battlefield
	for _, b in Bots.bosses do if b.id == id then fid = b.fid end end
	for _, inv in fid and {} or Content.invasions do
		if inv.enemy == id or inv.with == id then for f in inv.floors do if not fid or f < fid then fid = f end end end
	end
	fid = fid or "battlefield"
	local ok, why = session(pl, fid, { boss = id })
	return ok, ok and Content.enemies[id].name .. " is waiting." or why
end
ask.boss = leaving
function Acts.nextfloor(pl)
	local run = mine(pl)
	if not run then return false, NONE end
	if run.floorIdx >= #run.floors then return false, "This is its last floor." end
	return Runs.devNext(pl) == true, "On to " .. Content.floors[run.floors[run.floorIdx + 1] or run.fid].name .. "."
end
function Acts.weaken(pl)
	local run = mine(pl)
	if not run then return false, NONE end
	if not run.boss or not run.boss.alive then return false, "There's no boss here yet." end
	Runs.devSkip(pl)
	return true, run.boss.def.name .. " is nearly beaten."
end
function Acts.season(pl, id)
	tested(pl)
	local p = Data.get(pl)
	p._season = id
	p.Holiday = nil
	Data.bump(pl, "kills", 0) -- the holiday's page is made when something is counted (server/Social)
	Data.push(pl)
	return true, Skins.seasons[id].name .. " it is, for you: see TROLLIAN and the wardrobe."
end

------------------------------------------------------------------ tests: rewards, earned on the copy
local PRIZE = {}
function PRIZE.rung(pl, p)
	local at = Content.rung(p.XP)
	p.XP = Content.rungXP(at + 1) - 1
	Data.addXP(pl, 5)
	return Content.rung(p.XP) > at, "Rung " .. Content.rung(p.XP) .. "."
end
function PRIZE.companion(pl, p)
	local id = Companions.order[math.random(#Companions.order)]
	for i = 1, #Companions.order do -- one whose unlocking comes with a rung: that can be given
		if Companions.list[Companions.order[i]].unlock.type == "king" or Companions.list[Companions.order[i]].unlock.type == "runs" then id = Companions.order[i] break end
	end
	p.Comps[id] = nil
	local u = Companions.list[id].unlock
	if u.type == "runs" then p.FloorsCleared = math.max(p.FloorsCleared, u.count) elseif u.type == "king" then p.KingDefeated = true end
	Data.checkUnlocks(pl)
	Data.push(pl)
	return p.Comps[id] == true, Companions.list[id].name .. "."
end
function PRIZE.badge(pl, p)
	p.Badges = p.Badges or {}
	for _, b in SocialK.badges do if not SocialK.wears(p, b.id) then
		Net.FX:FireClient(pl, "badge", { id = b.id })
		return true, b.name .. ". Shown, not worn: it is counted from what you have done."
	end end
	local b = SocialK.badges[1]
	p.Badges[b.id] = nil
	Social.told(pl)
	return true, b.name .. "."
end
function PRIZE.file(pl, p)
	p.Files[p.Selected] = nil
	Research.dev(pl, { id = p.Selected, piece = "all" })
	Data.push(pl)
	return true, Characters.list[p.Selected].name .. "'s file is whole."
end
function PRIZE.bond(pl, p)
	local id = BondsK.order[math.random(#BondsK.order)]
	p.Bonds[id] = nil
	return Bonds.find(pl, id), "One of the 48."
end
local function level(pl, p, to_)
	local id = pl.Character and pl.Character:GetAttribute("CharId")
	if not id then return false, NOBODY end
	local m = p.Mastery[id] or { xp = 0, c = {}, paid = 0 }
	p.Mastery[id] = m
	if to_ == MasteryK.MAX then for n in MasteryK.list[id].five do m.c[tostring(n)] = MasteryK.need(id, n) end end
	m.xp, m.paid = MasteryK.AT[to_] - 1, to_ - 1
	Mastery.award(pl, 5)
	return MasteryK.level(p, id) >= to_, Characters.list[id].name .. ", mastery level " .. to_ .. "."
end
function PRIZE.mastery(pl, p)
	local at = MasteryK.level(p, pl.Character and pl.Character:GetAttribute("CharId") or p.Selected)
	return level(pl, p, at >= MasteryK.MAX - 1 and 5 or at + 1)
end
function PRIZE.mastered(pl, p) return level(pl, p, MasteryK.MAX) end
function PRIZE.sticker(pl, p)
	if #Stick.LIST == 0 then return false, "There are no stickers yet. They arrive with the artists' pictures (STICKERS.md)." end
	local d = Stick.LIST[math.random(#Stick.LIST)]
	p.Stickers[d.id] = nil
	if not Stickers.give(pl, d.id) then return false, "It wouldn't stick." end
	p.Quick = { d.id }
	task.delay(3, Stickers.use, pl, d.id)
	return true, d.name .. ". It pops up in a moment."
end
function PRIZE.cal(pl)
	Combat.state(pl).iframe = os.clock() + 11 -- as in server/Runs: the scene covers the screen
	Net.FX:FireClient(pl, "calReveal", {})
	return true, "He is looking at you."
end
function Acts.reward(pl, which)
	local ok, why = safe(pl)
	if not ok then return false, why end
	tested(pl)
	return PRIZE[which](pl, Data.get(pl))
end

------------------------------------------------------------------ tests: yourself
function Acts.shield(pl)
	if Data.shielded(pl) then own[pl] = nil return false, "It's already up. END THE TEST takes it down." end
	if Runs.get(pl) or pl:GetAttribute("Match") then return false, "Not in the middle of something that counts." end
	tested(pl)
	return true, "Nothing you do from now on is saved."
end
function Acts.endtest(pl)
	local run = mine(pl)
	if run then Runs.finish(run) end
	local n = clearPractice()
	local _, hum = body(pl)
	if pl:GetAttribute("OwnerSpeed") then pl:SetAttribute("OwnerSpeed", nil) if hum then hum.WalkSpeed = Data.speed(pl) end end
	local was = Data.shielded(pl)
	if was and not pl:GetAttribute("Match") and not Places.why(pl) and Places.at(pl).kind ~= "lobby" then Places.lobby(pl) end
	unshield(pl)
	if not was and not run and n == 0 then return true, "There was nothing left of any test." end
	return true, "The test is over" .. (was and ", and you have your own save back." or ".")
end
local function be(pl, id, form, quick) -- as the select request does (server/Main), whether or not it is owned
	local p = Data.get(pl)
	p.Owned[id .. "_" .. form] = true
	p.Selected, p.Form = id, form
	Combat.reset(pl)
	task.spawn(Avatar.transform, pl, quick)
	Data.push(pl)
end
function Acts.play(pl, id, form)
	form = form or "O"
	local c = Characters.list[id]
	if form == "GT" and not c.forms.GT then return false, c.name .. " never reached God Tier in canon." end
	if Runs.get(pl) then return false, "Not in a session. Pick them first, then start." end
	local ok, why = safe(pl)
	if not ok then return false, why end
	if pl:GetAttribute("Transforming") then return false, "Still transforming." end
	if not Data.get(pl).Owned[id .. "_" .. form] then tested(pl) end
	be(pl, id, form, true)
	return true, c.name .. (form == "GT" and ", God Tier" or "") .. (Data.shielded(pl) and ", for the length of the test." or ".")
end
function Acts.ascend(pl, id)
	if Runs.get(pl) then return false, "Not in a session." end
	local ok, why = safe(pl)
	if not ok then return false, why end
	if pl:GetAttribute("Transforming") then return false, "Still transforming." end
	tested(pl)
	be(pl, id, "GT", false)
	task.delay(Characters.TRANSFORM.GT.total + 0.3, function() if pl.Parent then Net.FX:FireClient(pl, "ascended", { id = id }) end end) -- what winning the trial shows (server/Ascents)
	return true, Characters.list[id].name .. " rises."
end
function Acts.trial(pl, id)
	local ok, why = free(pl)
	if not ok then return false, why end
	tested(pl)
	local p = Data.get(pl)
	Ascents.dev(pl, { id = id, piece = "all" })
	p.Owned[id .. "_GT"] = nil
	p.Selected, p.Form = id, "O"
	Avatar.apply(pl)
	ok, why = Ascents.start(pl)
	return ok, why or "Their trial. The way out is behind you, or END THE TEST."
end
ask.trial = leaving
function Acts.page(pl, id)
	local ok, why = free(pl)
	if not ok then return false, why end
	tested(pl)
	Archive.dev(pl, { id = id, piece = "all" })
	ok, why = Places.enter(pl, "archive")
	if not ok then return false, why end
	Archive.step(pl, id)
	return Places.at(pl).kind == "page", "Their page. It starts when you say so."
end
ask.page = leaving

local function aspect(pl) Combat.devFill(pl) end
function Acts.ability(pl, slot)
	local ok, why = safe(pl)
	if not ok then return false, why end
	local char = pl.Character
	local root = body(pl)
	local f = Characters.form(char:GetAttribute("CharId"), char:GetAttribute("Form"))
	for i, x in f and slot == "ult" and f.abilities or {} do if x.ult then slot = i end end
	local a = f and f.abilities[slot]
	local name1 = Characters.list[char:GetAttribute("CharId")].name
	if slot == "ult" then return false, name1 .. " has no ultimate in this form. PLAY AS their God Tier first." end
	if not a then return false, name1 .. " has nothing there in this form." end
	local st = Combat.state(pl)
	aspect(pl)
	st.cds = {}
	Combat.cast(pl, st, char, root, root.CFrame.LookVector, slot)
	return true, a.name .. "."
end
function Acts.aspect(pl)
	local ok, why = safe(pl)
	if ok then aspect(pl) end
	return ok, why or "Full."
end
function Acts.speed(pl)
	local ok, why = safe(pl)
	if not ok then return false, why end
	local on = not pl:GetAttribute("OwnerSpeed") or nil
	pl:SetAttribute("OwnerSpeed", on)
	select(2, body(pl)).WalkSpeed = on and 60 or Data.speed(pl)
	return true, on and "Running at 60." or "Back to your own speed."
end
function Acts.imps(pl)
	local ok, why = safe(pl)
	if not ok then return false, why end
	clearPractice()
	local root = body(pl)
	for i = 1, 8 do Enemies.spawn("imp", root.CFrame * CF((i - 4.5) * 4, 0, -18), PRACTICE, { dummy = true, hpScale = 5, grist = Content.grist[2] }) end
	return true, "Eight imps. They won't hit back."
end
function Acts.clearfoes() local n = clearPractice() return true, n == 0 and "There weren't any." or n .. " gone." end
function Acts.pose(pl)
	local root, hum = body(pl)
	if not root then return false, NOBODY end
	local animator = hum:FindFirstChildOfClass("Animator")
	for _, t in animator:GetPlayingAnimationTracks() do if t.Name == "OwnerVictory" then t:Stop(0.1) end end
	local a = Instance.new("Animation")
	a.AnimationId = "rbxassetid://107379796892986"
	local track = animator:LoadAnimation(a)
	track.Name, track.Priority, track.Looped = "OwnerVictory", Enum.AnimationPriority.Action, false
	track:Play(0.1)
	return true, "Comic victory."
end
function Acts.ending(pl, how)
	local ok, why = safe(pl)
	if not ok then return false, why end
	local win = how == "win"
	Net.FX:FireClient(pl, "results", { win = win, boss = Content.enemies.blackking.name, seconds = 413, floors = win and 4 or 2, total = 4, grade = Content.grade(win, 413, win and 0 or 2), depth = 1,
		me = { grist = 612, xp = 413, kills = 41, dmg = 6120, falls = win and 0 or 2 }, party = { { player = pl, kills = 41, dmg = 6120 } } })
	return true, win and "Victory. The numbers are made up." or "Defeat. The numbers are made up."
end
function Acts.notice(pl, which)
	if which == "toast" then Data.toast(pl, "THIS IS WHAT A NOTICE LOOKS LIKE", "A6FF45")
	elseif which == "banner" then Net.FX:FireClient(pl, "ownerbanner", { kind = "news", text = "This is what an announcement looks like. Only you can see it.", from = name(pl) })
	elseif which == "arrival" then Net.FX:FireClient(pl, "ownerjoin", { id = pl.UserId, name = name(pl), test = true })
	elseif which == "order" then Net.FX:FireClient(pl, "order", { text = "PLAYER: LOOK AT THIS COMMAND.", n = 1, secs = 5 })
	elseif which == "pester" then
		local c = Characters.list[pl.Character and pl.Character:GetAttribute("CharId") or "john"]
		Net.FX:FireClient(pl, "pester", { player = pl, lines = { { handle = c.handle, initials = c.initials, color = c.color, text = "this is what a message looks like", delay = 0 } } })
	end
	return true, "Only on your screen."
end
function Acts.grant(pl)
	local p = Data.get(pl)
	p.Grist = 999999
	p.XP = math.max(p.XP, Content.rungXP(50))
	for id, c in Characters.list do
		p.Owned[id .. "_O"] = true
		if c.forms.GT then p.Owned[id .. "_GT"] = true end
	end
	for _, id in Companions.order do p.Comps[id] = true end
	for id, c in Cards.list do if not c.has and not c.given then p.Cards[id] = true end end
	for _, d in Stick.LIST do p.Stickers[d.id] = p.Stickers[d.id] or os.time() end
	p.Depth = math.max(p.Depth or 1, 5)
	p.PickDepth = p.Depth
	Data.checkUnlocks(pl, true)
	Data.refreshBody(pl, true)
	Data.push(pl)
	return true, "Everything is yours" .. (Data.shielded(pl) and ", until the test ends." or ".")
end
function ask.grant(pl) if not Data.shielded(pl) then return "This goes into your own save for good: every character, God Tier, companion and card, and rung 50. To only try it, press TEST SHIELD UP first. Go on?" end end

function Acts.build()
	local function follow(pl)
		pl:GetAttributeChangedSignal("Run"):Connect(function()
			task.wait() -- the attribute comes first, the session itself a moment later (server/Runs, begin)
			local run = Runs.get(pl)
			if not pl.Parent or run and run.test then return end
			if not run and own[pl] then unshield(pl) -- the test session is over, and its shield with it
			elseif run and pl:GetAttribute("Testing") then unshield(pl) Data.toast(pl, "TEST OVER · THIS SESSION COUNTS", "A6FF45") end
		end)
		pl:GetAttributeChangedSignal("Match"):Connect(function()
			if pl:GetAttribute("Match") and Data.shielded(pl) then unshield(pl) Data.toast(pl, "TEST OVER · THIS STRIFE COUNTS", "A6FF45") end
		end)
	end
	Players.PlayerAdded:Connect(follow)
	for _, pl in Players:GetPlayers() do follow(pl) end
end
Acts.ask, Acts.be, Acts.clearPractice = ask, be, clearPractice
for _, a in List.list do assert(a.here or type(Acts[a.id]) == "function", "nothing does " .. a.id) end

return Acts
