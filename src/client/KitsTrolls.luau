--[[ The trolls' own combat presentation, part one (loaded by client/Kits, drawn with its tools). Presentation only.

  Aradia  - Maid of Time. The whip cracks in long S-curves with a snap at the tip. Her Time is machinery, not a clock
            face: toothed cogs turning, and stopping. The voices of the dead are pale wisps that rise and whisper.
  Tavros  - Page of Breath. Jousting: long straight streaks with a pennant flutter, bull horns at the head of a charge,
            hoof dust. His Breath carries autumn leaves.
  Sollux  - Mage of Doom. Everything comes in two: a red line and a blue line side by side, from the eyes. Binary
            bits fall off his psionics; bees get everywhere.
  Karkat  - Knight of Blood. Short hooked sickle arcs in pairs, scribbled jagged lines when he shouts, and Blood as
            bonds: chains of red links strung between his team.
  Nepeta  - Rogue of Heart. Three claw marks at a time, pawprints where she lands, two cat eyes that open in the dark.
  Kanaya  - Sylph of Space. The chainsaw draws sawtooth edges and throws orange sparks; she mends with stitches of
            thread; the Rainbow Drinker glows white. ]]

local Poses = require(script.Parent.Poses)

return function(T, add)
	local V, CF, A, TAU, hex = T.V, T.CF, T.A, T.TAU, T.hex
	local arc, hoop, stroke, bit, fadeOut, ghost, every = T.arc, T.hoop, T.stroke, T.bit, T.fadeOut, T.ghost, T.every
	local snd, pose, flat, mine, rootOf, FEET, UPRIGHT = T.snd, T.pose, T.flat, T.mine, T.rootOf, T.FEET, T.UPRIGHT
	local P, IDLE, clip, squat, spinKeys = Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys
	local H = require(script.Parent.KitsHelp)(T)
	local api, feetOf, glint, ring, filmUlt = H.api, H.feetOf, H.glint, H.ring, H.filmUlt

	------------------------------------------------------------------ ARADIA, Maid of Time
	local MAROON, RUST, BONE, DEAD = "A10000", "D24A2A", "E8DCC8", "BFC4CC"

	-- the whip: a line that runs out along an S-curve, segment after segment, and cracks at the end
	local function whip(root, side, lift, len, color, crack, from) -- from: a frame that isn't hers now
		local o = (from or flat(root)) * CF(0, 0.8, 0)
		local prev = (o * CF(side * 0.8, 0, -0.5)).Position
		local n = 10
		for i = 1, n do
			local k = i / n
			local p = (o * CF(side * math.sin(k * math.pi * 1.5) * 2.2, lift * k, -k * len)).Position
			stroke(prev, p, i % 2 == 0 and color or "5A3A1A", 0.22 - k * 0.12, 0.3, 0.05, k * 0.09)
			prev = p
		end
		if crack ~= false then
			glint(prev, 1.3, "FFFFFF", 0.25, 0.1)
			task.delay(0.1, snd, root.Parent, "snap", 0.25, 1.1)
		end
		return prev
	end
	-- a cog: a ring with teeth that turns; stop() freezes it, fade() lets it go
	local function cog(cf, r, color, rate, life)
		local rim = hoop(cf * UPRIGHT, r, color, r * 0.12, 0.1)
		local hub = hoop(cf * UPRIGHT, r * 0.3, color, r * 0.1, 0.2)
		local teeth, n = {}, math.max(6, math.floor(r * 4))
		for i = 1, n do teeth[i] = bit(V(r * 0.22, r * 0.24, 0.1), cf, hex(color), 0.1) end
		local spin, running = 0, true
		every(life, function(t)
			if running then spin = t * rate end
			for i, b in teeth do b.CFrame = cf * A(0, 0, spin + i / n * TAU) * CF(0, r * 1.1, 0) end
		end, function()
			rim:fade(0.25) hub:fade(0.25)
			for _, b in teeth do fadeOut(b, 0.3, { CFrame = b.CFrame + (b.Position - cf.Position).Unit * 1.5 }) end
		end)
		return { stop = function() running = false end }
	end
	local function wisp(at, delay) -- a voice of the dead: a pale curl that rises and thins
		task.delay(delay or 0, function()
			local prev = at
			for i = 1, 6 do
				local p = at + V(math.sin(i * 1.4) * 0.8, i * 0.9, math.cos(i * 1.1) * 0.6)
				stroke(prev, p, DEAD, 0.35 - i * 0.04, 0.7, 0.45, i * 0.05)
				prev = p
			end
		end)
	end

	P.aradia1 = clip({ 0.14, { RightShoulder = A(2.6, 0, 0.6), RightElbow = A(1.2, 0, 0), Waist = A(0.15, -0.4, 0), Neck = A(0.1, 0.2, 0) } },
		{ 0.34, squat({ RightShoulder = A(1.2, 0, -0.9), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.4, 0, -0.5), Waist = A(-0.2, 0.6, 0) }, 0.25, 0.3) },
		{ 0.66, squat({ RightShoulder = A(1.0, 0, -1.0), Waist = A(-0.15, 0.6, 0) }, 0.2, 0.3) })
	P.aradia2 = clip({ 0.14, { RightShoulder = A(1.2, 0, -1.2), RightElbow = A(0.9, 0, 0), Waist = A(0, 0.6, 0) } },
		{ 0.34, squat({ RightShoulder = A(1.5, 0, 1.3), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.3, 0, 0.6), Waist = A(-0.2, -0.7, 0) }, 0.25, -0.3) },
		{ 0.66, squat({ RightShoulder = A(1.3, 0, 1.35), Waist = A(-0.15, -0.7, 0) }, 0.2, -0.3) })
	P.aradia3 = clip({ 0.16, { Root = CFrame.new(0, 0.4, 0), RightShoulder = A(3.1, 0, 0.1), RightElbow = A(0.5, 0, 0), Waist = A(0.3, 0, 0), Neck = A(0.2, 0, 0) } },
		{ 0.38, squat({ RightShoulder = A(0.8, 0, 0), Waist = A(-0.5, 0, 0), Neck = A(0.3, 0, 0) }, 0.4, 0.2) },
		{ 0.7, squat({ RightShoulder = A(0.7, 0, 0), Waist = A(-0.4, 0, 0) }, 0.35, 0.2) })
	P.aradia_heavy = clip(spinKeys(0.05, 0.4, 1, 0.5, { RightShoulder = A(1.57, 0, 1.6), LeftShoulder = A(0.3, 0, -1.0), Waist = A(-0.1, 0, 0) }),
		{ 0.55, squat({ RightShoulder = A(1.2, 0, -1.2), LeftShoulder = A(0.3, 0, -0.6), Waist = A(-0.25, 0.7, 0) }, 0.45, 0.3) },
		{ 0.85, squat({ RightShoulder = A(1.0, 0, -1.2), Waist = A(-0.2, 0.7, 0) }, 0.4, 0.3) })
	P.aradia_ult = clip({ 0.25, { Root = CFrame.new(0, 1.4, 0), RightShoulder = A(1.6, 0, 1.4), LeftShoulder = A(1.6, 0, -1.4), Neck = A(-0.2, 0, 0), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.3, 0, 0) } },
		{ 0.65, { Root = CFrame.new(0, 2, 0), RightShoulder = A(1.7, 0, 1.3), LeftShoulder = A(1.7, 0, -1.3), Neck = A(-0.3, 0, 0), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.3, 0, 0) } },
		{ 0.75, { Root = CFrame.new(0, 2, 0), RightShoulder = A(3.0, 0, 0.1), LeftShoulder = A(0.3, 0, -0.4), Neck = A(0.2, 0, 0) } },
		{ 0.95, { Root = CFrame.new(0, 1, 0), RightShoulder = A(2.8, 0, 0.1) } })
	IDLE.aradia = function(t) return { Waist = A(0, 0, math.sin(t * 0.8) * 0.05), Neck = A(0.1, 0, math.sin(t * 0.8 + 1) * 0.12), RightShoulder = A(0.15, 0, 0.15), LeftShoulder = A(0.15, 0, -0.15) } end
	IDLE.aradia_ready = function(t)
		return squat({ RightShoulder = A(0.9, 0, 0.5), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.5, 0, -0.3), Waist = A(0, -0.3, 0), Neck = A(0.05, 0.3, 0) }, 0.15 + math.sin(t * 1.8) * 0.03, 0.15)
	end

	local function aradiaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "aradia_heavy", 0.65)
			task.delay(0.08, function() -- the whip goes all the way round her first
				if not root.Parent then return end
				local o = flat(root) * CF(0, 0.6, 0)
				arc(o, 5.5, 0, -TAU, "5A3A1A", 0.25, 0.1):fade(0.35)
				arc(o, 5.6, 0, -TAU, MAROON, 0.12, 0.2):fade(0.3)
				snd(char, "whoosh", 0.22, 0.9)
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, "aradia" .. combo, combo == 3 and 0.48 or 0.4)
		snd(char, "swoosh", 0.18, 1.1 + combo * 0.05)
		task.delay(0.08, function()
			if not root.Parent then return end
			if combo == 1 then whip(root, 1, 0.3, 15, MAROON)
			elseif combo == 2 then
				whip(root, -1, 0.3, 12, MAROON)
				arc(flat(root) * CF(0, 0.7, 0), 12, -0.35, -math.pi + 0.35, RUST, 0.2, 0.25):fade(0.25)
			else -- out, round them, and back to her
				local tip = whip(root, 0.4, -0.4, 16, RUST)
				task.delay(0.12, function()
					if not root.Parent then return end
					hoop(CF(tip + V(0, -0.3, 0)), 1.6, "5A3A1A", 0.22, 0.05):fade(0.25)
					stroke(tip, (flat(root) * CF(0.6, 0.6, -2)).Position, RUST, 0.35, 0.25, 0.1)
				end)
			end
		end)
	end
	local aradiaAct = {
		doom = function(d, root) -- she steps out of the blow; the one who struck it does not
			local o = CFrame.lookAt(d.pos, d.pos + d.dir)
			local char = d.char
			local function strike(i)
				local tip = whip(root, i % 2 == 0 and 1 or -1, -1.0, 16, i == 0 and MAROON or DEAD, true, o)
				cog(CF(tip + V(0, 0.4, 0)) * A(-math.pi / 2, 0, 0), 1.6, MAROON, i % 2 == 0 and -8 or 8, 0.4)
				T.smoke(tip + V(0, -0.5, 0), "B8A688", 6, 2.5, 6, 0.6) -- ruin dust
				if mine(char) then api().shake(i == 0 and 0.18 or 0.08, 0.12) if i == 0 then api().punch(2) end end
			end
			strike(0)
			ghost(char, MAROON, d.n * d.every + 0.5, 0.35)
			local face = cog(CF(d.pos + V(0, FEET + 0.2, 0)) * A(-math.pi / 2, 0, 0), 2.6, MAROON, 2, d.n * d.every + 0.1)
			for i = 1, d.n do
				task.delay(i * d.every - 0.08, function()
					strike(i)
					wisp(d.pos + V(0, 1, 0), 0)
					snd(char, "tick", 0.2, 0.7)
					if i == d.n then face.stop() end
				end)
			end
		end,
	}

	local aradiaCast = {
		["Whip Lash"] = function(char, root)
			pose(char, "aradia_heavy", 0.6)
			task.delay(0.2, function()
				if not root.Parent then return end
				for i, s in { -1, 1, -0.3 } do task.delay((i - 1) * 0.08, function() if root.Parent then whip(root, s, -0.3 + i * 0.2, 13, i == 3 and RUST or MAROON) end end) end
			end)
		end,
		["Voices of the Dead"] = function(char, root)
			pose(char, "cast_raise", 0.6)
			for i = 1, 9 do
				local a = i / 9 * TAU
				wisp(feetOf(root) + V(math.cos(a) * 3.5, 0.3, math.sin(a) * 3.5), i * 0.05)
			end
			for s = -1, 1, 2 do
				local g = ghost(char, DEAD, 0.9, 0.55)
				for _, p in g:GetChildren() do T.tw(p, 0.8, { CFrame = p.CFrame + flat(root).RightVector * s * 3 + V(0, 1.5, 0) }) end
			end
			snd(char, "whoosh", 0.18, 0.6)
			snd(char, "bass", 0.2, 1.4, 0.2)
		end,
		["Rewind"] = function(char, root)
			pose(char, "cast_raise", 0.5)
			cog(flat(root) * CF(0, 1, 2.5), 2.2, MAROON, -14, 0.6)
			cog(flat(root) * CF(2.4, 2.6, 2.7), 1.2, RUST, 26, 0.6)
			ghost(char, MAROON, 0.6, 0.5)
			for i = 0, 1 do -- the rewind arrows: two chevrons pointing back
				local cf = flat(root) * CF(-1.2 - i * 0.9, 1.2, -1.5)
				stroke((cf * CF(0.4, 0.5, 0)).Position, (cf * CF(-0.4, 0, 0)).Position, BONE, 0.2, 0.5, 0, i * 0.06)
				stroke((cf * CF(0.4, -0.5, 0)).Position, (cf * CF(-0.4, 0, 0)).Position, BONE, 0.2, 0.5, 0, i * 0.06)
			end
			for i = 0, 4 do snd(char, "tick", 0.18, 1.3 - i * 0.12, i * 0.07) end
		end,
		["Time Halt"] = function(char, root)
			pose(char, "aradia_ult", 0.8)
			local feet = feetOf(root)
			local c = cog(CF(feet + V(0, 0.2, 0)) * A(-math.pi / 2, 0, 0), 9, MAROON, 3, 1.1)
			task.delay(0.35, function()
				c.stop()
				T.grade(root.Position, 30, { Saturation = -0.9, Contrast = 0.15, TintColor = Color3.fromRGB(255, 220, 215) }, 0.05, 0.5, 0.3)
				snd(char, "tick", 0.35, 0.6)
				snd(char, "glass", 0.2, 0.7, 0.05)
			end)
		end,
	}

	local function aradiaUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		local big = d.name == "ZERO HOUR"
		pose(char, "aradia_ult", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 80, { Saturation = -0.6, TintColor = Color3.fromRGB(255, 215, 205), Contrast = 0.2 }, 0.5, 1.4, 0.4)
		snd(char, "tick", 0.4, 0.5)
		-- the machinery of Time builds itself around her: cogs locking into each other in a ring
		local cogs, n = {}, big and 8 or 6
		for i = 1, n do
			task.delay(0.1 + i * 0.08, function()
				local a = i / n * TAU
				local r = big and 13 or 9
				local cf = CFrame.lookAt(feet + V(math.cos(a) * r, 4 + (i % 2) * 2, math.sin(a) * r), feet + V(0, 4, 0))
				table.insert(cogs, cog(cf, i % 2 == 0 and 2.6 or 1.8, i % 2 == 0 and MAROON or RUST, i % 2 == 0 and 4 or -5.8, 1.9))
				snd(char, "tick", 0.15, 0.9 + i * 0.05)
			end)
		end
		for i = 1, 12 do wisp(feet + V((math.random() - 0.5) * 16, 0.3, (math.random() - 0.5) * 16), 0.3 + math.random() * 1) end
		-- zero: every cog stops dead, and the moment breaks
		task.delay(1.7, function()
			if not root.Parent then return end
			for _, c in cogs do c.stop() end
			ring(feet, 1, big and 30 or 22, MAROON, 0.9, 0.4)
			ring(feet + V(0, 0.15, 0), 1, big and 24 or 17, BONE, 0.4, 0.45, 0.3)
			api().flash(root.Position + V(0, 1, 0), MAROON, 10)
			snd(char, "tick", 0.5, 0.4)
			snd(char, "thunder", 0.35, 1.2, 0.05)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 2, -7), V(7, 3, -5), V(12, 6, 4), V(0, 18, 14), V(0, 14, 16) },
			{ V(0, 2.5, 0), V(0, 3, 0), V(0, 4, 0), V(0, 0, 0), V(0, 0, 0) }, 65)
	end
	add("aradia", { swing = aradiaSwing, act = aradiaAct, cast = aradiaCast, ult = aradiaUlt, page = { line = "[S] ARADIA: STOP THE CLOCKS.", hit = 1.7 } })

	------------------------------------------------------------------ TAVROS, Page of Breath
	local BRONZE, LEAFC, PENNANT, DUSTC = "A15000", "D97A2A", "FFD08A", "B9A27E"

	local function joust(root, side, len, color, delay) -- a jousting streak with a pennant fluttering off it
		task.delay(delay or 0, function()
			if not root.Parent then return end
			local o = flat(root) * CF(side * 0.6, 0.9, 0)
			stroke((o * CF(0, 0, -0.5)).Position, (o * CF(0, 0, -len)).Position, color, 0.4, 0.28, 0.05)
			for i = 1, 4 do
				local p0 = (o * CF(0, 0.3, -len * (0.25 + i * 0.12))).Position
				local p1 = (o * CF(side * 0.6 + math.sin(i) * 0.4, 0.5, -len * (0.25 + i * 0.12) + 1)).Position
				stroke(p0, p1, PENNANT, 0.25, 0.3, 0.2, i * 0.02)
			end
		end)
	end
	local function horns(cf, s, color, dur) -- two curved horns standing up from cf
		for side = -1, 1, 2 do
			arc(cf * CF(side * s * 0.9, 0, 0) * UPRIGHT, s, side < 0 and -math.pi * 0.1 or -math.pi * 0.9, side < 0 and -math.pi * 0.6 or -math.pi * 0.4, color, s * 0.22, 0.1):fade(dur)
		end
	end
	local function leaves(at, n, spread, rise)
		for i = 1, n do
			local l = bit(V(0.45, 0.05, 0.3), CF(at + V((math.random() - 0.5) * spread, math.random() * 1.5, (math.random() - 0.5) * spread)) * A(math.random() * 6, math.random() * 6, 0),
				hex(i % 3 == 0 and BRONZE or LEAFC), 0, "SmoothPlastic")
			fadeOut(l, 0.9 + math.random() * 0.4, { CFrame = l.CFrame * CF((math.random() - 0.5) * 3, rise + math.random() * 2, (math.random() - 0.5) * 3) * A(math.random() * 6, 0, math.random() * 6) })
		end
	end

	-- couched: a long weapon stands about 80 degrees up from the forearm, so shoulder + elbow stay near 0.45 to keep it level
	P.tavros1 = clip({ 0.14, squat({ RightShoulder = A(-0.6, 0, 0.25), RightElbow = A(1.05, 0, 0), LeftShoulder = A(0.7, 0, -0.4), Waist = A(-0.1, -0.35, 0), Neck = A(0, 0.3, 0) }, 0.25, 0.3) },
		{ 0.34, squat({ RightShoulder = A(0.6, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.3, 0, -0.6), Waist = A(-0.35, 0.3, 0), Neck = A(0.3, -0.25, 0) }, 0.45, 0.6) },
		{ 0.66, squat({ RightShoulder = A(0.55, 0, 0.1), LeftShoulder = A(-0.2, 0, -0.6), Waist = A(-0.3, 0.25, 0), Neck = A(0.25, -0.2, 0) }, 0.4, 0.55) })
	P.tavros2 = clip({ 0.14, squat({ RightShoulder = A(0.4, 0, -0.3), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.4, 0, -0.5), Waist = A(-0.05, 1.0, 0), Neck = A(0, -0.8, 0) }, 0.25, 0.3) },
		{ 0.34, squat({ RightShoulder = A(0.45, 0, 0.5), LeftShoulder = A(0.4, 0, -0.7), Waist = A(-0.1, -0.9, 0), Neck = A(0, 0.7, 0) }, 0.35, -0.3) },
		{ 0.66, squat({ RightShoulder = A(0.4, 0, 0.6), LeftShoulder = A(0.4, 0, -0.6), Waist = A(-0.1, -0.95, 0), Neck = A(0, 0.75, 0) }, 0.3, -0.3) })
	P.tavros_heavy = clip({ 0.3, squat({ RightShoulder = A(0.4, 0, 0.4), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.9, 0, -0.3), Waist = A(0.2, -0.6, 0), Neck = A(-0.2, 0, 0) }, 0.55, 0.6) },
		{ 0.44, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.3, 0, -0.6), Waist = A(-0.5, 0.2, 0), Neck = A(0.3, 0, 0) }, 0.6, 0.9) },
		{ 0.8, squat({ RightShoulder = A(1.5, 0, 0), LeftShoulder = A(-0.3, 0, -0.6), Waist = A(-0.45, 0.2, 0) }, 0.55, 0.9) })
	P.tavros_dive = clip({ 0.08, squat({ RightShoulder = A(0.3, 0, 0.5), LeftShoulder = A(0.3, 0, -0.5), Waist = A(-0.3, 0, 0) }, 0.7) },
		{ 0.3, { RightShoulder = A(2.2, 0, 1.0), LeftShoulder = A(2.0, 0, -1.1), Waist = A(0.15, 0, 0), Neck = A(0.1, 0, 0), RightKnee = A(-0.9, 0, 0), LeftKnee = A(-0.3, 0, 0), RightHip = A(-0.3, 0, 0), LeftHip = A(-0.5, 0, 0) } }, -- a skylark, more or less
		{ 0.5, { Root = A(-0.7, 0, 0), RightShoulder = A(0.2, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.9, 0, 0.5), Waist = A(-0.2, 0, 0), Neck = A(0.6, 0, 0), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.9, 0, 0) } },
		{ 0.64, squat({ RightShoulder = A(0.3, 0, 0.1), LeftShoulder = A(0.4, 0, -0.9), Waist = A(-0.6, 0, 0), Neck = A(0.3, 0, 0) }, 0.8, 0.6) },
		{ 0.86, squat({ RightShoulder = A(0.35, 0, 0.1), LeftShoulder = A(0.4, 0, -0.8), Waist = A(-0.45, 0, 0) }, 0.6, 0.6) })
	P.tavros_ult = clip({ 0.3, squat({ RightShoulder = A(0.3, 0, 0.3), LeftShoulder = A(0.3, 0, -0.3), Neck = A(0.35, 0, 0), Waist = A(-0.25, 0, 0) }, 0.5) },
		{ 0.6, { Root = CFrame.new(0, 3, 0), RightShoulder = A(2.6, 0, 1.0), LeftShoulder = A(2.6, 0, -1.0), Neck = A(-0.4, 0, 0), RightKnee = A(-0.9, 0, 0), LeftKnee = A(-0.4, 0, 0) } },
		{ 0.9, { Root = CFrame.new(0, 2, 0), RightShoulder = A(2.4, 0, 1.0), LeftShoulder = A(2.4, 0, -1.0) } })
	IDLE.tavros = function(t) return { Neck = A(0.2 + math.sin(t * 0.7) * 0.05, 0, 0), Waist = A(-0.08, 0, 0), RightShoulder = A(0.2, 0, 0.1), LeftShoulder = A(0.3, 0, -0.1), LeftElbow = A(0.8, 0, 0) } end
	IDLE.tavros_ready = function(t)
		return squat({ RightShoulder = A(0.6, 0, 0.3), RightElbow = A(1.4, 0, 0), LeftShoulder = A(0.7, 0, -0.3), Waist = A(0.1, -0.4, 0), Neck = A(-0.1, 0.3, 0) }, 0.25 + math.sin(t * 2) * 0.02, 0.35)
	end

	local function tavrosSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.dive then
			pose(char, "tavros_dive", 0.82)
			local from, over = root.Position, d.over
			leaves(feetOf(root), 6, 3, 3)
			snd(char, "whoosh", 0.22, 1.2)
			local prev = from
			every(over, function(t) -- the way he went, in leaves and air
				if (root.Position - prev).Magnitude > 1.6 then stroke(prev, root.Position, PENNANT, 0.3, 0.3, 0.3) prev = root.Position end
			end)
			task.delay(over, function()
				if not root.Parent then return end
				local at = feetOf(root) + d.dir * 1.5
				stroke(at + V(0, 7, 0) - d.dir * 2, at, BRONZE, 0.6, 0.3, 0.05)
				horns(CFrame.lookAt(at + V(0, 1.6, 0), at + V(0, 1.6, 0) + d.dir), 1.6, PENNANT, 0.35)
				ring(at, 1, 7, BRONZE, 0.4, 0.22)
				leaves(at, 10, 5, 3)
				T.smoke(at, DUSTC, 10, 3, 8, 0.6)
				snd(char, "kerplunk", 0.3, 0.8)
				if mine(char) then api().shake(0.25, 0.16) api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 2 and "tavros2" or "tavros1", 0.4)
		snd(char, combo == 2 and "swoosh" or "lunge", 0.18, 1.1 + combo * 0.05)
		if combo == 2 then task.delay(0.08, function() if root.Parent then arc(flat(root) * CF(0, 0.8, 0), 8, -0.3, -math.pi + 0.3, BRONZE, 0.4, 0.15):fade(0.25) leaves((flat(root) * CF(0, 0, -5)).Position, 4, 4, 2) end end)
		else joust(root, combo == 3 and 0 or 0.5, combo == 3 and 13 or 11, combo == 3 and LEAFC or BRONZE, 0.1) end
		if d.run then -- at the gallop
			horns(flat(root) * CF(0, 1.6, -2.5), 1.1, PENNANT, 0.3)
			T.smoke(feetOf(root), DUSTC, 6, 2, 6, 0.5)
			snd(char, "collide", 0.14, 1.3, 0.1)
			if mine(char) then api().punch(1.5) end
		end
	end

	local tavrosCast = {
		["Lance Charge"] = function(char, root)
			pose(char, "tavros_heavy", 0.5)
			local from = root.Position
			horns(flat(root) * CF(0, 1.6, -2.5), 1.2, BRONZE, 0.4)
			for i = 0, 5 do task.delay(i * 0.05, function()
				if root.Parent then T.smoke(feetOf(root), DUSTC, 3, 1.5, 4, 0.5) end -- hoof dust down the line
			end) end
			task.delay(0.25, function() if root.Parent then stroke(from + V(0, 1, 0), root.Position + V(0, 1, 0), BRONZE, 0.5, 0.3, 0.1) leaves(root.Position, 8, 3, 3) end end)
			snd(char, "lunge", 0.3, 0.9)
		end,
		["Animal Communion"] = function(char, root)
			pose(char, "cast_sweep", 0.55)
			local cf = flat(root) * CF(0, 1.5, -6)
			horns(cf, 1.6, PENNANT, 0.7) -- the animal's own shape, answering
			hoop(cf * UPRIGHT, 1.5, BRONZE, 0.2, 0.2):fade(0.7)
			for i = 1, 5 do glint((cf * CF((math.random() - 0.5) * 3, (math.random() - 0.5) * 2, 0)).Position, 0.8, PENNANT, 0.5, i * 0.08) end
			snd(char, "ping", 0.2, 0.9)
			snd(char, "bass", 0.15, 1.6, 0.1)
		end,
	}

	local function tavrosUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "tavros_ult", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 232, 205), Saturation = 0.1 }, 0.4, 1.4, 0.4)
		snd(char, "whoosh", 0.4, 0.6)
		-- the updraft: a column of wind that winds up from the ground, leaves riding it, and he goes up with it
		local spin = {}
		for i = 1, 5 do
			local h = hoop(CF(feet + V(0, i * 1.2, 0)), 2 + i * 0.7, i % 2 == 0 and LEAFC or "FFF1DA", 0.25, 0.4)
			table.insert(spin, h)
		end
		every(1.6, function(t)
			for i, h in spin do h:set(CF(feet + V(0, i * 1.2 + t * 4, 0)) * A(0, t * (3 + i), 0), 2 + i * 0.7 + t * 2) end
		end, function() for _, h in spin do h:fade(0.2) end end)
		for i = 0, 6 do task.delay(i * 0.18, leaves, feet + V(0, 1, 0), 6, 8, 7) end
		task.delay(1.6, function()
			if not root.Parent then return end
			ring(feet, 2, 22, PENNANT, 0.8, 0.4)
			leaves(feet, 24, 20, 10)
			horns(o * CF(0, 6, -1), 3, BRONZE, 0.6)
			api().flash(root.Position + V(0, 2, 0), PENNANT, 9)
			snd(char, "thunder", 0.3, 1.3)
			snd(char, "whoosh", 0.35, 1.1)
			if mine(char) then api().shake(0.4, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 0.5, -6), V(-5, 1, -6), V(-6, 6, -4), V(0, 16, -12), V(0, 14, -14) },
			{ V(0, 2, 0), V(0, 3, 0), V(0, 6, 0), V(0, 2, 0), V(0, 1, 0) }, 70)
	end
	add("tavros", { swing = tavrosSwing, cast = tavrosCast, ult = tavrosUlt, page = { line = "[S] TAVROS: bELIEVE IN YOURSELF.", hit = 1.6 } })

	------------------------------------------------------------------ SOLLUX, Mage of Doom
	local RED, BLUE, YELLOW, BEE = "FF2A2A", "3B7BFF", "A1A100", "FFD21E"

	local function twin(a, b, w, dur, delay) -- the signature: one red line and one blue line, side by side
		local side = (b - a).Unit:Cross(V(0, 1, 0))
		if side.Magnitude < 0.1 then side = V(1, 0, 0) end
		side = (side.Unit + V(0, 1, 0)).Unit * w * 0.9 -- diagonal, a gap between them: two colours from any angle, never one white bar
		H.ink(a - side, b - side, RED, w * 0.6, dur, delay) -- solid paint core: additive glow alone washes to white over a bright sky
		H.ink(a + side, b + side, BLUE, w * 0.6, dur, delay)
		stroke(a - side, b - side, RED, w, dur, 0.45, delay)
		stroke(a + side, b + side, BLUE, w, dur, 0.45, delay)
	end
	local function binary(at, n, spread) -- ones and zeroes: thin bars (1) and small squares (0) shaken loose
		for i = 1, n do
			local one = i % 2 == 0
			local b = bit(one and V(0.08, 0.4, 0.08) or V(0.28, 0.28, 0.06), CF(at + V((math.random() - 0.5) * spread, (math.random() - 0.5) * spread, (math.random() - 0.5) * spread)),
				hex(i % 3 == 0 and BLUE or (i % 3 == 1 and RED or "FFFFFF")), 0.1)
			fadeOut(b, 0.5 + math.random() * 0.4, { CFrame = b.CFrame - V(0, 2 + math.random() * 2, 0) })
		end
	end
	local function bees(at, n)
		for i = 1, n do
			local b = bit(V(0.22, 0.18, 0.3), CF(at), hex(BEE), 0, "SmoothPlastic")
			local seed = math.random() * 6
			every(0.9, function(t)
				b.CFrame = CF(at + V(math.cos(t * 9 + seed) * (1 + t * 2), math.sin(t * 13 + seed) * 0.6 + t, math.sin(t * 7 + seed) * (1 + t * 2)))
			end, function() b:Destroy() end)
		end
	end
	local function eyes(char) local h = char:FindFirstChild("Head") return h and (h.CFrame * CF(0, 0.15, -0.6)).Position end

	P.sollux1 = clip({ 0.14, { RightShoulder = A(0.7, 0, 0.3), RightElbow = A(1.6, 0, 0), Waist = A(0, -0.4, 0), Neck = A(0.2, 0, 0) } },
		{ 0.32, { RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(0.4, 0, -0.3), Waist = A(-0.1, 0.2, 0), Neck = A(0.1, 0, 0) } },
		{ 0.66, { RightShoulder = A(1.5, 0, 0), Waist = A(-0.1, 0.2, 0) } })
	P.sollux_heavy = clip({ 0.3, { RightShoulder = A(0.5, 0, 0.5), LeftShoulder = A(0.5, 0, -0.5), RightElbow = A(1.8, 0, 0), LeftElbow = A(1.8, 0, 0), Neck = A(0.4, 0, 0), Waist = A(-0.2, 0, 0) } },
		{ 0.44, { RightShoulder = A(1.57, 0, -0.2), LeftShoulder = A(1.57, 0, 0.2), Neck = A(-0.1, 0, 0), Waist = A(0.15, 0, 0) } },
		{ 0.8, { RightShoulder = A(1.5, 0, -0.2), LeftShoulder = A(1.5, 0, 0.2), Waist = A(0.1, 0, 0) } })
	P.sollux_eyes1 = clip({ 0.14, { Neck = A(-0.35, 0, 0), Waist = A(-0.15, 0, 0), LeftShoulder = A(1.9, 0, 0.5), LeftElbow = A(1.9, 0, 0), RightShoulder = A(-0.2, 0, 0.3) } }, -- two fingers to the glasses
		{ 0.3, { Neck = A(0.05, 0, 0), Waist = A(-0.1, 0, 0), LeftShoulder = A(2.0, 0, 0.45), LeftElbow = A(1.9, 0, 0), RightShoulder = A(-0.3, 0, 0.4) } },
		{ 0.8, { Neck = A(0, 0, 0), LeftShoulder = A(2.0, 0, 0.45), LeftElbow = A(1.8, 0, 0), RightShoulder = A(-0.2, 0, 0.35) } })
	P.sollux_eyes2 = clip({ 0.14, { Neck = A(-0.3, 0.25, 0), Waist = A(-0.1, 0.2, 0), LeftShoulder = A(0.4, 0, -0.6), RightShoulder = A(0.4, 0, 0.6) } },
		{ 0.3, { Neck = A(0.1, -0.05, 0), Waist = A(-0.2, 0, 0), LeftShoulder = A(0.2, 0, -0.9), RightShoulder = A(0.2, 0, 0.9) } },
		{ 0.8, { Neck = A(0.05, 0, 0), Waist = A(-0.15, 0, 0), LeftShoulder = A(0.2, 0, -0.8), RightShoulder = A(0.2, 0, 0.8) } })
	P.sollux_lift = clip({ 0.14, { RightShoulder = A(1.1, 0, 0.3), LeftShoulder = A(1.1, 0, -0.3), Neck = A(-0.1, 0, 0), Waist = A(-0.15, 0, 0) } },
		{ 0.4, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(2.5, 0, 0.6), LeftShoulder = A(2.5, 0, -0.6), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0), Neck = A(0.3, 0, 0), Waist = A(0.15, 0, 0) } },
		{ 0.68, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(2.7, 0, 0.2), LeftShoulder = A(2.7, 0, -0.2), Neck = A(0.35, 0, 0), Waist = A(0.2, 0, 0) } },
		{ 0.77, squat({ RightShoulder = A(0.6, 0, 0.1), LeftShoulder = A(0.6, 0, -0.1), Neck = A(-0.1, 0, 0), Waist = A(-0.45, 0, 0) }, 0.4) },
		{ 0.92, squat({ RightShoulder = A(0.6, 0, 0.1), LeftShoulder = A(0.6, 0, -0.1), Waist = A(-0.35, 0, 0) }, 0.3) })
	P.sollux_ult = clip({ 0.3, { Root = CFrame.new(0, 1.5, 0), RightShoulder = A(0.4, 0, 0.9), LeftShoulder = A(0.4, 0, -0.9), Neck = A(0.5, 0, 0), Waist = A(-0.3, 0, 0) } },
		{ 0.62, { Root = CFrame.new(0, 2, 0), RightShoulder = A(0.4, 0, 1.0), LeftShoulder = A(0.4, 0, -1.0), Neck = A(0.6, 0, 0), Waist = A(-0.35, 0, 0) } },
		{ 0.68, { Root = CFrame.new(0, 2, 0.4), RightShoulder = A(0.2, 0, 1.3), LeftShoulder = A(0.2, 0, -1.3), Neck = A(-0.1, 0, 0), Waist = A(0.3, 0, 0) } },
		{ 0.94, { Root = CFrame.new(0, 1.4, 0.4), RightShoulder = A(0.2, 0, 1.3), LeftShoulder = A(0.2, 0, -1.3), Waist = A(0.25, 0, 0) } })
	IDLE.sollux = function(t) return { Waist = A(-0.2 + math.sin(t * 1.5) * 0.02, 0, 0), Neck = A(-0.12, math.sin(t * 0.4) * 0.1, 0), RightShoulder = A(0.15, 0, 0.2), LeftShoulder = A(0.15, 0, -0.2) } end
	IDLE.sollux_ready = function(t)
		return { Root = CFrame.new(0, 0.3 + math.sin(t * 3) * 0.08, 0), RightShoulder = A(0.9, 0, 0.5), RightElbow = A(0.9, 0, 0), LeftShoulder = A(0.9, 0, -0.5), LeftElbow = A(0.9, 0, 0), Neck = A(0.1, 0, 0) }
	end

	local function lash(a, b, color, w, dur) -- one eye's worth
		H.ink(a, b, color, w * 0.6, dur)
		stroke(a, b, color, w, dur, 0.35)
		glint(b, w * 4, color, 0.25)
	end
	local function solluxSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then -- nobody has to touch anybody
			pose(char, "sollux_lift", 1.0)
			snd(char, "bass", 0.25, 1.3)
			for i, m in d.models or {} do
				local r = m.Parent and m:FindFirstChild("HumanoidRootPart")
				if not r then continue end
				local col = i % 2 == 1 and RED or BLUE
				local a, b = hoop(CF(r.Position), 2.4, col, 0.25, 0.1), hoop(CF(r.Position), 2.4, i % 2 == 1 and BLUE or RED, 0.18, 0.2)
				every(d.wait, function(t)
					if not r.Parent then return end
					a:set(CF(r.Position) * A(t * 5, 0, 0.5), 2.4)
					b:set(CF(r.Position) * A(0.5, 0, -t * 5), 2.6)
				end, function() a:fade(0.12) b:fade(0.12) end)
				for k = 0, 4 do task.delay(k * 0.13, function()
					local e = eyes(char)
					if e and r.Parent then stroke(e, r.Position, col, 0.12, 0.14, 0.2) end
				end) end
				snd(char, "lightning", 0.14, 1.7, i * 0.1)
			end
			return
		end
		pose(char, d.combo == 2 and "sollux_eyes2" or "sollux_eyes1", 0.42)
		for i, to in d.to or {} do
			task.delay((d.wait or 0.1) - 0.02 + (i - 1) * (d.every or 0.09), function()
				local e = root.Parent and eyes(char)
				if not e then return end
				local side = flat(root).RightVector * (i == 1 and 0.22 or -0.22)
				lash(e + side, to + side, i == 1 and RED or BLUE, 0.32, 0.18)
				binary(to, 3, 1.5)
				snd(char, "lightning", 0.13, i == 1 and 1.7 or 2.0)
			end)
		end
	end
	local solluxAct = {
		slam = function(d, root)
			for i, at in d.list do
				local feet = V(at.X, math.min(at.Y - 1.5, root.Position.Y + FEET + 0.3), at.Z)
				ring(feet, 0.5, d.two and 6 or 4.5, i == 1 and RED or BLUE, 0.4, 0.25)
				binary(at, 10, 4)
				T.smoke(feet, "8A8A8A", 6, 2.5, 7, 0.45)
				twin(at + V(0, 9, 0), at, 0.3, 0.25)
			end
			snd(d.char, "collide", 0.3, d.two and 0.7 or 0.95)
			snd(d.char, "lightning", 0.2, 1.3)
			if mine(d.char) then api().shake(0.25, 0.16) api().punch(3) end
		end,
	}

	local solluxCast = {
		["Psionic Bolt"] = function(char, root)
			pose(char, "sollux_heavy", 0.45)
			task.delay(0.15, function()
				if not root.Parent then return end
				local from = eyes(char) or root.Position
				for _, s in { -1, 1 } do
					local cf = flat(root) * A(0, s * 0.05, 0)
					stroke(from, (cf * CF(0, 1.4, -24)).Position, s < 0 and RED or BLUE, 0.35, 0.3, 0)
				end
				binary(from + flat(root).LookVector * 3, 8, 2)
				snd(char, "lightning", 0.22, 1.6)
			end)
		end,
		["Psionic Grip"] = function(char, root)
			pose(char, "sollux_ult", 0.7)
			local feet = feetOf(root)
			ring(feet, 1, 18, RED, 0.35, 0.4)
			ring(feet + V(0, 0.2, 0), 1, 17, BLUE, 0.35, 0.45)
			for i = 1, 12 do -- the ground lifts in pieces, held up, crackling
				local a, r = math.random() * TAU, 4 + math.random() * 12
				local at = feet + V(math.cos(a) * r, 0, math.sin(a) * r)
				local rock = T.api().part({ Size = V(0.8, 0.5, 0.7) * (0.7 + math.random()), CFrame = CF(at), Color = hex("5A5650"), Material = "Slate", Parent = T.folder })
				T.tw(rock, 0.4, { CFrame = CF(at + V(0, 2.5 + math.random() * 2, 0)) * A(math.random(), math.random(), 0) })
				task.delay(0.4, function() twin(at + V(0, 0.2, 0), rock.Position, 0.06, 0.5) end)
				task.delay(1.4, fadeOut, rock, 0.3, { CFrame = CF(at) })
			end
			bees(root.Position + V(0, 2, 0), 5)
			snd(char, "lightning", 0.3, 0.9)
			snd(char, "bass", 0.2, 1.2, 0.1)
		end,
	}

	local function solluxUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "sollux_ult", DUR)
		T.grade(root.Position, 80, { Saturation = -0.4, Contrast = 0.3, TintColor = Color3.fromRGB(235, 225, 255) }, 0.4, 1.4, 0.3)
		snd(char, "bass", 0.4, 0.6)
		-- the charge: both colours gather at his eyes while the binary falls away from him
		for i = 0, 8 do task.delay(i * 0.14, function()
			if not root.Parent then return end
			local e = eyes(char) or root.Position
			binary(e, 6, 4)
			for s = -1, 1, 2 do glint(e + o.RightVector * s * 0.3, 0.5 + i * 0.1, s < 0 and RED or BLUE, 0.2) end
		end) end
		bees(root.Position + V(0, 3, 0), 10)
		-- the blast: two beams, red and blue, all the way down the line
		task.delay(1.6, function()
			if not root.Parent then return end
			local e = eyes(char) or root.Position
			local tip = e + o.LookVector * 60
			twin(e, tip, 0.7, 0.45)
			api().flash(e, "FFFFFF", 8)
			for i = 1, 6 do binary(e:Lerp(tip, i / 6), 6, 3) end
			snd(char, "thunder", 0.4, 1.0)
			snd(char, "lightning", 0.4, 0.8)
			if mine(char) then api().shake(0.55, 0.4) end
		end)
		filmUlt(root, DUR, o, { V(0, 2.2, -4), V(0.3, 2.3, -3), V(5, 3, 3), V(9, 4, -8), V(6, 5, -20) },
			{ V(0, 2.2, 0), V(0, 2.2, 0), V(0, 2, -10), V(0, 2, -30), V(0, 2, -50) }, 60)
	end
	add("sollux", { swing = solluxSwing, act = solluxAct, cast = solluxCast, ult = solluxUlt, page = { line = "[S] SOLLUX: 2HOOT.", hit = 1.6 } })

	------------------------------------------------------------------ KARKAT, Knight of Blood
	local CANDY, GREY, BLOOD, SCRAWL = "FF2020", "626262", "B30000", "FFFFFF"

	local function hook(root, side, tilt, r, delay) -- a sickle's short hooked arc, with the point flicked at the end
		task.delay(delay or 0, function()
			if not root.Parent then return end
			local cf = flat(root) * CF(side * 0.6, 0.7, 0) * A(0, 0, tilt)
			local a0 = side > 0 and -0.2 or -math.pi + 0.2
			local a1 = side > 0 and -math.pi * 0.75 or -math.pi * 0.25
			arc(cf, r, a0, a1, GREY, 0.35, 0.1):fade(0.2)
			arc(cf, r + 0.25, a0, a1, CANDY, 0.18, 0.1):fade(0.25)
			local tip = cf * V(math.cos(a1) * r, 0, math.sin(a1) * r)
			stroke(tip, tip + (cf.Position - tip).Unit * 1.2 + V(0, 0.3, 0), CANDY, 0.15, 0.2, 0.1)
		end)
	end
	local function scrawl(cf, r, n, color, dur) -- jagged lines bursting out: shouting, drawn
		for i = 1, n do
			local a = i / n * TAU + math.random() * 0.2
			local prev = cf * V(math.cos(a) * r * 0.4, math.sin(a) * r * 0.4, 0)
			for k = 1, 3 do
				local nxt = cf * V(math.cos(a + (k % 2 == 0 and 0.12 or -0.12)) * r * (0.4 + k * 0.22), math.sin(a + (k % 2 == 0 and 0.12 or -0.12)) * r * (0.4 + k * 0.22), 0)
				stroke(prev, nxt, color, 0.12, dur, 0, k * 0.02)
				prev = nxt
			end
		end
	end
	local function chain(a, b, color, dur) -- links of a chain from a to b
		local n = math.clamp(math.floor((b - a).Magnitude / 1.1), 3, 12) -- shortcut: a long chain is stretched links, not more of them
		for i = 0, n - 1 do
			local p = a:Lerp(b, (i + 0.5) / n)
			local cf = CFrame.lookAt(p, b) * A(0, 0, i % 2 == 0 and 0 or math.pi / 2)
			hoop(cf * A(math.pi / 2, 0, 0), 0.35, color, 0.1, 0.05):fade(dur)
		end
	end

	P.karkat1 = clip({ 0.12, { RightShoulder = A(2.0, 0, 0.9), RightElbow = A(1.0, 0, 0), Waist = A(0.1, -0.6, 0), Neck = A(-0.2, 0, 0) } },
		{ 0.3, squat({ RightShoulder = A(1.2, 0, -1.1), RightElbow = A(0.4, 0, 0), LeftShoulder = A(0.4, 0, 0.4), Waist = A(-0.25, 0.6, 0), Neck = A(-0.2, 0, 0) }, 0.3, 0.3) },
		{ 0.62, squat({ RightShoulder = A(1.0, 0, -1.2), Waist = A(-0.2, 0.6, 0) }, 0.25, 0.3) })
	P.karkat2 = clip({ 0.12, { LeftShoulder = A(2.0, 0, -0.9), LeftElbow = A(1.0, 0, 0), Waist = A(0.1, 0.6, 0), Neck = A(-0.2, 0, 0) } },
		{ 0.3, squat({ LeftShoulder = A(1.2, 0, 1.1), LeftElbow = A(0.4, 0, 0), RightShoulder = A(0.4, 0, -0.4), Waist = A(-0.25, -0.6, 0), Neck = A(-0.2, 0, 0) }, 0.3, -0.3) },
		{ 0.62, squat({ LeftShoulder = A(1.0, 0, 1.2), Waist = A(-0.2, -0.6, 0) }, 0.25, -0.3) })
	P.karkat3 = clip({ 0.14, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(2.9, 0, 0.4), LeftShoulder = A(2.9, 0, -0.4), Waist = A(0.3, 0, 0), Neck = A(-0.1, 0, 0) } },
		{ 0.34, squat({ RightShoulder = A(1.0, 0, -0.4), LeftShoulder = A(1.0, 0, 0.4), Waist = A(-0.6, 0, 0), Neck = A(0.1, 0, 0) }, 0.55, 0.2) },
		{ 0.66, squat({ RightShoulder = A(0.9, 0, -0.4), LeftShoulder = A(0.9, 0, 0.4), Waist = A(-0.5, 0, 0) }, 0.5, 0.2) })
	P.karkat_back = clip({ 0.12, { RightShoulder = A(1.2, 0, -1.2), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.5, 0, -0.5), Waist = A(0.05, 0.7, 0), Neck = A(-0.1, -0.3, 0) } },
		{ 0.32, squat({ RightShoulder = A(1.4, 0, 1.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.3, 0, -0.7), Waist = A(-0.25, -0.6, 0), Neck = A(-0.1, 0.3, 0) }, 0.3, -0.3) },
		{ 0.62, squat({ RightShoulder = A(1.3, 0, 1.2), LeftShoulder = A(0.3, 0, -0.7), Waist = A(-0.2, -0.6, 0) }, 0.25, -0.3) })
	P.karkat_chop = clip({ 0.18, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(3.0, 0, 0.3), RightElbow = A(0.5, 0, 0), LeftShoulder = A(0.7, 0, -0.5), LeftElbow = A(1.2, 0, 0), Waist = A(0.3, -0.2, 0), Neck = A(-0.1, 0, 0) } },
		{ 0.36, squat({ RightShoulder = A(0.9, 0, -0.3), RightElbow = A(0.2, 0, 0), LeftShoulder = A(-0.4, 0, -0.5), Waist = A(-0.6, 0.2, 0), Neck = A(0.2, 0, 0) }, 0.55, 0.3) },
		{ 0.66, squat({ RightShoulder = A(0.7, 0, -0.4), RightElbow = A(0.6, 0, 0), LeftShoulder = A(-0.4, 0, -0.5), Waist = A(-0.5, 0.3, 0) }, 0.5, 0.3) })
	P.karkat_thresh = clip({ 0.14, squat({ RightShoulder = A(1.3, 0, -1.2), RightElbow = A(0.8, 0, 0), Waist = A(-0.1, 0.8, 0) }, 0.4, 0.2) },
		spinKeys(0.2, 0.62, 1, 0.5, { RightShoulder = A(1.57, 0, 1.4), LeftShoulder = A(1.2, 0, -1.3), Waist = A(-0.15, 0, 0), Neck = A(-0.2, 0, 0) }),
		{ 0.78, squat({ RightShoulder = A(1.3, 0, 1.3), LeftShoulder = A(0.5, 0, -0.9), Waist = A(-0.35, -0.3, 0), Neck = A(-0.2, 0, 0) }, 0.55, 0.3) })
	P.karkat_yell = clip({ 0.15, squat({ RightShoulder = A(0.3, 0, 0.9), LeftShoulder = A(0.3, 0, -0.9), RightElbow = A(1.4, 0, 0), LeftElbow = A(1.4, 0, 0), Waist = A(0.3, 0, 0), Neck = A(0.4, 0, 0) }, 0.35) },
		{ 0.4, squat({ RightShoulder = A(0.6, 0, 1.3), LeftShoulder = A(0.6, 0, -1.3), Waist = A(-0.3, 0, 0), Neck = A(-0.3, 0, 0) }, 0.45) },
		{ 0.8, squat({ RightShoulder = A(0.5, 0, 1.2), LeftShoulder = A(0.5, 0, -1.2), Waist = A(-0.25, 0, 0), Neck = A(-0.25, 0, 0) }, 0.4) })
	IDLE.karkat = function(t) return { Waist = A(-0.15, 0, 0), Neck = A(-0.15, math.sin(t * 2.2) * 0.12, 0), RightShoulder = A(0.4, 0, -0.5), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.4, 0, 0.5), LeftElbow = A(1.6, 0, 0) } end
	IDLE.karkat_ready = function(t)
		return squat({ RightShoulder = A(0.9, 0, 0.4), RightElbow = A(1.1, 0, 0), LeftShoulder = A(0.9, 0, -0.4), LeftElbow = A(1.1, 0, 0), Waist = A(-0.2, 0, 0), Neck = A(-0.1, 0, 0) }, 0.3 + math.sin(t * 5) * 0.02, 0.25)
	end

	local function karkatSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then -- everything he has been holding in, all the way round
			local n = d.n or 0
			pose(char, "karkat_thresh", 0.62)
			snd(char, "whoosh", 0.22, 1.2)
			task.delay(0.14, function()
				if not root.Parent then return end
				for i = 0, n >= 3 and 2 or 1 do
					local o = flat(root) * CF(0, 0.6 + i * 0.35, 0) * A((i - 1) * 0.12, 0, 0)
					arc(o, 7 + n * 0.6 - i * 0.7, 0, -TAU, i == 0 and GREY or CANDY, i == 0 and 0.5 or 0.25, 0.1):fade(0.28, i * 0.04)
				end
				snd(char, "slash", 0.3, 0.9 - n * 0.04)
			end)
			task.delay(0.25, function()
				if not root.Parent then return end
				if n > 0 then
					scrawl(CFrame.lookAt(root.Position + V(0, 2.6, 0), workspace.CurrentCamera.CFrame.Position), 1.5 + n * 0.6, 4 + n * 2, CANDY, 0.35)
					ring(feetOf(root), 1, 7.5 + n * 0.6, CANDY, 0.25, 0.3)
					snd(char, "bass", 0.12 + n * 0.05, 1.2)
				end
				T.smoke(feetOf(root), "8A8A8A", 5 + n, 3, 6, 0.4)
				if mine(char) then api().shake(0.14 + n * 0.03, 0.12) api().punch(2 + n * 0.5) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 1 and "karkat1" or combo == 2 and "karkat_back" or "karkat_chop", combo == 3 and 0.45 or 0.34)
		snd(char, "slash", 0.18, 1.2 + combo * 0.06)
		if combo == 1 then hook(root, 1, 0.25, 3.4, 0.06) hook(root, 1, -0.1, 3.0, 0.1)
		elseif combo == 2 then hook(root, -1, -0.25, 3.4, 0.06) hook(root, -1, 0.1, 3.0, 0.1)
		else hook(root, 1, 1.3, 3.8, 0.1) hook(root, 1, 1.1, 3.2, 0.14) end
	end
	local karkatAct = {
		temper = function(d, root) -- it shows: scribbles coming off his head, more each time
			local head = d.char:FindFirstChild("Head")
			if not head then return end
			local at = head.Position + V(0, 1.2, 0)
			scrawl(CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position), 0.7 + d.n * 0.2, 2 + d.n, d.n >= 5 and SCRAWL or CANDY, 0.25)
			if d.n >= 5 then snd(d.char, "tick", 0.12, 0.7) end
		end,
	}

	local karkatCast = {
		["Sickle Sweep"] = function(char, root)
			pose(char, "spin", 0.55)
			for i = 0, 3 do
				task.delay(0.08 + i * 0.07, function()
					if not root.Parent then return end
					local o = flat(root) * CF(0, 0.6, 0) * A(0, -i * math.pi / 2, 0)
					arc(o, 11, -0.2, -math.pi / 2 - 0.4, GREY, 0.5, 0.1):fade(0.25)
					arc(o, 11.4, -0.2, -math.pi / 2 - 0.4, CANDY, 0.22, 0.1):fade(0.3)
					snd(char, "slash", 0.2, 1 + i * 0.08)
				end)
			end
		end,
		["Leader's Tirade"] = function(char, root)
			pose(char, "karkat_yell", 0.9)
			local face = flat(root) * CF(0, 1.8, -1.2)
			for i = 0, 2 do task.delay(i * 0.18, scrawl, face, 3 + i * 2, 10, i == 1 and SCRAWL or CANDY, 0.4) end
			ring(feetOf(root), 1, 20, CANDY, 0.4, 0.5)
			snd(char, "bass", 0.35, 0.9)
			snd(char, "thunder", 0.15, 2, 0.1)
		end,
	}

	local function karkatUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "karkat_yell", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 205, 205), Saturation = -0.2, Contrast = 0.15 }, 0.4, 1.5, 0.4)
		snd(char, "bass", 0.4, 0.7)
		-- the bond: chains run out from him to everyone on his side (and out to the edge when he is on his own)
		local mates = {}
		for _, pl in game:GetService("Players"):GetPlayers() do
			local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if r and r ~= root and (r.Position - root.Position).Magnitude < 40 then table.insert(mates, r.Position) end
		end
		if #mates == 0 then for i = 1, 6 do local a = i / 6 * TAU table.insert(mates, root.Position + V(math.cos(a) * 14, 0, math.sin(a) * 14)) end end
		for i, p in mates do task.delay(0.3 + i * 0.1, function() if root.Parent then chain(root.Position, p, CANDY, 1.4) snd(char, "snap", 0.2, 1.2) end end) end
		-- the Blood sign drawn as a scrawl over him, then it all pulls tight
		task.delay(0.6, scrawl, o * CF(0, 5, 1), 4, 12, CANDY, 1)
		task.delay(1.6, function()
			if not root.Parent then return end
			ring(feet, 1, 40, CANDY, 1, 0.5)
			ring(feet + V(0, 0.2, 0), 1, 30, SCRAWL, 0.4, 0.5, 0.3)
			for _, p in mates do glint(p + V(0, 2, 0), 2.5, CANDY, 0.5) end
			api().flash(root.Position + V(0, 1, 0), CANDY, 10)
			snd(char, "thunder", 0.3, 1.2)
			snd(char, "ping", 0.3, 0.9)
			if mine(char) then api().shake(0.35, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 1.6, -3.5), V(1.5, 1.4, -4), V(6, 5, -8), V(9, 9, -13), V(10, 10, -16) },
			{ V(0, 1.7, 0), V(0, 1.8, 0), V(0, 3, 0), V(0, 2, 0), V(0, 2, 0) }, 65)
	end
	add("karkat", { swing = karkatSwing, act = karkatAct, cast = karkatCast, ult = karkatUlt, page = { line = "[S] KARKAT: LEAD.", hit = 1.6 } })

	------------------------------------------------------------------ NEPETA, Rogue of Heart
	local OLIVE, CATG, PAW, PINKH = "416600", "9EE05A", "2E4A10", "FF6FB5"

	local function claws(cf, len, color, dur, delay) -- three parallel scratches
		for i = -1, 1 do
			stroke((cf * CF(i * 0.45, len / 2, 0)).Position, (cf * CF(i * 0.45 + 0.2, -len / 2, 0)).Position, color, 0.18, dur, 0, (delay or 0) + (i + 1) * 0.02)
		end
	end
	local function paw(at, s) -- a pawprint pressed into the ground
		local pad = bit(V(0.9, 0.05, 0.75) * s, CF(at), hex(PAW), 0.1, "SmoothPlastic")
		fadeOut(pad, 1.2)
		for i = -1.5, 1.5 do
			local toe = bit(V(0.32, 0.05, 0.32) * s, CF(at + V(i * 0.38 * s, 0, -0.62 * s - (math.abs(i) < 1 and 0.12 * s or 0))), hex(PAW), 0.1, "SmoothPlastic")
			fadeOut(toe, 1.2)
		end
	end
	local function catEyes(cf, s, dur) -- two slit eyes that open in the dark, then close
		for side = -1, 1, 2 do
			local e = bit(V(0.9 * s, 0.05, 0.05), cf * CF(side * s, 0, 0), hex(CATG), 0)
			T.tw(e, 0.15, { Size = V(0.9 * s, 0.6 * s, 0.05) })
			local slit = bit(V(0.12 * s, 0.05, 0.05), cf * CF(side * s, 0, -0.03), hex("101010"), 0, "SmoothPlastic")
			T.tw(slit, 0.15, { Size = V(0.12 * s, 0.55 * s, 0.05) })
			task.delay(dur, function() T.tw(e, 0.1, { Size = V(0.9 * s, 0.02, 0.05) }) T.tw(slit, 0.1, { Size = V(0.12 * s, 0.02, 0.05) }) end)
			task.delay(dur + 0.12, function() e:Destroy() slit:Destroy() end)
		end
	end

	P.nepeta1 = clip({ 0.1, squat({ RightShoulder = A(2.4, 0, 0.6), RightElbow = A(0.8, 0, 0), Waist = A(0.1, -0.5, 0) }, 0.35, 0.2) },
		{ 0.26, squat({ RightShoulder = A(1.0, 0, -0.7), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.6, 0, 0.3), Waist = A(-0.3, 0.5, 0) }, 0.45, 0.3) },
		{ 0.6, squat({ RightShoulder = A(0.9, 0, -0.7), Waist = A(-0.25, 0.5, 0) }, 0.4, 0.3) })
	P.nepeta2 = clip({ 0.1, squat({ LeftShoulder = A(2.4, 0, -0.6), LeftElbow = A(0.8, 0, 0), Waist = A(0.1, 0.5, 0) }, 0.35, -0.2) },
		{ 0.26, squat({ LeftShoulder = A(1.0, 0, 0.7), LeftElbow = A(0.3, 0, 0), RightShoulder = A(0.6, 0, -0.3), Waist = A(-0.3, -0.5, 0) }, 0.45, -0.3) },
		{ 0.6, squat({ LeftShoulder = A(0.9, 0, 0.7), Waist = A(-0.25, -0.5, 0) }, 0.4, -0.3) })
	P.nepeta3 = clip({ 0.14, squat({ RightShoulder = A(0.4, 0, 0.5), LeftShoulder = A(0.4, 0, -0.5), Waist = A(-0.6, 0, 0), Neck = A(0.5, 0, 0) }, 0.9, 0) },
		{ 0.34, { Root = CFrame.new(0, 1.6, -1) * A(-0.4, 0, 0), RightShoulder = A(2.6, 0, 0.4), LeftShoulder = A(2.6, 0, -0.4), RightKnee = A(-1.2, 0, 0), LeftKnee = A(-1.2, 0, 0), RightHip = A(0.8, 0, 0), LeftHip = A(0.8, 0, 0) } },
		{ 0.6, squat({ RightShoulder = A(1.1, 0, 0.3), LeftShoulder = A(1.1, 0, -0.3), Waist = A(-0.6, 0, 0), Neck = A(0.4, 0, 0) }, 0.85, 0.2) })
	P.nepeta_rake = clip({ 0.12, squat({ RightShoulder = A(2.7, 0, 0.9), LeftShoulder = A(2.7, 0, -0.9), RightElbow = A(0.8, 0, 0), LeftElbow = A(0.8, 0, 0), Waist = A(0.2, 0, 0), Neck = A(0.1, 0, 0) }, 0.3) },
		{ 0.32, squat({ RightShoulder = A(0.9, 0, -0.7), LeftShoulder = A(0.9, 0, 0.7), Waist = A(-0.6, 0, 0), Neck = A(0.4, 0, 0) }, 0.7, 0.3) },
		{ 0.64, squat({ RightShoulder = A(0.8, 0, -0.8), LeftShoulder = A(0.8, 0, 0.8), Waist = A(-0.5, 0, 0), Neck = A(0.4, 0, 0) }, 0.65, 0.3) })
	P.nepeta_pounce = clip({ 0.06, squat({ RightShoulder = A(0.2, 0, 0.5), LeftShoulder = A(0.2, 0, -0.5), Waist = A(-0.6, 0, 0), Neck = A(0.6, 0, 0) }, 1.0) },
		{ 0.24, { Root = A(-0.5, 0, 0), RightShoulder = A(2.5, 0, 0.5), LeftShoulder = A(2.5, 0, -0.5), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0), Neck = A(0.5, 0, 0), RightHip = A(0.6, 0, 0), LeftHip = A(0.3, 0, 0), RightKnee = A(-1.3, 0, 0), LeftKnee = A(-1.0, 0, 0) } },
		{ 0.44, squat({ RightShoulder = A(1.6, 0, 0.3), LeftShoulder = A(1.6, 0, -0.3), Waist = A(-0.5, 0, 0), Neck = A(0.4, 0, 0) }, 0.8, 0.2) },
		{ 0.54, squat({ RightShoulder = A(0.7, 0, -0.5), LeftShoulder = A(2.2, 0, -0.3), Waist = A(-0.6, 0.4, 0), Neck = A(0.4, 0, 0) }, 0.85, 0.2) }, -- dig dig dig
		{ 0.64, squat({ RightShoulder = A(2.2, 0, 0.3), LeftShoulder = A(0.7, 0, 0.5), Waist = A(-0.6, -0.4, 0), Neck = A(0.4, 0, 0) }, 0.85, 0.2) },
		{ 0.74, squat({ RightShoulder = A(0.7, 0, -0.5), LeftShoulder = A(2.2, 0, -0.3), Waist = A(-0.6, 0.4, 0), Neck = A(0.4, 0, 0) }, 0.85, 0.2) },
		{ 0.88, squat({ RightShoulder = A(0.9, 0, 0.2), LeftShoulder = A(0.9, 0, -0.2), Waist = A(-0.4, 0, 0), Neck = A(0.4, 0, 0) }, 0.7, 0.2) })
	P.nepeta_ult = clip({ 0.2, squat({ RightShoulder = A(0.4, 0, 0.6), LeftShoulder = A(0.4, 0, -0.6), Waist = A(-0.7, 0, 0), Neck = A(0.6, 0, 0) }, 1.0, 0) },
		spinKeys(0.25, 0.8, 3, 2.5, { RightShoulder = A(1.8, 0, 1.4), LeftShoulder = A(1.8, 0, -1.4), RightKnee = A(-1.1, 0, 0), LeftKnee = A(-1.1, 0, 0), RightHip = A(0.7, 0, 0), LeftHip = A(0.7, 0, 0) }),
		{ 0.9, squat({ RightShoulder = A(1.2, 0, 0.3), LeftShoulder = A(1.2, 0, -0.3), Waist = A(-0.6, 0, 0), Neck = A(0.4, 0, 0) }, 0.9, 0.2) })
	IDLE.nepeta = function(t) return squat({ Waist = A(-0.3, 0, 0), Neck = A(0.3, math.sin(t * 1.1) * 0.3, math.sin(t * 0.6) * 0.15), RightShoulder = A(0.7, 0, 0.1), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.7, 0, -0.1), LeftElbow = A(1.6, 0, 0) }, 0.35 + math.sin(t * 1.6) * 0.03) end
	IDLE.nepeta_ready = function(t)
		return squat({ Waist = A(-0.5, 0, 0), Neck = A(0.45, math.sin(t * 2) * 0.1, 0), RightShoulder = A(1.0, 0, 0.3), RightElbow = A(1.4, 0, 0), LeftShoulder = A(1.0, 0, -0.3), LeftElbow = A(1.4, 0, 0) }, 0.6 + math.sin(t * 6) * 0.03, 0.3)
	end

	local function nepetaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.dive then
			pose(char, "nepeta_pounce", 0.85)
			local from = feetOf(root)
			local side = flat(root).RightVector * 0.6
			paw(from + side, 1) paw(from - side, 1)
			catEyes(CFrame.lookAt(from + V(0, 6, 0), from + V(0, 6, 0) + d.dir) * CF(0, 0, 1) * A(0, math.pi, 0), 0.6, 0.35)
			snd(char, "lunge", 0.22, 1.5)
			task.delay(d.over, function()
				if not root.Parent then return end
				local at = feetOf(root)
				paw(at + side, 1.2) paw(at - side, 1.2)
				T.smoke(at, "9C8F78", 6, 2, 6, 0.4)
				claws(flat(root) * CF(0, 0.8, -2.6), 3.4, CATG, 0.3)
				snd(char, "slash", 0.28, 1.1)
				if mine(char) then api().shake(0.16, 0.12) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		local last = combo == 5
		pose(char, last and "nepeta_rake" or (combo % 2 == 1 and "nepeta1" or "nepeta2"), last and 0.42 or 0.27)
		snd(char, "slash", 0.14, 1.35 + combo * 0.07)
		task.delay(0.05, function()
			if not root.Parent then return end
			local o = flat(root) * CF(0, 1, -3)
			if last then claws(o * A(0, 0, 0.55), 3.4, CATG, 0.3) claws(o * A(0, 0, -0.55), 3.4, CATG, 0.3, 0.03)
			else claws(o * CF((combo % 2 == 1 and 0.3 or -0.3), combo > 2 and -0.4 or 0.2, 0) * A(0, 0, combo % 2 == 1 and 0.7 or -0.7), 2.4, OLIVE, 0.24) end
		end)
	end
	local nepetaAct = {
		behind = function(d, root) -- they never saw her
			glint(d.pos + V(0, 0.8, 0), 1.1, CATG, 0.2)
			snd(d.char, "tick", 0.12, 1.5)
		end,
		grind = function(d, root)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			for i = 1, d.n do
				task.delay(i * d.every, function()
					if not (r and r.Parent and root.Parent) then return end
					local cf = CFrame.lookAt(r.Position, V(root.Position.X, r.Position.Y + 0.01, root.Position.Z)) * CF(0, 0.3, -1.4)
					claws(cf * A(0, 0, i % 2 == 0 and 0.7 or -0.7), 2.8, i == d.n and CATG or OLIVE, 0.22)
					snd(d.char, "slash", 0.14, 1.4 + i * 0.1)
				end)
			end
		end,
	}

	local nepetaCast = {
		["Pounce"] = function(char, root)
			pose(char, "nepeta3", 0.5)
			local from = feetOf(root)
			paw(from + flat(root).RightVector * 0.6, 1) paw(from - flat(root).RightVector * 0.6, 1)
			task.delay(0.25, function()
				if not root.Parent then return end
				local to = feetOf(root)
				local mid = (from + to) / 2 + V(0, 5, 0)
				local prev = from
				for i = 1, 8 do -- the arc of the leap
					local k = i / 8
					local p = from:Lerp(mid, k):Lerp(mid:Lerp(to, k), k) + V(0, 1, 0)
					stroke(prev, p, CATG, 0.3, 0.4, 0.2, i * 0.01)
					prev = p
				end
				claws(flat(root) * CF(0, 1, -2), 3, OLIVE, 0.35)
				paw(to + flat(root).RightVector * 0.6, 1.2) paw(to - flat(root).RightVector * 0.6, 1.2)
				snd(char, "slash", 0.25, 1.2)
			end)
			snd(char, "lunge", 0.2, 1.4)
		end,
		["On the Hunt"] = function(char, root)
			pose(char, "nepeta_ult", 0.5)
			catEyes(flat(root) * CF(0, 3.5, -1.5), 0.8, 0.7)
			for i = 1, 6 do task.delay(i * 0.1, paw, feetOf(root) + flat(root).LookVector * (i * 1.5) + flat(root).RightVector * (i % 2 == 0 and 0.6 or -0.6), 0.9) end
			if mine(char) then T.grade(root.Position, 10, { Saturation = -0.3, Contrast = 0.2, TintColor = Color3.fromRGB(220, 255, 200) }, 0.1, 0.6, 0.3) end
			snd(char, "ping", 0.2, 1.5)
		end,
	}

	local function nepetaUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "nepeta_ult", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 80, { Saturation = -0.4, Contrast = 0.3, Brightness = -0.1, TintColor = Color3.fromRGB(215, 255, 195) }, 0.3, 1.6, 0.4)
		-- in the dark: the eyes open first, then the frenzy
		catEyes(o * CF(0, 4, -4), 1.8, 0.8)
		snd(char, "bass", 0.3, 1.3)
		for i = 1, 7 do
			task.delay(0.6 + i * 0.13, function()
				if not root.Parent then return end
				local a = i / 7 * TAU
				local cf = CFrame.lookAt(feet + V(math.cos(a) * 6, 2.5 + (i % 3), math.sin(a) * 6), feet + V(0, 2.5, 0)) * A(0, 0, (math.random() - 0.5) * 2)
				claws(cf, 4.5, i % 2 == 0 and CATG or OLIVE, 0.45)
				snd(char, "slash", 0.2, 1.1 + i * 0.05)
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			for i = 1, 8 do local a = i / 8 * TAU paw(feet + V(math.cos(a) * 9, 0.05, math.sin(a) * 9), 1.5) end
			ring(feet, 1, 14, CATG, 0.6, 0.35)
			glint(root.Position + V(0, 3, 0), 3, PINKH, 0.5) -- the Heart in it
			api().flash(root.Position + V(0, 1, 0), CATG, 9)
			snd(char, "thunder", 0.25, 1.6)
			if mine(char) then api().shake(0.35, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 4, -6.5), V(0, 4, -7), V(-7, 3, -4), V(-9, 10, 6), V(0, 12, 12) },
			{ V(0, 4, -4), V(0, 4, -4), V(0, 2, 0), V(0, 1, 0), V(0, 0, 0) }, 60)
	end
	add("nepeta", { swing = nepetaSwing, act = nepetaAct, cast = nepetaCast, ult = nepetaUlt, page = { line = "[S] NEPETA: :33 < POUNCE.", hit = 1.6 } })

	------------------------------------------------------------------ KANAYA, Sylph of Space
	local JADE, MINT, SPARK, GLOW, LIP = "008141", "6BFFA8", "FFA43A", "FFFFFF", "C2185B"

	local function saw(cf, r, a0, a1, dur) -- an arc with sawteeth along its edge, throwing sparks
		arc(cf, r, a0, a1, JADE, 0.4, 0.1):fade(dur)
		local n = math.floor(math.abs(a1 - a0) * r / 0.6)
		for i = 0, n do
			local th = a0 + (a1 - a0) * i / n
			local p = cf * V(math.cos(th) * (r + 0.25), 0, math.sin(th) * (r + 0.25))
			local tooth = bit(V(0.12, 0.12, 0.4), CFrame.lookAt(p, cf.Position) * A(0, 0, math.pi / 4), hex(MINT), 0.1)
			fadeOut(tooth, dur)
		end
	end
	local function sparks(at, n, dir)
		for i = 1, n do
			local s = bit(V(0.08, 0.08, 0.45), CF(at), hex(i % 3 == 0 and "FFFFFF" or SPARK), 0)
			local to = at + ((dir or V(0, 1, 0)) + V(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5)).Unit * (2 + math.random() * 3)
			s.CFrame = CFrame.lookAt(at, to)
			fadeOut(s, 0.3 + math.random() * 0.2, { CFrame = CFrame.lookAt(to, to + (to - at)) - V(0, 0.8, 0) })
		end
	end
	local function stitches(at, r, n, color, dur) -- a ring sewn in dashes, each pulled through in turn
		for i = 1, n do
			local a0 = i / n * TAU
			local p0 = at + V(math.cos(a0) * r, 0, math.sin(a0) * r)
			local p1 = at + V(math.cos(a0 + TAU / n * 0.55) * r, 0, math.sin(a0 + TAU / n * 0.55) * r)
			stroke(p0, p1, color, 0.18, dur, 0, i * 0.03)
		end
	end

	P.kanaya1 = clip({ 0.14, { RightShoulder = A(1.0, 0, 1.2), RightElbow = A(0.4, 0, 0), LeftShoulder = A(0.6, 0, 0.9), Waist = A(0, -0.6, 0), Neck = A(0, 0.2, 0) } },
		{ 0.36, { RightShoulder = A(1.2, 0, -1.0), LeftShoulder = A(1.0, 0, -1.2), Waist = A(-0.05, 0.6, 0), Neck = A(0, -0.2, 0) } },
		{ 0.68, { RightShoulder = A(1.1, 0, -1.05), LeftShoulder = A(0.9, 0, -1.2), Waist = A(0, 0.6, 0) } })
	P.kanaya2 = clip({ 0.14, { RightShoulder = A(1.2, 0, -1.0), LeftShoulder = A(1.0, 0, -1.2), Waist = A(0, 0.6, 0) } },
		{ 0.36, { RightShoulder = A(1.0, 0, 1.2), LeftShoulder = A(0.7, 0, 0.9), Waist = A(-0.05, -0.6, 0) } },
		{ 0.68, { RightShoulder = A(0.9, 0, 1.25), LeftShoulder = A(0.6, 0, 0.9), Waist = A(0, -0.6, 0) } })
	P.kanaya_heavy = clip({ 0.3, { RightShoulder = A(2.8, 0, 0.3), LeftShoulder = A(2.8, 0, -0.1), Waist = A(0.25, 0.2, 0), Neck = A(0.1, 0, 0) } },
		{ 0.46, { RightShoulder = A(0.9, 0, 0.2), LeftShoulder = A(0.9, 0, -0.1), Waist = A(-0.4, 0, 0), Neck = A(0.1, 0, 0) } },
		{ 0.8, { RightShoulder = A(0.8, 0, 0.2), LeftShoulder = A(0.8, 0, -0.1), Waist = A(-0.35, 0, 0) } })
	P.kanaya_saw = clip({ 0.12, squat({ RightShoulder = A(1.0, 0, 0.5), RightElbow = A(1.3, 0, 0), LeftShoulder = A(1.0, 0, 0.2), LeftElbow = A(1.1, 0, 0), Waist = A(0.15, -0.5, 0) }, 0.25, 0.4) },
		{ 0.22, squat({ RightShoulder = A(0.8, 0, -0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.95, 0, 0.6), LeftElbow = A(0.3, 0, 0), Waist = A(-0.3, 0.1, 0), Neck = A(0.15, 0, 0) }, 0.45, 0.8) },
		{ 0.4, squat({ RightShoulder = A(0.7, 0, -0.15), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.85, 0, 0.6), LeftElbow = A(0.4, 0, 0), Waist = A(-0.35, 0.15, 0) }, 0.5, 0.8) },
		{ 0.55, squat({ RightShoulder = A(0.85, 0, -0.05), RightElbow = A(0.1, 0, 0), LeftShoulder = A(1.0, 0, 0.6), LeftElbow = A(0.3, 0, 0), Waist = A(-0.28, 0.05, 0) }, 0.45, 0.8) },
		{ 0.74, squat({ RightShoulder = A(0.7, 0, -0.15), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.85, 0, 0.6), LeftElbow = A(0.4, 0, 0), Waist = A(-0.38, 0.15, 0) }, 0.5, 0.8) },
		{ 0.86, { RightShoulder = A(2.7, 0, 0.4), LeftShoulder = A(2.4, 0, 0.1), Waist = A(0.25, -0.3, 0), Neck = A(0.1, 0, 0) } }) -- up and out
	P.kanaya_ult = clip({ 0.3, { RightShoulder = A(0.3, 0, -0.4), LeftShoulder = A(0.3, 0, 0.4), RightElbow = A(1.6, 0, 0), LeftElbow = A(1.6, 0, 0), Neck = A(-0.2, 0, 0) } },
		{ 0.6, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(1.1, 0, 1.0), LeftShoulder = A(1.1, 0, -1.0), Neck = A(-0.35, 0, 0), Waist = A(0.15, 0, 0) } },
		{ 0.9, { Root = CFrame.new(0, 0.4, 0), RightShoulder = A(1.0, 0, 1.0), LeftShoulder = A(1.0, 0, -1.0), Neck = A(-0.3, 0, 0) } })
	IDLE.kanaya = function(t) return { RightShoulder = A(0.25, 0, -0.2), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.1, 0, 0.1), Neck = A(-0.1, math.sin(t * 0.5) * 0.08, 0), Waist = A(0, 0, math.sin(t * 0.7) * 0.02) } end
	IDLE.kanaya_ready = function(t)
		return { RightShoulder = A(1.0, 0, 0.6), RightElbow = A(0.5, 0, 0), LeftShoulder = A(0.8, 0, 0.3), LeftElbow = A(0.9, 0, 0), Waist = A(0, -0.4, 0), Neck = A(-0.05, 0.3, 0), Root = CFrame.new(0, math.sin(t * 1.5) * 0.04, 0) }
	end

	local function kanayaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then -- in, and it stays in
			pose(char, "kanaya_saw", 1.02)
			snd(char, "lunge", 0.25, 0.8, 0.12)
			task.delay(0.24, function()
				if not root.Parent then return end
				local o = flat(root) * CF(0, 0.8, 0)
				stroke((o * CF(0, 0, -1)).Position, (o * CF(0, 0, -7)).Position, JADE, 0.5, 0.3, 0.1)
				snd(char, "kerplunk", 0.2, 0.7)
			end)
			task.delay(0.86, function()
				if not root.Parent then return end
				saw(flat(root) * CF(0, 0.7, 0) * A(0, math.pi / 2, math.pi / 2), 5, -math.pi * 0.75, -math.pi * 0.05, 0.3)
				snd(char, "slash", 0.3, 0.7)
				if mine(char) then api().shake(0.2, 0.14) api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "kanaya_heavy" or combo == 2 and "kanaya2" or "kanaya1", combo == 3 and 0.5 or 0.46)
		snd(char, "swoosh", 0.18, 0.8 + combo * 0.05)
		task.delay(combo == 3 and 0.18 or 0.13, function()
			if not root.Parent then return end
			local o = flat(root) * CF(0, 0.7, 0)
			if combo == 3 then saw(o * A(0, math.pi / 2, math.pi / 2), 5, -0.3, -math.pi + 0.3, 0.3)
			else saw(o * A(0, 0, combo == 1 and 0.15 or -0.15), 5, combo == 1 and -0.1 or -math.pi + 0.1, combo == 1 and -math.pi + 0.1 or -0.1, 0.28) end
		end)
	end
	local kanayaAct = {
		grind = function(d, root) -- sparks off whoever it is in, for as long as it is in them
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			for i = 0, d.n do
				task.delay(i * d.every, function()
					if not (r and r.Parent and root.Parent) then return end
					local out = (root.Position - r.Position) * V(1, 0, 1)
					out = out.Magnitude > 0.1 and out.Unit or V(0, 0, 1)
					sparks(r.Position + out * 1.4 + V(0, 0.4, 0), 5, out + V(0, 0.8, 0))
					snd(d.char, "tick", 0.12, 0.55 + (i % 2) * 0.1)
					if mine(d.char) then api().shake(0.05, 0.06) end
				end)
			end
		end,
	}

	local kanayaCast = {
		["Chainsaw Lipstick"] = function(char, root)
			pose(char, "kanaya_heavy", 0.45)
			local from = root.Position
			task.delay(0.2, function()
				if not root.Parent then return end
				local to = root.Position
				stroke(from, to, JADE, 0.5, 0.35, 0.1)
				for i = 1, 6 do sparks(from:Lerp(to, i / 6), 4, (to - from).Unit) end
				for i = 1, 8 do -- the cut edge, all teeth
					local p = from:Lerp(to, i / 8)
					fadeOut(bit(V(0.15, 0.15, 0.5), CFrame.lookAt(p, to) * A(0, 0, math.pi / 4) * CF(0, 0.4, 0), hex(MINT), 0.1), 0.4)
				end
				snd(char, "slash", 0.3, 0.7)
			end)
			snd(char, "lunge", 0.25, 1.1)
		end,
		["Sylph's Mending"] = function(char, root)
			pose(char, "cast_raise", 0.6)
			local feet = feetOf(root)
			stitches(feet, 4, 14, MINT, 0.9)
			stitches(feet + V(0, 0.1, 0), 7, 22, JADE, 1.0)
			for i = 1, 10 do -- the thread pulled up through the air
				local a = i / 10 * TAU
				stroke(feet + V(math.cos(a) * 4, 0, math.sin(a) * 4), root.Position + V(0, 2, 0), MINT, 0.06, 0.6, 0.3, 0.2 + i * 0.02)
			end
			snd(char, "ping", 0.22, 1.2)
		end,
	}

	local function kanayaUlt(d, root)
		local char, DUR, o = d.char, 2.3, flat(root)
		pose(char, "kanaya_ult", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 80, { Brightness = -0.15, Saturation = -0.5, Contrast = 0.25 }, 0.3, 1.0, 0.6) -- dark first, so the glow has something to light
		snd(char, "bass", 0.3, 0.9)
		stitches(feet, 3, 12, MINT, 1.4)
		task.delay(1.2, function()
			if not root.Parent then return end
			-- she starts to glow: a white body, and the light falling off her across the ground
			for i = 0, 3 do task.delay(i * 0.12, function() if root.Parent then ghost(char, GLOW, 0.9, 0.1 + i * 0.15) end end) end
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Parent = Color3.new(1, 1, 1), 26, 5, root
			task.delay(1.2, function() T.tw(l, 0.5, { Brightness = 0 }) game:GetService("Debris"):AddItem(l, 0.6) end)
			ring(feet, 1, 18, GLOW, 0.6, 0.5, 0.2)
			for i = 1, 16 do local a = i / 16 * TAU glint(root.Position + V(math.cos(a) * 3, math.random() * 4 - 1, math.sin(a) * 3), 1.2, i % 4 == 0 and MINT or GLOW, 0.6, i * 0.02) end
			api().flash(root.Position + V(0, 1, 0), GLOW, 9)
			snd(char, "ping", 0.35, 0.8)
			snd(char, "glass", 0.2, 1.5, 0.05)
			if mine(char) then api().shake(0.2, 0.2) end
		end)
		filmUlt(root, DUR, o, { V(-1, 1.5, -5), V(-2.5, 2, -5.5), V(-3, 2.2, -6), V(-6, 4, -8), V(0, 5, -10) },
			{ V(0, 1.8, 0), V(0, 1.8, 0), V(0, 1.8, 0), V(0, 1.5, 0), V(0, 1, 0) }, 55)
	end
	for _, name in { "aradia1", "aradia2", "aradia3", "aradia_heavy", "tavros1", "tavros2", "tavros_dive", "sollux_eyes1", "sollux_eyes2", "sollux_lift",
		"nepeta1", "nepeta2", "nepeta_rake", "nepeta_pounce", "karkat1", "karkat_back", "karkat_chop", "karkat_thresh", "kanaya1", "kanaya2", "kanaya_heavy", "kanaya_saw" } do Poses.solo[P[name]] = true end
	add("kanaya", { swing = kanayaSwing, act = kanayaAct, cast = kanayaCast, ult = kanayaUlt, page = { line = "[S] KANAYA: DRINK THE RAINBOW.", hit = 1.2 } })
end
