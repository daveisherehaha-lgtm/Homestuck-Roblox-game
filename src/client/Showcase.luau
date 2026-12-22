--[[ SHOWCASE: a sculpted person on a stage of their own, to be looked at properly: every angle, every move, every effect.
Showcase.open("bro") from the F4 admin panel (developers only), once you are past the main menu. It is only on this client and asks the server for nothing.

Each subject has a stage (Bro's is the roof from [S] Dave: Strife, with its spiral sun), lit from the camera's side with a warm
edge from behind, so that neither white cloth nor black trousers lose their shape. Drag to turn round them.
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
function STAGE.roof(root, steps)
	local function P(size, cf, color, mat, props) return K.part(size, O * cf, S.hex(color), mat, root, props) end
	P(V(60, 2, 44), CF(0, -1, 2), "8C7F86", "Concrete")
	for x = -2, 2 do P(V(0.12, 0.04, 44), CF(x * 12, 0.02, 2), "5E545C") end -- the roof's seams
	for z = -1, 1 do P(V(60, 0.04, 0.12), CF(0, 0.02, z * 14 + 2), "5E545C") end
	for _, q in { { V(60, 2.2, 1.2), CF(0, 1.1, 23.4) }, { V(1.2, 2.2, 44), CF(29.4, 1.1, 2) }, { V(1.2, 2.2, 44), CF(-29.4, 1.1, 2) } } do -- the parapet, and the coping on it
		P(q[1], q[2], "75666E", "Concrete")
		P(V(q[1].X + 0.5, 0.35, q[1].Z + 0.5), q[2] * CF(0, 1.25, 0), "2A2228")
	end
	P(V(7, 4.4, 5), CF(18, 2.2, 16), "A79AA0", "Metal") -- the air conditioning
	P(V(7.3, 0.3, 5.3), CF(18, 4.5, 16), "2A2228")
	for i = 0, 4 do P(V(5.6, 0.22, 0.1), CF(18, 1.1 + i * 0.7, 13.46), "2A2228") end
	for _, q in { { V(0.3, 13, 0.3), CF(-19, 6.5, 18) }, { V(6, 0.22, 0.22), CF(-19, 11.6, 18) }, { V(4.4, 0.22, 0.22), CF(-19, 10.2, 18) }, { V(2.8, 0.22, 0.22), CF(-19, 8.8, 18) } } do P(q[1], q[2], "2A2228") end -- an aerial
	for side = 0, 3 do -- Houston, on every side, and a flat evening behind it
		for i, q in { { -86, 34, 22 }, { -58, 20, 18 }, { -38, 40, 14 }, { 34, 26, 18 }, { 62, 46, 18 }, { 90, 30, 24 } } do
			P(V(q[3], 160, 16), A(0, side * math.pi / 2, 0) * CF(q[1] * (1 + side * 0.07), q[2] - 80 - side * 4, 150 + i % 2 * 14), i % 2 == 0 and "5A1712" or "431009")
		end
	end
	-- the sun: a red disc with yellow into orange wound round it
	local neon = { CanCollide = false, CastShadow = false }
	local sun = O * CF(0, 26, 190)
	for side, color in { [0] = "64301F", "58281F", "4A2224", "58281F" } do
		K.part(V(640, 640, 2), O * A(0, side * math.pi / 2, 0) * CF(0, 40, 310), S.hex(color), "Neon", root, neon)
	end
	K.cyl(1, 118, sun * CF(0, 0, 4) * A(math.pi / 2, 0, 0), S.hex("4E1A14"), "Neon", root, neon)
	local spin, prev, n = Instance.new("Model"), nil, 90
	local yellow, orange, red = S.hex("9C7030"), S.hex("91501C"), S.hex("8A2E19")
	for i = 0, n do
		local k = i / n
		local a = k * 3.2 * TAU
		local at = V(math.cos(a), math.sin(a), 0) * 54 * k
		if prev then
			local w, dir = 1 + k * 5.4, (at - prev).Unit
			K.part(V(w, (at - prev).Magnitude + w * 0.4, 0.4), sun * CFrame.fromMatrix((at + prev) / 2, dir:Cross(V(0, 0, 1)).Unit, dir), k < 0.5 and yellow:Lerp(orange, k * 2) or orange:Lerp(red, k * 2 - 1), "Neon", spin, neon)
		end
		prev = at
	end
	spin.WorldPivot, spin.Parent = sun, root
	table.insert(steps, function(t) spin:PivotTo(sun * A(0, 0, -0.05 * t)) end)
	local rim = K.part(V(0.2, 0.2, 0.2), O * CF(-5, 9, 9), S.hex("FFFFFF"), "SmoothPlastic", root, neon) -- the sun's edge on his shoulders
	rim.Transparency = 1
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = S.hex("FF9A4A"), 22, 0.8, false
	l.Parent = rim
end
local LIGHT = { ClockTime = 10.6, GeographicLatitude = -38, Brightness = 1.15, ExposureCompensation = 0, Ambient = Color3.fromRGB(96, 90, 100), OutdoorAmbient = Color3.fromRGB(100, 92, 102) }
local AIR = { Density = 0, Haze = 0, Glare = 0 }

local SUBJECT = {
	bro = { title = "BRO", color = "F2A400", stage = "roof", beside = { { "jacknoir", 9 }, { "snowman", 4.6 }, { "blackking", -9 } },
		moves = { { "SHADES", "shades" }, { "CAP", "cap" }, { "NECK", "neck" }, { "ENTRANCE", "present" }, { "VICTORY", "victory" } } },
}

------------------------------------------------------------------ camera: { turn round them in degrees, height, look at height, distance, lens }
local VIEW = { { "FRONT", 0, 5, 4.3, 16, 42 }, { "THREE-QUARTER", -36, 5.4, 4.3, 16, 42 }, { "SIDE", -90, 5, 4.3, 16, 42 }, { "BACK", 180, 5.4, 4.3, 16, 42 }, { "FACE", -16, 6.7, 6.5, 5.4, 36 }, { "FEET", -30, 2.2, 1.2, 8, 40 } }

local close
function Showcase.close() if close then close() end end

function Showcase.open(kind)
	if Showcase.active or UI.menuOpen or not SUBJECT[kind] then return false end -- the main menu has the camera and the keys
	local sub = SUBJECT[kind]
	local gui = S.new("ScreenGui", { Name = "Showcase", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 300, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	Showcase.active = true
	UI.menuOpen = true

	-- everything borrowed is put back by close()
	local cam, conns, root, steps, extras = workspace.CurrentCamera, {}, Instance.new("Folder"), {}, {}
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

	local body
	local at, yaw, speed, mode, circle = V(0, 0, 0), 0, 0, "stand", 0
	local function fresh()
		body = U.new(kind, 1)
		at, yaw, speed, mode = Vector3.zero, 0, 0, "stand"
		body:PivotTo(O)
		body.Parent = root
	end
	close = function()
		close = nil
		for _, c in conns do c:Disconnect() end
		gui:Destroy()
		root:Destroy()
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

	local look = { turn = -36, high = 5.4, aim = 4.3, far = 16, fov = 42 }
	local goal = table.clone(look)
	local eye = Vector3.zero -- who the camera follows, a little behind them
	table.insert(conns, RunService.PreRender:Connect(function(dt)
		dt = math.min(dt, 0.1)
		if body and body.Parent and not body:GetAttribute("Down") then step(dt) end
		for _, f in steps do f(os.clock()) end
		for e in post do e.Enabled = false end -- every frame: the land you stand in keeps setting its own
		local k = 1 - math.exp(-dt * 7)
		for n, v in goal do look[n] += (v - look[n]) * k end
		eye = eye:Lerp(at, 1 - math.exp(-dt * 9))
		local a = math.rad(look.turn)
		local aim = eye + V(0, look.aim, 0)
		cam.CameraType = Enum.CameraType.Scriptable
		local wide = math.clamp(1.5 / (cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)), 1, 1.8) -- a phone held upright needs more lens
		cam.CFrame = O * CFrame.lookAt(aim + V(math.sin(a) * look.far, look.high - look.aim, -math.cos(a) * look.far), aim - V(0, look.far * 0.13, 0)) -- the panel is over the bottom
		cam.FieldOfView = math.min(look.fov * wide, 90)
	end))
	table.insert(conns, UserInputService.InputChanged:Connect(function(i, gp)
		if gp then return end
		local held = i.UserInputType == Enum.UserInputType.Touch or (i.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
		if held then
			goal.turn -= i.Delta.X * 0.4
			goal.high = math.clamp(goal.high + i.Delta.Y * 0.03, 0.6, 13)
		elseif i.UserInputType == Enum.UserInputType.MouseWheel then
			goal.far = math.clamp(goal.far - i.Position.Z * 1.2, 4, 30)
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
		table.insert(views, { v[1], function() goal = { turn = look.turn + ((v[2] - look.turn + 180) % 360 - 180), high = v[3], aim = v[4], far = v[5], fov = v[6] } end })
	end
	table.insert(views, { "LINE-UP", function() -- next to the ones that set the standard
		if #extras > 0 then for _, m in extras do m:Destroy() end table.clear(extras) return end
		for _, q in sub.beside do
			local m = U.new(q[1], 1)
			m:PivotTo(O * CF(q[2], 0, 3))
			m.Parent = root
			table.insert(extras, m)
		end
		goal = { turn = 0, high = 6.5, aim = 8.6, far = 34, fov = 42 }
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

	fresh()
	eye = at
	return true
end

return Showcase
