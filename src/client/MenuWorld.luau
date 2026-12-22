--[[ The menu's 3D world: a checkerboard adrift in the void, far from the playable lobby and built only on this client.
Owns the scenery, its lighting, the menu camera and the rare events. Nothing else moves the camera while World.active.
The opening and the menu steer it through World.shot (named viewpoints) and World.direct (a function they drive).
Layout, in studs from ORIGIN: +Z is away from the camera, -X is screen right. ]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Content = require(Shared.Content)
local K = require(Shared.Sets)
local Companions = require(Shared.Companions)
local Style = require(script.Parent.Style)
local Settings = require(script.Parent.Settings)
local Audio = require(script.Parent.Audio)
local Moons = require(script.Parent.Moons)

local V, CF, A, P = Vector3.new, CFrame.new, CFrame.Angles, Style.P
local O = CF(0, 2400, 6000) -- far enough from the lobby that neither can see the other
local World = { active = false, eventsOn = false, origin = O, stage = O * CF(0, 2.1, 0) }
local root, movers, pieces, board, letters = nil, {}, {}, {}, {}
local rng = Random.new(413) -- fixed seed: the same place every time you come back

-- The shared set pieces, placed relative to this world's origin.
local function part(size, cf, color, mat, parent, props) return K.part(size, O * cf, color, mat, parent or root, props) end
local function cyl(h, d, cf, color, mat, parent, props) return K.cyl(h, d, O * cf, color, mat, parent or root, props) end
local function ball(d, cf, color, mat, parent, props) return K.ball(d, O * cf, color, mat, parent or root, props) end
local NEON, light, emitter = K.NEON, K.light, K.emitter
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function smooth(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end

local function piece(kind, scale, color, cf, parent) return K.piece(kind, scale, color, O * cf, parent or root) end
local function drift(m, spin, bob, speed) -- slow tumble for things nobody is holding up
	table.insert(movers, { m = m, home = m:GetPivot(), spin = spin, bob = bob or 2, speed = speed or 0.3, seed = rng:NextNumber(0, 6) })
end

local function spirograph(cf, r, off, n, width, color, alpha) return K.spirograph(O * cf, r, off, n, width, color, alpha, root) end
local function glow(cf, size, color, alpha) return K.glow(O * cf, size, color, alpha, root) end

------------------------------------------------------------------ building
local WHITE, BLACK, ROCK = P.paper, Color3.fromRGB(19, 18, 28), P.dusk
local stageRing, stageLight, keyLight, rimLight, portalA, portalB, portalLight, portalDisc, skaia, eye, eyeLid, consort, cal, backdrop
local rain, gears, audience = {}, {}, {}

local function island(cf, w, color) K.island(O * cf, w, color or ROCK, ROCK, rng, root) end

local function buildBoard()
	local N, T = 11, 10
	for i = 0, N - 1 do
		for j = 0, N - 1 do
			local x, z = (i - 5) * T, (j - 5) * T
			local d = math.sqrt(x * x + z * z)
			local ragged = d > 44 and rng:NextNumber() or 0
			if d > 66 or ragged > 0.72 then continue end
			local sink = d > 44 and -rng:NextNumber(0, 5) * ragged or 0
			local cf = CF(x, sink, z) * (d > 52 and A(rng:NextNumber(-0.12, 0.12), 0, rng:NextNumber(-0.12, 0.12)) or CF())
			local p = part(V(T - 0.12, 2, T - 0.12), cf, (i + j) % 2 == 0 and WHITE or BLACK, "Marble")
			p.Reflectance = (i + j) % 2 == 0 and 0 or 0.08
			table.insert(board, { p = p, home = O * cf, d = d, seed = rng:NextNumber(), spin = V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)).Unit, drop = -1 })
		end
	end
	for i = 1, 34 do -- the rock it was torn out of, narrowing to a point
		local y = -2 - i * 1.5
		local r = 46 * (1 - i / 36) ^ 1.3
		local a = rng:NextNumber(0, 6.3)
		part(V(r * rng:NextNumber(0.9, 1.4), 5, r * rng:NextNumber(0.9, 1.4)), CF(math.cos(a) * r * 0.25, y, math.sin(a) * r * 0.25) * A(rng:NextNumber(-0.15, 0.15), a, rng:NextNumber(-0.15, 0.15)), ROCK:Lerp(P.void, i / 44), "Slate")
	end
	for i = 1, 7 do -- green light leaking out of the cracks
		local a = i / 7 * math.pi * 2
		part(V(0.5, rng:NextNumber(8, 20), 0.5), CF(math.cos(a) * (36 - i), -12 - i, math.sin(a) * (36 - i)) * A(0.35 * math.sin(a), 0, -0.35 * math.cos(a)), P.green, "Neon", nil, NEON)
	end
end

local function buildStage()
	cyl(1.6, 19, CF(0, 1.2, 0), BLACK, "Marble")
	stageRing = cyl(0.5, 20, CF(0, 1.5, 0), P.green, "Neon", nil, NEON)
	cyl(1.7, 18.4, CF(0, 1.22, 0), Color3.fromRGB(28, 26, 42), "Marble")
	local s = spirograph(CF(0, 2.12, 0) * A(math.pi / 2, 0, 0), 4.4, 3.4, 8, 0.16, P.green, 0.5)
	table.insert(movers, { spinner = s, home = s.CFrame, rate = 0.12 })
	local function spot(cf, color, bright, angle)
		local p = part(V(1, 1, 1), cf, P.paper, nil, nil, { Transparency = 1 })
		local l = Instance.new("SpotLight")
		l.Color, l.Brightness, l.Angle, l.Range, l.Face, l.Shadows, l.Parent = color, bright, angle, 60, Enum.NormalId.Front, true, p
		return l
	end
	keyLight = spot(CF(V(14, 20, -20), V(0, 4, 0)), P.paper, 0.7, 50)
	rimLight = spot(CF(V(-12, 18, 20), V(0, 4, 0)), P.dream, 1.6, 50)
	stageLight = light(part(V(1, 1, 1), CF(0, 5, -5), P.paper, nil, nil, { Transparency = 1 }), P.green, 24, 0.25)
end

local function buildPortal()
	local at = CF(-26, 34, 118)
	portalA = spirograph(at, 22, 15, 9, 0.9, P.green)
	portalB = spirograph(at * CF(0, 0, 4), 13, 9, 7, 0.6, P.paper, 0.35)
	portalDisc = part(V(0.6, 50, 50), at * CF(0, 0, 8) * A(0, math.pi / 2, 0), P.green, "Neon", nil, { Transparency = 0.93, CastShadow = false, Shape = Enum.PartType.Cylinder })
	portalLight = light(part(V(1, 1, 1), at * CF(0, 0, -6), P.green, nil, nil, { Transparency = 1 }), P.green, 60, 2)
	table.insert(movers, { spinner = portalA, home = portalA.CFrame, rate = 0.1 })
	table.insert(movers, { spinner = portalB, home = portalB.CFrame, rate = -0.23 })
	local hole = part(V(34, 34, 1), at * CF(0, 0, 4), P.green, nil, nil, { Transparency = 1 })
	emitter(hole, P.green, 26, 4, 8, 0.5, 20, { EmissionDirection = Enum.NormalId.Front })
	for i = 0, 8 do -- steps up to it, some of them missing
		if i ~= 4 and i ~= 7 then part(V(16 - i * 0.6, 1.4, 5), CF(-6 - i * 2.2, 1 + i * 1.6, 58 + i * 6) * A(0, 0.12, rng:NextNumber(-0.05, 0.05)), i % 2 == 0 and WHITE or BLACK, "Marble") end
	end
	glow(at * CF(0, 0, 30), 150, P.green, 0.82)
end

local LID_SHUT, LID_OPEN = V(130, 0.8, 12), V(130, 46, 12)
local function buildSky()
	skaia = ball(230, CF(-330, 70, 760), Color3.fromRGB(74, 104, 150), "Neon", nil, NEON)
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		local c = B.ellipsoid(V(90, 60, 16), "C9D8EA", O * CF(-330, 70, 760) * A(math.sin(a * 2.3) * 0.7, math.cos(a * 1.7) * 0.8, 0) * CF(0, 0, -116) * A(0, 0, a), root)
		c.Transparency, c.CastShadow, c.CanQuery = 0.2, false, false
	end
	glow(CF(-330, 70, 800), 560, Color3.fromRGB(110, 180, 255), 0.55)
	for _, pl in { { V(330, 190, 620), P.gold, 92 }, { V(-640, -110, 480), Color3.fromRGB(96, 52, 160), 120 } } do -- Prospit and Derse, moons on chains
		local plain = { ball(pl[3], CF(pl[1]), pl[2], "SmoothPlastic", nil, NEON) } -- until client/Moons has the real thing ready
		local moon = pl[1] + V(pl[3] * 0.7, pl[3] * 0.9, -30)
		table.insert(plain, ball(pl[3] * 0.26, CF(moon), pl[2], "SmoothPlastic", nil, NEON))
		table.insert(plain, part(V(1.4, 1.4, (moon - pl[1]).Magnitude - pl[3] * 0.6), CFrame.lookAt(pl[1]:Lerp(moon, 0.6), moon), Color3.fromRGB(150, 150, 160), "Metal"))
		for i = 1, 7 do -- a skyline
			local a = i * 0.9
			table.insert(plain, part(V(6, pl[3] * (0.24 + i % 3 * 0.1), 6), CF(pl[1]) * A(0, a, 0.5 - i * 0.12) * CF(0, pl[3] * 0.55, 0), pl[2]:Lerp(WHITE, 0.15), "SmoothPlastic", nil, NEON))
		end
		Moons.far(pl[2] == P.gold and "prospit" or "derse", O * pl[1], pl[3], root, plain)
		glow(CF(pl[1] + V(0, 0, 40)), pl[3] * 2.6, pl[2], 0.6)
	end
	local nebula = { { V(220, 60, 820), 700, P.dream, 0.5 }, { V(-120, -160, 840), 640, P.dusk:Lerp(P.dream, 0.4), 0.35 }, { V(520, -80, 700), 480, P.blood, 0.7 },
		{ V(-520, 210, 860), 760, P.dream, 0.45 }, { V(-860, 90, 700), 700, P.dusk:Lerp(P.dream, 0.6), 0.3 }, { V(-1000, 330, 640), 560, P.cyan, 0.7 },
		{ V(-330, 440, 880), 620, P.blood:Lerp(P.dream, 0.4), 0.6 }, { V(60, 330, 860), 640, P.dream, 0.55 }, { V(-700, -180, 760), 560, P.blood, 0.72 }, { V(640, 190, 760), 700, P.dusk:Lerp(P.dream, 0.7), 0.35 }, { V(860, -60, 620), 560, P.blood:Lerp(P.dream, 0.5), 0.55 } }
	for _, n in nebula do glow(CF(n[1]), n[2], n[3], n[4]) end
	for i = 1, 5 do -- shafts of light falling through it all
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		local holder = part(V(1, 1, 1), CF(-70 + i * 34, 130, 60 + i % 2 * 40), P.paper, nil, nil, { Transparency = 1 })
		a.Parent, b.Parent = holder, holder
		b.Position = V(-26 + i * 4, -210, -10)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.FaceCamera, beam.LightInfluence, beam.LightEmission = a, b, 5, 26, true, 0, 1
		beam.Color = ColorSequence.new(i % 2 == 0 and P.green or P.dream)
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.93), NumberSequenceKeypoint.new(1, 1) })
		beam.Parent = holder
	end
	-- something very large that lives out past the keys, where the sky looks empty. Its eye is shut almost all of the time.
	local den = CFrame.lookAt(V(-860, 100, 560), V(0, 20, -90))
	eye = Instance.new("Model")
	eye.Parent = root
	ball(240, den, Color3.fromRGB(8, 6, 14), "SmoothPlastic", eye, NEON)
	eyeLid = B.ellipsoid(LID_SHUT, "F4F0FF", O * den * CF(0, 0, -118), eye)
	eyeLid.Material, eyeLid.CastShadow = Enum.Material.Neon, false
	ball(15, den * CF(0, 0, -124), P.void, "SmoothPlastic", eye, NEON)
	for i = 1, 6 do part(V(16 - i * 1.6, 190, 16 - i * 1.6), den * CF(-168 + i * 48, -128, -32) * A(0, 0, 0.56 - i * 0.16), Color3.fromRGB(8, 6, 14), "SmoothPlastic", eye, NEON) end
end

local function buildHouse()
	local at = CF(104, -34, 150)
	island(at, 34)
	K.house(O * at, root)
end

local function buildClockwork() -- SYSTEM CONFIGURATION lives here
	local at = CF(94, -16, 46)
	island(at, 30, Color3.fromRGB(70, 34, 38))
	for i, g in { { V(0, 15, 0), 24, 1 }, { V(-17, 8, 3), 13, -1.85 }, { V(13, 28, 4), 15, -1.6 }, { V(-11, 27, 7), 10, 2.4 } } do
		local m = Instance.new("Model")
		local c = at * CF(g[1])
		part(V(2, g[2], g[2]), c * A(0, math.pi / 2, 0), i % 2 == 0 and P.gold or Color3.fromRGB(150, 112, 88), "Metal", m, { Shape = Enum.PartType.Cylinder })
		part(V(2.4, g[2] * 0.4, g[2] * 0.4), c * A(0, math.pi / 2, 0), BLACK, "Metal", m, { Shape = Enum.PartType.Cylinder })
		local teeth = math.floor(g[2] * 0.8)
		for t = 1, teeth do part(V(g[2] * 0.11, g[2] * 0.11, 2), c * A(0, 0, t / teeth * math.pi * 2) * CF(0, g[2] / 2 + g[2] * 0.04, 0), i % 2 == 0 and P.gold or Color3.fromRGB(150, 112, 88), "Metal", m) end
		m.WorldPivot = O * c
		m.Parent = root
		table.insert(gears, { m = m, home = O * c, rate = g[3] * 0.25 })
	end
	light(part(V(8, 0.4, 8), at * CF(0, 0.3, -6), Color3.fromRGB(200, 84, 40), "Neon", nil, NEON), Color3.fromRGB(255, 170, 110), 36, 0.7)
end

local function buildKeys() -- INPUT MAPPING: somebody's keyboard, not attached to anything
	for i, k in { { "W", 0, 1 }, { "A", 1, 0 }, { "S", 0, 0 }, { "D", -1, 0 }, { "Q", 1.2, 1.1 }, { "E", -1.2, 1.1 }, { "F", -2.2, 0.1 }, { "SHIFT", 2.6, -1 }, { "?!", -2.4, 1.6 } } do
		local wide = #k[1] > 2 and 15 or 8
		local cf = CF(-92 + k[2] * 10, 6 + k[3] * 10 + i % 3, 42 + i % 2 * 5) * A(0.2, 0.35, (i % 3 - 1) * 0.08)
		local m = Instance.new("Model")
		part(V(wide, 8, 3), cf, i % 2 == 0 and BLACK or WHITE, "SmoothPlastic", m)
		local cap = part(V(wide - 1.6, 6.4, 1.2), cf * CF(0, 0.3, -1.8), i % 2 == 0 and ROCK or Color3.new(1, 1, 1), "SmoothPlastic", m)
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Parent = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 20, 0.3, cap
		Style.text({ Text = k[1], Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = Style.PIXEL, TextSize = #k[1] > 2 and 48 or 84, TextColor3 = i % 2 == 0 and P.green or P.void, Parent = g })
		m.WorldPivot = O * cf
		m.Parent = root
		drift(m, 0, 1.2, 0.5)
	end
end

local function buildTheatre() -- CREDITS: an audience of pawns that will not stop watching
	local at = CF(-112, -22, -28)
	island(at, 46)
	local screenCf = at * CF(-12, 13, 14) * A(0, -0.9, 0)
	part(V(26, 16, 1), screenCf, P.void, "SmoothPlastic")
	local s = part(V(24, 14, 0.4), screenCf * CF(0, 0, -0.6), P.void, "SmoothPlastic", nil, NEON)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Parent = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 24, 0, s
	local show = Style.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.paper:Lerp(P.void, 0.12), BorderSizePixel = 0, Parent = g })
	for i = 0, 7 do Style.new("Frame", { Size = UDim2.new(0.125, 0, 0.16, 0), Position = UDim2.fromScale(i / 8, 0.84), BackgroundColor3 = ({ P.green, P.cyan, P.dream, P.blood, P.gold, P.dusk, P.green, P.void })[i + 1], BorderSizePixel = 0, Parent = show }) end
	Style.text({ Text = "PLEASE STAND BY", Size = UDim2.fromScale(1, 0.5), Position = UDim2.fromScale(0, 0.1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = Style.COMIC, TextSize = 84, TextColor3 = P.void, Parent = show })
	Style.text({ Text = "the credits are behind you", Size = UDim2.fromScale(1, 0.14), Position = UDim2.fromScale(0, 0.58), TextXAlignment = Enum.TextXAlignment.Center, FontFace = Style.BOLD, TextSize = 28, TextColor3 = P.blood, Parent = show })
	light(s, P.paper, 30, 0.8)
	for i = 0, 11 do
		local m = piece(i == 7 and "rook" or "pawn", 1.15, i % 3 == 0 and WHITE or BLACK, screenCf * CF(-9 + i % 4 * 6, -13, -10 - math.floor(i / 4) * 6) * A(0, math.pi, 0))
		table.insert(audience, { m = m, home = m:GetPivot() })
	end
end

local function buildPieces()
	for _, q in { { "king", 2.3, WHITE, CF(-30, 1, 26) }, { "queen", 2.2, BLACK, CF(-40, 1, 10) }, { "knight", 2.2, WHITE, CF(30, 1, 22) * A(0, 0.4, 0) }, { "rook", 2.2, BLACK, CF(40, 1, 0) },
		{ "bishop", 2, WHITE, CF(-20, 1, 40) }, { "pawn", 1.9, BLACK, CF(20, 1, 40) }, { "pawn", 1.9, WHITE, CF(-40, 1, -10) }, { "pawn", 1.9, BLACK, CF(10, 1, 30) } } do
		local m = piece(q[1], q[2], q[3], q[4])
		table.insert(pieces, { m = m, home = m:GetPivot() })
	end
	-- off the board: one close to the camera, others further and further away
	drift(piece("pawn", 2.4, BLACK, CF(-31, 1, -38) * A(0.3, 0, 0.5)), 0.05, 1, 0.4)
	drift(piece("rook", 4, WHITE, CF(-88, 44, 120) * A(0.9, 0.3, 0.4)), 0.06, 4, 0.2)
	drift(piece("knight", 7, BLACK, CF(150, 70, 270) * A(0.2, 2.4, -0.4)), 0.03, 6, 0.15)
	drift(piece("king", 12, WHITE, CF(-210, -70, 330) * A(0.2, 0, -1.1)), 0.02, 6, 0.1)
	drift(piece("bishop", 6, BLACK, CF(60, 96, 260) * A(1.2, 0, 0.5)), 0.04, 5, 0.18)
	for i = 1, 44 do -- checks falling out of the sky, for ever
		local s = rng:NextNumber(1.2, 4.5)
		local p = part(V(s, s * 0.16, s), CF(), i % 2 == 0 and WHITE or BLACK, "SmoothPlastic", nil, { CastShadow = false })
		rain[i] = { p = p, x = rng:NextNumber(-150, 170), z = rng:NextNumber(20, 260), y = rng:NextNumber(0, 260), v = rng:NextNumber(5, 12), r = rng:NextNumber(0.3, 1.2), s = rng:NextNumber(0, 6) }
	end
end

local function buildGuests()
	consort = B.companion(Companions.list.salamander, "salamander")
	for _, d in consort:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	consort:ScaleTo(1.7)
	consort:PivotTo(O * CF(16, 2.6, -24) * A(0, -0.5, 0))
	consort.Parent = root
	cal = B.companion(Companions.list.lilcal, "lilcal")
	for _, d in cal:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	cal:ScaleTo(1.5)
end

local SIGN = CF(-44, 52, 40) * A(0, -0.42, 0) -- turned towards the home viewpoint
local function buildLetters() -- the wordmark: one check per letter of Content.TITLE
	local word, W = Content.TITLE, 12.4
	for i = 1, #word do
		local dark = i % 2 == 0
		local home = SIGN * CF((#word + 1) / 2 * W - i * W, math.sin((i - 1) / (#word - 1) * math.pi) * 3, 0) * A(0, 0, (i % 3 - 1) * 0.04)
		local p = part(V(W - 0.35, W - 0.35, 1.8), home, dark and BLACK or WHITE, "SmoothPlastic", nil, { CastShadow = false })
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Parent = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 9, 0, p
		local face = Style.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = dark and BLACK or WHITE, BorderSizePixel = 0, Parent = g }, { Style.border(dark and WHITE or P.void, 4) })
		Style.text({ Text = word:sub(i, i), Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = Style.COMIC, TextSize = 100, TextColor3 = dark and WHITE or P.void, Parent = face })
		letters[i] = { p = p, home = O * home, at = nil, face = face, seed = i * 0.5 }
	end
end

------------------------------------------------------------------ lighting: saved on the way in, put back on the way out
local atm, saved
local grade = Instance.new("ColorCorrectionEffect")
grade.Name, grade.Enabled, grade.Parent = "HS_MenuGrade", false, Lighting
local dof = Instance.new("DepthOfFieldEffect")
dof.Name, dof.Enabled, dof.FarIntensity, dof.NearIntensity, dof.InFocusRadius, dof.FocusDistance, dof.Parent = "HS_MenuLens", false, 0.06, 0.55, 46, 70, Lighting
local LOOK = { ClockTime = 0, Brightness = 2.2, ExposureCompensation = 0.2, Ambient = Color3.fromRGB(104, 96, 140), OutdoorAmbient = Color3.fromRGB(112, 104, 154) }
local AIR = { Density = 0.1, Haze = 0.8, Offset = 0.1, Color = Color3.fromRGB(104, 84, 168), Decay = Color3.fromRGB(26, 20, 52) }
local function setLighting(on)
	atm = Lighting:FindFirstChildOfClass("Atmosphere")
	if on and not saved then
		saved = { {}, {} }
		for k, v in LOOK do saved[1][k] = Lighting[k] Lighting[k] = v end
		for k, v in atm and AIR or {} do saved[2][k] = atm[k] atm[k] = v end
	elseif not on and saved then
		for k, v in saved[1] do Lighting[k] = v end
		for k, v in atm and saved[2] or {} do atm[k] = v end
		saved = nil
	end
	grade.Enabled, grade.Saturation, grade.Contrast, grade.TintColor, grade.Brightness = on, 0.12, 0.14, Color3.new(1, 1, 1), 0
	dof.Enabled = on
end

------------------------------------------------------------------ camera
local SHOT = { -- position, look-at, field of view, sway
	home = { V(30, 15, -70), V(-12, 22, 40), 56, 1 },
	title = { V(1, 40, -70), V(-44, 49, 40), 62, 0.6 },
	portal = { V(12, 14, 4), V(-26, 32, 118), 50, 0.8 },
	database = { V(0, 6.4, -15.5), V(0, 5.2, 0), 46, 0.16 },
	config = { V(70, 2, -8), V(62, 0, 46), 58, 0.7 },
	input = { V(-66, 14, -14), V(-104, 11, 38), 58, 0.7 },
	credits = { V(-84, -6, -62), V(-96, -13, -10), 56, 0.7 },
	high = { V(70, 120, -90), V(0, 0, 10), 60, 0.4 },
}
local cam = { pos = SHOT.home[1], look = SHOT.home[2], fov = 56, sway = 1 }
local from, to, t0, dur, driver = nil, nil, 0, 1, nil
local shakeMag, parallax = 0, Vector2.zero
function World.shot(name, seconds) -- glide to a named viewpoint
	local s = SHOT[name]
	driver = nil
	from, to = table.clone(cam), { pos = s[1], look = s[2], fov = s[3], sway = s[4] }
	t0, dur = os.clock(), math.max(seconds or 1.6, 0.01)
end
function World.glance(name) -- lean towards a viewpoint without going there (the menu does this when an option is pointed at)
	local h, s = SHOT.home, SHOT[name]
	driver, from, to = nil, table.clone(cam), { pos = h[1]:Lerp(s[1], 0.16), look = h[2]:Lerp(s[2], 0.3), fov = h[3] - 3, sway = h[4] }
	t0, dur = os.clock(), 1.5
end
function World.camera() return cam.pos, cam.look, cam.fov end
function World.direct(fn) driver = fn end -- fn() returns position, look-at, field of view, roll (studs from ORIGIN)
function World.shake(mag) if Settings.values.shake then shakeMag = math.max(shakeMag, mag) end end
function World.point(v) return O * v end

local function stepCamera(dt, t)
	local c = workspace.CurrentCamera
	if c.CameraType ~= Enum.CameraType.Scriptable then c.CameraType = Enum.CameraType.Scriptable end -- the default camera takes over again when the character spawns
	local roll = 0
	if driver then
		local pos, look, fov, r = driver()
		cam.pos, cam.look, cam.fov, cam.sway, roll = pos, look, fov or cam.fov, 0.15, r or 0
		from = nil
	elseif to then
		local k = from and smooth((t - t0) / dur) or 1
		local a = from or to
		cam.pos = a.pos:Lerp(to.pos, k) + V(0, math.sin(k * math.pi) * (a.pos - to.pos).Magnitude * 0.07, 0) -- travel in an arc, not a slide
		cam.look, cam.fov, cam.sway = a.look:Lerp(to.look, k), a.fov + (to.fov - a.fov) * k, a.sway + (to.sway - a.sway) * k
		if k >= 1 then from = nil end
	end
	-- portrait and square screens need a wider lens to keep the composition
	local aspect = c.ViewportSize.X / math.max(c.ViewportSize.Y, 1)
	local fov = math.clamp(cam.fov * math.clamp(1.6 / aspect, 1, 1.6), 20, 100)
	local m = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and UserInputService:GetMouseLocation() / c.ViewportSize - Vector2.new(0.5, 0.5) or Vector2.zero
	parallax = parallax:Lerp(m, 1 - math.exp(-3 * dt))
	local sway = V(math.sin(t * 0.21) * 2.4 - parallax.X * 3, math.sin(t * 0.17 + 1) * 1.3 - parallax.Y * 1.6, math.sin(t * 0.13) * 1.6) * cam.sway
	local cf = CFrame.lookAt(cam.pos + sway, cam.look) * A(0, 0, roll)
	if shakeMag > 0.01 then
		cf *= CF((math.random() - 0.5) * shakeMag, (math.random() - 0.5) * shakeMag, 0) * A(0, 0, (math.random() - 0.5) * shakeMag * 0.02)
		shakeMag *= math.exp(-dt * 5)
	end
	c.CFrame, c.FieldOfView = O * cf, fov
	dof.FocusDistance = (cam.pos - cam.look).Magnitude
	dof.InFocusRadius = math.max(dof.FocusDistance * 0.7, 8)
end

------------------------------------------------------------------ the board: assembling, rippling, dropping a tile
local assembleT, rippleT
function World.assemble(instant) -- every check falls into place, from the middle outwards
	assembleT = instant and -100 or os.clock()
end
function World.ripple() rippleT = os.clock() end
local function stepBoard(t)
	for _, b in board do
		local cf = b.home
		local busy = false
		local k = assembleT and (t - assembleT - b.d * 0.022 - b.seed * 0.35) / 0.9 or 0
		if k < 1 then
			busy = true
			local e = 1 - math.clamp(k, 0, 1) ^ 2
			cf = b.home * CF(0, e * (130 + b.seed * 60), 0) * CFrame.fromAxisAngle(b.spin, e * 5)
		end
		if rippleT then
			local r = (t - rippleT) * 70 - b.d
			if r > 0 and r < 26 then cf *= CF(0, math.sin(r / 26 * math.pi) * 2.2, 0) busy = true end
		end
		if b.drop >= 0 then -- falls away, then comes back from above as if nothing happened
			local d = t - b.drop
			busy = true
			if d < 2.2 then cf *= CF(0, -d * d * 30, 0) * CFrame.fromAxisAngle(b.spin, d * 2)
			elseif d < 3.1 then cf *= CF(0, (3.1 - d) * 90, 0)
			else b.drop = -1 end
		end
		if busy or b.moved then b.p.CFrame = cf end
		b.moved = busy
	end
	if rippleT and t - rippleT > 2 then rippleT = nil end
end

------------------------------------------------------------------ the wordmark
function World.letterCount() return #letters end
function World.dropLetter(i) letters[i].at = os.clock() end
function World.settleLetters() for _, l in letters do l.at = -100 end end
function World.letterPoint(i) return O:PointToObjectSpace(letters[i].home.Position) end
function World.hideLetters() for _, l in letters do l.at = nil l.p.CFrame = l.home + V(0, 400, 0) end end
local FALL = 0.42
World.LETTER_FALL = FALL
local function stepLetters(t)
	for _, l in letters do
		if not l.at then continue end
		local k = (t - l.at) / FALL
		local cf = l.home
		if k < 1 then
			local e = 1 - k * k
			cf = cf * CF(0, e * 120, -e * 20) * A(e * 3, e * 1.2, e * 0.8)
		else -- a small settling bounce, then float
			local a = t - l.at - FALL
			cf = cf * CF(0, math.abs(math.cos(a * 9)) * 2.2 * math.exp(-a * 5) + math.sin(t * 0.9 + l.seed) * 0.5, 0) * A(0, math.sin(t * 0.5 + l.seed) * 0.05, 0)
		end
		l.p.CFrame = cf
	end
end

------------------------------------------------------------------ stage mood
function World.stageColor(color, gt)
	tween(stageRing, 0.6, { Color = color:Lerp(P.void, 0.5) })
	tween(stageLight, 0.6, { Color = color, Brightness = gt and 0.6 or 0.3 })
	tween(rimLight, 0.6, { Color = color:Lerp(P.paper, 0.15), Brightness = gt and 1.8 or 1 })
	tween(keyLight, 0.6, { Color = P.paper:Lerp(color, 0.12), Brightness = 0.45 })
	tween(grade, 0.8, { TintColor = Color3.new(1, 1, 1):Lerp(color, 0.1) })
end
function World.stageNeutral() World.stageColor(P.green) tween(grade, 0.8, { TintColor = Color3.new(1, 1, 1) }) end
function World.clearStage(on) -- the pieces standing nearest the stage step out of the database's background
	for i, q in pieces do q.m:PivotTo(on and i > 4 and q.home + V(0, -300, 0) or q.home) end
end
function World.burst(pos, color, n) -- sparks at a point
	local p = part(V(1, 1, 1), CF(pos), color, nil, nil, { Transparency = 1 })
	local e = emitter(p, color, 0, 1.4, 26, 0.5, 180, { Drag = 3, Transparency = NumberSequence.new(0, 1) })
	e:Emit(n or 40)
	Debris:AddItem(p, 1.6)
end
function World.ring(pos, radius, color, seconds, flat)
	local p = part(V(0.3, 1, 1), CF(pos) * (flat == false and A(0, math.pi / 2, 0) or A(0, 0, math.pi / 2)), color, "Neon", nil, { CastShadow = false, Transparency = 0.15, Shape = Enum.PartType.Cylinder })
	tween(p, seconds or 0.7, { Size = V(0.3, radius * 2, radius * 2), Transparency = 1 })
	Debris:AddItem(p, (seconds or 0.7) + 0.1)
end
local surge = 0
function World.surge(k) surge = k end -- 0 resting, 1 wide open

------------------------------------------------------------------ rare events: each runs once, then the world goes back to pretending
local function say(at, words, seconds)
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffsetWorldSpace, bb.LightInfluence = UDim2.fromOffset(math.max(90, #words * 11 + 26), 34), V(0, 4.4, 0), 0
	Style.text({ Text = words, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = P.paper, TextColor3 = P.void, TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = Style.COMIC, TextSize = 20, Parent = bb }, nil)
	Style.border(P.void, 3).Parent = bb:FindFirstChildOfClass("TextLabel")
	bb.Parent = at
	Debris:AddItem(bb, seconds or 2.6)
end
local GLUBS = { "GLUB.", "GLUB GLUB.", "THIP.", "IS IT TUESDAY", "I LIVE HERE NOW", "THE ROOK SAW YOU", "NICE BOARD. GLUB.", "DO NOT LOOK DOWN. GLUB.", "I ATE ONE OF THE TILES" }
local hopT = -10
function World.poke() -- the consort has been clicked
	hopT = os.clock()
	say(consort.PrimaryPart, GLUBS[math.random(#GLUBS)])
	Audio.note(math.random(0, 12), 0.6, "hover")
end
local EVENTS = {
	meteor = function()
		local a, b = V(260, 260, 420), V(-420, -120, 560)
		local p = ball(9, CF(a), Color3.fromRGB(255, 140, 60), "Neon", nil, NEON)
		local e = emitter(p, Color3.fromRGB(255, 150, 70), 90, 1.1, 4, 6, 180)
		light(p, Color3.fromRGB(255, 150, 70), 60, 4)
		Audio.play("windup", 0.5, 0.5)
		tween(p, 4, { CFrame = O * CF(b) }, Enum.EasingStyle.Linear)
		task.delay(3.9, function() e.Enabled = false end)
		task.delay(4.4, function() Audio.play("impact", 0.25, 0.6) World.shake(0.5) end)
		Debris:AddItem(p, 5.2)
	end,
	stare = function() -- every piece on the board turns to look at you
		Audio.play("whomp", 0.8, 0.6)
		tween(grade, 0.15, { TintColor = Color3.fromRGB(255, 120, 130), Saturation = -0.4 })
		local eyePos = workspace.CurrentCamera.CFrame.Position
		for _, set in { pieces, audience } do
			for _, q in set do
				local at = q.home.Position
				q.m:PivotTo(CFrame.lookAt(at, V(eyePos.X, at.Y, eyePos.Z)) * A(0.08, 0, 0))
			end
		end
		task.wait(2.2)
		for _, set in { pieces, audience } do for _, q in set do q.m:PivotTo(q.home) end end
		tween(grade, 0.1, { TintColor = Color3.new(1, 1, 1), Saturation = 0.12 })
	end,
	tile = function()
		local edge = {}
		for _, b in board do if b.d > 34 then table.insert(edge, b) end end
		for i = 1, 5 do task.delay(i * 0.16, function() edge[math.random(#edge)].drop = os.clock() Audio.play("thud", 0.35, 1.2) end) end
	end,
	glub = function() World.poke() end,
	eye = function()
		local was = Audio.current()
		Audio.mood("dread", 1.2)
		task.wait(1.4)
		tween(eyeLid, 1.1, { Size = LID_OPEN }, Enum.EasingStyle.Back)
		Audio.play("whomp", 0.7, 0.4)
		task.wait(3)
		tween(eyeLid, 0.25, { Size = LID_SHUT })
		task.wait(0.8)
		if Audio.current() == "dread" then Audio.mood(was, 3) end
	end,
	cal = function() -- he was not there a moment ago
		local seat, seatSize = pieces[7].m:GetBoundingBox() -- the white pawn beside the board's edge: in plain sight of the menu
		local top = seat.Position + V(0, seatSize.Y / 2 + cal:GetExtentsSize().Y / 2, 0)
		local eyePos = workspace.CurrentCamera.CFrame.Position
		cal:PivotTo(CFrame.lookAt(top, V(eyePos.X, top.Y, eyePos.Z)))
		cal.Parent = root
		task.wait(7)
		if Settings.values.flashes then Audio.play("tear", 0.5) end
		cal.Parent = nil
	end,
	surge = function()
		Audio.play("portal", 0.6, 0.7)
		for i = 0, 30 do surge = math.sin(i / 30 * math.pi) * 0.6 task.wait(0.05) end
		surge = 0
	end,
}
World.EVENTS = EVENTS
local nextEvent, lastEvent, running = math.huge, nil, false
function World.event(name) -- play one now (nil picks a fresh one)
	if running or not World.active then return end
	if not name then
		local list = {}
		for n in EVENTS do if n ~= lastEvent then table.insert(list, n) end end
		name = list[math.random(#list)]
	end
	lastEvent, running = name, true
	task.spawn(function()
		local ok, err = pcall(EVENTS[name])
		if not ok then warn("[MenuWorld]", name, err) end
		running = false
	end)
end

------------------------------------------------------------------ the one loop
local conn
local function step(dt)
	local t = os.clock()
	stepCamera(dt, t)
	stepBoard(t)
	stepLetters(t)
	for _, m in movers do
		if m.spinner then
			m.angle = (m.angle or 0) + dt * m.rate * (1 + surge * 9)
			m.spinner.CFrame = m.home * A(0, 0, m.angle)
		else
			m.m:PivotTo(m.home * CF(0, math.sin(t * m.speed + m.seed) * m.bob, 0) * A(math.sin(t * 0.1 + m.seed) * 0.1, t * m.spin, math.cos(t * 0.13 + m.seed) * 0.1))
		end
	end
	for _, g in gears do g.m:PivotTo(g.home * A(0, 0, t * g.rate)) end
	for _, r in rain do
		r.y -= r.v * dt
		if r.y < -110 then r.y += 290 end
		r.p.CFrame = O * CF(r.x, r.y, r.z) * A(t * r.r + r.s, r.s, t * r.r * 0.6)
	end
	portalLight.Brightness = 2 + math.sin(t * 1.7) * 0.4 + surge * 10
	portalDisc.Transparency = 0.93 - surge * 0.3 + math.sin(t * 2.3) * 0.015
	local hop = math.max(0, math.sin(math.clamp((t - hopT) / 0.5, 0, 1) * math.pi)) * 2.4
	consort:PivotTo(O * CF(16, 2.6 + hop + math.abs(math.sin(t * 2.4)) * 0.12, -24) * A(0, -0.5 + math.sin(t * 0.4) * 0.5, 0))
	if World.eventsOn and Settings.values.events and t > nextEvent then
		nextEvent = t + 26 + math.random() * 26
		World.event()
	end
end

function World.allowEvents(on)
	World.eventsOn = on
	nextEvent = os.clock() + 14 + math.random() * 10
end

function World.show(on)
	if on == World.active then return end
	if on and not root then
		root = Instance.new("Model")
		root.Name = "MenuWorld"
		for _, build in { buildBoard, buildStage, buildPortal, buildSky, buildHouse, buildClockwork, buildKeys, buildTheatre, buildPieces, buildGuests, buildLetters } do build() end
		local mist = part(V(150, 1, 150), CF(0, -14, 10), P.dream, nil, nil, { Transparency = 1 })
		emitter(mist, P.dusk:Lerp(P.dream, 0.35), 16, 12, 1.5, 10, 60, { Texture = "rbxasset://textures/particles/smoke_main.dds", LightEmission = 0.25, RotSpeed = NumberRange.new(-8, 8), Rotation = NumberRange.new(0, 360),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(1, 1) }) })
		emitter(part(V(170, 60, 120), CF(0, 20, 20), P.paper, nil, nil, { Transparency = 1 }), P.paper, 22, 9, 1.2, 0.22, 180)
		World.settleLetters()
		World.assemble(true)
	end
	World.active, World.eventsOn = on, false
	setLighting(on)
	root.Parent = on and workspace or nil
	if on then
		conn = RunService.RenderStepped:Connect(step)
	else
		conn:Disconnect()
		driver, from, to, surge = nil, nil, nil, 0
	end
end
function World.isConsort(inst) return consort and inst and inst:IsDescendantOf(consort) end
function World.consortScreen() -- where the consort is on screen, for clicks
	local v, on = workspace.CurrentCamera:WorldToViewportPoint(consort:GetPivot().Position)
	return Vector2.new(v.X, v.Y), on
end
if RunService:IsStudio() then -- testing: set the MenuEvent attribute on Workspace to an event's name to see it now
	workspace:GetAttributeChangedSignal("MenuEvent"):Connect(function() if EVENTS[workspace:GetAttribute("MenuEvent")] then World.event(workspace:GetAttribute("MenuEvent")) end end)
end
for name, s in SHOT do assert(#s == 4, "camera shot " .. name .. " needs position, look, fov, sway") end

return World
