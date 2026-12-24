--[[ The Owner Dashboard: the window, the ways into it, the command line, the question before anything that can't be undone, and what came of it.
Only an owner's client builds any of this (player attribute `Owner`, set by the server), but nothing depends on that: every button only asks
(Net.Owner), and server/Owner decides. client/OwnerPages fills the nine sections, client/OwnerLine understands what is typed.

In: F4, the star in the corner, or a held right stick on a controller. It is a window like the others, so while it is open nothing you press fights.
	Owner.run(id, args, done)   an action of shared/OwnerActions. Asks first if the server wants it asked
	Owner.pick(title, list, cb) one of a list, with a search;  Owner.form(a, args)  the rest of what an action needs
Two shapes: a window with names down the side, and on a phone the whole screen with only the icons. It is built again when the screen changes from
one to the other. Everything in between is laid out in rows that wrap, so nothing has a place of its own to fall out of. ]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local List = require(Shared.OwnerActions)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local Tag = require(script.Parent.OwnerTag)
local Line = require(script.Parent.OwnerLine)

local player = Players.LocalPlayer
local P, C, new, text, hex, SZ = S.P, S.C, S.new, S.text, S.hex, S.SIZE
local O = UDim2.fromOffset
local Owner = { info = nil, prefs = { fav = {}, recent = {}, announce = true, corner = true }, section = "overview", log = {} }
local Pages -- client/OwnerPages, which needs this first
local RISK = { kick = true, keepout = true, gather = true, endsession = true, grant = true }
Owner.RISK = RISK
-- What there is to see out there: the window gets out of the way when one of these has worked
local SHUT = { ["goto"] = true, map = true, spectate = true, visit = true, floor = true, encounter = true, boss = true, nextfloor = true, reward = true, ascend = true, trial = true, page = true,
	ability = true, imps = true, pose = true, ending = true, notice = true, play = true, weaken = true, screen = true, showcase = true }

local gui, win, body, nav, line, head -- all of them new after a change of shape
local shown, phone = false, nil
local holder = new("Frame", { Name = "Owner", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }) -- what the other windows know it by
UI.adopt("owner", holder)
gui = new("ScreenGui", { Name = "OwnerDash", ResetOnSpawn = false, DisplayOrder = 45, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, Parent = player:WaitForChild("PlayerGui") })
holder.Parent = gui
local slips = new("ScreenGui", { Name = "OwnerSlips", ResetOnSpawn = false, DisplayOrder = 60, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, Parent = gui.Parent })
local function pad() return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad end
local function focus(o) GuiService.SelectedObject = pad() and o or nil end

------------------------------------------------------------------ what came of it
local slip
function Owner.notice(ok, msg) -- ok: true, false, or nil for something that is neither
	if slip then slip:Destroy() end
	local col = ok == nil and P.gold or ok and P.green or P.blood
	local w = math.min(560, slips.AbsoluteSize.X - 24)
	local f = new("Frame", { Name = "Notice", AnchorPoint = Vector2.new(0.5, 0), Size = O(w, 48), Position = UDim2.new(0.5, 0, 0, -60), BackgroundColor3 = P.void, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y, Parent = slips }, { S.border(P.paper, 3) })
	slip = f
	local cap = new("Frame", { Size = O(108, 26), Position = O(-8, -12), Rotation = -3, BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 2, Parent = f }, { S.border(P.void, 3) })
	text({ Text = ok == nil and "NOTE" or ok and "DONE" or "NO GOOD", Size = UDim2.fromScale(1, 1), FontFace = S.COMIC, TextSize = SZ.title, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = S.onColor(col), ZIndex = 2, Parent = cap })
	text({ Text = msg, Size = UDim2.new(1, -32, 0, 48), Position = O(16, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = S.CLEAN, TextSize = 16, TextWrapped = true, TextColor3 = P.paper, Parent = f }, nil)
	f:FindFirstChildOfClass("TextLabel").TextYAlignment = Enum.TextYAlignment.Center
	new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6), Parent = f:FindFirstChildOfClass("TextLabel") })
	Audio.play(ok == false and "back" or "select", 0.8)
	S.tween(f, 0.22, { Position = UDim2.new(0.5, 0, 0, phone and 22 or 34) }, Enum.EasingStyle.Back)
	task.delay(3 + #msg * 0.03, function()
		if not f.Parent then return end
		S.tween(f, 0.2, { Position = UDim2.new(0.5, 0, 0, -90) })
		task.wait(0.25)
		f:Destroy()
		if slip == f then slip = nil end
	end)
end

------------------------------------------------------------------ on top of the window: a question, a list, a form. One at a time
local over
local function drop() if over then over:Destroy() over = nil end if shown and nav then focus(nav[Owner.section]) end end
Owner.drop = drop
local function lay(title, w, h, col) -- a panel over everything; returns its body
	drop()
	local size = gui.AbsoluteSize
	local k = win and win:FindFirstChildOfClass("UIScale") and win.UIScale.Scale or 1
	w, h = math.min(w, size.X / k - 24), math.min(h, size.Y / k - 24)
	over = new("TextButton", { Name = "Over", Text = "", AutoButtonColor = false, Selectable = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.void, BackgroundTransparency = 1, ZIndex = 20, Parent = gui })
	S.tween(over, 0.15, { BackgroundTransparency = 0.35 })
	over.Activated:Connect(drop)
	local f = new("TextButton", { Name = "Panel", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = O(w, h), BackgroundColor3 = P.paper, BorderSizePixel = 0, Parent = over }, { S.border(P.void, 5) })
	local scale = new("UIScale", { Scale = k * 0.9, Parent = f })
	S.tween(scale, 0.16, { Scale = k }, Enum.EasingStyle.Back)
	local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = f })
	text({ Text = title, Size = UDim2.new(1, -60, 1, 0), Position = O(14, 0), FontFace = S.COMIC, TextSize = 22, TextColor3 = col or P.green, TextTruncate = Enum.TextTruncate.AtEnd, Parent = bar })
	local x = Kit.chip({ Name = "Shut", Text = "X", Size = O(44, 28), Position = UDim2.new(1, -48, 0, 4), FontFace = S.COMIC, TextSize = 20, Parent = bar }, drop, P.blood)
	focus(x)
	return new("Frame", { Name = "In", Size = UDim2.new(1, -28, 1, -56), Position = O(14, 46), BackgroundTransparency = 1, Parent = f }), h - 56, w - 28
end
Owner.lay, Owner.focus = lay, focus

local function field(props, onEnter) -- somewhere to type, on paper
	props.BackgroundColor3, props.TextColor3, props.BorderSizePixel, props.ClearTextOnFocus = props.BackgroundColor3 or P.paper, props.TextColor3 or P.void, 0, false
	props.FontFace, props.TextSize, props.TextXAlignment = props.FontFace or S.CLEAN, props.TextSize or 16, Enum.TextXAlignment.Left
	props.PlaceholderColor3 = props.PlaceholderColor3 or C.dim
	props.Text = props.Text or ""
	local b = new("TextBox", props, { S.border(P.void, 2) })
	new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8), Parent = b })
	if onEnter then b.FocusLost:Connect(function(enter) if enter then onEnter(b.Text) end end) end
	return b
end
Owner.field = field

function Owner.pick(title, list, cb, current) -- list: { value, name, note }...
	local f, h = lay(title, 620, 520)
	local rows, q = nil, nil
	local function draw(find)
		if rows then rows:Destroy() end
		find = (find or ""):lower()
		rows = new("ScrollingFrame", { Size = O(0, 0) + UDim2.new(1, 6, 0, h - 46), Position = O(-3, 46), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = P.void, CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false, Parent = f }, { S.pad(4), new("UIGridLayout", { CellSize = UDim2.new(0.5, -12, 0, 38), CellPadding = O(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
		local first
		for i, c in list do
			if not (tostring(c[2]) .. " " .. tostring(c[1]) .. " " .. tostring(c[3] or "")):lower():find(find, 1, true) then continue end
			first = first or c
			local on = current ~= nil and c[1] == current
			local b = S.button({ Text = c[2] .. (c[3] and "  · " .. c[3] or ""), LayoutOrder = i, FontFace = S.CLEAN, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = on and P.green or P.paper, Parent = rows }, function() drop() cb(c[1], c[2]) end)
			b:SetAttribute("Pick", tostring(c[1]))
		end
		if not first then text({ Text = "NOTHING LIKE THAT", FontFace = S.COMIC, TextSize = SZ.title, TextColor3 = C.dim, Parent = rows }) end
		return first
	end
	q = field({ Name = "Search", PlaceholderText = "Type to search " .. #list .. " of them", Size = UDim2.new(1, 0, 0, 36), Parent = f }, function(t) local c = draw(t) if c and t ~= "" then drop() cb(c[1], c[2]) end end)
	q:GetPropertyChangedSignal("Text"):Connect(function() draw(q.Text) end)
	draw()
	if not phone and not pad() then q:CaptureFocus() end
end

local function ask(a, question, yes)
	local f, h = lay(RISK[a.id] and "ARE YOU SURE?" or "BEFORE YOU GO ON", 540, 250, RISK[a.id] and P.blood:Lerp(P.paper, 0.35) or P.gold)
	text({ Text = question, Size = UDim2.new(1, 0, 1, -64), FontFace = S.CLEAN, TextSize = 20, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Center, TextXAlignment = Enum.TextXAlignment.Center, Parent = f })
	local no = S.button({ Name = "No", Text = "NO", Size = UDim2.new(0.5, -8, 0, 46), Position = O(0, h - 50), FontFace = S.COMIC, TextSize = 22, Parent = f }, drop)
	S.button({ Name = "Yes", Text = "YES, " .. a.name, Size = UDim2.new(0.5, -8, 0, 46), Position = UDim2.new(0.5, 8, 0, h - 50), FontFace = S.COMIC, TextSize = 22, TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundColor3 = RISK[a.id] and P.blood or P.green, TextColor3 = RISK[a.id] and P.paper or P.void, Parent = f }, function() drop() yes() end)
	focus(no)
end

------------------------------------------------------------------ doing something
local working = 0
local function busy(n) working += n if head then head.busy.Visible = working > 0 end end
local HERE = {}
function HERE.screen(which)
	local open = { characters = function() UI.open("characters") end, companions = function() UI.open("companions") end, upgrades = function() UI.open("upgrades") end, goals = function() UI.open("goals") end, emotes = function() UI.open("emotes") end,
		settings = function() UI.open("settings") end, files = function() UI.openFile() end, album = function() UI.openAlbum() end, profile = function() UI.openShowcase() end, trollian = function() UI.openTrollian() end,
		wardrobe = function() UI.openWardrobe() end, mastery = function() UI.openMastery() end, stickers = function() UI.openStickers() end, bonds = function() UI.openBonds() end }
	Owner.close()
	open[which]()
end
function HERE.showcase() Owner.close() require(script.Parent.Showcase).open("bro") end

function Owner.run(id, args, done, ticket)
	local a = List.by[id]
	args = args or {}
	if a.here then
		for i, t in a.takes do if args[i] == nil then return Owner.form(a, args) end end
		return HERE[id](table.unpack(args))
	end
	for i, t in a.takes do if args[i] == nil and not t.opt then return Owner.form(a, args, done) end end
	for i = 1, #a.takes do if args[i] == nil then args[i] = false end end -- a table with a hole in it wouldn't arrive whole
	busy(1)
	task.spawn(function()
		local got, ok, msg, more = pcall(Net.Owner.InvokeServer, Net.Owner, "do", id, args, ticket)
		busy(-1)
		if not got then return Owner.notice(false, "The server didn't answer. Try again.") end
		if ok == nil then return Owner.notice(false, "The server won't take that from you.") end
		if more and more.ask then return ask(a, msg, function() Owner.run(id, args, done, more.ask) end) end
		if ok and SHUT[id] and shown and not (id == "reward" and msg:find("not worn")) then Owner.close() end
		if not (ok and (id == "notice" or id == "announce" or id == "ending")) then Owner.notice(ok, msg) end -- those speak for themselves
		if id == "visit" and ok then task.delay(0.3, Owner.fetch, "prefs") end
		if done then done(ok, msg) end
		task.wait(0.25)
		Owner.fetch("info")
	end)
end
function Owner.set(what, v)
	task.spawn(function()
		local got, ok, prefs = pcall(Net.Owner.InvokeServer, Net.Owner, "set", what, v)
		if got and ok and prefs then Owner.prefs = prefs elseif got and prefs == nil then return Owner.notice(false, "Your save hasn't loaded yet.") else return Owner.notice(false, what == "fav" and "Twelve favourites at most." or "That can't be changed.") end
		if Owner.corner then Owner.corner() end
		if shown then Pages.refresh(Owner.section, body, true) end
	end)
end

local asking = {}
function Owner.fetch(what, a)
	if asking[what] then return end
	asking[what] = true
	local got, v = pcall(Net.Owner.InvokeServer, Net.Owner, "get", what, a)
	asking[what] = nil
	if not got or v == nil then return nil end
	if what == "info" or what == "prefs" or what == "log" then Owner[what] = v end
	if what == "info" then Owner.at = os.clock() end
	if shown and what ~= "player" then
		if head then head.draw() end
		Pages.refresh(Owner.section, body)
	end
	return v
end
function Owner.choices(kind) -- as things stand now, for the lists and the command line
	local info, out = Owner.info, {}
	if kind == "player" then
		for _, p in info and info.players or {} do table.insert(out, { p.id, p.id == player.UserId and "me" or p.name, p.id == player.UserId and p.name or p.user }) end
		if #out == 0 then out[1] = { player.UserId, "me", player.DisplayName } end
	elseif kind == "run" then for _, s in info and info.sessions or {} do table.insert(out, { s.id, s.id, table.concat(s.who, ", ") }) end
	elseif kind == "kept" then for _, k in info and info.kept or {} do table.insert(out, { k.id, k.name, tostring(k.id) }) end
	else return List.choices(kind) or {} end
	return out
end

------------------------------------------------------------------ the command line
local function commandBar(parent, w)
	local bar = new("Frame", { Name = "Command", Size = UDim2.new(1, 0, 0, 44), Position = UDim2.new(0, 0, 1, -44), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 5, Parent = parent })
	new("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = bar })
	text({ Text = "==>", Size = O(44, 40), Position = O(14, 4), FontFace = S.BOLD, TextSize = 18, TextColor3 = P.green, Parent = bar })
	local box = new("TextBox", { Name = "Box", Text = "", PlaceholderText = phone and "Type a command, or look for anything" or "Type a command, or look for a player, a place, a boss…", Size = UDim2.new(1, -170, 0, 34), Position = O(58, 7), BackgroundTransparency = 1, ClearTextOnFocus = false,
		FontFace = S.FONT, TextSize = 16, TextColor3 = P.paper, PlaceholderColor3 = P.dream, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, Parent = bar })
	local go = Kit.chip({ Name = "Go", Text = "ENTER", Size = O(92, 32), Position = UDim2.new(1, -102, 0, 8), FontFace = S.COMIC, TextSize = 18, Parent = bar }, function() line.enter() end)
	local list = new("Frame", { Name = "Offers", AnchorPoint = Vector2.new(0, 1), Position = O(14, -6), Size = UDim2.new(1, -28, 0, 0), BackgroundColor3 = P.void, BorderSizePixel = 0, Visible = false, ZIndex = 6, Parent = bar }, { S.border(P.green, 3), S.pad(6), new("UIListLayout", { Padding = UDim.new(0, 4) }) })
	local offers, at, rows = {}, 1, {}
	local self = { box = box }
	local function paint() for i, r in rows do r.paint(i == at) end end
	local function hide() list.Visible = false for _, r in rows do r.b:Destroy() end rows, offers = {}, {} end
	local function put(s) box.Text = s box.CursorPosition = #s + 1 end
	local function take(o) put(o[1]) if o[4] and o[1]:sub(-1) ~= " " then self.enter(true) else box:CaptureFocus() end end
	local function draw()
		hide()
		if box.Text == "" then return end
		offers, at = Line.offer(box.Text, Owner.choices, phone and 4 or 7), 1
		local r = Line.read(box.Text, Owner.choices)
		local help = r.err and (#offers == 0 or r.act) and r.err or r.act and Line.syntax(r.act) .. "   " .. r.act.say or nil
		if help then
			local l = text({ Text = help, Size = UDim2.new(1, 0, 0, 20), TextSize = SZ.body, TextColor3 = r.err and hex("FF8A98") or P.gold, FontFace = S.FONT, TextTruncate = Enum.TextTruncate.AtEnd, Parent = list })
			rows[0] = { b = l, paint = function() end }
		end
		for i, o in offers do
			local b, p = Kit.chip({ Name = "Offer" .. i, Text = "", Size = UDim2.new(1, 0, 0, 32), LayoutOrder = i, Parent = list }, function() take(o) end)
			local a = text({ Text = o[2], Size = UDim2.new(0.42, -10, 1, 0), Position = O(10, 0), FontFace = S.COMIC, TextSize = 18, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
			local c = text({ Text = o[3] or "", Size = UDim2.new(0.58, -10, 1, 0), Position = UDim2.fromScale(0.42, 0), FontFace = S.CLEAN, TextSize = 14, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
			rows[i] = { b = b, paint = function(on) p(on) a.TextColor3, c.TextColor3 = on and P.void or P.paper, on and P.void or P.paper end }
		end
		list.Visible = help ~= nil or #offers > 0
		list.Size = UDim2.new(1, -28, 0, 8 + (help and 24 or 0) + #offers * 36)
		paint()
	end
	function self.enter(sure)
		if box.Text:match("^%s*$") then return end
		local r = Line.read(box.Text, Owner.choices)
		if r.act and not r.need and not r.err then
			local done = box.Text
			put("") hide() box:ReleaseFocus()
			self.last = done
			return Owner.run(r.act.id, r.args)
		end
		local o = offers[at]
		if o and not sure then return take(o) end
		Owner.notice(false, r.err or r.act and "It still needs: " .. r.act.takes[r.need][2] .. ". " .. Line.syntax(r.act) or "There's no such command.")
	end
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if box.Text:find("\t") then return put((box.Text:gsub("\t", ""))) end
		draw()
	end)
	box.FocusLost:Connect(function(enter) if enter then self.enter() else task.delay(0.25, function() if not box:IsFocused() then list.Visible = false end end) end end)
	box.Focused:Connect(function() if box.Text ~= "" then draw() end end)
	self.keys = UserInputService.InputBegan:Connect(function(input)
		if not box:IsFocused() then return end
		if input.KeyCode == Enum.KeyCode.Down then at = math.min(at + 1, math.max(#offers, 1)) paint()
		elseif input.KeyCode == Enum.KeyCode.Up then if box.Text == "" and self.last then put(self.last) else at = math.max(at - 1, 1) paint() end
		elseif input.KeyCode == Enum.KeyCode.Tab and offers[at] then local s = offers[at][1] task.defer(put, s) end
	end)
	bar.Destroying:Connect(function() self.keys:Disconnect() end)
	return self
end

function Owner.type(s) line.box.Text = s line.box:CaptureFocus() line.box.CursorPosition = #s + 1 end

------------------------------------------------------------------ the window
local function clock(s) return s >= 3600 and string.format("%d H %02d", s // 3600, s % 3600 // 60) or string.format("%d MIN", s // 60) end
Owner.clock = clock
function Owner.go(section, arg)
	Owner.section, Owner.arg = section, arg
	if not win then return end
	drop()
	for id, b in nav do b:SetAttribute("On", id == section or nil) b.Paint:Fire() end
	for _, x in body:GetChildren() do x:Destroy() end
	local page = new("Frame", { Name = "Page", Size = UDim2.fromScale(1, 1), Position = O(18, 0), BackgroundTransparency = 1, Parent = body })
	S.tween(page, 0.2, { Position = O(0, 0) })
	for i = 0, 7 do -- a row of black tiles sweeps off it
		local t = new("Frame", { Size = UDim2.new(1 / 8, 1, 1, 0), Position = UDim2.fromScale(i / 8, 0), BackgroundColor3 = i % 2 == 0 and P.void or P.dusk, BorderSizePixel = 0, ZIndex = 9, Parent = body })
		task.delay(i * 0.016, function() S.tween(t, 0.18, { Size = UDim2.new(1 / 8, 1, 0, 0), Position = UDim2.fromScale(i / 8, i % 2) }) task.wait(0.2) t:Destroy() end)
	end
	Pages.open(section, body, page)
	if section == "history" then task.spawn(Owner.fetch, "log") end
	focus(nav[section])
end

local function build()
	if win then win:Destroy() end
	drop()
	phone = Kit.short()
	nav = {}
	local W, H = 1100, 660
	win = new("Frame", { Name = "Dash", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = holder }, { S.border(P.void, 6) })
	local scale = new("UIScale", { Parent = win })
	local function fit()
		local s = gui.AbsoluteSize
		if s.X < 50 then return end
		if phone then -- all of the screen, at a size a thumb can hit
			scale.Scale = math.clamp(s.X / 800, 0.7, 1.3)
			win.Size = O(s.X / scale.Scale, s.Y / scale.Scale)
		else
			scale.Scale = math.clamp(math.min(s.X / (W + 60), s.Y / (H + 60)), 0.45, 1.6) * math.min(Settings.values.size, 1.1)
			win.Size = O(W, H)
		end
	end
	local a = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	win.Destroying:Connect(function() a:Disconnect() end)
	fit()
	new("UIStroke", { Color = P.paper, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter, Parent = new("Frame", { Size = UDim2.new(1, -8, 1, -8), Position = O(4, 4), BackgroundTransparency = 1, ZIndex = 4, Parent = win }) })

	-- the title: the star, the name in silver, who you are, and how the server is doing
	local top = phone and 48 or 78
	local bar = new("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, top), BackgroundTransparency = 1, Parent = win })
	for i = 0, 40 do new("Frame", { Size = O(14, 7), Position = UDim2.new(1, -40 * 14 + i * 14 - 14, 1, i % 2 == 0 and -14 or -7), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Parent = bar }) end -- a strip of the board
	local x0 = phone and 100 or 22 -- on a phone Roblox's own buttons are in that corner
	Tag.star(phone and 34 or 56, { Position = O(x0, phone and 6 or 10), Parent = bar })
	Tag.chrome({ Name = "Title", Text = "OWNER DASHBOARD", Size = O(420, phone and 40 or 50), Position = O(x0 + (phone and 44 or 68), phone and 4 or 6), TextSize = phone and 30 or 46, Parent = bar }, 3)
	local who = text({ Text = "", Size = O(520, 16), Position = O(x0 + 70, 54), FontFace = S.BOLD, TextSize = 13, TextColor3 = P.green, Visible = not phone, Parent = bar })
	local live = text({ Text = "", Size = O(330, 18), Position = UDim2.new(1, phone and -396 or -410, 0, phone and 14 or 18), FontFace = S.BOLD, TextSize = 13, TextColor3 = P.paper, TextXAlignment = Enum.TextXAlignment.Right, Parent = bar })
	local wait_ = text({ Name = "Busy", Text = "WORKING…", Size = O(110, 18), Position = UDim2.new(1, -190, 0, 40), FontFace = S.COMIC, TextSize = 18, TextColor3 = P.gold, TextXAlignment = Enum.TextXAlignment.Right, Visible = false, Parent = bar })
	local test = Kit.chip({ Name = "Test", Text = "TEST ON · END IT", Size = O(150, 26), Position = UDim2.new(1, -380, 0, 40), FontFace = S.COMIC, TextSize = 17, Visible = false, Parent = bar }, function() Owner.run("endtest") end, P.gold)
	Kit.chip({ Name = "Shut", Text = "X", Size = O(phone and 48 or 46, phone and 36 or 40), Position = UDim2.new(1, phone and -56 or -62, 0, phone and 6 or 14), FontFace = S.COMIC, TextSize = 24, Parent = bar }, function() Owner.close() end, P.blood)
	head = { busy = wait_ }
	function head.draw()
		local i = Owner.info
		if not i then live.Text = "LOADING…" return end
		live.Text = string.format("%d/%d HERE · %d FPS · UP %s", #i.players, i.max, i.fps, clock(i.up))
		live.TextColor3 = i.fps < 45 and hex("FF8A98") or P.paper
		who.Text = "✓ " .. player.DisplayName:upper() .. (i.me.owner and " · OWNER, FULL PERMISSIONS" or " · STUDIO TESTER, NOT A REAL OWNER") .. " · " .. i.me.where:upper()
		test.Visible = not phone and i.me.test == true
	end
	head.draw()

	-- the sections, down the side
	local rail = phone and 62 or 188
	local side = new("ScrollingFrame", { Name = "Rail", Size = UDim2.new(0, rail, 1, -top - 48), Position = O(0, top), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false, Parent = win },
		{ new("UIListLayout", { Padding = UDim.new(0, phone and 4 or 6), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }) })
	for i, sec in List.sections do
		local b = new("TextButton", { Name = sec.id, Text = "", AutoButtonColor = false, Size = O(phone and 46 or 158, phone and 40 or 46), LayoutOrder = i, BackgroundColor3 = P.dusk, BorderSizePixel = 0, SelectionImageObject = Kit.ring, Parent = side }, { S.border(P.void, 3) })
		local hold = new("Frame", { Size = O(40, phone and 40 or 46), Position = O(phone and 3 or 4, 0), BackgroundTransparency = 1, Parent = b })
		local _, tint = Kit.pixels(sec.icon, 3, P.dream, hold)
		local label = not phone and text({ Text = sec.name, Size = UDim2.new(1, -52, 1, 0), Position = O(48, 0), FontFace = S.COMIC, TextSize = 21, TextColor3 = P.paper, Parent = b }) or nil
		local paint = Instance.new("BindableEvent") paint.Name, paint.Parent = "Paint", b
		local function draw(hover)
			local on = b:GetAttribute("On")
			b.BackgroundColor3 = on and P.green or hover and P.dusk:Lerp(P.dream, 0.4) or P.dusk
			b.Rotation = on and not phone and -1.5 or 0
			tint(on and P.void or hover and P.paper or P.dream)
			if label then label.TextColor3 = on and P.void or P.paper S.tween(b, 0.14, { Size = O(on and 172 or 158, 46) }) end
		end
		paint.Event:Connect(draw)
		b.MouseEnter:Connect(function() draw(true) Audio.play("hover") end)
		b.MouseLeave:Connect(function() draw() end)
		b.Activated:Connect(function() Audio.play("select", 0.8) Owner.go(sec.id) end)
		nav[sec.id] = b
	end
	local page = new("Frame", { Name = "Paper", Size = UDim2.new(1, -rail - 14, 1, -top - 52), Position = O(rail + 2, top), BackgroundColor3 = C.page, BorderSizePixel = 0, ClipsDescendants = true, Parent = win }, { S.border(P.void, 3) })
	body = page
	line = commandBar(win)
	Owner.go(Owner.section, Owner.arg)
end
function Owner.size() return body.AbsoluteSize.X / win.UIScale.Scale, body.AbsoluteSize.Y / win.UIScale.Scale, phone end

function Owner.open(section)
	if not player:GetAttribute("Owner") or UI.menuOpen and not UI.reading() then return end -- the main menu is in front
	UI.present(holder)
	shown = true
	if section then Owner.section = section end
	if not win or phone ~= Kit.short() then build() else Owner.go(Owner.section, Owner.arg) end
	local to = win.UIScale.Scale
	win.Position = UDim2.new(0.5, 0, 0.5, 30)
	S.tween(win, 0.24, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
	task.spawn(Owner.fetch, "prefs")
end
function Owner.close() if holder.Visible then UI.close() end end
function Owner.toggle() if holder.Visible then Owner.close() else Owner.open() end end
holder:GetPropertyChangedSignal("Visible"):Connect(function() -- however it was closed
	shown = holder.Visible
	if not shown then drop() GuiService.SelectedObject = nil if line then line.box:ReleaseFocus() end end
end)
task.spawn(function() -- what it shows is never more than a second and a half old
	while true do
		if shown then Owner.fetch("info") end
		task.wait(1.5)
	end
end)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if shown and phone ~= Kit.short() then build() end end)

------------------------------------------------------------------ the ways in
local star = new("TextButton", { Name = "OwnerStar", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Size = O(44, 40), BackgroundColor3 = P.void, BorderSizePixel = 0, Visible = false, SelectionImageObject = Kit.ring, Parent = slips }, { S.border(P.green, 3) })
Tag.star(28, { Position = O(8, 6), Parent = star })
star.Activated:Connect(function() Audio.play("select", 0.8) Owner.toggle() end)
local strip = new("TextButton", { Name = "TestStrip", Text = "", AutoButtonColor = false, Size = O(150, 34), BackgroundColor3 = P.gold, BorderSizePixel = 0, Visible = false, Parent = slips }, { S.border(P.void, 3) })
text({ Text = "TEST MODE", Size = O(90, 34), Position = O(10, 0), FontFace = S.COMIC, TextSize = 19, Parent = strip })
new("Frame", { Size = O(54, 34), Position = O(96, 0), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = strip }, { text({ Text = "END", Size = UDim2.fromScale(1, 1), FontFace = S.COMIC, TextSize = 19, TextColor3 = P.gold, TextXAlignment = Enum.TextXAlignment.Center }) })
strip.Activated:Connect(function() Owner.run("endtest") end)
function Owner.corner() -- where they are, and whether
	local mine, small = player:GetAttribute("Owner") == true, Kit.short()
	local here = mine and not holder.Visible and UI.gui.Enabled and not player:GetAttribute("Window")
	star.Visible = here and (Owner.prefs.corner or UserInputService.PreferredInput == Enum.PreferredInput.Touch)
	strip.Visible = here and player:GetAttribute("Testing") == true
	star.Position = UDim2.new(1, -212 * UI.gui:FindFirstChildOfClass("UIScale").Scale - 8, 0, small and 6 or 14) -- left of the grist (client/Hud), however large that is
	strip.Position = O(math.clamp(GuiService.TopbarInset.Min.X + 8, 16, 220), small and 8 or 14) -- beside Roblox's own buttons: the one corner no part of the game uses
end
for _, k in { "Owner", "Testing", "Window" } do player:GetAttributeChangedSignal(k):Connect(Owner.corner) end
holder:GetPropertyChangedSignal("Visible"):Connect(Owner.corner)
UI.gui:GetPropertyChangedSignal("Enabled"):Connect(Owner.corner)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(Owner.corner)
Kit.sized(Owner.corner)

local held
UserInputService.InputBegan:Connect(function(input, taken)
	local k = input.KeyCode
	if k == Enum.KeyCode.F4 then Owner.toggle()
	elseif k == Enum.KeyCode.ButtonR3 then
		local my = {}
		held = my
		task.delay(0.6, function() if held == my then Owner.toggle() end end)
	elseif shown and k == Enum.KeyCode.ButtonB then if over then drop() else Owner.close() end
	elseif shown and (k == Enum.KeyCode.ButtonL1 or k == Enum.KeyCode.ButtonR1) then
		local at = 1
		for i, s in List.sections do if s.id == Owner.section then at = i end end
		Owner.go(List.sections[(at - 1 + (k == Enum.KeyCode.ButtonR1 and 1 or -1)) % #List.sections + 1].id)
	elseif shown and not taken and k == Enum.KeyCode.Escape and over then drop()
	elseif shown and not taken and k == Enum.KeyCode.Slash and not pad() then task.defer(function() line.box:CaptureFocus() end) end
end)
UserInputService.InputEnded:Connect(function(input) if input.KeyCode == Enum.KeyCode.ButtonR3 then held = nil end end)

Pages = require(script.Parent.OwnerPages)(Owner)
return Owner
