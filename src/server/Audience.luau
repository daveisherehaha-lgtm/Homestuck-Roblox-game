--[[ An audience with a Denizen, in his own chamber (server/Denizens): standing in front of him for three verses while he talks. Nobody beats a Denizen here and he has no
health. He breathes along the floor, he stamps, and the roof comes down; meanwhile what he is saying hangs in the air, and you have to go and get it. Falling only
means asking again. His own player understands the words (pages 7897 and 8986); everybody else hears what it sounds like.
Numbers: shared/Denizens D.AUDIENCE. client/BossFX draws the floor, client/Lairs moves him. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Den = require(Shared.Denizens)
local Net = require(Shared.Net)
local Combat = require(script.Parent.Combat)
local Data = require(script.Parent.Data)
local Bonds = require(script.Parent.Bonds)
local World = require(script.Parent.World)

local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local Q = Den.AUDIENCE
local now = os.clock
local Audience = {}
local live = {} -- denizen id -> the audience going on

-- What he says to his own player, a word or two at a time. Ours, not the comic's.
local WORDS = { typheus = { who = "john", lines = {
	"...you came down the pipe...", "...most people shout first...", "...sit down, if you like...", "...I have been listening to the wind...", "...it used to go all the way round...",
	"...somebody put a lid on it...", "...that wasn't me...", "...I was asleep for that part...", "...there will be a Choice...", "...it won't look like one...",
	"...it will look like a bad day...", "...take your friends with you...", "...take the hammer too...", "...I hear it is a good hammer...", "...now let me hear you breathe..." } } }
local NOISE = { "(a long, low sound)", "(the floor hums)", "(something like a door, a mile away)", "(every pipe at once)", "(it could be a question)", "(it is nearly a word)" }

local function there(a) -- who is still standing in front of him
	local out = {}
	for pl in a.who do
		local r, h = Combat.rootOf(pl)
		if pl.Parent and pl:GetAttribute("Denizen") == a.id and r and h.Health > 0 then out[pl] = r end
	end
	return out
end
local function tell(a, kind, d) d.k, d.id, d.color = kind, a.id, Den.list[a.id].color for pl in a.who do if pl.Parent then Net.FX:FireClient(pl, "audience", d) end end end

-- His breath: the floor round him in wedges, some of them red. safe[i]: this one is clear.
local function wedge(at, p) local d = p - at return math.floor((math.atan2(d.X, -d.Z) % (math.pi * 2)) / (math.pi * 2 / Q.wedges)) + 1 end
function Audience.breath(a, clear)
	local safe = table.create(Q.wedges, false) -- no holes in it: a remote would lose what comes after one
	for g = 0, Q.wedges / 5 - 1 do for _ = 1, clear do safe[g * 5 + a.rng:NextInteger(1, 5)] = true end end
	tell(a, "breath", { at = a.at, safe = safe, n = Q.wedges, warn = Q.warn, near = Q.near, reach = Q.reach })
	task.delay(Q.warn, function()
		if live[a.id] ~= a then return end
		for pl, r in there(a) do if not safe[wedge(a.at, r.Position)] then Combat.damagePlayer(pl, Q.breath) end end
	end)
end
-- He stamps: a ring goes out from him along the floor. Jump it.
function Audience.stamp(a)
	tell(a, "stamp", { at = a.at, warn = Q.stampWarn, speed = Q.speed, reach = Q.reach })
	task.delay(Q.stampWarn, function()
		local t0, hurt = now(), {}
		while live[a.id] == a and (now() - t0) * Q.speed < Q.reach + 15 do
			for pl, r in there(a) do
				if hurt[pl] or r.Position.Y - a.at.Y > 4.2 then continue end
				local late = 0.17 + math.clamp(pl:GetNetworkPing(), 0, 0.25)
				if math.abs(((r.Position - a.at) * FLAT).Magnitude - (now() - t0 - late) * Q.speed) < 1 then hurt[pl] = true Combat.damagePlayer(pl, Q.stamp) end
			end
			RunService.Heartbeat:Wait()
		end
	end)
end
function Audience.roof(a) -- one for everybody, and two more that are nobody's
	for _, r in there(a) do Combat.meteor(V(r.Position.X, a.at.Y, r.Position.Z)) end
	for _ = 1, 2 do Combat.meteor(a.at + a.spot()) end
end

local function over(a, won)
	if live[a.id] ~= a then return end
	live[a.id] = nil
	a.folder:Destroy()
	a.gate:SetAttribute("Busy", nil)
	tell(a, "over", {})
	for pl in a.who do
		if not pl.Parent then continue end
		if not won then Data.toast(pl, "He waits. He has all the time there is.", Den.list[a.id].color) continue end
		if not there(a)[pl] then continue end
		local first = Bonds.secret(pl, "audience_" .. a.id)
		Data.earn(pl, first and Q.first or Q.again)
		Data.toast(pl, Den.list[a.id].name .. " HAS FINISHED. +" .. (first and Q.first or Q.again) .. " GRIST", Den.list[a.id].color)
	end
end

function Audience.ask(pl, id, gate)
	if live[id] then return Data.toast(pl, "He is already talking. It would be rude.", Den.list[id].color) end
	local at = Den.list[id].at
	local a = { id = id, at = at, who = {}, gate = gate, rng = Random.new(), folder = Instance.new("Model"), said = 0 }
	for _, o in Players:GetPlayers() do if o:GetAttribute("Denizen") == id then a.who[o] = true end end
	function a.spot() -- somewhere in front of him with room to stand
		local ang, far = a.rng:NextNumber(-Q.side, Q.side), a.rng:NextNumber(Q.wordsFrom, Q.wordsTo)
		return V(math.sin(ang) * far, 0, -math.cos(ang) * far)
	end
	a.folder.Name = "Audience"
	a.folder.Parent = workspace:WaitForChild("World")
	gate:SetAttribute("Busy", true)
	live[id] = a
	task.spawn(function()
		local own = WORDS[id]
		for verse = 1, #Q.verses do
			local v = Q.verses[verse]
			tell(a, "verse", { n = verse, of = #Q.verses, words = v.words })
			task.wait(3)
			local got, words, beat, step = 0, {}, now() + 0.5, 0
			while got < v.words do
				task.wait(0.1)
				if live[id] ~= a then return end
				local list = there(a)
				if not next(list) then over(a, false) return end
				local t, many = now(), 0
				for pl in list do many += 1 end
				while #words < math.min(1 + many // 2, v.words - got) do -- one word in the air at a time, two for two or three of you
					local p = at + a.spot()
					local m = Instance.new("Model")
					World.spirograph(p + V(0, 4, 0), { 1.6, 2.6 }, m, Den.list[id].color)
					m.Parent = a.folder
					table.insert(words, { m = m, p = p, till = t + Q.hangs })
				end
				for i = #words, 1, -1 do
					local w = words[i]
					local by
					for pl, r in list do if ((r.Position - w.p) * FLAT).Magnitude < 5.5 then by = pl end end
					if by then
						got += 1 a.said += 1
						Combat.fx("burst", { pos = w.p + V(0, 3, 0), radius = 8, color = Den.list[id].color })
						for pl in list do
							local mine = own and pl.Character and pl.Character:GetAttribute("CharId") == own.who
							Data.toast(pl, (mine and own.lines[(a.said - 1) % #own.lines + 1] or NOISE[a.rng:NextInteger(1, #NOISE)]) .. "  " .. got .. "/" .. v.words, Den.list[id].color)
						end
					end
					if by or t > w.till then w.m:Destroy() table.remove(words, i) end
				end
				if t >= beat then
					step += 1
					beat = t + v.every
					local what = v.does[(step - 1) % #v.does + 1]
					for _, k in what do if k == "breath" then Audience.breath(a, v.clear) else Audience[k](a) end end
				end
			end
			for _, w in words do w.m:Destroy() end
			task.wait(Q.warn + 0.6) -- what was on its way still lands
		end
		over(a, true)
	end)
end

function Audience.build(id, at, parent, color) -- where you ask for one
	local gate = World.pylon(at, parent, color)
	World.prompt(gate, "Ask for an audience", "THREE VERSES. HE DOESN'T KNOW HOW BIG HE IS.", 9).Triggered:Connect(function(pl)
		if pl:GetAttribute("Denizen") == id then Audience.ask(pl, id, gate) end
	end)
end
Audience.live = live -- for tests
return Audience
