--[[ What stands on Dave's roof, Dirk's roof and Jake's Land: plain solid stones here, dressed on each player's screen as the things
client/Homes sculpts (its header has the panels). The same arrangement as server/TrollGrounds. ]]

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
local function any(rng) return A(0, rng:NextNumber(0, 6.3), 0) end

------------------------------------------------------------------ the roofs
local function bird(kind, cf, rng, p) put(kind .. rng:NextInteger(1, 2), cf * any(rng), rng:NextNumber(1.8, 2.6), p) end
local function roof(kind) -- the plant along its edge, what came down in the middle, birds on everything
	return function(cf, rng, p, out)
		local rel = cf.Position - out.center
		if rel.Z < -66 and rel.X > -44 and rel.X < 64 then return end -- the hut, the machine and the big plant
		if rel.Magnitude > 80 then
			if rng:NextNumber() < 0.6 then
				local g = cf * any(rng)
				put("acbox", g, 7, p, function(m) slab(V(10, 6, 8), g * CF(0, 3, 0), "8B847B", m) end)
				for i = 1, rng:NextInteger(1, 3) do bird(kind, g * CF(rng:NextNumber(1.6, 4.4), i == 1 and 7 or 5.7, rng:NextNumber(-3.4, 3.4)), rng, p) end
			else
				local h, g = rng:NextNumber(7, 11), cf * any(rng)
				put("vent" .. rng:NextInteger(1, 2), g, h, p, function(m) drum(h * 0.9, 2.4, g, "8B847B", m) end)
				bird(kind, g * CF(3, 0, 2), rng, p)
			end
		else
			put("heap" .. rng:NextInteger(1, 3), cf * any(rng), 6, p)
			for i = 1, 2 do bird(kind, cf * CF(rng:NextNumber(4, 7) * (i * 2 - 3), 0, rng:NextNumber(-4, 4)), rng, p) end
		end
	end
end
G.props.dave, G.props.dirk = roof("crow"), roof("gull")

local function edge(o, p, kind) -- the rim you fight inside of, and who sits on it. Returns the far end
	local rng = Random.new(612)
	for i = 0, 3 do
		local f = CF(o) * A(0, i * math.pi / 2, 0) * CF(0, 0, -114)
		local col = B.hex("BC9F7C") -- the panel's A9957F, mixed for this light (shared/Paint)
		K.part(V(230, 2.6, 2), f * CF(0, 1.3, 0), col, nil, p, SOLID)
		K.part(V(230.6, 0.5, 2.8), f * CF(0, 2.8, 0), col:Lerp(Color3.new(1, 1, 1), 0.14), nil, p, SOLID)
		for _ = 1, i == 2 and 2 or 5 do bird(kind, f * CF(rng:NextNumber(-108, 108), 3.05, 0), rng, p) end
	end
	return CF(o + V(0, 0, -92)), rng
end
local function plant(cf, p) put("roofunit", cf, 17, p, function(m) slab(V(30, 16, 22), cf * CF(0, 8, 0), "8B847B", m) end) end
local function hut(cf, p) put("hut", cf, 13, p, function(m) slab(V(16, 12, 12), cf * CF(0, 6, 0), "A17E5E", m) end) lamp(cf * CF(5.6, 8, -8), "FFD890", 18, p) end
local function mast(cf, p) put("mast", cf, 116, p, function(m) slab(V(8, 60, 8), cf * CF(0, 30, 0), "2E2A2E", m) end) lamp(cf * CF(0, 114, 0), "FF2A10", 40, p) end
local face = A(0, math.pi, 0) -- everything at the far end looks back at the fight
function G.marks.dave(o, p)
	local base, rng = edge(o, p, "crow")
	hut(base * CF(-24, 0, -8) * face, p)
	local a = base * CF(4, 0, -2) * face
	put("alchemiter", a, 21, p, function(m) slab(V(18, 2.6, 14), a * CF(0, 1.3, 0), "ECEBEC", m) drum(2, 11.6, a * CF(-0.6, 2.8, 1), "ECEBEC", m) end)
	lamp(a * CF(0, 6, -8), "A6FF45", 14, p)
	plant(base * CF(43, 0, -10) * face, p)
	mast(base * CF(20, 0, -16), p)
	put("toilet", base * CF(26, 0, 13) * A(0, 2.6, 0), 5.4, p)
	for i = 1, 5 do bird("crow", base * CF(28 + i * 5, 16.2, -16 + i % 3 * 5), rng, p) end
end
function G.marks.dirk(o, p)
	local base, rng = edge(o, p, "gull")
	hut(base * CF(-26, 0, -8) * face, p)
	plant(base * CF(8, 0, -11) * face, p)
	mast(base * CF(31, 0, -15), p)
	for i = 1, 6 do bird("gull", base * CF(-8 + i * 5, 16.2, -17 + i % 3 * 5), rng, p) end
end

------------------------------------------------------------------ Mounds and Xenon: standing by a lit stone sharpens you (out.lights)
local function mound(piece, cf, h, p)
	local w = h / 26 * 76
	put(piece, cf, h, p, function(m) for i = 0, 1 do slab(V(w * (0.72 - i * 0.12), 1.6, w * (0.72 - i * 0.12)), cf * CF(0, 0.8 + i * 1.6, 0), "0C5A11", m) end end)
end
local function trilithon(cf, s, p)
	put("trilithon", cf, 11.6 * s, p, function(m) for x = -1, 1, 2 do slab(V(2.8, 9.6, 2.4) * s, cf * CF(x * 3 * s, 4.8 * s, 0), "860804", m) end end)
end
function G.props.mounds(cf, rng, p, out)
	local rel, g = cf.Position - out.center, cf * any(rng)
	if rel.Z < -70 and math.abs(rel.X) < 40 then return end
	if rel.Magnitude > 80 then
		if rng:NextNumber() < 0.5 then mound("terrace" .. rng:NextInteger(1, 3), g, rng:NextNumber(6, 8.5), p)
		else trilithon(CFrame.lookAt(cf.Position, V(out.center.X, cf.Y, out.center.Z)) * A(0, rng:NextNumber(-0.7, 0.7), 0), rng:NextNumber(1, 1.4), p) end
	else
		put("xenon" .. rng:NextInteger(1, 2), g, 9, p, function(m) slab(V(3, 5, 2.4), g * CF(0, 2.5, 0), "860804", m) end)
		lamp(g * CF(0, 6, 0), "C8E0FF", 20, p)
		table.insert(out.lights, cf.Position + V(0, 1, 0))
	end
end
function G.marks.mounds(o, p) -- the ring at the far end, and the hill it is cut into
	local c = CF(o + V(0, 0, -92))
	mound("terrace3", c * CF(0, 0, -30), 20, p)
	for i = 0, 8 do
		local a = i / 9 * math.pi * 2 + 0.35
		local at = c * CF(math.cos(a) * 25, 0, math.sin(a) * 13)
		trilithon(CFrame.lookAt(at.Position, c.Position), 1.35, p)
	end
	put("xenon2", c, 15, p, function(m) slab(V(4, 8, 3), c * CF(0, 4, 0), "860804", m) end)
	lamp(c * CF(0, 10, -4), "C8E0FF", 44, p)
end

return G
