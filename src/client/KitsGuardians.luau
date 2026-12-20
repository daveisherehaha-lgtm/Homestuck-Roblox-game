--[[ The guardians' own combat presentation (loaded by client/Kits). Presentation only.

  Bro      - Flash-stepping: he is already somewhere else. Afterimages left in a line, the cut drawn after him as a
             thin orange stroke, puppets thrown. (Dirk's cuts split in two; Bro's leave a trail of where he was.)
  Mom      - A rifle that fires thin pink lasers with a six-point bloom at the muzzle; the appearifier's green scan grid.
  Grandpa  - Black-powder pistols: a flint spark, a big white cloud of smoke for every shot, tracks to the quarry and
             a trophy plaque when it falls.
  Dad      - Fists, a pipe and a fedora: smoke rings, a wrapped present that bursts in confetti, and a lot of pride. ]]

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
		for i = 0, n - 1 do
			task.delay(i * 0.01, function()
				local g = ghost(char, color, 0.35, 0.35 + i * 0.1)
				local off = from:Lerp(to, i / n) - to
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
	IDLE.bro = function(t) return { RightShoulder = A(0.05, 0, -0.1), LeftShoulder = A(0.05, 0, 0.1), Waist = A(0, 0, 0), Neck = A(0, 0, 0) } end -- does not move. at all.
	IDLE.bro_ready = function(t) return { RightShoulder = A(0.3, 0, -0.5), RightElbow = A(0.4, 0, 0), Waist = A(0, 0.3, 0), Neck = A(0, -0.2, 0) } end

	local function broSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "bro2", 0.5)
			step(char, root.Position - o.LookVector * 5, root.Position, 4, BROO)
			task.delay(0.12, function()
				if not root.Parent then return end
				for i = -1, 1 do stroke((o * CF(-3.5, 1 + i * 0.8, -3 + i * 0.4)).Position, (o * CF(3.5, 1 - i * 0.6, -3 - i * 0.4)).Position, i == 0 and "FFFFFF" or BROO, 0.12, 0.35, 0, 0.05 + (i + 1) * 0.04) end
				glint(root.Position + V(0.2, 2.4, -0.5), 1, "FFFFFF", 0.3) -- the shades catch the light
				snd(char, "slash", 0.3, 1.1)
				if mine(char) then api().shake(0.16, 0.1) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 2 and "bro2" or "bro1", 0.3)
		snd(char, "slash", 0.16, 1.5)
		task.delay(0.06, function()
			if not root.Parent then return end
			local s = combo == 2 and -1 or 1
			-- the cut is drawn after he is through it: one fine line, a beat late
			stroke((o * CF(s * 3, 2, -2.5)).Position, (o * CF(-s * 3, 0, -2.5)).Position, BROO, 0.1, 0.3, 0, 0.06)
			if combo == 3 then step(char, root.Position + o.RightVector * 3, root.Position, 3, BROO) end
		end)
	end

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
	add("bro", { swing = broSwing, cast = broCast, ult = broUlt, page = { line = "[S] BRO: ...", hit = 1.6 } })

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

	local function momShot(d)
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		task.delay(d.heavy and 0.2 or 0.04, function()
			if not root.Parent then return end
			local at = muzzle(char, root, d.dir)
			bloom(CFrame.lookAt(at + d.dir * 0.6, at + d.dir * 2), d.heavy and 2 or 1, MPINK, d.heavy and 0.3 or 0.15)
			stroke(at, at + d.dir * (d.heavy and 60 or 40), LASER, d.heavy and 0.22 or 0.08, d.heavy and 0.3 or 0.14, 0)
			if d.heavy then stroke(at, at + d.dir * 60, MWHITE, 0.07, 0.3, 0) snd(char, "lightning", 0.18, 1.9) end
		end)
	end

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
	add("mom", { shot = momShot, cast = momCast, ult = momUlt, page = { line = "[S] MOM: LET'S MAKE THIS QUICK, DEAR.", hit = 1.6 } })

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

	local function grandpaShot(d)
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		task.delay(d.heavy and 0.2 or 0.05, function()
			if not root.Parent then return end
			if d.heavy then
				for _, left in { false, true } do blackPowder(muzzle(char, root, d.dir, left), d.dir, true) end
				snd(char, "kerplunk", 0.2, 0.7)
				if mine(char) then api().punch(2) end
			else
				blackPowder(muzzle(char, root, d.dir, d.left), d.dir, false)
			end
		end)
	end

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
	add("grandpa", { shot = grandpaShot, cast = grandpaCast, ult = grandpaUlt, page = { line = "[S] GRANDPA: TALLY HO.", hit = 1.6 } })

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

	local function dadSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "dad_upper", 0.6)
			task.delay(0.26, function()
				if not root.Parent then return end
				arc(o * CF(0.6, 1, -1.5) * A(0, math.pi / 2, 0) * UPRIGHT, 3, -math.pi * 0.1, -math.pi * 0.7, SLATE, 0.5, 0.1):fade(0.3)
				smokeRing((o * CF(0.6, 3, -2)).Position, 0.8, 3, 0.8)
				snd(char, "collide", 0.3, 0.85)
				if mine(char) then api().shake(0.2, 0.14) api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "dad_upper" or "dad1", combo == 3 and 0.5 or 0.36)
		snd(char, "collide", 0.18, 1.1)
		task.delay(0.12, function()
			if not root.Parent then return end
			local at = (o * CF(combo == 2 and -0.4 or 0.4, 1, -2.4)).Position
			hoop(CFrame.lookAt(at, at + o.LookVector) * UPRIGHT, 0.7, SLATE, 0.22, 0.1):fade(0.2)
			if combo == 3 then smokeRing(at + V(0, 1, 0), 0.6, 2.5, 0.7) end
		end)
	end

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
	add("dad", { swing = dadSwing, cast = dadCast, ult = dadUlt, page = { line = "[S] DAD: ...", hit = 1.6 } })
end
