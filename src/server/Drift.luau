--[[ The Dream Bubbles that don't stay. Past the six that do (server/Dreams) there are three landings, and what is at the end of each changes every
few minutes: somebody's memory of a place, not quite as it was, usually with two people in it still having the conversation they had
(shared/Bonds scenes); sometimes a place with nobody in it. Now and then a ghost is at the meeting place, and will talk.
Which it is comes from the time, so it is the same on every server and for everybody there. The people are drawn by client/Bonds. ]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local L = require(Shared.Bonds)
local R = require(Shared.Research)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Adventure = require(script.Parent.Adventure)
local Bonds = require(script.Parent.Bonds)
local Lands = require(script.Parent.Lands)

local Drift = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local O = Content.DREAMS
local PAPER, INK, GOLD = K.PAPER, K.INK, K.GOLD
Drift.STAY, Drift.GHOST = 240, 200 -- seconds a bubble stays, and a ghost
local WARN, LINE, NEAR = 15, 2.8, 48
local RARE, EMPTY, NOBODY = 0.14, 0.22, 0.2 -- how often: a rare one, a place with nobody in it, no ghost at all

------------------------------------------------------------------ the places. c: the middle of the ground, -Z back towards the meeting place
local function kit(m)
	local T = { m = m }
	function T.solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = type(color) == "string" and hex(color) or color, Material = mat or "SmoothPlastic", Parent = m }) end
	function T.deco(size, cf, color, mat, props) return K.part(size, cf, type(color) == "string" and hex(color) or color, mat, m, props) end
	return T
end
local SETS = {
	lab = { title = "A METEOR, SOME YEARS IN", color = "C8D0DC", text = "Grey corridors, going nowhere at a tremendous speed. Somebody has put cushions down. Somebody else has drawn on the wall in chalk, all the way up, and then carried on across the ceiling.",
		build = function(c, T)
			for i = -2, 2 do T.solid(V(5.8, 11, 1.2), c * CF(i * 6, 5.5, 15 - math.abs(i) * 1.6) * A(0, -i * 0.16, 0), i % 2 == 0 and "8E929E" or "7A7E8C", "Metal") end
			for i = 0, 2 do K.cyl(9, 3.4, c * CF(-9 + i * 9, 4.5, 11.4), hex("3E8E6A"), "Glass", T.m, { Transparency = 0.35 }) K.cyl(0.8, 4.2, c * CF(-9 + i * 9, 0.4, 11.4), hex("4A4E5A"), "Metal", T.m) K.cyl(0.8, 4.2, c * CF(-9 + i * 9, 9.2, 11.4), hex("4A4E5A"), "Metal", T.m) end
			T.solid(V(9, 1.6, 3.4), c * CF(0, 0.8, 7), "B53A3A", "Fabric") T.solid(V(9, 3, 1), c * CF(0, 1.5, 8.6), "9A2E30", "Fabric")
			T.deco(V(4.4, 2.6, 0.4), c * CF(13, 6, 6) * A(0, -0.9, 0.12), "9FDCFF", "Neon", K.NEON)
			for i, q in { "FF6A8A", "40DDE2", "FFE36A" } do T.deco(V(0.3, 2.4, 0.1), c * CF(-13 + i, 4 + i, 13) * A(0, 0.3, i * 0.8), q) end
			K.gear(c * CF(-13, 7, 4) * A(0, 0.7, 0), 5, hex("5A5E6A"), INK, T.m, 0.8, false)
		end },
	roof = { title = "A ROOF, FAR TOO HOT", color = "FFC0A0", text = "The roof of a tall building at noon, with the building left out. The air wobbles. There are nine crows, and none of them has moved since you came.",
		build = function(c, T)
			T.solid(V(32, 0.4, 26), c * CF(0, 0.1, 3), "9A9088", "Concrete")
			for s = -1, 1, 2 do T.solid(V(1, 2, 26), c * CF(s * 16, 1, 3), "7E7468", "Concrete") end
			T.solid(V(8, 8, 6), c * CF(-9, 4, 12), "8C8274", "Concrete") T.deco(V(3, 5.6, 0.2), c * CF(-9, 2.8, 8.9), "5A4A3E", "Metal")
			K.cyl(7, 6, c * CF(9, 6.5, 11), hex("6A4A34"), "Wood", T.m, { CanCollide = true }) for i = 0, 3 do T.solid(V(0.5, 3, 0.5), c * CF(9 + (i % 2 * 2 - 1) * 2, 1.5, 11 + (i > 1 and 2 or -2)), "3A2E28", "Metal") end
			T.deco(V(0.3, 9, 0.3), c * CF(3, 4.5, 14), "3A3A40", "Metal") for i = 0, 3 do T.deco(V(4 - i, 0.2, 0.2), c * CF(3, 5.5 + i, 14), "3A3A40", "Metal") end
			for i = 1, 9 do local at = c * CF(-15.8 + i * 3.4, 2.3 + (i % 3 == 0 and 6 or 0), i % 2 == 0 and 15 or 15.6) B.ellipsoid(V(0.7, 0.7, 1.2), "111114", at, T.m) T.deco(V(0.15, 0.15, 0.4), at * CF(0, 0.2, -0.75), "E8A020") end
			K.glow(c * CF(0, 40, 60), 46, hex("FFB060"), 0.2, T.m)
		end },
	library = { title = "A LIBRARY WITH NO WALLS", color = "D8C0FF", text = "Shelves, going up until the dream runs out of up. Every book you open is one you've nearly finished. The last page is always somebody's handwriting.",
		build = function(c, T)
			local BOOK, r = { "7A2AA0", "C81018", "2A6AC8", "1E8A4A", "E8A020", "3A3450" }, Random.new(5)
			for i = -1, 1 do
				local at = c * CF(i * 10.4, 0, 13 - math.abs(i) * 3) * A(0, -i * 0.4, i * 0.05)
				T.solid(V(9, 17 + i * 3, 1.4), at * CF(0, 8.5 + i * 1.5, 1), "4A3040", "Wood")
				for row = 0, 4 do
					T.deco(V(9, 0.3, 2.4), at * CF(0, 1.4 + row * 3.1, 0), "5E3E50", "Wood")
					local x = -4
					while x < 3.8 do local w = r:NextNumber(0.5, 1) T.deco(V(w * 0.94, r:NextNumber(1.7, 2.5), 1.5), at * CF(x + w / 2, 2.7 + row * 3.1, 0) * A(0, 0, r:NextNumber(-0.05, 0.05)), BOOK[r:NextInteger(1, 6)]) x += w + (r:NextNumber() < 0.12 and 0.9 or 0) end
				end
			end
			for i = 1, 5 do local b = c * CF(-9 + i * 3.6, 8 + i % 3 * 2, 4 + i % 2 * 3) * A(i, i * 0.7, 0.4) T.deco(V(2, 0.3, 2.6), b, BOOK[i]) T.deco(V(1.8, 0.34, 2.4), b * CF(0.12, 0, 0), "F0E8D0") end -- adrift
			T.solid(V(6, 2.4, 3), c * CF(-9, 1.2, 0) * A(0, 0.4, 0), "4A3040", "Wood")
			K.light(T.deco(V(0.7, 1, 0.7), c * CF(-9, 3, 0), "FFE8A8", "Neon", K.NEON), hex("FFD890"), 18, 1.2)
		end },
	kitchen = { title = "A KITCHEN THAT SMELLS OF CAKE", color = "BFF0F6", text = "It's the good kitchen, the one from before. There is a cake on every surface. Some of them are on the underside.",
		build = function(c, T)
			for i = -2, 2 do for j = -1, 2 do T.deco(V(4.9, 0.1, 4.9), c * CF(i * 5, 0.06, j * 5), (i + j) % 2 == 0 and "F4F4F6" or "00B8D4", "Marble") end end
			T.solid(V(22, 3.4, 3.4), c * CF(0, 1.7, 13), "F0EDE4", "Wood") T.deco(V(22.4, 0.4, 3.8), c * CF(0, 3.6, 13), "B8C4CC", "Marble")
			T.solid(V(4.4, 9, 3.6), c * CF(-13, 4.5, 11.5) * A(0, 0.4, 0), "E8EEF2") T.deco(V(0.3, 2, 0.3), c * CF(-11.6, 5, 9.4), "8E98A2", "Metal")
			T.solid(V(12, 4, 2), c * CF(4, 11, 14), "F0EDE4", "Wood")
			local function cake(at, a, b) K.cyl(1.3, 2.8, at * CF(0, 0.65, 0), hex(a), nil, T.m) K.cyl(0.9, 1.9, at * CF(0, 1.7, 0), hex(b), nil, T.m) K.ball(0.5, at * CF(0, 2.4, 0), hex("E00707"), nil, T.m) end
			cake(c * CF(-6, 3.8, 13), "FFF4E0", "F8B8D0") cake(c * CF(1, 3.8, 13), "6A3A24", "FFF4E0") cake(c * CF(7, 3.8, 13), "BFF0F6", "FFFFFF") cake(c * CF(4, 9, 14) * A(math.pi, 0, 0), "F8B8D0", "FFF4E0")
			cake(c * CF(11, 9, 3) * A(0.5, 0, 0.7), "FFE27A", "FFF4E0") -- this one has got away
		end },
	forest = { title = "A WOOD WITH THE LIGHTS ON", color = "C8F0C0", text = "Trees, and more trees, and a moon that keeps getting behind the wrong one. Something large goes past in the distance, being polite about it.",
		build = function(c, T)
			for i, q in { { -14, 6, 20 }, { -9, 13, 27 }, { -2, 16, 23 }, { 6, 15, 30 }, { 13, 9, 22 }, { 16, 1, 15 }, { -17, -2, 14 } } do
				local at, h = c * CF(q[1], 0, q[2]) * A(0, i, 0.03 * (i % 3 - 1)), q[3]
				K.cyl(h, 1.8, at * CF(0, h / 2, 0), hex("4A3426"), "Wood", T.m, { CanCollide = true })
				for k = 1, 3 do B.ellipsoid(V(9 - k, 5, 9 - k), ({ "2A6A3A", "357A3E", "1E5A34" })[(i + k) % 3 + 1], at * CF(k % 2 * 2 - 1, h - 3 + k * 2.4, k - 2), T.m) end
			end
			for i = 1, 9 do local f = K.ball(0.35, c * CF(math.cos(i * 2.4) * 11, 2 + i % 4 * 1.6, math.sin(i * 2.4) * 9 + 4), hex("E8FF7A"), "Neon", T.m, K.NEON) if i % 3 == 0 then K.light(f, hex("E8FF7A"), 12, 1) end end
			K.cyl(2.2, 3, c * CF(-7, 1.1, 1), hex("5A4030"), "Wood", T.m, { CanCollide = true })
			K.ball(12, c * CF(8, 34, 24), hex("F0F4D8"), "Neon", T.m, { Transparency = 0.15, CastShadow = false })
		end },
	deck = { title = "THE DECK OF A SHIP, NO SEA", color = "A8D8F0", text = "It rocks, and you can hear water, and there isn't any. The map nailed to the mast has a dotted line on it that ends exactly where you're standing.",
		build = function(c, T)
			for i = -6, 6 do T.solid(V(1.9, 0.5, 30 - math.abs(i) * 1.6), c * CF(i * 2, 0.2, 2), i % 2 == 0 and "7A5234" or "6A4428", "WoodPlanks") end
			for s = -1, 1, 2 do for j = 0, 5 do T.deco(V(0.5, 3, 0.5), c * CF(s * 13, 1.9, -8 + j * 4.4), "4A2E1C", "Wood") end T.solid(V(0.8, 0.5, 23), c * CF(s * 13, 3.6, 3), "4A2E1C", "Wood") end
			K.cyl(30, 1.7, c * CF(0, 15, 9), hex("5A3A24"), "Wood", T.m, { CanCollide = true }) T.deco(V(20, 0.8, 0.8), c * CF(0, 24, 9), "5A3A24", "Wood")
			for i = 0, 5 do T.deco(V(18 - i * 0.5, 2.5, 0.3), c * CF(0, 22.4 - i * 2.4, 8.4 - math.sin(i / 5 * math.pi) * 2.6) * A(-0.3 + i * 0.12, 0, 0), i % 2 == 0 and "2A5AA8" or "24509A", "Fabric") end
			T.deco(V(2.6, 1.9, 0.1), c * CF(0, 5, 8.05) * A(0, 0, 0.06), "E8D8A8") for i = 0, 3 do T.deco(V(0.3, 0.12, 0.04), c * CF(-0.8 + i * 0.45, 4.7 + i * 0.16, 7.98), "8A1C10") end
			T.solid(V(4, 2.4, 2.6), c * CF(8, 1.6, 8) * A(0, 0.5, 0), "5A3A24", "Wood") T.deco(V(4.2, 0.5, 0.4), c * CF(8, 2, 6.8) * A(0, 0.5, 0), GOLD, "Metal")
			local w = c * CF(-7, 4, 11) for i = 0, 7 do T.deco(V(0.4, 4.6, 0.4), w * A(0, 0, i * math.pi / 8 * 2), "4A2E1C", "Wood") end
		end },
	ruins = { title = "RUINS, WITH MUSIC", color = "FFD0C0", text = "Very old stones, and a tune on a music box somewhere under them. You lift one up. The tune stops. You put it back. The tune goes on from where it was.",
		build = function(c, T)
			for i = 0, 6 do local a = math.pi * (0.06 + i / 6 * 0.88) K.column(c * CF(math.cos(a) * 15, 0, math.sin(a) * 13 + 1), ({ 13, 5, 9, 16, 7, 3, 12 })[i + 1], 2, hex("B8A898"), T.m, true) end
			T.solid(V(9, 1.8, 2.2), c * CF(0, 18.2, 14) * A(0, 0, 0.08), "B8A898", "Marble")
			for i = 1, 8 do T.solid(V(1.6 + i % 3, 1 + i % 2, 1.8), c * CF(math.cos(i * 2.2) * 12, 0.5, math.sin(i * 2.2) * 9 + 3) * A(0.2, i, 0.1), i % 2 == 0 and "A89888" or "C4B4A4", "Slate") end
			T.solid(V(5, 3.4, 3), c * CF(0, 1.7, 10), "8A3A34", "Slate") K.frog(c * CF(0, 3.4, 10), 0.36, hex("A10000"), T.m, false)
			for i = 1, 6 do T.deco(V(2 - i * 0.2, 1.2, 0.4), c * CF(-10 + i * 3, 9 + i % 2 * 3, 6) * A(0.4, i, 0.3), "C4B4A4", "Slate") end
		end },
}
-- Places with nobody in them.
local ALONE = {
	{ id = "still", title = "THE ROOM WHERE IT STOPPED", color = "E8E0D0", text = "Everything in here is falling, and none of it has landed. The clock on the wall is at thirteen minutes past four. You get the strong feeling that if you coughed, all of it would come down.",
		build = function(c, T)
			T.solid(V(28, 14, 1), c * CF(0, 7, 15), "C8BCA8") for i = 0, 6 do T.deco(V(0.3, 14, 0.2), c * CF(-12 + i * 4, 7, 14.4), "B0A48E") end
			local f = c * CF(0, 10, 14) K.cyl(0.6, 6, f * A(math.pi / 2, 0, 0), GOLD, "Metal", T.m) K.cyl(0.62, 5.2, f * CF(0, 0, -0.06) * A(math.pi / 2, 0, 0), hex("F8F4E8"), nil, T.m)
			T.deco(V(0.35, 1.5, 0.2), f * CF(0, 0, -0.5) * A(0, 0, math.rad(126)) * CF(0, 0.65, 0), INK) T.deco(V(0.25, 2.3, 0.2), f * CF(0, 0, -0.55) * A(0, 0, math.rad(78)) * CF(0, 1, 0), INK)
			T.solid(V(9, 0.6, 5), c * CF(0, 4, 6) * A(0.5, 0.2, 0.3), "5A3A24", "Wood") for s = -1, 1, 2 do T.deco(V(0.5, 3.4, 0.5), c * CF(s * 3.6, 2.6, 7) * A(0.5, 0.2, 0.3), "4A2E1C", "Wood") end
			for i = 1, 11 do T.deco(V(1.1, 0.1, 1.5), c * CF(-11 + i * 2, 3 + (i * 5) % 7, 2 + i % 4 * 2) * A(i, i * 2, i * 0.5), i % 3 == 0 and "FFF4C8" or "FFFFFF") end
			K.cyl(1.4, 1.1, c * CF(4, 6, 3) * A(0, 0, 1), hex("40B8D0"), nil, T.m) for i = 1, 5 do K.ball(0.3 + i * 0.06, c * CF(4.8 + i * 0.5, 5.6 - i * 0.4, 3), hex("6A3A24"), nil, T.m) end
		end },
	{ id = "sea", title = "A SEA, THE WRONG WAY UP", color = "9FE8F0", text = "The water is overhead, and it stays there. Fish go by with their backs to you. Somebody lived here who was a long way from everybody, and made friends with all of it by name.",
		build = function(c, T)
			local top = K.cyl(0.5, 46, c * CF(0, 22, 0), hex("1E8AA8"), "Glass", T.m, { Transparency = 0.35, Reflectance = 0.2 }) top.CastShadow = false
			for i = 1, 9 do local a, h = i * 0.7, 5 + i % 4 * 2 for k = 0, 3 do B.ellipsoid(V(1.5 - k * 0.25, h / 3, 1.5 - k * 0.25), ({ "FF7A9A", "FFB04A", "B06AE0" })[i % 3 + 1], c * CF(math.cos(a) * 16, 21 - k * h / 4, math.sin(a) * 14 + 2) * A(k * 0.12, i, k * 0.15), T.m) end end
			for i = 1, 10 do local f = c * CF(math.cos(i * 1.7) * (6 + i % 3 * 3), 9 + i % 5 * 2, math.sin(i * 1.7) * 9 + 3) * A(0, i * 1.7, math.pi) local q = ({ "FF9A3A", "FFE36A", "E05AC0", "6AE0D0" })[i % 4 + 1] B.ellipsoid(V(0.7, 1.1, 2.2), q, f, T.m) T.deco(V(0.15, 1.2, 0.8), f * CF(0, 0, 1.4), q) end
			K.cyl(7, 5, c * CF(0, 3.5, 13), hex("C8A0D8"), "Marble", T.m, { CanCollide = true }) K.cyl(1, 6.4, c * CF(0, 7.4, 13), GOLD, "Metal", T.m) T.deco(V(2.4, 4, 0.3), c * CF(0, 2, 10.5), "4A2A60")
		end },
	{ id = "fair", title = "A CARNIVAL AFTER CLOSING", color = "E0B0F0", text = "Every lamp is on and there's nobody at all. The horns are arranged by size. As you leave, something behind you honks, once, in what might be a friendly way.",
		build = function(c, T)
			for i = 0, 7 do local a = i / 8 * math.pi * 2 T.deco(V(5.4, 0.4, 9), c * CF(0, 13, 9) * A(0, a, 0) * CF(0, -1.6, -4) * A(-0.38, 0, 0), i % 2 == 0 and "7A2AA0" or "F0E8F4", "Fabric") end
			K.cyl(16, 0.8, c * CF(0, 8, 9), hex("E7C94B"), "Metal", T.m) K.ball(1.6, c * CF(0, 16.4, 9), hex("E00707"), nil, T.m)
			for i = 0, 5 do local at = c * CF(-10 + i * 4, 0, 15 - math.abs(i - 2.5)) T.deco(V(0.3, 8, 0.3), at * CF(0, 4, 0), "3A2450", "Metal") K.ball(1.1, at * CF(0, 8.2, 0), hex(({ "FF6A8A", "FFE36A", "6AE0D0" })[i % 3 + 1]), "Neon", T.m, K.NEON) end
			for i = 1, 6 do local h = c * CF(-9 + i * 2.6, 0.5 + i * 0.14, 3) * A(0, i, 0) K.ball(0.5 + i * 0.14, h, hex("B53A3A"), nil, T.m) T.deco(V(0.3 + i * 0.05, 0.3 + i * 0.05, 1 + i * 0.2), h * CF(0, 0, -0.8 - i * 0.1), GOLD, "Metal") B.ellipsoid(V(0.8 + i * 0.12, 0.8 + i * 0.12, 0.7), "E7C94B", h * CF(0, 0, -1.4 - i * 0.2), T.m) end
		end },
}
Drift.SETS, Drift.ALONE = SETS, ALONE
for id, s in L.scenes do assert(SETS[s.set], "Drift: no place for " .. id) end

------------------------------------------------------------------ which one is where
local SCENES, RARES = {}, {}
for id, s in L.scenes do table.insert(s.rare and RARES or SCENES, id) end
table.sort(SCENES) table.sort(RARES)
function Drift.pick(slot, n) -- the n-th thing to drift by a landing: a scene's id, or one of ALONE
	local r = Random.new(n * 31 + slot * 977 + 413)
	local roll = r:NextNumber()
	if roll < EMPTY then return nil, ALONE[(n + slot) % #ALONE + 1] end
	if roll < EMPTY + RARE then return RARES[(n * 3 + slot) % #RARES + 1] end
	local third = math.floor(#SCENES / 3)
	local from = (slot - 1 + n) % 3 * third -- each landing has a third of them, and the thirds go round
	return SCENES[from + r:NextInteger(1, (slot - 1 + n) % 3 == 2 and #SCENES - from or third)]
end

local berths = {}
local function inside(at, r)
	local out = {}
	for _, pl in Players:GetPlayers() do
		local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if root and pl:GetAttribute("Floor") == "dreams" and (root.Position - at).Magnitude < r then table.insert(out, pl) end
	end
	return out
end
local function listen(b, id) -- they say it to whoever is there, and whoever is still there at the end knows about them
	if b.busy then return end
	b.busy = true
	local s, model = L.scenes[id], b.model
	for _, pl in inside(b.c.Position, NEAR) do Net.FX:FireClient(pl, "scene", { mark = b.mark, id = id }) end
	task.delay(#s * LINE + 0.6, function()
		b.busy = false
		if b.model ~= model then return end
		for _, pl in inside(b.c.Position, NEAR) do
			if not Bonds.find(pl, id) then Data.toast(pl, "YOU'VE HEARD THESE TWO BEFORE", "A6FF45", true) end
		end
	end)
end
local function fill(b, id, alone) -- a new bubble comes in
	if b.model then b.model:Destroy() end
	local set = alone or SETS[L.scenes[id].set]
	local m = Instance.new("Model")
	m.Name = "Drifting"
	b.model, b.busy, b.id = m, false, id or alone.id
	m:SetAttribute("Holds", b.id)
	set.build(b.c, kit(m))
	Lands.paint(m)
	b.shell.Color, b.rim.Color, b.lamp.Color = hex(set.color), hex(set.color), hex(set.color):Lerp(PAPER, 0.5)
	TweenService:Create(b.shell, TweenInfo.new(1.5), { Transparency = 0.84 }):Play()
	local look = K.part(V(1, 1, 1), b.c * CF(0, 2.4, id and 9 or 5), PAPER, nil, m, { Transparency = 1 })
	World.prompt(look, "Look round", set.title, 10).Triggered:Connect(function(pl) Net.FX:FireClient(pl, "lore", { title = set.title, text = set.text }) end)
	if id then
		local mark = K.part(V(1, 1, 1), b.c * CF(0, 0.5, 0), PAPER, nil, m, { Transparency = 1 })
		mark.Name = "Scene"
		mark:SetAttribute("Id", id)
		CollectionService:AddTag(mark, "DreamScene")
		b.mark = mark
		local s = L.list[id]
		local function short(q) return Characters.list[q].name:match("^%S+"):upper() end
		World.prompt(mark, "Listen", short(s.a) .. " AND " .. short(s.b), 11).Triggered:Connect(function() listen(b, id) end)
	end
	Lands.lay((b.c * CF(alone and -8 or 12, 0, -7)).Position, m, nil, true)
	m.Parent = workspace.World:WaitForChild("Floor_dreams")
end
local function letGo(b) -- it drifts off, with whoever is in it
	local held = b.id
	for _, pl in inside(b.c.Position, 34) do Data.toast(pl, "THE EDGES ARE GOING SOFT. THIS ONE IS ABOUT TO DRIFT.", "A6FF45") end
	TweenService:Create(b.shell, TweenInfo.new(WARN), { Transparency = 0.05 }):Play()
	task.wait(WARN)
	if b.id ~= held then return end
	for _, pl in inside(b.c.Position, 25) do
		if pl:GetAttribute("Zone") then continue end
		Place(pl.Character, CF(pl:GetAttribute("Safe") or O + V(0, 4, 8)))
		if not Bonds.secret(pl, "adrift") then Data.toast(pl, "YOU WAKE UP SOMEWHERE ELSE", "A6FF45") end
	end
end

------------------------------------------------------------------ the ghosts: who might be at the meeting place, and what they say
local BYE = { "See you around." }
local GHOSTS = {
	aranea = { hello = { "Oh, wonderful, somebody with time. Do you know, nobody ever asks me anything? I have it all prepared.", { "Tell me a story.", "story" }, { "How's Meenah?", "meenah" } },
		story = { "There was a pirate, and a girl who read about her until the book fell apart. The pirate is who I'd have been. The girl was Vriska. I tried to tell her all this once, and she stole my hat.", { "And Meenah?", "meenah" }, tells = "vriska_aranea" },
		meenah = { "She's my best friend. She has never heard the end of a single thing I've said. I've started putting the good part first, and now she leaves even sooner.", { "Tell me a story.", "story" }, tells = "meenah_aranea" } },
	vriska = { hello = { "Well, look who fell asleep. You want something, or are you just going to stand there being alive at me?", { "How's Terezi?", "terezi" }, { "What do you do all day?", "day" } },
		terezi = { "Fine. Great. She's got a clown she goes and hates in secret, and she thinks that nobody can tell. I can tell. It's the bad kind. I'd say something, but I'm dead.", { "That's rough.", "rough" }, tells = "terezi_gamzee" },
		day = { "Treasure hunting. Eight days a week. We haven't found any, which means that there's a lot of it left.", { "How's Terezi?", "terezi" } },
		rough = { "Yeah. Well. Don't tell her I noticed." } },
	nepeta = { hello = { "Hello! I have been watching everybody. It's much easier when you're a ghost. I still keep the wall.", { "Who's on it?", "wall" }, { "Do you miss it?", "miss" } },
		wall = { "Karkat and Terezi! They were nearly a thing for ages. He never said it and she never said it, and I had to paint a question mark. It's my least favourite thing to paint.", { "Do you miss it?", "miss" }, tells = "karkat_terezi" },
		miss = { "I miss hunting. The things here run away nicely, but they don't mean it.", { "Who's on the wall?", "wall" } } },
	feferi = { hello = { "Welcome! I had these put in, you know. The bubbles. I asked the big ones outside very nicely. Is everybody comfortable?", { "You made this?", "made" }, { "Did you have anyone?", "sollux" } },
		made = { "I only asked. Everyone was so sad about dying, and I thought: what if there was somewhere to do it?", { "Did you have anyone?", "sollux" } },
		sollux = { "Sollux. His blood was the wrong colour, and I was going to be Empress, and people kept telling me to mind. I never did mind. He never quite believed it. He'd look at me as if I'd made a mistake adding up.", { "You made this?", "made" }, tells = "feferi_sollux" } },
	rufioh = { hello = { "Hey, doll. Uh. Not in a weird way. I'm just kind of hiding from someone.", { "Who from?", "horuss" }, { "Nice wings.", "wings" } },
		horuss = { "Horuss. He's great. He's really happy. I've been trying to break up with him for, like, a few thousand years, and he keeps thinking it's a surprise party.", { "Nice wings.", "wings" }, tells = "rufioh_horuss" },
		wings = { "Thanks. I got them for dying. That's kind of how it goes with everything I've got.", { "Who are you hiding from?", "horuss" } } },
	tavros = { hello = { "Oh, hi. Were you waiting for somebody else. I can go, if you were waiting for somebody else.", { "No, stay.", "stay" }, { "How have you been?", "been" } },
		stay = { "Oh! Okay. Nobody's ever, uh, said that part before. I didn't prepare anything after it.", { "How have you been?", "been" } },
		been = { "Good, I think. I can walk here. I walked all the way round, and then I did it again, and then I just sat down, because I could also do that." } },
	eridan = { hello = { "Finally. Someone with taste. I've been standin here lookin tragic for hours.", { "What happened?", "what" }, { "Why the scarf?", "scarf" } },
		what = { "I was misunderstood. By everybody. In the same way. At the same time. It's a wonder they managed it.", { "Did you say sorry?", "sorry" }, { "Why the scarf?", "scarf" } },
		scarf = { "It's cold bein dead. An it looks good. Mostly the second one.", { "What happened?", "what" } },
		sorry = { "...No. Is that a thing you can still do from here? No, don't tell me. I'll think about it." } },
	equius = { hello = { "Halt. You may approach. I have already broken two benches today, and would prefer not to be startled.", { "Are you all right?", "ok" }, { "Seen Nepeta?", "nepeta" } },
		ok = { "I am calm. I am extremely calm. I have been given a cup, and I have not broken the cup.", { "Seen Nepeta?", "nepeta" } },
		nepeta = { "She is over there. She thinks that I do not know she is about to jump on me. I am going to be very surprised. It matters to her." } },
	meenah = { hello = { "Sup. You got any gold on you?", { "No.", "no" }, { "What would you do with it?", "gold" } },
		no = { "Then what are you even for. Just kidding. Mostly. Check your pockets, though.", { "What would you do with it?", "gold" } },
		gold = { "Have it. That's the whole plan. You ever just HAVE a thing? Best feeling there is." } },
	latula = { hello = { "Yo! You found the raddest spot in the afterlife. Which is wherever I'm standing.", { "How's Mituna?", "mituna" }, { "Show me a trick.", "trick" } },
		mituna = { "He's good today. He laughed at a thing. I'm going to remember what the thing was and do it every day until it stops working, and then find another one.", { "Show me a trick.", "trick" } },
		trick = { "Did you see that? I did it while you blinked. Sick, right? You've got to be quicker." } },
	kankri = { hello = { "Before we begin, I should like to check whether you consent to being spoken to, and, if so, at what length.", { "Go on, then.", "go" }, { "Briefly.", "brief" } },
		go = { "Thank you. I shall start from the beginning. In the beginning there was a great deal of insensitivity...", { "I've just remembered something.", "bye" } },
		brief = { "I find that word has a troubling history. I have prepared some remarks on it. They are not brief.", { "Go on, then.", "go" } },
		bye = { "They always do. I have remarks about that, too." } },
	meulin = { hello = { "Hello! You have to look at me when you talk! I can't hear you, but I'm very good at faces!", { "(Wave.)", "wave" }, { "(Point at a heart.)", "heart" } },
		wave = { "Hello hello! You have a friendly wave! Some people wave as if they were putting out a fire!", { "(Point at a heart.)", "heart" } },
		heart = { "Yes! I know who likes everybody! I can see it from across the room! No, I'm not telling you who likes you! Look BEHIND you more!" } },
}
Drift.GHOSTS = {}
for id in GHOSTS do table.insert(Drift.GHOSTS, id) end
table.sort(Drift.GHOSTS)
for id, g in GHOSTS do -- into server/Adventure's shape, typed the way they type
	local c = { id = "ghost_" .. id, title = Characters.list[id].name:upper(), color = Characters.list[id].color, start = function() return "hello" end, nodes = {} }
	for key, n in g do
		local choices = {}
		for i = 2, #n do table.insert(choices, { n[i][1], to = n[i][2] }) assert(g[n[i][2]], "Drift: " .. id .. "." .. key .. " leads nowhere") end
		table.insert(choices, BYE)
		c.nodes[key] = { text = R.quirk(id, n[1]), choices = choices, tells = n.tells }
	end
	GHOSTS[id] = c
end
function Drift.ghostAt(n) -- who, if anybody
	local r = Random.new(n * 53 + 7)
	if r:NextNumber() < NOBODY then return nil end
	return Drift.GHOSTS[(n * 5 + r:NextInteger(0, 2)) % #Drift.GHOSTS + 1]
end
local ghost
local function haunt(id)
	if ghost then ghost:Destroy() ghost = nil end
	if not id then return end
	local m = Instance.new("Model")
	m.Name = "Ghost"
	local mark = K.part(V(1, 1, 1), CFrame.lookAt(O + V(-13, 0.5, 4), O + V(0, 0.5, 8)), PAPER, nil, m, { Transparency = 1 })
	mark:SetAttribute("Id", id)
	mark:SetAttribute("Ghost", true)
	m.PrimaryPart = mark
	K.light(mark, hex("CFFFE0"), 14, 0.9)
	CollectionService:AddTag(mark, "DreamScene")
	local c = GHOSTS[id]
	World.prompt(mark, "Talk", c.title, 9).Triggered:Connect(function(pl)
		c.model = m
		Adventure.talk(pl, c)
		Bonds.ghost(pl, id)
	end)
	ghost = m
	m.Parent = workspace.World:WaitForChild("Floor_dreams")
end

------------------------------------------------------------------ build, and the clock that runs it
function Drift.build()
	local floor = workspace.World:WaitForChild("Floor_dreams")
	Bonds.marble("dreams", O + V(-25.5, 0.4, -14.5), floor)
	for slot = 1, 3 do
		local a = (slot - 1) / 3 * math.pi * 2
		local dir = V(math.cos(a), 0, math.sin(a))
		local pos = O + dir * 186 + V(0, 3 - slot * 2, 0)
		local b = { c = CFrame.lookAt(pos, V(O.X, pos.Y, O.Z)) }
		local top = B.part({ Size = V(2, 44, 44), CFrame = b.c * CF(0, -1, 0) * A(0, 0, math.pi / 2), Color = hex("9C90C8"), Material = "Marble", Parent = floor })
		top.Shape = Enum.PartType.Cylinder
		K.island(b.c * CF(0, -1.6, 0), 40, hex("DCD4F0"), hex("3E3462"), Random.new(slot), floor)
		b.shell = K.ball(56, b.c * CF(0, 9, 0), PAPER, "SmoothPlastic", floor, { Transparency = 0.84, CastShadow = false })
		b.rim = K.cyl(0.25, 45, b.c * CF(0, -0.3, 0), PAPER, "Neon", floor, K.NEON)
		b.lamp = K.light(K.part(V(1, 1, 1), b.c * CF(0, 15, -8), PAPER, nil, floor, { Transparency = 1 }), PAPER, 44, 0.5) -- each has its own daylight
		local n = 26
		for k = 0, n do -- the way out to it: it wanders more than the others do, and gets narrower
			local t = k / n
			local at = O + dir * (30 + t * 134) + V(0, (pos.Y - O.Y) * t - 0.2, 0) + b.c.RightVector * math.sin(t * math.pi * 3) * 5
			local w = 5 - t * 1.2
			B.part({ Size = V(w, 0.6, w), CFrame = CF(at) * A(0, a + k * 0.2, 0), Color = k % 2 == 0 and PAPER or hex("6A5AB0"), Material = "Marble", Parent = floor })
		end
		berths[slot] = b
	end
	for slot, b in berths do
		task.spawn(function()
			local late = slot * Drift.STAY / 3
			while true do
				local t = workspace:GetServerTimeNow() + late
				local n = math.floor(t / Drift.STAY)
				local id, alone = Drift.pick(slot, n)
				for _, o in berths do if o ~= b and o.id and o.id == id then id, alone = nil, ALONE[n % #ALONE + 1] end end -- never the same two twice at once
				if not b.held then fill(b, id, alone) end
				local left = (n + 1) * Drift.STAY - t
				task.wait(math.max(left - WARN, 0.1))
				if not b.held and left > WARN then letGo(b) else task.wait(math.min(left, WARN)) end
			end
		end)
	end
	task.spawn(function()
		while true do
			local t = workspace:GetServerTimeNow()
			local n = math.floor(t / Drift.GHOST)
			if not Drift.held then haunt(Drift.ghostAt(n)) end
			task.wait((n + 1) * Drift.GHOST - t + 0.1)
		end
	end)
end

if RunService:IsStudio() then -- for tests: hold a landing or the ghost on one thing
	function Drift.dev(slot, id)
		if slot == "ghost" then Drift.held = id ~= nil haunt(id) return end
		local b = berths[slot]
		if id == "go" then task.spawn(function() letGo(b) b.held = nil end) return end -- held till then, or the clock may refill it halfway
		b.held = true
		local alone
		for _, d in ALONE do if d.id == id then alone = d end end
		fill(b, not alone and id or nil, alone)
	end
	Drift.berths = berths
end
return Drift
