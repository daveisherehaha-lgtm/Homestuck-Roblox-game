--[[ Where a blow goes, and the locked camera.

Aim.at(kind, point) gives the way an attack is sent. `point` is where on the screen a finger or a free cursor is.
- A foe under the finger or the cursor is who it goes for, a rival in a strife too.
- Otherwise underlings help a little: with a mouse or a controller the nearest one close to the middle of the view, on a touch screen the nearest one
  round the player. Rivals never do: they have to be looked at, or tapped.
Aim.toggle() locks the camera behind the player's shoulder, as Roblox's own Shift Lock does. That one can't be used: it is a setting of the
player's, it has a key of its own, and phones don't get it. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local S = require(script.Parent.Style)

local player = Players.LocalPlayer
local Aim = { locked = false }
local FLAT = Vector3.new(1, 0, 1)
local NEAR, FAR = 22, 90 -- studs: how far help goes, and how far away somebody can be picked by hand

local function touch() return UserInputService.PreferredInput == Enum.PreferredInput.Touch end
Aim.touch = touch

local function foes() -- { root, rival }
	local out = {}
	local folder = workspace:FindFirstChild("Enemies")
	for _, m in folder and folder:GetChildren() or {} do
		local hum, root = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 and not m:GetAttribute("Hid") and (m:GetAttribute("AllyT") or 0) < workspace:GetServerTimeNow() then table.insert(out, { root = root, rival = false }) end
	end
	local match = player:GetAttribute("Match")
	for _, pl in match and Players:GetPlayers() or {} do
		local char = pl.Character
		local root, hum = char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
		if pl ~= player and pl:GetAttribute("Match") == match and pl:GetAttribute("Team") ~= player:GetAttribute("Team") and root and hum and hum.Health > 0 then
			table.insert(out, { root = root, rival = true })
		end
	end
	return out
end

local function under(list, from, point) -- who is under that point of the screen
	local cam = workspace.CurrentCamera
	local best, at = 1, nil
	for _, f in list do
		local pos = f.root.Position
		if (pos - from).Magnitude > FAR then continue end
		local p = cam:WorldToViewportPoint(pos)
		if p.Z <= 0 then continue end
		local tall = math.max(f.root.Size.Y * 1.6, 4) / p.Z / (2 * math.tan(math.rad(cam.FieldOfView / 2))) * cam.ViewportSize.Y
		local off = (Vector2.new(p.X, p.Y) - point) / Vector2.new(math.max(tall * 0.55, touch() and 46 or 20), math.max(tall * 0.75, touch() and 56 or 26))
		if off.Magnitude < best then best, at = off.Magnitude, f end
	end
	return at
end

local function toward(from, to)
	local d = (to - from) * FLAT
	return d.Magnitude > 0.5 and d.Unit or nil
end

function Aim.at(kind, point)
	local cam = workspace.CurrentCamera
	local look = cam.CFrame.LookVector * FLAT
	look = look.Magnitude > 0.05 and look.Unit or cam.CFrame.UpVector * FLAT -- straight down: up the screen is ahead
	look = look.Magnitude > 0.05 and look.Unit or Vector3.zAxis
	local char = player.Character
	local root, hum = char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return look end
	local from, list = root.Position, foes()
	if point then
		local f = under(list, from, point)
		if f then return toward(from, f.root.Position) or look end
	end
	local swing, finger = kind == "light" or kind == "heavy", touch()
	-- how far off the way they are looking somebody may be. Abilities on keys go where they are pointed, give or take: some of them are the way out
	local cone = finger and (swing and -1 or 0) or swing and 0.6 or 0.85
	local ahead = finger and swing and hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection.Unit or look
	local best, at = math.huge, nil
	for _, f in list do
		if f.rival then continue end
		local way = toward(from, f.root.Position)
		local far = (f.root.Position - from).Magnitude - f.root.Size.X / 2
		if not way or far > NEAR or math.abs(f.root.Position.Y - from.Y) > 14 then continue end
		local straight = way:Dot(ahead)
		if straight < cone then continue end
		local score = far + (1 - straight) * (finger and 6 or 14)
		if score < best then best, at = score, way end
	end
	if at then return at end
	if finger and swing and not Aim.locked then
		if point then -- the ground they tapped
			local ray = cam:ViewportPointToRay(point.X, point.Y)
			local t = (from.Y - 2.5 - ray.Origin.Y) / ray.Direction.Y
			local way = t > 0 and t < 400 and toward(from, ray.Origin + ray.Direction * t)
			if way then return way end
		end
		return hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection.Unit or root.CFrame.LookVector
	end
	return look
end

------------------------------------------------------------------ fingers: a tap hits, holding still is a heavy, dragging turns the camera as ever
local SLIP, HOLD = 16, 0.35
function Aim.fingers(tap, hold)
	local down = {}
	local function moved(i) local d = down[i] return d and (Vector2.new(i.Position.X, i.Position.Y) - d.at).Magnitude > SLIP end
	local function spot(at) return at + GuiService:GetGuiInset() end -- a touch is measured from under the top bar, the camera from the corner
	UserInputService.InputBegan:Connect(function(i, gp)
		if gp or i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = { at = Vector2.new(i.Position.X, i.Position.Y), t = os.clock() }
		down[i] = d
		task.delay(HOLD, function()
			if down[i] ~= d or moved(i) then return end
			down[i] = nil
			hold(spot(d.at))
		end)
	end)
	UserInputService.InputChanged:Connect(function(i) if moved(i) then down[i] = nil end end)
	UserInputService.InputEnded:Connect(function(i)
		local d = down[i]
		if not d then return end
		down[i] = nil
		if i.UserInputState ~= Enum.UserInputState.Cancel then tap(spot(d.at)) end
	end)
end

------------------------------------------------------------------ the locked camera
local SIDE = 1.9
local gui = S.new("ScreenGui", { Name = "HS_Lock", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2, Enabled = false, Parent = player:WaitForChild("PlayerGui") })
for _, d in { { 0, -11, 3, 9 }, { 0, 11, 3, 9 }, { -11, 0, 9, 3 }, { 11, 0, 9, 3 } } do -- four strokes round the middle
	S.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, d[1], 0.5, d[2]), Size = UDim2.fromOffset(d[3], d[4]), BackgroundColor3 = S.P.paper, BorderSizePixel = 0, Parent = gui },
		{ S.border(S.P.void, 2) })
end
local listeners, game_ = {}, UserSettings():GetService("UserGameSettings")
local holding = false
function Aim.onLock(fn) table.insert(listeners, fn) end
local function let() -- hand it back
	if not holding then return end
	holding, gui.Enabled = false, false
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	game_.RotationType = Enum.RotationType.MovementRelative
end
function Aim.toggle(on)
	if on == nil then on = not Aim.locked end
	Aim.locked = on
	if not on then let() end
	for _, fn in listeners do task.spawn(fn, on) end
end
Aim.free = function() return false end -- Main says when the mouse is wanted for something else
RunService:BindToRenderStep("HS_Lock", Enum.RenderPriority.Camera.Value + 1, function()
	if not Aim.locked then return end
	local cam = workspace.CurrentCamera
	local char = player.Character
	local hum, head = char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("Head")
	if not hum or hum.Health <= 0 or hum.SeatPart or cam.CameraType ~= Enum.CameraType.Custom or cam.CameraSubject ~= hum or Aim.free() then let() return end
	holding, gui.Enabled = true, true
	if not touch() then UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end
	game_.RotationType = Enum.RotationType.CameraRelative -- the camera scripts set both afresh every frame, just before this
	if head and (cam.CFrame.Position - head.Position).Magnitude > 3 then cam.CFrame *= CFrame.new(SIDE, 0, 0) end
end)

return Aim
