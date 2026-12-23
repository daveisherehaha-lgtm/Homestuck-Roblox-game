--[[ What stands about on the floors of the kids' four Lands, in the Dream Bubble and on the Battlefield. After the comic: Wind and Shade (pages 3291, 3294, 4632),
Heat and Clockwork (3592, 4638), Frost and Frogs (4897, 5216), Light and Rain (3423), the Battlefield (5294, 5399). World.buildFloor calls props[land] for each spot
and marks[land] once, for what stands at the far end. Only what blocks the way is solid; the rest is for looking at. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)

local G = { props = {}, marks = {} }
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local SOLID, NEON = { CanCollide = true }, K.NEON
local hex = B.hex
local function part(size, cf, color, p, mat, props) return K.part(size, cf, hex(color), mat, p, props) end
local function cyl(h, d, cf, color, p, mat, props) return K.cyl(h, d, cf, hex(color), mat, p, props) end
local function rod(l, d, cf, color, p, mat, props) local q = part(V(l, d, d), cf, color, p, mat, props) q.Shape = Enum.PartType.Cylinder return q end -- lying along X
local function lamp(q, range, bright) K.light(q, q.Color, range, bright or 1) return q end
local function between(a, b, w, color, p, mat, props) return part(V(w, w, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, p, mat, props) end

------------------------------------------------------------------ Wind and Shade: slabs of blue rock, mushrooms that shine, trunks as big as houses, and the pipes
local BLUES = { "2A349C", "222A7E", "3640B4", "1B2266" }
local function shroom(cf, s, p, light) -- a bell of a cap, paler spots, a stem; it glows
	cyl(s * 1.1, s * 0.34, cf * CF(0, s * 0.55, 0), "BFF6F0", p, nil, NEON)
	for i, q in { { 0.26, 1.5 }, { 0.3, 1.2 }, { 0.26, 0.74 } } do cyl(s * q[1], s * q[2], cf * CF(0, s * (0.86 + i * 0.25), 0), i == 1 and "18B8C8" or "2EE0E6", p, i == 1 and "SmoothPlastic" or "Neon", NEON) end
	for i = 0, 2 do local a = i * 2.1 K.ball(s * 0.24, cf * CF(math.cos(a) * s * 0.46, s * 1.45, math.sin(a) * s * 0.46), hex("E8FFFC"), "Neon", p, NEON) end
	if light then lamp(K.ball(0.2, cf * CF(0, s * 1.2, 0), hex("4CF0F0"), "Neon", p, NEON), 16, 1.2) end
end
local function slabs(cf, h, rng, p) -- cracked rock: leaning blocks with their tops sheared off on a slant, splinters at the foot
	for i = 0, 3 do
		local a, k = i * 1.75 + rng:NextNumber(-0.3, 0.3), 1 - i * 0.2
		local s = V(rng:NextNumber(4, 5.4) * k, h * k * 0.7, rng:NextNumber(3.6, 5) * k)
		local at = cf * A(0, a, 0) * CF(0, s.Y * 0.44, -i * 1.5) * A(rng:NextNumber(-0.22, 0.12), rng:NextNumber(0, 1), rng:NextNumber(-0.16, 0.16))
		part(s, at, BLUES[i % 4 + 1], p, "Slate", i < 2 and SOLID or nil)
		local turn = A(0, math.floor(rng:NextNumber(0, 4)) % 2 * math.pi, 0)
		part(V(s.X, h * k * 0.42, s.Z), at * CF(0, s.Y / 2 + h * k * 0.21, 0) * turn, BLUES[(i + 2) % 4 + 1], p, "Slate").Shape = Enum.PartType.Wedge
		part(V(s.X * 0.8, 0.16, math.sqrt(s.Z ^ 2 + (h * k * 0.42) ^ 2) * 0.8), at * CF(0, s.Y / 2 + h * k * 0.215, 0) * turn * A(-math.atan2(h * k * 0.42, s.Z), 0, 0), "5E68DC", p, "Slate")
		part(V(1.6, h * k * 0.5, 2.2) * (0.7 + i * 0.1), cf * A(0, a + 0.8, 0) * CF(0, h * k * 0.16, -3.4 - i * 0.4) * A(-0.3, 0, 0.2), BLUES[(i + 1) % 4 + 1], p, "Slate").Shape = Enum.PartType.Wedge
	end
end
local function trunk(cf, h, d, rng, p) -- brown, broken off high up, roots gripping the rock
	local lean = cf * A(rng:NextNumber(-0.05, 0.05), rng:NextNumber(0, 6), 0.05)
	for i, q in { { 0, 0.36, 1.12 }, { 0.36, 0.34, 0.95 }, { 0.7, 0.3, 0.8 } } do
		cyl(h * q[2] + 0.6, d * q[3], lean * CF(0, h * (q[1] + q[2] / 2), 0), i == 2 and "7E5232" or "94643E", p, "Wood", SOLID)
	end
	for i = 0, 6 do -- bark in long ridges, and the splinters at the top
		local a = i / 7 * math.pi * 2
		part(V(d * 0.2, h * 0.94, d * 0.24), lean * A(0, a, 0) * CF(0, h * 0.47, -d * 0.47) * A(0.014, 0, 0), "5E3A24", p, "Wood")
		part(V(d * 0.3, d * (0.7 + i % 3 * 0.4), d * 0.16), lean * A(0, a, 0) * CF(0, h + d * 0.2, -d * 0.32), i % 2 == 0 and "94643E" or "8A5A34", p, "Wood").Shape = Enum.PartType.Wedge
	end
	for i = 0, 4 do -- roots
		local r = cf * A(0, i / 5 * math.pi * 2 + 0.3, 0)
		part(V(d * 0.32, d * 0.5, d * 1.2), r * CF(0, d * 0.22, -d * 0.86), "7A5032", p, "Wood").Shape = Enum.PartType.Wedge
	end
	for i = 0, 1 do -- a bough or two, bare
		local a = lean * A(0, i * 2.6 + 1, 0)
		local from, mid = a * V(0, h * (0.66 + i * 0.14), 0), a * V(0, h * (0.8 + i * 0.1), -d * 1.7)
		between(from, mid, d * 0.22, "7E5232", p, "Wood")
		between(mid, a * V(d * 0.6, h * (0.96 + i * 0.08), -d * 2.5), d * 0.12, "7E5232", p, "Wood")
		between(mid, a * V(-d * 0.8, h * (0.9 + i * 0.08), -d * 2.6), d * 0.1, "7E5232", p, "Wood")
	end
end
local function pipe(cf, h, d, p, bend) -- iron, flanged at every joint, turned over at the top like the pipes of an organ
	cyl(h, d, cf * CF(0, h / 2, 0), "54729E", p, "Metal", SOLID)
	for i = 0, 2 do
		cyl(d * 0.2, d * 1.26, cf * CF(0, d * 0.2 + h * i / 2.6, 0), "86A4CC", p, "Metal")
		for k = 0, 5 do local a = k / 6 * math.pi * 2 cyl(d * 0.3, d * 0.09, cf * CF(math.cos(a) * d * 0.55, d * 0.2 + h * i / 2.6, math.sin(a) * d * 0.55), "2C4066", p, "Metal") end
	end
	if bend then
		K.ball(d * 1.08, cf * CF(0, h, 0), hex("54729E"), "Metal", p)
		rod(d * 1.3, d, cf * CF(d * 0.65, h, 0), "54729E", p, "Metal")
		rod(d * 0.24, d * 1.3, cf * CF(d * 1.3, h, 0), "86A4CC", p, "Metal")
		lamp(rod(0.2, d * 0.84, cf * CF(d * 1.44, h, 0), "8CC4FF", p, "Neon", NEON), 18)
	else
		cyl(d * 0.24, d * 1.3, cf * CF(0, h, 0), "86A4CC", p, "Metal")
		lamp(cyl(0.2, d * 0.84, cf * CF(0, h + d * 0.14, 0), "8CC4FF", p, "Neon", NEON), 18)
	end
end
function G.props.wind(cf, rng, p)
	local pick = rng:NextNumber()
	cf *= A(0, rng:NextNumber(0, 6), 0)
	if pick < 0.42 then
		slabs(cf, rng:NextNumber(6, 11), rng, p)
		shroom(cf * CF(3.4, 0, -3.6), 1.7, p, true)
		shroom(cf * CF(5, 0, -2), 1, p)
		shroom(cf * CF(-4.2, 0, -2.6), 1.3, p)
	elseif pick < 0.72 then
		trunk(cf, rng:NextNumber(24, 36), rng:NextNumber(4.4, 6.4), rng, p)
		shroom(cf * CF(4.8, 0, -3), 1.4, p, true)
		shroom(cf * CF(-3, 0, -5), 0.9, p)
	else
		pipe(cf, rng:NextNumber(18, 26), 4, p, true)
		pipe(cf * CF(-3.6, 0, 1.6), rng:NextNumber(10, 15), 2.6, p)
		pipe(cf * CF(-1.6, 0, 3.6), rng:NextNumber(6, 9), 1.9, p)
	end
end
function G.marks.wind(o, p) -- an organ of them, against a tree that was there first
	local at = CF(o + V(0, 0, -97)) * A(0, math.pi, 0)
	local rng = Random.new(413)
	trunk(at * CF(-19, 0, 4), 74, 15, rng, p)
	for i, h in { 24, 34, 46, 58, 50, 38, 28 } do
		local d = 6.4 - math.abs(i - 4) * 0.35
		pipe(at * CF((i - 4) * 7 + 10, 0, math.abs(i - 4) * 0.8), h, d, p)
		part(V(d * 0.62, 0.9, 0.5), at * CF((i - 4) * 7 + 10, 6.6, math.abs(i - 4) * 0.8 - d / 2 - 0.1), "0C1024", p) -- its mouth, and the lip under it
		part(V(d * 0.8, 1.6, 0.6), at * CF((i - 4) * 7 + 10, 5, math.abs(i - 4) * 0.8 - d / 2) * A(-0.24, 0, 0), "86A4CC", p, "Metal")
	end
	part(V(54, 4, 9), at * CF(10, 2, 0), "222A7E", p, "Slate", SOLID)
	for i = 0, 6 do shroom(at * CF(-14 + i * 8, i % 2 == 0 and 4 or 0, i % 2 == 0 and -4 or -7), 1.5 + i % 3 * 0.5, p, i % 3 == 0) end
end

-- The salamanders' village (3384, 3385, 3388): houses that are hollow stumps, thatched with whatever grows on the hill. cf: the door is at -Z
function G.stump(cf, p, rng)
	local h, d = rng:NextNumber(9, 12), 9.6
	for i = 0, 3 do cyl(h / 4 + 0.3, d * (1.06 - i * 0.1), cf * CF(0, h * (i + 0.5) / 4, 0), i % 2 == 0 and "6E6E78" or "64646E", p, "Wood", SOLID) end
	for i = 0, 9 do -- ridges of bark, leaning in with the wall, and a root under every other one
		local a = cf * A(0, (i + 0.5) / 10 * math.pi * 2, 0)
		part(V(0.7, h * 1.02, 0.7), a * CF(0, h * 0.5, -d * 0.445) * A(0.12, 0, 0), i % 2 == 0 and "50505A" or "80808C", p, "Wood")
		if i % 2 == 0 then part(V(1.3, 2, 2.6), a * CF(0, 0.9, -d * 0.6), "5A5A64", p, "Wood").Shape = Enum.PartType.Wedge end
	end
	part(V(2.6, 3.4, 0.9), cf * CF(0, 1.7, -d * 0.53), "15151F", p)
	rod(0.9, 2.6, cf * CF(0, 3.4, -d * 0.53) * A(0, math.pi / 2, 0), "15151F", p)
	for _, x in { -1.6, 1.6 } do part(V(0.5, 4.2, 0.7), cf * CF(x, 2, -d * 0.56) * A(0, 0, x * 0.05), "8A6A48", p, "Wood") end
	for _, x in { -1, 1 } do -- a round window either side, and somebody in
		local w = cf * A(0, x * 0.72, 0) * CF(0, h * 0.62, -d * 0.47) * A(0.12, math.pi / 2, 0)
		rod(0.5, 2.1, w, "50505A", p, "Wood")
		rod(0.6, 1.5, w, "FFC65A", p, "Neon", NEON)
	end
	for ring = 0, 2 do -- leaves, three rows of them, hanging over the eaves
		local n, r = 12 - ring * 3, d * (0.5 - ring * 0.15)
		for i = 0, n - 1 do
			local a = cf * A(0, (i + ring * 0.5) / n * math.pi * 2, 0) * CF(0, h + 0.5 + ring * 1.25, -r)
			part(V(d * 0.34, 0.7, 4.4 - ring * 0.6), a * A(-0.62 + rng:NextNumber(-0.14, 0.14), rng:NextNumber(-0.2, 0.2), 0), i % 3 == 0 and "249474" or i % 3 == 1 and "167058" or "1C8468", p, "Grass")
		end
	end
	B.ellipsoid(V(d * 0.7, 4, d * 0.7), hex("167058"), cf * CF(0, h + 1.8, 0), p).Material = Enum.Material.Grass
end
function G.glowtree(cf, h, p, rng) -- the pale trees between the rocks: no leaves, only light
	local top = cf * V(rng:NextNumber(-1, 1), h * 0.5, rng:NextNumber(-1, 1))
	between(cf.Position - V(0, 0.4, 0), top, h * 0.09, "1FA890", p, "SmoothPlastic", SOLID)
	for i = 0, 3 do
		local a = i * 1.7 + rng:NextNumber(0, 0.6)
		local mid = top + V(math.cos(a) * h * 0.2, h * 0.2, math.sin(a) * h * 0.2)
		between(top, mid, h * 0.06, "1FA890", p)
		for k = -1, 1 do between(mid, mid + V(math.cos(a + k * 0.7) * h * 0.2, h * (0.2 + k * 0.05), math.sin(a + k * 0.7) * h * 0.2), h * 0.03, "3CF0D0", p, "Neon", NEON) end
	end
end
function G.pyxis(cf, p) -- a parcel pyxis (3382): post goes in at the top
	cyl(2.6, 4.6, cf * CF(0, 1.3, 0), "A8A8B0", p, "Slate", SOLID)
	cyl(0.6, 5.2, cf * CF(0, 2.5, 0), "BCBCC4", p, "Slate")
	for i = 0, 7 do part(V(1, 0.9, 0.7), cf * A(0, i / 8 * math.pi * 2, 0) * CF(0, 3.2, -2.1), "BCBCC4", p, "Slate") end
	cyl(7, 3.2, cf * CF(0, 6, 0), "4C4C54", p, "Metal", SOLID)
	cyl(0.3, 2.6, cf * CF(0, 9.55, 0), "6A6A72", p, "Metal")
	part(V(2, 0.8, 0.3), cf * CF(0.7, 7.4, -1.7), "FF7A1A", p)
	part(V(0.5, 1.4, 0.3), cf * CF(1.5, 7, -1.7), "FF7A1A", p)
end
G.shroom, G.slabs, G.trunk, G.pipe = shroom, slabs, trunk, pipe

------------------------------------------------------------------ Heat and Clockwork: girders, gears still red from it, basalt in columns with fire in the cracks
local IRON, RUST, HOT = "7C4A3C", "9A3A26", "FF5A1A"
local function girder(cf, l, w, p, solid, color, rivets) -- an I-beam along X
	color = color or IRON
	part(V(l, w * 0.18, w), cf * CF(0, w * 0.45, 0), color, p, "Metal", solid and SOLID)
	part(V(l, w * 0.18, w), cf * CF(0, -w * 0.45, 0), color, p, "Metal", solid and SOLID)
	part(V(l, w * 0.8, w * 0.2), cf, color, p, "Metal", solid and SOLID)
	if rivets then for i = 0, math.floor(l / w / 1.5) do for _, z in { -1, 1 } do part(V(0.26, 0.12, 0.26), cf * CF(-l / 2 + (i + 0.5) * w * 1.5, w * 0.55, z * w * 0.34), "A8583A", p, "Metal") end end end
end
local function basalt(cf, h, w, p, solid, color) -- a six-sided column: three blocks through each other
	for i = 0, 2 do part(V(w * 0.577, h, w), cf * CF(0, h / 2, 0) * A(0, i * math.pi / 3, 0), color, p, "Basalt", solid and SOLID) end
end
function G.props.clock(cf, rng, p)
	local pick = rng:NextNumber()
	cf *= A(0, rng:NextNumber(0, 6), 0)
	if pick < 0.4 then -- two wheels in mesh, held up by girders
		local d = rng:NextNumber(10, 15)
		K.gear(cf * CF(0, d * 0.56, 0), d, hex("C07A34"), hex(IRON), p, 1.8, true)
		K.gear(cf * CF(d * 0.7, d * 0.9, 0) * A(0, 0, 0.22), d * 0.48, hex("A03A22"), hex(IRON), p, 1.4)
		for _, z in { -1, 1 } do
			girder(cf * CF(0, d * 0.28, z * 2) * A(0, 0, math.pi / 2), d * 0.62, 1.2, p, true)
			girder(cf * CF(d * 0.7, d * 0.46, z * 2) * A(0, 0, math.pi / 2), d * 0.96, 1, p)
		end
		rod(5.4, 1, cf * CF(0, d * 0.56, 0) * A(0, math.pi / 2, 0), "D8A05A", p, "Metal")
		lamp(rod(5.6, 0.6, cf * CF(d * 0.7, d * 0.9, 0) * A(0, math.pi / 2, 0), HOT, p, "Neon", NEON), 16)
	elseif pick < 0.7 then -- girders that came down, one end still glowing
		local h = rng:NextNumber(14, 20)
		girder(cf * CF(0, h * 0.42, 0) * A(0, 0, 1.16), h, 1.9, p, true, IRON, true)
		girder(cf * CF(1.2, 1, 2.6) * A(0, 0.7, 0.06), h * 0.8, 1.7, p, true, RUST, true)
		girder(cf * CF(-1, h * 0.3, -1.4) * A(0.3, -0.9, -0.84), h * 0.8, 1.5, p, false, RUST)
		local tip = cf * CF(0, h * 0.42, 0) * A(0, 0, 1.16) * CF(h * 0.44, 0, 0)
		girder(tip, h * 0.14, 1.94, p, false, "C83A14")
		lamp(part(V(h * 0.05, 1.7, 0.6), tip * CF(h * 0.06, 0, 0), HOT, p, "Neon", NEON), 16)
		K.gear(cf * CF(-3.4, 0.5, 2.4) * A(math.pi / 2 - 0.12, 0, 0), 5, hex("A03A22"), hex(IRON), p, 0.7)
	else -- a stand of basalt, lava showing between the columns
		for i, q in { { 0, 0, 1 }, { 2.6, 0.6, 0.72 }, { -2.3, 1.5, 0.84 }, { 0.6, -2.6, 0.5 }, { -1.6, -2.2, 0.36 }, { 2.9, -1.9, 0.26 } } do
			local h = q[3] * 13 + rng:NextNumber(-1, 1)
			basalt(cf * CF(q[1], 0, q[2]), h, 2.8, p, i < 4, i % 2 == 0 and "4A363A" or "5A4042")
			if i % 2 == 1 then basalt(cf * CF(q[1], h - 0.1, q[2]), 0.2, 1.5, p, false, "5A3A34") end
		end
		for i = 0, 3 do part(V(0.4, rng:NextNumber(4, 9), 0.4), cf * A(0, i * 1.6, 0) * CF(0, 3, -1.5), HOT, p, "Neon", NEON) end
		lamp(cyl(0.2, 9, cf * CF(0, 0.12, 0), "FF7A2A", p, "Neon", NEON), 18)
	end
end
function G.marks.clock(o, p) -- a clock tower that is all works: four legs of girder, braces between, wheels inside and a face of white glass
	local at = CF(o + V(0, 0, -97)) * A(0, math.pi, 0) -- -Z is the side people see
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do girder(at * CF(x * 10, 32, z * 8) * A(0, 0, math.pi / 2), 64, 2.6, p, true) end end
	for i = 0, 4 do
		local y = 3 + i * 15
		for _, z in { -8, 8 } do girder(at * CF(0, y, z), 22, 2, p, i == 0, "8A5A30") end
		for _, x in { -10, 10 } do girder(at * CF(x, y, 0) * A(0, math.pi / 2, 0), 16, 2, p, i == 0, "8A5A30") end
		if i < 2 then for _, s in { -1, 1 } do for _, z in { -8, 8 } do part(V(0.8, 23, 0.6), at * CF(0, y + 7.5, z + s * 0.2) * A(0, 0, s * 0.93), RUST, p, "Metal") end end end
	end
	for i, g in { { -3, 14, -3, 15, "C07A34" }, { 5.6, 26, 0, 11, "A03A22" }, { -4, 33, 2, 12, "8A5A30" }, { 3, 9, 4, 9, "7A2A1C" } } do K.gear(at * CF(g[1], g[2], g[3]) * A(0, 0, i), g[4], hex(g[5]), hex(IRON), p, 1.6) end
	cyl(30, 1.6, at * CF(0, 24, 1), "D8A05A", p, "Metal")
	local c = at * CF(0, 50, -9.4) -- the face
	rod(1.4, 20, c * A(0, math.pi / 2, 0), "8A5A30", p, "Metal")
	rod(1.6, 17.6, c * A(0, math.pi / 2, 0), IRON, p, "Metal")
	lamp(rod(1.8, 16.4, c * A(0, math.pi / 2, 0), "9A7848", p, "Neon", NEON), 34, 1.4)
	for i = 1, 12 do part(V(i % 3 == 0 and 1 or 0.5, i % 3 == 0 and 2.4 or 1.5, 0.3), c * A(0, 0, i * math.pi / 6) * CF(0, 6.7, -1), "0A0404", p) end
	part(V(0.9, 5.6, 0.3), c * A(0, 0, -0.9) * CF(0, 2.2, -1.2), "0A0404", p)
	part(V(0.6, 7.6, 0.3), c * A(0, 0, 0.35) * CF(0, 3, -1.3), "0A0404", p)
	rod(0.6, 1.5, c * CF(0, 0, -1.2) * A(0, math.pi / 2, 0), "C83A14", p, "Metal")
	K.spike(at * CF(0, 64, 0), 27, 19, hex("3A1612"), "Slate", p)
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do K.spike(at * CF(x * 10, 64, z * 8), 4.4, 9, hex("8A5A30"), "Metal", p) end end
	cyl(9, 0.7, at * CF(0, 87, 0), "8A5A30", p, "Metal")
	lamp(part(V(5, 26, 0.5), at * CF(0, 13, 9.4), HOT, p, "Neon", NEON), 30) -- what runs out of the back of it
end

------------------------------------------------------------------ Frost and Frogs: trunks too tall to see the top of, snow on their roots, frogs that are still frozen
local GREENS = { "1C8468", "167058", "249474" }
local function drift(cf, d, p) for i, q in { { 0, 0, 1 }, { 0.42, 0.2, 0.66 }, { -0.36, -0.24, 0.6 } } do B.ellipsoid(V(d * q[3], d * 0.26 * q[3], d * 0.8 * q[3]), hex(i == 1 and "F4F8FF" or "DCE6F6"), cf * CF(q[1] * d, 0.1, q[2] * d), p) end end
local function branch(a, b, p, w) -- bare and white: a crooked line with twigs
	local mid = (a + b) / 2 + V(0, (b - a).Magnitude * 0.16, 0)
	between(a, mid, w, "EEF4FF", p) between(mid, b, w * 0.7, "EEF4FF", p)
	between(mid, mid + (b - a) * 0.3 + V(0, (b - a).Magnitude * 0.34, 0), w * 0.5, "EEF4FF", p)
	between(b, b + V(0, (b - a).Magnitude * 0.24, 0) + (b - a) * 0.06, w * 0.45, "EEF4FF", p)
end
local function shard(cf, h, w, color, p, solid, alpha) -- ice: a square prism to a point
	part(V(w, h * 0.72, w), cf * CF(0, h * 0.36, 0), color, p, "Glass", { CanCollide = solid == true, Transparency = alpha or 0.15 })
	K.spike(cf * CF(0, h * 0.72, 0), w, h * 0.3, hex(color), "Glass", p, { Transparency = alpha or 0.15 })
end
function G.props.frost(cf, rng, p)
	local pick = rng:NextNumber()
	cf *= A(0, rng:NextNumber(0, 6), 0)
	if pick < 0.36 then -- the old forest
		for i, q in { { 0, 0, 4.4, 1 }, { 3.8, 2.4, 2.8, 0.86 }, { -3.4, 2.8, 2.2, 0.72 } } do
			local h = q[4] * rng:NextNumber(34, 44)
			local t = cf * CF(q[1], 0, q[2]) * A(0, i, rng:NextNumber(-0.03, 0.03))
			cyl(h * 0.5, q[3], t * CF(0, h * 0.25, 0), GREENS[i], p, "Wood", SOLID)
			cyl(h * 0.5, q[3] * 0.72, t * CF(0, h * 0.74, 0), GREENS[i], p, "Wood")
			for k = 0, 4 do part(V(0.3, h * 0.94, 0.3), t * A(0, k * 1.26, 0) * CF(0, h * 0.48, -q[3] * 0.47) * A(0.012, 0, 0), k % 2 == 0 and "0C4A3C" or "34B08C", p) end
			for k = 0, 3 do part(V(q[3] * 0.34, q[3] * 0.5, q[3] * 0.9), t * A(0, k * 1.57 + 0.5, 0) * CF(0, q[3] * 0.24, -q[3] * 0.8), GREENS[i], p, "Wood").Shape = Enum.PartType.Wedge end
			drift(t * CF(0, 0, -q[3] * 0.9), q[3] * 1.7, p)
		end
		branch(cf * V(0, 11, -2), cf * V(6, 15, -6), p, 0.5)
		branch(cf * V(0, 17, -2), cf * V(-6, 20, -5), p, 0.42)
	elseif pick < 0.58 then
		K.pine(cf, rng:NextNumber(18, 27), hex("167052"), hex("F0F6FF"), p, true)
		drift(cf * CF(0, 0, -1.6), 7, p)
	elseif pick < 0.82 then -- ice, and what the ice has kept
		local h = rng:NextNumber(9, 14)
		for i, q in { { 0, 0, 1, 0 }, { 2.2, 0.8, 0.66, 0.24 }, { -1.9, 1.2, 0.74, -0.2 }, { 0.8, -2, 0.44, 0.1 } } do
			shard(cf * CF(q[1], -0.6, q[2]) * A(q[4] * 0.6, i * 0.7, -q[4]), h * q[3], 3 * q[3] + 0.5, i % 2 == 0 and "8AD0F4" or "B4E8FF", p, i < 4, i == 1 and 0.4 or 0.15)
		end
		K.frog(cf * CF(0, 2.6, 0), 0.2, hex("3FA83A"), p)
		lamp(part(V(0.4, h * 0.5, 0.4), cf * CF(0, h * 0.62, 0), "C8F6FF", p, "Neon", NEON), 14)
		drift(cf * CF(0, 0, -2.4), 6, p)
	else -- a stone frog on its plinth, the snow never brushed off
		for i, q in { { 0.8, 9 }, { 1, 7.6 }, { 0.5, 8.2 } } do part(V(q[2], q[1], q[2]), cf * CF(0, ({ 0.4, 1.3, 2.05 })[i], 0), i == 2 and "8CA2BA" or "A6BACE", p, "Slate", SOLID) end
		for k = 0, 3 do part(V(4.4, 0.5, 0.2), cf * A(0, k * math.pi / 2, 0) * CF(0, 1.3, -3.85), "3E8E6A", p, "Slate") end
		K.frog(cf * CF(0, 2.3, 0), 0.66, hex("6E9A86"), p, true)
		B.ellipsoid(V(3.6, 1, 3), hex("F4F8FF"), cf * CF(0, 7, -1.2), p)
		drift(cf * CF(2, 0, -4), 6, p)
	end
end
function G.marks.frost(o, p) -- the frogs' temple: steps and a hall of pillars. The one it is for sits behind it (client/Arena), looking over the roof
	local at = CF(o + V(0, 0, -98)) * A(0, math.pi, 0)
	for i = 0, 2 do
		part(V(46 - i * 6, 3, 32 - i * 5), at * CF(0, 1.5 + i * 3, 0), i % 2 == 0 and "9CB2C8" or "8AA0B8", p, "Slate", SOLID)
		part(V(46.4 - i * 6, 0.5, 32.4 - i * 5), at * CF(0, 3 + i * 3, 0), "F0F6FF", p)
	end
	for i = 0, 4 do part(V(13, 1.8 * (i + 1), 2), at * CF(0, 0.9 * (i + 1), -22 + i * 2), "A6BACE", p, "Slate", SOLID) end
	for _, x in { -14, -7, 7, 14 } do for _, z in { -8, 8 } do
		cyl(13, 2.6, at * CF(x, 15.5, z), "A6BACE", p, "Slate", SOLID)
		part(V(3.6, 1, 3.6), at * CF(x, 9.5, z), "8AA0B8", p, "Slate") part(V(3.6, 1, 3.6), at * CF(x, 21.5, z), "8AA0B8", p, "Slate")
	end end
	part(V(25, 13, 12), at * CF(0, 15.5, 1), "6A8098", p, "Slate", SOLID)
	part(V(6.4, 10, 0.5), at * CF(0, 14, -5.2), "10202C", p)
	lamp(part(V(3.4, 3.4, 0.4), at * CF(0, 19, -5.5) * A(0, 0, math.pi / 4), "7CFF5A", p, "Neon", NEON), 26)
	part(V(36, 3, 23), at * CF(0, 23.5, 0), "9CB2C8", p, "Slate")
	part(V(36.6, 0.8, 23.6), at * CF(0, 25.3, 0), "F0F6FF", p)
	for i = -4, 4 do part(V(1.8, 1.8, 0.3), at * CF(i * 3.8, 23.5, -11.6), i % 2 == 0 and "3E9A5A" or "6A8098", p, "Slate") end
	for i = -8, 8 do local h = 1.4 + (i * 7 % 4) * 0.7 K.spike(at * CF(i * 2.1, 22, -11.7) * A(math.pi, 0, 0), 0.6, h, hex("CFEFFF"), "Glass", p) end -- icicles
	for _, s in { -1, 1 } do
		part(V(3, 1, 3), at * CF(s * 21, 6.4, -13), "8AA0B8", p, "Slate")
		lamp(K.ball(2, at * CF(s * 21, 8, -13), hex("A6FF45"), "Neon", p, NEON), 22)
	end
end

------------------------------------------------------------------ Light and Rain: white stone that has fallen down, chalk, and every colour the rain comes in
local CHALK = { "F2ECF6", "E2D8EC", "D2C6E0" }
local RAIN = { "FF7AA8", "FFB45A", "FFE86A", "7AF0A8", "62D0FF", "B08AFF" }
local function pillar(cf, h, d, p, solid, broken) -- fluted, on a square foot; broken: no capital, a snapped top
	local props = solid and SOLID or nil
	part(V(d * 1.8, d * 0.3, d * 1.8), cf * CF(0, d * 0.15, 0), CHALK[2], p, "Marble", props)
	cyl(d * 0.3, d * 1.5, cf * CF(0, d * 0.45, 0), CHALK[1], p, "Marble", props)
	cyl(h * 0.55, d, cf * CF(0, d * 0.6 + h * 0.275, 0), CHALK[1], p, "Marble", props)
	cyl(h * 0.45, d * 0.92, cf * CF(0, d * 0.6 + h * 0.775, 0), CHALK[1], p, "Marble", props)
	for i = 0, 7 do part(V(d * 0.12, h * 0.96, d * 0.1), cf * A(0, i / 8 * math.pi * 2, 0) * CF(0, d * 0.6 + h * 0.49, -d * 0.48), CHALK[3], p, "Marble") end
	local top = cf * CF(0, d * 0.6 + h, 0)
	if broken then
		for i = 0, 2 do part(V(d * 0.5, d * (0.4 + i * 0.24), d * 0.5), top * A(0, i * 2.1, 0) * CF(0, d * 0.1, -d * 0.2) * A(0.2, 0, 0.2), CHALK[i + 1], p, "Marble").Shape = Enum.PartType.Wedge end
	else
		cyl(d * 0.24, d * 1.3, top * CF(0, d * 0.1, 0), CHALK[2], p, "Marble")
		for _, x in { -1, 1 } do rod(d * 1.2, d * 0.5, top * CF(x * d * 0.62, d * 0.24, 0) * A(0, math.pi / 2, 0), CHALK[1], p, "Marble") end -- its two scrolls
		part(V(d * 1.7, d * 0.24, d * 1.4), top * CF(0, d * 0.56, 0), CHALK[2], p, "Marble")
	end
	return top
end
local function sun(cf, r, p, range) -- a disc with its rays, the light people stand in out of the rain. cf: it faces -Z
	for i = 0, 11 do
		local ray = part(V(0.3, r * (i % 2 == 0 and 0.8 or 0.5), r * 0.26), cf * A(0, 0, i / 12 * math.pi * 2) * CF(0, r * (i % 2 == 0 and 1.5 or 1.36), 0) * A(0, math.pi / 2, 0), i % 2 == 0 and "FFC94D" or "FFE9A0", p, "Neon", NEON)
		ray.Shape = Enum.PartType.Block
	end
	rod(0.5, r * 2, cf * A(0, math.pi / 2, 0), "FFC94D", p, "Neon", NEON)
	local core = rod(0.7, r * 1.4, cf * A(0, math.pi / 2, 0), "FFF6D8", p, "Neon", NEON)
	K.light(core, hex("FFE6A0"), range * 0.7, 0.45) -- it is day there
	return core
end
function G.props.light(cf, rng, p, out)
	local h = rng:NextNumber(12, 19)
	cf *= A(0, rng:NextNumber(0, 6), 0)
	local top = pillar(cf, h, 2.6, p, true)
	sun(top * CF(0, 5, 0), 1.7, p, 24)
	cyl(1.6, 0.5, top * CF(0, 2, 0), "E8B83C", p, "Metal")
	if rng:NextNumber() < 0.6 then -- one that didn't last, in pieces beside it
		pillar(cf * CF(4.6, 0, 2) * A(0.04, 0.4, 0.07), h * 0.34, 2.4, p, true, true)
		for i = 0, 1 do rod(2.4, 2.3, cf * CF(-3.6 - i * 2.9, 1.1, 2.4 + i) * A(0, 0.4 + i * 0.5, 0), CHALK[i + 1], p, "Marble", SOLID) end
	else -- chalk, with the colours it has soaked up
		for i, q in { { 3.8, 1.6, 3.4 }, { 5.6, 3, 2.2 }, { -3.8, 2.4, 2.6 } } do part(V(q[3], q[3] * 0.9, q[3] * 0.8), cf * CF(q[1], q[3] * 0.3, q[2]) * A(0.3, i, 0.24), CHALK[i], p, "Sand", SOLID) end
		for i = 0, 3 do part(V(0.7, 1.2 + i % 2 * 0.6, 0.7), cf * CF(4.4 + math.cos(i * 1.6) * 1.8, 1.8, 2 + math.sin(i * 1.6) * 1.6) * A(math.sin(i) * 0.4, i, math.cos(i) * 0.4), RAIN[i + 2], p, "Neon", NEON) end
	end
	for i = 0, 3 do -- puddles
		local a = i * 1.7 + 0.6
		cyl(0.06, 1.4 + i % 3 * 0.8, cf * CF(math.cos(a) * 4.6, 0.05 + i * 0.012, math.sin(a) * 4.6), RAIN[(i * 2 + math.floor(h)) % 6 + 1], p, "Neon", { CastShadow = false, Transparency = 0.35 })
	end
	table.insert(out.lights, cf.Position + V(0, 1, 0))
end
function G.marks.light(o, p) -- the front of a temple with a corner gone, and the sun it was built for behind it
	local at = CF(o + V(0, 0, -97)) * A(0, math.pi, 0)
	for i = 0, 2 do part(V(66 - i * 4, 1.4, 20 - i * 3), at * CF(0, 0.7 + i * 1.4, 0), CHALK[i % 2 + 1], p, "Marble", SOLID) end
	for i = -3, 3 do pillar(at * CF(i * 8.6, 4.2, -2), i == -3 and 14 or 30, 4.4, p, true, i == -3) end
	part(V(46, 4, 7), at * CF(6, 40.4, -2), CHALK[1], p, "Marble")
	part(V(47.4, 1.2, 8.6), at * CF(6, 43, -2), CHALK[2], p, "Marble")
	for i = -5, 5 do for k = -1, 1 do part(V(0.7, 2.8, 0.3), at * CF(6 + i * 4 + k, 40.4, -5.6), CHALK[3], p, "Marble") end end
	for _, s in { -1, 1 } do -- the gable: two wedges, and the sun of Rose's Land in it
		local w = part(V(6.4, 11, 23), at * CF(6 + s * 11.5, 49.1, -2) * A(0, s * -math.pi / 2, 0), CHALK[1], p, "Marble")
		w.Shape = Enum.PartType.Wedge
		part(V(25.8, 1.2, 8.4), at * CF(6 + s * 11.7, 49.9, -2) * A(0, 0, s * -0.446), CHALK[2], p, "Marble")
	end
	sun(at * CF(6, 48, -5.6), 2.2, p, 30)
	part(V(9, 4, 6.4), at * CF(-24, 2.6, -13) * A(0.2, 0.5, 0.3), CHALK[2], p, "Marble", SOLID) -- the corner
	part(V(6, 3.4, 5), at * CF(-32, 1.8, -9) * A(-0.3, 1.1, 0.1), CHALK[1], p, "Marble", SOLID)
	for i, c in RAIN do -- what the rain has done to the steps
		part(V(2.4, 0.08, 7), at * CF(-16 + i * 7, 1.5 + (i % 3) * 1.4, -9 + (i % 3) * 1.4), c, p, "Neon", { CastShadow = false, Transparency = 0.3 })
	end
	sun(at * CF(0, 62, 14), 11, p, 60)
end

------------------------------------------------------------------ a Dream Bubble: other people's bubbles going by, with something in each
function G.props.bubble(cf, rng, p)
	local tint = hex(({ "FFC8E4", "C8E8FF", "DCFFD0", "FFF0C0" })[rng:NextInteger(1, 4)])
	local d, y = rng:NextNumber(7, 12), rng:NextNumber(9, 22)
	local at = cf * CF(0, y, 0) * A(0, rng:NextNumber(0, 6), rng:NextNumber(-0.12, 0.12))
	K.ball(d, at, tint, "SmoothPlastic", p, { Transparency = 0.74, CastShadow = false })
	K.ball(d * 0.16, at * CF(-d * 0.26, d * 0.3, -d * 0.2), K.PAPER, "Neon", p, { Transparency = 0.25, CastShadow = false }) -- the shine on it
	K.ball(d * 0.07, at * CF(-d * 0.34, d * 0.16, -d * 0.24), K.PAPER, "Neon", p, { Transparency = 0.25, CastShadow = false })
	local floor = at * CF(0, -d * 0.2, 0)
	cyl(d * 0.06, d * 0.72, floor, "8A78B0", p, "Slate")
	cyl(d * 0.12, d * 0.44, floor * CF(0, -d * 0.08, 0), "5A4A80", p, "Slate")
	local pale = tint:Lerp(Color3.new(1, 1, 1), 0.4)
	local what = rng:NextInteger(1, 5)
	if what <= 2 then K.piece(({ "pawn", "rook", "knight", "bishop", "queen", "king" })[rng:NextInteger(1, 6)], d * 0.085, what == 1 and pale or hex("6A6490"), floor * CF(0, d * 0.03, 0), p)
	elseif what == 3 then K.pine(floor, d * 0.52, hex("3E9A6A"), K.PAPER, p)
	elseif what == 4 then -- a bed somebody is asleep in, somewhere
		part(V(d * 0.3, d * 0.07, d * 0.46), floor * CF(0, d * 0.09, 0), "F4F4F8", p)
		part(V(d * 0.32, d * 0.09, d * 0.3), floor * CF(0, d * 0.1, -d * 0.07), ({ "3F7BFF", "B536DA", "E00707", "4AC925" })[rng:NextInteger(1, 4)], p)
		part(V(d * 0.32, d * 0.2, d * 0.03), floor * CF(0, d * 0.12, d * 0.24), "8A5A34", p, "Wood")
		part(V(d * 0.2, d * 0.05, d * 0.1), floor * CF(0, d * 0.15, d * 0.16), "FFFFFF", p)
	else -- a door, open on nothing
		part(V(d * 0.24, d * 0.44, d * 0.03), floor * CF(0, d * 0.25, 0), "2A2440", p, "Neon", { CastShadow = false })
		for _, x in { -1, 1 } do part(V(d * 0.03, d * 0.48, d * 0.05), floor * CF(x * d * 0.135, d * 0.26, 0), "EDEBF0", p) end
		part(V(d * 0.3, d * 0.035, d * 0.05), floor * CF(0, d * 0.49, 0), "EDEBF0", p)
		part(V(d * 0.24, d * 0.44, d * 0.025), floor * CF(d * 0.12, d * 0.25, 0) * A(0, 1.2, 0) * CF(d * 0.12, 0, 0), "BD2438", p, "Wood")
	end
end
function G.marks.bubble(o, p) -- a queen as tall as a house, and the board she was taken from
	local at = CF(o + V(0, 0, -97))
	for i = 0, 5 do for k = 0, 3 do part(V(7, 1.4, 7), at * CF((i - 2.5) * 7, 0.7, (k - 1.5) * 7), (i + k) % 2 == 0 and "EDEBF0" or "6A6490", p, "Marble", SOLID) end end
	K.piece("queen", 7.4, K.PAPER, at * CF(0, 1.4, 0), p, true)
	K.piece("pawn", 3, hex("6A6490"), at * CF(-17, 1.4, 4), p, true)
	K.piece("knight", 3, hex("6A6490"), at * CF(17, 1.4, 4) * A(0, math.pi, 0), p, true)
end

------------------------------------------------------------------ the Battlefield: pieces where they fell, torn squares, the flowers that came up after John
local function flowers(cf, rng, p)
	for i = 0, 4 do
		local at = cf * CF(rng:NextNumber(-2, 2), 0, rng:NextNumber(-2, 2))
		local h = rng:NextNumber(0.9, 1.7)
		part(V(0.12, h, 0.12), at * CF(0, h / 2, 0), "3FA83A", p)
		part(V(0.8, 0.1, 0.34), at * CF(0.3, h * 0.4, 0) * A(0, 0, 0.5), "4AC925", p)
		for k = 0, 1 do part(V(0.7, 0.16, 0.24), at * CF(0, h, 0) * A(0, k * 1.57, 0), "FF9A2A", p) end
		K.ball(0.26, at * CF(0, h + 0.08, 0), hex("FFE45A"), nil, p)
	end
end
function G.props.battlefield(cf, rng, p)
	local white = rng:NextNumber() < 0.5
	local color = white and K.PAPER or hex("6A6490")
	local s = rng:NextNumber(2.6, 4)
	cf *= A(0, rng:NextNumber(0, 6), 0)
	if rng:NextNumber() < 0.72 then
		K.piece(({ "pawn", "pawn", "rook", "bishop", "knight" })[rng:NextInteger(1, 5)], s, color, cf, p, true)
	else -- a square of the board stood on end, and a pawn that has gone over
		part(V(9, 9, 1.6), cf * CF(0, 3, 1) * A(-0.22, 0, 0.3), white and "EDEBF0" or "6A6490", p, "Marble", SOLID)
		part(V(9.1, 2.6, 1.7), cf * CF(0, 3, 1) * A(-0.22, 0, 0.3) * CF(0, -3.4, 0), "8A6A48", p, "Slate")
		K.piece("pawn", s * 0.8, color, cf * CF(-3, s * 1.1, -3.4) * A(0, 0.6, 0) * A(math.pi / 2 - 0.1, 0, 0), p, true)
	end
	flowers(cf * CF(3.4, 0, -2.6), rng, p)
end
function G.marks.battlefield(o, p) -- the two sides' castles, and the king and queen in front of them
	for _, s in { -1, 1 } do
		local at = CF(o + V(s * 30, 0, -101)) * A(0, math.pi + s * 0.25, 0)
		local stone, dark = s == 1 and "E4E4EC" or "5A5480", s == 1 and "BFC0CE" or "3E3860"
		for i, q in { { -12, 26, 7 }, { 12, 30, 7 }, { 0, 44, 9 }, { -6, 34, 5 }, { 6.5, 36, 5 } } do
			local z = i > 2 and 5 or 0
			part(V(q[3], q[2], q[3]), at * CF(q[1], q[2] / 2, z), stone, p, "Marble", i < 4 and SOLID or nil)
			part(V(q[3] + 1.2, 1.2, q[3] + 1.2), at * CF(q[1], q[2], z), dark, p, "Marble")
			K.spike(at * CF(q[1], q[2] + 0.6, z), q[3] * 0.94, q[3] * 2.4, hex(dark), "Slate", p)
			for k = 0, 2 do part(V(0.9, 2.6, 0.2), at * CF(q[1] + (k % 2 - 0.5) * q[3] * 0.4, q[2] * (0.5 + k * 0.16), z - q[3] / 2 - 0.06), s == 1 and "7CC8FF" or "FFD24A", p, "Neon", NEON) end
			for _, x in { -1, 1 } do for _, y in { -1, 1 } do K.spike(at * CF(q[1] + x * q[3] * 0.5, q[2] + 0.6, z + y * q[3] * 0.5), 1.1, 3.4, hex(stone), "Marble", p) end end
		end
		part(V(24, 15, 5), at * CF(0, 7.5, 0), stone, p, "Marble", SOLID)
		for i = -5, 5 do part(V(1.5, 1.8, 1.4), at * CF(i * 2.2, 15.8, -1.8), stone, p, "Marble") end
		part(V(5.6, 8.6, 0.4), at * CF(0, 4.3, -2.6), "14121E", p)
		cyl(0.4, 5.6, at * CF(0, 8.6, -2.6) * A(math.pi / 2, 0, 0), "14121E", p)
		K.piece(s == 1 and "king" or "queen", 4.6, s == 1 and K.PAPER or hex("6A6490"), at * CF(s * -17, 0, -8), p, true)
	end
end

return G
