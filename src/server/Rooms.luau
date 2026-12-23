--[[ A hidden room in each Land, with something in it to work out (PLAN2 Stage 5). Nobody points at the doors: a consort, a visitor or a thing lying about does.
  lowas  the organ loft: five pipes; each valve turns its own pipe and the ones beside it. All five have to blow
  lolar  the room under the light: turn the mirrors until the beam gets to the crystal
  lohac  the room between ticks: the four decks play something. Play it back: three notes, then four, then five
  lofaf  the nursery: make the frog in the drawing out of the four in the tanks. Colours mix; spots add up, and four of them is none
Whoever is in a room is working on it together. When it is solved a wall slides away, everybody there has the secret (shared/Bonds), and once they have
all gone it sets itself again. They stand a long way off to the side: below a Land you'd be caught as somebody who fell off it (client/Main). ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Paint = require(Shared.Paint)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Lands = require(script.Parent.Lands)
local Adventure = require(script.Parent.Adventure)
local Bonds = require(script.Parent.Bonds)

local Rooms = { list = {} }
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local rng = Random.new()
local FAR = V(1400, 20, 0) -- from the middle of the Land
local HALF, HIGH = 24, 18
local RESET = 12 -- seconds after the last of them has gone

local function lit(c) return Paint.lit(hex(c)) end
local function glow(c) return Paint.glowing(hex(c)) end

------------------------------------------------------------------ the workings, apart from the parts they move
function Rooms.press(s, i) -- the organ: s = { true, false... }
	for j = math.max(i - 1, 1), math.min(i + 1, #s) do s[j] = not s[j] end
end
-- The mirrors stand on a grid, 5 across (x) and 4 deep (z). true is "\", false is "/". The beam comes in from the left along row 1.
Rooms.MIRRORS = { { 2, 1 }, { 2, 4 }, { 4, 4 }, { 4, 2 }, { 3, 3 }, { 1, 3 } }
Rooms.END = { 6, 2 }
function Rooms.trace(s) -- the corners the beam goes round, and whether it gets there
	local at = {}
	for i, q in Rooms.MIRRORS do at[q[1] * 10 + q[2]] = i end
	local x, z, dx, dz, pts = 0, 1, 1, 0, { { 0, 1 } }
	for _ = 1, 40 do
		x += dx z += dz
		if x < 1 or x > 5 or z < 1 or z > 4 then
			table.insert(pts, { x, z })
			return pts, x == Rooms.END[1] and z == Rooms.END[2]
		end
		local i = at[x * 10 + z]
		if i then
			table.insert(pts, { x, z })
			if s[i] then dx, dz = dz, dx else dx, dz = -dz, -dx end
		end
	end
	return pts, false
end
-- A frog is { colours, spots }: colours is red 1 + yellow 2 + blue 4.
Rooms.START = { { 1, 1 }, { 2, 0 }, { 4, 1 }, { 0, 2 } }
Rooms.NAMES = { [0] = "WHITE", "RED", "YELLOW", "ORANGE", "BLUE", "VIOLET", "GREEN", "BROWN" }
local SKIN = { [0] = "E8F0F4", "D8342A", "F0C828", "F08A28", "2E78E0", "8A40C8", "3EA83A", "7A5230" }
function Rooms.breed(a, b) return { bit32.bor(a[1], b[1]), (a[2] + b[2]) % 4 } end
local function same(a, b) return a[1] == b[1] and a[2] == b[2] end
function Rooms.wanted(r) -- something the tanks can make, and not in one go
	local tanks = table.clone(Rooms.START)
	local first = {}
	for i = 1, 4 do for j = i + 1, 4 do table.insert(first, Rooms.breed(tanks[i], tanks[j])) end table.insert(first, tanks[i]) end
	while true do
		local t = table.clone(tanks)
		local last
		for _ = 1, 2 + r:NextInteger(0, 1) do
			local i, j = r:NextInteger(1, 4), r:NextInteger(1, 3)
			if j >= i then j += 1 end
			last = Rooms.breed(t[i], t[j])
			t[i] = last
		end
		local easy = false
		for _, f in first do if same(f, last) then easy = true end end
		if not easy then return last end
	end
end

------------------------------------------------------------------ what they are all built with
local function chamber(land, look)
	local R = { land = land, key = look.key, at = Content.LANDS[land] + FAR, inside = {}, done = false }
	local m = Instance.new("Model")
	m.Name = "Room_" .. land
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	R.m = m
	function R.cf(x, y, z) return CF(R.at + V(x, y, z)) end
	function R.solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = hex(color), Material = mat or "SmoothPlastic", Parent = m }) end
	function R.deco(size, cf, color, mat, props) return K.part(size, cf, hex(color), mat, m, props) end
	local w, h, t = HALF, HIGH, look.mat
	R.solid(V(w * 2, 2, w * 2), R.cf(0, -1, 0), look.floor, t)
	R.solid(V(w * 2, 2, w * 2), R.cf(0, h + 1, 0), look.wall, t)
	for _, q in { { V(2, h, w * 2), V(-w - 1, h / 2, 0) }, { V(2, h, w * 2), V(w + 1, h / 2, 0) }, { V(w * 2, h, 2), V(0, h / 2, w + 1) } } do R.solid(q[1], CF(R.at + q[2]), look.wall, t) end
	-- the far wall has a niche in it, shut until the thing is solved
	for s = -1, 1, 2 do R.solid(V(w - 6, h, 2), R.cf(s * (w / 2 + 3), h / 2, -w - 1), look.wall, t) end
	R.solid(V(12, h - 11, 2), R.cf(0, 11 + (h - 11) / 2, -w - 1), look.wall, t)
	R.solid(V(12, 2, 10), R.cf(0, -1, -w - 5), look.floor, t)
	R.solid(V(14, 12, 2), R.cf(0, 6, -w - 11), look.wall, t)
	for s = -1, 1, 2 do R.solid(V(2, 12, 10), R.cf(s * 7, 6, -w - 6), look.wall, t) end
	R.solid(V(16, 2, 12), R.cf(0, 12, -w - 6), look.wall, t)
	for i = -2, 2 do for s = -1, 1, 2 do R.solid(V(1.6, h, 1.6), R.cf(s * (w - 0.6), h / 2, i * 10), look.trim, t) end end
	R.solid(V(w * 2, 1, 1), R.cf(0, h - 1.5, -w + 0.4), look.trim, t)
	local panel = R.solid(V(12, 11, 1.6), R.cf(0, 5.5, -w - 0.8), look.trim, t)
	panel.Name = "Panel"
	for i, q in { { -14, 10 }, { 14, 10 }, { -14, -12 }, { 14, -12 } } do
		local lamp = K.ball(1.6, R.cf(q[1], h - 2.4, q[2]), hex(look.light), "Neon", m, K.NEON)
		R.deco(V(0.2, 1.8, 0.2), R.cf(q[1], h - 0.9, q[2]), look.trim, "Metal")
		K.light(lamp, hex(look.light), 40, look.lamp) -- any more and everybody in there goes white
		R["lamp" .. i] = lamp
	end
	K.light(R.deco(V(1, 1, 1), R.cf(0, 8, -w - 6), "FFFFFF", nil, { Transparency = 1 }), hex(look.light), 18, look.lamp * 1.3)
	-- the way out, behind where you come in
	local pad = R.solid(V(6, 0.4, 6), R.cf(0, 0.2, w - 5), look.trim, "Metal")
	K.cyl(0.2, 5, R.cf(0, 0.45, w - 5), hex(look.light), "Neon", m, K.NEON)
	World.prompt(pad, "Go back up", look.up, 8).Triggered:Connect(function(pl) Rooms.leave(pl) end)
	-- what is written on the wall, and what was behind it
	local plate = R.solid(V(7, 4, 0.5), R.cf(-w + 0.4, 5, 8) * A(0, math.pi / 2, 0), look.trim, "Metal")
	for i = 0, 3 do R.deco(V(i == 3 and 2.6 or 5, 0.3, 0.1), R.cf(-w + 0.72, 6.2 - i * 0.8, 8) * A(0, math.pi / 2, 0), look.light, "Neon", K.NEON) end
	World.prompt(plate, "Read", look.sign[1], 9).Triggered:Connect(function(pl) Net.FX:FireClient(pl, "lore", { title = look.sign[1], text = look.sign[2] }) end)
	local found = R.deco(V(2, 2, 2), R.cf(0, 3, -w - 7), "FFFFFF", nil, { Transparency = 1 })
	local pr = World.prompt(found, "Look", look.found[1], 9)
	pr.Enabled = false
	pr.Triggered:Connect(function(pl) Net.FX:FireClient(pl, "lore", { title = look.found[1], text = look.found[2] }) end)
	look.behind(R, R.cf(0, 0, -w - 8))
	function R.open(on)
		pr.Enabled = on
		panel.CanCollide = not on
		TweenService:Create(panel, TweenInfo.new(on and 1.6 or 0.4, Enum.EasingStyle.Quad), { CFrame = R.cf(0, on and 16.4 or 5.5, -w - 0.8) }):Play()
	end
	function R.each(fn) for pl in R.inside do if pl.Parent then fn(pl) end end end
	function R.toast(text, quiet) R.each(function(pl) Data.toast(pl, text, look.tint, quiet) end) end
	function R.ring(part) R.each(function(pl) Net.FX:FireClient(pl, "chime", { part = part }) end) end
	function R.solve()
		if R.done then return end
		R.done = true
		R.open(true)
		R.ring(panel)
		local new = false
		R.each(function(pl)
			local first = Bonds.secret(pl, look.key)
			new = new or first
			if not first then Data.toast(pl, "THE WALL SLIDES AWAY", look.tint) end
		end)
		if new and not R.gift then R.gift = Lands.lay((R.cf(4, 0, -w - 6)).Position, m, nil, true) end
	end
	Rooms.list[land] = R
	return R
end

------------------------------------------------------------------ in and out
function Rooms.enter(pl, land)
	local R = Rooms.list[land]
	if not pl.Character or pl:GetAttribute("Floor") ~= land then return end
	local root = pl.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	Adventure.hush(pl)
	R.inside[pl] = root.Position + V(0, 1, 0)
	pl:SetAttribute("Room", land) -- no weather in here (client/Main)
	Place(pl.Character, CF(R.at + V(0, 4, HALF - 10)))
	Data.toast(pl, R.name, R.tint)
end
function Rooms.leave(pl)
	for _, R in Rooms.list do
		local back = R.inside[pl]
		if not back then continue end
		R.inside[pl] = nil
		pl:SetAttribute("Room", nil)
		if pl.Character then Place(pl.Character, CF(back)) end
	end
end
local function door(land, cf, size, action, title, may) -- a small prompt on something that is already there. may: nil, or why not
	local p = K.part(V(size, size, size), cf, Color3.new(1, 1, 1), nil, workspace.World["Floor_" .. land], { Transparency = 1 })
	p.Name = "RoomDoor"
	World.prompt(p, action, title, 6).Triggered:Connect(function(pl)
		local no = may and may(pl)
		if no then Data.toast(pl, no, Rooms.list[land].tint) else Rooms.enter(pl, land) end
	end)
	return p
end

------------------------------------------------------------------ WIND AND SHADE: the organ loft
local function loft()
	local R = chamber("lowas", { key = "organ", mat = "Slate", floor = "2A3566", wall = "26305C", trim = "4A5AA0", light = "8FC0FF", lamp = 0.65, tint = "8FC0FF", up = "THE OLD PIPE",
		sign = { "A BRASS PLATE", "FIVE PIPES. FIVE VALVES. NO VALVE HAS EVER MINDED ITS OWN BUSINESS. When all of them blow at once the wind can find the door. It never has." },
		found = { "FOUR HUNDRED PARCELS", "Every pipe in the land comes out here in the end. There are four hundred parcels, all to the same boy, all marked FRAGILE, and all of them years late. One of them is a stuffed bunny. It has been waiting very nicely." },
		behind = function(R, c)
			for i = 0, 11 do R.solid(V(2.2, 1.6, 2), c * CF(-4 + i % 4 * 2.5, 0.8 + math.floor(i / 4) * 1.6, -1) * A(0, (i * 7 % 5 - 2) * 0.05, 0), i % 3 == 0 and "9A6A3A" or i % 3 == 1 and "B8844A" or "8A5A30", "Wood") end
			for i = 0, 11, 3 do R.deco(V(2.3, 0.3, 2.1), c * CF(-4 + i % 4 * 2.5, 0.8 + math.floor(i / 4) * 1.6, -1), "2A6AC8") end
			B.ellipsoid(V(1.1, 1.4, 1), "C8B49A", c * CF(1.6, 0.7, 1.4), R.m) K.ball(0.95, c * CF(1.6, 1.7, 1.3), hex("C8B49A"), nil, R.m)
			for s = -1, 1, 2 do B.ellipsoid(V(0.3, 1.1, 0.25), "C8B49A", c * CF(1.6 + s * 0.25, 2.5, 1.4) * A(0, 0, -s * 0.15), R.m) K.ball(0.14, c * CF(1.6 + s * 0.2, 1.8, 0.84), hex("111114"), nil, R.m) end
		end })
	R.name, R.tint = "THE ORGAN LOFT", "8FC0FF"
	local s, mouths, busy = {}, {}, false
	for i = 1, 5 do
		local x, h = (i - 3) * 7.5, 9 + (3 - math.abs(i - 3)) * 2
		K.cyl(h, 3.4, R.cf(x, h / 2, -17), hex("5A6AB0"), "Metal", R.m, { CanCollide = true })
		K.cyl(0.8, 4.2, R.cf(x, h, -17), hex("8A9AD8"), "Metal", R.m)
		K.cyl(0.8, 4.2, R.cf(x, 0.4, -17), hex("8A9AD8"), "Metal", R.m)
		local mouth = R.deco(V(2.2, 1.2, 0.5), R.cf(x, 3.4, -15.3), "101428", "Neon", K.NEON)
		local air = K.emitter(R.deco(V(1, 1, 1), R.cf(x, h + 0.6, -17), "FFFFFF", nil, { Transparency = 1 }), hex("CFE2FF"), 26, 0.9, 12, 0.5, 8)
		local wheel = K.gear(R.cf(x, 3, -11.4), 2.6, hex("C8502A"), hex("5A2010"), R.m, 0.4, false)
		R.solid(V(0.7, 3, 0.7), R.cf(x, 1.5, -11.8), "8A9AD8", "Metal")
		local grip = R.deco(V(2, 2, 1), R.cf(x, 3, -11.4), "FFFFFF", nil, { Transparency = 1 })
		mouths[i] = { mouth = mouth, air = air }
		World.prompt(grip, "Turn", "VALVE " .. i, 7).Triggered:Connect(function(pl)
			if R.done or busy or not R.inside[pl] then return end
			Rooms.press(s, i)
			R.ring(mouth)
			R.draw()
			if not table.find(s, false) then R.solve() end
		end)
	end
	function R.draw() for i, q in mouths do q.mouth.Color, q.air.Enabled = s[i] and glow("CFF0FF") or lit("101428"), s[i] end end
	function R.set()
		repeat
			for i = 1, 5 do s[i] = true end
			for i = 1, 5 do if rng:NextNumber() < 0.5 then Rooms.press(s, i) end end
			local n = 0
			for i = 1, 5 do if s[i] then n += 1 end end
		until n <= 3
		R.draw()
	end
	function R.answer() -- for tests: the valves that finish it
		for code = 0, 31 do
			local t, list = table.clone(s), {}
			for i = 1, 5 do if bit32.btest(code, bit32.lshift(1, i - 1)) then Rooms.press(t, i) table.insert(list, i) end end
			if not table.find(t, false) then return list end
		end
	end
	function R.do_(i) Rooms.press(s, i) R.draw() if not table.find(s, false) then R.solve() end end
	return R
end

------------------------------------------------------------------ LIGHT AND RAIN: the room under the light
local function under()
	local R = chamber("lolar", { key = "underlight", mat = "Marble", floor = "4A4664", wall = "5E5688", trim = "B04A8A", light = "FFE8A8", lamp = 0.4, tint = "FFC94D", up = "THE SEA",
		sign = { "SCRATCHED IN THE STONE", "THE LAMP SHINES DOWN AS WELL AS OUT. NOBODY ASKED IT WHY. Somebody has added underneath: It wants to see what's in the crystal. So do I." },
		found = { "ONE DRY BOOK", "It's the only dry thing in the whole land. It's half of a very long story about wizards, in violet ink, and in every margin somebody has written NO, in the same ink, in the same hand." },
		behind = function(R, c)
			R.solid(V(3, 3.4, 2.4), c * CF(0, 1.7, 0), "8C88A8", "Marble")
			R.deco(V(2.4, 0.4, 1.7), c * CF(0, 3.65, 0) * A(-0.25, 0, 0), "F4ECD8") R.deco(V(2.6, 0.2, 1.9), c * CF(0, 3.45, 0.05) * A(-0.25, 0, 0), "5A1E8A")
			for i = 0, 3 do for s = -1, 1, 2 do R.deco(V(0.8, 0.03, 0.08), c * CF(s * 0.6, 3.86 + (i - 1.5) * 0.08, (i - 1.5) * -0.32) * A(-0.25, 0, 0), "7A2AB0") end end
			K.ball(1.4, c * CF(-3.6, 0.7, 1), hex("9A4AC8"), "SmoothPlastic", R.m)
		end })
	R.name, R.tint = "THE ROOM UNDER THE LIGHT", "FFC94D"
	local STEP, Y = 7, 3.4
	local function cell(x, z) return R.cf((x - 3) * STEP, Y, (z - 2.5) * STEP - 3) end
	local s, glass, beams = {}, {}, {}
	local lamp = K.ball(2.6, cell(0.2, 1), hex("F8E040"), "Neon", R.m, K.NEON)
	K.light(lamp, hex("FFE8A8"), 14, 0.5)
	R.solid(V(2, 2.4, 2), cell(0.2, 1) * CF(0, -2.2, 0), "8C88A8", "Marble")
	local e = cell(5.8, Rooms.END[2])
	R.solid(V(2.4, 1.6, 2.4), e * CF(0, -2.6, 0), "8C88A8", "Marble")
	local crystal = R.deco(V(1.8, 3.4, 1.8), e * A(0.3, 0.6, 0.3), "8A9AC0", "Neon", K.NEON)
	local shine = K.light(crystal, hex("BFF4FF"), 20, 0.6)
	for i, q in Rooms.MIRRORS do
		local c = cell(q[1], q[2])
		K.cyl(2.2, 1.6, c * CF(0, -2.3, 0), hex("8C88A8"), "Marble", R.m, { CanCollide = true })
		local g = R.deco(V(4.4, 3, 0.3), c, "D8F4FF", "Glass", { Reflectance = 0.4 })
		local rim = R.deco(V(4.8, 0.3, 0.5), c * CF(0, -1.6, 0), "E870B8")
		glass[i] = { g = g, rim = rim, c = c }
		World.prompt(R.deco(V(1.5, 1.5, 1.5), c * CF(0, -0.6, 0), "FFFFFF", nil, { Transparency = 1 }), "Turn", "A MIRROR", 6).Triggered:Connect(function(pl)
			if R.done or not R.inside[pl] then return end
			R.do_(i)
			R.ring(g)
		end)
	end
	for i = 1, 14 do beams[i] = R.deco(V(0.35, 0.35, 1), R.cf(0, -20, 0), "FFF0A0", "Neon", K.NEON) end
	function R.draw()
		local pts, got = Rooms.trace(s)
		for i, b in beams do
			local p, q = pts[i], pts[i + 1]
			b.Transparency = q and 0 or 1
			if q then
				local a, z = cell(math.clamp(p[1], 0.2, 5.8), p[2]).Position, cell(math.clamp(q[1], 0.2, 5.8), math.clamp(q[2], 0.2, 4.6)).Position
				b.Size, b.CFrame = V(0.35, 0.35, (z - a).Magnitude), CFrame.lookAt((a + z) / 2, z)
			end
		end
		for i, q in glass do
			local cf = q.c * A(0, math.rad(s[i] and -45 or 45), 0) -- x to the right and z towards you: "\" goes away from the lamp towards you
			q.g.CFrame, q.rim.CFrame = cf, cf * CF(0, -1.6, 0)
		end
		crystal.Color, shine.Enabled = got and glow("DFFFFF") or lit("8A9AC0"), got
		return got
	end
	function R.set() repeat for i = 1, #Rooms.MIRRORS do s[i] = rng:NextNumber() < 0.5 end local _, got = Rooms.trace(s) local n = (s[1] and 1 or 0) + (s[2] and 1 or 0) + (s[3] and 0 or 1) + (s[4] and 0 or 1) until not got and n <= 2 R.draw() end
	function R.do_(i) s[i] = not s[i] if R.draw() then R.solve() end end
	function R.answer() local list = {} for i, v in { true, true, false, false } do if s[i] ~= v then table.insert(list, i) end end return list end
	return R
end

------------------------------------------------------------------ HEAT AND CLOCKWORK: the room between ticks
local function ticks()
	local R = chamber("lohac", { key = "ticks", mat = "Brick", floor = "241E1E", wall = "3A2420", trim = "A85A28", light = "FF9A4A", lamp = 0.7, tint = "FF9A3C", up = "THE BIG BOARD",
		sign = { "A NOTE, STUCK UP WITH TAPE", "yo. if youre reading this im either you or somebody nosy. the decks play it. you play it back. three rounds. it gets longer because of course it does" },
		found = { "FOUR PAIRS OF SHADES", "They're on a shelf, side by side: four pairs of the same dark glasses, each more scratched than the one before. There's a label under the last pair. It says STOP HERE, and it has been peeled off and stuck back on at least twice." },
		behind = function(R, c)
			R.solid(V(10, 0.6, 2.4), c * CF(0, 3, -0.6), "5A2A1C", "Wood")
			for i = 0, 3 do for s = -1, 1, 2 do R.deco(V(0.9, 0.6, 0.2), c * CF(-3.6 + i * 2.4 + s * 0.52, 3.7, 0) * A(-0.2, 0, i * 0.03), "0C0C10", nil, { Reflectance = 0.25 - i * 0.07 }) end R.deco(V(0.3, 0.12, 0.2), c * CF(-3.6 + i * 2.4, 3.85, 0), "0C0C10") end
			R.deco(V(1.8, 0.6, 0.06), c * CF(3.6, 2.95, 0.65), "F0E6D0")
		end })
	R.name, R.tint = "THE ROOM BETWEEN TICKS", "FF9A3C"
	local COL = { "FF4A4A", "FFD24A", "40DDE2", "6AE08A" }
	local decks, tune, n, long, listening, turn = {}, {}, 0, 3, false, 0
	local function light(i, on) decks[i].disc.Color, decks[i].lamp.Enabled = on and glow(COL[i]) or lit(COL[i]):Lerp(Color3.new(), 0.7), on end
	local function flash(i, secs) light(i, true) R.ring(decks[i].disc) task.delay(secs, light, i, false) end
	local function play() -- the decks show it
		turn += 1
		local mine = turn
		listening = false
		task.wait(0.9)
		for k = 1, long do
			if turn ~= mine then return end
			flash(tune[k], 0.45)
			task.wait(0.75)
		end
		if turn ~= mine then return end
		n, listening = 0, true
		R.toast("YOUR TURN · " .. long .. " NOTES", true)
	end
	local function fresh() for k = 1, 5 do local v repeat v = rng:NextInteger(1, 4) until v ~= tune[k - 1] tune[k] = v end end
	for i = 1, 4 do
		local c = R.cf((i - 2.5) * 9, 0, -10 + math.abs(i - 2.5) * 2)
		R.solid(V(6, 2.6, 5), c * CF(0, 1.3, 0), "2A2424", "Metal")
		R.deco(V(6.2, 0.2, 5.2), c * CF(0, 2.65, 0), "A85A28", "Metal")
		K.cyl(0.3, 4.2, c * CF(-0.4, 2.85, 0), hex("111114"), nil, R.m)
		local disc = K.cyl(0.34, 1.9, c * CF(-0.4, 2.9, 0), hex(COL[i]), "Neon", R.m, K.NEON)
		R.deco(V(0.25, 0.25, 3), c * CF(2.2, 3.05, 0.2) * A(0, 0.35, 0), "D8D8E0", "Metal")
		local lamp = K.light(disc, hex(COL[i]), 16, 2)
		decks[i] = { disc = disc, lamp = lamp }
		World.prompt(disc, "Scratch", "DECK " .. i, 7).Triggered:Connect(function(pl)
			if R.done or not R.inside[pl] then return end
			R.do_(i)
		end)
	end
	local go = R.solid(V(2.4, 3, 2.4), R.cf(0, 1.5, 4), "C81018", "Metal")
	World.prompt(go, "Play it", "THE TAPE", 7).Triggered:Connect(function(pl) if not R.done and R.inside[pl] then R.play() end end)
	function R.play() task.spawn(play) end
	function R.do_(i)
		if not listening then R.toast("PLAY THE TAPE FIRST. THEN PLAY IT BACK.", true) return end
		flash(i, 0.3)
		if tune[n + 1] ~= i then
			long, listening = 3, false
			fresh()
			R.toast("THAT ISN'T HOW IT GOES. FROM THE TOP, AND IT'S A NEW ONE.")
			R.play()
			return
		end
		n += 1
		if n < long then return end
		listening = false
		if long == 5 then task.delay(0.5, R.solve) return end
		long += 1
		R.toast("ROUND " .. (long - 3) .. " OF 3")
		R.play()
	end
	function R.set() turn += 1 long, n, listening = 3, 0, false fresh() for i = 1, 4 do light(i, false) end end
	function R.answer() return listening and table.move(tune, n + 1, long, 1, {}) or {} end
	return R
end

------------------------------------------------------------------ FROST AND FROGS: the nursery
local function nursery()
	local R = chamber("lofaf", { key = "nursery", mat = "Slate", floor = "5C728C", wall = "3E5A70", trim = "8FC8B0", light = "B8FFD0", lamp = 0.5, tint = "8AE06A", up = "THE DOORWAY",
		sign = { "RULES OF THE NURSERY", "PICK TWO. The first one's tank gets the little one. COLOURS MIX. SPOTS ADD UP. Four spots is too many: that's a frog with none. If you've made a mess of it, ring the bell and they'll all go back. BE NICE TO THEM." },
		found = { "THE LAST ONE ON THE LIST", "There's a jar on the highest shelf with one tadpole in it. It's black all through, and there are stars in it, very small, going slowly round. The label just says NOT YET." },
		behind = function(R, c)
			R.solid(V(4, 4.4, 2.4), c * CF(0, 2.2, 0), "8FA4B8", "Slate")
			K.cyl(2.8, 2.4, c * CF(0, 5.8, 0), hex("BFF4FF"), "Glass", R.m, { Transparency = 0.6 }) K.cyl(0.4, 2.6, c * CF(0, 7.3, 0), hex("C9A227"), "Metal", R.m)
			B.ellipsoid(V(1.1, 0.8, 1.1), "06060E", c * CF(-0.2, 5.8, 0), R.m) B.ellipsoid(V(0.9, 0.2, 0.3), "06060E", c * CF(0.6, 5.9, 0), R.m)
			for i = 1, 9 do K.ball(0.09, c * CF(-0.2 + math.cos(i * 2.4) * 0.42, 5.8 + math.sin(i * 1.7) * 0.28, 0.4 + 0.12 * math.sin(i)), hex("DFFFC8"), "Neon", R.m, K.NEON) end
		end })
	R.name, R.tint = "THE NURSERY", "8AE06A"
	local tanks, want, pick, spotModels = {}, nil, nil, {}
	local function frog(at, g, parent, s) -- one of them, with its spots
		local f = Instance.new("Model")
		f.Name = "Tankfrog"
		K.frog(at, s, lit(SKIN[g[1]]), f, false)
		for i = 1, g[2] do K.ball(1.9 * s, at * CF(V((i - (g[2] + 1) / 2) * 2.6, 5.35, 1.2) * s), lit(g[1] == 0 and "3A4654" or "FFFFFF"), nil, f) end
		f.Parent = parent
		return f
	end
	local spots = { [0] = "NO SPOTS", "ONE SPOT", "TWO SPOTS", "THREE SPOTS" }
	local function call(g) return Rooms.NAMES[g[1]] .. ", " .. spots[g[2]] end
	for i = 1, 4 do
		local c = R.cf((i - 2.5) * 9.5, 0, -6)
		R.solid(V(6.4, 2, 6), c * CF(0, 1, 0), "8FA4B8", "Slate")
		K.part(V(6, 5, 5.6), c * CF(0, 4.5, 0), hex("BFF4FF"), "Glass", R.m, { Transparency = 0.78, CanCollide = true })
		local rim = R.deco(V(6.6, 0.4, 6.2), c * CF(0, 7.1, 0), "8FC8B0", "Metal")
		local pr = World.prompt(R.deco(V(1, 1, 1), c * CF(0, 3, 3), "FFFFFF", nil, { Transparency = 1 }), "Choose", "", 7)
		tanks[i] = { c = c * CF(0, 2.05, 0) * A(0, math.pi, 0), rim = rim, pr = pr }
		pr.Triggered:Connect(function(pl) if not R.done and R.inside[pl] then R.do_(i) end end)
	end
	-- the drawing of the one that is wanted: it stands on the wall side, between two lamps
	local stand = R.cf(HALF - 5, 0, 6) * A(0, math.pi / 2, 0)
	R.solid(V(8, 3, 6), stand * CF(0, 1.5, 0), "8FC8B0", "Slate")
	R.deco(V(9, 9, 0.4), stand * CF(0, 7.4, 3.2), "F4ECD8")
	local wantPrompt = World.prompt(R.deco(V(1, 1, 1), stand * CF(0, 4, -2.5), "FFFFFF", nil, { Transparency = 1 }), "Look", "THE ONE THEY WANT", 9)
	wantPrompt.Triggered:Connect(function(pl) Data.toast(pl, "WANTED · " .. call(want), R.tint) end)
	local bell = K.ball(1.8, R.cf(-14, 4, 10), hex("C9A227"), "Metal", R.m)
	R.solid(V(1, 3.2, 1), R.cf(-14, 1.6, 10), "8FA4B8", "Slate")
	World.prompt(bell, "Ring", "START AGAIN", 7).Triggered:Connect(function(pl)
		if R.done or not R.inside[pl] then return end
		R.ring(bell)
		R.fill()
	end)
	local function place(i, g)
		local t = tanks[i]
		if t.f then t.f:Destroy() end
		t.g, t.f = g, frog(t.c, g, R.m, 0.42)
		t.pr.ObjectText = call(g)
	end
	local function mark(i) for k, t in tanks do t.rim.Color = k == i and glow("FFFFA0") or lit("8FC8B0") t.pr.ActionText = i and (k == i and "Put back" or "Pair up") or "Choose" end pick = i end
	function R.fill() for i, g in Rooms.START do place(i, g) end mark(nil) end
	function R.do_(i)
		if not pick then mark(i) return end
		if pick == i then mark(nil) return end
		local into = pick
		local child = Rooms.breed(tanks[into].g, tanks[i].g)
		place(into, child)
		mark(nil)
		R.ring(tanks[into].rim)
		if same(child, want) then R.toast("THAT'S THE ONE!", true) R.solve() else R.toast("RIBBIT · " .. call(child), true) end
	end
	function R.set(to)
		want = to or Rooms.wanted(rng)
		if R.shown then R.shown:Destroy() end
		R.shown = frog(stand * CF(0, 3.05, 0), want, R.m, 0.6)
		R.fill()
	end
	function R.answer() -- the shortest way there from the tanks as they are, as a list of tanks to choose
		local start = {}
		for i, t in tanks do start[i] = t.g end
		local queue, seen = { { start, {} } }, {}
		local head = 1
		while queue[head] do
			local t, path = queue[head][1], queue[head][2]
			head += 1
			for i = 1, 4 do
				for j = 1, 4 do
					if i == j then continue end
					local u = table.clone(t)
					u[i] = Rooms.breed(t[i], t[j])
					local way = table.clone(path)
					table.insert(way, i) table.insert(way, j)
					if same(u[i], want) then return way end
					local id = 0
					for k = 1, 4 do id = id * 32 + u[k][1] * 4 + u[k][2] end
					if not seen[id] then seen[id] = true table.insert(queue, { u, way }) end
				end
			end
		end
	end
	function R.want() return want end
	return R
end

------------------------------------------------------------------ build
function Rooms.build()
	for _, make in { loft, under, ticks, nursery } do
		local R = make()
		Lands.paint(R.m)
		R.set()
		R.m.Parent = workspace.World:WaitForChild("Floor_" .. R.land)
		task.wait()
	end
	local L = Content.LANDS
	door("lowas", CF(L.lowas + V(90, 3, -63)), 3, "Put your ear to it", "THIS ONE IS HUMMING")
	door("lolar", Lands.WOOL, 2, "Pull it", "THE END OF THE WOOL")
	door("lohac", CF(L.lohac + V(6, 3, -24)), 2, "Push", "A PANEL NOBODY SCREWED DOWN")
	door("lofaf", CF(L.lofaf + V(0, 4.5, -65.2)), 2, "Hum the odd note", "THE GREEN LIGHT", function(pl)
		local p = Data.get(pl)
		return not (p and p.Secrets.frogsong) and "YOU STEP IN, AND YOU'RE ON THE STEP AGAIN. IT'S WAITING FOR A NOTE." or nil
	end)
	task.spawn(function() -- whoever has gone some other way (home, hurt, or out of the game) isn't in there any more; an empty room sets itself again
		while true do
			task.wait(1)
			for land, R in Rooms.list do
				for pl in R.inside do
					local root = pl.Parent and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
					if not pl.Parent then R.inside[pl] = nil
					elseif root and (root.Position - R.at).Magnitude > 70 then R.inside[pl] = nil pl:SetAttribute("Room", nil) end
				end
				if next(R.inside) then R.empty = nil
				elseif R.used then
					R.empty = R.empty or os.clock()
					if os.clock() - R.empty > RESET then
						R.used, R.empty, R.done = nil, nil, false
						if R.gift then R.gift:Destroy() R.gift = nil end
						R.open(false)
						R.set()
					end
				end
				if next(R.inside) then R.used = true end
			end
		end
	end)
end

do -- the workings, checked once as the game starts
	local _, got = Rooms.trace({ true, true, false, false, false, false })
	assert(got, "Rooms: the beam never gets there")
	local n = 0
	for code = 0, 63 do local s = {} for i = 1, 6 do s[i] = bit32.btest(code, bit32.lshift(1, i - 1)) end local _, ok = Rooms.trace(s) if ok then n += 1 assert(s[1] and s[2] and not s[3] and not s[4], "Rooms: a short cut for the beam") end end
	assert(n == 4, "Rooms: the two mirrors that don't matter do")
	assert(same(Rooms.breed({ 1, 2 }, { 4, 3 }), { 5, 1 }), "Rooms: breeding")
end
Players.PlayerRemoving:Connect(function(pl) for _, R in Rooms.list do R.inside[pl] = nil end end)
if RunService:IsStudio() then function Rooms.dev(pl, land) pl:SetAttribute("Floor", land) Rooms.enter(pl, land) return Rooms.list[land] end end
return Rooms
