--[[ Character transformation cinematics: one hand-built sequence per character, plus a God Tier ascension prelude.
Shape of every sequence (timings shared with the server in Characters.TRANSFORM):
  intro (aspect build-up, character-specific movement and camera) -> COVER at the reveal (the server swaps the outfit
  under it) -> payoff with the new weapon -> final showcase pose and a "==> BE DAVE." title card.
Everyone nearby sees the world effects and poses; only the transforming player gets the camera, screen grading and title.
Sounds are Roblox's own library uploads (creator: Roblox) and the engine's built-in sounds; no other audio is used.
shortcut: choreography is procedural (pose offsets + effects), not authored animation; swap in uploaded animations when you have them. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Poses = require(script.Parent.Poses)

local T = {}
local player = Players.LocalPlayer
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local hex = B.hex
local WHITE, INK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local GodTiers = require(script.Parent.GodTiers)
local GT_PRE = GodTiers.PRE
local active = false -- the local player's own cinematic owns the camera -- seconds the God Tier prelude adds before a character's own sequence

local SND = {
	whoosh = "rbxassetid://12222095", swoosh = "rbxassetid://12222200", slash = "rbxassetid://12222216", lunge = "rbxassetid://12222208",
	unsheath = "rbxassetid://12222225", thunder = "rbxassetid://12222030", lightning = "rbxassetid://12222019", glass = "rbxassetid://12222005",
	flashbulb = "rbxassetid://12221996", ping = "rbxassetid://12221990", bass = "rbxassetid://12221944", collide = "rbxassetid://12221984",
	hit = "rbxassetid://12222046", kerplunk = "rbxassetid://12222054", snap = "rbxassetid://12222140", tick = "rbxassetid://12222183",
	spring = "rbxassetid://12222124", shot = "rbxassetid://12222084", victory = "rbxassetid://12222253",
	boom = "rbxasset://sounds/impact_explosion_03.mp3", splash = "rbxasset://sounds/impact_water.mp3", land = "rbxasset://sounds/action_jump_land.mp3",
}

local folder = Instance.new("Folder")
folder.Name = "HSTransform"
folder.Parent = workspace

local cc = Instance.new("ColorCorrectionEffect")
cc.Name, cc.Enabled, cc.Parent = "HS_TransformGrade", false, Lighting
local blur = Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Enabled, blur.Parent = "HS_TransformBlur", 0, false, Lighting

local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function smooth(k) return k * k * (3 - 2 * k) end
local function anim(dur, fn, onEnd) -- per-frame driver; fn(k) with k 0..1
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 then
			conn:Disconnect()
			fn(1)
			if onEnd then onEnd() end
			return
		end
		fn(k)
	end)
end
local function part(props, life)
	local p = B.part({ Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = props.Material or "Neon",
		Size = props.Size or V(1, 1, 1), Color = props.Color or WHITE, Transparency = props.Transparency or 0, Shape = props.Shape, CFrame = props.CFrame or CF(),
		Parent = folder })
	Debris:AddItem(p, life or 4)
	return p
end

------------------------------------------------------------------ the context every sequence draws with
local function context(d)
	local char = d.char
	local root = char:FindFirstChild("HumanoidRootPart")
	local c = Characters.list[d.id]
	local x = { char = char, root = root, id = d.id, c = c, col = hex(c.color), mine = char == player.Character, gt = d.form == "GT", alive = true }
	local _, yaw = root.CFrame:ToOrientation()
	local rot = A(0, yaw, 0)
	function x.origin() return CF(root.Position) * rot end -- follows the root (God Tier rises) but never turns
	function x.w(v) return x.origin() * v end -- local offset -> world point (forward is -Z)
	x.shift = 0
	function x.at(t, fn) task.delay(t + x.shift, function() if x.alive and char.Parent then fn() end end) end
	function x.pose(name, dur, hold) Poses.play(char, name, dur, hold) end
	function x.snd(name, vol, speed, life)
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.PlaybackSpeed, s.SoundGroup = SND[name], vol or 0.5, speed or 1, require(script.Parent.Audio).group
		s.RollOffMinDistance, s.RollOffMaxDistance = 12, 120
		s.Parent = root
		s:Play()
		Debris:AddItem(s, life or 3)
		if life then task.delay(life - 0.3, function() tween(s, 0.3, { Volume = 0 }) end) end
	end
	function x.ring(r, color, dur, y, thick)
		local p = part({ Shape = Enum.PartType.Cylinder, Size = V(thick or 0.25, 1, 1), Color = color, Transparency = 0.1,
			CFrame = x.origin() * CF(0, (y or -2.9), 0) * A(0, 0, math.pi / 2) }, (dur or 0.6) + 0.1)
		tween(p, dur or 0.6, { Size = V(thick or 0.25, r * 2, r * 2), Transparency = 1 })
	end
	function x.flash(size, color, dur, off)
		local p = part({ Shape = Enum.PartType.Ball, Size = V(1, 1, 1), Color = color, CFrame = CF(x.w(off or V(0, 0.5, 0))) }, (dur or 0.35) + 0.1)
		tween(p, dur or 0.35, { Size = V(size, size, size), Transparency = 1 })
	end
	function x.swirl(o) -- n streaks orbiting and climbing: wind, water, ribbons, leaves
		local streaks = {}
		for i = 1, o.n do
			streaks[i] = { p = part({ Size = o.size or V(0.12, 0.12, 2.4), Color = o.color, Transparency = o.alpha or 0.15, Material = o.material }, o.dur + 0.2),
				a = i / o.n * math.pi * 2, h = (i % 5) / 5, r = o.r * (0.75 + (i % 3) * 0.15) }
		end
		anim(o.dur, function(k)
			local fade = k < 0.15 and k / 0.15 or (k > 0.8 and (1 - k) / 0.2 or 1)
			for _, s in streaks do
				local a = s.a + k * (o.speed or 4) * math.pi * 2
				local h = ((s.h + k * (o.rise or 0.6)) % 1) * o.h - 2.8
				local r = s.r * (o.tighten and (1 - k * 0.6) or 1)
				s.p.CFrame = x.origin() * CF(math.cos(a) * r, h, math.sin(a) * r) * A(0, -a, 0)
				s.p.Transparency = 1 - (1 - (o.alpha or 0.15)) * fade
			end
		end)
	end
	function x.after(offset, color, dur, turn) -- frozen afterimage of the character in its current pose
		local was = char.Archivable
		char.Archivable = true
		local m = char:Clone()
		char.Archivable = was
		if not m then return end
		for _, o in m:GetDescendants() do
			if o:IsA("Script") or o:IsA("LocalScript") or o:IsA("Clothing") or o:IsA("Decal") or o:IsA("BillboardGui") or o:IsA("SurfaceGui")
				or o:IsA("SurfaceAppearance") or o:IsA("Sound") or o:IsA("Light") then
				o:Destroy()
			elseif o:IsA("BasePart") then
				o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch, o.CastShadow = true, false, false, false, false
				o.Material, o.Color = Enum.Material.Neon, color
				if o:IsA("MeshPart") then o.TextureID = "" end
				o.Transparency = o.Name == "HumanoidRootPart" and 1 or 0.45
			end
		end
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
		m:PivotTo(x.origin() * CF(offset) * A(0, turn or 0, 0))
		m.Parent = folder
		for _, o in m:GetDescendants() do
			if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" then tween(o, dur, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
		end
		Debris:AddItem(m, dur + 0.1)
	end
	function x.cubes(o) -- orbiting blocks that grow and shrink: space, dice, debris
		local list = {}
		for i = 1, o.n do
			list[i] = { p = part({ Size = V(1, 1, 1) * (o.size or 0.8), Color = o.color, Material = o.material, Transparency = o.alpha or 0 }, o.dur + 0.2),
				a = i / o.n * math.pi * 2, y = ((i * 7) % 5) / 5 * (o.h or 4) - 1.5, s = 0.5 + (i % 3) * 0.4 }
		end
		anim(o.dur, function(k)
			for i, q in list do
				local a = q.a + k * (o.speed or 1.5) * math.pi * 2
				local r = o.r * (o.converge and (1 - smooth(k) * 0.85) or 1)
				local sc = (o.size or 0.8) * q.s * (1 + 0.6 * math.sin(k * 9 + i)) -- space: the sizes breathe
				q.p.Size = V(sc, sc, sc)
				q.p.CFrame = x.origin() * CF(math.cos(a) * r, q.y + math.sin(k * 6 + i) * 0.4, math.sin(a) * r) * A(k * 7 + i, k * 5, i)
				q.p.Transparency = k > 0.85 and (k - 0.85) / 0.15 or (o.alpha or 0)
			end
		end)
	end
	function x.shards(n, color, speed, size, dur, y, material)
		for i = 1, n do
			local dir = (CF() * A(0, i / n * math.pi * 2 + math.random() * 0.4, 0)).LookVector + V(0, 0.3 + math.random() * 0.7, 0)
			local p = part({ Size = V(1, 1, 1) * (size or 0.5) * (0.6 + math.random() * 0.8), Color = color, Material = material,
				CFrame = CF(x.w(V(0, y or 0, 0))) * A(math.random() * 6, math.random() * 6, 0) }, dur + 0.1)
			local start = p.CFrame
			anim(dur, function(k)
				p.CFrame = start + dir * speed * k * (1 - k * 0.4) + V(0, -6 * k * k, 0)
				p.Transparency = smooth(k)
			end)
		end
	end
	function x.beam(a, b, color, width, dur, grow) -- straight bar between two local points
		local pa, pb = x.w(a), x.w(b)
		local len = (pb - pa).Magnitude
		local p = part({ Size = V(width, width, grow and 0.1 or len), Color = color, CFrame = CF((pa + pb) / 2, pb) }, dur + 0.1)
		if grow then
			anim(math.min(0.15, dur), function(k)
				p.Size = V(width, width, len * k)
				p.CFrame = CF(pa, pb) * CF(0, 0, -len * k / 2)
			end)
		end
		tween(p, dur, { Transparency = 1, Size = V(width * 0.1, width * 0.1, len) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	function x.slash(angle, color, len, dur, y, z) -- a flat blade-light across the body
		local p = part({ Size = V(len, 0.08, 0.5), Color = color,
			CFrame = x.origin() * CF(0, y or 0.3, z or -1) * A(0, 0, math.rad(angle)) }, dur + 0.1)
		tween(p, dur, { Size = V(len * 1.25, 0.02, 0.05), Transparency = 1 })
	end
	function x.text(str, color, off, dur, size)
		local p = part({ Size = V(0.2, 0.2, 0.2), Transparency = 1, CFrame = CF(x.w(off)) }, dur + 0.1)
		local bb = Instance.new("BillboardGui")
		bb.Size, bb.AlwaysOnTop, bb.LightInfluence = UDim2.fromOffset(260, 60), false, 0
		bb.Parent = p
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency, l.Text, l.TextColor3 = UDim2.fromScale(1, 1), 1, str, color
		l.FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Heavy)
		l.TextSize, l.TextStrokeTransparency, l.TextStrokeColor3 = size or 30, 0, color == WHITE and INK or WHITE
		l.Parent = bb
		tween(p, dur, { CFrame = p.CFrame + V(0, 1.5, 0) })
		task.delay(dur * 0.6, function() tween(l, dur * 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 }) end)
	end
	function x.motes(n, color, inward, r, dur, size) -- small lights streaming in (stolen light, life) or out
		for i = 1, n do
			local a, h = math.random() * math.pi * 2, math.random() * 5 - 2
			local far = V(math.cos(a) * r, h, math.sin(a) * r)
			local p = part({ Shape = Enum.PartType.Ball, Size = V(1, 1, 1) * (size or 0.3), Color = color }, dur + 0.2)
			local delay = math.random() * dur * 0.4
			anim(dur, function(k)
				local q = math.clamp((k * dur - delay) / (dur * 0.6), 0, 1)
				local e = smooth(q)
				p.CFrame = CF(x.w(inward and far:Lerp(V(0, 0.5, 0), e) or V(0, 0.5, 0):Lerp(far, e)))
				p.Transparency = q <= 0 and 1 or (q >= 1 and 1 or 0.1)
			end)
		end
	end
	function x.pillar(color, dur, width)
		local p = part({ Shape = Enum.PartType.Cylinder, Size = V(120, width or 6, width or 6), Color = color, Transparency = 0.35,
			CFrame = x.origin() * CF(0, 55, 0) * A(0, 0, math.pi / 2) }, dur + 0.1)
		tween(p, dur, { Size = V(120, 0.2, 0.2), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	function x.highlight(color, fill, dur)
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = color, color, fill, 0
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = char
		task.delay(dur * 0.7, function() tween(h, dur * 0.3, { FillTransparency = 1, OutlineTransparency = 1 }) end)
		Debris:AddItem(h, dur)
	end
	-- screen-only effects: just the transforming player's view
	x.shakeMag = 0
	function x.shake(mag) if x.mine and active and T.settings.shake then x.shakeMag = math.max(x.shakeMag, mag) end end
	function x.grade(props, dur)
		if not x.mine or not active then return end -- skipped: the screen is the player's again
		cc.Enabled = true
		tween(cc, dur, props)
	end
	function x.blur(size, dur)
		if not x.mine or not active then return end
		blur.Enabled = true
		tween(blur, dur, { Size = size })
	end
	return x
end

------------------------------------------------------------------ the reveal cover (the outfit swaps under it)
local function cover(x, kind, color, at)
	x.at(at - 0.18, function()
		local mat = (kind == "void" or kind == "smoke") and "SmoothPlastic" or (kind == "water" and "Glass" or "Neon")
		local shape = kind == "cube" and Enum.PartType.Block or (kind == "pillar" and Enum.PartType.Cylinder or Enum.PartType.Ball)
		local full = kind == "pillar" and V(9, 4.6, 4.6) or (kind == "cube" and V(4.8, 6.6, 4.8) or V(7.2, 7.2, 7.2))
		local p = part({ Shape = shape, Size = full * 0.05, Color = color, Material = mat, Transparency = kind == "water" and 0.25 or 0,
			CFrame = x.origin() * CF(0, 0.2, 0) * (kind == "pillar" and A(0, 0, math.pi / 2) or CF()) }, 1.2)
		tween(p, 0.16, { Size = full }, Enum.EasingStyle.Back)
		if kind == "cube" then anim(0.6, function(k) p.CFrame = x.origin() * CF(0, 0.2, 0) * A(0, k * 4, 0) end) end
		task.delay(0.18 + 0.36, function() -- plain delay: x.at would add the God Tier offset a second time
			if not x.alive then return end
			if kind == "cube" or kind == "void" then
				x.shards(14, color, 14, 0.9, 0.7, 0.4, kind == "void" and "SmoothPlastic" or nil)
				p:Destroy()
			else
				tween(p, 0.25, { Size = full * 0.15, Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			end
			x.flash(7, kind == "void" and color or WHITE, 0.25)
			x.ring(18, color, 0.5)
			x.shake(0.35)
		end)
	end)
end

------------------------------------------------------------------ sequences (reveal R = 1.4s; payoff until ~2.7s)
-- cam keys: { t, position, look-at, fov, cut, roll } in the character's frame (forward = -Z, up = +Y, origin at the hips)
local SEQ = {}

SEQ.john = { cover = { "sphere", "BFD4FF" }, final = "show_bouncy", run = function(x)
	local blue = x.col
	x.pose("t_wind", 1.3, true)
	x.snd("whoosh", 0.55, 1.1, 2.2)
	x.swirl({ n = 12, r = 4, h = 7, dur = 1.6, speed = 2.5, color = WHITE, alpha = 0.3 })
	x.ring(6, blue, 0.9)
	x.at(0.45, function() x.swirl({ n = 16, r = 2.6, h = 8, dur = 1.2, speed = 4.5, color = blue, alpha = 0.2, tighten = true }) end)
	x.at(1.0, function() x.pose("t_sky", 0.5, true) x.snd("swoosh", 0.6) end)
	x.at(1.75, function() x.pose("t_raise", 0.4, true) x.snd("swoosh", 0.6, 0.9) end)
	x.at(2.1, function() -- the hammer comes down and the gust goes out
		x.pose("t_slam", 0.7, true)
		x.snd("boom", 0.6) x.snd("hit", 0.7, 0.8)
		x.ring(30, blue, 0.7) x.ring(20, WHITE, 0.5, -2.8, 0.15)
		for i = 0, 11 do local a = i / 12 * math.pi * 2 x.beam(V(0, -2.4, 0), V(math.cos(a) * 16, -2.2, math.sin(a) * 16), WHITE, 0.12, 0.5, true) end
		x.shards(10, Color3.fromRGB(160, 160, 160), 10, 0.4, 0.8, -2.6, "SmoothPlastic")
		x.shake(0.8)
	end)
end, cam = {
	{ 0, V(3.5, 0.6, 6), V(0, 1, 0), 55 }, { 0.9, V(-4, 1.4, -6.5), V(0, 1.2, 0), 50 }, { 1.4, V(-2.5, 2, -9), V(0, 1.4, 0), 58 },
	{ 2.05, V(-1.6, -0.6, -5.2), V(0, 1.6, 0), 62 }, { 2.4, V(-1.4, -0.4, -5.8), V(0, 1.4, 0), 72 }, { 3.6, V(-3, 1.6, -8.5), V(0, 1.1, 0), 48 } } }

SEQ.dave = { cover = { "sphere", "FFFFFF" }, final = "show_cool", run = function(x)
	local red = x.col
	x.grade({ Saturation = -1, Contrast = 0.15, TintColor = Color3.fromRGB(255, 235, 235) }, 0.2) -- time stops
	x.highlight(red, 1, 1.4)
	for i = 0, 3 do x.at(i * 0.34, function() x.snd("tick", 0.6, 0.8) end) end
	local poses = { "t_slashL", "t_draw", "t_slashR", "t_spin" }
	local spots = { V(-3.2, 0, 1.2), V(3.4, 0, 0.6), V(-2.2, 0, -2.6), V(2.6, 0, -2.2) }
	for i = 1, 4 do -- temporal afterimages, each caught mid-move
		x.at(0.1 + i * 0.2, function()
			x.pose(poses[i], 0.22)
			task.delay(0.07, function() if x.alive then x.after(spots[i], red, 1.5 - i * 0.12, (i - 2.5) * 0.7) end end)
		end)
	end
	x.at(1.0, function() x.pose("t_draw", 0.6, true) x.snd("unsheath", 0.8) end)
	x.at(1.3, function() x.slash(-8, red, 22, 0.35, 0.4, -0.2) x.snd("slash", 0.9) end)
	x.at(1.42, function() x.grade({ Saturation = 0.25, Contrast = 0.1, TintColor = WHITE }, 0.15) end) -- time resumes, overshoot
	x.at(1.9, function() x.grade({ Saturation = 0, Contrast = 0 }, 0.5) end)
	x.at(1.8, function() x.pose("t_slashR", 0.35) x.slash(35, red, 9, 0.3) x.snd("slash", 0.8, 1.15) end)
	x.at(2.15, function() x.pose("t_slashL", 0.35) x.slash(-35, red, 9, 0.3) x.snd("slash", 0.8, 1.3) x.shake(0.3) end)
end, cam = {
	{ 0, V(0, 1.6, -4), V(0, 1.5, 0), 40 }, { 0.5, V(7.5, 1.4, 0.5), V(0, 1, 0), 45, true }, { 1.0, V(1.6, 1.9, 3.6), V(0, 1.3, -3), 50, true },
	{ 1.15, V(0, 1.3, -7.5), V(0, 1, 0), 50, true }, { 1.8, V(-4.2, 0.4, -3.2), V(0, 1.2, 0), 60, true }, { 2.5, V(-3, 1.6, -7.5), V(0, 1.2, 0), 46, true },
	{ 3.6, V(-2.4, 1.5, -6.2), V(0, 1.2, 0), 44 } } }

SEQ.rose = { cover = { "void", Color3.fromRGB(20, 0, 30) }, final = "show_prim", run = function(x)
	local light = Color3.fromRGB(255, 201, 77)
	x.grade({ Brightness = -0.3, Contrast = 0.35, Saturation = -0.4, TintColor = Color3.fromRGB(205, 170, 235) }, 0.6) -- grimdark
	x.snd("thunder", 0.5, 0.7, 2.5)
	for i = 0, 7 do -- tendrils of the dark rising around her
		x.at(i * 0.08, function()
			local a = i / 8 * math.pi * 2
			x.beam(V(math.cos(a) * 5, -3, math.sin(a) * 5), V(math.cos(a + 0.6) * 2.2, 3.5, math.sin(a + 0.6) * 2.2), Color3.fromRGB(25, 0, 35), 0.35, 1.1, true)
		end)
	end
	x.pose("show_prim", 0.6, true)
	x.at(0.5, function() x.pose("t_sky", 0.9, true) x.highlight(x.col, 0.2, 1.0) end)
	x.swirl({ n = 8, r = 2.4, h = 2, dur = 1.5, speed = 1.6, rise = 0, color = Color3.fromRGB(233, 227, 240), size = V(0.08, 0.08, 1.6) }) -- the needles
	x.at(1.4, function()
		for i = 0, 7 do local a = i / 8 * math.pi * 2 x.beam(V(0, 0.5, 0), V(math.cos(a) * 14, 0.5 + math.sin(i) * 3, math.sin(a) * 14), light, 0.25, 0.6, true) end
		x.snd("flashbulb", 0.8) x.snd("ping", 0.6, 1.2)
		x.grade({ Brightness = 0.25, Contrast = 0, Saturation = 0.1, TintColor = Color3.fromRGB(255, 240, 200) }, 0.12) -- Light breaks through
	end)
	x.at(1.8, function() x.grade({ Brightness = 0, Saturation = 0, TintColor = WHITE }, 0.6) end)
	x.at(2.0, function()
		x.pose("t_throw", 0.5)
		for i = -2, 2 do x.beam(V(0.6, 0.6, -0.5), V(i * 2.2, 0.6, -16), Color3.fromRGB(233, 227, 240), 0.1, 0.4, true) end
		x.snd("swoosh", 0.7, 1.3)
	end)
end, cam = {
	{ 0, V(0, 3.2, -15), V(0, 1, 0), 38 }, { 1.35, V(0, 1.8, -6), V(0, 1.5, 0), 50 }, { 1.5, V(0, 2.2, -10), V(0, 1.4, 0), 62, true },
	{ 2.2, V(1.5, 1.2, -6.5), V(0, 1.2, 0), 52 }, { 3.6, V(-2.5, 1.5, -6.5), V(0, 1.2, 0), 46 } } }

SEQ.jade = { cover = { "cube", Color3.fromRGB(74, 201, 37) }, final = "show_bouncy", run = function(x)
	local green = x.col
	x.snd("bass", 0.7, 0.6) x.snd("ping", 0.5, 0.5)
	x.cubes({ n = 12, r = 5, h = 5, dur = 1.5, speed = 0.8, color = green, size = 0.9, converge = true })
	x.ring(9, green, 1.2) x.at(0.4, function() x.ring(7, WHITE, 0.9) end)
	x.pose("t_wind", 1.0, true)
	x.at(0.9, function() x.pose("t_spin", 0.5, true) x.snd("spring", 0.6, 0.8) end)
	x.at(1.95, function() x.pose("t_aim", 0.9, true) end)
	x.at(2.2, function()
		x.flash(3, green, 0.25, V(0.8, 0.8, -3))
		x.beam(V(0.8, 0.8, -3), V(0.8, 0.8, -40), green, 0.3, 0.4, true)
		x.snd("shot", 0.6) x.snd("hit", 0.6, 1.4)
		x.shake(0.3)
	end)
end, cam = { -- a dolly zoom: the room stretches while Jade stays the same size
	{ 0, V(0, 1.5, -15), V(0, 1.2, 0), 24 }, { 1.35, V(0, 1.4, -4.6), V(0, 1.2, 0), 74 }, { 1.6, V(5, 1, -4), V(0, 1, 0), 55, true },
	{ 2.15, V(3.2, 1.1, -1.8), V(0, 1, -6), 52 }, { 3.6, V(-3, 1.4, -7), V(0, 1.1, 0), 46 } } }

SEQ.aradia = { cover = { "sphere", "A10000" }, final = "show_gentle", run = function(x)
	local red = x.col
	x.snd("ping", 0.5, 0.35, 2) for i = 0, 3 do x.at(i * 0.35, function() x.snd("tick", 0.5, 0.7) end) end
	x.cubes({ n = 6, r = 4, h = 4, dur = 1.6, speed = 0.6, color = Color3.fromRGB(235, 225, 225), size = 0.7, alpha = 0.4, converge = true, material = "Neon" }) -- spirits
	x.motes(14, Color3.fromRGB(235, 225, 225), true, 8, 1.4, 0.35)
	local ticks = {}
	for i = 1, 12 do ticks[i] = part({ Size = V(0.2, 0.1, 0.9), Color = red }, 2) end
	anim(1.6, function(k) -- a clock face turning under her feet
		for i, p in ticks do
			local a = i / 12 * math.pi * 2 + k * 2
			p.CFrame = x.origin() * CF(math.cos(a) * 4.5, -2.9, math.sin(a) * 4.5) * A(0, -a, 0)
			p.Transparency = k > 0.85 and (k - 0.85) / 0.15 or 0
		end
	end)
	x.pose("t_wind", 0.9, true)
	x.at(0.9, function() x.pose("t_raise", 0.5, true) end)
	x.at(1.85, function() x.pose("t_crack", 0.35) end)
	x.at(2.0, function() x.snd("snap", 1, 1) x.flash(3, red, 0.2, V(0, 1, -7)) x.ring(8, red, 0.4, 1) x.shake(0.25) end)
	x.at(2.35, function() x.pose("t_slashL", 0.35) x.snd("snap", 0.9, 1.15) x.flash(3, red, 0.2, V(-5, 0.5, -4)) end)
end, cam = {
	{ 0, V(0, 0.4, -8), V(0, 1.2, 0), 50 }, { 0.5, V(8, 1.4, 0), V(0, 1.2, 0), 50 }, { 1.0, V(0, 2.4, 8), V(0, 1.2, 0), 50 },
	{ 1.4, V(-7, 2.6, -2), V(0, 1.2, 0), 52 }, { 2.0, V(-2.5, 0.8, -5), V(0, 1.4, -3), 58 }, { 3.6, V(-2.6, 1.4, -6.5), V(0, 1.2, 0), 46 } } }

SEQ.vriska = { cover = { "sphere", "005682" }, final = "show_smug", run = function(x)
	local blue = x.col
	x.cubes({ n = 8, r = 3.2, h = 3, dur = 1.5, speed = 1.4, color = Color3.fromRGB(30, 111, 176), size = 0.7 }) -- the Fluorite Octet
	for i = 0, 7 do x.at(0.1 + i * 0.12, function() x.snd("collide", 0.4, 1 + i * 0.06) end) end
	x.at(0.6, function() x.motes(18, Color3.fromRGB(255, 220, 120), true, 10, 0.8, 0.3) x.snd("ping", 0.5, 0.8) end) -- stealing the light
	x.pose("show_smug", 0.9, true)
	x.at(1.0, function() x.pose("t_throw", 0.4, true) end)
	x.at(1.8, function()
		x.text("8", blue, V(0, 4, 0), 1.2, 48)
		x.shards(8, Color3.fromRGB(30, 111, 176), 12, 0.7, 0.8, 1)
		x.snd("flashbulb", 0.7) x.snd("hit", 0.5, 1.3)
	end)
	x.at(2.1, function() x.pose("t_throw", 0.5) x.snd("swoosh", 0.6, 1.2) end)
end, cam = {
	{ 0, V(-2, -0.4, -6.5), V(0, 1.6, 0), 55, false, 0.18 }, { 1.4, V(2.5, -0.2, -6), V(0, 1.5, 0), 55, false, -0.15 },
	{ 1.8, V(0, 1.4, -9), V(0, 1.6, 0), 52, true }, { 3.6, V(-1.8, 1.4, -5.6), V(0, 1.4, 0), 44, false, 0.05 } } }

SEQ.karkat = { cover = { "sphere", Color3.fromRGB(170, 0, 0) }, final = "show_slouch", run = function(x)
	local blood = Color3.fromRGB(255, 0, 0)
	x.pose("t_cower", 0.8, true)
	x.shake(0.15)
	x.text("CG: OK. FINE.", x.col, V(0, 4.2, 0), 1.3, 26)
	for i = 0, 3 do -- the blood bonds that tie the team together
		x.at(0.2 + i * 0.12, function()
			local a = i / 4 * math.pi * 2 + 0.4
			x.beam(V(0, 0.6, 0), V(math.cos(a) * 9, 0.2, math.sin(a) * 9), blood, 0.18, 1.0, true)
			x.snd("hit", 0.4, 0.8 + i * 0.1)
		end)
	end
	x.at(0.8, function() x.pose("t_flex", 0.6, true) x.ring(10, blood, 0.6) x.shake(0.3) end)
	x.at(1.8, function()
		x.pose("t_spin", 0.45, true)
		local bar = part({ Size = V(9, 0.08, 0.5), Color = blood }, 0.6)
		anim(0.45, function(k) bar.CFrame = x.origin() * CF(0, 0.2, 0) * A(0, k * math.pi * 2, 0) bar.Transparency = k end)
		x.snd("slash", 0.9) task.delay(0.2, function() x.snd("slash", 0.8, 1.2) end)
	end)
	x.at(2.3, function() x.pose("t_slam", 0.5) x.ring(16, blood, 0.5) x.shake(0.5) x.snd("land", 0.8) end)
end, cam = {
	{ 0, V(0, 1.4, -5), V(0, 1.4, 0), 50 }, { 0.8, V(0, 1.6, -4.8), V(0, 1.6, 0), 56 }, { 1.4, V(5, 2, -6), V(0, 1, 0), 55, true },
	{ 2.25, V(0, 0.3, -5), V(0, 1.2, 0), 64 }, { 3.6, V(-2, 1.5, -6), V(0, 1.3, 0), 46 } } }

SEQ.kanaya = { cover = { "pillar", Color3.fromRGB(220, 255, 230) }, final = "show_prim", run = function(x)
	local jade = x.col
	x.swirl({ n = 6, r = 3, h = 7, dur = 1.6, speed = 1.2, rise = 0.5, color = jade, size = V(0.05, 0.5, 3.2), alpha = 0 }) -- tailor's ribbons
	x.swirl({ n = 6, r = 3.4, h = 7, dur = 1.6, speed = -1.0, rise = 0.4, color = WHITE, size = V(0.05, 0.4, 2.6), alpha = 0.1 })
	x.snd("swoosh", 0.5, 0.7) x.at(0.5, function() x.snd("swoosh", 0.5, 0.8) end)
	x.pose("show_prim", 1.0, true)
	x.at(0.6, function() x.highlight(WHITE, 0.55, 1.1) x.motes(16, WHITE, false, 6, 1.0, 0.2) end) -- rainbow drinker glow
	x.at(1.8, function() x.pose("t_slashR", 0.45, true) x.snd("lunge", 0.8) x.snd("bass", 0.5, 1.4) end)
	x.at(2.0, function() x.shards(10, Color3.fromRGB(255, 170, 60), 9, 0.15, 0.4, 0.5) x.slash(20, jade, 10, 0.35) end)
end, cam = {
	{ 0, V(0, -0.2, -9), V(0, 1.2, 0), 40 }, { 1.4, V(6, 2.2, -5), V(0, 1.4, 0), 44 }, { 2.0, V(2.5, 1.2, -4.5), V(0, 1.2, 0), 50 },
	{ 3.6, V(-2.8, 1.5, -6.8), V(0, 1.2, 0), 42 } } }

SEQ.terezi = { cover = { "sphere", "008282" }, final = "show_sniff", run = function(x)
	local teal = x.col
	x.blur(22, 0.3) x.grade({ Saturation = -0.8 }, 0.3) -- she can't see
	x.pose("show_sniff", 1.3, true)
	for i, col in { Color3.fromRGB(255, 40, 40), Color3.fromRGB(0, 200, 200), Color3.fromRGB(255, 220, 0) } do -- colours she can smell
		x.at(i * 0.25, function()
			x.swirl({ n = 3, r = 3.5, h = 3, dur = 1.0, speed = 1.5, rise = 0.2, color = col, size = V(0.15, 0.15, 1.8), tighten = true })
			x.snd("ping", 0.35, 0.6 + i * 0.15)
		end)
	end
	x.at(1.05, function() x.snd("hit", 0.9, 0.7) x.ring(8, teal, 0.4, -2.8) end) -- the gavel
	x.at(1.4, function() x.blur(0, 0.25) x.grade({ Saturation = 0.45 }, 0.25) end)
	x.at(1.9, function() x.grade({ Saturation = 0 }, 0.5) end)
	x.at(1.8, function() x.pose("t_draw", 0.4, true) x.snd("unsheath", 0.8) end)
	x.at(2.15, function() x.pose("t_slashR", 0.35) x.slash(30, teal, 10, 0.3) x.snd("slash", 0.8) end)
end, cam = {
	{ 0, V(0.8, 1.9, -2.6), V(0, 1.9, 0), 45 }, { 1.4, V(0, 1.4, -6), V(0, 1.4, 0), 50 }, { 2.1, V(3, 1, -5), V(0, 1.2, 0), 54 },
	{ 3.6, V(-2.5, 1.5, -6.5), V(0, 1.3, 0), 46 } } }

SEQ.sollux = { cover = { "sphere", Color3.fromRGB(120, 60, 200) }, final = "show_slouch", run = function(x)
	local red, blue = Color3.fromRGB(255, 30, 30), Color3.fromRGB(40, 80, 255)
	for i = 0, 9 do
		x.at(i * 0.1, function()
			local a = math.random() * math.pi * 2
			x.text(i % 2 == 0 and "0" or "1", i % 3 == 0 and red or blue, V(math.cos(a) * 3, math.random() * 3 - 1, math.sin(a) * 3), 0.9, 28)
			x.snd("ping", 0.3, 1.5 + (i % 3) * 0.2)
		end)
	end
	for i = 0, 5 do x.at(0.2 + i * 0.2, function() if x.mine then cc.Enabled = true cc.TintColor = i % 2 == 0 and Color3.fromRGB(255, 200, 200) or Color3.fromRGB(200, 210, 255) end end) end
	x.at(1.3, function() if x.mine then cc.TintColor = WHITE end end)
	x.at(0.6, function()
		x.pose("t_sky", 0.9, true)
		x.beam(V(-0.2, 1.8, 0), V(-1.2, 30, -2), red, 0.35, 0.8, true) x.beam(V(0.2, 1.8, 0), V(1.2, 30, -2), blue, 0.35, 0.8, true)
		x.snd("lightning", 0.6, 1.1)
	end)
	x.at(1.9, function()
		x.pose("t_aim", 0.6, true)
		x.beam(V(-0.25, 1.7, -0.5), V(-0.8, 1.2, -30), red, 0.4, 0.5, true) x.beam(V(0.25, 1.7, -0.5), V(0.8, 1.2, -30), blue, 0.4, 0.5, true)
		x.snd("lightning", 0.7, 1.4) x.shake(0.4)
	end)
end, cam = {
	{ 0, V(0, 1.6, -6), V(0, 1.5, 0), 50 }, { 0.3, V(1.2, 1.5, -5.4), V(0, 1.5, 0), 52, true }, { 0.6, V(-3, 0, -6), V(0, 3, 0), 60, true },
	{ 1.0, V(0.4, 1.8, -5.6), V(0, 1.6, 0), 50, true }, { 1.4, V(0, 1.2, -8), V(0, 1.3, 0), 55, true }, { 1.9, V(2.6, 1.9, 2.6), V(0, 1.4, -8), 56, true },
	{ 3.6, V(-2.4, 1.5, -6.3), V(0, 1.3, 0), 46 } } }

SEQ.nepeta = { cover = { "sphere", "416600" }, final = "show_crouch", run = function(x)
	local olive = x.col
	x.pose("show_crouch", 1.2, true)
	x.snd("land", 0.4, 0.8)
	x.at(0.3, function() x.motes(10, Color3.fromRGB(255, 110, 190), false, 5, 1.1, 0.22) end) -- Heart
	for i = 0, 2 do x.at(0.8 + i * 0.12, function() x.slash(60, olive, 3.2, 0.3, 0.6 + i * 0.5 - 0.5, -2.5) x.snd("swoosh", 0.5, 1.2 + i * 0.1) end) end
	x.at(1.0, function() x.pose("t_pounce", 0.5, true) end)
	x.at(1.85, function()
		x.pose("t_pounce", 0.5)
		for i = 0, 2 do x.slash(55, olive, 6, 0.35, 0.2 + (i - 1) * 0.7, -3) end
		x.snd("slash", 0.8, 1.3) task.delay(0.08, function() x.snd("slash", 0.7, 1.45) end)
		x.shake(0.25)
	end)
end, cam = {
	{ 0, V(-1.2, -2.2, -5), V(0, -0.5, 0), 50 }, { 1.0, V(1.5, -2, -4), V(0, 0.4, 0), 58 }, { 1.4, V(0, 0.4, -8), V(0, 0.6, 0), 55, true },
	{ 2.2, V(-1.8, -1.2, -4.5), V(0, 0.6, 0), 56 }, { 3.6, V(-2.4, 0.6, -6), V(0, 0.4, 0), 46 } } }

SEQ.equius = { cover = { "void", Color3.fromRGB(0, 0, 40) }, final = "show_rigid", run = function(x)
	local navy = x.col
	x.pose("t_flex", 1.2, true)
	for i = 0, 3 do x.at(i * 0.3, function() x.snd("collide", 0.6, 0.6) x.shake(0.08 + i * 0.05) end) end
	x.at(0.2, function() x.shards(8, Color3.fromRGB(90, 90, 90), 3, 1.2, 1.2, -2.8, "SmoothPlastic") end) -- the floor gives
	x.at(0.5, function() x.shards(6, Color3.fromRGB(120, 180, 255), 6, 0.2, 0.6, 2) end) -- sweat, canonically
	x.grade({ Brightness = -0.15, Contrast = 0.25 }, 0.8)
	x.at(1.0, function() x.pose("t_raise", 0.5, true) end)
	x.at(1.5, function() x.grade({ Brightness = 0, Contrast = 0 }, 0.4) end)
	x.at(1.85, function()
		x.pose("t_slam", 0.7, true)
		x.snd("boom", 0.8) x.snd("collide", 0.9, 0.5)
		x.ring(32, navy, 0.7) x.ring(18, WHITE, 0.4)
		x.shards(14, Color3.fromRGB(90, 90, 90), 14, 1, 1.0, -2.5, "SmoothPlastic")
		x.shake(1)
	end)
end, cam = {
	{ 0, V(-2, -1.8, -5.5), V(0, 1.8, 0), 55 }, { 1.4, V(2, -1.5, -5), V(0, 2, 0), 60 }, { 1.8, V(-3, 0.6, -6), V(0, 0.6, 0), 60, true },
	{ 2.2, V(-3.4, 0.8, -7), V(0, 0.6, 0), 66 }, { 3.6, V(-2.6, 1.2, -6.8), V(0, 1.3, 0), 46 } } }

SEQ.gamzee = { cover = { "smoke", Color3.fromRGB(43, 0, 87) }, final = "show_sway", run = function(x)
	local purple = x.col
	local clubs = {}
	for i = 1, 3 do clubs[i] = part({ Size = V(0.3, 1.4, 0.3), Color = Color3.fromRGB(106, 43, 168), Material = "SmoothPlastic" }, 1.6) end
	anim(1.4, function(k) -- juggling
		for i, p in clubs do
			local ph = (k * 3 + i / 3) % 1
			p.CFrame = x.origin() * CF(math.cos(ph * math.pi) * 1.1, 1 + math.sin(ph * math.pi) * 3, -1.4) * A(ph * 9, 0, ph * 4)
			p.Transparency = k > 0.9 and (k - 0.9) / 0.1 or 0
		end
	end)
	for i = 0, 3 do x.at(i * 0.33, function() x.snd("spring", 0.5, 0.8 + i * 0.07) end) end
	x.pose("show_sway", 1.0, true)
	x.at(0.8, function() x.text("HONK", purple, V(0, 4.4, 0), 1.0, 40) x.snd("bass", 0.7, 0.5) end)
	x.at(0.9, function() x.grade({ Contrast = 0.4, Saturation = -0.2, TintColor = Color3.fromRGB(215, 180, 255) }, 0.4) end)
	x.at(1.5, function() x.grade({ Contrast = 0, Saturation = 0, TintColor = WHITE }, 0.6) end)
	x.at(1.85, function() x.pose("t_slam", 0.6, true) x.ring(20, purple, 0.5) x.snd("hit", 0.9, 0.6) x.shake(0.5) end)
end, cam = {
	{ 0, V(-2, 1.4, -6.5), V(0, 1.6, 0), 50, false, 0 }, { 0.9, V(1.5, 1.2, -6), V(0, 1.6, 0), 52, false, 0.08 },
	{ 1.4, V(0, 0.6, -6.5), V(0, 1.2, 0), 58, false, 0.3 }, { 2.2, V(-2.2, 0.2, -5), V(0, 1.2, 0), 60, false, -0.12 },
	{ 3.6, V(-2.3, 1.5, -6.4), V(0, 1.3, 0), 46, false, 0 } } }

SEQ.tavros = { cover = { "sphere", "FFB070" }, final = "show_gentle", run = function(x)
	local brown = x.col
	x.pose("t_cower", 1.0, true)
	x.snd("whoosh", 0.35, 0.7, 1.8)
	x.swirl({ n = 10, r = 3.6, h = 5, dur = 1.6, speed = 0.9, rise = 0.35, color = Color3.fromRGB(196, 120, 40), size = V(0.4, 0.05, 0.3), material = "SmoothPlastic" }) -- leaves
	x.at(0.9, function() x.pose("t_raise", 0.6, true) x.snd("swoosh", 0.5, 0.8) end) -- finding his courage
	x.at(1.85, function()
		x.pose("t_aim", 0.7, true)
		x.beam(V(0, 0.4, -1), V(0, 0.4, -22), Color3.fromRGB(255, 200, 140), 1.4, 0.4, true)
		x.snd("lunge", 0.9) x.swirl({ n = 8, r = 2, h = 3, dur = 0.6, speed = 3, color = brown, alpha = 0.3 })
		x.shake(0.35)
	end)
end, cam = {
	{ 0, V(1.5, 1.6, 5), V(0, 1.2, 0), 50 }, { 0.9, V(-4, 1.2, -4), V(0, 1.4, 0), 50 }, { 1.4, V(-2, -0.6, -6), V(0, 1.6, 0), 60 },
	{ 2.1, V(-1.5, 0.6, 3.5), V(0, 0.8, -10), 58, true }, { 3.6, V(-2.4, 1.4, -6.3), V(0, 1.2, 0), 46 } } }

SEQ.eridan = { cover = { "pillar", Color3.fromRGB(255, 250, 225) }, final = "show_smug", run = function(x)
	local hope = Color3.fromRGB(255, 248, 210)
	x.snd("splash", 0.6) x.snd("kerplunk", 0.5, 0.8)
	x.shards(12, Color3.fromRGB(150, 210, 255), 7, 0.3, 0.9, -2.6, "Glass") -- sea spray
	x.pose("show_smug", 0.8, true)
	x.at(0.5, function() x.motes(16, hope, true, 7, 0.9, 0.25) x.pose("t_aim", 1.0, true) x.snd("ping", 0.5, 0.7) end)
	x.at(1.9, function()
		x.pose("t_aim", 0.8, true)
		x.beam(V(0.8, 0.9, -2.5), V(0.8, 0.9, -60), hope, 2.4, 0.6, true)
		x.beam(V(0.8, 0.9, -2.5), V(0.8, 0.9, -60), x.col, 3.2, 0.35, true)
		x.snd("shot", 0.8) x.snd("lightning", 0.6, 1.3) x.shake(0.7)
	end)
end, cam = {
	{ 0, V(-3, 0.4, -6), V(0, 1.2, 0), 50 }, { 1.4, V(1.2, 2.2, 3.4), V(0, 1.4, -8), 50 }, { 1.85, V(1.4, 2, 3.2), V(0.6, 1, -12), 58 },
	{ 2.4, V(4, 1.4, -6), V(0, 1.2, -6), 60, true }, { 3.6, V(-2.6, 1.5, -6.4), V(0, 1.3, 0), 46 } } }

SEQ.feferi = { cover = { "water", Color3.fromRGB(120, 200, 255) }, final = "show_prim", run = function(x)
	local pink = Color3.fromRGB(255, 122, 198)
	x.snd("splash", 0.6) x.at(0.6, function() x.snd("kerplunk", 0.6) end)
	x.swirl({ n = 14, r = 3.2, h = 6, dur = 1.6, speed = 1.4, rise = 0.7, color = Color3.fromRGB(110, 190, 255), material = "Glass", alpha = 0.2, size = V(0.5, 0.5, 1.6) })
	x.pose("t_wind", 1.1, true)
	x.at(0.6, function() x.motes(14, pink, true, 7, 0.9, 0.28) x.highlight(pink, 0.6, 1) end) -- Life
	x.at(1.8, function() x.pose("t_spin", 0.45, true) x.ring(18, Color3.fromRGB(110, 190, 255), 0.6) x.snd("splash", 0.7, 1.2) end)
	x.at(2.25, function() x.pose("t_raise", 0.5, true) x.flash(3, pink, 0.3, V(0.6, 3.5, -0.5)) x.snd("ping", 0.6, 1.3) end)
end, cam = {
	{ 0, V(0, -2.4, -6), V(0, 0.6, 0), 55 }, { 1.4, V(0, 2.2, -7.5), V(0, 1.2, 0), 52 }, { 2.2, V(3, 1, -5), V(0, 1.6, 0), 52 },
	{ 3.6, V(-2.5, 1.5, -6.5), V(0, 1.3, 0), 46 } } }

------------------------------------------------------------------ the alpha kids, Bro and Mituna
SEQ.jane = { cover = { "sphere", "DFF5CE" }, final = "show_prim", run = function(x) -- a case is solved, then a cake is finished
	local blue, life, icing = x.col, hex("76C34E"), hex("FFF3E0")
	x.pose("t_draw", 0.8, true)
	x.snd("ping", 0.5, 0.8)
	for i = 0, 4 do -- tiers of a cake stack up around her
		x.at(0.1 + i * 0.22, function()
			x.ring(7 - i * 1.1, i % 2 == 0 and icing or blue, 0.9, -2.8 + i * 1.15, 0.7)
			x.snd("kerplunk", 0.45, 0.8 + i * 0.12)
		end)
	end
	x.at(0.9, function() x.pose("t_sky", 0.6, true) x.motes(24, life, true, 8, 1.0, 0.3) end)
	x.at(1.8, function() -- the candle on top
		x.pose("t_raise", 0.6, true)
		x.beam(V(0, 3, 0), V(0, 16, 0), icing, 0.7, 0.7, true)
		x.snd("flashbulb", 0.7, 1.1)
		x.ring(18, life, 0.7) x.shards(18, icing, 11, 0.3, 0.9, 1.5)
	end)
	x.at(2.3, function() x.pose("t_slam", 0.5, true) x.ring(24, blue, 0.6) x.snd("hit", 0.6, 1.1) x.shake(0.35) end)
end, cam = {
	{ 0, V(0, 5, -9), V(0, 0, 0), 46 }, { 0.9, V(5, 2.4, -6), V(0, 0.8, 0), 52 }, { 1.4, V(1.5, 1.6, -8), V(0, 1.2, 0), 56 },
	{ 1.75, V(-3.6, -1.2, -5.5), V(0, 2.4, 0), 64, true }, { 2.4, V(-3, 0.4, -7), V(0, 1.2, 0), 58 }, { 3.6, V(-2.4, 1.4, -6.4), V(0, 1.2, 0), 46 } } }

SEQ.roxy = { cover = { "void", "06122B" }, final = "show_smug", run = function(x) -- a window opens in nothing, and she was already inside it
	local pink, void = x.col, hex("0B2C5E")
	x.grade({ Brightness = -0.18, Contrast = 0.3, TintColor = Color3.fromRGB(225, 190, 255) }, 0.4)
	x.snd("bass", 0.6, 0.5, 2)
	x.pose("t_spin", 0.9, true)
	for i = 0, 3 do -- fenestrated frames snap open around her
		x.at(0.1 + i * 0.2, function()
			local s = i % 2 == 0 and -1 or 1
			local a, z = s * (3 + i * 0.5), -1.5 + i
			x.beam(V(a - 1.2, -2.4, z), V(a - 1.2, 3.4, z), pink, 0.14, 1.2, true) x.beam(V(a + 1.2, -2.4, z), V(a + 1.2, 3.4, z), pink, 0.14, 1.2, true)
			x.beam(V(a - 1.2, 3.4, z), V(a + 1.2, 3.4, z), pink, 0.14, 1.2, true) x.beam(V(a - 1.2, -2.4, z), V(a + 1.2, -2.4, z), pink, 0.14, 1.2, true)
			x.snd("glass", 0.35, 1.3 + i * 0.1)
		end)
	end
	x.at(0.8, function() x.pose("t_wind", 0.6, true) x.cubes({ n = 12, r = 6, h = 5, size = 0.7, color = void, dur = 0.8, converge = true, material = "SmoothPlastic" }) end)
	x.at(1.6, function() x.grade({ Brightness = 0, Contrast = 0.1, TintColor = WHITE }, 0.25) end)
	x.at(1.85, function() x.pose("t_aim", 0.7, true) x.snd("unsheath", 0.7, 1.2) end)
	x.at(2.15, function()
		x.beam(V(0.4, 0.6, -2.5), V(0.4, 0.6, -30), pink, 0.5, 0.4, true)
		x.flash(4, pink, 0.2, V(0.4, 0.6, -3)) x.snd("shot", 0.8, 1.1) x.shake(0.5) x.ring(12, pink, 0.5)
	end)
end, cam = {
	{ 0, V(0, 1, -14), V(0, 0.8, 0), 40 }, { 0.8, V(-2, 1.4, -8), V(0, 0.8, 0), 50, false, 0.1 }, { 1.4, V(2, 1, -6.5), V(0, 1.1, 0), 58, false, -0.08 },
	{ 1.8, V(3.2, 1.6, 4), V(0, 0.8, -6), 56, true }, { 2.35, V(3.6, 1.8, 4.6), V(0, 0.8, -6), 62 }, { 2.45, V(2.6, 0.8, -6), V(0, 1.2, 0), 50, true },
	{ 3.6, V(-1.6, 1.4, -6.4), V(0, 1.2, 0), 45 } } }

SEQ.dirk = { cover = { "cube", "FF5FA2" }, final = "show_cool", run = function(x) -- splinters of him, pulled back into one
	local orange, heart = x.col, hex("FF5FA2")
	x.grade({ Saturation = -0.7, Contrast = 0.25 }, 0.2)
	x.pose("t_draw", 0.9, true)
	local spots = { V(-5, 0, 0), V(5, 0, 0), V(-3, 0, 4), V(3, 0, 4), V(0, 0, -5) }
	for i, at in spots do
		x.at(0.08 + i * 0.1, function() x.after(at, i % 2 == 0 and heart or orange, 1.3, (i - 3) * 0.5) x.snd("tick", 0.5, 1.5 - i * 0.12) end)
	end
	x.at(0.75, function() x.motes(26, heart, true, 6, 0.8, 0.35) x.snd("whoosh", 0.5, 1.4) end)
	x.at(1.7, function() x.grade({ Saturation = 0.15, Contrast = 0.1 }, 0.2) x.pose("t_slashL", 0.3) x.slash(-20, WHITE, 18, 0.35, 0.5, -1) x.snd("slash", 0.9, 1.1) end)
	x.at(1.95, function() x.pose("t_slashR", 0.3) x.slash(24, heart, 18, 0.35, 0.5, -1.2) x.snd("slash", 0.9, 1.25) end)
	x.at(2.3, function() -- one last cut, straight down
		x.pose("t_slam", 0.5, true)
		x.slash(90, orange, 14, 0.4, 1, -1.6) x.ring(22, orange, 0.6) x.snd("lunge", 0.9, 0.8) x.shake(0.6)
		x.grade({ Saturation = 0, Contrast = 0 }, 0.5)
	end)
end, cam = {
	{ 0, V(0, 9, -7), V(0, 0, 0), 46 }, { 0.75, V(5, 4, -7), V(0, 0.4, 0), 50 }, { 1.35, V(0, 1.4, -5.6), V(0, 1.3, 0), 44 },
	{ 1.65, V(-4.5, -0.8, -4.5), V(0, 1.2, 0), 64, true }, { 2.25, V(-2, -0.4, -6.6), V(0, 1.2, 0), 60 }, { 3.6, V(2.4, 1.5, -6.2), V(0, 1.2, 0), 44 } } }

SEQ.jake = { cover = { "pillar", "FFF6C9" }, final = "show_bouncy", run = function(x) -- tally ho
	local green, hope = x.col, hex("FFE98A")
	for i = 0, 7 do -- jungle leaves kicked up by the run-in
		x.at(i * 0.05, function() x.shards(3, i % 2 == 0 and green or hex("4FBF3A"), 9, 0.45, 1, -2 + i * 0.3, "SmoothPlastic") end)
	end
	x.pose("t_pounce", 0.6, true)
	x.snd("swoosh", 0.6, 0.9) x.snd("spring", 0.4, 0.9)
	x.at(0.5, function() x.pose("t_slashR", 0.3) x.snd("hit", 0.6, 1.2) x.flash(2.4, WHITE, 0.2, V(1.6, 0.8, -2)) end)
	x.at(0.75, function() x.pose("t_slashL", 0.3) x.snd("hit", 0.6, 1.35) x.flash(2.4, WHITE, 0.2, V(-1.6, 0.8, -2)) end)
	x.at(1.0, function() x.pose("t_sky", 0.6, true) x.motes(22, hope, false, 8, 0.9, 0.3) x.snd("ping", 0.6, 0.7) end)
	for i = 0, 5 do -- left, right, left, right
		x.at(1.85 + i * 0.12, function()
			local s = i % 2 == 0 and 1 or -1
			if i == 0 then x.pose("t_aim", 0.9, true) end
			x.beam(V(s * 0.8, 0.7, -2.2), V(s * (2 + i), 1.5 + i * 0.4, -26), hope, 0.28, 0.25, true)
			x.flash(1.8, hope, 0.12, V(s * 0.8, 0.7, -2.4)) x.snd("shot", 0.55, 1.2 + i * 0.05) x.shake(0.18)
		end)
	end
	x.at(2.6, function() x.ring(20, hope, 0.6) x.ring(12, green, 0.5) end)
end, cam = {
	{ 0, V(-6, -1.6, -9), V(0, 0.4, 0), 58 }, { 0.6, V(-2.4, 0.4, -5.6), V(0, 1, 0), 56 }, { 1.4, V(2.6, 1.4, -8), V(0, 1.4, 0), 54 },
	{ 1.8, V(-3.2, 1.4, 3.4), V(0, 1, -6), 60, true }, { 2.5, V(-2.4, 1.8, 4.4), V(0, 1, -6), 66 }, { 2.6, V(-3, 0.8, -6.4), V(0, 1.2, 0), 50, true },
	{ 3.6, V(-2.2, 1.4, -6.4), V(0, 1.2, 0), 46 } } }

SEQ.bro = { cover = { "smoke", "E8E8E8" }, final = "show_cool", run = function(x) -- you only ever see where he was
	local orange = x.col
	local spots = { V(-8, 0, -4), V(7, 0, 2), V(-4, 0, 6), V(5, 0, -6), V(0, 0, 0) }
	for i, at in spots do
		x.at(0.06 + (i - 1) * 0.22, function()
			x.pose(i % 2 == 0 and "t_slashL" or "t_slashR", 0.24)
			x.after(at, i == 5 and orange or WHITE, 0.5, i)
			local to = spots[i + 1]
			if to then x.beam(at + V(0, 0.4, 0), to + V(0, 0.4, 0), orange, 0.18, 0.35) end
			x.snd("swoosh", 0.6, 1.1 + i * 0.1)
		end)
	end
	x.at(1.1, function() x.pose("t_draw", 0.5, true) x.snd("unsheath", 0.8, 0.8) end)
	x.at(1.9, function() x.grade({ Saturation = -1, Contrast = 0.4 }, 0.05) x.slash(-10, WHITE, 30, 0.4, 0.5, -2) x.pose("t_slashR", 0.6, true) x.snd("slash", 1, 0.7) end)
	x.at(2.15, function() -- the cut arrives after he has finished
		x.grade({ Saturation = 0, Contrast = 0 }, 0.4)
		for i = 0, 6 do x.slash(i * 26, i % 2 == 0 and orange or WHITE, 12, 0.45, 0.6, -2.4) end
		x.snd("boom", 0.6, 1.2) x.ring(24, orange, 0.6) x.shake(0.7)
	end)
end, cam = {
	{ 0, V(0, 2, -15), V(0, 0.6, 0), 60 }, { 0.6, V(-3, 1, -13), V(0, 0.6, 0), 64, false, 0.08 }, { 1.1, V(0, 1.6, -4.2), V(0, 1.5, 0), 40, true },
	{ 1.4, V(0.4, 1.6, -5), V(0, 1.4, 0), 44 }, { 1.85, V(0, 0.2, -9), V(0, 0.8, 0), 54, true }, { 2.4, V(1, 0.4, -10), V(0, 0.8, 0), 62 },
	{ 3.6, V(2.4, 1.3, -6.2), V(0, 1.2, 0), 44 } } }

SEQ.mituna = { cover = { "sphere", "FFF27A" }, final = "show_sway", run = function(x) -- the psionics misfire, then they really don't
	local spark, red, blue = hex("FFE34D"), hex("FF3B3B"), hex("3B7BFF")
	x.pose("t_pounce", 0.7, true)
	x.snd("whoosh", 0.5, 1.2, 1.2)
	x.swirl({ n = 10, r = 5, h = 2.5, dur = 1.1, speed = 3, rise = 0.2, color = spark, alpha = 0.2 })
	for i = 0, 5 do -- stray bolts in every direction
		x.at(0.2 + i * 0.16, function()
			local a = i * 2.4
			local far = V(math.cos(a) * 8, 1 + i % 3 * 2, math.sin(a) * 8)
			local mid = far * 0.5 + V(math.random() * 2 - 1, 1.2, math.random() * 2 - 1)
			local c = i % 2 == 0 and red or blue
			x.beam(V(0, 1.4, 0), mid, c, 0.22, 0.25) x.beam(mid, far, c, 0.16, 0.25) x.flash(1.6, c, 0.2, far)
			x.snd("lightning", 0.35, 1.2 + i * 0.08) x.shake(0.2)
		end)
	end
	x.at(1.0, function() x.pose("t_cower", 0.4, true) x.grade({ Brightness = 0.15, Contrast = 0.4 }, 0.3) end)
	x.at(1.8, function() x.pose("t_spin", 0.5, true) x.grade({ Brightness = 0, Contrast = 0 }, 0.4) x.snd("spring", 0.7, 1.1) end)
	x.at(2.2, function()
		x.pose("t_flex", 0.6, true)
		for i = 0, 7 do local a = i / 8 * math.pi * 2 x.beam(V(0, 0.6, 0), V(math.cos(a) * 14, 4, math.sin(a) * 14), i % 2 == 0 and red or blue, 0.3, 0.45, true) end
		x.ring(26, spark, 0.7) x.snd("thunder", 0.8, 1.3) x.shake(0.8)
	end)
end, cam = {
	{ 0, V(6, -1.4, -8), V(0, 0.4, 0), 62, false, 0.14 }, { 0.7, V(-4, 0.6, -7.5), V(0, 0.8, 0), 58, false, -0.12 }, { 1.4, V(0.6, 1.6, -6), V(0, 1.2, 0), 50 },
	{ 1.75, V(-2.4, 0.2, -6), V(0, 1.2, 0), 58, true, 0.1 }, { 2.5, V(-2, 0, -10), V(0, 1.4, 0), 68 }, { 3.6, V(2.4, 1.4, -6.4), V(0, 1.2, 0), 46 } } }

------------------------------------------------------------------ the rest of the dancestors and guardians
-- Camera rigs these scenes share; each scene picks the one that suits its beats.
local RIG = {
	orbit = { { 0, V(5, 1.4, 5), V(0, 0.8, 0), 56 }, { 0.8, V(6, 2, -4), V(0, 1, 0), 52 }, { 1.4, V(1.5, 1.4, -6.5), V(0, 1.2, 0), 46 },
		{ 2.0, V(-4, -0.6, -5.5), V(0, 1.2, 0), 62, true, 0.08 }, { 2.6, V(-3, 0, -8), V(0, 1, 0), 60 }, { 3.6, V(2.4, 1.4, -6.4), V(0, 1.2, 0), 45 } },
	face = { { 0, V(0.6, 1.7, -3.6), V(0, 1.5, 0), 38 }, { 1.0, V(-0.6, 1.6, -4.6), V(0, 1.4, 0), 42 }, { 1.35, V(0, 1.4, -8), V(0, 1, 0), 52, true },
		{ 1.95, V(3.6, 0, -6), V(0, 1.2, 0), 60, true, -0.08 }, { 2.6, V(3, 0.4, -8.5), V(0, 1, 0), 58 }, { 3.6, V(-2.4, 1.4, -6.4), V(0, 1.2, 0), 45 } },
	rush = { { 0, V(-3, -1.8, -12), V(0, 0.6, 0), 60, false, 0.06 }, { 0.8, V(2, 0.2, -7), V(0, 1, 0), 58 }, { 1.4, V(0, 1.2, -6), V(0, 1.2, 0), 48 },
		{ 1.8, V(3.4, 1.4, 4.4), V(0, 1, -6), 62, true }, { 2.5, V(2.6, 1.8, 5.4), V(0, 1, -7), 68 }, { 2.6, V(-3, 0.8, -6.6), V(0, 1.2, 0), 52, true },
		{ 3.6, V(-2.3, 1.4, -6.3), V(0, 1.2, 0), 45 } },
}

SEQ.damara = { cover = { "pillar", "8C0012" }, final = "show_slouch", cam = RIG.face, run = function(x) -- time stops, smokes, and ticks backwards
	local ash = Color3.fromRGB(90, 60, 66)
	x.grade({ Saturation = -0.75, Contrast = 0.2, TintColor = Color3.fromRGB(255, 200, 200) }, 0.3)
	x.pose("t_cower", 1.2, true)
	for i = 0, 11 do -- twelve hours, run the wrong way round
		x.at(i * 0.09, function()
			local a = -i / 12 * math.pi * 2
			x.beam(V(math.cos(a) * 4, -2.6, math.sin(a) * 4), V(math.cos(a) * 5.4, -2.6, math.sin(a) * 5.4), x.col, 0.3, 1.5 - i * 0.08)
			x.snd("tick", 0.45, 1.4 - i * 0.07)
		end)
	end
	x.swirl({ n = 7, r = 2.2, h = 9, dur = 1.5, speed = 1, rise = 0.9, color = ash, alpha = 0.45, material = "SmoothPlastic", size = V(0.3, 0.3, 1.2) })
	x.at(1.85, function() x.pose("t_crack", 0.4) x.beam(V(0.8, 1, -1), V(6, 4, -16), x.col, 0.4, 0.4, true) x.snd("shot", 0.6, 0.8) end)
	x.at(2.1, function() x.pose("t_sky", 0.6, true) x.beam(V(-0.8, 1, -1), V(-6, 4, -16), x.col, 0.4, 0.4, true) x.ring(22, x.col, 0.6) x.snd("thunder", 0.6, 1.1)
		x.grade({ Saturation = 0, Contrast = 0, TintColor = WHITE }, 0.4) x.shake(0.5) end)
end }

SEQ.rufioh = { cover = { "sphere", "FFC08A" }, final = "show_cool", cam = RIG.orbit, run = function(x) -- wings out, one long drop of the shoulder
	local wing = hex("FF8A2A")
	x.pose("t_wind", 1.3, true)
	for beat = 0, 2 do -- three wingbeats made of light
		x.at(0.1 + beat * 0.4, function()
			for s = -1, 1, 2 do for f = 0, 3 do
				x.beam(V(s * 0.4, 1.2, 0.6), V(s * (6 - f * 0.6), 4.2 - f * 1.5 - beat * 0.5, 2.2), f % 2 == 0 and wing or x.col, 0.34 - f * 0.05, 0.42, true)
			end end
			x.snd("whoosh", 0.45, 0.8 + beat * 0.1) x.ring(6 + beat * 4, WHITE, 0.5, -2.8, 0.12)
		end)
	end
	x.at(1.9, function() x.pose("t_spin", 0.35, true) x.swirl({ n = 10, r = 4, h = 5, dur = 0.8, speed = 3, color = hex("BFDFFF"), alpha = 0.3 }) end)
	x.at(2.2, function() x.pose("t_throw", 0.5, true) x.beam(V(0, 1, -2), V(0, 1, -24), wing, 0.6, 0.4, true) x.snd("lunge", 0.8) x.shards(12, wing, 12, 0.35, 0.8, 1, "SmoothPlastic") x.shake(0.4) end)
end }

SEQ.kankri = { cover = { "cube", "FF2020" }, final = "show_prim", cam = RIG.face, run = function(x) -- the lecture, with slides
	local words = { "FIRST,", "SECOND,", "FURTHERMORE,", "TO CLARIFY,", "IN SUMMARY," }
	x.pose("show_prim", 1.3, true)
	for i, w in words do
		x.at(0.05 + (i - 1) * 0.22, function()
			x.text(w, x.col, V((i % 2 == 0 and 1 or -1) * (1.6 + i * 0.35), 2.6 - i * 0.35, -0.5), 1.1, 24)
			x.snd("tick", 0.5, 0.8 + i * 0.1)
		end)
	end
	x.at(1.8, function() x.pose("t_raise", 0.5, true) x.highlight(x.col, 0.7, 0.9) x.snd("bass", 0.6, 0.7) end)
	x.at(2.15, function()
		x.pose("t_spin", 0.6, true)
		for i = 0, 8 do local a = i / 9 * math.pi * 2 x.beam(V(0, 0.5, 0), V(math.cos(a) * 13, 0.5, math.sin(a) * 13), x.col, 0.16, 0.6, true) end
		x.ring(26, x.col, 0.8) x.snd("boom", 0.5, 1.2) x.shake(0.4)
	end)
end }

SEQ.meulin = { cover = { "sphere", "FF8FC8" }, final = "show_bouncy", cam = RIG.rush, run = function(x) -- hearts, and a shout you can see
	local pink = hex("FF6FB5")
	x.pose("t_pounce", 0.6, true)
	x.snd("spring", 0.6, 1.3)
	for i = 0, 5 do
		x.at(i * 0.18, function() x.text("♥", i % 2 == 0 and pink or x.col, V(math.cos(i * 2.2) * 3, i % 3, math.sin(i * 2.2) * 3 - 1), 1, 44) x.snd("ping", 0.35, 1.2 + i * 0.12) end)
	end
	x.at(0.7, function() x.pose("t_flex", 0.6, true) end)
	x.at(1.8, function() x.pose("t_cower", 0.3, true) x.motes(20, pink, true, 7, 0.4, 0.25) end)
	x.at(2.15, function()
		x.pose("t_sky", 0.6, true)
		for i = 1, 4 do x.ring(8 + i * 6, i % 2 == 0 and x.col or pink, 0.4 + i * 0.12, -2.8 + i, 0.4) end
		x.snd("boom", 0.7, 1.3) x.snd("glass", 0.4, 0.9) x.shake(0.9)
	end)
end }

SEQ.porrim = { cover = { "pillar", "EFFFF4" }, final = "show_smug", cam = RIG.orbit, run = function(x) -- the ink lights up, then she does
	local jade = hex("2FE08A")
	x.grade({ Brightness = -0.15, Contrast = 0.25 }, 0.4)
	x.pose("t_draw", 1.2, true)
	x.swirl({ n = 6, r = 1.5, h = 6, dur = 1.5, speed = 1.6, rise = 0.5, color = jade, alpha = 0.05, size = V(0.1, 0.1, 1.5) })
	x.cubes({ n = 8, r = 5, h = 5, dur = 1.3, speed = 0.6, size = 0.5, color = x.col, converge = true })
	x.snd("ping", 0.5, 0.6, 2)
	x.at(1.0, function() x.highlight(WHITE, 0.2, 1.4) x.snd("flashbulb", 0.6, 0.8) end)
	for i = 0, 2 do
		x.at(1.8 + i * 0.2, function() x.pose(i % 2 == 0 and "t_slashL" or "t_slashR", 0.25) x.slash(-30 + i * 30, i == 1 and WHITE or jade, 12, 0.35, 0.6, -1.6) x.snd("slash", 0.6, 0.8 + i * 0.1) end)
	end
	x.at(2.45, function() x.ring(22, jade, 0.6) x.flash(8, WHITE, 0.3) x.grade({ Brightness = 0, Contrast = 0 }, 0.4) x.shake(0.3) end)
end }

SEQ.latula = { cover = { "cube", "39E0E0" }, final = "show_bouncy", cam = RIG.rush, run = function(x) -- a combo, scored out loud
	local red = hex("FF3B4E")
	local tricks = { "+100", "+250", "+500", "RAD x4" }
	for i, t in tricks do
		x.at((i - 1) * 0.28, function()
			x.pose(({ "t_spin", "t_pounce", "t_wind", "t_flex" })[i], 0.26, true)
			local a = i * 1.7
			x.beam(V(math.cos(a) * 5, -2.5, math.sin(a) * 5), V(math.cos(a + 1.7) * 5, -2.5, math.sin(a + 1.7) * 5), i % 2 == 0 and red or x.col, 0.4, 0.5, true)
			x.text(t, i % 2 == 0 and red or hex("39E0E0"), V(i - 2.5, 2 + i * 0.3, -1), 0.9, 26 + i * 3)
			x.snd("ping", 0.45, 0.9 + i * 0.2) x.shards(5, hex("FFD34D"), 7, 0.16, 0.4, -2.5)
		end)
	end
	x.at(1.85, function() x.pose("t_pounce", 0.3, true) x.snd("spring", 0.7, 0.9) end)
	x.at(2.2, function() x.pose("t_flex", 0.5, true) x.text("NEW HIGH SCORE", hex("39E0E0"), V(0, 3.2, 0), 1.2, 34) x.ring(24, red, 0.6) x.ring(16, hex("39E0E0"), 0.5) x.snd("victory", 0.45, 1.2) x.snd("land", 0.8) x.shake(0.5) end)
end }

SEQ.aranea = { cover = { "sphere", "FFE79A" }, final = "show_prim", cam = RIG.face, run = function(x) -- eight lights, all of them hers
	local gold = hex("FFD84D")
	x.pose("show_prim", 1.1, true)
	x.snd("ping", 0.5, 0.7, 2)
	for i = 1, 8 do
		x.at(i * 0.11, function() local a = i / 8 * math.pi * 2 x.flash(1.1, i == 8 and hex("2F8FD0") or gold, 1.6 - i * 0.1, V(math.cos(a) * 3.4, 1 + math.sin(a) * 2.4, 1.2)) x.snd("tick", 0.4, 0.8 + i * 0.08) end)
	end
	x.at(0.9, function() x.grade({ Brightness = 0.2, Contrast = 0.2, TintColor = Color3.fromRGB(255, 240, 200) }, 0.4) end)
	x.at(1.8, function() x.pose("t_raise", 0.5, true) x.cubes({ n = 8, r = 3, h = 3, dur = 0.9, speed = 1.4, size = 0.6, color = hex("2F8FD0"), material = "SmoothPlastic" }) end)
	x.at(2.2, function() x.pose("t_sky", 0.5, true) x.pillar(gold, 0.8, 8) x.ring(28, gold, 0.7) x.snd("flashbulb", 0.8, 0.7) x.snd("bass", 0.5, 0.6) x.grade({ Brightness = 0, Contrast = 0, TintColor = WHITE }, 0.6) end)
end }

SEQ.kurloz = { cover = { "void", "140022" }, final = "show_rigid", cam = RIG.face, run = function(x) -- no sound at all until the very end
	local violet = hex("A04DFF")
	x.grade({ Saturation = -1, Contrast = 0.45, Brightness = -0.1 }, 0.25)
	x.pose("t_flex", 0.5, true)
	x.at(0.45, function() x.pose("t_aim", 0.45, true) -- he leans on a wall that isn't there
		for i = 0, 2 do x.beam(V(-2, i * 1.6 - 1.6, -2.4), V(2, i * 1.6 - 1.6, -2.4), WHITE, 0.05, 0.7) end end)
	x.at(0.95, function() x.pose("show_rigid", 0.5, true) end)
	for i = 1, 6 do x.at(0.8 + i * 0.09, function() x.beam(V(-0.7 + i * 0.2, 1.35, -0.75), V(-0.6 + i * 0.2, 1.65, -0.75), WHITE, 0.05, 0.6) end) end -- stitches
	x.at(2.15, function()
		x.pose("t_slam", 0.6, true)
		x.grade({ Saturation = 0, Contrast = 0, Brightness = 0 }, 0.15)
		x.snd("thunder", 1, 0.6) x.snd("boom", 0.8, 0.7)
		for i = 0, 8 do local a = i / 9 * math.pi * 2 x.beam(V(math.cos(a) * 8, -3, math.sin(a) * 8), V(math.cos(a) * 7, 8, math.sin(a) * 7), violet, 0.4, 0.7, true) end
		x.ring(30, violet, 0.8) x.shake(1)
	end)
end }

SEQ.horuss = { cover = { "smoke", "F4F4F4" }, final = "show_rigid", cam = RIG.rush, run = function(x) -- pressure, pressure, pressure, release
	local brass, steam = hex("D6A24A"), Color3.fromRGB(235, 238, 245)
	x.pose("show_rigid", 1.1, true)
	for i = 0, 4 do -- hoofbeats and pistons
		x.at(i * 0.22, function()
			local s = i % 2 == 0 and 1 or -1
			x.snd("collide", 0.5, 0.7 + i * 0.08) x.shake(0.12 + i * 0.05)
			x.beam(V(s * 2.4, -3, 0.6), V(s * 2.4, 1 + i * 0.5, 0.6), brass, 0.5, 0.35, true)
			x.shards(4, steam, 5, 0.6, 0.6, -2.4, "SmoothPlastic")
		end)
	end
	x.at(1.8, function() x.pose("t_draw", 0.35, true) x.motes(18, brass, true, 6, 0.4, 0.25) x.snd("whoosh", 0.6, 0.7) end)
	x.at(2.2, function() x.pose("t_slam", 0.6, true) x.ring(26, steam, 0.7) x.ring(16, x.col:Lerp(WHITE, 0.3), 0.5) x.shards(16, brass, 13, 0.4, 0.9, -2, "Metal") x.snd("boom", 0.8, 0.8) x.shake(1) end)
end }

SEQ.cronus = { cover = { "smoke", "C77BFF" }, final = "show_cool", cam = RIG.orbit, run = function(x) -- comb, collar, and then actual magic
	local violet, hope = hex("C77BFF"), hex("FFF1A8")
	x.pose("show_cool", 0.6, true)
	x.snd("snap", 0.6) x.at(0.35, function() x.snd("snap", 0.6, 1.1) end)
	x.at(0.5, function() x.pose("t_raise", 0.7, true) end)
	for i = 0, 5 do x.at(0.5 + i * 0.1, function() x.text(i % 2 == 0 and "♪" or "♫", violet, V(math.cos(i) * 3, i * 0.5, math.sin(i) * 3 - 1), 0.9, 40) x.snd("ping", 0.35, ({ 0.8, 1, 1.2, 1, 1.35, 1.6 })[i + 1]) end) end
	x.at(1.8, function() x.pose("t_aim", 0.5, true) x.motes(24, hope, true, 8, 0.4, 0.25) end)
	x.at(2.2, function() x.beam(V(0, 0.9, -1.6), V(0, 1.4, -34), hope, 1.2, 0.6, true) x.beam(V(0, 0.9, -1.6), V(0, 1.4, -34), violet, 0.5, 0.8, true) x.flash(5, WHITE, 0.3, V(0, 0.9, -2)) x.snd("lightning", 0.7, 0.8) x.ring(18, violet, 0.6) x.shake(0.7) end)
end }

SEQ.meenah = { cover = { "water", "FF5CB0" }, final = "show_smug", cam = RIG.rush, run = function(x) -- everything shiny comes to her
	local pink, gold = hex("FF3FA0"), hex("FFD23F")
	x.pose("t_flex", 1.0, true)
	x.motes(34, gold, true, 10, 1.2, 0.35)
	for i = 0, 5 do x.at(i * 0.16, function() x.snd("ping", 0.4, 1.4 + i * 0.1) end) end
	x.at(0.5, function() x.swirl({ n = 10, r = 3, h = 6, dur = 1, speed = 2.5, color = pink, alpha = 0.3, material = "Glass", tighten = true }) x.snd("splash", 0.5, 1.1) end)
	x.at(1.8, function() x.pose("t_draw", 0.3, true) x.snd("unsheath", 0.8, 1.1) end)
	for i = -1, 1 do x.at(2.1 + (i + 1) * 0.06, function() x.beam(V(i * 0.5, 0.8, -1.5), V(i * 3, 1.2, -24), i == 0 and gold or pink, 0.35, 0.45, true) end) end
	x.at(2.1, function() x.pose("t_aim", 0.6, true) x.snd("lunge", 0.9, 0.9) x.ring(24, pink, 0.6) x.shards(10, gold, 10, 0.3, 0.8, 0, "Metal") x.shake(0.7) end)
end }

SEQ.mom = { cover = { "sphere", "FFB6DE" }, final = "show_sway", cam = RIG.orbit, run = function(x) -- appearified in, one glass ahead of you
	local pink = hex("FF6FB5")
	x.pose("show_sway", 0.6, true)
	for i = 0, 3 do x.at(i * 0.3, function() x.ring(5, pink, 0.5, -2.6 + i * 1.7, 0.1) x.cubes({ n = 4, r = 3.2, h = 2, dur = 0.5, speed = 0.3, size = 0.45, color = i % 2 == 0 and pink or WHITE }) x.snd("ping", 0.4, 0.7 + i * 0.25) end) end
	x.at(1.0, function() x.snd("glass", 0.5, 1.3) end)
	x.at(1.8, function() x.pose("t_aim", 0.9, true) x.beam(V(0.4, 1.2, -2), V(0.4, 1.2, -34), pink, 0.05, 0.4) x.snd("tick", 0.7, 1.6) end)
	x.at(2.2, function() x.beam(V(0.4, 1.2, -2), V(0.4, 1.2, -44), pink, 0.9, 0.55, true) x.beam(V(0.4, 1.2, -2), V(0.4, 1.2, -44), WHITE, 0.35, 0.6, true) x.flash(4, WHITE, 0.25, V(0.4, 1.2, -2.4)) x.snd("shot", 0.9, 0.8) x.snd("boom", 0.5, 1.3) x.ring(18, pink, 0.6) x.shake(0.6) end)
end }

SEQ.grandpa = { cover = { "pillar", "9BFF7A" }, final = "show_rigid", cam = RIG.rush, run = function(x) -- out of the jungle, both barrels
	local gold = hex("FFD98A")
	for i = 0, 8 do x.at(i * 0.08, function() x.shards(3, i % 2 == 0 and x.col or hex("6FBF3A"), 8, 0.5, 0.9, -2.5 + i * 0.4, "Grass") end) end
	x.pose("t_pounce", 0.5, true)
	x.snd("whoosh", 0.5, 0.7)
	x.at(0.5, function() x.pose("t_flex", 0.7, true) x.snd("bass", 0.7, 0.6) x.motes(16, gold, false, 7, 0.8, 0.3) end)
	x.at(1.75, function() x.pose("t_aim", 1.0, true) x.snd("snap", 0.9, 0.7) end)
	for i = 0, 1 do x.at(2.0 + i * 0.28, function()
		local s = i == 0 and 0.8 or -0.8
		x.beam(V(s, 1, -2.2), V(s * 2, 1.4, -40), gold, 0.55, 0.45, true) x.flash(4.5, gold, 0.22, V(s, 1, -2.6)) x.shards(6, Color3.fromRGB(200, 200, 200), 5, 0.5, 0.7, 1, "SmoothPlastic")
		x.snd("shot", 1, 0.6 + i * 0.08) x.snd("boom", 0.6, 1) x.shake(0.8)
	end) end
end }

SEQ.dad = { cover = { "smoke", "FFFFFF" }, final = "show_cool", cam = RIG.face, run = function(x) -- shaving cream, a straightened tie, and then the fist
	local cream, ink = hex("FFF6E8"), hex("3A4A6A")
	x.grade({ Saturation = -0.5, Contrast = 0.2 }, 0.3)
	x.pose("t_draw", 0.9, true)
	x.snd("snap", 0.6, 0.8)
	x.swirl({ n = 5, r = 1.8, h = 8, dur = 1.5, speed = 0.7, rise = 1, color = Color3.fromRGB(225, 225, 230), alpha = 0.5, material = "SmoothPlastic", size = V(0.35, 0.35, 1) }) -- pipe smoke
	for i = 1, 3 do x.at(0.2 + i * 0.22, function() x.ring(3 + i, i % 2 == 0 and ink or cream, 0.6, -1 + i, 0.12) x.snd("collide", 0.3, 1 + i * 0.1) end) end
	x.at(1.7, function() x.pose("t_pounce", 0.4, true) x.grade({ Saturation = 0.1, Contrast = 0.1 }, 0.2) x.snd("whoosh", 0.7, 0.6) end)
	x.at(2.1, function()
		x.pose("t_raise", 0.6, true)
		x.beam(V(0.5, -2.8, -1.6), V(0.5, 14, -1.6), cream, 1.4, 0.5, true) x.flash(6, WHITE, 0.25, V(0.5, 2.4, -1.8))
		x.shards(16, hex("FF8FB8"), 12, 0.45, 0.9, 1, "SmoothPlastic") x.shards(10, cream, 9, 0.5, 0.9, 1, "SmoothPlastic") -- cake, naturally
		x.ring(28, ink:Lerp(WHITE, 0.4), 0.7) x.snd("hit", 1, 0.6) x.snd("boom", 0.8, 0.9) x.shake(1) x.grade({ Saturation = 0, Contrast = 0 }, 0.5)
	end)
end }

------------------------------------------------------------------ God Tier ascension prelude (aspect colour)
local function ascend(x)
	local col = x.col:Lerp(WHITE, 0.25)
	x.pose("t_sky", GT_PRE, true)
	x.pillar(col, 1.3, 4)
	GodTiers.wake(x, x.id)
	x.snd("ping", 0.6, 0.5, 2) x.snd("bass", 0.6, 0.45)
	for i = 0, 3 do task.delay(i * 0.22, function() if x.alive then x.ring(4 + i * 2, col, 0.7, -2.8 + i * 1.4) end end) end
	x.grade({ Brightness = 0.12, Contrast = 0.15, TintColor = WHITE:Lerp(x.col, 0.18) }, 0.6)
	task.delay(GT_PRE + Characters.TRANSFORM.O.reveal + 0.1, function() -- the hood and pajamas arrive: a bigger reveal
		if not x.alive then return end
		x.ring(40, col, 0.9, -2.8, 0.4) x.ring(24, WHITE, 0.6, 2)
		x.snd("victory", 0.5, 0.9)
		x.grade({ Brightness = 0, Contrast = 0, TintColor = WHITE }, 0.8)
	end)
end
local GT_CAM = { { 0, V(0, -1.6, -11), V(0, 2.5, 0), 48 }, { GT_PRE, V(0, 0.2, -8), V(0, 2, 0), 52 } }

------------------------------------------------------------------ camera
local function camAt(keys, t)
	local n = #keys
	if t <= keys[1][1] then return keys[1] end
	for i = 1, n - 1 do
		local a, b = keys[i], keys[i + 1]
		if t < b[1] then
			if b[5] then -- the next key is a cut: hold this shot with a slow push
				local k = (t - a[1]) / (b[1] - a[1])
				return { 0, a[2]:Lerp(a[3], k * 0.08), a[3], a[4] - k * 2, false, a[6] }
			end
			local k = smooth((t - a[1]) / (b[1] - a[1]))
			return { 0, a[2]:Lerp(b[2], k), a[3]:Lerp(b[3], k), a[4] + (b[4] - a[4]) * k, false, (a[6] or 0) + ((b[6] or 0) - (a[6] or 0)) * k }
		end
	end
	return keys[n]
end

------------------------------------------------------------------ playback
local running = setmetatable({}, { __mode = "k" })
T.settings = { shake = true } -- wired to UI.settings by FX
function T.active() return active end

function T.play(d, ui)
	local char = d.char
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or running[char] then return end
	local cam = workspace.CurrentCamera
	if (cam.CFrame.Position - root.Position).Magnitude > 200 then return end -- too far away to see
	local seq = SEQ[d.id]
	if not seq then return end
	local x = context(d)
	running[char] = x
	local tl = d.quick and Characters.TRANSFORM.quick or Characters.TRANSFORM[d.form] or Characters.TRANSFORM.O
	local weapon = char:FindFirstChild("Weapon")
	for _, p in weapon and weapon:GetDescendants() or {} do -- the old character's weapon has no place in the new one's entrance
		if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
	end

	if x.mine then active = true end -- before the first beat, so its screen grading applies
	if d.quick then
		cover(x, seq.cover[1], hex(seq.cover[2]), tl.reveal)
		x.at(tl.reveal + 0.3, function() x.pose(seq.final, 0.7, true) end)
	else
		if x.gt then ascend(x) x.shift = GT_PRE end
		seq.run(x)
		cover(x, seq.cover[1], hex(seq.cover[2]), Characters.TRANSFORM.O.reveal)
		x.at(2.75, function() x.pose(x.gt and "god_" .. d.id or seq.final, tl.total - 2.75 - x.shift + 0.6, true) end)
	end

	local mine = x.mine
	local keys = seq.cam
	if x.gt and not d.quick then
		keys = table.clone(GT_CAM)
		for _, k in seq.cam do table.insert(keys, { k[1] + GT_PRE, k[2], k[3], k[4], k[5], k[6] }) end
	elseif d.quick then
		keys = { { 0, V(-1.5, 1.4, -8), V(0, 1.2, 0), 50 }, { tl.total, V(-2.4, 1.5, -6.5), V(0, 1.2, 0), 46 } }
	end

	local t0, skip, conns = os.clock(), false, {}
	local fov = cam.FieldOfView -- the cinematic owns the FOV; the player gets theirs back at the end
	if mine then
		cam.CameraType = Enum.CameraType.Scriptable
		ui.letterbox(true)
		ui.close()
		table.insert(conns, UserInputService.InputBegan:Connect(function(i, gp)
			if gp then return end
			local ty = i.UserInputType
			if ty == Enum.UserInputType.Keyboard or ty == Enum.UserInputType.Touch or ty == Enum.UserInputType.MouseButton1
				or ty.Name:sub(1, 7) == "Gamepad" then skip = true end
		end))
		local c = x.c
		task.delay(d.quick and tl.reveal + 0.35 or tl.total - 1.2, function() -- after the cover clears
			if not x.alive then return end
			local first = c.name:match("^(%S+)"):upper()
			if x.gt then
				ui.title("==> BE THE " .. c.classpect:upper() .. ".", "GOD TIER · " .. c.handle, c.color, 2.2)
			else
				ui.title("==> BE " .. first .. ".", c.classpect .. " · " .. c.handle, c.color, 2.2)
			end
		end)
	end

	local function finish()
		for _, cn in conns do cn:Disconnect() end
		if mine and active then
			active = false
			cam.CameraType = Enum.CameraType.Custom
			ui.letterbox(false)
			cc.Enabled, cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = false, 0, 0, 0, WHITE
			blur.Enabled, blur.Size = false, 0
			cam.FieldOfView = fov
		end
	end
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - t0
		if t >= tl.total + 0.05 or not char.Parent then
			x.alive = t < tl.total + 0.05 and char.Parent ~= nil
			running[char] = nil
			finish()
			return
		end
		if not mine or skip then
			if skip and active then finish() end -- the world effects play on; the camera is yours again
			return
		end
		local k = camAt(keys, t)
		local o = x.origin()
		local pos, look = o * k[2], o * k[3]
		local cf = CF(pos, look) * A(0, 0, k[6] or 0)
		if x.shakeMag > 0.01 then
			cf *= CF((math.random() - 0.5) * x.shakeMag, (math.random() - 0.5) * x.shakeMag, 0)
			x.shakeMag *= math.exp(-dt * 7)
		end
		cam.CFrame, cam.FieldOfView = cf, k[4]
	end))
end

-- every character must have a sequence; a missing one would silently fall back to no cinematic
for _, id in Characters.order do assert(SEQ[id], "no transformation sequence for " .. id) end
for _, s in SEQ do
	for i = 2, #s.cam do assert(s.cam[i][1] > s.cam[i - 1][1], "camera keys out of order") end
	assert(Poses.has(s.final), "unknown final pose " .. s.final)
end

return T
