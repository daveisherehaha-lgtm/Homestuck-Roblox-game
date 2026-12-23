--[[ INK: effects drawn like the characters are, instead of lit up. What every effect here keeps to:

  1. A shape, not a glow. Solid white or black with an ink line round it. No lights, no particles, no neon balls.
  2. It comes off him. A cut lies where the blade really went, dust is at his feet, the glint is on his glasses.
  3. Drawn frames. It changes on twos (12 to 24 a second) from one drawing to the next; it doesn't tween and it doesn't fade.
  4. It is gone within half a second, and it never covers him.
  5. It is his. A person's effects are listed in KITS below; whoever isn't there keeps the shared ones in client/FX.

Bro's come from [S] Strife, where he is only ever a black shape: standing, then in three places at once, flickering,
then not there; and the one great white cut.

Cost: every shape is built once and cloned. The most there can be of one flash step is 3 silhouettes, 2 cuts and 10 puffs. ]]

local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Sculpt = require(script.Parent.Sculpt)
local Human = require(script.Parent.Human)
local Ink = {}
local V, CF, TAU = Vector3.new, CFrame.new, math.pi * 2
local BLACK, WHITE = Color3.fromHex("08080A"), Color3.fromHex("7E7E82") -- the white is drawn in neon, which lifts it to white: any paler and the game's bloom swallows the ink line

------------------------------------------------------------------ the drawings
local ART = {}
local function art(name, make) ART[name] = make end

-- A blade of a shape through rings of { middle, across, up }: the middle point and two half-diagonals, pointed at both ends.
local function leaf(list)
	local rings = {}
	for i, q in list do
		if i == 1 or i == #list then rings[i] = { cf = CF(q[1]), rx = 0, ry = 0 }
		else rings[i] = { cf = CF(q[1]), pts = { q[1] + q[2], q[1] + q[3], q[1] - q[2], q[1] - q[3] } } end
	end
	return Sculpt.shape():loft(rings, 4)
end

-- What a blade swept: path = { tip x y z, hilt x y z } in the space of his feet, from..to the part of it drawn, wide its widest
-- as a share of the blade. Fat at the front, where the blade is now, and thin where it was.
-- edge: how far past itself it goes, for the ink behind it: a hull round something this flat comes out ragged.
-- inset: how far down the blade from its tip it runs (nil: just past the tip).
local function swept(path, from, to, wide, edge, inset, fine)
	local list, n = {}, 28
	local tips, hilts = {}, {}
	for i, q in path do tips[i], hilts[i] = { q[1], q[2], q[3], 0 }, { q[4], q[5], q[6], 0 } end
	local res = fine or 60
	local a, b = Human.line(tips, res), Human.line(hilts, res)
	local mid = res / 2 + 1
	local over = (a[mid] - a[1]):Cross(a[res + 1] - a[mid]).Unit -- square to the whole sweep: taken point by point it ripples
	for i = 0, n do
		local k = i / n
		local j = 1 + math.floor((from + (to - from) * k) * (#a - 1) + 0.5)
		local tip, hilt = a[j], b[j]
		local fat = wide * math.sin(math.pi * k ^ 1.7) ^ 0.8
		local down = (hilt - tip).Unit
		local top = inset or -0.2
		local out, inner = tip + down * (top - edge), tip + down * (top + (inset and 0 or 0.2) + fat * 4.3 + edge)
		local ahead = edge > 0 and (i == 0 or i == n) and (a[math.min(j + 1, #a)] - a[math.max(j - 1, 1)]).Unit * (i == 0 and -edge or edge) * 1.6 or Vector3.zero
		list[i + 1] = { out:Lerp(inner, 0.5) + ahead, (out - inner) / 2, over * (edge > 0 and 0.02 or 0.05) }
	end
	return leaf(list)
end

local function star(points, inner, thick, wild) -- a flat star facing -Z
	local rim = {}
	for i = 0, points * 2 - 1 do
		local a = i / (points * 2) * TAU + math.pi / 2
		local r = i % 2 == 0 and (1 - (wild or 0) * ((i * 7) % 5) / 5) or inner
		rim[i + 1] = V(math.cos(a) * r, math.sin(a) * r, 0)
	end
	return Sculpt.shape():loft({ { cf = CF(0, 0, -thick), rx = 0, ry = 0 }, { cf = CF(), pts = rim }, { cf = CF(0, 0, thick), rx = 0, ry = 0 } }, #rim)
end

art("puff", function() -- three lobes of dust, flat underneath
	local s = Sculpt.shape()
	for _, q in { { -0.42, 0.3, 0.02, 0.42 }, { 0.12, 0.46, -0.06, 0.56 }, { 0.6, 0.24, 0.06, 0.34 } } do
		s:blob(CF(q[1], q[2], q[3]), q[4], q[4] * 0.86, q[4] * 0.9, 10)
	end
	return { { s, { color = Color3.fromHex("DCDCE0"), ink = 0.055, inkColor = BLACK, soft = 0.6 } } }
end)
art("cut", function() -- a sliver one stud long down -Z, to be stretched
	return { { leaf({ { V(0, 0, 0) }, { V(0, 0, -0.12), V(0.05, 0, 0), V(0, 0.05, 0) }, { V(0, 0, -0.55), V(0.085, 0, 0), V(0, 0.085, 0) }, { V(0, 0, -1) } }), { color = WHITE, ink = 0.035, inkColor = BLACK } } }
end)
art("glint", function() return { { star(4, 0.13, 0.05), { color = WHITE, ink = 0.03, inkColor = BLACK } } } end)
art("hit", function() return { { star(7, 0.34, 0.1, 0.55), { color = WHITE, ink = 0.06, inkColor = BLACK } } } end)
art("ring", function() -- a ring a stud across the middle, in three strokes of a brush that don't quite meet
	local list = {}
	for s = 0, 2 do
		local q = {}
		for i = 0, 20 do
			local k = i / 20
			local a = (s + 0.03 + k * 0.94) / 3 * TAU
			local w = 0.03 * math.sin(math.pi * k ^ 0.7) ^ 0.7
			local d = V(math.cos(a), 0, math.sin(a))
			q[i + 1] = { d * (1 - w), d * w, V(0, 0.004, 0) }
		end
		table.insert(list, { leaf(q), { color = Color3.fromHex("780505"), ink = 0 } })
	end
	return list
end)

local built = {}
local SOLID = { puff = true } -- shaded like the characters; the rest are flat ink
function Ink.add(name, art) ART[name], SOLID[name] = art, true end -- a drawing from somewhere else (client/Robots: a rocket, a square wave)
local function get(name) -- the drawing as { shape part, ink part }, their places in it, or nil where meshes aren't allowed
	local b = built[name]
	if b == nil then
		local ok, out = pcall(function() return require(script.Parent.Carve)(ART[name]()) end)
		b = ok and out or false
		if not ok then warn("[Ink] couldn't draw " .. name .. ": " .. tostring(out)) end
		if b then
			if not SOLID[name] then b.body.Material = Enum.Material.Neon end -- neon only so that shade can't grey it
			b.body.CastShadow = false
		end
		built[name] = b
	end
	return b or nil
end
function Ink.ready() return get("cut") ~= nil end

------------------------------------------------------------------ putting them in the world
local folder
local function place(name, cf, scale) -- scale: a number or a Vector3. Returns the parts and a mover
	local b = get(name)
	if not b then return nil end
	folder = folder or workspace:FindFirstChild("Ink") or Instance.new("Folder")
	folder.Name, folder.Parent = "Ink", workspace
	local parts = {}
	for _, q in { { b.body, b.offset }, { b.ink, b.inkOffset } } do
		if q[1] then
			local p = q[1]:Clone()
			table.insert(parts, { p = p, size = p.Size, off = q[2] })
		end
	end
	local function move(at, k)
		k = type(k) == "number" and V(k, k, k) or k
		for _, q in parts do
			q.p.Size = q.size * k
			q.p.CFrame = at * CF(q.off * k)
		end
	end
	move(cf, scale or 1)
	for _, q in parts do q.p.Parent = folder end
	return parts, move
end
local function clear(parts) for _, q in parts do q.p:Destroy() end end
Ink.place, Ink.clear = place, clear

-- Plays fn(frame number from 1) at fps until it returns true, then calls done. Skips frames rather than running late.
local function onTwos(fps, fn, done)
	local t0, last = os.clock(), 0
	local conn
	conn = RunService.PreRender:Connect(function()
		local f = math.floor((os.clock() - t0) * fps) + 1
		if f == last then return end
		last = f
		if fn(f) then conn:Disconnect() if done then done() end end
	end)
end
local function floorUnder(pos)
	local ps = RaycastParams.new()
	ps.FilterType = Enum.RaycastFilterType.Exclude
	ps.FilterDescendantsInstances = { workspace:FindFirstChild("Enemies") or folder, folder }
	local hit = workspace:Raycast(pos + V(0, 2, 0), V(0, -12, 0), ps)
	return hit and hit.Position or pos
end

--[[ His shape, left behind: the drawn body copied where it stands, solid ink. It flickers out on twos: there, gone, there,
thin, gone. (No Highlight: low graphics settings don't draw them.) cf: where to stand it (nil = where he is). ]]
function Ink.shadow(body, cf, strong, brief)
	local m = Instance.new("Model")
	for _, p in body:GetChildren() do
		if p:IsA("MeshPart") and p.CastShadow then -- the shapes; their outlines cast none
			local c = p:Clone()
			c:ClearAllChildren()
			c.Anchored, c.CastShadow, c.Color, c.Material = true, false, Color3.new(), Enum.Material.Neon -- black neon: no light on it at all
			c.Parent = m
		end
	end
	if cf then
		local by = cf * body.PrimaryPart.CFrame:Inverse()
		for _, c in m:GetChildren() do c.CFrame = by * c.CFrame end
	end
	m.Parent = workspace
	Debris:AddItem(m, 1)
	local look = brief and { 0, 0, 1, 0 } or strong and { 0, 0, 0, 1, 0, 1, 0.6 } or { 0, 0, 1, 0, 1, 0.7 }
	onTwos(18, function(f)
		if not look[f] then return true end
		for _, c in m:GetChildren() do c.Transparency = look[f] end
	end, function() m:Destroy() end)
	return m
end

function Ink.dust(at, n, size, out) -- puffs thrown out along the floor from a point on it
	at = floorUnder(at)
	n = math.min(n or 5, 6)
	for i = 1, n do
		local a = (i + math.random() * 0.5) / n * TAU
		local dir = V(math.cos(a), 0, math.sin(a))
		local face = CFrame.lookAlong(at, V(-dir.Z, 0, dir.X)) -- its long side the way it is going
		local big, far = (size or 0.8) * (0.7 + math.random() * 0.5), (out or 2.4) * (0.8 + math.random() * 0.4)
		local parts, move = place("puff", face, 0.01)
		if not parts then return end
		local grow = { 0.55, 1, 1.1, 0.95, 0.7, 0.4, 0.16 }
		onTwos(16, function(f)
			if not grow[f] then return true end
			local k = 1 - (1 - f / #grow) ^ 2.4
			move(face + dir * far * k + V(0, 0.25 * k, 0), V(1, 0.9 + 0.1 * k, 1) * big * grow[f])
		end, function() clear(parts) end)
	end
end

local SMOKE = Color3.fromHex("3A3A3E")
function Ink.smoke(at, size) -- one dark lump of it, left hanging
	local face = CF(at) * CFrame.Angles(math.random() * TAU, math.random() * TAU, 0)
	local parts, move = place("puff", face, 0.01)
	if not parts then return end
	for _, q in parts do q.p.Color = SMOKE end
	local grow = { 0.6, 1, 1.15, 1.05, 0.85, 0.55, 0.25 }
	onTwos(14, function(f)
		if not grow[f] then return true end
		move(face + V(0, 0.12 * f, 0), size * grow[f])
	end, function() clear(parts) end)
end

function Ink.cut(from, to, wide) -- the line something fast went along: drawn from the back, eaten from the back
	local len = (to - from).Magnitude
	if len < 0.5 then return end
	local dir = (to - from).Unit
	local parts, move = place("cut", CF(from), 0.01)
	if not parts then return end
	wide = wide or 1
	local span = { { 0, 0.55, 0.8 }, { 0, 1, 1 }, { 0.3, 1, 0.7 }, { 0.62, 1, 0.4 }, { 0.85, 1, 0.2 } }
	onTwos(24, function(f)
		local q = span[f]
		if not q then return true end
		move(CFrame.lookAt(from + dir * len * q[1], to + dir), V(wide * q[3], wide * q[3], len * (q[2] - q[1])))
	end, function() clear(parts) end)
end

local function facing(pos) -- towards the camera
	return CFrame.lookAt(pos, workspace.CurrentCamera.CFrame.Position)
end
function Ink.glint(where, size) -- where: a function giving the point, so that it stays on him
	local parts, move = place("glint", facing(where()), 0.01)
	if not parts then return end
	local grow = { 0.35, 0.8, 1, 0.75, 0.5, 0.28, 0.1 }
	onTwos(20, function(f)
		if not grow[f] then return true end
		local at = where()
		if not at then return true end
		local cf = facing(at)
		move(cf * CF(0, 0, -0.35) * CFrame.Angles(0, 0, f * 0.12), grow[f] * (size or 1))
	end, function() clear(parts) end)
end
function Ink.hit(pos, size)
	local cf = facing(pos) * CF(0, 0, -1.2) * CFrame.Angles(0, 0, math.random() * TAU)
	local parts, move = place("hit", cf, 0.01)
	if not parts then return false end
	local grow = { 0.7, 1, 0.55, 0.2 }
	onTwos(24, function(f)
		if not grow[f] then return true end
		move(cf, V(grow[f], grow[f], 0.6) * (size or 1))
	end, function() clear(parts) end)
	return true
end
function Ink.ring(pos, radius, dur) -- a warning on the floor: the brushed edge of it, and a second one closing on it as time runs out
	local at = CF(floorUnder(pos) + V(0, 0.08, 0))
	local edge, moveEdge = place("ring", at, V(radius, 1, radius))
	if not edge then return false end
	local near, moveNear = place("ring", at, V(0.1, 1, 0.1))
	local t0 = os.clock()
	onTwos(24, function()
		local k = (os.clock() - t0) / dur
		if k >= 1 then return true end
		local r = radius * (0.12 + 0.88 * k)
		moveNear(at * CFrame.Angles(0, 1.2 * k, 0), V(r, 1, r))
		moveEdge(at, V(radius, 1, radius))
	end, function() clear(edge) clear(near) end)
	return true
end

------------------------------------------------------------------ whose they are
-- Bro's swing, off the blade itself: the tip and the hilt, 0.35 s to 0.45 s of a 0.35 s wind-up (measured in Studio).
local SWING = {
	{ -2.87, 10.21, 3.05, -1.86, 6.28, 1.38 }, { -3.59, 10.09, -1.6, -2.1, 6.2, -0.22 }, { -2.06, 7.77, -5.41, -1.7, 5.55, -1.63 },
	{ 0.63, 4.24, -6.45, -0.91, 4.56, -2.35 }, { 2.54, 1.03, -4.46, -0.23, 3.6, -2.23 }, { 2.73, -0.04, -2.77, -0.07, 3.24, -1.96 },
}
-- A crescent that keeps to where the blade has already been, with one ink line running inside it: the width says where the blade is,
-- the line says how fast it went. (Twice as wide, it was a slab that ran out of the picture and hid the swing.)
for i, q in { { 0, 0.34, 0.06 }, { 0.12, 0.8, 0.13 }, { 0.34, 1, 0.12 }, { 0.6, 1, 0.06 }, { 0.84, 1, 0.025 } } do
	art("bro_swing" .. i, function()
		local list = { { swept(SWING, q[1], q[2], q[3], 0.05, nil, 480), { color = BLACK, ink = 0 } }, { swept(SWING, q[1], q[2], q[3], 0, nil, 480), { color = WHITE, ink = 0 } } }
		if i < 5 then table.insert(list, { swept(SWING, q[1] + 0.06, q[2] - 0.04, q[3] * 0.16, 0, 1.15, 480), { color = BLACK, ink = 0 } }) end
		return list
	end)
end

local KITS = {}
KITS.bro = { -- brief: two silhouettes, never three, each gone in a fifth of a second, and always behind him as you see it
	swing = "bro_swing", brief = true,
	art = { "cut", "puff", "glint", "hit", "ring", "bro_swing1", "bro_swing2", "bro_swing3", "bro_swing4", "bro_swing5" },
	glasses = function(body) -- the corner of the right lens
		local p = body:FindFirstChild("shades")
		return p and p.Parent and p.CFrame * V(0.42 * body:GetScale(), 0.08, -0.32)
	end,
}
for _, kit in KITS do -- drawn before they are needed, one a frame
	task.defer(function() for _, name in kit.art do get(name) task.wait() end end)
end
function Ink.has(kind) return KITS[kind] ~= nil and Ink.ready() end

local function kitOf(body) return KITS[body.Name] or KITS.bro end -- a sculpt is named for its kind

function Ink.slash(body, dur) -- the swing's cut, dur from now, drawn over where the blade goes
	local swing = kitOf(body).swing
	task.delay(dur, function()
		if not body:IsDescendantOf(workspace) then return end
		local shown
		onTwos(26, function(f)
			if shown then clear(shown) shown = nil end
			if f > 5 or not body.PrimaryPart then return true end
			shown = place(swing .. f, body.PrimaryPart.CFrame, body:GetScale())
		end)
		local root = body.PrimaryPart.CFrame
		Ink.dust((root * CF(0.6, 0, -2.4)).Position, 3, 0.8, 1.9)
	end)
end

--[[ A flash step: he was at from, he is at to (both at his feet). He goes round, not through, whoever is between: three
of him, each a moment after the last, a cut from one to the next, the floor kicked up at both ends, and his glasses catch the
light where he stops. ]]
function Ink.step(body, from, to)
	local flat = (to - from) * V(1, 0, 1)
	if flat.Magnitude < 1 then return end
	local side = V(-flat.Z, 0, flat.X).Unit * math.clamp(flat.Magnitude * 0.22, 1.5, 5) * (math.random() < 0.5 and 1 or -1)
	local brief = kitOf(body).brief
	if brief and side:Dot(workspace.CurrentCamera.CFrame.LookVector) < 0 then side = -side end
	local function at(k) return from:Lerp(to, k) + side * math.sin(math.pi * k) end
	Ink.dust(from, 5, 0.75, 2.6)
	local stops = brief and { 0, 0.5 } or { 0, 0.36, 0.7 }
	for i, k in stops do
		task.delay((i - 1) * 0.045, function()
			if not body:IsDescendantOf(workspace) then return end
			local here, next = at(k), at(brief and k + 0.5 or math.min(1, k + 0.34))
			Ink.shadow(body, CFrame.lookAt(here, V(next.X, here.Y, next.Z)), i == 1, brief)
			if i < 3 then Ink.cut(here + V(0, 3.4 + i * 0.5, 0), next + V(0, 3.9 + i * 0.5, 0), 1.5) end
		end)
	end
	task.delay(0.12, function() Ink.dust(to, 5, 0.6, 2) end)
	task.delay(0.24, function() Ink.shine(body) end)
end
function Ink.shine(body, size)
	if not body:IsDescendantOf(workspace) then return end
	Ink.glint(function() return KITS.bro.glasses(body) end, size or 1.1)
end
function Ink.arrive(body) -- the entrance: the shapes of him close on the spot from both sides
	local root = body.PrimaryPart.CFrame
	local brief = kitOf(body).brief
	for i, x in brief and { 6, -4 } or { 7, -5, 3 } do
		task.delay((i - 1) * 0.06, function() if body.Parent then Ink.shadow(body, root * CF(x, 0, brief and 2.5 or 2.5 - i), i == 3, brief) end end)
	end
	Ink.cut((root * CF(9, 4, 2)).Position, (root * CF(0, 4, 0)).Position, 1.6)
	task.delay(0.16, function() Ink.dust(root.Position, 6, 0.85, 3) end)
end
function Ink.leave(body, wait) -- beaten: he kneels, and then he isn't there
	task.delay(wait, function()
		if not body:IsDescendantOf(workspace) then return end
		local root = body.PrimaryPart.CFrame
		Ink.shadow(body, nil, true)
		Ink.cut((root * CF(1.2, 1, 0)).Position, (root * CF(-1.6, 11, 0)).Position, 1.6)
		Ink.dust(root.Position, 5, 0.8, 2.4)
		body:Destroy()
	end)
end

------------------------------------------------------------------ the Felt's (client/Felt draws the clock and the rubble)
function Ink.echo(body) -- where he was a moment ago: him, half there, then less, then not
	if (body.PrimaryPart.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 11 then return end -- one this close is a green screen
	local m = Instance.new("Model")
	for _, p in body:GetChildren() do
		if p:IsA("MeshPart") and p.CastShadow then
			local c = p:Clone()
			c:ClearAllChildren()
			c.Anchored, c.CastShadow, c.Transparency, c.Parent = true, false, 0.55, m
		end
	end
	m.Parent = workspace
	Debris:AddItem(m, 1)
	local look = { 0.55, 0.55, 0.7, 0.7, 0.85 }
	onTwos(16, function(f)
		if not look[f] then return true end
		for _, c in m:GetChildren() do c.Transparency = look[f] end
	end, function() m:Destroy() end)
end
function Ink.clock(body, dur) -- a clock face stands up behind him and ticks round until he goes
	local parts, move = place("clock", body.PrimaryPart.CFrame, 0.01)
	if not parts then return end
	local grow, last = { 0.35, 0.8, 1.1, 1 }, math.max(4, math.floor(dur * 20))
	onTwos(20, function(f)
		if f > last + 2 or not body:IsDescendantOf(workspace) then return true end
		local k = f > last and (f == last + 1 and 0.6 or 0.25) or grow[f] or 1
		move(body.PrimaryPart.CFrame * CF(0, 5.4, 2.4) * CFrame.Angles(0, 0, -math.floor(f / 2) * math.pi / 6), V(4.6 * k, 4.6 * k, 4.6))
	end, function() clear(parts) end)
end
function Ink.rubble(cf, n) -- what he came through: lumps of it thrown out ahead of cf (at the floor), that land and lie there a moment
	for _ = 1, n do
		local parts, move = place("rubble", cf, 0.01)
		if not parts then return end
		local size, turn = 0.5 + math.random() * 1.1, CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		local from = cf * V((math.random() - 0.5) * 7, 2 + math.random() * 7, 0)
		local go = cf:VectorToWorldSpace(V((math.random() - 0.5) * 18, 6 + math.random() * 12, -6 - math.random() * 14))
		local floor, last = cf.Position.Y + size * 0.4, 0
		onTwos(24, function(f)
			local t = f / 24
			if t > 2.2 then return true end
			local y = from.Y + go.Y * t - 45 * t * t
			if y > floor then last = t end -- it stops where it lands
			local at = from + V(go.X, 0, go.Z) * last
			move(CF(at.X, math.max(y, floor), at.Z) * turn * CFrame.Angles(last * 7, 0, last * 5), size * (t > 2 and 0.5 or 1))
		end, function() clear(parts) end)
	end
end

return Ink
