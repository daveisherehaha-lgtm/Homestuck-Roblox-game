--[[ Builds the lobby (a checkerboard platform adrift in the Medium, with Skaia below and Prospit and
Derse on the horizon) and session floors. Floors are built from hand-designed prop sets per Land;
randomness only picks among them and nudges placement, never generates geometry. ]]

local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Content = require(Shared.Content)
local Companions = require(Shared.Companions)
local K = require(Shared.Sets)

local World = {}
local V = Vector3.new
local folder = Instance.new("Folder")
folder.Name = "World"
folder.Parent = workspace

local function cyl(h, d, cf, color, parent, mat)
	return B.part({ Shape = Enum.PartType.Cylinder, Size = V(h, d, d), CFrame = cf * CFrame.Angles(0, 0, math.pi / 2),
		Color = color, Material = mat or "SmoothPlastic", Parent = parent })
end
local function block(size, cf, color, parent, mat)
	return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = parent })
end
local function neon(p, light)
	p.Material = Enum.Material.Neon
	p.CastShadow = false
	if light then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = p.Color, light, 1
		l.Parent = p
	end
	return p
end
local function prompt(part, action, object, dist)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = action, object
	pr.MaxActivationDistance = dist or 12
	pr.RequiresLineOfSight = false
	pr.Parent = part
	return pr
end
local function label(part, text, color, offset)
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffset, bb.MaxDistance, bb.LightInfluence = UDim2.fromOffset(math.max(150, #text * 9), 30), offset or V(0, 4, 0), 46, 0
	local t = Instance.new("TextLabel")
	t.Size, t.Position, t.BackgroundColor3, t.BorderSizePixel = UDim2.new(1, -6, 1, -6), UDim2.fromOffset(3, 3), B.hex("090910"), 0
	t.Font, t.TextSize, t.Text, t.TextColor3 = Enum.Font.Bangers, 20, text, B.hex(color or "EDEBF0")
	local line = Instance.new("UIStroke") -- the menu's panel edge
	line.Thickness, line.Color, line.ApplyStrokeMode, line.Parent = 2, B.hex("EDEBF0"), Enum.ApplyStrokeMode.Border, t
	t.Parent = bb
	bb.Parent = part
	return bb
end
-- A Sburb spirograph: rings of short glowing segments.
local function spirograph(center, radii, parent, color)
	for ri, r in radii do
		local n = math.floor(r * 3)
		for i = 1, n do
			local a = i / n * math.pi * 2
			local cf = CFrame.new(center + V(math.cos(a) * r, (ri - 1) * 1.2, math.sin(a) * r)) * CFrame.Angles(0, -a, 0)
			neon(B.part({ Size = V(0.4, 0.4, r * 2 * math.pi / n + 0.1), CFrame = cf, Color = color or "9FD8FF",
				CanCollide = false, Parent = parent }))
		end
	end
end
World.spirograph = spirograph
World.prompt, World.label = prompt, label

function World.setupLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 2.4
	Lighting.ExposureCompensation = 0.35
	Lighting.Ambient = Color3.fromRGB(104, 98, 138)
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 122, 168)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.GlobalShadows = true
	local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atm.Density, atm.Haze, atm.Color, atm.Decay = 0.25, 1, Color3.fromRGB(120, 100, 170), Color3.fromRGB(40, 30, 80)
	atm.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity, bloom.Size, bloom.Threshold = 0.55, 28, 1.1
	bloom.Parent = Lighting
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Contrast, grade.Saturation = 0.12, 0.14
	grade.Parent = Lighting
end

------------------------------------------------------------------ lobby
local function surface(part, face, ppx)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, ppx or 40, 0
	sg.Parent = part
	return sg
end
local function glowAt(pos, color, range, m) -- a pool of light on the board, from nothing you can see
	local a = block(V(0.4, 0.4, 0.4), CFrame.new(pos), color, m)
	a.Transparency, a.CanCollide, a.CanQuery, a.CanTouch, a.CastShadow = 1, false, false, false, false
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = B.hex(color), range, 1.3
	l.Parent = a
end

-- The Sburb machines past their bare blocks, light where people gather, and the title over the gate.
-- Only adds parts: every prompt and label stays on the part buildLobby gave it.
local function dressLobby(m)
	local A = CFrame.Angles
	local CRUXITE = "63C7E6"
	-- Totem Lathe: headstock with its card slot, tailstock, and a carved cruxite totem on the spindle
	local lt = V(-30, 0, -34)
	block(V(2.2, 4.2, 4.2), CFrame.new(lt + V(-4.4, 5, 0)), "8A9AAA", m, "Metal")
	block(V(1.6, 3, 3), CFrame.new(lt + V(4.6, 4.5, 0)), "8A9AAA", m, "Metal")
	neon(block(V(0.15, 1.4, 2), CFrame.new(lt + V(-5.55, 5.4, 0)), "6BDB52", m))
	for i, d in { 1.5, 1.1, 1.8, 1.3, 1.6, 1.0, 1.4 } do
		cyl(0.86, d, CFrame.new(lt + V(-3.25 + i * 0.86, 4, 0)) * A(0, 0, math.pi / 2), CRUXITE, m, "Ice")
	end
	-- Punch Designix: a row of punch keys, and a screen showing the card it is about to punch
	local dx = V(30, 0, -34)
	for i = 0, 7 do
		block(V(0.62, 0.25, 0.62), CFrame.new(dx + V(-2.45 + i * 0.7, 4.12, 1.45)), i % 3 == 1 and "EDEBF0" or "3A4656", m)
	end
	block(V(0.6, 2.6, 0.6), CFrame.new(dx + V(0, 5.2, -1.7)), "5C6B7A", m, "Metal")
	local screen = block(V(5, 2.4, 0.3), CFrame.new(dx + V(0, 6.6, -1.7)) * A(-0.12, 0, 0), "1A1E26", m)
	local sg = surface(screen, Enum.NormalId.Back, 40)
	local card = Instance.new("Frame")
	card.Size, card.Position, card.BackgroundColor3, card.BorderSizePixel = UDim2.new(1, -16, 1, -16), UDim2.fromOffset(8, 8), B.hex("EDEBF0"), 0
	card.Parent = sg
	local holes = Random.new(612) -- a fixed pattern, the same for everyone
	for r = 0, 3 do
		for c = 0, 11 do
			if holes:NextNumber() < 0.45 then
				local h = Instance.new("Frame")
				h.Size, h.Position, h.BackgroundColor3, h.BorderSizePixel = UDim2.fromOffset(10, 12), UDim2.fromOffset(14 + c * 15, 12 + r * 18), B.hex("13121C"), 0
				h.Parent = card
			end
		end
	end
	-- Cruxtruder: the stepped lid and spout the kernelsprite comes out of, the crank, and the countdown on its side
	local cx = V(42, 0, -8)
	cyl(1.2, 7.4, CFrame.new(cx + V(0, 7.6, 0)), "B8C4D6", m, "Metal")
	cyl(1.2, 3.6, CFrame.new(cx + V(0, 8.8, 0)), "8090A8", m, "Metal")
	cyl(0.5, 4.2, CFrame.new(cx + V(5.9, 3, 0)) * A(0, 0, math.pi / 2), "4A5A78", m, "Metal")
	cyl(1.2, 0.5, CFrame.new(cx + V(6.6, 4.5, 0)) * A(0, 0, math.pi / 2), "2A2A2A", m)
	local timer = block(V(0.3, 1.6, 3.2), CFrame.new(cx + V(-4.85, 3.6, 0)), "0C0C10", m)
	local tg = surface(timer, Enum.NormalId.Left, 50)
	local digits = Instance.new("TextLabel")
	digits.Size, digits.BackgroundTransparency, digits.Font, digits.TextScaled = UDim2.fromScale(1, 1), 1, Enum.Font.Code, true
	digits.Text, digits.TextColor3 = "4:13", B.hex("FF3B3B")
	digits.Parent = tg
	-- Quest Bed: a headboard with a gold seal, and broken columns around the slab
	local qb = V(40, 0, 36)
	block(V(6.6, 3.4, 0.9), CFrame.new(qb + V(0, 2.7, -5.5)), "8A8070", m, "Slate")
	neon(cyl(0.12, 2.4, CFrame.new(qb + V(0, 3.2, -5.02)) * A(math.pi / 2, 0, 0), "FFC94D", m))
	for i, h in { 6, 4.2, 6, 3.4 } do
		local a = (i - 0.5) / 4 * math.pi * 2
		K.column(CFrame.new(qb + V(math.cos(a) * 7.4, 1, math.sin(a) * 7.4)), h, 1.2, B.hex("D8D0B8"), m, true)
	end
	-- Dave's turntables: two decks and a mixer on a table, crates of records, speakers stacked either side
	local sd = V(-40, 0, 36)
	local desk = CFrame.lookAt(sd, sd + V(1, 0, -0.6)) -- turned toward the middle of the lobby
	block(V(10, 0.5, 3.6), desk * CFrame.new(0, 3.2, 0), "1A1A1E", m, "Wood")
	for _, sx in { -3, 3 } do block(V(0.5, 3, 3.2), desk * CFrame.new(sx * 1.55, 1.5, 0), "1A1A1E", m, "Wood") end
	for _, sx in { -2.8, 2.8 } do
		block(V(3.2, 0.5, 3), desk * CFrame.new(sx, 3.7, 0), "2A2A30", m, "Metal")
		cyl(0.12, 2.6, desk * CFrame.new(sx, 4.02, 0), "0C0C10", m) -- the record
		neon(cyl(0.13, 0.7, desk * CFrame.new(sx, 4.03, 0), sx < 0 and "FF3B3B" or "EDEBF0", m))
		block(V(0.12, 0.12, 1.8), desk * CFrame.new(sx + 1.1, 4.1, 0.2) * CFrame.Angles(0, 0.4, 0), "B8BFCC", m, "Metal") -- tone arm
	end
	block(V(1.6, 0.6, 2.4), desk * CFrame.new(0, 3.75, 0), "3A3A42", m, "Metal")
	neon(block(V(9.6, 0.2, 0.2), desk * CFrame.new(0, 3.3, -1.85), "FF3B3B", m), 16) -- a lit front edge, so the decks read from across the lobby
	for k = -1, 1 do neon(block(V(0.2, 0.1, 0.9), desk * CFrame.new(k * 0.45, 4.08, 0.2), "A6FF45", m)) end
	for _, sx in { -7, 7 } do -- speaker stacks
		for h = 0, 1 do
			local box = block(V(2.6, 2.8, 2.4), desk * CFrame.new(sx, 1.4 + h * 2.8, 0.3), "121216", m)
			cyl(0.1, 1.8, box.CFrame * CFrame.new(0, -0.2, -1.21) * CFrame.Angles(math.pi / 2, 0, 0), "3A3A42", m)
		end
	end
	for k = 0, 2 do -- crates of records
		local crate = block(V(2, 1.6, 2), desk * CFrame.new(-3 + k * 2.2, 0.8, 3.4), "6B4A34", m, "WoodPlanks")
		for r = 0, 4 do block(V(1.7, 1.5, 0.08), crate.CFrame * CFrame.new(0, 0.35, -0.7 + r * 0.35), r % 2 == 0 and "121216" or "B83A3A", m) end
	end
	label(block(V(0.2, 0.2, 0.2), desk * CFrame.new(0, 7.4, 0), "1A1A1E", m), "DAVE'S TURNTABLES", "FF3B3B", V(0, 2, 0))
	-- grist the machines have to work with, piled around them: one gem for every grist type
	for i, gr in Content.grist do
		local a, ring = i * 2.4, i <= 8 and (i % 2 == 0 and 17 or 16) or (i % 2 == 0 and 11 or 10)
		local spot = (i <= 8 and V(-46, 0, -6) or V(42, 0, -8)) + V(math.cos(a) * ring, 0, math.sin(a) * ring)
		for k = 1, 3 do
			local s = 0.7 + ((i * 7 + k * 3) % 5) * 0.18
			local gem = block(V(s, s * 1.3, s), CFrame.new(spot + V(k * 0.9 - 1.8, s * 0.55, (k % 2) * 0.8)) * CFrame.Angles(0.6, i + k, 0.6), gr[2], m, "Glass")
			gem.Transparency, gem.CanCollide = 0.15, false
		end
	end
	-- Pesterchum lounge: a rug and two warm floor lamps
	local lz = V(0, 0, 50)
	local rug = block(V(24, 0.1, 20), CFrame.new(lz + V(0, 0.05, 1)), "B8642E", m, "Fabric")
	rug.CanCollide = false
	for _, sx in { -11, 11 } do
		cyl(6, 0.3, CFrame.new(lz + V(sx, 3, -6)), "2A2A2A", m, "Metal")
		neon(cyl(1.4, 2.2, CFrame.new(lz + V(sx, 6.6, -6)), "FFE0B0", m), 20)
	end
	-- light where people gather (the board's own lights are the neon edges)
	for _, g in { { V(-46, 12, -6), "D8F2DC", 26 }, { V(42, 14, -8), "9FD8FF", 26 }, { V(-30, 9, -30), "CFE8FF", 18 }, { V(30, 9, -30), "3FA9F5", 18 },
		{ V(40, 9, 36), "FFC94D", 24 }, { V(-40, 9, 36), "FF5A5A", 24 }, { V(0, 9, 50), "F2A33A", 24 }, { Content.PLAZA + V(0, 12, 0), "9FD8FF", 30 } } do
		glowAt(g[1], g[2], g[3], m)
	end
	-- the title, as a comic panel hung over the gate
	local sign = block(V(34, 9, 0.4), CFrame.new(0, 27, -56), "090910", m)
	sign.CanCollide, sign.CastShadow = false, false
	local tg2 = surface(sign, Enum.NormalId.Back, 24)
	local panel = Instance.new("Frame")
	panel.Size, panel.Position, panel.BackgroundColor3, panel.BorderSizePixel = UDim2.new(1, -24, 1, -24), UDim2.fromOffset(12, 12), B.hex("090910"), 0
	local edge = Instance.new("UIStroke")
	edge.Thickness, edge.Color, edge.Parent = 8, B.hex("EDEBF0"), panel
	panel.Parent = tg2
	local name = Instance.new("TextLabel")
	name.Size, name.Position, name.BackgroundTransparency = UDim2.new(1, -40, 0.68, 0), UDim2.fromOffset(20, 6), 1
	name.Font, name.TextScaled, name.Text, name.TextColor3 = Enum.Font.Bangers, true, Content.TITLE, B.hex("A6FF45")
	name.Parent = panel
	local tag = Instance.new("TextLabel")
	tag.Size, tag.Position, tag.BackgroundTransparency = UDim2.new(1, -40, 0.2, 0), UDim2.new(0, 20, 0.72, 0), 1
	tag.Font, tag.TextScaled, tag.Text, tag.TextColor3 = Enum.Font.Bangers, true, Content.TAGLINE, B.hex("EDEBF0")
	tag.Parent = panel
end

function World.buildLobby()
	local m = Instance.new("Model")
	m.Name = "Lobby"
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- keep the distant Medium visible with streaming on
	m.Parent = folder
	local out = { prompts = {}, lore = {} }

	local N, T = 13, 10
	local half = N * T / 2
	for i = 0, N - 1 do
		for j = 0, N - 1 do
			local p = block(V(T, 2, T), CFrame.new(-half + T / 2 + i * T, -1, -half + T / 2 + j * T),
				(i + j) % 2 == 0 and "DAD6E2" or "13121C", m, "Marble")
			if i == 0 and j == N - 1 then p.CanCollide = false end -- the secret: one tile isn't really there
		end
	end
	for _, e in { { V(N * T + 4, 2.6, 2), V(0, -1, half + 1) }, { V(N * T + 4, 2.6, 2), V(0, -1, -half - 1) },
		{ V(2, 2.6, N * T), V(half + 1, -1, 0) }, { V(2, 2.6, N * T), V(-half - 1, -1, 0) } } do
		block(e[1], CFrame.new(e[2]), "29253D", m, "Slate")
		neon(block(e[1] * V(1, 0.1, 1) - V(0, 0, 0), CFrame.new(e[2] + V(0, 1.36, 0)), "A6FF45", m))
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Size, spawn.Anchored, spawn.Neutral, spawn.Duration = V(6, 1, 6), true, true, 0
	spawn.CFrame, spawn.Transparency, spawn.CanCollide = CFrame.new(Content.LOBBY_SPAWN - V(0, 3.5, 0)), 1, false
	spawn.Parent = m

	-- Alchemiter: the character shop, built like the comic's: a stepped plinth, a round pad with a hexagram etched in it,
	-- a cluster of pipes at the back corner whose arm reaches over the pad to a scanner head, and a cruxite totem under it
	local ax = V(-46, 0, -6) -- clear of the plaza's first pad
	local STEEL, PALE, INK = "B8BFCC", "DCE0E8", "2A2E38"
	block(V(23, 1, 23), CFrame.new(ax + V(0, 0.5, 0)), STEEL, m, "Metal")
	block(V(21, 0.8, 21), CFrame.new(ax + V(0, 1.4, 0)), PALE, m, "Metal")
	for _, s in { V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) } do -- the plinth's panel seams
		block(V(math.abs(s.Z) * 20 + 0.2, 0.06, math.abs(s.X) * 20 + 0.2), CFrame.new(ax + s * 10.55 + V(0, 1.82, 0)), INK, m)
	end
	local pad = cyl(1.4, 17, CFrame.new(ax + V(0, 2.5, 0)), PALE, m, "Metal")
	neon(cyl(0.16, 17.4, CFrame.new(ax + V(0, 3.1, 0)), "6BDB52", m))
	for t = 0, 1 do -- the hexagram: two triangles of etched line
		for k = 0, 2 do
			local a1, a2 = math.rad(90 + t * 180 + k * 120), math.rad(90 + t * 180 + (k + 1) * 120)
			local p1, p2 = ax + V(math.cos(a1) * 7.4, 3.24, math.sin(a1) * 7.4), ax + V(math.cos(a2) * 7.4, 3.24, math.sin(a2) * 7.4)
			block(V(0.22, 0.05, (p2 - p1).Magnitude), CFrame.lookAt((p1 + p2) / 2, p2), INK, m).CanCollide = false
		end
	end
	cyl(0.05, 15.2, CFrame.new(ax + V(0, 3.22, 0)), INK, m).CanCollide = false
	cyl(0.06, 14.8, CFrame.new(ax + V(0, 3.23, 0)), PALE, m).CanCollide = false
	cyl(0.6, 3.2, CFrame.new(ax + V(0, 3.5, 0)), STEEL, m, "Metal") -- the totem's pedestal
	local totem = cyl(2.8, 0.9, CFrame.new(ax + V(0, 5.2, 0)), "63C7E6", m, "Ice")
	for _, h in { -0.8, -0.2, 0.5, 0.9 } do cyl(0.12, 0.96, totem.CFrame * CFrame.new(0, h, 0), "2F8FB0", m, "Ice") end -- lathe cuts
	local corner = ax + V(-8.6, 0, -8.6)
	local pipes = {}
	for i, o in { V(0, 0, 0), V(1.5, 0, 0.3), V(0.3, 0, 1.5) } do
		pipes[i] = cyl(16 - i, 1.1, CFrame.new(corner + o + V(0, 1.8 + (16 - i) / 2, 0)), i == 1 and STEEL or PALE, m, "Metal")
	end
	block(V(3.4, 1.6, 3.4), CFrame.new(corner + V(0.6, 2.6, 0.6)), STEEL, m, "Metal") -- the housing the pipes rise from
	local top, head = corner + V(0.4, 17.2, 0.4), ax + V(0, 13.6, 0)
	block(V(1.3, 1.3, (head - top).Magnitude + 1), CFrame.lookAt((top + head) / 2, head), STEEL, m, "Metal")
	cyl(1.4, 1.4, CFrame.new(top), PALE, m, "Metal")
	cyl(2, 2.6, CFrame.new(head + V(0, -0.6, 0)), STEEL, m, "Metal")
	neon(cyl(0.12, 2.2, CFrame.new(head + V(0, -1.66, 0)), "6BDB52", m), 10)
	local beam = neon(cyl(6.4, 1.6, CFrame.new(ax + V(0, 9.4, 0)), "6BDB52", m)) -- the scan, head to totem
	beam.Transparency, beam.CanCollide, beam.CastShadow = 0.82, false, false
	out.prompts.characters = prompt(pad, "Alchemize characters", "ALCHEMITER", 14)
	label(pad, "ALCHEMITER · CHARACTERS", "6BDB52", V(0, 15, 0))

	-- Cruxtruder: companions (kernelsprites are born here)
	local cx = V(42, 0, -8)
	local crux = cyl(6, 10, CFrame.new(cx + V(0, 3, 0)), "B8C4D6", m, "Metal")
	cyl(1, 11, CFrame.new(cx + V(0, 6.5, 0)), "8090A8", m, "Metal")
	cyl(1, 2.5, CFrame.new(cx + V(5.2, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2), "4A5A78", m, "Metal")
	local kernel = neon(B.ball(3, "FFFFFF", CFrame.new(cx + V(0, 11, 0)), m), 14)
	kernel.Anchored = true
	out.prompts.companions = prompt(crux, "Manage companions", "CRUXTRUDER", 14)
	label(crux, "CRUXTRUDER · COMPANIONS", "9FD8FF", V(0, 12.5, 0)) -- clear of the kernelsprite, which floats at 8

	-- Totem Lathe (goals) and Punch Designix (permanent upgrades)
	local lathe = block(V(9, 3, 4), CFrame.new(-30, 1.5, -34), "7A8A9A", m, "Metal")
	out.prompts.goals = prompt(lathe, "Check goals", "GOALS", 12)
	label(lathe, "GOALS AND REWARDS", "6BDB52", V(0, 8, 0))
	cyl(7, 1.2, CFrame.new(-30, 4, -34) * CFrame.Angles(0, 0, math.pi / 2), "D0D0D0", m, "Metal")
	local designix = block(V(7, 4, 4), CFrame.new(30, 2, -34), "7A8A9A", m, "Metal")
	out.prompts.upgrades = prompt(designix, "Upgrade yourself", "UPGRADES", 12)
	label(designix, "PERMANENT UPGRADES", "FFC94D", V(0, 6, 0))
	neon(block(V(5, 0.2, 2), CFrame.new(30, 4.15, -34), "3FA9F5", m))

	-- Quest Bed: God Tier ascension
	local qb = V(40, 0, 36)
	cyl(1, 18, CFrame.new(qb + V(0, 0.5, 0)), "8A8070", m, "Slate")
	local bed = block(V(6, 2, 10), CFrame.new(qb + V(0, 2, 0)), "A89F8C", m, "Slate")
	neon(cyl(0.2, 14, CFrame.new(qb + V(0, 1.05, 0)), "FFC94D", m))
	out.prompts.godtier = prompt(bed, "Ascend", "QUEST BED", 12)
	label(bed, "QUEST BED · GOD TIER", "FFC94D", V(0, 5, 0))

	-- The Sburb Gates (99 Nights style): four identical pads in the middle, facing the spawn. Step on one and the queue
	-- window lets the first one on (the host) pick any mode: the session, Adventure, the Dream Bubbles, rooftop
	-- training or a strife (server/Pvp runs them all). Each gate's sign, rings and light take the chosen mode's colour.
	out.pvpPads = {}
	for i = 1, 4 do
		local at = Content.plazaPad(i)
		local face = (V(0, 0, 44) - at).Unit -- every sign turns to face the spawn
		cyl(0.6, 11, CFrame.new(at + V(0, 0.3, 0)), "13121C", m, "Slate")
		local ring = { neon(cyl(0.12, 11.6, CFrame.new(at + V(0, 0.25, 0)), "9FD8FF", m), 18) }
		for _, d in { 8.4, 5.2 } do -- the gate's own spirograph rings, flat on the pad
			table.insert(ring, neon(cyl(0.08, d, CFrame.new(at + V(0, 0.62, 0)), "9FD8FF", m)))
			cyl(0.09, d - 0.5, CFrame.new(at + V(0, 0.63, 0)), "13121C", m, "Slate")
		end
		table.insert(ring, ring[1]:FindFirstChildOfClass("PointLight"))
		block(V(2.6, 0.1, 2.6), CFrame.new(at + V(0, 0.7, 0)) * CFrame.Angles(0, math.rad(45), 0), "DAD6E2", m, "Marble").CanCollide = false
		-- the sign, behind the pad and facing out over it
		local base = at - face * 6.4 + V(0, 7.2, 0)
		local cf = CFrame.lookAt(base, base + face)
		for _, sx in { -5.1, 5.1 } do block(V(0.6, 7.2, 0.6), cf * CFrame.new(sx, -3.6, 0.4), "2A2A2A", m, "Metal") end
		local board = block(V(11.2, 6.2, 0.4), cf, "090910", m)
		board.CastShadow = false
		local panel = Instance.new("Frame")
		panel.Size, panel.Position, panel.BackgroundColor3, panel.BorderSizePixel = UDim2.new(1, -24, 1, -24), UDim2.fromOffset(12, 12), B.hex("090910"), 0
		local edge = Instance.new("UIStroke")
		edge.Thickness, edge.Color, edge.Parent = 6, B.hex("EDEBF0"), panel
		panel.Parent = surface(board, Enum.NormalId.Front, 40)
		local title = Instance.new("TextLabel")
		title.Size, title.Position, title.BackgroundTransparency = UDim2.new(1, -24, 0.5, 0), UDim2.fromOffset(12, 8), 1
		title.Font, title.TextScaled, title.Text, title.TextColor3 = Enum.Font.Bangers, true, "GATE " .. i, B.hex("9FD8FF")
		title.Parent = panel
		local count = title:Clone()
		count.Size, count.Position, count.Text, count.TextColor3 = UDim2.new(1, -24, 0.3, 0), UDim2.new(0, 12, 0.58, 0), "STEP ON · PICK A MODE", B.hex("EDEBF0")
		count.Parent = panel
		table.insert(out.pvpPads, { at = at, sign = { title = title, count = count }, ring = ring })
	end
	-- the Sburb spirograph behind the gates, the post to watch a strife from (server/Pvp), and above it all the
	-- seven gates of a session, stacked into the sky as they stand over a player's house in the comic
	spirograph(Content.PLAZA + V(0, 9, 0), { 4, 6, 8 }, m)
	for g = 1, 7 do
		spirograph(Content.PLAZA + V(0, 30 + g * 16 + g * g * 1.5, 0), { 3 + g * 1.6, 4.4 + g * 1.9 }, m, g % 2 == 0 and "A6FF45" or "9FD8FF")
	end
	local watch = block(V(1.2, 5, 1.2), CFrame.new(Content.PLAZA + V(0, 2.5, 0)), "2A2A2A", m)
	neon(block(V(2.6, 1.6, 0.3), CFrame.new(Content.PLAZA + V(0, 5.6, 0.2)), "FF5A5A", m))
	out.prompts.watch = prompt(watch, "Watch", "A STRIFE IN PROGRESS", 8)
	label(watch, "SPECTATE", "FF5A5A", V(0, 4, 0))

	-- Pesterchum lounge: social space
	local lz = V(0, 0, 50)
	block(V(6, 1.6, 4), CFrame.new(lz + V(0, 0.8, 0)), "4A3A2A", m, "Wood")
	for _, s in { { V(-8, 0, 0), -math.pi / 2 }, { V(8, 0, 0), math.pi / 2 }, { V(0, 0, 7), 0 } } do -- couches face the table
		local cf = CFrame.new(lz + s[1]) * CFrame.Angles(0, s[2], 0)
		for k = -1, 1 do
			local seat = Instance.new("Seat")
			seat.Anchored, seat.Size, seat.Color = true, V(3, 1, 3), B.hex("B53A3A")
			seat.CFrame = cf * CFrame.new(k * 3.2, 1, 0)
			seat.TopSurface, seat.Material = Enum.SurfaceType.Smooth, Enum.Material.Fabric
			seat.Parent = m
		end
		block(V(10, 3, 1), cf * CFrame.new(0, 2, 1.8), "8A2A2A", m, "Fabric")
	end
	local screen = block(V(4.5, 2.8, 0.3), CFrame.new(lz + V(0, 3.2, 0)) * CFrame.Angles(math.rad(-10), 0, 0), "1A1A1A", m)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.SizingMode, sg.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60
	sg.Parent = screen
	local txt = Instance.new("TextLabel")
	txt.Size, txt.BackgroundColor3, txt.Font, txt.TextSize = UDim2.fromScale(1, 1), B.hex("F2A33A"), Enum.Font.Code, 22
	txt.TextXAlignment, txt.TextYAlignment, txt.RichText = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, true
	txt.Parent = sg
	out.pester = txt
	label(screen, "PESTERCHUM LOUNGE", "F2A33A", V(0, 4, 0))

	-- Captchalogue lore cards
	for i, pos in { V(-58, 3, -58), V(58, 3, -58), V(58, 3, 58) } do
		local c = neon(block(V(2, 2.8, 0.15), CFrame.new(pos) * CFrame.Angles(0, i, 0), "6BDB52", m), 6)
		c.CanCollide = false
		out.lore[Content.lore[i].id] = prompt(c, "Captchalogue", "CARD", 8)
	end

	-- The secret ledge beneath the false tile
	local ledgePos = V(-60, -40, 60)
	block(V(16, 2, 16), CFrame.new(ledgePos), "141020", m, "Slate")
	local cal = B.companion(Companions.list.lilcal, "lilcal")
	for _, d in cal:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	cal:PivotTo(CFrame.new(ledgePos + V(3, 3.3, 3)) * CFrame.Angles(0, math.rad(200), 0))
	cal.Parent = m
	out.prompts.secret = prompt(cal.PrimaryPart, "...", "???", 8)
	local pad = neon(cyl(0.4, 6, CFrame.new(ledgePos + V(-4, 1.2, -4)), "9FD8FF", m), 8)
	out.returnPad = pad

	dressLobby(m)
	out.model = m
	return out
end

------------------------------------------------------------------ floors
-- Props the fight happens around. Only their trunks collide; the rest is for looking at.
local props = {}
local SOLID = { CanCollide = true }
function props.wind(cf, rng, p)
	local h = rng:NextInteger(15, 26)
	if rng:NextNumber() < 0.35 then -- an oil pipe, still breathing
		K.cyl(h, 5, cf * CFrame.new(0, h / 2, 0), B.hex("4C6C9C"), "Metal", p, SOLID)
		for i = 1, 2 do K.cyl(1.4, 6, cf * CFrame.new(0, h * i / 2.6, 0), B.hex("6E90C0"), "Metal", p) end
		K.cyl(1.6, 6.4, cf * CFrame.new(0, h, 0), B.hex("6E90C0"), "Metal", p)
		neon(K.cyl(0.4, 4.4, cf * CFrame.new(0, h + 0.8, 0), B.hex("86B8FF"), nil, p), 18)
		return
	end
	K.cyl(h, 2.2, cf * CFrame.new(0, h / 2, 0), B.hex("141C36"), "Wood", p, SOLID)
	for i = 0, 2 do
		local a = i * 2.1
		K.part(V(0.9, h * 0.4, 0.9), cf * CFrame.new(math.cos(a) * 2, h * 0.86, math.sin(a) * 2) * CFrame.Angles(math.sin(a) * 0.6, 0, -math.cos(a) * 0.6), B.hex("141C36"), "Wood", p)
		local leaf = K.ball(h * (0.36 - i * 0.05), cf * CFrame.new(math.cos(a) * 3.6, h * (1 + i % 2 * 0.14), math.sin(a) * 3.6), B.hex("86B8FF"):Lerp(B.hex("2A3E74"), i * 0.35), i == 0 and "Neon" or "SmoothPlastic", p, { CastShadow = false })
		leaf.Transparency = i == 0 and 0.3 or 0.1
		if i == 0 then K.light(leaf, leaf.Color, 20, 1) end
	end
end
function props.clock(cf, rng, p)
	local d = rng:NextInteger(9, 16)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 3), 0)
	local brass, iron = B.hex("B07A3C"), B.hex("3C2420")
	K.cyl(1.2, d * 0.8, g * CFrame.new(0, 0.6, 0), iron, "Metal", p, SOLID)
	K.gear(g * CFrame.new(0, d * 0.62, 0), d, brass, iron, p, 1.6, true)
	K.gear(g * CFrame.new(d * 0.62, d * 0.34, 1.7), d * 0.5, brass:Lerp(iron, 0.45), iron, p, 1.2)
	neon(K.part(V(d * 0.16, d * 0.16, 2.2), g * CFrame.new(0, d * 0.62, 0), B.hex("FF7A2A"), nil, p), 14)
	K.cyl(d * 1.1, 1.1, g * CFrame.new(-d * 0.42, d * 0.55, -2), iron, "Metal", p)
end
function props.frost(cf, rng, p)
	local pick = rng:NextNumber()
	if pick < 0.45 then -- a cluster of ice with light caught in it
		local h = rng:NextInteger(9, 17)
		for i = 0, 3 do
			local k, a = 1 - i * 0.2, i * 1.9
			K.part(V(2.6 * k, h * k, 2.6 * k), cf * CFrame.new(math.cos(a) * i * 0.8, h * k / 2 - 1, math.sin(a) * i * 0.8) * CFrame.Angles(math.sin(a) * 0.28, a, math.cos(a) * 0.28), B.hex("A8E0FF"), "Glass", p, { CanCollide = i == 0, Transparency = 0.2, CastShadow = false })
		end
		neon(K.part(V(0.7, h * 0.7, 0.7), cf * CFrame.new(0, h * 0.32, 0), B.hex("C8F6FF"), nil, p), 14)
	elseif pick < 0.75 then
		K.pine(cf, rng:NextInteger(17, 27), B.hex("1E5A4A"), B.hex("DCEAF8"), p, true)
	else -- frog statue
		K.cyl(1.6, 8, cf * CFrame.new(0, 0.8, 0), B.hex("7A90A8"), "Slate", p, SOLID)
		K.frog(cf * CFrame.new(0, 1.6, 0), 0.75, B.hex("3E8E3A"), p, true)
	end
end
function props.light(cf, rng, p, out)
	local h = rng:NextInteger(13, 21)
	K.column(cf, h, 2.6, B.hex("E6DEEA"), p, true)
	local top = neon(B.ball(3, "FFC94D", cf * CFrame.new(0, h + 4.4, 0), p), 24)
	K.part(V(0.3, 5, 0.3), cf * CFrame.new(0, h + 3, 0), B.hex("FFE6A0"), "Neon", p, { CastShadow = false, Transparency = 0.4 })
	table.insert(out.lights, cf.Position + V(0, 1, 0))
end
function props.prospit(cf, rng, p)
	K.tower(cf, rng:NextInteger(18, 32), 5.5, B.hex("D8AC40"), B.hex("FFF6C8"), true, p, true)
end
function props.derse(cf, rng, p)
	K.tower(cf, rng:NextInteger(20, 34), 6, B.hex("3C2266"), B.hex("C08AFF"), false, p, true)
end
function props.bubble(cf, rng, p)
	local c = B.hex(({ "FFC8E4", "C8E8FF", "DCFFD0", "FFF0C0" })[rng:NextInteger(1, 4)])
	local d, y = rng:NextInteger(6, 12), rng:NextInteger(9, 22)
	K.ball(d, cf * CFrame.new(0, y, 0), c, "SmoothPlastic", p, { Transparency = 0.72, CastShadow = false })
	K.piece(({ "pawn", "rook", "knight", "bishop" })[rng:NextInteger(1, 4)], d * 0.09, c:Lerp(Color3.new(1, 1, 1), 0.4), cf * CFrame.new(0, y - d * 0.25, 0), p)
end
--[[ John's House, just after entry (act 1, pages 2155-2191: panels act1_00255-00291). The house and its yard were cut out
of the street and stand on a pillar of rock in fog; LOWAS's oil is already everywhere. The yard is the fight. ]]
function props.john(cf, rng, p, out)
	local rel = cf.Position - out.center
	if rel.Z < -62 and math.abs(rel.X) < 50 then return end -- the house stands here
	if rel.Magnitude > 80 then -- on the edge: the torn rim of the lot, brown rock under a lip of lawn
		for i = 0, rng:NextInteger(1, 2) do
			local s = V(rng:NextNumber(5, 9), rng:NextNumber(3, 6), rng:NextNumber(5, 9))
			local at = cf * CFrame.new(i * 3 - 2, s.Y / 2 - 0.8, i * 2) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, 3), rng:NextNumber(-0.2, 0.2))
			block(s, at, i % 2 == 0 and "8A5A2E" or "6E4524", p, "Slate")
			block(V(s.X + 0.4, 0.6, s.Z + 0.4), at * CFrame.new(0, s.Y / 2, 0), "37C24A", p, "Grass")
		end
	elseif rng:NextNumber() < 0.5 then -- one of Dad's cakes, launched out of the bedroom window (page 2028-2030)
		local d = rng:NextNumber(3.6, 5)
		cyl(d * 0.45, d, cf * CFrame.new(0, d * 0.225, 0), "F6F3EE", p)
		for i = 1, 14 do
			local a = i / 14 * math.pi * 2
			K.ball(d * 0.16, cf * CFrame.new(math.cos(a) * d * 0.5, d * 0.06, math.sin(a) * d * 0.5), B.hex("E4DED6"), nil, p)
			K.ball(d * 0.1, cf * CFrame.new(math.cos(a) * d * 0.42, d * 0.46, math.sin(a) * d * 0.42), B.hex("E4DED6"), nil, p)
		end
	else -- oil: LOWAS seeps in through everything (pages 2155, 2191)
		local o = cyl(0.12, rng:NextNumber(5, 10), cf * CFrame.new(0, 0.06, 0), "0B0B12", p, "Glass")
		o.Reflectance, o.CanCollide = 0.25, false
		cyl(0.12, rng:NextNumber(2, 4), cf * CFrame.new(rng:NextNumber(3, 5), 0.06, rng:NextNumber(-2, 2)), "0B0B12", p, "Glass").CanCollide = false
	end
end

local function wedge(size, cf, color, p)
	local w = Instance.new("WedgePart")
	w.Anchored, w.Size, w.CFrame, w.Color = true, size, cf, B.hex(color)
	w.Material, w.TopSurface, w.BottomSurface = Enum.Material.SmoothPlastic, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	w.Parent = p
	return w
end

-- John's house from act1_00290: white siding, grey gabled roofs, blue windows in white frames, a salmon brick chimney,
-- a front porch, a balcony with a white rail and the plank catwalk, the bare tree with the tyre swing, Dad's white car.
local HOUSE = { wall = "F2F2F4", trim = "FFFFFF", roof = "6F6F78", glass = "36C2F2", brick = "D9876A", ink = "1A1A22" }
local function window(cf, p) -- cf sits on the wall's face, its +Z pointing out of the house
	local w, h = 3.2, 4.4
	block(V(w + 0.8, h + 0.8, 0.5), cf, HOUSE.trim, p)
	block(V(w, h, 0.56), cf, HOUSE.glass, p, "Glass").Reflectance = 0.1
	block(V(0.3, h, 0.62), cf, HOUSE.trim, p)
	block(V(w, 0.3, 0.62), cf * CFrame.new(0, h * 0.1, 0), HOUSE.trim, p)
	block(V(w + 1.4, 0.4, 0.9), cf * CFrame.new(0, -h / 2 - 0.5, 0.2), HOUSE.trim, p) -- the sill
end
-- A two-storey wing whose roof ridge runs along its own X. Windows on every wall; gable ends get one per floor and one up top.
local function wing(base, w, d, h, r, p)
	block(V(w, h, d), base * CFrame.new(0, h / 2, 0), HOUSE.wall, p)
	for _, s in { -1, 1 } do
		for _, fy in { h * 0.26, h * 0.74 } do
			for _, fx in { -w / 4, w / 4 } do
				window(base * CFrame.new(fx, fy, s * d / 2) * CFrame.Angles(0, s == 1 and 0 or math.pi, 0), p)
			end
			window(base * CFrame.new(s * w / 2, fy, 0) * CFrame.Angles(0, s * math.pi / 2, 0), p)
		end
		-- gable triangle: two wedges back to back, tall sides meeting under the ridge
		for _, half in { -1, 1 } do
			wedge(V(0.6, r, d / 2), base * CFrame.new(s * (w / 2 - 0.3), h + r / 2, half * d / 4) * CFrame.Angles(0, half == -1 and 0 or math.pi, 0), HOUSE.wall, p)
		end
		window(base * CFrame.new(s * w / 2, h + r * 0.34, 0) * CFrame.Angles(0, s * math.pi / 2, 0), p)
		local a, len = math.atan(r / (d / 2)), math.sqrt((d / 2) ^ 2 + r ^ 2) + 1.6
		block(V(w + 2.4, 0.9, len), base * CFrame.new(0, h + r / 2 + 0.2, s * d / 4) * CFrame.Angles(s * a, 0, 0) * CFrame.new(0, 0, s * 0.6), HOUSE.roof, p, "Slate")
		block(V(0.5, 0.5, d + 1), base * CFrame.new(s * (w / 2 + 0.1), h, 0), HOUSE.trim, p) -- eaves board
	end
	block(V(w + 2.6, 0.5, 0.7), base * CFrame.new(0, h + r + 0.55, 0), "5A5A62", p, "Slate") -- ridge cap
end

local function house(o, p)
	local base = CFrame.new(o + V(0, 0, -93))
	-- left wing: ridge across, gables to the sides; the chimney climbs its back
	wing(base * CFrame.new(-17, 0, 0), 26, 24, 20, 8, p)
	block(V(4, 36, 4), base * CFrame.new(-26, 18, -9), HOUSE.brick, p, "Brick")
	block(V(4.8, 1, 4.8), base * CFrame.new(-26, 36.2, -9), "B06A52", p, "Brick")
	-- right wing: turned so its gable looks at the yard, and a little forward
	wing(base * CFrame.new(16, 0, 3) * CFrame.Angles(0, math.pi / 2, 0), 28, 24, 20, 9, p)
	-- the middle, set back, with the porch below and the balcony above
	block(V(8, 20, 22), base * CFrame.new(0, 10, -1), HOUSE.wall, p)
	block(V(9.4, 0.8, 23.4), base * CFrame.new(0, 20.4, -1), HOUSE.roof, p, "Slate")
	local front = 10
	block(V(4.4, 7.4, 0.6), base * CFrame.new(0, 3.7, front), HOUSE.trim, p)
	block(V(3.6, 6.8, 0.7), base * CFrame.new(0, 3.4, front), "E4E4EA", p)
	K.ball(0.5, base * CFrame.new(1.2, 3.4, front + 0.45), B.hex("C9A227"), "Metal", p)
	neon(block(V(0.8, 0.8, 0.5), base * CFrame.new(0, 7.9, front + 0.3), "FFF0B8", p), 14) -- the porch light
	for s = -1, 1, 2 do -- porch gable on two white posts
		block(V(0.6, 7.6, 0.6), base * CFrame.new(s * 2.6, 3.8, front + 3.6), HOUSE.trim, p)
		block(V(4.2, 0.7, 5.8), base * CFrame.new(s * 1.55, 8.9, front + 2.2) * CFrame.Angles(0, 0, -s * 0.62), HOUSE.roof, p, "Slate")
	end
	block(V(7.6, 0.4, 4.8), base * CFrame.new(0, 0.2, front + 2.2), "BDBDC4", p, "Concrete") -- step
	-- balcony on the second floor: deck, posts, rail; the catwalk runs off its right end towards the drop
	local deck = base * CFrame.new(-4, 10, front + 4.5) -- 16 wide: from the left wing's front to the right wing's side
	block(V(16, 0.8, 9), deck, "E6E6EC", p)
	for i = 0, 16 do
		block(V(0.25, 3.2, 0.25), deck * CFrame.new(-8 + i, 2, 4.3), HOUSE.trim, p)
		if i % 3 == 0 and i < 10 then block(V(0.25, 3.2, 0.25), deck * CFrame.new(-8, 2, 4.3 - i * 0.9), HOUSE.trim, p) end
	end
	block(V(16.4, 0.4, 0.5), deck * CFrame.new(0, 3.7, 4.3), HOUSE.trim, p)
	block(V(0.5, 0.4, 9), deck * CFrame.new(-8, 3.7, 0), HOUSE.trim, p)
	block(V(3.4, 6.8, 0.6), base * CFrame.new(-3, 13.8, front + 0.1), "E4E4EA", p) -- the door out to it
	local plank = deck * CFrame.new(8, 0.25, 4) * CFrame.Angles(0, -0.9, 0) -- off the front corner, out over the yard (page 2165)
	block(V(30, 0.5, 2.6), plank * CFrame.new(15, 0, 0), "B8B8BE", p, "WoodPlanks")
	-- driveway and the car (it tumbles off the edge on page 2190; here it's still parked)
	block(V(12, 0.3, 46), CFrame.new(o + V(38, 0.15, -52)), "A8A8B0", p, "Concrete")
	local car = CFrame.new(o + V(38, 0, -44)) * CFrame.Angles(0, math.pi, 0) -- clear of the 70-stud ring enemies spawn on
	block(V(8.4, 2.4, 18.5), car * CFrame.new(0, 2.2, 0), "F4F4F6", p)
	block(V(7.6, 2.6, 8.6), car * CFrame.new(0, 4.6, 0.8), "F4F4F6", p)
	for s = -1, 1, 2 do
		block(V(7.7, 2.1, 0.3), car * CFrame.new(0, 4.6, 0.8 + s * 4.35) * CFrame.Angles(s * 0.35, 0, 0), "2A3A4A", p, "Glass")
		block(V(0.3, 1.9, 7.4), car * CFrame.new(s * 3.86, 4.7, 0.8), "2A3A4A", p, "Glass")
		for _, z in { -5.8, 6.2 } do
			cyl(1.3, 3.2, CFrame.new((car * CFrame.new(s * 4.1, 1.6, z)).Position) * car.Rotation * CFrame.Angles(0, 0, math.pi / 2), HOUSE.ink, p)
			cyl(1.4, 1.5, CFrame.new((car * CFrame.new(s * 4.15, 1.6, z)).Position) * car.Rotation * CFrame.Angles(0, 0, math.pi / 2), "BFC2C8", p, "Metal")
		end
		neon(block(V(1.6, 0.8, 0.3), car * CFrame.new(s * 3, 2.6, -9.3), "FFF4C8", p))
		neon(block(V(1.6, 0.8, 0.3), car * CFrame.new(s * 3, 2.6, 9.3), "E03030", p))
	end
	-- the bare tree with the tyre swing, front left
	local t = CFrame.new(o + V(-50, 0, -60)) -- outside the 70-stud spawn ring
	cyl(17, 2.6, t * CFrame.new(0, 8.5, 0) * CFrame.Angles(0, 0, 0.05), "B8783E", p, "Wood")
	for i, b in { { 0.9, 0.4, 9 }, { -0.8, 1.6, 8 }, { 0.6, 2.9, 7 }, { -0.5, 4.2, 9 }, { 0.3, 5.3, 6 } } do
		local c = t * CFrame.new(0, 13 + (i % 2), 0) * CFrame.Angles(0, b[2], b[1])
		cyl(b[3], 0.9, c * CFrame.new(0, b[3] / 2, 0), "B8783E", p, "Wood").CanCollide = false
		K.ball(1.7, c * CFrame.new(0, b[3], 0), B.hex("4BC94B"), nil, p)
	end
	local bough = t * CFrame.new(5.6, 16.3, 0)
	cyl(6, 1, t * CFrame.new(2.8, 16.3, 0) * CFrame.Angles(0, 0, math.pi / 2), "B8783E", p, "Wood").CanCollide = false
	cyl(9.5, 0.18, bough * CFrame.new(0, -4.75, 0), "3A2A1A", p).CanCollide = false -- the rope
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local seg = block(V(0.75, 0.9, 0.95), bough * CFrame.new(0, -10.6, 0) * CFrame.Angles(0, 0, 0) * CFrame.new(math.cos(a) * 1.35, math.sin(a) * 1.35, 0) * CFrame.Angles(0, 0, a), HOUSE.ink, p)
		seg.CanCollide = false
	end
	-- the mailbox by the street, flag up (page 1928)
	local mb = CFrame.new(o + V(18, 0, 66))
	block(V(0.6, 4, 0.6), mb * CFrame.new(0, 2, 0), "C9C9CF", p, "Wood")
	block(V(1.6, 1.6, 3), mb * CFrame.new(0, 4.6, 0), "3A4A6A", p, "Metal")
	block(V(0.15, 1.4, 0.3), mb * CFrame.new(0.9, 5.2, 0.6), "E03030", p)
end

function props.battlefield(cf, rng, p)
	local white = rng:NextNumber() < 0.5
	K.piece(({ "pawn", "pawn", "rook", "bishop", "knight" })[rng:NextInteger(1, 5)], rng:NextNumber(2.6, 4), white and K.PAPER or B.hex("3A3652"), cf, p, true)
end

local landmarks = {
	wind = function(o, p)
		cyl(60, 9, CFrame.new(o + V(0, 30, -95)), "33456E", p, "Slate")
		cyl(9, 13, CFrame.new(o + V(0, 62, -95)), "1A2442", p, "Slate")
		for i = 1, 4 do
			local blade = CFrame.new(o + V(0, 62, -86)) * CFrame.Angles(0, 0, i * math.pi / 2 + 0.4)
			block(V(1.4, 34, 1), blade * CFrame.new(0, 17, 0), "C8D6F0", p, "Wood")
			block(V(8, 24, 0.5), blade * CFrame.new(4.2, 20, 0), "8FB2E8", p, "Fabric")
		end
		neon(block(V(5, 8, 0.5), CFrame.new(o + V(0, 18, -90.3)), "86B8FF", p), 26)
	end,
	clock = function(o, p)
		block(V(20, 66, 18), CFrame.new(o + V(0, 33, -97)), "4A2420", p, "Brick")
		for y = 0, 3 do block(V(22, 2, 20), CFrame.new(o + V(0, 4 + y * 20, -97)), "B07A3C", p, "Metal") end
		for s = -1, 1, 2 do block(V(2.4, 66, 2.4), CFrame.new(o + V(s * 10, 33, -88)), "B07A3C", p, "Metal") end
		K.gear(CFrame.new(o + V(0, 50, -87.4)), 17, B.hex("B07A3C"), B.hex("3C2420"), p, 1)
		neon(B.part({ Shape = Enum.PartType.Cylinder, Size = V(0.6, 14, 14), CFrame = CFrame.new(o + V(0, 50, -86.6)) * CFrame.Angles(0, math.pi / 2, 0), Color = "FFE0B0", Parent = p }), 30)
		block(V(0.7, 6, 0.5), CFrame.new(o + V(0, 52.4, -86)), "1A0C0A", p)
		block(V(4.4, 0.7, 0.5), CFrame.new(o + V(1.8, 50, -86)), "1A0C0A", p)
		block(V(26, 12, 22), CFrame.new(o + V(0, 70, -97)) * CFrame.Angles(0, math.pi / 4, 0), "2A1210", p, "Slate")
	end,
	frost = function(o, p)
		for i = 0, 2 do block(V(44 - i * 9, 4, 30 - i * 6), CFrame.new(o + V(0, 2 + i * 4, -97)), i % 2 == 0 and "8FA4B8" or "7A90A8", p, "Slate") end
		K.frog(CFrame.new(o + V(0, 12, -97)) * CFrame.Angles(0, math.pi, 0), 2.6, B.hex("3E8E3A"), p, true)
		for s = -1, 1, 2 do neon(block(V(1.4, 10, 1.4), CFrame.new(o + V(s * 18, 9, -88)), "A6FF45", p), 22) end
	end,
	light = function(o, p)
		K.column(CFrame.new(o + V(0, 0, -95)), 62, 10, B.hex("E6DEEA"), p, true)
		neon(B.ball(12, "FFC94D", CFrame.new(o + V(0, 76, -95)), p), 60)
		for s = -1, 1, 2 do K.column(CFrame.new(o + V(s * 20, 0, -98)), 30, 6, B.hex("D8CCE0"), p, true) end
		block(V(52, 5, 8), CFrame.new(o + V(0, 35.5, -98)), "E6DEEA", p, "Marble")
	end,
	prospit = function(o, p)
		K.tower(CFrame.new(o + V(0, 0, -98)), 58, 20, B.hex("D8AC40"), B.hex("FFF6C8"), true, p, true)
		for s = -1, 1, 2 do K.tower(CFrame.new(o + V(s * 22, 0, -98)), 34, 11, B.hex("C89A34"), B.hex("FFF6C8"), true, p, true) end
	end,
	derse = function(o, p)
		K.tower(CFrame.new(o + V(0, 0, -98)), 66, 18, B.hex("3C2266"), B.hex("C08AFF"), false, p, true)
		for s = -1, 1, 2 do K.tower(CFrame.new(o + V(s * 21, 0, -98)), 40, 10, B.hex("341C5A"), B.hex("C08AFF"), false, p, true) end
	end,
	bubble = function(o, p) K.piece("queen", 8, K.PAPER, CFrame.new(o + V(0, 0, -97)), p, true) end,
	john = house,
	battlefield = function(o, p)
		for s = -1, 1, 2 do K.piece(s == 1 and "king" or "queen", 8.5, s == 1 and K.PAPER or B.hex("3A3652"), CFrame.new(o + V(s * 26, 0, -97)), p, true) end
	end,
}
function World.buildFloor(id, origin, rng)
	local f = Content.floors[id]
	local m = Instance.new("Model")
	m.Name = "Floor_" .. id
	m:SetAttribute("Center", origin) -- client/Arena.luau builds the horizon around this
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local out = { model = m, lights = {}, lava = {}, spawn = CFrame.new(origin + V(0, 4, 80)), center = origin }

	if id == "battlefield" then
		local n, s = 12, 19
		for i = 0, n - 1 do
			for j = 0, n - 1 do
				block(V(s, 4, s), CFrame.new(origin + V(-n * s / 2 + s / 2 + i * s, -2, -n * s / 2 + s / 2 + j * s)),
					(i + j) % 2 == 0 and "DCDAE4" or "262434", m, "Marble")
			end
		end
	else
		local g = block(V(230, 4, 230), CFrame.new(origin + V(0, -2, 0)), f.ground, m, f.mat)
		if f.mechanic == "slick" then g.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.02, 0.5, 100, 1) end
	end
	for _, w in { { V(230, 80, 2), V(0, 40, 116) }, { V(230, 80, 2), V(0, 40, -116) }, { V(2, 80, 230), V(116, 40, 0) },
		{ V(2, 80, 230), V(-116, 40, 0) } } do
		local wall = block(w[1], CFrame.new(origin + w[2]), "000000", m)
		wall.Transparency = 1
	end

	local build = props[f.props]
	for i = 1, 16 do
		local a = i / 16 * math.pi * 2 + rng:NextNumber(-0.08, 0.08)
		local r = 96 + rng:NextNumber(-6, 6)
		if i == 4 then a += 0.6 end -- this one would stand on the landing, inside the camera
		build(CFrame.new(origin + V(math.cos(a) * r, 0, math.sin(a) * r)), rng, m, out)
	end
	local slots = {}
	for i = 1, 10 do slots[i] = i end
	table.remove(slots, 2) -- straight ahead of the landing: keep the first view of the fight open
	for i = 1, 6 do
		local k = table.remove(slots, rng:NextInteger(1, #slots))
		local a = k / 10 * math.pi * 2 + 0.3
		local pos = origin + V(math.cos(a) * 50, 0, math.sin(a) * 50)
		if f.mechanic == "lava" and i <= 2 then
			neon(cyl(0.3, 14, CFrame.new(pos + V(0, 0.15, 0)), "FF6A1F", m), 16)
			table.insert(out.lava, { pos = pos, r = 7 })
		else
			build(CFrame.new(pos), rng, m, out)
		end
	end
	landmarks[f.props](origin, m)
	m.Parent = folder
	return out
end

function World.pylon(pos, parent, color)
	local base = cyl(1, 6, CFrame.new(pos + V(0, 0.5, 0)), "2A3A6A", parent, "Metal")
	spirograph(pos + V(0, 5, 0), { 2.5, 3.5 }, parent, color)
	return base
end

return World
