--[[ The session boons that do something at a certain moment (shared/Boons says what they promise and who gets them; the ones that are only a number
are summed by server/Data.mod). Combat calls the hooks below, like GodTier's, and knows none of the names; Runs calls beaten, tick and over.
A strife between players has no boons, so nothing here happens in one. Damage dealt here is marked `proc`: it never sets off another boon. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local List = require(Shared.Boons)
local Combat = require(script.Parent.Combat)
local Data = require(script.Parent.Data)
require(script.Parent.GodTier) -- its Combat.dodged comes first; the one below calls it

local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local Boons = {}
local now = os.clock
local CLOSE = 14 -- studs: what "close to you" means everywhere here

local function mine(st) -- what these boons remember about somebody, for one session
	local m = st.bn
	if not m then m = { roll = 0, casts = 0, hits = 0, rage = {}, hurtT = 0, voidT = 0 } st.bn = m end
	return m
end
local function near(pl, root, r) return Combat.enemiesNear(root.Position, r or CLOSE, pl) end
local function rush(pl, st, mult, dur) -- faster for a while, unless something already does better
	local b, t = st.buffs.speed, now()
	if b and b.untilT > t and b.mult >= mult then return end
	st.buffs.speed = { mult = mult, untilT = t + dur }
	local _, hum = Combat.rootOf(pl)
	if not hum then return end
	if not st.blocking then hum.WalkSpeed = Data.speed(pl) * mult end
	task.delay(dur, function()
		local still = st.buffs.speed
		if hum.Parent and not st.blocking and not (still and still.untilT > now()) then hum.WalkSpeed = Data.speed(pl) end
	end)
end
local function sooner(pl, st, slot, secs) -- an ability is ready earlier, and the player's own clock is told
	local t = now()
	if (st.cds[slot] or 0) <= t then return end
	st.cds[slot] = math.max(t, st.cds[slot] - secs)
	Net.FX:FireClient(pl, "cd", { slot = slot, cd = st.cds[slot] - t })
end
local function own(have) for id in have do local b = List.list[id] if b and b.who then return b end end end

------------------------------------------------------------------ a blow about to land: how hard, and is it a critical
function Combat.worth(pl, e, opts, st, mult, crit)
	if opts.proc or opts.echo or opts.flat or e.dummyImmune then return mult, crit end
	local have = Data.boons(pl)
	if next(have) == nil then return mult, crit end
	local m, t = mine(st), now()
	local full, up = e.hum.Health / e.hum.MaxHealth, 0 -- these add up among themselves, so that no pile of them runs away
	if have.opener and full > 0.9 then up += 0.35 * have.opener end
	if have.closer and full < 0.3 then up += 0.3 * have.closer end
	if have.climb then up += math.min(m.roll, 35) * 0.01 end
	local root, hum = Combat.rootOf(pl)
	if root and (have.crowd or have.duelist) then
		local n = #near(pl, root)
		if have.crowd then up += math.min(n * 0.07, 0.35) end
		if have.duelist and n == 1 then up += 0.3 end
	end
	if have.moneytalks then up += math.min((Data.tally(pl).grist or 0) / 6000, 0.35) end
	if have.as_blood and hum then up += 0.4 * (1 - hum.Health / hum.MaxHealth) end
	if have.as_hope and st.aspect >= 50 then up += 0.22 end
	if have.as_mind and (m.mindT or 0) > t then up += 0.5 end
	if have.as_rage then
		local n = 0
		for _, u in m.rage do if u > t then n += 1 end end
		up += math.min(n, 5) * 0.09
	end
	if (m.furyT or 0) > t then up += 0.25 end
	mult *= 1 + up
	if have.heavyhand then mult *= st.swing == "heavy" and 1.8 or st.swing == "light" and 0.75 or 1 end
	if m.after and st.swing ~= "ability" then -- the whole swing gets it, however many it hits
		m.afterT = m.afterT or t + 0.25
		if t <= m.afterT then mult *= 1.8 else m.after, m.afterT = nil, nil end
	end
	if have.as_void and t - math.max(m.hurtT, m.voidT) > 4 then
		m.voidT = t
		mult *= 2.5
		Combat.fx("mark", { model = e.model, dur = 0.6, color = "1E3A8A" })
	end
	if not crit then
		m.hits += 1
		if have.perfect and m.hits % 4 == 0 or have.as_light and t % 4 < 1 then crit, mult = true, mult * (1.5 + Data.mod(pl, "critMult")) end
	end
	return mult, crit
end

------------------------------------------------------------------ one that has landed
function Combat.struck(pl, e, dmg, crit, st)
	local have = Data.boons(pl)
	if next(have) == nil then return end
	local m = mine(st)
	m.roll += 1
	if crit and have.kindle and now() - (m.kindleT or 0) > 0.1 then
		m.kindleT = now()
		for slot = 1, 3 do sooner(pl, st, slot, 0.5) end
	end
	if have.as_heart and math.random() < 0.2 then
		Combat.fx("mark", { model = e.model, dur = 0.4, color = "C8287A" })
		task.delay(0.15, Combat.damageEnemy, e, dmg * 0.5, pl, { proc = true, flat = true })
	end
	if have.as_doom then
		local d = e.finePrint and e.finePrint[pl]
		if d then d.sum += dmg
		else
			d = { sum = dmg }
			e.finePrint = e.finePrint or {}
			e.finePrint[pl] = d
			task.delay(4, function()
				e.finePrint[pl] = nil
				if not e.alive or not e.root.Parent or not pl.Parent then return end
				Combat.fx("burst", { pos = e.root.Position, radius = 5, color = "2E6A2E" })
				Combat.damageEnemy(e, d.sum * 0.25, pl, { proc = true, flat = true })
			end)
		end
	end
	if have.nightshift then
		local _, hum = Combat.rootOf(pl)
		if hum and hum.Health < hum.MaxHealth * 0.4 then hum.Health = math.min(hum.MaxHealth, hum.Health + dmg * 0.15) end
	end
end

------------------------------------------------------------------ somebody beaten (Runs tells it, whatever beat them)
function Boons.beaten(pl, e)
	local have, st = Data.boons(pl), Combat.state(pl)
	if next(have) == nil then return end
	local m, root = mine(st), Combat.rootOf(pl)
	if have.potluck and root then
		for _, o in Combat.playersNear(root.Position, 40) do
			local _, h = Combat.rootOf(o)
			if h and Combat.sameSide(pl, o) then h.Health = math.min(h.MaxHealth, h.Health + 4 * have.potluck) end
		end
	end
	if have.as_rage then
		table.insert(m.rage, now() + 6)
		if #m.rage > 5 then table.remove(m.rage, 1) end
	end
	local b = own(have)
	if b and b.also == "quick" then sooner(pl, st, b.slot, 1.5) end
end

------------------------------------------------------------------ an ability used
local ALSO = {}
function ALSO.crit(pl, st) if not (st.luck and st.luck.hits > 0) then st.luck = { hits = 1, mult = 1.75 } end end
function ALSO.vial(pl) Combat.fill(pl, 10) end
function ALSO.rush(pl, st) rush(pl, st, 1.35, 3) end
function ALSO.guard(pl, st) mine(st).guardT = now() + 3 Combat.fx("aura", { char = pl.Character, color = "9FD8FF", dur = 3 }) end
function ALSO.heal(pl, st, root, hum) hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.06) Combat.fx("heal", { char = pl.Character }) end
function ALSO.burst(pl, st, root, hum, color)
	task.delay(0.3, function()
		if not root.Parent then return end
		Combat.fx("burst", { pos = root.Position, radius = CLOSE, color = color })
		for _, e in near(pl, root) do Combat.damageEnemy(e, 30, pl, { proc = true, knock = 25, dir = e.root.Position - root.Position }) end
	end)
end
function ALSO.fury(pl, st) mine(st).furyT = now() + 4 Combat.fx("aura", { char = pl.Character, color = "FF5A3C", dur = 4 }) end
function ALSO.stun(pl, st, root) for _, e in near(pl, root) do Combat.damageEnemy(e, 4, pl, { proc = true, stun = 1 }) end end

function Combat.casted(pl, st, root, slot, a, color)
	local have = Data.boons(pl)
	local _, hum = Combat.rootOf(pl)
	if next(have) == nil or not hum then return end
	local m = mine(st)
	if have.afterword then m.after, m.afterT = true, nil end
	local b = own(have)
	if b and b.slot == slot and ALSO[b.also] then ALSO[b.also](pl, st, root, hum, color) end
	if have.as_breath then
		rush(pl, st, 1.25, 3)
		for _, e in near(pl, root) do
			if not e.def.boss then e.root.AssemblyLinearVelocity = ((e.root.Position - root.Position) * FLAT + V(0, 0, 0.01)).Unit * 45 + V(0, 16, 0) end
		end
	end
	if have.as_space then
		Combat.fx("burst", { pos = root.Position, radius = 24, color = "3A3A44" })
		for _, e in near(pl, root, 24) do
			local d = (root.Position - e.root.Position) * FLAT
			if not e.def.boss and d.Magnitude > 5 then e.root.AssemblyLinearVelocity = d.Unit * math.min(d.Magnitude * 2.4, 55) + V(0, 10, 0) end
		end
	end
	if a.ult then return end -- what follows is about recharging, and an ultimate has no clock
	if have.as_time then
		m.casts += 1
		if m.casts % 4 == 0 then for s = 1, 3 do if s ~= slot then sooner(pl, st, s, 99) end end end
	end
	if have.speeddial and math.random() < 0.25 then sooner(pl, st, slot, 99) end
end

------------------------------------------------------------------ keeping out of the way, and failing to
local Before = Combat.dodged -- GodTier's
function Combat.dodged(pl, st, root)
	if Before then Before(pl, st, root) end
	if Data.boons(pl).twoplaces then
		local at = root.Position
		Combat.fx("trail", { from = at, to = at + V(0, 5, 0), color = "9FD8FF" })
		task.delay(0.6, function()
			Combat.fx("burst", { pos = at, radius = 12, color = "9FD8FF" })
			for _, e in Combat.enemiesNear(at, 12, pl) do Combat.damageEnemy(e, 45, pl, { proc = true, knock = 30, dir = e.root.Position - at }) end
		end)
	end
end
function Combat.evaded(pl, st) if Data.boons(pl).as_mind then mine(st).mindT = now() + 3 end end -- it would have hit
function Combat.soften(pl, st) return st.bn and (st.bn.guardT or 0) > now() and 0.65 or 1 end -- what of a hit gets through
function Combat.stung(pl, st, root, amount) -- hurt, by this much
	local have = Data.boons(pl)
	if next(have) == nil then return end
	local m = mine(st)
	m.hurtT, m.roll = now(), 0
	local dmg = (have.briar and 20 * have.briar or 0) + (have.immovable and st.blocking and amount * 3 or 0)
	if dmg <= 0 or now() - (m.briarT or 0) < 0.3 then return end
	m.briarT = now()
	Combat.fx("burst", { pos = root.Position, radius = CLOSE, color = "3E9A1E" })
	for _, e in near(pl, root) do Combat.damageEnemy(e, dmg, pl, { proc = true, knock = 20, dir = e.root.Position - root.Position }) end
end

------------------------------------------------------------------ as time goes by (Runs, twice a second or so), and the end of it
function Boons.tick(pl, gateOpen)
	local have = Data.boons(pl)
	if not (have.as_life or have.borrowed) then return end
	local st = Combat.state(pl)
	local m, t = mine(st), now()
	local dt = math.min(t - (m.tickT or t), 1)
	if m.tickT and dt < 0.5 then return end
	m.tickT = t
	local _, hum = Combat.rootOf(pl)
	if not hum then return end
	if have.as_life and t - m.hurtT > 4 then hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.01 * dt) end
	if have.borrowed and not gateOpen and hum.Health > hum.MaxHealth * 0.2 then -- a body mends 1% a second by itself: this has to beat that
		hum.Health = math.max(hum.MaxHealth * 0.2, hum.Health - hum.MaxHealth * 0.025 * dt)
	end
end
function Boons.over(pl) Combat.state(pl).bn = nil end

return Boons
