--[[ Client-side presentation of server events: effects, damage numbers, telegraphs, grist,
and short skippable cinematics. Purely visual; the server already decided the outcome. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Transform = require(script.Parent.Transform)
local Creatures = require(script.Parent.Creatures)
local Strife = require(script.Parent.Strife)
local S = require(script.Parent.Style)
local Kits = require(script.Parent.Kits)
local Audio = require(script.Parent.Audio)
local Ink = require(script.Parent.Ink)
local Grist = require(script.Parent.Grist)
local Mastery = require(Shared.Mastery)
local Moves = require(script.Parent.Moves)
local SkinFX = require(script.Parent.SkinFX)
local U = require(script.Parent.Underlings)

local FX = {}
FX.ui, FX.comps, FX.poses, FX.impulse = nil, nil, nil, nil -- wired by Main
local player = Players.LocalPlayer
local V = Vector3.new
local folder = Instance.new("Folder")
folder.Name = "FX"
folder.Parent = workspace

-- Only Roblox's built-in sounds; replace with your own uploaded audio IDs.
local SND = {
	hit = "rbxasset://sounds/action_jump_land.mp3", slam = "rbxasset://sounds/impact_explosion_03.mp3",
	dodge = "rbxasset://sounds/action_jump.mp3", hurt = "rbxasset://sounds/ouch.ogg",
	ui = "rbxasset://sounds/volume_slider.ogg", splash = "rbxasset://sounds/impact_water.mp3",
}
local sounds = {}
function FX.sound(name, vol)
	local s = sounds[name]
	if not s then
		s = Instance.new("Sound")
		s.SoundId, s.SoundGroup = SND[name], Audio.group
		s.Parent = SoundService
		sounds[name] = s
	end
	s.Volume = vol or 0.5
	SoundService:PlayLocalSound(s)
end

local function tween(obj, t, props, style)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function fxPart(props)
	props.Anchored, props.CanCollide, props.CanQuery, props.CanTouch, props.CastShadow = true, false, false, false, false
	props.Parent = props.Parent or folder
	local p = B.part(props)
	return p
end

local function ring(pos, radius, color, dur) -- strokes thrown outwards, long and short by turns: you can see the floor through it, and who stands there
	dur = dur or 0.35
	local n = radius > 7 and 14 or 10
	local long, turn = radius * 6.28 / n, math.random() * 6.28
	for i = 1, n do
		local at = CFrame.new(pos) * CFrame.Angles(0, turn + i / n * 6.28, 0)
		local l, w = long * (i % 2 == 0 and 0.95 or 0.6), radius * (i % 2 == 0 and 0.11 or 0.07)
		local p = fxPart({ Size = V(l * 0.25, 0.12, w * 1.6), Color = color or "FFFFFF", Material = "Neon", CFrame = at * CFrame.new(0, 0, -radius * 0.25), Transparency = 0.05 })
		tween(p, dur, { Size = V(l, 0.12, 0.05), CFrame = at * CFrame.new(0, 0, -radius) }) -- as wide as it is far out, and thinned to nothing instead of fading
		Debris:AddItem(p, dur + 0.02)
	end
end

local function flash(pos, color, size) -- a burst as it is inked: a small bright middle and spikes out of it, uneven, flat to whoever looks
	size = size or 6
	local p = fxPart({ Shape = Enum.PartType.Ball, Size = V(1, 1, 1) * size * 0.5, Color = "FFFFFF", Material = "Neon", CFrame = CFrame.new(pos) })
	tween(p, 0.14, { Size = V(0.05, 0.05, 0.05) })
	Debris:AddItem(p, 0.16)
	local face = CFrame.lookAt(pos, workspace.CurrentCamera.CFrame.Position)
	if face ~= face then return end -- the camera stands in it
	local n, turn = size > 4 and 7 or 5, math.random() * 6.28
	for i = 1, n do
		local at, long = face * CFrame.Angles(0, 0, turn + i / n * 6.28 + math.random() * 0.4), size * (i % 2 == 0 and 0.75 or 0.45)
		local s = fxPart({ Size = V(size * 0.09, long * 0.3, 0.06), Color = color or "FFFFFF", Material = "Neon", CFrame = at * CFrame.new(0, long * 0.2, 0) })
		tween(s, 0.24, { Size = V(0.04, long, 0.04), CFrame = at * CFrame.new(0, long * 0.75, 0) })
		Debris:AddItem(s, 0.26)
	end
end

local function highlight(model, color, dur, fill)
	if not model or not model.Parent then return end
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineColor = B.hex(color), B.hex(color)
	h.FillTransparency, h.OutlineTransparency = fill or 1, 0.1
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = model
	Debris:AddItem(h, dur)
	return h
end

local function shake(mag, dur, dir) -- dir: a push that way and back, instead of a rattle
	if FX.ui and not FX.ui.settings.shake then return end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local k = 1 - (os.clock() - t0) / dur
		if k <= 0 or not hum.Parent then
			hum.CameraOffset = Vector3.zero
			conn:Disconnect()
			return
		end
		hum.CameraOffset = dir and hum.RootPart and hum.RootPart.CFrame:VectorToObjectSpace(dir) * mag * math.sin(k * math.pi) or V(math.random() - 0.5, math.random() - 0.5, 0) * mag * k
	end)
end

-- A quick lens kick on big impacts.
local cine = false
local function punch(deg)
	if cine or Transform.active() or (FX.ui and not FX.ui.settings.shake) then return end
	local cam = workspace.CurrentCamera
	cam.FieldOfView = 70 - deg
	tween(cam, 0.28, { FieldOfView = 70 })
end

local function sparks(pos, color, n, speed)
	local p = fxPart({ Size = V(0.1, 0.1, 0.1), Transparency = 1, CFrame = CFrame.new(pos) })
	local e = Instance.new("ParticleEmitter")
	e.Enabled, e.Color, e.LightEmission = false, ColorSequence.new(Color3.new(1, 1, 1), B.hex(color or "FFFFFF")), 1
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.2, 0.45), NumberRange.new((speed or 30) * 0.5, speed or 30), Vector2.new(180, 180)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) })
	e.Drag, e.Acceleration, e.Orientation = 4, V(0, -40, 0), Enum.ParticleOrientation.VelocityParallel
	e.Parent = p
	e:Emit(n or 12)
	Debris:AddItem(p, 0.6)
end

local function emitter(color, rate, speed) -- soft lights drifting upward
	local e = Instance.new("ParticleEmitter")
	e.Color, e.LightEmission, e.Rate = ColorSequence.new(Color3.new(1, 1, 1), B.hex(color)), 0.9, rate
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.5, 1.1), NumberRange.new(speed * 0.4, speed), Vector2.new(14, 14)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	e.EmissionDirection = Enum.NormalId.Top
	return e
end
local function motes(pos, color, n, size, dur)
	local p = fxPart({ Size = V(size, 1, size), Transparency = 1, CFrame = CFrame.new(pos - V(0, 2, 0)) })
	local e = emitter(color, 0, 10)
	e.Parent = p
	e:Emit(n)
	Debris:AddItem(p, dur + 0.8)
end
local function debris(pos, color, n, reach) -- chips thrown out of the ground that fall back
	for _ = 1, n do
		local a, s = math.random() * math.pi * 2, 0.25 + math.random() * 0.5
		local out = V(math.cos(a), 0, math.sin(a)) * reach * (0.3 + math.random() * 0.5)
		local p = fxPart({ Size = V(s * 1.5, 0.07, s * 0.6), Color = color, Material = "Neon", CFrame = CFrame.new(pos) }) -- flat, like something torn off
		local up = CFrame.new(pos + out * 0.6 + V(0, 2 + math.random() * 4, 0)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		tween(p, 0.22, { CFrame = up })
		task.delay(0.22, function()
			TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = CFrame.new(pos + out) * CFrame.Angles(math.random() * 6, 0, 0), Transparency = 1, Size = V(0.05, 0.05, 0.05) }):Play()
		end)
		Debris:AddItem(p, 0.62)
	end
end

local trails = setmetatable({}, { __mode = "k" }) -- weapon folder -> its trail
local function weaponTrail(char, color, dur)
	local weapon, hand = char:FindFirstChild("Weapon"), char:FindFirstChild("RightHand")
	if not weapon or not hand then return false end
	local tr = trails[weapon]
	if not tr then
		local tip, far = nil, 0
		for _, p in weapon:GetChildren() do
			local d = p:IsA("BasePart") and (p.Position - hand.Position).Magnitude + p.Size.Z / 2 or 0
			if d > far then tip, far = p, d end
		end
		if not tip then return false end -- bare hands
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Parent, a1.Parent = tip, tip
		a0.Position, a1.Position = V(0, 0, tip.Size.Z / 2), V(0, 0, -tip.Size.Z / 2 - 0.4)
		tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.LightEmission, tr.FaceCamera = a0, a1, 0.18, 0.8, false
		tr.Transparency, tr.Enabled = NumberSequence.new(0.1, 1), false
		tr.Parent = tip
		trails[weapon] = tr
	end
	tr.Color, tr.Enabled = ColorSequence.new(Color3.new(1, 1, 1), B.hex(color)), true
	task.delay(dur, function() tr.Enabled = false end)
	return true
end

------------------------------------------------------------------ cinematics
local lens = Instance.new("DepthOfFieldEffect")
lens.Enabled, lens.FarIntensity, lens.NearIntensity, lens.InFocusRadius = false, 0.35, 0.1, 30
lens.Parent = game:GetService("Lighting")

local function smooth(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function spline(pts, k) -- Catmull-Rom through every point
	local x = math.clamp(k, 0, 1) * (#pts - 1)
	local i = math.min(math.floor(x), #pts - 2) + 1
	local t = x - (i - 1)
	local a, b, c, d = pts[math.max(i - 1, 1)], pts[i], pts[i + 1], pts[math.min(i + 2, #pts)]
	return 0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ^ 2 + (3 * b - a - 3 * c + d) * t ^ 3)
end
assert((spline({ V(0, 0, 0), V(1, 2, 0), V(5, 0, 0) }, 0.5) - V(1, 2, 0)).Magnitude < 1e-4, "spline passes through its points")

-- step(k) returns the camera CFrame and, optionally, a field of view
local function cinematic(dur, step, onEnd)
	if cine or Transform.active() then return false end
	cine = true
	lens.Enabled = true
	local cam = workspace.CurrentCamera
	local prevType = cam.CameraType
	cam.CameraType = Enum.CameraType.Scriptable
	FX.ui.letterbox(true)
	local skip = false
	local c1 = UserInputService.InputBegan:Connect(function(i, gp)
		if not gp and (i.UserInputType == Enum.UserInputType.Keyboard or i.UserInputType == Enum.UserInputType.Touch
			or i.UserInputType == Enum.UserInputType.Gamepad1) then skip = true end
	end)
	local t0 = os.clock()
	local c2
	c2 = RunService.RenderStepped:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 or skip then
			c2:Disconnect()
			c1:Disconnect()
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then -- the default camera keeps whatever angle it is handed, so hand it a playable one
				local eye = root.Position + V(0, 1.5, 0)
				cam.CFrame = CFrame.lookAt(eye - root.CFrame.LookVector * 12 + V(0, 3.5, 0), eye)
			end
			cam.CameraType = prevType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or prevType
			tween(cam, 0.35, { FieldOfView = 70 })
			lens.Enabled = false
			FX.ui.letterbox(false)
			cine = false
			if onEnd then onEnd(skip) end
			return
		end
		local cf, fov, focus = step(k)
		if cf then
			-- a breath of handheld sway, so no shot is ever dead still
			local t = os.clock()
			cam.CFrame = cf * CFrame.Angles(math.noise(t * 0.6, 1) * 0.012, math.noise(t * 0.6, 7) * 0.012, math.noise(t * 0.4, 13) * 0.008)
			lens.FocusDistance = focus or 20
		end
		if fov then cam.FieldOfView = fov end
	end)
	return true
end

-- Swing the gun in one hand onto an aim for `dur` seconds, and back.
FX.RAISED = 0.08 -- from a shot to its barrel being on the aim: a flash drawn sooner starts wherever the hand was resting
local function aimGun(char, left, dir, dur)
	local w = char:FindFirstChild("Weapon")
	local pv = w and w:FindFirstChild(left and "PivotL" or "Pivot")
	local weld = pv and pv:FindFirstChild("Aim")
	if not weld then return end
	local rest, t0 = weld:GetAttribute("Rest") or weld.C0, os.clock()
	weld:SetAttribute("Rest", rest)
	weld:SetAttribute("Shot", t0)
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local k = (os.clock() - t0) / dur
		local hand = weld.Part0
		if k >= 1 or weld:GetAttribute("Shot") ~= t0 or not hand or not hand.Parent then
			conn:Disconnect()
			if weld:GetAttribute("Shot") == t0 then weld.C0 = rest end
			return
		end
		local at = hand.CFrame * rest.Position
		local aimed = hand.CFrame:ToObjectSpace(CFrame.lookAt(at, at + dir))
		weld.C0 = rest:Lerp(aimed, math.min(k / 0.12, 1, (1 - k) / 0.3))
	end)
end

Kits.init({ aim = aimGun, part = fxPart, flash = flash, debris = debris, shake = shake, punch = punch, trail = weaponTrail, cinematic = cinematic, spline = spline, fx = FX })

-- Arriving in the lobby: a swoop from high above it down to the player.
function FX.arrive(onDone)
	local cam, from = workspace.CurrentCamera, V(48, 70, 92)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local landed = false
	local ok = root and cinematic(3.2, function(k)
		local base, e = root.CFrame, smooth(k)
		if k > 0.3 and not landed then
			landed = true
			FX.poses.play(char, "arrive", 1.5)
			ring(base.Position - V(0, 2.8, 0), 9, player:GetAttribute("TextColor") or "FFFFFF", 0.6)
			FX.sound("slam", 0.35)
		end
		local at = spline({ from, base * V(12, 9, -20), base * V(4, 1, -8), base * V(-7, 2.5, 2), base * V(0, 4.5, 12) }, e)
		return CFrame.lookAt(at, V(0, 14, 0):Lerp(base.Position + V(0, 1.5, 0), smooth(k * 3))), 62 + 8 * e, (at - base.Position).Magnitude
	end, onDone)
	if not ok then
		cam.CameraType, cam.FieldOfView = Enum.CameraType.Custom, 70
		onDone()
	end
end
FX.inCinematic = function() return cine or Transform.active() end

------------------------------------------------------------------ handlers
local projs, orbs, H = {}, {}, {}
-- Bursts and projectiles only carry a colour, so remember which aspect last cast in that colour.
local recent = {}
local function styleFor(color) return recent[color] end

-- The sculpted body of someone who has drawn effects of their own (client/Ink), or nil.
local function drawn(model)
	local body, kind = Creatures.body(model)
	return body and Ink.has(kind) and body or nil
end

function H.hit(d)
	local w = d.weight or 1
	local char = d.by and d.by.Character
	local who = char and Characters.list[char:GetAttribute("CharId") or ""]
	local aspect, color = Strife.aspect(char), who and who.color or "FFC94D"
	local anchor = fxPart({ Size = V(0.1, 0.1, 0.1), Transparency = 1, CFrame = CFrame.new(d.pos) })
	Strife.number(anchor, d.n, d.crit, B.hex(color), w, d.model)
	Debris:AddItem(anchor, 1.3) -- more blows may add to its number for half a second
	Creatures.flinch(d.model, d.crit and w + 0.4 or w, d.dir)
	if w < 0.7 and not d.crit then -- an echo: the number, a flicker, nothing more
		sparks(d.pos, color, 4, 18)
		if d.by == player then FX.ui.comboHit(false) end
		return
	end
	local big = math.clamp(w, 1, 2.6)
	Strife.play(aspect, d.pos, B.hex(color), d.crit and 5 or 2.6 * (0.6 + big * 0.4), d.crit and 0.8 or 0.45, d.crit and 1 or 0.5)
	if d.by == player then Strife.voice(aspect, "hit", d.crit and 0.4 or 0.2) end
	local huge = d.model and d.model:GetExtentsSize().Y > 9
	highlight(d.model, "FFFFFF", 0.05 + 0.03 * big, (d.crit or w > 1.2) and (huge and 0.72 or 0.4) or 0.9) -- the edge lights up; only a heavy or a critical fills it (something big going all white with every blow is a strobe)
	if d.by == player then Creatures.freeze(d.model, d.crit and 0.1 or w > 1.2 and 0.07 or 0.035) end
	if not (drawn(d.model) and Ink.hit(d.pos, d.crit and 2.6 or 1.1 + 0.4 * big)) then
		sparks(d.pos, d.crit and "FFC94D" or "FFFFFF", d.crit and 22 or math.floor(9 * big), d.crit and 45 or 28)
	end
	if d.crit then punch(3) end
	if d.by == player and d.melee and w > 1.3 and typeof(d.dir) == "Vector3" and d.dir.Magnitude > 0.1 then shake(0.55 * math.min(big, 2), 0.18, d.dir.Unit) end -- the camera goes with a heavy one
	if d.by == player then
		FX.ui.comboHit(d.crit)
		if d.melee then FX.poses.hitstop(player.Character, d.crit and 0.09 or 0.025 + 0.025 * big) end
	end
	FX.sound("hit", d.crit and 0.6 or 0.25 + 0.1 * big)
end

-- A fighting style (shared/Strikes) turns whoever is swinging to face their aim and carries them a step with the blow, so the hit goes where it looks
-- like it goes. Only for the one doing it: their own client moves their body.
local gliding
local function blink(root, hum, to, dir) -- there at once; the camera takes a moment to catch up, so it doesn't jump
	local gap = root.Position - to
	root.CFrame = CFrame.lookAlong(to, dir)
	root.AssemblyLinearVelocity = Vector3.zero
	if gliding then gliding:Disconnect() end
	local t0, conn = os.clock(), nil
	local function glide()
		local k = math.min((os.clock() - t0) / 0.2, 1)
		hum.CameraOffset = root.CFrame:VectorToObjectSpace(gap * (1 - k) ^ 2)
		if k >= 1 or not root.Parent then conn:Disconnect() end
	end
	conn = RunService.PreRender:Connect(glide)
	gliding = conn
	glide()
end
local turned = 0
local function carry(d)
	local char = player.Character
	local root, hum = char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
	if d.char ~= char or not (d.turn and d.dir and root and hum) or hum.Health <= 0 or hum.SeatPart then return end
	if d.blink then blink(root, hum, d.blink, d.dir) end
	if char:GetAttribute("Flying") then
		if d.flash or d.dive then FX.impulse(d.dir, (d.step or d.dive) / d.over, d.over) end -- the one step that is the attack itself
		return
	end
	root.CFrame = CFrame.lookAlong(root.Position, d.dir)
	hum.AutoRotate = false
	turned += 1
	local mine = turned
	task.delay(math.max(d.wait or 0, d.over or 0, 0.2) + 0.05, function() if turned == mine then hum.AutoRotate = true end end)
	if d.leap then -- off the ground the way he is moving, or back from them if he is standing
		local way = hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection or -d.dir
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		FX.impulse(way, d.leap / 0.45, 0.45)
		task.delay(0.03, function() -- the same height on a floor with less gravity (Main's lowGravity)
			root.AssemblyLinearVelocity = V(way.X * d.leap / 0.45, math.sqrt(2 * workspace.Gravity * (root:FindFirstChildOfClass("VectorForce") and 0.45 or 1) * 4.5), way.Z * d.leap / 0.45)
			task.delay(0.42, function() root.AssemblyLinearVelocity *= V(0.3, 1, 0.3) end)
		end)
	end
	if d.dive then -- up, and down again exactly as the blow lands, whatever the gravity
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		FX.impulse(d.dir, d.dive / d.over, d.over)
		task.delay(0.03, function()
			local g = workspace.Gravity * (root:FindFirstChildOfClass("VectorForce") and 0.45 or 1)
			root.AssemblyLinearVelocity = V(d.dir.X * d.dive / d.over, g * (d.over - 0.03) / 2, d.dir.Z * d.dive / d.over)
			task.delay(d.over - 0.04, function() root.AssemblyLinearVelocity *= V(0.1, 1, 0.1) end)
		end)
	end
	if d.step and math.abs(d.step) > 0.2 then
		local dur = d.over or 0.1
		FX.impulse(d.dir * math.sign(d.step), math.abs(d.step) / dur, dur)
		if d.flash or d.step < -5 then task.delay(dur, function() root.AssemblyLinearVelocity *= V(0.1, 1, 0.1) end) end -- he stops dead
	end
end

function H.swing(d)
	if not d.char then return end
	carry(d)
	if Kits.swing(d) then return end
	local who = Characters.list[d.char:GetAttribute("CharId") or ""]
	FX.poses.play(d.char, FX.poses.attack(who and who.weapon, d.combo, d.heavy), d.heavy and 0.55 or (d.combo == 3 and 0.5 or 0.36))
	local trailed = weaponTrail(d.char, d.color, d.heavy and 0.4 or 0.25)
	if d.char == player.Character then Strife.sound(d.heavy and "lunge" or "swoosh", 0.22, d.heavy and 0.8 or 0.9 + (d.combo or 1) * 0.1) end
	local root = d.char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local base = root.CFrame * CFrame.new(0, 0.5, -3.5)
	if not trailed then local arc = fxPart({ Size = V(d.heavy and 9 or 6, 0.15, 1.2), Color = d.color, Material = "Neon", Transparency = 0.25,
		CFrame = base * CFrame.Angles(0, d.heavy and 0.9 or (d.combo == 2 and 0.6 or -0.6), d.combo == 3 and 1.2 or 0) })
	tween(arc, 0.18, { CFrame = arc.CFrame * CFrame.Angles(0, d.combo == 2 and -1.2 or 1.2, 0), Transparency = 1 })
	Debris:AddItem(arc, 0.2) end
	if d.heavy then
		task.delay(0.22, function()
			local at = root.Position - V(0, 2.5, 0) + root.CFrame.LookVector * 5
			ring(at, 6, d.color)
			sparks(at + V(0, 0.5, 0), d.color, 18, 40)
			Strife.play(Strife.aspect(d.char), at + V(0, 1, 0), B.hex(d.color), 6, 0.8, 1)
			if d.char == player.Character then punch(5) shake(0.25, 0.18) end
		end)
	end
end

function H.shot(d) -- a gun going off (server/Combat GUN): the arm comes up, kicks, and the muzzle flashes
	if not d.char then return end
	carry(d)
	local wait = d.wait or 0.22 -- from the press to the shot, for a heavy
	-- the gun swings off the hanging hand onto the aim for the shot and back (Builders pivot): avatars' own idle packs bend
	-- the arm their own way, so the barrel is aimed directly instead of trusting the arm pose to line it up
	if d.dir then aimGun(d.char, d.left, d.dir, d.heavy and wait + 0.33 or 0.34) end
	local pose = d.heavy and "shot_heavy" or (d.rifle and "shot_rifle") or (d.left and "shot_l") or "shot_r"
	FX.poses.play(d.char, pose, d.heavy and wait * 2.27 or 0.32)
	local function bang() if d.char == player.Character then Strife.sound("shot", d.heavy and 0.32 or 0.22, (d.heavy and 0.75 or 1.0) * (d.rifle and 0.9 or 1.15)) end end
	if d.wait then task.delay(wait, bang) else bang() end
	task.delay(d.heavy and wait or FX.RAISED, function()
		local w = d.char:FindFirstChild("Weapon")
		local m = w and w:FindFirstChild(d.left and "MuzzleL" or "Muzzle")
		if not m then return end
		flash(m.Position, "FFE08A", d.heavy and 2.4 or 1.3)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Parent = Color3.fromRGB(255, 214, 140), 10, 3, m
		Debris:AddItem(l, 0.06)
	end)
	Kits.shot(d)
end
-- What the Beta Kids' styles leave on a foe (server/Combat land): Rose's stitches and their pulling out, Dave's stopped time.
function H.stitch(d) Kits.stitch(d) end
function H.unpick(d) Kits.unpick(d) end
function H.stopped(d) Kits.stopped(d) end
function H.kit(d) Kits.act(d) end -- anything else only one character does: d.act names it in their kit
function H.reload(d)
	if not d.char then return end
	local own = (d.char:GetAttribute("CharId") or "") .. "_reload"
	FX.poses.play(d.char, FX.poses.P[own] and own or "reload", d.dur)
	if d.char == player.Character then
		Strife.sound("tick", 0.25, 0.8)
		task.delay(d.dur * 0.8, Strife.sound, "snap", 0.25, 1.2)
	end
end

function H.cast(d)
	if not d.char then return end
	local aspect = Strife.aspect(d.char)
	if d.color then recent[d.color] = aspect end
	if Kits.cast(d) then return end
	FX.poses.play(d.char, d.ult and "ult" or FX.poses.cast(d.act), d.ult and 1.2 or 0.55)
	weaponTrail(d.char, d.color, d.ult and 1 or 0.4)
	local root = d.char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	motes(root.Position, d.color, d.ult and 40 or 14, 3, 0.5)
	Strife.sigil(aspect, CFrame.new(root.Position - V(0, 2.7, 0)) * CFrame.Angles(math.pi / 2, 0, 0), d.ult and 13 or 5, B.hex(d.color), d.ult and 1.8 or 0.7)
	if (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 70 then Strife.voice(aspect, "cast", d.ult and 0.6 or 0.35) end
end

function H.burst(d)
	if Kits.quiet(d.color) then return end -- a Beta Kid's kit drew its own
	ring(d.pos - V(0, 2, 0), d.radius, d.color, 0.4)
	flash(d.pos, d.color, math.min(d.radius, 10))
	ring(d.pos - V(0, 2.2, 0), d.radius * 0.7, "FFFFFF", 0.28)
	debris(d.pos - V(0, 2, 0), d.color, math.clamp(math.floor(d.radius / 2), 5, 14), d.radius)
	local aspect = styleFor(d.color)
	Strife.play(aspect, d.pos, B.hex(d.color), d.radius * 0.9, math.clamp(d.radius / 9, 0.8, 2), d.radius > 12 and 2 or 1.2)
	if d.radius > 9 then Strife.sigil(aspect, CFrame.new(d.pos - V(0, 2.4, 0)) * CFrame.Angles(math.pi / 2, 0, 0), d.radius, B.hex(d.color), 0.8) end
	if d.radius > 15 then shake(0.4, 0.25) FX.sound("slam", 0.4) end
end

-- Shots that are things, not glowing balls: d.look names the drawing.
Ink.add("rocket", U.rocket)
Ink.add("bar", U.bar)
Ink.add("clock", U.clock)
Ink.add("rubble", U.rock)
for name, c in { red = "FF2323", blue = "2E55FF" } do -- a piece of ground the Condesce is holding, in her red and blue (04870)
	Ink.add("held" .. name, function()
		local list = U.rock()
		list[1][2] = { color = B.hex("6E6A74"), ink = 0.13, inkColor = B.hex(c), crease = 20 }
		return list
	end)
end
Ink.add("oven", U.oven)
Ink.add("ovendoor", U.ovendoor)
Ink.add("desert", U.desert)
Ink.add("moons", U.moons)
for text, c in { ["1"] = { "F5DD00", "8A6A00" }, ["2"] = { "3F3FFF", "23239A" }, ["3"] = { "E8141E", "5E000A" }, ["5"] = { "FF6600", "8A3000" }, ["4"] = { "7A2BC8", "3A0E6A" }, ["6"] = { "1FA03A", "0A4A18" }, ["7"] = { "8A1420", "3A0408" } } do Ink.add("ball" .. text, function() return U.ball(text, c[1], c[2]) end) end
for i = 1, 4 do Ink.add("pin" .. i, function() return U.pin(i) end) end
Ink.add("leaf", U.leaf)
Ink.add("flame", U.flame)
local function shot(d)
	local at = CFrame.lookAt(d.from, d.from + d.dir)
	local parts, move = Ink.place(d.look, at, 1)
	if not parts then return false end -- no meshes allowed here: the ball will do
	projs[d.id] = { look = d.look, pos = d.from, parts = parts }
	local t0, puffed, conn = os.clock(), 0, nil
	conn = RunService.RenderStepped:Connect(function()
		local k = os.clock() - t0
		local dist = k * d.speed
		if dist >= d.range + d.speed or not projs[d.id] then -- the server says when it stops (projend); this is only if it never does
			conn:Disconnect()
			Ink.clear(parts)
			projs[d.id] = nil
			return
		end
		local pos = d.from + d.dir * math.min(dist, d.range)
		projs[d.id].pos = pos
		if d.look == "rocket" then
			move((at + (pos - d.from)) * CFrame.Angles(0, 0, math.floor(k * 12) * 0.7), 1)
			if k - puffed > 0.085 then puffed = k Ink.smoke(pos - d.dir * 1.8, 0.75) end
		elseif d.look:sub(1, 4) == "ball" then -- it rolls, a frame at a time
			move((at + (pos - d.from)) * CFrame.Angles(-math.floor(k * 20) * 0.45, 0, 0), 1)
		else -- the wave steps along, up and down on the beat
			move((at + (pos - d.from)) * CFrame.new(math.floor(k * 10) % 2 == 0 and 0.4 or -0.4, 0, 0), 1)
		end
	end)
	return true
end

function H.proj(d)
	if d.look and shot(d) then return end
	if d.bullet then -- a tracer from the gun's own muzzle, easing onto the server's line within a few studs
		local w = d.char and d.char:FindFirstChild("Weapon")
		local m = w and w:FindFirstChild(d.left and "MuzzleL" or "Muzzle")
		local from = m and m.Position or d.from
		local thick = d.radius > 1 and 0.22 or 0.1
		local tr = fxPart({ Size = V(thick, thick, d.radius > 1 and 3 or 1.8), Color = d.color, Material = "Neon", CFrame = CFrame.lookAt(from, from + d.dir) })
		tr:SetAttribute("Bullet", true)
		projs[d.id] = tr
		local t0 = os.clock()
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local dist = (os.clock() - t0) * d.speed
			if dist >= d.range or projs[d.id] ~= tr then
				conn:Disconnect()
				if projs[d.id] == tr then projs[d.id] = nil end
				tr:Destroy()
				return
			end
			local on = d.from + d.dir * dist
			tr.CFrame = CFrame.lookAt(from:Lerp(on, math.min(dist / 8, 1)), on + d.dir)
		end)
		return
	end
	local p = fxPart({ Shape = Enum.PartType.Ball, Size = V(1, 1, 1) * math.clamp(d.radius, 0.8, 6), Color = d.color, Material = "Neon",
		CFrame = CFrame.new(d.from) })
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V(0, p.Size.Y * 0.4, 0), V(0, -p.Size.Y * 0.4, 0)
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.LightEmission, tr.FaceCamera = a0, a1, 0.22, 1, true
	tr.Color, tr.Transparency = ColorSequence.new(Color3.new(1, 1, 1), p.Color), NumberSequence.new(0.15, 1)
	tr.WidthScale = NumberSequence.new(1, 0)
	a0.Parent, a1.Parent, tr.Parent = p, p, p
	local t0 = os.clock()
	p:SetAttribute("Aspect", not d.enemy and styleFor(d.color) or nil)
	projs[d.id] = p
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local dist = (os.clock() - t0) * d.speed
		if dist >= d.range or not projs[d.id] then
			conn:Disconnect()
			p:Destroy()
			projs[d.id] = nil
			return
		end
		p.CFrame = CFrame.new(d.from + d.dir * dist)
	end)
end
function H.projend(d)
	local p = projs[d.id]
	if type(p) == "table" then
		projs[d.id] = nil -- its own loop puts it away
		if p.look == "rocket" then
			flash(d.pos, "FF9A00", 5)
			for i = 1, 3 do Ink.smoke(d.pos + V(math.random() * 3 - 1.5, i * 0.6, math.random() * 3 - 1.5), 1.6) end
			if (d.pos - workspace.CurrentCamera.CFrame.Position).Magnitude < 90 then FX.sound("slam", 0.18) end
		elseif p.look:sub(1, 4) == "ball" then
			Ink.hit(d.pos, 1.8)
		else
			flash(d.pos, "0044FF", 2.5)
		end
		return
	end
	if p and p:GetAttribute("Bullet") then -- a spark where it stopped
		flash(p.Position, "FFE6A0", 1.4)
		projs[d.id] = nil
		p:Destroy()
	elseif p then
		flash(p.Position, p.Color, 3)
		Strife.play(styleFor(d.color) or p:GetAttribute("Aspect"), p.Position, p.Color, 4, 0.6, 0.7)
		projs[d.id] = nil
	end
end

function H.trail(d)
	local len = (d.to - d.from).Magnitude
	local p = fxPart({ Size = V(0.6, 0.6, len), Color = d.color, Material = "Neon", Transparency = 0.2,
		CFrame = CFrame.lookAt((d.from + d.to) / 2, d.to) })
	tween(p, 0.35, { Size = V(0.05, 0.05, len), Transparency = 1 })
	Debris:AddItem(p, 0.4)
end

function H.dash(d)
	FX.impulse(d.dir, d.dist / 0.22, 0.22)
end

function H.dodge(d)
	if d.char then FX.poses.play(d.char, "dodge", 0.3) end
	if d.char == player.Character then FX.sound("dodge", 0.4) end
end

function H.blink(d)
	if d.model and d.model:GetAttribute("Kind") == "bro" then Creatures.built("lilcal", 1) end -- he will want Cal (H.flashstep), who takes a moment to sculpt
	local body = d.to and drawn(d.model)
	if body then
		local down = V(0, d.model.HumanoidRootPart.Size.Y / 2 + d.model.Humanoid.HipHeight, 0)
		Ink.step(body, d.pos - down, d.to - down)
	elseif not Kits.quiet(d.color) then
		flash(d.pos, d.color, 7)
	end
end

function H.rewind(d)
	H.trail({ from = d.from, to = d.to, color = d.color })
	flash(d.to, d.color, 8)
	if FX.ui then FX.ui.tint(B.hex(d.color), 0.4) end
end

function H.aura(d)
	highlight(d.char, d.color, math.min(d.dur, 10), 0.85)
	local torso = d.char and d.char:FindFirstChild("UpperTorso")
	if not torso then return end
	local e = emitter(d.color, 14, 3)
	e.Parent = torso
	task.delay(math.min(d.dur, 10), function() e.Enabled = false end)
	Debris:AddItem(e, math.min(d.dur, 10) + 1)
end

-- Lightning between two points: a jagged line that flickers once and fades.
function H.bolt(d)
	for pass = 0, 1 do
		task.delay(pass * 0.07, function()
			local n, last = math.clamp(math.floor((d.to - d.from).Magnitude / 3), 3, 9), d.from
			for i = 1, n do
				local at = d.from:Lerp(d.to, i / n)
				if i < n then at += V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 3.4 end
				local len = (at - last).Magnitude
				local p = fxPart({ Size = V(0.28, 0.28, len + 0.15), Color = i % 3 == 0 and "FFFFFF" or d.color, Material = "Neon", CFrame = CFrame.lookAt((last + at) / 2, at) })
				tween(p, 0.2, { Size = V(0.02, 0.02, len), Transparency = 1 })
				Debris:AddItem(p, 0.22)
				last = at
			end
		end)
	end
	flash(d.to, d.color, 4)
	FX.sound("hit", 0.3)
end

-- A patch of ground doing something for a while.
function H.zone(d)
	local at = CFrame.new(d.pos - V(0, 2.8, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	local disc = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(0.12, 1, 1), Color = d.color, Material = "Neon", Transparency = 0.55, CFrame = at })
	tween(disc, 0.35, { Size = V(0.12, d.radius * 2, d.radius * 2) }, Enum.EasingStyle.Back)
	local box = fxPart({ Size = V(d.radius * 1.4, 0.2, d.radius * 1.4), Transparency = 1, CFrame = CFrame.new(d.pos - V(0, 2.6, 0)) })
	local e = emitter(d.color, math.clamp(d.radius * 4, 30, 110), 9)
	e.Parent = box
	local edge = 0
	task.spawn(function()
		while edge < d.dur - 0.4 do
			ring(d.pos - V(0, 2.5, 0), d.radius, d.color, 0.7)
			edge += task.wait(0.8)
		end
		e.Enabled = false
		tween(disc, 0.5, { Transparency = 1 })
	end)
	Debris:AddItem(disc, d.dur + 0.6)
	Debris:AddItem(box, d.dur + 1)
end

-- One strike of a barrage: a shadow on the ground, then a column of light.
function H.skyfall(d)
	local ground = d.pos - V(0, 2.6, 0)
	local mark = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(0.1, 1, 1), Color = d.color, Material = "Neon", Transparency = 0.78, CFrame = CFrame.new(ground) * CFrame.Angles(0, 0, math.pi / 2) })
	tween(mark, d.delay, { Size = V(0.1, d.radius * 2, d.radius * 2) })
	Debris:AddItem(mark, d.delay)
	task.delay(d.delay, function()
		local beam = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(70, 4.5, 4.5), Color = d.color, Material = "Neon", Transparency = 0.1, CFrame = CFrame.new(ground + V(0, 35, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
		local core = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(70, 1.8, 1.8), Color = "FFFFFF", Material = "Neon", CFrame = beam.CFrame })
		tween(beam, 0.35, { Size = V(70, 0.1, 0.1), Transparency = 1 })
		tween(core, 0.22, { Size = V(70, 0.05, 0.05), Transparency = 1 })
		Debris:AddItem(beam, 0.4)
		Debris:AddItem(core, 0.25)
		ring(ground, d.radius, d.color, 0.35)
		debris(ground, d.color, 6, d.radius)
		local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - d.pos).Magnitude < 45 then shake(0.25, 0.15) end
		FX.sound("slam", 0.2)
	end)
end

function H.boon(d)
	local root = d.char and d.char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	highlight(d.char, d.color, 0.7, 0.3)
	ring(root.Position - V(0, 2.6, 0), 9, d.color, 0.5)
	motes(root.Position, d.color, 30, 4, 0.8)
	FX.poses.play(d.char, "cast_raise", 0.7)
	if d.char == player.Character then punch(4) FX.sound("splash", 0.4) end
end

-- The Echeladder, the way Sburb shows it: a ladder of rungs on the right of the screen that lights up one rung at a
-- time from where you were to where you are now, the new rung lettered big, then what climbing it paid.
local LADDER = 7 -- rungs on the card
local function echeladder(d)
	local top = math.max(d.rung, LADDER)
	local gui = S.new("ScreenGui", { Name = "Echeladder", IgnoreGuiInset = true, DisplayOrder = 30, ResetOnSpawn = false, Parent = player.PlayerGui })
	local phone = workspace.CurrentCamera.ViewportSize.Y < 480 -- half the size, over the attack buttons, and what it paid beside it
	local busy = require(script.Parent.Kit).brawl() -- in the middle of a fight it is half the size too, low at the side, and soon gone
	local small = phone or busy
	local away, home = UDim2.new(1, 260, 0.45, 0), UDim2.new(1, -16, 0.45, 0)
	if busy and not phone then away, home = UDim2.new(1, 140, 1, -120), UDim2.new(1, -16, 1, -120) end
	if phone then away, home = UDim2.new(1, 140, 0, 124), UDim2.new(1, -16, 0, 124) end
	local card = S.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = away, Size = UDim2.fromOffset(232, 348),
		BackgroundColor3 = S.C.paper, BorderSizePixel = 0, Rotation = 1.5, Parent = gui }, { S.border(S.C.ink, 4) })
	S.new("UIScale", { Scale = small and 0.5 or 1, Parent = card })
	S.new("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = S.C.ink, BorderSizePixel = 0, Parent = card }, {
		S.text({ Text = "ECHELADDER", Size = UDim2.fromScale(1, 1), FontFace = S.BOLD, TextSize = S.SIZE.heading,
			TextColor3 = S.P.gold, TextXAlignment = Enum.TextXAlignment.Center }) })
	local bars = {}
	for i = 1, LADDER do -- bottom rung first; each is a step of the ladder between two rails
		local r = top - LADDER + i
		local y = 324 - i * 36
		local bar = S.new("Frame", { Position = UDim2.fromOffset(24, y), Size = UDim2.fromOffset(184, 28),
			BackgroundColor3 = r <= (d.from or d.rung - 1) and S.P.gold or S.C.page, BorderSizePixel = 0, Parent = card }, { S.border(S.C.ink, 3) })
		S.text({ Text = "RUNG " .. r, Size = UDim2.fromScale(1, 1), FontFace = S.COMIC, TextSize = S.SIZE.title,
			TextXAlignment = Enum.TextXAlignment.Center, Parent = bar })
		bars[r] = bar
	end
	for _, x in { 12, 212 } do S.new("Frame", { Position = UDim2.fromOffset(x, 32), Size = UDim2.fromOffset(8, 312), BackgroundColor3 = S.C.ink, BorderSizePixel = 0, Parent = card }) end
	local paid = S.text({ Text = "+" .. (d.grist or 0) .. " GRIST" .. (#(d.opens or {}) > 0 and ("\nGOD TIER OPENS: " .. table.concat(d.opens, ", ")) or ""),
		AnchorPoint = Vector2.new(1, 0), Position = phone and UDim2.new(1, -142, 0, 60) or busy and UDim2.new(1, -142, 1, -72) or UDim2.new(1, -16, 0.45, 182), Size = UDim2.fromOffset(300, 40), TextWrapped = true,
		FontFace = S.BOLD, TextSize = S.SIZE.heading, TextColor3 = S.P.gold, TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 1, TextStrokeTransparency = 1, Parent = gui })
	S.tween(card, 0.35, { Position = home })
	-- climb: each rung lights in turn, the pitch rising with it
	local from = math.max(top - LADDER, d.from or d.rung - 1)
	for r = from + 1, d.rung do
		task.delay(0.4 + (r - from - 1) * 0.16, function()
			local bar = bars[r]
			if not bar then return end
			bar.BackgroundColor3 = r == d.rung and S.P.green or S.P.gold
			local sc = S.new("UIScale", { Scale = 1.25, Parent = bar })
			S.tween(sc, 0.2, { Scale = 1 })
			Strife.sound("tick", 0.3, 1 + (r - from) * 0.08)
		end)
	end
	local landed = 0.4 + (d.rung - from) * 0.16
	task.delay(landed, function()
		FX.sound("slam", 0.3)
		S.tween(paid, 0.25, { TextTransparency = 0, TextStrokeTransparency = 0.2 })
	end)
	task.delay(landed + (busy and 1 or 2.4), function()
		S.tween(card, 0.3, { Position = away })
		S.tween(paid, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
		task.delay(0.35, function() gui:Destroy() end)
	end)
end

function H.levelup(d)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	echeladder(d)
	if not root then return end
	local busy = require(script.Parent.Kit).brawl() -- not a wall of light between you and whoever is swinging at you
	local pillar = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(60, busy and 1.6 or 7, busy and 1.6 or 7), Color = "F2A400", Material = "Neon", Transparency = busy and 0.6 or 0.4, CFrame = CFrame.new(root.Position + V(0, 27, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
	tween(pillar, 0.9, { Size = V(60, 0.1, 0.1), Transparency = 1 })
	Debris:AddItem(pillar, 1)
	for i = 0, busy and 0 or 2 do task.delay(i * 0.14, function() ring(root.Position + V(0, i * 1.6 - 2.5, 0), 8 - i * 1.5, "F2A400", 0.6) end) end
	sparks(root.Position, "F2A400", busy and 24 or 50, 50)
	FX.sound("slam", 0.35)
end
function H.mark(d) highlight(d.model, d.color, d.dur, d.ally and 0.5 or 0.8) end
function H.heal(d)
	local root = d.char and d.char:FindFirstChild("HumanoidRootPart")
	if root then ring(root.Position - V(0, 2.5, 0), 5, "6BDB52", 0.6) end
end

function H.clones(d)
	local char = d.char
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	char.Archivable = true
	local ghosts = {}
	for i = 1, d.count do
		local g = char:Clone()
		for _, x in g:GetDescendants() do
			if x:IsA("BasePart") then
				x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch = true, false, false, false
				x.Transparency = math.max(x.Transparency, 0.55)
				x.Color = x.Color:Lerp(B.hex(d.color), 0.5)
			elseif x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Humanoid") or x:IsA("BillboardGui") then
				x:Destroy()
			end
		end
		g.Parent = folder
		ghosts[i] = g
	end
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		local t = os.clock() - t0
		if t > d.dur or not root then
			conn:Disconnect()
			for _, g in ghosts do g:Destroy() end
			return
		end
		for i, g in ghosts do
			local ang = i / d.count * math.pi * 2
			local pos = root.Position + V(math.cos(ang) * 5, 0, math.sin(ang) * 5)
			g:PivotTo(CFrame.lookAt(pos, pos + root.CFrame.LookVector) * CFrame.Angles(0, math.sin(t * 9 + i) * 0.6, 0))
		end
	end)
end

function H.vortex(d)
	if Kits.quiet(d.color) then return end
	for k = 0, 2 do
		task.delay(k * 0.25, function() ring(d.pos, d.radius * (1 - k * 0.25), d.color, 0.5) end)
	end
	local p = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(18, 3, 3), Color = d.color, Material = "Neon", Transparency = 0.4,
		CFrame = CFrame.new(d.pos + V(0, 6, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
	tween(p, d.dur, { Size = V(24, 12, 12), Transparency = 1, CFrame = p.CFrame * CFrame.Angles(math.pi * 4, 0, 0) })
	Debris:AddItem(p, d.dur + 0.1)
	shake(0.5, 0.6)
end

-- Every warning on the floor is this one drawing, on every floor and for whoever makes it: a flat dark red round with a black edge and a white line in
-- it, and a brighter red that fills it from the middle. When it is full, it lands. Nothing a player does is ever drawn with that edge.
local DANGER = { dark = "5A0610", fill = "D0141F", white = "F2EFE6", ink = "000000" }
local function danger(at, radius, dur)
	local base = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	local function round(r, h, color)
		return fxPart({ Shape = Enum.PartType.Cylinder, Size = V(h, r * 2, r * 2), Color = color, Material = "SmoothPlastic", CFrame = base })
	end
	local edge = math.clamp(radius * 0.05, 0.25, 0.6)
	local list = { round(radius + edge, 0.06, DANGER.ink), round(radius, 0.1, DANGER.white), round(radius - edge * 0.6, 0.14, DANGER.dark) }
	local fill = round(0.3, 0.18, DANGER.fill)
	tween(fill, dur, { Size = V(0.18, (radius - edge * 0.6) * 2, (radius - edge * 0.6) * 2) }, Enum.EasingStyle.Linear)
	table.insert(list, fill)
	for _, p in list do Debris:AddItem(p, dur) end
end
local function dangerLine(from, to, wide, dur)
	local len, at = (to - from).Magnitude, CFrame.lookAt(from, to)
	local function strip(w, h, color) return fxPart({ Size = V(w, h, len), Color = color, Material = "SmoothPlastic", CFrame = at * CFrame.new(0, 0, -len / 2) }) end
	local list = { strip(wide + 0.5, 0.06, DANGER.ink), strip(wide + 0.2, 0.1, DANGER.white), strip(wide, 0.14, DANGER.dark) }
	local fill = strip(wide, 0.18, DANGER.fill)
	fill.Size, fill.CFrame = V(wide, 0.18, 0.1), at
	tween(fill, dur, { Size = V(wide, 0.18, len), CFrame = at * CFrame.new(0, 0, -len / 2) }, Enum.EasingStyle.Linear)
	table.insert(list, fill)
	for _, p in list do Debris:AddItem(p, dur) end
end

local under = RaycastParams.new()
under.FilterType, under.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
function H.telegraph(d)
	-- the attacker winds up in time with its warning
	if d.model and not Creatures.windup(d.model, d.dur) and d.model:FindFirstChild("UpperTorso") then
		FX.poses.track(d.model)
		FX.poses.play(d.model, "foe_strike", d.dur / 0.7)
	end
	local body = d.kind ~= "line" and drawn(d.model)
	if body then
		Ink.slash(body, d.dur)
	end
	if d.kind == "line" then
		for _, s in d.fan or {} do H.telegraph({ kind = "line", from = s.from, to = s.to, dur = d.dur }) end
		if d.fan then return end
		dangerLine(d.from, d.to, 0.5, d.dur)
	else
		local tall = d.model and Creatures.body(d.model) -- a sculpted one: its root is at its feet (the server's is halfway up it)
		local floor = tall and tall.PrimaryPart.Position.Y + 0.1 or d.pos.Y - 2.4
		local skip = { workspace:FindFirstChild("Enemies"), folder }
		for _, pl in Players:GetPlayers() do if pl.Character then table.insert(skip, pl.Character) end end
		under.FilterDescendantsInstances = skip
		local ground = workspace:Raycast(V(d.pos.X, floor + 1.5, d.pos.Z), V(0, -40, 0), under)
		if ground and floor - ground.Position.Y > 1 then floor = ground.Position.Y + 0.1 end -- thrown up in the air as they swing: the warning stays on the floor
		danger(V(d.pos.X, floor, d.pos.Z), d.radius, d.dur)
	end
end

-- Itchy: the clock face is the warning, then there are several of him.
function H.zip(d)
	local body = d.model and Creatures.body(d.model)
	if not body then return end
	Ink.clock(body, d.warn)
	FX.sound("ui", 0.5)
	task.delay(d.warn, function()
		local t0 = os.clock()
		if body.PrimaryPart then Ink.dust(body.PrimaryPart.Position, 5, 0.7, 2.6) end
		while os.clock() - t0 < d.dur and body:IsDescendantOf(workspace) do
			Ink.echo(body)
			task.wait(0.11)
		end
	end)
end

-- A word off the panels, over somebody's head. over: the part it goes with; up: how far above its middle.
local function shout(over, up, text, color, size, dur)
	local bb = S.new("BillboardGui", { Size = UDim2.fromScale(size * 2.65, size), StudsOffsetWorldSpace = V(0, up, 0), StudsOffset = V(0, 0, 3), LightInfluence = 0,
		Adornee = over, Parent = folder })
	local word = S.new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, FontFace = S.COMIC, TextScaled = true,
		TextColor3 = B.hex(color), Rotation = math.random(-7, 7), Parent = bb })
	S.new("UIStroke", { Thickness = 4, Color = S.C.ink, Parent = word })
	Debris:AddItem(bb, dur)
	return word
end

-- Cans landed one: the burst and the word off the panel, and, if it was you, the calendar.
local function calendar()
	local gui = S.new("ScreenGui", { Name = "NextWeek", ResetOnSpawn = false, DisplayOrder = 20, Parent = player.PlayerGui })
	local page = S.new("Frame", { Size = UDim2.fromOffset(112, 128), Position = UDim2.fromScale(0.74, 0.38), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = S.C.paper, BorderSizePixel = 0, Rotation = -4, Parent = gui }, { S.border(S.C.ink, 4) })
	S.new("TextLabel", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = S.C.danger, BorderSizePixel = 0, Text = "MONDAY", FontFace = S.COMIC,
		TextSize = S.SIZE.title, TextColor3 = S.C.white, Parent = page })
	local day = S.new("TextLabel", { Size = UDim2.new(1, 0, 1, -44), Position = UDim2.fromOffset(0, 40), BackgroundTransparency = 1, Text = "13",
		FontFace = S.COMIC, TextScaled = true, TextColor3 = S.C.ink, Parent = page })
	Debris:AddItem(gui, 1.7)
	task.delay(0.45, function() -- a week goes by
		day.Text, page.Rotation = "20", 5
		S.tween(page, 0.2, { Rotation = 2 })
		FX.sound("ui", 0.6)
	end)
end
function H.clocked(d)
	Ink.hit(d.pos, 5)
	local char = d.player and d.player.Character
	local root, hum = char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	shout(root, 3.6, "CLOCK!", "BEBEC4", 3.4, 0.8) -- it goes with whoever was hit: they are on the move. (Full white blooms out here.)
	FX.sound("slam", 0.7)
	if d.player ~= player then return end
	-- Thrown, but only as far as there is room: pushed on into a rock, the physics fires you off it into the sky. And on your feet.
	local ps = RaycastParams.new()
	ps.FilterType, ps.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { char, folder, workspace:FindFirstChild("Enemies") or char }
	local wall = workspace:Spherecast(root.Position, 1.2, d.dir * (d.speed * 0.35 + 3), ps)
	local dur = wall and math.min(0.35, (wall.Distance - 2) / d.speed) or 0.35
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	task.delay(1.2, function() if hum.Parent then hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true) end end)
	if dur > 0.03 then FX.impulse(d.dir, d.speed, dur) end
	shake(0.9, 0.35)
	calendar()
end

------------------------------------------------------------------ Eggs and Biscuits (server/Enemies ringUp and bake)
local PURPLE, ORANGE = "8A48DC", "E05A00"
local function rootOf(model) return model and model:FindFirstChild("HumanoidRootPart") end
function H.ring(d) -- the timer goes off
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "ring")
	local word = shout(root, 8, "RIIIING", PURPLE, 3, d.dur)
	for i = 1, 6 do
		task.delay((i - 1) * d.dur / 6, function()
			word.Rotation = i % 2 == 0 and 6 or -6
			FX.sound("ui", 0.5)
		end)
	end
end
function H.copyin(d) -- and here he is: a flat purple shape first, then himself
	local root = rootOf(d.model)
	if not root then return end
	highlight(d.model, PURPLE, 0.45, 0)
	Ink.dust(root.Position, 4, 0.9, 2.6)
end
function H.copygone(d)
	for i = -1, 1 do Ink.smoke(d.pos + V(i * 1.2, i * i * 1.5, 0), 1.5) end
	sparks(d.pos, PURPLE, 14, 26)
end
function H.fumble(d) -- the timer is knocked out of his hand, and the rest of him was never here
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "fumble")
	shout(root, 8, "FWANK!", "B4203A", 3, 0.9)
	FX.sound("slam", 0.5)
end

------------------------------------------------------------------ Crowbar and Sawbuck (server/Enemies guard and skip)
local guards = {} -- model -> the red line round him while the bar is up
function H.guard(d)
	if not rootOf(d.model) then return end
	Creatures.play(d.model, "guard")
	guards[d.model] = highlight(d.model, "FF2038", d.dur + 0.3, 1)
	FX.sound("ui", 0.6)
end
function H.guardend(d)
	if not d.model then return end
	Creatures.play(d.model, "rest")
	if guards[d.model] then guards[d.model]:Destroy() guards[d.model] = nil end
end
function H.parry(d) -- batted back
	local root = rootOf(d.model)
	Ink.hit(d.pos, 3.4)
	sparks(d.pos, "FFD9A0", 10, 30)
	FX.sound("slam", 0.45)
	if not root then return end
	Creatures.play(d.model, "parry")
	shout(root, 8, "FWAM!", "FF2038", 3, 0.5)
end

function H.skip(d) -- another time altogether: it opens out from him, and shuts again when you land (H.skipped)
	local body = d.model and Creatures.body(d.model)
	if d.model then Creatures.play(d.model, "skip") end
	FX.sound("slam", 0.6)
	if not table.find(d.who, player) then
		for i = -1, 1 do Ink.smoke(d.pos + V(i * 2.5, 1, 0), 2.4) end
		return
	end
	shake(0.5, 0.25)
	local foot = CFrame.new(body and body.PrimaryPart and body.PrimaryPart.Position or d.pos)
	local sand, moveSand = Ink.place("desert", foot, 0.02)
	local sky, moveSky = Ink.place("moons", foot, 0.02)
	if not sand or not sky then return end
	local t0, conn = os.clock(), nil
	conn = RunService.PreRender:Connect(function()
		local k = os.clock() - t0
		local s = k < d.dur and 1 - (1 - math.min(k / 0.22, 1)) ^ 3 or 1 - (k - d.dur) / 0.15
		if s <= 0.02 and k > d.dur then
			conn:Disconnect()
			Ink.clear(sand) Ink.clear(sky)
			return
		end
		s = math.max(s, 0.02)
		moveSand(foot * CFrame.new(0, 0.4, 0), s) -- over the floor's own tiles
		moveSky(foot * CFrame.Angles(0, k * 0.12, 0), s)
	end)
end
function H.skipped(d)
	Ink.smoke(d.pos, 1.6)
	Ink.dust(d.to, 4, 0.8, 2.4)
	FX.sound("ui", 0.5)
end


------------------------------------------------------------------ Clover and Die (server/Enemies riddle and jump, server/Combat lucky)
-- Clover's luck: four leaves over his head, turning. Each big blow that misses him knocks one off.
local luck = {} -- model -> { n, leaves = { { parts, move, off } } }
function H.leaves(d)
	local L = luck[d.model]
	if L then
		L.n = d.n
		for _, q in L.leaves do q.off = nil end
		return
	end
	if not rootOf(d.model) then return end
	L = { n = d.n, leaves = {} }
	for i = 1, 4 do
		local parts, move = Ink.place("leaf", CFrame.new(rootOf(d.model).Position), 0.01)
		if not parts then return end
		L.leaves[i] = { parts = parts, move = move }
	end
	luck[d.model] = L
	local conn
	conn = RunService.PreRender:Connect(function()
		local root, hum = rootOf(d.model), d.model:FindFirstChildOfClass("Humanoid")
		if not root or not d.model.Parent or not hum or hum.Health <= 0 then
			conn:Disconnect()
			for _, q in L.leaves do Ink.clear(q.parts) end
			luck[d.model] = nil
			return
		end
		local t = os.clock()
		local at = root.Position + V(0, 5.6 + 0.15 * math.sin(t * 3), 0)
		local cam = workspace.CurrentCamera.CFrame.Position
		local face = CFrame.lookAt(at, V(cam.X, at.Y, cam.Z)) * CFrame.Angles(0, 0, math.sin(t * 1.6) * 0.35)
		for i, q in L.leaves do
			local stem = face * CFrame.Angles(0, 0, (i - 0.5) * math.pi / 2)
			if i <= L.n then q.off = nil q.move(stem, 0.8) continue end
			q.off = q.off or { t = t, cf = stem }
			local k = t - q.off.t
			local s = 1 - math.clamp((k - 0.5) / 0.3, 0, 1)
			q.move(CFrame.new(math.sin(k * 7) * 0.8, 1.2 * k - 5 * k * k, 0) * q.off.cf * CFrame.Angles(0, 0, k * 4), math.max(0.01, 0.8 * s))
		end
	end)
end
function H.lucky(d) -- it happened to miss
	local root = rootOf(d.model)
	if not root then return end
	if luck[d.model] then luck[d.model].n = d.n end
	Creatures.play(d.model, "lucky")
	Ink.dust(root.Position, 3, 0.6, 2)
	FX.sound("ui", 0.6)
	shout(root, 8.4, d.n > 0 and "LUCKY!" or "OUT OF LUCK!", d.n > 0 and "2FC23C" or "B4203A", 2.2, 0.7)
end
function H.jig(d) -- the balls go round him, faster and faster (01324)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "jig")
	shout(root, 8.4, "?", PURPLE, 3, d.dur)
	FX.sound("ui", 0.5)
	local list, looks = {}, { "ball1", "ball2", "ball3", "ball5" }
	for i = 1, d.n do
		local parts, move = Ink.place(looks[i % 4 + 1], root.CFrame, 0.01)
		if parts then table.insert(list, { parts = parts, move = move, a = i / d.n * math.pi * 2 }) end
	end
	local t0, conn = os.clock(), nil
	conn = RunService.PreRender:Connect(function()
		local k = (os.clock() - t0) / d.dur
		if k >= 1 or not root.Parent then
			conn:Disconnect()
			for _, q in list do Ink.clear(q.parts) end
			return
		end
		for _, q in list do
			local a = q.a + k * k * 9
			local out = 3.6 + 0.8 * k
			q.move(CFrame.new(root.Position + V(math.cos(a) * out, 0.6 * math.sin(a * 2 + k * 6), math.sin(a) * out)) * CFrame.Angles(0, -a * 2, 0), math.max(0.01, math.min(k * 6, 1) * 0.9))
		end
	end)
end

------------------------------------------------------------------ Fin and Trace (server/Enemies foresee and follow)
--[[ A trail, as the comic draws them (01203, 01230): a thick wavering rope of one colour with a darker edge. n: the most points it can have. Returns
draw(points, t), which strings it along them, and clear(). ]]
local function rope(n, color, edge)
	local base = fxPart({ Size = V(0.1, 0.1, 0.1), Transparency = 1, CFrame = CFrame.new(0, 0, 0) })
	local knots, runs = {}, {}
	for i = 1, n do
		knots[i] = Instance.new("Attachment")
		knots[i].Parent = base
	end
	for i = 1, n - 1 do
		runs[i] = {}
		for k, c in { edge, color } do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = knots[i], knots[i + 1]
			b.FaceCamera, b.Segments, b.LightEmission, b.LightInfluence, b.Brightness = true, 6, 0, 0, 0.6 -- any brighter and the bloom takes the edge off it
			b.Color, b.Transparency, b.ZOffset, b.Enabled = ColorSequence.new(B.hex(c)), NumberSequence.new(k == 1 and 0.1 or 0.05), k == 1 and 0 or 0.12, false
			b.Parent = base
			runs[i][k] = b
		end
	end
	local function draw(points, t)
		local m = math.min(#points, n)
		if points[1] then base.CFrame = CFrame.new(points[1]) end
		for i = 1, m do
			local on = points[math.min(i + 1, m)] - points[math.max(i - 1, 1)]
			on = on.Magnitude > 0.05 and on.Unit or V(1, 0, 0)
			knots[i].WorldCFrame = CFrame.fromMatrix(points[i] + V(0, 0.25 * math.sin(i * 1.7 + t * 2), 0), on, math.abs(on.Y) > 0.95 and V(1, 0, 0) or V(0, 1, 0))
		end
		local function wide(i) return (1.5 + 0.3 * math.sin(i * 2.3 + t * 1.5) + 0.2 * math.sin(i * 5.1)) * math.min(1, 0.25 + (i - 1) * 0.3) end
		for i, pair in runs do
			local on = i < m
			for k, b in pair do
				b.Enabled = on
				if on then
					local extra = k == 1 and 0.45 or 0
					b.Width0, b.Width1 = wide(i) + extra, wide(i + 1) + extra
					local c = (points[i + 1] - points[i]).Magnitude / 3
					b.CurveSize0, b.CurveSize1 = c, c
				end
			end
		end
	end
	return draw, function() base:Destroy() end
end
local pasts = {} -- model -> stop: whoever Trace is following
function H.past(d)
	local root, who = rootOf(d.model), d.who and rootOf(d.who)
	if pasts[d.model] then pasts[d.model]() end
	if not root or not who then return end
	Creatures.play(d.model, "trace")
	highlight(d.who, "E02020", d.dur)
	shout(who, 4.6, "YOUR TRAIL!", "E02020", 2.4, 1.2)
	FX.sound("ui", 0.5)
	local t0, path = os.clock(), {}
	for _, q in d.seed do table.insert(path, { t = t0 - q[1], pos = q[2] }) end
	local draw, clear = rope(28, "D92A2A", "7E0000")
	local conn
	local function stop()
		if pasts[d.model] ~= stop then return end
		pasts[d.model] = nil
		conn:Disconnect()
		clear()
	end
	pasts[d.model] = stop
	conn = RunService.PreRender:Connect(function()
		local t = os.clock()
		if t - t0 > d.dur + 0.5 or not root.Parent or not who.Parent then stop() return end
		if #path == 0 or t - path[#path].t > 0.1 then table.insert(path, { t = t, pos = who.Position }) end
		while path[1] and t - path[1].t > d.keep do table.remove(path, 1) end
		local points = {}
		for _, q in path do
			local last = points[#points]
			if not last or (last - q.pos).Magnitude > 0.9 then table.insert(points, q.pos) end
		end
		table.insert(points, who.Position)
		while #points > 28 do table.remove(points, 1) end
		draw(points, t)
	end)
end
function H.pastend(d)
	if pasts[d.model] then pasts[d.model]() end
	Creatures.play(d.model, "rest")
end
function H.swat(d)
	if rootOf(d.model) then Creatures.play(d.model, "swat") end
end
function H.felt(d) -- hit there and then, felt here and now
	Ink.hit(d.pos, 3)
	local r = d.who and rootOf(d.who)
	if r then Ink.hit(r.Position, 3.4) end
	FX.sound("slam", 0.6)
	shake(0.35, 0.2)
end
function H.future(d)
	local root, who = rootOf(d.model), d.who and rootOf(d.who)
	if not root or not who then return end
	Creatures.play(d.model, "scent")
	task.delay(d.dur - d.dash, function() if d.model.Parent then Creatures.play(d.model, "lunge") end end)
	H.telegraph({ kind = "circle", pos = d.to + V(0, 2.5, 0), radius = d.radius, dur = d.dur })
	FX.sound("ui", 0.45)
	local draw, clear = rope(14, "FF8A3C", "C24A00")
	local t0, conn = os.clock(), nil
	local to = d.to + V(0, 3, 0)
	conn = RunService.PreRender:Connect(function()
		local t = os.clock()
		local k = (t - t0) / d.dur
		if k >= 1 or not who.Parent then conn:Disconnect() clear() return end
		local from, points = who.Position, {}
		local far = (to - from).Magnitude
		local n = math.clamp(math.ceil(far / 2), 2, 13)
		local out = math.min(1, k / 0.25) -- it runs on ahead of you
		for i = 0, n do
			local u = i / n * out
			points[i + 1] = from:Lerp(to, u) + V(0, 0.5 * math.sin(u * 7 + t * 3) * math.sin(u * math.pi), 0)
		end
		draw(points, t)
	end)
end
function H.bite(d)
	Ink.hit(d.pos + V(0, 3, 0), 4.5)
	Ink.dust(d.pos + V(0, 1, 0), 4, 1, 4)
	FX.sound("slam", 0.5)
	shake(0.35, 0.2)
end

------------------------------------------------------------------ Doze and Stitch
-- Hits that haven't got to Doze yet: they hang about him as dots, and the number comes up when each one lands (server/Combat).
local waiting = {}
function H.late(d)
	local root = rootOf(d.model)
	if not root or (waiting[d.model] or 0) >= 9 then return end
	waiting[d.model] = (waiting[d.model] or 0) + 1
	local a = math.random() * math.pi * 2
	local word = shout(root, math.random(-2, 4), ". . .", "F2F2F4", 1.5, d.dur)
	word.Parent.StudsOffset = V(math.cos(a) * 3.2, math.sin(a) * 1.2, 3)
	TweenService:Create(word.Parent, TweenInfo.new(d.dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { StudsOffset = V(0, 0, 3) }):Play()
	FX.sound("hit", 0.12)
	task.delay(d.dur, function() waiting[d.model] = waiting[d.model] > 1 and waiting[d.model] - 1 or nil end)
end
function H.mend(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "sew")
	shout(root, 7.5, "HIT THE EFFIGY!", "FFE600", 2.4, 1.6)
	FX.sound("ui", 0.45)
end
function H.mended(d)
	local root = rootOf(d.model)
	if root then shout(root, 6 + math.random() * 1.5, "+" .. d.n, "5CFF7A", 1.5, 0.45) end
end
function H.gesture(d) if d.model then Creatures.play(d.model, d.move) end end -- somebody you are talking to acts it out
function H.mendend(d) Creatures.play(d.model, "rest") end
function H.torn(d)
	highlight(d.model, "FF3030", 0.12, 0.35)
	Creatures.flinch(d.model)
	Ink.hit(d.pos, 2.2)
end

------------------------------------------------------------------ Matchsticks and Quarters
-- His fires, burning on twos until he puts them out or he is beaten. blaze[model] = { spots, roar(i's place), stop }
local blaze = {}
function H.fires(d)
	local root = rootOf(d.model)
	if not root then return end
	if blaze[d.model] then blaze[d.model].stop() end
	Creatures.play(d.model, "kindle")
	shout(root, 7.5, "MIND THE FIRE!", "FF7A1A", 2.4, 1.2)
	FX.sound("ui", 0.5)
	local list, t0 = {}, os.clock()
	for i, p in d.spots do
		local parts, move = Ink.place("flame", CFrame.new(p), 0.01)
		if parts then list[i] = { pos = p, parts = parts, move = move, seed = i * 1.7, roar = 0 } end
	end
	local B, last, out = { list = list }, -1, nil
	local conn
	function B.stop()
		if conn then conn:Disconnect() conn = nil end
		for _, f in list do Ink.clear(f.parts) end
		if blaze[d.model] == B then blaze[d.model] = nil end
	end
	function B.douse() out = out or os.clock() end
	conn = RunService.PreRender:Connect(function()
		local t = os.clock()
		if not d.model.Parent or t - t0 > 20 then B.stop() return end
		local frame = math.floor(t * 12)
		if frame == last then return end
		last = frame
		local grow = math.min((t - t0) / 0.5, 1) * (out and math.max(0, 1 - (t - out) / 0.35) or 1)
		if out and grow <= 0 then B.stop() return end
		for _, f in list do
			local big = f.roar > t and 1.55 or 1
			local lick = 1 + 0.16 * math.sin(frame * 2.1 + f.seed) + 0.08 * math.sin(frame * 3.7)
			f.move(CFrame.new(f.pos) * CFrame.Angles(0, (frame // 2) * 1.3 + f.seed, 0), V(d.near * 1.05 * big, 2.3 * big * lick, d.near * 1.05 * big) * math.max(grow, 0.02))
		end
	end)
	blaze[d.model] = B
end
function H.roar(d) -- this one next
	local B = blaze[d.model]
	for _, f in B and B.list or {} do if (f.pos - d.pos).Magnitude < 1 then f.roar = os.clock() + d.dur + 0.3 end end
	Creatures.play(d.model, "kindle")
	if not Ink.ring(d.pos, d.radius, d.dur) then H.zone({ pos = d.pos + V(0, 2.8, 0), radius = d.radius, color = "FF7A1A", dur = d.dur }) end
	FX.sound("ui", 0.35)
end
function H.outburst(d)
	Creatures.play(d.model, "burst")
	Ink.dust(d.pos, 5, 0.9, 5)
	Ink.hit(d.pos + V(0, 5, 0), 4)
	FX.sound("slam", 0.6)
	shake(0.35, 0.2)
end
function H.firesout(d)
	local B = blaze[d.model]
	Creatures.play(d.model, d.tidy and "douse" or "rest")
	if not B then return end
	for _, f in B.list do Ink.smoke(f.pos + V(0, 1.5, 0), 2) end
	B.douse()
end
function H.paw(d)
	if not rootOf(d.model) then return end
	Creatures.play(d.model, "paw")
	local len = (d.to - d.from).Magnitude
	local lane = fxPart({ Size = V(d.wide * 1.7, 0.1, 1), Color = "A81414", Material = "SmoothPlastic", Transparency = 0.45, CFrame = CFrame.lookAt(d.from, d.to) * CFrame.new(0, 0.1, -0.5) })
	tween(lane, d.dur * 0.7, { Size = V(d.wide * 1.7, 0.1, len), CFrame = CFrame.lookAt(d.from, d.to) * CFrame.new(0, 0.1, -len / 2) })
	FX.sound("ui", 0.5)
	task.delay(d.dur, function()
		tween(lane, d.run, { Transparency = 1 })
		task.delay(d.run + 0.1, function() lane:Destroy() end)
		local root = rootOf(d.model)
		if not root then return end
		Creatures.play(d.model, "rush")
		FX.sound("slam", 0.4)
		for _ = 1, math.max(1, math.floor(d.run / 0.14)) do
			if not d.model.Parent then return end
			Ink.dust(root.Position, 3, 0.8, 2.5)
			task.wait(0.14)
		end
	end)
end
function H.rushend(d) Creatures.play(d.model, "rest") end

------------------------------------------------------------------ the Condesce
-- What she is holding up, until she throws it (server/Enemies hurl). held[model] = { list of { parts, move, at, size, thrown }, stop }
local held = {}
function H.hurl(d)
	local root = rootOf(d.model)
	if not root then return end
	if held[d.model] then held[d.model].stop() end
	Creatures.play(d.model, "lift")
	shout(root, 9, "KEEP MOVING!", "FF2E8A", 2.4, 1.2)
	FX.sound("ui", 0.5)
	local list, t0, conn = {}, os.clock(), nil
	for i, p in d.spots do
		local parts, move = Ink.place(i % 2 == 0 and "heldblue" or "heldred", CFrame.new(p), 0.01)
		if parts then
			if parts[2] then parts[2].p.Material = Enum.Material.Neon end
			list[i] = { parts = parts, move = move, from = p, at = p, size = 1.9 + (i % 3) * 0.3, turn = CFrame.Angles(i * 1.3, i * 2.1, 0) }
			Ink.dust(p, 3, 0.8, 2)
		end
	end
	local L = { list = list }
	function L.stop()
		if conn then conn:Disconnect() conn = nil end
		for _, c in list do Ink.clear(c.parts) end
		table.clear(list)
		if held[d.model] == L then held[d.model] = nil end
	end
	conn = RunService.PreRender:Connect(function()
		local t = os.clock()
		if not d.model.Parent or t - t0 > 9 or next(list) == nil then L.stop() return end
		for i, c in list do
			local spin = c.turn * CFrame.Angles(t * 0.9, t * 1.3, 0)
			if c.to then -- on its way: up a little and down hard
				local k = (t - c.t) / c.dur
				if k >= 1 then
					Ink.clear(c.parts)
					list[i] = nil
					Ink.dust(c.to, 5, 1.1, c.dropped and 2 or 5)
					if not c.dropped then
						Ink.hit(c.to + V(0, 2, 0), 3)
						FX.sound("slam", 0.45)
						shake(0.3, 0.18)
					end
					continue
				end
				c.move(CFrame.new(c.at:Lerp(c.to, k) + V(0, (c.dropped and 0 or 9) * 4 * k * (1 - k), 0)) * spin * CFrame.Angles(k * 6, 0, 0), c.size)
			else
				local up = math.clamp((t - t0 - (i - 1) * 0.08) / 0.7, 0, 1)
				up = 1 - (1 - up) ^ 3
				c.at = c.from + V(0, up * (6.5 + (i % 2) * 1.8) + 0.35 * math.sin(t * 3 + i * 1.9) * up, 0)
				c.move(CFrame.new(c.at) * spin, c.size * math.max(up, 0.05))
			end
		end
	end)
	held[d.model] = L
end
function H.hurled(d)
	local L = held[d.model]
	local c = L and L.list[d.i]
	if c then c.to, c.t, c.dur = d.to, os.clock(), d.dur end
	if not Ink.ring(d.to, d.radius, d.dur) then H.zone({ pos = d.to + V(0, 2.8, 0), radius = d.radius, color = "FF2E8A", dur = d.dur }) end
	FX.sound("ui", 0.3)
end
function H.hurlend(d) -- whatever she hasn't thrown falls where it was
	if d.off then Creatures.play(d.model, "rest") end
	local L = held[d.model]
	for _, c in L and L.list or {} do
		if not c.to then c.to, c.t, c.dur, c.dropped = c.from, os.clock(), 0.35, true end
	end
end

------------------------------------------------------------------ the Midnight Crew (server/Enemies wit, bombs, heartbeat, holes)
local function feet(root) -- where a boss's feet are
	local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	return root.Position - V(0, root.Size.Y / 2 + (hum and hum.HipHeight or 2), 0)
end
local function disc(at, radius, color, clear, high) -- a flat round on the floor
	return fxPart({ Shape = Enum.PartType.Cylinder, Size = V(high or 0.1, radius * 2, radius * 2), Color = color, Material = "SmoothPlastic", Transparency = clear or 0,
		CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2) })
end
-- Something made of a few plain parts that goes about as one: list of { size, place, colour, shape }. Returns a mover and what clears it away.
local function prop(list, k)
	local parts = {}
	for i, q in list do parts[i] = fxPart({ Size = q[1] * k, Color = q[3], Material = q[5] or "SmoothPlastic", Shape = q[4] or Enum.PartType.Block }) end
	return function(cf) for i, q in list do parts[i].CFrame = cf * (CFrame.new(q[2].Position * k) * q[2].Rotation) end end,
		function() for _, p in parts do p:Destroy() end end, parts
end
-- A round that keeps under a boss's feet until it is told to stop, or he goes. rounds[model] = { floor part, stop }
local rounds = {}
local function unround(model) if rounds[model] then rounds[model].stop() end end
local function round(model, radius, color, clear)
	unround(model)
	local root = rootOf(model)
	if not root then return nil end
	local p, conn = disc(feet(root), radius, color, clear), nil
	local R = { part = p }
	function R.stop()
		conn:Disconnect()
		p:Destroy()
		if rounds[model] == R then rounds[model] = nil end
	end
	conn = RunService.PreRender:Connect(function()
		if not model.Parent or not root.Parent then R.stop() return end
		p.CFrame = CFrame.new(feet(root) + V(0, 0.08, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	end)
	rounds[model] = R
	return R
end

function H.wit(d)
	local root = rootOf(d.model)
	if not root then return end
	if d.first then
		Creatures.play(d.model, "wait")
		round(d.model, d.radius, "D8D4E0", 0.68)
	end
	shout(root, 8, d.first and "WAIT FOR IT..." or "...WAIT FOR IT...", "E8E4F0", 2.6, 0.7)
	FX.sound("ui", 0.4)
end
function H.witcue(d)
	local root = rootOf(d.model)
	if not root then return end
	local R = rounds[d.model] or round(d.model, d.radius, "D8D4E0", 0.68)
	R.part.Color, R.part.Transparency = B.hex("C01018"), 0.45
	shout(root, 8.5, "HATE TO CUT AND RUN!", "FF3030", 3.6, d.dur + 0.5)
	Creatures.play(d.model, "rest")
	Creatures.windup(d.model, d.dur)
	Strife.sound("snap", 0.5, 1.4)
	task.delay(d.dur, function()
		if rounds[d.model] ~= R then return end -- he lost his place
		unround(d.model)
		local at = root.Position + V(0, 1, 0)
		local blade = disc(at, 2, "FFFFFF", 0.1, 0.12) -- one flat slice, at neck height
		tween(blade, 0.1, { Size = V(0.12, d.radius * 2, d.radius * 2) })
		task.delay(0.1, tween, blade, 0.16, { Transparency = 1, Size = V(0.02, d.radius * 2.1, d.radius * 2.1) })
		Debris:AddItem(blade, 0.3)
		local a0 = math.random() * math.pi
		for i = 0, 2 do
			local out = V(math.cos(a0 + i * 1.05), 0, math.sin(a0 + i * 1.05)) * d.radius
			Ink.cut(at - out + V(0, i * 0.5, 0), at + out + V(0, 1 - i * 0.5, 0), 1.7)
		end
		FX.sound("slam", 0.5)
		Strife.sound("snap", 0.6, 0.7)
		shake(0.4, 0.2)
	end)
end
function H.witoff(d)
	unround(d.model)
	Creatures.play(d.model, "rest")
	local root = rootOf(d.model)
	if root then shout(root, 8, "DANG IT. NOT YET.", "BEBEC4", 2.6, 1) end
end

-- His bombs (01192): three sticks taped together and a clock on them.
local STICK, TIN, FACE, HAND = "8E8E96", "3A3A40", "F0F0F0", "111111"
local ROD, FLAT = Enum.PartType.Cylinder, CFrame.Angles(0, math.pi / 2, 0)
local BOMB = {
	{ V(1.9, 0.5, 0.5), CFrame.new(0, 0.25, 0.24), STICK, ROD }, { V(1.9, 0.5, 0.5), CFrame.new(0, 0.25, -0.24), STICK, ROD }, { V(1.9, 0.5, 0.5), CFrame.new(0, 0.64, 0), STICK, ROD },
	{ V(0.3, 1.05, 1.08), CFrame.new(0, 0.42, 0), TIN },
	{ V(0.26, 1.1, 1.1), CFrame.new(0, 0.62, -0.62) * FLAT, TIN, ROD }, { V(0.3, 0.9, 0.9), CFrame.new(0, 0.62, -0.64) * FLAT, FACE, ROD },
	{ V(0.07, 0.4, 0.06), CFrame.new(0, 0.76, -0.8), HAND }, { V(0.3, 0.07, 0.06), CFrame.new(0.12, 0.62, -0.8), HAND },
}
local function boom(at, radius)
	if not Ink.hit(at + V(0, 2, 0), radius * 0.75) then flash(at, "FFB347", radius) end
	local r = disc(at + V(0, 0.1, 0), 1, "FF9A3C", 0.25)
	tween(r, 0.22, { Size = V(0.1, radius * 2, radius * 2), Transparency = 1 })
	Debris:AddItem(r, 0.25)
	for i = 1, 3 do
		local a = i * 2.1 + math.random()
		Ink.smoke(at + V(math.cos(a) * radius * 0.3, 1.5 + i * 0.7, math.sin(a) * radius * 0.3), radius * 0.3)
	end
	Ink.dust(at, 5, 1.2, radius * 0.6)
	FX.sound("slam", 0.7)
	shake(0.4, 0.22)
end
function H.bombs(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.windup(d.model, d.dur)
	shout(root, 5.5, "I BROUGHT BOMBS!", "FFE600", 2.4, 1.1)
	FX.sound("ui", 0.5)
end
function H.bomb(d)
	local root = rootOf(d.model)
	if not root then return end
	local move, clear, parts = prop(BOMB, 1)
	local from, t0, conn, ticks = root.Position + V(0, 2, 0), os.clock(), nil, 0
	Creatures.windup(d.model, 0.12)
	if not Ink.ring(d.to, d.radius, d.fly + d.fuse) then H.zone({ pos = d.to + V(0, 2.8, 0), radius = d.radius, color = "FF7A1A", dur = d.fly + d.fuse }) end
	local spin = math.random() * 6
	conn = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		if t >= d.fly + d.fuse then conn:Disconnect() clear() boom(d.to, d.radius) return end
		local k = math.min(t / d.fly, 1)
		local left = d.fly + d.fuse - t
		local beat = k == 1 and math.floor(t / (left > 0.6 and 0.22 or 0.1)) or 0
		if beat ~= ticks then
			ticks = beat
			parts[6].Color = B.hex(beat % 2 == 0 and FACE or "FF2A2A")
			if beat % 2 == 0 then Strife.sound("tick", 0.25, 1.3) end
		end
		local hop = k == 1 and math.abs(math.sin(t * 24)) * 0.12 or 0
		move(CFrame.new(from:Lerp(d.to, k) + V(0, math.sin(k * math.pi) * 9 + hop, 0)) * CFrame.Angles(k < 1 and k * 9 or 0, spin, 0))
	end)
end
function H.hatbomb(d) -- under his hat (01258)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "lost")
	shout(root, 5.8, "WHERE'D THE LAST ONE GO?", "FFE600", 2.8, d.dur * 0.55)
	local R = round(d.model, d.radius, "C01018", 0.7)
	local body = Creatures.body(d.model)
	local head = body and body:FindFirstChild("head", true) or root
	local k = head.Size.Y / 3.2
	local move, clear, parts = prop({ { V(1.7, 0.55, 1.1), CFrame.new(), "A8A494" }, { V(0.16, 0.6, 1.16), CFrame.new(-0.35, 0, 0), TIN }, { V(0.16, 0.6, 1.16), CFrame.new(0.35, 0, 0), TIN },
		{ V(0.24, 0.24, 0.24), CFrame.new(0, 0.05, -0.6), "FF2A2A", Enum.PartType.Ball, "Neon" } }, k)
	local t0, said, conn = os.clock(), false, nil
	conn = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		if rounds[d.model] ~= R or not head.Parent or t > d.dur + 0.4 then conn:Disconnect() clear() return end
		if t > d.dur * 0.6 and not said then said = true shout(root, 5.8, "OH.", "FF3030", 3, d.dur * 0.4) end
		local on = math.floor(t / (t > d.dur * 0.6 and 0.08 or 0.2)) % 2 == 0
		parts[4].Color = B.hex(on and "FF2A2A" or "400000")
		R.part.Transparency = on and 0.6 or 0.78
		move(head.CFrame * CFrame.new(0, head.Size.Y * 0.16, 0))
	end)
end
function H.hatgone(d)
	unround(d.model)
	Creatures.play(d.model, "rest")
	local root = rootOf(d.model)
	if not root then return end
	boom(feet(root), d.radius)
	Creatures.flinch(d.model, 2)
	shout(root, 5.8, "FOUND IT", "FFE600", 2.4, 1.6)
end

-- A beat of his heart going out along the floor: a ring of blocks that travels.
local BLOCKS = 26
local missed = {} -- model -> how often he has been stopped; a beat that was wound up before the last of them doesn't come
local function pulse(at, speed, reach, color)
	local dur = reach / speed
	for i = 1, BLOCKS do
		local cf = CFrame.new(at) * CFrame.Angles(0, i / BLOCKS * math.pi * 2, 0)
		local function wide(r) return 2 * math.pi * r / BLOCKS * 1.04 end
		local p = fxPart({ Size = V(0.4, 1, 1.5), Color = color, Material = "SmoothPlastic", CFrame = cf * CFrame.new(0, 0.3, -1) })
		tween(p, dur, { Size = V(wide(reach), 0.8, 1.5), CFrame = cf * CFrame.new(0, 0.3, -reach) }, Enum.EasingStyle.Linear)
		task.delay(dur, tween, p, 0.12, { Transparency = 1 })
		Debris:AddItem(p, dur + 0.15)
	end
end
function H.beat(d)
	local root = rootOf(d.model)
	if not root then return end
	local then_ = missed[d.model]
	Creatures.windup(d.model, d.dur)
	if not Ink.ring(d.pos, 6, d.dur) then H.zone({ pos = d.pos + V(0, 2.8, 0), radius = 6, color = "BD2438", dur = d.dur }) end
	task.delay(d.dur, function()
		if missed[d.model] ~= then_ or not root.Parent then return end
		for i, c in { "D81E34", "8E1022" } do
			task.delay((i - 1) * d.gap, function()
				pulse(d.pos, d.speed, d.reach, c)
				shout(root, 9 + i * 1.2, i == 1 and "LUB" or "DUB", "FF3A50", 2.6, 0.5)
				FX.sound("slam", i == 1 and 0.6 or 0.4)
				Strife.sound("bass", 0.5, i == 1 and 0.9 or 0.75)
			end)
		end
		Ink.dust(d.pos, 6, 1.4, 5)
		shake(0.45, 0.25)
	end)
end
function H.beatoff(d)
	missed[d.model] = (missed[d.model] or 0) + 1
	task.delay(3, function() if not d.model.Parent then missed[d.model] = nil end end)
	local root = rootOf(d.model)
	if root then shout(root, 9, "SKIPPED A BEAT", "BEBEC4", 2.6, 1) end
end

-- Droog's holes: a black hole, a pale rim so it shows on a dark floor, and two cracks. shots[model] = what clears them.
local GUN = { -- held out level: 01232_1
	{ V(0.32, 0.5, 2), CFrame.new(0, 0, -0.6), "1C1C22" }, { V(0.16, 0.16, 1.6), CFrame.new(0, 0.08, -2.3), "3A3A42" }, { V(0.26, 1.1, 0.42), CFrame.new(0, -0.7, -0.9) * CFrame.Angles(0.25, 0, 0), "2A2A32" },
	{ V(0.24, 0.42, 1.1), CFrame.new(0, -0.12, 0.9), "2A2A32" }, { V(0.2, 0.2, 0.2), CFrame.new(0, 0.34, -1.3), "3A3A42" },
}
local shots = {}
function H.holes(d)
	local root = rootOf(d.model)
	if not root then return end
	if shots[d.model] then shots[d.model]() end
	Creatures.play(d.model, "aim")
	shout(root, 8, "FIND A CLEAN SPOT", "E8E4F0", 3.6, 1.6)
	if not Ink.ring(d.pos, d.radius, d.warn) then H.zone({ pos = d.pos + V(0, 2.8, 0), radius = d.radius, color = "BD2438", dur = d.warn }) end
	local parts, at, conn, over = {}, {}, nil, false
	local body = Creatures.body(d.model)
	local fore = body and body:FindFirstChild("foreR", true)
	local k = body and body:GetExtentsSize().Y / 11 or 1
	local move, clear = prop(GUN, k)
	local function muzzle()
		local flat = V(d.pos.X, root.Position.Y, d.pos.Z)
		local hand = fore and (fore.CFrame * CFrame.new(0, -fore.Size.Y * 0.4, 0)).Position or root.Position + V(0, 1, 0)
		return CFrame.lookAt(hand, V(flat.X, hand.Y, flat.Z))
	end
	local function stop()
		if over then return end
		over = true
		conn:Disconnect()
		clear()
		for _, p in parts do tween(p, 0.4, { Transparency = 1 }) Debris:AddItem(p, 0.42) end
		if shots[d.model] == stop then shots[d.model] = nil end
	end
	shots[d.model] = stop
	conn = RunService.PreRender:Connect(function()
		if not d.model.Parent or not root.Parent then stop() return end
		move(muzzle())
	end)
	for _, c in d.clean do -- the clean places, in the green of everything here that is good for you
		local p = disc(c + V(0, 0.05, 0), 0.5, "9BFF3C", 0.5)
		tween(p, 0.3, { Size = V(0.1, d.clear * 2, d.clear * 2) })
		table.insert(parts, p)
	end
	task.spawn(function()
		local n = 46
		for i = 1, n do -- spread evenly, like seeds in a flower, and none where it is clean
			if over then return end
			local r, a = math.sqrt((i - 0.4) / n) * (d.radius - 0.8), i * 2.39996
			local p = d.pos + V(math.cos(a) * r, 0, math.sin(a) * r)
			local free = true
			for _, c in d.clean do if (c - p).Magnitude < d.clear + 0.9 then free = false end end
			if free then
				local big = 0.65 + (i % 3) * 0.14
				table.insert(at, p)
				table.insert(parts, disc(p + V(0, 0.05, 0), big * 1.3, "D8D4DC", 0.1))
				table.insert(parts, disc(p + V(0, 0.09, 0), big, "08080A"))
				table.insert(parts, fxPart({ Size = V(big * 4.2, 0.08, 0.13), Color = "D8D4DC", Material = "SmoothPlastic", Transparency = 0.1, CFrame = CFrame.new(p + V(0, 0.06, 0)) * CFrame.Angles(0, i * 1.7, 0) }))
			end
			if i % 3 == 0 then task.wait(d.warn * 0.5 / (n / 3)) end
		end
	end)
	task.delay(d.warn, function()
		local t0, i = os.clock(), 0
		while not over and os.clock() - t0 < d.dur do
			i += 1
			local to = at[math.random(math.max(#at, 1))] or d.pos
			local cf = muzzle()
			local from = (cf * CFrame.new(0, 0.08 * k, -3.2 * k)).Position
			local ln = to - from
			local p = fxPart({ Size = V(0.14, 0.14, ln.Magnitude), Color = "FFF2B0", Material = "Neon", CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -ln.Magnitude / 2) })
			Debris:AddItem(p, 0.05)
			if i % 2 == 1 then Ink.hit(from, 1.6 * k) end
			if i % 3 == 0 then Ink.dust(to, 2, 0.6, 1.2) end
			Strife.sound("shot", 0.3, 1.2)
			if i % 4 == 0 then shake(0.15, 0.1) end
			task.wait(0.06)
		end
		Creatures.play(d.model, "rest")
		task.wait(0.4)
		stop()
	end)
end
function H.holesoff(d)
	if shots[d.model] then shots[d.model]() end
	Creatures.play(d.model, "rest")
end

------------------------------------------------------------------ Bro, Lil Cal and Snowman (server/Enemies cuts, haunt, lash, rack)
local function lane(from, to, wide, dur, clear) -- a red strip along the floor, out from its near end
	local len, at = (to - from).Magnitude, CFrame.lookAt(from, to)
	local p = fxPart({ Size = V(wide, 0.1, 1), Color = "C01018", Material = "SmoothPlastic", Transparency = clear or 0.4, CFrame = at * CFrame.new(0, 0.1, -0.5) })
	tween(p, dur, { Size = V(wide, 0.1, len), CFrame = at * CFrame.new(0, 0.1, -len / 2) })
	return p
end
local scenes = {} -- model -> { parts, lines }: what he has put on the floor, until it is dealt with
local function scene(model)
	local s = scenes[model]
	if not s then
		s = { parts = {}, lines = {} }
		scenes[model] = s
		task.spawn(function()
			local t0 = os.clock()
			while scenes[model] == s and model.Parent and os.clock() - t0 < 8 do task.wait(0.2) end
			for _, p in s.parts do p:Destroy() end
			if scenes[model] == s then scenes[model] = nil end
		end)
	end
	return s
end
local function clearScene(model)
	local s = scenes[model]
	scenes[model] = nil
	for _, p in s and s.parts or {} do p:Destroy() end
	return s
end

function H.flashstep(d) -- where he was: Lil Cal
	clearScene(d.model)
	local s = scene(d.model)
	Ink.dust(d.pos, 5, 1, 3)
	Strife.sound("spring", 0.35, 0.7)
	if not Creatures.built("lilcal", 1) then return end
	local cal = U.new("lilcal", 1)
	for _, p in cal:GetDescendants() do if p:IsA("BasePart") then p.CanCollide, p.CanQuery, p.CanTouch = false, false, false end end
	cal:PivotTo(CFrame.lookAlong(d.pos, d.look * V(1, 0, 1)))
	cal.Parent = folder
	table.insert(s.parts, cal)
end
function H.cutline(d)
	local root = rootOf(d.model)
	if not root then return end
	local s = scene(d.model)
	table.insert(s.parts, lane(d.from, d.to, d.wide, 0.1, 0.5))
	local len, at = (d.to - d.from).Magnitude, CFrame.lookAt(d.from, d.to)
	table.insert(s.parts, fxPart({ Size = V(0.22, 0.12, len), Color = "FFB27A", Material = "Neon", CFrame = at * CFrame.new(0, 0.16, -len / 2) }))
	table.insert(s.lines, d)
	H.blink({ model = d.model, pos = d.was, to = d.to + (root.Position - feet(root)), color = "111111" })
	Strife.sound("snap", 0.3, 1.6)
end
function H.cutwait(d) Creatures.play(d.model, "shades") end
function H.cutall(d)
	local s = clearScene(d.model)
	for i, l in s and s.lines or {} do
		local a, b = i % 2 == 0 and l.to or l.from, i % 2 == 0 and l.from or l.to
		Ink.cut(a + V(0, 2 + i * 0.6, 0), b + V(0, 2 + i * 0.6, 0), 2.2)
		local p = lane(l.from, l.to, l.wide, 0.01, 0)
		p.Color, p.Material = B.hex("FFFFFF"), Enum.Material.Neon
		tween(p, 0.22, { Size = V(0.1, 0.1, (b - a).Magnitude), Transparency = 1 })
		Debris:AddItem(p, 0.25)
	end
	Strife.sound("snap", 0.7, 0.7)
	FX.sound("slam", 0.45)
	shake(0.4, 0.2)
end
function H.cutoff(d) clearScene(d.model) end

local PINK = "FF6FA8"
function H.haunt(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "limp")
	Strife.sound("kerplunk", 0.4, 0.8)
end
function H.peek(d)
	Ink.smoke(d.from, 2.2)
	Ink.dust(d.to, 4, 0.7, 2)
	Creatures.play(d.model, "rest")
	local root, them = rootOf(d.model), rootOf(d.who)
	if root then shout(root, 4.6, "HEE HEE", PINK, 1.7, d.dur) end
	if them then shout(them, 5.5, "BEHIND YOU", "FF3030", d.who == player.Character and 2.8 or 2, d.dur * 0.8) end
	Creatures.windup(d.model, d.dur)
	Strife.sound("spring", 0.4, 0.6)
end
function H.hug(d)
	Ink.hit(d.pos + V(0, 1, 0), 5)
	FX.sound("slam", 0.5)
	shake(0.3, 0.2)
end
function H.caught(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "limp")
	shout(root, 5, "OH. JUST LIL CAL.", "FFFFFF", 2.6, 1.6)
	Strife.sound("kerplunk", 0.5, 0.8)
	task.delay(d.dur, function() if d.model.Parent then Creatures.play(d.model, "rest") end end)
end
function H.hauntoff(d) Creatures.play(d.model, "rest") end

function H.lash(d)
	local root = rootOf(d.model)
	if not root then return end
	clearScene(d.model)
	local s = scene(d.model)
	table.insert(s.parts, lane(d.from, d.to, d.wide, d.dur * 0.6))
	Creatures.windup(d.model, d.dur)
	FX.sound("ui", 0.4)
	task.delay(d.dur, function()
		if scenes[d.model] ~= s then return end
		clearScene(d.model)
		Ink.cut(d.from + V(0, 3, 0), d.to + V(0, 1, 0), 1.8)
		Ink.hit(d.to + V(0, 1, 0), 3)
		Ink.dust(d.to, 4, 0.9, 3)
		Strife.sound("snap", 0.7, 0.9)
		shake(0.2, 0.12)
	end)
end
function H.lashoff(d) clearScene(d.model) end

local rolling = {} -- model -> what puts her balls away
function H.rack(d)
	local root = rootOf(d.model)
	if not root then return end
	if rolling[d.model] then rolling[d.model]() end
	Creatures.windup(d.model, d.warn)
	shout(root, 9, "BREAK.", "FFFFFF", 3.4, d.warn)
	if not Ink.ring(d.pos, d.radius * 4, d.warn) then H.zone({ pos = d.pos + V(0, 2.8, 0), radius = d.radius * 4, color = "C01018", dur = d.warn }) end
	FX.sound("ui", 0.5)
	local list = {}
	for i, b in d.balls do
		local parts, move = Ink.place("ball" .. i, CFrame.new(b.p), 0.01)
		local p = not parts and fxPart({ Shape = Enum.PartType.Ball, Size = V(1, 1, 1) * d.radius * 2, Color = "FFFFFF", Material = "SmoothPlastic", CFrame = CFrame.new(b.p) }) or nil
		local shade = disc(b.p + V(0, 0.06, 0), d.radius * 1.15, "C01018", 0.55)
		list[i] = { b = b, parts = parts, move = move or function(cf) p.CFrame = cf end, plain = p, shade = shade, turn = CFrame.Angles(0, i * 0.9, 0), was = b.p }
	end
	local t0, broke, conn = os.clock(), false, nil
	local function stop()
		conn:Disconnect()
		for _, q in list do
			if q.parts then Ink.clear(q.parts) else q.plain:Destroy() end
			q.shade:Destroy()
			Ink.dust(q.was, 3, 0.7, 1.5)
		end
		if rolling[d.model] == stop then rolling[d.model] = nil end
	end
	rolling[d.model] = stop
	conn = RunService.PreRender:Connect(function()
		local t = os.clock() - t0 - d.warn
		if not d.model.Parent or t > d.dur + 0.5 then stop() return end
		if t > 0 and not broke then
			broke = true
			Ink.hit(d.pos + V(0, d.radius, 0), 7)
			Strife.sound("collide", 0.8, 0.9)
			FX.sound("slam", 0.4)
			shake(0.3, 0.2)
		end
		for _, q in list do
			local at = t > 0 and Content.roll(q.b.p, q.b.dir, Content.rolled(q.b.speed, d.dur, math.min(t, d.dur)), d.mid, d.half) or q.b.p
			local step = at - q.was
			if step.Magnitude > 0.001 then q.turn = CFrame.fromAxisAngle(Vector3.yAxis:Cross(step.Unit), step.Magnitude / d.radius) * q.turn end
			q.was = at
			q.move(CFrame.new(at + V(0, d.radius, 0)) * q.turn, math.clamp((t + d.warn) / 0.25, 0.01, 1) * d.radius / 0.85) -- as built, a ball is 0.85 in radius (Felt F.ball)
			q.shade.CFrame = CFrame.new(at + V(0, 0.06, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end)
end
function H.rackoff(d) if rolling[d.model] then rolling[d.model]() end end

------------------------------------------------------------------ the Black King's board, Jack's ring (server/Enemies)
function H.phase(d) -- the fight turns
	if (player:GetAttribute("Run") or player:GetAttribute("Zone")) ~= d.run then return end
	Creatures.windup(d.model, 1.2)
	local wait_ = math.clamp((Kits.paging or 0) - os.clock(), 0, 3) -- not on top of somebody's ultimate
	Kits.hush = os.clock() + wait_ + 2.2
	if wait_ > 0 then task.wait(wait_) end
	Strife.page({ big = d.big, small = d.small, color = B.hex("BD2438"), hold = 1.7 })
	Strife.sound("thunder", 0.6, 0.7)
	FX.sound("slam", 0.8)
	shake(0.6, 0.5)
end

local boards = {} -- model -> the squares that are red for him
local function unboard(model)
	for _, q in boards[model] or {} do q.p:Destroy() end
	boards[model] = nil
end
H.boardoff = function(d) unboard(d.model) end
function H.board(d)
	local root = rootOf(d.model)
	if not root then return end
	unboard(d.model)
	Creatures.windup(d.model, d.dur)
	shout(root, 12, d.side == 1 and "OFF THE BLACK!" or "OFF THE WHITE!", d.side == 1 and "BEBEC4" or "E8E4F0", 3.4, d.dur)
	FX.sound("ui", 0.6)
	local list, eye = {}, workspace.CurrentCamera.CFrame.Position
	for i = -6, 5 do
		for j = -6, 5 do
			local at = d.floor + V((i + 0.5) * d.tile, 0, (j + 0.5) * d.tile)
			if d.rim and math.max(math.abs(at.X - d.floor.X), math.abs(at.Z - d.floor.Z)) > d.rim then continue end -- those have fallen off (client/BossFX rim)
			if (i + j) % 2 == d.side and ((at - eye) * V(1, 0, 1)).Magnitude < 95 then
				local p = fxPart({ Size = V(2, 0.1, 2), Color = "B01018", Material = "SmoothPlastic", Transparency = 0.25, CFrame = CFrame.new(at + V(0, 0.06, 0)) })
				tween(p, d.dur * 0.94, { Size = V(d.tile - 0.6, 0.1, d.tile - 0.6) }, Enum.EasingStyle.Linear) -- full when it is time to be gone
				table.insert(list, { p = p, at = at })
			end
		end
	end
	boards[d.model] = list
	task.delay(d.dur, function()
		if boards[d.model] ~= list then return end
		boards[d.model] = nil
		FX.sound("slam", 0.8)
		shake(0.6, 0.3)
		for _, q in list do -- the squares themselves jump
			q.p.Color, q.p.Transparency = B.hex(d.side == 1 and "262434" or "DCDAE4"), 0
			q.p.Material = Enum.Material.Marble
			q.p.Size, q.p.CFrame = V(d.tile - 0.2, 4, d.tile - 0.2), CFrame.new(q.at - V(0, 1.9, 0))
			local far = math.min((q.at - root.Position).Magnitude / 400, 0.15) -- the near ones first
			task.delay(far, tween, q.p, 0.09, { CFrame = CFrame.new(q.at + V(0, 0.4, 0)) })
			task.delay(far + 0.12, tween, q.p, 0.22, { CFrame = CFrame.new(q.at - V(0, 2.2, 0)) })
			Debris:AddItem(q.p, 0.6)
		end
		Ink.dust(root.Position + root.CFrame.LookVector * 9, 6, 1.6, 9)
	end)
end
function H.backfire(d) -- one of his own
	local root = rootOf(d.model)
	if not root then return end
	Creatures.flinch(d.model, 2)
	shout(root, 13, "HIS OWN METEOR!", "FF9A3C", 3.6, 1.6)
	Ink.hit(root.Position + V(0, 6, 0), 7)
	Ink.dust(root.Position, 6, 1.6, 8)
	FX.sound("slam", 0.9)
end

function H.stoop(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.windup(d.model, d.dur)
	local len = (d.to - d.from).Magnitude
	local at = CFrame.lookAt(d.from, d.to)
	local lane = fxPart({ Size = V(d.wide * 1.7, 0.1, 1), Color = "A81414", Material = "SmoothPlastic", Transparency = 0.4, CFrame = at * CFrame.new(0, 0.1, -0.5) })
	tween(lane, d.dur * 0.6, { Size = V(d.wide * 1.7, 0.1, len), CFrame = at * CFrame.new(0, 0.1, -len / 2) })
	Debris:AddItem(lane, d.dur + d.run)
	FX.sound("ui", 0.4)
	task.delay(d.dur, function()
		if not root.Parent then return end
		Strife.sound("snap", 0.5, 0.7)
		Ink.cut(d.from + V(0, 4, 0), d.to + V(0, 4, 0), 1.6)
		Ink.dust(d.from, 5, 1, 4)
	end)
end

-- The Red Miles: a root lying half in the ground, bright along the top and dark down the sides (panel 04946).
local RED, REDDARK = "F00808", "5C0206"
local grown = {} -- id -> its pieces
local function vein(a, b, wide, dur, list)
	local len = (b - a).Magnitude
	if len < 0.05 then return end
	local cf = CFrame.lookAt(a, b) * CFrame.Angles(0, math.pi / 2, 0) -- a cylinder lies along its X
	for k, c in { RED, REDDARK } do
		local w = wide * (k == 1 and 1 or 1.45)
		local drop = V(0, k == 1 and 0.12 or -0.22, 0) * wide
		local p = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(0.1, w, w), Color = c, Material = k == 1 and "Neon" or "SmoothPlastic", CFrame = cf + drop })
		tween(p, dur, { Size = V(len + w * 0.5, w, w), CFrame = cf + (b - a) / 2 + drop }, Enum.EasingStyle.Linear)
		table.insert(list, p)
	end
end
function H.ringup(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.windup(d.model, d.dur)
	shout(root, 9, "NO ONE CAN ESCAPE THE MILES", "FF2A2A", 3, d.dur + 0.8)
	FX.sound("ui", 0.6)
	local body = Creatures.body(d.model)
	local hand = body and body:FindFirstChild("hand", true) or root
	task.delay(d.dur * 0.35, function() -- out of the ring, up into the air
		local list = {}
		for i = 1, 5 do
			local at, a, w = hand.Position, i / 5 * math.pi * 2 + math.random(), 0.5
			for _ = 1, 4 do
				if not root.Parent then break end
				a += (math.random() - 0.5) * 1.6
				local to = at + V(math.cos(a) * 1.6, 1.1 + math.random() * 1.2, math.sin(a) * 1.6)
				vein(at, to, w, 0.12, list)
				at, w = to, w * 0.75
			end
			task.wait(0.05)
		end
		task.delay(0.35, function() for _, p in list do tween(p, 0.2, { Transparency = 1 }) Debris:AddItem(p, 0.25) end end)
	end)
end
function H.ringoff(d)
	local root = rootOf(d.model)
	if root then shout(root, 9, "NOT TODAY!", "BEBEC4", 2.6, 0.9) end
	Creatures.flinch(d.model, 1)
end
function H.miles(d)
	local list = grown[d.id]
	if not list then
		list = {}
		grown[d.id] = list
		Strife.sound("thunder", 0.5, 0.8)
		FX.sound("slam", 0.7)
		shake(0.5, 0.35)
		task.delay(12, function() grown[d.id] = nil for _, p in list do p:Destroy() end end) -- however it ended
	end
	local n = d.new
	for i = 1, #n, 5 do vein(V(n[i], d.y, n[i + 1]), V(n[i + 2], d.y, n[i + 3]), n[i + 4], d.dur, list) end
end
function H.milesend(d) -- they wither from the ends back
	local list = grown[d.id]
	if not list then return end
	grown[d.id] = nil
	local n = #list
	for i, p in list do
		task.delay(0.35 * (1 - i / n), function()
			if not p.Parent then return end
			tween(p, 0.3, { Size = V(p.Size.X, 0.05, 0.05) })
			Debris:AddItem(p, 0.32)
		end)
	end
end

-- Die's pin, over whoever it is for: `where(k)` gives the place of its point, k going 0 to 1.
local function pinOver(dur, size, where)
	local parts, move = Ink.place("pin" .. math.random(4), where(0), size)
	if not parts then return end
	local t0, conn = os.clock(), nil
	conn = RunService.PreRender:Connect(function()
		local k = (os.clock() - t0) / dur
		local at = k < 1 and where(k)
		if not at then conn:Disconnect() Ink.clear(parts) return end
		local cam = workspace.CurrentCamera.CFrame.Position
		move(CFrame.lookAt(at.Position, V(cam.X, at.Position.Y, cam.Z)), size)
	end)
end
function H.pin(d)
	if not rootOf(d.model) then return end
	Creatures.play(d.model, "pin")
	FX.sound("ui", 0.5)
	local head = d.who and d.who:FindFirstChild("Head")
	if not head then return end
	pinOver(d.dur, 2.6, function(k) -- it hangs there, and then it goes in
		return head.Parent and CFrame.new(head.Position + V(0, k < 0.75 and 3.2 - 0.6 * k or math.max(0.9, 2.75 - (k - 0.75) * 16), 0))
	end)
end
function H.pinout(d)
	local root = rootOf(d.model)
	if not root then return end
	Creatures.play(d.model, "fumble")
	shout(root, 8.8, "WRONG PIN!", "B4203A", 2.6, 0.9)
	FX.sound("slam", 0.4)
end
function H.flit(d) -- and he is somewhere you aren't
	for i = -1, 1 do Ink.smoke(d.pos + V(i * 1.2, i * i * 1.8 - 1, 0), 2) end
	FX.sound("slam", 0.35)
end
function H.pinback(d) -- the pin comes out again over the place where he is going to be
	H.telegraph({ kind = "circle", pos = d.pos + V(0, 2.5, 0), radius = d.radius, dur = d.dur })
	pinOver(d.dur, 3.4, function(k) return CFrame.new(d.pos + V(0, 0.1 + math.max(0, k - 0.35) * 9, 0)) end)
end
function H.pinland(d)
	Creatures.play(d.model, "arrive")
	Ink.hit(d.pos + V(0, 3, 0), 4)
	Ink.dust(d.pos + V(0, 2, 0), 6, 1.2, d.radius * 0.6)
	ring(d.pos + V(0, 0.3, 0), d.radius, "1F8A2C", 0.35)
	FX.sound("slam", 0.6)
	shake(0.5, 0.25)
end

local ovens = {} -- model -> what is standing there for him
function H.oven(d)
	local body = d.model and Creatures.body(d.model)
	local root = rootOf(d.model)
	if not root then return end
	local look = root.CFrame.LookVector * V(1, 0, 1)
	local foot = CFrame.lookAlong(body and not d.model:GetAttribute("Hid") and body.PrimaryPart.Position or d.pos - V(0, root.Size.Y / 2 + (d.model:FindFirstChildOfClass("Humanoid") or { HipHeight = 0 }).HipHeight, 0),
		look.Magnitude > 0.01 and look or V(0, 0, -1))
	local K = 1.15
	local parts, move = Ink.place("oven", foot, 0.01)
	local door, moveDoor = Ink.place("ovendoor", foot, 0.01)
	if not parts or not door then return end
	local o = { t0 = os.clock(), foot = foot.Position }
	ovens[d.model] = o
	local function warn(r, clear) -- how far it will reach, and how soon. His own, because he can be got out early
		return fxPart({ Shape = Enum.PartType.Cylinder, Size = V(0.1, r * 2, r * 2), Color = "FF3030", Material = "Neon", Transparency = clear,
			CFrame = CFrame.new(foot.Position + V(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
	end
	local edge, fill = warn(d.radius, 0.75), warn(0.3, 0.45)
	tween(fill, d.dur, { Size = V(0.12, d.radius * 2, d.radius * 2) }, Enum.EasingStyle.Linear)
	Ink.dust(d.pos, 5, 1, 3)
	FX.sound("slam", 0.4)
	local word
	local conn
	conn = RunService.PreRender:Connect(function()
		local now = os.clock()
		local k = now - o.t0
		if not o.out and (not d.model.Parent or k > d.dur + 1.5) then o.out = now end -- he was beaten in there, or word never came
		local size, open, rattle = 1, 0, 0
		if k < 0.2 then size = ({ 0.4, 0.8, 1.12, 1.04 })[math.floor(k / 0.05) + 1] or 1 end
		if o.out then
			local g = now - o.out
			edge:Destroy() fill:Destroy()
			open = 1 - (1 - math.min(g / 0.12, 1)) ^ 2 + (g < 0.3 and 0.06 * math.sin(g * 40) or 0)
			if g > 1.1 then size = math.max(0.01, 1 - (g - 1.1) / 0.2) end
			if g > 1.3 then
				conn:Disconnect()
				Ink.clear(parts) Ink.clear(door)
				if ovens[d.model] == o then ovens[d.model] = nil end
				return
			end
		else
			rattle = math.clamp((k - 0.4) / (d.dur - 0.4), 0, 1) ^ 2 -- it shakes harder and harder
			if k > d.dur * 0.6 and not word then
				word = shout(root, 6.5, "BZZZZZ", ORANGE, 3, d.dur * 0.4 + 0.1)
				FX.sound("ui", 0.7)
			end
		end
		local s = K * size
		local at = foot * CFrame.new(0.12 * rattle * math.sin(k * 63), 0.1 * rattle * math.abs(math.sin(k * 41)), 5.6) -- behind him: he comes out onto the door (01224)
			* CFrame.Angles(0, 0, 0.03 * rattle * math.sin(k * 57))
		move(at, s)
		moveDoor(at * CFrame.new(0, 1.12 * s, -2.32 * s) * CFrame.Angles(-math.pi / 2 * open, 0, 0), s)
	end)
end
function H.ovenout(d)
	local o = ovens[d.model]
	if o then o.out = os.clock() end
	if not d.burst then return end
	Creatures.play(d.model, "pop")
	highlight(d.model, ORANGE, 0.3, 0)
	Ink.hit(d.pos, 5)
	Ink.dust(d.pos, 6, 1.4, d.radius * 0.6)
	ring(o and o.foot + V(0, 0.3, 0) or d.pos - V(0, 2, 0), d.radius, ORANGE, 0.35)
	FX.sound("slam", 0.7)
	shake(0.6, 0.3)
end

function H.meteor(d)
	H.telegraph({ kind = "circle", pos = d.pos + V(0, 2.4, 0), radius = 9, dur = d.delay })
	local rock = fxPart({ Shape = Enum.PartType.Ball, Size = V(4, 4, 4), Color = "FF7A1F", Material = "Neon",
		CFrame = CFrame.new(d.pos + V(25, 90, 0)) })
	tween(rock, d.delay, { CFrame = CFrame.new(d.pos) }, Enum.EasingStyle.Linear)
	task.delay(d.delay, function()
		rock:Destroy()
		ring(d.pos, 10, "FF7A1F", 0.4)
		flash(d.pos, "FFC94D", 10)
		local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - d.pos).Magnitude < 40 then
			shake(0.6, 0.3)
			FX.sound("slam", 0.5)
		end
	end)
end

function H.death(d)
	local body = drawn(d.model)
	local pops = not body and not d.boss
	local at, dur
	if d.model then at, dur = Creatures.die(d.model, pops, d) end
	if pops then -- in the comic an underling that is beaten bursts into what it was made of
		local pos = at and at + V(0, 1.5, 0) or d.pos
		task.delay(dur or 0.8, function()
			debris(pos - V(0, 1, 0), d.color, at and 12 or 9, at and 7 or 5)
			Ink.hit(pos, 1.4)
			Strife.sound("snap", 0.2, 1.4)
			if at then sparks(pos, d.color, 16, 34) Strife.checks(pos, 8, 7) end
		end)
		if at then -- thrown: the burst is where they come down, and the blow itself is what is heard now
			if d.by == player then
				FX.poses.hitstop(player.Character, 0.08)
				Strife.sound("collide", 0.4, 0.85)
				local t = os.clock()
				FX.felled = t - (FX.felledT or 0) < 0.5 and (FX.felled or 0) + 1 or 1
				FX.felledT = t
				if FX.felled >= 3 then punch(4) FX.felled = 0 end -- several with one swing
			end
			return
		end
	end
	if body then -- he goes down on a knee, and then he is gone
		Ink.hit(d.pos, 3.4)
		Ink.leave(body, 2.6)
		Strife.checks(d.pos, 14, 14)
		Strife.sound("thunder", 0.6, 0.7)
		shake(0.7, 0.5)
		FX.sound("slam", 0.6)
		return
	end
	sparks(d.pos, d.color, d.boss and 70 or 20, d.boss and 80 or 40)
	Strife.checks(d.pos, d.boss and 26 or 8, d.boss and 22 or 7)
	Strife.sound(d.boss and "thunder" or "snap", d.boss and 0.8 or 0.25, d.boss and 0.7 or 1)
	for _ = 1, d.boss and 14 or 6 do
		local p = fxPart({ Shape = Enum.PartType.Ball, Size = V(1.2, 1.2, 1.2), Color = d.color, Material = "Neon",
			CFrame = CFrame.new(d.pos) })
		tween(p, 0.5, { CFrame = CFrame.new(d.pos + V(math.random() - 0.5, math.random(), math.random() - 0.5) * 8), Transparency = 1,
			Size = V(0.2, 0.2, 0.2) })
		Debris:AddItem(p, 0.55)
	end
	if d.boss then
		shake(1, 0.8)
		FX.sound("slam", 0.8)
	end
end

function H.grist(d)
	local p = Grist(d.color, folder) or fxPart({ Size = V(1, 1, 1), Color = d.color, Material = "Neon", CFrame = CFrame.new(d.pos) })
	orbs[d.id] = p
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not orbs[d.id] then conn:Disconnect() return end
		local t = os.clock() - t0
		p.CFrame = CFrame.new(d.pos + V(0, -1.5 + math.sin(t * 3) * 0.3, 0)) * CFrame.Angles(math.sin(t * 1.3) * 0.5, t * 3, 0.3)
	end)
end
function H.gristpick(d)
	local p = orbs[d.id]
	orbs[d.id] = nil
	if not p then return end
	local target = d.player and d.player.Character and d.player.Character:FindFirstChild("HumanoidRootPart")
	if target then
		tween(p, 0.2, { CFrame = target.CFrame, Size = V(0.2, 0.2, 0.2) })
		Debris:AddItem(p, 0.22)
	else
		p:Destroy()
	end
	if d.player == player then FX.sound("splash", 0.25) end
end

function H.gust(d)
	FX.impulse(d.dir, 45, 0.6)
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not r then return end
	for _ = 1, 12 do
		local start = r.Position + V(math.random(-30, 30), math.random(-2, 10), math.random(-30, 30)) - d.dir * 20
		local p = fxPart({ Size = V(0.15, 0.15, 6), Color = "BFDFFF", Material = "Neon", Transparency = 0.4,
			CFrame = CFrame.lookAt(start, start + d.dir) })
		tween(p, 0.7, { CFrame = p.CFrame + d.dir * 40, Transparency = 1 }, Enum.EasingStyle.Linear)
		Debris:AddItem(p, 0.75)
	end
end

function H.phit(d)
	shake(d.blocked and 0.15 or 0.35, 0.2)
	if not d.blocked then FX.poses.play(player.Character, "hurt", 0.3) end
	FX.ui.damageFlash(d.blocked)
	FX.sound("hurt", d.blocked and 0.15 or 0.4)
	if d.from and not d.blocked then FX.from(d.from, d.share or 0.1) end
end
-- Where it came from: a bent red stroke, a piece of a ring round the middle of the screen, thick in the middle and out to nothing. It turns as you do. The harder it hit, the longer.
local sides
function FX.from(pos, share)
	sides = sides or S.new("ScreenGui", { Name = "HitFrom", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 3, Parent = player.PlayerGui })
	if #sides:GetChildren() >= 4 then return end
	local big = math.clamp(0.75 + share * 1.6, 0.85, 1.5) -- how much it took
	local dial = S.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.66, 0.66), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1 })
	local bits = {}
	local function bit(on, w, h, color, z)
		table.insert(bits, S.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(w, 0, h, 0), ZIndex = z, BackgroundColor3 = color, BorderSizePixel = 0, Parent = on }))
	end
	for i = -7, 7 do
		local on = S.new("Frame", { Size = UDim2.fromScale(1, 1), Rotation = i * 4 * big, BackgroundTransparency = 1, Parent = dial })
		local h, w = 0.044 * (1 - (i / 8) ^ 2), 0.038 * big
		bit(on, w + 0.008, h + 0.016, S.C.ink, 1)
		bit(on, w, h, S.C.danger, 2)
	end
	local t0, conn = os.clock(), nil
	local function turn()
		local k, root = (os.clock() - t0) / 0.8, rootOf(player.Character)
		if k >= 1 or not root then conn:Disconnect() dial:Destroy() return end
		local v = workspace.CurrentCamera.CFrame:VectorToObjectSpace(pos - root.Position)
		dial.Rotation = math.deg(math.atan2(v.X, -v.Z))
		local gone = math.clamp((k - 0.5) * 2, 0, 1)
		for _, b in bits do b.BackgroundTransparency = gone end
	end
	conn = RunService.PreRender:Connect(turn)
	turn()
	if dial.Parent == nil and conn.Connected then dial.Parent = sides end
end

function H.compact(d) FX.comps.react(d) end
function H.talk(d)
	FX.ui.talk(d)
	if d.model and Creatures.play(d.model, "talk") then return end -- a consort's jaw (client/Consorts)
	if d.model and FX.comps then FX.comps.talk(d.model, math.clamp(#d.text * 0.035, 1, 5)) end
end -- a consort's line (server/Adventure)
function H.toast(d)
	local root = d.text == "DODGED" and rootOf(player.Character) -- said where it happened, not in a box
	if root then
		if os.clock() - (FX.dodged or 0) > 0.5 then FX.dodged = os.clock() shout(root, 3.4, "DODGED", d.color, 1.3, 0.55) end
		return
	end
	if d.warn then FX.ui.warn(d.text, d.color) return end
	FX.ui.toast(d.text, d.color, d.small, d.later)
end
function H.order(d) -- server/Events: somebody at a terminal, or somebody much older
	if require(script.Parent.Kit).brawl() and not d.voice then -- blows are falling: a line under the objective, which goes on saying it
		FX.ui.toast(d.text .. " · " .. d.n .. " OF 3", "4AC92B")
		FX.sound("slam", 0.2)
		return
	end
	FX.ui.title(d.voice and d.text or "==> " .. d.text, not d.voice and string.format("COMMAND %d OF 3 · %d SECONDS", d.n, d.secs) or nil, d.voice and "E8E8F0" or "4AC92B", d.voice and d.secs or 3)
	FX.sound("slam", 0.2)
end
function H.drill(d) -- server/Training: a strife drill wave begins
	FX.ui.title("==> WAVE " .. d.wave .. ".", "STRIFE DRILL · CLEAR IT IN " .. d.time .. " SECONDS", "FF5A5A", 1.6)
	FX.sound("slam", 0.25)
end

-- A Strife match (server/Pvp) begins: the mode across the page, then the count while the landing shields hold.
function H.pvpstart(d)
	local color = B.hex(d.color)
	Strife.page({ big = d.mode, small = (d.team and ("Team " .. d.team .. " · ") or "") .. "last side standing · " .. d.land, color = color, hold = 1.6 })
	Strife.sound("thunder", 0.4, 1.2)
	for i = 3, 1, -1 do task.delay(4 - i, FX.ui.toast, tostring(i), d.color) end
	task.delay(3.9, function()
		FX.ui.toast("STRIFE!", d.color)
		Strife.sound("bass", 0.6, 1.2)
	end)
end
function H.sudden(d) -- the clock has run out (server/Pvp)
	FX.ui.title("SUDDEN DEATH", "EVERYONE IS LOSING HEALTH · END IT", "BD2438", 1.8)
	Strife.sound("thunder", 0.4, 0.8)
end
function H.lore(d) FX.ui.lore(d.title, d.text) end
function H.openmenu(d) FX.ui.open(d.menu, d.tab) end
function H.cd(d) FX.ui.cooldown(d.slot, d.cd) end

-- The first landing of a session introduces the player: their name across the page, their pose, their aspect.
local met = {} -- characters already introduced since joining; they keep it short after that
local function entrance()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local id = char and char:GetAttribute("CharId")
	local who = Characters.list[id or ""]
	if not root or not who or FX.ui.settings.cinematics == "Short" then return end
	local key = id .. (char:GetAttribute("Form") or "O")
	local hold = met[key] and 1 or 1.7
	met[key] = true
	local color, aspect = B.hex(who.color), Strife.aspect(char)
	local base, pose = root.CFrame, "show_" .. who.idle
	local clear
	if cinematic(hold, function(k)
		local e = 1 - (1 - k) ^ 3
		local eye = base.Position + V(0, 1, 0)
		return CFrame.lookAt(base * V(4 - e * 2.6, -1.4 + e * 1.2, -11 + e * 3.6), eye) * CFrame.Angles(0, 0, (1 - e) * 0.14), 74 - 26 * e, 8
	end, function() if clear then clear() end end) then
		clear = Strife.page({ big = who.name, small = (char:GetAttribute("Form") == "GT" and "God Tier  //  " or "") .. who.classpect .. "  //  " .. who.specibus, color = color, hold = hold })
		if FX.poses.has(pose) then FX.poses.play(char, pose, hold + 0.3) end
		Strife.sigil(aspect, CFrame.new(base.Position - V(0, 2.7, 0)) * CFrame.Angles(math.pi / 2, 0, 0), 11, color, hold + 0.4)
		Strife.play(aspect, base.Position, color, 9, 1, 1.4)
		Strife.voice(aspect, "cast", 0.5)
	end
end

-- Arrival: pulled through the gate, sweep past the landmark, and settle behind the player as they land.
function H.floorcard(d)
	local o, spawn, landed = d.origin, d.spawn.Position, false
	local first, short = d.idx == 1, FX.ui.settings.cinematics == "Short"
	if d.foe then Creatures.built(d.foe, 1) elseif d.idx == 2 then Creatures.built("blackking", 1) end -- whoever is waiting at the end is made before you get there, or he comes in as a block
	if not cine and not Transform.active() then
		TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { FieldOfView = 112 }):Play()
	end
	Audio.play("portal", 0.8)
	FX.ui.wipe(function()
		task.delay(0.35, FX.ui.floorCard, d)
		local ok = cinematic(short and 1.8 or first and 3.4 or 2.6, function(k)
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local here = root and (root.Position - spawn).Magnitude < 30 -- the server drops us in a moment after the floor
			local feet = here and root.Position or spawn
			if here and k > 0.62 and not landed then
				landed = true
				FX.poses.play(char, "arrive", 1.3)
				ring(feet - V(0, 2.8, 0), 8, player:GetAttribute("TextColor") or "FFFFFF", 0.6)
			end
			local e = smooth(k)
			local at = spline({ o + V(80, 62, -35), o + V(62, 34, 25), feet + V(16, 9, 10), feet + V(0, 4.5, 12) }, e)
			local look = spline({ o + V(0, 40, -95), o + V(0, 16, -30), feet + V(0, 1.5, 0), feet + V(0, 1.5, 0) }, e)
			return CFrame.lookAt(at, look), 78 - 8 * e, (at - look).Magnitude
		end, function(skipped) if first and not skipped then task.defer(entrance) end end)
		if not ok then workspace.CurrentCamera.FieldOfView = 70 end
	end)
end

function H.results(d)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local function show() FX.ui.results(d) end
	if d.bots then -- a run of rooms ends when you do
		Strife.page({ big = d.win and "Logged off" or "Run over", small = d.floors == 1 and "1 room cleared" or d.floors .. " rooms cleared", color = B.hex(d.win and "F2740A" or "BD2438"), hold = 1.7 })
		Strife.sound("bass", 0.7, d.win and 1 or 0.6)
		task.delay(1.6, show)
		return
	end
	if not d.win then
		Strife.page({ big = d.pvp and "Strife lost" or "Session lost", small = d.pvp and (d.mode .. " · place " .. d.floors .. " of " .. d.total) or ("Floor " .. d.floors + 1 .. " of " .. d.total), color = B.hex("BD2438"), hold = 1.7 })
		Strife.sound("bass", 0.7, 0.6)
		task.delay(1.6, show)
		return
	end
	local cheered, clear = false, nil
	local function finish() if clear then clear() end show() end
	local ok = root and cinematic(d.at and 5 or 3, function(k)
		local split = d.at and 0.4 or 0
		if k < split then -- the fallen boss, slowly circled
			local a = k / split
			return CFrame.lookAt(d.at + V(math.sin(a + 0.5) * 24, 5 + a * 7, math.cos(a + 0.5) * 24), d.at + V(0, 2, 0)), 60 - 14 * a, 24
		end
		if not cheered then
			cheered = true
			local off = d.at and (root.Position - d.at) * V(1, 0, 1)
			if off and off.Magnitude < 40 then -- with your back to whoever fell: the camera stands in front of you, and that was inside him
				root.CFrame = CFrame.lookAt(root.Position, root.Position + (off.Magnitude > 0.5 and off.Unit or -root.CFrame.LookVector))
			end
			clear = Strife.page({ big = d.pvp and "Strife won" or "Session complete", small = d.pvp and d.mode or ((d.boss or "") .. " defeated"), color = B.hex("E7C94B"), hold = 2.6 })
			Strife.sound("thunder", 0.5, 1.3)
			local p = FX.ui.profile
			local own = p and Mastery.owns(p, p.Selected, "victory") and p.Selected -- shared/Mastery, level 7
			FX.poses.play(char, own and "m_" .. own or "win", own and Moves.dur[own] or 2.6)
			sparks(root.Position + V(0, 5, 0), "FFC94D", 60, 50)
		end
		local a = smooth((k - split) / (1 - split))
		local eye = root.Position + V(0, 1.4, 0)
		return CFrame.lookAt(root.CFrame * V(-5 + a * 9, -1.2 + a * 1.6, -11 + a * 3), eye), 58 - 10 * a, 10
	end, finish)
	if not ok then show() end
end

function H.ultimate(d)
	local root = d.char and d.char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local mine = d.char == player.Character
	local aspect = Strife.aspect(d.char)
	recent[d.color] = aspect
	if Kits.ultimate(d) then return end
	Strife.panel(d, mine, Characters.list[d.char:GetAttribute("CharId") or ""])
	task.delay(mine and 0.95 or 0.4, function() -- the page tears open on the blow itself
		if not root.Parent then return end
		local feet, color = root.Position - V(0, 2.7, 0), B.hex(d.color)
		Strife.sigil(aspect, CFrame.new(feet) * CFrame.Angles(math.pi / 2, 0, 0), 18, color, 1.6)
		Strife.sigil(aspect, CFrame.new(feet + V(0, 16, 0)) * CFrame.Angles(math.pi / 2, 0, 0), 9, Color3.new(1, 1, 1), 1.2)
		for i = 0, 2 do task.delay(i * 0.13, Strife.play, aspect, root.Position + V(0, i * 2.5, 0), color, 8 + i * 3, 1, 1.6) end
		local pillar = fxPart({ Shape = Enum.PartType.Cylinder, Size = V(90, 9, 9), Color = d.color, Material = "Neon", Transparency = 0.45, CFrame = CFrame.new(feet + V(0, 45, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
		tween(pillar, 0.7, { Size = V(90, 0.1, 0.1), Transparency = 1 }, Enum.EasingStyle.Quart)
		Debris:AddItem(pillar, 0.75)
		Strife.sound("thunder", mine and 0.6 or 0.25, 1.1)
	end)
	local here = tostring(player:GetAttribute("Run")) .. tostring(player:GetAttribute("Floor"))
	local again = mine and FX.closeup == here and player:GetAttribute("Run") -- the close-up once a floor (client/Kits film does the same): after that you keep the camera
	if again then task.delay(0.95, shake, 0.5, 0.35) end
	if mine and not again then
		FX.closeup = here
		local look = root.CFrame.LookVector
		for _, e in workspace.Enemies:GetDescendants() do -- nobody walks in front of the close-up
			if e:IsA("BasePart") and (e.Position - root.Position).Magnitude < 18 then
				e.LocalTransparencyModifier = 1
				task.delay(0.95, function() e.LocalTransparencyModifier = 0 end)
			end
		end
		cinematic(1.15, function(k)
			local e = 1 - (1 - k) ^ 3
			local eye = root.Position + V(0, 1.5, 0)
			local from = eye + look * (9 - e * 4) + root.CFrame.RightVector * (3 - e * 2) + V(0, 1 - e, 0)
			return CFrame.lookAt(from, eye) * CFrame.Angles(0, 0, (1 - e) * 0.18), 80 - 34 * e, (from - eye).Magnitude
		end, function() shake(0.5, 0.35) end)
	end
end

function H.bossintro(d)
	if (player:GetAttribute("Run") or player:GetAttribute("Zone")) ~= d.run or not d.model then return end
	local clear
	local function measured() if clear then clear() end FX.ui.boss(d.model, d.title, d.mate) end -- its health bar arrives when the HUD does
	FX.sound("slam", 0.6)
	local h = d.model:GetExtentsSize().Y
	local look = d.model:GetPivot().LookVector * V(1, 0, 1) -- where it is facing: an invader can come from any side
	local face = CFrame.lookAlong(d.at, look.Magnitude > 0.01 and look or V(0, 0, 1))
	FX.poses.track(d.model)
	FX.poses.play(d.model, "foe_reveal", 3.8)
	local body, body0, kind0 = drawn(d.model), Creatures.body(d.model)
	if body and Creatures.play(d.model, "present") then -- a person makes an entrance of their own; the glasses catch the light as the head comes up
		Ink.arrive(body)
		task.delay(1.5, Ink.shine, body, 1.5)
	else
		Creatures.play(d.model, "present") -- the robots have an entrance too
		if body0 and kind0 == "cans" then -- and he doesn't use doors
			local foot = body0.PrimaryPart.CFrame
			Ink.rubble(foot, 10)
			Ink.dust(foot.Position, 6, 1.5, 6)
			shake(0.8, 0.5)
		end
		if d.mate then Creatures.play(d.mate, "present") highlight(d.mate, "EDEBF0", 4) end
		highlight(d.model, "EDEBF0", 4) -- an inked edge, or a black carapace is only a hole in the sky
	end
	local slammed = false
	local ground = d.at.Y - 6 -- Runs spawns bosses 6 studs up
	local function shot(from, look) return CFrame.lookAt(V(from.X, math.max(from.Y, ground + 1.5), from.Z), look) end
	-- three shots: along the ground, up to the face as it rises, then wide to show the size of it
	local ok = cinematic(3.7, function(k)
		local head = d.model:FindFirstChild("Head")
		local top = head and head.Position or d.at + V(0, h * 0.4, 0)
		if k < 0.3 then
			local a = k / 0.3
			return shot(face * V(-h * (1.0 - a * 0.4), -h, -h * 1.3), d.at), 50, h * 1.5
		elseif k < 0.62 then
			local a = smooth((k - 0.3) / 0.32)
			return shot(top + face:VectorToWorldSpace(V(-h * (0.55 - a * 0.35), -h * 0.1, -h * (0.95 - a * 0.2))), top), 42, h * 0.9
		end
		if not slammed then
			slammed = true
			clear = Strife.page({ big = d.title, small = d.sub or "", color = B.hex("BD2438"), hold = 1.4 })
			Strife.sound("thunder", 0.5, 0.7)
			FX.sound("slam", 0.8)
			if not body then ring(d.at - V(0, h * 0.4, 0), h * 2.5, "E00707", 0.8) end
		end
		local a = 1 - (1 - (k - 0.62) / 0.38) ^ 3
		return shot(face * V(-h * 0.5, -h * 0.1, -h * (1.2 + a)), d.at + V(0, h * 0.1, 0)), 62 + 10 * a, h * 2
	end, measured)
	if not ok then measured() end
end

do -- the ancestors' own moves, on their pages in the archive
	local pages = require(script.Parent.AncestorFX)({ fxPart = fxPart, tween = tween, lane = lane, disc = disc, prop = prop, shout = shout, rootOf = rootOf, feet = feet, boom = boom, pulse = pulse, shake = shake, flash = flash, sound = FX.sound, zone = H.zone, FX = FX })
	for kind, f in pages do H[kind] = f end
	for kind, f in require(script.Parent.BossFX)({ fxPart = fxPart, tween = tween, shout = shout, rootOf = rootOf, shake = shake, sound = FX.sound, pulse = pulse, FX = FX }) do H[kind] = f end
	for kind, f in require(script.Parent.GodTiers).handlers({ fxPart = fxPart, tween = tween, shout = shout, FX = FX }) do H[kind] = f end
end

function H.emote(d) -- an earned emote (server/Main checks it), seen by everyone nearby
	if d.char and FX.poses.has(d.pose) then FX.poses.play(d.char, d.pose, Moves.dur[d.pose:match("^m_(.+)") or ""] or d.dur) end
end

function H.finisher(d) SkinFX.burst(d.id, d.pos, d.big) end -- shared/Mastery, level 8: what somebody leaves behind when they beat something
function H.mastery(d) -- a new level, over whoever got it; the last one is for the whole street
	local root = rootOf(d.char)
	if not root then return end
	SkinFX.ceremony(d.id, root, d.whole)
	ring(root.Position - V(0, 2.6, 0), d.whole and 14 or 8, Mastery.color(d.id), 0.6)
	sparks(root.Position + V(0, 2, 0), "E7C94B", d.whole and 70 or 24, d.whole and 55 or 35)
	if d.whole then FX.poses.play(d.char, "m_" .. d.id, Moves.dur[d.id]) end
end

function H.showcase()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local pose = "show_" .. (char:GetAttribute("Idle") or "")
	if FX.poses.has(pose) then FX.poses.play(char, pose, 2.2) end
	local base = root.CFrame
	cinematic(1.8, function(k)
		local a = math.pi + (k - 0.5) * 1.2
		local eye = base.Position + V(0, 1.2, 0)
		return CFrame.lookAt(eye + (base * CFrame.Angles(0, a, 0)).LookVector * (7 - k * 1.5) + V(0, 0.5, 0), eye)
	end)
end

function H.transform(d)
	Transform.settings = FX.ui.settings
	Transform.play(d, FX.ui)
end

function FX.handle(kind, d)
	local f = H[kind]
	if f then
		local ok, err = pcall(f, d)
		if not ok then warn("[FX]", kind, err) end
	end
end

-- Leaving a session skips the server's pickup messages, so drop any orbs still drawn.
player:GetAttributeChangedSignal("Run"):Connect(function()
	if player:GetAttribute("Run") then return end
	for id, p in orbs do
		p:Destroy()
		orbs[id] = nil
	end
end)

return FX
