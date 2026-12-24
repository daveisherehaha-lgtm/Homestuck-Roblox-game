--[[ The main menu: five comic panels over the living world, its pages, and the ways in and out of the lobby.
Drives MenuWorld (camera and events), Intro, Database, SettingsUI and Audio; owns no scenery of its own. ]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Characters = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Characters)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local SettingsUI = require(script.Parent.SettingsUI)
local World = require(script.Parent.MenuWorld)
local Intro = require(script.Parent.Intro)
local Database = require(script.Parent.Database)
local UI = require(script.Parent.UI)

local P, new, text, V = S.P, S.new, S.text, Vector3.new
local player = Players.LocalPlayer
local Menu = {}
local controls, FX, ambience -- handed over by Main

local gui = new("ScreenGui", { Name = "HSMenu", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 8, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })
local page = "off" -- off, intro, home, database, config, input, credits, leaving
local go

------------------------------------------------------------------ home: the comic panels
local ITEMS = {
	{ id = "play", name = "ENTER SESSION", icon = "house", note = "Four players. One board. No refunds.", shot = "portal", say = "The portal is open. It was open before you got here." },
	{ id = "database", name = "CHARACTER DATABASE", icon = "card", note = #Characters.order .. " files. Most of them damaged.", shot = "database", say = "Some of these files have started reading you." },
	{ id = "config", name = "SYSTEM CONFIGURATION", icon = "gear", note = "Adjust reality to taste.", shot = "config", say = "The gears do nothing. Please do not tell the gears." },
	{ id = "input", name = "INPUT MAPPING", icon = "key", note = "Tell your hands what they do.", shot = "input", say = "Somebody is going to want those keys back." },
	{ id = "credits", name = "CREDITS", icon = "pawn", note = "The responsible parties.", shot = "credits", say = "The audience has been seated since before there were seats." },
}
local column = new("Frame", { Size = UDim2.fromOffset(500, 560), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -560, 0.5, -10), BackgroundTransparency = 1, Parent = gui })
local columnScale = new("UIScale", { Parent = column })
local selected = 1
local function fitColumn() -- tall screens are limited by width, wide ones by height
	local vp = workspace.CurrentCamera.ViewportSize
	for _, it in ITEMS do if it.noteL then it.noteL.TextSize = vp.Y < 480 and 17 or 13 end end
	columnScale.Scale = math.clamp(math.min(vp.Y / 660, vp.X / 560), 0.42, 1.7) * math.min(Settings.values.size, 1.05)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitColumn)
Settings.onChange(fitColumn)

local statusL -- bottom terminal line
local function say(s) if statusL then task.spawn(Kit.type, statusL, "C:\\SBURB> " .. s, 45) end end

local function paintItem(it, on, quiet)
	local f = it.frame
	S.tween(f, 0.22, { Position = it.home + UDim2.fromOffset(on and 26 or 0, 0), Rotation = on and 0 or it.tilt })
	S.tween(it.shadow, 0.22, { Position = it.home + UDim2.fromOffset(on and 34 or 8, 8), Rotation = on and 0 or it.tilt })
	f.BackgroundColor3 = on and P.green or P.paper
	it.box.BackgroundColor3 = on and P.void or P.dusk
	it.tint(on and P.green or P.paper)
	it.arrow.Visible = on
	S.tween(it.icon, 0.3, { Rotation = on and 8 or 0 }, Enum.EasingStyle.Back)
	if on and not quiet then Audio.play("hover") end
end
local function choose(i, quiet)
	if page ~= "home" then return end
	if i ~= selected then paintItem(ITEMS[selected], false, true) end
	selected = i
	paintItem(ITEMS[i], true, quiet)
	if not quiet then
		World.glance(ITEMS[i].shot)
		say(ITEMS[i].say)
	end
end

local y = 0
for i, it in ITEMS do
	local h, x = i == 1 and 128 or 94, ({ 0, 34, 8, 44, 20 })[i]
	it.home, it.tilt = UDim2.fromOffset(x, y), ({ -1.2, 0.8, -0.6, 0.9, -0.8 })[i]
	it.shadow = new("Frame", { Size = UDim2.fromOffset(440, h), Position = it.home + UDim2.fromOffset(8, 8), Rotation = it.tilt, BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = column })
	it.frame = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(440, h), Position = it.home, Rotation = it.tilt, BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 2, SelectionImageObject = Kit.ring, Parent = column }, { S.border(P.void, 4) })
	it.box = new("Frame", { Size = UDim2.new(0, h, 1, 0), BackgroundColor3 = P.dusk, BorderSizePixel = 0, ZIndex = 3, Parent = it.frame })
	it.icon, it.tint = Kit.pixels(it.icon, i == 1 and 8 or 6, P.paper, it.box)
	for _, d in it.icon:GetDescendants() do d.ZIndex = 4 end
	it.icon.ZIndex = 4
	text({ Text = string.format("%02d", i), Size = UDim2.fromOffset(40, 14), Position = UDim2.new(1, -44, 0, 8), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.dusk, ZIndex = 3, Parent = it.frame })
	text({ Text = it.name, Size = UDim2.new(1, -h - 34, 0, i == 1 and 62 or 44), Position = UDim2.fromOffset(h + 16, i == 1 and 22 or 14), FontFace = S.COMIC, TextSize = i == 1 and 58 or 36, TextColor3 = P.void, ZIndex = 3, Parent = it.frame })
	it.noteL = text({ Text = it.note, Size = UDim2.new(1, -h - 20, 0, 18), Position = UDim2.fromOffset(h + 18, i == 1 and 88 or 60), FontFace = S.BOLD, TextSize = 13, TextColor3 = P.dusk, ZIndex = 3, Parent = it.frame })
	it.arrow = text({ Text = "<==", Size = UDim2.fromOffset(60, h), Position = UDim2.new(1, 14, 0, 0), FontFace = S.HEAVY, TextSize = 24, TextColor3 = P.green, TextStrokeTransparency = 0.3, Visible = false, ZIndex = 3, Parent = it.frame })
	it.frame.MouseEnter:Connect(function() choose(i) end)
	it.frame.SelectionGained:Connect(function() choose(i) end)
	it.frame.Activated:Connect(function() if page == "home" then selected = i go(it.id) end end)
	y += h + 14
end

------------------------------------------------------------------ the strip along the bottom, and the readout in the corner
local strip = new("Frame", { Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 1, 30), BackgroundColor3 = P.void, BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = gui })
new("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = strip })
statusL = text({ Text = "", Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.fromOffset(16, 0), FontFace = S.BOLD, TextSize = 14, TextColor3 = P.green, TextTruncate = Enum.TextTruncate.AtEnd, Parent = strip })
local helpL = text({ Text = "", Size = UDim2.new(0.5, -16, 1, 0), Position = UDim2.fromScale(0.5, 0), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 12, TextColor3 = P.paper, Parent = strip })
local readout = new("Frame", { Size = UDim2.fromOffset(250, 74), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 18), BackgroundColor3 = P.void, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false, Parent = gui }, { S.border(P.paper, 2) })
local readScale = new("UIScale", { Parent = readout })
local readL = text({ Text = "", Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(12, 0), FontFace = S.BOLD, TextSize = 13, TextColor3 = P.paper, RichText = true, Parent = readout })

local by = text({ Name = "By", Text = "HOMESTUCK IS BY ANDREW HUSSIE · THIS IS AN UNOFFICIAL FAN GAME", Size = UDim2.new(0.6, 0, 0, 20), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -36), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 13,
	TextColor3 = P.paper, TextStrokeTransparency = 0.2, Visible = false, Parent = gui }) -- on the title screen, where everybody passes
local IDLE_LINES = { "session stable. definition of stable pending.", "the white king would like a word. he does not have a mouth.", "413 checks placed. 412 checks accounted for.", "time is passing normally in most rooms.",
	"reminder: you are somewhere between two moves.", "a salamander has filed a complaint. it says glub.", "nothing is behind the sun.", "nobody has fallen off the board today. it is early.", "somebody is already dead, and they are being very nice about it." }
local function help()
	local pad, touch = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad, UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local home = page == "home"
	helpL.Text = touch and "" or pad and (home and "A SELECT" or "B BACK") or home and "UP/DOWN  ENTER" or (page == "database" and "LEFT/RIGHT FILE   ENTER CONFIRM   BACKSPACE BACK" or "BACKSPACE BACK")
end
local function readouts()
	local p = UI.profile
	readL.Text = string.format('<font color="#A6FF45">CLIENT</font>  %s\n<font color="#E7C94B">GRIST</font>   %s\n<font color="#8D7CEB">RUNG</font>    %s', player.DisplayName:gsub("[<>&]", ""):upper(), p and p.Grist or "...", p and p.Rung or "...")
end

------------------------------------------------------------------ pages
local back = Kit.chip({ Text = "<== BACK", Size = UDim2.fromOffset(150, 42), Position = UDim2.fromOffset(20, 18), TextSize = 18, FontFace = S.HEAVY, Visible = false, ZIndex = 30, Parent = gui }, function() go("home") end)
local holder = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui })
local fitFrame = new("Frame", { Size = UDim2.fromOffset(640, 640), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, Parent = holder })
local fitScale = Kit.page(fitFrame, 640, 640, 90, { onClose = function() go("home") end, bottom = 22 })
local _, openSettings = SettingsUI.build(fitFrame, { onClose = function() go("home") end, onReplay = function() Menu.replay() end })

local credits = new("Frame", { Size = UDim2.fromOffset(600, 636), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.36, 0.5), BackgroundColor3 = P.paper, BorderSizePixel = 0, Rotation = -0.7, Visible = false, Parent = gui }, { S.border(P.void, 5) })
Kit.page(credits, 600, 636, 150, { onClose = function() go("home") end, bottom = 22 })
text({ Text = "THE RESPONSIBLE PARTIES", Size = UDim2.new(1, -40, 0, 60), Position = UDim2.fromOffset(24, 12), FontFace = S.COMIC, TextSize = 50, TextColor3 = P.void, Parent = credits })
do -- first, and biggest: whose it is
	local f = new("Frame", { Name = "Hussie", Size = UDim2.new(1, -48, 0, 176), Position = UDim2.fromOffset(24, 82), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = credits })
	new("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = f })
	text({ Text = "HOMESTUCK", Size = UDim2.new(1, -40, 0, 30), Position = UDim2.fromOffset(26, 10), FontFace = S.COMIC, TextSize = 28, TextColor3 = P.green, Parent = f })
	text({ Text = "CREATED BY ANDREW HUSSIE", Size = UDim2.new(1, -40, 0, 46), Position = UDim2.fromOffset(26, 38), FontFace = S.COMIC, TextSize = 44, TextColor3 = P.paper, Parent = f })
	text({ Text = "MS Paint Adventures, 2009 to 2016. The story, its world, its characters, its signs and its words belong to Andrew Hussie and Homestuck's rights holders, with thanks to every artist and musician who worked on it. SUPABURB is an unofficial fan game. If you haven't read the comic, go and read it.",
		Size = UDim2.new(1, -44, 0, 82), Position = UDim2.fromOffset(26, 88), FontFace = S.CLEAN, TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = P.paper, Parent = f })
end
local creditY = 276
for _, c in {
	{ "CONCEPT AND DIRECTION", "The person who made this place. They asked for falling checkerboards. They got falling checkerboards." },
	{ "OUTFITS (ROBLOX CATALOG)", "SKAIA NET, Quick Dive, Soup's Madhouse, Sigma Rizzlers Ohio Clothing, Sillycon Valley, NYCTO'S CESSPOOL, AlumxX, Viridiantly, Furude Shrine, VoidThe_Unknown, Bicyclopss, Cultist_Daniel, NBC Shirt Makers, mametchi. Hoods: Hivebent. Horns: Archie's UGC Workshop." },
	{ "SOUND", "Recordings from APM Music and Pro Sound Effects, licensed through Roblox. The eight-note theme belongs to this game." },
	{ "SPECIAL THANKS", "The salamander. Whoever is behind the sun. You, for reading credits." },
} do
	local tall = math.ceil(#c[2] / 70) * 20 + 4 -- the outfit makers are the longest, and nobody is to be left out
	text({ Text = c[1], Size = UDim2.new(1, -48, 0, 16), Position = UDim2.fromOffset(26, creditY), FontFace = S.PIXEL, TextSize = 11, TextColor3 = P.blood, Parent = credits })
	text({ Text = c[2], Size = UDim2.new(1, -52, 0, tall), Position = UDim2.fromOffset(26, creditY + 20), FontFace = S.CLEAN, TextSize = 18, TextColor3 = P.void, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = credits })
	creditY += tall + 32
end

local function placePanels() -- beside the scenery on wide screens, in front of it on narrow ones
	local vp = workspace.CurrentCamera.ViewportSize
	local wide = vp.X / vp.Y > 1.5
	local short = vp.Y < 480 -- phones: the frame around the pages gives way to the pages
	back.Text, back.Size = short and "<==" or "<== BACK", UDim2.fromOffset(short and 56 or 150, 42)
	back.Position = short and UDim2.new(0.5, (Database.gap and Database.gap() or 0) + 8, 0, 8) or UDim2.fromOffset(GuiService.TopbarInset.Min.X + 12, 14) -- Roblox's own buttons have the top left corner
	strip.Size, readScale.Scale = UDim2.new(1, 0, 0, short and 22 or 30), short and 0.62 or 1
	if strip.Position.Y.Offset < 0 then strip.Position = UDim2.new(0, 0, 1, -strip.Size.Y.Offset) end
	wide = wide and not short -- those have the whole width of a phone to themselves
	local k = fitScale.Scale * 320 -- half of it
	fitFrame.Position, credits.Position = wide and UDim2.new(0, math.min(vp.X * 0.7, vp.X - k - 24), 0.5, 0) or UDim2.fromScale(0.5, 0.5), UDim2.fromScale(wide and 0.34 or 0.5, 0.5)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(placePanels)
fitScale:GetPropertyChangedSignal("Scale"):Connect(placePanels)
placePanels()
local wanted -- where a controller's ring belongs
local function padFocus(inst)
	wanted = inst
	GuiService.SelectedObject = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and inst or nil
end
task.spawn(function() -- Roblox drops it when it comes before the thing itself is on screen, as after the opening: then A did nothing
	while true do
		task.wait(0.2)
		if wanted and not GuiService.SelectedObject and not UI.reading() and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = wanted end
	end
end)
local function slide(on)
	S.tween(column, on and 0.55 or 0.3, { Position = UDim2.new(0, on and 34 or -900, 0.5, -10) }, on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
	S.tween(strip, 0.35, { Position = UDim2.new(0, 0, 1, on ~= nil and -strip.Size.Y.Offset or 30) })
end

local LINES = { database = "opening archive. please excuse the gaps.", config = "you may touch anything. it may touch back.", input = "press things. it is encouraged.", credits = "please remain seated. they will notice if you leave." }
local leave
go = function(to)
	if page == to or page == "leaving" or page == "off" then return end
	if to == "play" then leave() return end
	local was = page
	page = to
	if was == "database" then Database.show(false) end
	if was ~= "intro" then
		Audio.play(to == "home" and "back" or "whoosh", 0.8)
		Kit.bars(gui, 0.12, 6)
	end
	local home = to == "home"
	slide(home)
	by.Visible = home
	back.Visible, readout.Visible = not home and (to == "database" or not Kit.short()), home -- on a phone the others have an X in the corner
	fitFrame.Visible, credits.Visible = to == "config" or to == "input", to == "credits"
	if fitFrame.Visible then openSettings(to) end
	World.shot(to, was == "intro" and 2.4 or 1.5)
	World.allowEvents(to ~= "database") -- nothing should interrupt reading
	Audio.mood(to == "database" and "database" or "menu", 1.6)
	if to == "database" then Database.show(true) end
	if home then
		for i, it in ITEMS do paintItem(it, i == selected, true) end
		say("welcome" .. (was == "intro" and "" or " back") .. ", " .. player.DisplayName .. ".")
	else
		say(LINES[to])
	end
	help()
	readouts()
	padFocus(home and ITEMS[selected].frame or to == "database" and Database.first or back)
end

------------------------------------------------------------------ in and out
local function touchButtons(on) -- the on-screen combat buttons have no business on a menu
	GuiService.TouchControlsEnabled = on
	local cas = player.PlayerGui:FindFirstChild("ContextActionGui")
	if cas then cas.Enabled = on end
end
local function enter() -- hand the screen to the menu world
	UI.menuOpen = true
	UI.hideHud("menu", true)
	touchButtons(false)
	controls:Disable()
	World.show(true)
	gui.Enabled = true
end
leave = function() -- through the portal, out above the lobby, down to the player
	page = "leaving"
	slide(nil)
	S.tween(column, 0.3, { Position = UDim2.new(0, -900, 0.5, -10) }, Enum.EasingStyle.Quad)
	readout.Visible, back.Visible, by.Visible = false, false, false
	World.allowEvents(false)
	padFocus(nil)
	Audio.play("portal")
	Audio.play("windup", 0.8, 0.8)
	Audio.mood("off", 2.2)
	local p0, l0, f0 = World.camera()
	local t0, T = os.clock(), 2.3
	local hole = V(-26, 34, 124)
	World.direct(function()
		local k = math.clamp((os.clock() - t0) / T, 0, 1)
		local e = k * k * k
		World.surge(math.min(1, k * 1.4))
		return p0:Lerp(hole, e) + V(0, math.sin(k * math.pi) * 5, 0), l0:Lerp(hole + V(0, 0, 60), math.min(1, k * 2.2)), f0 + 44 * e, e * 1.6
	end)
	local all = new("ScreenGui", { Name = "HSPortal", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 9, Parent = gui.Parent }) -- the menu's own stops at a phone's notch
	local cover = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.green, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = all })
	task.wait(T - 0.45)
	S.tween(cover, 0.45, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad)
	task.wait(0.5)
	S.tween(cover, 0.15, { BackgroundColor3 = P.paper })
	World.show(false)
	ambience()
	Audio.mood("game", 3)
	Audio.play("whomp", 0.8)
	UI.hideHud("menu", false)
	FX.arrive(function()
		UI.menuOpen = false
		touchButtons(true)
		controls:Enable()
		page = "off"
	end)
	S.tween(cover, 0.8, { BackgroundTransparency = 1 })
	task.wait(0.8)
	all:Destroy()
	gui.Enabled = false
end

local function opening(full)
	page = "intro"
	slide(nil)
	column.Position = UDim2.new(0, -900, 0.5, -10)
	readout.Visible, back.Visible, fitFrame.Visible, credits.Visible, by.Visible = false, false, false, false, false
	World.allowEvents(false)
	Intro.play(full, function() go("home") end)
end
function Menu.play() if page == "home" then go("play") end end -- ENTER SESSION from code (test scripts)
function Menu.replay() if page == "config" or page == "input" then opening(true) end end
function Menu.open() -- from the lobby
	if page ~= "off" or player:GetAttribute("Run") or player:GetAttribute("Transforming") or FX.inCinematic() then return end
	page = "intro"
	UI.menuOpen = true
	Audio.play("whoosh", 0.7)
	UI.wipe(function()
		enter()
		World.shot("title", 0.01)
		go("home")
	end)
end
function Menu.start(c, fx, amb)
	controls, FX, ambience = c, fx, amb
	enter()
	local wait_ = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 100, Parent = gui })
	task.spawn(Intro.prefetch)
	local t0 = os.clock()
	while not UI.profile and os.clock() - t0 < 12 do task.wait() end -- it says whether the opening has been seen
	opening(not Settings.values.introSeen)
	task.wait()
	wait_:Destroy()
end

------------------------------------------------------------------ input beyond clicking
UserInputService.InputBegan:Connect(function(i, gp)
	if page == "off" or page == "intro" or page == "leaving" or SettingsUI.listening then return end
	local k = i.KeyCode
	if page ~= "home" then
		if UI.reading() then -- a character file is open over the menu
			if k == Enum.KeyCode.Backspace or k == Enum.KeyCode.ButtonB then UI.close() end
			return
		end
		if k == Enum.KeyCode.Backspace or k == Enum.KeyCode.ButtonB then go("home") end
		return
	end
	if k == Enum.KeyCode.Up or k == Enum.KeyCode.W then choose((selected - 2) % #ITEMS + 1)
	elseif k == Enum.KeyCode.Down or k == Enum.KeyCode.S then choose(selected % #ITEMS + 1)
	elseif (k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter) and not GuiService.SelectedObject then Audio.play("select") go(ITEMS[selected].id)
	elseif not gp and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		local at, on = World.consortScreen()
		if on and (at - Vector2.new(i.Position.X, i.Position.Y + GuiService:GetGuiInset().Y)).Magnitude < 70 then World.poke() end
	end
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	help()
	if page == "home" then padFocus(ITEMS[selected].frame) end
end)
UI.onProfile = function() readouts() Database.refresh() end -- UI calls this whenever the profile changes
Database.build(gui)
placePanels() -- BACK stands beside it on a phone
task.spawn(function()
	while true do
		task.wait(11)
		if page == "home" then say(IDLE_LINES[math.random(#IDLE_LINES)]) end
	end
end)

return Menu
