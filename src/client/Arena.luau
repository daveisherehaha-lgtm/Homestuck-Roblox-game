--[[ Everything around the fight: each land's horizon, sky, light and slow machinery, built only on this client.
The server's floor (World.buildFloor) stays the gameplay space; nothing here collides, blocks shots or reaches into it
above ankle height, so it can never change a fight. Arena.show(id) is called by Main whenever the player's floor changes.
Coordinates are studs from the floor's centre: the party lands at +Z 80, the landmark stands at -Z 95, walls at 115. ]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local MenuWorld = require(script.Parent.MenuWorld)
local Moons = require(script.Parent.Moons)
local Alternia = require(script.Parent.Alternia)
require(script.Parent.Homes) -- Dave's roof, Dirk's and Jake's Land
require(script.Parent.Houses) -- the six at home
require(script.Parent.Shores) -- Light and Rain, Heat and Clockwork
require(script.Parent.TrollLands) -- adds the trolls' ten Lands to it
local Veil = require(script.Parent.Veil)
local U = require(script.Parent.Underlings)
local Creatures = require(script.Parent.Creatures)

local Arena = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local NEON, GREEN, PAPER, INK, GOLD = K.NEON, K.GREEN, K.PAPER, K.INK, K.GOLD
local BLACK = Color3.new(0, 0, 0)

------------------------------------------------------------------ light and air, one grade per land
-- expo, brightness, clock (always night: the sky belongs to the land, not to Roblox's sun), ambient, outdoor, air = { density, haze, glare, colour, decay }, grade = { tint, saturation, contrast }
local LOOK = {
	lobby = { 0, 1.9, 0, "68608C", "706A9A", { 0.1, 0.8, 0, "6854A8", "1A1434" }, { "FFFFFF", 0.1, 0.12 } },
	lowas = { 0.5, 2.1, 23, "50659C", "5D78BE", { 0.2, 1.6, 0, "2F4FA0", "0C1430" }, { "EAF0FF", 0.12, 0.14 } },
	lohac = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "380000", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Shores paints it
	lofaf = { 0.05, 1.7, 0.5, "5E78A0", "7090BC", { 0.17, 1.4, 0, "4FA0C8", "0C2440" }, { "F2FAFF", 0.1, 0.14 } },
	lolar = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "A8E8F8", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Shores paints it
	prospit = { 0.5, 1.9, 0.7, "C09A50", "D0A858", { 0.14, 1, 0, "D09A38", "3A2408" }, { "FFF8E8", 0.08, 0.12 } },
	derse = { 0.28, 2, 23, "A080C8", "B090D8", { 0.14, 1, 0, "5A2C9C", "100622" }, { "F6EEFF", 0.12, 0.16 } },
	dreambubble = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "C8B8E8", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Shores paints it
	dreams = { 0.1, 1.9, 0, "8078A8", "8C84B4", { 0.05, 0.6, 0, "1C1430", "06040E" }, { "F8F4FF", 0.08, 0.1 } },
	johnhouse = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "2E2E2D", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Houses paints it
	rosehouse = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "582020", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Houses paints it
	daveapt = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "5A1408", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Homes paints it
	jadehouse = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "1ED3FF", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Houses paints it
	janehouse = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "A8EDFF", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Houses paints it
	jakeisland = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "1A5420", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Houses paints it
	roxyhouse = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "FFF7C4", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Houses paints it
	dirkapt = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "30D1DF", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Homes paints it
	dirkroom = { -0.25, 1.5, 14, "8E929A", "989CA4", { 0.06, 0.4, 0, "40D0E0", "0A6A80" }, { "FFFFFF", 0.08, 0.1 } }, -- white as drawn, but not so bright that white shirts vanish in it
	locah = { 1, 2.4, 0, "8A8A92", "9A9AA2", { 0.22, 1.2, 0, "4A4A52", "101014" }, { "F2F2F6", -0.55, 0.15 } }, -- grey, as the panels are
	lomax = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "2A1A5A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Homes paints it
	lotak = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "1E6A3A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } }, -- flat light: client/Shores paints it
	-- Alternia: flat and even, with the game's own film grade cancelled, so client/Alternia's colours come out as the panels'.
	karkathive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A2A5A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	aradiahive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "1E4A5A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	tavroshive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "2A4A3A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	solluxhive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A4A2A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	nepetahive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A1A2A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	kanayahive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "1E3A2A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	terezihive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "3A3A8A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	vriskahive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "6A2A1A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	equiushive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A3A2A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	gamzeehive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "6A2A6A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	eridanhive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "2A2A30", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	feferihive = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "0E4A5A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	veil = { 0, 2, 0, "B8B8BC", "C8C8CC", { 0.02, 0.4, 0, "202024", "08080A" }, { "FFFFFF", -0.12, -0.14 } }, -- grey on black, as drawn
	-- The troll Lands: the same flat light, for the same reason (client/TrollLands).
	lopah = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A1A3A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	loqam = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "3A4A8A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	lobaf = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A0A0A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	lotaf = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "1E5A5A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	locas = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "0E2A4A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	losaz = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "D89A1A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	lolcat = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "E8C810", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	lomat = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "E8A06A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	lotam = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "6A2A9A", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	lodag = { 0, 2, 0, "B8B4C0", "C8C4D0", { 0.03, 0.6, 0, "4A8AE8", "0A0A14" }, { "FFFFFF", -0.12, -0.14 } },
	battlefield = { 0.1, 2, 0.4, "6C8CB4", "7C9CC8", { 0.12, 1.4, 0.1, "4C9CE0", "102848" }, { "F4FAFF", 0.12, 0.16 } },
	rooftop = { 0.6, 3, 17.85, "C8845E", "E89A6A", { 0.12, 1.3, 0.3, "E8602A", "4A1008" }, { "FFEADC", 0.2, 0.16 } }, -- the one sunset: [S] Dave: Strife
	mesa = { 0.35, 2.2, 0, "B87468", "C88474", { 0.1, 1.2, 0, "8A1008", "0A0202" }, { "FFEEE4", 0.12, 0.16 } }, -- black sky, red under it, as page 5528 draws it
}
local grade = Instance.new("ColorCorrectionEffect")
grade.Name, grade.Enabled, grade.Parent = "HS_ArenaGrade", false, Lighting
local air -- the Atmosphere, also while it is put away
local function setLook(id)
	local l = LOOK[id]
	local function soft(code, k) -- keep the land in the light without dyeing the people standing in it
		local c = hex(code)
		local g = c.R * 0.3 + c.G * 0.5 + c.B * 0.2 + 0.04
		return c:Lerp(Color3.new(g, g, g), k)
	end
	local function go(o, props) TweenService:Create(o, TweenInfo.new(0.8), props):Play() end
	Lighting.ClockTime = l[3]
	go(Lighting, { ExposureCompensation = l[1], Brightness = l[2], Ambient = soft(l[4], 0.5), OutdoorAmbient = soft(l[5], 0.5) })
	air = air or Lighting:FindFirstChildOfClass("Atmosphere")
	local atm = air
	if atm and not atm.Parent then atm.Parent, Lighting.FogEnd = Lighting, 100000 end
	if atm then go(atm, { Density = l[6][1], Haze = l[6][2], Glare = l[6][3], Color = soft(l[6][4], 0.15), Decay = hex(l[6][5]) }) end
	grade.TintColor, grade.Saturation, grade.Contrast = hex(l[7][1]), l[7][2], l[7][3]
	if game:GetService("Players").LocalPlayer:GetAttribute("Twist") == "dark" then -- the lights are out (shared/Events). Fog only shows while there is no Atmosphere, which can't get this thick
		air.Parent = nil
		Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = hex("0A0A12"), 25, 105
		go(Lighting, { ExposureCompensation = l[1] - 0.7 })
		grade.TintColor = hex("B8BCDC")
	end
end

------------------------------------------------------------------ the place being built: C is its centre, F its folder
local C, F, rng, steps
local function P(size, cf, color, mat, props) return K.part(size, C * cf, color, mat, F, props) end
local function CY(h, d, cf, color, mat, props) return K.cyl(h, d, C * cf, color, mat, F, props) end
local function BA(d, cf, color, mat, props) return K.ball(d, C * cf, color, mat, F, props) end
local function EL(size, cf, color, mat)
	local e = B.ellipsoid(size, color, C * cf, F)
	e.CanQuery, e.CanTouch, e.CastShadow, e.Material = false, false, false, Enum.Material[mat or "SmoothPlastic"]
	return e
end
local function GL(cf, size, color, alpha) return K.glow(C * cf, size, color, alpha, F, 2) end
local function sky(...) -- the land's own colours banked up behind the horizon
	local set = { ... }
	for i = 1, 14 do
		local a = i / 14 * math.pi * 2
		K.glow(C * CF(math.cos(a) * 620, 20 + (i * 37 % 60), math.sin(a) * 620), 620, hex(set[i % #set + 1]), 0.1, F, 2.2)
	end
end
local function SP(cf, r, off, n, w, color, alpha, rate, paint) -- a turning spirograph
	local core = K.spirograph(C * cf, r, off, n, w, color, alpha, F, paint)
	if rate then
		local home = core.CFrame
		table.insert(steps, function(t) core.CFrame = home * A(0, 0, t * rate) end)
	end
	return core
end
local function polar(i, n, r, y, jitter) -- a spot on a ring around the fight, facing in
	local a = i / n * math.pi * 2 + (jitter and rng:NextNumber(-jitter, jitter) or 0)
	local at = V(math.cos(a) * r, y or 0, math.sin(a) * r)
	return CFrame.lookAt(at, V(0, y or 0, 0))
end
local function bob(m, amp, speed, spin) -- something adrift
	local home, seed = m:GetPivot(), rng:NextNumber(0, 6)
	table.insert(steps, function(t) m:PivotTo(home * CF(0, math.sin(t * speed + seed) * amp, 0) * A(0, spin and t * spin or math.sin(t * speed * 0.6 + seed) * 0.08, 0)) end)
end
local function turn(m, rate) -- a wheel on its axle
	local home = m:GetPivot()
	table.insert(steps, function(t) m:PivotTo(home * A(0, 0, t * rate)) end)
end
local function fallingChecks(n, spread) -- the board is always coming apart somewhere
	local list = {}
	for i = 1, n do
		local s = rng:NextNumber(2, 7)
		local at = polar(i, n, rng:NextNumber(140, spread), 0, 0.5)
		list[i] = { p = P(V(s, s * 0.16, s), at, i % 2 == 0 and PAPER or INK, nil, NEON), at = C * at, y = rng:NextNumber(0, 240), v = rng:NextNumber(5, 12), r = rng:NextNumber(0.3, 1.1) }
	end
	table.insert(steps, function(t)
		for _, q in list do
			q.p.CFrame = q.at * CF(0, 150 - (q.y + t * q.v) % 240, 0) * A(t * q.r, q.y, t * q.r * 0.7)
		end
	end)
end
local function skaia(at, d, dim) -- the blue marble everything turns around
	BA(d, CF(at), Color3.fromRGB(74, 120, 190):Lerp(BLACK, dim or 0), "Neon", NEON)
	for i = 1, 7 do
		local c = EL(V(d * 0.4, d * 0.26, d * 0.07), CF(at) * A(math.sin(i * 2.3) * 0.7, math.cos(i * 1.7) * 0.8 + math.pi, 0) * CF(0, 0, -d * 0.505) * A(0, 0, i), "C9D8EA")
		c.Transparency = 0.2
	end
	GL(CF(at), d * 2.3, Color3.fromRGB(110, 180, 255), 0.6)
end
local function moonOnChain(at, d, color, skylineColor, realm) -- a plain ball until client/Moons has the real thing ready
	local stand = {}
	stand[1] = BA(d, CF(at), color, "SmoothPlastic", NEON)
	local moon = at + V(d * 0.75, d * 0.85, -20)
	stand[2] = BA(d * 0.28, CF(moon), color, "SmoothPlastic", NEON)
	for i = 1, 9 do
		stand[2 + i] = P(V(d * 0.05, d * 0.02, d * 0.08), CFrame.lookAt(at:Lerp(moon, 0.42 + i * 0.05), moon) * A(0, 0, i % 2 * math.pi / 2), "96969F", "Metal", NEON)
	end
	for i = 1, 8 do stand[11 + i] = P(V(d * 0.06, d * (0.22 + i % 3 * 0.1), d * 0.06), CF(at) * A(0, i * 0.9, 0.6 - i * 0.14) * CF(0, d * 0.54, 0), skylineColor, nil, NEON) end
	GL(CF(at), d * 2.4, color, 0.65)
	Moons.far(realm, C * at, d, F, stand)
end

-- Every land: a broken edge instead of a ruler-straight one, checks set into the ground, a gate in the sky, and somebody's house.
local again = false -- a floor falling back on its old look already has its gate and its falling checks
local function common(rock, ground, opts)
	for i = 1, opts.bare and 0 or 44 do -- rubble along the edge hides where the floor stops
		local at = polar(i, 44, 0, 0)
		local dir = at.LookVector * -1
		local reach = 121 / math.max(math.abs(dir.X), math.abs(dir.Z)) + rng:NextNumber(-1, 7)
		local h = rng:NextNumber(3, 13)
		P(V(rng:NextNumber(14, 26), h + 22, rng:NextNumber(12, 22)), CF(dir * reach + V(0, h / 2 - 12, 0)) * A(rng:NextNumber(-0.16, 0.16), rng:NextNumber(0, 3), rng:NextNumber(-0.16, 0.16)), i % 3 == 0 and ground or rock, "Slate")
	end
	for i = 1, opts.bare and 0 or 14 do -- the rock it was torn out of
		local k = 1 - i / 16
		P(V(236 * k * rng:NextNumber(0.85, 1), 14, 236 * k * rng:NextNumber(0.85, 1)), CF(rng:NextNumber(-6, 6), -8 - i * 10, rng:NextNumber(-6, 6)) * A(0, i * 0.6, 0), rock:Lerp(BLACK, i / 22), "Slate")
	end
	if again then return end
	if not opts.plain then -- checks from the landing to the middle: the game board shows through everywhere
		for i = 0, 22 do
			for s = -1, 1 do
				if rng:NextNumber() < 0.3 + math.abs(s) * 0.12 then continue end
				local odd = (i + s) % 2 == 0
				P(V(5.8, 0.3, 5.8), CF(s * 6, 0.02, 88 - i * 6) * A(rng:NextNumber(-0.012, 0.012), rng:NextNumber(-0.03, 0.03), 0), odd and PAPER or INK, "Marble", NEON)
			end
		end
	end
	SP(CF(0, 0.2, 0) * A(math.pi / 2, 0, 0), 13, 9, 9, 0.3, GREEN:Lerp(Color3.new(), 0.3), 0.5, 0.06, true)
	SP(CF(0, opts.gate or 118, -150) * A(0.25, 0, 0), 24, 16, 9, 1, GREEN, 0.15, 0.1)
	SP(CF(0, (opts.gate or 118) + 4, -156) * A(0.25, 0, 0), 14, 10, 7, 0.6, PAPER, 0.4, -0.2)
	GL(CF(0, opts.gate or 118, -190), 130, GREEN, 0.86)
	fallingChecks(opts.checks or 18, 260)
	if not opts.homeless then
		local at = CF(-196, -26, -96) * A(0, -2.03, 0)
		K.island(C * at, 46, ground, rock, rng, F)
		local gate = K.house(C * at, F)
		local home = gate.CFrame
		table.insert(steps, function(t) gate.CFrame = home * A(0, 0, t * 0.15) end)
	end
end

-- Dave's block and Dirk's (the same building, generations apart): the top floors, tan, with their windows, then the beams
-- and girders all the way down to whatever the world has become below. rust: the colour the steel turns near the water.
local function girderColumn(bottom, rust)
	P(V(228, 34, 228), CF(0, -19, 0), hex("B89A78"), "Concrete")
	for i = 1, 24 do
		local at = polar(i, 24, 0, 0)
		local dir = at.LookVector * -1
		local reach = 114.6 / math.max(math.abs(dir.X), math.abs(dir.Z))
		P(V(5, 6, 0.4), CFrame.lookAt(dir * reach + V(0, -14, 0), dir * 2 * reach + V(0, -14, 0)), hex("4A5A6A"), "Glass")
	end
	local levels = math.ceil((-40 - bottom) / 38)
	for lvl = 0, levels - 1 do
		local y = -40 - lvl * 38
		local steel = rust and hex("3A3A40"):Lerp(rust, (lvl / math.max(levels - 1, 1)) ^ 1.5) or hex("3A3A40")
		for _, x in { -84, -28, 28, 84 } do
			for _, z in { -84, -28, 28, 84 } do P(V(5, 38.2, 5), CF(x, y - 15, z), steel, "Metal") end
		end
		for _, k in { -84, -28, 28, 84 } do
			P(V(172, 3.4, 3.4), CF(0, y, k), steel, "Metal")
			P(V(3.4, 3.4, 172), CF(k, y, 0), steel, "Metal")
		end
		for s = -1, 1, 2 do -- crossed braces on the outer faces
			for b = -1, 1 do
				local len = math.sqrt(56 ^ 2 + 38 ^ 2)
				P(V(2.4, len, 2.4), CF(b * 56, y - 19, s * 84) * A(0, 0, (b + lvl) % 2 == 0 and 0.97 or -0.97), steel, "Metal")
				P(V(2.4, len, 2.4), CF(s * 84, y - 19, b * 56) * A((b + lvl) % 2 == 0 and 0.97 or -0.97, 0, 0), steel, "Metal")
			end
		end
	end
end

-- Birds wheeling over a roof, wings beating, banking into their turns: Dave's crows, Dirk's gulls.
local function flock(n, body, wing, rMin, rMax)
	local list = {}
	for i = 1, n do
		local s = rng:NextNumber(0.8, 1.5)
		local q = { r = rng:NextNumber(rMin, rMax), y = rng:NextNumber(20, 72), w = rng:NextNumber(0.12, 0.3) * (i % 2 == 0 and 1 or -1), a = rng:NextNumber(0, 6.3), s = s }
		q.body = EL(V(1, 0.9, 2.3) * s, CF(), body)
		q.head = BA(0.7 * s, CF(), body, nil, NEON)
		q.l = P(V(2.8, 0.1, 1.1) * s, CF(), wing, nil, NEON)
		q.rw = P(V(2.8, 0.1, 1.1) * s, CF(), wing, nil, NEON)
		list[i] = q
	end
	table.insert(steps, function(t)
		for _, q in list do
			local a, dirn = q.a + t * q.w, math.sign(q.w)
			local pos = C * V(math.cos(a) * q.r, q.y + math.sin(t * 0.7 + q.a) * 4, math.sin(a) * q.r)
			local cf = CFrame.lookAt(pos, pos + V(-math.sin(a), 0, math.cos(a)) * dirn) * A(0, 0, -0.35 * dirn)
			local flap = math.sin(t * 9 + q.a) * 0.6
			q.body.CFrame, q.head.CFrame = cf, cf * CF(0, 0.25 * q.s, -1.2 * q.s)
			q.l.CFrame = cf * A(0, 0, flap) * CF(-1.4 * q.s, 0, 0)
			q.rw.CFrame = cf * A(0, 0, -flap) * CF(1.4 * q.s, 0, 0)
		end
	end)
end

------------------------------------------------------------------ the lands
local BUILD = {}

function BUILD.johnhouse() -- the yard on its pillar of torn-up rock, a sea of fog below, LOWAS's dark sky above (act1_00290)
	local rock = hex("6E4524")
	common(rock, hex("37C24A"), { plain = true, homeless = true, checks = 8 })
	sky("2E3E70", "3A4A84", "26305A")
	skaia(V(-260, 160, -560), 100, 0.3)
	P(V(1600, 2, 1600), CF(0, -60, 0), hex("8E93A6"), nil, { Transparency = 0.1 }) -- the fog the pillar stands in
	for i = 1, 26 do -- banks of it, piled up against the pillar and rolling off to the horizon
		local e = EL(V(rng:NextNumber(110, 200), rng:NextNumber(20, 40), rng:NextNumber(80, 140)), polar(i, 26, rng:NextNumber(150, 340), -52, 0.3), hex("C4C8D6"))
		e.Transparency = 0.25
	end
	for i = 1, 5 do GL(polar(i, 5, 420, rng:NextNumber(70, 170), 0.3), 300, hex("3C52A8"), 0.6) end
end

local function meteors()
	if again then return end
	local nextRock = 0
	table.insert(steps, function(t) -- the meteors that set it all off
		if t < nextRock then return end
		nextRock = t + 1.5 + math.random() * 2.5
		local from = V(math.random(-500, 500), 360, math.random(-500, -200))
		local to = from + V(math.random(-120, 120), -360, math.random(40, 160))
		local p = P(V(5, 5, 26), CFrame.lookAt(from, to), "FF9A4A", "Neon", NEON)
		TweenService:Create(p, TweenInfo.new(1.6, Enum.EasingStyle.Linear), { CFrame = C * CFrame.lookAt(to, to + (to - from)) }):Play()
		Debris:AddItem(p, 1.6)
	end)
end
function BUILD.rosehouse() -- the night Rose entered: rain, the forest on fire all round, the meteors coming down (act2_00399)
	local rock = hex("4A3E34")
	common(rock, hex("3E5230"), { plain = true, homeless = true, checks = 6 })
	sky("2A2C36", "3A2A2E", "22242C")
	for i = 1, 70 do -- the forest, burning more the further back it stands
		local at = polar(i, 70, rng:NextNumber(135, 260), 0, 0.4)
		local h = rng:NextNumber(30, 60)
		K.pine(C * at * CF(0, -6, 0), h, hex("1E2420"), hex("2C322C"), F)
		if rng:NextNumber() < 0.55 then -- tongues of fire up through the crown
			for q = 0, 4 do
				local k = 1 - q / 6
				P(V(h * 0.14 * k, h * 0.5 * k, h * 0.05), at * CF(0, -6, 0) * A(0, q * 1.25, 0) * CF(h * 0.1 * k, h * (0.62 + q * 0.06), 0) * A(0, 0, (q % 2 - 0.5) * 0.3), hex(q % 3 == 0 and "FFB030" or (q % 3 == 1 and "FF4A1A" or "D8280E")), "Neon", NEON)
			end
		end
	end
	for i = 1, 9 do GL(polar(i, 9, 260, rng:NextNumber(20, 60), 0.3), 260, hex(i % 2 == 0 and "FF5A1E" or "C8240E"), 0.45) end
	meteors()
end

function BUILD.daveapt() -- the roof on its column of beams and girders, the sea of lava far below (act4_01645)
	sky("2A0A06", "3A0C04", "140404")
	P(V(4000, 4, 4000), CF(0, -330, 0), hex("FF4A12"), "Neon", NEON) -- the lava
	for i = 1, 8 do GL(polar(i, 8, 700, -200, 0.3), 900, hex("FF5A1A"), 0.5) end
	girderColumn(-330)
	for i = 1, 6 do -- LOHAC's clockwork standing up out of the lava
		local at = polar(i, 6, rng:NextNumber(320, 520), -330, 0.4)
		local h = rng:NextNumber(160, 300)
		P(V(36, h, 36), at * CF(0, h / 2, 0), hex("3C2420"), "Brick")
		turn(K.gear(C * at * CF(0, h + 10, 18), 50, hex("B07A3C"), hex("3C2420"), F, 4), (i % 2 == 0 and 1 or -1) * 0.1)
	end
end

function BUILD.jadehouse() -- the island at noon: green hills to the sea, the volcano, clouds of yellow and pink (act3_00801, 00942)
	common(hex("8A6A3A"), hex("7EC42A"), { plain = true, homeless = true, checks = 6, gate = 240 })
	P(V(4000, 2, 4000), CF(0, -24, 0), hex("1EA8F0"), nil, { Transparency = 0.05 }) -- the sea
	for i = 1, 30 do -- the hills rolling away on every side, down to the beach
		local at = polar(i, 30, rng:NextNumber(150, 300), -22, 0.3)
		local e = EL(V(rng:NextNumber(110, 180), rng:NextNumber(40, 70), rng:NextNumber(90, 150)), at, hex(i % 3 == 0 and "6AB024" or "7EC42A"), "Grass")
		e.Transparency = 0
	end
	for i = 1, 12 do EL(V(rng:NextNumber(60, 110), 8, rng:NextNumber(50, 90)), polar(i, 12, rng:NextNumber(300, 360), -22, 0.3), hex("E8D08A"), "Sand") end
	-- the volcano: flat-topped, brown, ridged (act3_00801)
	local v = CF(330, -24, -420)
	for i = 0, 23 do -- thin layers, so its sides read as a slope
		local k = 1 - i / 34
		CY(9, 260 * k, v * CF(0, 4.5 + i * 8.6, 0), hex("C08A3A"):Lerp(hex("8A5A2A"), (i % 4) / 6), "Sand")
	end
	CY(3, 84, v * CF(0, 208, 0), hex("8A5A2A"), "Slate")
	for i = 1, 10 do -- the clouds, white with yellow and pink edges
		local m = Instance.new("Model")
		local at = C * polar(i, 10, rng:NextNumber(380, 560), rng:NextNumber(150, 260), 0.25)
		for k = -1, 1 do
			local c = B.ellipsoid(V(110 - math.abs(k) * 30, 36, 46), i % 3 == 0 and "FFC8A0" or "FFF08A", at * CF(k * 40, math.abs(k) * -6, 0), m)
			c.CastShadow, c.CanQuery = false, false
		end
		m.WorldPivot, m.Parent = at, F
		bob(m, 4, 0.08)
	end
end

function BUILD.janehouse() -- the neighbourhood in autumn: khaki lawns, white houses, the trees going orange (act6_04129)
	common(hex("6E5A3A"), hex("A89A62"), { plain = true, homeless = true, bare = true, checks = 6 })
	sky("C8D8E8", "E8DCC0", "B8C8DC")
	P(V(3000, 2, 3000), CF(0, -1.3, 0), hex("A89A62"), "Grass") -- the lawns carry on past the lot
	P(V(3000, 0.4, 30), CF(0, -0.1, 150), hex("6A6A70"), "Asphalt") -- the street the mailbox stands by
	for s = -1, 1, 2 do P(V(3000, 0.5, 5), CF(0, 0, 150 + s * 17.5), hex("C8C8CC"), "Concrete") end
	for i = 1, 12 do -- the neighbours' houses, white with grey roofs
		local at = polar(i, 12, rng:NextNumber(190, 260), 0, 0.12)
		if math.abs(at.Position.Z - 150) < 30 then at *= CF(0, 0, -40) end
		local w, d, h = rng:NextNumber(26, 36), rng:NextNumber(20, 26), rng:NextNumber(16, 22)
		P(V(w, h, d), at * CF(0, h / 2, 0), hex("F2F2F4"), "SmoothPlastic")
		for s = -1, 1, 2 do P(V(w + 2, 1, d * 0.62), at * CF(0, h + d * 0.2, s * d * 0.24) * A(s * 0.62, 0, 0), hex("6F6F78"), "Slate") end
		for k = -1, 1, 2 do P(V(3.4, 4.4, 0.4), at * CF(k * w / 4, h * 0.6, -d / 2), hex("36C2F2"), "Glass") end
	end
	for i = 1, 28 do -- their trees, bare branches and the last orange leaves
		local at = polar(i, 28, rng:NextNumber(135, 300), 0, 0.2)
		local h = rng:NextNumber(20, 32)
		P(V(2.4, h, 2.4), at * CF(0, h / 2, 0), hex("B8783E"), "Wood")
		for k = 1, 6 do BA(rng:NextNumber(4, 8), at * CF(rng:NextNumber(-6, 6), h + rng:NextNumber(-4, 3), rng:NextNumber(-6, 6)), hex(({ "E8862A", "D8502A", "F2B23A" })[k % 3 + 1]), "Grass") end
	end
end

function BUILD.jakeisland() -- the jungle all round, the frog temple out in its lagoon, the volcano behind (act6_04242, 04245)
	common(hex("4A3420"), hex("5A4426"), { plain = true, homeless = true, bare = true, checks = 6, gate = 200 })
	P(V(4000, 2, 4000), CF(0, -24, 0), hex("1E7AF0"), nil, { Transparency = 0.05 }) -- the sea
	CY(24, 700, CF(0, -13, 0), hex("4A3A22"), "Ground") -- the island's jungle floor
	for i = 1, 110 do -- the jungle, thick on every side but the lagoon's
		local at = polar(i, 110, rng:NextNumber(128, 330), 0, 0.05)
		local ang = math.atan2(at.Position.Z, at.Position.X)
		if math.abs(ang - 0.15) < 0.3 then continue end -- open towards the lagoon
		local h = rng:NextNumber(34, 70)
		P(V(4, h, 4), at * CF(0, h / 2, 0) * A(rng:NextNumber(-0.06, 0.06), 0, rng:NextNumber(-0.06, 0.06)), hex("3A2A1A"), "Wood")
		for k = 1, 4 do BA(rng:NextNumber(16, 28), at * CF(rng:NextNumber(-9, 9), h + rng:NextNumber(-4, 5), rng:NextNumber(-9, 9)), hex(({ "1F5A1A", "2E7A22", "3C8A26" })[k % 3 + 1]), "Grass") end
	end
	-- the frog temple in the lagoon: a green stone tower with the frog on top, columns standing in the water, lily pads
	local t = CF(430, -24, 70) * A(0, -math.pi / 2 - 0.15, 0)
	for k, s in { { 56, 40 }, { 46, 34 }, { 36, 30 } } do
		P(V(s[1], s[2], s[1]), t * CF(0, s[2] / 2 + (k - 1) * 37, 0), hex("4A7A5A"):Lerp(hex("2E5A40"), k / 4), "Slate")
	end
	P(V(8, 14, 0.5), t * CF(0, 8, 28.3), hex("101814"))
	K.frog(C * t * CF(0, 104, 0), 10, hex("3E7A4A"), F, false)
	for i = 1, 10 do
		local at = t * CF(math.sin(i * 0.63) * rng:NextNumber(60, 110), 0, -math.cos(i * 0.63) * rng:NextNumber(60, 110))
		local h = rng:NextNumber(30, 46)
		CY(h, 6, at * CF(0, h / 2, 0), hex("4E6A56"), "Slate")
		BA(9, at * CF(0, h + 3, 0), hex("4E6A56"), "Slate")
	end
	for i = 1, 24 do
		local at = t * CF(rng:NextNumber(-140, 140), 0.6, rng:NextNumber(-20, 140))
		CY(0.4, rng:NextNumber(8, 18), at, hex("4AB82A"))
		if i % 5 == 0 then BA(4, at * CF(0, 1.4, 0), hex("FF4AD8"), "Neon", NEON) end
	end
	-- the volcano, its crater glowing (act6_04242)
	local v = CF(-300, -24, -470)
	for i = 0, 23 do CY(9, 300 * (1 - i / 34), v * CF(0, 4.5 + i * 8.6, 0), hex("C08A3A"):Lerp(hex("8A5A2A"), (i % 4) / 6), "Sand") end
	CY(3, 96, v * CF(0, 208, 0), hex("FF3A1A"), "Neon", NEON)
	GL(v * CF(0, 220, 0), 200, hex("FF5A1A"), 0.5)
end

function BUILD.roxyhouse() -- the carapacians' city, all white blocks on stilts, to every horizon, under a yellow sky (act6_04849)
	common(hex("8A8A90"), hex("C4C4C8"), { plain = true, homeless = true, bare = true, checks = 6, gate = 190 })
	sky("FFE9A0", "FFF2C0", "F2D880", "FFFFFF")
	P(V(3000, 2, 3000), CF(0, -1.3, 0), hex("B8B8BC"), "Concrete")
	for i = 1, 8 do P(V(14, 0.4, rng:NextNumber(200, 600)), polar(i, 8, rng:NextNumber(170, 320), 0, 0.3) * A(0, math.pi / 2, 0), hex("1E5AF0"), "Glass") end -- canals
	for i = 1, 110 do
		local at = polar(i, 110, rng:NextNumber(135, 620), 0, 0.05) * A(0, rng:NextNumber(-0.2, 0.2), 0)
		local w, d = rng:NextNumber(24, 60), rng:NextNumber(20, 44)
		local h = rng:NextNumber(18, 50) + at.Position.Magnitude * rng:NextNumber(0, 0.18)
		local lift = rng:NextNumber() < 0.4 and rng:NextNumber(10, 24) or 0
		if lift > 0 then for x = -1, 1, 2 do for z = -1, 1, 2 do P(V(2, lift, 2), at * CF(x * w * 0.38, lift / 2, z * d * 0.38), hex("8A8C94"), "Metal") end end end
		P(V(w, h, d), at * CF(0, lift + h / 2, 0), hex("E8E8EA"):Lerp(hex("C8C8CC"), rng:NextNumber(0, 1)), "Concrete")
		if at.Position.Magnitude < 330 then -- floor lines on the near ones
			for y = 6, h - 2, 6 do P(V(w + 0.3, 0.5, d + 0.3), at * CF(0, lift + y, 0), hex("B8B8BE")) end
		end
	end
	for i = 1, 16 do -- the sky in wavy bands of yellow and cream (act6_04850)
		local e = EL(V(rng:NextNumber(500, 800), 40, rng:NextNumber(140, 220)), polar(i, 16, rng:NextNumber(420, 600), rng:NextNumber(150, 330), 0.2), hex(i % 2 == 0 and "FFE47A" or "FFF4C8"))
		e.Transparency = 0.05
	end
	for i = 1, 4 do -- the observatory domes they copied from the house
		local at = polar(i, 4, rng:NextNumber(240, 420), 0, 0.5)
		CY(40, 30, at * CF(0, 20, 0), hex("E8E8EA"), "Concrete")
		BA(30, at * CF(0, 40, 0), hex("F2F2F4"))
	end
end

function BUILD.dirkapt() -- the block on its girders, standing alone in the sea, gulls round the tower (act6_04840)
	sky("2AC8D8", "1AA8C0", "48D8E8")
	P(V(4000, 4, 4000), CF(0, -200, 0), hex("0A4AF0")) -- the sea
	girderColumn(-200, hex("A0522D"))
	for i = 1, 9 do -- the sky in bands of teal
		local e = EL(V(rng:NextNumber(400, 700), 30, rng:NextNumber(120, 200)), polar(i, 9, rng:NextNumber(500, 700), rng:NextNumber(160, 320), 0.3), hex(i % 2 == 0 and "1AA8C0" or "5ADCE8"))
		e.Transparency = 0.2
	end
end

function BUILD.dirkroom() -- the same sky and sea, seen over the walls that aren't drawn; and the two things in the room that move
	sky("2AC8D8", "1AA8C0", "48D8E8")
	P(V(4000, 4, 4000), CF(0, -200, 0), hex("0A4AF0"))
	P(V(100, 34, 88), CF(0, -21.5, 0), hex("B89A78"), "Concrete")
	flock(9, hex("F4F6F8"), hex("C8CDD4"), 90, 200)
	local floor
	for _, m in workspace.World:GetChildren() do if m.Name == "Floor_dirkroom" and m:GetAttribute("Center") == C.Position then floor = m end end
	if not floor then return end
	local hub = C:ToObjectSpace(floor:GetAttribute("Fan"))
	for i = 0, 2 do
		local blade = P(V(1.5, 2.4, 0.1), CF(), hex("B8B8C0"), nil, NEON)
		table.insert(steps, function(t) blade.CFrame = C * hub * A(0, 0, t * 9 + i * math.pi * 2 / 3) * CF(0, 1.4, 0) * A(0, 0.35, 0) end)
	end
	local cal, nextT = nil, 0
	table.insert(steps, function(t) -- Lil Cal, sat where he was left, facing the room
		if t < nextT then return end
		nextT = t + 1
		if not cal then
			if not Creatures.built("lilcal", 1) then return end
			cal = U.new("lilcal", 1)
			for _, p in cal:GetDescendants() do if p:IsA("BasePart") then p.CanCollide, p.CanQuery, p.CanTouch = false, false, false end end
			cal:PivotTo(floor:GetAttribute("Cal") * A(0, math.pi, 0))
			cal.Parent = F
		end
		U.play(cal, "limp") -- he holds it a few seconds at a time (Underlings calPose)
	end)
end

-- Bolts across a storm, one every few seconds, gone in a blink (LOMAX, LOTAK).
local function lightning(colors, every)
	local nextT = 0
	table.insert(steps, function(t)
		if t < nextT then return end
		nextT = t + every * (0.5 + math.random())
		local pos = V(math.random(-500, 500), 380, math.random(-600, -150))
		local col = colors[math.random(1, #colors)]
		for _ = 1, 8 do
			local nxt = pos + V(math.random(-30, 30), -math.random(30, 50), math.random(-20, 20))
			Debris:AddItem(P(V(2.5, 2.5, (nxt - pos).Magnitude), CFrame.lookAt((pos + nxt) / 2, nxt), col, "Neon", NEON), 0.18)
			pos = nxt
		end
	end)
end

function BUILD.locah() -- crypts and helium: a grey night, white trees, obelisks, the bones of giants (act6_05543)
	local rock = hex("3A3A40")
	common(rock, hex("5A5A60"), { checks = 14, homeless = true })
	sky("2A2A30", "3A3A42", "202026")
	for i = 1, 12 do EL(V(rng:NextNumber(120, 200), rng:NextNumber(40, 80), 130), polar(i, 12, rng:NextNumber(230, 300), -24, 0.2), hex("4A4A52"):Lerp(rock, i % 3 * 0.3), "Slate") end
	for i = 1, 4 do -- flat-topped mesas
		CY(60, rng:NextNumber(120, 180), polar(i + 0.5, 4, rng:NextNumber(330, 420), -20, 0.3) * CF(0, 30, 0), hex("6A6A72"), "Slate")
	end
	for i = 1, 22 do -- the white trees
		local at, h = polar(i, 22, rng:NextNumber(135, 220), 0, 0.15), rng:NextNumber(24, 40)
		P(V(3, h, 3), at * CF(0, h / 2, 0), PAPER)
		for k = 1, 7 do
			local len, lean = rng:NextNumber(10, 18), rng:NextNumber(0.4, 0.9)
			local b = at * CF(0, h, 0) * A(0, k * 0.9, lean)
			P(V(0.8, len, 0.8), b * CF(0, len / 2, 0), PAPER)
			P(V(0.4, len * 0.6, 0.4), b * CF(0, len, 0) * A(0, 0, 0.6) * CF(0, len * 0.3, 0), PAPER)
		end
	end
	for i = 1, 8 do -- obelisks
		local at, h = polar(i + 0.3, 8, rng:NextNumber(160, 260), 0, 0.2), rng:NextNumber(50, 90)
		P(V(7, h, 7), at * CF(0, h / 2, 0), hex("8A8A90"), "Slate")
		P(V(5, 5, 5), at * CF(0, h + 1, 0) * A(math.pi / 4, 0, math.pi / 4), hex("8A8A90"), "Slate")
	end
	local bone = hex("2E5670")
	for i = 1, 3 do -- skeletons of huge things, looming in the dark
		local at, s = polar(i * 2 + 0.5, 6, rng:NextNumber(260, 340), 0, 0.2) * A(0, math.pi / 2, 0), rng:NextNumber(5, 7)
		for k = 0, 8 do
			local sp = at * CF(0, 9 * s, (k - 4) * 2.6 * s)
			BA(1.6 * s, sp, bone)
			for side = -1, 1, 2 do
				for j = 0, 3 do
					local a = j / 3 * 1.4
					P(V(0.7 * s, 2.2 * s, 0.7 * s), sp * CF(side * math.sin(a) * 4 * s, -(1 - math.cos(a)) * 5 * s, 0) * A(0, 0, side * a), bone)
				end
			end
		end
		P(V(5 * s, 4 * s, 9 * s), at * CF(0, 12 * s, -16 * s) * A(-0.4, 0, 0), bone) -- the skull
		for _, z in { -6, 6 } do for side = -1, 1, 2 do P(V(1.4 * s, 10 * s, 1.4 * s), at * CF(side * 4 * s, 4.5 * s, z * s), bone) end end
	end
end

function BUILD.lomax() -- mounds and xenon: terraced green hills under purple-black cloud, red stones, lightning (act6_05656)
	sky("1A0A30", "2A1450", "0A0614")
	for i = 1, 18 do -- the mounds, terraced like fields
		local at, w, n = polar(i, 18, rng:NextNumber(150, 330), -30, 0.25), rng:NextNumber(120, 220), rng:NextInteger(6, 10)
		for k = 0, n - 1 do CY(7, w * (1 - k / (n + 1)), at * CF(0, k * 7, 0), hex(k % 2 == 0 and "2A6E24" or "1E5A1E"), "Grass") end
	end
	for i = 1, 6 do -- stone circles on the near slopes
		local at = polar(i + 0.5, 6, rng:NextNumber(140, 190), 0, 0.2)
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2
			local c = at * CF(math.cos(a) * 14, 0, math.sin(a) * 14) * A(0, -a, 0)
			for x = -1, 1, 2 do P(V(3.4, 12, 3), c * CF(x * 3.4, 6, 0), hex("8E1E16"), "Rock") end
			P(V(11, 2.6, 3.4), c * CF(0, 13.3, 0), hex("8E1E16"), "Rock")
		end
	end
	for i = 1, 12 do -- the purple-black cloud
		local e = EL(V(rng:NextNumber(300, 520), 50, rng:NextNumber(160, 260)), polar(i, 12, rng:NextNumber(380, 560), rng:NextNumber(170, 260), 0.3), hex(i % 2 == 0 and "2A1450" or "160A2C"))
		e.Transparency = 0.1
	end
end

function BUILD.lotak() -- tombs and krypton: spires to every horizon under green and orange lightning (act6_05634)
	common(hex("101C1C"), hex("1E2A2A"), { checks = 14, homeless = true, gate = 170 })
	sky("1E8A40", "D8601A", "0E3A1E", "2AC860")
	for i = 1, 90 do
		local at = polar(i, 90, rng:NextNumber(140, 520), -40, 0.05)
		local w = rng:NextNumber(18, 40)
		local h = at.Position.Magnitude * 0.22 + rng:NextNumber(10, 50) -- kept under the cloud line, so the storm shows above them
		local c = hex("2A4A4C"):Lerp(hex("16282A"), rng:NextNumber(0, 1))
		P(V(w, h, w), at * CF(0, h / 2, 0), c, "Slate")
		for k = 1, 3 do P(V(w * (1 - k * 0.24), w * 0.8, w * (1 - k * 0.24)), at * CF(0, h + (k - 0.5) * w * 0.8, 0), c:Lerp(hex("2A4448"), 0.5), "Slate") end
		if at.Position.Magnitude < 300 then -- lit windows, facing the fight
			for y = 20, h - 10, 16 do
				if rng:NextNumber() < 0.35 then P(V(w * 0.5, 2, 0.5), at * CF(0, y, -w / 2 - 0.3), hex("3CFF8A"), "Neon", NEON) end
			end
		end
	end
	for i = 1, 24 do -- the storm: banks of green cloud, torn with orange
		local sz = rng:NextNumber(260, 400)
		local col = (rng:NextNumber() < 0.6 and hex("1A6A30") or hex("8A3A10")):Lerp(hex("000000"), rng:NextNumber(0.15, 0.6))
		EL(V(sz * 1.6, sz, sz), polar(i, 24, rng:NextNumber(640, 720), rng:NextNumber(280, 440), 0.1), col, "Neon").Transparency = 0.2
	end
	lightning({ hex("B8FFF0"), hex("8AFFC8"), hex("FFD8A0") }, 2.5)
end

--[[ The troll Lands, and what the hive floors on Alternia fall back on where meshes aren't allowed (see hive below). o: rock, ground, bands = { a, b }, and the land:
hills = { a, b }, sea = colour, crags = colour, forest = { trunk, leafA, leafB }, hives = { body, window }, bolts. ]]
local function alternia(o)
	return function()
		if o.skaia and not o.bare then common(hex(o.rock), hex(o.ground), { checks = 12, homeless = true }) end
		if o.skaia then -- in the Medium: Skaia, not Alternia's moons
			skaia(V(250, 210, -560), 110, 0.15)
		else
			BA(110, CF(-280, 320, -560), hex(o.green or "5AD85A"), "Neon", NEON) -- the green moon
			BA(64, CF(330, 250, -500), hex("FF8AD8"), "Neon", NEON) -- the pink one
		end
		if o.ceiling then P(V(6000, 2, 6000), CF(0, 520, 0), hex(o.ceiling), "Neon", { CastShadow = false }) end -- a bright land's whole sky
		for i = 1, 22 do -- the sky, in bands
			local col = hex(i % 2 == 0 and o.bands[1] or o.bands[2]):Lerp(BLACK, o.ceiling and rng:NextNumber(0, 0.25) or rng:NextNumber(0.35, 0.65))
			local e = EL(V(rng:NextNumber(500, 800), rng:NextNumber(40, 90), rng:NextNumber(140, 220)), polar(i, 22, rng:NextNumber(560, 700), rng:NextNumber(120, 380), 0.2), col, "Neon")
			e.Transparency = 0.15
		end
		for i = 1, 16 do -- a glow low on the horizon, so the hives stand out black against it (act5_02209)
			BA(300, polar(i, 16, 640, 40), hex(o.glow or (o.ceiling and o.bands[1]) or o.bands[2]):Lerp(BLACK, o.ceiling and 0.2 or 0.6), "Neon", { Transparency = 0.15, CastShadow = false })
		end
		if o.sea then P(V(4000, 2, 4000), CF(0, -20, 0), hex(o.sea), nil, { Transparency = 0.05 }) end
		if o.hills then
			for i = 1, 16 do EL(V(rng:NextNumber(120, 220), rng:NextNumber(40, 90), 140), polar(i, 16, rng:NextNumber(220, 330), -24, 0.2), hex(o.hills[i % 2 + 1]), "Grass") end
		end
		if o.crags then
			for i = 1, 26 do
				local at, h = polar(i, 26, rng:NextNumber(150, 300), 0, 0.15), rng:NextNumber(40, 120)
				P(V(rng:NextNumber(20, 40), h, rng:NextNumber(20, 40)), at * CF(0, h / 2 - 20, 0) * A(rng:NextNumber(-0.1, 0.1), rng:NextNumber(0, 3), rng:NextNumber(-0.1, 0.1)), hex(o.crags):Lerp(BLACK, rng:NextNumber(0, 0.4)), "Rock")
			end
		end
		if o.forest then
			for i = 1, 60 do
				local at, h = polar(i, 60, rng:NextNumber(135, 260), 0, 0.05), rng:NextNumber(26, 50)
				CY(h, rng:NextNumber(3, 6), at * CF(0, h / 2, 0), hex(o.forest[1]), "Wood")
				BA(h * rng:NextNumber(0.6, 0.9), at * CF(0, h, 0), hex(o.forest[i % 2 + 2]), "Grass")
			end
		end
		if o.hives then -- the neighbours: grey stacks with lit grid windows
			for i = 1, 14 do
				local at = polar(i + 0.5, 14, rng:NextNumber(170, 320), 0, 0.2)
				for k = 0, 2 do
					local w, h = 26 - k * 6, 34 - k * 8
					local c = at * CF((k % 2) * 8 - 4, k * 26, 0)
					P(V(w, h, w * 0.8), c * CF(0, h / 2, 0), hex(o.hives[1]), "Slate")
					P(V(w * 0.8, w, w), c * CF(0, h, 0) * A(0, math.pi / 2, 0), hex(o.hives[1]), "Slate", { Shape = Enum.PartType.Cylinder })
					if rng:NextNumber() < 0.7 then P(V(5, 5, 0.4), c * CF(0, h * 0.6, -w * 0.4 - 0.3), hex(o.hives[2]), "Neon", NEON) end
				end
			end
		end
		if o.bolts then lightning(o.bolts, 3) end
		if o.extra then o.extra() end
	end
end

--[[ Alternia, round the hives: client/Alternia paints each troll's own sky and land from their panel. ]]
local WALKS = require(Shared.Content).LANDS -- the Lands you walk about in: the same place without what is painted on a session's floor
local function hive(troll, o, plain) -- plain: what to build without meshes, if it isn't one of the trolls'
	o.bare = true
	plain = plain or alternia(o)
	return function()
		local walk = o.walk and WALKS[troll] == C.Position
		common(BLACK, BLACK, { checks = 10, homeless = true, bare = true, gate = o.gate or 128, plain = o.plain or walk })
		local c, f, mine = C, F, rng
		if o.also then o.also() end
		if o.bolts then lightning(o.bolts, 3) end
		task.spawn(function()
			local ok, err = pcall(function()
				local still = function() return F == f and f.Parent ~= nil end
				if Alternia.round(walk and troll .. "_walk" or troll, c, f, mine, still) or not still() then return end
				again = true
				plain()
				again = false
			end)
			if not ok and err ~= "left" then warn("[Arena]", troll, err) end
		end)
	end
end
BUILD.daveapt = hive("daveapt", { plain = true, gate = 150, also = function() flock(14, hex("141216"), hex("201C22"), 40, 150) end }, BUILD.daveapt)
BUILD.dirkapt = hive("dirkapt", { plain = true, gate = 160, also = function() flock(18, hex("F4F6F8"), hex("C8CDD4"), 40, 160) end }, BUILD.dirkapt)
BUILD.johnhouse = hive("johnhouse", { plain = true }, BUILD.johnhouse)
BUILD.janehouse = hive("janehouse", { plain = true }, BUILD.janehouse)
BUILD.jadehouse = hive("jadehouse", { plain = true, gate = 240 }, BUILD.jadehouse)
BUILD.roxyhouse = hive("roxyhouse", { plain = true, gate = 150 }, BUILD.roxyhouse)
BUILD.rosehouse = hive("rosehouse", { plain = true, also = meteors }, BUILD.rosehouse)
BUILD.jakeisland = hive("jakeisland", { plain = true, gate = 200, also = function() -- the sun, where it gets in (6120)
	for i, x in { -58, -8, 30, 74 } do P(V(({ 16, 30, 12, 22 })[i], 190, 1), CF(x, 60, -46 + i * 14) * A(0, 0, 0.42), hex("E8FFE0"), "Neon", { Transparency = 0.93, CastShadow = false }) end
end }, BUILD.jakeisland)
BUILD.lomax = hive("lomax", { bolts = { hex("E8E0FF"), hex("B8C8FF") } }, BUILD.lomax)
BUILD.lotak = hive("lotak", { gate = 170, bolts = { hex("B8FFF0"), hex("8AFFC8"), hex("FFD8A0") } }, BUILD.lotak)
BUILD.karkathive = hive("karkat", { rock = "3A3A40", ground = "2A4A2A", bands = { "6A2A8A", "8A1030" }, hills = { "1E4A2A", "2A5A30" }, hives = { "4A4A50", "FF7A1A" } })
BUILD.aradiahive = hive("aradia", { rock = "2A3A2A", ground = "2E5A2A", bands = { "1E5A6A", "0E2A3A" }, hills = { "2E5A2A", "1E4A24" },
	extra = function() -- ruins on the hills
		for i = 1, 10 do
			local at = polar(i, 10, rng:NextNumber(160, 240), 0, 0.2)
			for k = -1, 1 do CY(rng:NextNumber(10, 30), 6, at * CF(k * 12, 10, 0), hex("8A8270"), "Slate") end
			P(V(36, 5, 7), at * CF(0, 24, 0), hex("7A7262"), "Slate")
		end
	end })
BUILD.tavroshive = hive("tavros", { rock = "3A3A2A", ground = "34502A", bands = { "2A5A3A", "1A2A4A" }, hills = { "34502A", "2A4224" }, crags = "4A4A3A" })
BUILD.solluxhive = hive("sollux", { rock = "3A3A40", ground = "3A3A40", bands = { "8A7A10", "2A2A5A" }, hives = { "4A4A50", "FFD800" }, hills = { "2A3A2A", "333A30" } })
BUILD.nepetahive = hive("nepeta", { rock = "3A1210", ground = "4A1A16", bands = { "6A1E3A", "2A1A4A" }, crags = "6A1E1E" })
BUILD.kanayahive = hive("kanaya", { rock = "2A3A2A", ground = "2A3A2A", bands = { "1E5A3A", "1A2A3A" }, forest = { "4A4A38", "2E5A3A", "24482C" } })
BUILD.terezihive = hive("terezi", { rock = "2A2A5A", ground = "2A2A6A", bands = { "3A3AD0", "8A40C8" }, forest = { "5050D0", "C850D8", "7A40C8" } })
BUILD.vriskahive = hive("vriska", { rock = "4A1A10", ground = "5A1E10", bands = { "C8401A", "8A1A0A" }, crags = "8A2A10", green = "2A8A8A" })
BUILD.equiushive = hive("equius", { rock = "3A2A1A", ground = "4A3420", bands = { "6A3A1A", "1A2A4A" }, crags = "6A4A2A",
	extra = function() P(V(260, 4, 70), CF(0, -30, -230), BLACK) end }) -- the chasm, between him and Vriska
BUILD.gamzeehive = hive("gamzee", { rock = "5A4A20", ground = "7A6A2A", bands = { "8A208A", "C0306A" }, glow = "6A1A7A", sea = "1A3A8A" }) -- alone on the shore
BUILD.eridanhive = hive("eridan", { rock = "1E1E24", ground = "A0702A", bands = { "8A8A98", "5A5A68" }, sea = "142050", bolts = { hex("E040E0"), hex("FF60FF") } })
BUILD.feferihive = hive("feferi", { rock = "1E3A3A", ground = "1E4A4A", bands = { "0E5A6A", "0A3A4A" }, green = "3AC8A0",
	extra = function() -- light coming down through the water, and kelp
		for i = 1, 8 do P(V(18, 500, 18), polar(i, 8, rng:NextNumber(160, 300), 200, 0.3) * A(0.15, 0, 0.1), hex("8AE8E0"), "Neon", { Transparency = 0.85, CastShadow = false }) end
		for i = 1, 40 do
			local at, h = polar(i, 40, rng:NextNumber(135, 260), 0, 0.05), rng:NextNumber(30, 80)
			P(V(3, h, 3), at * CF(0, h / 2, 0) * A(rng:NextNumber(-0.1, 0.1), 0, rng:NextNumber(-0.1, 0.1)), hex("1E6A3A"), "Grass")
		end
	end })


-- The troll Lands, painted the same way (client/TrollLands); what is given here is only what stands in where meshes aren't allowed.
BUILD.lopah = hive("lopah", { skaia = true, rock = "140A0E", ground = "5A0A10", bands = { "5A2A7A", "3A1A4A" }, crags = "140A0E",
	extra = function() for i = 1, 30 do P(V(2, 0.3, rng:NextNumber(40, 90)), polar(i, 30, rng:NextNumber(130, 260), 0.2, 0.2), hex("C80A1A"), "Neon", NEON) end end }) -- the pulse in the ground
BUILD.loqam = hive("loqam", { skaia = true, rock = "5A6A7A", ground = "3A6A3A", bands = { "8A5AE8", "3A8AE8" },
	extra = function() -- mountains of quartz
		for i = 1, 22 do
			local at, h, w = polar(i, 22, rng:NextNumber(170, 320), 0, 0.15), rng:NextNumber(60, 170), rng:NextNumber(26, 50)
			P(V(w, h, w), at * CF(0, h / 2 - 10, 0) * A(rng:NextNumber(-0.2, 0.2), math.pi / 4, rng:NextNumber(-0.2, 0.2)), hex("BCE6F8"):Lerp(hex("8AB8E8"), rng:NextNumber(0, 1)), "Glass", { Transparency = 0.1 })
		end
	end })
BUILD.losaz = hive("losaz", { skaia = true, rock = "8A3A12", ground = "C8581E", bands = { "F0C020", "E07A1A" }, ceiling = "D89A1A", hills = { "D0561E", "E8902A" } })
BUILD.lobaf = hive("lobaf", { skaia = true, rock = "3A0A0A", ground = "8A1A10", bands = { "5A0A0A", "2A0606" }, crags = "3A0A0A",
	extra = function()
		for i = 1, 26 do -- fire on the horizon
			local at, h = polar(i, 26, rng:NextNumber(160, 300), 0, 0.2), rng:NextNumber(30, 80)
			for k = 0, 2 do P(V(h * 0.12, h * (1 - k * 0.3), 2), at * CF((k - 1) * h * 0.1, h * (1 - k * 0.3) / 2, 0) * A(0, 0, (k - 1) * 0.3 + rng:NextNumber(-0.1, 0.1)), hex(k == 1 and "C85A10" or "A01010"), "Neon", NEON) end -- a tongue of flame
		end
		for i = 1, 24 do -- brains, adrift
			local at = polar(i, 24, rng:NextNumber(120, 300), rng:NextNumber(40, 160), 0.3)
			local m = Instance.new("Model")
			for s = -1, 1, 2 do B.ellipsoid(V(5, 6, 9), hex("F0A0B8"), C * at * CF(s * 2.4, 0, 0), m) end
			m.Parent = F
			bob(m, 4, 0.4)
		end
	end })
BUILD.lolcat = hive("lolcat", { skaia = true, rock = "D8D8E0", ground = "F0F0F6", bands = { "FFE020", "FFF0A0" }, ceiling = "E8C810", glow = "F0D020", hills = { "F0F0F6", "E0E0EA" },
	extra = function() for i = 1, 14 do P(V(20, 20, 20), polar(i, 14, rng:NextNumber(150, 260), rng:NextNumber(0, 30), 0.3) * A(0, rng:NextNumber(0, 1), 0), hex("F8F8FC"), "Sand") end end }) -- sugar cubes the size of houses
BUILD.lotaf = hive("lotaf", { skaia = true, rock = "1E4A2A", ground = "2E6A2A", bands = { "1E8A7A", "0E5A5A" }, ceiling = "0A4A42", glow = "1E8A7A", hills = { "2E6A2A", "3A8A2E" },
	extra = function() -- the synapses: green nodes in the sky, energy running between them
		local last
		for i = 1, 18 do
			local at = polar(i, 18, rng:NextNumber(380, 520), rng:NextNumber(140, 300), 0.2)
			EL(V(70, 36, 10), at, hex("3AB07A"), "Neon")
			if last then P(V(1.2, 1.2, (at.Position - last).Magnitude), CF((at.Position + last) / 2, at.Position), hex("5AC0A0"), "Neon", NEON) end
			last = at.Position
		end
	end })
BUILD.lomat = hive("lomat", { skaia = true, rock = "8A3A6A", ground = "C88A5A", bands = { "F08A5A", "E0508A" }, ceiling = "E8A06A", glow = "F0B07A", sea = "2A9AB0",
	extra = function() -- islands of pink rock, green on top
		for i = 1, 14 do
			local at, h, w = polar(i, 14, rng:NextNumber(180, 380), -20, 0.2), rng:NextNumber(30, 80), rng:NextNumber(30, 60)
			CY(h, w, at * CF(0, h / 2, 0), hex("C04A8A"), "Rock")
			BA(w * 1.1, at * CF(0, h, 0), hex("4A8A2A"), "Grass")
		end
	end })
BUILD.locas = hive("locas", { skaia = true, rock = "0A1A2A", ground = "102A40", bands = { "0E2A4A", "081A2A" }, crags = "123048",
	extra = function() for i = 1, 12 do P(V(3, 200, 3), polar(i, 12, rng:NextNumber(150, 260), 80, 0.3), hex("40E0F0"), "Neon", { Transparency = 0.3, CastShadow = false }) end end }) -- falling water
BUILD.lotam = hive("lotam", { skaia = true, rock = "2A1A4A", ground = "4A2A6A", bands = { "E8A02A", "8A2A9A" }, hills = { "4A2A8A", "6A2A9A" },
	extra = function()
		for i = 1, 20 do -- the sunburst behind everything
			P(V(30, 900, 2), CF(0, -60, -700) * A(0, 0, (i - 10.5) * 0.15) * CF(0, 450, 0), hex(i % 2 == 0 and "E8A02A" or "C85A1A"), "Neon", { CastShadow = false })
		end
		for i = 1, 16 do -- tents on the hills
			local at, h = polar(i, 16, rng:NextNumber(150, 260), 0, 0.2), rng:NextNumber(30, 60)
			for k = 0, 3 do CY(h / 4, h * (0.8 - k * 0.2), at * CF(0, h / 8 + k * h / 4, 0), hex(k % 2 == 0 and "4A2A9A" or "E8E0F0"), "Fabric") end
		end
	end })
BUILD.lodag = hive("lodag", { skaia = true, rock = "2A6A2A", ground = "3A9A2A", bands = { "3A6AE8", "E8F0FF" }, ceiling = "4A8AE8", hills = { "3A9A2A", "4AB03A" } })

function BUILD.lowas() -- wind and shade: indigo hills, oil pipes, trees of pale light and dead brown giants
	local rock, hill, leaf = hex("16203C"), hex("1E2C54"), hex("86B8FF")
	common(rock, hex("22335E"), { checks = 16 })
	sky("2E56C0", "3A3AA8", "2C78B8")
	skaia(V(250, 190, -560), 110, 0.25)
	for i = 1, 11 do EL(V(rng:NextNumber(110, 170), rng:NextNumber(46, 96), 120), polar(i, 11, rng:NextNumber(220, 285), -26, 0.2), hill:Lerp(rock, i % 3 * 0.3), "Slate") end
	for i = 1, 6 do -- pipes that go nowhere, still running
		local at, h = polar(i + 0.4, 6, rng:NextNumber(150, 190), 0, 0.2), rng:NextNumber(40, 74)
		local c = hex(i % 2 == 0 and "41618F" or "5A7CA8")
		CY(h + 20, 9, at * CF(0, h / 2 - 10, 0), c, "Metal")
		BA(10.5, at * CF(0, h, 0), c, "Metal")
		P(V(26, 9, 9), at * CF(13, h, 0), c, "Metal", { Shape = Enum.PartType.Cylinder })
		P(V(3, 11.5, 11.5), at * CF(25, h, 0), c:Lerp(PAPER, 0.25), "Metal", { Shape = Enum.PartType.Cylinder })
		P(V(0.4, 8, 8), at * CF(26.6, h, 0), leaf, "Neon", { Shape = Enum.PartType.Cylinder, CastShadow = false })
		for r = 1, 2 do CY(2, 11, at * CF(0, h * r / 3, 0), c:Lerp(PAPER, 0.2), "Metal") end
	end
	local function bar(a, b, w, c, mat, props) P(V(w, w, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), c, mat, props) end
	for i = 1, 16 do -- pale trees with no leaves, only light (3295)
		local at, h = polar(i, 16, rng:NextNumber(134, 190), -3, 0.2), rng:NextNumber(20, 38)
		local top = at * V(rng:NextNumber(-2, 2), h * 0.5, 0)
		bar(at.Position, top, 2.2, "1FA890", "SmoothPlastic")
		for k = 0, 3 do
			local a = k * 1.6 + i
			local mid = top + V(math.cos(a) * h * 0.2, h * 0.22, math.sin(a) * h * 0.2)
			bar(top, mid, 1.4, "1FA890", "SmoothPlastic")
			for j = -1, 1, 2 do bar(mid, mid + V(math.cos(a + j * 0.6) * h * 0.2, h * 0.28, math.sin(a + j * 0.6) * h * 0.2), 0.8, "3CF0D0", "Neon", NEON) end
		end
	end
	for i = 1, 5 do -- and the giants: bare brown trunks, snapped off up in the cloud (3291, 3294)
		local at, h, d = polar(i + 0.1, 5, 210, -10, 0.15), rng:NextNumber(80, 130), rng:NextNumber(18, 26)
		for k = 0, 2 do CY(h * 0.36, d * (1.1 - k * 0.16), at * CF(0, h * (0.17 + k * 0.33), 0), k == 1 and "5E3E28" or "6E4A30", "Wood") end
		for k = 0, 8 do
			local a = at * A(0, k / 9 * math.pi * 2, 0)
			P(V(d * 0.16, h * 0.96, d * 0.2), a * CF(0, h * 0.48, -d * 0.49) * A(0.016, 0, 0), "452C1C", "Wood")
			P(V(d * 0.26, d * (0.8 + k % 3 * 0.5), d * 0.14), a * CF(0, h + d * 0.3, -d * 0.3), k % 2 == 0 and "6E4A30" or "8A6244", "Wood", { Shape = Enum.PartType.Wedge })
			if k % 2 == 0 then P(V(d * 0.3, d * 0.7, d * 1.2), a * CF(0, 8 + d * 0.3, -d * 0.95), "5E3E28", "Wood", { Shape = Enum.PartType.Wedge }) end
		end
		for k = 0, 2 do
			local a = at * A(0, k * 2.2 + i, 0)
			local from, mid = a * V(0, h * (0.6 + k * 0.12), 0), a * V(0, h * (0.72 + k * 0.12), -d * 1.8)
			bar(from, mid, d * 0.2, "5E3E28", "Wood")
			bar(mid, a * V(d * 0.7, h * (0.9 + k * 0.1), -d * 2.7), d * 0.11, "5E3E28", "Wood")
			bar(mid, a * V(-d * 0.8, h * (0.82 + k * 0.1), -d * 2.8), d * 0.09, "5E3E28", "Wood")
		end
	end
	for i = 1, 7 do GL(polar(i, 7, 420, rng:NextNumber(60, 190), 0.3), 320, i % 2 == 0 and hex("3C62C8") or hex("5A3CA8"), 0.55) end
	local flies = P(V(200, 10, 200), CF(0, 8, 0), PAPER, nil, { Transparency = 1 })
	K.emitter(flies, leaf, 16, 5, 2, 0.34, 180)
end

function BUILD.lohac() -- heat and clockwork: the whole land is a machine standing in lava
	local rock, brass, iron = hex("2A1210"), hex("B07A3C"), hex("4A2A22")
	common(rock, hex("4A1C14"), { checks = 12, gate = 130 })
	sky("C8340C", "8A1C10", "E06A1A")
	P(V(1500, 2, 1500), CF(0, -30, 0), "FF5412", "Neon", { CastShadow = false })
	for i = 1, 26 do -- crust drifting on the lava
		local s = rng:NextNumber(40, 120)
		CY(3, s, polar(i, 26, rng:NextNumber(190, 520), -29, 0.4), rock:Lerp(BLACK, rng:NextNumber(0, 0.4)), "Basalt", NEON)
	end
	for i, g in { { 0.6, 190, 92, 8, 0.16 }, { 1.7, 205, 64, 20, -0.24 }, { 2.9, 210, 120, -4, 0.11 }, { 4.2, 190, 70, 14, -0.2 }, { 5.3, 215, 100, 2, 0.14 }, { 5.95, 180, 44, 48, -0.36 }, { 3.5, 176, 38, 58, 0.4 }, { 1.15, 174, 34, 62, 0.44 } } do
		local at = CFrame.lookAt(V(math.cos(g[1]) * g[2], g[4], math.sin(g[1]) * g[2]), V(0, g[4], 0))
		turn(K.gear(C * at, g[3], i % 2 == 0 and brass or brass:Lerp(iron, 0.5), iron, F, 6 + i % 3 * 2), g[5])
		if i <= 5 then CY(g[3] * 0.5 + 60, 7, at * CF(0, -g[3] * 0.25 - 30, 6), iron, "Metal") end
	end
	for i = 1, 5 do -- foundry stacks with lava pouring out of their sides
		local at, h = polar(i + 0.15, 5, 255, -30, 0.1), rng:NextNumber(90, 150)
		CY(h, 26, at * CF(0, h / 2, 0), iron, "Brick")
		CY(5, 31, at * CF(0, h, 0), brass, "Metal")
		for r = 1, 3 do CY(3, 28, at * CF(0, h * r / 4, 0), brass:Lerp(iron, 0.4), "Metal") end
		P(V(9, h * 0.72, 2), at * CF(0, h * 0.36, -13.4), "FF8A2A", "Neon", NEON)
		P(V(13, 4, 5), at * CF(0, h * 0.73, -14), iron, "Metal")
		local top = P(V(16, 1, 16), at * CF(0, h + 3, 0), rock, nil, { Transparency = 1 })
		K.emitter(top, hex("5A3A38"), 7, 9, 14, 16, 12, { LightEmission = 0, LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Top })
	end
	for i = 1, 7 do GL(polar(i, 7, 440, rng:NextNumber(10, 90), 0.3), 380, i % 3 == 0 and hex("FFB03A") or hex("E0380C"), 0.5) end
	local ash = P(V(260, 2, 260), CF(0, -4, 0), PAPER, nil, { Transparency = 1 })
	K.emitter(ash, hex("FF9A3C"), 40, 6, 12, 0.4, 25, { EmissionDirection = Enum.NormalId.Top })
	-- a chain of metronomes keeps the time the land is wasting
	for i = -1, 1, 2 do
		local pivot = C * CF(i * 60, 74, -150)
		CY(60, 4, CF(i * 60, 44, -150), iron, "Metal")
		local m = Instance.new("Model")
		K.part(V(2, 60, 2), pivot * CF(0, -30, 0), brass, "Metal", m)
		K.cyl(5, 18, pivot * CF(0, -60, 0) * A(math.pi / 2, 0, 0), brass, "Metal", m)
		m.WorldPivot, m.Parent = pivot, F
		table.insert(steps, function(t) m:PivotTo(pivot * A(0, 0, math.sin(t * 1.6) * 0.5 * i)) end)
	end
end
BUILD.lohac = hive("lohac", { gate = 150, walk = true, also = function()
	local ash = P(V(260, 2, 260), CF(0, -4, 0), PAPER, nil, { Transparency = 1 })
	K.emitter(ash, hex("FF9A3C"), 30, 6, 12, 0.4, 25, { EmissionDirection = Enum.NormalId.Top })
end }, BUILD.lohac)

function BUILD.lofaf() -- frost and frogs: a frozen forest, a temple, and the sky on fire in green
	local rock, snow, pine = hex("34506E"), hex("CFE0F2"), hex("1E5A4A")
	common(rock, snow:Lerp(rock, 0.2), { checks = 14, gate = 124 })
	for i = 1, 11 do EL(V(rng:NextNumber(120, 180), rng:NextNumber(50, 120), 130), polar(i, 11, rng:NextNumber(230, 300), -30, 0.2), snow:Lerp(rock, 0.2 + i % 3 * 0.22), "Snow") end
	for i = 1, 24 do K.pine(C * polar(i, 24, rng:NextNumber(132, 200), -3, 0.14), rng:NextNumber(26, 56), pine:Lerp(rock, i % 3 * 0.2), snow, F) end
	for i = 1, 12 do -- the old trunks, going up out of sight, white boughs low down on them
		local at, h, d = polar(i + 0.3, 12, rng:NextNumber(150, 205), -4, 0.2), rng:NextNumber(110, 170), rng:NextNumber(9, 15)
		CY(h, d, at * CF(0, h / 2, 0), i % 2 == 0 and "14604C" or "0F4C3E", "Wood")
		for k = 0, 5 do P(V(0.8, h * 0.96, 0.8), at * A(0, k * 1.05, 0) * CF(0, h * 0.48, -d * 0.48), k % 2 == 0 and "0A362C" or "23886C") end
		for k = 0, 3 do P(V(d * 0.4, d * 0.7, d), at * A(0, k * 1.57 + 0.6, 0) * CF(0, d * 0.3, -d * 0.8), "0F4C3E", "Wood", { Shape = Enum.PartType.Wedge }) end
		EL(V(d * 2.6, d * 0.6, d * 2.6), at, snow, "Snow")
		for k = -1, 1, 2 do
			local b = at * CF(k * d * 0.4, h * (0.2 + 0.05 * k), -d * 0.3) * A(0, 0, k * -0.7)
			P(V(1.2, 16, 1.2), b * CF(0, 8, 0), "DCE8F8") P(V(0.8, 9, 0.8), b * CF(0, 10, 0) * A(0.5, 0, k * 0.7) * CF(0, 4, 0), "DCE8F8")
		end
	end
	for i = 1, 9 do -- glacier teeth with light in them
		local at, h = polar(i + 0.5, 9, rng:NextNumber(150, 215), -4, 0.2), rng:NextNumber(34, 78)
		P(V(h * 0.2, h, h * 0.2), at * CF(0, h * 0.4, 0) * A(rng:NextNumber(-0.25, 0.25), i, rng:NextNumber(-0.25, 0.25)), "9FDCFF", "Glass", { Transparency = 0.25, CastShadow = false })
		P(V(h * 0.07, h * 0.8, h * 0.07), at * CF(0, h * 0.36, 0) * A(0, i, 0.05), "BFF4FF", "Neon", { Transparency = 0.3, CastShadow = false })
	end
	sky("1E7A8C", "28609C", "1E8C6C")
	local temple = CF(0, -4, -196) -- the frog temple, stepped and lit from its own doorway
	for i = 0, 5 do P(V(128 - i * 19, 11, 92 - i * 13), temple * CF(0, 5.5 + i * 11, 0), i % 2 == 0 and hex("8FA4B8") or hex("7A90A8"), "Slate") end
	P(V(20, 66, 12), temple * CF(0, 33, 42), "5C728C", "Slate")
	P(V(14, 24, 1), temple * CF(0, 16, 48.6), GREEN, "Neon", NEON)
	for s = -1, 1, 2 do K.column(C * temple * CF(s * 20, 0, 52), 36, 6, hex("A8BCCE"), F) end
	K.frog(C * temple * CF(0, 66, 0) * A(0, math.pi, 0), 5, hex("3E8E3A"), F)
	for i = 1, 5 do -- the aurora: wide ribbons that breathe
		local holder = P(V(1, 1, 1), CF(0, 190 + i * 18, -320 + i * 34), PAPER, nil, { Transparency = 1 })
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position, a.Parent, b.Parent = V(-420, rng:NextNumber(-30, 30), i * 20), V(420, rng:NextNumber(-30, 30), -i * 20), holder, holder
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.Segments, beam.FaceCamera = a, b, 60, 90, 40, true
		beam.Color = ColorSequence.new(hex("5CFFB0"), i % 2 == 0 and hex("40DDE2") or hex("8D7CEB"))
		beam.Transparency, beam.LightEmission, beam.LightInfluence = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(0.6, 0.82), NumberSequenceKeypoint.new(1, 1) }), 1, 0
		beam.Parent = holder
		table.insert(steps, function(t) beam.CurveSize0, beam.CurveSize1 = math.sin(t * 0.13 + i) * 190, math.cos(t * 0.1 + i * 2) * 190 end)
	end
	skaia(V(-320, 220, -620), 120, 0.3)
	for i = 1, 6 do GL(polar(i, 6, 430, rng:NextNumber(40, 150), 0.3), 330, i % 2 == 0 and hex("2E8FB0") or hex("3C5CB8"), 0.6) end
end

local function colours()
	local cloud = P(V(220, 1, 220), CF(0, 62, 0), PAPER, nil, { Transparency = 1 }) -- the land's own colours in the rain
	for i, c in { "FF8FB8", "FFE08A", "8FE8C8", "9FB8FF" } do
		K.emitter(cloud, hex(c), 34, 1.1, 78, 0.14, 0, { EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(3) })
	end
end
function BUILD.lolar() -- light and rain: white ruins on a shallow sea, and every colour falling
	local sand, sea, stone = hex("D8CCD8"), hex("3A4E88"), hex("E6DEEA")
	common(hex("6C5E86"), sand, { checks = 12 })
	P(V(1500, 2, 1500), CF(0, -24, 0), sea, "Glass", { Reflectance = 0.25, Transparency = 0.05, CastShadow = false })
	for i = 1, 10 do -- sandbars and the turtles' broken temples
		local at = polar(i, 10, rng:NextNumber(185, 270), -23, 0.2)
		CY(4, rng:NextNumber(50, 90), at, sand:Lerp(hex("B8A0D0"), i % 3 * 0.2), "Sand")
		for k = -1, 1, 2 do K.column(C * at * CF(k * 11, 2, 0) * A(0, 0, rng:NextNumber(-0.05, 0.05)), rng:NextNumber(24, 58), 6, stone, F) end
		if i % 2 == 0 then P(V(34, 6, 9), at * CF(0, 34, 0) * A(0, 0, rng:NextNumber(-0.2, 0.2)), stone, "Marble") end
	end
	sky("B85AA0", "6A5AC0", "D0886A", "4A78C0")
	local band = { "FF6A8A", "FFA85A", "FFE36A", "7AF09A", "62C8FF", "A88AFF" }
	for i, c in band do -- two ends of a rainbow standing in the sea
		local holder = P(V(1, 1, 1), CF(0, -30, -330), PAPER, nil, { Transparency = 1 })
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		local r = 330 - i * 11
		a.CFrame, b.CFrame = CF(-r, 0, 0) * A(0, 0, math.pi / 2), CF(r, 0, 0) * A(0, 0, math.pi / 2)
		a.Parent, b.Parent = holder, holder
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1, beam.CurveSize0, beam.CurveSize1 = a, b, r * 1.3, -r * 1.3
		beam.Width0, beam.Width1, beam.Segments, beam.FaceCamera, beam.Color = 11, 11, 50, true, ColorSequence.new(hex(c))
		beam.Transparency, beam.LightEmission, beam.LightInfluence = NumberSequence.new(0.62), 0.8, 0
		beam.Parent = holder
	end
	for i = 1, 6 do -- shafts of light between the clouds
		local at = polar(i, 6, 190, 170, 0.3)
		local holder = P(V(1, 1, 1), at, PAPER, nil, { Transparency = 1 })
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		b.Position = V(20, -200, 30)
		a.Parent, b.Parent = holder, holder
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.FaceCamera, beam.LightEmission, beam.LightInfluence = a, b, 10, 50, true, 1, 0
		beam.Color, beam.Transparency = ColorSequence.new(hex("FFE8A8")), NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.82), NumberSequenceKeypoint.new(1, 1) })
		beam.Parent = holder
	end
	if not again then colours() end
	skaia(V(330, 210, -520), 130, 0.1)
	for i = 1, 8 do GL(polar(i, 8, 430, rng:NextNumber(40, 190), 0.3), 350, hex(({ "E88AC8", "8A7CF0", "FFB88A", "62A8F0" })[i % 4 + 1]), 0.58) end
end
BUILD.lolar = hive("lolar", { walk = true, also = colours }, BUILD.lolar)

--[[ The two dream moons: the paved square is the top of a small ball with the kingdom's city standing out of it on every side, and the
chain goes up to the planet overhead (client/Moons has the panels and the buildings). The plain ball shows until the city is up. ]]
local function dreamMoon(realm, planetAt, r)
	local tone, c, f = Moons.TONE[realm], C, F
	P(V(233, 14, 233), CF(0, -7.4, 0), tone.shade, "Marble", NEON)
	BA(840, CF(0, -426, 0), tone.deep, nil, NEON)
	local mine = rng
	task.spawn(function()
		local ok, err = pcall(function()
			Moons.city(realm, c, f, mine, function() return F == f and f.Parent ~= nil end)
			if F == f then Moons.planet(realm, c * V(40, -30, -210), c * planetAt, r, 30, f) end
		end)
		if not ok and err ~= "left" then warn("[Arena]", realm, err) end
	end)
end
function BUILD.prospit() -- the golden moon, close enough to Skaia to see the future in its clouds
	common(hex("7A5A20"), hex("C89A34"), { checks = 14, plain = true, homeless = true, bare = true, gate = 138 })
	sky("2A1402", "1C0C02", "341A04")
	for i = -5, 4 do for j = -5, 4 do -- the floor is a board here too, inlaid gold on gold
		if (i + j) % 2 == 0 then P(V(22.6, 0.2, 22.6), CF(i * 23 + 11.5, 0.02, j * 23 + 11.5), "E8AC24", nil, NEON) end
	end end
	local plain = BA(380, CF(-420, 250, -640), Color3.fromRGB(74, 120, 190), "Neon", NEON)
	GL(CF(-420, 250, -640), 800, Color3.fromRGB(110, 180, 255), 0.6)
	local c, f = C, F
	task.spawn(function()
		local at = V(-420, 250, -640)
		local p = Moons.put("prospit", "skaia", c * CFrame.lookAt(at, V(0, 0, 0)), 1.9, f)
		if p then p.Material = Enum.Material.Neon plain:Destroy() end
	end)
	dreamMoon("prospit", V(270, 330, -520), 150)
end
function BUILD.derse() -- the purple moon: needles under a black sky, and the things past the edge that whisper to its dreamers
	common(hex("1C1034"), hex("3C2266"), { checks = 14, plain = true, homeless = true, bare = true, gate = 142 })
	sky("12041E", "0C0418", "180626")
	for i = -5, 4 do for j = -5, 4 do -- violet checks, as in its halls (page 7465)
		if (i + j) % 2 == 0 then P(V(22.6, 0.2, 22.6), CF(i * 23 + 11.5, 0.02, j * 23 + 11.5), "8450BC", nil, NEON) end
	end end
	dreamMoon("derse", V(270, 330, -520), 150)
	for k = 1, 6 do -- the horrorterrors of the Furthest Ring, reaching
		local base = polar(k + 0.3, 6, 400, -110, 0.2)
		local seg = {}
		for i = 1, 13 do seg[i] = BA(50 - i * 3, base, hex("1E1038"):Lerp(hex("5A2E90"), i / 13), "SmoothPlastic", NEON) end
		local eye = BA(7, base, hex("E8D8FF"), "Neon", NEON)
		local home, seed = C * base, k * 1.7
		table.insert(steps, function(t)
			local cf = home
			for i, s in seg do
				cf *= CF(0, 27 - i * 1.5, 0) * A(math.sin(t * 0.35 + seed + i * 0.42) * 0.13 + 0.02, 0, math.cos(t * 0.27 + seed + i * 0.5) * 0.13)
				s.CFrame = cf
				if i == 9 then eye.CFrame = cf * CF(0, 0, -12) end
			end
		end)
	end
end

function BUILD.veil() -- the belt of meteors: black sky, not a star in it, and a lab on a rock (client/Veil)
	common(hex("3A3A3E"), hex("6A6A6E"), { checks = 10, homeless = true, bare = true, gate = 128 })
	local stand = BA(840, CF(0, -422, 0), hex("6A6A6E"), "Slate", NEON) -- the meteor, until the real one is up
	local c, f, mine = C, F, rng
	task.spawn(function()
		local ok, err = pcall(function()
			if Veil.round(c, f, mine, function() return F == f and f.Parent ~= nil end, bob) then stand:Destroy() end
		end)
		if not ok and err ~= "left" then warn("[Arena] veil", err) end
	end)
end

local function memories()
	local pastel = { "FFC8E4", "C8E8FF", "DCFFD0", "FFF0C0", "E0CCFF" }
	for i = 1, 12 do
		local at, d = C * polar(i, 12, rng:NextNumber(150, 215), rng:NextNumber(4, 80), 0.15), rng:NextNumber(40, 66)
		local m = Instance.new("Model")
		local shell = K.ball(d, at, hex(pastel[i % 5 + 1]), "SmoothPlastic", m, { Transparency = 0.78, CastShadow = false })
		m.PrimaryPart = shell
		K.cyl(2, d * 0.7, at * CF(0, -d * 0.22, 0), hex(pastel[(i + 2) % 5 + 1]), "SmoothPlastic", m)
		local inside = at * CF(0, -d * 0.2, 0)
		local what = i % 6
		if what == 0 then K.piece("queen", d * 0.06, INK, inside, m)
		elseif what == 1 then K.gear(inside * CF(0, d * 0.22, 0), d * 0.36, hex("B07A3C"), INK, m)
		elseif what == 2 then K.pine(inside, d * 0.5, hex("3E9A6A"), PAPER, m)
		elseif what == 3 then K.frog(inside, d * 0.04, hex("5CBF4A"), m)
		elseif what == 4 then K.tower(inside, d * 0.32, d * 0.1, hex("5A3A94"), hex("D0A8FF"), false, m)
		else K.piece("knight", d * 0.07, PAPER, inside, m) end
		m.Parent = F
		bob(m, 5, 0.3)
	end
end
function BUILD.dreambubble() -- other people's memories, each in its own bubble
	common(hex("8A78B0"), hex("E8DCF8"), { checks = 26, homeless = true })
	sky("B45AA8", "5A78C8", "8458C8", "C08A68")
	if not again then memories() end
	for i = 1, 8 do GL(polar(i, 8, 420, rng:NextNumber(0, 190), 0.3), 380, hex(({ "FF9ADC", "8AB8FF", "B08AFF", "FFD09A" })[i % 4 + 1]), 0.5) end
	skaia(V(0, 260, -640), 190)
end
BUILD.dreambubble = hive("dreambubble", { also = memories }, BUILD.dreambubble)

-- The horrorterrors: they have no shape to speak of, so all there is of them is arms, a little darker than the dark is, that come up from below and
-- never hurry. Each is one chain of parts bent afresh ten times a second.
local function horror(at, long, thick, lean, seed)
	local n, seg = 11, long / 11
	local parts = {}
	for i = 1, n do
		local w = thick * (1 - (i - 1) / n) ^ 0.8 + thick * 0.06
		parts[i] = CY(seg * 1.25, w, CF(), i % 3 == 0 and hex("3A2C62") or hex("2C2150"), "SmoothPlastic", NEON)
		if i > 3 and i < 11 then -- the pale side of it
			local s = BA(w * 0.42, CF(), hex("5B4A86"), "SmoothPlastic", NEON)
			parts[i + n] = s
		end
	end
	local last = -1
	table.insert(steps, function(t)
		if t - last < 0.1 then return end
		last = t
		local cf = C * at
		for i = 1, n do
			local k = i / n
			cf *= A((lean / n) * (0.4 + k * 1.4) + math.sin(t * 0.23 + seed + k * 3.4) * 0.13 * (0.3 + k), 0, math.cos(t * 0.19 + seed * 2 + k * 2.6) * 0.12 * (0.3 + k))
			parts[i].CFrame = cf * CF(0, seg / 2, 0) * A(0, 0, math.pi / 2)
			local s = parts[i + n]
			if s then s.CFrame = cf * CF(0, seg / 2, -parts[i].Size.Y * 0.36) end
			cf *= CF(0, seg, 0)
		end
	end)
end

function BUILD.dreams() -- the Furthest Ring (server/Dreams): nothing at all, a great way in every direction, with bubbles in it, and what lives there
	sky("1E1440", "140E2C", "2A1A54", "10203A")
	for i = 1, 9 do horror(polar(i, 9, rng:NextNumber(250, 380), rng:NextNumber(-190, -130), 0.25), rng:NextNumber(300, 470), rng:NextNumber(24, 44), rng:NextNumber(0.9, 2.1), i * 1.7) end
	for i = 1, 5 do horror(polar(i + 0.5, 5, 420, 330, 0.3) * A(math.pi, 0, 0), rng:NextNumber(220, 320), rng:NextNumber(18, 30), rng:NextNumber(-1.6, -0.8), i * 2.3) end -- and down from above
	local pastel = { "FFC8E4", "C8E8FF", "DCFFD0", "FFF0C0", "E0CCFF" }
	for i = 1, 16 do
		local at, d = C * polar(i, 16, rng:NextNumber(230, 420), rng:NextNumber(-90, 170), 0.15), rng:NextNumber(30, 70)
		local m = Instance.new("Model")
		m.PrimaryPart = K.ball(d, at, hex(pastel[i % 5 + 1]), "SmoothPlastic", m, { Transparency = 0.8, CastShadow = false })
		local inside, what = at * CF(0, -d * 0.2, 0), i % 5
		if what == 0 then K.piece("king", d * 0.06, INK, inside, m) -- silhouettes: someone else's war, far away
		elseif what == 1 then K.pine(inside, d * 0.5, hex("2E6A4A"), PAPER, m)
		elseif what == 2 then K.tower(inside, d * 0.32, d * 0.1, hex("5A3A94"), hex("D0A8FF"), false, m)
		elseif what == 3 then K.gear(inside * CF(0, d * 0.22, 0), d * 0.36, hex("B07A3C"), INK, m)
		else K.piece("knight", d * 0.07, PAPER, inside, m) end
		m.Parent = F
		bob(m, 6, 0.2)
	end
	for i = 1, 10 do BA(rng:NextNumber(1, 2), polar(i, 10, rng:NextNumber(420, 560), rng:NextNumber(60, 300), 0.3), PAPER, "Neon", NEON) end -- hardly any stars this far out
	fallingChecks(22, 320)
end

function BUILD.battlefield() -- the centre of everything: a war on rolling squares under Skaia's own sky
	common(hex("4A5A78"), hex("8898B8"), { checks = 20, plain = true, homeless = true, gate = 150 })
	for i = -6, 6 do
		for j = -6, 6 do
			local x, z = i * 48, j * 48
			local r = math.max(math.abs(x), math.abs(z))
			if r < 140 then continue end
			local y = -26 + (r - 140) * 0.1 + math.sin(i * 1.1) * 12 + math.cos(j * 0.9) * 14
			P(V(48, 60, 48), CF(x, y - 30, z) * A(math.cos(j * 0.9 + 1) * 0.1, 0, math.sin(i * 1.1 + 1) * -0.1), (i + j) % 2 == 0 and hex("D8DCE8") or hex("20202C"), "Marble", NEON)
		end
	end
	sky("2C78C8", "3A54B0", "3CA0D8")
	local KIND = { "pawn", "rook", "knight", "bishop", "pawn", "queen", "pawn", "king", "knight", "rook" }
	for i, kind in KIND do -- armies on the hills, facing each other across the fight
		local white = i % 2 == 0
		local at = polar(i, #KIND, rng:NextNumber(170, 230), 0, 0.15)
		K.piece(kind, rng:NextNumber(7, 13), white and PAPER or hex("3A3652"), C * at * CF(0, -8, 0), F)
	end
	for s = -1, 1, 2 do -- a castle each
		local at, stone = CF(s * 190, 6, -190) * A(0, math.pi + s * 0.7, 0), s == 1 and hex("E0E2EC") or hex("5A5480")
		local roof = s == 1 and hex("9AA0B8") or hex("3E3860")
		for k, q in { { -36, 90, 24 }, { 36, 84, 24 }, { 0, 124, 26 }, { -19, 104, 15 }, { 20, 110, 15 }, { -52, 62, 14 }, { 53, 58, 14 } } do -- towers, each with a spire and four little ones
			local t = at * CF(q[1], 0, k > 2 and k < 6 and 10 or 0)
			P(V(q[3], q[2], q[3]), t * CF(0, q[2] / 2 - 5, 0), stone, "Marble")
			P(V(q[3] + 3, 3, q[3] + 3), t * CF(0, q[2] - 6, 0), roof, "Marble")
			K.spike(C * t * CF(0, q[2] - 4.5, 0), q[3] * 0.92, q[3] * 2.5, roof, "Slate", F)
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do K.spike(C * t * CF(x * q[3] / 2, q[2] - 4.5, z * q[3] / 2), 4, 12, stone, "Marble", F) end
				P(V(2.4, 7, 0.5), t * CF(x * q[3] * 0.2, q[2] * (0.62 + x * 0.12), -q[3] / 2 - 0.2), s == 1 and "7CC8FF" or "FFD24A", "Neon", NEON)
			end
		end
		P(V(104, 50, 14), at * CF(0, 22, 0), stone, "Marble")
		for x = -10, 10 do P(V(3.4, 5, 3), at * CF(x * 5, 49, -5.6), stone, "Marble") end
		P(V(16, 26, 1), at * CF(0, 10, -7.2), "0C0B14") CY(1, 16, at * CF(0, 23, -7.2) * A(math.pi / 2, 0, 0), "0C0B14")
	end
	for i = 1, 12 do -- clouds that show you things if you look for too long
		local m = Instance.new("Model")
		local at = C * polar(i, 12, rng:NextNumber(260, 420), rng:NextNumber(110, 230), 0.2)
		for k = -1, 1 do
			local c = B.ellipsoid(V(90 - math.abs(k) * 24, 34, 40), "E4F0FF", at * CF(k * 34, math.abs(k) * -5, 0), m)
			c.Transparency, c.CastShadow, c.CanQuery = 0.25, false, false
			c.Color = hex("4A78B0")
		end
		m.WorldPivot, m.Parent = at, F
		bob(m, 6, 0.12)
	end
	for i = 1, 7 do GL(polar(i, 7, 440, rng:NextNumber(60, 220), 0.3), 420, i % 2 == 0 and hex("4AA8FF") or hex("7CD0FF"), 0.5) end
	local nextRock = 0
	table.insert(steps, function(t) -- the Reckoning, far off
		if t < nextRock then return end
		nextRock = t + 2.5 + math.random() * 3
		local from = V(math.random(-400, 400), 320, -420)
		local to = from + V(math.random(-160, 160), -330, math.random(-60, 60))
		local p = P(V(7, 7, 34), CFrame.lookAt(from, to), "FF9A4A", "Neon", NEON)
		TweenService:Create(p, TweenInfo.new(1.8, Enum.EasingStyle.Linear), { CFrame = C * CFrame.lookAt(to, to + (to - from)) }):Play()
		Debris:AddItem(p, 1.8)
	end)
end

function BUILD.rooftop() -- [S] Dave: Strife: a sun wound into a spiral over Houston, and crows in the air (the roof is server/Training)
	sky("E8401A", "F07A1E", "C8241A", "FFB02A")
	-- the spiral sun, huge and low behind the drill: a red disc with an arm of yellow into orange wound round it, turning slowly
	local sun = C * CF(0, 120, -560)
	K.cyl(2, 400, sun * CF(0, 0, -6) * A(math.pi / 2, 0, 0), hex("C42A18"), "Neon", F, NEON)
	K.cyl(1, 440, sun * CF(0, 0, -8) * A(math.pi / 2, 0, 0), hex("6A140E"), "Neon", F, NEON)
	local spin = Instance.new("Model")
	local turns, R, n, prev = 3.2, 190, 170, nil
	local yellow, orange, red = hex("FFE25A"), hex("FF8A1E"), hex("FF4A1A")
	for i = 0, n do
		local k = i / n
		local th = k * turns * math.pi * 2
		local pt = V(math.cos(th), math.sin(th), 0) * R * k
		if prev then
			local w, dir = 3 + k * 20, (pt - prev).Unit
			local col = k < 0.5 and yellow:Lerp(orange, k * 2) or orange:Lerp(red, (k - 0.5) * 2)
			K.part(V(w, (pt - prev).Magnitude + w * 0.4, 1), sun * CFrame.fromMatrix((pt + prev) / 2, dir:Cross(V(0, 0, 1)).Unit, dir), col, "Neon", spin, NEON)
		end
		prev = pt
	end
	spin.WorldPivot, spin.Parent = sun, F
	turn(spin, -0.05)
	GL(CF(0, 120, -600), 900, hex("FF7A2A"), 0.6)
	flock(16, hex("141216"), hex("141216"), 36, 120) -- crows wheeling over the roof
end

function BUILD.lobby() -- the board the menu shows, and you standing on it
	skaia(V(-260, 60, -620), 190)
	moonOnChain(V(330, 170, -420), 80, hex("E7C94B"), hex("F4E0A0"), "prospit")
	moonOnChain(V(-470, -60, -300), 100, hex("603498"), hex("8A5CC8"), "derse")
	SP(CF(0, 34, -112), 30, 20, 10, 1.1, GREEN, 0.12, 0.1)
	SP(CF(0, 34, -118), 17, 12, 7, 0.7, PAPER, 0.35, -0.2)
	GL(CF(0, 34, -140), 170, GREEN, 0.8)
	for i = 1, 34 do K.part(V(150 * (1 - i / 36) ^ 1.2 * rng:NextNumber(0.85, 1.1), 6, 150 * (1 - i / 36) ^ 1.2 * rng:NextNumber(0.85, 1.1)), C * CF(0, -5 - i * 2.4, 0) * A(rng:NextNumber(-0.06, 0.06), i, rng:NextNumber(-0.06, 0.06)), K.DUSK:Lerp(BLACK, i / 44), "Slate", F) end
	for i = 1, 70 do -- the board goes on, less and less sure of itself
		local at = polar(i, 70, 0, 0)
		local dir = at.LookVector * -1
		local reach = 72 / math.max(math.abs(dir.X), math.abs(dir.Z)) + rng:NextNumber(2, 34)
		local x, z = math.round(dir.X * reach / 10), math.round(dir.Z * reach / 10)
		if math.abs(x) < 7 and math.abs(z) < 7 then continue end
		if x <= -6 and z >= 6 then continue end -- nothing may hint at the missing tile
		if z > 6 and x >= -5 and x <= 2 then continue end -- the study and the way up to it (server/Hangout)
		P(V(9.8, 2, 9.8), CF(x * 10, rng:NextNumber(-9, 1), z * 10) * A(rng:NextNumber(-0.14, 0.14), 0, rng:NextNumber(-0.14, 0.14)), (x + z) % 2 == 0 and PAPER or INK, "Marble")
	end
	for i, q in { { "king", 5, PAPER, V(-92, -6, -74) }, { "queen", 5, INK, V(94, -8, -78) }, { "knight", 4.6, PAPER, V(104, -4, -22) }, { "rook", 4.4, INK, V(-104, -6, -14) }, { "bishop", 4.4, PAPER, V(98, -10, 56) }, { "pawn", 4, INK, V(24, -9, 138) }, { "pawn", 4, PAPER, V(44, -6, 102) } } do
		local at = CFrame.lookAt(q[4], V(0, q[4].Y, 0))
		K.island(C * at, 20, i % 2 == 0 and INK or PAPER, K.DUSK, rng, F)
		K.piece(q[1], q[2], q[3], C * at, F)
	end
	local at = CF(150, -40, -130) * A(0, 2.3, 0)
	K.island(C * at, 36, K.DUSK, K.DUSK, rng, F)
	local gate = K.house(C * at, F)
	local home = gate.CFrame
	table.insert(steps, function(t) gate.CFrame = home * A(0, 0, t * 0.15) end)
	local g = C * CF(-150, 4, -120) * A(0, 0.8, 0)
	K.island(g * CF(0, -18, 0), 34, hex("46222A"), K.DUSK, rng, F)
	turn(K.gear(g, 30, GOLD, INK, F, 3), 0.2)
	turn(K.gear(g * CF(21, 14, 4), 17, hex("96705C"), INK, F, 3), -0.36)
	fallingChecks(34, 220)
	for i = 1, 9 do GL(polar(i, 9, 460, rng:NextNumber(-60, 210), 0.3), 400, ({ hex("8D7CEB"), hex("4C3C98"), hex("BD2438"), hex("5A48B8") })[i % 4 + 1], i % 4 == 2 and 0.74 or 0.52) end
end
LOOK.roof, BUILD.roof = LOOK.rooftop, BUILD.rooftop -- the same roof, to strife on

function BUILD.mesa() -- the Beat Mesa (server/Mesa is the record): the gears it stands on, narrowing into the lava, and the light coming down on it
	sky("5A0A04", "3A0604", "6A1206")
	P(V(1600, 2, 1600), CF(0, -120, 0), "C80C04", "Neon", { CastShadow = false })
	for i, r in { 640, 600, 520, 430, 412, 330, 250, 236, 170 } do -- the lava winding round the foot of it, as page 5529 looks down on it
		CY(1, r * 2, CF(math.sin(i * 1.3) * r * 0.07, -119.4 + i * 0.3, math.cos(i * 1.9) * r * 0.07), hex(({ "E05A10", "D01004", "C01A04", "F07818", "D83008", "C41204", "F08A1C", "D84A0C", "C81804" })[i]), "Neon", NEON)
	end
	local reds = { "F08A7A", "FF6A50", "D8584A", "FF8068", "E0503C" }
	for k = 0, 7 do -- eight layers of gears, each smaller than the one over it
		local y, r = -9 - k * 11, 56 - k * 6.4
		local flat = A(math.pi / 2, 0, 0)
		turn(K.gear(C * CF(0, y, 0) * flat, r * 1.5, hex(reds[k % 5 + 1]), hex("4A0E08"), F, 8), (k % 2 == 0 and 1 or -1) * (0.05 + k * 0.015))
		local n = k < 5 and 5 or 3
		for i = 1, n do
			local a = i / n * math.pi * 2 + k * 0.7
			local d = r * (0.75 + (i * 7 + k * 3) % 5 * 0.07)
			turn(K.gear(C * CF(math.cos(a) * r * 0.62, y - 2.5 - i % 3 * 1.8, math.sin(a) * r * 0.62) * flat, d, hex(reds[(i + k) % 5 + 1]), hex("4A0E08"), F, 6), (i % 2 == 0 and -1 or 1) * 0.12)
		end
	end
	for _, p in F:GetDescendants() do if p:IsA("BasePart") and p.Material == Enum.Material.Metal then p.Material = Enum.Material.SmoothPlastic end end -- drawn, not machined
	for i, x in { { 0, 1.5, "FFE100" }, { 1.7, 0.5, "FFF6A0" }, { -1.6, 0.6, "FFD000" }, { 2.6, 0.3, "FFE100" } } do -- time, going in at the spindle
		P(V(x[2], 420, x[2]), CF(x[1], 219, i * 0.3 - 0.6), x[3], "Neon", NEON)
	end
	GL(CF(0, 14, 0), 46, hex("FFD23A"), 0.5)
	-- the scratches on it go round with the record: that is how you can tell it is moving
	local marks = Instance.new("Model")
	local yellow = hex("E8D800")
	local function scratch(x0, z0, x1, z1)
		local a, b = V(x0, 0.13, z0), V(x1, 0.13, z1)
		K.part(V(0.5, 0.06, (b - a).Magnitude + 0.4), C * CFrame.lookAt((a + b) / 2, b), yellow, nil, marks, NEON)
	end
	for _, s in { { 26, 30, 28, 38 }, { 31, 29, 27.4, 35 }, { 27.4, 35, 32, 37 }, { 32, 37, 34, 32 }, { 34, 32, 36, 36 }, { 41, 30, 38, 32 }, { 38, 32, 38.6, 36 }, { 38.6, 36, 42, 36 } } do
		scratch(s[1], s[2], s[3], s[4])
	end
	for i = 0, 2 do -- and a mark on the label
		local th = i / 3 * math.pi * 2
		K.part(V(0.7, 0.06, 5), C * CF(0, 0.2, 0) * A(0, th, 0) * CF(0, 0, 10.6), yellow, nil, marks, NEON)
	end
	marks.WorldPivot, marks.Parent = C, F
	local home = C
	table.insert(steps, function() marks:PivotTo(home * A(0, workspace:GetServerTimeNow() * 0.08 % (math.pi * 2), 0)) end) -- server/Mesa, TURN
	for i = 1, 7 do GL(polar(i, 7, 420, -70, 0.2), 420, hex("C81A08"), 0.4) end
end
for id in LOOK do assert(BUILD[id], "no scenery for " .. id) end

------------------------------------------------------------------ show / hide
local current, token, conn = nil, 0, nil
local function findCentre(id, my, who) -- the floor can arrive a moment after the attribute that names it
	if id == "lobby" then return CFrame.identity end
	local world = workspace:WaitForChild("World")
	for _ = 1, 100 do
		if my ~= token then return nil end
		local char = (who or Players.LocalPlayer).Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local best, bd = nil, math.huge
		for _, m in world:GetChildren() do
			local at = m.Name == "Floor_" .. id and m:GetAttribute("Center")
			local d = at and (root and (root.Position - at).Magnitude or 0) or math.huge
			if d < bd then best, bd = at, d end
		end
		if best and bd < 400 then return CF(best) end
		task.wait(0.05)
	end
	return nil
end

function Arena.show(id, who) -- who: somebody else, if it is them the camera is on
	id = LOOK[id] and id or "lobby"
	setLook(id)
	token += 1
	local my = token
	task.spawn(function()
		local at = findCentre(id, my, who)
		if my ~= token or not at then return end
		if current and current.id == id and current.at == at then return end -- respawned on the same floor
		if F then F:Destroy() end
		F, C, steps, rng = Instance.new("Folder"), at, {}, Random.new(413)
		F.Name = "HS_Arena"
		F.Parent = workspace
		current = { id = id, at = at }
		local ok, err = pcall(BUILD[id])
		if not ok then warn("[Arena]", id, err) end
		if not conn then
			conn = RunService.RenderStepped:Connect(function()
				grade.Enabled = not MenuWorld.active -- the menu has its own
				if MenuWorld.active then return end
				local t = os.clock()
				for _, s in steps do s(t) end
			end)
		end
	end)
end

return Arena
