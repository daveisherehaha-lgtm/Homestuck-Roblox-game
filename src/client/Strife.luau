--[[ How each aspect hits, casts and finishes. Presentation only: the server has already decided every outcome.
One small shard engine and twelve styles, so Breath curls, Time ticks, Rage spikes and Void swallows. FX.luau calls
Strife.play / sigil / panel; nothing here knows about damage. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Characters = require(Shared.Characters)
local S = require(script.Parent.Style)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)

local Strife = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local folder = Instance.new("Folder")
folder.Name = "HS_Strife"
folder.Parent = workspace

-- Roblox's own sound library (the same files the transformations use)
local SND = { whoosh = 12222095, swoosh = 12222200, slash = 12222216, lunge = 12222208, thunder = 12222030, lightning = 12222019, glass = 12222005,
	ping = 12221990, bass = 12221944, collide = 12221984, hit = 12222046, kerplunk = 12222054, snap = 12222140, tick = 12222183, spring = 12222124, shot = 12222084 }
function Strife.sound(name, vol, pitch)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.SoundGroup = "rbxassetid://" .. SND[name], vol or 0.4, (pitch or 1) * (0.94 + math.random() * 0.12), Audio.group
	s.Parent = SoundService
	s:Play()
	Debris:AddItem(s, 4)
end

-- move: how the shards travel. petals: the aspect's own spirograph. cast / hit: { sound, pitch }
local STYLE = {
	Breath = { move = "spiral", size = V(0.16, 0.16, 2.8), n = 10, petals = 5, cast = { "whoosh", 1.25 }, hit = { "swoosh", 1.2 } },
	Light = { move = "ray", size = V(0.18, 0.18, 3.6), n = 10, petals = 8, cast = { "ping", 1.3 }, hit = { "ping", 1.7 } },
	Time = { move = "orbit", size = V(0.3, 1, 0.3), n = 12, petals = 12, gear = true, cast = { "tick", 0.8 }, hit = { "tick", 1.3 } },
	Space = { move = "orbit", size = V(0.8, 0.8, 0.8), ball = true, n = 8, petals = 6, cast = { "bass", 1.2 }, hit = { "kerplunk", 0.8 } },
	Heart = { move = "rise", glyph = "♥", n = 7, petals = 2, cast = { "spring", 1.1 }, hit = { "slash", 1.2 } },
	Void = { move = "implode", size = V(0.8, 0.8, 0.8), n = 10, petals = 3, dark = true, cast = { "bass", 0.7 }, hit = { "collide", 0.7 } },
	Life = { move = "rise", size = V(0.5, 0.1, 1.1), n = 12, petals = 7, cast = { "spring", 0.8 }, hit = { "snap", 0.9 } },
	Hope = { move = "ray", size = V(0.3, 0.3, 4.6), n = 8, petals = 4, pale = true, cast = { "lightning", 1.4 }, hit = { "shot", 1.4 } },
	Doom = { move = "fall", size = V(0.8, 0.8, 0.8), n = 10, petals = 9, dark = true, cast = { "thunder", 0.8 }, hit = { "collide", 0.9 } },
	Mind = { move = "ray", size = V(0.12, 1.2, 2.2), n = 8, petals = 10, glass = true, cast = { "glass", 1.2 }, hit = { "glass", 1.5 } },
	Blood = { move = "fall", size = V(0.5, 0.5, 0.5), ball = true, n = 12, petals = 11, cast = { "kerplunk", 0.7 }, hit = { "slash", 0.8 } },
	Rage = { move = "spike", size = V(0.6, 0.6, 4.2), n = 9, petals = 3, cast = { "thunder", 1.2 }, hit = { "hit", 0.8 } },
}
for _, id in Characters.order do -- a typo in a classpect would silently lose someone their effects
	local word = Characters.list[id].classpect:match(" of (%a+)$")
	assert(not word or STYLE[word], id .. " has an unknown aspect: " .. tostring(word))
end

function Strife.aspect(char)
	local who = char and Characters.list[char:GetAttribute("CharId") or ""]
	return who and who.classpect:match(" of (%a+)$") or nil
end

local function tween(o, t, props, style, dir)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play()
end

local live = 0 -- shards in the air: a busy four-player fight must not become a slideshow
local function shard(st, at, color, scale, life)
	live += 1
	task.delay(life, function() live -= 1 end)
	if st.glyph then
		local p = K.part(V(0.1, 0.1, 0.1), at, color, nil, folder, { Transparency = 1, CastShadow = false })
		local bb = Instance.new("BillboardGui")
		bb.Size, bb.LightInfluence, bb.Parent = UDim2.fromScale(1.8 * scale, 1.8 * scale), 0, p
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.TextScaled, t.Text, t.TextColor3, t.Font = UDim2.fromScale(1, 1), 1, true, st.glyph, color, Enum.Font.GothamBold
		t.TextStrokeTransparency, t.TextStrokeColor3, t.Rotation, t.Parent = 0, Color3.new(1, 1, 1), math.random(-25, 25), bb
		tween(t, life, { TextTransparency = 1, TextStrokeTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		Debris:AddItem(p, life)
		return p
	end
	local dark = st.dark and math.random() < 0.6
	local c = dark and Color3.fromRGB(16, 12, 24) or (st.pale and color:Lerp(Color3.new(1, 1, 1), 0.6) or color:Lerp(Color3.new(1, 1, 1), math.random() * 0.35))
	local p = K.part(st.size * scale, at, c, (dark or st.glass) and "SmoothPlastic" or "Neon", folder, { CastShadow = false, Transparency = st.glass and 0.25 or 0 })
	if st.ball then p.Shape = Enum.PartType.Ball end
	tween(p, life, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
	Debris:AddItem(p, life)
	return p
end

-- reach: how far it spreads in studs. scale: how big each shard is.
function Strife.play(aspect, pos, color, reach, scale, count)
	local st = STYLE[aspect]
	if not st or live > 150 then return end
	local n = math.clamp(math.floor(st.n * (count or 1)), 3, 26)
	local spin = math.random() * 6
	for i = 1, n do
		local a = i / n * math.pi * 2 + spin
		local dir = V(math.cos(a), 0, math.sin(a))
		local life = 0.35 + math.random() * 0.25
		if st.move == "ray" then
			local up = V(dir.X, math.random() * 1.4 - 0.3, dir.Z).Unit
			local p = shard(st, CFrame.lookAt(pos + up * reach * 0.2, pos + up * 9), color, scale, life)
			tween(p, life, { CFrame = CFrame.lookAt(pos + up * reach, pos + up * (reach + 9)), Size = st.size * scale * V(0.2, 0.4, 1.6) }, Enum.EasingStyle.Quart)
		elseif st.move == "spike" then
			local up = V(dir.X, 0.55, dir.Z).Unit
			local to = st.size * scale * V(1, 1, 1 + reach * 0.12)
			local p = shard(st, CFrame.lookAt(pos, pos + up), color, scale * 0.2, life)
			tween(p, 0.12, { CFrame = CFrame.lookAt(pos + up * reach * 0.6, pos + up * 99), Size = to }, Enum.EasingStyle.Back)
		elseif st.move == "implode" then
			local from = pos + V(dir.X, math.random() - 0.4, dir.Z) * reach
			local p = shard(st, CF(from) * A(a, i, 0), color, scale, life)
			tween(p, life * 0.9, { CFrame = CF(pos) * A(i, a, 2), Size = V(0.1, 0.1, 0.1) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		elseif st.move == "rise" then
			local p = shard(st, CF(pos + dir * reach * 0.5 * math.random()) * A(i, a, 0), color, scale, life + 0.25)
			tween(p, life + 0.25, { CFrame = CF(pos + dir * reach * 0.8 + V(0, reach * (0.4 + math.random() * 0.6), 0)) * A(a * 2, i, 1) }, Enum.EasingStyle.Sine)
		elseif st.move == "fall" then
			local top = pos + dir * reach * (0.3 + math.random() * 0.7) + V(0, 2 + math.random() * reach * 0.5, 0)
			local p = shard(st, CF(pos) * A(i, a, 0), color, scale, life + 0.2)
			tween(p, 0.16, { CFrame = CF(top) * A(a, i, 0) })
			task.delay(0.16, tween, p, life, { CFrame = CF(V(top.X, pos.Y - 2.4, top.Z)) * A(0, a, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		else -- spiral and orbit: stepped round in three arcs, because a tween only knows straight lines
			local p = shard(st, CF(pos + dir * reach * 0.3), color, scale, life + 0.2)
			local climbs = st.move == "spiral"
			task.spawn(function()
				for q = 1, 3 do
					local b = a + q * 0.9
					local out = V(math.cos(b), 0, math.sin(b)) * reach * (climbs and 0.3 + q * 0.2 or 0.8)
					local to = pos + out + V(0, climbs and q * reach * 0.22 or 0, 0)
					tween(p, 0.17, { CFrame = CFrame.lookAt(to, to + V(-math.sin(b), climbs and 0.3 or 0, math.cos(b))) }, Enum.EasingStyle.Linear)
					task.wait(0.17)
				end
			end)
		end
	end
	if st.gear and reach > 5 then
		local g = K.gear(CF(pos - V(0, 1.6, 0)) * A(math.pi / 2, 0, 0), reach * 1.3, color, Color3.fromRGB(30, 14, 14), folder, 0.3)
		for _, p in g:GetChildren() do p.Material, p.CastShadow = Enum.Material.Neon, false tween(p, 0.7, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In) end
		local home, t0, conn = g:GetPivot(), os.clock(), nil
		conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			if t > 0.7 then conn:Disconnect() g:Destroy() return end
			g:PivotTo(home * A(0, 0, math.floor(t * 12) * 0.26)) -- it ticks, it does not glide
		end)
	end
end

function Strife.voice(aspect, kind, vol) -- kind: "cast" | "hit"
	local s = STYLE[aspect] and STYLE[aspect][kind]
	if s then Strife.sound(s[1], vol, s[2]) end
end

-- The aspect's spirograph, drawn on the ground (or wherever cf says), turning as it opens and thins out.
function Strife.sigil(aspect, cf, r, color, dur)
	local st = STYLE[aspect]
	if not st then return end
	local core = K.spirograph(cf, r * 0.6, r * 0.4, math.max(st.petals, 3), math.max(0.12, r * 0.02), color, 0.05, folder)
	tween(core, dur, { CFrame = cf * A(0, 0, 2.4) })
	for _, b in core:GetChildren() do
		if b:IsA("Beam") then tween(b, dur, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In) end
	end
	Debris:AddItem(core, dur)
end

-- Black and white squares knocked out of the world where something died.
function Strife.checks(pos, n, reach)
	for i = 1, n do
		local s = 0.35 + math.random() * 0.5
		local a = i / n * 6.28
		local p = K.part(V(s, 0.12, s), CF(pos), i % 2 == 0 and K.PAPER or K.INK, nil, folder, { CastShadow = false })
		local to = pos + V(math.cos(a), 0.5 + math.random() * 0.9, math.sin(a)) * reach * (0.5 + math.random() * 0.5)
		tween(p, 0.55, { CFrame = CF(to) * A(math.random() * 9, math.random() * 9, 0) }, Enum.EasingStyle.Quart)
		tween(p, 0.6, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		Debris:AddItem(p, 0.62)
	end
end

------------------------------------------------------------------ comic lettering
-- Damage as it would be lettered on the page: big, tilted, popping out of a starburst when it matters.
local said = {} -- the last few numbers: { t, where on the screen }, so that two at once stand one above the other
local running = setmetatable({}, { __mode = "k" }) -- who was hit -> the number still standing over them
function Strife.number(anchor, n, crit, color, w, who) -- w: how hard the blow was (1 to 2.6): heavier is bigger. who: quick blows to the same one add up in one number
	local r = who and running[who]
	if r and not crit and os.clock() - r.t < 0.32 and os.clock() - r.born < 0.5 and r.label.Parent then
		r.n += n
		r.t = os.clock()
		r.label.Text, r.label.TextSize = tostring(r.n), math.min(r.label.TextSize + 3, 46)
		r.label.TextTransparency, r.line.Transparency = 0, 0
		r.pop.Scale = 1.35
		tween(r.pop, 0.14, { Scale = 1 }, Enum.EasingStyle.Back)
		r.fade()
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.AlwaysOnTop, bb.MaxDistance = UDim2.fromOffset(170, 90), true, 120
	local at = V(math.random() * 3 - 1.5, 2.6 + math.random(), 0)
	if anchor:IsA("BasePart") then
		local cam, t = workspace.CurrentCamera, os.clock()
		for i = #said, 1, -1 do if t - said[i][1] > 0.4 then table.remove(said, i) end end
		local spot = cam:WorldToViewportPoint(anchor.Position + at)
		for _ = 1, 4 do
			local near = false
			for _, o in said do if math.abs(o[2].X - spot.X) < 56 and math.abs(o[2].Y - spot.Y) < 32 then near = true break end end
			if not near then break end
			at += V(0, 1.7, 0)
			spot = cam:WorldToViewportPoint(anchor.Position + at)
		end
		table.insert(said, { t, spot })
	end
	bb.StudsOffsetWorldSpace = at
	local tilt = math.random(-12, 12)
	local fade = {}
	if crit then
		for i = 0, 2 do -- three squares make a twelve-pointed star
			local f = Instance.new("Frame")
			f.AnchorPoint, f.Position, f.Size, f.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(58, 58), tilt + i * 30
			f.BackgroundColor3, f.BorderSizePixel, f.Parent = color, 0, bb
			table.insert(fade, f)
		end
	end
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.Rotation, t.ZIndex = UDim2.fromScale(1, 1), 1, crit and n .. "!" or tostring(n), tilt, 2
	t.FontFace, t.TextSize, t.TextColor3 = S.COMIC, crit and 50 or math.floor(24 + 9 * math.clamp(w or 1, 0.4, 2.2)), Color3.new(1, 1, 1)
	local line = Instance.new("UIStroke")
	line.Thickness, line.Color, line.Parent = crit and 4 or 3, Color3.fromRGB(9, 9, 16), t
	local pop = Instance.new("UIScale")
	pop.Scale, pop.Parent = crit and 2 or 1.5, bb
	t.Parent, bb.Parent = bb, anchor
	tween(pop, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
	tween(bb, 0.75, { StudsOffsetWorldSpace = at + V(0, 2.2, 0) })
	local turn = 0
	local function leave()
		turn += 1
		local mine = turn
		task.delay(0.35, function()
			if turn ~= mine then return end
			tween(t, 0.35, { TextTransparency = 1 })
			tween(line, 0.35, { Transparency = 1 })
			for _, f in fade do tween(f, 0.25, { BackgroundTransparency = 1 }) end
		end)
	end
	leave()
	if who and not crit then running[who] = { n = n, t = os.clock(), born = os.clock(), label = t, line = line, pop = pop, fade = leave } end
end

------------------------------------------------------------------ ultimates: the page tears into panels
local gui = Instance.new("ScreenGui")
gui.Name, gui.ScreenInsets, gui.DisplayOrder, gui.ResetOnSpawn = "HSStrife", Enum.ScreenInsets.None, 40, false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function checkers(parent, n, y, color) -- a running strip of squares along a panel's torn edge
	for i = 0, n do
		if i % 2 == 0 then new("Frame", { Size = UDim2.fromScale(1 / n, 0.1), Position = UDim2.fromScale(i / n, y), BackgroundColor3 = color, BorderSizePixel = 0 }, parent) end
	end
end

local function aside(by) -- how many pages and cards are up: client/Pester steps aside for them
	local me = Players.LocalPlayer
	local n = (me:GetAttribute("Paged") or 0) + by
	me:SetAttribute("Paged", n > 0 and n or nil)
end

-- Two slabs slam in above and below, leaving a slit for whatever the camera is doing. o: { big, small, color, hold }.
-- Returns a function that clears the page early (skipped cinematics).
function Strife.page(o)
	local color = o.color
	local dark = color:Lerp(S.P.void, 0.82)
	local slabs = {}
	for s = -1, 1, 2 do
		local f = new("Frame", { AnchorPoint = Vector2.new(0.5, s == -1 and 1 or 0), Size = UDim2.fromScale(1.3, 0.6), Position = UDim2.fromScale(0.5 + s * 1.2, s == -1 and 0.27 or 0.73),
			BackgroundColor3 = dark, BorderSizePixel = 0, Rotation = -5 }, gui)
		new("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, s == -1 and 1 or 0, s == -1 and -8 or 0), BackgroundColor3 = S.P.paper, BorderSizePixel = 0 }, f)
		new("Frame", { Size = UDim2.new(1, 0, 0, 5), Position = UDim2.new(0, 0, s == -1 and 1 or 0, s == -1 and -18 or 13), BackgroundColor3 = color, BorderSizePixel = 0 }, f)
		checkers(f, 34, s == -1 and 0.8 or 0.1, color:Lerp(S.P.void, 0.6))
		tween(f, 0.16, { Position = UDim2.fromScale(0.5, s == -1 and 0.27 or 0.73) }, Enum.EasingStyle.Quart)
		slabs[s] = f
	end
	local big = new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.2), Position = UDim2.fromScale(0.5, 0.84), BackgroundTransparency = 1, Rotation = -5, ZIndex = 3,
		Text = o.big:upper(), TextColor3 = S.P.paper, FontFace = S.COMIC, TextScaled = true }, gui)
	new("UIStroke", { Thickness = 6, Color = color }, big)
	local pop = new("UIScale", { Scale = 2.4 }, big)
	local small = new("TextLabel", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromScale(0.6, 0.07), Position = UDim2.fromScale(0.06, 0.13), BackgroundTransparency = 1, Rotation = -5, ZIndex = 3,
		Text = o.small:upper(), TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.45), FontFace = S.COMIC, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left }, gui)
	tween(pop, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	local done = false
	aside(1)
	local function finish() -- one pale frame, then the page is gone
		if done then return end
		done = true
		aside(-1)
		if Settings.values.flashes then
			local w = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.7), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 5 }, gui)
			tween(w, 0.25, { BackgroundTransparency = 1 })
			Debris:AddItem(w, 0.3)
		end
		big:Destroy()
		small:Destroy()
		for s, f in slabs do
			tween(f, 0.18, { Position = UDim2.fromScale(0.5, s == -1 and -0.2 or 1.2) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(f, 0.2)
		end
	end
	task.delay(o.hold, finish)
	return finish
end

-- mine: the whole page round the close-up the camera is taking.
-- Everyone else gets a small card in the corner: their fight must stay visible.
function Strife.panel(d, mine, who)
	local color = B.hex(d.color)
	if not mine then
		local f = new("Frame", { Size = UDim2.fromOffset(270, 54), Position = UDim2.new(1, 20, 0, 150), BackgroundColor3 = S.P.void, BorderSizePixel = 0, Rotation = -2 }, gui)
		S.border(S.P.paper, 2).Parent = f
		new("Frame", { Size = UDim2.new(0, 10, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, f)
		new("TextLabel", { Size = UDim2.new(1, -28, 0, 30), Position = UDim2.fromOffset(20, 2), BackgroundTransparency = 1, Text = d.name:upper(), TextColor3 = S.P.paper, FontFace = S.COMIC, TextSize = 24,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, f)
		new("TextLabel", { Size = UDim2.new(1, -28, 0, 16), Position = UDim2.fromOffset(20, 32), BackgroundTransparency = 1, Text = who and who.name:upper() or "", TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.4), FontFace = S.BOLD, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left }, f)
		tween(f, 0.25, { Position = UDim2.new(1, -286, 0, 150) }, Enum.EasingStyle.Back)
		task.delay(1.6, tween, f, 0.25, { Position = UDim2.new(1, 20, 0, 150) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(f, 2)
		aside(1)
		task.delay(1.9, aside, -1)
		return
	end
	Strife.page({ big = d.name, small = (who and who.name or "") .. "  //  " .. (who and who.classpect or ""), color = color, hold = 0.95 }) -- the blow lands as it clears
end

return Strife
