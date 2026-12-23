--[[ What drifts round somebody in a skin (shared/Skins, `fx`): a few small things drawn like the rest of the game, solid with an ink line, that ride on them.
They are for standing about in. They go away in a fight, up close in first person, and past 90 studs, so they never cover a swing or cost a crowd anything:
seven things to a person at the most (and the ring on the floor of a mastery outfit), two meshes to a thing, each built once and shared.
The wardrobe (client/Wardrobe) shows the same ones in its picture, through SkinFX.new. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Skins = require(Shared.Skins)
local Mastery = require(Shared.Mastery)
local Sculpt = require(script.Parent.Sculpt)

local V, CF, A, TAU = Vector3.new, CFrame.new, CFrame.Angles, math.pi * 2
local function hex(s) return Color3.fromHex(s) end
local INK = hex("0A0A0E")
local SkinFX = {}

------------------------------------------------------------------ the drawings, each about a stud across. (c: its colour)
local ART = {}
local function flat(pts, thick) -- a flat shape with this rim, facing -Z
	return Sculpt.shape():loft({ { cf = CF(0, 0, -thick), rx = 0, ry = 0 }, { cf = CF(), pts = pts }, { cf = CF(0, 0, thick), rx = 0, ry = 0 } }, #pts)
end
local function slab(pts, thick) return Sculpt.shape():loft({ { cf = CF(0, 0, -thick), pts = (function() local q = {} for i, p in pts do q[i] = p + V(0, 0, -thick) end return q end)() }, { cf = CF(0, 0, thick), pts = (function() local q = {} for i, p in pts do q[i] = p + V(0, 0, thick) end return q end)() } }, #pts) end
local function star(n, inner, thick, at)
	local rim = {}
	for i = 0, n * 2 - 1 do
		local a, r = i / (n * 2) * TAU + math.pi / 2, (i % 2 == 0 and 1 or inner) * 0.5
		rim[i + 1] = V(math.cos(a) * r, math.sin(a) * r, 0) + (at or Vector3.zero)
	end
	return rim, thick
end
local function o(c, ink, line) return { color = c, ink = ink or 0.05, inkColor = line or INK } end
function ART.sweet(c) -- a wrapped sweet: a striped ball and two fans of paper
	local s = Sculpt.shape()
	s:blob(CF() * A(0, math.pi / 2, 0), 0.3, 0.3, 0.34, 12)
	local band = Sculpt.shape():tube({ V(-0.09, 0, 0), V(0.09, 0, 0) }, { 0.325, 0.325 }, 14)
	local out = { { s, o(c) }, { band, o(Color3.new(1, 1, 1), 0) } }
	for _, k in { -1, 1 } do table.insert(out, { Sculpt.shape():tube({ V(0.28 * k, 0, 0), V(0.42 * k, 0, 0), V(0.62 * k, 0, 0) }, { 0.07, 0.13, 0.27 }, 8, 0.35), o(c:Lerp(Color3.new(1, 1, 1), 0.35)) }) end
	return out
end
function ART.lolly(c)
	local disc = Sculpt.shape():blob(CF(0, 0.22, 0), 0.36, 0.36, 0.13, 18)
	local swirl, r = {}, {}
	for i = 0, 26 do local k = i / 26 local a = k * TAU * 2.1 swirl[i + 1] = V(math.cos(a) * 0.3 * k, 0.22 + math.sin(a) * 0.3 * k, -0.12 + k * k * 0.07) r[i + 1] = 0.035 end
	return { { disc, o(c) }, { Sculpt.shape():tube(swirl, r, 5), o(Color3.new(1, 1, 1), 0) }, { Sculpt.shape():tube({ V(0, -0.1, 0), V(0, -0.62, 0) }, { 0.035, 0.035 }, 6), o(hex("F2EEE4"), 0.03) } }
end
function ART.feather(c)
	local pts = {}
	for i = 0, 13 do -- up one side and down the other, with a nick in it
		local k = i / 14 * 2
		local up = k <= 1 and k or 2 - k
		local w = math.sin(math.pi * up ^ 0.7) ^ 0.7 * 0.16 * ((i == 4 or i == 10) and 0.55 or 1)
		pts[i + 1] = V((k <= 1 and w or -w) + up * up * 0.12, up - 0.42, 0)
	end
	return { { flat(pts, 0.04), o(c, 0.035, c.R > 0.6 and INK or hex("5A5A66")) }, { Sculpt.shape():tube({ V(0, -0.62, 0), V(0, -0.3, -0.035), V(0.05, 0.1, -0.035), V(0.1, 0.5, 0) }, { 0.02, 0.022, 0.016, 0 }, 5), o(c.R > 0.6 and hex("B8B8C4") or hex("4A4A58"), 0) } }
end
function ART.star(c) return { { flat((star(5, 0.45, 0)), 0.12), o(c) } } end
function ART.spark(c) -- a jag of lightning
	return { { flat({ V(-0.05, 0.5, 0), V(0.2, 0.5, 0), V(0.06, 0.12, 0), V(0.24, 0.12, 0), V(-0.12, -0.5, 0), V(-0.02, -0.06, 0), V(-0.2, -0.06, 0) }, 0.05), o(c, 0.04) } }
end
function ART.moon(c) -- a crescent
	local p, r = {}, {}
	for i = 0, 16 do local k = i / 16 local a = (k - 0.5) * TAU * 0.68 p[i + 1] = V(-math.cos(a) * 0.38, math.sin(a) * 0.38, 0) r[i + 1] = math.sin(math.pi * k) ^ 0.8 * 0.17 end
	return { { Sculpt.shape():tube(p, r, 8, 0.6), o(c) } }
end
function ART.card(c) -- the ace of whatever it is
	local face = slab({ V(-0.3, -0.42, 0), V(0.3, -0.42, 0), V(0.3, 0.42, 0), V(-0.3, 0.42, 0) }, 0.02)
	local pip = {}
	for _, z in { -0.035, 0.035 } do table.insert(pip, { flat({ V(0, 0.2, z), V(0.14, 0, z), V(0, -0.2, z), V(-0.14, 0, z) }, 0.012), o(c, 0) }) end
	return { { face, o(hex("F4F2EA"), 0.03) }, pip[1], pip[2] }
end
function ART.leaf(c)
	local pts = {}
	for i = 0, 11 do local k = i / 12 * 2 local up = k <= 1 and k or 2 - k local w = math.sin(math.pi * up) * 0.27 * (i % 2 == 0 and 1 or 0.78) pts[i + 1] = V(k <= 1 and w or -w, up - 0.5, 0) end
	return { { flat(pts, 0.05), o(c, 0.035) }, { Sculpt.shape():tube({ V(0, -0.72, 0), V(0, -0.3, -0.03), V(0, 0.35, -0.03) }, { 0.025, 0.02, 0 }, 5), o(hex("4A2E14"), 0) } }
end
function ART.flake(c)
	local out = {}
	for i = 0, 2 do
		local d = V(math.cos(i / 3 * math.pi), math.sin(i / 3 * math.pi), 0)
		local side = V(-d.Y, d.X, 0)
		table.insert(out, { Sculpt.shape():tube({ d * -0.5, d * 0.5 }, { 0.045, 0.045 }, 5), o(c, 0.03, hex("6A8AB8")) })
		for _, k in { -1, 1 } do table.insert(out, { Sculpt.shape():tube({ d * 0.24 * k, d * 0.42 * k + side * 0.16 }, { 0.035, 0.035 }, 4), o(c, 0) }) end
	end
	return out
end
function ART.bit(c) return { { slab({ V(-0.3, -0.16, 0), V(0.22, -0.2, 0), V(0.3, 0.16, 0), V(-0.22, 0.2, 0) }, 0.025), o(c, 0.035) } } end
function ART.ember(c)
	return { { Sculpt.shape():tube({ V(0, -0.34, 0), V(0, -0.26, 0), V(0, -0.08, 0), V(0.05, 0.18, 0), V(-0.02, 0.5, 0) }, { 0.0, 0.17, 0.22, 0.11, 0 }, 9), o(c) } }
end
function ART.drop(c) -- falling: the tail is above it
	return { { Sculpt.shape():tube({ V(0, -0.3, 0), V(0, -0.24, 0), V(0, -0.06, 0), V(0, 0.18, 0), V(0, 0.46, 0) }, { 0.0, 0.16, 0.22, 0.09, 0 }, 9), o(c) }, { Sculpt.shape():blob(CF(-0.08, -0.03, -0.17), 0.05, 0.07, 0.04, 6), o(Color3.new(1, 1, 1), 0) } }
end
function ART.gear(c)
	local rim = {}
	for i = 0, 31 do local a, r = i / 32 * TAU, (i % 4 < 2) and 0.5 or 0.37 rim[i + 1] = V(math.cos(a) * r, math.sin(a) * r, 0) end
	local hub = Sculpt.shape():blob(CF(0, 0, 0), 0.16, 0.16, 0.12, 12)
	return { { slab(rim, 0.06), o(c, 0.035) }, { hub, o(Sculpt.darker(c, 0.35), 0) } }
end
function ART.web(c)
	local out = {}
	for i = 0, 5 do local a = i / 6 * TAU table.insert(out, { Sculpt.shape():tube({ V(0, 0, 0), V(math.cos(a) * 0.52, math.sin(a) * 0.52, 0) }, { 0.018, 0.014 }, 4), o(c, 0.012, hex("5A6A88")) }) end
	for _, r in { 0.18, 0.34, 0.48 } do
		local p, w = {}, {}
		for i = 0, 6 do local a = i / 6 * TAU p[i + 1] = V(math.cos(a) * r, math.sin(a) * r, 0) w[i + 1] = 0.014 end
		table.insert(out, { Sculpt.shape():tube(p, w, 4), o(c, 0.012, hex("5A6A88")) })
	end
	return out
end
function ART.bee(c)
	local out = { { Sculpt.shape():blob(CF(), 0.2, 0.2, 0.32, 10), o(c) } }
	for _, z in { -0.06, 0.1 } do table.insert(out, { Sculpt.shape():tube({ V(0, 0, z - 0.035), V(0, 0, z + 0.035) }, { 0.208, 0.205 }, 10), o(hex("18181C"), 0) }) end
	for _, k in { -1, 1 } do table.insert(out, { Sculpt.shape():blob(CF(0.2 * k, 0.22, 0.02) * A(0.2, 0.5 * k, 0.7 * k), 0.17, 0.03, 0.1, 8), o(hex("EAF2FF"), 0.025) }) end
	return out
end
function ART.mote(c) return { { Sculpt.shape():blob(CF(), 0.3, 0.3, 0.3, 8), o(c, 0) } } end
function ART.wisp(c) -- something from the outer ring, in a hurry
	local p, r = {}, {}
	for i = 0, 14 do local k = i / 14 p[i + 1] = V(math.sin(k * 7) * 0.13 * (0.4 + k), k * 1.5 - 0.75, math.cos(k * 5) * 0.08) r[i + 1] = math.sin(math.pi * math.min(1, k * 0.85 + 0.12)) ^ 0.8 * 0.1 * (1.1 - k * 0.8) end
	r[1], r[15] = 0, 0
	return { { Sculpt.shape():tube(p, r, 7), o(c, 0.03, hex("7A3AC8")) } }
end

function ART.pips(c) -- ten of them flat on the floor in a ring, gold and theirs by turns: somebody has got to the end of a mastery. As big as it is drawn
	local out = {}
	for i = 0, 9 do
		local wide = i % 2 == 0 and 0.36 or 0.24
		local cf = A(0, i / 10 * TAU, 0) * CF(0, 0, -2.3)
		local pts = { cf * V(0, 0, -wide * 1.5), cf * V(wide, 0, 0), cf * V(0, 0, wide * 1.5), cf * V(-wide, 0, 0) }
		table.insert(out, { Sculpt.shape():loft({ { cf = cf * CF(0, 0.09, 0), rx = 0, ry = 0 }, { cf = cf, pts = pts }, { cf = cf * CF(0, -0.06, 0), rx = 0, ry = 0 } }, 4), o(i % 2 == 0 and hex("F2C84B") or c, 0.04) })
	end
	return out
end

local built = {}
local function get(art, color)
	local key = art .. color
	if built[key] == nil then
		local ok, b = pcall(function() return require(script.Parent.Carve)(ART[art](hex(color))) end)
		if not ok then warn("[SkinFX] couldn't draw " .. art .. ": " .. tostring(b)) end
		if ok then b.body.CastShadow = false end
		built[key] = ok and b or false
	end
	return built[key]
end

------------------------------------------------------------------ what each kind is made of
-- how: "ring" goes round them, "up" rises from the feet, "down" falls from over the head. size in studs, r how far out, pace how fast.
local BLOOD = { "A10000", "A15000", "A1A100", "626262", "416600", "008141", "008282", "005682", "000056", "2B0057", "6A006A", "77003C" }
local KIND = {
	candy = { how = "ring", n = 6, size = 0.62, r = 2.3, pace = 0.9, bob = 0.5, tumble = 1, of = { { "sweet", "FF4FA0" }, { "lolly", "FF8A1E" }, { "sweet", "3FD2E8" }, { "lolly", "4ED23C" }, { "sweet", "F2D21E" }, { "lolly", "B45AF0" } } },
	feathers = { how = "down", n = 6, size = 0.8, r = 1.9, pace = 0.22, sway = 1, of = { { "feather", "17171E" } } },
	feathers_white = { how = "down", n = 6, size = 0.8, r = 1.9, pace = 0.22, sway = 1, of = { { "feather", "F2F2F6" } } },
	stars = { how = "ring", n = 5, size = 0.42, r = 2, pace = 0.55, bob = 0.35, tumble = 0.6, of = { { "star", "FFE14A" }, { "star", "FF9AF0" }, { "star", "BFE8FF" } } },
	guardian = { how = "ring", n = 6, size = 0.6, r = 1.9, pace = 1.6, bob = 0.6, blink = true, of = { { "spark", "4AF02E" } } },
	bubbles = { how = "up", n = 6, size = 0.5, r = 1.7, pace = 0.26, sway = 0.5, bubble = true, of = { { "mote", "9AD4FF" } } },
	embers = { how = "up", n = 6, size = 0.42, r = 1.6, pace = 0.45, sway = 0.4, of = { { "ember", "FF5A1E" }, { "ember", "FFC21E" } } },
	webs = { how = "ring", n = 4, size = 0.95, r = 2.1, pace = 0.3, bob = 0.25, of = { { "web", "DCE8F8" } } },
	bees = { how = "ring", n = 6, size = 0.55, r = 2, pace = 1.5, bob = 0.8, ahead = true, of = { { "bee", "F2B81E" }, { "bee", "F2B81E" } } },
	dust = { how = "up", n = 7, size = 0.26, r = 1.7, pace = 0.16, sway = 0.6, of = { { "mote", "F4F0D8" }, { "star", "E8F4C8" } } },
	paint = { how = "down", n = 7, size = 0.42, r = 1.7, pace = 0.5, of = {} },
	psionic = { how = "ring", n = 6, size = 0.7, r = 1.9, pace = 2, bob = 0.7, blink = true, of = { { "spark", "F02E2E" }, { "spark", "2E5AF0" } } },
	psionic_pink = { how = "ring", n = 6, size = 0.7, r = 2, pace = 1.4, bob = 0.6, blink = true, of = { { "spark", "FF3E9A" }, { "spark", "F2D21E" } } },
	clockwork = { how = "ring", n = 5, size = 0.75, r = 2.1, pace = 0.5, bob = 0.3, wheel = 1.5, of = { { "gear", "3AD23A" }, { "gear", "D8B42E" } } },
	prospit = { how = "ring", n = 6, size = 0.55, r = 2.1, pace = 0.35, bob = 0.4, of = { { "moon", "FFD84A" }, { "star", "FFF2B0" } } },
	derse = { how = "ring", n = 6, size = 0.55, r = 2.1, pace = 0.35, bob = 0.4, of = { { "moon", "A85AF0" }, { "star", "E0B8FF" } } },
	dream = { how = "up", n = 6, size = 0.8, r = 2, pace = 0.13, sway = 0.7, bubble = true, of = { { "mote", "D8C8FF" }, { "mote", "BFF0E0" } } },
	cards = { how = "ring", n = 4, size = 0.95, r = 2, pace = 0.8, bob = 0.35, wheel = 0.6, of = { { "card", "D8202E" }, { "card", "18181C" } } },
	cards_green = { how = "ring", n = 5, size = 0.85, r = 2, pace = 0.9, bob = 0.5, wheel = 0.6, of = { { "card", "2EC44A" }, { "drop", "3AE05A" } } },
	horrors = { how = "up", n = 6, size = 1.15, r = 1.6, pace = 0.3, sway = 0.8, of = { { "wisp", "141018" }, { "wisp", "2A1440" } } },
	midnight = { how = "ring", n = 6, size = 0.5, r = 2, pace = 0.3, bob = 0.5, of = { { "star", "5AF05A" }, { "moon", "E8F4E0" }, { "star", "E8F4E0" } } },
	leaves = { how = "down", n = 7, size = 0.6, r = 2, pace = 0.24, sway = 1, of = { { "leaf", "E0661E" }, { "leaf", "C8321E" }, { "leaf", "E0A82E" } } },
	snow = { how = "down", n = 7, size = 0.42, r = 2, pace = 0.2, sway = 0.7, of = { { "flake", "FFFFFF" } } },
	confetti = { how = "down", n = 7, size = 0.42, r = 2, pace = 0.3, sway = 0.8, tumble = 3, of = { { "bit", "FF4FA0" }, { "bit", "3FD2E8" }, { "bit", "F2D21E" }, { "bit", "4ED23C" } } },
	glow = { how = "up", n = 6, size = 0.16, r = 1.4, pace = 0.2, sway = 0.3, light = "F4FFF0", of = { { "mote", "FFFFFF" } } },
	sparks = { how = "ring", n = 5, size = 0.55, r = 1.6, pace = 2.4, bob = 0.9, blink = true, of = { { "spark", "7AB4FF" }, { "spark", "FFF2B0" } } },
	sprite = { how = "up", n = 7, size = 0.34, r = 1.3, pace = 0.55, sway = 0.5, light = "FF9A1E", of = { { "mote", "FFB23A" }, { "ember", "FF8A1E" } } },
	slime = { how = "down", n = 6, size = 0.45, r = 1.5, pace = 0.4, of = { { "drop", "3AE03A" } } },
}
for _, c in BLOOD do table.insert(KIND.paint.of, { "drop", c }) end
for id, m in Mastery.list do KIND["m_" .. id] = { how = "ring", n = 4, size = 0.5, r = 2, pace = 0.45, bob = 0.35, tumble = 0.8, of = { { m.art, Mastery.color(id) } }, floor = { "pips", Mastery.color(id) } } end -- the mastery outfits: one ring for all 36
for _, id in Skins.order do local s = Skins.list[id] assert(s.fx == nil or KIND[s.fx], id .. " drifts something nobody drew: " .. tostring(s.fx)) end

------------------------------------------------------------------ one person's
local FLAT = { feather = true, star = true, spark = true, moon = true, card = true, leaf = true, flake = true, gear = true, web = true }
function SkinFX.new(kind, parent) -- step(t, cf, k, eye): cf is the middle of them, k from 0 (gone) to 1, eye where they are seen from
	local K = KIND[kind]
	if not K then return nil end
	local things, light = {}, nil
	for i = 1, K.n do
		local d = K.of[(i - 1) % #K.of + 1]
		local b = get(d[1], d[2])
		if b then
			local e = { seed = (i * 0.618) % 1, i = i, flat = FLAT[d[1]], parts = {} }
			for _, q in { { b.body, b.offset }, { b.ink, b.inkOffset } } do
				if q[1] then
					local p = q[1]:Clone()
					if K.bubble then p.Transparency = 0.4 end
					p.Parent = parent
					table.insert(e.parts, { p = p, size = p.Size, off = q[2] })
				end
			end
			table.insert(things, e)
		end
	end
	local under = {} -- what lies on the floor
	local b = K.floor and get(K.floor[1], K.floor[2])
	for _, q in b and { { b.body, b.offset }, { b.ink, b.inkOffset } } or {} do
		if q[1] then
			local p = q[1]:Clone()
			p.Parent = parent
			table.insert(under, { p = p, size = p.Size, off = q[2] })
		end
	end
	local self = { light = K.light }
	function self.step(t, cf, k, eye)
		local parts, at = {}, {}
		local head = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		local base = CFrame.lookAt(cf.Position, cf.Position + (head.Magnitude > 0.01 and head or V(0, 0, -1)))
		for _, e in things do
			local size, where = K.size * 1.3 * k, nil
			if K.how == "ring" then
				local a = e.i / #things * TAU + t * K.pace
				local r = K.r + math.sin(t * 0.7 + e.seed * TAU) * 0.15
				where = CF(cf.Position + V(math.cos(a) * r, math.sin(t * 1.3 + e.seed * TAU) * (K.bob or 0) + (e.seed - 0.5) * 2.4, math.sin(a) * r))
				if K.ahead then where *= A(0, -a + math.pi, 0) else where *= A(0, -a - math.pi / 2, 0) end
			else
				local life = (t * K.pace + e.seed) % 1
				local turn = math.floor(t * K.pace + e.seed) -- a new place each time round
				local a = ((turn * 0.618 + e.seed) % 1) * TAU
				local r = K.r * (0.55 + 0.45 * ((turn * 0.37 + e.seed * 1.7) % 1))
				local y = K.how == "up" and -2.6 + life * 5.6 or 3 - life * 5.6
				local sway = math.sin(t * 1.7 + e.seed * TAU) * (K.sway or 0) * 0.4
				where = base * CF(math.cos(a) * r + sway, y, math.sin(a) * r)
				if (K.sway or 0) > 0 then where *= A(0, e.seed * TAU + t * 0.5, sway * 2) end
				size *= math.clamp(math.min(life, 1 - life) * 6, 0, 1)
			end
			if e.flat and eye and (eye - where.Position).Magnitude > 0.5 then -- a flat drawing keeps its face to whoever looks, more or less
				local _, _, roll = where:ToOrientation()
				where = CFrame.lookAt(where.Position, eye) * A(0, math.sin(t * 1.1 + e.seed * TAU) * 0.7, roll)
			end
			if K.tumble and not e.flat then where *= A(t * K.tumble + e.seed * TAU, t * K.tumble * 0.7, 0) end
			if K.wheel then where *= A(0, 0, t * K.wheel * (e.i % 2 == 0 and 1 or -1)) end
			if K.blink and math.floor(t * 9 + e.seed * 13) % 3 == 0 then size = 0 end -- drawn on threes: there, there, gone
			size = math.max(size, 0.001)
			for _, q in e.parts do
				q.p.Size = q.size * size
				table.insert(parts, q.p)
				table.insert(at, where * CF(q.off * size))
			end
		end
		for _, q in under do
			local s = math.max(k, 0.001)
			q.p.Size = q.size * s
			table.insert(parts, q.p)
			table.insert(at, CF(cf.Position - V(0, 2.86, 0)) * A(0, t * 0.35, 0) * CF(q.off * s))
		end
		return parts, at
	end
	function self.destroy() for _, e in things do for _, q in e.parts do q.p:Destroy() end end for _, q in under do q.p:Destroy() end end
	return self
end

------------------------------------------------------------------ on everybody in the world who has one on
local folder = Instance.new("Folder")
folder.Name, folder.Parent = "SkinFX", workspace
local on = {} -- player -> { char, id, fx, k, light }
local function clear(e) if e.fx then e.fx.destroy() end if e.light then e.light:Destroy() end end
Players.PlayerRemoving:Connect(function(pl) if on[pl] then clear(on[pl]) on[pl] = nil end end)

local RANGE = 90
RunService.Heartbeat:Connect(function(dt)
	local eye, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	local parts, at = {}, {}
	for _, pl in Players:GetPlayers() do
		local char = pl.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local id = root and char:GetAttribute("Skin")
		local e = on[pl]
		if e and (e.char ~= char or e.id ~= id) then clear(e) on[pl] = nil e = nil end
		local d = id and Skins.list[id]
		if not d or not d.fx then continue end
		local far = (root.Position - eye).Magnitude
		local want = far > 2.5 and far < RANGE and workspace:GetServerTimeNow() - (pl:GetAttribute("CombatT") or 0) > 4 and not pl:GetAttribute("Transforming") and not char:GetAttribute("Hidden") and 1 or 0
		if not e then
			if want == 0 then continue end
			e = { char = char, id = id, k = 0, fx = SkinFX.new(d.fx, folder) }
			if KIND[d.fx].light then
				e.light = Instance.new("PointLight")
				e.light.Name, e.light.Color, e.light.Range, e.light.Brightness, e.light.Parent = "SkinLight", hex(KIND[d.fx].light), 9, 0.8, root
			end
			on[pl] = e
		end
		if e.k == 0 and want == 0 then continue end
		e.k = math.clamp(e.k + (want == 1 and dt or -dt) * 3, 0, 1)
		local p, c = e.fx.step(t, root.CFrame, e.k, eye)
		table.move(p, 1, #p, #parts + 1, parts)
		table.move(c, 1, #c, #at + 1, at)
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, at, Enum.BulkMoveMode.FireCFrameChanged) end
end)

------------------------------------------------------------------ mastery (shared/Mastery): what is left of a foe, and a new level. Drawn with the same things, thrown
local flying = {}
local MOST = 60 -- in the air at once: a crowd going down together only throws so many
local function throw(art, color, from, vel, size, life, up)
	if #flying >= MOST then return end
	local b = get(art, color)
	if not b then return end
	local e = { t = 0, life = life, pos = from, vel = vel, size = size, up = up, spin = math.random() * 6 - 3, parts = {}, flat = FLAT[art] }
	for _, q in { { b.body, b.offset }, { b.ink, b.inkOffset } } do
		if q[1] then
			local p = q[1]:Clone()
			p.Parent = folder
			table.insert(e.parts, { p = p, size = p.Size, off = q[2] })
		end
	end
	table.insert(flying, e)
end
function SkinFX.burst(id, pos, big) -- a foe is beaten: a handful of whatever is theirs, up and out
	if (workspace.CurrentCamera.CFrame.Position - pos).Magnitude > RANGE then return end
	local art, color, n = Mastery.list[id].art, Mastery.color(id), big and 10 or 5
	for i = 1, n do
		local a = i / n * TAU + math.random() * 0.6
		throw(art, i % 5 == 0 and "F2C84B" or color, pos, V(math.cos(a) * (6 + math.random() * 5), 13 + math.random() * 8, math.sin(a) * (6 + math.random() * 5)), (big and 1.5 or 1) * (0.7 + math.random() * 0.4), 0.8)
	end
end
function SkinFX.ceremony(id, root, whole) -- a new level: they go up round whoever got there
	local art, color = Mastery.list[id].art, Mastery.color(id)
	for turn = 0, whole and 2 or 0 do
		task.delay(turn * 0.3, function()
			if not root.Parent then return end
			for i = 1, 10 do
				local a = i / 10 * TAU + turn * 0.3
				throw(i % 2 == 0 and "star" or art, i % 2 == 0 and "F2C84B" or color, root.Position + V(math.cos(a) * 2.6, -2.4, math.sin(a) * 2.6), V(math.cos(a) * 1.5, 7 + turn * 2, math.sin(a) * 1.5), 0.9, 1.1, true)
			end
		end)
	end
end
RunService.Heartbeat:Connect(function(dt)
	if #flying == 0 then return end
	local eye, parts, at = workspace.CurrentCamera.CFrame.Position, {}, {}
	for i = #flying, 1, -1 do
		local e = flying[i]
		e.t += dt
		if e.t >= e.life then
			for _, q in e.parts do q.p:Destroy() end
			table.remove(flying, i)
			continue
		end
		if not e.up then e.vel -= V(0, 42 * dt, 0) end
		e.pos += e.vel * dt
		local k = e.t / e.life
		local size = math.max(e.size * math.min(1, k * 8, (1 - k) * 4), 0.001)
		local cf = e.flat and (eye - e.pos).Magnitude > 0.5 and CFrame.lookAt(e.pos, eye) * A(0, 0, e.spin * e.t * 2) or CF(e.pos) * A(e.t * 4, e.spin * e.t * 2, 0)
		for _, q in e.parts do
			q.p.Size = q.size * size
			table.insert(parts, q.p)
			table.insert(at, cf * CF(q.off * size))
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, at, Enum.BulkMoveMode.FireCFrameChanged) end
end)

return SkinFX
