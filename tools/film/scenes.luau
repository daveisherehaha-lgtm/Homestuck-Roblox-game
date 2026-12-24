-- How the films in cover/promo were staged: helpers for a copy opened with tools/solo.ps1 -Film, over Film (camera.client) and the cast's TestHook (cast.server).
-- Not a script of the game: paste it into the Client of the running copy (Studio MCP: execute_luau), then stage a shot and record it with video_capture.
--   go(land) builds a floor at x = 20000 and clears the screen; wear{} is the light and the lens, mood() the air; take{...} blinks white and plays the shots, and says when each began.
--   After a take: the recording goes to backups/film-<date>/cine/<name>.mp4, and the second of the blink to offsets.txt there (cut.py reads both).
--   Tall pictures: in Edit, StudioDeviceSimulatorService:SetResolutionAsync(1080, 1920), also while it plays. Afterwards back to 2560, 1440.
--   What goes wrong: a body that comes out of a long flight as NaN (Health = 0 cures it); a bright lamp burns a white avatar out; enemies with their own health last two seconds (Tough).
-- On the Server, once: ReplicatedStorage.Tough, a RemoteFunction(hp) that gives every enemy with X > 15000 that much health.
local V, C3, L, RunS = Vector3.new, Color3.fromRGB, game.Lighting, game:GetService("RunService")
local cam, pl = workspace.CurrentCamera, game.Players.LocalPlayer
local Net = require(game.ReplicatedStorage.Shared.Net)
local film, castR = game.ReplicatedStorage:WaitForChild("Film"), game.ReplicatedStorage:WaitForChild("CastR")
local F = function(...) return film:Invoke(...) end
local T = function(...) return castR:InvokeServer("test", ...) end
_G.F, _G.T, _G.C3, _G.X = F, T, C3, 20000
_G.K = function(...) return castR:InvokeServer("cast", ...) end
_G.mood = function(exp, amb, br) L.ExposureCompensation = exp L.Ambient = amb L.OutdoorAmbient = amb L.Brightness = br end
_G.night = { focus = "me", blur = 0.45, near = 0.3, depth = 10, contrast = 0.06, sat = -0.18, bright = -0.02, bloom = 0.12,
	rim = { C3(120, 180, 255), 1.1, 26, V(5, 5, 8), 70 }, key = { C3(255, 226, 196), 0.28, 26, V(-7, 5, -5), 70 }, haze = 0.36, hazeColor = C3(60, 96, 150), decay = C3(20, 34, 70), glare = 0.1, thick = 2.4 }
_G.still = function() local c = game.Players.LocalPlayer.Character c:SetAttribute("SkinIdle", "cool") F("weapon", false) end
_G.wear = function(o) local n = table.clone(_G.night) for k, v in o do n[k] = v end F("look", n) end
_G.L1 = function(eye, look, fov, on) F("shot", { keys = { { 0, eye, look, fov, 0 } }, on = on or "me", shake = 0.02 }) task.wait(1.4) end
_G.spawn = function(id, p, look) return pcall(T, "call", "Enemies", "spawn", id, CFrame.lookAt(p, look), nil, { quiet = true, floor = V(20000, 0, 0) }) end
_G.tidy = function() for _, d in workspace:GetDescendants() do if d:IsA("BillboardGui") then d.Enabled = d:GetAttribute("Scenery") == true elseif d:IsA("Beam") and d.LightEmission == 1 then local p = d.Parent if p:IsA("BasePart") and p.Position.Y > 100 and p.Position.Z < -140 and p.Position.Z > -160 then d.Enabled = false end end end end
_G.go = function(land, seed) T("wipe") F("clean", false) T("tour", land, seed) task.wait(3.4) F("hud", false) _G.tidy() F("clean", true) _G.still() end
_G.take = function(list) -- white for a blink (the marks count from its first frame), then the shots one after another
	local cc = Instance.new("ColorCorrectionEffect") cc.Name = "ZSync" cc.Brightness = 1 cc.Parent = L local t0 = os.clock() task.wait(0.3) cc:Destroy() task.wait(0.1)
	local out = {}
	for _, s in list do if s.pre then s.pre() end local a = os.clock() - t0 F("shot", s) table.insert(out, ("%s %.2f %.2f"):format(s.n, a, os.clock() - t0)) if s.post then s.post() end end
	return table.concat(out, "\n")
end
_G.k = function(...) local o = {} for _, k in { ... } do table.insert(o, { k[1], V(k[2], k[3], k[4]), V(k[5], k[6], k[7]), k[8], k[9] or 0 }) end return o end
_G.walk = function(z, sp, dist, x) return function() F("stand", V(_G.X + (x or 0), 3.4, z), V(0, 0, -1)) F("walk", V(0, 0, -1), dist, sp) task.wait(0.35) end end
_G.king = function(zMe, back) -- the King `back` studs behind z, facing +Z towards the camera
	T("wipe") task.wait(.2) local ok, e = _G.spawn("blackking", V(20000, 6, zMe - 30), V(20000, 6, zMe + 30)) task.wait(3.2)
	T("stun", "blackking", 9999) F("stand", V(20000, 3.4, zMe), V(0, 0, 1)) task.wait(.5) T("place", "blackking", -back) task.wait(.4) F("clean", true) _G.tidy() _G.still() T("god", 9999)
	return tostring(ok) .. " " .. tostring(T("where", "blackking"))
end
_G.near = function(p, big) local best, d = nil, 1e9 for _, m in workspace.Enemies:GetChildren() do local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart local h = m:FindFirstChildOfClass("Humanoid") if r and (not h or h.Health > 0) and (not big or m.Name == big) then local x = (r.Position - p).Magnitude if x < d and x < 200 then best, d = r.Position, x end end end return best, d end
_G.fight = function(on, every, keep) _G.me = on and {} or nil local tok = _G.me if not tok then return end
	local last, n = 0, 0
	task.spawn(function() while _G.me == tok do task.wait(0.05) local p = pl.Character:GetPivot().Position local q, d = _G.near(p) if q then local dir = (q - p) * V(1, 0, 1) dir = dir.Magnitude > 0.1 and dir.Unit or V(0, 0, -1)
		local h = pl.Character.Humanoid h.WalkSpeed = 24 if d > (keep or 6) then h:MoveTo(q - dir * (keep or 6) * 0.8) end
		if d < (keep or 6) + 6 and os.clock() - last > (every or 0.38) then last = os.clock() n += 1 if n % 5 == 0 then Net.Action:FireServer("ability", dir, n // 5 % 2 + 1) else Net.Action:FireServer(n % 4 == 0 and "heavy" or "light", dir) end end end end end)
end
_G.hunt = function(o) -- a camera on somebody's shoulder: follows me and whoever is nearest
	F("cut") pcall(function() RunS:UnbindFromRenderStep("Film") end)
	local t0, last, a, b, dir = os.clock(), os.clock(), nil, nil, nil
	RunS:BindToRenderStep("Film", 3000, function()
		local now = os.clock() local t, dt = now - t0, now - last last = now
		local pa = pl.Character:GetPivot().Position local pb = _G.near(pa, o.big) or pa + (dir or V(0, 0, -1)) * 8
		a = a and a:Lerp(pa, 1 - math.exp(-dt * 7)) or pa b = b and b:Lerp(pb, 1 - math.exp(-dt * 3)) or pb
		local d = (b - a) * V(1, 0, 1) if d.Magnitude > 2 then dir = dir and dir:Lerp(d.Unit, 1 - math.exp(-dt * 1.6)).Unit or d.Unit end dir = dir or V(0, 0, -1)
		local q = CFrame.Angles(0, math.rad((o.yaw or 0) + (o.orbit or 0) * t), 0) * dir
		local eye = a - q * (o.back + (o.zoom or 0) * t) + V(-q.Z, 0, q.X) * o.side + V(0, o.up, 0) if eye.Y < 1 then eye = V(eye.X, 1, eye.Z) end
		local far = b - a if far.Magnitude > 16 then far = far.Unit * 16 end
		local look = a + far * o.look + V(0, o.high, 0) local j = V(math.noise(t * 2.2, 1.3), math.noise(t * 2, 7.3), math.noise(t * 1.8, 13.3)) * (o.shake or 0.5)
		cam.CameraType, cam.FieldOfView = Enum.CameraType.Scriptable, o.fov
		cam.CFrame = CFrame.lookAt(eye + j, look + j * 0.3) * CFrame.Angles(0, 0, math.rad(o.roll or 0))
	end)
	task.wait(o.sec)
end
_G.take2 = function(list) local cc = Instance.new("ColorCorrectionEffect") cc.Brightness = 1 cc.Parent = game.Lighting local t0 = os.clock() task.wait(0.3) cc:Destroy() task.wait(0.1) local out = {} for _, s in list do if s.pre then s.pre() end local a = os.clock() - t0 _G.hunt(s) table.insert(out, ("%s %.2f %.2f"):format(s.n, a, os.clock() - t0)) end return table.concat(out, "\n") end
_G.mob = function(list, hp) T("wipe") task.wait(.1) for i, id in list do _G.spawn(id, V(20000 + (i - (#list + 1) / 2) * 8, 5, 6 - (i % 2) * 8), V(20000, 5, 40)) end task.wait(1.2) local n = game.ReplicatedStorage.Tough:InvokeServer(hp) F("clean", true) _G.tidy() T("god", 9999) return n end
_G.fly = function(p, v, face) -- put me in the air at p, moving at v
	local c = pl.Character local r = c.HumanoidRootPart local lv = r:FindFirstChild("FilmFly")
	if not p then if lv then lv:Destroy() end local g = r:FindFirstChild("FilmGy") if g then g:Destroy() end c:SetAttribute("Flying", nil) return end
	if not lv then lv = Instance.new("LinearVelocity") lv.Name, lv.Attachment0, lv.RelativeTo, lv.MaxForce = "FilmFly", r.RootAttachment, Enum.ActuatorRelativeTo.World, 1e6 lv.Parent = r
		local g = Instance.new("AlignOrientation") g.Name, g.Mode, g.Attachment0, g.RigidityEnabled = "FilmGy", Enum.OrientationAlignmentMode.OneAttachment, r.RootAttachment, true g.Parent = r end
	c:SetAttribute("Flying", true) c:PivotTo(CFrame.lookAt(p, p + face)) r.FilmGy.CFrame = CFrame.lookAt(V(0, 0, 0), face) lv.VectorVelocity = v
end
_G.LOW = function() _G.wear({ key = { C3(255, 226, 196), 0.75, 26, V(-7, 5, -5), 70 } }) _G.mood(0.12, C3(44, 54, 80), 0.8) end
_G.HOT = function() _G.wear({ rim = { C3(255, 110, 40), 3, 28, V(4, 5, 8), 70 }, key = { C3(255, 200, 160), 0.6, 26, V(-7, 5, -5), 70 }, hazeColor = C3(140, 50, 20), decay = C3(60, 10, 0) }) _G.mood(0.05, C3(56, 38, 32), 0.8) end
_G.war = function(o) _G.wear({ focus = "me", blur = 0.2, near = 0.02, depth = 30, pull = 9, bloom = 0.12, rim = { C3(150, 190, 255), 1.2, 40, V(8, 9, 12), 80 }, key = { C3(255, 214, 180), 0.3, 40, V(-9, 7, -9), 80 } }) end
_G.HOTWAR = function() _G.wear({ focus = "me", blur = 0.2, near = 0.02, depth = 30, pull = 9, bloom = 0.15, rim = { C3(255, 120, 50), 1.6, 40, V(8, 9, 12), 80 }, key = { C3(255, 210, 175), 0.35, 40, V(-9, 7, -9), 80 }, hazeColor = C3(140, 50, 20), decay = C3(60, 10, 0) }) _G.mood(0.1, C3(84, 60, 52), 1) end

-- Lamps of one's own, for the King: he is black against a black sky and vanishes without them. kl(b, sec) turns them to b, slowly if told to.
_G.lit = function(name, from, to, color, br, range, angle)
	local f = workspace:FindFirstChild("FilmLamps") or Instance.new("Folder") f.Name = "FilmLamps" f.Parent = workspace
	local p = f:FindFirstChild(name) or Instance.new("Part") p.Name = name p.Anchored = true p.CanCollide = false p.CanQuery = false p.Transparency = 1 p.Size = Vector3.new(.2, .2, .2) p.CFrame = CFrame.lookAt(from, to) p.Parent = f
	local s = p:FindFirstChild("Lamp") or Instance.new("SpotLight") s.Name = "Lamp" s.Face = Enum.NormalId.Front s.Shadows = true s.Color = color s.Brightness = br s.Range = range or 60 s.Angle = angle or 60 s.Parent = p return s
end
_G.kl = function(b, sec)
	local V, C3 = Vector3.new, Color3.fromRGB
	for n, d in { krim = { V(20012, 26, 12), C3(150, 190, 255), 7, 44 }, krim2 = { V(19984, 22, 16), C3(120, 150, 255), 5, 44 }, kkey = { V(20014, 4, 46), C3(255, 140, 90), 1.6, 46 } } do
		local s = _G.lit(n, d[1], V(20000, 13.5, 28), d[2], 0, 60, d[4])
		if sec then game:GetService("TweenService"):Create(s, TweenInfo.new(sec, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Brightness = d[3] * b }):Play() else s.Brightness = d[3] * b end
	end
end
-- The companions leave green sparks that drift through a picture: hide every green Ball that workspace.DescendantAdded brings in (companion sparks).
-- Cut no film while filming: with the memory full, the King's head and torso never finish building and stay away for the whole visit.

--[[ The takes themselves, in the order they were filmed (the last of each kind is the one that was used):
local k, w = _G.k, _G.walk
return _G.take({
	{ n = "wide", pre = w(66, 5, 34), sec = 6, ease = true, on = "me", smooth = 6, shake = 0.03, keys = k({ 0, 5, -1, 26, 0, 10, -40, 38 }, { 6, -2, 0, 20, 0, 10, -40, 38 }) },
	{ n = "back", pre = w(44, 5, 24), sec = 4.5, on = "me", smooth = 8, shake = 0.03, keys = k({ 0, 1.6, 1.8, 8, 0, 2.4, -20, 30 }, { 4.5, 1.2, 1.8, 6, 0, 2.6, -20, 30 }) },
})

local k, w = _G.k, _G.walk
return _G.take({
	{ n = "crane", pre = w(70, 5, 40), sec = 7, ease = true, on = "me", smooth = 6, shake = 0.02, keys = k({ 0, 0, -1.8, 13, 0, 3, -20, 40 }, { 7, -4, 12, 40, 0, 18, -60, 46 }) },
	{ n = "look", pre = w(50, 5, 1), sec = 5, ease = true, on = "me", smooth = 8, shake = 0.02, keys = k({ 0, 6, -2, 8, -10, 14, -30, 40 }, { 5, 5, -2, 7, -12, 16, -30, 40 }) },
})

local k, w = _G.k, _G.walk
return _G.take({
	{ n = "wide", pre = w(66, 5, 34), sec = 6, ease = true, on = "me", smooth = 6, shake = 0.03, keys = k({ 0, 6, 0, 26, -2, 9, -40, 38 }, { 6, 2, 0.6, 20, 0, 8, -40, 38 }) },
	{ n = "face", pre = w(46, 5, 24), sec = 5, on = "me", smooth = 8, shake = 0.03, keys = k({ 0, 4.5, 1, -8, -0.4, 1.3, 0, 22 }, { 5, 3.4, 1.2, -7, -0.3, 1.4, 0, 21 }) },
})

local V, F, C3, T, k = Vector3.new, _G.F, _G.C3, _G.T, _G.k
local TS = game:GetService("TweenService")
local function lamp(n, to, sec) local r = workspace:FindFirstChild("FilmRig") local l = r and r:FindFirstChild(n) l = l and l.Lamp if l then TS:Create(l, TweenInfo.new(sec, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Brightness = to }):Play() end end
local R = { C3(150, 190, 255), 6, 60, V(8, 12, 12), 70 }
return _G.take({
	{ n = "reveal", pre = function() _G.wear({ focus = "me", blur = 0.6, depth = 6, pull = 3, rim = { C3(150, 190, 255), 3, 60, V(3, 7, 9), 70 }, key = { C3(255, 224, 190), 0.8, 26, V(-6, 4, -5), 60 } }) task.delay(5.6, function() F("focus", V(20000, 14, 30)) end) end,
		sec = 8.2, ease = true, on = V(20000, 3.4, 46), shake = 0.03, keys = k({ 0, -1.2, 1.2, 6.4, 0.1, 1.5, 0, 24 }, { 5.4, -1.6, 0.2, 9.6, 1.4, 3.4, 0, 36 }, { 8.2, -1.7, 0.1, 10, 1.4, 4, 0, 37 }) },
	{ n = "king", pre = function() _G.wear({ focus = V(20000, 14, 30), blur = 0.6, near = .6, depth = 10, on = V(20000, 12, 30), rim = { C3(150, 190, 255), 6, 60, V(8, 12, 12), 70 }, key = { C3(255, 170, 120), 0, 60, V(-14, 0, -14), 60 } }) task.delay(1, lamp, "key", 2.2, 2.4) end,
		sec = 6, ease = true, on = V(20000, 0, 30), shake = 0.03, keys = k({ 0, 3, 7, 22, 0, 14.4, -4, 40 }, { 6, 1, 8, 16, 0, 14.4, -4, 36 }) },
	{ n = "small", pre = function() F("stand", V(20000, 3.4, 48), V(0, 0, -1)) F("weapon", true)
		_G.wear({ focus = V(20000, 10, 34), blur = 0.12, near = 0.1, depth = 40, on = V(20000, 12, 29), rim = { C3(150, 190, 255), 5, 60, V(-14, 16, 12), 80 }, key = { C3(255, 130, 70), 1.6, 60, V(14, -6, -14), 80 } }) end,
		sec = 5.5, ease = true, on = V(20000, 3.4, 48), shake = 0.03, keys = k({ 0, 3.2, -1.7, 9, -1, 6.5, -14, 48 }, { 5.5, 2, -1.9, 11, -1, 6.5, -14, 46 }) },
	{ n = "sides", sec = 4.5, ease = true, on = V(20000, 3.4, 40), shake = 0.03, keys = k({ 0, 34, 0, 2, 0, 5, -2, 40 }, { 4.5, 31, 0, -1, 0, 5, -2, 40 }) },
})

local r = _G.take2({
	{ n = "charge", pre = function() _G.fight(true, 0.36) end, sec = 5, back = 9, side = 3.5, up = 0.6, look = 0.5, high = 1.6, fov = 52, orbit = 8 },
	{ n = "low", sec = 5, back = 5, side = 8, up = -1.2, look = 0.45, high = 1.8, fov = 46, orbit = -10, roll = 3 },
	{ n = "front", sec = 5, back = -11, side = 3, up = 0.4, look = 0.3, high = 1.6, fov = 44, orbit = 10 },
	{ n = "wide", sec = 5, back = 16, side = 10, up = 3, look = 0.5, high = 1, fov = 40, orbit = 12 },
}) _G.fight(false) return r .. " left " .. #workspace.Enemies:GetChildren()

local r = _G.take2({
	{ n = "charge", pre = function() _G.fight(true, 0.36) end, sec = 5, back = 9, side = 4, up = 0.2, look = 0.5, high = 1.6, fov = 50, orbit = 8 },
	{ n = "low", sec = 6, back = 4, side = 10, up = -1.4, look = 0.45, high = 2.4, fov = 48, orbit = -10, roll = 3 },
	{ n = "front", sec = 6, back = -13, side = 6, up = -0.6, look = 0.3, high = 2, fov = 46, orbit = 14 },
	{ n = "wide", sec = 6, back = 18, side = 12, up = 1, look = 0.5, high = 2, fov = 38, orbit = 12 },
}) _G.fight(false) return r .. " left " .. #workspace.Enemies:GetChildren()

local r = _G.take2({
	{ n = "run", pre = function() _G.fight(true, 0.4, 10) end, sec = 4, back = 10, side = 4, up = -0.8, look = 0.6, high = 6, fov = 54, orbit = 4 },
	{ n = "low", sec = 6, back = 8, side = 15, up = -1.6, look = 0.5, high = 5.5, fov = 52, orbit = -8, roll = 3 },
	{ n = "over", sec = 6, back = 13, side = -7, up = 0, look = 0.5, high = 5, fov = 50, orbit = 10 },
	{ n = "far", sec = 6, back = 16, side = 24, up = 1, look = 0.5, high = 5, fov = 40, orbit = 8 },
}) _G.fight(false) return r .. " " .. tostring(_G.T("where", "blackking"))

local V, k = Vector3.new, _G.k
return _G.take({
	{ n = "rise", pre = function() _G.K("rise", "me") end, sec = 8, on = V(20000, 3.4, 40), shake = 0.12, keys = k({ 0, 1.5, -2, 13, 0, 1.5, 0, 46 }, { 4, -1, -2, 11, 0, 4.5, 0, 46 }, { 8, -2.5, -1.4, 12, 0, 3.5, 0, 42 }) },
	{ n = "rise2", pre = function() _G.K("rise", "me") end, sec = 8, on = V(20000, 3.4, 40), shake = 0.12, keys = k({ 0, 12, 2, 26, 0, 6, 0, 40 }, { 8, -10, 0, 24, 0, 7, 0, 40 }) },
}) .. " | " .. game.HttpService:JSONEncode(_G.F("errs")):sub(1, 400)

local V, k, fly, K = Vector3.new, _G.k, _G.fly, _G.K
local Net = require(game.ReplicatedStorage.Shared.Net)
local Z = V(0, 0, -1)
return _G.take({
	{ n = "ascend", pre = function() fly(V(20000, 3.6, 56), V(0, 4.4, 0), Z) end, sec = 3.6, on = V(20000, 3.4, 56), shake = 0.04, keys = k({ 0, 4, -1.8, 12, 0, 3, -6, 46 }, { 3.6, 4.6, -1.6, 13, 0, 13, -8, 46 }) },
	{ n = "face", pre = function() fly(V(20000, 14, 52), V(0, 0.3, 0), Z) end, sec = 5, ease = true, on = "me", shake = 0.04, keys = k({ 0, -5.4, -2, -9.6, 0, 0.6, 0, 34 }, { 5, -3.4, -1.2, -7, 0.2, 1.1, 0, 28 }) },
	{ n = "eye", sec = 4, ease = true, on = "me", shake = 0.04, keys = k({ 0, 4, 1, 12, -0.6, -0.5, -12, 44 }, { 4, 2.6, 0.4, 9, -0.6, -0.5, -12, 44 }) },
	{ n = "dive", pre = function() fly(V(20000, 30, 88), V(0, -13, -42), V(0, -0.28, -1).Unit) end, sec = 1.35, on = "me", smooth = 14, shake = 0.35, keys = k({ 0, 4, 1.5, -10, 0, 0, 0, 58, 6 }, { 1.35, 2, 0, -8, 0, 0, 0, 62, 2 }) },
	{ n = "dive2", pre = function() fly(V(20000, 30, 88), V(0, -13, -42), V(0, -0.28, -1).Unit) task.delay(1.15, function() Net.Action:FireServer("heavy", Z) end) task.delay(1.4, function() fly(V(20000, 14, 31), V(0, 0, 0), Z) end) end, sec = 2.6, on = "me", smooth = 9, shake = 0.4, keys = k({ 0, 3, 3, 13, 0, -1, -10, 56, -4 }, { 2.6, 5, 0, 13, 0, 1, -8, 60, 0 }) },
	{ n = "slam", pre = function() fly() _G.F("stand", V(20000, 3.4, 34), Z) K("ult", "me", Z) end, sec = 6, on = V(20000, 6, 28), shake = 0.3, keys = k({ 0, 20, -3, 16, 0, 5, 0, 50 }, { 6, 26, -1, 6, 0, 5, 0, 50 }) },
})

local r = _G.take2({
	{ n = "low", pre = function() _G.fight(true, 0.36) end, sec = 5, back = 7, side = 9, up = -1.6, look = 0.45, high = 3, fov = 50, orbit = -8, roll = -3 },
	{ n = "over", sec = 5, back = 11, side = -4, up = 0.4, look = 0.5, high = 2, fov = 48, orbit = 10 },
	{ n = "front", sec = 5, back = -14, side = 5, up = -1, look = 0.3, high = 2.4, fov = 44, orbit = 12 },
}) _G.fight(false) return r

local V, k, fly = Vector3.new, _G.k, _G.fly
local Z = V(0, 0, -1)
return _G.take({
	{ n = "soar", pre = function() fly(V(20000, 12, 92), V(0, 2, -26), Z) end, sec = 4.5, on = "me", smooth = 10, shake = 0.1, keys = k({ 0, 5, 1, 15, -2, 3, -20, 50, 5 }, { 4.5, -4, 3, 17, 0, 2, -20, 52, -5 }) },
	{ n = "side", pre = function() fly(V(20010, 16, 92), V(-2, 1, -26), Z) end, sec = 4, on = "me", smooth = 12, shake = 0.1, keys = k({ 0, 13, -1, -7, 0, 1, 0, 40 }, { 4, 10, 0, -9, 0, 1, 0, 38 }) },
})

local V, k, fly = Vector3.new, _G.k, _G.fly
local Z = V(0, 0, -1)
return _G.take({
	{ n = "soar", pre = function() fly(V(20000, 10, 74), V(0, 2.4, -20), Z) end, sec = 4.5, on = "me", smooth = 10, shake = 0.1, keys = k({ 0, 5, -1, 14, -3, 3.5, -20, 48, 5 }, { 4.5, -5, 2, 17, 0, 3, -20, 50, -5 }) },
	{ n = "side", pre = function() fly(V(20000, 16, 74), V(0, 1, -20), Z) end, sec = 4, on = "me", smooth = 12, shake = 0.1, keys = k({ 0, 12, -1.5, -7, 0, 1.2, 0, 38 }, { 4, 9, 0, -10, 0, 1.2, 0, 36 }) },
})

local k, w = _G.k, _G.walk
return _G.take({
	{ n = "wide", pre = w(72, 5, 40), sec = 7, ease = true, on = "me", smooth = 6, shake = 0.03, keys = k({ 0, 0, 0.2, 26, 0, 13, -40, 62 }, { 7, 0, 0.8, 18, 0, 10, -40, 60 }) },
	{ n = "face", pre = w(44, 5, 1), sec = 6, ease = true, on = "me", smooth = 10, shake = 0.03, keys = k({ 0, 1.2, 1.1, -9, 0.1, 1.9, 0, 36 }, { 6, 0.8, 1.2, -6, 0.1, 1.8, 0, 34 }) },
})

local k, w = _G.k, _G.walk
return _G.take({
	{ n = "wide", pre = w(70, 5, 34), sec = 5, ease = true, on = "me", smooth = 6, shake = 0.03, keys = k({ 0, -3, -1.6, 17, 0, 10, -40, 54 }, { 5, 1, 2, 18, 0, 10, -40, 54 }) },
	{ n = "face", pre = w(44, 5, 1), sec = 4, ease = true, on = "me", smooth = 10, shake = 0.03, keys = k({ 0, -4, -1.2, -7, 0, 1.4, 0, 36 }, { 4, -3.2, -1, -6, 0, 1.5, 0, 34 }) },
})

local k, w = _G.k, _G.walk
return _G.take({ { n = "wide", pre = w(66, 5, 34), sec = 5.5, ease = true, on = "me", smooth = 6, shake = 0.03, keys = k({ 0, 3, -1, 20, 0, 11, -40, 54 }, { 5.5, -1, 0, 16, 0, 11, -40, 54 }) } })

local k, w = _G.k, _G.walk
return _G.take({ { n = "wide", pre = w(66, 5, 34), sec = 5.5, ease = true, on = "me", smooth = 6, shake = 0.03, keys = k({ 0, 3, 0, 20, 0, 10, -40, 54 }, { 5.5, 1, 0.6, 16, 0, 9, -40, 54 }) } })

local k, w = _G.k, _G.walk
return _G.take({
	{ n = "crane", pre = w(70, 5, 40), sec = 7, ease = true, on = "me", smooth = 6, shake = 0.02, keys = k({ 0, 3, -1.8, 11, -6, 6, -20, 50 }, { 7, 4, 9, 30, -14, 20, -60, 60 }) },
	{ n = "look", pre = w(50, 5, 1), sec = 4, ease = true, on = "me", smooth = 8, shake = 0.02, keys = k({ 0, 6, -2, 9, -12, 17, -30, 56 }, { 4, 5, -2, 8, -13, 18, -30, 54 }) },
})

local V, F, C3, k = Vector3.new, _G.F, _G.C3, _G.k
local TS = game:GetService("TweenService")
local function lamp(n, to, sec) local r = workspace:FindFirstChild("FilmRig") local l = r and r:FindFirstChild(n) l = l and l.Lamp if l then TS:Create(l, TweenInfo.new(sec, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Brightness = to }):Play() end end
return _G.take({
	{ n = "reveal", pre = function() _G.wear({ focus = "me", blur = 0.6, depth = 6, pull = 3, rim = { C3(150, 190, 255), 3, 60, V(3, 7, 9), 70 }, key = { C3(255, 224, 190), 0.8, 26, V(-6, 4, -5), 60 } }) task.delay(5, function() F("focus", V(20000, 14, 30)) end) end,
		sec = 7.6, ease = true, on = V(20000, 3.4, 46), shake = 0.03, keys = k({ 0, -0.8, 1.1, 6.2, 0, 1.7, 0, 34 }, { 5, -0.6, 0, 10, 0.2, 5.6, 0, 60 }, { 7.6, -0.6, -0.1, 10.5, 0.2, 6.4, 0, 62 }) },
	{ n = "king", pre = function() _G.wear({ focus = V(20000, 14, 30), blur = 0.6, near = .6, depth = 10, on = V(20000, 12, 30), rim = { C3(150, 190, 255), 6, 60, V(8, 12, 12), 70 }, key = { C3(255, 170, 120), 0, 60, V(-14, 0, -14), 60 } }) task.delay(0.6, lamp, "key", 2.2, 2) end,
		sec = 5, ease = true, on = V(20000, 0, 30), shake = 0.03, keys = k({ 0, 2, 6, 20, 0, 13.4, -4, 56 }, { 5, 0.6, 7, 14, 0, 14, -4, 52 }) },
	{ n = "small", pre = function() F("stand", V(20000, 3.4, 48), V(0, 0, -1)) F("weapon", true)
		_G.wear({ focus = V(20000, 10, 34), blur = 0.12, near = 0.1, depth = 40, on = V(20000, 12, 29), rim = { C3(150, 190, 255), 5, 60, V(-14, 16, 12), 80 }, key = { C3(255, 130, 70), 1.6, 60, V(14, -6, -14), 80 } }) end,
		sec = 5, ease = true, on = V(20000, 3.4, 48), shake = 0.03, keys = k({ 0, 1.6, -1.7, 9, -0.2, 7, -14, 68 }, { 5, 0.8, -1.9, 12, 0, 7, -14, 64 }) },
})

local r = _G.take2({
	{ n = "run", pre = function() _G.fight(true, 0.4, 10) end, sec = 5, back = 10, side = 2, up = -0.8, look = 0.6, high = 6, fov = 70, orbit = 4 },
	{ n = "low", sec = 6, back = 9, side = 8, up = -1.6, look = 0.5, high = 6, fov = 68, orbit = -8, roll = 3 },
	{ n = "over", sec = 6, back = 12, side = -5, up = 0, look = 0.5, high = 5.5, fov = 66, orbit = 10 },
	{ n = "far", sec = 6, back = 14, side = 16, up = 1, look = 0.5, high = 5.5, fov = 60, orbit = 8 },
}) _G.fight(false) return r

local V, k = Vector3.new, _G.k
return _G.take({
	{ n = "still", sec = 3, ease = true, on = V(20000, 3.4, 40), shake = 0.03, keys = k({ 0, -0.6, 1.2, 6.5, 0, 1.6, 0, 34 }, { 3, -0.5, 1.2, 5.6, 0, 1.6, 0, 34 }) },
	{ n = "rise", pre = function() _G.K("rise", "me") end, sec = 6, on = V(20000, 3.4, 40), shake = 0.12, keys = k({ 0, 1.2, -2, 12, 0, 3, 0, 64 }, { 3, -1, -2, 11, 0, 5.5, 0, 64 }, { 6, -2, -1.4, 11, 0, 4.4, 0, 58 }) },
})

local V, k, fly, K = Vector3.new, _G.k, _G.fly, _G.K
local Net = require(game.ReplicatedStorage.Shared.Net)
local Z = V(0, 0, -1)
return _G.take({
	{ n = "ascend", pre = function() fly(V(20000, 3.6, 56), V(0, 3, 0), Z) end, sec = 4, on = V(20000, 3.4, 56), shake = 0.04, keys = k({ 0, 2.4, -1.8, 11, 0, 4, -6, 66 }, { 4, 3, -1.6, 12, 0, 9, -8, 68 }) },
	{ n = "face", pre = function() fly(V(20000, 14, 52), V(0, 0.3, 0), Z) end, sec = 4, ease = true, on = "me", shake = 0.04, keys = k({ 0, -4, -2, -8.6, 0.3, 0.6, 0, 48 }, { 4, -2.6, -1.4, -6.6, 0.3, 1.1, 0, 42 }) },
	{ n = "eye", sec = 4, ease = true, on = "me", shake = 0.04, keys = k({ 0, 2.6, 1, 12, 0, -1, -12, 62 }, { 4, 2, 0.4, 9, 0, -1, -12, 60 }) },
	{ n = "dive2", pre = function() fly(V(20000, 30, 88), V(0, -13, -42), V(0, -0.28, -1).Unit) task.delay(1.15, function() Net.Action:FireServer("heavy", Z) end) task.delay(1.4, function() fly(V(20000, 14, 31), V(0, 0, 0), Z) end) end, sec = 2.6, on = "me", smooth = 9, shake = 0.4, keys = k({ 0, 2, 3, 12, 0, -1, -10, 74, -4 }, { 2.6, 3, 0, 12, 0, 1, -8, 76, 0 }) },
	{ n = "slam", pre = function() fly() _G.F("stand", V(20000, 3.4, 34), Z) K("ult", "me", Z) end, sec = 5, on = V(20000, 6, 28), shake = 0.3, keys = k({ 0, 16, -3, 14, 0, 6, 0, 70 }, { 5, 18, -1, 6, 0, 6, 0, 70 }) },
})

local V, k, fly = Vector3.new, _G.k, _G.fly
return _G.take({
	{ n = "soar", pre = function() fly(V(20000, 10, 74), V(0, 2.4, -20), V(0, 0, -1)) end, sec = 5, on = "me", smooth = 10, shake = 0.1, keys = k({ 0, 4, -1, 14, -7, 5, -20, 62, 5 }, { 5, 1, 2, 16, -9, 5, -20, 64, -4 }) },
})

-- king3 and king2 (after _G.king(46, 17)): he comes out of the dark behind; from the ground; standing up again
local V, C3, F, k = Vector3.new, _G.C3, _G.F, _G.k
_G.reveal = function() F("stand", V(20000, 3.4, 46), V(0, 0, 1)) _G.still() _G.kl(0) _G.wear({ focus = "me", blur = 0.35, depth = 9, rim = { C3(150, 190, 255), 2, 60, V(3, 7, 9), 70 }, key = { C3(255, 224, 190), 0.8, 26, V(-6, 4, -5), 60 } }) task.delay(4.6, _G.kl, 1, 3) end
_G.loom = function() _G.kl(1) F("stand", V(20000, 3.4, 70), V(0, 0, -1)) _G.wear({ focus = V(20000, 13, 29), blur = 0.4, near = 0.3, depth = 12, on = V(20000, 12, 29), rim = { C3(150, 190, 255), 2, 60, V(8, 12, 12), 70 }, key = { C3(255, 170, 120), 0.6, 60, V(-14, 0, -14), 60 } }) end
_G.up = function() _G.kl(1) F("stand", V(20000, 3.4, 52), V(0, 0, -1)) F("weapon", true) _G.wear({ focus = "me", blur = 0.2, near = 0.1, depth = 18, on = V(20000, 3.4, 50), rim = { C3(150, 190, 255), .5, 60, V(5, 9, -9), 70 }, key = { C3(255, 224, 190), 0.12, 26, V(-6, 4, 6), 60 } }) F("walk", V(0, 0, -1), 6, 2.4) end
return _G.take({
	{ n = "reveal", pre = _G.reveal, sec = 9.5, ease = true, on = V(20000, 3.4, 46), shake = 0.03, keys = k({ 0, 1.3, 1.5, 5.6, 0.5, 1.8, -17, 34 }, { 5, 2.4, 0.5, 9, 0.7, 4.8, -17, 42 }, { 9.5, 3.0, 0.2, 10, 0.9, 5.2, -17, 44 }) },
	{ n = "loom", pre = _G.loom, sec = 5, ease = true, on = V(20000, 0, 29), shake = 0.06, keys = k({ 0, 1.6, 1, 14, 0.2, 11, 0, 58, 9 }, { 5, 1.0, 1, 11.5, 0.1, 12, 0, 58, 4 }) },
	{ n = "stand", pre = _G.up, sec = 5, ease = true, on = V(20000, 3.4, 50), shake = 0.03, keys = k({ 0, 3.4, -2.6, 9, 1, 4.0, -20, 48 }, { 5, 2.9, -2.4, 7.6, 1, 4.4, -20, 47 }) },
}) -- upright (v_king2): fov 48 to 60, 74 and 66, the eye nearer the middle

-- prospit3: he stays in the picture to the end
return _G.take({ { n = "crane", pre = _G.walk(70, 5, 40), sec = 7.5, ease = true, on = "me", smooth = 6, shake = 0.02, keys = k({ 0, 2.4, -1.6, 12, 0, 4, -20, 42 }, { 7.5, 1.2, 4.4, 27, 0, 7.5, -40, 46 }) } })
]]
