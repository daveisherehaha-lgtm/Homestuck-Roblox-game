--[[ Server-authoritative combat. Clients only send intent (kind, aim, slot); every cooldown, hit,
damage number and currency-relevant kill is decided here. Players in a Strife match (server/Pvp) are also entered in
Combat.enemies as `pvp` targets; Combat.foe decides who may hit whom, so attacks only reach rivals in the same match. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Strikes = require(Shared.Strikes)
local Duels = require(Shared.Duels) -- the rules between players
local Data = require(script.Parent.Data)

local Combat = {}
Combat.enemies = {} -- [enemy] = true; populated by Enemies
Combat.damageHooks = {} -- function(player, amount, hum) -> amount
Combat.enemyFolder = Instance.new("Folder")
Combat.enemyFolder.Name = "Enemies"
Combat.enemyFolder.Parent = workspace

local V = Vector3.new
local states = {}

function Combat.state(player)
	local s = states[player]
	if not s then
		s = { lastLight = 0, combo = 0, lastHeavy = 0, lastDodge = 0, iframe = 0, cds = {}, buffs = {}, aspect = 0,
			sentAspect = -1, hist = {}, blocking = false }
		states[player] = s
	end
	return s
end
function Combat.reset(player)
	states[player] = nil
end

local function now() return os.clock() end
local function rootOf(player)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return r, h end
	return nil
end
Combat.rootOf = rootOf

local function buff(st, stat)
	local b = st.buffs[stat]
	return (b and b.untilT > now()) and b.mult or (stat == "lifesteal" and 0 or 1)
end

local function pushAspect(player, st)
	local a = math.floor(st.aspect)
	if math.abs(a - st.sentAspect) >= 3 or (a >= 100 and st.sentAspect < 100) or (a == 0 and st.sentAspect ~= 0) then
		st.sentAspect = a
		Net.State:FireClient(player, "aspect", a)
	end
end
function Combat.devFill(player) -- Studio only (Main's dev "ult"): a full Aspect vial, to test ultimates
	local st = Combat.state(player)
	st.aspect = 100
	pushAspect(player, st)
end

-- What a hit puts in the vial. It went by the damage alone, so somebody strong (damage grows with every rung, boon and upgrade) had their ultimate back
-- three seconds after the last one, and the fight was mostly cutscenes. Now it runs in at a pace: a good start for hitting many at once, then so much a
-- second. rate: 1, and more with the boons and upgrades that fill it faster.
local FLOW, POOL = 5.5, 16 -- a second, and at once: from empty, about 15 s of hitting without a pause
local function gain(st, n, rate)
	local t = now()
	local pool = math.min(POOL, (st.pool or POOL) + (t - (st.poolT or t)) * FLOW)
	local got = math.min(n, pool)
	st.pool, st.poolT = pool - got, t
	st.aspect = math.min(100, st.aspect + got * rate)
end
function Combat.fill(player, n) -- some of an Aspect Vial
	local st = Combat.state(player)
	if (st.ultLock or 0) > now() then return end
	st.aspect = math.min(100, st.aspect + n)
	pushAspect(player, st)
end

local function segDist(a, b, p)
	local ab = b - a
	local t = ab.Magnitude > 0 and math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1) or 0
	return (a + ab * t - p).Magnitude
end

-- Effects only go to players close enough to see them (other sessions are thousands of studs away).
local FX_RANGE = 300
function Combat.fx(kind, d)
	local pos = d.pos or d.from
		or (d.char and d.char.Parent and d.char:GetPivot().Position)
		or (d.model and d.model.Parent and d.model:GetPivot().Position)
		or (d.player and d.player.Character and d.player.Character:GetPivot().Position)
	if not pos then return end
	for _, pl in Players:GetPlayers() do
		local c = pl.Character
		if c and (c:GetPivot().Position - pos).Magnitude < FX_RANGE then Net.FX:FireClient(pl, kind, d) end
	end
end

local function isAlly(e)
	return e.allyOf ~= nil and e.allyUntil > now()
end
Combat.isAlly = isAlly

-- May `by` (a player, or nil for underlings, companions and meteors) hit target `e`? Rivals only count inside one match.
local function foe(e, by)
	if e.pvp then
		return by ~= nil and by ~= e.player and by:GetAttribute("Match") == e.match and by:GetAttribute("Team") ~= e.team
	end
	return not isAlly(e)
end
Combat.foe = foe

-- Players on one side: everyone outside a match, teammates inside one. Buffs and heals only reach these.
function Combat.sameSide(a, b)
	local m = a:GetAttribute("Match")
	return a == b or (m == b:GetAttribute("Match") and (m == nil or a:GetAttribute("Team") == b:GetAttribute("Team")))
end

function Combat.enemiesNear(pos, r, by)
	local out = {}
	for e in Combat.enemies do
		if e.alive and foe(e, by) and (e.root.Position - pos).Magnitude <= r + e.radius then
			table.insert(out, e)
		end
	end
	return out
end

function Combat.playersNear(pos, r)
	local out = {}
	for _, pl in Players:GetPlayers() do
		local root = rootOf(pl)
		if root and (root.Position - pos).Magnitude <= r then table.insert(out, pl) end
	end
	return out
end

local function markCombat(player)
	player:SetAttribute("CombatT", workspace:GetServerTimeNow())
end

------------------------------------------------------------------ damage
-- How hard a hit looks (client/Creatures.flinch): 1 a light one, 2 a heavy one. A style says so itself; anything else goes by its knock.
local function weightOf(opts)
	local k = opts.knock or 0
	return opts.weight or (k >= 50 and 2 or k >= 30 and 1.5 or 1)
end

-- A rival's hit in a Strife match. No rung, upgrades, boons or crits: both sides fight on the same numbers.
-- Duels.even brings the characters' plain attacks closer together, and Duels.fair (in Combat.cast) every ability.
local function answered(st) -- Terezi was waiting for this one (SPECIAL.guard)
	local g = st.guard
	if not g or g.untilT < now() then return false end
	g.answer()
	return true
end
local function bail(player, st) -- Latula, knocked off her streak
	if (st.score or 0) == 0 then return end
	st.score = 0
	Combat.fx("kit", { char = player.Character, act = "bail" })
end
local function pvpHit(e, amount, attacker, opts)
	local victim, t = e.player, now()
	if e.model:FindFirstChildOfClass("ForceField") then return end
	local vs = Combat.state(victim)
	if vs.iframe <= t and not opts.burn and answered(vs) then return end -- an ember still burning isn't an attack to answer
	if vs.iframe > t then
		Net.FX:FireClient(victim, "toast", { text = "DODGED", color = "9FD8FF", small = true })
		return
	end
	local dmg = amount * Duels.SCALE * ((e.mark and e.mark.untilT > t) and e.mark.mult or 1)
	if attacker then
		local as = Combat.state(attacker)
		dmg *= math.min(buff(as, "dmg") * buff(as, "frosted"), Duels.MULT) * buff(as, "sapped")
		dmg *= Duels.even[attacker.Character and attacker.Character:GetAttribute("CharId")] or 1
		if as.luck and as.luck.hits > 0 and not opts.echo then -- no crits, but luck is still luck
			dmg *= math.min(as.luck.mult, Duels.MULT)
			as.luck.hits -= 1
		end
	end
	if vs.blocking then dmg *= 0.3 end
	dmg = math.max(1, math.floor(dmg * buff(vs, "def") + 0.5))
	local real = math.min(dmg, math.ceil(e.hum.Health))
	e.lastAttacker = attacker or e.lastAttacker
	e.hum:TakeDamage(dmg)
	if opts.stun and t >= (vs.stunFree or 0) then -- and then a moment to get away before another can take
		vs.stunUntil = t + math.min(opts.stun * 0.5, Duels.STUN)
		vs.stunFree = vs.stunUntil + Duels.STUN_FREE
	end
	markCombat(victim)
	victim:SetAttribute("HitT", workspace:GetServerTimeNow())
	bail(victim, vs)
	vs.aspect = math.min(100, vs.aspect + real * 0.2)
	pushAspect(victim, vs)
	Net.FX:FireClient(victim, "phit", { n = real, blocked = vs.blocking })
	Combat.fx("hit", { pos = e.root.Position, n = real, model = e.model, by = attacker, melee = opts.melee, weight = weightOf(opts), dir = opts.dir })
	if Combat.onHurt then Combat.onHurt(victim, real, e.hum) end
	if not attacker then return end
	Data.tally(attacker, "dmg", real)
	local st = Combat.state(attacker)
	if (st.ultLock or 0) < t then
		gain(st, real * 0.35, 1)
		pushAspect(attacker, st)
	end
	markCombat(attacker)
	local ls = buff(st, "lifesteal")
	local _, h = rootOf(attacker)
	if ls > 0 and h then h.Health = math.min(h.MaxHealth, h.Health + real * ls) end
end

-- Clover (server/Enemies leaves): a big blow happens to miss him, and that costs him a leaf. One swing, however many times it hits, costs one.
local function lucky(e, amount)
	local L, t = e.def.luck, now()
	if amount < L.big or e.stunUntil > t then return false end
	if e.luckT and t - e.luckT < 0.3 then return true end
	if e.leaves < 1 then return false end
	e.leaves, e.luckT = e.leaves - 1, t
	if e.leaves == 0 then e.leavesBack = t + L.back end
	Combat.fx("lucky", { model = e.model, n = e.leaves })
	return true
end

function Combat.damageEnemy(e, amount, attacker, opts)
	if not e.alive or e.dummyImmune or e.hum.Health <= 0 then return end
	opts = opts or {}
	if e.pvp then return pvpHit(e, amount, attacker, opts) end
	if e.leaves and lucky(e, amount) then return end
	if e.def.effigy then -- what happens to it happens to whoever it is of
		e.tornT = now()
		Combat.fx("torn", { model = e.model, pos = e.root.Position })
		if e.copyOf and e.copyOf.alive then Combat.damageEnemy(e.copyOf, amount * e.def.effigy, attacker, opts) end
		return
	end
	if e.def.late and not opts.late then -- Doze: it gets to him when it gets to him
		local later = table.clone(opts)
		later.late = true
		Combat.fx("late", { model = e.model, dur = e.def.late })
		task.delay(e.def.late, function()
			if e.model.Parent then Combat.damageEnemy(e, amount, attacker and attacker.Parent and attacker or nil, later) end
		end)
		return
	end
	local t = now()
	local mult, crit, lucky = 1, false, false
	local stunned = e.stunUntil > t
	if e.mark and e.mark.untilT > t then mult *= e.mark.mult end
	if e.shrinkUntil and e.shrinkUntil > t then mult *= 1.5 end
	local st = attacker and Combat.state(attacker)
	local mod = function(key) return attacker and Data.mod(attacker, key) or 0 end
	if st and not opts.flat then -- flat: a share of damage already dealt (server/Boons)
		mult *= (1 + (Data.rung(attacker) - 1) * 0.04) * buff(st, "dmg") * (1 + mod("dmg"))
		if st.luck and st.luck.hits > 0 and not opts.echo then -- an echo is too small to spend luck on
			crit, lucky, mult = true, true, mult * (st.luck.mult + mod("critMult"))
			st.luck.hits -= 1
		elseif math.random() < 0.1 + mod("crit") then
			crit, mult = true, mult * (1.5 + mod("critMult"))
		end
		if Combat.worth then mult, crit = Combat.worth(attacker, e, opts, st, mult, crit) end -- set by server/Boons, like struck, casted, evaded, soften and stung
		if Combat.gift then mult, crit = Combat.gift(attacker, e, opts, st, mult, crit) end -- set by GodTier, like beaten, dodged and rise below
	end
	local dmg = math.max(1, math.floor(amount * mult + 0.5))
	if e.minHp then dmg = math.min(dmg, math.max(0, math.floor(e.hum.Health - e.minHp))) end -- server/Story: Snowman yields, never dies
	e.lastAttacker = attacker or e.lastAttacker
	if attacker then
		local real = math.min(dmg, math.ceil(e.hum.Health)) -- overkill does not count
		Data.tally(attacker, "dmg", real)
		if not e.dummy then
			Data.bump(attacker, "dmg", real)
			if crit then Data.bump(attacker, "crits") end
		end
	end
	local tie = e.ship
	if tie and not opts.shipped then -- Meulin's string: what one of them feels, so does the other
		if tie.untilT > t and tie.with.alive and tie.with.root.Parent and foe(tie.with, tie.by) then
			task.defer(Combat.damageEnemy, tie.with, amount * tie.share, attacker, { weight = 0.5, proc = true, echo = true, shipped = true })
		else e.ship = nil end
	end
	local up = e.hum.Health > 0
	local r = attacker and rootOf(attacker)
	e.blow = { by = attacker, dir = opts.dir or r and e.root.Position - r.Position or nil, w = not opts.echo and weightOf(opts) or nil, crit = crit } -- if it is the last one, it is what sends them flying (client/FX H.death)
	e.hum:TakeDamage(dmg)
	if st and Combat.landed then -- set by server/Mastery
		Combat.landed(attacker, e, dmg, opts, st, { fell = up and e.hum.Health <= 0, lucky = lucky, stunned = stunned, mark = e.mark and e.mark.untilT > t and e.mark.by or nil })
	end
	Combat.fx("hit", { pos = e.root.Position, n = dmg, crit = crit, model = e.model, by = attacker, melee = opts.melee, weight = weightOf(opts), dir = opts.dir })
	if attacker and not opts.proc then
		if Combat.struck then Combat.struck(attacker, e, dmg, crit, st) end
		Combat.procs(e, dmg, attacker, mod)
	end
	if opts.knock and not e.def.boss then
		local dir = opts.dir or (attacker and attacker.Character and (e.root.Position - attacker.Character:GetPivot().Position)) or V(0, 0, 0)
		if dir.Magnitude > 0.01 then dir = dir.Unit end
		e.root.AssemblyLinearVelocity = dir * opts.knock + V(0, opts.knock * 0.4, 0)
	end
	if opts.stun then e.stunUntil = math.max(e.stunUntil, t + opts.stun * (e.def.boss and 0.35 or 1)) end
	if st then
		if (st.ultLock or 0) < t then
			gain(st, dmg * 0.35, 1 + mod("aspect"))
			pushAspect(attacker, st)
		end
		markCombat(attacker)
		local ls = buff(st, "lifesteal") + mod("lifesteal")
		local _, h = rootOf(attacker)
		if ls > 0 and h then h.Health = math.min(h.MaxHealth, h.Health + dmg * ls) end
	end
end

-- Boon effects that trigger on a hit. Their own damage is marked `proc`, so they never trigger each other.
local function ignite(e, attacker, ember)
	if (e.burnUntil or 0) >= now() or e.hum.Health <= 0 then return end
	e.burnUntil = now() + 2.1
	Combat.fx("mark", { model = e.model, dur = 2, color = "FF7A1F" })
	task.spawn(function()
		for _ = 1, 3 do
			task.wait(0.65)
			Combat.damageEnemy(e, 6 * ember, attacker, { proc = true })
		end
	end)
end
function Combat.procs(e, dmg, attacker, mod)
	local at = e.root.Position
	local have, ember = Data.boons(attacker), mod("ember")
	if e.hum.Health <= 0 then
		local _, h = rootOf(attacker)
		if h and not e.dummy then h.Health = math.min(h.MaxHealth, h.Health + mod("siphon")) end
		if Combat.beaten then Combat.beaten(attacker, e) end
		local blast = mod("blast")
		if blast > 0 then
			Combat.fx("burst", { pos = at, radius = 11, color = "FF7A1F" })
			for _, o in Combat.enemiesNear(at, 11, attacker) do
				if o ~= e then
					Combat.damageEnemy(o, 22 * blast * (have.chain and 2 or 1), attacker, { proc = true, knock = 30, dir = o.root.Position - at })
					if have.chain then ignite(o, attacker, ember) end
				end
			end
		end
	end
	if math.random() < mod("arc") then
		for _, o in Combat.enemiesNear(at, 18, attacker) do
			if o ~= e then
				Combat.fx("bolt", { from = at, to = o.root.Position, color = "9FD8FF" })
				Combat.damageEnemy(o, dmg * 0.5, attacker, { proc = true })
				if have.wildfire then ignite(o, attacker, ember) end
				break
			end
		end
	end
	if ember > 0 then ignite(e, attacker, ember) end
end

function Combat.damagePlayer(player, amount, from) -- from: where it came from, if whoever is hurt should be shown (client/FX H.phit)
	local root, hum = rootOf(player)
	if not root or player:GetAttribute("Visit") or player:GetAttribute("Won") then return end
	local st = Combat.state(player)
	local feat = Combat.onFeat -- set by Research
	if st.iframe > now() then
		if feat then feat(player, "dodge", 1) end
		if Combat.evaded then Combat.evaded(player, st) end
		Net.FX:FireClient(player, "toast", { text = "DODGED", color = "9FD8FF", small = true })
		return
	end
	if answered(st) then return end
	if st.blocking and Data.mod(player, "noblock") <= 0 then amount *= 0.3 end
	amount *= buff(st, "def") * (1 - math.min(Data.mod(player, "armor"), 0.5)) * (Combat.soften and Combat.soften(player, st) or 1)
	for _, hook in Combat.damageHooks do amount = hook(player, amount, hum) end
	amount = math.floor(amount + 0.5)
	if amount <= 0 then return end
	if amount >= hum.Health and Data.mod(player, "dawn") > 0 and not st.dawnUsed then
		st.dawnUsed, st.iframe = true, now() + 1.5 -- Runs gives it back on every new floor
		hum.Health = hum.MaxHealth * 0.4
		Combat.fx("burst", { pos = root.Position, radius = 14, color = "FFC94D" })
		Data.toast(player, "SECOND DAWN: not yet.", "F2A400")
		return
	end
	if amount >= hum.Health and Combat.rise and Combat.rise(player, st, root, hum) then return end
	local before = hum.Health
	hum:TakeDamage(amount)
	markCombat(player)
	if Combat.onHurt then Combat.onHurt(player, amount, hum) end -- set by Pester
	if Combat.stung and hum.Health < before then Combat.stung(player, st, root, amount) end
	if feat then
		if hum.Health < before then feat(player, "hurt", amount) end -- not while a spawn shield is up
		if st.blocking then feat(player, "block", 1) end
	end
	player:SetAttribute("HitT", workspace:GetServerTimeNow())
	bail(player, st)
	st.aspect = math.min(100, st.aspect + amount * 0.2)
	pushAspect(player, st)
	Net.FX:FireClient(player, "phit", { n = amount, blocked = st.blocking, from = from, share = amount / hum.MaxHealth })
	return amount -- nil if it didn't land
end

------------------------------------------------------------------ projectiles
-- A shot into Crowbar's guard (server/Enemies guard) goes back to whoever fired it, slow enough to see coming. Nobody to send it to: it just drops.
local function parry(e, s, pos)
	Combat.fx("parry", { model = e.model, pos = pos })
	local r = s.owner and rootOf(s.owner)
	local d = r and r.Position - pos
	if not d or d.Magnitude < 0.5 then return end
	Combat.projectile({ from = pos, dir = d.Unit, speed = math.min(s.speed, 75), range = d.Magnitude + 25, radius = 1.2, color = s.color, look = s.look,
		enemy = true, dmg = e.def.dmg * e.def.guard.dmg * e.dmgScale })
end
local projId = 0
local walls = RaycastParams.new()
walls.FilterType, walls.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
function Combat.projectile(s)
	projId += 1
	local id = projId
	Combat.fx("proj", { id = id, from = s.from, dir = s.dir, speed = s.speed, range = s.range,
		radius = s.radius, color = s.color, bullet = s.bullet, char = s.char, left = s.left, look = s.look })
	task.spawn(function()
		local pos, traveled, hit, done = s.from, 0, s.hit or {}, false -- hit: shared by a volley, so all of it together hurts anyone once
		while traveled < s.range and not done do
			local dt = RunService.Heartbeat:Wait()
			local step = math.min(s.speed * dt, s.range - traveled)
			local nextPos = pos + s.dir * step
			if s.solid then -- an underling's shot stops at a wall, so standing behind something helps
				local skip = { workspace:FindFirstChild("Enemies") }
				for _, pl in Players:GetPlayers() do if pl.Character then table.insert(skip, pl.Character) end end
				walls.FilterDescendantsInstances = skip
				local wall = workspace:Raycast(pos, nextPos - pos, walls)
				if wall then nextPos, done = wall.Position, true end
			end
			if s.enemy then
				for _, pl in Players:GetPlayers() do
					local r = rootOf(pl)
					if r and not hit[pl] and segDist(pos, nextPos, r.Position) <= s.radius + 1.5 then
						hit[pl] = true
						Combat.damagePlayer(pl, s.dmg, r.Position - s.dir * 20)
						done = not s.pierce
					end
				end
			else
				for e in Combat.enemies do
					if e.alive and not hit[e] and foe(e, s.owner) and segDist(pos, nextPos, e.root.Position) <= s.radius + e.radius then
						hit[e] = true
						if e.guardUntil and e.guardUntil > now() then parry(e, s, nextPos) done = true break end
						local far = s.far and 1 + s.far.up * math.clamp((traveled + step - s.far.at) / (s.far.to - s.far.at), 0, 1) or 1
						Combat.damageEnemy(e, s.dmg * far + (s.more and s.more(e, traveled) or 0), s.owner, { knock = s.knock, stun = s.stun, weight = s.weight, dir = s.push or s.dir, by = s.by })
						if not s.pierce then done = true break end
					end
				end
			end
			pos, traveled = nextPos, traveled + step
		end
		Combat.fx("projend", { id = id, pos = pos })
	end)
end

function Combat.meteor(pos)
	Combat.fx("meteor", { pos = pos, delay = 1.4 })
	task.delay(1.4, function()
		for _, pl in Combat.playersNear(pos, 9) do Combat.damagePlayer(pl, 30) end
		for _, e in Combat.enemiesNear(pos, 9) do Combat.damageEnemy(e, 80, nil, { knock = 40 }) end
	end)
end

------------------------------------------------------------------ abilities
local function party(ctx, a)
	if not a.party then return { ctx.player } end
	local out = {}
	for _, pl in Combat.playersNear(ctx.root.Position, a.radius or 40) do
		if Combat.sameSide(ctx.player, pl) then table.insert(out, pl) end
	end
	return out
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function cure(ctx, hum, n) -- an ability gives somebody health back
	local was = hum.Health
	hum.Health = math.min(hum.MaxHealth, was + n)
	if Combat.cured then Combat.cured(ctx.player, ctx.by, hum.Health - was) end
end

local K = {}
function K.aoe(ctx, a)
	for i = 1, a.hits or 1 do
		if not ctx.root.Parent then return end
		local center = a.front and (ctx.root.Position + ctx.aim * a.radius * 0.7) or ctx.root.Position
		Combat.fx("burst", { pos = center, radius = a.radius, color = ctx.color })
		for _, e in Combat.enemiesNear(center, a.radius, ctx.player) do
			local m = 1
			if a.execute then m = 1 + a.execute * (1 - e.hum.Health / e.hum.MaxHealth) end
			Combat.damageEnemy(e, a.dmg * m, ctx.player, { knock = a.knock, stun = a.stun, by = ctx.by })
		end
		if (a.hits or 1) > 1 then task.wait(0.12) end
	end
end

function K.projectile(ctx, a)
	local count, spread = a.count or 1, math.rad(a.spread or 0)
	for i = 1, count do
		local ang = 0
		if (a.spread or 0) >= 360 then
			ang = (i - 1) / count * math.pi * 2
		elseif count > 1 then
			ang = -spread / 2 + spread * (i - 1) / (count - 1)
		end
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, ang):VectorToWorldSpace(ctx.aim)
		Combat.projectile({ from = ctx.root.Position + V(0, 1, 0) + dir * 2, dir = dir, speed = a.speed, range = a.range,
			radius = a.radius, pierce = a.pierce, owner = ctx.player, knock = a.knock, by = ctx.by,
			color = a.colors and a.colors[(i - 1) % #a.colors + 1] or ctx.color,
			dmg = a.dice and a.dmg * (type(a.dice) == "table" and math.random(a.dice[1], a.dice[2]) or math.random(1, 8)) or a.dmg })
	end
end

function K.dash(ctx, a)
	local from = ctx.root.Position
	local to = from + ctx.aim * a.dist
	ctx.st.iframe = now() + 0.3
	Net.FX:FireClient(ctx.player, "dash", { dir = ctx.aim, dist = a.dist })
	Combat.fx("trail", { from = from, to = to, color = ctx.color })
	task.wait(0.12)
	for e in Combat.enemies do
		if e.alive and foe(e, ctx.player) and segDist(from, to, e.root.Position) <= a.width / 2 + e.radius then
			Combat.damageEnemy(e, a.dmg, ctx.player, { knock = a.knock or 20, dir = ctx.aim, by = ctx.by })
		end
	end
end

function K.teleport(ctx, a)
	rayParams.FilterDescendantsInstances = { ctx.char, Combat.enemyFolder }
	for _, d in { a.dist, a.dist * 0.6, a.dist * 0.3 } do
		local p = ctx.root.Position + ctx.aim * d
		local hit = workspace:Raycast(p + V(0, 30, 0), V(0, -80, 0), rayParams)
		if hit and hit.Position.Y - ctx.root.Position.Y < 12 then -- not onto the top of a tree
			local target = hit.Position + V(0, 3, 0)
			Combat.fx("blink", { pos = ctx.root.Position, color = ctx.color })
			ctx.char:PivotTo(CFrame.lookAt(target, target + ctx.aim))
			Combat.fx("blink", { pos = target, color = ctx.color })
			return
		end
	end
end

function Combat.before(player, secs) -- { t, pos, hp }: this player that many seconds ago, as near as is known (nil just after a teleport)
	local target, best = now() - secs, nil
	for _, h in Combat.state(player).hist do
		if not best or math.abs(h.t - target) < math.abs(best.t - target) then best = h end
	end
	return best
end
function K.rewind(ctx, a)
	local best = Combat.before(ctx.player, a.window)
	if not best then return end
	local _, hum = rootOf(ctx.player)
	Combat.fx("rewind", { from = ctx.root.Position, to = best.pos, color = ctx.color })
	ctx.char:PivotTo(CFrame.new(best.pos) * ctx.root.CFrame.Rotation)
	if hum then
		if Combat.undone and best.hp > hum.Health then Combat.undone(ctx.player, ctx.by, best.hp - hum.Health) end -- set by server/Mastery, like cured and casting
		hum.Health = math.max(hum.Health, best.hp)
	end
end

function K.buff(ctx, a)
	for _, pl in party(ctx, a) do
		local s = Combat.state(pl)
		s.buffs[a.stat] = { mult = a.mult, untilT = now() + a.dur, by = ctx.player }
		local _, hum = rootOf(pl)
		if a.stat == "speed" and hum then
			hum.WalkSpeed = Data.speed(pl) * a.mult
			task.delay(a.dur, function()
				if hum.Parent and not s.blocking then hum.WalkSpeed = Data.speed(pl) end
			end)
		end
		Combat.fx("aura", { char = pl.Character, color = ctx.color, dur = a.dur })
	end
end

function K.heal(ctx, a)
	for _, pl in party(ctx, a) do
		local _, hum = rootOf(pl)
		if hum then
			cure(ctx, hum, hum.MaxHealth * a.pct)
			Combat.fx("heal", { char = pl.Character })
		end
	end
end

function K.mark(ctx, a)
	for _, e in Combat.enemiesNear(ctx.root.Position, a.radius, ctx.player) do
		e.mark = { mult = a.mult, untilT = now() + a.dur, by = ctx.player }
		Combat.fx("mark", { model = e.model, dur = a.dur, color = ctx.color })
	end
end

function K.luck(ctx, a)
	for _, pl in party(ctx, a) do
		Combat.state(pl).luck = { hits = a.hits, mult = a.mult }
		Combat.fx("aura", { char = pl.Character, color = "FFC94D", dur = 4 })
	end
end

function K.clones(ctx, a)
	Combat.fx("clones", { char = ctx.char, count = a.count, dur = a.dur, color = ctx.color })
	local t0 = now()
	while now() - t0 < a.dur and ctx.root.Parent do
		for i = 1, a.count do
			local ang = i / a.count * math.pi * 2 -- same ring the client draws
			local p = ctx.root.Position + V(math.cos(ang) * 5, 0, math.sin(ang) * 5)
			for _, e in Combat.enemiesNear(p, a.radius, ctx.player) do Combat.damageEnemy(e, a.dmg, ctx.player, { by = ctx.by }) end
		end
		task.wait(a.interval)
	end
end

function K.pull(ctx, a)
	local c = ctx.root.Position + ctx.aim * 10
	Combat.fx("vortex", { pos = c, radius = a.radius, color = ctx.color, dur = 1 })
	local victims = Combat.enemiesNear(c, a.radius, ctx.player)
	for _, e in victims do e.stunUntil = math.max(e.stunUntil, now() + a.stun + 1) end
	for _ = 1, 10 do
		for _, e in victims do
			if e.alive and not e.def.boss then e.root.AssemblyLinearVelocity = (c - e.root.Position) * 4 end
		end
		task.wait(0.08)
	end
	Combat.fx("burst", { pos = c, radius = a.radius * 0.6, color = ctx.color })
	for _, e in victims do Combat.damageEnemy(e, a.dmg, ctx.player, { knock = 70, dir = Vector3.yAxis, by = ctx.by }) end
end

local function sap(ctx, e, dur) -- a rival can't be steered or shrunk: their blows lose their strength for a while instead
	Combat.state(e.player).buffs.sapped = { mult = Duels.SAP, untilT = now() + math.min(dur, Duels.SAP_FOR) }
	Net.FX:FireClient(e.player, "toast", { text = "YOUR BLOWS ARE WEAKENED", color = ctx.color, small = true })
	Combat.fx("mark", { model = e.model, dur = math.min(dur, Duels.SAP_FOR), color = ctx.color })
end
function K.mindcontrol(ctx, a)
	local best, bd = nil, a.range
	if ctx.player:GetAttribute("Match") then
		for _, e in Combat.enemiesNear(ctx.root.Position, a.range, ctx.player) do
			local d = (e.root.Position - ctx.root.Position).Magnitude
			if d < bd then best, bd = e, d end
		end
		if best and Combat.state(best.player).iframe <= now() then sap(ctx, best, a.dur) end
		return
	end
	for _, e in Combat.enemiesNear(ctx.root.Position, a.range, ctx.player) do
		local d = (e.root.Position - ctx.root.Position).Magnitude
		if not e.def.boss and not e.dummy and d < bd then best, bd = e, d end
	end
	if not best then return end
	best.allyOf, best.allyUntil = ctx.player, now() + a.dur
	best.model:SetAttribute("AllyT", workspace:GetServerTimeNow() + a.dur) -- client/Aim leaves them be
	Combat.fx("mark", { model = best.model, dur = a.dur, color = ctx.color, ally = true })
end

function K.shrink(ctx, a)
	for _, e in Combat.enemiesNear(ctx.root.Position, a.radius, ctx.player) do
		if e.pvp then
			if Combat.state(e.player).iframe <= now() then sap(ctx, e, a.dur) end
			continue
		end
		if not e.def.boss then
			e.shrinkUntil = now() + a.dur
			if not e.shrunk then
				e.shrunk = true
				local s = e.model:GetScale()
				pcall(e.model.ScaleTo, e.model, s * 0.6)
				task.delay(a.dur, function()
					e.shrunk = false
					if e.alive then pcall(e.model.ScaleTo, e.model, s) end
				end)
			end
		end
	end
	Combat.fx("burst", { pos = ctx.root.Position, radius = a.radius, color = ctx.color })
end

-- Lightning or a ricochet: leaps to the nearest enemy it has not hit yet.
function K.chain(ctx, a)
	local at, hit = ctx.root.Position, {}
	for _ = 1, a.jumps do
		local best, bd = nil, math.huge
		for _, e in Combat.enemiesNear(at, a.range, ctx.player) do
			local d = (e.root.Position - at).Magnitude
			if not hit[e] and d < bd then best, bd = e, d end
		end
		if not best then return end
		hit[best] = true
		local to = best.root.Position
		Combat.fx("bolt", { from = at, to = to, color = ctx.color })
		Combat.damageEnemy(best, a.dmg, ctx.player, { stun = a.stun, by = ctx.by })
		at = to
		task.wait(0.06)
	end
end

-- Ground that keeps working for `dur` seconds: hurts enemies standing in it and, with `heal`, mends allies.
function K.zone(ctx, a)
	local at = ctx.root.Position + ctx.aim * (a.ahead or 0)
	Combat.fx("zone", { pos = at, radius = a.radius, color = ctx.color, dur = a.dur })
	task.spawn(function() -- its own thread, so an `also` effect does not wait for it to end
		local t0 = now()
		while now() - t0 < a.dur and ctx.player.Parent do
			for _, e in Combat.enemiesNear(at, a.radius, ctx.player) do Combat.damageEnemy(e, a.dmg, ctx.player, { stun = a.stun, by = ctx.by }) end
			for _, pl in a.heal and Combat.playersNear(at, a.radius) or {} do
				local _, hum = rootOf(pl)
				if hum and Combat.sameSide(ctx.player, pl) then cure(ctx, hum, hum.MaxHealth * a.heal) end
			end
			task.wait(a.interval)
		end
	end)
end

-- Strikes from above, aimed at random enemies in range (or the open ground when there are none).
function K.barrage(ctx, a)
	for _ = 1, a.count do
		if not ctx.root.Parent then return end
		local near = Combat.enemiesNear(ctx.root.Position, a.range, ctx.player)
		local ang = math.random() * math.pi * 2
		local pos = #near > 0 and near[math.random(#near)].root.Position or ctx.root.Position + V(math.cos(ang), 0, math.sin(ang)) * math.random(8, 24)
		pos = V(pos.X, ctx.root.Position.Y, pos.Z)
		Combat.fx("skyfall", { pos = pos, radius = a.radius, color = ctx.color, delay = 0.3 })
		task.delay(0.3, function()
			for _, e in Combat.enemiesNear(pos, a.radius, ctx.player) do Combat.damageEnemy(e, a.dmg, ctx.player, { knock = 25, dir = e.root.Position - pos, by = ctx.by }) end
		end)
		task.wait(a.interval)
	end
end

local function run(ctx, a)
	local f = K[a.kind]
	if f and ctx.root.Parent then f(ctx, a) end
end

for id, c in Characters.list do -- every ability in the roster must have code behind it
	for _, f in c.forms do
		for _, a in f.abilities do assert(K[a.kind] and (not a.also or K[a.also.kind]), "unknown ability kind on " .. id .. ": " .. a.name) end
	end
end

function Combat.cast(player, st, char, root, aim, slot)
	local id, form = char:GetAttribute("CharId"), char:GetAttribute("Form")
	local f = Characters.form(id, form)
	local a = f and f.abilities[slot]
	if not a then return end
	if player:GetAttribute("Match") then a = Duels.fair(a, id) end -- against players an ability is worth what shared/Duels says
	local t = now()
	if a.ult then
		if st.aspect < 100 then return end
		st.aspect = 0
		st.ultLock = t + 0.6 + (a.dur or 1.5) -- the ultimate's own hits must not refill the vial
		pushAspect(player, st)
		if player:GetAttribute("Run") then Data.bump(player, "ults") end
	else
		if (st.cds[slot] or 0) > t then return end
		st.cds[slot] = t + a.cd * (1 - math.min(Data.mod(player, "cdr"), 0.6))
	end
	st.swing = "ability"
	local c = Characters.list[id]
	local ctx = { player = player, char = char, root = root, aim = aim, color = a.color or c.color, st = st,
		by = { name = a.name, hit = {}, n = 0, kills = 0 } } -- by: one use of it, and who it has touched (server/Mastery)
	if Combat.casting then Combat.casting(player, a.name) end
	Combat.fx("cast", { char = char, name = a.name, ult = a.ult, color = ctx.color, act = a.kind })
	Net.FX:FireClient(player, "cd", { slot = slot, cd = a.ult and 0 or st.cds[slot] - t })
	markCombat(player)
	if Combat.casted then Combat.casted(player, st, root, slot, a, ctx.color) end
	if a.ult then
		Combat.fx("ultimate", { char = char, name = a.name:upper(), title = a.title or c.classpect:upper(), color = ctx.color })
	end
	task.spawn(function()
		if a.ult then task.wait(0.6) end -- lets the cinematic beat land
		run(ctx, a)
		if a.also then run(ctx, a.also) end
	end)
end

------------------------------------------------------------------ input
local function melee(player, root, aim, range, dmg, knock, stun)
	for e in Combat.enemies do
		if e.alive and foe(e, player) then
			local off = e.root.Position - root.Position
			local flat = V(off.X, 0, off.Z)
			local d = flat.Magnitude
			if d <= range + e.radius and (d < 3 or flat.Unit:Dot(aim) > 0.25) and math.abs(off.Y) < 10 + e.radius then
				Combat.damageEnemy(e, dmg, player, { knock = knock, stun = stun, dir = aim, melee = true })
			end
		end
	end
end

local LIGHT = { 10, 12, 18 }

-- Guns shoot (Characters weapon rifle or pistols): the light attack is a shot and the heavy a piercing one, with the
-- melee numbers above. A shot hits one foe where a swing hits all in reach; a magazine and its reload pay for the range.
-- The server owns every hit: Combat.projectile tests the path, and one raycast first stops it at the first wall.
local GUN = { rifle = { mag = 6, reload = 1.4, range = 70, speed = 260 }, pistols = { mag = 12, reload = 1.2, range = 50, speed = 240 } }
local wallParams = RaycastParams.new()
wallParams.FilterType = Enum.RaycastFilterType.Exclude
local function clear(from, aim, range) -- how far along `aim` before the first wall
	local skip = {}
	for _, pl in Players:GetPlayers() do if pl.Character then table.insert(skip, pl.Character) end end
	for e in Combat.enemies do if e.model then table.insert(skip, e.model) end end
	wallParams.FilterDescendantsInstances = skip
	local wall = workspace:Raycast(from, aim * range, wallParams)
	return wall and wall.Distance or range
end
local function sighted(player, root, aim, range, cone, rivals) -- the foe nearest the line of fire, with no wall between
	local best, target = cone, nil
	for e in Combat.enemies do
		if not (e.alive and (rivals or not e.pvp) and foe(e, player)) then continue end -- a rival has to be aimed at
		local off = (e.root.Position - root.Position) * V(1, 0, 1)
		local d = off.Magnitude
		if d < 1 or d > range or off.Unit:Dot(aim) < best then continue end
		if clear(root.Position + V(0, 1.1, 0), off.Unit, d) >= d - 0.1 then best, target = off.Unit:Dot(aim), e end
	end
	return target
end

local function shoot(player, char, root, aim, gun, dmg, knock, heavy, color, left, o) -- o: what a style adds (range, far, stun, weight)
	o = o or {}
	local from = (o.from or root.Position) + V(0, 1.1, 0) + aim * 1.2
	local dir, far, radius = aim, o.range or (heavy and gun.range * 1.15 or gun.range), heavy and 1.2 or 0.5
	local e = sighted(player, root, aim, far, 0.97, true)
	if e then -- one of them is flying: a level shot would pass over or under them, so it tilts (never sideways) as far as a swing reaches
		local off = e.root.Position - from
		if math.abs(off.Y) > e.radius + radius and math.abs(off.Y) <= 10 + e.radius then dir = V(aim.X, off.Y / math.max((off * V(1, 0, 1)):Dot(aim), 1), aim.Z).Unit end
	end
	Combat.projectile({ from = from, dir = dir, push = aim, speed = gun.speed, range = clear(from, dir, far), radius = radius,
		dmg = dmg, owner = player, knock = knock, pierce = heavy, color = color, bullet = true, char = char, left = left, far = o.far, more = o.more, stun = o.stun, weight = o.weight })
end
Combat.GUN = GUN

local function quake(player, root, color)
	local q = Data.mod(player, "quake")
	if q <= 0 then return end
	Combat.fx("burst", { pos = root.Position, radius = 18, color = color })
	local after = Data.boons(player).aftershock
	for _, e in Combat.enemiesNear(root.Position, 18, player) do
		Combat.damageEnemy(e, 16 * q, player, { proc = true, knock = 50 })
		if after then Combat.fill(player, 3) end
	end
end

------------------------------------------------------------------ fighting styles (shared/Strikes)
local function struck(player, root, aim, b) -- everyone one blow touches
	local out, at = {}, root.Position + aim * (b.ahead or 0)
	local line = b.line and clear(root.Position, aim, b.line)
	for e in Combat.enemies do
		if not (e.alive and foe(e, player)) then continue end
		local off = e.root.Position - at
		if math.abs(off.Y) > 10 + e.radius then continue end
		local flat = V(off.X, 0, off.Z)
		local d, hit = flat.Magnitude, false
		if line then
			local along = flat:Dot(aim)
			hit = along > -1 and along <= line + e.radius and (flat - aim * along).Magnitude <= b.width / 2 + e.radius
		elseif b.ring then
			hit = d <= b.ring + e.radius
		else
			hit = d <= b.reach + e.radius and (d < 3 or flat.Unit:Dot(aim) > (b.arc or 0.25))
		end
		if hit then table.insert(out, e) end
	end
	if b.first and #out > 1 then
		table.sort(out, function(p, q) return (p.root.Position - at).Magnitude - p.radius < (q.root.Position - at).Magnitude - q.radius end)
		out = { out[1] }
	end
	return out
end

-- Knocked off their feet and into whoever is behind them.
local function bowl(player, root, e, b, hit)
	local done = table.clone(hit)
	local t0 = now()
	while now() - t0 < 0.5 and e.root.Parent do
		RunService.Heartbeat:Wait()
		local into = {}
		for o in Combat.enemies do
			if o.alive and foe(o, player) and not table.find(done, o) and (o.root.Position - e.root.Position).Magnitude <= o.radius + e.radius + 1 then table.insert(into, o) end
		end
		for _, o in into do
			table.insert(done, o)
			Combat.fx("kit", { char = root.Parent, act = "bowl", pos = (o.root.Position + e.root.Position) / 2 })
			Combat.damageEnemy(o, b.bowl, player, { knock = 32, dir = (o.root.Position - e.root.Position) * V(1, 0, 1), weight = 1.6, proc = true })
		end
	end
end

-- It caught, and it stays in: small bites until the last one throws them off. A rival isn't held, so they can get clear.
local function grind(player, st, root, aim, b, e)
	local g = b.grind
	Combat.fx("kit", { char = root.Parent, act = "grind", model = e.model, n = g.n, every = g.every })
	task.spawn(function()
		for i = 1, g.n do
			if not e.pvp then e.stunUntil = math.max(e.stunUntil, now() + (g.every + 0.08) * (e.def.boss and 0.35 or 1)) end
			task.wait(g.every)
			if not (e.alive and e.root.Parent and states[player] == st and rootOf(player) == root and foe(e, player)) or (st.stunUntil or 0) > now() then return end
			if (e.root.Position - root.Position).Magnitude > (b.line or b.reach) + e.radius + 3 then return end
			local last = i == g.n
			Combat.damageEnemy(e, last and g.last or g.dmg, player, { knock = last and b.knock or nil, dir = aim, weight = last and b.weight + 0.4 or 0.4, melee = true, proc = true, echo = not last })
		end
	end)
end

-- Damara's embers: they go on burning, wherever whoever has them gets to.
local function burn(player, st, root, e, b)
	st.embers = st.embers or {}
	local s = st.embers[e]
	if s then s.k, s.left = math.min(s.k + 1, b.max), b.n
	else
		s = { k = 1, left = b.n, dmg = b.dmg }
		st.embers[e] = s
		task.spawn(function()
			while s.left > 0 do
				task.wait(b.every)
				if s.left <= 0 or states[player] ~= st or not (player.Parent and e.alive and e.root.Parent and foe(e, player)) then break end
				s.left -= 1
				Combat.damageEnemy(e, s.k * s.dmg, player, { weight = 0.4, proc = true, echo = true, burn = true })
			end
			if st.embers and st.embers[e] == s then st.embers[e] = nil end
		end)
	end
	Combat.fx("kit", { char = root.Parent, act = "ember", model = e.model, k = s.k, dur = b.every * b.n })
end

-- Meulin ships them: the first she hit, and whoever is nearest.
local function ship(player, root, e, b)
	local near, to = b.range, nil
	for o in Combat.enemies do
		if o ~= e and o.alive and not o.pvp and foe(o, player) then
			local d = (o.root.Position - e.root.Position).Magnitude - o.radius
			if d < near then near, to = d, o end
		end
	end
	if not to or e.pvp then return end
	for _, x in { e, to } do -- one pairing at a time
		if x.ship and x.ship.with.ship and x.ship.with.ship.with == x then x.ship.with.ship = nil end
	end
	local untilT = now() + b.dur
	e.ship, to.ship = { with = to, untilT = untilT, share = b.share, by = player }, { with = e, untilT = untilT, share = b.share, by = player }
	Combat.fx("kit", { char = root.Parent, act = "ship", model = e.model, other = to.model, dur = b.dur })
end

-- Aranea: one more thing wrong with them, and the last is one too many.
local function fault(player, st, root, e, b)
	st.faults = st.faults or setmetatable({}, { __mode = "k" })
	local s = st.faults[e]
	local n = (s and s.untilT > now() and s.n or 0) + b.n
	local broken = n >= b.max
	st.faults[e] = not broken and { n = n, untilT = now() + b.dur } or nil
	Combat.fx("kit", { char = root.Parent, act = "fault", model = e.model, pos = e.root.Position, n = math.min(n, b.max), dur = b.dur, broken = broken or nil })
	if broken then Combat.damageEnemy(e, b.dmg, player, { stun = b.stun, weight = 2.3, proc = true }) end
end

-- Mituna's psionics go wherever they like: on to someone near, or back into the same one.
local function spark(player, root, hit, b)
	local from, done = hit[1], table.clone(hit)
	for i = 1, b.n do
		local near, to = b.range, nil
		for o in Combat.enemies do
			if o.alive and foe(o, player) and not table.find(done, o) then
				local d = (o.root.Position - from.root.Position).Magnitude - o.radius
				if d < near then near, to = d, o end
			end
		end
		if not to then
			if i > 1 then return end
			to = from
		end
		table.insert(done, to)
		local a = from.root.Position
		task.delay(i * 0.06, function()
			if not (to.alive and to.root.Parent and player.Parent and foe(to, player)) then return end
			Combat.fx("kit", { char = root.Parent, act = "spark", from = a, pos = to.root.Position, n = i })
			Combat.damageEnemy(to, b.dmg, player, { weight = 0.6, proc = true })
		end)
		if to == from then return end
		from = to
	end
end

-- Dad's cake: with a face full of it they can't hit straight.
local function frost(player, root, e, b)
	Combat.fx("kit", { char = root.Parent, act = "frost", model = e.model, dur = b.dur })
	if e.pvp then
		Combat.state(e.player).buffs.frosted = { mult = 1 - b.less, untilT = now() + b.dur }
		return
	end
	local fresh = not e.frostT
	e.frostT = now() + b.dur
	if not fresh then return end
	e.dmgScale *= 1 - b.less
	task.spawn(function()
		while e.alive and e.frostT > now() do task.wait(0.1) end
		e.frostT = nil
		e.dmgScale /= 1 - b.less
	end)
end

local function land(player, st, root, aim, b, color, at) -- one blow arrives. at: where from, if not from where they are
	if states[player] ~= st or rootOf(player) ~= root or (st.stunUntil or 0) > now() then return end -- gone, or knocked out of it by a rival
	local hit = struck(player, at or root, aim, b)
	if b.mend and #hit > 0 then
		local _, hum = rootOf(player)
		hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * b.mend)
		Combat.fx("kit", { char = root.Parent, act = "mend" })
	end
	if b.steal and #hit > 0 then
		st.nothing = math.min((st.nothing or 0) + 1, b.steal)
		Combat.fx("kit", { char = root.Parent, act = "steal", n = st.nothing, from = hit[1].root.Position })
	end
	if b.temper and #hit > 0 then
		st.temper, st.temperT = math.min((st.temper or 0) + 1, b.temper), now()
		Combat.fx("kit", { char = root.Parent, act = "temper", n = st.temper })
	end
	if b.tide and #hit > 0 then
		for _, pl in Combat.playersNear(root.Position, b.tide.range) do
			local _, hum = rootOf(pl)
			if hum and hum.Health > 0 and Combat.sameSide(player, pl) then hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * b.tide.share) end
		end
	end
	local spite = 0
	if b.grudge then
		local e, g = hit[1], st.grudge
		if not e then st.grudge = nil
		else
			local n = g and g.e == e and math.min(g.n + 1, b.grudge.max) or 0
			st.grudge, spite = { e = e, n = n }, n
			if n > 0 then Combat.fx("kit", { char = root.Parent, act = "grudge", pos = e.root.Position, n = n }) end
		end
	end
	if b.toss and hit[1] and (st.clubs or 0) < b.toss.max then
		local e, c = hit[1], b.toss
		local pos = e.root.Position
		st.clubs = (st.clubs or 0) + 1
		Combat.fx("kit", { char = root.Parent, act = "toss", pos = pos, model = not e.pvp and e.model or nil, dur = c.after })
		task.delay(c.after, function()
			st.clubs -= 1
			if states[player] ~= st or not player.Parent then return end
			if not e.pvp and e.alive and e.root.Parent then pos = e.root.Position end -- a rival can walk out from under it
			for _, o in Combat.enemiesNear(pos, 2, player) do Combat.damageEnemy(o, c.dmg, player, { knock = 4, weight = 1.1, proc = true }) end
		end)
	end
	if b.press and #hit > 0 then st.steamT = (st.steamT or 0) - b.press end
	if b.ship and hit[1] and hit[1].alive then ship(player, root, hit[1], b.ship) end
	if b.point and hit[1] and st.score < b.point then
		st.score += 1
		Combat.fx("kit", { char = root.Parent, act = "score", n = st.score })
	end
	if b.spark and hit[1] and not (hit[1].pvp and Combat.state(hit[1].player).iframe > now()) then spark(player, root, hit, b.spark) end
	if b.unpick then -- every stitch still in comes out, wherever its foe has got to
		local pulled = {}
		for e, s in st.stitches or {} do
			if s.untilT > now() and e.alive and foe(e, player) and (e.root.Position - root.Position).Magnitude <= b.unpick.range + e.radius then
				pulled[e] = s.n
				if not table.find(hit, e) then table.insert(hit, e) end
			end
		end
		st.stitches = nil
		local models = {}
		for e in pulled do table.insert(models, e.model) end
		if #models > 0 then Combat.fx("unpick", { char = root.Parent, models = models }) end
		for _, e in hit do Combat.damageEnemy(e, b.dmg + b.unpick.per * (pulled[e] or 0), player, { knock = b.knock, stun = b.stun, weight = b.weight }) end
		return
	end
	for _, e in hit do
		local stun = b.stun
		if b.again and b.again.stop and not e.pvp then stun = b.again.after + 0.1 end -- a rival is held only for b.stun, and has time to dodge what is coming
		local dmg, weight = b.dmg, b.weight
		local lit = b.hurry and st.embers and st.embers[e]
		if lit then -- everything left to burn, now
			dmg, weight = dmg + lit.k * lit.dmg * lit.left, weight + 0.2 * lit.k
			st.embers[e], lit.left = nil, 0
			Combat.fx("kit", { char = root.Parent, act = "hurry", pos = e.root.Position, model = e.model, k = lit.k })
		end
		if spite > 0 then dmg, weight = dmg + b.grudge.per * spite, weight + 0.3 * spite end
		if b.tip and ((e.root.Position - root.Position) * V(1, 0, 1)).Magnitude - e.radius >= b.tip.from then
			dmg, weight = dmg + b.tip.more, weight + 0.6
			Combat.fx("kit", { char = root.Parent, act = "tip", pos = e.root.Position })
		end
		if b.down and (e.pvp and Combat.state(e.player).stunUntil or e.stunUntil or 0) > now() then
			dmg, weight = dmg + b.down, weight + 0.6
			Combat.fx("kit", { char = root.Parent, act = "down", pos = e.root.Position })
		end
		if b.behind then
			local off = (root.Position - e.root.Position) * V(1, 0, 1)
			if not e.pvp and e.stunUntil > now() or off.Magnitude > 0.1 and off.Unit:Dot(e.root.CFrame.LookVector) < -0.2 then
				dmg, weight = dmg + b.behind, weight + 0.4
				Combat.fx("kit", { char = root.Parent, act = "behind", pos = e.root.Position })
			end
		end
		Combat.damageEnemy(e, dmg, player, { knock = not b.grind and b.knock or nil, stun = stun, dir = b.pull and -aim or not b.ring and aim or nil, melee = not (b.stitch or b.steal), weight = weight })
		if e.pvp and Combat.state(e.player).iframe > now() then continue end -- dodged, or answered: nothing that follows from the blow happens either
		if b.grind then grind(player, st, root, aim, b, e) end
		if b.burn and e.alive and e.hum.Health > 0 then burn(player, st, root, e, b.burn) end
		if b.splat and (e.frostT or 0) > now() then -- all over whoever is standing next to them
			Combat.fx("kit", { char = root.Parent, act = "splat", pos = e.root.Position, ring = b.splat.ring })
			for _, o in Combat.enemiesNear(e.root.Position, b.splat.ring, player) do
				if o == e or o.pvp then continue end
				Combat.damageEnemy(o, b.splat.dmg, player, { knock = 8, weight = 1.2, proc = true, dir = o.root.Position - e.root.Position })
				frost(player, root, o, Strikes.dad.heavy[1].frost)
			end
		end
		if b.frost and e.alive and e.hum.Health > 0 then frost(player, root, e, b.frost) end
		if b.fault and e.alive and e.hum.Health > 0 then fault(player, st, root, e, b.fault) end
		if b.bowl and not e.pvp and not e.def.boss then task.spawn(bowl, player, root, e, b, hit) end
		if b.stitch and e.alive and e.hum.Health > 0 then
			st.stitches = st.stitches or {}
			local s = st.stitches[e]
			local n = math.min((s and s.untilT > now() and s.n or 0) + 1, 4)
			st.stitches[e] = { n = n, untilT = now() + 3 }
			Combat.fx("stitch", { model = e.model, n = n, dur = 3 })
		end
		local a = b.again
		if a and e.alive and e.hum.Health > 0 then
			if a.stop then Combat.fx("stopped", { model = e.model, dur = a.after, char = root.Parent }) end
			task.delay(a.after, function()
				if not (e.alive and player.Parent and foe(e, player)) then return end
				Combat.damageEnemy(e, a.dmg, player, { knock = a.knock, dir = aim, weight = a.weight or 0.5, proc = not a.stop, echo = not a.stop })
			end)
		end
	end
end

local function step(player, root, aim, b, heavy) -- how far this blow carries them: a light closes on a foe in front, and stays put without one
	if not b.step or heavy and not b.grind or b.step < 0 then return b.step end
	local near
	for e in Combat.enemies do
		if e.alive and foe(e, player) then
			local off = (e.root.Position - root.Position) * V(1, 0, 1)
			local gap = off.Magnitude - e.radius - (b.tip and b.tip.from + 0.5 or b.grind and 4.5 or 3) -- a long weapon stops at its own length
			if off.Magnitude > 0.1 and off.Unit:Dot(aim) > 0.6 and gap < b.step + 8 then near = math.min(near or gap, gap) end
		end
	end
	return near and math.clamp(near, 0, b.step) or heavy and b.step or nil
end

local function toward(root, e, aim)
	local off = e and e.alive and e.root.Parent and (e.root.Position - root.Position) * V(1, 0, 1)
	return off and off.Magnitude > 0.5 and off.Unit or aim
end

local function furthest(root, hit) -- where a thread has to reach to go through all of them
	local best, at = 0, nil
	for _, e in hit do
		local d = (e.root.Position - root.Position).Magnitude
		if d > best then best, at = d, e.root.Position end
	end
	return at
end

-- Heavies that are more than one blow. Each is given the player, their state, their root, the aim and the blow.
local SPECIAL = {}
local function able(player, st, root) return states[player] == st and rootOf(player) == root and (st.stunUntil or 0) <= now() end

function SPECIAL.throw(player, st, root, aim, b, color) -- it goes through everyone on the way out, and again on the way home
	local far, w = clear(root.Position, aim, b.line), b.throw
	local out = far / w.speed
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, len = far, out = out, hold = w.hold })
	task.delay(b.delay, function()
		if not able(player, st, root) then return Combat.fx("kit", { char = root.Parent, act = "dropped" }) end
		local at = { Position = root.Position, Parent = root.Parent }
		local function pass(dmg, knock, dir, when) -- when: how long the fork takes to reach someone this far along
			for _, e in struck(player, at, aim, b) do
				task.delay(when(math.clamp(((e.root.Position - at.Position) * V(1, 0, 1)):Dot(aim), 0, far) / w.speed), function()
					if e.alive and player.Parent and foe(e, player) then Combat.damageEnemy(e, dmg, player, { knock = knock, dir = dir, weight = b.weight }) end
				end)
			end
		end
		pass(b.dmg, b.knock, aim, function(k) return k end)
		task.wait(out + w.hold)
		pass(w.back, 22, -aim, function(k) return out - k end)
	end)
end

function SPECIAL.flash(player, st, root, aim, b, color) -- through them, to the other side; then it lands
	local dist = math.max(clear(root.Position, aim, b.line) - 2, 0)
	local hit = struck(player, root, aim, b)
	st.iframe = math.max(st.iframe, now() + 0.2)
	st.sheathed = now() + b.delay + 1
	local models = {}
	for _, e in hit do table.insert(models, e.model) end
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, flash = true, step = dist, over = 0.15, wait = b.delay, models = models, from = root.Position })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		for _, e in hit do
			if e.alive and foe(e, player) then Combat.damageEnemy(e, b.dmg, player, { knock = b.knock, stun = b.stun, dir = aim, weight = b.weight }) end
		end
	end)
end

function SPECIAL.drop(player, st, root, aim, b, color) -- something out of nothing, over the nearest foe's head
	local n = math.min(st.nothing or 0, b.drop.max)
	st.nothing = nil
	local target = sighted(player, root, aim, b.range, b.cone, true)
	local pos = target and target.root.Position or root.Position + aim * math.max(clear(root.Position, aim, b.ahead) - 1, 1)
	local FALL = 0.26
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = toward(root, target, aim), turn = true, over = b.busy, n = n })
	for i = 0, n do
		task.delay(b.delay - FALL + i * b.drop.every, function()
			if i == 0 and not able(player, st, root) then n = -1 end -- knocked out of it before the first had fallen: none of them do
			if n < 0 or states[player] ~= st then return end
			if target and not target.pvp and target.alive and target.root.Parent then pos = target.root.Position end -- a rival can walk out from under it
			local a = i * 2.4
			local at = i == 0 and pos or pos + V(math.cos(a) * 1.8, 0, math.sin(a) * 1.8)
			Combat.fx("kit", { char = root.Parent, act = "cube", pos = at, big = i == 0, dur = FALL })
			task.wait(FALL)
			for _, e in Combat.enemiesNear(at, b.ring, player) do
				Combat.damageEnemy(e, i == 0 and b.dmg or b.drop.more, player, { knock = i == 0 and b.knock or 6, stun = i == 0 and b.stun or nil, weight = i == 0 and b.weight or 1, dir = e.root.Position - at })
			end
		end)
	end
end

function SPECIAL.leap(player, st, root, aim, b, color, gun) -- fired from the air, but on the level he left, so they still hit someone short
	local y = root.Position.Y
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, leap = b.step, over = b.busy, wait = b.delay, shots = b.leap.shots, every = b.leap.every })
	for i = 0, b.leap.shots - 1 do
		task.delay(b.delay + i * b.leap.every, function()
			if not able(player, st, root) then return end
			local dir = toward(root, sighted(player, root, aim, b.range, b.cone), aim)
			shoot(player, root.Parent, root, dir, gun, b.dmg, b.knock, false, color, i % 2 == 1, { from = V(root.Position.X, y, root.Position.Z), range = b.range, weight = b.weight })
		end)
	end
end

function SPECIAL.guard(player, st, root, aim, b, color) -- she stands and waits for it
	local g = { untilT = now() + b.delay - 0.05 }
	st.guard = g
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, guard = true })
	function g.answer()
		st.guard = nil
		st.iframe = math.max(st.iframe, now() + 0.3) -- the rest of the same attack
		st.busy = now() + 0.25
		Combat.fx("kit", { char = root.Parent, act = "answer" })
		task.delay(0.06, land, player, st, root, aim, { dmg = b.guard.dmg, ring = b.guard.ring, stun = b.guard.stun, knock = b.guard.knock, weight = 2.4 }, color)
	end
	task.delay(b.delay, function()
		if st.guard ~= g then return end
		st.guard = nil
		if not able(player, st, root) then return end
		Combat.fx("kit", { char = root.Parent, act = "draw" })
		land(player, st, root, aim, b, color)
	end)
end

function SPECIAL.die(player, st, root, aim, b, color) -- lights and heavies both: what it rolls is what it does
	if not st.bag or #st.bag == 0 then
		st.bag = { 1, 2, 3, 4, 5, 6, 7, 8 }
		Random.new():Shuffle(st.bag)
	end
	local n, heavy = table.remove(st.bag), b.cd ~= nil
	local target = sighted(player, root, aim, b.range, b.cone, true)
	local pos = target and target.root.Position or root.Position + aim * math.max(clear(root.Position, aim, b.ahead) - 1, 1)
	Combat.fx("swing", { char = root.Parent, heavy = heavy or nil, combo = st.combo, color = color, dir = toward(root, target, aim), turn = true, over = b.busy, wait = b.delay, to = pos })
	task.delay(b.delay, function() -- out of her hand already, so nothing done to her stops it
		if states[player] ~= st or not player.Parent then return end
		if target and not target.pvp and target.alive and target.root.Parent then pos = target.root.Position end -- a rival can move off
		Combat.fx("kit", { char = root.Parent, act = "rolled", pos = pos, n = n, big = heavy })
		local function burst(dmg, o)
			for _, e in Combat.enemiesNear(pos, b.ring, player) do
				o.dir = e.root.Position - pos
				if o.dir.Magnitude < 1 then o.dir = aim end
				Combat.damageEnemy(e, dmg, player, o)
			end
		end
		burst(b.dmg + b.die.per * n, { knock = b.knock, stun = b.stun, weight = b.weight + (n - 4) * 0.1 })
		if n == 8 and b.die.eight then task.delay(0.16, burst, b.die.eight, { knock = b.knock, weight = 2.4, proc = true }) end
	end)
end

function SPECIAL.loop(player, st, root, aim, b, color) -- the one who struck it stays there, and goes on striking
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local at = { Position = root.Position, Parent = root.Parent }
		land(player, st, root, aim, b, color)
		Combat.fx("kit", { char = root.Parent, act = "doom", pos = at.Position, dir = aim, n = b.loop.n, every = b.loop.every })
		for _ = 1, b.loop.n do
			task.wait(b.loop.every)
			if states[player] ~= st or not player.Parent then return end
			for _, e in struck(player, at, aim, b) do
				Combat.damageEnemy(e, b.loop.dmg, player, { knock = b.knock, dir = aim, weight = 1.4, proc = true })
			end
		end
	end)
end

function SPECIAL.twin(player, st, root, aim, b, color) -- two eyes: a red one for one of them, a blue one for the other
	local seen = {}
	for i = 1, 2 do -- the nearest to the aim, then the next nearest
		local best = b.cone
		for e in Combat.enemies do
			if e == seen[1] or not (e.alive and foe(e, player)) then continue end
			local off = (e.root.Position - root.Position) * V(1, 0, 1)
			local d = off.Magnitude
			local dot = d > 0.1 and off.Unit:Dot(aim) or 1
			if d > b.range + e.radius or dot < math.max(best, e.pvp and 0.96 or 0) then continue end -- a rival has to be aimed at
			if d < 1 or clear(root.Position + V(0, 1.1, 0), off.Unit, d) >= d - 0.1 then best, seen[i] = dot, e end
		end
	end
	local to = {}
	local far = root.Position + aim * clear(root.Position, aim, b.range)
	for i = 1, 2 do
		local e = seen[i] or seen[1]
		to[i] = e and e.root.Position or far
		if e then
			task.delay(b.delay + (i - 1) * b.twin.every, function()
				if able(player, st, root) and e.alive and foe(e, player) then Combat.damageEnemy(e, b.dmg, player, { knock = b.knock, weight = b.weight, dir = e.root.Position - root.Position }) end
			end)
		end
	end
	Combat.fx("swing", { char = root.Parent, combo = st.combo, color = color, dir = aim, turn = true, over = 0.1, to = to, wait = b.delay, every = b.twin.every })
end

function SPECIAL.grab(player, st, root, aim, b, color) -- up off the ground, and down again on each other
	local G, held, models = b.grab, {}, {}
	for e in Combat.enemies do
		if #held < G.n and e.alive and foe(e, player) then
			local off = (e.root.Position - root.Position) * V(1, 0, 1)
			local d = off.Magnitude
			if d <= b.range + e.radius and (d < 3 or off.Unit:Dot(aim) >= math.max(b.cone, e.pvp and 0.96 or 0)) and (d < 1 or clear(root.Position + V(0, 1.1, 0), off.Unit, d) >= d - 0.1) then table.insert(held, e) table.insert(models, e.model) end
		end
	end
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = toward(root, held[1], aim), turn = true, over = b.busy, wait = b.delay + G.hold, models = models })
	if #held == 0 then return end
	local spot = V(0, 0, 0)
	for _, e in held do spot += e.root.Position / #held end
	if #held > 1 and (held[1].root.Position - held[2].root.Position).Magnitude > 24 then spot = nil end -- too far apart to bring together
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local t0 = now()
		while now() - t0 < G.hold and able(player, st, root) do
			local k = (now() - t0) / G.hold
			for _, e in held do
				if e.alive and e.root.Parent and not e.pvp and not e.def.boss then -- a boss is too much to lift, and a rival can walk away from it
					e.stunUntil = math.max(e.stunUntil, now() + 0.2)
					local over = spot and k > 0.5 and spot or e.root.Position
					e.root.AssemblyLinearVelocity = V((over.X - e.root.Position.X) * 9, ((spot or root.Position).Y + 7 - e.root.Position.Y) * 9, (over.Z - e.root.Position.Z) * 9)
				end
			end
			RunService.Heartbeat:Wait()
		end
		if not able(player, st, root) then return end
		local hit = {}
		for _, e in held do
			if not (e.alive and e.root.Parent) then continue end
			local rival = e.pvp and (e.root.Position - (spot or e.root.Position)).Magnitude > b.ring
			if not rival and foe(e, player) then
				if not e.pvp and not e.def.boss then e.root.AssemblyLinearVelocity = V(0, -90, 0) end
				table.insert(hit, e)
			end
		end
		task.wait(0.08)
		Combat.fx("kit", { char = root.Parent, act = "slam", list = (function() local at = {} for _, e in hit do table.insert(at, e.root.Position) end return at end)(), two = #hit > 1 })
		for _, e in hit do
			if e.alive and e.root.Parent then Combat.damageEnemy(e, b.dmg + (#hit > 1 and G.more or 0), player, { knock = b.knock, stun = b.stun, weight = b.weight, dir = e.root.Position - root.Position }) end
		end
	end)
end

function SPECIAL.dive(player, st, root, aim, b, color) -- up, over and onto them
	local target = sighted(player, root, aim, b.range, b.cone, true)
	local dir = toward(root, target, aim)
	local gap = target and ((target.root.Position - root.Position) * V(1, 0, 1)).Magnitude - target.radius - b.dive or b.step
	gap = math.clamp(gap, 0, math.max(clear(root.Position, dir, b.range) - 2, 0))
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = dir, turn = true, dive = gap, over = b.delay, wait = b.busy })
	local at = { Position = root.Position + dir * gap } -- where the feet come down; their own position gets here a moment late
	task.delay(b.delay, land, player, st, root, dir, b, color, at)
end

function SPECIAL.snap(player, st, root, aim, b, color) -- the bow was never going to survive it
	local target = sighted(player, root, aim, b.range, b.cone, true)
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = toward(root, target, aim), turn = true, over = b.delay })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local pos = target and target.alive and target.root.Parent and target.root.Position or root.Position + aim * math.max(clear(root.Position, aim, b.ahead) - 1, 1)
		local fly = math.clamp((pos - root.Position).Magnitude / 130, 0.08, 0.3)
		Combat.fx("kit", { char = root.Parent, act = "snap", pos = pos, dur = fly })
		task.wait(fly)
		if states[player] ~= st or not player.Parent then return end
		for _, e in Combat.enemiesNear(pos, b.ring, player) do Combat.damageEnemy(e, b.dmg, player, { knock = b.knock, stun = b.stun, weight = b.weight, dir = aim }) end
	end)
end

function SPECIAL.ricochet(player, st, root, aim, b, color) -- off one head and onto the next
	local e = sighted(player, root, aim, b.range, b.cone, true)
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = toward(root, e, aim), turn = true, over = b.delay })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local from = root.Position
		local function fly(to, how)
			local dur = how == "up" and 0.4 or math.clamp((to - from).Magnitude / 80, 0.12, 0.35)
			Combat.fx("kit", { char = root.Parent, act = "bounce", from = from, pos = to, dur = dur, how = how })
			from = to
			task.wait(dur)
			return states[player] == st and player.Parent ~= nil and root.Parent ~= nil
		end
		if not (e and e.alive and e.root.Parent) then fly(root.Position + aim * math.max(clear(root.Position, aim, b.range) - 1, 1)) end
		local last
		for i = 1, b.ricochet.n do
			if not (e and e.alive and e.root.Parent) then break end
			local at = e.root.Position
			if not fly(at, e == last and "up" or nil) then return end
			if e.alive and e.root.Parent and foe(e, player) and (not e.pvp or (e.root.Position - at).Magnitude <= 4) then -- a rival can step aside
				Combat.damageEnemy(e, b.dmg, player, { knock = b.knock, stun = b.stun, weight = b.weight, dir = e.root.Position - root.Position })
			end
			local near, nextOne = b.ricochet.range, nil
			for o in Combat.enemies do
				if o ~= e and o.alive and o.root.Parent and foe(o, player) then
					local off = o.root.Position - at
					if off.Magnitude < near and clear(at, off.Unit, off.Magnitude) >= off.Magnitude - 0.1 then near, nextOne = off.Magnitude, o end
				end
			end
			if not nextOne and i > 1 then break end
			last, e = e, nextOne or e
		end
		if root.Parent then fly(root.Position, "home") end
	end)
end

function SPECIAL.blast(player, st, root, aim, b, color) -- the wand, for anyone too close for the rifle
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, len = b.reach })
	task.delay(b.delay, land, player, st, root, aim, b, color)
end

function SPECIAL.spear(player, st, root, aim, b, color) -- it stays in whoever it hits, until it doesn't
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local w = b.spear
		local e = struck(player, root, aim, b)[1]
		local pos = e and e.root.Position or root.Position + aim * math.max(clear(root.Position, aim, b.line) - 1, 1)
		local fly = math.max((pos - root.Position).Magnitude / w.speed, 0.05)
		Combat.fx("kit", { char = root.Parent, act = "spear", pos = pos, model = e and not e.pvp and e.model or nil, dur = fly, after = w.after, ring = w.ring })
		task.wait(fly)
		if states[player] ~= st or not player.Parent then return end
		if e and e.alive and e.root.Parent and foe(e, player) and (not e.pvp or (e.root.Position - pos).Magnitude <= 5) then
			Combat.damageEnemy(e, b.dmg, player, { knock = b.knock, stun = e.pvp and 0.2 or b.stun, weight = b.weight, dir = aim }) -- a rival has time to dodge the burst
		end
		task.wait(w.after)
		if states[player] ~= st or not player.Parent then return end
		if e and not e.pvp and e.root.Parent then pos = e.root.Position end
		for _, o in Combat.enemiesNear(pos, w.ring, player) do Combat.damageEnemy(o, w.dmg, player, { knock = w.knock, weight = 1.8, dir = o.root.Position - pos, proc = true }) end
	end)
end

function SPECIAL.wreck(player, st, root, aim, b, color) -- on the board until something stops him, and something always does
	local far = math.max(clear(root.Position, aim, b.line) - 2, 0)
	local gap = far
	for _, e in struck(player, root, aim, b) do
		gap = math.min(gap, math.max(((e.root.Position - root.Position) * V(1, 0, 1)):Dot(aim) - e.radius - 1.5, 0))
	end
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, flash = true, step = gap, over = b.delay, wait = b.busy })
	local at = { Position = root.Position + aim * gap }
	task.delay(b.delay, land, player, st, root, aim, { dmg = b.dmg, knock = b.knock, stun = b.stun, ring = b.ring, ahead = 1, weight = b.weight }, color, at)
end

function SPECIAL.haul(player, st, root, aim, b, color) -- through them, with them, and then without them
	local h, from = b.haul, root.Position
	local far = math.max(clear(from, aim, b.line) - 3, 0)
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, flash = true, step = far, over = b.delay, wait = b.busy })
	task.spawn(function()
		local held, seen, t0 = {}, {}, now()
		local waiting = struck(player, root, aim, b)
		while now() - t0 < b.delay do
			if not able(player, st, root) then return end
			local along = far * (now() - t0) / b.delay
			for _, e in waiting do
				if seen[e] or not (e.alive and e.root.Parent and foe(e, player)) then continue end
				local off = (e.root.Position - from) * V(1, 0, 1)
				if off:Dot(aim) - e.radius > along + 2 then continue end
				seen[e] = true
				if e.pvp and (off - aim * off:Dot(aim)).Magnitude > b.width / 2 + e.radius then continue end -- stepped out of the way
				Combat.damageEnemy(e, b.dmg, player, { dir = aim, weight = b.weight, melee = true })
				if #held < h.n and e.alive then table.insert(held, e) end
			end
			for i, e in held do
				if e.alive and e.root.Parent and not e.pvp and not e.def.boss then -- a boss is too much to carry, and a rival is let go
					e.stunUntil = math.max(e.stunUntil, now() + 0.2)
					local to = from + aim * math.min(along + 4, far + 3) + aim:Cross(V(0, 1, 0)) * (i - (#held + 1) / 2) * 3 + V(0, 2.5, 0)
					e.root.AssemblyLinearVelocity = (to - e.root.Position) * 10
				end
			end
			RunService.Heartbeat:Wait()
		end
		if #held == 0 then return end
		local at = from + aim * (far + 2)
		Combat.fx("kit", { char = root.Parent, act = "drop", pos = at, ring = h.ring })
		for _, e in held do
			if not (e.alive and e.root.Parent and foe(e, player)) then continue end
			if e.pvp and (e.root.Position - at).Magnitude > h.ring + e.radius then continue end
			Combat.damageEnemy(e, h.dmg, player, { knock = h.knock, stun = h.stun, weight = 2.1, dir = aim })
		end
	end)
end

function SPECIAL.kiss(player, st, root, aim, b, color) -- NOW KISS
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, wait = b.busy })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local a, mate = nil, nil
		local best = math.huge
		for _, e in struck(player, root, aim, b) do -- a pair before a stranger, the nearer before the further
			local tie = e.ship
			local with = tie and tie.untilT > now() and tie.by == player and tie.with.alive and tie.with.root.Parent and tie.with or nil
			local d = (e.root.Position - root.Position).Magnitude + (with and 0 or 1000)
			if d < best then best, a, mate = d, e, with end
		end
		if not a then return end
		local still = function(e) return e.pvp or e.def.boss end
		local mid = mate and (still(a) and a.root.Position or still(mate) and mate.root.Position or (a.root.Position + mate.root.Position) / 2) or root.Position + aim * 4
		Combat.fx("kit", { char = root.Parent, act = "kiss", pos = mid, model = a.model, other = mate and mate.model })
		local held = {}
		for _, e in { a, mate } do
			if still(e) then continue end
			local off = (mid - e.root.Position) * V(1, 0, 1)
			e.stunUntil = math.max(e.stunUntil, now() + 0.4)
			held[e] = off * (off.Magnitude > 3 and 1 - 1.5 / off.Magnitude or 0) / 0.18 -- they stop short of standing in each other
		end
		local t0 = now()
		while now() - t0 < 0.18 do
			for e, v in held do if e.alive and e.root.Parent then e.root.AssemblyLinearVelocity = v + V(0, 4, 0) end end
			RunService.Heartbeat:Wait()
		end
		for e in held do if e.alive and e.root.Parent then e.root.AssemblyLinearVelocity = V(0, 0, 0) end end
		for _, e in { a, mate } do
			if e.alive and e.root.Parent and foe(e, player) then Combat.damageEnemy(e, b.dmg, player, { stun = b.stun, weight = b.weight, shipped = mate ~= nil, melee = true }) end
		end
	end)
end

function SPECIAL.ride(player, st, root, aim, b, color) -- in at one side of them and out at the other
	local from = root.Position
	local far, seen, t0 = math.max(clear(from, aim, b.line) - 2, 0), {}, now()
	local waiting, dmg = struck(player, root, aim, b), b.dmg + b.ride.per * (st.score or 0)
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, flash = true, step = far, over = b.delay, wait = b.busy, n = st.score })
	task.spawn(function()
		while now() - t0 < b.delay do
			RunService.Heartbeat:Wait()
			if not able(player, st, root) then return end
			local along = far * math.min((now() - t0) / b.delay, 1)
			for _, e in waiting do
				if seen[e] or not (e.alive and e.root.Parent and foe(e, player)) then continue end
				local off = (e.root.Position - from) * V(1, 0, 1)
				if off:Dot(aim) - e.radius > along + 2 then continue end
				seen[e] = true
				if e.pvp and (off - aim * off:Dot(aim)).Magnitude > b.width / 2 + e.radius then continue end -- stepped out of the way
				local side = off - aim * off:Dot(aim)
				Combat.damageEnemy(e, dmg, player, { knock = b.knock, stun = b.stun, weight = b.weight, melee = true, dir = side.Magnitude > 0.5 and side.Unit + aim * 0.4 or aim:Cross(V(0, 1, 0)) + aim * 0.4 })
				Combat.fx("kit", { char = root.Parent, act = "pass", pos = e.root.Position })
			end
		end
	end)
end

function SPECIAL.seek(player, st, root, aim, b, color) -- he hardly aims; it finds somebody
	local k = b.seek
	local e = sighted(player, root, aim, k.range, k.cone) or sighted(player, root, aim, k.range, 0.95, true)
	local far = e and (e.root.Position - root.Position).Magnitude or clear(root.Position, aim, k.range)
	Combat.fx("swing", { char = root.Parent, combo = st.combo, color = color, dir = aim, turn = true, over = 0.1, wait = b.delay, model = e and e.model, to = root.Position + aim * far, time = far / k.speed })
	if not e then return end
	task.delay(b.delay + far / k.speed, function()
		if e.alive and e.root.Parent and player.Parent and foe(e, player) then Combat.damageEnemy(e, b.dmg, player, { knock = b.knock, weight = b.weight, dir = e.root.Position - root.Position }) end
	end)
end

function SPECIAL.fling(player, st, root, aim, b, color) -- on the fork, over the shoulder, and off
	local F = b.fling
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, wait = b.busy, step = step(player, root, aim, { step = 5 }) })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local e = struck(player, root, aim, b)[1]
		if not e then return end
		local stay = e.pvp or e.def.boss
		Combat.damageEnemy(e, b.dmg, player, { dir = aim, weight = b.weight, melee = true, stun = 0.2 })
		if not e.alive or e.pvp and Combat.state(e.player).iframe > now() then return end
		local from, t0, T = e.root.Position, now(), 0.45
		local to = root.Position - aim * math.max(clear(root.Position, -aim, F.back) - 2, 0)
		Combat.fx("kit", { char = root.Parent, act = "fling", model = e.model, dur = T, pos = stay and from or to, stay = stay or nil })
		while now() - t0 < T do
			if not (e.alive and e.root.Parent) then return end
			if not stay then
				e.stunUntil = math.max(e.stunUntil, now() + 0.2)
				local k = math.min((now() - t0) / T + 0.05, 1)
				local want = from:Lerp(V(to.X, from.Y, to.Z), k) + V(0, math.sin(k * math.pi) * 9, 0)
				e.root.AssemblyLinearVelocity = (want - e.root.Position) * 20
			end
			RunService.Heartbeat:Wait()
		end
		if not (player.Parent and foe(e, player)) then return end
		if not stay then e.root.AssemblyLinearVelocity = V(0, -20, 0) end
		local at = e.root.Position
		Combat.damageEnemy(e, F.dmg, player, { stun = F.stun, weight = 2.2, knock = e.pvp and F.knock or nil })
		for _, o in not stay and Combat.enemiesNear(at, F.ring, player) or {} do
			if o ~= e then Combat.damageEnemy(o, F.dmg / 2, player, { knock = F.knock, stun = F.stun, weight = 1.5, dir = o.root.Position - at, proc = true }) end
		end
	end)
end

function SPECIAL.puppet(player, st, root, aim, b, color) -- one of them does it for her
	local e = sighted(player, root, aim, b.line, 0.6) or sighted(player, root, aim, b.line, 0.94, true)
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = toward(root, e, aim), turn = true, over = b.delay, model = e and e.model })
	if not e then return end
	task.delay(b.delay, function()
		if not (able(player, st, root) and e.alive and e.root.Parent and foe(e, player)) then return end
		if e.pvp or e.def.boss then -- too strong to steer: they fight themself over it
			Combat.fx("kit", { char = root.Parent, act = "puppet", model = e.model, pos = e.root.Position })
			return Combat.damageEnemy(e, b.dmg, player, { stun = b.stun, weight = b.weight })
		end
		local near, to = 16, nil
		for o in Combat.enemies do
			if o ~= e and o.alive and foe(o, player) then
				local d = (o.root.Position - e.root.Position).Magnitude - o.radius
				if d < near then near, to = d, o end
			end
		end
		e.stunUntil = math.max(e.stunUntil, now() + 0.5)
		if to then e.root.AssemblyLinearVelocity = ((to.root.Position - e.root.Position) * V(1, 0, 1)) * 4 + V(0, 18, 0) end
		Combat.fx("kit", { char = root.Parent, act = "puppet", model = e.model, pos = to and to.root.Position or e.root.Position })
		task.wait(0.22)
		if not (e.alive and e.root.Parent and player.Parent) then return end
		local at, hurt = e.root.Position, false
		for _, o in Combat.enemiesNear(at, b.ring, player) do
			if o ~= e then hurt = true Combat.damageEnemy(o, b.dmg, player, { knock = b.knock, stun = b.stun, weight = b.weight, dir = o.root.Position - at }) end
		end
		Combat.damageEnemy(e, hurt and b.dmg / 2 or b.dmg, player, { stun = b.stun, weight = hurt and 1.2 or b.weight, proc = hurt })
	end)
end

function SPECIAL.sermon(player, st, root, aim, b, color) -- nobody leaves until he has finished
	local h = b.sermon
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, n = h.n, every = h.every, ring = b.ring })
	task.delay(b.delay, function()
		for i = 0, h.n do
			if i > 0 then task.wait(h.every) end
			if not able(player, st, root) then return Combat.fx("kit", { char = root.Parent, act = "hush" }) end
			local last = i == h.n
			if last then Combat.fx("kit", { char = root.Parent, act = "whistle", ring = b.ring }) end
			for _, e in struck(player, root, aim, b) do
				Combat.damageEnemy(e, last and h.last or b.dmg, player, { knock = last and h.knock or nil, stun = last and h.stun or not e.pvp and h.every + 0.15 or nil, weight = last and 2.2 or b.weight,
					dir = e.root.Position - root.Position, proc = i > 0 and not last, echo = not last })
			end
		end
	end)
end

local function footing(root, from, off) -- where someone would stand `off` from a foe: no wall between, and a floor under it
	local far = off.Magnitude
	if clear(from, off.Unit, far + 1.5) < far + 1.5 then return end
	local floor = workspace:Raycast(from + off + V(0, 2, 0), V(0, -20, 0), wallParams)
	local hum = root.Parent:FindFirstChildOfClass("Humanoid")
	local y = floor and hum and floor.Position.Y + hum.HipHeight + root.Size.Y / 2
	return y and math.abs(y - root.Position.Y) < 8 and V(from.X + off.X, y, from.Z + off.Z) or nil
end

function SPECIAL.blink(player, st, root, aim, b, color) -- there, there, and there
	local k, n, q = b.blink, st.combo, st.quarry
	local e = n > 1 and q and q.e.alive and q.e.root.Parent and foe(q.e, player) and (q.e.root.Position - root.Position).Magnitude <= k.range + q.e.radius and q.e or nil -- the same one, whichever way he is facing by now
	if not e then
		e = sighted(player, root, aim, k.range, k.cone) or sighted(player, root, aim, k.range, 0.9, true)
		q = e and { e = e, dir = toward(root, e, aim) } or nil
		st.quarry = q
	end
	local at, face
	if e then
		local side = n == 1 and q.dir or n == 2 and q.dir:Cross(V(0, 1, 0)) or -q.dir
		at, face = footing(root, e.root.Position, side * (e.radius + 3.2)), -side
	end
	if not at then face = toward(root, e, aim) end
	Combat.fx("swing", { char = root.Parent, combo = n, color = color, dir = face, turn = true, from = root.Position, blink = at, step = not at and step(player, root, face, b) or nil, over = 0.1 })
	task.delay(b.delay, land, player, st, root, face, b, color, at and { Position = at } or nil)
end

function SPECIAL.cal(player, st, root, aim, b, color) -- wasn't he just there? no. that's Cal
	local k, from = b.cal, root.Position
	local e = sighted(player, root, aim, k.range, k.cone) or sighted(player, root, aim, k.range, 0.9, true)
	local dir = toward(root, e, aim)
	local at = e and (footing(root, e.root.Position, dir * (e.radius + 3.5)) or footing(root, e.root.Position, -dir * (e.radius + 3.5)))
		or not e and footing(root, from, dir * math.max(clear(from, dir, 12) - 2, 1)) or nil
	local face = e and toward({ Position = at or from }, e, dir) or -dir
	st.iframe = math.max(st.iframe, now() + 0.2)
	st.quarry = nil
	Combat.fx("kit", { char = root.Parent, act = "cal", from = from, dir = dir, dur = k.dur, ring = k.ring })
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = face, turn = true, from = from, blink = at, over = 0.1, wait = b.delay })
	task.spawn(function() -- a rival has seen Cal before
		local t0 = now()
		while now() - t0 < k.dur and player.Parent do
			for _, o in Combat.enemiesNear(from, k.ring, player) do
				if not o.pvp and not o.def.boss then o.stunUntil = math.max(o.stunUntil, now() + 0.25) end
			end
			task.wait(0.1)
		end
	end)
	task.delay(b.delay, land, player, st, root, face, b, color, at and { Position = at } or nil)
end

function SPECIAL.mop(player, st, root, aim, b, color) -- there isn't any water in it. they go over anyway
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = aim, turn = true, over = b.delay, wait = b.busy })
	task.delay(b.delay, function()
		if not able(player, st, root) then return end
		local m = b.mop
		local at = root.Position + aim * math.max(clear(root.Position, aim, m.ahead + 1) - 1, 0)
		local fell = {}
		for _, e in struck(player, root, aim, b) do fell[e] = now() end
		land(player, st, root, aim, b, color)
		local floor = { untilT = now() + m.dur }
		st.floor = floor -- one clean floor at a time
		Combat.fx("kit", { char = root.Parent, act = "floor", pos = at, ring = m.ring, dur = m.dur })
		while now() < floor.untilT and st.floor == floor and states[player] == st and player.Parent do
			task.wait(0.05)
			for e in Combat.enemies do
				if not (e.alive and e.root.Parent and foe(e, player)) then continue end
				local off = e.root.Position - at
				if (off * V(1, 0, 1)).Magnitude > m.ring or math.abs(off.Y) > 6 + e.radius then continue end
				local v = e.root.AssemblyLinearVelocity * V(1, 0, 1)
				if v.Magnitude < 4 or now() - (fell[e] or -9) < m.every or not e.pvp and e.stunUntil > now() then continue end
				if e.pvp and Combat.state(e.player).iframe > now() then continue end -- a dodge clears it
				fell[e] = now()
				Combat.fx("kit", { char = root.Parent, act = "slip", pos = e.root.Position, dir = v.Unit })
				Combat.damageEnemy(e, m.dmg, player, { stun = e.pvp and 0.3 or m.stun, weight = 1.6, proc = true })
				if not e.pvp and not e.def.boss and e.alive then e.root.AssemblyLinearVelocity = v.Unit * 14 + V(0, 14, 0) end -- on the way they were going, only faster
			end
		end
	end)
end

function SPECIAL.snare(player, st, root, aim, b, color) -- patience is most of hunting
	local k = b.snare
	local e = sighted(player, root, aim, k.range, k.cone) or sighted(player, root, aim, k.range, 0.9, true)
	local dir = toward(root, e, aim)
	local far = e and (e.root.Position - root.Position).Magnitude or math.max(clear(root.Position, dir, k.ahead) - 1, 1)
	Combat.fx("swing", { char = root.Parent, heavy = true, color = color, dir = dir, turn = true, over = b.delay, wait = b.busy })
	task.delay(0.1, function() -- out of his hand after that, and nothing done to him calls it back
		if not able(player, st, root) then return end
		local pos = e and e.alive and e.root.Parent and e.root.Position or root.Position + dir * far
		if e and not e.pvp and e.alive and e.root.Parent then pos += e.root.AssemblyLinearVelocity * V(1, 0, 1) * (b.delay - 0.1 + k.arm) end -- where they will be by the time it is set
		clear(pos, dir, 0.1) -- sets what the ray ignores
		local floor = workspace:Raycast(pos + V(0, 1, 0), V(0, -30, 0), wallParams)
		if not floor then return end
		pos = floor.Position
		st.snares, st.snareN = st.snares or {}, (st.snareN or 0) + 1
		local s = { id = st.snareN }
		table.insert(st.snares, s)
		if #st.snares > k.max then table.remove(st.snares, 1).gone = true end
		Combat.fx("kit", { char = root.Parent, act = "trap", id = s.id, pos = pos, fly = b.delay - 0.1, arm = k.arm })
		task.wait(b.delay - 0.1 + k.arm)
		local t0, caught = now(), nil
		while not s.gone and now() - t0 < k.dur and states[player] == st and player.Parent do
			local best = math.huge
			for o in Combat.enemies do
				if not (o.alive and o.root.Parent and foe(o, player)) then continue end
				local off = o.root.Position - pos
				local d = (off * V(1, 0, 1)).Magnitude - o.radius
				if d <= k.ring - (o.pvp and 0 or 0.5) and d < best and math.abs(off.Y) < 8 + o.radius then best, caught = d, o end
			end
			if caught then break end
			task.wait(0.05)
		end
		local i = table.find(st.snares, s)
		if i then table.remove(st.snares, i) end
		Combat.fx("kit", { char = player.Character, act = caught and "snap" or "untrap", id = s.id, pos = pos })
		if not caught then return end
		Combat.damageEnemy(caught, b.dmg, player, { stun = b.stun, weight = b.weight })
		if not caught.pvp and not caught.def.boss and caught.alive then caught.root.AssemblyLinearVelocity = V(0, 0, 0) end
	end)
end

local function close(player, root, aim, within) -- someone near enough to hit?
	for e in Combat.enemies do
		if e.alive and foe(e, player) then
			local off = (e.root.Position - root.Position) * V(1, 0, 1)
			if off.Magnitude - e.radius <= within and math.abs(e.root.Position.Y - root.Position.Y) < 8 + e.radius and (off.Magnitude < 3 or off.Unit:Dot(aim) > 0.35) then return true end
		end
	end
	return false
end

local EARLY = 0.25 -- a press this much too soon waits its turn instead of being lost
local function styled(player, st, char, root, aim, aimIn, heavy, style, color, gun)
	local t = now()
	local fists = not heavy and style.fists and close(player, root, aim, style.fists.within) and style.fists
	if fists then gun = nil end -- no gun, so no waiting for it to load either
	local B = st.bounce
	if B and t > B.close then B, st.bounce = nil, nil end
	local bouncing = heavy and B ~= nil
	local ready = math.max(st.busy or 0, bouncing and B.open or heavy and (st.heavyAt or 0) or (st.lightAt or 0), gun and not (heavy and style.wand) and st.reloadUntil or 0)
	if t < ready then
		if ready - t <= EARLY and not st.queued then
			st.queued = true
			task.delay(ready - t + 0.01, function()
				st.queued = nil
				if states[player] == st and player.Parent then Combat.handleAction(player, heavy and "heavy" or "light", aimIn) end
			end)
		end
		return
	end
	markCombat(player)
	local temper = style.temper and t - (st.temperT or 0) < style.temper.lose and st.temper or 0
	st.temper = temper
	local pressure = style.steam and math.clamp(math.floor((t - (st.steamT or 0)) / style.steam.every), 0, style.steam.max) or 0
	if style.score then
		if not st.score or t - st.lastLight > style.score.lose and t - (st.heavyAt or 0) > style.score.lose then st.score = 0 end
	end
	if heavy then
		local n = bouncing and B.n or 1
		local b = style.heavy[n]
		if b.vent then
			b = table.clone(b)
			b.dmg, b.ring, st.temper = b.dmg + b.vent.dmg * temper, b.ring + b.vent.ring * temper, 0
		end
		local power = nil -- how much there is behind it, for whoever draws it
		if b.steam then
			local s = b.steam
			b, power = table.clone(b), pressure
			b.dmg, b.line, b.width, b.knock, b.weight = b.dmg + s.dmg * pressure, b.line + s.line * pressure, b.width + s.width * pressure, b.knock + s.knock * pressure, b.weight + 0.15 * pressure
			st.steamT = t
		elseif b.hope then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local need = hum and math.clamp((1 - hum.Health / hum.MaxHealth) / 0.8, 0, 1) or 0 -- all of it from a fifth of his health down
			b, power = table.clone(b), math.floor(need * 4 + 0.5)
			b.dmg, b.stun, b.weight = b.dmg + b.hope.dmg * need, b.hope.stun * need, b.weight + 0.7 * need
		end
		st.busy, st.heavyAt = t + (b.busy or b.delay), t + b.cd
		if b.glow then st.glowT = t + b.delay + b.glow end
		for kind, f in SPECIAL do
			if b[kind] then
				if b.throw then st.busy = t + b.delay + 2 * clear(root.Position, aim, b.line) / b.throw.speed + b.throw.hold end -- nothing to fight with until it is back
				f(player, st, root, aim, b, color, gun)
				task.delay(b.delay, function() if able(player, st, root) then quake(player, root, color) end end)
				return
			end
		end
		st.bounce = style.heavy[n + 1] and { n = n + 1, open = t + b.delay + style.bounce.open, close = t + b.delay + style.bounce.close } or nil
		if gun then
			local target = sighted(player, root, aim, b.range, b.track)
			Combat.fx("shot", { char = char, heavy = true, rifle = gun == GUN.rifle, color = color, dir = toward(root, target, aim), wait = b.delay, at = target and target.model, turn = true })
			task.delay(b.delay, function()
				if states[player] ~= st or rootOf(player) ~= root or (st.stunUntil or 0) > now() then return end
				shoot(player, char, root, toward(root, target, aim), gun, b.dmg, b.knock, true, color, false, b)
				quake(player, root, color)
			end)
		else
			Combat.fx("swing", { char = char, heavy = true, combo = n, color = color, dir = aim, turn = true, step = step(player, root, aim, b, true), over = b.delay, n = power or temper, len = b.line and clear(root.Position, aim, b.line),
				beat = st.bounce and style.bounce or nil })
			task.delay(b.delay, function()
				land(player, st, root, aim, b, color)
				if rootOf(player) == root then quake(player, root, color) end
			end)
		end
		return
	end
	local list = fists and fists.light or style.light
	local drawn = style.draw and (t - math.max(st.lastLight, st.heavyAt or 0) > style.draw.after or (st.sheathed or 0) > t)
	st.combo = not drawn and st.list == list and t - st.lastLight < style.window and st.combo % #list + 1 or 1
	st.lastLight, st.lightAt, st.list, st.sheathed = t, t + (fists or style).gap, list, nil
	local b = drawn and style.draw or list[st.combo]
	if temper > 0 then
		b = table.clone(b)
		b.dmg += style.temper.dmg * temper
		st.lightAt -= style.temper.gap * temper
	end
	local lit = style.lit and (st.glowT or 0) > t
	local score = style.score and st.score or 0
	if lit or style.score then
		b = table.clone(b)
		b.dmg += (lit and style.lit.dmg or 0) + score * (style.score and style.score.dmg or 0)
		b.mend = lit and style.lit.mend or b.mend
		b.point = style.score and st.combo == #list and style.score.max or nil -- a full combo that lands is worth a point
	end
	if style.steam then
		b = table.clone(b)
		b.press, score = style.steam.punch, pressure
	end
	if b.die or b.twin or b.seek or b.blink then return SPECIAL[b.die and "die" or b.twin and "twin" or b.seek and "seek" or "blink"](player, st, root, aim, b, color) end
	local run = style.run and (root.AssemblyLinearVelocity * V(1, 0, 1)):Dot(aim) >= style.run.speed
	if run then
		b = table.clone(b)
		b.dmg, b.weight = b.dmg + style.run.dmg, b.weight + 0.4
	end
	if gun then
		local left = gun == GUN.pistols and st.combo % 2 == 0 -- two pistols take turns
		local mag, load = style.mag or gun.mag, style.reload or gun.reload
		if style.mag then left = (st.ammo or mag) % 2 == 1 end -- the one that is still loaded
		st.ammo = math.min(st.ammo or mag, mag) - 1
		local last = st.ammo <= 0
		local target = last and style.fold and sighted(player, root, aim, style.fold.range, style.fold.cone)
		if target then -- in at the muzzle, out of thin air a few studs short of whoever it is for
			local f = style.fold
			local dir = toward(root, target, aim)
			local exit = target.root.Position - dir * (target.radius + 5)
			Combat.fx("shot", { char = char, rifle = gun == GUN.rifle, color = color, dir = aim, fold = exit, out = dir, turn = true })
			task.delay(0.1, Combat.projectile, { from = exit, dir = dir, speed = gun.speed, range = 12, radius = 1, dmg = f.dmg, owner = player, knock = f.knock, weight = f.weight, color = color, bullet = true })
		elseif b.line then -- a laser: it is there as soon as it is fired
			Combat.fx("shot", { char = char, rifle = gun == GUN.rifle, color = color, dir = aim, turn = true, len = clear(root.Position, aim, b.line), to = furthest(root, struck(player, root, aim, b)) })
			task.delay(b.delay, land, player, st, root, aim, b, color)
		else
			Combat.fx("shot", { char = char, left = left, rifle = gun == GUN.rifle, color = color, dir = aim, turn = true })
			shoot(player, char, root, aim, gun, b.dmg, b.knock, false, color, left, { far = style.far, weight = b.weight, more = (style.near or style.big) and function(e, gone)
				local near = style.near and gone <= style.near.within
				local big = style.big and not e.pvp and (e.def.boss or e.radius >= style.big.from)
				if near or big then Combat.fx("kit", { char = char, act = "shotgood", pos = e.root.Position, big = big or nil }) end
				return (near and style.near.more or 0) + (big and style.big.more or 0)
			end })
		end
		if last then
			st.ammo, st.reloadUntil = mag, t + load
			Combat.fx("reload", { char = char, dur = load, rifle = gun == GUN.rifle })
		end
		return
	end
	Combat.fx("swing", { char = char, combo = st.combo, lit = lit or nil, n = score, draw = drawn or nil, run = run or nil, color = color, dir = aim, turn = true, step = step(player, root, aim, b), over = 0.1,
		len = b.line and clear(root.Position, aim, b.line), to = b.stitch and furthest(root, struck(player, root, aim, b)) })
	task.delay(b.delay, land, player, st, root, aim, b, color)
end

function Combat.handleAction(player, kind, aimIn, extra)
	local char = player.Character
	local root, hum = rootOf(player)
	if not root or type(kind) ~= "string" then return end
	if player:GetAttribute("Transforming") or player:GetAttribute("Visit") then return end -- no attacking out of a cinematic, nor in a session you are only looking in on (server/OwnerPlaces)
	local st = Combat.state(player)
	local t = now()
	if Combat.onAct then Combat.onAct(player, kind) end -- set by Ascents: a trial judges the press itself
	if (st.stunUntil or 0) > t and kind ~= "block" then return end -- only a rival's hit in a Strife match sets this
	local aim = root.CFrame.LookVector
	if typeof(aimIn) == "Vector3" then
		local flat = V(aimIn.X, 0, aimIn.Z)
		if flat.Magnitude > 0.1 and flat.Magnitude < 1e4 then aim = flat.Unit end
	end
	aim = V(aim.X, 0, aim.Z).Unit
	local who = Characters.list[char:GetAttribute("CharId") or "john"]
	local color = who.color
	local gun = GUN[who.weapon]
	if kind == "light" or kind == "heavy" then st.swing = kind end -- what a hit that lands now came from (server/Boons)
	local style = Strikes[char:GetAttribute("CharId") or "john"]
	if style and (kind == "light" or kind == "heavy") then return styled(player, st, char, root, aim, aimIn, kind == "heavy", style, color, gun) end

	if kind == "light" then
		if t - st.lastLight < 0.3 then return end
		if gun and (st.reloadUntil or 0) > t then return end
		st.combo = (t - st.lastLight < 0.9) and (st.combo % 3 + 1) or 1
		st.lastLight = t
		markCombat(player)
		if gun then
			local left = gun == GUN.pistols and st.combo % 2 == 0 -- two pistols take turns
			Combat.fx("shot", { char = char, left = left, rifle = gun == GUN.rifle, color = color, dir = aim })
			shoot(player, char, root, aim, gun, LIGHT[st.combo], st.combo == 3 and 35 or 6, false, color, left)
			st.ammo = (st.ammo or gun.mag) - 1
			if st.ammo <= 0 then
				st.ammo, st.reloadUntil = gun.mag, t + gun.reload
				Combat.fx("reload", { char = char, dur = gun.reload, rifle = gun == GUN.rifle })
			end
		else
			Combat.fx("swing", { char = char, combo = st.combo, color = color })
			melee(player, root, aim, 8, LIGHT[st.combo], st.combo == 3 and 35 or 6)
		end
	elseif kind == "heavy" then
		if t - st.lastHeavy < 1.0 then return end
		if gun and (st.reloadUntil or 0) > t then return end
		st.lastHeavy = t
		markCombat(player)
		Combat.fx(gun and "shot" or "swing", { char = char, heavy = true, rifle = gun == GUN.rifle, color = color, dir = aim })
		task.delay(0.22, function()
			if not root.Parent then return end
			if gun then shoot(player, char, root, aim, gun, 28, 60, true, color) else melee(player, root, aim, 10, 28, 60, 0.4) end
			quake(player, root, color)
		end)
	elseif kind == "block" then
		st.blocking = extra == true
		hum.WalkSpeed = st.blocking and 8 or Data.speed(player) * buff(st, "speed")
		char:SetAttribute("Blocking", st.blocking)
	elseif kind == "dodge" then
		if t - st.lastDodge < 1.1 then return end
		st.lastDodge, st.iframe = t, t + 0.35
		if Data.mod(player, "afterimage") > 0 and not (st.luck and st.luck.hits > 0) then st.luck = { hits = 1, mult = 1.75 } end
		Combat.fx("dodge", { char = char })
		if Combat.dodged then Combat.dodged(player, st, root) end
	elseif kind == "ability" and (extra == 1 or extra == 2 or extra == 3) then
		Combat.cast(player, st, char, root, aim, extra)
	end
end

-- Position/health history for Rewind.
task.spawn(function()
	while true do
		task.wait(0.25)
		local t = now()
		for player, st in states do
			local root, hum = rootOf(player)
			if root then
				table.insert(st.hist, { t = t, pos = root.Position, hp = hum.Health })
				if #st.hist > 20 then table.remove(st.hist, 1) end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(Combat.reset)

return Combat
