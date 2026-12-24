--[[ Dreaming a memory again: the short game in each of the six standing Dream Bubbles (shared/Reveries has the list and the numbers).
One runs at a time in a bubble, for everybody who is in it, and somebody who walks in halfway is in it too. The server moves everything and decides
every point; client/Reverie draws the clock, the score and what only one player should see (the squares a knight may go to). ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local L = require(Shared.Reveries)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)

local Reverie = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local PAPER, INK, GOLD = K.PAPER, K.INK, K.GOLD
local BLACK = Color3.new(0, 0, 0)
local rng = Random.new()
local TAU = math.pi * 2
local R = 21 -- a bubble's ground

local function rootOf(pl) return pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") end
local function flat(a, b) return ((a - b) * V(1, 0, 1)).Magnitude end
local function book(p)
	p.Reverie = p.Reverie or {}
	for _, k in { "best", "day", "par" } do p.Reverie[k] = p.Reverie[k] or {} end
	return p.Reverie
end

------------------------------------------------------------------ a game, whichever it is
-- r: { id, c = the ground's middle, m = what it puts there, t = seconds gone, dur, scores = { [player] = n } }
local running = {} -- id -> r
local function part(r, size, cf, color, mat, props) return K.part(size, r.c * cf, color, mat, r.m, props) end
local function disc(r, h, d, cf, color, mat, props) return K.cyl(h, d, r.c * cf, color, mat, r.m, props) end
local function inside(r) -- who is dreaming it, and where they stand (in the bubble's own space)
	local out = {}
	for _, pl in Players:GetPlayers() do
		local root = pl:GetAttribute("Floor") == "dreams" and rootOf(pl)
		if root then
			local at = r.c:PointToObjectSpace(root.Position)
			local far = r.id == "derse" and 44 or R + 5
			if math.abs(at.Y) < 60 and V(at.X, 0, at.Z).Magnitude < far then out[pl] = at end
		end
	end
	return out
end
local function join(r, pl)
	if r.scores[pl] or r.quit[pl] then return end
	r.scores[pl] = 0
	local p = Data.get(pl)
	pl:SetAttribute("Safe", (r.c * CF(0, 4, -12)).Position) -- falling off puts you back in it
	pl:SetAttribute("Dreaming", r.id) -- the lobby's windows get out of the way (client/UI)
	if r.id == "derse" then pl:SetAttribute("Dreamself", true) end -- client/Main: flight
	Net.FX:FireClient(pl, "reverie", { id = r.id, ends = r.ends, best = p and book(p).best[r.id] or 0, how = r.how })
	if r.joined then r.joined(pl) end
end
local function point(r, pl, n, at)
	if not r.scores[pl] then return end
	r.scores[pl] = math.max(0, r.scores[pl] + n)
	Net.FX:FireClient(pl, "reveriepoint", { n = r.scores[pl], d = n, at = at })
end
local function tell(r, how, cry) -- what to do has changed; cry: the one word of it that goes across the screen
	r.how, r.cry = how, cry
	for pl in r.scores do if pl.Parent then Net.FX:FireClient(pl, "reveriehow", { how = how, cry = cry }) end end
end
local function finish(r)
	running[r.id] = nil
	if r.done then r.done() end
	r.m:Destroy()
	local def = L.list[r.id]
	for pl, n in r.scores do
		if not pl.Parent then continue end
		pl:SetAttribute("Dreaming", nil)
		if r.id == "derse" then pl:SetAttribute("Dreamself", nil) end
		if pl:GetAttribute("Floor") == "dreams" then pl:SetAttribute("Safe", Reverie.spawn) end
		local p = Data.get(pl)
		if not p then continue end
		local b, paid, extra = book(p), 0, nil
		local new = n > (b.best[r.id] or 0)
		if new then b.best[r.id] = n end
		if n > 0 and b.day[r.id] ~= os.time() // 86400 then
			b.day[r.id] = os.time() // 86400
			paid = L.pay(n)
			Data.addGrist(pl, paid)
			Data.addXP(pl, 30)
		end
		if n >= def.par and not b.par[r.id] then
			b.par[r.id] = true
			local all = true
			for _, id in L.order do all = all and b.par[id] end
			if all then extra = L.ALL Data.addGrist(pl, L.ALL) end
		end
		Data.push(pl)
		Net.FX:FireClient(pl, "reverieend", { id = r.id, n = n, best = b.best[r.id] or 0, new = new, paid = paid, par = n >= def.par, all = extra })
		local top = Reverie.top[r.id]
		if n > 0 and (not top or n > top.n) then Reverie.top[r.id] = { n = n, who = pl.DisplayName } end
	end
	if Reverie.shown then Reverie.shown(r.id) end
end

------------------------------------------------------------------ the six
local G = {}

-- John's: cakes come down on the yard, each on a shadow that says where. One in four is a red box.
function G.egbert(r)
	local falling, next_ = {}, 0
	local function drop()
		local at
		for _ = 1, 12 do
			at = V(rng:NextNumber(-15, 15), 0, rng:NextNumber(-16, 1))
			if at.Magnitude < 18 and (at - V(-12, 0, -1)).Magnitude > 3.5 and (at - V(-8, 0, -9)).Magnitude > 2.5 then break end
		end
		local bad = rng:NextNumber() < 0.25
		local m = Instance.new("Model")
		local function p(size, cf, color, shape) return K.part(size, CF(0, 0, 0) * cf, color, "SmoothPlastic", m, { Shape = shape }) end
		if bad then
			p(V(2.6, 3.4, 1.3), CF(0, 1.7, 0), hex("C8102E"))
			p(V(1.5, 1, 1.4), CF(0, 2.3, 0), PAPER)
			p(V(0.3, 1.5, 1.42), CF(0, 0.9, 0), PAPER)
		else
			K.cyl(1.2, 3.4, CF(0, 0.6, 0), hex(({ "F7D9A8", "8A5A3A", "F4B8CC" })[rng:NextInteger(1, 3)]), "SmoothPlastic", m)
			K.cyl(0.35, 3.6, CF(0, 1.35, 0), PAPER, "SmoothPlastic", m)
			K.cyl(0.9, 2.3, CF(0, 1.9, 0), hex("8FD4F4"), "SmoothPlastic", m)
			p(V(0.22, 1, 0.22), CF(0, 2.8, 0), hex("E8443A"))
			K.ball(0.45, CF(0, 3.5, 0), hex("FFD24A"), "Neon", m)
		end
		m.WorldPivot = CF()
		m.Parent = r.m
		local shade = disc(r, 0.06, 1, CF(at + V(0, 0.12, 0)), INK, "SmoothPlastic", { Transparency = 0.45 })
		table.insert(falling, { m = m, at = at, t = r.t, bad = bad, shade = shade, spin = rng:NextNumber(0, 6) })
	end
	return function(who)
		if r.t > next_ then
			next_ = r.t + math.max(0.42, 1 - r.t * 0.013) / math.max(1, r.n * 0.7)
			drop()
		end
		for i = #falling, 1, -1 do
			local q = falling[i]
			local k = (r.t - q.t) / 2.1
			local y = 30 * (1 - k * k)
			q.m:PivotTo(r.c * CF(q.at + V(0, math.max(y, 0.2), 0)) * A(0, q.spin + r.t, 0))
			q.shade.Size = V(0.06, 0.6 + 3.2 * k, 0.6 + 3.2 * k)
			local got
			if y < 6 then
				for pl, at in who do if flat(at, q.at) < 3.6 and y < at.Y + 3 then got = pl break end end
			end
			if got then point(r, got, q.bad and -2 or 1, (r.c * CF(q.at + V(0, 4, 0))).Position) end
			if got or k >= 1 then
				q.m:Destroy()
				q.shade:Destroy()
				table.remove(falling, i)
			end
		end
	end
end

-- The frogs: they hop about and away from you; which colour is wanted changes.
function G.frogs(r)
	local frogs, want, turn_ = {}, 1, 0
	local wrong = {}
	local function dress(f, i)
		f.kind = i
		for _, p in f.skin do p.Color = hex(L.frogs[i][2]) end
	end
	local function spot() local a, d = rng:NextNumber(0, TAU), rng:NextNumber(5, 17) return V(math.cos(a) * d, 0, -math.abs(math.sin(a)) * d + 1) end
	for i = 1, 9 do
		local m = Instance.new("Model")
		local function e(size, off, c) local p = B.ellipsoid(size, c, CF(off), m) p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false return p end
		local body = e(V(2.2, 1.7, 2.5), V(0, 0.9, 0), PAPER)
		local f = { m = m, skin = { body, e(V(0.9, 1.2, 1.7), V(-1.1, 0.6, 0.5), PAPER), e(V(0.9, 1.2, 1.7), V(1.1, 0.6, 0.5), PAPER) }, at = spot(), from = V(), to = V(), t = 0, dur = 0, wait = rng:NextNumber(0.3, 1.2), look = 0 }
		for x = -1, 1, 2 do
			e(V(0.8, 0.8, 0.8), V(x * 0.55, 1.8, -0.6), PAPER)
			e(V(0.36, 0.4, 0.3), V(x * 0.6, 1.85, -0.95), INK)
		end
		m.WorldPivot = CF()
		dress(f, (i - 1) % #L.frogs + 1)
		m.Parent = r.m
		frogs[i] = f
	end
	return function(who)
		if r.t >= turn_ then
			turn_ = r.t + 9
			local last = want
			repeat want = rng:NextInteger(1, #L.frogs) until want ~= last
			local n = 0
			for _, f in frogs do if f.kind == want then n += 1 end end
			if n == 0 then dress(frogs[rng:NextInteger(1, 9)], want) end
			tell(r, L.list.frogs.how:format(L.frogs[want][1]), L.frogs[want][1] .. "!")
		end
		for _, f in frogs do
			local near, far = nil, 9
			for _, at in who do if flat(at, f.at) < far then near, far = at, flat(at, f.at) end end
			f.wait -= r.dt * (near and 1.8 or 1)
			if f.dur <= 0 and f.wait <= 0 then
				local dir = near and (f.at - near) * V(1, 0, 1) or V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1))
				dir = CFrame.Angles(0, rng:NextNumber(-0.9, 0.9), 0) * (dir.Magnitude > 0.1 and dir.Unit or V(0, 0, 1))
				local to = f.at + dir * rng:NextNumber(3.5, 6)
				if to.Magnitude > 18 or to.Z > 2 then to = f.at + (V(0, 0, -7) - f.at).Unit * 5 end
				f.from, f.to, f.t, f.dur, f.look = f.at, to, 0, 0.42, math.atan2(-(to - f.at).X, -(to - f.at).Z)
				f.wait = rng:NextNumber(0.7, 1.6)
			end
			local y = 0
			if f.dur > 0 then
				f.t += r.dt
				local k = math.min(f.t / f.dur, 1)
				f.at, y = f.from:Lerp(f.to, k), math.sin(k * math.pi) * 2.6
				if k >= 1 then f.dur = 0 end
			end
			f.m:PivotTo(r.c * CF(f.at + V(0, y, 0)) * A(0, f.look, 0))
			for pl, at in who do
				if flat(at, f.at) < 2.9 and at.Y < 7 then
					local right = f.kind == want
					if right or r.t > (wrong[pl] or 0) then
						point(r, pl, right and 1 or -1, (r.c * CF(f.at + V(0, 3, 0))).Position)
						if not right then wrong[pl] = r.t + 1.5 end
						if right then
							f.at, f.dur, f.wait = spot(), 0, 0.6
							dress(f, rng:NextInteger(1, #L.frogs))
						end
						break
					end
				end
			end
		end
	end
end

-- Heat and Clockwork: the ground is lava, the gears you stand on go down, and the record is always on another one.
function G.lohac(r)
	local gears = {}
	disc(r, 1.5, 41, CF(0, 0.4, 0), hex("FF7A1A"), "CrackedLava", { CanQuery = false })
	for i = 1, 11 do
		local out = i > 4
		local a = out and (i - 4) / 7 * TAU or i / 4 * TAU + 0.4
		local at = V(math.cos(a) * (out and 15 or 6.5), rng:NextNumber(3, 6.5), math.sin(a) * (out and 15 or 6.5))
		local m = Instance.new("Model")
		K.cyl(1.2, 6.4, CF(0, -0.6, 0), hex(i % 2 == 0 and "B07A3C" or "96705C"), "SmoothPlastic", m, { CanCollide = true })
		K.cyl(1.3, 2, CF(0, -0.55, 0), INK, "SmoothPlastic", m)
		for k = 1, 8 do K.part(V(1.3, 1.1, 1.2), CF(0, -0.6, 0) * A(0, k / 8 * TAU, 0) * CF(0, 0, -3.6), hex(i % 2 == 0 and "B07A3C" or "96705C"), "SmoothPlastic", m, { CanCollide = true }) end
		m.WorldPivot = CF()
		m:PivotTo(r.c * CF(at))
		m.Parent = r.m
		gears[i] = { m = m, at = at, y = at.Y, down = 0, stood = 0 }
	end
	local rec = Instance.new("Model")
	local vinyl = K.cyl(0.25, 3, CF() * A(0, 0, math.pi / 2), INK, "SmoothPlastic", rec)
	K.cyl(0.3, 1.1, CF() * A(0, 0, math.pi / 2), hex("E00707"), "SmoothPlastic", rec)
	K.light(vinyl, hex("FF6A6A"), 12, 1.5)
	rec.WorldPivot = CF()
	rec.Parent = r.m
	local on = 1
	local function move() local was = on repeat on = rng:NextInteger(1, #gears) until on ~= was and flat(gears[on].at, gears[was].at) > 9 and gears[on].down <= 0 end
	local function stand(pl) -- on the nearest gear that is up
		local root = rootOf(pl)
		if not root then return end
		local at, best = r.c:PointToObjectSpace(root.Position), nil
		for i, g in gears do if g.down <= 0 and i ~= on and (not best or flat(g.at, at) < flat(best.at, at)) then best = g end end
		best.stood = 0
		Place(pl.Character, r.c * CF(best.at + V(0, 3.2, 0)))
	end
	r.joined = function(pl) task.defer(stand, pl) end
	local burnt = {}
	return function(who)
		for i, g in gears do
			local stood = false
			for pl, at in who do
				if flat(at, g.at) < 4 and at.Y > g.y + 0.5 and at.Y < g.y + 4.5 then
					stood = true
					if i == on then
						point(r, pl, 1, (r.c * CF(g.at + V(0, 4, 0))).Position)
						move()
					end
				end
			end
			g.stood = stood and g.stood + r.dt or math.max(0, g.stood - r.dt * 2)
			if g.down <= 0 and g.stood > 1.6 then g.down = 3.4 end
			if g.down > 0 then g.down -= r.dt g.stood = 0 end
			local y = g.down > 0 and -2.2 or g.at.Y
			g.y += math.clamp(y - g.y, -r.dt * 7, r.dt * 9)
			local shiver = g.stood > 0.7 and math.sin(r.t * 60) * 0.1 or 0 -- it gives before it goes
			g.m:PivotTo(r.c * CF(g.at.X + shiver, g.y, g.at.Z))
		end
		if gears[on].down > 0 then move() end
		rec:PivotTo(r.c * CF(gears[on].at.X, gears[on].y + 3, gears[on].at.Z) * A(0, r.t * 3, 0))
		for pl, at in who do
			if at.Y < 3.6 and V(at.X, 0, at.Z).Magnitude < 20.5 and r.t > (burnt[pl] or 0.6) then
				local held = false
				for _, g in gears do held = held or flat(at, g.at) < 4 and at.Y > g.y + 0.5 end
				if not held then
					burnt[pl] = r.t + 1
					point(r, pl, -1, (r.c * CF(at)).Position)
					stand(pl)
				end
			end
		end
	end
end

-- Derse: whoever goes through the ring first has it, and the next one is somewhere round the towers.
function G.derse(r)
	local ring = Instance.new("Model")
	for i = 1, 14 do K.part(V(2.3, 0.7, 0.7), A(0, 0, i / 14 * TAU) * CF(0, 5, 0), i % 2 == 0 and hex("B07AFF") or PAPER, "SmoothPlastic", ring, K.NEON) end
	ring.WorldPivot = CF()
	ring.Parent = r.m
	local later = ring:Clone()
	for _, p in later:GetChildren() do p.Transparency = 0.72 end
	later.Parent = r.m
	local function after(at)
		for _ = 1, 40 do
			local a, d = rng:NextNumber(0, TAU), rng:NextNumber(4, 19)
			local to = V(math.cos(a) * d, rng:NextNumber(7, 32), math.sin(a) * d)
			local gap = (to - at).Magnitude
			if gap > 13 and gap < 27 and flat(to, V(4, 0, 8)) > 10 and flat(to, V(-9, 0, 9)) > 7 then return to end
		end
		return V(0, 14, -12)
	end
	local now_ = V(0, 9, -8)
	local next_ = after(now_)
	local function show()
		ring:PivotTo(r.c * CFrame.lookAt(now_, next_))
		later:PivotTo(r.c * CFrame.lookAt(next_, next_ + (next_ - now_)))
	end
	show()
	return function(who)
		for pl, at in who do
			if (at - now_).Magnitude < 5.6 then
				point(r, pl, 1, (r.c * CF(now_)).Position)
				now_ = next_
				next_ = after(now_)
				show()
				break
			end
		end
	end
end

-- Prospit: the cloud shows some of the pieces, one after another. Stand on the same ones.
function G.prospit(r)
	local KIND = { "pawn", "knight", "rook", "king" }
	local TINT = { "4AC925", "2ED0F0", "E8443A", "F0C000" }
	local pads = {}
	for i, kind in KIND do
		local at = V((i - 2.5) * 7.5, 0, -7 + math.abs(i - 2.5) * 2)
		local pad = disc(r, 0.4, 6, CF(at + V(0, 0.2, 0)), hex(TINT[i]), "SmoothPlastic")
		disc(r, 0.3, 6.8, CF(at + V(0, 0.12, 0)), INK, "SmoothPlastic")
		K.piece(kind, 0.62, hex(TINT[i]):Lerp(BLACK, 0.15), r.c * CF(at + V(0, 0.4, 4.4)), r.m)
		pads[i] = { at = at, part = pad, on = {} }
	end
	local cloud = CF(0, 13.5, 3)
	for k = -2, 2 do
		local c = B.ellipsoid(V(8 - math.abs(k), 5.6 - math.abs(k) * 0.9, 3), "F4F6FF", r.c * cloud * CF(k * 3.6, math.abs(k) * -0.6, 1.4), r.m)
		c.Anchored, c.CanCollide, c.CanQuery, c.CastShadow = true, false, false, false
	end
	local seen = {}
	for i, kind in KIND do
		local m = K.piece(kind, 0.7, hex(TINT[i]), r.c * cloud * CF(0, -2, -1.4), r.m)
		seen[i] = K.part(V(6.5, 0.5, 0.3), r.c * cloud * CF(0, -2.6, -1), hex(TINT[i]), "Neon", r.m)
		seen[i].Name = "Shown" .. i
		m.Name = "Shown" .. i
	end
	local function light(which)
		for _, d in r.m:GetDescendants() do
			local owner = d:IsA("BasePart") and (d.Name:match("^Shown(%d)") or d.Parent.Name:match("^Shown(%d)"))
			if owner then d.Transparency = tonumber(owner) == which and 0 or 1 end
		end
	end
	light(0)
	local list, at_, showing, wait_ = {}, 0, 0, 0.8 -- at_: how many have been stood on; showing: which is up, 0 for none
	local function deal(n)
		list, at_, showing, wait_ = {}, 0, 1, r.t + 0.9
		for i = 1, n do repeat list[i] = rng:NextInteger(1, 4) until list[i] ~= list[i - 1] end
		tell(r, "Watch the cloud.", "WATCH")
	end
	r.first = true
	return function(who)
		if r.first then r.first = nil deal(2) end
		if showing > 0 then
			local q = r.t - wait_
			local i, k = q // 0.85 + 1, q % 0.85
			if q >= 0 then
				if i > #list then
					showing = 0
					light(0)
					tell(r, "Now stand on what it showed: " .. #list .. " of them, in order.", "GO!")
				else light(k < 0.62 and list[i] or 0) end
			end
		end
		for i, pad in pads do
			for pl, at in who do
				local on = flat(at, pad.at) < 3.1 and at.Y < 5.5
				if on and not pad.on[pl] and showing == 0 then
					if list[at_ + 1] == i then
						at_ += 1
						point(r, pl, 1, (r.c * CF(pad.at + V(0, 4, 0))).Position)
						if at_ >= #list then deal(math.min(#list + 1, 7)) end
					else
						point(r, pl, -1, (r.c * CF(pad.at + V(0, 4, 0))).Position)
						deal(math.max(2, #list - 1))
					end
				end
				pad.on[pl] = on or nil
			end
			pad.part.CFrame = r.c * CF(pad.at + V(0, next(pad.on) and 0.06 or 0.2, 0)) * A(0, 0, math.pi / 2)
		end
	end
end

-- The Battlefield: stand still on a square a knight could reach and you have moved there.
local SQ = 5
function Reverie.square(sq) -- its middle, in the bubble's space
	local x, z = (sq - 1) % L.N, (sq - 1) // L.N
	return V((x - (L.N - 1) / 2) * SQ, 0, (z - (L.N - 1) / 2) * SQ)
end
function G.battlefield(r)
	local at, still, pawns = {}, {}, {}
	local function free(sq)
		if L.blocked[sq] or Reverie.square(sq).Magnitude > 17 then return false end
		for _, p in pawns do if p.sq == sq then return false end end
		for _, a in at do if a == sq then return false end end
		return true
	end
	local function pawn(i)
		local sq
		repeat sq = rng:NextInteger(1, 36) until free(sq)
		if pawns[i] then pawns[i].m:Destroy() end
		local m = K.piece("pawn", 0.85, hex("2A2636"), r.c * CF(Reverie.square(sq) + V(0, 0.2, 0)), r.m)
		pawns[i] = { sq = sq, m = m }
	end
	for i = 1, 4 do pawn(i) end
	local function show(pl) Net.FX:FireClient(pl, "reveriesquares", { at = at[pl], c = r.c }) end
	local function near(p)
		local best
		for sq = 1, 36 do if not L.blocked[sq] and (not best or flat(Reverie.square(sq), p) < flat(Reverie.square(best), p)) then best = sq end end
		return best
	end
	r.done = function() for pl in r.scores do if pl.Parent then Net.FX:FireClient(pl, "reveriesquares", {}) end end end
	return function(who)
		for pl, p in who do
			if not at[pl] then at[pl] = near(p) show(pl) continue end
			local on
			for _, sq in L.moves(at[pl]) do if flat(Reverie.square(sq), p) < 2.1 and p.Y < 5.5 then on = sq end end
			local s = still[pl]
			if not on then still[pl] = nil
			elseif not s or s.sq ~= on then still[pl] = { sq = on, t = r.t }
			elseif r.t - s.t > 0.28 then
				at[pl], still[pl] = on, nil
				for i, q in pawns do
					if q.sq == on then
						point(r, pl, 1, (r.c * CF(Reverie.square(on) + V(0, 4, 0))).Position)
						pawn(i)
					end
				end
				show(pl)
			end
		end
	end
end

------------------------------------------------------------------ starting one
function Reverie.play(id, c)
	if running[id] then return end
	local r = { id = id, c = c, t = 0, dt = 0, n = 1, dur = L.list[id].dur, scores = {}, quit = {}, m = Instance.new("Model"), how = L.list[id].how }
	r.m.Name = "Reverie"
	r.ends = workspace:GetServerTimeNow() + r.dur + 3
	running[id] = r
	local step = G[id](r)
	r.m.Parent = workspace.World:WaitForChild("Floor_dreams")
	for pl in inside(r) do join(r, pl) end
	if Reverie.shown then Reverie.shown(id) end
	task.spawn(function()
		task.wait(3) -- three, two, one
		local last = os.clock()
		while running[id] == r do
			r.dt = math.min(os.clock() - last, 0.2)
			last = os.clock()
			r.t += r.dt
			local who, n = inside(r), 0
			for pl in r.quit do who[pl] = nil end
			for pl in who do n += 1 join(r, pl) end
			r.n = math.max(n, 1)
			if r.t >= r.dur or n == 0 then break end
			local ok, err = pcall(step, who)
			if not ok then warn("[Reverie] " .. id .. ": " .. tostring(err)) break end
			task.wait(0.05)
		end
		if running[id] == r then finish(r) end
	end)
	return r
end
Reverie.places = {} -- id -> the middle of its bubble's ground
Reverie.top = {} -- id -> { n, who }: the best on this server since it opened

function Reverie.stand(id, c, at, parent) -- what you press to dream it: a ticket on a post, with the best score on it
	local def = L.list[id]
	local m = Instance.new("Model")
	m.Name = "ReverieStand"
	m:SetAttribute("Dream", id)
	local f = c * CF(at)
	K.part(V(0.5, 3.4, 0.5), f * CF(0, 1.7, 0), INK, "SmoothPlastic", m, { CanCollide = true })
	K.part(V(5.6, 3, 0.4), f * CF(0, 4.4, 0), INK, "SmoothPlastic", m)
	local face = K.part(V(5.2, 2.6, 0.5), f * CF(0, 4.4, 0), hex(def.color), "SmoothPlastic", m, { CanQuery = true })
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Parent = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 0, face
	local function line(text, y, h, font, color)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Position, t.Size, t.Text, t.TextScaled, t.FontFace, t.TextColor3, t.Parent = 1, UDim2.fromScale(0.04, y), UDim2.fromScale(0.92, h), text, true, font, color, g
		return t
	end
	line(def.name, 0.06, 0.5, Font.new("rbxasset://fonts/families/Bangers.json"), INK)
	local best = line("", 0.6, 0.3, Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold), INK)
	m.Parent = parent
	local pr = World.prompt(face, "Dream it", def.name .. " · " .. def.dur .. " SECONDS", 11)
	local function paint()
		local top = Reverie.top[id]
		best.Text = running[id] and "SOMEBODY IS DREAMING" or top and "BEST HERE: " .. top.n .. " · " .. top.who:upper() or "NOBODY HAS TRIED YET"
		pr.Enabled = running[id] == nil
	end
	paint()
	pr.Triggered:Connect(function() Reverie.play(id, c) end)
	return paint
end
function Reverie.build(list, parent, spawn) -- list: { { id, c, at } }
	Reverie.spawn = spawn
	local paints = {}
	for _, q in list do Reverie.places[q.id] = q.c paints[q.id] = Reverie.stand(q.id, q.c, q.at, parent) end
	Reverie.shown = function(id) if paints[id] then paints[id]() end end
	Players.PlayerRemoving:Connect(function(pl) for _, r in running do r.scores[pl] = nil end end)
end
function Reverie.left(pl) -- woke up in the middle of it
	pl:SetAttribute("Dreamself", nil)
	pl:SetAttribute("Dreaming", nil)
	for _, r in running do
		if r.scores[pl] then
			r.scores[pl], r.quit[pl] = nil, true
			if pl:GetAttribute("Floor") == "dreams" then pl:SetAttribute("Safe", Reverie.spawn) end
			Net.FX:FireClient(pl, "reverieend", {})
			if r.id == "battlefield" then Net.FX:FireClient(pl, "reveriesquares", {}) end
		end
	end
end
if RunService:IsStudio() then Reverie.running = running end
return Reverie
