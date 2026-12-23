--[[ Sculpt: real shaped meshes built in code (EditableMesh), for creatures. Client only.

  A shape is a list of cross-section rings lofted together (a head, a body, a limb, a horn, a tail), with smooth
  normals, then optionally warped vertex by vertex (a belly pushed out, a flat sole) and painted triangle by triangle
  (the stripes on a jester's cap: flat colour bands with hard edges, never a gradient).

  Every shape can carry an ink outline: the same surface pushed out along its normals and turned inside out. As in the
  comic, black parts get a grey line and coloured parts a darker line of their own colour.

  Build each creature's meshes once and share them between copies: EditableMesh memory is budgeted on clients.
  A published place needs "Allow Mesh / Image APIs" switched on in its settings, or CreateEditableMesh fails. ]]

local AssetService = game:GetService("AssetService")

local Sculpt = {}
local V, CF, TAU = Vector3.new, CFrame.new, math.pi * 2

local Shape = {}
Shape.__index = Shape

function Sculpt.shape() return setmetatable({ P = {}, T = {}, core = {} }, Shape) end

local function addv(s, p, core)
	table.insert(s.P, p)
	table.insert(s.core, core)
	return #s.P
end

--[[ Loft rings into a closed surface. A ring: { cf = CFrame (the ring lies in its XY plane), rx, ry,
prof = fn(theta) -> radius scale, col = Color3 for the band from this ring to the next,
pts = the ring's n points themselves, for a section that isn't round (cf is then just a point inside it) }.
A ring with rx = ry = 0 is a point (a tip). Open ends are capped. n = vertices around each ring. ]]
function Shape:loft(rings, n)
	n = n or 16
	local ids = {}
	for i, r in rings do
		local row = {}
		if not r.pts and (r.rx or 0) == 0 and (r.ry or 0) == 0 then
			row.tip = addv(self, r.cf.Position, r.cf.Position)
		else
			for j = 0, n - 1 do
				local a = j / n * TAU
				local k = r.prof and r.prof(a) or 1
				row[j] = addv(self, r.pts and r.pts[j + 1] or r.cf * V(math.cos(a) * r.rx * k, math.sin(a) * r.ry * k, 0), r.cf.Position)
			end
		end
		ids[i] = row
	end
	local function tri(a, b, c, col) table.insert(self.T, { a, b, c, c = col }) end
	for i = 1, #ids - 1 do
		local A, B, col = ids[i], ids[i + 1], rings[i].col
		for j = 0, n - 1 do
			local j2 = (j + 1) % n
			if A.tip and B.tip then break
			elseif A.tip then tri(A.tip, B[j], B[j2], col)
			elseif B.tip then tri(A[j], B.tip, A[j2], col)
			else
				tri(A[j], B[j], B[j2], col)
				tri(A[j], B[j2], A[j2], col)
			end
		end
	end
	for k, e in { 1, #ids } do -- caps
		local row = ids[e]
		if not row.tip then
			-- its core is the next ring in: with its own centre as core a flat cap has no "outside" and faces at random
			local c = addv(self, rings[e].cf.Position, rings[k == 1 and 2 or #rings - 1].cf.Position)
			local col = k == 1 and rings[1].col or rings[math.max(1, #rings - 1)].col
			for j = 0, n - 1 do tri(c, row[j], row[(j + 1) % n], col) end
		end
	end
	return self
end

-- An ellipsoid along cf's Z axis: radii rx, ry, half-length rz. bias > 0 fattens the -Z end into an egg.
function Shape:blob(cf, rx, ry, rz, n, bias, prof, col)
	n = n or 16
	local rings, m = {}, math.max(6, math.floor(n * 0.6))
	for i = 0, m do
		local t = i / m
		local w = math.sqrt(math.max(0, 1 - (t * 2 - 1) ^ 2)) -- an ellipse's section: round ends
		w = w * (1 + (bias or 0) * (0.5 - t))
		table.insert(rings, { cf = cf * CF(0, 0, (t * 2 - 1) * rz), rx = rx * w, ry = ry * w, prof = prof, col = col })
	end
	return self:loft(rings, n)
end

--[[ A tube along points with a radius per point (a limb, a horn, a tail, a cap's point). A radius of 0 is a tip.
cols (optional) colours each segment. flatten squashes the section (ry = rx * flatten). ]]
function Shape:tube(points, radii, n, flatten, cols)
	local rings, up = {}, V(0, 1, 0)
	for i, p in points do
		local d = (points[math.min(i + 1, #points)] - points[math.max(i - 1, 1)]).Unit
		if math.abs(d:Dot(up)) > 0.95 then up = d:Cross(V(1, 0, 0)).Unit end
		local cf = CFrame.lookAt(p, p + d, up)
		up = cf.UpVector -- carry the frame along so the tube doesn't twist
		table.insert(rings, { cf = cf, rx = radii[i], ry = radii[i] * (flatten or 1), col = cols and cols[i] })
	end
	return self:loft(rings, n or 10)
end

-- Move every vertex: fn(position) -> new position. For bellies, brows, flattened soles.
function Shape:warp(fn)
	for i, p in self.P do self.P[i] = fn(p) end
	return self
end

-- Scale by k about the origin, then move by cf.
function Shape:place(cf, k)
	for i, p in self.P do self.P[i], self.core[i] = cf * (p * k), cf * (self.core[i] * k) end
	return self
end

-- Colour each triangle by its centre: fn(centre) -> Color3 (or nil to keep). Hard-edged bands, no gradient.
function Shape:paint(fn)
	for _, t in self.T do
		local c = fn((self.P[t[1]] + self.P[t[2]] + self.P[t[3]]) / 3)
		if c then t.c = c end
	end
	return self
end

function Shape:merge(other)
	local base = #self.P
	for i, p in other.P do self.P[base + i] = p self.core[base + i] = other.core[i] end
	for _, t in other.T do table.insert(self.T, { t[1] + base, t[2] + base, t[3] + base, c = t.c }) end
	return self
end

--[[ The same surface with far fewer triangles, for a body seen from a distance: points that share a cube of side cell become one, in the middle of
them, and a triangle with two corners in one cube goes. Anything thinner than the cube disappears, so small shapes get a smaller cube. ]]
function Shape:thin(cell)
	local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
	local function bad(p) return p.X ~= p.X or p.Y ~= p.Y or p.Z ~= p.Z end -- not a number: a sculpt has one here and there, and the engine lets it be
	for _, p in self.P do if not bad(p) then lo, hi = lo:Min(p), hi:Max(p) end end
	local e = hi - lo
	local wide = { e.X, e.Y, e.Z }
	table.sort(wide)
	cell = math.min(cell, math.max(wide[2] * 0.45, 0.02))
	local out, of, count, at = Sculpt.shape(), {}, {}, {}
	for i, p in self.P do
		if bad(p) or bad(self.core[i]) then continue end
		local q = (p - lo) / cell
		local key = V(math.round(q.X), math.round(q.Y), math.round(q.Z))
		local id = at[key]
		if not id then
			id = addv(out, Vector3.zero, Vector3.zero)
			at[key], count[id] = id, 0
		end
		out.P[id] += p out.core[id] += self.core[i] count[id] += 1
		of[i] = id
	end
	for id, n in count do out.P[id] /= n out.core[id] /= n end
	local had = {}
	for _, t in self.T do
		local a, b, c = of[t[1]], of[t[2]], of[t[3]]
		if not (a and b and c) or a == b or b == c or c == a then continue end
		local x, z = math.min(a, b, c), math.max(a, b, c)
		local key = V(x, a + b + c - x - z, z)
		if had[key] then continue end
		had[key] = true
		table.insert(out.T, { a, b, c, c = t.c })
	end
	return out
end

-- Face every triangle away from its vertices' cores, then average smooth normals.
local function normals(s)
	local N = {}
	for i = 1, #s.P do N[i] = Vector3.zero end
	for _, t in s.T do
		local a, b, c = s.P[t[1]], s.P[t[2]], s.P[t[3]]
		local fn = (b - a):Cross(c - a)
		local out = (a + b + c) / 3 - (s.core[t[1]] + s.core[t[2]] + s.core[t[3]]) / 3
		if fn:Dot(out) < 0 then t[2], t[3] = t[3], t[2] fn = -fn end
		for k = 1, 3 do N[t[k]] += fn end
	end
	for i, n in N do N[i] = n.Magnitude > 1e-6 and n.Unit or V(0, 1, 0) end
	return N
end

--[[ For people (client/Human): a pale body lit like a ball reads as a balloon, so its light can be told where the planes are.
crease: degrees; an edge sharper than this stays a hard edge. soft: 0 to 1, how far the light is evened out towards PAPER.
Returns three normals per triangle, in the order of s.T (normals(s) has already faced the triangles). ]]
local PAPER = V(0, 0.75, -0.66).Unit
local function corners(s, crease, soft)
	local F, at, out = {}, {}, {}
	for i, t in s.T do
		local n = (s.P[t[2]] - s.P[t[1]]):Cross(s.P[t[3]] - s.P[t[1]])
		F[i] = n
		for k = 1, 3 do
			local list = at[t[k]]
			if list then table.insert(list, i) else at[t[k]] = { i } end
		end
	end
	local edge = math.cos(math.rad(crease or 180))
	for i, t in s.T do
		local mine, row = F[i].Magnitude > 1e-9 and F[i].Unit or nil, {}
		for k = 1, 3 do
			local sum = Vector3.zero
			for _, j in at[t[k]] do
				if not mine or (F[j].Magnitude > 1e-9 and F[j].Unit:Dot(mine) >= edge) then sum += F[j] end
			end
			local n = sum.Magnitude > 1e-9 and sum.Unit or mine or V(0, 1, 0)
			row[k] = n:Lerp(PAPER, soft or 0).Unit
		end
		out[i] = row
	end
	return out
end

-- One mesh from many layers: { shape, normals, inflate, flip, color }. A flipped layer is all its own colour (ink).
local function make(layers)
	local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
	for _, l in layers do
		l.P = {}
		for i, p in l.shape.P do
			local q = p + l.N[i] * l.inflate
			l.P[i] = q
			lo, hi = lo:Min(q), hi:Max(q)
		end
	end
	local centre = (lo + hi) / 2
	local em = AssetService:CreateEditableMesh()
	assert(em, "Sculpt: no EditableMesh (client mesh budget spent, or Mesh / Image APIs off)")
	local cid = {}
	for _, l in layers do
		local vid, nid = {}, {}
		for i, p in l.P do
			vid[i] = em:AddVertex(p - centre)
			nid[i] = em:AddNormal(l.flip and -l.N[i] or l.N[i])
		end
		for i, t in l.shape.T do
			local a, b, c = t[1], t[2], t[3]
			if l.flip then b, c = c, b end
			local f = em:AddTriangle(vid[a], vid[b], vid[c])
			local own = l.corner and l.corner[i]
			em:SetFaceNormals(f, own and { em:AddNormal(own[1]), em:AddNormal(own[2]), em:AddNormal(own[3]) } or { nid[a], nid[b], nid[c] })
			local col = not l.flip and t.c or l.color
			local key = col:ToHex()
			cid[key] = cid[key] or em:AddColor(col, 1)
			em:SetFaceColors(f, { cid[key], cid[key], cid[key] })
		end
	end
	return em, centre
end

local function darker(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
Sculpt.darker = darker

-- A finished mesh becomes fixed content and its editable copy is freed: editable meshes eat a small client budget
-- (CreateEditableMesh returns nil once it is spent), fixed content barely touches it.
local function part(em)
	local ok, result, content = pcall(AssetService.CreateDataModelContentAsync, AssetService, Content.fromObject(em))
	if ok and result == Enum.CreateContentResult.Success then
		local mp = AssetService:CreateMeshPartAsync(content)
		em:Destroy()
		return mp
	end
	return AssetService:CreateMeshPartAsync(Content.fromObject(em)) -- shortcut: keeps the editable copy when conversion fails
end

--[[ Build a list of { shape, opts } that move together into one mesh, plus one for all their outlines. (One pair for the
lot, not a pair each: a crowd of creatures made of hundreds of little parts halves the frame rate.)
Returns { body = MeshPart, ink = MeshPart or nil, offset, inkOffset } where offset is the mesh's centre in the shapes'
own space (place a part at frame * CFrame.new(offset)).
opts: color (base colour for unpainted triangles), ink (outline thickness, 0 = none), inkColor,
facing (one normal for the whole surface, so it is lit evenly and reads as flat paper: eyes, teeth),
crease and soft (planes and evener light, for people: see corners).
cell: build the body for a distance instead (Shape:thin): one mesh, shapes and outlines together. nil if nothing of it is left. ]]
function Sculpt.build(list, cell)
	local body, ink = {}, {}
	if cell then ink = body end
	for _, item in list do
		local shape, opts = item[1], item[2] or {}
		if cell then
			shape = shape:thin(cell)
			if #shape.T == 0 then continue end
		end
		local base = opts.color or Color3.new(1, 1, 1)
		local N = normals(shape)
		local lit = opts.facing and table.create(#N, opts.facing) or N -- only the lighting: the outline still follows the shape
		table.insert(body, { shape = shape, N = lit, inflate = 0, color = base,
			corner = (not cell and opts.crease or opts.soft) and corners(shape, not cell and opts.crease or nil, opts.soft) or nil })
		local thick = opts.ink or 0.06
		if thick > (cell and 0.015 or 0) then -- a finer line than that can't be seen from there
			local inkCol = opts.inkColor
			if not inkCol then -- the comic's rule: black outlined in grey, colours in a darker shade of themselves
				local lum = base.R * 0.3 + base.G * 0.59 + base.B * 0.11
				inkCol = lum < 0.12 and Color3.fromRGB(70, 70, 76) or darker(base, 0.55)
			end
			table.insert(ink, { shape = shape, N = N, inflate = thick, flip = true, color = inkCol })
		end
	end
	local out = {}
	local function finish(layers)
		local em, centre = make(layers)
		local p = part(em)
		p.Color, p.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic -- the colours live on the faces
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = true, false, false, false, true
		return p, centre
	end
	if cell and #body == 0 then return nil end
	out.body, out.offset = finish(body)
	if #ink > 0 and not cell then
		out.ink, out.inkOffset = finish(ink)
		out.ink.CastShadow = false
	end
	return out
end

Sculpt.V, Sculpt.CF, Sculpt.TAU = V, CF, TAU
return Sculpt
