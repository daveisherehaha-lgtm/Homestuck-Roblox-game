--[[ What stands at the kids' homes (John, Jane, Jade, Roxy, Dave's roof, Dirk's) and on Jake's Land: plain solid stones here, dressed on each player's screen as the things
client/Homes and client/Houses sculpt (their headers have the panels). The same arrangement as server/TrollGrounds. ]]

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

------------------------------------------------------------------ John, Jane, Jade and Roxy (client/Houses). x runs to the right as you look at a front
local function walls(cf, m, color) -- a house's solid blocks: { left, right, front, back, foot, height }
	return function(list) for _, q in list do slab(V(q[2] - q[1], q[6], q[4] - q[3]), cf * CF(-(q[1] + q[2]) / 2, q[5] + q[6] / 2, (q[3] + q[4]) / 2), color, m) end end
end
local function clear(rel, w, z) return rel.Z < z and math.abs(rel.X) < w end
local function yard(o, p, who) -- the house, the car, the tree with the tyre, the mailbox
	local john = who == "john"
	local h = CF(o + V(-8, 0, -80)) * A(0, math.pi - 0.35, 0)
	put("house_" .. who, h, 41.6, p, function(m)
		walls(h, m, "E8E8EA") { { -24, 2, 0, 26, 0, 23 }, { 2, 26, 16, 38, 0, 23 }, { 2, 26, 0, 16, 0, 11.6 }, { 9.9, 16.1, -3.2, 0, 0, 9 }, { 2.3, 5.9, 10.8, 14.4, 11.6, 30 } }
		if john then walls(h, m, "E8E8EA") { { -35, -24, 6, 22, 0, 19 } } end
	end)
	if john then
		lamp(h * CF(-13, 8.6, -5), "FFF0B8", 14, p)
		put("alchemiter", h * CF(-12.5, 11.7, 7.6) * A(0, 0.3, 0), 14, p)
		local plank = h * CF(-25, 11.4, 10.5) * A(0, -math.pi / 2, 0)
		put("plank", plank, 0.6, p, function(m) slab(V(4.4, 0.6, 30), plank * CF(0, 0.3, 15), "C4C4C8", m) end)
	end
	local car = CF(o + V(45, 0, -56)) * A(0, math.pi + 0.06, 0)
	put("car", car, 8.3, p, function(m) slab(V(8, 3.6, 18.4), car * CF(0, 3.2, 0), "F4F4F6", m) slab(V(6.6, 3.2, 8), car * CF(0, 6.6, 1.2), "F4F4F6", m) end)
	local tree = CF(o + V(-54, 0, -62)) * A(0, math.pi, 0)
	put("tree_" .. who, tree, 34, p, function(m) drum(14, 3.4, tree, "B8783E", m) end)
	put("mailbox", CF(o + V(36, 0, 104)) * A(0, math.pi, 0), 6.3, p)
end
function G.marks.john(o, p)
	yard(o, p, "john")
	put("swings", CF(o + V(-88, 0, 18)) * A(0, 1.3, 0), 13.3, p)
	put("ride", CF(o + V(-84, 0, 40)) * A(0, 2.3, 0), 6.3, p)
end
function G.props.john(cf, rng, p, out)
	local rel = cf.Position - out.center
	if clear(rel, 56, -58) or rel.Magnitude > 80 and rel.X < -70 and math.abs(rel.Z - 26) < 26 then return end -- the house, and the swings
	if rel.Magnitude > 80 then
		local i, g = rng:NextInteger(1, 2), cf * any(rng)
		put("torn" .. i, g, i == 1 and 6.2 or 8.2, p, function(m) slab(V(6.4, i == 1 and 6 or 8, 5.6), g * CF(0, i == 1 and 3 or 4, 0), "8A5A2E", m) end)
	elseif rng:NextNumber() < 0.5 then
		local s, g = rng:NextNumber(3, 4), cf * any(rng)
		put("cake", g, s, p, function(m) drum(s * 0.57, s * 1.26, g, "F6F3EE", m) end)
	else put("oil" .. rng:NextInteger(1, 2), cf * any(rng), rng:NextNumber(0.9, 1.5), p) end
end
function G.marks.jane(o, p)
	yard(o, p, "jane")
	for i = 0, 5 do for s = -1, 1, 2 do put("fence", CF(o + V(s * 114.4, 0, i * 38 - 95)) * A(0, s * math.pi / 2, 0), 5, p) end end
	for i = 0, 5 do put("fence", CF(o + V(i * 38 - 95, 0, -114.4)) * A(0, math.pi, 0), 5, p) end
end
local function heap(cf, rng, p) put("leaves" .. rng:NextInteger(1, 3), cf * any(rng), rng:NextNumber(2.2, 3.2), p) end
function G.props.jane(cf, rng, p, out)
	local rel = cf.Position - out.center
	if clear(rel, 58, -58) or rel.Z > 80 and rel.X > 24 and rel.X < 74 then return end -- the house, and the mouth of the drive
	if rel.Magnitude > 80 then
		if rng:NextNumber() < 0.7 then
			local i, g = rng:NextInteger(1, 2), cf * any(rng)
			local h = i == 1 and rng:NextNumber(22, 28) or rng:NextNumber(26, 32)
			put("maple" .. i, g, h, p, function(m) drum(h * 0.42, h * 0.1, g, "B8783E", m) end)
		end
		heap(cf * CF(rng:NextNumber(4, 7), 0, rng:NextNumber(-3, 3)), rng, p)
	else heap(cf, rng, p) end
end

local function bush(cf, h, rng, p) put("bush" .. rng:NextInteger(1, 2), cf * any(rng), h, p) end
local function ruin(cf, rng, p)
	local i, h, g = rng:NextInteger(1, 3), rng:NextNumber(7, 10), cf * any(rng)
	if i == 1 then g *= A(rng:NextNumber(-0.16, 0.16), 0, rng:NextNumber(-0.16, 0.16)) end
	put("ruin" .. i, g, h, p, function(m) if i == 1 then drum(h, h * 0.18, g, "4B6B5A", m) elseif i == 2 then drum(h * 0.8, h * 0.56, g, "4B6B5A", m) else slab(V(0.8, 0.7, 0.5) * h, g * CF(0, h * 0.35, 0), "4B6B5A", m) end end)
end
function G.props.jade(cf, rng, p, out)
	local rel = cf.Position - out.center
	if clear(rel, 44, -62) then return end -- the tower's foot
	if rel.Magnitude > 80 then
		if rng:NextNumber() < 0.45 then ruin(cf, rng, p) end
		for i = 1, rng:NextInteger(2, 3) do bush(cf * CF(rng:NextNumber(3, 8) * (i % 2 * 2 - 1), -0.2, rng:NextNumber(-6, 6)), rng:NextNumber(3, 6), rng, p) end
	elseif rng:NextNumber() < 0.5 then ruin(cf, rng, p) bush(cf * CF(5, -0.2, 3), 2.2, rng, p)
	else for i = 1, rng:NextInteger(2, 4) do bush(cf * CF(rng:NextNumber(-5, 5), -0.2, rng:NextNumber(-5, 5)), rng:NextNumber(2, 3.6), rng, p) end end
end
function G.marks.jade(o, p)
	local t = CF(o + V(0, 0, -95)) * A(0, math.pi, 0)
	put("tower_jade", t, 192.4, p, function(m) walls(t, m, "F4F4F6") { { -20, 20, -17, 17, 0, 16 }, { -16.5, 16.5, -14, 14, 16, 12 }, { -14, 14, -12, 12, 28, 26 }, { -5, 5, -5, 5, 54, 110 } } end)
	for i, q in { { -34, -74, 5 }, { 33, -72, 4.4 }, { -27, -66, 3 }, { 28, -80, 6 } } do put("bush" .. i % 2 + 1, CF(o + V(q[1], -0.2, q[2])) * A(0, i, 0), q[3], p) end
end

function G.lalonde(o, p, who) -- the same house in two different centuries
	local h = CF(o + V(-6, 0, -74)) * A(0, math.pi - 0.28, 0)
	put("house_" .. who, h, 40.6, p, function(m)
		walls(h, m, "E8E8EA") { { -26, 14, 0, 30, 7, 6 }, { -22, 10, 4, 28, 0, 7 }, { -14, 8, 8, 30, 13, 7 }, { -24, -12, 18, 34, 13, 14 }, { -11, 20, 3, 31, 20, 9 } }
		drum(33, 14.8, h * CF(-31, 0, 25), "E8E8EA", m)
	end)
	if who == "rose" then lamp(h * CF(-2, 24, -2), "FFE6A0", 22, p) end
end
local function neighbour(cf, rng, p) put("hooded" .. rng:NextInteger(1, 2), cf, rng:NextNumber() < 0.3 and 3.2 or rng:NextNumber(4.8, 5.6), p) end
function G.props.roxy(cf, rng, p, out)
	local rel = cf.Position - out.center
	if clear(rel, 58, -60) then return end -- the house stands here
	local g = CFrame.lookAt(cf.Position, V(out.center.X, cf.Y, out.center.Z))
	if rel.Magnitude > 80 then
		local i = rng:NextInteger(1, 3)
		put("cityblock" .. i, g, ({ 15, 25, 22 })[i], p, function(m)
			if i == 1 then slab(V(18, 15, 15), g * CF(0, 7.5, 0), "E8E8EA", m)
			elseif i == 2 then slab(V(17, 13, 15), g * CF(0, 6.5, 0), "E8E8EA", m) slab(V(11, 12, 10), g * CF(2, 19, 1), "E8E8EA", m)
			else for x = -1, 1, 2 do for z = -1, 1, 2 do slab(V(1.2, 10, 1.2), g * CF(x * 7.4, 5, z * 5.8), "565656", m) end end slab(V(18, 12, 15), g * CF(0, 16, 0), "E8E8EA", m) end
		end)
		if rng:NextNumber() < 0.6 then neighbour(g * CF(rng:NextNumber(-6, 6), 0, -10), rng, p) end
	elseif rng:NextNumber() < 0.55 then
		put("pumpkins", cf * any(rng), rng:NextNumber(3, 4), p) neighbour(g * CF(6, 0, 1) * A(0, 1, 0), rng, p)
	else
		put("lowwall", g, 3.2, p, function(m) slab(V(11, 3.2, 2.8), g * CF(0, 1.6, 0), "E8E8EA", m) end)
	end
end
function G.marks.roxy(o, p)
	G.lalonde(o, p, "roxy")
	put("pumpkins", CF(o + V(-44, 0, -62)), 5, p)
	for i, q in { { -38, -58, 2.6 }, { -50, -56, 3.6 }, { 58, -66, 3 } } do put("hooded" .. (i == 2 and 2 or 1), CF(o + V(q[1], 0, q[2])) * A(0, q[3], 0), i == 1 and 3.2 or 5.2, p) end
end

------------------------------------------------------------------ Tombs and Krypton (client/Shores): towers round the edge, coffins with their lids ajar, and three of the towers at the far end
local function tower(cf, w, h, p, i) put("shikhara" .. i, cf, h * 1.32, p, function(m) slab(V(w, h, w), cf * CF(0, h / 2, 0), "1A3A38", m) end) end
function G.props.tombs(cf, rng, p, out)
	local g = cf * A(0, rng:NextInteger(0, 3) * math.pi / 2 + rng:NextNumber(-0.2, 0.2), 0)
	if (cf.Position - out.center).Magnitude > 80 then
		local w, h = rng:NextNumber(9, 14), rng:NextNumber(28, 50)
		tower(CFrame.lookAt(cf.Position, V(out.center.X, cf.Y, out.center.Z)), w, h, p, rng:NextInteger(1, 3))
	else
		put("sarcophagus", g, 3.5, p, function(m) slab(V(5, 2.6, 10), g * CF(0, 1.3, 0), "1E4442", m) slab(V(5.6, 0.8, 10.6), g * CF(0, 2.9, 0), "2E5E58", m) end)
	end
end
function G.marks.tombs(o, p)
	local c = CF(o + V(0, 0, -100)) * A(0, math.pi, 0)
	tower(c, 22, 90, p, 1)
	for s = -1, 1, 2 do tower(c * CF(s * 26, 0, 6), 14, 58, p, 2) end
end

------------------------------------------------------------------ Rose's lawn and Jake's jungle
local TOMB = V(-62, 0, -60) -- Jaspers' mausoleum, kept clear of the ring props
function G.props.rose(cf, rng, p, out)
	local rel = cf.Position - out.center
	if clear(rel, 54, -64) or (rel - TOMB).Magnitude < 24 then return end
	if rel.Magnitude > 80 then -- the tree line, some of it already going up
		for i = 0, rng:NextInteger(1, 2) do
			local h, burning, g = rng:NextInteger(24, 36), rng:NextNumber() < 0.45, cf * CF(i * 6 - 3, 0, i * 4) * any(rng)
			put((burning and "blaze" or "pine") .. rng:NextInteger(1, 2), g, burning and h * 1.15 or h, p, i == 0 and function(m) drum(h * 0.4, 2.4, g, "482C2C", m) end or nil)
			if burning and i == 0 then lamp(g * CF(0, h * 0.6, 0), "FF6A2A", 26, p) end
		end
	elseif rng:NextNumber() < 0.6 then
		local g, s = cf * any(rng), rng:NextNumber(0.9, 1.25)
		put("wizard", g, 14.2 * s, p, function(m) slab(V(5, 1.4, 5) * s, g * CF(0, 0.7 * s, 0), "685050", m) end)
	else
		put("puddle" .. rng:NextInteger(1, 2), cf * any(rng), rng:NextNumber(0.8, 1.3), p)
	end
end
function G.marks.rose(o, p)
	G.lalonde(o, p, "rose")
	local t = CF(o + TOMB) * A(0, math.rad(35) + math.pi, 0)
	put("tomb", t, 17.4, p, function(m) slab(V(18, 0.8, 18), t * CF(0, 0.4, -0.4), "685252", m) slab(V(12, 9.6, 12), t * CF(0, 6, 0), "786060", m) slab(V(4.4, 3.4, 2.8), t * CF(-10, 1.7, -5), "181010", m) end)
	lamp(t * CF(-10, 4, -8), "FF5A2A", 12, p)
end
function G.props.jake(cf, rng, p, out)
	local rel = cf.Position - out.center
	if clear(rel, 56, -60) then return end -- the ruin stands here
	if rel.Magnitude > 80 then
		for i = 0, rng:NextNumber() < 0.5 and 1 or 0 do
			local h, g = rng:NextNumber(28, 40), cf * CF(i * 7, 0, i * 3) * any(rng)
			put("jungle" .. rng:NextInteger(1, 2), g, h, p, function(m) drum(h * 0.75, h * 0.11, g, "3E3214", m) end)
		end
		if rng:NextNumber() < 0.6 then put("patch" .. rng:NextInteger(1, 2), cf * CF(-5, 0, -7) * any(rng), rng:NextNumber(2.4, 3.6), p) end
	else put("patch" .. rng:NextInteger(1, 2), cf * any(rng), rng:NextNumber(2.8, 4.4), p) end
end
function G.marks.jake(o, p)
	local t = CF(o + V(4, 0, -94)) * A(0, math.pi, 0)
	put("sphere", t, 53.8, p, function(m)
		drum(22, 19, t, "585858", m) slab(V(26, 5.4, 26), t * CF(0, 23.7, 0), "808080", m)
		slab(V(10, 9.4, 22), t * CF(4, 0, -9) * A(0, -0.62, 0) * CF(0, 4.7, -10), "808080", m)
	end)
	for i, q in { { -38, -72, 4 }, { 44, -78, 3.6 }, { 32, -66, 3 } } do put("patch" .. i % 2 + 1, CF(o + V(q[1], 0, q[2])) * A(0, i, 0), q[3], p) end
end

return G
