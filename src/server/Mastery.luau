--[[ Mastery on the server: what counts towards it, and what it pays (shared/Mastery says what there is).
Combat says what every blow came from (`landed`), what a cure gave back (`cured`) and what Rewind undid (`undone`); Research already counts the rest (kills,
dodges, a floor cleared). Only a session or PvBots counts towards challenges; a strife is worth points alone, a few times a day and only if there was a fight in it.
Nobody is paid for standing about: a floor or a boss counts for whoever did something to it. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Players = game:GetService("Players")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local K = require(Shared.Mastery)
local Data = require(script.Parent.Data)
local Combat = require(script.Parent.Combat)
local Research = require(script.Parent.Research)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)
local Avatar = require(script.Parent.Avatar)

local Mastery = {}
local function now() return os.clock() end
local function first(id) return Characters.list[id].name:match("^%S+"):upper() end

------------------------------------------------------------------ what somebody is doing now
local doing = setmetatable({}, { __mode = "k" }) -- player -> { floor = counts, used = { ability = when }, kills, dealt, got = points on this floor, cured = { [n] = this session } }
local function state(pl)
	local s = doing[pl]
	if not s then s = { floor = {}, used = {}, kills = 0, dealt = 0, got = 0, cured = {} } doing[pl] = s end
	return s
end
local function fresh(pl) local s = state(pl) s.floor, s.kills, s.dealt, s.got = {}, 0, 0, 0 end
local function as(pl) -- who they are, and that character's page in the save, made the first time it is needed
	local p, id = Data.get(pl), pl.Character and pl.Character:GetAttribute("CharId")
	if not p or not id or not K.list[id] then return end
	p.Mastery = p.Mastery or {}
	local m = p.Mastery[id]
	if not m then m = { xp = 0, c = {}, paid = 0 } p.Mastery[id] = m end
	return p, id, m
end

------------------------------------------------------------------ points, levels and what a level pays
local function whole(pl, id) -- the page, and the show of it for everybody there
	Net.FX:FireClient(pl, "masteredPage", { id = id })
	Combat.fx("mastery", { char = pl.Character, id = id, whole = true })
end
local function levels(pl, p, id, m)
	local at = K.level(p, id)
	if at <= (m.paid or 0) then return end
	local from = m.paid or 0
	m.paid = at
	local grist = 0
	for i = from + 1, at do grist += K.REWARDS[i].grist or 0 end
	if grist > 0 then Data.addGrist(pl, grist) end
	if at >= K.MAX then
		Net.FX:FireClient(pl, "mastered", { id = id }) -- the unlocking, once they are back in the lobby
		local run = Runs.get(pl)
		if run and not run.gateOpen then -- a page over the whole screen has no business in the middle of a fight: it waits for the end of the floor
			state(pl).whole = id
			Data.toast(pl, first(id) .. " · MASTERED", K.color(id))
		elseif run then whole(pl, id)
		else Combat.fx("mastery", { char = pl.Character, id = id, whole = true }) end
		for _, o in Players:GetPlayers() do
			if o ~= pl and not Data.shielded(pl) then Data.toast(o, pl.DisplayName .. " HAS MASTERED " .. Characters.list[id].name:upper(), K.color(id)) end
		end
	else
		Net.FX:FireClient(pl, "masteryUp", { id = id, level = at, reward = K.REWARDS[at].name, text = K.REWARDS[at].text, grist = grist > 0 and grist or nil })
		Combat.fx("mastery", { char = pl.Character, id = id })
	end
	Avatar.mark(pl)
	Mastery.show(pl)
	task.spawn(Data.save, pl)
end
local function award(pl, n)
	local p, id, m = as(pl)
	if not p or n <= 0 then return end
	local run = Runs.get(pl)
	n = math.floor(n * (1 + K.AWARD.depth * ((run and not run.bots and run.depth or 1) - 1)) + 0.5)
	m.xp = math.min(m.xp + n, K.AT[K.MAX])
	state(pl).got += n
	levels(pl, p, id, m)
	Data.pushSoon(pl)
end
Mastery.award = award

------------------------------------------------------------------ challenges
local function reach(pl, p, id, m, n, value, add) -- challenge n is at `value` now, or `value` further on
	if K.done(p, id, n) then return end
	local key, need = tostring(n), K.need(id, n)
	local was = m.c[key] or 0
	local to = math.min(add and was + value or math.max(was, value), need)
	if to <= was then return end
	m.c[key] = to
	if to >= need then
		Data.toast(pl, first(id) .. "'S CHALLENGE DONE · " .. K.list[id].five[n].text, K.color(id))
		award(pl, K.CHALLENGE)
		levels(pl, p, id, m) -- the fifth can be what the tenth level was waiting for
	elseif add and to // (need / 2) > was // (need / 2) then
		Data.toast(pl, string.format("%s · %s · %d OF %d", first(id), K.list[id].five[n].text, to, need), K.color(id), true)
	end
	Data.pushSoon(pl)
end
local function each(pl, how, f) -- f(challenge, n) -> value, add
	if not Runs.get(pl) then return end
	local p, id, m = as(pl)
	if not p then return end
	for n, c in K.list[id].five do
		if c.how ~= how then continue end
		local value, add = f(c, n)
		if value and value > 0 then reach(pl, p, id, m, n, value, add) end
	end
end
local function hasAb(c, by) return by ~= nil and table.find(c.ab, by.name) ~= nil end

Combat.casting = function(pl, name) state(pl).used[name] = now() end
Combat.landed = function(pl, e, dealt, opts, st, how) -- how: { fell, lucky, stunned, mark = whose } as it was when the blow arrived
	if e.dummy or not pl:GetAttribute("Run") then return end
	local s, by = state(pl), opts.by
	s.dealt += dealt
	if by then
		if not by.hit[e] then
			by.hit[e] = true
			by.n += 1
			each(pl, "caught", function(c) return hasAb(c, by) and by.n end)
		end
		if how.fell then
			by.kills += 1
			each(pl, "felled", function(c) return hasAb(c, by) and 1, true end)
			each(pl, "burst", function(c) return hasAb(c, by) and by.kills end)
		end
	end
	if not how.fell then return end
	if opts.ally then each(pl, "turned", function() return 1, true end) return end
	if not by and not opts.flat then each(pl, "swing", function(c) return st.swing == c.which and 1, true end) end
	each(pl, "after", function(c)
		for _, name in c.ab do if (s.used[name] or -99) > now() - c.secs then return 1, true end end
	end)
	each(pl, "under", function(c) return (c.state == "mark" and (how.mark == pl or how.lucky and pl.Character:GetAttribute("CharId") == "rose") or c.state == "luck" and how.lucky or c.state == "stun" and how.stunned) and 1, true end)
	each(pl, "buffed", function(c) local b = st.buffs[c.stat] return b and b.untilT > now() and b.by == pl and 1, true end)
end
Combat.cured = function(pl, by, n) -- health an ability gave back
	if not by or n <= 0 then return end
	each(pl, "mended", function(c, i)
		if not hasAb(c, by) then return end
		local s = state(pl)
		s.cured[i] = (s.cured[i] or 0) + n
		return math.floor(s.cured[i])
	end)
end
Combat.undone = function(pl, by, n) each(pl, "undone", function(c) return hasAb(c, by) and math.floor(n) end) end

Research.listen("count", function(pl, stat, n)
	local f = state(pl).floor
	f[stat] = stat == "streak" and math.max(f.streak or 0, n) or (f[stat] or 0) + (n or 1)
	local run = Runs.get(pl)
	each(pl, "count", function(c) return c.stat == stat and (not c.on or run.fid == c.on) and f[stat] end)
end)
Research.listen("arm", function(pl) doing[pl] = nil end) -- a session begins
Research.listen("furnish", function(run)
	for pl in run.players do if pl.Parent then fresh(pl) end end
	task.defer(function() for pl in run.players do if pl.Parent then Mastery.show(pl) end end end)
end)
Research.listen("killed", function(run, e, pl)
	if pl then
		local s = state(pl)
		s.kills += 1
		if s.kills <= K.AWARD.killCap then award(pl, K.AWARD.kill + (e.prime and K.AWARD.prime or 0)) end
	end
	if e.def.boss then
		for o in run.players do if o.Parent and state(o).dealt > 0 then award(o, K.AWARD.boss) end end
	end
end)
local FEW = 10 -- as in server/Research: a floor somebody could walk through proves nothing
Research.listen("cleared", function(run)
	local won, secs = run.obj == "boss" and not run.bots, now() - run.floorStart
	for pl in run.players do
		local s = pl.Parent and state(pl)
		if not s or s.dealt <= 0 then continue end
		if run.obj ~= "boss" then
			award(pl, K.AWARD.floor + K.AWARD.step * math.min(run.floorIdx - 1, 5))
			if run.kills >= FEW then
				each(pl, "clean", function(c) return run.fid == c.on and (c.stat == "secs" and secs or s.floor[c.stat] or 0) <= c.n and 1 end)
			end
		end
		if won then award(pl, K.AWARD.win) end
		local _, id = as(pl)
		if id and s.got > 0 then Data.toast(pl, string.format("%s · MASTERY +%d", first(id), s.got), K.color(id), true) s.got = 0 end
		if s.whole and run.obj ~= "boss" then whole(pl, s.whole) end -- after a boss there are results to read, and then the lobby
		s.whole = nil
		if not won then Mastery.show(pl) end
	end
end)

Pvp.finished = function(pl, win, secs, dealt) -- server/Pvp, once for each fighter
	local p = Data.get(pl)
	if not p or secs < 20 or dealt < 60 then return end
	local day = os.time() // 86400
	local d = p.MasteryDay
	if not d or d.day ~= day then d = { day = day, n = 0 } p.MasteryDay = d end
	if d.n >= K.AWARD.strifes then return end
	d.n += 1
	award(pl, win and K.AWARD.strifeWin or K.AWARD.strife)
end

------------------------------------------------------------------ the line under the objective: the challenge that belongs to this floor (client/Files draws attribute FileNote)
function Mastery.show(pl) Research.slip(pl) end
Research.listen("slip", function(pl)
	local run, p, id = Runs.get(pl), as(pl)
	if not run or not p then return end
	for n, c in K.list[id].five do
		if c.on == run.fid and not K.done(p, id, n) and not run.gateOpen then
			local f = state(pl).floor
			return ("MASTERY: " .. c.text .. (c.how == "count" and string.format(" (%d/%d)", math.min(f[c.stat] or 0, c.n), c.n) or c.stat == "hurt" and string.format(" (%d)", f.hurt or 0) or "")):upper()
		end
	end
end)

function Mastery.finish(pl, on) -- the finishers, on or off
	local p = Data.get(pl)
	if on == false then p.Finish = false else p.Finish = nil end
	Data.push(pl)
	return true
end
function Mastery.title(pl, key)
	local p, d = Data.get(pl), K.titled(key)
	if not d or not K.owns(p, d.id, "title") then return false, "That one hasn't been earned." end
	p.Title = key
	Data.push(pl)
	return true, d.title
end
function Mastery.left(pl) -- what they leave behind when they beat something (Runs, for each foe beaten)
	local p, id = as(pl)
	return p and p.Finish ~= false and K.owns(p, id, "finish") and id or nil
end
Research.listen("killed", function(run, e, pl)
	local id = pl and Mastery.left(pl)
	if id then for o in run.players do if o.Parent then Net.FX:FireClient(o, "finisher", { id = id, pos = e.root.Position, big = e.def.boss or e.prime or nil }) end end end
end)

function Mastery.dev(pl, id, a) -- tests: a = points, "all" for the whole of it, or a challenge's number
	local p = Data.get(pl)
	p.Mastery = p.Mastery or {}
	local m = p.Mastery[id] or { xp = 0, c = {}, paid = 0 }
	p.Mastery[id] = m
	if a == "all" then
		for n in K.list[id].five do m.c[tostring(n)] = K.need(id, n) end
		m.xp = K.AT[K.MAX]
	elseif type(a) == "number" and a >= 1 and a <= 5 then m.c[tostring(a)] = K.need(id, a) m.xp += K.CHALLENGE
	else m.xp += a or 0 end
	levels(pl, p, id, m)
	Data.push(pl)
	return K.level(p, id) .. " " .. m.xp .. " " .. game:GetService("HttpService"):JSONEncode(m.c)
end

return Mastery
