--[[ Builds the lobby (a checkerboard platform adrift in the Medium, with Skaia below and Prospit and
Derse on the horizon) and session floors. Floors are built from hand-designed prop sets per Land;
randomness only picks among them and nudges placement, never generates geometry. ]]

local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Content = require(Shared.Content)
local Companions = require(Shared.Companions)
local K = require(Shared.Sets)
local DirkRoom = require(script.Parent.DirkRoom)
local Mesa = require(script.Parent.Mesa)
local Rooftop = require(script.Parent.Rooftop)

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
	for _, g in { { V(-46, 12, -6), "D8F2DC", 26 }, { V(42, 14, -8), "9FD8FF", 26 }, { V(-24, 9, 14), "CFF4F6", 16 }, { V(-30, 9, -30), "CFE8FF", 18 }, { V(30, 9, -30), "3FA9F5", 18 },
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
	-- the rail: open to the south at x -18 to -10, where the way up to the study starts (server/Hangout)
	for _, e in { { V(49, 2.6, 2), V(-42.5, -1, half + 1) }, { V(77, 2.6, 2), V(28.5, -1, half + 1) }, { V(N * T + 4, 2.6, 2), V(0, -1, -half - 1) },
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

	-- Holopad (pages 3465 to 3468): four stacked discs with a star etched on top, and a slot at the back for the punched card. The captchalogue
	-- album and the alchemy; client/Album puts a hologram over it of something that can be made.
	local hp = CFrame.lookAt(V(-30, 0, 11), V(0, 0, 20)) -- the slot on the far side from whoever walks up
	cyl(0.8, 5.2, hp * CFrame.new(0, 0.4, 0), STEEL, m, "Metal")
	local drum
	for i = 0, 3 do
		drum = cyl(0.62, 6.4 - i * 0.18, hp * CFrame.new(0, 1.12 + i * 0.68, 0), PALE, m, "Metal")
		if i < 3 then cyl(0.08, 6.3 - i * 0.18, hp * CFrame.new(0, 1.46 + i * 0.68, 0), INK, m) end
	end
	for t = 0, 2 do -- the star: three squares a third of a turn apart
		for k = 0, 3 do
			local a1, a2 = math.rad(t * 30 + k * 90), math.rad(t * 30 + (k + 1) * 90)
			local p1, p2 = hp * V(math.cos(a1) * 2.2, 3.5, math.sin(a1) * 2.2), hp * V(math.cos(a2) * 2.2, 3.5, math.sin(a2) * 2.2)
			block(V(0.09, 0.05, (p2 - p1).Magnitude), CFrame.lookAt((p1 + p2) / 2, p2), INK, m).CanCollide = false
		end
	end
	local slot = hp * CFrame.new(0, 3.2, 3.3) * CFrame.Angles(math.rad(-24), 0, 0)
	block(V(3, 3.4, 1), hp * CFrame.new(0, 1.7, 3.4), PALE, m, "Metal")
	block(V(3, 1.8, 0.9), slot * CFrame.new(0, 0.5, 0), PALE, m, "Metal")
	for _, sx in { -1.15, 0, 1.15 } do block(V(0.7, 0.4, 0.9), slot * CFrame.new(sx, 1.55, 0), PALE, m, "Metal") end -- its notched top
	block(V(2.1, 0.7, 0.1), slot * CFrame.new(0, 0.6, -0.46), INK, m)
	neon(block(V(1.8, 0.42, 0.16), slot * CFrame.new(0, 0.62, -0.48), "FFD93B", m)) -- the card in it
	drum.Name = "Holopad"
	drum:SetAttribute("Over", hp * V(0, 5.6, 0))
	out.prompts.album = prompt(drum, "Cards and alchemy", "HOLOPAD", 11)
	label(drum, "HOLOPAD · ALBUM AND ALCHEMY", "40DDE2", V(0, 8.4, 0))

	-- Cruxtruder: companions (kernelsprites are born here)
	local cx = V(42, 0, -8)
	local crux = cyl(6, 10, CFrame.new(cx + V(0, 3, 0)), "B8C4D6", m, "Metal")
	cyl(1, 11, CFrame.new(cx + V(0, 6.5, 0)), "8090A8", m, "Metal")
	cyl(1, 2.5, CFrame.new(cx + V(5.2, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2), "4A5A78", m, "Metal")
	local kernel = neon(B.ball(3, "FFFFFF", CFrame.new(cx + V(0, 11, 0)), m), 14)
	kernel.Anchored = true
	out.prompts.companions = prompt(crux, "Manage companions", "CRUXTRUDER", 14)
	label(crux, "CRUXTRUDER · COMPANIONS", "9FD8FF", V(0, 12.5, 0)) -- clear of the kernelsprite, which floats at 8

	-- The Wardrobifier: Jade has one in her tower, and it picks what she wears. Ours is a tall cupboard with a machine's back to it: doors folded
	-- open on a rail of everybody's shirts, a screen on top that can't make its mind up (client/Wardrobe), and a mirror on the inside of one door.
	local wd = CFrame.lookAt(V(45, 0, 16), V(0, 0, 21))
	local GREEN, OAK, GOLD = "2E8C46", "6B4A30", "D8B45A"
	block(V(11.4, 0.8, 5), wd * CFrame.new(0, 0.4, 0), INK, m, "Metal")
	local cupboard = block(V(10, 11, 0.6), wd * CFrame.new(0, 6.3, 1.9), GREEN, m)
	block(V(9.2, 10.2, 0.1), wd * CFrame.new(0, 6.3, 1.56), "1C1626", m)
	for _, sx in { -1, 1 } do
		block(V(0.6, 11, 4.4), wd * CFrame.new(sx * 4.9, 6.3, 0), GREEN, m)
		block(V(0.16, 10.2, 3.6), wd * CFrame.new(sx * 4.55, 6.3, 0), OAK, m, "Wood")
		local door = wd * CFrame.new(sx * 5.1, 6.3, -2.2) * CFrame.Angles(0, sx * math.rad(42), 0) * CFrame.new(sx * 2.3, 0, 0)
		block(V(4.6, 10.8, 0.4), door, GREEN, m)
		for _, y in { -2.7, 2.7 } do
			block(V(3.4, 4.4, 0.14), door * CFrame.new(0, y, 0.2), "257A3A", m) -- the panels on its outside
			if sx < 0 then block(V(3.4, 4.4, 0.14), door * CFrame.new(0, y, -0.2), "257A3A", m) end
		end
		cyl(0.3, 0.7, door * CFrame.new(sx * 1.9, 0, 0.35) * CFrame.Angles(math.pi / 2, 0, 0), GOLD, m, "Metal")
		if sx > 0 then
			block(V(3.4, 9.4, 0.12), door * CFrame.new(0, 0, -0.24), GOLD, m, "Metal")
			local glass = block(V(3, 9, 0.12), door * CFrame.new(0, 0, -0.28), "BFD4E4", m, "Glass")
			glass.Reflectance, glass.CanCollide = 0.45, false
			block(V(0.3, 7, 0.06), door * CFrame.new(-0.7, 0.4, -0.35) * CFrame.Angles(0, 0, -0.16), "F4FAFF", m).CanCollide = false -- the comic's two strokes for glass
			block(V(0.14, 6, 0.06), door * CFrame.new(-0.2, 0.2, -0.35) * CFrame.Angles(0, 0, -0.16), "F4FAFF", m).CanCollide = false
		end
	end
	block(V(10.4, 0.8, 5), wd * CFrame.new(0, 12.1, 0), GREEN, m)
	block(V(11.2, 0.4, 5.6), wd * CFrame.new(0, 12.7, 0), INK, m, "Metal")
	cyl(9, 0.24, wd * CFrame.new(0, 10.4, 0.1) * CFrame.Angles(0, 0, math.pi / 2), GOLD, m, "Metal") -- the rail
	for i, col in { "F4F4F4", "1C1C1C", "C83232", "4AC925", "B536DA", "3FD2E8", "F2A400", "1C1C1C", "F0C83C" } do -- shirts, seen edge on, each on its hanger
		local at = wd * CFrame.new(-4 + (i - 1) * 0.98, 0, 0.1) * CFrame.Angles(0, math.rad(28 + ((i * 7) % 5 - 2) * 6), 0)
		block(V(0.1, 0.5, 0.1), at * CFrame.new(0, 10.05, 0), "B8BFCC", m, "Metal").CanCollide = false
		for _, k in { -1, 1 } do block(V(0.12, 0.12, 1.25), at * CFrame.new(0, 9.62, k * 0.55) * CFrame.Angles(k * 0.38, 0, 0), OAK, m, "Wood").CanCollide = false end
		block(V(0.55, 3.6, 2.1), at * CFrame.new(0, 7.7, 0), col, m).CanCollide = false
		for _, k in { -1, 1 } do block(V(0.5, 1.7, 0.7), at * CFrame.new(0, 8.55, k * 1.3) * CFrame.Angles(k * -0.32, 0, 0), col, m).CanCollide = false end
	end
	block(V(9, 1.6, 3.4), wd * CFrame.new(0, 1.6, 0.1), OAK, m, "Wood") -- a drawer, and shoes nobody has put away
	for _, x in { -2.2, 2.2 } do block(V(4, 1.1, 0.12), wd * CFrame.new(x, 1.6, -1.64), "7D5A3C", m, "Wood") cyl(0.2, 0.5, wd * CFrame.new(x, 1.6, -1.75) * CFrame.Angles(math.pi / 2, 0, 0), GOLD, m, "Metal") end
	for i, col in { "BD2438", "BD2438", "2A6AE0", "2A6AE0" } do
		local at = wd * CFrame.new(-2.9 + i * 0.75 + (i > 2 and 2 or 0), 2.4, -0.2) * CFrame.Angles(0, ((i * 3) % 4 - 1.5) * 0.12, 0)
		block(V(0.6, 0.34, 1.5), at * CFrame.new(0, 0.17, 0), "F4F4F4", m)
		block(V(0.56, 0.4, 1.1), at * CFrame.new(0, 0.5, 0.15), col, m)
	end
	block(V(5.6, 3.2, 0.9), wd * CFrame.new(0, 14.6, -0.6), INK, m, "Metal")
	local dial = block(V(5, 2.6, 0.12), wd * CFrame.new(0, 14.6, -1.1), "0C120E", m)
	dial.Name = "Wardrobifier"
	for _, sx in { -3.5, 3.5 } do
		cyl(1.8, 1, wd * CFrame.new(sx, 13.8, 0), "8090A8", m, "Metal")
		neon(B.ball(0.9, "6BDB52", wd * CFrame.new(sx, 15, 0), m), sx > 0 and 12 or nil).Anchored = true
	end
	local bulb = neon(block(V(7, 0.12, 0.3), wd * CFrame.new(0, 11.6, -1.2), "FFE9B0", m), 11) -- a light inside, over the rail
	bulb.CanCollide = false
	out.prompts.wardrobe = prompt(cupboard, "Change clothes", "WARDROBIFIER", 13)
	label(cupboard, "THE WARDROBIFIER · SKINS", "E7C94B", V(0, 12, 0))

	-- Trollian's terminal, at the back under the title: three screens on a desk of Skaianet's, a big one between two that turn in towards whoever
	-- stands there. client/Trollian writes them: the boards, the week's goals, and the count everybody adds to.
	local tl = CFrame.lookAt(V(0, 0, -58.5), V(0, 0, 0))
	local CASE, RED = "7A8296", "BD2438"
	block(V(34, 0.6, 9), tl * CFrame.new(0, 0.3, 0), INK, m, "Metal")
	block(V(20, 3, 3.4), tl * CFrame.new(0, 2.1, -0.6), CASE, m, "Metal")
	local desk = block(V(21, 0.4, 4.6), tl * CFrame.new(0, 3.7, -1) * CFrame.Angles(math.rad(-12), 0, 0), STEEL, m, "Metal")
	for r = 0, 2 do for k = 0, 11 do -- the keys
		block(V(0.5, 0.16, 0.5), desk.CFrame * CFrame.new(-3.6 + k * 0.64 + r * 0.16, 0.26, -1.2 + r * 0.66), (k * 3 + r) % 11 == 0 and RED or "DCE0E8", m).CanCollide = false
	end end
	for _, sx in { -7.4, 7.4 } do -- a big round dial each side of them
		cyl(0.3, 2.6, desk.CFrame * CFrame.new(sx, 0.3, 0), INK, m, "Metal")
		cyl(0.36, 1.9, desk.CFrame * CFrame.new(sx, 0.34, 0), PALE, m, "Metal")
		block(V(0.18, 0.1, 1), desk.CFrame * CFrame.new(sx, 0.56, 0) * CFrame.Angles(0, sx * 0.2, 0) * CFrame.new(0, 0, -0.35), RED, m).CanCollide = false
	end
	local function monitor(name, w, h, cf)
		block(V(w + 1.4, h + 1.4, 1.2), cf * CFrame.new(0, 0, 0.7), CASE, m, "Metal")
		for _, e in { { V(w + 1.8, 0.5, 1.7), V(0, h / 2 + 0.55, 0.6) }, { V(w + 1.8, 0.5, 1.7), V(0, -h / 2 - 0.55, 0.6) }, { V(0.5, h + 1.6, 1.7), V(w / 2 + 0.65, 0, 0.6) }, { V(0.5, h + 1.6, 1.7), V(-w / 2 - 0.65, 0, 0.6) } } do
			block(e[1], cf * CFrame.new(e[2]), INK, m, "Metal")
		end
		block(V(w * 0.6, h * 0.6, 1.4), cf * CFrame.new(0, 0, 1.8), INK, m, "Metal") -- the back of the tube
		local s = block(V(w, h, 0.1), cf, "0C0A14", m)
		s.Name, s.CastShadow = name, false
		block(V(0.5, 0.2, 0.2), cf * CFrame.new(w / 2 - 0.6, -h / 2 - 0.55, -0.3), "6BDB52", m, "Neon").CanCollide = false
		return s
	end
	local big = monitor("TrollianBoard", 14, 11, tl * CFrame.new(0, 11.2, 0.6))
	monitor("TrollianWeek", 9, 8, tl * CFrame.new(12.6, 9.6, -1.6) * CFrame.Angles(0, math.rad(28), 0))
	monitor("TrollianAll", 9, 8, tl * CFrame.new(-12.6, 9.6, -1.6) * CFrame.Angles(0, math.rad(-28), 0))
	for _, sx in { -1, 1 } do
		cyl(6, 0.8, tl * CFrame.new(sx * 5, 3.6, 1.6), STEEL, m, "Metal")
		cyl(5.6, 1, tl * CFrame.new(sx * 13, 3.1, 0), STEEL, m, "Metal")
		for k = 0, 3 do -- cables off the back of the desk, down and away
			block(V(0.28, 0.28, 3.4), tl * CFrame.new(sx * (9.6 + k * 0.5), 1.3, 1.6 + k * 0.2) * CFrame.Angles(math.rad(-50), sx * k * 0.2, 0), k % 2 == 0 and RED or INK, m).CanCollide = false
		end
	end
	glowAt(V(0, 10, -50), "FFD8D8", 22, m)
	out.prompts.trollian = prompt(desk, "Look closer", "TROLLIAN", 14)
	label(big, "TROLLIAN · PARTIES, BOARDS, BADGES", "FF5A5A", V(0, 8.4, 0))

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
	K.moon("prospit", "spire", cf, 5, rng:NextInteger(18, 32), 5, p, true)
end
function props.derse(cf, rng, p)
	K.moon("derse", "spire", cf, 5.6, rng:NextInteger(20, 34), 5.6, p, true)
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

local function house(o, p, autumn) -- autumn: Jane's yard before entry (act6_04129): the same house, orange leaves, no plank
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
	if not autumn then
		local plank = deck * CFrame.new(8, 0.25, 4) * CFrame.Angles(0, -0.9, 0) -- off the front corner, out over the yard (page 2165)
		block(V(30, 0.5, 2.6), plank * CFrame.new(15, 0, 0), "B8B8BE", p, "WoodPlanks")
	end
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
		K.ball(1.7, c * CFrame.new(0, b[3], 0), B.hex(autumn and (i % 2 == 0 and "E8862A" or "D8502A") or "4BC94B"), nil, p)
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

--[[ Rose's back lawn on the night of entry (act 2, pages 2294-2313 and act 1 page 2125): pouring rain, the forest on fire
all round, Mom's wizard statues out in the wet, Jaspers' mausoleum at the tree line, the house dark behind. ]]
local ROSE = { wall = "ECECEE", glass = "2A2C34", lit = "FFE6A0", post = "8A8C94", stone = "8C8C92", dark = "3A3C42" }
local TOMB = V(-62, 0, -60) -- Jaspers' mausoleum, kept clear of the ring props
local function wizard(cf, s, p) -- one of Mom's wizard statues (page 2258): robe, beard, tall hat, an orb held up
	local stone, dark = "9A9AA2", "7A7A82"
	block(V(5, 1.4, 5) * s, cf * CFrame.new(0, 0.7 * s, 0), dark, p, "Slate").CanCollide = true
	for i = 0, 3 do cyl(1.6 * s, (3.8 - i * 0.55) * s, cf * CFrame.new(0, (2.2 + i * 1.5) * s, 0), stone, p, "Slate") end -- the robe narrowing to the shoulders
	K.ball(2 * s, cf * CFrame.new(0, 8.6 * s, 0), B.hex(stone), "Slate", p)
	block(V(1.5, 3.2, 0.7) * s, cf * CFrame.new(0, 6.9 * s, -0.9 * s) * CFrame.Angles(-0.12, 0, 0), "B4B4BA", p, "Slate") -- the beard
	cyl(0.3 * s, 3 * s, cf * CFrame.new(0, 9.4 * s, 0), dark, p, "Slate") -- hat brim
	for i = 0, 3 do cyl(1 * s, (1.8 - i * 0.42) * s, cf * CFrame.new(0, (10 + i * 0.95) * s, 0.1 * i * s), stone, p, "Slate") end
	block(V(0.7, 3.4, 0.7) * s, cf * CFrame.new(1.6 * s, 8.3 * s, -0.4 * s) * CFrame.Angles(0, 0, -0.25), stone, p, "Slate") -- the raised arm
	K.ball(1.4 * s, cf * CFrame.new(2.1 * s, 10.3 * s, -0.4 * s), B.hex("B4B4BA"), "Slate", p)
end
local function flames(cf, h, p) -- a pine going up: tongues of fire through its crown that light the rain
	for i = 0, 5 do
		local k = 1 - i / 7
		local f = K.part(V(h * 0.12 * k, h * 0.42 * k, h * 0.05), cf * CFrame.Angles(0, i * 1.05, 0) * CFrame.new(h * 0.1 * k, h * (0.6 + i * 0.05), 0) * CFrame.Angles(0, 0, (i % 2 - 0.5) * 0.3), B.hex(i % 3 == 0 and "FFB030" or (i % 3 == 1 and "FF4A1A" or "D8280E")), "Neon", p, { CastShadow = false })
		if i == 0 then K.light(f, B.hex("FF6A2A"), 26, 1.4) end
	end
end
function props.rose(cf, rng, p, out)
	local rel = cf.Position - out.center
	if rel.Z < -64 and math.abs(rel.X) < 54 then return end -- the house stands here
	if (rel - TOMB).Magnitude < 22 then return end
	if rel.Magnitude > 80 then -- the tree line: pines, some already burning
		for i = 0, rng:NextInteger(1, 2) do
			local h = rng:NextInteger(20, 32)
			local at = cf * CFrame.new(i * 5 - 3, 0, i * 3)
			K.pine(at, h, B.hex("26302C"), B.hex("3A443E"), p, i == 0)
			if rng:NextNumber() < 0.45 then flames(at, h, p) end
		end
	elseif rng:NextNumber() < 0.6 then
		wizard(cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0), rng:NextNumber(0.9, 1.25), p)
	else -- rain standing on the lawn
		local o = cyl(0.12, rng:NextNumber(6, 11), cf * CFrame.new(0, 0.06, 0), "5A6470", p, "Glass")
		o.Reflectance, o.CanCollide, o.Transparency = 0.3, false, 0.2
	end
end
local function lalondeHouse(o, p)
	-- the house: white boxes stacked off-true on grey stilts, long dark ribbon windows, the observatory's dome to one side (act4_01588)
	local base = CFrame.new(o + V(-6, 0, -96))
	local function box(size, at, windows)
		block(size, at, ROSE.wall, p, "Concrete")
		block(V(size.X + 0.6, 0.6, size.Z + 0.6), at * CFrame.new(0, size.Y / 2 + 0.3, 0), "D4D4D8", p, "Concrete")
		if windows then
			for _, z in { -1, 1 } do
				local w = block(V(size.X * 0.8, size.Y * 0.28, 0.4), at * CFrame.new(0, size.Y * 0.08, z * size.Z / 2), ROSE.glass, p, "Glass")
				w.Reflectance = 0.15
				if z == 1 then -- someone's left a light on
					neon(block(V(size.X * 0.22, size.Y * 0.2, 0.5), at * CFrame.new(size.X * 0.2, size.Y * 0.08, size.Z / 2), ROSE.lit, p), 18)
				end
			end
		end
	end
	for x = -1, 1 do for z = -1, 1, 2 do cyl(11, 1.2, base * CFrame.new(x * 13, 5.5, z * 8), ROSE.post, p, "Metal") end end
	box(V(36, 10, 20), base * CFrame.new(0, 15, 0), true)
	box(V(26, 9, 16), base * CFrame.new(-6, 24.5, -2) * CFrame.Angles(0, 0.03, 0), true)
	box(V(18, 8, 14), base * CFrame.new(-10, 33, -4), true)
	block(V(16, 10, 16), base * CFrame.new(-4, 5, -2), "D8D8DC", p, "Concrete") -- the ground floor under the stilts
	neon(block(V(3, 6, 0.4), base * CFrame.new(2, 3, 6.2), ROSE.lit, p), 14) -- the back door, lit
	for i = 0, 7 do -- the outside stair up the side
		block(V(4, 0.6, 2), base * CFrame.new(20 + i * 0.1, 1 + i * 2.4, 6 - i * 2), "DCDCE0", p, "Concrete")
	end
	-- the observatory on its own block, the telescope's dome on top
	local obs = base * CFrame.new(32, 0, 4)
	block(V(16, 24, 16), obs * CFrame.new(0, 12, 0), ROSE.wall, p, "Concrete")
	cyl(6, 13, obs * CFrame.new(0, 27, 0), "DCDCE0", p, "Concrete")
	K.ball(13, obs * CFrame.new(0, 30, 0), B.hex("F2F2F4"), "SmoothPlastic", p)
	block(V(2.4, 7, 13.4), obs * CFrame.new(0, 32, 0), ROSE.dark, p, "Metal") -- the slit
	neon(block(V(2, 1.6, 0.4), obs * CFrame.new(0, 17, 8.1), ROSE.lit, p), 12)
end
local function roseHouse(o, p)
	lalondeHouse(o, p)
	-- Jaspers' mausoleum at the tree line: stone, columns, the cat angel over the door (pages 2299, 2313)
	local t = CFrame.new(o + TOMB) * CFrame.Angles(0, math.rad(35), 0)
	block(V(14, 0.8, 16), t * CFrame.new(0, 0.4, 1), ROSE.stone, p, "Slate")
	block(V(12, 10, 12), t * CFrame.new(0, 5.8, -1), ROSE.stone, p, "Slate").CanCollide = true
	for _, x in { -5, -2, 2, 5 } do cyl(10, 1.1, t * CFrame.new(x, 5.8, 5.6), "A4A4AA", p, "Slate") end
	block(V(14, 1.2, 14), t * CFrame.new(0, 11.4, 0), "7A7A80", p, "Slate")
	block(V(10, 1.2, 10), t * CFrame.new(0, 12.6, 0), "8A8A90", p, "Slate") -- the stepped top, flat like the panel
	block(V(5, 7, 0.4), t * CFrame.new(0, 4.6, 5), "141418", p) -- the dark doorway
	local cat = t * CFrame.new(0, 13.6, 6.4) -- the cat angel: a head, two ears, two wings
	K.ball(2.2, cat, B.hex("A4A4AA"), "Slate", p)
	for s = -1, 1, 2 do
		wedge(V(0.4, 1, 0.8), cat * CFrame.new(s * 0.6, 1.2, 0), "A4A4AA", p)
		block(V(2.6, 1.2, 0.3), cat * CFrame.new(s * 2.2, 0.2, 0) * CFrame.Angles(0, 0, s * 0.35), "B4B4BA", p, "Slate")
	end
	-- the generator Rose ran into it, still humming (page 2313)
	block(V(4, 3, 3), t * CFrame.new(9, 1.5, 6), "5E6066", p, "Metal")
	for i = 0, 3 do block(V(0.3, 2.6, 3.2), t * CFrame.new(7.6 + i * 0.9, 1.5, 6), "4A4C52", p, "Metal") end
end

--[[ Dave's apartment roof after entry (act 4, pages 3545 and 3718): the top of the block on a column of beams and girders,
the Land of Heat and Clockwork's lava far below. Crows, smuppets and swords everywhere; the radio tower; the alchemiter. ]]
local DAVE = { roof = "8C8274", wall = "B89A78", parapet = "A8977E", metal = "6A6E74", ink = "141216" }
local function crow(cf, s, p, gull) -- perched, looking along -Z (act4_01436); gull: one of Dirk's seagulls instead (act6_04840)
	local c = B.hex(gull and "F4F6F8" or DAVE.ink)
	B.ellipsoid(V(1.1, 1.1, 2) * s, c, cf * CFrame.new(0, 1 * s, 0) * CFrame.Angles(0.3, 0, 0), p)
	K.ball(0.8 * s, cf * CFrame.new(0, 1.9 * s, -0.8 * s), c, nil, p)
	K.part(V(0.25, 0.25, 0.6) * s, cf * CFrame.new(0, 1.85 * s, -1.4 * s), gull and "F2C21E" or DAVE.ink, nil, p)
	K.part(V(0.5, 0.2, 1.4) * s, cf * CFrame.new(0, 0.9 * s, 1.4 * s) * CFrame.Angles(0.5, 0, 0), gull and "9AA0A8" or DAVE.ink, nil, p) -- tail
	if gull then for x = -1, 1, 2 do K.part(V(0.2, 0.7, 1.7) * s, cf * CFrame.new(x * 0.58 * s, 1.15 * s, 0.1 * s) * CFrame.Angles(0.3, 0, 0), "9AA0A8", nil, p) end end -- grey wings
	for x = -1, 1, 2 do K.part(V(0.1, 0.6, 0.1) * s, cf * CFrame.new(x * 0.25 * s, 0.3 * s, 0), gull and "F2C21E" or DAVE.ink, nil, p) end
end
local SMUPPET = { "F2C21E", "FF8A1E", "3CC8E8", "8ADB3A", "E84A8A", "F2E8D8" }
local function smuppet(cf, rng, p) -- one of Bro's puppets: a soft body, a round head, button eyes
	local c = B.hex(SMUPPET[rng:NextInteger(1, #SMUPPET)])
	B.ellipsoid(V(2, 1.4, 2.6), c, cf * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, rng:NextNumber(0, 6), 0.3), p)
	K.ball(1.6, cf * CFrame.new(0.8, 1.4, 0), c, nil, p)
	for z = -1, 1, 2 do K.ball(0.4, cf * CFrame.new(1.3, 1.7, z * 0.35), B.hex(DAVE.ink), nil, p) end
end
local function sword(cf, len, p) -- stuck in the roof where it landed
	K.part(V(0.25, len, 0.7), cf * CFrame.new(0, len / 2 - 0.6, 0), "D8DCE2", "Metal", p)
	K.part(V(1.6, 0.3, 0.4), cf * CFrame.new(0, len - 0.5, 0), "2A2A2E", "Metal", p)
	K.part(V(0.4, 1.6, 0.4), cf * CFrame.new(0, len + 0.3, 0), "1A1A1E", "Fabric", p)
end
local function roofProps(gull) return function(cf, rng, p, out) -- Dave's roof and Dirk's: the same block, crows or gulls
	local crow = function(c, s, q) return crow(c, s, q, gull) end
	local rel = cf.Position - out.center
	if rel.Z < -70 and math.abs(rel.X) < 40 then return end -- the stair hut and the alchemiter
	if rel.Magnitude > 80 then -- roof plant along the edge: an AC unit, a vent stack, crows on everything
		if rng:NextNumber() < 0.6 then
			local g = cf * CFrame.Angles(0, rng:NextNumber(0, 3), 0)
			block(V(10, 6, 8), g * CFrame.new(0, 3, 0), "C4C0B8", p, "Metal").CanCollide = true
			cyl(0.4, 5.4, g * CFrame.new(0, 6.2, 0), "3A3C40", p, "Metal") -- the fan
			for i = -2, 2 do block(V(0.2, 5, 0.3), g * CFrame.new(i * 1.8, 3, -4.05), "8A8680", p, "Metal") end
			for i = 1, rng:NextInteger(1, 3) do crow(g * CFrame.new(rng:NextNumber(-4, 4), 6, rng:NextNumber(-3, 3)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), 1, p) end
		else
			local h = rng:NextInteger(5, 9)
			cyl(h, 2.4, cf * CFrame.new(0, h / 2, 0), DAVE.metal, p, "Metal").CanCollide = true
			cyl(0.6, 3.6, cf * CFrame.new(0, h + 0.3, 0), "4A4E54", p, "Metal")
			crow(cf * CFrame.new(0, h + 0.6, 0) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), 1.1, p)
		end
	else -- what came down on the roof: a heap of smuppets and swords, crows picking over it
		for i = 1, rng:NextInteger(3, 5) do smuppet(cf * CFrame.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3)), rng, p) end
		for i = 1, rng:NextInteger(1, 2) do sword(cf * CFrame.new(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 3), rng:NextNumber(-0.4, 0.4)), rng:NextNumber(4, 6), p) end
		crow(cf * CFrame.new(rng:NextNumber(4, 6), 0, rng:NextNumber(-2, 2)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), 1, p)
	end
end end
props.dave, props.dirk = roofProps(false), roofProps(true)
local function roofBase(o, p) -- what Dave's and Dirk's roofs share: the stair hut, the radio tower, the parapet
	local base = CFrame.new(o + V(0, 0, -92))
	-- the stair hut with its door (act4_01645, the box on the corner)
	block(V(16, 12, 12), base * CFrame.new(-18, 6, -4), DAVE.wall, p, "Concrete").CanCollide = true
	block(V(17, 0.8, 13), base * CFrame.new(-18, 12.4, -4), DAVE.parapet, p, "Concrete")
	block(V(3.6, 7, 0.4), base * CFrame.new(-16, 3.5, 2.1), "5A4A3A", p, "Metal")
	-- the radio tower behind it all, red light on top
	local t = base * CFrame.new(-4, 0, -14)
	local H = 90
	for _, c in { V(-3, 0, -3), V(3, 0, -3), V(-3, 0, 3), V(3, 0, 3) } do
		local foot, top = t.Position + c, t.Position + c * 0.15 + V(0, H, 0)
		block(V(0.6, (top - foot).Magnitude, 0.6), CFrame.lookAt((foot + top) / 2, top) * CFrame.Angles(math.pi / 2, 0, 0), "2A2A30", p, "Metal")
	end
	for i = 1, 11 do
		local y, k = i * H / 12, 1 - i / 12 * 0.85
		block(V(6 * k + 0.6, 0.4, 0.4), t * CFrame.new(0, y, -3 * k), "2A2A30", p, "Metal")
		block(V(6 * k + 0.6, 0.4, 0.4), t * CFrame.new(0, y, 3 * k), "2A2A30", p, "Metal")
		block(V(0.4, 0.4, 6 * k + 0.6), t * CFrame.new(-3 * k, y, 0), "2A2A30", p, "Metal")
		block(V(0.4, 0.4, 6 * k + 0.6), t * CFrame.new(3 * k, y, 0), "2A2A30", p, "Metal")
	end
	neon(K.ball(2, t * CFrame.new(0, H + 1, 0), B.hex("FF2A1A"), nil, p), 30)
	-- the parapet that runs round the roof, low enough to fight over
	for _, s in { { V(230, 3, 2), V(0, 1.5, 114) }, { V(230, 3, 2), V(0, 1.5, -114) }, { V(2, 3, 230), V(114, 1.5, 0) }, { V(2, 3, 230), V(-114, 1.5, 0) } } do
		block(s[1], CFrame.new(o + s[2]), DAVE.parapet, p, "Concrete")
	end
	return base
end
local function daveRoof(o, p)
	local base = roofBase(o, p)
	-- the alchemiter: a white machine with the round pad, its scanner arm on a pole (act4_01737)
	local a = base * CFrame.new(10, 0, 2)
	block(V(16, 2.4, 14), a * CFrame.new(0, 1.2, 0), "F2F2F4", p).CanCollide = true
	cyl(1.2, 12, a * CFrame.new(-1, 3, 0), "FAFAFC", p)
	K.spirograph(a * CFrame.new(-1, 3.65, 0) * CFrame.Angles(math.pi / 2, 0, 0), 3.4, 2.2, 7, 0.18, B.hex("9A9AA6"), 0.2, p)
	cyl(16, 0.8, a * CFrame.new(6.5, 10, -5), "C8CACE", p, "Metal")
	block(V(2.6, 3.4, 3.4), a * CFrame.new(5, 16, -5) * CFrame.Angles(0, 0.6, 0), "F2F2F4", p)
	neon(block(V(1.4, 1.4, 0.3), a * CFrame.new(4, 15, -6.6), "A6FF45", p))
	-- the toilet Jade dropped through the roof (page 3336)
	local w = base * CFrame.new(28, 0, 14) * CFrame.Angles(0, 0.5, 0)
	block(V(3.6, 0.8, 3.6), w * CFrame.new(0, 0.4, 0), "F2F2F4", p)
	cyl(2, 2.6, w * CFrame.new(0, 1.8, 0.4), "FAFAFC", p)
	block(V(3, 3.6, 1.2), w * CFrame.new(0, 3, -1.4), "FAFAFC", p)
	block(V(3.2, 0.4, 3), w * CFrame.new(0, 3, 0.3), "EDEDF0", p)
end

--[[ Jade's island before entry (act 3, pages 2701, 2842-2845; act 5, pages 4889-4898): green hills rolling down to the sea,
the volcano, the frog temple's ruins in the grass, and Grandpa's white tower going up and up. Bright day. ]]
local JADE = { grass = "7EC42A", hill = "6AB024", bush = "3E9A1E", ruin = "5E6E62", tower = "F4F4F6", band = "E0E0E6" }
local function ruin(cf, rng, p) -- a weathered piece of the frog temple: a stub of column with a curl on top (page 2845)
	local h = rng:NextNumber(6, 11)
	local c = B.hex(JADE.ruin):Lerp(B.hex("3E4A40"), rng:NextNumber(0, 0.4))
	K.cyl(h, 2.2, cf * CFrame.new(0, h / 2, 0) * CFrame.Angles(rng:NextNumber(-0.12, 0.12), 0, rng:NextNumber(-0.12, 0.12)), c, "Slate", p, SOLID)
	if rng:NextNumber() < 0.5 then K.ball(3, cf * CFrame.new(0, h + 0.8, 0), c, "Slate", p)
	else
		for i = 0, 4 do K.ball(1.5, cf * CFrame.new(math.sin(i * 0.9) * 2, h + math.cos(i * 0.9) * 1.6 - 0.6, 0), c, "Slate", p) end
	end
end
function props.jade(cf, rng, p, out)
	local rel = cf.Position - out.center
	if rel.Z < -62 and math.abs(rel.X) < 44 then return end -- the tower's foot
	if rel.Magnitude > 80 then -- the hills
		local s = V(rng:NextNumber(18, 30), rng:NextNumber(8, 14), rng:NextNumber(16, 26))
		B.ellipsoid(s, B.hex(rng:NextNumber() < 0.5 and JADE.hill or JADE.grass), cf * CFrame.new(0, 0, 0) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), p).Material = Enum.Material.Grass
		for i = 1, rng:NextInteger(1, 3) do K.ball(rng:NextNumber(2.5, 4.5), cf * CFrame.new(rng:NextNumber(-6, 6), s.Y * 0.42, rng:NextNumber(-5, 5)), B.hex(JADE.bush), "Grass", p) end
		if rng:NextNumber() < 0.35 then ruin(cf * CFrame.new(rng:NextNumber(-4, 4), s.Y * 0.3, 0), rng, p) end
	elseif rng:NextNumber() < 0.5 then
		ruin(cf, rng, p)
	else -- bushes dotted over the grass
		for i = 1, rng:NextInteger(2, 4) do K.ball(rng:NextNumber(2, 4), cf * CFrame.new(rng:NextNumber(-4, 4), 0.8, rng:NextNumber(-4, 4)), B.hex(JADE.bush), "Grass", p) end
	end
end
local function jadeTower(o, p)
	-- Grandpa's tower (act5_02988, 02997): a stepped white base, a long banded spire, the globe on top
	local base = CFrame.new(o + V(0, 0, -100))
	B.ellipsoid(V(90, 22, 60), B.hex(JADE.grass), base * CFrame.new(0, -4, -6), p).Material = Enum.Material.Grass -- its hill
	local y = 0
	for i, t in { { 40, 22 }, { 32, 18 }, { 24, 16 }, { 16, 12 } } do
		local w, h = t[1], t[2]
		block(V(w, h, w * 0.8), base * CFrame.new(0, y + h / 2, 0), JADE.tower, p, "Concrete").CanCollide = i == 1
		block(V(w + 1, 0.8, w * 0.8 + 1), base * CFrame.new(0, y + h, 0), JADE.band, p, "Concrete")
		for k = -2, 2 do -- narrow windows up the front face
			block(V(w / 16, h * 0.5, 0.4), base * CFrame.new(k * w / 5.5, y + h / 2, w * 0.4), "A8C4DC", p, "Glass").Reflectance = 0.2
		end
		y += h
	end
	local h, d = 110, 9
	for i = 0, 10 do
		local k = 1 - i / 13
		cyl(h / 11, d * k, base * CFrame.new(0, y + (i + 0.5) * h / 11, 0), i % 2 == 0 and JADE.tower or JADE.band, p, "Concrete")
	end
	K.ball(22, base * CFrame.new(0, y + h + 10, 0), B.hex("FAFAFC"), "SmoothPlastic", p)
	for i = 0, 2 do -- the atom on the globe
		K.part(V(0.5, 10, 4), base * CFrame.new(0, y + h + 10, -10.9) * CFrame.Angles(0, 0, i * math.pi / 3), B.hex("9AA0AE"), nil, p)
	end
	block(V(1.6, 1.6, 7), base * CFrame.new(5.6, y + h - 8, 0), JADE.band, p) -- the little platform on the spire
end

--[[ Jane's yard before entry (act 6, page 6100, act6_04129): John's house, generations earlier, in autumn. Khaki grass,
the white picket fence, the trees turning, leaves raked into heaps. ]]
local AUTUMN = { "E8862A", "D8502A", "F2B23A", "B8642A" }
local function autumnTree(cf, rng, p)
	local h = rng:NextNumber(13, 19)
	cyl(h, 2.2, cf * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, 0, rng:NextNumber(-0.06, 0.06)), "B8783E", p, "Wood")
	for i = 1, 5 do
		local c = cf * CFrame.new(0, h - 3 + (i % 2), 0) * CFrame.Angles(0, i * 1.3 + rng:NextNumber(0, 0.5), rng:NextNumber(0.5, 0.95))
		local len = rng:NextNumber(5, 8)
		cyl(len, 0.8, c * CFrame.new(0, len / 2, 0), "B8783E", p, "Wood").CanCollide = false
		for k = 1, 3 do K.ball(rng:NextNumber(1.2, 2), c * CFrame.new(rng:NextNumber(-1, 1), len - k * 1.4, rng:NextNumber(-1, 1)), B.hex(AUTUMN[rng:NextInteger(1, #AUTUMN)]), nil, p) end
	end
end
function props.jane(cf, rng, p, out)
	local rel = cf.Position - out.center
	if rel.Z < -62 and math.abs(rel.X) < 50 then return end -- the house stands here
	if rel.Magnitude > 80 then -- the edge of the lot: a run of picket fence, a tree going orange behind it
		local g = CFrame.lookAt(cf.Position, out.center)
		for i = -5, 5 do
			block(V(0.9, 4.2, 0.3), g * CFrame.new(i * 1.5, 2.1, 0), "F4F4F6", p, "Wood")
			block(V(0.64, 0.64, 0.3), g * CFrame.new(i * 1.5, 4.2, 0) * CFrame.Angles(0, 0, math.pi / 4), "F4F4F6", p, "Wood")
		end
		for _, y in { 1.2, 3.2 } do block(V(16.5, 0.5, 0.25), g * CFrame.new(0, y, 0.28), "E4E4EA", p, "Wood") end
		if rng:NextNumber() < 0.7 then autumnTree(g * CFrame.new(rng:NextNumber(-5, 5), 0, 5), rng, p) end
	else -- leaves raked into a heap, and the ones the wind got
		for i = 1, rng:NextInteger(4, 7) do
			B.ellipsoid(V(rng:NextNumber(3, 6), rng:NextNumber(0.8, 1.8), rng:NextNumber(3, 6)), B.hex(AUTUMN[rng:NextInteger(1, #AUTUMN)]),
				cf * CFrame.new(rng:NextNumber(-2.5, 2.5), 0.2, rng:NextNumber(-2.5, 2.5)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), p)
		end
	end
end

--[[ Jake's island (act 6, pages 6119-6136): deep jungle over brown earth, green vines looping through everything,
pumpkins in the undergrowth, and Grandma's house of cracked grey stone with the jungle growing over it. ]]
local JAKE = { vine = "2E9A2A", leaf = { "1F5A1A", "2E7A22", "3C8A26" }, trunk = "4A3420", stone = "A2A2A8", dark = "2A2A30" }
local function pumpkin(cf, d, rng, p) -- orange mostly, now and then a yellow one (act6_04221)
	local c = B.hex(rng:NextNumber() < 0.75 and "F08A1A" or "F2D22A")
	local at = cf * CFrame.new(0, d * 0.34, 0) * CFrame.Angles(0, rng:NextNumber(0, 3), 0)
	B.ellipsoid(V(d, d * 0.7, d), c, at, p)
	for i = 0, 3 do B.ellipsoid(V(d * 0.22, d * 0.72, d * 1.03), c:Lerp(B.hex("8A3A0A"), 0.3), at * CFrame.Angles(0, i * math.pi / 4, 0), p) end -- the ribs
	K.cyl(d * 0.3, d * 0.14, at * CFrame.new(0, d * 0.42, 0) * CFrame.Angles(0, 0, 0.3), B.hex("2E6A1E"), nil, p)
end
local function vine(cf, len, rng, p) -- a vine looping over the ground
	local pos, a = cf.Position + V(0, 0.15, 0), rng:NextNumber(0, 6.3)
	for _ = 1, 9 do
		a += rng:NextNumber(-0.9, 0.9)
		local nxt = pos + V(math.cos(a), 0, math.sin(a)) * len / 9
		K.part(V(0.7, 0.3, len / 9 + 0.5), CFrame.lookAt((pos + nxt) / 2, nxt), JAKE.vine, "Grass", p)
		pos = nxt
	end
end
local function jungleTree(cf, rng, p)
	local h, d = rng:NextNumber(22, 34), rng:NextNumber(3.4, 5)
	local lean = CFrame.Angles(rng:NextNumber(-0.08, 0.08), 0, rng:NextNumber(-0.08, 0.08))
	K.cyl(h, d, cf * lean * CFrame.new(0, h / 2, 0), B.hex(JAKE.trunk), "Wood", p, SOLID)
	local top = cf * lean * CFrame.new(0, h, 0)
	for i = 1, 5 do
		K.ball(rng:NextNumber(9, 15), top * CFrame.new(rng:NextNumber(-6, 6), rng:NextNumber(-2, 3), rng:NextNumber(-6, 6)), B.hex(JAKE.leaf[rng:NextInteger(1, 3)]), "Grass", p)
	end
	for i = 1, rng:NextInteger(1, 3) do -- vines hanging out of the crown
		local l = rng:NextNumber(8, 16)
		K.cyl(l, 0.4, top * CFrame.new(rng:NextNumber(-6, 6), -l / 2 - 2, rng:NextNumber(-6, 6)), B.hex(JAKE.vine), "Grass", p)
	end
end
function props.jake(cf, rng, p, out)
	local rel = cf.Position - out.center
	if rel.Z < -64 and math.abs(rel.X) < 56 then return end -- the house stands here
	if rel.Magnitude > 80 then
		jungleTree(cf, rng, p)
		if rng:NextNumber() < 0.5 then jungleTree(cf * CFrame.new(rng:NextNumber(5, 8), 0, rng:NextNumber(-4, 4)), rng, p) end
	else -- a patch of pumpkins in the vines
		for i = 1, rng:NextInteger(2, 3) do vine(cf * CFrame.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3)), rng:NextNumber(12, 18), rng, p) end
		for i = 1, rng:NextInteger(2, 5) do pumpkin(cf * CFrame.new(rng:NextNumber(-5, 5), 0, rng:NextNumber(-5, 5)), rng:NextNumber(2.2, 4.2), rng, p) end
	end
end
local function jakeHouse(o, p)
	-- Grandma's house: long walls of grey stone, cracked all over, narrow arched windows, a gabled tower, vines down the front (act6_04216, 04240)
	local rng, base = Random.new(612), CFrame.new(o + V(0, 0, -98))
	local function arch(cf, w, h) -- a dark opening with a round top
		block(V(w, h, 0.5), cf, JAKE.dark, p)
		K.cyl(0.5, w, cf * CFrame.new(0, h / 2, 0) * CFrame.Angles(math.pi / 2, 0, 0), B.hex(JAKE.dark), nil, p)
	end
	local function wall(size, at)
		local b = block(size, at * CFrame.new(0, size.Y / 2, 0), JAKE.stone, p, "Slate")
		b.CanCollide = true
		block(V(size.X + 1, 1.4, size.Z + 1), at * CFrame.new(0, size.Y + 0.7, 0), "7A7A82", p, "Slate")
		for i = 1, math.floor(size.X / 9) do -- cracks across the front
			K.part(V(0.3, rng:NextNumber(4, size.Y * 0.6), 0.2), at * CFrame.new(rng:NextNumber(-size.X / 2 + 2, size.X / 2 - 2), rng:NextNumber(4, size.Y - 4), size.Z / 2 + 0.1) * CFrame.Angles(0, 0, rng:NextNumber(-0.6, 0.6)), JAKE.dark, nil, p)
		end
		return b
	end
	wall(V(60, 24, 26), base)
	wall(V(24, 16, 22), base * CFrame.new(40, 0, 4))
	for row = 0, 1 do
		for x = -26, 26, 7.5 do
			if math.abs(x) > 4 then arch(base * CFrame.new(x, 7 + row * 9, 13.1), 2, 4.6) end
		end
	end
	for x = 32, 48, 8 do arch(base * CFrame.new(x, 8, 15.1), 2, 4.6) end
	arch(base * CFrame.new(0, 5, 13.1), 6, 9) -- the door Jake comes out of
	-- the tower, gabled (act6_04240)
	local tw = base * CFrame.new(-22, 0, 4)
	wall(V(14, 42, 14), tw)
	for half = -1, 1, 2 do
		wedge(V(14, 8, 7), tw * CFrame.new(0, 46.4, half * 3.5) * CFrame.Angles(0, half == -1 and 0 or math.pi, 0), JAKE.stone, p)
	end
	arch(tw * CFrame.new(0, 30, 7.1), 2.4, 6)
	-- broken stone along the top, and the jungle coming down over it
	for i = 1, 6 do
		block(V(rng:NextNumber(3, 6), rng:NextNumber(2, 4), rng:NextNumber(3, 6)), base * CFrame.new(rng:NextNumber(-28, 28), 26.4, rng:NextNumber(-10, 10)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 3), rng:NextNumber(-0.3, 0.3)), "8A8A92", p, "Slate")
	end
	for i = 1, 12 do
		local l = rng:NextNumber(6, 18)
		K.part(V(rng:NextNumber(0.8, 1.6), l, 0.3), base * CFrame.new(rng:NextNumber(-29, 29), 25 - l / 2, 13.3), JAKE.vine, "Grass", p)
	end
	for i = 1, 5 do K.ball(rng:NextNumber(5, 9), base * CFrame.new(rng:NextNumber(-28, 28), 25.5, rng:NextNumber(-12, 12)), B.hex(JAKE.leaf[rng:NextInteger(1, 3)]), "Grass", p) end
end

--[[ Roxy's world (act 6, pages 6752-6754, act6_04849-04850): the carapacians' city, built up over centuries in the image of
the Lalonde house that still stands in the middle of it. White blocks of floors on stilts, blue water, a yellow sky. ]]
local ROXY = { wall = "E8E8EA", line = "BDBDC2", stilt = "8A8C94", water = "1E5AF0", cloak = "8E8E96" }
local function slabs(cf, w, d, h, p, solid) -- one of their buildings: floor on floor, a line between each
	block(V(w, h, d), cf * CFrame.new(0, h / 2, 0), ROXY.wall, p, "Concrete").CanCollide = solid
	for y = 2.6, h - 1, 2.6 do K.part(V(w + 0.2, 0.25, d + 0.2), cf * CFrame.new(0, y, 0), ROXY.line, nil, p) end
	block(V(w + 0.8, 0.6, d + 0.8), cf * CFrame.new(0, h + 0.3, 0), "D4D4D8", p, "Concrete").CanCollide = solid
end
local function carapacian(cf, p) -- one of the city's people, hooded in grey (act6_04850)
	B.ellipsoid(V(1.8, 3.6, 1.5), B.hex(ROXY.cloak), cf * CFrame.new(0, 1.8, 0), p)
	K.ball(1.5, cf * CFrame.new(0, 3.8, 0), B.hex(ROXY.cloak), "Fabric", p)
	K.ball(1, cf * CFrame.new(0, 3.7, -0.4), B.hex("F2F2F4"), nil, p)
end
function props.roxy(cf, rng, p, out)
	local rel = cf.Position - out.center
	if rel.Z < -64 and math.abs(rel.X) < 54 then return end -- the house stands here
	local g = CFrame.lookAt(cf.Position, out.center)
	if rel.Magnitude > 80 then
		local w, d = rng:NextNumber(14, 22), rng:NextNumber(12, 18)
		if rng:NextNumber() < 0.5 then
			slabs(g, w, d, rng:NextInteger(5, 11) * 2.6, p, true)
		else -- up on stilts, the way the house is
			local lift = rng:NextNumber(8, 13)
			for x = -1, 1, 2 do for z = -1, 1, 2 do cyl(lift, 1.2, g * CFrame.new(x * (w / 2 - 1.5), lift / 2, z * (d / 2 - 1.5)), ROXY.stilt, p, "Metal") end end
			slabs(g * CFrame.new(0, lift, 0), w, d, rng:NextInteger(3, 6) * 2.6, p, false)
		end
		if rng:NextNumber() < 0.6 then carapacian(g * CFrame.new(rng:NextNumber(-6, 6), 0, -d / 2 - 2), p) end
	elseif rng:NextNumber() < 0.6 then -- the water that runs between the blocks
		local pool = block(V(rng:NextNumber(8, 14), 0.2, rng:NextNumber(18, 28)), g * CFrame.new(0, 0.1, 0), ROXY.water, p, "Glass")
		pool.CanCollide, pool.Reflectance = false, 0.2
	else -- a low wall to duck behind
		block(V(rng:NextNumber(8, 12), 3, 2.6), g * CFrame.new(0, 1.5, 0), ROXY.wall, p, "Concrete")
		K.part(V(12.2, 0.25, 2.8), g * CFrame.new(0, 2.6, 0), ROXY.line, nil, p)
	end
end
local function roxyHouse(o, p)
	lalondeHouse(o, p)
	-- the city closes in behind it
	local rng = Random.new(6754)
	for i = 0, 6 do
		local x = -100 + i * 33
		slabs(CFrame.new(o + V(x, 0, -112 - rng:NextNumber(0, 2))), rng:NextNumber(20, 28), 6, rng:NextInteger(8, 18) * 2.6, p, true)
	end
end

--[[ Dirk's apartment (act 6, page 6752, act6_04840-04841): the same block as Dave's, generations on, on its column of
girders in the sea that covers everything. Seagulls instead of crows; one big AC unit by the radio tower. ]]
local function dirkRoof(o, p)
	local base = roofBase(o, p)
	local ac = base * CFrame.new(10, 0, -10)
	block(V(15, 7, 15), ac * CFrame.new(0, 3.5, 0), "B8B8BC", p, "Metal").CanCollide = true
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			cyl(0.4, 5.6, ac * CFrame.new(x * 3.6, 7.2, z * 3.6), "4A4C52", p, "Metal")
			K.part(V(0.3, 0.3, 5), ac * CFrame.new(x * 3.6, 7.45, z * 3.6) * CFrame.Angles(0, x * z * 0.6, 0), "8A8C92", "Metal", p)
		end
	end
	for i = -3, 3 do block(V(0.25, 5.6, 0.3), ac * CFrame.new(i * 2, 3.5, 7.6), "8A8C92", p, "Metal") end
	for i = 1, 4 do crow(ac * CFrame.new(-5 + i * 2.5, 7.4, 6) * CFrame.Angles(0, i, 0), 1, p, true) end
end

--[[ The alpha kids' Lands (act 6). Land of Crypts and Helium, Jane's (act6_05543-05545): a grey world at night, white bare
trees, obelisks, a winding pale path, and the skeletons of huge things lying in the dark. ]]
local LOCAH = { ground = "5A5A60", stone = "8A8A90", tree = "F4F4F6", bone = "2E5670" }
local function whiteTree(cf, h, rng, p) -- bare, white, branching all the way out
	K.cyl(h, 1.8, cf * CFrame.new(0, h / 2, 0), B.hex(LOCAH.tree), nil, p, SOLID)
	local function branch(at, len, depth)
		if depth == 0 then return end
		for i = 1, 3 do
			local c = at * CFrame.Angles(0, i * 2.1 + rng:NextNumber(-0.4, 0.4), rng:NextNumber(0.35, 0.8))
			K.part(V(0.25 * depth, len, 0.25 * depth), c * CFrame.new(0, len / 2, 0), LOCAH.tree, nil, p)
			branch(c * CFrame.new(0, len, 0), len * 0.62, depth - 1)
		end
	end
	branch(cf * CFrame.new(0, h, 0), h * 0.42, 3)
end
local function obelisk(cf, h, p)
	K.part(V(3, h, 3), cf * CFrame.new(0, h / 2, 0), LOCAH.stone, "Slate", p, SOLID)
	K.part(V(2.1, 2.1, 2.1), cf * CFrame.new(0, h + 0.4, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), LOCAH.stone, "Slate", p)
end
local function ribs(cf, n, s, p) -- a stretch of some huge thing's backbone and ribs, half sunk in the dust
	local c = B.hex(LOCAH.bone)
	for i = 0, n - 1 do
		local at = cf * CFrame.new(0, 0, (i - n / 2) * 2.4 * s)
		K.ball(1.4 * s, at * CFrame.new(0, 5 * s, 0), c, nil, p)
		for side = -1, 1, 2 do
			for k = 0, 4 do -- one rib, curving down from the spine
				local a = k / 4 * 1.5
				K.part(V(0.6 * s, 1.7 * s, 0.6 * s), at * CFrame.new(side * math.sin(a) * 4 * s, (5 - (1 - math.cos(a)) * 4.6) * s, 0) * CFrame.Angles(0, 0, side * a), c, nil, p)
			end
		end
	end
end
function props.crypts(cf, rng, p)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local pick = rng:NextNumber()
	if pick < 0.45 then
		whiteTree(g, rng:NextNumber(10, 15), rng, p)
	elseif pick < 0.7 then
		obelisk(g, rng:NextNumber(16, 30), p)
	elseif pick < 0.85 then -- a crypt's door in a mound of grey stone
		B.ellipsoid(V(16, 9, 14), B.hex("6A6A70"), g, p).Material = Enum.Material.Slate
		block(V(7, 7, 6), g * CFrame.new(0, 3.5, 5), LOCAH.stone, p, "Slate")
		block(V(3.6, 5, 0.4), g * CFrame.new(0, 2.5, 8.05), "141418", p)
	else
		ribs(g, rng:NextInteger(3, 5), rng:NextNumber(0.7, 1), p)
	end
end
local function locahSkeleton(o, p) -- the big one: a skull, a long neck and back, ribs, legs, lying across the far side (act6_05543)
	local c, base = B.hex(LOCAH.bone), CFrame.new(o + V(-10, 0, -96)) * CFrame.Angles(0, 0.25, 0)
	ribs(base, 7, 2.2, p)
	for i = 1, 10 do K.ball(3.2 - i * 0.12, base * CFrame.new(0, 11 + i * 1.6, -18 - i * 3.2), c, nil, p) end -- the neck
	local skull = base * CFrame.new(0, 27, -52) * CFrame.Angles(-0.3, 0, 0)
	K.part(V(8, 7, 14), skull, c, nil, p)
	K.part(V(6, 3, 10), skull * CFrame.new(0, -4, -3) * CFrame.Angles(0.3, 0, 0), c, nil, p) -- the jaw, hanging open
	for s = -1, 1, 2 do block(V(2, 2.4, 0.3), skull * CFrame.new(s * 2.4, 1.2, -7.1), "0A0A0E", p) end
	for _, z in { -10, 10 } do
		for s = -1, 1, 2 do K.part(V(2.4, 14, 2.4), base * CFrame.new(s * 7, 6, z) * CFrame.Angles(0, 0, s * 0.25), c, nil, p, SOLID) end
	end
	for i = 1, 8 do K.ball(2.4 - i * 0.2, base * CFrame.new(0, 10 - i * 1.1, 18 + i * 3.4), c, nil, p) end -- the tail
	obelisk(CFrame.new(o + V(42, 0, -100)), 46, p)
end

--[[ Land of Mounds and Xenon, Jake's (act6_05656-05658, 06205): green mounds stepped in terraces under purple-black cloud,
and rings of red standing stones. Xenon burns blue-white in the stones; standing by one sharpens you (the "rain" lights). ]]
local LOMAX = { grass = "1E5A1E", terrace = "2A6E24", stone = "8E1E16", xenon = "C8E0FF" }
local function terraces(cf, w, steps, p, solid)
	for i = 0, steps - 1 do
		local k = 1 - i / steps
		local c = cyl(1.6, w * k, cf * CFrame.new(0, 0.8 + i * 1.6, 0), i % 2 == 0 and LOMAX.terrace or LOMAX.grass, p, "Grass")
		c.CanCollide = solid and i < 2
	end
end
local function trilithon(cf, s, p) -- two red uprights and a lintel (act6_06205)
	for x = -1, 1, 2 do block(V(2.6, 9, 2.2) * s, cf * CFrame.new(x * 2.6 * s, 4.5 * s, 0), LOMAX.stone, p, "Rock") end
	block(V(8.4, 2, 2.6) * s, cf * CFrame.new(0, 10 * s, 0), LOMAX.stone, p, "Rock").CanCollide = false
end
function props.mounds(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local rel = cf.Position - out.center
	if rel.Magnitude > 80 then
		if rng:NextNumber() < 0.55 then terraces(g, rng:NextNumber(18, 28), rng:NextInteger(3, 5), p, true)
		else trilithon(g, rng:NextNumber(1, 1.3), p) end
	else -- a red stone with xenon burning in it
		block(V(3, 5, 2.4), g * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, 0, rng:NextNumber(-0.1, 0.1)), LOMAX.stone, p, "Rock")
		neon(K.ball(2, g * CFrame.new(0, 5.8, 0), B.hex(LOMAX.xenon), nil, p), 20)
		table.insert(out.lights, cf.Position + V(0, 1, 0))
	end
end
local function henge(o, p) -- the stone circle on the far side, a stepped mound rising behind it
	local c = CFrame.new(o + V(0, 0, -96))
	terraces(c * CFrame.new(0, 0, -14), 60, 7, p, true)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		trilithon(c * CFrame.new(math.cos(a) * 20, 0, math.sin(a) * 12 + 8) * CFrame.Angles(0, -a + math.pi / 2, 0), 1.4, p)
	end
	neon(K.ball(4, c * CFrame.new(0, 3, 8), B.hex(LOMAX.xenon), nil, p), 40)
end

--[[ Land of Tombs and Krypton, Dirk's (act6_05634-05635): a forest of black-green spires, every one a tomb with windows,
under a sky of green and orange lightning. The wind howls through the gaps (gusts). ]]
local LOTAK = { spire = "1A2E30", edge = "2A4448", window = "3CFF8A", slab = "22302E" }
local function spire(cf, w, h, p, lit)
	block(V(w, h, w), cf * CFrame.new(0, h / 2, 0), LOTAK.spire, p, "Slate")
	for i = 1, 3 do -- the point, in shrinking steps
		block(V(w * (1 - i * 0.24), w * 0.7, w * (1 - i * 0.24)), cf * CFrame.new(0, h + (i - 0.5) * w * 0.7, 0), LOTAK.edge, p, "Slate").CanCollide = false
	end
	if lit then
		for y = 6, h - 4, 7 do
			if (y // 7) % 2 == 0 then K.part(V(w * 0.6, 1.2, 0.3), cf * CFrame.new(0, y, -w / 2 - 0.1), LOTAK.window, "Neon", p, { CastShadow = false }) end
		end
	end
end
function props.tombs(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextInteger(0, 3) * math.pi / 2 + rng:NextNumber(-0.2, 0.2), 0)
	local rel = cf.Position - out.center
	if rel.Magnitude > 80 then
		spire(CFrame.lookAt(cf.Position, out.center), rng:NextNumber(9, 14), rng:NextNumber(28, 50), p, true)
	else -- a sarcophagus with krypton glowing in its seams
		block(V(5, 2.6, 10), g * CFrame.new(0, 1.3, 0), LOTAK.slab, p, "Slate")
		block(V(5.6, 0.8, 10.6), g * CFrame.new(0, 2.9, 0), LOTAK.edge, p, "Slate")
		K.part(V(5.7, 0.2, 10.7), g * CFrame.new(0, 2.45, 0), LOTAK.window, "Neon", p, { CastShadow = false })
	end
end
local function lotakSpires(o, p)
	local c = CFrame.new(o + V(0, 0, -100)) * CFrame.Angles(0, math.pi, 0) -- windows face the fight
	spire(c, 22, 90, p, true)
	for s = -1, 1, 2 do spire(c * CFrame.new(s * 26, 0, 6), 14, 58, p, true) end
end

--[[ The troll hives on Alternia (act 5 act 1). Hives are stacks of rounded grey blocks with little grid windows and
slanted red awnings (act5_02004). Front = -Z: every hive faces the fight. ]]
local function face(at, o) return CFrame.lookAt(at, V(o.X, at.Y, o.Z)) end
local function gridWindow(cf, s, color, p) -- the troll window: a little grid of lit panes
	for x = -1, 1 do
		for y = -1, 1 do neon(block(V(0.5 * s, 0.5 * s, 0.2), cf * CFrame.new(x * 0.62 * s, y * 0.62 * s, 0), color, p)) end
	end
end
local function pod(cf, w, h, body, p) -- one stack of a hive: a block with a round top, like a gravestone
	block(V(w, h, w * 0.8), cf * CFrame.new(0, h / 2, 0), body, p, "Slate").CanCollide = true
	B.part({ Shape = Enum.PartType.Cylinder, Size = V(w * 0.8, w, w), CFrame = cf * CFrame.new(0, h, 0) * CFrame.Angles(0, math.pi / 2, 0), Color = body, Material = "Slate", Parent = p })
end
local HIVE = { { 0, 0, 0, 10, 16 }, { -8, 0, 2, 8, 10 }, { 7, 0, 1, 7, 12 }, { -3, 16, 0, 7, 9 }, { 4, 12, -1, 6, 8 } }
local function trollHive(cf, s, body, win, awning, p) -- returns the top of the highest stack
	for i, q in HIVE do
		local at = cf * CFrame.new(q[1] * s, q[2] * s, q[3] * s)
		pod(at, q[4] * s, q[5] * s, body, p)
		local wy = q[5] * s * (i == 1 and 0.4 or 0.6)
		gridWindow(at * CFrame.new(0, wy, -q[4] * s * 0.4 - 0.1), s * (i == 1 and 1.3 or 0.9), win, p)
		if awning and i % 2 == 1 then -- a red slab propped over the window on one pole
			block(V(q[4] * s * 0.7, 0.3, q[4] * s * 0.5), at * CFrame.new(0, wy + 2.4 * s, -q[4] * s * 0.6) * CFrame.Angles(-0.25, 0, 0), awning, p)
			block(V(0.3, 2.6 * s, 0.3), at * CFrame.new(q[4] * s * 0.3, wy + 1.1 * s, -q[4] * s * 0.8), awning, p)
		end
	end
	return cf * CFrame.new(-3 * s, 25 * s + 3.5 * s, 0)
end
local function boulder(cf, rng, color, p)
	local s = rng:NextNumber(4, 9)
	B.ellipsoid(V(s * 1.4, s, s * 1.2), B.hex(color), cf * CFrame.new(0, s * 0.3, 0) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), p).Material = Enum.Material.Slate
end
-- A solid stand-in, put together by fn(m), that each player's client/Moons dresses as the real thing (and leaves as it is where meshes aren't allowed).
local function dressed(realm, piece, cf, h, p, fn)
	local m = Instance.new("Model")
	m.Name = "MoonPiece"
	fn(m)
	m.WorldPivot = cf
	m:SetAttribute("Realm", realm)
	m:SetAttribute("Piece", piece)
	m:SetAttribute("H", h)
	CollectionService:AddTag(m, "MoonPiece")
	m.Parent = p
	return m
end
local function smallHive(cf, s, body, win, awning, kind, rng, p) -- one of the neighbours
	dressed("alternia", kind .. rng:NextInteger(1, 3), cf, 28 * s, p, function(m) trollHive(cf, s, body, win, awning, m) end)
end
local function blocksLandmark(cf, out) -- a ring spot standing right in front of the far landmark
	local rel = cf.Position - out.center
	return rel.Z < -70 and math.abs(rel.X) < 45
end
local function hiveRing(body, win, awning, rock) -- props for a neighbourhood of hives: small hives out on the ring, rocks inside
	return function(cf, rng, p, out)
		if blocksLandmark(cf, out) then return end
		if (cf.Position - out.center).Magnitude > 80 then
			if rng:NextNumber() < 0.6 then smallHive(face(cf.Position, out.center), rng:NextNumber(0.5, 0.8), body, win, awning, "stack", rng, p)
			else boulder(cf, rng, rock, p) end
		else
			boulder(cf, rng, rock, p)
		end
	end
end
local function bareTree(cf, h, trunk, leaf, rng, p) -- an Alternian tree: a bent trunk, a few round heads of leaves
	K.cyl(h, 2, cf * CFrame.new(0, h / 2, 0) * CFrame.Angles(rng:NextNumber(-0.1, 0.1), 0, rng:NextNumber(-0.1, 0.1)), B.hex(trunk), "Wood", p, SOLID)
	if leaf then
		for k = 0, 2 do K.ball(h * (0.45 - k * 0.08), cf * CFrame.new(math.cos(k * 2.1) * 3, h * (0.95 + k * 0.1), math.sin(k * 2.1) * 3), B.hex(leaf):Lerp(B.hex(trunk), k * 0.2), "Grass", p) end
	end
end

-- Karkat: grey hives with red awnings on green ground under a purple sky (act5_02003, 02004), as it stood on Alternia: the hole and
-- the chalk drawings (act5_02059) came later, in his Land.
props.karkat = hiveRing("4A4A50", "FF7A1A", "8A0A0A", "3A3A40")
local function karkatHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	dressed("alternia", "hive_karkat", cf, 61, p, function(m) trollHive(cf, 2.3, "4A4A50", "FF7A1A", "8A0A0A", m) end)
end

-- Aradia: a hive topped with a windmill, alone on green hills under the stars (act5_02239); she digs ruins.
function props.aradia(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.55 then -- ruined columns, toppled and standing
		local h = rng:NextNumber(8, 18)
		K.column(g, h, 3, B.hex("8A8270"), p, true)
		if rng:NextNumber() < 0.4 then block(V(3, 3, 12), g * CFrame.new(0, 1.5, 7), "7A7262", p, "Slate") end
	else
		boulder(g, rng, "3A5A34", p)
	end
end
local function windmill(piece, cf, h, color, p) -- client/Moons keeps it turning
	dressed("alternia", piece, cf, h, p, function(m)
		for b = 0, 2 do block(V(4, h / 2, 0.8), cf * CFrame.Angles(0, 0, b * math.pi * 2 / 3) * CFrame.new(0, h / 4, 0), color, m, "Fabric") end
	end):SetAttribute("Turn", 0.5)
end
local function aradiaHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	dressed("alternia", "hive_aradia", cf, 64, p, function(m)
		for i = 0, 4 do block(V(44 - i * 6.4, 8.6, 40 - i * 6), cf * CFrame.new(0, 4.3 + i * 8.6, 0) * CFrame.Angles(0, 0.62, 0), i % 2 == 0 and "29292B" or "39393C", m, "Slate").CanCollide = true end
	end)
	windmill("mill_aradia", cf * CFrame.new(0, 64, -1.4), 28, "96600C", p)
	for i = -1, 1, 2 do K.column(cf * CFrame.new(i * 36, 0, 8), 14, 4, B.hex("8A8270"), p, true) end
end

-- Tavros: a windmill hive on the clifftop (act5_02116).
function props.tavros(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if blocksLandmark(cf, out) then return end
	boulder(g, rng, "4A5A1A", p)
end
local function tavrosHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	dressed("alternia", "hive_tavros", cf, 62, p, function(m)
		block(V(40, 14, 34), cf * CFrame.new(0, 7, 0), "39393C", m, "Slate").CanCollide = true
		block(V(16, 34, 14), cf * CFrame.new(-1, 31, 0), "29292B", m, "Slate").CanCollide = true
	end)
	windmill("mill_tavros", cf * CFrame.new(-2.4, 62, -1.6), 30, "1E90FF", p)
end

-- Sollux: the roof of his hivestem, with the torii (act5_02143), and the honey and bees from his room (act5_02147).
function props.sollux(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	if (cf.Position - out.center).Magnitude > 80 then
		smallHive(face(cf.Position, out.center), rng:NextNumber(0.5, 0.75), "4A4A50", "FF1E46", nil, "redstack", rng, p)
	else -- a puddle of honey with a comb in it
		local c = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
		cyl(0.3, rng:NextNumber(6, 10), c * CFrame.new(0, 0.15, 0), "E8A010", p, "Glass").Transparency = 0.2
		for i = 0, 2 do B.part({ Shape = Enum.PartType.Cylinder, Size = V(1.6, 2.4, 2.4), CFrame = c * CFrame.new(i * 2.1 - 2.1, 1.2, 0) * CFrame.Angles(0, math.pi / 2, 0), Color = "FFC020", Material = "SmoothPlastic", Parent = p }) end
	end
end
local function solluxHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	dressed("alternia", "torii", cf, 50, p, function(m)
		for s = -1, 1, 2 do block(V(8, 40, 8), cf * CFrame.new(s * 19, 20, 0), "237A08", m).CanCollide = true end
		block(V(66, 7, 10), cf * CFrame.new(0, 42, 0), "2E9A0A", m)
	end)
	for s = -1, 1, 2 do smallHive(face((cf * CFrame.new(s * 42, 0, 4)).Position, o), 0.9, "4A4A50", "FF1E46", nil, "redstack", Random.new(s + 5), p) end
	cyl(0.4, 30, cf * CFrame.new(0, 0.2, -6), "E8A010", p, "Glass").Transparency = 0.2
	for i = 1, 18 do neon(K.ball(0.7, cf * CFrame.new(math.sin(i * 2.3) * 14, 10 + i * 2.6, -10 + math.cos(i * 1.7) * 8), B.hex("FFD800"), nil, p)) end
end

-- Nepeta: inside her cave, lit by torches, at the shipping wall (act5_02155-02156).
function props.nepeta(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local pick = rng:NextNumber()
	if pick < 0.45 then -- a spike of red rock
		local h = rng:NextNumber(10, 22)
		dressed("alternia", "redcrag", g, h, p, function(m) K.part(V(h * 0.6, h, h * 0.6), g * CFrame.new(0, h / 2 - 1, 0), B.hex("6A1E1E"), "Rock", m, SOLID) end)
	elseif pick < 0.7 then -- a torch
		K.cyl(7, 0.6, g * CFrame.new(0, 3.5, 0), B.hex("3A2010"), "Wood", p)
		neon(K.ball(1.4, g * CFrame.new(0, 7.4, 0), B.hex("FF8A20"), nil, p), 22)
	else -- bones from a hunt
		for i = 0, 3 do K.part(V(0.5, 0.5, 3.6), g * CFrame.new(i * 0.9 - 1.4, 0.3, 0) * CFrame.Angles(0, i * 0.8, 0), B.hex("E8E0D0"), nil, p) end
	end
end
local function nepetaCave(o, p)
	local cf = face(o + V(0, 0, -98), o)
	dressed("alternia", "comics", cf, 47, p, function(m) -- the wall with her shipping chart
		block(V(56, 24, 22), cf * CFrame.new(0, 12, 10), "6E1C1C", m, "Rock").CanCollide = true
		block(V(30, 20, 18), cf * CFrame.new(-3, 32, 12), "6E1C1C", m, "Rock")
	end)
	for s = -1, 1, 2 do
		K.cyl(10, 0.8, cf * CFrame.new(s * 31, 5, -8), B.hex("3A2010"), "Wood", p)
		neon(K.ball(1.8, cf * CFrame.new(s * 31, 10.6, -8), B.hex("FF8A20"), nil, p), 30)
	end
end

-- Kanaya: a pale hive in the oasis she planted, with her topiary (page 4223); the cocoon hangs beside it (act5_02329, 03591).
function props.kanaya(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if blocksLandmark(cf, out) then return end
	local ball, h = rng:NextNumber() < 0.5, rng:NextNumber(10, 18)
	dressed("alternia", ball and "topiary" or "hedge", g, h, p, function(m)
		K.cyl(h, h * 0.3, g * CFrame.new(0, h / 2, 0), B.hex("3C9222"), "Grass", m, SOLID)
	end)
end
local function kanayaHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	dressed("alternia", "hive_kanaya", cf, 53, p, function(m) trollHive(cf, 1.9, "C8C8C0", "008141", nil, m) end)
	block(V(1, 22, 1), cf * CFrame.new(22, 11, -4), "3A3A3A", p, "Metal")
	block(V(10, 1, 1), cf * CFrame.new(18, 22, -4), "3A3A3A", p, "Metal")
	B.ellipsoid(V(6, 12, 6), B.hex("B8306A"), cf * CFrame.new(14, 14, -4), p) -- the cocoon
	neon(block(V(3, 0.5, 2), cf * CFrame.new(14, 13, -6.9), "A6FF45", p), 14)
end

-- Terezi: a treehive in a blue forest under pink leaves; scalemates hang on ropes from the branches (act6_04758-04760).
function props.terezi(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local h = rng:NextNumber(18, 30)
	dressed("alternia", "bluetree", g, h * 1.3, p, function(m)
		K.cyl(h, 3, g * CFrame.new(0, h / 2, 0), B.hex("5050D0"), "Wood", m, SOLID)
		for k = 0, 2 do K.ball(h * (0.5 - k * 0.08), g * CFrame.new(math.cos(k * 2.1) * 4, h * (0.92 + k * 0.1), math.sin(k * 2.1) * 4), B.hex(k == 0 and "C850D8" or "7A40C8"), "Grass", m).CastShadow = false end
	end)
	if rng:NextNumber() < 0.5 then -- a scalemate on a rope
		block(V(0.15, 8, 0.15), g * CFrame.new(3, h - 6, 0), "C8C8A0", p)
		K.ball(1.6, g * CFrame.new(3, h - 10.5, 0), B.hex(({ "E02020", "20A040", "3060E0" })[rng:NextInteger(1, 3)]), nil, p)
	end
end
local function tereziTree(o, p)
	local cf = face(o + V(0, 0, -100), o)
	dressed("alternia", "hive_terezi", cf, 122, p, function(m)
		K.cyl(70, 16, cf * CFrame.new(0, 35, 0), B.hex("5858E0"), "Wood", m, SOLID)
		for k = 1, 4 do -- branches with hive pods riding them
			local a = k * 1.6
			local b = cf * CFrame.new(0, 26 + k * 10, 0) * CFrame.Angles(0, a, 0.9)
			K.part(V(4, 30, 4), b * CFrame.new(0, 15, 0), B.hex("5858E0"), "Wood", m)
			local at = cf * CFrame.new(math.cos(a) * 16, 20 + k * 11, -math.abs(math.sin(a)) * 10 - 6)
			pod(at, 12 - k, 8, "3C3C40", m)
			gridWindow(at * CFrame.new(0, 4, -(12 - k) * 0.4 - 0.1), 1.2, "FFE020", m)
		end
		for k = 0, 2 do K.ball(46 - k * 6, cf * CFrame.new(math.cos(k * 2) * 14, 78 + k * 6, math.sin(k * 2) * 10), B.hex(k == 1 and "7A40C8" or "C850D8"), "Grass", m).CastShadow = false end
	end)
	K.cyl(3, 0.6, cf * CFrame.new(10, 1.5, -16), B.hex("1A1A1A"), "Metal", p) -- her telescope
	K.part(V(0.9, 0.9, 5), cf * CFrame.new(10, 3.4, -16) * CFrame.Angles(0.5, 0, 0), B.hex("1A1A1A"), "Metal", p)
end

-- Vriska: a black castle on a pillar of ochre rock, over the canyon (act5_02205-02209).
function props.vriska(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local h = rng:NextNumber(11, 20)
	if blocksLandmark(cf, out) then return end
	dressed("alternia", "crag", g, h, p, function(m) K.part(V(h * 0.6, h, h * 0.6), g * CFrame.new(0, h / 2 - 1, 0), B.hex("74490F"), "Rock", m, SOLID) end)
	if rng:NextNumber() < 0.35 then -- a web strung to the next rock
		for i = 0, 3 do block(V(0.12, 0.12, 14), g * CFrame.new(0, h * 0.6, -7) * CFrame.Angles(0, 0, i * math.pi / 4) * CFrame.new(0, 1.2, 0), "E8E8E8", p) end
	end
end
local function castle(cf, win, m) -- hers and Equius's, across the canyon from each other
	for i = 0, 3 do block(V(36 - i * 7, 14, 24 - i * 4), cf * CFrame.new(0, 7 + i * 14, 0), "1E1E22", m, "Slate").CanCollide = true end
	for s = -1, 1, 2 do block(V(5, 44, 5), cf * CFrame.new(s * 19, 22, -2), "1E1E22", m, "Slate") end
	for i = 0, 2 do gridWindow(cf * CFrame.new(0, 7 + i * 14, -12.6 + i * 2), 1.2, win, m) end
end
local function vriskaHive(o, p)
	local cf = face(o + V(0, 0, -98), o)
	dressed("alternia", "hive_vriska", cf, 64, p, function(m) castle(cf, "3A5AD8", m) end)
end

-- Equius: a hive on a cliff over the chasm, broken robots everywhere (act5_02233).
function props.equius(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.5 then -- a robot, smashed
		block(V(3.4, 4.4, 2.6), g * CFrame.new(0, 2.2, 0) * CFrame.Angles(0, 0, rng:NextNumber(-0.6, 0.6)), "7A8088", p, "Metal")
		K.ball(2.6, g * CFrame.new(rng:NextNumber(-3, 3), 1.3, 2.5), B.hex("8A9098"), "Metal", p)
		neon(block(V(1.6, 0.4, 0.2), g * CFrame.new(0, 3.4, -1.35), "000056", p))
	else
		boulder(g, rng, "6A4A2A", p)
	end
end
local function equiusHive(o, p)
	local cf = face(o + V(0, 0, -97), o)
	dressed("alternia", "hive_equius", cf, 66, p, function(m) castle(cf, "4060FF", m) end)
	for s = -1, 1, 2 do -- a pair of big robots standing guard, broken
		local at = cf * CFrame.new(s * 26, 0, -6)
		block(V(5, 9, 4), at * CFrame.new(0, 4.5, 0), "7A8088", p, "Metal")
		K.ball(4.6, at * CFrame.new(0, 11.2, 0), B.hex("8A9098"), "Metal", p)
		neon(block(V(3, 0.6, 0.2), at * CFrame.new(0, 11.4, -2.3), "000056", p))
		block(V(1.6, 7, 1.6), at * CFrame.new(s * 3.4, 4, 0) * CFrame.Angles(0, 0, s * 0.5), "7A8088", p, "Metal")
	end
end

-- Gamzee: a hive by the shore under a purple sky; his lusus, the white sea goat, came up on the beach (act5_02019, 02089).
function props.gamzee(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if (cf.Position - out.center).Magnitude > 80 then -- dunes: his hive stands alone on the shore (act5_02019)
		B.ellipsoid(V(rng:NextNumber(16, 30), rng:NextNumber(5, 10), rng:NextNumber(12, 20)), B.hex("4E3E08"), g, p).Material = Enum.Material.Sand
	else -- bottles of soda, half buried in the sand
		for i = 0, rng:NextInteger(1, 3) do
			K.cyl(2.6, 1, g * CFrame.new(i * 1.4, 1.1, 0) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), 0, rng:NextNumber(-0.4, 0.4)), B.hex(({ "C02040", "E08020", "8040C0" })[i % 3 + 1]), "Glass", p)
		end
	end
end
local function gamzeeHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	dressed("alternia", "hive_gamzee", cf, 78, p, function(m) trollHive(cf, 1.9, "3E3E44", "D8D23C", nil, m) end)
	local goat = cf * CFrame.new(-30, 0, 4) * CFrame.Angles(0, 0.6, 0) -- the sea goat, lying on the sand
	B.ellipsoid(V(10, 6, 22), B.hex("F0F0F0"), goat * CFrame.new(0, 3, 0), p)
	B.ellipsoid(V(5, 5, 7), B.hex("F0F0F0"), goat * CFrame.new(0, 3, -13), p)
	for s = -1, 1, 2 do K.part(V(1, 1, 6), goat * CFrame.new(s * 2, 6, -13) * CFrame.Angles(0.9, s * 0.4, 0), B.hex("D8C8A0"), nil, p) end
end

-- Eridan: a wrecked pirate ship on a sand island, black rocks, storm and purple lightning (act5_02436).
function props.eridan(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.65 then
		local s = rng:NextNumber(4, 9)
		dressed("alternia", "rock", g, s * 1.5, p, function(m)
			K.part(V(s, s * 1.4, s), g * CFrame.new(0, s * 0.4, 0) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 3), rng:NextNumber(-0.4, 0.4)), B.hex("1E1E24"), "Basalt", m, SOLID)
		end)
	else -- a plank off the wreck
		block(V(1.4, 0.5, rng:NextNumber(6, 10)), g * CFrame.new(0, 0.3, 0), "1E8A8A", p, "Wood")
	end
end
local function eridanWreck(o, page)
	local S = 1.7 -- the ship fills the panel
	local cf = face(o + V(0, 0, -98), o)
	dressed("alternia", "ship", cf, 58, page, function(p)
	local function at(x, y, z) return cf * CFrame.new(x * S, y * S, z * S) end
	local teal = "1E8A8A"
	block(V(50, 14, 16) * S, at(0, 7, 0), teal, p, "Wood").CanCollide = true -- the hull
	block(V(14, 10, 12) * S, at(-28, 11, 0) * CFrame.Angles(0, 0, 0.3), teal, p, "Wood") -- the bow, broken off
	block(V(16, 14, 14) * S, at(10, 21, 0), "28A0A0", p, "Wood") -- the castle
	block(V(10, 8, 12) * S, at(12, 32, 0), "28A0A0", p, "Wood")
	for i, x in { -12, 4, 20 } do
		block(V(1.4, 34 - i * 4, 1.4) * S, at(x, 30 - i * 2, 0) * CFrame.Angles(0, 0, (i - 2) * 0.12), "16605E", p, "Wood")
	end
	for i = 0, 5 do neon(cyl(0.3, 2 * S, at(-20 + i * 7, 9, -8.1) * CFrame.Angles(0, math.pi / 2, 0), "D040D0", p), i == 2 and 14 or nil) end
	end)
	for i = 1, 5 do
		local r = cf * CFrame.new(-34 + i * 12, 0, -13 - i % 2 * 4) * CFrame.Angles(0, i, 0)
		dressed("alternia", "rock", r, 6 + i % 3 * 3, page, function(m) K.part(V(8, 12, 8), r * CFrame.new(0, 3, 0) * CFrame.Angles(0.4, 0, 0.3), B.hex("1E1E24"), "Basalt", m, SOLID) end)
	end
end

-- Feferi: a castle hive spiralling up from a bed of coral under the sea (act5_02435).
function props.feferi(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.6 then -- coral, branching
		local c = B.hex(({ "E04A8A", "FF7AB8", "C02060" })[rng:NextInteger(1, 3)])
		local h = rng:NextNumber(5, 10)
		dressed("alternia", "coral", g, h * 1.5, p, function(m)
			K.cyl(h, 1.2, g * CFrame.new(0, h / 2, 0), c, nil, m)
			for i = 1, 4 do K.cyl(h * 0.6, 0.8, g * CFrame.new(0, h * 0.5, 0) * CFrame.Angles(0, i * 1.6, 0.6) * CFrame.new(0, h * 0.3, 0), c, nil, m) end
		end)
	else -- weed swaying up
		for i = 0, 2 do K.part(V(0.6, rng:NextNumber(10, 18), 0.6), g * CFrame.new(i - 1, 6, 0) * CFrame.Angles(0, 0, (i - 1) * 0.15), B.hex("2A8A4A"), nil, p) end
	end
end
local function feferiCastle(o, p)
	local cf = face(o + V(0, 0, -98), o)
	dressed("alternia", "hive_feferi", cf, 78, p, function(m)
		for k = 0, 9 do -- the spiral: shrinking rings, each turned a little
			local d = 52 - k * 4.4
			cyl(6, d, cf * CFrame.new(0, 3 + k * 6, 0) * CFrame.Angles(0, k * 0.5, 0), k % 2 == 0 and "2A3048" or "343A56", m, "Slate").CanCollide = k < 3
			if k % 2 == 1 then gridWindow(cf * CFrame.new(0, 3 + k * 6, -d / 2 - 0.1), 0.8, "FF4FB0", m) end
		end
		block(V(2, 18, 2), cf * CFrame.new(0, 70, 0), "2A3048", m, "Slate")
	end)
end

--[[ The Veil (act 4): the belt of meteors between the Lands and Derse, with the labs built into them. This one has the lab on it (act4_01767,
01768); its cloning machinery stands about on the surface (Kanaya: it is scattered all over the Veil, page 5206). client/Veil draws it. ]]
local function glassTube(cf, h, d, p) -- the glass of a tank stays glass: only the metal round it is dressed
	local g = cyl(h, d, cf * CFrame.new(0, h / 2, 0), "C8D8D8", p, "Glass")
	g.Transparency, g.CanCollide = 0.72, true
	return g
end
local function tank(cf, h, what, p) -- a ribbed column coming down into glass, with something growing in it (act4_01771, 01889)
	local r = h * 0.15
	dressed("veil", "tank", cf, h, p, function(m)
		cyl(h * 0.1, r * 2.3, cf * CFrame.new(0, h * 0.05, 0), "6A6A6E", m, "Metal").CanCollide = true
		cyl(h * 0.4, r * 1.8, cf * CFrame.new(0, h * 0.8, 0), "6A6A6E", m, "Metal")
	end)
	glassTube(cf * CFrame.new(0, h * 0.1, 0), h * 0.52, r * 1.9, p)
	if what == "slime" then
		neon(cyl(h * 0.4, r * 1.7, cf * CFrame.new(0, h * 0.3, 0), "18A018", p), 22)
	else
		K.piece(what, h * 0.05, what == "knight" and B.hex("1C1C20") or B.hex("D0D0D4"), cf * CFrame.new(0, h * 0.13, 0) * CFrame.Angles(0, 0.7, 0.12), p)
	end
end
local function jar(cf, h, white, p) -- a carapacian, not finished yet
	dressed("veil", "jar", cf, h, p, function(m)
		cyl(h * 0.1, h * 0.6, cf * CFrame.new(0, h * 0.05, 0), "6A6A6E", m, "Metal")
		cyl(h * 0.16, h * 0.56, cf * CFrame.new(0, h * 0.92, 0), "6A6A6E", m, "Metal")
	end)
	glassTube(cf * CFrame.new(0, h * 0.08, 0), h * 0.78, h * 0.58, p)
	K.piece("pawn", h * 0.12, white and B.hex("C8C8CC") or B.hex("1C1C20"), cf * CFrame.new(0, h * 0.1, 0), p)
end
function props.veil(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local far = (cf.Position - out.center).Magnitude > 80
	local g, pick = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0), rng:NextNumber()
	if pick < 0.4 then -- a slab of something built, sunk at an angle
		local h = rng:NextNumber(7, 13)
		dressed("veil", "slab", g, h, p, function(m) block(V(h * 1.7, h, h * 0.9), g * CFrame.new(0, h * 0.42, 0) * CFrame.Angles(0, 0, 0.2), "9A9A9E", m, "Concrete").CanCollide = true end)
	elseif pick < 0.62 and far then tank(g, rng:NextNumber(26, 34), ({ "knight", "bishop", "slime", "slime" })[rng:NextInteger(1, 4)], p)
	elseif pick < 0.76 and far then
		local at, h = face(cf.Position, out.center), rng:NextNumber(12, 16)
		dressed("veil", "terminal", at, h, p, function(m) block(V(h, h * 0.9, h * 0.3), at * CFrame.new(0, h * 0.45, 0), "8A8A8E", m, "Metal").CanCollide = true end)
	else for i = 0, rng:NextInteger(1, 3) do jar(g * CFrame.new(math.cos(i * 2.1) * 4.6, 0, math.sin(i * 2.1) * 4.6), rng:NextNumber(6, 8), rng:NextNumber() < 0.5, p) end end
end
local function veilLab(o, p)
	local cf = face(o + V(0, 0, -98), o)
	dressed("veil", "lab", cf, 58, p, function(m)
		block(V(50, 20, 24), cf * CFrame.new(0, 10, 0), "9A9A9E", m, "Concrete").CanCollide = true
		block(V(26, 24, 20), cf * CFrame.new(3, 32, 0), "B4B4B8", m, "Concrete")
		block(V(14, 12, 12), cf * CFrame.new(-8, 50, 2), "B4B4B8", m, "Concrete")
	end)
	for s = -1, 1, 2 do
		tank(cf * CFrame.new(s * 38, 0, -6), 40, s == 1 and "knight" or "bishop", p)
		jar(cf * CFrame.new(s * 27, 0, -18), 8, s == 1, p)
		local pad = cf * CFrame.new(s * 15, 0, -24) -- transportalizers
		dressed("veil", "pad", pad, 1.2, p, function(m) cyl(1.2, 11, pad * CFrame.new(0, 0.6, 0), "5A5A5E", m, "Metal") end)
	end
end

--[[ The troll Lands (act 5 act 1). Each troll's hive came into the Medium with them, so it stands in its Land as the
landmark. Kanaya's and Eridan's Lands are never named or shown in the comic, so they aren't built. ]]

-- Pulse and Haze, Karkat's (act5_02059): red ground, black jagged rock, purple haze.
function props.pulse(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local h = rng:NextNumber(6, 18)
	for i = 0, 2 do K.part(V(3, h * (1 - i * 0.25), 3), g * CFrame.new(i * 2 - 2, h * (1 - i * 0.25) / 2 - 1, 0) * CFrame.Angles(0, 0, (i - 1) * 0.35), B.hex("140A0E"), "Slate", p, i == 0 and SOLID or nil) end
	if rng:NextNumber() < 0.4 then neon(cyl(0.2, rng:NextNumber(5, 9), g * CFrame.new(5, 0.1, 0), "E01020", p), 12) end -- a vein, pulsing
end
local function pulseHive(o, p)
	karkatHive(o, p)
	local cf = face(o + V(0, 0, -95), o)
	block(V(8, 9, 0.6), cf * CFrame.new(-2, 44, -3.4) * CFrame.Angles(0, 0, 0.3), "0A0A0E", p) -- the hole blown in it
	local chalk = { "008282", "FFFFFF", "FF4040", "40C040", "FFD800" }
	for i = 1, 14 do -- Terezi's drawings
		neon(block(V(0.4, 2 + i % 3, 0.2), cf * CFrame.new(5 - i * 1.9, 3 + (i * 7 % 6), -13.3) * CFrame.Angles(0, 0, i * 1.7), chalk[i % #chalk + 1], p))
	end
	for i = 1, 6 do neon(block(V(1.2, 0.2, 30), CFrame.new(o + V(-40 + i * 12, 0.1, -60)) * CFrame.Angles(0, i * 0.4, 0), "C80A1A", p), 16) end
end

-- Quartz and Melody, Aradia's (act5_02189): her chunk of field and broken hive among giant jagged quartz.
local function quartz(cf, h, w, p, color)
	K.part(V(w, h, w), cf * CFrame.new(0, h / 2 - 1, 0) * CFrame.Angles(0, math.pi / 4, 0), B.hex(color or "BCE6F8"), "Glass", p, { CanCollide = true, Transparency = 0.15 })
	K.part(V(w * 0.7, w * 0.7, w * 0.7), cf * CFrame.new(0, h - 1, 0) * CFrame.Angles(math.pi / 4, math.pi / 4, 0), B.hex(color or "BCE6F8"), "Glass", p, { Transparency = 0.15 })
end
function props.quartz(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	for i = 0, rng:NextInteger(1, 3) do
		quartz(g * CFrame.new(i * 3 - 3, 0, (i % 2) * 2) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.3, 0.3)), rng:NextNumber(6, 20) * (1 - i * 0.2), rng:NextNumber(2.4, 4), p, i == 0 and "D8F2FF" or nil)
	end
end
local function quartzHive(o, p)
	aradiaHive(o, p)
	for s = -1, 1, 2 do
		for k = 0, 2 do quartz(CFrame.new(o + V(s * (48 + k * 12), 0, -100 + k * 8)) * CFrame.Angles(0, 0, s * (0.2 + k * 0.1)), 60 - k * 14, 10 - k * 2, p) end
	end
end

-- Caves and Silence, Equius's (act5_02277, 02283): a dark blue bed of rock full of cave mouths; stone stairs, and water
-- falling in glowing threads.
function props.caves(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = CFrame.lookAt(cf.Position, V(out.center.X, cf.Position.Y, out.center.Z))
	if (cf.Position - out.center).Magnitude > 80 and rng:NextNumber() < 0.6 then -- a cave mouth in a hump of rock
		B.ellipsoid(V(22, 16, 14), B.hex("123048"), g * CFrame.new(0, 2, 3), p).Material = Enum.Material.Slate
		B.ellipsoid(V(7, 9, 4), B.hex("02060A"), g * CFrame.new(0, 3, -3.4), p)
	elseif rng:NextNumber() < 0.5 then -- falling water
		local h = rng:NextNumber(16, 28)
		neon(block(V(1.4, h, 1.4), g * CFrame.new(0, h / 2, 0), "40E0F0", p), 14).Transparency = 0.3
		neon(cyl(0.2, 5, g * CFrame.new(0, 0.1, 0), "40E0F0", p)).Transparency = 0.4
	else
		boulder(g, rng, "1A3A54", p)
	end
end
local function cavesHive(o, p)
	equiusHive(o, p)
	local cf = face(o + V(0, 0, -97), o)
	for k = 0, 7 do block(V(14, 1.2, 3), cf * CFrame.new(-30, 0.6 + k * 1.2, -k * 3) , "2A4A64", p, "Slate") end -- the stair up the rock
	for s = -1, 1, 2 do neon(block(V(2, 60, 2), cf * CFrame.new(s * 40, 30, 10), "40E0F0", p), 30).Transparency = 0.3 end
end

-- Sand and Zephyr, Tavros's (act5_02348-02349): his hive on its patch of grass in red sand, under a swirling yellow sky.
function props.sand(cf, rng, p, out)
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	B.ellipsoid(V(rng:NextNumber(14, 26), rng:NextNumber(4, 9), rng:NextNumber(10, 18)), B.hex(rng:NextNumber() < 0.5 and "D0561E" or "E8902A"), g, p).Material = Enum.Material.Sand
end
local function sandHive(o, p)
	cyl(1, 70, CFrame.new(o + V(0, 0.4, -95)), "2A5A1E", p, "Grass")
	tavrosHive(o, p)
end

-- Maps and Treasure, Vriska's (act5_02372, 02515): islands of pink rock topped with green in a sunset sea; treasure.
function props.maps(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local pick = rng:NextNumber()
	if pick < 0.35 then -- a treasure chest, spilling boonbucks
		block(V(5, 3, 3.4), g * CFrame.new(0, 1.5, 0), "7A4A1E", p, "Wood").CanCollide = true
		block(V(5.2, 1.4, 3.6), g * CFrame.new(0, 3.4, -0.6) * CFrame.Angles(-0.6, 0, 0), "8A5A26", p, "Wood")
		neon(block(V(4, 0.6, 2.6), g * CFrame.new(0, 3.1, 0), "FFD040", p), 10)
	elseif pick < 0.7 then -- a pink rock with green on top
		local h = rng:NextNumber(6, 14)
		K.cyl(h, rng:NextNumber(6, 10), g * CFrame.new(0, h / 2, 0), B.hex("C04A8A"), "Rock", p, SOLID)
		K.ball(rng:NextNumber(8, 12), g * CFrame.new(0, h, 0), B.hex("4A8A2A"), "Grass", p)
	else
		bareTree(g, rng:NextNumber(14, 20), "6A4A2A", "5AA02A", rng, p)
	end
end
local function mapsHive(o, p)
	local cf = face(o + V(0, 0, -98), o)
	cyl(10, 60, cf * CFrame.new(0, 3, 4), "C04A8A", p, "Rock").CanCollide = true
	K.ball(50, cf * CFrame.new(0, 4, 4), B.hex("4A8A2A"), "Grass", p)
	vriskaHive(o + V(0, 10, 0), p)
end

-- Dew and Glass, Feferi's (act5_02465): her castle stands inside a huge glass bowl on curly green grass.
function props.dew(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.6 then -- a curl of grass
		local c = B.hex(({ "6ADA3A", "E0A030", "40B0E0" })[rng:NextInteger(1, 3)])
		for k = 0, 6 do K.part(V(0.8, 2.6, 0.8), g * CFrame.new(0, 1 + k * 1.6, 0) * CFrame.Angles(0, 0, k * 0.5) * CFrame.new(k * 0.4, 0, 0), c, nil, p) end
	else -- a dewdrop the size of a boulder
		K.ball(rng:NextNumber(4, 8), g * CFrame.new(0, 3, 0), B.hex("C8F0FF"), "Glass", p, { Transparency = 0.4, CanCollide = true })
	end
end
local function dewBowl(o, p)
	feferiCastle(o, p)
	local c = face(o + V(0, 0, -98), o)
	K.ball(96, c * CFrame.new(0, 36, 0), B.hex("E0F8FF"), nil, p, { Transparency = 0.82, CastShadow = false }) -- plastic, not Glass: Glass renders this dark
	cyl(46, 92, c * CFrame.new(0, 20, 0), "5AB8F0", p).Transparency = 0.6 -- the water in it
end

-- Tents and Mirth, Gamzee's (act5_02472): a striped platform, floating circus balls, tents and blue lamps below.
local function circusBall(cf, d, p)
	K.ball(d, cf, B.hex("E8601A"), nil, p)
	neon(block(V(d * 0.3, d * 0.3, 0.2), cf * CFrame.new(0, 0, -d / 2), "FFE040", p))
end
local function tent(cf, h, color, p)
	for k = 0, 3 do cyl(h / 4, h * (0.8 - k * 0.2), cf * CFrame.new(0, h / 8 + k * h / 4, 0), k % 2 == 0 and color or "E8E0F0", p, "Fabric").CanCollide = k == 0 end
end
function props.tents(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local pick = rng:NextNumber()
	if pick < 0.4 then tent(g, rng:NextNumber(10, 18), ({ "4A2A9A", "2A4AC0", "8A2A9A" })[rng:NextInteger(1, 3)], p)
	elseif pick < 0.7 then circusBall(g * CFrame.new(0, rng:NextNumber(4, 12), 0), rng:NextNumber(3, 6), p)
	else -- a blue lamp on a pole
		K.cyl(10, 0.5, g * CFrame.new(0, 5, 0), B.hex("2A2A3A"), "Metal", p)
		neon(K.ball(1.8, g * CFrame.new(0, 10.6, 0), B.hex("40A0FF"), nil, p), 20)
	end
end
local function tentsHive(o, p)
	local cf = face(o + V(0, 0, -98), o)
	for k = 0, 5 do cyl(3, 76 - k * 1.2, cf * CFrame.new(0, 1.5 + k * 3, 0), k % 2 == 0 and "E8601A" or "C8201A", p, "Fabric").CanCollide = true end
	gamzeeHive(o + V(0, 18, 0), p)
	for i = 1, 6 do circusBall(cf * CFrame.new(math.cos(i) * 36, 22 + i * 4, math.sin(i) * 12), 6 + i % 3 * 2, p) end
end

-- Brains and Fire, Sollux's (act5_02513): red ground, black sky, flames everywhere and brains floating in the air.
function props.brains(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.55 then -- a tongue of flame
		local h = rng:NextNumber(6, 14)
		for k = 0, 2 do neon(K.part(V(h * 0.3 * (1 - k * 0.25), h * (1 - k * 0.2), 1), g * CFrame.new((k - 1) * 1.6, h * (1 - k * 0.2) / 2, 0) * CFrame.Angles(0, 0, (k - 1) * 0.25), B.hex(k == 1 and "FF7A1A" or "E01A1A"), nil, p), k == 1 and 18 or nil) end
	else -- a brain, adrift
		local b = g * CFrame.new(0, rng:NextNumber(6, 14), 0)
		for s = -1, 1, 2 do B.ellipsoid(V(2.2, 2.6, 4), B.hex("F0A0B8"), b * CFrame.new(s * 1.05, 0, 0), p) end
	end
end
local function brainsHive(o, p) solluxHive(o, p) end

-- Thought and Flow, Terezi's (act5_02522-02524): green hills under a teal sky of synapses; a stone wall.
function props.thought(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	if rng:NextNumber() < 0.5 then -- a piece of the stone wall
		local w = rng:NextNumber(8, 16)
		block(V(w, rng:NextNumber(5, 9), 2.4), g * CFrame.new(0, 3, 0), "7A7A80", p, "Cobblestone").CanCollide = true
	else -- a node of thought, humming
		local n = neon(K.ball(2.4, g * CFrame.new(0, rng:NextNumber(8, 14), 0), B.hex("60FFC8"), nil, p), 16)
		n.Transparency = 0.2
		B.ellipsoid(V(9, 4, 6), B.hex("3A8A2A"), g, p).Material = Enum.Material.Grass
	end
end
local function thoughtHive(o, p)
	tereziTree(o, p)
	local cf = face(o + V(0, 0, -80), o)
	for i = -2, 2 do block(V(16, 10 - math.abs(i) * 2, 3), cf * CFrame.new(i * 18, 5 - math.abs(i), 0), "7A7A80", p, "Cobblestone").CanCollide = true end
end

-- Little Cubes and Tea, Nepeta's (act5_02531): a sugar desert; cat teakettles on sugar mounds, stairs of sugar cubes.
local function kettle(cf, s, p)
	K.ball(6 * s, cf * CFrame.new(0, 3 * s, 0), B.hex("F4F0F8"), nil, p, SOLID)
	K.part(V(1 * s, 1 * s, 5 * s), cf * CFrame.new(0, 3.6 * s, -4.6 * s) * CFrame.Angles(-0.6, 0, 0), B.hex("F4F0F8"), nil, p) -- the spout
	B.part({ Shape = Enum.PartType.Cylinder, Size = V(0.6 * s, 4.4 * s, 4.4 * s), CFrame = cf * CFrame.new(0, 6.2 * s, 0) * CFrame.Angles(0, 0, 0), Color = "1A1A1A", Material = "SmoothPlastic", Parent = p }) -- the handle
	for x = -1, 1, 2 do -- a black cat painted on the side
		K.part(V(0.6 * s, 0.9 * s, 0.2), cf * CFrame.new(x * 0.7 * s, 4.4 * s, -3.05 * s) * CFrame.Angles(0, 0, x * 0.5), B.hex("1A1A1A"), nil, p)
	end
	K.ball(1.6 * s, cf * CFrame.new(0, 3.4 * s, -2.7 * s), B.hex("1A1A1A"), nil, p)
end
function props.cubes(cf, rng, p, out)
	if blocksLandmark(cf, out) then return end
	local g = cf * CFrame.Angles(0, rng:NextNumber(0, 6.3), 0)
	local pick = rng:NextNumber()
	if pick < 0.45 then -- a stair of sugar cubes
		for k = 0, rng:NextInteger(3, 6) do block(V(3, 3, 3), g * CFrame.new(0, 1.5 + k * 1.5, k * 2.6), "F8F8FC", p, "Sand").CanCollide = true end
	elseif pick < 0.8 then
		B.ellipsoid(V(rng:NextNumber(14, 24), rng:NextNumber(8, 14), rng:NextNumber(12, 20)), B.hex("F0F0F6"), g, p).Material = Enum.Material.Sand
	else
		kettle(g, rng:NextNumber(0.6, 0.9), p)
	end
end
local function cubesHive(o, p)
	local cf = face(o + V(0, 0, -98), o)
	B.ellipsoid(V(70, 40, 40), B.hex("F0F0F6"), cf * CFrame.new(0, 6, 6), p).Material = Enum.Material.Sand
	kettle(cf * CFrame.new(0, 22, 4), 3.4, p)
	nepetaCave(o + V(62, 0, 24), p)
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
		K.moon("prospit", "front", CFrame.new(o + V(0, 0, -98)) * CFrame.Angles(0, math.pi, 0), 54, 96, 18, p, true)
	end,
	derse = function(o, p)
		K.moon("derse", "front", CFrame.new(o + V(0, 0, -98)) * CFrame.Angles(0, math.pi, 0), 54, 104, 18, p, true)
	end,
	bubble = function(o, p) K.piece("queen", 8, K.PAPER, CFrame.new(o + V(0, 0, -97)), p, true) end,
	john = house,
	rose = roseHouse,
	dave = daveRoof,
	jade = jadeTower,
	jane = function(o, p) house(o, p, true) end,
	jake = jakeHouse,
	roxy = roxyHouse,
	dirk = dirkRoof,
	crypts = locahSkeleton,
	mounds = henge,
	tombs = lotakSpires,
	karkat = karkatHive,
	aradia = aradiaHive,
	tavros = tavrosHive,
	sollux = solluxHive,
	nepeta = nepetaCave,
	kanaya = kanayaHive,
	terezi = tereziTree,
	vriska = vriskaHive,
	equius = equiusHive,
	gamzee = gamzeeHive,
	eridan = eridanWreck,
	feferi = feferiCastle,
	veil = veilLab,
	pulse = pulseHive,
	quartz = quartzHive,
	caves = cavesHive,
	sand = sandHive,
	maps = mapsHive,
	dew = dewBowl,
	tents = tentsHive,
	brains = brainsHive,
	thought = thoughtHive,
	cubes = cubesHive,
	battlefield = function(o, p)
		for s = -1, 1, 2 do K.piece(s == 1 and "king" or "queen", 8.5, s == 1 and K.PAPER or B.hex("3A3652"), CFrame.new(o + V(s * 26, 0, -97)), p, true) end
	end,
}
function World.buildFloor(id, origin, rng, even) -- even: a strife, so whatever cover one side has the other has too
	local f = Content.floors[id]
	local m = Instance.new("Model")
	m.Name = "Floor_" .. id
	m:SetAttribute("Center", origin) -- client/Arena.luau builds the horizon around this
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local out = { model = m, lights = {}, lava = {}, spawn = CFrame.new(origin + V(0, 4, 80)), center = origin }
	if id == "dirkroom" then -- a room, not a Land: its own walls, and everything closer in
		out.room = DirkRoom.build(origin, m, { gull = function(cf, s, p) crow(cf, s, p, true) end, plush = smuppet, prompt = prompt, surface = surface })
		out.spawn, out.ring = CFrame.new(origin + V(0, 4, 26)), DirkRoom.RING
		if even then -- only somewhere to fight: nothing in it can be used
			for _, pr in { out.room.send, out.room.cal, out.room.off } do pr.Enabled = false end
			out.room.tv("STRIFE!", "ONE OF YOU IS WALKING OUT OF HERE.", "F2740A")
		end
		m.Parent = folder
		return out
	end

	if id == "mesa" or id == "roof" then -- places to strife, with nothing of a Land about them
		(id == "mesa" and Mesa or Rooftop).build(origin, m)
		m.Parent = folder
		return out
	end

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
		if (id == "prospit" or id == "derse") and math.sin(a) < -0.6 and math.abs(math.cos(a) * r) < 32 then continue end -- the cathedral stands here
		build(CFrame.new(origin + V(math.cos(a) * r, 0, math.sin(a) * r)), rng, m, out)
	end
	local slots = {}
	for i = 1, 10 do slots[i] = i end
	table.remove(slots, 2) -- straight ahead of the landing: keep the first view of the fight open
	if id == "veil" or id:sub(-4) == "hive" then table.remove(slots, 6) end -- and the way to the hive, or the lab
	if even then slots = { 1, 6, 3, 8, 4, 9 } end -- opposite each other in pairs, and none where anyone starts
	for i = 1, 6 do
		local k = table.remove(slots, even and 1 or rng:NextInteger(1, #slots))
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
