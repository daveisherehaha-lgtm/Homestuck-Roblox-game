--[[ What a boss fight has besides the boss: what is said as it goes on, and what the ground does in the second half (shared/Bosses). Enemies runs the boss
and turns the fight (Enemies.turned); this watches every boss there is, and client/BossFX draws the ground. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local List = require(Shared.Bosses)
local Net = require(Shared.Net)
local Combat = require(script.Parent.Combat)
local Data = require(script.Parent.Data)
local Enemies = require(script.Parent.Enemies)
local Bonds = require(script.Parent.Bonds)

local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local now = os.clock
local SEEN = 0.17 -- as in Enemies: how long a thing on the floor takes to show on a screen, and a jump to show here
local BossFights = {}
local fights = {} -- enemy -> what is known about the fight

local function party(e)
	local out = {}
	for _, pl in Players:GetPlayers() do
		local r = (pl:GetAttribute("Run") or pl:GetAttribute("Zone")) == e.runId and Combat.rootOf(pl)
		if r then out[pl] = r end
	end
	return out
end
local function say(e, key)
	local b = List.list[e.id]
	local text = b.lines[key]
	if not text then return end
	for pl in party(e) do
		if key == "rim" then Net.FX:FireClient(pl, "toast", { text = text, color = "FF5A5A", warn = true }) continue end -- this one isn't talk
		Data.toast(pl, b.lines.aside and "(" .. text .. ")" or e.def.name:upper() .. ": " .. text, b.color)
	end
end
local function late(pl) return SEEN + math.clamp(pl:GetNetworkPing(), 0, 0.25) end

------------------------------------------------------------------ the ground
local GROUND = {}

-- The Battlefield loses its edge, a ring of squares at a time.
function GROUND.rim(e, f, t, hp)
	local Q = List.RIM
	if not e.floor or e.runId:sub(1, 3) ~= "run" then return end
	local n = f.rim or 0
	if Q.at[n + 1] and hp < Q.at[n + 1] and t > (f.rimNext or 0) then
		f.rim, f.rimNext, f.rimFrom = n + 1, t + Q.warn + 2, t + Q.warn
		Combat.fx("rim", { model = e.model, floor = e.floor, ring = n + 1, tile = Q.tile, left = Q.left[n + 1], dur = Q.warn, run = e.runId })
		say(e, "rim")
	end
	if f.rim and t >= f.rimFrom then e.rim = Q.left[f.rim] end
	if not f.rim or t < (f.rimHurt or 0) then return end
	f.rimHurt = t + Q.every
	local gone = t >= f.rimFrom and Q.left[f.rim] or Q.left[f.rim - 1]
	if not gone then return end
	for pl, r in party(e) do
		local d = r.Position - e.floor
		if math.max(math.abs(d.X), math.abs(d.Z)) > gone and d.Y < 7 then Combat.damagePlayer(pl, Q.dmg * e.dmgScale) end
	end
end

-- The lights go. The screen does the rest (client/Arena); it is only the fight that is dark, so it is given back afterwards.
function GROUND.dark(e, f)
	if f.dark then return end
	f.dark = {}
	for pl in party(e) do f.dark[pl] = pl:GetAttribute("Twist") or false pl:SetAttribute("Twist", "dark") end
end

-- Arms turning on the floor about where the boss stood.
function GROUND.hands(e, f, t)
	local Q = List.HANDS
	if t < (f.handsNext or 0) or e.stunUntil > t then return end
	f.handsNext = t + Q.every
	local feet = e.root.Position - V(0, e.root.Size.Y / 2 + e.hum.HipHeight, 0)
	local at, turn, spin = V(feet.X, e.floor and e.floor.Y or feet.Y, feet.Z), math.random() * math.pi * 2, math.random() < 0.5 and Q.spin or -Q.spin
	Combat.fx("hands", { model = e.model, pos = at, turn = turn, spin = spin, warn = Q.warn, dur = Q.dur, reach = Q.reach, wide = Q.wide, color = List.list[e.id].color })
	task.spawn(function()
		task.wait(Q.warn)
		local t0, hurt = now(), {}
		while e.alive and now() - t0 < Q.dur do
			for pl, r in party(e) do
				if (hurt[pl] or 0) > now() or r.Position.Y - at.Y > Q.high then continue end
				local d, a = (r.Position - at) * FLAT, turn + spin * (now() - t0 - late(pl))
				local dir = V(math.cos(a), 0, math.sin(a))
				local along = d:Dot(dir) -- both arms: one each way
				if math.abs(along) > 5 and math.abs(along) < Q.reach and (d - dir * along).Magnitude < Q.wide / 2 + 0.6 then
					hurt[pl] = now() + Q.cd
					Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
				end
			end
			RunService.Heartbeat:Wait()
		end
	end)
end

-- A wave from one side of the floor to the other.
function GROUND.tide(e, f, t)
	local Q = List.TIDE
	if t < (f.tideNext or 0) then return end
	f.tideNext = t + Q.every
	local _, near = next(party(e))
	if not near then return end
	local a = math.random(0, 3) * math.pi / 2
	local dir = V(math.cos(a), 0, math.sin(a))
	local mid = e.floor or near.Position - V(0, 3, 0)
	local half = e.room or Q.half -- an ancestor's page is a smaller place (server/Archive)
	local from = mid - dir * half
	Combat.fx("tide", { model = e.model, from = from, dir = dir, half = half, warn = Q.warn, speed = Q.speed, color = List.list[e.id].color })
	task.spawn(function()
		task.wait(Q.warn)
		local t0, hurt = now(), {}
		while now() - t0 < half * 2 / Q.speed + 0.4 do
			for pl, r in party(e) do
				if hurt[pl] or r.Position.Y - mid.Y > Q.high then continue end
				if math.abs((r.Position - from):Dot(dir) - (now() - t0 - late(pl)) * Q.speed) < Q.wide / 2 + 0.6 then
					hurt[pl] = true
					Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
				end
			end
			RunService.Heartbeat:Wait()
		end
	end)
end

------------------------------------------------------------------ the fight, from beginning to end
local function over(e, f) -- beaten, or taken away with its floor
	fights[e] = nil
	for pl, was in f.dark or {} do if pl.Parent and pl:GetAttribute("Twist") == "dark" then pl:SetAttribute("Twist", was or nil) end end
	Combat.fx("groundoff", { model = e.model, run = e.runId })
	if not e.hum.Parent or e.hum.Health > 0 then return end
	say(e, "gone")
	if e.id == "blackking" and (e.backfires or 0) >= 3 then for pl in party(e) do Bonds.secret(pl, "reckoned") end end
end

task.spawn(function()
	while true do
		task.wait(0.2)
		local t = now()
		for e in Combat.enemies do
			if e.def.boss and not fights[e] and List.list[e.id] and not e.copyOf and not e.dummy then fights[e] = { saidT = t + 4.6, up = {} } end
		end
		for e, f in fights do
			if not Combat.enemies[e] or not e.alive then over(e, f) continue end
			if Combat.isAlly(e) then continue end
			local hp = e.hum.Health / e.hum.MaxHealth
			if not f.opened and t > f.saidT then f.opened = true say(e, "open") end
			if e.phase and not f.turned then
				f.turned = t
				task.delay(2.4, function() if e.alive then say(e, "turn") end end) -- once the page is down
			end
			if not f.last and hp < List.LAST and hp > 0 then f.last = true say(e, "last") end
			for pl, r in party(e) do
				local h = r.Parent and r.Parent:FindFirstChildOfClass("Humanoid")
				f.up[pl] = h and h.Health > 0 or nil
			end
			for pl in f.up do
				local c = pl.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if h and h.Health <= 0 then
					f.up[pl] = nil
					if t > (f.fellT or 0) then f.fellT = t + 12 say(e, "fell") end
				end
			end
			local ground = List.list[e.id].turn.ground
			if ground and (ground == "rim" and f.opened or f.turned and t - f.turned > 3) and not e.busy then GROUND[ground](e, f, t, hp)
			elseif ground == "rim" and f.rim then GROUND.rim(e, f, t, 1) end -- what is gone stays gone while he's busy
		end
	end
end)

return BossFights
