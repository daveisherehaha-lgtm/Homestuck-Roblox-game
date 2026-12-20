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

	local function latulaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "latula3", 0.6)
			flipBoard(o * CF(0, -2.6, -0.5), 0.4, 1)
			task.delay(0.36, function()
				if not root.Parent then return end
				ring(feetOf(root), 1, 6, TEALL, 0.4, 0.3)
				sparks(feetOf(root), o.LookVector, 10)
				letter(root.Position + V(0, 4, 0), "RAD!!", RAD, 4.5, 0.5, -10)
				snd(char, "kerplunk", 0.3, 1.1)
				if mine(char) then api().shake(0.14, 0.1) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "latula3" or "latula1", combo == 3 and 0.5 or 0.34)
		snd(char, "swoosh", 0.15, 1.3)
		task.delay(0.1, function()
			if not root.Parent then return end
			local s = combo == 2 and -1 or 1
			arc(o * CF(0, 1, 0) * A(0, 0, s * 0.2), 4.2, s > 0 and -0.2 or -math.pi + 0.2, s > 0 and -math.pi + 0.2 or -0.2, TEALL, 0.4, 0.1):fade(0.22)
			arc(o * CF(0, 1.05, 0) * A(0, 0, s * 0.2), 4.5, s > 0 and -0.2 or -math.pi + 0.2, s > 0 and -math.pi + 0.2 or -0.2, RAD, 0.12, 0.1):fade(0.25)
			letter((o * CF(s * 1.5, 3, -3)).Position, "x" .. combo, SPARKL, 2.2, 0.35, s * 10) -- the combo counter
		end)
	end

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
	add("latula", { swing = latulaSwing, cast = latulaCast, ult = latulaUlt, page = { line = "[S] L4TUL4: GR1NDT1M3!!", hit = 1.6 } })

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

	local function araneaSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "aranea_ult", 0.6)
			task.delay(0.3, function()
				if not root.Parent then return end
				spiral(o * CF(0, 1.5, -4), 2.4, 2, SKY, 0.4)
				pages((o * CF(0, 1.5, -4)).Position, 6, 2, 3)
				snd(char, "ping", 0.25, 1.2)
				if mine(char) then api().shake(0.12, 0.1) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, "aranea1", combo == 3 and 0.45 or 0.36)
		snd(char, "swoosh", 0.14, 1.2)
		task.delay(0.12, function()
			if not root.Parent then return end
			local at = o * CF((combo - 2) * 1.2, 1.2, -3)
			local h = hoop(at * UPRIGHT, 0.5, CERUA, 0.15, 0.05) -- a ring of light with eight beads on it
			every(0.25, function(t) h:set(at * UPRIGHT, 0.5 + t * 4) end, function() h:fade(0.1) end)
			for i = 0, 7 do glint((at * CF(math.cos(i / 8 * TAU) * 1.3, math.sin(i / 8 * TAU) * 1.3, 0)).Position, 0.4, GOLDA, 0.3, 0.05) end
			pages(at.Position, combo == 3 and 3 or 1, 1, 2)
		end)
	end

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
	add("aranea", { swing = araneaSwing, cast = araneaCast, ult = araneaUlt, page = { line = "[S] ARANEA: Let me tell you a story, 8riefly.", hit = 1.6 } })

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

	local function kurlozSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "kurloz1", 0.7)
			task.delay(0.34, function()
				if not root.Parent then return end
				stitches((o * CF(0, 3, -2)).Position, (o * CF(0, -0.5, -5)).Position, 4, STITCH, 0.5)
				grin(CFrame.lookAt((o * CF(0, 4, -4)).Position, workspace.CurrentCamera.CFrame.Position), 1.2, 0.45)
				snd(char, "bass", 0.25, 0.7) -- he makes no other sound
				if mine(char) then api().shake(0.16, 0.12) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, "kurloz1", combo == 3 and 0.6 or 0.45)
		task.delay(0.2, function()
			if not root.Parent then return end
			local s = combo == 2 and -1 or 1
			local a, b = (o * CF(s * 1.5, 2.8, -2)).Position, (o * CF(-s * 0.8, 0, -3.6)).Position
			stitches(a, b, 3, combo == 3 and GRIN or STITCH, 0.35)
			snd(char, "tick", 0.08, 0.5)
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

	local function horussSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "horuss1", 0.6)
			task.delay(0.2, function()
				if not root.Parent then return end
				piston(o * CF(0.6, 0.9, -1.6), 4, 0.45)
				puff((o * CF(0.6, 0.9, -1.2)).Position, 8, 2)
				task.delay(0.12, function() if root.Parent then puff((o * CF(0.6, 0.9, -5.5)).Position, 6, 2.5) end end)
				snd(char, "collide", 0.3, 0.8)
				snd(char, "ping", 0.12, 2.0, 0.05) -- the whistle
				if mine(char) then api().shake(0.2, 0.14) api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, "horuss1", combo == 3 and 0.5 or 0.36)
		snd(char, "collide", 0.18, 1.2)
		task.delay(0.12, function()
			if not root.Parent then return end
			piston(o * CF(combo == 2 and -0.6 or 0.6, 0.9, -1.4), combo == 3 and 3 or 2, 0.3)
			puff((o * CF(0, 0.9, -1.2)).Position, combo == 3 and 5 or 3, 1.2)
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

	local function cronusSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "cronus_ult", 0.65)
			task.delay(0.42, function()
				if not root.Parent then return end
				local a, b = (o * CF(0.6, 1.2, -1)).Position, (o * CF(0.6, 1.2, -9)).Position
				stroke(a, b, VIOLETC, 0.5, 0.3, 0.1)
				stroke(a, b, HOPEB, 0.18, 0.3, 0)
				for i = 1, 4 do note(a:Lerp(b, i / 4) + V(0, 1, 0), 0.9, i % 2 == 0 and HOPEB or NOTE, 0.5, i * 0.03) end
				snd(char, "ping", 0.25, 1.1)
				if mine(char) then api().shake(0.14, 0.1) api().punch(2) end
			end)
			return
		end
		local combo = d.combo or 1
		pose(char, "cronus1", combo == 3 and 0.45 or 0.34)
		snd(char, "swoosh", 0.14, 1.3)
		task.delay(0.1, function()
			if not root.Parent then return end
			local prev = (o * CF(0.6, 1.2, -1)).Position
			for i = 1, 8 do -- the flick draws a little sine wave, like a bar of music
				local p = (o * CF(0.6 + (combo - 2) * i * 0.25, 1.2 + math.sin(i * 1.2) * 0.4, -1 - i * 0.6)).Position
				stroke(prev, p, VIOLETC, 0.15, 0.3, 0.05, i * 0.01)
				prev = p
			end
			note(prev + V(0, 0.6, 0), 0.7, HOPEB, 0.4)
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

	local function meenahSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		local function poke(x, y, len, delay)
			task.delay(delay, function()
				if not root.Parent then return end
				local a, b = (o * CF(x, y, -1)).Position, (o * CF(x, y, -len)).Position
				stroke(a, b, PINKM, 0.18, 0.15, 0)
				glint(b, 0.9, GOLDM, 0.25)
			end)
		end
		if d.heavy then
			pose(char, "meenah1", 0.6)
			for i = 0, 4 do poke((math.random() - 0.5) * 1.5, 0.6 + math.random() * 0.8, 6, 0.1 + i * 0.06) end
			task.delay(0.42, function()
				if not root.Parent then return end
				coins((o * CF(0, 1, -6)).Position, root.Position + V(0, 1, 0), 6, 2)
				snd(char, "ping", 0.2, 1.6)
				if mine(char) then api().shake(0.14, 0.1) api().punch(2) end
			end)
			snd(char, "lunge", 0.2, 1.4)
			return
		end
		local combo = d.combo or 1
		pose(char, "meenah1", 0.36)
		snd(char, "lunge", 0.14, 1.5 + combo * 0.05)
		for i = 0, combo == 3 and 2 or 1 do poke(0.3 + i * 0.2 - 0.2, 0.8 + i * 0.25, 4.5, 0.06 + i * 0.08) end
		if combo == 3 then task.delay(0.3, function() if root.Parent then coins((o * CF(0, 1, -4)).Position, root.Position + V(0, 1, 0), 2, 1) end end) end
	end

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
	add("meenah", { swing = meenahSwing, cast = meenahCast, ult = meenahUlt, page = { line = "[S] MEENAH: shore, ill take that", hit = 1.6 } })
end
