--[[ Film copies only (tools/solo.ps1 -Film): co-stars. Each is somebody's own Roblox avatar, dressed by server/Avatar as a character and fighting through server/Combat,
as a player would: to the server they are tables that answer like a Player, with a real body. ServerStorage.Cast:Invoke(cmd, ...)
  as uid               the player at the keyboard wears this account's avatar (0: their own)
  add name uid|look char form at look    look instead of a uid: { hair, hat ... } asset ids and skin colour on Roblox's plain body
  do name mode opt     fight { every, abil, boss, near } | go { at, speed, stop } | hold { look } | none
  act name kind slot   light, heavy, ability 1-3, block, dodge          ult name   vial full, then the ultimate
  emote name pose dur  put name cframe   fly name velocity|nil   gone name|nil ]]
local RS, Players, CS = game.ReplicatedStorage, game:GetService("Players"), game:GetService("CollectionService")
local S = game.ServerScriptService:WaitForChild("Server")
local Net = require(RS.Shared.Net)
local Data, Combat, Avatar = require(S.Data), require(S.Combat), require(S.Avatar)
local cast, V = {}, Vector3.new
shared.everyone = function() -- server/Enemies and server/Combat ask this instead of Players:GetPlayers() in a film copy
	local l = Players:GetPlayers() for _, f in cast do table.insert(l, f) end return l
end
local glide
for k, r in Net do
	if typeof(r) == "Instance" and (r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent")) then
		Net[k] = setmetatable({
			FireClient = function(_, to, what, d, ...) if typeof(to) == "Instance" then r:FireClient(to, what, d, ...) elseif what == "dash" and d and d.dir then glide(to, d.dir, d.dist or 10) end end,
			FireAllClients = function(_, ...) r:FireAllClients(...) end }, { __index = function(_, i) return r[i] end })
	end
end
function glide(f, dir, dist) -- what a player's own client does for a dash
	local r = Combat.rootOf(f) if not r then return end
	task.spawn(function() local t0 = os.clock() while os.clock() - t0 < 0.18 and r.Parent do r.AssemblyLinearVelocity = dir * dist / 0.18 task.wait() end if r.Parent then r.AssemblyLinearVelocity *= 0.2 end end)
end
local function me() return Players:GetPlayers()[1] end
local F = {}
function F.as(uid) me():SetAttribute("CastId", uid ~= 0 and uid or nil) Avatar.apply(me()) return "ok" end
local function bare(look) -- Roblox's plain body with this on
	local d = Instance.new("HumanoidDescription")
	for _, k in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do d[k] = Color3.fromHex(look.skin or "EAB892") end
	for _, k in { "Head", "Face", "HairAccessory", "HatAccessory", "FaceAccessory", "NeckAccessory", "BackAccessory", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do if look[k] then d[k] = look[k] end end
	return d
end
local function tracks(f) -- standing, walking, running, falling: Roblox's own animations, which a player's client would play
	local hum, an = f.hum, f.hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", f.hum)
	local function load(id, p) local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id local t = an:LoadAnimation(a) t.Priority, t.Looped = p, true return t end
	local idle, run, fall = load(507766388, Enum.AnimationPriority.Idle), load(913376220, Enum.AnimationPriority.Movement), load(507767968, Enum.AnimationPriority.Movement)
	idle:Play()
	task.spawn(function() while f.Character.Parent do
		local v = f.root.AssemblyLinearVelocity local sp = (v * V(1, 0, 1)).Magnitude
		local air, fly = hum.FloorMaterial == Enum.Material.Air, f.Character:GetAttribute("Flying")
		if sp > 1 and not air and not fly then if not run.IsPlaying then run:Play(0.15) end run:AdjustSpeed(sp / 16) elseif run.IsPlaying then run:Stop(0.15) end
		if air and not fly then if not fall.IsPlaying then fall:Play(0.2) end elseif fall.IsPlaying then fall:Stop(0.15) end
		task.wait(0.05)
	end end)
end
function F.add(name, who, char, form, at, look)
	F.gone(name)
	local uid = type(who) == "number" and who or 0
	local desc = uid > 0 and Players:GetHumanoidDescriptionFromUserId(uid) or bare(who)
	local m = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	m.Name = name
	local attr = {}
	local f = { Character = m, Parent = Players, Name = name, DisplayName = name, UserId = uid > 0 and uid or -(#name * 100 + name:byte(1)), attr = attr, desc = desc }
	function f:GetAttribute(k) return attr[k] end
	function f:SetAttribute(k, v) attr[k] = v end
	function f:IsA(c) return c == "Player" or c == "Instance" end
	function f:FindFirstChildOfClass() return nil end
	function f:FindFirstChild() return nil end
	function f:Kick() end
	f.hum, f.root = m:WaitForChild("Humanoid"), m:WaitForChild("HumanoidRootPart")
	f.hum.BreakJointsOnDeath = false
	for _, d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
	m:PivotTo(CFrame.lookAt(at, look and V(look.X, at.Y, look.Z) or at + V(0, 0, -1)))
	m.Parent = workspace
	pcall(function() f.root:SetNetworkOwner(nil) end)
	cast[name] = f
	local p = Data.load(f)
	p.XP, p.Selected, p.Form = Data.get(me()).XP, char, form or "O"
	p.Owned[char .. "_O"], p.Owned[char .. "_GT"] = true, true
	Avatar.apply(f)
	f.hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	attr.Run = me():GetAttribute("Run")
	tracks(f)
	CS:AddTag(m, "Cast")
	f.brain = task.spawn(function() while m.Parent do pcall(function()
		attr.Run, attr.Zone = me():GetAttribute("Run"), me():GetAttribute("Zone")
		f.hum.Health = f.hum.MaxHealth
		local o, r = f.opt or {}, f.root
		if f.mode == "fight" then
			local best, bd = nil, 1e9
			for e in Combat.enemies do if e.alive and not e.dummy and e.runId == attr.Run and not Combat.isAlly(e) and (not o.boss or e.def.boss) then local d = (e.root.Position - r.Position).Magnitude if d < bd then best, bd = e, d end end end
			if best then
				local dir = (best.root.Position - r.Position) * V(1, 0, 1) dir = dir.Magnitude > 0.1 and dir.Unit or V(0, 0, -1)
				local keep = o.near or 6
				f.hum:MoveTo(best.root.Position - (CFrame.Angles(0, math.rad(o.side or 0), 0) * dir) * keep)
				if (r.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude < 5 then m:PivotTo(CFrame.lookAt(r.Position, r.Position + dir)) end
				if bd < math.max(keep + 5, 11) and os.clock() - (f.last or 0) > (o.every or 0.42) then
					f.last, f.n = os.clock(), (f.n or 0) + 1
					if o.abil and f.n % o.abil == 0 then Combat.state(f).cds = {} Combat.handleAction(f, "ability", dir, f.n // o.abil % 2 + 1)
					else Combat.handleAction(f, f.n % 4 == 0 and "heavy" or "light", dir) end
				end
			end
		elseif f.mode == "go" then
			f.hum.WalkSpeed = o.speed or 16
			if o.at and (o.at - r.Position).Magnitude > 1.5 then f.hum:MoveTo(o.at) elseif o.look then m:PivotTo(CFrame.lookAt(r.Position, V(o.look.X, r.Position.Y, o.look.Z))) f.mode = "none" end
		end
	end) task.wait(0.1) end end)
	return "added " .. name
end
function F.mode(name, mode, opt) for n, f in cast do if name == "all" or n == name then f.mode, f.opt = mode, opt if mode == "none" or mode == "hold" then f.hum:MoveTo(f.root.Position) if opt and opt.look then f.Character:PivotTo(CFrame.lookAt(f.root.Position, V(opt.look.X, f.root.Position.Y, opt.look.Z))) end end end end return mode end
F["do"] = F.mode
function F.act(name, kind, slot, dir) local f = cast[name] if kind == "ability" then Combat.state(f).cds = {} end Combat.handleAction(f, kind, dir or f.root.CFrame.LookVector, slot) return kind end
function F.ult(name, dir) local f = name == "me" and me() or cast[name] Combat.devFill(f) Combat.state(f).cds = {} Combat.handleAction(f, "ability", dir or f.Character:GetPivot().LookVector, 3) return "ult" end
function F.emote(name, pose, dur) for n, f in cast do if name == "all" or n == name then Combat.fx("emote", { char = f.Character, pose = pose, dur = dur }) end end return pose end
function F.put(name, cf) (name == "me" and me() or cast[name]).Character:PivotTo(cf) return "put" end
function F.fly(name, v)
	local f = cast[name] local lv = f.root:FindFirstChild("FilmFly")
	if not v then if lv then lv:Destroy() end f.Character:SetAttribute("Flying", nil) return "down" end
	if not lv then lv = Instance.new("LinearVelocity") lv.Name, lv.Attachment0, lv.RelativeTo, lv.MaxForce = "FilmFly", f.root.RootAttachment, Enum.ActuatorRelativeTo.World, 1e6 lv.Parent = f.root end
	f.Character:SetAttribute("Flying", true) lv.VectorVelocity = v return "up"
end
function F.rise(name) return task.spawn(Avatar.transform, name == "me" and me() or cast[name]) and "rising" end -- becoming who they are, with its cinematic
function F.wear(name, char, form) local f = cast[name] local p = Data.get(f) p.Selected, p.Form = char, form p.Owned[char .. "_" .. form] = true Avatar.apply(f) return char end
function F.gone(name) for n, f in cast do if not name or n == name then cast[n] = nil Combat.reset(f) f.Character:Destroy() end end return "gone" end
function F.where() local o = {} for n, f in cast do table.insert(o, n .. " " .. tostring(f.root.Position) .. " " .. tostring(f.mode)) end return table.concat(o, "\n") end
local hook = Instance.new("BindableFunction") hook.Name = "Cast" hook.Parent = game.ServerStorage
hook.OnInvoke = function(cmd, ...) return F[cmd](...) end
local net = Instance.new("RemoteFunction") net.Name = "CastR" net.Parent = RS -- the same for a script on the client, so that a shot can be one script
net.OnServerInvoke = function(_, where, ...) return (where == "cast" and hook or game.ServerStorage.TestHook):Invoke(...) end
