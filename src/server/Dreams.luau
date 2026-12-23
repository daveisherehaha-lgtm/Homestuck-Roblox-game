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
local function ground(cf, d, color, rock) -- a disc you can stand on, with the rock it was torn from hanging under it
	local top = solid(V(2, d, d), cf * CF(0, -1, 0) * A(0, 0, math.pi / 2), color, "Marble")
	top.Shape = Enum.PartType.Cylinder
	K.island(cf * CF(0, -1.6, 0), d * 0.92, hex(color), hex(rock), Random.new(d), m)
	return top
end
local function shell(cf, d, color) -- the bubble itself: you walk straight through it
	K.ball(d, cf * CF(0, d * 0.18, 0), hex(color), "SmoothPlastic", m, { Transparency = 0.82, CastShadow = false })
	K.cyl(0.25, d * 0.99, cf * CF(0, -0.3, 0), hex(color), "Neon", m, K.NEON) -- under the ground, so only its rim shows
end

------------------------------------------------------------------ the memories (canon places; the words are ours)
-- c: the island's top centre, looking back at the meeting place. at: where the fragment floats.
local MEMORIES = {
	{ id = "egbert", title = "A HOUSE ON A HILL", color = "C8E8FF", rise = 5, at = V(5, 2, -6),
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
		end },
	{ id = "frogs", title = "THE FROG TEMPLE", color = "DCFFD0", rise = -4, at = V(9, 2, -2),
		text = "Snow on everything, and under the snow a temple built for frogs that have not been bred yet. Somebody here was very good at waiting.",
		build = function(c)
			for i = 0, 2 do solid(V(22 - i * 5, 1.4, 14 - i * 3), c * CF(0, 0.7 + i * 1.4, 7), i % 2 == 0 and hex("8FA4B8") or hex("7A90A8"), "Slate") end
			K.frog(c * CF(0, 4.2, 7), 1.2, hex("3E8E3A"), m, true)
			for _, x in { -12, 12 } do K.pine(c * CF(x, 0, 2), 11, hex("2E6A4A"), PAPER, m, true) end
		end },
	{ id = "lohac", title = "HEAT AND CLOCKWORK", color = "FFD8C0", rise = 9, at = V(0, 2, -8),
		text = "A land that is one huge machine standing in lava. Everything ticks. Someone up here was trying very hard to look like none of it bothered him.",
		build = function(c)
			K.gear(c * CF(-5, 8, 8), 15, hex("B07A3C"), INK, m, 2, true)
			K.gear(c * CF(7, 5, 6) * A(0, 0.3, 0.4), 9, hex("96705C"), INK, m, 1.6, true)
			for s = -1, 1, 2 do deco(V(3, 0.3, 26), c * CF(s * 14, 0.05, 0), hex("FF6A1F"), "Neon", K.NEON) end
			solid(V(5, 2.5, 5), c * CF(9, 1.25, -6), hex("4A2420"), "Brick")
		end },
	{ id = "derse", title = "THE PURPLE MOON", color = "E0CCFF", rise = 2, at = V(-8, 2, -6),
		text = "Derse. The dreamers here sleep in tall purple towers, and the walls are thin enough to hear what is singing on the other side of the sky.",
		build = function(c)
			K.moon("derse", "dream", c * CF(4, 0, 8), 9, 36, 9, m, true)
			K.moon("derse", "spire", c * CF(-9, 0, 9), 3.4, 17, 3.4, m, true)
			solid(V(7, 1.4, 3.6), c * CF(-2, 0.7, -2), hex("5A3A94"), "Slate")
			deco(V(2.4, 0.6, 3), c * CF(-4.4, 1.7, -2), hex("D0A8FF"), "Fabric")
		end },
	{ id = "prospit", title = "THE GOLDEN MOON", color = "FFF0C0", rise = 6, at = V(9, 2, -4),
		text = "Prospit. Look into the clouds over Skaia long enough and they show you what is going to happen. Most people look away first.",
		build = function(c)
			K.moon("prospit", "dream", c * CF(-3, 0, 8), 9, 36, 9, m, true)
			K.moon("prospit", "dome", c * CF(9, 0, 6), 7, 13, 7, m, true)
			for i = 1, 3 do K.ball(5 - i, c * CF(-12 + i * 2, 16 + i * 3, 2), PAPER, "SmoothPlastic", m, { Transparency = 0.3 }) end
		end },
	{ id = "battlefield", title = "THE BATTLEFIELD", color = "D8E4F4", rise = -2, at = V(0, 2, -9), gap = 8,
		text = "The middle of Skaia, where white and black fight a war that was decided before it started. A king is still waiting for the war he can win.",
		build = function(c)
			for i = -2, 1 do
				for j = -2, 1 do deco(V(5.6, 0.2, 5.6), c * CF(i * 6 + 3, 0.05, j * 6 + 5), (i + j) % 2 == 0 and PAPER or INK, "Marble") end
			end
			K.piece("king", 2.4, PAPER, c * CF(-5, 0, 9), m, true)
			K.piece("queen", 2.2, INK, c * CF(6, 0, 8), m, true)
			K.piece("pawn", 1.6, INK, c * CF(-9, 0, 1), m, true)
		end },
}
-- Not on any path: below the missing step on the way to the Battlefield.
local HIDDEN = { id = "felt", title = "A ROOM THAT SHOULD NOT BE HERE", color = "6ACB6A",
	text = "Green felt, a white cue ball, and a black eight ball that nobody is allowed to touch. Somewhere a clock is keeping very careful count." }
Dreams.MEMORIES, Dreams.HIDDEN = MEMORIES, HIDDEN

local fragments = {} -- prompt -> memory
local function fragment(mem, cf)
	local p = K.part(V(1.2, 2.6, 1.2), cf * A(0, 0, math.pi / 4), hex(mem.color):Lerp(Color3.new(1, 1, 1), 0.3), "Neon", m, { CanQuery = true, CastShadow = false })
	K.light(p, hex(mem.color), 12, 1.2)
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
	K.spirograph(mid * CF(0, 0.3, 0) * A(math.pi / 2, 0, 0), 11, 7, 9, 0.35, GREEN, 0.4, m)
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
		ground(c, 42, "E4DCF2", "4A3E6A")
		shell(c, 50, mem.color)
		mem.build(c)
		fragment(mem, c * CF(mem.at))
		for s = -1, 1, 2 do seat(c * CF(s * 5, 1, -14) * A(0, math.pi, 0), "B53A3A") end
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
	if not stay and pl.Character then Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN)) end
end

return Dreams
