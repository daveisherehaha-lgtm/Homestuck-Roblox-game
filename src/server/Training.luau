--[[ Training: Dave and Bro's apartment rooftop in Houston, where they strife. A place of its own, reached from the
lobby's gates (mode ROOFTOP TRAINING). Along the parapet stand practice imps that never hit back; in the middle is the strife drill: whoever starts it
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
	-- Dave and Bro's building, as [S] Dave: Strife draws it: a tall brick apartment block in Houston, its flat tar roof
	-- ringed by a low brick ledge, crows all along it, a lattice radio mast, and Bro's smuppets lying where he left them.
	-- The sky (the spiral sun) and the crows in flight are the client's (client/Arena, BUILD.rooftop).
	local BRICK, CAP, TAR, CROW = "7C3A2C", "A39A8C", "77706A", "141216"
	solid(V(110, 4, 110), CF(O + V(0, -2, 0)), TAR)
	for k = -5, 5 do -- seams where the tar was patched
		solid(V(108, 0.06, 0.4), CF(O + V(0, 0.03, k * 9.5)), "46413C", "SmoothPlastic").CanCollide = false
	end
	-- the building under the roof, its windows catching the sunset
	B.part({ Size = V(114, 260, 114), CFrame = CF(O + V(0, -134, 0)), Color = hex(BRICK), Material = "Brick", CanCollide = false, Parent = m })
	local rng = Random.new(413)
	for face = 0, 3 do
		local look = CF(O) * A(0, face * math.pi / 2, 0)
		for fl = 1, 6 do
			for col = -4, 4 do
				local lit = rng:NextNumber() < 0.18
				K.part(V(5, 7, 0.4), look * CF(col * 11.5, -6 - fl * 15, -57.1), hex(lit and "FF9A4A" or "1E1418"), lit and "Neon" or "Glass", m)
			end
		end
	end
	-- the ledge: brick with a concrete cap, and invisible walls so nobody strifes off the edge
	for _, w in { { V(112, 3.2, 2), V(0, 1.6, 55) }, { V(112, 3.2, 2), V(0, 1.6, -55) }, { V(2, 3.2, 112), V(55, 1.6, 0) }, { V(2, 3.2, 112), V(-55, 1.6, 0) } } do
		solid(w[1], CF(O + w[2]), BRICK, "Brick")
		solid(V(w[1].X + 0.6, 0.5, w[1].Z + 0.6), CF(O + w[2] + V(0, 1.85, 0)), CAP)
		solid(V(w[1].X, 60, w[1].Z), CF(O + w[2] + V(0, 30, 0)), "000000").Transparency = 1
	end
	-- the stair bulkhead and its door, the water tank, the air conditioners
	local st = O + V(-38, 0, 36)
	solid(V(12, 10, 10), CF(st + V(0, 5, 0)), BRICK, "Brick")
	solid(V(12.8, 0.6, 10.8), CF(st + V(0, 10.3, 0)), CAP)
	solid(V(4, 7, 0.4), CF(st + V(0, 3.5, -5.1)), "3A2E2A", "Metal")
	neon(V(1.2, 0.6, 0.6), CF(st + V(0, 8, -5.3)), "FFD08A")
	local tank = O + V(36, 0, -38)
	for _, l in { V(-3, 0, -3), V(3, 0, -3), V(-3, 0, 3), V(3, 0, 3) } do solid(V(0.6, 10, 0.6), CF(tank + l + V(0, 5, 0)), "2A2A30", "Metal") end
	K.cyl(10, 9, CF(tank + V(0, 15, 0)), hex("6B4A34"), "WoodPlanks", m, { CanCollide = true })
	for r = 0, 2 do K.cyl(0.3, 9.3, CF(tank + V(0, 11 + r * 4, 0)), hex("2A2A30"), "Metal", m) end
	for i, at in { V(44, 0, 22), V(44, 0, 10), V(-46, 0, 2), V(22, 0, 46) } do
		solid(V(7, 4, 6), CF(O + at + V(0, 2, 0)) * A(0, i * 0.4, 0), "8C8A92", "Metal")
		K.cyl(0.4, 4.5, CF(O + at + V(0, 4.2, 0)), hex("2A2A30"), "Metal", m)
	end
	-- the lattice radio mast in the far corner, red and white bands, a light on top
	local T, H, N = O + V(-38, 0, -36), 54, 9
	local SIGNS = { V(1, 0, 1), V(1, 0, -1), V(-1, 0, -1), V(-1, 0, 1) }
	local function at(i, y) return T + SIGNS[i] * (4.5 - 3.7 * y / H) + V(0, y, 0) end
	local function beam(a, b, t, color) return solid(V(t, t, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, "Metal") end
	for i = 1, 4 do
		local j = i % 4 + 1
		beam(at(i, 0), at(i, H), 0.5, "D8D2CC")
		for s = 0, N - 1 do
			local y0, y1 = s * H / N, (s + 1) * H / N
			beam(at(i, y1), at(j, y1), 0.3, s % 2 == 0 and "C23A2A" or "D8D2CC")
			beam(at(i, y0), at(j, y1), 0.2, "D8D2CC")
			beam(at(j, y0), at(i, y1), 0.2, "D8D2CC")
		end
	end
	K.cyl(10, 0.5, CF(T + V(0, H + 5, 0)), hex("D8D2CC"), "Metal", m)
	neon(V(1, 1, 1), CF(T + V(0, H + 10.4, 0)), "FF3030")
	-- crows: everywhere on the ledge, looking at nothing in particular
	local function crow(cf)
		B.ellipsoid(V(0.9, 0.85, 1.5), hex(CROW), cf * CF(0, 0.42, 0), m)
		K.ball(0.62, cf * CF(0, 0.95, -0.6), hex(CROW), nil, m)
		K.part(V(0.14, 0.14, 0.42), cf * CF(0, 0.92, -1.05), hex("4A4440"), nil, m)
		K.part(V(0.5, 0.08, 0.9), cf * CF(0, 0.42, 0.95) * A(0.35, 0, 0), hex(CROW), nil, m)
		for _, sx in { -0.16, 0.16 } do K.part(V(0.08, 0.5, 0.08), cf * CF(sx, -0.05, 0), hex("4A4440"), nil, m) end
	end
	for i = 1, 22 do
		local side, k = i % 4, rng:NextNumber(-50, 50)
		local spot = side == 0 and V(k, 0, -55) or side == 1 and V(55, 0, k) or side == 2 and V(k, 0, 55) or V(-55, 0, k)
		if side == 2 and math.abs(k) < 14 then continue end -- the camera sits behind the spawn: keep its view clear
		crow(CF(O + spot + V(0, 4.3, 0)) * A(0, rng:NextNumber(0, math.pi * 2), 0))
	end
	for _, spot in { V(-38, 10.6, 34), V(-36, 10.6, 38), V(36, 20.1, -38), V(34, 20.1, -36) } do crow(CF(O + spot) * A(0, rng:NextNumber(0, 6), 0)) end
	-- Bro's smuppets, flung about the roof (puppets: a soft body, a round head, button eyes)
	for i, s in { { V(-22, 0, 18), "F2B48A" }, { V(26, 0, 30), "F28C28" }, { V(-44, 0, -16), "8CC8E8" }, { V(18, 0, -30), "F0E6D8" }, { V(46, 0, -6), "F2B48A" }, { V(-10, 0, 46), "F28C28" }, { V(-35, 10.6, 37), "8CC8E8" } } do
		local cf = CF(O + s[1]) * A(0, i * 1.7, 0) * A(i % 2 == 0 and 1.2 or 0.25, 0, 0)
		B.ellipsoid(V(1.8, 2.2, 1.4), hex(s[2]), cf * CF(0, 1.1, 0), m)
		K.ball(1.7, cf * CF(0, 2.8, 0), hex(s[2]), nil, m)
		for _, sx in { -0.35, 0.35 } do K.ball(0.32, cf * CF(sx, 3, -0.75), hex("101014"), nil, m) end
		K.part(V(0.6, 0.14, 0.2), cf * CF(0, 2.5, -0.82), hex("C23A4A"), nil, m)
	end
	-- Houston at sunset: a dark red skyline all round, some of it below the roof and some towering over it
	for i = 1, 34 do
		local ang = i / 34 * math.pi * 2 + rng:NextNumber(-0.06, 0.06)
		local r = rng:NextNumber(120, 240)
		local w, h = rng:NextNumber(16, 32), rng:NextNumber(70, 250)
		if math.sin(ang) < -0.75 then h = math.min(h, 118) end -- under the sun the city stays below the roof, so nothing hides it
		local spot = O + V(math.cos(ang) * r, h / 2 - 130, math.sin(ang) * r)
		local look = CFrame.lookAt(spot, V(O.X, spot.Y, O.Z))
		local col = hex("2E1216"):Lerp(hex("6A2A26"), (r - 120) / 120)
		K.part(V(w, h, w), look, col, nil, m)
		if i % 3 == 0 then K.part(V(w * 0.6, h * 0.16, w * 0.6), look * CF(0, h * 0.58, 0), col, nil, m) end
		if i % 5 == 0 then K.part(V(1.2, 34, 1.2), look * CF(0, h / 2 + 17, 0), col, nil, m) end
		for j = 1, 3 do -- the sun caught in a few windows
			K.part(V(w * rng:NextNumber(0.2, 0.6), 1, 0.3), look * CF(rng:NextNumber(-w / 4, w / 4), rng:NextNumber(-h / 2 + 8, h / 2 - 4), -w / 2 - 0.1), hex(j == 1 and "FFB04A" or "FF7A3A"), "Neon", m)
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
	m.Parent = workspace:WaitForChild("World") -- where client/Arena looks for a floor's centre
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
