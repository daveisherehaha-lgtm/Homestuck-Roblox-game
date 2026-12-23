--[[ How the ten who rose carry themselves: a way of flying each, a stance when they've won, the way each of them wakes up (played by client/Transform before
the change itself), and what their traits and their getting up again look like (server/GodTier). ]]

local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local K = require(Shared.Sets)
local As = require(Shared.Ascents)
local Poses = require(script.Parent.Poses)
local S = require(script.Parent.Style)
local Strife = require(script.Parent.Strife)

local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, S.hex
local WHITE = Color3.new(1, 1, 1)
local P, IDLE = Poses.P, Poses.IDLE
local sin, abs = math.sin, math.abs

------------------------------------------------------------------ in the air (held under whatever else they do) and having won
P.fly_john = { RightShoulder = A(2.7, 0, 0.2), LeftShoulder = A(-0.5, 0, -0.35), Waist = A(-0.2, 0, 0), RightHip = A(-0.2, 0, 0), LeftHip = A(0.1, 0, 0), RightKnee = A(-0.9, 0, 0), LeftKnee = A(-0.3, 0, 0), Neck = A(0.2, 0, 0) } -- one fist first
P.fly_rose = { RightShoulder = A(0.35, 0, 0.75), LeftShoulder = A(0.35, 0, -0.75), RightElbow = A(0.7, 0, 0), LeftElbow = A(0.7, 0, 0), RightAnkle = A(-0.6, 0, 0), LeftAnkle = A(-0.6, 0, 0), LeftKnee = A(-0.35, 0, 0) } -- upright, toes down
P.fly_dave = { RightShoulder = A(0.15, 0, -0.12), LeftShoulder = A(0.15, 0, 0.12), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.5, 0, 0), RightHip = A(0.1, 0, 0), RightKnee = A(-0.25, 0, 0), Neck = A(0, 0.25, 0) } -- standing about, but higher
P.fly_jade = { RightShoulder = A(0.5, 0, 1.35), LeftShoulder = A(0.5, 0, -1.35), Waist = A(-0.2, 0, 0), RightKnee = A(-1.3, 0, 0), LeftKnee = A(-1.1, 0, 0), RightHip = A(0.2, 0, 0), Neck = A(0.15, 0, 0.12) } -- arms out like wings, heels up
P.fly_jane = { RightShoulder = A(0.45, 0, -0.45), LeftShoulder = A(0.45, 0, 0.45), RightElbow = A(1.1, 0, 0), LeftElbow = A(1.1, 0, 0), RightHip = A(0.5, 0, 0), RightKnee = A(-0.9, 0, 0), LeftKnee = A(-0.3, 0, 0) } -- hands together
P.fly_roxy = { Waist = A(0.35, 0, 0.12), RightShoulder = A(2.6, 0, 0.7), RightElbow = A(1.9, 0, 0), LeftShoulder = A(2.6, 0, -0.7), LeftElbow = A(1.9, 0, 0), RightHip = A(0.7, 0, 0), LeftHip = A(0.4, 0, 0), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.9, 0, 0) } -- lying back on nothing, hands behind her head
P.fly_dirk = { RightShoulder = A(0.5, 0, -0.55), LeftShoulder = A(0.6, 0, 0.55), RightElbow = A(1.35, 0, 0), LeftElbow = A(1.25, 0, 0), Neck = A(-0.1, 0, 0), LeftKnee = A(-0.2, 0, 0) } -- arms folded, dead straight
P.fly_jake = { RightShoulder = A(1.5, 0, 0.35), LeftShoulder = A(-0.2, 0, -0.6), LeftElbow = A(1.4, 0, 0), RightHip = A(0.9, 0, 0), RightKnee = A(-1.3, 0, 0), LeftHip = A(-0.3, 0, 0), LeftKnee = A(-0.4, 0, 0), Waist = A(0.05, 0, 0) } -- mid-leap, off the cover of something
P.fly_aradia = { RightShoulder = A(-0.25, 0, 0.9), LeftShoulder = A(-0.25, 0, -0.9), Waist = A(0.15, 0, 0), Neck = A(0.3, 0, 0), RightAnkle = A(-0.4, 0, 0), LeftAnkle = A(-0.4, 0, 0) } -- palms open, face up
P.fly_vriska = { RightShoulder = A(-0.1, 0, 0.55), RightElbow = A(1.7, 0, 0), LeftShoulder = A(-0.1, 0, -0.55), LeftElbow = A(1.7, 0, 0), LeftHip = A(0.35, 0, 0), LeftKnee = A(-0.8, 0, 0), Neck = A(-0.12, 0.2, 0), Waist = A(0.08, 0, 0) } -- hands on her hips, looking down at you

local function up(t, y, amount) return CF(0, y + sin(t * 1.6) * amount, 0) end -- off the ground, all of them
IDLE.victory_john = function(t) -- turning over in the air, laughing
	return { Root = up(t, 1.3, 0.25) * A(sin(t * 1.1) * 0.25, 0, sin(t * 0.8) * 0.35), RightShoulder = A(2.8, 0, 0.5 + sin(t * 3) * 0.2), LeftShoulder = A(2.8, 0, -0.5 - sin(t * 3) * 0.2), RightKnee = A(-1.1, 0, 0), LeftKnee = A(-0.4, 0, 0), Neck = A(0.25, sin(t * 1.3) * 0.2, 0) }
end
IDLE.victory_rose = function(t) -- one hand out, as if it had just been put there
	return { Root = up(t, 0.8, 0.1), RightShoulder = A(1.35, 0, 0.35), RightElbow = A(0.35 + sin(t * 1.2) * 0.08, 0, 0), LeftShoulder = A(-0.2, 0, -0.2), LeftElbow = A(0.9, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.6, 0, 0), LeftKnee = A(-0.4, 0, 0), Neck = A(0.12, -0.2, 0) }
end
IDLE.victory_dave = function(t) -- a nod. That's all you're getting
	return { Root = up(t, 0.5, 0.05), RightShoulder = A(0.5, 0, -0.55), LeftShoulder = A(0.6, 0, 0.55), RightElbow = A(1.35, 0, 0), LeftElbow = A(1.25, 0, 0), Neck = A(-0.05 - math.max(0, sin(t * 1.5)) ^ 6 * 0.3, 0.3, 0), Waist = A(0.05, 0.2, 0) }
end
IDLE.victory_jade = function(t) -- spinning slowly with her arms out
	return { Root = up(t, 1, 0.2) * A(0, (t * 1.1) % (math.pi * 2), 0), RightShoulder = A(0.3, 0, 1.45), LeftShoulder = A(0.3, 0, -1.45), RightKnee = A(-1.2, 0, 0), LeftKnee = A(-0.2, 0, 0), Neck = A(0.3, 0, sin(t) * 0.15), Waist = A(0.1, 0, 0) }
end
IDLE.victory_jane = function(t) -- hands clasped, then a wave
	local w = math.max(0, sin(t * 0.7))
	return { Root = up(t, 0.7, 0.12), RightShoulder = A(0.45 + w * 2.1, 0, -0.45 + w * 0.9), RightElbow = A(1.2 - w * 0.6, 0, sin(t * 7) * 0.3 * w), LeftShoulder = A(0.45, 0, 0.45), LeftElbow = A(1.2, 0, 0), RightKnee = A(-0.7, 0, 0), Neck = A(0.1, 0, sin(t * 1.4) * 0.12) }
end
IDLE.victory_roxy = function(t) -- two finger guns
	local b = abs(sin(t * 2.2))
	return { Root = up(t, 0.9, 0.15) * A(0.12, 0, 0), RightShoulder = A(1.45 + b * 0.25, 0, 0.25), LeftShoulder = A(1.45 + b * 0.25, 0, -0.25), RightElbow = A(0.25, 0, 0), LeftElbow = A(0.25, 0, 0), Waist = A(0.15, sin(t * 1.1) * 0.25, 0), Neck = A(0.1, sin(t * 1.1) * -0.2, 0.15), LeftHip = A(0.6, 0, 0), LeftKnee = A(-1, 0, 0) }
end
IDLE.victory_dirk = function(t) -- a hand to the shades, side on
	return { Root = up(t, 0.6, 0.06), Waist = A(0, 0.5, 0), RightShoulder = A(1.5, 0, -0.35), RightElbow = A(2.1 + sin(t * 1.3) * 0.05, 0, 0), LeftShoulder = A(-0.3, 0, -0.15), Neck = A(-0.18, -0.35, 0), LeftKnee = A(-0.25, 0, 0) }
end
IDLE.victory_jake = function(t) -- foot up on a rock that isn't there
	return { Root = up(t, 0.7, 0.1), RightHip = A(1.2, 0, 0), RightKnee = A(-1.3, 0, 0), RightShoulder = A(0.5, 0, 0.6), RightElbow = A(1.6, 0, 0), LeftShoulder = A(2.9, 0, -0.25), Neck = A(0.2, 0.2, 0), Waist = A(0.12 + sin(t * 1.6) * 0.03, 0, 0) }
end
IDLE.victory_aradia = function(t) -- this is the best thing that has ever happened. So was the last one
	return { Root = up(t, 1.4, 0.3), RightShoulder = A(0.4 + sin(t * 1.2) * 0.15, 0, 1.2), LeftShoulder = A(0.4 + sin(t * 1.2) * 0.15, 0, -1.2), RightElbow = A(0.6, 0, 0), LeftElbow = A(0.6, 0, 0), Neck = A(0.35, 0, sin(t * 0.8) * 0.12), Waist = A(0.2, 0, 0), RightKnee = A(-0.5, 0, 0) }
end
IDLE.victory_vriska = function(t) -- rolling something in one hand, counting it in her head
	return { Root = up(t, 1, 0.1), LeftShoulder = A(-0.1, 0, -0.55), LeftElbow = A(1.7, 0, 0), RightShoulder = A(1.1 + sin(t * 4.4) * 0.12, 0, 0.3), RightElbow = A(1.2 + sin(t * 4.4 + 1) * 0.2, 0, 0), Neck = A(-0.1, 0.25, 0.1), Waist = A(0.12, -0.15, 0), RightHip = A(0.3, 0, 0), RightKnee = A(-0.7, 0, 0) }
end
for _, id in As.order do
	assert(P["fly_" .. id] and IDLE["victory_" .. id], "how " .. id .. " flies and wins")
	P["god_" .. id] = IDLE["victory_" .. id](0.6) -- the same held still, for a page or a reveal
end

------------------------------------------------------------------ waking up: x is client/Transform's kit; this has GT_PRE seconds before the change
local G = {}
local wake = {}
G.PRE = 1.6
local function after(x, t, f) task.delay(t, function() if x.alive then f() end end) end -- not x.at: that one waits for the change
function wake.john(x) -- the wind gets there first
	local pale = hex("BFE8FF")
	for i = 0, 2 do after(x, i * 0.3, function() x.swirl({ n = 9, r = 2 + i * 1.1, h = 9 + i * 3, dur = 1.6 - i * 0.2, speed = 2.4, rise = 1.2, color = i % 2 == 0 and pale or x.col, size = V(0.07, 0.07, 2.2 + i * 0.7) }) x.snd("whoosh", 0.4 + i * 0.12, 0.7 + i * 0.15) end) end
end
function wake.rose(x) -- every ray there is, and then only the one
	for i = 0, 9 do after(x, i * 0.09, function() local a = i * 2.4 x.beam(V(math.cos(a) * 14, 16, math.sin(a) * 14), V(0, 0.5, 0), i % 2 == 0 and hex("FFE9A8") or hex("FFB46A"), 0.18, 0.5, true) x.snd("ping", 0.25, 0.8 + i * 0.1) end) end
	after(x, 1.05, function() x.beam(V(0, 22, 0), V(0, 4.2, 0), hex("FFF0B0"), 0.9, 0.7, true) x.ring(12, hex("FFE9A8"), 0.6, -2.7) x.flash(2.2, WHITE, 0.4, V(0, 4.2, 0)) end) -- it stops above her head: a pillar round her was a white screen
end
function wake.dave(x) -- twelve strokes, each with one of him in it
	for i = 0, 5 do after(x, i * 0.2, function()
		x.snd("tick", 0.8, i % 2 == 0 and 0.9 or 0.7)
		local a = i / 6 * math.pi * 2
		x.beam(V(0, -2.6, 0), V(math.sin(a) * 9, -2.6, -math.cos(a) * 9), hex("E00707"), 0.3, 0.8)
		x.after(V(math.sin(a) * 5, 0, -math.cos(a) * 5), hex("E00707"), 0.7, -a)
	end) end
	after(x, 1.2, function() x.ring(18, hex("E00707"), 0.6, -2.7) end)
end
function wake.jade(x) -- small green suns. The cubes round her are her own sequence's
	for i = 0, 3 do after(x, 0.2 + i * 0.3, function() local a = i * 1.7 x.flash(1.6 + i * 0.5, hex("7DFF4A"), 0.35, V(math.cos(a) * 4, 1 + i * 0.6, math.abs(math.sin(a)) * 4)) x.snd("lightning", 0.35, 1.3 + i * 0.1) end) end
	after(x, 1.2, function() x.ring(22, hex("4AC925"), 0.6, 0.5, 0.15) end)
end
function wake.jane(x) -- something grows
	for i = 0, 5 do after(x, i * 0.16, function() local a = i / 6 * math.pi * 2 x.beam(V(math.cos(a) * 3.4, -2.9, math.sin(a) * 3.4), V(math.cos(a) * 2.4, 2 + i % 3, math.sin(a) * 2.4), hex("4EC46A"), 0.28, 1.1, true) x.flash(1.8, hex(i % 2 == 0 and "FF8FB8" or "8AF0E0"), 0.8, V(math.cos(a) * 2.4, 2 + i % 3, math.sin(a) * 2.4)) x.snd("spring", 0.25, 0.8 + i * 0.12) end) end
	x.motes(18, hex("8AF07A"), false, 6, 1.4, 0.28)
end
function wake.roxy(x) -- a hole in the page, and her on the wrong side of it
	x.highlight(hex("100A1C"), 0.15, 1.5)
	x.cubes({ n = 12, r = 5.5, h = 6, dur = 1.5, speed = 0.8, size = 0.55, color = hex("140E22"), material = "SmoothPlastic", converge = true })
	x.snd("bass", 0.7, 0.35)
	for i = 0, 2 do after(x, 0.3 + i * 0.3, function() x.ring(9 - i * 2, hex("FF6FF2"), 0.5, -1 + i * 1.4, 0.1) end) end
	after(x, 1.25, function() x.flash(4.5, hex("100A1C"), 0.4) x.snd("snap", 0.6, 1.4) end)
end
function wake.dirk(x) -- cut, and cut, and what is left is him
	for i = 0, 4 do after(x, i * 0.2, function() x.slash(-60 + i * 37, i % 2 == 0 and hex("FF2A6A") or hex("F2A400"), 8, 0.4, 0.4 + i % 2 * 0.6, 0.6) x.after(V((i % 2 == 0 and -1 or 1) * (2.5 + i * 0.5), 0, 1), hex("F2A400"), 0.6) x.snd("slash", 0.5, 0.8 + i * 0.12) end) end
	after(x, 1.1, function() x.text("♥", hex("FF2A6A"), V(0, 4, 0), 0.9, 60) x.shards(10, hex("FF2A6A"), 10, 0.45, 0.7, 0.5) end)
end
function wake.jake(x) -- it believes in him back
	x.motes(30, hex("FFF1A8"), true, 13, 1.3, 0.4)
	x.snd("ping", 0.5, 0.6)
	after(x, 0.6, function() x.ring(10, hex("FFF1A8"), 0.6, 0.5, 0.2) x.ring(14, WHITE, 0.7, 0.5, 0.1) end)
	after(x, 1.15, function() x.flash(10, hex("FFFBE0"), 0.5) x.pillar(hex("FFF1A8"), 0.9, 9) x.snd("lightning", 0.6, 0.7) x.shake(0.6) end)
end
function wake.aradia(x) -- everything stops. Bits of what she used to be hang in it, and then go the other way
	x.shards(12, hex("A10000"), 9, 0.5, 1.5, 0.3, "SmoothPlastic")
	x.snd("tick", 0.9, 0.5)
	x.grade({ Saturation = -0.7, Contrast = 0.2 }, 0.2)
	after(x, 0.7, function() x.motes(20, hex("FF3A6A"), true, 8, 0.7, 0.35) x.ring(12, hex("FF3A6A"), 0.6, -2.7) x.snd("tick", 0.9, 0.7) x.grade({ Saturation = 0.1, Contrast = 0.1 }, 0.4) end)
end
function wake.vriska(x) -- all of them. All eight of them
	for i = 0, 7 do after(x, i * 0.13, function() local a = i / 8 * math.pi * 2 x.text("8", hex("2AB8F0"), V(math.cos(a) * 4.4, 0.5 + i % 2 * 1.4, math.sin(a) * 4.4), 0.9, 48) x.snd("ping", 0.4, 0.7 + i * 0.1) end) end
	after(x, 1.15, function() x.ring(20, hex("2AB8F0"), 0.6, -2.7) x.flash(3.5, hex("2AB8F0"), 0.35) end)
end
for _, id in As.order do assert(wake[id], "how " .. id .. " wakes up") end
function G.wake(x, id) if wake[id] then wake[id](x) end end

------------------------------------------------------------------ in a session: handlers for client/FX. T: its tools
function G.handlers(T)
	local out = {}
	local function say(pos, word, color) -- lettered over the spot
		local p = T.fxPart({ Size = V(0.2, 0.2, 0.2), CFrame = CF(pos), Transparency = 1 })
		Debris:AddItem(p, 1.2)
		T.shout(p, 4, word, color, 1.7, 0.8)
	end
	local gift = {} -- each trait shows itself where it happens, briefly
	function gift.john(d) Strife.play("Breath", d.pos, hex("BFE8FF"), 11, 1, 1.4) end
	function gift.dave(d) say(d.pos, "-1s", "E00707") end
	function gift.roxy(d) say(d.pos, "NOWHERE", "FF6FF2") end
	function gift.vriska(d) say(d.pos, "8!", "2AB8F0") end
	function gift.jane(d) Strife.play("Life", d.pos, hex("5AF08A"), 4, 0.6, 0.6) end
	function gift.aradia(d) -- it gets one more in
		local p = T.fxPart({ Shape = Enum.PartType.Ball, Size = V(2.2, 2.2, 2.2), CFrame = CF(d.pos), Color = "A10000", Material = "Neon", Transparency = 0.35 })
		T.tween(p, 0.35, { CFrame = CF(d.to), Size = V(1, 1, 1) })
		Debris:AddItem(p, 0.38)
	end
	function out.gift(d) if gift[d.id] then gift[d.id](d) end end
	function out.cdcut(d) T.FX.ui.cooldownCut(d.slot, d.by) end
	function out.godrise(d) -- neither heroic nor just
		local char = d.char
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local c = Characters.list[d.id]
		local col = hex(c.color):Lerp(WHITE, 0.25)
		Poses.play(char, "god_" .. d.id, 1.6, true)
		Strife.sigil(Strife.aspect(char), CF(root.Position - V(0, 2.8, 0)) * A(math.pi / 2, 0, 0), 11, col, 1.4)
		Strife.play(Strife.aspect(char), root.Position, col, 14, 1.2, 1.6)
		local beam = T.fxPart({ Shape = Enum.PartType.Cylinder, Size = V(90, 7, 7), CFrame = CF(root.Position + V(0, 40, 0)) * A(0, 0, math.pi / 2), Color = "#" .. col:ToHex(), Material = "Neon", Transparency = 0.4 })
		T.tween(beam, 1, { Size = V(90, 0.2, 0.2), Transparency = 1 })
		Debris:AddItem(beam, 1.1)
		local h = S.new("Highlight", { FillColor = col, FillTransparency = 0.2, OutlineColor = WHITE, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = char })
		T.tween(h, 1.4, { FillTransparency = 1, OutlineTransparency = 1 })
		Debris:AddItem(h, 1.5)
		Strife.sound("thunder", 0.6, 1.2)
		if char == game:GetService("Players").LocalPlayer.Character then T.FX.ui.title("NOT YET", "Neither heroic nor just", c.color, 2.2) end
	end
	return out
end
-- The stance a win puts somebody in (client/UI).
function G.victory(char)
	local id = char and char:GetAttribute("Form") == "GT" and char:GetAttribute("CharId")
	return id and IDLE["victory_" .. id] and "victory_" .. id or "victory"
end
return G
