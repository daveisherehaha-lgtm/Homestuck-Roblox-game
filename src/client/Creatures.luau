--[[ Animates the part-built underlings on each client by offsetting their welds: walk cycles, attack wind-ups,
flinches and death tumbles. Purely visual; hitboxes follow the server's root part. ]]

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local U = require(script.Parent.Underlings)
local Content = require(game:GetService("ReplicatedStorage").Shared.Content)
local Creatures = {}
local A, N = CFrame.Angles, CFrame.new
local rigs = {}

--[[ Sculpted bodies (client/Underlings). The server's model keeps its rig, AI and hitbox; its old parts are hidden here
and the sculpted body rides on its root, inside the model, so hit flashes, the prime outline and the close-ups' hiding
reach it too. Until a kind's body is built (about 3 s each, all of them in the background from the start), or if
building fails (a published game without "Allow Mesh / Image APIs"), the old body simply stays. ]]
local LOOKS = { imp = U.IMPS, ogre = U.OGRES, basilisk = U.BASILISKS, lich = U.LICHES, jacknoir = U.JACKS, lilcal = U.CAL, blackking = U.KINGS, bro = U.BRO, snowman = U.SNOWMAN }
for kind, looks in U.CREW do LOOKS[kind] = looks end
for kind, looks in U.ROBOTS do LOOKS[kind] = looks end
for kind, looks in U.FELT do LOOKS[kind] = looks end
for kind, looks in U.EXILES do LOOKS[kind] = looks end
for kind, looks in U.CONDESCE do LOOKS[kind] = looks end
for kind, looks in U.ENGLISH do LOOKS[kind] = looks end
local bodies, ready, wanted, asked = {}, {}, {}, {}
local AWAY = Vector3.new(0, -600, 0) -- where a body is while its owner is out of sight

local function keyOf(model)
	local kind = model:GetAttribute("Kind")
	local looks = kind and LOOKS[kind]
	if not looks then return nil end
	local v = ((model:GetAttribute("Look") or 1) - 1) % #looks + 1
	return kind .. ":" .. v, kind, v
end

local FIRST = { "imp", "ogre", "basilisk", "lich", "blackking", "jacknoir", "bro" } -- every first floor has the four, and who ends a session or drops in on it comes next: before anybody who may never turn up
for _, kind in FIRST do
	for v = 1, #LOOKS[kind] do table.insert(wanted, kind .. ":" .. v) end
end
for kind, looks in LOOKS do
	if table.find(FIRST, kind) then continue end
	for v = 1, #looks do table.insert(wanted, kind .. ":" .. v) end
end
for kind, looks in U.FOREBEARS do LOOKS[kind] = looks end -- after the queue: only when one is asked for
task.spawn(function() -- one at a time; a kind seen in a fight jumps the queue
	while true do
		local key = table.remove(wanted, 1)
		if not key then task.wait(0.2) continue end
		if ready[key] == nil then
			local kind, v = key:match("^(%a+):(%d+)$")
			local ok, err = pcall(function() U.new(kind, tonumber(v)):Destroy() end)
			ready[key] = ok
			if not ok then warn("[Creatures] couldn't build " .. key .. ", keeping the old body: " .. tostring(err)) end
		end
	end
end)

local function attach(model)
	local key, kind, v = keyOf(model)
	if not key then return nil end
	if ready[key] ~= true then
		if ready[key] == nil and not asked[key] then asked[key] = true table.insert(wanted, 1, key) end
		return nil
	end
	local root, hum = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return nil end
	local body = U.new(kind, v)
	local function hide(p) -- Transparency, not LocalTransparencyModifier: FX and Kits reset that one
		if p:IsDescendantOf(body) then return end
		if (p:IsA("BasePart") and p ~= root) or p:IsA("Decal") then p.Transparency = 1 elseif p:IsA("SurfaceGui") then p.Enabled = false end
	end
	for _, p in model:GetDescendants() do hide(p) end
	model.DescendantAdded:Connect(hide) -- parts that replicate after this (Jack's sword did)
	body.Name = "Body"
	-- a boss is built to its size (Enemies BOSS.scale); the sculpted one already is, so only later scaling counts
	local b = { body = body, root = root, hum = hum, h = body.PrimaryPart.Size.Y, base = model:FindFirstChild("UpperTorso") and model:GetScale() or 1,
		bar = root:FindFirstChildOfClass("BillboardGui") }
	b.crowd = kind == "imp" or kind == "ogre" or kind == "basilisk" or kind == "lich"
	bodies[model] = b
	body.Parent = model
	return b
end

-- A body standing between the camera and you goes thin, so a big foe behind you can't hide the whole fight. (The floors are open, so the
-- camera never has a wall to push it in; it's always a body.)
local THIN = 0.97 -- all but gone, or every part would show through every other; what is left of it is one flat shape with an ink line round it
local function thin(b, s, at, cam, head, dt)
	local want = 0
	if head then
		local wide = b.body.PrimaryPart.Size.X * s * 0.5
		local big = b.h * s > 8
		local r = big and math.max(b.body.PrimaryPart.Size.X, b.h * 0.34) * s * 0.5 + 1 or wide * 0.8 -- somebody small only when he is right in front of you
		local line = head - cam
		local t = math.clamp((at + Vector3.new(0, b.h * s * 0.5, 0) - cam):Dot(line) / math.max(line:Dot(line), 0.01), 0, 1)
		local p = cam + line * t
		local flat = (p - at) * Vector3.new(1, 0, 1)
		if big and b.crowd and ((head - at) * Vector3.new(1, 0, 1)).Magnitude < wide + 0.5 then want = THIN -- you are standing in him
		elseif t < (big and b.crowd and 0.95 or 0.86) and flat.Magnitude < r and p.Y > at.Y - 1 and p.Y < at.Y + b.h * s + 1 then want = b.crowd and THIN or 0.7 end -- a boss stays somebody
	end
	local was = b.thin or 0
	local now = was + math.clamp(want - was, -dt * 5, dt * 5)
	if b.crowd then -- drawn or an outline, nothing between; and an outline for a moment at least, so that he doesn't flicker
		local t = os.clock()
		if want > 0 then b.thinT = t end
		now = t - (b.thinT or -1) < 0.3 and THIN or 0
	end
	if now == was then return end
	b.thin = now
	for _, p in b.body:GetDescendants() do
		if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = now end
	end
	local flat = now > 0.8
	if flat and not b.hue then -- the line in the colour of the grist he is made of, light enough to see on any floor
		b.hue = Color3.fromRGB(19, 18, 28)
		for _, g in Content.grist do
			if b.body.Parent and b.body.Parent.Name:find(g[1], 1, true) then
				local h, sat, val = Color3.fromHex(g[2]):ToHSV()
				b.hue = Color3.fromHSV(h, sat, math.max(val, 0.75))
			end
		end
	end
	if flat and not b.flat then
		local h = Instance.new("Highlight")
		h.FillColor, h.FillTransparency, h.OutlineColor, h.OutlineTransparency = Color3.fromRGB(237, 235, 240), 0.95, b.hue, 0
		h.DepthMode, h.Parent = Enum.HighlightDepthMode.Occluded, b.body
		b.flat = h
	elseif not flat and b.flat then
		b.flat:Destroy()
		b.flat = nil
	end
end

-- Somebody as tall as the Black King was a skirt and two boots from where the camera follows you. Near anybody that size it stands further back, and it
-- goes back to where you had it afterwards.
local TALL, REACH = 9, 48 -- studs: how tall counts, and from how near
local mine -- where the player had the camera
local function standBack(cam, tall, dt)
	local pl = Players.LocalPlayer
	local want = tall > TALL and math.clamp(tall * 1.75, 16, 34) or 0
	if want == 0 and not mine then return end
	if cam.CameraType == Enum.CameraType.Scriptable then return end
	local d = (cam.CFrame.Position - cam.Focus.Position).Magnitude
	if want > 0 then
		mine = mine or d
		local now = pl.CameraMinZoomDistance
		if now < want then pl.CameraMinZoomDistance = math.min(want, math.max(now, math.min(d, want)) + dt * 16) end
	else
		pl.CameraMinZoomDistance = 0.5
		if d > mine + 0.5 and mine > 2 then -- walked in, not jumped
			pl.CameraMaxZoomDistance = math.max(mine, d - dt * 16)
		else
			pl.CameraMaxZoomDistance, mine = game:GetService("StarterPlayer").CameraMaxZoomDistance, nil
		end
	end
end

local shoved
RunService.PreRender:Connect(function(dt)
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return end
	local cam = workspace.CurrentCamera
	local me = Players.LocalPlayer.Character
	local head = cam.CameraType ~= Enum.CameraType.Scriptable and me and me:FindFirstChild("HumanoidRootPart") -- the middle of you: an imp hides no more than that
	head = head and head.Position
	local tall = 0
	local all = folder:GetChildren()
	for _, model in CollectionService:GetTagged("HS_Sculpted") do table.insert(all, model) end -- story characters (server/Story), who are nobody's enemy
	for _, model in all do
		local b = bodies[model] or attach(model)
		if not b or not b.root.Parent then continue end
		local root = b.root
		local s = model:GetScale() / b.base
		if math.abs(b.body:GetScale() - s) > 1e-3 then b.body:ScaleTo(s) end
		local down = root.Size.Y / 2 + b.hum.HipHeight -- U.new's root is at the feet; the server's is mid-body
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		b.hid = model:GetAttribute("Hid") and AWAY or nil -- in his oven (client/FX H.oven)
		local at = root.Position - Vector3.new(0, down, 0) + (b.hid or Vector3.zero)
		local push = shoved(b, s)
		if b.held and os.clock() - b.held.t < b.held.dur and not b.hid and b.was and (b.was - at).Magnitude < 4 then at = b.was else b.held, b.was = nil, at end
		b.body.PrimaryPart.CFrame = CFrame.new(at) * push * CFrame.lookAlong(Vector3.zero, look.Magnitude > 0.01 and look or Vector3.new(0, 0, -1))
		if b.bar then b.bar.StudsOffsetWorldSpace = Vector3.new(0, b.h * s - down + 0.6, 0) end
		thin(b, s, at, cam.CFrame.Position, head, dt)
		if head and not b.hid and b.h * s > tall and ((at - head) * Vector3.new(1, 0, 1)).Magnitude < REACH and b.hum.Health > 0 and model.Parent == folder then tall = b.h * s end
	end
	standBack(cam, tall, dt)
	for model in bodies do
		if not model.Parent then bodies[model] = nil end
	end
end)

local function rigOf(model)
	local r = rigs[model]
	if r then return r end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	r = { root = root, joints = {}, phase = math.random() * 6, speed = 0, h = root.Size.Y }
	for _, w in model:GetDescendants() do
		if w:IsA("Weld") and w:GetAttribute("Role") then
			table.insert(r.joints, { w = w, role = w:GetAttribute("Role"), side = w:GetAttribute("Side"), h = w.Part1.Size.Y })
		end
	end
	if #r.joints == 0 then return nil end -- still replicating, or a humanoid boss (Poses animates those)
	rigs[model] = r
	return r
end

-- Whether a kind's sculpted body can be copied yet; asking for one that can't puts it next in line (client/Gallery).
function Creatures.built(kind, v)
	local key = kind .. ":" .. v
	if ready[key] == nil and not asked[key] then asked[key] = true table.insert(wanted, 1, key) end
	return ready[key] == true
end
-- The sculpted body standing in for a model, and its kind.
function Creatures.body(model)
	local b = model and bodies[model]
	if b then return b.body, model:GetAttribute("Kind") end
	return nil
end
function Creatures.play(model, name) -- a person's own move (client/Underlings U.play)
	local b = bodies[model]
	return b ~= nil and U.play(b.body, name)
end
-- Each returns true if it animated something (FX sends a humanoid boss without a sculpted body to Poses instead).
function Creatures.windup(model, dur)
	local b = bodies[model]
	if b then U.attack(b.body, dur) return true end
	local r = rigOf(model)
	if r then r.windT, r.windDur = os.clock(), dur end
	return r ~= nil
end
-- weight: 1 for a light hit, 2 for a heavy one (server/Combat). A sculpted body plays its own hurt move, and is shoved and tipped the way the blow
-- went as well: how far goes by the weight, and by how big it is.
function Creatures.flinch(model, weight, dir)
	weight = weight or 1
	local b = bodies[model]
	if b then
		if weight >= 0.7 then U.hurt(b.body) end
		local flat = dir and dir * Vector3.new(1, 0, 1) or -b.root.CFrame.LookVector
		if flat.Magnitude > 0.01 then b.shove = { t = os.clock(), dir = flat.Unit, w = weight, dur = 0.16 + 0.12 * weight } end
		return
	end
	local r = rigOf(model) if r then r.hitT, r.hitW = os.clock(), weight end
end
function Creatures.freeze(model, dur) -- whoever was hit stands still for a moment too: that is what makes a blow land
	local b = bodies[model]
	if b then b.held = { t = os.clock(), dur = dur } end
end
function shoved(b, s) -- where the shove has the body now, as a move in world space about its feet
	local v = b.shove
	if not v then return CFrame.identity end
	local k = (os.clock() - v.t) / v.dur
	if k >= 1 then b.shove = nil return CFrame.identity end
	local h = (k < 0.15 and k / 0.15 or (1 - (k - 0.15) / 0.85) ^ 2) * v.w * math.clamp(6 / (b.h * s), 0.25, 1)
	return CFrame.new(v.dir * 0.55 * h) * CFrame.fromAxisAngle(Vector3.yAxis:Cross(v.dir), 0.13 * h)
end
local FLY = 0.46 -- seconds in the air
local function fly(b, blow) -- the last blow takes them off their feet: up, over and down, stopping short of a wall
	local part, h = b.body.PrimaryPart, b.h * b.body:GetScale()
	local from, dir = part.CFrame, (blow.dir * Vector3.new(1, 0, 1)).Unit
	local light = math.clamp(6 / h, 0.3, 1)
	local far, up = (4 + 6 * blow.w) * light, (1.4 + 1.5 * blow.w) * light
	local ps = RaycastParams.new()
	ps.FilterType, ps.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { workspace:FindFirstChild("Enemies"), b.body, Players.LocalPlayer.Character }
	local wall = workspace:Raycast(from.Position + Vector3.new(0, h / 2, 0), dir * (far + 2), ps)
	if wall then far = math.max(wall.Distance - 2, 0) end
	local t0, axis, conn = os.clock() + 0.05, Vector3.yAxis:Cross(dir), nil
	conn = RunService.PreRender:Connect(function()
		local k = math.clamp((os.clock() - t0) / FLY, 0, 1)
		if not part.Parent then conn:Disconnect() return end
		local mid = Vector3.new(0, h / 2, 0)
		part.CFrame = CFrame.new(from.Position + dir * far * (1 - (1 - k) ^ 1.7) + Vector3.new(0, up * 4 * k * (1 - k), 0) + mid) * CFrame.fromAxisAngle(axis, 0.9 * k * math.min(blow.w, 2)) * CFrame.new(-mid) * from.Rotation
		if k >= 1 then conn:Disconnect() end
	end)
	return from.Position + dir * far
end
-- quick: down, and then it is grist (client/FX H.death). blow: { dir, w } of what did it. Returns where they come down and how long that takes, if it threw them.
function Creatures.die(model, quick, blow)
	local b = bodies[model]
	if b then -- the server deletes its model 0.5 s after death (bosses 1.6 s), before the death move ends
		bodies[model] = nil
		b.body.Parent = workspace
		if b.hid then b.body.PrimaryPart.CFrame -= b.hid end
		U.die(b.body)
		if quick and blow and blow.dir and blow.w and (blow.dir * Vector3.new(1, 0, 1)).Magnitude > 0.05 then
			Debris:AddItem(b.body, FLY + 0.1)
			return fly(b, blow), FLY + 0.06
		end
		Debris:AddItem(b.body, quick and 0.85 or 4)
		return
	end
	local r = rigOf(model) if r then r.dieT = os.clock() end
end

local function swing(offset, h, angle) -- rotate a limb about its top end instead of its middle
	return offset * N(0, h / 2, 0) * A(angle, 0, 0) * N(0, -h / 2, 0)
end

RunService.PreSimulation:Connect(function(dt)
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return end
	local cam, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for _, model in folder:GetChildren() do
		if bodies[model] then continue end
		local r = rigOf(model)
		if not r or not r.root.Parent or (r.root.Position - cam).Magnitude > 220 then continue end
		local v = r.root.AssemblyLinearVelocity
		r.speed += (math.min(Vector3.new(v.X, 0, v.Z).Magnitude, 24) - r.speed) * math.min(1, dt * 10)
		local go = math.min(r.speed / 10, 1)
		r.phase += dt * (2.2 + r.speed * 1.5 / math.sqrt(r.h))
		local s, scale = math.sin(r.phase), r.h / 2
		-- wind-up: rear back, then snap forward as the hit lands
		local lean, reach, lift = -0.12 * go, 0, math.abs(s) * 0.18 * go * scale + math.sin(t * 2 + r.phase) * 0.03 * scale
		if r.windT then
			local k = (t - r.windT) / r.windDur
			if k < 1 then
				local e = 1 - (1 - k) ^ 2
				lean, reach, lift = 0.45 * e, 2.4 * e, lift + 0.2 * e * scale
			elseif k < 1 + 0.35 / r.windDur then
				local e = 1 - (k - 1) * r.windDur / 0.35
				lean, reach = -0.75 * e, 0.9 * e
			else
				r.windT = nil
			end
		end
		local body = N(0, lift, 0) * A(lean, 0, s * 0.09 * go)
		if r.hitT then
			local k = (t - r.hitT) / 0.25
			local w = r.hitW or 1
			if k < 1 then body *= N(0, 0, 0.5 * w * (1 - k) * scale) * A(0.5 * w * (1 - k), 0, 0) else r.hitT = nil end
		end
		if r.dieT then
			local k = math.min(1, (t - r.dieT) / 0.45)
			body = N(0, math.sin(k * math.pi) * 1.5 * scale - k * scale, k * 2 * scale) * A(k * 1.7, k * 1.2, 0) * body
		end
		for _, j in r.joints do
			local w = j.w
			if not w.Parent then continue end
			if w.C0 ~= j.written then j.base = w.C0 end -- the server rescaled this enemy
			local c = j.base
			if j.role == "leg" then
				c = (r.dieT and body or CFrame.identity) * swing(c, j.h, s * j.side * 0.75 * go)
			elseif j.role == "arm" then
				c = body * swing(c, j.h, reach - s * j.side * 0.6 * go)
			elseif j.role == "tail" then
				c = body * N(math.sin(r.phase * 1.2 - j.side * 0.8) * 0.16 * j.side * scale, 0, 0) * c
			elseif j.role == "head" then
				c = body * A(math.sin(r.phase * 2) * 0.04, 0, s * 0.05) * c
			else
				c = body * c
			end
			w.C0 = c
			j.written = w.C0
		end
	end
	for model in rigs do
		if not model.Parent then rigs[model] = nil end
	end
end)

return Creatures
