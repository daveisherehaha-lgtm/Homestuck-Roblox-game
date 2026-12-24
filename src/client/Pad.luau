--[[ A controller in the windows (client/Menu and client/Owner look after their own). VIEW opens the menu and shuts whatever is up, B shuts it too, and the
gold ring is always on something inside the window, also when that has just drawn itself again. In the lobby the D-pad answers what stands at the side:
up for the first steps, left and right for an invitation. The fighting and the boons are in client/Main. ]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local UI = require(script.Parent.UI)
local FX = require(script.Parent.FX)
local Kit = require(script.Parent.Kit)
local SettingsUI = require(script.Parent.SettingsUI)
local Stickers = require(script.Parent.Stickers)
local Trollian = require(script.Parent.Trollian)

local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local K = Enum.KeyCode
GuiService.AutoSelectGuiEnabled = false -- VIEW would put the ring in a corner of the screen, on whatever stands there
pg.SelectionImageObject = Kit.ring

local function on() return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad end
local function window() for name, m in UI.menus do if m.Visible and name ~= "owner" then return m, name end end end
local function shown(o, top) -- it and everything it is in, up to top
	if not o:IsDescendantOf(pg) or o.AbsoluteSize.X < 4 or o.AbsoluteSize.Y < 4 then return false end
	while o and o ~= top do
		if o:IsA("GuiObject") and not o.Visible or o:IsA("ScreenGui") and not o.Enabled then return false end
		o = o.Parent
	end
	return o == top
end
local function pick(win, near) -- the button nearest to where the ring was, or the first there is to read
	local best, least, x = nil, math.huge, nil
	for _, o in win:GetDescendants() do
		if o:IsA("ScrollingFrame") then o.Selectable = o:FindFirstChildWhichIsA("GuiButton", true) == nil end -- a list of buttons is not something to stop on itself
		if not (o:IsA("GuiButton") and o.Selectable and shown(o, win)) then continue end
		if o.Name == "Close" then x = o continue end
		local at = o.AbsolutePosition + o.AbsoluteSize / 2
		local d = near and (at - near).Magnitude or at.X + at.Y
		if d < least then best, least = o, d end
	end
	return best or x
end
local function crosses() -- what the X in the corner says
	for name, m in UI.menus do
		local x = name ~= "owner" and m:FindFirstChild("Close", true)
		if x and x:IsA("TextButton") then x.Text = on() and "B" or "X" end
	end
end

local up, since, at, before, fresh = nil, 0, nil, nil, false -- the window with the ring in it, since when, where the ring was, where it was before that window, and whether it has yet to be put there
local function ready() return os.clock() - since > (up == UI.menus.results and 1.2 or 0.2) end -- whoever was still hitting B when the boss fell wants to see how it went
task.spawn(function()
	while true do
		task.wait(0.05)
		if not on() then up = nil continue end
		local win = window()
		local sel = GuiService.SelectedObject
		if win ~= up then
			if win and not up then before = sel end
			up, since, at, fresh = win, os.clock(), nil, true
			if not win then GuiService.SelectedObject = before and shown(before) and before or nil continue end
			for _, side in { "Up", "Down", "Left", "Right" } do win["SelectionBehavior" .. side] = Enum.SelectionBehavior.Stop end
			win.SelectionGroup = true
			crosses()
		end
		if not win or not ready() then continue end
		if not fresh and sel and shown(sel) and sel:IsDescendantOf(win) then at = sel.AbsolutePosition + sel.AbsoluteSize / 2 continue end
		sel = pick(win, at) -- fresh: Roblox has already taken it from the last window to whatever lies nearest in this one
		GuiService.SelectedObject = sel
		fresh = fresh and sel == nil
	end
end)

UserInputService.InputBegan:Connect(function(i)
	if i.UserInputType.Name:sub(1, 7) ~= "Gamepad" or SettingsUI.listening then return end
	local k, win = i.KeyCode, window()
	if win then
		if (k == K.ButtonB or k == K.ButtonSelect) and ready() then task.delay(0, UI.close) end -- after client/Main has had a look: B is also a dodge
		return
	end
	if UI.menuOpen or not UI.gui.Enabled or FX.inCinematic() then return end
	if k == K.ButtonSelect then UI.open("phone") return end
	if me:GetAttribute("Run") or me:GetAttribute("Match") or Stickers.up() then return end -- the boons and the stickers have the D-pad
	if k == K.DPadUp then UI.stepGo()
	elseif k == K.DPadRight then Trollian.answer(true)
	elseif k == K.DPadLeft then Trollian.answer(false) end
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	crosses()
	if not on() and window() then GuiService.SelectedObject = nil end
end)

return {}
