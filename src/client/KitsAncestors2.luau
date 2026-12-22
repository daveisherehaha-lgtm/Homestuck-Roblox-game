--[[ The dancestors' own combat presentation, part two (loaded by client/Kits). Presentation only.

  Latula  - Knight of Mind. Rad: clean arcade style. Grind sparks along a rail, the board flipping, combo counters and
            scores lettered in the air. (Mituna's board glitches; Latula's lands every trick.)
  Aranea  - Sylph of Light. The storyteller: pages that flutter loose, lines of exposition, a hypnotic spiral of light,
            and a book that opens on A Better Ending. (Vriska throws dice and lettered eights; Aranea reads.)
  Kurloz  - Prince of Rage. Silence: the world goes grey, mime walls outlined in dashes, stitch marks, and a grin that
            hangs over the ones he has hold of. (Gamzee honks; Kurloz says nothing at all.)
  Horuss  - Page of Void. Machinery and steam: pistons that shoot out of a punch, rivets, white steam puffs, and a
            boiler that bursts in a ring of geysers. (Equius cracks the floor; Horuss vents.)
  Cronus  - Bard of Hope. A greaser with wands: music notes on a sine wave, cigarette smoke, a spotlight from above.
  Meenah  - Thief of Life. A pirate: gold coins shaken loose, rapid pokes, a whirlpool, and a crown at the end. ]]

local Poses = require(script.Parent.Poses)

return function(T, add)
	local V, CF, A, TAU, hex = T.V, T.CF, T.A, T.TAU, T.hex
	local arc, hoop, stroke, bit, fadeOut, ghost, every = T.arc, T.hoop, T.stroke, T.bit, T.fadeOut, T.ghost, T.every
	local snd, pose, flat, mine, rootOf, FEET, UPRIGHT = T.snd, T.pose, T.flat, T.mine, T.rootOf, T.FEET, T.UPRIGHT
	local P, IDLE, clip, squat, spinKeys = Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys
	local H = require(script.Parent.KitsHelp)(T)
	local api, feetOf, glint, ring, letter, filmUlt, ink, ball = H.api, H.feetOf, H.glint, H.ring, H.letter, H.filmUlt, H.ink, H.ball

	------------------------------------------------------------------ LATULA, Knight of Mind
	local TEALL, RAD, SPARKL, DECK = "008282", "FF5FB0", "FFE27A", "2A2A2A"

	local function sparks(at, dir, n)
		for i = 1, n do
			local to = at + (dir + V((math.random() - 0.5) * 1.2, math.random() * 0.8, (math.random() - 0.5) * 1.2)).Unit * (1.5 + math.random() * 2)
			stroke(at, to, i % 3 == 0 and "FFFFFF" or SPARKL, 0.06, 0.25, 0, i * 0.01)
		end
	end
	local function flipBoard(cf, life, flips) -- a clean kickflip: the deck turning end over end and landing level
		local deck = bit(V(0.9, 0.12, 2.6), cf, hex(DECK), 0, "SmoothPlastic")
		local grip = bit(V(0.92, 0.02, 2.62), cf * CF(0, 0.07, 0), hex(TEALL), 0)
		every(life, function(t)
			local k = t / life
			local c = cf * CF(0, math.sin(k * math.pi) * 1.4, 0) * A(0, 0, k * flips * TAU)
			deck.CFrame, grip.CFrame = c, c * CF(0, 0.07, 0)
		end, function() fadeOut(deck, 0.15) fadeOut(grip, 0.15) end)
	end

	P.latula1 = clip({ 0.12, { RightShoulder = A(1.4, 0, 1.3), RightElbow = A(0.3, 0, 0), Waist = A(0.05, -0.6, 0), Root = CFrame.new(0, 0.2, 0) } },
		{ 0.3, { RightShoulder = A(1.4, 0, -1.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.6, 0, -1.0), Waist = A(-0.1, 0.6, 0), Root = CFrame.new(0, 0.3, 0) } },
		{ 0.66, { RightShoulder = A(1.3, 0, -1.1), LeftShoulder = A(0.5, 0, -1.0), Waist = A(-0.05, 0.6, 0) } })
	P.latula3 = clip({ 0.12, squat({ RightShoulder = A(0.4, 0, 1.2), LeftShoulder = A(0.4, 0, -1.2) }, 0.5) },
		{ 0.35, { Root = CFrame.new(0, 2, 0), RightShoulder = A(0.4, 0, 1.5), LeftShoulder = A(0.4, 0, -1.5), RightKnee = A(-1.1, 0, 0), LeftKnee = A(-1.1, 0, 0), RightHip = A(0.7, 0, 0), LeftHip = A(0.7, 0, 0) } },
		{ 0.62, squat({ RightShoulder = A(0.6, 0, 1.3), LeftShoulder = A(0.6, 0, -1.3), Waist = A(-0.1, 0, 0) }, 0.35) })
	P.latula_ult = clip(spinKeys(0.05, 0.6, 2, 2.5, { RightShoulder = A(0.6, 0, 1.5), LeftShoulder = A(0.6, 0, -1.5), RightKnee = A(-1.0, 0, 0), LeftKnee = A(-1.0, 0, 0), RightHip = A(0.6, 0, 0), LeftHip = A(0.6, 0, 0) }),
		{ 0.7, squat({ RightShoulder = A(2.9, 0, 0.3), LeftShoulder = A(0.4, 0, -1.2), Neck = A(-0.2, 0, 0) }, 0.4) }, -- landed, horns up
		{ 0.95, squat({ RightShoulder = A(2.8, 0, 0.3), LeftShoulder = A(0.4, 0, -1.2) }, 0.35) })
	IDLE.latula = function(t) return { Root = CFrame.new(0, math.abs(math.sin(t * 2)) * 0.06, 0), Waist = A(0, math.sin(t * 1) * 0.12, 0), Neck = A(0, math.sin(t * 2) * 0.1, 0), RightShoulder = A(0.2, 0, 0.3), LeftShoulder = A(0.2, 0, -0.3) } end
	IDLE.latula_ready = function(t) return squat({ RightShoulder = A(0.5, 0, 1.0), LeftShoulder = A(0.5, 0, -1.0), Waist = A(0, 0.6, 0), Neck = A(0, -0.5, 0) }, 0.35 + math.sin(t * 3) * 0.04, 0.4) end

	P.latula2 = clip({ 0.12, { RightShoulder = A(1.4, 0, -1.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.6, 0, -1.0), Waist = A(0.05, 0.6, 0), Root = CFrame.new(0, 0.2, 0) } },
		{ 0.3, { RightShoulder = A(1.4, 0, 1.3), RightElbow = A(0, 0, 0), LeftShoulder = A(0.8, 0, 0.5), Waist = A(-0.1, -0.7, 0), Neck = A(0, 0.5, 0), Root = CFrame.new(0, 0.3, 0) } },
		{ 0.66, { RightShoulder = A(1.3, 0, 1.35), LeftShoulder = A(0.7, 0, 0.5), Waist = A(-0.05, -0.7, 0), Neck = A(0, 0.5, 0) } })
	P.latula_ride = clip({ 0.1, squat({ RightShoulder = A(0.5, 0, 1.3), LeftShoulder = A(0.5, 0, -1.3), Waist = A(-0.1, 1.0, 0), Neck = A(0, -0.9, 0) }, 0.65, 0.45) }, -- sideways on, low, arms out
		{ 0.5, squat({ RightShoulder = A(0.3, 0, 1.5), LeftShoulder = A(0.7, 0, -1.4), Waist = A(-0.25, 1.0, -0.1), Neck = A(0.1, -0.9, 0) }, 0.75, 0.45) },
		{ 0.64, squat({ RightShoulder = A(2.8, 0, 0.4), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.4, 0, -1.2), Waist = A(0.05, 0.5, 0), Neck = A(-0.15, -0.4, 0.1) }, 0.4, 0.3) }, -- one fist up at the far end
		{ 0.88, squat({ RightShoulder = A(2.7, 0, 0.4), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.4, 0, -1.2), Waist = A(0.05, 0.5, 0), Neck = A(-0.15, -0.4, -0.1) }, 0.35, 0.3) })
	Poses.solo[P.latula_ride] = true

	local function deck(dur, at) -- her own board, wherever at(t) puts it (Mituna's is the yellow one)
		local list = { { bit(V(1.12, 0.14, 3.0), CF(), hex("0A0A0A"), 0, "SmoothPlastic"), CF(0, -0.03, 0) }, { bit(V(1, 0.18, 2.86), CF(), hex("E0343F"), 0, "SmoothPlastic"), CF() },
			{ bit(V(1.02, 0.03, 2.4), CF(), hex("1A1A1A"), 0, "SmoothPlastic"), CF(0, 0.1, 0) } }
		for z = -1, 1, 2 do table.insert(list, { bit(V(1.0, 0.26, 0.26), CF(), hex("F2F2F2"), 0, "SmoothPlastic"), CF(0, -0.22, z * 0.95) }) end
		every(dur, function(t) local cf = at(t) for _, p in list do p[1].CFrame = cf * p[2] end end, function() for _, p in list do p[1]:Destroy() end end)
	end
	local riding = {}
	local function off(char, dur) -- the board is under her or in the air, so it isn't in her hand
		local me = {}
		riding[char] = me
		H.hold(char, false)
		task.delay(dur, function() if riding[char] == me then riding[char] = nil if char.Parent then H.hold(char, true) end end end)
	end

	local function latulaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local n = d.n or 0
		if d.heavy then
			local dur = d.over + 0.22
			pose(char, "latula_ride", dur + 0.12)
			off(char, dur)
			deck(dur, function(t)
				local k = math.clamp((t - d.over) / 0.2, 0, 1)
				return flat(root) * CF(0, FEET + 0.25 + math.sin(k * math.pi) * 1.6, 0) * A(0, 0, k * TAU) -- a flip to finish
			end)
			snd(char, "kerplunk", 0.2, 1.7)
			local from = feetOf(root) + V(0, 0.15, 0)
			for i = 1, 7 do task.delay(d.over * i / 8, function() if root.Parent then sparks(feetOf(root) + V(0, 0.2, 0), -d.dir + V(0, 0.3, 0), 3) end end) end
			task.delay(d.over, function()
				if not root.Parent then return end
				local to = feetOf(root) + V(0, 0.15, 0)
				stroke(from, to, "FFFFFF", 0.14, 0.7, 0)
				stroke(from + V(0, 0.05, 0), to + V(0, 0.05, 0), TEALL, 0.5, 0.5, 0.2)
				ring(to, 0.5, 4, TEALL, 0.4, 0.3)
				letter(root.Position + V(0, 4.4, 0), n >= 4 and "S1CK!!!" or n > 0 and "R4D!!" or "R4D", RAD, 3.5 + n * 0.5, 0.5, -10)
				if mine(char) then api().shake(0.12 + n * 0.03, 0.1) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "latula3" or combo == 2 and "latula2" or "latula1", combo == 3 and 0.48 or 0.34)
		snd(char, "swoosh", 0.15, 1.3 + n * 0.08)
		if combo == 3 then -- a kickflip, into somebody
			off(char, 0.34)
			local o = flat(root)
			deck(0.34, function(t)
				local k = t / 0.34
				return flat(root) * CF(0, FEET + 0.6 + math.sin(k * math.pi) * 3, -1.2 - math.sin(k * math.pi) * 3.4) * A(math.sin(k * math.pi) * 0.5, 0, k * TAU * 2)
			end)
			task.delay(0.15, function()
				if not root.Parent then return end
				arc(o * CF(0, 1, -1), 4.6, -0.2, -math.pi + 0.2, RAD, 0.4, 0.1):fade(0.25)
				sparks((flat(root) * CF(0, 0.8, -5)).Position, V(0, 1, 0), 8)
				snd(char, "kerplunk", 0.22, 1.3)
			end)
			return
		end
		task.delay(0.08, function()
			if not root.Parent then return end
			local o, s = flat(root), combo == 2 and -1 or 1
			local a0, a1 = s > 0 and -0.2 or -math.pi + 0.2, s > 0 and -math.pi + 0.2 or -0.2
			arc(o * CF(0, 1, 0) * A(0, 0, s * 0.2), 4.6, a0, a1, TEALL, 0.42 + n * 0.06, 0.1):fade(0.22)
			for i = 1, math.max(1, n) do arc(o * CF(0, 1.05, 0) * A(0, 0, s * 0.2), 4.7 + i * 0.32, a0, a1, i % 2 == 0 and SPARKL or RAD, 0.12, 0.1):fade(0.25, i * 0.015) end -- a line more for each point
		end)
	end
	local latulaAct = {
		score = function(d, root)
			letter(root.Position + V(0, 4.4, 0), "x" .. d.n, d.n >= 4 and RAD or SPARKL, 2.4 + d.n * 0.45, 0.6, 8)
			snd(d.char, "ping", 0.18, 1 + d.n * 0.18)
		end,
		bail = function(d, root)
			letter(root.Position + V(0, 4.2, 0), "B41L", "9AA0A8", 2.8, 0.5, -14)
			snd(d.char, "tick", 0.25, 0.5)
		end,
		pass = function(d)
			sparks(d.pos + V(0, -1, 0), V(0, 1, 0), 6)
			ring(d.pos, 0.5, 2.6, RAD, 0.3, 0.2)
			snd(d.char, "collide", 0.2, 1.4)
		end,
	}

	local latulaCast = {
		["Grindtime"] = function(char, root)
			pose(char, "latula3", 0.5)
			local from = feetOf(root)
			task.delay(0.28, function()
				if not root.Parent then return end
				local to = feetOf(root)
				stroke(from + V(0, 0.25, 0), to + V(0, 0.25, 0), "C8C8D0", 0.18, 0.8, 0) -- the rail
				for i = 1, 8 do sparks(from:Lerp(to, i / 8) + V(0, 0.3, 0), V(0, 1, 0) - (to - from).Unit, 3) end
				flipBoard(CFrame.lookAt(to, to + (to - from)) * CF(0, 0.1, 0), 0.3, 0)
				snd(char, "kerplunk", 0.25, 1.4)
			end)
		end,
		["Combo Meter"] = function(char, root)
			pose(char, "latula_ult", 0.6)
			for i = 1, 4 do task.delay(i * 0.1, letter, root.Position + V((i - 2.5) * 1.4, 3.5 + i * 0.3, 0), "x" .. (i * 2), i % 2 == 0 and RAD or SPARKL, 2 + i * 0.3, 0.5, i * 5 - 10) end
			ring(feetOf(root), 1, 7, RAD, 0.35, 0.4)
			snd(char, "ping", 0.25, 1.4)
		end,
	}

	local function latulaUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "latula_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(215, 255, 250), Saturation = 0.25, Contrast = 0.15 }, 0.3, 1.5, 0.4)
		snd(char, "spring", 0.3, 1.3)
		local feet = feetOf(root)
		flipBoard(o * CF(0, -2.4, 0), 1.4, 3)
		-- a grind circuit drawn round the floor, sparking all the way, scores popping off it
		for i = 0, 15 do
			task.delay(0.2 + i * 0.08, function()
				if not root.Parent then return end
				local a0, a1 = i / 16 * TAU, (i + 1) / 16 * TAU
				local p0, p1 = feet + V(math.cos(a0) * 9, 0.3, math.sin(a0) * 9), feet + V(math.cos(a1) * 9, 0.3, math.sin(a1) * 9)
				stroke(p0, p1, TEALL, 0.3, 1.4 - i * 0.05, 0)
				sparks(p1, V(0, 1, 0), 4)
				if i % 4 == 0 then letter(p1 + V(0, 2.5, 0), "+" .. (i + 1) * 100, i % 8 == 0 and RAD or SPARKL, 3, 0.6, math.random(-12, 12)) end
				snd(char, "tick", 0.1, 1.2 + i * 0.04)
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			letter(root.Position + V(0, 7, 0), "H1GH SC0R3!!", RAD, 16, 0.9, -6)
			for i = 0, 2 do task.delay(i * 0.08, ring, feet, 1, 14 + i * 4, i == 1 and RAD or TEALL, 0.6, 0.4) end
			sparks(feet + V(0, 0.5, 0), V(0, 1, 0), 30)
			api().flash(root.Position + V(0, 1, 0), RAD, 10)
			snd(char, "thunder", 0.25, 1.5)
			snd(char, "ping", 0.35, 1.2)
			if mine(char) then api().shake(0.35, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 0.6, -6), V(4, 0.8, -6), V(8, 3, 0), V(0, 16, 10), V(0, 18, 12) },
			{ V(0, 2, 0), V(0, 3, 0), V(0, 2, 0), V(0, 0, 0), V(0, 0, 0) }, 70)
	end
	add("latula", { swing = latulaSwing, act = latulaAct, cast = latulaCast, ult = latulaUlt, page = { line = "[S] L4TUL4: GR1NDT1M3!!", hit = 1.6 } })

	------------------------------------------------------------------ ARANEA, Sylph of Light
	local CERUA, PAGE, GOLDA, SKY = "005682", "F6EFDA", "FFC94A", "8FD8FF"

	local function pages(at, n, spread, rise) -- loose pages: flat cream sheets that tumble up and away
		for i = 1, n do
			local p = bit(V(0.8, 0.02, 1.1), CF(at + V((math.random() - 0.5) * spread, math.random(), (math.random() - 0.5) * spread)) * A(math.random() * 6, math.random() * 6, 0), hex(PAGE), 0, "SmoothPlastic")
			local line = bit(V(0.55, 0.025, 0.06), p.CFrame * CF(0, 0.01, -0.2), hex("7A7A8A"), 0, "SmoothPlastic")
			local to = p.CFrame * CF((math.random() - 0.5) * 3, rise + math.random() * 2, (math.random() - 0.5) * 3) * A(math.random() * 3, 0, math.random() * 3)
			fadeOut(p, 0.9 + math.random() * 0.5, { CFrame = to })
			fadeOut(line, 0.9, { CFrame = to * CF(0, 0.01, -0.2) })
		end
	end
	local function spiral(cf, r, turns, color, dur) -- a hypnotic spiral of light, in cf's facing plane
		local n, prev = math.floor(turns * 16), nil
		for i = 0, n do
			local k = i / n
			local a = k * turns * TAU
			local p = (cf * CF(math.cos(a) * r * k, math.sin(a) * r * k, 0)).Position
			if prev then stroke(prev, p, color, 0.12, dur, 0.05, k * 0.2) end
			prev = p
		end
	end

	P.aranea1 = clip({ 0.15, { RightShoulder = A(1.1, 0, 0.9), RightElbow = A(0.8, 0, 0), Neck = A(0, -0.2, 0) } }, -- a lecturer's open hand
		{ 0.35, { RightShoulder = A(1.4, 0, -0.5), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.4, 0, -0.2), Waist = A(-0.05, 0.3, 0), Neck = A(0, 0.15, 0) } },
		{ 0.7, { RightShoulder = A(1.3, 0, -0.5), Waist = A(-0.05, 0.3, 0) } })
	P.aranea_ult = clip({ 0.3, { RightShoulder = A(1.2, 0, 0.3), RightElbow = A(1.2, 0, 0), LeftShoulder = A(1.2, 0, -0.3), LeftElbow = A(1.2, 0, 0), Neck = A(0.3, 0, 0) } }, -- holding a book
		{ 0.62, { RightShoulder = A(1.5, 0, 1.0), LeftShoulder = A(1.5, 0, -1.0), Neck = A(-0.2, 0, 0), Root = CFrame.new(0, 0.5, 0) } },
		{ 0.95, { RightShoulder = A(1.4, 0, 1.0), LeftShoulder = A(1.4, 0, -1.0), Root = CFrame.new(0, 0.3, 0) } })
	IDLE.aranea = function(t) return { RightShoulder = A(0.35, 0, -0.3), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.2, 0, 0.1), Neck = A(0.05, math.sin(t * 0.7) * 0.15, math.sin(t * 0.5) * 0.05), Waist = A(0, 0, 0) } end
	IDLE.aranea_ready = function(t) return { RightShoulder = A(1.0, 0, 0.5), RightElbow = A(0.6 + math.sin(t * 1.8) * 0.1, 0, 0), LeftShoulder = A(0.4, 0, -0.4), LeftElbow = A(1.2, 0, 0), Neck = A(0, 0.2, 0), Root = CFrame.new(0, math.sin(t * 1.5) * 0.04, 0) } end

	P.aranea_point = clip({ 0.18, { RightShoulder = A(1.5, 0, 0.5), RightElbow = A(1.7, 0, 0), LeftShoulder = A(0.3, 0, 0.3), LeftElbow = A(1.5, 0, 0), Waist = A(0.05, -0.3, 0), Neck = A(0.05, 0.2, -0.08) } }, -- a hand to her brow, and out
		{ 0.38, { RightShoulder = A(1.6, 0, -0.05), RightElbow = A(0, 0, 0), LeftShoulder = A(0.3, 0, 0.3), LeftElbow = A(1.5, 0, 0), Waist = A(-0.08, 0.35, 0), Neck = A(0.05, -0.3, 0.08) } },
		{ 0.74, { RightShoulder = A(1.5, 0, -0.05), LeftShoulder = A(0.3, 0, 0.3), LeftElbow = A(1.5, 0, 0), Waist = A(-0.05, 0.35, 0), Neck = A(0.05, -0.3, 0.08) } })
	P.aranea_point2 = clip({ 0.18, { LeftShoulder = A(1.5, 0, -0.5), LeftElbow = A(1.7, 0, 0), RightShoulder = A(0.3, 0, 0.1), Waist = A(0.05, 0.3, 0), Neck = A(0.05, -0.2, 0.08) } },
		{ 0.38, { LeftShoulder = A(1.6, 0, 0.05), LeftElbow = A(0, 0, 0), RightShoulder = A(0.2, 0, 0.15), Waist = A(-0.08, -0.35, 0), Neck = A(0.05, 0.3, -0.08) } },
		{ 0.74, { LeftShoulder = A(1.5, 0, 0.05), RightShoulder = A(0.2, 0, 0.15), Waist = A(-0.05, -0.35, 0), Neck = A(0.05, 0.3, -0.08) } })
	P.aranea_strings = clip({ 0.34, { RightShoulder = A(2.2, 0, 0.5), RightElbow = A(0.9, 0, 0), LeftShoulder = A(2.2, 0, -0.5), LeftElbow = A(0.9, 0, 0), Neck = A(0.15, 0, 0), Root = CFrame.new(0, 0.3, 0) } }, -- hands up, working something that isn't there
		{ 0.5, { RightShoulder = A(1.5, 0, 0.9), RightElbow = A(0.4, 0, 0), LeftShoulder = A(2.5, 0, -0.2), LeftElbow = A(0.6, 0, 0), Waist = A(-0.05, 0.3, 0), Neck = A(0.1, -0.2, 0.1), Root = CFrame.new(0, 0.5, 0) } },
		{ 0.68, { RightShoulder = A(2.5, 0, 0.2), RightElbow = A(0.6, 0, 0), LeftShoulder = A(1.5, 0, -0.9), LeftElbow = A(0.4, 0, 0), Waist = A(-0.05, -0.3, 0), Neck = A(0.1, 0.2, -0.1), Root = CFrame.new(0, 0.5, 0) } },
		{ 0.88, { RightShoulder = A(1.6, 0, 0.8), LeftShoulder = A(1.6, 0, -0.8), Neck = A(-0.1, 0, 0), Root = CFrame.new(0, 0.2, 0) } })
	for _, name in { "aranea_point", "aranea_point2", "aranea_strings" } do Poses.solo[P[name]] = true end

	local function eye(cf, w, color, dur) -- the eye she reads people with: two lids and an iris of eight points
		arc(cf * CF(0, -w * 0.55, 0) * UPRIGHT, w * 0.8, -math.pi * 0.22, -math.pi * 0.78, color, 0.14, 0.05):fade(dur)
		arc(cf * CF(0, w * 0.55, 0) * UPRIGHT, w * 0.8, math.pi * 0.22, math.pi * 0.78, color, 0.14, 0.05):fade(dur)
		for i = 0, 7 do local a = i / 8 * TAU stroke((cf * CF(math.cos(a) * w * 0.05, math.sin(a) * w * 0.05, 0)).Position, (cf * CF(math.cos(a) * w * 0.2, math.sin(a) * w * 0.2, 0)).Position, GOLDA, 0.12, dur, 0) end
	end
	local function araneaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "aranea_strings", 0.95)
			snd(char, "ping", 0.25, 0.6)
			spiral(flat(root) * CF(0, 2, -2.2), 1.7, 2, SKY, 0.4)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			if r then spiral(CFrame.lookAt(r.Position + V(0, 4.5, 0), workspace.CurrentCamera.CFrame.Position), 1.6, 2, GOLDA, 0.5) end
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 2 and "aranea_point2" or combo == 3 and "aranea_strings" or "aranea_point", combo == 3 and 0.5 or 0.4)
		snd(char, "ping", 0.1, 1.5 + combo * 0.1)
		task.delay(0.09, function()
			if not root.Parent then return end
			local o = flat(root)
			local from, far = o * CF(combo == 2 and -0.3 or 0.3, 1.1, -2.4), (d.len or 17) - 2.4
			for i = 0, combo == 3 and 1 or 0 do -- a sentence of light: a line with words hung on it
				local y = combo == 3 and (i - 0.5) * 0.9 or 0
				local a, b = (from * CF(0, y, 0)).Position, (from * CF(0, y, -far)).Position
				stroke(a, b, SKY, 0.32, 0.22, 0.1)
				stroke(a, b, "FFFFFF", 0.1, 0.2, 0)
				for k = 1, 8 do
					local p = a:Lerp(b, k / 8.5)
					stroke(p + V(0, 0.4 + (k % 3) * 0.16, 0), p - V(0, 0.3, 0), k % 4 == 0 and GOLDA or SKY, 0.12, 0.26, 0, k * 0.008)
				end
			end
			if combo == 3 then pages(from.Position, 3, 1.5, 2) end
		end)
	end
	local open = {} -- [whoever is being read] = their faults, hung round them
	local araneaAct = {
		fault = function(d, root)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			if not r then return end
			local s = open[r]
			local me = d.char
			if d.broken then
				if s then s.n = 0 end
				local at = d.pos
				for i = 1, 8 do -- eight ways at once
					local a = i / 8 * TAU + 0.2
					local way = V(math.cos(a), math.sin(i * 2.1) * 0.5, math.sin(a))
					local mid = at + way * 2.4 + V(0, math.sin(i * 3) * 0.7, 0)
					stroke(at, mid, "FFFFFF", 0.42, 0.3, 0)
					stroke(mid, at + way * 5.2, GOLDA, 0.3, 0.34, 0, 0.03)
				end
				letter(at + V(0, 5, 0), "8R8K!!!!!!!!", SKY, 6.5, 0.7, -6)
				ring(V(at.X, feetOf(root).Y, at.Z), 0.5, 5, GOLDA, 0.5, 0.3)
				api().flash(at, SKY, 7)
				snd(me, "collide", 0.35, 1.5)
				snd(me, "ping", 0.35, 1.8)
				if mine(me) then api().shake(0.28, 0.18) api().punch(3) end
				return
			end
			if s then s.n, s.untilT = d.n, os.clock() + d.dur return end
			s = { n = d.n, untilT = os.clock() + d.dur }
			open[r] = s
			local marks = {}
			for i = 1, 8 do marks[i] = bit(V(0.16, 1.1, 0.16), r.CFrame, hex(i == 8 and "FFFFFF" or GOLDA), 1) end
			every(60, function(t)
				if s.n == 0 or os.clock() > s.untilT or not r.Parent then return false end
				for i, m in marks do
					local a = i / 8 * TAU + t * 0.9
					m.Transparency = i <= s.n and 0 or 0.88
					m.CFrame = CF(r.Position + V(math.cos(a) * 2.5, 0.8 + math.sin(t * 2 + i) * 0.15, math.sin(a) * 2.5)) * A(0, -a, (i % 2 == 0 and 0.5 or -0.5))
				end
			end, function() for _, m in marks do fadeOut(m, 0.12) end if open[r] == s then open[r] = nil end end)
		end,
		puppet = function(d, root)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			if not r then return end
			eye(CFrame.lookAt(r.Position + V(0, 5, 0), workspace.CurrentCamera.CFrame.Position), 3, SKY, 0.6)
			every(0.35, function(t) -- strings, from her fingers to them
				if t % 0.06 > 0.03 or not (r.Parent and root.Parent) then return end
				for i = -1, 1, 2 do stroke((flat(root) * CF(i * 1.2, 2.4, -1)).Position, r.Position + V(i * 0.9, 2, 0), GOLDA, 0.08, 0.1, 0) end
			end)
			task.delay(0.22, function()
				if not r.Parent then return end
				local at = r.Position
				arc(CF(at), 5, 0, TAU, SKY, 0.5, 0.05):fade(0.3)
				ring(V(at.X, feetOf(root).Y, at.Z), 1, 7, CERUA, 0.4, 0.3)
				snd(d.char, "collide", 0.3, 0.9)
				if mine(d.char) then api().shake(0.18, 0.12) end
			end)
		end,
	}

	local araneaCast = {
		["Exposition"] = function(char, root)
			pose(char, "aranea1", 0.6)
			local at = (flat(root) * CF(0, 4, -9)).Position
			local cf = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
			local sheet = bit(V(3.2, 2.2, 0.05), cf, hex(PAGE), 0.05, "SmoothPlastic") -- a page of exposition hung over them
			for i = 1, 5 do
				local line = bit(V(2.6 - (i == 5 and 1 or 0), 0.12, 0.06), cf * CF(-(i == 5 and 0.5 or 0), 0.8 - i * 0.35, -0.03), hex("5A5A6A"), 0, "SmoothPlastic")
				task.delay(1.0, fadeOut, line, 0.2)
			end
			task.delay(1.0, fadeOut, sheet, 0.2)
			letter(at + V(0, 2, 0), "!", GOLDA, 2.5, 1.0)
			snd(char, "ping", 0.2, 1.4)
		end,
		["Gentle Suggestion"] = function(char, root)
			pose(char, "aranea1", 0.6)
			local o = flat(root)
			spiral(o * CF(0, 2.5, -7), 3, 3, SKY, 0.9)
			spiral(o * CF(0, 2.5, -7.05) * A(0, 0, math.pi), 3, 3, GOLDA, 0.9)
			snd(char, "ping", 0.2, 0.7)
		end,
	}

	local function araneaUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "aranea_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 245, 220), Brightness = 0.06, Saturation = -0.1 }, 0.4, 1.5, 0.4)
		snd(char, "ping", 0.3, 0.8)
		-- a great book opens in front of her: two covers hinge open, and the pages lift out
		local spine = o * CF(0, 3, -3)
		local covers = {}
		for s = -1, 1, 2 do covers[s] = { bit(V(3, 0.15, 4), spine, hex(CERUA), 0, "SmoothPlastic"), bit(V(2.8, 0.1, 3.8), spine, hex(PAGE), 0, "SmoothPlastic") } end
		every(1.2, function(t)
			local k = T.ease(t / 1.2)
			for s, c in covers do
				local hinge = spine * A(0, 0, s * (math.pi / 2 - k * math.pi * 0.45)) * A(math.pi / 2, 0, 0)
				c[1].CFrame = hinge * CF(s * 1.5, 0, 0)
				c[2].CFrame = hinge * CF(s * 1.45, 0.12, 0)
			end
		end)
		task.delay(0.9, function() if root.Parent then pages(spine.Position, 18, 2, 6) end end)
		task.delay(1.6, function()
			if not root.Parent then return end
			for _, c in covers do fadeOut(c[1], 0.5) fadeOut(c[2], 0.5) end
			local feet = feetOf(root)
			for i = 1, 12 do local a = i / 12 * TAU stroke(spine.Position, spine.Position + V(math.cos(a) * 14, 6, math.sin(a) * 14), GOLDA, 0.35, 0.5, 0.1, i * 0.01) end
			ring(feet, 1, 18, GOLDA, 0.7, 0.45)
			ring(feet + V(0, 0.2, 0), 1, 14, SKY, 0.4, 0.5)
			letter(spine.Position + V(0, 4, 0), "A 8ETTER ENDING", GOLDA, 16, 0.9, -4)
			api().flash(spine.Position, GOLDA, 10)
			snd(char, "ping", 0.35, 1.1)
			snd(char, "thunder", 0.2, 1.6, 0.05)
			if mine(char) then api().shake(0.25, 0.25) end
		end)
		filmUlt(root, DUR, o, { V(2, 3, -8), V(1.5, 3.4, -8.5), V(0, 5, -10), V(6, 9, -16), V(8, 10, -18) },
			{ V(0, 3, -3), V(0, 3, -3), V(0, 3, -3), V(0, 2, -2), V(0, 2, 0) }, 60)
	end
	add("aranea", { swing = araneaSwing, act = araneaAct, cast = araneaCast, ult = araneaUlt, page = { line = "[S] ARANEA: Let me tell you a story, 8riefly.", hit = 1.6 } })

	------------------------------------------------------------------ KURLOZ, Prince of Rage
	local INDIGOK, MIME, STITCH, GRIN = "2B0057", "F4F4F4", "8A2BE2", "B14CFF"

	local function stitches(a, b, n, color, dur) -- a line with stitches crossed over it
		stroke(a, b, color, 0.1, dur, 0.1)
		local side = (b - a).Unit:Cross(V(0, 1, 0))
		if side.Magnitude < 0.1 then side = V(1, 0, 0) end
		side = side.Unit * 0.25
		for i = 1, n do
			local p = a:Lerp(b, i / (n + 1))
			stroke(p - side + V(0, 0.2, 0), p + side - V(0, 0.2, 0), color, 0.08, dur, 0.1, i * 0.02)
		end
	end
	local function wall(cf, w, h, dur) -- a mime's invisible wall: only its outline, in dashes
		local corners = { cf * V(-w / 2, -h / 2, 0), cf * V(w / 2, -h / 2, 0), cf * V(w / 2, h / 2, 0), cf * V(-w / 2, h / 2, 0) }
		for i = 1, 4 do
			local a, b = corners[i], corners[i % 4 + 1]
			local n = math.floor((b - a).Magnitude / 0.6)
			for k = 0, n - 1, 2 do stroke(a:Lerp(b, k / n), a:Lerp(b, (k + 1) / n), MIME, 0.12, dur, 0.1, (i - 1) * 0.04) end
		end
	end
	local function grin(cf, s, dur) -- a wide grin hanging in the air, and two eyes above it
		arc(cf * UPRIGHT, s, -0.4, -math.pi + 0.4, GRIN, s * 0.12, 0.05):fade(dur)
		for side = -1, 1, 2 do hoop(cf * CF(side * s * 0.45, s * 0.75, 0) * UPRIGHT, s * 0.15, GRIN, s * 0.08, 0.05):fade(dur) end
	end

	P.kurloz1 = clip({ 0.2, { RightShoulder = A(2.6, 0, 0.2), RightElbow = A(0.4, 0, 0), Neck = A(0.1, 0, 0) } },
		{ 0.4, { RightShoulder = A(0.9, 0, 0), RightElbow = A(0.1, 0, 0), Waist = A(-0.2, 0, 0) } },
		{ 0.75, { RightShoulder = A(0.8, 0, 0), Waist = A(-0.15, 0, 0) } })
	P.kurloz_mime = clip({ 0.2, { RightShoulder = A(1.6, 0, 0.2), RightElbow = A(0.4, 0, 0), LeftShoulder = A(1.6, 0, -0.2), LeftElbow = A(0.4, 0, 0), Neck = A(0, 0, 0.2) } },
		{ 0.5, { RightShoulder = A(1.6, 0, 0.3), RightElbow = A(0.3, 0, 0), LeftShoulder = A(1.65, 0, -0.3), LeftElbow = A(0.3, 0, 0), Neck = A(0, 0, -0.2) } },
		{ 0.8, { RightShoulder = A(1.5, 0, 0.3), LeftShoulder = A(1.5, 0, -0.3) } })
	P.kurloz_ult = clip({ 0.3, { RightShoulder = A(0.4, 0, 0.3), LeftShoulder = A(0.4, 0, -0.3), Neck = A(0.4, 0, 0) } }, -- head down
		{ 0.62, { Root = CFrame.new(0, 1.5, 0), RightShoulder = A(1.2, 0, 1.4), LeftShoulder = A(1.2, 0, -1.4), RightElbow = A(0.6, 0, 0), LeftElbow = A(0.6, 0, 0), Neck = A(-0.3, 0, 0) } },
		{ 0.95, { Root = CFrame.new(0, 1.2, 0), RightShoulder = A(1.1, 0, 1.4), LeftShoulder = A(1.1, 0, -1.4) } })
	IDLE.kurloz = function(t) return { Neck = A(0.15, 0, math.sin(t * 0.4) * 0.15), Waist = A(0, 0, 0), RightShoulder = A(0, 0, 0.1), LeftShoulder = A(0, 0, -0.1), Root = CFrame.new(0, 0.05 + math.sin(t * 0.8) * 0.05, 0) } end
	IDLE.kurloz_ready = function(t) return { RightShoulder = A(0.5, 0, 0.2), RightElbow = A(0.5, 0, 0), LeftShoulder = A(0.5, 0, -0.2), LeftElbow = A(0.5, 0, 0), Neck = A(0.25, 0, math.sin(t * 0.6) * 0.2) } end

	P.kurloz_push = clip({ 0.2, { RightShoulder = A(1.0, 0, 0.2), RightElbow = A(1.8, 0, 0), LeftShoulder = A(1.0, 0, -0.2), LeftElbow = A(1.8, 0, 0), Waist = A(0.15, 0, 0), Neck = A(0, 0, 0.2) } }, -- both palms to nothing at all, and it gives
		{ 0.42, squat({ RightShoulder = A(1.6, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(1.6, 0, -0.1), LeftElbow = A(0, 0, 0), Waist = A(-0.35, 0, 0), Neck = A(0.25, 0, -0.15) }, 0.35, 0.5) },
		{ 0.78, squat({ RightShoulder = A(1.55, 0, 0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(1.55, 0, -0.1), LeftElbow = A(0.1, 0, 0), Waist = A(-0.3, 0, 0), Neck = A(0.25, 0, -0.2) }, 0.3, 0.5) })
	P.kurloz_mallet = clip({ 0.24, { RightShoulder = A(2.9, 0, 0.1), RightElbow = A(0.7, 0, 0), LeftShoulder = A(2.9, 0, -0.1), LeftElbow = A(0.7, 0, 0), Waist = A(0.3, 0, 0), Neck = A(-0.1, 0, 0.15) } }, -- a hammer nobody can see
		{ 0.42, squat({ RightShoulder = A(0.8, 0, -0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.8, 0, 0.1), LeftElbow = A(0.1, 0, 0), Waist = A(-0.6, 0, 0), Neck = A(0.4, 0, 0) }, 0.45, 0.2) },
		{ 0.78, squat({ RightShoulder = A(0.7, 0, -0.1), LeftShoulder = A(0.7, 0, 0.1), Waist = A(-0.5, 0, 0), Neck = A(0.4, 0, -0.2) }, 0.4, 0.2) })
	P.kurloz_rope = clip({ 0.24, squat({ RightShoulder = A(1.6, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(1.4, 0, 0.1), LeftElbow = A(0.6, 0, 0), Waist = A(-0.25, 0.3, 0), Neck = A(0.1, -0.2, 0) }, 0.25, 0.5) },
		{ 0.44, squat({ RightShoulder = A(0.7, 0, 0.2), RightElbow = A(1.9, 0, 0), LeftShoulder = A(1.5, 0, 0), LeftElbow = A(0.1, 0, 0), Waist = A(0.25, -0.5, 0), Neck = A(0.1, 0.4, 0) }, 0.5, 0.5) },
		{ 0.66, squat({ RightShoulder = A(1.4, 0, 0), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.7, 0, -0.2), LeftElbow = A(1.9, 0, 0), Waist = A(0.25, 0.4, 0), Neck = A(0.1, -0.3, 0) }, 0.55, 0.5) }, -- hand over hand
		{ 0.85, squat({ RightShoulder = A(0.8, 0, 0.2), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.8, 0, -0.2), LeftElbow = A(1.6, 0, 0), Waist = A(0.2, 0, 0) }, 0.4, 0.4) })
	P.kurloz_scream = clip({ 0.18, { RightShoulder = A(1.6, 0, -0.45), RightElbow = A(2.1, 0, 0), LeftShoulder = A(1.6, 0, 0.45), LeftElbow = A(2.1, 0, 0), Neck = A(0.3, 0, 0), Waist = A(-0.1, 0, 0) } }, -- both hands to his mouth
		{ 0.46, squat({ RightShoulder = A(1.5, 0, -0.4), RightElbow = A(2.2, 0, 0), LeftShoulder = A(1.5, 0, 0.4), LeftElbow = A(2.2, 0, 0), Neck = A(0.5, 0, 0), Waist = A(-0.5, 0, 0) }, 0.5) },
		{ 0.54, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(0.6, 0, 1.7), RightElbow = A(0.5, 0, 0), LeftShoulder = A(0.6, 0, -1.7), LeftElbow = A(0.5, 0, 0), Neck = A(-0.55, 0, 0), Waist = A(0.4, 0, 0) } }, -- and off it
		{ 0.86, { Root = CFrame.new(0, 0.2, 0), RightShoulder = A(0.5, 0, 1.6), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.5, 0, -1.6), LeftElbow = A(0.6, 0, 0), Neck = A(-0.5, 0, 0), Waist = A(0.35, 0, 0) } })
	for _, name in { "kurloz_push", "kurloz_mallet", "kurloz_rope", "kurloz_scream" } do Poses.solo[P[name]] = true end

	local function kurlozSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "kurloz_scream", 1.1)
			for i = 0, 3 do -- the stitches go, one at a time
				task.delay(0.1 + i * 0.1, function()
					if not root.Parent then return end
					local p = (flat(root) * CF((i - 1.5) * 0.3, 1.5, -1.3)).Position
					stroke(p + V(0, 0.4, 0), p + V((i - 1.5) * 0.5, -0.5, 0), GRIN, 0.12, 0.2, 0)
					snd(char, "tick", 0.2, 0.6 + i * 0.15)
				end)
			end
			task.delay(d.over, function()
				if not root.Parent then return end
				local feet, mouth = feetOf(root), root.Position + V(0, 1.6, 0)
				for i = 0, 4 do task.delay(i * 0.06, ring, i % 2 == 0 and feet or mouth, 1, 14, i % 2 == 0 and GRIN or MIME, 0.7 - i * 0.08, 0.32) end
				for i = 1, 14 do -- it comes out ragged
					local a = i / 14 * TAU
					local prev = mouth + V(math.cos(a), 0, math.sin(a)) * 1.6
					for k = 1, 4 do
						local r, w = 1.6 + k * 2.9, a + (k % 2 == 0 and 0.07 or -0.07)
						local p = mouth + V(math.cos(w) * r, math.sin(i * 2.3) * k * 0.5, math.sin(w) * r)
						stroke(prev, p, i % 2 == 0 and MIME or GRIN, 0.34 - k * 0.05, 0.34, 0.05, k * 0.025)
						prev = p
					end
				end
				T.grade(root.Position, 40, { Saturation = -1, Contrast = 0.35 }, 0.05, 0.35, 0.3)
				api().flash(mouth, GRIN, 9)
				snd(char, "thunder", 0.4, 1.9)
				snd(char, "bass", 0.4, 0.5)
				if mine(char) then api().shake(0.5, 0.35) api().punch(4) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "kurloz_rope" or combo == 2 and "kurloz_mallet" or "kurloz_push", combo == 3 and 0.62 or 0.46)
		if combo == 1 then -- a wall, shoved into them
			local o = flat(root)
			for k = 0, 2 do task.delay(0.06 + k * 0.06, wall, o * CF(0, 1, -4 - k * 2.2), 5 + k, 4.5, 0.18 + k * 0.08) end
			return
		end
		local o = flat(root)
		if combo == 2 then -- the outline of a mallet, coming down
			for k = 0, 2 do
				task.delay(0.05 + k * 0.05, function()
					local cf = o * CF(0, FEET + 6.5 - k * 2.9, -8 - (k == 2 and 0 or 0.8 - k * 0.4)) * A(0.5 - k * 0.25, 0, 0)
					wall(cf * A(math.pi / 2, 0, 0), 5.5, 5.5, 0.16 + k * 0.1)
					if k == 2 then
						ring((o * CF(0, FEET + 0.15, -8)).Position, 1, 5, MIME, 0.3, 0.25)
						for i = 1, 6 do local a = i / 6 * TAU stroke((o * CF(math.cos(a) * 2, FEET + 0.4, -8 + math.sin(a) * 2)).Position, (o * CF(math.cos(a) * 4.4, FEET + 1.6, -8 + math.sin(a) * 4.4)).Position, MIME, 0.16, 0.25, 0.1) end
						if mine(char) then api().shake(0.1, 0.08) end
					end
				end)
			end
			return
		end
		task.delay(0.12, function() -- a rope with a noose of dashes round them all, and it draws tight
			if not root.Parent then return end
			local far = (o * CF(0, 0.6, -9)).Position
			hoop(CF(far), 4.6, MIME, 0.16, 0.1):fade(0.12)
			task.delay(0.1, function() hoop(CF(far), 2.6, GRIN, 0.22, 0.05):fade(0.3) end)
			local from = (o * CF(0, 1, -1.6)).Position
			for i = 0, 11, 2 do
				local a, b = from:Lerp(far, i / 13), from:Lerp(far, (i + 1) / 13)
				stroke(a, b, MIME, 0.16, 0.4, 0, 0.1 - i * 0.005)
			end
		end)
	end

	local kurlozCast = {
		["Invisible Wall"] = function(char, root)
			pose(char, "kurloz_mime", 0.7)
			wall(flat(root) * CF(0, 1, -3.5), 6, 5, 1.0)
			for s = -1, 1, 2 do hoop(flat(root) * CF(s * 0.8, 1.6, -3.4) * UPRIGHT, 0.35, MIME, 0.1, 0.1):fade(0.9) end -- his palms, flat on it
			snd(char, "bass", 0.2, 1.6)
		end,
		["Chucklevoodoos"] = function(char, root)
			pose(char, "kurloz_ult", 0.6)
			local at = (flat(root) * CF(0, 4.5, -10)).Position
			grin(CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position), 2.2, 1.0)
			ring(at - V(0, 7, 0), 1, 7, GRIN, 0.3, 0.5)
			snd(char, "bass", 0.25, 0.5)
		end,
	}

	local function kurlozUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "kurloz_ult", DUR)
		-- not a word: the colour drains out of everything and no sound is drawn at all until the end
		T.grade(root.Position, 80, { Saturation = -1, Contrast = 0.3, Brightness = -0.05 }, 0.4, 1.6, 0.4)
		local feet = feetOf(root)
		for i = 1, 4 do wall(CF(feet + V(0, 3, 0)) * A(0, i / 4 * math.pi, 0) * CF(0, 0, -9), 10, 6, 1.8) end -- boxed in on every side
		for i = 1, 6 do
			task.delay(0.3 + i * 0.15, function()
				if not root.Parent then return end
				local a = i / 6 * TAU
				local at = feet + V(math.cos(a) * 7, 4 + (i % 2), math.sin(a) * 7)
				grin(CFrame.lookAt(at, root.Position + V(0, 4, 0)), 1.2, 1.0)
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			-- one long line stitched shut across the floor, through all of it
			stitches(feet + o.RightVector * -14 + V(0, 0.2, 0), feet + o.RightVector * 14 + V(0, 0.2, 0), 14, STITCH, 0.9)
			grin(CFrame.lookAt(root.Position + V(0, 8, 0), workspace.CurrentCamera.CFrame.Position), 4, 0.8)
			ring(feet, 1, 22, GRIN, 0.6, 0.5)
			api().flash(root.Position + V(0, 1, 0), INDIGOK, 9)
			snd(char, "bass", 0.5, 0.4)
			if mine(char) then api().shake(0.4, 0.35) end
		end)
		filmUlt(root, DUR, o, { V(0, 1.8, -3), V(0, 1.6, -3.5), V(3, 3, -8), V(0, 14, -12), V(0, 18, -10) },
			{ V(0, 1.6, 0), V(0, 1.8, 0), V(0, 3, 0), V(0, 0, 0), V(0, 0, 0) }, 55)
	end
	add("kurloz", { swing = kurlozSwing, cast = kurlozCast, ult = kurlozUlt, page = { line = "[S] KURLOZ: ......", hit = 1.6 } })

	------------------------------------------------------------------ HORUSS, Page of Void
	local NAVYH, BRASS, STEEL, STEAM = "000056", "C8A04A", "9AA0AA", "F2F2F2"

	local function piston(cf, len, dur) -- a brass cylinder and a steel rod that shoots out along cf's look, then back
		local body = api().part({ Shape = Enum.PartType.Cylinder, Size = V(1.2, 1, 1), CFrame = cf * A(0, math.pi / 2, 0), Color = hex(BRASS), Material = "Metal", Parent = T.folder })
		local rod = api().part({ Shape = Enum.PartType.Cylinder, Size = V(0.1, 0.45, 0.45), CFrame = cf * A(0, math.pi / 2, 0), Color = hex(STEEL), Material = "Metal", Parent = T.folder })
		local head = api().part({ Size = V(1.1, 1.1, 0.35), CFrame = cf, Color = hex(BRASS), Material = "Metal", Parent = T.folder })
		every(dur, function(t)
			local k = t < dur * 0.3 and (t / (dur * 0.3)) or (1 - (t - dur * 0.3) / (dur * 0.7))
			local ext = len * math.clamp(k, 0, 1)
			rod.Size = V(math.max(0.1, ext), 0.45, 0.45)
			rod.CFrame = cf * CF(0, 0, -ext / 2) * A(0, math.pi / 2, 0)
			head.CFrame = cf * CF(0, 0, -ext)
		end, function() body:Destroy() rod:Destroy() head:Destroy() end)
	end
	local function puff(at, n, size)
		T.smoke(at, STEAM, n, size, 5, 0.8)
	end
	local function geyser(at, h, delay) -- steam venting straight up out of the floor
		task.delay(delay or 0, function()
			local vent = api().part({ Shape = Enum.PartType.Cylinder, Size = V(0.3, 1.4, 1.4), CFrame = CF(at) * A(0, 0, math.pi / 2), Color = hex(BRASS), Material = "Metal", Parent = T.folder })
			task.delay(1.0, fadeOut, vent, 0.3)
			for k = 0, 2 do task.delay(k * 0.1, puff, at + V(0, k * h / 3, 0), 1, 1.2 + k * 0.4) end
			stroke(at, at + V(0, h, 0), STEAM, 0.35, 0.4, 0.55)
		end)
	end

	P.horuss1 = clip({ 0.15, squat({ RightShoulder = A(0.2, 0, 0.2), RightElbow = A(2.0, 0, 0), LeftShoulder = A(0.6, 0, -0.2), Waist = A(0, -0.4, 0), Neck = A(0.05, 0.2, 0) }, 0.25, 0.4) },
		{ 0.3, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(0.4, 0, -0.2), LeftElbow = A(1.4, 0, 0), Waist = A(-0.1, 0.35, 0) }, 0.3, 0.5) },
		{ 0.75, squat({ RightShoulder = A(1.5, 0, 0), Waist = A(-0.1, 0.35, 0) }, 0.25, 0.5) })
	P.horuss_ult = clip({ 0.35, squat({ RightShoulder = A(0.6, 0, 0.4), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.6, 0, -0.4), LeftElbow = A(1.8, 0, 0), Waist = A(0.15, 0, 0), Neck = A(0.1, 0, 0) }, 0.4) },
		{ 0.62, squat({ RightShoulder = A(0.7, 0, 0.5), RightElbow = A(1.9, 0, 0), LeftShoulder = A(0.7, 0, -0.5), LeftElbow = A(1.9, 0, 0), Waist = A(0.2, 0, 0) }, 0.5) },
		{ 0.7, { RightShoulder = A(2.8, 0, 0.6), LeftShoulder = A(2.8, 0, -0.6), Neck = A(-0.3, 0, 0), Waist = A(-0.15, 0, 0) } },
		{ 0.95, { RightShoulder = A(2.6, 0, 0.6), LeftShoulder = A(2.6, 0, -0.6) } })
	IDLE.horuss = function(t) return { Waist = A(0.02, 0, 0), Neck = A(0, 0, 0), RightShoulder = A(0.05, 0, 0.1), LeftShoulder = A(0.05, 0, -0.1), Root = CFrame.new(0, 0, 0) * A(0, math.sin(t * 0.5) * 0.04, 0) } end
	IDLE.horuss_ready = function(t) return squat({ RightShoulder = A(0.8, 0, 0.2), RightElbow = A(1.7, 0, 0), LeftShoulder = A(0.8, 0, -0.2), LeftElbow = A(1.7, 0, 0), Waist = A(0, -0.25, 0) }, 0.25, 0.35) end

	P.horuss2 = clip({ 0.15, squat({ LeftShoulder = A(0.2, 0, -0.2), LeftElbow = A(2.0, 0, 0), RightShoulder = A(0.6, 0, 0.2), RightElbow = A(1.4, 0, 0), Waist = A(0, 0.4, 0), Neck = A(0.05, -0.2, 0) }, 0.25, -0.4) },
		{ 0.3, squat({ LeftShoulder = A(1.57, 0, 0), LeftElbow = A(0, 0, 0), RightShoulder = A(0.4, 0, 0.2), RightElbow = A(1.6, 0, 0), Waist = A(-0.1, -0.4, 0), Neck = A(0.05, 0.3, 0) }, 0.3, -0.5) },
		{ 0.75, squat({ LeftShoulder = A(1.5, 0, 0), RightShoulder = A(0.4, 0, 0.2), RightElbow = A(1.6, 0, 0), Waist = A(-0.1, -0.4, 0), Neck = A(0.05, 0.3, 0) }, 0.25, -0.5) })
	P.horuss_both = clip({ 0.2, squat({ RightShoulder = A(0.1, 0, 0.3), RightElbow = A(2.1, 0, 0), LeftShoulder = A(0.1, 0, -0.3), LeftElbow = A(2.1, 0, 0), Waist = A(0.2, 0, 0) }, 0.45, 0.3) },
		{ 0.36, squat({ RightShoulder = A(1.6, 0, -0.05), RightElbow = A(0, 0, 0), LeftShoulder = A(1.6, 0, 0.05), LeftElbow = A(0, 0, 0), Waist = A(-0.3, 0, 0), Neck = A(0.2, 0, 0) }, 0.45, 0.7) },
		{ 0.76, squat({ RightShoulder = A(1.5, 0, -0.05), RightElbow = A(0.1, 0, 0), LeftShoulder = A(1.5, 0, 0.05), LeftElbow = A(0.1, 0, 0), Waist = A(-0.25, 0, 0), Neck = A(0.2, 0, 0) }, 0.4, 0.7) })
	P.horuss_vent = clip({ 0.24, squat({ RightShoulder = A(0.5, 0, 0.8), RightElbow = A(1.7, 0, 0), LeftShoulder = A(0.5, 0, -0.8), LeftElbow = A(1.7, 0, 0), Waist = A(0.25, 0, 0), Neck = A(-0.2, 0, 0.06) }, 0.4) }, -- trembling with it, smiling
		{ 0.34, squat({ RightShoulder = A(0.4, 0, 0.7), RightElbow = A(2.0, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(2.0, 0, 0), Waist = A(0.3, 0, 0), Neck = A(-0.2, 0, -0.06) }, 0.5) },
		{ 0.46, squat({ RightShoulder = A(1.6, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(1.6, 0, -0.1), LeftElbow = A(0, 0, 0), Waist = A(-0.35, 0, 0), Neck = A(0.3, 0, 0) }, 0.55, 0.8) },
		{ 0.84, squat({ RightShoulder = A(1.55, 0, 0.1), RightElbow = A(0.05, 0, 0), LeftShoulder = A(1.55, 0, -0.1), LeftElbow = A(0.05, 0, 0), Waist = A(-0.3, 0, 0), Neck = A(0.3, 0, 0) }, 0.5, 0.8) })

	local function gauge(root, n) -- a dial at his shoulder, and where its needle is
		local o = flat(root) * CF(-1.9, 2.4, 0.2)
		local cf = CFrame.lookAt(o.Position, workspace.CurrentCamera.CFrame.Position)
		hoop(cf * UPRIGHT, 0.62, BRASS, 0.16, 0):fade(0.25, 0.25)
		local a = math.pi * (1.15 - 1.3 * n / 5)
		stroke(cf.Position, (cf * CF(-math.cos(a) * 0.52, math.sin(a) * 0.52, 0)).Position, n >= 5 and "FF3A2A" or "FFFFFF", 0.14, 0.5, 0)
	end
	local function horussSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local n = d.n or 0
		if d.heavy then
			pose(char, "horuss_vent", 0.72)
			for i = 0, n do task.delay(i * 0.04, function() if root.Parent then puff((flat(root) * CF((i % 2 - 0.5) * 1.4, 2, 0.3)).Position, 1, 0.8 + n * 0.1) end end) end -- it is already leaking
			snd(char, "ping", 0.1 + n * 0.03, 1.5 + n * 0.12)
			task.delay(d.over, function()
				if not root.Parent then return end
				local o, len = flat(root), d.len or 10
				for s = -1, 1, 2 do piston(o * CF(s * 0.75, 0.9, -1.6), 2.4 + n * 0.3, 0.4) end
				for i = 1, 3 + n do -- and down the whole line, wider as it goes
					local k = i / (3 + n)
					task.delay(k * 0.12, function()
						local p = (o * CF((math.random() - 0.5) * (1 + n * 0.5) * k, 0.9, -2 - (len - 3) * k)).Position
						puff(p, 2, 1.4 + k * (1 + n * 0.45))
						if n >= 3 then hoop(CF(p) * o.Rotation * UPRIGHT, 1 + k * n * 0.35, STEAM, 0.25, 0.3):fade(0.2) end
					end)
				end
				for s = -1, 1 do stroke((o * CF(s * 0.5, 0.9, -3)).Position, (o * CF(s * (1.2 + n * 0.25), 0.9 + math.abs(s) * 0.3, -len)).Position, STEAM, 0.35 + n * 0.09, 0.32, 0.25) end
				snd(char, "collide", 0.22 + n * 0.04, 1 - n * 0.06)
				snd(char, "whoosh", 0.14 + n * 0.05, 1.5 - n * 0.1)
				if mine(char) then api().shake(0.1 + n * 0.06, 0.12 + n * 0.02) api().punch(1 + n * 0.6) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "horuss_both" or combo == 2 and "horuss2" or "horuss1", combo == 3 and 0.48 or 0.38)
		snd(char, "collide", 0.18, 1.2)
		gauge(root, n)
		if n >= 2 then for s = -1, 1, 2 do puff((flat(root) * CF(s * 0.5, 2.2, 0)).Position, 1, 0.4 + n * 0.12) end end -- out of his ears, near enough
		task.delay(combo == 3 and 0.12 or 0.08, function()
			if not root.Parent then return end
			local o = flat(root)
			for s = combo == 1 and 1 or -1, combo == 2 and -1 or 1, 2 do piston(o * CF(s * 0.6, 0.9, -1.4), combo == 3 and 4.4 or 3.6, 0.28) end
			puff((o * CF(0, 0.9, -1.2)).Position, combo == 3 and 5 or 2, 1.2)
			if combo == 3 then hoop(o * CF(0, 0.9, -5.5) * UPRIGHT, 2.2, STEAM, 0.35, 0.1):fade(0.25) end
		end)
	end

	local horussCast = {
		["Piston Punch"] = function(char, root)
			pose(char, "horuss1", 0.55)
			task.delay(0.15, function()
				if not root.Parent then return end
				local o = flat(root)
				for i = -1, 1 do piston(o * CF(i * 1.3, 1 + math.abs(i) * 0.4, -1.4), 5, 0.5) end
				task.delay(0.15, puff, (o * CF(0, 1, -6.5)).Position, 10, 3)
				snd(char, "collide", 0.35, 0.7)
				snd(char, "ping", 0.15, 1.9, 0.1)
			end)
		end,
		["Full Gallop"] = function(char, root)
			pose(char, "horuss1", 0.5)
			local from = feetOf(root)
			for i = 0, 6 do task.delay(i * 0.04, function() if root.Parent then puff(feetOf(root) + V(0, 0.5, 0), 3, 1.4) end end) end -- steam out the back as he goes
			task.delay(0.3, function()
				if not root.Parent then return end
				local to = feetOf(root)
				for s = -1, 1, 2 do -- brass rails laid under the run
					local side = (to - from).Magnitude > 0.5 and (to - from).Unit:Cross(V(0, 1, 0)).Unit * s * 0.8 or V()
					stroke(from + side + V(0, 0.1, 0), to + side + V(0, 0.1, 0), BRASS, 0.18, 0.7, 0)
				end
				snd(char, "lunge", 0.25, 0.8)
			end)
		end,
	}

	local function horussUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "horuss_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(220, 225, 255), Saturation = -0.4, Contrast = 0.2 }, 0.4, 1.4, 0.4)
		local feet = feetOf(root)
		-- the pressure builds: rivets glint round a ring on the floor, steam leaks out in little puffs, a whistle rises
		for i = 1, 12 do
			local a = i / 12 * TAU
			local at = feet + V(math.cos(a) * 9, 0.2, math.sin(a) * 9)
			glint(at + V(0, 0.4, 0), 0.6, BRASS, 0.5, 0.1 + i * 0.05)
			task.delay(0.5 + i * 0.06, puff, at, 1, 1)
		end
		for i = 0, 5 do snd(char, "ping", 0.12, 1.2 + i * 0.15, 0.2 + i * 0.2) end
		task.delay(1.6, function() -- and it bursts: a ring of geysers
			if not root.Parent then return end
			for i = 1, 8 do local a = i / 8 * TAU geyser(feet + V(math.cos(a) * 9, 0, math.sin(a) * 9), 12, i * 0.02) end
			geyser(feet + o.LookVector * 3, 16, 0)
			ring(feet, 1, 18, STEAM, 0.35, 0.4)
			letter(root.Position + V(0, 8, 0), "NEIGH.", "DDE4FF", 10, 0.9, -5)
			api().flash(root.Position + V(0, 1, 0), NAVYH, 8)
			snd(char, "thunder", 0.35, 1.1)
			snd(char, "ping", 0.3, 2.2)
			if mine(char) then api().shake(0.5, 0.35) end
		end)
		filmUlt(root, DUR, o, { V(0, 1.5, -5), V(1, 1.2, -6), V(6, 2, -10), V(14, 8, -10), V(16, 12, -8) },
			{ V(0, 2, 0), V(0, 2, 0), V(0, 1, 0), V(0, 4, 0), V(0, 4, 0) }, 64)
	end
	add("horuss", { swing = horussSwing, cast = horussCast, ult = horussUlt, page = { line = "[S] HORUSS: Full steam ahead.", hit = 1.6 } })

	------------------------------------------------------------------ CRONUS, Bard of Hope
	local VIOLETC, HOPEB, NOTE, SMOKEC = "6A006A", "FFE38A", "F2E6FF", "BDB6C8"

	local function note(at, s, color, dur, delay) -- a music note: a head and a stem, with a flag
		task.delay(delay or 0, function()
			local cf = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
			local head = ball(at, s * 0.5, color, 0)
			fadeOut(head, dur, { CFrame = CF(at + V(0, 1.5, 0)) })
			local top = (cf * CF(s * 0.22, s * 1.3, 0)).Position
			stroke((cf * CF(s * 0.22, 0, 0)).Position + V(0, 0, 0), top, color, s * 0.08, dur, 0)
			stroke(top, (cf * CF(s * 0.6, s * 0.9, 0)).Position, color, s * 0.1, dur, 0)
		end)
	end
	local function smokeCurl(at, delay)
		task.delay(delay or 0, function()
			local prev = at
			for i = 1, 6 do
				local p = at + V(math.sin(i * 1.3) * 0.5, i * 0.55, math.cos(i * 1.1) * 0.3)
				stroke(prev, p, SMOKEC, 0.25 - i * 0.025, 0.9, 0.55, i * 0.06)
				prev = p
			end
		end)
	end

	P.cronus1 = clip({ 0.12, { RightShoulder = A(1.0, 0, 1.1), RightElbow = A(0.9, 0, 0), Waist = A(0, -0.4, 0), Neck = A(-0.1, 0.2, 0) } },
		{ 0.3, { RightShoulder = A(1.5, 0, -0.4), RightElbow = A(0.05, 0, 0), Waist = A(-0.05, 0.3, 0), Neck = A(-0.1, -0.1, 0) } },
		{ 0.7, { RightShoulder = A(1.4, 0, -0.4), Waist = A(-0.05, 0.3, 0) } })
	P.cronus_ult = clip({ 0.3, { RightShoulder = A(0.3, 0, -0.5), RightElbow = A(1.9, 0, 0), LeftShoulder = A(0.3, 0, 0.5), LeftElbow = A(1.9, 0, 0), Neck = A(-0.15, 0, 0), Waist = A(-0.05, 0, 0) } }, -- combing the hair back
		{ 0.55, { RightShoulder = A(3.0, 0, 0.3), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.3, 0, -0.4), Neck = A(-0.3, 0, 0), Root = CFrame.new(0, 0.2, 0) } },
		{ 0.68, { RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(0.3, 0, -0.4), Waist = A(-0.1, 0.2, 0) } },
		{ 0.95, { RightShoulder = A(1.5, 0, 0), Waist = A(-0.1, 0.2, 0) } })
	IDLE.cronus = function(t) return { RightShoulder = A(-0.1, 0, 0.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.08, 0.15, 0), Neck = A(-0.12, -0.15, math.sin(t * 0.7) * 0.05) } end
	IDLE.cronus_ready = function(t) return { RightShoulder = A(1.1, 0, 0.2), RightElbow = A(0.4, 0, 0), LeftShoulder = A(0.2, 0, -0.2), Waist = A(-0.05, -0.3, 0), Neck = A(-0.1, 0.25, 0), Root = CFrame.new(0, 0, 0) * A(0, math.sin(t * 2) * 0.05, 0) } end

	P.cronus_flick = clip({ 0.14, { RightShoulder = A(0.4, 0, 0.6), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.05, -0.3, 0), Neck = A(-0.15, 0.5, 0.1) } }, -- not even looking
		{ 0.32, { RightShoulder = A(0.75, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.05, 0.3, 0), Neck = A(-0.15, 0.4, 0.12) } },
		{ 0.74, { RightShoulder = A(0.65, 0, 0.15), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.05, 0.3, 0), Neck = A(-0.15, 0.3, 0.12) } })
	P.cronus_flick2 = clip({ 0.14, { RightShoulder = A(0.7, 0, -0.5), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.05, 0.4, 0), Neck = A(-0.15, -0.3, 0.1) } },
		{ 0.32, { RightShoulder = A(0.75, 0, 0.4), RightElbow = A(0, 0, 0), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.05, -0.3, 0), Neck = A(-0.15, 0.3, 0.12) } },
		{ 0.74, { RightShoulder = A(0.7, 0, 0.45), LeftShoulder = A(0.4, 0, 0.3), LeftElbow = A(1.9, 0, 0), Waist = A(-0.05, -0.3, 0), Neck = A(-0.15, 0.3, 0.12) } })
	P.cronus_shoot = clip({ 0.2, squat({ RightShoulder = A(2.3, 0, 0.5), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.3, 0, -0.5), Waist = A(0.2, -0.4, 0), Neck = A(-0.1, 0.3, 0) }, 0.2, 0.3) },
		{ 0.36, squat({ RightShoulder = A(0.7, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.3, 0, -0.5), Waist = A(-0.2, 0.35, 0), Neck = A(0.05, -0.25, 0) }, 0.35, 0.5) },
		{ 0.76, squat({ RightShoulder = A(0.65, 0, 0), LeftShoulder = A(-0.2, 0, -0.5), Waist = A(-0.15, 0.35, 0), Neck = A(0, -0.25, 0) }, 0.3, 0.5) })
	P.cronus_hope = clip({ 0.22, { RightShoulder = A(1.4, 0, -0.4), RightElbow = A(1.7, 0, 0), LeftShoulder = A(1.3, 0, 0.4), LeftElbow = A(1.7, 0, 0), Neck = A(0.35, 0, 0), Waist = A(-0.1, 0, 0) } }, -- both hands on it, eyes shut
		{ 0.4, { RightShoulder = A(2.2, 0, -0.2), RightElbow = A(0.9, 0, 0), LeftShoulder = A(2.1, 0, 0.3), LeftElbow = A(1.0, 0, 0), Neck = A(0.1, 0, 0), Waist = A(0.15, 0, 0) } },
		{ 0.52, squat({ RightShoulder = A(0.65, 0, -0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.9, 0, 0.35), LeftElbow = A(0.2, 0, 0), Neck = A(0.2, 0, 0), Waist = A(-0.35, 0, 0) }, 0.45, 0.6) },
		{ 0.85, squat({ RightShoulder = A(0.6, 0, -0.1), LeftShoulder = A(0.85, 0, 0.35), LeftElbow = A(0.2, 0, 0), Neck = A(0.15, 0, 0), Waist = A(-0.3, 0, 0) }, 0.4, 0.6) })
	for _, name in { "cronus_flick", "cronus_flick2", "cronus_shoot", "cronus_hope" } do Poses.solo[P[name]] = true end

	local function cronusSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			local n = d.n or 0 -- how much he means it
			pose(char, "cronus_hope", 0.78)
			local at = (flat(root) * CF(0, 2.6, -1.6)).Position
			for i = 1, 2 + n * 3 do local a = i * 2.4 stroke(at + V(math.cos(a) * 2.4, math.sin(a) * 2.4, math.sin(i) * 1.5), at, n > 1 and HOPEB or VIOLETC, 0.1, 0.25, 0.05, i * 0.015) end
			snd(char, "ping", 0.14, 0.7 + n * 0.1)
			task.delay(d.over, function()
				if not root.Parent then return end
				local o, len = flat(root), d.len or 26
				local a, b = (o * CF(0.4, 1, -2.4)).Position, (o * CF(0.2, 1, -len)).Position
				if n == 0 then -- pfft
					for i = 1, 9 do stroke(a:Lerp(b, i / 10), a:Lerp(b, (i + 0.45) / 10) + V(0, (math.random() - 0.5) * 0.8, 0), VIOLETC, 0.22, 0.28, 0.1, i * 0.012) end
					T.smoke(a, SMOKEC, 4, 1, 3, 0.7)
					letter(root.Position + V(0, 4.2, 0), "vwhatevver", "C9A6E8", 4, 0.6, 3)
					snd(char, "tick", 0.2, 0.5)
					return
				end
				stroke(a, b, HOPEB, 0.6 + n * 0.55, 0.42, 0.1)
				stroke(a, b, "FFFFFF", 0.3 + n * 0.25, 0.36, 0)
				for s = -1, 1, 2 do -- two feathers of it either side
					local p = a
					for i = 1, 8 do
						local q = (o * CF(0.2 + s * math.sin(i / 8 * math.pi) * (1 + n * 0.45), 1, -2.4 - (len - 2.4) * i / 8)).Position
						stroke(p, q, i % 2 == 0 and VIOLETC or HOPEB, 0.2 + n * 0.05, 0.42, 0, i * 0.01)
						p = q
					end
				end
				ring(a, 0.5, 1.5 + n * 0.7, HOPEB, 0.3, 0.25)
				if n >= 3 then letter(root.Position + V(0, 4.6, 0), "FOR REAL", HOPEB, 5, 0.6, -5) api().flash(a, HOPEB, 4 + n) end
				snd(char, "ping", 0.2 + n * 0.04, 1.1)
				snd(char, "thunder", n * 0.07, 1.6)
				if mine(char) then api().shake(0.08 * n, 0.1 + n * 0.03) api().punch(n) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "cronus_shoot" or combo == 2 and "cronus_flick2" or "cronus_flick", combo == 3 and 0.48 or 0.4)
		snd(char, "swoosh", 0.12, 1.4)
		task.delay(d.wait or 0.1, function() -- it sets off anywhere, and thinks better of it
			if not root.Parent then return end
			local o = flat(root)
			local from = (o * CF(0.4, 0.9, -2.4)).Position
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			local time = math.max(d.time or 0.3, 0.08)
			local bend = o.RightVector * (combo == 1 and 6 or combo == 2 and -6 or 0) + V(0, combo == 3 and 5 or 1.5, 0)
			local b = ball(from, combo == 3 and 0.9 or 0.6, combo == 3 and HOPEB or VIOLETC, 0)
			local prev, last = from, 0
			every(time, function(t)
				local k = t / time
				local to = r and r.Parent and r.Position or d.to
				local p = from:Lerp(to, k) + bend * (math.sin(k * math.pi) * (1 - k * 0.4))
				b.CFrame = CF(p)
				if t - last > 0.02 or k >= 1 then last = t stroke(prev, p, combo == 3 and HOPEB or VIOLETC, 0.3, 0.3, 0.05) prev = p end
			end, function()
				b:Destroy()
				glint(prev, combo == 3 and 1.6 or 1, HOPEB, 0.3)
				if r then note(prev + V(0, 1.6, 0), 0.7, combo == 3 and HOPEB or NOTE, 0.45) end
			end)
		end)
	end

	local cronusCast = {
		["Smooth Operator"] = function(char, root)
			pose(char, "cronus1", 0.45)
			task.delay(0.12, function()
				if not root.Parent then return end
				local o = flat(root)
				local prev = (o * CF(0.6, 1.3, -1)).Position
				for i = 1, 16 do
					local p = (o * CF(0.6, 1.3 + math.sin(i * 0.8) * 0.7, -1 - i * 1.4)).Position
					stroke(prev, p, i % 2 == 0 and VIOLETC or HOPEB, 0.2, 0.45, 0.05, i * 0.01)
					if i % 4 == 0 then note(p + V(0, 0.8, 0), 0.8, NOTE, 0.45, i * 0.01) end
					prev = p
				end
				snd(char, "ping", 0.2, 1.3)
			end)
		end,
		["Power Ballad"] = function(char, root)
			pose(char, "cronus_ult", 0.8)
			local feet = feetOf(root)
			for i = 1, 8 do local a = i / 8 * TAU note(feet + V(math.cos(a) * 3, 1 + (i % 3) * 0.6, math.sin(a) * 3), 1, i % 2 == 0 and HOPEB or NOTE, 0.8, i * 0.05) end
			ring(feet, 1, 9, HOPEB, 0.4, 0.5)
			smokeCurl(root.Position + V(0.3, 2.1, -0.4), 0.1)
			snd(char, "ping", 0.2, 1.0) snd(char, "ping", 0.2, 1.26, 0.15) snd(char, "ping", 0.2, 1.5, 0.3) -- a little arpeggio
		end,
	}

	local function cronusUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "cronus_ult", DUR)
		T.grade(root.Position, 80, { Brightness = -0.15, Saturation = -0.3, Contrast = 0.3, TintColor = Color3.fromRGB(240, 225, 255) }, 0.3, 1.6, 0.4)
		smokeCurl(root.Position + V(0.3, 2.1, -0.4), 0)
		local feet = feetOf(root)
		-- the spotlight finds him: a cone of light straight down, and the notes start up round him
		for i = 0, 11 do
			local a = i / 12 * TAU
			stroke(feet + V(0, 22, 0), feet + V(math.cos(a) * 3.5, 0.1, math.sin(a) * 3.5), HOPEB, 0.3, 1.6, 0.6)
		end
		hoop(CF(feet + V(0, 0.1, 0)), 3.5, HOPEB, 0.4, 0.2):fade(0.4, 1.4)
		for i = 0, 6 do snd(char, "ping", 0.15, 1 + (i % 4) * 0.13, 0.3 + i * 0.15) end
		for i = 1, 10 do local a = i / 10 * TAU note(feet + V(math.cos(a) * 5, 2 + math.sin(i) * 1, math.sin(a) * 5), 1.2, i % 2 == 0 and HOPEB or NOTE, 0.9, 0.3 + i * 0.08) end
		task.delay(1.6, function() -- the chosen one: everything he has, down one line
			if not root.Parent then return end
			local a = (o * CF(0.6, 1.4, -1)).Position
			local b = a + o.LookVector * 50
			stroke(a, b, VIOLETC, 2.2, 0.5, 0.2)
			stroke(a, b, HOPEB, 1.1, 0.45, 0)
			stroke(a, b, "FFFFFF", 0.35, 0.4, 0)
			for i = 1, 10 do note(a:Lerp(b, i / 10) + V(0, 1.6, 0), 1.4, i % 2 == 0 and HOPEB or NOTE, 0.6, i * 0.02) end
			api().flash(a, HOPEB, 10)
			snd(char, "lightning", 0.35, 1.2)
			snd(char, "ping", 0.35, 0.75)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0, 1.8, -4), V(0.4, 1.6, -4.5), V(4, 2.5, -2), V(7, 4, 6), V(5, 5, 10) },
			{ V(0, 2, 0), V(0, 2.2, 0), V(0, 2, -6), V(0, 2, -20), V(0, 2, -30) }, 58)
	end
	add("cronus", { swing = cronusSwing, cast = cronusCast, ult = cronusUlt, page = { line = "[S] CRONUS: wwatch this.", hit = 1.6 } })

	------------------------------------------------------------------ MEENAH, Thief of Life
	local FUCHM, GOLDM, PINKM, SEAM = "77003C", "FFC93A", "FF3FA4", "2AD4FF"

	local function coins(from, to, n, spread) -- gold coins flipping through the air from one place to another
		for i = 1, n do
			local a = from + V((math.random() - 0.5) * spread, math.random() * spread * 0.5, (math.random() - 0.5) * spread)
			local c = api().part({ Shape = Enum.PartType.Cylinder, Size = V(0.1, 0.55, 0.55), CFrame = CF(a), Color = hex(GOLDM), Material = "Metal", Parent = T.folder })
			local dur = 0.4 + math.random() * 0.3
			local spin = math.random() * 20 + 10
			task.delay(math.random() * 0.2, function()
				every(dur, function(t)
					local k = t / dur
					c.CFrame = CF(a:Lerp(to, k) + V(0, math.sin(k * math.pi) * 2, 0)) * A(0, 0, t * spin)
				end, function() c:Destroy() end)
			end)
		end
	end
	local function crown(cf, s, color, dur) -- a crown drawn in strokes: a band and five points
		local l, r = cf * V(-s, 0, 0), cf * V(s, 0, 0)
		stroke(l, r, color, s * 0.12, dur, 0)
		local prev = l
		for i = 1, 8 do
			local p = cf * V(-s + i * s / 4, (i % 2 == 1) and s * 0.9 or s * 0.3, 0)
			stroke(prev, p, color, s * 0.1, dur, 0, i * 0.01)
			prev = p
		end
	end

	P.meenah1 = clip({ 0.08, { RightShoulder = A(1.0, 0, 0.2), RightElbow = A(1.4, 0, 0), Waist = A(0, -0.3, 0) } },
		{ 0.18, { RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), Waist = A(-0.05, 0.2, 0) } },
		{ 0.28, { RightShoulder = A(1.1, 0, 0.2), RightElbow = A(1.3, 0, 0), Waist = A(0, -0.2, 0) } },
		{ 0.38, { RightShoulder = A(1.57, 0, -0.1), RightElbow = A(0, 0, 0), Waist = A(-0.05, 0.25, 0) } },
		{ 0.7, { RightShoulder = A(1.5, 0, -0.1), Waist = A(-0.05, 0.25, 0) } })
	P.meenah_ult = clip({ 0.3, { RightShoulder = A(2.9, 0, 0.3), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Neck = A(-0.25, 0, 0), Waist = A(0.1, 0.3, 0) } }, -- hand on hip
		{ 0.62, { Root = CFrame.new(0, 0.3, 0) * A(0, -2.6, 0), RightShoulder = A(1.6, 0, 1.4), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Neck = A(-0.1, 0, 0) } }, -- a twirl, trident out
		{ 0.7, { RightShoulder = A(1.57, 0, 0.6), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(-0.2, 0, 0) } },
		{ 0.95, { RightShoulder = A(1.5, 0, 0.6), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0) } })
	IDLE.meenah = function(t) return { LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), RightShoulder = A(0.2, 0, 0.2), Waist = A(-0.05, 0.25, math.sin(t * 1.2) * 0.04), Neck = A(-0.1, -0.2, math.sin(t * 1.2) * 0.06) } end
	IDLE.meenah_ready = function(t) return squat({ RightShoulder = A(1.2, 0, 0.1), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(0, -0.4, 0), Neck = A(0, 0.3, 0) }, 0.2 + math.sin(t * 2.5) * 0.03, 0.4) end

	P.meenah_poke = clip({ 0.1, squat({ RightShoulder = A(-0.5, 0, 0.2), RightElbow = A(0.95, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(0, -0.35, 0), Neck = A(0, 0.3, 0) }, 0.2, 0.4) },
		{ 0.3, squat({ RightShoulder = A(0.6, 0, 0.05), RightElbow = A(0, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(-0.15, 0.35, 0), Neck = A(0.05, -0.3, 0) }, 0.3, 0.6) }, -- one hand; the other never leaves her hip
		{ 0.7, squat({ RightShoulder = A(0.55, 0, 0.05), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(-0.12, 0.35, 0), Neck = A(0.05, -0.3, 0) }, 0.25, 0.55) })
	P.meenah_poke2 = clip({ 0.1, squat({ RightShoulder = A(-0.3, 0, 0.35), RightElbow = A(0.95, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(0.05, -0.2, 0), Neck = A(0, 0.2, 0) }, 0.2, 0.4) },
		{ 0.3, squat({ RightShoulder = A(0.35, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(-0.3, 0.45, 0), Neck = A(0.2, -0.4, 0.1) }, 0.35, 0.6) }, -- lower
		{ 0.7, squat({ RightShoulder = A(0.35, 0, 0.1), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(-0.25, 0.45, 0), Neck = A(0.2, -0.4, 0.1) }, 0.3, 0.55) })
	P.meenah_stab = clip({ 0.16, squat({ RightShoulder = A(-0.7, 0, 0.3), RightElbow = A(1.1, 0, 0), LeftShoulder = A(0.8, 0, -0.1), LeftElbow = A(0.6, 0, 0), Waist = A(0.05, -0.7, 0), Neck = A(0, 0.6, 0) }, 0.35, 0.3) },
		{ 0.34, squat({ RightShoulder = A(0.7, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.4, 0, -0.6), Waist = A(-0.35, 0.5, 0), Neck = A(0.2, -0.4, 0) }, 0.5, 0.8) },
		{ 0.72, squat({ RightShoulder = A(0.65, 0, 0), LeftShoulder = A(-0.3, 0, -0.6), Waist = A(-0.3, 0.5, 0), Neck = A(0.2, -0.4, 0) }, 0.45, 0.75) })
	P.meenah_fling = clip({ 0.1, squat({ RightShoulder = A(-0.6, 0, 0.2), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.7, 0, 0.1), LeftElbow = A(0.6, 0, 0), Waist = A(0, -0.5, 0), Neck = A(0, 0.4, 0) }, 0.35, 0.4) },
		{ 0.22, squat({ RightShoulder = A(0.6, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(1.0, 0, 0.1), LeftElbow = A(0.3, 0, 0), Waist = A(-0.4, 0.3, 0), Neck = A(0.2, -0.2, 0) }, 0.55, 0.7) },
		{ 0.3, squat({ RightShoulder = A(0.5, 0, 0), LeftShoulder = A(0.9, 0, 0.1), LeftElbow = A(0.3, 0, 0), Waist = A(-0.45, 0.2, 0), Neck = A(0.2, 0, 0) }, 0.65, 0.5) },
		{ 0.52, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(2.8, 0, 0.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(2.7, 0, 0), LeftElbow = A(0.5, 0, 0), Waist = A(0.45, 0, 0), Neck = A(0.1, 0, 0) } }, -- up and over
		{ 0.7, { RightShoulder = A(2.6, 0, 0.4), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(0.15, 0.2, 0), Neck = A(-0.05, -0.2, 0.1) } }, -- not looking round
		{ 0.9, { RightShoulder = A(2.4, 0, 0.4), RightElbow = A(1.3, 0, 0), LeftShoulder = A(0.4, 0, -0.7), LeftElbow = A(1.6, 0, 0), Waist = A(0.1, 0.2, 0), Neck = A(-0.05, -0.2, 0.1) } })
	for _, name in { "meenah_poke", "meenah_poke2", "meenah_stab", "meenah_fling" } do Poses.solo[P[name]] = true end

	local function meenahSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "meenah_fling", 0.95)
			snd(char, "lunge", 0.2, 1.3)
			task.delay(d.over, function()
				if not root.Parent then return end
				local o = flat(root)
				for i = -1, 1, 2 do stroke((o * CF(i * 0.35, 0.6, -2)).Position, (o * CF(i * 0.35, 0.6, -11)).Position, PINKM, 0.3, 0.2, 0) end -- the fork's two points
				glint((o * CF(0, 0.6, -11)).Position, 1.4, GOLDM, 0.25)
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 4 and "meenah_stab" or combo == 2 and "meenah_poke2" or "meenah_poke", combo == 4 and 0.44 or 0.26)
		snd(char, "lunge", 0.12, 1.5 + combo * 0.08)
		task.delay(0.06, function()
			if not root.Parent then return end
			local o, len = flat(root), d.len or 10
			local y = combo == 2 and 0.2 or combo == 3 and 1.1 or 0.7
			for i = -1, 1, 2 do
				local a, b = (o * CF(i * 0.3, y, -2)).Position, (o * CF(i * 0.3, y, -len)).Position
				stroke(a, b, combo == 4 and GOLDM or PINKM, combo == 4 and 0.42 or 0.28, 0.18, 0)
				stroke(a, b, "FFFFFF", 0.09, 0.14, 0)
				glint(b, combo == 4 and 1.3 or 0.8, GOLDM, 0.22)
			end
		end)
	end
	local meenahAct = {
		mend = function(d, root) coins((flat(root) * CF(0, 1, -6)).Position, root.Position + V(0, 0.8, 0), 1, 1.5) end, -- everything has a price, and it is hers
		fling = function(d, root)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			if not r then return end
			snd(d.char, "whoosh", 0.25, 1.2)
			local prev = r.Position
			local last = 0
			every(d.dur, function(t)
				if not r.Parent then return false end
				if t - last < 0.03 then return end
				last = t
				stroke(prev, r.Position, PINKM, 0.6, 0.35, 0.2)
				prev = r.Position
				if not d.stay then coins(r.Position, V(r.Position.X, feetOf(root).Y, r.Position.Z), 1, 2) end -- and everything falls out of their pockets
			end, function()
				if not r.Parent then return end
				local at = V(r.Position.X, feetOf(root).Y, r.Position.Z)
				ring(at, 0.5, 6, PINKM, 0.5, 0.3)
				ring(at, 0.5, 3.5, GOLDM, 0.3, 0.3)
				coins(at + V(0, 1, 0), root.Position, 5, 3)
				T.smoke(at, "D8D0C0", 6, 2.4, 7, 0.5)
				snd(d.char, "collide", 0.35, 0.9)
				snd(d.char, "ping", 0.2, 1.7)
				if mine(d.char) then api().shake(0.25, 0.16) end
			end)
		end,
	}

	local meenahCast = {
		["Poke Poke"] = function(char, root)
			pose(char, "meenah1", 0.55)
			local o = flat(root)
			for i = 0, 7 do
				task.delay(0.05 + i * 0.05, function()
					if not root.Parent then return end
					local a = o * CF((math.random() - 0.5) * 3, 0.5 + math.random() * 1.5, -1)
					stroke(a.Position, (a * CF(0, 0, -6)).Position, i % 2 == 0 and PINKM or FUCHM, 0.2, 0.15, 0)
					glint((a * CF(0, 0, -6)).Position, 0.8, GOLDM, 0.2)
				end)
			end
			letter((o * CF(0, 4, -5)).Position, "P0K3 P0K3", PINKM, 6, 0.5, 6)
			snd(char, "lunge", 0.25, 1.6)
		end,
		["Shakedown"] = function(char, root)
			pose(char, "meenah_ult", 0.6)
			local o = flat(root)
			for i = -1, 1 do coins((o * CF(i * 4, 1, -8)).Position, root.Position + V(0, 1, 0), 5, 2) end
			task.delay(0.6, function() if root.Parent then ring(feetOf(root), 1, 6, GOLDM, 0.35, 0.3) glint(root.Position + V(0, 2, 0), 2, GOLDM, 0.4) end end)
			snd(char, "ping", 0.2, 1.8) snd(char, "ping", 0.18, 2.1, 0.12)
		end,
	}

	local function meenahUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "meenah_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 230, 215), Saturation = 0.2, Contrast = 0.15 }, 0.4, 1.5, 0.4)
		local centre = (o * CF(0, FEET + 0.3, -9)).Position
		-- a whirlpool opens ahead: rings spiralling in, sea and gold, and everything loose drawn to the middle
		local swirl = {}
		for i = 1, 5 do swirl[i] = arc(CF(centre + V(0, 0.05 * i, 0)), 3 + i * 2, 0, math.pi * 1.4, i % 2 == 0 and SEAM or FUCHM, 0.4, 0.15) end
		every(1.6, function(t)
			for i, s in swirl do s:set(CF(centre + V(0, 0.05 * i, 0)) * A(0, t * (4 - i * 0.4), 0), (3 + i * 2) * (1 - t / 1.6 * 0.6)) end
		end, function() for _, s in swirl do s:fade(0.2) end end)
		for i = 0, 4 do task.delay(0.3 + i * 0.2, function() if root.Parent then local a = math.random() * TAU coins(centre + V(math.cos(a) * 10, 1, math.sin(a) * 10), centre + V(0, 1, 0), 4, 3) end end) end
		snd(char, "whoosh", 0.35, 0.6)
		task.delay(1.6, function() -- and all of it comes back to her
			if not root.Parent then return end
			coins(centre + V(0, 1, 0), root.Position + V(0, 1.5, 0), 14, 3)
			crown(CFrame.lookAt(root.Position + V(0, 4.5, 0), workspace.CurrentCamera.CFrame.Position), 1.6, GOLDM, 0.9)
			letter(root.Position + V(0, 8, 0), "MINE NOW", GOLDM, 12, 0.9, -6)
			ring(centre, 1, 16, GOLDM, 0.6, 0.4)
			api().flash(root.Position + V(0, 1, 0), GOLDM, 10)
			snd(char, "ping", 0.4, 1.4)
			snd(char, "kerplunk", 0.35, 0.6)
			if mine(char) then api().shake(0.35, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(4, 10, -2), V(3, 12, -4), V(2, 14, -6), V(-3, 3, -6), V(-3.5, 2.5, -5) },
			{ V(0, 0, -9), V(0, 0, -9), V(0, 0, -9), V(0, 3.5, 0), V(0, 3.5, 0) }, 62)
	end
	add("meenah", { swing = meenahSwing, act = meenahAct, cast = meenahCast, ult = meenahUlt, page = { line = "[S] MEENAH: shore, ill take that", hit = 1.6 } })
end
