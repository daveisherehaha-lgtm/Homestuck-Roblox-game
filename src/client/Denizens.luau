--[[ TYPHEUS and YALDABAOTH, two Denizens. Drawn full length in the animations on pages 8986 (07083: Typheus) and 7897 (05994: Yaldabaoth);
Yaldabaoth again in 08058, 08059 and 08075_1; Typheus as Jade remembers him in 07082.
Measured off the two paintings, floor to the top of the head 100 studs: neck a sixth of that wide and hardly narrower at the top than the
coil is at the bottom (17 to 24); one big coil on the floor in front, 48 across; the rest of him in loops behind that thin out to the tail.
Signature shapes: a pillar of a neck out of one heavy coil; a skin of thick plates, each a little proud of the next, with a black line between;
no face. Typheus has a storm of dead pixels where his is, on a white neck that turns green a third of the way down. Yaldabaoth has a light too
bright to look into, under the dark dome of his head (08059).
Breaks: the hollow in the coil, the loops either side, Typheus's tail up a pipe. They coil opposite ways, as they are painted.
Attitude: reared up, looking down. "speak": he bends down over you, and what he has for a face gets louder.
They are the comic's size, not a boss's: nothing here is an enemy (client/Lairs puts them in their chambers).

return function(T, X): T the tools of client/Underlings, X client/Exiles, for its kit. ]]

local Den = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Denizens"))

return function(T, X)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local spline, ease, spring, PAPER, groupsOf = T.spline, T.ease, T.spring, T.PAPER, X.kit.groupsOf
	local function hex(h) return Color3.fromHex(h) end
	local E = { looks = { typheus = { {} }, yaldabaoth = { {} } }, moves = { "speak" }, parts = {}, pose = {} }
	local WHITE = hex("FFFFFF")

	-- One plate, from its top edge (0) to its bottom one (1): how proud it stands.
	local function proud(u) return 1 + 0.018 * math.sin(math.pi * u) - 0.035 * (math.exp(-(u / 0.05) ^ 2) + math.exp(-((1 - u) / 0.05) ^ 2)) end
	local FINE, ROUGH = { 0, 0.018, 0.08, 0.22, 0.4, 0.6, 0.78, 0.93, 0.982 }, { 0, 0.03, 0.2, 0.6, 0.97 }
	local SCALY = { 0, 0.018 } -- the neck, close enough to see the scales on
	for i = 1, 13 do table.insert(SCALY, 0.018 + 0.964 * i / 13) end

	--[[ The whole length of him. skin(s, u, k, j): the colour s studs from the top of the neck, u of the way down a plate, k-th band, j-th scale round.
	Returns the groups and at(s) -> point, radius. The neck bends at every plate, the end of the tail in five places. ]]
	local function serpent(id, skin, line, inkColor)
		local groups, group, add = groupsOf()
		local P0, R0 = spline(Den.list[id].path, 1400)
		local long = { 0 }
		for i = 2, #P0 do long[i] = long[i - 1] + (P0[i] - P0[i - 1]).Magnitude end
		local L, i = long[#long], 1
		local function at(s)
			if long[i] > s then i = 1 end
			while i < #P0 - 1 and long[i + 1] < s do i += 1 end
			local u = math.clamp((s - long[i]) / (long[i + 1] - long[i]), 0, 1)
			return P0[i]:Lerp(P0[i + 1], u), R0[i] + (R0[i + 1] - R0[i]) * u
		end
		local cuts = { 0 }
		while cuts[#cuts] < L do
			local s = cuts[#cuts]
			local _, r = at(s)
			local step = math.clamp(r * 1.3, 3, 15)
			table.insert(cuts, s + step * 1.6 > L and L or s + step)
		end
		local function piece(g, a, b) -- plates a to b - 1, as one tube
			local pts, rad, tone = {}, {}, {}
			local _, r = at(cuts[a])
			local neck = b == a + 1 and cuts[b] < 80
			local n = neck and 38 or r > 8 and 28 or r > 4.5 and 16 or 10
			for q = a, b - 1 do
				for k, u in neck and SCALY or r > 6.5 and FINE or ROUGH do
					local s = cuts[q] + (cuts[q + 1] - cuts[q]) * u
					local p, w = at(s)
					table.insert(pts, p) table.insert(rad, w * proud(u)) table.insert(tone, { s, u, k })
				end
			end
			local p, w = at(cuts[b])
			table.insert(pts, p) table.insert(rad, w * proud(1))
			local shape = Sculpt.shape():tube(pts, rad, n)
			for k, q in tone do
				for j = 0, n - 1 do
					local c = (q[2] < 0.015 or q[2] >= 0.965) and line or skin(q[1], q[2], q[3], j)
					local base = ((k - 1) * n + j) * 2
					shape.T[base + 1].c, shape.T[base + 2].c = c, c
				end
			end
			add(g, shape, { color = line, ink = math.clamp(r * 0.035, 0.1, 0.36), inkColor = inkColor })
		end
		local function knuckle(g, s) -- what shows in the crack when two plates bend apart
			local p, r = at(s)
			add(g, Sculpt.shape():blob(CF(p), r * 0.95, r * 0.95, r * 0.95, 22), { color = line, ink = 0 })
		end
		-- the neck: as many plates as stand clear of the floor
		local K = 1
		while at(cuts[K + 1]).Y > 24 do K += 1 end
		local coil = group("coil", CF((at(cuts[K + 1]))))
		knuckle(coil, cuts[K + 1])
		for q = K, 1, -1 do
			local g = group("neck" .. (K + 1 - q), CF((at(cuts[q + 1]))), q == K and "coil" or "neck" .. (K - q))
			piece(g, q, q + 1)
			if q > 1 then knuckle(g, cuts[q]) end
		end
		local tail = #cuts - 1
		while L - cuts[tail] < 120 do tail -= 1 end
		local a = K + 1
		local loops = {} -- in lengths, because one mesh may only have 20,000 triangles
		local function loop(q)
			local i = (q - K - 1) // 6 + 1
			loops[i] = loops[i] or group("loop" .. i, CF((at(cuts[q]))), "coil")
			return loops[i]
		end
		while a < tail do local b = math.min(a + 3, tail) piece(loop(a), a, b) a = b end
		knuckle(coil, cuts[tail])
		local rng = Random.new(#id) -- creases part of the way round, where he bends
		for q = K + 1, tail - 1 do
			local _, r = at(cuts[q])
			for _ = 1, r > 9 and 2 or 1 do
				local s = cuts[q] + (cuts[q + 1] - cuts[q]) * rng:NextNumber(0.2, 0.8)
				local p, w = at(s)
				local ahead = (at(s + 1)) - p
				local cf = CFrame.lookAt(p, p + ahead)
				local from, wide = rng:NextNumber(-0.4, 2.6), rng:NextNumber(0.7, 1.7)
				local pts, rad = {}, {}
				for k = 0, 14 do
					local a = from + wide * k / 14
					pts[k + 1] = cf * V(math.cos(a) * w * 1.012, math.sin(a) * w * 1.012, 0.9 * math.sin(k * 0.5))
					rad[k + 1] = 0.17 * math.sin(math.pi * (0.06 + 0.88 * k / 14))
				end
				add(loop(q), Sculpt.shape():tube(pts, rad, 5), { color = line, ink = 0 })
			end
		end
		local links = 5
		for t = 1, links do
			local from = tail + math.floor((#cuts - tail) * (t - 1) / links)
			local to = tail + math.floor((#cuts - tail) * t / links)
			local g = group("tail" .. t, CF((at(cuts[from]))), t == 1 and "coil" or "tail" .. (t - 1))
			piece(g, from, to)
			if t < links then knuckle(g, cuts[to]) end
		end
		return groups, group, add, at, "neck" .. K
	end

	local function rays(centre, n, near, far, seed, thick, up) -- spikes of light; they reach further to the sides than up, as in 08059
		local rng, s = Random.new(seed), Sculpt.shape()
		for k = 1, n do
			local a = (k + rng:NextNumber(-0.3, 0.3)) / n * TAU
			local dir = V(math.cos(a), math.sin(a), rng:NextNumber(-0.55, 0.1)).Unit
			local l = rng:NextNumber(0.45, 1) * far * (up + (1 - up) * math.abs(math.cos(a)) ^ 1.5)
			s:merge(Sculpt.shape():tube({ centre + dir * near, centre + dir * (near + l * 0.3), centre + dir * (near + l) }, { thick, thick * 0.6, 0 }, 5))
		end
		return s
	end

	------------------------------------------------------------------ Typheus
	local GREEN, DEEP, PALE, GREY = hex("0F9E1A"), hex("0C8C15"), hex("ECEEEC"), hex("DADDDB")
	function E.parts.typheus()
		local groups, group, add, at, top = serpent("typheus", function(s, _, k, j)
			-- the white gives out scale by scale
			local dust = math.noise(s * 0.55, j * 0.63, 4.2) * 11 + ((k + j) % 2) * 3
			if s + dust < 37 then return (k + j) % 2 == 0 and PALE or GREY end
			return s < 66 and (k + j) % 2 == 0 and DEEP or GREEN
		end, hex("053A08"), hex("021A04"))
		local head = group("head", CF((at(0))), top)
		local C = V(0, 94, -8)
		add(head, Sculpt.shape():blob(CF(C) * A(math.pi / 2, 0, 0), 11.6, 11.2, 12, 30), { color = GREY, ink = 0 })
		local rng = Random.new(8986)
		local MIX = { { 0.42, WHITE }, { 0.6, hex("BFC3C0") }, { 0.69, hex("7E8480") }, { 0.86, hex("14D424") }, { 0.93, hex("0B7A12") }, { 1, hex("3C3FC8") } }
		local function storm(n)
			local s = Sculpt.shape()
			for _ = 1, n do
				local d = rng:NextUnitVector()
				local f = rng:NextNumber() ^ 1.9 -- thick on him, thinning out
				local p = C + V(d.X * 1.12, d.Y, d.Z) * (11 + 9.5 * f)
				p = V(math.round(p.X / 0.7) * 0.7, math.round(p.Y / 0.7) * 0.7, math.round(p.Z / 0.7) * 0.7)
				local h = V(rng:NextInteger(1, f < 0.4 and 4 or 3), rng:NextInteger(1, f < 0.4 and 3 or 1), 1) * 0.35
				local roll, col = rng:NextNumber(), nil
				for _, m in MIX do if roll <= m[1] then col = m[2] break end end
				local b = #s.P
				for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do table.insert(s.P, p + V(x, y, z) * h) table.insert(s.core, p) end end end
				for _, q in { { 1, 2, 4, 3 }, { 5, 6, 8, 7 }, { 1, 2, 6, 5 }, { 3, 4, 8, 7 }, { 1, 3, 7, 5 }, { 2, 4, 8, 6 } } do
					table.insert(s.T, { b + q[1], b + q[2], b + q[3], c = col }) table.insert(s.T, { b + q[1], b + q[3], b + q[4], c = col })
				end
			end
			return s
		end
		for k = 0, 3 do add(group("static" .. k, CF(C), "head"), storm(k == 0 and 320 or 260), { color = WHITE, ink = 0, facing = PAPER }) end
		for k = 1, 2 do
			local g = group("rays" .. k, CF(C), "head")
			g.mat = Enum.Material.Neon
			add(g, rays(C, 34, 12, 26, 70 + k, 0.75, 0.8), { color = WHITE, ink = 0 })
		end
		return groups, V(24, 106, 24)
	end

	------------------------------------------------------------------ Yaldabaoth
	local RED, BLOOD, RIM, DARK = hex("E81A0C"), hex("D61609"), hex("FF6428"), hex("8E0E08")
	function E.parts.yaldabaoth()
		local LINE, INK = hex("3E0502"), hex("1C0100")
		local groups, group, add, at, top = serpent("yaldabaoth", function(s, u, k, j)
			if u > 0.9 then return RIM end -- the lit lip of every plate
			if s < 26 then return DARK:Lerp(BLOOD, math.floor(math.clamp(s / 26 + ((k + j) % 2) * 0.12, 0, 1) * 6) / 6) end
			return s < 66 and (k + j) % 2 == 0 and BLOOD or RED
		end, LINE, INK)
		for i, g in groups do -- the seam down the front of his neck
			local n = tonumber(g.name:match("^neck(%d+)$"))
			if not n or n % 3 == 0 then continue end
			local lo = g.joint.Position
			local hi = V(0, 84, -8)
			for _, o in groups do if o.name == "neck" .. (n + 1) then hi = o.joint.Position end end
			local pts, rad = {}, {}
			for q = 0, 8 do
				local t = 0.03 + 0.94 * q / 8
				local p, best = lo:Lerp(hi, t), nil
				for w = 0, 60 do local c, r = at(w / 60 * 95) if not best or math.abs(c.Y - p.Y) < math.abs(best[1].Y - p.Y) then best = { c, r } end end
				pts[q + 1] = V(best[1].X + 0.7 * math.sin(q * 0.8 + i * 1.7), p.Y, best[1].Z - best[2] * 1.03)
				rad[q + 1] = 0.34 * math.sin(math.pi * (0.1 + 0.8 * q / 8))
			end
			add(g, Sculpt.shape():tube(pts, rad, 6), { color = LINE, ink = 0 })
		end
		local head = group("head", CF((at(0))), top)
		-- a dome, higher on his right, with a plate across it
		local rings = {}
		for _, q in { { 81, 8.8, 8.8, 0 }, { 84.5, 10.6, 10, 0 }, { 88.5, 13.6, 11.6, 0.4 }, { 93, 15.4, 12.6, 0.9 }, { 98, 15.7, 12.6, 1.5 }, { 102.5, 14.4, 11.4, 2.2 }, { 106.5, 11.8, 9.2, 2.9 }, { 109.6, 8, 6.2, 3.5 },
			{ 111.4, 3.8, 3, 3.9 }, { 111.9, 0, 0, 4 } } do
			table.insert(rings, { cf = CF(q[4], q[1], -6) * A(math.pi / 2, 0, 0), rx = q[2], ry = q[3] })
		end
		add(head, Sculpt.shape():loft(rings, 34), { color = hex("5C0805"), ink = 0.38, inkColor = INK })
		for _, q in { { 101.5, 14.75, 11.75, 2.05 }, { 95.6, 15.75, 12.75, 1.2 } } do
			local pts, rad = {}, {}
			for k = 0, 24 do
				local a = math.pi * (0.02 + 0.96 * k / 24)
				pts[k + 1] = V(q[4] + math.cos(a) * q[2], q[1] + 2.4 * math.sin(a), -6 - math.sin(a) * q[3] * 0.97)
				rad[k + 1] = 0.3 * math.sin(math.pi * (0.1 + 0.8 * k / 24)) + 0.05
			end
			add(head, Sculpt.shape():tube(pts, rad, 6), { color = hex("A8240E"), ink = 0 })
		end
		local C = V(0.4, 90.5, -17.5)
		local glow = group("glow", CF(C), "head")
		glow.mat = Enum.Material.Neon
		add(glow, Sculpt.shape():blob(CF(C), 12.6, 6.6, 4.6, 26), { color = WHITE, ink = 0 })
		for k = 1, 2 do
			local g = group("rays" .. k, CF(C), "head")
			g.mat = Enum.Material.Neon
			add(g, rays(C, 22, 3, 38, 90 + k, 1.25, 0.34), { color = WHITE, ink = 0 })
		end
		return groups, V(24, 112, 24)
	end

	------------------------------------------------------------------ motion
	local Prefs = script.Parent:FindFirstChild("Settings")
	Prefs = Prefs and require(Prefs)
	local function each(r, name, fn)
		for _, j in r.order do if j.name:sub(1, #name) == name then for _, m in j.motors do fn(m.Part1, j.name) end end end
	end
	local function sway(r, dt, t)
		local P, w = {}, t + r.phase
		local n = 0
		for _, j in r.order do if j.name:sub(1, 4) == "neck" then n += 1 end end
		local down = 0
		if r.act == "speak" then
			local k = t - r.actT
			if k < 7 then down = math.clamp(k / 1.8, 0, 1) - math.clamp((k - 4.8) / 2.2, 0, 1) down = down * down * (3 - 2 * down) else r.act = nil end
		end
		local cam = workspace.CurrentCamera
		local turn = 0
		if cam and r.root then -- he watches you, slowly
			local p = r.root.CFrame:PointToObjectSpace(cam.CFrame.Position)
			turn = math.clamp(math.atan2(-p.X, -p.Z), -0.7, 0.7)
		end
		turn = spring(r, "turn", turn, dt, 1.2, 2.2)
		for i = 1, n do
			local breath = 0.012 * math.sin(w * 0.55 - i * 0.7)
			P["neck" .. i] = A(breath - 0.085 * down, turn / n * 0.8, 0.016 * math.sin(w * 0.37 - i * 0.55))
		end
		P.head = A(0.05 * math.sin(w * 0.42) - 0.16 * down, turn * 0.2, 0.03 * math.sin(w * 0.31))
		for i = 1, 5 do P["tail" .. i] = A(0, 0.035 * math.sin(w * 0.8 - i * 0.9), 0) end
		return CFrame.identity, P, down
	end
	local function calm() return Prefs and Prefs.values.flashes == false end

	function E.pose.typheus(r, dt, t)
		local body, P, down = sway(r, dt, t)
		local step = calm() and 0 or math.floor(t / (0.11 - 0.05 * down)) -- the picture never settles; for somebody with flashes off it does
		if r.step ~= step then
			r.step = step
			each(r, "static", function(p, name)
				local k = tonumber(name:sub(7))
				p.Transparency = (k == 0 or k ~= step % 3 + 1) and 0 or 1
			end)
		end
		P.static0 = step == 0 and CFrame.identity or A(0, 0, (step % 4) * math.pi / 2)
		local seen = down > 0.5
		if r.seen ~= seen then
			r.seen = seen
			each(r, "rays", function(p) p.Color, p.Transparency, p.CastShadow = hex("7CFF6A"), seen and 0.35 or 1, false end)
		end
		P.rays1, P.rays2 = A(0, 0, t * 0.12), A(0, 0, -t * 0.09)
		return body, P
	end
	function E.pose.yaldabaoth(r, dt, t)
		local body, P, down = sway(r, dt, t)
		local bright = down > 0.5 and 1 or 0
		if r.seen ~= bright then
			r.seen = bright
			each(r, "glow", function(p) p.Color, p.CastShadow = hex("FFF6D8"), false end)
			each(r, "rays", function(p, name) p.Color, p.CastShadow = hex(name == "rays1" and "FFF3C8" or "FFCE5C"), false p.Transparency = bright == 1 and 0.1 or 0.4 end)
		end
		P.rays1, P.rays2 = A(0, 0, t * 0.1), A(0, 0, -t * 0.07)
		return body, P
	end

	return E
end
