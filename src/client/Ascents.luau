--[[ The God Tier trials as the player in one sees them (server/Ascents runs and judges them; shared/Ascents says where everything is at any
moment, and both sides ask it). Everything here is local: the moving parts, the slip that says what to do and how it is going, and the ending. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Paint = require(Shared.Paint)
local As = require(Shared.Ascents)
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local Strife = require(script.Parent.Strife)
local U = require(script.Parent.Underlings)
local Creatures = require(script.Parent.Creatures)
local Sculpt = require(script.Parent.Sculpt)

local me = Players.LocalPlayer
local V, CF, A, hex, P, new, text, tween = Vector3.new, CFrame.new, CFrame.Angles, S.hex, S.P, S.new, S.text, S.tween
local O, U2, CENTER = UDim2.fromOffset, UDim2.new, Enum.TextXAlignment.Center
local FLAT = { CastShadow = false }
local go -- { id, o, t0, folder, col, frame = what to do each frame, ... } while in one

------------------------------------------------------------------ the slip
local gui = new("ScreenGui", { Name = "Ascent", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 6, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
local slip = new("Frame", { Name = "Slip", Size = O(560, 84), AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, 10), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = gui }, { S.border(P.gold, 4) })
local scale = new("UIScale", { Parent = slip })
local head = text({ Text = "", Size = U2(1, -200, 0, 32), Position = O(14, 6), FontFace = S.COMIC, TextSize = 28, TextColor3 = P.gold, Parent = slip })
local how = text({ Text = "", Size = U2(1, -28, 0, 36), Position = O(14, 40), FontFace = S.CLEAN, TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = P.paper, Parent = slip })
local tally = text({ Text = "", Size = O(170, 32), Position = U2(1, -184, 0, 6), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.COMIC, TextSize = 28, TextColor3 = P.paper, Parent = slip })
local pips = new("Frame", { Size = O(200, 12), Position = U2(0, 14, 1, 8), BackgroundTransparency = 1, Parent = slip }, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5) }) })
local big = text({ Text = "", Size = UDim2.fromScale(1, 0.14), Position = UDim2.fromScale(0, 0.26), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 64, TextColor3 = P.paper, Parent = gui })
local bigInk = new("UIStroke", { Color = P.void, Thickness = 5, Parent = big })
local function snug() slip.Size = O(560, Kit.short() and how.TextBounds.Y < 24 and 66 or 84) end -- a phone has no room for an empty second line
how:GetPropertyChangedSignal("TextBounds"):Connect(snug)
Kit.sized(function() -- on a phone: small, and under the health card, so that the first ring or light can be seen beneath it
	local small = Kit.short()
	scale.Scale = small and 0.68 or math.clamp((workspace.CurrentCamera.ViewportSize.X - 40) / 760, 0.5, 1)
	slip.Position = U2(0.5, 0, 0, small and 20 or 10)
	big.Position, big.TextSize = UDim2.fromScale(0, small and 0.32 or 0.26), small and 40 or 64
	snug()
end)
local function lives(n, of)
	for _, c in pips:GetChildren() do if c:IsA("Frame") then c:Destroy() end end
	for i = 1, of do new("Frame", { Size = O(18, 12), BackgroundColor3 = i <= n and P.green or P.void, BorderSizePixel = 0, Parent = pips }, { S.border(P.void, 2) }) end
end
local token = 0
local function shout(s, color, secs)
	token += 1
	local mine = token
	big.Text, big.TextColor3 = s, color or P.paper
	big.TextTransparency, bigInk.Transparency = 0, 0
	task.delay(secs or 1, function()
		if mine ~= token then return end
		tween(big, 0.25, { TextTransparency = 1 }) tween(bigInk, 0.25, { Transparency = 1 })
	end)
end

------------------------------------------------------------------ drawing
local function part(size, cf, color, mat, props) local p = K.part(size, cf, type(color) == "string" and hex(color) or color, mat, go.folder, props or FLAT) return p end
local function cyl(h, d, cf, color, mat, props) return K.cyl(h, d, cf, type(color) == "string" and hex(color) or color, mat, go.folder, props or FLAT) end
local function ball(d, cf, color, mat, props) return K.ball(d, cf, type(color) == "string" and hex(color) or color, mat, go.folder, props or FLAT) end
local UP = A(0, 0, math.pi / 2)
local function pop(at, color, r) -- something happened here
	local p = cyl(0.3, 2, CF(at), color, "Neon", { CastShadow = false, Transparency = 0.2 })
	tween(p, 0.45, { Size = V(0.3, r * 2, r * 2), Transparency = 1 })
	Debris:AddItem(p, 0.5)
end
local function mark(at, s, size, color) -- lettering that stands over something
	local a = part(V(0.2, 0.2, 0.2), CF(at), "FFFFFF", nil, { Transparency = 1, CastShadow = false })
	local b = new("BillboardGui", { Size = O(160, 60), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = 140, Parent = a })
	local t = text({ Text = s, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = size, TextColor3 = color, Parent = b })
	new("UIStroke", { Color = P.void, Thickness = 4, Parent = t })
	return a, t
end
local function torus(n, r, thick, color) -- a ring of bars, moved as one
	local list = {}
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		list[i + 1] = { p = part(V(2 * r * math.sin(math.pi / n) + thick * 0.5, thick, thick), CF(), color, "Neon"), at = CF(math.cos(a) * r, math.sin(a) * r, 0) * A(0, 0, a + math.pi / 2), a = a }
	end
	return list
end
local function self_(color) -- a flat copy of the player's own body: a past self, or one of too many
	local char = me.Character
	if not char then return end
	local was = char.Archivable
	char.Archivable = true
	local m = char:Clone()
	char.Archivable = was
	for _, d in m:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("LinearVelocity") or d:IsA("VectorForce") then d:Destroy()
		elseif d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch, d.Massless, d.Anchored = false, false, false, true, d.Name == "HumanoidRootPart" end
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.EvaluateStateMachine, hum.DisplayDistanceType, hum.HealthDisplayType = false, Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	new("Highlight", { FillColor = color, FillTransparency = 0.55, OutlineColor = P.void, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = m })
	m.Name = "Self"
	m.Parent = go.folder
	return m
end

------------------------------------------------------------------ each trial: DRAW[id](g) once, and what the server says about it in g.on[k]
local DRAW = {}
function DRAW.john(g)
	local J, rings = As.john, {}
	g.on.ring = function(d) rings[d.i] = { t = d.t, bars = torus(16, J.r, 0.7, d.i % 2 == 0 and "BFE8FF" or "4FC3FF") } Strife.sound("whoosh", 0.25, 1.1) end
	g.on.got = function(d) for i, r in rings do for _, b in r.bars do b.p:Destroy() end rings[i] = nil pop(g.o + J.ring(i, g.t()), "BFE8FF", 9) end end
	g.on.miss = g.on.got
	g.frame = function(t)
		for i, r in rings do
			local at, k = g.o + J.ring(i, t), math.clamp((t - r.t) / J.live, 0, 1)
			local face = CFrame.lookAt(at, V(workspace.CurrentCamera.CFrame.X, at.Y, workspace.CurrentCamera.CFrame.Z)) * A(0, 0, t * 0.8)
			for _, b in r.bars do -- it is shutting: the bars go out one after another, and what is left turns red
				local out = b.a / (math.pi * 2) < k
				b.p.CFrame = face * b.at
				b.p.Transparency = out and 0.75 or 0
				b.p.Color = k > 0.6 and Paint.glowing(hex("FF5A4A")) or hex("BFE8FF")
			end
		end
	end
	for i = 1, 14 do -- the storm
		local s = part(V(0.14, 0.14, 9), CF(), "DDF2FF", "Neon", { CastShadow = false, Transparency = 0.5 })
		table.insert(g.always, function(t) local a, y = t * (0.7 + i % 4 * 0.12) + i, 6 + i * 3 % 30 local r = 34 - i % 5 * 4 s.CFrame = CFrame.lookAt(g.o + As.round(r, a, y), g.o + As.round(r, a + 0.2, y)) end)
	end
end
function DRAW.rose(g)
	local R, pads = As.rose, {}
	for i = 1, R.pads do pads[i] = cyl(0.34, R.r * 2 - 1, CF(g.o + R.pad(i) + V(0, 0.12, 0)), "6A5A98", "SmoothPlastic") end
	local show, walk
	local function light(i, color) pads[i].Color, pads[i].Material = hex(color), Enum.Material.Neon end
	local function dark() for _, q in pads do q.Color, q.Material = Paint.lit(hex("6A5A98")), Enum.Material.SmoothPlastic end end
	g.on.path = function(d) show, walk = d, nil shout("WATCH", hex("FFE9A8"), 0.7) end
	g.on.walk = function(d) walk = d end
	g.on.strike = function(d)
		for i = 1, R.pads do
			if i == d.pad then continue end
			local b = cyl(60, R.r * 1.6, CF(g.o + R.pad(i) + V(0, 30, 0)), "2A0E3A", "Neon", { CastShadow = false, Transparency = 0.25 })
			tween(b, 0.4, { Transparency = 1, Size = V(60, 1, 1) }) Debris:AddItem(b, 0.45)
		end
		light(d.pad, d.ok and "FFF0B0" or "FF4A4A")
		Strife.sound("thunder", 0.35, 1.4)
		task.delay(0.35, function() if go == g then dark() end end)
	end
	local lit, said = 0, 0
	g.frame = function(t)
		if show then
			local n = math.floor((t - show.t) / R.show) + 1
			local on = t >= show.t and (t - show.t) % R.show < R.show * 0.7 and show.path[n] and n or 0
			if on ~= lit then lit = on dark() if on > 0 then light(show.path[on], "FFE9A8") Strife.sound("ping", 0.4, 0.8 + on * 0.12) end end
		end
		if walk then
			local n = math.floor((t - walk.t) / R.step) + 1
			if t >= walk.t and n ~= said and n <= walk.n then said = n shout(n .. " OF " .. walk.n, P.paper, 0.9) end
			if n > walk.n then walk, show, said = nil, nil, 0 end
		end
	end
end
function DRAW.dave(g)
	local D, ghosts, caps = As.dave, {}, {}
	local hand = part(V(D.reach, D.tall, D.wide), CF(), "FF3A2A", "Neon", { CastShadow = false, Transparency = 0.35 })
	local hub = cyl(D.tall + 1, 5, CF(g.o + V(0, D.tall / 2, 0)), "2A0C10")
	for i = 1, 4 do caps[i] = cyl(0.5, D.r * 1.2, CF(g.o + D.gear(i) + V(0, 0.5, 0)), "4A1E18") end
	local loop
	g.on.loop = function(d)
		loop = d
		for i, rec in d.past do if not ghosts[i] then ghosts[i] = self_(hex("E00707")) end end
		for i = 1, 4 do local on = d.held[i] or d.held[tostring(i)] caps[i].Color, caps[i].Material = hex(on and "FFC94D" or "4A1E18"), on and Enum.Material.Neon or Enum.Material.SmoothPlastic end
		Strife.sound("tick", 0.5, 0.8)
	end
	g.frame = function(t)
		if not loop then return end
		local k = t - loop.t
		local a = D.hand(k)
		hand.CFrame = CF(g.o + V(0, D.tall / 2, 0)) * A(0, -a, 0) * CF(D.reach / 2, 0, 0)
		for i, m in ghosts do
			local rec = loop.past[i]
			local x = math.clamp(k * 10, 0, #rec - 1.01)
			local p, q = rec[math.floor(x) + 1], rec[math.floor(x) + 2] or rec[#rec]
			local at = g.o + p:Lerp(q, x % 1)
			local go_ = (q - p) * V(1, 0, 1)
			m:PivotTo(CFrame.lookAlong(at, go_.Magnitude > 0.05 and go_.Unit or m:GetPivot().LookVector))
		end
		tally.Text = string.format("%d / 4   %.1f", g.n or 0, math.max(0, D.loop - k))
	end
end
local WORLDS = { { "2E6AD8", "9AC8FF" }, { "F0A0D0", "FFF0B0" }, { "D8401A", "FFA040" }, { "3E8A4E", "E8F4FF" }, { "F4F4F8", "1A1A22" } } -- wind and shade, light and rain, heat and clockwork, frost and frogs, and the Battlefield
function DRAW.jade(g)
	local J, w, carry = As.jade, {}, nil
	for i = 1, J.n do
		local c = WORLDS[i]
		w[i] = { b = ball(8, CF(), c[1]), r = cyl(0.8, 9.2, CF(), c[2]), s = 1, home = false }
		cyl(1.3, J.home * 1.6, CF(g.o + J.place(i) + V(0, 0.62, 0)), c[1])
	end
	g.on.take = function(d) carry = d.i Strife.sound("snap", 0.5, 1.3) end
	g.on.drop = function() carry = nil end
	g.on.home = function(d) w[d.i].home, carry = true, nil pop(g.o + J.place(d.i) + V(0, 2, 0), "4AC925", 7) Strife.sound("ping", 0.6, 1.2) end
	g.on.meteor = function(d)
		local shade = cyl(0.12, J.blast * 2, CF(g.o + d.at + V(0, 0.16, 0)), "FF4A1A", "Neon", { CastShadow = false, Transparency = 0.45 })
		local rock = ball(5, CF(g.o + d.at + V(26, 60, 0)), "3A2A26") local fire = ball(6, rock.CFrame, "FF7A1F", "Neon", { CastShadow = false, Transparency = 0.5 })
		g.fly[rock] = function(t)
			local k = math.clamp(1 - (d.t - t) / J.warn, 0, 1)
			rock.CFrame = CF(g.o + d.at + V(26 * (1 - k), 60 * (1 - k), 0)) fire.CFrame = rock.CFrame
			if k >= 1 then g.fly[rock] = nil rock:Destroy() fire:Destroy() shade:Destroy() pop(g.o + d.at + V(0, 0.4, 0), "FF7A1F", J.blast + 2) Strife.sound("collide", 0.4, 0.8) end
		end
	end
	g.frame = function(t, dt)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		for i, q in w do
			local want = q.home and 0.5 or carry == i and 0.22 or 1
			q.s += (want - q.s) * math.min(1, dt * 8)
			local at = q.home and g.o + J.place(i) + V(0, 4, 0) or carry == i and root and root.Position + V(0, 4.2, 0) or g.o + J.world(i, t)
			q.b.Size, q.r.Size = V(8, 8, 8) * q.s, V(0.8, 9.2, 9.2) * q.s
			q.b.CFrame, q.r.CFrame = CF(at) * A(0, t, 0), CF(at) * A(0.35, t, 0.3) * UP
		end
		tally.Text = string.format("%d / %d   %d", g.n or 0, J.n, math.max(0, math.ceil(J.secs - t)))
	end
end
function DRAW.jane(g)
	local J, f = As.jane, {}
	local COL = { "FF5A8A", "FFD23C", "FF8A2A", "C86AFF", "5AC8FF" }
	for i = 1, J.n do
		local at = g.o + J.bed(i)
		local q = { at = at, hp = 70, show = 70, petals = {}, ring = cyl(0.12, J.r * 2, CF(at + V(0, 0.14, 0)), "8AF07A", "Neon", { CastShadow = false, Transparency = 0.8 }) }
		q.stem, q.eye = cyl(7, 0.6, CF(), "3E8A3A"), ball(1.9, CF(), "5A3A1A")
		for k = 1, 7 do q.petals[k] = cyl(0.5, 2.2, CF(), COL[i]) end
		_, q.t = mark(at + V(0, 11, 0), "", 30, P.paper)
		f[i] = q
	end
	g.on.hp = function(d) for i, h in d.hp do f[i].hp = h end end
	g.frame = function(t, dt)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		for i, q in f do
			q.show += (q.hp - q.show) * math.min(1, dt * 8)
			local k = math.clamp(q.show / 100, 0, 1)
			local bend = (1 - k) * 1.5 + math.sin(t * 1.4 + i) * 0.05
			q.stem.CFrame = CF(q.at) * A(bend * 0.6, 0, 0) * CF(0, 3.5, 0) * UP
			local top = CF(q.at) * A(bend * 0.6, 0, 0) * CF(0, 7, 0) * A(bend * 0.9 - 0.9, 0, 0)
			q.eye.CFrame = top
			local dead = q.hp <= 0
			for n, p in q.petals do
				local wide = 2.1 * (0.4 + k * 0.6)
				p.CFrame = top * A(0, n / 7 * math.pi * 2, 0) * CF(0.75 + wide / 2, -0.1 - (1 - k) * 0.8, 0) * A(0, 0, (k - 1) * 1.1) * UP
				p.Size = V(0.45, wide, wide)
				p.Color = Paint.lit(hex(dead and "4A3A30" or COL[i]):Lerp(hex("5A4632"), 1 - math.min(1, k * 1.6)))
			end
			local by = root and ((root.Position - q.at) * V(1, 0, 1)).Magnitude <= J.r and not dead
			q.ring.Transparency = by and 0.35 or 0.85
			q.t.Text, q.t.TextColor3 = dead and "" or tostring(math.ceil(q.hp)), q.hp < 30 and hex("FF5A4A") or P.paper
		end
		tally.Text = string.format("%d", math.max(0, math.ceil(J.secs - t)))
	end
end
function DRAW.roxy(g)
	local R, things, beams, carry = As.roxy, {}, {}, nil
	for i = 1, R.n do things[i] = { p = part(V(2.6, 2.6, 2.6), CF(), "4AD04A"), t = mark(g.o + R.thing(i) + V(0, 7, 0), "?", 34, hex("FF6FF2")) } end
	for i = 1, 3 do beams[i] = { on = cyl(0.12, R.light * 2, CF(), "FFF6B0", "Neon", { CastShadow = false, Transparency = 0.35 }), up = cyl(46, R.light * 2, CF(), "FFF6B0", "Neon", { CastShadow = false, Transparency = 0.9 }) } end
	g.on.take = function(d) carry = d.i things[d.i].t:Destroy() Strife.sound("snap", 0.4, 1.4) end
	g.on.drop = function(d) carry = nil end
	g.on.home = function(d) carry = nil things[d.i].home = true pop(g.o + R.home, "FF6FF2", 6) Strife.sound("ping", 0.5, 1.3) end
	g.frame = function(t)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		for i, q in things do
			q.p.Transparency = q.home and 1 or 0
			local at = carry == i and root and root.Position + V(0, 4, 0) or g.o + R.thing(i) + V(0, 2.4 + math.sin(t * 2 + i) * 0.3, 0)
			q.p.CFrame = CF(at) * A(t * 0.7, t, 0)
		end
		for i, b in beams do
			local at = g.o + R.beam(i, t)
			b.on.CFrame, b.up.CFrame = CF(at + V(0, 0.2, 0)) * UP, CF(at + V(0, 23, 0)) * UP
		end
		tally.Text = string.format("%d / %d   %d", g.n or 0, R.n, math.max(0, math.ceil(R.secs - t)))
	end
end
function DRAW.dirk(g)
	local D, us, plan = As.dirk, {}, nil
	local heart = Instance.new("Model") heart.Parent = go.folder
	for s = -1, 1, 2 do K.cyl(0.7, 2.2, CF(s * 0.78, 0.6, 0) * A(math.pi / 2, 0, 0), hex("FF2A6A"), "Neon", heart, FLAT) end
	K.part(V(2.24, 2.24, 0.7), CF(0, -0.28, 0) * A(0, 0, math.pi / 4), hex("FF2A6A"), "Neon", heart, FLAT)
	heart.WorldPivot = CF()
	for i = 1, D.n do us[i] = self_(hex("F2A400")) end
	local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	local tall = h and h.HipHeight + me.Character.HumanoidRootPart.Size.Y / 2 or 3
	local cutT
	g.on.shuffle = function(d)
		plan, cutT = d, nil
		d.slot = {} for i = 1, D.n do d.slot[i] = i end
		d.done, d.go = 0, d.t + D.show + #d.swaps * d.each
		for _, m in us do m.Parent = g.folder end
	end
	g.on.cut = function(d)
		cutT = d
		if d.i and us[d.i] then us[d.i].Parent = nil Strife.checks(g.o + D.spot(plan.slot[d.i]) + V(0, 3, 0), 12, 6) Strife.sound("slash", 0.6, 1) end
	end
	g.frame = function(t)
		if not plan then return end
		local x = (t - plan.t - D.show) / plan.each
		local n = math.clamp(math.floor(x), 0, #plan.swaps)
		while plan.done < n do plan.done += 1 local s = plan.swaps[plan.done] plan.slot[s[1]], plan.slot[s[2]] = plan.slot[s[2]], plan.slot[s[1]] Strife.sound("swoosh", 0.2, 1.4) end
		local s, k = plan.swaps[n + 1], math.clamp(x - n, 0, 1)
		k = k * k * (3 - 2 * k)
		for i, m in us do
			local at = D.spot(plan.slot[i])
			if s and x > 0 and (s[1] == i or s[2] == i) then
				local other = D.spot(plan.slot[s[1] == i and s[2] or s[1]])
				local side = (other - at):Cross(V(0, 1, 0)).Unit * math.sin(k * math.pi) * 4
				at = at:Lerp(other, k) + side -- both keep to their own right, so they never pass through each other
			end
			at += g.o + V(0, tall, 0)
			m:PivotTo(CFrame.lookAt(at, V(g.o.X, at.Y, g.o.Z)))
			if i == plan.real then
				local seen = t < plan.t + D.show or cutT ~= nil
				heart:PivotTo(seen and CF(at + V(0, 5.4, 0)) * A(0, t * 3, 0) or CF(0, -500, 0))
			end
		end
		if not plan.told and t > plan.go then plan.told = true shout("NOW", hex("FF2A6A"), 0.6) end
	end
end
function DRAW.jake(g)
	local J, list = As.jake, {}
	g.on.charge = function(d)
		local m = Instance.new("Model")
		local c, mat, alpha = d.real and "14161C" or "8FC4E8", "SmoothPlastic", d.real and 0 or 0.55
		local function q(size, cf, col, shape, neon) local p = K.part(size, cf, hex(col), neon and "Neon" or mat, m, { CastShadow = false, Transparency = neon and 0 or alpha }) if shape then p.Shape = Enum.PartType.Ball end end
		q(V(7, 7, 7), CF(0, 1, 0), c, true) q(V(4.4, 2.6, 4.4), CF(0, -2.6, -0.8), c) -- a skull
		for s = -1, 1, 2 do q(V(1.8, 1.8, 1.8), CF(s * 1.5, 1, -2.9), d.real and "5AFF3A" or "2A4A66", true, d.real) end
		for i = -1, 1 do q(V(0.9, 1.3, 0.5), CF(i * 1.2, -3.1, -3.1), d.real and "C8C8C0" or "B8DCF4", nil, false) end
		if d.real then for i = 1, 5 do q(V(0.8, 0.8, 5), CF(math.cos(i * 1.26) * 3, 1 + math.sin(i * 1.26) * 3, 4), "3ACF2A", nil, true) end end
		new("Highlight", { FillTransparency = 1, OutlineColor = hex(d.real and "3ACF2A" or "DDF2FF"), OutlineTransparency = d.real and 0 or 0.4, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = m })
		m.WorldPivot = CF() m.Parent = g.folder
		list[d.i] = { m = m, d = d, t0 = g.t() }
		if d.real then Strife.sound("bass", 0.35, 1.2) end
	end
	g.on.met = function(d)
		if d.ok then pop(g.o + V(0, 3, 0), d.real and "FFD94A" or "FFFFFF", 8) Strife.sound(d.real and "collide" or "ping", 0.4, 1.1) end
		local q = list[d.i]
		if q then q.met, q.stop = g.t(), d.real end
	end
	g.frame = function(t)
		for i, q in list do
			local k = (t - q.t0) / math.max(q.d.t - q.t0, 0.1)
			local gone = q.met and t - q.met or 0
			if gone > 0.7 then q.m:Destroy() list[i] = nil continue end
			local r = q.stop and J.r + 2 + gone * 50 or J.from + (3 - J.from) * k
			local at = g.o + As.round(1, q.d.a) * r + V(0, 4, 0) -- the real one is thrown back; the ghost goes straight through
			q.m:PivotTo(CFrame.lookAlong(at, -As.round(1, q.d.a)))
		end
	end
end
function DRAW.aradia(g)
	local R, body = As.aradia, nil
	local ring, aim = torus(28, 1, 0.5, "FF3A6A"), torus(28, 1, 0.6, "FFFFFF")
	local flat = CF(g.o + V(0, 0.6, 0)) * A(math.pi / 2, 0, 0)
	local function size(list, r, c) for _, b in list do b.p.Size = V(2 * r * math.sin(math.pi / #list) + 0.3, 0.5, 0.5) b.p.CFrame = flat * CF(math.cos(b.a) * r, math.sin(b.a) * r, 0) * A(0, 0, b.a + math.pi / 2) b.p.Color = c end end
	local next_, flash = 1, 0
	g.on.beat = function(d)
		flash = d.ok and 1 or -1
		if d.ok then Strife.sound("tick", 0.6, 1 + d.i % 4 * 0.12) end
		if body and not d.ok then Creatures.play(body, "stab") end
	end
	g.frame = function(t, dt)
		if not body and Creatures.built("jacknoir", 1) then body = U.new("jacknoir", 1) body:PivotTo(CF(g.o)) body.Parent = g.folder end
		while next_ < R.n and t > R.beat(next_) + 0.14 do next_ += 1 end
		local left = R.beat(next_) - t
		flash -= flash * math.min(1, dt * 6)
		size(aim, 5, flash > 0.1 and hex("FFE08A") or flash < -0.1 and hex("FF2A2A") or P.paper)
		size(ring, 5 + math.max(-1, left) * 11, math.abs(left) < R.win and hex("FFE08A") or hex("FF3A6A"))
	end
end
local octet
local function die8() -- one of the fluorite octet (04099): eight faces. Returns what moves it.
	if octet == nil then
		local ok, b = pcall(function()
			return require(script.Parent.Carve)({ { Sculpt.shape():loft({ { cf = CF(0, 2.9, 0), rx = 0, ry = 0 }, { cf = CF(0, 0, 0) * A(math.pi / 2, 0, 0), rx = 2.2, ry = 2.2 }, { cf = CF(0, -2.9, 0), rx = 0, ry = 0 } }, 4), { color = hex("2A8AE0"), ink = 0.13, crease = 10 } } })
		end)
		octet = ok and b or false
	end
	if not octet then local p = part(V(3, 3, 3), CF(), "0A5AC8") return function(cf) p.CFrame = cf end end
	local list = {}
	for _, q in { { octet.body, octet.offset }, { octet.ink, octet.inkOffset } } do
		local p = q[1]:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = true, false, false, false, false, go.folder
		table.insert(list, { p, CF(q[2]) })
	end
	return function(cf) for _, q in list do q[1].CFrame = cf * q[2] end end
end
function DRAW.vriska(g)
	local D, dice = As.vriska, {}
	for i = 1, D.n do
		local at = g.o + D.spot(i) + V(0, 4.4, 0)
		local q = { at = at, move = die8() }
		q.m, q.t = mark(at + V(0, 4.2, 0), "", 46, P.paper)
		dice[i] = q
	end
	g.on.die = function(d)
		local q = dice[d.i]
		if d.face == 8 then q.stop = 8 pop(q.at, "2A9AE0", 6) Strife.sound("ping", 0.6, 1.4) else q.hold = g.t() + 0.6 q.was = d.face Strife.sound("kerplunk", 0.5, 1) end
	end
	g.frame = function(t)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local near, best = nil, D.r
		for i, q in dice do local d = root and ((root.Position - q.at) * V(1, 0, 1)).Magnitude or 99 if not q.stop and d < best then near, best = i, d end end
		for i, q in dice do
			local n = q.stop or (q.hold and t < q.hold and q.was) or D.face(i, t)
			q.t.Text = tostring(n)
			q.t.TextColor3 = q.stop and P.gold or n == 8 and hex("7AD8FF") or i == near and P.paper or P.paper:Lerp(P.void, 0.45)
			q.move(CF(q.at) * A(q.stop and 0 or t * 3.1 + i, q.stop and 0.7 or t * 2.3, q.stop and 0 or 0.4))
		end
		tally.Text = string.format("%d / %d   %d", g.n or 0, D.n, math.max(0, math.ceil(D.secs - t)))
	end
end
for id in As.list do assert(DRAW[id], id .. "'s trial is drawn") end

------------------------------------------------------------------ in, on, and out
local function shut() -- everything local goes
	if not go then return end
	if go.conn then go.conn:Disconnect() end
	go.folder:Destroy()
	go = nil
end
local function begin(d) -- a fresh go at it
	local id, o = d.id, go and go.o or d.o
	shut()
	local a = As.list[id]
	local folder = new("Folder", { Name = "AscentParts", Parent = workspace })
	local g = { id = id, o = o, t0 = d.t0, folder = folder, on = {}, fly = {}, always = {}, n = 0, lives = d.lives }
	go = g
	function g.t() return workspace:GetServerTimeNow() - g.t0 end
	if not d.t0 then return end
	head.Text, how.Text, tally.Text = a.trial[1], a.trial[2], ""
	lives(d.lives, a.trial[3])
	DRAW[id](g)
	if id == "aradia" or id == "dirk" or id == "vriska" then how.Text ..= " (ATTACK)" elseif id == "jake" then how.Text ..= " (BLOCK)" elseif id == "john" then how.Text ..= " (FLY)" end
	local count = As.REST + 1
	g.conn = RunService.RenderStepped:Connect(function(dt)
		local t = g.t()
		for _, f in g.always do f(t) end
		for _, f in g.fly do f(t) end
		if t < 0 then
			local n = math.ceil(-t)
			if n < count then count = n if n <= 3 then shout(tostring(n), P.gold, 0.8) Audio.play("beep") end end
		elseif count > 0 then count = 0 shout("GO", P.green, 0.6) end
		if t >= 0 or id == "roxy" or id == "jade" or id == "vriska" or id == "jane" then g.frame(math.max(t, 0), dt) end
	end)
end
local ON, pets = {}, nil
local function company(on) -- a companion floating beside you is in the way of nearly all of these
	if on and pets then pets.Parent, pets = workspace, nil elseif not on and not pets then pets = workspace:FindFirstChild("Companions") if pets then pets.Parent = nil end end
end
ON["in"] = function(d)
	gui.Enabled = true
	company(false)
	UI.close()
	task.delay(0.15, function() workspace.CurrentCamera.CFrame = CFrame.lookAt(d.o + As.SPAWN + V(0, 7, 13), d.o + V(0, 5, 0)) end) -- the default camera carries on from wherever it is put
	go = { o = d.o, id = d.id, folder = new("Folder", { Parent = workspace }) }
	UI.title(As.list[d.id].trial[1], Characters.list[d.id].name .. "  //  " .. Characters.list[d.id].classpect, Characters.list[d.id].color, 3)
	head.Text, how.Text, tally.Text = As.list[d.id].trial[1], As.list[d.id].trial[2], ""
end
ON.ready = begin
function ON.miss(d)
	lives(d.lives, As.list[d.id].trial[3])
	shout(d.text, hex("FF5A4A"), 1.1)
	UI.damageFlash()
	Audio.play("deny")
end
function ON.got(d)
	if go then go.n = d.n end
	tally.Text = d.n .. " / " .. d.of
	Audio.play("select", 0.6)
end
function ON.late() shout("OUT OF TIME", hex("FF5A4A"), 1.5) end
function ON.over(d)
	if go and go.conn then go.conn:Disconnect() go.conn = nil end
	if d.won then shout("YOU RISE", P.gold, 2.6) Strife.sound("thunder", 0.6, 1) Audio.play("sparkle") else shout("AGAIN", P.paper, 2) end
end
function ON.out() shut() company(true) gui.Enabled = false end
Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "ascended" then
		local a, c = As.list[d.id], Characters.list[d.id]
		UI.title(c.name:upper() .. " HAS RISEN", c.classpect .. "  //  " .. a.trait[1], c.color, 4)
		Audio.play("impact", 0.7)
		return
	end
	if kind ~= "ascent" then return end
	if ON[d.k] then ON[d.k](d) end
	if go and go.on and go.on[d.k] then go.on[d.k](d) end
end)

return { peek = function() return go end }
