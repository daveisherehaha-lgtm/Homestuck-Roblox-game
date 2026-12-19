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

function Kit.fit(scale, w, h, margin) -- keeps a panel of w by h inside any screen, then applies the player's size setting
	local function go()
		local vp = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(vp.X / (w + margin), vp.Y / (h + margin)), 0.3, 1.6) * math.min(Settings.values.size, 1.1)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(go)
	Settings.onChange(go)
end

return Kit
