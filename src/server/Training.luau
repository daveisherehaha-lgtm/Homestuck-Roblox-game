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
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Enemies = require(script.Parent.Enemies)
local Combat = require(script.Parent.Combat)
local Rooftop = require(script.Parent.Rooftop)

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
	Rooftop.build(O, m)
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
	Place(pl.Character, CF(SPAWN))
	Data.toast(pl, "THE ROOFTOP · CLEAR DRILL WAVES TO CLIMB THE ECHELADDER", "FF5A5A")
end

function Training.leave(pl, stay) -- stay: something else is about to move them (the gate button)
	if not inside(pl) then return end
	pl:SetAttribute("Floor", nil)
	pl:SetAttribute("Safe", nil)
	pl:SetAttribute("Zone", nil)
	if not stay and pl.Character then Place(pl.Character, CF(Content.LOBBY_SPAWN)) end
end

return Training
