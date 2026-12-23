--[[ The moment a character becomes yours: a full comic page. First a black cut-out on their colour, then the ink goes on:
your avatar as them, their name, what they can do. Shown only after the server has confirmed the purchase. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local Strife = require(script.Parent.Strife)
local Settings = require(script.Parent.Settings)
local Poses = require(script.Parent.Poses)

local P, new, text, tween, hex = S.P, S.new, S.text, S.tween, S.hex
local CENTER = Enum.TextXAlignment.Center
local W, H = 1100, 620 -- the page is laid out at this size and scaled to the screen

local gui = new("ScreenGui", { Name = "HSUnlock", ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 45, ResetOnSpawn = false, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
local showing -- the connection animating the open page

-- request: UI.request. onBe(id, form): the player wants to be them right now.
return function(request, id, form, onBe)
	local c = Characters.list[id]
	local ok, m
	for _ = 1, 5 do -- right after a purchase the server's request limit can refuse this, so ask again
		ok, m = request("preview", id, form) -- their outfit on this player's own avatar
		if ok and m then break end
		task.wait(0.3)
	end
	if showing then showing:Disconnect() end
	gui:ClearAllChildren()
	local color, god = hex(c.color), form == "GT"
	local bright = color:Lerp(Color3.new(1, 1, 1), 0.25)
	local back = new("TextButton", { Text = "", AutoButtonColor = false, Modal = true, Size = UDim2.fromScale(1, 1), BackgroundColor3 = color:Lerp(P.void, 0.45), BorderSizePixel = 0, ClipsDescendants = true, Parent = gui })

	local rays = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.3, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, Parent = back })
	for i = 0, 7 do -- each bar crosses the centre, so eight make sixteen rays
		new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(3600, 90), Rotation = i * 22.5, BackgroundColor3 = color, BackgroundTransparency = 0.35, BorderSizePixel = 0, Parent = rays })
	end
	local board, small = {}, Kit.short() -- a phone: bigger letters, and only one row of each board
	for s = 0, 1 do -- a running board along the top and the bottom of the page
		board[s] = new("Frame", { AnchorPoint = Vector2.new(0.5, s), Position = UDim2.fromScale(0.5, s), Size = UDim2.new(1, 160, 0, 48), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 4, Parent = back })
		for x = 0, 119 do
			new("Frame", { Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(x * 24, x % 2 * 24), BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 4, Parent = board[s] })
		end
	end

	local page = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, small and -10 or 0), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, ZIndex = 5, Parent = back })
	local vp = workspace.CurrentCamera.ViewportSize
	new("UIScale", { Scale = small and math.min((vp.X - 20) / W, (vp.Y - 48) / 500) or math.clamp(math.min(vp.X / W, (vp.Y - 60) / H), 0.3, 1.5), Parent = page })
	local view = new("ViewportFrame", { Size = UDim2.fromOffset(560, 640), Position = UDim2.fromOffset(10, -10), BackgroundTransparency = 1, ImageColor3 = Color3.new(), Ambient = Color3.fromRGB(170, 170, 180), LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-0.5, -1, 0.8), ZIndex = 6, Parent = page })
	view.CurrentCamera = new("Camera", { FieldOfView = 32, CFrame = CFrame.lookAt(Vector3.new(0, 0.4, -12.6), Vector3.new(0, 0.1, 0)), Parent = view })
	local model, motors = ok and m and m:Clone(), {}
	if model then
		model:PivotTo(CFrame.new())
		model.Parent = new("WorldModel", { Parent = view })
		local hand = model:FindFirstChild("RightHand")
		if hand then B.weapon(c.weapon, hex(c.weaponColor), hand, c.model) end
		for joint, partName in Poses.JOINTS do
			local part = model:FindFirstChild(partName)
			motors[joint] = part and part:FindFirstChild(joint)
		end
	end

	local right = new("Frame", { Size = UDim2.fromOffset(540, H), Position = UDim2.fromOffset(1300, 0), BackgroundTransparency = 1, ZIndex = 6, Parent = page })
	local tag = text({ Text = god and "GOD TIER" or "NEW PLAYER HAS JOINED THE SESSION", Size = UDim2.fromOffset(god and 170 or 430, 36), Position = UDim2.fromOffset(0, 92), Rotation = -2, TextXAlignment = CENTER, FontFace = S.COMIC, TextSize = 26, TextColor3 = P.void,
		BackgroundTransparency = 0, BackgroundColor3 = god and P.gold or P.green, ZIndex = 8, Parent = right }, {})
	S.border(P.void, 4).Parent = tag
	local name = text({ Text = c.name:upper(), Size = UDim2.fromOffset(530, 92), Position = UDim2.fromOffset(0, 136), FontFace = S.COMIC, TextScaled = true, TextColor3 = P.paper, ZIndex = 7, Parent = right })
	new("UIStroke", { Color = P.void, Thickness = 7, Parent = name })
	text({ Text = (c.classpect .. "  //  " .. c.specibus):upper(), Size = UDim2.fromOffset(530, 26), Position = UDim2.fromOffset(4, 230), FontFace = S.COMIC, TextSize = 24, TextColor3 = bright:Lerp(Color3.new(1, 1, 1), 0.5), TextStrokeTransparency = 0, TextStrokeColor3 = P.void, ZIndex = 7, Parent = right })
	for i, a in c.forms[form].abilities do
		local card = new("Frame", { Size = UDim2.fromOffset(500, 64), Position = UDim2.fromOffset(i % 2 * 16, 272 + (i - 1) * 74), Rotation = i % 2 == 0 and 0.8 or -0.8, BackgroundColor3 = P.paper, BorderSizePixel = 0, ZIndex = 7, Parent = right }, { S.border(P.void, 4) })
		local box = new("Frame", { Size = UDim2.new(0, 64, 1, 0), BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 8, Parent = card })
		local icon = Kit.pixels(a.kind, 5, a.ult and P.gold or P.green, box)
		icon.ZIndex = 9
		for _, f in icon:GetChildren() do f.ZIndex = 9 end
		text({ Text = a.name:upper(), Size = UDim2.new(1, -84, 0, 26), Position = UDim2.fromOffset(76, 4), FontFace = S.COMIC, TextSize = 24, ZIndex = 8, Parent = card })
		text({ Text = a.desc, Size = UDim2.new(1, -84, 0, 30), Position = UDim2.fromOffset(76, 31), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = S.C.frame, ZIndex = 8, Parent = card })
	end

	local closed = false
	local function close()
		if closed then return end
		closed = true
		GuiService.SelectedObject = nil
		Kit.bars(gui, 0.1, 5)
		task.wait(0.08)
		if back.Parent then back:Destroy() gui.Enabled = false end
		if showing then showing:Disconnect() showing = nil end
	end
	local be = S.button({ Text = "BE " .. c.name:match("^(%S+)"):upper(), Size = UDim2.fromOffset(300, 54), Position = UDim2.fromOffset(0, 510), TextSize = 30, ZIndex = 8, SelectionImageObject = Kit.ring }, function() close() onBe(id, form) end, "command")
	be.Parent = right
	local later = S.button({ Text = "LATER", Size = UDim2.fromOffset(170, 54), Position = UDim2.fromOffset(318, 510), TextSize = 24, FontFace = S.COMIC, ZIndex = 8, SelectionImageObject = Kit.ring }, close)
	later.Parent = right
	Kit.legible(right, 1.35)

	local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.paper, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20, Parent = back })
	local t0, inked = os.clock(), false
	local pose = Poses.get(god and "fly_" .. id or "show_" .. c.idle) or {}
	showing = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		rays.Rotation = t * 9
		for s = 0, 1 do board[s].Position = UDim2.new(0.5, (s == 0 and 1 or -1) * (t * 40 % 48), s, small and (s * 2 - 1) * 24 or 0) end
		if model then
			model:PivotTo(CFrame.new(0, god and math.sin(t * 1.6) * 0.18 + 0.2 or 0, 0) * CFrame.Angles(0, math.sin(t * 0.7) * 0.35 + (inked and 0 or 0.6), 0))
			local idle = Poses.idle(c.idle, t)
			for joint, motor in motors do motor.Transform = (idle[joint] or CFrame.identity) * (pose[joint] or CFrame.identity) end
		end
		if not inked and t > 0.9 then
			inked = true
			view.ImageColor3 = Color3.new(1, 1, 1)
			if Settings.values.flashes then
				flash.BackgroundTransparency = 0.1
				tween(flash, 0.4, { BackgroundTransparency = 1 })
			end
			tween(right, 0.5, { Position = UDim2.fromOffset(550, 0) }, Enum.EasingStyle.Back)
			Strife.sound("thunder", 0.5, 1.2)
			Strife.voice(c.classpect:match(" of (%a+)$"), "cast", 0.6)
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = be end
		end
	end)
	gui.Enabled = true
	Audio.play("windup", 0.9)
end
