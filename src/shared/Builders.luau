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
-- straight down the arm toward the front, so the idle arm carries them clear of the floor; guns keep hold = identity,
-- the barrel continuing the arm, so a raised arm aims them.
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

-- Guns are held with the barrel continuing the arm: hanging, they point at the floor; raised to fire, ahead.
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
M.hunting_rifle = { scale = 0.9, hold = CFrame.identity }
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
M.laser_gun = { scale = 0.85, hold = CFrame.identity }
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
M.moms_rifle = { scale = 0.85, hold = CFrame.identity }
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
M.ahabs_crosshairs = { scale = 0.9, hold = CFrame.identity }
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
			local p = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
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

