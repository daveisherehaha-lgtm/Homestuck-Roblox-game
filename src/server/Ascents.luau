--[[ Rising to God Tier on the server (shared/Ascents says who, where and how). This file
  - counts each character's deed while somebody plays as them, and puts the place they rise on its floor once that is all that's missing (HEARD);
  - runs the trials (TRIALS): one player each, in God Tier, on ground of their own beside everybody else's. Losing costs nothing and starts it again;
  - is the only thing that hands out a God Tier (win).
Everything is judged here from where the player stands and when they act. Clients draw it from the same clock (client/Ascents). ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Paint = require(Shared.Paint)
local As = require(Shared.Ascents)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Combat = require(script.Parent.Combat)
local Research = require(script.Parent.Research)
local Avatar = require(script.Parent.Avatar)

local Ascents = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local GOLD = "FFC94D"
local rng = Random.new()
local function first(id) return Characters.list[id].name:match("^%S+"):upper() end
local function mine(p, id)
	p.Ascent[id] = p.Ascent[id] or {}
	return p.Ascent[id]
end

------------------------------------------------------------------ HEARD: what happens in a session
Research.listen("count", function(pl, stat, n)
	local id = pl.Character and pl.Character:GetAttribute("CharId")
	local a, p = As.list[id or ""], Data.get(pl)
	if not a or a.deed.stat ~= stat or not p.Owned[id .. "_O"] or As.done(p, id, "deed") then return end
	local m = mine(p, id)
	local was = m.deed or 0
	m.deed = math.min(a.deed.n, a.deed.best and math.max(was, n) or was + (n or 1))
	if m.deed >= a.deed.n then
		Data.toast(pl, first(id) .. "'S ASCENT · " .. a.deed.text:upper(), GOLD)
		local to = As.next(p, id)
		if to then Data.toast(pl, "NEXT: " .. As.say(p, id, to):upper(), GOLD) end
		task.spawn(Data.save, pl)
	end
	if m.deed ~= was then Data.pushSoon(pl) end
end)

local function aspectOf(id) return Characters.list[id].classpect:match(" of (%a+)$") end
local function bed(id, cf, parent, solid) -- a slab on a round step, their colour burning round it
	local col = hex(Characters.list[id].color)
	local on = { CanCollide = solid ~= false }
	K.cyl(0.8, 15, cf * CF(0, 0.4, 0), hex("6E665A"), "Slate", parent, on)
	K.cyl(0.2, 12.4, cf * CF(0, 0.86, 0), col, "Neon", parent, { CastShadow = false })
	K.cyl(0.24, 11.4, cf * CF(0, 0.88, 0), hex("8A8070"), "Slate", parent)
	local slab = K.part(V(5, 1.8, 9), cf * CF(0, 1.7, 0), hex("A89F8C"), "Slate", parent, on)
	K.part(V(4.2, 0.3, 8.2), cf * CF(0, 2.7, 0), col:Lerp(Color3.new(0, 0, 0), 0.25), "Fabric", parent)
	K.part(V(3.4, 0.7, 1.6), cf * CF(0, 3, 3), hex("E8E2D4"), "Fabric", parent)
	for s = -1, 1, 2 do for z = -1, 1, 2 do K.cyl(4.6, 0.9, cf * CF(s * 5, 3, z * 5), hex("8A8070"), "Slate", parent, on) K.ball(1.2, cf * CF(s * 5, 5.8, z * 5), col, "Neon", parent, { CastShadow = false }) end end
	return slab
end
Research.listen("furnish", function(run, here, taken)
	if run.obj == "boss" or run.obj == "rest" then return end
	for id, a in As.list do
		if a.floor ~= run.fid then continue end
		local wanted = false
		for pl in run.players do
			local p = pl.Parent and Data.get(pl)
			if p and As.wanting(p, id) then wanted = true end
		end
		local at = wanted and (Research.put.clearing(run, taken, 14) or Research.put.clearing(run, taken))
		if not at then continue end
		local model = Instance.new("Model")
		model.Name = "Bed_" .. id
		Research.put.stand(at, Characters.list[id].color, model)
		local slab = bed(id, CFrame.lookAt(at, V(run.origin.X, at.Y, run.origin.Z)), model)
		Research.put.prompt(slab, "Look closer", (a.floor == "derse" or a.floor == "prospit") and "A STONE SLAB, FROM THE CRYPT" or "A STONE BED, WITH NOBODY IN IT", 11, function(pl)
			local p = Data.get(pl)
			if not p then return end
			if not As.wanting(p, id) then return Data.toast(pl, "NOT YOURS TO LIE ON", "FFFFFF") end
			mine(p, id).bed = true
			Data.toast(pl, "THIS IS WHERE " .. first(id) .. " RISES", GOLD)
			Data.toast(pl, "LIE DOWN ON THE QUEST BED IN THE LOBBY, AS " .. first(id), GOLD)
			if p.Track == id and Research.shared.percent(p, id) >= 100 then p.Track = nil end
			Data.push(pl)
			task.spawn(Data.save, pl)
		end)
		model.Parent = run.floor.model
	end
end)
Research.listen("route", function(p) -- playing as somebody who only has to find the place: that is where the session goes, unless they follow something else
	local id = p.Track and As.list[p.Track] and p.Track or not p.Track and p.Selected
	if As.list[id or ""] and As.wanting(p, id) then return table.clone(Content.routes[id].floors) end
end)

------------------------------------------------------------------ SCENES: the ground for a trial. The same clear round every time, with where they are drawn round it.
local LOOK = { -- the ground, the sky in three bands from the bottom, and what stands about
	john = { "2A3A5E", "1A2A50", "2E4E86", "6A9AD0", "pipes" }, rose = { "3A3450", "2A1E48", "6A4A8E", "F0A8C8", "lights" }, dave = { "4A1E18", "8E2A12", "D8541E", "2A0C10", "gears" },
	jade = { "3E8A4E", "0E1A2E", "10263E", "05080F", "stars" }, jane = { "2E6A34", "4A9CC8", "78BCDC", "A8D4E8", "hills" }, roxy = { "2A2440", "140E26", "221640", "0A0614", "spires" },
	dirk = { "7A3A20", "E8803A", "F0B050", "C84A28", "spires" }, jake = { "6E5A30", "B07A2C", "CC9A40", "DCB860", "hills" }, aradia = { "3A1028", "2A0A2E", "5E1248", "14061A", "spires" },
	vriska = { "1E3A66", "0A1E40", "123A6E", "060F22", "stars" },
}
local GROW = {}
function GROW.pipes(o, m) -- LOWAS: the pipes come up everywhere
	for i = 0, 11 do
		local at = o + As.round(56 + i % 3 * 9, i / 12 * math.pi * 2, -14)
		local h = 26 + i * 7 % 5 * 6
		K.cyl(h, 5, CF(at + V(0, h / 2, 0)), hex("7A8CA8"), nil, m) K.cyl(2, 6.6, CF(at + V(0, h, 0)), hex("94A6C2"), nil, m)
	end
end
function GROW.lights(o, m) for i = 0, 15 do K.cyl(60, 0.5, CF(o + As.round(60 + i % 4 * 5, i / 16 * math.pi * 2, 24)), hex(({ "FFD0E8", "FFF0B0", "C8E0FF" })[i % 3 + 1]), "Neon", m, { CastShadow = false, Transparency = 0.35 }) end end
function GROW.gears(o, m) for i = 0, 8 do K.gear(CF(o + As.round(62, i / 9 * math.pi * 2, 4 + i * 5 % 4 * 9)) * A(0, -i / 9 * math.pi * 2 + math.pi / 2, 0), 20 + i % 3 * 8, hex(i % 2 == 0 and "B07A3C" or "6E4A30"), K.INK, m, 2) end end
function GROW.stars(o, m) for i = 1, 70 do K.ball(0.4 + i % 4 * 0.25, CF(o + As.round(72 + i % 5 * 3, i * 2.4, i * 37 % 74 - 6)), hex(i % 5 == 0 and "FFE9A8" or "FFFFFF"), "Neon", m, { CastShadow = false }) end end
function GROW.hills(o, m) for i = 0, 9 do K.ball(34 + i % 3 * 10, CF(o + As.round(70, i / 10 * math.pi * 2, -14)), hex(i % 2 == 0 and "5AAE52" or "7CC46A"), nil, m) end end
function GROW.spires(o, m)
	for i = 0, 10 do
		local h = 34 + i * 7 % 5 * 9
		K.part(V(9, h, 9), CF(o + As.round(62 + i % 3 * 5, i / 11 * math.pi * 2, h / 2 - 12)) * A(0, i, 0), hex("1A1024"), nil, m)
		K.part(V(4.4, h * 0.5, 4.4), CF(o + As.round(62 + i % 3 * 5, i / 11 * math.pi * 2, h * 1.25 - 12)) * A(0, i + 0.7, 0), hex("241636"), nil, m)
	end
end
local SET = {} -- what a trial needs that never moves
function SET.rose(o, m) for i = 1, 6 do K.cyl(0.3, As.rose.r * 2, CF(o + As.rose.pad(i) + V(0, 0.1, 0)), hex("4A4266"), nil, m, { Name = "Pad" .. i }) end end
function SET.dave(o, m) for i = 1, 4 do K.gear(CF(o + As.dave.gear(i) + V(0, 0.2, 0)) * A(math.pi / 2, 0, 0), As.dave.r * 2, hex("C89048"), K.INK, m, 0.5) end end
function SET.jade(o, m)
	for i = 1, As.jade.n do K.cyl(1.2, As.jade.home * 2, CF(o + As.jade.place(i) + V(0, 0.6, 0)), hex("E8E4D8"), "Marble", m, { CanCollide = true }) end
end
function SET.jane(o, m) for i = 1, 5 do K.cyl(0.5, 7, CF(o + As.jane.bed(i) + V(0, 0.2, 0)), hex("5A3A26"), nil, m) end end
function SET.roxy(o, m) K.cyl(0.3, 9, CF(o + As.roxy.home + V(0, 0.12, 0)), hex("FF6FF2"), "Neon", m, { CastShadow = false }) K.cyl(0.32, 8.2, CF(o + As.roxy.home + V(0, 0.13, 0)), hex("2A2440"), nil, m) end
function SET.jake(o, m) K.cyl(0.3, As.jake.r * 2 + 0.8, CF(o + V(0, 0.1, 0)), hex("D8A820"), "Neon", m, { CastShadow = false }) K.cyl(0.34, As.jake.r * 2, CF(o + V(0, 0.1, 0)), hex("8A7444"), nil, m) end
function SET.aradia(o, m) K.cyl(0.3, 6, CF(o + V(0, 0.1, 0)), hex("C01A2A"), "Neon", m, { CastShadow = false }) end
function SET.vriska(o, m) for i = 1, 8 do K.cyl(0.8, 5, CF(o + As.vriska.spot(i) + V(0, 0.4, 0)), hex("0A1428"), nil, m, { CanCollide = true }) K.cyl(0.2, 5.3, CF(o + As.vriska.spot(i) + V(0, 0.6, 0)), hex("2A9AE0"), "Neon", m, { CastShadow = false }) end end

local function scene(id, o)
	local m = Instance.new("Model")
	m.Name = "Ascent_" .. id
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local L = LOOK[id]
	K.cyl(4, As.R * 2 + 6, CF(o + V(0, -2, 0)), hex(L[1]), nil, m, { CanCollide = true })
	K.cyl(4.1, As.R * 2 + 10, CF(o + V(0, -2.2, 0)), hex(L[1]):Lerp(Color3.new(), 0.5), nil, m, { CanCollide = true })
	for k, b in { { -30, 8 }, { 8, 40 }, { 40, 100 } } do
		for i = 0, 19 do K.part(V(33, b[2] - b[1], 1), CF(o) * A(0, i / 20 * math.pi * 2, 0) * CF(0, (b[1] + b[2]) / 2, -96), hex(L[k + 1]), "Neon", m, { CastShadow = false, Name = "Sky" }) end
	end
	K.cyl(1, 200, CF(o + V(0, 100, 0)), hex(L[4]), "Neon", m, { CastShadow = false, Name = "Sky" })
	GROW[L[5]](o, m)
	if SET[id] then SET[id](o, m) end
	local clear = { Transparency = 1, CanCollide = true, CastShadow = false }
	for i = 0, 23 do K.part(V(12, 56, 1), CF(o) * A(0, i / 24 * math.pi * 2, 0) * CF(0, 24, -(As.R + 3)), Color3.new(), nil, m, clear) end -- nobody flies out of it
	K.cyl(1, As.R * 2 + 10, CF(o + V(0, 48, 0)), Color3.new(), nil, m, clear)
	for i = 0, 4 do K.light(K.part(V(0.4, 0.4, 0.4), CF(o + (i == 0 and V(0, 26, 0) or As.round(26, i * 1.57, 24))), Color3.new(), nil, m, { Transparency = 1 }), hex("FFFFFF"), 50, 0.35) end
	for _, q in m:GetDescendants() do -- so that the colours come out as they are written
		if q:IsA("BasePart") then if q.Name == "Sky" then q.Color = Paint.glowing(q.Color) elseif q.Material ~= Enum.Material.Neon then q.Color = Paint.lit(q.Color) end end
	end
	local out = K.cyl(0.12, 4, CF(o + V(0, 0.2, As.R - 3)), hex("A6FF45"), "Neon", m, { CanQuery = true, CastShadow = false })
	out.Name = "Out"
	return m, out
end

------------------------------------------------------------------ a go at a trial
local slots, inside = {}, {} -- slot -> true; player -> go
local clock = function() return workspace:GetServerTimeNow() end
local Go = {}
Go.__index = Go
function Go:tell(k, d) -- to the one person in it
	d = d or {}
	d.k, d.id = k, self.id
	Net.FX:FireClient(self.pl, "ascent", d)
end
function Go:t() return clock() - self.t0 end
function Go:on() return not self.gone and self.lives > 0 end
function Go:step() RunService.Heartbeat:Wait() return self:on() end
function Go:until_(t) while self:t() < t do if not self:step() then return false end end return true end
function Go:at() local r = Combat.rootOf(self.pl) return r and r.Position - self.o or V(0, 999, 0) end
function Go:near(p, r, flat) local d = self:at() - p return (flat and d * V(1, 0, 1) or d).Magnitude <= r end
function Go:miss(text) self.lives -= 1 self:tell("miss", { lives = self.lives, text = text }) return self.lives > 0 end
function Go:got(n, of) self.n = n self:tell("got", { n = n, of = of }) end
function Go:press(from) -- the first blow struck since `from`, and when the player meant it to land: half the trip here is taken off
	while self.acts[1] do
		local t = table.remove(self.acts, 1)
		if t >= (from or -math.huge) then return t end
	end
end

local TRIALS = {}
function TRIALS.john(g)
	local J = As.john
	local n = 0
	for i = 1, J.n do
		local t0 = g:t()
		g:tell("ring", { i = i, t = t0 })
		local through = false
		while g:t() - t0 < J.live do
			if g:near(J.ring(i, g:t()), J.r) then through = true break end
			if not g:step() then return false end
		end
		if through then n += 1 g:got(n, J.n) elseif not g:miss("THE STORM CLOSED IT") then return false end
	end
	return true
end
function TRIALS.rose(g)
	local R = As.rose
	for k, len in R.rounds do
		local again = true
		while again do
			again = false
			local path, last = {}, 0
			for i = 1, len do
				local pick = rng:NextInteger(1, R.pads - 1)
				if pick >= last and last > 0 then pick += 1 end
				path[i], last = pick, pick
			end
			local t0 = g:t() + 0.8
			g:tell("path", { path = path, t = t0 })
			local walk = t0 + len * R.show + 0.4
			g:tell("walk", { t = walk, n = len })
			for i = 1, len do
				if not g:until_(walk + i * R.step) then return false end
				local ok = g:near(R.pad(path[i]), R.r, true)
				g:tell("strike", { pad = path[i], ok = ok })
				if not ok then
					if not g:miss("NOT THAT ONE") then return false end
					again = true
					if not g:until_(g:t() + 1.2) then return false end
					break
				end
			end
		end
		g:got(k, #R.rounds)
	end
	return true
end
function TRIALS.dave(g)
	local D = As.dave
	local held, past = {}, {} -- gear -> true; what was done in the loops that count
	while true do
		local t0, rec, hit, last = g:t(), {}, false, -1
		g:tell("loop", { t = t0, past = past, held = held })
		local safe = t0 + 0.6
		while g:t() - t0 < D.loop do
			local t, at = g:t() - t0, g:at()
			if t - last >= 0.1 then last = t table.insert(rec, at) end
			local a = D.hand(t)
			local along, off = at.X * math.cos(a) + at.Z * math.sin(a), math.abs(-at.X * math.sin(a) + at.Z * math.cos(a))
			if g:t() > safe and along > 1 and along < D.reach and off < D.wide and at.Y < D.tall then hit = true break end
			if not g:step() then return false end
		end
		if hit then if not g:miss("THE HAND GOT YOU") then return false end continue end
		local on = nil
		for i = 1, 4 do if not held[i] and g:near(D.gear(i), D.r + 0.5, true) then on = i end end
		if on then
			held[on] = true
			table.insert(past, rec)
			g:got(#past, 4)
			if #past == 4 then return true end
		elseif not g:miss("NOBODY WAS ON A NEW GEAR") then return false end
	end
end
function TRIALS.jade(g)
	local J = As.jade
	local home, carry, n, nextM, blows = {}, nil, 0, 2, {}
	while true do
		local t, at = g:t(), g:at()
		if t > J.secs then g:tell("late") return false end
		if not carry then
			for i = 1, J.n do if not home[i] and g:near(J.world(i, t), J.r) then carry = i g:tell("take", { i = i }) break end end
		elseif g:near(J.place(carry), J.home, true) and at.Y < 9 then
			home[carry] = true n += 1
			g:tell("home", { i = carry })
			carry = nil
			g:got(n, J.n)
			if n == J.n then return true end
		end
		if t >= nextM then
			nextM = t + J.every
			local v = g.pl.Character and g.pl.Character.PrimaryPart and g.pl.Character.PrimaryPart.AssemblyLinearVelocity or V()
			local to = (at + v * rng:NextNumber(0, 0.7)) * V(1, 0, 1) + V(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4))
			table.insert(blows, { t = t + J.warn, at = to })
			g:tell("meteor", { t = t + J.warn, at = to })
		end
		for i = #blows, 1, -1 do
			if t < blows[i].t then continue end
			local b = table.remove(blows, i)
			if g:near(b.at, J.blast + 1, true) and at.Y < 14 then
				if carry then g:tell("drop", { i = carry }) carry = nil end
				if not g:miss("METEOR") then return false end
			end
		end
		if not g:step() then return false end
	end
end
function TRIALS.jane(g)
	local J = As.jane
	local hp, last, sent = {}, g:t(), 0
	for i = 1, J.n do hp[i] = 70 end
	while g:t() < J.secs do
		local t = g:t()
		local dt = t - last
		last = t
		for i = 1, J.n do
			if hp[i] <= 0 then continue end
			local by = g:near(J.bed(i), J.r, true)
			hp[i] = math.min(100, hp[i] + (by and J.mend or -J.fade(i, t)) * dt)
			if hp[i] <= 0 then g:tell("hp", { hp = hp }) if not g:miss("ONE OF THEM IS GONE") then return false end end
		end
		if t - sent > 0.2 then sent = t g:tell("hp", { hp = hp }) end
		if not g:step() then return false end
	end
	g:got(5, 5)
	return true
end
function TRIALS.roxy(g)
	local R = As.roxy
	local back, carry, n, safe = {}, nil, 0, 2
	while true do
		local t = g:t()
		if t > R.secs then g:tell("late") return false end
		if not carry then
			for i = 1, R.n do if not back[i] and g:near(R.thing(i), R.r) then carry = i g:tell("take", { i = i }) break end end
		elseif g:near(R.home, 5, true) then
			back[carry] = true n += 1
			g:tell("home", { i = carry })
			carry = nil
			g:got(n, R.n)
			if n == R.n then return true end
		end
		for i = 1, 3 do
			if t > safe and g:near(R.beam(i, t), R.light, true) then
				safe = t + 2
				if carry then g:tell("drop", { i = carry }) carry = nil end
				if not g:miss("THEY SAW YOU") then return false end
			end
		end
		if not g:step() then return false end
	end
end
function TRIALS.dirk(g)
	local D = As.dirk
	local r = 1
	while r <= D.rounds do
		local real = rng:NextInteger(1, D.n) -- which splinter; slot[i] is where splinter i stands
		local slot, swaps = {}, {}
		for i = 1, D.n do slot[i] = i end
		local many, each = D.swaps(r)
		for _ = 1, many do
			local a = rng:NextNumber() < 0.55 and real or rng:NextInteger(1, D.n)
			local b = rng:NextInteger(1, D.n - 1)
			if b >= a then b += 1 end
			slot[a], slot[b] = slot[b], slot[a]
			table.insert(swaps, { a, b })
		end
		local t0 = g:t() + 0.5
		g:tell("shuffle", { t = t0, real = real, swaps = swaps, each = each })
		local go = t0 + D.show + many * each
		if not g:until_(go) then return false end
		local cut
		while g:t() < go + D.pick and not cut do
			if g:press(go) then
				local best = D.r
				for i = 1, D.n do
					local d = ((g:at() - D.spot(slot[i])) * V(1, 0, 1)).Magnitude
					if d < best then cut, best = i, d end
				end
			end
			if not g:step() then return false end
		end
		g:tell("cut", { i = cut, real = real })
		if cut == real then g:got(r, D.rounds) r += 1 elseif not g:miss(cut and "THAT WAS SOMEBODY ELSE" or "TOO SLOW") then return false end
		if not g:until_(g:t() + 1.6) then return false end
	end
	return true
end
function TRIALS.jake(g)
	local J = As.jake
	local t, same, was = 2, 0, nil
	for i = 1, J.n do
		local real = rng:NextNumber() < 0.5
		if real == was then same += 1 if same >= 3 then real = not real same = 1 end else same = 1 end
		was = real
		t += J.gap(i)
		g:tell("charge", { t = t, real = real, a = rng:NextNumber(0, math.pi * 2), i = i })
		if not g:until_(t) then return false end
		local st = Combat.state(g.pl)
		local ok = g:near(V(), J.r + 1, true) and g:at().Y < 9
		local text = not ok and "YOU LEFT THE RING" or nil
		if ok and real and not st.blocking then ok, text = false, "THAT ONE WAS REAL" elseif ok and not real and st.blocking then ok, text = false, "YOU FLINCHED" end
		g:tell("met", { i = i, ok = ok, real = real })
		if ok then g:got((g.n or 0) + 1, J.n) elseif not g:miss(text) then return false end
	end
	return true
end
function TRIALS.aradia(g)
	local R = As.aradia
	local n = 0
	for i = 1, R.n do
		local beat = R.beat(i)
		local ok = false
		while g:t() < beat + R.win + 0.12 do -- a little longer than the beat, for a press still on its way
			local t = g:press()
			if t and math.abs(t - beat) <= R.win and g:near(V(), R.r, true) then ok = true break
			elseif t and t < beat - R.win and t > (i == 1 and beat - 0.6 or R.beat(i - 1) + R.win) then break end -- hammering away isn't keeping time
			if not g:step() then return false end
		end
		g:tell("beat", { i = i, ok = ok })
		if ok then n += 1 g:got(n, R.n) elseif not g:miss("HE MOVED") then return false end
	end
	return true
end
function TRIALS.vriska(g)
	local D = As.vriska
	local stopped, n, wait_ = {}, 0, 0
	while g:t() < D.secs do
		local t = g:press(wait_)
		if t then
			local die, best = nil, D.r
			for i = 1, D.n do
				local d = ((g:at() - D.spot(i)) * V(1, 0, 1)).Magnitude
				if not stopped[i] and d < best then die, best = i, d end
			end
			if die then
				local face = D.face(die, t)
				wait_ = t + 0.45
				g:tell("die", { i = die, face = face })
				if face == 8 then
					stopped[die] = true n += 1
					g:got(n, D.n)
					if n == D.n then return true end
				elseif not g:miss(face .. ". NOT AN 8") then return false end
			end
		end
		if not g:step() then return false end
	end
	g:tell("late")
	return false
end

Combat.onAct = function(pl, kind) -- every blow anybody means to strike
	local g = inside[pl]
	if g and g.t0 and (kind == "light" or kind == "heavy") and #g.acts < 4 then table.insert(g.acts, g:t() - math.clamp(pl:GetNetworkPing() / 2, 0, 0.15)) end
end

------------------------------------------------------------------ in, out, and up
local function out(pl, stay) -- back to the lobby
	local g = inside[pl]
	if not g then return end
	g.gone = true
	inside[pl], slots[g.slot] = nil, nil
	if g.died then g.died:Disconnect() end
	Avatar.trial[pl] = nil
	task.delay(1, function() g.arena:Destroy() end)
	if not pl.Parent then return end
	pl:SetAttribute("Zone", nil)
	pl:SetAttribute("Safe", nil)
	g:tell("out")
	if not stay and pl.Character then Place(pl.Character, CFrame.lookAt(V(40, 5, 22), V(40, 5, 36))) end -- by the Quest Bed
	if Combat.rootOf(pl) then -- however they left: what they were trying on comes off, unless they have earned it
		if not g.won then pl.Character:SetAttribute("Form", "O") Avatar.apply(pl) end
		Data.refreshBody(pl, true)
	end
	Combat.reset(pl)
	Data.push(pl)
end
Ascents.leave = function(pl, stay) if inside[pl] then out(pl, stay) return true end return false end
local function win(pl, g)
	local id = g.id
	local p = Data.get(pl)
	g.won = true
	p.Owned[id .. "_GT"] = true
	mine(p, id).tries = g.tries
	Data.checkUnlocks(pl)
	task.spawn(Data.save, pl)
	g:tell("over", { won = true })
	task.wait(3)
	if not pl.Parent then return end
	out(pl)
	if pl.Character then Ascents.become(pl, id) end
	task.delay(Characters.TRANSFORM.GT.total + 0.3, function() if pl.Parent then Net.FX:FireClient(pl, "ascended", { id = id }) end end)
end
local function play(g) -- goes until they win or leave
	local pl = g.pl
	while not g.gone do
		g.t0 = nil
		g.tries += 1
		g.lives, g.n, g.acts = As.list[g.id].trial[3], 0, {}
		local at = clock() + As.REST
		g:tell("ready", { t0 = at, lives = g.lives, tries = g.tries })
		while clock() < at do task.wait() if g.gone then return end end
		if not Combat.rootOf(pl) then task.wait(1) continue end
		g.t0 = at
		local ok, res = pcall(TRIALS[g.id], g)
		if not ok then warn("[Ascents] " .. g.id .. ": " .. tostring(res)) end
		if g.gone then return end
		g.t0 = nil
		if ok and res then return win(pl, g) end
		g:tell("over", { won = false })
		task.wait(3)
	end
end
function Ascents.start(pl) -- the Quest Bed, or the button in the file
	local p = Data.get(pl)
	local id = p and p.Selected
	if not As.list[id or ""] then return false, Characters.list[id].name .. " never reached God Tier in canon." end
	if inside[pl] or not pl.Character or not Combat.rootOf(pl) then return false, "Not from here." end
	if pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe") or pl:GetAttribute("Transforming") then return false, "Go back to the lobby first." end
	if As.risen(p, id) then return false, "Already risen." end
	if not As.ready(p, id) then return false, As.say(p, id, As.next(p, id)) .. " first." end
	local slot = 1
	while slots[slot] do slot += 1 end
	local o = As.at(slot)
	local arena, exit = scene(id, o)
	local g = setmetatable({ pl = pl, id = id, slot = slot, o = o, arena = arena, lives = 0, tries = 0, acts = {} }, Go)
	slots[slot], inside[pl] = true, g
	arena.Parent = workspace:WaitForChild("World")
	World.prompt(exit, "Wake up", "BACK TO THE LOBBY", 6).Triggered:Connect(function(who) if who == pl then out(pl) end end)
	pl:SetAttribute("Safe", o + As.SPAWN)
	pl:SetAttribute("Zone", "ascent_" .. id .. "_" .. pl.UserId)
	Avatar.trial[pl] = id
	Combat.reset(pl)
	Avatar.apply(pl)
	Place(pl.Character, CFrame.lookAt(o + As.SPAWN, o + V(0, 4, 0)))
	g.died = pl.Character:FindFirstChildOfClass("Humanoid").Died:Connect(function() out(pl, true) end) -- they come back in the lobby
	g:tell("in", { o = o })
	task.spawn(play, g)
	return true
end
Players.PlayerRemoving:Connect(function(pl) out(pl, true) end)

do
	function Ascents.dev(pl, a) -- { id, step or "all" or "forget" }: Studio's dev command (Main), and a test on a shielded profile (server/Owner)
		local p = Data.get(pl)
		if type(a) ~= "table" or not As.list[a.id] then return end
		if a.piece == "forget" then p.Ascent[a.id] = nil p.Owned[a.id .. "_GT"] = nil if p.Selected == a.id then p.Form = "O" end end
		if a.piece == "deed" or a.piece == "all" then mine(p, a.id).deed = As.list[a.id].deed.n end
		if a.piece == "bed" or a.piece == "all" then mine(p, a.id).bed = true end
		if a.piece == "rung" or a.piece == "all" then p.XP = math.max(p.XP, Content.rungXP(Characters.list[a.id].gtRung)) end
		if a.piece == "file" or a.piece == "all" then for _, q in { "place", "item", "echo", "page", "talk", "trial" } do Research.dev(pl, { id = a.id, piece = q }) end end
		if a.piece == "all" then p.Owned[a.id .. "_O"] = true end
		Data.push(pl)
	end
	function Ascents.peek(pl) return inside[pl] end -- for the test hook
end
return Ascents
