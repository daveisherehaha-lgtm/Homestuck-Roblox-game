--[[ All 2D interface: combat HUD, session objective, notifications, cinematic overlays and the menus
(character showcase, companions, emotes, captchalogue lore cards, settings). Built on the SKAIANET design system
in Style.luau; read that header before changing anything here. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Cards = require(Shared.Cards)
local Skins = require(Shared.Skins)
local Companions = require(Shared.Companions)
local CompanionSprites = require(Shared.CompanionSprites)
local Content = require(Shared.Content)
local S = require(script.Parent.Style)
local Poses = require(script.Parent.Poses)
local GodTiers = require(script.Parent.GodTiers)
local Settings = require(script.Parent.Settings)
local Kit = require(script.Parent.Kit)

local C, new, text, button, tween, hex, SZ = S.C, S.new, S.text, S.button, S.tween, S.hex, S.SIZE
local UI = { menuOpen = false, profile = nil, showcase = function() end, openFile = function() end, onFiles = function() end, openMastery = function() end, openShowcase = function() end, openStickers = function() end, -- the last two are Files'
	settings = Settings.values, mainMenu = function() end } -- mainMenu is wired by Main
local player = Players.LocalPlayer

local function request(...)
	local ok, a, b, c = pcall(Net.Request.InvokeServer, Net.Request, ...)
	if ok and not a and b == "Slow down." then -- turned away for coming right behind another request (a preview loading): nothing was done, so once more
		task.wait(0.2)
		ok, a, b, c = pcall(Net.Request.InvokeServer, Net.Request, ...)
	end
	if not ok then return false, "Couldn't reach the server." end
	return a, b, c
end
local function keyLabel(i) -- what the player actually presses on this device
	return Settings.label("ability" .. i)
end
local function tint(c, k) return hex(c):Lerp(C.white, k) end
local function ink(c) c = hex(c) return S.onColor(c) == C.ink and c:Lerp(C.ink, 0.45) or c end -- a light colour darkened until it reads on paper

UI.request = request

local pg = player:WaitForChild("PlayerGui")
local gui = new("ScreenGui", { Name = "HS", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, Parent = pg })
-- full-screen layers live in their own unscaled gui so letterboxes and flashes always cover the whole screen
local overlay = new("ScreenGui", { Name = "HSOverlay", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 5, Parent = pg })
local scale = new("UIScale", { Parent = gui })
local function rescale()
	local vp = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.clamp(math.min(vp.Y / 760, vp.X / 1240), 0.5, 1.15) * UI.settings.size
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
rescale()

UI.gui = gui
local hiddenBy = {} -- the HUD shows only when nothing (cinematic, title screen) is hiding it
local mutedLabels = {} -- world name tags and signs, off while the camera is telling a story
local function hideHud(why, on)
	hiddenBy[why] = on or nil
	gui.Enabled = next(hiddenBy) == nil
	if not gui.Enabled then
		for _, b in workspace:GetDescendants() do
			if b:IsA("BillboardGui") and b.Enabled and not b:GetAttribute("Scenery") then
				b.Enabled = false
				table.insert(mutedLabels, b)
			end
		end
	else
		for _, b in mutedLabels do b.Enabled = true end
		table.clear(mutedLabels)
	end
end

local function card(props) -- the base surface: paper, 2px ink border
	props.BackgroundColor3 = props.BackgroundColor3 or C.paper
	props.BorderSizePixel = 0
	return new("Frame", props, { S.border() })
end

------------------------------------------------------------------ combat HUD
local Hud = require(script.Parent.Hud)(UI, gui, overlay)
UI.refreshAbilities, UI.cooldown, UI.cooldownCut, UI.setAspect, UI.boss, UI.bossBar = Hud.refresh, Hud.cooldown, Hud.cooldownCut, Hud.aspect, Hud.boss, Hud.bossBar
Settings.onChange(function() rescale() Hud.refresh() end)
------------------------------------------------------------------ session objective
local obj = new("Frame", { Size = UDim2.fromOffset(540, 74), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), BackgroundColor3 = S.P.void, BackgroundTransparency = 0.12, BorderSizePixel = 0, Visible = false, Parent = gui }, { S.border(S.P.paper, 2) })
new("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = C.sburb, BorderSizePixel = 0, Parent = obj })
Kit.bigger(obj, 1.25)
local objFloor = text({ Text = "", Size = UDim2.new(1, -28, 0, 26), Position = UDim2.fromOffset(20, 4), FontFace = S.COMIC, TextSize = 24, TextColor3 = S.P.green, Parent = obj })
local objText = text({ Text = "", Size = UDim2.new(1, -28, 0, 18), Position = UDim2.fromOffset(20, 31), FontFace = S.BOLD, TextSize = 14, TextColor3 = S.P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = obj })
local objMeta = text({ Text = "", Size = UDim2.new(1, -28, 0, 14), Position = UDim2.fromOffset(20, 53), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = S.P.dream, Parent = obj })
local objOn = text({ Text = "", Size = UDim2.new(1, -28, 0, 26), Position = UDim2.fromOffset(16, 5), FontFace = S.COMIC, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Right, Parent = obj })
local objState = text({ Text = "", Size = UDim2.new(1, -28, 0, 14), Position = UDim2.fromOffset(16, 53), FontFace = S.BOLD, TextSize = SZ.caption, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = S.P.paper, Parent = obj })

------------------------------------------------------------------ notifications (Pesterchum log lines)
local toasts = new("Frame", { Size = UDim2.fromOffset(520, 320), Position = UDim2.new(0.5, -260, 0, 164), BackgroundTransparency = 1, Parent = gui },
	{ new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center }) })

function UI.room() -- where a boss has his face nothing is written: while one is on, messages come up over the abilities. While blows fall the objective is two lines
	local on = UI.bossBar.Visible
	Kit.bossOn = on
	local brawl = Kit.brawl()
	obj.Size, objMeta.Visible, objState.Visible = UDim2.fromOffset(540, brawl and 54 or 74), not brawl, not brawl
	obj.Visible = UI.objOn == true and not (on and Kit.bossFloor and not Kit.short()) -- his name says it already, and his bar hangs there (client/Hud)
	toasts.Position = on and UDim2.new(0.5, -260, 1, Kit.short() and -470 or -526) or UDim2.new(0.5, -260, 0, brawl and (Kit.short() and 92 or 78) or 164)
	toasts.UIListLayout.VerticalAlignment = on and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
	if UI.news and not Kit.held() then -- what waited for the floor to end: the newest four, or five
		local list = UI.news
		UI.news = nil
		local from = #list > 5 and #list - 3 or 1
		if from > 1 then UI.toast(from - 1 .. " MORE THINGS DONE · THEY ARE ALL IN GOALS AND FILES", "A6FF45") end
		for i = from, #list do task.delay((i - from) * 1.7 + (from > 1 and 1.7 or 0.3), UI.toast, list[i][1], list[i][2], list[i][3], true) end -- (a fight that has begun by then keeps the rest)
	end
end
function UI.warn(msg, color) -- what saves you is as big as a shout: over the abilities, for as long as it takes to read
	if UI.warned then UI.warned:Destroy() end
	local l = text({ Text = msg:upper(), Size = UDim2.fromOffset(900, 60), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -200), FontFace = S.COMIC, TextSize = Kit.short() and 52 or 44,
		TextColor3 = hex(color), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, Parent = gui })
	new("UIStroke", { Color = S.P.void, Thickness = 5, Parent = l })
	local pop = new("UIScale", { Scale = 1.5, Parent = l })
	tween(pop, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	UI.warned = l
	task.delay(2.6, l.Destroy, l)
end
UI.bossBar:GetPropertyChangedSignal("Visible"):Connect(UI.room)
Kit.onBrawl(UI.room)
function UI.toast(msg, color, small, later) -- later: news that waits for the end of the floor. (no new locals out here: this file is at Luau's limit of 200)
	local me = game:GetService("Players").LocalPlayer
	if later and Kit.held() then
		if small then return end -- a count on its way up: the next one says it again
		UI.news = UI.news or {}
		table.insert(UI.news, { msg, color, false })
		return
	end
	if me:GetAttribute("Run") or me:GetAttribute("Match") then -- two at a time in a fight: whatever is oldest makes room
		local up = {}
		for _, g in toasts:GetChildren() do if g:IsA("CanvasGroup") then table.insert(up, g) end end
		table.sort(up, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		for i = 1, #up - (Kit.brawl() and 0 or 1) do up[i]:Destroy() end
	end
	UI.toasted = (UI.toasted or 0) + 1
	local edge = S.border(S.P.paper, 2) -- a group doesn't take its own outline along when it fades
	edge.Transparency = 1
	local g = new("CanvasGroup", { Size = UDim2.fromOffset(small and 200 or 500, small and 28 or 36), BackgroundColor3 = S.P.void,
		BorderSizePixel = 0, GroupTransparency = 1, LayoutOrder = UI.toasted, Parent = toasts }, { edge })
	new("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = color and hex(color) or S.P.green, BorderSizePixel = 0, Parent = g })
	text({ Text = small and msg or ("-- " .. msg .. " --"), Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(16, 0), FontFace = S.BOLD, TextColor3 = S.P.paper,
		TextSize = small and SZ.caption or SZ.body, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Parent = g })
	tween(g, 0.18, { GroupTransparency = 0 })
	tween(edge, 0.18, { Transparency = 0 })
	task.delay(small and 1.1 or 3.4, function()
		tween(g, 0.35, { GroupTransparency = 1 })
		tween(edge, 0.35, { Transparency = 1 })
		task.wait(0.4)
		g:Destroy()
	end)
end

UI.hideHud = hideHud
------------------------------------------------------------------ cinematic overlays (unscaled)
local barTop = new("Frame", { Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 20, Parent = overlay })
local barBot = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0),
	BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 20, Parent = overlay })
local skipL = text({ Text = "", Size = UDim2.new(1, -72, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextSize = SZ.caption, FontFace = S.BOLD,
	TextColor3 = C.page, ZIndex = 21, TextTransparency = 1, Parent = barBot })
function UI.letterbox(on)
	skipL.Text = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "TAP TO SKIP" or "PRESS ANY KEY TO SKIP"
	tween(barTop, 0.3, { Size = UDim2.fromScale(1, on and 0.1 or 0) })
	tween(barBot, 0.3, { Size = UDim2.fromScale(1, on and 0.1 or 0) })
	tween(skipL, 0.3, { TextTransparency = on and 0 or 1 })
	hideHud("cine", on) -- the HUD steps aside during cinematics
end

-- Title card: a "==> BE DAVE." command line on paper, slid in from the left with a bar in the character's colour
local titleG = new("CanvasGroup", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 104), Position = UDim2.new(0.06, 0, 0.62, 0), Rotation = -2,
	BackgroundColor3 = C.paper, BorderSizePixel = 0, GroupTransparency = 1, Visible = false, ZIndex = 22, Parent = overlay },
	{ S.border(C.ink, 6), new("UIPadding", { PaddingRight = UDim.new(0, 30) }) })
local titleBar = new("Frame", { Size = UDim2.new(0, 18, 1, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 22, Parent = titleG })
local titleL = text({ Text = "", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 60), Position = UDim2.fromOffset(38, 8),
	FontFace = S.COMIC, TextSize = 60, ZIndex = 22, Parent = titleG })
local subL = text({ Text = "", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), Position = UDim2.fromOffset(40, 74),
	FontFace = S.BOLD, TextSize = SZ.body, TextColor3 = C.dim, ZIndex = 22, Parent = titleG })
local titleToken = 0
function UI.title(main, sub, color, dur)
	titleToken += 1
	local my = titleToken
	titleL.TextSize, titleL.Text, subL.Text = 60, main or "", (sub or ""):upper()
	local room = overlay.AbsoluteSize.X * 0.88 - 80 -- a long command is written smaller rather than off the screen
	if titleL.TextBounds.X > room then titleL.TextSize = math.max(24, math.floor(60 * room / titleL.TextBounds.X)) end
	titleBar.BackgroundColor3 = hex(color or "000000")
	titleG.Visible = true
	titleG.Position = UDim2.new(0.06, -40, 0.62, 0)
	tween(titleG, 0.45, { Position = UDim2.new(0.06, 0, 0.62, 0), GroupTransparency = 0 })
	task.delay(dur or 2, function()
		if my ~= titleToken then return end
		tween(titleG, 0.4, { GroupTransparency = 1 })
		task.wait(0.4)
		if my == titleToken then titleG.Visible = false end -- the group fade does not hide its own border
	end)
end
local vignette = new("Frame", { Size = UDim2.new(1, -52, 1, -52), Position = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, ZIndex = 15, Parent = overlay },
	{ new("UIStroke", { Color = C.danger, Thickness = 26, Transparency = 1 }) })
function UI.damageFlash(blocked)
	vignette.UIStroke.Color = blocked and C.sburb or C.danger
	vignette.UIStroke.Transparency = 0.4
	tween(vignette.UIStroke, 0.45, { Transparency = 1 })
end
local tintF = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 14, Parent = overlay })
function UI.tint(color, dur)
	tintF.BackgroundColor3, tintF.BackgroundTransparency = color, 0.7
	tween(tintF, dur, { BackgroundTransparency = 1 })
end

function UI.floorCard(d)
	UI.title("==> " .. d.name:upper(), d.rest and d.objective or (d.total and string.format("FLOOR %d/%d", d.idx, d.total) or "ROOM " .. d.idx) .. " · " .. (d.objective or ""), "A6FF45", 2.5)
	for i, e in d.on or {} do task.delay(1.2 * i, function() UI.toast(e.name .. " · " .. e.text, e.color) end) end -- what is going on here (shared/Events)
end

------------------------------------------------------------------ objective markers (Nannasprite)
local markerFolder = Instance.new("Folder")
markerFolder.Name = "Markers"
markerFolder.Parent = workspace
local function setMarkers(list)
	markerFolder:ClearAllChildren()
	local comps = player:GetAttribute("Companions") or ""
	if not string.find(comps, "nannasprite", 1, true) then return end
	for _, pos in list or {} do
		local p = B.part({ Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, CanCollide = false, CanQuery = false, CFrame = CFrame.new(pos + Vector3.new(0, 6, 0)), Parent = markerFolder })
		local bb = new("BillboardGui", { Size = UDim2.fromOffset(96, 26), AlwaysOnTop = true, Parent = p })
		local l = text({ Text = "HOO HOO!", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = SZ.caption,
			BackgroundTransparency = 0, BackgroundColor3 = C.paper, Parent = bb })
		S.border().Parent = l
	end
end

local showLobby, lobbyVisible -- the session lobby screen, below
function UI.setHud(d)
	Kit.floorDone, Kit.bossFloor, UI.objOn = d.done == true, d.boss == true, not d.clear and not d.lobby
	if d.clear then
		lobbyVisible(false)
		obj.Visible = false
		setMarkers(nil)
		return
	end
	if d.lobby then
		obj.Visible = false
		showLobby(d)
		return
	end
	lobbyVisible(false)
	UI.room()
	objFloor.Text = "==> " .. d.floor:upper()
	local on = d.on or {}
	objText.Text, objText.TextColor3 = on.order and "==> " .. on.order or d.objective, on.order and S.P.green or S.P.paper -- somebody's command goes first
	objOn.Text, objOn.TextColor3, objState.Text = on.event or "", hex(on.color or "FFFFFF"), on.state or ""
	objMeta.Text = string.format("%s · DREAM SELVES %d%s", d.total and string.format("FLOOR %d/%d · DEPTH %d", d.idx, d.total, d.depth) or "ROOM " .. d.idx, d.lives, on.twist and (" · " .. on.twist) or "")
	setMarkers(d.markers)
end

------------------------------------------------------------------ menus
local menus = {}
UI.menus = menus -- client/Pad
local function window(w, h, title, color)
	local m, body = S.window({ Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, ZIndex = 5, Parent = gui },
		title, color, function() UI.close() end)
	Kit.page(m, w, h, 0, { under = scale, onClose = function() UI.close() end })
	return m, body
end

-- Roblox's chat draws over everything and takes the clicks. On a small screen it lies on a window's bottom right button, so it steps aside.
local function chatAside(m)
	local T = game:GetService("TextChatService")
	local win, line = T:FindFirstChildOfClass("ChatWindowConfiguration"), T:FindFirstChildOfClass("ChatInputBarConfiguration")
	if not (win and line) then return end
	local over = false
	for _, c in m and { win, line } or {} do
		local a, b, p, q = c.AbsolutePosition, c.AbsolutePosition + c.AbsoluteSize, m.AbsolutePosition, m.AbsolutePosition + m.AbsoluteSize
		over = over or (a.X < q.X and b.X > p.X and a.Y < q.Y and b.Y > p.Y)
	end
	win.Enabled, line.Enabled = not over, not over
end

function UI.close()
	if menus.results.Visible and player:GetAttribute("Run") then task.spawn(request, "leave") end -- closing the results ends the session
	for _, m in menus do m.Visible = false end
	UI.menuOpen = hiddenBy.menu == true -- closing a character's file over the main menu leaves that open
	chatAside()
end

function UI.reading() for _, m in menus do if m.Visible then return true end end return false end -- a window is open; the main menu isn't one
function UI.adopt(name, m) menus[name] = m end -- a window made in another file, which then closes with the rest
function UI.present(m) -- open one of those where it stands
	UI.close()
	m.Visible, UI.menuOpen = true, true
	chatAside(m)
end

local function owned(id, form) return UI.profile and UI.profile.Owned[id .. "_" .. form] end

------------------------------------------------------------------ CHARACTER SHOWCASE (Pesterchum chumroll)
local charMenu, cBody = window(1040, 600, "PESTERCHUM // CHUMROLL · ALCHEMITER", C.pester)
menus.characters = charMenu
local selId, selForm = "john", "O"
local showChar

-- roster: one tile per character in their canon text colour, initials as the portrait
local roster = new("ScrollingFrame", { Size = UDim2.new(0, 312, 1, -44), Position = UDim2.fromOffset(8, 8), CanvasSize = UDim2.fromOffset(0, 752), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6,
	ScrollBarImageColor3 = C.ink, Parent = cBody }, { new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 8) }) }) -- padding keeps tile borders from being clipped
local tiles = {}
local function section(label, y)
	text({ Text = label, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, y), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = roster })
	S.rule({ Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, y + 15), BackgroundColor3 = C.dim, Parent = roster })
end
section("KIDS · BETA SESSION", 0)
section("KIDS · ALPHA SESSION", 94)
section("TROLLS · ALTERNIA", 188)
section("TROLLS · BEFORUS", 422)
section("GUARDIANS", 656)
local TOP = { alpha = 114, beforus = 442, guardian = 676 } -- top edge of each group's tiles
local seen = { [20] = 0, [114] = 0, [208] = 0, [442] = 0, [676] = 0 } -- tiles placed so far in each group
for _, id in Characters.order do
	local c = Characters.list[id]
	local y0 = TOP[c.group] or (c.troll and 208 or 20)
	local col, row = seen[y0] % 4, seen[y0] // 4
	seen[y0] += 1
	local t = button({ Text = "", Size = UDim2.fromOffset(68, 64), Position = UDim2.fromOffset(col * 76, y0 + row * 70) }, function() showChar(id, "O") end)
	local ini = text({ Text = c.initials, Size = UDim2.new(1, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.HEAVY, TextSize = 26, Parent = t })
	local nm = text({ Text = c.name:match("^(%S+)"):upper(), Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 36), TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = S.BOLD, TextSize = 10, Parent = t })
	local tag = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -15), TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = S.BOLD, TextSize = 9, Parent = t })
	t.Parent = roster
	tiles[id] = { b = t, ini = ini, nm = nm, tag = tag, y = y0 + row * 70 }
end
local legend = text({ Text = "COLOUR = OWNED · GT = GOD TIER · ● = IN USE", Size = UDim2.fromOffset(296, 14), Position = UDim2.new(0, 12, 1, -26),
	FontFace = S.BOLD, TextSize = 9, TextColor3 = C.dim, Parent = cBody })

local function refreshTiles()
	local p = UI.profile
	for id, t in tiles do
		local c = Characters.list[id]
		local have, gt = owned(id, "O"), owned(id, "GT")
		local col = hex(c.color)
		t.b:SetAttribute("Base", have and c.color or "EDEBF0")
		t.b:SetAttribute("Hover", have and tint(c.color, 0.25):ToHex() or "A6FF45")
		t.b.BackgroundColor3 = have and col or C.paper
		local fg = have and S.onColor(col) or ink(col)
		t.ini.TextColor3, t.nm.TextColor3, t.tag.TextColor3 = fg, have and fg or C.ink, have and fg or C.dim
		local inUse = p and p.Selected == id
		t.tag.Text = (inUse and "● " or "") .. (gt and "GT" or (have and "" or (c.price .. " G")))
		t.b.UIStroke.Thickness = id == selId and 4 or 2
		t.b.Position = UDim2.fromOffset(t.b.Position.X.Offset, t.y - (id == selId and 3 or 0))
	end
end

-- stage: the player's own avatar, dressed, posed and armed, on a backdrop in the character's palette
local stage = new("Frame", { Size = UDim2.new(0, 384, 1, -24), Position = UDim2.fromOffset(324, 12), BackgroundColor3 = C.ink, BorderSizePixel = 0,
	ClipsDescendants = true, Parent = cBody }, { S.border() })
local stageWord = text({ Text = "", Size = UDim2.fromOffset(560, 150), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.82, 0.5),
	Rotation = 90, TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.HEAVY, TextSize = 132, TextTransparency = 0.7, Parent = stage })
local stageFloor = new("Frame", { Size = UDim2.new(1, 0, 0, 96), Position = UDim2.new(0, 0, 1, -96), BackgroundColor3 = C.ink, BackgroundTransparency = 0.55,
	BorderSizePixel = 0, Parent = stage })
local view = new("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 150, 160),
	LightColor = C.white, LightDirection = Vector3.new(-0.5, -1, -0.7), ZIndex = 2, Parent = stage })
local world = new("WorldModel", { Parent = view })
local vcam = new("Camera", { FieldOfView = 34, Parent = view })
view.CurrentCamera = vcam
local stageNote = text({ Text = "", Size = UDim2.new(1, -16, 0, 14), Position = UDim2.new(0, 8, 1, -22), FontFace = S.BOLD, TextSize = SZ.caption,
	TextColor3 = C.white, ZIndex = 3, Parent = stage })
local fileBtn = button({ Name = "FileBtn", Text = "FILE", Size = UDim2.fromOffset(112, 28), Position = UDim2.new(1, -120, 0, 8), ZIndex = 4 }, function() UI.openFile(selId) end)
fileBtn.Parent = stage
local wardBtn = button({ Name = "WardrobeBtn", Text = "WARDROBE", Size = UDim2.fromOffset(112, 28), Position = UDim2.new(1, -120, 0, 42), ZIndex = 4 }, function() UI.openWardrobe(selId) end)
wardBtn.Parent = stage
button({ Name = "MasteryBtn", Text = "MASTERY", Size = UDim2.fromOffset(112, 28), Position = UDim2.new(1, -120, 0, 76), ZIndex = 4 }, function() UI.openMastery(selId) end).Parent = stage
local stageClass = text({ Text = "", Size = UDim2.new(1, -16, 0, 16), Position = UDim2.fromOffset(10, 8), FontFace = S.BOLD, TextSize = SZ.caption,
	ZIndex = 3, Parent = stage })

local model, motors, poseName, idleName, tryToken = nil, {}, nil, nil, 0
local yaw, dragging, camT0 = 0.4, nil, 0
view.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = i.Position.X end
end)
UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		yaw += (i.Position.X - dragging) * 0.012
		dragging = i.Position.X
	end
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = nil end
end)

local function wornId(id) local d = UI.profile and UI.profile.Skins and Skins.worn(UI.profile, id) return d and d.id or nil end
local function stageModel(id, form)
	tryToken += 1
	local token = tryToken
	stageNote.Text = "CAPTCHALOGUING YOUR LOOK..."
	task.spawn(function()
		local ok, m = request("preview", id, form, wornId(id))
		if not ok and token == tryToken then -- quick clicks can hit the server's request limit: retry once
			task.wait(0.25)
			ok, m = request("preview", id, form, wornId(id))
		end
		if token ~= tryToken then return end
		if model then model:Destroy() end
		model = ok and m and m:Clone()
		table.clear(motors)
		if not model then stageNote.Text = "PREVIEW UNAVAILABLE" return end
		local c = Characters.list[id]
		model:PivotTo(CFrame.new())
		model.Parent = world
		local hand = model:FindFirstChild("RightHand")
		if hand then B.weapon(c.weapon, hex(c.weaponColor), hand, UI.profile and Cards.look(UI.profile, id) or c.model) end
		for jn, partName in Poses.JOINTS do
			local part = model:FindFirstChild(partName)
			motors[jn] = part and part:FindFirstChild(jn)
		end
		stageNote.Text = UserInputService.TouchEnabled and "DRAG TO TURN" or "DRAG TO TURN · CLICK A TILE TO SWITCH"
		camT0 = os.clock()
	end)
end

RunService.RenderStepped:Connect(function()
	if not charMenu.Visible or not model or not model.Parent then return end
	local t = os.clock()
	local k = math.min(1, (t - camT0) / 0.6)
	local e = 1 - (1 - k) ^ 4 -- dolly in on every new character
	local gt = selForm == "GT"
	model:PivotTo(CFrame.new(0, gt and math.sin(t * 1.6) * 0.18 + 0.35 or 0, 0) * CFrame.Angles(0, yaw + (1 - e) * 0.9, 0))
	vcam.CFrame = CFrame.lookAt(Vector3.new(0, 1.0 - e * 0.3, -16 + e * 2.6), Vector3.new(0, 0.1, 0))
	local pose = poseName and Poses.get(poseName) or {}
	local idle = idleName and Poses.idle(idleName, t) or {}
	for jn, motor in motors do
		if motor.Parent then motor.Transform = (idle[jn] or CFrame.identity) * (pose[jn] or CFrame.identity) end
	end
end)

-- info column
local info = new("CanvasGroup", { Size = UDim2.new(0, 308, 1, -24), Position = UDim2.fromOffset(720, 12), BackgroundTransparency = 1, Parent = cBody })
local iName = text({ Text = "", Size = UDim2.new(1, 0, 0, 34), FontFace = S.HEAVY, TextSize = 28, TextScaled = false, Parent = info })
local iHandle = text({ Text = "", Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 36), FontFace = S.BOLD, TextSize = SZ.heading, Parent = info })
local iClass = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 58), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = info })
local iBio = text({ Text = "", Size = UDim2.new(1, 0, 0, 62), Position = UDim2.fromOffset(0, 80), TextSize = SZ.body, TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top, Parent = info })
S.rule({ Position = UDim2.fromOffset(0, 148), Parent = info })
local tabO, tabGT
local abil = new("Frame", { Size = UDim2.new(1, 0, 1, -308), Position = UDim2.fromOffset(0, 196), BackgroundTransparency = 1, Parent = info },
	{ new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
local gtReq = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -96), FontFace = S.BOLD, TextSize = SZ.caption, Parent = info })
local gtBack = new("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -78), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = info })
local gtFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.gold, BorderSizePixel = 0, Parent = gtBack })
local cMsg = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -64), FontFace = S.BOLD, TextSize = SZ.caption, Parent = info })
local cAction

local function abilityRow(i, a, c)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i, Parent = abil })
	local kb = new("Frame", { Size = UDim2.fromOffset(22, 20), BackgroundColor3 = a.ult and C.gold or C.ink, BorderSizePixel = 0, Parent = row })
	text({ Text = keyLabel(i), Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = SZ.caption,
		TextColor3 = a.ult and C.ink or C.white, Parent = kb })
	text({ Text = a.name:upper(), Size = UDim2.new(1, -110, 0, 20), Position = UDim2.fromOffset(30, 0), FontFace = S.BOLD, TextSize = SZ.body,
		TextColor3 = ink(a.color or c.color), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	text({ Text = a.ult and "ASPECT VIAL" or (a.cd .. "s"), Size = UDim2.fromOffset(80, 20), Position = UDim2.new(1, -80, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = row })
	text({ Text = a.desc, Size = UDim2.new(1, -30, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(30, 21),
		TextSize = 12, TextWrapped = true, TextColor3 = C.frame, Parent = row })
end

local POSE = { bouncy = "show_bouncy", cool = "show_cool", prim = "show_prim", slouch = "show_slouch", smug = "show_smug", sway = "show_sway",
	crouch = "show_crouch", rigid = "show_rigid", gentle = "show_gentle", sniff = "show_sniff" }

local stageSkin -- the skin the model on the stage has on
showChar = function(id, form)
	if not Characters.list[id].forms[form] then form = "O" end -- e.g. a GT tab asked for a character with no God Tier
	local changed = id ~= selId or form ~= selForm or not model or wornId(id) ~= stageSkin
	selId, selForm = id, form
	local c = Characters.list[id]
	local f = c.forms[form]
	local col = hex(c.color)
	if changed then
		stageSkin = wornId(id)
		stageModel(id, form)
		info.GroupTransparency, info.Position = 1, UDim2.fromOffset(736, 12)
		tween(info, 0.3, { GroupTransparency = 0, Position = UDim2.fromOffset(720, 12) })
	end
	poseName, idleName = form == "GT" and "fly_" .. id or POSE[c.idle], c.idle
	-- stage palette: canon colour, darkened for the backdrop, aspect word set huge behind the figure
	local aspectWord = c.classpect:match(" of (%a+)$") or ""
	stage.BackgroundColor3 = col:Lerp(C.ink, form == "GT" and 0.35 or 0.55)
	stageWord.Text, stageWord.TextColor3 = aspectWord:upper(), tint(col, 0.35)
	stageFloor.BackgroundColor3 = col:Lerp(C.ink, 0.85)
	view.Ambient = col:Lerp(Color3.fromRGB(215, 215, 222), 0.85)
	view.LightColor = C.white:Lerp(col, 0.1)
	stageClass.Text = (form == "GT" and "GOD TIER · " or "") .. c.classpect:upper()
	stageClass.TextColor3 = S.onColor(stage.BackgroundColor3)
	fileBtn.Text = UI.profile and "FILE · " .. require(Shared.Research).percent(UI.profile, id) .. "%" or "FILE"
	wardBtn.Visible = #Skins.of(id) > 0
	local Mastery = require(Shared.Mastery) -- in here, because this file is at Luau's limit of 200 locals
	stage.MasteryBtn.Text = "MASTERY · " .. (UI.profile and Mastery.level(UI.profile, id) or 0) .. "/" .. Mastery.MAX
	wardBtn.Text = "WARDROBE · " .. (UI.profile and UI.profile.Skins and Skins.count(UI.profile, Skins.of(id)) or 0) .. "/" .. #Skins.of(id)
	iName.Text = c.name:upper()
	iHandle.Text, iHandle.TextColor3 = string.format("%s [%s]", c.handle, c.initials), ink(col)
	iClass.Text = c.classpect:upper() .. " · " .. c.specibus:upper()
	iBio.Text = c.bio or ""
	tabGT.Visible = c.forms.GT ~= nil
	for _, tb in { { tabO, "O" }, { tabGT, "GT" } } do
		local on = form == tb[2]
		tb[1].BackgroundColor3, tb[1].TextColor3 = on and C.ink or C.paper, on and C.white or C.ink
		tb[1]:SetAttribute("Base", on and "090910" or "EDEBF0")
	end
	for _, ch in abil:GetChildren() do
		if ch:IsA("GuiObject") then ch:Destroy() end
	end
	if form == "GT" then
		text({ Text = "GOD TIER: FLIGHT (" .. Settings.label("fly") .. ") AND AN ASPECT ULTIMATE.", Size = UDim2.new(1, 0, 0, 16), FontFace = S.BOLD, TextSize = SZ.caption,
			TextColor3 = C.frame, LayoutOrder = 0, Parent = abil })
	end
	local style = require(Shared.Strikes)[id] -- how their basic attacks work, for those who have their own
	if style then
		text({ Text = style.how, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 12, TextWrapped = true, TextColor3 = C.ink, LayoutOrder = 0, Parent = abil })
	end
	for i, a in f.abilities do abilityRow(i, a, c) end
	cMsg.Text = ""
	local p = UI.profile
	gtReq.Visible, gtBack.Visible = false, false
	if p and form == "GT" and not owned(id, "GT") then
		gtReq.Visible, gtBack.Visible = true, true
		local As = require(Shared.Ascents)
		gtReq.Text = string.format("THE ASCENT: %d OF %d", As.count(p, id), #As.STEPS)
		gtReq.TextColor3 = As.ready(p, id) and C.health or C.ink
		gtFill.Size = UDim2.fromScale(As.count(p, id) / #As.STEPS, 1)
	end
	if not p then return end
	cAction.Active = true
	if p.Selected == id and p.Form == form then
		S.setCommand(cAction, "IN USE")
		cAction.Active = false
	elseif owned(id, form) then
		S.setCommand(cAction, "BE " .. c.name:match("^(%S+)"):upper())
	elseif form == "O" and c.need and require(Shared.Progress).stat(p, c.need.stat) < c.need.n then
		S.setCommand(cAction, string.format("%s (%d/%d)", c.need.text:upper(), require(Shared.Progress).stat(p, c.need.stat), c.need.n))
	elseif form == "GT" then
		local As = require(Shared.Ascents)
		S.setCommand(cAction, "SEE THE ASCENT")
		cMsg.Text, cMsg.TextColor3 = (owned(id, "O") and As.say(p, id, As.next(p, id)) or "Alchemize them first"):upper(), C.ink
	elseif require(Shared.Research).lock(p, id, form) then
		S.setCommand(cAction, "SEE THEIR FILE")
		cMsg.Text, cMsg.TextColor3 = require(Shared.Research).lock(p, id, form):upper(), C.danger
	else
		S.setCommand(cAction, "ALCHEMIZE · " .. c.price .. " GRIST")
	end
	cAction.BackgroundColor3 = cAction.Active and S.P.green or C.page
	cAction:SetAttribute("Base", (cAction.Active and S.P.green or C.page):ToHex())
	refreshTiles()
end

tabO = button({ Text = "NORMAL", Size = UDim2.fromOffset(124, 28), Position = UDim2.fromOffset(0, 160) }, function() showChar(selId, "O") end)
tabO.Parent = info
tabGT = button({ Text = "GOD TIER", Size = UDim2.fromOffset(124, 28), Position = UDim2.fromOffset(132, 160) }, function() showChar(selId, "GT") end)
tabGT.Parent = info
cAction = button({ Text = "", Size = UDim2.new(1, 0, 0, 46), Position = UDim2.new(0, 0, 1, -46), TextSize = SZ.heading }, function()
	local p = UI.profile
	if not p or (p.Selected == selId and p.Form == selForm) then return end
	local ok, msg
	if owned(selId, selForm) then
		ok, msg = request("select", selId, selForm, UI.settings.cinematics == "Short")
		if ok then UI.close() end
	elseif selForm == "GT" or require(Shared.Research).lock(p, selId, selForm) then
		return UI.openFile(selId)
	else
		local id, form = selId, selForm
		ok, msg = request("buy", id, form)
		if ok then
			require(script.Parent.Unlock)(request, id, form, function()
				if request("select", id, form, UI.settings.cinematics == "Short") then UI.close() end
			end)
		end
	end
	cMsg.Text = msg and msg:upper() or ""
	cMsg.TextColor3 = ok and C.health or C.danger
end, "command")
cAction.Parent = info

------------------------------------------------------------------ COMPANIONS (Sylladex captchalogue cards)
local compMenu, pBody = window(820, 520, "SYLLADEX // COMPANIONS · CRUXTRUDER", C.sylladex)
menus.companions = compMenu
local grid = new("ScrollingFrame", { Size = UDim2.new(0, 372, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = pBody },
	{ new("UIGridLayout", { CellSize = UDim2.fromOffset(112, 140), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3) }) })
local cpd = new("Frame", { Size = UDim2.new(1, -412, 1, -24), Position = UDim2.fromOffset(400, 12), BackgroundTransparency = 1, Parent = pBody })
local spinning = {}
local function viewport(id, size, parent, locked)
	-- BillboardGui sprites do not render inside a ViewportFrame, so menu cards use
	-- the same uploaded PNGs directly while the world companion keeps its glow.
	local def = Companions.list[id]
	local s = CompanionSprites[id] or {}
	local vf = new("Frame", { Size = size, BackgroundColor3 = C.page, BorderSizePixel = 0, ClipsDescendants = true, Parent = parent })
	local glow = new("ImageLabel", { Name = "SpriteGlow", ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1.12, 1.12), Position = UDim2.fromScale(-0.06, -0.06),
		BackgroundTransparency = 1, Image = s.idle or "", ImageColor3 = hex(def.glow or def.color or "FFFFFF"),
		ImageTransparency = locked and 0.82 or 0.58, ZIndex = 1, Parent = vf })
	local main = new("ImageLabel", { Name = "SpriteMain", ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Image = s.idle or "", ImageColor3 = locked and C.ink or C.white, ImageTransparency = locked and 0.2 or 0, ZIndex = 2, Parent = vf })
	return vf
end
local bigView
local pName = text({ Text = "", Size = UDim2.new(1, -200, 0, 28), Position = UDim2.fromOffset(200, 0), FontFace = S.HEAVY, TextSize = SZ.title, TextWrapped = true, Parent = cpd })
local pRarity = text({ Text = "", Size = UDim2.new(1, -200, 0, 16), Position = UDim2.fromOffset(200, 32), FontFace = S.BOLD, TextSize = SZ.caption, Parent = cpd })
local pSlots = text({ Text = "", Size = UDim2.new(1, -200, 0, 16), Position = UDim2.fromOffset(200, 52), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = cpd })
local pDesc = text({ Text = "", Size = UDim2.new(1, 0, 0, 180), Position = UDim2.fromOffset(0, 184), TextSize = SZ.body, TextWrapped = true, RichText = true,
	TextYAlignment = Enum.TextYAlignment.Top, Parent = cpd })
local pMsg = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -64), FontFace = S.BOLD, TextSize = SZ.caption, Parent = cpd })
local pEquip, pFollow
local selComp = "nannasprite"

local showComp
local function refreshGrid()
	for _, ch in grid:GetChildren() do
		if ch:IsA("GuiObject") then ch:Destroy() end
	end
	table.clear(spinning)
	for i, id in Companions.order do
		local def = Companions.list[id]
		local have = UI.profile and UI.profile.Comps[id]
		local b = button({ Text = "", LayoutOrder = i }, function() showComp(id) end)
		b.UIStroke.Thickness = id == selComp and 4 or 2
		new("Frame", { Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = hex(Companions.rarityColor[def.rarity]), BorderSizePixel = 0, Parent = b })
		viewport(id, UDim2.new(1, -12, 0, 86), b, not have).Position = UDim2.fromOffset(6, 14)
		text({ Text = ((have or def.rarity ~= "Secret") and def.name or "???"):upper(), Size = UDim2.new(1, -8, 0, 32), Position = UDim2.fromOffset(4, 104),
			TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 10, TextWrapped = true, TextColor3 = have and C.ink or C.dim, Parent = b })
		b.Parent = grid
	end
end

showComp = function(id)
	selComp = id
	local def = Companions.list[id]
	local p = UI.profile
	local have = p and p.Comps[id]
	local secret = not have and def.rarity == "Secret"
	refreshGrid() -- first: it resets the spin list, which must still include the big preview
	if bigView then bigView:Destroy() end
	bigView = viewport(id, UDim2.fromOffset(186, 170), cpd, not have)
	S.border().Parent = bigView
	pName.Text = secret and "???" or def.name:upper()
	pRarity.Text = def.rarity:upper() .. " · " .. def.role:upper()
	pRarity.TextColor3 = ink(Companions.rarityColor[def.rarity])
	local eq = p and #p.Equipped or 0
	pSlots.Text = string.format("EQUIPPED %d/%d", eq, Companions.MAX)
	pDesc.Text = string.format("%s\n\n<b>ABILITY</b>\n%s\n\n<b>UNLOCK</b>\n%s",
		secret and "Something is down there." or def.desc, secret and "???" or def.ability, have and "Unlocked." or def.unlock.text)
	local isEq = p and table.find(p.Equipped, id)
	S.setCommand(pEquip, not have and "LOCKED" or (isEq and "UNEQUIP" or "EQUIP"))
	S.enable(pEquip, have and true or false)
	pFollow.Text = "FOLLOW: " .. ((p and p.Follow) or "Close"):upper()
	pMsg.Text = ""
end

pEquip = button({ Text = "EQUIP", Size = UDim2.new(0.6, -4, 0, 44), Position = UDim2.new(0, 0, 1, -44), TextSize = SZ.heading }, function()
	local p = UI.profile
	if not p or not p.Comps[selComp] then return end
	local ok, msg = request(table.find(p.Equipped, selComp) and "unequip" or "equip", selComp)
	pMsg.Text, pMsg.TextColor3 = msg and msg:upper() or "", ok and C.health or C.danger
end, "command")
pEquip.Parent = cpd
pFollow = button({ Text = "FOLLOW: CLOSE", Size = UDim2.new(0.4, -4, 0, 44), Position = UDim2.new(0.6, 4, 1, -44) }, function()
	local p = UI.profile
	if p then request("follow", p.Follow == "Close" and "Loose" or "Close") end
end)
pFollow.Parent = cpd

RunService.RenderStepped:Connect(function()
	if not compMenu.Visible then return end
	-- Sprite cards are intentionally flat and crisp; the equipped companion still
	-- animates in the 3D world through CompanionsClient.
end)

------------------------------------------------------------------ EMOTES
local emoteMenu, eBody = S.window({ Size = UDim2.fromOffset(240, 452), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 356, 0.5, 0), Visible = false, ZIndex = 5, Parent = gui },
	"EMOTES", C.pester, function() UI.close() end)
menus.emotes = emoteMenu
Kit.page(emoteMenu, 240, 604, 0, { under = scale, onClose = function() UI.close() end })
for i, e in { { "WAVE", "wave" }, { "POINT", "point" }, { "CHEER", "cheer" }, { "LAUGH", "laugh" }, { "DANCE", "dance" },
	{ "DANCE 2", "dance2" }, { "DANCE 3", "dance3" }, { "POSE", "showcase" } } do
	button({ Text = e[1], Size = UDim2.new(0.5, -14, 0, 36), Position = UDim2.new(((i - 1) % 2) * 0.5, ((i - 1) % 2) == 0 and 10 or 4, 0, 10 + math.floor((i - 1) / 2) * 44) }, function()
		UI.close()
		if e[2] == "showcase" then UI.showcase() return end
		local animate = player.Character and player.Character:FindFirstChild("Animate")
		local pe = animate and animate:FindFirstChild("PlayEmote")
		if pe then pcall(pe.Invoke, pe, e[2]) end
	end).Parent = eBody
end
do -- emotes earned out in the world (shared/Progress emotes); locked ones say where to look
	local Shop = require(Shared.Shop)
	local Progress = require(Shared.Progress)
	text({ Text = "EARNED", Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 184), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = eBody })
	local earned = {}
	for i, e in Progress.emotes do
		local b = button({ Text = "???", Size = UDim2.new(0.5, -14, 0, 36), Position = UDim2.new(((i - 1) % 2) * 0.5, ((i - 1) % 2) == 0 and 10 or 4, 0, 204 + math.floor((i - 1) / 2) * 44) }, function()
			if not (UI.profile and e.has(UI.profile)) then UI.toast(e.hint:upper(), "8D7CEB", true) return end
			UI.close()
			local ok, msg = request("emote", e.id)
			if not ok and msg then UI.toast(msg, "BD2438", true) end
		end)
		b.Parent = eBody
		earned[e] = b
	end
	local more = new("Frame", { Name = "More", Size = UDim2.new(1, 0, 0, 160), Position = UDim2.fromOffset(0, 384), BackgroundTransparency = 1, Visible = false, Parent = eBody }) -- the six that come with a pass (shared/Shop)
	text({ Text = "EXTRAS", Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 0), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = more })
	local extra = {}
	for i, e in Progress.moves do
		extra[e] = button({ Text = e.name, Size = UDim2.new(0.5, -14, 0, 36), Position = UDim2.new(((i - 1) % 2) * 0.5, ((i - 1) % 2) == 0 and 10 or 4, 0, 20 + math.floor((i - 1) / 2) * 44) }, function()
			UI.close()
			if not e.has(UI.profile) then return UI.openShop() end
			local ok, msg = request("emote", e.id)
			if not ok and msg then UI.toast(msg, "BD2438", true) end
		end)
		extra[e].Parent = more
	end
	emoteMenu:GetPropertyChangedSignal("Visible"):Connect(function()
		local own = UI.profile ~= nil and Progress.moves[1].has(UI.profile)
		more.Visible = own or Shop.selling("moves")
		emoteMenu.Size = UDim2.fromOffset(240, more.Visible and 604 or 452)
		emoteMenu.Position = Kit.short() and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 356, 0.5, 0)
		for _, b in extra do b.TextColor3 = own and C.ink or C.dim end
		for e, b in earned do
			local on = UI.profile ~= nil and e.has(UI.profile)
			b.Text = on and e.name or "???"
			b.TextColor3 = on and C.ink or C.dim
		end
	end)
end

------------------------------------------------------------------ LORE (captchalogue card)
local lorePanel, lBody = window(460, 210, "CAPTCHALOGUE CARD", C.sylladex)
menus.lore = lorePanel
local loreT = text({ Text = "", Size = UDim2.new(1, -28, 0, 24), Position = UDim2.fromOffset(14, 10), FontFace = S.HEAVY, TextSize = SZ.title, Parent = lBody })
local loreB = text({ Text = "", Size = UDim2.new(1, -28, 0, 90), Position = UDim2.fromOffset(14, 40), TextSize = SZ.body, TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top, Parent = lBody })
button({ Text = "CLOSE", Size = UDim2.fromOffset(110, 32), Position = UDim2.new(1, -124, 1, -44) }, function() UI.close() end).Parent = lBody
function UI.lore(title, body)
	UI.close()
	loreT.Text, loreB.Text = title:upper(), body
	lorePanel.Visible, UI.menuOpen = true, true
end

------------------------------------------------------------------ TALK (a consort speaking; server/Adventure runs the conversation)
local talkPanel, talkBody = S.window({ Size = UDim2.fromOffset(640, 200), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -36), Visible = false, ZIndex = 5, Parent = gui },
	"", C.sburb, function() request("talk", 0) end)
menus.talk = talkPanel
local talkScale = new("UIScale", { Parent = talkPanel })
local function talkSize() talkScale.Scale = Kit.short() and 1.6 or 1 end -- a phone's HUD is half size: too small to read a conversation in
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(talkSize)
talkSize()
local talkBar
for _, f in talkPanel:GetChildren() do if f:IsA("Frame") and f ~= talkBody then talkBar = f end end
local talkName = talkBar:FindFirstChildOfClass("TextLabel")
local talkT = text({ Text = "", Size = UDim2.new(1, -28, 0, 92), Position = UDim2.fromOffset(14, 10), TextSize = SZ.heading, TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top, Parent = talkBody })
local talkBtns = {}
for i = 1, 3 do
	talkBtns[i] = button({ Text = "", Size = UDim2.fromOffset(196, 34), Position = UDim2.fromOffset(14 + (i - 1) * 204, 116), TextSize = SZ.body }, function()
		for _, b in talkBtns do b.Active = false end
		request("talk", i)
	end)
	talkBtns[i].Parent = talkBody
end
function UI.talk(d)
	if d.close then
		if talkPanel.Visible then UI.close() end
		return
	end
	if not talkPanel.Visible then UI.close() end
	talkBar.BackgroundColor3, talkName.Text = hex(d.color), d.name
	talkName.TextColor3 = S.onColor(hex(d.color))
	talkT.Text = d.text
	for i, b in talkBtns do
		b.Visible, b.Active, b.Text = d.choices[i] ~= nil, true, d.choices[i] or ""
	end
	talkPanel.Visible, UI.menuOpen = true, true
end

------------------------------------------------------------------ shared pieces for the screens below
local function center(props) props.TextXAlignment = Enum.TextXAlignment.Center return text(props) end

local function countUp(label, target, fmt, delayBy) -- numbers roll up to their value
	label.Text = string.format(fmt or "%d", 0)
	task.delay(delayBy or 0, function()
		local t0, k = os.clock(), 0
		while k < 1 and label.Parent do
			k = math.min(1, (os.clock() - t0) / 0.7)
			label.Text = string.format(fmt or "%d", math.floor(target * (1 - (1 - k) ^ 3) + 0.5))
			RunService.RenderStepped:Wait()
		end
	end)
end

-- A player's live avatar (outfit, weapon and all) standing in a menu, animated by Poses.
local avatarViews = {}
local function avatarView(props, win)
	props.BackgroundColor3 = props.BackgroundColor3 or C.frame
	props.BorderSizePixel, props.Ambient, props.LightColor = 0, Color3.fromRGB(165, 165, 175), C.white
	props.LightDirection = Vector3.new(-0.5, -1, 0.8)
	local f = new("ViewportFrame", props, { S.border() })
	local v = { frame = f, win = win, world = new("WorldModel", { Parent = f }), joints = {}, seed = math.random() * 5 }
	f.CurrentCamera = new("Camera", { FieldOfView = 34, CFrame = CFrame.lookAt(Vector3.new(0, 0.6, -12.5), Vector3.new(0, 0.1, 0)), Parent = f })
	function v.set(char, stance, color)
		v.stance = stance == "victory" and GodTiers.victory(char) or stance
		if color then f.BackgroundColor3 = hex(color):Lerp(C.ink, 0.5) end
		local look = char and (char:GetAttribute("CharId") or "") .. (char:GetAttribute("Form") or "") .. (char:GetAttribute("Skin") or "") -- a new outfit needs a new copy
		if char == v.char and look == v.look and v.model then return end
		if v.model then v.model:Destroy() end
		v.char, v.look, v.model = char, look, nil
		table.clear(v.joints)
		if not char or not char:FindFirstChild("HumanoidRootPart") then return end
		char.Archivable = true
		local m = char:Clone()
		for _, x in m:GetDescendants() do
			if x:IsA("LuaSourceContainer") or x:IsA("LayerCollector") or x:IsA("ForceField") or x:IsA("Highlight") or x:IsA("Trail") then x:Destroy() end
		end
		for joint, partName in Poses.JOINTS do
			local part = m:FindFirstChild(partName)
			v.joints[joint] = part and part:FindFirstChild(joint)
		end
		m:PivotTo(CFrame.new())
		m.Parent = v.world
		v.model = m
	end
	table.insert(avatarViews, v)
	return v
end
RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for _, v in avatarViews do
		if not v.model or not v.win.Visible then continue end
		v.model:PivotTo(CFrame.Angles(0, math.sin(t * 0.5 + v.seed) * 0.35, 0))
		local pose = Poses.idle(v.stance, t + v.seed)
		for joint, motor in v.joints do motor.Transform = pose[joint] or CFrame.identity end
	end
end)

------------------------------------------------------------------ PROFILE AND INVENTORY
local proMenu, rBody = window(900, 540, "PROFILE // INVENTORY", C.sburb)
menus.profile = proMenu
local proView = avatarView({ Size = UDim2.new(0, 270, 1, -24), Position = UDim2.fromOffset(12, 12), Parent = rBody }, proMenu)
local proName = text({ Text = "", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 8), FontFace = S.HEAVY, TextSize = SZ.title,
	TextColor3 = C.white, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, Parent = proView.frame })
local proTitle = text({ Text = "", Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 34), FontFace = S.BOLD, TextSize = SZ.caption,
	TextColor3 = C.page, ZIndex = 2, Parent = proView.frame })
local pages = {}
for _, n in { "stats", "items" } do
	pages[n] = new("Frame", { Size = UDim2.new(1, -306, 1, -64), Position = UDim2.fromOffset(294, 52), BackgroundTransparency = 1, Visible = false, Parent = rBody })
end

-- stats page: the ladder, then ten numbers
local st = pages.stats
local rungBig = text({ Text = "", Size = UDim2.new(1, 0, 0, 40), FontFace = S.HEAVY, TextSize = 34, Parent = st })
local rungNext = text({ Text = "", Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 40), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = st })
local ladder = new("Frame", { Size = UDim2.new(1, -4, 0, 22), Position = UDim2.fromOffset(2, 64), BackgroundTransparency = 1, Parent = st },
	{ new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }) })
local steps = {}
for i = 1, 20 do
	steps[i] = new("Frame", { Size = UDim2.new(1 / 20, -4, 1, 0), BackgroundColor3 = C.page, BorderSizePixel = 0, LayoutOrder = i, Parent = ladder })
end
local STATS = { "BUILD GRIST", "UNDERLINGS BEATEN", "FLOORS CLEARED", "SESSIONS WON", "CHARACTERS", "GOD TIERS", "COMPANIONS", "CARDS FOUND", "STRIFES WON", "MOST IN A ROW" }
local statL = {}
for i, label in STATS do
	local c, r = (i - 1) % 2, math.floor((i - 1) / 2)
	local tile = card({ Size = UDim2.new(0.5, -8, 0, 60), Position = UDim2.new(c * 0.5, c == 0 and 2 or 6, 0, 96 + r * 67), BackgroundColor3 = (c + r) % 2 == 0 and C.paper or C.white, Parent = st })
	text({ Text = label, Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(12, 6), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = tile })
	statL[i] = text({ Text = "0", Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(12, 20), FontFace = S.HEAVY, TextSize = 28, Parent = tile })
end

-- inventory page: everything owned, as cards
local it = pages.items
local filter, filterBtns = "ALL", {}
local bag = new("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -92), Position = UDim2.fromOffset(0, 38), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = it },
	{ new("UIGridLayout", { CellSize = UDim2.fromOffset(106, 122), CellPadding = UDim2.fromOffset(9, 9), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3) }) })
local bagNote = text({ Text = "", Size = UDim2.new(1, 0, 0, 40), Position = UDim2.new(0, 0, 1, -42), TextSize = SZ.body, TextWrapped = true, Parent = it })

local function count(t) local n = 0 for _ in t do n += 1 end return n end
local function bagItems(p)
	local out = {}
	for _, id in Characters.order do
		local c = Characters.list[id]
		for _, form in { "O", "GT" } do
			if p.Owned[id .. "_" .. form] then
				table.insert(out, { kind = "OUTFITS", name = c.name, big = c.initials, color = c.color, note = (form == "GT" and "God Tier · " or "") .. c.classpect .. ". Click to view.",
					tag = form == "GT" and "GOD TIER" or "OUTFIT", open = function() UI.open("characters", form) showChar(id, form) end })
			end
		end
	end
	for _, id in Companions.order do
		local d = Companions.list[id]
		if p.Comps[id] then
			table.insert(out, { kind = "COMPANIONS", name = d.name, comp = id, color = Companions.rarityColor[d.rarity], note = d.ability,
				tag = table.find(p.Equipped, id) and "EQUIPPED" or d.rarity:upper(), open = function() UI.open("companions") showComp(id) end })
		end
	end
	for _, e in Content.lore do
		if p.Lore[e.id] then
			table.insert(out, { kind = "CARDS", name = e.title, big = "?", color = "4AC925", note = "Found in the lobby. Click to read it again.", tag = "CARD",
				open = function() UI.lore(e.title, e.text) end })
		end
	end
	return out
end

local function showBag()
	local p = UI.profile
	for _, ch in bag:GetChildren() do if ch:IsA("GuiObject") then ch:Destroy() end end
	for name, b in filterBtns do
		local on = name == filter
		b.BackgroundColor3, b.TextColor3 = on and C.ink or C.paper, on and C.white or C.ink
		b:SetAttribute("Base", on and "090910" or "EDEBF0")
	end
	if not p then return end
	local n = 0
	for _, item in bagItems(p) do
		if filter ~= "ALL" and item.kind ~= filter then continue end
		n += 1
		local b = button({ Text = "", LayoutOrder = n }, item.open)
		local pop = new("UIScale", { Scale = 0, Parent = b })
		local art = new("Frame", { Size = UDim2.new(1, 0, 0, 78), BackgroundColor3 = hex(item.color), BorderSizePixel = 0, Parent = b })
		if item.comp then
			local vf = viewport(item.comp, UDim2.fromScale(1, 1), art)
			vf.BackgroundTransparency = 1
		else
			center({ Text = item.big, Size = UDim2.fromScale(1, 1), FontFace = S.HEAVY, TextSize = 34, TextColor3 = S.onColor(item.color), Parent = art })
		end
		center({ Text = item.name:upper(), Size = UDim2.new(1, -8, 0, 24), Position = UDim2.fromOffset(4, 80), FontFace = S.BOLD, TextSize = 10, TextWrapped = true, Parent = b })
		center({ Text = item.tag, Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -15), FontFace = S.BOLD, TextSize = 9, TextColor3 = C.dim, Parent = b })
		b.MouseEnter:Connect(function() bagNote.Text = item.name:upper() .. ": " .. item.note end)
		b.Parent = bag
		task.delay(math.min(n, 20) * 0.025, tween, pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	bagNote.Text = n == 0 and "Nothing here yet. Cards are hidden around the lobby." or (n .. (n == 1 and " item" or " items"))
end
for i, name in { "ALL", "OUTFITS", "COMPANIONS", "CARDS" } do
	local b = button({ Text = name, Size = UDim2.fromOffset(112, 28), Position = UDim2.fromOffset(2 + (i - 1) * 120, 2) }, function() filter = name showBag() end)
	b.Parent = it
	filterBtns[name] = b
end

local function showStats(roll)
	local p = UI.profile
	local char = player.Character
	local c = Characters.list[char and char:GetAttribute("CharId") or ""] 
	proView.set(char, c and c.idle or "ready", c and c.color)
	proName.Text = player.DisplayName:upper()
	require(script.Parent.OwnerTag).mark(proName, player)
	proTitle.Text = c and c.classpect:upper() or ""
	if not p then return end
	local lo, hi = Content.rungXP(p.Rung), Content.rungXP(p.Rung + 1)
	local frac = p.Rung >= 50 and 1 or math.clamp((p.XP - lo) / (hi - lo), 0, 1)
	rungBig.Text = "RUNG " .. p.Rung
	rungNext.Text = p.Rung >= 50 and "TOP OF THE LADDER" or string.format("%d XP TO RUNG %d", hi - p.XP, p.Rung + 1)
	for i, s in steps do
		local on = i <= math.floor(frac * #steps + 0.001)
		if roll then s.BackgroundColor3 = C.page end
		task.delay(roll and i * 0.02 or 0, function() s.BackgroundColor3 = on and C.gold or C.page end)
	end
	local base, gt = 0, 0
	for key in p.Owned do if key:sub(-3) == "_GT" then gt += 1 else base += 1 end end
	for i, v in { { p.Grist }, { p.Kills }, { p.FloorsCleared }, { p.Clears.battlefield or 0 }, { base, #Characters.order }, { gt }, { count(p.Comps), #Companions.order }, { count(p.Lore), #Content.lore }, { p.Stats.pvpwins or 0, p.Stats.pvp or 0 }, { p.Stats.pvpbest or 0 } } do
		local fmt = v[2] and ("%d/" .. v[2]) or "%d"
		if roll then countUp(statL[i], v[1], fmt, i * 0.04) else statL[i].Text = string.format(fmt, v[1]) end
	end
end
local pageBtns = {}
local function showPage(name)
	for n, f in pages do
		f.Visible = n == name
		local on = n == name
		pageBtns[n].BackgroundColor3, pageBtns[n].TextColor3 = on and C.ink or C.paper, on and C.white or C.ink
		pageBtns[n]:SetAttribute("Base", on and "090910" or "EDEBF0")
	end
	showStats(name == "stats")
	if name == "items" then showBag() end
end
for i, t in { { "stats", "PROFILE" }, { "items", "INVENTORY" } } do
	local b = button({ Text = t[2], Size = UDim2.fromOffset(140, 30), Position = UDim2.fromOffset(296 + (i - 1) * 148, 12), TextSize = SZ.heading }, function() showPage(t[1]) end)
	b.Parent = rBody
	pageBtns[t[1]] = b
end
button({ Text = "SHOWCASE", Size = UDim2.fromOffset(140, 30), Position = UDim2.fromOffset(592, 12), TextSize = SZ.heading }, function() UI.openShowcase() end).Parent = rBody

------------------------------------------------------------------ SESSION LOBBY (shown while standing on the gate)
local lobbyW, yBody = S.window({ Size = UDim2.fromOffset(760, 318), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Visible = false, ZIndex = 4, Parent = gui }, "SESSION LOBBY", C.sburb)
local seats = {}
for i = 1, 4 do
	local f = card({ Size = UDim2.fromOffset(134, 222), Position = UDim2.fromOffset(12 + (i - 1) * 144, 12), BackgroundColor3 = C.page, Parent = yBody })
	local seat = { frame = f, view = avatarView({ Size = UDim2.new(1, 0, 0, 160), BackgroundColor3 = C.page, Parent = f }, lobbyW) }
	seat.empty = center({ Text = "OPEN SEAT", Size = UDim2.new(1, 0, 0, 160), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, ZIndex = 3, Parent = f })
	seat.name = center({ Text = "", Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 166), FontFace = S.BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	seat.tag = center({ Text = "", Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 1, -26), FontFace = S.BOLD, TextSize = SZ.caption, BackgroundTransparency = 0, Parent = f })
	seats[i] = seat
end
local startsL = center({ Text = "STARTS IN", Size = UDim2.fromOffset(152, 16), Position = UDim2.fromOffset(594, 16), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = yBody })
local clockL = center({ Text = "", Size = UDim2.fromOffset(152, 76), Position = UDim2.fromOffset(594, 32), FontFace = S.HEAVY, TextSize = 64, Parent = yBody })
local clockPop = new("UIScale", { Parent = clockL })
local readyB = button({ Text = "READY", Size = UDim2.fromOffset(144, 44), Position = UDim2.fromOffset(598, 112), TextSize = SZ.heading }, function() request("ready") end, "command")
readyB.Parent = yBody
button({ Text = "STEP OFF", Size = UDim2.fromOffset(144, 32), Position = UDim2.fromOffset(598, 162) }, function() request("leavegate") end).Parent = yBody
local depthB = button({ Text = "", Size = UDim2.fromOffset(144, 32), Position = UDim2.fromOffset(598, 200), TextSize = SZ.caption }, function() request("depth") end)
depthB.Parent = yBody
local seekMode -- a strife that still needs people: keep looking, and walk around meanwhile (server/Pvp, seek)
local seekB = button({ Text = "KEEP LOOKING\nWHILE I WALK", Size = UDim2.fromOffset(144, 36), Position = UDim2.fromOffset(598, 200), TextSize = SZ.caption, Visible = false },
	function() if seekMode then request("seek", seekMode) end end)
seekB.Parent = yBody
local function showDepth()
	local p = UI.profile
	depthB.Text = p and string.format("DEPTH %d OF %d", p.PickDepth, p.Depth) or ""
end
-- The host's mode menu under the seats (server/Pvp runs the gates): two rows of mode cards (five over four), each with its colour
-- on the left edge and who it is for underneath. The chosen mode is lit; only the host can change it.
local modeBtns, modeSubs, modeBars, modeIds = {}, {}, {}, {}
for k = 1, 9 do
	local c, r = (k - 1) % 5, math.floor((k - 1) / 5)
	local b = button({ Text = "", Size = UDim2.fromOffset(138, 44), Position = UDim2.fromOffset(12 + c * 144, 244 + r * 52), TextSize = SZ.caption,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top },
		function() if modeIds[k] then request("pvpmode", modeIds[k]) end end)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingTop = UDim.new(0, 6), Parent = b })
	modeBars[k] = new("Frame", { Size = UDim2.new(0, 6, 1, 0), Position = UDim2.fromOffset(-14, -6), BorderSizePixel = 0, Parent = b })
	modeSubs[k] = text({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 20), FontFace = S.BOLD, TextSize = 10, TextColor3 = C.dim, Parent = b })
	b.Parent = yBody
	modeBtns[k] = b
end
local modeHint = center({ Text = "", Size = UDim2.fromOffset(152, 44), Position = UDim2.fromOffset(594, 296), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextWrapped = true, Parent = yBody })
local function showModes(d)
	for k, b in modeBtns do
		local m = d.modes and d.modes[k]
		b.Visible = m ~= nil
		if not m then continue end
		modeIds[k], b.Text, modeSubs[k].Text = m.id, m.name, (m.waiting or 0) > 0 and m.id ~= d.mode and m.waiting .. " WAITING" or m.sub or ""
		modeSubs[k].TextColor3 = (m.waiting or 0) > 0 and m.id ~= d.mode and C.danger or C.dim
		modeBars[k].BackgroundColor3 = hex(m.color)
		local col = m.id == d.mode and S.P.green or (d.host and C.paper or C.page)
		b.BackgroundColor3, b.Active = col, d.host
		b:SetAttribute("Base", col:ToHex())
	end
	modeHint.Text = d.host and "YOU HOST: PICK A MODE" or ("HOST: " .. (d.hostName or ""):upper() .. " PICKS")
end
local waitBack = new("Frame", { Size = UDim2.new(1, -24, 0, 8), Position = UDim2.new(0, 12, 1, -20), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = yBody })
local waitFill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.sburb, BorderSizePixel = 0, Parent = waitBack })

lobbyVisible = function(on)
	if on and not lobbyW.Visible then
		UI.close() -- the gate is the news; anything opened after this stays open
		lobbyW.Position = UDim2.new(0.5, 0, 0, -540)
		tween(lobbyW, 0.45, { Position = UDim2.new(0.5, 0, 0, Kit.short() and 116 or 12) })
	end
	lobbyW.Visible = on
	if on then toasts.Position = UDim2.new(0.5, -260, 0, Kit.short() and 10 or lobbyW.Size.Y.Offset + 26) else UI.room() end
end
Kit.bigger(lobbyW, 1.25)
local lobbyTitle
for _, t in lobbyW:GetDescendants() do if t:IsA("TextLabel") and t.Text == "SESSION LOBBY" then lobbyTitle = t end end
showLobby = function(d)
	if d.left == d.wait - 1 or not lobbyW.Visible then waitFill.Size = UDim2.fromScale(1, 1) end
	lobbyVisible(true)
	lobbyTitle.Text = d.title or "SESSION LOBBY"
	depthB.Visible = d.depth ~= nil -- the session's depth only matters to a session
	lobbyW.Size = UDim2.fromOffset(760, d.modes and 414 or 318)
	showModes(d)
	seekMode = nil
	for _, m in d.modes or {} do if m.id == d.mode and m.strife and d.need then seekMode = m.id end end
	seekB.Visible = seekMode ~= nil
	startsL.Text = d.need and "WAITING FOR" or "STARTS IN"
	for i, seat in seats do
		seat.frame.Visible = i <= (d.seats or 4)
		local e = d.party[i]
		local pl = e and e.player
		seat.empty.Visible = not pl
		if not pl then
			seat.view.set(nil)
			seat.view.frame.BackgroundColor3 = C.page
			seat.name.Text, seat.tag.Text, seat.tag.BackgroundColor3 = "", "", C.page
			require(script.Parent.OwnerTag).mark(seat.name, false)
			continue
		end
		seat.view.set(pl.Character, e.ready and "victory" or "ready", pl:GetAttribute("TextColor") or "29253D")
		seat.name.Text = pl.DisplayName:upper()
		require(script.Parent.OwnerTag).mark(seat.name, pl)
		seat.tag.Text = (e.ready and "READY" or "NOT READY") .. (e.depth and " · D" .. e.depth or "")
		seat.tag.BackgroundColor3, seat.tag.TextColor3 = e.ready and C.health or C.paper, e.ready and C.white or C.dim
		if pl == player then S.setCommand(readyB, e.ready and "WAIT" or "READY") end
	end
	showDepth()
	clockL.Text = d.need and (d.need .. " MORE") or tostring(d.left)
	clockL.TextSize = d.need and 40 or 64
	clockL.TextColor3 = (d.left <= 3 and not d.need) and C.danger or C.ink
	clockPop.Scale = d.left <= 3 and 1.5 or 1.12
	tween(clockPop, 0.35, { Scale = 1 })
	tween(waitFill, 1, { Size = UDim2.fromScale(d.left / d.wait, 1) }, Enum.EasingStyle.Linear)
end

------------------------------------------------------------------ RESULTS
local resW, vBody = window(920, 540, "SESSION RESULTS", C.gold)
menus.results = resW
local resTitle
for _, t in resW:GetDescendants() do if t:IsA("TextLabel") and t.Text == "SESSION RESULTS" then resTitle = t end end
local resView = avatarView({ Size = UDim2.new(0, 280, 1, -24), Position = UDim2.fromOffset(12, 12), Parent = vBody }, resW)
local stamp = center({ Text = "", Size = UDim2.fromOffset(96, 96), Position = UDim2.new(1, -108, 0, 12), FontFace = S.HEAVY, TextSize = 72, Rotation = -8,
	BackgroundTransparency = 0, BackgroundColor3 = C.paper, ZIndex = 4, Parent = resView.frame })
S.border(C.ink, 4).Parent = stamp
local stampPop = new("UIScale", { Parent = stamp })
local resHead = text({ Text = "", Size = UDim2.new(1, -320, 0, 40), Position = UDim2.fromOffset(308, 8), FontFace = S.HEAVY, TextSize = 44, Parent = vBody })
local resSub = text({ Text = "", Size = UDim2.new(1, -320, 0, 18), Position = UDim2.fromOffset(308, 50), FontFace = S.BOLD, TextSize = SZ.body, TextColor3 = C.dim, Parent = vBody })
S.rule({ Size = UDim2.new(1, -322, 0, 2), Position = UDim2.fromOffset(308, 76), Parent = vBody })
local rows, rowLabels = {}, {}
local LABELS = { "TIME", "FLOORS CLEARED", "UNDERLINGS BEATEN", "DAMAGE DEALT", "GRIST EARNED", "XP EARNED" }
local BOT_LABELS = { "TIME", "ROOMS CLEARED", "UNDERLINGS BEATEN", "DAMAGE DEALT", "GRIST EARNED", "XP EARNED" }
local PVP_LABELS = { "TIME", "PLACE", "KNOCKOUTS", "DAMAGE DEALT", "GRIST EARNED", "XP EARNED" }
for i, label in LABELS do
	local c, r = (i - 1) % 2, math.floor((i - 1) / 2)
	local x, y = 308 + c * 300, 88 + r * 60
	rowLabels[i] = text({ Text = label, Size = UDim2.fromOffset(280, 14), Position = UDim2.fromOffset(x, y), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = vBody })
	rows[i] = text({ Text = "", Size = UDim2.fromOffset(280, 34), Position = UDim2.fromOffset(x, y + 14), FontFace = S.HEAVY, TextSize = 28, Parent = vBody })
end
S.rule({ Size = UDim2.new(1, -322, 0, 2), Position = UDim2.fromOffset(308, 272), Parent = vBody })
local board = new("Frame", { Size = UDim2.new(1, -322, 0, 148), Position = UDim2.fromOffset(308, 284), BackgroundTransparency = 1, Parent = vBody },
	{ new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local backB = button({ Text = "RETURN TO LOBBY", Size = UDim2.new(1, -322, 0, 46), Position = UDim2.new(0, 308, 1, -58), TextSize = 24 }, function() UI.wipe(UI.close) end, "command")
backB.Parent = vBody
local againB = button({ Text = "REMATCH", Size = UDim2.new(0.5, -167, 0, 46), Position = UDim2.new(0, 308, 1, -58), TextSize = 24, Visible = false }, function() request("rematch") end, "command") -- after a strife
againB.Parent = vBody
function UI.rematch(d) S.setCommand(againB, "REMATCH " .. d.n .. "/" .. d.of) end

local GRADE = { S = "D9A400", A = "2E9E3A", B = "1E6FB0", C = "5E5878", F = "BD2438" }
function UI.results(d)
	UI.close()
	resHead.Text = d.bots and (d.win and "LOGGED OFF" or "RUN OVER") or d.pvp and (d.win and "STRIFE WON" or "STRIFE LOST") or (d.win and "SESSION COMPLETE" or "SESSION LOST")
	for i, l in rowLabels do l.Text = (d.pvp and PVP_LABELS or d.bots and BOT_LABELS or LABELS)[i] end
	resTitle.Text = d.pvp and "STRIFE RESULTS" or d.bots and "PVBOTS RESULTS" or "SESSION RESULTS"
	resHead.TextColor3 = d.win and C.ink or C.danger
	againB.Visible = d.again ~= nil
	if d.again then UI.rematch({ n = 0, of = d.again }) end
	backB.Size = d.again and UDim2.new(0.5, -167, 0, 46) or UDim2.new(1, -322, 0, 46)
	backB.Position = d.again and UDim2.new(0.5, 153, 1, -58) or UDim2.new(0, 308, 1, -58)
	S.setCommand(backB, d.again and "LOBBY" or "RETURN TO LOBBY")
	resSub.Text = d.bots and ((d.record and "A NEW BEST" or "YOUR BEST IS ROOM " .. d.best) .. " · YOU KEEP EVERYTHING YOU EARNED.") or d.pvp and (d.mode .. (d.record and (" · " .. d.record.wins .. " WON, " .. d.record.losses .. " LOST" .. (d.record.streak > 1 and " · " .. d.record.streak .. " IN A ROW" or "")) or "")) or d.win and ((d.boss or "The boss") .. " defeated at depth " .. d.depth .. "." .. (d.opened and " Depth " .. d.opened .. " is open!" or "")):upper() or "YOU KEEP EVERYTHING YOU EARNED."
	resView.stance = d.win and "victory" or "defeat" -- the copy taken when the session began stands in until the live one is ready
	task.spawn(function() -- after a loss the player is still respawning; CharId marks a dressed character
		while resW.Visible or not UI.menuOpen do
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and char:GetAttribute("CharId") and char:FindFirstChild("HumanoidRootPart") then
				resView.set(char, d.win and "victory" or "defeat", player:GetAttribute("TextColor"))
				break
			end
			task.wait(0.2)
		end
	end)
	rows[1].Text = string.format("%d:%02d", d.seconds // 60, d.seconds % 60)
	for i, v in { { d.floors, d.total and "%d/" .. d.total or "%d" }, { d.me.kills, "%d" }, { d.me.dmg, "%d" }, { d.me.grist, "+%d" }, { d.me.xp, "+%d" } } do
		countUp(rows[i + 1], v[1], v[2], 0.2 + i * 0.15)
	end
	for _, ch in board:GetChildren() do if ch:IsA("GuiObject") then ch:Destroy() end end
	local top = d.party[1] and d.party[1].dmg or 0
	for i, e in d.party do
		local r = card({ Size = UDim2.new(1, -4, 0, 30), LayoutOrder = i, Parent = board })
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = tint(e.player:GetAttribute("TextColor") or "626262", 0.55), BorderSizePixel = 0, Parent = r })
		require(script.Parent.OwnerTag).mark(text({ Text = e.player.DisplayName:upper() .. ((i == 1 and #d.party > 1) and "  · MVP" or ""), Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(10, 0), FontFace = S.BOLD, ZIndex = 2, Parent = r }), e.player)
		text({ Text = string.format("%d DMG · %d KO", e.dmg, e.kills), Size = UDim2.new(0.5, -20, 1, 0), Position = UDim2.fromScale(0.5, 0), TextXAlignment = Enum.TextXAlignment.Right,
			FontFace = S.BOLD, ZIndex = 2, Parent = r })
		task.delay(0.8 + i * 0.12, tween, fill, 0.7, { Size = UDim2.fromScale(top > 0 and e.dmg / top or 0, 1) })
	end
	obj.Visible, UI.objOn = false, false
	resW.Visible, UI.menuOpen = true, true
	chatAside(resW)
	stamp.Text, stamp.TextColor3, stamp.Visible = d.grade, hex(GRADE[d.grade]), false
	task.delay(1.5, function() -- the grade lands last, like a rubber stamp
		stamp.Visible, stampPop.Scale = true, 2.6
		tween(stampPop, 0.22, { Scale = 1 }, Enum.EasingStyle.Quart)
	end)
end

------------------------------------------------------------------ SCREEN WIPE (checkerboard)
function UI.wipe(onCovered)
	local NX, NY = 14, 8
	local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 30, Parent = overlay })
	local cells = {}
	for x = 0, NX - 1 do
		for y = 0, NY - 1 do
			local c = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((x + 0.5) / NX, (y + 0.5) / NY), Size = UDim2.new(),
				BackgroundColor3 = (x + y) % 2 == 0 and C.ink or Color3.fromRGB(28, 28, 34), BorderSizePixel = 0, ZIndex = 30, Parent = f })
			cells[c] = (x + y) * 0.012
		end
	end
	for c, d in cells do task.delay(d, tween, c, 0.22, { Size = UDim2.new(1 / NX, 2, 1 / NY, 2) }) end
	task.delay(0.55, function()
		onCovered()
		task.wait(0.25) -- the new floor finishes replicating behind the tiles
		for c, d in cells do task.delay(d, tween, c, 0.3, { Size = UDim2.new() }) end
		task.wait(0.7)
		f:Destroy()
	end)
end

------------------------------------------------------------------ upgrades, goals, boons and the hit counter
require(script.Parent.ProgressUI)(UI, { gui = gui, menus = menus, window = window, card = card, center = center, ink = ink, request = request })

------------------------------------------------------------------ open / close
menus.settings = require(script.Parent.SettingsUI).build(gui, { onClose = function() UI.close() end })
menus.settings.Visible = false
Kit.page(menus.settings, 640, 640, 0, { under = scale, onClose = function() UI.close() end })
function UI.open(name, tab)
	local m = menus[name]
	if not m then return end
	local was = m.Visible
	UI.close()
	if was then return end
	m.Visible, UI.menuOpen = true, true
	chatAside(m)
	local home = UDim2.new(m.Position.X.Scale, m.Position.X.Offset, 0.5, (m.AnchorPoint.Y - 0.5) * m.Size.Y.Offset)
	m.Position = home + UDim2.fromOffset(0, 26)
	tween(m, 0.28, { Position = home })
	if name == "profile" then
		showPage(tab or "stats")
	elseif name == "characters" then
		UI.guided("characters")
		local p = UI.profile
		showChar(p and p.Selected or "john", tab or (p and p.Form) or "O")
	elseif name == "companions" then
		showComp(selComp)
	elseif name == "goals" then
		UI.showGoals()
	elseif name == "upgrades" then
		UI.showUpgrades()
	end
end

-- Main menu: the lobby's command list. What is used all the time stands in it, the rest is behind MORE; in a fight all of it is one button.
local side = new("Frame", { Size = UDim2.fromOffset(210, 506), Position = UDim2.new(0, 22, 0.5, -285), BackgroundTransparency = 1, Parent = gui },
	{ new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
local function sideBtn(label, order, fn, kind)
	local b = button({ Text = kind == "command" and label or ("==> " .. label), Size = UDim2.new(1, order % 2 * 14, 0, 37), LayoutOrder = order,
		TextXAlignment = Enum.TextXAlignment.Left, FontFace = S.COMIC, TextSize = 22, Rotation = order % 2 == 0 and -1 or 0.8 }, fn, kind)
	b.UIStroke.Thickness = 4
	new("UIPadding", { PaddingLeft = UDim.new(0, 10) }).Parent = b
	b.Parent = side
	return b
end
local placeSide = Hud.place(side)
UI.moreBtn = sideBtn("MORE", 11, function() UI.open("phone") end)
sideBtn("CHARACTERS", 1, function() UI.open("characters") end)
sideBtn("FILES", 2, function() UI.openFile() end)
sideBtn("ALBUM", 3, function() UI.openAlbum() end)
sideBtn("COMPANIONS", 4, function() UI.open("companions") end)
local upBtn = sideBtn("UPGRADES", 5, function() UI.open("upgrades") end)
local goalBtn = sideBtn("GOALS", 6, function() UI.open("goals") end)
sideBtn("PROFILE", 7, function() UI.openShowcase() end)
sideBtn("TROLLIAN", 8, function() UI.openTrollian() end)
sideBtn("EMOTES", 9, function() UI.open("emotes") end)
sideBtn("SETTINGS", 10, function() UI.open("settings") end)
sideBtn("MAIN MENU", 0, function()
	UI.close()
	request("leavegate") -- or the countdown would start a session behind the menu
	UI.mainMenu()
end)
local function inPage() local z = player:GetAttribute("Zone") return z ~= nil and (z:sub(1, 5) == "page_" or z:sub(1, 7) == "ascent_") end -- an ancestor's page (server/Archive) or a God Tier trial (server/Ascents)
local function busy() return player:GetAttribute("Run") or player:GetAttribute("Match") or player:GetAttribute("Dreaming") or inPage() end -- a session, a Strife match (server/Pvp) or a page
if require(Shared.Shop).selling() or RunService:IsStudio() and workspace:GetAttribute("TestShop") then UI.extras = sideBtn("EXTRAS", 12, function() UI.openShop() end) end -- shared/Shop
local sessionBtn = sideBtn("SBURB GATE", 13, function()
	if menus.phone.Visible then UI.close() end
	request(busy() and "leave" or "enter")
end, "command")
-- What isn't in the list is in a window of its own, as big as fingers. A phone has no room for the list at all: its lower half is where the thumb steers.
local phoneW, phoneBody = window(660, 282, "WHAT WILL YOU DO?", C.sburb)
menus.phone = phoneW
local menuBtn = button({ Name = "Menu", Text = "MENU", Size = UDim2.fromOffset(190, 72), TextSize = 34, Visible = false }, function() UI.open("phone") end)
menuBtn.Parent = gui
local rest = new("Frame", { Size = UDim2.new(1, -20, 1, -16), Position = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, Parent = phoneBody }, { new("UIGridLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
local function dress()
	local small, pad = Kit.short() and UserInputService.PreferredInput == Enum.PreferredInput.Touch, UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local fight = player:GetAttribute("Run") or player:GetAttribute("Match")
	local folded, listed, n = small or pad or fight ~= nil, { [1] = true, [4] = true, [5] = true, [6] = true, [11] = true, [13] = true }, 0
	for _, from in { side, rest } do
		for _, b in from:GetChildren() do
			if not b:IsA("TextButton") then continue end
			local o = b.LayoutOrder
			b.Visible = not (o == 11 and folded) and (not busy() or o == 10 or o == 13) -- a fight only needs the way out and the settings
			b.Parent = not folded and (busy() or listed[o]) and side or rest
			if b.Visible and b.Parent == rest then n += 1 end
		end
	end
	local rows = math.ceil(n / 3)
	rest.UIGridLayout.CellSize, rest.UIGridLayout.CellPadding = UDim2.fromOffset(206, rows > 4 and 41 or 52), UDim2.fromOffset(9, rows > 4 and 7 or 9)
	phoneW.Size = UDim2.fromOffset(660, 38 + rows * (rows > 4 and 48 or 61))
	menuBtn.Visible, menuBtn.Size, menuBtn.TextSize = folded, small and UDim2.fromOffset(190, 72) or UDim2.fromOffset(pad and 164 or 104, 38), small and 34 or 20
	menuBtn.Text = pad and "[" .. Settings.padName("ButtonSelect") .. "] MENU" or "MENU"
	placeSide()
	menuBtn.Position = side.Position
	side.Visible = not folded
	if UI.profile then UI.refreshProgress(UI.profile, goalBtn, upBtn) end
end
local function onBusy()
	S.setCommand(sessionBtn, player:GetAttribute("Dreaming") and "STOP DREAMING" or player:GetAttribute("Match") and "FORFEIT STRIFE" or player:GetAttribute("Run") and "LEAVE SESSION" or inPage() and (player:GetAttribute("Zone"):sub(1, 5) == "page_" and "LEAVE THE PAGE" or "WAKE UP") or "SBURB GATE")
	if menus.phone.Visible then UI.close() end -- other buttons are in it now
	dress()
	if busy() then
		UI.close()
		resView.set(player.Character, "ready", player:GetAttribute("TextColor"))
	end
end
player:GetAttributeChangedSignal("Run"):Connect(onBusy)
player:GetAttributeChangedSignal("Match"):Connect(onBusy)
player:GetAttributeChangedSignal("Dreaming"):Connect(onBusy)
player:GetAttributeChangedSignal("Zone"):Connect(onBusy)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(dress)
game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(dress)
scale:GetPropertyChangedSignal("Scale"):Connect(dress)
dress()
Kit.legible(gui, 1.4)
local was = false
RunService.Heartbeat:Connect(function()
	if UI.menuOpen == was then return end
	was = UI.menuOpen
	player:SetAttribute("Window", was or nil) -- Pesterchum goes behind it
	if not UserInputService.TouchEnabled then return end -- the stick, Jump and the attack buttons lie over a window's corners, so they go while one is open
	game:GetService("GuiService").TouchControlsEnabled = not was
	local cas = player.PlayerGui:FindFirstChild("ContextActionGui")
	if cas then cas.Enabled = not was end
end)

------------------------------------------------------------------ profile
function UI.setProfile(p)
	UI.profile = p
	Hud.profile(p)
	if charMenu.Visible then showChar(selId, selForm) end
	if compMenu.Visible then showComp(selComp) end
	if proMenu.Visible then showStats(false) end
	if lobbyW.Visible then showDepth() end
	UI.refreshProgress(p, goalBtn, upBtn)
	UI.onFiles()
	if UI.onBonds then UI.onBonds() end
	if UI.onProfile then UI.onProfile() end -- the main menu shows the same numbers
end

function UI.onCharacter(char)
	task.spawn(Hud.bindHealth, char)
	char:GetAttributeChangedSignal("CharId"):Connect(UI.refreshAbilities)
	char:GetAttributeChangedSignal("Form"):Connect(UI.refreshAbilities)
	char:GetAttributeChangedSignal("Skin"):Connect(UI.refreshAbilities) -- the portrait
	UI.refreshAbilities()
	UI.setAspect(0)
end

return UI
