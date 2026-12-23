--[[ The other three Lands you can walk about in (the first is server/Adventure's village): Light and Rain, Heat and Clockwork, Frost and Frogs.
Their gates join them in a ring in the comic's order: John's leads to Rose's, hers to Dave's, his to Jade's, and hers back to John's.
Each has its own people (client/Consorts), a quest that is about the place, things to look at that say what happened there, somebody very small,
a secret, a corner with underlings in it, and now and then something lying about that wasn't there before.
Progress: profile.Adventure.<land> = { quest = nil | "started" | "done", got = {} }. The talking is server/Adventure's. ]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Album = require(Shared.Cards)
local Paint = require(Shared.Paint)
local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Enemies = require(script.Parent.Enemies)
local Adventure = require(script.Parent.Adventure)
local Bonds = require(script.Parent.Bonds)
local Cards = require(script.Parent.Cards)
local Folk = require(script.Parent.Folk)

local Lands = { PEOPLE = { lowas = Adventure.PEOPLE, lolar = {}, lohac = {}, lofaf = {} } } -- PEOPLE: by id, for server/Life
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local PAPER, INK, GOLD = K.PAPER, K.INK, K.GOLD
local PAY, XP = 150, 120
local BYE = { "Goodbye." }
local rng = Random.new()

local function state(p, land)
	local a = p.Adventure
	a[land] = a[land] or {}
	a[land].got = a[land].got or {}
	return a[land]
end
local function got(p, land) local n = 0 for _ in state(p, land).got do n += 1 end return n end
local function finish(land, name) -- what a quest's last answer does
	return function(pl, p)
		if state(p, land).quest == "done" then return end
		state(p, land).quest = "done"
		Data.addGrist(pl, PAY)
		Data.addXP(pl, XP)
		Data.toast(pl, "QUEST DONE · " .. name .. " · +" .. PAY .. " GRIST", "A6FF45")
		Data.checkUnlocks(pl)
	end
end
local function begin(land) return function(_, p) if not state(p, land).quest then state(p, land).quest = "started" end end end
local function hello(land) return function(pl) Bonds.small(pl, land) end end

------------------------------------------------------------------ what every one of them is built with
function Lands.paint(m) -- the colours are written as they should look (shared/Paint). Once, on what is only scenery
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then d.Color = d.Material == Enum.Material.Neon and Paint.glowing(d.Color) or Paint.lit(d.Color) end
	end
end
local function kit(id)
	local O = Content.LANDS[id]
	local m = Instance.new("Model")
	m.Name = "Floor_" .. id -- client/Arena builds the horizon round it
	m:SetAttribute("Center", O)
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local T = { O = O, m = m, id = id }
	function T.at(x, y, z) return CF(O + V(x, y, z)) end
	function T.solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = type(color) == "string" and hex(color) or color, Material = mat or "SmoothPlastic", Parent = m }) end
	function T.deco(size, cf, color, mat, props) return K.part(size, cf, type(color) == "string" and hex(color) or color, mat, m, props) end
	function T.disc(h, d, cf, color, mat) return K.cyl(h, d, cf, type(color) == "string" and hex(color) or color, mat, m, { CanCollide = true, CanQuery = true }) end
	function T.walls(half)
		for _, w in { { V(half * 2, 80, 2), V(0, 40, half) }, { V(half * 2, 80, 2), V(0, 40, -half) }, { V(2, 80, half * 2), V(half, 40, 0) }, { V(2, 80, half * 2), V(-half, 40, 0) } } do
			T.solid(w[1], CF(O + w[2]), "000000").Transparency = 1
		end
	end
	function T.look(cf, title, text, go) -- something that says what happened here
		local p = T.deco(V(2, 2, 2), cf, "FFFFFF", nil, { Transparency = 1 })
		World.prompt(p, "Look", title, 9).Triggered:Connect(function(pl)
			if go then go(pl) end
			Net.FX:FireClient(pl, "lore", { title = title, text = text })
		end)
		return p
	end
	function T.gates(spawn, color, name, to)
		local home = World.pylon(spawn + V(-9, -4, 9), m, color)
		World.label(home, name, color, V(0, 10, 0))
		World.prompt(home, "Go back", "THE LOBBY", 9).Triggered:Connect(function(pl) Adventure.leave(pl) end)
		T.onward(spawn + V(9, -4, 9), color, to)
		Adventure.places[id] = { spawn = spawn, name = name, color = color }
	end
	function T.onward(at, color, to)
		local on = World.pylon(at, m, color)
		World.prompt(on, "Go on", "THE NEXT GATE", 9).Triggered:Connect(function(pl) Adventure.go(pl, to) end)
		World.label(on, "THE NEXT GATE", color, V(0, 10, 0))
	end
	function T.folk(kind, list)
		for _, c in list do
			c.color = c.color or Folk.COLOR[kind]
			local at = O + c.at
			local face = c.face and O + c.face or O
			c.model = Folk.new(c.kind or kind, "Consort_" .. c.id, CFrame.lookAt(at, V(face.X, at.Y, face.Z)), c.scale, c.look)
			c.model.Parent = m
			Lands.PEOPLE[id][c.id] = c
			World.prompt(c.model.PrimaryPart, "Talk", c.title, 9).Triggered:Connect(function(pl)
				Net.FX:FireAllClients("gesture", { model = c.model, move = "hello" })
				Adventure.talk(pl, c)
			end)
		end
	end
	function T.underlings(where, list, r) -- they always come back
		local zone = "adv_" .. id
		local function spawn(i)
			local at = O + where + V(math.cos(i * 2.1) * 8, 3, math.sin(i * 2.1) * 8)
			Enemies.spawn(list[i], CF(at), zone, { grist = Content.grist[1], leash = O + where, leashR = r or 34, onDeath = function(e)
				local pl = e.lastAttacker
				local p = pl and Data.get(pl)
				if p then
					Data.addGrist(pl, e.def.grist)
					p.Kills += 1
					Data.bump(pl, "kills")
					Data.push(pl)
				end
				task.delay(14, spawn, i)
			end })
		end
		T.spawn = function() for i = 1, #list do spawn(i) end end
	end
	function T.stray(spots) -- something lies about for a minute and a half, for whoever comes across it first. It's a card they haven't got.
		task.spawn(function()
			while true do
				task.wait(rng:NextInteger(150, 330))
				local at = O + spots[rng:NextInteger(1, #spots)]
				Lands.lay(at, m, 90)
			end
		end)
	end
	return T
end

-- An object nobody can be sure of until they pick it up: each person gets one they haven't got. Used by server/Drift too.
function Lands.unknown(pl)
	local p, list = Data.get(pl), {}
	if not p then return end
	for id, c in Album.list do if c.page == "objects" and not Album.has(p, id) then table.insert(list, id) end end
	table.sort(list)
	return #list > 0 and list[rng:NextInteger(1, #list)] or nil
end
function Lands.lay(at, parent, secs, once)
	local m = Instance.new("Model")
	m.Name = "Stray"
	local box = K.part(V(1.7, 1.7, 1.7), CF(at + V(0, 2.4, 0)) * A(0.5, 0.6, 0), hex("40DDE2"), "Neon", m, { CastShadow = false, Transparency = 0.25 })
	K.light(box, hex("40DDE2"), 14, 1.4)
	K.emitter(box, hex("40DDE2"), 7, 1.6, 2, 0.3, 180)
	m.Parent = parent
	local took = {}
	World.prompt(box, "Pick up", "SOMETHING LEFT BEHIND", 8).Triggered:Connect(function(pl)
		if took[pl] or not m.Parent then return end
		took[pl] = true
		local id = Lands.unknown(pl)
		if id then
			Cards.give(pl, id)
			Data.toast(pl, "CAPTCHALOGUED · " .. Album.list[id].name:upper(), "40DDE2")
		else
			Data.addGrist(pl, 40)
			Data.toast(pl, "YOU HAVE ONE OF THESE · +40 GRIST", "40DDE2")
			Data.push(pl)
		end
		if not once then m:Destroy() end
	end)
	if secs then task.delay(secs, function() m:Destroy() end) end
	return m
end

------------------------------------------------------------------ LIGHT AND RAIN
-- Shallow sea, white ruins, sand; five chimes standing in the water. The rain is a tune that somebody stopped playing.
local TUNE = { { "rose", "FF7AA8" }, { "gold", "FFD24A" }, { "green", "6AE08A" }, { "blue", "5AB4FF" }, { "violet", "A07AFF" } }
local playing = {} -- player -> how much of the tune they have
local function tune(pl) -- four of the five, in an order of their own that never changes
	local order = { 1, 2, 3, 4, 5 }
	Random.new(pl.UserId):Shuffle(order)
	return order
end
local function lolar()
	local T = kit("lolar")
	local O, m, solid, deco, disc = T.O, T.m, T.solid, T.deco, T.disc
	local STONE, SAND = hex("CCCCD2"), hex("C4C4CA") -- chalk
	T.walls(116)
	solid(V(232, 4, 232), T.at(0, -3.2, 0), "2A9AC8", "SmoothPlastic") -- the bed of the sea: you wade
	local sea = solid(V(232, 0.3, 232), T.at(0, -0.35, 0), "20C0F8", "Neon") -- client/Shores marbles it
	sea.CanCollide = false
	for i, q in { { 92, 0, 8 }, { 40, 0, 78 }, { 46, -62, -44 }, { 40, 66, -52 } } do -- islands of it, each with its yellow edge and the foam round that
		disc(3, q[1], T.at(q[2], -1.5 - i * 0.004, q[3]), SAND)
		K.cyl(2.9, q[1] + 2.4, T.at(q[2], -1.54, q[3]), hex("C0A050"), nil, m)
		K.cyl(2.9, q[1] + 4.4, T.at(q[2], -1.565, q[3]), hex("D8F8FC"), nil, m)
	end
	-- the ruin in the middle: three broken steps, a ring of columns, and an arch that still stands
	for i = 0, 2 do disc(0.8, 34 - i * 6, T.at(0, 0.2 + i * 0.8, -6), i % 2 == 0 and STONE or hex("A8A8B4"), "Marble") end
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2 + 0.2
		K.column(T.at(math.cos(a) * 14, 0.4, -6 + math.sin(a) * 14), ({ 15, 6, 11, 15, 4, 13, 8, 15 })[i], 2.4, STONE, m, true)
	end
	solid(V(13, 2.4, 2.8), T.at(0, 16.4, -20) * A(0, 0, 0.04), STONE, "Marble")
	for i = 1, 6 do solid(V(5 + i % 3, 1.6, 2.4), T.at(math.cos(i * 1.9) * 34, 0.4, 8 + math.sin(i * 1.9) * 30) * A(0.1, i, 0.16), STONE, "Marble") end
	-- turtle houses: shells of white stone, half in the sand
	for _, q in { { -30, 28 }, { 30, 26 }, { -34, -8 }, { 35, -4 } } do
		local c = CFrame.lookAt(O + V(q[1], 0, q[2]), V(O.X, O.Y, O.Z + 8))
		K.dressed("alternia", "shellhouse", c, 6.6, m, function(p) -- lookAt: its door is at -Z, towards the middle
			local dome = B.ellipsoid(V(13, 11, 13), "E870B8", c * CF(0, 0.6, 0), p)
			dome.CanCollide = true
			K.part(V(3.2, 4, 0.6), c * CF(0, 1.8, -6.3), hex("3A2450"), nil, p)
		end)
	end
	-- the chimes
	for i, c in TUNE do
		local at = T.at((i - 3) * 15, 0, -58 - math.abs(i - 3) * -4)
		disc(1.4, 7, at * CF(0, -0.4, 0), STONE, "Marble")
		for s = -1, 1, 2 do solid(V(0.6, 12, 0.6), at * CF(s * 2.4, 6, 0), "D8D8E0", "Marble") end
		solid(V(6.4, 0.7, 0.9), at * CF(0, 12, 0), "D8D8E0", "Marble")
		local pipe = K.cyl(8 - i * 0.7, 1.5, at * CF(0, 7.4 + i * 0.3, 0), hex(c[2]), "Glass", m, { CanCollide = false, Reflectance = 0.1 })
		pipe.Name = "Chime"
		pipe:SetAttribute("I", i)
		CollectionService:AddTag(pipe, "HS_Chime")
		K.light(pipe, hex(c[2]), 12, 0.8)
		World.prompt(pipe, "Ring", "THE " .. c[1]:upper() .. " CHIME", 9).Triggered:Connect(function(pl)
			local p = Data.get(pl)
			if not p then return end
			Net.FX:FireAllClients("chime", { part = pipe })
			local s = state(p, "lolar")
			if s.quest ~= "started" then
				if s.quest ~= "done" then Data.toast(pl, "ONE NOTE. THE RAIN STOPS TO LISTEN, THEN GOES ON.", "FFC94D") end
				return
			elseif s.got.tune then return end
			local order, n = tune(pl), playing[pl] or 0
			if order[n + 1] == i then n += 1 else n = order[1] == i and 1 or 0 end
			playing[pl] = n
			if n >= 4 then
				s.got.tune = true
				Data.toast(pl, "THE RAIN PLAYS IT BACK · TELL THE KEEPER", "FFC94D")
				Data.push(pl)
			else Data.toast(pl, n == 0 and "THE RAIN DOESN'T KNOW THAT ONE. FROM THE TOP." or "NOTE " .. n .. " OF 4", "FFC94D", true) end
		end)
	end
	-- the lighthouse: the light in Light and Rain
	local tower = T.at(-62, 0, -44) * A(0, math.pi, 0)
	K.dressed("alternia", "lighthouse", tower, 36.6, m, function(p)
		K.cyl(26, 7, tower * CF(0, 13, 0), STONE, nil, p, { CanCollide = true })
		K.cyl(1, 10, tower * CF(0, 26.5, 0), hex("A8A8B4"), nil, p)
		K.cyl(1, 8, tower * CF(0, 33.4, 0), hex("E870B8"), nil, p)
	end)
	local lamp = K.ball(4, T.at(-62, 29.4, -44), hex("F8E040"), "Neon", m, K.NEON)
	K.light(lamp, hex("FFE8A8"), 46, 0.8)
	T.look(T.at(-62, 3, -38.6), "A DOOR IN THE LIGHTHOUSE", "It's locked from the outside. Somebody has scratched a line on the stone for every day the light has been on. The scratches are older than the building.")
	Lands.WOOL = T.at(-44, 0.6, 22.6) -- where the thread goes under (server/Rooms)
	T.look(T.at(8, 3, 12), "A STONE TABLET", "Fish, hundreds of them, cut very small and very well. Under them, in newer scratches: THERE USED TO BE THIS MANY. Then a sum, and the sum comes to none.")
	solid(V(3, 3.6, 0.8), T.at(8, 1.6, 12) * A(-0.15, 0.4, 0), STONE, "Marble")
	T.look(T.at(-14, 2, 22), "A BALL OF WOOL", "Purple. It has been rained on for years. It leads out into the sea, and it's still tied to something, and you decide not to pull it.")
	K.ball(1.6, T.at(-14, 0.8, 22), hex("9A4AC8"), "SmoothPlastic", m)
	for i = 1, 4 do K.cyl(0.2, 1.68, T.at(-14, 0.8, 22) * A(i, i * 0.8, i * 1.7), hex("6A2A92"), "SmoothPlastic", m) end
	for i = 1, 6 do deco(V(0.16, 0.1, 5), T.at(-16.5 - i * 4, 0.06, 22 + math.sin(i * 1.4) * 1.6) * A(0, math.pi / 2 + math.cos(i * 1.4) * 0.4, 0), "9A4AC8") end
	-- her house, out at the edge, under water to its second floor
	local home = CFrame.lookAt(O + V(90, -13, -88), V(O.X, O.Y - 13, O.Z))
	K.dressed("alternia", "house_rain", home, 40.6, m, function(p)
		for _, w in { { -14, 8, 8, 30, 13, 7 }, { -24, -12, 18, 34, 13, 14 }, { -11, 20, 3, 31, 20, 9 } } do K.part(V(w[2] - w[1], w[6], w[4] - w[3]), home * CF(-(w[1] + w[2]) / 2, w[5] + w[6] / 2, (w[3] + w[4]) / 2), hex("C8C8D0"), nil, p, { CanCollide = true }) end
	end)
	T.look(T.at(76, 3, -68), "A WHITE ROOF", "The rest of the house is under it, probably. There's a cat flap in the chimney.")

	Lands.paint(m)
	T.folk("turtle", {
		{ id = "keeper", title = "THE KEEPER OF THE TUNE", at = V(-9, 0, 20), face = V(0, 0, 60),
			start = function(p)
				local s = state(p, "lolar")
				return s.quest == "done" and "after" or s.quest == "started" and (s.got.tune and "reward" or "again") or "hello"
			end,
			nodes = {
				hello = { text = "Slowly, please. We do things slowly here. The rain in this land is a tune, and somebody has to play it back or it only ever says the same thing.",
					choices = { { "I'll play it.", to = "tune", act = begin("lolar") }, { "Who played it before?", to = "before" }, BYE } },
				before = { text = "Nobody, yet. We have been told she's coming. We were told so before there was a sea. There's no hurry.", choices = { { "I'll play it.", to = "tune", act = begin("lolar") }, BYE } },
				tune = { text = function(pl) local o = tune(pl) return string.format("There are five chimes in the shallows, and it only wants four. First %s. Then %s. Then %s. And last of all, %s. I've had it in my head for nine hundred years.", TUNE[o[1]][1], TUNE[o[2]][1], TUNE[o[3]][1], TUNE[o[4]][1]) end,
					choices = { { "I've got it.", to = nil } } },
				again = { text = function(pl) local o = tune(pl) return string.format("%s, %s, %s, %s. If you lose your place, the rain will wait. It has been very good about waiting.", TUNE[o[1]][1]:gsub("^%l", string.upper), TUNE[o[2]][1], TUNE[o[3]][1], TUNE[o[4]][1]) end, choices = { { "Right.", to = nil } } },
				reward = { text = "Do you hear that? It's answering. I shall have to learn a new one now, and I am very old. Take this. It was at the bottom of the sea, and it was no use to us there.",
					choices = { { "Thank you.", to = "after", act = finish("lolar", "THE RAIN") } } },
				after = { text = "There was a fish this morning. One. I counted it twice, to be sure.", choices = { BYE } },
			} },
		{ id = "reader", title = "THE READER", at = V(11, 0, 24), face = V(8, 0, 12),
			start = function() return "hello" end,
			nodes = {
				hello = { text = "I read the stones. They're all about her. Some of them are quite rude. One of them is only a drawing of a hat.", choices = { { "Who is she?", to = "she" }, { "What else do they say?", to = "else_" }, BYE } },
				she = { text = "The one who sees. She got here second. A boy came first, and she'd pushed him in herself, from another house, with a machine that moves furniture. She put his bath in the hall.", tells = "john_rose",
					choices = { { "Did he mind?", to = "mind" }, BYE } },
				mind = { text = "The stone says he laughed. Then it says he had to climb over it to get to the stairs, for the rest of his life in that house. That was one day.", choices = { BYE } },
				else_ = { text = "That you'd ask me that. And that I'd have nothing good to say. They're very accurate stones.", choices = { BYE } },
			} },
		{ id = "tiny", title = "A VERY SMALL TURTLE", at = V(20, 0, 34), scale = 0.55, face = V(0, 0, 60),
			start = function(p) return (p.Adventure.small or {}).lolar and "again" or "hello" end,
			nodes = {
				hello = { text = "...", choices = { { "(Wait.)", to = "yes", act = hello("lolar") }, { "Hello!", to = "no" } } },
				no = { text = "... (it goes in.)", choices = { BYE } },
				yes = { text = "...! (it comes nearly all the way out.)", choices = { BYE } },
				again = { text = "... (it's glad you came back. you can tell, if you wait.)", choices = { { "...", to = nil } } },
			} },
		{ id = "casey", kind = "salamander", look = 2, title = "?", at = V(-66, 0, -26), scale = 0.8, color = "7A2AA0", face = V(-62, 0, 0),
			start = function() return "hello" end,
			nodes = {
				hello = { text = "glub. (this one isn't from here. it's wearing a very small cowl, and it looks at you as if you were late.)", choices = { { "What's your name?", to = "name" }, { "Are you lost?", to = "lost" }, BYE } },
				lost = { text = "glub. (no. it is on patrol. you get the feeling that everybody else is lost.)", choices = { { "What's your name?", to = "name" }, BYE } },
				name = { text = "glub! (there's a label sewn in the cowl. it says CASEY in blue, and under that, in purple, a much longer name with a title in front of it.)",
					choices = { { "Carry on, Viceroy.", to = "salute", act = function(pl) Bonds.secret(pl, "casey") end }, { "Carry on, Casey.", to = "salute", act = function(pl) Bonds.secret(pl, "casey") end } } },
				salute = { text = "(it salutes. it has been waiting some time for somebody to do that properly.)", choices = { BYE } },
			} },
	})
	T.gates(O + V(0, 4, 82), "FFC94D", "THE LAND OF LIGHT AND RAIN", "lohac")
	T.underlings(V(66, 0, -52), { "imp", "imp", "lich" }, 30)
	T.stray({ V(40, 0, 30), V(-62, 0, -56), V(24, 0, -36), V(-40, 0, 14), V(0, 0, -74) })
	return T
end

------------------------------------------------------------------ HEAT AND CLOCKWORK
-- A black floor ruled in orange over the lava, wheels as big as houses, and the stock exchange, which is mostly shouting.
Lands.PERIOD = { 5, 4.2, 3.6 } -- seconds a clock takes to go round
local HIT = 0.085 -- how much of a turn either side of twelve counts, with some more after it for the time a press takes to arrive
local function lohac()
	local T = kit("lohac")
	local O, m, solid, deco, disc = T.O, T.m, T.solid, T.deco, T.disc
	local IRON, BRASS, BLACK = hex("443C3C"), hex("A85A28"), hex("242222")
	T.walls(112)
	solid(V(224, 4, 224), T.at(0, -4.4, 0), "2A0F0A", "Basalt")
	local lava = solid(V(224, 0.4, 224), T.at(0, -2.2, 0), "F81000", "Neon")
	lava.CanCollide, lava.CastShadow = false, false
	for _, q in { { 0, 6, 104, 104 }, { 0, 80, 40, 52 }, { -80, -20, 60, 40 }, { 80, -20, 60, 40 }, { 0, -78, 52, 66 } } do solid(V(q[3], 3, q[4]), T.at(q[1], -1.5, q[2]), BLACK) end
	for i = -4, 4 do -- the floor of the exchange
		deco(V(0.5, 0.1, 104), T.at(i * 12, 0.04, 6), "F89018", "Neon", K.NEON)
		deco(V(104, 0.1, 0.5), T.at(0, 0.04, 6 + i * 12), "F89018", "Neon", K.NEON)
	end
	for _, q in { { -46, 6, -36, 26, 1 }, { 46, 6, -36, 26, 1 }, { -34, 4, 52, 17, -1 }, { 34, 4, 52, 17, -1 }, { 0, 14, -108, 40, 1 } } do
		K.gear(T.at(q[1], q[2], q[3]) * A(0, q[1] == 0 and 0 or (q[1] < 0 and 0.6 or -0.6), 0), q[4], q[5] > 0 and BRASS or BRASS:Lerp(IRON, 0.5), IRON, m, 3, true)
	end
	-- the exchange (4640): two pillars of figures standing in cogs, and the board of every kind of grist
	local COLS = { "40DDE2", "FF4A4A", "FFD24A", "6AE08A", "A07AFF", "FF8A2A" }
	for s = -1, 1, 2 do
		local at = T.at(s * 21, 0, -22)
		K.dressed("alternia", "ticker", at, 43.8, m, function(p) K.cyl(43, 8, at * CF(0, 21.5, 0), hex("481818"), nil, p, { CanCollide = true }) K.cyl(4, 13, at * CF(0, 2, 0), hex("3A3434"), nil, p, { CanCollide = true }) end)
	end
	local board = T.at(0, 8, -22) * A(0, math.pi, 0)
	K.dressed("alternia", "gristboard", board, 20, m, function(p)
		K.part(V(30, 12.4, 1.4), board * CF(0, 6.2, 0), hex("101010"), nil, p, { CanCollide = true })
		for i = 0, 23 do K.part(V(1.6, 1.6, 0.4), board * CF(-12 + i % 8 * 3.4, 2.6 + math.floor(i / 8) * 3.4, -0.8) * A(0, 0, i), hex(COLS[i % 6 + 1]), "Neon", p, K.NEON) end
	end)
	-- desks, and grist rolling about on the floor
	for i, q in { { -14, 2 }, { 12, 4 }, { -24, -10 }, { 25, -8 }, { 0, 28 } } do
		solid(V(7, 2.6, 3), T.at(q[1], 1.3, q[2]) * A(0, i * 0.5, 0), "5A2A1C", "Wood")
		deco(V(1.6, 0.3, 1.2), T.at(q[1], 2.75, q[2]) * A(0, i, 0), "EDEBF0")
		deco(V(1.2, 0.8, 0.8), T.at(q[1] + 1.8, 3, q[2]) * A(0, i, 0), i % 2 == 0 and "C81018" or "1A6AD8")
	end
	for i = 1, 16 do local a, r = i * 2.4, 10 + i * 2.3 K.ball(0.9 + i % 3 * 0.3, T.at(math.cos(a) * r, 0.5, 6 + math.sin(a) * r), hex(COLS[i % 6 + 1]), "SmoothPlastic", m) end
	-- three tower clocks: each has a hand going round (client/Adventure turns it), and has to be stopped at twelve
	for i, q in { { -86, -20, math.pi / 2 }, { 0, -88, 0 }, { 86, -20, -math.pi / 2 } } do
		local c = T.at(q[1], 0, q[2]) * A(0, q[3] + math.pi, 0) -- its face looks at the middle
		solid(V(11, 24, 8), c * CF(0, 12, 2), IRON, "Brick")
		solid(V(13, 1.4, 10), c * CF(0, 24.6, 2), BRASS, "Metal")
		K.cyl(0.8, 9.6, c * CF(0, 16, -2.2) * A(math.pi / 2, 0, 0), BRASS, "Metal", m)
		local face = K.cyl(0.8, 8.6, c * CF(0, 16, -2.5) * A(math.pi / 2, 0, 0), hex("F0E6D0"), "SmoothPlastic", m)
		for h = 1, 12 do local a = h / 12 * math.pi * 2 deco(V(0.3, h == 12 and 1.3 or 0.8, 0.2), c * CF(0, 16, -2.95) * A(0, 0, a) * CF(0, 3.5, 0), h == 12 and "E00707" or "1C1A1C") end
		local hand = deco(V(0.45, 3.6, 0.2), c * CF(0, 16, -3.1) * CF(0, 1.6, 0), "1C1A1C")
		hand.Name = "Hand"
		hand:SetAttribute("At", c * CF(0, 16, -3.1))
		hand:SetAttribute("Period", Lands.PERIOD[i])
		CollectionService:AddTag(hand, "HS_Hand")
		face.Name = "Face"
		local lever = solid(V(1, 3, 1), c * CF(0, 1.5, -4.5) * A(0.3, 0, 0), "C81018", "Metal")
		World.prompt(lever, "Stop it at twelve", "CLOCK " .. i, 10).Triggered:Connect(function(pl)
			local p = Data.get(pl)
			if not p then return end
			local s = state(p, "lohac")
			if s.quest ~= "started" then
				if s.quest ~= "done" then Data.toast(pl, "IT ISN'T YOURS TO STOP. SOMEBODY AT THE EXCHANGE MIGHT SAY OTHERWISE.", "FF9A3C") end
				return
			elseif s.got["c" .. i] then return end
			local turn = workspace:GetServerTimeNow() / Lands.PERIOD[i] % 1
			if turn > HIT + 0.05 and turn < 1 - HIT then
				Data.toast(pl, turn < 0.5 and "TOO LATE. IT GOES ROUND AGAIN." or "TOO SOON. IT GOES ROUND AGAIN.", "FF9A3C", true)
				return
			end
			s.got["c" .. i] = true
			Net.FX:FireClient(pl, "chime", { part = face })
			local n = got(p, "lohac")
			Data.toast(pl, n < 3 and "CLOCK " .. n .. " OF 3" or "ALL THREE AGREE · TELL THE CLERK", "FF9A3C")
			Data.push(pl)
		end)
	end
	-- a wall of little clocks, and one of them is wrong
	local wall = T.at(-44, 0, 34) * A(0, -math.pi / 2, 0)
	solid(V(16, 11, 1.4), wall * CF(0, 5.5, 0), "3A2420", "Brick")
	for i = 0, 11 do
		local c = wall * CF((i % 4 - 1.5) * 3.6, 2.6 + math.floor(i / 4) * 3, -0.9)
		K.cyl(0.4, 2.5, c * A(math.pi / 2, 0, 0), i % 2 == 0 and BRASS or IRON, "Metal", m)
		local dial = K.cyl(0.42, 2.1, c * CF(0, 0, -0.04) * A(math.pi / 2, 0, 0), hex("F0E6D0"), "SmoothPlastic", m)
		local wrong = i == 6
		deco(V(0.14, 0.62, 0.1), c * CF(0, 0, -0.3) * A(0, 0, math.rad(wrong and 128 or 10)) * CF(0, 0.28, 0), "1C1A1C")
		deco(V(0.1, 0.9, 0.1), c * CF(0, 0, -0.32) * A(0, 0, math.rad(wrong and 78 or 104)) * CF(0, 0.42, 0), "1C1A1C")
		if wrong then
			World.prompt(dial, "Have a word with it", "A SMALL CLOCK", 6).Triggered:Connect(function(pl)
				Net.FX:FireClient(pl, "lore", { title = "ONE SMALL CLOCK", text = "You tell it, quietly, so that the others don't hear. It thinks about this. Then it catches up, all in one go, and pretends that nothing happened." })
				Bonds.secret(pl, "clockwork")
			end)
		end
	end
	T.look(T.at(0, 4, -20), "THE BIG BOARD", "It says what everything in the land is worth. Most of it is worth going up. One line has been going up since a boy in shades walked in with a suitcase, and the crocodiles take their hats off when they pass it.")
	T.look(T.at(24, 2, 26), "A SMASHED RECORD", "Black, in nine pieces, laid out in the right order. Somebody tried to play it backwards, and it worked, once.")
	disc(0.2, 3, T.at(24, 0.12, 26), "111114")
	T.look(T.at(0, 3, -62), "SCORCH MARKS", "Three sets of the same shoes, walking to the same spot from three directions. Only one set walks away.")
	for i = 1, 3 do local a = i * 2.1 deco(V(1.1, 0.1, 5), T.at(math.cos(a) * 4, 0.05, -62 + math.sin(a) * 4) * A(0, -a, 0), "000000", "Basalt") end

	Lands.paint(m)
	T.folk("crocodile", {
		{ id = "clerk", title = "THE CLERK OF THE EXCHANGE", at = V(-7, 0, -12), face = V(0, 0, 60),
			start = function(p)
				local s = state(p, "lohac")
				return s.quest == "done" and "after" or s.quest == "started" and (got(p, "lohac") >= 3 and "reward" or "again") or "hello"
			end,
			nodes = {
				hello = { text = "nak! no time! the three big clocks don't agree, so nobody knows when the market shuts, so it hasn't, for a hundred years! i have not sat down!",
					choices = { { "I'll sort them out.", to = "how", act = begin("lohac") }, { "What do you sell here?", to = "sell" }, BYE } },
				how = { text = "there's a lever on each. pull it when the hand is on the red mark. not before! not after! a boy told us once that it's all in the timing, and then he set fire to something.", choices = { { "On the red mark. Got it.", to = nil } } },
				sell = { text = "nakka nak. time, mostly. you buy it when it's cheap. it's never cheap.", choices = { { "I'll sort your clocks out.", to = "how", act = begin("lohac") }, BYE } },
				again = { text = "one east, one west, one at the back! on the red mark! nak nak nak!", choices = { { "On my way.", to = nil } } },
				reward = { text = "...they're all saying the same thing. it's five o'clock. it's FIVE O'CLOCK! everybody go HOME! here, take this, it's yours, it's the closing price!",
					choices = { { "Good night.", to = "after", act = finish("lohac", "CLOSING TIME") } } },
				after = { text = "i sat down. it was wonderful. i'm going to do it again tomorrow.", choices = { BYE } },
			} },
		{ id = "trader", title = "A TRADER", at = V(17, 0, 12), face = V(0, 0, 0),
			start = function() return "hello" end,
			nodes = {
				hello = { text = "nak nak. buy? sell? i'm holding a hundred thousand shares in a hat. i don't know whose hat.", choices = { { "Sell the hat.", to = "sell" }, { "Who's the best trader here?", to = "best" }, BYE } },
				sell = { text = "are you MAD? it's the only thing keeping my head warm!", choices = { BYE } },
				best = { text = "the boy in the dark glasses. he'd come in, stand there, say nothing, and leave with everything. then he'd come in again, a bit older, by the other door. sometimes there were three of him, and they didn't get on.", choices = { BYE } },
			} },
		{ id = "guard", title = "THE NIGHT WATCHMAN", at = V(-30, 0, 44), face = V(0, 0, 20),
			start = function() return "hello" end,
			nodes = {
				hello = { text = "nak. i mind the little clocks. twelve of them. all correct. i check them every hour, by looking at one of them.", choices = { { "Which one?", to = "which" }, BYE } },
				which = { text = "...the big one. at the top. i don't like to look at the others. one of them won't meet my eye.", choices = { BYE } },
			} },
		{ id = "tiny", title = "A VERY SMALL CROCODILE", at = V(4, 0, 40), scale = 0.5, face = V(0, 0, 70),
			start = function(p) return (p.Adventure.small or {}).lohac and "again" or "hello" end,
			nodes = {
				hello = { text = "nak?", choices = { { "Nak.", to = "yes", act = hello("lohac") }, BYE } },
				yes = { text = "NAK!!! (it bites your shoe. this is a good sign.)", choices = { BYE } },
				again = { text = "nak nak nak nak. (it's telling you the price of shoes.)", choices = { BYE } },
			} },
	})
	Bonds.marble("lohac", O + V(-55, 0.4, 41), m) -- behind the wall of clocks
	solid(V(12, 3, 12), T.at(-55, -1.5, 41), BLACK)
	T.gates(O + V(0, 4, 86), "FF6A1F", "THE LAND OF HEAT AND CLOCKWORK", "lofaf")
	T.underlings(V(0, 0, -66), { "imp", "imp", "ogre" }, 26)
	T.stray({ V(40, 0, 40), V(-40, 0, -30), V(36, 0, -34), V(78, 0, -10), V(14, 0, 90) })
	return T
end

------------------------------------------------------------------ FROST AND FROGS
-- Snow over a pine wood, a temple with nobody in it, ice you can see down through. The frogs are all still here; they're just cold.
local FROGS = { { -46, 0, 22, "4AC925" }, { 38, 0, 40, "B0D82A" }, { 62, 0, -34, "2AB8A0" }, { -70, 0, -46, "E8A020" }, { 10, 0, -30, "7AC0FF" } }
local function lofaf()
	local T = kit("lofaf")
	local O, m, solid, deco, disc = T.O, T.m, T.solid, T.deco, T.disc
	local SNOW, ROCK, PINE, ICE = hex("DCE8F4"), hex("5C728C"), hex("2A7A5E"), hex("9FDCFF")
	T.walls(116)
	solid(V(232, 4, 232), T.at(0, -2, 0), SNOW, "Snow")
	local pond = solid(V(0.3, 46, 46), T.at(26, 0.02, 4) * A(0, 0, math.pi / 2), ICE, "Ice")
	pond.Shape, pond.Reflectance = Enum.PartType.Cylinder, 0.15
	for i = 1, 9 do local a, r = i * 2.4, 22 + i % 3 * 2 B.ellipsoid(V(9, 3 + i % 3, 7), "E8F2FC", T.at(26 + math.cos(a) * r, 0, 4 + math.sin(a) * r), m).Material = Enum.Material.Snow end
	local r2 = Random.new(612)
	for i = 1, 34 do -- the wood, thick at the edges, with the paths left open
		local a, d = i / 34 * math.pi * 2 + r2:NextNumber(-0.08, 0.08), r2:NextNumber(72, 108)
		local x, z = math.cos(a) * d, math.sin(a) * d
		if math.abs(x) < 14 and z > 60 or math.abs(x) < 24 and z < -60 then continue end
		K.pine(T.at(x, 0, z), r2:NextNumber(18, 34), PINE:Lerp(ROCK, i % 3 * 0.15), SNOW, m, true)
	end
	for _, q in { { -24, 18, 15 }, { -34, -14, 20 }, { -32, 46, 13 }, { 52, 22, 17 } } do K.pine(T.at(q[1], 0, q[2]), q[3], PINE, SNOW, m, true) end
	-- the temple: steps, a doorway with a light in it, and the frog that is waiting for all the others
	local t = T.at(0, 0, -84)
	for i = 0, 4 do solid(V(50 - i * 8, 3.4, 34 - i * 5), t * CF(0, 1.7 + i * 3.4, 0), i % 2 == 0 and hex("8FA4B8") or hex("7A90A8"), "Slate") end
	solid(V(9, 1.7, 5), t * CF(0, 0.85, 19.5), "8FA4B8", "Slate")
	solid(V(12, 14, 5), t * CF(0, 7, 16), ROCK, "Slate")
	deco(V(6, 9, 0.4), t * CF(0, 6, 18.6), "4AC925", "Neon", K.NEON)
	K.light(deco(V(1, 1, 1), t * CF(0, 6, 22), "FFFFFF", nil, { Transparency = 1 }), hex("4AC925"), 26, 0.8)
	K.frog(t * CF(0, 17, 2) * A(0, math.pi, 0), 2.4, hex("3E8E3A"), m, true)
	for s = -1, 1, 2 do K.column(t * CF(s * 12, 0, 22), 13, 2.6, hex("A8BCCE"), m, true) end
	for i, q in { { -70, 30 }, { 74, 26 }, { -58, -70 }, { 60, -66 } } do -- ice with a light in it
		local c = T.at(q[1], 0, q[2]) * A(0.1, i, 0.12)
		solid(V(4, 15 + i * 2, 4), c * CF(0, 6, 0), ICE, "Glass").Transparency = 0.25
		deco(V(1.4, 12, 1.4), c * CF(0, 5.4, 0), "BFF4FF", "Neon", { Transparency = 0.3, CastShadow = false })
	end
	-- iguana huts: snow packed over branches
	for _, q in { { -20, 44 }, { 22, 50 }, { -48, 4 } } do
		local c = CFrame.lookAt(O + V(q[1], 0, q[2]), V(O.X, O.Y, O.Z + 26))
		local dome = B.ellipsoid(V(12, 10, 12), "E8F2FC", c, m)
		dome.Material, dome.CanCollide = Enum.Material.Snow, true
		deco(V(3.4, 4, 3), c * CF(0, 1.6, -5), "C4D6EA", "Snow")
		deco(V(2.4, 3.2, 0.3), c * CF(0, 1.5, -6.6), "0E1E30")
		for s = -1, 1, 2 do deco(V(0.4, 6, 0.4), c * CF(s * 2, 5.6, -2) * A(0.5, 0, s * 0.35), "5A4028", "Wood") end
	end
	-- the frogs. Each only shows for whoever hasn't picked it up yet (client/Adventure)
	for i, q in FROGS do
		local f = Instance.new("Model")
		f.Name = "Frog" .. i
		local c = CFrame.lookAt(O + V(q[1], q[2], q[3]), O + V(0, q[2], 20))
		K.frog(c, 0.42, hex(q[4]), f, false)
		local mid = K.part(V(1.4, 1.4, 1.4), c * CF(0, 1, 0), hex(q[4]), nil, f, { Transparency = 1 })
		mid.Name = "Mid"
		f.PrimaryPart = mid
		f:SetAttribute("I", i)
		f.Parent = m
		CollectionService:AddTag(f, "HS_Frog")
		World.prompt(mid, "Pick up", "A FROG", 7).Triggered:Connect(function(pl)
			local p = Data.get(pl)
			if not p then return end
			local s = state(p, "lofaf")
			if s.quest ~= "started" then
				if s.quest ~= "done" then Data.toast(pl, "RIBBIT. IT LOOKS AS IF IT BELONGS TO SOMEBODY.", "8AE06A") end
				return
			elseif s.got["f" .. i] then return end
			s.got["f" .. i] = true
			local n = got(p, "lofaf")
			Data.toast(pl, n < #FROGS and "FROG " .. n .. " OF " .. #FROGS or "THAT'S ALL OF THEM · TELL THE FROG KEEPER", "8AE06A")
			Data.push(pl)
		end)
	end
	-- the choir on the temple steps: six of them singing, and one of them isn't singing the same thing
	for i = 0, 5 do
		local c = t * CF((i - 2.5) * 5.2 + (i > 2 and 3 or -3), 0, 25) * A(0, math.pi, 0)
		solid(V(3.4, 1, 3.4), c * CF(0, 0.5, 0), "8FA4B8", "Slate")
		local f = Instance.new("Model")
		f.Name = "Singer"
		K.frog(c * CF(0, 1, 0), 0.5, hex(i % 2 == 0 and "3E8E3A" or "6AA83A"), f, false)
		local mid = K.part(V(1.4, 1.4, 1.4), c * CF(0, 2.2, 0), Color3.new(), nil, f, { Transparency = 1 })
		mid.Name = "Mid"
		f.PrimaryPart = mid
		f:SetAttribute("Sings", i == 4 and "tibbir" or "ribbit")
		f:SetAttribute("Beat", i)
		f.Parent = m
		CollectionService:AddTag(f, "HS_Singer")
		World.prompt(mid, "Listen", "A FROG IN THE CHOIR", 7).Triggered:Connect(function(pl)
			if i ~= 4 then Data.toast(pl, "RIBBIT. PERFECTLY IN TUNE.", "8AE06A", true) return end
			Net.FX:FireClient(pl, "lore", { title = "THE FIFTH FROG", text = "It stops. It looks at you for some time. Then it sings one very small, very clear note that isn't in the song at all, and goes back to doing it wrong on purpose." })
			Bonds.secret(pl, "frogsong")
		end)
	end
	T.look(t * CF(0, 6, 21), "THE DOORWAY", "Green light, and a warm wind coming out of it, and a long way down. On the step somebody has put a list of frogs in very neat writing. Every one is crossed off except the last, and the last one has no name, only a drawing of a whole sky.")
	T.look(T.at(26, 1.5, 4), "THE ICE", "You can see down through it. A long way under there is something green, asleep, with its hands folded, and it's as big as the pond. No: the pond is as big as one of its eyes.", nil)
	T.look(T.at(-24, 2, 26), "A FLOWER POT", "A pumpkin was growing here. There's the stalk. There's the dent in the snow where it was. What pumpkin?")
	disc(1.6, 2, T.at(-24, 0.8, 26), "B0582C", "Slate")

	Lands.paint(m)
	T.folk("iguana", {
		{ id = "keeper", title = "THE FROG KEEPER", at = V(-8, 0, 34), face = V(0, 0, 70),
			start = function(p)
				local s = state(p, "lofaf")
				return s.quest == "done" and "after" or s.quest == "started" and (got(p, "lofaf") >= #FROGS and "reward" or "again") or "hello"
			end,
			nodes = {
				hello = { text = "thip. there you are. five of the frogs have wandered off, and it's too cold for them. they won't come for me. i think it's my face.",
					choices = { { "I'll find them.", to = "go", act = begin("lofaf") }, { "Why does it matter?", to = "why" }, BYE } },
				why = { text = "it takes a great many frogs to make the right one. and when you have made the right one it is bigger than everything, and everything lives in it. so i like to keep count.", choices = { { "I'll find them.", to = "go", act = begin("lofaf") }, BYE } },
				go = { text = "one by the west hut. one behind the east hut. one under the far trees. one that thinks it's an owl. and one that never left at all, and is sitting just behind you, more or less. thip!", choices = { { "Back soon.", to = nil } } },
				again = { text = "any luck? they go quiet when you walk past, and then they laugh at you. thip.", choices = { { "Still looking.", to = nil } } },
				reward = { text = "five! and all of them warm. you have a very good face for frogs. take this, somebody left it for whoever would be kind to them.",
					choices = { { "Any time.", to = "after", act = finish("lofaf", "FIVE COLD FROGS") } } },
				after = { text = "i counted again this morning. all there. one of them was wearing your footprint as a hat.", choices = { BYE } },
			} },
		{ id = "knitter", title = "THE ONE WITH THE LONG MEMORY", at = V(12, 0, 38), face = V(26, 0, 4),
			start = function() return "hello" end,
			nodes = {
				hello = { text = "thip. there were two of them out here. the girl who falls asleep, and a boy in red who hated the cold. he never said so. he said it about every nine minutes.", tells = "dave_jade",
					choices = { { "What were they doing?", to = "frogs" }, { "Where are they now?", to = "now" }, BYE } },
				frogs = { text = "catching frogs. he could be in four places at once and still miss. she laughed so hard that she fell over in the snow, and he helped her up. it was the warmest we've been.", choices = { { "Where are they now?", to = "now" }, BYE } },
				now = { text = "they went up. they always go up. thip.", choices = { BYE } },
			} },
		{ id = "tiny", title = "A VERY SMALL IGUANA", at = V(-2, 0, 52), scale = 0.55, face = V(0, 0, 80),
			start = function(p) return (p.Adventure.small or {}).lofaf and "again" or "hello" end,
			nodes = {
				hello = { text = "thip!", choices = { { "Thip!", to = "yes", act = hello("lofaf") }, BYE } },
				yes = { text = "thip thip thip!! (it runs in a circle and falls over.)", choices = { BYE } },
				again = { text = "thip? (it wants to do the circle again.)", choices = { { "Go on, then.", to = "yes" }, BYE } },
			} },
	})
	T.gates(O + V(0, 4, 84), "8AE06A", "THE LAND OF FROST AND FROGS", "lowas")
	T.underlings(V(72, 0, -20), { "basilisk", "imp", "imp" }, 30)
	T.stray({ V(-60, 0, 40), V(44, 0, -40), V(-30, 0, -44), V(70, 0, 50), V(-84, 0, -10) })
	return T
end

------------------------------------------------------------------ build
Lands.LIST = {}
function Lands.build()
	for _, make in { lolar, lohac, lofaf } do
		local T = make()
		T.m.Parent = workspace:WaitForChild("World")
		Lands.LIST[T.id] = T
		T.spawn()
		task.wait()
	end
	-- and out of John's
	local O = Content.LANDS.lowas
	local on = World.pylon(O + V(14, 0, 94), workspace.World.Floor_lowas, "FFC94D")
	World.label(on, "THE NEXT GATE", "FFC94D", V(0, 10, 0))
	World.prompt(on, "Go on", "THE NEXT GATE", 9).Triggered:Connect(function(pl) Adventure.go(pl, "lolar") end)
end
Players.PlayerRemoving:Connect(function(pl) playing[pl] = nil end)
return Lands
