--[[ The client side of the Lands (server/Adventure, server/Lands): what is only yours to see, since each player's quest is their own, and what moves.
The far lamps show lit for whoever relit them, and a frog is gone for whoever picked it up; clock hands turn, chimes ring, and the choir sings. ]]

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local Net = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Net)
local S = require(script.Parent.Style)
local Audio = require(script.Parent.Audio)

local Adventure = {}
local lit, frogs = {}, {}

local function lamps()
	for _, head in CollectionService:GetTagged("HS_FarLamp") do
		local on = lit["l" .. head:GetAttribute("Lamp")] == true
		head.Material = on and Enum.Material.Neon or Enum.Material.Glass
		head.Color = on and Color3.fromHex("4E7FD0") or Color3.fromHex("2A3450")
		local light = head:FindFirstChildOfClass("PointLight")
		if light then light.Enabled = on end
	end
end
local function pond()
	for _, f in CollectionService:GetTagged("HS_Frog") do
		local gone = frogs["f" .. f:GetAttribute("I")] == true
		for _, d in f:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "Mid" then d.LocalTransparencyModifier = gone and 1 or 0
			elseif d:IsA("ProximityPrompt") then d.Enabled = not gone end
		end
	end
end
function Adventure.profile(p)
	local a = p.Adventure or {}
	lit, frogs = a.lit or {}, a.lofaf and a.lofaf.got or {}
	lamps()
	pond()
end
CollectionService:GetInstanceAddedSignal("HS_FarLamp"):Connect(lamps)
CollectionService:GetInstanceAddedSignal("HS_Frog"):Connect(function() task.defer(pond) end)

local function song(f) -- a word over a frog in the choir, on its beat
	local bb = S.new("BillboardGui", { Name = "Song", Size = UDim2.fromScale(6, 1.6), StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0), LightInfluence = 0, MaxDistance = 70, ResetOnSpawn = false, Adornee = f.PrimaryPart, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local t = S.text({ Text = f:GetAttribute("Sings"), Size = UDim2.fromScale(1, 1), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.COMIC, TextColor3 = Color3.fromHex("C8FF9A"), Parent = bb })
	S.new("UIStroke", { Color = Color3.fromHex("0E2A14"), Thickness = 2, Parent = t })
	return bb
end
------------------------------------------------------------------ the consorts on their rounds: the server says from where, to where and since when (server/Life)
local FLAT, turned, said = Vector3.new(1, 0, 1), setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
RunService:BindToRenderStep("HS_Walkers", Enum.RenderPriority.First.Value, function(dt)
	local cam, now = workspace.CurrentCamera.CFrame.Position, workspace:GetServerTimeNow()
	for _, m in CollectionService:GetTagged("HS_Walker") do
		local root, from, to = m.PrimaryPart, m:GetAttribute("WA"), m:GetAttribute("WB")
		if not root or not from or (to - cam).Magnitude > 300 then continue end
		local dur, gap = m:GetAttribute("WD"), (to - from) * FLAT
		local k = dur > 0 and math.clamp((now - m:GetAttribute("W0")) / dur, 0, 1) or 1
		local dir = k < 1 and gap.Magnitude > 0.05 and gap.Unit or m:GetAttribute("WF") or root.CFrame.LookVector
		local yaw = math.atan2(-dir.X, -dir.Z)
		local was = turned[m] or yaw
		was += ((yaw - was + math.pi) % (math.pi * 2) - math.pi) * (1 - math.exp(-dt * 9)) -- the short way round
		turned[m] = was
		root.CFrame = CFrame.new(from:Lerp(to, k) + Vector3.new(0, root.Size.Y / 2, 0)) * CFrame.Angles(0, was, 0)
	end
end)
local function mutter(d) -- a few words over somebody's head, for whoever is close enough to hear
	local root = d.model and d.model.PrimaryPart
	if not root or (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 70 then return end
	if said[d.model] then said[d.model]:Destroy() end
	local bb = S.new("BillboardGui", { Name = "Mutter", Size = UDim2.fromOffset(230, 70), StudsOffsetWorldSpace = Vector3.new(0, root.Size.Y / 2 + 1.7, 0), LightInfluence = 0, MaxDistance = 60, ResetOnSpawn = false, Adornee = root, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") }, {
		S.new("Frame", { Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), BackgroundColor3 = S.C.white, BorderSizePixel = 0 }, {
			S.border(S.C.ink, 2), S.new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }),
			S.new("UISizeConstraint", { MaxSize = Vector2.new(222, 66) }),
			S.text({ Text = d.text, Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 14, TextColor3 = S.C.ink }) }) })
	said[d.model] = bb
	Debris:AddItem(bb, math.clamp(1.6 + #d.text * 0.055, 2.4, 5.5))
end

local songs = {}
RunService.RenderStepped:Connect(function()
	local cam, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for _, hand in CollectionService:GetTagged("HS_Hand") do
		if (hand.Position - cam).Magnitude < 260 then
			local turn = workspace:GetServerTimeNow() / hand:GetAttribute("Period") % 1
			hand.CFrame = hand:GetAttribute("At") * CFrame.Angles(0, 0, turn * math.pi * 2) * CFrame.new(0, 1.6, 0)
		end
	end
	for _, f in CollectionService:GetTagged("HS_Singer") do
		if not f.PrimaryPart then continue end
		local near = (f.PrimaryPart.Position - cam).Magnitude < 70
		if near and not songs[f] then songs[f] = song(f) end
		if songs[f] then songs[f].Enabled = near and (t * 1.6 - f:GetAttribute("Beat") * 0.5) % 3 < 0.9 end
	end
end)

Net.FX.OnClientEvent:Connect(function(kind, d) -- a chime, or a clock that has been put right
	if kind == "mutter" then mutter(d) return end
	if kind ~= "chime" or not d.part or not d.part:IsDescendantOf(workspace) then return end
	local cam = workspace.CurrentCamera.CFrame.Position
	if (d.part.Position - cam).Magnitude > 160 then return end
	Audio.play("ping", 0.6)
	local ring = S.new("Part", { Shape = Enum.PartType.Ball, Size = Vector3.one * 2, CFrame = d.part.CFrame, Color = d.part.Color, Material = Enum.Material.ForceField, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Parent = workspace })
	TweenService:Create(ring, TweenInfo.new(0.8), { Size = Vector3.one * 16, Transparency = 1 }):Play()
	Debris:AddItem(ring, 0.9)
end)

return Adventure
