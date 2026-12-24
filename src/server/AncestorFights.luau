--[[ How the ancestors fight (their pages in the archive: server/Archive). server/Enemies runs the ordinary half of them, as for any boss, and calls
these for the rest: shared/Content gives each one `acts` = { { id, every, ... } }, and the first that is due happens.
Everything is drawn before it lands. A `shape` is a patch of floor, { k = "circle", p, r } or { k = "lane", a, b, w }; `at` is how long after the warning
it lands, `low` means a jump clears it. e.floor is the middle of the page and e.room how far it reaches; e.struck(player, act) tells the archive who was
caught by what, since most of them have something you mustn't be caught by.

  Mindfang     dice: eight eight-sided dice (05642, 04099), each as wide as what it shows. gaze: the vision eightfold (05409): look away.
  Dualscar     aim: a line that follows you, stops, and then the shot (Ahab's Crosshairs, 04356). storm: lightning along the deck (05408).
  Redglare     dragon: Pyralspite passes over and burns a strip (05418). lunge: through you, three times.
  Darkleer     volley: arrows in a fan (05959). roof: he hits the floor of his cave and it comes down on you. The last arrow: Archive ends it.
  Highblood    honk: rings along the floor. terror: four of him, and the one who isn't laughing is him (05414).
  Summoner     herd: the beasts go through, with gaps (05658). dive: up out of sight, and down on his own shadow.
  Condesce     beams: the Helmsman's red and blue, round and round (05960, 05964). hurl is her own (Enemies). ]]

local RunService = game:GetService("RunService")
local Combat = require(script.Parent.Combat)

local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local SEEN = 0.17 -- as in Enemies: when a player sees it land
local JUMP = 4.4 -- a root this far off the floor has cleared something low
local rng = Random.new()

return function(T) -- T: held, party, faceTo, footing, halt from server/Enemies
	local held, party, faceTo, footing = T.held, T.party, T.faceTo, T.footing
	local acts = {}
	local function now() return os.clock() end
	local function roots(e) local list = {} for _, r in party(e) do table.insert(list, r) end return list end
	local function onFloor(e, p) -- the floor under p, no nearer the edge than a stride
		local d = (p - e.floor) * FLAT
		if d.Magnitude > e.room - 2 then d = d.Unit * (e.room - 2) end
		return V(e.floor.X + d.X, e.floor.Y, e.floor.Z + d.Z)
	end
	local function inside(p, s)
		if s.k == "circle" then return ((p - s.p) * FLAT).Magnitude < s.r + 0.6 end
		local ab, ap = (s.b - s.a) * FLAT, (p - s.a) * FLAT
		return (ap - ab * math.clamp(ap:Dot(ab) / math.max(ab:Dot(ab), 0.01), 0, 1)).Magnitude < s.w / 2 + 0.6
	end
	local function hurt(e, pl, what, mult)
		if not Combat.damagePlayer(pl, e.def.dmg * mult * e.dmgScale, e.root.Position) then return end
		if e.struck then e.struck(pl, what) end
	end
	-- Draws the shapes, waits, and lands them. True if it wasn't stopped before the first landed.
	local function strike(e, what, shapes, warn, mult, more)
		local d = { model = e.model, act = what, shapes = shapes, warn = warn, pos = e.root.Position, floor = e.floor, room = e.room }
		for k, v in more or {} do d[k] = v end
		Combat.fx("page", d)
		if not held(e, warn, true) then
			if e.root.Parent then Combat.fx("pageoff", { model = e.model }) end
			return false
		end
		local times, done = {}, {}
		for _, s in shapes do
			local at = s.at or 0
			if not done[at] then done[at] = {} table.insert(times, at) end
			table.insert(done[at], s)
		end
		for _, at in times do
			task.delay(at + SEEN, function() -- on its way: nothing stops it now
				if not e.alive then return end
				for pl, r in party(e) do
					for _, s in done[at] do
						if (not s.low or r.Position.Y - e.floor.Y < JUMP) and inside(r.Position, s) then hurt(e, pl, what, mult) break end
					end
				end
			end)
		end
		return true
	end

	------------------------------------------------------------------ Mindfang
	function acts.dice(e, Q)
		local who, shapes, rolls = roots(e), {}, {}
		if #who == 0 then return end
		for i = 1, 8 do
			local r = who[(i - 1) % #who + 1]
			local a = rng:NextNumber(0, math.pi * 2)
			rolls[i] = rng:NextInteger(1, 8)
			shapes[i] = { k = "circle", p = onFloor(e, r.Position + V(math.cos(a), 0, math.sin(a)) * (i <= #who and 0 or rng:NextNumber(6, 24))), r = 2 + rolls[i] * 0.75 }
		end
		if strike(e, "dice", shapes, Q.warn, Q.dmg, { rolls = rolls }) then held(e, 0.8) end
	end
	function acts.gaze(e, Q) -- seven pupils: whoever is looking at her when they have all opened wishes they hadn't been
		Combat.fx("page", { model = e.model, act = "gaze", shapes = {}, warn = Q.warn, pos = e.root.Position })
		local t0 = now()
		while now() - t0 < Q.warn do
			local _, r = next(party(e))
			if r then faceTo(e, r.Position) end
			if not held(e, 0.1, true) then if e.root.Parent then Combat.fx("pageoff", { model = e.model }) end return end
		end
		for pl, r in party(e) do
			local d = (e.root.Position - r.Position) * FLAT
			local looks = d.Magnitude < 1 or r.CFrame.LookVector:Dot(d.Unit) > 0.2
			if looks and d.Magnitude < Q.reach then
				hurt(e, pl, "gaze", Q.dmg)
				Combat.fx("pagehit", { act = "gaze", player = pl, pos = r.Position })
			end
		end
		held(e, 0.6)
	end

	------------------------------------------------------------------ Dualscar
	function acts.aim(e, Q)
		for i = 1, Q.n do
			local who = roots(e)
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not r then return end
			Combat.fx("page", { model = e.model, act = "take", shapes = {}, warn = Q.follow, who = r.Parent, pos = e.root.Position, far = Q.reach })
			local t0 = now()
			while now() - t0 < Q.follow do
				if r.Parent then faceTo(e, r.Position) end
				if not held(e, 0.05, true) then if e.root.Parent then Combat.fx("pageoff", { model = e.model }) end return end
			end
			local p = footing(e)
			local q = p + (e.root.CFrame.LookVector * FLAT).Unit * Q.reach
			if not strike(e, "aim", { { k = "lane", a = p, b = q, w = 3.4 } }, Q.warn, Q.dmg) then return end
			if not held(e, Q.gap, true) then return end
		end
	end
	function acts.storm(e, Q) -- in from one side of the deck, a rank at a time, and one for wherever you are
		local a = rng:NextNumber(0, math.pi * 2)
		local dir, side = V(math.cos(a), 0, math.sin(a)), V(-math.sin(a), 0, math.cos(a))
		local shapes = {}
		for row = 1, Q.rows do
			for k = -2, 2 do
				local p = e.floor + dir * ((row - (Q.rows + 1) / 2) * 13) + side * (k * 15 + (row % 2) * 7.5)
				if ((p - e.floor) * FLAT).Magnitude < e.room then table.insert(shapes, { k = "circle", p = p, r = 5, at = (row - 1) * Q.gap }) end
			end
		end
		for _, r in roots(e) do table.insert(shapes, { k = "circle", p = onFloor(e, r.Position), r = 5, at = 0 }) end
		if strike(e, "storm", shapes, Q.warn, Q.dmg) then held(e, Q.rows * Q.gap) end
	end

	------------------------------------------------------------------ Redglare
	function acts.lunge(e, Q)
		for i = 1, Q.n do
			local who = roots(e)
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not r then return end
			faceTo(e, r.Position)
			local p = footing(e)
			local q = onFloor(e, p + (e.root.CFrame.LookVector * FLAT).Unit * (((r.Position - p) * FLAT).Magnitude + 9))
			if not strike(e, "lunge", { { k = "lane", a = p, b = q, w = 3.6 } }, Q.warn, Q.dmg) then return end
			e.model:PivotTo(e.root.CFrame - e.root.Position + q + V(0, e.root.Position.Y - p.Y, 0))
			if not held(e, Q.gap, true) then return end
		end
	end
	function acts.dragon(e, Q) -- three strips out of five, one after another; she stands clear and points
		local a = rng:NextNumber(0, math.pi)
		local dir, side = V(math.cos(a), 0, math.sin(a)), V(-math.sin(a), 0, math.cos(a))
		local wide = e.room * 2 / 5
		local rows = { -2, -1, 0, 1, 2 }
		rng:Shuffle(rows)
		local who = roots(e)
		if who[1] then -- the first is the one you're standing in
			local mine = math.clamp(math.round(((who[1].Position - e.floor):Dot(side)) / wide), -2, 2)
			table.remove(rows, table.find(rows, mine))
			table.insert(rows, 1, mine)
		end
		local shapes = {}
		for i = 1, Q.n do
			local mid = e.floor + side * rows[i] * wide
			local flip = i % 2 == 0 and -1 or 1
			shapes[i] = { k = "lane", a = mid - dir * e.room * flip, b = mid + dir * e.room * flip, w = wide * 0.92, at = (i - 1) * Q.gap }
		end
		if strike(e, "dragon", shapes, Q.warn, Q.dmg) then held(e, (Q.n - 1) * Q.gap + 0.4) end
	end

	------------------------------------------------------------------ Darkleer
	function acts.volley(e, Q)
		for i = 1, Q.sets do
			local who = roots(e)
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not r then return end
			faceTo(e, r.Position)
			local p, look, shapes = footing(e), e.root.CFrame, {}
			for k = 1, Q.n do
				local d = (look * CFrame.Angles(0, (k - (Q.n + 1) / 2) * Q.fan + (i % 2 == 0 and Q.fan / 2 or 0), 0)).LookVector * FLAT
				shapes[k] = { k = "lane", a = p, b = p + d.Unit * Q.reach, w = 2.6 }
			end
			if not strike(e, "volley", shapes, Q.warn, Q.dmg) or not held(e, Q.gap, true) then return end
		end
	end
	function acts.roof(e, Q)
		if not held(e, 0.1, true) then return end
		local shapes = {}
		for wave = 1, Q.waves do
			for _, r in roots(e) do table.insert(shapes, { k = "circle", p = onFloor(e, r.Position + V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) * (wave - 1) * 9), r = 6, at = (wave - 1) * Q.gap }) end
			for _ = 1, 3 do
				local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(8, e.room - 6)
				table.insert(shapes, { k = "circle", p = e.floor + V(math.cos(a) * d, 0, math.sin(a) * d), r = 5, at = (wave - 1) * Q.gap })
			end
		end
		if strike(e, "roof", shapes, Q.warn, Q.dmg) then held(e, Q.waves * Q.gap) end
	end

	------------------------------------------------------------------ the Grand Highblood
	local function ring(e, mid, Q) -- out along the floor from him: jump it
		local t0, was = now(), {}
		while now() - t0 < Q.reach / Q.speed + 0.5 and e.alive do
			for pl, r in party(e) do
				local late = SEEN + math.clamp(pl:GetNetworkPing(), 0, 0.25)
				local at = (now() - t0 - late) * Q.speed
				if was[pl] or at < 0 or at > Q.reach or r.Position.Y - e.floor.Y > JUMP then continue end
				if math.abs(((r.Position - mid) * FLAT).Magnitude - at) < 1.1 then was[pl] = true hurt(e, pl, "honk", Q.dmg) end
			end
			RunService.Heartbeat:Wait()
		end
	end
	function acts.honk(e, Q)
		for i = 1, Q.n do
			local mid = footing(e)
			Combat.fx("page", { model = e.model, act = "honk", shapes = {}, warn = i == 1 and Q.warn or Q.gap, pos = mid, speed = Q.speed, reach = Q.reach, i = i })
			if not held(e, i == 1 and Q.warn or Q.gap, true) then if e.root.Parent then Combat.fx("pageoff", { model = e.model }) end return end
			task.spawn(ring, e, mid, Q)
		end
		held(e, 0.8)
	end
	function acts.terror(e, Q)
		local low = e.root.Position.Y - footing(e).Y
		local spin, real, spots = rng:NextNumber(0, math.pi * 2), rng:NextInteger(1, 4), {}
		for i = 1, 4 do
			local a = spin + i * math.pi / 2
			spots[i] = e.floor + V(math.cos(a), 0, math.sin(a)) * e.room * 0.62
		end
		Combat.fx("page", { model = e.model, act = "terror", shapes = {}, warn = Q.warn, pos = e.floor, spots = spots, real = real, near = Q.near })
		e.dummyImmune = true
		e.model:PivotTo(CFrame.lookAt(spots[real] + V(0, low, 0), e.floor + V(0, low, 0)))
		local t0, ok = now(), true
		while ok and now() - t0 < Q.warn do ok = held(e, 0.1) end
		e.dummyImmune = nil
		if not ok then return end
		for pl, r in party(e) do
			if ((r.Position - spots[real]) * FLAT).Magnitude > Q.near then
				hurt(e, pl, "terror", Q.dmg)
				Combat.fx("pagehit", { act = "terror", player = pl, pos = r.Position })
			end
		end
		held(e, Q.rest)
	end

	------------------------------------------------------------------ the Summoner
	function acts.herd(e, Q) -- lanes all the way across, some of them empty; then again the other way
		local turn0 = rng:NextNumber(0, math.pi)
		for pass = 1, Q.n do
			local a = turn0 + (pass - 1) * math.pi / 2
			local dir, side = V(math.cos(a), 0, math.sin(a)), V(-math.sin(a), 0, math.cos(a))
			local wide, shapes = e.room * 2 / Q.lanes, {}
			local gap1 = rng:NextInteger(1, Q.lanes)
			local gap2 = (gap1 + rng:NextInteger(2, Q.lanes - 2) - 1) % Q.lanes + 1
			for i = 1, Q.lanes do
				if i == gap1 or i == gap2 then continue end
				local mid = e.floor + side * (i - (Q.lanes + 1) / 2) * wide
				table.insert(shapes, { k = "lane", a = mid - dir * e.room, b = mid + dir * e.room, w = wide * 0.86 })
			end
			if not strike(e, "herd", shapes, Q.warn, Q.dmg, { pass = pass }) or not held(e, Q.gap, true) then return end
		end
	end
	function acts.dive(e, Q)
		local low = e.root.Position.Y - footing(e).Y
		for i = 1, Q.n do
			local who = roots(e)
			local r = who[(i - 1) % math.max(#who, 1) + 1]
			if not r then return end
			local to = onFloor(e, r.Position)
			if not strike(e, "dive", { { k = "circle", p = to, r = Q.radius } }, Q.warn, Q.dmg, { i = i }) then return end
			local from = e.root.Position
			e.model:PivotTo(CFrame.lookAt(to + V(0, low, 0), to + V(0, low, 0) + ((to - from) * FLAT + V(0.01, 0, 0)).Unit))
			if not held(e, Q.gap, true) then return end
		end
	end

	------------------------------------------------------------------ the Condesce, on her own bridge
	function acts.beams(e, Q)
		local a0, way = rng:NextNumber(0, math.pi), rng:NextNumber() < 0.5 and 1 or -1
		Combat.fx("page", { model = e.model, act = "beams", shapes = {}, warn = Q.warn, pos = e.floor, floor = e.floor, room = e.room, a = a0, spin = Q.spin * way, dur = Q.dur })
		if not held(e, Q.warn) then Combat.fx("pageoff", { model = e.model }) return end
		task.spawn(function() -- she goes on fighting while they go round
			local t0, again = now(), {}
			while e.alive and now() - t0 < Q.dur do
				for pl, r in party(e) do
					if (again[pl] or 0) > now() or r.Position.Y - e.floor.Y > JUMP then continue end
					local t = now() - t0 - SEEN - math.clamp(pl:GetNetworkPing(), 0, 0.25)
					if t < 0 then continue end
					local a, d = a0 + Q.spin * way * t, (r.Position - e.floor) * FLAT
					local off = math.abs(d.X * math.sin(a) - d.Z * math.cos(a)) -- one line right through the middle: red on one side, blue on the other
					if off < 1.5 and d.Magnitude > 3 then again[pl] = now() + 1 hurt(e, pl, "beams", Q.dmg) end
				end
				RunService.Heartbeat:Wait()
			end
		end)
	end

	return acts
end
