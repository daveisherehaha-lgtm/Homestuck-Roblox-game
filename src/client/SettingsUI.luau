--[[ The one settings panel: SYSTEM CONFIGURATION and INPUT MAPPING. The main menu and the lobby each build a copy;
both edit the same Settings. ]]

local UserInputService = game:GetService("UserInputService")
local Prefs = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Prefs)
local S = require(script.Parent.Style)
local Settings = require(script.Parent.Settings)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local P, new, text = S.P, S.new, S.text

local SettingsUI = { listening = false } -- listening: the next key belongs to a binding, not to the menu
local W, H = 640, 640

local ROWS = {
	{ "music", "MUSIC", "The tune the void hums to itself." },
	{ "ambience", "AMBIENCE", "Wind, machinery, whatever that was." },
	{ "sfx", "SOUND EFFECTS", "Combat, buttons, consequences." },
	{ "cinematics", "TRANSFORMATIONS", "Short skips to the good part.", { { "FULL", "Full" }, { "SHORT", "Short" } } },
	{ "shake", "CAMERA SHAKE", "For impacts. And dread.", { { "ON", true }, { "OFF", false } } },
	{ "flashes", "GLITCHES AND FLASHES", "Turn off if flickering light bothers you.", { { "ON", true }, { "OFF", false } } },
	{ "events", "UNEXPLAINED EVENTS", "The menu does things. This asks it not to.", { { "ON", true }, { "OFF", false } } },
	{ "stickers", "OTHER PEOPLE'S STICKERS", "Off: only your own pop up.", { { "ON", true }, { "OFF", false } } },
	{ "ownerjoin", "OWNER ARRIVALS", "The big news when an owner joins.", { { "ON", true }, { "OFF", false } } },
	{ "camera", "CAMERA SPEED", "How far the mouse turns the view.", { { "1", 1 }, { "2", 2 }, { "3", 3 }, { "4", 4 }, { "5", 5 } }, 34 },
	{ "size", "INTERFACE SIZE", "Bigger is easier on phones and TVs.", { { "SMALL", 0.85 }, { "NORMAL", 1 }, { "LARGE", 1.15 } } },
}

-- opts: onClose, onReplay (menu only: adds REPLAY OPENING). Returns the panel and an open(page) function.
function SettingsUI.build(parent, opts)
	local win = new("Frame", { Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = P.void, BackgroundTransparency = 0.06, BorderSizePixel = 0, ZIndex = 5, Parent = parent },
		{ S.border(P.paper, 3) })
	local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = P.paper, BorderSizePixel = 0, Parent = win })
	text({ Text = "SKAIANET // CONTROL PANEL", Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(14, 0), FontFace = S.PIXEL, TextSize = 12, TextColor3 = P.void, Parent = bar })
	Kit.chip({ Name = "Close", Text = "X", Size = UDim2.fromOffset(28, 24), Position = UDim2.new(1, -34, 0, 5), Parent = bar }, function() opts.onClose() end, P.blood)

	local pages, tabs, refresh = {}, {}, {}
	local function open(name)
		for n, f in pages do f.Visible = n == name tabs[n](n == name) end
	end
	for i, t in { { "config", "SYSTEM CONFIGURATION" }, { "input", "INPUT MAPPING" } } do
		local b, paint = Kit.chip({ Text = t[2], Size = UDim2.fromOffset(300, 32), Position = UDim2.fromOffset(14 + (i - 1) * 310, 46), Parent = win }, function() open(t[1]) end)
		tabs[t[1]] = paint
		pages[t[1]] = new("Frame", { Name = t[1], Size = UDim2.new(1, -28, 1, -140), Position = UDim2.fromOffset(14, 90), BackgroundTransparency = 1, Visible = false, Parent = win })
	end
	local function row(page, i, title, note, h)
		local r = new("Frame", { Size = UDim2.new(1, 0, 0, note and h - 4 or h - 6), Position = UDim2.fromOffset(0, (i - 1) * h), BackgroundColor3 = P.dusk, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = pages[page] })
		new("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = P.dream, BorderSizePixel = 0, Parent = r })
		text({ Text = title, Size = UDim2.fromOffset(300, 22), Position = UDim2.fromOffset(16, note and 2 or (h - 28) / 2), FontFace = S.BOLD, TextSize = 15, TextColor3 = P.paper, Parent = r })
		if note then text({ Text = note, Size = UDim2.fromOffset(330, 16), Position = UDim2.fromOffset(16, 22), FontFace = S.CLEAN, TextSize = 14, TextColor3 = P.dream:Lerp(P.paper, 0.35), Parent = r }) end
		return r
	end

	for i, d in ROWS do
		local r, name, options = row("config", i, d[2], d[3], 45), d[1], d[4]
		if not options then -- volume: six steps, silence first
			options = {}
			for v = 0, 5 do options[v + 1] = { tostring(v), v } end
		end
		local w = d[5] or d[4] and 78 or 34
		for j, o in options do
			local b, paint = Kit.chip({ Text = o[1], Size = UDim2.fromOffset(w, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10 - (#options - j) * (w + 6), 0.5, 0), Parent = r },
				function() Settings.set(name, o[2]) end)
			table.insert(refresh, function()
				local v = Settings.values[name]
				if d[4] then paint(v == o[2]) else paint(o[2] > 0 and v >= o[2] or v == o[2]) end -- volume fills up like a meter
			end)
		end
	end

	local listen -- { action, finish }
	text({ Text = "ACTION", Size = UDim2.fromOffset(200, 18), Position = UDim2.fromOffset(16, 0), FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.green, Parent = pages.input })
	text({ Text = "KEYBOARD", Size = UDim2.fromOffset(180, 18), Position = UDim2.new(1, -330, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.green, Parent = pages.input })
	text({ Text = "GAMEPAD", Size = UDim2.fromOffset(120, 18), Position = UDim2.new(1, -130, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.green, Parent = pages.input })
	local note = text({ Text = "", Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(2, 414), FontFace = S.CLEAN, TextSize = 14, TextColor3 = P.paper, TextWrapped = true, Parent = pages.input })
	local IDLE = "Pick a key, then press the new one. A key that is already taken swaps places."
	note.Text = IDLE
	for i, a in Prefs.actions do
		local r = row("input", i, a[2], nil, 39)
		r.Position += UDim2.fromOffset(0, 24)
		local b
		b = Kit.chip({ Text = "", Size = UDim2.fromOffset(180, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, -330, 0.5, 0), Parent = r }, function()
			if listen then listen.finish() end
			SettingsUI.listening = true
			b.Text, note.Text = "PRESS A KEY", "Listening. Press Escape to leave it as it was."
			listen = { action = a[1], finish = function(msg)
				listen = nil
				b.Text, note.Text = Settings.keyName(Settings.keys[a[1]]), msg or IDLE
				task.delay(0.2, function() if not listen then SettingsUI.listening = false end end) -- the same key press must not also steer the menu
			end }
		end, P.cyan)
		text({ Text = Settings.padName(a[4]), Size = UDim2.fromOffset(120, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, -130, 0.5, 0), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 14, TextColor3 = P.paper, Parent = r })
		table.insert(refresh, function() if not (listen and listen.action == a[1]) then b.Text = Settings.keyName(Settings.keys[a[1]]) end end)
	end
	UserInputService.InputBegan:Connect(function(i)
		if not listen then return end
		local mouse = i.UserInputType == Enum.UserInputType.MouseButton1
		if not mouse and i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local key = mouse and "MouseButton1" or i.KeyCode.Name
		if key == "Escape" or (mouse and listen.action ~= "light") then listen.finish() return end -- only attacks belong on a click
		if Settings.bind(listen.action, key) then
			Audio.play("beep")
			listen.finish(Settings.keyName(key) .. " it is.")
		else
			Audio.play("deny")
			listen.finish(Settings.keyName(key) .. " is spoken for. Try another.")
		end
	end)
	win:GetPropertyChangedSignal("Visible"):Connect(function() if not win.Visible and listen then listen.finish() end end)

	Kit.chip({ Text = "DEFAULT KEYS", Size = UDim2.fromOffset(180, 32), Position = UDim2.new(0, 14, 1, -42), Parent = win }, function() Settings.resetKeys() end)
	if opts.onReplay then Kit.chip({ Text = "REPLAY OPENING", Size = UDim2.fromOffset(200, 32), Position = UDim2.new(0, 204, 1, -42), Parent = win }, opts.onReplay, P.gold) end
	Settings.onChange(function() for _, fn in refresh do fn() end end)
	open("config")
	return win, open
end

return SettingsUI
