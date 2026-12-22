--[[ The Felt: the green time-travelling mob the Midnight Crew went after (the intermission, pages 3055 to 3255). Each is numbered
after a pool ball and wears that ball's colours on his hat; Snowman, the eight, is in client/Underlings. Sculpts and motion;
client/Underlings owns them and hands over its sculpting tools (T), as with client/Robots.

ITCHY, number 1 (int-1 01184 full length, 01210_1 close up, 01187_2 on his back without the hat, 01182 and 01187_1 how he moves).
He is fast. Measured off 01184, 900 px sole to crown = 9 studs, a head under Slick: hat 20% of him tall and 31% across its brim;
the head a ball 29% across; the coat 23% across at the shoulders and 25% at the hem, 30% up from the floor; then two pointed tails.
Signature shapes: a yellow bowler with a fat rolled brim; a round head on no neck; a straight slab of tailcoat; the tails, with
daylight between them. Breaks: arms and legs no thicker than the line he is drawn with, hands like a bird's foot. Asymmetry: the
hat tips, the coat laps to one side, one hand up and one down. Attitude: too much coffee. He doesn't stand, he waits to go.

CANS, number 15 (01330 full length coming through a wall, 01334_1 and 01336 face and hat, 01331 the punch). He hits people so hard
that they land in next week. Off 01330, 1015 px = 12 studs: the coat 72% of him across, him and his arms wider than he is tall;
the hat 35% across; the head 35%, a box hung low in front of his chest with the shoulders up level with his eyes; a jaw wider than
the head that shuts outside it; fists 21% across; shorts, and under them two legs like Itchy's.
Signature shapes: the wall of a coat; the drawer of a jaw with pegs for teeth; the fists; the legs that can't be holding that up; a
bowler too small for him, white with a dark red stripe. Breaks: elbows out, one fist across his belly. Asymmetry: one arm folded, one
hanging, the hat well over to one side, the pegs. Attitude: nobody has ever told him no.

Colours off the panels: skin and cloth the same green, everything drawn round in a darker one, eyes and shirts and nails a bright
one. The comic has no other shade, so nothing else here does either. ]]

return function(T)
	local Sculpt, V, CF, A, TAU = T.Sculpt, Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
	local lathe, skin, outward, slab, plate, seam, spline, link, box, disc = T.lathe, T.skin, T.outward, T.slab, T.plate, T.seam, T.spline, T.link, T.box, T.disc
	local smooth, ease, spring, PAPER = T.smooth, T.ease, T.spring, T.PAPER
	-- Colours are written as the panels have them and taken down here: at full strength the game's light and bloom turn them to neon
	-- (the approved models are black, so they never had to be). Judged in Karkat's hive, beside the player.
	local function rgb(h) local c = Color3.fromHex(h) return Color3.new(c.R * 0.62, c.G * 0.62, c.B * 0.62) end
	local GREEN, DARK, BRIGHT = rgb("2ED73A"), rgb("0F7A13"), rgb("5CFF74") -- off the panels 2ED73A, 19A41C, 0AFF48: pulled apart, or the light runs them together
	local function cloth(w) return { color = GREEN, ink = w or 0.05, inkColor = DARK, crease = 60, soft = 0.35 } end
	local LINE = { color = DARK, ink = 0 }
	local LIMB = { color = rgb("19A41C"), ink = 0.025, inkColor = rgb("0A5A0E"), crease = 60, soft = 0.3 }
	local function lit(w) return { color = BRIGHT, ink = w or 0.03, inkColor = DARK, facing = PAPER } end
	local F = { looks = { itchy = { {} }, cans = { {} } }, parts = {}, pose = {}, moves = { "present" } }

	local function groupsOf()
		local groups = {}
		local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
		local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end
		return groups, group, add
	end
	-- An arm or a leg: one tube through ctrl, cut in the middle into two halves that bend on a ball.
	local function limb(group, add, up, down, parent, ctrl, sides, opts)
		local p, r = spline(ctrl, 40)
		add(group(up, CF(p[1]), parent), link(p, r, 1, 21, false, true, sides, 0), opts)
		local low = group(down, CF(p[21]), up)
		add(low, link(p, r, 21, 41, true, false, sides, 0), opts)
		return low, p[41], (p[41] - p[39]).Unit
	end
	local function oval(cx, cy, rx, ry, tilt) -- an outline for plate()
		local t = {}
		for i = 0, 11 do
			local x, y = math.cos(i / 12 * TAU) * rx, math.sin(i / 12 * TAU) * ry
			t[i + 1] = { cx + x * math.cos(tilt) - y * math.sin(tilt), cy + x * math.sin(tilt) + y * math.cos(tilt) }
		end
		return t
	end
	local function sole(add, g, at, yaw, len, w, h) -- a foot is a flat-bottomed oval, and that is all
		local cf = CF(at.X, 0, at.Z) * A(0, yaw, 0) * CF(0, 0, -len * 0.18)
		add(g, Sculpt.shape():blob(cf * CF(0, h * 0.5, 0), w, h * 0.62, len / 2, 20):warp(function(p) return V(p.X, math.max(p.Y, 0.01), p.Z) end), cloth(0.04))
	end
	-- A pool ball's number: a white disc with the figure on it, at (x, y) on a hat. strokes: lines in units of the disc's radius.
	local FIGURE = {
		["1"] = { { { 0.16, 0.34 }, { -0.02, 0.5 }, { -0.02, -0.5 } }, { { 0.24, -0.5 }, { -0.28, -0.5 } } },
		["5"] = { { { -0.26, 0.48 }, { 0.2, 0.48 }, { 0.24, 0.04 }, { -0.06, 0.12 }, { -0.28, -0.12 }, { -0.2, -0.42 }, { 0.04, -0.52 }, { 0.26, -0.4 } } },
	}
	local function number(add, g, surf, x, y, r, text, color)
		plate(add, g, surf, oval(x, y, r, r, 0), 0.03, { color = rgb("F2F2F4"), ink = 0, facing = PAPER }, { x, y })
		for i = 1, #text do
			local off = (i - (#text + 1) / 2) * -0.62 -- the reader's right is the wearer's left
			for _, s in FIGURE[text:sub(i, i)] do
				local pts = {}
				for k, q in s do pts[k] = { x + (off + q[1]) * r, y + q[2] * r } end
				seam(add, g, surf, pts, 0.03 + r * 0.08, r * 0.125, { color = color, ink = 0 })
			end
		end
	end

	------------------------------------------------------------------ ITCHY
	local I_HEAD = smooth({ { 5.85, 0 }, { 5.852, 0.3 }, { 5.95, 0.66 }, { 6.2, 1.03 }, { 6.6, 1.26 }, { 7.1, 1.33 }, { 7.45, 1.2 }, { 7.9, 0.95 }, { 8.2, 0.62 }, { 8.32, 0.28 }, { 8.33, 0 } }, 2)
	local I_COAT = smooth({ { 2.7, 0 }, { 2.701, 1.24 }, { 3.2, 1.19 }, { 4.0, 1.12 }, { 5.0, 1.05 }, { 5.6, 1.0 }, { 5.95, 0.84 }, { 6.12, 0.5 }, { 6.16, 0.2 }, { 6.161, 0 } }, 2)
	local I_CROWN = smooth({ { 7.5, 0 }, { 7.501, 1.19 }, { 7.9, 1.17 }, { 8.3, 1.07 }, { 8.64, 0.86 }, { 8.86, 0.55 }, { 8.97, 0.22 }, { 9.0, 0 } }, 2)
	local IZ, ID, IC = -0.3, 0.92, 0.7

	function F.parts.itchy()
		local groups, group, add = groupsOf()
		local torso = group("torso", CF(0, 2.8, 0))
		add(torso, lathe(I_COAT, IC, 44, 0, 2.4), cloth(0.055))
		local front = skin(I_COAT, IC, 2.4, 0)
		-- the shirt, sunk between the coat's rolled edges; its studs; the bow tie
		local EDGE = { { 0.4, 5.86 }, { 0.5, 5.4 }, { 0.49, 4.9 }, { 0.4, 4.45 }, { 0.2, 4.06 }, { -0.2, 4.06 }, { -0.4, 4.45 }, { -0.49, 4.9 }, { -0.5, 5.4 }, { -0.4, 5.86 } }
		plate(add, torso, front, EDGE, 0.02, { color = BRIGHT, ink = 0 }, { 0, 5.0 })
		seam(add, torso, front, EDGE, 0.03, 0.042, LINE)
		seam(add, torso, front, { { -0.05, 5.5 }, { -0.12, 4.08 } }, 0.02, 0.018, LINE)
		for i = 0, 4 do
			local p = front(0.1 - i * 0.015, 5.2 - i * 0.24)
			add(torso, disc(CFrame.lookAt(p, p + outward(front, 0.1, 5.2 - i * 0.24)), 0.042, -0.02, 0.045, 10), LINE)
		end
		for s = -1, 1, 2 do
			slab(add, torso, front, { { s * 0.04, 5.86 }, { s * 0.38, 5.9 }, { s * 0.34, 5.66 }, { s * 0.1, 5.6 } }, 0.06, lit(0.02)) -- the collar's wings
			slab(add, torso, front, { { s * 0.08, 5.56 }, { s * 0.62, 5.72 }, { s * 0.66, 5.3 }, { s * 0.08, 5.42 } }, 0.13, LIMB)
		end
		add(torso, Sculpt.shape():blob(CF(front(0, 5.49) + V(0, 0, -0.1)), 0.12, 0.12, 0.09, 12), LIMB)
		-- the coat laps over to his left, two buttons; a line down the back where it splits
		seam(add, torso, front, { { -0.2, 4.05 }, { -0.8, 4.05 }, { -0.92, 2.72 } }, 0.012, 0.03, LINE)
		for _, q in { { -0.58, 3.68 }, { -0.64, 3.12 } } do
			local p = front(q[1], q[2])
			add(torso, disc(CFrame.lookAt(p, p + outward(front, q[1], q[2])), 0.09, -0.02, 0.05, 14), LIMB)
		end
		local function rear(x, y) return front(-x, y) * V(-1, 1, -1) end
		seam(add, torso, rear, { { 0, 5.6 }, { 0, 2.74 } }, 0.01, 0.022, LINE)
		for s = -1, 1, 2 do -- the tails: straight on the inside, cut away on the outside, to a point
			local g = group("tail" .. (s < 0 and "L" or "R"), CF(s * 0.6, 2.82, 0.55), "torso")
			add(g, T.sheet(8, 12, function(u, v)
				local x = 0.05 + u * 1.1 * (1 - 0.12 * v)
				local y = 2.9 - v * (1.85 - 1.0 * u ^ 1.6)
				local z = IC * 1.2 * (1 - math.min(x / 1.24, 0.98) ^ 2.4) ^ (1 / 2.4)
				return V(s * x, y, z - 0.03 + 0.1 * v * v)
			end, function(p) return V(0, p.Y, 0) end, 0.07, GREEN, DARK), cloth(0.04))
		end

		-- the head: a ball, an eye out at each side of it, a mouth he can't get a word out of fast enough
		local head = group("head", CF(0, 6.0, -0.1), "torso")
		add(head, lathe(I_HEAD, ID, 44, IZ, 2.1), cloth(0.055))
		local face = skin(I_HEAD, ID, 2.1, IZ)
		for s = -1, 1, 2 do
			local k = s > 0 and 1 or 0.88 -- one eye wider than the other
			plate(add, head, face, oval(s * 0.66, 6.98, 0.24 * k, 0.17 * k, 0), 0.045, lit(0.035), { s * 0.66, 6.98 })
			seam(add, head, face, { { s * 0.4, 7.0 }, { s * 0.5, 7.12 }, { s * 0.6, 7.21 } }, 0.004, 0.018, LINE) -- a tic of a brow
			seam(add, head, face, { { s * 0.8, 6.74 }, { s * 0.68, 6.68 }, { s * 0.55, 6.74 } }, 0.004, 0.017, LINE) -- he hasn't slept
		end
		local M = { { 0.42, 6.56 }, { 0.36, 6.66 }, { -0.36, 6.6 }, { -0.42, 6.46 }, { -0.1, 6.47 } }
		plate(add, head, face, M, 0.025, lit(0.028), { 0, 6.55 })
		seam(add, head, face, { { 0.39, 6.59 }, { -0.4, 6.52 } }, 0.03, 0.013, LINE)
		for i = -1, 1 do seam(add, head, face, { { i * 0.18, 6.63 }, { i * 0.18, 6.49 } }, 0.03, 0.009, LINE) end

		-- the bowler
		local yellow = { color = rgb("F5DD00"), ink = 0.05, inkColor = rgb("C79400") }
		local hat = group("hat", CF(0, 7.45, IZ), "head")
		local pivot = CF(0, 7.4, IZ)
		local tilt = pivot * A(0.02, 0, 0.075) * pivot:Inverse()
		local function addH(g, shape, opts) add(g, shape:warp(function(p) return tilt * p end), opts) end
		addH(hat, lathe(smooth({ { 7.2, 0 }, { 7.201, 1.2 }, { 7.24, 1.36 }, { 7.36, 1.45 }, { 7.5, 1.44 }, { 7.6, 1.34 }, { 7.62, 1.16 }, { 7.621, 0 } }, 2), 0.96, 48, IZ):warp(function(p)
			return V(p.X, p.Y + 0.09 * (p.X / 1.4) ^ 2, p.Z) -- curled up at the sides
		end), yellow)
		addH(hat, lathe(I_CROWN, 0.96, 44, IZ, 2.15), yellow)
		number(addH, hat, skin(I_CROWN, 0.96, 2.15, IZ), -0.42, 8.12, 0.29, "1", rgb("C79400"))

		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local up = s > 0 -- his right hand is up in front of him, going; the left hangs, going
			local fore, wrist, dir = limb(group, add, "arm" .. L, "fore" .. L, "torso", up and { { 0.95, 5.35, -0.1, 0.1 }, { 1.6, 4.75, 0.1, 0.095 }, { 1.95, 4.35, -0.1, 0.09 }, { 1.95, 4.85, -0.65, 0.09 }, { 1.75, 5.35, -0.95, 0.085 } }
				or { { -0.95, 5.35, -0.1, 0.1 }, { -1.5, 4.8, 0.15, 0.095 }, { -1.85, 4.2, 0.12, 0.09 }, { -1.95, 3.6, -0.15, 0.09 }, { -1.85, 3.1, -0.42, 0.085 } }, 12, LIMB)
			local hand = group("hand" .. L, CF(wrist), "fore" .. L)
			local h = CFrame.lookAt(wrist, wrist + dir, V(0, 0, up and 1 or -1))
			add(hand, Sculpt.shape():blob(h * CF(0, 0, -0.06), 0.13, 0.11, 0.16, 12), LIMB)
			for i = -1, 1 do -- three fingers, spread
				local a = i * 0.62
				local d = V(math.sin(a), 0, -math.cos(a))
				add(hand, Sculpt.shape():tube({ h.Position, h * (d * 0.25), h * (d * 0.46 + V(0, -0.05, 0)), h * (d * 0.6 + V(0, -0.14, 0)) }, { 0.075, 0.075, 0.07, 0.045 }, 9), LIMB)
			end
			local shin, ankle = limb(group, add, "leg" .. L, "shin" .. L, nil, { { s * 0.62, 2.95, 0.05, 0.11 }, { s * 0.8, 2.2, -0.12, 0.1 }, { s * 0.92, 1.5, -0.22, 0.095 }, { s * 0.98, 0.8, -0.05, 0.095 }, { s * 1.0, 0.2, 0.08, 0.1 } }, 12, LIMB)
			local foot = group("foot" .. L, CF(ankle), "shin" .. L)
			sole(add, foot, ankle, -s * 0.5, 1.35, 0.29, 0.36)
		end
		return groups, V(2.6, 9, 1.8)
	end

	------------------------------------------------------------------ CANS
	local C_COAT = smooth({ { 2.0, 0 }, { 2.001, 4.1 }, { 2.6, 4.08 }, { 4.5, 3.95 }, { 6.5, 3.78 }, { 8.0, 3.55 }, { 9.0, 3.05 }, { 9.6, 2.2 }, { 9.9, 1.2 }, { 9.98, 0.4 }, { 10.0, 0 } }, 2)
	local CD = 0.64
	local function hunch(y) return -1.0 * math.clamp((y - 2) / 8, 0, 1) ^ 2 end -- he leans over whoever it is
	local HZ, HD, HK = -2.75, 0.74, 3.6
	local C_HEAD = smooth({ { 6.5, 0 }, { 6.501, 1.92 }, { 7.0, 1.98 }, { 8.0, 2.02 }, { 9.0, 2.0 }, { 9.5, 1.86 }, { 9.85, 1.4 }, { 9.95, 0.6 }, { 9.96, 0 } }, 2)
	local C_JAW = smooth({ { 5.7, 0 }, { 5.701, 1.75 }, { 5.8, 2.02 }, { 6.05, 2.16 }, { 6.45, 2.2 }, { 6.74, 2.17 }, { 6.84, 2.06 }, { 6.841, 0 } }, 2)
	local C_CROWN = smooth({ { 9.6, 0 }, { 9.601, 1.8 }, { 10.2, 1.8 }, { 10.8, 1.7 }, { 11.35, 1.42 }, { 11.75, 0.98 }, { 11.95, 0.45 }, { 12.0, 0.01 } }, 2)

	-- A fist like a ham: cf at the wrist, -Z out along the arm, +Y the back of the hand; s: which side the thumb is on.
	local function ham(add, g, cf, s)
		add(g, Sculpt.shape():blob(cf * CF(0, 0, -0.62), 1.08, 0.86, 1.02, 26), cloth(0.06))
		add(g, lathe({ { -0.12, 0 }, { -0.119, 0.86 }, { -0.06, 1.0 }, { 0.08, 1.0 }, { 0.14, 0.86 }, { 0.141, 0 } }, 0.9, 30):place(cf * A(math.pi / 2, 0, 0), 1), cloth(0.05)) -- the end of the sleeve
		for i = 0, 3 do -- knuckles, and the fingers rolled under
			local x = s * (-0.72 + i * 0.47)
			local r = i == 0 and 0.25 or 0.29
			local b = cf * CF(x, 0, 0)
			local p, w = spline({ { 0, 0.42, -0.95, r * 0.9 }, { 0, 0.3, -1.5, r }, { 0, -0.2, -1.72, r }, { 0, -0.62, -1.42, r }, { 0, -0.72, -1.02, r * 0.8 } }, 12)
			for k, q in p do p[k] = b * q end
			add(g, Sculpt.shape():tube(p, w, 14), cloth(0.045))
			add(g, Sculpt.shape():blob(b * CF(0, -0.72, -1.0) * A(0.5, 0, 0), r * 0.72, 0.16, 0.26, 12), lit(0.025)) -- his nails are the bright green
		end
		local p, w = spline({ { s * 0.85, 0.05, -0.35, 0.34 }, { s * 1.12, -0.25, -0.85, 0.34 }, { s * 0.8, -0.72, -1.35, 0.32 }, { s * 0.25, -0.98, -1.5, 0.26 } }, 14)
		for k, q in p do p[k] = cf * q end
		add(g, Sculpt.shape():tube(p, w, 16), cloth(0.045))
		add(g, Sculpt.shape():blob(cf * CF(s * 0.32, -1.16, -1.52) * A(0, s * 1.2, 0), 0.26, 0.13, 0.36, 14), lit(0.03))
	end

	function F.parts.cans()
		local groups, group, add = groupsOf()
		local torso = group("torso", CF(0, 2.0, 0))
		local function lean(p) return V(p.X, p.Y, p.Z + hunch(p.Y)) end
		local rings = {} -- the lean is in the rings, not bent in after: a shape's core stays put when it is warped, and the top of the coat turned inside out
		for i, h in C_COAT do rings[i] = { cf = CF(0, h[1], hunch(h[1])) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2] * CD, prof = function(a) return T.boxy(a, 3) end } end
		add(torso, Sculpt.shape():loft(rings, 64), cloth(0.09))
		local flat = skin(C_COAT, CD, 3, 0)
		local function front(x, y) return lean(flat(x, y)) end
		-- under the chin: the shirt, the bow tie; then the coat's edge, across and down
		local Vee = { { 1.35, 6.5 }, { 0.8, 5.35 }, { 0, 4.35 }, { -0.8, 5.35 }, { -1.35, 6.5 } }
		plate(add, torso, front, Vee, 0.03, { color = BRIGHT, ink = 0 }, { 0, 5.6 })
		seam(add, torso, front, { Vee[1], Vee[2], Vee[3], Vee[4], Vee[5] }, 0.05, 0.075, LINE)
		for s = -1, 1, 2 do
			slab(add, torso, front, { { s * 0.12, 5.28 }, { s * 0.72, 5.52 }, { s * 0.74, 4.9 }, { s * 0.12, 5.08 } }, 0.2, LIMB)
			local L = { { s * 1.35, 6.5 }, { s * 1.95, 6.3 }, { s * 1.5, 5.2 }, { s * 0.8, 5.35 } } -- lapels
			slab(add, torso, front, L, 0.12, cloth(0.04))
			slab(add, torso, front, { { s * 0.8, 5.35 }, { s * 1.5, 5.2 }, { s * 0.12, 4.05 }, { s * 0.02, 4.35 } }, 0.12, cloth(0.04))
		end
		add(torso, Sculpt.shape():blob(CF(front(0, 5.18) + V(0, 0, -0.16)), 0.2, 0.2, 0.14, 14), LIMB)
		seam(add, torso, front, { { 0.02, 4.1 }, { -0.8, 3.88 }, { -1.55, 3.84 }, { -1.75, 2.9 }, { -1.95, 2.03 } }, 0.015, 0.05, LINE)
		for _, q in { { -1.2, 3.35 }, { -1.35, 2.6 } } do
			local p = front(q[1], q[2])
			add(torso, disc(CFrame.lookAt(p, p + outward(front, q[1], q[2])), 0.17, -0.03, 0.09, 16), LIMB)
		end
		seam(add, torso, function(x, y) local p = flat(-x, y) return V(-p.X, p.Y, -p.Z + hunch(y)) end, { { 0, 9.0 }, { 0, 2.05 } }, 0.015, 0.045, LINE)
		-- the shorts, one slab with a nick in it
		local hips = group("hips", CF(0, 2.0, 0))
		add(hips, lathe({ { 1.15, 0 }, { 1.151, 3.8 }, { 1.4, 3.84 }, { 2.1, 3.86 }, { 2.101, 0 } }, CD, 72, 0, 3):warp(function(p)
			return math.abs(p.X) < 0.24 and p.Y < 1.6 and V(p.X, 1.85, p.Z) or p
		end), cloth(0.07))

		-- the head hangs in front of his chest, and the jaw shuts outside it like a drawer
		local head = group("head", CF(0, 8.0, -1.6), "torso")
		add(head, lathe(C_HEAD, HD, 56, HZ, HK), cloth(0.075))
		local face = skin(C_HEAD, HD, HK, HZ)
		for s = -1, 1, 2 do
			plate(add, head, face, { { s * 0.16, 7.66 }, { s * 0.3, 7.86 }, { s * 0.58, 8.02 }, { s * 0.86, 8.02 }, { s * 0.98, 7.88 }, { s * 0.88, 7.7 }, { s * 0.6, 7.58 }, { s * 0.32, 7.56 } }, 0.05, lit(0.045), { s * 0.57, 7.78 })
			seam(add, head, face, { { s * 0.1, 7.92 }, { s * 0.3, 8.1 }, { s * 0.62, 8.28 }, { s * 1.05, 8.3 } }, 0.02, 0.045, LINE) -- a scowl
			seam(add, head, face, { { s * 0.5, 7.38 }, { s * 0.85, 7.42 }, { s * 1.08, 7.56 } }, 0.004, 0.022, LINE)
		end
		seam(add, head, face, { { 0.03, 8.32 }, { -0.03, 7.95 } }, 0.006, 0.026, LINE)
		add(head, lathe({ { 6.2, 0 }, { 6.201, 1.6 }, { 6.52, 1.75 }, { 6.521, 0 } }, HD, 40, HZ, HK), LINE) -- the roof of his mouth
		local function peg(g, p, r, h, dir) -- a tooth: up from the jaw or down from the lip
			add(g, Sculpt.shape():tube({ p - V(0, dir * 0.12, 0), p + V(0, dir * h * 0.5, 0), p + V(0, dir * h * 0.85, 0), p + V(0, dir * h, 0) }, { r, r, r * 0.72, 0 }, 14), lit(0.035))
		end
		for _, q in { { 1.15, 0.17, 0.3 }, { 0.72, 0.2, 0.38 }, { -0.55, 0.18, 0.34 }, { -1.45, 0.19, 0.42 } } do peg(head, face(q[1], 6.55) + V(0, 0, 0.18), q[2], q[3], -1) end
		local jaw = group("jaw", CF(0, 6.9, -1.7), "head")
		add(jaw, lathe(C_JAW, 0.82, 60, HZ - 0.12, HK), cloth(0.08))
		add(jaw, lathe({ { 6.8, 0 }, { 6.801, 1.96 }, { 6.86, 1.9 }, { 6.861, 0 } }, 0.8, 44, HZ - 0.12, HK), LINE)
		local lip = skin(C_JAW, 0.82, HK, HZ - 0.12)
		for _, q in { { 1.7, 0.2, 0.42 }, { 1.2, 0.17, 0.3 }, { -1.62, 0.18, 0.36 } } do peg(jaw, lip(q[1], 6.78) + V(0, 0.02, 0.1), q[2], q[3], 1) end
		seam(add, jaw, lip, { { 1.85, 6.5 }, { 1.95, 6.3 } }, 0.004, 0.03, LINE)

		-- the hat: white, a dark red stripe over the top of it, much too small
		local RED, WHITE = rgb("92000F"), rgb("DEDEE3")
		local hat = group("hat", CF(0, 9.5, HZ), "head")
		local pivot = CF(0, 9.4, HZ)
		local tilt = pivot * A(0.05, 0, 0.17) * pivot:Inverse()
		local function addH(g, shape, opts) add(g, shape:warp(function(p) return tilt * p end), opts) end
		local white = { color = WHITE, ink = 0.075, inkColor = rgb("808085") }
		local STRIPE = 0.84
		local function striped(profile, squash, k) -- a lathe whose corners run along the edge of the stripe, so that it is a line and not a row of teeth
			local rings = {}
			local all = {}
			for i, h in profile do -- with a ring just where the stripe closes over the top
				local q = profile[i - 1]
				if q and (q[2] - STRIPE) * (h[2] - STRIPE) < 0 then local f = (STRIPE - q[2]) / (h[2] - q[2]) table.insert(all, { q[1] + (h[1] - q[1]) * f, STRIPE }) end
				table.insert(all, h)
			end
			for i, h in all do
				local function at(a) local w = h[2] * T.boxy(a, k) return V(math.cos(a) * w, h[1], math.sin(a) * w * squash + HZ) end
				local lo, hi = 0.08, math.pi / 2
				for _ = 1, 20 do local m = (lo + hi) / 2 if at(m).X > STRIPE then lo = m else hi = m end end
				local pts = {}
				for _, arc in { { -lo, lo, 22 }, { lo, math.pi - lo, 14 }, { math.pi - lo, math.pi + lo, 22 }, { math.pi + lo, math.pi * 2 - lo, 14 } } do
					for j = 0, arc[3] - 1 do table.insert(pts, at(arc[1] + (arc[2] - arc[1]) * j / arc[3])) end
				end
				rings[i] = { cf = CF(0, h[1], HZ), pts = pts }
			end
			return Sculpt.shape():loft(rings, 72):paint(function(c) return math.abs(c.X) < STRIPE - 5e-3 and RED or WHITE end)
		end
		addH(hat, striped(smooth({ { 9.12, 0.01 }, { 9.121, 2.0 }, { 9.2, 2.3 }, { 9.42, 2.5 }, { 9.68, 2.48 }, { 9.86, 2.26 }, { 9.9, 1.9 }, { 9.901, 0.01 } }, 2), 0.88, 2):warp(function(p)
			return V(p.X, p.Y + 0.16 * (p.X / 2.5) ^ 2, p.Z)
		end), white)
		addH(hat, striped(C_CROWN, 0.9, 2.15), white)
		number(addH, hat, skin(C_CROWN, 0.9, 2.15, HZ), -0.1, 10.75, 0.46, "15", RED)

		for s = -1, 1, 2 do
			local L = s < 0 and "L" or "R"
			local fore, wrist, dir = limb(group, add, "arm" .. L, "fore" .. L, "torso", s > 0 and { { 3.0, 8.3, -0.6, 1.4 }, { 4.7, 7.5, -0.4, 1.34 }, { 5.45, 5.9, -0.6, 1.24 }, { 4.6, 4.75, -2.2, 1.08 }, { 3.2, 4.65, -3.3, 0.96 } }
				or { { -3.0, 8.3, -0.6, 1.4 }, { -4.9, 7.9, -0.4, 1.32 }, { -5.75, 6.6, -0.5, 1.2 }, { -5.8, 5.4, -0.9, 1.08 }, { -5.65, 4.5, -1.3, 0.96 } }, 26, cloth(0.08))
			local hand = group("hand" .. L, CF(wrist), "fore" .. L)
			add(groups[#groups - 2], Sculpt.shape():blob(CF(s * 2.8, 8.15, -0.6), 1.5, 1.5, 1.5, 28), cloth(0.08)) -- the ball of the shoulder
			ham(add, hand, s > 0 and CFrame.lookAt(wrist, wrist + dir, V(0, 0.35, -1)) or CFrame.lookAt(wrist, wrist + dir, V(-0.8, 0, -0.6)), s > 0 and -1 or 1)
			local shin, ankle = limb(group, add, "leg" .. L, "shin" .. L, "hips", { { s * 2.55, 1.9, -0.1, 0.24 }, { s * 2.7, 1.5, -0.22, 0.22 }, { s * 2.78, 1.05, -0.28, 0.21 }, { s * 2.8, 0.65, -0.18, 0.21 }, { s * 2.8, 0.25, 0, 0.22 } }, 14, LIMB)
			local foot = group("foot" .. L, CF(ankle), "shin" .. L)
			sole(add, foot, ankle, -s * 0.4, 1.95, 0.46, 0.5)
		end
		return groups, V(8, 12, 5)
	end

	------------------------------------------------------------------ what is drawn round them (client/FX, through client/Ink)
	-- The clock face that stands behind Itchy when he winds himself up (01184): one stud in radius, facing -Z.
	function F.clock()
		local list = {}
		local pale, mid = rgb("E2D61E"), rgb("7A6C00")
		local function add(shape, color) table.insert(list, { shape, { color = color, ink = 0, facing = PAPER } }) end
		local function band(r0, r1, z, color) -- right through the face: it is read from behind as well
			local rings = {}
			for i, q in { { r0, -z }, { r1, -z }, { r1, z }, { r0, z }, { r0, -z } } do rings[i] = { cf = CF(0, 0, q[2]), rx = q[1], ry = q[1] } end
			add(Sculpt.shape():loft(rings, 48), color)
		end
		add(disc(CF(0, 0, 0), 0.98, -0.02, 0, 48), pale)
		band(0.93, 1, 0.03, mid) band(0.6, 0.64, 0.03, mid) band(0.2, 0.24, 0.03, mid)
		for i = 0, 11 do
			local a = A(0, 0, i / 12 * TAU)
			add(box(a * CF(0, 0.77, 0), i % 3 == 0 and 0.1 or 0.05, 0.2, 0.06, 0.005), mid)
			add(box(a * CF(0, 0.42, 0), 0.03, 0.36, 0.06, 0.005), mid)
		end
		return list
	end
	function F.rock() -- a lump of whatever Cans came through
		local s = Sculpt.shape():blob(CF(), 0.8, 0.62, 0.9, 7)
		s:warp(function(p) return p * (1 + 0.45 * math.noise(p.X * 2.1, p.Y * 2.3 + 4, p.Z * 1.9)) end)
		return { { s, { color = rgb("4A8A40"), ink = 0.07, inkColor = rgb("1E4418"), crease = 20 } } }
	end

	------------------------------------------------------------------ motion
	--[[ ITCHY never holds still: he shakes, taps a foot, looks at something else. Walk: his legs are a blur and his body doesn't move.
	Attack: a flurry, too fast to count. Hurt: spun half round. Beaten: he trips over nothing, goes up, comes down on his side with a leg in the
	air, and the hat lands after him (01187_2). ]]
	function F.pose.itchy(r, dt, t)
		local P = {}
		local go = math.clamp(r.speed / 12, 0, 1)
		r.phase += dt * (3 + math.min(r.speed, 70) * 0.85)
		local s = math.sin(r.phase)
		local w = t + r.seed
		local function jit(k) return math.noise(t * 17, k + r.seed) end -- the shakes
		local lean, twist, lift, back = -0.3 * go, 0, 0.07 * math.abs(s) * go, 0
		local look = math.noise(math.floor(w * 1.7) * 0.73, r.seed) * 1.5 * (1 - go) -- the head snaps, it doesn't turn
		local headX, headZ = 0.05 * jit(1) + 0.18 * go, 0.09 * jit(2)
		local arm = { L = 0.12 * jit(3) - 1.1 * go, R = 0.16 * jit(4) - 0.9 * go }
		local fore = { L = 0.25 * jit(5), R = 0.4 * jit(6) }
		local out = { L = 0.1, R = 0.1 }
		local leg = { L = s * 1.05 * go, R = -s * 1.05 * go }
		local shin = { L = -math.max(-s, 0) * 1.3 * go, R = -math.max(s, 0) * 1.3 * go }
		local tap = math.max(0, math.sin(w * 26)) * (1 - go) * (math.floor(w / 1.3) % 3 > 0 and 1 or 0)
		local hat = CF()
		if r.act == "present" then
			local k = t - r.actT
			if k < 2.6 then -- he looks left, right, left, right, then straight at you
				look = k < 1.6 and (math.floor(k / 0.2) % 2 == 0 and 0.9 or -0.9) or 0
				headX = k > 1.6 and -0.2 or 0
				local e = math.clamp((k - 1.5) / 0.15, 0, 1) * (1 - ease((k - 2.2) / 0.4))
				arm.L, arm.R, out.L, out.R = 0.5 * e, 0.5 * e, 1.1 * e, 1.1 * e
				lift += 0.7 * math.sin(math.clamp((k - 1.5) / 0.35, 0, 1) * math.pi)
			else r.act = nil end
		end
		if r.atkT then
			local k, W = t - r.atkT, r.atkW
			if k < W then
				local e = ease(k / W)
				lean, twist, arm.R, arm.L, fore.R, look = lean + 0.2 * e, 0.5 * e, -0.7 * e, 0.9 * e, 0.9 * e, 0
				back = 0.4 * e
			elseif k < W + 0.42 then
				local f = (k - W) / 0.42
				local jab = math.sin(f * math.pi * 6) -- right, left, right, left, right, left
				local e = math.sin(math.min(f * 3, 1) * math.pi / 2) * (1 - math.max(0, f - 0.75) * 4)
				lean, twist, look, headX = lean - 0.35 * e, -0.45 * jab * e, 0, -0.15
				arm.R, arm.L = (0.9 + 0.7 * jab) * e, (1.5 - 0.7 * jab) * e
				fore.R, fore.L, back = -0.5 * jab * e, 0.6 * jab * e, -0.6 * e
			else r.atkT = nil end
		end
		if r.hurtT then
			local k = (t - r.hurtT) / 0.35
			if k < 1 then
				local h = (1 - k) ^ 2
				twist += 1.3 * h
				lean += 0.35 * h
				out.L, out.R = out.L + 0.9 * h, out.R + 0.9 * h
				hat = CF(0, 0.35 * math.sin(k * math.pi), 0)
			else r.hurtT = nil end
		end
		local body = CF(0.03 * jit(7) * (1 - go), lift, back) * A(lean, 0, 0)
		if r.dieT then
			local k = t - r.dieT
			local f = math.clamp(k / 0.55, 0, 1) -- up and over
			local b = math.abs(math.sin(math.clamp((k - 0.55) / 0.35, 0, 1) * math.pi)) * 0.35
			local e = ease(f)
			body = CF(0, 2.6 * math.sin(f * math.pi) + b + 1.05 * e, -0.8 * f) * A(0, 0.5 * e, -1.45 * e) -- he comes down on his side
			lean, twist, look, headX, headZ = 0, 0.2 * e, 0.3, 0, 0.12 * e
			arm.L, arm.R, out.L, out.R = 0.6 * e, -0.5 * e, 0.9 * e, 0.5 * e
			fore.L, fore.R = 0.4 * e, 0.6 * e
			leg.L, leg.R, shin.L, shin.R, tap = 0.9 * e + 0.12 * math.sin(math.max(0, k - 0.9) * 14) * math.exp(-math.max(0, k - 0.9) * 4), -0.35 * e, -1.0 * e, -0.2 * e, 0
			local h = math.clamp(k / 1.15, 0, 1) -- the hat goes straight up and takes its time
			hat = CF(1.6 * h, 5.2 * math.sin(math.min(h, 0.9) * math.pi) * (1 - h * 0.25), -0.6 * h) * A(0, 0, -5.4 * h)
		end
		P.torso = A(0, twist, 0)
		P.head = A(headX, look * 0.75, headZ)
		P.hat = hat
		for _, L in { "L", "R" } do
			local side = L == "L" and -1 or 1
			P["arm" .. L] = A(arm[L], 0, side * out[L])
			P["fore" .. L] = A(fore[L], 0, 0)
			P["hand" .. L] = A(0.5 * jit(side + 11), 0, 0.5 * jit(side + 14))
			P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(shin[L], 0, 0)
			P["foot" .. L] = A(-(leg[L] + shin[L]) * 0.7 + (L == "R" and 0.35 * tap or 0), 0, 0)
			local trail = spring(r, "tail" .. L, 0.85 * go + 0.05 * jit(side + 20), dt, 90, 9)
			P["tail" .. L] = A(-trail + 0.12 * s * side * go, 0, side * 0.08 * go)
		end
		return body, P
	end

	--[[ CANS is slow until he isn't. Idle: he breathes like a bellows and grinds his jaw. Walk: the coat rocks from side to side over legs
	going much too fast. Attack: the hanging arm goes all the way back, mouth open; then the whole of him goes into it. Hurt: only the hat
	notices. Beaten: he looks surprised, sways one way, then the other, and comes down on his face like a wardrobe. ]]
	function F.pose.cans(r, dt, t)
		local P = {}
		local go = math.clamp(r.speed / 8, 0, 1)
		r.phase += dt * (1.5 + r.speed * 0.62)
		local s, w = math.sin(r.phase), t + r.seed
		local breath = math.sin(w * 1.5)
		local lean, twist, roll, back, lift = -0.05 * go, 0, 0.085 * s * go, 0, 0
		local headX, headY, headZ = 0.025 * breath, math.sin(w * 0.45) * 0.16 * (1 - go), -0.05 * s * go
		local jaw = 0.1 * math.max(0, math.sin(w * 2.6)) * (math.floor(w / 4) % 2)
		local arm = { L = 0.04 * breath + 0.35 * s * go, R = 0.03 * breath - 0.18 * s * go }
		local fore, out = { L = 0, R = 0 }, { L = 0.03 * breath, R = 0.03 * breath }
		local leg = { L = s * 0.6 * go, R = -s * 0.6 * go }
		local hatUp = 0
		if r.act == "present" then
			local k = t - r.actT
			if k < 3.4 then -- through the wall with his head down; then the roar
				local a = ease(k / 0.35)
				local e = ease((k - 1.2) / 0.3) * (1 - ease((k - 2.6) / 0.6))
				back, headX, lean = 3 * (1 - a), 0.3 * (1 - ease((k - 0.8) / 0.4)) - 0.22 * e, -0.12 * (1 - e)
				jaw, headY = 1.05 * e + 0.1 * e * math.sin(t * 34), 0
				arm.L, arm.R, out.L, out.R = 0.5 * e, 0.35 * e, 0.75 * e, 0.55 * e
				fore.L = 1.1 * e
				roll = 0.02 * e * math.sin(t * 30)
			else r.act = nil end
		end
		if r.atkT then
			local k, W = t - r.atkT, r.atkW
			if k < W then
				local e = ease(k / (W * 0.75))
				twist, lean, arm.L, fore.L, out.L = -0.55 * e, 0.1 * e, -1.15 * e, 0.8 * e, 0.45 * e
				arm.R, jaw, headY, back = 0.35 * e, 0.55 * e, 0.45 * e, 0.4 * e
			elseif k < W + 0.8 then
				local hit = ease((k - W) / 0.1)
				local e = hit * (1 - ease((k - W - 0.35) / 0.45))
				twist, lean, arm.L, fore.L, out.L = 0.7 * e, -0.16 * e, 1.95 * e, 0.75 * e, -0.2 * e
				arm.R, out.R, jaw, headY, back = -0.5 * e, 0.3 * e, 0.95 * e, -0.5 * e, -0.9 * e
				hatUp = 0.35 * math.sin(math.clamp((k - W) / 0.4, 0, 1) * math.pi)
			else r.atkT = nil end
		end
		if r.hurtT then
			local k = (t - r.hurtT) / 0.4
			if k < 1 then
				hatUp = math.max(hatUp, 0.45 * math.sin(k * math.pi))
				headX -= 0.1 * (1 - k)
				jaw = math.max(jaw, 0.3 * (1 - k))
			else r.hurtT = nil end
		end
		local body = CF(0, lift + 0.09 * math.abs(s) * go, back) * A(lean, 0, roll)
		if r.dieT then
			local k = t - r.dieT
			local sway = k < 1 and math.sin(k * math.pi * 2) * 0.16 or 0
			local f = math.clamp((k - 0.95) / 0.5, 0, 1) ^ 2.6
			local b = 0.35 * math.abs(math.sin(math.clamp((k - 1.45) / 0.4, 0, 1) * math.pi)) * (1 - math.clamp((k - 1.45) / 0.4, 0, 1))
			body = CF(0, b + 3.0 * f, -1.2 * f) * CF(0, 0, -1.4) * A(-1.5 * f, 0, sway) * CF(0, 0, 1.4) * CF(0, 0, -1.6 * f)
			twist, lean, headY, headX, jaw = 0, 0, 0.35 * math.clamp(k / 0.3, 0, 1), 0.5 * f, 0.7 * (1 - f)
			arm.L, arm.R, out.L, out.R, fore.L = 0.8 * f, 0.6 * f, 0.5 * math.clamp(k / 0.4, 0, 1), 0.45 * math.clamp(k / 0.4, 0, 1), 0.3 * f
			leg.L, leg.R = -0.3 * f, -0.45 * f
			hatUp = 0
			local h = math.clamp((k - 1.2) / 0.7, 0, 1)
			P.hat = CF(0, 2.4 * h, -0.4 * h) * A(-0.5 * h, 0, 0.5 * h) -- rolls off in front of him
		end
		P.torso = CF(0, 0.05 * breath * (1 - go), 0) * A(0, twist, 0)
		P.head = A(headX, headY, headZ)
		P.jaw = CF(0, -0.75 * jaw, 0) * A(-0.22 * jaw, 0, 0)
		P.hat = P.hat or CF(0, hatUp, 0) * A(0, 0, spring(r, "hat", -roll * 0.8, dt, 60, 6))
		for _, L in { "L", "R" } do
			local side = L == "L" and -1 or 1
			P["arm" .. L] = A(arm[L], 0, side * out[L])
			P["fore" .. L] = A(fore[L], 0, 0)
			P["leg" .. L], P["shin" .. L] = A(leg[L], 0, 0), A(-math.max(0, -leg[L]) * 0.8, 0, 0)
			P["foot" .. L] = A(-leg[L] * 0.6, 0, 0)
		end
		return body, P
	end
	return F
end
