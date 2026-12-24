--[[ The Dream Bubbles: where the dead keep their memories, and anyone asleep can visit. A meeting island in the middle,
six memory bubbles around it on floating checkerboard stairs, and one more that is not on any path. The server builds
the ground so everyone stands on the same thing; the sky around it is client/Arena.luau's "dreams" (the Floor attribute).
Each bubble holds one memory fragment, saved in profile.Memories. The lobby's dream portal and the wake slab move people in and out. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Research = require(script.Parent.Research)
local Adventure = require(script.Parent.Adventure)
local Reverie = require(script.Parent.Reverie)

local Dreams = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local O = Content.DREAMS
local SPAWN = CF(O + V(0, 4, 8)) -- looking at the wake slab
local PAPER, INK, GREEN = K.PAPER, K.INK, K.GREEN
local FIRST, ALL = 60, 500 -- grist for a new memory, and once more for finding every one

local m = Instance.new("Model")
m.Name = "Floor_dreams" -- client/Arena.luau finds the sky's centre by this name
m:SetAttribute("Center", O)
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

local function solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = m }) end
local function deco(size, cf, color, mat, props) return K.part(size, cf, color, mat, m, props) end
local function seat(cf, color)
	local s = Instance.new("Seat")
	s.Anchored, s.Size, s.CFrame, s.Color, s.Material = true, V(3, 1, 3), cf, hex(color), Enum.Material.Fabric
	s.TopSurface = Enum.SurfaceType.Smooth
	s.Parent = m
	return s
end
local function ground(cf, d, color, rock, mat) -- a disc you can stand on, with the rock it was torn from hanging under it
	local top = solid(V(2, d, d), cf * CF(0, -1, 0) * A(0, 0, math.pi / 2), color, mat or "Marble")
	top.Shape = Enum.PartType.Cylinder
	K.cyl(1.5, d + 1.1, cf * CF(0, -0.95, 0), INK, "SmoothPlastic", m) -- a drawn edge, like everything else has
	K.island(cf * CF(0, -1.6, 0), d * 0.92, hex(color), hex(rock), Random.new(d), m)
	return top
end
local function shell(cf, d, color) -- the bubble itself: you walk straight through it
	K.ball(d, cf * CF(0, d * 0.18, 0), hex(color), "SmoothPlastic", m, { Transparency = 0.86, CastShadow = false })
	K.cyl(0.3, 44.2, cf * CF(0, -0.6, 0), hex(color):Lerp(Color3.new(0.25, 0.22, 0.4), 0.45), "SmoothPlastic", m, { CastShadow = false }) -- under the ground, so only its rim shows (it was a lamp seven studs wide)
	K.light(K.part(V(1, 1, 1), cf * CF(0, 13, -6), PAPER, nil, m, { Transparency = 1 }), hex(color):Lerp(PAPER, 0.6), 46, 0.4) -- its own daylight: outside there is none
end

------------------------------------------------------------------ the memories (canon places; the words are ours)
-- c: the island's top centre, looking back at the meeting place. at: where the fragment floats.
local MEMORIES = {
	{ id = "egbert", title = "A HOUSE ON A HILL", color = "C8E8FF", rise = 5, at = V(5, 2, -6), floor = { "5FA64A", "Grass" },
		text = "A boy's house on the morning of his thirteenth birthday. It smells of cake. There are a lot of clowns on the walls.",
		build = function(c)
			K.egbert(c, m, true)
			-- the tree in the yard and the tire on it, and the mailbox with its flag up
			local t = c * CF(-12, 0, -1)
			local BARK = hex("D08A44")
			local trunk = K.cyl(7, 1.6, t * CF(0, 3.5, 0) * A(0.05, 0, 0.06), BARK, "Wood", m, { CanCollide = true })
			trunk.Name = "Tree"
			for i = 0, 3 do local w = deco(V(0.7, 1, 1.9), t * A(0, i * 1.57, 0) * CF(0, 0.5, -1.2), BARK, "Wood") w.Shape = Enum.PartType.Wedge end
			for i, q in { { 3.4, 9.6, 0 }, { -2.6, 10.6, 1 }, { 0.6, 11.4, -1.8 } } do
				local from, to = (t * CF(0, 6.4, 0)).Position, (t * CF(q[1], q[2], q[3])).Position
				deco(V(0.8, 0.8, (to - from).Magnitude), CFrame.lookAt((from + to) / 2, to), BARK, "Wood")
				for k = 0, 2 do local ang = k * 2.1 + i deco(V(0.3, 2, 0.3), CF(to) * A(math.sin(ang) * 0.8, 0, math.cos(ang) * 0.8) * CF(0, 0.9, 0), BARK, "Wood") K.ball(0.8, CF(to) * A(math.sin(ang) * 0.8, 0, math.cos(ang) * 0.8) * CF(0, 2, 0), hex("4AC94A"), "Grass", m) end
			end
			deco(V(0.14, 6, 0.14), t * CF(3.2, 6.2, 0), PAPER)
			for i = 0, 9 do deco(V(0.62, 0.6, 0.6), t * CF(3.2, 2.4, 0) * A(0, 0, i / 10 * math.pi * 2) * CF(0, 0.85, 0), hex("2A2A32"), "Rubber") end
			local box = c * CF(-8, 0, -9)
			deco(V(0.5, 2.4, 0.5), box * CF(0, 1.2, 0), PAPER, "Wood")
			deco(V(1.4, 1, 2.4), box * CF(0, 2.8, 0), PAPER) K.cyl(2.4, 1.4, box * CF(0, 3.2, 0) * A(math.pi / 2, 0, 0), PAPER, nil, m)
			deco(V(0.14, 1, 0.24), box * CF(0.8, 3.3, 0.2), hex("E00707")) deco(V(0.14, 0.4, 0.7), box * CF(0.8, 3.8, 0.4), hex("E00707"))
			for i = 0, 5 do K.cyl(0.06, 4.6 - i % 2, c * CF(-1.5 - i * 0.2, 0.05 + i * 0.005, 0.5 - i * 3), hex("9A9488"), "Concrete", m) end
			-- his father's work, all over the yard: cakes, and one harlequin too many
			for i, q in { { 9, -3 }, { 12.5, 0.5 }, { 14, -6 }, { -5, -14 } } do
				local at = c * CF(q[1], 0, q[2])
				K.cyl(1.1, 3, at * CF(0, 0.55, 0), hex(i % 2 == 0 and "8A5A3A" or "F7D9A8"), nil, m) K.cyl(0.3, 3.2, at * CF(0, 1.2, 0), PAPER, nil, m)
				K.cyl(0.8, 2, at * CF(0, 1.7, 0), hex("8FD4F4"), nil, m) deco(V(0.2, 0.9, 0.2), at * CF(0, 2.5, 0), hex("E8443A")) K.ball(0.4, at * CF(0, 3.1, 0), hex("FFD24A"), "Neon", m)
			end
			local jester = c * CF(15, 0, 4) * A(0, 0.5, 0)
			K.cyl(0.8, 3.4, jester * CF(0, 0.4, 0), INK, nil, m)
			for x = -1, 1, 2 do
				deco(V(0.7, 2.4, 0.8), jester * CF(x * 0.5, 2, 0), hex(x == 1 and "4AC925" or "7A3AC8"))
				deco(V(0.9, 2.2, 1.1), jester * CF(x * 0.45, 4.2, 0), hex(x == 1 and "7A3AC8" or "4AC925"))
				deco(V(0.5, 2, 0.6), jester * CF(x * 1.4, 4.6, 0) * A(0, 0, x * 0.9), hex(x == 1 and "4AC925" or "7A3AC8"))
				deco(V(0.7, 1.9, 0.7), jester * CF(x * 0.9, 7.3, 0) * A(0, 0, x * -0.8), hex(x == 1 and "7A3AC8" or "4AC925")) K.ball(0.5, jester * CF(x * 1.7, 7.9, 0), K.GOLD, nil, m)
			end
			K.ball(1.7, jester * CF(0, 6.1, 0), PAPER, nil, m) K.ball(0.4, jester * CF(0, 6.1, -0.85), hex("E8443A"), nil, m)
		end },
	{ id = "frogs", title = "THE FROG TEMPLE", color = "DCFFD0", rise = -4, at = V(9, 2, -2), floor = { "DDE8F2", "Snow" },
		text = "Snow on everything, and under the snow a temple built for frogs that have not been bred yet. Somebody here was very good at waiting.",
		build = function(c)
			for i = 0, 2 do solid(V(22 - i * 5, 1.4, 14 - i * 3), c * CF(0, 0.7 + i * 1.4, 7), i % 2 == 0 and hex("8FA4B8") or hex("7A90A8"), "Slate") end
			K.frog(c * CF(0, 4.2, 7), 1.2, hex("8C9CA8"), m, true) -- it is a statue: stone, with snow on its back
			deco(V(6.4, 0.5, 5.6), c * CF(0, 12.2, 8), PAPER, "Snow").Shape = Enum.PartType.Block
			for _, q in { { -8.5, 3, 11 }, { 8.5, 3, 11 }, { -8.5, 11, 13 }, { 8.5, 11, 6 } } do K.column(c * CF(q[1], 1.4, q[2]), q[3], 1.8, hex("9FB2C4"), m, true) end
			deco(V(19.5, 1.2, 2.6), c * CF(0, 15, 11), hex("8FA4B8"), "Slate")
			for _, q in { { -15, 1, 13 }, { 15, 2, 11 }, { -12, 12, 15 }, { 13, 12, 9 }, { -17, -6, 7 } } do K.pine(c * CF(q[1], 0, q[2]), q[3], hex("2E6A4A"), PAPER, m, true) end
			for i, q in { { 6, -12, 3 }, { -7, -5, 4 }, { 12, -8, 3.4 }, { -12, -11, 2.6 } } do K.ball(q[3], c * CF(q[1], -q[3] * 0.24, q[2]), PAPER, "Snow", m) end
		end },
	{ id = "lohac", title = "HEAT AND CLOCKWORK", color = "FFD8C0", rise = 9, at = V(0, 2, -8), floor = { "3A2A2C", "DiamondPlate" },
		text = "A land that is one huge machine standing in lava. Everything ticks. Someone up here was trying very hard to look like none of it bothered him.",
		build = function(c)
			K.gear(c * CF(-6, 9, 16), 15, hex("B07A3C"), INK, m, 2, true)
			K.gear(c * CF(9, 5, 16) * A(0, 0.3, 0.4), 9, hex("96705C"), INK, m, 1.6, true)
			for s = -1, 1, 2 do -- lava in channels, with a lip to them
				deco(V(3, 0.3, 26), c * CF(s * 14, 0.05, 0), hex("FF6A1F"), "CrackedLava")
				for e = -1, 1, 2 do deco(V(0.5, 0.7, 26), c * CF(s * 14 + e * 1.75, 0.2, 0), hex("5A3A34"), "Metal") end
			end
			K.gear(c * CF(-8, 0.3, -9) * A(math.pi / 2, 0, 0), 7, hex("8A5A3C"), INK, m, 0.8) K.gear(c * CF(-3.6, 0.25, -14.4) * A(math.pi / 2, 0, 0.3), 5.4, hex("B07A3C"), INK, m, 0.7)
			K.gear(c * CF(-18.5, 7, 8) * A(0, 0.9, 0), 11, hex("7A5040"), INK, m, 1.6, true) K.gear(c * CF(18, 11, 10) * A(0, -0.8, 0), 13, hex("A8703A"), INK, m, 1.8, true)
			for i, q in { { 3, 14, 15 }, { -1.5, 16, 19 }, { 14, 12, 12 } } do -- chimneys, still going
				K.cyl(q[3], 2.6, c * CF(q[1], q[3] / 2, q[2]), hex("4A3234"), "Metal", m, { CanCollide = true }) K.cyl(1, 3.4, c * CF(q[1], q[3], q[2]), hex("6A4640"), "Metal", m)
				K.emitter(K.part(V(1, 1, 1), c * CF(q[1], q[3] + 1, q[2]), INK, nil, m, { Transparency = 1 }), hex("6A5A5E"), 3, 4, 4, 3.4, 12, { LightEmission = 0 })
			end
			-- two turntables on a crate: somebody up here had taste, or said that he had
			local desk = c * CF(9, 0, -6) * A(0, -0.5, 0)
			solid(V(7, 2.4, 3.4), desk * CF(0, 1.2, 0), hex("4A2420"), "Metal")
			for x = -1, 1, 2 do
				deco(V(2.8, 0.3, 2.8), desk * CF(x * 1.7, 2.55, 0), hex("2A2630")) K.cyl(0.12, 2.4, desk * CF(x * 1.7, 2.75, 0), INK, nil, m) K.cyl(0.14, 0.8, desk * CF(x * 1.7, 2.78, 0), hex("E00707"), nil, m)
			end
		end },
	{ id = "derse", title = "THE PURPLE MOON", color = "E0CCFF", rise = 2, at = V(-8, 2, -6), floor = { "5C3C98", "Cobblestone" },
		text = "Derse. The dreamers here sleep in tall purple towers, and the walls are thin enough to hear what is singing on the other side of the sky.",
		build = function(c)
			K.moon("derse_low", "dream", c * CF(4, 0, 8), 9, 36, 9, m, true)
			K.moon("derse_low", "spire", c * CF(-9, 0, 9), 3.4, 17, 3.4, m, true)
			solid(V(7, 1.4, 3.6), c * CF(-2, 0.7, -2), hex("5A3A94"), "Slate")
			deco(V(2.4, 0.6, 3), c * CF(-4.4, 1.7, -2), hex("D0A8FF"), "Fabric")
			for i, q in { { 14, 5, 2.6, 14 }, { -16, 2, 2.2, 10 }, { 15.5, -4, 1.8, 8 }, { -2.5, 15, 2.8, 22 }, { 11, 13.5, 2.4, 19 } } do K.moon("derse_low", "spire", c * CF(q[1], 0, q[2]), q[3], q[4], q[3], m, true) end
			for i, q in { { 7, -12 }, { -6, -15 }, { -14, -8 } } do -- the lamps they keep lit, in case
				local at = c * CF(q[1], 0, q[2])
				K.cyl(4.6, 0.4, at * CF(0, 2.3, 0), INK, nil, m) deco(V(1.1, 1.3, 1.1), at * CF(0, 5, 0), hex("D0A8FF"), "Neon", K.NEON) K.spike(at * CF(0, 5.6, 0), 1.6, 1.1, INK, nil, m)
			end
		end },
	{ id = "prospit", title = "THE GOLDEN MOON", color = "FFF0C0", rise = 6, at = V(14, 2, -9), floor = { "D8A83A", "Cobblestone" },
		text = "Prospit. Look into the clouds over Skaia long enough and they show you what is going to happen. Most people look away first.",
		build = function(c)
			K.moon("prospit", "dream", c * CF(-3, 0, 8), 9, 36, 9, m, true)
			K.moon("prospit", "dome", c * CF(9, 0, 6), 7, 13, 7, m, true)
			for i, q in { { 15.5, 3, 4, 8 }, { -14.5, 4, 5, 9 }, { 3.5, 15, 5, 16 }, { -12, 13, 4.4, 14 }, { 13, 13, 4, 19 } } do K.moon("prospit", "dome", c * CF(q[1], 0, q[2]), q[3], q[4], q[3], m, true) end
			for i, q in { { -8, 21, 4 }, { 9, 24, -4 }, { -15, 15, -3 } } do -- the clouds themselves
				for k = -1, 1 do local e = B.ellipsoid(V(6 - math.abs(k) * 1.6, 3, 3.4), "F6F8FF", c * CF(q[1] + k * 2.6, q[2] - math.abs(k) * 0.5, q[3]), m) e.Anchored, e.CanQuery, e.CastShadow = true, false, false end
			end
		end },
	{ id = "battlefield", title = "THE BATTLEFIELD", color = "D8E4F4", rise = -2, at = V(16, 2, -10), gap = 8, floor = { "3C4668", "Marble" },
		text = "The middle of Skaia, where white and black fight a war that was decided before it started. A king is still waiting for the war he can win.",
		build = function(c)
			for sq = 1, 36 do -- the board of the game that is played on it (server/Reverie)
				local at, x, z = Reverie.square(sq), (sq - 1) % 6, (sq - 1) // 6
				if at.Magnitude < 18 then deco(V(5, 0.2, 5), c * CF(at + V(0, 0.05, 0)), (x + z) % 2 == 0 and PAPER or INK, "Marble") end
			end
			K.piece("king", 1.9, PAPER, c * CF(-2.5, 0, 12.5), m, true)
			K.piece("queen", 1.8, hex("2A2636"), c * CF(2.5, 0, 12.5), m, true)
			for i, q in { { -9, 17, "rook", 1.5 }, { 9, 17, "rook", 1.5 }, { -15.5, 11, "knight", 1.5 }, { 15.5, 11, "knight", 1.5 }, { -18.5, 3, "pawn", 1.2 }, { 18.5, 3, "pawn", 1.2 } } do
				K.piece(q[3], q[4], q[1] < 0 and PAPER or hex("2A2636"), c * CF(q[1], 0, q[2]), m, true)
			end
		end },
}
-- Not on any path: below the missing step on the way to the Battlefield.
local HIDDEN = { id = "felt", title = "A ROOM THAT SHOULD NOT BE HERE", color = "6ACB6A",
	text = "Green felt, a white cue ball, and a black eight ball that nobody is allowed to touch. Somewhere a clock is keeping very careful count." }
Dreams.MEMORIES, Dreams.HIDDEN = MEMORIES, HIDDEN

local fragments = {} -- prompt -> memory
local function fragment(mem, cf)
	-- a page torn out of somewhere, hanging in the air
	local p = K.part(V(2.2, 2.9, 0.12), cf * A(0.12, 0.3, 0.14), PAPER, "SmoothPlastic", m, { CanQuery = true, CastShadow = false })
	K.part(V(2.5, 3.2, 0.08), p.CFrame * CF(0, 0, 0.04), INK, "SmoothPlastic", m)
	for s = -1, 1, 2 do
		K.part(V(1.8, 1.1, 0.04), p.CFrame * CF(0, 0.7, s * 0.07), hex(mem.color):Lerp(INK, 0.25), "SmoothPlastic", m)
		for i = 0, 3 do K.part(V(i == 3 and 0.9 or 1.8, 0.12, 0.04), p.CFrame * CF(i == 3 and -0.45 or 0, -0.2 - i * 0.3, s * 0.07), INK, "SmoothPlastic", m) end
	end
	K.emitter(p, hex(mem.color), 6, 2, 1, 0.25, 180)
	local pr = World.prompt(p, "Remember", "MEMORY", 9)
	fragments[pr] = mem
end

------------------------------------------------------------------ build
function Dreams.build()
	-- the meeting place: board, benches, a slab to wake up on
	local mid = CF(O)
	ground(mid, 62, "CFC4E4", "3A3058")
	for i = -3, 2 do
		for j = -3, 2 do deco(V(5.8, 0.2, 5.8), mid * CF(i * 6 + 3, 0.05, j * 6 + 3), (i + j) % 2 == 0 and PAPER or INK, "Marble") end
	end
	K.spirograph(mid * CF(0, 0.3, 0) * A(math.pi / 2, 0, 0), 11, 7, 9, 0.28, GREEN:Lerp(Color3.new(), 0.35), 0.45, m, true)
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2 + math.pi / 8
		local at = CFrame.lookAt(O + V(math.cos(a) * 22, 1, math.sin(a) * 22), O + V(0, 1, 0)) -- facing in
		seat(at, i % 2 == 0 and "EDEBF0" or "2A2440")
	end
	local slab = solid(V(8, 1.6, 4), mid * CF(0, 0.8, -12), hex("2A2440"), "Slate")
	deco(V(8.4, 0.2, 4.4), mid * CF(0, 1.65, -12), K.GOLD, "Neon", K.NEON)
	local wake = World.prompt(slab, "Wake up", "BACK TO THE LOBBY", 10)
	World.label(slab, "THE DREAM BUBBLES", "A6FF45", V(0, 9, 0))
	wake.Triggered:Connect(function(pl) Dreams.wake(pl) end)

	for i, mem in MEMORIES do
		local a = (i - 0.5) / #MEMORIES * math.pi * 2
		local pos = O + V(math.cos(a) * 112, mem.rise, math.sin(a) * 112)
		local c = CFrame.lookAt(pos, V(O.X, pos.Y, O.Z))
		mem.c = c -- server/Story hides a card in one
		ground(c, 42, mem.floor[1], "2C2444", mem.floor[2])
		shell(c, 50, mem.color)
		mem.build(c)
		fragment(mem, c * CF(mem.at))
		-- the stair from the meeting place: checks that never quite agree on where they're going
		local from, to = O + (pos - O).Unit * 30 * V(1, 0, 1), pos - (pos - O).Unit * 20 * V(1, 0, 1)
		local n = math.floor((to - from).Magnitude / 4.5)
		for k = 0, n do
			local t = k / n
			local at = from:Lerp(to, t) + V(0, -0.2, 0) + c.RightVector * math.sin(t * math.pi * 2) * 4
			if k == mem.gap then
				HIDDEN.under = at
			else
				solid(V(5, 0.6, 5), CF(at) * A(0, a + k * 0.12, 0), k % 2 == 0 and PAPER or INK, "Marble")
			end
		end
	end

	local stands = {}
	for _, mem in MEMORIES do table.insert(stands, { id = mem.id, c = mem.c, at = V(-7, 0, -17.2) }) end
	Reverie.build(stands, m, SPAWN.Position)
	Research.dreams(m) -- a page about each of the trolls who live here
	-- the bubble nobody walks to
	local h = CF(HIDDEN.under + V(0, -34, 0))
	Dreams.hidden = h -- server/Story: the Felt's room, where the eight ball sits
	ground(h, 26, "1A1426", "0A0812")
	K.ball(30, h * CF(0, 5, 0), hex("2A6A3A"), "SmoothPlastic", m, { Transparency = 0.7, CastShadow = false })
	solid(V(10, 2.6, 5.4), h * CF(0, 1.3, 3), hex("4A2A1A"), "Wood")
	deco(V(9, 0.1, 4.4), h * CF(0, 2.65, 3), hex("2E7A3A"), "Fabric")
	K.ball(0.8, h * CF(-2.4, 3.1, 3), PAPER, "SmoothPlastic", m)
	K.ball(0.8, h * CF(2.2, 3.1, 2.6), INK, "SmoothPlastic", m)
	fragment(HIDDEN, h * CF(0, 3, -4))
	local up = World.prompt(solid(V(3, 0.4, 3), h * CF(-7, 0.2, -5), hex("9FD8FF"), "Neon"), "Float up", "BACK TO THE MEETING PLACE", 8)
	up.Triggered:Connect(function(pl) if pl.Character then Place(pl.Character, SPAWN) end end)

	for pr, mem in fragments do
		pr.Triggered:Connect(function(pl) Dreams.remember(pl, mem) end)
	end
	m.Parent = workspace:WaitForChild("World")
end

------------------------------------------------------------------ memories
local total = #MEMORIES + 1
function Dreams.remember(pl, mem)
	local p = Data.get(pl)
	if not p then return end
	Net.FX:FireClient(pl, "lore", { title = mem.title, text = mem.text })
	if p.Memories[mem.id] then return end
	p.Memories[mem.id] = true
	Research.check(pl)
	local n = 0
	for _ in p.Memories do n += 1 end
	Data.addGrist(pl, FIRST)
	Data.addXP(pl, 40)
	Data.toast(pl, "MEMORY " .. n .. " OF " .. total .. " · +" .. FIRST .. " GRIST", mem.color)
	if n >= total and not p.Secrets.dreamer then
		p.Secrets.dreamer = true
		Data.addGrist(pl, ALL)
		Data.addXP(pl, 250)
		Data.toast(pl, "EVERY MEMORY FOUND · +" .. ALL .. " GRIST", "A6FF45")
		Data.checkUnlocks(pl)
	end
	Data.push(pl)
end

------------------------------------------------------------------ in and out
function Dreams.inside(pl) return pl:GetAttribute("Floor") == "dreams" end

function Dreams.enter(pl)
	if pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe") or not pl.Character then return end
	Adventure.hush(pl)
	pl:SetAttribute("Floor", "dreams")
	pl:SetAttribute("Safe", SPAWN.Position) -- where falling off or respawning puts you (Main, client/Main)
	Place(pl.Character, SPAWN)
	Data.toast(pl, "YOU FALL ASLEEP", "A6FF45")
end

function Dreams.wake(pl, stay) -- stay: something else is about to move them (the gate button)
	if not Dreams.inside(pl) then return end
	Adventure.hush(pl)
	pl:SetAttribute("Floor", nil)
	pl:SetAttribute("Safe", nil)
	Reverie.left(pl)
	if not stay and pl.Character then Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN)) end
end

return Dreams
