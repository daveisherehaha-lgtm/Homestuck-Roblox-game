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
  themselves, black parts in grey.

  OGRE (act3_01081 has two of John's full length on the roof, act2_00663_2 their faces, act2_00658_2 a boot; act4_01583
  is Rose's): a hunched gorilla of a thing, twice a kid's height and more. The head is small and slung low, out in front
  of the shoulders: pinprick eyes in a knot of wrinkles, a jaw that juts past the face, stub fangs, tusks as long as the
  head is wide. A cap of three plain points, each with a bell; a pointed collar; a short vest with a jagged hem, two
  buttons, and the bare belly hanging out under it; ball shoulders, each in the other arm's colour, over sagging
  sleeves; fists as big as the head; stump legs in fat curled boots.

  BASILISK (act4_01435 has two tar basilisks full length, 01463_1 and 01463_2 their faces close up, 01464_2 John in the
  mouth of one): a long black lizard on six thin bowed legs with splayed claws. The head is a wide boat, twice as broad as
  the body and mostly grin: grey gums from corner to corner, crooked fangs, little slanted eyes, a row of grey horns, and
  a forked purple tongue lolling out. The tail curls up behind. One wears a pink striped jumper with legholes, the other
  the harlequin's cap and a bib of coloured bands. They breathe fire. ]]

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

-- A slanted leaf of an eye laid on a face: from x0 (nose) to x1, y0 to y1, tall high; s = which side.
local function eye(face, s, x0, x1, y0, y1, tall, deep)
	local rings = {}
	for i = 0, 16 do
		local t = i / 16
		local x, mid = s * (x0 + (x1 - x0) * t), y0 + (y1 - y0) * t
		local h = tall * math.sin(math.pi * t ^ 1.35)
		local lo, hi = face(x, mid - h * 1.15), face(x, mid + h * 0.55)
		if h < tall * 0.04 then
			rings[i + 1] = { cf = CF(face(x, mid)), rx = 0, ry = 0 }
		else
			local up = (hi - lo).Unit
			rings[i + 1] = { cf = CFrame.fromMatrix((lo + hi) / 2, up, up:Cross(V(1, 0, 0)).Unit), rx = (hi - lo).Magnitude / 2, ry = deep }
		end
	end
	return Sculpt.shape():loft(rings, 8)
end
--[[ Cloth lying on a body made by lathe(profile, squash, _, zAt, k), with a hem cut in points. hem: { { degrees from the
front, share of long }, ... }. Built as a plain tube, then wrapped onto the body, out studs clear of it. ]]
local function drape(profile, squash, zAt, k, hem, top, long, out, n, rows)
	local rings = {}
	for i = 0, rows do rings[i + 1] = { cf = CF(0, top - long * i / rows, 0) * A(math.pi / 2, 0, 0), rx = 1, ry = 1 } end
	return Sculpt.shape():loft(rings, n):warp(function(p)
		if p.X * p.X + p.Z * p.Z < 0.01 then return V(0, p.Y, zAt(p.Y)) end -- the cap centres, inside the body
		local a = math.atan2(p.Z, p.X)
		local y = top - (top - p.Y) * lerpKeys(hem, math.deg(math.acos(math.clamp(-math.sin(a), -1, 1))))
		local r = (lerpKeys(profile, y) + out) * boxy(a, k)
		return V(math.cos(a) * r, y, math.sin(a) * r * squash + zAt(y))
	end)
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

local function ink(c) return Sculpt.darker(c, 0.7) end -- the comic outlines each colour in a darker shade of itself
-- John's cap, as the imps wear it (built to an imp's head, then scaled by k and moved to `at` for anyone else's).
local function jesterCap(group, add, head, pal, at, k)
	local m = pal.flip -- +X is the viewer's left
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
	end):place(at, k), { color = pal.main[1], ink = 0.035, inkColor = ink(pal.main[1]) })
	add(head, lathe({ { 3.25, 1.05 }, { 3.36, 1.0 }, { 3.42, 0.7 }, { 3.44, 0 } }, HEAD_D, 24, HZ):place(at, k), { color = pal.main[1], ink = 0 }) -- closes the cap between the points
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
		add(group(name, CF(at * (p[1] * k)), "head"), Sculpt.shape():tube(p, r, 18, flat, stripes(#p, col[1], col[2], every)):place(at, k), { color = col[1], ink = 0.035, inkColor = ink(col[1]) })
	end
end

local function impParts(pal)
	local groups = {}
	-- parent: the joint this one rides on (nil = the whole body), so a swinging arm carries its forearm with it
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local m = pal.flip -- +X is the viewer's left
	local collar, shoe = pal.collar or pal.main[1], pal.shoe or pal.small[2]

	-- head, hung at the neck
	local head = group("head", CF(0, 2.2, 0), "torso")
	add(head, lathe(HEAD, HEAD_D, 32, HZ), { color = BLACK, ink = 0.04 })
	local function face(x, y) return V(x, y, frontZ(HEAD, HEAD_D, x, y) + HZ) end
	-- eyes: slanted white leaves, pointed at both ends, low and thin at the nose, high and fat outside
	for s = -1, 1, 2 do
		add(head, eye(face, s, 0.12, 0.86, 2.6, 2.87, 0.1, 0.035), { color = WHITE, ink = 0, facing = PAPER })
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

	jesterCap(group, add, head, pal, CF(), 1)

	-- the body: black and boxy, hung at the waist
	local torso = group("torso", CF(0, 1.1, 0))
	add(torso, lathe(TORSO, TORSO_D, 32, TZ, BOXY), { color = BLACK, ink = 0.04 })
	--[[ The collar: a jester's, lying over the shoulders, its hem cut in points: a notch under the chin, a long point
	either side of it, up over each arm, and the same again behind. ]]
	local HEM = { { 0, 0.72 }, { 30, 1 }, { 82.5, 0.62 }, { 142.5, 0.95 }, { 180, 0.7 } } -- degrees from the front, length
	add(torso, drape(TORSO, TORSO_D, function() return TZ end, BOXY, HEM, 2.52, 1.0, 0.05, 48, 10), { color = collar, ink = 0.035, inkColor = ink(collar) })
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

------------------------------------------------------------------ OGRE
--[[ The two ogres the comic draws whole: John's crude ogre, and the lime ogre from Rose's land with everything inverted
(grey hide, black tusks). left/right are the viewer's. ]]
U.OGRES = {
	{ skin = BLACK, bone = WHITE, line = rgb("6A6A70"), left = rgb("FFB400"), mid = rgb("CF23E8"), right = rgb("F40C0C"), collar = rgb("F40C0C"),
		vest = rgb("CF23E8"), sleeveL = rgb("37BB28"), sleeveR = rgb("FFB400"), puffL = rgb("FFB400"), puffR = rgb("37BB28"), boot = rgb("37BB28") },
	{ skin = rgb("DADADA"), bone = BLACK, line = rgb("8E8E94"), left = rgb("FFB400"), mid = rgb("CF23E8"), right = rgb("F40C0C"), collar = rgb("F40C0C"),
		vest = rgb("FF2AD0"), vest2 = rgb("FF62E2"), sleeveL = rgb("37BB28"), sleeveR = rgb("FFB400"), puffL = rgb("FF2AD0"), puffR = rgb("FF2AD0"), boot = rgb("FF62E2") },
}
local BELL = rgb("F0DC00")

local OZ, OHEAD_D = -2.3, 0.9 -- the head hangs well out in front of the chest
local OHEAD = { { 6.55, 0 }, { 6.58, 0.5 }, { 6.7, 0.92 }, { 6.95, 1.24 }, { 7.3, 1.42 }, { 7.7, 1.5 }, { 8.2, 1.56 }, { 8.6, 1.6 }, { 8.75, 1.45 }, { 8.8, 0 } }
local OBODY_D, OBOXY = 0.8, 2.3
local OBODY = { { 2.55, 0 }, { 2.58, 0.7 }, { 2.72, 1.3 }, { 3.05, 1.85 }, { 3.6, 2.32 }, { 4.2, 2.6 }, { 4.9, 2.68 }, { 5.8, 2.6 }, { 6.8, 2.5 }, { 7.6, 2.35 }, { 8.2, 2.05 }, { 8.7, 1.5 }, { 8.95, 0.8 }, { 9.0, 0 } }
local function hunch(y) return 0.35 - 0.11 * math.max(0, y - 4) end -- the spine leans forward from the belly up

local function ogreParts(pal)
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local function coloured(c) return { color = c, ink = 0.08, inkColor = Sculpt.darker(c, 0.7) } end
	local hide = { color = pal.skin, ink = 0.08, inkColor = pal.line }
	local bone = { color = pal.bone, ink = 0, facing = PAPER }

	-- the body, tipped forward ring by ring
	local torso = group("torso", CF(0, 3.3, 0.35))
	local rings = {}
	for _, h in OBODY do
		table.insert(rings, { cf = CF(0, h[1], hunch(h[1])) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2] * OBODY_D, prof = function(a) return boxy(a, OBOXY) end })
	end
	add(torso, Sculpt.shape():loft(rings, 40), hide)
	local fp, fr = curve(24, function(t) -- the belly hangs over the legs: black on black, so its fold is a drawn line
		local a = (t - 0.5) * 2.5
		local y = 2.95 + 0.75 * math.abs(a / 1.25) ^ 2.4
		local r = (lerpKeys(OBODY, y) + 0.02) * boxy(a - math.pi / 2, OBOXY)
		return V(math.sin(a) * r, y, hunch(y) - math.cos(a) * r * OBODY_D), 0.045 * math.sin(math.pi * (0.06 + 0.88 * t))
	end)
	add(torso, Sculpt.shape():tube(fp, fr, 6), { color = pal.line, ink = 0 })
	-- the vest: stops halfway down the belly in a ragged row of points
	local VEST = { { 0, 1 }, { 20, 0.87 }, { 42, 1 }, { 66, 0.86 }, { 92, 1 }, { 118, 0.86 }, { 146, 1 }, { 180, 0.86 } }
	local vest = drape(OBODY, OBODY_D, hunch, OBOXY, VEST, 8.75, 4.25, 0.07, 96, 16)
	if pal.vest2 then -- the lime ogre's is panelled in two pinks
		vest:paint(function(c)
			local a = math.deg(math.atan2(c.X, -(c.Z - hunch(c.Y)) / OBODY_D))
			return math.floor((a + 371.25) / 22.5) % 2 == 0 and pal.vest or pal.vest2
		end)
	end
	add(torso, vest, coloured(pal.vest))
	local COLLAR = { { 0, 0.8 }, { 24, 1 }, { 58, 0.66 }, { 100, 0.86 }, { 140, 0.66 }, { 180, 0.9 } }
	add(torso, drape(OBODY, OBODY_D, hunch, OBOXY, COLLAR, 9.05, 3.45, 0.17, 72, 14), coloured(pal.collar))
	for _, y in { 5.65, 5.02 } do
		add(torso, Sculpt.shape():blob(CF(0, y, hunch(y) - (lerpKeys(OBODY, y) + 0.1) * OBODY_D), 0.23, 0.2, 0.12, 14), { color = BELL, ink = 0.04, inkColor = Sculpt.darker(BELL, 0.75) })
	end

	-- the head
	local head = group("head", CF(0, 7.6, -1.3), "torso")
	add(head, lathe(OHEAD, OHEAD_D, 36, OZ), hide)
	local function face(x, y) return V(x, y, frontZ(OHEAD, OHEAD_D, x, y) + OZ) end
	-- the jaw: a bigger bowl under the mouth, so its lip sticks out past the face; its outline draws the mouth
	local jaw = {}
	for _, h in OHEAD do
		if h[1] < 7.3 then table.insert(jaw, { h[1] - 0.06, h[2] > 0 and h[2] + 0.13 or 0 }) end
	end
	for _, h in { { 7.26, 1.56 }, { 7.38, 1.53 }, { 7.43, 1.42 }, { 7.44, 0 } } do table.insert(jaw, h) end
	add(head, lathe(jaw, OHEAD_D, 36, OZ - 0.08), hide)
	for s = -1, 1, 2 do
		add(head, eye(face, s, 0.17, 0.52, 7.78, 7.95, 0.075, 0.035), bone)
		-- the tusks: out of the corners of the mouth, drooping, then hooking up to a point past the eyes
		local z = face(0.75, 7.45).Z
		local p, r = spline({ { s * 0.62, 7.46, z + 0.12, 0.2 }, { s * 1.15, 7.42, z - 0.05, 0.3 }, { s * 1.75, 7.06, z, 0.35 }, { s * 2.35, 6.82, z + 0.12, 0.36 }, { s * 2.82, 7.06, z + 0.2, 0.29 }, { s * 2.96, 7.6, z + 0.2, 0.18 }, { s * 2.84, 8.25, z + 0.15, 0 } }, 30)
		add(head, Sculpt.shape():tube(p, r, 14), { color = pal.bone, ink = 0 })
		-- the scowl: a brow line over each eye, and wrinkles pinched in between
		for _, w in { { 0.1, 7.92, 0.2, 8.12, 0.62, 8.2 }, { 0.05, 7.84, 0.07, 7.98, 0.06, 8.12 }, { 0.6, 7.66, 0.85, 7.72, 1.08, 7.64 } } do
			local wp, wr = curve(8, function(t)
				local u = 1 - t
				return face(s * (w[1] * u * u + 2 * w[3] * u * t + w[5] * t * t), w[2] * u * u + 2 * w[4] * u * t + w[6] * t * t), 0.03 * math.sin(math.pi * (0.1 + 0.8 * t))
			end)
			add(head, Sculpt.shape():tube(wp, wr, 6), { color = pal.line, ink = 0 })
		end
	end
	-- stub fangs standing up out of the jaw, not quite even
	local fangs = Sculpt.shape()
	for i, f in { { -0.46, 0.19 }, { -0.24, 0.27 }, { 0.01, 0.22 }, { 0.25, 0.29 }, { 0.47, 0.2 } } do
		local a, b = face(f[1], 7.38) - V(0, 0, 0.07), face(f[1], 7.42 + f[2]) - V(0, 0, 0.05)
		fangs:loft({ { cf = CFrame.lookAt(a, b), rx = 0.1, ry = 0.04 }, { cf = CF(b), rx = 0, ry = 0 } }, 4)
	end
	add(head, fangs, bone)

	-- the cap: a puffy brim and three plain points
	local brim = {}
	for i = 0, 8 do
		local puff = 1.6 + 0.16 * math.sin(math.pi * i / 8)
		brim[i + 1] = { cf = CF(0, 8.42 + i * 0.075, OZ) * A(math.pi / 2, 0, 0), rx = puff, ry = puff * OHEAD_D }
	end
	add(head, Sculpt.shape():loft(brim, 48):paint(function(c)
		local a = math.deg(math.atan2(c.X, -(c.Z - OZ) / OHEAD_D)) -- 0 dead front, + towards the viewer's left; 30 is a ring edge
		return a > 30 and pal.left or a < -30 and pal.right or pal.mid
	end), coloured(pal.mid))
	add(head, lathe({ { 8.95, 1.5 }, { 9.1, 1.3 }, { 9.16, 0 } }, OHEAD_D, 28, OZ), { color = pal.mid, ink = 0 })
	-- { x, y, z, radius } from the brim to the tip; the last one is where the bell hangs
	for _, pt in {
		{ "capL", pal.left, { { 0.92, 8.8, 0, 0.86 }, { 1.25, 9.45, 0, 0.78 }, { 1.85, 9.95, 0, 0.58 }, { 2.5, 10.25, 0, 0.38 }, { 2.88, 10.75, 0, 0.17 } }, V(2.94, 11.02, 0) },
		{ "capM", pal.mid, { { 0.05, 8.8, -0.12, 1.1 }, { -0.05, 9.8, -0.1, 0.9 }, { -0.02, 10.8, -0.08, 0.82 }, { 0.32, 11.6, -0.06, 0.66 }, { 1.0, 11.95, -0.05, 0.42 }, { 1.62, 11.8, -0.05, 0.18 } }, V(1.88, 11.68, -0.05) },
		{ "capR", pal.right, { { -0.92, 8.8, 0, 0.88 }, { -1.35, 9.6, 0, 0.9 }, { -1.7, 10.45, 0, 0.76 }, { -1.55, 11.25, 0, 0.48 }, { -1.2, 11.95, 0, 0.17 } }, V(-1.1, 12.25, 0) },
	} do
		local at = V(0, 0, OZ)
		for _, c in pt[3] do c[3] += OZ end
		local p, r = spline(pt[3], 24)
		local g = group(pt[1], CF(p[1]), "head")
		add(g, Sculpt.shape():tube(p, r, 20, 0.85), coloured(pt[2]))
		local b = pt[4] + at
		add(g, Sculpt.shape():blob(CF(b), 0.4, 0.4, 0.4, 18), { color = BELL, ink = 0.05, inkColor = Sculpt.darker(BELL, 0.75) })
		for q = -1, 1, 2 do -- the slot across the bell, drawn as a cross
			local bp, br = curve(8, function(t) local a = (t - 0.5) * 1.7 return b + (A(0, 0, q * 0.8) * V(math.sin(a), 0, -math.cos(a))) * 0.405, 0.03 end)
			add(g, Sculpt.shape():tube(bp, br, 6), { color = Sculpt.darker(BELL, 0.65), ink = 0 })
		end
	end

	--[[ Arms: a ball at the shoulder, then one long bag of a sleeve that sags to its fattest at the elbow and comes round
	to the front, and the fist, which turns at the wrist. ]]
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local sleeve, puff = s > 0 and pal.sleeveL or pal.sleeveR, s > 0 and pal.puffL or pal.puffR
		add(torso, Sculpt.shape():blob(CF(s * 2.6, 8.05, 0.05), 1.3, 1.22, 1.3, 24), coloured(puff))
		local arm = group("arm" .. L, CF(s * 2.75, 7.9, 0), "torso")
		local p, r = spline({ { s * 2.8, 8.1, 0.1, 0.7 }, { s * 3.3, 7.4, 0.15, 1.08 }, { s * 3.65, 6.3, 0.1, 1.32 }, { s * 3.6, 5.3, -0.45, 1.42 }, { s * 3.2, 4.8, -1.35, 1.22 }, { s * 2.85, 4.8, -2.05, 0.92 }, { s * 2.8, 4.8, -2.2, 0 } }, 36)
		add(arm, Sculpt.shape():tube(p, r, 24), coloured(sleeve))
		local fist = group("fist" .. L, CF(s * 2.85, 4.8, -1.8), "arm" .. L)
		-- the fist: a slab of a hand, four fingers folded over the front, the thumb across them
		local at = CF(s * 2.55, 4.8, -2.75) * A(0, s * 0.35, 0)
		add(fist, Sculpt.shape():blob(at * CF(0, 0, 0.1), 1.02, 1.12, 0.95, 24), hide)
		for i = 0, 3 do
			add(fist, Sculpt.shape():blob(at * CF(-s * 0.08, 0.78 - i * 0.5, -0.62) * A(0, 0, s * 0.08 * (i - 1.5)), 0.8 - 0.06 * math.abs(i - 1.2), 0.31, 0.5, 16), hide)
		end
		add(fist, Sculpt.shape():blob(at * CF(-s * 0.72, 0.42, -0.72) * A(0.2, 0, s * 0.9), 0.55, 0.3, 0.42, 16), hide)
	end

	-- legs: stumps, in boots with a rolled cuff and a fat toe curling back on itself
	for s = -1, 1, 2 do
		local leg = group(s < 0 and "legL" or "legR", CF(s * 1.55, 3.4, 0.35))
		local p, r = spline({ { s * 1.45, 3.9, 0.4, 0.95 }, { s * 1.7, 2.8, 0.35, 0.9 }, { s * 1.8, 1.5, 0.3, 0.84 } }, 10)
		add(leg, Sculpt.shape():tube(p, r, 20), hide)
		local foot = CF(s * 1.8, 0.1, 0.3) * A(0, -s * 0.2, 0)
		local ctrl = { { 0, 0.9, 1.25, 0 }, { 0, 0.86, 1.0, 0.68 }, { 0, 0.92, 0.2, 1.0 }, { 0, 0.86, -0.8, 0.92 }, { 0, 0.82, -1.7, 0.84 }, { 0, 1.08, -2.4, 0.64 }, { 0, 1.55, -2.55, 0.5 }, { 0, 1.82, -2.25, 0.36 }, { 0, 1.7, -1.95, 0 } }
		for _, c in ctrl do local q = foot * V(c[1], c[2], c[3]) c[1], c[2], c[3] = q.X, q.Y, q.Z end
		p, r = spline(ctrl, 40)
		add(leg, Sculpt.shape():tube(p, r, 22, 0.9), coloured(pal.boot))
		local cuff = {}
		for i = 0, 8 do
			local puff = 0.98 + 0.26 * math.sin(math.pi * i / 8)
			cuff[i + 1] = { cf = foot * CF(0, 1.45 + i * 0.08, 0) * A(math.pi / 2, 0, 0), rx = puff, ry = puff }
		end
		add(leg, Sculpt.shape():loft(cuff, 28), coloured(pal.boot))
	end
	return groups, V(8.6, 12.6, 6)
end

------------------------------------------------------------------ BASILISK
-- The two tar basilisks burning down the salamanders' village: 1 has the cap and bib, 2 the pink jumper.
U.BASILISKS = {
	{ flip = -1, main = U.IMPS[1].main, side = U.IMPS[1].side, small = U.IMPS[1].small, back = U.IMPS[1].back,
		bib = { band1 = rgb("FFA70A"), band2 = rgb("29A01C"), top = rgb("FF5400"), mid = rgb("F40C0C"), low = rgb("D84FEC") } },
	{ jumper = two("FF2AD0", "FF62E2"), rim = rgb("E040B4") },
}
local GUM, HORN, TONGUE = rgb("4C4C50"), rgb("58585C"), rgb("5A0A9C")

-- The head, in its own space: x across, half as wide as BW; the silhouette is top(x) and low(x), the mouth a crescent.
local BW, BH = 2, V(0, 3.05, -3.4) -- BH: where the head's middle sits
local function chin(x) return -0.98 + 1.25 * (math.abs(x) / BW) ^ 3 end
local function crown(x)
	x = math.abs(x)
	local y = 0.5 + 0.48 * math.exp(-(x / 0.9) ^ 2)
	return x < 1.6 and y or chin(x) + (y - chin(x)) * math.sqrt(math.max(0, 1 - ((x - 1.6) / 0.4) ^ 2)) -- the corners round off
end
local MOUTH = 1.78
local function lipTop(x) return -0.14 + 0.42 * (math.abs(x) / MOUTH) ^ 2 end
local function lipLow(x) return -0.8 + 1.08 * (math.abs(x) / MOUTH) ^ 2.6 end
local function bite(x) return math.abs(x) < MOUTH and (lipTop(x) + lipLow(x)) / 2 or 0.28 end -- where the jaws meet
local function headDepth(x) return 1.3 * math.sqrt(math.max(0, 1 - (math.abs(x) / BW) ^ 2.8)) end
local BK = 2.5 -- boxiness of the head's section
local function snout(x, y, out) -- the front of the head at (x, y), out studs clear of it
	local t, c = crown(x), chin(x)
	local v = math.clamp((y - (t + c) / 2) / math.max((t - c) / 2, 1e-3), -1, 1)
	return BH + V(x, y, -headDepth(x) * (1 - math.abs(v) ^ BK) ^ (1 / BK) - (out or 0))
end
-- Half the head, skull (up = 1) or jaw (-1): the outside from the bite line round to the back, then flat across the mouth.
local function halfHead(up)
	local rings, OUT, IN = {}, 22, 6
	for i = 0, 44 do
		local x = BW * math.sin((i / 44 - 0.5) * math.pi)
		if i == 0 or i == 44 then
			rings[i + 1] = { cf = CF(BH + V(x, chin(x), 0)), rx = 0, ry = 0 }
		else
			local t, c, m, d = crown(x), chin(x), bite(x), headDepth(x)
			m = math.clamp(m, c + (t - c) * 0.1, t - (t - c) * 0.1)
			local mid, h = (t + c) / 2, (t - c) / 2
			local v = (m - mid) / h
			local a0 = math.asin(math.sign(v) * math.abs(v) ^ (BK / 2))
			local pts = {}
			for j = 0, OUT do
				local a = a0 + (up * math.pi - 2 * a0) * j / OUT
				local sa, ca = math.sin(a), math.cos(a)
				pts[j + 1] = BH + V(x, mid + h * math.sign(sa) * math.abs(sa) ^ (2 / BK), -d * math.sign(ca) * math.abs(ca) ^ (2 / BK))
			end
			local from, to = pts[OUT + 1], pts[1]
			for j = 1, IN do pts[OUT + 1 + j] = from:Lerp(to, j / (IN + 1)) end
			rings[i + 1] = { cf = CF(BH + V(x, (m + (up > 0 and t or c)) / 2, 0)), pts = pts }
		end
	end
	return Sculpt.shape():loft(rings, OUT + 1 + IN)
end
-- The gums: a strip laid on the face between two lines.
local function gums(from, to)
	local rings = {}
	for i = 0, 40 do
		local x = (i / 20 - 1) * (MOUTH - 0.04)
		local pts, a, b = {}, from(x), to(x)
		for j = 0, 4 do
			local y = a + (b - a) * j / 4
			pts[j + 1], pts[10 - j] = snout(x, y, 0.025), snout(x, y, -0.12)
		end
		rings[i + 1] = { cf = CF(snout(x, (a + b) / 2, -0.05)), pts = pts }
	end
	return Sculpt.shape():loft(rings, 10)
end
local function fangs(list, line, dir) -- list: { x, length }, standing on a lip
	local out = Sculpt.shape()
	for _, f in list do
		local x, y = f[1], line(f[1])
		local clear = V(math.sin(x / BW * 1.2), 0, -math.cos(x / BW * 1.2)) -- straight out of the face, which curves away to the sides
		local a, b = snout(x, y) + clear * 0.05, snout(x * 0.98, y + dir * f[2]) + clear * 0.11
		out:loft({ { cf = CFrame.lookAt(a, b, clear), rx = 0.05 + f[2] * 0.17, ry = 0.05 }, { cf = CF(b), rx = 0, ry = 0 } }, 4)
	end
	return out
end

--[[ One link of a chain cut from a long tube (points p, radii r), covering rings j0 to j1. An end with a joint (ball0,
ball1) closes in a ball round it, so neighbouring links bend without a gap. grow: how far clear (clothes over a body). ]]
local function link(p, r, j0, j1, ball0, ball1, n, grow, cols)
	local pts, rad, col = {}, {}, {}
	local function put(q, w, i) table.insert(pts, q) table.insert(rad, w) table.insert(col, cols and cols[i] or false) end
	local function ball(j, dir)
		local R, at, list = r[j] + grow, p[j], {}
		local d = (p[j + dir] - at).Unit
		for i = 1, 6 do local a = i / 6 * math.pi / 2 list[i] = { at + d * math.sin(a) * R, math.cos(a) * R } end
		list[6][2] = 0
		return list
	end
	if ball0 then local b = ball(j0, -1) for i = 6, 1, -1 do put(b[i][1], b[i][2], math.max(j0 - i, 1)) end end
	for i = j0, j1 do put(p[i], r[i] > 0 and r[i] + grow or 0, i) end
	if ball1 then for i, b in ball(j1, 1) do put(b[1], b[2], math.min(j1 + i - 1, #p)) end end
	return Sculpt.shape():tube(pts, rad, n, 1, cols and col)
end

local BODY = { { 0, 2.6, -2.7, 0.6 }, { 0, 2.55, -1.9, 0.78 }, { 0, 2.65, -0.8, 0.92 }, { 0, 2.8, 0.5, 0.95 }, { 0, 2.65, 1.9, 0.88 }, { 0, 2.35, 3.0, 0.66 }, { 0, 2.25, 3.7, 0.48 } }
local TAIL = { { 0, 2.28, 3.45, 0.55 }, { 0, 2.25, 4.1, 0.44 }, { 0, 2.6, 4.85, 0.38 }, { 0, 3.45, 5.35, 0.32 }, { 0, 4.35, 5.25, 0.24 }, { 0, 4.8, 4.7, 0.14 }, { 0, 4.6, 4.15, 0 } }
local WAIST, HEM, BIB = 31, 46, 23 -- rings of 60 along the body: where it bends, the jumper's hem, the back edge of the bib
local LEGS = { F = -1.55, M = 0.45, B = 2.55 } -- front, middle, back: how far along the body

local function basiliskParts(pal)
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local tar = { color = BLACK, ink = 0.065 }

	-- the body, in two halves that bend at the waist
	local bp, br = spline(BODY, 60)
	local chest, hips = group("torso", CF(bp[WAIST])), group("hips", CF(bp[WAIST]))
	add(chest, link(bp, br, 1, WAIST, false, true, 24, 0), tar)
	add(hips, link(bp, br, WAIST, 61, true, false, 24, 0), tar)
	if pal.jumper then
		local cols = {}
		for i = 1, 61 do cols[i] = pal.jumper[math.floor(i / 5) % 2 + 1] end
		local wool = { color = pal.jumper[1], ink = 0.055, inkColor = pal.rim }
		add(chest, link(bp, br, 6, WAIST, false, true, 24, 0.07, cols), wool) -- from ring 6: any further and it shows down the open throat
		add(hips, link(bp, br, WAIST, HEM, true, false, 24, 0.07, cols), wool)
	else
		local b, cols = pal.bib, {}
		for i = 1, 61 do cols[i] = i >= BIB - 2 and b.band1 or b.band2 end
		local cloth = { color = b.mid, ink = 0.055, inkColor = Sculpt.darker(b.mid, 0.7) }
		add(chest, link(bp, br, BIB - 5, BIB, false, false, 24, 0.07, cols), cloth)
		add(chest, link(bp, br, 6, BIB - 5, false, false, 24, 0.07):paint(function(c)
			local i = 2
			while bp[i].Z < c.Z do i += 1 end
			local a = math.deg(math.atan2(c.Y - bp[i].Y, math.abs(c.X))) -- ring edges fall every 15 degrees
			return a > 30 and b.top or a < -30 and b.low or b.mid
		end), cloth)
	end

	-- the head: skull and jaw are separate, so the grin opens
	local head = group("head", CF(0, 2.75, -2.4), "torso")
	local jaw = group("jaw", CF(BH + V(0, 0.2, 0.55)), "head")
	add(head, halfHead(1), tar)
	add(jaw, halfHead(-1), tar)
	local flat = { color = GUM, ink = 0, facing = PAPER }
	add(head, gums(lipTop, function(x) return bite(x) - 0.03 end), flat) -- overlaps the jaw's, so a shut mouth shows no gap
	add(jaw, gums(function(x) return bite(x) - 0.015 end, lipLow), flat)
	local bone = { color = WHITE, ink = 0, facing = PAPER }
	add(head, fangs({ { -1.42, 0.36 }, { -1.08, 0.5 }, { -0.7, 0.4 }, { -0.3, 0.26 }, { 0.12, 0.22 }, { 0.5, 0.3 }, { 0.86, 0.52 }, { 1.2, 0.44 }, { 1.5, 0.3 } }, lipTop, -1), bone)
	add(jaw, fangs({ { -1.25, 0.32 }, { -0.88, 0.36 }, { -0.5, 0.26 }, { 0.68, 0.36 }, { 1.03, 0.34 }, { 1.36, 0.24 } }, lipLow, 1), bone)
	for s = -1, 1, 2 do
		add(head, eye(function(x, y) return snout(x, y) end, s, 0.34, 0.9, 0.14, 0.36, 0.09, 0.035), bone)
	end
	-- horns along the brow; under a cap only the little ones show, poking out below its band
	local HORNS = pal.main and { { -0.62, 0.16, 0.08 }, { -0.12, 0.2, 0.09 }, { 0.5, 0.16, 0.08 } } or { { -0.72, 0.52, 0.13 }, { -0.34, 0.26, 0.08 }, { 0.02, 0.56, 0.13 }, { 0.36, 0.26, 0.08 }, { 0.78, 0.5, 0.13 } }
	for _, h in HORNS do
		local at = snout(h[1], crown(h[1]) - (pal.main and 0.3 or 0.12)) + V(0, 0, pal.main and 0.02 or 0.25)
		local p, r = curve(6, function(t) return at + V(h[1] * 0.14 * t, h[2] * (t - 0.15), pal.main and -0.12 * t or 0.12 * t * t), t == 1 and 0 or h[3] * (1 - t) end)
		add(head, Sculpt.shape():tube(p, r, 10), { color = HORN, ink = 0 })
	end
	if pal.main then jesterCap(group, add, head, pal, CF(BH + V(0, 0.72, -0.08)) * A(-0.12, 0, 0) * CF(0, -2.96 * 0.86, 0.24 * 0.86), 0.86) end

	-- the tongue: out over the lower lip and down, forked at the end
	local z = snout(0.1, -0.7).Z - BH.Z
	local function lick(name, parent, ctrl, tips)
		for _, c in ctrl do c[1], c[2], c[3] = c[1] + BH.X, c[2] + BH.Y, c[3] + BH.Z end
		local p, r = spline(ctrl, 18)
		local g = group(name, CF(p[1]), parent)
		local shape = Sculpt.shape():tube(p, r, 14, 0.32)
		for _, t in tips do
			local tp, tr = spline(t, 10)
			for i in tp do tp[i] += BH end
			shape:merge(Sculpt.shape():tube(tp, tr, 10, 0.4))
		end
		add(g, shape, { color = TONGUE, ink = 0 })
	end
	lick("tongue1", "jaw", { { 0.1, -0.5, z + 0.9, 0.26 }, { 0.1, -0.42, z + 0.3, 0.34 }, { 0.12, -0.46, z - 0.14, 0.37 }, { 0.14, -0.8, z - 0.34, 0.36 }, { 0.15, -1.1, z - 0.34, 0.33 }, { 0.15, -1.22, z - 0.34, 0 } }, {})
	lick("tongue2", "tongue1", { { 0.15, -0.9, z - 0.34, 0.24 }, { 0.15, -1.1, z - 0.34, 0.33 }, { 0.16, -1.35, z - 0.32, 0.33 }, { 0.17, -1.62, z - 0.3, 0.31 } }, {
		{ { 0.03, -1.5, z - 0.31, 0.17 }, { 0.0, -1.75, z - 0.29, 0.15 }, { -0.04, -2.05, z - 0.27, 0 } },
		{ { 0.31, -1.5, z - 0.31, 0.17 }, { 0.35, -1.75, z - 0.29, 0.15 }, { 0.41, -2.12, z - 0.27, 0 } },
	})

	-- the tail, in three links
	local tp, tr = spline(TAIL, 45)
	local cut = { 1, 14, 28, 46 }
	for i = 1, 3 do
		add(group("tail" .. i, CF(tp[cut[i]]), i == 1 and "hips" or "tail" .. (i - 1)), link(tp, tr, cut[i], cut[i + 1], i > 1, i < 3, 18, 0), tar)
	end

	-- six legs, bowed out and round to splayed claws
	for pair, lz in LEGS do
		for s = -1, 1, 2 do
			local leg = group("leg" .. pair .. (s < 0 and "L" or "R"), CF(s * 0.72, 2.4, lz), pair == "B" and "hips" or "torso")
			local kick = pair == "F" and -0.25 or pair == "B" and 0.3 or 0.05
			local p, r = spline({ { s * 0.5, 2.35, lz, 0.38 }, { s * 1.15, 2.45, lz, 0.38 }, { s * 1.76, 2.05, lz + kick, 0.28 }, { s * 1.86, 1.25, lz + kick * 1.3, 0.2 }, { s * 1.6, 0.6, lz + kick, 0.16 }, { s * 1.66, 0.2, lz + kick * 0.7 - 0.05, 0.19 } }, 22)
			add(leg, Sculpt.shape():tube(p, r, 14), tar)
			local ankle = p[#p]
			for _, t in { { -0.75, 0.85 }, { -0.12, 1.0 }, { 0.5, 0.92 }, { 2.5, 0.6 } } do -- turned out from dead ahead, length; the last points back
				local dir = A(0, -s * (t[1] + 0.35), 0) * V(0, 0, -1)
				local cp, cr = curve(8, function(q) return ankle + dir * (t[2] * q) + V(0, 0.1 * math.sin(math.pi * q) - 0.16 * q, 0), q == 1 and 0 or 0.16 * (1 - q ^ 1.6) end)
				add(leg, Sculpt.shape():tube(cp, cr, 8), tar)
			end
			if pal.jumper and pair ~= "B" then -- a rolled leghole
				local cuff = {}
				for i = 0, 6 do cuff[i + 1] = { cf = CF(s * (0.86 + i * 0.045), 2.42, lz) * A(0, math.pi / 2, 0), rx = 0.44 + 0.13 * math.sin(math.pi * i / 6), ry = 0.44 + 0.13 * math.sin(math.pi * i / 6) } end
				add(chest, Sculpt.shape():loft(cuff, 20), { color = pal.jumper[2], ink = 0.05, inkColor = pal.rim })
			end
		end
	end
	return groups, V(4.4, 5.4, 10)
end

------------------------------------------------------------------ assembly
local KINDS = { imp = { parts = impParts, looks = U.IMPS }, ogre = { parts = ogreParts, looks = U.OGRES }, basilisk = { parts = basiliskParts, looks = U.BASILISKS } }

local function assemble(kind, groups, size)
	local model = Instance.new("Model")
	model.Name = kind
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", size, 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.Parent = model
	model.PrimaryPart = root
	for _, g in groups do
		local built = Sculpt.build(g.shapes)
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
	return model
end

local templates = {}
--[[ A new copy of an underling: kind ("imp", "ogre", "basilisk"), variant (any whole number from 1; picks which drawn one it
copies: imp 1 is the red one on the couch, ogre 1 is John's crude ogre). Root sits at the feet. ]]
function U.new(kind, variant)
	local k = KINDS[kind]
	variant = ((variant or 1) - 1) % #k.looks + 1
	local key = kind .. ":" .. variant
	if not templates[key] then
		local pal = k.looks[variant]
		templates[key] = assemble(kind, k.parts(pal))
		templates[key]:SetAttribute("Flip", pal.flip or 1)
	end
	local copy = templates[key]:Clone()
	U.animate(copy)
	return copy
end

------------------------------------------------------------------ motion
--[[ Every copy is posed each frame by its kind's pose function, through its Motor6Ds. Move the Root (CFrame it; it
is anchored) and the walk follows its speed. U.attack / U.hurt / U.die play those moves once.
Forearms, fists and cap points hang on springs: they follow their parent late and overshoot, which is what makes the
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

-- The jester cap's points, for a head tilted hx, hz: each lags and sags on its own spring. droop: + as the head rises.
local function capSprings(r, P, dt, hx, hz, droop)
	P.cap1 = A(spring(r, "c1x", hx * 0.4, dt, 70, 4) - hx, 0, spring(r, "c1z", hz * 0.4 + droop, dt, 70, 4) - hz)
	P.cap3 = A(spring(r, "c3x", hx * 0.4, dt, 70, 4) - hx, 0, spring(r, "c3z", hz * 0.4 - droop, dt, 70, 4) - hz)
	P.cap2 = A(spring(r, "c2x", hx * 0.4 + droop, dt, 60, 3.5) - hx, 0, spring(r, "c2z", hz * 0.4, dt, 60, 3.5) - hz)
	-- the big swoop: heavier, so slower and with less give; it droops towards the side it hangs over
	P.cap4 = A(spring(r, "c4x", hx * 0.7, dt, 55, 4.5) - hx, 0, spring(r, "c4z", hz * 0.7 - r.flip * droop * 0.5, dt, 55, 4.5) - hz)
end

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
	capSprings(r, P, dt, hx, hz, droop)
	return body, P
end
--[[ OGRE: enormous and slow; everything it does has weight. Its feet stay planted: the body tips at the hips, not the
heels. Idle: heaving breaths, fists hanging. Walk: a stomp, all its weight dropping onto each boot. Attack: hauls both
fists overhead for the windup, slams them into the ground, and is stuck bent over them for a moment. Hurt: barely
notices; the head jerks. Death: totters, then goes over backwards like a felled tree, and bounces once. ]]
local function ogrePose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 8, 1)
	r.phase += dt * (1.2 + r.speed * 0.5)
	local s, c, idle = math.sin(r.phase), math.cos(r.phase), 1 - go
	local breath = math.sin(t * 1.5 + r.seed)

	-- each step lifts slowly and drops hard
	local lift = (math.abs(c) ^ 0.6) * 0.35 * go
	local lean, twist, rock = -0.1 * go + breath * 0.025 * idle, s * 0.12 * go, s * 0.1 * go + math.sin(t * 0.6 + r.seed) * 0.02 * idle
	local arm = { L = -s * 0.4 * go + breath * 0.05 * idle, R = s * 0.4 * go + breath * 0.05 * idle }
	local armOut = 0.05 * go + (breath * 0.5 + 0.5) * 0.05 * idle
	local leg = { L = s * 0.5 * go, R = -s * 0.5 * go }
	local headX, headY, headZ = -breath * 0.03 * idle + 0.06 * go, math.sin(t * 0.4 + r.seed) * 0.22 * idle, -rock * 0.6
	local body = CF(0, lift, 0)

	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local up, w, bend, dip = 0, 1, 0, 0
		if k < W then
			local e = ease(k / W)
			up, bend = 1.9 * e, 0.22 * e
			headX = 0.12 * e
		elseif k < W + 0.14 then
			local e = ((k - W) / 0.14) ^ 2
			up, bend, dip = 1.9 - 1.26 * e, 0.22 - 1.17 * e, -0.7 * e -- the fists land on the ground a good stride in front
			headX = 0.12 + 0.6 * e -- eyes up at whatever it's hitting
		elseif k < W + 1 then
			w = 1 - ease((k - W - 0.45) / 0.55)
			up, bend, dip, headX = 0.64 * w, -0.95 * w, -0.7 * w, 0.72 * w
		else
			r.atkT, w = nil, 0
		end
		lean, twist, rock = lean * (1 - w) + bend, twist * (1 - w), rock * (1 - w)
		arm.L, arm.R = arm.L * (1 - w) + up, arm.R * (1 - w) + up
		armOut -= 0.1 * math.max(up - 0.64, 0)
		body = CF(0, lift * (1 - w), 0)
		lift = dip -- the hips sink into the slam while the boots stay down
	else
		lift = 0
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.35
		if k < 1 then
			local h = k < 0.15 and k / 0.15 or (1 - (k - 0.15) / 0.85) ^ 2
			lean, headX, headY, armOut = lean + 0.13 * h, headX + 0.28 * h, headY + 0.3 * h, armOut + 0.12 * h
		else
			r.hurtT = nil
		end
	end
	if r.dieT then
		local k = t - r.dieT
		local sway = math.sin(math.min(k / 0.5, 1) * math.pi) * (1 - math.min(k / 0.5, 1) * 0.3)
		local f = math.clamp((k - 0.4) / 0.65, 0, 1) ^ 2.2 -- slow to go, then all at once
		local b = math.clamp((k - 1.05) / 0.35, 0, 1)
		local fall = 1.52 * f - 0.09 * math.sin(b * math.pi)
		body = CF(0, 1.02 * f, 1.2) * A(fall, 0, 0) * CF(0, 0, -1.2) -- over its own heels
		lean, twist, rock = -0.18 * sway, 0, 0.08 * sway
		arm.L, arm.R, armOut = 0.7 * sway + 0.1 * f, 0.5 * sway + 0.25 * f, 0.5 * f + 0.2 * sway
		leg.L, leg.R = 0.22 * f, 0.08 * f
		headX, headY, headZ, lift = 0.25 * f - 0.2 * sway, 0.35 * f, 0, 0
	end

	P.torso = CF(0, lift, 0) * A(lean, twist, rock)
	P.head = A(headX, headY, headZ)
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		P["leg" .. L] = A(leg[L], 0, 0)
		P["arm" .. L] = A(arm[L], 0, side * armOut)
		-- the fist drags a little behind the arm: heavy, not floppy
		local wx = arm[L] + lean
		P["fist" .. L] = A(math.clamp(spring(r, "fx" .. L, wx, dt, 160, 16) - wx, -0.5, 0.5), 0, 0)
	end
	-- the cap's points bend with the bells' weight and swing back
	local hx, hz = lean + headX + (r.dieT and 0 or body.Position.Y * 0.4), rock + headZ
	for i, n in { "capL", "capM", "capR" } do
		P[n] = A(spring(r, n .. "x", hx * 0.5, dt, 50 + i * 6, 3.5) - hx, 0, spring(r, n .. "z", hz * 0.5, dt, 50 + i * 6, 3.5) - hz)
	end
	return body, P
end
--[[ BASILISK: a scuttling, slithering lizard. Idle: head weaving low, tongue lolling and flicking, tail curling lazily.
Walk: three legs down, three swinging (as six-legged things go), the body bending in an S and the tail snaking after it.
Attack: rears up on its back legs with its mouth opening wide, then whips the head down and forward to spit, and snaps
shut. Hurt: flinches back, head thrown aside, mouth open. Death: rolls over onto its back, legs curling in, and twitches. ]]
local TRIPOD = { legFL = 1, legMR = 1, legBL = 1, legFR = -1, legML = -1, legBR = -1 }
local function basiliskPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 9, 1)
	r.phase += dt * (1.5 + r.speed * 0.95)
	local s, idle = math.sin(r.phase), 1 - go
	local slow = t * 1.1 + r.seed

	local chestX, chestY, hipY = math.sin(t * 2 + r.seed) * 0.015 * idle, s * 0.13 * go + math.sin(slow) * 0.05 * idle, -s * 0.13 * go
	local headX, headY, headZ = math.sin(slow * 1.3) * 0.06 * idle, -chestY * 1.2 + math.sin(slow * 0.6) * 0.3 * idle, math.sin(slow * 0.8) * 0.12 * idle - s * 0.05 * go
	local gape = (math.sin(t * 2 + r.seed) * 0.5 + 0.5) * 0.03 + 0.05 * go
	local tailX, tailY = 0, math.sin(t * 1.3 + r.seed) * 0.16 * idle - s * 0.3 * go
	local fwd, bob = 0, math.abs(math.cos(r.phase)) * 0.09 * go
	local rear, curl = 0, 0 -- rear: how far the front end is off the ground; curl: legs folding in, in death

	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		if k < W then
			local e = ease(k / W)
			rear, chestX, headX, gape, fwd = e, 0.58 * e, -0.2 * e, 0.12 + 0.75 * e ^ 2, 0.35 * e
		elseif k < W + 0.12 then
			local e = (k - W) / 0.12
			rear, chestX, headX, gape, fwd = 1 - e, 0.58 - 0.66 * e, -0.2 + 0.4 * e, 0.87 + 0.15 * e, 0.35 - 1.1 * e
		elseif k < W + 0.65 then
			local w = 1 - ease((k - W - 0.25) / 0.4)
			chestX, headX, fwd = -0.08 * w, 0.2 * w, -0.75 * w
			gape = 1.02 * (1 - math.clamp((k - W - 0.3) / 0.08, 0, 1)) -- holds, then snaps shut
		else
			r.atkT = nil
		end
		chestY, headY, headZ = chestY * 0.3, headY * 0.2, headZ * 0.3
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.4
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			fwd, chestX, headX, headY, headZ, gape = fwd + 0.6 * h, chestX + 0.12 * h, headX + 0.3 * h, headY + 0.35 * h, headZ + 0.35 * h, gape + 0.45 * h
			tailX -= 0.3 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, bob, fwd)
	if r.dieT then
		local k = t - r.dieT
		local e = ease(k / 0.6)
		local twitch = math.max(0, 1 - k / 1.6) * math.sin(k * 34) * 0.12 * (k > 0.6 and 1 or 0)
		curl = e
		body = CF(0, 2.6 + math.sin(math.min(k / 0.6, 1) * math.pi) * 1.4 - 1.2 * e, 0) * A(0, 0, 2.9 * e) * CF(0, -2.6, 0)
		chestX, chestY, hipY = -0.05 * e, 0.12 * e + twitch * 0.3, 0.1 * e
		headX, headY, headZ, gape = 0.3 * e, 0.2 * e, 0.15 * e, 0.4 * e
		if r.flip < 0 then headX, headZ, gape = -0.15 * e, -2.75 * e, 0.2 * e end -- the capped one lands on its chin: upside down, its hat would be in the floor
		tailX, tailY = 0.35 * e, 0.2 * e
		curl += twitch
	end

	P.torso, P.hips = A(chestX, chestY, 0), A(0, hipY, 0)
	P.head = A(headX, headY, headZ)
	P.jaw = A(-gape, 0, 0)
	for name, side in TRIPOD do
		local out = name:sub(-1) == "L" and -1 or 1
		local a = s * side
		local up = math.max(0, math.cos(r.phase) * side) -- off the ground while it swings forward
		local x, z = a * 0.42 * go, up * 0.3 * go
		if name:sub(4, 4) == "F" then x, z = x - 0.5 * rear, z + 0.25 * rear end -- forelegs dangle and spread
		P[name] = A(x * (1 - curl), 0, out * (z * (1 - curl) - 0.55 * curl))
	end
	-- the tongue hangs straight down whatever the jaw does, and swings
	local down = -(chestX + headX - gape) * (1 - math.clamp(curl, 0, 1))
	local flick = math.max(0, math.sin(t * 0.9 + r.seed) - 0.9) * 10 * math.sin(t * 30) * 0.12 * idle
	P.tongue1 = A(spring(r, "t1x", down * 0.5 + flick, dt, 90, 6), 0, spring(r, "t1z", -(headZ + headY * 0.4), dt, 60, 4))
	P.tongue2 = A(spring(r, "t2x", down * 0.5 - flick, dt, 70, 5), 0, spring(r, "t2z", -(headZ + headY * 0.6), dt, 45, 3))
	for i = 1, 3 do -- each link follows the one before, late: a wave runs down it
		P["tail" .. i] = A(tailX * (i == 3 and 1.6 or 1), spring(r, "ty" .. i, tailY * (0.8 + i * 0.3), dt, 70 - i * 15, 6), 0)
	end
	if r.flip < 0 then -- only the capped one is flipped
		r.lastBob = r.lastBob or bob
		local droop = math.clamp((bob - r.lastBob) / math.max(dt, 1 / 240) * 0.12, -0.5, 0.5)
		r.lastBob = bob
		capSprings(r, P, dt, chestX + headX, headZ, droop)
	end
	return body, P
end
local POSES = { imp = impPose, ogre = ogrePose, basilisk = basiliskPose }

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
