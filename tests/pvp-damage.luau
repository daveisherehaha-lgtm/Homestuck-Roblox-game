-- How hard everyone hits a rival, measured by the game's own Combat. Run it in the SERVER datamodel of a playtest (Studio MCP execute_luau,
-- which loads its own copy of each module, so the running game is not touched). Every character gets stand-in fighters: one hits a rival
-- with light and heavy attacks for 10 seconds, and one more for each ability uses it once. Nobody dodges, blocks or moves: these are the
-- most anyone can do, not what a fight looks like. About 15 seconds.
local SECS = 10
local Net = require(game.ReplicatedStorage.Shared.Net)
local mute = { FireClient = function() end, FireAllClients = function() end, OnServerEvent = { Connect = function() end } }
Net.FX, Net.State = mute, mute
local S = game.ServerScriptService.Server
local Characters, Combat = require(game.ReplicatedStorage.Shared.Characters), require(S.Combat)
local V, HP = Vector3.new, 1e6
local errs = {}
local log = game:GetService("LogService").MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError and #errs < 8 then table.insert(errs, m) end end)
local folder = Instance.new("Folder") folder.Name = "PvpDamage" folder.Parent = workspace
local n = 0
local function rig(at, look, id, form)
	local m = Instance.new("Model")
	local r = Instance.new("Part") r.Name, r.Size, r.Anchored, r.CanQuery, r.Transparency = "HumanoidRootPart", V(2, 2, 1), true, false, 1
	r.Parent = m m.PrimaryPart = r
	local h = Instance.new("Humanoid") h.RequiresNeck, h.MaxHealth, h.Health = false, HP, HP h.Parent = m
	m:SetAttribute("CharId", id) m:SetAttribute("Form", form)
	m:PivotTo(CFrame.lookAt(at, look)) m.Parent = folder
	return m, h
end
local function fighter(m, match, team)
	local at = { Match = match, Team = team }
	return { Character = m, Parent = folder, UserId = -n, Name = "S" .. n, DisplayName = "S" .. n, GetAttribute = function(_, k) return at[k] end, SetAttribute = function(_, k, v) at[k] = v end }
end
local function pair(id, form)
	n += 1
	local o = V(-20000 + (n % 20) * 500, 600, 20000 + math.floor(n / 20) * 500)
	local floor = Instance.new("Part") floor.Size, floor.Position, floor.Anchored = V(120, 2, 120), o - V(0, 4, 0), true floor.Parent = folder
	local am, ah = rig(o, o + V(0, 0, -1), id, form)
	local vm, vh = rig(o + V(0, 0, -6), o, "john", "O")
	local a, v = fighter(am, "t" .. n, 1), fighter(vm, "t" .. n, 2)
	local e = { pvp = true, dummy = true, player = v, match = "t" .. n, team = 2, alive = true, root = vm.PrimaryPart, hum = vh, model = vm, radius = 1.5, def = { boss = true, name = "x" }, stunUntil = 0, color = "FFFFFF" }
	Combat.enemies[e] = true
	return { id = id, form = form, a = a, am = am, ah = ah, vh = vh, v = v, e = e, home = am:GetPivot(), held = 0 }
end
local pairs_, out = {}, {}
for _, id in Characters.order do
	local p = pair(id, "O") p.what = "basic" table.insert(pairs_, p)
	for form, f in Characters.list[id].forms do
		for slot, ab in f.abilities do local q = pair(id, form) q.what, q.slot, q.ab = "ability", slot, ab table.insert(pairs_, q) end
	end
end
task.wait(1)
local t0, last = os.clock(), os.clock()
for _, p in pairs_ do
	if p.slot then
		if p.ab.ult then Combat.state(p.a).aspect = 100 end
		p.ah.Health = HP * 0.3
		Combat.handleAction(p.a, "ability", V(0, 0, -1), p.slot)
	end
end
while os.clock() - t0 < SECS do
	local t = os.clock()
	for _, p in pairs_ do
		if (Combat.state(p.v).stunUntil or 0) > t then p.held += t - last end
		if not p.slot then
			if t - (p.moved or 0) > 0.25 then p.am:PivotTo(p.home) p.moved = t end
			Combat.handleAction(p.a, "heavy", V(0, 0, -1)) Combat.handleAction(p.a, "light", V(0, 0, -1))
		end
	end
	last = t
	task.wait()
end
local by = {}
for _, p in pairs_ do
	local dmg, gain = HP - p.vh.Health, p.slot and (p.ah.Health / HP - 0.3) or 0
	if not p.slot then by[p.id] = { ("%-10s %5.1f/s held %.1f"):format(p.id, dmg / SECS, p.held) }
	else table.insert(by[p.id], ("%s%d%s %s %d%s"):format(p.form == "O" and "" or p.form, p.slot, p.ab.ult and "*" or "", p.ab.kind, dmg, (gain > 0.01 and (" +%d%%"):format(gain * 100) or "") .. (p.held > 0.05 and (" h%.1f"):format(p.held) or ""))) end
end
for _, id in Characters.order do table.insert(out, table.concat(by[id], " | ")) end
for _, p in pairs_ do Combat.enemies[p.e] = nil end -- or a second run's shots stop on this one's rivals
log:Disconnect() folder:Destroy() Combat.enemyFolder:Destroy()
return table.concat(out, "\n") .. "\nerrors: " .. (#errs == 0 and "none" or table.concat(errs, "\n"))
