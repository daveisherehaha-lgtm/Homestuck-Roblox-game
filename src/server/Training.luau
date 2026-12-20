--[[ Training: Dave and Bro's apartment rooftop in Houston, where they strife. A place of its own, through a gate in the
lobby. Along the parapet stand practice imps that never hit back; in the middle is the strife drill: whoever starts it
sends waves of underlings at everyone on the roof, each wave tougher than the last, and every wave cleared pays
Echeladder XP (shared/Progress.drillXP). A drill ends when a wave's clock runs out or the roof is empty.
The best wave anyone reached is kept in profile.Training.best. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)
local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Enemies = require(script.Parent.Enemies)
local Combat = require(script.Parent.Combat)

local Training = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local O = Content.TRAINING
local SPAWN = O + V(0, 4, 40)
local ZONE = "rooftop" -- the Zone attribute: drill underlings only chase players up here (server/Enemies)
local WAVE_TIME, BREAK = 75, 4 -- seconds to clear a wave, and the breather before the next

local m = Instance.new("Model")
m.Name = "Floor_rooftop"
m:SetAttribute("Center", O)
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

local function solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = hex(color), Material = mat or "Concrete", Parent = m }) end
local function neon(size, cf, color) return K.part(size, cf, hex(color), "Neon", m) end

local function inside(pl) return pl:GetAttribute("Floor") == "rooftop" end
local function roof() -- everyone on the roof
	local out = {}
	for _, pl in Players:GetPlayers() do if inside(pl) then table.insert(out, pl) end end
	return out
end
local function tell(text, color) for _, pl in roof() do Data.toast(pl, text, color) end end

------------------------------------------------------------------ the strife drill
local drill -- { wave, left, deadline, enemies }
local padLabel

local function showBest()
	local best = 0
	for _, pl in Players:GetPlayers() do
		local p = Data.get(pl)
		if p and p.Training then best = math.max(best, p.Training.best or 0) end
	end
	if padLabel then padLabel.Text = best > 0 and ("STRIFE DRILL · BEST HERE: WAVE " .. best) or "STRIFE DRILL" end
end

local function stop(why)
	if not drill then return end
	for e in drill.enemies do
		e.alive = false
		Combat.enemies[e] = nil
		if e.model.Parent then e.model:Destroy() end
	end
	tell(why .. " · REACHED WAVE " .. drill.wave, "FF5A5A")
	drill = nil
	showBest()
end

local nextWave
local function died(e)
	if not drill or not drill.enemies[e] then return end
	drill.enemies[e] = nil
	drill.left -= 1
	local pl = e.lastAttacker
	local p = pl and Data.get(pl)
	if p then
		p.Kills += 1
		Data.bump(pl, "kills")
		Data.addXP(pl, e.def.grist) -- a little for the kill itself; the wave pays the rest
	end
	if drill.left > 0 then return end
	local wave, xp = drill.wave, Progress.drillXP(drill.wave)
	for _, who in roof() do
		local q = Data.get(who)
		if q then
			q.Training.best = math.max(q.Training.best or 0, wave)
			Data.addXP(who, xp)
			Data.toast(who, "WAVE " .. wave .. " CLEARED · +" .. xp .. " XP", "A6FF45")
		end
	end
	showBest()
	drill.deadline = math.huge
	task.delay(BREAK, nextWave)
end

function nextWave()
	if not drill then return end
	if #roof() == 0 then return stop("NOBODY LEFT ON THE ROOF") end
	drill.wave += 1
	local list, hp = Progress.drillWave(drill.wave)
	hp *= 1 + 0.5 * (#roof() - 1) -- more strifers, tougher underlings
	drill.left, drill.deadline = #list, os.clock() + WAVE_TIME
	for i, id in list do
		local ang = i / #list * math.pi * 2
		local at = O + V(math.cos(ang) * 26, 4, math.sin(ang) * 26 - 6)
		local e = Enemies.spawn(id, CFrame.lookAt(at, O + V(0, 4, 0)), ZONE,
			{ hpScale = hp, dmgScale = math.min(1, 0.6 + 0.05 * drill.wave), grist = Content.grist[1 + (drill.wave % 4)], onDeath = died })
		if e then drill.enemies[e] = true end
	end
	for _, pl in roof() do Net.FX:FireClient(pl, "drill", { wave = drill.wave, time = WAVE_TIME }) end
end

function Training.start(pl)
	if not inside(pl) then return end
	if drill then return Data.toast(pl, "A DRILL IS ALREADY RUNNING · WAVE " .. drill.wave, "FF5A5A") end
	drill = { wave = 0, left = 0, deadline = math.huge, enemies = {} }
	tell(pl.DisplayName:upper() .. " STARTED A STRIFE DRILL", "FF5A5A")
	task.delay(1.5, nextWave)
end

task.spawn(function()
	while true do
		task.wait(1)
		if drill and #roof() == 0 then stop("NOBODY LEFT ON THE ROOF")
		elseif drill and os.clock() > drill.deadline then stop("OUT OF TIME") end
	end
end)

------------------------------------------------------------------ the roof
function Training.build()
	-- the roof itself, its parapet, and invisible walls so nobody strifes off the edge
	solid(V(110, 4, 110), CF(O + V(0, -2, 0)), "5E5B68")
	for _, w in { { V(110, 3, 2), V(0, 1.5, 54) }, { V(110, 3, 2), V(0, 1.5, -54) }, { V(2, 3, 110), V(54, 1.5, 0) }, { V(2, 3, 110), V(-54, 1.5, 0) } } do
		solid(w[1], CF(O + w[2]), "4A4752")
		solid(V(w[1].X, 60, w[1].Z), CF(O + w[2] + V(0, 30, 0)), "000000").Transparency = 1
	end
	-- roof clutter: air conditioners, the stairwell, a water tower, an antenna
	for i, at in { V(-40, 0, -40), V(-30, 0, -42), V(40, 0, 30), V(42, 0, -20) } do
		solid(V(7, 4, 6), CF(O + at + V(0, 2, 0)) * A(0, i, 0), "8C8A92", "Metal")
		K.cyl(0.4, 4.5, CF(O + at + V(0, 4.2, 0)), hex("2A2A30"), "Metal", m)
	end
	solid(V(12, 9, 10), CF(O + V(-38, 4.5, 36)), "5A5662")
	solid(V(4, 7, 0.4), CF(O + V(-38, 3.5, 30.8)), "2A2830", "Metal")
	local tower = O + V(36, 0, -38)
	for _, l in { V(-3, 0, -3), V(3, 0, -3), V(-3, 0, 3), V(3, 0, 3) } do solid(V(0.6, 10, 0.6), CF(tower + l + V(0, 5, 0)), "2A2A30", "Metal") end
	K.cyl(10, 9, CF(tower + V(0, 15, 0)), hex("6B4A34"), "WoodPlanks", m, { CanCollide = true })
	-- floodlights on the parapet: the roof is lit, the city stays dark
	for _, at in { V(-50, 0, -50), V(50, 0, -50), V(-50, 0, 50), V(50, 0, 50), V(0, 0, -50), V(24, 0, 50), V(-50, 0, 0), V(50, 0, 0) } do -- (none on the line behind the spawn: the camera sits there)
		solid(V(0.8, 14, 0.8), CF(O + at + V(0, 7, 0)), "2A2A30", "Metal")
		local head = neon(V(3, 1, 3), CF(O + at + V(0, 14.2, 0)), "FFE2B8")
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Shadows = 60, 2.2, hex("FFD9A8"), false
		light.Parent = head
	end
	solid(V(0.4, 18, 0.4), CF(O + V(-44, 9, -6)), "2A2A30", "Metal")
	neon(V(0.8, 0.8, 0.8), CF(O + V(-44, 18.4, -6)), "FF3030")
	-- Houston at night: towers all round, below the roof line and above it, windows lit
	local rng = Random.new(413)
	for i = 1, 26 do
		local ang = i / 26 * math.pi * 2 + rng:NextNumber(-0.08, 0.08)
		local r = rng:NextNumber(110, 190)
		local w, h = rng:NextNumber(18, 34), rng:NextNumber(60, 190)
		local at = O + V(math.cos(ang) * r, h / 2 - 120, math.sin(ang) * r)
		local look = CFrame.lookAt(at, V(O.X, at.Y, O.Z))
		B.part({ Size = V(w, h, w), CFrame = look, Color = hex("2C2840"), Material = "SmoothPlastic", CanCollide = false, Parent = m })
		for j = 1, 6 do -- a few lit floors on the face toward the roof
			local y = rng:NextNumber(-h / 2 + 6, h / 2 - 4)
			neon(V(w * rng:NextNumber(0.3, 0.8), 1, 0.3), look * CF(rng:NextNumber(-w / 4, w / 4), y, -w / 2 - 0.1), j == 1 and "FFB070" or "FFE6A8")
		end
	end
	-- practice imps along the north parapet: they stand there and take it
	World.label(solid(V(1, 5, 1), CF(O + V(-20, 2.5, -48)), "2A2A30", "Metal"), "PRACTICE · THEY DON'T HIT BACK", "FF6A6A")
	for i = -1, 1 do
		Enemies.spawn("imp", CF(O + V(i * 9, 4, -44)) * A(0, math.pi, 0), "lobby", { dummy = true, hpScale = 8, grist = Content.grist[2] })
	end
	-- the drill pad in the middle
	local pad = K.cyl(0.5, 14, CF(O + V(0, 0.25, -6)), hex("13121C"), "Slate", m, { CanCollide = true })
	K.cyl(0.1, 14.6, CF(O + V(0, 0.2, -6)), hex("FF5A5A"), "Neon", m)
	local go = World.prompt(pad, "Start drill", "STRIFE DRILL", 12)
	go.Triggered:Connect(Training.start)
	padLabel = World.label(pad, "STRIFE DRILL", "FF5A5A", V(0, 8, 0)):FindFirstChildOfClass("TextLabel")
	-- the way down
	local gate = World.pylon(O + V(-16, 0, 44), m, "FF5A5A")
	local back = World.prompt(gate, "Go back", "THE LOBBY", 10)
	World.label(gate, "THE ROOFTOP · TRAINING", "FF5A5A", V(0, 10, 0))
	back.Triggered:Connect(function(pl) Training.leave(pl) end)
	m.Parent = workspace
end

------------------------------------------------------------------ in and out
function Training.enter(pl)
	if pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe") or not pl.Character then return end
	local p = Data.get(pl)
	if p then p.Training = p.Training or {} end
	pl:SetAttribute("Floor", "rooftop")
	pl:SetAttribute("Safe", SPAWN) -- where falling or respawning puts you (Main)
	pl:SetAttribute("Zone", ZONE)
	pl.Character:PivotTo(CF(SPAWN))
	Data.toast(pl, "THE ROOFTOP · CLEAR DRILL WAVES TO CLIMB THE ECHELADDER", "FF5A5A")
end

function Training.leave(pl, stay) -- stay: something else is about to move them (the gate button)
	if not inside(pl) then return end
	pl:SetAttribute("Floor", nil)
	pl:SetAttribute("Safe", nil)
	pl:SetAttribute("Zone", nil)
	if not stay and pl.Character then pl.Character:PivotTo(CF(Content.LOBBY_SPAWN)) end
end

return Training
