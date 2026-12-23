--[[ What a strife shows across the top (server/Pvp sends "strife" when it starts, and to whoever starts watching): everyone in it, their
health, and the clock between them. And the strip that says you are looking for one while you walk around (the Seeking attribute). ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Net = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Net"))
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local Kit = require(script.Parent.Kit)
local Tag = require(script.Parent.OwnerTag)

local player = Players.LocalPlayer
local P, new, text = S.P, S.new, S.text
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local gui = new("ScreenGui", { Name = "Strife", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 6, Parent = player:WaitForChild("PlayerGui") })

------------------------------------------------------------------ the fight
local W, H, GAP, CLOCK = 184, 44, 8, 96
local top = new("Frame", { Size = UDim2.fromOffset(0, H), Position = UDim2.new(0.5, 0, 0, 12), AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Visible = false, Parent = gui })
local fit = new("UIScale", { Parent = top })
local clock = text({ Text = "", Size = UDim2.fromOffset(CLOCK, H), FontFace = S.COMIC, TextSize = 34, TextColor3 = P.paper, TextXAlignment = CENTER, BackgroundTransparency = 0,
	BackgroundColor3 = P.void, Parent = top })
S.border(P.paper, 3).Parent = clock
local card, rows -- what the server said, and { player, fill, frame, name }

local function show(d)
	for _, r in rows or {} do r.frame:Destroy() end
	card, rows = d, {}
	local me
	for _, f in d.fighters do if f.player == player then me = f.team end end
	local list = table.clone(d.fighters)
	table.sort(list, function(a, b) -- you, then your side, then the others
		local ka = (a.player == player and 0 or a.team == me and 1 or 1 + a.team) * 10
		local kb = (b.player == player and 0 or b.team == me and 1 or 1 + b.team) * 10
		return ka == kb and a.player.UserId < b.player.UserId or ka < kb
	end)
	if me == nil then table.sort(list, function(a, b) return a.team == b.team and a.player.UserId < b.player.UserId or a.team < b.team end) end
	local left = d.teams and #list // 2 or math.ceil(#list / 2) -- how many stand left of the clock
	for i, f in list do
		local x = i <= left and (i - 1) * (W + GAP) or left * (W + GAP) + CLOCK + GAP + (i - left - 1) * (W + GAP)
		local frame = new("Frame", { Size = UDim2.fromOffset(W, H), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = top })
		S.border(f.player == player and P.green or (me and f.team == me) and P.cyan or P.paper, 3).Parent = frame
		local flip = i > left
		local name = text({ Text = f.player.DisplayName:upper(), Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 3), FontFace = S.COMIC, TextSize = S.SIZE.title, TextColor3 = P.paper,
			TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = flip and RIGHT or nil, Parent = frame })
		Tag.mark(name, f.player)
		local back = new("Frame", { Size = UDim2.new(1, -16, 0, 12), Position = UDim2.fromOffset(8, 26), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Parent = frame })
		local fill = new("Frame", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(flip and 1 or 0, 0), AnchorPoint = Vector2.new(flip and 1 or 0, 0), BorderSizePixel = 0,
			BackgroundColor3 = (f.player == player or me and f.team == me) and P.green or P.blood, Parent = back })
		table.insert(rows, { player = f.player, frame = frame, name = name, fill = fill, k = 1 })
	end
	local w = #list * (W + GAP) + CLOCK
	top.Size = UDim2.fromOffset(w, H)
	clock.Position = UDim2.fromOffset(left * (W + GAP), 0)
	fit.Scale = math.clamp((workspace.CurrentCamera.ViewportSize.X - 360) / w, 0.5, 1) -- clear of the grist counter
	top.Visible = true
end
Net.State.OnClientEvent:Connect(function(kind, d) if kind == "strife" then show(d) end end)

RunService.Heartbeat:Connect(function(dt)
	if not card then return end
	local id = player:GetAttribute("Match") or player:GetAttribute("Watch")
	if id ~= card.id then
		card, top.Visible = nil, false
		return
	end
	local left = card.ends - workspace:GetServerTimeNow()
	local total = math.clamp(math.ceil(left), 0, card.length)
	clock.Text = left > 0 and ("%d:%02d"):format(total // 60, total % 60) or "END IT"
	clock.TextColor3 = left <= 10 and P.blood or P.paper
	for _, r in rows do
		local hum = r.player.Parent and r.player:GetAttribute("Match") == card.id and r.player.Character and r.player.Character:FindFirstChildOfClass("Humanoid")
		local out = not r.player.Parent or r.player:GetAttribute("Match") ~= card.id or hum and hum.Health <= 0
		local k = out and 0 or hum and math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) or r.k
		r.k += (k - r.k) * math.min(1, dt * 14)
		r.fill.Size = UDim2.fromScale(r.k < 0.005 and 0 or r.k, 1)
		r.name.TextColor3 = out and P.dream or P.paper
		r.name.TextTransparency = out and 0.4 or 0
	end
end)

------------------------------------------------------------------ looking for one
local seek = new("Frame", { Size = UDim2.fromOffset(392, 48), Position = UDim2.new(0.5, -196, 0, 12), BackgroundColor3 = P.void, BorderSizePixel = 0, Visible = false, Parent = gui }, { S.border(P.green, 3) })
text({ Text = "LOOKING FOR A STRIFE", Size = UDim2.fromOffset(260, 14), Position = UDim2.fromOffset(12, 6), FontFace = S.BOLD, TextSize = S.SIZE.caption, TextColor3 = P.green, Parent = seek })
local what = text({ Text = "", Size = UDim2.fromOffset(270, 24), Position = UDim2.fromOffset(12, 20), FontFace = S.COMIC, TextSize = S.SIZE.title, TextColor3 = P.paper, Parent = seek })
S.button({ Text = "STOP", Size = UDim2.fromOffset(84, 32), Position = UDim2.fromOffset(300, 8), FontFace = S.COMIC, TextSize = S.SIZE.title, BackgroundColor3 = P.blood, TextColor3 = P.paper, Parent = seek },
	function() UI.request("seek") end)
player:GetAttributeChangedSignal("Seeking"):Connect(function()
	local s = player:GetAttribute("Seeking")
	seek.Position = UDim2.new(0.5, -196, 0, Kit.short() and 74 or 12) -- on a phone your health is up there
	seek.Visible, what.Text = s ~= nil, s or ""
end)

return {}
