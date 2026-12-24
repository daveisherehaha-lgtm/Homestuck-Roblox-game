--[[ Film copies only: the camera and what a shot needs. _G of a Studio script isn't ours, so everything goes through ReplicatedStorage.Film:Invoke(cmd, ...)
  shot { sec, keys = { { t, eye, look, fov, roll } ... }, on = model name or point, smooth, shake, hud }   one curved path; eye and look are measured from `on` (turned with it if turn)
  duel { a, b, back, side, up, look, high, fov, orbit, zoom, roll }   keeps two bodies in the picture    cut   hud on|off   real module fn ... ]]
local RS, RunS, Players, CS = game.ReplicatedStorage, game:GetService("RunService"), game:GetService("Players"), game:GetService("CollectionService")
local pl, cam, V = Players.LocalPlayer, workspace.CurrentCamera, Vector3.new
local C = script.Parent:WaitForChild("Client")
local errs = {}
game:GetService("LogService").MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(errs, m:sub(1, 260)) end end)
local Poses = require(C:WaitForChild("Poses"))
for _, m in CS:GetTagged("Cast") do Poses.track(m) end
CS:GetInstanceAddedSignal("Cast"):Connect(Poses.track)
local function stop() pcall(function() RunS:UnbindFromRenderStep("Film") end) end
local function cr(a, b, c, d, t) return 0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t) end
local function root(n)
	if typeof(n) == "Vector3" then return n end
	local m = typeof(n) == "Instance" and n or n == "me" and pl.Character or workspace:FindFirstChild(n) or workspace:FindFirstChild(n, true)
	local r = m and (m:IsA("BasePart") and m or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
	return r
end
local function at(n) local r = root(n) return typeof(r) == "Vector3" and r or r and r.Position end
local function sway(t, s) return V(math.noise(t * 0.9, 1.3), math.noise(t * 0.8, 7.3), math.noise(t * 0.7, 13.3)) * s end
local F = {}
function F.shot(o)
	stop()
	local keys, t0, base, turn, last = o.keys, os.clock(), nil, nil, os.clock()
	RunS:BindToRenderStep("Film", 3000, function()
		local now = os.clock() local t, dt = (now - t0), now - last last = now
		local i = 1 while keys[i + 2] and keys[i + 1][1] <= t do i += 1 end
		local b, c = keys[i], keys[i + 1] or keys[i] local a, d = keys[i - 1] or b, keys[i + 2] or c
		local k = c == b and 0 or math.clamp((t - b[1]) / (c[1] - b[1]), 0, 1)
		if o.ease then k = k * k * (3 - 2 * k) end
		local r = o.on and root(o.on) local want = typeof(r) == "Vector3" and r or r and r.Position or base or Vector3.zero
		base = base and o.smooth and base:Lerp(want, 1 - math.exp(-dt * o.smooth)) or want
		if o.turn and not turn and typeof(r) == "Instance" then turn = r.CFrame.Rotation end
		local rot = turn or CFrame.identity
		local j = sway(t, o.shake or 0.1)
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = cr(a[4], b[4], c[4], d[4], k)
		cam.CFrame = CFrame.lookAt(base + rot * cr(a[2], b[2], c[2], d[2], k) + j, base + rot * cr(a[3], b[3], c[3], d[3], k) + j * 0.4) * CFrame.Angles(0, 0, math.rad(cr(a[5] or 0, b[5] or 0, c[5] or 0, d[5] or 0, k)))
	end)
	if o.sec then task.wait(o.sec) end
	return "shot"
end
function F.duel(o)
	stop()
	local t0, last, a, b, dir = os.clock(), os.clock(), nil, nil, nil
	RunS:BindToRenderStep("Film", 3000, function()
		local now = os.clock() local t, dt = now - t0, now - last last = now
		local pa, pb = at(o.a), at(o.b) if not pa then return end pb = pb or b or pa + V(0, 0, -10)
		a = a and a:Lerp(pa, 1 - math.exp(-dt * (o.smooth or 9))) or pa b = b and b:Lerp(pb, 1 - math.exp(-dt * 6)) or pb
		local d = (b - a) * V(1, 0, 1) if d.Magnitude > 2 then dir = dir and dir:Lerp(d.Unit, 1 - math.exp(-dt * 3)).Unit or d.Unit end dir = dir or V(0, 0, -1)
		local q = CFrame.Angles(0, math.rad((o.yaw or 0) + (o.orbit or 0) * t), 0) * dir
		local eye = a - q * (o.back + (o.zoom or 0) * t) + V(-q.Z, 0, q.X) * o.side + V(0, o.up + (o.rise or 0) * t, 0)
		local look = a:Lerp(b, o.look) + V(0, o.high, 0)
		local j = sway(t * 1.4, 0.35)
		cam.CameraType, cam.FieldOfView = Enum.CameraType.Scriptable, o.fov + (o.dolly or 0) * t
		cam.CFrame = CFrame.lookAt(eye + j, look + j * 0.3) * CFrame.Angles(0, 0, math.rad(o.roll or 0))
	end)
	if o.sec then task.wait(o.sec) end
	return "duel"
end
function F.cut() stop() cam.CameraType, cam.FieldOfView = Enum.CameraType.Custom, 70 return "cut" end
local off = false
function F.hud(on) off = not on for _, g in pl.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then if off then if g.Enabled then g:SetAttribute("FilmOff", true) g.Enabled = false end elseif g:GetAttribute("FilmOff") then g.Enabled = true g:SetAttribute("FilmOff", nil) end end end return on end
function F.tags(on) _G.noTags = not on return on end
function F.lobby() local Menu, UI = require(C.Menu), require(C.UI) local t = os.clock() while UI.menuOpen and os.clock() - t < 60 do Menu.play() task.wait(0.5) end return UI.menuOpen end
function F.real(m, fn, ...) return require(C[m])[fn](...) end
function F.errs() local e = errs errs = {} return e end
RunS.RenderStepped:Connect(function() -- names over heads, prompts and the owner's plate have no business in a film
	if not _G.noTags then return end
	for _, m in CS:GetTagged("Cast") do local h = m:FindFirstChild("Head") local t = h and h:FindFirstChild("HSTag") if t then t.Enabled = false end end
	local h = pl.Character and pl.Character:FindFirstChild("Head") local t = h and h:FindFirstChild("HSTag") if t then t.Enabled = false end
	for _, g in pl.PlayerGui:GetChildren() do if g:IsA("BillboardGui") and g.Name == "OwnerPlate" then g.Enabled = false end end
end)
_G.noTags = true
local f = Instance.new("BindableFunction") f.Name = "Film" f.Parent = RS
f.OnInvoke = function(cmd, ...) return F[cmd](...) end
