--[[ What the ancestors' moves look like (server/AncestorFights decides them and says what a "shape" is). Everything that is going to land is on the floor first:
the red strip or the closing ring every other boss uses, and then whoever's own thing it is comes down on it.
Returned to client/FX as { [message] = handler }. T: FX's own tools. A page's move is stopped by `pageoff`; anything already on its way lands anyway. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local An = require(Shared.Ancestors)
local S = require(script.Parent.Style)
local Sculpt = require(script.Parent.Sculpt)
local Ink = require(script.Parent.Ink)
local Strife = require(script.Parent.Strife)
local Creatures = require(script.Parent.Creatures)
local U = require(script.Parent.Underlings)
local Audio = require(script.Parent.Audio)

local me = Players.LocalPlayer
local V, CF, A, FLAT = Vector3.new, CFrame.new, CFrame.Angles, Vector3.new(1, 0, 1)

return function(T)
	local fxPart, tween, lane, prop, shout, rootOf, shake = T.fxPart, T.tween, T.lane, T.prop, T.shout, T.rootOf, T.shake
	local out, land, begin = {}, {}, {}
	local on = {} -- model -> { parts, live } : what is on the floor for a move that can still be stopped

	local function start(model)
		if on[model] then on[model].stop() end
		local s = { parts = {}, live = true } -- off: really stopped, not just followed by the next one a moment early
		function s.stop()
			s.live = false
			for _, p in s.parts do p:Destroy() end
			if on[model] == s then on[model] = nil end
		end
		on[model] = s
		return s
	end
	local function keep(s, p) table.insert(s.parts, p) return p end
	local function each(dur, fn, done) -- every frame for dur seconds, with 0..1
		local t0, conn = os.clock(), nil
		conn = RunService.PreRender:Connect(function()
			local k = (os.clock() - t0) / dur
			if k >= 1 or fn(k, os.clock() - t0) == false then conn:Disconnect() if done then done() end end
		end)
	end
	local function screen(color, from, dur) -- a sheet of colour over everything, going
		local gui = S.new("ScreenGui", { Name = "AncestorSheet", ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 6, ResetOnSpawn = false, Parent = me.PlayerGui })
		local f = S.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = S.hex(color), BackgroundTransparency = from, BorderSizePixel = 0, Parent = gui })
		tween(f, dur, { BackgroundTransparency = 1 })
		Debris:AddItem(gui, dur + 0.1)
	end
	local function jag(a, b, color, wide) -- lightning, from a to b
		local n, p = 7, a
		for i = 1, n do
			local q = i == n and b or a:Lerp(b, i / n) + V(math.random() - 0.5, 0, math.random() - 0.5) * 5
			local s = fxPart({ Size = V(wide, wide, (q - p).Magnitude + 0.3), Color = color, Material = "Neon", CFrame = CFrame.lookAt((p + q) / 2, q) })
			tween(s, 0.35, { Size = V(0.05, 0.05, s.Size.Z), Transparency = 1 }, Enum.EasingStyle.Exponential)
			Debris:AddItem(s, 0.4)
			p = q
		end
	end
	local function runner(list, k, a, b, dur, y, bob) -- something made of parts, along the floor from a to b and gone
		local move, clear = prop(list, k)
		local way = CFrame.lookAt(a, b)
		local len = (b - a).Magnitude
		each(dur, function(t) move(way * CF(0, y + (bob and math.abs(math.sin(t * bob)) * 1.2 or 0), -len * t) * A(bob and math.sin(t * bob * 2) * 0.12 or 0, 0, 0)) end, clear)
	end

	------------------------------------------------------------------ shapes other than a block
	local cut = {} -- name -> { body, ink... } from client/Sculpt, or false
	local function carved(name, make)
		if cut[name] == nil then
			local ok, built = pcall(make)
			cut[name] = ok and built or false
			if not ok then warn("[AncestorFX]", name, built) end
		end
		return cut[name] or nil
	end
	local function copy(built) -- one of it: a mover and what clears it
		local list = {}
		for _, pair in { { built.body, built.offset }, { built.ink, built.inkOffset } } do
			local p = pair[1]:Clone()
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Parent = workspace
			table.insert(list, { p, CF(pair[2]) })
		end
		return function(cf) for _, q in list do q[1].CFrame = cf * q[2] end end, function() for _, q in list do q[1]:Destroy() end end
	end
	local function die8() -- one of the fluorite octet (04099): eight faces, cut from something blue
		return carved("die", function()
			return require(script.Parent.Carve)({ { Sculpt.shape():loft({ { cf = CF(0, 1.5, 0), rx = 0, ry = 0 }, { cf = CF(0, 0, 0) * A(math.pi / 2, 0, 0), rx = 1.15, ry = 1.15 }, { cf = CF(0, -1.5, 0), rx = 0, ry = 0 } }, 4), { color = S.hex("2A8AE0"), ink = 0.08, crease = 10 } } })
		end)
	end
	local function dragon() -- Pyralspite from below: all wings, and white
		return carved("dragon", function()
			local shape, WHITE = Sculpt.shape, { color = S.hex("F4F4F2"), ink = 0.3, crease = 40 }
			local list = { { shape():tube({ V(0, 0, -22), V(0, 0.6, -18), V(0, 1.4, -13), V(0, 0.4, -7), V(0, 0, 0), V(0, 0, 8), V(0, 0.6, 16), V(0, 0, 26), V(1.5, 0, 34) }, { 0.4, 1.7, 1.2, 1.6, 3.4, 3.1, 1.6, 0.8, 0.02 }, 10), WHITE } }
			for s = -1, 1, 2 do
				local ribs = { { V(s * 3, 0.6, -5), V(s * 3, 0.6, 7) }, { V(s * 10, 3.4, -11), V(s * 9, 2, 9) }, { V(s * 18, 3, -11), V(s * 15, 1.6, 4) }, { V(s * 25, 1.6, -5), V(s * 21, 0.6, 6) }, { V(s * 32, -0.6, 3), V(s * 32, -0.6, 3.4) } }
				local rings = {}
				for i, r in ribs do
					local a, b = r[1], r[2]
					rings[i] = { cf = CF((a + b) / 2), pts = { a + V(0, 0.3, 0), b + V(0, 0.1, 0), b - V(0, 0.1, 0), a - V(0, 0.3, 0) } }
				end
				table.insert(list, { shape():loft(rings, 4), WHITE })
				table.insert(list, { shape():tube({ V(s * 0.8, 0.8, -18), V(s * 1.7, 1.8, -16), V(s * 2.4, 2.2, -13.4) }, { 0.5, 0.36, 0 }, 6), WHITE })
				table.insert(list, { shape():blob(CF(s * 0.9, 0.7, -19.6), 0.34, 0.34, 0.5, 8), { color = S.hex("E00000"), ink = 0 } })
			end
			return require(script.Parent.Carve)(list)
		end)
	end
	local BEAST = { -- something with horns, at a run
		{ V(2.2, 2.4, 4.4), CF(0, 2.8, 0), "160A06" }, { V(2.7, 2.6, 2.2), CF(0, 3.5, -1.5), "160A06" }, { V(1.5, 1.6, 1.8), CF(0, 3.4, -3.4), "0A0504" },
		{ V(0.5, 0.5, 1.8), CF(1.3, 4.3, -3.6) * A(0.5, 0.5, 0), "FF9A30" }, { V(0.5, 0.5, 1.8), CF(-1.3, 4.3, -3.6) * A(0.5, -0.5, 0), "FF9A30" },
		{ V(0.6, 2.4, 0.6), CF(0.8, 1.2, -1.8) * A(0.6, 0, 0), "0A0504" }, { V(0.6, 2.4, 0.6), CF(-0.8, 1.2, -1.2) * A(-0.5, 0, 0), "0A0504" }, { V(0.6, 2.4, 0.6), CF(0.8, 1.2, 1.8) * A(-0.6, 0, 0), "0A0504" }, { V(0.6, 2.4, 0.6), CF(-0.8, 1.2, 1.4) * A(0.6, 0, 0), "0A0504" },
		{ V(0.24, 0.3, 0.1), CF(0.4, 3.7, -4.35), "FF2A10", nil, "Neon" }, { V(0.24, 0.3, 0.1), CF(-0.4, 3.7, -4.35), "FF2A10", nil, "Neon" },
	}
	local ARROW = { { V(0.3, 0.3, 7), CF(0, 0, 0), "1E3AE0" }, { V(1.8, 0.24, 0.5), CF(0.6, 0, -3) * A(0, 0.8, 0), "1E3AE0" }, { V(1.8, 0.24, 0.5), CF(-0.6, 0, -3) * A(0, -0.8, 0), "1E3AE0" }, { V(1.2, 0.2, 1.4), CF(0, 0, 3.2), "0A0E2A" } }

	------------------------------------------------------------------ on the floor, and then on you
	function out.page(d)
		local root = rootOf(d.model)
		if not root then return end
		local s = start(d.model)
		if begin[d.act] then begin[d.act](d, s, root) end
		if #d.shapes == 0 then return end
		if d.act ~= "dive" then Creatures.windup(d.model, d.warn) end
		for i, q in d.shapes do
			local wait = d.warn + (q.at or 0)
			if q.k == "lane" then keep(s, lane(q.a, q.b, q.w, math.min(wait * 0.6, 0.7), (q.at or 0) > 0 and 0.62 or 0.4))
			elseif not Ink.ring(q.p, q.r, wait) then T.zone({ pos = q.p + V(0, 2.8, 0), radius = q.r, color = "BD2438", dur = wait }) end
			if land[d.act .. "_soon"] then land[d.act .. "_soon"](q, d, i, wait, s) end
			task.delay(wait, function()
				if (q.at or 0) == 0 and s.off then return end
				if q.k == "lane" and s.parts[i] and s.parts[i].Parent then tween(s.parts[i], 0.25, { Transparency = 1 }) end
				if land[d.act] then land[d.act](q, d, i, root) end
			end)
		end
		local last = 0
		for _, q in d.shapes do last = math.max(last, q.at or 0) end
		task.delay(d.warn + last + 0.4, function() if on[d.model] == s then s.stop() end end)
	end
	function out.pageoff(d)
		local s = on[d.model]
		if s then s.off = true s.stop() end
		Creatures.play(d.model, "rest")
	end

	------------------------------------------------------------------ Mindfang
	function begin.dice(_, _, root) shout(root, 7, "ALL THE LUCK", "2A9AE0", 2.8, 1.1) end
	function land.dice_soon(q, d, i, wait, s) -- it comes down turning, with its number over it
		local built = die8()
		if not built then return end
		local move, clear = copy(built)
		local n, k = d.rolls[i], 0.7 + d.rolls[i] * 0.09
		local from = d.pos + V(0, 5, 0)
		local spin = A(i, i * 2, 0)
		local tag
		each(wait + 0.9, function(_, t)
			if not s.live and t < wait then return false end
			local u = math.min(t / wait, 1)
			local p = from:Lerp(q.p + V(0, k * 1.3, 0), u) + V(0, math.sin(u * math.pi) * 16, 0)
			move(CF(p) * (u < 1 and A(t * 9, t * 7, 0) * spin or A(0, i, 0)))
			if u >= 0.35 and not tag then
				tag = S.new("BillboardGui", { Size = UDim2.fromScale(3.4, 3.4), StudsOffsetWorldSpace = V(0, 4, 0), LightInfluence = 0, AlwaysOnTop = true, Adornee = nil, Parent = me.PlayerGui, ResetOnSpawn = false })
				local at = S.new("Attachment", { WorldPosition = q.p, Parent = workspace.Terrain })
				tag.Adornee = at
				local word = S.new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tostring(n), FontFace = S.COMIC, TextScaled = true, TextColor3 = S.hex(n == 8 and "FFE04A" or "9ADCFF"), Parent = tag })
				S.new("UIStroke", { Thickness = 4, Color = S.C.ink, Parent = word })
				Debris:AddItem(tag, wait) Debris:AddItem(at, wait)
			end
			return nil
		end, function() clear() if tag then tag:Destroy() end end)
	end
	function land.dice(q, d, i)
		Ink.hit(q.p + V(0, 1, 0), q.r * 0.7)
		T.flash(q.p + V(0, 1, 0), "2A9AE0", q.r * 1.4)
		if i == 1 then Strife.sound("glass", 0.6, 0.8) T.sound("slam", 0.4) end
		if d.rolls[i] == 8 then shake(0.4, 0.25) Strife.sound("collide", 0.6, 0.8) end
	end
	function begin.gaze(d, s, root) -- the eye opens over her, a pupil at a time
		Creatures.play(d.model, "gaze")
		shout(root, 12.5, "LOOK AWAY", "FFFFFF", 3.4, d.warn)
		Strife.sound("bass", 0.7, 0.6)
		local gui = keep(s, S.new("BillboardGui", { Size = UDim2.fromScale(9, 5.4), StudsOffsetWorldSpace = V(0, 8.6, 0), LightInfluence = 0, Adornee = root, ResetOnSpawn = false, Parent = me.PlayerGui }))
		local ball = S.new("Frame", { Size = UDim2.fromScale(0.05, 0.9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = S.hex("F6F6F2"), BorderSizePixel = 0, ClipsDescendants = false, Parent = gui },
			{ S.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), S.new("UIStroke", { Thickness = 6, Color = S.hex("0B2A5A") }) })
		tween(ball, 0.3, { Size = UDim2.fromScale(1, 0.9) }, Enum.EasingStyle.Back)
		for i = 0, 6 do
			task.delay(0.3 + i * (d.warn - 0.5) / 7, function()
				if not s.live or not ball.Parent then return end
				local a = i * math.pi / 3
				S.new("Frame", { Size = UDim2.fromScale(0.13, 0.22), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + (i == 6 and 0 or math.cos(a) * 0.17), 0.5 + (i == 6 and 0 or math.sin(a) * 0.29)), BackgroundColor3 = S.hex("0A4AA0"), BorderSizePixel = 0, Parent = ball },
					{ S.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
				Strife.sound("tick", 0.4, 0.8 + i * 0.1)
			end)
		end
		task.delay(d.warn, function()
			if not s.live then return end
			ball.BackgroundColor3 = S.hex("2A9AE0")
			Strife.sound("lightning", 0.5, 1.4)
			task.delay(0.35, s.stop)
		end)
	end

	------------------------------------------------------------------ Dualscar
	function begin.take(d, s, root) -- a thin line that follows
		Creatures.play(d.model, "aim")
		local p = keep(s, fxPart({ Size = V(0.14, 0.14, d.far), Color = "FF2A5A", Material = "Neon", Transparency = 0.3, CFrame = root.CFrame }))
		each(d.warn + 0.05, function()
			if not s.live or not root.Parent then return false end
			local flat = (root.CFrame.LookVector * FLAT)
			if flat.Magnitude > 0.1 then p.CFrame = CFrame.lookAlong(root.Position + V(0, 0.4, 0), flat) * CF(0, 0, -d.far / 2) end
			return nil
		end)
	end
	function begin.aim(d) Creatures.play(d.model, "aim") T.sound("ui", 0.5) end
	function land.aim(q, d)
		local up = V(0, 4.4, 0)
		for i, w in { 2.6, 1.1 } do
			local p = fxPart({ Size = V(w, w, (q.b - q.a).Magnitude), Color = i == 1 and "8A3AF0" or "F4ECFF", Material = "Neon", Transparency = i == 1 and 0.35 or 0, CFrame = CFrame.lookAt((q.a + q.b) / 2 + up, q.b + up) })
			tween(p, 0.3, { Size = V(0.05, 0.05, p.Size.Z), Transparency = 1 })
			Debris:AddItem(p, 0.32)
		end
		T.flash(q.a + up + (q.b - q.a).Unit * 5, "E8D0FF", 5)
		Ink.dust(q.b, 5, 1, 4)
		Strife.sound("thunder", 0.5, 1.5) Strife.sound("shot", 0.5, 0.7)
		Creatures.play(d.model, "kick")
		shake(0.35, 0.2)
	end
	function begin.storm(d, _, root) Creatures.play(d.model, "call") shout(root, 9, "ALL HANDS OFF DECK", "C050E0", 2.8, 1.3) Strife.sound("thunder", 0.4, 0.6) end
	local struck = 0
	function land.storm(q)
		jag(q.p + V(math.random(-8, 8), 58, math.random(-8, 8)), q.p, "E8C8FF", 0.9)
		T.flash(q.p + V(0, 1, 0), "C89AFF", 7)
		Ink.dust(q.p, 4, 0.9, 3)
		if os.clock() - struck > 0.08 then struck = os.clock() Strife.sound("lightning", 0.5, 0.9) shake(0.3, 0.15) end
	end

	------------------------------------------------------------------ Redglare
	function land.lunge(q)
		Ink.cut(q.a + V(0, 3.4, 0), q.b + V(0, 3, 0), 2)
		Ink.dust(q.b, 4, 0.9, 3)
		Strife.sound("lunge", 0.6, 1.1)
	end
	function begin.dragon(d, _, root) Creatures.play(d.model, "point") shout(root, 8.5, "OBJECTION", "20D0D0", 3.2, 1.2) Strife.sound("bass", 0.7, 0.5) end
	function land.dragon_soon(q, d, _, wait, s) -- her shadow, and then her
		local way, len = CFrame.lookAt(q.a, q.b), (q.b - q.a).Magnitude
		local shade = keep(s, fxPart({ Size = V(q.w * 0.9, 0.06, 26), Color = "000000", Material = "SmoothPlastic", Transparency = 1, CFrame = way * CF(0, 0.16, 20) }))
		task.delay(math.max(wait - 0.75, 0), function()
			if s.off and (q.at or 0) == 0 or not d.model.Parent then return end
			local built = dragon()
			local move, clear
			if built then move, clear = copy(built) end
			if shade.Parent then shade.Transparency = 0.45 end
			Strife.sound("whoosh", 0.7, 0.5)
			each(1.3, function(k)
				local z = 40 - (len + 110) * k
				if shade.Parent then shade.CFrame = way * CF(0, 0.16, z) end
				if move then move(way * CF(0, 24 + math.sin(k * 9) * 1.5, z) * A(0, 0, math.sin(k * 5) * 0.12)) end
			end, clear)
		end)
	end
	function land.dragon(q) -- fire, all the way down it
		local way, len = CFrame.lookAt(q.a, q.b), (q.b - q.a).Magnitude
		for i = 0, 11 do
			task.delay(i * 0.018, function()
				for s = -1, 1 do
					local h = 9 + math.random() * 7
					local p = fxPart({ Size = V(q.w * 0.3, 1, len / 13), Color = (i + s) % 3 == 0 and "20E0D8" or (i + s) % 3 == 1 and "FF2A1A" or "FFF2E8", Material = "Neon", Transparency = 0.15, CFrame = way * CF(s * q.w * 0.3, 0.5, -len * (i + 0.5) / 12) * A(0, 0, s * 0.1) })
					tween(p, 0.22, { Size = V(q.w * 0.34, h, len / 12), CFrame = p.CFrame * CF(0, h / 2, 0) })
					task.delay(0.24, tween, p, 0.35, { Size = V(0.3, h * 1.3, 0.3), Transparency = 1 })
					Debris:AddItem(p, 0.62)
				end
			end)
		end
		T.sound("slam", 0.6) Strife.sound("thunder", 0.4, 1.2)
		shake(0.6, 0.4)
	end

	------------------------------------------------------------------ Darkleer
	function begin.volley(d) Creatures.play(d.model, "draw") Strife.sound("spring", 0.4, 0.5) end
	function land.volley(q, d, i)
		local up = V(0, 4, 0)
		runner(ARROW, 1, q.a + up, q.b + up, 0.24, 0)
		if i == 1 then Strife.sound("lunge", 0.7, 0.8) Creatures.play(d.model, "loose") shake(0.2, 0.12) end
	end
	function begin.roof(d, _, root) Creatures.play(d.model, "pound") shout(root, 9, "DO EXCUSE ME", "A8B4E8", 2.6, 1.1) T.sound("slam", 0.7) shake(0.7, 0.4) end
	function land.roof_soon(q, _, i, wait, s)
		local p = keep(s, fxPart({ Size = V(q.r, q.r * 1.1, q.r), Color = i % 2 == 0 and "2A2C3C" or "1C1E2C", Material = "Slate", CFrame = CF(q.p + V(0, 54, 0)) * A(i, i * 2, 0) }))
		task.delay(math.max(wait - 0.45, 0), function()
			if p.Parent then tween(p, 0.45, { CFrame = CF(q.p + V(0, 1.5, 0)) * A(i + 1, i * 2, 0.6) }, Enum.EasingStyle.Linear) end
			task.delay(0.47, function() p:Destroy() end)
		end)
	end
	function land.roof(q)
		Ink.dust(q.p, 5, 1.3, 5)
		for i = 1, 4 do
			local a = i * 1.7
			local p = fxPart({ Size = V(1.4, 1.2, 1.5), Color = "2A2C3C", Material = "Slate", CFrame = CF(q.p + V(0, 1, 0)) })
			tween(p, 0.5, { CFrame = CF(q.p + V(math.cos(a) * 5, 0.5, math.sin(a) * 5)) * A(a, a, 0), Transparency = 1 })
			Debris:AddItem(p, 0.52)
		end
		T.sound("slam", 0.35)
		shake(0.25, 0.15)
	end
	function begin.last(d, s, root)
		Creatures.play(d.model, "last")
		T.shout(root, 8.5, "...", "A8B4E8", 3, 2.4)
		local p = keep(s, fxPart({ Size = V(0.14, 0.14, 60), Color = "4A6AF0", Material = "Neon", Transparency = 0.4, CFrame = root.CFrame }))
		each(d.warn, function(_, t)
			if not s.live or not root.Parent then return false end
			p.CFrame = root.CFrame * CF(math.sin(t * 13) * 0.12, 0.6 + math.sin(t * 17) * 0.08, 0) * A(math.sin(t * 11) * 0.006, math.sin(t * 15) * 0.006, 0) * CF(0, 0, -30) -- his hands shake
			return nil
		end, s.stop)
	end
	function begin.loosed(d, s, root)
		local a = root.Position
		runner(ARROW, 1, a, a + root.CFrame.LookVector * 40 + V(0, 34, 0), 0.4, 0)
		Creatures.play(d.model, "loose")
		T.shout(root, 8.5, "SO BE IT", "A8B4E8", 2.8, 1.6)
		s.stop()
	end

	------------------------------------------------------------------ the Grand Highblood
	function begin.honk(d, s, root)
		Creatures.windup(d.model, d.warn)
		if d.i == 1 then Ink.ring(d.pos, 8, d.warn) end
		task.delay(d.warn, function()
			if s.off or not root.Parent then return end
			T.pulse(d.pos, d.speed, d.reach, d.i % 2 == 0 and "5A1AA0" or "8A3AF0")
			shout(root, 13 + d.i, d.i % 2 == 0 and "honk" or "HONK", "C89AFF", d.i % 2 == 0 and 3 or 4.4, 0.7)
			Audio.play("honk" .. (d.i - 1) % 3 + 1, 0.9)
			T.sound("slam", 0.5)
			shake(0.5, 0.25)
		end)
	end
	local dark -- the colour the world goes
	function begin.terror(d, s, root)
		if not dark then dark = S.new("ColorCorrectionEffect", { Name = "Voodoos", Enabled = true, Parent = Lighting }) end
		dark.TintColor, dark.Brightness, dark.Saturation = Color3.new(1, 1, 1), 0, 0
		tween(dark, 0.4, { TintColor = S.hex("B98AFF"), Brightness = -0.12, Saturation = -0.5 })
		task.delay(d.warn, tween, dark, 0.5, { TintColor = Color3.new(1, 1, 1), Brightness = 0, Saturation = 0 })
		Strife.sound("bass", 0.9, 0.4)
		Creatures.play(d.model, "still")
		for i, p in d.spots do
			Ink.smoke(p + V(0, 4, 0), 5)
			if i == d.real then continue end
			local him = Creatures.built("highblood", 1) and U.new("highblood", 1)
			local at = CFrame.lookAt(p, V(d.pos.X, p.Y, d.pos.Z))
			local over
			if him then
				him:PivotTo(at)
				him.Parent = workspace
				for _, q in him:GetDescendants() do if q:IsA("BasePart") then q.CanCollide, q.CanQuery, q.CanTouch = false, false, false end end
				U.play(him, "laugh")
				over = him.PrimaryPart
				keep(s, him)
			else over = keep(s, fxPart({ Size = V(5, 14, 5), Color = "14002A", CFrame = at * CF(0, 7, 0) })) end
			for k = 0, 2 do task.delay(0.3 + k * 1.05 + i * 0.13, function() if s.live and over.Parent then shout(over, 15 + k % 2, k % 2 == 0 and "HA HA HA" or "ha ha", "C89AFF", 3.8, 0.9) Audio.play("honk" .. k % 3 + 1, 0.4) end end) end
		end
		task.delay(0.6, function() if s.live and root.Parent then shout(root, 14, "...", "FFFFFF", 3, d.warn - 0.9) end end)
		task.delay(d.warn, function()
			if not s.live then return end
			for i, p in d.spots do if i ~= d.real then Ink.hit(p + V(0, 5, 0), 9) Ink.dust(p, 6, 1.4, 6) end end
			T.sound("slam", 0.8) shake(0.8, 0.4)
			s.stop()
			Creatures.play(d.model, "rest")
		end)
	end

	------------------------------------------------------------------ the Summoner
	function begin.herd(d, _, root)
		Creatures.play(d.model, "call")
		if d.pass == 1 then shout(root, 9.5, "WITH ME", "FF9A30", 3.4, 1.3) end
		Strife.sound("bass", 0.8, 0.5)
		each(d.warn, function(k) if k > 0.4 then shake(0.05, 0.05) end end)
	end
	function land.herd(q, _, i)
		for k = 0, 2 do task.delay(k * 0.13 + i % 3 * 0.03, runner, BEAST, 1.25, q.a, q.b, 0.62, 0, 16) end
		Ink.dust(q.a, 4, 1.4, 4)
		task.delay(0.3, Ink.dust, q.a:Lerp(q.b, 0.5), 5, 1.4, 5)
		if i == 1 then T.sound("slam", 0.7) Strife.sound("collide", 0.6, 0.6) shake(0.8, 0.6) end
	end
	function begin.dive(d, _, root)
		Creatures.play(d.model, "dive")
		Strife.sound("whoosh", 0.7, 0.8)
		Ink.dust(T.feet(root), 6, 1.2, 5)
	end
	function land.dive_soon(q, d, _, _, s) -- nothing to see of him but this
		local p = keep(s, T.disc(q.p + V(0, 0.1, 0), 0.6, "0A0402", 0.35))
		tween(p, d.warn, { Size = V(0.1, q.r * 1.6, q.r * 1.6) }, Enum.EasingStyle.Quad)
	end
	function land.dive(q) T.boom(q.p, q.r) Strife.sound("collide", 0.7, 0.8) end

	------------------------------------------------------------------ the Condesce
	function begin.beams(d, s, root)
		Creatures.play(d.model, "present")
		shout(root, 12, "HELMSMAN", "FF3E9A", 3, 1.3)
		local list = {}
		for i, c in { "FF1A1A", "2A3AFF" } do
			local half = i == 1 and 0 or math.pi
			local p = keep(s, fxPart({ Size = V(0.3, 0.3, d.room), Color = c, Material = "Neon", Transparency = 0.5 }))
			local drop = keep(s, fxPart({ Size = V(24, 0.5, 0.5), Color = c, Material = "Neon", Transparency = 0.4, Shape = Enum.PartType.Cylinder, CFrame = CF(d.floor + V(i == 1 and -0.7 or 0.7, 14, 0)) * A(0, 0, math.pi / 2) }))
			list[i] = { p = p, half = half, drop = drop }
		end
		local lit = false
		each(d.warn + d.dur, function(_, t)
			if not s.live or not d.model.Parent then return false end
			local run = math.max(t - d.warn, 0)
			local a = d.a + d.spin * run
			if run > 0 and not lit then
				lit = true
				for _, q in list do q.p.Transparency, q.drop.Transparency = 0.1, 0.1 end
				Strife.sound("lightning", 0.6, 0.7) shake(0.5, 0.3)
			end
			local w = lit and 2.2 + math.sin(t * 40) * 0.25 or 0.3
			for _, q in list do
				local dir = V(math.cos(a + q.half), 0, math.sin(a + q.half))
				q.p.Size = V(w, w, d.room)
				q.p.CFrame = CFrame.lookAlong(d.floor + dir * d.room / 2 + V(0, 1.3, 0), dir)
			end
			return nil
		end, s.stop)
	end

	------------------------------------------------------------------ being caught by one of the quiet ones
	function out.pagehit(d)
		if d.player ~= me then return end
		screen(d.act == "gaze" and "2A9AE0" or "2B0057", 0.15, 0.7)
		Strife.sound("glass", 0.6, 0.6)
		shake(0.7, 0.4)
	end

	------------------------------------------------------------------ into a page and out of it, and somebody new in the archive
	function out.pageopen(d)
		if d.player ~= me then return end
		screen("E6E0CC", 0, 1.1)
		Audio.play("tear", 0.8)
		local a = An.list[d.id]
		task.delay(0.4, T.FX.ui.title, a.name:upper(), a.role, a.glow, 2.6)
	end
	function out.pageend(d)
		for _, s in table.clone(on) do s.off = true s.stop() end
		if d.mercy and d.model then Creatures.play(d.model, "rest") end -- he lowers the bow
		if me:GetAttribute("Zone") ~= d.zone then return end
		task.delay(1.4, function()
			Audio.play("impact", 0.7)
			T.FX.ui.title(d.title, An.list[d.id].short, An.list[d.id].glow, 4.5)
		end)
	end
	function out.ancestor(d)
		local a = An.list[d.id]
		screen("2ED73A", 0.6, 0.6)
		Audio.play("portal", 0.6)
		T.FX.ui.title(a.name:upper(), "Discovered · " .. a.role, a.glow, 4)
	end
	return out
end
