--[[ Part builders shared by server (weapons, enemies) and client (companions, previews).
Weapons extend along -Z (the hand's forward). Companions are built facing -Z around a core. ]]

local B = {}

function B.hex(c)
	return typeof(c) == "Color3" and c or Color3.fromHex(c)
end

function B.part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	local parent = props.Parent
	for k, v in props do
		if k == "Color" then
			p.Color = B.hex(v)
		elseif k == "Material" and type(v) == "string" then
			p.Material = Enum.Material[v]
		elseif k ~= "Parent" then
			p[k] = v
		end
	end
	if parent then p.Parent = parent end
	return p
end

function B.ellipsoid(size, color, cf, parent)
	local p = B.part({ Size = size, Color = color, CFrame = cf or CFrame.identity, CanCollide = false, Parent = parent })
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end

function B.ball(d, color, cf, parent)
	return B.part({ Shape = Enum.PartType.Ball, Size = Vector3.new(d, d, d), Color = color, CFrame = cf or CFrame.identity,
		CanCollide = false, Parent = parent })
end

------------------------------------------------------------------ weapons
local V = Vector3.new
local W = {
	hammer = { { V(0.3, 0.3, 3.6), 1.4, nil, nil, "5C4033", "Wood" }, { V(1.1, 2.2, 1.1), 3.3, nil, nil, nil, "Metal" } },
	sword = { { V(0.3, 0.3, 1), 0.2, nil, nil, "2A2A2A" }, { V(1.3, 0.25, 0.25), 0.8, nil, nil, "C9A227", "Metal" },
		{ V(0.15, 0.5, 4.2), 3.0, nil, nil, nil, "Metal" } },
	needles = { { V(0.12, 0.12, 3), 1.4, -0.15 }, { V(0.12, 0.12, 3), 1.4, 0.15 } },
	rifle = { { V(0.4, 0.7, 1.2), -0.2, nil, nil, "6B4A2A", "Wood" }, { V(0.35, 0.5, 2.2), 1.4 },
		{ V(0.2, 0.2, 2.4), 3.4, nil, 0.1, "222222", "Metal" } },
	sickle = { { V(0.25, 0.25, 2.4), 1.0, nil, nil, "4A3A2A", "Wood" }, { V(0.12, 1.8, 0.35), 2.3, nil, 0.8, nil, "Metal" },
		{ V(0.12, 0.35, 1.2), 1.8, nil, 1.6, nil, "Metal" } },
	lipstick = { { V(0.5, 0.5, 1.4), 0.6, nil, nil, "1C1C1C" }, { V(0.15, 0.8, 3), 2.6, nil, nil, "B0B0B8", "Metal" },
		{ V(0.2, 0.9, 0.5), 4.1 } },
	cane = { { V(0.22, 0.22, 3.4), 1.6 }, { V(0.6, 0.6, 0.6), 3.4, nil, nil, "E8E8E8" } },
	dice = { { V(0.45, 0.45, 0.45), 0.4, -0.2 }, { V(0.45, 0.45, 0.45), 0.5, 0.25, 0.2 } },
	trident = { { V(0.2, 0.2, 4.5), 1.8 }, { V(1.4, 0.15, 0.15), 4.0 }, { V(0.12, 0.12, 0.9), 4.5, -0.6 },
		{ V(0.12, 0.12, 1.2), 4.6 }, { V(0.12, 0.12, 0.9), 4.5, 0.6 } },
	whip = { { V(0.25, 0.25, 1), 0.4, nil, nil, "2A1A0A" }, { V(0.12, 0.12, 1.4), 1.5, nil, -0.3 },
		{ V(0.1, 0.1, 1.4), 2.6, nil, -0.8 } },
	claws = { { V(0.06, 0.06, 1.1), 0.6, -0.15, nil, nil, "Metal" }, { V(0.06, 0.06, 1.2), 0.65, 0, nil, nil, "Metal" },
		{ V(0.06, 0.06, 1.1), 0.6, 0.15, nil, nil, "Metal" } },
	clubs = { { V(0.3, 0.3, 1.6), 0.8 }, { V(0.6, 0.6, 0.6), 1.8, nil, nil, "F0F0F0" } },
	lance = { { V(0.3, 0.3, 5), 2.2 }, { V(1.2, 1.2, 0.2), 0.3, nil, nil, "C9A227", "Metal" } },
	fist = {},
	-- a seventh value of true puts the piece in the left hand
	pistols = { { V(0.22, 0.5, 0.3), 0.05, nil, -0.15, "4A3322", "Wood" }, { V(0.2, 0.28, 1.3), 0.6, nil, 0.2, nil, "Metal" },
		{ V(0.22, 0.5, 0.3), 0.05, nil, -0.15, "4A3322", "Wood", true }, { V(0.2, 0.28, 1.3), 0.6, nil, 0.2, nil, "Metal", true } },
	board = { { V(0.22, 1.1, 3.6), 1.5 }, { V(0.24, 1.0, 1.2), 1.5, nil, nil, "1C1C1C" }, { V(0.5, 1.2, 0.3), 0.5, -0.25, nil, "FF3B3B" }, { V(0.5, 1.2, 0.3), 2.5, -0.25, nil, "3B7BFF" } },
}

------------------------------------------------------------------ canon weapon models
-- Characters.model names one of these; `weapon` still names the kind (attack style, the stand-in above).
-- Each draws one weapon from the comic's own art, piece by piece, in the grip's frame:
-- -Z runs from the hand to the tip or head, Y is a blade's edge line and a hammer's striking line, X a blade's flat.
-- scale fits the drawing to an avatar; tilt (radians) lifts it from the hanging hand's straight-down toward forward,
-- so the idle arm holds it out in front, clear of the floor (measured in Studio: positive tilts it forward; negative swings it behind).
local M = {}
local CF, ANG = CFrame.new, CFrame.Angles
local function seg(add, d, from, to, color, mat) -- a round section of haft or grip, `from` to `to` studs out from the hand
	return add("Cylinder", V(to - from, d, d), CF(0, 0, -(from + to) / 2) * ANG(0, math.pi / 2, 0), color, mat)
end
local function rod(add, a, b, w, color, mat) -- a straight piece from point a to point b
	return add("Block", V(w, w, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, mat)
end
local function letter(p, face, text, color)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.LightInfluence, sg.CanvasSize = face, 0.6, Vector2.new(60, 60)
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Font, t.TextScaled = UDim2.fromScale(1, 1), 1, Enum.Font.Bangers, true
	t.Text, t.TextColor3, t.Parent = text, B.hex(color), sg
	sg.Parent = p
end

-- The Warhammer of Zillyhoo as John carries it (Homestuck's "Zillyhoo" page; the MSPA wiki's Warhammer_of_Zillyhoo.png):
-- a cyan grip banded in yellow with a flared butt, a red and blue striped haft, a yellow collar marked Z, a blue head
-- with a cyan notched band, and a rainbow tassel hanging to a smiling pink ball (with the blue triangular brows John's
-- and Gamzee's copies have) and a little yellow star.
M.zillyhoo = { scale = 0.72, tilt = 1.1 }
function M.zillyhoo.build(add)
	seg(add, 0.62, -0.75, -0.55, "33C8F0")
	seg(add, 0.46, -0.55, -0.45, "33C8F0")
	for i = 0, 5 do seg(add, 0.34, -0.45 + i * 0.2, -0.25 + i * 0.2, i % 2 == 0 and "33C8F0" or "F5D300") end
	for i = 0, 11 do seg(add, 0.3, 0.75 + i * 0.25, 1.0 + i * 0.25, i % 2 == 0 and "E0262C" or "2A3AD8") end
	local collar = add("Block", V(0.74, 0.74, 0.42), CF(0, 0, -3.96), "F5C800")
	letter(collar, Enum.NormalId.Right, "Z", "111111")
	letter(collar, Enum.NormalId.Left, "Z", "111111")
	add("Block", V(1.5, 2.6, 1.6), CF(0, 0, -4.97), "1D4FE0")
	add("Block", V(1.54, 0.56, 1.64), CF(0, 0.55, -4.97), "3DCBF5")
	for _, x in { -0.77, 0.77 } do -- the band's notched lower edge
		for _, z in { -0.52, 0, 0.52 } do add("Block", V(0.05, 0.24, 0.3), CF(x, 0.15, -4.97 + z), "3DCBF5") end
	end
	local ball = V(0, -1.75, -2.65)
	for i, c in { "E0262C", "F58A1E", "F5D300", "3CC43C", "2A3AD8", "9A3AD8" } do
		local x = (i - 3.5) * 0.09
		rod(add, V(x, -0.3, -3.8), ball + V(x * 0.4, 0.3, 0), 0.08, c)
	end
	add("Ball", V(0.8, 0.8, 0.8), CF(ball), "FF7AE6")
	for i = -2, 2 do -- the smile, on the ball's outward side
		add("Block", V(0.06, 0.06, 0.07), CF(ball + V(0.37, -0.06 - (0.1 - 0.025 * i * i), i * 0.075)), "111111")
	end
	for _, s in { -1, 1 } do add("Wedge", V(0.05, 0.1, 0.16), CF(ball + V(0.36, 0.15, s * 0.12)) * ANG(0, 0, 0), "3F7BFF") end
	local star = V(0.8, -1.05, -3.15)
	rod(add, V(0.3, -0.3, -3.7), star, 0.07, "E0262C")
	rod(add, V(0.36, -0.3, -3.62), star, 0.07, "F5D300")
	for k = 0, 1 do add("Block", V(0.06, 0.36, 0.36), CF(star) * ANG(k * math.pi / 4, 0, 0), "F5E000", "Neon") end
end

-- Caledscratch, the sword Davesprite alchemized from the broken Caledfwlch (MSPA wiki Bladekind, OldCaledscratch.png):
-- a white grip wound with black and a round pommel, a turntable for a guard (a square deck in a dark frame, a black
-- record with a red label on each face, tonearm rods across it), and a long white double edge with a fuller and dark
-- rails along the first stretch of blade.
M.caledscratch = { scale = 0.62, tilt = 1.15 }
function M.caledscratch.build(add)
	add("Ball", V(0.42, 0.42, 0.42), CF(0, 0, 0.72), "F0F0F2", "Metal")
	seg(add, 0.26, -0.55, 0.6, "F0F0F2")
	for i = 0, 5 do add("Cylinder", V(0.05, 0.28, 0.28), CF(0, 0, 0.4 - i * 0.18) * ANG(0, math.pi / 2, 0) * ANG(0, 0, 0.35), "1A1A1A") end
	add("Block", V(0.26, 1.3, 1.1), CF(0, 0, -1.1), "1C1C1E", "Metal")
	add("Block", V(0.3, 1.12, 0.92), CF(0, 0, -1.1), "D6D6DA", "Metal")
	for _, s in { -1, 1 } do
		add("Cylinder", V(0.04, 0.82, 0.82), CF(s * 0.17, 0, -1.1), "111111")
		add("Cylinder", V(0.04, 0.26, 0.26), CF(s * 0.19, 0, -1.1), "D0202A")
		add("Cylinder", V(0.04, 0.06, 0.06), CF(s * 0.21, 0, -1.1), "EEEEEE", "Metal")
		rod(add, V(0, s * 0.55, -1.5), V(0, s * 1.25, -0.4), 0.05, "2A2A2A", "Metal")
	end
	add("Block", V(0.06, 2.8, 0.06), CF(0, 0, -0.62), "2A2A2A", "Metal")
	for _, s in { -1, 1 } do add("Ball", V(0.14, 0.14, 0.14), CF(0, s * 1.4, -0.62), "2A2A2A", "Metal") end
	add("Block", V(0.09, 0.4, 1.8), CF(0, 0, -2.5), "EDEDF0", "Metal")
	for _, s in { -1, 1 } do
		add("Block", V(0.13, 0.08, 1.8), CF(0, s * 0.24, -2.5), "1C1C1E", "Metal")
		add("Block", V(0.15, 0.12, 0.1), CF(0, s * 0.24, -3.4), "1C1C1E", "Metal")
	end
	add("Block", V(0.08, 0.5, 2.3), CF(0, 0, -4.55), "EDEDF0", "Metal")
	add("Block", V(0.09, 0.05, 4.1), CF(0, 0, -3.65), "9A9AA6", "Metal")
	add("Wedge", V(0.08, 0.25, 0.7), CF(0, 0.125, -6.05), "EDEDF0", "Metal")
	add("Wedge", V(0.08, 0.25, 0.7), CF(0, -0.125, -6.05) * ANG(0, 0, math.pi), "EDEDF0", "Metal")
end
B.models = M

-- Builds weapon parts welded to `hand` (BasePart): the canon `model` when there is one, else the stand-in for `kind`.
-- Returns a Folder.
function B.weapon(kind, color, hand, model)
	local f = Instance.new("Folder")
	f.Name = "Weapon"
	local right, left = hand, hand.Parent:FindFirstChild("LeftHand")
	if model and M[model] then
		local grip = right:FindFirstChild("RightGripAttachment")
		local m = M[model]
		local base = (grip and grip.WorldCFrame or right.CFrame) * ANG(m.tilt, 0, 0)
		local k = m.scale
		m.build(function(shape, size, cf, col, mat)
			size, cf = size * k, cf - cf.Position + cf.Position * k
			local p = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
			if shape == "Ball" or shape == "Cylinder" then p.Shape = Enum.PartType[shape] end
			p.Size, p.Color, p.Material = size, B.hex(col), Enum.Material[mat or "SmoothPlastic"]
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, false, true, false
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.CFrame = base * cf
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = right, p, p
			p.Parent = f
			return p
		end)
		f.Parent = right.Parent
		return f
	end
	for _, s in W[kind] or {} do
		hand = s[7] and left or right
		local grip = hand:FindFirstChild(s[7] and "LeftGripAttachment" or "RightGripAttachment")
		local base = grip and grip.WorldCFrame or hand.CFrame
		local p = B.part({ Size = s[1], Color = s[5] or color, Material = s[6] or "SmoothPlastic", CanCollide = false,
			Massless = true, Anchored = false, CanQuery = false, CanTouch = false,
			CFrame = base * CFrame.new(s[3] or 0, s[4] or 0, -s[2]) })
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = hand, p
		w.Parent = p
		p.Parent = f
	end
	f.Parent = right.Parent
	return f
end

------------------------------------------------------------------ costume pieces
-- { body part, size, offset, colour (1 main, 2 trim, 3 glow), opts }. Sizes and offsets are fractions of that body part,
-- so every piece fits every avatar. Sway is read by client/Poses, which swings those pieces.
local function both(part, size, off, color, opts) return { "Right" .. part, size, off, color, opts }, { "Left" .. part, size, off, color, opts } end
local G = {
	coat = { { "UpperTorso", V(1.08, 1.04, 1.14), V(0, 0, 0), 1, { mat = "Fabric" } }, { "UpperTorso", V(0.28, 1.05, 0.06), V(0, 0, -0.58), 2 },
		{ "UpperTorso", V(0.5, 0.16, 1.2), V(0, 0.48, 0), 2 }, both("UpperArm", V(1.12, 0.9, 1.12), V(0, 0, 0), 1, { mat = "Fabric" }) },
	cape = { { "UpperTorso", V(1.15, 1.9, 0.08), V(0, -0.45, 0.66), 1, { Sway = 1, mat = "Fabric" } }, { "UpperTorso", V(1.15, 0.12, 0.1), V(0, 0.46, 0.62), 2 },
		{ "UpperTorso", V(0.14, 0.14, 0.14), V(-0.42, 0.44, -0.56), 3, { mat = "Neon" } }, { "UpperTorso", V(0.14, 0.14, 0.14), V(0.42, 0.44, -0.56), 3, { mat = "Neon" } } },
	belt = { { "LowerTorso", V(1.1, 0.7, 1.14), V(0, 0.1, 0), 2 }, { "LowerTorso", V(0.24, 0.8, 0.12), V(0, 0.1, -0.6), 3, { mat = "Metal" } } },
	boots = { both("LowerLeg", V(1.16, 0.6, 1.16), V(0, -0.2, 0), 2) },
}

function B.gear(char, pieces, colors)
	local f = Instance.new("Folder")
	f.Name = "HSGear"
	for _, name in pieces or {} do
		for _, g in G[name] do
			local on = char:FindFirstChild(g[1])
			if not on then continue end -- R6 bodies have no such part
			local o = g[5] or {}
			local at = CFrame.new(on.Size * g[3])
			local p = B.part({ Size = on.Size * g[2], Color = colors[g[4]], Material = o.mat or "SmoothPlastic", Anchored = false, CanCollide = false,
				CanQuery = false, CanTouch = false, Massless = true, CastShadow = o.mat ~= "Neon", CFrame = on.CFrame * at })
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = on, p, at
			w:SetAttribute("Sway", o.Sway)
			w.Parent = p
			p.Parent = f
		end
	end
	f.Parent = char
	return f
end
for name, list in G do for _, g in list do assert(type(g[1]) == "string" and g[4], "bad costume piece in " .. name) end end

------------------------------------------------------------------ companions
-- Returns model, animated = { {part, baseCFrame, mode, index} }. core is model.PrimaryPart.
function B.companion(def, id)
	local m = Instance.new("Model")
	m.Name = id
	local core = B.part({ Name = "Core", Size = V(0.4, 0.4, 0.4), Transparency = 1, CanCollide = false, Parent = m })
	m.PrimaryPart = core
	local anim = {}
	local col, glow = def.color, def.glow
	local function add(p, mode, i)
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		p.Parent = m
		table.insert(anim, { p, p.CFrame, mode, i or 0 })
		return p
	end
	local function eyes(z, y, sep, d, c)
		return add(B.ball(d or 0.32, c or "111111", CFrame.new(-sep, y, z))),
			add(B.ball(d or 0.32, c or "111111", CFrame.new(sep, y, z)))
	end

	if def.move == "float" then -- kernelsprite: head over a tapering ghost tail
		add(B.ball(2, col, CFrame.identity))
		for i = 1, 4 do
			local p = add(B.ball(1.5 - i * 0.25, col, CFrame.new(0, -0.8 * i, 0.35 * i)), "tail", i)
			p.Transparency = 0.1 + i * 0.12
		end
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = B.hex(glow), 8, 0.8
		light.Parent = core
	end

	if id == "nannasprite" then
		eyes(-0.92, 0.15, 0.35)
		add(B.ellipsoid(V(0.5, 0.5, 1.4), "C83C8C", CFrame.new(-0.7, 0.9, 0.1) * CFrame.Angles(0, 0, 0.7)), "flop", 1)
		add(B.ellipsoid(V(0.5, 0.5, 1.4), "3C3CC8", CFrame.new(0.7, 0.9, 0.1) * CFrame.Angles(0, 0, -0.7)), "flop", 2)
		add(B.ball(0.35, "FFD700", CFrame.new(-1.2, 0.5, 0.1)), "flop", 1)
		add(B.ball(0.35, "FFD700", CFrame.new(1.2, 0.5, 0.1)), "flop", 2)
	elseif id == "jaspersprite" then
		eyes(-0.92, 0.15, 0.38, 0.34, "E8D040")
		add(B.part({ Size = V(0.3, 0.7, 0.5), Color = col, CFrame = CFrame.new(-0.55, 1.0, -0.1) * CFrame.Angles(0, 0, 0.3) }))
		add(B.part({ Size = V(0.3, 0.7, 0.5), Color = col, CFrame = CFrame.new(0.55, 1.0, -0.1) * CFrame.Angles(0, 0, -0.3) }))
	elseif id == "davesprite" then
		add(B.part({ Size = V(1.5, 0.3, 0.2), Color = "111111", CFrame = CFrame.new(0, 0.2, -0.95) }))
		add(B.part({ Size = V(0.5, 0.35, 0.8), Color = "B5601A", CFrame = CFrame.new(0, -0.2, -1.2) }))
		add(B.part({ Size = V(0.15, 0.9, 1.6), Color = "D9701A", CFrame = CFrame.new(-1.15, 0, 0.3) }), "wing", -1)
		add(B.part({ Size = V(0.15, 0.9, 1.6), Color = "D9701A", CFrame = CFrame.new(1.15, 0, 0.3) }), "wing", 1)
	elseif id == "becsprite" then
		local l, r = eyes(-0.92, 0.2, 0.38, 0.32, "4AC925")
		l.Material, r.Material = Enum.Material.Neon, Enum.Material.Neon
		add(B.ellipsoid(V(0.45, 1, 0.3), col, CFrame.new(-0.6, 0.9, 0.1)), "flop", 1)
		add(B.ellipsoid(V(0.45, 1, 0.3), col, CFrame.new(0.6, 0.9, 0.1)), "flop", 2)
		add(B.ellipsoid(V(0.8, 0.6, 1), col, CFrame.new(0, -0.25, -0.9)))
		add(B.ball(0.22, "111111", CFrame.new(0, -0.15, -1.4)))
	elseif id == "lilcal" then
		add(B.part({ Size = V(0.9, 1.1, 0.5), Color = col, CFrame = CFrame.identity }))
		add(B.ball(1.3, col, CFrame.new(0, 1.2, 0)))
		eyes(-0.6, 1.3, 0.25, 0.36)
		add(B.part({ Size = V(0.25, 1.3, 0.25), Color = col, CFrame = CFrame.new(-0.6, -0.15, 0) }), "dangle", 1)
		add(B.part({ Size = V(0.25, 1.3, 0.25), Color = col, CFrame = CFrame.new(0.6, -0.15, 0) }), "dangle", 2)
		add(B.part({ Size = V(0.3, 1, 0.3), Color = col, CFrame = CFrame.new(-0.25, -1.05, 0) }))
		add(B.part({ Size = V(0.3, 1, 0.3), Color = col, CFrame = CFrame.new(0.25, -1.05, 0) }))
	elseif id == "salamander" then
		add(B.ellipsoid(V(0.9, 1.3, 0.8), col, CFrame.identity))
		add(B.ellipsoid(V(1, 0.8, 1), col, CFrame.new(0, 0.95, -0.15)))
		eyes(-0.6, 1.05, 0.25, 0.2)
		add(B.ellipsoid(V(0.4, 0.4, 1.4), col, CFrame.new(0, -0.4, 0.8)), "tail", 1)
	elseif id == "turtle" then
		add(B.ellipsoid(V(1.8, 1.0, 2.0), "3E5E28", CFrame.identity))
		add(B.ball(0.75, col, CFrame.new(0, 0.15, -1.15)))
		eyes(-1.45, 0.3, 0.18, 0.15)
		for _, o in { V(-0.7, -0.45, -0.6), V(0.7, -0.45, -0.6), V(-0.7, -0.45, 0.6), V(0.7, -0.45, 0.6) } do
			add(B.ball(0.45, col, CFrame.new(o)), "step", o.Z > 0 and 1 or 2)
		end
	end
	return m, anim
end

-- Sprite companion override. The old part-built function above remains as a
-- fallback reference, but all callers now receive a crisp, glowing PNG sprite.
function B.companion(def, id)
	local spriteDefs = require(script.Parent:WaitForChild("CompanionSprites"))
	local s = spriteDefs[id] or {}
	local m = Instance.new("Model")
	m.Name = id
	local core = B.part({ Name = "Core", Size = V(0.4, 0.4, 0.4), Transparency = 1, CanCollide = false, Parent = m })
	m.PrimaryPart = core
	for state, image in s do
		if type(image) == "string" then m:SetAttribute("Sprite_" .. state, image) end
	end
	m:SetAttribute("SpriteState", "idle")

	local bb = Instance.new("BillboardGui")
	bb.Name = "Sprite"
	bb.Size = UDim2.fromScale((s.width or 150) / 50, (s.height or 160) / 50) -- studs, so it shrinks with distance like a real object
	bb.StudsOffset = Vector3.new(0, s.offset or 1.7, 0)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 120
	bb.Parent = core

	local glow = Instance.new("ImageLabel")
	glow.Name = "SpriteGlow"
	glow.BackgroundTransparency = 1
	glow.Image = s.idle or ""
	glow.ImageColor3 = B.hex(def.glow or def.color or "FFFFFF")
	glow.ImageTransparency = 0.58
	glow.Size = UDim2.fromScale(1.18, 1.18)
	glow.Position = UDim2.fromScale(-0.09, -0.09)
	glow.ScaleType = Enum.ScaleType.Fit
	glow.ZIndex = 1
	glow.Parent = bb

	local main = Instance.new("ImageLabel")
	main.Name = "SpriteMain"
	main.BackgroundTransparency = 1
	main.Image = s.idle or ""
	main.ImageColor3 = Color3.new(1, 1, 1)
	main.Size = UDim2.fromScale(1, 1)
	main.ScaleType = Enum.ScaleType.Fit
	main.ZIndex = 2
	main.Parent = bb

	local light = Instance.new("PointLight")
	light.Name = "SpriteGlowLight"
	light.Color = B.hex(def.glow or def.color or "FFFFFF")
	light.Range = 10
	light.Brightness = 0.65
	light.Shadows = false
	light.Parent = core

	return m, {}
end

return B

