--[[ How the two owners of SUPABURB are marked. Who they are is the server's to say (player attribute `Owner`, server/Owner); this only draws it.
  Tag.chrome   polished lettering: silver from top to bottom, and a band of light with a little rainbow in it that travels across. The one place in the
               game with gradients, because the owner asked for metal (PLAN4, part 11)
  Tag.star     the emblem
  Tag.mark     the small OWNER plate at the end of a name in a list, on a card or in a bar: Tag.mark(label, player) as often as you like
  the nameplate over an owner's head puts itself up, for whoever has the attribute. Your own you see in the lobby, never while you fight
Everything that shines is moved by one loop, and only while it can be seen. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Settings = require(script.Parent.Settings)
local P, new, hex = S.P, S.new, S.hex

local Tag = {}
local SILVER = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex("FFFFFF")), ColorSequenceKeypoint.new(0.34, hex("E4E8F2")), ColorSequenceKeypoint.new(0.5, hex("7C8499")), ColorSequenceKeypoint.new(0.56, hex("F4F6FF")),
	ColorSequenceKeypoint.new(0.8, hex("C2C9DA")), ColorSequenceKeypoint.new(1, hex("FFFFFF")) }) -- a horizon across the middle is what makes it metal
local LIGHT = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex("40DDE2")), ColorSequenceKeypoint.new(0.32, hex("BFA8FF")), ColorSequenceKeypoint.new(0.45, hex("FFFFFF")), ColorSequenceKeypoint.new(0.55, hex("FFFFFF")),
	ColorSequenceKeypoint.new(0.68, hex("FFE9A0")), ColorSequenceKeypoint.new(1, hex("FF9AC8")) })
local BAND = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 1), NumberSequenceKeypoint.new(0.44, 0.15), NumberSequenceKeypoint.new(0.56, 0.15), NumberSequenceKeypoint.new(0.7, 1), NumberSequenceKeypoint.new(1, 1) })

local moving = {} -- [the thing] = { what to do to it: fn(t), the gui it is in }
local loop
function Tag.move(thing, fn)
	moving[thing] = { fn, thing:FindFirstAncestorWhichIsA("LayerCollector") }
	loop = loop or RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for o, m in moving do
			if not o:IsDescendantOf(game) then moving[o] = nil continue end
			if not m[2] then m[2] = o:FindFirstAncestorWhichIsA("LayerCollector") end
			if not m[2] or m[2].Enabled then m[1](t) end
		end
		if next(moving) == nil then loop:Disconnect() loop = nil end
	end)
end

local EVERY, TAKES = 3.4, 1.1 -- the light passes this often, and this fast (seconds)
function Tag.chrome(props, thick) -- props: a TextLabel's. Returns the lettering
	props.TextColor3, props.FontFace = P.paper, props.FontFace or S.COMIC
	local under = S.text(props)
	new("UIGradient", { Color = SILVER, Rotation = 90, Parent = under })
	new("UIStroke", { Color = P.void, Thickness = thick or 2, LineJoinMode = Enum.LineJoinMode.Miter, Parent = under })
	local over = S.text({ Name = "Shine", Text = under.Text, Size = UDim2.fromScale(1, 1), FontFace = under.FontFace, TextSize = under.TextSize, TextScaled = under.TextScaled, TextXAlignment = under.TextXAlignment, TextColor3 = P.paper, ZIndex = under.ZIndex + 1, Parent = under })
	local g = new("UIGradient", { Color = LIGHT, Transparency = BAND, Rotation = 18, Offset = Vector2.new(-1, 0), Parent = over })
	under:GetPropertyChangedSignal("Text"):Connect(function() over.Text = under.Text end)
	Tag.move(over, function(t)
		local at = t % EVERY / TAKES
		over.Visible = at < 1
		if at < 1 then g.Offset = Vector2.new(-1 + 2 * at, 0) end
	end)
	return under
end

function Tag.star(size, props) -- the emblem: a lime star of four points, cut from the same squares as the game's icons. It turns over each time the light passes
	local px = math.max(1, math.round(size / 9)) -- whole pixels, or the arms come out uneven
	props.Size, props.BackgroundTransparency = UDim2.fromOffset(px * 9, px * 9), 1
	local f = new("Frame", props)
	for _, d in { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } do Kit.pixels("star", px, P.void, f).Position = UDim2.new(0.5, d[1] * math.max(1, px // 2), 0.5, d[2] * math.max(1, px // 2)) end -- the ink round it
	local star, tint = Kit.pixels("star", px, P.green, f)
	star.ZIndex = 2
	Kit.pixels("star", math.max(1, px // 2), hex("EFFFD0"), f).ZIndex = 3
	Tag.move(f, function(t)
		local at = math.min(t % EVERY / 0.9, 1)
		f.Rotation = 90 * (1 - (1 - at) ^ 3)
		if at < 1 or f:GetAttribute("Lit") then f:SetAttribute("Lit", at < 1 or nil) tint(P.green:Lerp(P.paper, 0.7 * (1 - at))) end
	end)
	return f
end

function Tag.mark(label, pl) -- pl: a player, or true or false
	local on = pl == true or typeof(pl) == "Instance" and pl:GetAttribute("Owner") == true
	local old = label:FindFirstChild("OwnerMark")
	if (old ~= nil) == on then return end
	if old then old:Destroy() label.OwnerPad:Destroy() return end
	local h = math.clamp(math.round(label.TextSize * 0.8), 13, 24)
	local star = h >= 20 and 18 or 9
	local w = star + math.ceil(h * 2.35) + 12
	local left = label.TextXAlignment == Enum.TextXAlignment.Right -- at the end of the line that has no letters on it
	new("UIPadding", { Name = "OwnerPad", PaddingLeft = UDim.new(0, left and w + 6 or 0), PaddingRight = UDim.new(0, left and 0 or w + 6), Parent = label })
	local f = new("Frame", { Name = "OwnerMark", Size = UDim2.fromOffset(w, h + 2), AnchorPoint = Vector2.new(left and 0 or 1, 0.5), Position = UDim2.new(left and 0 or 1, left and -w - 6 or w + 6, 0.5, 0),
		BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = label.ZIndex + 1, Parent = label }, { S.border(P.green, 1) })
	Tag.star(star, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), ZIndex = label.ZIndex + 2, Parent = f })
	Tag.chrome({ Text = "OWNER", Size = UDim2.new(1, -star - 6, 1, 0), Position = UDim2.fromOffset(star + 5, 0), TextSize = h, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = label.ZIndex + 2, Parent = f }, 1)
end

------------------------------------------------------------------ over their heads
local W, H = 336, 62
local ROOM = Vector2.new(780, 200) -- what the billboard has to itself: the plate, its glow, and the size it comes down from
local FAR = 130 -- studs
local EDGE = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex("FFFFFF")), ColorSequenceKeypoint.new(0.3, hex("8D94A8")), ColorSequenceKeypoint.new(0.46, hex("40DDE2")), ColorSequenceKeypoint.new(0.54, hex("FF9AC8")),
	ColorSequenceKeypoint.new(0.7, hex("8D94A8")), ColorSequenceKeypoint.new(1, hex("FFFFFF")) })
local me = Players.LocalPlayer
local plates = {}

local function plate(pl)
	if plates[pl] or pl:GetAttribute("Owner") ~= true then return end
	local bb = new("BillboardGui", { Name = "OwnerPlate", Size = UDim2.fromOffset(ROOM.X, ROOM.Y), StudsOffset = Vector3.new(0, 2.6, 0), MaxDistance = FAR, LightInfluence = 0, ResetOnSpawn = false, Enabled = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = me:WaitForChild("PlayerGui") })
	plates[pl] = bb
	local f = new("Frame", { Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = -2, BackgroundTransparency = 1, Parent = bb })
	local scale = new("UIScale", { Parent = f })
	local glow = {}
	for i, out in { 10, 22 } do glow[i] = new("Frame", { Size = UDim2.new(1, out, 1, out), Position = UDim2.fromOffset(-out / 2, -out / 2), BackgroundColor3 = P.green, BorderSizePixel = 0, ZIndex = 1, Parent = f }) end
	new("Frame", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = P.dream, BorderSizePixel = 0, ZIndex = 2, Parent = f }, { S.border(P.void, 2) })
	local edge = S.border(P.paper, 4)
	local shine = new("UIGradient", { Color = EDGE, Parent = edge })
	local body = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 3, Parent = f }, { edge })
	new("Frame", { Size = UDim2.new(1, -8, 0, 2), Position = UDim2.new(0, 4, 1, -7), BackgroundColor3 = P.green, BorderSizePixel = 0, Parent = body })
	for i = 0, 1 do Tag.star(36, { AnchorPoint = Vector2.new(i, 0.5), Position = UDim2.new(i, i == 0 and 12 or -12, 0.5, -1), ZIndex = 2, Parent = body }) end
	Tag.chrome({ Text = "SUPABURB OWNER", Size = UDim2.new(1, -100, 1, -4), Position = UDim2.fromOffset(50, 0), TextSize = 36, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, Parent = body })
	local glints = {}
	for i, at in { { 0.17, 0.1 }, { 0.44, 0.98 }, { 0.71, 0.02 }, { 0.985, 0.8 }, { 0.01, 0.86 } } do -- small crosses of light along the edge, one after another
		local g = new("Frame", { Size = UDim2.fromOffset(14, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(at[1], at[2]), BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 5, Parent = f },
			{ new("Frame", { Size = UDim2.fromOffset(2, 14), Position = UDim2.fromOffset(6, -6), BackgroundColor3 = P.paper, BorderSizePixel = 0 }), new("UIScale", {}) })
		glints[i] = { g, g.UIScale }
	end
	local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 6, Parent = f })
	local hud, on, came, was = nil, nil, 0, 0
	Tag.move(bb, function(t)
		local head = pl.Character and pl.Character:FindFirstChild("Head")
		hud = hud or me.PlayerGui:FindFirstChild("HS")
		local busy = pl:GetAttribute("Run") ~= nil or pl:GetAttribute("Match") ~= nil
		local d = head and (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude or 1e9
		local show = head ~= nil and d < FAR and not (pl == me and busy) and (not hud or hud.Enabled)
		if bb.Enabled ~= show then bb.Enabled = show end
		if not show then return end
		if on ~= head then on, came, bb.Adornee = head, t, head end -- a new body: it is stamped down again
		local s = (busy and 0.6 or pl == me and 0.55 or 1) * (Kit.short() and 0.72 or math.clamp(workspace.CurrentCamera.ViewportSize.Y / 720, 1, 1.5)) * math.clamp(1 - (d - 35) / 150, 0.45, 1) -- your own is a reminder, not a wall between you and the gates
		local k = math.min((t - came) / 0.32, 1)
		local now = s * (1 + 0.45 * (1 - k) ^ 2)
		if math.abs(now - was) > 0.004 then
			was, scale.Scale = now, now
			bb.SizeOffset = Vector2.new(0, ((pl == me and 0 or 26) + (H / 2 + 8) * s) / ROOM.Y) -- your own name isn't drawn for you, so yours sits lower
		end
		local fl = math.clamp(1 - (t - came) / 0.5, 0, 1)
		flash.Visible, flash.BackgroundTransparency = fl > 0 and Settings.values.flashes ~= false, 1 - fl
		local pulse = 0.5 + 0.5 * math.sin(t * 2.2)
		glow[1].BackgroundTransparency, glow[2].BackgroundTransparency = 0.72 + 0.1 * pulse, 0.86 + 0.08 * pulse
		shine.Rotation = t * 70 % 360
		for i, g in glints do
			local x = (t / 2.6 + i * 0.37) % 1 / 0.22
			g[1].Visible = x < 1
			if x < 1 then g[2].Scale = math.max(math.sin(x * math.pi), 0.05) end
		end
	end)
end
local function meet(pl)
	pl:GetAttributeChangedSignal("Owner"):Connect(function() plate(pl) end)
	plate(pl)
end
Players.PlayerAdded:Connect(meet)
for _, pl in Players:GetPlayers() do task.spawn(meet, pl) end
Players.PlayerRemoving:Connect(function(pl) if plates[pl] then plates[pl]:Destroy() plates[pl] = nil end end)

return Tag
