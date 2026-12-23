--[[ Fills the Ancestor Archive (server/Archive builds the room) from this player's own save. Not discovered: a blank page. Discovered: the black shape
of them, in front of it. Beaten in their own page: the whole of them, and the picture behind them is painted in. Local, and gone when you leave. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local An = require(Shared.Ancestors)
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local U = require(script.Parent.Underlings)
local Creatures = require(script.Parent.Creatures)
local Signs = require(script.Parent.Signs)

local Archive = {}
local V, CF, A, hex, P = Vector3.new, CFrame.new, CFrame.Angles, S.hex, S.P
local O, R = Content.ARCHIVE, 34 -- as server/Archive
local me = Players.LocalPlayer
local room -- { folder, alcoves } while you are in it

------------------------------------------------------------------ the pictures: cut paper, in the few colours the tale was told in. x right and y up as you look at it.
local PICTURE = {}
local function painter(c, parent)
	local depth = 6.52
	local T = {}
	local function at(x, y, r) depth -= 0.012 return c * CF(-x, y, depth) * A(0, 0, -math.rad(r or 0)) end
	local flat = { CastShadow = false }
	function T.box(x, y, w, h, color, r, mat) return K.part(V(w, h, 0.1), at(x, y, r), hex(color), mat or "SmoothPlastic", parent, flat) end
	function T.disc(x, y, d, color, mat) return K.cyl(0.1, d, at(x, y) * A(math.pi / 2, 0, 0), hex(color), mat or "SmoothPlastic", parent, flat) end
	function T.line(x0, y0, x1, y1, w, color, mat) -- from one point to another
		local d = Vector2.new(x1 - x0, y1 - y0)
		return T.box((x0 + x1) / 2, (y0 + y1) / 2, d.Magnitude + w * 0.5, w, color, math.deg(math.atan2(d.Y, d.X)), mat)
	end
	function T.fan(points, w, color) for i = 1, #points - 1 do T.line(points[i][1], points[i][2], points[i + 1][1], points[i + 1][2], w, color) end end
	function T.fill(pts, color, step) -- any outline, in level strips
		local lo, hi = math.huge, -math.huge
		for _, p in pts do lo, hi = math.min(lo, p[2]), math.max(hi, p[2]) end
		step = step or 0.4
		local z = at(0, 0)
		for y = lo + step / 2, hi, step do
			local xs = {}
			for i, p in pts do
				local q = pts[i % #pts + 1]
				if (p[2] <= y) ~= (q[2] <= y) then table.insert(xs, p[1] + (y - p[2]) / (q[2] - p[2]) * (q[1] - p[1])) end
			end
			table.sort(xs)
			for i = 1, #xs - 1, 2 do K.part(V(xs[i + 1] - xs[i], step * 1.02, 0.1), z * CF(-(xs[i] + xs[i + 1]) / 2, y, 0), hex(color), "SmoothPlastic", parent, flat) end
		end
	end
	return T
end
function PICTURE.mindfang(T) -- a night at sea, and her ship on it
	T.box(0, 10.5, 15, 21, "06203E") T.box(0, 14, 15, 5, "0A3260") T.disc(3.6, 16.6, 4.4, "E8508A") T.disc(-0.4, 18.6, 1.9, "5AD04A")
	T.fill({ { -7, 4.4 }, { -4.6, 2 }, { 4.6, 2 }, { 6.8, 5.4 }, { 3, 4.4 } }, "02060E")
	for _, m in { { -2.6, 12 }, { 1.6, 14.4 } } do T.box(m[1], m[2] / 2 + 2, 0.34, m[2] - 3, "02060E") T.fill({ { m[1] - 2.2, 6 }, { m[1] + 1.8, 6.6 }, { m[1] + 1.4, m[2] - 1 }, { m[1] - 1.6, m[2] - 1.6 } }, "0E5A9A") end
	T.box(0, 1.4, 15, 2.8, "02101E") for i = -3, 3 do T.box(i * 2.1, 2.6 + i % 2 * 0.3, 1.8, 0.16, "2A9AE0", i % 2 * 8 - 4) end
end
function PICTURE.dualscar(T) -- lightning over the water
	T.box(0, 10.5, 15, 21, "1C0A28") for i = 0, 6 do T.disc(-6 + i * 2, 18.4 + i % 2 * 0.8, 4 + i % 3, i % 2 == 0 and "3A1050" or "2A0C3C") end
	T.fan({ { -4.4, 18 }, { -5.6, 13.6 }, { -3.8, 12.8 }, { -5.4, 7 }, { -4.2, 6.6 }, { -5.8, 2.6 } }, 0.42, "E8C8FF") T.fan({ { 4.8, 18 }, { 6, 14.4 }, { 4.6, 13.8 }, { 6.2, 8 }, { 5.2, 7.4 }, { 6, 3 } }, 0.34, "C050E0")
	T.box(0, 1.2, 15, 2.4, "0C0412") for i = -3, 3 do T.fill({ { i * 2.3 - 1.3, 2 }, { i * 2.3 + 1.3, 2 }, { i * 2.3 + 0.7, 3.6 } }, i % 2 == 0 and "4A0A5A" or "2A0C3C") end
end
function PICTURE.redglare(T) -- the dragon, over a burning fleet
	T.box(0, 10.5, 15, 21, "0A4448") T.box(0, 3.6, 15, 7.2, "8E1216")
	for i = -4, 4 do local h = 6 + i * i % 5 * 0.9 T.fill({ { i * 1.7 - 1.2, 2 }, { i * 1.7 + 1.2, 2 }, { i * 1.7 + 0.3, h + 2 } }, i % 2 == 0 and "E8261A" or "FF7A2A") end
	for s = -1, 1, 2 do T.fill({ { s * 0.6, 15 }, { s * 3, 18.8 }, { s * 7, 19.6 }, { s * 6.2, 16.6 }, { s * 5, 17 }, { s * 4.2, 14.4 }, { s * 3, 15.4 }, { s * 1.8, 13 } }, "F4F4F2") end
	T.fill({ { -0.8, 12 }, { 0.8, 12 }, { 1, 16 }, { 0.4, 18.4 }, { 1, 19.6 }, { 0, 20.4 }, { -1, 19.6 }, { -0.4, 18.4 }, { -1, 16 } }, "F4F4F2") T.disc(-0.45, 19.4, 0.3, "E00000") T.disc(0.45, 19.4, 0.3, "E00000")
end
function PICTURE.darkleer(T) -- the cave, and the way out of it
	T.box(0, 10.5, 15, 21, "0A0C16") T.fill({ { -5.4, 0.4 }, { 5.6, 0.4 }, { 6.2, 9 }, { 4, 17 }, { 0.6, 19.4 }, { -3.6, 17.6 }, { -6, 10 } }, "1A2468")
	T.fill({ { -4, 0.4 }, { 4.4, 0.4 }, { 4.8, 8.6 }, { 2.6, 15 }, { 0, 16.8 }, { -3, 14.6 }, { -4.6, 8 } }, "3E56D8") T.disc(0.6, 13, 3.6, "DCE4FF")
	for i = -2, 2 do T.fill({ { i * 3 - 1, 21 }, { i * 3 + 1, 21 }, { i * 3 + 0.2, 16.4 + i % 2 * 1.4 } }, "05060C") T.fill({ { i * 3.2 - 1.4, 0 }, { i * 3.2 + 1.4, 0 }, { i * 3.2, 2.4 + i % 2 * 1.2 } }, "05060C") end
end
function PICTURE.highblood(T) -- his own wall
	T.box(0, 10.5, 15, 21, "2B0057")
	for i, col in { "A10000", "A15000", "A1A100", "416600", "008141", "008282", "005682", "6A006A", "77003C" } do
		local x, y = -6.6 + (i - 1) * 1.65, 13 + i * 5 % 7
		T.box(x, y - 3.4, 0.8 + i % 3 * 0.2, 6 + i % 4, col) T.disc(x, y, 2 + i % 3 * 0.6, col) T.box(x + 0.6, y - 2.4, 0.34, 5, col)
	end
	for s = -1, 1, 2 do T.disc(s * 2.6, 17.6, 2.6, "E8D8FF") T.disc(s * 2.5, 17.4, 1.5, "14002A") end
	T.fan({ { -4.6, 14.6 }, { -2.4, 12.8 }, { 0, 12.2 }, { 2.4, 12.8 }, { 4.6, 14.6 } }, 0.7, "E8D8FF") for i = -2, 2 do T.box(i * 1.5, 12.8 + math.abs(i) * 0.5, 0.3, 1.8, "14002A") end
end
function PICTURE.summoner(T) -- red cloud, and everything that came with him
	T.box(0, 10.5, 15, 21, "D8280E") T.box(0, 3, 15, 6, "FF8A2A")
	for i = 0, 9 do T.disc(-6.4 + i * 1.43, 15 + i * 7 % 5, 4 + i % 3 * 0.8, i % 2 == 0 and "8E0E10" or "B81A12") end
	for i = -3, 3 do -- the herd
		local x, y = i * 2.2, 2 + (i + 3) % 2 * 1.2
		T.disc(x, y, 2.4, "1A0604") T.box(x, y - 1.2, 2.2, 2, "1A0604") T.line(x - 0.7, y + 0.7, x - 1.5, y + 2, 0.36, "1A0604") T.line(x + 0.7, y + 0.7, x + 1.5, y + 2, 0.36, "1A0604")
	end
	T.box(0, 0.5, 15, 1, "1A0604")
end
function PICTURE.condesce(T) -- the bridge, and all of it hers
	T.box(0, 10.5, 15, 21, "04040A") for i = 1, 26 do T.disc(math.sin(i * 7.3) * 7, 5 + i * 37 % 150 / 10, 0.12 + i % 3 * 0.1, "FFFFFF", "Neon") end
	T.disc(-3.8, 15.4, 4, "77003C") T.disc(4.4, 17.4, 2.2, "FF3E9A") T.disc(4.8, 11, 1.4, "5AD04A")
	T.fill({ { -7.5, 0 }, { 7.5, 0 }, { 7.5, 5 }, { 5, 3.4 }, { 0, 2.8 }, { -5, 3.4 }, { -7.5, 5 } }, "C00A0E")
	T.box(0, 12.6, 0.8, 14.8, "E8261A") T.fan({ { -2.6, 19.4 }, { -2.6, 15.4 }, { 2.6, 15.4 }, { 2.6, 19.4 } }, 0.7, "E8261A") T.box(0, 19.4, 0.8, 1.6, "E8261A")
end

------------------------------------------------------------------ the alcoves
local function spot(i) return CF(O) * A(0, math.rad((4 - i) * 40), 0) * CF(0, 0, -R) * A(0, math.pi, 0) end
local function board(size, cf, parent)
	local part = K.part(size, cf, P.void, nil, parent, { CastShadow = false })
	local sg = S.new("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, MaxDistance = 110, Parent = part })
	return S.new("Frame", { Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = sg }, { S.border(hex("2ED73A"), 4) })
end
local function line(f, y, h, font, color)
	return S.text({ Size = UDim2.new(1, -16, h, 0), Position = UDim2.new(0, 8, y, 0), FontFace = font, TextScaled = true, TextColor3 = color, Text = "", TextXAlignment = Enum.TextXAlignment.Center, Parent = f })
end
local function paint(a, p)
	local id, d = a.id, An.list[a.id]
	local found, won, pct = An.has(p, id, "found"), An.has(p, id, "won"), An.percent(p, id)
	local state = won and 2 or found and 1 or 0
	a.name.Text, a.name.TextColor3 = found and d.short or "?????", pct >= 100 and P.gold or P.paper
	a.sub.Text = not found and (An.told(p, id) and "SOMEBODY HAS HEARD OF THEM. SEE FILES" or "NOT DISCOVERED") or pct >= 100 and d.title or won and d.role or "THEIR PAGE IS OPEN"
	local ways = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Archive")
	for _, w in ways and ways:GetDescendants() or {} do
		if w:IsA("ProximityPrompt") and w.Name == "Way" and (w.Parent.Position - (a.cf * CF(0, 3, -8)).Position).Magnitude < 3 then w.ObjectText = found and d.name:upper() or "A BLANK PAGE" end
	end
	if state == a.state then return end
	a.state = state
	if a.body then a.body:Destroy() a.body = nil end
	a.deco:ClearAllChildren()
	if state == 2 then PICTURE[id](painter(a.cf, a.deco)) end
	local face = board(V(5, 5, 0.3), a.cf * CF(0, 25, 6) * A(-0.12, 0, 0), a.deco) -- over it: whose sign, or nobody's
	if found then Signs.draw(face, id, 140, 18, d.glow) else S.text({ Text = "?", Size = UDim2.fromScale(1, 1), TextScaled = true, FontFace = S.COMIC, TextColor3 = S.C.dim, TextXAlignment = Enum.TextXAlignment.Center, Parent = face }) end
	if state > 0 then K.light(K.part(V(0.3, 0.3, 0.3), a.cf * CF(0, 16, -7), P.void, nil, a.deco, { Transparency = 1, CastShadow = false }), Color3.new(1, 1, 1), 22, state == 2 and 0.4 or 0.15) end
end
local function bodies() -- one a step, as they are made
	for _, a in room.alcoves do
		if a.state > 0 and not a.body and Creatures.built(a.id, 1) then
			a.body = U.new(a.id, 1)
			if a.state == 1 then
				for _, q in a.body:GetDescendants() do if q:IsA("BasePart") then q.Color, q.Material = Color3.new(), Enum.Material.SmoothPlastic end end
				S.new("Highlight", { FillTransparency = 1, OutlineColor = P.paper, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = a.body })
			end
			a.body:PivotTo(a.cf * CF(0, 1, 0))
			a.body.Parent = room.folder
			return
		end
	end
end
local function refresh() if room and UI.profile then for _, a in room.alcoves do paint(a, UI.profile) end end end
local function open()
	local folder = Instance.new("Folder")
	folder.Name = "ArchiveFigures"
	room = { folder = folder, alcoves = {} }
	local mine = room
	folder.Parent = workspace
	for i, id in An.order do
		local cf = spot(i)
		local a = { id = id, cf = cf, state = -1, deco = S.new("Folder", { Name = id, Parent = folder }) }
		local f = board(V(7, 2, 0.25), cf * CF(0, 1.7, -5.7) * A(0.5, 0, 0), folder)
		a.name, a.sub = line(f, 0.08, 0.52, S.COMIC, P.paper), line(f, 0.64, 0.26, S.BOLD, P.paper)
		room.alcoves[i] = a
	end
	refresh()
	task.spawn(function() while room == mine do bodies() task.wait(0.15) end end)
end
local function sync()
	if me:GetAttribute("Archive") and not me:GetAttribute("Zone") then if not room then open() end -- not while you're inside a page
	elseif room then
		local r = room
		room = nil
		r.folder:Destroy()
	end
end
me:GetAttributeChangedSignal("Archive"):Connect(sync)
me:GetAttributeChangedSignal("Zone"):Connect(sync)
Net.State.OnClientEvent:Connect(function(kind) if kind == "profile" and room then task.defer(refresh) end end)
task.spawn(sync)

return Archive
