--[[ Draws the server's unprompted chatter (server/Pester) as a Pesterchum window on the right of the screen:
paper body, heavy ink outline, Pesterchum-gold title bar, each line typed out in the speaker's canon text colour.
Lines stack (newest at the bottom, four at most) and the window slides away after a quiet spell. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local C, new = S.C, S.new

local Pester = {}
local MAX, HOLD = 4, 7

local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
local hs = pg:WaitForChild("HS") -- the HUD; it switches off for the title screen and cinematics, and so does this
local gui = new("ScreenGui", { Name = "HSPester", ResetOnSpawn = false, DisplayOrder = 2, Enabled = hs.Enabled, Parent = pg })
local boon, waiting, steps -- the boon cards share the right edge with this window; it steps aside while they are up, and on a phone for the first steps too (client/ProgressUI)
local me = Players.LocalPlayer
local function trial() return Kit.short() and (me:GetAttribute("Zone") or ""):find("^ascent_") ~= nil end -- on a phone it would cover half of one
local function sync() gui.Enabled = hs.Enabled and not (boon and boon.Visible) and not (waiting and waiting.Visible and Kit.short()) and not (steps and steps.Visible and Kit.short()) and not trial() and not me:GetAttribute("Paged") end
me:GetAttributeChangedSignal("Zone"):Connect(sync)
me:GetAttributeChangedSignal("Paged"):Connect(sync) -- a whole page is up (client/Strife)
local function watch(d)
	if d.Name == "BoonOffer" then boon = d elseif d.Name == "BoonWaiting" then waiting = d elseif d.Name == "FirstSteps" then steps = d else return end
	d:GetPropertyChangedSignal("Visible"):Connect(sync)
	sync()
end
hs:GetPropertyChangedSignal("Enabled"):Connect(sync)
pg.DescendantAdded:Connect(watch)
for _, name in { "BoonOffer", "BoonWaiting", "FirstSteps" } do
	local found = pg:FindFirstChild(name, true)
	if found then watch(found) end
end
local function place(x) return (Kit.short() or me:GetAttribute("Run") or me:GetAttribute("Match")) and UDim2.new(1, x, 0, Kit.short() and 64 or 104) or UDim2.new(1, x, 0.3, 0) end -- on a phone: above Dodge and Block. In a fight: up under the grist, out of the picture
local win = new("CanvasGroup", { AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(330, 0), AutomaticSize = Enum.AutomaticSize.Y,
	Position = place(360), BackgroundColor3 = C.paper, BorderSizePixel = 0, GroupTransparency = 1, Parent = gui },
	{ S.border(C.ink, 4), new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
Kit.bigger(win, 0.7)
local function layer() gui.DisplayOrder = (Kit.short() or me:GetAttribute("Window")) and -1 or 2 end -- never over an open window, and on a phone the windows fill the screen
Kit.sized(layer)
me:GetAttributeChangedSignal("Window"):Connect(layer)
local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = C.pester, BorderSizePixel = 0, LayoutOrder = 0, Parent = win })
new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = bar })
S.text({ Text = "pesterchum", Size = UDim2.new(1, -16, 1, -2), Position = UDim2.fromOffset(8, 0), FontFace = S.COMIC, TextSize = 19, Parent = bar })
for i = 0, 7 do -- the board strip every window title carries
	new("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(1, -60 + i * 6, 0, 5 + i % 2 * 6), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = bar })
end
local list = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = win },
	{ S.pad(8), new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

local order, shown, token = 0, false, 0

local function esc(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local function show(on)
	if on == shown then return end
	shown = on
	S.tween(win, 0.3, { Position = place(on and -16 or 360), GroupTransparency = on and 0 or 1 })
end

local function addLine(l)
	order += 1
	local col = S.hex(l.color or "000000")
	if col.R * 0.3 + col.G * 0.59 + col.B * 0.11 > 0.7 then col = col:Lerp(C.ink, 0.45) end -- pale glow colours vanish on paper
	local body = string.format("<b>%s:</b> %s", esc(l.initials or "??"), esc(l.text))
	local label = S.text({ Text = body, RichText = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		FontFace = S.BOLD, TextSize = S.SIZE.body, TextColor3 = col, MaxVisibleGraphemes = 0, LayoutOrder = order, Parent = list })
	local kids = {}
	for _, k in list:GetChildren() do if k:IsA("TextLabel") then table.insert(kids, k) end end
	table.sort(kids, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	for i = 1, #kids - ((me:GetAttribute("Run") or me:GetAttribute("Match")) and 2 or MAX) do kids[i]:Destroy() end -- a fight has room for two
	local n = utf8.len(label.ContentText) or #label.ContentText
	S.tween(label, math.clamp(n * 0.025, 0.25, 1.2), { MaxVisibleGraphemes = n }, Enum.EasingStyle.Linear) -- typed out
end

function Pester.show(lines)
	if not hs.Enabled then return end -- nobody chats over a cutscene (boon cards only delay it: see sync)
	token += 1
	local my = token
	show(true)
	task.spawn(function()
		for _, l in lines do
			if l.delay then task.wait(l.delay) end
			addLine(l)
		end
		task.wait(Kit.brawl() and math.min(HOLD, 3) or HOLD) -- no longer than it takes to read, while somebody is swinging at you
		if token == my then show(false) end
	end)
end

Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "pester" then Pester.show(d.lines) end
end)

return Pester
