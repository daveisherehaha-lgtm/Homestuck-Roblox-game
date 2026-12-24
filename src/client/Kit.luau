--[[ 2D pieces shared by the opening, the main menu, the database and the settings panel:
text corruption, glitch bars, typed text, pixel icons and the menu's one kind of small button. ]]

local S = require(script.Parent.Style)
local Settings = require(script.Parent.Settings)
local Audio = require(script.Parent.Audio)
local P, new = S.P, S.new

local Kit = {}

local NOISE = { "█", "▓", "▒", "░", "#", "%", "/", "?", "0", "1", "X", "_" }
function Kit.corrupt(s, amount) -- swaps a share of the letters for damage; spaces survive so it still reads as words
	local out = {}
	for _, c in utf8.codes(s) do
		local ch = utf8.char(c)
		table.insert(out, ch ~= " " and math.random() < amount and NOISE[math.random(#NOISE)] or ch)
	end
	return table.concat(out)
end
assert(Kit.corrupt("JOHN", 0) == "JOHN" and Kit.corrupt("A B", 1):sub(1, 1) ~= "A", "corrupt")

function Kit.bars(parent, seconds, count) -- a burst of torn scanlines (nothing at all when flashes are off)
	if not Settings.values.flashes then return end
	local list = {}
	for i = 1, count or 10 do
		list[i] = new("Frame", { BorderSizePixel = 0, ZIndex = 50, Parent = parent })
	end
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < seconds do
			for _, f in list do
				f.Visible = math.random() < 0.6
				f.BackgroundColor3 = ({ P.cyan, P.blood, P.paper, P.void, P.green })[math.random(5)]
				f.BackgroundTransparency = math.random() * 0.6
				f.Size = UDim2.new(0.05 + math.random() ^ 2 * 0.7, 0, 0, math.random(2, 14))
				f.Position = UDim2.fromScale(math.random() - 0.1, math.random())
			end
			task.wait(0.045)
		end
		for _, f in list do f:Destroy() end
	end)
end

function Kit.type(label, s, perSecond, sound) -- yields until the line is out; a newer line on the same label takes over
	label.Text, label.MaxVisibleGraphemes = s, 0
	local token = (label:GetAttribute("Token") or 0) + 1
	label:SetAttribute("Token", token)
	local n, t0, last = utf8.len(s), os.clock(), 0
	while label.Parent and label:GetAttribute("Token") == token do
		local shown = math.floor((os.clock() - t0) * perSecond)
		label.MaxVisibleGraphemes = math.min(shown, n)
		if sound and shown - last >= 3 and shown < n then last = shown Audio.note(math.random(-2, 2), 0.35, "hover") end
		if shown >= n then label.MaxVisibleGraphemes = -1 return end
		task.wait()
	end
end

Kit.ICON = {
	house = { "....#....", "...###...", "..#####..", ".#######.", "#########", ".##...##.", ".##.#.##.", ".##.#.##.", ".##.#.##." },
	card = { "#########", "#.......#", "#..###..#", "#..###..#", "#...#...#", "#.#####.#", "#.#####.#", "#.......#", "#########" },
	gear = { "...#.#...", ".#.###.#.", "..#####..", "###...###", ".##...##.", "###...###", "..#####..", ".#.###.#.", "...#.#..." },
	key = { "#########", "#.......#", "#.#...#.#", "#.#...#.#", "#.#.#.#.#", "#.##.##.#", "#.......#", "#########", "#########" },
	eye = { ".........", "..#####..", ".#.....#.", "#..###..#", "#..#.#..#", "#..###..#", ".#.....#.", "..#####..", "........." },
	gate = { "..#####..", ".#..#..#.", "#.#.#.#.#", "#..###..#", "####.####", "#..###..#", "#.#.#.#.#", ".#..#..#.", "..#####.." },
	tower = { "#########", "#.....#.#", "#########", ".........", "#########", "#.....#.#", "#########", "....#....", ".#######." },
	star = { "....#....", "....#....", "...###...", "..#####..", "#########", "..#####..", "...###...", "....#....", "....#...." },
	flask = { "..#####..", "...#.#...", "...#.#...", "...#.#...", "..#...#..", ".#.....#.", ".#######.", "#########", ".#######." },
	book = { "...#.#...", ".###.###.", "#...#...#", "#.#.#.#.#", "#...#...#", "#.#.#.#.#", "#...#...#", "#.##.##.#", ".#.....#." },
	clock = { "..#####..", ".#.....#.", "#...#...#", "#...#...#", "#...###.#", "#.......#", "#.......#", ".#.....#.", "..#####.." },
	pawn = { "...###...", "..#####..", "..#####..", "...###...", "..#####..", "...###...", "...###...", "..#####..", ".#######." },
}
for name, g in Kit.ICON do for _, row in g do assert(#g == 9 and #row == 9, "icon " .. name .. " must be 9x9") end end
function Kit.pixels(icon, px, color, parent) -- one frame per horizontal run; returns the holder and a recolour function
	local holder = new("Frame", { Size = UDim2.fromOffset(9 * px, 9 * px), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = parent })
	for y, row in Kit.ICON[icon] do
		for a, run in row:gmatch("()(#+)") do
			new("Frame", { Size = UDim2.fromOffset(#run * px, px), Position = UDim2.fromOffset((a - 1) * px, (y - 1) * px), BackgroundColor3 = color, BorderSizePixel = 0, Parent = holder })
		end
	end
	return holder, function(c) for _, f in holder:GetChildren() do f.BackgroundColor3 = c end end
end

local ring = new("Frame", { Size = UDim2.new(1, 10, 1, 10), Position = UDim2.fromOffset(-5, -5), BackgroundTransparency = 1 }, { S.border(P.gold, 3) })
Kit.ring = ring -- what a gamepad's selection looks like

-- Dark computer button. paint(on) marks it as the chosen option. Colours: body, text, and what it turns when pointed at.
function Kit.chip(props, onClick, accent)
	accent = accent or P.green
	local on = false
	props.AutoButtonColor, props.BorderSizePixel = false, 0
	props.FontFace, props.TextSize = props.FontFace or S.BOLD, props.TextSize or 14
	props.SelectionImageObject = ring
	local edge = S.border(P.dream:Lerp(P.void, 0.45), 2)
	local b = new("TextButton", props, { edge })
	local function paint(v, hover)
		if v ~= nil then on = v end
		b.BackgroundColor3 = on and accent or (hover and P.dusk:Lerp(P.paper, 0.16) or P.dusk)
		b.TextColor3 = on and S.onColor(accent) or P.paper
		edge.Color = (on or hover) and accent or P.dream:Lerp(P.void, 0.45)
	end
	local function enter() paint(nil, true) Audio.play("hover") end
	local function leave() paint() end
	b.MouseEnter:Connect(enter) b.SelectionGained:Connect(enter)
	b.MouseLeave:Connect(leave) b.SelectionLost:Connect(leave)
	b.Activated:Connect(function()
		if not b.Active then return end
		Audio.play("select", 0.8)
		onClick(b)
	end)
	paint()
	return b, paint
end

function Kit.fit(scale, w, h, margin, phone) -- keeps a panel of w by h inside any screen, then applies the player's size setting. phone: the margin there, if another
	local function go()
		local vp = workspace.CurrentCamera.ViewportSize
		local margin = Kit.short() and phone or margin
		scale.Scale = math.clamp(math.min(vp.X / (w + margin), vp.Y / (h + margin)), 0.3, 1.6) * math.min(Settings.values.size, 1.1)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(go)
	Settings.onChange(go)
end

-- A window (w by h, centred in its parent) with its own UIScale. Where there is room all of it is on the screen at once. On a phone that would leave
-- 6 point letters and buttons nobody can hit, so there it is as wide as the screen and dragged up and down, with an X that stays where it is.
-- opts: under (the UIScale over its parent), onClose, bottom (pixels to stay clear of down there)
local TOP = 44 -- a tall window starts this far down: Roblox's own buttons are in the corner above it
local safe = new("ScreenGui", { Name = "SafeArea", ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, ResetOnSpawn = false, Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") })
function Kit.short() local y = workspace.CurrentCamera.ViewportSize.Y return y < 480 and y > 100 end -- (it is 1 until the screen's size is known)
-- Runs fn now and whenever the screen changes size. The size comes late on some devices, so nothing may be decided by it once and for all.
function Kit.sized(fn) workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fn) fn() end
-- On a phone, letters grow (by up to `most`) for as long as they still fit the box they were given; anywhere else they are left alone.
function Kit.legible(root, most)
	local begun, again = false, setmetatable({}, { __mode = "k" })
	local function look(o)
		if not (o:IsA("TextLabel") or o:IsA("TextButton")) or o.TextScaled or o:GetAttribute("Legible") then return end
		o:SetAttribute("Legible", true) -- once is enough, even in a window inside a window
		local base, due, mine = o.TextSize, false, false
		local function fit()
			due = false
			if not o:IsDescendantOf(root) or o.AbsoluteSize.X < 2 or o.Text == "" then return end
			mine = true
			local size = Kit.short() and math.floor(base * most) or base
			o.TextSize = size
			local function out() local b, a = o.TextBounds, o.AbsoluteSize return not o.TextFits or b.X > a.X - (o:FindFirstChildOfClass("UIPadding") and 20 or o:IsA("TextButton") and 6 or 0) or b.Y > a.Y + 1 end
			while size > base and out() do size -= 1 o.TextSize = math.max(size, base) end
			mine = false
		end
		local function later() if not due then due = true task.defer(fit) end end
		o:GetPropertyChangedSignal("Text"):Connect(later)
		o:GetPropertyChangedSignal("AbsoluteSize"):Connect(later)
		o:GetPropertyChangedSignal("TextSize"):Connect(function() if not mine then base = o.TextSize later() end end) -- whoever drew it changed its mind
		again[o] = later
		later()
	end
	local function begin()
		for _, later in again do later() end -- the screen changed: a window made bigger, or a size that came late
		if begun or not Kit.short() then return end
		begun = true
		for _, o in root:GetDescendants() do look(o) end
		root.DescendantAdded:Connect(look)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(begin)
	begin()
end

function Kit.page(win, w, h, margin, opts)
	opts = opts or {}
	local scale, home, pan, x = new("UIScale", { Parent = win }), win.Parent, nil, nil
	local own = opts.onClose and win:FindFirstChild("Close", true) -- its own X. On a phone there is a bigger one, and one is enough
	if opts.onClose and not own then win.DescendantAdded:Connect(function(d) if d.Name == "Close" and not own then own = d own.Visible = not Kit.short() end end) end -- the menu fills its settings in later
	local function follow()
		if not pan then return end
		pan.Visible, x.Visible = win.Visible, win.Visible and opts.onClose ~= nil
		if win.Visible then pan.CanvasPosition = Vector2.zero end
	end
	local function go()
		local vp, size = workspace.CurrentCamera.ViewportSize, Settings.values.size
		if own then own.Visible = not Kit.short() end
		if not Kit.short() then
			if pan then win.Parent = home pan:Destroy() x:Destroy() pan, x = nil, nil end
			scale.Scale = opts.under and 1 or math.clamp(math.min(vp.X / (w + margin), vp.Y / (h + margin)), 0.3, 1.6) * math.min(size, 1.1)
			return
		end
		h = win.Size.Y.Offset -- one of them grows
		local under, bottom = opts.under and opts.under.Scale or 1, opts.bottom or 0
		local wide = safe.AbsoluteSize.X > 100 and math.min(safe.AbsoluteSize.X, vp.X) or vp.X
		local k = math.clamp((wide - 28) / w * math.min(size, 1), 0.3, 1)
		if not pan then
			pan = new("ScrollingFrame", { Name = win.Name .. "Pan", AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarImageColor3 = P.green, ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = false, ZIndex = win.ZIndex, Parent = home })
			x = Kit.chip({ Name = "Shut", Text = "X", FontFace = S.COMIC, AnchorPoint = Vector2.new(1, 0), ZIndex = win.ZIndex + 1, Parent = home }, function() opts.onClose() end, P.blood)
			win.Parent = pan
		end
		pan.Size, pan.Position = UDim2.new(0, (w * k + 28) / under, 1, -bottom / under), UDim2.fromScale(0.5, 0)
		pan.CanvasSize, pan.ScrollBarThickness = UDim2.fromOffset(0, math.max(vp.Y - bottom, h * k + 2 * TOP) / under), 8
		x.Size, x.Position, x.TextSize = UDim2.fromOffset(44 / under, 36 / under), UDim2.new(0.5, (w * k / 2 + 3) / under, 0, math.max(6, (vp.Y - bottom - h * k) / 2 - 3) / under), 24 / under
		scale.Scale = k / under
		follow()
	end
	win:GetPropertyChangedSignal("Visible"):Connect(follow)
	win:GetPropertyChangedSignal("Size"):Connect(go)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(go)
	safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(go)
	if opts.under then opts.under:GetPropertyChangedSignal("Scale"):Connect(go) end
	Settings.onChange(go)
	go()
	Kit.legible(win, 1.35)
	return scale
end

-- The slips that come in at the side: out(w) is where one w wide waits, home(w, h, y) where it stops, y down the screen. On a phone that is where Dodge
-- and Block are, so there they come up from below, between the stick and the abilities, and take turns: turn(slip) waits for the last one, over(slip) lets the next one in.
-- In a fight the boons are dealt halfway down that side, so on a bigger screen they all use the corner under them, in turns as well.
local lane
local function fight() local me = game:GetService("Players").LocalPlayer return me:GetAttribute("Run") ~= nil or me:GetAttribute("Match") ~= nil end
function Kit.out(w, y, off) return Kit.short() and UDim2.new(0, 196, 1, 40) or fight() and UDim2.new(1, w + 20, 1, -100) or UDim2.new(1, w + 20, y, off or 0) end
function Kit.home(w, h, y, off) -- with a controller on a phone your health is down there, as on a PC: above it then, beside the menu
	local touch = game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch
	return Kit.short() and UDim2.new(0, touch and 196 or 256, 1, -h - (touch and 14 or 168)) or fight() and UDim2.new(1, -w - 16, 1, -h - 28) or UDim2.new(1, -w - 16, y, off or 0)
end
-- What may come up in a fight and what waits. brawl(): blows are falling, given or taken in the last three seconds. held(): news (a card, a badge, a goal, a
-- file) waits until the floor is done, or until nothing has happened for a good while. onBrawl(fn): called when either changes.
local function since() -- the last blow, in seconds
	local me = game:GetService("Players").LocalPlayer
	return workspace:GetServerTimeNow() - math.max(me:GetAttribute("CombatT") or 0, me:GetAttribute("HitT") or 0)
end
Kit.floorDone, Kit.bossOn, Kit.bossFloor = false, false, false -- client/UI keeps them: the gate is open; a boss is up; he is what the floor is about
function Kit.brawl() return fight() and since() < 3 end
function Kit.held() return fight() and (Kit.bossOn or since() < (Kit.floorDone and 3 or 9)) end -- an open gate doesn't stop whoever is still hitting you
local told = {}
function Kit.onBrawl(fn) table.insert(told, fn) task.defer(fn) end
task.spawn(function()
	local was, wasHeld = false, false
	while true do
		task.wait(0.15)
		local b, h = Kit.brawl(), Kit.held()
		if b == was and h == wasHeld then continue end
		if b and not was then Kit.brawlT = os.clock() end
		was, wasHeld = b, h
		for _, fn in told do task.spawn(fn) end
	end
end)
function Kit.turn(slip, now) -- now: somebody is waiting for an answer to this one
	while lane and lane ~= slip and (Kit.short() or fight()) or not now and Kit.held() do task.wait(0.1) end
	lane = slip
end
function Kit.over(slip) if lane == slip then lane = nil end end

-- A piece of the HUD that is k times its size on a phone, where the HUD as a whole is half size.
function Kit.bigger(o, k)
	local scale = new("UIScale", { Parent = o })
	Kit.sized(function() scale.Scale = Kit.short() and k or 1 end)
end

return Kit
