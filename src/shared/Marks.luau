--[[ Everybody's own sign, in strokes: the twelve signs of the zodiac for the trolls, the aspects for the eight kids, and for the four guardians the thing you
would know them by. Letters won't do: a font shows the zodiac as purple emoji boxes and half of the rest as empty squares.
Marks.draw(parent, who, wide, color) fills a square frame with one, in parts of its size, so it stays right however big the frame is; client and server
both use it (a name over a head, a card, the mastery window, the profile). ]]

local An = require(script.Parent.Ancestors)
local Marks = {}

local function arc(cx, cy, rx, ry, from, to, n)
	local t = {}
	for i = 0, n do local a = math.rad(from + (to - from) * i / n) t[i + 1] = { cx + math.cos(a) * rx, cy + math.sin(a) * ry } end
	return t
end
local function round(cx, cy, r, n) return arc(cx, cy, r, r, 0, 360, n or 16) end
local function rays(n, from, to, turn) -- short strokes out of the middle
	local t = {}
	for i = 1, n do local a = math.rad((turn or 0) + i * 360 / n) t[i] = { { math.cos(a) * from, math.sin(a) * from }, { math.cos(a) * to, math.sin(a) * to } } end
	return t
end
local function wave(y, x0, x1)
	local t = {}
	for i = 0, 12 do local k = i / 12 t[i + 1] = { x0 + (x1 - x0) * k, y + math.sin(k * math.pi * 3) * 0.13 } end
	return t
end
local function spiral(turns, r0, r1)
	local t, n = {}, 30
	for i = 0, n do local k = i / n local a, r = k * turns * math.pi * 2, r0 + (r1 - r0) * k t[i + 1] = { math.cos(a) * r, math.sin(a) * r } end
	return t
end
local function with(list, ...) for _, s in { ... } do table.insert(list, s) end return list end

local SIGNS = table.clone(An.signs) -- seven of the twelve are the ancestors'
SIGNS.aries = { arc(-0.42, 0.35, 0.42, 0.45, 200, 0, 10), arc(0.42, 0.35, 0.42, 0.45, -20, 180, 10), { { 0, 0.35 }, { 0, -0.9 } } }
SIGNS.gemini = { arc(0, 1.35, 1, 0.75, 222, 318, 8), arc(0, -1.35, 1, 0.75, 42, 138, 8), { { -0.32, 0.62 }, { -0.32, -0.62 } }, { { 0.32, 0.62 }, { 0.32, -0.62 } } }
SIGNS.cancer = { round(-0.5, 0.18, 0.26, 12), round(0.5, -0.18, 0.26, 12), arc(0.05, 0.1, 0.82, 0.58, 168, 28, 10), arc(-0.05, -0.1, 0.82, 0.58, -12, -152, 10) }
SIGNS.leo = { round(-0.5, -0.2, 0.26, 12), arc(0, 0.36, 0.5, 0.5, 222, 0, 12), { { 0.5, 0.36 }, { 0.42, 0 }, { 0.26, -0.44 }, { 0.36, -0.76 }, { 0.62, -0.8 }, { 0.8, -0.58 } } }
SIGNS.virgo = { { { -0.95, 0.5 }, { -0.8, 0.72 }, { -0.62, 0.5 }, { -0.62, -0.6 } }, { { -0.62, 0.5 }, { -0.42, 0.74 }, { -0.2, 0.5 }, { -0.2, -0.6 } },
	{ { -0.2, 0.5 }, { 0.02, 0.74 }, { 0.24, 0.5 }, { 0.24, -0.5 }, { 0.42, -0.82 }, { 0.7, -0.94 } }, { { 0.24, 0.24 }, { 0.5, 0.4 }, { 0.72, 0.14 }, { 0.6, -0.3 }, { 0.1, -0.86 } } }
SIGNS.breath = { wave(0.5, -0.85, 0.65), wave(0, -0.6, 0.9), wave(-0.5, -0.85, 0.65) }
SIGNS.light = with(rays(8, 0.6, 0.95, 22.5), round(0, 0, 0.4, 14))
SIGNS.time = with(rays(8, 0.62, 0.92), round(0, 0, 0.62, 18), round(0, 0, 0.2, 10))
SIGNS.space = { spiral(2.6, 0.06, 0.88) }
SIGNS.life = { { { 0, -0.9 }, { 0, 0.1 } }, arc(-0.42, 0.1, 0.42, 0.62, 0, 200, 12), arc(0.42, 0.1, 0.42, 0.62, 180, -20, 12), { { -0.4, -0.55 }, { 0, -0.3 }, { 0.4, -0.55 } } }
SIGNS.void = { round(0, 0, 0.66, 18), { { -0.82, -0.82 }, { 0.82, 0.82 } } }
SIGNS.heart = { { { 0, -0.85 }, { -0.62, -0.2 }, { -0.88, 0.22 }, { -0.74, 0.62 }, { -0.4, 0.74 }, { -0.1, 0.58 }, { 0, 0.3 }, { 0.1, 0.58 }, { 0.4, 0.74 }, { 0.74, 0.62 }, { 0.88, 0.22 }, { 0.62, -0.2 }, { 0, -0.85 } } }
SIGNS.hope = { { { 0, 0.92 }, { 0.2, 0.2 }, { 0.92, 0 }, { 0.2, -0.2 }, { 0, -0.92 }, { -0.2, -0.2 }, { -0.92, 0 }, { -0.2, 0.2 }, { 0, 0.92 } } }
SIGNS.shades = { { { -0.96, 0.4 }, { -0.06, 0.24 }, { -0.44, -0.5 }, { -0.96, 0.4 } }, { { 0.96, 0.4 }, { 0.06, 0.24 }, { 0.44, -0.5 }, { 0.96, 0.4 } }, { { -0.06, 0.24 }, { 0.06, 0.24 } } }
SIGNS.wizard = { { { -0.9, -0.6 }, { 0.9, -0.6 } }, { { -0.52, -0.6 }, { -0.06, 0.6 }, { 0.42, 0.86 }, { 0.22, 0.4 }, { 0.52, -0.6 } }, { { -0.42, -0.3 }, { 0.42, -0.3 } } }
SIGNS.globe = { round(0, 0, 0.8, 20), arc(0, 0, 0.34, 0.8, 0, 360, 16), { { -0.8, 0 }, { 0.8, 0 } } }
SIGNS.hat = { { { -0.95, -0.42 }, { 0.95, -0.42 } }, { { -0.56, -0.42 }, { -0.5, 0.42 }, { -0.24, 0.6 }, { 0, 0.46 }, { 0.24, 0.6 }, { 0.5, 0.42 }, { 0.56, -0.42 } }, { { -0.54, -0.12 }, { 0.54, -0.12 } } }

Marks.of = { john = "breath", rose = "light", dave = "time", jade = "space", jane = "life", roxy = "void", dirk = "heart", jake = "hope",
	aradia = "aries", tavros = "taurus", sollux = "gemini", karkat = "cancer", nepeta = "leo", kanaya = "virgo", terezi = "libra", vriska = "scorpio", equius = "sagittarius", gamzee = "capricorn", eridan = "aquarius", feferi = "pisces",
	damara = "aries", rufioh = "taurus", mituna = "gemini", kankri = "cancer", meulin = "leo", porrim = "virgo", latula = "libra", aranea = "scorpio", horuss = "sagittarius", kurloz = "capricorn", cronus = "aquarius", meenah = "pisces",
	bro = "shades", mom = "wizard", grandpa = "globe", dad = "hat" }

function Marks.draw(parent, who, wide, color, z) -- wide: the thickness of a line, as a part of the frame (0.1 is a good one)
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.Size, f.SizeConstraint = "Sign", 1, UDim2.fromScale(1, 1), Enum.SizeConstraint.RelativeXX
	f.AnchorPoint, f.Position, f.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), z or 1
	for _, stroke in SIGNS[Marks.of[who]] do
		for i = 1, #stroke - 1 do
			local a, b = Vector2.new(stroke[i][1], -stroke[i][2]) / 2, Vector2.new(stroke[i + 1][1], -stroke[i + 1][2]) / 2
			local mid, d = (a + b) / 2, b - a
			local l = Instance.new("Frame")
			l.AnchorPoint, l.BorderSizePixel, l.BackgroundColor3, l.ZIndex = Vector2.new(0.5, 0.5), 0, color, z or 1
			l.Position, l.Size, l.Rotation = UDim2.fromScale(0.5 + mid.X, 0.5 + mid.Y), UDim2.fromScale(d.Magnitude + wide * 0.7, wide), math.deg(math.atan2(d.Y, d.X))
			l.Parent = f
		end
	end
	f.Parent = parent
	return f
end
function Marks.show(f, who, wide, color) -- the one sign a frame holds, changed for another only when it is another
	local now = f:FindFirstChild("Sign")
	if f:GetAttribute("Mark") ~= who then
		if now then now:Destroy() now = nil end
		f:SetAttribute("Mark", who)
		if who then now = Marks.draw(f, who, wide, color) end
	end
	for _, l in now and now:GetChildren() or {} do l.BackgroundColor3 = color end
end

do -- self-check: all 36, and nothing outside its square by much
	local n = 0
	for who, id in Marks.of do
		n += 1
		for _, s in assert(SIGNS[id], who) do for _, p in s do assert(math.abs(p[1]) <= 1.1 and math.abs(p[2]) <= 1.1, id) end end
	end
	assert(n == 36, "a sign for each")
end

return Marks
