--[[ Underlings (coloured by grist type, as in the comic), guardians and bosses, plus their AI.
Every attack is telegraphed for a fixed windup before damage lands. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Bosses = require(Shared.Bosses)
local Combat = require(script.Parent.Combat)

local Enemies = {}
Enemies.onKilled = function(_e) end -- Runs sets this
local V = Vector3.new
local function now() return os.clock() end

-- Roblox's stock R15 walk/idle animations (the ones the default Animate script uses).
local WALK, IDLE = "rbxassetid://507777826", "rbxassetid://507766388"

local RADIUS = { imp = 1.5, ogre = 4, basilisk = 2, lich = 1.5, blackking = 6, jacknoir = 2, bro = 2, snowman = 2.4,
	spades = 2, clubs = 1.6, hearts = 3, diamonds = 2, lilcal = 1.5, squarewave = 1.8, sawtooth = 3, itchy = 1.6, cans = 4, eggs = 2.4, biscuits = 3, crowbar = 2.4, sawbuck = 4.5, clover = 1.6, die = 2.1, fin = 2.4, trace = 2, doze = 2.2, stitch = 2.4, effigy = 1.8, matchsticks = 2.6, quarters = 3.6, condesce = 2.4,
	mindfang = 2.2, dualscar = 2.4, redglare = 2, darkleer = 2.8, highblood = 4, summoner = 2.6 }

local function newRig(rootSize, hip)
	local m = Instance.new("Model")
	local root = B.part({ Name = "HumanoidRootPart", Size = rootSize, Transparency = 1, Anchored = false, CanCollide = false, Parent = m })
	local hum = Instance.new("Humanoid")
	hum.RigType = Enum.HumanoidRigType.R15
	hum.HipHeight = hip
	hum.RequiresNeck = false -- part-built underlings have no neck joint
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.Parent = m
	m.PrimaryPart = root
	return m, root
end

-- role names the part for Creatures.luau, which animates these welds on each client
local function attach(m, root, p, offset, role, side)
	p.Anchored, p.CanCollide, p.Massless, p.CanQuery = false, false, true, false
	p.CFrame = root.CFrame * offset
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = root, p, offset
	w:SetAttribute("Role", role or "head")
	w:SetAttribute("Side", side or 0)
	w.Parent = p
	p.Parent = m
	return p
end

local function grin(m, root, y, z, w)
	attach(m, root, B.part({ Size = V(w, 0.2, 0.1), Color = "F4F4F4" }), CFrame.new(0, y, z))
end

local builders = {}
function builders.imp(c)
	local m, r = newRig(V(2, 2, 1), 1.6)
	attach(m, r, B.ellipsoid(V(1.8, 2, 1.6), c), CFrame.new(0, -0.4, 0), "body")
	attach(m, r, B.ball(1.6, c), CFrame.new(0, 1.1, 0))
	for s = -1, 1, 2 do
		attach(m, r, B.part({ Size = V(0.3, 0.9, 0.3), Color = c }), CFrame.new(s * 0.6, 1.9, 0) * CFrame.Angles(0, 0, -s * 0.4))
		attach(m, r, B.ball(0.32, "111111"), CFrame.new(s * 0.35, 1.3, -0.7))
		attach(m, r, B.part({ Size = V(0.5, 1.3, 0.5), Color = c }), CFrame.new(s * 0.45, -1.8, 0), "leg", s)
		attach(m, r, B.part({ Size = V(0.4, 1.2, 0.4), Color = c }), CFrame.new(s * 1.05, -0.3, 0) * CFrame.Angles(0, 0, s * 0.3), "arm", s)
	end
	grin(m, r, 0.85, -0.78, 1)
	return m
end
function builders.ogre(c)
	local m, r = newRig(V(5, 5, 3), 4.5)
	attach(m, r, B.part({ Size = V(5, 5, 3.5), Color = c }), CFrame.identity, "body")
	attach(m, r, B.ball(2.6, c), CFrame.new(0, 3.5, -0.4))
	for s = -1, 1, 2 do
		attach(m, r, B.part({ Size = V(1.7, 5.2, 1.7), Color = c }), CFrame.new(s * 3.4, -0.8, 0), "arm", s)
		attach(m, r, B.part({ Size = V(1.8, 4.6, 1.8), Color = c }), CFrame.new(s * 1.3, -4.8, 0), "leg", s)
		attach(m, r, B.ball(0.45, "111111"), CFrame.new(s * 0.5, 3.8, -1.55))
	end
	grin(m, r, 3, -1.6, 1.6)
	return m
end
function builders.basilisk(c)
	local m, r = newRig(V(2, 2, 2), 1.4)
	attach(m, r, B.ball(2.3, c), CFrame.new(0, 0.3, -0.6))
	for s = -1, 1, 2 do
		attach(m, r, B.ball(0.4, "FFE040"), CFrame.new(s * 0.55, 0.8, -1.5)).Material = Enum.Material.Neon
		attach(m, r, B.part({ Size = V(0.25, 1, 0.25), Color = c }), CFrame.new(s * 0.5, 1.5, -0.2) * CFrame.Angles(-0.5, 0, 0))
	end
	for i = 1, 5 do attach(m, r, B.ball(2.1 - i * 0.25, c), CFrame.new(0, -0.3, i * 1.3), "tail", i) end
	return m
end
function builders.lich(c)
	local m, r = newRig(V(2, 2, 1), 3)
	attach(m, r, B.ellipsoid(V(2.8, 4.5, 2.6), c), CFrame.new(0, -1.6, 0), "body")
	attach(m, r, B.ball(1.6, "E8E0D0"), CFrame.new(0, 1.4, 0))
	for s = -1, 1, 2 do
		attach(m, r, B.ball(0.35, c), CFrame.new(s * 0.35, 1.5, -0.7)).Material = Enum.Material.Neon
		attach(m, r, B.part({ Size = V(0.4, 2.6, 0.4), Color = c }), CFrame.new(s * 1.5, -0.4, -0.3) * CFrame.Angles(0.6, 0, s * 0.3), "arm", s)
	end
	attach(m, r, B.part({ Size = V(1.7, 0.5, 1.7), Color = "C9A227", Material = "Metal" }), CFrame.new(0, 2.3, 0))
	return m
end

local BOSS = {
	blackking = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 3 },
	jacknoir = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 1.3 },
	bro = { skin = "F2D6BE", torso = "1C1C1C", legs = "2E2E2E", scale = 1.1 },
	snowman = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 1.45 }, -- the Felt's eight ball (server/Story)
	-- the Midnight Crew: plain black stand-ins, under the sculpted suits and hats (client/Underlings)
	spades = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 1.25 },
	clubs = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 0.85 },
	hearts = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 1.45 },
	diamonds = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 1.45 },
	lilcal = { skin = "E9E0D1", torso = "0000FF", legs = "FF7800", scale = 1.1 },
	-- Dirk's rapbots, under client/Robots
	squarewave = { skin = "F2F2F4", torso = "F2F2F4", legs = "F2F2F4", scale = 1.1 },
	sawtooth = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 2.3 },
	-- the Felt, under client/Felt
	itchy = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.3 },
	cans = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 2.1 },
	eggs = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.6 },
	biscuits = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.8 },
	crowbar = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.75 },
	sawbuck = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.8 },
	clover = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.05 },
	die = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.9 },
	fin = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.6 },
	trace = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.6 },
	doze = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.3 },
	stitch = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.45 },
	effigy = { skin = "E8E8EC", torso = "E8E8EC", legs = "E8E8EC", scale = 1.2 },
	matchsticks = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.75 },
	quarters = { skin = "2ED73A", torso = "2ED73A", legs = "2ED73A", scale = 1.7 },
	condesce = { skin = "1A1A1A", torso = "1A1A1A", legs = "1A1A1A", scale = 1.8 }, -- under client/Condesce
	-- the ancestors, on their pages in the archive (server/Archive), under client/Ancestors*
	mindfang = { skin = "0B0B0D", torso = "0B0B0D", legs = "0B0B0D", scale = 1.6 },
	dualscar = { skin = "0B0B0D", torso = "0B0B0D", legs = "0B0B0D", scale = 1.75 },
	redglare = { skin = "0B0B0D", torso = "0B0B0D", legs = "0B0B0D", scale = 1.55 },
	darkleer = { skin = "0B0B0D", torso = "0B0B0D", legs = "0B0B0D", scale = 1.8 },
	highblood = { skin = "0B0B0D", torso = "0B0B0D", legs = "0B0B0D", scale = 2.5 },
	summoner = { skin = "0B0B0D", torso = "0B0B0D", legs = "0B0B0D", scale = 1.75 },
}
local function buildBoss(id)
	local b = BOSS[id]
	local d = Instance.new("HumanoidDescription")
	d.HeadColor, d.TorsoColor = B.hex(b.skin), B.hex(b.torso)
	d.LeftArmColor, d.RightArmColor = B.hex(b.skin), B.hex(b.skin)
	d.LeftLegColor, d.RightLegColor = B.hex(b.legs), B.hex(b.legs)
	local m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	local head, hand = m:FindFirstChild("Head"), m:FindFirstChild("RightHand")
	local function weld(to, p, off)
		p.Anchored, p.CanCollide, p.Massless = false, false, true
		p.CFrame = to.CFrame * off
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = to, p
		w.Parent = p
		p.Parent = m
	end
	if id == "blackking" then
		weld(head, B.part({ Size = V(1.4, 0.5, 1.4), Color = "C9A227", Material = "Metal" }), CFrame.new(0, 0.8, 0))
		for i = 0, 3 do
			weld(head, B.part({ Size = V(0.3, 0.6, 0.3), Color = "C9A227", Material = "Metal" }),
				CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0.55, 1.3, 0))
		end
		weld(hand, B.part({ Size = V(0.3, 0.3, 5), Color = "C9A227", Material = "Metal" }), CFrame.new(0, -0.3, -2))
		weld(hand, B.ball(0.9, "5A2A9A"), CFrame.new(0, -0.3, -4.6))
	elseif id == "jacknoir" then
		weld(hand, B.part({ Size = V(0.1, 0.3, 1.6), Color = "D0D0D8", Material = "Metal" }), CFrame.new(0, -0.3, -1))
	elseif id == "snowman" then -- tall, in the Felt's green, with her number where everyone can see it
		local torso = m:FindFirstChild("UpperTorso")
		local coat = B.part({ Size = V(4.2, 1.7, 1.7), Color = "1E5A30", Material = "Fabric" }) -- a long coat: a cylinder from chest to shin
		coat.Shape = Enum.PartType.Cylinder
		weld(torso, coat, CFrame.new(0, -1.5, 0.05) * CFrame.Angles(0, 0, math.pi / 2))
		weld(torso, B.part({ Size = V(1.9, 0.25, 1.25), Color = "143C20", Material = "Fabric" }), CFrame.new(0, 0.55, 0)) -- collar
		local ball = B.ball(1.1, "F4F4F4", nil, nil)
		weld(torso, ball, CFrame.new(0, 0.2, -0.72))
		local sg = Instance.new("SurfaceGui")
		sg.Face, sg.CanvasSize, sg.LightInfluence = Enum.NormalId.Front, Vector2.new(60, 60), 0
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.Text, t.Font, t.TextScaled, t.TextColor3 = UDim2.fromScale(1, 1), 1, "8", Enum.Font.Bangers, true, B.hex("111111")
		t.Parent, sg.Parent = sg, ball
	elseif id == "bro" then
		weld(head, B.part({ Size = V(1.3, 0.4, 1.3), Color = "F4F4F4" }), CFrame.new(0, 0.65, 0))
		weld(head, B.part({ Size = V(1.3, 0.12, 0.8), Color = "F4F4F4" }), CFrame.new(0, 0.48, -0.8))
		weld(head, B.part({ Size = V(1.25, 0.25, 0.1), Color = "111111" }), CFrame.new(0, 0.15, -0.62))
		weld(hand, B.part({ Size = V(0.12, 0.25, 4.5), Color = "D0D0D8", Material = "Metal" }), CFrame.new(0, -0.3, -2.5))
	end
	m:ScaleTo(b.scale)
	return m
end

local function healthBar(e)
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffsetWorldSpace = UDim2.fromOffset(e.prime and 150 or 92, e.prime and 34 or 24), V(0, 2.5, 0)
	bb.MaxDistance, bb.AlwaysOnTop = e.prime and 110 or 48, false
	bb.Adornee = e.model:FindFirstChild("Head") or e.root
	local name = Instance.new("TextLabel")
	name.Size, name.BackgroundTransparency, name.Font, name.TextScaled = UDim2.new(1, 0, 0.55, 0), 1, Enum.Font.Bangers, true
	name.Text, name.TextColor3, name.TextStrokeTransparency = e.model.Name:upper(), e.prime and B.hex("E7C94B") or B.hex("EDEBF0"), 0
	name.Parent = bb
	local back = Instance.new("Frame")
	back.Size, back.Position, back.BackgroundColor3, back.BorderSizePixel = UDim2.new(1, 0, 0.3, 0), UDim2.fromScale(0, 0.65), B.hex("090910"), 0
	local line = Instance.new("UIStroke")
	line.Thickness, line.Color, line.Parent = 2, B.hex("EDEBF0"), back
	back.Parent = bb
	local fill = Instance.new("Frame")
	fill.Size, fill.BackgroundColor3, fill.BorderSizePixel = UDim2.fromScale(1, 1), e.color, 0
	fill.Parent = back
	bb.Parent = e.root
	e.hum.HealthChanged:Connect(function(h)
		fill.Size = UDim2.fromScale(math.clamp(h / e.hum.MaxHealth, 0, 1), 1)
	end)
end

function Enemies.spawn(id, cf, runId, opts)
	opts = opts or {}
	local def = Content.enemies[id]
	if opts.over then def = setmetatable(opts.over, { __index = def }) end -- the same person somewhere else (server/Archive)
	local grist = opts.grist or Content.grist[1]
	local color = B.hex(grist[2])
	local model = def.boss and buildBoss(id) or builders[id](color)
	model.Name = def.boss and def.name or ((opts.prime and "Prime " or "") .. grist[1] .. " " .. def.name)
	if opts.name then model.Name = opts.name end
	model:SetAttribute("Kind", id) -- client/Creatures dresses the kinds it has sculpted bodies for
	model:SetAttribute("Look", math.random(1, 6)) -- which drawn variant; picked here so every client shows the same one
	if opts.prime then -- bigger, tougher, outlined in gold, and worth hunting
		model:ScaleTo(def.hip > 2 and 1.12 or 1.4) -- an ogre any bigger hides the whole fight
		local h = Instance.new("Highlight")
		h.Name, h.FillTransparency, h.FillColor, h.OutlineColor = "Prime", 0.8, B.hex("F2A400"), B.hex("F2A400")
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = model
	end
	model:PivotTo(cf)
	local hum, root = model:FindFirstChildOfClass("Humanoid"), model:FindFirstChild("HumanoidRootPart")
	hum.MaxHealth = def.hp * (opts.hpScale or 1) * (opts.prime and 3.5 or 1)
	hum.Health = hum.MaxHealth
	hum.WalkSpeed = def.speed
	hum.BreakJointsOnDeath = false
	model.Parent = Combat.enemyFolder
	pcall(root.SetNetworkOwner, root, nil)

	local e = { id = id, def = def, model = model, root = root, hum = hum, runId = runId, alive = true,
		radius = RADIUS[id] or 2, stunUntil = 0, born = now(), nextAttack = now() + 1.2, color = def.boss and B.hex("C9A227") or color,
		dmgScale = (opts.dmgScale or 1) * (opts.prime and 1.3 or 1), prime = opts.prime, dummy = opts.dummy, grist = grist, lastBlink = now(), lastSummon = now(), lastMeteor = now(),
		leash = opts.leash, leashR = opts.leashR or 40, home = cf.Position, -- leash: only chase players this close to it
		leaves = def.luck and def.luck.leaves, -- Clover's: how many big blows will still miss him (server/Combat lucky)
		floor = opts.floor, -- the middle of the ground it fights on (server/Runs): the Black King needs to know his squares
		copyOf = opts.copyOf, -- one of Eggs' (ringUp): not worth anything, and not counted
		onDeath = opts.onDeath } -- a kill outside a session (server/Adventure): Runs owns onKilled
	if not def.boss or opts.bar then healthBar(e) end -- bosses are measured across the top of the screen (client/Hud.luau)
	Combat.enemies[e] = true

	local animator = hum:FindFirstChildOfClass("Animator")
	if def.boss and animator then
		local function load(idStr)
			local a = Instance.new("Animation")
			a.AnimationId = idStr
			local ok, track = pcall(animator.LoadAnimation, animator, a)
			return ok and track or nil
		end
		e.walk, e.idle = load(WALK), load(IDLE)
		if e.idle then e.idle.Looped = true e.idle:Play() end
	end

	hum.Died:Connect(function()
		e.alive = false
		Combat.enemies[e] = nil
		if e.copyOf then
			Combat.fx("copygone", { pos = root.Position })
			model:Destroy()
			return
		end
		local blow = e.blow or {}
		Combat.fx("death", { pos = root.Position, color = e.color, boss = def.boss, model = model, by = blow.by, dir = blow.dir, w = blow.w, crit = blow.crit })
		Enemies.onKilled(e)
		if e.onDeath then e.onDeath(e) end
		task.delay(def.boss and 1.6 or 0.5, function() model:Destroy() end) -- leaves time for the death animation
		if e.dummy then
			task.delay(3, function() Enemies.spawn(id, cf, runId, opts) end)
		end
	end)
	if def.boss and not opts.quiet then
		Combat.fx("bossintro", { model = model, at = root.Position, title = opts.title or def.title, sub = opts.sub or def.sub, run = runId, mate = opts.mate and opts.mate.model })
		e.stunUntil = now() + 4 -- hold still for the intro
	end
	return e
end

------------------------------------------------------------------ AI
local function targetPlayer(e)
	local best, bd = nil, Enemies.sight and Enemies.sight(e) or 140 -- set by server/Events, like pace
	for _, pl in Players:GetPlayers() do
		if (pl:GetAttribute("Run") or pl:GetAttribute("Zone")) == e.runId then -- Zone: an adventure place (server/Adventure, server/Story)
			local r = Combat.rootOf(pl)
			if r and not (e.leash and (r.Position - e.leash).Magnitude > e.leashR) then
				local d = (r.Position - e.root.Position).Magnitude
				if d < bd then best, bd = r, d end
			end
		end
	end
	return best, bd
end

local function targetEnemy(e)
	local best, bd = nil, 60
	for o in Combat.enemies do
		if o ~= e and o.alive and o.runId == e.runId and not Combat.isAlly(o) then
			local d = (o.root.Position - e.root.Position).Magnitude
			if d < bd then best, bd = o, d end
		end
	end
	return best, bd
end

-- Sawtooth: a fan of rockets off the racks at his sides. Each one's line is drawn, and settled, before any of them goes.
local FAN = math.rad(16) -- between one rocket and the next: room to stand in, past 20 studs. An odd number of them, so that the middle one is for you
local function barrage(e, targetPos)
	local def, root = e.def, e.root
	local shots, hit = {}, {}
	local mid = CFrame.lookAt(root.Position, V(targetPos.X, root.Position.Y, targetPos.Z))
	local far = math.clamp((targetPos - root.Position).Magnitude, 8, def.range) + 4
	for i = 1, def.barrage do
		local side = i % 2 == 0 and 1 or -1
		local a = (i - (def.barrage + 1) / 2) * FAN
		local from = mid * V(side * 2.2, -0.4, -1)
		local to = root.Position + (mid * CFrame.Angles(0, -a, 0)).LookVector * far
		to = V(to.X, targetPos.Y - 1.5, to.Z)
		shots[i] = { from = from, to = to }
	end
	Combat.fx("telegraph", { kind = "line", from = root.Position, to = targetPos, fan = shots, dur = def.windup, model = e.model })
	task.delay(def.windup, function()
		e.attacking = false
		e.nextAttack = now() + def.cd
		local mult = e.dmgScale * ((e.shrinkUntil and e.shrinkUntil > now()) and 0.5 or 1)
		for _, s in shots do
			if not e.alive or e.stunUntil > now() then return end
			local d = s.to - s.from
			Combat.projectile({ from = s.from, dir = d.Unit, speed = 62, range = d.Magnitude, radius = 1.4, color = B.hex("FF0000"), enemy = true,
				dmg = def.dmg * mult, look = "rocket", hit = hit })
			task.wait(0.12)
		end
	end)
end

local function attack(e, targetPos, foe)
	local def = e.def
	e.attacking = true
	if def.barrage and not foe then barrage(e, targetPos) return end
	local from = e.root.Position
	if def.ranged then
		Combat.fx("telegraph", { kind = "line", from = from, to = targetPos, dur = def.windup, model = e.model })
	else
		local center = def.aoe and from or from + (targetPos - from).Unit * def.range * 0.5
		Combat.fx("telegraph", { kind = "circle", pos = center, radius = def.aoe or def.range, dur = def.windup, model = e.model })
	end
	task.delay(def.windup, function()
		e.attacking = false
		e.nextAttack = now() + def.cd
		if not e.alive or e.stunUntil > now() then return end
		local mult = e.dmgScale * ((e.shrinkUntil and e.shrinkUntil > now()) and 0.5 or 1)
		if foe then
			if foe.alive then Combat.damageEnemy(foe, def.dmg * 1.5, e.allyOf, { ally = true }) end
			return
		end
		local origin = e.root.Position
		if def.ranged then
			local dir = targetPos - origin
			if dir.Magnitude < 0.1 then return end
			Combat.projectile({ from = origin + V(0, 1, 0), dir = dir.Unit, speed = 70, range = def.range + 10, radius = 1.5,
				color = def.look and B.hex("0044FF") or e.color, enemy = true, solid = not def.boss, dmg = def.dmg * mult, look = def.looks and def.looks[math.random(#def.looks)] or def.look })
		else
			local center = def.aoe and origin or origin + e.root.CFrame.LookVector * def.range * 0.5
			for _, pl in Combat.playersNear(center, (def.aoe or def.range) + 1.5) do
				local landed = Combat.damagePlayer(pl, def.dmg * mult, origin)
				local r = landed and def.punch and Combat.rootOf(pl)
				if r then -- Cans: you go the way his fist went (half as far if you blocked)
					local away = (r.Position - origin) * V(1, 0, 1)
					Combat.fx("clocked", { player = pl, pos = r.Position, dir = away.Magnitude > 0.1 and away.Unit or e.root.CFrame.LookVector,
						speed = def.punch * (Combat.state(pl).blocking and 0.5 or 1) })
				end
			end
		end
	end)
end

-- Stand still for a trick. Move(zero) alone doesn't call off a MoveTo that is under way: he would glide on to where he was going.
local function halt(e)
	e.hum:MoveTo(e.root.Position)
	e.hum:Move(Vector3.zero)
end

--[[ Itchy winds himself up (client/FX H.zip: a clock face stands up behind him), runs a ring round you too fast to follow, and comes
out of it swinging. The clock is the warning; stunning him stops it. ]]
local ZIP_WARN, ZIP_RUN, ZIP_SPEED, ZIP_RADIUS = 0.6, 1, 64, 9
local function zip(e, target)
	e.busy = true
	halt(e)
	Combat.fx("zip", { model = e.model, warn = ZIP_WARN, dur = ZIP_RUN })
	task.delay(ZIP_WARN, function()
		local spin, t0 = math.random() < 0.5 and 1 or -1, now()
		e.hum.WalkSpeed = ZIP_SPEED
		while now() - t0 < ZIP_RUN and e.alive and e.stunUntil <= now() and target.Parent do
			local off = (e.root.Position - target.Position) * V(1, 0, 1)
			local out = off.Magnitude > 0.1 and off.Unit or V(1, 0, 0)
			e.hum:Move((V(-out.Z, 0, out.X) * spin - out * math.clamp((off.Magnitude - ZIP_RADIUS) / 5, -1, 1)).Unit)
			RunService.Heartbeat:Wait()
		end
		e.hum.WalkSpeed = e.def.speed
		e.busy, e.lastZip, e.nextAttack = false, now(), now() + 0.1
	end)
end

--[[ Eggs' timer goes off and he is joined by himself, from a little later (Biscuits too, while he is still standing). They are weak, they pay
nothing, and they go when their time is up, when he does, or when he is stunned: that knocks the timer out of his hand. ]]
local RING = 1.2
local function gone(c)
	c.alive = false
	Combat.enemies[c] = nil
	Combat.fx("copygone", { pos = c.root.Position })
	c.model:Destroy()
end
local function copiesOf(e)
	local n = 0
	for c in Combat.enemies do if c.copyOf == e then n += 1 end end
	return n
end
local function ringUp(e)
	local C = e.def.copies
	e.busy = true
	halt(e)
	Combat.fx("ring", { model = e.model, dur = RING })
	task.delay(RING, function()
		e.busy, e.lastRing, e.nextAttack = false, now(), now() + 0.4
		if not e.alive or e.stunUntil > now() then return end
		for i = -1, 1, 2 do
			if copiesOf(e) >= C.max then break end
			local whose = i > 0 and e.mate and e.mate.alive and e.mate or e
			local at = e.root.CFrame * CFrame.new(i * 8, 1, -1)
			local c = Enemies.spawn(whose.id, at, e.runId, { quiet = true, bar = true, name = whose.def.name .. ", later", grist = e.grist,
				hpScale = whose.hum.MaxHealth / whose.def.hp * C.hp, dmgScale = whose.dmgScale * C.dmg, copyOf = e })
			c.stunUntil, c.untilT = now() + 0.6, now() + C.life
			Combat.fx("copyin", { model = c.model, id = whose.id })
		end
	end)
end

--[[ Biscuits gets into his oven, waits for the buzzer and bursts out of it. The ring on the floor is how far it reaches; he can still be hit in
there, and stunning him brings him out early with nothing to show for it. ]]
local function bake(e)
	local O = e.def.oven
	e.busy = true
	halt(e)
	e.model:SetAttribute("Hid", true) -- client/Creatures puts his body away
	local at = e.root.Position
	Combat.fx("oven", { model = e.model, pos = at, radius = O.radius, dur = O.wait })
	task.spawn(function()
		local t0 = now()
		while now() - t0 < O.wait and e.alive and e.stunUntil <= now() do RunService.Heartbeat:Wait() end
		if not e.model.Parent then return end
		local done = e.alive and e.stunUntil <= now()
		e.model:SetAttribute("Hid", nil)
		Combat.fx("ovenout", { model = e.model, pos = at, radius = O.radius, burst = done })
		e.busy, e.lastOven, e.nextAttack = false, now(), now() + 1
		if not done then return end
		for _, pl in Combat.playersNear(at, O.radius) do Combat.damagePlayer(pl, e.def.dmg * O.dmg * e.dmgScale) end
	end)
end

--[[ Crowbar puts the bar up and waits. Anything fired into him comes back (server/Combat parry); a blow close to doesn't, and a stun knocks it down. ]]
local function guard(e)
	local G = e.def.guard
	e.busy, e.guardUntil = true, now() + G.hold
	halt(e)
	Combat.fx("guard", { model = e.model, dur = G.hold })
	task.spawn(function()
		while e.alive and e.guardUntil > now() and e.stunUntil <= now() do
			local r = targetPlayer(e)
			local flat = r and V(r.Position.X, e.root.Position.Y, r.Position.Z)
			if flat and (flat - e.root.Position).Magnitude > 0.5 then e.root.CFrame = CFrame.lookAt(e.root.Position, flat) end
			task.wait(0.05)
		end
		e.guardUntil, e.busy, e.lastGuard, e.nextAttack = nil, false, now(), now() + 0.4
		if e.model.Parent then Combat.fx("guardend", { model = e.model }) end
	end)
end

--[[ Sawbuck has been hurt, and time goes off: he and everybody near him are somewhere else for a moment (client/FX H.skip draws it), where nothing
can touch them, and come back to where they were standing a few seconds ago. ]]
local function skip(e)
	local K = e.def.skip
	local at, was = e.root.Position, nil
	for _, q in e.trail do if now() - q.t >= K.back then was = q.pos end end
	e.busy = true
	halt(e)
	local who, to = Combat.playersNear(at, K.radius), {}
	for _, pl in who do
		local st, h = Combat.state(pl), Combat.before(pl, K.back)
		st.iframe = math.max(st.iframe, now() + K.dur + 0.8)
		to[pl] = h and (h.pos - at).Magnitude < 90 and h.pos or nil
	end
	Combat.fx("skip", { model = e.model, pos = at, dur = K.dur, who = who })
	task.delay(K.dur, function()
		for pl, pos in to do
			local r = Combat.rootOf(pl)
			if not r or (r.Position - at).Magnitude > 150 then continue end -- gone, or on another floor by now
			local from = r.Position
			r.Parent:PivotTo(CFrame.new(pos) * r.CFrame.Rotation)
			r.AssemblyLinearVelocity = Vector3.zero
			Combat.fx("skipped", { pos = from, to = pos })
		end
		if not e.alive or not e.root.Parent then return end
		if was then
			Combat.fx("skipped", { pos = e.root.Position, to = was })
			e.model:PivotTo(CFrame.new(was) * e.root.CFrame.Rotation)
		end
		e.trail = {}
		e.busy, e.nextAttack = false, now() + 1.2
	end)
end

-- Level with a player's feet, `back` studs behind them: where Lil Cal and the rest blink to, and where Die lands.
local function behind(e, target, back)
	local th = target.Parent:FindFirstChildOfClass("Humanoid")
	local feet = target.Position.Y - target.Size.Y / 2 - (th and th.HipHeight or 0) -- stand him level with the target's feet, not its middle
	local p = target.Position - target.CFrame.LookVector * back
	return V(p.X, feet + e.hum.HipHeight + e.root.Size.Y / 2, p.Z), feet
end

--[[ Clover asks a riddle: he jigs with the pool balls going round his head (client/FX H.jig), and then they go out, a ring of them and a second one
through the gaps of the first. ]]
local JIG = 1.2
local function riddle(e)
	local D = e.def.riddle
	e.busy = true
	halt(e)
	Combat.fx("jig", { model = e.model, dur = JIG, n = D.n })
	task.delay(JIG, function()
		local turn = math.random() * math.pi
		for k = 0, 1 do
			if not e.alive or e.stunUntil > now() then break end
			local hit = {} -- shared: a ring hurts anyone once, however close they stand
			for i = 1, D.n do
				local a = (i + k / 2) / D.n * math.pi * 2 + turn
				Combat.projectile({ from = e.root.Position, dir = V(math.cos(a), 0, math.sin(a)), speed = 34, range = 55, radius = 1.2, color = B.hex("A357FF"),
					enemy = true, hit = hit, dmg = e.def.dmg * D.dmg * e.dmgScale, look = e.def.looks[i % #e.def.looks + 1] })
			end
			task.wait(0.55)
		end
		e.busy, e.lastRiddle, e.nextAttack = false, now(), now() + 0.8
	end)
end

--[[ Die sticks a pin in his doll and goes to a time where whoever it was is dead. He doesn't care for it there, so he pulls the pin out again and is back,
right beside them, with no idea what is going on: that is the moment to hit him. Stunned before the pin is in, he drops the doll. ]]
local function jump(e, target)
	local J = e.def.pins
	local pl = Players:GetPlayerFromCharacter(target.Parent)
	e.busy = true
	halt(e)
	Combat.fx("pin", { model = e.model, who = target.Parent, dur = J.wait })
	local function done(rest) e.busy, e.lastPin, e.nextAttack = false, now(), now() + rest end
	task.spawn(function()
		local t0 = now()
		while now() - t0 < J.wait and e.alive and e.stunUntil <= now() do RunService.Heartbeat:Wait() end
		if not e.alive or not e.root.Parent then return end
		if e.stunUntil > now() then
			Combat.fx("pinout", { model = e.model })
			done(1)
			return
		end
		local home = e.root.Position
		Combat.fx("flit", { model = e.model, pos = home })
		e.dummyImmune = true -- nobody can reach him
		e.model:SetAttribute("Hid", true) -- client/Creatures puts his body away
		e.root.Anchored = true
		e.root.CFrame += V(0, 150, 0) -- and out of the way of anything fired across where he was
		task.wait(J.gone)
		if not e.root.Parent then return end
		local r = pl and pl:GetAttribute("Run") == e.runId and Combat.rootOf(pl)
		local at, feet = home, home.Y - e.hum.HipHeight - e.root.Size.Y / 2
		if r then at, feet = behind(e, r, 3) end
		Combat.fx("pinback", { pos = V(at.X, feet, at.Z), radius = J.radius, dur = J.warn })
		task.wait(J.warn)
		if not e.root.Parent then return end
		local face = r and r.Parent and V(r.Position.X, at.Y, r.Position.Z) or at
		e.model:PivotTo((face - at).Magnitude > 0.5 and CFrame.lookAt(at, face) or CFrame.new(at))
		e.root.Anchored = false
		pcall(e.root.SetNetworkOwner, e.root, nil)
		e.model:SetAttribute("Hid", nil)
		e.dummyImmune = nil
		Combat.fx("pinland", { model = e.model, pos = V(at.X, feet, at.Z), radius = J.radius })
		for _, near in Combat.playersNear(at, J.radius) do Combat.damagePlayer(near, e.def.dmg * J.dmg * e.dmgScale) end
		e.stunUntil = math.max(e.stunUntil, now() + J.daze)
		done(J.daze + 0.5)
	end)
end

--[[ Fin sees your future go past him (client/FX H.future draws it: from you to where you'll be if you keep going), and is there to meet you. Three times, each
a fresh look. Don't be where he saw you. Stunning him ends it. ]]
local DASH = 0.42
local function foresee(e, target)
	local F = e.def.ahead
	e.busy = true
	task.spawn(function()
		for _ = 1, F.n do
			if not target.Parent or not e.alive or e.stunUntil > now() or (target.Position - e.root.Position).Magnitude > 80 then break end
			halt(e)
			local v = target.AssemblyLinearVelocity * V(1, 0, 1)
			local spot = target.Position + (v.Magnitude > 60 and v.Unit * 60 or v) * F.lead
			local th = target.Parent:FindFirstChildOfClass("Humanoid")
			local feet = target.Position.Y - target.Size.Y / 2 - (th and th.HipHeight or 0)
			Combat.fx("future", { model = e.model, who = target.Parent, to = V(spot.X, feet, spot.Z), radius = F.radius, dur = F.lead, dash = DASH })
			local t0, off = now(), false
			while now() - t0 < F.lead do
				if not e.alive or e.stunUntil > now() then off = true break end
				local to = V(spot.X, e.root.Position.Y, spot.Z)
				local far = (to - e.root.Position).Magnitude
				if now() - t0 < F.lead - DASH then
					if far > 0.5 then e.root.CFrame = CFrame.lookAt(e.root.Position, to) end
				elseif far > 1.5 then
					e.hum.WalkSpeed = math.clamp(far / math.max(0.05, F.lead - (now() - t0)), 10, 130)
					e.hum:MoveTo(to)
				end
				RunService.Heartbeat:Wait()
			end
			if off or not e.root.Parent then break end
			e.hum.WalkSpeed = e.def.speed
			halt(e)
			Combat.fx("bite", { model = e.model, pos = V(e.root.Position.X, feet, e.root.Position.Z) })
			for _, pl in Combat.playersNear(e.root.Position, F.radius) do Combat.damagePlayer(pl, e.def.dmg * F.dmg * e.dmgScale) end
			task.wait(0.4)
		end
		if not e.root.Parent then return end
		e.hum.WalkSpeed = e.def.speed
		e.busy, e.lastAhead, e.nextAttack = false, now(), now() + 1.2
	end)
end

--[[ Trace gets on your trail: the last few seconds of where you have been hang in the air behind you (client/FX H.past), and anything he does to that is done
to you, wherever you are by now. Lead it away from him. Stunning him loses it. ]]
local function follow(e, target)
	local P = e.def.past
	local pl = Players:GetPlayerFromCharacter(target.Parent)
	if not pl then return end
	e.busy = true
	local path = {}
	for s = P.keep, 0.25, -0.25 do -- it was there all along
		local h = Combat.before(pl, s)
		if h and (h.pos - target.Position).Magnitude < 60 and h.t > (path[#path] and path[#path].t or 0) then table.insert(path, { t = h.t, pos = h.pos }) end
	end
	local seed = {}
	for i, q in path do seed[i] = { now() - q.t, q.pos } end
	Combat.fx("past", { model = e.model, who = target.Parent, dur = P.dur, keep = P.keep, seed = seed })
	local function nearest() -- the bit of it closest to him; the newest half second is still you
		local best, bd
		for _, q in path do
			local d = ((q.pos - e.root.Position) * V(1, 0, 1)).Magnitude
			if now() - q.t > 0.5 and (not bd or d < bd) then best, bd = q, d end
		end
		return best, bd
	end
	task.spawn(function()
		local t0, blow = now(), now() + 0.6
		while now() - t0 < P.dur and e.alive and e.stunUntil <= now() do
			local r = Combat.rootOf(pl)
			if r ~= target or not target.Parent or (target.Position - e.root.Position).Magnitude > 120 then break end
			if #path == 0 or now() - path[#path].t > 0.1 then table.insert(path, { t = now(), pos = target.Position }) end
			while path[1] and now() - path[1].t > P.keep do table.remove(path, 1) end
			local q, d = nearest()
			if q and d <= P.reach then
				halt(e)
				local flat = V(q.pos.X, e.root.Position.Y, q.pos.Z)
				if (flat - e.root.Position).Magnitude > 0.5 then e.root.CFrame = CFrame.lookAt(e.root.Position, flat) end
				if now() >= blow then
					blow = now() + P.cd + 0.35
					Combat.fx("swat", { model = e.model })
					local at = now() + 0.35
					while now() < at and e.stunUntil <= now() do RunService.Heartbeat:Wait() end
					while path[1] and now() - path[1].t > P.keep do table.remove(path, 1) end
					local hit, near = nearest()
					if e.alive and e.root.Parent and e.stunUntil <= now() and hit and near <= P.reach + 1 and Combat.rootOf(pl) == target then
						Combat.fx("felt", { pos = hit.pos, who = target.Parent })
						Combat.damagePlayer(pl, e.def.dmg * P.dmg * e.dmgScale)
					end
				end
			elseif q then
				e.hum:MoveTo(q.pos)
			end
			RunService.Heartbeat:Wait()
		end
		if not e.root.Parent then return end
		Combat.fx("pastend", { model = e.model })
		e.busy, e.lastPast, e.nextAttack = false, now(), now() + 0.8
	end)
end

--[[ Stitch hangs up an effigy of himself and mends it, and so himself. It is a thing you can hit (server/Combat: that hurts him more than hitting him does,
and he gets nothing done for a moment). Stun him and he drops the whole job. ]]
local function mend(e)
	local M = e.def.mend
	e.busy = true
	halt(e)
	local side = math.random() < 0.5 and 1 or -1
	local at = e.root.CFrame * V(side * 5.2, 0, -2.6)
	e.root.CFrame = CFrame.lookAt(e.root.Position, V(at.X, e.root.Position.Y, at.Z))
	local doll = Enemies.spawn("effigy", CFrame.lookAt(at, V(e.root.Position.X, at.Y, e.root.Position.Z)), e.runId, { quiet = true, copyOf = e, grist = e.grist })
	doll.root.Anchored = true
	local feet = e.root.Position.Y - e.root.Size.Y / 2 - e.hum.HipHeight
	doll.model:PivotTo(doll.model:GetPivot() + V(0, feet + doll.root.Size.Y / 2 + doll.hum.HipHeight - doll.root.Position.Y, 0))
	doll.stunUntil, doll.untilT = math.huge, now() + M.dur + 1
	Combat.fx("mend", { model = e.model, dur = M.dur })
	task.spawn(function()
		local t0, steps = now(), math.floor(M.dur / 0.5)
		for i = 1, steps do
			while now() - t0 < i * 0.5 and e.alive and e.stunUntil <= now() do RunService.Heartbeat:Wait() end
			if not e.alive or not e.root.Parent or e.stunUntil > now() then break end
			if now() - (doll.tornT or 0) > 1 and e.hum.Health < e.hum.MaxHealth then
				local n = math.min(e.hum.MaxHealth * M.heal / steps, e.hum.MaxHealth - e.hum.Health)
				e.hum.Health += n
				Combat.fx("mended", { model = e.model, n = math.floor(n + 0.5) })
			end
		end
		if doll.alive then gone(doll) end
		if not e.root.Parent then return end
		Combat.fx("mendend", { model = e.model })
		e.busy, e.lastMend, e.nextAttack = false, now(), now() + 0.6
	end)
end

--[[ Matchsticks goes into one fire and comes out of another. He sets them round you; the one he is coming out of roars first (client/FX H.roar), and they
burn you if you stand in them. Get away from the one that is roaring. Stunning him puts them out. ]]
local function kindle(e, target)
	local Q = e.def.fires
	e.busy = true
	halt(e)
	local _, feet = behind(e, target, 0)
	local up = e.hum.HipHeight + e.root.Size.Y / 2
	local spots, turn = { V(e.root.Position.X, e.root.Position.Y - up, e.root.Position.Z) }, math.random() * math.pi * 2
	local rays = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Exclude
	rays.FilterDescendantsInstances = { e.model.Parent, target.Parent }
	for i = 1, Q.n do
		local a = turn + i / Q.n * math.pi * 2
		local at = V(target.Position.X + math.cos(a) * 7.5, feet, target.Position.Z + math.sin(a) * 7.5)
		local floor = workspace:Raycast(at + V(0, 5, 0), V(0, -12, 0), rays)
		if floor then table.insert(spots, floor.Position) end -- not out over the edge, and not under it
	end
	local out = false
	Combat.fx("fires", { model = e.model, spots = spots, near = Q.near })
	task.spawn(function() -- what they do to whoever stands in one
		task.wait(Q.warn)
		while not out and e.alive and e.root.Parent do
			local hit = {}
			for _, p in spots do
				for _, pl in Combat.playersNear(p + V(0, 3, 0), Q.near) do
					if not hit[pl] then hit[pl] = true Combat.damagePlayer(pl, e.def.dmg * Q.burn * e.dmgScale) end
				end
			end
			task.wait(0.5)
		end
	end)
	task.spawn(function()
		local at = 1
		local function wait4(secs)
			local t0 = now()
			while now() - t0 < secs do
				if not e.alive or not e.root.Parent or e.stunUntil > now() then return false end
				RunService.Heartbeat:Wait()
			end
			return true
		end
		if #spots > 1 and wait4(Q.warn) then
			for _ = 1, Q.hops do
				local best, near = nil, math.huge
				for i, p in spots do
					local d = i ~= at and target.Parent and (p - target.Position).Magnitude or math.huge
					if d < near then best, near = i, d end
				end
				if not best or near > 90 then break end
				Combat.fx("roar", { model = e.model, from = spots[at], pos = spots[best], radius = Q.radius, dur = Q.warn })
				if not wait4(Q.warn) then break end
				at = best
				local p = spots[at] + V(0, up, 0)
				local look = target.Parent and V(target.Position.X, p.Y, target.Position.Z) or p + e.root.CFrame.LookVector
				e.model:PivotTo((look - p).Magnitude > 0.5 and CFrame.lookAt(p, look) or CFrame.new(p) * e.root.CFrame.Rotation)
				halt(e)
				Combat.fx("outburst", { model = e.model, pos = spots[at], radius = Q.radius })
				for _, pl in Combat.playersNear(p, Q.radius) do Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
				if not wait4(0.55) then break end
			end
		end
		out = true
		Combat.fx("firesout", { model = e.model, tidy = e.alive and e.stunUntil <= now() })
		if not e.root.Parent then return end
		e.busy, e.lastFires, e.nextAttack = false, now(), now() + 1.2
	end)
end

--[[ Quarters puts his head down and runs at where you are standing (client/FX H.paw draws the way he'll go). He doesn't turn. Stunning him stops him. ]]
local function rush(e, target)
	local Q = e.def.rush
	e.busy = true
	halt(e)
	local from = e.root.Position
	local way = (target.Position - from) * V(1, 0, 1)
	local len = math.min(way.Magnitude + Q.past, 70)
	local dir = way.Magnitude > 0.5 and way.Unit or e.root.CFrame.LookVector
	e.root.CFrame = CFrame.lookAt(from, from + dir)
	local low = V(0, e.hum.HipHeight + e.root.Size.Y / 2, 0)
	Combat.fx("paw", { model = e.model, from = from - low, to = from + dir * len - low, wide = Q.wide, dur = Q.warn, run = len / Q.speed })
	task.spawn(function()
		local t0, hit = now(), {}
		while e.alive and e.root.Parent and e.stunUntil <= now() do
			local k = now() - t0 - Q.warn
			if k > 0 then
				local gone = (e.root.Position - from):Dot(dir)
				if gone > len - 1.5 or k > len / Q.speed + 0.5 then break end
				e.hum.WalkSpeed = Q.speed
				e.hum:Move(dir)
				for _, pl in Combat.playersNear(e.root.Position, Q.wide) do
					if not hit[pl] then hit[pl] = true Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
				end
			end
			RunService.Heartbeat:Wait()
		end
		if not e.root.Parent then return end
		e.hum.WalkSpeed = e.def.speed
		halt(e)
		e.root.AssemblyLinearVelocity *= V(0, 1, 0)
		Combat.fx("rushend", { model = e.model })
		e.busy, e.lastRush, e.nextAttack = false, now(), now() + 1.4
	end)
end

--[[ The Condesce lifts pieces of the ground without touching them (04870) and throws them one after another (client/FX H.hurl). Each is thrown at where
somebody is standing at that moment, and a ring shows it coming down: keep moving. Stunning her drops the ones she still has. ]]
local function hurl(e)
	local Q = e.def.hurl
	e.busy = true
	halt(e)
	local rays = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Exclude
	rays.FilterDescendantsInstances = { e.model.Parent }
	local from = {}
	for i = 1, Q.n do
		local a = (i - (Q.n + 1) / 2) * 0.75
		local at = e.root.CFrame * V(math.sin(a) * 9, 0, -math.cos(a) * 9)
		local floor = workspace:Raycast(at + V(0, 4, 0), V(0, -20, 0), rays)
		from[i] = floor and floor.Position or V(at.X, e.root.Position.Y - e.root.Size.Y / 2 - e.hum.HipHeight, at.Z)
	end
	Combat.fx("hurl", { model = e.model, spots = from, wait = Q.wait })
	task.spawn(function()
		local t0 = now()
		for i = 1, Q.n do
			while now() - t0 < Q.wait + (i - 1) * Q.gap and e.alive and e.root.Parent and e.stunUntil <= now() do RunService.Heartbeat:Wait() end
			if not e.alive or not e.root.Parent or e.stunUntil > now() then break end
			local who = {}
			for _, pl in Players:GetPlayers() do
				local r = (pl:GetAttribute("Run") or pl:GetAttribute("Zone")) == e.runId and Combat.rootOf(pl)
				if r and (r.Position - e.root.Position).Magnitude < 90 then table.insert(who, r) end
			end
			local r = who[(i - 1) % math.max(#who, 1) + 1] -- turn about, when there is more than one of you
			if not r then break end
			local floor = workspace:Raycast(r.Position, V(0, -30, 0), rays)
			local to = floor and floor.Position or r.Position - V(0, 3, 0)
			Combat.fx("hurled", { model = e.model, i = i, to = to, radius = Q.radius, dur = Q.fly })
			task.delay(Q.fly, function() -- it is on its way: nothing that happens to her stops it now
				for _, pl in Combat.playersNear(to + V(0, 3, 0), Q.radius) do Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
			end)
		end
		Combat.fx("hurlend", { model = e.model, off = not e.alive or e.stunUntil > now() })
		if not e.root.Parent then return end
		e.busy, e.lastHurl, e.nextAttack = false, now(), now() + 1.2
	end)
end

------------------------------------------------------------------ the two a session ends with
local function held(e, secs, stun) -- wait, unless he is stopped: by his own meteor, or (stun) by any stun at all
	local t0 = now()
	while now() - t0 < secs do
		if not e.alive or not e.root.Parent or (e.dazedUntil or 0) > now() or stun and e.stunUntil > now() then return false end
		RunService.Heartbeat:Wait()
	end
	return true
end
local function party(e) -- who he is fighting: { [player] = root }
	local out = {}
	for _, pl in Players:GetPlayers() do
		local r = (pl:GetAttribute("Run") or pl:GetAttribute("Zone")) == e.runId and Combat.rootOf(pl)
		if r then out[pl] = r end
	end
	return out
end
local function faceTo(e, p)
	local flat = V(p.X, e.root.Position.Y, p.Z)
	if (flat - e.root.Position).Magnitude > 0.5 then e.root.CFrame = CFrame.lookAt(e.root.Position, flat) end
end

-- The fight turns: a page of it (client/FX H.phase), nobody can be hurt while it is up, and what comes next comes at once.
local TURN = 2.2
local function turn(e)
	e.phase, e.busy = true, true
	halt(e)
	e.def = Bosses.after(e.id, e.def) -- the same person, but for a few numbers
	e.hum.WalkSpeed = e.def.speed
	Combat.fx("phase", { model = e.model, run = e.runId, big = e.def.phase.big, small = e.def.phase.small })
	for pl in party(e) do
		local st = Combat.state(pl)
		st.iframe = math.max(st.iframe, now() + TURN + 0.3)
	end
	task.delay(TURN, function()
		e.busy, e.lastMeteor, e.lastMiles, e.nextAttack = false, 0, 0, now() + 1
	end)
end

--[[ The Black King plays the board. The Battlefield is one: every square of a colour turns red, the sceptre comes down and they all jump, and then it is the
other colour's turn. The first is whichever you are standing on. Stand on the other, or be off the ground. A stun doesn't stop him: his own meteor does. ]]
local TILE = 19 -- server/World buildFloor: 12 by 12 of these about the middle
local function dark(e, p) return (math.floor((p.X - e.floor.X) / TILE) + math.floor((p.Z - e.floor.Z) / TILE)) % 2 end -- 0: a pale square, 1: a dark one
local function board(e, target)
	local Q = e.def.board
	e.busy = true
	halt(e)
	local side, n = dark(e, target.Position), Q.n + (e.phase and 1 or 0)
	task.spawn(function()
		for i = 1, n do
			local _, near = next(party(e))
			if near then faceTo(e, near.Position) end
			local warn = i == 1 and Q.warn or Q.again
			Combat.fx("board", { model = e.model, floor = e.floor, side = side, tile = TILE, dur = warn, rim = e.rim })
			if not held(e, warn) then Combat.fx("boardoff", { model = e.model }) break end
			for pl, r in party(e) do
				if dark(e, r.Position) == side and r.Position.Y - e.floor.Y < 6 then Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
			end
			if not held(e, Q.rest) then break end
			side = 1 - side
		end
		e.busy, e.lastBoard, e.nextAttack = false, now(), now() + 0.8
	end)
end

-- The Reckoning. It is his, but it doesn't care whose head it lands on.
local function reckoning(e)
	local Q = e.def.reck
	for _, r in party(e) do
		local at = r.Position - V(0, 2.5, 0)
		Combat.meteor(at)
		task.delay(1.4, function()
			if not e.alive or not e.root.Parent or (e.dazedUntil or 0) > now() - 2 then return end
			if ((e.root.Position - at) * V(1, 0, 1)).Magnitude > Q.near then return end
			e.dazedUntil = now() + Q.daze
			e.stunUntil = math.max(e.stunUntil, e.dazedUntil)
			e.backfires = (e.backfires or 0) + 1
			Combat.fx("backfire", { model = e.model })
			Combat.damageEnemy(e, e.hum.MaxHealth * Q.share)
		end)
	end
end

--[[ Jack comes through you on the wing, sword first, three times (client/FX H.stoop draws each lane). He doesn't turn once he has started. Stunning him stops it. ]]
local function stoop(e)
	local Q = e.def.stoop
	e.busy = true
	halt(e)
	local low = V(0, e.hum.HipHeight + e.root.Size.Y / 2, 0)
	task.spawn(function()
		for _ = 1, Q.n do
			local target = targetPlayer(e)
			if not target then break end
			local from = e.root.Position
			local way = (target.Position - from) * V(1, 0, 1)
			local dir = way.Magnitude > 0.5 and way.Unit or e.root.CFrame.LookVector
			local len = math.min(way.Magnitude + Q.past, 75)
			if e.floor then -- not into the edge of the world
				local to = from + dir * len - e.floor
				to = V(math.clamp(to.X, -104, 104), 0, math.clamp(to.Z, -104, 104)) + V(e.floor.X, from.Y, e.floor.Z)
				len = math.max((to - from).Magnitude, 4)
				dir = (to - from).Magnitude > 0.5 and (to - from).Unit or dir
			end
			faceTo(e, from + dir)
			Combat.fx("stoop", { model = e.model, from = from - low, to = from + dir * len - low, wide = Q.wide, dur = Q.warn, run = len / Q.speed })
			if not held(e, Q.warn, true) then break end
			local t0, hit = now(), {}
			e.hum.WalkSpeed = Q.speed
			while e.alive and e.root.Parent and e.stunUntil <= now() and now() - t0 < len / Q.speed + 0.35 and (e.root.Position - from):Dot(dir) < len - 2 do
				e.hum:Move(dir)
				for _, pl in Combat.playersNear(e.root.Position, Q.wide) do
					if not hit[pl] then hit[pl] = true Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
				end
				RunService.Heartbeat:Wait()
			end
			if not e.root.Parent then return end
			e.hum.WalkSpeed = e.def.speed
			halt(e)
			e.root.AssemblyLinearVelocity *= V(0, 1, 0)
			if not held(e, Q.rest, true) then break end
		end
		if not e.root.Parent then return end
		e.busy, e.lastStoop, e.nextAttack = false, now(), now() + 1.2
	end)
end

--[[ "No one can escape the miles." (6850) He holds up the ring, and red comes out of the ground at his feet: branches that crawl after whoever is nearest, fork, and
stay where they have been until they wither. Touching one hurts; they are low enough to jump. The branches are worked out here and sent as pieces
(client/FX H.miles). While they are out he is busy with them: that is the moment to go for him. ]]
local PIECE = 0.15 -- seconds of growing in each piece
local milesId = 0
local function miles(e)
	local Q = e.def.miles
	e.busy = true
	halt(e)
	milesId += 1
	local id = milesId
	Combat.fx("ringup", { model = e.model, dur = Q.wait })
	task.spawn(function()
		if not held(e, Q.wait, true) then
			if not e.root.Parent then return end
			Combat.fx("ringoff", { model = e.model })
			e.busy, e.lastMiles, e.nextAttack = false, now() - Q.every + 6, now() + 0.6 -- he will try again
			return
		end
		local y = e.root.Position.Y - e.root.Size.Y / 2 - e.hum.HipHeight
		local middle = V(e.root.Position.X, y, e.root.Position.Z)
		local heads, pieces, hurt = {}, {}, {}
		for i = 1, Q.n do
			local a = (i + math.random() * 0.4) / Q.n * math.pi * 2
			heads[i] = { pos = middle, dir = V(math.cos(a), 0, math.sin(a)), wide = 1.7, wind = math.random() * 6 }
		end
		local t0, grown = now(), 0
		while e.alive and e.root.Parent and now() - t0 < Q.grow + Q.stay do
			if now() - t0 >= grown * PIECE and grown * PIECE < Q.grow then
				grown += 1
				local new, forks = {}, {}
				for _, h in heads do
					local near, bd
					for _, r in party(e) do
						local d = (r.Position - h.pos) * V(1, 0, 1)
						if not bd or d.Magnitude < bd then near, bd = d, d.Magnitude end
					end
					local a = math.atan2(h.dir.Z, h.dir.X)
					if near and bd > 1 and grown > 3 then -- straight out first, then after you
						local off = (math.atan2(near.Z, near.X) - a + math.pi) % (2 * math.pi) - math.pi
						a += math.clamp(off, -Q.turn * PIECE, Q.turn * PIECE)
					end
					a += math.sin(grown * 1.3 + h.wind) * 0.22 -- they never run straight
					h.dir = V(math.cos(a), 0, math.sin(a))
					local to = h.pos + h.dir * Q.speed * PIECE
					if e.floor then to = V(math.clamp(to.X, e.floor.X - 112, e.floor.X + 112), y, math.clamp(to.Z, e.floor.Z - 112, e.floor.Z + 112)) end
					table.insert(pieces, { h.pos, to, h.wide })
					for _, v in { h.pos.X, h.pos.Z, to.X, to.Z, h.wide } do table.insert(new, v) end
					h.pos, h.wide = to, math.max(h.wide - 0.055, 0.5)
					if (grown == 6 or grown == 12) and #heads + #forks < 9 then
						local b = a + (math.random() < 0.5 and 0.8 or -0.8)
						table.insert(forks, { pos = to, dir = V(math.cos(b), 0, math.sin(b)), wide = h.wide * 0.75, wind = math.random() * 6 })
					end
				end
				for _, h in forks do table.insert(heads, h) end
				Combat.fx("miles", { pos = middle, id = id, y = y, new = new, dur = PIECE })
			end
			for pl, r in party(e) do
				if now() < (hurt[pl] or 0) or r.Position.Y - y > 4.2 then continue end -- feet over the top of them
				local p = V(r.Position.X, y, r.Position.Z)
				for _, q in pieces do
					local along = q[2] - q[1]
					local k = math.clamp((p - q[1]):Dot(along) / math.max(along:Dot(along), 0.01), 0, 1)
					if (q[1] + along * k - p).Magnitude < q[3] / 2 + 0.9 then
						hurt[pl] = now() + Q.cd
						Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
						break
					end
				end
			end
			RunService.Heartbeat:Wait()
		end
		Combat.fx("milesend", { pos = middle, id = id })
		if not e.root.Parent then return end
		e.busy, e.lastMiles, e.nextAttack = false, now(), now() + 0.8
	end)
end

------------------------------------------------------------------ the Midnight Crew (shared/Content has the pages)
local function solid(e) -- what is really there: not the enemies, not the players
	local rays = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Exclude
	local out = { e.model.Parent }
	for _, pl in Players:GetPlayers() do if pl.Character then table.insert(out, pl.Character) end end
	rays.FilterDescendantsInstances = out
	return rays
end
local function footing(e) return e.root.Position - V(0, e.root.Size.Y / 2 + e.hum.HipHeight, 0) end

--[[ Spades Slick waits for it. Once, twice or three times, so you can't count it, and he keeps close to you while he does; then the line, and one slice at
everybody round him. Dodge on the line. Stun him before he gets it out and he has lost his place. ]]
local function wit(e)
	local Q = e.def.wit
	e.busy = true
	task.spawn(function()
		local ok = true
		e.hum.WalkSpeed = Q.speed
		for i = 1, math.random(1, Q.most) do
			Combat.fx("wit", { model = e.model, radius = Q.radius, first = i == 1 })
			local t0 = now()
			while ok and now() - t0 < Q.beat do
				ok = e.alive and e.root.Parent and e.stunUntil <= now()
				local r = ok and targetPlayer(e)
				if r and (r.Position - e.root.Position).Magnitude > 6 then e.hum:MoveTo(r.Position) elseif ok then halt(e) end
				RunService.Heartbeat:Wait()
			end
			if not ok then break end
		end
		if not e.root.Parent then return end
		e.hum.WalkSpeed = e.def.speed
		if ok then
			halt(e)
			Combat.fx("witcue", { model = e.model, radius = Q.radius, dur = Q.cue })
			ok = held(e, Q.cue, true)
		end
		if ok then
			for _, pl in Combat.playersNear(e.root.Position, Q.radius) do Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
			held(e, Q.rest)
		else
			Combat.fx("witoff", { model = e.model })
		end
		e.busy, e.lastWit, e.lastBlink, e.nextAttack = false, now(), now(), now() + 0.4
	end)
end

--[[ Clubs Deuce throws his bombs about and then can't find the last one. It is under his hat. He runs at you to ask, and it goes off: on him, whoever else is there.
Get away from him, or stun him so that he has to stay where he is. ]]
local function bombs(e)
	local Q = e.def.bombs
	e.busy = true
	halt(e)
	Combat.fx("bombs", { model = e.model, dur = Q.wait })
	local rays = solid(e)
	task.spawn(function()
		local ok = held(e, Q.wait, true)
		for i = 1, Q.n do
			if not ok then break end
			local who = {}
			for _, r in party(e) do table.insert(who, r) end
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not r then break end
			local a = math.random() * math.pi * 2
			local floor = workspace:Raycast(r.Position + V(math.cos(a), 0, math.sin(a)) * (i == 1 and 0 or 6), V(0, -30, 0), rays)
			local to = floor and floor.Position or r.Position - V(0, 3, 0)
			faceTo(e, to)
			Combat.fx("bomb", { model = e.model, to = to, radius = Q.radius, fly = Q.fly, fuse = Q.fuse })
			task.delay(Q.fly + Q.fuse, function() -- lit: nothing that happens to him puts it out
				for _, pl in Combat.playersNear(to + V(0, 3, 0), Q.radius) do Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
			end)
			ok = held(e, Q.gap, true)
		end
		if ok then
			Combat.fx("hatbomb", { model = e.model, radius = Q.hatRadius, dur = Q.hat })
			local t0 = now()
			e.hum.WalkSpeed = Q.hatSpeed
			while e.alive and e.root.Parent and now() - t0 < Q.hat do
				local r = e.stunUntil <= now() and targetPlayer(e)
				if r and (r.Position - e.root.Position).Magnitude > 4 then e.hum:MoveTo(r.Position) else halt(e) end
				RunService.Heartbeat:Wait()
			end
			if not e.root.Parent then return end
			e.hum.WalkSpeed = e.def.speed
			halt(e)
			if e.alive then
				Combat.fx("hatgone", { model = e.model, radius = Q.hatRadius })
				for _, pl in Combat.playersNear(e.root.Position, Q.hatRadius) do Combat.damagePlayer(pl, e.def.dmg * Q.hatDmg * e.dmgScale) end
				e.stunUntil = math.max(e.stunUntil, now() + Q.daze)
				Combat.damageEnemy(e, e.hum.MaxHealth * Q.share)
			end
		end
		if not e.root.Parent then return end
		e.busy, e.lastBombs, e.nextAttack = false, now(), now() + 0.8
	end)
end

--[[ Hearts Boxcars' heart. The axe comes down and the floor beats: two rings, so close together that one jump clears both. Off the ground, or a long way off. ]]
local RIDGE = 1 -- half as wide as a ring is
local SEEN = 0.17 -- seconds a ring takes to show on a player's screen and their jump to show here, on top of the line's own
local function heartbeat(e)
	local Q = e.def.beat
	e.busy = true
	halt(e)
	task.spawn(function()
		for i = 1, Q.n do
			local dur = i == 1 and Q.wait or Q.rest
			local _, near = next(party(e))
			if near then faceTo(e, near.Position) end
			local mid = footing(e)
			Combat.fx("beat", { model = e.model, pos = mid, dur = dur, gap = Q.gap, speed = Q.speed, reach = Q.reach })
			if not held(e, dur, true) then
				if e.root.Parent then Combat.fx("beatoff", { model = e.model }) end
				break
			end
			task.spawn(function() -- on its way whatever happens to him
				local t0, hurt = now(), {}
				while now() - t0 < Q.reach / Q.speed + Q.gap + 0.4 do
					for pl, r in party(e) do
						local late = SEEN + math.clamp(pl:GetNetworkPing(), 0, 0.25) -- the ring as they see it, or nobody could jump it by eye
						if hurt[pl] or r.Position.Y - mid.Y > 4.2 then continue end
						local d = ((r.Position - mid) * V(1, 0, 1)).Magnitude
						for k = 0, 1 do
							local at = (now() - t0 - late - k * Q.gap) * Q.speed
							if at > 0 and at < Q.reach and math.abs(d - at) < RIDGE then
								hurt[pl] = true
								Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
								break
							end
						end
					end
					RunService.Heartbeat:Wait()
				end
			end)
		end
		if not e.root.Parent then return end
		e.busy, e.lastBeat, e.nextAttack = false, now(), now() + 1
	end)
end

--[[ Diamonds Droog shoots where the bullet holes already are. They come up all over the floor round you, but for a few clean places: stand in one. ]]
local function holes(e, target)
	local Q = e.def.holes
	e.busy = true
	halt(e)
	local rays = solid(e)
	local floor = workspace:Raycast(target.Position, V(0, -30, 0), rays)
	local mid = floor and floor.Position or target.Position - V(0, 3, 0)
	local clean, turn0 = {}, math.random() * math.pi * 2
	for try = 0, 23 do -- where somebody can stand, and can walk to
		if #clean >= Q.n then break end
		local a = turn0 + try * 2.4
		local at = mid + V(math.cos(a), 0, math.sin(a)) * (#clean == 0 and 8 or 9 + math.random() * 8)
		local under = workspace:Raycast(at + V(0, 5, 0), V(0, -8, 0), rays)
		if not under or math.abs(under.Position.Y - mid.Y) > 1 or workspace:Raycast(mid + V(0, 2, 0), at - mid, rays) then continue end
		local far = true
		for _, c in clean do if (c - at).Magnitude < Q.clear * 2 + 3 then far = false end end
		if far then table.insert(clean, V(at.X, mid.Y, at.Z)) end
	end
	if #clean == 0 then clean[1] = mid end
	faceTo(e, mid)
	Combat.fx("holes", { model = e.model, pos = mid, radius = Q.radius, clean = clean, clear = Q.clear, warn = Q.warn, dur = Q.dur })
	task.spawn(function()
		local ok, hurt = held(e, Q.warn, true), {}
		local t0 = now()
		while ok and now() - t0 < Q.dur do
			for pl, r in party(e) do
				if (hurt[pl] or 0) > now() or ((r.Position - mid) * V(1, 0, 1)).Magnitude > Q.radius then continue end
				local safe = false
				for _, c in clean do if ((r.Position - c) * V(1, 0, 1)).Magnitude < Q.clear + 0.6 then safe = true end end
				if not safe then
					hurt[pl] = now() + Q.cd
					Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
				end
			end
			RunService.Heartbeat:Wait()
			ok = e.alive and e.root.Parent and e.stunUntil <= now()
		end
		if not e.root.Parent then return end
		if not ok then Combat.fx("holesoff", { model = e.model }) end
		e.busy, e.lastHoles, e.lastBlink, e.nextAttack = false, now(), now(), now() + 0.9
	end)
end

------------------------------------------------------------------ Bro, Lil Cal and Snowman (shared/Content has the pages)
local function stand(mid, dir, far, rays) -- as far along dir from mid as there is floor, and nothing in the way
	local wall = workspace:Raycast(mid + V(0, 3, 0), dir * far, rays)
	if wall then far = wall.Distance - 2.5 end
	while far > 3 do
		local under = workspace:Raycast(mid + dir * far + V(0, 4, 0), V(0, -9, 0), rays)
		if under and math.abs(under.Position.Y - mid.Y) < 3 then return under.Position end
		far -= 4
	end
	return mid
end
local function from(p, a, b) -- how far p is from the line a to b, seen from above
	local ab, ap = (b - a) * V(1, 0, 1), (p - a) * V(1, 0, 1)
	return (ap - ab * math.clamp(ap:Dot(ab) / math.max(ab:Dot(ab), 0.01), 0, 1)).Magnitude
end
local function foes(e) -- party(e), as a list of roots
	local list = {}
	for _, r in party(e) do table.insert(list, r) end
	return list
end

--[[ Bro goes through where you are from five sides before you have seen the first, and stands there with his back to you. The lines are still on the floor.
Be off them when he has done with his shades. A stun before that and none of it happened. ]]
local function cuts(e)
	local Q = e.def.cuts
	e.busy = true
	halt(e)
	local rays, low = solid(e), V(0, e.hum.HipHeight + e.root.Size.Y / 2, 0)
	Combat.fx("flashstep", { model = e.model, pos = footing(e), look = e.root.CFrame.LookVector })
	task.spawn(function()
		local ok, lines, spin = held(e, Q.wait, true), {}, math.random() * math.pi
		for i = 1, Q.n do
			local who = foes(e)
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not ok or not r then break end
			local floor = workspace:Raycast(r.Position, V(0, -14, 0), rays)
			local a = spin + i * math.pi / Q.n + (i % 2) * math.pi
			local dir = V(math.cos(a), 0, math.sin(a))
			local mid = (floor and floor.Position or r.Position - V(0, 3, 0)) + V(-dir.Z, 0, dir.X) * (i > #who and (math.random() - 0.5) * 7 or 0)
			local p, q = stand(mid, -dir, Q.reach, rays), stand(mid, dir, Q.reach, rays)
			if (q - p).Magnitude > 6 then
				table.insert(lines, { p, q })
				Combat.fx("cutline", { model = e.model, from = p, to = q, wide = Q.wide, was = e.root.Position })
				e.model:PivotTo(CFrame.lookAlong(q + low, dir))
			end
			ok = held(e, Q.gap, true)
		end
		if ok and #lines > 0 then
			Combat.fx("cutwait", { model = e.model })
			ok = held(e, Q.hang, true)
		end
		if ok then
			Combat.fx("cutall", { model = e.model })
			for pl, r in party(e) do
				for _, l in lines do
					if from(r.Position, l[1], l[2]) < Q.wide / 2 + 0.8 and math.abs(r.Position.Y - l[1].Y) < 9 then
						Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
						break
					end
				end
			end
			held(e, Q.rest)
		elseif e.root.Parent then
			Combat.fx("cutoff", { model = e.model })
		end
		if not e.root.Parent then return end
		e.busy, e.lastCuts, e.lastBlink, e.nextAttack = false, now(), now(), now() + 0.3
	end)
end

--[[ Lil Cal is only a puppet. He lies there. Then he isn't there, and he is behind you: turn round (or hit him) and he is only a puppet again. Don't, and he
hugs you. Three goes, each shorter; with more than one of you he takes turns. ]]
local function haunt(e)
	local Q = e.def.haunt
	e.busy = true
	halt(e)
	Combat.fx("haunt", { model = e.model })
	local rays = solid(e)
	task.spawn(function()
		local ok, caught = held(e, Q.limp, true), false
		for i, wait in Q.wait do
			local who = foes(e)
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not ok or not r then break end
			local to = behind(e, r, Q.back)
			local wall = workspace:Raycast(r.Position, (to - r.Position) * V(1, 0, 1), rays)
			if wall then to = behind(e, r, math.max(wall.Distance - 1.5, 1.5)) end
			if not workspace:Raycast(to, V(0, -12, 0), rays) then to = behind(e, r, 2) end -- not off the edge
			Combat.fx("peek", { model = e.model, from = e.root.Position, to = to, who = r.Parent, dur = wait })
			e.model:PivotTo(CFrame.lookAt(to, V(r.Position.X, to.Y, r.Position.Z)))
			halt(e)
			local t0, hp = now(), e.hum.Health
			while ok and not caught and now() - t0 < wait do
				RunService.Heartbeat:Wait()
				ok = e.alive and e.root.Parent
				if not ok then break end
				local d = r.Parent and (e.root.Position - r.Position) * V(1, 0, 1)
				caught = d and d.Magnitude > 0.5 and r.CFrame.LookVector:Dot(d.Unit) > 0.5 or e.hum.Health < hp or e.stunUntil > now()
				faceTo(e, r.Position)
			end
			if caught or not ok then break end
			Combat.fx("hug", { model = e.model, pos = e.root.Position })
			for _, pl in Combat.playersNear(e.root.Position, Q.reach) do Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
			ok = held(e, 0.5)
		end
		if not e.root.Parent then return end
		if caught and e.alive then
			Combat.fx("caught", { model = e.model, dur = Q.daze })
			e.stunUntil = math.max(e.stunUntil, now() + Q.daze)
			Combat.damageEnemy(e, e.hum.MaxHealth * Q.share)
		else
			Combat.fx("hauntoff", { model = e.model })
		end
		e.busy, e.lastHaunt, e.lastBlink, e.nextAttack = false, now(), now(), now() + 0.6
	end)
end

--[[ Snowman's whip, three times, each along a lane at where you are when it goes up: step aside. A stun stops it. ]]
local function lash(e)
	local Q = e.def.lash
	e.busy = true
	halt(e)
	task.spawn(function()
		local ok = true
		for i = 1, Q.n do
			local r = targetPlayer(e)
			if not ok or not r then break end
			faceTo(e, r.Position)
			local p = footing(e)
			local way = e.root.CFrame.LookVector * V(1, 0, 1)
			local q = p + way.Unit * Q.reach
			Combat.fx("lash", { model = e.model, from = p, to = q, wide = Q.wide, dur = Q.warn })
			ok = held(e, Q.warn, true)
			if not ok then
				if e.root.Parent then Combat.fx("lashoff", { model = e.model }) end
				break
			end
			task.delay(SEEN, function() -- when they see it land (as with the rings)
				for pl, o in party(e) do
					if from(o.Position, p, q) < Q.wide / 2 + 0.8 and math.abs(o.Position.Y - p.Y) < 9 then Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale) end
				end
			end)
			ok = held(e, i < Q.n and Q.gap or Q.rest, true)
		end
		if not e.root.Parent then return end
		e.busy, e.lastLash, e.lastBlink, e.nextAttack = false, now(), now(), now() + 0.4
	end)
end

--[[ Snowman breaks. The seven balls that have to go in before her stand in front of her for a moment, then roll about the table, turned back by its rails, while
she goes on fighting. Keep out of their way or jump them. e.table: half the size of the table round e.floor (server/Story); without one, a square round her. ]]
local function rack(e, target)
	local Q = e.def.rack
	e.busy = true
	halt(e)
	faceTo(e, target.Position)
	local low = footing(e)
	local mid = e.table and V(e.floor.X, low.Y, e.floor.Z) or low
	local half = (e.table or V(26, 0, 26)) - V(1, 0, 1) * Q.radius
	local at = low + e.root.CFrame.LookVector * V(1, 0, 1) * 8
	at = V(math.clamp(at.X, mid.X - half.X + 4, mid.X + half.X - 4), low.Y, math.clamp(at.Z, mid.Z - half.Z + 4, mid.Z + half.Z - 4))
	local balls, spin = {}, math.random() * math.pi
	for i = 1, 7 do
		local a = spin + i * math.pi / 3
		balls[i] = { p = i == 7 and at or at + V(math.cos(a), 0, math.sin(a)) * Q.radius * 2, dir = V(math.cos(a + (i == 7 and 0.5 or 0)), 0, math.sin(a + (i == 7 and 0.5 or 0))), speed = Q.speed * (0.75 + math.random() * 0.4) }
	end
	Combat.fx("rack", { model = e.model, pos = at, balls = balls, warn = Q.warn, dur = Q.dur, mid = mid, half = half, radius = Q.radius })
	task.spawn(function()
		local ok = held(e, Q.warn, true)
		if not e.root.Parent then return end
		e.busy, e.lastRack, e.nextAttack = false, now(), now() + 0.8
		if not ok then Combat.fx("rackoff", { model = e.model, pos = at }) return end
		e.lastEight, e.lastLash = now(), now() - e.def.lash.every + 2.5 -- the whip while they roll, but not at once
		local t0, hurt = now(), {}
		while e.alive and e.root.Parent and now() - t0 < Q.dur do
			for pl, r in party(e) do
				if (hurt[pl] or 0) > now() or r.Position.Y - low.Y > 4.6 then continue end
				local t = now() - t0 - SEEN - math.clamp(pl:GetNetworkPing(), 0, 0.25)
				if t < 0 then continue end
				for _, b in balls do
					local p = Content.roll(b.p, b.dir, Content.rolled(b.speed, Q.dur, t), mid, half)
					if ((r.Position - p) * V(1, 0, 1)).Magnitude < Q.radius + 0.8 then
						hurt[pl] = now() + Q.cd
						Combat.damagePlayer(pl, e.def.dmg * Q.dmg * e.dmgScale)
						break
					end
				end
			end
			RunService.Heartbeat:Wait()
		end
		Combat.fx("rackoff", { model = e.model, pos = at })
	end)
end

local acts = require(script.Parent.AncestorFights)({ held = held, party = party, faceTo = faceTo, footing = footing })
local function act(e, Q) -- one of theirs (AncestorFights), from start to finish
	e.busy = true
	halt(e)
	task.spawn(function()
		local ok, err = pcall(acts[Q.id], e, Q)
		if not ok then warn("[Enemies]", Q.id, err) end
		if not e.root.Parent then return end
		e.busy, e.lastAct, e.nextAttack = false, now(), now() + 0.6
		e.acted[Q.id] = now()
	end)
end

local function bossThink(e, target)
	local def, t = e.def, now()
	if e.copyOf then return end
	if def.acts and target and not e.attacking and t - (e.lastAct or e.born) > 2.2 then
		e.acted = e.acted or {}
		for _, Q in def.acts do
			if t - (e.acted[Q.id] or e.born + (Q.late or 0)) > Q.every and (not Q.phase or e.phase) then act(e, Q) return end
		end
	end
	local hpFrac = e.hum.Health / e.hum.MaxHealth
	if def.phase and not e.phase and not e.attacking and hpFrac < def.phase.at then turn(e) return end
	if def.board and e.floor and target and not e.attacking and t - (e.lastBoard or e.born) > def.board.every then board(e, target) return end
	if def.miles and e.phase and target and not e.attacking and t - (e.lastMiles or 0) > def.miles.every then miles(e) return end
	if def.stoop and target and not e.attacking and t - (e.lastStoop or e.born) > def.stoop.every and (target.Position - e.root.Position).Magnitude < 70 then stoop(e) return end
	if def.summon and t - e.lastSummon > 14 then
		e.lastSummon = t
		local count = 0
		for o in Combat.enemies do if o.runId == e.runId then count += 1 end end
		if count < 12 then
			for i = 1, 3 do
				local a = i * 2.1
				Enemies.spawn("imp", CFrame.new(e.root.Position + V(math.cos(a) * 12, 2, math.sin(a) * 12)), e.runId,
					{ grist = Content.grist[16], hpScale = e.dmgScale })
			end
		end
	end
	if def.eightball and t - (e.lastEight or 0) > (hpFrac < 0.6 and 4.5 or 7) then -- eight shots in a ring: the eight ball, broken
		e.lastEight = t
		local from = e.root.Position
		Combat.fx("telegraph", { kind = "circle", pos = from, radius = 6, dur = 0.7, model = e.model })
		task.delay(0.7, function()
			if not e.alive then return end
			for i = 1, 8 do
				local a = i / 8 * math.pi * 2 + t
				Combat.projectile({ from = from + V(0, 1, 0), dir = V(math.cos(a), 0, math.sin(a)), speed = 42, range = 70, radius = 1.6,
					color = B.hex("2E9A4A"), enemy = true, dmg = def.dmg * 0.7 * e.dmgScale })
			end
		end)
	end
	if def.zip and target and not e.attacking and t - (e.lastZip or e.born) > def.zip and (target.Position - e.root.Position).Magnitude < 40 then zip(e, target) end
	if def.copies and target and not e.attacking and t - (e.lastRing or e.born) > def.copies.every and copiesOf(e) < def.copies.max then ringUp(e) return end
	if def.oven and target and not e.attacking and t - (e.lastOven or e.born) > def.oven.every and (target.Position - e.root.Position).Magnitude < 24 then bake(e) return end
	if def.guard and target and not e.attacking and t - (e.lastGuard or e.born) > def.guard.every and (target.Position - e.root.Position).Magnitude < 60 then guard(e) return end
	if def.luck then
		if e.leaves == 0 and t > e.leavesBack then e.leaves = def.luck.leaves end
		if e.leaves > (e.leavesSeen or 0) then Combat.fx("leaves", { model = e.model, n = e.leaves }) end
		e.leavesSeen = e.leaves
	end
	if def.riddle and target and not e.attacking and t - (e.lastRiddle or e.born) > def.riddle.every and (target.Position - e.root.Position).Magnitude < 45 then riddle(e) return end
	if def.pins and target and not e.attacking and t - (e.lastPin or e.born) > def.pins.every and (target.Position - e.root.Position).Magnitude < 60 then jump(e, target) return end
	if def.ahead and target and not e.attacking and t - (e.lastAhead or e.born) > def.ahead.every and (target.Position - e.root.Position).Magnitude < 50 then foresee(e, target) return end
	if def.past and target and not e.attacking and t - (e.lastPast or e.born) > def.past.every and (target.Position - e.root.Position).Magnitude < 60 then follow(e, target) return end
	if def.mend and target and not e.attacking and hpFrac < 0.9 and t - (e.lastMend or e.born) > def.mend.every and (target.Position - e.root.Position).Magnitude < 45 then mend(e) return end
	if def.fires and target and not e.attacking and t - (e.lastFires or e.born) > def.fires.every and (target.Position - e.root.Position).Magnitude < 60 then kindle(e, target) return end
	if def.rush and target and not e.attacking and t - (e.lastRush or e.born) > def.rush.every and (target.Position - e.root.Position).Magnitude < 50 then rush(e, target) return end
	if def.hurl and target and not e.attacking and t - (e.lastHurl or e.born) > def.hurl.every and (target.Position - e.root.Position).Magnitude < 60 then hurl(e) return end
	if def.cuts and target and not e.attacking and t - (e.lastCuts or e.born) > def.cuts.every and (target.Position - e.root.Position).Magnitude < 45 then cuts(e) return end
	if def.haunt and target and not e.attacking and t - (e.lastHaunt or e.born) > def.haunt.every and (target.Position - e.root.Position).Magnitude < 60 then haunt(e) return end
	if def.rack and target and not e.attacking and hpFrac < def.rack.at and t - (e.lastRack or e.born) > def.rack.every then rack(e, target) return end
	if def.lash and target and not e.attacking and t - (e.lastLash or e.born) > def.lash.every and (target.Position - e.root.Position).Magnitude < def.lash.reach then lash(e) return end
	if def.wit and target and not e.attacking and t - (e.lastWit or e.born) > def.wit.every and (target.Position - e.root.Position).Magnitude < 40 then wit(e) return end
	if def.bombs and target and not e.attacking and t - (e.lastBombs or e.born) > def.bombs.every and (target.Position - e.root.Position).Magnitude < 60 then bombs(e) return end
	if def.beat and target and not e.attacking and t - (e.lastBeat or e.born) > def.beat.every and (target.Position - e.root.Position).Magnitude < 34 then heartbeat(e) return end
	if def.holes and target and not e.attacking and t - (e.lastHoles or e.born) > def.holes.every and (target.Position - e.root.Position).Magnitude < 60 then holes(e, target) return end
	if def.skip then
		e.trail = e.trail or {}
		table.insert(e.trail, { t = t, pos = e.root.Position })
		while t - e.trail[1].t > def.skip.back + 2 do table.remove(e.trail, 1) end
		local due = math.floor((1 - hpFrac) / def.skip.every + 1e-3) -- a big hit that takes him past two of them still only sets it off once
		if due > (e.skips or 0) and not e.attacking then e.skips = due skip(e) return end
	end
	if def.reck and e.phase and t - e.lastMeteor > def.reck.every then e.lastMeteor = t reckoning(e) end
	if def.blink and target and t - e.lastBlink > def.blink then
		e.lastBlink = t
		local to = behind(e, target, 5)
		Combat.fx("blink", { pos = e.root.Position, to = to, model = e.model, color = "111111" })
		e.model:PivotTo(CFrame.lookAt(to, V(target.Position.X, to.Y, target.Position.Z)))
		e.nextAttack = math.max(e.nextAttack, now() + 0.3)
	end
end

task.spawn(function()
	while true do
		task.wait(0.15)
		local t = now()
		for e in Combat.enemies do
			if not e.alive or e.dummy or not e.root.Parent then continue end
			if e.copyOf and (not e.copyOf.alive or t > e.untilT) then gone(e) continue end
			if e.stunUntil > t then
				local v = e.root.AssemblyLinearVelocity
				if math.abs(v.Y) < 2 and (v * V(1, 0, 1)).Magnitude <= e.hum.WalkSpeed + 1 then halt(e) else e.hum:Move(Vector3.zero) end -- walking stops here; being knocked about doesn't
				if e.def.copies and not e.copyOf and (e.busy or copiesOf(e) > 0) and not e.dropped then -- the timer is out of his hand
					e.dropped, e.lastRing = true, t
					Combat.fx("fumble", { model = e.model })
					for c in Combat.enemies do if c.copyOf == e then gone(c) end end
				end
				continue
			end
			e.dropped = nil
			if e.busy then continue end -- zip, ringUp, bake, jump... has the reins
			local targetPos, foe, dist
			if Combat.isAlly(e) then
				foe, dist = targetEnemy(e)
				targetPos = foe and foe.root.Position
			elseif e.tauntUntil and e.tauntUntil > t then
				targetPos, dist = e.tauntPos, (e.tauntPos - e.root.Position).Magnitude
				if dist < 6 then e.hum:Move(Vector3.zero) continue end
			else
				local r
				r, dist = targetPlayer(e)
				targetPos = r and r.Position
				if e.def.boss then bossThink(e, r) end
				if e.busy then continue end
			end
			if not targetPos and e.leash and (e.root.Position - e.home).Magnitude > 4 then -- nobody close: wander back to the camp
				e.hum:MoveTo(e.home)
				continue
			end
			if not targetPos then
				e.hum:Move(Vector3.zero)
				if e.walk and e.walk.IsPlaying then e.walk:Stop() end
				continue
			end
			local reach = e.def.range + (foe and foe.radius or 0)
			if dist > reach * 0.9 then
				if not e.attacking then
					if Enemies.pace and not e.def.boss then e.hum.WalkSpeed = e.def.speed * Enemies.pace(e) end
					e.hum:MoveTo(targetPos)
				end
				if e.walk and not e.walk.IsPlaying then e.walk:Play() end
			else
				e.hum:Move(Vector3.zero)
				if e.walk and e.walk.IsPlaying then e.walk:Stop() end
				local flat = V(targetPos.X, e.root.Position.Y, targetPos.Z)
				if (flat - e.root.Position).Magnitude > 0.5 then e.root.CFrame = CFrame.lookAt(e.root.Position, flat) end
				local flung = not e.def.boss and math.abs(e.root.AssemblyLinearVelocity.Y) > 12 -- nobody winds up while they are being thrown through the air
				if t >= e.nextAttack and not e.attacking and not flung and not (e.tauntUntil and e.tauntUntil > t) then
					attack(e, targetPos, foe)
				end
			end
		end
	end
end)

Enemies.faceTo = faceTo -- server/Archive: Darkleer's last arrow
return Enemies
