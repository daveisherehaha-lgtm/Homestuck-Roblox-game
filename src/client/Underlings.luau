--[[ The underlings' bodies, sculpted (client/Sculpt) after the comic's own panels.

  Each kind builds once per colour variant into a template model: an invisible Root and posable MeshParts, each
  hung on a Motor6D named for its joint (head, torso, armL, armR, legL, legR...). Copies are clones of the template.
  The server only ever has the hitbox; this is what players see.

  IMP, as drawn in the kids' session (Homestuck pages 2394-2563, references/underlings): a pitch-black body about a
  kid's height; a wide round bucket of a head; white pill eyes with a thin arc over each; a grin of white triangle
  teeth; John's harlequin prototyping on top: a ribbed cap band splitting into three floppy points, each its own colour
  with lighter stripes and a yellow bell; a plain tunic with black buttons; long striped noodle sleeves; black clawed
  hands; short black legs; curled green elf shoes. Colours vary imp to imp; black parts are outlined in grey and
  coloured parts in a darker shade of themselves, as in the comic. ]]

local Sculpt = require(script.Parent.Sculpt)

local U = {}
local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local function rgb(h) return Color3.fromHex(h) end
local BLACK, WHITE, BELL = rgb("0B0B0D"), rgb("F6F6F2"), rgb("F5D300")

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
-- A lathe: rings round the Y axis from a profile { {y, radius}, ... }, depth = radius * squash.
local function lathe(profile, squash, n, prof)
	local rings = {}
	for _, h in profile do table.insert(rings, { cf = CF(0, h[1], 0) * A(math.pi / 2, 0, 0), rx = h[2], ry = h[2] * squash, prof = prof }) end
	return Sculpt.shape():loft(rings, n)
end
-- Where a lathe's front surface is at (x, y): for sitting a face on it.
local function frontZ(profile, squash, x, y)
	local r = 0
	for i = 1, #profile - 1 do
		local a, b = profile[i], profile[i + 1]
		if y >= a[1] and y <= b[1] then r = a[2] + (b[2] - a[2]) * (y - a[1]) / (b[1] - a[1]) end
	end
	return -r * squash * math.sqrt(math.max(0, 1 - (x / math.max(r, 0.01)) ^ 2))
end

------------------------------------------------------------------ IMP
-- The harlequin colours seen on the imps of John's house: each cap point and the sleeves take one of these pairs.
U.IMP_COLOURS = {
	{ rgb("2FBF3A"), rgb("78E26E") }, { rgb("F02A1E"), rgb("FF8A1E") }, { rgb("D63AD8"), rgb("F28AF2") },
	{ rgb("FFA51E"), rgb("FFD23A") }, { rgb("1EC8F0"), rgb("7EE6FA") },
}
U.IMP_TUNICS = { rgb("E8231E"), rgb("1EC8F0"), rgb("2FBF3A"), rgb("FFA51E") }

local HEAD = { { 2.1, 0 }, { 2.16, 0.62 }, { 2.3, 0.97 }, { 2.55, 1.17 }, { 2.9, 1.27 }, { 3.3, 1.3 }, { 3.62, 1.28 }, { 3.85, 1.15 }, { 3.95, 0.8 }, { 4.0, 0 } }
local HEAD_D = 0.86

local function impParts(pal)
	local groups = {}
	local function group(name, joint) local g = { name = name, joint = joint, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end

	-- head, hung at the neck
	local head = group("head", CF(0, 2.25, 0))
	add(head, lathe(HEAD, HEAD_D, 24), { color = BLACK, ink = 0.05 })
	for s = -1, 1, 2 do
		local x, y = s * 0.52, 3.1
		local z = frontZ(HEAD, HEAD_D, x, y)
		local ep, er = curve(12, function(t) -- a pill: round-ended, flat to the face
			local xx = x + (t - 0.5) * 0.62
			local e = math.max(0, math.abs(t * 2 - 1) - 0.55) / 0.45
			return V(xx, y, frontZ(HEAD, HEAD_D, xx, y) + 0.03), 0.06 * math.sqrt(math.max(0, 1 - e * e)) + 0.004
		end)
		add(head, Sculpt.shape():tube(ep, er, 10, 2.1), { color = WHITE, ink = 0 })
		local p, r = curve(8, function(t)
			local xx, yy = x + (t - 0.5) * 0.52, y + 0.2 + math.sin(t * math.pi) * 0.07
			return V(xx, yy, frontZ(HEAD, HEAD_D, xx, yy) - 0.01), 0.022
		end)
		add(head, Sculpt.shape():tube(p, r, 6), { color = WHITE, ink = 0 })
	end
	local teeth = Sculpt.shape()
	for row = 0, 1 do -- six down, five up in the gaps between them, so they interlock
		local n = row == 0 and 6 or 5
		for i = 0, n - 1 do
			local x = (i - (n - 1) / 2) * 0.235
			local base = (row == 0 and 2.72 or 2.38) + 0.16 * (x / 0.7) ^ 2 -- the grin curls up at the corners
			local tip = row == 0 and base - 0.27 or base + 0.22
			local z1, z2 = frontZ(HEAD, HEAD_D, x, base) - 0.01, frontZ(HEAD, HEAD_D, x, tip) - 0.01
			teeth:loft({ { cf = CFrame.lookAt(V(x, base, z1), V(x, tip, z2)), rx = 0.12, ry = 0.035 },
				{ cf = CF(x, tip, z2), rx = 0, ry = 0 } }, 4)
		end
	end
	add(head, teeth, { color = WHITE, ink = 0 })
	-- the cap: a ribbed band in the three points' colours, then three striped points, each ending in a bell
	-- the band: a puffy knitted roll, 22 ribs, each third in its point's colour, ribs alternating light and dark
	local band = {}
	for i = 0, 6 do
		local puff = 1.34 + 0.12 * math.sin(math.pi * i / 6)
		table.insert(band, { cf = CF(0, 3.5 + i * 0.07, 0) * A(math.pi / 2, 0, 0), rx = puff, ry = puff * 0.88,
			prof = function(a) return 1 + 0.03 * math.cos(a * 22) end })
	end
	local bandShape = Sculpt.shape():loft(band, 66):paint(function(c)
		local seg = math.floor(((math.atan2(c.Z / 0.88, c.X) + math.pi) / TAU) * 66) -- the ring parameter, undoing the squash
		local col = pal.cap[(math.floor((seg + 6) / 22) % 3) + 1]
		return col[math.floor(seg / 3) % 2 + 1]
	end)
	add(head, bandShape, { color = pal.cap[1][1], ink = 0.04, inkColor = rgb("1A1A1A") })
	-- the points: two flop out to the sides, the third stands tall and tips over backwards
	for k, pt in { { V(-1, 0, 0.12), 1.9, 1.35 }, { V(0, 0, 1), 0.85, 2.1 }, { V(1, 0, 0.12), 1.9, 1.35 } } do
		local col, flat, reach, lift = pal.cap[k], pt[1].Unit, pt[2], pt[3]
		local p, r = curve(16, function(t)
			local up = math.sin(math.min(t * 1.4, 1) * math.pi * 0.5) * lift - math.max(0, t - 0.7) ^ 2 * 2.6
			return V(0, 3.75, 0) + flat * (0.25 + t * reach) + V(0, up, 0), 0.72 * (1 - t) ^ 0.85 + 0.04
		end)
		add(head, Sculpt.shape():tube(p, r, 14, 1, stripes(#p, col[1], col[2], 2)), { color = col[1], ink = 0.04 })
		add(head, Sculpt.shape():blob(CF(p[#p] + flat * 0.12 - V(0, 0.08, 0)), 0.2, 0.2, 0.2, 12), { color = BELL, ink = 0.035 })
	end

	-- tunic, hung at the waist
	local torso = group("torso", CF(0, 1.2, 0))
	add(torso, lathe({ { 0.92, 0.86 }, { 1.0, 0.9 }, { 1.3, 0.84 }, { 1.7, 0.74 }, { 2.05, 0.62 }, { 2.25, 0.42 }, { 2.32, 0 } }, 0.82, 20), { color = pal.tunic, ink = 0.045 })
	for i = 0, 1 do add(torso, Sculpt.shape():blob(CF(0, 1.45 + i * 0.32, -0.69 + i * 0.07), 0.08, 0.08, 0.05, 10), { color = BLACK, ink = 0 }) end

	-- arms: long striped noodle sleeves and black clawed hands, hung at the shoulders
	for s = -1, 1, 2 do
		local arm = group(s < 0 and "armL" or "armR", CF(s * 0.6, 2.02, 0))
		local p, r = curve(10, function(t) return V(s * (0.6 + t * 0.75), 2.02 - t * 0.95 - math.sin(t * math.pi) * 0.1, -t * 0.15), 0.2 - t * 0.03 end)
		add(arm, Sculpt.shape():tube(p, r, 12, 1, stripes(#p, pal.sleeve[1], pal.sleeve[2], 2)), { color = pal.sleeve[1], ink = 0.04 })
		local wrist = p[#p]
		local hand = Sculpt.shape():blob(CF(wrist + V(s * 0.08, -0.2, -0.02)) * A(0, 0, s * 0.3), 0.27, 0.22, 0.25, 12)
		for c = -1.5, 1.5 do -- four hooked claws
			local cp, cr = curve(7, function(t)
				return wrist + V(s * 0.1 + c * 0.11, -0.32 - t * 0.42, -0.06 - math.sin(t * 2.4) * 0.2), 0.085 * (1 - t) + 0.006
			end)
			hand:merge(Sculpt.shape():tube(cp, cr, 6))
		end
		add(arm, hand, { color = BLACK, ink = 0.035 })
	end

	-- legs: short and black, in curled elf shoes, hung at the hips
	for s = -1, 1, 2 do
		local leg = group(s < 0 and "legL" or "legR", CF(s * 0.34, 1.05, 0))
		local p, r = curve(4, function(t) return V(s * 0.34, 1.05 - t * 0.78, 0), 0.15 end)
		add(leg, Sculpt.shape():tube(p, r, 10), { color = BLACK, ink = 0.04 })
		local sp, sr = curve(18, function(t)
			local x = s * 0.36
			if t < 0.55 then local u = t / 0.55 return V(x, 0.2 + u * 0.02, 0.22 - u * 0.75), 0.21 - u * 0.05 end
			local u = (t - 0.55) / 0.45
			local a = u * math.pi * 1.25
			return V(x, 0.22 + (1 - math.cos(a)) * 0.22, -0.53 - math.sin(a) * 0.22), 0.16 * (1 - u) + 0.03
		end)
		add(leg, Sculpt.shape():tube(sp, sr, 12, 0.85), { color = pal.shoe, ink = 0.04 })
	end
	return groups, V(2.6, 4.9, 2.2)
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
					m.Parent = mp
					mp.Parent = model
				end
			end
		end
	end
	return model
end

local templates = {}
--[[ A new copy of an underling: kind ("imp"), variant (any number; picks its colours). Root sits at the feet. ]]
function U.new(kind, variant)
	variant = variant or 1
	local key = kind .. ":" .. variant
	if not templates[key] then
		local rng = Random.new(variant * 7919)
		local cols = U.IMP_COLOURS
		local function pick() return cols[rng:NextInteger(1, #cols)] end
		local pal = { cap = { pick(), pick(), pick() }, sleeve = pick(), tunic = U.IMP_TUNICS[rng:NextInteger(1, #U.IMP_TUNICS)], shoe = rng:NextNumber() < 0.75 and rgb("2FBF3A") or rgb("2A5AE0") }
		if variant == 1 then -- the one on the cover: John's living room, page 2394
			pal = { cap = { cols[1], cols[2], cols[3] }, sleeve = cols[3], tunic = U.IMP_TUNICS[1], shoe = rgb("2FBF3A") }
		end
		templates[key] = assemble(kind, KINDS[kind](pal))
	end
	return templates[key]:Clone()
end

return U
