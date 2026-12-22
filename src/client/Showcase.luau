--[[ SHOWCASE: a sculpted person on a stage of their own, to be looked at properly: every angle, every move, every effect.
Showcase.open("bro") from the F4 admin panel (developers only), once you are past the main menu. It is only on this client and asks the server for nothing.

Each subject has a stage (Bro's is the roof at sunset from act5act2 02766), lit like a portrait: a key high on one side, the sky's
colour in the shadows, and two edges from behind that cut them out of it. Drag to turn round them; HIDE clears the panel away.
The body is the same one the fights use (client/Underlings) and so are the effects (client/Ink). ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Sets)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local U = require(script.Parent.Underlings)
local Ink = require(script.Parent.Ink)
local UI = require(script.Parent.UI)

local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local O = CF(0, 2400, -6000) -- far from the lobby, the lands and the menu's own world
local Showcase = { active = false }

------------------------------------------------------------------ stages. +Z is away from the camera, the subject's feet are at O
local STAGE = {}
--[[ The roof of act5act2 02766, where he is drawn best: a pale roof, a dark red town, and a sunset in flat stripes. Everything far
off is flat colour that no light touches, so the only thing with form in the picture is the person standing in it. ]]
function STAGE.dusk(root)
	local neon = { CanCollide = false, CastShadow = false }
	local function P(size, cf, color, mat, props) return K.part(size, O * cf, S.hex(color), mat or "SmoothPlastic", root, props) end
	local function flat(size, cf, color) -- neon pushes a colour's contrast up: this asks for the one that comes out as told (measured)
		local c = S.hex(color)
		local function ask(v) return (v / 2.32) ^ 0.58 end
		return K.part(size, O * cf, Color3.new(ask(c.R), ask(c.G), ask(c.B)), "Neon", root, neon)
	end
	-- the roof: slabs with a seam between, a kerb, a parapet with its coping
	P(V(64, 2, 48), CF(0, -1.04, 0), "4E453D")
	for x = -3, 3 do for z = -2, 2 do P(V(8.9, 0.3, 8.9), CF(x * 9, -0.15, z * 9), (x + z) % 2 == 0 and "8F8070" or "897A6B") end end
	for side = 0, 3 do
		local at = A(0, side * math.pi / 2, 0) * CF(0, 0, side % 2 == 0 and 23 or 31)
		local long = side % 2 == 0 and 64 or 48
		P(V(long, 1.7, 1), at * CF(0, 0.85, 0), "776A5C")
		P(V(long + 0.6, 0.45, 1.7), at * CF(0, 1.9, 0), "A8957F")
	end
	-- one thing on it, off to the side: a stairhead with its door shut
	P(V(8, 8.5, 7), CF(-22, 4.25, 17), "6E6054")
	P(V(8.8, 0.5, 7.8), CF(-22, 8.7, 17), "A8957F")
	P(V(3.2, 6, 0.2), CF(-22, 3, 13.45), "3B322E")
	-- the sky, in stripes, all the way round
	local SKY = { { 26, "E2500F" }, { 13, "C84B26" }, { 12, "A5483A" }, { 10, "934C50" }, { 10, "835A6E" }, { 10, "6E6390" }, { 12, "5C62A4" }, { 14, "4A63B5" }, { 200, "3066CF" } }
	for side = 0, 7 do
		local y = -14
		local turn = A(0, side * math.pi / 4, 0)
		for _, q in SKY do
			flat(V(252, q[1], 2), turn * CF(0, y + q[1] / 2, 300), q[2])
			y += q[1]
		end
		flat(V(252, 200, 2), turn * CF(0, -114, 299), "7C0A02")
		-- the town: a far row in one colour with stepped tops, a near one with sides and windows
		local rng = Random.new(41 + side)
		for i = -5, 5 do
			local h, w = rng:NextNumber(8, 34), rng:NextNumber(18, 26)
			flat(V(w, 120, 2), turn * CF(i * 20, h - 60, 262), "7C0A02")
			flat(V(w * 0.6, 120, 2), turn * CF(i * 20, h + 4 - 60, 262), "7C0A02")
		end
		for i = -2, 2 do
			local h, w, x = rng:NextNumber(3, 17), rng:NextNumber(17, 24), i * 32 + rng:NextNumber(-3, 3)
			flat(V(w, 120, 2), turn * CF(x, h - 60, 190), "A3402F")
			flat(V(w * 0.38, 120, 2), turn * CF(x + w * 0.31, h - 60, 188.8), "8C2F24")
			flat(V(w + 1.6, 1.6, 2), turn * CF(x, h, 188.6), "B4574A")
			for c = 0, 1 do flat(V(1.7, 3.2, 1), turn * CF(x - w * 0.34 + c * 5.2, h - 7, 188.4), "6A3A44") end
		end
	end
end
--[[ The key comes high from the camera's left, white; the shadows are the blue of the sky. No lamps: under the game's soft lighting a
lamp behind someone tints all of them. That lighting throws no shadows either, so SHADOW below draws his. ]]
local LIGHT = { ClockTime = 9, GeographicLatitude = -10, Brightness = 2.6, ExposureCompensation = 0, ShadowSoftness = 0.1, EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0,
	Ambient = Color3.fromRGB(90, 88, 108), OutdoorAmbient = Color3.fromRGB(90, 88, 108), ColorShift_Top = Color3.fromRGB(16, 9, 2), ColorShift_Bottom = Color3.new(), FogEnd = 1e5 }
local SUN = V(0.59, 0.59, -0.55).Unit -- where that puts it
-- A person's shadow, cut from flat black paper: { joint, joint or a way from the first, width }, laid on the floor along the light.
local SHADOW = { { "hips", "head", 1.55 }, { "armL", "armR", 0.8 }, { "legL", "legR", 0.95 }, { "legL", "shinL", 0.85 }, { "shinL", "footL", 0.95 }, { "legR", "shinR", 0.85 }, { "shinR", "footR", 0.95 },
	{ "footL", V(0, -0.35, -0.8), 0.6 }, { "footR", V(0, -0.35, -0.8), 0.6 }, { "armL", "foreL", 0.6 }, { "foreL", "handL", 0.36 }, { "armR", "foreR", 0.6 }, { "foreR", "handR", 0.36 },
	{ "handL", V(-0.5, -0.72, -0.46).Unit * 4.6, 0.2 }, { "head", V(0, 1.55, 0), 1.2 }, { "head", V(0, 0.9, -1.2), 0.9 } }
local function shadowOf(body, root)
	local joints = {}
	for _, m in body:GetDescendants() do if m:IsA("Motor6D") and not joints[m.Name] then joints[m.Name] = m end end
	local list = {}
	for i, q in SHADOW do
		if joints[q[1]] then list[i] = K.part(V(1, 0.02, 1), O, S.hex("4A4038"), "SmoothPlastic", root, { CanCollide = false, CastShadow = false }) end
	end
	local function at(name, off) local m = joints[name] return m.Part1.CFrame * m.C1 * (off or Vector3.zero) end
	local function lay(p) p = p - SUN * ((p.Y - O.Y) / SUN.Y) return V(p.X, O.Y + 0.02, p.Z) end
	return function(on)
		for i, part in list do
			local q = SHADOW[i]
			local a, b = lay(at(q[1])), lay(type(q[2]) == "string" and at(q[2]) or at(q[1], q[2]))
			local long = (b - a).Magnitude
			part.Transparency = on and 0 or 1
			part.Size = V(q[3], 0.02, long + q[3] * 0.4)
			if long > 0.01 then part.CFrame = CFrame.lookAt((a + b) / 2, b) end
		end
	end, function() for _, p in list do p:Destroy() end end
end
local AIR = { Density = 0, Haze = 0, Glare = 0 }
local function lens(gone) -- the showcase's own picture: a little contrast, and the town out of focus behind them
	local grade = S.new("ColorCorrectionEffect", { Name = "ShowcaseGrade", Contrast = 0.03, Saturation = 0, Parent = Lighting })
	local focus = S.new("DepthOfFieldEffect", { Name = "ShowcaseFocus", FarIntensity = 0.32, NearIntensity = 0, InFocusRadius = 14, FocusDistance = 16, Parent = Lighting })
	table.insert(gone, grade)
	table.insert(gone, focus)
	return focus
end

local SUBJECT = {
	bro = { title = "BRO", color = "F2A400", stage = "dusk", beside = { { "jacknoir", 9.5 }, { "snowman", 4.8 }, { "blackking", -9 } },
		moves = { { "SHADES", "shades" }, { "CAP", "cap" }, { "NECK", "neck" }, { "ENTRANCE", "present" }, { "VICTORY", "victory" } } },
}

------------------------------------------------------------------ camera: { turn round them in degrees, height, look at height, distance, lens }
-- Long lenses, from about his belt: looking a little up at someone is what makes them stand tall.
local VIEW = { { "HERO", -32, 2.6, 4.3, 23, 27 }, { "FRONT", 0, 3.6, 4.2, 23, 27 }, { "SIDE", -90, 3.6, 4.2, 23, 27 }, { "BACK", 160, 3.8, 4.2, 23, 27 }, { "FACE", -22, 6.5, 6.85, 9.5, 20 }, { "SWORD", 42, 4.2, 4.9, 12.5, 30 }, { "FEET", -30, 1.7, 1.1, 10, 28 } }
local close
function Showcase.close() if close then close() end end

function Showcase.open(kind)
	if Showcase.active or UI.menuOpen or not SUBJECT[kind] then return false end -- the main menu has the camera and the keys
	local sub = SUBJECT[kind]
	local gui = S.new("ScreenGui", { Name = "Showcase", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 300, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	Showcase.active = true
	UI.menuOpen = true

	-- everything borrowed is put back by close()
	local cam, conns, root, steps, extras, own = workspace.CurrentCamera, {}, Instance.new("Folder"), {}, {}, {}
	root.Name, root.Parent = "Showcase", workspace
	local was = { type = cam.CameraType, fov = cam.FieldOfView, light = {}, air = {}, guis = {} }
	local atm, post = Lighting:FindFirstChildOfClass("Atmosphere"), {}
	for _, e in Lighting:GetChildren() do if e:IsA("PostEffect") then post[e] = e.Enabled end end -- bloom and tints would lie about his colours
	for k, v in LIGHT do was.light[k] = Lighting[k] Lighting[k] = v end
	if atm then for k, v in AIR do was.air[k] = atm[k] atm[k] = v end end
	for _, g in gui.Parent:GetChildren() do if g ~= gui and g:IsA("ScreenGui") and g.Enabled then g.Enabled = false table.insert(was.guis, g) end end
	for _, p in workspace:GetChildren() do -- the land's weather follows the camera (client/Main); not up here
		local e = p:GetAttribute("Offset") and p:FindFirstChildOfClass("ParticleEmitter")
		if e and e.Enabled then e.Enabled = false e:Clear() was.weather = e end
	end
	STAGE[sub.stage](root, steps)
	local focus = lens(own)

	local body, shade, unshade
	local at, yaw, speed, mode, circle = V(0, 0, 0), 0, 0, "stand", 0
	local function fresh()
		body = U.new(kind, 1)
		at, yaw, speed, mode = Vector3.zero, 0, 0, "stand"
		body:PivotTo(O)
		body.Parent = root
		if unshade then unshade() end
		shade, unshade = shadowOf(body, root)
	end
	close = function()
		close = nil
		for _, c in conns do c:Disconnect() end
		gui:Destroy()
		root:Destroy()
		for _, e in own do e:Destroy() end
		for k, v in was.light do Lighting[k] = v end
		if atm then for k, v in was.air do atm[k] = v end end
		for e, on in post do e.Enabled = on end
		for _, g in was.guis do if g.Parent then g.Enabled = true end end
		if was.weather then was.weather.Enabled = true end
		cam.CameraType, cam.FieldOfView = was.type, was.fov
		Showcase.active, UI.menuOpen = false, false
	end

	-- where they go: back to the middle and facing you, or round the roof at a walk or a run
	local PACE = { walk = 7, run = 22 }
	local function step(dt)
		local want, face
		if PACE[mode] then
			local r = mode == "run" and 13 or 8
			circle += dt * PACE[mode] / r
			local goal = V(math.sin(circle) * r, 0, 4 - math.cos(circle) * r * 0.75)
			want, face = PACE[mode], goal - at
			if face.Magnitude < 2 then circle += dt * 0.6 end
		else
			local d = -at
			if d.Magnitude > 0.35 then want, face = math.min(7, d.Magnitude * 2.2 + 0.8), d else want, face = 0, V(0, 0, -1) end
		end
		speed += math.clamp(want - speed, -46 * dt, 30 * dt)
		local to = math.atan2(-face.X, -face.Z)
		yaw += math.clamp((to - yaw + math.pi) % TAU - math.pi, -5 * dt, 5 * dt)
		at += CFrame.Angles(0, yaw, 0).LookVector * speed * dt
		body:PivotTo(O * CF(at) * A(0, yaw, 0))
	end

	local look = { turn = -32, high = 2.6, aim = 4.3, far = 23, fov = 27, low = 1 }
	local goal = table.clone(look)
	local eye = Vector3.zero -- who the camera follows, a little behind them
	table.insert(conns, RunService.PreRender:Connect(function(dt)
		dt = math.min(dt, 0.1)
		if body and body.Parent and not body:GetAttribute("Down") then step(dt) end
		if body and body.Parent then shade(true) elseif unshade then unshade() unshade = nil end
		for _, f in steps do f(os.clock()) end
		for e in post do e.Enabled = false end -- every frame: the land you stand in keeps setting its own
		local k = 1 - math.exp(-dt * 7)
		for n, v in goal do look[n] += (v - look[n]) * k end
		eye = eye:Lerp(at, 1 - math.exp(-dt * 9))
		local a = math.rad(look.turn + 2.5 * math.sin(os.clock() * 0.22)) -- never quite still
		focus.FocusDistance = look.far
		local aim = eye + V(0, look.aim, 0)
		cam.CameraType = Enum.CameraType.Scriptable
		local wide = math.clamp(1.5 / (cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)), 1, 1.8) -- a phone held upright needs more lens
		cam.CFrame = O * CFrame.lookAt(aim + V(math.sin(a) * look.far, look.high - look.aim, -math.cos(a) * look.far), aim - V(0, look.far * math.tan(math.rad(look.fov / 2)) * 0.24 * look.low, 0)) -- low: how much of the bottom the panel is over
		cam.FieldOfView = math.min(look.fov * wide, 90)
	end))
	table.insert(conns, UserInputService.InputChanged:Connect(function(i, gp)
		if gp then return end
		local held = i.UserInputType == Enum.UserInputType.Touch or (i.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
		if held then
			goal.turn -= i.Delta.X * 0.4
			goal.high = math.clamp(goal.high + i.Delta.Y * 0.03, 0.6, 13)
		elseif i.UserInputType == Enum.UserInputType.MouseWheel then
			goal.far = math.clamp(goal.far - i.Position.Z * 1.2, 6, 40)
		end
	end))

	-- the panel
	local W, H = 720, 156
	local holder = S.new("Frame", { Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), BackgroundTransparency = 1, Parent = gui })
	Kit.fit(S.new("UIScale", { Parent = holder }), W, H, 32)
	local _, page = S.window({ Size = UDim2.fromScale(1, 1), Parent = holder }, sub.title, S.hex(sub.color), Showcase.close)
	local function row(y, name, list)
		S.text({ Text = name, FontFace = S.COMIC, TextSize = S.SIZE.heading, Size = UDim2.fromOffset(64, 32), Position = UDim2.fromOffset(12, y), Parent = page })
		local w = math.floor((W - 88 - 4 * (#list - 1)) / #list)
		for i, q in list do
			S.button({ Text = q[1], TextSize = S.SIZE.caption, Size = UDim2.fromOffset(w, 32), Position = UDim2.fromOffset(76 + (i - 1) * (w + 4), y), Parent = page }, q[2])
		end
	end
	local views, moves = {}, { { "STAND", function() mode = "stand" end }, { "WALK", function() mode = "walk" end }, { "RUN", function() mode = "run" end } }
	for _, v in VIEW do
		table.insert(views, { v[1], function() goal = { turn = look.turn + ((v[2] - look.turn + 180) % 360 - 180), high = v[3], aim = v[4], far = v[5], fov = v[6], low = goal.low } end })
	end
	table.insert(views, { "LINE-UP", function() -- next to the ones that set the standard
		if #extras > 0 then for _, m in extras do m:Destroy() end table.clear(extras) return end
		for _, q in sub.beside do
			local m = U.new(q[1], 1)
			m:PivotTo(O * CF(q[2], 0, 3))
			m.Parent = root
			table.insert(extras, m)
		end
		goal = { turn = 0, high = 10.5, aim = 6.6, far = 46, fov = 30, low = goal.low }
	end })
	for _, m in sub.moves do table.insert(moves, { m[1], function()
		mode = "stand"
		U.play(body, m[2])
		if m[2] == "present" then Ink.arrive(body) task.delay(1.5, Ink.shine, body, 1.5) end
	end }) end
	local busy = false
	local function strife(fn) return function() if not busy and body.Parent then fn() end end end
	local fights = {
		{ "SWING", strife(function() U.attack(body, 0.35) Ink.slash(body, 0.35) Ink.ring((body.PrimaryPart.CFrame * CF(0, 0, -4)).Position, 8, 0.35) end) },
		{ "FLASH STEP", strife(function()
			local from = at
			at = at.Magnitude > 5 and Vector3.zero or V(at.X < 0 and 9 or -9, 0, 5)
			Ink.step(body, O * from, O * at)
			body:PivotTo(O * CF(at) * A(0, yaw, 0))
		end) },
		{ "HIT", strife(function() U.hurt(body) Ink.hit((body.PrimaryPart.CFrame * CF(0, 4.6, -0.8)).Position, 1.5) end) },
		{ "BEATEN", strife(function()
			busy = true
			local b = body
			b:SetAttribute("Down", true)
			U.die(b)
			Ink.hit((b.PrimaryPart.CFrame * CF(0, 4.6, -0.8)).Position, 3.4)
			Ink.leave(b, 2.6)
			task.delay(4, function() busy = false if close then fresh() Ink.arrive(body) end end)
		end) },
	}
	row(12, "LOOK", views)
	row(48, "MOVE", moves)
	row(84, "STRIFE", fights)

	-- HIDE: nothing but the picture. Any click or tap brings the panel back
	local back = S.new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = gui })
	S.button({ Text = "HIDE", TextSize = S.SIZE.caption, Size = UDim2.fromOffset(64, 24), Position = UDim2.new(1, -72, 0, -28), Parent = holder }, function()
		holder.Visible, back.Visible, goal.low = false, true, 0
	end)
	back.Activated:Connect(function() holder.Visible, back.Visible, goal.low = true, false, 1 end)
	fresh()
	eye = at
	return true
end

return Showcase
