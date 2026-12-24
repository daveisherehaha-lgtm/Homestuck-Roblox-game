--[[ The Beta Kids' own combat presentation: Dave (Time), John (Breath), Rose (Light), Jade (Space).
FX.luau offers every swing, shot, cast and ultimate here first; a kid's kit draws it in their own language instead of the
shared one. Presentation only: the server has already decided every hit, cooldown and number, and nothing here sends back.

  Dave  - short exact cuts drawn as clock arcs, each echoed a beat late; afterimages; the world greys while time stops.
  John  - big wind-ups and hops; air drawn as curling streaks, dust kicked off the ground, the Breath swirl at every landing.
  Rose  - Seer of Light (canon; Void belongs to Roxy). Threads of light pulled from the wands, a Seer's eye that opens,
          the dark drawn in before the light breaks.
  Jade  - space folding: portal hoops on the muzzle, wireframe cubes that collapse and unfold, a starfield, a dolly zoom.

Lines are Beams on one invisible anchor (cheap, crisp, any curve); afterimages are anchored copies of the body's parts. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Strife = require(script.Parent.Strife)
local S = require(script.Parent.Style)

local Kits = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local TAU = math.pi * 2
local player = Players.LocalPlayer
local api -- FX's own helpers (Kits.init)
local folder = Instance.new("Folder")
folder.Name = "HS_Kits"
folder.Parent = workspace
local anchor = Instance.new("Part") -- every beam hangs off this, with its attachments placed in world coordinates
anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.Transparency = true, false, false, false, 1
anchor.Size, anchor.CFrame, anchor.Parent = V(0.2, 0.2, 0.2), CFrame.identity, folder

------------------------------------------------------------------ drawing kit
local OUT, IN = Enum.EasingDirection.Out, Enum.EasingDirection.In
local function tw(o, t, props, style, dir)
	local x = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or OUT), props)
	x:Play()
	return x
end
local hex = B.hex
local function ease(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end

local function att(cf)
	local a = Instance.new("Attachment")
	a.CFrame, a.Parent = cf, anchor
	return a
end
local function beam(a0, a1, color, w, alpha, segs, dark)
	local b = Instance.new("Beam")
	b.Attachment0, b.Attachment1 = a0, a1
	b.Color, b.Width0, b.Width1 = ColorSequence.new(hex(color)), w, w
	b.Transparency = NumberSequence.new(alpha or 0)
	b.LightEmission, b.LightInfluence, b.FaceCamera, b.Segments = dark and 0 or 1, 0, true, segs or 1
	b.Parent = anchor
	return b
end

-- A straight stroke from a to b that thins away over dur.
-- One of any width gets an inked edge, and is flat colour like the page rather than light.
local INKED = 0.4 -- from this wide on
local function stroke(a, b, color, w, dur, alpha, delay)
	local function go()
		local a0, a1 = att(CF(a)), att(CF(b))
		local bm = beam(a0, a1, color, w, alpha)
		tw(bm, dur, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quad, IN)
		Debris:AddItem(bm, dur) Debris:AddItem(a0, dur) Debris:AddItem(a1, dur)
		if w >= INKED then
			bm.LightEmission = 0.3
			local edge = beam(a0, a1, "000000", w + 0.3, 0, 1, true)
			edge.ZOffset = -0.3
			tw(edge, dur, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quad, IN)
			Debris:AddItem(edge, dur)
		end
	end
	if delay then task.delay(delay, go) else go() end
end

-- An arc of a circle in cf's X-Z plane: angle 0 on cf's +X, -pi/2 straight ahead (cf's -Z). Curved beams, at most a
-- quarter turn each, with the Bezier handles that make a quarter of a circle.
-- A broad open one is a swing, and a swing is a crescent: nothing at the ends, fat past the middle where the blade is fastest, flat colour, with a heavy
-- ink edge. (They were bands of light all one width: on a bright floor you could hardly tell you had swung.)
local Arc = {}
Arc.__index = Arc
local function belly(k) return math.sin(math.pi * k ^ 1.35) end
local function arc(cf, r, a0, a1, color, w, alpha, dark)
	local sweep = math.abs(a1 - a0)
	local swung = not dark and w >= INKED and sweep < TAU * 0.9
	local n = math.max(swung and 4 or 1, math.ceil(sweep / (math.pi / 2) - 1e-6))
	local o = setmetatable({ a0 = a0, a1 = a1, n = n, atts = {}, beams = {} }, Arc)
	for i = 0, n do o.atts[i + 1] = att(CFrame.identity) end
	for i = 1, n do o.beams[i] = beam(o.atts[i], o.atts[i + 1], color, w, swung and math.min(alpha or 0, 0.12) or alpha, 10, dark) end
	if swung then
		for i = 1, n do
			local from, to = belly((i - 1) / n), belly(i / n)
			local b, edge = o.beams[i], beam(o.atts[i], o.atts[i + 1], "000000", 0, 0, 10, true)
			b.LightEmission, b.Width0, b.Width1 = 0.3, w * 1.7 * from, w * 1.7 * to
			edge.ZOffset, edge.Width0, edge.Width1 = -0.3, (w * 1.7 + 0.45) * from, (w * 1.7 + 0.45) * to
			table.insert(o.beams, edge)
		end
	end
	o:set(cf, r)
	return o
end
function Arc:set(cf, r, a0, a1)
	self.a0, self.a1 = a0 or self.a0, a1 or self.a1
	local step = (self.a1 - self.a0) / self.n
	local k = 4 / 3 * math.tan(math.abs(step) / 4) * r
	local s = step >= 0 and 1 or -1
	for i = 0, self.n do
		local th = self.a0 + step * i
		local p = cf * V(math.cos(th) * r, 0, math.sin(th) * r)
		local t = cf:VectorToWorldSpace(V(-math.sin(th) * s, 0, math.cos(th) * s))
		if t.Magnitude < 1e-4 then t = cf.RightVector end
		self.atts[i + 1].CFrame = CFrame.fromMatrix(p, t, cf.UpVector)
	end
	for _, b in self.beams do b.CurveSize0, b.CurveSize1 = k, k end
	return self
end
function Arc:color(c) for _, b in self.beams do b.Color = ColorSequence.new(hex(c)) b.LightEmission = 1 end return self end
function Arc:fade(dur, delay)
	task.delay(delay or 0, function()
		for _, b in self.beams do if b.Parent then tw(b, dur, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Cubic, IN) end end -- it stands for a few frames, then it is gone
		task.delay(dur, self.destroy, self)
	end)
	return self
end
function Arc:destroy() for _, b in self.beams do b:Destroy() end for _, a in self.atts do a:Destroy() end end
local function hoop(cf, r, color, w, alpha, dark) return arc(cf, r, 0, TAU, color, w, alpha, dark) end
local UPRIGHT = A(math.pi / 2, 0, 0) -- turns an arc's plane from cf's X-Z into its X-Y (standing, facing along cf's look)

-- Runs step(t) every frame for dur seconds; step returning false ends it early.
local function every(dur, step, done)
	local t0, conn = os.clock(), nil
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		local ok, more = pcall(step, math.min(t, dur))
		if not ok then warn("[Kits]", more) end -- one warning, not one a frame
		if t >= dur or not ok or more == false then
			conn:Disconnect()
			if done then local fine, err = pcall(done) if not fine then warn("[Kits]", err) end end
		end
	end)
end

local function bit(size, cf, color, alpha, mat) -- a small anchored effect part
	return api.part({ Size = size, CFrame = cf, Color = color, Material = mat or "Neon", Transparency = alpha or 0, Parent = folder })
end
local function fadeOut(p, dur, props)
	props = props or {}
	props.Transparency = 1
	tw(p, dur, props, Enum.EasingStyle.Quad, IN)
	Debris:AddItem(p, dur)
end

-- An afterimage: the body's parts frozen where they are, flat in one colour, fading.
local function ghost(char, color, dur, alpha)
	local g = Instance.new("Model")
	local c3 = hex(color)
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.9 and p.Size.Magnitude < 16 then
			local c = p:Clone()
			if not c then continue end
			for _, x in c:GetChildren() do
				if x:IsA("DataModelMesh") then pcall(function() x.TextureId = "" end) else x:Destroy() end
			end
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
			c.Material, c.Color, c.Transparency = Enum.Material.Neon, c3, alpha or 0.6
			if c:IsA("MeshPart") then pcall(function() c.TextureID = "" end) end
			c.Parent = g
		end
	end
	g.Parent = folder
	for _, c in g:GetChildren() do tw(c, dur, { Transparency = 1 }, Enum.EasingStyle.Quad, IN) end
	Debris:AddItem(g, dur)
	return g
end

-- The world's colour bent for anyone close enough to be inside the moment (and only them).
local function grade(center, radius, props, inT, hold, outT)
	local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local from = me and me.Position or workspace.CurrentCamera.CFrame.Position
	if (from - center).Magnitude > radius then return end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Parent = Lighting
	tw(cc, inT, props)
	task.delay(inT + hold, function()
		tw(cc, outT, { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) })
		Debris:AddItem(cc, outT + 0.05)
	end)
end

local function mine(char) return char == player.Character end
local function snd(char, name, vol, pitch, delay) -- full for the one fighting, softer for anyone nearby, nothing far off
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local far = (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
	if not mine(char) and far > 70 then return end
	local v = mine(char) and vol or vol * 0.45
	if delay then task.delay(delay, Strife.sound, name, v, pitch) else Strife.sound(name, v, pitch) end
end
local function pose(char, name, dur) if api.fx.poses then api.fx.poses.play(char, name, dur) end end
local function rootOf(char) return char and char:FindFirstChild("HumanoidRootPart") end
local function flat(root) -- the root's frame with no tilt, standing at its own position
	local l = root.CFrame.LookVector
	return CFrame.lookAt(root.Position, root.Position + V(l.X, 0, l.Z))
end
local FEET = -2.9

local function smoke(pos, color, n, size, speed, life)
	local p = bit(V(0.2, 0.2, 0.2), CF(pos), Color3.new(1, 1, 1), 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Enabled, e.Color, e.LightEmission, e.LightInfluence = false, ColorSequence.new(hex(color)), 0, 1
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.5), NumberSequenceKeypoint.new(1, size) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(life * 0.6, life), NumberRange.new(speed * 0.5, speed), Vector2.new(180, 8)
	e.Drag, e.Acceleration, e.Rotation, e.RotSpeed = 3, V(0, 2, 0), NumberRange.new(0, 360), NumberRange.new(-40, 40)
	e.Parent = p
	e:Emit(n)
	Debris:AddItem(p, life + 0.2)
end

-- The caster's cinematic: anything that wanders between the lens and the kid (an ultimate drags whole crowds in) is
-- hidden for this player until the shot ends.
-- Every ultimate is shot as an [S] page: the command typed in the kid's own colour, comic focus lines through the
-- wind-up, then on the hit one held frame (the camera stops, the picture goes to ink) and the move's name lettered in.
local PAGE = {
	dave = { line = "[S] DAVE: STOP TIME.", hit = 1.75 },
	john = { line = "[S] JOHN: BE THE WIND.", hit = 1.86 },
	rose = { line = "[S] ROSE: SEE THE LIGHT.", hit = 1.4 },
	jade = { line = "[S] JADE: MAKE SPACE.", hit = 1.5 },
}
local HOLD = 0.14 -- the held frame on the hit
local casting -- the ultimate event being filmed (Kits.ultimate)

local function page(d, dur, hit)
	local id = d.char:GetAttribute("CharId")
	local col = S.hex(Characters.list[id].color)
	local gui = S.new("ScreenGui", { Name = "KitPage", ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 40, ResetOnSpawn = false, Parent = player.PlayerGui })
	-- the command, typed
	local panel = S.new("Frame", { Size = UDim2.fromOffset(0, 56), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.new(0, 32, 0.14, 0),
		BackgroundColor3 = S.C.paper, BorderSizePixel = 0, Parent = gui }, { S.border(S.C.ink, 4), S.pad(8) })
	local cmd = S.text({ Text = "", Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, FontFace = S.BOLD, TextSize = S.SIZE.display,
		TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
	local line = PAGE[id].line
	task.spawn(function()
		for i = 1, #line do
			if not gui.Parent then return end
			cmd.Text = line:sub(1, i)
			task.wait(0.025)
		end
	end)
	-- focus lines: thin streaks from the screen edge toward the middle, redrawn every few frames so they crackle
	local lines = {}
	for i = 1, 30 do
		lines[i] = S.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = i % 2 == 0 and S.C.paper or col,
			BorderSizePixel = 0, BackgroundTransparency = 1, Parent = gui })
	end
	local t0, drawn = os.clock(), -1
	local conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t - drawn < 0.13 then return end -- eight a second: a drawing on twos and threes, not a flicker
		drawn = t
		local on = t < hit and math.min(1, t / 0.4) or 0
		local vs = gui.AbsoluteSize -- past the notch of a phone too
		local outer = vs.Magnitude / 2 -- out past the corners
		for i, f in lines do
			local ang = (i + math.random() * 0.6) / #lines * TAU
			local dir = Vector2.new(math.cos(ang), math.sin(ang))
			local inner = (0.3 + math.random() * 0.14) * vs.Y -- where the line stops short of the middle
			local mid = vs / 2 + dir * (inner + outer) / 2 -- a gui turns about its own centre, so place the centre
			f.Position = UDim2.fromOffset(mid.X, mid.Y)
			f.Size = UDim2.fromOffset(outer - inner, 3 + math.random() * 6)
			f.Rotation = math.deg(ang)
			f.BackgroundTransparency = 1 - on * 0.6
		end
	end)
	-- the hit: one inked frame, then the name
	task.delay(hit, function()
		if not gui.Parent then return end
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Saturation, cc.Contrast, cc.Brightness, cc.TintColor = -1, 1.6, 0.1, col:Lerp(Color3.new(1, 1, 1), 0.55)
		cc.Parent = Lighting
		task.delay(HOLD, function() tw(cc, 0.25, { Saturation = 0, Contrast = 0, Brightness = 0, TintColor = Color3.new(1, 1, 1) }) Debris:AddItem(cc, 0.3) end)
		local name = S.text({ Text = (d.name or ""):upper(), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.74),
			Size = UDim2.fromScale(0.9, 0.16), TextScaled = true, FontFace = S.COMIC, TextColor3 = col, Rotation = -4,
			TextXAlignment = Enum.TextXAlignment.Center, Parent = gui })
		local stroke = S.new("UIStroke", { Color = S.C.ink, Thickness = 5, Parent = name })
		local scale = S.new("UIScale", { Scale = 1.7, Parent = name })
		tw(scale, 0.14, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(math.max(0.3, dur - hit - 0.25), function() tw(name, 0.2, { TextTransparency = 1 }) tw(stroke, 0.2, { Transparency = 1 }) end)
	end)
	return function() conn:Disconnect() gui:Destroy() end
end

local filmed -- the floor the last whole cutscene was on
local function film(root, dur, step)
	local hidden = {}
	local d = casting
	local kit = d and PAGE[d.char:GetAttribute("CharId") or ""]
	local hit = kit and kit.hit
	if kit and os.clock() < (Kits.hush or 0) then return end -- a boss is having his page (FX H.phase): one at a time, and his first
	local here = kit and d.char:GetAttribute("CharId") .. tostring(player:GetAttribute("Run")) .. tostring(player:GetAttribute("Floor"))
	if kit and filmed == here and player:GetAttribute("Run") then return end -- the page and the camera go along once a floor. After that the move itself and its card at the side say it (Strife.panel)
	filmed = here
	Kits.paging = kit and os.clock() + dur + HOLD or Kits.paging
	local done = kit and page(d, dur + HOLD, hit)
	api.cinematic(dur + (hit and HOLD or 0), function(k)
		if hit then -- the held frame: time on the lens stops at the hit for HOLD seconds
			local t = k * (dur + HOLD)
			k = (t < hit and t or math.max(hit, t - HOLD)) / dur
		end
		local cf, fov, focus = step(k)
		if cf and root.Parent and (cf.Position - root.Position).Magnitude < 60 then -- whoever it is about stays in the picture, also when somebody knocks them out of it
			local v = cf:PointToObjectSpace(root.Position + V(0, 1, 0)).Unit
			local off, most = math.acos(math.clamp(-v.Z, -1, 1)), math.rad((fov or 70) / 2) * 0.7
			local axis = V(0, 0, -1):Cross(v)
			if off > most and axis.Magnitude > 0.001 then cf *= CFrame.fromAxisAngle(axis.Unit, off - most) end
		end
		local enemies = workspace:FindFirstChild("Enemies")
		if cf and enemies and root.Parent then
			local a, ab = cf.Position, root.Position + V(0, 1, 0) - cf.Position
			local len2 = math.max(ab:Dot(ab), 1)
			for _, e in enemies:GetDescendants() do
				if e:IsA("BasePart") and not hidden[e] then
					local t = math.clamp((e.Position - a):Dot(ab) / len2, 0, 1)
					if t < 0.9 and (a + ab * t - e.Position).Magnitude < 3.5 then
						hidden[e] = true
						e.LocalTransparencyModifier = 1
					end
				end
			end
		end
		if cf and root.Parent and (cf.Position - root.Position).Magnitude < 200 then -- (between the lobby and a floor the lens is thousands of studs off, and a cast stops at 1024) scenery too: a lamp post or a wall between the lens and the kid steps aside
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			local skip = { root.Parent, enemies }
			for _, pl in Players:GetPlayers() do if pl.Character then table.insert(skip, pl.Character) end end
			rp:AddToFilter(skip)
			local to = root.Position + V(0, 1, 0)
			for _ = 1, 4 do
				local hitR = workspace:Spherecast(cf.Position, 1.2, to - cf.Position, rp)
				if not hitR or (hitR.Position - to).Magnitude < 3 then break end
				local all = { hitR.Instance }
				local m = hitR.Instance.Transparency >= 1 and hitR.Instance:FindFirstAncestorOfClass("Model")
				if m and #m:GetChildren() < 16 then all = m:GetDescendants() end -- a building is a stone nobody sees with its picture beside it (client/Moons): both go
				for _, p in all do if p:IsA("BasePart") then hidden[p] = true p.LocalTransparencyModifier = 1 end end
				rp:AddToFilter(hitR.Instance)
			end
		end
		return cf, fov, focus
	end, function()
		for e in hidden do if e.Parent then e.LocalTransparencyModifier = 0 end end
		if done then done() end
	end)
end

local function shot(cam, k, pts, looks) -- camera on a spline through pts, looking along a spline through looks
	return CFrame.lookAt(api.spline(pts, k), api.spline(looks, k))
end

------------------------------------------------------------------ DAVE, Knight of Time
local RED, ORANGE, WHITE, EMBER = "E00707", "FF8A2A", "FFFFFF", "FFD2B0"

-- The Time sigil: a cog with a clock hand. cf looks along the axle; set(a, b) turns the hands (0 = twelve).
local function dial(cf, r, color, alpha)
	local o = { parts = {} }
	o.rim = hoop(cf * UPRIGHT, r, color, r * 0.07, alpha)
	o.hub = hoop(cf * UPRIGHT, r * 0.22, color, r * 0.05, alpha)
	for i = 1, 12 do
		local big = i % 3 == 0
		table.insert(o.parts, bit(V(r * (big and 0.16 or 0.1), r * (big and 0.2 or 0.13), 0.08), cf * A(0, 0, i / 12 * TAU) * CF(0, r * (big and 1.12 or 1.08), 0), hex(color), alpha))
	end
	o.hand = bit(V(r * 0.07, r * 0.82, 0.06), cf, hex(WHITE), alpha)
	o.hand2 = bit(V(r * 0.1, r * 0.55, 0.06), cf, hex(color), alpha)
	table.insert(o.parts, o.hand)
	table.insert(o.parts, o.hand2)
	function o.set(a, b)
		o.hand.CFrame = cf * A(0, 0, -a) * CF(0, r * 0.41, -0.05)
		o.hand2.CFrame = cf * A(0, 0, -(b or a / 12)) * CF(0, r * 0.27, -0.04)
	end
	function o.fade(dur, scatter)
		o.rim:fade(dur) o.hub:fade(dur)
		for _, p in o.parts do
			local out = scatter and (p.Position - cf.Position).Unit * scatter or V()
			fadeOut(p, dur, { CFrame = p.CFrame * A(math.random() * 2, math.random() * 2, 0) + out })
		end
	end
	o.set(0, 0)
	return o
end

-- One cut drawn as a clock arc round the chest: a red band, a white edge, hour ticks along it, and its echo a beat later.
local function cut(char, root, tilt, a0, a1, r, w, echo)
	local cf = flat(root) * CF(0, 0.5, 0) * A(0, 0, tilt)
	arc(cf, r, a0, a1, RED, w, 0.3):fade(0.24)
	arc(cf, r - w * 0.15, a0, a1, WHITE, w * 0.3, 0):fade(0.18)
	for i = 0, 4 do
		local th = a0 + (a1 - a0) * i / 4
		local p = cf * V(math.cos(th) * (r + 0.45), 0, math.sin(th) * (r + 0.45))
		fadeOut(bit(V(0.1, 0.1, 0.75), CFrame.lookAt(p, cf.Position), hex(RED), 0.1), 0.3)
	end
	if echo then
		task.delay(0.2, function()
			arc(cf, r * 1.07, a0, a1, ORANGE, w * 0.55, 0.55):fade(0.26)
			snd(char, "tick", 0.18, 1.5)
		end)
	end
end

local function daveSwing(d)
	local char, root = d.char, rootOf(d.char)
	if not root then return end

	if d.heavy then
		pose(char, "dave_heavy", 0.55)
		local feet = root.Position + V(0, FEET + 0.15, 0)
		local dl = dial(CF(feet) * A(-math.pi / 2, 0, 0), 3.2, RED, 0.2)
		every(0.22, function(t) dl.set(t / 0.22 * TAU, t / 0.22 * TAU / 12) end, function() dl.fade(0.3) end)
		task.delay(0.1, ghost, char, RED, 0.55, 0.5)
		task.delay(0.22, function()
			if not root.Parent then return end
			grade(root.Position, 45, { Saturation = -0.75, Contrast = 0.15 }, 0.05, 0.14, 0.3)
			cut(char, root, 0.08, math.pi - 0.2, TAU + 0.2, 6.2, 0.9, true)
			local cf = flat(root) * CF(0, 0.5, 0)
			for i = 1, 10 do -- time fragments: struck loose, frozen for a breath, then they fall
				local th = math.pi + i / 11 * math.pi
				local p = cf * V(math.cos(th) * 6.2, (math.random() - 0.5) * 1.2, math.sin(th) * 6.2)
				local s = 0.2 + math.random() * 0.35
				local f = bit(V(s, s, 0.05), CF(p) * A(math.random() * 6, math.random() * 6, 0), hex(i % 2 == 0 and WHITE or RED), 0.1)
				task.delay(0.28, fadeOut, f, 0.45, { CFrame = f.CFrame - V(0, 3, 0) })
			end
			snd(char, "slash", 0.3, 0.85)
			snd(char, "tick", 0.3, 1.7, 0.05)
			if mine(char) then api.shake(0.2, 0.15) api.punch(3) end
		end)
		return
	end
	local combo = d.combo or 1 -- two cuts, a thrust, a spin
	pose(char, combo == 3 and "dave_thrust" or combo == 4 and "dave3" or "dave" .. combo, combo == 4 and 0.48 or 0.36)
	snd(char, "slash", 0.2, 1.0 + combo * 0.08)
	if combo == 1 then
		task.delay(0.06, cut, char, root, 0.35, math.pi - 0.3, TAU + 0.4, 4.4, 0.6, true)
	elseif combo == 2 then
		task.delay(0.06, cut, char, root, -0.5, 0.3, -math.pi - 0.3, 4.4, 0.6, true)
	elseif combo == 3 then
		local function lunge(color, w, r) -- the line of the point, with the hours marked off along it
			if not root.Parent then return end
			local o = flat(root) * CF(0, 0.6, 0)
			stroke((o * CF(0, 0, -1.5)).Position, (o * CF(0, 0, -r)).Position, color, w, 0.22, 0.05)
			for i = 1, 4 do
				local p = o * CF(0, 0, -1 - i * (r - 1) / 4)
				stroke((p * CF(-0.5, 0, 0)).Position, (p * CF(0.5, 0, 0)).Position, color, w * 0.3, 0.26, 0.1)
			end
		end
		task.delay(0.06, function() lunge(RED, 0.7, 10) lunge(WHITE, 0.2, 10) end)
		task.delay(0.26, function() lunge(ORANGE, 0.35, 11) snd(char, "tick", 0.18, 1.5) end)
	else
		task.delay(0.08, cut, char, root, 0.05, 0, -TAU, 4.8, 0.7, false)
		for i = 1, 3 do task.delay(0.06 + i * 0.08, function() if root.Parent then ghost(char, i == 2 and ORANGE or RED, 0.35, 0.45 + i * 0.1) end end) end
	end
end

-- A foe his heavy has caught (server/Combat again.stop): a clock over them runs out its last seconds, they are the wrong colour until it does, and
-- then every cut lands at once.
local function daveStopped(d)
	local root = d.model and d.model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local r = math.clamp(root.Size.Y * 0.9, 1.6, 5)
	local at = root.Position
	local towards = workspace.CurrentCamera.CFrame.Position - at
	local cf = CFrame.lookAt(at, at - towards * V(1, 0, 1)) * CF(0, 0, r * 0.7)
	local face = dial(cf, r, ORANGE, 0.15)
	local still = Instance.new("Highlight")
	still.FillColor, still.OutlineColor, still.FillTransparency, still.DepthMode, still.Parent = hex("9A8478"), hex(ORANGE), 0.35, Enum.HighlightDepthMode.Occluded, d.model
	Debris:AddItem(still, d.dur)
	every(d.dur, function(t) face.set(-math.pi / 2 * (1 - t / d.dur) * 3, -0.5 * (1 - t / d.dur)) end, function()
		face.fade(0.3, 2.5)
		for i, a in { 0.6, -0.6, 1.5 } do
			local off = V(math.cos(a), math.sin(a), 0) * r * 1.5
			task.delay((i - 1) * 0.03, stroke, (cf * CF(-off)).Position, (cf * CF(off)).Position, i == 3 and WHITE or RED, 0.6, 0.22, 0)
		end
	end)
	if d.char then
		for i = 1, 3 do snd(d.char, "tick", 0.2, 1.1 + i * 0.12, (i - 1) * d.dur / 3) end
		snd(d.char, "glass", 0.22, 1.4, d.dur)
		snd(d.char, "slash", 0.25, 0.8, d.dur)
	end
end

local daveCast = {
	["Flash Step"] = function(char, root)
		pose(char, "dave1", 0.3)
		local from = root.Position
		for i = 0, 4 do task.delay(i * 0.06, function() if root.Parent then ghost(char, i % 2 == 0 and RED or ORANGE, 0.45, 0.5 + i * 0.07) end end) end
		task.delay(0.3, function() if root.Parent then stroke(from, root.Position, RED, 0.45, 0.3, 0.2) end end)
		snd(char, "lunge", 0.25, 1.25)
		snd(char, "tick", 0.2, 1.4, 0.15)
	end,
	["Caledfwlch Flurry"] = function(char, root)
		pose(char, "dave_flurry", 0.6)
		local face = dial(flat(root) * CF(0, 0.8, -4.2), 2.2, RED, 0.25)
		for i, tilt in { 0.6, -0.6, 1.3, -1.3 } do
			task.delay((i - 1) * 0.1, function()
				if not root.Parent then return end
				cut(char, root, tilt, i % 2 == 1 and math.pi - 0.3 or 0.3, i % 2 == 1 and TAU + 0.3 or -math.pi - 0.3, 3.8, 0.5, i == 4)
				face.set(i * math.pi / 2, i * math.pi / 24)
				snd(char, "slash", 0.2, 0.95 + i * 0.1)
				snd(char, "tick", 0.15, 1.3)
			end)
		end
		task.delay(0.42, face.fade, 0.25)
	end,
	["Rewind"] = function(char, root)
		pose(char, "cast_raise", 0.5)
		ghost(char, ORANGE, 0.7, 0.45)
		local feet = root.Position + V(0, FEET + 0.15, 0)
		local dl = dial(CF(feet) * A(-math.pi / 2, 0, 0), 3.6, ORANGE, 0.2)
		every(0.55, function(t) dl.set(-t * 22, -t * 2) end, function() dl.fade(0.25) end)
		if mine(char) then grade(root.Position, 10, { Saturation = -1, TintColor = Color3.fromRGB(255, 228, 196), Contrast = 0.1 }, 0.08, 0.35, 0.35) end
		for i = 0, 5 do snd(char, "tick", 0.2, 1.6 - i * 0.15, i * 0.06) end
	end,
	["Temporal Duplicate"] = function(char, root)
		pose(char, "cast_raise", 0.5)
		local cf = flat(root) * CF(0, 0.6, 3) * UPRIGHT
		local tear = hoop(cf, 0.1, ORANGE, 0.25, 0.1)
		every(0.4, function(t) tear:set(cf, 0.1 + math.sin(math.min(t / 0.4, 1) * math.pi) * 3.2) end, function() tear:destroy() end)
		snd(char, "tick", 0.25, 0.7)
		snd(char, "whoosh", 0.2, 0.75, 0.1)
	end,
}

local function daveUlt(d, root)
	local char = d.char
	local o, DUR = flat(root), 2.3
	pose(char, "dave_ult", DUR)
	grade(root.Position, 70, { Saturation = -0.85, Contrast = 0.2, TintColor = Color3.fromRGB(255, 214, 200) }, 0.45, 1.3, 0.35)
	snd(char, "tick", 0.5, 0.55)
	snd(char, "whoosh", 0.3, 0.6, 0.05)
	-- the Time sigil rises behind him, its hands running back to twelve
	local big = dial(o * CF(0, 4.4, 2.6), 5.5, RED, 0.2)
	every(0.6, function(t) local a = -((0.6 - t) ^ 2) * 40 big.set(a, a / 6) end, function() big.set(0, 0) end)
	-- fragments hanging in the air: everything here has stopped
	local bits = {}
	for i = 1, 18 do
		local a, r = math.random() * TAU, 4 + math.random() * 11
		local s = 0.25 + math.random() * 0.45
		table.insert(bits, bit(V(s, s, 0.06), CF(root.Position + V(math.cos(a) * r, math.random() * 6 - 1.5, math.sin(a) * r)) * A(math.random() * 6, math.random() * 6, 0), hex(i % 3 == 0 and WHITE or RED), 0.15))
	end
	-- at the freeze: the field becomes a clock face, and one hand sweeps all the way round it
	local feet = root.Position + V(0, FEET + 0.15, 0)
	local face
	task.delay(0.6, function()
		snd(char, "tick", 0.6, 0.9)
		face = { rim = hoop(CF(feet), 26, RED, 0.35, 0.25), ticks = {} }
		for i = 1, 12 do
			local th = i / 12 * TAU
			local a0 = att(CF(feet + V(math.cos(th) * 22.5, 0, math.sin(th) * 22.5)))
			local a1 = att(CF(feet + V(math.cos(th) * 26, 0, math.sin(th) * 26)))
			table.insert(face.ticks, { a0, a1, beam(a0, a1, i % 3 == 0 and WHITE or RED, i % 3 == 0 and 0.7 or 0.4, 0.15) })
		end
		local h0, h1, e0, e1 = att(CF(feet)), att(CF(feet)), att(CF(feet)), att(CF(feet))
		local hand, echo = beam(h0, h1, WHITE, 0.5, 0), beam(e0, e1, ORANGE, 0.35, 0.5)
		every(1.15, function(t)
			local th = -math.pi / 2 + ease(t / 1.1) * TAU
			h1.CFrame = CF(feet + V(math.cos(th) * 25, 0.1, math.sin(th) * 25))
			e1.CFrame = CF(feet + V(math.cos(th - 0.35) * 25, 0.05, math.sin(th - 0.35) * 25))
		end, function() for _, x in { h0, h1, e0, e1, hand, echo } do x:Destroy() end end)
		for i = 1, 4 do snd(char, "tick", 0.3, 1.1 + i * 0.1, i * 0.25) end
	end)
	-- the cut: twelve again, and everything that stopped comes apart
	task.delay(1.75, function()
		if not root.Parent then return end
		big.fade(0.4, 6)
		for _, b in bits do fadeOut(b, 0.4, { CFrame = b.CFrame + (b.Position - root.Position).Unit * 6 }) end
		if face then
			face.rim:fade(0.35)
			for _, t in face.ticks do tw(t[3], 0.3, { Width0 = 0, Width1 = 0 }) Debris:AddItem(t[1], 0.3) Debris:AddItem(t[2], 0.3) Debris:AddItem(t[3], 0.3) end
		end
		cut(char, root, 0.05, 0, -TAU, 7, 1.1, true)
		local wave = hoop(CF(feet), 1, ORANGE, 0.8, 0.1)
		every(0.35, function(t) wave:set(CF(feet), 1 + t / 0.35 * 26) end, function() wave:fade(0.15) end)
		api.flash(root.Position + V(0, 1, 0), WHITE, 8)
		snd(char, "slash", 0.5, 0.75)
		snd(char, "thunder", 0.4, 1.3)
		snd(char, "glass", 0.3, 1.1, 0.05)
		if mine(char) then api.shake(0.5, 0.35) end
	end)
	if mine(char) then
		local pts = { o * V(1.4, 0.9, -5), o * V(5, 2.6, -3.5), o * V(7, 5, 5), o * V(0, 30, 9), o * V(0, 14, 15) }
		local looks = { o * V(0, 1.6, 0), o * V(0, 2.2, 0), o * V(0, 3, 1), o * V(0, -2, -1), o * V(0, 0, 0) }
		film(root, DUR, function(k) return shot(nil, ease(k), pts, looks), 72 - 12 * math.sin(k * math.pi), 8 end)
	end
end

------------------------------------------------------------------ JOHN, Heir of Breath
local BLUE, AIR, GUST, DUST = "0715CD", "D8ECFF", "8FC3FF", "B9AE98"
local DEEP = "2F55FF" -- his own blue, as bright as light can be and still be it

-- The Breath swirl: curls of air unrolling out from a point on the ground.
local function swirl(center, reach, n, dur)
	for i = 1, n do
		local th0 = i / n * TAU
		local a = arc(CF(center), 1, th0, th0 + 1.6, i % 3 == 0 and AIR or i % 3 == 1 and DEEP or GUST, 0.35, 0.15)
		every(dur, function(t)
			local k = t / dur
			local r = 0.6 + reach * 0.45 * ease(k)
			local c = center + V(math.cos(th0 + 0.8 * k), 0, math.sin(th0 + 0.8 * k)) * reach * 0.4 * ease(k)
			a:set(CF(c), r, th0 + k * 1.2, th0 + 1.6 + k * 1.2)
		end, function() a:fade(0.15) end)
	end
end
-- A hammer landing: dust off the ground, a ring of pushed air, the swirl.
local function bonk(char, at, size, light) -- light: the first swing of three. One short stroke of air; the swirl is for what is heavy
	smoke(at + V(0, 0.4, 0), DUST, math.floor(6 + size * 1.2), 1.5 + size * 0.25, 6 + size * 1.5, 0.8)
	if light then
		local th = math.random() * TAU
		for i = 0, 1 do arc(CF(at + V(0, 0.2, 0)), size * (0.75 - i * 0.2), th + i * 2.4, th + i * 2.4 + 1.5, i == 0 and AIR or DEEP, 0.35, 0.1):fade(0.22) end
	else
		local ring = hoop(CF(at + V(0, 0.15, 0)), 0.5, AIR, 0.3 + size * 0.03, 0.1)
		every(0.3, function(t) ring:set(CF(at + V(0, 0.15, 0)), 0.5 + ease(t / 0.3) * size) end, function() ring:fade(0.15) end)
		swirl(at + V(0, 0.2, 0), size, math.clamp(math.floor(size * 0.7), 4, 10), 0.45)
	end
	api.debris(at, DUST, math.clamp(math.floor(size), 4, 12), size)
	snd(char, "collide", 0.3, 1.25 - size * 0.02)
	snd(char, "kerplunk", 0.25, 1.1 - size * 0.02)
end
local function gusts(root, heights, r, a0, a1)
	for i, h in heights do
		task.delay((i - 1) * 0.03, function()
			if not root.Parent then return end
			arc(flat(root) * CF(0, h, 0), r + i * 0.8, a0, a1, i % 2 == 0 and GUST or AIR, 0.3, 0.25):fade(0.3)
		end)
	end
end

local function johnSwing(d)
	local char, root = d.char, rootOf(d.char)
	if not root then return end

	if d.heavy then
		local n = d.combo or 1
		local size = ({ 7, 8, 10 })[n]
		pose(char, n == 1 and "john_heavy" or "john_bounce", 0.5)
		snd(char, "spring", 0.3, 0.85 + n * 0.17, 0.05)
		if d.beat and mine(char) then -- the ring closes on him: press again while it does and he goes straight back up
			local b, land = d.beat, d.over or 0.27
			task.delay(land + b.open, function()
				if not root.Parent then return end
				local ring = hoop(CF(root.Position + V(0, FEET + 0.2, 0)), 6, "4AC925", 0.4, 0.05) -- the pogo ride's own green
				local from = char:GetAttribute("Bounce")
				every(b.close - b.open, function(t)
					if char:GetAttribute("Bounce") ~= from or not root.Parent then return false end
					ring:set(CF(root.Position + V(0, FEET + 0.2, 0)), 6 - 4.6 * t / (b.close - b.open))
				end, function() ring:fade(0.08) end)
			end)
		end
		if mine(char) then char:SetAttribute("Bounce", (char:GetAttribute("Bounce") or 0) + 1) end
		task.delay(0.07, function() -- the updraft he rides up on
			for i = 1, 6 do
				local a = i / 6 * TAU
				local base = root.Position + V(math.cos(a) * 1.6, FEET, math.sin(a) * 1.6)
				stroke(base, base + V(0, 5.5, 0), AIR, 0.22, 0.3, 0.3)
			end
		end)
		task.delay(0.27, function()
			if not root.Parent then return end
			bonk(char, (flat(root) * CF(0, FEET, -4)).Position, size)
			if mine(char) then api.shake(0.25 + n * 0.08, 0.25) api.punch(2 + n) end
		end)
		return
	end
	local combo = d.combo or 1
	if combo == 1 then
		pose(char, "john1", 0.42)
		snd(char, "whoosh", 0.2, 1.3)
		task.delay(0.17, function() if root.Parent then bonk(char, (flat(root) * CF(0, FEET, -4.5)).Position, 5, true) end end)
	elseif combo == 2 then
		pose(char, "john2", 0.4)
		snd(char, "whoosh", 0.22, 1.45)
		task.delay(0.14, gusts, root, { 0.3 }, 4.2, 0.5, -math.pi - 0.4)
	else
		pose(char, "john3", 0.5)
		snd(char, "spring", 0.2, 1.3)
		for i = 0, 3 do
			task.delay(0.08 + i * 0.07, function()
				if not root.Parent then return end
				local th = -i * 1.6
				arc(flat(root) * CF(0, -0.8 + i * 0.6, 0), 4.6, th, th - 2.2, i % 2 == 0 and AIR or GUST, 0.3, 0.2):fade(0.28)
			end)
		end
		snd(char, "whoosh", 0.18, 1.2, 0.15)
		task.delay(0.44, function() if root.Parent then smoke(root.Position + V(0, FEET + 0.4, 0), DUST, 6, 2, 8, 0.6) end end)
	end
end

local johnCast = {
	["Pogo Slam"] = function(char, root)
		pose(char, "john_heavy", 0.5)
		snd(char, "spring", 0.35, 0.9, 0.05)
		task.delay(0.27, function() if root.Parent then bonk(char, (flat(root) * CF(0, FEET, -5.5)).Position, 11) if mine(char) then api.shake(0.35, 0.25) end end end)
	end,
	["Windy Thing"] = function(char, root)
		pose(char, "john3", 0.5)
		local feet = root.Position + V(0, FEET + 0.2, 0)
		for i = 1, 12 do -- streaks spiralling out and up off him
			local th0 = i / 12 * TAU
			local a = arc(CF(feet), 1, th0, th0 + 0.9, i % 2 == 0 and AIR or GUST, 0.3, 0.2)
			every(0.55, function(t)
				local k = ease(t / 0.55)
				a:set(CF(feet + V(0, k * 4 + (i % 3), 0)), 1 + k * 15, th0 + k * 2.4, th0 + 0.9 + k * 2.4)
			end, function() a:fade(0.15) end)
		end
		bonk(char, feet, 16)
		snd(char, "whoosh", 0.3, 0.9)
		snd(char, "whoosh", 0.25, 1.2, 0.12)
	end,
	["Breath Gale"] = function(char, root)
		pose(char, "john2", 0.4)
		task.delay(0.12, function()
			if not root.Parent then return end
			gusts(root, { 0, 0.8 }, 3.5, 0.4, -math.pi - 0.4)
			local o = flat(root)
			for _, deg in { -12, 0, 12 } do
				local dir = (o * A(0, math.rad(deg), 0)).LookVector
				stroke(root.Position + V(0, 0.5, 0) + dir * 2, root.Position + V(0, 0.5, 0) + dir * 22, AIR, 0.35, 0.28, 0.2)
			end
		end)
		snd(char, "whoosh", 0.3, 1.5)
	end,
	["Zephyr Rush"] = function(char, root)
		pose(char, "cast_lunge", 0.4)
		local o = flat(root)
		for i, z in { 4, 12, 20, 28, 36 } do
			task.delay(i * 0.035, function()
				hoop(o * CF(0, 0.3, -z) * UPRIGHT, 3 - i * 0.2, i % 2 == 0 and GUST or AIR, 0.3, 0.15):fade(0.3, 0.05)
			end)
		end
		for _, x in { -1.6, 1.6, 0 } do stroke((o * CF(x, x == 0 and 1.8 or -0.3, -2)).Position, (o * CF(x, x == 0 and 1.8 or -0.3, -40)).Position, AIR, 0.2, 0.35, 0.35) end
		snd(char, "whoosh", 0.3, 1.6)
		snd(char, "lunge", 0.25, 1.2)
	end,
}

local function johnUlt(d, root)
	local char = d.char
	local o, DUR = flat(root), 2.2
	pose(char, "john_ult", DUR)
	grade(root.Position, 70, { TintColor = Color3.fromRGB(222, 236, 255), Saturation = -0.25, Brightness = 0.05 }, 0.3, 1.5, 0.4)
	local feet = root.Position + V(0, FEET + 0.2, 0)
	-- the cyclone: streaks wound round a funnel that tightens as it drags everything in
	local streaks, chips = {}, {}
	for i = 1, 22 do streaks[i] = { a = arc(CF(feet), 4, 0, 0.9, i % 3 == 0 and WHITE or (i % 2 == 0 and AIR or GUST), 0.45, 0.2), h = (i - 1) / 21 * 16, ph = i * 2.4 } end
	for i = 1, 14 do chips[i] = { p = bit(V(0.35, 0.35, 0.35), CF(feet), hex(i % 2 == 0 and DUST or "6E8B5A"), 0, "SmoothPlastic"), ph = i * 0.45, r = 10 + i } end
	local dust = bit(V(1, 0.2, 1), CF(feet), Color3.new(1, 1, 1), 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(hex(DUST)), 26
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 6) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Speed, e.SpreadAngle, e.Drag, e.LightInfluence = NumberRange.new(0.6, 1), NumberRange.new(10, 16), Vector2.new(180, 6), 2, 1
	e.Parent = dust
	every(1.85, function(t)
		local pull = 1.6 - 0.6 * ease(t / 1.6)
		for _, s in streaks do
			local r = (3 + s.h * 0.9) * pull
			local th = s.ph + t * (5 + t * 3)
			s.a:set(CF(feet + V(0, s.h, 0)), r, th, th + 0.9)
		end
		for _, c in chips do
			local th = c.ph + t * 4
			local r = math.max(c.r * (1 - t / 1.8), 2)
			c.p.CFrame = CF(feet + V(math.cos(th) * r, t * 6 + c.ph, math.sin(th) * r)) * A(t * 5, th, 0)
		end
	end, function()
		e.Enabled = false
		Debris:AddItem(dust, 1.2)
		for _, s in streaks do s.a:fade(0.3) end
		for _, c in chips do fadeOut(c.p, 0.4, { CFrame = c.p.CFrame + (c.p.Position - feet).Unit * 10 }) end
	end)
	for i = 0, 3 do snd(char, "whoosh", 0.3, 0.8 + i * 0.18, i * 0.38) end
	-- and down he comes
	task.delay(1.86, function()
		if not root.Parent then return end
		bonk(char, feet, 30)
		api.flash(feet + V(0, 1.5, 0), AIR, 10)
		snd(char, "thunder", 0.35, 1.4)
		if mine(char) then api.shake(0.55, 0.4) end
	end)
	if mine(char) then
		local pts = { o * V(0, 0.3, -15), o * V(13, 4, -6), o * V(10, 10, 9), o * V(-9, 16, 7), o * V(-3, 21, -8), o * V(3, 1, -9.5), o * V(4, 2.4, -13) }
		local looks = { o * V(0, 4, 0), o * V(0, 5, 0), o * V(0, 7, 0), o * V(0, 7, 0), o * V(0, 3, 0), o * V(0, -1, -2), o * V(0, 0, -1) }
		film(root, DUR, function(k) return shot(nil, ease(k), pts, looks), 78, 12 end)
	end
end

------------------------------------------------------------------ ROSE, Seer of Light
local PURPLE, GOLD, PALE, INK = "B536DA", "FFC94D", "FFF3C4", "2A1038"

local function hand(char, left) local h = char:FindFirstChild(left and "LeftHand" or "RightHand") return h and h.Position end
-- A thread of light pulled straight out of a wand and stitched through, with a node that blinks at its end.
local function thread(char, root, left, dir, len)
	local from = hand(char, left) or root.Position
	local to = from + dir * len
	stroke(from, to, GOLD, 0.2, 0.36, 0.05)
	local side = dir:Cross(V(0, 1, 0)).Unit * 0.35
	for i = 1, 6 do
		local a, b = from + dir * len * (i - 1) / 6, from + dir * len * i / 6
		stroke(a + side * (i % 2 == 0 and 1 or -1), b + side * (i % 2 == 0 and -1 or 1), PURPLE, 0.11, 0.3, 0.1)
	end
	local node = bit(V(0.4, 0.4, 0.4), CF(to) * A(0, math.pi / 4, math.pi / 4), hex(PALE), 0)
	fadeOut(node, 0.3, { Size = V(0.05, 0.05, 0.05) })
end
-- The Seer's eye, standing on cf: two lids that part, and a pupil. open(k) sets how far, 0 to 1.
local function eye(cf, w, hmax, color, dark)
	local o = {}
	local up = arc(cf * UPRIGHT, 1, 0, 1, color, w * 0.06, 0.05, dark)
	local dn = arc(cf * UPRIGHT, 1, 0, 1, color, w * 0.06, 0.05, dark)
	local pupil = hoop(cf * UPRIGHT, 0.01, GOLD, w * 0.07, 0.05)
	function o.open(k)
		local h = 0.04 + hmax * k
		local R = (w * w + h * h) / (2 * h)
		local dd, phi = R - h, math.atan2(R - h, w)
		up:set(cf * CF(0, -dd, 0) * UPRIGHT, R, -phi, -(math.pi - phi))
		dn:set(cf * CF(0, dd, 0) * UPRIGHT, R, phi, math.pi - phi)
		pupil:set(cf * UPRIGHT, math.max(0.01, h * 0.55))
	end
	function o.light() up:color(GOLD) dn:color(GOLD) end
	function o.fade(dur) up:fade(dur) dn:fade(dur) pupil:fade(dur) end
	o.open(0)
	return o
end

local function roseSwing(d)
	local char, root = d.char, rootOf(d.char)
	if not root then return end
	local look = flat(root).LookVector
	if d.heavy then
		pose(char, "rose_heavy", 0.55)
		grade(root.Position, 30, { Brightness = -0.2, Saturation = -0.6 }, 0.12, 0.12, 0.3)
		snd(char, "bass", 0.25, 0.55)
		local cf = flat(root) * CF(0, 1.2, -4.5)
		local e = eye(cf, 1.6, 0.9, PURPLE)
		task.delay(0.1, function()
			e.light()
			every(0.15, function(t) e.open(ease(t / 0.15)) end)
			snd(char, "ping", 0.2, 1.4)
		end)
		task.delay(0.28, function()
			if not root.Parent then return end
			for i = -2, 2 do
				local dir = (cf * A(0, i * 0.12, 0)).LookVector
				stroke(cf.Position, cf.Position + dir * math.max((d.len or 20) - 4.5, 2), i == 0 and PALE or GOLD, i == 0 and 0.35 or 0.2, 0.3, 0.05)
			end
			api.flash(cf.Position, PALE, 3)
			e.fade(0.25)
			snd(char, "lightning", 0.18, 1.8)
		end)
		return
	end
	local combo = d.combo or 1
	if combo < 3 then
		pose(char, "rose" .. combo, 0.32)
		task.delay(0.08, function()
			if not root.Parent then return end
			local from = hand(char, combo == 2) or root.Position
			local reach = d.to and d.to - from -- through whoever is there, however short; straight out if nobody is
			if reach and reach.Magnitude > 1 then thread(char, root, combo == 2, reach.Unit, reach.Magnitude + 1) else thread(char, root, combo == 2, look, d.len or 16) end
		end)
		snd(char, "ping", 0.16, 1.65 + combo * 0.1)
		snd(char, "glass", 0.1, 1.6, 0.05)
	else
		pose(char, "rose3", 0.45)
		local cf = flat(root) * CF(0, 0.6, -4)
		local ring = hoop(cf * UPRIGHT, 1.8, PURPLE, 0.14, 0.05)
		for i = 1, 6 do local th = i / 6 * TAU stroke(cf.Position, (cf * CF(math.cos(th) * 1.8, math.sin(th) * 1.8, 0)).Position, GOLD, 0.08, 0.25, 0.1) end
		every(0.3, function(t) if t > 0.18 then ring:set(cf * UPRIGHT, 1.8 * (1 - ease((t - 0.18) / 0.12))) end end, function()
			ring:destroy()
			for i = 1, 8 do local th = i / 8 * TAU stroke(cf.Position, (cf * CF(math.cos(th) * 3.5, math.sin(th) * 3.5, 0)).Position, GOLD, 0.12, 0.25, 0.05) end
			stroke(cf.Position, cf.Position + look * math.max((d.len or 16) - 4, 1), PALE, 0.3, 0.25, 0)
			api.flash(cf.Position, PALE, 2)
		end)
		snd(char, "glass", 0.18, 1.3)
		snd(char, "ping", 0.2, 2.0, 0.3)
	end
end

-- Her stitches stay in whoever they are in, and move with them, until she pulls them or they work loose.
local stitches = setmetatable({}, { __mode = "k" }) -- model -> { a stitch's beams and their ends }
local function unstitch(model)
	for _, x in stitches[model] or {} do x:Destroy() end
	stitches[model] = nil
end
local function roseStitch(d)
	local root = d.model and d.model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if d.n == 1 then unstitch(d.model) end
	local set = stitches[d.model] or {}
	stitches[d.model] = set
	local h = root.Size.Y
	local y = (d.n - 1.5) * 0.55
	for _, s in { 1, -1 } do -- a cross-stitch, on both sides of them so it is seen from anywhere
		for _, z in { -0.62, 0.62 } do
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = V(-0.45 * s, y - 0.3, 0) * h * 0.5 + V(0, 0, z * h), V(0.45 * s, y + 0.3, 0) * h * 0.5 + V(0, 0, z * h)
			a0.Parent, a1.Parent = root, root
			local b = beam(a0, a1, s == 1 and GOLD or PURPLE, 0.16)
			for _, x in { b, a0, a1 } do table.insert(set, x) Debris:AddItem(x, d.dur) end
		end
	end
end
local function roseUnpick(d)
	local from = hand(d.char, false)
	for _, model in d.models do
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if model then unstitch(model) end
		if not (root and from) then continue end
		local at = root.Position
		stroke(from, at, GOLD, 0.28, 0.3, 0) -- the thread goes taut, and everything comes out along it
		local back = (from - at).Magnitude > 0.1 and (from - at).Unit or V(0, 1, 0)
		for i = 1, 6 do
			local out = (back + V(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * 1.6).Unit
			stroke(at, at + out * (3 + math.random() * 2.5), i % 2 == 0 and PURPLE or GOLD, 0.16, 0.3, 0.05)
		end
	end
	snd(d.char, "snap", 0.22, 1.5)
end

local roseCast = {
	["Needle Volley"] = function(char, root)
		pose(char, "rose3", 0.45)
		task.delay(0.15, function()
			if not root.Parent then return end
			local o = flat(root)
			for i, deg in { -15, -5, 5, 15 } do thread(char, root, i <= 2, (o * A(0, math.rad(deg), 0)).LookVector, 12) end
		end)
		snd(char, "glass", 0.2, 1.5)
	end,
	["Seer's Insight"] = function(char, root)
		pose(char, "rose_heavy", 0.55)
		local feet = root.Position + V(0, FEET + 0.12, 0)
		local function branch(p, th, len, depth)
			local q = p + V(math.cos(th), 0, math.sin(th)) * len
			stroke(p, q, depth == 0 and GOLD or PALE, 0.16 - depth * 0.03, 0.6, 0.1, depth * 0.09 + 0.05)
			if depth < 2 then
				branch(q, th - 0.45, len * 0.72, depth + 1)
				branch(q, th + 0.45, len * 0.72, depth + 1)
			end
		end
		for i = 1, 6 do branch(feet, i / 6 * TAU + math.random() * 0.3, 8, 0) end
		local e = eye(flat(root) * CF(0, 4.4, 0), 1, 0.55, GOLD)
		every(0.25, function(t) e.open(ease(t / 0.25)) end, function() e.fade(0.5) end)
		snd(char, "glass", 0.22, 1.2)
		snd(char, "ping", 0.18, 1.5, 0.1)
		snd(char, "ping", 0.16, 1.8, 0.2)
	end,
	["Light Lance"] = function(char, root)
		pose(char, "rose3", 0.45)
		local o = flat(root)
		local from = root.Position + V(0, 0.6, 0)
		stroke(from, from + o.LookVector * 40, GOLD, 0.08, 0.3, 0.2) -- the path she has already seen it take
		task.delay(0.12, stroke, from, from + o.LookVector * 30, PALE, 0.5, 0.2, 0)
		snd(char, "ping", 0.22, 2.0)
		snd(char, "lightning", 0.12, 1.6, 0.1)
	end,
	["Fortune's Favour"] = function(char, root)
		pose(char, "cast_raise", 0.5)
		local motes = {}
		for i = 1, 5 do motes[i] = bit(V(0.35, 0.35, 0.35), root.CFrame, hex(i % 2 == 0 and PALE or GOLD), 0) end
		every(1.1, function(t)
			if not root.Parent then return false end
			for i, m in motes do
				local th = i / 5 * TAU + t * 3
				m.CFrame = CF(root.Position + V(math.cos(th) * 2.2, 0.6 + math.sin(t * 4 + i) * 0.3, math.sin(th) * 2.2)) * A(t * 3, th, math.pi / 4)
			end
		end, function() for _, m in motes do fadeOut(m, 0.3, { CFrame = m.CFrame + V(0, 3, 0) }) end end)
		for i = 1, 5 do snd(char, "ping", 0.14, 1.1 + i * 0.18, (i - 1) * 0.08) end
	end,
}

local function roseUlt(d, root)
	local char = d.char
	local o, DUR = flat(root), 2.2
	pose(char, "rose_ult", DUR)
	-- the lights go out first
	grade(root.Position, 70, { Brightness = -0.35, Saturation = -1, Contrast = 0.35, TintColor = Color3.fromRGB(226, 214, 255) }, 0.45, 0.9, 0.06)
	snd(char, "bass", 0.45, 0.5)
	snd(char, "glass", 0.22, 0.7, 0.5)
	local dark = bit(V(1, 0.2, 1), CF(root.Position + V(0, FEET + 0.3, 0)), Color3.new(1, 1, 1), 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate, e.LightInfluence, e.LightEmission = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(hex(INK)), 14, 1, 0
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 4) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Speed, e.SpreadAngle, e.Acceleration = NumberRange.new(1, 1.6), NumberRange.new(1, 3), Vector2.new(70, 70), V(0, 1.5, 0)
	e.Parent = dark
	-- the glyph is drawn round her like a pen going round a page, rays set one by one, and an eye in it, shut
	local gcf = o * CF(0, 6, 1.5)
	local rim = arc(gcf * UPRIGHT, 5.5, -math.pi / 2, 3 * math.pi / 2, GOLD, 0.22, 0.1) -- built whole, so it has all four quarters
	rim:set(gcf * UPRIGHT, 5.5, -math.pi / 2, -math.pi / 2 + 0.01)
	every(0.9, function(t) rim:set(gcf * UPRIGHT, 5.5, -math.pi / 2, -math.pi / 2 + 0.01 + ease(t / 0.9) * (TAU - 0.01)) end)
	for i = 1, 12 do
		local th = i / 12 * TAU
		task.delay(0.1 + i * 0.06, stroke, (gcf * CF(math.cos(th) * 6, math.sin(th) * 6, 0)).Position, (gcf * CF(math.cos(th) * 7.6, math.sin(th) * 7.6, 0)).Position, i % 3 == 0 and PALE or GOLD, 0.2, 1.3 - i * 0.06, 0.1)
	end
	local seer = eye(gcf, 3.2, 1.6, PURPLE)
	task.delay(1.1, function()
		seer.light()
		every(0.2, function(t) seer.open(ease(t / 0.2)) end)
		snd(char, "ping", 0.3, 1.0)
	end)
	-- and then it opens: light everywhere at once
	task.delay(1.4, function()
		e.Enabled = false
		Debris:AddItem(dark, 1.8)
		if not root.Parent then return end
		grade(root.Position, 70, { Brightness = 0.3, Saturation = 0.15, TintColor = Color3.fromRGB(255, 246, 218) }, 0.05, 0.12, 0.7)
		if mine(char) and api.fx.ui then api.fx.ui.tint(Color3.new(1, 1, 1), 0.3) end
		local feet = root.Position + V(0, FEET + 0.15, 0)
		for i = 1, 18 do
			local th = i / 18 * TAU
			stroke(feet, feet + V(math.cos(th), 0, math.sin(th)) * 28, i % 2 == 0 and PALE or GOLD, 0.5, 0.55, 0.05)
		end
		local wave = hoop(CF(feet), 1, PALE, 0.6, 0.1)
		every(0.35, function(t) wave:set(CF(feet), 1 + ease(t / 0.35) * 28) end, function() wave:fade(0.2) end)
		api.flash(gcf.Position, PALE, 10)
		rim:fade(0.4)
		seer.fade(0.4)
		snd(char, "lightning", 0.45, 1.5)
		snd(char, "ping", 0.3, 2.2)
		if mine(char) then api.shake(0.3, 0.25) end
	end)
	if mine(char) then
		local a = { o * V(2, 0.6, 14), o * V(3, 2.6, 8), o * V(0.9, 3.4, -4.6) }
		local la = { o * V(0, 5, 0), o * V(0, 5, 0), o * V(0, 3.6, 0) }
		local b = { o * V(0, 11, -22), o * V(0, 8, -18) }
		local lb = { o * V(0, 2, 0), o * V(0, 2.5, 0) }
		film(root, DUR, function(k)
			if k < 0.64 then return shot(nil, ease(k / 0.64), a, la), 60, 6 end
			return shot(nil, ease((k - 0.64) / 0.36), b, lb), 75, 18
		end)
	end
end

------------------------------------------------------------------ JADE, Witch of Space
local GREEN, DEEP, STAR = "4AC925", "0B3D16", "E9FFE0"

-- A wireframe cube: twelve edges, scaled and turned as one model.
local function cube(cf, size, color)
	local m = Instance.new("Model")
	local h, t = size / 2, size * 0.035
	for _, axis in { V(1, 0, 0), V(0, 1, 0), V(0, 0, 1) } do
		for _, s in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
			local off = axis.X == 1 and V(0, s[1] * h, s[2] * h) or (axis.Y == 1 and V(s[1] * h, 0, s[2] * h) or V(s[1] * h, s[2] * h, 0))
			local sz = V(axis.X == 1 and size or t, axis.Y == 1 and size or t, axis.Z == 1 and size or t)
			api.part({ Size = sz, CFrame = cf * CF(off), Color = color, Material = "Neon", Parent = m })
		end
	end
	m.WorldPivot = cf
	m.Parent = folder
	return m
end
local function fold(m, at, dur, from, to, spin, done) -- scale a cube model from `from` to `to`, turning
	every(dur, function(t)
		local k = t / dur
		m:ScaleTo(math.max(0.02, from + (to - from) * (to < from and k * k or ease(k))))
		m:PivotTo(CF(at) * A(k * spin, k * spin * 0.7, 0))
	end, function() if done then done() else m:Destroy() end end)
end
local function portal(at, dir, r, color, dur)
	local cf = CFrame.lookAt(at, at + dir) * UPRIGHT
	local h = hoop(cf, 0.1, color, 0.18, 0.05)
	every(dur, function(t) h:set(cf, 0.1 + r * ease(t / dur * 2)) end, function() h:fade(0.12) end)
end

local function jadeShot(d)
	local char = d.char
	if d.wait then -- the aimed shot: she drops to one knee, and rings draw in along the barrel's line until it goes
		pose(char, "jade_kneel", d.wait + 0.25)
		snd(char, "tick", 0.2, 1.7)
		snd(char, "bass", 0.18, 1.2, 0.05)
		local target = d.at and d.at:FindFirstChild("HumanoidRootPart")
		local ring
		every(d.wait, function(t)
			local w = char:FindFirstChild("Weapon")
			local m = w and w:FindFirstChild("Muzzle")
			if not m then return end
			local to = target and target.Parent and target.Position or m.Position + d.dir * 30
			if (to - m.Position).Magnitude < 0.5 then return end
			local k = t / d.wait
			local cf = CFrame.lookAt(to, m.Position)
			if target then cf *= CF(0, 0, -target.Size.Z) end
			ring = ring or hoop(cf * UPRIGHT, 4, GREEN, 0.16, 0.05)
			ring:set(cf * UPRIGHT, 4 - 3 * ease(k))
		end, function() if ring then ring:fade(0.15) end end)
	end
	if d.fold and d.out then -- the last round: in through one ring, out through another
		task.delay(0.08, function()
			portal(d.fold, d.out, 1.9, GREEN, 0.3)
			portal(d.fold + d.out * 0.4, d.out, 1.2, STAR, 0.26)
			fold(cube(CF(d.fold), 2.6, hex(GREEN)), d.fold, 0.28, 1, 0.02, 2.4)
		end)
		snd(char, "kerplunk", 0.25, 0.9)
		snd(char, "bass", 0.2, 1.5, 0.05)
	end
	task.delay(d.heavy and (d.wait or 0.22) or 0.08, function() -- FX.RAISED
		local w = char:FindFirstChild("Weapon")
		local m = w and w:FindFirstChild("Muzzle")
		if not m or not d.dir then return end
		local dir = d.dir.Unit
		portal(m.Position + dir * 0.5, dir, (d.heavy or d.fold) and 1.6 or 0.8, GREEN, 0.2)
		if d.fold then return end -- it isn't going that way
		portal(m.Position + dir * 5, dir, d.heavy and 1.1 or 0.55, STAR, 0.18)
		if d.heavy then
			portal(m.Position + dir * 10, dir, 0.8, GREEN, 0.18)
			local ripple = bit(V(1, 1, 1), CF(m.Position), hex(GREEN), 0.3, "ForceField")
			ripple.Shape = Enum.PartType.Ball
			fadeOut(ripple, 0.3, { Size = V(6, 6, 6) })
			snd(char, "kerplunk", 0.18, 1.6)
		end
	end)
end

local jadeCast = {
	["Rifle Shot"] = function(char, root)
		pose(char, "jade_kneel", 0.5)
		local o = flat(root)
		task.delay(0.08, function()
			if not root.Parent then return end
			local head = char:FindFirstChild("Head")
			if head then api.flash(head.Position + o.LookVector * 0.8, STAR, 1.2) end -- the glint off the scope
			for i, z in { 1.5, 6, 11 } do portal(root.Position + V(0, 0.6, 0) + o.LookVector * z, o.LookVector, 1 - i * 0.2, i == 2 and STAR or GREEN, 0.2) end
		end)
		snd(char, "bass", 0.2, 1.4)
	end,
	["Spread Fire"] = function(char, root)
		pose(char, "shot_rifle", 0.4)
		local o = flat(root)
		for _, deg in { -25, -12.5, 0, 12.5, 25 } do
			local dir = (o * A(0, math.rad(deg), 0)).LookVector
			portal(root.Position + V(0, 0.6, 0) + dir * 4, dir, 0.6, GREEN, 0.2)
		end
		snd(char, "bass", 0.18, 1.6)
	end,
	["Spatial Shift"] = function(char, root)
		pose(char, "jade_fold", 0.45)
		local from = root.Position
		fold(cube(CF(from), 5.5, hex(GREEN)), from, 0.25, 1, 0.02, 2.4)
		snd(char, "bass", 0.25, 1.3)
		local seen = false
		every(0.5, function() -- wherever she comes out, space unfolds there
			if seen or not root.Parent or (root.Position - from).Magnitude < 8 then return end
			seen = true
			local to = root.Position
			local c = cube(CF(to), 6.5, hex(STAR))
			c:ScaleTo(0.02)
			fold(c, to, 0.25, 0.02, 1.2, -2.4, function() for _, p in c:GetChildren() do fadeOut(p, 0.2) end Debris:AddItem(c, 0.25) end)
			local feet = to + V(0, FEET + 0.15, 0)
			local h = hoop(CF(feet), 0.5, GREEN, 0.4, 0.1)
			every(0.3, function(t) h:set(CF(feet), 0.5 + ease(t / 0.3) * 10) end, function() h:fade(0.15) end)
			snd(char, "kerplunk", 0.25, 0.8)
			return false
		end)
	end,
	["Scale Warp"] = function(char, root)
		pose(char, "jade_fold", 0.5)
		local feet = root.Position + V(0, FEET + 0.15, 0)
		for i, half in { 24, 16, 8 } do -- squares of floor folding in on her
			local c = {}
			for j = 1, 4 do c[j] = att(CFrame.identity) end
			local bs = {}
			for j = 1, 4 do bs[j] = beam(c[j], c[j % 4 + 1], i == 2 and STAR or GREEN, 0.3, 0.1) end
			every(0.6, function(t)
				local s = half * (1 - ease(t / 0.6) * 0.92)
				local rot = A(0, t * (i % 2 == 0 and 1.2 or -1.2), 0)
				for j, off in { V(s, 0, s), V(s, 0, -s), V(-s, 0, -s), V(-s, 0, s) } do c[j].CFrame = CF(feet + rot * off) end
			end, function() for _, x in bs do x:Destroy() end for _, x in c do x:Destroy() end end)
		end
		snd(char, "bass", 0.3, 0.7)
		snd(char, "glass", 0.15, 0.7, 0.2)
	end,
}

local function jadeUlt(d, root)
	local char = d.char
	local o, DUR = flat(root), 2.2
	pose(char, "jade_ult", DUR)
	grade(root.Position, 70, { TintColor = Color3.fromRGB(205, 255, 220), Saturation = -0.35, Brightness = -0.12, Contrast = 0.15 }, 0.3, 1.35, 0.3)
	snd(char, "bass", 0.45, 0.45)
	snd(char, "glass", 0.2, 0.6, 0.6)
	local center = root.Position + V(0, 1, 0)
	-- the sky opens out round her
	local stars = {}
	for i = 1, 46 do
		local dir = V(math.random() - 0.5, math.random() * 0.8 - 0.2, math.random() - 0.5).Unit
		local s = 0.25 + math.random() * 0.35
		local p = bit(V(s, s, s), CF(center + dir * (18 + math.random() * 22)), hex(i % 4 == 0 and GREEN or STAR), math.random() * 0.5)
		p.Shape = Enum.PartType.Ball
		stars[i] = p
	end
	-- a sphere of space, ruled in lines, compressed into one point
	local R = 26 -- drawn inside the pull (34) so the whole sphere stays in frame
	local rings = {}
	for i = 0, 2 do table.insert(rings, { a = hoop(CF(center), R, GREEN, 0.3, 0.25), kind = "m", turn = i * math.pi / 3 }) end
	for _, y in { -0.5, 0, 0.5 } do table.insert(rings, { a = hoop(CF(center), R, y == 0 and STAR or GREEN, 0.25, 0.3), kind = "l", y = y }) end
	every(1.5, function(t)
		local s = t < 0.6 and 1 or 1 - ease((t - 0.6) / 0.9) ^ 2 * 0.985
		local spin = A(0, t * 0.5, 0)
		for _, r in rings do
			if r.kind == "m" then
				r.a:set(CF(center) * spin * A(0, r.turn, 0) * A(0, 0, math.pi / 2), R * s)
			else
				r.a:set(CF(center + V(0, r.y * R * s, 0)) * spin, R * s * math.sqrt(1 - r.y * r.y))
			end
		end
	end, function() for _, r in rings do r.a:destroy() end end)
	task.delay(0.6, function() for _, p in stars do tw(p, 0.9, { CFrame = CF(center), Size = V(0.05, 0.05, 0.05) }, Enum.EasingStyle.Quad, IN) Debris:AddItem(p, 0.95) end end)
	task.delay(1.5, function()
		if not root.Parent then return end
		local pt = bit(V(0.3, 0.3, 0.3), CF(center), hex(STAR), 0)
		pt.Shape = Enum.PartType.Ball
		tw(pt, 0.12, { Size = V(3.2, 3.2, 3.2) })
		task.delay(0.12, fadeOut, pt, 0.25, { Size = V(0.2, 0.2, 0.2) })
		local feet = root.Position + V(0, FEET + 0.15, 0)
		local h = hoop(CF(feet), 0.5, GREEN, 0.7, 0.1)
		every(0.35, function(t) h:set(CF(feet), 0.5 + ease(t / 0.35) * 34) end, function() h:fade(0.2) end)
		snd(char, "kerplunk", 0.4, 0.6)
		snd(char, "thunder", 0.35, 1.6)
		if mine(char) then api.shake(0.45, 0.35) end
	end)
	if mine(char) then
		local d0, tan0 = 7, math.tan(math.rad(35))
		film(root, DUR, function(k)
			-- a dolly zoom: the camera backs away as the lens closes, so Jade holds still while the space behind her stretches
			local dist
			if k < 0.62 then dist = d0 + 26 * ease(k / 0.62)
			elseif k < 0.78 then dist = d0 + 26 * (1 - ease((k - 0.62) / 0.16))
			else dist = d0 end
			local fov = math.deg(2 * math.atan(d0 * tan0 / dist))
			return CFrame.lookAt((o * CF(1.2, 1.6, -dist)).Position, (o * CF(0, 1.4, 0)).Position), fov, dist
		end)
	end
end

------------------------------------------------------------------ wiring
local KIT = {
	dave = { swing = daveSwing, cast = daveCast, ult = daveUlt },
	john = { swing = johnSwing, cast = johnCast, ult = johnUlt },
	rose = { swing = roseSwing, cast = roseCast, ult = roseUlt },
	jade = { shot = jadeShot, cast = jadeCast, ult = jadeUlt },
}
local function check(id, k) -- every ability name a kit draws must be a real one, or it would silently fall back to the shared look
	assert(Characters.list[id], "a kit for a character who isn't in the roster: " .. id)
	local names = {}
	for _, f in Characters.list[id].forms do for _, a in f.abilities do names[a.name] = true end end
	for name in k.cast do assert(names[name], id .. "'s kit draws an ability it doesn't have: " .. name) end
end
for id, k in KIT do check(id, k) end

-- The rest of the roster's kits live in their own files (KitsAlpha, KitsTrolls, ...). Each returns a function that
-- takes these drawing tools and Kits.add, so they draw with the same pen without anyone requiring this module back.
Kits.tools = {
	V = V, CF = CF, A = A, TAU = TAU, OUT = OUT, IN = IN, hex = hex, tw = tw, ease = ease, att = att, beam = beam, stroke = stroke,
	arc = arc, hoop = hoop, UPRIGHT = UPRIGHT, every = every, bit = bit, fadeOut = fadeOut, ghost = ghost, grade = grade, mine = mine,
	snd = snd, pose = pose, rootOf = rootOf, flat = flat, FEET = FEET, smoke = smoke, film = film, shot = shot, hand = hand,
	folder = folder, api = function() return api end,
}
function Kits.add(id, k) -- k = { swing = fn(d), shot = fn(d), cast = { [ability name] = fn(char, root) }, ult = fn(d, root), act = { [name] = fn(d) }, page = { line, hit } }
	k.cast = k.cast or {}
	check(id, k)
	KIT[id] = k
	if k.page then PAGE[id] = k.page end
end

local quiet = {} -- colour -> until when: the kit already drew this, so FX skips its shared burst for it
local function kitOf(char) return char and KIT[char:GetAttribute("CharId") or ""] end

function Kits.init(helpers) api = helpers end
function Kits.quiet(color) return color ~= nil and (quiet[color] or 0) > os.clock() end

function Kits.swing(d)
	local k = kitOf(d.char)
	if not (k and k.swing) then return false end
	k.swing(d)
	return true
end
function Kits.shot(d) -- on top of the shared gun handling, which aims the barrel
	local k = kitOf(d.char)
	if k and k.shot then k.shot(d) end
end
function Kits.act(d) -- a moment of a style that isn't a swing or a shot (server/Combat sends "kit")
	local k = kitOf(d.char)
	local f = k and k.act and k.act[d.act]
	if f and rootOf(d.char) then f(d, rootOf(d.char)) end
end
Kits.stitch, Kits.unpick, Kits.stopped = roseStitch, roseUnpick, daveStopped
function Kits.cast(d)
	local k = kitOf(d.char)
	if not k then return false end
	local root = rootOf(d.char)
	if d.ult then
		if d.color then quiet[d.color] = os.clock() + 3 end
		return k.ult ~= nil -- the ultimate event draws all of it
	end
	local f = k.cast[d.name]
	if not (f and root) then return false end
	if d.color then quiet[d.color] = os.clock() + 1.2 end
	f(d.char, root)
	return true
end
function Kits.ultimate(d)
	local k = kitOf(d.char)
	local root = rootOf(d.char)
	if not (k and k.ult and root) then return false end
	Strife.panel(d, false, Characters.list[d.char:GetAttribute("CharId")]) -- the side banner, for everyone: the moment itself is the show
	casting = d
	k.ult(d, root)
	casting = nil
	return true
end

for _, name in { "KitsAlpha", "KitsTrolls", "KitsTrolls2", "KitsAncestors", "KitsAncestors2", "KitsGuardians" } do
	local m = script.Parent:FindFirstChild(name)
	if m then require(m)(Kits.tools, Kits.add) end
end

return Kits
