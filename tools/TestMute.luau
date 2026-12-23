local function hush(s) if s:IsA("Sound") or s:IsA("SoundGroup") or s:IsA("AudioPlayer") then s.Volume = 0 s:GetPropertyChangedSignal("Volume"):Connect(function() if s.Volume ~= 0 then s.Volume = 0 end end) end end
for _, r in { workspace, game:GetService("SoundService"), game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Lighting") } do
	for _, d in r:GetDescendants() do hush(d) end
	r.DescendantAdded:Connect(hush)
end

-- For looking at a phone's screen: game.ReplicatedStorage.Audit:Invoke() says what is too small to read or to hit, or off the screen, in everything now open
-- (or in the
-- ScreenGuis named, in a list). Invoke("press", "FILES") says where the first visible button with that in its text, or that name, is, to click there.
local pl = game:GetService("Players").LocalPlayer
local f = Instance.new("BindableFunction") f.Name = "Audit" f.Parent = game:GetService("ReplicatedStorage")
local edge = Instance.new("ScreenGui") edge.ScreenInsets, edge.ResetOnSpawn, edge.Parent = Enum.ScreenInsets.None, false, pl:WaitForChild("PlayerGui")
local function shown(o)
	while o and not o:IsA("ScreenGui") do if o:IsA("GuiObject") and not o.Visible then return false end o = o.Parent end
	return o ~= nil and o.Enabled and o.Name ~= "CodexAdminPanel"
end
local function box(o) -- what of the screen its scrolling frames leave it
	local a, b, p = Vector2.new(0, -80), workspace.CurrentCamera.ViewportSize, o.Parent
	while p and p:IsA("GuiObject") do
		if p.ClipsDescendants or p:IsA("ScrollingFrame") then a, b = a:Max(p.AbsolutePosition), b:Min(p.AbsolutePosition + p.AbsoluteSize) end
		p = p.Parent
	end
	return a, b
end
local function scaleOf(o) local k = 1 while o do local u = o:FindFirstChildOfClass("UIScale") if u then k *= u.Scale end o = o.Parent end return k end
f.OnInvoke = function(what, name)
	if what == "heap" then return gcinfo() / 1024 end -- MB of Luau memory in the client's own scripts
	local vp, texts, small, off, cut = workspace.CurrentCamera.ViewportSize, {}, {}, {}, {}
	for _, g in pl.PlayerGui:GetChildren() do
		if not g:IsA("ScreenGui") or type(what) == "table" and not table.find(what, g.Name) then continue end
		for _, o in g:GetDescendants() do
			if not o:IsA("GuiObject") or not shown(o) then continue end
			local p, s = o.AbsolutePosition, o.AbsoluteSize
			local a, b = box(o)
			local isText = o:IsA("TextLabel") or o:IsA("TextButton")
			if what == "press" then
				if o:IsA("GuiButton") and (o.Name == name or isText and o.Text:find(name, 1, true)) then
					local at = p + s / 2 - edge.AbsolutePosition * Vector2.xAxis -- the click tool counts from the glass, not from the notch, and from under Roblox's bar
					return { x = math.floor(at.X), y = math.floor(at.Y), text = isText and o.Text or o.Name, inside = at.Y > a.Y and at.Y < b.Y }
				end
				continue
			end
			if p.X >= b.X or p.Y >= b.Y or p.X + s.X <= a.X or p.Y + s.Y <= a.Y then continue end
			if isText and o.Text ~= "" and o.TextTransparency < 0.9 then
				table.insert(texts, { o.TextScaled and s.Y or o.TextSize * scaleOf(o), o.Text:sub(1, 26) })
				if not o.TextFits and not o.TextScaled and o.TextTruncate == Enum.TextTruncate.None then table.insert(cut, o.Text:sub(1, 40)) end
			end
			if o:IsA("GuiButton") then
				local t = isText and o.Text ~= "" and o.Text:sub(1, 20) or o.Name
				if math.min(s.X, s.Y) < 26 then table.insert(small, ("%s %dx%d"):format(t, s.X, s.Y)) end
				if p.X < -4 or p.X + s.X > vp.X + 4 then table.insert(off, ("%s at %d,%d %dx%d"):format(t, p.X, p.Y, s.X, s.Y)) end
			end
		end
	end
	table.sort(texts, function(x, y) return x[1] < y[1] end)
	local t, seen = {}, {}
	for _, x in texts do if #t < 7 and not seen[x[2]] then seen[x[2]] = true table.insert(t, ("%.1f %s"):format(x[1], x[2])) end end
	local function list(l, n) return #l .. ": " .. table.concat(l, " / ", 1, math.min(n, #l)) end
	return "smallest text " .. table.concat(t, " / ") .. "\nsmall buttons " .. list(small, 10) .. "\noff the screen " .. list(off, 8) .. "\ncut off " .. list(cut, 8)
end
task.spawn(function() local g = pl:WaitForChild("PlayerGui"):WaitForChild("CodexAdminPanel", 60) if g and game:GetService("UserInputService").TouchEnabled then g.Enabled = false end end)
