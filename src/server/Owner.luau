--[[ The owners' side door: everything the Owner Dashboard asks of the server comes through Net.Owner, and this file decides whether it happens.
  - who: Owners.is, asked again for every single call. Anybody else gets nothing back, and a line in the history says they tried;
  - what: an id of shared/OwnerActions, with exactly the arguments it takes, each one checked (List.check);
  - how often: a few at a time, one at a time, and some with a wait of their own;
  - are you sure: an action that ends, interrupts or can't be undone answers with a question and a ticket. Only that owner, with that ticket, for that
    same action, within half a minute, is taken as yes. So a client that never asks can't skip the question;
  - the history: who did what to whom, when, and whether it worked. The last 200, on this server, until it closes.
server/OwnerActs does the things themselves. Nothing here runs code that somebody sends. ]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Shared = RS:WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Events = require(Shared.Events)
local Skins = require(Shared.Skins)
local SocialK = require(Shared.Social)
local MasteryK = require(Shared.Mastery)
local Research = require(Shared.Research)
local Owners = require(Shared.Owners)
local List = require(Shared.OwnerActions)
local Data = require(script.Parent.Data)
local Combat = require(script.Parent.Combat)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)
local Life = require(script.Parent.Life)
local Drift = require(script.Parent.Drift)
local Places = require(script.Parent.OwnerPlaces)
local Acts = require(script.Parent.OwnerActs)

local Owner = {}
local t0 = os.time()
local function weak() return setmetatable({}, { __mode = "k" }) end

------------------------------------------------------------------ the history
local log = {} -- the newest last
local function note(pl, what, on, ok, msg)
	table.insert(log, { t = os.time(), id = pl.UserId, who = pl.DisplayName, what = what, on = on, ok = ok, msg = msg })
	if #log > 200 then table.remove(log, 1) end
	print(string.format("[Owner] %s (%d): %s%s: %s", pl.Name, pl.UserId, what, on and " · " .. on or "", (ok and "" or "FAILED, ") .. tostring(msg)))
end
local knocked = weak()
local function turnedAway(pl) -- somebody who isn't an owner has found the remote. Once a minute is enough to know
	if os.clock() - (knocked[pl] or -99) < 60 then return end
	knocked[pl] = os.clock()
	note(pl, "TURNED AWAY", nil, false, "Not an owner, and asked for something only owners can.")
end

------------------------------------------------------------------ doing something
local RATE, SPAN = 8, 4 -- actions, in this many seconds
local recent, last, busy, tickets = weak(), weak(), weak(), weak()
local function tooFast(pl, a) -- nil, or what to say
	local t, r = os.clock(), recent[pl] or {}
	recent[pl] = r
	while r[1] and t - r[1] > SPAN do table.remove(r, 1) end
	if #r >= RATE then return "One moment. That's a lot at once." end
	table.insert(r, t)
	local mine = last[pl] or {}
	last[pl] = mine
	local left = (a.wait or 0) - (t - (mine[a.id] or -999))
	if left > 0 then return "Again in " .. math.ceil(left) .. (math.ceil(left) == 1 and " second." or " seconds.") end
end
local function say(kind, v) -- an argument, for the history
	if kind == "player" then return v.DisplayName .. " (" .. v.UserId .. ")" end
	for _, c in List.choices(kind) or {} do if c[1] == v then return c[2] end end
	return tostring(v)
end
local function act(pl, id, args, ticket)
	local a = type(id) == "string" and List.by[id]
	if not a or a.here then return false, "There's no such action." end
	if args == nil then args = {} end
	if type(args) ~= "table" then return false, "That isn't something it takes." end
	for k in args do if type(k) ~= "number" or not a.takes[k] then return false, "That isn't something it takes." end end
	local vals, words, plain = {}, {}, {}
	for i, t in a.takes do
		if args[i] == nil or args[i] == false then -- false: left out, with something after it (a table with a hole in it wouldn't arrive whole)
			if not t.opt then return false, "It still needs: " .. t[2] .. "." end
			continue
		end
		local ok, v = List.check(t[1], args[i])
		if not ok then return false, t[1] == "player" and "They aren't on this server any more." or t[1] == "text" and "Between 1 and " .. List.TEXT .. " letters, please." or "There's no such " .. List.kinds[t[1]][1] .. "." end
		vals[i], plain[i] = v, tostring(args[i])
		table.insert(words, say(t[1], v))
	end
	if busy[pl] then return false, "Still busy with the last one." end
	local wait = tooFast(pl, a)
	if wait then return false, wait end
	local on = #words > 0 and table.concat(words, " · ") or nil

	busy[pl] = true
	local ran, ok, msg, more = pcall(function()
		local q = Acts.ask[id]
		q = q and q(pl, table.unpack(vals, 1, #a.takes))
		if q then
			local key = id
			for i = 1, #a.takes do key ..= "|" .. (plain[i] or "") end
			local mine = tickets[pl]
			tickets[pl] = nil
			if not (mine and ticket == mine.ticket and mine.key == key and os.clock() < mine.untilT) then
				local new = HttpService:GenerateGUID(false)
				tickets[pl] = { ticket = new, key = key, untilT = os.clock() + 30 }
				return false, q, { ask = new }
			end
		end
		last[pl][id] = os.clock()
		return Acts[id](pl, table.unpack(vals, 1, #a.takes))
	end)
	busy[pl] = nil
	if not ran then
		warn("[Owner] " .. id .. ": " .. tostring(ok))
		ok, msg, more = false, "Something went wrong in there. It's in the errors on the overview.", nil
	end
	if more then return false, msg, more end
	if not a.hush then note(pl, a.name, on, ok == true, msg) end
	if pl.Parent and Data.shielded(pl) ~= (pl:GetAttribute("Testing") == true) then pl:SetAttribute("Testing", Data.shielded(pl) or nil) end
	return ok == true, msg or (ok and "Done." or "That didn't work.")
end

------------------------------------------------------------------ what is going on: for the dashboard to show
local errors = {} -- { text, n, t }, the newest last: what went wrong on the server, the same thing once
LogService.MessageOut:Connect(function(text, kind)
	if kind ~= Enum.MessageType.MessageError then return end
	text = text:sub(1, 300)
	for i, e in errors do if e.text == text then e.n += 1 e.t = os.time() table.insert(errors, table.remove(errors, i)) return end end
	table.insert(errors, { text = text, n = 1, t = os.time() })
	if #errors > 20 then table.remove(errors, 1) end
end)
local MODE = { strife = "STRIFE", session = "SESSION", visit = "LOOKING IN", lobby = "LOBBY", spot = "LOBBY", land = "ADVENTURE", room = "ADVENTURE", dreams = "DREAM BUBBLES", rooftop = "TRAINING", gallery = "TROPHY HALL",
	archive = "ARCHIVE", page = "ARCHIVE", trial = "GOD TIER TRIAL", denizen = "DENIZEN", backroom = "MIDNIGHT CREW", ["table"] = "MIDNIGHT CREW" }
local function row(o)
	local p, at = Data.get(o), Places.at(o)
	local _, hum = Combat.rootOf(o)
	return { id = o.UserId, name = o.DisplayName, user = o.Name, owner = Owners.is(o) or nil, char = p and p.Selected, form = p and p.Form, rung = p and Content.rung(p.XP),
		mode = at.run and (at.run.test and "TEST" or at.run.bots and "PVBOTS") or MODE[at.kind], where = at.text, floor = at.run and Content.floors[at.run.fid].name or nil, run = o:GetAttribute("Run"),
		hp = hum and math.ceil(hum.Health) or 0, max = hum and math.ceil(hum.MaxHealth) or 0, ping = math.floor(o:GetNetworkPing() * 1000 + 0.5), loading = p == nil or nil, saving = p ~= nil and not Data.real(o)._noSave, test = Data.shielded(o) or nil }
end
local function sessions()
	local out = {}
	for id, run in Runs.each() do
		local who, boss = {}, run.boss or run.invader
		for o in run.players do if o.Parent then table.insert(who, o.DisplayName) end end
		table.insert(out, { id = id, kind = run.test and (run.test.look and "VISIT" or "TEST") or run.bots and "PVBOTS" or "SESSION", who = who, floor = Content.floors[run.fid].name, idx = run.bots and run.bots.room or run.floorIdx, of = not run.bots and #run.floors or nil,
			text = run.objText, have = run.target and math.min(math.floor(run.progress), run.target) or nil, need = run.target, open = run.gateOpen or nil, lives = run.lives, depth = not run.bots and run.depth or nil, secs = math.floor(os.clock() - run.startT),
			boss = boss and boss.alive and { name = boss.def.name, hp = math.ceil(boss.hum.Health), max = math.ceil(boss.hum.MaxHealth) } or nil,
			event = run.event and Events.list[run.event].name or nil, twist = run.twist and Events.twists[run.twist].name or nil })
	end
	table.sort(out, function(a, b) return a.secs > b.secs end)
	return out
end
local function strifes()
	local out = {}
	for id, m in Pvp.matches do
		local who = {}
		for o, e in m.entries do if o.Parent then table.insert(who, o.DisplayName .. (e.alive and "" or " (out)")) end end
		if not m.over then table.insert(out, { id = id, name = m.def.name, who = who, secs = math.floor(os.clock() - m.startT) }) end
	end
	return out
end
local GET = {}
function GET.info(pl) -- everything the pages show, a couple of times a second at most
	local list, saving = {}, 0
	for _, o in Players:GetPlayers() do
		local r = row(o)
		table.insert(list, r)
		if r.saving then saving += 1 end
	end
	table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
	local holiday = SocialK.holiday()
	local mine = Runs.get(pl)
	return { now = os.time(), up = os.time() - t0, players = list, max = Players.MaxPlayers, sessions = sessions(), strifes = strifes(), saving = saving, fps = math.floor(workspace:GetRealPhysicsFPS() + 0.5),
		kind = RunService:IsStudio() and "STUDIO" or game.PrivateServerId ~= "" and (game.PrivateServerOwnerId ~= 0 and "PRIVATE SERVER" or "RESERVED SERVER") or "PUBLIC SERVER", version = game.PlaceVersion, job = game.JobId, place = game.PlaceId, universe = game.GameId,
		quiet = workspace:GetAttribute("Quiet") or nil, holiday = holiday and Skins.seasons[holiday].name or nil, visitor = Life.here(), ghost = Drift.here(),
		errors = errors, kept = Acts.kept(), me = { id = pl.UserId, owner = Owners.IDS[pl.UserId] ~= nil, test = Data.shielded(pl) or nil, run = mine and mine.test and mine.id or nil, where = Places.at(pl).text, eye = pl:GetAttribute("Eye"), speed = pl:GetAttribute("OwnerSpeed") } }
end
local SHOWN = { "Run", "Floor", "Zone", "Match", "Team", "Room", "Watch", "Visit", "Eye", "Transforming", "Twist", "Party", "Seeking", "Testing", "Companions" } -- what the game itself keeps on a player: nothing about the person
function GET.player(_, id)
	local ok, o = List.check("player", id)
	if not ok then return nil end
	local r, p = row(o), Data.get(o)
	r.attrs = {}
	for _, k in SHOWN do local v = o:GetAttribute(k) if v ~= nil then table.insert(r.attrs, { k, tostring(v) }) end end
	local char = o.Character
	for _, k in { "CharId", "Form", "Skin", "Flying", "Blocking" } do local v = char and char:GetAttribute(k) if v ~= nil then table.insert(r.attrs, { "Character." .. k, tostring(v) }) end end
	local root, hum = Combat.rootOf(o)
	if root then
		table.insert(r.attrs, { "Position", string.format("%d, %d, %d", root.Position.X, root.Position.Y, root.Position.Z) })
		table.insert(r.attrs, { "WalkSpeed", string.format("%.1f", hum.WalkSpeed) })
		table.insert(r.attrs, { "Aspect", tostring(math.floor(Combat.state(o).aspect)) })
	end
	if p then
		local owned, gods, best = 0, 0, SocialK.best(p)
		for k in p.Owned do if k:sub(-3) == "_GT" then gods += 1 else owned += 1 end end
		r.progress = { { "RUNG", tostring(r.rung) }, { "GRIST", tostring(p.Grist) }, { "CHARACTERS", owned .. " OF " .. #Characters.order }, { "GOD TIERS", tostring(gods) }, { "DEPTH OPEN", tostring(p.Depth) },
			{ "FLOORS CLEARED", tostring(p.FloorsCleared) }, { "UNDERLINGS", tostring(p.Kills) }, { "PVBOTS BEST", tostring(best.room) }, { "MASTERY", tostring(MasteryK.total(p)) }, { "THIS FILE", Research.percent(p, p.Selected) .. "%" } }
	end
	return r
end
function GET.log() return log end

------------------------------------------------------------------ what an owner keeps for themself, in their own save
local function prefs(pl) -- never the copy of a test
	local p = Data.real(pl)
	if not p then return nil end
	local o = type(p.Owner) == "table" and p.Owner or {}
	p.Owner = o
	if o.announce == nil then o.announce = true end
	if o.corner == nil then o.corner = true end
	o.fav, o.recent = type(o.fav) == "table" and o.fav or {}, type(o.recent) == "table" and o.recent or {}
	return o
end
function GET.prefs(pl) return prefs(pl) end
local SET = {}
function SET.announce(o, v) if type(v) == "boolean" then o.announce = v return true end end
function SET.corner(o, v) if type(v) == "boolean" then o.corner = v return true end end
function SET.fav(o, id)
	if type(id) ~= "string" or not List.place[id] then return end
	local at = table.find(o.fav, id)
	if at then table.remove(o.fav, at) elseif #o.fav < 12 then table.insert(o.fav, id) else return end
	return true
end
local function visited(pl, id)
	local o = prefs(pl)
	if not o then return end
	local at = table.find(o.recent, id)
	if at then table.remove(o.recent, at) end
	table.insert(o.recent, 1, id)
	o.recent[7] = nil
end

------------------------------------------------------------------ the door
local lastGet = weak()
local function asked(pl, what, a, b, c)
	if not Owners.is(pl) then turnedAway(pl) return nil end
	if what == "do" then
		local ok, msg, more = act(pl, a, b, c)
		if ok and a == "visit" then visited(pl, b[1]) end
		return ok, msg, more
	elseif what == "get" and type(a) == "string" and GET[a] then
		local mine = lastGet[pl] or {}
		lastGet[pl] = mine
		if os.clock() - (mine[a] or -9) < 0.2 then return nil end
		mine[a] = os.clock()
		return GET[a](pl, b)
	elseif what == "set" and type(a) == "string" and SET[a] then
		local o = prefs(pl)
		return o ~= nil and SET[a](o, b) == true, o
	end
	return nil
end
Net.Owner.OnServerInvoke = asked

------------------------------------------------------------------ arriving
local seen = {} -- user id -> when they were last here, so that coming straight back isn't news
local function came(pl)
	if Acts.arrive(pl) then return end
	if not Owners.is(pl) then return end
	pl:SetAttribute("Owner", true) -- for the nameplate and the rest of what is drawn (client/OwnerTag)
	for _ = 1, 60 do if Data.get(pl) and pl.Character or not pl.Parent then break end task.wait(0.5) end
	local o = pl.Parent and prefs(pl)
	if not o or not o.announce or os.time() - (seen[pl.UserId] or 0) < 300 then return end
	seen[pl.UserId] = os.time()
	task.wait(3) -- they, and whoever came with them, are past the loading screen
	if pl.Parent then Net.FX:FireAllClients("ownerjoin", { id = pl.UserId, name = pl.DisplayName }) end
end

function Owner.build(lobby)
	Places.build(lobby)
	Acts.build()
	Players.PlayerAdded:Connect(came)
	for _, pl in Players:GetPlayers() do task.spawn(came, pl) end
	Players.PlayerRemoving:Connect(function(pl) if Owners.is(pl) then seen[pl.UserId] = os.time() end end)
end

------------------------------------------------------------------ Studio's tests drive the old panel's remote (tests/, tools/). It doesn't exist in a published server
if RunService:IsStudio() then
	local old = Instance.new("RemoteEvent")
	old.Name, old.Parent = "CodexAdminRemote", RS
	local as = { heal = "heal", maxAspect = "aspect", spawnDummies = "imps", clearEnemies = "clearfoes", playVictory = "pose", speed = "speed", reset = "unstick", grantEverything = "grant" }
	old.OnServerEvent:Connect(function(pl, cmd, d)
		if not Owners.is(pl) or not Data.get(pl) then return end
		d = type(d) == "table" and d or {}
		if cmd == "select" and Characters.list[d.id] then
			if Runs.get(pl) then Runs.leave(pl) end
			Acts.be(pl, d.id, d.form == "GT" and Characters.list[d.id].forms.GT and "GT" or "O", true)
		elseif cmd == "cast" then Acts.ability(pl, d.slot)
		elseif as[cmd] then Acts[as[cmd]](pl) end
	end)
end
Owner.asked, Owner.log = asked, log -- for tests

return Owner
