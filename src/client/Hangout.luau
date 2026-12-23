--[[ The lobby's places to hang around in, on this side (server/Hangout builds them, shared/Hangout says where): Dave's record in time with
everybody else's and the floor that follows it, the piano's keyboard, the horns, and the Echeladder, lit up to your own rung with a tag at
the rung of everyone in the server. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local X = require(Shared.Hangout)
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)

local me = Players.LocalPlayer
local C, new, text, hex = S.C, S.new, S.text, S.hex
local CENTER = Enum.TextXAlignment.Center
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local place = workspace:WaitForChild("World"):WaitForChild("Hangout")
local gui = new("ScreenGui", { Name = "Hangout", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 7, Parent = me:WaitForChild("PlayerGui") })

local function ear() return workspace.CurrentCamera.CFrame.Position end
local function near(at, full, gone) -- 1 beside it, 0 out of earshot or behind a menu
	if Audio.current() ~= "game" then return 0 end
	return 1 - math.clamp(((ear() - at).Magnitude - full) / (gone - full), 0, 1)
end

------------------------------------------------------------------ the piano
local WHITES, STEP, TALL = {}, 40, 128
for n = 0, X.KEYS - 1 do if not X.FLAT[n % 12] then table.insert(WHITES, n) end end
local W = #WHITES * STEP
local window, body = S.window({ Size = UDim2.fromOffset(W + 24, 292), Position = UDim2.new(0.5, 0, 1, -24), AnchorPoint = Vector2.new(0.5, 1), Visible = false, Parent = gui },
	"DAD'S PIANO", C.gold, function() UI.close() end)
window.Name, body.Name = "Piano", "Keys"
UI.adopt("piano", window)
local fit = new("UIScale", { Parent = window })
local tiny = window:FindFirstChildWhichIsA("TextButton", true) -- the X in the bar: too small for a finger
local shut = Kit.chip({ Name = "Shut", Text = "X", FontFace = S.COMIC, TextSize = 24, Size = UDim2.fromOffset(44, 36), Position = UDim2.new(1, 10, 0, 0), Parent = window }, function() UI.close() end, S.P.blood)
Kit.sized(function() shut.Visible, tiny.Visible = Kit.short(), not Kit.short() end)
local sheet = new("Frame", { Size = UDim2.fromOffset(W, 96), Position = UDim2.fromOffset(12, 10), BackgroundColor3 = C.white, BorderSizePixel = 0, ClipsDescendants = true, Parent = body }, { S.border(C.ink, 2) })
for l = 0, 4 do S.rule({ Position = UDim2.fromOffset(12, 28 + l * 10), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = C.dim, Parent = sheet }) end
local heads = {}
for i, n in X.THEME do -- what is on the stand (server/Hangout draws the same)
	local x, y = 44 + (i - 1) * (W - 88) / (#X.THEME - 1), 68 - (X.stave(n) - 2) * 5
	if n == 0 then S.rule({ Position = UDim2.fromOffset(x - 8, y), Size = UDim2.fromOffset(28, 1), BackgroundColor3 = C.dim, Parent = sheet }) end
	heads[i] = { new("Frame", { Position = UDim2.fromOffset(x, y - 4), Size = UDim2.fromOffset(12, 9), Rotation = -18, BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = sheet }),
		new("Frame", { Position = UDim2.fromOffset(x + 11, y - 26), Size = UDim2.fromOffset(2, 26), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = sheet }) }
	if X.FLAT[n % 12] then text({ Text = "b", Position = UDim2.fromOffset(x - 12, y - 10), Size = UDim2.fromOffset(10, 18), FontFace = S.BOLD, TextSize = 15, Parent = sheet }) end
end
local got = 0
local function follow(n) -- the notes you have right so far, as the safe counts them
	local k = got + 1
	got = X.THEME[k] == n and k or X.THEME[1] == n and 1 or 0
	for i, h in heads do for _, f in h do f.BackgroundColor3 = i <= got and C.health or C.ink end end
	if got == #X.THEME then got = 0 end
end

local keys, board = {}, place:WaitForChild("PianoKeys")
local function flash(n) -- the key goes down: on the window, and on the piano itself
	local k = keys[n]
	k.BackgroundColor3 = C.gold
	S.tween(k, 0.4, { BackgroundColor3 = X.FLAT[n % 12] and C.ink or C.white })
	local at = X.stave(n) - (X.FLAT[n % 12] and 0.5 or 0)
	local spot = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = C.gold, Size = V(0.2, 0.05, 0.7),
		CFrame = X.PIANO * CF(2.4 - at * 0.4, 3.75, -1.8), Parent = workspace }) -- the pianist sits on the -Z side, so low notes are at +X
	task.delay(0.22, spot.Destroy, spot)
end
local function sound(n) Audio.note(n - 5, 1.1 * near(board.Position, 14, 60)) end
local function press(n)
	sound(n) flash(n) follow(n)
	Net.Hangout:FireServer("note", n)
end
local NAMES = { [0] = "C", [2] = "D", [4] = "E", [5] = "F", [7] = "G", [9] = "A", [11] = "B" }
local x = 0
for n = 0, X.KEYS - 1 do
	local flat = X.FLAT[n % 12]
	keys[n] = new("TextButton", { Name = "Key" .. n, Text = flat and "" or NAMES[n % 12], AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = flat and C.ink or C.white, TextColor3 = C.dim,
		FontFace = S.BOLD, TextSize = S.SIZE.heading, TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = flat and 3 or 2,
		Size = flat and UDim2.fromOffset(28, 80) or UDim2.fromOffset(STEP, TALL), Position = UDim2.fromOffset(12 + x - (flat and 14 or 0), 122), Parent = body }, { S.border(C.ink, 2) })
	keys[n].MouseButton1Down:Connect(function() press(n) end) -- on the way down, as a piano does; a tap counts
	if not flat then x += STEP end
end
local function openPiano()
	got = 0
	for _, h in heads do for _, f in h do f.BackgroundColor3 = C.ink end end
	fit.Scale = math.clamp((workspace.CurrentCamera.ViewportSize.X - 24) / (W + 24), 0.6, 1)
	UI.present(window)
end

------------------------------------------------------------------ what the server says happened
Net.Hangout.OnClientEvent:Connect(function(kind, d)
	if kind == "piano" then openPiano()
	elseif kind == "note" then sound(d) flash(d)
	elseif kind == "honk" then Audio.play("honk" .. math.random(3), near(d, 14, 70))
	elseif kind == "scratch" then Audio.play("scratch", near(d, 20, 80))
	elseif kind == "safe" then Audio.play("creak", near(d, 20, 80))
	elseif kind == "coins" then Audio.play("coins", near(d, 16, 60)) end
end)

------------------------------------------------------------------ the record, and the floor
local deck = Audio.deck()
local floor = place:WaitForChild("DanceFloor")
local tiles, n = {}, X.TILES
for i = 1, n do for j = 1, n do tiles[(i - 1) * n + j] = { part = floor:WaitForChild(i .. "," .. j), i = i, j = j, r = math.max(math.abs(i - (n + 1) / 2), math.abs(j - (n + 1) / 2)) } end end
local grooves, cones, bubbles = {}, {}, {}
for _, p in place:GetDescendants() do
	if p.Name == "Groove" then table.insert(grooves, { p, p.CFrame }) elseif p.Name == "Cone" then table.insert(cones, { p, p.Size })
	elseif p.Name == "Bubble" then table.insert(bubbles, { p, p.CFrame, p:GetAttribute("Phase") }) end
end
local PATTERN = { -- which of the record's three colours a tile takes on beat k
	function(t, k) return (t.i + t.j + k) % 2 == 0 and 1 or 3 end,
	function(t, k) return (t.r + 3 - k % 3) % 3 == 0 and 1 or (t.r + 4 - k % 3) % 3 == 0 and 2 or 3 end,
	function(t, k) return (t.i + k) % 3 + 1 end,
	function(t, k) return (t.i * 7 + t.j * 13 + k * 5) % 11 < 5 and k % 2 + 1 or 3 end,
}
local record, colors, beat, average, onset, nextStep = 0, nil, 0, 0, 0, 0
local OFF = hex("1E1B2C")
local function step()
	beat += 1
	local pick = PATTERN[beat // 16 % #PATTERN + 1]
	for _, t in tiles do
		local c = pick(t, beat)
		t.part.Color, t.part.Material = colors[c], c == 3 and Enum.Material.SmoothPlastic or Enum.Material.Neon
	end
end
local function change()
	local k = place:GetAttribute("Record") or 0
	record = k
	local r = X.RECORDS[k]
	deck.play(r and r.id, place:GetAttribute("Since"))
	if r then
		colors = {}
		for i, c in r.colors do colors[i] = hex(c) end
		step()
	else
		for _, t in tiles do t.part.Color, t.part.Material = OFF, Enum.Material.SmoothPlastic end
	end
end
place:GetAttributeChangedSignal("Record"):Connect(change)
if place:GetAttribute("Record") ~= 0 then change() end

local DECKS, PILE = X.DESK.Position, bubbles[1] and bubbles[1][2].Position
RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	if record > 0 then
		local loud = near(DECKS, X.EAR[1], X.EAR[2])
		deck.volume(loud * 0.7)
		if (ear() - DECKS).Magnitude < 160 then
			local level = deck.level()
			average += (level - average) * math.min(1, dt * 2)
			if level > average * 1.25 and level > 0.01 and t - onset > 0.45 then onset, nextStep = t, 0 end -- a hit: the floor moves with it, never more than twice a second (flashing lights)
			if onset == t or t - onset > 0.9 and t > nextStep then -- nothing to hear (yet, or a quiet bar): keep the record's own time
				if onset ~= t then nextStep = t + 60 / X.RECORDS[record].bpm end
				step()
			end
			local kick = math.max(0, 1 - (t - math.max(onset, nextStep - 60 / X.RECORDS[record].bpm)) / 0.2)
			for _, c in cones do c[1].Size = c[2] * V(1 + kick * 1.4, 1 + kick * 0.18, 1 + kick * 0.18) end
			for _, g in grooves do g[1].CFrame = g[2] * A(0, -t * 3.5, 0) end
		end
	end
	if PILE and (ear() - PILE).Magnitude < 160 then
		for _, b in bubbles do b[1].CFrame = b[2] + V(math.sin(t * 0.5 + b[3]) * 0.5, math.sin(t * 0.8 + b[3]) * 0.6, math.cos(t * 0.4 + b[3]) * 0.5) end
	end
	if window.Visible then
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - X.PIANO.Position).Magnitude > X.REACH then UI.close() end
	end
end)

------------------------------------------------------------------ the Echeladder
local rungs = place:WaitForChild("Rungs")
local PPS = 24
local sg = new("SurfaceGui", { Name = "Echeladder", Adornee = rungs, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = PPS, LightInfluence = 0.15,
	MaxDistance = 500, ResetOnSpawn = false, Parent = me.PlayerGui })
local rows, h = {}, X.RUNG_H * PPS
for i = 1, X.RUNGS do
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, h), Position = UDim2.new(0, 0, 1, -i * h), BackgroundColor3 = hex("4A92F7"), BorderSizePixel = 0, Parent = sg })
	rows[i] = text({ Text = "", Size = UDim2.new(1, -6, 1, -4), Position = UDim2.fromOffset(3, 2), BackgroundTransparency = 0, BackgroundColor3 = C.ink, TextColor3 = C.white, FontFace = S.BOLD, TextSize = 17,
		TextXAlignment = CENTER, Parent = row })
end
local function light()
	local mine = me:GetAttribute("Rung") or 1
	for i, r in rows do
		local name, back, ink = X.rung(i)
		local lit, known = i <= mine, i <= mine + 14 -- past that, the comic's window scrolls no further
		r.Text = known and name or ""
		r.TextSize = #name > 22 and 13 or 17
		r.BackgroundColor3, r.TextColor3 = lit and hex(back) or C.ink, lit and hex(ink) or C.white
	end
end
local tags = {}
local function arrange() -- a tag beside the rung each of them stands on; two on one rung stand further out
	local taken = {}
	for _, pl in Players:GetPlayers() do
		local rung = pl:GetAttribute("Rung")
		local tag = tags[pl]
		if not rung then continue end
		if not tag then
			local spot = new("Part", { Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = V(0.2, 0.2, 0.2), Parent = workspace })
			local bb = new("BillboardGui", { Size = UDim2.fromScale(7, 1.5), LightInfluence = 0, MaxDistance = 220, Adornee = spot, Parent = spot })
			local l = text({ Size = UDim2.fromScale(0.96, 0.86), Position = UDim2.fromScale(0.02, 0.07), BackgroundTransparency = 0, FontFace = S.COMIC, TextScaled = true, TextXAlignment = CENTER, Parent = bb })
			S.border(C.ink, 2).Parent = l
			tag = { spot = spot, label = l }
			tags[pl] = tag
		end
		local back = pl:GetAttribute("TextColor") or "A6FF45"
		tag.label.Text = " " .. pl.DisplayName:upper() .. " "
		tag.label.BackgroundColor3, tag.label.TextColor3 = hex(back), S.onColor(back)
		taken[rung] = (taken[rung] or 0) + 1
		tag.spot.CFrame = X.LADDER * CF(-X.WIDE / 2 - 4.6 - (taken[rung] - 1) * 7.2, 0.5 + (rung - 0.5) * X.RUNG_H, 0)
	end
end
local function watch(pl)
	pl:GetAttributeChangedSignal("Rung"):Connect(arrange)
	pl:GetAttributeChangedSignal("TextColor"):Connect(arrange)
	arrange()
end
me:GetAttributeChangedSignal("Rung"):Connect(light)
light()
for _, pl in Players:GetPlayers() do watch(pl) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(pl)
	if tags[pl] then tags[pl].spot:Destroy() tags[pl] = nil end
	task.defer(arrange)
end)

return true
