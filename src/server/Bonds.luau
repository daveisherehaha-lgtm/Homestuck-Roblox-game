--[[ Connections and secrets on the server (shared/Bonds says what there is). Scenes are server/Drift's, what people tell you is server/Lands' and
server/Adventure's and the ghosts'; the documents, two of them side by side, and the white marbles are here. Everything pays once. ]]

local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local K = require(Shared.Sets)
local L = require(Shared.Bonds)
local R = require(Shared.Research)
local Characters = require(Shared.Characters)
local Data = require(script.Parent.Data)
local Research = require(script.Parent.Research)
local World = require(script.Parent.World)

local Bonds = { shared = L }
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE = "EDEBF0"
local rng = Random.new()

local function chat(pl, lines) Net.FX:FireClient(pl, "pester", { player = pl, lines = lines }) end
local function line(id, text, delay)
	local c = Characters.list[id]
	return { handle = c.handle, initials = c.initials, color = c.color, text = R.quirk(id, text), delay = delay }
end

------------------------------------------------------------------ finding
function Bonds.find(pl, id) -- true the first time
	local p, b = Data.get(pl), L.list[id]
	if not p or not b or L.has(p, id) then return false end
	p.Bonds[id] = true
	Data.addGrist(pl, L.PAY)
	Data.addXP(pl, L.XP)
	Net.FX:FireClient(pl, "bond", { id = id })
	local sum, to = L.owed(p)
	if sum > 0 then
		p.BondPay = to
		Data.addGrist(pl, sum)
		Data.toast(pl, string.format("%d CONNECTIONS KNOWN · +%d GRIST", L.STEPS[to].n, sum), "A6FF45")
	end
	Data.push(pl)
	return true
end
function Bonds.secret(pl, key) -- one of the new ones; the old ones are kept and paid for where they always were
	local p, s = Data.get(pl), L.secrets[key]
	if not p or not s or p.Secrets[key] then return false end
	p.Secrets[key] = true
	Data.addGrist(pl, L.SECRET)
	Data.toast(pl, "SECRET · " .. s.name .. " · +" .. L.SECRET .. " GRIST", "A6FF45")
	Data.checkUnlocks(pl)
	Data.push(pl)
	return true
end

------------------------------------------------------------------ documents
local function sheet(run, id, at)
	local b, d, put = L.list[id], L.docs[id], Research.put
	local m = Instance.new("Model")
	m.Name = "Bond_" .. id
	put.stand(at, L.kinds[b.kind].color, m)
	local cf = CF(at + V(0, 2.9, 0)) * A(0, rng:NextNumber(-0.5, 0.5), -0.1)
	local page = put.part(V(2.3, 1.7, 0.07), cf, "F0E8D0", "SmoothPlastic", m)
	page.Name = "Look"
	for s = -1, 1, 2 do
		for i = 0, 3 do put.part(V(i == 3 and 1 or 1.8, 0.07, 0.02), cf * CF(i == 3 and -0.4 or 0, 0.4 - i * 0.28, s * 0.045), Characters.list[b.a].color, "SmoothPlastic", m) end
	end
	put.prompt(page, "Read", d[1], 9, function(pl)
		if not run.players[pl] then return end
		if L.PLAIN[id] then chat(pl, { { handle = d[1], initials = "?", color = "8A7A50", text = d[3] } }) else chat(pl, { line(d[2], d[3]) }) end
		if not Bonds.find(pl, id) then Data.toast(pl, "YOU KNOW ABOUT THESE TWO", "40DDE2") end
	end)
	m.Parent = run.floor.model
end
Research.listen("furnish", function(run, _, taken)
	if run.obj == "boss" or run.obj == "rest" then return end
	local list = {}
	for id, b in L.list do
		if b.way ~= "doc" or b.at ~= run.fid then continue end
		for pl in run.players do
			local p = pl.Parent and Data.get(pl)
			if p and not L.has(p, id) then table.insert(list, id) break end
		end
	end
	table.sort(list)
	if #list == 0 then return end
	local at = Research.put.clearing(run, taken)
	if at then sheet(run, list[rng:NextInteger(1, #list)], at) end
end)

------------------------------------------------------------------ two of them in one place
local SAY = { -- a few words when a session starts with both, if they have no scene of their own
	heart = { "Stay where I can see you.", "I was going to say that." }, diamond = { "Are you all right?", "I am now." }, spade = { "Try to keep up.", "Try to get ahead." }, club = { "Not again.", "Again." },
	family = { "You look well.", "You always say that." }, friend = { "You ready?", "I was ready before you were." }, foe = { "I'm only here for the grist.", "Good. Don't talk to me." }, line = { "I know who you are.", "Then you know how it goes." },
}
local function cast(run, here)
	local who, list = {}, {}
	for pl in run.players do
		local id = pl.Parent and pl.Character and pl.Character:GetAttribute("CharId")
		if id and not who[id] then who[id] = pl table.insert(list, id) end
	end
	if here and here.echo and here.settled and not who[here.echo] then who[here.echo] = true table.insert(list, here.echo) end
	table.sort(list)
	return who, list
end
Research.listen("furnish", function(run)
	if run.floorIdx ~= 1 then return end
	task.delay(7, function()
		if not run.players or not run.floor then return end
		local who, list = cast(run)
		for i, a in list do
			for j = i + 1, #list do
				local id = L.between(a, list[j])
				if not id then continue end
				local b, sc = L.list[id], L.scenes[id]
				local lines = sc and { line(sc[1][1], sc[1][2]), line(sc[2][1], sc[2][2], 2.4) } or { line(b.a, SAY[b.kind][1]), line(b.b, SAY[b.kind][2], 2.4) }
				for pl in run.players do if pl.Parent then chat(pl, lines) end end
				return
			end
		end
	end)
end)
Research.listen("cleared", function(run, here)
	local who, list = cast(run, here)
	for i, a in list do
		for j = i + 1, #list do
			local id = L.between(a, list[j])
			if id and L.list[id].way == "side" then for pl in run.players do if pl.Parent then Bonds.find(pl, id) end end end
		end
	end
end)

------------------------------------------------------------------ secrets that belong to nowhere else
Research.listen("killed", function(run, e, pl) -- 4:13 on the session's clock
	if pl and run.startT and math.floor(os.clock() - run.startT) == 4 * 60 + 13 then Bonds.secret(pl, "fourthirteen") end
end)
Research.listen("furnish", function(run, _, taken) -- on either island, now and then
	if run.fid ~= "jadehouse" and run.fid ~= "jakeisland" or run.obj == "boss" or rng:NextNumber() > 0.5 then return end
	local at = Research.put.clearing(run, taken)
	if not at then return end
	local m = Instance.new("Model")
	m.Name = "Pumpkin"
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local lobe = K.ball(1.9, CF(at + V(math.cos(a) * 0.62, 0.95, math.sin(a) * 0.62)), Color3.fromHex(i % 2 == 0 and "D8700C" or "E8841A"), "SmoothPlastic", m)
		lobe.Name = "Lobe"
	end
	K.part(V(0.3, 0.7, 0.3), CF(at + V(0, 2, 0)) * A(0.2, 0, 0.2), Color3.fromHex("3E6A24"), "Wood", m)
	local mid = K.part(V(1, 1, 1), CF(at + V(0, 1, 0)), Color3.new(), nil, m, { Transparency = 1 })
	Research.put.prompt(mid, "Look at the pumpkin", "PUMPKIN", 8, function(pl)
		if not m.Parent then return end
		m:Destroy()
		Data.toast(pl, "WHAT PUMPKIN?", "E8841A")
		Bonds.secret(pl, "pumpkin")
	end)
	m.Parent = run.floor.model
end)

function Bonds.ghost(pl, id) -- had a word with one of the dead (server/Drift)
	local p = Data.get(pl)
	if not p or p.Ghosts[id] then return end
	p.Ghosts[id] = true
	local n = 0
	for _ in p.Ghosts do n += 1 end
	if n >= 8 then Bonds.secret(pl, "ghosts") end
	Data.push(pl)
end
function Bonds.small(pl, land) -- said hello to the smallest one in a Land; the first of them has its own flag (server/Adventure)
	local a = Data.get(pl).Adventure
	a.small = a.small or {}
	a.small[land] = true
	if a.glubbed and a.small.lolar and a.small.lohac and a.small.lofaf then Bonds.secret(pl, "tongues") end
end
function Bonds.marble(id, at, parent) -- a white cue ball where nobody would put one
	local d
	for _, w in L.WHITE do if w.id == id then d = w end end
	local ball = K.ball(0.7, CF(at), Color3.fromHex(WHITE), "SmoothPlastic", parent, { CanQuery = true })
	ball.Name = "Marble_" .. id
	local pr = World.prompt(ball, "Look closer", "?", 5)
	pr.Triggered:Connect(function(pl)
		local p = Data.get(pl)
		if not p then return end
		Net.FX:FireClient(pl, "lore", { title = "WRITTEN IN WHITE", text = d.text })
		if p.White[id] then return end
		p.White[id] = true
		local n = L.white(p)
		if n >= #L.WHITE then Bonds.secret(pl, "whiteink") else Data.toast(pl, "PAGE " .. n .. " OF " .. #L.WHITE, WHITE) Data.push(pl) end
	end)
	return ball
end

if RunService:IsStudio() then
	function Bonds.dev(pl, id) if id == "all" then for k in L.list do Bonds.find(pl, k) end elseif L.list[id] then Bonds.find(pl, id) else Bonds.secret(pl, id) end end
end
return Bonds
