--[[ The fighting HUD, drawn like the main menu: void panels, paper edges, comic lettering, pixel icons, lime when something is
ready. Shows only what the server already sent (attributes, humanoid health, profile). UI.luau calls this once. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Tag = require(script.Parent.OwnerTag)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)

local P, new, text, tween, hex = S.P, S.new, S.text, S.tween, S.hex
local player = Players.LocalPlayer
local WHITE = Color3.new(1, 1, 1)
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

-- What each kind of ability does, as a 9x9 pixel icon.
for kind, rows in {
	aoe = { "#...#...#", ".#..#..#.", "..#...#..", "....#....", "##.###.##", "....#....", "..#...#..", ".#..#..#.", "#...#...#" },
	projectile = { "......###", ".......##", "......#.#", ".....#...", "....#....", "#..#.....", "###......", "###......", "####....." },
	dash = { "....#....", ".##..##..", "..##..##.", "...##..##", "....##..#", "...##..##", "..##..##.", ".##..##..", "....#...." },
	teleport = { "#########", "#.......#", "#.###.#.#", "#.#...#.#", "#.#.#.#.#", "#.#...#.#", "#.#####.#", "#.......#", "####.####" },
	rewind = { "..#####..", ".#.....#.", "#...#...#", "#...#...#", "#...###.#", "#.......#", "##.....#.", "###.###..", "##......." },
	buff = { "....#....", "...###...", "..#####..", ".#######.", "...###...", "....#....", "...###...", "..#####..", ".#######." },
	heal = { "...###...", "...###...", "...###...", "#########", "#########", "#########", "...###...", "...###...", "...###..." },
	mark = { "...###...", ".##...##.", ".#.....#.", "#...#...#", "#..###..#", "#...#...#", ".#.....#.", ".##...##.", "...###..." },
	luck = { ".##...##.", "####.####", "#########", ".#######.", "....#....", ".#######.", "#########", "####.####", ".##...##." },
	clones = { ".##...##.", ".##...##.", "####.####", "####.####", ".##...##.", "....#....", "...###...", "..#####..", "...###..." },
	pull = { "##..#..##", "##..#..##", "..#...#..", "....#....", "##.###.##", "....#....", "..#...#..", "##..#..##", "##..#..##" },
	mindcontrol = { ".........", "..#####..", ".#.....#.", "#..###..#", "#..###..#", "#..###..#", ".#.....#.", "..#####..", "........." },
	shrink = { "#.......#", ".#.....#.", "..#...#..", "...#.#...", "...###...", "...#.#...", "..#...#..", ".#.....#.", "#.......#" },
	chain = { ".....###.", "....###..", "...###...", "..######.", "....###..", "...###...", "..###....", "..##.....", "..#......" },
	zone = { "...###...", ".##...##.", "#...#...#", "#..#.#..#", "#.#...#.#", "#..#.#..#", "#...#...#", ".##...##.", "...###..." },
	barrage = { "#...#...#", "#...#...#", "#...#...#", "#..###..#", "##..#..##", "#.......#", "...###...", "#########", "#########" },
} do
	for _, row in rows do assert(#rows == 9 and #row == 9, "icon " .. kind .. " must be 9x9") end
	Kit.ICON[kind] = rows
end
for _, id in Characters.order do
	for _, form in Characters.list[id].forms do
		for _, a in form.abilities do assert(Kit.ICON[a.kind], "no icon for ability kind " .. tostring(a.kind)) end
	end
end

-- Canon text colours were chosen for a white page. On void the dark ones have to be lifted until they read.
local function onVoid(c)
	c = hex(c)
	local l = 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
	return l < 0.35 and c:Lerp(WHITE, 0.55 - l) or c
end
assert(onVoid("0715CD").B > 0.8 and onVoid("A6FF45") == hex("A6FF45"), "onVoid")

return function(UI, gui, overlay)
	local Hud = {}
	local color = P.green

	------------------------------------------------------------------ who you are: portrait, name, vials
	local status = new("Frame", { Size = UDim2.fromOffset(372, 116), Position = UDim2.new(0, 22, 1, -138), BackgroundColor3 = P.void, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = gui }, { S.border(P.paper, 2) })
	new("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = status })
	local shot = new("ViewportFrame", { Size = UDim2.fromOffset(108, 128), Position = UDim2.fromOffset(-8, -20), Rotation = -3, BackgroundColor3 = P.dusk, BorderSizePixel = 0, ZIndex = 3,
		Ambient = Color3.fromRGB(170, 168, 184), LightColor = WHITE, LightDirection = Vector3.new(-0.5, -1, 0.8), Parent = status }, { S.border(P.paper, 4) })
	local face = new("Camera", { FieldOfView = 30, Parent = shot })
	shot.CurrentCamera = face
	local nameL = text({ Text = "", Size = UDim2.new(1, -176, 0, 30), Position = UDim2.fromOffset(112, 8), FontFace = S.COMIC, TextSize = 30, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = status })
	local rungL = text({ Text = "", Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -80, 0, 13), FontFace = S.COMIC, TextSize = 18, TextColor3 = P.gold, TextXAlignment = RIGHT, Parent = status })
	local classL = text({ Text = "", Size = UDim2.new(1, -124, 0, 14), Position = UDim2.fromOffset(112, 37), FontFace = S.BOLD, TextSize = 11, Parent = status })
	local function bar(y, h, parent, x, w)
		local back = new("Frame", { Size = w or UDim2.new(1, -124, 0, h), Position = UDim2.fromOffset(x or 112, y), BackgroundColor3 = P.dusk, BorderSizePixel = 0, ClipsDescendants = true, Parent = parent })
		local lag = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.paper, BorderSizePixel = 0, Parent = back })
		local fill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.green, BorderSizePixel = 0, ZIndex = 2, Parent = back })
		return back, fill, lag
	end
	local home = status.Position
	-- Touch: the bottom left corner belongs to the thumb and the top left one to Roblox's own buttons. In the lobby the card goes beside those and the
	-- menu under them; in a fight, where the objective needs the top and the menu is down to two buttons, both go under them.
	function Hud.place(side)
		local GuiService, me = game:GetService("GuiService"), game:GetService("Players").LocalPlayer
		local size = gui:FindFirstChildOfClass("UIScale")
		local function go()
			if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
				local fight = me:GetAttribute("Run") or me:GetAttribute("Match") -- one button then (client/UI dress)
				home, side.Position = UDim2.new(0, 22, 1, -138), fight and UDim2.fromOffset(22, math.max(GuiService.TopbarInset.Height, 36) / size.Scale + 12) or UDim2.new(0, 22, 0.5, -180)
			else
				local top, k = GuiService.TopbarInset, size.Scale
				local under = math.max(top.Height, 36) / k + 8
				if me:GetAttribute("Run") or me:GetAttribute("Match") then
					home, side.Position = UDim2.fromOffset(22, under + 20), UDim2.fromOffset(22, under + 152)
				else
					home, side.Position = UDim2.fromOffset(math.max(top.Min.X / k + 22, Kit.short() and 0 or 264), 30), UDim2.fromOffset(22, under) -- a tablet has the whole list there
				end
			end
			status.Position = home
			local fight = me:GetAttribute("Run") or me:GetAttribute("Match")
			local small = workspace.CurrentCamera.ViewportSize.Y < 480 and UserInputService.PreferredInput == Enum.PreferredInput.Touch
			if UI.boonChips then UI.boonChips.Position = small and UDim2.fromOffset(224, side.Position.Y.Offset + 22) or UDim2.new(0, 134, 1, -174) end
			if Hud.party then Hud.party.Position = small and fight and UDim2.fromOffset(22, side.Position.Y.Offset + 84) or UDim2.new(0, 22, 0.5, -70) end -- under MENU
		end
		go()
		return go -- client/UI calls it when the size, the input or what the player is doing changes
	end
	local hpBack, hpFill, hpLag = bar(56, 22, status)
	local hpL = text({ Text = "", Size = UDim2.new(1, -8, 1, 0), TextXAlignment = RIGHT, FontFace = S.COMIC, TextSize = 19, TextColor3 = P.paper, ZIndex = 3, Parent = hpBack }, {})
	new("UIStroke", { Color = P.void, Thickness = 2.5, Parent = hpL })
	local aspBack, aspFill, aspLag = bar(83, 12, status)
	aspLag.Visible = false
	for i = 1, 9 do new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(i / 10, -1, 0, 0), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 3, Parent = aspBack }) end
	local xpBack, xpFill, xpLag = bar(101, 5, status)
	xpLag.Visible, xpFill.BackgroundColor3 = false, P.gold

	local function portrait(char, form) -- the player's own face, from a copy that never moves
		shot:ClearAllChildren()
		S.border(P.paper, 4).Parent = shot
		face = new("Camera", { FieldOfView = 30, Parent = shot })
		shot.CurrentCamera = face
		local head = char:FindFirstChild("Head")
		if not head then return end
		char.Archivable = true
		local m = char:Clone()
		for _, x in m:GetDescendants() do
			if x:IsA("LuaSourceContainer") or x:IsA("LayerCollector") or x:IsA("Highlight") or x:IsA("Trail") or x:IsA("ParticleEmitter") or x.Name == "Weapon" then x:Destroy() end
		end
		local world = new("WorldModel", { Parent = shot })
		m.Parent = world
		local h = m:FindFirstChild("Head")
		local look = m:FindFirstChild("HumanoidRootPart")
		if not h or not look then return end
		look.Anchored = true
		for _, x in m:GetDescendants() do -- a copy taken mid-jump must not stay bent
			if x:IsA("Motor6D") or x:IsA("AnimationConstraint") then x.Transform = CFrame.identity end
		end
		m:PivotTo(CFrame.new())
		local cam = face
		for _, wait in { 0, 0.15, 0.6 } do -- the joints settle a frame or two after the copy lands
			task.delay(wait, function()
				if not h.Parent then return end
				local at, front = h.Position + Vector3.new(0, -0.15, 0), look.CFrame
				cam.CFrame = CFrame.lookAt(at + front.LookVector * 6.4 + front.RightVector * 1.7 + Vector3.new(0, 0.5, 0), at)
			end)
		end
		shot.BackgroundColor3 = color:Lerp(P.void, form == "GT" and 0.35 or 0.6)
	end

	------------------------------------------------------------------ low health: the edges of the page close in
	local edge = new("Frame", { Size = UDim2.new(1, -68, 1, -68), Position = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, -- the stroke grows outward, so start inside the screen
		 ZIndex = 13, Parent = overlay }, { new("UIStroke", { Color = P.blood, Thickness = 34, Transparency = 1 }) })
	local frac, lastHp = 1, nil
	function Hud.bindHealth(char)
		local hum = char:WaitForChild("Humanoid")
		local function clean(x) if x:IsA("ForceField") then x.Visible = false end end -- still shields you, without a bubble over every close-up
		for _, x in char:GetChildren() do clean(x) end
		char.ChildAdded:Connect(clean)
		char.DescendantAdded:Connect(function(x) -- the tag is made again with every change of form
			if x.Name == "HSTag" and x:IsA("BillboardGui") then x.PlayerToHideFrom = player end
		end)
		lastHp = nil
		local function upd()
			local k = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
			local hurt = lastHp and hum.Health < lastHp - 0.5
			lastHp, frac = hum.Health, k
			tween(hpFill, 0.12, { Size = UDim2.fromScale(k, 1) })
			task.delay(hurt and 0.35 or 0, tween, hpLag, 0.45, { Size = UDim2.fromScale(k, 1) })
			hpFill.BackgroundColor3 = k < 0.3 and P.blood or (k < 0.55 and P.gold or P.green)
			hpL.Text = string.format("%d/%d", math.ceil(hum.Health), hum.MaxHealth)
			if hurt then -- the panel takes the hit too
				shot.Rotation, shot.ImageColor3 = -9, hex("FF6A7A")
				tween(shot, 0.35, { Rotation = -3, ImageColor3 = WHITE }, Enum.EasingStyle.Back)
				status.Position = home + UDim2.fromOffset(-8, 4)
				tween(status, 0.3, { Position = home }, Enum.EasingStyle.Back)
			end
		end
		hum.HealthChanged:Connect(upd)
		hum:GetPropertyChangedSignal("MaxHealth"):Connect(upd)
		upd()
	end

	------------------------------------------------------------------ abilities
	local tray = new("Frame", { Size = UDim2.fromOffset(312, 104), Position = UDim2.new(0.5, -156, 1, -126), BackgroundTransparency = 1, Parent = gui })
	local hint = text({ Text = "", Size = UDim2.new(1, 200, 0, 18), Position = UDim2.new(0, -100, 1, 2), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = 11, TextColor3 = P.paper, TextStrokeTransparency = 0.4, Parent = tray })
	local slots = {}
	for i = 1, 3 do
		local home = UDim2.fromOffset((i - 1) * 106, i == 3 and -8 or 0)
		local f = new("Frame", { Size = UDim2.fromOffset(96, i == 3 and 108 or 100), Position = home, Rotation = ({ -1.5, 1, -1 })[i], BackgroundColor3 = P.void, BackgroundTransparency = 0.08, BorderSizePixel = 0, ClipsDescendants = false, Parent = tray })
		local line = S.border(P.paper, 3)
		line.Parent = f
		local art = new("Frame", { Size = UDim2.new(1, 0, 1, -26), BackgroundColor3 = P.dusk, BorderSizePixel = 0, ClipsDescendants = true, Parent = f })
		local shade = new("Frame", { Size = UDim2.fromScale(1, 0), BackgroundColor3 = P.void, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 4, Parent = art })
		local count = text({ Text = "", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 40, TextColor3 = P.paper, ZIndex = 5, Parent = art })
		local shine = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6, Parent = art })
		local key = text({ Text = "", Size = UDim2.fromOffset(30, 24), Position = UDim2.fromOffset(-6, -8), BackgroundTransparency = 0, BackgroundColor3 = P.paper, TextColor3 = P.void, FontFace = S.COMIC, TextSize = 19, TextXAlignment = CENTER, ZIndex = 7, Parent = f }, {})
		S.border(P.void, 2).Parent = key
		local name = text({ Text = "", Size = UDim2.new(1, -6, 0, 26), Position = UDim2.new(0, 3, 1, -26), TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 15, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		slots[i] = { f = f, line = line, art = art, shade = shade, count = count, shine = shine, key = key, name = name, pop = new("UIScale", { Parent = f }), cdEnd = 0, cdDur = 1, ready = true,
			tap = new("TextButton", { Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 8, Parent = f }) }
		slots[i].tap.MouseButton1Down:Connect(function() -- on the way down: waiting for the finger to lift would feel late
			UI.ability(i)
			slots[i].pop.Scale = 0.88
			tween(slots[i].pop, 0.2, { Scale = 1 })
		end)
	end
	local vial = 0

	local function ready(s, loud) -- a small jump and a white frame: you should feel it come back without looking
		s.pop.Scale, s.shine.BackgroundTransparency = 1.22, 0.1
		tween(s.pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(s.shine, 0.3, { BackgroundTransparency = 1 })
		if loud then Audio.play(s.ult and "select" or "hover", s.ult and 0.9 or 0.6) end
	end
	local lastPortrait
	function Hud.refresh()
		local char = player.Character
		local id, form = char and char:GetAttribute("CharId"), char and char:GetAttribute("Form")
		local f, c = id and Characters.form(id, form), id and Characters.list[id]
		color = onVoid(c and c.color or "A6FF45")
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch -- Settings calls this again when it changes
		for i, s in slots do
			local a = f and f.abilities[i]
			s.f.Visible, s.key.Text = a ~= nil, Settings.label("ability" .. i)
			s.tap.Visible, s.key.Visible = touch, not touch
			if not a then continue end
			if s.icon then s.icon:Destroy() end
			s.icon, s.tint = Kit.pixels(a.kind, 6, onVoid(a.color or c.color), s.art)
			for _, d in s.icon:GetChildren() do d.ZIndex = 3 end
			s.name.Text, s.ult = a.name:upper(), a.ult
			s.name.TextSize, s.name.TextWrapped, s.name.LineHeight = #a.name > 14 and 12 or #a.name > 11 and 13 or 15, #a.name > 14, 0.85 -- a long name on two small lines, not cut off (CALEDFWLCH...)
			s.line.Color = a.ult and P.gold or P.paper
		end
		nameL.Text = c and c.name:match("^(%S+)"):upper() or ""
		classL.Text, classL.TextColor3 = c and ((form == "GT" and "GOD TIER " or "") .. c.classpect):upper() or "", color
		aspFill.BackgroundColor3 = color
		hint.Text = string.format("%s ATTACK   %s HEAVY   %s DODGE   %s BLOCK   %s LOCK CAMERA", Settings.label("light"), Settings.label("heavy"), Settings.label("dodge"), Settings.label("block"), Settings.label("lock")):upper()
			.. (f and f.flight and "   " .. Settings.label("fly"):upper() .. " FLY" or "")
		hint.Visible = not touch -- touch has its own on-screen buttons
		local tag = char and char:FindFirstChild("HSTag", true)
		if tag and tag:IsA("BillboardGui") then tag.PlayerToHideFrom = player end -- you know who you are
		if c then
			local look = tostring(char) .. id .. tostring(form)
			lastPortrait = look
			task.delay(0.8, function() -- clothes arrive a moment after the attribute that names them
				if lastPortrait == look and char.Parent then portrait(char, form) end
			end)
		end
	end
	function Hud.cooldown(slot, cd)
		local s = slots[slot]
		if s and cd > 0 then s.cdEnd, s.cdDur, s.ready = os.clock() + cd, cd, false end
	end
	function Hud.cooldownCut(slot, by) -- some of the wait is taken off
		local s = slots[slot]
		if s and s.cdEnd then s.cdEnd -= by end
	end
	function Hud.aspect(n)
		if n >= 100 and vial < 100 then
			for _, s in slots do if s.ult then ready(s, true) end end
		end
		vial = n
		tween(aspFill, 0.2, { Size = UDim2.fromScale(n / 100, 1) })
	end

	------------------------------------------------------------------ grist, rung
	local purse = new("Frame", { Size = UDim2.fromOffset(196, 52), Position = UDim2.new(1, -212, 0, 14), BackgroundColor3 = P.void, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = gui }, { S.border(P.paper, 2) })
	local gem = new("Frame", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(28, 26), Rotation = 45, BackgroundColor3 = P.gold, BorderSizePixel = 0, Parent = purse }, { S.border(P.paper, 2) })
	local gristL = text({ Text = "0", Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(52, 0), FontFace = S.COMIC, TextSize = 34, TextColor3 = P.gold, Parent = purse })
	local saveL = text({ Text = "", Size = UDim2.fromOffset(300, 14), Position = UDim2.new(1, -300, 1, 4), TextXAlignment = RIGHT, TextSize = 10, FontFace = S.BOLD, TextColor3 = hex("E85A6C"), Parent = purse })
	-- In the lobby it is a button: the grist shop (client/Shop). In a fight it is only a number, and lets a click through
	local more = new("TextButton", { Name = "GristShop", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = purse })
	local plus = text({ Text = "+", Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -40, 0, 12), BackgroundTransparency = 0, BackgroundColor3 = P.green, TextXAlignment = CENTER, FontFace = S.HEAVY, TextSize = 24, TextColor3 = P.void, Parent = more })
	more.MouseEnter:Connect(function() plus.BackgroundColor3 = P.paper end)
	more.MouseLeave:Connect(function() plus.BackgroundColor3 = P.green end)
	more.Activated:Connect(function() if UI.openGrist then UI.openGrist() end end)
	function UI.fighting() -- a session, a strife, an ancestor's page or a trial: no shopping there
		local z = player:GetAttribute("Zone") or ""
		return (player:GetAttribute("Run") or player:GetAttribute("Match") or z:sub(1, 5) == "page_" or z:sub(1, 7) == "ascent_") and true or false
	end
	local function shopping() more.Visible = not UI.fighting() end
	for _, k in { "Run", "Match", "Zone" } do player:GetAttributeChangedSignal(k):Connect(shopping) end
	shopping()
	local shownGrist, grist = 0, nil
	function Hud.profile(p)
		saveL.Text = p.Saving and "" or "NOT SAVING (STUDIO / API ACCESS OFF)"
		if grist and p.Grist > grist then -- money should land, not just appear
			gem.Rotation = 45
			tween(gem, 0.5, { Rotation = 225 }, Enum.EasingStyle.Back)
		end
		if not grist then shownGrist = p.Grist end
		grist = p.Grist
		rungL.Text = "RUNG " .. p.Rung
		local lo, hi = Content.rungXP(p.Rung), Content.rungXP(p.Rung + 1)
		tween(xpFill, 0.4, { Size = UDim2.fromScale(math.clamp((p.XP - lo) / math.max(1, hi - lo), 0, 1), 1) })
	end

	------------------------------------------------------------------ the boss, named and measured across the top
	local bossF = new("Frame", { Size = UDim2.fromOffset(640, 54), Position = UDim2.new(0.5, -320, 0, -80), BackgroundTransparency = 1, Visible = false, Parent = gui })
	local bossName = text({ Text = "", Size = UDim2.new(1, 0, 0, 30), FontFace = S.COMIC, TextSize = 30, TextColor3 = P.paper, TextXAlignment = CENTER, ZIndex = 4, Parent = bossF })
	new("UIStroke", { Color = P.void, Thickness = 4, Parent = bossName })
	local bossBack, bossFill, bossLag = bar(28, 20, bossF, 0, UDim2.new(1, 0, 0, 20))
	S.border(P.paper, 3).Parent = bossBack
	bossFill.BackgroundColor3, bossLag.BackgroundColor3 = P.blood, P.gold
	for i = 1, 3 do new("Frame", { Size = UDim2.new(0, 3, 1, 0), Position = UDim2.fromScale(i / 4, 0), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 3, Parent = bossBack }) end
	Hud.bossBar = bossF -- Files' slip steps aside for it
	local bossToken = 0
	-- where he is when he isn't on the screen: an arrowhead at the edge of it, on his side
	local bossAt = new("Frame", { Size = UDim2.fromOffset(54, 54), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 5, Parent = gui })
	for i = 0, 8 do -- a column of ink and a column of red inside it, each one shorter: pixel steps, like the icons
		local h = 54 - i * 6
		new("Frame", { Size = UDim2.fromOffset(6, h), Position = UDim2.fromOffset(i * 6, 27 - h / 2), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 5, Parent = bossAt })
		if h > 18 and i > 0 then new("Frame", { Size = UDim2.fromOffset(6, h - 18), Position = UDim2.fromOffset(i * 6, 27 - (h - 18) / 2), BackgroundColor3 = P.blood, BorderSizePixel = 0, ZIndex = 6, Parent = bossAt }) end
	end
	local function pointAt(model, my)
		while my == bossToken and model.Parent do
			local cam = workspace.CurrentCamera
			local at = model:GetPivot().Position
			local p, on = cam:WorldToViewportPoint(at)
			local size, me = cam.ViewportSize, player.Character
			local seen = on and p.X > 0 and p.X < size.X or cam.CameraType == Enum.CameraType.Scriptable or not me or (me:GetPivot().Position - at).Magnitude < 14
			bossAt.Visible = not seen
			if not seen then
				local d = cam.CFrame:PointToObjectSpace(at)
				local dir = Vector2.new(d.X, -d.Y * 0.35)
				if d.Z > 0 then dir = Vector2.new(d.X, math.max(math.abs(d.X) * 0.4, 1)) end -- behind you: low, on his side
				dir = dir.Magnitude > 0.01 and dir.Unit or Vector2.new(0, 1)
				local k = math.min(0.42 / math.max(math.abs(dir.X), 0.01), 0.2 / math.max(math.abs(dir.Y), 0.01)) -- clear of the windows along the edges
				bossAt.Position = UDim2.fromScale(0.5 + dir.X * k, 0.5 + dir.Y * k)
				bossAt.Rotation = math.deg(math.atan2(dir.Y, dir.X))
			end
			RunService.RenderStepped:Wait()
		end
	end
	function Hud.boss(model, title, mate) -- mate: a second one, measured on the same bar
		local hums, full = {}, 0
		for _, m in { model or false, mate or false } do
			local hum = m and m:FindFirstChildOfClass("Humanoid")
			if hum then table.insert(hums, hum) full += hum.MaxHealth end
		end
		if #hums == 0 then return end
		bossToken += 1
		local my = bossToken
		task.spawn(function() pointAt(hums[1].Parent, my) bossAt.Visible = false end)
		bossName.Text, bossF.Visible = title:upper(), true
		bossFill.Size, bossLag.Size = UDim2.fromScale(0, 1), UDim2.fromScale(0, 1)
		bossF.Size = UDim2.fromOffset(Kit.bossFloor and not Kit.short() and 580 or 640, 54) -- up there it has the vial's button beside it
		local x = -bossF.Size.X.Offset / 2
		bossF.Position = UDim2.new(0.5, x, 0, -80)
		tween(bossF, 0.5, { Position = UDim2.new(0.5, x, 0, Kit.short() and 114 or Kit.bossFloor and 10 or 100) }, Enum.EasingStyle.Back) -- on his own floor nothing else hangs up there
		local function upd()
			if my ~= bossToken then return end
			local left = 0
			for _, hum in hums do if hum.Parent then left += math.max(hum.Health, 0) end end
			local k = UDim2.fromScale(math.clamp(left / full, 0, 1), 1)
			tween(bossFill, 0.12, { Size = k })
			task.delay(0.35, tween, bossLag, 0.4, { Size = k })
		end
		task.delay(0.5, upd)
		for _, hum in hums do hum.HealthChanged:Connect(upd) end
		local out = {}
		local function gone(hum)
			if out[hum] or my ~= bossToken then return end
			out[hum] = true
			for _, o in hums do if not out[o] then upd() return end end
			bossToken += 1
			tween(bossF, 0.4, { Position = UDim2.new(0.5, x, 0, -90) })
			task.delay(0.4, function() if bossToken == my + 1 then bossF.Visible = false end end)
		end
		for _, hum in hums do
			hum.Died:Connect(function() gone(hum) end)
			hum.Parent.Destroying:Connect(function() gone(hum) end)
		end
	end

	------------------------------------------------------------------ the rest of the party
	local partyF = new("Frame", { Size = UDim2.fromOffset(210, 160), Position = UDim2.new(0, 22, 0.5, -70), BackgroundTransparency = 1, Parent = gui }, { new("UIListLayout", { Padding = UDim.new(0, 8) }) })
	Hud.party = partyF -- Hud.place puts it where there is room
	local mates = {}
	local function refreshParty()
		local run = player:GetAttribute("Run")
		for _, pl in Players:GetPlayers() do
			local char = pl.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local m = mates[pl]
			if pl ~= player and run and pl:GetAttribute("Run") == run and hum then
				if not m then
					local f = new("Frame", { Size = UDim2.fromOffset(200, 42), BackgroundColor3 = P.void, BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = partyF }, { S.border(P.paper, 2) })
					m = { f = f, side = new("Frame", { Size = UDim2.new(0, 8, 1, 0), BorderSizePixel = 0, Parent = f }),
						name = text({ Text = "", Size = UDim2.new(1, -24, 0, 22), Position = UDim2.fromOffset(16, 2), FontFace = S.COMIC, TextSize = 18, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }) }
					m.back, m.fill, m.lag = bar(26, 9, f, 16, UDim2.new(1, -26, 0, 9))
					mates[pl] = m
				end
				local c = Characters.list[char:GetAttribute("CharId") or ""]
				local k = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				m.name.Text = pl.DisplayName:upper()
				Tag.mark(m.name, pl)
				m.side.BackgroundColor3 = onVoid(c and c.color or "A6FF45")
				m.fill.Size, m.fill.BackgroundColor3 = UDim2.fromScale(k, 1), k < 0.3 and P.blood or P.green
				tween(m.lag, 0.5, { Size = UDim2.fromScale(k, 1) })
			elseif m then
				m.f:Destroy()
				mates[pl] = nil
			end
		end
	end
	Players.PlayerRemoving:Connect(function(pl)
		if mates[pl] then mates[pl].f:Destroy() mates[pl] = nil end
	end)

	local nextParty = 0
	RunService.RenderStepped:Connect(function(dt)
		local t = os.clock()
		for _, s in slots do
			if s.ult then
				local full = vial >= 100
				s.shade.Size = UDim2.fromScale(1, 1 - vial / 100)
				s.count.Text = full and "" or vial .. "%"
				s.line.Thickness = full and 4 + math.sin(t * 7) * 1.5 or 3
				s.line.Color = full and P.green or P.gold
			elseif not s.ready then
				local left = s.cdEnd - t
				s.shade.Size = UDim2.fromScale(1, math.clamp(left / s.cdDur, 0, 1))
				s.count.Text = left > 0 and tostring(math.ceil(left)) or ""
				if left <= 0 then s.ready = true ready(s, true) end
			end
		end
		edge.UIStroke.Transparency = frac > 0 and frac < 0.3 and 0.45 + math.abs(math.sin(t * 3.2)) * 0.4 or 1
		if grist and shownGrist ~= grist then
			local step = (grist - shownGrist) * math.min(1, dt * 9)
			shownGrist = math.abs(grist - shownGrist) < 1 and grist or shownGrist + step
			gristL.Text = string.format("%d", math.floor(shownGrist + 0.5))
		elseif grist then
			gristL.Text = tostring(grist)
		end
		if t > nextParty then nextParty = t + 0.25 refreshParty() end
	end)
	return Hud
end
