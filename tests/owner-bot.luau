--[[ Every action of the Owner Dashboard, through the real remote, by one owner alone. Run on the Client of a solo copy (tools/solo.ps1), in Play, past the menu:
return require(game.ReplicatedStorage.Shared.OwnerBot)("reward")    one part at a time: floors, reward, self, session, foes, gods, "bosses 1 8"
It prints a line for whatever isn't as it should be, and how many were. Nothing here can touch a save: Studio has none, and the parts end their tests. ]]
local part = ...
local RS, me = game:GetService("ReplicatedStorage"), game:GetService("Players").LocalPlayer
local A = require(RS.Shared.OwnerActions)
local R = RS:FindFirstChild("Owner", true)
local out, good, n = {}, 0, 0
local function check(name, ok, d) n += 1 if ok then good += 1 else table.insert(out, "FAIL " .. name .. (d ~= nil and "  [" .. tostring(d) .. "]" or "")) end return ok end
local last = 0
local function go(id, ...) -- as the window does it: the question, then yes
	task.wait(math.max(0, 0.52 - (os.clock() - last)))
	last = os.clock()
	local ok, msg, more = R:InvokeServer("do", id, { ... })
	local q = more and msg
	if more then ok, msg = R:InvokeServer("do", id, { ... }, more.ask) end
	return ok, msg, q
end
local function get(what, a) for _ = 1, 10 do local v = R:InvokeServer("get", what or "info", a) if v then return v end task.wait(0.22) end end
local function root() return me.Character and me.Character:FindFirstChild("HumanoidRootPart") end
local function till(secs, f) local t = os.clock() while os.clock() - t < secs do if f() then return true end task.wait(0.1) end return false end
local P = {}
function P.floors()
	for _, p in A.places do
		if p.kind ~= "floor" then continue end
		local ok, msg = go("visit", p.id)
		till(5, function() return me:GetAttribute("Floor") == p.key end)
		task.wait(1.1)
		local i, r = get(), root()
		local y = r and r.Position.Y or -999
		task.wait(0.2)
		check(p.id, ok and me:GetAttribute("Floor") == p.key and i.me.test and i.me.run and r and math.abs(root().Position.Y - y) < 1, tostring(msg) .. " " .. tostring(i.me.test) .. " y " .. y)
	end
	go("endtest")
end
function P.reward()
	local before = get("player", me.UserId)
	for _, c in A.choices("prize") do
		if c[1] == "sticker" then local ok, msg = go("reward", "sticker") table.insert(out, "sticker: " .. tostring(ok) .. " " .. msg) task.wait(1.5) continue end
		local ok, msg = go("reward", c[1])
		check("reward " .. c[1], ok, msg)
		task.wait(1.1)
	end
	check("shield up", get().me.test and me:GetAttribute("Testing"))
	for _, c in A.choices("season") do local ok, msg = go("season", c[1]) check("season " .. c[1], ok, msg) end
	local ok, msg = go("grant")
	check("grant on the copy", ok and msg:find("until the test ends"), msg)
	task.wait(0.5)
	local mid = get("player", me.UserId)
	check("the copy has it all", mid.progress[3][2]:sub(1, 2) == "36" and mid.rung >= 50, mid.progress[3][2] .. " rung " .. mid.rung)
	go("endtest")
	task.wait(1)
	local after = get("player", me.UserId)
	for i, v in before.progress do check("back as it was: " .. v[1], after.progress[i][2] == v[2], v[2] .. " > " .. after.progress[i][2]) end
	check("shield down", not get().me.test and not me:GetAttribute("Testing"))
end
function P.self()
	for _, k in { "ability", "aspect", "speed", "imps", "clearfoes", "pose", "ending", "notice", "heal", "unstick", "shield", "play" } do
		local a = A.by[k]
		local list = a.takes[1] and A.choices(a.takes[1][1]) or { {} }
		for i, c in list or { {} } do
			if k == "play" and i > 6 then break end
			local ok, msg = go(k, c[1])
			if k == "ability" and (c[1] == 3 and msg:find("nothing there") or c[1] == "ult" and msg:find("no ultimate")) then ok = true end -- not everybody has a third, and the first ten only have an ultimate as a God Tier
			check(k .. " " .. tostring(c[1]), ok, msg)
			task.wait(k == "ending" and 3.2 or k == "unstick" and 3 or k == "play" and 1.5 or 0.4)
			if k == "speed" then check("at 60", me.Character.Humanoid.WalkSpeed == 60, me.Character.Humanoid.WalkSpeed) go("speed") task.wait(0.3) check("and back", me.Character.Humanoid.WalkSpeed < 30, me.Character.Humanoid.WalkSpeed) end
		end
	end
	local ok, msg = go("play", "karkat", "GT") check("no God Tier Karkat", not ok, msg)
	go("endtest")
	task.wait(1)
	check("own character again", me.Character:GetAttribute("CharId") == get("player", me.UserId).char and not get().me.test, me.Character:GetAttribute("CharId"))
end
function P.session()
	local ok, msg = go("weaken") check("no boss, no weaken", not ok, msg)
	ok, msg = go("floor", "derse", "lift") table.insert(out, "event on the wrong floor? " .. tostring(ok) .. " " .. tostring(msg))
	local ev, tw = A.choices("event"), A.choices("twist")
	for i, e in ev do
		ok, msg = go("floor", "lowas", e[1], tw[(i - 1) % #tw + 1][1])
		if not ok and tostring(msg):find("never happens there") then local where = msg:match("Try (.-)%.$") for _, f in A.choices("floor") do if f[2] == where then ok, msg = go("floor", f[1], e[1]) end end end
		task.wait(2.2)
		local i = get()
		local s = i.sessions[1]
		check("event " .. e[1], ok and s and s.event == e[2] and i.me.test, tostring(msg) .. " " .. tostring(s and s.event))
	end
	ok, msg = go("nextfloor") check("next floor", ok, msg)
	task.wait(5)
	check("on the Battlefield", me:GetAttribute("Floor") == "battlefield", me:GetAttribute("Floor"))
	go("endtest")
end
function P.foes()
	for _, c in A.choices("foe") do
		local ok, msg = go("encounter", c[1])
		local came = till(13, function() local s = get().sessions[1] return s and s.boss end)
		check("encounter " .. c[1], ok and came, msg)
		go("endtest")
	end
end
function P.bosses(from, to)
	for i, c in A.choices("boss") do
		if i < from or i > to then continue end
		local ok, msg = go("boss", c[1])
		local s
		local came = till(14, function() s = get().sessions[1] return s and s.boss and s.boss.name == c[2] end)
		check("boss " .. c[1], ok and came, msg)
		if came then
			ok, msg = go("weaken")
			task.wait(0.3)
			s = get().sessions[1]
			check("weaken " .. c[1], ok and s and s.boss and s.boss.hp <= s.boss.max * 0.06, s and s.boss and s.boss.hp .. " of " .. s.boss.max)
		end
	end
	go("endtest")
end
function P.gods()
	for i, c in A.choices("god") do
		local ok, msg = go("trial", c[1])
		task.wait(1.2)
		check("trial " .. c[1], ok and (me:GetAttribute("Zone") or ""):find("ascent_"), msg)
	end
	go("endtest")
	for _, c in A.choices("ancestor") do
		local ok, msg = go("page", c[1])
		task.wait(1.2)
		check("page " .. c[1], ok and (me:GetAttribute("Zone") or ""):find("page_"), msg)
	end
	go("endtest")
	task.wait(1)
	check("home again", get().me.where == "Main lobby" and not get().me.test, get().me.where)
end
local t = os.clock()
local name, a, b = part:match("^(%a+) ?(%d*) ?(%d*)$")
P[name](tonumber(a), tonumber(b))
for _, e in get().errors do table.insert(out, "ERROR " .. e.n .. "x " .. e.text) end
table.insert(out, string.format("%s: %d of %d in %d s", part, good, n, os.clock() - t))
return table.concat(out, "\n")
