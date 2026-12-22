--[[ Dirk's room, where PvBots begins and where it comes back to (shared/Bots, server/Runs). Built by World.buildFloor.

From act 6 act 2, pages 6417-6441 (04514-04537): a white room drawn in black line. The wall on the left has Lil Cal sitting
on the long desk, the window and the posters; in the corner the red sendificator stands on cinder blocks; along the wall
on the right run the turntables under the big screen, then the wardrobifier with its orange cap, then the fan. The computer
desk and the bed stand out in the room, the bed with its coloured rings and a pile of hats and plush at its foot. There
are seagulls on everything. The panels cut the two near walls away, and so does this: that is where the camera looks in from.

The posters of real people and shows are left out; what hangs there instead is his cap, and paper. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)

local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local W, D, H = 84, 72, 26 -- width, depth and height, in studs: near twice life size, so there is room to fight
local FLOOR = "C6CAD4"
local WHITE, PAPER, INK, GREY, DARK, RED, ORANGE = "FFFFFF", "F2F2F4", "101014", "9A9AA0", "4A4A50", "E81414", "F2740A"

local Room = { W = W, D = D, RING = 22 } -- RING: how far from the middle things come in

function Room.build(o, m, own) -- own: World's gull and plush, its prompt and its surface
	local rng = Random.new(6417)
	local function box(size, cf, color, solid, mat, thick) -- everything in the room has the comic's black line round it
		local p = K.part(size, cf, hex(color), mat, m, { CanCollide = solid == true, CanQuery = solid == true })
		if thick ~= false then
			local ink = Instance.new("SelectionBox")
			ink.LineThickness, ink.Color3, ink.SurfaceTransparency, ink.Adornee, ink.Parent = thick or 0.07, hex(INK), 1, p, p
		end
		return p
	end
	local function cyl(h, d, cf, color, mat) return K.cyl(h, d, cf, hex(color), mat, m) end
	local function cinder(cf, n) -- a stack of cinder blocks
		for i = 1, n do
			local b = cf * CF(0, (i - 0.5) * 1.7, 0)
			box(V(3.4, 1.7, 3), b, WHITE, true, nil, 0.05)
			for x = -1, 1, 2 do box(V(1, 0.95, 0.1), b * CF(x * 0.78, 0, 1.5), INK, false, nil, false) end
		end
	end
	local function desk(cf, w, d) -- a board on cinder blocks, 5 studs up
		box(V(w, 0.6, d), cf * CF(0, 5.4, 0), WHITE, true)
		for x = -1, 1, 2 do for z = -1, 1, 2 do cinder(cf * CF(x * (w / 2 - 2.2), 0, z * (d / 2 - 1.7)), 3) end end
	end
	local function plush(cf, body, head) -- somebody sewn together in a hurry
		B.ellipsoid(V(1.7, 2.3, 1.5), hex(body), cf * CF(0, 1.1, 0), m)
		K.ball(1.7, cf * CF(0, 2.7, 0), hex(head), nil, m)
		for x = -1, 1, 2 do
			K.ball(0.42, cf * CF(x * 0.34, 2.95, 0.72), hex(WHITE), nil, m)
			K.ball(0.18, cf * CF(x * 0.3, 2.95, 0.92), hex(INK), nil, m)
			B.ellipsoid(V(0.6, 0.6, 1.9), hex(body), cf * CF(x * 0.5, 0.35, 1), m)
		end
	end
	local function cap(cf, s, color) -- his cap: the crown, and the brim out to one side
		B.ellipsoid(V(2, 1.6, 0.3) * s, hex(color), cf * CF(-0.2 * s, 0.1 * s, 0), m)
		K.part(V(1.7, 0.35, 0.3) * s, cf * CF(1.1 * s, -0.45 * s, 0) * A(0, 0, -0.12), hex(color), nil, m)
	end
	local function hat(cf, color) -- one of the pile's
		B.ellipsoid(V(3, 1.9, 3), hex(color), cf, m)
		B.ellipsoid(V(2.4, 0.3, 2.6), hex(color), cf * CF(0, -0.5, 2), m)
	end

	------------------------------------------------------------------ the floor and the two walls
	box(V(W + 2, 4, D + 2), CF(o + V(0, -2, 0)), FLOOR, true, nil, 0.16)
	box(V(W + 4, H, 2), CF(o + V(0, H / 2, -D / 2 - 1)), WHITE, true, nil, 0.16)
	box(V(2, H, D + 2), CF(o + V(-W / 2 - 1, H / 2, 0)), WHITE, true, nil, 0.16)
	for _, w in { { V(W, 90, 2), V(0, 45, D / 2 + 1) }, { V(W, 90, 2), V(0, 45, -D / 2 - 1) }, { V(2, 90, D), V(W / 2 + 1, 45, 0) }, { V(2, 90, D), V(-W / 2 - 1, 45, 0) } } do
		K.part(w[1], CF(o + w[2]), hex(WHITE), nil, m, { Transparency = 1, CanCollide = true }) -- nobody falls out, or climbs over
	end
	local N = CF(o + V(0, 0, -D / 2)) -- each wall's own frame: x along it to the right as you face it, z out into the room
	local L = CF(o + V(-W / 2, 0, 0)) * A(0, math.pi / 2, 0)

	------------------------------------------------------------------ the left wall
	desk(L * CF(-1, 0, 4), 30, 7)
	-- the window, sash up, blue outside with cloud in it
	local win = L * CF(3, 15, 0)
	box(V(10.6, 15, 0.8), win * CF(0, 0, 0.2), WHITE)
	box(V(8.8, 13, 0.3), win * CF(0, 0, 0.65), "2A9CF4")
	for _, c in { V(-2, 4, 0), V(1.8, 1.4, 0), V(-1.4, -2.4, 0), V(2.2, -4.4, 0) } do B.ellipsoid(V(4, 1.7, 0.2), hex(WHITE), win * CF(c + V(0, 0, 0.8)), m) end
	box(V(9.4, 0.7, 0.5), win * CF(0, 0.2, 0.9), WHITE)
	box(V(11.6, 0.8, 2), win * CF(0, -7.6, 1), WHITE)
	-- where Lil Cal sits (client/Arena puts him there), and the katana across the desk beside him
	local seat = L * CF(-11, 5.7, 3.4)
	m:SetAttribute("Cal", seat)
	local cal = K.part(V(4, 6, 4), seat * CF(0, 2.5, 0), hex(WHITE), nil, m, { Transparency = 1 })
	K.part(V(9, 0.14, 0.5), L * CF(-2, 5.85, 6.4) * A(0, 0.12, 0), hex("DADEE4"), "Metal", m)
	K.part(V(2.4, 0.3, 0.45), L * CF(-2, 5.85, 6.4) * A(0, 0.12, 0) * CF(-5.6, 0.05, 0), hex(INK), nil, m)
	box(V(7, 9.4, 0.3), L * CF(-11, 16.4, 0.3) * A(0, 0, 0.05), "2A2A30")
	cap(L * CF(-11, 17, 0.6), 1.7, ORANGE)
	-- spare robot arms, and one of the plush
	for i = 0, 1 do
		local a = L * CF(4 + i * 5, 5.9, 5) * A(0, 0.5 + i, 0)
		for k = 0, 2 do B.ellipsoid(V(1.2, 0.9, 1.4), hex(GREY), a * CF(k * 0.9, 0, 0), m) end
		K.part(V(1.8, 0.16, 0.16), a * CF(3.4, 0, 0.3) * A(0, 0.4, 0), hex(i == 0 and "3E9A1E" or DARK), nil, m)
	end
	plush(L * CF(11, 5.7, 3.2) * A(0, 0.3, 0), "4A38D0", "F6E24A")
	-- posters on up to the corner
	box(V(6, 8, 0.3), L * CF(13, 18, 0.3) * A(0, 0, 0.08), "B01818")
	box(V(5.4, 6.4, 0.3), L * CF(20, 19.6, 0.3) * A(0, 0, -0.06), "7A2AC0")
	B.ellipsoid(V(2.8, 3, 0.2), hex(RED), L * CF(20, 19.4, 0.55), m)
	box(V(7, 5.6, 0.3), L * CF(28.5, 19, 0.3) * A(0, 0, 0.05), "C8C8CC")
	box(V(7.6, 6, 0.4), L * CF(21.6, 3.4, 1.6) * A(-0.35, 0, 0), "2038B0") -- the blue sampler, propped up
	for x = -1, 1 do for y = -1, 1 do K.part(V(1.4, 1.1, 0.2), L * CF(21.6 + x * 2, 3.5 + y * 1.6, 1.9 - y * 0.58) * A(-0.35, 0, 0), hex((x + y) % 2 == 0 and "E8F0FF" or "8AB0FF"), nil, m) end end

	------------------------------------------------------------------ the corner: the sendificator ("It isn't a microwave", page 6432)
	local shelf = N * CF(-34.5, 0, 4.4)
	box(V(12, 0.6, 7.6), shelf * CF(0, 6, 0), WHITE, true)
	for x = -1, 1, 2 do cinder(shelf * CF(x * 3.6, 0, 0.8), 3) end
	box(V(1.2, 3, 5), shelf * CF(0, 7.2, 0), WHITE, true) -- books under it
	box(V(8.4, 0.5, 6), shelf * CF(0, 8.6, 0), WHITE, true)
	local s = shelf * CF(0, 11.7, 0) * A(0, 0.12, 0)
	local send = box(V(8, 5.6, 5.4), s, RED, true, nil, 0.1)
	box(V(4.8, 3.8, 0.2), s * CF(-1.2, -0.1, 2.75), "C40E0E")
	for i = -2, 2 do K.part(V(3.6, 0.09, 0.05), s * CF(-1.2, i * 0.5 - 0.2, 2.88) * A(0, 0, i % 2 == 0 and 0.35 or -0.35), hex("FFB0B0"), nil, m) end
	box(V(1.7, 0.8, 0.2), s * CF(2.6, 1.2, 2.75), INK, false, nil, false)
	K.part(V(1, 0.3, 0.1), s * CF(2.6, 1.2, 2.88), hex("FF7A3A"), "Neon", m)
	plush(s * CF(0, 2.8, 0), "F2D414", "6A3A20")

	------------------------------------------------------------------ the right wall: the decks under the screen
	local deck = N * CF(-3, 0, 5)
	box(V(44, 4.4, 9), deck * CF(0, 2.2, 0), DARK, true, nil, 0.09)
	box(V(43, 0.4, 8.2), deck * CF(0, 4.6, 0), GREY, false, nil, false)
	local plates = {}
	for i = 0, 3 do
		local c = deck * CF(-16.5 + i * 11, 4.9, 0)
		cyl(0.3, 7.4, c, INK)
		cyl(0.34, 6.2, c, "26262C")
		cyl(0.4, 2.2, c, i % 2 == 0 and "D8D8DC" or ORANGE)
		K.part(V(0.35, 0.35, 5), c * CF(4, 0.5, 0.4) * A(0, 0.3, 0), hex("E0E0E4"), "Metal", m)
		plates[i + 1] = c
		if i < 3 then for k = 0, 3 do K.part(V(0.5, 0.3, 0.9), c * CF(5.5, 0, -2.4 + k * 1.6), hex(k % 2 == 0 and WHITE or INK), nil, m) end end
	end
	local tvAt = N * CF(-3, 16.4, 0.7)
	box(V(34, 16.4, 1.4), tvAt, INK, false, nil, 0.1)
	local tv = K.part(V(32, 14.4, 0.2), tvAt * CF(0, 0.3, 0.75), hex("F2A400"), nil, m)
	local sg = own.surface(tv, Enum.NormalId.Back, 30)
	local function line(y, h, size, color)
		local t = Instance.new("TextLabel")
		t.Position, t.Size, t.BackgroundTransparency, t.Font, t.TextSize, t.TextColor3 = UDim2.fromScale(0.04, y), UDim2.fromScale(0.92, h), 1, Enum.Font.Bangers, size, hex(color)
		t.Text, t.TextWrapped, t.Parent = "", true, sg
		return t
	end
	local big, small = line(0.26, 0.42, 150, INK), line(0.68, 0.28, 70, WHITE) -- low on the screen: the top of it is behind the HUD from the landing
	-- the wardrobifier, carved, his cap on the door
	local wr = N * CF(26, 0, 2.4)
	box(V(10, 19, 4.4), wr * CF(0, 9.5, 0), GREY, true, nil, 0.09)
	box(V(11.4, 1.4, 5.2), wr * CF(0, 19.4, 0), "B4B4BA", false)
	for x = -1, 1, 2 do box(V(1.2, 17, 0.4), wr * CF(x * 4, 10, 2.3), "B4B4BA") end
	box(V(5.4, 12, 0.3), wr * CF(0, 11.4, 2.3), "B4B4BA")
	box(V(6.4, 2.6, 0.4), wr * CF(0, 2.4, 2.3), "B4B4BA")
	cap(wr * CF(0, 12.6, 2.7), 1.1, ORANGE)
	-- the fan (client/Arena turns it), and two small pictures over it
	local fan = N * CF(37, 0, 5)
	cyl(0.6, 5, fan * CF(0, 0.3, 0), GREY, "Metal")
	cyl(13, 0.7, fan * CF(0, 6.5, 0), "C8C8CE", "Metal")
	K.cyl(1, 6.6, fan * CF(0, 14.4, 0.6) * A(math.pi / 2, 0, 0), hex("D8D8DE"), "Metal", m)
	K.cyl(1.1, 5.8, fan * CF(0, 14.4, 0.65) * A(math.pi / 2, 0, 0), hex(WHITE), nil, m)
	m:SetAttribute("Fan", fan * CF(0, 14.4, 1.3))
	box(V(3.4, 4.6, 0.2), N * CF(34, 21.6, 0.3) * A(0, 0, 0.04), "D0D0D4")
	box(V(4.4, 3.4, 0.2), N * CF(39, 20.6, 0.3) * A(0, 0, -0.08), "6ACBF4")
	for i, c in { "E84A4A", "F2A400", "F6E24A", "5ADB52" } do K.part(V(2.6, 0.26, 0.1), N * CF(39, 21.3 - i * 0.3, 0.45) * A(0, 0, -0.5), hex(c), nil, m) end

	------------------------------------------------------------------ out in the room: the computer desk
	local pc = CF(o + V(-29, 0, 24)) * A(0, 0.32, 0)
	desk(pc, 19, 8)
	local screen = box(V(9, 6, 0.8), pc * CF(-3, 9.4, -1.6) * A(0, 0.2, 0), INK, true)
	K.part(V(8, 5, 0.1), pc * CF(-3, 9.4, -1.6) * A(0, 0.2, 0) * CF(0, 0, 0.45), hex("2AB8F4"), "Neon", m)
	box(V(1.6, 1.4, 1), pc * CF(-3, 6.2, -1.6), INK, false, nil, false)
	box(V(7.6, 0.4, 2.6), pc * CF(-3, 5.9, 1.8), "2A2A30")
	for i, c in { "F2D414", "E81414", "7A2AC0" } do box(V(2.4, 0.12, 3.2), pc * CF(4 + i * 0.9, 5.75 + i * 0.13, 0.6 + i * 0.5) * A(0, i * 0.7, 0), c, false, nil, 0.03) end
	local ch = pc * CF(-3, 0, 8.4) * A(0, 0.5, 0) -- and its chair
	cyl(0.5, 5, ch * CF(0, 0.4, 0), INK)
	cyl(2.6, 0.7, ch * CF(0, 1.6, 0), INK)
	box(V(4.6, 0.8, 4.6), ch * CF(0, 3.2, 0), INK, true, nil, false)
	box(V(4.4, 5.4, 0.8), ch * CF(0, 6.6, 2.2), GREY, true, "Fabric", 0.12)
	box(V(2.6, 1.6, 0.8), ch * CF(0, 10.4, 2.2), INK, false, nil, false)

	------------------------------------------------------------------ the bed, the hats and the plush
	local bed = CF(o + V(31.5, 0, 17)) * A(0, -0.06, 0)
	box(V(15, 2.6, 25), bed * CF(0, 1.3, 0), WHITE, true)
	box(V(15.6, 1, 20), bed * CF(0, 3, 1.6), PAPER, true)
	for i, c in { "E81414", "2A6AF0", "3E9A1E", ORANGE, "7A2AC0", "F2D414", INK, "E81414", "2A6AF0" } do -- the rings on his blanket
		local at = bed * CF(((i - 1) % 3 - 1) * 4.6 + rng:NextNumber(-0.6, 0.6), 3.5, ((i - 1) // 3 - 0.6) * 5.6 + rng:NextNumber(-0.8, 0.8))
		cyl(0.1, 1.5, at, c)
		cyl(0.14, 0.7, at, PAPER)
	end
	B.ellipsoid(V(11, 2.6, 5), hex(WHITE), bed * CF(0, 3.8, -9), m)
	plush(bed * CF(4, 3.6, 8) * A(0, 2.4, 0), RED, "F4E0D0")
	own.plush(bed * CF(-1, 4.4, -7), rng, m)
	local pile = o + V(27, 0, -5)
	for i = 1, 9 do
		local a = i * 2.4
		local r = 1.2 + i * 0.42
		own.plush(CF(pile + V(math.cos(a) * r, math.max(0, 1.6 - i * 0.2), math.sin(a) * r)) * A(0, a, 0), rng, m)
	end
	for i, c in { "3A3A40", "2A52D0", "2A9CF4", DARK, "9AD4F4" } do hat(CF(pile + V(math.cos(i * 1.3) * 3.4, 1.3 + (i % 2) * 1.1, math.sin(i * 1.3) * 3.4)) * A(0.2, i * 1.9, 0.15), c) end

	------------------------------------------------------------------ seagulls, everywhere
	for _, g in { { plates[1] * CF(0, 0.2, 0), 1.3, 0.6 }, { L * CF(17, 5.7, 5), 1.3, 2 }, { pc * CF(8, 5.8, 2.4), 1.3, -1 }, { wr * CF(1, 20.1, 0), 1.2, 0.3 },
		{ CF(o + V(16, 0, 31)), 1.4, 2.6 }, { bed * CF(-5, 3.6, 4), 1.2, 1.8 }, { CF(o + V(-37, 0, 34)), 1.2, -0.6 } } do
		own.gull(g[1] * A(0, g[3], 0), g[2], m)
	end

	return {
		send = own.prompt(send, "Sendificate", "THE RED BOX", 13),
		cal = own.prompt(cal, "Fist bump", "LIL CAL", 11),
		off = own.prompt(screen, "Log off", "CALL IT A DAY", 16),
		tv = function(title, sub, color) -- what the screen says
			if tv.Parent then big.Text, small.Text, tv.Color = title, sub, hex(color or "F2A400") end
		end,
	}
end

return Room
