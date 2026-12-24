--[[ What an owner says to everybody, and the news that one has come (server/Owner, server/OwnerActs):
  ownerjoin    a band across the screen, once each time an owner joins. SETTINGS > OWNER ARRIVALS turns it off for whoever doesn't want it
  ownerbanner  an announcement, or that the server is about to close for an update
  ownernote    a message to one player
One at a time, in the order they came. None of it can be clicked, so it never takes a click from a fight. ]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Net = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Net"))
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local Tag = require(script.Parent.OwnerTag)
local P, new, text = S.P, S.new, S.text
local O, U2 = UDim2.fromOffset, UDim2.new
local CENTER = Enum.TextXAlignment.Center

local player = Players.LocalPlayer
local gui = new("ScreenGui", { Name = "OwnerNews", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })

local function tween(o, t, goal, style, dir) TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal):Play() end
local function size() -- as the screen is, a little less on a phone, and smaller again in the middle of a fight
	local fight = player:GetAttribute("Run") or player:GetAttribute("Match")
	return math.clamp(math.min(gui.AbsoluteSize.X / 960, gui.AbsoluteSize.Y / 600), 0.6, 1.8) * (Kit.short() and 0.85 or 1) * (fight and 0.75 or 1)
end

local SHOW = {}
function SHOW.ownerjoin(d)
	local s = size()
	local band = new("Frame", { Name = "Arrival", Size = U2(1, 0, 0, 0), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.27), BackgroundColor3 = P.void, BorderSizePixel = 0, ClipsDescendants = true, Parent = gui })
	for i = 0, 1 do
		new("Frame", { Size = U2(1, 0, 0, 4), AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 3, Parent = band })
		new("Frame", { Size = U2(1, 0, 0, 3), AnchorPoint = Vector2.new(0, i), Position = U2(0, 0, i, i == 0 and 8 or -8), BackgroundColor3 = P.green, BorderSizePixel = 0, ZIndex = 3, Parent = band })
	end
	local mid = new("Frame", { Size = O(860, 116), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = band }, { new("UIScale", { Scale = s }) })
	for i = 0, 1 do Tag.star(63, { AnchorPoint = Vector2.new(i, 0.5), Position = U2(i, 0, 0.5, 0), Parent = mid }) end
	local line = Tag.chrome({ Text = "A SUPABURB OWNER HAS ENTERED THE SESSION", Size = U2(1, -140, 0, 50), Position = O(70, 14), TextSize = 40, TextXAlignment = CENTER, Parent = mid })
	local punch = new("UIScale", { Scale = 1.5, Parent = line })
	local who = new("Frame", { Size = O(0, 34), AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, 66), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = P.green, BorderSizePixel = 0, Rotation = -1.5, Parent = mid },
		{ S.border(P.paper, 2), new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingRight = UDim.new(0, 12) }) })
	new("ImageLabel", { Size = O(34, 34), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&w=48&h=48&id=" .. math.max(d.id, 1), LayoutOrder = 1, Parent = who })
	text({ Text = d.name:upper(), Size = O(0, 34), AutomaticSize = Enum.AutomaticSize.X, FontFace = S.COMIC, TextSize = 26, TextColor3 = P.void, LayoutOrder = 2, Parent = who })
	Audio.play("whomp", 0.6) Audio.play("sparkle", 1)
	tween(band, 0.28, { Size = U2(1, 0, 0, 124 * s) }, Enum.EasingStyle.Back)
	tween(punch, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	if Settings.values.flashes ~= false then
		local fl = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 9, Parent = band })
		tween(fl, 0.45, { BackgroundTransparency = 1 })
	end
	task.wait((player:GetAttribute("Run") or player:GetAttribute("Match")) and 1.8 or 4) -- not in front of a fight
	tween(band, 0.22, { Size = U2(1, 0, 0, 0) }, nil, Enum.EasingDirection.In)
	task.wait(0.25)
	band:Destroy()
end

local function sheet(cap, col, say, from, secs)
	local s = math.max(size(), 0.8) -- it has to be read
	local f = new("Frame", { Name = "News", Size = O(620, 0), AutomaticSize = Enum.AutomaticSize.Y, AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, -260), BackgroundColor3 = P.paper, BorderSizePixel = 0, Parent = gui }, { S.border(P.void, 4), new("UIScale", { Scale = s }) })
	local top = new("Frame", { Size = U2(1, 0, 0, 36), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = f })
	new("Frame", { Size = U2(1, 0, 0, 3), Position = O(0, 36), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f })
	Tag.star(27, { AnchorPoint = Vector2.new(0, 0.5), Position = U2(0, 10, 0.5, 0), Parent = top })
	text({ Text = cap, Size = U2(1, -60, 1, 0), Position = O(48, 0), FontFace = S.COMIC, TextSize = 24, TextColor3 = col, Parent = top })
	new("Frame", { Size = U2(1, 0, 0, 0), Position = O(0, 39), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = f }, {
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }), new("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }),
		text({ Text = say, Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = S.CLEAN, TextSize = 21, TextWrapped = true, TextColor3 = P.void, LayoutOrder = 1 }),
		text({ Text = from and "FROM " .. from:upper() .. ", SUPABURB OWNER" or "", Visible = from ~= nil, Size = U2(1, 0, 0, 16), FontFace = S.BOLD, TextSize = 13, TextColor3 = P.dusk, LayoutOrder = 2 }) })
	Audio.play("beep")
	tween(f, 0.35, { Position = U2(0.5, 0, 0, Kit.short() and 44 or 128) }, Enum.EasingStyle.Back)
	task.wait(secs + #say / 20)
	tween(f, 0.25, { Position = U2(0.5, 0, 0, -260) }, nil, Enum.EasingDirection.In)
	task.wait(0.3)
	f:Destroy()
end
function SHOW.ownerbanner(d) if d.kind == "update" then sheet("UPDATE COMING", P.gold, d.text, nil, 6) else sheet("ANNOUNCEMENT", P.green, d.text, d.from, 5) end end
function SHOW.ownernote(d) sheet("A MESSAGE FOR YOU", P.cyan, d.text, d.from, 6) end

local queue, busy = {}, false
Net.FX.OnClientEvent:Connect(function(kind, d)
	if not SHOW[kind] or kind == "ownerjoin" and not d.test and Settings.values.ownerjoin == false then return end
	table.insert(queue, kind == "ownerbanner" and d.kind == "update" and 1 or #queue + 1, { kind, d })
	if busy then return end
	busy = true
	while queue[1] do
		local q = table.remove(queue, 1)
		local late = os.clock() + 60
		while q[1] == "ownerjoin" and not UI.gui.Enabled and os.clock() < late do task.wait(0.5) end -- not over the opening, the menu or a cinematic. Too late: it isn't news any more
		if q[1] ~= "ownerjoin" or UI.gui.Enabled then
			local ok, err = pcall(SHOW[q[1]], q[2])
			if not ok then warn("[OwnerNews]", err) gui:ClearAllChildren() end
		end
	end
	busy = false
end)

return {}
