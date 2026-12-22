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
  the harlequin's cap and a bib of coloured bands. They breathe fire.

  LICH (act4_01763 has two caulk liches full length, John's session): tall, stooped and grey as putty, twice a kid's height.
  White horns out of the sides of the skull with a black band at the root, black holes for eyes, a fat coloured ring round the
  neck with pleats inside it and a cowl that points out behind, a bib of torn stripes with a yoke dripping square drops
  over it, mantis arms with hands hanging off the wrists, bowed legs, flat three-toed feet. One has a beak, a tuft and a
  long tail; the other a bare skull with only its top teeth, and wings in ribbons.

  JACK NOIR (act4_01951_1 and act5act2_02882 his face, 02884 and 02893 full length, 02891 and 02892 the fight with Bro): the
  black carapacian under everything the kids prototyped before Bec. The harlequin's cap and motley, burnt black and
  torn to rags, with a spade on what is left; the crow's wings; the princess's tentacles; one arm, a stump and a scar
  over one eye from the harlequin's; stick legs; the Queen's crown and ring; a long sword. Lines are grey and white on black. ]]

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

------------------------------------------------------------------ shared by the lich and Jack Noir
local SHADE = V(0, -1, 0) -- PAPER's opposite, for dark flat things (eye holes, wings): it never catches the sun
-- A closed ring of tube round cf's Z axis, R across to the middle of the tube, r thick; cols alternate along it.
local function hoop(cf, R, r, m, cols)
	local p, w, c = {}, {}, {}
	for i = 0, m + 1 do -- one past the start, so its two ends sit inside each other
		local a = math.pi / 2 + i / m * TAU
		p[i + 1], w[i + 1], c[i + 1] = cf * V(math.cos(a) * R, math.sin(a) * R, 0), r, cols and cols[math.floor(i / 2) % #cols + 1] or false
	end
	return Sculpt.shape():tube(p, w, 12, 1, cols and c)
end
-- A flat oval lying on a surface: surf(p, q, out) is the point p across and q up from its middle, out studs clear.
local function decal(surf, rp, rq, out)
	local core = CF(surf(0, 0, -0.3))
	local rings = { { cf = CF(surf(0, 0, out)), rx = 0, ry = 0 } }
	for k = 1, 3 do
		local pts = {}
		for j = 0, 19 do local a = j / 20 * TAU pts[j + 1] = surf(math.cos(a) * rp * k / 3, math.sin(a) * rq * k / 3, out) end
		rings[k + 1] = { cf = core, pts = pts }
	end
	return Sculpt.shape():loft(rings, 20)
end
-- A thin sheet, a wing: at(t) gives its front edge and its trailing edge, t from 0 at the body to 1 at the tip.
local function sail(n, at, thick)
	local rings = {}
	for i = 0, n do
		local a, b = at(i / n)
		local before, after = at(math.max(i - 1, 0) / n), at(math.min(i + 1, n) / n)
		local N = (b - a):Cross(after - before).Unit * thick
		local function q(k, w) return a:Lerp(b, k) + N * w end
		rings[i + 1] = { cf = CF((a + b) / 2), pts = { a, q(0.3, 1), q(0.7, 0.6), b, q(0.7, -0.6), q(0.3, -1) } }
	end
	return Sculpt.shape():loft(rings, 6)
end
local function tubeOf(ctrl, n, sides, flat) -- a limb straight from control points
	local p, r = spline(ctrl, n)
	return Sculpt.shape():tube(p, r, sides, flat)
end

------------------------------------------------------------------ LICH
-- The two caulk liches in the tomb: 1 has the beak and the long tail, 2 the bare skull and the ragged wings.
U.LICHES = {
	{ beak = true, ring = two("F40C0C", "F40C0C"), pleat = two("CF23E8", "E45CF6"), top = rgb("29A01C"), cloth = two("F39710", "FFB400") },
	{ ring = two("37BB28", "24921A"), pleat = two("F552D8", "FBA0F0"), top = rgb("D520EB"), cloth = two("F40C0C", "FF5500") },
}
local CAULK, LIMB, WING = rgb("ACACAC"), rgb("C0C0C0"), rgb("989898")
local LBODY_D, LBOXY = 0.86, 2.3
local LBODY = { { 2.1, 0 }, { 2.12, 0.8 }, { 2.25, 1.2 }, { 2.6, 1.45 }, { 3.3, 1.5 }, { 4.2, 1.4 }, { 5.2, 1.28 }, { 6.0, 1.2 }, { 6.7, 1.0 }, { 7.2, 0.65 }, { 7.4, 0 } }
local function stoop(y) return 0.35 - 0.1 * math.max(0, y - 3.6) ^ 1.7 end -- round-shouldered: the top hangs forward
local LH = V(0, 7.7, -1.5) -- the middle of the head
-- Each head is one tube from the back of the skull to the tip of the face: { x, y, z, radius } from LH.
local BEAK = { { 0, 0.25, 1.15, 0 }, { 0, 0.25, 0.95, 0.62 }, { 0, 0.22, 0.45, 1.02 }, { 0, 0.12, -0.1, 1.16 }, { 0, -0.05, -0.65, 1.02 }, { 0, -0.25, -1.05, 0.72 }, { 0, -0.42, -1.4, 0.5 }, { 0, -0.6, -2.0, 0.28 }, { 0, -0.75, -2.8, 0 } }
local SKULL = { { 0, 0.4, 1.12, 0 }, { 0, 0.4, 0.92, 0.62 }, { 0, 0.4, 0.4, 1.04 }, { 0, 0.25, -0.15, 1.18 }, { 0, -0.1, -0.65, 1.06 }, { 0, -0.6, -0.95, 0.76 }, { 0, -1.05, -1.12, 0.5 }, { 0, -1.45, -1.2, 0.46 }, { 0, -1.52, -1.21, 0 } }

local function lichParts(pal)
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local function plain(c) return { color = c, ink = 0.05, inkColor = Sculpt.darker(c, 0.6) } end
	local hide, limb, bone = plain(CAULK), plain(LIMB), { color = WHITE, ink = 0.03, inkColor = rgb("5C5C62") }
	local dark = { color = BLACK, ink = 0, facing = SHADE }

	-- the body: a stooped pear
	local torso = group("torso", CF(0, 2.6, 0.35))
	local rings = {}
	for _, h in LBODY do
		table.insert(rings, { cf = CF(0, h[1], stoop(h[1])) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2] * LBODY_D, prof = function(a) return boxy(a, LBOXY) end })
	end
	add(torso, Sculpt.shape():loft(rings, 40), hide)
	-- the bib: striped rags with a torn hem, and over them a yoke that drips
	local RAGS = { { 0, 1 }, { 15, 0.84 }, { 35, 1 }, { 50, 0.86 }, { 75, 1 }, { 95, 0.82 }, { 120, 0.98 }, { 140, 0.84 }, { 165, 1 }, { 180, 0.88 } }
	add(torso, drape(LBODY, LBODY_D, stoop, LBOXY, RAGS, 7.3, 3.0, 0.06, 72, 14):paint(function(c)
		return pal.cloth[math.floor((math.deg(math.atan2((c.Z - stoop(c.Y)) / LBODY_D, c.X)) + 370) / 25) % 2 + 1]
	end), { color = pal.cloth[1], ink = 0.045, inkColor = ink(pal.cloth[1]) })
	local DRIP = { { 0, 0.72 }, { 10, 1 }, { 20, 0.66 }, { 30, 0.72 }, { 40, 0.96 }, { 50, 0.62 }, { 60, 0.8 }, { 70, 0.6 }, { 85, 1 }, { 95, 0.62 }, { 115, 0.92 }, { 130, 0.6 }, { 150, 1 }, { 165, 0.64 }, { 180, 0.86 } }
	add(torso, drape(LBODY, LBODY_D, stoop, LBOXY, DRIP, 7.35, 1.85, 0.11, 72, 12), { color = pal.top, ink = 0.03, inkColor = ink(pal.top) })
	for _, d in { { -52, 5.4, 0.13 }, { -28, 5.7, 0.1 }, { -5, 5.25, 0.13 }, { 22, 5.6, 0.12 }, { 47, 5.2, 0.12 }, { 72, 5.5, 0.1 }, { -80, 5.25, 0.12 }, { 110, 5.3, 0.13 }, { -125, 5.45, 0.12 }, { 160, 5.2, 0.12 } } do -- square drops off it
		local a = math.rad(d[1] - 90)
		local r = (lerpKeys(LBODY, d[2]) + 0.05) * boxy(a, LBOXY)
		local p = V(math.cos(a) * r, d[2], math.sin(a) * r * LBODY_D + stoop(d[2]))
		local cf = CFrame.lookAt(p, p + V(math.cos(a), 0, math.sin(a))) * A(0, 0, math.pi / 4)
		add(torso, Sculpt.shape():loft({ { cf = cf, rx = d[3], ry = d[3] }, { cf = cf * CF(0, 0, -0.05), rx = d[3], ry = d[3] } }, 4), { color = pal.top, ink = 0 })
	end

	-- the collar the head sits in: a fat ring, pleats inside it, a grey cowl behind that comes to a point at the back
	local neck = CF(LH + V(0, -0.35, 0.38)) * A(0.45, 0, 0)
	add(torso, hoop(neck, 1.24, 0.21, 40, pal.ring), { color = pal.ring[1], ink = 0.035, inkColor = ink(pal.ring[1]) })
	add(torso, Sculpt.shape():loft({ { cf = neck * CF(0, 0, 0.1), rx = 1.2, ry = 1.2 }, { cf = neck * CF(0, 0, -0.03), rx = 1.2, ry = 1.2 }, { cf = neck * CF(0, 0, -0.14), rx = 1.0, ry = 1.0 }, { cf = neck * CF(0, 0, -0.18), rx = 0, ry = 0 } }, 32):paint(function(c)
		local q = neck:PointToObjectSpace(c)
		return pal.pleat[math.floor((math.deg(math.atan2(q.Y, q.X)) + 360) / 22.5) % 2 + 1]
	end), { color = pal.pleat[1], ink = 0 })
	add(torso, Sculpt.shape():loft({ { cf = neck * CF(0, 0, 0.02), rx = 1.3, ry = 1.3 }, { cf = neck * CF(0, 0, 0.45), rx = 1.22, ry = 1.2 }, { cf = neck * CF(0, 0, 0.95), rx = 0.95, ry = 0.9 }, { cf = neck * CF(0, 0, 1.3), rx = 0, ry = 0 } }, 28), hide)
	add(torso, tubeOf({ { 0, 7.55, -0.95, 0.9 }, { 0, 7.95, -0.35, 0.72 }, { 0, 8.2, 0.4, 0.38 }, { 0, 8.35, 1.1, 0 } }, 14, 16, 0.4), hide)

	-- the head
	local head = group("head", CF(LH + V(0, -0.1, 0.55)), "torso")
	local path, rad = spline(pal.beak and BEAK or SKULL, 48)
	local skin, up = {}, V(0, 1, 0)
	for i, p in path do
		local d = (path[math.min(i + 1, #path)] - path[math.max(i - 1, 1)]).Unit
		local cf = CFrame.lookAt(LH + p, LH + p + d, up)
		up = cf.UpVector
		skin[i] = { cf = cf, rx = rad[i], ry = rad[i] * 0.94 }
	end
	add(head, Sculpt.shape():loft(skin, 32), hide)
	-- a point on the skull: u = how far along its path (the control points count 0 to 8), a = degrees round it, 90 on top
	local function at(u, a, out)
		local f = u * 6 + 1
		local i = math.min(math.floor(f), #skin - 1)
		local q, w, w2 = skin[i], skin[i + 1], f - i
		return q.cf:Lerp(w.cf, w2) * V(math.cos(math.rad(a)) * ((q.rx + (w.rx - q.rx) * w2) + out), math.sin(math.rad(a)) * ((q.ry + (w.ry - q.ry) * w2) + out), 0)
	end
	local function on(u, a) -- the surface round one spot, measured in studs
		local along, r = (at(u + 0.1, a, 0) - at(u - 0.1, a, 0)).Magnitude / 0.2, (at(u, a, 0) - at(u, a + 180, 0)).Magnitude / 2
		return function(p, q, out) return at(u + q / along, a + math.deg(p / r), out) end
	end
	for s = -1, 1, 2 do
		if pal.beak then
			add(head, decal(on(4.55, 90 - s * 56), 0.23, 0.28, 0.02), dark)
		else
			add(head, decal(on(4.75, 90 - s * 38), 0.32, 0.29, 0.02), dark)
			add(head, decal(on(6.05, 90 - s * 11), 0.055, 0.13, 0.02), dark)
		end
		-- the horns: out sideways, then up, white, with a black band where they leave the skull
		add(head, tubeOf({ { s * 0.7, LH.Y + 0.68, LH.Z + 0.1, 0.43 }, { s * 1.35, LH.Y + 0.78, LH.Z + 0.08, 0.43 }, { s * 1.9, LH.Y + 1.05, LH.Z + 0.05, 0.35 }, { s * 2.12, LH.Y + 1.6, LH.Z + 0.05, 0.2 }, { s * 2.02, LH.Y + 2.25, LH.Z + 0.08, 0 } }, 22, 16), bone)
		add(head, tubeOf({ { s * 0.7, LH.Y + 0.68, LH.Z + 0.1, 0.48 }, { s * 1.08, LH.Y + 0.75, LH.Z + 0.09, 0.49 } }, 4, 16), { color = BLACK, ink = 0 })
	end
	if pal.beak then -- a tuft at the back of the crown
		for _, h in { { 0.1, 0.9, 0.2, 0.75 }, { -0.28, 0.75, 0.35, 0.95 }, { 0.42, 0.7, 0.4, 0.65 } } do
			add(head, tubeOf({ { h[1], LH.Y + h[2], LH.Z + h[3], 0.3 }, { h[1] * 1.3, LH.Y + h[2] + 0.5 * h[4], LH.Z + h[3] + 0.12, 0.17 }, { h[1] * 1.7, LH.Y + h[2] + 0.95 * h[4], LH.Z + h[3] + 0.65, 0 } }, 10, 10, 0.7), hide)
		end
	else -- the top row of teeth and nothing under it
		for i = -2, 2 do
			local a, b = at(6.75, 90 + i * 26, -0.05), at(7, 90 + i * 26, -0.02)
			add(head, Sculpt.shape():tube({ a, b, b + V(0, -0.14, 0), b + V(0, -0.19, 0.02) }, { 0.06, 0.085, 0.08, 0.04 }, 10), { color = WHITE, ink = 0.03, inkColor = BLACK })
		end
	end

	--[[ Arms: skinny, held like a mantis's: straight down to a sharp elbow, back up again, the hand hanging off the wrist. ]]
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local arm = group("arm" .. L, CF(s * 1.12, 6.4, -0.35), "torso")
		add(arm, tubeOf({ { s * 1.05, 6.62, -0.36, 0.2 }, { s * 1.22, 6.4, -0.38, 0.31 }, { s * 1.5, 5.2, -0.25, 0.25 }, { s * 1.6, 4.05, 0, 0.23 }, { s * 1.66, 3.62, 0.12, 0 } }, 20, 14), limb)
		local fore = group("fore" .. L, CF(s * 1.6, 4.05, 0), "arm" .. L)
		add(fore, tubeOf({ { s * 1.62, 3.85, 0.08, 0 }, { s * 1.6, 4.05, 0, 0.21 }, { s * 1.4, 4.9, -0.75, 0.21 }, { s * 1.12, 5.8, -1.6, 0.18 }, { s * 1.08, 5.94, -1.72, 0 } }, 18, 14), limb)
		local hand = group("hand" .. L, CF(s * 1.12, 5.8, -1.6), "fore" .. L)
		add(hand, tubeOf({ { s * 1.13, 5.72, -1.52, 0.1 }, { s * 1.1, 5.86, -1.72, 0.21 }, { s * 1.05, 5.82, -2.02, 0.27 }, { s * 1.02, 5.6, -2.24, 0.24 }, { s * 1.02, 5.44, -2.3, 0 } }, 14, 14, 0.8), limb)
		for f = -1, 1 do
			add(hand, tubeOf({ { s * 1.02 + f * 0.17, 5.68, -2.16, 0.13 }, { s * 1.02 + f * 0.24, 5.36, -2.36, 0.11 }, { s * 1.02 + f * 0.27, 4.92 + math.abs(f) * 0.08, -2.34, 0 } }, 10, 10), limb)
		end
	end

	-- legs: thin and bowed, on big flat feet with three sharp toes
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local leg = group("leg" .. L, CF(s * 0.75, 2.5, 0.3))
		add(leg, tubeOf({ { s * 0.68, 2.75, 0.3, 0.4 }, { s * 1.08, 2.0, 0.08, 0.32 }, { s * 1.3, 1.25, -0.1, 0.25 }, { s * 1.3, 1.02, -0.1, 0 } }, 14, 14), hide)
		local shin = group("shin" .. L, CF(s * 1.3, 1.25, -0.1), "leg" .. L)
		add(shin, tubeOf({ { s * 1.3, 1.48, -0.1, 0 }, { s * 1.3, 1.25, -0.1, 0.24 }, { s * 1.24, 0.7, 0.12, 0.2 }, { s * 1.24, 0.16, 0.2, 0.24 } }, 12, 14), hide)
		for f = -1, 1 do
			local a = s * 0.25 + f * 0.42
			local d = V(math.sin(a), 0, -math.cos(a))
			local o = V(s * 1.24, 0.2, 0.25)
			local q, e = o + d * 0.75, o + d * (1.45 - math.abs(f) * 0.12)
			add(shin, tubeOf({ { o.X, 0.2, o.Z, 0.3 }, { q.X, 0.15, q.Z, 0.24 }, { e.X, 0.06, e.Z, 0 } }, 10, 10, 0.5), hide)
		end
	end

	if pal.beak then -- a tail longer than it is tall, curling round and over
		local tp, tr = spline({ { 0, 2.9, 1.3, 0.46 }, { -0.5, 2.45, 2.3, 0.39 }, { -1.9, 2.55, 2.6, 0.34 }, { -3.3, 3.5, 2.2, 0.3 }, { -4.4, 4.8, 1.5, 0.25 }, { -5.3, 5.2, 0.8, 0.17 }, { -5.7, 4.75, 0.45, 0.1 }, { -5.6, 4.1, 0.3, 0 } }, 60)
		local cut = { 1, 16, 31, 46, 61 }
		for i = 1, 4 do add(group("tail" .. i, CF(tp[cut[i]]), i == 1 and "torso" or "tail" .. (i - 1)), link(tp, tr, cut[i], cut[i + 1], i > 1, i < 4, 16, 0), hide) end
	else -- wings, torn to ribbons along the bottom
		local TORN = { { 0, 1.1 }, { 0.08, 2.5 }, { 0.14, 1.6 }, { 0.22, 3.7 }, { 0.28, 2.2 }, { 0.36, 5.0 }, { 0.44, 2.7 }, { 0.54, 5.5 }, { 0.62, 2.8 }, { 0.72, 4.7 }, { 0.8, 2.0 }, { 0.9, 3.2 }, { 0.94, 1.2 }, { 1, 0.15 } }
		for s = -1, 1, 2 do
			local ctrl = { { s * 0.45, 6.2, 0.75, 0.26 }, { s * 1.6, 8.5, 1.7, 0.25 }, { s * 2.9, 10.3, 2.1, 0.25 }, { s * 4.3, 10.4, 2.4, 0.22 }, { s * 5.3, 9.3, 2.6, 0 } }
			local edge, er = spline(ctrl, 50)
			local wing = group(s < 0 and "wingL" or "wingR", CF(s * 0.5, 6.3, 0.8), "torso")
			add(wing, sail(50, function(t)
				local a = edge[math.floor(t * 50 + 0.5) + 1]
				return a, a + V(s * 0.12, -1, 0.05) * lerpKeys(TORN, t)
			end, 0.05), { color = WING, ink = 0.035, inkColor = rgb("5A5A5E"), facing = SHADE })
			add(wing, Sculpt.shape():tube(edge, er, 12), plain(CAULK))
		end
	end
	return groups, V(3.4, 9, 3.4)
end

------------------------------------------------------------------ JACK NOIR
--[[ One Jack only: the kids' own, from the day he put the Queen's ring on (act 4) until Bec's powers reach him (no dog's
ears or snout here, and no green fire). ]]
U.JACKS = { { flip = -1 } }
local JZ, JHEAD_D = -0.34, 0.92 -- the head hangs a little in front of the body
local JHEAD = { { 6.48, 0 }, { 6.5, 0.12 }, { 6.6, 0.28 }, { 6.82, 0.5 }, { 7.1, 0.69 }, { 7.45, 0.83 }, { 7.85, 0.91 }, { 8.3, 0.94 }, { 8.45, 0.8 }, { 8.5, 0 } }
local JBODY_D, JBOXY = 0.62, 2.8
local JBODY = { { 3.55, 0 }, { 3.56, 0.85 }, { 3.63, 1.1 }, { 3.9, 1.12 }, { 4.8, 0.98 }, { 5.8, 0.82 }, { 6.4, 0.72 }, { 6.75, 0.5 }, { 6.95, 0 } }
local RED, ORANGE, AMBER, BLOOD = rgb("FA0A10"), rgb("FF5500"), rgb("F3980C"), rgb("C00800")
local FEATHER, DOWN = rgb("161618"), rgb("242428")

local function jackParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local shell = { color = BLACK, ink = 0.05 }
	local chalk = { color = WHITE, ink = 0, facing = PAPER }

	-- the body: a long coat of black shell, narrow at the shoulders, square at the hem
	local torso = group("torso", CF(0, 4.3, 0))
	add(torso, lathe(JBODY, JBODY_D, 36, 0, JBOXY), shell)
	local function flat() return 0 end
	--[[ What the ring left of the harlequin's motley: red and orange rags over his right shoulder (the viewer's left), amber
	over the other with a spade on it, all of it in shreds. ]]
	local UNDER = { { 0, 1 }, { 10, 0.8 }, { 20, 0.94 }, { 30, 0.72 }, { 45, 0.86 }, { 60, 0.6 }, { 80, 0.78 }, { 100, 0.55 }, { 125, 0.8 }, { 145, 0.6 }, { 165, 0.85 }, { 180, 0.65 } }
	add(torso, drape(JBODY, JBODY_D, flat, JBOXY, UNDER, 6.9, 1.95, 0.05, 72, 14), { color = AMBER, ink = 0.03, inkColor = ink(AMBER) })
	local RAGS = { { 0, 0.66 }, { 10, 0.95 }, { 25, 0.7 }, { 40, 1 }, { 55, 0.72 }, { 70, 0.95 }, { 90, 0.62 }, { 105, 0.88 }, { 125, 0.6 }, { 145, 0.95 }, { 165, 0.66 }, { 180, 0.9 } }
	add(torso, drape(JBODY, JBODY_D, flat, JBOXY, RAGS, 6.92, 1.55, 0.1, 72, 15):paint(function(c)
		local a = math.deg(math.atan2(c.X, -c.Z / JBODY_D)) -- 0 dead front, + towards the viewer's left
		if a < -10 and a > -150 then return AMBER end
		if math.floor((a + 360) / 5) % 7 == 0 and c.Y < 6.5 then return BLOOD end -- the folds
		return math.floor((6.92 - c.Y) / (1.55 * lerpKeys(RAGS, math.abs(a))) * 5) % 2 == 0 and RED or ORANGE
	end), { color = RED, ink = 0.03, inkColor = ink(RED) })
	for _, q in { { 0.62, 6.62, 1.32, 6.8, 1.75, 6.62, RED }, { 0.7, 6.4, 1.3, 6.42, 1.62, 6.12, RED }, { -0.6, 6.62, -1.15, 6.85, -1.5, 6.78, AMBER } } do -- shreds standing off the shoulders
		add(torso, tubeOf({ { q[1], q[2], -0.1, 0.24 }, { q[3], q[4], -0.12, 0.16 }, { q[5], q[6], -0.16, 0 } }, 10, 8, 0.4), { color = q[7], ink = 0.03, inkColor = ink(q[7]) })
	end
	local function chest(x, y) -- the front of the rags at (x, y)
		local R = lerpKeys(JBODY, y) + 0.1
		return -JBODY_D * R * math.max(0, 1 - (math.abs(x) / R) ^ JBOXY) ^ (1 / JBOXY)
	end
	local SPADE = { { 0.3, 0 }, { 0.2, 0.05 }, { 0.08, 0.14 }, { -0.04, 0.23 }, { -0.12, 0.22 }, { -0.17, 0.13 }, { -0.18, 0.04 }, { -0.26, 0.05 }, { -0.33, 0.13 }, { -0.34, 0 } } -- height, half width
	local rows = {}
	for i, h in SPADE do
		local x, y = -0.36, 5.83 + h[1]
		if h[2] == 0 then rows[i] = { cf = CF(x, y, chest(x, y) - 0.03), rx = 0, ry = 0 }
		else rows[i] = { cf = CF(x, y, chest(x, y)), pts = { V(x + h[2], y, chest(x + h[2], y) - 0.03), V(x, y, chest(x, y) - 0.05), V(x - h[2], y, chest(x - h[2], y) - 0.03), V(x, y, chest(x, y) + 0.05) } } end
	end
	add(torso, Sculpt.shape():loft(rows, 4), { color = BLACK, ink = 0, facing = SHADE })
	add(torso, hoop(CF(0, 6.9, -0.24) * A(0.55, 0, 0), 0.68, 0.14, 44, two("FF6CE6", "FFB0F6")), { color = rgb("FF6CE6"), ink = 0.03, inkColor = rgb("B83CA4") }) -- the harlequin's ribbed collar
	add(torso, tubeOf({ { -0.6, 6.5, 0, 0.2 }, { -1.05, 6.42, -0.02, 0.21 }, { -1.5, 6.2, -0.04, 0.22 }, { -1.56, 6.17, -0.04, 0 } }, 12, 14), shell) -- all there is of his left arm
	-- two long tatters that blow about behind the amber shoulder
	local rag = group("rag", CF(-0.55, 6.5, 0.2), "torso")
	for _, q in { { 6.55, 1.2, 6.7, 1.9, 6.35 }, { 6.3, 1.1, 6.2, 1.6, 5.75 } } do
		add(rag, tubeOf({ { -0.45, q[1], 0.25, 0.22 }, { -q[2], q[3], 0.5, 0.2 }, { -q[4], q[5], 0.65, 0 } }, 12, 8, 0.35), { color = rgb("FFB400"), ink = 0.03, inkColor = ink(AMBER) })
	end

	-- the head: a black almond with a scar where one eye was, a slit for the other, and a sneer
	local head = group("head", CF(0, 6.75, -0.1), "torso")
	add(head, lathe(JHEAD, JHEAD_D, 36, JZ), shell)
	local function face(x, y, out) return V(x, y, frontZ(JHEAD, JHEAD_D, x, y) + JZ - (out or 0)) end
	local function stroke(x0, y0, x1, y1, bow, w) -- a line drawn on the face, thin at both ends
		local p, r = curve(12, function(t) return face(x0 + (x1 - x0) * t + bow * math.sin(math.pi * t), y0 + (y1 - y0) * t, 0.01), t % 1 == 0 and 0 or w * math.sin(math.pi * (0.12 + 0.76 * t)) end)
		add(head, Sculpt.shape():tube(p, r, 8), chalk)
	end
	stroke(0.26, 7.9, 0.4, 7.12, 0.03, 0.032)
	stroke(0.54, 7.68, 0.14, 7.5, 0, 0.026)
	stroke(-0.18, 7.5, -0.62, 7.56, 0, 0.036)
	add(head, decal(function(p, q, out) return face(-0.03 + p, 7.02 + q - p * 0.12, out) end, 0.32, 0.125, 0.015), chalk)
	local zp, zr = {}, {}
	for i = 0, 12 do
		local x = -0.27 + i * 0.045
		zp[i + 1], zr[i + 1] = face(-0.03 + x, 7.02 - x * 0.12 + (i % 2 == 0 and 0.055 or -0.055), 0.02), 0.016
	end
	add(head, Sculpt.shape():tube(zp, zr, 5), { color = BLACK, ink = 0 }) -- the teeth meet in a zigzag

	-- the cap, gone black: a ribbed band, four points and the Queen's crown drawn round the front of it
	local band = {}
	for i = 0, 8 do
		local puff = 0.98 + 0.1 * math.sin(math.pi * i / 8)
		band[i + 1] = { cf = CF(0, 7.98 + i * 0.052, JZ) * A(math.pi / 2, 0, 0), rx = puff, ry = puff * JHEAD_D }
	end
	add(head, Sculpt.shape():loft(band, 48):paint(function(c)
		return math.floor((math.deg(math.atan2((c.Z - JZ) / JHEAD_D, c.X)) + 360) / 15) % 2 == 0 and rgb("9A9AA2") or BLACK
	end), { color = BLACK, ink = 0.035 })
	add(head, lathe({ { 8.3, 0.96 }, { 8.55, 0.92 }, { 8.8, 0.7 }, { 8.95, 0 } }, JHEAD_D, 28, JZ), { color = BLACK, ink = 0 })
	for _, pt in { -- { x, y, z, radius }, z from the head's middle
		{ "cap3", { { 0.5, 8.5, 0, 0.5 }, { 1.05, 8.92, 0, 0.42 }, { 1.6, 9.0, 0, 0.36 }, { 2.05, 8.78, 0, 0.35 }, { 2.2, 8.66, 0, 0.22 }, { 2.24, 8.62, 0, 0 } } },
		{ "cap2", { { 0.34, 8.5, 0.1, 0.62 }, { 0.42, 9.4, 0.12, 0.5 }, { 0.62, 10.15, 0.14, 0.38 }, { 1.15, 10.65, 0.15, 0.24 }, { 2.05, 10.68, 0.15, 0 } } },
		{ "cap4", { { -0.36, 8.5, 0.05, 0.62 }, { -0.5, 9.4, 0.06, 0.48 }, { -0.85, 10.15, 0.08, 0.38 }, { -1.45, 10.4, 0.08, 0.27 }, { -1.92, 9.95, 0.06, 0.14 }, { -2.08, 9.3, 0.05, 0 } } },
		{ "cap1", { { -0.55, 8.5, -0.05, 0.5 }, { -1.1, 8.98, -0.06, 0.38 }, { -1.6, 9.02, -0.08, 0.25 }, { -2.15, 8.6, -0.1, 0 } } },
	} do
		for _, c in pt[2] do c[3] += JZ end
		local p, r = spline(pt[2], 28)
		add(group(pt[1], CF(p[1]), "head"), Sculpt.shape():tube(p, r, 18, 0.88), shell)
	end
	local cp, cr = {}, {}
	for i = 3, 15 do
		local a = math.rad(i * 10 - 90) -- -90 to 90 across the front
		local y, R = i % 2 == 0 and 8.5 or (i == 7 or i == 11) and 8.72 or 8.88, 1.0
		cp[i - 2], cr[i - 2] = V(math.sin(a) * R, y, JZ - math.cos(a) * R * 1.0), 0.02
	end
	add(head, Sculpt.shape():tube(cp, cr, 6), { color = WHITE, ink = 0 })
	for _, b in { { 0.075, 0.24, 8.86 }, { 0.19, 0.075, 8.92 } } do -- the cross on the front of the crown
		local cf = CF(0, b[3], JZ - 1.02)
		add(head, Sculpt.shape():loft({ { cf = cf * CF(0, 0, 0.04), pts = { cf * V(b[1], b[2], 0.04), cf * V(-b[1], b[2], 0.04), cf * V(-b[1], -b[2], 0.04), cf * V(b[1], -b[2], 0.04) } }, { cf = cf, pts = { cf * V(b[1], b[2], -0.04), cf * V(-b[1], b[2], -0.04), cf * V(-b[1], -b[2], -0.04), cf * V(b[1], -b[2], -0.04) } } }, 4), { color = BLACK, ink = 0.022, inkColor = WHITE })
	end

	-- the one arm he has left, a stick with an elbow, and the sword
	local ap, ar = spline({ { 0.6, 6.5, 0, 0.18 }, { 1.2, 5.85, 0.08, 0.19 }, { 1.72, 5.1, 0.1, 0.18 }, { 2.05, 4.4, -0.15, 0.19 }, { 2.3, 3.75, -0.45, 0.2 } }, 40)
	add(group("arm", CF(ap[1]), "torso"), link(ap, ar, 1, 21, false, true, 14, 0), shell)
	add(group("fore", CF(ap[21]), "arm"), link(ap, ar, 21, 41, true, false, 14, 0), shell)
	local wrist = ap[41]
	local hand = group("hand", CF(wrist), "fore")
	local grip = CFrame.lookAt(wrist + V(0.05, -0.3, -0.1), wrist + V(0.05, -0.3, -0.1) + V(0.3, 0.22, -1)) -- -Z runs up the blade
	add(hand, Sculpt.shape():blob(grip, 0.27, 0.33, 0.36, 16), shell)
	for f = 0, 3 do add(hand, Sculpt.shape():blob(grip * CF(-0.16, -0.1, 0.24 - f * 0.16) * A(0, math.pi / 2, 0.5), 0.09, 0.12, 0.2, 10), shell) end
	add(hand, Sculpt.shape():tube({ grip * V(0, 0, 0.95), grip * V(0, 0, 0.78), grip * V(0, 0, 0.75), grip * V(0, 0, -0.55) }, { 0.15, 0.15, 0.09, 0.09 }, 12), shell)
	add(hand, Sculpt.shape():blob(grip * CF(0, 0, -0.52), 0.12, 0.4, 0.09, 14), shell)
	local steel = {}
	for i, b in { { 0.5, 0.17 }, { 2.6, 0.18 }, { 4.0, 0.17 }, { 4.6, 0.12 }, { 5.1, 0 } } do -- along, half width; the back is straight and the edge comes up to it
		local c = grip * CF(0, 0.17 - b[2], -b[1])
		steel[i] = b[2] == 0 and { cf = c, rx = 0, ry = 0 } or { cf = c, pts = { c * V(0, b[2], 0), c * V(0.045, 0, 0), c * V(0, -b[2], 0), c * V(-0.045, 0, 0) } }
	end
	add(hand, Sculpt.shape():loft(steel, 4), { color = rgb("121214"), ink = 0.03, inkColor = rgb("7C7C84") })
	local gem = grip * CF(0, 0.3, -0.06) * A(math.pi / 2, 0, 0)
	add(hand, hoop(gem, 0.13, 0.04, 16), { color = rgb("FFD800"), ink = 0 }) -- the Queen's ring and its four orbs
	for q = 0, 3 do add(hand, Sculpt.shape():blob(gem * A(0, 0, q * math.pi / 2) * CF(0.19, 0, -0.03), 0.055, 0.055, 0.055, 8), { color = WHITE, ink = 0 }) end

	-- legs: two sticks and slippers
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local p, r = spline({ { s * 0.62, 3.9, 0, 0.17 }, { s * 0.72, 3.0, -0.08, 0.13 }, { s * 0.78, 2.1, -0.15, 0.12 }, { s * 0.8, 1.2, -0.02, 0.12 }, { s * 0.82, 0.3, 0.1, 0.14 } }, 40)
		add(group("leg" .. L, CF(p[1])), link(p, r, 1, 21, false, true, 12, 0), shell)
		local shin = group("shin" .. L, CF(p[21]), "leg" .. L)
		add(shin, link(p, r, 21, 41, true, false, 12, 0), shell)
		add(shin, tubeOf({ { s * 0.81, 0.2, 0.34, 0 }, { s * 0.82, 0.19, 0.2, 0.18 }, { s * 0.86, 0.18, -0.15, 0.2 }, { s * 0.93, 0.13, -0.5, 0.15 }, { s * 0.97, 0.1, -0.72, 0 } }, 14, 14, 0.8), shell)
	end

	-- the crow's wings: a long bent arm, a row of blade feathers off it, a shorter row of down over those
	local REACH = { { 0, 1.7 }, { 0.25, 3.0 }, { 0.5, 3.5 }, { 0.75, 3.0 }, { 0.92, 1.7 }, { 1, 0.95 } }
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local edge, er = spline({ { s * 0.4, 6.1, 0.42, 0.26 }, { s * 2.2, 7.7, 0.95, 0.24 }, { s * 4.4, 9.0, 1.2, 0.2 }, { s * 6.9, 9.5, 1.2, 0.13 }, { s * 9.6, 10.0, 1.0, 0 } }, 80)
		local wing, tip = group("wing" .. L, CF(edge[1]), "torso"), group("tip" .. L, CF(edge[41]), "wing" .. L)
		local function row(g, from, to, feathers, long, z, col) -- feathers from edge point `from` to `to`, each a saw's tooth raked outwards
			local steps = feathers * 5
			add(g, sail(steps, function(t)
				local f = from + (to - from) * t
				local i = math.min(math.floor(f), 80)
				local a = edge[i]:Lerp(edge[i + 1], f - i) + V(0, 0, z * er[i] / 0.24)
				local u = (f - 1) / 80
				local k = (t * feathers) % 1
				if t > 0.999 then k = 1 end
				return a, a + V(s * (0.12 + 0.5 * k + 2.2 * u ^ 4), -1, 0.06) * lerpKeys(REACH, u) * long * (0.6 + 0.5 * k)
			end, 0.05), { color = col, ink = 0.045, inkColor = rgb("46464C"), facing = SHADE })
		end
		row(wing, 1, 43, 6, 1, 0, FEATHER) row(tip, 39, 80, 8, 1, 0.03, FEATHER)
		row(wing, 1, 43, 8, 0.52, -0.1, DOWN) row(tip, 39, 80, 9, 0.5, -0.09, DOWN)
		add(wing, link(edge, er, 1, 41, false, true, 12, 0), shell)
		add(tip, link(edge, er, 41, 81, true, false, 12, 0), shell)
	end

	-- the princess's tentacles: from his waist, out as far as his wings, curled at the ends
	for s = -1, 1, 2 do
		local ctrl = { { 0.75, 4.75, 0.15, 0.2 }, { 2.4, 4.45, 0.5, 0.2 }, { 4.4, 4.75, 0.75, 0.18 }, { 6.1, 4.5, 0.7, 0.16 }, { 6.8, 3.4, 0.6, 0.14 }, { 6.0, 2.4, 0.5, 0.12 }, { 4.95, 2.75, 0.4, 0.1 }, { 5.0, 3.6, 0.35, 0.08 }, { 5.7, 3.65, 0.3, 0.06 }, { 5.7, 3.15, 0.25, 0 } }
		for _, c in ctrl do c[1] *= s end
		local p, r = spline(ctrl, 90)
		local cut = { 1, 21, 39, 56, 91 }
		local L = s < 0 and "L" or "R"
		for i = 1, 4 do add(group("arm" .. L .. i, CF(p[cut[i]]), i == 1 and "torso" or "arm" .. L .. (i - 1)), link(p, r, cut[i], cut[i + 1], i > 1, i < 4, 14, 0), shell) end
	end
	return groups, V(3.2, 10.7, 2.4)
end

------------------------------------------------------------------ THE MIDNIGHT CREW
--[[ The trolls' session's Dersite agents (int-1 01155, 01177, 01298_1-2; act5act1 02510, 02549, 02581): carapacians in
black suits and fedoras, drawn black with white lines for the lapels, collars and hat bands. Built to SCULPT_STANDARD.md:
no painted light; clothing in relief. Spades Slick is Jack's
size, with a sneer and a knife; Clubs Deuce is tiny, mostly head and hat; Hearts Boxcars is a big wide brute with an axe
(act6 02442 has him with it); Diamonds Droog is tall and thin. Each is sculpted on his own, below; one look apiece. ]]
U.CREW = { spades = { {} }, clubs = { {} }, hearts = { {} }, diamonds = { {} } }

--[[ A limb, Jack's way: a smooth tube through ctrl cut at the middle into an upper and a lower half that bend on a ball.
Names the halves up/down, the lower riding on the upper. Returns the points, so a hand or a shoe can hang off the end. ]]
local function limb(group, add, up, down, parent, ctrl, opts)
	local p, r = spline(ctrl, 40)
	add(group(up, CF(p[1]), parent), link(p, r, 1, 21, false, true, 14, 0), opts)
	local low = group(down, CF(p[21]), up)
	add(low, link(p, r, 21, 41, true, false, 14, 0), opts)
	return low, p
end
-- A small hand at the wrist, a fist round a grip whose -Z runs along what it holds.
local function fist(add, g, grip, k, opts)
	add(g, Sculpt.shape():blob(grip, 0.2 * k, 0.24 * k, 0.26 * k, 16), opts)
	for f = 0, 3 do add(g, Sculpt.shape():blob(grip * CF(-0.13 * k, -0.07 * k, (0.17 - f * 0.11) * k) * A(0, math.pi / 2, 0.5), 0.07 * k, 0.09 * k, 0.15 * k, 10), opts) end
	add(g, Sculpt.shape():blob(grip * CF(0.12 * k, 0.1 * k, -0.06 * k) * A(0.4, 0, 0), 0.06 * k, 0.07 * k, 0.14 * k, 10), opts) -- the thumb over the top
end

-- A line of chalk on a lathe's front: surf(x, y) a point on it; pts { {x, y}, ... } run through straight, tapered at both ends.
local function chalkLine(add, g, surf, pts, w)
	local p, r = curve(4 * #pts, function(t)
		local f = 1 + t * (#pts - 1)
		local i = math.min(math.floor(f), #pts - 1)
		local a, b, u = pts[i], pts[i + 1], f - math.min(math.floor(f), #pts - 1)
		return surf(a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u), w * math.sin(math.pi * (0.06 + 0.88 * t))
	end)
	add(g, Sculpt.shape():tube(p, r, 6), { color = WHITE, ink = 0, facing = PAPER })
end

--[[ What SCULPT_STANDARD.md asks of a character: separate masses, clothing in relief, no painted light, own hat and hands.
skin(): a point on the front of a lathe at (x, y). slab(): clothing standing off a body as a real slab, outline pts { {x, y} }
(star-shaped round `centre`, or round their middle), with the comic's white line along the runs in `lines` ({ from, to }
outline points, wrapping). hring(): a flat ring at height y in a hat's frame. shoe(): the crew's oval carapacian foot. ]]
local function skin(prof, d, k, z)
	return function(x, y)
		local R = lerpKeys(prof, y)
		local u = math.min(math.abs(x) / R, 0.999)
		return V(x, y, (z or 0) - d * R * (1 - u ^ k) ^ (1 / k))
	end
end
local function outward(surf, x, y)
	local e = 0.01
	return (surf(x, y + e) - surf(x, y - e)):Cross(surf(x + e, y) - surf(x - e, y)).Unit
end
local function slab(add, g, surf, pts, thick, opts, lines, centre, lw)
	local n = #pts
	local cx, cy = 0, 0
	if centre then cx, cy = centre[1], centre[2] else for _, q in pts do cx += q[1] / n cy += q[2] / n end end
	local base, top = {}, {}
	for i, q in pts do
		local p, o = surf(q[1], q[2]), outward(surf, q[1], q[2])
		base[i], top[i] = p - o * 0.02, p + o * thick
	end
	local c, o = surf(cx, cy), outward(surf, cx, cy)
	add(g, Sculpt.shape():loft({ { cf = CF(c - o * 0.02), pts = base }, { cf = CF(c + o * thick), pts = top } }, n), opts)
	for _, run in lines or {} do
		local path, i = {}, run[1]
		repeat
			local a, b = top[(i - 1) % n + 1], top[i % n + 1]
			for k = 0, 3 do table.insert(path, a:Lerp(b, k / 4)) end
			i += 1
		until (i - 1) % n == (run[2] - 1) % n
		table.insert(path, top[(run[2] - 1) % n + 1])
		local r = {}
		for k = 1, #path do r[k] = (lw or 0.024) * math.sin(math.pi * (0.03 + 0.94 * (k - 1) / (#path - 1))) end
		add(g, Sculpt.shape():tube(path, r, 6), { color = WHITE, ink = 0, facing = PAPER })
	end
end
local function hring(pv, y, rx, rz, prof) return { cf = pv * CF(0, y, 0) * A(math.pi / 2, 0, 0), rx = rx, ry = rz, prof = prof } end
local function hatLine(add, g, pv, y, rx, rz, w) -- the white line round a hat band, open at the back
	local p, r = curve(40, function(t)
		local a = math.rad(-165 + 330 * t)
		return pv * V(math.sin(a) * rx, y, -math.cos(a) * rz), w * math.sin(math.pi * (0.02 + 0.96 * t))
	end)
	add(g, Sculpt.shape():tube(p, r, 6), { color = WHITE, ink = 0, facing = PAPER })
end
local function shoe(add, g, at, yaw, len, w, h, opts)
	local cf = CF(at) * A(0, yaw, 0)
	add(g, Sculpt.shape():blob(cf * CF(0, h, -len * 0.3), w, h, len, 18, 0.35):warp(function(p)
		local q = cf:PointToObjectSpace(p)
		return q.Y < h * 0.45 and cf * V(q.X, h * 0.45 - (h * 0.45 - q.Y) * 0.25, q.Z) or p -- a flat sole
	end), opts)
	add(g, Sculpt.shape():blob(cf * CF(w * 0.2, h * 1.74, -len * 0.98) * A(0.5, 0, 0), w * 0.28, 0.02, len * 0.14, 10), { color = WHITE, ink = 0, facing = PAPER })
end

--[[ SPADES SLICK (int-1 01155-01157 and 01190 full length, 01188_1 and 01269 his sneer close up): Jack Noir's other self,
built on Jack's own head, body, arms and legs (JHEAD, JBODY and the rest, above), as canon draws them the same. No rags, crown,
wings or tentacles: Jack's body let down into a suit coat to just above the knees (legs a quarter of him, 01190), notched
lapels and a V open to the neck, a line down the middle; two narrow eyes sloping in, and Jack's sneer of zigzag teeth. His hat:
a wide snap brim nearly half his height across, down at the front and lifted at the sides, on a tall pinched crown, tipped
down over his eyes. Oval feet toed out, the knife in his right hand, the left hand open. ]]
local SP_COAT = { { 2.55, 0 }, { 2.56, 1.02 }, { 2.7, 1.18 }, { 3.3, 1.16 }, { 4.2, 1.06 }, { 4.9, 0.97 }, { 5.8, 0.82 }, { 6.4, 0.72 }, { 6.75, 0.5 }, { 6.95, 0 } }
local function spadesParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local shell = { color = BLACK, ink = 0.05 }
	local chalk = { color = WHITE, ink = 0, facing = PAPER }

	local torso = group("torso", CF(0, 4.3, 0))
	add(torso, lathe(SP_COAT, JBODY_D, 44, 0, JBOXY), shell)
	local coat = skin(SP_COAT, JBODY_D, JBOXY, 0)
	for s = -1, 1, 2 do
		slab(add, torso, coat, { { s * 0.2, 6.78 }, { s * 0.5, 6.66 }, { s * 0.5, 6.44 }, { s * 0.28, 6.5 } }, 0.05, shell, { { 1, 5 } }) -- the collar
		slab(add, torso, coat, { { s * 0.3, 6.46 }, { s * 0.52, 6.4 }, { s * 0.7, 6.22 }, { s * 0.04, 5.3 }, { s * 0.18, 6.1 } }, 0.06, shell, { { 1, 6 } }) -- the lapel, below the notch
	end
	chalkLine(add, torso, coat, { { 0.04, 5.3 }, { 0.05, 4.0 }, { 0.06, 2.6 } }, 0.03)

	-- Jack's head, Spades' face: both eyes, and the sneer
	local head = group("head", CF(0, 6.75, -0.1), "torso")
	add(head, lathe(JHEAD, JHEAD_D, 40, JZ), shell)
	local function face(x, y, out) return V(x, y, frontZ(JHEAD, JHEAD_D, x, y) + JZ - (out or 0.012)) end
	for s = -1, 1, 2 do add(head, eye(face, s, 0.1, 0.52, 7.42, 7.6, 0.075, 0.02), chalk) end
	add(head, decal(function(p, q, out) return face(0.02 + p, 7.0 + q + p * 0.1, out) end, 0.36, 0.13, 0.015), chalk)
	local zp, zr = {}, {}
	for i = 0, 14 do
		local x = -0.33 + i * 0.047
		zp[i + 1], zr[i + 1] = face(0.02 + x, 7.0 + x * 0.1 + (i % 2 == 0 and 0.06 or -0.06), 0.02), 0.016
	end
	add(head, Sculpt.shape():tube(zp, zr, 5), { color = BLACK, ink = 0 }) -- the teeth meet in a zigzag
	local pv = CF(0, 8.05, JZ - 0.05) * A(-0.16, 0, -0.09)
	local CH, CR = 1.2, 1.0
	add(head, Sculpt.shape():loft({ hring(pv, -0.04, 0.98, 0.9), hring(pv, -0.045, 2.05, 1.85), hring(pv, 0.0, 2.08, 1.88), hring(pv, 0.035, 2.02, 1.83), hring(pv, 0.03, 0.98, 0.9) }, 64):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local dist = math.sqrt(q.X * q.X + q.Z * q.Z)
		local t = math.clamp((dist - 1.05) / 1.0, 0, 1)
		local side = (q.X / math.max(dist, 1e-3)) ^ 2
		return pv * V(q.X, q.Y + t * t * (0.24 * side - (q.Z < 0 and 0.3 or -0.1) * (1 - side)), q.Z) -- snapped down at the front, up behind
	end), shell)
	local rows = {}
	for i, k in { { 0, 1 }, { 0.2, 1 }, { 0.5, 0.96 }, { 0.75, 0.88 }, { 0.9, 0.74 }, { 0.98, 0.48 }, { 1, 0 } } do
		rows[i] = hring(pv, k[1] * CH, CR * k[2], CR * k[2] * 0.88, function(a) return 1 - 0.34 * k[1] * math.max(0, -math.sin(a)) ^ 3 end)
	end
	add(head, Sculpt.shape():loft(rows, 40):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local u = math.clamp((q.Y / CH - 0.5) / 0.5, 0, 1)
		return pv * V(q.X, q.Y - 0.2 * CH * u * math.max(0, 1 - (q.X / (0.45 * CR)) ^ 2), q.Z)
	end), shell)
	local function bandProf(a) return 1 - 0.07 * math.max(0, -math.sin(a)) ^ 3 end
	add(head, Sculpt.shape():loft({ hring(pv, 0.03, CR * 1.02, CR * 0.9, bandProf), hring(pv, 0.27, CR * 1.02, CR * 0.9, bandProf) }, 40), { color = BLACK, ink = 0.03 })
	hatLine(add, head, pv, 0.27, CR * 1.03, CR * 0.91 * 0.95, 0.024)

	-- Jack's two stick arms: the knife in the right, the left hand open
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local ap, ar = spline({ { s * 0.6, 6.5, 0, 0.18 }, { s * 0.98, 5.9, 0.06, 0.17 }, { s * 1.2, 5.2, 0.02, 0.16 }, { s * 1.36, 4.5, -0.14, 0.16 }, { s * 1.46, 3.9, -0.4, 0.17 } }, 40)
		add(group("arm" .. L, CF(ap[1]), "torso"), link(ap, ar, 1, 21, false, true, 14, 0), shell)
		local fore = group("fore" .. L, CF(ap[21]), "arm" .. L)
		add(fore, link(ap, ar, 21, 41, true, false, 14, 0), shell)
		if s > 0 then
			local grip = CFrame.lookAt(ap[41] + V(0, -0.28, -0.12), ap[41] + V(0, -0.28, -0.12) + V(0.15, 0.25, -1)) -- the point forward and up
			add(fore, Sculpt.shape():blob(grip, 0.25, 0.3, 0.33, 16), shell)
			for f = 0, 3 do add(fore, Sculpt.shape():blob(grip * CF(-0.15, -0.09, 0.22 - f * 0.15) * A(0, math.pi / 2, 0.5), 0.085, 0.11, 0.19, 10), shell) end
			add(fore, Sculpt.shape():tube({ grip * V(0, 0, 0.45), grip * V(0, 0, 0.42), grip * V(0, 0, -0.4), grip * V(0, 0, -0.43) }, { 0, 0.1, 0.1, 0 }, 12), shell)
			add(fore, Sculpt.shape():blob(grip * CF(0, 0, -0.45), 0.08, 0.22, 0.06, 12), shell)
			local steel = {}
			for i, b in { { 0.48, 0.13 }, { 1.3, 0.14 }, { 1.85, 0.1 }, { 2.25, 0 } } do -- along, half width: a straight back, the edge sweeping up to the point
				local c = grip * CF(0, 0.13 - b[2], -b[1])
				steel[i] = b[2] == 0 and { cf = c, rx = 0, ry = 0 } or { cf = c, pts = { c * V(0, b[2], 0), c * V(0.035, 0, 0), c * V(0, -b[2], 0), c * V(-0.035, 0, 0) } }
			end
			add(fore, Sculpt.shape():loft(steel, 4), { color = rgb("DADAE2"), ink = 0.03, inkColor = rgb("54545C") })
		else
			local w = ap[41]
			local cf = CFrame.lookAt(w, w + (w - ap[36]).Unit, V(0, 0, -1))
			add(fore, Sculpt.shape():blob(cf * CF(0, 0, -0.2), 0.11, 0.22, 0.25, 14), shell)
			for f = -1, 2 do add(fore, Sculpt.shape():blob(cf * CF(0, f * 0.1 - 0.04, -0.5) * A(-0.2 - f * 0.12, 0, 0), 0.06, 0.055, 0.19, 10), shell) end -- fingers spread
			add(fore, Sculpt.shape():blob(cf * CF(-0.04, 0.24, -0.22) * A(0.7, 0, 0), 0.06, 0.06, 0.14, 10), shell)
		end
	end

	-- Jack's legs, the crew's oval feet
	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		local p, r = spline({ { s * 0.62, 3.9, 0, 0.17 }, { s * 0.74, 3.0, -0.08, 0.13 }, { s * 0.84, 2.1, -0.15, 0.12 }, { s * 0.82, 1.2, -0.02, 0.12 }, { s * 0.8, 0.3, 0.05, 0.13 } }, 40)
		add(group("leg" .. L, CF(p[1])), link(p, r, 1, 21, false, true, 12, 0), shell)
		local shin = group("shin" .. L, CF(p[21]), "leg" .. L)
		add(shin, link(p, r, 21, 41, true, false, 12, 0), shell)
		shoe(add, shin, V(s * 0.84, 0, -0.12), -s * 0.32, 0.52, 0.22, 0.15, shell)
	end
	return groups, V(4.4, 9.8, 2.6)
end

--[[ HEARTS BOXCARS (int-1 01216, 01217, 01222, 01223 full length; 01315 next to Droog). Measured off 01216: one great
bell, 80% of his height, his head the top of it: so two masses, a dome of a head sat down on the shoulders of a coat that
falls 38% of his height across to a flat hem, the collar where they meet. Hat 10%, a small fedora pulled down level; two
short scowling eyes and a frown a fifth of the way down; the shirt collar's two wide flaps split at the front, six white
buttons and a line down the middle; stubby legs, oval feet. His arms live in the coat (01217 is the only time you see them);
the right comes out at the chest (01222) and lets his axe hang. Half again Droog's height. ]]
local HB_COAT = { { 1.15, 0 }, { 1.16, 2.4 }, { 1.4, 2.62 }, { 2.4, 2.6 }, { 4.0, 2.42 }, { 5.5, 2.15 }, { 6.8, 1.82 }, { 7.6, 1.58 }, { 8.0, 1.46 }, { 8.15, 1.15 }, { 8.2, 0 } }
local HB_HEAD = { { 7.7, 0 }, { 7.72, 1.2 }, { 8.0, 1.38 }, { 8.6, 1.32 }, { 9.4, 1.1 }, { 9.95, 0.8 }, { 10.25, 0.42 }, { 10.35, 0 } }
local HB_D = 0.8
local function heartsParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local shell = { color = BLACK, ink = 0.06 }
	local chalk = { color = WHITE, ink = 0, facing = PAPER }

	local torso = group("torso", CF(0, 4.5, 0))
	add(torso, lathe(HB_COAT, HB_D, 60), shell)
	local coat = skin(HB_COAT, HB_D, 2, 0)
	for s = -1, 1, 2 do slab(add, torso, coat, { { s * 0.06, 8.02 }, { s * 1.3, 7.94 }, { s * 1.5, 7.4 }, { s * 0.16, 7.3 } }, 0.08, shell, { { 1, 5 } }) end -- the collar's two flaps
	chalkLine(add, torso, coat, { { 0, 7.3 }, { 0.02, 4.5 }, { 0.04, 1.2 } }, 0.035)
	for i = 0, 5 do -- six buttons, real ones
		local x, y = 0.2, 6.85 - i * 1.0
		local at = coat(x, y)
		add(torso, Sculpt.shape():blob(CFrame.lookAt(at, at + outward(coat, x, y)) * A(math.pi / 2, 0, 0), 0.09, 0.05, 0.09, 12), chalk)
	end

	-- the head: a dome sat down on the coat, a little forward
	local head = group("head", CF(0, 8.0, -0.05), "torso")
	local HP0 = CF(0, 8.0, 0)
	local HP = HP0 * A(-0.05, 0, 0)
	local function addH(g, shape, opts) add(g, shape:warp(function(p) return HP * HP0:PointToObjectSpace(p) end), opts) end
	addH(head, lathe(HB_HEAD, HB_D, 60), shell)
	local face = skin(HB_HEAD, HB_D, 2, 0)
	local function face2(x, y) return face(x, y) + V(0, 0, -0.014) end
	for s = -1, 1, 2 do addH(head, eye(face2, s, 0.12, 0.56, 8.9, 9.1, 0.09, 0.02), chalk) end
	chalkLine(addH, head, face2, { { -0.3, 8.48 }, { -0.12, 8.6 }, { 0.12, 8.6 }, { 0.3, 8.48 } }, 0.038) -- the frown
	local pv = CF(0, 10.02, -0.02) * A(-0.08, 0, 0.05)
	local CH, CR = 0.95, 0.9
	addH(head, Sculpt.shape():loft({ hring(pv, -0.04, 0.88, 0.8), hring(pv, -0.045, 1.6, 1.45), hring(pv, 0.0, 1.63, 1.48), hring(pv, 0.035, 1.58, 1.43), hring(pv, 0.03, 0.88, 0.8) }, 56):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local dist = math.sqrt(q.X * q.X + q.Z * q.Z)
		local t = math.clamp((dist - 0.95) / 0.68, 0, 1)
		local side = (q.X / math.max(dist, 1e-3)) ^ 2
		return pv * V(q.X, q.Y + t * t * (0.1 * side - 0.14 * (1 - side)), q.Z) -- nearly flat, down a touch front and back
	end), shell)
	local rows = {}
	for i, k in { { 0, 1 }, { 0.25, 1 }, { 0.6, 0.97 }, { 0.85, 0.9 }, { 0.96, 0.75 }, { 1, 0 } } do
		rows[i] = hring(pv, k[1] * CH, CR * k[2], CR * k[2] * 0.88, function(a) return 1 - 0.2 * k[1] * math.max(0, -math.sin(a)) ^ 3 end)
	end
	addH(head, Sculpt.shape():loft(rows, 40):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local u = math.clamp((q.Y / CH - 0.55) / 0.45, 0, 1)
		return pv * V(q.X, q.Y - 0.18 * CH * u * math.max(0, 1 - (q.X / (0.45 * CR)) ^ 2), q.Z)
	end), shell)
	addH(head, Sculpt.shape():loft({ hring(pv, 0.03, CR * 1.02, CR * 0.9), hring(pv, 0.24, CR * 1.02, CR * 0.9) }, 40), { color = BLACK, ink = 0.03 })
	hatLine(addH, head, pv, 0.24, CR * 1.03, CR * 0.91, 0.024)

	-- his left arm stays in the coat; the right comes out of it at the chest (01222) and lets the axe hang
	local fore = limb(group, add, "armL", "foreL", "torso", { { -1.5, 7.6, 0, 0.2 }, { -1.7, 6.8, 0, 0.19 }, { -1.78, 6.0, -0.02, 0.18 }, { -1.76, 5.2, -0.08, 0.18 }, { -1.7, 4.5, -0.14, 0.18 } }, shell)
	local foreR, lp = limb(group, add, "armR", "foreR", "torso", { { 1.62, 7.3, -0.3, 0.19 }, { 2.15, 6.75, -0.6, 0.18 }, { 2.5, 6.0, -0.85, 0.17 }, { 2.7, 5.25, -0.95, 0.17 }, { 2.78, 4.6, -1.0, 0.18 } }, shell)
	fist(add, fore, CFrame.lookAt(V(-1.7, 4.25, -0.2), V(-1.7, 4.4, -1.2)), 1.4, shell)
	slab(add, torso, coat, { { 1.4, 7.5 }, { 1.85, 7.15 }, { 1.92, 6.85 }, { 1.48, 7.15 } }, 0.05, shell, { { 1, 2 } }) -- where the arm comes out
	local w = lp[41] + V(0, -0.25, -0.05)
	local grip = CFrame.lookAt(w, w + V(0.08, -1, -0.28)) -- -Z runs down the haft
	fist(add, foreR, grip, 1.4, shell)
	local haft = grip * CF(0, 0, 0.75)
	add(foreR, Sculpt.shape():tube({ haft * V(0, 0, 0.05), haft * V(0, 0, 0), haft * V(0, 0, -3.9), haft * V(0, 0, -3.95) }, { 0, 0.12, 0.11, 0 }, 12), { color = rgb("2A2A2E"), ink = 0.03, inkColor = rgb("7C7C84") })
	for side = -1, 1, 2 do -- a double-bitted head, a wedge each way
		local h0 = haft * CF(0, 0, -3.35) * A(0, side * math.pi / 2, 0) * A(0, 0, math.pi / 2) -- out to the side, its face to the front
		local rows2 = {}
		for i, k in { { 0.08, 0.36, 0.15 }, { 0.5, 0.52, 0.09 }, { 1.0, 0.86, 0.035 }, { 1.1, 0.88, 0 } } do
			local c = h0 * CF(0, 0, -k[1])
			rows2[i] = { cf = c, pts = { c * V(0, k[2], 0), c * V(k[3] + 0.005, 0, 0), c * V(0, -k[2], 0), c * V(-k[3] - 0.005, 0, 0) } }
		end
		add(foreR, Sculpt.shape():loft(rows2, 4), { color = rgb("3A3A40"), ink = 0.035, inkColor = rgb("C8C8D0") })
	end
	for s = -1, 1, 2 do -- short bowed legs under all that, big oval feet
		local L = s < 0 and "L" or "R"
		local shin = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.95, 1.5, 0.05, 0.19 }, { s * 1.1, 1.1, 0.02, 0.17 }, { s * 1.16, 0.68, -0.02, 0.16 }, { s * 1.1, 0.24, 0.03, 0.17 } }, shell)
		shoe(add, shin, V(s * 1.14, 0, -0.2), -s * 0.38, 0.62, 0.28, 0.18, shell)
	end
	return groups, V(5.6, 11.8, 4.2)
end

--[[ CLUBS DEUCE (int-1 01177, 01192 full length, 01193 his face, 01208 swinging his crowbar). Measured off 01192 (sole
to crown 158 px): two masses, not one. A head bulb 49% of his height and 76% of it across, its widest a third of the way
down it, overhanging a short flared coat (37%) with a flat hem a touch wider than the head; a slight waist where they
meet. Stick legs bowed out (14%), big oval feet toed out. Two white dot eyes set wide and low; the lapels a W of collar
points tucked under the head, a line down the middle. Hat: a tall straight crown, nearly flat on top, a short brim,
cocked hard to his left (01177). The crowbar, hooked at the top (01208), held out at his side like a cane. ]]
local CL_HEAD = { { 1.62, 0 }, { 1.64, 0.9 }, { 1.8, 1.15 }, { 2.05, 1.33 }, { 2.4, 1.42 }, { 2.75, 1.39 }, { 3.05, 1.22 }, { 3.28, 0.95 }, { 3.42, 0.6 }, { 3.48, 0 } }
local CL_COAT = { { 0.5, 0 }, { 0.51, 1.42 }, { 0.6, 1.48 }, { 0.9, 1.43 }, { 1.3, 1.33 }, { 1.7, 1.2 }, { 1.9, 1.06 }, { 2.0, 0.8 }, { 2.05, 0 } }
local CL_HD, CL_D, CL_K, CL_HZ = 0.86, 0.8, 2.4, -0.04
local STEEL = rgb("B4B4BC")
local function clubsParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local shell = { color = BLACK, ink = 0.05 }
	local chalk = { color = WHITE, ink = 0, facing = PAPER }

	-- the coat: a flared skirt under the head, flat at the hem
	local torso = group("torso", CF(0, 1.0, 0))
	add(torso, lathe(CL_COAT, CL_D, 48, 0, CL_K), shell)
	local coat = skin(CL_COAT, CL_D, CL_K, 0)
	for s = -1, 1, 2 do -- the W of the lapels: a collar point each side, tucked up under the head
		local lapel = { { s * 0.42, 1.86 }, { s * 1.0, 1.66 }, { s * 0.62, 1.55 }, { s * 0.05, 1.2 } }
		slab(add, torso, coat, lapel, 0.05, shell, { { 1, 5 } }, { s * 0.45, 1.6 })
	end
	chalkLine(add, torso, coat, { { 0, 1.2 }, { 0.01, 0.85 }, { 0.02, 0.53 } }, 0.026)

	-- the head: a wide bulb on the coat, cocked a little, with his hat on it
	local head = group("head", CF(0, 1.75, CL_HZ), "torso")
	local HP0 = CF(0, 1.75, CL_HZ)
	local HP = HP0 * A(0.03, 0, -0.06)
	local function addH(g, shape, opts) add(g, shape:warp(function(p) return HP * HP0:PointToObjectSpace(p) end), opts) end
	addH(head, lathe(CL_HEAD, CL_HD, 56, CL_HZ), shell)
	local face = skin(CL_HEAD, CL_HD, 2, CL_HZ)
	for s = -1, 1, 2 do -- the dot eyes
		local at = face(s * 0.6, 2.42)
		addH(head, Sculpt.shape():blob(CFrame.lookAt(at, at + outward(face, s * 0.6, 2.42)) * A(math.pi / 2, 0, 0), 0.1, 0.035, 0.12, 14), chalk) -- its axis along the face: a blob's sides face out from its axis
	end
	local pv = CF(0, 3.2, CL_HZ - 0.02) * A(-0.06, 0, -0.12)
	local CH, CR = 1.05, 0.82
	addH(head, Sculpt.shape():loft({ hring(pv, -0.03, 0.8, 0.72), hring(pv, -0.035, 1.42, 1.28), hring(pv, 0.0, 1.45, 1.3), hring(pv, 0.035, 1.4, 1.26), hring(pv, 0.03, 0.8, 0.72) }, 56):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local dist = math.sqrt(q.X * q.X + q.Z * q.Z)
		local t = math.clamp((dist - 0.85) / 0.6, 0, 1)
		local side = (q.X / math.max(dist, 1e-3)) ^ 2
		return pv * V(q.X, q.Y + t * t * (0.2 * side - 0.08 * (1 - side)), q.Z)
	end), shell)
	local rows = {}
	for i, k in { { 0, 1 }, { 0.3, 1.0 }, { 0.75, 1.0 }, { 0.92, 0.93 }, { 0.99, 0.6 }, { 1, 0 } } do rows[i] = hring(pv, k[1] * CH, CR * k[2], CR * k[2] * 0.9, function(a) return 1 - 0.16 * k[1] * math.max(0, -math.sin(a)) ^ 3 end) end
	addH(head, Sculpt.shape():loft(rows, 40):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local u = math.clamp((q.Y / CH - 0.7) / 0.3, 0, 1)
		return pv * V(q.X, q.Y - 0.12 * CH * u * math.max(0, 1 - (q.X / (0.5 * CR)) ^ 2), q.Z)
	end), shell)
	addH(head, Sculpt.shape():loft({ hring(pv, 0.03, CR * 1.02, CR * 0.92), hring(pv, 0.25, CR * 1.02, CR * 0.92) }, 40), { color = BLACK, ink = 0.03 })
	hatLine(addH, head, pv, 0.25, CR * 1.03, CR * 0.93, 0.022)

	-- arms: short, out of the coat's sides. The right holds the crowbar out like a cane, its claw on the floor
	local foreR, p = limb(group, add, "armR", "foreR", "torso", { { 1.12, 1.58, 0, 0.16 }, { 1.42, 1.38, -0.08, 0.15 }, { 1.62, 1.12, -0.3, 0.14 }, { 1.7, 0.95, -0.48, 0.14 } }, shell)
	local wrist = p[41]
	local G = wrist + (wrist - p[34]).Unit * 0.12
	local C0 = V(1.3, 0.07, -0.82)
	local dir = (G - C0).Unit
	fist(add, foreR, CFrame.lookAt(G, G + dir), 0.75, shell)
	local b = (V(1, 0, 0) - dir * dir.X).Unit -- the hook turns out, away from him
	local top = C0 + dir * 2.9
	local bar, br = { C0 - b * 0.24 - dir * 0.06, C0 - b * 0.1 + dir * 0.02, C0 + dir * 0.2 }, { 0.035, 0.065, 0.08 }
	for i = 1, 8 do table.insert(bar, C0 + dir * (0.2 + 2.7 * i / 8)) table.insert(br, 0.08) end
	for i = 1, 12 do
		local th = math.pi * 1.15 * i / 12
		table.insert(bar, top + b * 0.3 * (1 - math.cos(th)) + dir * 0.3 * math.sin(th))
		table.insert(br, i == 12 and 0.045 or 0.078)
	end
	add(foreR, Sculpt.shape():tube(bar, br, 8), { color = STEEL, ink = 0.03, inkColor = rgb("3C3C44") })
	local foreL, q = limb(group, add, "armL", "foreL", "torso", { { -1.12, 1.58, 0, 0.16 }, { -1.48, 1.4, 0.02, 0.15 }, { -1.7, 1.16, -0.06, 0.14 }, { -1.76, 0.95, -0.14, 0.14 } }, shell)
	local mit = CFrame.lookAt(q[41], q[41] + V(-0.05, -1, -0.1))
	add(foreL, Sculpt.shape():blob(mit * CF(0, 0, -0.12), 0.11, 0.15, 0.17, 14), shell)
	add(foreL, Sculpt.shape():blob(mit * CF(0.02, 0.12, -0.08) * A(-0.5, 0, 0), 0.06, 0.06, 0.1, 10), shell) -- the thumb, forward

	for s = -1, 1, 2 do -- bowed stick legs, big feet toed out
		local L = s < 0 and "L" or "R"
		local shin = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.55, 0.66, 0, 0.1 }, { s * 0.69, 0.43, -0.03, 0.095 }, { s * 0.72, 0.25, -0.03, 0.095 }, { s * 0.68, 0.12, 0, 0.1 } }, shell)
		shoe(add, shin, V(s * 0.7, 0, -0.15), -s * 0.45, 0.38, 0.18, 0.12, shell)
	end
	return groups, V(4.2, 4.9, 3.0)
end

--[[ DIAMONDS DROOG (int-1 01198, 01205, 01228, 01233 full length; 01315 next to Hearts). Measured off 01228 (385 px hat
to sole): hat 16%, head and coat 51%, legs 19%. A tall egg of a head, three quarters of the coat's width, hanging forward
and set down into a coat that rounds over at the shoulders and falls straight to a flat hem at a fifth of his height. Narrow
eyes slanting down to the middle, a flat bar of a mouth. White shirt collar and tie between lapels that run down to the
first of three white heart buttons; a line down the middle. Long legs bowed out at the knee, big oval feet toed out.
The hat: a pinched crown, creased, and a wide brim curled up hard at both sides. He stands slouched, his left hand in
his pocket and the elbow out, the right hanging loose. ]]
local DD_COAT = { { 1.95, 0 }, { 1.97, 1.12 }, { 2.05, 1.24 }, { 2.25, 1.3 }, { 3.5, 1.36 }, { 4.6, 1.38 }, { 5.6, 1.34 }, { 6.3, 1.25 }, { 6.7, 1.1 }, { 6.92, 0.88 }, { 7.04, 0.55 }, { 7.08, 0 } }
local DD_HEAD = { { 6.6, 0 }, { 6.63, 0.42 }, { 6.75, 0.66 }, { 6.95, 0.84 }, { 7.3, 0.95 }, { 7.9, 0.98 }, { 8.5, 0.93 }, { 8.85, 0.8 }, { 9.02, 0.5 }, { 9.08, 0 } }
local DD_D, DD_K, DD_HD, DD_HZ = 0.66, 2.6, 0.86, -0.18
local function diamondsParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local shell = { color = BLACK, ink = 0.05 }
	local chalk = { color = WHITE, ink = 0, facing = PAPER }

	-- the coat, round at the shoulders, flat at the hem
	local torso = group("torso", CF(0, 4.6, 0))
	add(torso, lathe(DD_COAT, DD_D, 52, 0, DD_K), shell)
	local coat = skin(DD_COAT, DD_D, DD_K, 0)
	slab(add, torso, coat, { { -0.1, 6.97 }, { 0.1, 6.97 }, { 0.075, 6.8 }, { -0.075, 6.8 } }, 0.08, chalk) -- the knot
	slab(add, torso, coat, { { -0.065, 6.81 }, { 0.065, 6.81 }, { 0.14, 6.22 }, { 0, 5.96 }, { -0.14, 6.22 } }, 0.05, chalk) -- the tie
	for s = -1, 1, 2 do
		slab(add, torso, coat, { { s * 0.11, 6.97 }, { s * 0.38, 7.03 }, { s * 0.2, 6.72 } }, 0.04, chalk) -- the shirt collar's point
		slab(add, torso, coat, { { s * 0.38, 7.03 }, { s * 0.64, 6.84 }, { s * 0.74, 6.42 }, { s * 0.16, 5.18 }, { s * 0.24, 6.55 } }, 0.06, shell, { { 1, 6 } }) -- a lapel
	end
	chalkLine(add, torso, coat, { { 0.05, 5.15 }, { 0.06, 3.6 }, { 0.07, 1.98 } }, 0.028)
	for _, y in { 4.95, 4.1, 3.2 } do
		local h = {}
		for j, q in { { 0, 0.05 }, { 0.04, 0.1 }, { 0.09, 0.09 }, { 0.11, 0.04 }, { 0.06, -0.03 }, { 0, -0.1 }, { -0.06, -0.03 }, { -0.11, 0.04 }, { -0.09, 0.09 }, { -0.04, 0.1 } } do h[j] = { 0.2 + q[1], y + q[2] } end
		slab(add, torso, coat, h, 0.04, chalk, nil, { 0.2, y + 0.01 })
	end
	slab(add, torso, coat, { { -0.55, 4.12 }, { -1.12, 4.12 }, { -1.1, 3.86 }, { -0.57, 3.86 } }, 0.06, shell, { { 1, 2 } }) -- the pocket his hand is in

	-- the head, hanging forward and to one side
	local head = group("head", CF(0, 6.9, DD_HZ), "torso")
	local HP0 = CF(0, 6.9, DD_HZ)
	local HP = HP0 * A(-0.09, 0, 0.05)
	local function addH(g, shape, opts) add(g, shape:warp(function(p) return HP * HP0:PointToObjectSpace(p) end), opts) end
	addH(head, lathe(DD_HEAD, DD_HD, 48, DD_HZ), shell)
	local face = skin(DD_HEAD, DD_HD, 2, DD_HZ)
	local function face2(x, y) return face(x, y) + V(0, 0, -0.012) end
	for s = -1, 1, 2 do addH(head, eye(face2, s, 0.1, 0.54, 7.62, 7.76, 0.075, 0.02), chalk) end
	slab(addH, head, face, { { -0.2, 7.02 }, { 0.2, 7.02 }, { 0.19, 6.93 }, { -0.19, 6.93 } }, 0.02, chalk)
	local pv = CF(0, 8.78, DD_HZ) * A(-0.1, 0, 0.07)
	local CH, CR = 1.3, 0.86
	addH(head, Sculpt.shape():loft({ hring(pv, -0.04, 0.84, 0.78), hring(pv, -0.045, 1.68, 1.5), hring(pv, 0.0, 1.72, 1.53), hring(pv, 0.035, 1.66, 1.48), hring(pv, 0.03, 0.84, 0.78) }, 64):warp(function(p)
		local q = pv:PointToObjectSpace(p)
		local dist = math.sqrt(q.X * q.X + q.Z * q.Z)
		local t = math.clamp((dist - 0.95) / 0.77, 0, 1)
		local side = (q.X / math.max(dist, 1e-3)) ^ 2
		return pv * V(q.X, q.Y + t * t * (0.55 * side - 0.12 * (1 - side)), q.Z)
	end), shell)
	local rows = {}
	for i, k in { { 0, 1 }, { 0.2, 1 }, { 0.5, 0.95 }, { 0.75, 0.85 }, { 0.9, 0.7 }, { 0.98, 0.45 }, { 1, 0 } } do
		rows[i] = hring(pv, k[1] * CH, CR * k[2], CR * k[2] * 0.9, function(a) return 1 - 0.3 * k[1] * math.max(0, -math.sin(a)) ^ 3 end)
	end
	addH(head, Sculpt.shape():loft(rows, 40):warp(function(p) -- the crease down the crown
		local q = pv:PointToObjectSpace(p)
		local u = math.clamp((q.Y / CH - 0.5) / 0.5, 0, 1)
		return pv * V(q.X, q.Y - 0.16 * CH * u * math.max(0, 1 - (q.X / (0.45 * CR)) ^ 2), q.Z)
	end), shell)
	local function bandProf(a) return 1 - 0.06 * math.max(0, -math.sin(a)) ^ 3 end
	addH(head, Sculpt.shape():loft({ hring(pv, 0.03, CR * 1.02, CR * 0.92, bandProf), hring(pv, 0.28, CR * 1.02, CR * 0.92, bandProf) }, 40), { color = BLACK, ink = 0.03 })
	hatLine(addH, head, pv, 0.28, CR * 1.03, CR * 0.93 * 0.95, 0.022)

	-- arms: the left in his pocket with the elbow out, the right hanging loose
	local foreL = limb(group, add, "armL", "foreL", "torso", { { -1.02, 6.75, 0.05, 0.22 }, { -1.45, 6.1, 0.12, 0.21 }, { -1.75, 5.3, 0.15, 0.2 }, { -1.5, 4.55, -0.2, 0.19 }, { -0.98, 4.02, -0.42, 0.18 } }, shell)
	local foreR, p = limb(group, add, "armR", "foreR", "torso", { { 1.02, 6.75, 0.05, 0.22 }, { 1.4, 6.1, 0.08, 0.21 }, { 1.55, 5.35, 0.02, 0.2 }, { 1.58, 4.6, -0.1, 0.19 }, { 1.55, 4.0, -0.22, 0.18 } }, shell)
	local w = p[41]
	local cf = CFrame.lookAt(w, w + (w - p[36]).Unit, V(0, 0, -1))
	add(foreR, Sculpt.shape():blob(cf * CF(0, 0, -0.18), 0.1, 0.19, 0.22, 14), shell)
	for f = -1, 1 do add(foreR, Sculpt.shape():blob(cf * CF(0, f * 0.11, -0.44) * A(-0.25, 0, 0), 0.075, 0.065, 0.15, 10), shell) end
	add(foreR, Sculpt.shape():blob(cf * CF(-0.04, 0.2, -0.2) * A(0.6, 0, 0), 0.065, 0.06, 0.12, 10), shell) -- the thumb

	for s = -1, 1, 2 do -- long legs bowed out at the knee, big feet toed out
		local L = s < 0 and "L" or "R"
		local shin = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.5, 2.3, 0.02, 0.12 }, { s * 0.66, 1.6, -0.02, 0.11 }, { s * 0.75, 1.0, -0.05, 0.11 }, { s * 0.67, 0.5, -0.02, 0.11 }, { s * 0.6, 0.2, 0, 0.12 } }, shell)
		shoe(add, shin, V(s * 0.66, 0, -0.18), -s * 0.35, 0.55, 0.22, 0.15, shell)
	end
	return groups, V(3.6, 10.3, 2.6)
end

------------------------------------------------------------------ LIL CAL
--[[ LIL CAL, Bro's puppet (act2_00463 and act5act2_02764_2 his face close up, act2_00599_2 sitting on the fridge, act2_00454 his
arm, companion_assets/lilcal_idle.png full length). Measured off the full-length sprite (1030 px sole to cap, 6.15 studs here, a
little over a kid's height): cap 11%, face 14%, shirt 37%, legs 30%, shoes 11%; the head at the jowls is 23% wide, the shirt 19%.
Signature shapes: a pinched brow over fat jowls; a slab of a ventriloquist's jaw; a T-shirt hanging off nothing like a bell;
noodle limbs; huge gloves. Breaks: the cap's brim out to one side, arms hung clear of the shirt, gloves, big shoes.
Asymmetry: the backwards cap on crooked, its strap hole over one eye, one gold tooth, the brim. Attitude: limp from the neck
down, bolt upright from the neck up. Face: round blue eyes that never shut, lashes, rouge, red lips, two rows of teeth. Under
the shirt he has on an orange pinstriped suit with a bow tie; over it a gold chain. Outlined in black, his whites in grey, as drawn. ]]
U.CAL = { {} }
local CAL_HEAD = { { 4.6, 0 }, { 4.61, 0.3 }, { 4.67, 0.48 }, { 4.78, 0.62 }, { 4.92, 0.7 }, { 5.04, 0.715 }, { 5.15, 0.68 }, { 5.25, 0.6 }, { 5.35, 0.545 }, { 5.55, 0.52 }, { 5.72, 0.51 }, { 5.76, 0 } }
local CAL_CAP = { { 5.5, 0 }, { 5.501, 0.55 }, { 5.6, 0.57 }, { 5.72, 0.565 }, { 5.86, 0.52 }, { 5.98, 0.43 }, { 6.07, 0.3 }, { 6.12, 0.15 }, { 6.13, 0 } }
local CAL_SHIRT = { { 2.42, 0 }, { 2.43, 0.6 }, { 2.6, 0.615 }, { 3.2, 0.585 }, { 3.8, 0.56 }, { 4.2, 0.51 }, { 4.42, 0.42 }, { 4.56, 0.28 }, { 4.62, 0 } }
local CAL_HD, CAL_SD, CAL_K, CAL_Z = 0.84, 0.62, 2.4, -0.05
local function calParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local ORANGE_, SEAM = rgb("FF7800"), rgb("CB5500")
	local function lined(hex, w) return { color = rgb(hex), ink = w or 0.03, inkColor = BLACK } end
	local function flat(hex) return { color = rgb(hex), ink = 0, facing = PAPER } end
	local blue, wood, white = lined("0000FF"), lined("E9E0D1"), { color = WHITE, ink = 0.025, inkColor = rgb("9E9E9E") }
	local function oval(x, y, rx, ry)
		local pts = {}
		for j = 1, 20 do local a = j / 20 * TAU pts[j] = { x + math.cos(a) * rx, y + math.sin(a) * ry } end
		return pts
	end
	-- the suit's pinstripes, along the limb: coloured by where round the tube a triangle starts (a ring's points share a core)
	local function pinstripe(shape)
		local at, n = {}, 0
		for i, c in shape.core do
			n = i > 1 and c == shape.core[i - 1] and n + 1 or 0
			at[i] = n
		end
		for _, t in shape.T do t.c = at[t[shape.P[t[1]] == shape.core[t[1]] and 2 or 1]] % 4 == 0 and SEAM or ORANGE_ end
		return shape
	end
	local function stroke(g, surf, pts, w, opts) -- a line laid on a surface through pts, one width
		local p, r = {}, {}
		for i = 1, #pts - 1 do
			for k = 0, 5 do table.insert(p, surf(pts[i][1] + (pts[i + 1][1] - pts[i][1]) * k / 6, pts[i][2] + (pts[i + 1][2] - pts[i][2]) * k / 6)) end
		end
		table.insert(p, surf(pts[#pts][1], pts[#pts][2]))
		for i = 1, #p do r[i] = w end
		add(g, Sculpt.shape():tube(p, r, 6), opts)
	end

	-- the shirt: a bell with nobody in it
	local torso = group("torso", CF(0, 2.6, 0))
	add(torso, lathe(CAL_SHIRT, CAL_SD, 52, 0, CAL_K):warp(function(p)
		local f = math.clamp((3.1 - p.Y) / 0.7, 0, 1)
		local a = math.atan2(p.Z, p.X)
		local k = 1 + 0.05 * f * math.sin(a * 7 + 0.6) -- the hem hangs in folds
		return V(p.X * k, p.Y, p.Z * k)
	end), blue)
	local chest = skin(CAL_SHIRT, CAL_SD, CAL_K, 0)
	slab(add, torso, chest, { { 0.33, 4.47 }, { 0.34, 4.3 }, { 0.26, 4.14 }, { 0.13, 4.05 }, { 0, 4.02 }, { -0.13, 4.05 }, { -0.26, 4.14 }, { -0.34, 4.3 }, { -0.33, 4.47 } }, 0.05, lined("FF7800", 0.02), nil, { 0, 4.3 }) -- the suit
	slab(add, torso, chest, { { 0.13, 4.47 }, { 0.09, 4.1 }, { 0, 4.05 }, { -0.09, 4.1 }, { -0.13, 4.47 } }, 0.07, { color = WHITE, ink = 0.018, inkColor = SEAM }) -- the shirt front
	add(torso, lathe({ { 4.4, 0 }, { 4.41, 0.33 }, { 4.62, 0.29 }, { 4.63, 0 } }, 0.85, 28, 0), white) -- and its collar
	for _, y in { 4.26, 4.13 } do slab(add, torso, chest, oval(0, y, 0.022, 0.018), 0.09, flat("8A3A10")) end
	for s = -1, 1, 2 do slab(add, torso, chest, { { 0, 4.41 }, { s * 0.19, 4.48 }, { s * 0.19, 4.32 }, { 0, 4.37 } }, 0.13, { color = BLACK, ink = 0.01 }, nil, { s * 0.11, 4.4 }) end
	local gold = { color = rgb("F7E900"), ink = 0.012, inkColor = rgb("8A7A00") }
	for i = 0, 14 do
		local a = i / 14 * math.pi
		local x, y = 0.38 * math.cos(a), 4.4 - 0.42 * math.sin(a) ^ 0.8
		add(torso, Sculpt.shape():blob(CF(chest(x, y) + outward(chest, x, y) * 0.05), 0.034, 0.034, 0.034, 8), gold)
	end
	slab(add, torso, chest, oval(0, 3.87, 0.1, 0.09), 0.07, gold) -- the medallion
	local ink_ = { color = WHITE, ink = 0, facing = PAPER } -- CAL; +X is the viewer's left
	local c = {}
	for i = 0, 14 do local a = math.rad(48 + 264 * i / 14) c[i + 1] = { 0.27 - 0.11 * math.cos(a), 3.52 + 0.17 * math.sin(a) } end
	stroke(torso, chest, c, 0.036, ink_)
	stroke(torso, chest, { { 0.12, 3.35 }, { 0.0, 3.69 }, { -0.12, 3.35 } }, 0.036, ink_)
	stroke(torso, chest, { { 0.07, 3.46 }, { -0.07, 3.46 } }, 0.034, ink_)
	stroke(torso, chest, { { -0.19, 3.71 }, { -0.2, 3.36 }, { -0.39, 3.39 } }, 0.036, ink_)

	-- the head
	local head = group("head", CF(0, 4.6, 0), "torso")
	add(head, lathe(CAL_HEAD, CAL_HD, 52, CAL_Z), wood)
	local face = skin(CAL_HEAD, CAL_HD, 2, CAL_Z)
	for s = -1, 1, 2 do
		local R = 0.15
		local o = face(s * 0.255, 5.33) + V(0, 0, 0.075)
		local ex, ey = o.X, o.Y
		add(head, decal(function(q, w, out) return face(ex + q, ey + w) + V(0, 0, -out) end, 0.15, 0.147, 0.02), { color = BLACK, ink = 0 })
		add(head, Sculpt.shape():blob(CF(o), R, R, R, 22), { color = WHITE, ink = 0, facing = PAPER })
		local function ball(x, y) return V(x, y, o.Z - math.sqrt(math.max(R * R - (x - o.X) ^ 2 - (y - o.Y) ^ 2, 0))) end
		local ix, iy = o.X - s * 0.012, o.Y - 0.005 -- both look at you
		slab(add, head, ball, oval(ix, iy, 0.076, 0.076), 0.008, flat("2740BD"))
		slab(add, head, ball, oval(ix, iy, 0.066, 0.066), 0.014, flat("00B4FF"))
		slab(add, head, ball, oval(ix, iy, 0.033, 0.033), 0.02, flat("0B0B0D"))
		slab(add, head, ball, oval(ix + 0.026, iy + 0.028, 0.015, 0.015), 0.026, flat("FFFFFF"))
		for _, d in { -5, 22, 52, 80, 105 } do -- lashes
			local a = math.rad(d)
			local x, y = math.cos(a) * s, math.sin(a)
			add(head, Sculpt.shape():tube({ face(o.X + x * 0.16, o.Y + y * 0.16) + V(0, 0, -0.03), face(o.X + x * 0.245, o.Y + y * 0.235) + V(0, 0, -0.06) }, { 0.016, 0.004 }, 5), { color = BLACK, ink = 0 })
		end
		slab(add, head, face, oval(s * 0.53, 5.02, 0.085, 0.085), 0.012, flat("FB1400")) -- rouge
	end
	add(head, decal(function(q, w, out) return face(q, 4.86 + w) + V(0, 0, -out) end, 0.225, 0.17, 0.015), { color = BLACK, ink = 0 }) -- the hole behind the jaw
	for s = -1, 1, 2 do stroke(head, face, { { s * 0.24, 5.03 }, { s * 0.24, 4.84 }, { s * 0.235, 4.655 } }, 0.02, { color = BLACK, ink = 0 }) end -- the slots it slides in
	stroke(head, function(x, y) return face(x, y) + V(0, 0, -0.012) end, { { 0.37, 5.1 }, { 0.36, 5.03 }, { 0.2, 5.045 }, { -0.2, 5.045 }, { -0.36, 5.03 }, { -0.37, 5.1 } }, 0.017, { color = BLACK, ink = 0 })
	local lip = lined("FB1400", 0.016)
	slab(add, head, face, { { 0.25, 5.035 }, { 0.14, 5.1 }, { 0.05, 5.13 }, { 0, 5.11 }, { -0.05, 5.13 }, { -0.14, 5.1 }, { -0.25, 5.035 } }, 0.06, lip, nil, { 0, 5.06 })
	local function teeth(g, y0, y1, thick, goldAt)
		for i = -2, 2 do
			local x = i * 0.086
			slab(add, g, face, { { x - 0.038, y0 }, { x + 0.038, y0 }, { x + 0.038, y1 }, { x - 0.038, y1 } }, thick, i == goldAt and flat("F7E900") or flat("FFFFFF"))
		end
	end
	teeth(head, 4.965, 5.03, 0.035, -1) -- the gold one is on the viewer's right
	local jaw = group("jaw", CF(0, 4.95, 0), "head")
	slab(add, jaw, face, { { 0.215, 4.88 }, { 0.215, 4.72 }, { 0.17, 4.655 }, { -0.17, 4.655 }, { -0.215, 4.72 }, { -0.215, 4.88 } }, 0.065, lined("E9E0D1", 0.022), nil, { 0, 4.78 })
	teeth(jaw, 4.9, 4.95, 0.055)
	slab(add, jaw, face, { { 0.21, 4.9 }, { 0.12, 4.835 }, { 0, 4.815 }, { -0.12, 4.835 }, { -0.21, 4.9 } }, 0.1, lip, nil, { 0, 4.87 })

	-- the cap: backwards, crooked, its strap hole at the front and its brim out to one side
	local at = CF(0, 5.5, CAL_Z)
	local tilt = at * A(0.02, 0, 0.07) * at:Inverse()
	local function addC(g, shape, opts) add(g, shape:warp(function(p) return tilt * p end), opts) end
	addC(head, lathe(CAL_CAP, 0.92, 48, CAL_Z), lined("A7A6A7"))
	addC(head, lathe({ { 5.47, 0 }, { 5.471, 0.575 }, { 5.6, 0.59 }, { 5.601, 0 } }, 0.92, 48, CAL_Z), lined("767676", 0.028))
	addC(head, Sculpt.shape():blob(CF(0, 6.13, CAL_Z) * A(math.pi / 2, 0, 0), 0.07, 0.07, 0.035, 12), lined("767676", 0.015))
	local crown = skin(CAL_CAP, 0.92, 2, CAL_Z)
	local function arch(k) return { { -0.17 + 0.12 * k, 5.63 - 0.02 * (k - 1) }, { -0.17 + 0.12 * k, 5.7 }, { -0.17 + 0.08 * k, 5.7 + 0.075 * k }, { -0.17, 5.7 + 0.1 * k }, { -0.17 - 0.08 * k, 5.7 + 0.075 * k }, { -0.17 - 0.12 * k, 5.7 }, { -0.17 - 0.12 * k, 5.63 - 0.02 * (k - 1) } } end
	slab(addC, head, crown, arch(1.25), 0.014, { color = BLACK, ink = 0 }, nil, { -0.17, 5.71 })
	slab(addC, head, crown, arch(1), 0.022, flat("E9E0D1"), nil, { -0.17, 5.71 })
	local out = CF(0, 5.56, CAL_Z) * A(0, math.rad(-125), 0) * A(0.14, 0, 0) -- -Z runs out along the brim: to his right, and back
	local bp, br = {}, {}
	for i, q in { { 0.3, 0.42 }, { 0.6, 0.44 }, { 0.85, 0.42 }, { 1.0, 0.36 }, { 1.1, 0.25 }, { 1.15, 0.12 }, { 1.165, 0 } } do bp[i], br[i] = out * V(0, 0, -q[1]), q[2] end
	addC(head, Sculpt.shape():tube(bp, br, 24, 0.17):warp(function(p)
		local q = out:PointToObjectSpace(p)
		return out * V(q.X, q.Y - 0.5 * q.X * q.X, q.Z) -- bent like a brim is
	end), lined("767676", 0.022))

	for s = -1, 1, 2 do
		local L = s < 0 and "L" or "R"
		-- arms: pinstriped noodles out of short wide sleeves
		local p, r = spline({ { s * 0.4, 4.36, 0, 0.1 }, { s * 0.66, 3.9, 0.04, 0.105 }, { s * 0.82, 3.35, 0.04, 0.105 }, { s * 0.87, 2.85, -0.03, 0.1 }, { s * 0.88, 2.35, -0.12, 0.09 } }, 40)
		local arm, fore = group("arm" .. L, CF(p[1]), "torso"), group("fore" .. L, CF(p[21]), "arm" .. L)
		add(arm, pinstripe(link(p, r, 1, 21, false, true, 16, 0)), lined("FF7800", 0.028))
		add(fore, pinstripe(link(p, r, 21, 41, true, false, 16, 0)), lined("FF7800", 0.028))
		local sp, sr = spline({ { s * 0.3, 4.44, 0, 0.15 }, { s * 0.55, 4.16, 0.01, 0.2 }, { s * 0.73, 3.74, 0.03, 0.225 } }, 12)
		local cols = {}
		for i = 1, #sp do cols[i] = i >= #sp - 1 and rgb("0000C8") or rgb("0000FF") end
		add(arm, Sculpt.shape():tube(sp, sr, 18, 1, cols), blue)
		-- a cartoon's glove: a rolled cuff, a fat palm, three fingers and a thumb
		local cf = CFrame.lookAt(p[41], p[41] + V(-s * 0.12, -1, -0.2), V(0, 0, -1)) * A(0, 0, s * 0.6) -- -Z to the fingertips, +Y forward and a little in
		local G = 1.3
		add(fore, hoop(cf, 0.13, 0.065, 18), white)
		add(fore, Sculpt.shape():blob(cf * CF(0, 0, -0.24 * G), 0.14 * G, 0.2 * G, 0.25 * G, 18, 0.2), white)
		for f = -1, 1 do add(fore, Sculpt.shape():blob(cf * CF(0, (f * 0.115 + 0.01) * G, -0.48 * G) * A(f * 0.12, 0, 0), 0.09 * G, 0.075 * G, 0.17 * G, 12), white) end
		add(fore, Sculpt.shape():blob(cf * CF(0, 0.23 * G, -0.22 * G) * A(0.7, 0, 0), 0.075 * G, 0.075 * G, 0.17 * G, 12), white)

		-- legs, and basketball boots with red toes and laces
		local q, w = spline({ { s * 0.28, 2.6, 0, 0.17 }, { s * 0.3, 1.95, -0.02, 0.155 }, { s * 0.3, 1.35, -0.04, 0.135 }, { s * 0.29, 0.9, -0.01, 0.12 }, { s * 0.29, 0.45, 0.03, 0.11 } }, 40)
		add(group("leg" .. L, CF(q[1])), pinstripe(link(q, w, 1, 21, false, true, 16, 0)), lined("FF7800", 0.028))
		local shin = group("shin" .. L, CF(q[21]), "leg" .. L)
		add(shin, pinstripe(link(q, w, 21, 41, true, false, 16, 0)), lined("FF7800", 0.028))
		local ft = CF(s * 0.29, 0, 0.03) * A(0, -s * 0.28, 0)
		add(shin, Sculpt.shape():tube({ ft * V(0, 0.2, 0), ft * V(0, 0.4, 0), ft * V(0, 0.6, 0.01), ft * V(0, 0.64, 0.01) }, { 0.19, 0.17, 0.175, 0.15 }, 18), white)
		local function sole(shape) return shape:warp(function(v) return v.Y < 0.02 and V(v.X, 0.02, v.Z) or v end) end
		add(shin, sole(Sculpt.shape():blob(ft * CF(0, 0.14, -0.2), 0.2, 0.19, 0.42, 20, 0.2)), white)
		add(shin, sole(Sculpt.shape():blob(ft * CF(0, 0.13, -0.5), 0.205, 0.17, 0.2, 18)), { color = rgb("FF1E00"), ink = 0.02, inkColor = rgb("9E9E9E") })
		for i = 0, 2 do
			local lace = ft * CF(0, 0.44 - i * 0.075, -0.17 - i * 0.055)
			add(shin, Sculpt.shape():tube({ lace * V(-0.09, 0, 0), lace * V(0.09, 0, 0) }, { 0.022, 0.022 }, 6), { color = rgb("FF1E00"), ink = 0 })
		end
	end
	return groups, V(2, 6.15, 1.4)
end

------------------------------------------------------------------ THE BLACK KING
--[[ The kids' own Black King, after the four prototypings before Bec (the Flash at page 3701, act-4/01801: full front at
1:06, his crown close up at 1:03 and 1:48, the White King, the same build in negative, at 1:29). Measured with his crown's
cross at 14.5 studs: chin 10.2 (the head hangs forward, so it is built a little longer than it is drawn); crown band 12.45 to 13.2; shawl 6.9 wide with its point at 9.6; the vest's hem about 6;
sceptre 8.9 to 16.1; cap tips to 17.6.
Signature shapes: the two-lobed crown on a barber's-pole band; four cap points, no two alike (a rook's mouth, a ringed
horn, a spotted hook, a banded curl); the open striped vest; one arm held high with the sceptre; tentacles out of his sides.
Breaks: the raised arm, the tentacles, the spikes on the shawl, legs planted wide. Asymmetry: one arm and a stump, a scar
over one eye, a sword hilt still standing in his side, amber one side of the shirt and green the other. Attitude: he
looms, head hung forward over you. The frame cuts off below the knee: the feet are the plain oval every carapacian has. ]]
U.KINGS = { {} }
local kingParts
do
	local KZ, KHEAD_D = -1.95, 0.95
	local KHEAD = { { 10.2, 0 }, { 10.24, 0.32 }, { 10.42, 0.72 }, { 10.85, 1.15 }, { 11.5, 1.5 }, { 12.4, 1.68 }, { 13.0, 1.74 }, { 13.3, 1.6 }, { 13.4, 0 } }
	local KBODY_D, KBOXY = 0.66, 2.5
	local KBODY = { { 5.4, 0 }, { 5.45, 1.7 }, { 5.8, 2.25 }, { 6.6, 2.5 }, { 8.0, 2.65 }, { 9.5, 2.95 }, { 10.6, 3.1 }, { 11.3, 2.8 }, { 11.9, 1.8 }, { 12.1, 0 } }
	local SHAWL = { { 9.3, 3.05 }, { 10.2, 3.5 }, { 10.9, 3.8 }, { 11.5, 3.5 }, { 12.0, 2.8 }, { 12.45, 1.95 }, { 12.7, 1.6 } }
	local PURPLE, PLUM = rgb("CF23E8"), rgb("8E1AD8")
	local PINK, ROSE = rgb("FF2ACB"), rgb("FF6CE6")
	local AMB, GOLD, LEAF, MOSS = rgb("F3980C"), rgb("FFB400"), rgb("37BB28"), rgb("29A01C")

	-- clean-edged stripes: colours a shape lofted n round by the mesh's own columns (or, along = true, by its rings), every so many
	local function striped(shape, n, every, c1, c2, along)
		for _, q in shape.T do
			local i = q[1] - 1
			q.c = math.floor((along and math.floor(i / n) or i % n) / every) % 2 == 0 and c1 or c2
		end
		return shape
	end
	-- cloth hung round him from angle a0 to a1 (degrees from dead front, + towards his right hand): straight from a top edge to a hem
	local function around(deg, r, sq, y)
		local a = math.rad(deg)
		local k = r * boxy(a, KBOXY)
		return V(math.sin(a) * k, y, -math.cos(a) * k * sq)
	end
	local function hang(n, a0, a1, topY, topR, hem, hemR, sq)
		return sail(n, function(t)
			local d = a0 + (a1 - a0) * t
			return around(d, topR, sq, topY), around(d, hemR, sq, lerpKeys(hem, d))
		end, 0.06)
	end

	function kingParts()
		local groups = {}
		local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
		local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
		local shell = { color = BLACK, ink = 0.075 }
		local chalk = { color = WHITE, ink = 0, facing = PAPER }
		local function dyed(c, w) return { color = c, ink = w or 0.05, inkColor = ink(c) } end

		local torso = group("torso", CF(0, 5.8, 0))
		add(torso, lathe(KBODY, KBODY_D, 32, 0, KBOXY), shell)

		-- the shirt: pink stripes, then amber on his right and green on his left, the hem in points
		local ZIG = {}
		for i = 0, 12 do ZIG[i + 1] = { i * 15, i % 2 == 0 and 1 or 0.72 } end
		add(torso, drape(KBODY, KBODY_D, function() return 0 end, KBOXY, ZIG, 9.0, 2.6, 0.07, 72, 5):paint(function(c)
			local d = math.deg(math.atan2(c.X, -c.Z / KBODY_D))
			local alt = math.floor((d + 360) / 10) % 2 == 0
			if d > 0 then return alt and AMB or GOLD end
			return alt and LEAF or MOSS
		end), dyed(GOLD))
		add(torso, striped(drape(KBODY, KBODY_D, function() return 0 end, KBOXY, { { 0, 1 }, { 180, 1 } }, 11.4, 2.55, 0.11, 72, 3), 72, 2, PINK, ROSE), dyed(PINK))

		-- the vest: open down the front, red and orange, longest at the opening, bound in a darker red
		local HEM = { { 27, 5.5 }, { 48, 5.75 }, { 70, 6.25 }, { 90, 6.1 }, { 112, 6.7 }, { 135, 6.3 }, { 158, 6.75 }, { 180, 6.35 }, { 202, 6.8 }, { 225, 6.4 }, { 250, 6.75 }, { 270, 6.15 }, { 290, 6.2 }, { 312, 5.5 }, { 334, 4.85 } }
		add(torso, striped(hang(90, 27, 334, 11.6, 2.9, HEM, 4.5, 0.68), 6, 3, RED, ORANGE, true), { color = RED, ink = 0.05, inkColor = BLOOD })
		local bp, br = curve(100, function(t) -- the binding: down one edge of the opening, round the hem, up the other
			if t < 0.15 then local u = t / 0.15 return around(27, 2.9, 0.68, 11.6):Lerp(around(27, 4.5, 0.68, 5.5), u), 0.075 end
			if t > 0.85 then local u = (t - 0.85) / 0.15 return around(334, 4.5, 0.68, 4.85):Lerp(around(334, 2.9, 0.68, 11.6), u), 0.075 end
			local d = 27 + 307 * (t - 0.15) / 0.7
			return around(d, 4.5, 0.68, lerpKeys(HEM, d)), 0.075
		end)
		add(torso, Sculpt.shape():tube(bp, br, 5), { color = BLOOD, ink = 0 })
		for s = -1, 1, 2 do -- its short sleeves, flared and cut square
			local p, r = spline({ { s * 2.7, 11.0, 0, 0.95 }, { s * 3.8, 10.85, 0, 1.0 }, { s * 4.7, 10.45, -0.03, 1.1 }, { s * 5.3, 10.15, -0.05, 1.22 } }, 9)
			add(torso, striped(Sculpt.shape():tube(p, r, 20, 0.95), 20, 1, RED, ORANGE), { color = RED, ink = 0.05, inkColor = BLOOD })
			add(torso, hoop(CFrame.lookAt(p[10], p[10] + (p[10] - p[9])), 1.21, 0.07, 22), { color = BLOOD, ink = 0 })
		end

		-- the shawl: a fat roll round the neck and a wrap over both shoulders to a point on the chest (a mesh of its own: one mesh holds 20,000 triangles)
		local shawl = group("shawl", CF(0, 11, 0), "torso")
		local WRAP = { { 0, 1 }, { 18, 0.86 }, { 45, 0.64 }, { 80, 0.54 }, { 108, 0.38 }, { 180, 0.38 } }
		local function sag(y) return -0.25 * math.max(0, y - 10.5) end
		add(shawl, drape(SHAWL, 0.64, sag, 2.2, WRAP, 12.6, 3.1, 0, 48, 10), dyed(PURPLE, 0.06))
		for _, f in { 0.5, 0.68, 0.85 } do -- its folds run round with the edge, down to the point
			local p, r = curve(40, function(t)
				local d = -120 + 240 * t
				local y = 12.6 - 3.1 * f * lerpKeys(WRAP, math.abs(d))
				local a = math.rad(d - 90)
				local k = (lerpKeys(SHAWL, y) + 0.015) * boxy(a, 2.2)
				return V(math.cos(a) * k, y, math.sin(a) * k * 0.64 + sag(y)), 0.075 * math.sin(math.pi * (0.04 + 0.92 * t))
			end)
			add(shawl, Sculpt.shape():tube(p, r, 5), { color = PLUM, ink = 0 })
		end
		add(shawl, hoop(CF(0, 12.0, -0.6) * A(math.pi / 2 + 0.32, 0, 0), 1.75, 0.42, 30), dyed(PURPLE, 0.06))
		-- the spikes standing out of it: three towards the sceptre, two the other side
		for _, q in { { 2.0, 12.15, -0.7, 0.9, 1.1 }, { 3.0, 11.75, -0.3, 1.3, 0.75 }, { 3.35, 11.4, 0.45, 1.25, 0.5 }, { -2.2, 12.1, -0.55, -0.85, 0.85 }, { -3.2, 11.6, -0.2, -1.15, 0.65 } } do
			add(shawl, tubeOf({ { q[1], q[2] - 0.15, q[3], 0.34 }, { q[1] + q[4] * 0.55, q[2] + q[5] * 0.4, q[3], 0.2 }, { q[1] + q[4], q[2] + q[5], q[3], 0 } }, 6, 9), shell)
		end
		-- the black pendant at the point: a shield with a cross on it, hung by two prongs
		local pz = -2.42
		local SHIELD = { { -0.26, 0.42 }, { 0.26, 0.42 }, { 0.46, 0.05 }, { 0.34, -0.28 }, { 0, -0.52 }, { -0.34, -0.28 }, { -0.46, 0.05 } }
		local function plate(outline, x, y, z, thick)
			local a, b = {}, {}
			for i, q in outline do a[i], b[i] = V(x + q[1], y + q[2], z), V(x + q[1], y + q[2], z - thick) end
			return Sculpt.shape():loft({ { cf = CF(x, y, z), pts = a }, { cf = CF(x, y, z - thick), pts = b } }, #outline)
		end
		add(shawl, plate(SHIELD, 0, 9.75, pz, 0.2), shell)
		for s = -1, 1, 2 do add(shawl, tubeOf({ { s * 0.1, 10.1, pz - 0.08, 0.06 }, { s * 0.1, 10.5, pz - 0.05, 0.06 } }, 4, 8), { color = BLACK, ink = 0.03 }) end
		local BAR = { { -0.2, 0.035 }, { 0.2, 0.035 }, { 0.2, -0.035 }, { -0.2, -0.035 } }
		local POST = { { -0.035, 0.2 }, { 0.035, 0.2 }, { 0.035, -0.2 }, { -0.035, -0.2 } }
		add(shawl, plate(BAR, 0, 9.82, pz - 0.2, 0.03), chalk)
		add(shawl, plate(BAR, 0, 9.58, pz - 0.2, 0.03), chalk)
		add(shawl, plate(POST, 0, 9.76, pz - 0.2, 0.03), chalk)

		-- the sword the crow brought with it, up to the hilt in his left side
		local hilt = CFrame.lookAt(V(-2.75, 7.95, -2.2), V(0.35, 8.25, -3.3)) -- -Z runs from the wound out to the pommel
		local hl = (V(0.35, 8.25, -3.3) - V(-2.75, 7.95, -2.2)).Magnitude
		local function rod(z0, z1, r0, r1) return Sculpt.shape():tube({ hilt * V(0, 0, -z0), hilt * V(0, 0, -z1) }, { r0, r1 }, 16) end
		add(torso, rod(-0.6, 1.5, 0.13, 0.13), chalk)
		add(torso, rod(0, 0.12, 0.52, 0.52), shell)
		add(torso, rod(1.5, 1.62, 0.72, 0.72), chalk)
		add(torso, rod(1.62, hl - 0.15, 0.3, 0.36), shell)
		add(torso, rod(hl - 0.15, hl, 0.62, 0.62), shell)

		-- the stump of his left arm, cut off square
		add(torso, Sculpt.shape():tube({ V(-4.0, 10.75, 0), V(-5.4, 10.1, -0.05), V(-6.2, 9.65, -0.1) }, { 0.5, 0.52, 0.55 }, 16), shell)

		-- the head
		local head = group("head", CF(0, 11.6, -1.0), "torso")
		add(head, lathe(KHEAD, KHEAD_D, 40, KZ), shell)
		local function face(x, y, out) return V(x, y, frontZ(KHEAD, KHEAD_D, x, y) + KZ - (out or 0)) end
		local function stroke(x0, y0, x1, y1, w)
			local p, r = curve(14, function(t) return face(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, 0.015), t % 1 == 0 and 0 or w * math.sin(math.pi * (0.12 + 0.76 * t)) end)
			add(head, Sculpt.shape():tube(p, r, 8), chalk)
		end
		stroke(0.76, 12.4, 0.62, 10.85, 0.08) -- the scar
		stroke(1.24, 11.92, 0.3, 11.74, 0.07)
		stroke(-0.48, 11.64, -1.3, 11.86, 0.085)
		for s = -1, 1, 2 do -- the tufts at his jaw
			for _, q in { { 12.35, 2.25, 11.75 }, { 11.95, 1.95, 11.3 } } do
				add(head, tubeOf({ { s * 1.3, q[1], KZ + 0.1, 0.34 }, { s * (q[2] - 0.25), q[1] - 0.15, KZ, 0.2 }, { s * q[2], q[3], KZ - 0.05, 0 } }, 10, 10, 0.6), shell)
			end
		end
		-- the crown's band: a barber's pole, wound so the stripes slant (the mesh is wound with them, so their edges are clean)
		local band, TWIST = {}, 7.5
		for i = 0, 8 do
			local puff = 1.84 + 0.17 * math.sin(math.pi * i / 8)
			band[i + 1] = { cf = CF(0, 12.45 + i * 0.094, 0) * A(math.pi / 2, 0, 0) * A(0, 0, -math.rad(i * TWIST * 0.5)), rx = puff, ry = puff }
		end
		add(head, Sculpt.shape():loft(band, 48):paint(function(c)
			local a = math.deg(math.atan2(c.Z, c.X)) + (c.Y - 12.45) / 0.094 * TWIST * 0.5
			return math.floor((a + 720) / 22.5) % 2 == 0 and WHITE or BLACK
		end):warp(function(p) return V(p.X, p.Y, p.Z * KHEAD_D) end):place(CF(0, 0, KZ), 1), { color = BLACK, ink = 0.05 })
		-- the crown: two fat lobes, each drawn round in white, a cross between them and a five-sided stone under it
		add(head, lathe({ { 13.1, 1.75 }, { 13.6, 1.8 }, { 14.2, 1.4 }, { 14.5, 0 } }, KHEAD_D, 32, KZ), { color = BLACK, ink = 0 })
		for s = -1, 1, 2 do
			local c, rx, ry, rz = V(s * 0.95, 13.6, KZ), 1.12, 1.32, 1.42
			add(head, Sculpt.shape():blob(CF(c), rx, ry, rz, 22), shell)
			local p, r = curve(30, function(t)
				local a = math.rad(-14 + 172 * t)
				return c + V(s * math.cos(a) * rx * 0.93, math.sin(a) * ry * 0.93, -rz * 0.37 - 0.03), 0.085 * math.sin(math.pi * (0.06 + 0.88 * t)) ^ 0.5
			end)
			add(head, Sculpt.shape():tube(p, r, 8), chalk)
		end
		local cz = KZ - 1.42
		add(head, tubeOf({ { 0, 13.3, KZ - 1.0, 0.2 }, { 0, 14.0, KZ - 1.2, 0.17 }, { 0, 14.35, KZ - 1.3, 0.13 } }, 8, 10), { color = BLACK, ink = 0.04 })
		add(head, plate({ { -0.1, 0.46 }, { 0.1, 0.46 }, { 0.1, -0.42 }, { -0.1, -0.42 } }, 0, 14.22, cz, 0.12), chalk)
		add(head, plate({ { -0.33, 0.1 }, { 0.33, 0.1 }, { 0.33, -0.1 }, { -0.33, -0.1 } }, 0, 14.32, cz, 0.12), chalk)
		add(head, plate({ { 0, 0.2 }, { 0.2, 0.05 }, { 0.13, -0.17 }, { -0.13, -0.17 }, { -0.2, 0.05 } }, 0, 13.42, KZ - 1.78, 0.1), chalk)

		-- the harlequin's cap over the crown: four points, each its own thing
		local function point(name, ctrl, n, flat, cols)
			for _, c in ctrl do c[3] += KZ end
			local p, r = spline(ctrl, n)
			local g = group(name, CF(p[1]), "head")
			add(g, Sculpt.shape():tube(p, r, 14, flat, cols), shell)
			return g, p, r
		end
		-- towards the sceptre, low: a short stub with a mouth like a rook's
		local g3, p3 = point("cap3", { { 0.9, 13.9, 0.35, 0.75 }, { 1.7, 14.25, 0.3, 0.68 }, { 2.35, 14.7, 0.25, 0.66 }, { 2.75, 15.05, 0.22, 0.86 } }, 24, 1)
		local mouth = CFrame.lookAt(p3[25], p3[25] + (p3[25] - p3[24]))
		add(g3, hoop(mouth, 0.84, 0.07, 28), { color = WHITE, ink = 0 })
		-- the tall horn, ringed in white, white all down its inner side
		local RINGS = {}
		for i = 1, 41 do RINGS[i] = (i % 8 == 0 and i < 38) and WHITE or BLACK end
		local g2 = point("cap2", { { 0.42, 14.1, 0.3, 0.85 }, { 0.62, 15.3, 0.34, 0.68 }, { 1.15, 16.4, 0.36, 0.5 }, { 1.85, 17.2, 0.34, 0.27 }, { 2.5, 17.65, 0.3, 0 } }, 40, 0.92, RINGS)
		add(g2, tubeOf({ { 0.0, 14.6, KZ + 0.02, 0.2 }, { 0.22, 15.45, KZ + 0.06, 0.3 }, { 0.78, 16.5, KZ + 0.14, 0.24 }, { 1.55, 17.25, KZ + 0.24, 0.13 }, { 2.3, 17.62, KZ + 0.28, 0 } }, 30, 12), chalk)
		-- the hook on the other side: white inside the curl, white spots down the back of it
		local g4 = point("cap4", { { -0.55, 14.1, 0.25, 0.85 }, { -0.9, 15.3, 0.27, 0.72 }, { -1.5, 16.35, 0.28, 0.6 }, { -2.35, 16.85, 0.27, 0.45 }, { -3.1, 16.75, 0.25, 0.25 }, { -3.65, 16.25, 0.22, 0 } }, 40, 0.92)
		add(g4, tubeOf({ { -1.2, 14.7, KZ + 0.02, 0.12 }, { -1.42, 15.3, KZ + 0.04, 0.3 }, { -1.98, 16.05, KZ + 0.08, 0.3 }, { -2.65, 16.42, KZ + 0.14, 0.2 }, { -3.45, 16.3, KZ + 0.2, 0 } }, 30, 12), chalk)
		for _, q in { { -0.72, 15.35, 0.12 }, { -1.18, 16.2, 0.12 }, { -1.95, 16.95, 0.11 } } do
			add(g4, Sculpt.shape():blob(CF(q[1], q[2], KZ - 0.3), q[3], q[3], 0.14, 12), chalk)
		end
		-- low on that side: a fat curl in broad bands
		local BANDS = {}
		for i = 1, 33 do BANDS[i] = ((i >= 11 and i <= 16) or (i >= 22 and i <= 27)) and WHITE or BLACK end
		point("cap1", { { -0.9, 13.85, 0.3, 0.8 }, { -1.8, 14.45, 0.25, 0.75 }, { -2.65, 14.75, 0.2, 0.68 }, { -3.3, 14.35, 0.15, 0.5 }, { -3.6, 13.55, 0.1, 0 } }, 32, 0.95, BANDS)

		-- the one arm he has, held out and up
		local ap, ar = spline({ { 4.0, 10.75, 0, 0.52 }, { 5.6, 10.05, -0.15, 0.5 }, { 7.0, 9.45, -0.55, 0.5 }, { 7.65, 10.3, -0.95, 0.46 }, { 8.15, 11.3, -1.2, 0.4 } }, 40)
		add(group("arm", CF(ap[1]), "torso"), link(ap, ar, 1, 21, false, true, 12, 0), shell)
		add(group("fore", CF(ap[21]), "arm"), link(ap, ar, 21, 41, true, false, 12, 0), shell)
		local hand = group("hand", CF(ap[41]), "fore")
		local foot0, top0 = V(8.75, 8.9, -1.75), V(7.85, 15.0, -1.75)
		local staff = CFrame.lookAt(V(8.38, 11.75, -1.75), top0) -- -Z runs up to the orb
		add(hand, Sculpt.shape():blob(staff * CF(0.1, 0.42, 0.05), 0.42, 0.36, 0.66, 18), shell) -- the palm, behind the staff
		for f = 0, 3 do -- long bony fingers wrapped round it, a white line along each
			local z = 0.42 - f * 0.29
			local p, r = {}, {}
			for i = 0, 10 do
				local a = math.rad(100 - i * 27)
				p[i + 1], r[i + 1] = staff * V(math.cos(a) * 0.36, math.sin(a) * 0.36, z - i * 0.008), i == 10 and 0 or 0.135 - i * 0.004
			end
			add(hand, Sculpt.shape():tube(p, r, 10), { color = BLACK, ink = 0.04 })
			local q, w = {}, {}
			for i = 0, 6 do
				local a = math.rad(20 - i * 25)
				q[i + 1], w[i + 1] = staff * V(math.cos(a) * 0.5, math.sin(a) * 0.5, z), 0.035 * math.sin(math.pi * (0.1 + 0.8 * i / 6))
			end
			add(hand, Sculpt.shape():tube(q, w, 6), chalk)
		end
		add(hand, tubeOf({ { 0.4, 0.4, 0.3, 0.17 }, { 0.5, 0, -0.15, 0.15 }, { 0.2, -0.38, -0.6, 0.11 }, { 0.05, -0.42, -0.72, 0 } }, 12, 10):place(staff, 1), { color = BLACK, ink = 0.04 })

		-- the sceptre: a chessman's stem, a flared head set round with pearls, and Skaia's own globe on top
		local hi, lo = (top0 - staff.Position).Magnitude, -(foot0 - staff.Position).Magnitude
		local function up(y) return V(0, 0, -y) end
		local STEM = { { lo, 0.2 }, { lo + 0.5, 0.15 }, { 0, 0.17 }, { hi - 1.75, 0.2 }, { hi - 1.72, 0.34 }, { hi - 1.55, 0.36 }, { hi - 1.5, 0.27 }, { hi - 1.3, 0.3 }, { hi - 0.5, 0.52 }, { hi - 0.1, 0.68 }, { hi, 0.62 } }
		local sp, sr = {}, {}
		for i, q in STEM do sp[i], sr[i] = staff * up(q[1]), q[2] end
		add(hand, Sculpt.shape():tube(sp, sr, 18), shell)
		add(hand, Sculpt.shape():blob(staff * CF(up(lo - 0.1)), 0.3, 0.3, 0.3, 14), shell)
		add(hand, hoop(staff * CF(up(hi - 1.62)), 0.37, 0.035, 22), { color = WHITE, ink = 0 })
		for i = 0, 5 do
			local a = i / 6 * TAU + 0.3
			add(hand, Sculpt.shape():blob(staff * CF(math.cos(a) * 0.86, math.sin(a) * 0.86, -(hi - 0.32)), 0.25, 0.25, 0.25, 10), { color = rgb("D8D8DC"), ink = 0.04, inkColor = rgb("77777E") })
		end
		local globe = staff * CF(up(hi + 0.58))
		local ball = {} -- cloud and sky in spirals, as Skaia is drawn: a sphere wound as it is lofted
		for i = 0, 18 do
			local q = i / 18 * math.pi
			ball[i + 1] = { cf = globe * CF(0, 0, -math.cos(q) * 0.72) * A(0, 0, i * 0.4), rx = math.sin(q) * 0.72, ry = math.sin(q) * 0.72 }
		end
		ball[1].rx, ball[1].ry, ball[19].rx, ball[19].ry = 0, 0, 0, 0
		local sky = Sculpt.shape():loft(ball, 24)
		for _, q in sky.T do -- the first vertex is the tip; each ring's 24 follow it
			local at = (q[1] == 1 and q[2] or q[1]) - 2
			q.c = (at % 24) % 6 < 3 and WHITE or rgb("29B6FF")
		end
		add(hand, sky, { color = rgb("29B6FF"), ink = 0.04, inkColor = rgb("1677C8") })
		-- the princess's tentacles, out of holes in the vest, as wide as the sceptre and wider
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local cuff = CFrame.lookAt(V(s * 4.3, 7.52, -0.32), V(s * 5.6, 7.5, -0.5))
			add(torso, Sculpt.shape():tube({ cuff * V(0, 0, 0.3), cuff * V(0, 0, 0), cuff * V(0, 0, -0.16), cuff * V(0, 0, -0.3) }, { 0.74, 0.8, 0.78, 0.55 }, 22), shell)
			local ctrl = { { 3.6, 7.55, -0.25, 0.5 }, { 5.6, 7.45, -0.5, 0.5 }, { 7.9, 7.1, -0.7, 0.47 }, { 10.2, 7.5, -0.6, 0.42 }, { 12.0, 8.7, -0.4, 0.35 }, { 12.6, 10.1, -0.2, 0.28 }, { 11.8, 11.0, 0, 0.21 }, { 10.8, 10.5, 0.1, 0.14 }, { 11.2, 9.8, 0.1, 0 } }
			if s < 0 then -- his left one runs lower and curls under
				ctrl = { { 3.6, 7.55, -0.25, 0.5 }, { 5.6, 7.7, -0.5, 0.5 }, { 7.8, 8.1, -0.7, 0.47 }, { 10.0, 7.7, -0.6, 0.42 }, { 11.6, 6.4, -0.4, 0.35 }, { 12.0, 4.9, -0.2, 0.28 }, { 11.0, 4.0, 0, 0.21 }, { 10.0, 4.6, 0.1, 0.14 }, { 10.5, 5.3, 0.1, 0 } }
			end
			for _, c in ctrl do c[1] *= s end
			local p, r = spline(ctrl, 64)
			local cut = { 1, 15, 29, 42, 65 }
			for i = 1, 4 do add(group("tent" .. L .. i, CF(p[cut[i]]), i == 1 and "torso" or "tent" .. L .. (i - 1)), link(p, r, cut[i], cut[i + 1], i > 1, i < 4, 12, 0), shell) end
		end

		-- the robe: a long skirt before and behind, and the cape down his back
		local function folds(shape) for _, q in shape.T do q.c = math.floor((q[1] - 1) / 6) % 9 < 2 and PLUM or PURPLE end return shape end
		local skirt = group("skirt", CF(0, 6.1, 0), "torso")
		add(skirt, folds(hang(38, -52, 52, 6.15, 2.42, { { -52, 2.2 }, { -30, 1.3 }, { 0, 1.0 }, { 30, 1.35 }, { 52, 2.1 } }, 3.1, 0.72)), dyed(PURPLE, 0.06))
		local cape = group("cape", CF(0, 11.4, 1.6), "torso")
		add(cape, folds(hang(56, 104, 256, 12.3, 2.5, { { 104, 1.5 }, { 125, 0.75 }, { 150, 0.95 }, { 180, 0.5 }, { 210, 0.95 }, { 235, 0.75 }, { 256, 1.5 } }, 5.0, 0.95)), dyed(PURPLE, 0.06))

		-- legs planted wide, turned like a chessman at the knee
		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local p, r = spline({ { s * 1.7, 6.0, 0.1, 0.95 }, { s * 2.6, 4.7, -0.15, 0.85 }, { s * 3.35, 3.3, -0.35, 0.66 }, { s * 3.75, 1.9, -0.1, 0.6 }, { s * 4.0, 0.5, 0.15, 0.62 } }, 40)
			add(group("leg" .. L, CF(p[1])), link(p, r, 1, 21, false, true, 12, 0), shell)
			local shin = group("shin" .. L, CF(p[21]), "leg" .. L)
			add(shin, link(p, r, 21, 41, true, false, 12, 0), shell)
			local knee = CFrame.lookAt(p[24], p[25])
			add(shin, Sculpt.shape():tube({ knee * V(0, 0, 0.2), knee * V(0, 0, 0.1), knee * V(0, 0, -0.1), knee * V(0, 0, -0.2) }, { 0.7, 0.86, 0.86, 0.68 }, 22), shell)
			add(shin, hoop(knee, 0.88, 0.04, 20), { color = WHITE, ink = 0 })
			local sole = CF(s * 4.05, 0, 0) * A(0, -s * 0.35, 0)
			add(shin, Sculpt.shape():blob(sole * CF(0, 0.52, -0.55), 0.86, 0.56, 1.5, 22, 0.3):warp(function(q) return V(q.X, math.max(q.Y, 0.04), q.Z) end), shell)
		end
		return groups, V(7, 14.5, 4)
	end
end

------------------------------------------------------------------ BRO AND SNOWMAN
--[[ plate(): slab() for anything big enough to feel the body's curve: the outline is run in close steps and the face laid
down in rings, so a coat front bends round her instead of cutting through. seam(): a line of one width laid on a surface. ]]
local function plate(add, g, surf, pts, thick, opts, centre)
	local c, edge = centre, {}
	for i, a in pts do
		local b = pts[i % #pts + 1]
		for k = 0, 4 do table.insert(edge, { a[1] + (b[1] - a[1]) * k / 5, a[2] + (b[2] - a[2]) * k / 5 }) end
	end
	local at, o = surf(c[1], c[2]), outward(surf, c[1], c[2])
	local core = CF(at - o * 0.5)
	local rings = { { cf = CF(at + o * thick), rx = 0, ry = 0 } }
	for k = 1, 6 do
		local f, ring = math.min(k, 5) / 5, {}
		for i, q in edge do
			local x, y = c[1] + (q[1] - c[1]) * f, c[2] + (q[2] - c[2]) * f
			ring[i] = surf(x, y) + outward(surf, x, y) * (k == 6 and -0.03 or thick)
		end
		rings[k + 1] = { cf = core, pts = ring }
	end
	add(g, Sculpt.shape():loft(rings, #edge), opts)
end
local function seam(add, g, surf, pts, out, w, opts)
	local p, r = {}, {}
	for i = 1, #pts - 1 do
		local n = math.max(2, math.ceil((V(pts[i + 1][1], pts[i + 1][2]) - V(pts[i][1], pts[i][2])).Magnitude / 0.08))
		for k = 0, i == #pts - 1 and n or n - 1 do
			local x, y = pts[i][1] + (pts[i + 1][1] - pts[i][1]) * k / n, pts[i][2] + (pts[i + 1][2] - pts[i][2]) * k / n
			table.insert(p, surf(x, y) + outward(surf, x, y) * out)
			table.insert(r, w)
		end
	end
	add(g, Sculpt.shape():tube(p, r, 6), opts)
end
-- A lathe profile run through a smooth curve, m steps to each stretch of it (its two closing points stay as they are).
local function smooth(profile, m)
	local ctrl = {}
	for i = 2, #profile - 1 do ctrl[i - 1] = { profile[i][1], 0, 0, profile[i][2] } end
	local p, r = spline(ctrl, (#ctrl - 1) * m)
	local out = { profile[1] }
	for i = 1, #p do table.insert(out, { p[i].X, r[i] }) end
	table.insert(out, profile[#profile])
	return out
end
-- A frame at p for something held: -Z along dir, +X back towards the wrist.
local function held(p, dir, wrist)
	local z = -dir.Unit
	local x = wrist - p
	x = (x - z * x:Dot(z)).Unit
	return CFrame.fromMatrix(p, x, z:Cross(x), z)
end

--[[ BRO, Dave's guardian (act5act2 02766 full length in colour, 02871 head on, 02874 his glove and the sword's grip, 02880 the
stance, 02883 his shades from inside, 02892 from behind). Measured: cap and head 26% of him (7.75 studs), shirt and belt 28%,
legs 41%; the head 0.6 as wide as it is tall; the shades 1.45 heads across; his feet half his height apart (02766).
Signature shapes: shades that end in points well clear of his face; hair swept up in a blade each side of the cap; black
trousers belling out over his shoes; the long pale sword. Breaks: the sword arm out from the shoulder, the guard up, the cap's
peak, daylight between the legs. Asymmetry: he is left-handed in every panel with the sword (02766, 02880, 02892), so it is in
his left, and the right is a fist held up in front. Attitude: planted, side on, not in a hurry. Face: nothing on it but the
shades, as drawn. White with a black line round him, as drawn; fingerless gloves, a white buckle, three eyelets a shoe. ]]
U.BRO = { {} }
local BRO_BLADE = V(-0.5, -0.72, -0.46).Unit -- which way the sword points at rest
local function broParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local function lined(hex, w) return { color = rgb(hex), ink = w or 0.038, inkColor = BLACK } end
	local skin_, shirt, hair = lined("FFFFFF"), lined("E6E6E6"), lined("FFFFFF", 0.032)
	local black = { color = BLACK, ink = 0.04 }
	local GREY, DARK = rgb("6E6D6A"), rgb("505050")
	local flatBlack = { color = BLACK, ink = 0 }

	-- shirt, belt and buckle; the trousers' seat stays with the legs
	local SHIRT = { { 3.74, 0 }, { 3.75, 0.72 }, { 3.9, 0.755 }, { 4.3, 0.73 }, { 4.75, 0.79 }, { 5.1, 0.87 }, { 5.3, 0.84 }, { 5.45, 0.68 }, { 5.55, 0.48 }, { 5.62, 0.32 }, { 5.63, 0 } }
	local D, K = 0.56, 2.5
	local hips = group("hips", CF(0, 3.5, 0))
	add(hips, lathe({ { 2.86, 0 }, { 2.87, 0.3 }, { 3.0, 0.56 }, { 3.3, 0.7 }, { 3.62, 0.71 }, { 3.63, 0 } }, 0.6, 40, 0, K), black)
	local BELT = { { 3.54, 0 }, { 3.541, 0.745 }, { 3.79, 0.745 }, { 3.791, 0 } }
	add(hips, lathe(BELT, 0.6, 44, 0, K), { color = DARK, ink = 0.03, inkColor = BLACK })
	plate(add, hips, skin(BELT, 0.6, K, 0), { { 0.17, 3.77 }, { 0.17, 3.56 }, { -0.17, 3.56 }, { -0.17, 3.77 } }, 0.05, lined("FFFFFF", 0.025), { 0, 3.665 })
	local torso = group("torso", CF(0, 3.7, 0))
	add(torso, lathe(SHIRT, D, 48, 0, K):warp(function(p) -- it hangs over the belt, a bit fuller at the back
		local f = math.clamp((4.2 - p.Y) / 0.45, 0, 1)
		return V(p.X, p.Y, p.Z * (1 + 0.08 * f))
	end), shirt)
	local chest = skin(SHIRT, D, K, 0)
	for _, q in { { 0.34, 3.95, 0.52, 4.35 }, { -0.4, 3.92, -0.5, 4.22 } } do -- two creases off the belt
		local p, r = curve(10, function(t) local x, y = q[1] + (q[3] - q[1]) * t, q[2] + (q[4] - q[2]) * t return chest(x, y) + V(0, 0, -0.012), 0.016 * (1 - t) end)
		add(torso, Sculpt.shape():tube(p, r, 6), flatBlack)
	end
	add(torso, Sculpt.shape():tube({ V(0, 5.4, 0.02), V(0, 5.62, -0.01), V(0, 5.95, -0.05) }, { 0.25, 0.235, 0.22 }, 20), skin_) -- his neck
	add(torso, hoop(CF(0, 5.6, -0.005) * A(math.pi / 2 + 0.1, 0, 0), 0.27, 0.036, 26), shirt) -- the neck of the shirt

	-- the head: long and narrow to a chin, and nothing on it but the shades
	local HEAD = smooth({ { 5.72, 0 }, { 5.73, 0.12 }, { 5.8, 0.24 }, { 5.95, 0.38 }, { 6.15, 0.51 }, { 6.4, 0.6 }, { 6.75, 0.635 }, { 7.1, 0.62 }, { 7.15, 0 } }, 3)
	local HD, HZ = 0.95, -0.08
	local head = group("head", CF(0, 5.75, -0.03), "torso")
	add(head, lathe(HEAD, HD, 44, HZ), skin_)
	for s = -1, 1, 2 do
		local function lens(out)
			return { V(0, 6.3, -0.745 - out), V(s * 0.3, 6.42, -0.69 - out), V(s * 0.62, 6.545, -0.585 - out), V(s * 0.93, 6.66, -0.43 - out), V(s * 0.66, 6.38, -0.55 - out), V(s * 0.4, 6.13, -0.655 - out), V(s * 0.2, 6.2, -0.72 - out) }
		end
		local mid = CF(s * 0.43, 6.36, -0.62)
		add(head, Sculpt.shape():loft({ { cf = mid * CF(0, 0, 0.03), pts = lens(-0.03) }, { cf = mid * CF(0, 0, -0.03), pts = lens(0.03) } }, 7), { color = BLACK, ink = 0.012 })
		add(head, Sculpt.shape():tube({ V(s * 0.72, 6.5, -0.5), V(s * 0.69, 6.46, -0.2), V(s * 0.66, 6.42, 0.1) }, { 0.035, 0.035, 0.03 }, 8), flatBlack) -- the arms, back into his hair
	end
	-- hair: a cap of it round the back, a blade swept up past the cap each side, and the ends sticking out behind
	add(head, lathe({ { 5.98, 0 }, { 6.0, 0.36 }, { 6.12, 0.52 }, { 6.4, 0.65 }, { 6.8, 0.685 }, { 7.04, 0.67 }, { 7.05, 0 } }, 0.9, 44, 0.04):warp(function(p)
		return p.Z < -0.12 and V(p.X * 0.93, p.Y, -0.12 + (p.Z + 0.12) * 0.55) or p -- off his face
	end), hair)
	for s = -1, 1, 2 do
		for _, q in {
			{ { 0.5, 6.02, 0.02, 0.2 }, { 0.72, 6.42, 0.08, 0.23 }, { 0.92, 6.9, 0.12, 0.14 }, { 1.06, 7.42, 0.14, 0 } }, -- the big one, up past the cap
			{ { 0.58, 6.7, -0.14, 0.15 }, { 0.7, 6.92, -0.12, 0.11 }, { 0.75, 7.16, -0.08, 0 } }, -- a tuft in front of it
			{ { 0.5, 6.12, 0.2, 0.22 }, { 0.86, 6.28, 0.3, 0.17 }, { 1.2, s > 0 and 6.78 or 6.7, 0.36, 0 } }, -- and under it, further out
			{ { 0.42, 5.98, 0.16, 0.19 }, { 0.72, 5.98, 0.26, 0.14 }, { 1.04, s > 0 and 6.2 or 6.28, 0.32, 0 } },
			{ { 0.46, 6.5, 0.42, 0.24 }, { 0.7, 6.5, 0.72, 0.17 }, { 0.84, 6.76, 1.0, 0 } }, -- round the back
			{ { 0.34, 6.2, 0.46, 0.22 }, { 0.5, 6.06, 0.72, 0.15 }, { 0.7, s > 0 and 6.2 or 6.08, 0.98, 0 } },
			{ { 0.22, 6.62, 0.52, 0.24 }, { 0.3, 6.5, 0.84, 0.17 }, { 0.36, s > 0 and 6.6 or 6.72, 1.16, 0 } },
			{ { 0.16, 6.1, 0.44, 0.2 }, { 0.22, 5.86, 0.62, 0.13 }, { 0.3, 5.72, 0.86, 0 } },
		} do
			for _, c in q do c[1] *= s end
			add(head, tubeOf(q, 14, 12, 0.55), hair)
		end
	end
	add(head, tubeOf({ { 0.02, 6.4, 0.5, 0.24 }, { -0.04, 6.22, 0.84, 0.16 }, { -0.1, 6.3, 1.16, 0 } }, 12, 12, 0.6), hair)

	-- the cap: a grey front, darker sides and back, a long peak
	local CAP = smooth({ { 6.94, 0 }, { 6.941, 0.7 }, { 7.05, 0.715 }, { 7.25, 0.7 }, { 7.45, 0.62 }, { 7.6, 0.49 }, { 7.7, 0.31 }, { 7.75, 0.12 }, { 7.76, 0 } }, 3)
	add(head, lathe(CAP, 1.02, 48, -0.02):paint(function(c)
		local a = math.deg(math.atan2(c.X, -(c.Z + 0.02) / 1.02))
		return math.abs(a) < 52.5 and GREY or DARK
	end), { color = GREY, ink = 0.032, inkColor = BLACK })
	add(head, Sculpt.shape():blob(CF(0, 7.76, -0.02) * A(math.pi / 2, 0, 0), 0.075, 0.075, 0.035, 12), { color = DARK, ink = 0.014, inkColor = BLACK })
	for s = -1, 1, 2 do -- the seams between the panels
		local a = math.rad(52.5) * s
		local p, r = curve(16, function(t)
			local y = 6.97 + 0.76 * t
			local R = lerpKeys(CAP, y) + 0.004
			return V(math.sin(a) * R, y, -0.02 - math.cos(a) * R * 1.02), 0.012
		end)
		add(head, Sculpt.shape():tube(p, r, 6), flatBlack)
	end
	local peak = CF(0, 7.02, -0.42) * A(-0.2, 0, 0) -- -Z runs out along it, and down a little
	local bp, br = {}, {}
	for i, q in { { 0, 0.62 }, { 0.3, 0.63 }, { 0.55, 0.6 }, { 0.74, 0.52 }, { 0.88, 0.4 }, { 0.97, 0.24 }, { 1.0, 0 } } do bp[i], br[i] = peak * V(0, 0, -q[1]), q[2] end
	add(head, Sculpt.shape():tube(bp, br, 28, 0.085):warp(function(p)
		local q = peak:PointToObjectSpace(p)
		return peak * V(q.X, q.Y - 0.42 * q.X * q.X, q.Z)
	end), { color = GREY, ink = 0.028, inkColor = BLACK })

	-- arms: long, out of wide sleeves
	local ARMS = {
		L = { { -0.7, 5.2, 0, 0.21 }, { -1.14, 5.02, 0.08, 0.19 }, { -1.58, 4.82, 0.1, 0.165 }, { -1.98, 4.72, -0.12, 0.16 }, { -2.36, 4.66, -0.38, 0.135 } },
		R = { { 0.7, 5.2, 0, 0.21 }, { 1.1, 4.74, 0.1, 0.19 }, { 1.36, 4.26, -0.08, 0.17 }, { 1.2, 4.5, -0.62, 0.16 }, { 0.92, 4.86, -1.02, 0.135 } },
	}
	for L, ctrl in ARMS do
		local low, p = limb(group, add, "arm" .. L, "fore" .. L, "torso", ctrl, skin_)
		local arm = groups[#groups - 1]
		local a, b = p[1], p[11]
		local d = (p[15] - p[3]).Unit
		add(arm, Sculpt.shape():tube({ a - d * 0.16, a + d * 0.1, a:Lerp(b, 0.7), b, b + d * 0.14 }, { 0.27, 0.31, 0.32, 0.345, 0.365 }, 22, 0.94), shirt)
		-- the hand: a black glove with the fingers cut off it (02874)
		local wrist, along = p[41], (p[41] - p[37]).Unit
		local dir = L == "L" and BRO_BLADE or V(-0.35, 0.5, 0.1)
		local at = wrist + along * 0.2
		local hand = L == "L" and group("handL", CF(wrist), "foreL") or low
		local grip = held(at, dir, wrist)
		local R = L == "L" and 0.135 or 0.1
		add(hand, Sculpt.shape():tube({ wrist - along * 0.12, wrist - along * 0.1, wrist + along * 0.1 }, { 0.155, 0.17, 0.17 }, 16), black)
		add(hand, Sculpt.shape():blob(grip * CF(R + 0.03, 0.01, 0), 0.12, 0.17, 0.235, 16), black)
		for f = 0, 3 do
			local z = 0.17 - f * 0.112
			local function knuckle(a0, a1, w0, w1)
				local q, w = curve(6, function(t) local th = a0 + (a1 - a0) * t return grip * V(math.cos(th) * (R + 0.03), math.sin(th) * (R + 0.03), z), w0 + (w1 - w0) * t end)
				return Sculpt.shape():tube(q, w, 10)
			end
			add(hand, knuckle(0.5, 1.75, 0.068, 0.068), { color = BLACK, ink = 0.02 })
			add(hand, knuckle(1.7, 3.9, 0.056, 0.05), lined("FFFFFF", 0.022))
		end
		add(hand, Sculpt.shape():tube({ grip * V(R, -0.1, -0.12), grip * V(R * 0.4, -R - 0.05, -0.19), grip * V(-R * 0.6, -R - 0.03, -0.2) }, { 0.07, 0.062, 0.05 }, 10), lined("FFFFFF", 0.022))
		if L == "L" then -- the sword: a black grip with white studs, a round guard, a long white blade with a little curve
			grip *= A(0, 0, math.pi / 2) -- turned in his hand, so the flat of the blade is what you see from the front
			add(hand, Sculpt.shape():tube({ grip * V(0, 0, 0.72), grip * V(0, 0, 0.68), grip * V(0, 0, 0.64), grip * V(0, 0, -0.38) }, { 0.07, 0.1, 0.085, 0.085 }, 14, 1.25), black)
			for i, z in { 0.52, 0.33, -0.3 } do
				for s = -1, 1, 2 do add(hand, Sculpt.shape():blob(grip * CF(s * 0.085, 0, z), 0.022, 0.05, 0.05, 8), { color = WHITE, ink = 0 }) end
			end
			add(hand, Sculpt.shape():tube({ grip * V(0, 0, -0.38), grip * V(0, 0, -0.4), grip * V(0, 0, -0.44), grip * V(0, 0, -0.46) }, { 0.24, 0.27, 0.27, 0.24 }, 22), black)
			local steel = {}
			for i = 0, 9 do
				local t = i / 9
				local c = grip * CF(0, 0.16 * t * t, -0.44 - 3.7 * t)
				local w = t > 0.88 and 0.115 * (1 - t) / 0.12 or 0.13 - 0.017 * t
				steel[i + 1] = t == 1 and { cf = c, rx = 0, ry = 0 } or { cf = c, pts = { c * V(0, 0.13, 0), c * V(0.034, 0.04, 0), c * V(0, 0.13 - w * 2, 0), c * V(-0.034, 0.04, 0) } }
			end
			add(hand, Sculpt.shape():loft(steel, 4), { color = rgb("F4F6F8"), ink = 0.028, inkColor = rgb("2A2A2E") })
			add(hand, Sculpt.shape():tube({ grip * V(0, 0.01, -0.45), grip * V(0, 0.01, -0.6) }, { 0.15, 0.14 }, 12, 0.45), { color = rgb("B9B9BD"), ink = 0.02, inkColor = BLACK })
		end
	end

	-- trousers that bell over grey shoes with dark toes
	local LEGS = {
		R = { { 0.36, 3.12, 0, 0.37 }, { 0.7, 2.3, -0.12, 0.345 }, { 0.98, 1.55, -0.2, 0.31 }, { 1.18, 0.88, -0.2, 0.36 }, { 1.34, 0.3, -0.18, 0.47 } },
		L = { { -0.36, 3.12, 0, 0.37 }, { -0.74, 2.3, 0.1, 0.345 }, { -1.06, 1.55, 0.2, 0.31 }, { -1.28, 0.88, 0.32, 0.36 }, { -1.46, 0.3, 0.44, 0.47 } },
	}
	for L, ctrl in LEGS do
		local s = L == "L" and -1 or 1
		local shin, p = limb(group, add, "leg" .. L, "shin" .. L, nil, ctrl, black)
		local ft = CF(p[41].X, 0, p[41].Z) * A(0, L == "L" and 0.75 or -0.42, 0)
		local function sole(shape) return shape:warp(function(v) return v.Y < 0.03 and V(v.X, 0.03, v.Z) or v end) end
		add(shin, sole(Sculpt.shape():blob(ft * CF(0, 0.15, -0.3), 0.29, 0.25, 0.72, 24, 0.15)), { color = GREY, ink = 0.03, inkColor = BLACK })
		add(shin, sole(Sculpt.shape():blob(ft * CF(0, 0.11, -0.8), 0.27, 0.17, 0.3, 20)), { color = DARK, ink = 0.03, inkColor = BLACK })
		add(shin, sole(Sculpt.shape():blob(ft * CF(0, 0.06, -0.34), 0.31, 0.07, 0.78, 24, 0.1)), { color = DARK, ink = 0.024, inkColor = BLACK })
		for side = -1, 1, 2 do
			for i = 0, 2 do add(shin, Sculpt.shape():blob(ft * CF(side * (0.225 - i * 0.012), 0.27 - i * 0.022, -0.48 - i * 0.12), 0.03, 0.03, 0.03, 8), flatBlack) end
		end
	end
	return groups, V(2.4, 7.8, 1.6)
end

--[[ SNOWMAN, the Felt's eight ball (int-1 01343 and 01347 full length, 01345_1 the whip arm and her hat from below; act5act1 02554
head on, with the universe showing in her clothes). Measured (10.3 studs to the crown): the brim 55% of her height across, the
crown 9%, brim to chin 15%, the coat's shoulders 21%, waist 11%, hips 18%; the coat's front ends 29% up in two points and its
tails 16% up in two more; the legs a twentieth of her height thick; feet a third of her height apart.
Signature shapes: a round black ball of a crown with her number on it, on a brim that runs out to blades; a pointed almond of
a face with two slits; a coat cut to an hourglass and drawn in green; the zigzag it closes in; heels. Breaks: brim, cuffs, tails
split up the back, the whip in loops off her hand with its end on the floor. Asymmetry: the hat tipped, one shoulder cut to
a peak and the other over the sleeve, the coat crossing one way, the whip. Attitude: weight on her heels, legs apart, in
charge. Colour only where drawn: the green line and buttons, the white of eyes, number and stars. No gun or cigarette. ]]
U.SNOWMAN = { {} }
local LASH = {} -- link i -> { axis, angle } that lays it straight on from the one before; and LASH.dir, LASH.arm (filled as she is built)
local LINKS = 16
local function snowParts()
	local groups = {}
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
	local GREEN = rgb("08FF46")
	local shell = { color = BLACK, ink = 0.045 }
	local coat = { color = BLACK, ink = 0.04, inkColor = GREEN }
	local line, chalk = { color = GREEN, ink = 0, facing = PAPER }, { color = WHITE, ink = 0, facing = PAPER }
	local rng = Random.new(8)
	local function star(g, p, k) add(g, Sculpt.shape():blob(CF(p) * A(0, 0, rng:NextNumber(0, 3)), 0.02 * k, 0.034 * k, 0.02 * k, 6), { color = WHITE, ink = 0, facing = PAPER }) end

	-- the coat above the waist
	local TOP = { { 5.3, 0 }, { 5.31, 0.62 }, { 5.55, 0.565 }, { 5.8, 0.55 }, { 6.1, 0.61 }, { 6.45, 0.74 }, { 6.85, 0.84 }, { 7.15, 0.87 }, { 7.36, 0.78 }, { 7.5, 0.56 }, { 7.6, 0.3 }, { 7.61, 0 } }
	local TD, TK = 0.62, 2.2
	local function bust(y) return 0.13 * math.exp(-((y - 6.72) / 0.34) ^ 2) end
	local torso = group("torso", CF(0, 5.6, 0))
	add(torso, lathe(TOP, TD, 48, 0, TK):warp(function(p) return p.Z < 0 and V(p.X, p.Y, p.Z - bust(p.Y) * math.min(1, -p.Z / 0.3)) or p end), coat)
	local flat = skin(TOP, TD, TK, 0)
	local function chest(x, y) local p = flat(x, y) return V(p.X, p.Y, p.Z - bust(y) * math.min(1, -p.Z / 0.3)) end
	add(torso, Sculpt.shape():tube({ V(0, 7.3, 0.03), V(0, 7.6, 0), V(0, 8.0, -0.03) }, { 0.24, 0.19, 0.2 }, 18), shell) -- her neck
	for s = -1, 1, 2 do
		plate(add, torso, chest, { { s * 0.04, 6.62 }, { s * 0.2, 7.36 }, { s * 0.46, 7.3 }, { s * 0.7, 7.12 }, { s * 0.42, 6.86 } }, 0.07, { color = BLACK, ink = 0.028, inkColor = GREEN }, { s * 0.36, 7.05 })
		-- the collar, folded flat over each shoulder
		local q = { V(s * 0.15, 7.56, -0.36), V(s * 0.42, 7.72, -0.08), V(s * 0.72, 7.66, -0.1), V(s * 0.92, 7.5, -0.32), V(s * 0.68, 7.27, -0.62), V(s * 0.34, 7.38, -0.6) }
		local n = (q[3] - q[1]):Cross(q[5] - q[1]).Unit
		if n.Z > 0 then n = -n end
		local mid, up, low = Vector3.zero, {}, {}
		for i, v in q do mid += v / 6 up[i], low[i] = v + n * 0.035, v - n * 0.035 end
		add(torso, Sculpt.shape():loft({ { cf = CF(mid - n * 0.035), pts = low }, { cf = CF(mid + n * 0.035), pts = up } }, 6), { color = BLACK, ink = 0.03, inkColor = GREEN, facing = SHADE })
	end
	add(torso, lathe({ { 7.38, 0.5 }, { 7.6, 0.4 }, { 7.76, 0.44 }, { 7.77, 0.3 } }, 0.85, 32, 0.08):warp(function(p) return p.Z < -0.1 and V(p.X, math.min(p.Y, 7.45), p.Z) or p end), { color = BLACK, ink = 0.03, inkColor = GREEN }) -- and up round the back of her neck
	seam(add, torso, chest, { { 0.03, 6.62 }, { 0.0, 6.2 }, { -0.06, 5.72 } }, 0.02, 0.02, line)
	-- her right shoulder is cut to hang over the sleeve; her left goes up to a peak
	add(torso, tubeOf({ { 0.5, 7.26, 0, 0.24 }, { 0.86, 7.2, 0.01, 0.31 }, { 1.08, 6.88, 0.03, 0.33 }, { 1.2, 6.58, 0.04, 0.36 } }, 14, 20, 0.95):warp(function(p)
		return p.Y < 6.75 and p.X > 1.2 and p + V(0.12, -0.12, 0) * math.clamp((p.X - 1.2) / 0.3, 0, 1) or p
	end), coat)
	add(torso, tubeOf({ { -0.45, 7.22, 0, 0.24 }, { -0.82, 7.26, 0, 0.29 }, { -1.08, 7.4, 0, 0.2 }, { -1.27, 7.58, 0, 0 } }, 14, 18, 0.95), coat)

	--[[ The skirts of the coat: a cloth with two sides wrapped from the waist, its hem cut to HEM (degrees from the front, height):
	two points in front, short at the hips, two long tails, split between them. The lining is where the stars are. ]]
	local SKIRT = { { 1.5, 1.16 }, { 2.9, 1.05 }, { 3.5, 1.0 }, { 4.1, 0.95 }, { 4.7, 0.84 }, { 5.2, 0.68 }, { 5.55, 0.585 }, { 5.86, 0.565 } }
	local HEM = { { 0, 3.55 }, { 19, 2.95 }, { 55, 3.3 }, { 84, 3.48 }, { 108, 3.2 }, { 136, 2.35 }, { 160, 1.62 }, { 172, 1.95 }, { 180, 3.7 } }
	local SD, SN, SR = 0.68, 72, 16
	local skirt = group("skirt", CF(0, 5.6, 0), "torso")
	local function cloth(deg, t, inset)
		local y = 5.86 - (5.86 - lerpKeys(HEM, math.abs(deg))) * t
		local r = lerpKeys(SKIRT, y) - inset
		local a = math.rad(deg)
		return V(math.sin(a) * r, y, -math.cos(a) * r * SD)
	end
	local rows = {}
	for i = 0, SR * 2 + 1 do
		local inner = i > SR
		local t, pts = (inner and SR * 2 + 1 - i or i) / SR, {}
		for j = 0, SN - 1 do pts[j + 1] = cloth((j / SN * 360 + 180) % 360 - 180, t, inner and 0.05 or 0) end
		rows[i + 1] = { cf = CF(0, 5.86 - 2.6 * t, 0), pts = pts }
	end
	local wrap = Sculpt.shape():loft(rows, SN)
	for i = SN * (SR + 1) + 1, SN * (SR * 2 + 2) do local p = wrap.P[i] wrap.core[i] = V(p.X * 3, p.Y, p.Z * 3) end -- the lining faces in
	add(skirt, wrap, coat)
	local hp, hr = {}, {}
	for j = 0, 180 do hp[j + 1], hr[j + 1] = cloth(j * 2 - 180, 1, 0.025), 0.026 end
	add(skirt, Sculpt.shape():tube(hp, hr, 6), line) -- the hem, drawn right round
	local bp2, br2 = {}, {}
	for i = 0, 20 do local y = 5.7 - 2.0 * i / 20 bp2[i + 1], br2[i + 1] = V(0, y, lerpKeys(SKIRT, y) * SD + 0.02), 0.02 end
	add(skirt, Sculpt.shape():tube(bp2, br2, 6), line) -- the seam down the back to the split
	for _ = 1, 46 do local d = rng:NextNumber(112, 176) * (rng:NextNumber() < 0.5 and -1 or 1) star(skirt, cloth(d, rng:NextNumber(0.45, 0.93), 0.06), rng:NextNumber(0.7, 1.7)) end
	local front = skin(SKIRT, SD, 2, 0)
	local ZIG = { { 0.05, 5.6 }, { -0.23, 4.92 }, { 0.43, 4.29 }, { -0.03, 3.53 }, { -0.35, 2.99 }, { -0.8, 3.3 }, { -0.76, 4.4 }, { -0.48, 5.35 } }
	plate(add, skirt, front, ZIG, 0.05, { color = BLACK, ink = 0 }, { -0.46, 4.62 }) -- one side crosses the other in a zigzag
	seam(add, skirt, front, { ZIG[1], ZIG[2], ZIG[3], ZIG[4], ZIG[5] }, 0.055, 0.026, line)
	for _, q in { { 0.13, 4.97 }, { 0.11, 4.24 } } do
		local pts = {}
		for j = 1, 12 do local a = j / 12 * TAU pts[j] = { q[1] + math.cos(a) * 0.09, q[2] + math.sin(a) * 0.09 } end
		slab(add, skirt, front, pts, 0.09, line)
	end
	add(torso, lathe({ { 3.75, 0 }, { 3.8, 0.4 }, { 4.2, 0.6 }, { 4.8, 0.58 }, { 5.4, 0.46 }, { 5.5, 0 } }, 0.62, 28, 0), { color = BLACK, ink = 0 })

	-- the head: an almond, two slits
	local FACE = smooth({ { 7.7, 0 }, { 7.71, 0.1 }, { 7.8, 0.26 }, { 7.98, 0.46 }, { 8.22, 0.65 }, { 8.5, 0.78 }, { 8.85, 0.86 }, { 9.2, 0.87 }, { 9.35, 0 } }, 3)
	local head = group("head", CF(0, 7.7, 0), "torso")
	add(head, lathe(FACE, 0.92, 44, -0.02), shell)
	local face = skin(FACE, 0.92, 2, -0.02)
	for s = -1, 1, 2 do add(head, eye(face, s, 0.15, 0.72, 8.44, 8.63, 0.066, 0.03), chalk) end
	-- the hat, tipped down over her left eye
	local on = CF(0, 9.18, 0)
	local tip = on * A(-0.03, 0, 0.075) * on:Inverse()
	local function addH(shape, opts) add(head, shape:warp(function(p) return tip * p end), opts) end
	local felt = { color = BLACK, ink = 0.05, inkColor = rgb("4A4A4A") }
	local CROWN = smooth({ { 9.1, 0 }, { 9.101, 0.93 }, { 9.45, 0.95 }, { 9.75, 0.9 }, { 9.98, 0.77 }, { 10.16, 0.57 }, { 10.27, 0.33 }, { 10.32, 0.12 }, { 10.33, 0 } }, 3)
	addH(lathe(CROWN, 0.96, 44, 0), felt)
	addH(Sculpt.shape():loft({ hring(CF(), 9.26, 0.88, 0.85), hring(CF(), 9.23, 1.7, 1.35), hring(CF(), 9.2, 2.8, 1.78), hring(CF(), 9.18, 2.8, 1.78), hring(CF(), 9.14, 1.7, 1.35), hring(CF(), 9.1, 0.88, 0.85) }, 64):warp(function(p)
		local u = math.abs(p.X) / 2.8
		return V(p.X, p.Y + 0.1 * u * u, p.Z * (1 - 0.3 * u ^ 3)) -- drawn out to a blade at each side, and lifted there
	end), felt)
	local ball = skin(CROWN, 0.96, 2, 0)
	addH(decal(function(p, q, out) return ball(p, 9.69 + q) + V(0, 0.4, -1).Unit * out end, 0.31, 0.3, 0.03), chalk)
	for _, o in { { 9.78, 0.085, 0.066 }, { 9.61, 0.104, 0.084 } } do
		local p, r = curve(20, function(t) local a = t * TAU + 0.3 local x, y = math.cos(a) * o[2], o[1] + math.sin(a) * o[3] return ball(x, y) + V(0, 0.4, -1).Unit * 0.06, 0.028 end)
		addH(Sculpt.shape():tube(p, r, 8), { color = BLACK, ink = 0, facing = SHADE })
	end

	-- arms: thin sleeves into deep turned-back cuffs
	local ARMS = {
		R = { { 0.84, 7.16, 0, 0.21 }, { 1.1, 6.5, 0.04, 0.195 }, { 1.24, 5.7, 0.08, 0.18 }, { 1.32, 4.9, 0, 0.18 }, { 1.38, 4.08, -0.12, 0.17 } },
		L = { { -0.84, 7.16, 0, 0.21 }, { -1.14, 6.5, 0.06, 0.195 }, { -1.34, 5.7, 0.12, 0.18 }, { -1.5, 4.9, 0.02, 0.18 }, { -1.6, 4.08, -0.16, 0.17 } },
	}
	local hands = {}
	for L, ctrl in ARMS do
		local low, p = limb(group, add, "arm" .. L, "fore" .. L, "torso", ctrl, coat)
		local at, along = p[41], (p[41] - p[36]).Unit
		add(low, Sculpt.shape():tube({ at - along * 0.5, at - along * 0.48, at + along * 0.14, at + along * 0.16 }, { 0.2, 0.27, 0.35, 0.22 }, 22, 0.94), coat)
		local cp, cr = curve(24, function(t) local a = t * TAU local cf = CFrame.lookAt(at + along * 0.15, at + along) return cf * V(math.cos(a) * 0.35, math.sin(a) * 0.33, 0), 0.026 end)
		add(low, Sculpt.shape():tube(cp, cr, 6), line)
		hands[L] = { low, at + along * 0.42, along, at }
	end
	do -- her left hand hangs open, long fingers a little spread
		local g, at, along = hands.L[1], hands.L[2], hands.L[3]
		local cf = CFrame.lookAt(at, at + along, V(-1, 0, -0.35)) -- -Z to the fingertips
		add(g, Sculpt.shape():tube({ cf * V(0, 0, 0.3), cf * V(0, 0, 0.12) }, { 0.12, 0.11 }, 14), shell)
		add(g, Sculpt.shape():blob(cf * CF(0, 0, 0), 0.15, 0.08, 0.2, 16), shell)
		for f = 0, 3 do
			local x = -0.105 + f * 0.07
			local long = ({ 0.36, 0.42, 0.4, 0.31 })[f + 1]
			add(g, Sculpt.shape():tube({ cf * V(x, 0, -0.1), cf * V(x * 1.35, -0.02, -0.12 - long * 0.5), cf * V(x * 1.5, -0.1, -0.12 - long) }, { 0.048, 0.044, 0.026 }, 8), { color = BLACK, ink = 0.022 })
		end
		add(g, Sculpt.shape():tube({ cf * V(-0.1, 0, 0.06), cf * V(-0.21, -0.03, -0.08), cf * V(-0.22, -0.08, -0.24) }, { 0.05, 0.045, 0.028 }, 8), { color = BLACK, ink = 0.022 })
	end

	-- the whip (01347): the handle across her fist, two loops, and the end down on the floor
	local g, at, along, wrist = hands.R[1], hands.R[2], hands.R[3], hands.R[4]
	local out = V(0.96, -0.24, -0.12).Unit
	local grip = held(at, out, wrist)
	add(g, Sculpt.shape():tube({ wrist + along * 0.1, at - along * 0.1 }, { 0.12, 0.11 }, 14), shell)
	add(g, Sculpt.shape():blob(grip * CF(0.1, 0, 0), 0.1, 0.15, 0.2, 16), shell)
	for f = 0, 3 do
		local q, w = curve(9, function(t) local th = 0.4 + 4.2 * t return grip * V(math.cos(th) * 0.13, math.sin(th) * 0.13, 0.15 - f * 0.1), 0.052 - 0.014 * t end)
		add(g, Sculpt.shape():tube(q, w, 8), { color = BLACK, ink = 0.02 })
	end
	local handle = group("whip0", CF(at), "foreR")
	local leather = { color = BLACK, ink = 0.028 }
	add(handle, Sculpt.shape():tube({ grip * V(0, 0, 0.42), grip * V(0, 0, 0.38), grip * V(0, 0, 0.3), grip * V(0, 0, 0.26), grip * V(0, 0, -0.95) }, { 0.06, 0.1, 0.1, 0.07, 0.085 }, 12), leather)
	add(handle, Sculpt.shape():tube({ grip * V(0, 0, -0.8), grip * V(0, 0, -0.81), grip * V(0, 0, -0.89), grip * V(0, 0, -0.9) }, { 0.09, 0.14, 0.14, 0.09 }, 12), leather)
	local e = grip * V(0, 0, -0.93)
	local p, r = spline({ { e.X, e.Y, e.Z, 0.08 }, { 3.0, 3.12, -0.3, 0.078 }, { 3.5, 2.35, -0.34, 0.075 }, { 3.2, 1.55, -0.34, 0.072 }, { 2.4, 1.2, -0.34, 0.069 }, { 1.62, 1.5, -0.4, 0.066 }, { 1.36, 2.25, -0.5, 0.063 },
		{ 1.7, 2.85, -0.54, 0.06 }, { 2.28, 2.8, -0.46, 0.056 }, { 2.58, 2.25, -0.42, 0.053 }, { 2.28, 1.72, -0.46, 0.049 }, { 1.9, 1.75, -0.58, 0.045 }, { 1.78, 1.2, -0.62, 0.041 }, { 1.8, 0.5, -0.6, 0.036 }, { 2.0, 0.07, -0.64, 0.03 }, { 2.55, 0.05, -0.8, 0 } }, LINKS * 6)
	local before = out
	for i = 1, LINKS do
		local a, b = (i - 1) * 6 + 1, i * 6 + 1
		add(group("whip" .. i, CF(p[a]), "whip" .. (i - 1)), link(p, r, a, b, i > 1, i < LINKS, 9, 0), leather)
		local d = (p[b] - p[a]).Unit
		local axis = d:Cross(before)
		LASH[i] = { axis.Magnitude > 1e-3 and axis.Unit or V(1, 0, 0), math.acos(math.clamp(d:Dot(before), -1, 1)) }
		before = d
	end
	local turn = out:Cross(along)
	LASH.aim = { turn.Unit, math.acos(math.clamp(out:Dot(along), -1, 1)) } -- lays the handle in line with her forearm

	-- legs: thin, apart, stars all down them; boots with a strap and a heel
	local LEGS = {
		R = { { 0.36, 4.1, 0, 0.33 }, { 0.6, 3.3, -0.06, 0.285 }, { 0.82, 2.45, -0.12, 0.235 }, { 1.0, 1.5, -0.08, 0.2 }, { 1.14, 0.62, 0.02, 0.18 } },
		L = { { -0.36, 4.1, 0, 0.33 }, { -0.7, 3.3, 0.02, 0.285 }, { -0.98, 2.45, 0.06, 0.235 }, { -1.2, 1.5, 0.14, 0.2 }, { -1.38, 0.62, 0.26, 0.18 } },
	}
	for L, ctrl in LEGS do
		local shin, q = limb(group, add, "leg" .. L, "shin" .. L, nil, ctrl, shell)
		local thigh = groups[#groups - 1]
		local _, w = spline(ctrl, 40)
		for i = 1, 44 do
			local j, a = rng:NextInteger(5, 40), rng:NextNumber(0, TAU)
			star(j < 21 and thigh or shin, q[j] + V(math.cos(a), 0, math.sin(a)) * w[j] * 0.985, rng:NextNumber(0.6, 1.8) * (i % 11 == 0 and 1.6 or 1))
		end
		local ft = CF(q[41].X, 0, q[41].Z) * A(0, L == "L" and 0.5 or -0.35, 0)
		add(shin, Sculpt.shape():tube({ ft * V(0, 0.76, 0), ft * V(0, 0.74, 0), ft * V(0, 0.6, 0), ft * V(0, 0.58, 0) }, { 0.18, 0.26, 0.26, 0.18 }, 18), shell)
		add(shin, tubeOf({ { 0, 0.62, 0.02, 0.17 }, { 0, 0.44, 0.0, 0.185 }, { 0, 0.27, -0.24, 0.165 }, { 0, 0.13, -0.6, 0.125 }, { 0, 0.05, -1.02, 0 } }, 18, 14, 0.9):place(ft, 1), shell)
		add(shin, tubeOf({ { 0, 0.5, 0.1, 0.13 }, { 0, 0.3, 0.17, 0.085 }, { 0, 0.02, 0.19, 0.05 } }, 8, 10):place(ft, 1), shell)
	end
	return groups, V(2.8, 10.3, 1.8)
end

------------------------------------------------------------------ assembly
local KINDS = { imp = { parts = impParts, looks = U.IMPS }, ogre = { parts = ogreParts, looks = U.OGRES }, basilisk = { parts = basiliskParts, looks = U.BASILISKS },
	lich = { parts = lichParts, looks = U.LICHES }, jacknoir = { parts = jackParts, looks = U.JACKS }, lilcal = { parts = calParts, looks = U.CAL },
	blackking = { parts = kingParts, looks = U.KINGS }, bro = { parts = broParts, looks = U.BRO }, snowman = { parts = snowParts, looks = U.SNOWMAN } }
local CREW_PARTS = { spades = spadesParts, clubs = clubsParts, hearts = heartsParts, diamonds = diamondsParts }
for kind, looks in U.CREW do KINDS[kind] = { parts = CREW_PARTS[kind], looks = looks } end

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
--[[ A new copy of an underling: kind (a key of KINDS: "imp", "jacknoir", "blackking"...), variant (any whole number from 1; picks which drawn one it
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
--[[ LICH: a slow, stooping, patient thing. Idle: hangs there with its hands dangling off its wrists, the head tilting like a
vulture's. Walk: creeps on high, careful steps. Attack: straightens and lifts off its toes with both arms thrown up,
then flings them at you. Hurt: cringes behind its hands. Death: its strings are cut: it drops where it stands, in a heap. ]]
local function lichPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 9, 1)
	r.phase += dt * (1 + r.speed * 0.55)
	local s, c, idle = math.sin(r.phase), math.cos(r.phase), 1 - go
	local breath = math.sin(t * 1.2 + r.seed)

	local lift, fwd = math.abs(c) * 0.16 * go + breath * 0.03 * idle, 0
	local lean, twist, rock = -0.14 * go + breath * 0.03, s * 0.1 * go, s * 0.07 * go + math.sin(t * 0.5 + r.seed) * 0.03 * idle
	local headX, headY = math.sin(t * 0.9 + r.seed) * 0.08 + 0.1 * go, math.sin(t * 0.43 + r.seed) * 0.4 * idle
	local headZ = math.clamp(math.sin(t * 0.7 + r.seed * 2) * 1.6, -1, 1) * 0.2 * idle -- cocks one way, holds it, then the other
	local arm, out = breath * 0.06 * idle - 0.08 * go, 0.04
	local swing, fore, hand = s * 0.22 * go, 0, 0
	local flap, spread = math.sin(t * 1.6 + r.seed) * 0.05, 0
	local leg = { L = s * 0.6 * go, R = -s * 0.6 * go }
	local shin = { L = -math.max(0, c) * 1.0 * go, R = -math.max(0, -c) * 1.0 * go } -- the knee folds as that foot comes through
	leg.L += -shin.L * 0.45 leg.R += -shin.R * 0.45

	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local w = 1
		local a, f, h, l, z, y = 0, 0, 0, 0, 0, 0 -- arm, forearm, hand, lean, step, height
		if k < W then
			local e = ease(k / W)
			a, f, h, l, z, y = 2.35 * e, -1.55 * e, 1.1 * e, 0.3 * e, 0.3 * e, 0.55 * e
			out += 0.42 * e
		elseif k < W + 0.14 then
			local e = (k - W) / 0.14
			a, f, h, l, z, y = 2.35 - 1.05 * e, -1.55 - 0.4 * e, 1.1 + 0.2 * e, 0.3 - 0.65 * e, 0.3 - 0.9 * e, 0.55 - 0.55 * e
			out += 0.42 - 0.4 * e
		elseif k < W + 0.8 then
			w = 1 - ease((k - W - 0.35) / 0.45)
			a, f, h, l, z = 1.3 * w, -1.95 * w, 1.3 * w, -0.35 * w, -0.6 * w
		else
			r.atkT, w = nil, 0
		end
		arm, fore, hand, swing = arm * (1 - w) + a, f, h, swing * (1 - w)
		lean, twist, rock, fwd, lift = lean * (1 - w) + l, twist * (1 - w), rock * (1 - w), z, lift * (1 - w) + y
		headX, headY, headZ = headX * (1 - w) - l * 0.7, headY * (1 - w), headZ * (1 - w)
		for _, L in { "L", "R" } do leg[L], shin[L] = leg[L] * (1 - w) + 0.25 * y, shin[L] * (1 - w) - 0.9 * y end
		spread = y * 0.9
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.45
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			lean, fwd, headX, headY, headZ = lean + 0.25 * h, fwd + 0.6 * h, headX - 0.25 * h, headY + 0.3 * h, headZ - 0.3 * h
			arm, fore, hand, spread = arm + 0.75 * h, fore + 0.1 * h, hand + 0.5 * h, spread + 0.4 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, fwd)
	if r.dieT then
		local k = t - r.dieT
		local e = math.clamp(k / 0.42, 0, 1) ^ 2 -- the drop
		local g = ease((k - 0.32) / 0.6) -- then everything above the hips goes on falling
		body = CF(0, -1.95 * e + 0.12 * math.sin(math.clamp((k - 0.42) / 0.25, 0, 1) * math.pi), 0)
		lean, twist, rock = 0.14 * e - 1.22 * g, 0.12 * g, 0.1 * g
		headX, headY, headZ = 0.2 * e + 0.6 * g, 0.3 * g, 0.42 * g -- chin on the floor
		arm, out, swing, fore, hand = -0.25 * e + 0.8 * g, 0.12 + 0.75 * g, 0, -0.35 * g, 0.5 * g
		leg.L, leg.R, shin.L, shin.R = 1.25 * e, 1.0 * e, -0.2 * e, -0.1 * e
		spread, flap = 0.7 * e * (1 - g), -0.95 * g
	end

	P.torso, P.head = A(lean, twist, rock), A(headX, headY, headZ)
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		P["leg" .. L] = A(leg[L], 0, r.dieT and side * 0.35 * math.min((t - r.dieT) / 0.42, 1) or 0)
		P["shin" .. L] = A(shin[L], 0, 0)
		local x = arm - side * swing
		P["arm" .. L] = A(x, 0, side * out)
		P["fore" .. L] = A(fore, 0, 0)
		-- the hands hang straight down however the arm goes, late and swinging, unless it is casting
		local held = x + fore + lean
		P["hand" .. L] = A(spring(r, "h" .. L, hand - held * 0.55, dt, 80, 5) + math.sin(t * 2.3 + r.seed + side) * 0.05, 0, spring(r, "hz" .. L, -rock * 2, dt, 60, 4))
		P["wing" .. L] = A(0, -side * (0.15 - spread * 0.35), side * spring(r, "w" .. L, flap + spread * 0.45 + lift * 0.3, dt, 60, 6))
	end
	local tailY, tailX = math.sin(t * 1.1 + r.seed) * 0.12 - s * 0.16 * go, r.dieT and -0.2 or spread * 0.25
	for i = 1, 4 do
		P["tail" .. i] = A(spring(r, "tx" .. i, tailX, dt, 60 - i * 8, 6), spring(r, "ty" .. i, tailY * (0.7 + i * 0.3), dt, 60 - i * 10, 5), 0)
	end
	return body, P
end
--[[ JACK NOIR: never in a hurry until he is. Idle: hangs in the air on slow wingbeats, toes down, tentacles winding, looking at you
sidelong. Move: tips over and flies at you, legs trailing. Attack: the sword goes back over his shoulder with the wings
up, then one huge cut with all of him behind it. Hurt: snaps his head aside, and he is annoyed. Death: the wings lose
the air; he drops onto his feet, sways, and goes down on his face. ]]
local HOVER = 0.9
local function jackPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 16, 1)
	local idle = 1 - go
	r.phase += dt * (2.3 + 5 * go)
	local beat = math.sin(r.phase)
	local slow = t * 0.9 + r.seed

	local lift = HOVER - math.cos(r.phase + 0.5) * 0.2 * idle -- the body rides up on each downstroke
	local fwd, lean, yaw, roll = 0, -0.95 * go + math.sin(slow) * 0.03, math.sin(slow * 0.7) * 0.08 * idle, math.sin(slow * 0.8) * 0.04
	local headX, headY, headZ = 0.75 * go + math.sin(slow * 1.1) * 0.05, math.sin(slow * 0.5) * 0.35 * idle, math.clamp(math.sin(slow * 0.6 + 1) * 1.5, -1, 1) * 0.12 * idle
	local wing, sweep = beat * (0.2 + 0.28 * go) + 0.05, 0.12 + 0.2 * go -- sweep: + folds them back
	local armX, armZ, fore, hand = math.sin(slow) * 0.06 - 0.35 * go, 0.05, 0.1 * idle, -0.1
	local leg = { L = 0.12 * idle - 0.1 * go + beat * 0.04, R = 0.3 * idle + 0.05 * go - beat * 0.04 }
	local shin = { L = -0.25 - 0.1 * go, R = -0.75 * idle - 0.35 * go } -- one leg tucked, as he's drawn
	local limp = 0

	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local w, a, z, f, h, l, y, d, up = 1, 0, 0, 0, 0, 0, 0, 0, 0
		if k < W then
			local e = ease(k / W)
			a, z, f, h, l, y, d, up = 2.75 * e, 0.25 * e, 0.45 * e, 0.35 * e, 0.28 * e, -0.55 * e, 0.6 * e, e
		elseif k < W + 0.11 then
			local e = (k - W) / 0.11
			a, z, f, h, l, y, d, up = 2.75 - 2.55 * e, 0.25 - 0.75 * e, 0.45 - 0.5 * e, 0.35 - 0.7 * e, 0.28 - 0.8 * e, -0.55 + 1.2 * e, 0.6 - 2.4 * e, 1 - 1.7 * e
		elseif k < W + 0.6 then
			w = 1 - ease((k - W - 0.24) / 0.36)
			a, z, f, h, l, y, d, up = 0.2 * w, -0.5 * w, -0.05 * w, -0.35 * w, -0.52 * w, 0.65 * w, -1.8 * w, -0.7 * w
		else
			r.atkT, w = nil, 0
		end
		armX, armZ, fore, hand = armX * (1 - w) + a, armZ * (1 - w) + z, fore * (1 - w) + f, hand * (1 - w) + h
		lean, yaw, fwd, lift = lean * (1 - w) + l, yaw * (1 - w) + y, d, lift + 0.35 * math.max(up, 0)
		headX, headY, headZ = headX * (1 - w) - l * 0.8, headY * (1 - w) - y * 0.8, headZ * (1 - w)
		wing, sweep = wing * (1 - w) + up * 0.75, sweep * (1 - w) + 0.25 * math.max(-up, 0)
		leg.L, leg.R = leg.L - up * 0.3, leg.R - up * 0.15
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.35
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			fwd, lean, headX, headY, headZ = fwd + 0.7 * h, lean + 0.3 * h, headX + 0.15 * h, headY + 0.6 * h, headZ + 0.25 * h
			wing, armX, leg.L, leg.R = wing + 0.4 * h, armX + 0.4 * h, leg.L + 0.35 * h, leg.R + 0.35 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, fwd) * CF(0, 4.6, 0) * A(lean, yaw, roll) * CF(0, -4.6, 0)
	if r.dieT then
		local k = t - r.dieT
		local e = math.clamp(k / 0.4, 0, 1) -- drops out of the air
		local sway = math.sin(math.clamp((k - 0.2) / 0.9, 0, 1) * math.pi)
		local f = math.clamp((k - 0.95) / 0.5, 0, 1) ^ 2.2
		local b = math.sin(math.clamp((k - 1.45) / 0.3, 0, 1) * math.pi)
		limp = e
		body = CF(0, HOVER * (1 - e * e) + 0.62 * f + 0.12 * b, 0) * A(0.12 * sway * (1 - f) - 1.5 * f, 0.1 * sway * (1 - f), 0)
		lean, roll = body.LookVector.Y, 0
		headX, headY, headZ = 0.35 * sway * (1 - f) - 0.35 * e * (1 - f) + 0.12 * f, 0.55 * f, 0.2 * e
		wing, sweep = 0.7 * (1 - e) * e * 4 - 0.55 * e + 0.45 * f, 0.35 * e * (1 - f) - 0.1 * f
		armX, armZ, fore, hand = 0.25 * sway * (1 - f), 0.35 * f, 0, 1.45 * f -- the blade ends up lying flat beside his head
		leg.L, leg.R, shin.L, shin.R = 0.12 * sway * (1 - f), 0.12 * sway * (1 - f), -0.24 * sway * (1 - f), -0.24 * sway * (1 - f)
	end

	P.head = A(headX, headY, headZ)
	P.arm, P.fore = A(armX, 0, armZ), A(fore, 0, 0)
	P.hand = A(hand, 0, 0)
	P.rag = A(0, spring(r, "ry", math.sin(t * 5 + r.seed) * 0.15 - fwd * 0.25 - 0.4 * go, dt, 60, 4), spring(r, "rz", math.sin(t * 3.7 + r.seed) * 0.12, dt, 60, 4))
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(shin[L], 0, 0)
		P["wing" .. L] = A(0, -side * sweep, side * wing)
		P["tip" .. L] = A(0, -side * sweep * 0.5, side * (spring(r, "tip" .. L, wing, dt, 90, 11) - wing) * 1.1) -- the outer half trails the stroke
		for i = 1, 4 do -- a slow wave down each tentacle; they wind on while the rest of him is still
			local a = (math.sin(t * 1.5 + r.seed + side - i * 0.9) * 0.13 + 0.12 * go) * (1 - limp)
			P["arm" .. L .. i] = A(0, side * (spring(r, "ta" .. L .. i, fwd * 0.12, dt, 50 - i * 6, 5) - 0.18 * go), side * (a - 0.1 * limp * (i == 1 and 1 or 0)))
		end
	end
	r.lastLift = r.lastLift or lift
	local droop = math.clamp((lift - r.lastLift) / math.max(dt, 1 / 240) * 0.12, -0.5, 0.5)
	r.lastLift = lift
	capSprings(r, P, dt, (r.dieT and 0 or lean) + headX, roll + headZ, droop)
	return body, P
end
--[[ THE MIDNIGHT CREW: they walk like men in suits, not like underlings. Idle: weight shifting, the head turning to
look you over. Walk: a straight-backed stride, arms swinging. Attack: the right arm comes up and back, then down hard
(the knife or the axe with it). Hurt: knocked back a step. Death: over onto his back, hat and all. ]]
local function crewPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 10, 1)
	local idle = 1 - go
	r.phase += dt * (2 + r.speed * 0.8)
	local s = math.sin(r.phase)
	local slow = t * 1.1 + r.seed
	local lift = math.abs(math.cos(r.phase)) * 0.1 * go + math.sin(slow * 1.3) * 0.02 * idle
	local lean, yaw, roll = -0.1 * go, math.sin(slow * 0.5) * 0.06 * idle, math.sin(slow * 0.7) * 0.03 * idle + s * 0.03 * go
	local headX, headY = math.sin(slow * 0.8) * 0.04, math.sin(slow * 0.4) * 0.35 * idle
	local arm = { L = -s * 0.45 * go + 0.05 * idle, R = s * 0.45 * go + 0.05 * idle }
	local fore = { L = 0.25 * go + 0.1, R = 0.25 * go + 0.1 }
	local side = { L = 0.08, R = -0.08 }
	local leg = { L = s * 0.55 * go, R = -s * 0.55 * go }
	local shin = { L = math.min(0, s) * 0.9 * go, R = math.min(0, -s) * 0.9 * go }
	if r.kind == "diamonds" then arm.L, fore.L, side.L = 0, 0, 0 end -- his left hand stays in his pocket
	local back = 0
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local a, f, l, w = 0, 0, 0, 1
		if k < W then
			local e = ease(k / W)
			a, f, l = 2.7 * e, 0.4 * e, 0.12 * e
		elseif k < W + 0.12 then
			local e = (k - W) / 0.12
			a, f, l = 2.7 - 3.1 * e, 0.4 - 0.5 * e, 0.12 - 0.35 * e
		elseif k < W + 0.55 then
			w = 1 - ease((k - W - 0.12) / 0.43)
			a, f, l = -0.4 * w, -0.1 * w, -0.23 * w
		else
			r.atkT, w = nil, 0
		end
		arm.R, fore.R, lean = arm.R * (1 - w) + a, fore.R * (1 - w) + f, lean * (1 - w) + l
		side.R = side.R * (1 - w) - 0.25 * w
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.35
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			back, lean, headX = 0.5 * h, lean + 0.25 * h, headX + 0.3 * h
			arm.L, arm.R = arm.L + 0.4 * h, arm.R + 0.4 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, back) * A(lean, yaw, roll)
	if r.dieT then
		local e = ease((t - r.dieT) / 0.7)
		body = CF(0, 0.3 * math.sin(e * math.pi), 0.6 * e) * A(1.45 * e, 0.3 * e, 0)
		headX, headY = -0.3 * e, 0
		arm.L, arm.R, fore.L, fore.R = 1.6 * e, 1.3 * e, 0.3, 0.3
		leg.L, leg.R, shin.L, shin.R = -0.3 * e, 0.2 * e, 0, -0.4 * e
	end
	P.head = A(headX, headY, 0)
	for _, L in { "L", "R" } do
		P["arm" .. L], P["fore" .. L] = A(arm[L], 0, side[L]), A(fore[L], 0, 0)
		P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(shin[L], 0, 0)
	end
	return body, P
end
--[[ LIL CAL moves like something on strings. Idle: dead still, but the head has always just turned, and now and then the
jaw goes (he is laughing). Walk: hauled along, knees flung up, arms trailing. Attack: the long arm swings back, then the
glove comes round at you with his mouth wide open. Death: someone lets go of the strings, and he folds up where he stood. ]]
local function calPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 8, 1)
	r.phase += dt * (1.5 + r.speed * 0.75)
	local s = math.sin(r.phase)
	local beat = math.floor((t + r.seed) / 2.4)
	local lift = math.abs(s) * 0.22 * go
	local lean, roll = 0.1 * go, s * 0.09 * go
	local turn, tip = math.noise(beat * 0.73, r.seed) * 1.1, math.noise(beat * 0.73, r.seed + 9) * 0.7 -- jumps, never eases
	local jaw = beat % 3 == 0 and math.abs(math.sin(t * 11)) or 0
	local arm = { L = -0.35 * go - s * 0.3 * go, R = -0.35 * go + s * 0.3 * go }
	local fore = { L = 0.12, R = 0.12 }
	local leg = { L = math.max(s, -0.25) * 1.05 * go, R = math.max(-s, -0.25) * 1.05 * go }
	local shin = { L = -math.max(s, 0) * 1.3 * go, R = -math.max(-s, 0) * 1.3 * go }
	local back, slump, headX, lead = 0, 0, 0, false
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		lead = true
		if k < W then
			local e = ease(k / W)
			arm.R, slump, jaw = -1.5 * e, 0.22 * e, e
		elseif k < W + 0.12 then
			local e = (k - W) / 0.12
			arm.R, slump, jaw = -1.5 + 3.2 * e, 0.22 - 0.6 * e, 1
		elseif k < W + 0.6 then
			local w = 1 - ease((k - W - 0.12) / 0.48)
			arm.R, slump, jaw = 1.7 * w, -0.38 * w, w
		else
			r.atkT = nil
		end
		turn, tip = turn * 0.2, tip * 0.2
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.4
		if k < 1 then
			local h = k < 0.1 and k / 0.1 or (1 - (k - 0.1) / 0.9) ^ 2
			back, slump, headX = 0.4 * h, slump + 0.35 * h, 0.6 * h
			arm.L += 1.1 * h
			if not lead then arm.R += 0.9 * h end
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, back) * A(lean, 0, roll)
	if r.dieT then
		local e = math.clamp((t - r.dieT) / 0.45, 0, 1) ^ 2
		local f = ease((t - r.dieT - 0.35) / 0.4)
		body = CF(0, -2.38 * e, 0)
		leg.L, leg.R, shin.L, shin.R = 1.35 * e, 1.62 * e, 0.22 * e, -0.05 * e -- sat down hard, legs out in front
		slump, headX, turn, tip, jaw = -0.95 * f, -0.35 * f, 0.25 * f, 0.3 * f, 1
		arm.L, arm.R, fore.L, fore.R = 0.75 * f, 0.6 * f, 0.1, 0.1
	end
	P.torso, P.head, P.jaw = A(slump, 0, 0), A(headX, turn, tip), CF(0, -0.075 * jaw, 0) * A(0.12 * jaw, 0, 0)
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		local a = (lead and L == "R" and not r.dieT) and arm.R or spring(r, "arm" .. L, arm[L], dt, 70, 5) -- string, not muscle
		P["arm" .. L] = A(a, 0, side * 0.06)
		P["fore" .. L] = A(fore[L] + (spring(r, "fore" .. L, a, dt, 60, 4) - a) * 0.8, 0, 0)
		P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(shin[L], 0, 0)
	end
	return body, P
end
--[[ He is slow, heavy and in no doubt about it. Idle: a long breath, the tentacles winding, his head following you round.
Walk: a rolling tread, the robe swinging late. Attack: the sceptre goes up and back for the whole wind-up, then comes down
on you like a mast. Hurt: barely gives. Death: the knees go first, then he falls the length of the board. ]]
local function kingPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 9, 1)
	local idle = 1 - go
	r.phase += dt * (1.2 + r.speed * 0.3)
	local s, slow = math.sin(r.phase), t * 0.8 + r.seed
	local lift = -math.abs(s) * 0.22 * go
	local lean, yaw, roll = -0.08 * go + math.sin(slow) * 0.012, s * 0.07 * go, -s * 0.05 * go
	local headX, headY, headZ = math.sin(slow * 0.9) * 0.04, math.sin(slow * 0.45) * 0.28 * idle, math.sin(slow * 0.6) * 0.05
	local arm, armZ, fore = math.sin(slow) * 0.04 - s * 0.12 * go, math.sin(slow * 0.7) * 0.03, 0
	local leg = { L = s * 0.42 * go, R = -s * 0.42 * go }
	local shin = { L = math.min(0, s) * 0.55 * go, R = math.min(0, -s) * 0.55 * go }
	local fwd, flare, limp = 0, 0, 0
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local w, a, z, f, l = 1, 0, 0, 0, 0
		if k < W then
			local e = ease(k / W)
			a, z, f, l, flare = 0.55 * e, 0.6 * e, 0.25 * e, 0.17 * e, e
		elseif k < W + 0.14 then
			local e = (k - W) / 0.14
			a, z, f, l, flare = 0.55 - 2.1 * e, 0.6 - 0.75 * e, 0.25 - 0.45 * e, 0.17 - 0.45 * e, 1 - e
		elseif k < W + 1.0 then
			w = 1 - ease((k - W - 0.4) / 0.6)
			a, z, f, l = -1.55 * w, -0.15 * w, -0.2 * w, -0.28 * w
		else
			r.atkT, w = nil, 0
		end
		arm, armZ, fore, lean = arm * (1 - w) + a, armZ * (1 - w) + z, f, lean * (1 - w) + l
		headX -= l * 0.6
		fwd = l * 1.5
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.35
		if k < 1 then
			local h = k < 0.12 and k / 0.12 or (1 - (k - 0.12) / 0.88) ^ 2
			lean, headX, headZ, fwd = lean + 0.07 * h, headX + 0.12 * h, headZ + 0.1 * h, fwd + 0.2 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, fwd) * A(lean, yaw, roll)
	if r.dieT then
		local k = t - r.dieT
		local e, f = ease(k / 0.7), math.clamp((k - 0.6) / 0.8, 0, 1) ^ 2
		limp = e
		body = CF(0, -0.9 * e * (1 - f) + 1.9 * f, 0) * A(1.5 * f - 0.12 * e * (1 - f), 0, 0.08 * e)
		headX, headY, headZ = -0.35 * e * (1 - f) + 0.1 * f, 0.3 * f, 0.15 * e
		arm, armZ, fore = 0.5 * e, -0.25 * e, 0
		leg.L, leg.R, shin.L, shin.R = 0.3 * e * (1 - f), 0.22 * e * (1 - f), -0.6 * e * (1 - f), -0.5 * e * (1 - f)
	end
	P.head = A(headX, headY, headZ)
	P.arm, P.fore, P.hand = A(arm, 0, armZ), A(fore, 0, 0), A(0, 0, -armZ * 0.5)
	P.skirt = A(spring(r, "sk", -s * 0.1 * go - lean, dt, 40, 4), 0, 0)
	P.cape = A(spring(r, "cp", -0.22 * go - lean * 0.6, dt, 30, 4), 0, spring(r, "cz", s * 0.05 * go, dt, 30, 4))
	for _, L in { "L", "R" } do
		local side = L == "L" and -1 or 1
		P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(shin[L], 0, 0)
		for i = 1, 4 do -- a slow wave down each; they rear up as he winds up
			local a = (math.sin(t * 1.2 + r.seed + side - i * 0.9) * 0.1 + flare * 0.14) * (1 - limp) - 0.12 * limp
			P["tent" .. L .. i] = A(0, side * spring(r, "k" .. L .. i, fwd * 0.08 - 0.08 * go, dt, 45 - i * 5, 5), side * a)
		end
	end
	r.lastLift = r.lastLift or lift
	local droop = math.clamp((lift - r.lastLift) / math.max(dt, 1 / 240) * 0.05, -0.25, 0.25)
	r.lastLift = lift
	capSprings(r, P, dt, (r.dieT and 0 or lean) + headX, roll + headZ, droop)
	return body, P
end
--[[ BRO does not move at all; then he has already moved. Idle: stone still, a breath you could miss. Run: bent right over with
both arms trailing behind him, faster than he should be. Attack: the sword goes back over his shoulder, and is through you.
Hurt: he sways out of it. Death: down on one knee with the sword stood in the floor, head bowed. ]]
local function broPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 9, 1)
	r.phase += dt * (2 + r.speed * 0.62)
	local s = math.sin(r.phase)
	local breath = math.sin(t * 1.4 + r.seed) * 0.012 * (1 - go)
	local lift, back = 0.1 * go + math.abs(math.cos(r.phase)) * 0.14 * go, 0
	local lean, yaw, roll = -0.5 * go + breath, -s * 0.08 * go, 0
	local headX, headY = 0.38 * go - breath, 0
	local arm, side, fore = { L = -0.75 * go, R = -1.5 * go }, { L = 0.35 * go, R = 0.1 * go }, { L = 0, R = -0.9 * go }
	local leg = { L = s * 0.95 * go, R = -s * 0.95 * go }
	local shin = { L = math.min(0, s - 0.3) * 1.1 * go, R = math.min(0, -s - 0.3) * 1.1 * go }
	local tuck, hand = 0.24 * go, I
	if r.atkT then
		local k, W = t - r.atkT, r.atkW
		local a, z, f, l, y, w = 0, 0, 0, 0, 0, 1
		if k < W then
			local e = ease(k / W)
			a, z, f, l, y = 2.35 * e, 0.25 * e, 0.45 * e, 0.1 * e, 0.55 * e
		elseif k < W + 0.09 then
			local e = (k - W) / 0.09
			a, z, f, l, y = 2.35 - 2.0 * e, 0.25 + 0.75 * e, 0.45 - 0.45 * e, 0.1 - 0.38 * e, 0.55 - 1.35 * e
		elseif k < W + 0.6 then
			w = 1 - ease((k - W - 0.2) / 0.4)
			a, z, l, y = 0.35 * w, 1.0 * w, -0.28 * w, -0.8 * w
		else
			r.atkT, w = nil, 0
		end
		arm.L, side.L, fore.L, lean, yaw = arm.L * (1 - w) + a, side.L * (1 - w) + z, f, lean * (1 - w) + l, yaw * (1 - w) + y
		arm.R, fore.R = arm.R * (1 - w) - 0.35 * w, fore.R * (1 - w)
		headX, headY = headX * (1 - w) - l * 0.7, -y * 0.75 -- his eyes never leave you
	end
	if r.hurtT then
		local k = (t - r.hurtT) / 0.3
		if k < 1 then
			local h = k < 0.15 and k / 0.15 or (1 - (k - 0.15) / 0.85) ^ 2
			back, roll, lean, headX = 0.35 * h, 0.2 * h, lean + 0.2 * h, headX - 0.1 * h
		else
			r.hurtT = nil
		end
	end
	local body = CF(0, lift, back) * A(0, yaw, 0)
	if r.dieT then
		local e, f = ease((t - r.dieT) / 0.4), ease((t - r.dieT - 0.35) / 0.5)
		body = CF(0, -1.22 * e, 0)
		lean, roll, headX, headY, tuck = -0.16 * e, 0, -0.5 * f, 0, 0
		leg.R, shin.R, leg.L, shin.L = 1.2 * e, -1.2 * e, -0.05 * e, -1.45 * e
		arm.L, side.L, fore.L, arm.R, side.R, fore.R = 0.45 * e, 0.3 * e, 0, -0.5 * f, 0, -0.6 * f
		local down = (A(0.45 - 0.16, 0, 0.3):Inverse() * V(0, -1, 0)).Unit
		hand = CFrame.fromAxisAngle(BRO_BLADE:Cross(down).Unit, math.acos(math.clamp(BRO_BLADE:Dot(down), -1, 1)) * e)
	end
	P.torso, P.head, P.handL = A(lean, 0, roll), A(headX, headY, -roll * 0.6), hand
	for _, L in { "L", "R" } do
		local out = L == "L" and -1 or 1
		P["arm" .. L], P["fore" .. L] = A(arm[L], 0, side[L]), A(fore[L], 0, 0)
		P["leg" .. L], P["shin" .. L] = A(leg[L], 0, -out * tuck), A(shin[L], 0, 0)
	end
	return body, P
end
--[[ SNOWMAN has all the time there is. Idle: weight from hip to hip, the coils turning on her hand, her face following the room.
Walk: long crossing strides, tails swinging late. Attack: the arm goes up and the loops fall out of the whip; as it comes
down every link does what her arm did, a moment after the link before it, so the crack runs out to the end. Then it winds
itself back up. Hurt: a step back. Death (she yields; it is here so she never falls apart): down on her heels, hat over her eyes. ]]
local function whipArm(k, W) -- her arm k seconds into a lash with a wind-up of W: up over her head, down, home
	if k <= 0 then return 0 end
	if k < W then return 2.7 * ease(k / W) end
	if k < W + 0.14 then return 2.7 - 1.5 * (k - W) / 0.14 end
	if k < W + 0.42 then return 1.2 end
	return 1.2 * (1 - ease((k - W - 0.42) / 0.5))
end
local function snowPose(r, dt, t)
	local P = {}
	local go = math.min(r.speed / 10, 1)
	local idle = 1 - go
	r.phase += dt * (1.6 + r.speed * 0.5)
	local s, slow = math.sin(r.phase), t * 0.9 + r.seed
	local lift, back = math.abs(math.cos(r.phase)) * 0.12 * go, 0
	local sway = math.sin(slow) * 0.035 * idle + s * 0.05 * go
	local lean, yaw = -0.08 * go, s * 0.14 * go
	local headX, headY = math.sin(slow * 0.7) * 0.03, math.sin(slow * 0.45) * 0.26 * idle - yaw * 0.8
	local arm = { L = s * 0.45 * go + 0.03 * math.sin(slow), R = -s * 0.16 * go }
	local fore, side = { L = 0.16 * go, R = 0 }, { L = -0.03 * math.sin(slow * 0.8), R = 0.06 * go }
	local leg = { L = -s * 0.62 * go, R = s * 0.62 * go }
	local shin = { L = math.min(0, -s) * 0.75 * go, R = math.min(0, s) * 0.75 * go }
	local open, k, W, tuck, crouch = 0, 0, 0, 0.17 * go, 0
	if r.atkT then
		k, W = t - r.atkT, r.atkW
		if k > W + 1.05 then
			r.atkT, k = nil, 0
		else
			open = k < W + 0.42 and ease(k / (W * 0.85)) or 1 - math.clamp((k - W - 0.42) / 0.6, 0, 1) ^ 1.5
			local a = whipArm(k, W)
			arm.R = arm.R * (1 - open) + a
			local swing = k < W and ease(k / W) or k < W + 0.14 and 1 - 2 * (k - W) / 0.14 or -math.clamp(1 - (k - W - 0.42) / 0.5, 0, 1)
			lean, yaw = lean + 0.12 * swing, yaw * (1 - open) - 0.3 * swing
			headX, headY = headX - 0.1 * swing, headY * (1 - open) + 0.24 * swing
			arm.L += -0.35 * swing
		end
	end
	if r.hurtT then
		local q = (t - r.hurtT) / 0.35
		if q < 1 then
			local h = q < 0.12 and q / 0.12 or (1 - (q - 0.12) / 0.88) ^ 2
			back, lean, headX = 0.4 * h, lean + 0.16 * h, headX + 0.12 * h
			arm.L -= 0.4 * h
		else
			r.hurtT = nil
		end
	end
	if r.dieT then
		local e = ease((t - r.dieT) / 0.7)
		crouch, lean, yaw, headX, headY, tuck = e, -0.3 * e, 0, -0.45 * e, 0, 0
		leg.L, leg.R, shin.L, shin.R = 1.05 * e, 1.2 * e, -1.9 * e, -2.0 * e
		arm.L, arm.R, k = 0.5 * e, 0.4 * e, 0
	end
	local body = CF(0, lift - 1.55 * crouch, back + 0.5 * crouch) * A(0, yaw, sway * 0.5)
	P.torso, P.head = A(lean, 0, sway), A(headX, headY, -sway)
	P.skirt = A(math.clamp(spring(r, "sk", -lean * 0.8 - 0.2 * go, dt, 45, 4), -0.35, 0.3), 0, spring(r, "sz", -sway * 1.6, dt, 45, 4))
	for _, L in { "L", "R" } do
		local out = L == "L" and -1 or 1
		P["arm" .. L], P["fore" .. L] = A(arm[L], 0, side[L]), A(fore[L], 0, 0)
		P["leg" .. L], P["shin" .. L] = A(leg[L], 0, -out * tuck), A(shin[L], 0, 0)
	end
	-- the whip. `at` is how far the links so far have turned from where they were built, seen from her forearm
	local aim = LASH.aim
	local loose = A(-arm.R * (1 - open) * 0.7, 0, 0) -- at rest it hangs: it doesn't tip about with her arm
	local at = loose * CFrame.fromAxisAngle(aim[1], aim[2] * open)
	P.whip0 = at
	for i = 1, LINKS do
		local q = LASH[i]
		local late = open > 0 and whipArm(k - i * 0.016, W) - whipArm(k - (i - 1) * 0.016, W) or 0
		local stir = math.sin(t * 1.3 + r.seed - i * 0.5) * (0.012 + 0.03 * go) * (1 - open)
		local want = CFrame.fromAxisAngle(V(1, 0, 0), late + stir) * at * CFrame.fromAxisAngle(q[1], q[2] * open)
		P["whip" .. i] = at:Inverse() * want
		at = want
	end
	return body, P
end
local POSES = { blackking = kingPose, bro = broPose, snowman = snowPose, imp = impPose, ogre = ogrePose, basilisk = basiliskPose, lich = lichPose, jacknoir = jackPose, lilcal = calPose }
for kind in U.CREW do POSES[kind] = crewPose end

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
		local s = model:GetScale() -- poses are drawn at scale 1; ScaleTo has already scaled the parts and C1s
		body = body.Rotation + body.Position * s
		local world = {}
		for _, j in r.order do
			local c0 = (j.parent and world[j.parent] or body) * CF(j.at * s) * (P[j.name] or I)
			world[j.name] = c0 * CF(-j.at * s)
			for _, m in j.motors do m.C0 = c0 end
		end
	end
end)

return U
