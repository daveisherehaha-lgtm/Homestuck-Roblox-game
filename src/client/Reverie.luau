--[[ What a memory looks like while you dream it (server/Reverie runs it): the clock, what to do and your score across the top, the count down to it,
a word over every point, the squares a knight may go to, and the card at the end. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local L = require(Shared.Reveries)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)

local player = Players.LocalPlayer
local P, SZ, new, text = S.P, S.SIZE, S.new, S.text
local CENTER = Enum.TextXAlignment.Center
local V = Vector3.new
local gui = new("ScreenGui", { Name = "Reverie", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 7, Parent = player:WaitForChild("PlayerGui") })

local W, H = 440, 76
local bar = new("Frame", { Name = "Bar", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.5, 0, 0, 12), BackgroundColor3 = P.void, BorderSizePixel = 0, Visible = false, Parent = gui }, { S.border(P.paper, 3) })
local fit = new("UIScale", { Parent = bar })
local band = new("Frame", { Size = UDim2.new(0, 8, 1, 0), BorderSizePixel = 0, Parent = bar })
local title = text({ Text = "", Size = UDim2.fromOffset(280, 26), Position = UDim2.fromOffset(20, 6), FontFace = S.COMIC, TextSize = 24, Parent = bar })
local how = text({ Text = "", Size = UDim2.fromOffset(284, 34), Position = UDim2.fromOffset(20, 34), FontFace = S.BOLD, TextSize = SZ.body, TextColor3 = P.paper, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = bar })
local clock = text({ Text = "", Size = UDim2.fromOffset(60, 40), Position = UDim2.fromOffset(308, 8), FontFace = S.COMIC, TextSize = 34, TextColor3 = P.paper, TextXAlignment = CENTER, Parent = bar })
local score = text({ Text = "0", Size = UDim2.fromOffset(64, 40), Position = UDim2.fromOffset(370, 8), FontFace = S.COMIC, TextSize = 38, TextColor3 = P.gold, TextXAlignment = CENTER, Parent = bar })
local best = text({ Text = "", Size = UDim2.fromOffset(126, 14), Position = UDim2.fromOffset(308, 54), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = P.paper, TextXAlignment = CENTER, Parent = bar })
local big = text({ Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(600, 120), Position = UDim2.fromScale(0.5, 0.42), FontFace = S.COMIC, TextSize = 96, TextColor3 = P.paper, TextXAlignment = CENTER, Visible = false, Parent = gui },
	{ S.border(P.void, 5) })
new("UIStroke", { Color = P.void, Thickness = 5, Parent = big })
local bigFit = new("UIScale", { Parent = big })

local on, shown -- the game that is on: { id, ends }
local function shout(msg, color, dur)
	big.Text, big.TextColor3, big.Visible, bigFit.Scale = msg, color or P.paper, true, 1.6
	TweenService:Create(bigFit, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	shown = msg
	task.delay(dur, function() if shown == msg then big.Visible = false shown = nil end end)
end

RunService.Heartbeat:Connect(function()
	if not on then return end
	local left = on.ends - workspace:GetServerTimeNow()
	local def = L.list[on.id]
	local wait_ = math.ceil(left - def.dur)
	if wait_ > 0 then
		clock.Text = tostring(def.dur)
		if on.count ~= wait_ then on.count = wait_ shout(tostring(math.min(wait_, 3)), S.hex(def.color), 0.8) Audio.play("hover", 0.6) end
		return
	end
	if on.count then on.count = nil shout("DREAM!", S.hex(def.color), 0.7) Audio.play("select", 0.8) end
	clock.Text = tostring(math.max(0, math.ceil(left)))
	clock.TextColor3 = left < 10 and P.blood or P.paper
	if left < -3 then on, bar.Visible = nil, false end -- the end never came (a lost connection)
end)

------------------------------------------------------------------ a word over a point
local function pop(d)
	local good = d.d > 0
	local at = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V(0.2, 0.2, 0.2), Position = d.at, Parent = workspace })
	local label = text({ Text = good and "+" .. d.d or tostring(d.d), Size = UDim2.fromScale(1, 1), TextScaled = true, FontFace = S.COMIC, TextColor3 = good and P.gold or P.blood, TextXAlignment = CENTER })
	new("UIStroke", { Color = P.void, Thickness = 3, Parent = label })
	local bb = new("BillboardGui", { Size = UDim2.fromScale(4, 3), AlwaysOnTop = true, LightInfluence = 0, Adornee = at, Parent = at }, { label })
	TweenService:Create(bb, TweenInfo.new(0.6), { StudsOffsetWorldSpace = V(0, 3, 0) }):Play()
	task.delay(0.65, function() at:Destroy() end)
	score.Text = tostring(d.n)
	score.TextColor3 = good and P.gold or P.blood
	Audio.play(good and "sparkle" or "deny", good and 0.5 or 0.4)
end

------------------------------------------------------------------ the knight's squares
local tiles = new("Folder", { Name = "KnightSquares" })
local function squares(d)
	tiles:ClearAllChildren()
	if not d.at then tiles.Parent = nil return end
	tiles.Parent = workspace
	local function tile(sq, color, h)
		local at = V(((sq - 1) % L.N - (L.N - 1) / 2) * 5, h, ((sq - 1) // L.N - (L.N - 1) / 2) * 5)
		new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.SmoothPlastic, Color = S.P.void, Size = V(4.7, 0.1, 4.7), CFrame = d.c * CFrame.new(at), Parent = tiles })
		new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.SmoothPlastic, Color = color, Size = V(4.1, 0.14, 4.1), CFrame = d.c * CFrame.new(at), Parent = tiles })
	end
	tile(d.at, P.gold, 0.2)
	for _, sq in L.moves(d.at) do if V(((sq - 1) % L.N - 2.5) * 5, 0, ((sq - 1) // L.N - 2.5) * 5).Magnitude < 18 then tile(sq, P.green, 0.2) end end
	Audio.play("type", 0.5)
end

------------------------------------------------------------------ the card at the end
local card = new("Frame", { Name = "End", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(400, 212), Position = UDim2.fromScale(0.5, 0.44), BackgroundColor3 = P.paper, BorderSizePixel = 0, Visible = false, Parent = gui }, { S.border(P.void, 4) })
local cardFit = new("UIScale", { Parent = card })
local cTitle = text({ Text = "", Size = UDim2.new(1, -32, 0, 32), Position = UDim2.fromOffset(16, 12), FontFace = S.COMIC, TextSize = 28, TextColor3 = P.void, Parent = card })
local cN = text({ Text = "", Size = UDim2.fromOffset(120, 88), Position = UDim2.fromOffset(16, 48), FontFace = S.COMIC, TextSize = 84, TextColor3 = P.void, Parent = card })
local cSay = text({ Text = "", Size = UDim2.new(1, -168, 0, 84), Position = UDim2.fromOffset(152, 56), FontFace = S.BOLD, TextSize = SZ.body, TextColor3 = P.void, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = card })
local cPay = text({ Text = "", Size = UDim2.new(1, -32, 0, 40), Position = UDim2.new(0, 16, 1, -52), BackgroundTransparency = 0, BackgroundColor3 = P.void, FontFace = S.COMIC, TextSize = SZ.title, TextColor3 = P.gold, TextXAlignment = CENTER, Parent = card })
local turn = 0
local function ended(d)
	on, bar.Visible, big.Visible = nil, false, false
	if not d.id then return end
	local def = L.list[d.id]
	cTitle.Text, cN.Text = def.name, tostring(d.n)
	cSay.Text = (d.new and d.n > 0 and "YOUR BEST YET.\n" or "YOUR BEST IS " .. d.best .. ".\n") .. (d.par and "Dreamt properly. The bubble is pleased with you." or "Dream it properly at " .. def.par .. ".\n" .. def.note)
	cPay.Text = d.all and "ALL SIX, DREAMT PROPERLY · +" .. d.all .. " GRIST" or d.paid > 0 and "+" .. d.paid .. " GRIST" or d.n == 0 and "NOTHING CAUGHT, NOTHING PAID" or "TODAY'S GRIST IS PAID. DREAM IT FOR FUN."
	card.Visible = true
	local size = Kit.short() and 0.8 or 1
	cardFit.Scale = size * 0.6
	TweenService:Create(cardFit, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = size }):Play()
	Audio.play(d.par and "sparkle" or "select", 0.8)
	turn += 1
	local mine = turn
	task.delay(4.5, function() if turn == mine then card.Visible = false end end)
end

Net.FX.OnClientEvent:Connect(function(name, d)
	if name == "reverie" then
		local def = L.list[d.id]
		on = { id = d.id, ends = d.ends }
		card.Visible = false
		title.Text, title.TextColor3, band.BackgroundColor3 = def.name, S.hex(def.color), S.hex(def.color)
		how.Text, how.TextColor3 = d.how:find("%%s") and "Which ones? Watch here." or d.how, P.paper
		score.Text, best.Text = "0", "BEST " .. d.best .. " · GOOD " .. def.par
		fit.Scale = math.clamp((workspace.CurrentCamera.ViewportSize.X - 24) / W, 0.6, Kit.short() and 0.8 or 1)
		bar.Visible = true
	elseif name == "reveriehow" then
		how.Text = d.how
		local color
		for _, f in L.frogs do if d.how:find(f[1], 1, true) and on and on.id == "frogs" then color = S.hex(f[2]) end end
		how.TextColor3 = color or P.paper
		if on and d.cry then shout(d.cry, color or P.paper, 0.9) Audio.play("hover", 0.6) end
	elseif name == "reveriepoint" then pop(d)
	elseif name == "reveriesquares" then squares(d)
	elseif name == "reverieend" then ended(d) end
end)
return {}
