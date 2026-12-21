--[[ The underlings' bodies, sculpted (client/Sculpt) after the comic's own panels.

  Each kind builds once per colour variant into a template model: an invisible Root and posable MeshParts, each
  hung on a Motor6D named for its joint (head, torso, armL/R, foreL/R, legL/R, cap1-3...); a joint that rides on
  another carries a "Chain" attribute naming it. Copies are clones of the template, and animate themselves (bottom).
  The server only ever has the hitbox; this is what players see.

  IMP, as drawn in the kids' session (Homestuck pages 2394-2563, references/underlings; act2_00494 shows ten of them
  full length): a pitch-black boxy body about a kid's height, hunched, legs planted wide; a black bowl of a head, flat on
  top and round at the chin; slanted white eyes and a grin of fangs; John's harlequin prototyping on top: a ribbed
  cap with one huge striped swoop, a little curl, a side point that flicks out and a spike behind (no bells: those are
  the ogres'); a pointed jester's collar with two buttons under it on the bare belly; fat noodle sleeves, one colour
  each; black claws; curl-toed slippers with a jagged cuff. Coloured parts are outlined in a darker shade of
  themselves, black parts in grey. ]]

local Sculpt = require(script.Parent.Sculpt)

local U = {}
local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local function rgb(h) return Color3.fromHex(h) end
local BLACK, WHITE = rgb("0B0B0D"), rgb("FFFFFF")

local function stripes(n, a, b, every)
	local t = {}
	for i = 1, n do t[i] = (math.floor((i - 1) / (every or 2)) % 2 == 0) and a or b end
	return t
end
local function curve(n, fn)
	local p, r = {}, {}
	for i = 0, n do p[i + 1], r[i + 1] = fn(i / n) end
	return p, r
end
-- A smooth curve through control points { x, y, z, radius } (Catmull-Rom), as n + 1 points and radii for a tube.
local function spline(ctrl, n)
	return curve(n, function(t)
		local f = t * (#ctrl - 1)
		local i = math.min(math.floor(f), #ctrl - 2)
		local u, q = f - i, {}
		local a, b, c, d = ctrl[math.max(i, 1)], ctrl[i + 1], ctrl[i + 2], ctrl[math.min(i + 3, #ctrl)]
		for k = 1, 4 do
			q[k] = 0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u ^ 2 + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u ^ 3)
		end
		return V(q[1], q[2], q[3]), math.max(q[4], 0)
	end)
end
-- Straight-line lookup in { { at, value }, ... }, sorted by at.
local function lerpKeys(keys, x)
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if x <= b[1] then return a[2] + (b[2] - a[2]) * math.max(0, x - a[1]) / (b[1] - a[1]) end
	end
	return keys[#keys][2]
end
-- Radius scale that squares a circle off: k = 2 is round, higher is boxier.
local function boxy(a, k) return (math.abs(math.cos(a)) ^ k + math.abs(math.sin(a)) ^ k) ^ (-1 / k) end
-- A lathe: rings round the Y axis (at depth z) from a profile { {y, radius}, ... }, depth = radius * squash.
local function lathe(profile, squash, n, z, k)
	local rings = {}
	for _, h in profile do
		table.insert(rings, { cf = CF(0, h[1], z or 0) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2] * squash, prof = k and function(a) return boxy(a, k) end or nil })
	end
	return Sculpt.shape():loft(rings, n)
end
-- Where a round lathe's front surface is at (x, y), before its depth offset: for sitting a face on it.
local function frontZ(profile, squash, x, y)
	return -squash * math.sqrt(math.max(0, lerpKeys(profile, y) ^ 2 - x * x))
end

------------------------------------------------------------------ IMP
--[[ Six imps standing in John's living room (act2_00494), colours taken off the panel: { base, stripe } for each cap
point. The rest of the outfit follows from the cap, as drawn: the collar and buttons match the big swoop, the sleeve on
the swoop's side matches the side point, the other sleeve matches the back spike, and the shoes match the little curl.
flip: 1 = the swoop goes to the viewer's left, -1 = to their right. ]]
local function two(a, b) return { rgb(a), rgb(b) } end
U.IMPS = {
	{ flip = 1, main = two("F40C0C", "FF5400"), side = two("CF23E8", "D84FEC"), small = two("29A01C", "37BB28"), back = two("F2980A", "FFB400") },
	{ flip = -1, main = two("03FC52", "03FEAC"), side = two("B9F01F", "CEF234"), small = two("5015B1", "561ADF"), back = two("02D8F0", "44EEFE") },
	{ flip = -1, main = two("FC9001", "FDF903"), side = two("F22792", "F450AA"), small = two("12A25A", "23C76D"), back = two("B9F01F", "CEF234") },
	{ flip = 1, main = two("D84AF5", "F84CFF"), side = two("519DF7", "73C2FD"), small = two("D18C02", "E0A030"), back = two("F01CA0", "FF50C0"),
		collar = rgb("FED701"), shoe = rgb("0AD649") }, -- the one drawn breaking the rule
	{ flip = -1, main = two("A803F9", "FE00FB"), side = two("496BEB", "519DF7"), small = two("A86420", "C0752A"), back = two("FC038E", "FD01B3") },
	{ flip = -1, main = two("C8E60A", "9CF014"), side = two("E04038", "F0604E"), small = two("1C88A4", "30A4BE"), back = two("18DC20", "3CFF3C") },
}

local PAPER = V(0, 0.8, -0.6) -- eyes and teeth all catch the light the same way: flat white on black, as drawn
local HZ, HEAD_D = -0.24, 0.88 -- the head juts forward of the body: they stand hunched
local HEAD = {} -- a bowl: flat across the top where the cap sits, tapering to a round chin
for i = 0, 16 do
	local u = math.cos(i / 16 * math.pi / 2) -- 1 at the chin, 0 at the brim; rings crowd together at the chin
	HEAD[i + 1] = { 3.02 - u * 1.15, 1.1 * math.sqrt(math.max(0, 1 - u ^ 2.3)) }
end
for _, h in { { 3.2, 1.08 }, { 3.32, 0.9 }, { 3.36, 0 } } do table.insert(HEAD, h) end

local TZ, TORSO_D, BOXY = 0.08, 0.74, 2.7
local TORSO = { { 0.88, 0 }, { 0.89, 0.62 }, { 0.95, 0.76 }, { 1.1, 0.85 }, { 1.4, 0.88 }, { 1.75, 0.86 }, { 2.05, 0.8 }, { 2.3, 0.68 }, { 2.48, 0.5 }, { 2.58, 0.28 }, { 2.6, 0 } }

local function impParts(pal)
	local groups = {}
	-- parent: the joint this one rides on (nil = the whole body), so a swinging arm carries its forearm with it
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local function ink(c) return Sculpt.darker(c, 0.7) end -- the comic outlines each colour in a darker shade of itself
	local m = pal.flip -- +X is the viewer's left
	local collar, shoe = pal.collar or pal.main[1], pal.shoe or pal.small[2]

	-- head, hung at the neck
	local head = group("head", CF(0, 2.2, 0), "torso")
	add(head, lathe(HEAD, HEAD_D, 32, HZ), { color = BLACK, ink = 0.04 })
	local function face(x, y) return V(x, y, frontZ(HEAD, HEAD_D, x, y) + HZ) end
	-- eyes: slanted white leaves, pointed at both ends, low and thin at the nose, high and fat outside
	for s = -1, 1, 2 do
		local rings = {}
		for i = 0, 16 do
			local t = i / 16
			local x, mid = s * (0.12 + 0.74 * t), 2.6 + 0.27 * t
			local h = 0.1 * math.sin(math.pi * t ^ 1.35)
			local lo, hi = face(x, mid - h * 1.15), face(x, mid + h * 0.55)
			if h < 0.004 then
				rings[i + 1] = { cf = CF(face(x, mid)), rx = 0, ry = 0 }
			else
				local up = (hi - lo).Unit
				rings[i + 1] = { cf = CFrame.fromMatrix((lo + hi) / 2, up, up:Cross(V(1, 0, 0)).Unit), rx = (hi - lo).Magnitude / 2, ry = 0.035 }
			end
		end
		add(head, Sculpt.shape():loft(rings, 8), { color = WHITE, ink = 0, facing = PAPER })
	end
	-- the grin: a wide row of fangs hanging down, a smaller row coming up between them, curling up at the corners
	local teeth = Sculpt.shape()
	for row = 0, 1 do
		local n = row == 0 and 7 or 6
		for i = 0, n - 1 do
			local x = (i - (n - 1) / 2) * 0.2
			local small = 1 - 0.35 * (math.abs(x) / 0.6) ^ 2
			local base = (row == 0 and 2.44 or 2.06) + 0.13 * (x / 0.6) ^ 2
			local tip = row == 0 and base - 0.25 * small or base + 0.21 * small
			local a, b = face(x, base) - V(0, 0, 0.005), face(x, tip) - V(0, 0, 0.01)
			teeth:loft({ { cf = CFrame.lookAt(a, b), rx = 0.092 * small, ry = 0.03 }, { cf = CF(b), rx = 0, ry = 0 } }, 4)
		end
	end
	add(head, teeth, { color = WHITE, ink = 0, facing = PAPER })

	-- the cap's band: a puffy knitted roll, 22 ribs light and dark, coloured by whichever point stands over it
	local band = {}
	for i = 0, 8 do
		local puff = 1.1 + 0.11 * math.sin(math.pi * i / 8) - 0.03 * i / 8
		table.insert(band, { cf = CF(0, 2.96 + i * 0.05, HZ) * A(math.pi / 2, 0, 0), rx = puff, ry = puff * HEAD_D,
			prof = function(a) return 1 + 0.02 * math.cos(a * 22) end })
	end
	add(head, Sculpt.shape():loft(band, 66):paint(function(c)
		local rib = math.floor(((math.atan2((c.Z - HZ) / HEAD_D, c.X * m) + math.pi) / TAU) * 22) -- rib 5 is dead front, 11 is the swoop's side
		local col = pal[(rib >= 3 and rib < 8) and "main" or (rib >= 8 and rib < 14) and "small" or (rib >= 14 and rib < 19) and "back" or "side"]
		return col[rib % 2 + 1]
	end), { color = pal.main[1], ink = 0.035, inkColor = ink(pal.main[1]) })
	add(head, lathe({ { 3.25, 1.05 }, { 3.36, 1.0 }, { 3.42, 0.7 }, { 3.44, 0 } }, HEAD_D, 24, HZ), { color = pal.main[1], ink = 0 }) -- closes the cap between the points
	--[[ The points, no bells (only ogres wear those). Each { x, y, z, radius } runs from the band to a sharp tip; x is
	towards the swoop's side. One huge swoop fills the cap and droops over; a little curl hooks out from under it; the
	side point stands up and flicks outward; a plain spike pokes up behind. ]]
	local POINTS = {
		{ "cap4", "main", 3, 0.88, { { 0, 3.3, 0, 1.0 }, { -0.1, 3.8, 0.02, 0.86 }, { 0.12, 4.3, 0.02, 0.66 }, { 0.66, 4.52, 0, 0.46 }, { 1.24, 4.28, -0.05, 0.31 }, { 1.62, 3.82, -0.1, 0.15 }, { 1.85, 3.45, -0.12, 0 } } },
		{ m > 0 and "cap3" or "cap1", "small", 3, 0.95, { { 0.7, 3.3, -0.3, 0.38 }, { 0.92, 3.55, -0.36, 0.28 }, { 1.2, 3.62, -0.4, 0.18 }, { 1.4, 3.45, -0.42, 0.1 }, { 1.42, 3.2, -0.42, 0 } } },
		{ m > 0 and "cap1" or "cap3", "side", 3, 0.9, { { -0.66, 3.3, -0.12, 0.48 }, { -0.8, 3.72, -0.14, 0.4 }, { -0.96, 4.12, -0.15, 0.36 }, { -1.3, 4.3, -0.16, 0.25 }, { -1.68, 4.22, -0.17, 0.12 }, { -2.0, 4.05, -0.18, 0 } } },
		{ "cap2", "back", 3, 0.8, { { -0.42, 3.4, 0.5, 0.42 }, { -0.56, 4.1, 0.55, 0.42 }, { -0.64, 4.7, 0.56, 0.3 }, { -0.72, 5.3, 0.55, 0 } } },
	}
	for _, pt in POINTS do
		local name, col, every, flat, ctrl = pt[1], pal[pt[2]], pt[3], pt[4], pt[5]
		for _, c in ctrl do c[1], c[3] = c[1] * m, c[3] + HZ end
		local p, r = spline(ctrl, 30)
		add(group(name, CF(p[1]), "head"), Sculpt.shape():tube(p, r, 18, flat, stripes(#p, col[1], col[2], every)), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
	end

	-- the body: black and boxy, hung at the waist
	local torso = group("torso", CF(0, 1.1, 0))
	add(torso, lathe(TORSO, TORSO_D, 32, TZ, BOXY), { color = BLACK, ink = 0.04 })
	--[[ The collar: a jester's, lying over the shoulders, its hem cut in points: a notch under the chin, a long point
	either side of it, up over each arm, and the same again behind. Built as a plain tube, then wrapped onto the body. ]]
	local HEM = { { 0, 0.72 }, { 30, 1 }, { 82.5, 0.62 }, { 142.5, 0.95 }, { 180, 0.7 } } -- degrees from the front, length
	local TOP, LONG = 2.52, 1.0
	local rings = {}
	for i = 0, 10 do rings[i + 1] = { cf = CF(0, TOP - LONG * i / 10, TZ) * A(math.pi / 2, 0, 0), rx = 1, ry = 1 } end
	add(torso, Sculpt.shape():loft(rings, 48):warp(function(p)
		local x, z = p.X, p.Z - TZ
		if x * x + z * z < 0.01 then return p end -- the cap centres, inside the body
		local a = math.atan2(z, x)
		local k = lerpKeys(HEM, math.deg(math.acos(math.clamp(-math.sin(a), -1, 1))))
		local y = TOP - (TOP - p.Y) * k
		local r = (lerpKeys(TORSO, y) + 0.05) * boxy(a, BOXY)
		return V(math.cos(a) * r, y, math.sin(a) * r * TORSO_D + TZ)
	end), { color = collar, ink = 0.035, inkColor = ink(collar) })
	for _, y in { 1.42, 1.13 } do -- two buttons on the bare black belly, in the collar's colour
		add(torso, Sculpt.shape():blob(CF(0, y, TZ - lerpKeys(TORSO, y) * TORSO_D), 0.125, 0.085, 0.06, 14), { color = collar, ink = 0 })
	end

	--[[ Arms: fat striped noodles, one colour each. They leave the shoulder sideways and loop round so the claws come
	back in front of the body. Two pieces, a ball joint at the elbow, so the lower half can flop behind the upper. ]]
	local SLEEVE = { V(0.55, 2.2, 0.08), V(1.75, 2.5, 0.05), V(2.05, 1.6, -0.3), V(1.3, 1.55, -0.62) } -- a cubic Bezier, right arm
	for s = -1, 1, 2 do
		local col = s == m and pal.side or pal.back
		local function at(t)
			local u = 1 - t
			local q = SLEEVE[1] * u ^ 3 + SLEEVE[2] * (3 * u * u * t) + SLEEVE[3] * (3 * u * t * t) + SLEEVE[4] * t ^ 3
			return V(s * q.X, q.Y, q.Z)
		end
		local function piece(i0, i1) -- rings i0..i1 of 24; stripes keyed to the ring so the two pieces agree where they overlap
			local p, r, c = {}, {}, {}
			for i = i0, i1 do
				table.insert(p, at(i / 24))
				local past = i0 > 0 and 12 - i or i1 < 24 and i - 12 or 0 -- rings beyond the elbow close into a ball inside the other piece
				table.insert(r, 0.235 * math.sqrt(1 - (math.max(past, 0) * 0.3) ^ 2))
				table.insert(c, col[math.floor(i / 3) % 2 + 1])
			end
			return Sculpt.shape():tube(p, r, 16, 1, c)
		end
		local L = s < 0 and "L" or "R"
		add(group("arm" .. L, CF(at(0)), "torso"), piece(0, 15), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
		local arm = group("fore" .. L, CF(at(0.5)), "arm" .. L)
		add(arm, piece(9, 24), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
		-- the hand: a black palm turned up, four thick hooked claws curling up out of it
		local palm = at(1) + V(-s * 0.16, -0.02, -0.04)
		local hand = Sculpt.shape():blob(CF(palm) * A(0, math.pi / 2, 0), 0.2, 0.17, 0.26, 14)
		for c = -1.5, 1.5 do
			local cp, cr = curve(9, function(t)
				return palm + V(c * (0.13 + 0.09 * t) - s * 0.1 * t ^ 2, 0.04 + t * 0.44, -0.04 - math.sin(t * math.pi * 0.75) * 0.17), t == 1 and 0 or 0.078 * (1 - t ^ 1.3)
			end)
			hand:merge(Sculpt.shape():tube(cp, cr, 8))
		end
		add(arm, hand, { color = BLACK, ink = 0.03 })
	end

	-- legs: black, planted wide, in curl-toed elf slippers with a jagged ankle cuff
	for s = -1, 1, 2 do
		local leg = group(s < 0 and "legL" or "legR", CF(s * 0.5, 1.05, 0.05))
		local p, r = spline({ { s * 0.48, 1.12, 0.06, 0.27 }, { s * 0.66, 0.78, -0.02, 0.2 }, { s * 0.76, 0.3, 0.04, 0.17 } }, 10)
		add(leg, Sculpt.shape():tube(p, r, 14), { color = BLACK, ink = 0.04 })
		local foot = CF(s * 0.76, 0, 0.04) * A(0, -s * 0.35, 0) -- toes turned out
		local ctrl = { { 0, 0.2, 0.36, 0 }, { 0, 0.19, 0.24, 0.2 }, { 0, 0.2, 0.02, 0.29 }, { 0, 0.18, -0.3, 0.24 }, { 0, 0.17, -0.58, 0.15 }, { 0, 0.27, -0.82, 0.105 }, { 0, 0.46, -0.86, 0.085 }, { 0, 0.55, -0.7, 0.07 }, { 0, 0.46, -0.6, 0 } }
		for _, c in ctrl do local q = foot * V(c[1], c[2], c[3]) c[1], c[2], c[3] = q.X, q.Y, q.Z end
		local sp, sr = spline(ctrl, 40)
		add(leg, Sculpt.shape():tube(sp, sr, 16, 0.72), { color = shoe, ink = 0.035, inkColor = ink(shoe) })
		local cuff = {}
		for i, h in { { 0.3, 0.2 }, { 0.38, 0.22 }, { 0.46, 0.27 }, { 0.54, 0.32 } } do
			cuff[i] = { cf = foot * CF(0, h[1], 0) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2], prof = i == 4 and function(a) return 1 + 0.16 * math.cos(a * 6) end or nil }
		end
		add(leg, Sculpt.shape():loft(cuff, 36), { color = shoe, ink = 0.03, inkColor = ink(shoe) })
	end
	return groups, V(3.4, 5, 2.4)
end

------------------------------------------------------------------ assembly
local KINDS = { imp = impParts }

local function assemble(kind, groups, size)
	local model = Instance.new("Model")
	model.Name = kind
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", size, 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.Parent = model
	model.PrimaryPart = root
	for _, g in groups do
		for _, sh in g.shapes do
			local built = sh[1]:build(sh[2])
			for _, pair in { { built.body, built.offset }, { built.ink, built.inkOffset } } do
				local mp, off = pair[1], pair[2]
				if mp then
					mp.Anchored, mp.Name = false, g.name
					local m = Instance.new("Motor6D")
					m.Name, m.Part0, m.Part1 = g.name, root, mp
					m.C0, m.C1 = g.joint, CF(g.joint.Position - off)
					if g.parent then m:SetAttribute("Chain", g.parent) end
					m.Parent = mp
					mp.Parent = model
				end
			end
		end
	end
	return model
end

local templates = {}
--[[ A new copy of an underling: kind ("imp"), variant (any whole number from 1; picks which drawn imp it copies, 1 is
the red one on the couch). Root sits at the feet. ]]
function U.new(kind, variant)
	variant = ((variant or 1) - 1) % #U.IMPS + 1
	local key = kind .. ":" .. variant
	if not templates[key] then
		local pal = U.IMPS[variant]
		templates[key] = assemble(kind, KINDS[kind](pal))
		templates[key]:SetAttribute("Flip", pal.flip)
	end
	local copy = templates[key]:Clone()
	U.animate(copy)
	return copy
end

------------------------------------------------------------------ motion
--[[ Every copy is posed each frame by its kind's pose function, through its Motor6Ds. Move the Root (CFrame it; it
is anchored) and the walk follows its speed. U.attack / U.hurt / U.die play those moves once.
Forearms and cap points hang on springs: they follow their parent late and overshoot, which is what makes the
noodle sleeves and the cap's points look limp rather than stiff. ]]
local RunService = game:GetService("RunService")
local rigs = {} -- forgotten when the copy is destroyed
local I = CFrame.identity

local function rigOf(model)
	local r = rigs[model]
	if r then return r end
	local joints, order = {}, {}
	for _, m in model:GetDescendants() do
		if m:IsA("Motor6D") then
			local j = joints[m.Name]
			if not j then
				j = { name = m.Name, at = m.C0.Position, parent = m:GetAttribute("Chain"), motors = {} }
				joints[m.Name] = j
			end
			table.insert(j.motors, m)
		end
	end
	local placed = {}
	repeat -- parents before children
		local moved = false
		for name, j in joints do
			if not placed[name] and (not j.parent or placed[j.parent]) then
				placed[name], moved = true, true
				table.insert(order, j)
			end
		end
	until not moved
	r = { kind = model.Name, order = order, phase = math.random() * 6, speed = 0, springs = {}, seed = math.random() * 100, flip = model:GetAttribute("Flip") or 1 }
	rigs[model] = r
	model.Destroying:Once(function() rigs[model] = nil end)
	return r
end

function U.animate(model) rigOf(model) end
-- windup: seconds the claws are raised before they come down (the server's telegraph).
function U.attack(model, windup) local r = rigOf(model) r.atkT, r.atkW = os.clock(), windup or 0.4 end
function U.hurt(model) local r = rigOf(model) r.hurtT = os.clock() end
function U.die(model) local r = rigOf(model) r.dieT = os.clock() end

-- A damped spring per key, sub-stepped so a slow frame can't blow it up. Underdamped: it wobbles as it settles.
local function spring(r, key, target, dt, k, c)
	local st = r.springs[key]
	if not st then st = { x = target, v = 0 } r.springs[key] = st end
	local n = math.ceil(dt * 240)
	local h = dt / n
	for _ = 1, n do
		st.v += (k * (target - st.x) - c * st.v) * h
		st.x += st.v * h
	end
	return st.x
end
local function ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end

--[[ IMP: small, quick and silly. Idle: a bouncy breath, the head cocked and glancing about. Walk: a skipping
waddle on its stubby legs, rocking side to side, the sleeves trailing. Attack: rears back with both claws up and out, then
a lunging double swipe down. Hurt: a jolt backwards, head snapped back, sleeves flung. Death: knocked up off its
feet and onto its back, limbs splayed (the grist burst is the caller's). ]]
local function impPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 9, 1)
	r.phase += dt * (2.5 + r.speed * 1.1)
	local ph, s = r.phase, math.sin(r.phase)
	local idle = 1 - go

	-- locomotion (x: pitch, + swings a hanging limb forward and tips the body back; z: roll)
	local lift = math.abs(math.cos(ph)) * 0.32 * go + (math.sin(t * 3.1 + r.seed) * 0.5 + 0.5) * 0.04 * idle
	local lean, rock, yaw, fwd = -0.16 * go, s * 0.13 * go, s * 0.08 * go, 0
	local arm = { L = -s * 0.7 * go + math.sin(t * 1.4 + r.seed) * 0.06 * idle, R = s * 0.7 * go + math.sin(t * 1.4 + r.seed + 1) * 0.06 * idle }
	local armOut = 0.1 * go + 0.03 * idle
	local leg = { L = s * 0.75 * go, R = -s * 0.75 * go }
	local headX = math.sin(t * 3.1 + r.seed + 0.6) * 0.04 * idle + math.sin(ph * 2) * 0.05 * go
	local headY = math.sin(t * 0.55 + r.seed) * 0.35 * idle -- glancing about
	local headZ = math.sin(t * 0.8 + r.seed * 2) * 0.12 * idle -- head cocked, curious
	local torsoX = math.sin(t * 3.1 + r.seed) * 0.03 * idle

	-- attack: claws up and back over the head for the windup, then down in a lunge, then a short recovery
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local up, w = 0, 1
		if k < W then
			local e = ease(k / W)
			up, lean, fwd, headX = 1.05 * e, lean + 0.28 * e, 0.25 * e, headX + 0.2 * e
		elseif k < W + 0.13 then
			local e = (k - W) / 0.13
			up, lean, fwd, headX = 1.05 - 1.35 * e, 0.28 - 0.78 * e, 0.25 - 0.95 * e, 0.2 - 0.45 * e
			lift += math.sin(e * math.pi) * 0.25
		elseif k < W + 0.5 then
			w = 1 - ease((k - W - 0.13) / 0.37)
			up, lean, fwd, headX = -0.3 * w, lean - 0.5 * w, -0.7 * w, headX - 0.25 * w
		else
			r.atkT, w = nil, 0
		end
		arm.L, arm.R = arm.L * (1 - w) + up, arm.R * (1 - w) + up
		armOut += 0.65 * math.clamp(up / 1.05, 0, 1) -- thrown up and out in front, wide of the face; the swipe brings them down and in
	end
	-- hurt: a quick jolt backwards that eases off
	if r.hurtT then
		local k = (t - r.hurtT) / 0.4
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			lean, fwd, headX = lean + 0.45 * h, fwd + 0.55 * h, headX + 0.5 * h
			arm.L, arm.R, armOut = arm.L + 0.9 * h, arm.R + 0.9 * h, armOut + 0.55 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, fwd) * CF(0, 0.25, 0) * A(lean, yaw, rock) * CF(0, -0.25, 0)
	-- death: up off its feet, over onto its back, a half turn, limbs splayed; then it lies still
	if r.dieT then
		local k = math.min((t - r.dieT) / 0.7, 1)
		local e = ease(k)
		-- lands on the back of its big head, not through it
		body = CF(0, math.sin(k * math.pi) * 1.3 + 1.15 * e, 0.9 * e) * A(1.5 * e, 0.5 * e, 0.25 * e)
		arm.L, arm.R, armOut = 1.1 * e, 1.1 * e, 1.1 * e
		leg.L, leg.R = 0.9 * e, 0.5 * e
		headX, headY, headZ, torsoX = 0.4 * e, 0, 0.3 * e, 0
		lift = math.sin(k * math.pi) * 1.3
	end

	P.torso = A(torsoX, 0, 0)
	P.head = A(headX, headY, headZ)
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		P["leg" .. L] = A(leg[L], 0, 0)
		P["arm" .. L] = A(arm[L], 0, side * armOut)
		-- the forearm only follows 70% of the swing (it sags) and late (it flops)
		local wx, wz = arm[L] + lean, side * armOut + rock
		P["fore" .. L] = A(spring(r, "fx" .. L, wx * 0.7, dt, 110, 7) - wx, 0, spring(r, "fz" .. L, wz * 0.7, dt, 110, 7) - wz)
	end
	-- cap points: dragged by the head's tilt, and lagging the body's bounce (up = they droop, down = they lift)
	r.lastLift = r.lastLift or lift
	local vy = (lift - r.lastLift) / math.max(dt, 1 / 240)
	r.lastLift = lift
	local hx, hz = lean + torsoX + headX, rock + headZ
	local droop = math.clamp(vy * 0.12, -0.5, 0.5)
	P.cap1 = A(spring(r, "c1x", hx * 0.4, dt, 70, 4) - hx, 0, spring(r, "c1z", hz * 0.4 + droop, dt, 70, 4) - hz)
	P.cap3 = A(spring(r, "c3x", hx * 0.4, dt, 70, 4) - hx, 0, spring(r, "c3z", hz * 0.4 - droop, dt, 70, 4) - hz)
	P.cap2 = A(spring(r, "c2x", hx * 0.4 + droop, dt, 60, 3.5) - hx, 0, spring(r, "c2z", hz * 0.4, dt, 60, 3.5) - hz)
	-- the big swoop: heavier, so slower and with less give; it droops towards the side it hangs over
	P.cap4 = A(spring(r, "c4x", hx * 0.7, dt, 55, 4.5) - hx, 0, spring(r, "c4z", hz * 0.7 - r.flip * droop * 0.5, dt, 55, 4.5) - hz)
	return body, P
end
local POSES = { imp = impPose }

RunService.PreRender:Connect(function(dt)
	dt = math.min(dt, 0.1)
	local cam, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for model, r in rigs do
		local root = model.PrimaryPart
		if not root or not model:IsDescendantOf(workspace) then continue end
		local pos = root.Position
		local v = r.lastPos and (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(r.lastPos.X, 0, r.lastPos.Z)).Magnitude / dt or 0
		r.lastPos = pos
		r.speed += (math.min(v, 24) - r.speed) * math.min(1, dt * 8)
		if (pos - cam).Magnitude > 220 then continue end
		local body, P = POSES[r.kind](r, dt, t)
		local world = {}
		for _, j in r.order do
			local c0 = (j.parent and world[j.parent] or body) * CF(j.at) * (P[j.name] or I)
			world[j.name] = c0 * CF(-j.at)
			for _, m in j.motors do m.C0 = c0 end
		end
	end
end)

return U
