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

-- Builds weapon parts welded to `hand` (BasePart). Returns a Folder.
function B.weapon(kind, color, hand)
	local f = Instance.new("Folder")
	f.Name = "Weapon"
	local right, left = hand, hand.Parent:FindFirstChild("LeftHand")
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

