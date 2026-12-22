--[[ The Alpha Kids' own combat presentation (loaded by client/Kits, drawn with its tools). Presentation only.

  Jane  - Maid of Life. Every fork stroke is three tines at once: three parallel lines, three holes. Life grows where she
          strikes: green shoots and leaves. She heals with baking (a tiered cake that rises out of the ground). Thrusts, a
          heave, and the fork thrown and caught (9172).
  Roxy  - Rogue of Void. She shoots through windows: square pink frames hang at the muzzle and shatter. The Void is a
          hole with a blue rim that things fall into, and her Something from Nothing pops objects out of thin air. Her laser
          steals nothing: small dark squares that circle her until she makes them into green cubes (8197).
  Dirk  - Prince of Heart. Long, perfectly straight cuts that appear a beat after the sword has passed, then split apart.
          His copies (the auto-responder in red pixels, splinters in pink) step out of him. The heart is cut, not burst.
  Jake  - Page of Hope. Pulp adventure: pistols twirled, brass casings flying, four-point gold glints, and a gold
          sunburst behind him like a film poster. ]]

local Poses = require(script.Parent.Poses)

return function(T, add)
	local V, CF, A, TAU, hex = T.V, T.CF, T.A, T.TAU, T.hex
	local arc, hoop, stroke, bit, fadeOut, ghost, every = T.arc, T.hoop, T.stroke, T.bit, T.fadeOut, T.ghost, T.every
	local snd, pose, flat, mine, rootOf, FEET, UPRIGHT = T.snd, T.pose, T.flat, T.mine, T.rootOf, T.FEET, T.UPRIGHT
	local P, IDLE, clip, squat, spinKeys = Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys
	local function api() return T.api() end
	local function feetOf(root) return root.Position + V(0, FEET + 0.15, 0) end

	-- a four-point glint: two thin crossed bars that grow and fade
	local function glint(pos, size, color, dur, delay)
		local function go()
			for i = 0, 1 do
				local b = bit(V(size * 0.12, size, 0.05), CF(pos), hex(color), 0.05)
				b.CFrame = CFrame.lookAt(pos, workspace.CurrentCamera.CFrame.Position) * A(0, 0, i * math.pi / 2)
				T.tw(b, dur * 0.3, { Size = V(size * 0.12, size * 1.6, 0.05) })
				task.delay(dur * 0.3, fadeOut, b, dur * 0.7, { Size = V(0.02, size * 0.2, 0.05) })
			end
		end
		if delay then task.delay(delay, go) else go() end
	end

	------------------------------------------------------------------ JANE, Maid of Life
	local CYAN, LIFE, LEAF, CREAM, FROST = "00D5F2", "8BE36A", "3F9A2C", "FFF3DE", "FFD9A0"

	-- the fork's three tines drawn as three parallel arcs
	local function tines(root, tilt, a0, a1, r, w)
		local cf = flat(root) * CF(0, 0.4, 0) * A(0, 0, tilt)
		for i = -1, 1 do
			arc(cf * CF(0, i * 0.45, 0), r + i * 0.15, a0, a1, i == 0 and CYAN or CREAM, w, 0.15):fade(0.22 + math.abs(i) * 0.05)
		end
	end
	-- a shoot pushing up out of the ground, two leaves opening on it
	local function sprout(at, h, delay)
		task.delay(delay or 0, function()
			local stem = bit(V(0.14, 0.1, 0.14), CF(at), hex(LEAF), 0)
			T.tw(stem, 0.25, { Size = V(0.14, h, 0.14), CFrame = CF(at + V(0, h / 2, 0)) })
			for s = -1, 1, 2 do
				local leaf = bit(V(0.05, 0.05, 0.05), CF(at + V(0, h * 0.7, 0)), hex(LIFE), 0, "SmoothPlastic")
				local open = CF(at + V(0, h * 0.75, 0)) * A(0, math.random() * TAU, 0) * A(0, 0, s * 0.9) * CF(0, 0.35, 0)
				task.delay(0.15, T.tw, leaf, 0.2, { Size = V(0.55, 0.06, 0.32), CFrame = open })
				task.delay(0.9, fadeOut, leaf, 0.4, { CFrame = open - V(0, 0.6, 0) })
			end
			task.delay(0.9, fadeOut, stem, 0.4, { Size = V(0.14, 0.1, 0.14), CFrame = CF(at) })
		end)
	end
	-- three holes in a row where the tines went in, a shoot from each
	local function stab(root, dist)
		local o = flat(root)
		for i = -1, 1 do
			local at = (o * CF(i * 0.7, 0, -dist)).Position + V(0, FEET + 0.1, 0)
			fadeOut(bit(V(0.45, 0.06, 0.45), CF(at), hex("2A2A1E"), 0.1, "SmoothPlastic"), 0.9)
			sprout(at, 0.8 + math.random() * 0.6, 0.12 + (i + 1) * 0.04)
		end
	end
	local function cake(at, scale)
		local parts = {}
		for tier = 0, 2 do
			local d = (3.2 - tier * 0.9) * scale
			local h = 0.9 * scale
			local c = T.api().part({ Shape = Enum.PartType.Cylinder, Size = V(h, d, d), CFrame = CF(at + V(0, -2, 0)) * A(0, 0, math.pi / 2),
				Color = hex(CREAM), Material = "SmoothPlastic", Parent = T.folder })
			local ring = T.api().part({ Shape = Enum.PartType.Cylinder, Size = V(0.18 * scale, d + 0.1, d + 0.1), CFrame = c.CFrame, Color = hex(CYAN), Material = "Neon", Parent = T.folder })
			local y = tier * h + h / 2
			T.tw(c, 0.35, { CFrame = CF(at + V(0, y, 0)) * A(0, 0, math.pi / 2) }, Enum.EasingStyle.Back)
			T.tw(ring, 0.35, { CFrame = CF(at + V(0, y + h / 2 - 0.1 * scale, 0)) * A(0, 0, math.pi / 2) }, Enum.EasingStyle.Back)
			table.insert(parts, c) table.insert(parts, ring)
		end
		local candle = bit(V(0.18, 0.6, 0.18) * scale, CF(at + V(0, 2.9 * scale, 0)), hex("FF6FA8"), 0, "SmoothPlastic")
		local flame = bit(V(0.2, 0.32, 0.2) * scale, CF(at + V(0, 3.35 * scale, 0)), hex("FFC94D"), 0)
		table.insert(parts, candle) table.insert(parts, flame)
		return parts
	end

	P.jane1 = clip({ 0.12, squat({ RightShoulder = A(0.9, 0, 1.3), LeftShoulder = A(0.8, 0, 0.9), RightElbow = A(0.6, 0, 0), LeftElbow = A(0.9, 0, 0), Waist = A(0, -0.8, 0) }, 0.2, -0.2) },
		{ 0.36, squat({ RightShoulder = A(1.2, 0, -1.1), LeftShoulder = A(1.3, 0, -1.4), Waist = A(-0.15, 0.8, 0), Neck = A(0, -0.4, 0) }, 0.3, 0.3) },
		{ 0.64, squat({ RightShoulder = A(1.0, 0, -1.2), LeftShoulder = A(1.1, 0, -1.5), Waist = A(-0.1, 0.85, 0), Neck = A(0, -0.4, 0) }, 0.25, 0.3) })
	P.jane2 = clip({ 0.12, squat({ RightShoulder = A(1.0, 0, -1.2), LeftShoulder = A(1.0, 0, -1.4), Waist = A(0, 0.8, 0) }, 0.2, 0.2) },
		{ 0.36, squat({ RightShoulder = A(1.3, 0, 1.2), LeftShoulder = A(1.1, 0, 0.9), Waist = A(-0.15, -0.8, 0), Neck = A(0, 0.4, 0) }, 0.3, -0.3) },
		{ 0.64, squat({ RightShoulder = A(1.1, 0, 1.3), LeftShoulder = A(1.0, 0, 1.0), Waist = A(-0.1, -0.85, 0), Neck = A(0, 0.4, 0) }, 0.25, -0.3) })
	P.jane3 = clip({ 0.16, squat({ RightShoulder = A(0.6, 0, 0.2), LeftShoulder = A(0.9, 0, -0.1), RightElbow = A(1.6, 0, 0), LeftElbow = A(1.3, 0, 0), Waist = A(0.15, 0, 0) }, 0.3, 0.4) },
		{ 0.38, squat({ RightShoulder = A(1.6, 0, 0.1), LeftShoulder = A(1.6, 0, -0.15), RightElbow = A(0, 0, 0), LeftElbow = A(0.1, 0, 0), Waist = A(-0.35, 0, 0) }, 0.45, 0.6) },
		{ 0.7, squat({ RightShoulder = A(1.5, 0, 0.1), LeftShoulder = A(1.5, 0, -0.15), Waist = A(-0.3, 0, 0) }, 0.4, 0.55) })
	-- the fork stands about 80 degrees up from the forearm, so shoulder + elbow stay near 0.45 to keep it level
	local grip = { RightShoulder = A(-0.6, 0, 0.3), LeftShoulder = A(0.7, 0, -0.1), RightElbow = A(1.05, 0, 0), LeftElbow = A(0.5, 0, 0), Waist = A(-0.05, -0.6, 0), Neck = A(0, 0.5, 0) }
	P.jane_thrust1 = clip({ 0.14, squat(table.clone(grip), 0.35, -0.35) },
		{ 0.34, squat({ RightShoulder = A(0.6, 0, 0.05), LeftShoulder = A(1.0, 0, 0.1), RightElbow = A(0, 0, 0), LeftElbow = A(0.3, 0, 0), Waist = A(-0.3, 0.45, 0), Neck = A(0.2, -0.35, 0) }, 0.45, 0.6) },
		{ 0.62, squat({ RightShoulder = A(0.55, 0, 0.05), LeftShoulder = A(0.95, 0, 0.1), Waist = A(-0.25, 0.4, 0), Neck = A(0.15, -0.3, 0) }, 0.4, 0.55) })
	P.jane_thrust2 = clip({ 0.14, squat({ RightShoulder = A(-0.2, 0, 0.6), LeftShoulder = A(1.1, 0, -0.1), RightElbow = A(1.3, 0, 0), LeftElbow = A(0.6, 0, 0), Waist = A(0.1, -0.5, 0), Neck = A(0, 0.4, 0) }, 0.2, 0.4) },
		{ 0.34, squat({ RightShoulder = A(0.45, 0, 0.05), LeftShoulder = A(0.85, 0, 0.1), RightElbow = A(0, 0, 0), LeftElbow = A(0.3, 0, 0), Waist = A(-0.45, 0.35, 0), Neck = A(0.35, -0.3, 0) }, 0.5, -0.5) },
		{ 0.62, squat({ RightShoulder = A(0.4, 0, 0.05), LeftShoulder = A(0.8, 0, 0.1), Waist = A(-0.4, 0.35, 0), Neck = A(0.3, -0.3, 0) }, 0.45, -0.45) })
	P.jane_heave = clip({ 0.2, squat({ RightShoulder = A(0.5, 0, 0), LeftShoulder = A(0.6, 0, -0.4), Waist = A(-0.55, 0.4, 0), Neck = A(0.4, -0.3, 0) }, 0.75, 0.3) },
		{ 0.42, squat({ RightShoulder = A(2.75, 0, 0.2), LeftShoulder = A(2.6, 0, -0.2), Waist = A(0.3, -0.3, 0), Neck = A(-0.1, 0.2, 0) }, 0.1, 0.3) },
		{ 0.7, squat({ RightShoulder = A(2.9, 0, 0.3), LeftShoulder = A(2.8, 0, -0.1), Waist = A(0.35, -0.35, 0), Neck = A(-0.1, 0.25, 0) }, 0.12, 0.3) })
	P.jane_throw = clip({ 0.2, squat({ RightShoulder = A(2.9, 0, 0.9), RightElbow = A(1.0, 0, 0), LeftShoulder = A(1.6, 0, -0.2), Waist = A(0.3, -0.8, 0), Neck = A(0, 0.7, 0) }, 0.35, -0.4) },
		{ 0.34, squat({ RightShoulder = A(1.4, 0, -0.35), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.5, 0, -0.5), Waist = A(-0.5, 0.8, 0), Neck = A(0.3, -0.5, 0) }, 0.5, 0.7) },
		{ 0.8, squat({ RightShoulder = A(1.6, 0, -0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(-0.3, 0, -0.5), Waist = A(-0.2, 0.5, 0), Neck = A(0.1, -0.4, 0) }, 0.35, 0.5) })
	P.jane_catch = clip({ 0.2, squat({ RightShoulder = A(1.8, 0, 0.2), RightElbow = A(0.8, 0, 0), Waist = A(0.15, -0.5, 0), Neck = A(0, 0.4, 0) }, 0.35, -0.4) },
		{ 0.5, squat({ RightShoulder = A(1.0, 0, 0.6), RightElbow = A(1.0, 0, 0), LeftShoulder = A(1.0, 0, -0.1), LeftElbow = A(1.0, 0, 0), Waist = A(0, -0.4, 0) }, 0.25, -0.2) })
	P.jane_heavy = clip({ 0.3, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(3.0, 0, 0.15), LeftShoulder = A(3.0, 0, -0.15), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.5, 0, 0), Waist = A(0.3, 0, 0), Neck = A(0.25, 0, 0) } },
		{ 0.46, squat({ RightShoulder = A(0.6, 0, 0.1), LeftShoulder = A(0.6, 0, -0.1), Waist = A(-0.75, 0, 0), Neck = A(0.4, 0, 0) }, 0.7, 0.35) },
		{ 0.8, squat({ RightShoulder = A(0.55, 0, 0.1), LeftShoulder = A(0.55, 0, -0.1), Waist = A(-0.65, 0, 0), Neck = A(0.35, 0, 0) }, 0.6, 0.35) })
	P.jane_bake = clip({ 0.25, squat({ RightShoulder = A(0.4, 0, -0.5), LeftShoulder = A(0.4, 0, 0.5), RightElbow = A(1.5, 0, 0), LeftElbow = A(1.5, 0, 0), Neck = A(0.2, 0, 0) }, 0.45, 0) },
		{ 0.6, { RightShoulder = A(1.5, 0, -0.7), LeftShoulder = A(1.5, 0, 0.7), RightElbow = A(0.6, 0, 0), LeftElbow = A(0.6, 0, 0), Neck = A(-0.1, 0, 0), Waist = A(0.1, 0, 0) } })
	P.jane_ult = clip({ 0.25, squat({ RightShoulder = A(0.3, 0, 0.6), LeftShoulder = A(0.3, 0, -0.6), Neck = A(0.4, 0, 0), Waist = A(-0.3, 0, 0) }, 0.6) },
		{ 0.55, { Root = CFrame.new(0, 2.2, 0), RightShoulder = A(1.3, 0, 1.4), LeftShoulder = A(1.3, 0, -1.4), Neck = A(-0.3, 0, 0), Waist = A(0.15, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.5, 0, 0) } },
		{ 0.62, { Root = CFrame.new(0, 2.4, 0), RightShoulder = A(2.9, 0, 0.6), LeftShoulder = A(2.9, 0, -0.6), Neck = A(-0.4, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.5, 0, 0) } },
		{ 0.9, { Root = CFrame.new(0, 1.2, 0), RightShoulder = A(1.4, 0, 1.3), LeftShoulder = A(1.4, 0, -1.3) } })
	IDLE.jane = function(t) return { RightShoulder = A(0.3, 0, -0.25), RightElbow = A(1.3, 0, 0), LeftShoulder = A(0.3, 0, 0.25), LeftElbow = A(1.3, 0, 0), Neck = A(-0.08, math.sin(t * 0.6) * 0.1, 0), Waist = A(0, 0, math.sin(t) * 0.03) } end
	IDLE.jane_ready = function(t)
		return squat({ RightShoulder = A(1.0, 0, 0.5), RightElbow = A(0.8, 0, 0), LeftShoulder = A(1.1, 0, -0.1), LeftElbow = A(1.0, 0, 0), Waist = A(0, -0.3, 0), Neck = A(0.05, 0.25, 0) }, 0.18 + math.sin(t * 2) * 0.03, 0.2)
	end

	-- The fork itself, off her hand: a copy that flies along a line while the one she holds is out of sight.
	local away = setmetatable({}, { __mode = "k" }) -- char -> the copy
	local function hold(char, shown) -- the fork in her hand, there or not
		local w = char:FindFirstChild("Weapon")
		for _, p in w and w:GetDescendants() or {} do if p:IsA("BasePart") then p.LocalTransparencyModifier = shown and 0 or 1 end end
	end
	local function home(char)
		if away[char] then away[char]:Destroy() away[char] = nil end
		hold(char, true)
	end
	local function loose(char, root, d) -- d.len out in d.out seconds, d.hold there, and back
		local w, right = char:FindFirstChild("Weapon"), char:FindFirstChild("RightHand")
		if not (w and right) then return end
		home(char)
		local copy, far, tip = Instance.new("Model"), 0, nil
		for _, p in w:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 1 then
				local c = p:Clone()
				for _, x in c:GetChildren() do if not x:IsA("DataModelMesh") then x:Destroy() end end
				c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.LocalTransparencyModifier = true, false, false, false, 0
				c.Parent = copy
				local r = (p.Position - right.Position).Magnitude
				if r > far then far, tip = r, p.Position end
			end
		end
		if not tip then return copy:Destroy() end
		copy.WorldPivot = CFrame.lookAt(right.Position, tip) -- held at the grip, looking down the shaft
		copy:ScaleTo(1.6) -- drawn bigger than it is, or it is too quick to see
		far *= 1.6
		copy.Parent = T.folder
		away[char] = copy
		hold(char, false)
		local from = root.Position + V(0, 0.6, 0) + d.dir * 1.5
		local reach, total = math.max(d.len - far - 1.5, 1), d.out * 2 + d.hold
		local stuck = false
		every(total, function(t)
			if away[char] ~= copy or not root.Parent then return false end
			if t < d.out then
				copy:PivotTo(CFrame.lookAlong(from + d.dir * reach * (t / d.out), d.dir))
			elseif t < d.out + d.hold then
				if not stuck then -- as far as it goes: it stands there humming, and things grow
					stuck = true
					local at = from + d.dir * (reach + far)
					local floor = V(at.X, root.Position.Y + FEET + 0.1, at.Z)
					for i = 1, 5 do local a = i / 5 * TAU sprout(floor + V(math.cos(a) * 1.6, 0, math.sin(a) * 1.6), 0.7 + math.random() * 0.7, i * 0.02) end
					glint(at, 2, LIFE, 0.3)
					snd(char, "kerplunk", 0.25, 1.2)
				end
				copy:PivotTo(CFrame.lookAlong(from + d.dir * reach, d.dir) * A(0, 0, math.sin(t * 70) * 0.08))
			else -- home again, butt first, to wherever she is now
				local k = (t - d.out - d.hold) / d.out
				local to = right.Parent and right.Position or root.Position
				copy:PivotTo(CFrame.lookAlong((from + d.dir * reach):Lerp(to, k), d.dir))
			end
		end, function()
			if away[char] ~= copy then return end
			home(char)
			pose(char, "jane_catch", 0.3)
			snd(char, "snap", 0.2, 1.1)
			glint(right.Position, 1.2, CYAN, 0.2)
		end)
		for i = -1, 1 do -- three tines, three lines through the air
			local side = d.dir:Cross(V(0, 1, 0)).Unit * i * 0.4
			stroke(from + side, from + side + d.dir * d.len, i == 0 and CYAN or CREAM, 0.16, d.out + 0.2, 0.35, 0.04)
		end
	end

	local function janeSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.heavy then
			pose(char, "jane_throw", 0.7)
			snd(char, "whoosh", 0.22, 0.8, 0.08)
			task.delay(d.over or 0.24, function()
				if not root.Parent then return end
				loose(char, root, d)
				snd(char, "lunge", 0.25, 1.3)
				if mine(char) then api().punch(3) end
			end)
			return
		end
		local combo = d.combo or 1
		snd(char, "swoosh", 0.2, 1.0 + combo * 0.07)
		if combo < 3 then
			pose(char, "jane_thrust" .. combo, 0.4)
			task.delay(0.12, function()
				if not root.Parent then return end
				local o = flat(root) * CF(0, combo == 1 and 0.3 or 0.7, 0)
				local len = d.len or 11
				for i = -1, 1 do stroke((o * CF(i * 0.55, 0, -2)).Position, (o * CF(i * 0.55, 0, -len)).Position, i == 0 and CYAN or CREAM, 0.24, 0.2, 0.15) end
			end)
		else
			pose(char, "jane_heave", 0.5)
			task.delay(0.13, function()
				if not root.Parent then return end
				local o = flat(root)
				for i = -1, 1 do -- up from the ground and over: three arcs side by side
					arc(o * CF(i * 0.7, -0.5, -2) * A(0, 0, math.pi / 2), 5, -math.pi * 0.95, -math.pi * 0.35, i == 0 and CYAN or CREAM, 0.35, 0.15):fade(0.26)
				end
				stab(root, 4.5)
				snd(char, "spring", 0.2, 1.2)
			end)
		end
	end
	local janeAct = {
		tip = function(d) -- the points went in
			glint(d.pos + V(0, 0.8, 0), 2, CREAM, 0.25)
			snd(d.char, "ping", 0.16, 1.9)
		end,
		mend = function(_, root)
			for i = 1, 4 do
				local a = i / 4 * TAU
				local leaf = bit(V(0.45, 0.05, 0.28), CF(root.Position + V(math.cos(a) * 1.8, -1.5, math.sin(a) * 1.8)) * A(math.random() * 6, a, 0), hex(LIFE), 0, "SmoothPlastic")
				fadeOut(leaf, 0.7, { CFrame = leaf.CFrame + V(0, 3.5, 0) })
			end
		end,
		dropped = function(d) home(d.char) end,
	}

	local janeCast = {
		["Fork in the Road"] = function(char, root)
			pose(char, "jane3", 0.5)
			task.delay(0.14, function()
				if not root.Parent then return end
				local o = flat(root)
				local base = (o * CF(0, 0, -1)).Position + V(0, FEET + 0.12, 0)
				local split = (o * CF(0, 0, -6)).Position + V(0, FEET + 0.12, 0)
				stroke(base, split, CYAN, 0.6, 0.6, 0.1) -- the road, and where it forks
				for s = -1, 1, 2 do
					local tip = (o * CF(s * 5, 0, -12)).Position + V(0, FEET + 0.12, 0)
					stroke(split, tip, s < 0 and CYAN or LIFE, 0.6, 0.6, 0.1, 0.08)
					for k = 1, 3 do sprout(split:Lerp(tip, k / 3), 0.7 + math.random() * 0.5, 0.12 + k * 0.05) end
				end
				T.smoke(split, "C8B898", 8, 2, 6, 0.6)
				snd(char, "kerplunk", 0.3, 0.9)
				snd(char, "slash", 0.2, 1.2)
			end)
		end,
		["Fresh Batch"] = function(char, root)
			pose(char, "jane_bake", 0.8)
			local at = (flat(root) * CF(0, 0, -3)).Position + V(0, FEET, 0)
			local parts = cake(at, 0.8)
			for i = 1, 14 do
				local p = at + V((math.random() - 0.5) * 3, 2.6, (math.random() - 0.5) * 3)
				local s = bit(V(0.12, 0.3, 0.12), CF(p), hex(({ "FF6FA8", CYAN, "FFE98A", LIFE })[i % 4 + 1]), 0, "SmoothPlastic")
				task.delay(0.35, fadeOut, s, 0.6, { CFrame = CF(p + V((math.random() - 0.5) * 4, 2.5 + math.random() * 2, (math.random() - 0.5) * 4)) * A(math.random() * 6, math.random() * 6, 0) })
			end
			glint(at + V(0, 3.6, 0), 1.6, "FFFFFF", 0.5, 0.35)
			task.delay(1.1, function() for _, p in parts do fadeOut(p, 0.35, { CFrame = p.CFrame - V(0, 1.6, 0) }) end end)
			snd(char, "spring", 0.25, 1.1)
			snd(char, "ping", 0.25, 1.4, 0.35)
		end,
		["Lifeline"] = function(char, root)
			pose(char, "cast_sweep", 0.45)
			local from = T.hand(char) or root.Position
			local o = flat(root)
			local prev = from
			for i = 1, 8 do -- a living thread, wavering forward, leaves along it
				local nxt = (o * CF(math.sin(i * 1.3) * 1.6, math.cos(i * 0.9) * 0.8 + 0.6, -i * 3.2)).Position
				stroke(prev, nxt, LIFE, 0.3, 0.5, 0.05, i * 0.02)
				local leaf = bit(V(0.45, 0.05, 0.28), CF(nxt) * A(math.random() * 6, math.random() * 6, 0), hex(LEAF), 0, "SmoothPlastic")
				task.delay(0.25, fadeOut, leaf, 0.5, { CFrame = leaf.CFrame - V(0, 1.2, 0) })
				prev = nxt
			end
			snd(char, "whoosh", 0.2, 1.4)
			snd(char, "ping", 0.18, 1.7, 0.1)
		end,
		["Second Helping"] = function(char, root)
			pose(char, "jane_heavy", 0.6)
			task.delay(0.26, function()
				if not root.Parent then return end
				local at = feetOf(root)
				local ring = hoop(CF(at), 1, LIFE, 0.3, 0.2)
				every(0.5, function(t) ring:set(CF(at), 1 + T.ease(t / 0.5) * 13) end, function() ring:fade(0.6) end)
				for i = 1, 22 do
					local a, r = math.random() * TAU, 2 + math.random() * 11
					sprout(at + V(math.cos(a) * r, 0, math.sin(a) * r), 0.5 + math.random() * 1.1, r / 30)
				end
				snd(char, "spring", 0.3, 0.9)
			end)
		end,
	}

	local function janeUlt(d, root)
		local char, DUR, o = d.char, 2.4, flat(root)
		pose(char, "jane_ult", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 70, { TintColor = Color3.fromRGB(220, 255, 210), Saturation = 0.2, Brightness = 0.05 }, 0.5, 1.4, 0.4)
		snd(char, "spring", 0.4, 0.7)
		-- the ground answers her: rings of shoots running outward, three of them, one after the other
		for w = 0, 2 do
			task.delay(0.2 + w * 0.35, function()
				local r0 = 4 + w * 8
				for i = 1, 14 + w * 6 do
					local a = i / (14 + w * 6) * TAU
					sprout(feet + V(math.cos(a) * r0, 0, math.sin(a) * r0), 1 + w * 0.5, i * 0.01)
				end
				snd(char, "kerplunk", 0.25, 1.3 - w * 0.15)
			end)
		end
		-- the Life sigil standing over her: a ring, and a green column she rises inside
		local halo = hoop(o * CF(0, 6, 0) * UPRIGHT, 0.5, LIFE, 0.5, 0.1)
		every(0.9, function(t) halo:set(o * CF(0, 6, 0) * UPRIGHT, 0.5 + T.ease(t / 0.9) * 5) end)
		task.delay(1.55, function()
			if not root.Parent then return end
			halo:fade(0.3)
			local blast = hoop(CF(feet), 1, LIFE, 1.1, 0.05)
			every(0.45, function(t) blast:set(CF(feet), 1 + t / 0.45 * 30) end, function() blast:fade(0.2) end)
			local blast2 = hoop(CF(feet + V(0, 0.2, 0)), 1, CREAM, 0.5, 0.2)
			every(0.55, function(t) blast2:set(CF(feet + V(0, 0.2, 0)), 1 + t / 0.55 * 24) end, function() blast2:fade(0.2) end)
			for i = 1, 20 do local a = i / 20 * TAU glint(feet + V(math.cos(a) * 14, 3 + math.random() * 4, math.sin(a) * 14), 1.4, i % 2 == 0 and "FFFFFF" or LIFE, 0.6, i * 0.02) end
			api().flash(root.Position + V(0, 1, 0), LIFE, 10)
			snd(char, "thunder", 0.35, 1.4)
			snd(char, "ping", 0.35, 1.2)
			if mine(char) then api().shake(0.45, 0.3) end
		end)
		if mine(char) then
			local pts = { o * V(0, 1, -6), o * V(4, 1.5, -7), o * V(3, 8, -9), o * V(0, 22, -16), o * V(0, 18, -22) }
			local looks = { o * V(0, 1.5, 0), o * V(0, 2.5, 0), o * V(0, 4, 0), o * V(0, 0, 0), o * V(0, 0, 0) }
			T.film(root, DUR, function(k) return T.shot(nil, T.ease(k), pts, looks), 60 + 14 * k, 8 end)
		end
	end
	add("jane", { swing = janeSwing, act = janeAct, cast = janeCast, ult = janeUlt, page = { line = "[S] JANE: SAY NOT TODAY.", hit = 1.55 } })

	------------------------------------------------------------------ ROXY, Rogue of Void
	local PINK, VOIDB, NIGHT, STAR = "FF6FF2", "3B7FD9", "0A0A24", "FFE9FF"

	-- a window frame: four bars round a pane, standing across `cf`'s look, size s; shatter() throws the pane
	local function window(cf, s, color, life)
		local parts = {}
		for i = 0, 3 do
			local side = A(0, 0, i * math.pi / 2)
			table.insert(parts, bit(V(s, s * 0.08, 0.08), cf * side * CF(0, s / 2, 0), hex(color), 0))
		end
		table.insert(parts, bit(V(s * 0.06, s, 0.06), cf, hex(color), 0.2)) -- the cross in the middle
		table.insert(parts, bit(V(s, s * 0.06, 0.06), cf, hex(color), 0.2))
		local pane = bit(V(s, s, 0.04), cf, hex(STAR), 0.75, "Glass")
		for _, p in parts do p.Size = p.Size * 0.2 T.tw(p, 0.1, { Size = p.Size * 5 }, Enum.EasingStyle.Back) end
		task.delay(life or 0.3, function()
			for _, p in parts do fadeOut(p, 0.25, { CFrame = p.CFrame * CF(0, 0, -0.5) }) end
			for k = 1, 6 do
				local sh = bit(V(s * 0.3, s * 0.2, 0.03), cf * CF((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0), hex(STAR), 0.4, "Glass")
				fadeOut(sh, 0.4, { CFrame = sh.CFrame * CF((math.random() - 0.5) * 3, -1 - math.random() * 2, -1 - math.random() * 2) * A(math.random() * 4, math.random() * 4, 0) })
			end
			fadeOut(pane, 0.1)
		end)
	end
	local function voidHole(at, r, dur)
		local disc = T.api().part({ Shape = Enum.PartType.Cylinder, Size = V(0.06, 0.1, 0.1), CFrame = CF(at) * A(0, 0, math.pi / 2), Color = hex(NIGHT),
			Material = "SmoothPlastic", Parent = T.folder })
		local rim = hoop(CF(at + V(0, 0.05, 0)), 0.1, VOIDB, 0.35, 0.05)
		every(dur, function(t)
			local k = math.sin(math.min(t / dur, 1) * math.pi) ^ 0.5
			disc.Size = V(0.06, r * 2 * k + 0.05, r * 2 * k + 0.05)
			rim:set(CF(at + V(0, 0.05, 0)), r * k + 0.05)
		end, function() disc:Destroy() rim:destroy() end)
	end

	P.roxy_flourish = clip({ 0.2, { RightShoulder = A(2.6, 0, 0.5), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.3, 0, -0.9), Neck = A(0.25, 0.2, 0), Waist = A(0.1, 0.3, 0) } },
		{ 0.5, { RightShoulder = A(1.6, 0, -0.4), LeftShoulder = A(0.2, 0, -0.8), Waist = A(-0.1, -0.3, 0), Neck = A(0, 0.3, 0) } })
	P.roxy_step = clip({ 0.15, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(0.4, 0, 1.4), LeftShoulder = A(0.4, 0, -1.4), Waist = A(-0.2, 0, 0) } },
		{ 0.5, squat({ RightShoulder = A(0.6, 0, 1.0), LeftShoulder = A(0.6, 0, -1.0) }, 0.4, 0.3) })
	P.roxy_ult = clip({ 0.25, { Root = CFrame.new(0, 1.5, 0), RightShoulder = A(2.9, 0, 0.2), LeftShoulder = A(1.2, 0, -1.2), Neck = A(0.3, 0, 0), Waist = A(0.1, 0.2, 0), RightKnee = A(-0.8, 0, 0) } },
		{ 0.6, { Root = CFrame.new(0, 2.2, 0), RightShoulder = A(2.9, 0, 0.25), LeftShoulder = A(1.4, 0, -1.3), Neck = A(0.35, 0, 0), RightKnee = A(-0.9, 0, 0) } },
		{ 0.72, { Root = CFrame.new(0, 1.8, 0), RightShoulder = A(1.2, 0, -0.8), LeftShoulder = A(1.2, 0, 0.8), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Waist = A(-0.4, 0, 0) } },
		{ 0.92, { Root = CFrame.new(0, 1, 0), RightShoulder = A(1.0, 0, -0.6), LeftShoulder = A(1.0, 0, 0.6), Waist = A(-0.2, 0, 0) } })
	IDLE.roxy = function(t) return { Waist = A(0, 0.15, math.sin(t * 1.1) * 0.06), Neck = A(-0.1, 0.2 + math.sin(t * 0.7) * 0.1, 0), RightShoulder = A(0.1, 0, 0.5), LeftShoulder = A(0, 0, -0.25) } end
	IDLE.roxy_ready = function(t)
		return squat({ RightShoulder = A(1.3, 0, 0.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(1.4, 0, -0.6), LeftElbow = A(0.6, 0, 0), Waist = A(0, -0.3, 0), Neck = A(0.05, 0.3, 0) }, 0.15 + math.sin(t * 2.2) * 0.03, 0.1)
	end

	P.roxy_conjure = clip({ 0.2, squat({ RightShoulder = A(1.0, 0, -0.45), LeftShoulder = A(1.0, 0, 0.45), RightElbow = A(1.7, 0, 0), LeftElbow = A(1.7, 0, 0), Neck = A(-0.25, 0, 0) }, 0.3, 0.1) },
		{ 0.42, squat({ RightShoulder = A(2.7, 0, 0.5), LeftShoulder = A(2.7, 0, -0.5), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0), Neck = A(0.3, 0, 0), Waist = A(0.2, 0, 0) }, 0.1, 0.1) },
		{ 0.62, squat({ RightShoulder = A(0.9, 0, 0.4), LeftShoulder = A(0.9, 0, -0.4), Waist = A(-0.35, 0, 0), Neck = A(0.2, 0, 0) }, 0.45, 0.2) })

	local function roxyShot(d)
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		task.delay(api().fx.RAISED, function()
			if not root.Parent then return end
			local w = char:FindFirstChild("Weapon")
			local m = w and w:FindFirstChild("Muzzle")
			local at = m and m.Position or root.Position + d.dir * 2
			window(CFrame.lookAt(at + d.dir * 0.8, at + d.dir * 2), 1.1, PINK, 0.08)
			glint(at + d.dir * 1.5, 0.6, STAR, 0.25)
			local to = d.to and at + (d.to - at) * 1.06 or root.Position + V(0, 0.3, 0) + d.dir * (d.len or 48) -- the laser: a white core in pink, there and gone, through whoever it hit
			stroke(at, to, PINK, 0.55, 0.16, 0.25)
			stroke(at, to, "FFFFFF", 0.2, 0.12, 0)
			glint(to, 1.2, PINK, 0.2)
			snd(char, "ping", 0.12, 2.2)
		end)
	end

	-- the nothing she is holding: dark squares with a blue edge, going round her
	local nothing = setmetatable({}, { __mode = "k" }) -- char -> { n, parts }
	local function carryNothing(char, n)
		local s = nothing[char]
		local new = not s
		if new and n == 0 then return end
		s = s or { parts = {} }
		nothing[char] = s
		while #s.parts > n do for _, p in table.remove(s.parts) do p:Destroy() end end
		while #s.parts < n do
			local at = char:GetPivot()
			table.insert(s.parts, { bit(V(0.62, 0.62, 0.62), at, hex(VOIDB), 0.45), bit(V(0.46, 0.46, 0.7), at, hex(NIGHT), 0, "SmoothPlastic") })
		end
		if not new then return end
		local root = rootOf(char)
		local conn
		conn = game:GetService("RunService").RenderStepped:Connect(function()
			if #s.parts == 0 or not (char.Parent and root.Parent) or char:GetAttribute("CharId") ~= "roxy" then
				conn:Disconnect()
				for _, p in s.parts do p[1]:Destroy() p[2]:Destroy() end
				if nothing[char] == s then nothing[char] = nil end
				return
			end
			local t = os.clock() * 2.4
			for i, p in s.parts do
				local th = t + i / 3 * TAU
				local cf = CF(root.Position + V(math.cos(th) * 2.6, 0.6 + math.sin(t * 1.3 + i) * 0.4, math.sin(th) * 2.6)) * A(t, th, 0)
				p[1].CFrame, p[2].CFrame = cf, cf
			end
		end)
	end

	local function roxySwing(d) -- her heavy
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		pose(char, "roxy_conjure", 0.65)
		carryNothing(char, 0)
		local over = root.Position + V(0, 4, 0)
		for i = 1, 6 + (d.n or 0) * 3 do
			local a = i * 2.4
			local s = bit(V(0.22, 0.22, 0.22), CF(root.Position + V(math.cos(a) * 3, 1, math.sin(a) * 3)), hex(i % 3 == 0 and PINK or VOIDB), 0)
			fadeOut(s, 0.3, { CFrame = CF(over), Size = V(0.05, 0.05, 0.05) })
		end
		snd(char, "spring", 0.2, 1.6)
	end
	local floorRay = RaycastParams.new()
	local roxyAct = {
		steal = function(d, root) -- a square of it comes off whoever was hit
			local from, char = d.from, d.char
			local p = bit(V(0.8, 0.8, 0.8), CF(from), hex(NIGHT), 0, "SmoothPlastic")
			every(0.22, function(t) if root.Parent then p.CFrame = CF(from:Lerp(root.Position + V(0, 0.8, 0), t / 0.22)) * A(t * 14, t * 9, 0) end end, function()
				p:Destroy()
				if char.Parent then carryNothing(char, d.n) end
			end)
		end,
		cube = function(d, root) -- a perfectly generic object
			local char, s = d.char, d.big and 5 or 2.8
			floorRay.FilterDescendantsInstances = { char, T.folder, workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("FX") }
			local hit = workspace:Raycast(d.pos + V(0, 2, 0), V(0, -30, 0), floorRay)
			local y = hit and hit.Position.Y or root.Position.Y + FEET
			local top, rest = V(d.pos.X, y + 15, d.pos.Z), V(d.pos.X, y + s / 2, d.pos.Z)
			local turn = A(0, math.random() * TAU, 0)
			local c = bit(V(s, s, s) * 0.1, CF(top) * turn, hex("4BE24F"), 0, "SmoothPlastic")
			c.CastShadow = true
			glint(top, s * 0.9, STAR, 0.3)
			local shade = hoop(CF(rest - V(0, s / 2 - 0.12, 0)), 0.5, VOIDB, 0.25, 0.15)
			every(d.dur, function(t)
				local k = t / d.dur
				c.Size = V(s, s, s) * math.min(0.1 + k * 3, 1)
				c.CFrame = CF(top:Lerp(rest, k * k)) * turn
				shade:set(CF(rest - V(0, s / 2 - 0.12, 0)), 0.5 + k * (d.big and 5 or 2.5))
			end, function()
				shade:fade(0.15)
				c.Size, c.CFrame = V(s * 1.15, s * 0.75, s * 1.15), CF(rest - V(0, s * 0.12, 0)) * turn
				T.tw(c, 0.12, { Size = V(s, s, s), CFrame = CF(rest) * turn })
				task.delay(0.35, fadeOut, c, 0.25, { Size = V(s, s, s) * 0.05 }) -- back to nothing
				T.smoke(rest - V(0, s / 2 - 0.3, 0), "C9BCE0", d.big and 8 or 3, 2, 8, 0.5)
				snd(char, "kerplunk", d.big and 0.4 or 0.2, d.big and 0.75 or 1.25)
				if d.big and mine(char) then api().shake(0.3, 0.2) api().punch(3) end
			end)
		end,
	}

	local roxyCast = {
		["Wizard Gun"] = function(char, root)
			pose(char, "roxy_flourish", 0.5)
			local o = flat(root)
			for i = 1, 3 do
				task.delay(0.1 + i * 0.08, function()
					if not root.Parent then return end
					local cf = o * CF((i - 2) * 1.4, 1.4, -3) * A(0, (i - 2) * -0.15, 0)
					window(cf, 1.2, PINK, 0.15)
					for k = 1, 3 do glint((cf * CF(0, 0, -k * 2.5)).Position, 0.7, k == 3 and PINK or STAR, 0.35, k * 0.04) end
					snd(char, "ping", 0.18, 1.6 + i * 0.1)
				end)
			end
		end,
		["Fenestrated Wall"] = function(char, root)
			pose(char, "roxy_step", 0.5)
			local from = root.Position
			window(CFrame.lookAt(from, from + flat(root).LookVector), 6, PINK, 0.25)
			task.delay(0.12, function()
				if not root.Parent then return end
				local to = root.Position
				window(CFrame.lookAt(to - flat(root).LookVector * 0.5, to), 6, PINK, 0.35)
				ghost(char, PINK, 0.4, 0.5)
				snd(char, "glass", 0.3, 1.2)
			end)
			snd(char, "whoosh", 0.2, 1.5)
		end,
		["Out of Sight"] = function(char, root)
			pose(char, "cast_raise", 0.5)
			voidHole(feetOf(root), 4, 0.9)
			ghost(char, VOIDB, 0.6, 0.35)
			for i = 1, 10 do -- stars falling in
				local a = i / 10 * TAU
				local s = bit(V(0.2, 0.2, 0.2), CF(feetOf(root) + V(math.cos(a) * 5, 2 + math.random() * 2, math.sin(a) * 5)), hex(STAR), 0)
				fadeOut(s, 0.6, { CFrame = CF(feetOf(root)), Size = V(0.02, 0.02, 0.02) })
			end
			if mine(char) then T.grade(root.Position, 10, { Saturation = -0.4, TintColor = Color3.fromRGB(180, 200, 255), Brightness = -0.08 }, 0.1, 0.5, 0.4) end
			snd(char, "bass", 0.3, 0.8)
		end,
		["Something from Nothing"] = function(char, root)
			pose(char, "roxy_flourish", 0.6)
			local o = flat(root)
			local shapes = { Enum.PartType.Block, Enum.PartType.Ball, Enum.PartType.Cylinder }
			for i = 1, 9 do -- things that were never there, there
				task.delay(0.1 + i * 0.08, function()
					local at = (o * CF((math.random() - 0.5) * 16, 6 + math.random() * 3, -10 - math.random() * 22)).Position
					local s = 1 + math.random() * 1.4
					local p = T.api().part({ Shape = shapes[i % 3 + 1], Size = V(s, s, s), CFrame = CF(at) * A(math.random() * 6, math.random() * 6, 0),
						Color = hex(i % 2 == 0 and PINK or VOIDB), Material = "SmoothPlastic", Transparency = 1, Parent = T.folder })
					T.tw(p, 0.12, { Transparency = 0 })
					glint(at, s * 1.6, STAR, 0.3)
					fadeOut(p, 0.5, { CFrame = p.CFrame - V(0, 5, 0) })
				end)
			end
			snd(char, "spring", 0.22, 1.5)
		end,
	}

	local function roxyUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "roxy_ult", DUR)
		local centre = (o * CF(0, 0, -14)).Position + V(0, FEET + 0.1, 0)
		T.grade(root.Position, 80, { Saturation = -0.5, TintColor = Color3.fromRGB(170, 180, 255), Contrast = 0.2 }, 0.5, 1.5, 0.4)
		snd(char, "bass", 0.5, 0.6)
		-- the hole opens where the battlefield was, and everything starts to fall toward it
		task.delay(0.4, voidHole, centre, 18, 1.6)
		local stars = {}
		for i = 1, 36 do
			local a, r = math.random() * TAU, 8 + math.random() * 18
			local s = bit(V(0.3, 0.3, 0.3), CF(centre + V(math.cos(a) * r, 1 + math.random() * 8, math.sin(a) * r)), hex(i % 4 == 0 and PINK or STAR), 0)
			table.insert(stars, { s, a, r, s.Position.Y })
		end
		every(1.6, function(t)
			local k = T.ease(t / 1.6)
			for _, q in stars do
				local a = q[2] + k * 2.5
				local r = q[3] * (1 - k)
				q[1].CFrame = CF(centre + V(math.cos(a) * r, (q[4] - centre.Y) * (1 - k), math.sin(a) * r))
			end
		end, function() for _, q in stars do q[1]:Destroy() end end)
		window(o * CF(0, 6, -3), 5, PINK, 1.6)
		-- the snap: it closes on everyone inside
		task.delay(1.75, function()
			if not root.Parent then return end
			local ring = hoop(CF(centre + V(0, 0.2, 0)), 20, VOIDB, 1.2, 0)
			every(0.25, function(t) ring:set(CF(centre + V(0, 0.2, 0)), 20 * (1 - t / 0.25) + 0.1) end, function() ring:destroy() end)
			task.delay(0.25, function()
				api().flash(centre + V(0, 1, 0), PINK, 12)
				for i = 1, 14 do local a = i / 14 * TAU glint(centre + V(math.cos(a) * 3, 1 + math.random() * 3, math.sin(a) * 3), 2, i % 2 == 0 and PINK or STAR, 0.5) end
				snd(char, "thunder", 0.4, 1.5)
				snd(char, "glass", 0.35, 0.9)
				if mine(char) then api().shake(0.5, 0.35) end
			end)
		end)
		if mine(char) then
			local pts = { o * V(-2, 2, 5), o * V(-6, 6, 3), o * V(-4, 24, 2), o * V(0, 34, -8), o * V(2, 10, 6) }
			local looks = { o * V(0, 2, 0), o * V(0, 1, -8), o * V(0, 0, -14), o * V(0, 0, -14), o * V(0, 0, -14) }
			T.film(root, DUR, function(k) return T.shot(nil, T.ease(k), pts, looks), 70, 10 end)
		end
	end
	add("roxy", { shot = roxyShot, swing = roxySwing, act = roxyAct, cast = roxyCast, ult = roxyUlt, page = { line = "[S] ROXY: STEAL THE VOID.", hit = 2.0 } })

	------------------------------------------------------------------ DIRK, Prince of Heart
	local ORANGE, HEART, HAL, STEEL = "F2A400", "FF5FA2", "FF3B3B", "F4F6FA"

	-- one straight cut: a white hairline drawn the instant after the blade passed, then it parts in two and falls away
	local function line(a, b, w, color, delay)
		task.delay(delay or 0, function()
			stroke(a, b, STEEL, w, 0.14, 0)
			task.delay(0.12, function()
				local n = (b - a).Unit:Cross(V(0, 1, 0))
				if n.Magnitude < 0.1 then n = V(1, 0, 0) end
				n = n.Unit * 0.18
				stroke(a + n, b + n, color, w * 0.55, 0.35, 0.2)
				stroke(a - n, b - n, color, w * 0.55, 0.35, 0.2)
			end)
		end)
	end
	local function shades(at, color) -- the triangle shades glint
		glint(at, 1.2, color, 0.35)
	end
	local function heart(cf, s, color, dur) -- a heart outline: two arcs on top, a V beneath
		local up = cf * UPRIGHT
		arc(up * CF(-s * 0.5, 0, 0), s * 0.5, 0, -math.pi * 1.1, color, s * 0.12, 0.1):fade(dur)
		arc(up * CF(s * 0.5, 0, 0), s * 0.5, math.pi * 0.1, -math.pi, color, s * 0.12, 0.1):fade(dur)
		stroke((cf * CF(-s, 0, 0)).Position, (cf * CF(0, -s * 1.2, 0)).Position, color, s * 0.12, dur, 0.1)
		stroke((cf * CF(s, 0, 0)).Position, (cf * CF(0, -s * 1.2, 0)).Position, color, s * 0.12, dur, 0.1)
	end

	P.dirk1 = clip({ 0.14, squat({ RightShoulder = A(0.5, 0, -1.0), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.6, 0, 0.7), LeftElbow = A(1.4, 0, 0), Waist = A(0, 0.9, 0), Neck = A(0, -0.8, 0) }, 0.45, 0.45) },
		{ 0.24, squat({ RightShoulder = A(1.57, 0, 1.6), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.2, 0, -0.5), Waist = A(-0.1, -0.9, 0), Neck = A(0, 0.7, 0) }, 0.5, 0.55) },
		{ 0.82, squat({ RightShoulder = A(1.5, 0, 1.6), LeftShoulder = A(-0.2, 0, -0.5), Waist = A(-0.1, -0.9, 0), Neck = A(0, 0.7, 0) }, 0.48, 0.55) })
	P.dirk2 = clip({ 0.12, squat({ RightShoulder = A(1.5, 0, 1.6), Waist = A(0, -0.8, 0) }, 0.45, 0.5) },
		{ 0.24, squat({ RightShoulder = A(2.5, 0, -0.6), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.3, 0, -0.4), Waist = A(-0.2, 0.7, 0), Neck = A(0.1, -0.5, 0) }, 0.35, -0.3) },
		{ 0.8, squat({ RightShoulder = A(2.4, 0, -0.65), LeftShoulder = A(0.3, 0, -0.4), Waist = A(-0.2, 0.7, 0), Neck = A(0.1, -0.5, 0) }, 0.33, -0.3) })
	P.dirk3 = clip({ 0.1, squat({ Root = A(0, 0.5, 0), RightShoulder = A(1.2, 0, 1.4), Waist = A(0, -0.6, 0) }, 0.4, 0.3) },
		spinKeys(0.14, 0.5, 1, 0.2, { RightShoulder = A(1.57, 0, 1.6), LeftShoulder = A(0.4, 0, -1.4), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.5, 0, 0) }),
		{ 0.85, squat({ RightShoulder = A(0.2, 0, 0.6), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.3, 0, -0.3), Neck = A(0.2, 0, 0) }, 0.3, 0.2) })
	P.dirk_heavy = clip({ 0.32, squat({ RightShoulder = A(0.4, 0, -1.1), RightElbow = A(1.7, 0, 0), LeftShoulder = A(0.4, 0, 0.9), LeftElbow = A(1.6, 0, 0), Waist = A(0.1, 1.1, 0), Neck = A(0, -1.0, 0) }, 0.75, 0.7) },
		{ 0.4, squat({ RightShoulder = A(1.57, 0, 1.65), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.3, 0, -0.7), Waist = A(-0.15, -1.1, 0), Neck = A(0, 0.9, 0) }, 0.8, 0.8) },
		{ 0.9, squat({ RightShoulder = A(1.5, 0, 1.65), LeftShoulder = A(-0.3, 0, -0.7), Waist = A(-0.15, -1.1, 0), Neck = A(0, 0.9, 0) }, 0.78, 0.8) })
	P.dirk_ult = clip({ 0.2, squat({ RightShoulder = A(0.4, 0, -1.1), RightElbow = A(1.7, 0, 0), LeftShoulder = A(1.4, 0, 0.3), LeftElbow = A(1.5, 0, 0), Neck = A(0.15, -0.3, 0) }, 0.6, 0.6) },
		{ 0.66, squat({ RightShoulder = A(0.4, 0, -1.1), RightElbow = A(1.7, 0, 0), LeftShoulder = A(1.45, 0, 0.3), LeftElbow = A(1.5, 0, 0), Neck = A(0.2, -0.3, 0) }, 0.62, 0.6) },
		{ 0.72, squat({ RightShoulder = A(1.57, 0, 1.65), LeftShoulder = A(-0.3, 0, -0.7), Waist = A(-0.15, -1.1, 0), Neck = A(0, 0.9, 0) }, 0.8, 0.8) },
		{ 0.95, squat({ RightShoulder = A(1.5, 0, 1.65), LeftShoulder = A(-0.3, 0, -0.7), Waist = A(-0.15, -1.1, 0), Neck = A(0, 0.9, 0) }, 0.78, 0.8) })
	P.dirk_flash = clip({ 0.06, squat({ RightShoulder = A(0.4, 0, -1.1), RightElbow = A(1.7, 0, 0), LeftShoulder = A(0.4, 0, 0.9), LeftElbow = A(1.6, 0, 0), Waist = A(-0.3, 0.9, 0), Neck = A(0.2, -0.8, 0) }, 0.7, 0.7) },
		{ 0.18, squat({ RightShoulder = A(1.57, 0, 1.6), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.6, 0, -0.5), Waist = A(-0.4, -0.7, 0), Neck = A(0.3, 0.6, 0) }, 0.75, 0.95) },
		{ 0.55, squat({ RightShoulder = A(1.5, 0, 1.5), LeftShoulder = A(-0.4, 0, -0.5), Waist = A(-0.3, -0.7, 0), Neck = A(0.2, 0.5, 0) }, 0.65, 0.8) }, -- held, until it lands
		{ 0.78, squat({ RightShoulder = A(0.5, 0, -0.9), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.6, 0, 0.7), LeftElbow = A(1.5, 0, 0), Waist = A(0, 0.4, 0) }, 0.2, 0.2) }) -- and put away
	IDLE.dirk = function(t) return { RightShoulder = A(0.55, 0, -0.55), RightElbow = A(1.8, 0, 0), LeftShoulder = A(0.55, 0, 0.55), LeftElbow = A(1.8, 0, 0), Neck = A(-0.05, 0.1 + math.sin(t * 0.4) * 0.05, 0) } end
	IDLE.dirk_ready = function()
		return squat({ RightShoulder = A(0.4, 0, -1.0), RightElbow = A(1.6, 0, 0), LeftShoulder = A(0.5, 0, 0.8), LeftElbow = A(1.5, 0, 0), Waist = A(0, 0.6, 0), Neck = A(0, -0.55, 0) }, 0.3, 0.4)
	end

	local function dirkSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		local o = flat(root) * CF(0, 0.5, 0)
		if d.heavy then -- the flash step: gone, there, silence, and then it lands
			pose(char, "dirk_flash", 0.75)
			local wait, up = d.wait or 0.46, V(0, 0.4, 0)
			for i = 0, 3 do task.delay(i * 0.035, function() if root.Parent then ghost(char, i % 2 == 0 and ORANGE or STEEL, 0.4, 0.55) end end) end
			stroke(d.from + up, d.from + up + d.dir * (d.step or 16), STEEL, 0.1, wait, 0.5) -- a hairline where he went
			snd(char, "lunge", 0.25, 1.5)
			task.delay(wait, function()
				if not root.Parent then return end
				line(d.from + up, d.from + up + d.dir * (d.step or 16), 0.5, ORANGE, 0)
				for i, m in d.models or {} do
					local r = m.Parent and m:FindFirstChild("HumanoidRootPart")
					if r then
						local cf = CFrame.lookAt(r.Position, r.Position + d.dir)
						for s = -1, 1, 2 do line((cf * CF(-3.5, s * 2, 0)).Position, (cf * CF(3.5, -s * 2, 0)).Position, 0.32, s < 0 and ORANGE or HEART, 0.02 * i) end
					end
				end
				local head = char:FindFirstChild("Head")
				if head then shades(head.Position + flat(root).LookVector * 0.7, STEEL) end
				snd(char, "slash", 0.35, 0.7)
				snd(char, "tick", 0.25, 1.6, 0.14) -- the sword going home
				if mine(char) and #(d.models or {}) > 0 then api().shake(0.25, 0.14) api().punch(3) end
			end)
			return
		end
		if d.draw then -- the first cut, straight from the sheath: one long flat line
			pose(char, "dirk_heavy", 0.45)
			local len = d.len or 13
			task.delay(0.14, function() -- from where the step has left him
				if not root.Parent then return end
				local at = flat(root) * CF(0, 0.5, 0)
				line((at * CF(-3, 0, -1.5)).Position, (at * CF(3, 0.2, -len)).Position, 0.45, ORANGE)
				line((at * CF(3, 0, -1.5)).Position, (at * CF(-3, 0.2, -len)).Position, 0.2, STEEL, 0.02)
			end)
			local head = char:FindFirstChild("Head")
			if head then shades(head.Position + flat(root).LookVector * 0.7, STEEL) end
			snd(char, "slash", 0.3, 0.85, 0.1)
			snd(char, "glass", 0.12, 1.8, 0.2)
			if mine(char) then task.delay(0.14, function() api().punch(2) end) end
			return
		end
		local combo = d.combo or 1
		pose(char, "dirk" .. combo, combo == 3 and 0.5 or 0.38)
		snd(char, "slash", 0.18, 1.15 + combo * 0.05)
		if combo == 1 then line((o * CF(-5, -0.6, -2)).Position, (o * CF(5, 0.6, -3.2)).Position, 0.28, ORANGE, 0.1)
		elseif combo == 2 then line((o * CF(4, 2.4, -2.5)).Position, (o * CF(-4, -1.4, -2.8)).Position, 0.28, ORANGE, 0.1)
		else
			line((o * CF(-4, 2.5, -3)).Position, (o * CF(4, -1.5, -3)).Position, 0.32, HEART, 0.14)
			line((o * CF(4, 2.5, -3)).Position, (o * CF(-4, -1.5, -3)).Position, 0.32, ORANGE, 0.2)
			snd(char, "slash", 0.2, 1.4, 0.08)
		end
	end

	local dirkCast = {
		["Unbreakable Katana"] = function(char, root)
			pose(char, "dirk1", 0.4)
			local from = root.Position + V(0, 0.4, 0)
			for i = 0, 3 do task.delay(i * 0.04, function() if root.Parent then ghost(char, i % 2 == 0 and ORANGE or STEEL, 0.4, 0.55) end end) end
			task.delay(0.16, function()
				if not root.Parent then return end
				line(from, root.Position + V(0, 0.4, 0), 0.55, ORANGE, 0.12)
				snd(char, "slash", 0.3, 0.8, 0.12)
			end)
			snd(char, "lunge", 0.25, 1.3)
		end,
		["Auto-Responder"] = function(char, root)
			pose(char, "cast_raise", 0.5)
			shades(root.Position + V(0, 1.8, 0) + flat(root).LookVector * 0.6, HAL)
			for s = -1, 1, 2 do
				local at = flat(root) * CF(s * 3, 0, 1)
				for i = 1, 12 do -- him, in red pixels, assembling
					local px = bit(V(0.3, 0.3, 0.3), (at * CF((math.random() - 0.5) * 1.6, (math.random() - 0.5) * 4, (math.random() - 0.5) * 0.8)), hex(HAL), 0.1)
					fadeOut(px, 0.5 + math.random() * 0.3, { CFrame = px.CFrame + V(0, 1.5, 0) })
				end
			end
			snd(char, "tick", 0.25, 1.8)
			snd(char, "ping", 0.2, 2.0, 0.08)
		end,
		["Cut the Thread"] = function(char, root)
			pose(char, "dirk_heavy", 0.6)
			local cf = flat(root) * CF(0, 1.4, -6)
			heart(cf, 2.2, HEART, 0.45)
			task.delay(0.26, function()
				if not root.Parent then return end
				line((cf * CF(-4, 3, 0)).Position, (cf * CF(4, -3.5, 0)).Position, 0.45, HEART, 0)
				for i = 1, 10 do
					local sh = bit(V(0.35, 0.35, 0.05), cf * CF((math.random() - 0.5) * 3, (math.random() - 0.5) * 3, 0) * A(0, 0, math.random() * 6), hex(HEART), 0.1)
					fadeOut(sh, 0.5, { CFrame = sh.CFrame * CF(0, -2.5, (math.random() - 0.5) * 2) })
				end
				snd(char, "slash", 0.3, 0.9)
				snd(char, "glass", 0.25, 1.3, 0.05)
			end)
		end,
		["Splinter"] = function(char, root)
			pose(char, "cast_raise", 0.5)
			for i, a in { -0.8, 0, 0.8 } do
				task.delay(i * 0.08, function()
					if not root.Parent then return end
					local g = ghost(char, HEART, 0.7, 0.4)
					for _, p in g:GetChildren() do T.tw(p, 0.5, { CFrame = (flat(root) * A(0, a, 0) * CF(0, 0, 3)) * flat(root):ToObjectSpace(p.CFrame) }) end
					heart(flat(root) * A(0, a, 0) * CF(0, 2, 3), 0.6, HEART, 0.4)
				end)
			end
			snd(char, "whoosh", 0.25, 1.1)
		end,
	}

	local function dirkUlt(d, root)
		local char, DUR, o = d.char, 2.6, flat(root)
		pose(char, "dirk_ult", DUR)
		local centre = (o * CF(0, 1.2, -12)).Position
		T.grade(root.Position, 80, { Saturation = -0.3, TintColor = Color3.fromRGB(255, 210, 225), Contrast = 0.25 }, 0.3, 1.8, 0.4)
		snd(char, "tick", 0.4, 0.5)
		shades(root.Position + V(0, 1.8, 0) + o.LookVector * 0.6, ORANGE)
		-- sixteen cuts from nowhere: lines appear all over the target, nothing yet separates
		local cuts = {}
		for i = 1, 16 do
			local dir = V(math.random() - 0.5, (math.random() - 0.5) * 0.8, math.random() - 0.5).Unit
			local len = 8 + math.random() * 8
			table.insert(cuts, { centre - dir * len, centre + dir * len })
			task.delay(0.3 + i * 0.05, function()
				stroke(cuts[i][1], cuts[i][2], STEEL, 0.12, 1.2 - i * 0.04, 0.3)
				snd(char, "slash", 0.12, 1.3 + (i % 4) * 0.1)
			end)
		end
		task.delay(1.1, function() heart(CF(centre) * CFrame.lookAt(V(), o.LookVector * -1).Rotation * CF(0, 1.5, 0), 4.5, HEART, 0.9) end)
		-- the sheath clicks: every cut parts at once
		task.delay(1.85, function()
			if not root.Parent then return end
			for _, c in cuts do line(c[1], c[2], 0.35, HEART, 0) end
			api().flash(centre, HEART, 12)
			for i = 1, 18 do
				local sh = bit(V(0.4, 0.4, 0.05), CF(centre + V((math.random() - 0.5) * 6, (math.random() - 0.5) * 6, (math.random() - 0.5) * 6)) * A(math.random() * 6, math.random() * 6, 0), hex(i % 2 == 0 and HEART or ORANGE), 0.1)
				fadeOut(sh, 0.7, { CFrame = sh.CFrame + V((math.random() - 0.5) * 10, -4, (math.random() - 0.5) * 10) })
			end
			snd(char, "tick", 0.5, 1.6)
			snd(char, "thunder", 0.35, 1.6, 0.05)
			snd(char, "glass", 0.3, 0.8, 0.05)
			if mine(char) then api().shake(0.5, 0.35) end
		end)
		if mine(char) then
			local pts = { o * V(0.8, 1.9, -2.2), o * V(0.9, 1.85, -2.6), o * V(6, 3, 2), o * V(10, 4, -6), o * V(4, 3, 8) }
			local looks = { o * V(0, 1.7, 0), o * V(0, 1.7, 0), o * V(0, 1.5, -12), o * V(0, 1.2, -12), o * V(0, 1.2, -12) }
			T.film(root, DUR, function(k) return T.shot(nil, T.ease(k), pts, looks), k < 0.2 and 40 or 70, 6 end)
		end
	end
	add("dirk", { swing = dirkSwing, cast = dirkCast, ult = dirkUlt, page = { line = "[S] DIRK: BREAK THEIR HEARTS.", hit = 1.85 } })

	------------------------------------------------------------------ JAKE, Page of Hope
	local GREEN, HOPE, GOLD, BRASS, WHITE = "1F9400", "FFE98A", "FFC928", "C9A227", "FFFFFF"

	local function casing(from, dir)
		local c = bit(V(0.12, 0.25, 0.12), CF(from), hex(BRASS), 0, "Metal")
		local side = dir:Cross(V(0, 1, 0)).Unit
		fadeOut(c, 0.6, { CFrame = CF(from + side * (1.5 + math.random()) + V(0, 1.2, 0) - dir * 0.5) * A(math.random() * 6, math.random() * 6, 0) })
	end
	local function sunburst(cf, r, n, color, dur) -- rays fanned out behind, like the poster for a picture
		for i = 1, n do
			local a = i / n * TAU
			local tip = cf * V(math.cos(a) * r, math.sin(a) * r, 0)
			stroke(cf.Position + (tip - cf.Position) * 0.2, tip, i % 2 == 0 and color or WHITE, r * 0.08, dur, 0.25, i * 0.01)
		end
	end
	local function pow(at, size) -- a punch landing: a white star and a ring of dust
		glint(at, size, WHITE, 0.25)
		glint(at, size * 0.6, GOLD, 0.3, 0.04)
		T.smoke(at - V(0, 1, 0), "C8B898", 4, 1.5, 5, 0.4)
	end

	P.jake_twirl = clip({ 0.1, { RightShoulder = A(1.0, 0, 0.3), LeftShoulder = A(1.0, 0, -0.3), RightElbow = A(1.6, 0, 0), LeftElbow = A(1.6, 0, 0) } },
		spinKeys(0.12, 0.5, 1, 0.6, { RightShoulder = A(1.4, 0, 1.2), LeftShoulder = A(1.4, 0, -1.2) }),
		{ 0.7, { RightShoulder = A(1.57, 0, 0.1), LeftShoulder = A(1.57, 0, -0.1), Neck = A(0.05, 0, 0) } })
	P.jake_jab = clip({ 0.12, squat({ RightShoulder = A(0.6, 0, 0.3), RightElbow = A(1.8, 0, 0), LeftShoulder = A(1.0, 0, -0.2), LeftElbow = A(1.7, 0, 0), Waist = A(0, 0.4, 0) }, 0.3, 0.3) },
		{ 0.22, squat({ RightShoulder = A(1.57, 0, -0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.8, 0, -0.2), LeftElbow = A(1.9, 0, 0), Waist = A(0, -0.4, 0) }, 0.3, 0.3) },
		{ 0.38, squat({ LeftShoulder = A(1.57, 0, 0.1), LeftElbow = A(0, 0, 0), RightShoulder = A(0.8, 0, 0.2), RightElbow = A(1.9, 0, 0), Waist = A(0, 0.4, 0) }, 0.3, -0.3) },
		{ 0.54, squat({ RightShoulder = A(1.57, 0, -0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(0.8, 0, -0.2), LeftElbow = A(1.9, 0, 0), Waist = A(0, -0.4, 0) }, 0.3, 0.3) },
		{ 0.72, squat({ RightShoulder = A(2.4, 0, -0.1), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.6, 0, -0.2), LeftElbow = A(1.6, 0, 0), Waist = A(0.15, -0.3, 0), Root = CFrame.new(0, 0.4, 0) }, 0.1, 0.2) })
	P.jake_ult = clip({ 0.2, squat({ RightShoulder = A(0.7, 0, -0.6), LeftShoulder = A(0.7, 0, 0.6), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Neck = A(0.4, 0, 0) }, 0.5) },
		{ 0.5, { Root = CFrame.new(0, 0.6, 0), RightShoulder = A(2.9, 0, 0.45), LeftShoulder = A(2.9, 0, -0.45), Neck = A(-0.45, 0, 0), Waist = A(-0.15, 0, 0) } },
		{ 0.9, { Root = CFrame.new(0, 0.3, 0), RightShoulder = A(2.8, 0, 0.5), LeftShoulder = A(2.8, 0, -0.5), Neck = A(-0.4, 0, 0) } })
	local function jab(right) -- one fist out, the other up; the gun stays in it
		local s = right and 1 or -1
		local out, up = right and "Right" or "Left", right and "Left" or "Right"
		return clip({ 0.12, squat({ [out .. "Shoulder"] = A(0.6, 0, 0.3 * s), [out .. "Elbow"] = A(1.9, 0, 0), [up .. "Shoulder"] = A(1.0, 0, 0.2 * s), [up .. "Elbow"] = A(1.8, 0, 0), Waist = A(0, -0.4 * s, 0) }, 0.3, 0.3 * s) },
			{ 0.32, squat({ [out .. "Shoulder"] = A(1.6, 0, -0.12 * s), [out .. "Elbow"] = A(0, 0, 0), [up .. "Shoulder"] = A(0.8, 0, 0.2 * s), [up .. "Elbow"] = A(1.9, 0, 0), Waist = A(-0.1, 0.55 * s, 0), Neck = A(0, -0.4 * s, 0) }, 0.35, 0.4 * s) },
			{ 0.55, squat({ [out .. "Shoulder"] = A(1.5, 0, -0.12 * s), [out .. "Elbow"] = A(0.2, 0, 0), [up .. "Shoulder"] = A(0.8, 0, 0.2 * s), [up .. "Elbow"] = A(1.9, 0, 0), Waist = A(-0.1, 0.45 * s, 0), Neck = A(0, -0.3 * s, 0) }, 0.32, 0.35 * s) })
	end
	P.jake_right, P.jake_left = jab(true), jab(false)
	P.jake_upper = clip({ 0.2, squat({ RightShoulder = A(-0.2, 0, 0.3), RightElbow = A(1.4, 0, 0), LeftShoulder = A(1.0, 0, -0.2), LeftElbow = A(1.8, 0, 0), Waist = A(-0.35, -0.6, 0), Neck = A(0.2, 0.4, 0) }, 0.7, 0.2) },
		{ 0.4, { Root = CFrame.new(0, 0.45, 0), RightShoulder = A(2.7, 0, -0.1), RightElbow = A(0.7, 0, 0), LeftShoulder = A(0.5, 0, -0.3), LeftElbow = A(1.6, 0, 0), Waist = A(0.2, 0.45, 0), Neck = A(0.15, -0.3, 0), LeftHip = A(0.5, 0, 0), LeftKnee = A(-0.9, 0, 0) } },
		{ 0.65, { Root = CFrame.new(0, 0.25, 0), RightShoulder = A(2.8, 0, -0.1), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.4, 0, -0.3), LeftElbow = A(1.4, 0, 0), Waist = A(0.2, 0.4, 0), Neck = A(0.1, -0.3, 0) } })
	local dive = { RightShoulder = A(2.75, 0, 0.15), LeftShoulder = A(2.75, 0, -0.15), RightElbow = A(0, 0, 0), LeftElbow = A(0, 0, 0), Neck = A(0.7, 0, 0), Waist = A(0.15, 0, 0),
		RightHip = A(-0.25, 0, 0.1), LeftHip = A(0.35, 0, -0.1), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-1.1, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.5, 0, 0) }
	local flatOut = table.clone(dive)
	flatOut.Root = CFrame.new(0, 0.3, 0) * A(-1.15, 0, 0) -- flying through the air (6130)
	P.jake_leap = clip({ 0.14, flatOut }, { 0.72, flatOut }, { 0.86, squat({ RightShoulder = A(1.4, 0, 0.15), LeftShoulder = A(1.4, 0, -0.15), Waist = A(-0.2, 0, 0) }, 0.6, 0.4) })
	IDLE.jake = function(t)
		local b = math.abs(math.sin(t * 3))
		return { Root = CFrame.new(0, b * 0.07, 0), RightShoulder = A(0.2, 0, 0.35), LeftShoulder = A(0.2, 0, -0.35), Neck = A(0.05, math.sin(t * 1.3) * 0.25, 0) }
	end
	IDLE.jake_ready = function(t)
		local b = math.abs(math.sin(t * 4.5))
		return squat({ Root = CFrame.new(0, b * 0.1, 0), RightShoulder = A(1.2, 0, 0.3), RightElbow = A(0.7, 0, 0), LeftShoulder = A(1.2, 0, -0.3), LeftElbow = A(0.7, 0, 0), Waist = A(0, 0.15, 0) }, 0.22, 0.2)
	end

	local function jakeShot(d)
		local char, root = d.char, rootOf(d.char)
		if not root or not d.dir then return end
		task.delay(api().fx.RAISED, function()
			local w = char:FindFirstChild("Weapon")
			local m = w and w:FindFirstChild(d.left and "MuzzleL" or "Muzzle")
			local p = m and m.Position or root.Position
			glint(p + d.dir * 0.5, 1.2, d.left and GOLD or WHITE, 0.2)
			casing(p - d.dir * 0.4, d.dir)
			snd(char, "tick", 0.1, 2.2, 0.15)
		end)
	end
	local function jakeSwing(d)
		local char, root = d.char, rootOf(d.char)
		if not root then return end
		if d.leap then -- both guns, all the way through the air
			pose(char, "jake_leap", d.over + 0.12)
			local wait, every_ = d.wait or 0.12, d.every or 0.08
			for i = 0, 1 do api().aim(char, i == 1, d.dir, d.over + 0.1) end
			for i = 0, (d.shots or 6) - 1 do
				task.delay(wait + i * every_, function()
					local w = char:FindFirstChild("Weapon")
					local m = w and w:FindFirstChild(i % 2 == 1 and "MuzzleL" or "Muzzle")
					if not m then return end
					glint(m.Position + d.dir * 0.6, 1.7, i % 2 == 0 and GOLD or WHITE, 0.2)
					casing(m.Position - d.dir * 0.4, d.dir)
					snd(char, "shot", 0.2, 1.1 + (i % 2) * 0.08)
				end)
			end
			snd(char, "whoosh", 0.2, 1.3)
			sunburst(CFrame.lookAt(root.Position - d.dir * 1.5 + V(0, 1.5, 0), root.Position + d.dir * 4 + V(0, 1.5, 0)), 4, 12, GOLD, 0.35)
			if mine(char) then api().punch(3) end
			return
		end
		local combo = d.combo or 1 -- fisticuffs
		pose(char, combo == 1 and "jake_right" or combo == 2 and "jake_left" or "jake_upper", combo == 3 and 0.42 or 0.3)
		task.delay(combo == 3 and 0.11 or 0.08, function()
			if not root.Parent then return end
			pow((flat(root) * CF(combo == 1 and 0.7 or combo == 2 and -0.7 or 0.3, combo == 3 and 2 or 1, -3.4)).Position, combo == 3 and 3 or 1.8)
			snd(char, "hit", 0.2, 0.9 + combo * 0.08)
			if combo == 3 and mine(char) then api().punch(3) end
		end)
		snd(char, "swoosh", 0.15, 1.1 + combo * 0.1)
	end

	local jakeCast = {
		["Twin Pistols"] = function(char, root)
			pose(char, "jake_twirl", 0.55)
			local o = flat(root)
			for i = 0, 7 do
				local a = i / 8 * TAU
				for s = -1, 1, 2 do glint((o * CF(s * 1.5 + math.cos(a) * 0.6, 0.6 + math.sin(a) * 0.6, -0.5)).Position, 0.4, GOLD, 0.2, i * 0.03) end
			end
			task.delay(0.3, function()
				if not root.Parent then return end
				for s = -1, 1, 2 do stroke((flat(root) * CF(s * 0.8, 1, -1)).Position, (flat(root) * CF(s * 0.6, 1, -20)).Position, s < 0 and "8BE36A" or GOLD, 0.25, 0.25, 0.2) end
				snd(char, "shot", 0.25, 1.2)
				snd(char, "shot", 0.25, 1.3, 0.05)
			end)
			snd(char, "swoosh", 0.18, 1.6)
		end,
		["Fisticuffs"] = function(char, root)
			pose(char, "jake_jab", 0.7)
			for i = 1, 4 do
				task.delay(0.12 + (i - 1) * 0.15, function()
					if not root.Parent then return end
					local o = flat(root)
					pow((o * CF(i % 2 == 0 and -0.8 or 0.8, i == 4 and 2.2 or 1.2, -3.6)).Position, i == 4 and 3 or 1.8)
					snd(char, "hit", 0.25, 0.9 + i * 0.08)
				end)
			end
		end,
		["Believe"] = function(char, root)
			pose(char, "jake_ult", 0.8)
			local cf = flat(root) * CF(0, 3, 2.5)
			sunburst(cf, 7, 16, HOPE, 0.8)
			for i = 1, 16 do
				local a = math.random() * TAU
				local s = bit(V(0.2, 0.2, 0.2), CF(root.Position + V(math.cos(a) * 5, -1, math.sin(a) * 5)), hex(i % 2 == 0 and HOPE or WHITE), 0)
				fadeOut(s, 1, { CFrame = s.CFrame + V(0, 7 + math.random() * 3, 0) })
			end
			snd(char, "ping", 0.3, 1.0)
			snd(char, "spring", 0.2, 0.8, 0.1)
		end,
		["Hope Splitter"] = function(char, root)
			pose(char, "shot_heavy", 0.5)
			task.delay(0.2, function()
				if not root.Parent then return end
				local o = flat(root) * CF(0, 1, -1.2)
				for i = 0, 11 do -- two ribbons, white and gold, wound round each other
					local a0, a1 = i * 0.9, (i + 1) * 0.9
					for s = 0, 1 do
						local p0 = (o * CF(math.cos(a0 + s * math.pi) * 0.7, math.sin(a0 + s * math.pi) * 0.7, -i * 2.4)).Position
						local p1 = (o * CF(math.cos(a1 + s * math.pi) * 0.7, math.sin(a1 + s * math.pi) * 0.7, -(i + 1) * 2.4)).Position
						stroke(p0, p1, s == 0 and WHITE or GOLD, 0.35, 0.45, 0, i * 0.015)
					end
				end
				glint((o * CF(0, 0, -1)).Position, 3, WHITE, 0.4)
				snd(char, "thunder", 0.2, 2.0)
				snd(char, "shot", 0.3, 0.7)
			end)
		end,
	}

	local function jakeUlt(d, root)
		local char, DUR, o = d.char, 2.5, flat(root)
		pose(char, "jake_ult", DUR)
		local feet = feetOf(root)
		T.grade(root.Position, 80, { TintColor = Color3.fromRGB(255, 244, 205), Brightness = 0.08, Saturation = 0.15 }, 0.5, 1.5, 0.4)
		snd(char, "ping", 0.4, 0.8)
		-- the poster: a gold sunburst that grows behind him, his hands up, light rising off the ground
		local poster = o * CF(0, 6, 4)
		task.delay(0.2, sunburst, poster, 6, 18, HOPE, 0.7)
		task.delay(0.8, sunburst, poster, 11, 24, GOLD, 0.9)
		for i = 1, 40 do
			local a, r = math.random() * TAU, math.random() * 30
			local s = bit(V(0.25, 0.25, 0.25), CF(feet + V(math.cos(a) * r, 0, math.sin(a) * r)), hex(i % 3 == 0 and WHITE or HOPE), 0)
			task.delay(math.random() * 1.2, fadeOut, s, 1.2, { CFrame = s.CFrame + V(0, 6 + math.random() * 6, 0) })
		end
		task.delay(1.7, function()
			if not root.Parent then return end
			local dome = hoop(CF(feet), 1, HOPE, 1, 0.05)
			every(0.5, function(t) dome:set(CF(feet), 1 + t / 0.5 * 32) end, function() dome:fade(0.6) end)
			for i = 1, 16 do local a = i / 16 * TAU glint(feet + V(math.cos(a) * 20, 2 + math.random() * 5, math.sin(a) * 20), 2.4, i % 2 == 0 and WHITE or GOLD, 0.7, i * 0.02) end
			api().flash(root.Position + V(0, 1, 0), HOPE, 12)
			snd(char, "thunder", 0.35, 1.2)
			snd(char, "ping", 0.35, 1.5)
			if mine(char) then api().shake(0.4, 0.3) end
		end)
		if mine(char) then
			local pts = { o * V(0, 0.4, -4), o * V(-2, 0.6, -6), o * V(-6, 3, -10), o * V(0, 14, -24), o * V(0, 16, -26) }
			local looks = { o * V(0, 3, 0), o * V(0, 3.5, 0), o * V(0, 5, 2), o * V(0, 2, 0), o * V(0, 1, 0) }
			T.film(root, DUR, function(k) return T.shot(nil, T.ease(k), pts, looks), 55 + 20 * k, 8 end)
		end
	end
	for _, name in { "jane_thrust1", "jane_thrust2", "jane_heave", "jane_throw", "roxy_conjure", "dirk_flash", "jake_right", "jake_left", "jake_upper", "jake_leap" } do Poses.solo[P[name]] = true end
	add("jake", { shot = jakeShot, swing = jakeSwing, cast = jakeCast, ult = jakeUlt, page = { line = "[S] JAKE: BELIEVE.", hit = 1.7 } })
end
