--[[ Small drawing helpers the roster's kit files share (KitsTrolls, KitsAncestors, KitsGuardians): built on top of
  client/Kits' own tools, which each file is handed as T. ]]

local S = require(script.Parent.Style)

return function(T)
	local V, CF, A, hex, bit, fadeOut, hoop, every, mine = T.V, T.CF, T.A, T.hex, T.bit, T.fadeOut, T.hoop, T.every, T.mine
	local Debris = game:GetService("Debris")
	local H = {}
	function H.api() return T.api() end
	function H.feetOf(root) return root.Position + V(0, T.FEET + 0.15, 0) end
	function H.glint(pos, size, color, dur, delay)
		task.delay(delay or 0, function()
			for i = 0, 1 do
				local b = bit(V(size * 0.12, size, 0.05), CFrame.lookAt(pos, workspace.CurrentCamera.CFrame.Position) * A(0, 0, i * math.pi / 2), hex(color), 0.05)
				T.tw(b, dur * 0.3, { Size = V(size * 0.12, size * 1.6, 0.05) })
				task.delay(dur * 0.3, fadeOut, b, dur * 0.7, { Size = V(0.02, size * 0.2, 0.05) })
			end
		end)
	end
	function H.ring(at, r0, r1, color, w, dur, alpha)
		local h = hoop(CF(at), r0, color, w, alpha or 0.1)
		every(dur, function(t) h:set(CF(at), r0 + (r1 - r0) * T.ease(t / dur)) end, function() h:fade(0.2) end)
	end
	function H.letter(at, text, color, size, dur, rot) -- a word lettered in the air, comic style, that pops in
		local p = bit(V(0.2, 0.2, 0.2), CF(at), hex(color), 1)
		local g = Instance.new("BillboardGui")
		g.Size, g.LightInfluence, g.Adornee, g.Parent = UDim2.new(size, 0, size * 0.55, 0), 0, p, p
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Size, t.Text, t.TextScaled, t.FontFace = 1, UDim2.fromScale(1, 1), text, true, S.COMIC
		t.TextColor3, t.Rotation, t.Parent = hex(color), rot or 0, g
		local st = Instance.new("UIStroke")
		st.Color, st.Thickness, st.Parent = Color3.new(0, 0, 0), 3, t
		local sc = Instance.new("UIScale")
		sc.Scale, sc.Parent = 1.8, t
		T.tw(sc, 0.14, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(dur, function() T.tw(t, 0.2, { TextTransparency = 1 }) T.tw(st, 0.2, { Transparency = 1 }) end)
		Debris:AddItem(p, dur + 0.25)
	end
	function H.filmUlt(root, DUR, o, pts, looks, fov)
		if mine(root.Parent) then
			local P0, L0 = {}, {}
			for i, p in pts do P0[i] = o * p end
			for i, l in looks do L0[i] = o * l end
			T.film(root, DUR, function(k) return T.shot(nil, T.ease(k), P0, L0), fov or 70, 8 end)
		end
	end
	function H.ink(a, b, color, w, dur, delay) -- a dark stroke: beams glow by default, and black that glows draws nothing
		task.delay(delay or 0, function()
			local a0, a1 = T.att(CF(a)), T.att(CF(b))
			local bm = T.beam(a0, a1, color, w, 0, 1, true)
			T.tw(bm, dur, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(bm, dur) Debris:AddItem(a0, dur) Debris:AddItem(a1, dur)
		end)
	end
	function H.ball(at, s, color, alpha, mat)
		return T.api().part({ Shape = Enum.PartType.Ball, Size = V(s, s, s), CFrame = CF(at), Color = hex(color), Material = mat or "Neon", Transparency = alpha or 0, Parent = T.folder })
	end
	-- A weapon off its owner's hand: H.hold hides or shows the one they carry, H.copy makes the one that flies (pivot at the
	-- grip, looking down the shaft) and says how far it is to the tip.
	function H.hold(char, shown)
		local w = char:FindFirstChild("Weapon")
		for _, p in w and w:GetDescendants() or {} do if p:IsA("BasePart") then p.LocalTransparencyModifier = shown and 0 or 1 end end
	end
	function H.copy(char, scale)
		local w, right = char:FindFirstChild("Weapon"), char:FindFirstChild("RightHand")
		if not (w and right) then return end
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
		copy.WorldPivot = CFrame.lookAt(right.Position, tip)
		copy:ScaleTo(scale)
		copy.Parent = T.folder
		return copy, far * scale
	end
	return H
end
