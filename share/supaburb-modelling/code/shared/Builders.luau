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
-- scale fits the drawing to an avatar. In the hand, the grip's -Z runs down the arm and its +Y faces the palm's front
-- (the same in both hands: RightGrip/LeftGripAttachment share one CFrame). Melee models tilt (radians, about X) from
-- straight down the arm toward the front, so the idle arm carries them clear of the floor; guns hang off a Pivot that
-- client/FX swings onto the aim for each shot, so `hold` is only how they are carried between shots (rifles tilted up
-- like the melee weapons, pistols straight).
local M = {}
local CF, ANG = CFrame.new, CFrame.Angles
local function seg(add, d, from, to, color, mat, y) -- a round section of haft, grip or barrel, `from` to `to` studs out from the hand
	return add("Cylinder", V(to - from, d, d), CF(0, y or 0, -(from + to) / 2) * ANG(0, math.pi / 2, 0), color, mat)
end
local function tip(add, w, len, at, y, color, mat, thick) -- a point made of two wedges, aimed along -Z
	add("Wedge", V(thick or 0.08, w / 2, len), CF(0, (y or 0) + w / 4, -at - len / 2), color, mat)
	add("Wedge", V(thick or 0.08, w / 2, len), CF(0, (y or 0) - w / 4, -at - len / 2) * ANG(0, 0, math.pi), color, mat)
end
local function scope(add, from, to, y, d, color) -- a telescopic sight: tube, bells at both ends, two mounts
	seg(add, d, from, to, color, "Metal", y)
	seg(add, d * 1.45, from - 0.06, from + 0.12, color, "Metal", y)
	seg(add, d * 1.45, to - 0.12, to + 0.06, color, "Metal", y)
	for _, f in { from + (to - from) * 0.25, from + (to - from) * 0.75 } do add("Block", V(0.06, y - 0.3, 0.08), CF(0, (y + 0.3) / 2, -f), color, "Metal") end
end
local function guard(add, f, y, color) -- trigger and trigger guard below the receiver at `f` studs out
	add("Block", V(0.04, 0.04, 0.34), CF(0, y - 0.17, -f), color, "Metal")
	add("Block", V(0.04, 0.17, 0.04), CF(0, y - 0.085, -f - 0.17), color, "Metal")
	add("Block", V(0.03, 0.12, 0.03), CF(0, y - 0.07, -f + 0.02) * ANG(0.3, 0, 0), color, "Metal")
end

-- Guns: between shots a rifle is carried tilted up from the arm, a pistol straight on; each shot swings it onto the aim.
-- Their +Y is the sights' side. The part named Muzzle (MuzzleL in the left hand) is where shots and flashes start.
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
-- Jade's Hunting Rifle (MSPA wiki Riflekind, Hunting_rifle.png: drawn white): a long barrel with a front sight, a
-- forestock, the receiver with its bolt, a black scope, a trigger guard, and a stock that drops to a wide butt.
M.hunting_rifle = { scale = 0.9, hold = ANG(1.0, 0, 0) }
function M.hunting_rifle.build(add)
	local body, ink = "ECE8DF", "1A1A1A"
	seg(add, 0.14, 0.9, 4.4, body, "Metal", 0.33).Name = "Barrel"
	add("Block", V(0.05, 0.06, 0.05), CF(0, 0.33, -4.42), ink).Name = "Muzzle"
	add("Block", V(0.04, 0.14, 0.08), CF(0, 0.45, -4.25), ink)
	add("Block", V(0.24, 0.26, 1.7), CF(0, 0.18, -1.7), body, "Wood")
	add("Block", V(0.22, 0.32, 1.3), CF(0, 0.3, -0.35), body)
	add("Block", V(0.3, 0.06, 0.06), CF(0.16, 0.38, -0.05), ink, "Metal")
	add("Ball", V(0.11, 0.11, 0.11), CF(0.32, 0.38, -0.05), ink, "Metal")
	scope(add, -0.2, 1.0, 0.64, 0.16, ink)
	guard(add, 0.3, 0.14, ink)
	add("Block", V(0.2, 0.46, 0.26), CF(0, -0.02, 0.22) * ANG(-0.35, 0, 0), body, "Wood")
	add("Block", V(0.22, 0.32, 1.3), CF(0, 0.2, 1.0), body, "Wood")
	add("Wedge", V(0.22, 0.42, 1.0), CF(0, -0.17, 1.15) * ANG(0, 0, math.pi), body, "Wood")
	add("Block", V(0.24, 0.78, 0.1), CF(0, 0.0, 1.68), ink)
end

-- Roxy's Laser Gun (Riflekind, RoxyLaser.png): grey, an arrowhead muzzle on a thin barrel, a striped foregrip, a top
-- rail with a tall rear post, a dark band, a squared-off stock and a pistol grip with a dark heel.
M.laser_gun = { scale = 0.85, hold = ANG(1.0, 0, 0) }
function M.laser_gun.build(add)
	local grey, dark, band = "9C9CA2", "6E6E76", "4A4A52"
	seg(add, 0.12, 1.6, 3.6, grey, "Metal", 0.3)
	tip(add, 0.44, 0.36, 3.6, 0.3, grey, "Metal", 0.12)
	add("Block", V(0.05, 0.05, 0.05), CF(0, 0.3, -3.97), grey).Name = "Muzzle"
	add("Block", V(0.28, 0.5, 2.2), CF(0, 0.22, -0.6), grey, "Metal")
	add("Block", V(0.3, 0.3, 1.1), CF(0, -0.02, -1.15), grey, "Metal")
	for i = 0, 3 do add("Block", V(0.31, 0.36, 0.08), CF(0, 0.0, -0.75 - i * 0.24) * ANG(0.6, 0, 0), dark) end
	add("Block", V(0.14, 0.1, 1.4), CF(0, 0.52, -0.6), grey, "Metal")
	add("Block", V(0.1, 0.32, 0.12), CF(0, 0.7, 0.05), grey, "Metal")
	add("Block", V(0.32, 0.36, 0.14), CF(0, 0.22, 0.55), band, "Metal")
	add("Block", V(0.3, 0.62, 1.5), CF(0, 0.13, 1.35), grey, "Metal")
	add("Wedge", V(0.3, 0.3, 0.9), CF(0, -0.32, 1.65) * ANG(0, 0, math.pi), grey, "Metal")
	add("Block", V(0.22, 0.58, 0.24), CF(0, -0.24, 0.1) * ANG(-0.25, 0, 0), grey, "Metal")
	add("Block", V(0.24, 0.08, 0.3), CF(0, -0.52, 0.18), dark)
	guard(add, -0.2, 0.0, band)
end

-- Mom's Rifle (Riflekind, Shotgun.png; the wiki likens it to a PSG-1): pale grey, a long plain barrel, a striped
-- foregrip, a scope, a dark band, a long stock and a pistol grip with a rosy heel.
M.moms_rifle = { scale = 0.85, hold = ANG(1.0, 0, 0) }
function M.moms_rifle.build(add)
	local grey, dark, band = "BABABF", "8E8E95", "5A5A62"
	seg(add, 0.16, 1.6, 4.5, grey, "Metal", 0.28)
	add("Block", V(0.06, 0.06, 0.06), CF(0, 0.28, -4.52), grey).Name = "Muzzle"
	add("Block", V(0.28, 0.42, 2.0), CF(0, 0.2, -0.6), grey, "Metal")
	add("Block", V(0.3, 0.28, 1.1), CF(0, -0.02, -1.1), grey, "Metal")
	for i = 0, 3 do add("Block", V(0.31, 0.34, 0.08), CF(0, -0.02, -0.72 - i * 0.24) * ANG(0.6, 0, 0), dark) end
	scope(add, -0.1, 1.3, 0.62, 0.18, band)
	add("Block", V(0.32, 0.34, 0.12), CF(0, 0.2, 0.45), band, "Metal")
	add("Block", V(0.3, 0.5, 1.5), CF(0, 0.15, 1.25), grey, "Metal")
	add("Wedge", V(0.3, 0.3, 1.0), CF(0, -0.25, 1.5) * ANG(0, 0, math.pi), grey, "Metal")
	add("Block", V(0.22, 0.58, 0.24), CF(0, -0.24, 0.05) * ANG(-0.25, 0, 0), grey, "Metal")
	add("Block", V(0.24, 0.08, 0.3), CF(0, -0.52, 0.13), "A08C86")
	guard(add, -0.25, 0.0, band)
end

-- Ahab's Crosshairs (Riflekind, Ahab.png): a blue harpoon gun whose stock and trigger make a seahorse, a dark-blue
-- scope, a thin barrel, and the crackling light at the tip it fires instead of harpoons.
M.ahabs_crosshairs = { scale = 0.9, hold = ANG(1.0, 0, 0) }
function M.ahabs_crosshairs.build(add)
	local blue, deep, pale, scopeC = "1A3CF0", "0E1F9C", "8FA4F8", "1A2FB8"
	seg(add, 0.1, 1.4, 4.1, "4A6AF8", "Metal", 0.25)
	local spark = add("Block", V(0.1, 0.36, 0.36), CF(0, 0.25, -4.25) * ANG(math.pi / 4, 0, 0), "E2C6FF", "Neon")
	spark.Name = "Muzzle"
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = B.hex("B070FF"), 7, 1.4, spark
	add("Block", V(0.34, 0.5, 2.0), CF(0, 0.25, -0.7), blue)
	add("Block", V(0.36, 0.26, 1.0), CF(0, 0.05, -1.2), deep)
	scope(add, 0.0, 1.1, 0.66, 0.18, scopeC)
	add("Block", V(0.3, 0.18, 2.1), CF(0, 0.42, 1.25), blue)
	for i = 0, 5 do -- the seahorse's ribbed body, curling down to the butt
		add("Block", V(0.3, 0.4, 0.36), CF(0, 0.12 + 0.1 * math.sin(i * 1.3), 0.45 + i * 0.34), i % 2 == 0 and "6F8CF5" or pale)
	end
	add("Block", V(0.32, 0.72, 0.26), CF(0, 0.08, 2.4), blue)
	add("Block", V(0.22, 0.55, 0.22), CF(0, -0.25, -0.15) * ANG(-0.2, 0, 0), pale)
	add("Ball", V(0.2, 0.2, 0.2), CF(0, -0.52, -0.08), pale)
	guard(add, 0.1, 0.0, pale)
end

-- Grandpa's flintlock pistols, one per hand (Pistolkind, Flintlock_Pistol.png): a dark banded barrel over a wooden
-- forestock, a silver lock with its cock and frizzen, and a curved wooden grip ending in a silver cap.
M.flintlocks = { scale = 0.95, hold = CFrame.identity, dual = true }
function M.flintlocks.build(add, left)
	local iron, band, wood, silver = "3A3A3E", "8A8A90", "3A2418", "A8A8B0"
	seg(add, 0.16, 0.35, 1.9, iron, "Metal", 0.18)
	for _, f in { 0.8, 1.3, 1.82 } do seg(add, 0.2, f, f + 0.06, band, "Metal", 0.18) end
	add("Block", V(0.05, 0.05, 0.05), CF(0, 0.18, -1.92), iron).Name = left and "MuzzleL" or "Muzzle"
	add("Block", V(0.16, 0.12, 1.2), CF(0, 0.06, -0.95), wood, "Wood")
	add("Block", V(0.2, 0.22, 0.5), CF(0, 0.15, -0.15), silver, "Metal")
	add("Block", V(0.06, 0.25, 0.08), CF(0, 0.36, -0.05) * ANG(-0.4, 0, 0), silver, "Metal")
	add("Ball", V(0.09, 0.09, 0.09), CF(0, 0.48, -0.1), silver, "Metal")
	add("Block", V(0.06, 0.18, 0.06), CF(0, 0.32, -0.32), silver, "Metal")
	add("Block", V(0.2, 0.55, 0.26), CF(0, -0.12, 0.18) * ANG(-0.5, 0, 0), wood, "Wood")
	add("Ball", V(0.26, 0.26, 0.26), CF(0, -0.36, 0.36), silver, "Metal")
	guard(add, 0.25, 0.02, silver)
end

-- Jake's Twin M9 Berettas (Pistolkind): black slides with the silver barrel showing through the open top, dark grip
-- panels, a hammer, sights; one per hand.
M.berettas = { scale = 0.95, hold = CFrame.identity, dual = true }
function M.berettas.build(add, left)
	local black, steel, panel = "1C1C1E", "B8B8C0", "3A3A3E"
	add("Block", V(0.2, 0.22, 1.0), CF(0, 0.22, -0.45), black, "Metal")
	seg(add, 0.13, 0.4, 0.98, steel, "Metal", 0.3)
	add("Block", V(0.05, 0.05, 0.05), CF(0, 0.3, -1.0), steel).Name = left and "MuzzleL" or "Muzzle"
	add("Block", V(0.18, 0.12, 0.8), CF(0, 0.06, -0.45), black, "Metal")
	add("Block", V(0.03, 0.05, 0.04), CF(0, 0.355, -0.92), black)
	add("Block", V(0.12, 0.05, 0.04), CF(0, 0.355, 0.0), black)
	add("Block", V(0.06, 0.1, 0.06), CF(0, 0.3, 0.08), black, "Metal")
	add("Block", V(0.2, 0.6, 0.28), CF(0, -0.2, 0.08) * ANG(-0.25, 0, 0), black)
	add("Block", V(0.22, 0.42, 0.2), CF(0, -0.2, 0.08) * ANG(-0.25, 0, 0), panel)
	guard(add, 0.15, 0.0, black)
end
B.models = M

-- The rest of the roster's signature weapons, each from its specibus page on the MSPA wiki (the file named in its note).
local function flat(add, a, b, wide, thick, color, mat) -- a flat strip (a blade's run) from a to b, its width in the Y-Z plane
	return add("Block", V(thick, wide, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b, Vector3.xAxis:Cross(b - a)), color, mat)
end
local function turned(add, a) -- the same drawing given a turn about the handle (the grip's Z): X is the wielder's side to side
	return function(shape, size, cf, col, mat) return add(shape, size, ANG(0, 0, a) * cf, col, mat) end
end
local AX, AZ = 1, -1 -- the corner of a CornerWedgePart that its two sloped faces rise to (measured in Studio)
local function pyramid(add, c, s, h, down, c1, c2, mat) -- a square pyramid of four corner wedges, base centred on c
	for q = 0, 3 do
		local r = CF(c) * (down and ANG(math.pi, 0, 0) or CFrame.identity) * ANG(0, q * math.pi / 2, 0)
		add("CornerWedge", V(s / 2, h, s / 2), r * CF(-AX * s / 4, h / 2, -AZ * s / 4), q % 2 == 0 and c1 or c2, mat)
	end
end

-- Rose's Needlewands (Needlekind, Wands.png): a red ball on the end, a navy collar, and a long blue needle wound with a
-- yellow spiral, tapering to a point, with a faint cyan glow. One in each hand.
M.needlewands = { scale = 0.7, tilt = 1.1, dual = true }
function M.needlewands.build(add)
	add("Ball", V(0.36, 0.36, 0.36), CF(0, 0, 0.42), "D8262A")
	add("Ball", V(0.12, 0.12, 0.12), CF(0.08, 0.1, 0.5), "F5A623")
	seg(add, 0.24, -0.25, 0.2, "1B3F94")
	seg(add, 0.3, 0.2, 0.34, "12306E")
	local n = 13
	for i = 0, n - 1 do
		local d = 0.2 - 0.12 * i / n
		local shaft = seg(add, d, 0.34 + i * 0.25, 0.59 + i * 0.25, i % 2 == 0 and "1E5FC8" or "F5C518")
		if i == 6 then
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Parent = Color3.fromRGB(120, 230, 255), 4, 0.6, shaft
		end
	end
	tip(add, 0.08, 0.3, 0.34 + n * 0.25, 0, "1E5FC8", nil, 0.08)
end

-- Vriska's Fluorite Octet (Dicekind, Flourite.png): eight-sided dice of blue fluorite, light and dark facets. She throws
-- them, so one sits in each palm. Each face carries its number, 1 to 8, opposite faces summing to nine.
M.fluorite_octet = { scale = 0.8, tilt = 0, dual = true }
function M.fluorite_octet.build(add)
	local c, s, h = V(0, 0.1, -0.35), 0.62, 0.42
	pyramid(add, c, s, h, false, "2F7BE0", "8EC8F5", "Glass")
	pyramid(add, c, s, h, true, "8EC8F5", "2F7BE0", "Glass")
	local n = { { 1, 2, 3, 4 }, { 6, 5, 8, 7 } } -- upper then lower faces, toward +X, +Z, -X, -Z
	for half, y in { 1, -1 } do
		for q, dir in { V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0), V(0, 0, -1) } do
			local normal = (dir * h + V(0, y * s / 2, 0)).Unit
			local at = c + dir * s / 3 + V(0, y * h / 3, 0) + normal * 0.012
			local p = add("Block", V(0.2, 0.2, 0.01), CFrame.lookAt(at, at + normal), "FFFFFF")
			p.Transparency = 1
			letter(p, Enum.NormalId.Front, tostring(n[half][q]), "0E2F6B")
		end
	end
end

-- Karkat's Sickle (Sicklekind, Sickle.png): a plain handle, a ring at the neck, and a crescent blade that rises from
-- the neck, arcs over and hooks back down to its point.
M.sickle = { scale = 0.72, tilt = 1.05 }
function M.sickle.build(add)
	add = turned(add, -math.pi / 2) -- the crescent swings out to the side, so it faces the camera behind the wielder
	seg(add, 0.3, -0.75, -0.6, "8A8A8A", "Metal")
	seg(add, 0.26, -0.6, 1.15, "3A3A3A")
	seg(add, 0.36, 1.15, 1.32, "8A8A8A", "Metal")
	local pts = { V(0, 0, -1.3), V(0, 0.55, -1.42), V(0, 1.0, -1.7), V(0, 1.25, -2.15), V(0, 1.2, -2.6), V(0, 0.9, -2.95),
		V(0, 0.45, -3.1), V(0, -0.05, -3.02), V(0, -0.5, -2.8) }
	for i = 1, #pts - 1 do flat(add, pts[i], pts[i + 1] + (pts[i + 1] - pts[i]).Unit * 0.04, 0.3 - 0.025 * i, 0.07, "C8CCD2", "Metal") end
	local hub = V(0, 0.45, -2.3) -- the crescent's inside, for the bright edge along it
	for i = 1, #pts - 1 do
		local a, b, w = pts[i], pts[i + 1], 0.3 - 0.025 * i
		flat(add, a + (hub - a).Unit * (w / 2 - 0.03), b + (hub - b).Unit * (w / 2 - 0.03), 0.05, 0.08, "F2F4F6", "Metal")
	end
	for _, z in { -0.2, 0.25, 0.7 } do seg(add, 0.29, z, z + 0.1, "1E1E1E") end -- the grip's bindings
	for _, x in { -0.19, 0.19 } do add("Cylinder", V(0.04, 0.12, 0.12), CF(x, 0, -1.24), "8A8A8A", "Metal") end -- the neck's rivet
end

-- Kanaya's lipstick in its chainsaw form (Makeupkind, Lipstick.jpg and the chainsaw gif): a white lipstick case with a
-- black band and its jade tip, and out of it a long white bar ringed with black teeth.
M.lipstick_chainsaw = { scale = 0.72, tilt = 1.1 }
function M.lipstick_chainsaw.build(add)
	seg(add, 0.5, -0.55, 0.75, "F2F2F2")
	seg(add, 0.54, 0.75, 0.92, "1A1A1A")
	seg(add, 0.3, -0.72, -0.55, "2BB673")
	add("Block", V(0.5, 0.9, 0.7), CF(0, 0, -1.25), "EDEDED")
	add("Block", V(0.14, 0.62, 3.1), CF(0, 0, -3.1), "F7F7F7", "Metal")
	add("Cylinder", V(0.14, 0.62, 0.62), CF(0, 0, -4.65), "F7F7F7", "Metal")
	for _, s in { -1, 1 } do add("Block", V(0.16, 0.05, 3.1), CF(0, s * 0.3, -3.1), "2A2A2A", "Metal") end -- the chain along the bar
	add("Cylinder", V(0.15, 0.66, 0.66), CF(0, 0, -4.65), "2A2A2A", "Metal") -- and round its nose
	add("Cylinder", V(0.16, 0.56, 0.56), CF(0, 0, -4.65), "F7F7F7", "Metal")
	add("Cylinder", V(0.18, 0.14, 0.14), CF(0, 0, -4.65), "8A8A8A", "Metal") -- the nose sprocket's hub
	for i = 0, 9 do
		for _, s in { -1, 1 } do add("Wedge", V(0.1, 0.12, 0.2), CF(0, s * 0.36, -1.8 - i * 0.3) * ANG(s > 0 and 0 or math.pi, 0, 0), "151515", "Metal") end
	end
end

-- Terezi's Dragon Cane (Canekind, Dragoncane.png), drawn: the red cane's dragon head for a handle, a black ferrule,
-- and the steel blade hidden inside it.
M.dragon_cane = { scale = 0.68, tilt = 1.1 }
function M.dragon_cane.build(add)
	local red = "E0302A"
	seg(add, 0.22, -0.4, 1.45, red)
	seg(add, 0.26, 1.45, 1.6, "141414")
	local h = 1.6 -- the head is drawn about four times the cane's width
	local hc = CF(0, 0, 0.35) * ANG(math.pi / 2, 0, 0) -- the neck runs on out of the top of the fist, so the head caps the cane
	local function on(x, y, z) return hc * CF(V(x, y, z - 0.35) * h) end
	local function at(x, y, z) return on(x, y, z).Position end
	rod(add, V(0, 0, 0.35), at(0, 0.55, 0.55), 0.24, red) -- the neck rising from the end of the cane
	add("Block", V(0.3, 0.36, 0.62) * h, on(0, 0.72, 0.38), red) -- the head, looking out over the knuckles
	add("Wedge", V(0.26, 0.22, 0.4) * h, on(0, 0.75, -0.1), red) -- the snout
	add("Wedge", V(0.22, 0.1, 0.32) * h, on(0, 0.5, -0.02) * ANG(0, 0, math.pi), red) -- the open lower jaw
	for _, x in { -0.1, 0.1 } do
		rod(add, at(x, 0.88, 0.5), at(x * 1.6, 1.2, 0.85), 0.09, red) -- horns swept back
		add("Block", V(0.04, 0.07, 0.07), on(x * 1.55, 0.8, 0.2), "141414") -- eyes
	end
	for i = 0, 2 do add("Wedge", V(0.08, 0.2, 0.18) * h, on(0, 0.45 - i * 0.12, 0.7 + i * 0.1) * ANG(0, math.pi, 0), red) end -- the frill
	add("Block", V(0.07, 0.3, 2.3), CF(0, 0, -2.75), "C8D0D4", "Metal")
	tip(add, 0.3, 0.55, 3.9, 0, "C8D0D4", "Metal", 0.07)
end

-- The 2x3dents (2x3dentKind): Feferi's Ψdon's Entente (Tridentfixed.png), a golden double culling fork whose outer
-- prongs sweep outward, and Meenah's (MeenahTrident.png), thinner and brighter, with straight prongs. Held mid-shaft.
local function twoThreeDent(add, gold, d, curved)
	local L = 3.0 -- half the shaft: the whole fork still stands taller than Feferi
	seg(add, d, -L, L, gold, "Metal")
	for _, e in { -1, 1 } do
		local z = e * L
		add("Block", V(d, 1.1 + d, d), CF(0, 0, -z), gold, "Metal") -- the crossbar
		add("Block", V(d * 0.9, d * 0.9, 1.0), CF(0, 0, -z - e * 0.5), gold, "Metal")
		for _, x in { -0.55, 0.55 } do
			local base = V(0, x, -z)
			local mid = base + V(0, curved and x * 0.25 or 0, -e * 0.55)
			rod(add, base, mid, d * 0.85, gold, "Metal")
			rod(add, mid, mid + V(0, curved and x * 0.15 or 0, -e * 0.5), d * 0.8, gold, "Metal")
			add("Wedge", V(d * 0.7, 0.14, 0.2), CF(mid + V(0, curved and x * 0.15 or 0, -e * 0.55)) * ANG(e > 0 and 0 or math.pi, 0, 0), gold, "Metal")
		end
		local at = CF(0, 0, -e * (L + 1.0)) * (e > 0 and CFrame.identity or ANG(0, math.pi, 0)) -- the middle prong's point, aimed outward
		add("Wedge", V(d * 0.8, d * 0.6, 0.3), at * CF(0, d * 0.3, -0.15), gold, "Metal")
		add("Wedge", V(d * 0.8, d * 0.6, 0.3), at * CF(0, -d * 0.3, -0.15) * ANG(0, 0, math.pi), gold, "Metal")
	end
end
M.psidons_entente = { scale = 0.62, tilt = 1.3 }
function M.psidons_entente.build(add) twoThreeDent(add, "E8A317", 0.16, true) end
M.meenah_trident = { scale = 0.62, tilt = 1.3 }
function M.meenah_trident.build(add) twoThreeDent(add, "F2D90B", 0.12, false) end

-- Nepeta's Claw Gloves (Clawkind, Clawgloves.png): a grey guard over the knuckles and three long pale blades that curve
-- forward past the fingers. One on each hand.
M.claw_gloves = { scale = 0.85, tilt = 0.25, dual = true }
function M.claw_gloves.build(add)
	add("Block", V(0.36, 0.5, 0.4), CF(0, 0, -0.15), "5C5C5C", "Metal")
	add("Block", V(0.4, 0.54, 0.16), CF(0, 0, 0.2), "3A3A3A", "Leather") -- the strap round the wrist
	for _, y in { -0.16, 0, 0.16 } do add("Ball", V(0.08, 0.08, 0.08), CF(0.18, y, -0.3), "8A8A8A", "Metal") end -- each blade's rivet
	for _, y in { -0.16, 0, 0.16 } do
		local a, b, c = V(0, y, -0.3), V(0, y + 0.06, -0.95), V(0, y + 0.22, -1.45)
		flat(add, a, b, 0.09, 0.05, "D8D8DC", "Metal")
		flat(add, b, c, 0.07, 0.05, "D8D8DC", "Metal")
		add("Wedge", V(0.05, 0.07, 0.18), CF(c + V(0, 0.05, -0.08)) * ANG(-0.35, 0, 0), "D8D8DC", "Metal")
	end
end

-- Gamzee's Deuce Clubs (Clubkind, Club.png): juggling clubs, a black knob and a long white handle, a red neck widening to
-- a white bulb and a coloured cap; the second club is yellow and red. One in each hand.
M.deuce_clubs = { scale = 0.78, tilt = 1.0, dual = true }
function M.deuce_clubs.build(add, left)
	local c1, c2 = left and "F5D000" or "E0242A", left and "E0242A" or "141414"
	add("Ball", V(0.24, 0.24, 0.24), CF(0, 0, 0.42), "141414")
	seg(add, 0.13, -0.35, 1.0, "F5F5F5")
	seg(add, 0.22, 1.0, 1.08, "141414")
	for i = 0, 3 do seg(add, 0.24 + i * 0.08, 1.08 + i * 0.2, 1.28 + i * 0.2, i == 3 and c2 or c1) end
	seg(add, 0.52, 1.88, 1.96, "141414")
	seg(add, 0.66, 1.96, 2.6, "F5F5F5")
	add("Ball", V(0.7, 0.7, 0.7), CF(0, 0, -2.28), "F5F5F5")
	seg(add, 0.5, 2.6, 2.78, c1)
	seg(add, 0.3, 2.78, 2.86, "141414")
end

-- Tavros's Jousting Lance (Lancekind, Lance.png): a grey grip with a flared butt, and a long grey cone striped with
-- red, narrowing to its point.
M.jousting_lance = { scale = 0.6, tilt = 1.3 }
function M.jousting_lance.build(add)
	seg(add, 0.5, -0.75, -0.62, "5E5E5E", "Metal")
	seg(add, 0.24, -0.62, 0.55, "6A6A6A", "Metal")
	local n = 11
	for i = 0, n - 1 do
		local d = 0.95 - 0.78 * i / n
		seg(add, d, 0.55 + i * 0.55, 0.95 + i * 0.55, "8C8C8C", "Metal")
		seg(add, d * 0.97, 0.95 + i * 0.55, 1.1 + i * 0.55, "D8262A")
	end
	tip(add, 0.16, 0.5, 0.55 + n * 0.55, 0, "8C8C8C", "Metal", 0.16)
end

-- Jane's Skaia War Fork (Spoonkind/forkkind, Janeskaiafork.png): a white fork about as tall as she is, four tines, and a
-- little Skaia, blue with white clouds, on the end opposite the teeth.
M.skaia_war_fork = { scale = 0.6, tilt = 1.25 }
function M.skaia_war_fork.build(add)
	local orb = add("Ball", V(0.7, 0.7, 0.7), CF(0, 0, 2.05), "3E8EF0", "Neon")
	orb.Transparency = 0.1
	for _, o in { V(0.2, 0.18, 1.95), V(-0.15, 0.22, 2.15), V(0.05, -0.25, 2.1) } do add("Ball", V(0.22, 0.22, 0.22), CF(o), "F4F8FF") end
	seg(add, 0.17, -1.7, 4.0, "F4F4F4", "Metal")
	seg(add, 0.3, -1.72, -1.6, "D8DCE4", "Metal") -- the cup the little Skaia sits in
	seg(add, 0.24, -1.6, -1.45, "F4F4F4", "Metal")
	seg(add, 0.22, 3.85, 4.0, "D8DCE4", "Metal") -- the neck below the tines
	add("Block", V(0.1, 0.55, 0.45), CF(0, 0, -4.15), "F4F4F4", "Metal")
	for i = 0, 3 do
		local y = -0.24 + i * 0.16
		add("Block", V(0.08, 0.08, 1.0), CF(0, y, -4.85), "F4F4F4", "Metal")
		tip(add, 0.08, 0.15, 5.35, y, "F4F4F4", "Metal", 0.08)
	end
end

-- Bro's Unbreakable Katana (Bladekind, Unbreakable_Katana.png): a black wrapped grip with white diamonds, a round black
-- guard, and a long steel blade with a slight curve. Dirk carries a katana too: the Ninja Sword's plain black grip.
local function katana(add, diamonds)
	add("Block", V(0.2, 0.3, 1.45), CF(0, 0, 0.2), "161616")
	if diamonds then
		for i = 0, 3 do for _, x in { -0.105, 0.105 } do add("Block", V(0.02, 0.1, 0.1), CF(x, 0, 0.75 - i * 0.33) * ANG(math.pi / 4, 0, 0), "F2F2F2") end end
	end
	add("Block", V(0.22, 0.32, 0.1), CF(0, 0, 0.96), "2E2E30", "Metal") -- the pommel cap
	add("Cylinder", V(0.08, 0.72, 0.72), CF(0, 0, -0.56) * ANG(0, math.pi / 2, 0), "141414", "Metal")
	add("Cylinder", V(0.1, 0.76, 0.76), CF(0, 0, -0.56) * ANG(0, math.pi / 2, 0), "2E2E30", "Metal") -- the guard's rim
	add("Cylinder", V(0.11, 0.6, 0.6), CF(0, 0, -0.56) * ANG(0, math.pi / 2, 0), "141414", "Metal")
	add("Block", V(0.1, 0.32, 0.16), CF(0, 0, -0.68), "B8A060", "Metal")
	local a = V(0, 0, -0.76)
	for i = 1, 4 do
		local b = V(0, 0.035 * i * i, -0.76 - i * 1.0)
		flat(add, a, b, 0.3, 0.06, "CDD1D6", "Metal")
		flat(add, a + V(0, 0.13, 0), b + V(0, 0.13, 0), 0.05, 0.07, "F2F4F6", "Metal") -- the bright edge
		flat(add, a - V(0, 0.12, 0), b - V(0, 0.12, 0), 0.06, 0.075, "8E939B", "Metal") -- the spine
		a = b
	end
	add("Wedge", V(0.06, 0.3, 0.45), CF(a + V(0, 0.08, -0.22)) * ANG(0, 0, 0), "CDD1D6", "Metal")
end
M.unbreakable_katana = { scale = 0.65, tilt = 1.15 }
function M.unbreakable_katana.build(add) katana(add, true) end
M.ninja_sword = { scale = 0.62, tilt = 1.15 }
function M.ninja_sword.build(add) katana(add, false) end

-- Aradia's whip (Whipkind, which the comic gives her, likened to Indiana Jones's): a leather bullwhip, its braided
-- handle ending in a knob, the thong coiled in three loops below the fist, and the fall and frayed cracker hanging free.
M.aradia_whip = { scale = 0.85, tilt = 0.9 }
function M.aradia_whip.build(add)
	local hide, dark, pale = "6B4423", "3A2410", "D9C9A8"
	add("Ball", V(0.3, 0.3, 0.3), CF(0, 0, 0.58), dark, "Leather")
	seg(add, 0.22, -0.5, 0.48, hide, "Leather")
	for i = 0, 5 do add("Cylinder", V(0.04, 0.245, 0.245), CF(0, 0, 0.38 - i * 0.16) * ANG(0, math.pi / 2, 0) * ANG(0, 0, 0.35), dark, "Leather") end
	seg(add, 0.27, 0.5, 0.6, dark, "Leather")
	local last = V(0, 0, -0.6)
	for k = 0, 2 do
		local c, r = V(0, 0.07 * k, -1.2 - 0.07 * k), 0.6 - 0.05 * k
		for i = 0, k == 2 and 6 or 11 do
			local p = c + V(r * math.sin(i * math.pi / 6), 0, r * math.cos(i * math.pi / 6))
			if (p - last).Magnitude > 0.01 then rod(add, last, p, 0.12 - 0.015 * k, k % 2 == 0 and hide or "5A3A1A", "Leather") end
			last = p
		end
	end
	for _, d in { V(0.12, 0, -0.3), V(0.08, 0, -0.3), V(-0.04, 0, -0.25) } do
		rod(add, last, last + d, 0.06, hide, "Leather")
		last += d
	end
	for _, d in { V(0.05, 0.03, -0.22), V(-0.03, -0.04, -0.2), V(0, 0.05, -0.18) } do rod(add, last, last + d, 0.03, pale, "Fabric") end
end

-- Mituna's psionics (his specibus is his mind, as Sollux's is): no weapon, but a crackling ball of the Captors' red and
-- blue psionic light, one colour in each palm.
M.psionics = { scale = 0.8, tilt = 0, dual = true }
function M.psionics.build(add, left)
	local col = left and "3A7BFF" or "FF3030"
	local c = V(0, 0.55, -0.35)
	local core = add("Ball", V(0.32, 0.32, 0.32), CF(c), "FFFFFF", "Neon")
	add("Ball", V(0.64, 0.64, 0.64), CF(c), col, "ForceField")
	for k, a in { ANG(0, 0, 0), ANG(math.pi / 2, 0, 0), ANG(0, 0, math.pi / 2) } do
		for i = 0, 7 do
			local t = i * math.pi / 4 + k
			add("Block", V(0.05, 0.05, 0.2), CF(c) * a * CF(0.45 * math.cos(t), 0, 0.45 * math.sin(t)) * ANG(0, -t, 0), col, "Neon")
		end
	end
	for i = 0, 3 do -- sparks jumping off it
		local d = V(math.cos(i * 1.7), math.sin(i * 2.3), math.sin(i * 1.1)).Unit
		rod(add, c + d * 0.36, c + d * 0.62 + V(0, 0.06, 0), 0.03, col, "Neon")
	end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = B.hex(col), 6, 1.2, core
end

-- Sollux's 2x3dent (2x3dentKind, as Characters gives him): a plain mustard double fork with straight prongs, not Feferi's
-- Ψdon's Entente, with his psionics' red and blue burning between the prongs at its two ends.
M.sollux_2x3dent = { scale = 0.62, tilt = 1.3 }
function M.sollux_2x3dent.build(add)
	twoThreeDent(add, "B5A21A", 0.13, false)
	for _, s in { { 1, "FF3030" }, { -1, "3A7BFF" } } do
		local orb = add("Ball", V(0.46, 0.46, 0.46), CF(0, 0, -s[1] * 3.55), s[2], "ForceField")
		add("Ball", V(0.2, 0.2, 0.2), CF(0, 0, -s[1] * 3.55), "FFFFFF", "Neon")
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Parent = B.hex(s[2]), 5, 1, orb
	end
end

-- Latula's skateboard (Skateboard, as Characters gives her specibus): a deck in her red with both tails kicked up, black
-- grip tape, steel trucks bolted through, and white wheels; carried by its tail.
M.skateboard = { scale = 0.8, tilt = 1.0 }
function M.skateboard.build(add)
	add = turned(add, math.pi / 2) -- the deck faces back, so the camera behind sees its wheels
	local deck, steel = "E0343F", "B8BCC4"
	add("Block", V(0.1, 1.0, 2.2), CF(0, 0, -1.1), deck, "Wood")
	add("Block", V(0.02, 0.94, 2.2), CF(0.06, 0, -1.1), "1A1A1A", "Sand")
	for _, t in { { 0, 0.4, 1 }, { -2.2, -0.4, -1 } } do
		local cf = CF(0, 0, t[1]) * ANG(0, t[2], 0) * CF(0, 0, t[3] * 0.25)
		add("Block", V(0.1, 1.0, 0.5), cf, deck, "Wood")
		add("Cylinder", V(0.1, 1.0, 1.0), cf * CF(0, 0, t[3] * 0.25), deck, "Wood") -- the rounded nose or tail
		add("Block", V(0.02, 0.94, 0.5), cf * CF(0.06, 0, 0), "1A1A1A", "Sand")
	end
	for _, z in { -0.45, -1.75 } do
		add("Block", V(0.06, 0.34, 0.42), CF(-0.08, 0, z), steel, "Metal") -- baseplate
		add("Block", V(0.12, 0.2, 0.2), CF(-0.17, 0, z), steel, "Metal") -- kingpin block
		add("Block", V(0.1, 0.84, 0.14), CF(-0.24, 0, z), steel, "Metal") -- hanger
		add("Cylinder", V(1.08, 0.06, 0.06), CF(-0.26, 0, z) * ANG(0, 0, math.pi / 2), steel, "Metal") -- axle
		for _, y in { -0.48, 0.48 } do add("Cylinder", V(0.16, 0.28, 0.28), CF(-0.26, y, z) * ANG(0, 0, math.pi / 2), "F2F2F2") end
		for _, y in { -0.1, 0.1 } do for _, dz in { -0.12, 0.12 } do add("Block", V(0.02, 0.04, 0.04), CF(0.075, y, z + dz), steel, "Metal") end end
	end
end

-- The Beforan wands (Wands, as Characters gives Damara's and Cronus's specibus). No named wand of theirs is drawn, so each
-- is a plain wand in its owner's blood colour: a knob, a ringed grip, a guard, a tapering shaft and a glowing star tip.
local function wand(add, shaft, accent, glow)
	add("Ball", V(0.26, 0.26, 0.26), CF(0, 0, 0.62), accent, "Metal")
	seg(add, 0.2, -0.5, 0.55, shaft, "Wood")
	for _, z in { -0.35, 0, 0.35 } do seg(add, 0.23, z - 0.04, z + 0.04, accent, "Metal") end
	seg(add, 0.3, 0.55, 0.67, accent, "Metal")
	for i = 0, 5 do seg(add, 0.16 - 0.018 * i, 0.67 + i * 0.3, 0.97 + i * 0.3, i == 2 and accent or shaft, i == 2 and "Metal" or "Wood") end
	seg(add, 0.1, 2.47, 2.53, accent, "Metal")
	local tipBall = add("Ball", V(0.2, 0.2, 0.2), CF(0, 0, -2.62), glow, "Neon")
	for k = 0, 1 do add("Block", V(0.04, 0.34, 0.34), CF(0, 0, -2.62) * ANG(k * math.pi / 4, 0, 0), glow, "Neon") end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = B.hex(glow), 5, 0.9, tipBall
end
M.damara_wand = { scale = 0.72, tilt = 1.1 }
function M.damara_wand.build(add) wand(add, "2A1414", "A10000", "FF5A5A") end
M.cronus_wand = { scale = 0.72, tilt = 1.1 }
function M.cronus_wand.build(add) wand(add, "5A4A6E", "6A006A", "C77BFF") end

-- Rufioh's lance (Lancekind, as Characters gives it, following Tavros's): a plain wooden jousting lance, not Tavros's
-- striped cone: a bronze-capped butt, a bound leather grip, a bronze vamplate over the hand, a tapering shaft ringed in
-- bronze and a steel point.
M.rufioh_lance = { scale = 0.6, tilt = 1.3 }
function M.rufioh_lance.build(add)
	local wood, bronze, leather, steel = "9A6A3A", "A15000", "4A2E18", "C8CCD2"
	add("Ball", V(0.42, 0.42, 0.42), CF(0, 0, 0.9), bronze, "Metal")
	seg(add, 0.36, -0.85, -0.5, wood, "Wood")
	seg(add, 0.3, -0.5, 0.5, leather, "Leather")
	for i = 0, 4 do add("Cylinder", V(0.05, 0.33, 0.33), CF(0, 0, 0.4 - i * 0.2) * ANG(0, math.pi / 2, 0) * ANG(0, 0, 0.4), "2A1A0A", "Leather") end
	for i = 0, 3 do seg(add, 1.25 - i * 0.25, 0.5 + i * 0.1, 0.6 + i * 0.1, bronze, "Metal") end -- the vamplate, widest over the hand
	for i = 0, 8 do
		local d = 0.4 - 0.028 * i
		seg(add, d, 0.9 + i * 0.6, 1.5 + i * 0.6, wood, "Wood")
		if i % 3 == 2 then seg(add, d + 0.05, 1.42 + i * 0.6, 1.5 + i * 0.6, bronze, "Metal") end
	end
	seg(add, 0.2, 6.3, 6.45, steel, "Metal")
	tip(add, 0.2, 0.7, 6.45, 0, steel, "Metal", 0.2)
end

-- Kankri's sickle (Sicklekind, as Characters gives it, following Karkat's): not Karkat's drawn Sickle but a plain harvest
-- sickle: a turned wooden handle bound in his red, a steel ferrule, and a thin blade bent through most of a half circle
-- with a bright edge along its inside.
M.kankri_sickle = { scale = 0.72, tilt = 1.05 }
function M.kankri_sickle.build(add)
	add = turned(add, -math.pi / 2) -- the blade swings out to the side, facing the camera behind the wielder
	local wood, red, steel, edge = "7A4E2A", "FF0000", "9EA2AA", "E6E8EC"
	add("Ball", V(0.3, 0.3, 0.3), CF(0, 0, 0.82), wood, "Wood")
	seg(add, 0.26, -0.75, 0.9, wood, "Wood")
	for _, z in { -0.5, -0.1, 0.3, 0.7 } do seg(add, 0.29, z, z + 0.12, red, "Fabric") end
	seg(add, 0.3, 0.9, 1.1, steel, "Metal")
	local r = 0.85
	local c = V(0, r, -1.1)
	local function p(t) return V(0, r - r * math.cos(t), -1.1 - r * math.sin(t)) end
	local n = 10
	for i = 1, n do
		local a, b = p(0.85 * math.pi * (i - 1) / n), p(0.85 * math.pi * i / n)
		local w = 0.3 - 0.022 * i
		flat(add, a, b + (b - a).Unit * 0.03, w, 0.06, steel, "Metal")
		flat(add, a + (c - a).Unit * (w / 2 - 0.03), b + (c - b).Unit * (w / 2 - 0.03), 0.06, 0.07, edge, "Metal")
	end
end

-- Meulin's claws (Clawkind, as Characters gives it, following Nepeta's): not Nepeta's drawn gloves but an olive leather
-- wrist band and a knuckle plate with four short hooked claws, one set on each hand.
M.meulin_claws = { scale = 0.85, tilt = 0.25, dual = true }
function M.meulin_claws.build(add)
	local band, plate, claw = "416600", "5E6A52", "E8ECDC"
	add("Block", V(0.44, 0.56, 0.3), CF(0, 0, 0.3), band, "Leather")
	for _, z in { 0.18, 0.42 } do add("Block", V(0.46, 0.58, 0.03), CF(0, 0, z), "2E4A00", "Leather") end -- the band's stitched edges
	add("Block", V(0.38, 0.52, 0.42), CF(0, 0, -0.12), plate, "Metal")
	for _, y in { -0.2, -0.07, 0.07, 0.2 } do
		local a = V(0, y, -0.32)
		local b = a + V(0, 0, -0.45)
		local tipAt = b + V(0, 0.12, -0.28)
		add("Ball", V(0.1, 0.1, 0.1), CF(a), plate, "Metal")
		flat(add, a, b, 0.08, 0.05, claw, "Metal")
		flat(add, b, tipAt, 0.06, 0.05, claw, "Metal")
		add("Wedge", V(0.05, 0.06, 0.14), CF(tipAt + V(0, 0.04, -0.06)) * ANG(-0.5, 0, 0), claw, "Metal")
	end
end

-- Porrim's lipstick (Lipstickkind, as Characters gives it, following Kanaya's): not Kanaya's chainsaw, but a lipstick
-- the size of a baton: a black case with a gold base and collar, jade bands, and the jade bullet with its slanted tip.
M.porrim_lipstick = { scale = 0.72, tilt = 1.1 }
function M.porrim_lipstick.build(add)
	local case, gold, jade = "141414", "C9A227", "0FA060"
	add("Cylinder", V(0.12, 0.62, 0.62), CF(0, 0, 0.86) * ANG(0, math.pi / 2, 0), gold, "Metal")
	seg(add, 0.56, -0.8, 0.6, case)
	for _, z in { -0.55, 0.0, 0.45 } do seg(add, 0.58, z, z + 0.06, jade) end
	seg(add, 0.6, 0.6, 0.78, gold, "Metal")
	seg(add, 0.5, 0.78, 1.7, case)
	seg(add, 0.52, 1.66, 1.74, gold, "Metal")
	seg(add, 0.38, 1.74, 2.5, jade)
	add("Wedge", V(0.38, 0.38, 0.4), CF(0, 0, -2.7), jade)
end

-- Aranea's dice (Dicekind, as Characters gives it, following Vriska's): not the Fluorite Octet but plain six-sided dice
-- in her blue, white pips, opposite faces summing to seven; one in each palm.
M.aranea_dice = { scale = 0.8, tilt = 0, dual = true }
function M.aranea_dice.build(add)
	local s, c = 0.5, V(0, 0.1, -0.35)
	add("Block", V(s, s, s), CF(c), "2F8FD0")
	local PIPS = { { { 0, 0 } }, { { -1, -1 }, { 1, 1 } }, { { -1, -1 }, { 0, 0 }, { 1, 1 } },
		{ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }, { { -1, -1 }, { 1, -1 }, { 0, 0 }, { -1, 1 }, { 1, 1 } },
		{ { -1, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 1, 1 } } }
	for _, f in { { V(0, 1, 0), V(1, 0, 0), V(0, 0, 1), 1 }, { V(0, -1, 0), V(1, 0, 0), V(0, 0, 1), 6 },
		{ V(1, 0, 0), V(0, 1, 0), V(0, 0, 1), 2 }, { V(-1, 0, 0), V(0, 1, 0), V(0, 0, 1), 5 },
		{ V(0, 0, 1), V(1, 0, 0), V(0, 1, 0), 3 }, { V(0, 0, -1), V(1, 0, 0), V(0, 1, 0), 4 } } do
		for _, uv in PIPS[f[4]] do
			add("Ball", V(0.09, 0.09, 0.09), CF(c + f[1] * (s / 2 - 0.02) + (f[2] * uv[1] + f[3] * uv[2]) * 0.13), "FFFFFF")
		end
	end
end

-- Kurloz's clubs (Clubkind, as Characters gives it, following Gamzee's): not the Deuce Clubs, but stout juggling clubs in
-- his purple and white, ringed grips, and the X stitches of his sewn mouth across each bulb. One in each hand.
M.kurloz_clubs = { scale = 0.78, tilt = 1.0, dual = true }
function M.kurloz_clubs.build(add)
	local purple, white = "2B0057", "F0F0F0"
	add("Ball", V(0.26, 0.26, 0.26), CF(0, 0, 0.42), purple)
	seg(add, 0.14, -0.35, 0.9, white)
	for i = 0, 2 do seg(add, 0.2, i * 0.3, 0.06 + i * 0.3, purple) end
	for i = 0, 3 do seg(add, 0.2 + i * 0.12, 0.9 + i * 0.18, 1.08 + i * 0.18, purple) end
	seg(add, 0.8, 1.62, 2.05, white)
	add("Ball", V(0.82, 0.82, 0.82), CF(0, 0, -2.05), white)
	seg(add, 0.5, 2.38, 2.5, purple)
	for k = -1, 1 do
		for _, a in { math.pi / 4, -math.pi / 4 } do add("Block", V(0.03, 0.22, 0.04), CF(0.41, 0, -2.05 + k * 0.2) * ANG(a, 0, 0), purple) end
	end
end

------------------------------------------------------------------ weapons made at the alchemiter (shared/Cards): looks for John, Rose, Dave and Jade
-- Drawn from the comic's own panels: Pogo Hammer 2535, Telescopic Sassacrusher 2957, Fear No Anvil 3639, Thorns of Oglogoth 3712,
-- Scarlet Ribbitar 3726, SORD..... 3727, Girl's Best Friend 5060, Green Sun Streetsweeper 5067.
local UP = ANG(0, 0, math.pi / 2) -- a cylinder standing along the striking line

-- A long white haft with a green end, a grey block between two springs with black feet, and the slime ghost still smiling on the front of it.
M.pogo_hammer = { scale = 0.72, tilt = 1.1 }
function M.pogo_hammer.build(add)
	seg(add, 0.5, -0.75, -0.6, "1E9A2A")
	seg(add, 0.38, -0.6, 0.65, "2ECC3A")
	seg(add, 0.46, 0.65, 0.78, "1E9A2A")
	seg(add, 0.3, 0.78, 3.5, "EDEBF0")
	seg(add, 0.6, 3.4, 3.62, "18161F")
	add("Block", V(0.86, 1.1, 1), CF(0, 0, -4.1), "5E5E66", "Metal")
	add("Block", V(0.9, 0.12, 1.04), CF(0, 0.5, -4.1), "3A3A42", "Metal")
	add("Block", V(0.9, 0.12, 1.04), CF(0, -0.5, -4.1), "3A3A42", "Metal")
	for _, s in { -1, 1 } do
		for i = 0, 3 do add("Cylinder", V(0.09, 0.74, 0.74), CF(0, s * (0.68 + i * 0.2), -4.1) * ANG((i % 2 == 0 and 1 or -1) * 0.14, 0, 0) * UP, i % 2 == 0 and "18161F" or "8A8A92", "Metal") end
		add("Cylinder", V(0.5, 1.16, 1.16), CF(0, s * 1.68, -4.1) * UP, "18161F")
		add("Cylinder", V(0.12, 1.2, 1.2), CF(0, s * 1.52, -4.1) * UP, "3A3A42")
	end
	add("Ball", V(1, 1, 1), CF(0, 0.3, -5), "2ECC3A")
	add("Ball", V(0.8, 0.8, 0.8), CF(0, -0.25, -4.95), "2ECC3A")
	add("Ball", V(0.5, 0.5, 0.5), CF(0, -0.75, -4.85), "2ECC3A")
	add("Wedge", V(0.3, 0.4, 0.4), CF(0, -1.05, -4.8) * ANG(math.pi, 0, 0), "2ECC3A")
	for _, s in { -1, 1 } do
		add("Block", V(0.06, 0.2, 0.42), CF(s * 0.46, 0.3, -5.12), "EDEBF0")
		add("Block", V(0.07, 0.05, 0.46), CF(s * 0.47, 0.42, -5.12), "18161F")
		for _, z in { -5.02, -5.24 } do add("Block", V(0.07, 0.14, 0.05), CF(s * 0.43, 0.56, z), "18161F") end
	end
end

-- A telescope drawn out to its full length with Colonel Sassacre's book twice over at the end, either side of a magenta spine.
M.telescopic_sassacrusher = { scale = 0.7, tilt = 1.1 }
function M.telescopic_sassacrusher.build(add)
	seg(add, 0.42, -0.95, -0.5, "18161F", "Metal")
	seg(add, 0.3, -0.5, 1.0, "EDEBF0")
	seg(add, 0.44, 1.0, 1.4, "18161F", "Metal")
	seg(add, 0.37, 1.4, 2.6, "EDEBF0")
	seg(add, 0.52, 2.6, 2.95, "18161F", "Metal")
	seg(add, 0.45, 2.95, 3.8, "EDEBF0")
	seg(add, 0.6, 3.7, 3.95, "18161F", "Metal")
	for _, f in { -0.72, 1.2, 2.78 } do seg(add, f == -0.72 and 0.44 or f == 1.2 and 0.46 or 0.54, f - 0.04, f + 0.04, "8A8A92", "Metal") end
	add("Block", V(1.1, 0.56, 1.1), CF(0, 0, -4.7), "8E2A5E")
	for _, s in { -1, 1 } do
		add("Block", V(1.86, 0.14, 1.86), CF(0, s * 0.3, -4.7), "B0407A")
		add("Block", V(1.7, 1.5, 1.7), CF(0, s * 1.12, -4.7), "6E6C3C")
		add("Block", V(1.74, 0.08, 1.74), CF(0, s * 0.5, -4.7), "4A4826")
		add("Block", V(1.74, 0.08, 1.74), CF(0, s * 1.8, -4.7), "4A4826")
		for k = 0, 3 do -- the scrollwork on its cover
			local face = CF(0, s * 1.12, -4.7) * ANG(0, k * math.pi / 2, 0)
			for i, d in { { -0.42, 0.32, 0.5 }, { 0.3, 0.4, -0.7 }, { 0.36, -0.3, 0.6 }, { -0.36, -0.36, -0.5 }, { 0, 0, 1.2 } } do
				add("Cylinder", V(0.04, 0.4, 0.4), face * CF(0.86, d[2], d[1]), i % 2 == 0 and "A8A060" or "4E6A34")
				add("Cylinder", V(0.05, 0.2, 0.2), face * CF(0.86, d[2], d[1]), "6E6C3C")
				add("Block", V(0.05, 0.08, 0.4), face * CF(0.86, d[2] * 0.4, d[1] * 0.5) * ANG(d[3], 0, 0), "A8A060")
			end
		end
	end
end

-- Hephaestus's anvil wouldn't have stood a chance: a black and red grip, a clock's works of copper where haft meets head, both hands of the clock
-- standing off it in black ironwork, and a head cut from one red stone.
M.fear_no_anvil = { scale = 0.72, tilt = 1.1 }
function M.fear_no_anvil.build(add)
	add("Ball", V(0.62, 0.62, 0.62), CF(0, 0, 0.72), "18161F")
	seg(add, 0.5, -0.7, -0.35, "18161F")
	for i = 0, 7 do seg(add, 0.42 + i * 0.012, -0.35 + i * 0.26, -0.09 + i * 0.26, i % 2 == 0 and "D01820" or "18161F") end
	seg(add, 0.78, 1.73, 1.86, "18161F")
	seg(add, 0.62, 1.86, 1.98, "D01820")
	seg(add, 0.36, 1.98, 3.5, "6A6A72", "Metal")
	seg(add, 0.12, 2.0, 3.5, "9A9AA4", "Metal", 0.14)
	seg(add, 0.8, 3.45, 3.7, "3A3A42", "Metal")
	seg(add, 0.66, 3.7, 3.86, "5E5E66", "Metal")
	local hub = CF(0, 0.1, -4.5)
	add("Cylinder", V(0.8, 1.6, 1.6), hub, "B85A1E", "Metal")
	add("Cylinder", V(0.86, 1.2, 1.2), hub, "D8782A", "Metal")
	add("Cylinder", V(0.92, 0.7, 0.7), hub, "8A3E12", "Metal")
	add("Cylinder", V(0.96, 0.3, 0.3), hub, "E8B04A", "Metal")
	for i = 0, 11 do add("Block", V(0.62, 0.26, 0.24), hub * ANG(i * math.pi / 6, 0, 0) * CF(0, 0.86, 0), "8A3E12", "Metal") end
	for i = 0, 5 do add("Block", V(0.9, 0.08, 1.02), hub * ANG(i * math.pi / 6, 0, 0), "A84E18", "Metal") end
	for n, h in { { ANG(-0.15, 0, 0), 1.9 }, { ANG(-1.35, 0, 0), 1.6 } } do -- the clock's hands: +Y of each frame runs out along the hand
		local f = hub * h[1]
		add("Block", V(0.1, h[2], 0.1), f * CF(0, 0.8 + h[2] / 2, 0), "18161F", "Metal")
		add("Wedge", V(0.08, 0.5, 0.12), f * CF(0, 0.8 + h[2] + 0.2, 0), "18161F", "Metal")
		for _, s in { -1, 1 } do
			for i, d in { { 0.25, 0.3, 0.9 }, { 0.6, 0.24, 0.6 }, { 0.92, 0.16, 0.4 } } do
				add("Cylinder", V(0.07, 0.36 - i * 0.06, 0.36 - i * 0.06), f * CF(0, 0.8 + d[1], s * d[2]), "18161F", "Metal")
				add("Block", V(0.07, 0.4 - i * 0.05, 0.07), f * CF(0, 0.7 + d[1], s * d[2] * 0.5) * ANG(s * d[3], 0, 0), "18161F", "Metal")
			end
		end
	end
	add("Block", V(0.62, 0.5, 0.7), CF(0, -0.85, -4.5), "3A3A42", "Metal")
	add("Block", V(1.36, 1.3, 1.36), CF(0, -1.75, -4.5), "E01820")
	add("Block", V(1.0, 1.5, 1.4), CF(0, -1.75, -4.5), "F03A3A")
	add("Block", V(1.4, 1.5, 1.0), CF(0, -1.75, -4.5), "C01018")
	add("Block", V(1.1, 0.26, 1.1), CF(0, -2.5, -4.5), "FF6A5A")
	for _, s in { -1, 1 } do add("Block", V(0.05, 1.5, 0.05), CF(s * 0.7, -1.75, -4.02), "FFA090", "Neon") end
end

-- The Needlewands after the grimoire: a skull on the end, a guard of two black horns, and the needle gone black and bone under a violet light.
M.thorns_of_oglogoth = { scale = 0.72, tilt = 1.1, dual = true }
function M.thorns_of_oglogoth.build(add)
	add("Ball", V(0.52, 0.52, 0.52), CF(0, 0, 0.52), "EDEBF0")
	add("Block", V(0.3, 0.2, 0.28), CF(0, -0.24, 0.56), "EDEBF0")
	for _, s in { -1, 1 } do
		for _, y in { -0.11, 0.11 } do add("Ball", V(0.16, 0.16, 0.16), CF(s * 0.21, y + 0.02, 0.56), "18161F") end
	end
	seg(add, 0.22, -0.3, 0.2, "2E2838")
	seg(add, 0.32, 0.2, 0.36, "18161F")
	for _, s in { -1, 1 } do
		rod(add, V(0, 0, -0.28), V(0, s * 0.5, -0.24), 0.14, "18161F")
		rod(add, V(0, s * 0.48, -0.22), V(0, s * 0.66, -0.5), 0.11, "18161F")
		rod(add, V(0, s * 0.65, -0.48), V(0, s * 0.56, -0.74), 0.07, "18161F")
	end
	local n = 13
	for i = 0, n - 1 do
		local shaft = seg(add, 0.2 - 0.12 * i / n, 0.36 + i * 0.25, 0.61 + i * 0.25, i % 2 == 0 and "2E2838" or "B8B4C8")
		if i % 4 == 2 then seg(add, 0.24 - 0.12 * i / n, 0.44 + i * 0.25, 0.5 + i * 0.25, "9A4AF0", "Neon") end
		if i == 6 then
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Parent = Color3.fromRGB(170, 90, 255), 5, 0.9, shaft
		end
	end
	tip(add, 0.08, 0.34, 0.36 + n * 0.25, 0, "18161F", nil, 0.08)
end

-- Caledscratch with a frog in it: a wound red grip, the frog's face for a guard with its toes fanned out to both sides, and a wide red blade
-- with one edge, barred twice with white.
M.scarlet_ribbitar = { scale = 0.62, tilt = 1.15 }
function M.scarlet_ribbitar.build(add)
	local red, deep, hot = "E01820", "8A0A10", "FF5A3A"
	add("Cylinder", V(0.24, 0.42, 0.42), CF(0, 0, 0.8) * ANG(0, math.pi / 2, 0), deep)
	seg(add, 0.28, -0.7, 0.85, "A81018")
	for i = 0, 5 do add("Cylinder", V(0.06, 0.33, 0.33), CF(0, 0, 0.5 - i * 0.22) * ANG(0, math.pi / 2, 0) * ANG(0, 0, 0.4), deep) end
	add("Block", V(0.4, 1.1, 0.5), CF(0, 0, -1.1), deep)
	add("Block", V(0.46, 0.8, 0.56), CF(0, 0, -1.3), red)
	add("Wedge", V(0.42, 0.5, 0.4), CF(0, 0.26, -0.72) * ANG(math.pi, 0, 0), deep)
	for _, s in { -1, 1 } do -- the eyes, one to each side of the blade
		add("Ball", V(0.5, 0.5, 0.5), CF(0, s * 0.42, -1.6), red)
		for _, x in { -1, 1 } do
			add("Cylinder", V(0.05, 0.36, 0.36), CF(x * 0.23, s * 0.42, -1.6), "F5C518")
			add("Cylinder", V(0.07, 0.18, 0.18), CF(x * 0.23, s * 0.42, -1.6), red)
		end
		for i, d in { { 0.3, 1.15, 0.24 }, { 0.75, 1.0, 0.22 }, { 1.2, 0.8, 0.2 } } do -- toes
			local f = CF(0, s * 0.45, -1.0) * ANG(s * (math.pi / 2 - d[1] + 0.35), 0, 0)
			add("Block", V(0.14, d[3], d[2]), f * CF(0, 0, -d[2] / 2), i % 2 == 0 and hot or red)
			add("Ball", V(0.26, 0.26, 0.26), f * CF(0, 0, -d[2]), hot)
		end
	end
	local at = -1.7
	for i, d in { { 0.9, red }, { 0.24, "EDEBF0" }, { 0.12, red }, { 0.24, "EDEBF0" }, { 1.5, red }, { 0.26, "EDEBF0" }, { 0.12, red }, { 0.26, "EDEBF0" }, { 0.7, red } } do
		local lean = 0.02 * i
		add("Block", V(0.1, 0.74, d[1]), CF(0, lean, at - d[1] / 2), d[2], "Metal")
		add("Block", V(0.05, 0.12, d[1]), CF(0, lean - 0.42, at - d[1] / 2), "F5C518", "Metal")
		at -= d[1]
	end
	add("Wedge", V(0.1, 0.74, 1.2), CF(0, 0.18, at - 0.6) * ANG(0, 0, math.pi), red, "Metal")
	add("Block", V(0.16, 0.14, 2.6), CF(0, 0.44, -3), deep, "Metal")
end

-- SORD..... It isn't finished, the edges are wrong, and somebody has saved it too many times.
M.sord = { scale = 0.62, tilt = 1.15 }
function M.sord.build(add)
	local blue, edge = "1838E0", "A8A0C8"
	add("Block", V(0.3, 0.5, 0.4), CF(0, 0.08, 0.95) * ANG(0.5, 0, 0), "3AA8E8")
	add("Block", V(0.24, 0.24, 0.9), CF(0, 0.05, 0.3) * ANG(0.12, 0, 0), "F2DC90")
	add("Block", V(0.2, 0.3, 0.8), CF(0, -0.05, -0.45) * ANG(-0.14, 0, 0), "E8C870")
	for i, d in { { 0.1, 0.9, 0.7, 0.4 }, { -0.35, 0.8, 0.5, -0.5 }, { 0.5, 0.5, 0.4, 0.9 }, { 0.15, 0.4, 0.7, -0.2 } } do
		add("Block", V(0.26 + i * 0.03, d[3], d[2] * 0.6), CF(0, d[1], -0.9 - i * 0.12) * ANG(d[4], 0, 0), ({ "F03A9A", "3CE05A", "3AD8F0", "F58A1E" })[i])
	end
	local at = -1.1
	for i, d in { { 0.8, 1.15, -0.1 }, { 0.7, 0.8, -0.02 }, { 0.8, 0.62, 0.16 }, { 0.7, 0.9, 0.3 }, { 0.6, 1.1, 0.26 }, { 0.8, 0.6, 0.12 }, { 0.7, 0.42, 0.24 }, { 0.6, 0.24, 0.4 } } do
		local lean = ({ 0.1, -0.16, 0.05, 0.2, -0.1, -0.2, 0.12, 0.25 })[i]
		add("Block", V(0.07, d[2] + 0.18, d[1] + 0.1), CF(0, d[3], at - d[1] / 2) * ANG(lean, 0, 0), edge)
		add("Block", V(0.12, d[2], d[1] + 0.06), CF(0, d[3], at - d[1] / 2) * ANG(lean, 0, 0), blue)
		at -= d[1]
	end
	for i, d in { { -1.9, -0.85, 0.7, 0.9 }, { -2.0, 0.75, 0.5, -0.8 }, { -4.6, 0.98, 0.5, -0.5 } } do -- bits that came off the side of it
		add("Wedge", V(0.1, 0.4, d[3]), CF(0, d[2], d[1]) * ANG(d[4], 0, i == 1 and math.pi or 0), blue)
	end
	for i, d in { { -1.6, 0.1, 0.8, "3AD8F0" }, { -1.8, -0.2, 0.6, "3CE05A" }, { -2.1, 0.16, 0.5, "F03A9A" }, { -4.2, 0.3, 0.6, "3AD8F0" }, { -4.35, 0.34, 0.5, "3AD8F0" }, { -5.3, 0.2, 0.3, "F58A1E" }, { -6.6, 0.44, 0.24, "F5C518" } } do
		add("Block", V(0.16, 0.07, d[3]), CF(0, d[2], d[1]) * ANG(i * 0.9, 0, 0), d[4], "Neon")
	end
end

-- Jade's rifle with the Midnight Crew in it: black and grey, a skeleton of a stock, a long curved magazine and one red diamond.
M.girls_best_friend = { scale = 0.82, hold = ANG(1.0, 0, 0) }
function M.girls_best_friend.build(add)
	local dark, grey, ink = "3A3A40", "56565E", "18161F"
	seg(add, 0.13, 2.6, 4.0, ink, "Metal", 0.3)
	seg(add, 0.22, 3.75, 4.1, dark, "Metal", 0.3)
	add("Block", V(0.05, 0.06, 0.05), CF(0, 0.3, -4.14), ink).Name = "Muzzle"
	add("Block", V(0.3, 0.3, 1.3), CF(0, 0.32, -2.2), dark)
	add("Block", V(0.34, 0.12, 1.2), CF(0, 0.16, -2.2), grey)
	for i = 0, 4 do add("Block", V(0.36, 0.05, 0.12), CF(0, 0.42, -1.8 - i * 0.22), ink) end
	add("Block", V(0.28, 0.42, 2.0), CF(0, 0.26, -0.65), grey, "Metal")
	add("Block", V(0.2, 0.08, 2.4), CF(0, 0.52, -1.0), ink, "Metal")
	add("Block", V(0.06, 0.22, 0.1), CF(0, 0.66, -3.1), ink, "Metal")
	add("Block", V(0.1, 0.18, 0.16), CF(0, 0.64, 0.05), ink, "Metal")
	add("Block", V(0.08, 0.08, 0.34), CF(0.2, 0.4, -0.7), "8A8A92", "Metal")
	for i = 0, 4 do add("Block", V(0.22, 0.36, 0.5), CF(0, -0.12 - i * 0.28, -1.2 - i * i * 0.035) * ANG(-0.06 * i, 0, 0), i % 2 == 0 and dark or grey) end
	guard(add, 0.36, 0.12, ink)
	add("Block", V(0.22, 0.6, 0.28), CF(0, -0.2, 0.18) * ANG(-0.35, 0, 0), ink)
	seg(add, 0.2, -1.0, -0.3, ink, "Metal", 0.3)
	add("Block", V(0.22, 0.2, 1.1), CF(0, 0.34, 1.3), dark)
	add("Block", V(0.2, 0.14, 0.9), CF(0, -0.16, 1.4) * ANG(0.3, 0, 0), dark)
	add("Block", V(0.24, 0.86, 0.16), CF(0, 0.02, 1.86), ink)
	for _, s in { -1, 1 } do add("Block", V(0.02, 0.2, 0.2), CF(s * 0.15, 0.26, -0.25) * ANG(math.pi / 4, 0, 0), "D8262A") end
end

-- And that one with the Green Sun in it: all of it green, the magazine behind the grip, and a white sun on its side.
M.green_sun_streetsweeper = { scale = 0.82, hold = ANG(1.0, 0, 0) }
function M.green_sun_streetsweeper.build(add)
	local green, deep, pale = "1EE02E", "12A01E", "8AFF8A"
	add("Block", V(0.34, 0.6, 2.9), CF(0, 0.28, -0.4), green)
	add("Block", V(0.36, 0.14, 2.7), CF(0, 0.5, -0.5), deep)
	add("Block", V(0.36, 0.05, 2.5), CF(0, 0.2, -0.4), deep)
	add("Block", V(0.32, 0.46, 1.1), CF(0, 0.26, -2.3), green)
	seg(add, 0.2, 2.7, 3.7, deep, "Metal", 0.3)
	seg(add, 0.3, 3.5, 3.75, green, "Metal", 0.3)
	add("Block", V(0.05, 0.06, 0.05), CF(0, 0.3, -3.8), pale).Name = "Muzzle"
	rod(add, V(0, 0.55, -2.6), V(0, 0.95, -3.3), 0.1, green)
	rod(add, V(0, 0.95, -3.3), V(0, 0.34, -3.4), 0.1, green)
	rod(add, V(0, 0.55, 0.6), V(0, 0.85, 0.2), 0.1, green)
	rod(add, V(0, 0.85, 0.2), V(0, 0.56, -0.3), 0.1, green)
	add("Block", V(0.22, 0.66, 0.3), CF(0, -0.2, 0.05) * ANG(-0.3, 0, 0), deep)
	guard(add, 0.34, 0.0, deep)
	add("Block", V(0.2, 0.6, 0.26), CF(0, -0.22, -1.9) * ANG(-0.2, 0, 0), deep)
	for i = 0, 5 do add("Block", V(0.24, 0.32, 0.56), CF(0, -0.1 - i * 0.26, 0.9 - i * i * 0.05) * ANG(-0.09 * i, 0, 0), i % 2 == 0 and green or deep) end
	add("Block", V(0.36, 0.76, 0.18), CF(0, 0.2, 1.1), deep)
	for _, s in { -1, 1 } do
		add("Cylinder", V(0.04, 0.32, 0.32), CF(s * 0.18, 0.3, -0.7), "FFFFFF", "Neon")
		for i = 0, 3 do add("Block", V(0.03, 0.54, 0.05), CF(s * 0.18, 0.3, -0.7) * ANG(i * math.pi / 4, 0, 0), "FFFFFF", "Neon") end
	end
	local sun = add("Ball", V(0.12, 0.12, 0.12), CF(0, 0.3, -0.7), "FFFFFF")
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = Color3.fromRGB(80, 255, 90), 5, 0.8, sun
end


-- Builds weapon parts welded to `hand` (BasePart): the canon `model` when there is one, else the stand-in for `kind`.
-- Returns a Folder.
function B.weapon(kind, color, hand, model)
	local f = Instance.new("Folder")
	f.Name = "Weapon"
	local right, left = hand, hand.Parent:FindFirstChild("LeftHand")
	if model and M[model] then
		local grip = right:FindFirstChild("RightGripAttachment")
		local m = M[model]
		local k, hold = m.scale, m.hold or ANG(m.tilt, 0, 0)
		local base = (grip and grip.WorldCFrame or right.CFrame) * hold
		local into = right
		local function pivot(h, name) -- guns hang off one jointed part, so client/FX can swing the whole gun onto the aim (H.shot)
			local p = Instance.new("Part")
			p.Name, p.Size, p.Transparency, p.CFrame = name, Vector3.new(0.2, 0.2, 0.2), 1, base
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			local w = Instance.new("Weld")
			w.Name, w.Part0, w.Part1, w.C0 = "Aim", h, p, h.CFrame:ToObjectSpace(base)
			w.Parent, p.Parent = p, f
			return p
		end
		if m.hold then into = pivot(right, "Pivot") end
		local function add(shape, size, cf, col, mat)
			size, cf = size * k, cf - cf.Position + cf.Position * k
			local p = Instance.new(shape == "Wedge" and "WedgePart" or shape == "CornerWedge" and "CornerWedgePart" or "Part")
			if shape == "Ball" or shape == "Cylinder" then p.Shape = Enum.PartType[shape] end
			p.Size, p.Color, p.Material = size, B.hex(col), Enum.Material[mat or "SmoothPlastic"]
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, false, true, false
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.CFrame = base * cf
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = into, p, p
			p.Parent = f
			return p
		end
		m.build(add)
		if m.dual and left then -- the same weapon again in the other hand
			local lg = left:FindFirstChild("LeftGripAttachment")
			base, into = (lg and lg.WorldCFrame or left.CFrame) * hold, left
			if m.hold then into = pivot(left, "PivotL") end
			m.build(add, true)
		end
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

