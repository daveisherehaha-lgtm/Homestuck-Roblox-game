--[[ The parts of the lobby that are only there to hang around in (Phase 2 D). Where things stand is shared/Hangout; client/Hangout plays
the sound and draws what differs from player to player.
DAD'S STUDY (act 1, 00071) floats south of the lounge: white boards, thick ink edges, the piano in the corner, the safe with a harlequin on
it. The paintings are the game's own. JOHN'S MAGIC CHEST (00004) stands in it, white with yellow stars and a cake on the lid, and opens the
inventory. The piano plays, and everyone near it hears. Play what is on its music stand and the safe opens: his copy of the big joke book, a
book about shaving and years of news cuttings (pages 2442 to 2445).
THE HORN PILE (pages 3915, 3916 and 4594) honks when you walk into it, and lying down on it puts you to sleep: the Dream Bubbles without a gate.
DAVE'S TURNTABLES change records, the same one for everybody, and light a floor in front of them.
THE ECHELADDER (pages 2305 and 3791) can be climbed. A ceramic porkhollow lives at the top.
Each find pays once: profile.Secrets.safe and .porkhollow. The lines are written for this game. ]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local X = require(Shared.Hangout)
local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Dreams = require(script.Parent.Dreams)
local Pvp = require(script.Parent.Pvp)

local Hangout = {}
function Hangout.onHonk(_pl) end -- server/Archive listens
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local PAY = { safe = 413, porkhollow = 125 } -- 125: what the first two rungs paid John
local THEME = X.THEME
local INK, WHITE = "0B0B10", "DEDEE6" -- any whiter and the lobby's bloom eats the edges

local m = Instance.new("Model")
m.Name = "Hangout"
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local function deco(size, cf, color, mat, props) return K.part(size, cf, hex(color), mat, m, props) end
local function solid(size, cf, color, mat, props)
	local p = deco(size, cf, color, mat, props)
	p.CanCollide, p.CanQuery = true, true -- CanQuery: the camera stops at a wall
	return p
end
local function cyl(h, d, cf, color, mat, props) return K.cyl(h, d, cf, hex(color), mat, m, props) end
local function ball(d, cf, color, mat, props) return K.ball(d, cf, hex(color), mat, m, props) end
local function lined(p, thick) -- the comic's ink along every edge of a box
	local s = Instance.new("SelectionBox")
	s.Color3, s.LineThickness, s.SurfaceTransparency = hex(INK), thick or 0.06, 1
	s.Adornee, s.Parent = p, p
	return p
end
local function face(part, side, ppx, light)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence, sg.MaxDistance = side, Enum.SurfaceGuiSizingMode.PixelsPerStud, ppx, light or 0.4, 160
	sg.Parent = part
	return sg
end
local function frame(parent, x, y, w, h, color, turn, z)
	local f = Instance.new("Frame")
	f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.Rotation, f.ZIndex = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), hex(color), 0, turn or 0, z or 1
	f.Parent = parent
	return f
end
local function word(parent, x, y, w, h, text, color, font, turn)
	local t = Instance.new("TextLabel")
	t.Position, t.Size, t.BackgroundTransparency, t.TextScaled, t.Text, t.TextColor3 = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 1, true, text, hex(color)
	t.Font, t.Rotation, t.ZIndex, t.Parent = font or Enum.Font.PatrickHand, turn or 0, 3, parent
	return t
end

------------------------------------------------------------------ the study
local O = CF(X.STUDY)
local safe = {} -- door, home, prompt, open

local figures = Instance.new("Model") -- the small round things, which no box can outline
figures.Name = "Figures"
local function outlined(build) -- everything `build` makes goes in there
	local before = {}
	for _, p in m:GetChildren() do before[p] = true end
	build()
	for _, p in m:GetChildren() do if not before[p] and p:IsA("BasePart") then p.Parent = figures end end
end
local function harlequin(cf, s) -- a little figure in a two-pointed cap, arms out: he is on the safe and in the painting
	cyl(1.5 * s, 0.75 * s, cf * CF(0, 1.55 * s, 0), WHITE)
	for i = 0, 2 do deco(V(0.3, 0.3, 0.12) * s, cf * CF(0, (1.1 + i * 0.45) * s, -0.36 * s) * A(0, 0, math.pi / 4), INK) end
	for _, x in { -1, 1 } do
		cyl(0.95 * s, 0.26 * s, cf * CF(x * 0.22 * s, 0.45 * s, 0), x < 0 and INK or WHITE)
		cyl(1.1 * s, 0.22 * s, cf * CF(x * 0.75 * s, 2.25 * s, 0) * A(0, 0, x * -1.15), x < 0 and WHITE or INK)
		cyl(0.9 * s, 0.34 * s, cf * CF(x * 0.42 * s, 3.45 * s, 0) * A(0, 0, x * -0.85), x < 0 and INK or WHITE)
		ball(0.26 * s, cf * CF(x * 0.8 * s, 3.72 * s, 0), "E7C94B")
	end
	cyl(0.14 * s, 1.1 * s, cf * CF(0, 2.36 * s, 0), INK)
	ball(0.8 * s, cf * CF(0, 2.85 * s, 0), WHITE)
end

local function buildStudy()
	-- the floor, the rock it was torn out with, and the way up from the board
	lined(solid(V(40, 1.2, 30), O * CF(0, -0.6, 0), WHITE), 0.12)
	deco(V(39, 0.1, 29), O * CF(0, 0.02, 0), "D0D0DA", nil, { CastShadow = false })
	for i = 1, 5 do deco(V(38 - i * 6, 3.4, 28 - i * 4.4), O * CF((i % 2) - 0.5, -i * 3 + 0.2, (i % 3) - 1) * A(0, i * 0.16, 0), i % 2 == 0 and "29253D" or "38324F", "Slate") end
	for i = 0, 7 do
		solid(V(7, 1.2, 3.5), CF(-14, (i + 1) * 0.75 - 0.6, 68.4 + i * 3.1), i % 2 == 0 and "13121C" or "DAD6E2", "Marble")
	end
	for ix = 0, 5 do -- the living room's grey check rug
		for iz = 0, 3 do
			if (ix + iz) % 2 == 0 then deco(V(2.4, 0.06, 2.4), O * CF(-3 + ix * 2.4, 0.1, 1 + iz * 2.4), "8E8E9C", "Fabric", { CastShadow = false }) end
		end
	end
	-- two walls, and the skirting along them
	lined(solid(V(1, 14, 30), O * CF(-20.5, 6.4, 0), WHITE), 0.12)
	lined(solid(V(41, 14, 1), O * CF(-0.5, 6.4, 15.5), WHITE), 0.12)
	deco(V(0.3, 0.9, 30), O * CF(-19.9, 0.5, 0), "D8D8E0")
	deco(V(40, 0.9, 0.3), O * CF(0, 0.5, 14.9), "D8D8E0")
	local lamp = deco(V(0.4, 0.4, 0.4), O * CF(-3, 10, 2), "FFFFFF", nil, { Transparency = 1 })
	K.light(lamp, hex("FFF6E8"), 34, 0.55)

	-- the south wall's painting: a raft in a grey sea, everyone on it in a cap with points
	local pic = O * CF(6, 7.4, 14.9)
	lined(deco(V(18, 8.6, 0.3), pic, "C9C9D2"), 0.1)
	local g = face(deco(V(17, 7.6, 0.1), pic * CF(0, 0, -0.2), "8E8E98"), Enum.NormalId.Front, 24)
	g.ClipsDescendants = true
	for i, c in { "74747E", "8C8C96", "A8A8B2", "C4C4CC", "9A9AA4" } do frame(g, -20, -10 + (i - 1) * 24, 460, 30, c, i % 2 == 0 and 2 or -1) end
	for i, c in { "4A4A54", "3A3A44", "2C2C36", "20202A" } do frame(g, -20, 92 + (i - 1) * 24, 460, 40, c, i % 2 == 0 and -2 or 2) end
	frame(g, 96, 104, 210, 12, "16161C", -4, 2)
	frame(g, 200, 14, 6, 96, "16161C", 5, 2)
	frame(g, 204, 28, 62, 58, "D8D8DE", 9, 2)
	for i, x in { 112, 134, 158, 178, 226, 250, 276 } do
		local y = 86 - (i * 5) % 14 - i * 1.6
		frame(g, x, y, 11, 24, i % 2 == 0 and "0E0E14" or "E8E8EE", (i % 3 - 1) * 12, 2)
		frame(g, x + 1, y - 9, 9, 9, "F4F4F8", 0, 2)
		for s = -1, 1, 2 do frame(g, x + 3 + s * 5, y - 15, 4, 9, i % 2 == 0 and "E8E8EE" or "0E0E14", s * 32, 2) end
	end

	-- the west wall: a small clown, the window with the lawn in it, the big harlequin
	local west = O * A(0, -math.pi / 2, 0) -- its -Z looks into the room; X runs along the wall
	local small = west * CF(12.2, 8.6, 19.9)
	lined(deco(V(3.4, 4.2, 0.25), small * A(0, 0, 0.05), "9A9AA4"))
	ball(1.7, small * CF(0, -0.1, 0.4), WHITE)
	ball(0.4, small * CF(0, -0.1, -0.5), "BD2438")
	for s = -1, 1, 2 do ball(0.9, small * CF(s * 0.95, 0.5, 0.15), "5A5A66") ball(0.18, small * CF(s * 0.3, 0.2, -0.42), INK) end
	local win = west * CF(6.4, 7, 19.9)
	deco(V(4.6, 6.6, 0.12), win, "38F03C", "Neon", { CastShadow = false })
	deco(V(4.6, 2, 0.16), win * CF(0, 2.3, 0), "C8D4DC", nil, { CastShadow = false })
	deco(V(1.7, 1.6, 0.2), win * CF(-1.2, 1.5, 0), "8E969E", nil, { CastShadow = false })
	for _, b in { { V(5.6, 0.6, 0.6), V(0, 3.4, 0) }, { V(6.2, 0.7, 1), V(0, -3.5, 0) }, { V(0.6, 7, 0.6), V(-2.6, 0, 0) }, { V(0.6, 7, 0.6), V(2.6, 0, 0) }, { V(4.8, 0.3, 0.4), V(0, 0.2, 0) }, { V(0.3, 6.6, 0.4), V(0, 0, 0) } } do
		lined(deco(b[1], win * CF(b[2]) * CF(0, 0, -0.15), WHITE), 0.04)
	end
	local big = west * CF(-3, 7.8, 19.9)
	lined(deco(V(8, 9.6, 0.3), big, "3A3A46"), 0.1)
	for i = 0, 4 do -- diamonds behind him
		for j = 0, 5 do if (i + j) % 2 == 0 then deco(V(1.15, 1.15, 0.06), big * CF(-3 + i * 1.5, -3.8 + j * 1.5, -0.17) * A(0, 0, math.pi / 4), "565664", nil, { CastShadow = false }) end end
	end
	local at = big * CF(0, -0.3, -0.15)
	deco(V(4.2, 5.2, 0.3), at * CF(0, 0, -0.1), WHITE).Shape = Enum.PartType.Block
	for s = -1, 1, 2 do
		deco(V(2, 3.6, 0.34), at * CF(s * 1.35, 2.75, -0.12) * A(0, 0, -s * 0.7), s < 0 and INK or "D8D8E0")
		K.ball(0.8, at * CF(s * 2.7, 4.2, -0.3), hex("E7C94B"), nil, m)
		deco(V(1, 0.34, 0.1), at * CF(s * 0.95, 0.7, -0.3) * A(0, 0, s * 0.35), INK)
		deco(V(0.3, 1.5, 0.08), at * CF(s * 0.95, 0.3, -0.29), "BD2438")
		deco(V(1.3, 0.24, 0.1), at * CF(s * 0.6, -1.35, -0.3) * A(0, 0, s * 0.5), "BD2438")
	end
	deco(V(0.5, 0.9, 0.3), at * CF(0, -0.2, -0.35), "E2E2EA")
	for i = -3, 3 do deco(V(1.1, 1.1, 0.12), at * CF(i * 0.9, -2.9 - (i % 2) * 0.25, -0.32) * A(0, 0, math.pi / 4), i % 2 == 0 and INK or WHITE) end

	-- the desk, its chair, a pack of cards mid-game, and the hat rack
	local desk = O * CF(-9, 0, -2) * A(0, 0.5, 0)
	lined(solid(V(9, 0.7, 4.4), desk * CF(0, 3.2, 0), WHITE))
	for s = -1, 1, 2 do lined(solid(V(2, 2.9, 4), desk * CF(s * 3.3, 1.45, 0), WHITE)) end
	for i = 0, 6 do deco(V(0.5, 0.04, 0.75), desk * CF(-2.4 + i * 0.55, 3.58 + i * 0.004, math.sin(i * 2.3) * 0.7) * A(0, i * 1.7, 0), i % 3 == 0 and "BD2438" or "FFFFFF", nil, { CastShadow = false }) end
	deco(V(0.9, 0.3, 1.2), desk * CF(2.6, 3.7, 0.6) * A(0, 0.3, 0), "8D7CEB")
	cyl(1.1, 0.55, desk * CF(3.8, 3.85, -1.2) * A(math.pi / 2, 0, 0.8), "0B0B10")
	local seat = Instance.new("Seat")
	seat.Anchored, seat.Size, seat.CFrame, seat.Color, seat.Material = true, V(3, 0.8, 3), desk * CF(0, 1.9, 3.9), hex("1A1A20"), Enum.Material.Fabric
	seat.TopSurface, seat.Parent = Enum.SurfaceType.Smooth, m
	solid(V(3, 4, 0.7), desk * CF(0, 4, 5.4) * A(0.12, 0, 0), "1A1A20", "Fabric")
	cyl(1.6, 0.5, desk * CF(0, 0.8, 3.9), "3A3A42", "Metal")
	local rack = O * CF(-1.6, 0, -5)
	cyl(0.3, 2.6, rack * CF(0, 0.2, 0), INK, "Metal")
	cyl(7.4, 0.3, rack * CF(0, 3.9, 0), INK, "Metal", { CanCollide = true })
	for i = 0, 3 do deco(V(0.16, 1.2, 0.16), rack * A(0, i * math.pi / 2, 0) * CF(0, 7.2, -0.45) * A(0.7, 0, 0), INK, "Metal") end
	cyl(0.14, 2, rack * CF(-0.9, 7.1, 0) * A(0, 0, 0.5), WHITE) -- his white hat, hung by the brim
	cyl(0.9, 1.3, rack * CF(-1.12, 7.5, 0) * A(0, 0, 0.5), WHITE)
	cyl(0.24, 1.34, rack * CF(-0.98, 7.24, 0) * A(0, 0, 0.5), INK)

	-- the piano
	local p = X.PIANO
	lined(solid(V(9, 7, 2.2), p * CF(0, 3.5, 0.6), WHITE))
	lined(solid(V(9, 0.6, 2), p * CF(0, 3.2, -1.3), WHITE))
	for s = -1, 1, 2 do lined(solid(V(0.6, 3, 0.6), p * CF(s * 4.1, 1.5, -1.9), WHITE), 0.04) end
	for i = -1, 1 do deco(V(0.25, 0.2, 0.7), p * CF(i * 0.5, 0.5, -0.7), "C8A840", "Metal") end
	deco(V(8.4, 0.3, 0.3), p * CF(0, 6.4, -0.62), "D8D8E0")
	local keys = deco(V(1.35, 0.24, 8.2), p * CF(0, 3.6, -1.55) * A(0, math.pi / 2, 0), "FFFFFF") -- turned, because a Top face reads along Z
	keys.Name = "PianoKeys"
	local kg = face(keys, Enum.NormalId.Top, 40, 0.2) -- 328 x 54
	for i = 1, 41 do frame(kg, i * 8, 0, 1, 54, "8A8A94") if i % 7 ~= 3 and i % 7 ~= 0 then frame(kg, i * 8 - 2, 0, 5, 32, INK) end end
	local stand = deco(V(3.6, 2.3, 0.12), p * CF(0, 5.2, -0.75) * A(-0.12, 0, 0), "FBF8EC")
	lined(stand, 0.03)
	local sg = face(stand, Enum.NormalId.Front, 60, 0.2) -- the tune, one note for each letter of the game's name
	for l = 0, 4 do frame(sg, 10, 40 + l * 12, 196, 1, "505058") end
	for i, n in THEME do
		local x, y = 30 + (i - 1) * 23, 88 - (X.stave(n) - 2) * 6
		frame(sg, x, y - 4, 11, 8, INK, -18, 2)
		frame(sg, x + 10, y - 28, 2, 26, INK, 0, 2)
		if X.FLAT[n % 12] then word(sg, x - 10, y - 12, 10, 18, "b", INK) end
		if n == 0 then frame(sg, x - 4, y, 19, 1, "505058") end
		word(sg, x, 112, 12, 18, ("SUPABURB"):sub(i, i), "8A3030")
	end
	-- on the lid: a wizard with his cloak out, and a clown
	local wiz = p * CF(2.8, 7, 0.5)
	for i, d in { 1.1, 0.9, 0.7, 0.55 } do cyl(0.5, d, wiz * CF(0, i * 0.5 - 0.25, 0), INK) end
	for s = -1, 1, 2 do deco(V(1.3, 1.2, 0.1), wiz * CF(s * 0.75, 1.5, 0.1) * A(0, s * 0.3, s * 0.35), INK) end
	ball(0.55, wiz * CF(0, 2.3, 0), "E8E8EE")
	cyl(0.7, 0.4, wiz * CF(0, 2.75, 0), INK)
	local cl = p * CF(-2.6, 7, 0.4)
	outlined(function()
	ball(1.1, cl * CF(0, 0.5, 0), WHITE) ball(0.8, cl * CF(0, 1.3, 0), WHITE) ball(0.22, cl * CF(0, 1.3, -0.42), "BD2438")
	for s = -1, 1, 2 do ball(0.45, cl * CF(s * 0.42, 1.5, 0.1), INK) end
	end)
	local bench = Instance.new("Seat")
	bench.Anchored, bench.Size, bench.CFrame, bench.Color = true, V(4.4, 0.6, 1.8), p * CF(0, 1.9, -4.4) * A(0, math.pi, 0), hex("1A1A20")
	bench.TopSurface, bench.Parent = Enum.SurfaceType.Smooth, m
	for s = -1, 1, 2 do deco(V(0.4, 1.6, 1.4), p * CF(s * 1.7, 0.8, -4.4), "1A1A20") end
	World.label(stand, "DAD'S PIANO", "EDEBF0", V(0, 4.6, 0))
	local play = World.prompt(keys, "Play", "PIANO", 10)
	play.Triggered:Connect(function(pl) Net.Hangout:FireClient(pl, "piano") end)

	-- the safe, hollow, with its door on a hinge
	local s = O * CF(-17, 0, -11.4) * A(0, -math.pi / 2, 0) -- the door looks into the room
	lined(solid(V(5.4, 0.5, 5), s * CF(0, 0.25, 0), WHITE))
	lined(solid(V(5.4, 0.5, 5), s * CF(0, 5.75, 0), WHITE))
	for x = -1, 1, 2 do lined(solid(V(0.5, 5, 5), s * CF(x * 2.45, 3, 0), WHITE)) end
	solid(V(5, 5, 0.5), s * CF(0, 3, 2.25), "2A2A32")
	deco(V(4.4, 0.2, 4), s * CF(0, 2.7, 0.2), "8A8A94", "Metal")
	deco(V(2.4, 0.9, 1.9), s * CF(-0.6, 3.25, 0.2) * A(0, 0.15, 0), "7A4A22") -- the old printing of the joke book
	deco(V(2.2, 0.6, 1.95), s * CF(-0.5, 3.25, 0.1) * A(0, 0.15, 0), "E8E0C8")
	deco(V(1.2, 0.35, 1.7), s * CF(1.3, 2.98, 0) * A(0, -0.2, 0), "5A6470")
	for i = 0, 5 do deco(V(1.3, 0.04, 1), s * CF(-0.9 + (i % 3) * 0.9, 0.56 + i * 0.05, -0.6 + (i % 2) * 0.8) * A(0, i * 0.7, 0), i % 2 == 0 and "D8D2BC" or "C4BEA8", nil, { CastShadow = false }) end
	outlined(function() harlequin(s * CF(0, 6, 0), 1.25) end)
	local door = Instance.new("Model")
	local function dp(size, cf, color, mat)
		local q = K.part(size, cf, hex(color), mat, door, { CanCollide = false })
		return q
	end
	local slab = dp(V(4.3, 4.9, 0.4), s * CF(0, 3, -2.35), WHITE)
	lined(slab)
	local front = lined(dp(V(3.7, 4.2, 0.1), s * CF(0, 3, -2.58), "EDEDF2"), 0.03)
	for i, q in { { 0.9, "2A2A30" }, { 0.6, "D8D8E0" } } do K.cyl(0.14 + i * 0.05, q[1], s * CF(1.1, 3.7, -2.66) * A(math.pi / 2, 0, 0), hex(q[2]), "Metal", door) end
	dp(V(0.25, 0.9, 0.3), s * CF(1.1, 2.6, -2.72), "2A2A30", "Metal")
	for y = -1, 1, 2 do K.cyl(0.8, 0.3, s * CF(-2.2, 3 + y * 1.6, -2.5), hex("8A8A94"), "Metal", door) end
	local clef = face(front, Enum.NormalId.Front, 40, 0.4)
	word(clef, 12, 104, 34, 34, "♪", "8A3030", Enum.Font.SourceSans, -8)
	door.WorldPivot = s * CF(-2.2, 3, -2.3)
	door.Parent = m
	local hold = deco(V(1, 1, 1), s * CF(0, 3, -1.4), INK, nil, { Transparency = 1 })
	safe.door, safe.home, safe.prompt = door, door.WorldPivot, World.prompt(hold, "Try the dial", "DAD'S SAFE", 9)

	-- the magic chest: white, yellow stars and a moon, a rounded lid, somebody's birthday cake on top
	local c = O * CF(14.4, 0, 8.6) * A(0, 0.35, 0)
	local body = lined(solid(V(6.4, 2.6, 3.8), c * CF(0, 1.3, 0), WHITE))
	lined(solid(V(6.6, 0.7, 4), c * CF(0, 2.95, 0), WHITE))
	lined(solid(V(6.4, 0.5, 2.8), c * CF(0, 3.5, 0), WHITE))
	local function stars(part, side, w, h, seed, moon)
		local gui, rng = face(part, side, 30, 1), Random.new(seed) -- lit like the wood, so the bite out of the moon doesn't show
		for _ = 1, math.floor(w * h * 0.75) do
			local size = rng:NextInteger(12, 36)
			word(gui, rng:NextInteger(2, math.floor(w * 30) - 26), rng:NextInteger(0, math.floor(h * 30) - 22), size, size, rng:NextNumber() < 0.75 and "★" or "●", "FFE21A", Enum.Font.SourceSans, rng:NextInteger(-20, 20))
		end
		if moon then -- a disc with a white one bitten out of it
			for i, d in { { 0, 0, 52, "FFE21A" }, { 16, -6, 46, WHITE } } do
				local corner = Instance.new("UICorner")
				corner.CornerRadius, corner.Parent = UDim.new(1, 0), frame(gui, w * 13 + d[1], 12 + d[2], d[3], d[3], d[4], 0, 4 + i)
			end
		end
	end
	stars(body, Enum.NormalId.Front, 6.4, 2.6, 413, true)
	stars(body, Enum.NormalId.Left, 3.8, 2.6, 612)
	stars(body, Enum.NormalId.Right, 3.8, 2.6, 1025)
	outlined(function()
	cyl(0.12, 2.4, c * CF(0, 3.82, 0), "E8E8F0")
	cyl(0.9, 1.8, c * CF(0, 4.3, 0), "FFFFFF")
	cyl(0.2, 1.9, c * CF(0, 3.98, 0), "9FD8FF")
	for i = 0, 5 do ball(0.24, c * CF(math.cos(i * 1.05) * 0.68, 4.8, math.sin(i * 1.05) * 0.68), "BD2438") end
	end)
	local rim = Instance.new("Highlight")
	rim.FillTransparency, rim.OutlineColor, rim.OutlineTransparency, rim.DepthMode = 1, hex(INK), 0, Enum.HighlightDepthMode.Occluded
	rim.Adornee, rim.Parent, figures.Parent = figures, figures, m
	World.label(body, "MAGIC CHEST · INVENTORY", "FFE21A", V(0, 5.4, 0))
	World.prompt(body, "Open", "JOHN'S MAGIC CHEST", 10).Triggered:Connect(function(pl) Net.FX:FireClient(pl, "openmenu", { menu = "profile", tab = "items" }) end)
end

------------------------------------------------------------------ the horn pile
local PILE = V(-57, 0, 18)
local function horn(cf, s, metal, bulb, plain) -- a squeeze bulb, a pipe with a loop in it, a flared bell; the bell opens along -Z
	ball(1.1 * s, cf * CF(0, 0, 1.5 * s), bulb, "Rubber")
	local lie = A(math.pi / 2, 0, 0)
	cyl(1.7 * s, 0.26 * s, cf * CF(0, 0, 0.3 * s) * lie, metal, "Metal")
	if not plain then cyl(0.3 * s, 1 * s, cf * CF(0, 0.36 * s, 0.1 * s) * A(0, 0, math.pi / 2), metal, "Metal") end
	for i, d in { 0.55, 0.85, 1.3 } do cyl(0.36 * s, d * s, cf * CF(0, 0, (-0.35 - i * 0.32) * s) * lie, metal, "Metal") end
	cyl(0.05 * s, 1.1 * s, cf * CF(0, 0, -1.5 * s) * lie, "1A1A1E", nil, { CastShadow = false })
end
local function buildPile()
	local rng = Random.new(69 + 413)
	local metals, bulbs = { "C8A040", "B8BCC4", "D8B85A", "9A9EA8" }, { "1A1A1E", "7A1A1A", "3A2A5A" }
	local n = 0
	for ring, r in { 5.2, 3.9, 2.6, 1.3, 0 } do -- a heap: wide at the bottom, one on top
		local count = ({ 12, 10, 7, 4, 1 })[ring]
		for i = 1, count do
			n += 1
			local a = i / count * math.pi * 2 + ring
			horn(CF(PILE + V(math.cos(a) * r, ring * 0.95 - 0.35, math.sin(a) * r)) * A(rng:NextNumber(-0.45, 0.45), rng:NextNumber(0, 6.28), rng:NextNumber(-0.5, 0.5)),
				rng:NextNumber(0.95, 1.35), metals[n % 4 + 1], bulbs[n % 3 + 1], ring < 3)
		end
	end
	for ring, d in { 9.6, 7, 4 } do cyl(1.1, d, CF(PILE + V(0, ring * 1.1 - 0.55, 0)), "5A4A2E", nil, { CanCollide = true }) end -- what you stand on, dark between the horns
	local bed = cyl(4.4, 11.6, CF(PILE + V(0, 2.2, 0)), "FFFFFF", nil, { Transparency = 1, CanTouch = true })
	for i, b in { { 2.8, V(-2.6, 8.6, 1), "FF9AE0" }, { 1.8, V(2, 10.8, -1.4), "8DE0FF" }, { 1.2, V(0.2, 13, 0.8), "C8A8FF" } } do -- what drifts up off whoever is asleep
		local q = ball(b[1], CF(PILE + b[2]), b[3], "Neon", { Transparency = 0.72, CastShadow = false })
		q.Name = "Bubble"
		q:SetAttribute("Phase", i * 2)
	end
	K.light(deco(V(0.4, 0.4, 0.4), CF(PILE + V(3, 8, -2)), INK, nil, { Transparency = 1 }), hex("E8D8FF"), 18, 1)
	World.label(bed, "HORN PILE · DREAM BUBBLES", "C8A8FF", V(0, 4.4, 0))

	local quiet = {}
	bed.Touched:Connect(function(hit)
		local pl = Players:GetPlayerFromCharacter(hit.Parent)
		if not pl or quiet[pl] then return end
		quiet[pl] = true
		Net.Hangout:FireAllClients("honk", PILE)
		Hangout.onHonk(pl)
		task.delay(1.6, function() quiet[pl] = nil end)
	end)
	World.prompt(bed, "Lie down", "HORN PILE", 9).Triggered:Connect(function(pl)
		if pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe") or pl:GetAttribute("Transforming") then return end
		Pvp.stepOff(pl) -- or the gate would start without them
		Net.Hangout:FireAllClients("honk", PILE)
		task.wait(0.7)
		Dreams.enter(pl) -- it looks again whether they may
	end)
end

------------------------------------------------------------------ the turntables and their floor
local function buildDecks()
	local floor = Instance.new("Model")
	floor.Name = "DanceFloor"
	local n, t = X.TILES, X.TILE
	K.part(V(n * t + 0.8, 0.14, n * t + 0.8), X.FLOOR * CF(0, 0.07, 0), hex(INK), nil, floor)
	for i = 1, n do
		for j = 1, n do
			local q = K.part(V(t - 0.14, 0.1, t - 0.14), X.FLOOR * CF((i - (n + 1) / 2) * t, 0.14, (j - (n + 1) / 2) * t), hex("1E1B2C"), "SmoothPlastic", floor, { CastShadow = false })
			q.Name = i .. "," .. j
		end
	end
	floor.Parent = m
	for s = -1, 1, 2 do
		local groove = deco(V(2.3, 0.03, 0.14), X.DESK * CF(s * 2.8, 4.1, 0), "6A6A74", nil, { CastShadow = false })
		groove.Name = "Groove"
		for h = 0, 1 do
			local cone = cyl(0.12, 1.2, X.DESK * CF(s * 7, 1.2 + h * 2.8, 0.3 - 1.27) * A(math.pi / 2, 0, 0), "5A5A66")
			cone.Name = "Cone"
		end
	end
	m:SetAttribute("Record", 0) -- none; client/Hangout plays whatever this says, from the moment Since says
	m:SetAttribute("Since", 0)
	local hold = deco(V(1, 1, 1), X.DESK * CF(0, 3.6, 0), INK, nil, { Transparency = 1 })
	local pr = World.prompt(hold, "Put a record on", "TURNTABLES", 11)
	local last = 0
	pr.Triggered:Connect(function(pl)
		if os.clock() - last < 1 then return end
		last = os.clock()
		local k = (m:GetAttribute("Record") + 1) % (#X.RECORDS + 1)
		m:SetAttribute("Since", workspace:GetServerTimeNow())
		m:SetAttribute("Record", k)
		pr.ActionText = k == 0 and "Put a record on" or k == #X.RECORDS and "Lift the needle" or "Change the record"
		Net.Hangout:FireAllClients("scratch", X.DESK.Position)
		if k > 0 then Data.toast(pl, "NOW PLAYING: " .. X.RECORDS[k].name, X.RECORDS[k].colors[1]) end
	end)
end

------------------------------------------------------------------ the Echeladder
local function give(pl, secret, amount) -- once per player
	local p = Data.get(pl)
	if not p or p.Secrets[secret] then return false end
	p.Secrets[secret] = true
	Data.addGrist(pl, amount)
	Data.checkUnlocks(pl)
	Data.push(pl)
	return true
end
local function buildLadder()
	local L, h, w = X.LADDER, X.RUNG_H * X.RUNGS, X.WIDE
	local frame3d = solid(V(w + 1, h + 1, 2.6), L * CF(0, (h + 1) / 2, 1.4), "4A92F7")
	frame3d.CastShadow = false
	deco(V(w + 1, 0.3, 2.6), L * CF(0, h + 1.1, 1.4), "C7E6FF")
	for s = -1, 1, 2 do deco(V(0.2, h + 1, 2.6), L * CF(s * (w / 2 + 0.6), (h + 1) / 2, 1.4), "8CC8FF") end
	local board = deco(V(w, h, 0.1), L * CF(0, (h + 1) / 2, 0.08), "0B0B10", nil, { CastShadow = false })
	board.Name = "Rungs" -- client/Hangout letters it: lit up to the rung you have reached
	-- the panel's scroll bar runs up the side of it, and that is what you climb
	local bar = L * CF(w / 2 + 1.7, 0, 0)
	solid(V(2, h + 1, 1.4), bar * CF(0, (h + 1) / 2, 0.9), "EDEBE4")
	deco(V(1.5, 3, 0.2), bar * CF(0, h * 0.4, 0.14), "A9C6F2")
	for _, y in { 1.2, h - 0.2 } do deco(V(0.7, 0.7, 0.14), bar * CF(0, y, 0.14) * A(0, 0, math.pi / 4), INK) end
	local y = 0
	while y < h + 1 do
		local len = math.min(32, math.ceil((h + 1 - y) / 2) * 2)
		local truss = Instance.new("TrussPart")
		truss.Anchored, truss.Size, truss.CFrame, truss.Transparency, truss.CastShadow = true, V(2, len, 2), bar * CF(0, y + len / 2, -0.8), 1, false
		truss.Parent = m
		y += len
	end
	solid(V(w + 4.4, 0.5, 7), L * CF(0.8, h + 1.2, 3.8), "4A92F7")
	deco(V(w + 4, 0.1, 6.6), L * CF(0.8, h + 1.5, 3.8), "C7E6FF", nil, { CastShadow = false })
	for _, r in { { V(w + 4.4, 2.6, 0.4), V(0.8, h + 2.7, 7.1) }, { V(0.4, 2.6, 6.6), V(-w / 2 - 1.2, h + 2.7, 3.8) }, { V(0.4, 2.6, 6.6), V(w / 2 + 2.8, h + 2.7, 3.8) } } do
		solid(r[1], L * CF(r[2]), "4A92F7") -- or you climb it, keep walking, and fall off the back
	end
	local sign = deco(V(w + 1, 3, 0.4), L * CF(0, h + 3.2, 0.5), "4A92F7", nil, { CastShadow = false })
	word(face(sign, Enum.NormalId.Front, 24, 0), 8, 6, (w + 1) * 24 - 16, 60, "ECHELADDER", "FFFFFF", Enum.Font.Bangers)
	local foot = deco(V(1, 1, 1), bar * CF(0, 4, -1), INK, nil, { Transparency = 1 })
	World.label(foot, "ECHELADDER · CLIMB IT", "8CC8FF", V(0, 4, 0))
	K.light(deco(V(0.4, 0.4, 0.4), L * CF(-1, 9, -10), INK, nil, { Transparency = 1 }), hex("9FD0FF"), 24, 0.6)
	for _, up in { 30, 54 } do K.light(deco(V(0.4, 0.4, 0.4), L * CF(-1, up, -10), INK, nil, { Transparency = 1 }), hex("9FD0FF"), 26, 0.6) end
	-- the ceramic porkhollow: blue, spotted, asleep on its feet
	local pig = L * CF(-3.4, h + 1.5, 4.4) * A(0, 0.5, 0)
	local BLUE, SPOT = "58B4FF", "4A8AF0"
	local body = ball(3, pig * CF(0, 1.9, 0), BLUE)
	body.CanCollide = true
	ball(2.7, pig * CF(0, 1.95, 0.6), BLUE)
	ball(1.9, pig * CF(0, 1.9, -1.3), BLUE)
	cyl(0.3, 1, pig * CF(0, 1.8, -2.2) * A(math.pi / 2, 0, 0), "FFFFFF")
	for s = -1, 1, 2 do
		ball(0.2, pig * CF(s * 0.2, 1.8, -2.34), INK)
		deco(V(0.45, 0.08, 0.1), pig * CF(s * 0.5, 2.3, -2.06), INK)
		deco(V(0.6, 0.7, 0.3), pig * CF(s * 0.65, 2.85, -1.2) * A(0, 0, s * 0.5), BLUE)
		for z = -1, 1, 2 do cyl(0.9, 0.75, pig * CF(s * 0.75, 0.45, 0.2 + z * 0.9), BLUE) end
		ball(1, pig * CF(s * 1.12, 2.3, 0.5), SPOT)
	end
	deco(V(0.2, 0.12, 1.1), pig * CF(0, 3.4, 0.2), INK)
	World.prompt(body, "Shake", "CERAMIC PORKHOLLOW", 8).Triggered:Connect(function(pl)
		Net.Hangout:FireAllClients("coins", body.Position)
		if give(pl, "porkhollow", PAY.porkhollow) then
			Net.FX:FireClient(pl, "lore", { title = "CERAMIC PORKHOLLOW", text = "It rattles. Whoever left it up here was saving for something, and forgot the pig, or forgot the ladder.\n\nA few coins drop out of the slot. You put the pig back exactly where it was. +" .. PAY.porkhollow .. " GRIST" })
		else
			Data.toast(pl, "IT RATTLES. YOU'VE HAD YOUR SHARE.", "8CC8FF")
		end
	end)
end

------------------------------------------------------------------ the piano's tune, and the safe
local OPEN_FOR = 25
local function swing(open)
	local v = Instance.new("NumberValue")
	v.Value = open and 0 or 1
	v.Changed:Connect(function(k) safe.door:PivotTo(safe.home * A(0, k * 1.9, 0)) end)
	local t = TweenService:Create(v, TweenInfo.new(1.1, Enum.EasingStyle.Quad), { Value = open and 1 or 0 })
	t.Completed:Connect(function() v:Destroy() end)
	t:Play()
end
local function openSafe()
	if safe.open then return end
	safe.open = true
	safe.prompt.ActionText = "Look inside"
	Net.Hangout:FireAllClients("safe", safe.home.Position)
	swing(true)
	task.delay(OPEN_FOR, function()
		safe.open = false
		safe.prompt.ActionText = "Try the dial"
		swing(false)
	end)
end
local played, budget = {}, {} -- [player] = how much of the tune they have right; { tokens, clock }
Net.Hangout.OnServerEvent:Connect(function(pl, kind, n)
	if kind ~= "note" or type(n) ~= "number" or n % 1 ~= 0 or n < 0 or n >= X.KEYS then return end
	local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - X.PIANO.Position).Magnitude > X.REACH then return end
	local b, now = budget[pl], os.clock()
	b = b or { 12, now }
	b[1], b[2] = math.min(12, b[1] + (now - b[2]) * 12), now -- twelve notes a second is faster than anyone plays, and slower than a script
	budget[pl] = b
	if b[1] < 1 then return end
	b[1] -= 1
	for _, other in Players:GetPlayers() do if other ~= pl then Net.Hangout:FireClient(other, "note", n) end end -- they heard their own at once
	local k = (played[pl] or 0) + 1
	k = THEME[k] == n and k or THEME[1] == n and 1 or 0
	played[pl] = k
	if k == #THEME then
		played[pl] = 0
		openSafe()
	end
end)
Players.PlayerRemoving:Connect(function(pl) played[pl], budget[pl] = nil, nil end)

function Hangout.build()
	buildStudy()
	buildPile()
	buildDecks()
	buildLadder()
	m.Parent = workspace:WaitForChild("World")
	safe.prompt.Triggered:Connect(function(pl)
		if not safe.open then
			return Net.FX:FireClient(pl, "lore", { title = "DAD'S SAFE", text = "The combination is on a card in the desk. You try it. Nothing happens.\n\nSomebody has drawn a music note on the door, just under the dial." })
		end
		local first = give(pl, "safe", PAY.safe)
		Net.FX:FireClient(pl, "lore", { title = "WHAT DAD KEPT", text = "A very old printing of a very heavy book of jokes. A book about shaving, for when you're older. And cuttings from the newspaper, decades of them, every one about something falling out of the sky.\n\nHe knew. He baked you a cake anyway."
			.. (first and "\n\n+" .. PAY.safe .. " GRIST · NEW EMOTE: ENCORE" or "") })
	end)
end

return Hangout
