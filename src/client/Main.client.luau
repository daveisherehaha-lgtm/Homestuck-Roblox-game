-- Client entry point: input (PC, gamepad and touch via ContextActionService), flight, land ambience, chat colours.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local TextChatService = game:GetService("TextChatService")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local B = require(Shared.Builders)

local UI = require(script.Parent.UI)
local FX = require(script.Parent.FX)
local Comps = require(script.Parent.CompanionsClient)
require(script.Parent.Pester) -- unprompted Pesterchum chatter
require(script.Parent.Files) -- character files, and the echoes on a floor
require(script.Parent.Bonds) -- who is what to whom, the secrets, and the people in the Dream Bubbles
require(script.Parent.Reverie) -- the memories you can dream again
require(script.Parent.Album) -- captchalogue cards, trinkets and the alchemiter
require(script.Parent.Shop) -- what is sold, and the grist shop behind the grist bar
require(script.Parent.Trollian) -- parties, boards, the week, badges and the card others see
require(script.Parent.Wardrobe) -- skins: the window, and with it what drifts round whoever has one on
require(script.Parent.Profile) -- the profile: what somebody shows of themselves
local Stickers = require(script.Parent.Stickers) -- the collection, the four to hand and the ones that pop up
require(script.Parent.Mastery) -- everybody's mastery: the window, a new level, and the end of it
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) -- it lay over the grist, the goals and the boons, and took the clicks meant for a window's right-hand buttons. The Esc menu still lists everybody
task.spawn(function() -- Roblox's own green health bar came up over the grist whenever you were hurt; ours is at the bottom left. Its backpack would answer the number keys
	for _, kind in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack } do
		while not pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(kind, false) end) do task.wait(0.5) end
	end
end)
local Poses = require(script.Parent.Poses)
local Aim = require(script.Parent.Aim) -- who a blow goes for, taps on the screen, and the locked camera
local Audio = require(script.Parent.Audio)
local Prefs = require(Shared.Prefs)
local Settings = require(script.Parent.Settings)
local MenuWorld = require(script.Parent.MenuWorld)
local Menu = require(script.Parent.Menu)
local Arena = require(script.Parent.Arena)
local AdventureClient = require(script.Parent.Adventure)
require(script.Parent.Owner) -- the owners' dashboard. Nobody else ever sees any of it
require(script.Parent.OwnerNews) -- what they say to everybody, and that one has come
require(script.Parent.Pad) -- a controller in the windows
local Spectate = require(script.Parent.Spectate) -- watching a strife (server/Pvp)
require(script.Parent.Duel) -- and being in one
task.spawn(require, script.Parent.Hangout) -- the lobby's records, piano, horns and Echeladder; it waits for the server to build them
require(script.Parent.Gallery) -- the Trophy Hall's exhibits
require(script.Parent.Archive) -- the ancestors in theirs
require(script.Parent.Ascents) -- the God Tier trials
require(script.Parent.Lairs) -- the Denizens, in their chambers
require(script.Parent.Far) -- what is too far off to see isn't drawn

local player = Players.LocalPlayer
local V = Vector3.new
FX.ui, FX.comps, FX.poses = UI, Comps, Poses
UI.showcase = function() FX.handle("showcase", {}) end

local function parts()
	local char = player.Character
	return char, char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

function FX.impulse(dir, speed, dur)
	local _, root = parts()
	local att = root and root:FindFirstChild("RootAttachment")
	if not att then return end
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0, lv.RelativeTo = att, Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.PrimaryTangentAxis, lv.SecondaryTangentAxis = Vector3.xAxis, Vector3.zAxis
	lv.PlaneVelocity = Vector2.new(dir.X * speed, dir.Z * speed)
	lv.MaxForce = 1e7 -- stronger than setFly's hold, or a dash in the air goes nowhere
	lv.Parent = root
	Debris:AddItem(lv, dur)
end

------------------------------------------------------------------ combat input
function Comps.busy() return UI.menuOpen or player:GetAttribute("Transforming") ~= nil end
local function blocked() return UI.menuOpen or FX.inCinematic() or player:GetAttribute("Transforming") end
local function act(kind, extra, point) -- point: where on the screen it was asked for (client/Aim)
	if blocked() then return end
	if not point and not Aim.locked and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
		point = UserInputService:GetMouseLocation()
	end
	Net.Action:FireServer(kind, Aim.at(kind, point), extra)
end

local holdStart, heavyFired, lastDodge = nil, false, 0
local S, P = Enum.ContextActionResult.Sink, Enum.ContextActionResult.Pass
local Begin, End = Enum.UserInputState.Begin, Enum.UserInputState.End

local binds = {}
local function bind(action, name, title, fn) binds[action] = { name = name, title = title, fn = fn } end -- which key is Settings' business; no title, no touch button
-- Touch buttons curl round Jump, measured from the bottom right corner. Roblox's own spots put one under Jump and one off a phone's screen.
local SPOTS = { HS_Light = { -151, -60 }, HS_Heavy = { -143, -116 }, HS_Dodge = { -98, -158 }, HS_Block = { -50, -158 }, HS_Fly = { -204, -60 }, HS_Lock = { -196, -112 } }
local function placeButtons()
	local vp = workspace.CurrentCamera.ViewportSize
	local k = math.min(vp.X, vp.Y) <= 500 and 1 or 120 / 70 -- Jump is this much bigger on tablets
	for name, at in SPOTS do
		local b = ContextActionService:GetButton(name) -- nil without a touch screen
		local screen = b and b:FindFirstAncestorWhichIsA("ScreenGui")
		if screen then
			local corner, origin = screen.AbsolutePosition + screen.AbsoluteSize, b.Parent.AbsolutePosition
			ContextActionService:SetPosition(name, UDim2.fromOffset(corner.X + at[1] * k - origin.X, corner.Y + at[2] * k - origin.Y))
		end
	end
end
local function applyKeys() -- after the binds below, and again whenever the player changes a key
	for _, a in Prefs.actions do
		local b, key = binds[a[1]], Settings.keys[a[1]]
		if b.key ~= key then
			b.key = key
			ContextActionService:UnbindAction(b.name)
			ContextActionService:BindAction(b.name, b.fn, b.title ~= nil, Prefs.key(key), Enum.KeyCode[a[4]])
			if b.title then ContextActionService:SetTitle(b.name, b.title) end
		end
	end
	task.defer(placeButtons)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() task.defer(placeButtons) end)

if game:GetService("RunService"):IsStudio() then -- testing shortcuts; the server refuses them outside Studio
	ContextActionService:BindAction("HS_Dev", function(_, state, input)
		if state == Begin then task.spawn(Net.Request.InvokeServer, Net.Request, "dev", input.KeyCode == Enum.KeyCode.RightBracket and "grant" or "boss") end
		return P
	end, false, Enum.KeyCode.RightBracket, Enum.KeyCode.LeftBracket) -- Studio keeps the F-keys for itself
end

bind("light", "HS_Light", "Hit", function(_, state)
	if state == Begin then
		if blocked() then return P end
		act("light")
		holdStart, heavyFired = os.clock(), false
	elseif state == End then
		holdStart = nil
	end
	return P
end)

bind("heavy", "HS_Heavy", "Heavy", function(_, state)
	if state == Begin then act("heavy") end
	return S
end)

bind("dodge", "HS_Dodge", "Dodge", function(_, state)
	if state ~= Begin or blocked() or os.clock() - lastDodge < 1.1 then return S end
	local _, root, hum = parts()
	if not root then return S end
	lastDodge = os.clock()
	local dir = hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection or -root.CFrame.LookVector
	FX.impulse(dir, 75, 0.18)
	act("dodge")
	return S
end)

bind("block", "HS_Block", "Block", function(_, state)
	if state == Begin then act("block", true) elseif state == End then Net.Action:FireServer("block", nil, false) end
	return S
end)

bind("sticker", "HS_Sticker", nil, function(_, state) -- touch has a button of its own over the abilities (client/Stickers)
	if state == Begin and not blocked() then Stickers.toggle() end
	return P
end)
Stickers.blocked = blocked

function UI.ability(i) act("ability", i) end -- the HUD's ability panels call this on touch
for i = 1, 3 do
	bind("ability" .. i, "HS_Ability" .. i, nil, function(_, state)
		if state == Begin then UI.ability(i) end
		return S
	end)
end

for i, key in { { Enum.KeyCode.One, Enum.KeyCode.DPadLeft }, { Enum.KeyCode.Two, Enum.KeyCode.DPadDown }, { Enum.KeyCode.Three, Enum.KeyCode.DPadRight }, { Enum.KeyCode.Four, Enum.KeyCode.DPadUp } } do
	ContextActionService:BindAction("HS_Boon" .. i, function(_, state) -- touch players tap the cards
		if state == Begin and not blocked() then UI.pickBoon(i) end
		return P
	end, false, table.unpack(key))
end

Aim.free = blocked
local lockAt = 0
bind("lock", "HS_Lock", "Lock", function(_, state, input)
	if input.KeyCode == Enum.KeyCode.ButtonR3 then -- held down, it is the owners' (client/Owner)
		if state == Begin then lockAt = os.clock() elseif state == End and os.clock() - lockAt < 0.4 and not blocked() then Aim.toggle() end
	elseif state == Begin and not blocked() then Aim.toggle() end
	return P
end)
Aim.onLock(function(on)
	Audio.play(on and "select" or "hover", 0.5)
	ContextActionService:SetTitle("HS_Lock", on and "Free" or "Lock")
end)
Aim.fingers(function(at) act("light", nil, at) end, function(at) act("heavy", nil, at) end)

------------------------------------------------------------------ God Tier flight
local flyLV
local FLY_TOP = 11 -- in a strife (its ground is at 0): a swing reaches 10 up
local function canFly()
	local char = player.Character
	local f = char and Characters.form(char:GetAttribute("CharId"), char:GetAttribute("Form"))
	return f and f.flight or player:GetAttribute("Dreamself") -- everybody's dreamself flies (server/Reverie)
end
local function setFly(on)
	local char, root = parts()
	if flyLV then flyLV:Destroy() flyLV = nil end
	if char then char:SetAttribute("Flying", on or nil) end
	if not on or not root then return end
	flyLV = Instance.new("LinearVelocity")
	flyLV.Attachment0, flyLV.RelativeTo = root:FindFirstChild("RootAttachment"), Enum.ActuatorRelativeTo.World
	flyLV.MaxForce = 1e6
	flyLV.Parent = root
end
bind("fly", "HS_Fly", "Fly", function(_, state, input)
	if input.KeyCode == Enum.KeyCode.DPadUp and (UI.dealt() or not canFly()) then return P end -- it is also the reroll, and the first steps
	if state == Begin and canFly() and not blocked() then setFly(flyLV == nil) end
	return S
end)
Settings.onChange(applyKeys)
player:GetAttributeChangedSignal("Dreamself"):Connect(function() setFly(player:GetAttribute("Dreamself") == true) end)

local flyB
RunService.RenderStepped:Connect(function()
	flyB = flyB and flyB.Parent and flyB or ContextActionService:GetButton("HS_Fly")
	if flyB then flyB.Visible = canFly() == true end -- only for those who can
	if holdStart and not heavyFired and os.clock() - holdStart > 0.4 then
		heavyFired = true
		act("heavy")
	end
	local char, root = parts()
	if root and root.Position.Y < -60 and not player:GetAttribute("Run") and not player:GetAttribute("Match") then -- the lobby rail is knee-high: a dash can clear it
		root.AssemblyLinearVelocity = Vector3.zero
		char:PivotTo(CFrame.new(player:GetAttribute("Safe") or Content.LOBBY_SPAWN)) -- below the secret ledge (y -40), so it still catches whoever finds it
	end
	if flyLV then
		local _, root, hum = parts()
		if not root or not hum or hum.Health <= 0 or not canFly() then setFly(false) return end
		local up = (UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump
			or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA)) and 1
			or (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and -1 or 0)
		if player:GetAttribute("Match") then -- in a strife no one flies out of reach, or away
			flyLV.VectorVelocity = hum.MoveDirection * 24 + V(0, math.clamp((FLY_TOP - root.Position.Y) * 4, -32, up * 32), 0)
			return
		end
		if player:GetAttribute("Dreamself") then -- where you look is where you go, so a thumbstick is enough; let go and you sink a little
			local look = workspace.CurrentCamera.CFrame.LookVector
			local ahead = hum.MoveDirection:Dot((look * V(1, 0, 1)).Unit)
			flyLV.VectorVelocity = hum.MoveDirection * 40 * (1 - math.abs(look.Y) * 0.5) + V(0, up ~= 0 and up * 32 or ahead * (look.Y + 0.25) * 52 - (hum.MoveDirection.Magnitude < 0.1 and 4 or 0), 0)
			return
		end
		flyLV.VectorVelocity = hum.MoveDirection * 48 + V(0, up * 32, 0)
	end
end)

------------------------------------------------------------------ land ambience
local skyPart, skyFor -- the emitter that follows the camera, and the floor it was made for
-- What drifts through the air: { rate, lifetime, speed, size, colour, direction, glow, streaks }
local WEATHER = {
	lobby = { 22, 9, 2, 0.28, "C9B3FF", "Top", 0.9 },
	lowas = { 90, 2.2, 34, 0.14, "CFE2FF", "Right", 0.5, true },
	lohac = { 70, 5, 8, 0.26, "FF8A3C", "Top", 1 },
	lofaf = { 160, 7, 9, 0.24, "FFFFFF", "Bottom", 0.3 },
	lolar = { 500, 0.8, 80, 0.12, "BEC8E6", "Bottom", 0.2, true },
	prospit = { 45, 8, 3, 0.26, "FFE08A", "Top", 0.9 },
	derse = { 45, 8, 3, 0.26, "B07AFF", "Top", 0.9 },
	dreambubble = { 50, 8, 3, 0.55, "FFD6F2", "Top", 0.6 },
	johnhouse = { 24, 9, 4, 0.5, "D4D8E4", "Right", 0.1 }, -- fog drifting off the edge
	rosehouse = { 500, 0.8, 90, 0.12, "C8CCD8", "Bottom", 0.15, true }, -- it's pouring
	daveapt = { 60, 5, 10, 0.24, "FF8A3C", "Top", 1 }, -- embers up from the lava
	jadehouse = { 10, 9, 2, 0.3, "FFFFFF", "Top", 0.2 }, -- pollen and seeds on the breeze
	janehouse = { 6, 8, 6, 0.5, "E8862A", "Right", 0.1 }, -- leaves on the wind
	jakeisland = { 14, 8, 2, 0.25, "E8FFB0", "Top", 0.3 }, -- pollen in the jungle air
	roxyhouse = { 16, 9, 3, 0.3, "FFF0C0", "Top", 0.3 }, -- dust in the yellow light
	dirkapt = { 40, 3, 30, 0.12, "E8FFFF", "Right", 0.2, true }, -- spray off the sea
	dirkroom = { 3, 10, 1, 0.2, "FFFFFF", "Top", 0.2 }, -- dust in the light from the window
	locah = { 30, 10, 1.5, 0.3, "D8D8DC", "Top", 0.3 }, -- grey dust, drifting up in the helium
	lomax = { 20, 7, 2, 0.25, "C8E0FF", "Top", 0.8 }, -- xenon sparks
	lotak = { 30, 2.2, 34, 0.12, "B0FFC8", "Right", 0.4, true }, -- the storm wind through the spires
	karkathive = { 6, 9, 1.5, 0.25, "FFB070", "Top", 0.3 }, -- Alternian night: motes in the air
	aradiahive = { 10, 9, 1, 0.25, "C8FFE0", "Top", 0.4 },
	tavroshive = { 8, 9, 1.5, 0.25, "E0FFC0", "Top", 0.3 },
	solluxhive = { 18, 6, 4, 0.3, "FFD800", "Top", 0.6 }, -- bees
	nepetahive = { 8, 6, 2, 0.3, "FF9A40", "Top", 0.6 }, -- sparks off the torches
	kanayahive = { 8, 9, 1, 0.25, "A6FF45", "Top", 0.5 },
	terezihive = { 10, 10, 1, 0.3, "FFFFA0", "Top", 0.6 }, -- fireflies, as in the panels
	vriskahive = { 10, 7, 3, 0.25, "FF8A60", "Top", 0.4 },
	equiushive = { 6, 8, 2, 0.25, "C0C8FF", "Top", 0.3 },
	gamzeehive = { 8, 8, 2, 0.25, "E0A0FF", "Top", 0.4 },
	eridanhive = { 60, 2.5, 30, 0.15, "C8D8FF", "Right", 0.2, true }, -- the storm, driving in off the sea
	feferihive = { 20, 10, 3, 0.35, "C8FFFF", "Top", 0.5 }, -- bubbles
	lopah = { 12, 8, 1.5, 0.3, "C04050", "Top", 0.3 }, -- haze
	loqam = { 14, 9, 1, 0.25, "D8F0FF", "Top", 0.6 }, -- glints off the quartz
	losaz = { 60, 3, 30, 0.12, "F0C890", "Right", 0.2, true }, -- the zephyr, carrying sand
	lobaf = { 20, 5, 6, 0.3, "FF7A1A", "Top", 0.7 }, -- embers
	lolcat = { 12, 8, 1.5, 0.25, "FFFFFF", "Top", 0.3 }, -- sugar dust
	lotaf = { 14, 8, 2, 0.3, "A0FFE0", "Top", 0.7 }, -- sparks of thought
	lomat = { 8, 9, 1, 0.25, "FFE0A0", "Top", 0.4 },
	locas = { 10, 6, 6, 0.15, "A0F0FF", "Bottom", 0.5 }, -- drips
	lotam = { 12, 7, 3, 0.3, "FFA040", "Top", 0.6 }, -- confetti
	lodag = { 16, 9, 1.5, 0.3, "E0F8FF", "Top", 0.5 }, -- dew
	veil = { 8, 12, 0.8, 0.25, "B0B0B4", "Top", 0.2 }, -- meteor dust, hanging
	battlefield = { 35, 8, 4, 0.2, "FFFFFF", "Top", 0.5 },
	dreams = { 40, 10, 2, 0.4, "C8FFE0", "Top", 0.8 },
	rooftop = { 60, 2, 40, 0.1, "FFD2A0", "Right", 0.3, true }, -- server/Training: wind across the roof
	roof = { 60, 2, 40, 0.1, "FFD2A0", "Right", 0.3, true },
	mesa = { 50, 6, 10, 0.24, "FF6A2A", "Top", 1 }, -- embers up from the lava
}
local function lowGravity(on)
	local _, root = parts()
	if not root then return end
	local old = root:FindFirstChild("HS_LowGrav")
	if old then old:Destroy() end
	if not on then return end
	local vf = Instance.new("VectorForce")
	vf.Name, vf.Attachment0, vf.RelativeTo, vf.ApplyAtCenterOfMass = "HS_LowGrav", root:FindFirstChild("RootAttachment"), Enum.ActuatorRelativeTo.World, true
	vf.Force = V(0, root.AssemblyMass * workspace.Gravity * 0.55, 0)
	vf.Parent = root
end

local function ambience()
	if MenuWorld.active then return end -- the menu has its own sky; this runs again on the way out
	local mine, eye = player:GetAttribute("Floor"), Spectate.eye()
	local id = mine
	if eye then id = eye:GetAttribute("Floor") end -- an owner watching somebody sees the sky over them
	local f = mine and Content.floors[mine]
	Arena.show(id, eye)
	if skyFor ~= (id or "lobby") then
		skyFor = id or "lobby"
		if skyPart then skyPart:Destroy() end
		local w = WEATHER[skyFor]
		local across = w[6] == "Right"
		skyPart = B.part({ Size = across and V(1, 50, 120) or V(140, 1, 140), Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Parent = workspace })
		skyPart:SetAttribute("Offset", across and V(-50, 10, 0) or V(0, w[6] == "Top" and -14 or 40, 0))
		local pe = Instance.new("ParticleEmitter")
		pe.Rate, pe.Lifetime, pe.Speed = w[1], NumberRange.new(w[2] * 0.7, w[2]), NumberRange.new(w[3] * 0.6, w[3])
		pe.EmissionDirection = Enum.NormalId[w[6]]
		pe.Orientation = w[8] and Enum.ParticleOrientation.VelocityParallel or Enum.ParticleOrientation.FacingCamera
		pe.SpreadAngle = w[8] and Vector2.zero or Vector2.new(25, 25)
		pe.Size, pe.Color, pe.LightEmission = NumberSequence.new(w[4]), ColorSequence.new(B.hex(w[5])), w[7]
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.3), NumberSequenceKeypoint.new(0.8, 0.4), NumberSequenceKeypoint.new(1, 1) })
		pe.Parent = skyPart
	end
	lowGravity(f and f.mechanic == "lowgrav" or mine == "dreams" or player:GetAttribute("Twist") == "loose") -- a floor's twist: shared/Events
end
player:GetAttributeChangedSignal("Floor"):Connect(ambience)
player:GetAttributeChangedSignal("Twist"):Connect(ambience)
do
	local follows
	player:GetAttributeChangedSignal("Eye"):Connect(function()
		if follows then follows:Disconnect() follows = nil end
		local eye = Spectate.eye()
		if eye then follows = eye:GetAttributeChangedSignal("Floor"):Connect(ambience) end
		ambience()
	end)
end
RunService.RenderStepped:Connect(function()
	if skyPart then skyPart.ParticleEmitter.Enabled = player:GetAttribute("Room") == nil end -- indoors (server/Rooms)
	if skyPart then skyPart.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position + skyPart:GetAttribute("Offset")) end
end)

------------------------------------------------------------------ chat: chumhandle initials in text colour
task.spawn(function() -- top left, the chat window lies over the side menu and takes its clicks; the bottom right is free (on touch the buttons are there)
	local w = TextChatService:WaitForChild("ChatWindowConfiguration", 10)
	if w and not game:GetService("UserInputService").TouchEnabled then
		w.HorizontalAlignment, w.VerticalAlignment, w.HeightScale = Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom, 0.6
	end
end)
TextChatService.OnIncomingMessage = function(msg)
	local props = Instance.new("TextChatMessageProperties")
	local src = msg.TextSource and Players:GetPlayerByUserId(msg.TextSource.UserId)
	local hexC, init = src and src:GetAttribute("TextColor"), src and src:GetAttribute("Initials")
	if hexC and init then
		props.PrefixText = string.format('<font color="#%s">%s %s:</font>', hexC, msg.PrefixText, init)
		props.Text = string.format('<font color="#%s">%s</font>', hexC, msg.Text)
	end
	return props
end

------------------------------------------------------------------ wiring
Net.FX.OnClientEvent:Connect(FX.handle)
Net.State.OnClientEvent:Connect(function(kind, d)
	if kind == "profile" then
		Settings.load(d.Prefs)
		UI.setProfile(d)
		AdventureClient.profile(d)
	elseif kind == "aspect" then
		UI.setAspect(d)
	elseif kind == "boons" then
		UI.setBoons(d)
	elseif kind == "hud" then
		UI.setHud(d)
	elseif kind == "rematch" then
		UI.rematch(d)
	end
end)

local function onCharacter(char)
	flyLV = nil
	char:WaitForChild("HumanoidRootPart")
	UI.onCharacter(char)
	task.wait(0.5)
	ambience()
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then task.spawn(onCharacter, player.Character) end
task.spawn(pcall, Net.Request.InvokeServer, Net.Request, "profile")

-- The main menu holds the character still until the player enters the session.
task.spawn(function()
	local controls = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
	UI.mainMenu = Menu.open
	Menu.start(controls, FX, ambience)
end)
