--[[ The underlings' bodies, sculpted (client/Sculpt) after the comic's own panels.

  Each kind builds once per colour variant into a template model: an invisible Root and posable MeshParts, each
  hung on a Motor6D named for its joint (head, torso, armL/R, foreL/R, legL/R, cap1-3...); a joint that rides on
  another carries a "Chain" attribute naming it. Copies are clones of the template, and animate themselves (bottom).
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
	-- parent: the joint this one rides on (nil = the whole body), so a swinging arm carries its forearm with it
	local function group(name, joint, parent) local g = { name = name, joint = joint, parent = parent, shapes = {} } table.insert(groups, g) return g end
	local function add(g, shape, opts) table.insert(g.shapes, { shape, opts }) end

	-- head, hung at the neck
	local head = group("head", CF(0, 2.25, 0), "torso")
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
		-- thirds as in the close-up (act2_00636_2): the middle point's colour across the front, each side point's down its side
		-- (seg 16.5 is dead front, 33 is +X; the splits fall on rib edges, so the colours meet in a clean line)
		local col = pal.cap[(seg >= 6 and seg < 27) and 2 or (seg >= 27 and seg < 48) and 3 or 1]
		return col[math.floor(seg / 3) % 2 + 1]
	end)
	add(head, bandShape, { color = pal.cap[1][1], ink = 0.04, inkColor = rgb("1A1A1A") })
	-- the points: two flop out to the sides, the third stands tall and tips over backwards. Each hinges at the band.
	for k, pt in { { V(-1, 0, 0.12), 1.9, 1.35 }, { V(0, 0, 1), 0.85, 2.1 }, { V(1, 0, 0.12), 1.9, 1.35 } } do
		local col, flat, reach, lift = pal.cap[k], pt[1].Unit, pt[2], pt[3]
		local cap = group("cap" .. k, CF(V(0, 3.75, 0) + flat * 0.3), "head")
		local p, r = curve(16, function(t)
			local up = math.sin(math.min(t * 1.4, 1) * math.pi * 0.5) * lift - math.max(0, t - 0.7) ^ 2 * 2.6
			return V(0, 3.75, 0) + flat * (0.25 + t * reach) + V(0, up, 0), 0.72 * (1 - t) ^ 0.85 + 0.04
		end)
		add(cap, Sculpt.shape():tube(p, r, 14, 1, stripes(#p, col[1], col[2], 2)), { color = col[1], ink = 0.04 })
		add(cap, Sculpt.shape():blob(CF(p[#p] + flat * 0.12 - V(0, 0.08, 0)), 0.2, 0.2, 0.2, 12), { color = BELL, ink = 0.035 })
	end

	-- tunic, hung at the waist
	local torso = group("torso", CF(0, 1.2, 0))
	add(torso, lathe({ { 0.92, 0.86 }, { 1.0, 0.9 }, { 1.3, 0.84 }, { 1.7, 0.74 }, { 2.05, 0.62 }, { 2.25, 0.42 }, { 2.32, 0 } }, 0.82, 20), { color = pal.tunic, ink = 0.045 })
	for i = 0, 1 do add(torso, Sculpt.shape():blob(CF(0, 1.45 + i * 0.32, -0.69 + i * 0.07), 0.08, 0.08, 0.05, 10), { color = BLACK, ink = 0 }) end

	-- arms: long striped noodle sleeves and black clawed hands. Limp, as in the umbrella panel (act2_00656): each
	-- sleeve slumps off the shoulder and hangs in a soft C down the bell of the tunic, the hand curling in at the hem.
	-- Two pieces, hinged at the shoulder and the elbow, so the lower half can flop behind the upper.
	local SLEEVE = { V(0.6, 2.02, 0), V(1.2, 2.0, 0), V(1.3, 1.2, -0.05), V(1.1, 1.05, -0.18) } -- a cubic Bezier, right arm
	for s = -1, 1, 2 do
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
				table.insert(r, (0.2 - i / 24 * 0.045) * math.sqrt(1 - (math.max(past, 0) * 0.3) ^ 2))
				table.insert(c, pal.sleeve[math.floor(i / 4) % 2 + 1])
			end
			return Sculpt.shape():tube(p, r, 12, 1, c)
		end
		local L = s < 0 and "L" or "R"
		add(group("arm" .. L, CF(at(0)), "torso"), piece(0, 15), { color = pal.sleeve[1], ink = 0.04 })
		local arm = group("fore" .. L, CF(at(0.5)), "arm" .. L)
		add(arm, piece(9, 24), { color = pal.sleeve[1], ink = 0.04 })
		local wrist = at(1)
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
			if t < 0.55 then local u = t / 0.55 return V(x, 0.2 + u * 0.02, 0.22 - u * 0.75), (0.21 - u * 0.05) * math.sqrt(1 - math.max(0, 1 - u / 0.28) ^ 2) end -- a round heel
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
			-- cap[1] is the point on -X, which is the imp's left and the viewer's right: purple; green on the viewer's left
			pal = { cap = { cols[3], cols[2], cols[1] }, sleeve = cols[3], tunic = U.IMP_TUNICS[1], shoe = rgb("2FBF3A") }
		end
		templates[key] = assemble(kind, KINDS[kind](pal))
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
	r = { kind = model.Name, order = order, phase = math.random() * 6, speed = 0, springs = {}, seed = math.random() * 100 }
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
waddle on its stubby legs, rocking side to side, the sleeves trailing. Attack: both claws thrown up overhead, then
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
			up, lean, fwd, headX = 2.7 * e, lean + 0.28 * e, 0.25 * e, headX + 0.2 * e
		elseif k < W + 0.13 then
			local e = (k - W) / 0.13
			up, lean, fwd, headX = 2.7 - 2.2 * e, 0.28 - 0.78 * e, 0.25 - 0.95 * e, 0.2 - 0.45 * e
			lift += math.sin(e * math.pi) * 0.25
		elseif k < W + 0.5 then
			w = 1 - ease((k - W - 0.13) / 0.37)
			up, lean, fwd, headX = 0.5 * w, lean - 0.5 * w, -0.7 * w, headX - 0.25 * w
		else
			r.atkT, w = nil, 0
		end
		arm.L, arm.R = arm.L * (1 - w) + up, arm.R * (1 - w) + up
		armOut += 0.35 * math.min(up / 2.7, 1)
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
