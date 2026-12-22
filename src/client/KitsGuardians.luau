--[[ The guardians' own combat presentation (loaded by client/Kits). Presentation only.

  Bro      - Flash-stepping: he is already somewhere else. Afterimages left in a line, the cut drawn after him as a
             thin orange stroke, puppets thrown. (Dirk's cuts split in two; Bro's leave a trail of where he was.) Lil Cal, when he isn't.
  Mom      - A rifle that fires thin pink lasers with a six-point bloom at the muzzle; the appearifier's green scan grid. And a mop.
  Grandpa  - Black-powder pistols: a flint spark, a big white cloud of smoke for every shot, tracks to the quarry and
             a trophy plaque when it falls. A steel trap for what he's waiting for.
  Dad      - Fists, a pipe, a fedora and a cake: smoke rings, a wrapped present that bursts in confetti, and a lot of pride. ]]

local Poses = require(script.Parent.Poses)

return function(T, add)
	local V, CF, A, TAU, hex = T.V, T.CF, T.A, T.TAU, T.hex
	local arc, hoop, stroke, bit, fadeOut, ghost, every = T.arc, T.hoop, T.stroke, T.bit, T.fadeOut, T.ghost, T.every
	local snd, pose, flat, mine, rootOf, FEET, UPRIGHT = T.snd, T.pose, T.flat, T.mine, T.rootOf, T.FEET, T.UPRIGHT
	local P, IDLE, clip, squat, spinKeys = Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys
	local H = require(script.Parent.KitsHelp)(T)
	local api, feetOf, glint, ring, letter, filmUlt, ink, ball = H.api, H.feetOf, H.glint, H.ring, H.letter, H.filmUlt, H.ink, H.ball
	local function muzzle(char, root, dir, left)
		local w = char:FindFirstChild("Weapon")
		local m = w and w:FindFirstChild(left and "MuzzleL" or "Muzzle")
		return m and m.Position or root.Position + dir * 2
	end

	------------------------------------------------------------------ BRO
	local BROO, SHADE, SMUP1, SMUP2 = "E8720C", "1A1A1A", "FF8A3A", "6FB8FF"

	local function smuppet(a, b, color, dur) -- a puppet flung end over end: a round body and two floppy legs
		local body = ball(a, 1, color, 0, "SmoothPlastic")
		local legs = { bit(V(0.3, 0.9, 0.3), CF(a), hex(color), 0, "SmoothPlastic"), bit(V(0.3, 0.9, 0.3), CF(a), hex(color), 0, "SmoothPlastic") }
		every(dur, function(t)
			local k = t / dur
			local cf = CF(a:Lerp(b, k) + V(0, math.sin(k * math.pi) * 2, 0)) * A(t * 12, t * 5, 0)
			body.CFrame = cf
			legs[1].CFrame, legs[2].CFrame = cf * CF(-0.25, -0.7, 0), cf * CF(0.25, -0.7, 0)
		end, function() fadeOut(body, 0.15) for _, l in legs do fadeOut(l, 0.15) end end)
	end
	local function step(char, from, to, n, color) -- afterimages strung out along the way he went
		local root = rootOf(char)
		for i = 0, n - 1 do
			task.delay(i * 0.01, function()
				if not root.Parent then return end
				local g = ghost(char, color, 0.35, 0.35 + i * 0.1)
				local off = from:Lerp(to, i / n) - root.Position
				for _, p in g:GetChildren() do p.CFrame = p.CFrame + off end
			end)
		end
	end

	P.bro1 = clip({ 0.06, { RightShoulder = A(0.2, 0, -0.6), RightElbow = A(0.6, 0, 0), Waist = A(0, 0.6, 0), Neck = A(0, -0.4, 0) } },
		{ 0.18, { RightShoulder = A(1.4, 0, 1.4), RightElbow = A(0, 0, 0), Waist = A(0, -0.7, 0), Neck = A(0, 0.4, 0) } },
		{ 0.7, { RightShoulder = A(1.3, 0, 1.45), Waist = A(0, -0.7, 0), Neck = A(0, 0.4, 0) } })
	P.bro2 = clip({ 0.06, { RightShoulder = A(1.3, 0, 1.4), Waist = A(0, -0.6, 0) } },
		{ 0.18, { RightShoulder = A(1.5, 0, -1.3), RightElbow = A(0, 0, 0), Waist = A(0, 0.7, 0), Neck = A(0, -0.4, 0) } },
		{ 0.7, { RightShoulder = A(1.4, 0, -1.35), Waist = A(0, 0.7, 0) } })
	P.bro_ult = clip({ 0.2, { RightShoulder = A(0.1, 0, -0.2), Neck = A(0.05, 0, 0) } }, -- stood perfectly still
		{ 0.62, { RightShoulder = A(0.1, 0, -0.2), Neck = A(0.05, 0, 0), RightElbow = A(0.3, 0, 0) } },
		{ 0.66, squat({ RightShoulder = A(1.6, 0, 1.5), Waist = A(0, -0.8, 0), Neck = A(0, 0.6, 0) }, 0.5, 0.4) },
		{ 0.95, squat({ RightShoulder = A(1.5, 0, 1.5), Waist = A(0, -0.8, 0) }, 0.45, 0.4) })
	local calReady -- he takes about a second to sculpt the first time, so it is done as soon as anyone is Bro
	local function warmCal()
		if calReady ~= nil then return end
		calReady = false
		task.spawn(function() calReady = pcall(function() require(script.Parent.Underlings).new("lilcal", 1):Destroy() end) end)
	end
	IDLE.bro = function(t) warmCal() return { RightShoulder = A(0.05, 0, -0.1), LeftShoulder = A(0.05, 0, 0.1), Waist = A(0, 0, 0), Neck = A(0, 0, 0) } end -- does not move. at all.
	IDLE.bro_ready = function(t) return { RightShoulder = A(0.3, 0, -0.5), RightElbow = A(0.4, 0, 0), Waist = A(0, 0.3, 0), Neck = A(0, -0.2, 0) } end

	P.bro3 = clip({ 0.06, { RightShoulder = A(2.9, 0, 0.2), RightElbow = A(0.7, 0, 0), Waist = A(0.2, -0.2, 0) } }, -- straight down
		{ 0.24, squat({ RightShoulder = A(0.5, 0, -0.2), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.4, 0, -0.4), Waist = A(-0.45, 0.3, 0), Neck = A(0.35, -0.2, 0) }, 0.45, 0.5) },
		{ 0.75, squat({ RightShoulder = A(0.45, 0, -0.2), Waist = A(-0.4, 0.3, 0), Neck = A(0.35, -0.2, 0) }, 0.4, 0.5) })
	P.bro_split = clip({ 0.12, { RightShoulder = A(0.1, 0, -0.1), Neck = A(0.05, 0, 0) } }, -- behind them, in no hurry
		{ 0.42, { RightShoulder = A(3.0, 0, 0.1), RightElbow = A(0.8, 0, 0), LeftShoulder = A(2.9, 0, 0.3), LeftElbow = A(0.9, 0, 0), Waist = A(0.3, 0, 0), Neck = A(-0.1, 0, 0) } },
		{ 0.54, squat({ RightShoulder = A(0.35, 0, -0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.6, 0, 0.4), Waist = A(-0.6, 0, 0), Neck = A(0.5, 0, 0) }, 0.7, 0.5) },
		{ 0.82, squat({ RightShoulder = A(0.3, 0, -0.1), LeftShoulder = A(0.5, 0, 0.4), Waist = A(-0.55, 0, 0), Neck = A(0.5, 0, 0) }, 0.65, 0.5) })
	Poses.solo[P.bro_split] = true

	local function broSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local at = d.blink or root.Position
		local o = CFrame.lookAlong(at, d.dir or root.CFrame.LookVector)
		if d.blink then
			step(char, d.from, d.blink, d.heavy and 5 or 3, d.heavy and SHADE or BROO)
			snd(char, "whoosh", 0.14, 1.9)
		end
		if d.heavy then
			pose(char, "bro_split", 0.85)
			glint(at + V(0, 2.4, 0) + o.LookVector * 0.6, 1.1, "FFFFFF", 0.35, 0.12) -- the shades catch the light
			task.delay(d.wait, function()
				if not root.Parent then return end
				for i = -1, 1 do stroke((o * CF(i * 0.5, 7, -3.5 + math.abs(i))).Position, (o * CF(i * 0.9, FEET + 0.1, -5 + math.abs(i))).Position, i == 0 and "FFFFFF" or BROO, 0.34 - math.abs(i) * 0.14, 0.4, 0) end
				stroke((o * CF(0, FEET + 0.15, -1)).Position, (o * CF(0, FEET + 0.15, -11)).Position, BROO, 0.3, 0.5, 0.1, 0.04) -- and the roof, a bit
				T.smoke((o * CF(0, FEET + 0.3, -5)).Position, "B0A090", 6, 1.8, 7, 0.5)
				snd(char, "slash", 0.34, 0.8)
				snd(char, "thunder", 0.14, 1.9, 0.03)
				if mine(char) then api().shake(0.24, 0.14) api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, "bro" .. combo, combo == 3 and 0.42 or 0.3)
		snd(char, "slash", 0.16 + (combo == 3 and 0.06 or 0), combo == 3 and 1.2 or 1.4 + combo * 0.1)
		task.delay(0.08, function()
			if not root.Parent then return end
			-- the cut is drawn after he is through it: one fine line, a beat late
			if combo == 3 then
				for i = 0, 1 do stroke((o * CF(0.3 * i, 4.5, -2.4)).Position, (o * CF(-0.2 * i, -2.4, -3.6)).Position, i == 0 and BROO or "FFFFFF", 0.2 - i * 0.1, 0.32, 0) end
				if mine(char) then api().punch(1.5) end
			else
				local s = combo == 2 and -1 or 1
				stroke((o * CF(s * -3.4, 0.2, -2.8)).Position, (o * CF(s * 3.4, 1.8, -2.8)).Position, BROO, 0.17, 0.3, 0)
				stroke((o * CF(s * -2.6, 0.35, -2.75)).Position, (o * CF(s * 3, 1.75, -2.75)).Position, "FFFFFF", 0.06, 0.24, 0)
			end
		end)
	end
	local broAct = {
		cal = function(d) -- left standing where he was, looking at you
			local feet = d.from + V(0, FEET, 0)
			T.smoke(feet + V(0, 1, 0), "B0A090", 5, 1.8, 5, 0.45)
			snd(d.char, "spring", 0.12, 0.6)
			warmCal()
			if not calReady then return end
			local cal = require(script.Parent.Underlings).new("lilcal", 1)
			for _, p in cal:GetDescendants() do if p:IsA("BasePart") then p.CanCollide, p.CanQuery, p.CanTouch = false, false, false end end
			cal:PivotTo(CFrame.lookAlong(feet, d.dir))
			cal.Parent = T.folder
			every(d.dur, function() end, function()
				T.smoke(feet + V(0, 1.5, 0), "B0A090", 5, 1.8, 4, 0.4)
				cal:Destroy()
			end)
			-- he has their attention: two rings of it, coming in
			for i = 0, 1 do task.delay(i * 0.35, ring, feet + V(0, 0.2, 0), d.ring, 1, i == 0 and "3A6BFF" or BROO, 0.3, 0.4, 0.2) end
		end,
	}

	local broCast = {
		["Flash Step"] = function(char, root)
			local from = root.Position
			task.delay(0.12, function()
				if not root.Parent then return end
				step(char, from, root.Position, 6, BROO)
				T.smoke(from - V(0, 2.5, 0), "B0A090", 4, 1.5, 4, 0.4)
				snd(char, "whoosh", 0.2, 1.8)
			end)
		end,
		["Smuppet Storm"] = function(char, root)
			pose(char, "bro2", 0.5)
			local o = flat(root)
			for i = 1, 6 do
				task.delay(i * 0.06, function()
					if not root.Parent then return end
					smuppet((o * CF(0.6, 1.6, -1)).Position, (o * A(0, (i - 3.5) * 0.12, 0) * CF(0, 0, -18)).Position, i % 2 == 0 and SMUP1 or SMUP2, 0.45)
				end)
			end
			snd(char, "spring", 0.2, 1.1)
		end,
	}

	local function broUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "bro_ult", DUR)
		T.grade(root.Position, 80, { Saturation = -0.5, Contrast = 0.35, TintColor = Color3.fromRGB(255, 235, 215) }, 0.3, 1.5, 0.4)
		local centre = (o * CF(0, 0, -9)).Position
		-- he is everywhere round the target at once: afterimages ringed round it, then every cut lands together
		for i = 1, 10 do
			task.delay(0.3 + i * 0.09, function()
				if not root.Parent then return end
				local a = i / 10 * TAU
				local at = centre + V(math.cos(a) * 6, 0, math.sin(a) * 6)
				local g = ghost(char, i % 2 == 0 and BROO or SHADE, 1.2 - i * 0.05, 0.3)
				for _, p in g:GetChildren() do p.CFrame = CFrame.lookAt(at, centre) * root.CFrame:ToObjectSpace(p.CFrame) end
				snd(char, "whoosh", 0.12, 1.8 + i * 0.03)
			end)
		end
		for i = 1, 4 do task.delay(0.4 + i * 0.2, function() if root.Parent then smuppet(centre + V(0, 14, 0), centre + V((math.random() - 0.5) * 6, 0, (math.random() - 0.5) * 6), i % 2 == 0 and SMUP1 or SMUP2, 0.6) end end) end
		task.delay(1.6, function()
			if not root.Parent then return end
			for i = 1, 10 do
				local a = i / 10 * TAU
				stroke(centre + V(math.cos(a) * 7, 1 + (i % 3) * 0.6, math.sin(a) * 7), centre + V(-math.cos(a) * 7, 1.5 - (i % 3) * 0.4, -math.sin(a) * 7), i % 3 == 0 and "FFFFFF" or BROO, 0.14, 0.45, 0, i * 0.01)
			end
			ring(centre - V(0, 2.8, 0), 1, 12, BROO, 0.5, 0.35)
			api().flash(centre + V(0, 1, 0), "FFFFFF", 9)
			snd(char, "slash", 0.45, 0.8)
			snd(char, "thunder", 0.25, 1.6)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0.3, 2.3, -1.8), V(0.4, 2.35, -2), V(8, 4, -3), V(12, 10, -12), V(10, 12, -14) },
			{ V(0, 2.4, 0), V(0, 2.4, 0), V(0, 1, -9), V(0, 0, -9), V(0, 0, -9) }, 52)
	end
	add("bro", { swing = broSwing, act = broAct, cast = broCast, ult = broUlt, page = { line = "[S] BRO: ...", hit = 1.6 } })

	------------------------------------------------------------------ MOM
	local MPINK, LASER, APPGREEN, MWHITE = "FF6FB5", "FF9AD6", "38FF6A", "FFFFFF"

	local function bloom(cf, s, color, dur) -- a six-point star at the muzzle
		for i = 0, 2 do
			local b = bit(V(s * 0.12, s, 0.05), cf * A(0, 0, i * math.pi / 3), hex(color), 0.05)
			fadeOut(b, dur, { Size = V(0.02, s * 1.6, 0.05) })
		end
	end
	local function scan(cf, w, h, dur) -- the appearifier's scan: a green grid that sweeps down
		local rows = 6
		for i = 0, rows do
			local y = h / 2 - i * h / rows
			stroke((cf * CF(-w / 2, y, 0)).Position, (cf * CF(w / 2, y, 0)).Position, APPGREEN, 0.08, dur, 0.1, i * 0.03)
		end
		for i = 0, 4 do
			local x = -w / 2 + i * w / 4
			stroke((cf * CF(x, h / 2, 0)).Position, (cf * CF(x, -h / 2, 0)).Position, APPGREEN, 0.08, dur, 0.1)
		end
	end

	P.mom_shot = clip({ 0.12, { RightShoulder = A(1.75, 0, 0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(-0.35, 0, -0.75), LeftElbow = A(1.5, -0.9, 0), Waist = A(0.12, 0.45, 0.06), Neck = A(-0.05, -0.45, -0.1), RightHip = A(-0.15, 0, 0) } }, -- one hand. the other is on her hip
		{ 0.5, { RightShoulder = A(1.57, 0, 0.3), LeftShoulder = A(-0.35, 0, -0.75), LeftElbow = A(1.5, -0.9, 0), Waist = A(0.06, 0.35, 0.08), Neck = A(-0.05, -0.35, -0.12), RightHip = A(-0.15, 0, 0) } })
	P.mom_mop = clip({ 0.22, squat({ RightShoulder = A(1.0, 0, 1.0), RightElbow = A(0.5, 0, 0), LeftShoulder = A(1.3, 0, 0.7), LeftElbow = A(0.4, 0, 0), Waist = A(-0.15, -0.8, 0), Neck = A(0.1, 0.7, 0) }, 0.25, 0.4) },
		{ 0.62, squat({ RightShoulder = A(1.2, 0, -0.8), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.9, 0, -0.8), LeftElbow = A(0.6, 0, 0), Waist = A(-0.3, 0.8, 0), Neck = A(0.2, -0.6, 0) }, 0.45, 0.5) },
		{ 0.85, { RightShoulder = A(0.9, 0, -0.5), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.7, 0, -0.5), LeftElbow = A(0.7, 0, 0), Waist = A(-0.1, 0.4, 0), Neck = A(0.05, -0.3, 0.1) } })
	Poses.solo[P.mom_shot], Poses.solo[P.mom_mop] = true, true

	local function momShot(d)
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		pose(char, "mom_shot", 0.34)
		task.delay(0.08, function() -- FX.RAISED
			if not root.Parent then return end
			local at = muzzle(char, root, d.dir)
			local to = d.to or at + d.dir * (d.len or 40)
			bloom(CFrame.lookAt(at + d.dir * 0.6, at + d.dir * 2), 1.1, MPINK, 0.16)
			stroke(at, to, LASER, 0.16, 0.18, 0)
			stroke(at, to, MWHITE, 0.05, 0.14, 0)
			if d.to then glint(to - d.dir, 1, MPINK, 0.2) end
			snd(char, "ping", 0.08, 2)
		end)
	end
	local function momSwing(d) -- the mop
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		pose(char, "mom_mop", 0.55)
		H.hold(char, false)
		local stick = bit(V(0.16, 0.16, 5.4), CF(root.Position), hex("C8A070"), 0, "Wood")
		local head = { bit(V(0.9, 0.3, 0.4), CF(root.Position), hex("B0B4BC"), 0, "SmoothPlastic") }
		for i = 1, 5 do head[i + 1] = bit(V(0.24, 0.9, 0.24), CF(root.Position), hex(i % 2 == 0 and "F4F0E6" or "E2DCCC"), 0, "Fabric") end
		local right = char:FindFirstChild("RightHand")
		local last
		every(0.55, function(t)
			if not (right and right.Parent) then return false end
			local o = flat(root)
			local k = math.clamp((t - 0.1) / 0.26, 0, 1)
			local a = -1.25 + 2.5 * T.ease(k)
			local at = (o * A(0, -a, 0) * CF(0, FEET + 0.45, -5)).Position
			local grip = right.Position
			local away = (at - grip).Unit
			stick.CFrame = CFrame.lookAt(at - away * 2.7, at)
			head[1].CFrame = CFrame.lookAt(at, at + o.LookVector)
			for i = 2, 6 do head[i].CFrame = CFrame.lookAt(at, at + o.LookVector) * CF((i - 4) * 0.2, -0.25, 0) * A(0, 0, (k > 0 and k < 1 and 0.9 or 0.1) + (i - 4) * 0.12) end
			if last and (at - last).Magnitude > 0.8 then stroke(last, at, "D8F0FF", 0.5, 0.35, 0.3) last = at end
			last = last or at
		end, function()
			stick:Destroy() for _, p in head do p:Destroy() end
			H.hold(char, true)
		end)
		snd(char, "whoosh", 0.2, 0.9, 0.1)
		task.delay(d.over, function() if root.Parent and mine(char) then api().shake(0.14, 0.12) api().punch(2) end end)
	end
	local momAct = {
		down = function(d) -- found it
			glint(d.pos + V(0, 0.5, 0), 2.2, MWHITE, 0.28)
			ring(d.pos, 0.4, 2.6, MPINK, 0.2, 0.22)
			snd(d.char, "ping", 0.14, 1.5)
		end,
		floor = function(d) -- spotless
			local at = d.pos + V(0, FEET + 0.12, 0)
			local disc = bit(V(0.06, d.ring * 2, d.ring * 2), CF(at) * A(0, 0, math.pi / 2), hex("DDF2FF"), 1, "SmoothPlastic")
			disc.Shape, disc.Reflectance = Enum.PartType.Cylinder, 0.35
			T.tw(disc, 0.25, { Transparency = 0.55 })
			local edge = hoop(CF(at + V(0, 0.05, 0)), d.ring, MWHITE, 0.14, 0.35)
			local sign = {} -- she did put a sign out
			for i = 0, 1 do sign[i + 1] = bit(V(1.3, 2.2, 0.1), CF(at + V(0, 1, 0)) * A(0, 0.5 + i * math.pi, 0) * CF(0, 0, -0.45) * A(0.38, 0, 0), hex("FFD23A"), 0, "SmoothPlastic") end
			sign[3] = bit(V(0.16, 0.8, 0.12), sign[1].CFrame * CF(0, 0.25, -0.02), hex("1A1A1A"), 0, "SmoothPlastic")
			sign[4] = bit(V(0.16, 0.8, 0.12), sign[2].CFrame * CF(0, 0.25, -0.02), hex("1A1A1A"), 0, "SmoothPlastic")
			for i = 1, math.floor(d.dur / 0.45) do
				local a, r = math.random() * TAU, math.sqrt(math.random()) * d.ring * 0.85
				task.delay(i * 0.45 - 0.3, function() if disc.Parent then glint(at + V(math.cos(a) * r, 0.5, math.sin(a) * r), 0.8, MWHITE, 0.35) end end)
			end
			task.delay(d.dur, function() edge:fade(0.3) fadeOut(disc, 0.3) for _, p in sign do fadeOut(p, 0.2) end end)
		end,
		slip = function(d)
			local feet = d.pos + V(0, FEET + 0.4, 0)
			for i = -1, 1, 2 do stroke(feet + d.dir:Cross(V(0, 1, 0)) * i * 0.5 - d.dir, feet + d.dir:Cross(V(0, 1, 0)) * i * 0.5 + d.dir * 3.5 + V(0, 1.2, 0), MWHITE, 0.2, 0.3, 0.1) end
			for i = 1, 3 do glint(d.pos + V(math.cos(i * 2.1) * 1.2, 2.6, math.sin(i * 2.1) * 1.2), 0.8, "FFD23A", 0.4, i * 0.05) end
			snd(d.char, "spring", 0.16, 1.5)
		end,
	}

	local momCast = {
		["Laser Precision"] = function(char, root)
			pose(char, "shot_heavy", 0.5)
			task.delay(0.2, function()
				if not root.Parent then return end
				local o = flat(root)
				local at = muzzle(char, root, o.LookVector)
				for i = 0, 2 do -- three lasers, a hair apart, all landing on the one spot
					local tip = at + o.LookVector * 40
					stroke(at + o.RightVector * (i - 1) * 0.15, tip, i == 1 and MWHITE or LASER, 0.1, 0.4, 0, i * 0.05)
				end
				bloom(CFrame.lookAt(at + o.LookVector * 0.6, at + o.LookVector * 2), 2.4, MPINK, 0.35)
				glint(at + o.LookVector * 40, 2, MPINK, 0.4, 0.15)
				snd(char, "lightning", 0.2, 2.0)
			end)
		end,
		["Appearifier"] = function(char, root)
			local from = root.CFrame
			scan(CFrame.lookAt(from.Position, from.Position + flat(root).LookVector) * CF(0, 0, -0.8), 3, 6, 0.4)
			task.delay(0.15, function()
				if not root.Parent then return end
				scan(CFrame.lookAt(root.Position, root.Position + flat(root).LookVector) * CF(0, 0, -0.8), 3, 6, 0.5)
				ring(feetOf(root), 0.5, 3, APPGREEN, 0.25, 0.3)
				snd(char, "ping", 0.2, 1.7)
			end)
		end,
	}

	local function momUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "shot_heavy", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 225, 240), Saturation = -0.1, Contrast = 0.2 }, 0.4, 1.5, 0.4)
		-- the appearifier brings in more rifles: each one scanned into the air round her, aimed at the same spot
		local target = (o * CF(0, FEET + 0.5, -28)).Position
		local guns = {}
		for i = 1, 6 do
			local at = (o * CF((i - 3.5) * 2.2, 3 + math.abs(i - 3.5) * 0.6, 1)).Position
			task.delay(0.2 + i * 0.12, function()
				if not root.Parent then return end
				scan(CFrame.lookAt(at, target), 1.2, 1.2, 0.3)
				local g = bit(V(0.25, 0.3, 2.4), CFrame.lookAt(at, target), hex("3A3A44"), 0, "Metal")
				guns[i] = g
				snd(char, "ping", 0.12, 1.4 + i * 0.05)
			end)
		end
		hoop(CF(target + V(0, 0.1, 0)), 5, MPINK, 0.25, 0.2):fade(0.3, 1.4)
		task.delay(1.6, function() -- one for the road: every one of them fires
			if not root.Parent then return end
			for i, g in guns do
				if g.Parent then
					stroke(g.Position, target, LASER, 0.2, 0.4, 0, i * 0.03)
					bloom(g.CFrame * CF(0, 0, -1.4), 1.6, MPINK, 0.3)
					task.delay(0.5, fadeOut, g, 0.3)
				end
			end
			ring(target, 1, 14, MPINK, 0.7, 0.45)
			T.smoke(target, "FFD0E8", 10, 4, 8, 0.7)
			api().flash(target + V(0, 1, 0), MPINK, 11)
			snd(char, "lightning", 0.4, 1.3)
			snd(char, "thunder", 0.3, 1.2, 0.05)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(-2, 2.5, 4), V(-3, 3, 5), V(-1, 4, 6), V(6, 6, -14), V(8, 8, -20) },
			{ V(0, 3, -2), V(0, 3.5, -4), V(0, 3, -10), V(0, 0, -28), V(0, 0, -28) }, 60)
	end
	add("mom", { shot = momShot, swing = momSwing, act = momAct, cast = momCast, ult = momUlt, page = { line = "[S] MOM: LET'S MAKE THIS QUICK, DEAR.", hit = 1.6 } })

	------------------------------------------------------------------ GRANDPA
	local KHAKI, POWDER, FLINT, BRASSG = "2F8F2F", "EDEDE6", "FFC23A", "B89040"

	local function blackPowder(at, dir, big) -- the shot: a flint spark at the pan, then a white cloud rolling out
		glint(at - dir * 0.6 + V(0, 0.2, 0), big and 1 or 0.6, FLINT, 0.2)
		T.smoke(at + dir * 0.8, POWDER, big and 10 or 5, big and 2.5 or 1.4, big and 6 or 4, big and 1.1 or 0.8)
	end
	local function tracks(a, b, n) -- prints leading off to the quarry
		for i = 1, n do
			local p = a:Lerp(b, i / n) + (b - a).Unit:Cross(V(0, 1, 0)) * (i % 2 == 0 and 0.4 or -0.4)
			local mark = bit(V(0.5, 0.04, 0.7), CFrame.lookAt(p, p + (b - a)), hex("4A3A2A"), 0.1, "SmoothPlastic")
			task.delay(0.8 + i * 0.03, fadeOut, mark, 0.3)
		end
	end
	local function plaque(at, s, dur) -- the trophy: a shield-shaped wooden mount with a brass rim
		local cf = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
		local board = bit(V(s * 1.4, s * 1.7, 0.2), cf, hex("6A4020"), 0, "Wood")
		local rim = { bit(V(s * 1.5, s * 0.08, 0.22), cf * CF(0, s * 0.85, 0), hex(BRASSG), 0, "Metal"), bit(V(s * 1.5, s * 0.08, 0.22), cf * CF(0, -s * 0.85, 0), hex(BRASSG), 0, "Metal") }
		task.delay(dur, function() fadeOut(board, 0.3) for _, r in rim do fadeOut(r, 0.3) end end)
	end

	-- a duellist: side on, one arm out straight, the other behind his back. Then the kick, which he takes with dignity
	P.grandpa_r = clip({ 0.14, { RightShoulder = A(1.6, 0, 0.85), LeftShoulder = A(-0.55, 0, 0.1), LeftElbow = A(1.3, 0.8, 0), Waist = A(0, 0.95, 0), Neck = A(0, -0.9, 0) } },
		{ 0.3, { RightShoulder = A(2.35, 0, 0.7), RightElbow = A(0.35, 0, 0), LeftShoulder = A(-0.55, 0, 0.1), LeftElbow = A(1.3, 0.8, 0), Waist = A(0.18, 0.9, 0), Neck = A(-0.1, -0.85, 0), LeftHip = A(-0.25, 0, 0) } },
		{ 0.65, { RightShoulder = A(1.7, 0, 0.8), LeftShoulder = A(-0.55, 0, 0.1), LeftElbow = A(1.3, 0.8, 0), Waist = A(0.05, 0.9, 0), Neck = A(0, -0.85, 0) } })
	P.grandpa_l = clip({ 0.14, { LeftShoulder = A(1.6, 0, -0.85), RightShoulder = A(-0.55, 0, -0.1), RightElbow = A(1.3, -0.8, 0), Waist = A(0, -0.95, 0), Neck = A(0, 0.9, 0) } },
		{ 0.3, { LeftShoulder = A(2.35, 0, -0.7), LeftElbow = A(0.35, 0, 0), RightShoulder = A(-0.55, 0, -0.1), RightElbow = A(1.3, -0.8, 0), Waist = A(0.18, -0.9, 0), Neck = A(-0.1, 0.85, 0), RightHip = A(-0.25, 0, 0) } },
		{ 0.65, { LeftShoulder = A(1.7, 0, -0.8), RightShoulder = A(-0.55, 0, -0.1), RightElbow = A(1.3, -0.8, 0), Waist = A(0.05, -0.9, 0), Neck = A(0, 0.85, 0) } })
	P.grandpa_trap = clip({ 0.18, squat({ RightShoulder = A(-0.7, 0, 0.3), LeftShoulder = A(0.6, 0, -0.3), Waist = A(-0.35, -0.4, 0), Neck = A(0.3, 0.3, 0) }, 0.6, 0.4) }, -- underarm, like bowls
		{ 0.36, squat({ RightShoulder = A(1.3, 0, 0), LeftShoulder = A(-0.4, 0, -0.4), Waist = A(-0.3, 0.4, 0), Neck = A(0.3, -0.3, 0) }, 0.55, 0.7) },
		{ 0.75, squat({ RightShoulder = A(1.1, 0, 0), LeftShoulder = A(-0.3, 0, -0.4), Waist = A(-0.2, 0.3, 0), Neck = A(0.2, -0.2, 0) }, 0.4, 0.5) })
	local function load(k, up) return { k, { RightShoulder = A(0.35, 0, -0.25), RightElbow = A(1.15, 0, 0), LeftShoulder = A(up and 1.1 or 0.55, 0, 0.35), LeftElbow = A(up and 0.75 or 1.2, 0, 0), Waist = A(-0.1, 0.1, 0), Neck = A(-0.4, 0.1, 0) } } end
	P.grandpa_reload = clip(load(0.14, true), load(0.3, false), load(0.44, true), load(0.58, false), load(0.72, true), load(0.86, false)) -- muzzles up, and he rams it home three times
	for _, name in { "grandpa_r", "grandpa_l", "grandpa_trap", "grandpa_reload" } do Poses.solo[P[name]] = true end

	local function grandpaShot(d)
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		pose(char, d.left and "grandpa_l" or "grandpa_r", 0.42)
		task.delay(0.08, function() -- FX.RAISED
			if not root.Parent then return end
			local at = muzzle(char, root, d.dir, d.left)
			blackPowder(at, d.dir, true)
			stroke(at, at + d.dir * 2.6, FLINT, 0.7, 0.1, 0.1)
			snd(char, "kerplunk", 0.2, 0.75)
			if mine(char) then api().punch(1.6) end
		end)
	end

	local STEEL, IRON = "9A9CA6", "4A4A52"
	local function jawtrap(at) -- the open trap: a plate, a rim and two rows of teeth lying back. set(k): 0 open, 1 shut
		local parts, jaws = {}, {}
		local plate = bit(V(0.12, 1.5, 1.5), CF(at + V(0, 0.12, 0)) * A(0, 0, math.pi / 2), hex(BRASSG), 0, "Metal")
		plate.Shape = Enum.PartType.Cylinder
		table.insert(parts, plate)
		for side = -1, 1, 2 do
			for i = 0, 5 do
				local a = (i + 0.5) / 6 * math.pi
				local x, z = math.cos(a) * 1.9, math.sin(a) * 1.9
				local bar = bit(V(1.05, 0.2, 0.24), CF(at), hex(IRON), 0, "Metal")
				local tooth = bit(V(0.2, 0.62, 0.2), CF(at), hex(STEEL), 0, "Metal")
				table.insert(parts, bar) table.insert(parts, tooth)
				table.insert(jaws, { side = side, bar = bar, tooth = tooth, cf = CF(x, 0, z) * A(0, math.pi / 2 - a, 0), to = CF(x, 0, z) })
			end
		end
		local t = { parts = parts }
		function t.set(k)
			for _, j in jaws do
				local hinge = CF(at + V(0, 0.18, 0)) * A(0, j.side == 1 and 0 or math.pi, 0) * A(-k * math.pi * 0.48, 0, 0)
				j.bar.CFrame = hinge * j.cf
				j.tooth.CFrame = hinge * j.to * CF(0, 0.32, 0)
			end
		end
		function t.fade(dur) for _, p in parts do fadeOut(p, dur) end end
		t.set(0)
		return t
	end
	local traps = {} -- [char] = { [id] = trap }
	local function grandpaSwing(d)
		pose(d.char, "grandpa_trap", 0.5)
		snd(d.char, "whoosh", 0.12, 0.8)
	end
	local grandpaAct = {
		trap = function(d, root)
			local set = traps[d.char] or {}
			traps[d.char] = set
			local from = (flat(root) * CF(1, -1, -1.5)).Position
			local lump = bit(V(0.5, 2.4, 2.4), CF(from) * A(0, 0, math.pi / 2), hex(IRON), 0, "Metal")
			lump.Shape = Enum.PartType.Cylinder
			every(d.fly, function(t)
				local k = t / d.fly
				lump.CFrame = CF(from:Lerp(d.pos, k) + V(0, math.sin(k * math.pi) * 3, 0)) * A(t * 14, 0, math.pi / 2)
			end, function()
				lump:Destroy()
				if set[d.id] == false then set[d.id] = nil return end -- it has gone off already
				local trap = jawtrap(d.pos)
				set[d.id] = trap
				glint(d.pos + V(0, 0.8, 0), 0.9, "FFFFFF", 0.3, d.arm)
				snd(d.char, "tick", 0.2, 0.7)
				task.delay(14, function() if set[d.id] == trap then set[d.id] = nil trap.fade(0.3) end end) -- whatever became of him
			end)
		end,
		snap = function(d)
			local set = traps[d.char]
			local trap = set and set[d.id]
			if set then set[d.id] = nil end
			if trap then
				every(0.07, function(t) trap.set(t / 0.07) end, function() task.delay(1, trap.fade, 0.3) end)
			end
			ring(d.pos + V(0, 0.2, 0), 0.6, 3.4, FLINT, 0.3, 0.25)
			for i = 1, 6 do
				local a = i / 6 * TAU
				stroke(d.pos + V(math.cos(a) * 1.4, 0.6, math.sin(a) * 1.4), d.pos + V(math.cos(a) * 3, 2.2, math.sin(a) * 3), i % 2 == 0 and "FFFFFF" or FLINT, 0.14, 0.2, 0)
			end
			snd(d.char, "slash", 0.2, 0.6)
			snd(d.char, "collide", 0.24, 1.5)
			if mine(d.char) then api().shake(0.14, 0.12) end
		end,
		untrap = function(d)
			local set = traps[d.char]
			if set and set[d.id] then set[d.id].fade(0.3) set[d.id] = nil end
		end,
		shotgood = function(d) -- a fine shot, if he says so himself
			glint(d.pos + V(0, 0.8, 0), d.big and 2.6 or 1.6, d.big and BRASSG or FLINT, 0.25)
			if d.big then ring(d.pos, 1, 4.5, BRASSG, 0.3, 0.3) end
		end,
	}

	local grandpaCast = {
		["Flintlock Pair"] = function(char, root)
			pose(char, "shot_heavy", 0.5)
			task.delay(0.2, function()
				if not root.Parent then return end
				local o = flat(root)
				for _, left in { false, true } do
					local at = muzzle(char, root, o.LookVector, left)
					blackPowder(at, o.LookVector, true)
					stroke(at, at + o.LookVector * 30, "FFF4D0", 0.08, 0.2, 0.2)
				end
				snd(char, "kerplunk", 0.25, 0.6)
			end)
		end,
		["Big Game Hunter"] = function(char, root)
			pose(char, "cast_sweep", 0.6)
			local o = flat(root)
			local quarry = (o * CF(0, FEET + 0.1, -14)).Position
			tracks(feetOf(root) + o.LookVector * 1.5, quarry, 10)
			glint(root.Position + V(0.25, 2.5, -0.5), 0.9, "FFFFFF", 0.4, 0.1) -- a monocle's glint
			ring(quarry, 0.5, 3, KHAKI, 0.3, 0.5)
			snd(char, "tick", 0.2, 0.8)
		end,
	}

	local function grandpaUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "shot_heavy", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(245, 235, 200), Saturation = -0.4, Contrast = 0.2 }, 0.4, 1.5, 0.4) -- an old photograph
		local quarry = (o * CF(0, 0, -20)).Position
		tracks(feetOf(root) + o.LookVector * 1.5, quarry + V(0, FEET + 0.1, 0), 14)
		glint(root.Position + V(0.25, 2.5, -0.5), 1.2, "FFFFFF", 0.5, 0.5)
		for i = 0, 3 do snd(char, "tick", 0.15, 0.7, 0.4 + i * 0.25) end -- cocking, slowly
		task.delay(1.6, function()
			if not root.Parent then return end
			for _, left in { false, true } do
				local at = muzzle(char, root, o.LookVector, left)
				blackPowder(at, o.LookVector, true)
				stroke(at, quarry, "FFF4D0", 0.2, 0.35, 0.1)
			end
			T.smoke(root.Position + o.LookVector * 3, POWDER, 16, 4, 6, 1.4)
			plaque(quarry + V(0, 3, 0), 3, 0.9)
			letter(quarry + V(0, 7, 0), "BAGGED!", BRASSG, 10, 0.9, -5)
			ring(quarry + V(0, FEET + 0.2, 0), 1, 10, KHAKI, 0.5, 0.4)
			api().flash(quarry, "FFF4D0", 10)
			snd(char, "kerplunk", 0.5, 0.5)
			snd(char, "thunder", 0.3, 1.4, 0.05)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(-0.8, 2.3, 1.6), V(-0.7, 2.3, 1.4), V(-0.6, 2.3, 1.2), V(-6, 4, -12), V(-8, 5, -16) },
			{ V(0, 2, -10), V(0, 2, -14), V(0, 1.5, -20), V(0, 3, -20), V(0, 3, -20) }, 40)
	end
	add("grandpa", { shot = grandpaShot, swing = grandpaSwing, act = grandpaAct, cast = grandpaCast, ult = grandpaUlt, page = { line = "[S] GRANDPA: TALLY HO.", hit = 1.6 } })

	------------------------------------------------------------------ DAD
	local SLATE, PIPE, GIFT, RIBBON = "3A4A6A", "C8C0B8", "4A8AD6", "FFD23A"
	local CONFETTI = { "FF4A6A", "FFD23A", "4AC8FF", "6BFF8A", "C86BFF" }

	local function smokeRing(at, r, rise, dur, delay) -- a pipe-smoke ring that drifts up and widens
		task.delay(delay or 0, function()
			local h = hoop(CF(at), r, PIPE, r * 0.35, 0.45, true)
			every(dur, function(t) h:set(CF(at + V(0, t * rise, 0)), r * (1 + t)) end, function() h:fade(0.2) end)
		end)
	end
	local function present(a, b, dur, burst) -- a wrapped box with a ribbon cross, thrown in an arc
		local box = bit(V(1.2, 1, 1.2), CF(a), hex(GIFT), 0, "SmoothPlastic")
		local r1 = bit(V(1.25, 1.05, 0.25), CF(a), hex(RIBBON), 0, "SmoothPlastic")
		local r2 = bit(V(0.25, 1.05, 1.25), CF(a), hex(RIBBON), 0, "SmoothPlastic")
		every(dur, function(t)
			local k = t / dur
			local cf = CF(a:Lerp(b, k) + V(0, math.sin(k * math.pi) * 3, 0)) * A(t * 4, t * 3, 0)
			box.CFrame, r1.CFrame, r2.CFrame = cf, cf, cf
		end, function() box:Destroy() r1:Destroy() r2:Destroy() if burst then burst(b) end end)
	end
	local function confetti(at, n, spread)
		for i = 1, n do
			local c = bit(V(0.25, 0.04, 0.18), CF(at) * A(math.random() * 6, math.random() * 6, 0), hex(CONFETTI[i % #CONFETTI + 1]), 0, "SmoothPlastic")
			local to = at + V((math.random() - 0.5) * spread, math.random() * spread * 0.6, (math.random() - 0.5) * spread)
			T.tw(c, 0.25, { CFrame = CF(to) * A(math.random() * 6, 0, 0) })
			task.delay(0.25, fadeOut, c, 0.8, { CFrame = CF(to - V(0, 2, 0)) * A(math.random() * 6, math.random() * 6, 0) })
		end
	end

	P.dad1 = clip({ 0.14, squat({ RightShoulder = A(0.3, 0, 0.2), RightElbow = A(1.9, 0, 0), LeftShoulder = A(0.5, 0, -0.2), LeftElbow = A(1.6, 0, 0), Waist = A(0, -0.3, 0) }, 0.2, 0.3) },
		{ 0.3, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(0.5, 0, -0.2), LeftElbow = A(1.6, 0, 0), Waist = A(-0.05, 0.3, 0) }, 0.25, 0.4) },
		{ 0.7, squat({ RightShoulder = A(1.5, 0, 0), Waist = A(-0.05, 0.3, 0) }, 0.2, 0.4) })
	P.dad_upper = clip({ 0.2, squat({ RightShoulder = A(-0.4, 0, 0.3), RightElbow = A(1.8, 0, 0), Waist = A(0.2, -0.5, 0), Neck = A(0.2, 0, 0) }, 0.6, 0.3) },
		{ 0.38, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(3.0, 0, 0.1), RightElbow = A(0.2, 0, 0), Waist = A(-0.3, 0.3, 0), Neck = A(-0.3, 0, 0) } },
		{ 0.75, { RightShoulder = A(2.9, 0, 0.1), Waist = A(-0.25, 0.3, 0) } })
	P.dad_proud = clip({ 0.3, { RightShoulder = A(0.2, 0, -0.6), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.2, 0, 0.6), LeftElbow = A(1.8, 0, 0), Waist = A(-0.15, 0, 0), Neck = A(-0.15, 0, 0) } }, -- hands on hips
		{ 0.6, { RightShoulder = A(0.2, 0, -0.6), RightElbow = A(1.8, 0, 0), LeftShoulder = A(2.6, 0, -0.3), LeftElbow = A(0.6, 0, 0), Waist = A(-0.2, 0, 0), Neck = A(-0.2, 0, 0) } }, -- and the hat tipped
		{ 0.95, { RightShoulder = A(0.2, 0, -0.6), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.2, 0, 0.6), LeftElbow = A(1.8, 0, 0), Waist = A(-0.15, 0, 0) } })
	IDLE.dad = function(t) return { RightShoulder = A(0.5, 0, -0.3), RightElbow = A(1.7, 0, 0), LeftShoulder = A(0.05, 0, 0.05), Waist = A(-0.03, 0, 0), Neck = A(-0.05, math.sin(t * 0.3) * 0.08, 0) } end
	IDLE.dad_ready = function(t) return squat({ RightShoulder = A(0.8, 0, 0.2), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.8, 0, -0.2), LeftElbow = A(1.8, 0, 0), Waist = A(0, -0.25, 0) }, 0.2, 0.35) end

	P.dad2 = clip({ 0.14, squat({ LeftShoulder = A(0.3, 0, -0.2), LeftElbow = A(1.9, 0, 0), RightShoulder = A(0.6, 0, 0.2), RightElbow = A(1.8, 0, 0), Waist = A(0, 0.4, 0), Neck = A(0, -0.3, 0) }, 0.2, 0.3) }, -- the other hand
		{ 0.3, squat({ LeftShoulder = A(1.57, 0, 0.1), LeftElbow = A(0, 0, 0), RightShoulder = A(0.6, 0, 0.2), RightElbow = A(1.9, 0, 0), Waist = A(-0.08, -0.6, 0), Neck = A(0, 0.5, 0) }, 0.3, 0.45) },
		{ 0.7, squat({ LeftShoulder = A(1.5, 0, 0.1), RightShoulder = A(0.6, 0, 0.2), RightElbow = A(1.8, 0, 0), Waist = A(-0.05, -0.5, 0), Neck = A(0, 0.4, 0) }, 0.25, 0.4) })
	P.dad3 = clip({ 0.26, squat({ RightShoulder = A(0.7, 0, 1.3), RightElbow = A(1.5, 0, 0), LeftShoulder = A(1.2, 0, 0.1), LeftElbow = A(0.8, 0, 0), Waist = A(0.1, -1.0, 0), Neck = A(0, 0.9, 0) }, 0.35, -0.4) }, -- all of his back goes into it
		{ 0.42, squat({ RightShoulder = A(1.6, 0, -0.5), RightElbow = A(0.1, 0, 0), LeftShoulder = A(-0.4, 0, -0.5), LeftElbow = A(1.2, 0, 0), Waist = A(-0.3, 0.9, 0), Neck = A(0.2, -0.8, 0) }, 0.5, 0.7) },
		{ 0.78, squat({ RightShoulder = A(1.5, 0, -0.7), LeftShoulder = A(-0.3, 0, -0.5), LeftElbow = A(1.0, 0, 0), Waist = A(-0.25, 0.9, 0), Neck = A(0.2, -0.7, 0) }, 0.4, 0.6) })
	P.dad_cake = clip({ 0.36, { RightShoulder = A(2.8, 0, -0.15), RightElbow = A(0.5, 0, 0), LeftShoulder = A(2.8, 0, 0.15), LeftElbow = A(0.5, 0, 0), Waist = A(0.25, 0, 0), Neck = A(0.1, 0, 0), Root = CFrame.new(0, 0.15, 0) } }, -- held high, with both hands
		{ 0.55, squat({ RightShoulder = A(1.1, 0, -0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(1.1, 0, 0.1), LeftElbow = A(0, 0, 0), Waist = A(-0.6, 0, 0), Neck = A(0.4, 0, 0) }, 0.45, 0.6) },
		{ 0.82, squat({ RightShoulder = A(0.9, 0, 0.1), LeftShoulder = A(0.9, 0, -0.1), Waist = A(-0.4, 0, 0), Neck = A(0.3, 0, 0) }, 0.35, 0.5) })
	Poses.solo[P.dad_cake] = true
	local ICING = { "FFF6E8", "FF9AC0", "FFFFFF" }

	local function cylinder(r, h, cf, color)
		local p = bit(V(h, r * 2, r * 2), cf * A(0, 0, math.pi / 2), hex(color), 0, "SmoothPlastic")
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function splatter(at, r, n) -- cake, everywhere
		for i = 1, n do
			local a = i / n * TAU + math.random() * 0.4
			local far = r * (0.4 + math.random() * 0.6)
			local s = 0.4 + math.random() * 0.5
			local b = ball(at, s, i % 5 == 0 and "8A5A3A" or ICING[i % 3 + 1], 0, "SmoothPlastic")
			local to = at + V(math.cos(a) * far, 0, math.sin(a) * far)
			local floor = at.Y + FEET + 0.3
			every(0.32, function(t)
				local k = t / 0.32
				b.CFrame = CF(at:Lerp(V(to.X, floor, to.Z), k) + V(0, math.sin(k * math.pi) * 2.4, 0))
			end, function()
				b.Shape = Enum.PartType.Cylinder
				b.Size, b.CFrame = V(0.1, s * 2, s * 2), CF(to.X, floor - 0.2, to.Z) * A(0, 0, math.pi / 2)
				task.delay(0.6, fadeOut, b, 0.4)
			end)
		end
	end

	local function dadSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "dad_cake", d.over / 0.55)
			local tiers = { cylinder(1.5, 0.9, CF(root.Position), "FFF6E8"), cylinder(1.1, 0.8, CF(root.Position), "FF9AC0"), cylinder(0.7, 0.7, CF(root.Position), "FFF6E8"), ball(root.Position, 0.45, "E8242A", 0, "SmoothPlastic") }
			local at = { -0.45, 0.4, 1.15, 1.65 }
			local r, l = char:FindFirstChild("RightHand"), char:FindFirstChild("LeftHand")
			every(d.over, function(t)
				if not (r and l and r.Parent) then return false end
				local mid = (r.Position + l.Position) / 2
				local k = math.clamp((t / d.over - 0.7) / 0.3, 0, 1)
				local f = flat(root)
				local cf = CFrame.new(mid + V(0, 1.1 * (1 - k), 0) + f.LookVector * k * 1.6) * f.Rotation * A(-k * 1.7, 0, 0)
				local s = math.min(t / 0.1, 1)
				for i, p in tiers do p.CFrame = cf * CF(0, at[i] * s, 0) * (i < 4 and A(0, 0, math.pi / 2) or CFrame.identity) end
			end, function()
				for _, p in tiers do p:Destroy() end
				if not root.Parent then return end
				local hit = (flat(root) * CF(0, 0.4, -4)).Position
				splatter(hit, 6, 22)
				ring(hit + V(0, FEET + 0.2, 0), 1, 6.5, ICING[2], 0.6, 0.35)
				T.smoke(hit, "FFF6E8", 8, 2.6, 8, 0.5)
				snd(char, "collide", 0.3, 0.7)
				snd(char, "kerplunk", 0.2, 1.3)
				if mine(char) then api().shake(0.2, 0.14) api().punch(3) end
			end)
			snd(char, "whoosh", 0.14, 0.7, d.over * 0.55)
			return
		end
		local combo = d.combo or 1
		pose(char, "dad" .. combo, combo == 3 and 0.42 or 0.36)
		task.delay(combo == 3 and 0.17 or 0.1, function()
			if not root.Parent then return end
			o = flat(root)
			local at = (o * CF(combo == 1 and 0.4 or combo == 2 and -0.4 or 0, 0.9, combo == 3 and -3.6 or -2.8)).Position
			local face = CFrame.lookAt(at, at + o.LookVector)
			hoop(face * UPRIGHT, combo == 3 and 1.5 or 0.8, combo == 3 and PIPE or SLATE, combo == 3 and 0.4 or 0.24, 0.1):fade(0.22)
			for i = -1, 1 do stroke((o * CF(i * 0.45, 0.9 + (i == 0 and 0.4 or 0), -1)).Position, (face * CF(i * 0.3, 0, 0)).Position, combo == 3 and "FFFFFF" or SLATE, 0.12, 0.16, 0.1) end
			snd(char, "collide", combo == 3 and 0.3 or 0.18, combo == 3 and 0.85 or 1.05 + combo * 0.08)
			if combo == 3 then
				smokeRing(at + V(0, 1, 0), 0.7, 2.5, 0.7)
				if mine(char) then api().shake(0.18, 0.12) api().punch(2.5) end
			end
		end)
	end
	local iced = setmetatable({}, { __mode = "k" }) -- model -> until when
	local dadAct = {
		frost = function(d) -- it stays on their face
			local body = d.model and d.model:FindFirstChild("Body") -- a sculpted one (client/Creatures)
			local head = body and body:FindFirstChild("head", true) or d.model and (d.model:FindFirstChild("Head") or d.model:FindFirstChild("HumanoidRootPart"))
			if not head then return end
			local was = iced[d.model]
			iced[d.model] = os.clock() + d.dur
			if was then return end
			local h = head.Size
			local size, bits = math.clamp(math.min(h.X, h.Y), 0.8, 4), {}
			for i, p in { { 0, 0, 0.62 }, { -0.26, 0.14, 0.42 }, { 0.27, -0.1, 0.46 }, { 0.12, 0.24, 0.36 }, { -0.16, -0.2, 0.36 } } do
				bits[i] = { p = ball(head.Position, p[3] * size, ICING[i % 3 + 1], 0, "SmoothPlastic"), at = CF(p[1] * h.X, p[2] * h.Y, -h.Z * 0.46) }
			end
			task.spawn(function()
				while head.Parent and (iced[d.model] or 0) > os.clock() do
					for _, b in bits do b.p.CFrame = head.CFrame * b.at end
					game:GetService("RunService").PreRender:Wait()
				end
				iced[d.model] = nil
				for _, b in bits do fadeOut(b.p, 0.3, { Position = b.p.Position - V(0, 1.5, 0) }) end
			end)
		end,
		splat = function(d)
			splatter(d.pos + V(0, 1, 0), d.ring, 18)
			ring(d.pos, 1, d.ring, ICING[1], 0.4, 0.3)
			snd(d.char, "kerplunk", 0.22, 1.5)
		end,
	}

	local dadCast = {
		["Fatherly Uppercut"] = function(char, root)
			pose(char, "dad_upper", 0.6)
			task.delay(0.26, function()
				if not root.Parent then return end
				local o = flat(root)
				arc(o * CF(0.6, 1, -1.5) * A(0, math.pi / 2, 0) * UPRIGHT, 3.6, -math.pi * 0.1, -math.pi * 0.8, SLATE, 0.6, 0.1):fade(0.35)
				for i = 0, 2 do smokeRing((o * CF(0.6, 2.5, -2.5)).Position, 0.7 + i * 0.2, 3, 0.9, i * 0.15) end
				snd(char, "collide", 0.35, 0.75)
			end)
		end,
		["Birthday Surprise"] = function(char, root)
			pose(char, "dad1", 0.5)
			local o = flat(root)
			present((o * CF(0.6, 1.5, -1)).Position, (o * CF(0, FEET + 0.6, -14)).Position, 0.55, function(at)
				confetti(at + V(0, 0.5, 0), 26, 5)
				ring(at, 0.5, 5, RIBBON, 0.3, 0.3)
				snd(char, "spring", 0.25, 1.4)
			end)
		end,
	}

	local function dadUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "dad_proud", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 240, 215), Brightness = 0.05, Saturation = 0.1 }, 0.4, 1.5, 0.4)
		local feet = feetOf(root)
		for i = 0, 4 do smokeRing(root.Position + V(0.4, 2.2, -0.6), 0.5, 4, 1.2, 0.2 + i * 0.22) end -- he lights the pipe and waits
		for i = 1, 4 do
			local a = i / 4 * TAU + 0.4
			task.delay(0.3 + i * 0.12, present, root.Position + V(0, 1.5, 0), feet + V(math.cos(a) * 8, 0.6, math.sin(a) * 8), 0.6, function(at) confetti(at + V(0, 0.5, 0), 14, 4) end)
		end
		task.delay(1.6, function() -- so very proud
			if not root.Parent then return end
			confetti(root.Position + V(0, 5, 0), 50, 14)
			for i = 0, 2 do task.delay(i * 0.1, ring, feet, 1, 14 + i * 4, CONFETTI[i + 1], 0.6, 0.45) end
			letter(root.Position + V(0, 7, 0), "SO VERY PROUD", RIBBON, 15, 0.9, -4)
			api().flash(root.Position + V(0, 2, 0), RIBBON, 10)
			snd(char, "spring", 0.35, 1.0)
			snd(char, "ping", 0.3, 1.2, 0.08)
			if mine(char) then api().shake(0.3, 0.25) end
		end)
		filmUlt(root, DUR, o, { V(0, 2, -4), V(0.3, 2.2, -4.5), V(2, 3, -7), V(0, 8, -14), V(0, 9, -16) },
			{ V(0, 2.2, 0), V(0, 2.4, 0), V(0, 3, 0), V(0, 3, 0), V(0, 3, 0) }, 58)
	end
	add("dad", { swing = dadSwing, act = dadAct, cast = dadCast, ult = dadUlt, page = { line = "[S] DAD: ...", hit = 1.6 } })
end
