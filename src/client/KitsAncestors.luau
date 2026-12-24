--[[ The dancestors' own combat presentation, part one (loaded by client/Kits). Presentation only. Each of them shares
  a weapon with a descendant, so none of them shares the descendant's look:

  Mituna  - Heir of Doom. Broken psionics: everything glitches. Slices of colour that flicker on and off, sparks
            that jump in short zigzags, a skateboard that scrapes. Overload lettered in his quirk.
  Damara  - Witch of Time. Knitting needles and red yarn: thread that winds and unwinds, needles in pairs, and a slow
            burn of embers and cigarette smoke. (Aradia's Time is machinery; Damara's is thread.)
  Rufioh  - Rogue of Breath. Fairy wings: translucent wing shapes that flare, glitter, and the little Fiduspawn that
            pop out bouncing. (Tavros jousts with leaves; Rufioh flutters.)
  Kankri  - Seer of Blood. He talks: speech balloons, lines of text, warning signs, and the lecture that never ends.
  Meulin  - Mage of Heart. Shipping: hearts on the end of every swipe, red string tied between people, ALL CAPS.
            (Nepeta's marks are claw scratches and pawprints; Meulin's are hearts and strings.)
  Porrim  - Maid of Space. Tattoo linework drawn in ink, a dotted "cut here" line for the chainsaw, a prism of colours
            when she drinks the rainbow, and a sphere of room around her. ]]

local Poses = require(script.Parent.Poses)

return function(T, add)
	local V, CF, A, TAU, hex = T.V, T.CF, T.A, T.TAU, T.hex
	local arc, hoop, stroke, bit, fadeOut, ghost, every = T.arc, T.hoop, T.stroke, T.bit, T.fadeOut, T.ghost, T.every
	local snd, pose, flat, mine, rootOf, FEET, UPRIGHT = T.snd, T.pose, T.flat, T.mine, T.rootOf, T.FEET, T.UPRIGHT
	local P, IDLE, clip, squat, spinKeys = Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys
	local H = require(script.Parent.KitsHelp)(T)
	local api, feetOf, glint, ring, letter, filmUlt, ink, ball = H.api, H.feetOf, H.glint, H.ring, H.letter, H.filmUlt, H.ink, H.ball

	------------------------------------------------------------------ MITUNA, Heir of Doom
	local MUST, PRED, PBLUE, STATIC = "A1A100", "FF2A2A", "3B7BFF", "E8E8E8"

	local function glitch(at, n, spread, life) -- slices of colour that blink on and off in the wrong places
		for i = 1, n do
			local c = i % 3 == 0 and PRED or (i % 3 == 1 and PBLUE or (math.random() < 0.5 and MUST or STATIC))
			local b = bit(V(0.3 + math.random() * 1.6, 0.12 + math.random() * 0.3, 0.06), CF(at + V((math.random() - 0.5) * spread, (math.random() - 0.5) * spread * 0.6, (math.random() - 0.5) * spread)) * A(0, math.random() * 6, 0), hex(c), 0)
			local base = b.CFrame
			every(life, function(t)
				b.Transparency = math.random() < 0.35 and 1 or 0
				if math.random() < 0.2 then b.CFrame = base + V((math.random() - 0.5) * 0.8, 0, (math.random() - 0.5) * 0.8) end
			end, function() b:Destroy() end)
		end
	end
	local function zap(a, b, color, w, dur, delay) -- a short jagged spark
		local prev = a
		for k = 1, 4 do
			local p = a:Lerp(b, k / 4) + (k < 4 and V((math.random() - 0.5), (math.random() - 0.5), (math.random() - 0.5)) * (a - b).Magnitude * 0.15 or V())
			stroke(prev, p, color, w, dur, 0, (delay or 0) + k * 0.01)
			prev = p
		end
	end
	local function board(cf, life, spin) -- the skateboard: a deck and four wheels, spinning in the air
		local deck = bit(V(0.9, 0.12, 2.6), cf, hex("3A3A3A"), 0, "SmoothPlastic")
		local tape = bit(V(0.92, 0.02, 2.62), cf * CF(0, 0.07, 0), hex(MUST), 0, "SmoothPlastic")
		every(life, function(t) local c = cf * A(0, 0, (spin or 0) * t) deck.CFrame, tape.CFrame = c, c * CF(0, 0.07, 0) end, function() fadeOut(deck, 0.15) fadeOut(tape, 0.15) end)
	end

	P.mituna1 = clip({ 0.12, { RightShoulder = A(1.0, 0, 1.4), RightElbow = A(0.6, 0, 0), Waist = A(0.1, -0.7, 0.1), Neck = A(0.2, 0, -0.3) } },
		{ 0.3, { RightShoulder = A(1.2, 0, -1.2), RightElbow = A(0, 0, 0), Waist = A(-0.1, 0.6, -0.1), Neck = A(0.2, 0, 0.3) } },
		{ 0.4, { RightShoulder = A(1.0, 0, -1.0), Waist = A(0.05, 0.5, 0.15), Neck = A(-0.1, 0, 0.4) } }, -- a twitch
		{ 0.66, { RightShoulder = A(1.1, 0, -1.2), Waist = A(-0.1, 0.6, -0.1) } })
	P.mituna3 = clip({ 0.15, squat({ RightShoulder = A(0.3, 0, 1.0), LeftShoulder = A(0.3, 0, -1.0), Waist = A(-0.3, 0, 0) }, 0.6) },
		spinKeys(0.2, 0.6, 1, 2.2, { RightShoulder = A(0.4, 0, 1.4), LeftShoulder = A(0.4, 0, -1.4), RightKnee = A(-1.2, 0, 0), LeftKnee = A(-1.2, 0, 0), RightHip = A(0.8, 0, 0), LeftHip = A(0.8, 0, 0) }),
		{ 0.75, squat({ RightShoulder = A(0.5, 0, 1.1), LeftShoulder = A(0.5, 0, -1.1), Waist = A(-0.25, 0, 0) }, 0.5) })
	P.mituna_ult = clip({ 0.2, { RightShoulder = A(2.8, 0, 0.4), LeftShoulder = A(2.8, 0, -0.4), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Neck = A(-0.3, 0, 0) } },
		{ 0.3, { RightShoulder = A(2.6, 0, 0.6), LeftShoulder = A(2.9, 0, -0.2), RightElbow = A(1.4, 0, 0), LeftElbow = A(1.0, 0, 0), Neck = A(-0.2, 0, 0.4), Waist = A(0, 0, 0.15) } },
		{ 0.4, { RightShoulder = A(2.9, 0, 0.2), LeftShoulder = A(2.6, 0, -0.6), RightElbow = A(1.0, 0, 0), LeftElbow = A(1.4, 0, 0), Neck = A(-0.2, 0, -0.4), Waist = A(0, 0, -0.15) } },
		{ 0.62, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(2.8, 0, 0.4), LeftShoulder = A(2.8, 0, -0.4), Neck = A(-0.6, 0, 0), Waist = A(0.3, 0, 0) } },
		{ 0.7, squat({ RightShoulder = A(0.4, 0, 1.4), LeftShoulder = A(0.4, 0, -1.4), Waist = A(-0.4, 0, 0), Neck = A(0.4, 0, 0) }, 0.6) },
		{ 0.95, squat({ RightShoulder = A(0.4, 0, 1.3), LeftShoulder = A(0.4, 0, -1.3), Waist = A(-0.3, 0, 0) }, 0.5) })
	IDLE.mituna = function(t) local j = (math.floor(t * 3) % 7 == 0) and 0.25 or 0 return { Neck = A(0.1, j, math.sin(t * 7) * 0.04 + j * 0.5), Waist = A(-0.05, 0, math.sin(t * 0.8) * 0.04), RightShoulder = A(0.1, 0, 0.2 + j), LeftShoulder = A(0.1, 0, -0.2) } end
	IDLE.mituna_ready = function(t) local j = (math.floor(t * 4) % 5 == 0) and 0.2 or 0 return squat({ RightShoulder = A(0.7, 0, 0.6), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.7, 0, -0.6), LeftElbow = A(1.2, 0, 0), Neck = A(0, j, j), Waist = A(0, -0.2 + j, 0) }, 0.3) end

	P.mituna_swat = clip({ 0.12, squat({ RightShoulder = A(1.1, 0, 1.4), RightElbow = A(0.5, 0, 0), LeftShoulder = A(1.0, 0, 0.7), LeftElbow = A(0.4, 0, 0), Waist = A(0.1, -0.9, 0.1), Neck = A(0.1, 0.5, -0.3) }, 0.3, -0.3) },
		{ 0.34, squat({ RightShoulder = A(1.3, 0, -0.9), RightElbow = A(0.1, 0, 0), LeftShoulder = A(1.1, 0, -1.2), Waist = A(-0.2, 0.9, -0.1), Neck = A(0.2, -0.5, 0.35) }, 0.4, 0.4) },
		{ 0.7, squat({ RightShoulder = A(1.1, 0, -1.0), LeftShoulder = A(1.0, 0, -1.2), Waist = A(-0.1, 0.9, 0.15), Neck = A(0, -0.4, 0.4) }, 0.35, 0.4) })
	P.mituna_back = clip({ 0.12, squat({ RightShoulder = A(1.2, 0, -0.9), LeftShoulder = A(1.1, 0, -1.2), Waist = A(0.1, 0.9, -0.1), Neck = A(0.1, -0.5, 0.3) }, 0.3, 0.3) },
		{ 0.34, squat({ RightShoulder = A(1.3, 0, 1.2), LeftShoulder = A(1.2, 0, 0.8), Waist = A(-0.2, -0.9, 0.1), Neck = A(0.2, 0.5, -0.35) }, 0.4, -0.4) },
		{ 0.7, squat({ RightShoulder = A(1.1, 0, 1.25), LeftShoulder = A(1.0, 0, 0.8), Waist = A(-0.1, -0.9, -0.15), Neck = A(0, 0.4, -0.4) }, 0.35, -0.4) })
	P.mituna_slam = clip({ 0.2, { Root = CFrame.new(0, 0.7, 0), RightShoulder = A(3.0, 0, 0.2), LeftShoulder = A(3.0, 0, -0.2), Waist = A(0.35, 0, 0), Neck = A(0.1, 0, 0.2), RightKnee = A(-0.8, 0, 0) } },
		{ 0.38, squat({ RightShoulder = A(1.0, 0, -0.1), LeftShoulder = A(1.0, 0, 0.1), Waist = A(-0.65, 0, 0), Neck = A(0.4, 0, -0.2) }, 0.7, 0.3) },
		{ 0.75, squat({ RightShoulder = A(0.8, 0, -0.1), LeftShoulder = A(0.8, 0, 0.1), Waist = A(-0.55, 0, 0.1), Neck = A(0.3, 0, 0.3) }, 0.6, 0.3) })
	P.mituna_wreck = clip({ 0.1, squat({ RightShoulder = A(0.5, 0, 1.3), LeftShoulder = A(0.6, 0, -1.3), Waist = A(-0.15, 0.9, 0), Neck = A(0.1, -0.8, 0) }, 0.7, 0.5) }, -- riding: arms out, sideways on
		{ 0.34, squat({ Root = A(0, 0, 0.12), RightShoulder = A(0.9, 0, 1.5), LeftShoulder = A(0.3, 0, -1.5), Waist = A(-0.1, 0.9, 0.15), Neck = A(0.1, -0.8, 0.2) }, 0.75, 0.5) },
		{ 0.46, { Root = CFrame.new(0, -2.1, -0.8) * A(-1.5, 0, 0), RightShoulder = A(2.7, 0, 0.7), LeftShoulder = A(2.5, 0, -0.9), Neck = A(0.2, 0, 0.3), RightKnee = A(-1.3, 0, 0), LeftKnee = A(-0.5, 0, 0) } }, -- and off it
		{ 0.8, { Root = CFrame.new(0, -2.2, -0.8) * A(-1.55, 0, 0), RightShoulder = A(2.6, 0, 0.8), LeftShoulder = A(2.5, 0, -1.0), Neck = A(0.1, 0, 0.35), RightKnee = A(-0.2, 0, 0), LeftKnee = A(-0.1, 0, 0) } })
	for _, name in { "mituna_swat", "mituna_back", "mituna_slam", "mituna_wreck" } do Poses.solo[P[name]] = true end

	local function deck(dur, at) -- his board, wherever at(t) says it is: an ink line, the deck, a stripe of tape and two axles
		local list = { { bit(V(1.12, 0.16, 3.0), CF(), hex("0A0A0A"), 0, "SmoothPlastic"), CF(0, -0.03, 0) }, { bit(V(1, 0.2, 2.86), CF(), hex(MUST), 0, "SmoothPlastic"), CF() },
			{ bit(V(1.02, 0.03, 2.4), CF(), hex("2A2A2A"), 0, "SmoothPlastic"), CF(0, 0.11, 0) } }
		for z = -1, 1, 2 do table.insert(list, { bit(V(1.0, 0.26, 0.26), CF(), hex("F2F2F2"), 0, "SmoothPlastic"), CF(0, -0.24, z * 0.95) }) end
		every(dur, function(t) local cf = at(t) for _, p in list do p[1].CFrame = cf * p[2] end end, function() for _, p in list do fadeOut(p[1], 0.12) end end)
	end

	local function mitunaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "mituna_wreck", d.wait)
			local from = feetOf(root)
			deck(d.over + 0.02, function() return flat(root) * CF(0, FEET + 0.25, 0) * A(0, math.sin(os.clock() * 30) * 0.08, 0) end)
			snd(char, "kerplunk", 0.2, 1.5)
			for i = 1, 6 do task.delay(d.over * i / 7, function() if root.Parent then local p = feetOf(root) zap(p, p + V((math.random() - 0.5) * 1.5, 0.9, (math.random() - 0.5) * 1.5), "FFD27A", 0.1, 0.2) end end) end
			task.delay(d.over, function()
				if not root.Parent then return end
				local at, o = feetOf(root) + d.dir * 1.2, flat(root)
				ink(from + V(0, 0.05, 0.35), at + V(0, 0.05, 0.35), "1C1C1C", 0.16, 0.8)
				ink(from + V(0, 0.05, -0.35), at + V(0, 0.05, -0.35), "1C1C1C", 0.16, 0.8)
				deck(0.55, function(t) return o * CF(1.2 + t * 5, 1 + t * 9 - t * t * 22, -1 - t * 7) * A(t * 16, t * 7, t * 9) end) -- the board carries on without him
				glitch(at + V(0, 1.5, 0), 16, 7, 0.45)
				for i = 1, 7 do local a = i / 7 * TAU zap(at + V(0, 0.4, 0), at + V(math.cos(a) * 6.3, 0.3, math.sin(a) * 6.3), i % 2 == 0 and PRED or PBLUE, 0.2, 0.35) end
				ring(at, 1, 6.5, MUST, 0.4, 0.3)
				T.smoke(at, "B8AE9A", 7, 2.4, 7, 0.6)
				letter(at + V(0, 5, 0), "0W", MUST, 3.4, 0.5, -12)
				snd(char, "collide", 0.35, 0.9)
				snd(char, "lightning", 0.25, 1.7)
				if mine(char) then api().shake(0.3, 0.2) api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "mituna_slam" or combo == 2 and "mituna_back" or "mituna_swat", combo == 3 and 0.48 or 0.4)
		snd(char, "swoosh", 0.18, 0.9 + math.random() * 0.3)
		local s = combo == 2 and -1 or 1
		deck(combo == 3 and 0.3 or 0.26, function(t)
			local o = flat(root)
			if combo == 3 then return o * CF(0, 1.2, -0.4) * A(1.7 - math.min(t / 0.17, 1) * 2.1, 0, 0) * CF(0, 0, -2.6) end -- over his head, and down
			return o * CF(0, 0.7, 0) * A(0, s * (-1.5 + math.min(t / 0.2, 1) * 3), 0) * CF(0, 0, -3) * A(0, 0, s * 1.3)
		end)
		task.delay(combo == 3 and 0.14 or 0.08, function()
			if not root.Parent then return end
			local o = flat(root)
			if combo == 3 then
				ring((o * CF(0, FEET + 0.2, -4)).Position, 0.5, 4, MUST, 0.35, 0.25)
				glitch((o * CF(0, 0.5, -4)).Position, 8, 3.5, 0.3)
				snd(char, "kerplunk", 0.25, 0.9)
				return
			end
			for i = 0, 4 do -- the arc it draws doesn't hold together
				local a0 = s > 0 and (-0.2 - i * 0.55) or (-math.pi + 0.2 + i * 0.55)
				arc(o * CF(0, 0.7 + (math.random() - 0.5) * 0.4, 0), 5 + (math.random() - 0.5) * 0.7, a0, a0 - s * 0.45, i % 2 == 0 and MUST or STATIC, 0.4, 0.1):fade(0.2, i * 0.015)
			end
			glitch((o * CF(0, 1, -4)).Position, 4, 2.5, 0.25)
		end)
	end
	local mitunaAct = {
		spark = function(d) -- out of one of them and into another, in whichever eye's colour
			local a, b = d.from + V(0, 0.5, 0), (d.pos - d.from).Magnitude < 1 and d.pos + V(1.2, 2.4, 0) or d.pos + V(0, 0.5, 0)
			zap(a, b, d.n % 2 == 1 and PRED or PBLUE, 0.26, 0.28)
			zap(a, b, STATIC, 0.1, 0.2)
			glitch(d.pos + V(0, 0.5, 0), 3, 1.8, 0.2)
			snd(d.char, "lightning", 0.1, 2.2)
		end,
	}

	local mitunaCast = {
		["Kickflip"] = function(char, root)
			pose(char, "mituna3", 0.5)
			local from = feetOf(root)
			board(flat(root) * CF(0, -2.6, 0) * A(0, 0, 0), 0.45, 14)
			task.delay(0.3, function()
				if not root.Parent then return end
				local to = feetOf(root)
				ink(from + V(0, 0.05, 0.3), to + V(0, 0.05, 0.3), "1C1C1C", 0.15, 1)
				ink(from + V(0, 0.05, -0.3), to + V(0, 0.05, -0.3), "1C1C1C", 0.15, 1)
				for i = 1, 6 do zap(from:Lerp(to, i / 6), from:Lerp(to, i / 6) + V(0, 0.6, 0), "FFD27A", 0.08, 0.2, i * 0.02) end -- the grind sparks
				glitch(to + V(0, 1, 0), 6, 2, 0.3)
				snd(char, "kerplunk", 0.2, 1.3)
			end)
		end,
		["Short Circuit"] = function(char, root)
			pose(char, "mituna_ult", 0.6)
			local o = flat(root)
			local prev = root.Position + V(0, 1.5, 0)
			for i = 1, 5 do -- it jumps, and every jump comes out a bit wrong
				local p = (o * CF((math.random() - 0.5) * 8, (math.random() - 0.5) * 2, -3 - i * 3)).Position
				zap(prev, p, i % 2 == 0 and PRED or PBLUE, 0.25, 0.35, i * 0.06)
				task.delay(i * 0.06, glitch, p, 3, 1.2, 0.25)
				prev = p
			end
			snd(char, "lightning", 0.25, 1.4)
		end,
	}

	local function mitunaUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "mituna_ult", DUR)
		T.grade(root.Position, 80, { Saturation = -0.3, Contrast = 0.35, TintColor = Color3.fromRGB(255, 250, 215) }, 0.3, 1.6, 0.3)
		snd(char, "bass", 0.35, 1.1)
		local feet = feetOf(root)
		for i = 0, 7 do -- the overload builds: more glitch every beat, psionics misfiring in both colours
			task.delay(0.15 + i * 0.16, function()
				if not root.Parent then return end
				glitch(root.Position + V(0, 1.5, 0), 6 + i * 2, 3 + i * 0.8, 0.35)
				local a = math.random() * TAU
				zap(root.Position + V(0, 2, 0), root.Position + V(math.cos(a) * 6, math.random() * 4, math.sin(a) * 6), i % 2 == 0 and PRED or PBLUE, 0.3, 0.25)
				snd(char, "tick", 0.15, 0.6 + i * 0.15)
			end)
		end
		task.delay(1.6, function() -- burnout: a burst of static and both colours at once
			if not root.Parent then return end
			glitch(root.Position + V(0, 1, 0), 40, 16, 0.7)
			for i = 1, 12 do local a = i / 12 * TAU zap(root.Position + V(0, 1, 0), root.Position + V(math.cos(a) * 12, (math.random() - 0.3) * 4, math.sin(a) * 12), i % 2 == 0 and PRED or PBLUE, 0.4, 0.45) end
			ring(feet, 1, 18, MUST, 0.7, 0.4)
			letter(root.Position + V(0, 6, 0), "0V3RL04D", MUST, 12, 0.9, -7)
			api().flash(root.Position + V(0, 1, 0), STATIC, 10)
			snd(char, "lightning", 0.45, 0.8)
			snd(char, "thunder", 0.3, 1.5, 0.05)
			if mine(char) then api().shake(0.6, 0.4) end
		end)
		filmUlt(root, DUR, o, { V(0, 2.4, -4.5), V(0.6, 2.2, -4), V(-4, 3, -6), V(-10, 7, -9), V(-12, 9, -10) },
			{ V(0, 2, 0), V(0, 2.2, 0), V(0, 2, 0), V(0, 1, 0), V(0, 0, 0) }, 60)
	end
	add("mituna", { swing = mitunaSwing, act = mitunaAct, cast = mitunaCast, ult = mitunaUlt, page = { line = "[S] MITUNA: 1 C4N DO 1T", hit = 1.6 } })

	------------------------------------------------------------------ DAMARA, Witch of Time
	local RUBY, YARN, EMBER, SMOKE = "A10000", "E2384A", "FF7A2A", "B8B0B0"

	local function needles(a, b, dur, delay) -- a pair of needles, side by side, drawn as fine steel lines
		local side = (b - a).Unit:Cross(V(0, 1, 0))
		if side.Magnitude < 0.1 then side = V(1, 0, 0) end
		side = side.Unit * 0.2
		stroke(a - side, b - side, "E8E8F0", 0.08, dur, 0, delay)
		stroke(a + side, b + side, "E8E8F0", 0.08, dur, 0, delay)
	end
	local function yarn(at, r0, r1, turns, rise, color, dur, delay) -- a thread winding in a spiral
		task.delay(delay or 0, function()
			local n, prev = math.floor(turns * 14), nil
			for i = 0, n do
				local k = i / n
				local a = k * turns * TAU
				local r = r0 + (r1 - r0) * k
				local p = at + V(math.cos(a) * r, k * rise, math.sin(a) * r)
				if prev then stroke(prev, p, color, 0.1, dur, 0.1, k * 0.25) end
				prev = p
			end
		end)
	end
	local function curl(at, delay) -- cigarette smoke
		task.delay(delay or 0, function()
			local prev = at
			for i = 1, 6 do
				local p = at + V(math.sin(i * 1.7) * 0.35, i * 0.6, math.cos(i * 1.3) * 0.25)
				stroke(prev, p, SMOKE, 0.25 - i * 0.025, 0.9, 0.55, i * 0.06)
				prev = p
			end
		end)
	end

	P.damara1 = clip({ 0.12, { RightShoulder = A(0.4, 0, 0.4), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.4, 0, -0.4), LeftElbow = A(1.8, 0, 0), Waist = A(0, -0.2, 0) } },
		{ 0.28, { RightShoulder = A(1.6, 0, 0.2), RightElbow = A(0, 0, 0), LeftShoulder = A(1.5, 0, -0.3), LeftElbow = A(0.1, 0, 0), Waist = A(-0.1, 0.15, 0) } },
		{ 0.66, { RightShoulder = A(1.5, 0, 0.2), LeftShoulder = A(1.4, 0, -0.3), Waist = A(-0.1, 0.15, 0) } })
	P.damara2 = clip({ 0.12, { RightShoulder = A(2.2, 0, -0.5), LeftShoulder = A(2.2, 0, 0.5), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.5, 0, 0) } },
		{ 0.3, { RightShoulder = A(1.0, 0, 0.9), LeftShoulder = A(1.0, 0, -0.9), Waist = A(-0.2, 0, 0) } },
		{ 0.66, { RightShoulder = A(0.9, 0, 0.95), LeftShoulder = A(0.9, 0, -0.95), Waist = A(-0.15, 0, 0) } })
	P.damara_ult = clip({ 0.3, { RightShoulder = A(1.0, 0, 0.5), RightElbow = A(1.2, 0, 0), LeftShoulder = A(1.0, 0, -0.5), LeftElbow = A(1.2, 0, 0), Neck = A(-0.15, 0.3, 0) } }, -- knitting
		{ 0.45, { RightShoulder = A(1.1, 0, 0.4), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.9, 0, -0.6), LeftElbow = A(1.4, 0, 0), Neck = A(-0.15, 0.3, 0) } },
		{ 0.6, { RightShoulder = A(1.0, 0, 0.5), RightElbow = A(1.2, 0, 0), LeftShoulder = A(1.0, 0, -0.5), LeftElbow = A(1.2, 0, 0), Neck = A(-0.15, 0.3, 0) } },
		{ 0.7, { RightShoulder = A(0.3, 0, 1.3), LeftShoulder = A(0.3, 0, -1.3), Neck = A(0.05, 0, 0), Waist = A(-0.05, 0, 0) } },
		{ 0.95, { RightShoulder = A(0.3, 0, 1.2), LeftShoulder = A(0.3, 0, -1.2) } })
	IDLE.damara = function(t) return { RightShoulder = A(0.5, 0, -0.2), RightElbow = A(1.8, 0, 0), Neck = A(-0.05, 0.2 + math.sin(t * 0.3) * 0.1, 0), Waist = A(0, 0, 0.05), LeftShoulder = A(0.1, 0, -0.1) } end
	IDLE.damara_ready = function(t) return { RightShoulder = A(1.0, 0, 0.3), RightElbow = A(0.9, 0, 0), LeftShoulder = A(1.0, 0, -0.3), LeftElbow = A(0.9, 0, 0), Neck = A(0.1, 0, 0), Waist = A(0, -0.2, 0), Root = CFrame.new(0, math.sin(t * 1.2) * 0.03, 0) } end

	-- one wand: the clip keeps it level by keeping the arm low
	P.damara_flick = clip({ 0.12, { RightShoulder = A(0.3, 0, -0.5), RightElbow = A(1.4, 0, 0), LeftShoulder = A(-0.1, 0, -0.2), Waist = A(0, 0.5, 0), Neck = A(0, -0.3, 0.08) } },
		{ 0.3, { RightShoulder = A(0.75, 0, 0.35), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.1, 0, -0.25), Waist = A(-0.12, -0.35, 0), Neck = A(0.05, 0.35, 0.1) } },
		{ 0.7, { RightShoulder = A(0.7, 0, 0.4), LeftShoulder = A(-0.1, 0, -0.25), Waist = A(-0.1, -0.35, 0), Neck = A(0.05, 0.3, 0.1) } })
	P.damara_flick2 = clip({ 0.12, { RightShoulder = A(0.7, 0, 0.7), RightElbow = A(0.7, 0, 0), LeftShoulder = A(-0.1, 0, -0.2), Waist = A(0, -0.5, 0), Neck = A(0, 0.4, 0.08) } },
		{ 0.3, { RightShoulder = A(0.75, 0, -0.25), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.2, 0, -0.3), Waist = A(-0.12, 0.35, 0), Neck = A(0.05, -0.3, 0.1) } },
		{ 0.7, { RightShoulder = A(0.7, 0, -0.3), LeftShoulder = A(-0.2, 0, -0.3), Waist = A(-0.1, 0.35, 0), Neck = A(0.05, -0.25, 0.1) } })
	P.damara_lash = clip({ 0.18, { RightShoulder = A(1.9, 0, 0.7), RightElbow = A(1.0, 0, 0), LeftShoulder = A(1.4, 0, -0.5), LeftElbow = A(1.2, 0, 0), Waist = A(0.2, -0.4, 0), Neck = A(-0.1, 0.3, 0) } },
		{ 0.36, squat({ RightShoulder = A(0.65, 0, 0.05), RightElbow = A(0, 0, 0), LeftShoulder = A(1.3, 0, -0.1), LeftElbow = A(0, 0, 0), Waist = A(-0.3, 0.2, 0), Neck = A(0.2, -0.1, 0) }, 0.25, 0.5) },
		{ 0.72, squat({ RightShoulder = A(0.6, 0, 0.05), LeftShoulder = A(1.2, 0, -0.1), Waist = A(-0.25, 0.2, 0), Neck = A(0.2, -0.1, 0) }, 0.2, 0.5) })
	P.damara_hurry = clip({ 0.3, { RightShoulder = A(1.4, 0, 1.0), RightElbow = A(0.9, 0, 0), LeftShoulder = A(0.5, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(0.05, -0.5, 0), Neck = A(-0.15, 0.4, 0.12) } }, -- winding it on, bored
		{ 0.46, { RightShoulder = A(2.4, 0, 0.3), RightElbow = A(0.7, 0, 0), LeftShoulder = A(0.5, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(0.1, -0.2, 0), Neck = A(-0.1, 0.1, 0.12) } },
		{ 0.6, squat({ RightShoulder = A(0.75, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.2, 0, -0.4), Waist = A(-0.25, 0.4, 0), Neck = A(0.25, -0.35, 0) }, 0.3, 0.5) },
		{ 0.85, squat({ RightShoulder = A(0.7, 0, 0), LeftShoulder = A(-0.2, 0, -0.4), Waist = A(-0.2, 0.4, 0), Neck = A(0.2, -0.3, 0) }, 0.25, 0.5) })
	for _, name in { "damara_flick", "damara_flick2", "damara_lash", "damara_hurry" } do Poses.solo[P[name]] = true end

	local function lick(at, h, dur) -- one tongue of flame going up
		local prev = at
		for i = 1, 4 do
			local p = at + V((math.random() - 0.5) * 0.5, h * i / 4, (math.random() - 0.5) * 0.5)
			stroke(prev, p, i < 3 and EMBER or "FFD27A", 0.42 - i * 0.08, dur, 0.05, i * 0.02)
			prev = p
		end
	end
	local function scorch(o, x0, len) -- a burning thread from the wand to the end of its reach
		local prev = (o * CF(x0, 0.7, -2)).Position
		for i = 1, 7 do
			local p = (o * CF(x0 * (1 - i / 7) + math.sin(i * 1.9) * 0.3, 0.7 + math.sin(i * 1.3) * 0.2, -2 - (len - 2) * i / 7)).Position
			stroke(prev, p, YARN, 0.2, 0.3, 0, i * 0.01)
			stroke(prev, p, "FFD27A", 0.07, 0.24, 0, i * 0.01)
			prev = p
		end
		return prev
	end
	local function damaraSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "damara_hurry", 0.62)
			local dial = CF(root.Position + V(0, 0.5, 0)) * CFrame.lookAlong(V(), d.dir) * CF(0, 0.6, -2.4)
			local hands = { bit(V(0.12, 1.6, 0.06), dial, hex(YARN), 0), bit(V(0.12, 1.1, 0.06), dial, hex("FFD27A"), 0) }
			hoop(dial * UPRIGHT, 1.8, YARN, 0.12, 0.05):fade(0.45) -- a clock face with its hands running away with it
			for i = 1, 12 do local a = i / 12 * TAU stroke((dial * CF(math.cos(a) * 1.45, math.sin(a) * 1.45, 0)).Position, (dial * CF(math.cos(a) * 1.7, math.sin(a) * 1.7, 0)).Position, RUBY, 0.1, 0.42) end
			every(0.4, function(t) for i, h in hands do h.CFrame = dial * A(0, 0, -t * t * (i == 1 and 160 or 40)) * CF(0, i == 1 and 0.75 or 0.5, 0) end end, function() for _, h in hands do h:Destroy() end end)
			for i = 0, 5 do snd(char, "tick", 0.16, 1 + i * 0.18, 0.36 * (1 - (1 - i / 6) ^ 2)) end
			task.delay(0.34, function()
				if not root.Parent then return end
				local o = flat(root)
				for s = -1, 1 do scorch(o * A(0, s * 0.13, 0), 0.4, 20) end
				ring((o * CF(0, FEET + 0.2, -2)).Position, 0.5, 4, RUBY, 0.3, 0.3)
				snd(char, "whoosh", 0.25, 1.3)
				if mine(char) then api().shake(0.14, 0.1) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "damara_lash" or combo == 2 and "damara_flick2" or "damara_flick", combo == 3 and 0.46 or 0.36)
		snd(char, "swoosh", 0.12, 1.5)
		task.delay(0.09, function()
			if not root.Parent then return end
			local o, len = flat(root), d.len or 17
			for s = combo == 3 and -1 or 1, 1, 2 do
				local tip = scorch(o, combo == 2 and -0.3 or s * 0.7, len)
				glint(tip, 0.9, EMBER, 0.25, 0.05)
			end
			if combo == 3 then curl(root.Position + V(0.3, 2, -0.3), 0.15) end
		end)
	end
	local alight = {} -- [whoever has them] = how many embers, and until when
	local damaraAct = {
		ember = function(d)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			if not r then return end
			local s = alight[r]
			if s then s.k, s.untilT = d.k, os.clock() + d.dur return end
			s = { k = d.k, untilT = os.clock() + d.dur }
			alight[r] = s
			local balls = {}
			for i = 1, 3 do balls[i] = ball(r.Position, 0.42, EMBER, 0) end
			local lit, seed = 0, math.random() * 6
			T.every(12, function(t)
				if os.clock() > s.untilT or not r.Parent or alight[r] ~= s then
					for _, b in balls do b.Transparency = 1 end
					return
				end
				for i, b in balls do
					b.Transparency = i <= s.k and (math.random() < 0.2 and 0.4 or 0) or 1
					b.CFrame = CF(r.Position + V(math.cos(t * 2.5 + seed + i * 2.1) * 1.7, 0.6 + math.sin(t * 3 + i) * 0.5, math.sin(t * 2.5 + seed + i * 2.1) * 1.7))
				end
				if t > lit then lit = t + 0.34 / s.k lick(r.Position + V((math.random() - 0.5) * 2, -0.6, (math.random() - 0.5) * 2), 1.8 + s.k * 0.5, 0.3) end
			end, function() for _, b in balls do b:Destroy() end if alight[r] == s then alight[r] = nil end end)
		end,
		hurry = function(d) -- four seconds of fire in a tenth of one
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			if r then alight[r] = nil end
			local at = d.pos + V(0, -1.5, 0)
			for i = 1, 4 + d.k * 3 do local a = i * 2.4 lick(at + V(math.cos(a) * (0.6 + i * 0.12), 0, math.sin(a) * (0.6 + i * 0.12)), 3 + math.random() * (1 + d.k * 1.3), 0.4) end
			ring(at, 0.5, 3 + d.k, EMBER, 0.4, 0.3)
			T.smoke(d.pos + V(0, 2, 0), "4A3A3A", 5, 2.2, 5, 0.8)
			api().flash(d.pos, EMBER, 3 + d.k * 1.5)
			snd(d.char, "thunder", 0.16 + d.k * 0.05, 1.7)
		end,
	}

	local damaraCast = {
		["Twin Wands"] = function(char, root)
			pose(char, "damara1", 0.45)
			task.delay(0.1, function()
				if not root.Parent then return end
				local o = flat(root)
				for s = -1, 1, 2 do
					local a = (o * CF(s * 0.5, 1.2, -1)).Position
					local b = (o * A(0, -s * 0.04, 0) * CF(s * 0.5, 1.2, -24)).Position
					needles(a, b, 0.3)
					for k = 1, 8 do stroke(a:Lerp(b, (k - 1) / 8) + V(0, math.sin(k) * 0.3, 0), a:Lerp(b, k / 8) + V(0, math.sin(k + 1) * 0.3, 0), YARN, 0.07, 0.6, 0.2, k * 0.02) end
				end
				snd(char, "whoosh", 0.18, 1.6)
			end)
		end,
		["Wind It Back"] = function(char, root)
			pose(char, "damara_ult", 0.6)
			local feet = feetOf(root)
			yarn(feet + V(0, 0.3, 0), 0.4, 3.2, 3, 4, YARN, 0.7) -- the thread unwinding back out of her
			ghost(char, RUBY, 0.6, 0.5)
			for i = 0, 3 do snd(char, "tick", 0.16, 1.4 - i * 0.15, i * 0.08) end
		end,
	}

	local function damaraUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "damara_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 210, 200), Saturation = -0.4, Contrast = 0.15 }, 0.5, 1.4, 0.4)
		curl(root.Position + V(0.4, 2.1, -0.3), 0.1)
		curl(root.Position + V(0.4, 2.1, -0.3), 0.6)
		local centre = (o * CF(0, FEET + 0.4, -10)).Position
		-- she knits a net over the ground ahead: rows of red thread woven back and forth
		local half = 8
		for row = 0, 8 do
			task.delay(0.2 + row * 0.12, function()
				if not root.Parent then return end
				local z = -half + row * 2
				local a, b = centre + o.RightVector * -half + o.LookVector * z, centre + o.RightVector * half + o.LookVector * z
				for k = 0, 7 do -- a stitched row, up and down a little
					local p0, p1 = a:Lerp(b, k / 8) + V(0, (k % 2) * 0.25, 0), a:Lerp(b, (k + 1) / 8) + V(0, ((k + 1) % 2) * 0.25, 0)
					stroke(p0, p1, YARN, 0.1, 1.6 - row * 0.1, 0.1, k * 0.01)
				end
				local c0, c1 = centre + o.LookVector * -half + o.RightVector * z, centre + o.LookVector * half + o.RightVector * z
				stroke(c0, c1, RUBY, 0.08, 1.6 - row * 0.1, 0.2)
				snd(char, "tick", 0.1, 1.8)
			end)
		end
		-- and lets it burn, slowly: embers crawl along the threads and smoke rises off them
		task.delay(1.6, function()
			if not root.Parent then return end
			for i = 1, 26 do
				local p = centre + o.RightVector * (math.random() - 0.5) * 16 + o.LookVector * (math.random() - 0.5) * 16
				local e = ball(p, 0.3, EMBER, 0)
				fadeOut(e, 0.8 + math.random() * 0.6, { CFrame = CF(p + V(0, 1 + math.random(), 0)), Size = V(0.05, 0.05, 0.05) })
				if i % 4 == 0 then curl(p, math.random() * 0.3) end
			end
			ring(centre, 2, 13, EMBER, 0.5, 0.6)
			T.smoke(centre, "6A5A5A", 10, 4, 4, 1.4)
			api().flash(centre + V(0, 1, 0), EMBER, 9)
			snd(char, "thunder", 0.25, 0.7)
			if mine(char) then api().shake(0.3, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(-0.7, 1.9, -2.2), V(-1, 2, -2.6), V(-5, 6, -3), V(-9, 11, -8), V(-8, 13, -10) },
			{ V(0.2, 1.2, -0.6), V(0.2, 1.3, -0.8), V(0, 0, -8), V(0, 0, -10), V(0, 0, -10) }, 58)
	end
	add("damara", { swing = damaraSwing, act = damaraAct, cast = damaraCast, ult = damaraUlt, page = { line = "[S] DAMARA: HOW BORING.", hit = 1.6 } })

	------------------------------------------------------------------ RUFIOH, Rogue of Breath
	local AMBER, WINGC, GLIT, FIDU = "A15000", "BFEFFF", "FFF6C8", "FF9AD6"

	local function wings(root, scale, dur, delay) -- four translucent wing outlines that flare out from his back
		task.delay(delay or 0, function()
			if not root.Parent then return end
			local o = flat(root) * CF(0, 1.2, 0.7)
			for s = -1, 1, 2 do
				for k = 0, 1 do
					local cf = o * CF(s * (1.2 + k * 0.2) * scale, (k == 0 and 0.9 or -0.9) * scale, 0) * A(0, 0, s * (k == 0 and 0.4 or -0.5)) * UPRIGHT
					arc(cf, (k == 0 and 1.3 or 0.9) * scale, 0, TAU, WINGC, 0.08 * scale + 0.06, 0.25):fade(dur)
				end
			end
			for i = 1, 6 do glint((o * CF((math.random() - 0.5) * 4 * scale, (math.random() - 0.5) * 3 * scale, 0.2)).Position, 0.6, GLIT, dur * 0.8, i * 0.04) end
		end)
	end
	local function fiduspawn(at, color, life) -- a little hatchling: a round body with two dot eyes, bouncing
		local body = ball(at, 0.9, color, 0, "SmoothPlastic")
		local eyes = { ball(at, 0.16, "1A1A1A", 0, "SmoothPlastic"), ball(at, 0.16, "1A1A1A", 0, "SmoothPlastic") }
		local seed = math.random() * 6
		every(life, function(t)
			local p = at + V(math.sin(t * 3 + seed) * 1.5, math.abs(math.sin(t * 9 + seed)) * 1.2, math.cos(t * 3 + seed) * 1.5)
			body.CFrame = CF(p)
			local face = CFrame.lookAt(p, p + V(math.cos(t * 3 + seed), 0, -math.sin(t * 3 + seed)))
			eyes[1].CFrame, eyes[2].CFrame = face * CF(-0.2, 0.15, -0.42), face * CF(0.2, 0.15, -0.42)
		end, function() fadeOut(body, 0.2) for _, e in eyes do e:Destroy() end end)
	end

	P.rufioh1 = clip({ 0.14, { RightShoulder = A(2.4, 0, 0.9), RightElbow = A(0.4, 0, 0), Waist = A(0.1, -0.5, 0), Root = CFrame.new(0, 0.3, 0) } },
		{ 0.34, { RightShoulder = A(1.0, 0, -0.9), RightElbow = A(0.1, 0, 0), Waist = A(-0.15, 0.5, 0), Root = CFrame.new(0, 0.6, 0), RightKnee = A(-0.5, 0, 0) } },
		{ 0.66, { RightShoulder = A(0.9, 0, -0.95), Waist = A(-0.1, 0.5, 0), Root = CFrame.new(0, 0.3, 0) } })
	P.rufioh_ult = clip({ 0.3, { Root = CFrame.new(0, 1, 0), RightShoulder = A(1.6, 0, 1.6), LeftShoulder = A(1.6, 0, -1.6), Neck = A(-0.2, 0, 0), RightKnee = A(-0.6, 0, 0), LeftKnee = A(-0.4, 0, 0) } },
		{ 0.62, { Root = CFrame.new(0, 3, 0), RightShoulder = A(2.6, 0, 1.2), LeftShoulder = A(2.6, 0, -1.2), Neck = A(-0.4, 0, 0), RightKnee = A(-0.8, 0, 0), LeftKnee = A(-0.5, 0, 0) } },
		{ 0.75, { Root = CFrame.new(0, 2.6, 0), RightShoulder = A(1.2, 0, 1.0), LeftShoulder = A(1.2, 0, -1.0), Neck = A(0.1, 0, 0), Waist = A(-0.3, 0, 0) } },
		{ 0.95, { Root = CFrame.new(0, 1.2, 0), RightShoulder = A(1.0, 0, 1.0), LeftShoulder = A(1.0, 0, -1.0) } })
	IDLE.rufioh = function(t) return { Root = CFrame.new(0, 0.1 + math.sin(t * 2.2) * 0.1, 0), Neck = A(0.1, math.sin(t * 0.5) * 0.15, 0), RightShoulder = A(0.1, 0, 0.3), LeftShoulder = A(0.1, 0, -0.3), Waist = A(-0.05, 0, 0) } end
	IDLE.rufioh_ready = function(t) return { Root = CFrame.new(0, 0.4 + math.sin(t * 3) * 0.12, 0), RightShoulder = A(0.8, 0, 0.6), RightElbow = A(0.8, 0, 0), LeftShoulder = A(0.5, 0, -0.7), Waist = A(0, -0.3, 0), RightKnee = A(-0.4, 0, 0) } end

	P.rufioh_dart = clip({ 0.12, { Root = CFrame.new(0, 0.5, 0.2), RightShoulder = A(-0.6, 0, 0.25), RightElbow = A(1.05, 0, 0), LeftShoulder = A(0.4, 0, -0.9), Waist = A(-0.05, -0.4, 0), Neck = A(0, 0.35, 0), RightKnee = A(-0.7, 0, 0), LeftKnee = A(-0.3, 0, 0) } },
		{ 0.32, { Root = CFrame.new(0, 0.7, -0.3) * A(-0.35, 0, 0), RightShoulder = A(0.75, 0, 0.05), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.6, 0, -0.7), Waist = A(-0.15, 0.35, 0), Neck = A(0.45, -0.3, 0), RightHip = A(-0.4, 0, 0), LeftHip = A(-0.2, 0, 0), RightKnee = A(-0.9, 0, 0), LeftKnee = A(-0.5, 0, 0) } }, -- on the wing, toes off the floor
		{ 0.7, { Root = CFrame.new(0, 0.5, -0.2) * A(-0.25, 0, 0), RightShoulder = A(0.65, 0, 0.05), LeftShoulder = A(-0.5, 0, -0.7), Waist = A(-0.1, 0.3, 0), Neck = A(0.35, -0.25, 0), RightKnee = A(-0.8, 0, 0), LeftKnee = A(-0.4, 0, 0) } })
	P.rufioh_away = clip({ 0.14, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(0.5, 0, -0.5), LeftShoulder = A(0.5, 0, -0.6), Waist = A(-0.1, 1.0, 0), Neck = A(0, -0.8, 0), RightKnee = A(-0.8, 0, 0), LeftKnee = A(-0.5, 0, 0) } },
		{ 0.36, { Root = CFrame.new(0, 1.3, 0) * A(0.3, 0, 0), RightShoulder = A(0.5, 0, 0.7), LeftShoulder = A(1.2, 0, -1.2), Waist = A(-0.15, -0.8, 0), Neck = A(0, 0.6, 0), RightHip = A(0.7, 0, 0), LeftHip = A(0.4, 0, 0), RightKnee = A(-0.7, 0, 0), LeftKnee = A(-0.4, 0, 0) } }, -- a sweep, going backwards
		{ 0.75, { Root = CFrame.new(0, 0.7, 0) * A(0.15, 0, 0), RightShoulder = A(0.45, 0, 0.7), LeftShoulder = A(1.0, 0, -1.2), Waist = A(-0.1, -0.7, 0), Neck = A(0, 0.55, 0), RightKnee = A(-0.4, 0, 0) } })
	P.rufioh_haul = clip({ 0.14, { Root = CFrame.new(0, 0.8, 0.2), RightShoulder = A(0.2, 0, 0.3), RightElbow = A(0.8, 0, 0), LeftShoulder = A(0.4, 0, -0.9), Neck = A(0, 0, 0), RightKnee = A(-0.8, 0, 0), LeftKnee = A(-0.6, 0, 0) } },
		{ 0.26, { Root = CFrame.new(0, 1.2, 0) * A(-1.15, 0, 0), RightShoulder = A(1.5, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.5, 0, -0.4), Neck = A(0.9, 0, 0), RightHip = A(-0.2, 0, 0), LeftHip = A(-0.1, 0, 0), RightKnee = A(-0.2, 0, 0) } }, -- flat out
		{ 0.68, { Root = CFrame.new(0, 1.3, 0) * A(-1.1, 0, 0), RightShoulder = A(1.5, 0, 0.1), LeftShoulder = A(-0.5, 0, -0.4), Neck = A(0.9, 0, 0) } },
		{ 0.84, { Root = CFrame.new(0, 1.0, 0) * A(0.25, 0, 0), RightShoulder = A(0.6, 0, 0.6), LeftShoulder = A(0.8, 0, -1.2), Neck = A(-0.1, 0, 0), RightKnee = A(-0.7, 0, 0), LeftKnee = A(-0.4, 0, 0), RightHip = A(0.5, 0, 0) } })
	for _, name in { "rufioh_dart", "rufioh_away", "rufioh_haul" } do Poses.solo[P[name]] = true end

	local function gust(from, to, r, dur) -- a corkscrew of air along a line
		local cf, len = CFrame.lookAt(from, to), (to - from).Magnitude
		local prev
		for i = 0, 14 do
			local p = (cf * CF(math.cos(i * 0.9) * r, math.sin(i * 0.9) * r, -len * i / 14)).Position
			if prev then stroke(prev, p, i % 3 == 0 and GLIT or WINGC, 0.16, dur, 0.25, i * 0.012) end
			prev = p
		end
	end
	local function rufiohSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "rufioh_haul", 0.58)
			wings(root, 1.3, 0.4)
			snd(char, "whoosh", 0.28, 1.3)
			local from = root.Position
			for i = 1, 5 do task.delay(d.over * i / 5, function() if root.Parent then wings(root, 1.15, 0.16) for k = -1, 1, 2 do glint((flat(root) * CF(k * 1.6, 0.8, 1.5)).Position, 0.8, GLIT, 0.4) end end end) end
			task.delay(d.over, function()
				if not root.Parent then return end
				gust(from, root.Position, 1.8, 0.5)
				if mine(char) then api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "rufioh_away" or "rufioh_dart", combo == 3 and 0.5 or 0.34)
		snd(char, "swoosh", 0.15, 1.3 + combo * 0.05)
		wings(root, combo == 3 and 1.25 or 0.8, combo == 3 and 0.4 or 0.2)
		if combo == 3 then
			local o = flat(root)
			task.delay(0.08, function()
				arc(o * CF(0, 0.7, 0), 9, -0.35, -math.pi + 0.35, AMBER, 0.45, 0.1):fade(0.28)
				arc(o * CF(0, 1.1, 0), 7.5, -0.5, -math.pi + 0.5, WINGC, 0.25, 0.25):fade(0.32)
				for i = 1, 7 do local a = -0.4 - i * 0.33 glint((o * CF(math.cos(a) * 8.5, 0.8, math.sin(a) * 8.5)).Position, 0.7, GLIT, 0.4, i * 0.02) end -- glitter off the edge of it
				snd(char, "whoosh", 0.2, 1.5)
			end)
			return
		end
		task.delay(0.08, function()
			if not root.Parent then return end
			local o, y = flat(root), combo == 1 and 0.9 or 0.4
			local a, b = (o * CF(0.4, y, -2)).Position, (o * CF(0.1, y, -(d.len or 12))).Position
			stroke(a, b, AMBER, 0.42, 0.2, 0.05)
			stroke(a, b, "FFFFFF", 0.14, 0.16, 0)
			gust(a, b, 0.7, 0.22)
			glint(b, 0.9, GLIT, 0.3)
		end)
	end
	local rufiohAct = {
		drop = function(d) -- and lets go
			local at = d.pos + V(0, FEET + 0.3, 0)
			ring(at, 1, d.ring, WINGC, 0.45, 0.35)
			ring(at, 0.5, d.ring * 0.6, AMBER, 0.3, 0.3)
			T.smoke(at, "D8D0C0", 9, 2.6, 8, 0.6)
			for i = 1, 6 do glint(at + V((math.random() - 0.5) * 6, 1 + math.random() * 2, (math.random() - 0.5) * 6), 0.7, GLIT, 0.5, i * 0.03) end
			snd(d.char, "collide", 0.32, 0.9)
			if mine(d.char) then api().shake(0.24, 0.15) end
		end,
	}

	local rufiohCast = {
		["Winged Charge"] = function(char, root)
			pose(char, "rufioh1", 0.5)
			wings(root, 1.1, 0.5)
			local from = root.Position
			task.delay(0.25, function()
				if not root.Parent then return end
				local to = root.Position
				local mid = (from + to) / 2 + V(0, 3, 0) -- a swoop, not a straight line
				local prev = from
				for i = 1, 8 do
					local k = i / 8
					local p = from:Lerp(mid, k):Lerp(mid:Lerp(to, k), k)
					stroke(prev, p, WINGC, 0.3, 0.45, 0.2, i * 0.01)
					glint(p, 0.5, GLIT, 0.4, i * 0.02)
					prev = p
				end
				snd(char, "whoosh", 0.25, 1.4)
			end)
		end,
		["Fiduspawn"] = function(char, root)
			pose(char, "cast_raise", 0.6)
			for i = 1, 3 do
				local at = feetOf(root) + flat(root).RightVector * (i - 2) * 2.5 + flat(root).LookVector * 2.5 + V(0, 0.6, 0)
				task.delay(i * 0.12, function()
					ring(at - V(0, 0.5, 0), 0.2, 1.4, FIDU, 0.2, 0.25) -- a pop out of the host
					fiduspawn(at, i == 2 and FIDU or (i == 1 and "8AE0FF" or "B6F27A"), 1.6)
					snd(char, "spring", 0.18, 1.6 + i * 0.1)
				end)
			end
		end,
	}

	local function rufiohUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "rufioh_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(230, 245, 255), Saturation = -0.1, Brightness = 0.05 }, 0.4, 1.4, 0.4)
		snd(char, "whoosh", 0.35, 0.7)
		wings(root, 2.6, 1.7, 0.2) -- spread wide
		local feet = feetOf(root)
		-- the wind runs away with everything: dashed gusts spiralling in to him from every side
		for i = 0, 14 do
			task.delay(0.3 + i * 0.08, function()
				if not root.Parent then return end
				local a = i * 0.9
				local r = 16
				local prev = feet + V(math.cos(a) * r, 1 + (i % 3), math.sin(a) * r)
				for k = 1, 6 do
					local rr = r * (1 - k / 7)
					local p = feet + V(math.cos(a + k * 0.35) * rr, 1 + (i % 3) + k * 0.3, math.sin(a + k * 0.35) * rr)
					if k % 2 == 1 then stroke(prev, p, k % 3 == 0 and AMBER or WINGC, 0.25, 0.4, 0.2, k * 0.02) end
					prev = p
				end
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			ring(feet, 16, 1, WINGC, 0.6, 0.35) -- it closes in, not out
			for i = 1, 16 do local a = i / 16 * TAU glint(feet + V(math.cos(a) * 5, 2 + math.random() * 3, math.sin(a) * 5), 1.1, GLIT, 0.5, i * 0.015) end
			api().flash(root.Position + V(0, 2, 0), GLIT, 10)
			snd(char, "whoosh", 0.4, 1.2)
			snd(char, "thunder", 0.2, 1.6, 0.05)
			if mine(char) then api().shake(0.35, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 3, 6), V(1, 4, 7), V(6, 6, 6), V(0, 18, 10), V(0, 20, 12) },
			{ V(0, 3, 0), V(0, 4, 0), V(0, 4, 0), V(0, 0, 0), V(0, 0, 0) }, 70)
	end
	add("rufioh", { swing = rufiohSwing, act = rufiohAct, cast = rufiohCast, ult = rufiohUlt, page = { line = "[S] RUFIOH: guess i'll fly...", hit = 1.6 } })

	------------------------------------------------------------------ KANKRI, Seer of Blood
	local SCARLET, PAPER, TEXT, WARN = "FF0000", "FFFFFF", "9A9AA6", "FFD400"

	local function balloon(cf, w, h, dur) -- a speech balloon: an oval outline with a tail, and lines of text inside
		local prev
		for i = 0, 18 do
			local a = i / 18 * TAU
			local p = (cf * CF(math.cos(a) * w, math.sin(a) * h, 0)).Position
			if prev then stroke(prev, p, SCARLET, 0.12, dur, 0, i * 0.005) end
			prev = p
		end
		stroke((cf * CF(-w * 0.3, -h * 0.95, 0)).Position, (cf * CF(-w * 0.55, -h * 1.5, 0)).Position, SCARLET, 0.12, dur, 0)
		for i = 1, 3 do
			local y = h * (0.45 - i * 0.28)
			stroke((cf * CF(-w * 0.6, y, -0.05)).Position, (cf * CF(w * (i == 3 and 0.2 or 0.6), y, -0.05)).Position, TEXT, 0.12, dur, 0.2, 0.05 + i * 0.05)
		end
	end
	local function warning(at, s, dur) -- a warning triangle with a "!"
		local o = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
		local pts = { o * V(0, s, 0), o * V(-s * 0.9, -s * 0.6, 0), o * V(s * 0.9, -s * 0.6, 0) }
		for i = 1, 3 do stroke(pts[i], pts[i % 3 + 1], WARN, 0.22 * s, dur, 0) end
		letter(at - V(0, s * 0.1, 0), "!", SCARLET, s * 1.6, dur)
	end

	P.kankri1 = clip({ 0.15, { RightShoulder = A(1.4, 0, 0.2), RightElbow = A(1.0, 0, 0), Neck = A(0, 0, 0.1) } }, -- a raised finger
		{ 0.32, { RightShoulder = A(1.6, 0, -0.3), RightElbow = A(0.1, 0, 0), Waist = A(-0.05, 0.2, 0) } },
		{ 0.48, { RightShoulder = A(1.5, 0, 0.3), RightElbow = A(0.2, 0, 0), Waist = A(-0.05, -0.2, 0) } },
		{ 0.7, { RightShoulder = A(1.5, 0, 0), Waist = A(-0.05, 0, 0) } })
	P.kankri_heavy = clip({ 0.25, { RightShoulder = A(2.6, 0, 0.8), RightElbow = A(0.8, 0, 0), LeftShoulder = A(0.4, 0, -0.5), Waist = A(0.15, -0.4, 0) } },
		{ 0.42, squat({ RightShoulder = A(1.1, 0, -1.1), RightElbow = A(0.1, 0, 0), Waist = A(-0.2, 0.6, 0) }, 0.3, 0.3) },
		{ 0.8, squat({ RightShoulder = A(1.0, 0, -1.1), Waist = A(-0.15, 0.6, 0) }, 0.25, 0.3) })
	P.kankri_ult = clip({ 0.15, { RightShoulder = A(2.9, 0, 0.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.2, 0, -0.2), Neck = A(-0.2, 0, 0) } },
		{ 0.3, { RightShoulder = A(1.5, 0, 0.6), RightElbow = A(0.5, 0, 0), LeftShoulder = A(1.0, 0, -0.6), Neck = A(0, 0.3, 0) } },
		{ 0.45, { RightShoulder = A(1.0, 0, 0.6), LeftShoulder = A(1.5, 0, -0.6), LeftElbow = A(0.5, 0, 0), Neck = A(0, -0.3, 0) } },
		{ 0.6, { RightShoulder = A(1.6, 0, 0.6), RightElbow = A(0.5, 0, 0), LeftShoulder = A(1.0, 0, -0.6), Neck = A(0, 0.2, 0) } },
		{ 0.75, { RightShoulder = A(2.9, 0, 0.2), LeftShoulder = A(2.9, 0, -0.2), Neck = A(-0.3, 0, 0) } },
		{ 0.95, { RightShoulder = A(2.7, 0, 0.2), LeftShoulder = A(2.7, 0, -0.2) } })
	IDLE.kankri = function(t) return { RightShoulder = A(0.3, 0, -0.4), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.3, 0, 0.4), LeftElbow = A(1.6, 0, 0), Neck = A(-0.05, math.sin(t * 0.6) * 0.1, 0), Waist = A(0.03, 0, 0) } end
	IDLE.kankri_ready = function(t) return { RightShoulder = A(1.3 + math.sin(t * 3) * 0.12, 0, 0.2), RightElbow = A(0.9, 0, 0), LeftShoulder = A(0.3, 0, 0.4), LeftElbow = A(1.6, 0, 0), Neck = A(0, 0, math.sin(t * 1.5) * 0.06) } end

	P.kankri_point = clip({ 0.18, { RightShoulder = A(2.3, 0, 0.9), RightElbow = A(0.8, 0, 0), LeftShoulder = A(1.3, 0, 0.1), LeftElbow = A(1.3, 0, 0), Waist = A(0.1, -0.7, 0), Neck = A(-0.15, 0.6, 0) } }, -- one finger up while the other hand gets on with it
		{ 0.38, { RightShoulder = A(1.1, 0, -0.9), RightElbow = A(0.2, 0, 0), LeftShoulder = A(1.5, 0, -0.1), LeftElbow = A(1.5, 0, 0), Waist = A(-0.1, 0.6, 0), Neck = A(-0.1, -0.5, 0) } },
		{ 0.74, { RightShoulder = A(1.0, 0, -0.95), LeftShoulder = A(1.6, 0, -0.1), LeftElbow = A(1.6, 0, 0), Waist = A(-0.05, 0.6, 0), Neck = A(-0.15, -0.5, 0.08) } })
	P.kankri_point2 = clip({ 0.18, { RightShoulder = A(1.2, 0, -1.1), RightElbow = A(0.6, 0, 0), LeftShoulder = A(1.3, 0, -0.1), LeftElbow = A(1.4, 0, 0), Waist = A(0.05, 0.7, 0), Neck = A(-0.15, -0.6, 0) } },
		{ 0.38, { RightShoulder = A(1.3, 0, 1.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(1.7, 0, -0.2), LeftElbow = A(1.4, 0, 0), Waist = A(-0.1, -0.6, 0), Neck = A(-0.1, 0.5, 0) } },
		{ 0.74, { RightShoulder = A(1.2, 0, 1.15), LeftShoulder = A(1.7, 0, -0.2), LeftElbow = A(1.6, 0, 0), Waist = A(-0.05, -0.6, 0), Neck = A(-0.15, 0.5, -0.08) } })
	P.kankri_final = clip({ 0.24, { RightShoulder = A(2.9, 0, 0.3), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.5, 0, 0.3), LeftElbow = A(1.7, 0, 0), Waist = A(0.25, -0.2, 0), Neck = A(-0.25, 0.1, 0) } },
		{ 0.42, squat({ RightShoulder = A(0.9, 0, -0.2), RightElbow = A(0.1, 0, 0), LeftShoulder = A(-0.3, 0, -0.4), Waist = A(-0.5, 0.2, 0), Neck = A(0.2, 0, 0) }, 0.4, 0.5) },
		{ 0.78, squat({ RightShoulder = A(0.75, 0, -0.25), LeftShoulder = A(-0.3, 0, -0.4), Waist = A(-0.4, 0.2, 0), Neck = A(0.05, 0, 0) }, 0.35, 0.5) })
	P.kankri_lecture = clip({ 0.08, { RightShoulder = A(0.4, 0, 0.9), RightElbow = A(1.1, 0, 0), LeftShoulder = A(0.4, 0, -0.9), LeftElbow = A(1.1, 0, 0), Neck = A(-0.2, 0, 0), Waist = A(0.08, 0, 0) } },
		{ 0.22, { RightShoulder = A(0.3, 0, 0.3), RightElbow = A(1.4, 0, 0), LeftShoulder = A(1.4, 0, -0.5), LeftElbow = A(0.9, 0, 0), Neck = A(-0.15, 0.4, 0), Waist = A(0, 0.3, 0) } },
		{ 0.36, { RightShoulder = A(1.3, 0, 0.6), RightElbow = A(0.8, 0, 0), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.7, 0, 0), Neck = A(-0.15, -0.4, 0), Waist = A(0, -0.3, 0) } },
		{ 0.5, { RightShoulder = A(0.3, 0, 0.3), RightElbow = A(1.4, 0, 0), LeftShoulder = A(1.8, 0, -0.2), LeftElbow = A(1.2, 0, 0), Neck = A(-0.2, 0.3, 0.1), Waist = A(0.05, 0.25, 0) } },
		{ 0.66, { RightShoulder = A(0.4, 0, 1.0), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.4, 0, -1.0), LeftElbow = A(1.0, 0, 0), Neck = A(-0.2, -0.2, 0), Waist = A(0.08, 0, 0) } },
		{ 0.76, { RightShoulder = A(0.2, 0, 0.4), LeftShoulder = A(1.6, 0, 0.35), LeftElbow = A(2.1, 0, 0), Neck = A(0.15, 0, 0), Waist = A(-0.1, 0, 0) } }, -- a breath, and the whistle
		{ 0.92, { RightShoulder = A(-0.2, 0, 0.8), LeftShoulder = A(1.6, 0, 0.35), LeftElbow = A(2.1, 0, 0), Neck = A(-0.25, 0, 0), Waist = A(0.2, 0, 0) } })
	for _, name in { "kankri_point", "kankri_point2", "kankri_final", "kankri_lecture" } do Poses.solo[P[name]] = true end

	local POINTS, talking = { "FIRSTLY", "SEC9NDLY", "THIRDLY" }, {}
	local function kankriSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "kankri_lecture", d.over + d.n * d.every + 0.35)
			local me = {}
			talking[char] = me
			for i = 0, d.n - 1 do
				task.delay(d.over + i * d.every, function()
					if talking[char] ~= me or not root.Parent then return end
					local a = -math.pi / 2 + i * 2.4 -- somewhere new each time, so nobody can stop looking
					local at = root.Position + V(math.cos(a) * 4, 3 + (i % 3) * 0.7, math.sin(a) * 4)
					if i % 2 == 0 then balloon(CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position) * A(0, math.pi, 0), 1.7, 0.9, 0.7) end
					ring(feetOf(root), 1, d.ring, i % 2 == 0 and SCARLET or TEXT, 0.22, 0.3)
					snd(char, "tick", 0.16, 0.9 + (i % 3) * 0.15)
				end)
			end
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "kankri_final" or combo == 2 and "kankri_point2" or "kankri_point", combo == 3 and 0.6 or 0.5)
		snd(char, "swoosh", 0.16, 0.95)
		task.delay(combo == 3 and 0.2 or 0.15, function()
			if not root.Parent then return end
			local o = flat(root)
			if combo == 3 then
				arc(o * CF(0, 0.6, 0) * A(0, -math.pi / 2, 0) * UPRIGHT, 5.5, -math.pi * 0.45, -math.pi * 1.1, SCARLET, 0.5, 0.05):fade(0.3)
				ring((o * CF(0, FEET + 0.2, -5)).Position, 0.5, 4, SCARLET, 0.4, 0.3)
				snd(char, "slash", 0.25, 0.8)
				if mine(char) then api().shake(0.12, 0.1) end
			else
				arc(o * CF(0, 0.8, 0) * A(0, 0, combo == 1 and 0.15 or -0.15), 6, -0.3, -math.pi + 0.3, SCARLET, 0.4, 0.05):fade(0.28)
				arc(o * CF(0, 0.8, 0) * A(0, 0, combo == 1 and 0.15 or -0.15), 5.5, -0.4, -math.pi + 0.4, PAPER, 0.14, 0.05):fade(0.24)
			end
			letter((o * CF(combo == 2 and -2.2 or 2.2, 3.4, -2)).Position, POINTS[combo], combo == 3 and SCARLET or PAPER, 4, 0.4, combo == 2 and 5 or -5)
		end)
	end
	local kankriAct = {
		hush = function(d) talking[d.char] = nil end,
		whistle = function(d, root)
			talking[d.char] = nil
			local lips = (flat(root) * CF(0, 1.6, -1)).Position
			for i = 0, 2 do task.delay(i * 0.06, ring, feetOf(root), 1, d.ring, i == 1 and PAPER or SCARLET, 0.5, 0.3) end
			for i = 1, 10 do local a = i / 10 * TAU stroke(lips + V(math.cos(a) * 1.5, 0, math.sin(a) * 1.5), lips + V(math.cos(a) * 7, 0.6, math.sin(a) * 7), i % 2 == 0 and PAPER or SCARLET, 0.24, 0.25, 0.05) end
			letter(root.Position + V(0, 5.5, 0), "TWEEEET", SCARLET, 6.5, 0.5, -4)
			snd(d.char, "ping", 0.4, 2)
			snd(d.char, "ping", 0.3, 2.2, 0.05)
			if mine(d.char) then api().shake(0.25, 0.18) api().punch(3) end
		end,
	}

	local kankriCast = {
		["Opening Statement"] = function(char, root)
			pose(char, "kankri_ult", 0.8)
			local o = flat(root)
			balloon(o * CF(0, 4.5, -2.5), 3.4, 1.8, 0.9)
			ring(feetOf(root), 1, 15, SCARLET, 0.4, 0.45)
			for i = 1, 6 do -- lines of text ripple out with the sound
				local a = i / 6 * TAU
				local p = feetOf(root) + V(math.cos(a) * 6, 1.5, math.sin(a) * 6)
				stroke(p, p + V(-math.sin(a), 0, math.cos(a)) * 2, TEXT, 0.14, 0.5, 0.2, 0.1)
			end
			snd(char, "bass", 0.25, 1.3)
		end,
		["Content Warning"] = function(char, root)
			pose(char, "kankri1", 0.5)
			local at = (flat(root) * CF(0, 3, -9)).Position
			warning(at, 1.6, 1.0)
			ring(at - V(0, 5.5, 0), 0.5, 4, WARN, 0.25, 0.4)
			snd(char, "ping", 0.25, 0.9)
		end,
	}

	local function kankriUlt(d, root)
		local char, DUR, o = d.char, 2.6, flat(root)
		pose(char, "kankri_ult", DUR)
		T.grade(root.Position, 80, { Saturation = -0.7, TintColor = Color3.fromRGB(255, 235, 235), Contrast = 0.1 }, 0.5, 1.5, 0.4)
		snd(char, "bass", 0.3, 1.2)
		local words = { "6UT", "ALS9", "FURTHERM9RE", "SECONDLY", "6Y THE WAY", "T9 6E CLEAR", "AS I SAID" }
		-- the lecture: balloons stacking up round him, one after another, and none of them ends
		for i = 1, 8 do
			task.delay(0.15 + i * 0.15, function()
				if not root.Parent then return end
				local a = i / 8 * TAU + 0.3
				local at = root.Position + V(math.cos(a) * 6, 3 + (i % 3) * 1.6, math.sin(a) * 6)
				balloon(CFrame.lookAt(at, root.Position + V(0, 3, 0)) * A(0, math.pi, 0), 2.2, 1.1, 1.8 - i * 0.12)
				letter(at + V(0, 0.3, 0), words[i % #words + 1], PAPER, 3.6, 1.6 - i * 0.12, math.random(-8, 8))
				snd(char, "tick", 0.12, 1.1 + i * 0.05)
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			local feet = feetOf(root)
			for i = 0, 2 do task.delay(i * 0.08, ring, feet, 1, 20 + i * 4, i == 1 and PAPER or SCARLET, 0.6, 0.45) end
			letter(root.Position + V(0, 7.5, 0), "...AND ANOTHER THING", SCARLET, 18, 1, -4)
			api().flash(root.Position + V(0, 1, 0), SCARLET, 10)
			snd(char, "thunder", 0.25, 1.3)
			snd(char, "bass", 0.35, 0.8)
			if mine(char) then api().shake(0.3, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 2.2, -4), V(1, 2.4, -5), V(7, 6, -6), V(10, 10, 2), V(0, 12, 12) },
			{ V(0, 2.2, 0), V(0, 3, 0), V(0, 4, 0), V(0, 4, 0), V(0, 3, 0) }, 62)
	end
	add("kankri", { swing = kankriSwing, act = kankriAct, cast = kankriCast, ult = kankriUlt, page = { line = "[S] KANKRI: 9kay, s9 firstly...", hit = 1.6 } })

	------------------------------------------------------------------ MEULIN, Mage of Heart
	local OLIVEM, HEARTM, STRINGM, MEOW = "416600", "FF4F9A", "FF2A4A", "B6F27A"

	local function heart(cf, s, color, w, dur) -- a heart outline: two lobes and a point
		for side = -1, 1, 2 do arc(cf * CF(side * s * 0.5, 0, 0) * UPRIGHT, s * 0.55, math.pi * 0.25, -math.pi * 1.25, color, w, 0.05):fade(dur) end
		stroke((cf * CF(-s * 0.89, -s * 0.39, 0)).Position, (cf * CF(0, -s * 1.3, 0)).Position, color, w, dur, 0.05)
		stroke((cf * CF(s * 0.89, -s * 0.39, 0)).Position, (cf * CF(0, -s * 1.3, 0)).Position, color, w, dur, 0.05)
	end

	P.meulin1 = clip({ 0.12, { RightShoulder = A(2.8, 0, 0.6), RightElbow = A(0.3, 0, 0), Waist = A(0.2, -0.4, 0), Neck = A(-0.1, 0, 0) } },
		{ 0.32, { Root = CFrame.new(0, 0.4, 0), RightShoulder = A(0.6, 0, -0.8), RightElbow = A(0.3, 0, 0), Waist = A(-0.3, 0.6, 0), LeftKnee = A(-0.6, 0, 0) } },
		{ 0.66, { RightShoulder = A(0.5, 0, -0.8), Waist = A(-0.25, 0.6, 0) } })
	P.meulin2 = clip({ 0.12, { LeftShoulder = A(2.8, 0, -0.6), LeftElbow = A(0.3, 0, 0), Waist = A(0.2, 0.4, 0) } },
		{ 0.32, { Root = CFrame.new(0, 0.4, 0), LeftShoulder = A(0.6, 0, 0.8), LeftElbow = A(0.3, 0, 0), Waist = A(-0.3, -0.6, 0), RightKnee = A(-0.6, 0, 0) } },
		{ 0.66, { LeftShoulder = A(0.5, 0, 0.8), Waist = A(-0.25, -0.6, 0) } })
	P.meulin_glomp = clip({ 0.2, squat({ RightShoulder = A(1.6, 0, 1.4), LeftShoulder = A(1.6, 0, -1.4), Waist = A(-0.2, 0, 0) }, 0.6) },
		{ 0.45, { Root = CFrame.new(0, 0.8, -0.5) * A(-0.3, 0, 0), RightShoulder = A(1.6, 0, -0.4), LeftShoulder = A(1.6, 0, 0.4), RightElbow = A(1.6, 0, 0), LeftElbow = A(1.6, 0, 0), RightKnee = A(-1.0, 0, 0), LeftKnee = A(-1.0, 0, 0) } },
		{ 0.8, { RightShoulder = A(1.5, 0, -0.4), LeftShoulder = A(1.5, 0, 0.4), RightElbow = A(1.5, 0, 0), LeftElbow = A(1.5, 0, 0) } })
	P.meulin_ult = clip({ 0.3, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(2.9, 0, 0.6), LeftShoulder = A(2.9, 0, -0.6), Neck = A(-0.4, 0, 0), RightKnee = A(-1.2, 0, 0) } },
		{ 0.6, { Root = CFrame.new(0, 1.8, 0), RightShoulder = A(3.0, 0, 0.8), LeftShoulder = A(3.0, 0, -0.8), Neck = A(-0.5, 0, 0), RightKnee = A(-1.3, 0, 0), LeftKnee = A(-0.4, 0, 0) } },
		{ 0.7, squat({ RightShoulder = A(1.3, 0, 1.2), LeftShoulder = A(1.3, 0, -1.2), Neck = A(0.1, 0, 0) }, 0.5) },
		{ 0.95, squat({ RightShoulder = A(1.2, 0, 1.2), LeftShoulder = A(1.2, 0, -1.2) }, 0.45) })
	IDLE.meulin = function(t) return { Root = CFrame.new(0, math.abs(math.sin(t * 2.6)) * 0.12, 0), Neck = A(0.1, math.sin(t * 1.3) * 0.3, math.sin(t * 2.6) * 0.1), RightShoulder = A(0.5, 0, 0.3), RightElbow = A(1.5, 0, 0), LeftShoulder = A(0.5, 0, -0.3), LeftElbow = A(1.5, 0, 0) } end
	IDLE.meulin_ready = function(t) return squat({ RightShoulder = A(1.3, 0, 0.5), RightElbow = A(1.0, 0, 0), LeftShoulder = A(1.3, 0, -0.5), LeftElbow = A(1.0, 0, 0), Neck = A(0, 0, math.sin(t * 2) * 0.15), Waist = A(-0.2, 0, 0) }, 0.4 + math.abs(math.sin(t * 4)) * 0.08) end

	P.meulin_both = clip({ 0.14, squat({ RightShoulder = A(2.5, 0, 0.9), LeftShoulder = A(2.5, 0, -0.9), RightElbow = A(0.6, 0, 0), LeftElbow = A(0.6, 0, 0), Waist = A(0.25, 0, 0), Neck = A(-0.1, 0, 0.1) }, 0.4) },
		{ 0.36, { Root = CFrame.new(0, 0.7, -0.4) * A(-0.15, 0, 0), RightShoulder = A(1.1, 0, -0.7), LeftShoulder = A(1.1, 0, 0.7), RightElbow = A(0.2, 0, 0), LeftElbow = A(0.2, 0, 0), Waist = A(-0.35, 0, 0), RightKnee = A(-0.9, 0, 0), LeftKnee = A(-0.5, 0, 0) } }, -- both sets of claws, crossed
		{ 0.68, squat({ RightShoulder = A(0.9, 0, -0.8), LeftShoulder = A(0.9, 0, 0.8), RightElbow = A(0.7, 0, 0), LeftElbow = A(0.7, 0, 0), Waist = A(-0.25, 0, 0), Neck = A(0.1, 0, 0.15) }, 0.35) })
	P.meulin_kiss = clip({ 0.3, { RightShoulder = A(1.5, 0, 1.4), LeftShoulder = A(1.5, 0, -1.4), RightElbow = A(0.2, 0, 0), LeftElbow = A(0.2, 0, 0), Waist = A(0.2, 0, 0), Neck = A(-0.1, 0, 0) } }, -- one in each hand
		{ 0.46, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(1.6, 0, -0.45), LeftShoulder = A(1.6, 0, 0.45), RightElbow = A(0.2, 0, 0), LeftElbow = A(0.2, 0, 0), Waist = A(-0.25, 0, 0), Neck = A(-0.15, 0, 0), RightKnee = A(-0.8, 0, 0) } }, -- and together
		{ 0.62, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(1.9, 0, -0.5), LeftShoulder = A(1.9, 0, 0.5), RightElbow = A(1.6, 0, 0), LeftElbow = A(1.6, 0, 0), Neck = A(-0.2, 0, 0.2), LeftKnee = A(-0.8, 0, 0) } },
		{ 0.85, { RightShoulder = A(1.8, 0, -0.5), LeftShoulder = A(1.8, 0, 0.5), RightElbow = A(1.8, 0, 0), LeftElbow = A(1.8, 0, 0), Neck = A(-0.2, 0, -0.15), RightKnee = A(-0.5, 0, 0) } })

	local tied = {} -- [one of the pair] = the string between them
	local function thread(a, b, dur, color) -- the red string of a ship: it sags, and it follows the two of them about
		local h = {}
		for i = 1, 6 do h[i] = bit(V(0.14, 0.14, 1), CF(), hex(color), 0) end
		local me = {}
		tied[a], tied[b] = me, me
		every(dur, function(t)
			if not (a.Parent and b.Parent) or tied[a] ~= me or tied[b] ~= me then return false end
			local p, q = a.Position, b.Position
			local sag = math.clamp(3 - (q - p).Magnitude * 0.12, 0.3, 2.4)
			local prev = p
			for i = 1, 6 do
				local k = i / 6
				local at = p:Lerp(q, k) - V(0, math.sin(k * math.pi) * sag, 0)
				h[i].Size = V(0.14, 0.14, (at - prev).Magnitude + 0.05)
				h[i].CFrame = CFrame.lookAt((prev + at) / 2, at + V(0, 0.001, 0))
				h[i].Transparency = t > dur - 0.8 and t % 0.2 < 0.1 and 0.7 or 0
				prev = at
			end
		end, function()
			for _, x in h do fadeOut(x, 0.15) end
			if tied[a] == me then tied[a] = nil end
			if tied[b] == me then tied[b] = nil end
		end)
	end

	local function meulinSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "meulin_kiss", 0.6)
			snd(char, "whoosh", 0.2, 1.5)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "meulin_both" or combo == 2 and "meulin2" or "meulin1", combo == 3 and 0.42 or 0.3)
		snd(char, "swoosh", 0.15, 1.6)
		task.delay(0.07, function()
			if not root.Parent then return end
			local o = flat(root)
			for s = combo == 1 and 1 or -1, combo == 2 and -1 or 1, 2 do -- four claws to a paw
				for i = 0, 3 do
					local y = 2.4 - i * 0.42
					local a, m, b = (o * CF(s * (2.5 - i * 0.12), y, -2.6)).Position, (o * CF(s * 0.4, y - 1.1, -4.2)).Position, (o * CF(-s * 1.9, y - 2.1, -3)).Position
					stroke(a, m, i % 2 == 0 and MEOW or OLIVEM, 0.24, 0.2, 0, i * 0.01)
					stroke(m, b, i % 2 == 0 and MEOW or OLIVEM, 0.2, 0.22, 0, 0.03 + i * 0.01)
				end
			end
		end)
	end
	local meulinAct = {
		ship = function(d)
			local a, b = d.model and d.model:FindFirstChild("HumanoidRootPart"), d.other and d.other:FindFirstChild("HumanoidRootPart")
			if not (a and b) then return end
			thread(a, b, d.dur, STRINGM)
			for _, r in { a, b } do heart(CFrame.lookAt(r.Position + V(0, 4, 0), workspace.CurrentCamera.CFrame.Position), 0.6, HEARTM, 0.18, 0.5) end
			snd(d.char, "ping", 0.2, 1.6)
		end,
		kiss = function(d, root)
			local hands = (flat(root) * CF(0, 1.4, -1.5)).Position
			for _, m in { d.model, d.other } do
				local r = m and m:FindFirstChild("HumanoidRootPart")
				if r then
					tied[r] = nil
					stroke(d.other and r.Position or hands, d.pos, STRINGM, 0.3, 0.3, 0) -- pulled tight
				end
			end
			task.delay(0.18, function()
				local at = d.pos + V(0, 2, 0)
				local cf = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
				heart(cf, d.other and 2.6 or 1.4, HEARTM, 0.4, 0.5)
				for i = 1, d.other and 7 or 3 do heart(cf * CF((math.random() - 0.5) * 7, (math.random() - 0.3) * 4, 0), 0.35 + math.random() * 0.3, i % 3 == 0 and MEOW or HEARTM, 0.12, 0.5) end
				ring(V(d.pos.X, feetOf(root).Y, d.pos.Z), 0.5, d.other and 6 or 3.5, HEARTM, 0.4, 0.3)
				if d.other then letter(at + V(0, 3.4, 0), "KISS!!", HEARTM, 5, 0.55, -8) end
				snd(d.char, "collide", 0.3, 1.2)
				snd(d.char, "spring", 0.22, 1.3)
				if mine(d.char) then api().shake(0.2, 0.15) api().punch(2) end
			end)
		end,
	}

	local meulinCast = {
		["Glomp"] = function(char, root)
			pose(char, "meulin_glomp", 0.55)
			task.delay(0.3, function()
				if not root.Parent then return end
				local at = flat(root) * CF(0, 1.2, -2)
				for i = 0, 2 do hoop(at * A(0, 0, math.pi / 2), 1.2 + i * 0.6, i == 1 and HEARTM or OLIVEM, 0.25, 0.1):fade(0.3, i * 0.05) end
				heart(at * CF(0, 2.6, 0), 1.5, HEARTM, 0.3, 0.6)
				letter(at.Position + V(0, 4.5, 0), "GL0MP!!", HEARTM, 5, 0.6, -8)
				snd(char, "spring", 0.25, 1.2)
			end)
		end,
		["Matchmaker"] = function(char, root)
			pose(char, "cast_sweep", 0.6)
			local o = flat(root)
			local a, b = (o * CF(-5, 1.5, -9)).Position, (o * CF(5, 1.5, -9)).Position
			for k = 0, 9 do -- the red string, sagging between the two of them
				local p0 = a:Lerp(b, k / 10) - V(0, math.sin(k / 10 * math.pi) * 1.5, 0)
				local p1 = a:Lerp(b, (k + 1) / 10) - V(0, math.sin((k + 1) / 10 * math.pi) * 1.5, 0)
				stroke(p0, p1, STRINGM, 0.12, 1.0, 0, k * 0.02)
			end
			heart(CFrame.lookAt((a + b) / 2 + V(0, 1.2, 0), workspace.CurrentCamera.CFrame.Position), 0.9, HEARTM, 0.2, 0.9)
			glint(a, 1, HEARTM, 0.6, 0.2) glint(b, 1, HEARTM, 0.6, 0.25)
			snd(char, "ping", 0.22, 1.5)
		end,
	}

	local function meulinUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "meulin_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 225, 240), Saturation = 0.2 }, 0.4, 1.4, 0.4)
		snd(char, "spring", 0.3, 1.2)
		local feet = feetOf(root)
		for i = 1, 10 do -- hearts float up all round her
			task.delay(0.15 + i * 0.1, function()
				if not root.Parent then return end
				local a = math.random() * TAU
				local at = feet + V(math.cos(a) * 5, 1 + math.random() * 4, math.sin(a) * 5)
				heart(CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position), 0.5 + math.random() * 0.6, i % 3 == 0 and MEOW or HEARTM, 0.15, 0.6)
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			-- she can't hear herself, so it is LOUD: the letters, and a heart the size of the floor
			letter(root.Position + V(0, 7, 0), "OMG!!!!", HEARTM, 16, 0.9, -8)
			heart(CF(feet + V(0, 0.2, 2)) * A(-math.pi / 2, 0, 0) * CF(0, 6, 0), 7, HEARTM, 0.7, 0.6)
			for i = 0, 2 do task.delay(i * 0.08, ring, feet, 1, 18 + i * 4, i == 1 and MEOW or HEARTM, 0.6, 0.4) end
			api().flash(root.Position + V(0, 1, 0), HEARTM, 10)
			snd(char, "thunder", 0.3, 1.5)
			snd(char, "spring", 0.35, 0.9)
			if mine(char) then api().shake(0.4, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 1.5, -4), V(0.5, 1, -5), V(0, 2, -9), V(7, 10, -13), V(8, 11, -16) },
			{ V(0, 2.5, 0), V(0, 4, 0), V(0, 5, 0), V(0, 2, 0), V(0, 2, 0) }, 64)
	end
	add("meulin", { swing = meulinSwing, act = meulinAct, cast = meulinCast, ult = meulinUlt, page = { line = "[S] MEULIN: OMG KISS ALREADY!!", hit = 1.6 } })

	------------------------------------------------------------------ PORRIM, Maid of Space
	local JADEP, INKP, MINTP, SPACE = "008141", "101418", "7DFFC0", "1A1A2E"
	local PRISM = { "FF4A4A", "FFA43A", "FFE84A", "6BFF6B", "4AC8FF", "7A6BFF", "E06BFF" }

	local function tattoo(cf, len, dur) -- a band of tattoo linework: a zigzag between two lines, in ink
		local a, b = cf * V(-len / 2, 0, 0), cf * V(len / 2, 0, 0)
		ink(a + cf.UpVector * 0.35, b + cf.UpVector * 0.35, INKP, 0.1, dur)
		ink(a - cf.UpVector * 0.35, b - cf.UpVector * 0.35, INKP, 0.1, dur)
		local n = math.floor(len / 0.6)
		for i = 0, n - 1 do
			local p0 = a:Lerp(b, i / n) + cf.UpVector * (i % 2 == 0 and 0.3 or -0.3)
			local p1 = a:Lerp(b, (i + 1) / n) + cf.UpVector * (i % 2 == 0 and -0.3 or 0.3)
			ink(p0, p1, INKP, 0.08, dur, i * 0.01)
		end
	end
	local function dotted(a, b, color, w, dur) -- the "cut here" line: dashes
		local n = math.max(3, math.floor((b - a).Magnitude / 0.7))
		for i = 0, n - 1, 2 do stroke(a:Lerp(b, i / n), a:Lerp(b, (i + 1) / n), color, w, dur, 0, i * 0.008) end
	end

	P.porrim1 = clip({ 0.14, { RightShoulder = A(2.6, 0, 0.7), RightElbow = A(0.2, 0, 0), Waist = A(0.15, -0.5, 0), Neck = A(0, -0.2, 0) } },
		{ 0.34, { RightShoulder = A(0.7, 0, -0.9), RightElbow = A(0.1, 0, 0), Waist = A(-0.2, 0.5, 0), Neck = A(0, 0.2, 0) } },
		{ 0.7, { RightShoulder = A(0.6, 0, -0.9), Waist = A(-0.15, 0.5, 0) } })
	P.porrim_ult = clip({ 0.3, { RightShoulder = A(0.2, 0, 0.9), LeftShoulder = A(0.2, 0, -0.9), Neck = A(-0.1, 0, 0) } },
		{ 0.62, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(1.4, 0, 1.6), LeftShoulder = A(1.4, 0, -1.6), Neck = A(-0.3, 0, 0), Waist = A(0.1, 0, 0) } },
		{ 0.95, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(1.3, 0, 1.5), LeftShoulder = A(1.3, 0, -1.5) } })
	IDLE.porrim = function(t) return { RightShoulder = A(0.15, 0, 0.1), LeftShoulder = A(0.4, 0, -0.1), LeftElbow = A(1.4, 0, 0), Neck = A(-0.15, -0.2 + math.sin(t * 0.4) * 0.08, 0), Waist = A(0, 0.1, math.sin(t * 0.6) * 0.03) } end
	IDLE.porrim_ready = function(t) return { RightShoulder = A(1.1, 0, 0.3), RightElbow = A(0.4, 0, 0), LeftShoulder = A(0.3, 0, -0.4), LeftElbow = A(1.2, 0, 0), Waist = A(0, -0.4, 0), Neck = A(-0.1, 0.3, 0) } end

	P.porrim_pass = clip({ 0.16, squat({ RightShoulder = A(0.5, 0, 1.0), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.7, 0, 0.7), LeftElbow = A(0.5, 0, 0), Waist = A(0.05, -0.9, 0), Neck = A(-0.05, 0.75, 0) }, 0.15, -0.25) }, -- two hands on it, eyes where it is going
		{ 0.4, squat({ RightShoulder = A(0.5, 0, -0.2), RightElbow = A(0, 0, 0), LeftShoulder = A(0.8, 0, 0.1), LeftElbow = A(0.3, 0, 0), Waist = A(-0.12, 1.15, 0), Neck = A(0, -0.8, 0) }, 0.22, 0.35) },
		{ 0.76, squat({ RightShoulder = A(0.45, 0, -0.2), LeftShoulder = A(0.75, 0, 0.1), LeftElbow = A(0.3, 0, 0), Waist = A(-0.1, 1.2, 0), Neck = A(-0.05, -0.85, 0) }, 0.18, 0.3) })
	P.porrim_pass2 = clip({ 0.16, squat({ RightShoulder = A(0.45, 0, -0.2), LeftShoulder = A(0.75, 0, 0.1), LeftElbow = A(0.4, 0, 0), Waist = A(0.05, 1.2, 0), Neck = A(-0.05, -0.75, 0) }, 0.15, 0.25) },
		{ 0.4, squat({ RightShoulder = A(0.5, 0, 0.45), RightElbow = A(0, 0, 0), LeftShoulder = A(0.8, 0, 0.8), LeftElbow = A(0.4, 0, 0), Waist = A(-0.12, -1.0, 0), Neck = A(0, 0.7, 0) }, 0.22, -0.35) },
		{ 0.76, squat({ RightShoulder = A(0.45, 0, 0.5), LeftShoulder = A(0.7, 0, 0.8), LeftElbow = A(0.5, 0, 0), Waist = A(-0.1, -1.05, 0), Neck = A(-0.05, 0.75, 0) }, 0.18, -0.3) })
	P.porrim_turn = clip({ 0.12, squat({ RightShoulder = A(0.5, 0, 0.9), LeftShoulder = A(0.7, 0, 0.7), LeftElbow = A(0.5, 0, 0), Waist = A(0, -0.6, 0) }, 0.2, 0.2) },
		spinKeys(0.16, 0.6, 1, 0.15, { RightShoulder = A(0.5, 0, 0.5), LeftShoulder = A(0.8, 0, 0.5), LeftElbow = A(0.3, 0, 0), Neck = A(-0.1, 0.2, 0) }), -- one turn, skirts out
		{ 0.8, squat({ RightShoulder = A(0.45, 0, 0.3), LeftShoulder = A(0.7, 0, 0.6), LeftElbow = A(0.5, 0, 0), Waist = A(-0.1, -0.2, 0), Neck = A(-0.1, 0.15, 0) }, 0.2, 0.25) })
	P.porrim_light = clip({ 0.3, { RightShoulder = A(0.3, 0, -0.2), RightElbow = A(0.4, 0, 0), LeftShoulder = A(1.3, 0, 0.6), LeftElbow = A(1.6, 0, 0), Neck = A(0.35, 0, 0), Waist = A(-0.1, 0, 0) } }, -- head down, a hand at her collar
		{ 0.46, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(0.5, 0, 1.3), RightElbow = A(0, 0, 0), LeftShoulder = A(1.2, 0, -1.5), LeftElbow = A(0.1, 0, 0), Neck = A(-0.3, 0, 0), Waist = A(0.15, 0, 0) } },
		{ 0.85, { Root = CFrame.new(0, 0.15, 0), RightShoulder = A(0.45, 0, 1.2), LeftShoulder = A(1.1, 0, -1.4), Neck = A(-0.25, 0, 0), Waist = A(0.12, 0, 0) } })
	for _, name in { "porrim_pass", "porrim_pass2", "porrim_turn", "porrim_light" } do Poses.solo[P[name]] = true end

	local lamp = {} -- [her] = the glow that is on
	local function glow(char, dur) -- she comes on like a lamp: her outline and her skin, and the light she throws
		local root = rootOf(char)
		if lamp[char] then lamp[char]:Destroy() end
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency, h.DepthMode = hex("EFFFF4"), hex(MINTP), 0.6, 0, Enum.HighlightDepthMode.Occluded
		h.Adornee, h.Parent = char, char
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = hex("D8FFE8"), 13, 0.7
		l.Parent = root
		lamp[char] = h
		every(dur, function(t)
			if lamp[char] ~= h or not root.Parent then return false end
			local fade = math.clamp((dur - t) / 0.5, 0, 1)
			h.FillTransparency = 1 - (0.42 + math.sin(t * 5) * 0.08) * fade
			h.OutlineTransparency, l.Brightness = 1 - fade, 0.7 * fade
		end, function() h:Destroy() l:Destroy() if lamp[char] == h then lamp[char] = nil end end)
	end

	local function porrimSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "porrim_light", 0.7)
			snd(char, "ping", 0.15, 0.6)
			task.delay(d.over or 0.28, function()
				if not root.Parent then return end
				glow(char, 4)
				local feet = feetOf(root)
				ring(feet, 1, 10, MINTP, 0.6, 0.35)
				ring(feet + V(0, 0.2, 0), 1, 8, "FFFFFF", 0.25, 0.3)
				for i = 1, 12 do -- rays, straight out
					local a = i / 12 * TAU
					local way = V(math.cos(a), 0.12, math.sin(a))
					stroke(root.Position + way * 1.8, root.Position + way * (i % 2 == 0 and 9 or 6), i % 2 == 0 and "FFFFFF" or MINTP, 0.4, 0.3, 0.1)
				end
				api().flash(root.Position, "D8FFE8", 8)
				snd(char, "ping", 0.35, 0.9)
				snd(char, "whoosh", 0.2, 1.6)
				if mine(char) then api().shake(0.14, 0.12) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "porrim_turn" or combo == 2 and "porrim_pass2" or "porrim_pass", combo == 3 and 0.56 or 0.44)
		snd(char, "swoosh", 0.16, 0.8)
		snd(char, "slash", 0.1, 0.55)
		local main, thin = d.lit and "E8FFF2" or JADEP, d.lit and MINTP or "9FE0BF"
		task.delay(combo == 3 and 0.12 or 0.11, function()
			if not root.Parent then return end
			local o, s = flat(root), combo == 2 and -1 or 1
			local a0, a1 = s > 0 and 0.15 or -math.pi - 0.15, s > 0 and -math.pi - 0.15 or 0.15
			if combo == 3 then a0, a1 = -math.pi / 2 + math.pi, -math.pi / 2 - math.pi end
			local at = o * CF(0, 0.1, 0) * A(0, 0, combo == 3 and 0 or s * 0.06)
			arc(at, 6.6, a0, a1, main, 0.5, 0.05):fade(0.32)
			arc(at * CF(0, 0.25, 0), 7.1, a0, a1, thin, 0.14, 0.1):fade(0.36)
			for i = 0, 9 do -- the chain's teeth, all along the edge
				local a = a0 + (a1 - a0) * (i + 0.5) / 10
				local p = at * V(math.cos(a) * 6.8, 0, math.sin(a) * 6.8)
				stroke(p, p + (at.RightVector * math.cos(a - s * 0.5) - at.LookVector * math.sin(a - s * 0.5)) * 1.1, thin, 0.2, 0.22, 0, i * 0.01)
			end
		end)
	end
	local porrimAct = {
		mend = function(d, root) glint(root.Position + V((math.random() - 0.5) * 2, 1.5 + math.random(), (math.random() - 0.5) * 2), 0.9, MINTP, 0.4) end,
	}

	local porrimCast = {
		["Cutting Remark"] = function(char, root)
			pose(char, "porrim1", 0.55)
			task.delay(0.2, function()
				if not root.Parent then return end
				local o = flat(root)
				for i = -1, 1 do dotted((o * CF(i * 2, 4, -2)).Position, (o * CF(i * 2 + 1, -1, -8)).Position, i == 0 and MINTP or JADEP, 0.25, 0.45) end
				tattoo(o * CF(0, FEET + 0.1, -5) * A(-math.pi / 2, 0, 0), 9, 1)
				snd(char, "slash", 0.3, 0.75)
			end)
		end,
		["Rainbow Drinker"] = function(char, root)
			pose(char, "porrim_ult", 0.8)
			for i, c in PRISM do task.delay(i * 0.06, ghost, char, c, 0.5, 0.55) end -- a prism of her, every colour in turn
			ring(feetOf(root), 1, 8, PRISM[(os.time() % #PRISM) + 1], 0.35, 0.4)
			for i = 1, 7 do glint(root.Position + V((math.random() - 0.5) * 3, math.random() * 3, (math.random() - 0.5) * 3), 0.9, PRISM[i], 0.4, i * 0.05) end
			snd(char, "ping", 0.25, 0.8)
		end,
	}

	local function porrimUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "porrim_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(215, 255, 235), Saturation = -0.3, Contrast = 0.2 }, 0.4, 1.4, 0.4)
		snd(char, "bass", 0.3, 0.8)
		local feet = feetOf(root)
		-- tattoo bands drawn round her on the floor first, ring inside ring
		for k = 1, 3 do
			for i = 0, 5 do
				local a = i / 6 * TAU
				local r = 3 + k * 2.5
				local cf = CF(feet + V(math.cos(a) * r, 0.05, math.sin(a) * r)) * A(0, -a - math.pi / 2, 0) * A(-math.pi / 2, 0, 0)
				task.delay(0.1 + k * 0.15 + i * 0.02, tattoo, cf, r * 0.75, 1.6 - k * 0.15)
			end
		end
		-- then room: a sphere of space (three great circles) opens round her and keeps opening
		task.delay(0.8, function()
			if not root.Parent then return end
			local c = CF(root.Position)
			local rings = { hoop(c, 1, JADEP, 0.35, 0.1), hoop(c * A(math.pi / 2, 0, 0), 1, MINTP, 0.3, 0.1), hoop(c * A(0, 0, math.pi / 2), 1, JADEP, 0.35, 0.1) }
			every(1.2, function(t)
				local r = 1 + T.ease(t / 1.2) * 16
				local spin = A(0, t * 0.8, 0)
				rings[1]:set(c * spin, r) rings[2]:set(c * spin * A(math.pi / 2, 0, 0), r) rings[3]:set(c * spin * A(0, 0, math.pi / 2), r)
			end, function() for _, h in rings do h:fade(0.3) end end)
			for i = 1, 20 do glint(root.Position + V((math.random() - 0.5) * 20, math.random() * 8, (math.random() - 0.5) * 20), 0.8, i % 2 == 0 and MINTP or "FFFFFF", 0.6, 0.3 + math.random() * 0.6) end
		end)
		task.delay(1.6, function()
			if not root.Parent then return end
			ring(feet, 2, 20, MINTP, 0.8, 0.4)
			api().flash(root.Position + V(0, 1, 0), MINTP, 10)
			snd(char, "whoosh", 0.4, 0.6)
			snd(char, "ping", 0.3, 0.7, 0.05)
			if mine(char) then api().shake(0.35, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 6, -5), V(0, 8, -4), V(0, 14, -3), V(8, 10, -14), V(10, 8, -18) },
			{ V(0, 0, 0), V(0, 0, 0), V(0, 0, 0), V(0, 2, 0), V(0, 2, 0) }, 70)
	end
	add("porrim", { swing = porrimSwing, act = porrimAct, cast = porrimCast, ult = porrimUlt, page = { line = "[S] PORRIM: give +hem room.", hit = 1.6 } })
end
