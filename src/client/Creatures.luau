--[[ Animates the part-built underlings on each client by offsetting their welds: walk cycles, attack wind-ups,
flinches and death tumbles. Purely visual; hitboxes follow the server's root part. ]]

local RunService = game:GetService("RunService")
local Creatures = {}
local A, N = CFrame.Angles, CFrame.new
local rigs = {}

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

function Creatures.windup(model, dur) local r = rigOf(model) if r then r.windT, r.windDur = os.clock(), dur end end
function Creatures.flinch(model) local r = rigOf(model) if r then r.hitT = os.clock() end end
function Creatures.die(model) local r = rigOf(model) if r then r.dieT = os.clock() end end

local function swing(offset, h, angle) -- rotate a limb about its top end instead of its middle
	return offset * N(0, h / 2, 0) * A(angle, 0, 0) * N(0, -h / 2, 0)
end

RunService.PreSimulation:Connect(function(dt)
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return end
	local cam, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for _, model in folder:GetChildren() do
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
			if k < 1 then body *= N(0, 0, 0.5 * (1 - k) * scale) * A(0.5 * (1 - k), 0, 0) else r.hitT = nil end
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
