--[[ The trolls' own combat presentation, part two (loaded by client/Kits, drawn with its tools). Presentation only.

  Vriska  - Thief of Light. Everything in eights: dice tumbling out of her hand, eight jointed spider legs that lash
            out from her back, puppet strings for Mind Control, and the number 8 lettered where the dice land.
  Terezi  - Seer of Mind. She fights blind, so her marks are drawn in chalk: each cut a bundle of rough teal and red
            lines. Scent rises off the guilty in wavering trails; the Verdict is a pair of scales and a gavel.
  Equius  - Heir of Void. Short, too-heavy punches: shock rings at the knuckle, flung drops of sweat, the floor cracking
            in black lines and lifting in slabs. STRONG is lettered when he means it. Horseshoes where he charges.
  Gamzee  - Bard of Rage. Juggling clubs turning end over end; his rings wobble instead of staying round; HONK is
            lettered in the air. The rage underneath is a scrawl of purple.
  Eridan  - Prince of Hope. A rifle that fires white science: a crosshair at the muzzle, a white beam with violet
            edges, and Ahab's crosshair painted on the ground where it is about to land.
  Feferi  - Witch of Life. The trident's three prongs, water and bubbles: splash rings, wave crests, and the Tidal
            Crash, a wall of water that stands up and falls. ]]

local Poses = require(script.Parent.Poses)

return function(T, add)
	local V, CF, A, TAU, hex = T.V, T.CF, T.A, T.TAU, T.hex
	local arc, hoop, stroke, bit, fadeOut, ghost, every = T.arc, T.hoop, T.stroke, T.bit, T.fadeOut, T.ghost, T.every
	local snd, pose, flat, mine, rootOf, FEET, UPRIGHT = T.snd, T.pose, T.flat, T.mine, T.rootOf, T.FEET, T.UPRIGHT
	local P, IDLE, clip, squat, spinKeys = Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys
	local H = require(script.Parent.KitsHelp)(T)
	local api, feetOf, glint, ring, letter, filmUlt, ink, ball = H.api, H.feetOf, H.glint, H.ring, H.letter, H.filmUlt, H.ink, H.ball

	------------------------------------------------------------------ VRISKA, Thief of Light
	local CERU, LIGHT, PIP, STRING = "005682", "FFB92E", "FFFFFF", "7FD6FF"

	-- a die thrown along a low hop from a to b, tumbling, with a cerulean trail; returns when it lands
	local function die(a, b, s, color, land, dur)
		dur = dur or 0.32
		local d = bit(V(s, s, s), CF(a), hex(color or CERU), 0, "SmoothPlastic")
		local pip = bit(V(s * 0.35, s * 0.35, s * 1.02), CF(a), hex(PIP), 0)
		local spin = V(math.random() * 10 + 8, math.random() * 6, math.random() * 10 + 8)
		local prev = a
		every(dur, function(t)
			local k = t / dur
			local p = a:Lerp(b, k) + V(0, math.sin(k * math.pi) * (a - b).Magnitude * 0.18, 0)
			local cf = CF(p) * A(spin.X * t, spin.Y * t, spin.Z * t)
			d.CFrame, pip.CFrame = cf, cf
			if (p - prev).Magnitude > 0.6 then stroke(prev, p, STRING, s * 0.5, 0.18, 0.3) prev = p end
		end, function()
			local cf = CF(b) * A(math.pi / 4, math.random() * 6, math.pi / 4) -- it lands on a point, the way an octahedron does
			d.CFrame, pip.CFrame = cf, cf
			if land then land(b) end
			task.delay(0.35, function() fadeOut(d, 0.25) fadeOut(pip, 0.25) end)
		end)
	end
	-- eight jointed legs out of her back, reaching forward to `reach`, drawn in two strokes each
	local function legs(root, reach, color, dur, delay)
		task.delay(delay or 0, function()
			if not root.Parent then return end
			local o = flat(root)
			for i = 1, 8 do
				local side = i <= 4 and -1 or 1
				local k = (i - 1) % 4
				local base = (o * CF(side * 0.4, 1.2 - k * 0.15, 0.6)).Position
				local knee = (o * CF(side * (2 + k * 0.7), 3 + k * 0.2, 0.5 - k * 0.8)).Position
				local tip = (o * CF(side * (1.2 + k * 1.1), -1.5, -reach + k * 1.4)).Position
				stroke(base, knee, color, 0.22, dur, 0.05, k * 0.03)
				stroke(knee, tip, color, 0.16, dur, 0.05, 0.04 + k * 0.03)
				glint(tip, 0.6, LIGHT, dur * 0.8, 0.08 + k * 0.03)
			end
		end)
	end

	P.vriska1 = clip({ 0.12, { RightShoulder = A(0.6, 0, 1.0), RightElbow = A(1.6, 0, 0), Waist = A(0, -0.5, 0), Neck = A(0, 0.3, 0) } },
		{ 0.3, { RightShoulder = A(1.4, 0, -0.5), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.2, 0, -0.3), Waist = A(-0.1, 0.4, 0), Neck = A(0, -0.2, 0) } },
		{ 0.66, { RightShoulder = A(1.3, 0, -0.55), Waist = A(-0.1, 0.4, 0) } })
	P.vriska2 = clip({ 0.12, { RightShoulder = A(0.9, 0, -1.0), RightElbow = A(1.5, 0, 0), Waist = A(0, 0.6, 0) } },
		{ 0.3, { RightShoulder = A(1.3, 0, 1.0), RightElbow = A(0, 0, 0), Waist = A(-0.1, -0.6, 0), Neck = A(0, 0.3, 0) } },
		{ 0.66, { RightShoulder = A(1.2, 0, 1.05), Waist = A(-0.1, -0.6, 0) } })
	P.vriska3 = clip({ 0.16, squat({ RightShoulder = A(0.2, 0, 0.6), LeftShoulder = A(0.2, 0, -0.6), RightElbow = A(1.8, 0, 0), LeftElbow = A(1.8, 0, 0), Waist = A(0.25, 0, 0) }, 0.35) },
		{ 0.36, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(2.0, 0, 0.5), LeftShoulder = A(2.0, 0, -0.5), Waist = A(-0.3, 0, 0), Neck = A(-0.1, 0, 0) } },
		{ 0.7, { RightShoulder = A(1.8, 0, 0.5), LeftShoulder = A(1.8, 0, -0.5), Waist = A(-0.25, 0, 0) } })
	P.vriska_heavy = clip({ 0.25, squat({ RightShoulder = A(0.4, 0, 1.3), LeftShoulder = A(0.4, 0, -1.3), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Waist = A(0.3, 0, 0), Neck = A(0.3, 0, 0) }, 0.45) },
		{ 0.42, squat({ RightShoulder = A(1.6, 0, 0.9), LeftShoulder = A(1.6, 0, -0.9), Waist = A(-0.35, 0, 0), Neck = A(-0.2, 0, 0) }, 0.35) },
		{ 0.8, squat({ RightShoulder = A(1.5, 0, 0.9), LeftShoulder = A(1.5, 0, -0.9), Waist = A(-0.3, 0, 0) }, 0.3) })
	P.vriska_roll = clip({ 0.18, squat({ RightShoulder = A(-0.7, 0, 0.5), RightElbow = A(0.6, 0, 0), LeftShoulder = A(1.1, 0, -0.3), Waist = A(-0.1, -0.7, 0), Neck = A(0.1, 0.5, 0) }, 0.4, -0.4) }, -- underarm, like something that matters
		{ 0.36, squat({ RightShoulder = A(1.9, 0, -0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(-0.3, 0, -0.5), Waist = A(-0.2, 0.5, 0), Neck = A(0, -0.3, 0) }, 0.35, 0.5) },
		{ 0.74, { RightShoulder = A(2.2, 0, -0.1), LeftShoulder = A(-0.2, 0, -0.5), Waist = A(-0.05, 0.45, 0), Neck = A(0, -0.3, 0) } })
	P.vriska_ult = clip({ 0.3, { RightShoulder = A(3.0, 0, 0.2), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.3, 0, -0.5), Neck = A(-0.3, 0, 0), Waist = A(0.1, 0.3, 0) } },
		{ 0.6, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(3.1, 0, 0.1), LeftShoulder = A(0.5, 0, -0.9), Neck = A(-0.45, 0, 0), Waist = A(0.2, 0.3, 0) } },
		{ 0.68, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(1.3, 0, -0.6), LeftShoulder = A(0.4, 0, -0.9), Neck = A(0.1, 0, 0), Waist = A(-0.2, -0.3, 0) } },
		{ 0.95, { RightShoulder = A(1.2, 0, -0.6), Waist = A(-0.15, -0.3, 0) } })
	IDLE.vriska = function(t) return { Waist = A(0, 0.25, 0), Neck = A(-0.08, -0.2, math.sin(t * 0.9) * 0.06), RightShoulder = A(0.1, 0, 0.5), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.3 + math.sin(t * 2) * 0.05, 0, -0.2), LeftElbow = A(1.2, 0, 0) } end
	IDLE.vriska_ready = function(t)
		return { RightShoulder = A(0.9, 0, 0.3), RightElbow = A(1.4 + math.sin(t * 4) * 0.15, 0, 0), LeftShoulder = A(0.5, 0, -0.5), Waist = A(0, -0.3, 0), Neck = A(0, 0.25, 0), Root = CFrame.new(0, math.sin(t * 2) * 0.05, 0) }
	end

	local function vriskaSwing(d) -- out of her hand and onto whoever it is for; `rolled` says what came up
		local char, root = d.char, rootOf(d.char)
		if not root or not d.to then return end
		local out = d.heavy and 0.13 or 0.08
		pose(char, d.heavy and "vriska_roll" or "vriska" .. ((d.combo or 1) == 2 and 2 or 1), d.heavy and 0.55 or 0.34)
		snd(char, "swoosh", d.heavy and 0.22 or 0.16, d.heavy and 0.9 or 1.3)
		task.delay(out, function()
			if not root.Parent then return end
			local o = flat(root)
			local from = T.hand(char) or (o * CF(d.combo == 2 and -0.8 or 0.8, 0.8, -1)).Position
			die(from, d.to + V(0, -0.6, 0), d.heavy and 1.7 or 0.8, CERU, nil, (d.wait or 0.3) - out)
		end)
	end
	local vriskaAct = {
		rolled = function(d) -- the number, and how much good it did
			local n, big = d.n, d.big
			local lucky = n == 8
			letter(d.pos + V(0, big and 3.4 or 2.6, 0), tostring(n), lucky and LIGHT or "FFFFFF", (big and 3 or 1.5) + n * 0.18, big and 0.6 or 0.35, math.random(-12, 12))
			local h = hoop(CF(d.pos + V(0, FEET + 0.3, 0)), 0.5, lucky and LIGHT or CERU, 0.25, 0.1)
			every(0.16, function(t) h:set(CF(d.pos + V(0, FEET + 0.3, 0)), 0.5 + (big and 5.5 or 2) * t / 0.16) end, function() h:fade(0.15) end)
			for i = 1, n do -- one ray a pip
				local a = i / n * TAU + 0.3
				local dir = V(math.cos(a), 0.35, math.sin(a))
				stroke(d.pos + dir * 0.8, d.pos + dir * (big and 5 or 2.4), lucky and LIGHT or STRING, big and 0.3 or 0.18, 0.22, 0.05)
			end
			if lucky then glint(d.pos + V(0, 1, 0), big and 3.5 or 2, LIGHT, 0.4) snd(d.char, "ping", 0.25, 1.5) end
			snd(d.char, big and "kerplunk" or "tick", big and 0.3 or 0.18, 0.9 + n * 0.08)
			if big and mine(d.char) then api().shake(0.12 + n * 0.02, 0.12) api().punch(2) end
		end,
	}

	local vriskaCast = {
		["Fluorite Octet"] = function(char, root)
			pose(char, "vriska3", 0.5)
			task.delay(0.12, function()
				if not root.Parent then return end
				local o = flat(root)
				for i = 1, 8 do -- eight of them, fanned
					local a = (i - 4.5) * 0.12
					die((o * CF(0, 1, -1)).Position, (o * A(0, a, 0) * CF(0, 0.5, -16)).Position, 0.5, i % 2 == 0 and CERU or "0A7FB5")
				end
				snd(char, "tick", 0.2, 1.3)
			end)
		end,
		["Mind Control"] = function(char, root)
			pose(char, "vriska_ult", 0.6)
			local o = flat(root)
			local bar = (o * CF(0, 7, -9)).Position
			stroke(bar - o.RightVector * 1.5, bar + o.RightVector * 1.5, CERU, 0.25, 0.8, 0) -- the puppeteer's cross
			stroke(bar - o.LookVector * 1.2, bar + o.LookVector * 1.2, CERU, 0.25, 0.8, 0)
			local h = (o * CF(0.6, 3.2, -0.3)).Position
			stroke(h, bar, STRING, 0.08, 0.8, 0.2)
			for i = 1, 5 do -- strings from the cross down to whoever is under it
				local tip = (o * CF((i - 3) * 0.7, 0, -9 + (i % 2) * 0.6)).Position
				stroke(bar + V((i - 3) * 0.5, 0, 0), tip, STRING, 0.06, 0.9, 0.2, i * 0.03)
			end
			snd(char, "ping", 0.2, 0.7)
		end,
		["Steal Luck"] = function(char, root)
			pose(char, "vriska_heavy", 0.55)
			local o = flat(root)
			for i = 1, 14 do -- the light pulled out of them and into her hand
				local from = (o * CF((math.random() - 0.5) * 8, math.random() * 4, -6 - math.random() * 6)).Position
				local mote = bit(V(0.3, 0.3, 0.3), CF(from), hex(LIGHT), 0)
				T.tw(mote, 0.4 + i * 0.02, { CFrame = CF(root.Position + V(0, 1, 0)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				game:GetService("Debris"):AddItem(mote, 0.45 + i * 0.02)
			end
			task.delay(0.5, function() if root.Parent then letter(root.Position + V(0, 4, 0), "8", LIGHT, 3, 0.6, -8) ring(feetOf(root), 1, 5, LIGHT, 0.3, 0.3) end end)
			snd(char, "ping", 0.25, 1.3, 0.45)
		end,
	}

	local function vriskaUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		local jackpot = d.name == "FLUORITE JACKPOT"
		pose(char, "vriska_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(205, 230, 255), Saturation = -0.2, Contrast = 0.2 }, 0.4, 1.5, 0.4)
		legs(root, 3, CERU, 1.6, 0.2)
		snd(char, "bass", 0.35, 0.8)
		local centre = (o * CF(0, FEET + 0.4, -12)).Position
		local n = jackpot and 16 or 8
		-- the roll: the dice come down out of the sky into a ring, every one landing on an 8
		for i = 1, n do
			task.delay(0.5 + i * (jackpot and 0.05 or 0.09), function()
				if not root.Parent then return end
				local a = i / n * TAU
				local r = jackpot and (i % 2 == 0 and 9 or 5) or 7
				local at = centre + V(math.cos(a) * r, 0, math.sin(a) * r)
				die(at + V(math.random() * 2 - 1, 22, math.random() * 2 - 1), at, 1.4, i % 2 == 0 and CERU or "0A7FB5", function(p)
					letter(p + V(0, 2.2, 0), "8", LIGHT, 2.4, 1.0, math.random(-12, 12))
					snd(char, "kerplunk", 0.15, 1.2 + (i % 4) * 0.1)
				end)
			end)
		end
		task.delay(1.7, function()
			if not root.Parent then return end
			if jackpot then letter(centre + V(0, 9, 0), "8888888", LIGHT, 18, 0.9, -4) end
			ring(centre, 1, jackpot and 18 or 14, LIGHT, 0.8, 0.4)
			ring(centre + V(0, 0.2, 0), 1, jackpot and 14 or 10, CERU, 0.5, 0.45)
			for i = 1, 10 do local a = i / 10 * TAU stroke(centre, centre + V(math.cos(a) * 12, 10, math.sin(a) * 12), LIGHT, 0.4, 0.5, 0.1, i * 0.01) end -- the light, stolen and let out at once
			api().flash(centre + V(0, 1, 0), LIGHT, 11)
			snd(char, "thunder", 0.3, 1.3)
			snd(char, "ping", 0.35, 1.1)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(1.5, 3.6, -2.5), V(2, 4, -3), V(7, 5, 2), V(10, 12, -4), V(9, 14, -6) },
			{ V(0, 3.5, 0), V(0, 4, 0), V(0, 1, -12), V(0, 0, -12), V(0, 0, -12) }, 62)
	end
	for _, name in { "vriska1", "vriska2", "vriska_roll" } do Poses.solo[P[name]] = true end
	add("vriska", { swing = vriskaSwing, act = vriskaAct, cast = vriskaCast, ult = vriskaUlt, page = { line = "[S] VRISKA: ROLL THE 8IG ONE.", hit = 1.7 } })

	------------------------------------------------------------------ TEREZI, Seer of Mind
	local TEAL, CHALK, CRED, MINT = "008282", "F0F0E6", "E0262A", "3CE0C8"

	local function chalk(a, b, color, w, dur, delay) -- a chalk line: a bundle of rough strokes, never quite on top of each other
		for i = 1, 3 do
			local j = V((math.random() - 0.5) * 0.16, (math.random() - 0.5) * 0.16, (math.random() - 0.5) * 0.16)
			stroke(a + j, b - j, i == 2 and CHALK or color, w * (i == 2 and 0.5 or 0.8), dur, 0.15 + i * 0.1, (delay or 0) + i * 0.012)
		end
	end
	local function chevron(at, dir, s, color, dur) -- the dragon's jaw at the end of a line
		local side = dir:Cross(V(0, 1, 0))
		if side.Magnitude < 0.1 then side = V(1, 0, 0) end
		side = side.Unit
		chalk(at, at - dir * s + side * s * 0.6, color, 0.18, dur)
		chalk(at, at - dir * s - side * s * 0.6, color, 0.18, dur)
	end
	local function scent(at, color, h, delay) -- a scent trail rising and wavering
		task.delay(delay or 0, function()
			local prev = at
			for i = 1, 7 do
				local p = at + V(math.sin(i * 1.3) * 0.5, i * h / 7, math.cos(i * 0.9) * 0.3)
				stroke(prev, p, color, 0.14, 0.6, 0.3, i * 0.04)
				prev = p
			end
		end)
	end

	P.terezi1 = clip({ 0.1, { RightShoulder = A(0.2, 0, 0.3), RightElbow = A(1.5, 0, 0), LeftShoulder = A(0.3, 0, -0.2), Waist = A(0, 0.5, 0), Neck = A(0.15, -0.3, 0) } },
		{ 0.28, { RightShoulder = A(1.4, 0, -1.1), RightElbow = A(0.05, 0, 0), Waist = A(-0.05, -0.5, 0), Neck = A(0.15, 0.3, 0) } },
		{ 0.62, { RightShoulder = A(1.3, 0, -1.15), Waist = A(-0.05, -0.5, 0), Neck = A(0.15, 0.3, 0) } })
	P.terezi2 = clip({ 0.1, { RightShoulder = A(1.2, 0, -1.1), RightElbow = A(0.6, 0, 0), Waist = A(0, -0.5, 0) } },
		{ 0.28, { RightShoulder = A(1.5, 0, 0.9), RightElbow = A(0, 0, 0), Waist = A(-0.05, 0.6, 0), Neck = A(0.15, -0.3, 0) } },
		{ 0.62, { RightShoulder = A(1.4, 0, 0.95), Waist = A(-0.05, 0.6, 0) } })
	P.terezi3 = clip({ 0.14, squat({ RightShoulder = A(0.4, 0, 0.2), RightElbow = A(1.9, 0, 0), LeftShoulder = A(0.6, 0, -0.9), Waist = A(0.1, 0.5, 0), Neck = A(0.2, -0.3, 0) }, 0.35, 0.5) },
		{ 0.3, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.2, 0, -1.2), Waist = A(-0.2, 0.3, 0), Neck = A(0.2, 0, 0) }, 0.5, 0.9) },
		{ 0.7, squat({ RightShoulder = A(1.5, 0, 0), LeftShoulder = A(-0.2, 0, -1.2), Waist = A(-0.15, 0.3, 0) }, 0.45, 0.9) })
	P.terezi_wait = clip({ 0.1, squat({ RightShoulder = A(0.5, 0, 0.5), RightElbow = A(1.5, 0, 0), LeftShoulder = A(0.9, 0, 0.7), LeftElbow = A(1.1, 0, 0), Waist = A(0, -0.4, 0), Neck = A(-0.35, 0.3, 0) }, 0.3, 0.4) }, -- a hand on each end of the cane, nose up
		{ 0.5, squat({ RightShoulder = A(0.55, 0, 0.5), RightElbow = A(1.5, 0, 0), LeftShoulder = A(0.95, 0, 0.7), LeftElbow = A(1.1, 0, 0), Waist = A(0, -0.45, 0), Neck = A(-0.4, -0.2, 0.1) }, 0.34, 0.4) },
		{ 0.94, squat({ RightShoulder = A(0.5, 0, 0.5), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.9, 0, 0.7), LeftElbow = A(1.1, 0, 0), Waist = A(0, -0.5, 0), Neck = A(-0.3, 0.3, 0) }, 0.38, 0.4) })
	P.terezi_answer = clip({ 0.1, squat({ RightShoulder = A(1.2, 0, -1.3), RightElbow = A(0.5, 0, 0), Waist = A(-0.1, 0.8, 0), Neck = A(0.1, -0.4, 0) }, 0.4, 0.3) },
		spinKeys(0.14, 0.42, 1, 0.2, { RightShoulder = A(1.57, 0, 1.2), LeftShoulder = A(0.3, 0, -0.9), Neck = A(0.1, 0, 0) }),
		{ 0.6, squat({ RightShoulder = A(1.4, 0, 1.4), LeftShoulder = A(0.2, 0, -1.0), Waist = A(-0.15, -0.5, 0), Neck = A(0.2, 0.4, 0) }, 0.5, 0.6) },
		{ 0.82, squat({ RightShoulder = A(1.3, 0, 1.4), LeftShoulder = A(0.2, 0, -1.0), Waist = A(-0.1, -0.5, 0), Neck = A(0.2, 0.4, 0) }, 0.45, 0.6) })
	P.terezi_ult = clip({ 0.25, { RightShoulder = A(0.3, 0, 0.3), RightElbow = A(1.4, 0, 0), Neck = A(-0.5, 0, 0), Waist = A(0.15, 0, 0) } }, -- she tilts her head up and sniffs
		{ 0.55, { RightShoulder = A(2.9, 0, 0.2), RightElbow = A(0.2, 0, 0), Neck = A(-0.3, 0.2, 0), Waist = A(0.2, 0, 0) } },
		{ 0.66, squat({ RightShoulder = A(1.0, 0, 0.2), Neck = A(0.2, 0, 0), Waist = A(-0.4, 0, 0) }, 0.45) },
		{ 0.94, squat({ RightShoulder = A(0.9, 0, 0.2), Waist = A(-0.35, 0, 0) }, 0.4) })
	IDLE.terezi = function(t) return { Neck = A(-0.15 + math.sin(t * 2.5) * 0.04, math.sin(t * 0.7) * 0.4, 0), RightShoulder = A(0.3, 0, 0.1), RightElbow = A(0.7, 0, 0), Waist = A(0, 0, math.sin(t * 0.8) * 0.03) } end
	IDLE.terezi_ready = function(t)
		return { RightShoulder = A(1.1, 0, 0.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.1, 0, -0.5), Waist = A(0, 0.6, 0), Neck = A(-0.1, -0.4 + math.sin(t * 1.6) * 0.15, 0), Root = CFrame.new(0, math.sin(t * 3) * 0.03, 0) }
	end

	local function dragon(char, root) -- a snaking chalk line forward with a jaw on the end
		local o = flat(root)
		local prev = (o * CF(0.5, 1, -1)).Position
		for i = 1, 7 do
			local p = (o * CF(math.sin(i * 1.4) * 1.2, 1 + math.cos(i) * 0.3, -1 - i * 1.6)).Position
			chalk(prev, p, i % 2 == 0 and TEAL or CRED, 0.3, 0.4, i * 0.01)
			prev = p
		end
		chevron(prev, o.LookVector, 1.2, CRED, 0.45)
	end
	local function tereziSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then -- she stands there, and smells it coming
			pose(char, "terezi_wait", (d.over or 0.6) + 0.06)
			local o = flat(root)
			for i = 1, 6 do -- what is in the air, coming to her
				local a = i / 6 * TAU
				scent((o * CF(math.cos(a) * 4, FEET + 0.6, math.sin(a) * 4)).Position, i % 2 == 0 and MINT or CRED, 4, i * 0.05)
			end
			local h = hoop(CF(feetOf(root)), 4, TEAL, 0.18, 0.25)
			every(d.over or 0.6, function(t) h:set(CF(feetOf(root)), 4 - 2.4 * t / (d.over or 0.6)) end, function() h:fade(0.1) end)
			snd(char, "tick", 0.18, 1.2)
			return
		end
		local combo = d.combo or 1
		pose(char, "terezi" .. combo, combo == 3 and 0.45 or 0.32)
		snd(char, combo == 3 and "slash" or "swoosh", 0.16, 1.4 + combo * 0.05)
		task.delay(0.08, function()
			if not root.Parent then return end
			local o = flat(root)
			if combo == 3 then
				local a, b = (o * CF(0.4, 0.9, -1)).Position, (o * CF(0.4, 0.9, -9)).Position
				chalk(a, b, TEAL, 0.25, 0.35)
				chevron(b, o.LookVector, 0.9, CRED, 0.35)
			else
				local s = combo == 1 and 1 or -1
				chalk((o * CF(s * 2.4, 2.4, -2.5)).Position, (o * CF(-s * 2.4, -0.4, -2.5)).Position, TEAL, 0.25, 0.3)
				chalk((o * CF(s * 1.8, 1.6, -2.7)).Position, (o * CF(-s * 0.6, 0.7, -2.7)).Position, CRED, 0.15, 0.3, 0.04)
			end
		end)
	end
	local tereziAct = {
		answer = function(d, root) -- there it is
			local char = d.char
			pose(char, "terezi_answer", 0.6)
			local at = root.Position + V(0, 0.8, 0)
			local prev
			for i = 0, 14 do -- a chalk circle, all the way round her
				local a = i / 14 * TAU
				local p = at + V(math.cos(a) * 8, math.sin(a * 3) * 0.3, math.sin(a) * 8)
				if prev then chalk(prev, p, i % 3 == 0 and CRED or TEAL, 0.4, 0.4, i * 0.008) end
				prev = p
			end
			local f = flat(root)
			for i = 0, 3 do local cf = f * A(0, i * math.pi / 2, 0) chevron((cf * CF(0, 0.8, -9.5)).Position, cf.LookVector, 1.4, CRED, 0.4) end
			glint(at + V(0, 1.4, 0), 2.2, "FFFFFF", 0.3)
			snd(char, "glass", 0.25, 1.5)
			snd(char, "slash", 0.35, 0.85, 0.05)
			if mine(char) then api().shake(0.25, 0.16) api().punch(4) end
		end,
		draw = function(d, root) -- nothing came, so she does
			pose(d.char, "terezi3", 0.45)
			dragon(d.char, root)
			snd(d.char, "lunge", 0.25, 1.0)
			if mine(d.char) then api().shake(0.14, 0.1) api().punch(2) end
		end,
	}

	local tereziCast = {
		["Dragon Cane Draw"] = function(char, root)
			pose(char, "terezi3", 0.55)
			local o = flat(root)
			for i, a in { -0.5, 0, 0.5 } do
				task.delay(0.1 + i * 0.06, function()
					if not root.Parent then return end
					local cf = o * CF(0, 1, -4.5) * A(0, 0, a + math.pi / 2)
					chalk((cf * CF(-3.5, 0, 0)).Position, (cf * CF(3.5, 0, 0)).Position, i == 2 and CRED or TEAL, 0.3, 0.4)
					snd(char, "slash", 0.2, 1.2 + i * 0.08)
				end)
			end
		end,
		["Scent of Guilt"] = function(char, root)
			pose(char, "terezi_ult", 0.5)
			local at = (flat(root) * CF(0, FEET + 0.3, -9)).Position
			chalk(at + V(-1.2, 0, -1.2), at + V(1.2, 0, 1.2), CRED, 0.3, 1.2) -- marked with an X
			chalk(at + V(1.2, 0, -1.2), at + V(-1.2, 0, 1.2), CRED, 0.3, 1.2)
			for i = 1, 5 do scent(at + V((math.random() - 0.5) * 2, 0, (math.random() - 0.5) * 2), i % 2 == 0 and CRED or MINT, 4, i * 0.1) end
			snd(char, "ping", 0.18, 1.6)
		end,
	}

	local function tereziUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "terezi_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(200, 255, 245), Saturation = -0.5, Contrast = 0.2 }, 0.4, 1.5, 0.4)
		local at = (o * CF(0, FEET + 0.3, -11)).Position
		for i = 1, 8 do scent(at + V((math.random() - 0.5) * 8, 0, (math.random() - 0.5) * 8), i % 2 == 0 and CRED or MINT, 5, 0.1 + i * 0.06) end
		snd(char, "ping", 0.25, 1.4)
		-- the scales: drawn over the guilty in chalk, and they tip
		local top = at + V(0, 11, 0)
		local beamL, beamR = top - o.RightVector * 4, top + o.RightVector * 4
		local tilt = 0
		local function draw(t)
			local dy = math.sin(tilt) * 4
			local l, r = beamL + V(0, -dy, 0), beamR + V(0, dy, 0)
			chalk(l, r, TEAL, 0.3, 0.12)
			chalk(top, top + V(0, -3, 0), TEAL, 0.25, 0.12)
			for _, e in { l, r } do
				stroke(e, e + V(-1, -3, 0), CHALK, 0.08, 0.12, 0.3) stroke(e, e + V(1, -3, 0), CHALK, 0.08, 0.12, 0.3)
			end
			return l, r
		end
		local last = 0
		every(1.4, function(t)
			if t - last < 0.1 then return end
			last = t
			tilt = math.min(1, math.max(0, t - 0.6) * 1.5) * 0.35
			local l, r = draw(t)
			hoop(CF(l + V(0, -3, 0)), 1.1, CRED, 0.15, 0.2):fade(0.1)
			hoop(CF(r + V(0, -3, 0)), 1.1, TEAL, 0.15, 0.2):fade(0.1)
		end)
		snd(char, "tick", 0.3, 0.7, 0.6)
		-- the gavel: a chalk block that comes down, and the sentence
		task.delay(1.4, function()
			if not root.Parent then return end
			local head = (CF(at + V(0, 6, 0)) * A(0, math.atan2(o.LookVector.X, o.LookVector.Z), 0))
			for _, y in { 6, 3, 0.8 } do
				task.delay((6 - y) * 0.015, function()
					local c = CF(at + V(0, y, 0)) * head.Rotation
					chalk((c * CF(-2, 0.7, 0)).Position, (c * CF(2, 0.7, 0)).Position, CRED, 0.35, 0.25)
					chalk((c * CF(-2, -0.7, 0)).Position, (c * CF(2, -0.7, 0)).Position, CRED, 0.35, 0.25)
				end)
			end
		end)
		task.delay(1.6, function()
			if not root.Parent then return end
			ring(at, 1, 18, CRED, 0.7, 0.4)
			ring(at + V(0, 0.2, 0), 1, 14, TEAL, 0.4, 0.45)
			letter(at + V(0, 8, 0), "GU1LTY", CRED, 12, 0.9, -6)
			api().flash(at + V(0, 1, 0), CRED, 10)
			snd(char, "kerplunk", 0.45, 0.6)
			snd(char, "thunder", 0.3, 1.4)
			if mine(char) then api().shake(0.5, 0.3) end
		end)
		filmUlt(root, DUR, o, { V(0.8, 2, -2.5), V(1, 2.1, -3), V(6, 6, -4), V(9, 10, -6), V(8, 9, -6) },
			{ V(0, 2, 0), V(0, 2.4, 0), V(0, 6, -11), V(0, 3, -11), V(0, 2, -11) }, 62)
	end
	for _, name in { "terezi1", "terezi2", "terezi3", "terezi_wait", "terezi_answer" } do Poses.solo[P[name]] = true end
	add("terezi", { swing = tereziSwing, act = tereziAct, cast = tereziCast, ult = tereziUlt, page = { line = "[S] TEREZI: P4SS JUDGM3NT. >:]", hit = 1.6 } })

	------------------------------------------------------------------ EQUIUS, Heir of Void
	local NAVY, SWEAT, CRACK, SLAB, VOIDC, BOW = "000056", "8FD3FF", "141414", "6B6B70", "2A2A60", "5A3B22"

	local function sweat(at, n) -- drops flung off him
		for i = 1, n do
			local dp = ball(at + V((math.random() - 0.5), math.random() * 0.6, (math.random() - 0.5)), 0.22, SWEAT, 0.1)
			local to = dp.Position + V((math.random() - 0.5) * 4, 1 + math.random() * 1.5, (math.random() - 0.5) * 4)
			T.tw(dp, 0.25, { CFrame = CF(to) })
			task.delay(0.25, fadeOut, dp, 0.25, { CFrame = CF(to - V(0, 1.5, 0)) })
		end
	end
	local function cracks(at, n, len) -- black cracks running out across the floor from a point
		for i = 1, n do
			local a = i / n * TAU + math.random() * 0.4
			local prev = at
			for k = 1, 3 do
				local p = at + V(math.cos(a + (math.random() - 0.5) * 0.6) * len * k / 3, 0, math.sin(a + (math.random() - 0.5) * 0.6) * len * k / 3)
				ink(prev, p, CRACK, 0.2 - k * 0.04, 0.9, k * 0.03)
				prev = p
			end
		end
	end
	local function slab(at, s, up, life) -- a piece of floor that lifts and tilts
		local p = api().part({ Size = V(s, 0.4, s * 0.8), CFrame = CF(at - V(0, 0.4, 0)), Color = hex(SLAB), Material = "Slate", Parent = T.folder })
		T.tw(p, 0.18, { CFrame = CF(at + V(0, up, 0)) * A(math.random() * 0.8 - 0.4, math.random() * 3, math.random() * 0.8 - 0.4) }, Enum.EasingStyle.Back)
		task.delay(life, fadeOut, p, 0.3, { CFrame = CF(at - V(0, 0.6, 0)) })
	end
	local function knuckle(cf, r, color) -- the shock ring at the fist, standing up across the punch
		local h = hoop(cf * UPRIGHT, r * 0.3, color, 0.3, 0)
		every(0.2, function(t) h:set(cf * CF(0, 0, -t * 4) * UPRIGHT, r * (0.3 + t / 0.2 * 0.7)) end, function() h:fade(0.12) end)
	end

	P.equius1 = clip({ 0.12, squat({ RightShoulder = A(0.3, 0, 0.3), RightElbow = A(2.0, 0, 0), LeftShoulder = A(0.8, 0, -0.3), LeftElbow = A(1.6, 0, 0), Waist = A(0, -0.4, 0) }, 0.35, 0.3) },
		{ 0.26, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(0.6, 0, -0.3), LeftElbow = A(1.8, 0, 0), Waist = A(-0.1, 0.4, 0) }, 0.4, 0.4) },
		{ 0.6, squat({ RightShoulder = A(1.5, 0, 0), LeftShoulder = A(0.6, 0, -0.3), LeftElbow = A(1.8, 0, 0), Waist = A(-0.1, 0.4, 0) }, 0.35, 0.4) })
	P.equius2 = clip({ 0.12, squat({ LeftShoulder = A(0.3, 0, -0.3), LeftElbow = A(2.0, 0, 0), RightShoulder = A(0.8, 0, 0.3), RightElbow = A(1.6, 0, 0), Waist = A(0, 0.4, 0) }, 0.35, -0.3) },
		{ 0.26, squat({ LeftShoulder = A(1.57, 0, 0), LeftElbow = A(0, 0, 0), RightShoulder = A(0.6, 0, 0.3), RightElbow = A(1.8, 0, 0), Waist = A(-0.1, -0.4, 0) }, 0.4, -0.4) },
		{ 0.6, squat({ LeftShoulder = A(1.5, 0, 0), RightShoulder = A(0.6, 0, 0.3), RightElbow = A(1.8, 0, 0), Waist = A(-0.1, -0.4, 0) }, 0.35, -0.4) })
	P.equius3 = clip({ 0.2, squat({ RightShoulder = A(-0.6, 0, 0.4), RightElbow = A(1.8, 0, 0), LeftShoulder = A(1.0, 0, -0.4), Waist = A(0.2, -0.9, 0), Neck = A(0, 0.5, 0) }, 0.55, 0.6) },
		{ 0.36, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.4, 0, -0.5), Waist = A(-0.3, 0.6, 0), Neck = A(0, -0.2, 0) }, 0.6, 0.9) },
		{ 0.76, squat({ RightShoulder = A(1.5, 0, 0), LeftShoulder = A(-0.4, 0, -0.5), Waist = A(-0.25, 0.6, 0) }, 0.55, 0.9) })
	P.equius_draw = clip({ 0.2, squat({ LeftShoulder = A(1.5, 0, -0.5), RightShoulder = A(1.4, 0, -0.5), RightElbow = A(0.6, 0, 0), Waist = A(0, -0.8, 0), Neck = A(0, 0.75, 0) }, 0.3, -0.4) },
		{ 0.5, squat({ LeftShoulder = A(1.55, 0, -0.75), RightShoulder = A(1.3, 0, 0.7), RightElbow = A(2.2, 0, 0), Waist = A(0.05, -0.9, 0), Neck = A(0.05, 0.85, 0) }, 0.45, -0.5) },
		{ 0.58, squat({ LeftShoulder = A(1.0, 0, -0.9), RightShoulder = A(2.6, 0, 0.7), RightElbow = A(1.2, 0, 0), Waist = A(0.2, -0.6, 0), Neck = A(0.2, 0.5, 0) }, 0.4, -0.4) }, -- well
		{ 0.7, squat({ RightShoulder = A(1.3, 0, -0.2), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.4, 0, -0.5), Waist = A(-0.4, 0.7, 0), Neck = A(0.2, -0.5, 0) }, 0.6, 0.8) },
		{ 0.88, squat({ RightShoulder = A(1.0, 0, -0.3), LeftShoulder = A(-0.3, 0, -0.5), Waist = A(-0.35, 0.65, 0), Neck = A(0.2, -0.5, 0) }, 0.55, 0.8) })
	P.equius_ult = clip({ 0.35, squat({ RightShoulder = A(3.0, 0, 0.3), RightElbow = A(0.6, 0, 0), LeftShoulder = A(3.0, 0, -0.3), LeftElbow = A(0.6, 0, 0), Waist = A(0.35, 0, 0), Neck = A(-0.3, 0, 0) }, 0.2) },
		{ 0.66, squat({ RightShoulder = A(3.1, 0, 0.2), LeftShoulder = A(3.1, 0, -0.2), Waist = A(0.4, 0, 0), Neck = A(-0.4, 0, 0) }, 0.25) },
		{ 0.72, squat({ RightShoulder = A(0.6, 0, 0.2), LeftShoulder = A(0.6, 0, -0.2), Waist = A(-0.8, 0, 0), Neck = A(0.4, 0, 0) }, 1.0) },
		{ 0.95, squat({ RightShoulder = A(0.6, 0, 0.2), LeftShoulder = A(0.6, 0, -0.2), Waist = A(-0.7, 0, 0) }, 0.9) })
	IDLE.equius = function(t) return { Waist = A(0.05, 0, 0), Neck = A(0.05, 0, 0), RightShoulder = A(0, 0, 0.25), LeftShoulder = A(0, 0, -0.25), RightElbow = A(0.2 + math.sin(t * 3) * 0.04, 0, 0), Root = CFrame.new(0, math.sin(t * 1.2) * 0.02, 0) } end
	IDLE.equius_ready = function(t)
		return squat({ RightShoulder = A(0.7, 0, 0.3), RightElbow = A(1.9, 0, 0), LeftShoulder = A(0.9, 0, -0.3), LeftElbow = A(1.7, 0, 0), Waist = A(0.05, -0.3, 0), Neck = A(0.1, 0.25, 0) }, 0.35 + math.sin(t * 1.5) * 0.02, 0.3)
	end

	local function equiusSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "equius_draw", d.over * 1.8)
			snd(char, "tick", 0.2, 0.6)
			local up, dn = bit(V(0.28, 2.6, 0.36), CF(o.Position), hex(BOW), 0, "Wood"), bit(V(0.28, 2.6, 0.36), CF(o.Position), hex(BOW), 0, "Wood")
			local grip = bit(V(0.4, 0.7, 0.45), CF(o.Position), hex(NAVY), 0, "SmoothPlastic")
			local s1, s2 = bit(V(0.07, 1, 0.07), CF(o.Position), hex("F2F2F2"), 0), bit(V(0.07, 1, 0.07), CF(o.Position), hex("F2F2F2"), 0)
			local left, right = char:FindFirstChild("LeftHand"), char:FindFirstChild("RightHand")
			local function span(p, a, b) p.Size = V(0.07, (a - b).Magnitude, 0.07) p.CFrame = CFrame.lookAt((a + b) / 2, b) * A(math.pi / 2, 0, 0) end
			every(d.over, function(t) -- it bends a great deal further than a bow should
				if not (left and left.Parent and right and right.Parent) then return end
				local k = t / d.over
				local at = CFrame.lookAlong(left.Position, d.dir)
				local bend = 0.2 + k * 0.75 + (k > 0.6 and math.sin(t * 90) * 0.05 or 0)
				grip.CFrame = at
				local u, l = at * A(bend, 0, 0), at * A(-bend, 0, 0)
				up.CFrame, dn.CFrame = u * CF(0, 1.5, 0), l * CF(0, -1.5, 0)
				span(s1, (u * CF(0, 2.8, 0)).Position, right.Position)
				span(s2, (l * CF(0, -2.8, 0)).Position, right.Position)
			end, function() for _, p in { up, dn, grip, s1, s2 } do p:Destroy() end end)
			task.delay(d.over * 0.5, function() if root.Parent then sweat(root.Position + V(0, 2.2, 0), 4) end end)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "equius3" or ("equius" .. combo), combo == 3 and 0.55 or 0.34)
		snd(char, "collide", 0.2, 1.1 + combo * 0.05)
		task.delay(combo == 3 and 0.24 or 0.1, function()
			if not root.Parent then return end
			local side = combo == 2 and -0.6 or 0.6
			knuckle(o * CF(side, 0.9, -1.8), combo == 3 and 2.6 or 1.6, NAVY)
			sweat(root.Position + V(0, 2.2, 0), combo == 3 and 4 or 2)
			if combo == 3 then cracks(feetOf(root) + o.LookVector * 3, 5, 2.5) end
		end)
	end

	local equiusAct = {
		snap = function(d, root)
			local from = T.hand(d.char) or root.Position + V(0, 1, 0)
			glint(from, 2.4, "FFFFFF", 0.25)
			letter(root.Position + V(0, 4.4, 0), "SNAP", SWEAT, 4.5, 0.5, -8)
			for i = 1, 6 do -- splinters
				local p = bit(V(0.12, 0.6, 0.12), CF(from) * A(i, i * 2, 0), hex(BOW), 0, "Wood")
				fadeOut(p, 0.5, { CFrame = CF(from + V(math.cos(i) * 3, math.random() * 2 - 1, math.sin(i) * 3)) * A(i * 3, i, 0) })
			end
			snd(d.char, "snap", 0.4, 0.7)
			local half = bit(V(0.45, 3.2, 0.55), CF(from), hex(BOW), 0, "Wood")
			local prev = from
			every(d.dur, function(t)
				local p = from:Lerp(d.pos, t / d.dur)
				half.CFrame = CF(p) * A(-t * 34, 0, 0.3)
				if (p - prev).Magnitude > 1.5 then stroke(prev, p, VOIDC, 0.5, 0.2, 0.25) prev = p end
			end, function()
				fadeOut(half, 0.3, { CFrame = CF(d.pos + V(0, 3, 0)) * A(2, 1, 0) })
				ring(d.pos + V(0, FEET + 0.4, 0), 0.5, 4.5, NAVY, 0.45, 0.22)
				cracks(d.pos + V(0, FEET + 0.2, 0), 5, 3)
				snd(d.char, "collide", 0.35, 0.7)
				if mine(d.char) then api().shake(0.25, 0.15) api().punch(3) end
			end)
		end,
		bowl = function(d) -- one into another
			glint(d.pos + V(0, 0.6, 0), 2, SWEAT, 0.25)
			ring(d.pos, 0.4, 2.6, NAVY, 0.3, 0.16)
			snd(d.char, "collide", 0.25, 1.2)
		end,
	}

	local equiusCast = {
		["STRONG Punch"] = function(char, root)
			pose(char, "equius3", 0.6)
			task.delay(0.24, function()
				if not root.Parent then return end
				local o = flat(root)
				for i = 0, 2 do knuckle(o * CF(0.6, 0.9, -2 - i * 1.5), 2.5 + i * 0.8, i == 1 and SWEAT or NAVY) end
				local at = feetOf(root) + o.LookVector * 5
				cracks(at, 8, 5)
				for i = 1, 6 do slab(at + V((math.random() - 0.5) * 6, 0, (math.random() - 0.5) * 6), 1.6, 1, 0.7) end
				letter(at + V(0, 5, 0), "STRONG", NAVY, 9, 0.7, 6)
				sweat(root.Position + V(0, 2, 0), 8)
				snd(char, "collide", 0.4, 0.6)
				if mine(char) then api().shake(0.3, 0.18) api().punch(4) end
			end)
		end,
		["Brute Charge"] = function(char, root)
			pose(char, "equius1", 0.5)
			local from = feetOf(root)
			task.delay(0.25, function()
				if not root.Parent then return end
				local to = feetOf(root)
				local dir = (to - from).Magnitude > 0.5 and (to - from).Unit or flat(root).LookVector
				local n = math.max(2, math.floor((to - from).Magnitude / 2.5))
				for i = 1, n do -- horseshoes stamped down the line
					local at = from:Lerp(to, i / n) + dir:Cross(V(0, 1, 0)).Unit * (i % 2 == 0 and 0.7 or -0.7)
					arc(CFrame.lookAt(at, at + dir), 0.6, 0.3, math.pi - 0.3, CRACK, 0.18, 0, true):fade(1, 0.3)
				end
				T.smoke(to, "9A9A9A", 8, 2, 6, 0.6)
				knuckle(flat(root) * CF(0, 1, -1.5), 3, NAVY)
				snd(char, "collide", 0.3, 0.8)
			end)
			snd(char, "lunge", 0.25, 0.7)
		end,
	}

	local function equiusUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "equius_ult", DUR)
		T.grade(root.Position, 80, { Brightness = -0.12, Saturation = -0.4, TintColor = Color3.fromRGB(200, 205, 255), Contrast = 0.25 }, 0.4, 1.4, 0.4)
		snd(char, "bass", 0.4, 0.6)
		for i = 0, 5 do task.delay(i * 0.2, sweat, root.Position + V(0, 2.5, 0), 3) end
		-- the Void gathers behind the raised fists: dark rings pulling in
		for i = 0, 3 do
			task.delay(0.2 + i * 0.25, function()
				if not root.Parent then return end
				local h = hoop(o * CF(0, 6, 0.5) * UPRIGHT, 5, VOIDC, 0.4, 0.2, true)
				every(0.3, function(t) h:set(o * CF(0, 6, 0.5) * UPRIGHT, 5 * (1 - t / 0.3) + 0.3) end, function() h:fade(0.05) end)
			end)
		end
		-- the haymaker into the floor: a fissure runs out ahead and the floor stands up along it
		task.delay(1.6, function()
			if not root.Parent then return end
			local start = feetOf(root) + o.LookVector * 2
			local prev = start
			for k = 1, 12 do
				local p = start + o.LookVector * k * 2.6 + o.RightVector * math.sin(k * 1.7) * 0.9
				ink(prev, p, CRACK, 0.6 - k * 0.03, 1.2, k * 0.03)
				task.delay(k * 0.03, function()
					for s = -1, 1, 2 do slab(p + o.RightVector * s * (1 + math.random()), 1.8 + math.random(), 1.2 + math.random(), 0.9) end
					if k % 3 == 0 then T.smoke(p, "8C8C90", 4, 2.5, 5, 0.7) end
				end)
				prev = p
			end
			cracks(start, 9, 6)
			letter(start + V(0, 6, 0), "D --> STRONG", NAVY, 14, 0.9, -5)
			api().flash(start + V(0, 1, 0), "FFFFFF", 9)
			snd(char, "collide", 0.5, 0.5)
			snd(char, "thunder", 0.35, 0.9, 0.05)
			if mine(char) then api().shake(0.7, 0.45) end
		end)
		filmUlt(root, DUR, o, { V(-2, 1, -4), V(-2.5, 0.8, -5), V(-4, 0.6, -6), V(-8, 6, -14), V(-10, 9, -18) },
			{ V(0, 4, 0), V(0, 5, 0), V(0, 2, 0), V(0, 0, -16), V(0, 0, -24) }, 66)
	end
	for _, name in { "equius1", "equius2", "equius3", "equius_draw" } do Poses.solo[P[name]] = true end
	add("equius", { swing = equiusSwing, act = equiusAct, cast = equiusCast, ult = equiusUlt, page = { line = "[S] EQUIUS: D --> STRONG.", hit = 1.6 } })

	------------------------------------------------------------------ GAMZEE, Bard of Rage
	local INDIGO, PAINT, CLUB, RAGE, MIRTH = "2B0057", "F4F4F4", "C9C9D6", "8A00E6", "FF4FA0"

	local function wobble(cf, r, color, w, dur, amp) -- a ring that won't stay round
		local n, h = 16, {}
		every(dur, function(t)
			local rr = r * (0.3 + 0.7 * T.ease(t / dur))
			for i = 1, n do
				local a0, a1 = (i - 1) / n * TAU, i / n * TAU
				local function at(a) local q = rr * (1 + math.sin(a * 5 + t * 18) * (amp or 0.12)) return cf * V(math.cos(a) * q, 0, math.sin(a) * q) end
				if not h[i] then h[i] = { T.att(CF(at(a0))), T.att(CF(at(a1))) } h[i][3] = T.beam(h[i][1], h[i][2], i % 2 == 0 and color or PAINT, w, 0.1) end
				h[i][1].CFrame, h[i][2].CFrame = CF(at(a0)), CF(at(a1))
				h[i][3].Width0, h[i][3].Width1 = w * (1 - t / dur), w * (1 - t / dur)
			end
		end, function() for _, s in h do s[3]:Destroy() s[1]:Destroy() s[2]:Destroy() end end)
	end
	local function club(a, b, spin, dur, color) -- a juggling club flying from a to b, end over end (handle, body, a stripe)
		local body = bit(V(0.45, 1.4, 0.45), CF(a), hex(color or CLUB), 0, "SmoothPlastic")
		local stripe = bit(V(0.5, 0.18, 0.5), CF(a), hex(RAGE), 0)
		every(dur, function(t)
			local k = t / dur
			local cf = CF(a:Lerp(b, k) + V(0, math.sin(k * math.pi) * 2.5, 0)) * A(spin * t, 0, spin * t * 0.3)
			body.CFrame, stripe.CFrame = cf, cf * CF(0, 0.3, 0)
		end, function() fadeOut(body, 0.15) fadeOut(stripe, 0.15) end)
	end

	P.gamzee1 = clip({ 0.14, { RightShoulder = A(2.8, 0, 0.3), RightElbow = A(0.8, 0, 0), Waist = A(0.15, -0.2, 0.08), Neck = A(0, 0, 0.15) } },
		{ 0.36, { RightShoulder = A(0.9, 0, 0.1), RightElbow = A(0.1, 0, 0), Waist = A(-0.3, 0.1, -0.1), Neck = A(0.1, 0, -0.2) } },
		{ 0.7, { RightShoulder = A(0.8, 0, 0.1), Waist = A(-0.25, 0.1, -0.1), Neck = A(0.1, 0, -0.2) } })
	P.gamzee2 = clip({ 0.14, { LeftShoulder = A(2.8, 0, -0.3), LeftElbow = A(0.8, 0, 0), Waist = A(0.15, 0.2, -0.08), Neck = A(0, 0, -0.15) } },
		{ 0.36, { LeftShoulder = A(0.9, 0, -0.1), LeftElbow = A(0.1, 0, 0), Waist = A(-0.3, -0.1, 0.1), Neck = A(0.1, 0, 0.2) } },
		{ 0.7, { LeftShoulder = A(0.8, 0, -0.1), Waist = A(-0.25, -0.1, 0.1), Neck = A(0.1, 0, 0.2) } })
	P.gamzee3 = clip(spinKeys(0.05, 0.6, 1, 0.6, { RightShoulder = A(1.4, 0, 1.4), LeftShoulder = A(1.4, 0, -1.4), Neck = A(-0.2, 0, 0.2) }),
		{ 0.75, { RightShoulder = A(1.2, 0, 1.2), LeftShoulder = A(1.2, 0, -1.2), Waist = A(-0.1, 0, 0.1) } })
	P.gamzee_juggle = clip({ 0.15, { RightShoulder = A(1.2, 0, 0.3), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.8, 0, -0.3), LeftElbow = A(1.6, 0, 0), Neck = A(-0.4, 0, 0) } },
		{ 0.3, { RightShoulder = A(0.8, 0, 0.3), RightElbow = A(1.6, 0, 0), LeftShoulder = A(1.2, 0, -0.3), LeftElbow = A(1.2, 0, 0), Neck = A(-0.4, 0, 0) } },
		{ 0.45, { RightShoulder = A(1.2, 0, 0.3), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.8, 0, -0.3), LeftElbow = A(1.6, 0, 0), Neck = A(-0.4, 0, 0) } },
		{ 0.62, { RightShoulder = A(2.4, 0, 0.2), RightElbow = A(0.3, 0, 0), Neck = A(-0.1, 0, 0) } },
		{ 0.78, { RightShoulder = A(1.3, 0, -0.2), Waist = A(-0.2, 0.3, 0) } })
	P.gamzee_throw = clip({ 0.24, { Root = CFrame.new(0, 0, 0) * A(0, 0, 0.1), RightShoulder = A(2.9, 0, 0.6), RightElbow = A(1.1, 0, 0), LeftShoulder = A(0.6, 0, -0.5), Waist = A(0.3, -0.6, 0.1), Neck = A(-0.1, 0.5, 0.2) } },
		{ 0.4, { Root = CFrame.new(0, 0, 0) * A(0, 0, -0.1), RightShoulder = A(1.2, 0, -0.3), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.2, 0, -0.6), Waist = A(-0.4, 0.6, -0.1), Neck = A(0.2, -0.4, -0.2) } },
		{ 0.85, { RightShoulder = A(1.0, 0, -0.3), LeftShoulder = A(0, 0, -0.5), Waist = A(-0.2, 0.4, -0.1), Neck = A(0.1, -0.3, -0.25) } })
	P.gamzee_ult = clip({ 0.3, { Root = CFrame.new(0, 0, 0) * A(0, 0, 0.15), RightShoulder = A(0.2, 0, 0.6), LeftShoulder = A(0.2, 0, -0.6), Neck = A(0.6, 0, 0.3), Waist = A(-0.3, 0, 0) } },
		{ 0.62, { Root = CFrame.new(0, 0, 0) * A(0, 0, -0.1), RightShoulder = A(0.6, 0, 1.5), LeftShoulder = A(0.6, 0, -1.5), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Neck = A(-0.6, 0, 0), Waist = A(0.35, 0, 0) } },
		{ 0.7, squat({ RightShoulder = A(0.3, 0, 1.3), LeftShoulder = A(0.3, 0, -1.3), Neck = A(-0.3, 0, 0), Waist = A(-0.2, 0, 0) }, 0.5) },
		{ 0.95, squat({ RightShoulder = A(0.3, 0, 1.2), LeftShoulder = A(0.3, 0, -1.2), Waist = A(-0.15, 0, 0) }, 0.45) })
	IDLE.gamzee = function(t) return { Waist = A(-0.1, 0, math.sin(t * 0.6) * 0.1), Neck = A(0.15, math.sin(t * 0.5) * 0.2, math.sin(t * 0.7 + 1) * 0.25), RightShoulder = A(0, 0, 0.15 + math.sin(t * 0.6) * 0.1), LeftShoulder = A(0, 0, -0.15), Root = CFrame.new(0, 0, 0) * A(0, 0, math.sin(t * 0.6) * 0.05) } end
	IDLE.gamzee_ready = function(t)
		return { RightShoulder = A(0.9 + math.sin(t * 5) * 0.2, 0, 0.3), RightElbow = A(1.3, 0, 0), LeftShoulder = A(0.9 + math.sin(t * 5 + 3) * 0.2, 0, -0.3), LeftElbow = A(1.3, 0, 0), Neck = A(-0.1, 0, math.sin(t * 1.3) * 0.2), Waist = A(0, 0, math.sin(t * 1.3) * 0.08) }
	end

	local function gamzeeSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root)
		if d.heavy then
			pose(char, "gamzee_throw", 0.65)
			snd(char, "whoosh", 0.2, 0.8)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "gamzee3" or ("gamzee" .. combo), combo == 3 and 0.5 or 0.4)
		snd(char, "whoosh", 0.16, 0.9 + combo * 0.05)
		task.delay(combo == 3 and 0.2 or 0.12, function()
			if not root.Parent then return end
			if combo == 3 then
				wobble(o * CF(0, 1, 0), 5, RAGE, 0.35, 0.35)
			else -- an overhead bonk: a lazy loop of an arc coming down, and the ring it leaves wobbles
				local s = combo == 1 and 0.6 or -0.6
				arc(o * CF(s, 1, 0) * A(0, -math.pi / 2, 0) * UPRIGHT, 3.2, -math.pi * 0.9, -math.pi * 0.1, CLUB, 0.4, 0.1):fade(0.25)
				wobble(CF(feetOf(root) + o.LookVector * 3.2 + o.RightVector * s), 2, RAGE, 0.2, 0.3, 0.25)
			end
			snd(char, "kerplunk", 0.15, 1.3)
		end)
	end

	local gamzeeAct = {
		toss = function(d) -- up off somebody's head, and down on it again
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			local a = d.pos + V(0, 1.5, 0)
			local body, stripe = bit(V(0.55, 1.7, 0.55), CF(a), hex(CLUB), 0, "SmoothPlastic"), bit(V(0.6, 0.22, 0.6), CF(a), hex(RAGE), 0)
			every(d.dur, function(t)
				local k = t / d.dur
				local to = r and r.Parent and r.Position + V(0, 1.5, 0) or a
				local cf = CF(a:Lerp(to, k) + V(0, 4 * 8 * k * (1 - k), 0)) * A(t * 14, 0, t * 4)
				body.CFrame, stripe.CFrame = cf, cf * CF(0, 0.35, 0)
			end, function()
				local at = body.Position
				wobble(CF(at - V(0, 0.6, 0)), 1.6, RAGE, 0.2, 0.25, 0.25)
				snd(d.char, "kerplunk", 0.14, 1.6)
				fadeOut(body, 0.2, { CFrame = CF(at + V(1.5, 1.5, 0)) * A(2, 0, 1) }) fadeOut(stripe, 0.2, { CFrame = CF(at + V(1.5, 1.5, 0)) * A(2, 0, 1) })
			end)
		end,
		bounce = function(d, root)
			local home = d.how == "home"
			local a, b = d.from + V(0, 1, 0), d.pos + V(0, 1, 0)
			local body, stripe = bit(V(0.6, 1.9, 0.6), CF(a), hex(CLUB), 0, "SmoothPlastic"), bit(V(0.66, 0.25, 0.66), CF(a), hex(RAGE), 0)
			local prev, high = a, d.how == "up" and 6 or 1.6
			every(d.dur, function(t)
				local k = t / d.dur
				local p = a:Lerp(home and root.Parent and root.Position + V(0.8, 0.5, 0) or b, k) + V(0, 4 * high * k * (1 - k), 0)
				local cf = CF(p) * A(t * 26, 0, t * 5)
				body.CFrame, stripe.CFrame = cf, cf * CF(0, 0.4, 0)
				if (p - prev).Magnitude > 1.2 then stroke(prev, p, RAGE, 0.3, 0.2, 0.3) prev = p end
			end, function()
				body:Destroy() stripe:Destroy()
				if home then snd(d.char, "snap", 0.14, 1.1) return end
				wobble(CF(b), 2.6, RAGE, 0.3, 0.3, 0.25)
				letter(b + V(0, 2.8, 0), "honk", PAINT, 2.6, 0.3, math.random(-16, 16))
				snd(d.char, "spring", 0.22, 0.8 + math.random() * 0.3)
				if mine(d.char) then api().punch(1.5) end
			end)
		end,
	}

	local gamzeeCast = {
		["Juggling Clubs"] = function(char, root)
			pose(char, "gamzee_juggle", 0.8)
			local o = flat(root)
			for i = 0, 2 do -- the cascade, three in the air at once, then all of them thrown
				local l, r = (o * CF(-0.8, 1.5, -0.8)).Position, (o * CF(0.8, 1.5, -0.8)).Position
				task.delay(i * 0.12, club, i % 2 == 0 and l or r, i % 2 == 0 and r or l, 14, 0.3)
			end
			task.delay(0.48, function()
				if not root.Parent then return end
				for i = -1, 1 do club((flat(root) * CF(0.6, 2, -1)).Position, (flat(root) * A(0, i * 0.15, 0) * CF(0, 1, -18)).Position, 20, 0.35) end
				snd(char, "whoosh", 0.25, 1.2)
			end)
		end,
		["HONK"] = function(char, root)
			pose(char, "gamzee_ult", 0.6)
			local at = feetOf(root)
			for i = 0, 2 do task.delay(i * 0.12, wobble, CF(at + V(0, 0.2 + i * 0.4, 0)), 9 + i * 3, i == 1 and PAINT or RAGE, 0.5, 0.5, 0.18) end
			letter(root.Position + V(0, 5, 0), "HONK", PAINT, 8, 0.7, -10)
			snd(char, "spring", 0.4, 0.45)
			snd(char, "bass", 0.3, 1.1, 0.05)
			if mine(char) then api().shake(0.25, 0.2) end
		end,
	}

	local function gamzeeUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "gamzee_ult", DUR)
		T.grade(root.Position, 80, { Brightness = -0.15, Saturation = -0.6, Contrast = 0.35, TintColor = Color3.fromRGB(225, 195, 255) }, 0.6, 1.4, 0.4)
		snd(char, "bass", 0.45, 0.5)
		local feet = feetOf(root)
		-- the mirth slips: clubs orbiting him faster and faster, a rage scrawl underneath, honks from nowhere
		local clubs = {}
		for i = 1, 6 do clubs[i] = { bit(V(0.45, 1.4, 0.45), CF(feet), hex(CLUB), 0, "SmoothPlastic"), bit(V(0.5, 0.18, 0.5), CF(feet), hex(RAGE), 0) } end
		every(1.6, function(t)
			for i, c in clubs do
				local a = i / 6 * TAU + t * t * 6
				local cf = CF(feet + V(math.cos(a) * 4.5, 2.5 + math.sin(a * 2) * 0.6, math.sin(a) * 4.5)) * A(t * 14 + i, 0, 0)
				c[1].CFrame, c[2].CFrame = cf, cf * CF(0, 0.3, 0)
			end
		end, function()
			for _, c in clubs do -- and all six fly out
				local out = c[1].Position + (c[1].Position - feet - V(0, 2.5, 0)).Unit * 14
				fadeOut(c[1], 0.3, { CFrame = CF(out) }) fadeOut(c[2], 0.3, { CFrame = CF(out) })
			end
		end)
		for i = 1, 5 do
			task.delay(0.3 + i * 0.22, function()
				if not root.Parent then return end
				local a = math.random() * TAU
				letter(feet + V(math.cos(a) * 7, 3 + math.random() * 3, math.sin(a) * 7), i % 2 == 0 and "HONK" or "honk", i % 2 == 0 and RAGE or PAINT, 3 + i * 0.4, 0.5, math.random(-20, 20))
				snd(char, "spring", 0.2, 0.5 + i * 0.05)
			end)
		end
		for i = 0, 6 do -- the scrawl: jagged purple lines in under everything
			task.delay(0.4 + i * 0.15, function()
				local a = math.random() * TAU
				local prev = feet
				for k = 1, 4 do
					local p = feet + V(math.cos(a + (k % 2 == 0 and 0.25 or -0.25)) * k * 2.4, 0.1, math.sin(a + (k % 2 == 0 and 0.25 or -0.25)) * k * 2.4)
					stroke(prev, p, RAGE, 0.3, 0.8, 0, k * 0.02)
					prev = p
				end
			end)
		end
		task.delay(1.6, function()
			if not root.Parent then return end
			for i = 0, 3 do task.delay(i * 0.08, wobble, CF(feet + V(0, 0.2, 0)), 16 + i * 5, i % 2 == 0 and RAGE or PAINT, 0.7, 0.55, 0.2) end
			letter(root.Position + V(0, 7, 0), "HONK", RAGE, 16, 0.9, -8)
			for i = 0, 2 do ghost(char, i == 1 and MIRTH or RAGE, 0.6, 0.3 + i * 0.2) end
			api().flash(root.Position + V(0, 1, 0), RAGE, 11)
			snd(char, "thunder", 0.4, 0.8)
			snd(char, "spring", 0.45, 0.35)
			if mine(char) then api().shake(0.55, 0.35) end
		end)
		filmUlt(root, DUR, o, { V(0, 1.2, -3.2), V(0.4, 1, -3.6), V(4, 3, -7), V(10, 8, -10), V(12, 10, -10) },
			{ V(0, 1.9, 0), V(0, 2, 0), V(0, 2, 0), V(0, 1, 0), V(0, 0, 0) }, 58)
	end
	for _, name in { "gamzee1", "gamzee2", "gamzee3", "gamzee_throw" } do Poses.solo[P[name]] = true end
	add("gamzee", { swing = gamzeeSwing, act = gamzeeAct, cast = gamzeeCast, ult = gamzeeUlt, page = { line = "[S] GaMzEe: HoNk.", hit = 1.6 } })

	------------------------------------------------------------------ ERIDAN, Prince of Hope
	local VIOLET, WHITEB, HOPEC, SEA = "6A006A", "F4F0FF", "FFE38A", "3FA8D6"

	local function reticle(cf, r, color, dur, spin) -- crosshairs: a ring, four ticks and a dot
		local h = hoop(cf * UPRIGHT, r, color, r * 0.1, 0.05)
		local ticks = {}
		for i = 0, 3 do ticks[i + 1] = bit(V(r * 0.08, r * 0.55, 0.05), cf, hex(color), 0.05) end
		local dot = bit(V(r * 0.14, r * 0.14, 0.05), cf, hex(WHITEB), 0)
		every(dur, function(t)
			local sp = (spin or 0) * t
			for i, b in ticks do b.CFrame = cf * A(0, 0, sp + i * math.pi / 2) * CF(0, r * 0.95, 0) end
			dot.CFrame = cf
		end, function() h:fade(0.12) for _, b in ticks do fadeOut(b, 0.12) end fadeOut(dot, 0.12) end)
	end
	local function white(a, b, w, dur, delay) -- his science: a white core between violet edges
		stroke(a, b, VIOLET, w * 1.6, dur, 0.25, delay)
		stroke(a, b, WHITEB, w, dur * 0.9, 0, delay)
	end
	local function muzzleOf(char, root, dir)
		local w = char:FindFirstChild("Weapon")
		local m = w and w:FindFirstChild("Muzzle")
		return m and m.Position or root.Position + dir * 2
	end

	local function eridanShot(d) -- it is there as soon as it is fired
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		task.delay(api().fx.RAISED, function()
			if not root.Parent then return end
			local at = muzzleOf(char, root, d.dir)
			reticle(CFrame.lookAt(at + d.dir * 0.8, at + d.dir * 2), 0.7, VIOLET, 0.12, 0)
			white(at, d.to or at + d.dir * math.min(d.len or 40, 60), 0.3, 0.16)
			if d.to then glint(d.to, 1.4, WHITEB, 0.2) end
		end)
	end
	P.eridan_wand = clip({ 0.28, squat({ LeftShoulder = A(2.7, 0, -0.5), LeftElbow = A(1.2, 0, 0), RightShoulder = A(-0.3, 0, 0.5), Waist = A(0.15, 0.6, 0), Neck = A(0, -0.5, 0) }, 0.25, -0.3) }, -- the hand without the rifle in it
		{ 0.44, squat({ LeftShoulder = A(1.5, 0, 0.1), LeftElbow = A(0, 0, 0), RightShoulder = A(-0.5, 0, 0.6), Waist = A(-0.25, -0.6, 0), Neck = A(0.1, 0.5, 0) }, 0.45, 0.6) },
		{ 0.85, squat({ LeftShoulder = A(1.4, 0, 0.1), RightShoulder = A(-0.4, 0, 0.6), Waist = A(-0.2, -0.55, 0), Neck = A(0.1, 0.45, 0) }, 0.4, 0.55) })
	Poses.solo[P.eridan_wand] = true
	local function eridanSwing(d) -- science. It is definitely science
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		pose(char, "eridan_wand", 0.55)
		snd(char, "ping", 0.18, 1.7)
		local left = char:FindFirstChild("LeftHand")
		local wand = bit(V(0.14, 1.5, 0.14), CF(root.Position), hex(WHITEB), 0, "SmoothPlastic")
		every(0.5, function() if left and left.Parent then wand.CFrame = left.CFrame * A(-math.pi / 2, 0, 0) * CF(0, 0.8, 0) end end, function() fadeOut(wand, 0.1) end)
		task.delay(d.over, function()
			if not root.Parent then return end
			local o = flat(root)
			local tip = (o * CF(-0.4, 1, -2)).Position
			for i = -3, 3 do -- a fan of it, as wide as it hits
				local dir = (o * A(0, i * 0.29, 0)).LookVector
				local prev = tip
				for k = 1, 5 do
					local p = tip + dir * d.len * k / 5 * 0.9 + V(0, math.sin(k * 2 + i) * 0.5, 0)
					stroke(prev, p, (i + k) % 2 == 0 and VIOLET or WHITEB, 0.5 - k * 0.04, 0.28, 0.1, k * 0.018)
					prev = p
				end
				glint(prev, 1.3, HOPEC, 0.3, 0.1)
			end
			local face = CFrame.lookAt(tip, tip + o.LookVector)
			for i = 1, 3 do hoop(face * CF(0, 0, -i * 3) * UPRIGHT, 0.8 + i * 1.3, i == 2 and WHITEB or VIOLET, 0.3, 0.1):fade(0.3, i * 0.04) end
			api().flash(tip, WHITEB, 5)
			snd(char, "lightning", 0.28, 1.4)
			if mine(char) then api().shake(0.22, 0.14) api().punch(3) end
		end)
	end
	local eridanAct = {
		grudge = function(d) -- the crosshairs close in a little more each time
			local cf = CFrame.lookAt(d.pos, workspace.CurrentCamera.CFrame.Position) * CF(0, 0, -2.2)
			reticle(cf, 2.6 - d.n * 0.45, d.n >= 3 and HOPEC or VIOLET, 0.22, d.n * 3)
			snd(d.char, "tick", 0.12 + d.n * 0.03, 1 + d.n * 0.25)
		end,
	}

	local eridanCast = {
		["Science Wand"] = function(char, root)
			pose(char, "cast_sweep", 0.5)
			task.delay(0.15, function()
				if not root.Parent then return end
				local o = flat(root)
				local from = (o * CF(0.8, 1.2, -1)).Position
				local prev = from
				for i = 1, 14 do -- a corkscrew of wand-magic, the one thing he'd rather not admit he uses
					local a = i * 0.9
					local p = (o * CF(math.cos(a) * 0.6, 1.2 + math.sin(a) * 0.6, -1 - i * 1.4)).Position
					stroke(prev, p, i % 2 == 0 and VIOLET or HOPEC, 0.18, 0.4, 0.1, i * 0.012)
					if i % 4 == 0 then glint(p, 0.9, HOPEC, 0.3, i * 0.012) end
					prev = p
				end
				snd(char, "ping", 0.2, 1.5)
			end)
		end,
		["Ahab's Crosshairs"] = function(char, root)
			local o = flat(root)
			local target = (o * CF(0, FEET + 0.3, -24)).Position
			reticle(CF(target) * A(-math.pi / 2, 0, 0), 4, VIOLET, 0.5, 3)
			reticle(CF(target + V(0, 0.1, 0)) * A(-math.pi / 2, 0, 0), 2, WHITEB, 0.5, -5)
			task.delay(0.35, function()
				if not root.Parent then return end
				local at = muzzleOf(char, root, o.LookVector)
				white(at, target, 0.8, 0.35)
				ring(target, 1, 8, WHITEB, 0.4, 0.3)
				T.smoke(target, "DDDDEE", 6, 2.5, 6, 0.6)
				snd(char, "lightning", 0.3, 1.1)
				if mine(char) then api().shake(0.2, 0.15) end
			end)
			snd(char, "tick", 0.2, 1.4)
		end,
	}

	local function eridanUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "shot_heavy", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(235, 220, 255), Saturation = -0.3, Contrast = 0.25 }, 0.4, 1.4, 0.4)
		snd(char, "bass", 0.4, 0.7)
		local target = (o * CF(0, FEET + 0.3, -40)).Position
		-- the crosshairs painted on the ground ahead, locking down onto the spot
		for i = 0, 2 do
			task.delay(0.2 + i * 0.3, function()
				local h = hoop(CF(target + V(0, 0.1 + i * 0.05, 0)), 16 - i * 4, i == 1 and WHITEB or VIOLET, 0.4, 0.1)
				every(0.9, function(t) h:set(CF(target + V(0, 0.1 + i * 0.05, 0)) * A(0, t * (i - 1) * 2, 0), (16 - i * 4) * (1 - t / 0.9 * 0.5)) end, function() h:fade(0.2) end)
			end)
		end
		for i = 1, 4 do stroke(target + V(0, 0.15, 0) + (i <= 2 and o.RightVector or o.LookVector) * (i % 2 == 0 and 14 or -14), target + V(0, 0.15, 0), VIOLET, 0.3, 1.4, 0.1) end
		for i = 1, 10 do glint(root.Position + V((math.random() - 0.5) * 4, math.random() * 4, (math.random() - 0.5) * 4), 1, HOPEC, 0.4, 0.2 + i * 0.1) end -- Hope, gathering
		-- the Hopebreaker: all of it down one line
		task.delay(1.6, function()
			if not root.Parent then return end
			local at = muzzleOf(char, root, o.LookVector)
			for k = 0, 4 do task.delay(k * 0.04, white, at, target + V(0, k * 0.2, 0), 2.4 - k * 0.35, 0.45) end
			for i = 1, 8 do
				local p = at:Lerp(target, i / 8)
				hoop(CFrame.lookAt(p, target) * UPRIGHT, 1.5 + i * 0.3, VIOLET, 0.3, 0.1):fade(0.4, i * 0.03)
			end
			ring(target, 2, 20, WHITEB, 1, 0.45)
			T.smoke(target, "E6E0F0", 12, 5, 10, 0.8)
			api().flash(target + V(0, 2, 0), WHITEB, 12)
			snd(char, "lightning", 0.45, 0.7)
			snd(char, "thunder", 0.4, 0.9, 0.05)
			if mine(char) then api().shake(0.55, 0.35) end
		end)
		filmUlt(root, DUR, o, { V(1.4, 2, 1.5), V(1.6, 2, 2), V(1.2, 2.2, 2.5), V(6, 5, -10), V(8, 9, -22) },
			{ V(0, 1.8, -10), V(0, 1.5, -30), V(0, 0, -40), V(0, 0, -40), V(0, 0, -40) }, 55)
	end
	add("eridan", { shot = eridanShot, swing = eridanSwing, act = eridanAct, cast = eridanCast, ult = eridanUlt, page = { line = "[S] ERIDAN: FIRE EVVERYTHIN.", hit = 1.6 } })

	------------------------------------------------------------------ FEFERI, Witch of Life
	local FUCHSIA, PINKF, SEAF, FOAM = "77003C", "FF3FA4", "2AD4FF", "EFFFFF"

	local function bubbles(at, n, spread, rise)
		for i = 1, n do
			local s = 0.2 + math.random() * 0.35
			local b = ball(at + V((math.random() - 0.5) * spread, math.random() * spread * 0.3, (math.random() - 0.5) * spread), s, i % 4 == 0 and PINKF or FOAM, 0.45)
			local seed = math.random() * 6
			local base = b.Position
			every(0.7 + math.random() * 0.4, function(t)
				b.CFrame = CF(base + V(math.sin(t * 9 + seed) * 0.3, t * rise, math.cos(t * 7 + seed) * 0.3))
			end, function() b:Destroy() end)
		end
	end
	local function prongs(o, len, side, color, dur) -- the trident's three prongs, thrust straight out
		local base = o * CF(side, 0.8, -1)
		stroke((base * CF(-0.6, 0, 0)).Position, (base * CF(0.6, 0, 0)).Position, color, 0.15, dur, 0)
		for i = -1, 1 do stroke((base * CF(i * 0.55, 0, 0)).Position, (base * CF(i * 0.55, 0, -len)).Position, i == 0 and FOAM or color, 0.16, dur, 0.05) end
		return (base * CF(0, 0, -len)).Position
	end
	local function splash(at, r, dur) -- a splash ring: water crest (cyan with a white lip) running out
		ring(at, r * 0.2, r, SEAF, 0.6, dur, 0.15)
		ring(at + V(0, 0.25, 0), r * 0.15, r * 0.9, FOAM, 0.25, dur, 0.1)
		for i = 1, 8 do
			local a = i / 8 * TAU
			local p = at + V(math.cos(a) * r * 0.4, 0, math.sin(a) * r * 0.4)
			local drop = ball(p, 0.3, SEAF, 0.2)
			fadeOut(drop, 0.45, { CFrame = CF(p + V(math.cos(a) * r * 0.4, 1.5, math.sin(a) * r * 0.4)) })
		end
	end

	-- the trident stands about 80 degrees up from the forearm, so shoulder + elbow stay near 0.45 to keep it level
	P.feferi1 = clip({ 0.12, squat({ RightShoulder = A(-0.6, 0, 0.3), RightElbow = A(1.05, 0, 0), LeftShoulder = A(0.7, 0, -0.1), LeftElbow = A(0.5, 0, 0), Waist = A(-0.05, -0.5, 0), Neck = A(0, 0.4, 0) }, 0.25, 0.4) },
		{ 0.3, squat({ RightShoulder = A(0.6, 0, 0.05), RightElbow = A(0, 0, 0), LeftShoulder = A(1.0, 0, 0.1), LeftElbow = A(0.3, 0, 0), Waist = A(-0.3, 0.4, 0), Neck = A(0.2, -0.3, 0) }, 0.4, 0.6) },
		{ 0.66, squat({ RightShoulder = A(0.55, 0, 0.05), LeftShoulder = A(0.95, 0, 0.1), Waist = A(-0.25, 0.4, 0), Neck = A(0.15, -0.3, 0) }, 0.35, 0.6) })
	P.feferi2 = clip(spinKeys(0.05, 0.55, 1, 0.5, { RightShoulder = A(0.5, 0, 0.7), LeftShoulder = A(0.5, 0, -1.2), Waist = A(-0.05, 0, 0) }),
		{ 0.75, squat({ RightShoulder = A(0.45, 0, 0.5), LeftShoulder = A(0.4, 0, -0.8), Waist = A(-0.1, 0, 0) }, 0.25, 0.3) })
	P.feferi_wave = clip({ 0.18, squat({ RightShoulder = A(-0.7, 0, 0.5), RightElbow = A(0.7, 0, 0), LeftShoulder = A(-0.6, 0, -0.5), Waist = A(-0.35, -0.3, 0), Neck = A(0.3, 0.2, 0) }, 0.6, 0.2) },
		{ 0.36, squat({ RightShoulder = A(0.95, 0, 0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(1.7, 0, -0.2), Waist = A(-0.1, 0.1, 0), Neck = A(0.1, 0, 0) }, 0.3, 0.7) },
		{ 0.75, squat({ RightShoulder = A(0.85, 0, 0.1), LeftShoulder = A(1.6, 0, -0.25), Waist = A(-0.05, 0.1, 0) }, 0.25, 0.65) })
	P.feferi_throw = clip({ 0.22, squat({ RightShoulder = A(2.9, 0, 0.9), RightElbow = A(1.0, 0, 0), LeftShoulder = A(1.6, 0, -0.2), Waist = A(0.3, -0.8, 0), Neck = A(0, 0.7, 0) }, 0.3, -0.4) },
		{ 0.36, squat({ RightShoulder = A(1.4, 0, -0.3), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.5, 0, -0.5), Waist = A(-0.5, 0.7, 0), Neck = A(0.3, -0.45, 0) }, 0.45, 0.7) },
		{ 0.8, squat({ RightShoulder = A(1.6, 0, 0.1), LeftShoulder = A(-0.3, 0, -0.5), Waist = A(-0.15, 0.4, 0), Neck = A(0.1, -0.3, 0) }, 0.3, 0.5) })
	for _, name in { "feferi1", "feferi2", "feferi_wave", "feferi_throw" } do Poses.solo[P[name]] = true end
	P.feferi3 = clip(spinKeys(0.05, 0.5, 1, 0.8, { RightShoulder = A(1.57, 0, 1.3), LeftShoulder = A(1.3, 0, 0.9) }),
		{ 0.62, squat({ RightShoulder = A(1.57, 0, 0), RightElbow = A(0, 0, 0), LeftShoulder = A(1.4, 0, -0.1), Waist = A(-0.2, 0, 0) }, 0.4, 0.6) },
		{ 0.85, squat({ RightShoulder = A(1.5, 0, 0), LeftShoulder = A(1.35, 0, -0.1), Waist = A(-0.15, 0, 0) }, 0.35, 0.6) })
	P.feferi_ult = clip({ 0.3, { Root = CFrame.new(0, 0.8, 0), RightShoulder = A(3.0, 0, 0.3), LeftShoulder = A(3.0, 0, -0.3), Neck = A(-0.45, 0, 0), Waist = A(0.2, 0, 0) } },
		{ 0.64, { Root = CFrame.new(0, 2.2, 0), RightShoulder = A(3.1, 0, 0.2), LeftShoulder = A(3.1, 0, -0.2), Neck = A(-0.5, 0, 0), Waist = A(0.25, 0, 0), RightKnee = A(-0.6, 0, 0), LeftKnee = A(-0.3, 0, 0) } },
		{ 0.72, { Root = CFrame.new(0, 1, 0), RightShoulder = A(1.0, 0, 0.3), LeftShoulder = A(1.0, 0, -0.3), Neck = A(0.2, 0, 0), Waist = A(-0.4, 0, 0) } },
		{ 0.95, { Root = CFrame.new(0, 0.4, 0), RightShoulder = A(0.9, 0, 0.3), LeftShoulder = A(0.9, 0, -0.3), Waist = A(-0.3, 0, 0) } })
	IDLE.feferi = function(t) return { Waist = A(0, 0, math.sin(t * 1.2) * 0.05), Neck = A(0.05, math.sin(t * 0.9) * 0.15, math.sin(t * 1.2) * 0.08), RightShoulder = A(0.2, 0, 0.15 + math.sin(t * 1.2) * 0.05), LeftShoulder = A(0.2, 0, -0.15), Root = CFrame.new(0, math.sin(t * 2.4) * 0.05, 0) } end
	IDLE.feferi_ready = function(t)
		return squat({ RightShoulder = A(1.0, 0, 0.2), RightElbow = A(0.8, 0, 0), LeftShoulder = A(1.1, 0, -0.3), LeftElbow = A(0.9, 0, 0), Waist = A(0, -0.3, 0), Neck = A(0, 0.2, 0) }, 0.2 + math.sin(t * 2.4) * 0.04, 0.4)
	end

	local function crest(o, w, len, dur) -- a wall of water w wide that runs len studs and falls over
		local prevK, wall = 0, {}
		for i = 1, 6 do wall[i] = bit(V(w / 5.6, 1, 0.5), o, hex(i % 2 == 0 and SEAF or "1583B8"), 0.55, "Glass") end
		every(dur, function(t)
			local k = t / dur
			local up = math.sin(math.min(k * 1.25, 1) * math.pi) * 3 + 0.3
			for i, p in wall do
				local tall = up * (1 - math.abs(i - 3.5) * 0.09)
				p.Size = V(w / 5.6, tall, 0.5)
				p.CFrame = o * CF((i - 3.5) / 5 * w, FEET + tall / 2, -1.5 - k * (len - 1.5)) * A(-0.3 - k * 0.5, 0, 0)
			end
			if k - prevK > 0.12 then -- white along the top, and what it leaves on the floor behind it
				prevK = k
				local z = -2 - k * (len - 1.5)
				stroke((o * CF(-w / 2, FEET + up, z)).Position, (o * CF(w / 2, FEET + up, z)).Position, FOAM, 0.5, 0.16, 0.1)
				stroke((o * CF(-w / 2, FEET + 0.2, z)).Position, (o * CF(w / 2, FEET + 0.2, z)).Position, SEAF, 0.35, 0.35, 0.3)
			end
		end, function()
			for _, p in wall do fadeOut(p, 0.12) end
			splash((o * CF(0, FEET + 0.2, -len)).Position, 5, 0.35)
		end)
	end
	local thrown = setmetatable({}, { __mode = "k" }) -- char -> the trident that is out there
	local function feferiSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "feferi_throw", 0.6)
			snd(char, "whoosh", 0.22, 1, 0.08)
			return
		end
		local combo = d.combo or 1
		pose(char, combo == 3 and "feferi_wave" or "feferi" .. combo, combo == 3 and 0.5 or 0.4)
		snd(char, combo == 1 and "lunge" or "swoosh", 0.16, 1.2 + combo * 0.05)
		task.delay(combo == 3 and 0.12 or 0.08, function()
			if not root.Parent then return end
			local o = flat(root)
			if combo == 2 then -- all the way round, wet
				for i = 0, 1 do arc(o * CF(0, 0.2 + i * 0.5, 0), 7.2 - i * 0.7, 0, -TAU, i == 0 and SEAF or FOAM, i == 0 and 0.5 or 0.2, 0.15):fade(0.3, i * 0.04) end
				bubbles(root.Position, 7, 9, 3)
			elseif combo == 1 then bubbles(prongs(o, 9, 0.3, SEAF, 0.25), 3, 1, 3)
			else
				crest(o, 8, 17, 0.32)
				snd(char, "kerplunk", 0.26, 0.8)
				if mine(char) then api().punch(2) end
			end
		end)
	end
	local feferiAct = {
		spear = function(d, root)
			local char = d.char
			local right = char:FindFirstChild("RightHand")
			if thrown[char] then thrown[char]:Destroy() thrown[char] = nil end
			local copy, far = H.copy(char, 1.5)
			if not copy then return end
			thrown[char] = copy
			H.hold(char, false)
			local r = d.model and d.model:FindFirstChild("HumanoidRootPart")
			local from = root.Position + V(0, 0.6, 0)
			local dir = (d.pos - from).Magnitude > 0.5 and (d.pos - from).Unit or root.CFrame.LookVector
			local at, burst = d.pos, false
			local BACK = 0.22
			for i = -1, 1 do local side = dir:Cross(V(0, 1, 0)) * i * 0.4 stroke(from + side, d.pos + side, i == 0 and FOAM or PINKF, 0.16, d.dur + 0.2, 0.3) end
			snd(char, "lunge", 0.22, 1.2)
			every(d.dur + d.after + BACK, function(t)
				if thrown[char] ~= copy or not root.Parent then return false end
				if r and r.Parent then at = r.Position end
				local stand = CFrame.lookAlong(at - dir * far * 0.75, dir)
				if t < d.dur then copy:PivotTo(CFrame.lookAlong(from:Lerp(stand.Position, t / d.dur), dir))
				elseif t < d.dur + d.after then -- stuck in, shaking, with the water coming up round it
					copy:PivotTo(stand * A(math.sin(t * 60) * 0.06, 0, 0))
					if math.random() < 0.3 then bubbles(at, 1, 2, 4) end
				else
					if not burst then
						burst = true
						local floor = V(at.X, math.min(at.Y + FEET, root.Position.Y + FEET) + 0.4, at.Z)
						splash(floor, d.ring, 0.4)
						for i = 1, 5 do stroke(floor + V(math.cos(i * 1.26) * 1.5, 0, math.sin(i * 1.26) * 1.5), floor + V(math.cos(i * 1.26) * 3, 6, math.sin(i * 1.26) * 3), i % 2 == 0 and FOAM or SEAF, 0.5, 0.3, 0.1) end
						bubbles(at, 8, 4, 5)
						snd(char, "kerplunk", 0.34, 0.7)
						if mine(char) then api().shake(0.24, 0.15) api().punch(3) end
					end
					local to = right and right.Parent and right.Position or root.Position
					copy:PivotTo(CFrame.lookAlong(stand.Position:Lerp(to, (t - d.dur - d.after) / BACK), dir))
				end
			end, function()
				if thrown[char] ~= copy then return end
				copy:Destroy()
				thrown[char] = nil
				H.hold(char, true)
				snd(char, "snap", 0.18, 1.2)
			end)
		end,
	}

	local feferiCast = {
		["Trident Thrust"] = function(char, root)
			pose(char, "feferi1", 0.5)
			task.delay(0.12, function()
				if not root.Parent then return end
				local o = flat(root)
				local tip = prongs(o, 12, 0.3, PINKF, 0.4)
				for i = 1, 4 do bubbles((o * CF(0.3, 0.8, -1 - i * 2.8)).Position, 3, 1.2, 3) end
				splash(feetOf(root) + o.LookVector * 11, 4, 0.35)
				snd(char, "lunge", 0.25, 1.0)
				snd(char, "kerplunk", 0.2, 1.1, 0.08)
			end)
		end,
		["Witch's Tide"] = function(char, root)
			pose(char, "cast_raise", 0.7)
			local feet = feetOf(root)
			for i = 0, 2 do task.delay(i * 0.18, splash, feet + V(0, i * 0.05, 0), 7 + i * 2, 0.6) end
			bubbles(feet + V(0, 0.5, 0), 16, 7, 4)
			for i = 1, 8 do local a = i / 8 * TAU glint(feet + V(math.cos(a) * 3.5, 1.5 + (i % 2), math.sin(a) * 3.5), 1, PINKF, 0.5, 0.2 + i * 0.04) end -- Life in it
			snd(char, "ping", 0.22, 1.1)
			snd(char, "kerplunk", 0.2, 0.7)
		end,
	}

	local function feferiUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "feferi_ult", DUR)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(205, 240, 255), Saturation = 0.15, Contrast = 0.1 }, 0.4, 1.5, 0.4)
		snd(char, "whoosh", 0.4, 0.5)
		local feet = feetOf(root)
		bubbles(feet + V(0, 0.5, 0), 24, 12, 6)
		-- the wave: a wall of water standing up ahead of her, ribbed, with a white crest, curling over
		local base = o * CF(0, FEET, -6)
		local rows = {}
		for i = 1, 7 do rows[i] = arc(base * CF(0, 0, 0), 12, -math.pi * 0.15, -math.pi * 0.85, i == 7 and FOAM or (i % 2 == 0 and SEAF or "1A9AD0"), i == 7 and 0.6 or 1.2, 0.2) end
		every(1.6, function(t)
			local rise = math.min(1, t / 1.1)
			local curl = math.max(0, (t - 1.1) / 0.5)
			for i, r in rows do
				local h = rise * i * 1.4
				r:set(base * CF(0, h, -curl * i * 1.3 + i * 0.3), 12 - i * 0.2)
			end
		end, function()
			for i, r in rows do r:set(base * CF(0, 0.3, -12 - i), 13 + i) r:fade(0.35, i * 0.02) end
		end)
		for i = 1, 6 do glint(feet + V((math.random() - 0.5) * 6, 2 + math.random() * 3, (math.random() - 0.5) * 6), 1.2, PINKF, 0.5, 0.3 + i * 0.12) end
		-- the crash
		task.delay(1.65, function()
			if not root.Parent then return end
			local at = feetOf(root) + o.LookVector * 16
			for i = 0, 2 do task.delay(i * 0.08, splash, at + o.LookVector * i * 3, 12 + i * 4, 0.5) end
			bubbles(at, 30, 16, 6)
			T.smoke(at, "E8F8FF", 14, 5, 10, 0.8) -- spray
			api().flash(at + V(0, 1, 0), SEAF, 11)
			snd(char, "kerplunk", 0.5, 0.5)
			snd(char, "thunder", 0.35, 1.2, 0.05)
			if mine(char) then api().shake(0.55, 0.35) end
		end)
		filmUlt(root, DUR, o, { V(-2, 1, 3), V(-3, 1.2, 4), V(-6, 3, 5), V(-14, 6, -6), V(-16, 8, -14) },
			{ V(0, 4, -6), V(0, 7, -6), V(0, 8, -8), V(0, 2, -14), V(0, 0, -18) }, 68)
	end
	add("feferi", { swing = feferiSwing, act = feferiAct, cast = feferiCast, ult = feferiUlt, page = { line = "[S] FEFERI: )(ERE COMES T)(E TIDE! 38D", hit = 1.65 } })
end
