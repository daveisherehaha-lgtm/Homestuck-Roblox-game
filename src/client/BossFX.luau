--[[ What the ground does in the second half of a boss fight (shared/Bosses, server/BossFights): the Battlefield losing its edge, arms turning on the floor,
a wave across it. Drawn where the server measures, from the moment it says so. Given back to client/FX as { [message] = handler }. T: FX's own tools. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Strife = require(script.Parent.Strife)

local me = Players.LocalPlayer
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles

return function(T)
	local fxPart, tween, shout, rootOf, shake = T.fxPart, T.tween, T.shout, T.rootOf, T.shake
	local hot = {} -- the line round what is left of the board
	local out, on = {}, {} -- on[model] = { parts }: what lies about until the fight is over
	local function keep(model, p) on[model] = on[model] or {} table.insert(on[model], p) return p end
	local function each(dur, fn, done)
		local t0, conn = os.clock(), nil
		conn = RunService.PreRender:Connect(function()
			local s = os.clock() - t0
			if s >= dur or fn(s) == false then conn:Disconnect() done() end
		end)
	end

	-- A ring of the board's squares: they shake and redden, and then they are a hole with a hot edge.
	function out.rim(d)
		if me:GetAttribute("Run") ~= d.run then return end
		local n, squares = 6 - d.ring, {} -- the ring's place, counted from the middle: 5, 4, 3
		for i = -n - 1, n do
			for j = -n - 1, n do
				if i ~= -n - 1 and i ~= n and j ~= -n - 1 and j ~= n then continue end
				local at = d.floor + V((i + 0.5) * d.tile, 0, (j + 0.5) * d.tile)
				local p = keep(d.model, fxPart({ Size = V(d.tile - 0.3, 0.12, d.tile - 0.3), Color = "B01018", Material = "SmoothPlastic", Transparency = 0.9, CFrame = CF(at + V(0, 0.08, 0)) }))
				tween(p, d.dur, { Transparency = 0.25 }, Enum.EasingStyle.Linear)
				table.insert(squares, { p, at, (i + j) % 2 == 0 })
			end
		end
		local root = rootOf(d.model)
		if root then shout(root, 14, "THE EDGE IS GOING!", "FF5A5A", 4, d.dur) end
		T.sound("ui", 0.6)
		task.delay(d.dur, function()
			if not on[d.model] then return end
			T.sound("slam", 0.8)
			Strife.sound("thunder", 0.5, 0.6)
			shake(0.8, 0.6)
			for _, q in squares do
				q[1].Color, q[1].Transparency = B.hex(q[3] and "07060C" or "100C16"), 0
				local slab = fxPart({ Size = V(d.tile - 0.6, 3, d.tile - 0.6), Color = q[3] and "262434" or "DCDAE4", Material = "Marble", CFrame = CF(q[2] - V(0, 1.4, 0)) }) -- the square itself, on its way down
				tween(slab, 0.9 + math.random() * 0.5, { CFrame = CF(q[2] - V(0, 26, 0)) * A(math.random() - 0.5, 0, math.random() - 0.5), Transparency = 1 }, Enum.EasingStyle.Quad)
				task.delay(1.5, slab.Destroy, slab)
			end
			for _, p in hot do p:Destroy() end
			table.clear(hot)
			for k = 0, 3 do -- the hot line you must not be past
				hot[k + 1] = keep(d.model, fxPart({ Size = V(d.left * 2 + 0.8, 0.3, 0.8), Color = "FF3A2A", Material = "Neon", CFrame = CF(d.floor) * A(0, k * math.pi / 2, 0) * CF(0, 0.2, d.left) }))
			end
		end)
	end

	-- Two arms on one pin. They come up out of the floor while they are only a warning, and then they go round.
	function out.hands(d)
		local root = rootOf(d.model)
		if not root or (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 260 then return end
		shout(root, 9, "JUMP THE HANDS", "E8E4F0", 3.6, d.warn)
		local parts = {}
		local function add(p, off) table.insert(parts, { p, off, p.Size }) return p end
		add(fxPart({ Shape = Enum.PartType.Cylinder, Size = V(0.8, 7, 7), Color = "17161E", Material = "SmoothPlastic", CFrame = CF(d.pos) }), CF(0, 0.4, 0) * A(0, 0, math.pi / 2))
		add(fxPart({ Shape = Enum.PartType.Cylinder, Size = V(1, 4, 4), Color = d.color, Material = "Neon", CFrame = CF(d.pos) }), CF(0, 0.5, 0) * A(0, 0, math.pi / 2))
		for _, s in { 1, -1 } do
			local long = s == 1 and d.reach or d.reach
			add(fxPart({ Size = V(long - 4, 1.5, d.wide), Color = "17161E", Material = "SmoothPlastic", CFrame = CF(d.pos) }), CF(s * (long + 4) / 2, 0.9, 0))
			add(fxPart({ Size = V(long - 5, 0.5, d.wide + 0.5), Color = d.color, Material = "Neon", CFrame = CF(d.pos) }), CF(s * (long + 4) / 2, 0.55, 0))
			add(fxPart({ Size = V(4.2, 1.5, 4.2), Color = d.color, Material = "Neon", CFrame = CF(d.pos) }), CF(s * long, 0.8, 0) * A(0, math.pi / 4, 0)) -- the point
		end
		local beat = 0
		each(d.warn + d.dur, function(s)
			if not root.Parent then return false end
			local up = math.min(s / d.warn, 1)
			local pose = CF(d.pos) * CF(0, (up - 1) * 1.9, 0) * A(0, -(d.turn + d.spin * math.max(s - d.warn, 0)), 0)
			for _, q in parts do q[1].CFrame = pose * q[2] end
			if s > d.warn and s - beat > 0.5 then beat = s T.sound("ui", 0.25) end
		end, function()
			for _, q in parts do tween(q[1], 0.3, { CFrame = q[1].CFrame - V(0, 2.5, 0), Transparency = 1 }) task.delay(0.35, q[1].Destroy, q[1]) end
		end)
	end

	-- The wave: a long crest with a foam edge, and a line on the floor on the side it will come from.
	function out.tide(d)
		if (d.from + d.dir * d.half - workspace.CurrentCamera.CFrame.Position).Magnitude > 260 then return end
		local root = rootOf(d.model)
		if root then shout(root, 9, "JUMP THE WAVE", "FFD6EE", 3.6, d.warn) end
		local wide = d.half * 2
		local cf = CFrame.lookAlong(d.from, d.dir)
		local line = fxPart({ Size = V(wide, 0.2, 3), Color = d.color, Material = "Neon", Transparency = 0.3, CFrame = cf * CF(0, 0.15, 0) })
		local arrows = {}
		for i = -4, 4 do table.insert(arrows, fxPart({ Size = V(1, 0.15, 10), Color = d.color, Material = "Neon", Transparency = 0.45, CFrame = cf * CF(i * wide / 9, 0.12, -7) })) end
		local parts = {}
		for i = 0, 17 do -- the crest in pieces, so that it isn't a ruler
			local w = wide / 18
			local x, h = -d.half + (i + 0.5) * w, 2.4 + 0.5 * math.sin(i * 1.9)
			table.insert(parts, { fxPart({ Size = V(w + 0.1, h, 1.8), Color = d.color, Material = "SmoothPlastic", CFrame = cf }), CF(x, h / 2 - 0.2, 0) * A(-0.35, 0, 0), i })
			table.insert(parts, { fxPart({ Size = V(w + 0.1, 0.5, 1.2), Color = "FFF4FB", Material = "SmoothPlastic", CFrame = cf }), CF(x, h - 0.1, -0.5) * A(-0.5, 0, 0), i })
			table.insert(parts, { fxPart({ Size = V(w + 0.1, 0.8, 4), Color = d.color, Material = "SmoothPlastic", Transparency = 0.35, CFrame = cf }), CF(x, 0.3, 2.4), i })
		end
		each(d.warn + wide / d.speed, function(s)
			local go = math.max(s - d.warn, 0) * d.speed
			local up = math.min(s / d.warn, 1)
			for _, q in parts do q[1].CFrame = cf * CF(0, (up - 1) * 3 + 0.25 * math.sin(s * 7 + q[3]), -go) * q[2] end
			if s > d.warn and line.Parent then
				line:Destroy()
				for _, a in arrows do a:Destroy() end
				Strife.sound("whoosh", 0.7, 0.7)
			end
		end, function()
			line:Destroy()
			for _, a in arrows do a:Destroy() end
			for _, q in parts do tween(q[1], 0.3, { CFrame = q[1].CFrame - V(0, 3.5, 0), Transparency = 1 }) task.delay(0.35, q[1].Destroy, q[1]) end
		end)
	end

	-- An audience with a Denizen (server/Audience).
	local AUD = {}
	function AUD.verse(d) T.FX.ui.title("VERSE " .. d.n .. " OF " .. d.of, "GO AND GET WHAT HE SAYS · " .. d.words .. " WORDS", d.color, 2.4) T.sound("slam", 0.3) Strife.sound("thunder", 0.5, 0.55) end
	function AUD.breath(d)
		local a, hot = math.pi * 2 / d.n, {}
		for i = 1, d.n do
			if d.safe[i] then continue end
			local cf = CF(d.at) * A(0, -(i - 0.5) * a, 0) -- wedge 1 begins straight ahead of him and they go round to his left: as server/Audience counts them
			for k = 0, 3 do -- a wedge in four steps. Red, but not on a red floor
				local r0, r1 = d.near + (d.reach - d.near) * k / 4, d.near + (d.reach - d.near) * (k + 1) / 4
				local wide = 2 * math.tan(a / 2) * (r0 + r1) / 2 - 0.8
				local p = fxPart({ Size = V(wide, 0.1, r1 - r0), Color = d.id == "yaldabaoth" and "FFF4D0" or "C01018", Material = "SmoothPlastic", Transparency = 0.92, CFrame = cf * CF(0, 0.12, -(r0 + r1) / 2) })
				tween(p, d.warn, { Transparency = 0.35 }, Enum.EasingStyle.Linear)
				table.insert(hot, { p, cf, r0, r1, wide, k })
			end
		end
		T.sound("ui", 0.5)
		task.delay(d.warn, function()
			Strife.sound("whoosh", 0.8, 0.5)
			shake(0.5, 0.4)
			for _, h in hot do
				h[1]:Destroy()
				task.delay(h[6] * 0.05, function() -- the near end first
					for s = -1, 1 do
						local gust = fxPart({ Size = V(h[5] / 4, 1.2 + math.random() * 2, h[4] - h[3]), Color = s == 0 and "F4FFF6" or d.color, Material = "Neon", Transparency = 0.25,
							CFrame = h[2] * CF(s * h[5] / 3, 1.4, -(h[3] + h[4]) / 2) })
						tween(gust, 0.4, { Size = V(0.2, 0.2, h[4] - h[3]), CFrame = gust.CFrame * CF(0, 2.5, -14), Transparency = 1 })
						task.delay(0.45, gust.Destroy, gust)
					end
				end)
			end
		end)
	end
	function AUD.stamp(d)
		local p = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(0.2, 60, 60), Color = d.color, Material = "Neon", Transparency = 0.6, CFrame = CF(d.at + V(0, 0.15, 0)) * A(0, 0, math.pi / 2) })
		tween(p, d.warn, { Size = V(0.2, 88, 88), Transparency = 0.2 }, Enum.EasingStyle.Linear)
		task.delay(d.warn, function()
			p:Destroy()
			T.pulse(d.at, d.speed, d.reach, d.color)
			T.sound("slam", 0.8)
			shake(0.7, 0.4)
		end)
	end
	function out.audience(d) if AUD[d.k] then AUD[d.k](d) end end

	function out.groundoff(d) -- the fight is over: the board grows back
		for _, p in on[d.model] or {} do
			tween(p, 0.8, { Transparency = 1 })
			task.delay(0.85, p.Destroy, p)
		end
		on[d.model] = nil
	end
	return out
end
