--[[ What stands on the floors of the trolls' ten Lands: plain solid stones here, dressed on each player's screen as the things client/TrollLands
sculpts (its header has the panels). World.buildFloor calls props[land] for each spot and marks[land] once, for what stands at the far end.
Only what a stand-in blocks is solid; nothing here is bigger or smaller cover than what stood there before. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)

local G = { props = {}, marks = {} }
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local SOLID = { CanCollide = true }
local hex = B.hex
local function put(piece, cf, h, p, fn) return K.dressed("alternia", piece, cf, h, p, fn or function() end) end
local function slab(size, cf, color, m) return K.part(size, cf, hex(color), nil, m, SOLID) end
local function drum(h, d, cf, color, m) return K.cyl(h, d, cf * CF(0, h / 2, 0), hex(color), nil, m, SOLID) end
local function lamp(cf, color, range, p) K.light(K.part(V(0.2, 0.2, 0.2), cf, hex(color), nil, p, { Transparency = 1 }), hex(color), range, 1) end
local function face(at, o) return CFrame.lookAt(at, V(o.X, at.Y, o.Z)) end
local function ahead(cf, out) -- a spot right in front of what stands at the far end
	local rel = cf.Position - out.center
	return rel.Z < -70 and math.abs(rel.X) < 45
end
local function far(cf, out) return (cf.Position - out.center).Magnitude > 80 end
local function any(rng) return A(0, rng:NextNumber(0, 6.3), 0) end
local function pillar(piece, cf, h, w, color, p) put(piece, cf, h, p, function(m) slab(V(w * h, h * 0.86, w * h), cf * CF(0, h * 0.43, 0), color, m) end) end

function G.props.pulse(cf, rng, p, out)
	if ahead(cf, out) then return end
	pillar("fang" .. rng:NextInteger(1, 2), cf * any(rng), far(cf, out) and rng:NextNumber(12, 22) or rng:NextNumber(8, 13), 0.34, "2C282C", p)
end
function G.props.quartz(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g = cf * any(rng)
	if not far(cf, out) and rng:NextNumber() < 0.35 then put("vine", g, rng:NextNumber(9, 13), p, function(m) K.cyl(8, 0.9, g * CF(0, 4, 0), hex("0A5A2A"), nil, m) end) return end
	pillar("shard" .. rng:NextInteger(1, 3), g, far(cf, out) and rng:NextNumber(12, 22) or rng:NextNumber(8, 14), 0.36, "86CFFF", p)
end
function G.props.sand(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g, h = face(cf.Position, out.center) * A(0, rng:NextNumber(-0.5, 0.5), 0), rng:NextNumber(4.5, 7)
	put("dune" .. rng:NextInteger(1, 2), g, h, p, function(m) B.ellipsoid(V(h * 3, h * 1.9, h * 1.7), hex("AE4E00"), g * CF(0, 0, h * 0.2), m) end)
	if rng:NextNumber() < 0.5 then put("tuft_dark", g * CF(h * 1.4, 0, -h * 0.8), 5, p) end
end
function G.props.brains(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g = cf * any(rng)
	if rng:NextNumber() < 0.6 then
		local h = far(cf, out) and rng:NextNumber(14, 24) or rng:NextNumber(8, 13)
		put("tongue" .. rng:NextInteger(1, 2), g, h, p, function(m) K.part(V(h * 0.24, h * 0.7, 1), g * CF(0, h * 0.35, 0), hex("E01A1A"), "Neon", m, K.NEON) end)
		lamp(g * CF(0, h * 0.3, 0), "FF3A1A", 18, p)
	else
		local h = rng:NextNumber(4, 6)
		local b = g * CF(0, rng:NextNumber(8, 14), 0) * A(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.3, 0.3))
		put("brain", b, h, p, function(m) B.ellipsoid(V(h * 0.9, h * 0.8, h * 1.2), hex("F0A0B8"), b, m).CanCollide = false end)
	end
end
function G.props.cubes(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g, pick = cf * any(rng), rng:NextNumber()
	if pick < 0.42 then -- a stair, and it can be climbed
		local h = rng:NextNumber(8, 12)
		local s = h / 15
		put("sugarstair", g, h, p, function(m) for i = 0, 4 do slab(V(9 * s, (i + 1) * 3 * s, 3 * s), g * CF(0, (i + 1) * 1.5 * s, (i * 3.05 - 6) * s), "ECEBEC", m) end end)
	elseif pick < 0.76 then
		local h = rng:NextNumber(6, 9)
		put("sugarheap", g, h, p, function(m) slab(V(h, h * 0.5, h * 0.7), g * CF(0, h * 0.25, 0), "ECEBEC", m) slab(V(h * 0.5, h * 0.4, h * 0.4), g * CF(0, h * 0.7, h * 0.1), "ECEBEC", m) end)
	else
		local h = rng:NextNumber(5, 8)
		local at = face(cf.Position, out.center) * A(0, rng:NextNumber(-0.6, 0.6), 0)
		put("teapot", at, h, p, function(m) drum(h * 0.86, h * 0.9, at, "F4F0F8", m) end)
	end
end
function G.props.thought(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g = face(cf.Position, out.center) * A(0, rng:NextNumber(-0.7, 0.7), 0)
	if rng:NextNumber() < 0.5 then
		local h = rng:NextNumber(6, 8)
		put("rampart", g, h, p, function(m) slab(V(h * 2, h * 0.8, h * 0.26), g * CF(0, h * 0.4, 0), "6D6D6D", m) end)
	else
		local h = rng:NextNumber(4, 7)
		put("greyrock", g, h, p, function(m) slab(V(h * 1.4, h * 0.9, h * 1.1), g * CF(0, h * 0.45, 0), "525252", m) end)
	end
end
function G.props.maps(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g, pick = cf * any(rng), rng:NextNumber()
	if pick < 0.3 then
		put("chest", g, 5.4, p, function(m) slab(V(5.4, 3, 3.6), g * CF(0, 1.5, 0), "7A2E08", m) end)
		lamp(g * CF(0, 4, 0), "FFD040", 12, p)
	elseif pick < 0.68 then
		local h = rng:NextNumber(5, 9)
		put("bush" .. rng:NextInteger(1, 2), g, h, p, function(m) drum(h * 0.8, h * 1.2, g, "5A7004", m) end)
	else
		local h = rng:NextNumber(16, 24)
		put("palm", g, h, p, function(m) K.cyl(h, h * 0.09, g * CF(h * 0.09, h * 0.5, 0) * A(0, 0, -0.18), hex("832E00"), nil, m, SOLID) end)
	end
end
function G.props.caves(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g, pick = face(cf.Position, out.center), rng:NextNumber()
	if far(cf, out) and pick < 0.5 then
		local h = rng:NextNumber(12, 17)
		put("cavemouth", g, h, p, function(m) drum(h * 0.8, h * 1.3, g, "004869", m) end)
	elseif pick < 0.72 then
		pillar("stalagmite", g * any(rng), rng:NextNumber(9, 18), 0.38, "004869", p)
	else
		local h = rng:NextNumber(24, 34)
		put("fall", g, h, p, function(m) K.part(V(1.2, h, 0.6), g * CF(0, h / 2, 0), hex("40E0F0"), "Neon", m, K.NEON) end)
		lamp(g * CF(0, 3, 0), "40E0F0", 18, p)
	end
end
function G.props.tents(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g, pick = face(cf.Position, out.center) * A(0, rng:NextNumber(-0.6, 0.6), 0), rng:NextNumber()
	if pick < 0.42 then
		local h = rng:NextNumber(11, 17)
		put("tent" .. rng:NextInteger(1, 3), g, h, p, function(m) drum(h * 0.6, h * 0.76, g, "4A2A9A", m) end)
	elseif pick < 0.7 then
		local h = rng:NextNumber(4.5, 8)
		put("starball", g, h, p, function(m) K.ball(h, g * CF(0, h / 2, 0), hex("F55010"), nil, m, SOLID) end)
	else
		put("lamp", g, 13, p, function(m) K.cyl(10, 0.6, g * CF(0, 5, 0), hex("2A2A3A"), nil, m, SOLID) end)
		lamp(g * CF(0, 11, 0), "50C8FF", 22, p)
	end
end
function G.props.dew(cf, rng, p, out)
	if ahead(cf, out) then return end
	local g = face(cf.Position, out.center) * A(0, rng:NextNumber(-0.7, 0.7), 0)
	if rng:NextNumber() < 0.65 then
		local h = far(cf, out) and rng:NextNumber(13, 20) or rng:NextNumber(9, 13)
		put("curl" .. rng:NextInteger(1, 4), g, h, p, function(m) K.cyl(h * 0.8, h * 0.13, g * CF(0, h * 0.4, 0), hex("6ADA3A"), nil, m, SOLID) end)
	else -- a dewdrop the size of a boulder
		local d = rng:NextNumber(4, 8)
		local drop = K.ball(d, g * CF(0, d * 0.46, 0), hex("C8F0FF"), "Glass", p, { Transparency = 0.45, CanCollide = true })
		K.ball(d * 0.2, drop.CFrame * CF(-d * 0.2, d * 0.26, -d * 0.32), hex("FFFFFF"), "Neon", p, K.NEON)
	end
	for i = 1, 3 do local a = rng:NextNumber(0, 6.3) put("tuft_green", g * CF(math.cos(a) * 4, 0, math.sin(a) * 4), rng:NextNumber(3, 5), p) end
end

-- The hive each of them brought along. hives: World's own, by the troll's name.
function G.setMarks(hives)
	local M = G.marks
	function M.pulse(o, p)
		local cf = face(o + V(0, 0, -95), o)
		put("hive_lopah", cf, 61, p, function(m)
			slab(V(46, 18, 22), cf * CF(0, 9, 0), "39393C", m) slab(V(30, 44, 16), cf * CF(0, 22, 2), "29292B", m)
		end)
		for s = -1, 1, 2 do pillar("fang1", cf * CF(s * 40, 0, -4) * A(0, s, 0), 26, 0.34, "2C282C", p) end
	end
	function M.quartz(o, p)
		hives.aradia(o, p)
		local cf = face(o + V(0, 0, -100), o)
		for s = -1, 1, 2 do
			pillar("shard2", cf * CF(s * 50, -2, 0) * A(0, s, 0), 52, 0.32, "86CFFF", p)
			pillar("shard3", cf * CF(s * 72, -2, -8) * A(0, s * 2, 0), 34, 0.32, "86CFFF", p)
			for i = 0, 2 do put("vine", cf * CF(s * (26 + i * 5), 0, -14 - i * 5) * A(0, i, 0), 12 - i * 2, p) end
		end
	end
	function M.caves(o, p) -- it came down at a slant, on the chunk of cliff it was built on
		local cf = face(o + V(0, 0, -97), o)
		drum(3, 74, cf * CF(0, -1, 4), "14415A", p) drum(3, 58, cf * CF(0, 1, 4), "175069", p)
		slab(V(38, 9, 24), cf * CF(0, 6, 4) * A(0, 0.1, 0.12), "8A5E1E", p)
		local lean = cf * CF(0, 9, 4) * A(0, 0, 0.12)
		put("hive_equius", lean, 66, p, function(m) slab(V(34, 40, 22), lean * CF(0, 20, 0), "29292B", m) end)
		for s = -1, 1, 2 do
			put("fall", cf * CF(s * 48, 0, 8), 84, p, function(m) K.part(V(2, 80, 1), cf * CF(s * 48, 40, 8), hex("40E0F0"), "Neon", m, K.NEON) end)
			lamp(cf * CF(s * 48, 6, 0), "40E0F0", 40, p)
		end
	end
	function M.sand(o, p) hives.tavros(o, p) end
	function M.maps(o, p)
		local cf = face(o + V(0, 0, -98), o)
		put("plinth", cf * CF(0, 0, 4), 14, p, function(m) drum(11, 62, cf * CF(0, 0, 4), "8C1852", m) end)
		hives.vriska(o + V(0, 10.6, 0), p)
	end
	function M.dew(o, p)
		hives.feferi(o, p)
		local cf = face(o + V(0, 0, -98), o)
		K.ball(96, cf * CF(0, 36, 0), hex("E0F8FF"), nil, p, { Transparency = 0.84, CastShadow = false }) -- plastic, not Glass: Glass renders this dark
		K.cyl(46, 92, cf * CF(0, 20, 0), hex("5AB8F0"), nil, p, { Transparency = 0.62, CastShadow = false }) -- the water in it
		put("bowlrim", cf, 80, p)
	end
	function M.tents(o, p)
		local cf = face(o + V(0, 0, -95), o)
		put("hive_gamzee", cf, 78, p, function(m) slab(V(30, 34, 18), cf * CF(0, 17, 0), "29292B", m) slab(V(18, 24, 14), cf * CF(0, 46, 0), "39393C", m) end)
		for s = -1, 1, 2 do
			local t = cf * CF(s * 38, 0, -4)
			put("tent" .. (s + 3) / 2, t, 24, p, function(m) drum(14, 18, t, "4A2A9A", m) end)
			put("lamp", cf * CF(s * 24, 0, -14), 16, p) lamp(cf * CF(s * 24, 13, -14), "50C8FF", 26, p)
		end
	end
	function M.brains(o, p)
		local cf = face(o + V(0, 0, -98), o)
		put("stub", cf, 66, p, function(m) drum(60, 50, cf, "226F04", m) end)
		for s = -1, 1, 2 do local t = cf * CF(s * 44, 0, -2) put("tongue" .. (s + 3) / 2, t, 46, p) lamp(t * CF(0, 8, 0), "FF3A1A", 40, p) end
	end
	function M.thought(o, p)
		hives.terezi(o, p)
		local cf = face(o + V(0, 0, -82), o)
		for s = -1, 1, 2 do local t = cf * CF(s * 33, 0, 0) * A(0, s * -0.16, 0) put("rampart", t, 12.7, p, function(m) slab(V(26, 10, 3), t * CF(0, 5, 0), "6D6D6D", m) end) end
	end
	function M.cubes(o, p)
		local cf = face(o + V(0, 0, -104), o)
		put("mound", cf, 40, p, function(m) drum(10, 40, cf, "ECEBEC", m) drum(38, 18, cf, "ECEBEC", m) end)
		put("teapot", cf * CF(0, 39.4, 0), 30, p)
		for s = -1, 1, 2 do local t = cf * CF(s * 40, 0, -10) * A(0, math.pi + s * 0.3, 0) put("sugarstair", t, 24, p, function(m) for i = 0, 4 do slab(V(14.4, (i + 1) * 4.8, 4.8), t * CF(0, (i + 1) * 2.4, (i * 3.05 - 6) * 1.6), "ECEBEC", m) end end) end
	end
end

return G
