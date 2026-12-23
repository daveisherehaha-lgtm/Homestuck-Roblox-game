--[[ Adventure mode, first land: a salamander village on the Land of Wind and Shade (John's land; its consorts are salamanders
and its Denizen, Typheus, sleeps under the oil). The server builds the ground and the consorts and runs every conversation,
so a choice can only do what its node allows. Its model is named Floor_lowas, so client/Arena dresses the LOWAS horizon
around it. Progress lives in profile.Adventure: quest = nil/"started"/"done", lit = { [lamp] = true }, plus small flags.
Lines are written for this game: consorts talk in lower case and say glub. ]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Enemies = require(script.Parent.Enemies)
local Folk = require(script.Parent.Folk)
local Grounds = require(script.Parent.Grounds)
local Bonds = require(script.Parent.Bonds)
local Characters = require(Shared.Characters)
local Research = require(Shared.Research)

local Adventure = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local O = Content.ADVENTURE
local SPAWN = O + V(0, 4, 84)
local LAMP_REWARD, TALK_RANGE = 150, 16
local ZONE = "adv_lowas" -- the Zone attribute: underlings here only chase players who are here (server/Enemies)
local PIPE = O + V(84, 0, -52)
local IMPS, IMP_REWARD = 5, 120 -- the Worried One's quest: this many imps at the old pipe
local SALAMANDER = "4FA3A5"
local LIT = "4E7FD0" -- a lit lamp head: dark enough that the bloom leaves it blue, not white

local m = Instance.new("Model")
m.Name = "Floor_lowas" -- client/Arena builds the land's horizon around this
m:SetAttribute("Center", O)
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

local function solid(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = m }) end
local function deco(size, cf, color, mat, props) return K.part(size, cf, color, mat, m, props) end
local function lamp(at, h, lit) -- a LOWAS lamp: an iron post on a stone, a cage of four bars, and the light in it under a hood of leaves
	K.cyl(1, 2.6, CF(at + V(0, 0.5, 0)), hex("3A4694"), "Slate", m)
	K.cyl(h, 0.7, CF(at + V(0, h / 2, 0)), hex("4A5480"), "Metal", m, { CanCollide = true })
	for _, y in { 1.4, h * 0.6 } do K.cyl(0.4, 1.1, CF(at + V(0, y, 0)), hex("6A78B0"), "Metal", m) end
	K.cyl(0.4, 2.8, CF(at + V(0, h - 0.6, 0)), hex("4A5480"), "Metal", m)
	local head = K.ball(2.6, CF(at + V(0, h + 1, 0)), lit and hex(LIT) or hex("2A3450"), lit and "Neon" or "Glass", m, K.NEON)
	for i = 0, 3 do deco(V(0.24, 3.4, 0.24), CF(at + V(0, h + 1, 0)) * A(0, i * math.pi / 2 + 0.4, 0) * CF(0, 0, -1.4), hex("4A5480"), "Metal") end
	for i = 0, 6 do deco(V(1.4, 0.3, 2.4), CF(at + V(0, h + 2.9, 0)) * A(0, i / 7 * math.pi * 2, 0) * CF(0, 0, -0.9) * A(-0.5, 0, 0), hex(i % 2 == 0 and "249474" or "167058"), "Grass") end
	local light = K.light(head, hex("A8CCFF"), 26, 1.3)
	light.Enabled = lit
	return head, light
end

------------------------------------------------------------------ the consorts
-- Each node: text, and choices { label, to (next node; none ends it), act(pl, p) }. start(p) picks the opening node.
local function a(p) p.Adventure.lit = p.Adventure.lit or {} return p.Adventure end
local function litCount(p) local n = 0 for _ in a(p).lit do n += 1 end return n end
local BYE = { "Goodbye." }

local CONSORTS = {
	{ id = "elder", title = "THE ELDEST", at = V(-8, 0, -10),
		start = function(p) return a(p).quest == "done" and "after" or "hello" end,
		nodes = {
			hello = { text = "glub. you came down from the house on the tall tower. the elders said somebody would. i am the eldest, so i suppose that was me.",
				choices = { { "What is this place?", to = "land" }, { "Who are you?", to = "who" }, BYE } },
			land = { text = "the land of wind and shade. there used to be wind. now there is mostly shade, and oil, and us.",
				choices = { { "Where did the wind go?", to = "wind" }, BYE } },
			wind = { text = "something very big is asleep under the oil. it is breathing in, not out. we are hoping that is not on purpose.",
				choices = { { "I'll look into it.", to = "brave" }, BYE } },
			brave = { text = "glub! the lamplighter needs help first, i think. small problems before big ones. that is the only wisdom i have left.", choices = { BYE } },
			who = { text = "the eldest. it means i have forgotten the most things. i forgot what i forgot. it is very peaceful.", choices = { { "What is this place?", to = "land" }, { "Has anybody else been through?", to = "spider" }, BYE } },
			spider = { text = "the wind boy, on his way up. he said a girl in his head was telling him where the stone bed was. she had a lot of eights in her. he laughed about it. i would not have laughed.", tells = "john_vriska",
				choices = { { "Did she say why?", to = "why" }, BYE } },
			why = { text = "she told him what would happen. then he asked if it would hurt, and she changed the subject. glub.", choices = { BYE } },
			after = { text = "the far lamps are burning again. that was you? glub. the elders were right. well. i was right. i am the elders.", choices = { { "What is this place?", to = "land" }, BYE } },
		} },
	{ id = "lamplighter", title = "THE LAMPLIGHTER", at = V(10, 0, -4),
		start = function(p)
			local q = a(p).quest
			if q == "done" then return "thanks" end
			if q == "started" then return litCount(p) >= 3 and "reward" or "waiting" end
			return "ask"
		end,
		nodes = {
			ask = { text = "the three far lamps went out. without them the shade comes right up to the doors. i would go, but i am scared of the dark. it is not a good quality in a lamplighter.",
				choices = { { "I'll relight them.", to = "thankyou", act = function(_, p) a(p).quest = "started" end }, { "Not right now.", to = nil } } },
			thankyou = { text = "you are very kind. they are out past the huts, at the edge of the light. one by the oil, one by the old pipe, one by the rocks. glub!", choices = { BYE } },
			waiting = { text = "are they burning? i can't see that far. i can't see very far at all. it's the shade. and also my eyes.", choices = { { "Still working on it.", to = nil } } },
			reward = { text = "the light came back! all three! here, this is for you. it is grist. we found it in the oil. please don't ask what it was before.",
				choices = { { "Thank you.", to = "thanks", act = function(pl, p)
					a(p).quest = "done"
					Data.addGrist(pl, LAMP_REWARD)
					Data.addXP(pl, 120)
					p.Secrets.village = true -- the Salamander Consort companion's second unlock (shared/Companions)
					Data.checkUnlocks(pl)
					Data.toast(pl, "QUEST DONE · THE FAR LAMPS · +" .. LAMP_REWARD .. " GRIST", "A6FF45")
				end } } },
			thanks = { text = "the shade stays where it belongs now. mostly. thank you, wind person.", choices = { BYE } },
		} },
	{ id = "sweeper", title = "THE OIL SWEEPER", at = V(-26, 0, 18),
		start = function() return "hello" end,
		nodes = {
			hello = { text = "i sweep the oil off the path. then the oil comes back. this is my job and i love it.",
				choices = { { "Why do it, then?", to = "why" }, { "Need a hand?", to = "help" }, BYE } },
			why = { text = "somebody has to be the one who tries. today it is me. tomorrow it is also me.", choices = { BYE } },
			help = { text = "no! if you help, i will have nothing to do, and then who am i? go and help someone with a worse job.", choices = { BYE } },
		} },
	{ id = "worried", title = "THE WORRIED ONE", at = V(24, 0, 20),
		start = function(p)
			local q = a(p).impQuest
			if q == "done" then return "calm" end
			if q == "started" then return (a(p).imps or 0) >= IMPS and "reward" or "waiting" end
			return "hello"
		end,
		nodes = {
			hello = { text = "there are imps by the old pipes. they keep asking us what grist is. we don't know what grist is either. it's making everyone nervous.",
				choices = { { "I'll deal with them.", to = "careful", act = function(_, p) a(p).impQuest, a(p).imps = "started", 0 end }, { "What do imps want?", to = "want" }, BYE } },
			careful = { text = "please be careful. they're small, but there are a lot of them, and they are so rude. the pipe is out east, past the lamps.", choices = { BYE } },
			waiting = { text = "i can still hear them. they're singing. it's not a good song.", choices = { { "On it.", to = nil } } },
			reward = { text = "it's quiet! it's so quiet i can hear the oil. thank you. here, the imps dropped this. it's grist, apparently. now we know what grist is.",
				choices = { { "You're welcome.", to = "calm", act = function(pl, p)
					a(p).impQuest = "done"
					Data.addGrist(pl, IMP_REWARD)
					Data.addXP(pl, 100)
					Data.toast(pl, "QUEST DONE · THE OLD PIPE · +" .. IMP_REWARD .. " GRIST", "A6FF45")
				end } } },
			calm = { text = "the imps come back sometimes. but now i know someone who isn't scared of them. it helps.", choices = { BYE } },
			want = { text = "everything that isn't nailed down. then the nails.", choices = { BYE } },
		} },
	{ id = "frog", title = "THE ONE WHO SAW A FROG", at = V(-20, 0, -30),
		start = function() return "hello" end,
		nodes = {
			hello = { text = "i saw a frog once. it wasn't from here. it looked at me like it knew exactly where it was going.",
				choices = { { "Where was it going?", to = "where" }, { "Seen anything else strange?", to = "strange" }, BYE } },
			strange = { text = "a man in a hat came through, very late. black all over, like a chess piece. he asked if anyone had found any playing cards. i said no. he said \"good.\" i don't think that was good.",
				choices = { { "Which way did he go?", to = "went" }, BYE } },
			went = { text = "he didn't go anywhere. he was just gone. there's a card stuck under the third hut now. i haven't touched it. i'm not stupid. i'm a little stupid.", choices = { BYE } },
			where = { text = "somewhere cold. it left footprints made of snow. nobody believes me. you believe me, right?",
				choices = { { "I believe you.", to = "yes" }, { "Not really.", to = "no" } } },
			yes = { text = "glub!! i'm going to tell everyone you said that.", choices = { BYE } },
			no = { text = "that's fine. the frog believes me.", choices = { BYE } },
		} },
	{ id = "little", title = "A VERY SMALL SALAMANDER", at = V(4, 0, 14), scale = 0.7,
		start = function(p) return a(p).glubbed and "again" or "hello" end,
		nodes = {
			hello = { text = "glub.", choices = { { "Glub.", to = "glub", act = function(pl, p)
				a(p).glubbed = true
				Bonds.small(pl, "lowas")
				Data.addGrist(pl, 10)
				Data.toast(pl, "YOU SPEAK SALAMANDER · +10 GRIST", SALAMANDER)
			end }, BYE } },
			glub = { text = "GLUB!!", choices = { BYE } },
			again = { text = "glub glub. (it is telling everyone you can talk.)", choices = { BYE } },
		} },
}

-- The far lamps: where the lamplighter's quest sends you.
local LAMPS = { O + V(-70, 0, -62), O + V(78, 0, -40), O + V(-60, 0, 66) }

------------------------------------------------------------------ build
Adventure.PEOPLE = {} -- by id, for server/Life
function Adventure.build()
	local rng = Random.new(413)
	solid(V(230, 4, 230), CF(O + V(0, -2, 0)), hex("2A3D70"), "Slate")
	for _, w in { { V(230, 80, 2), V(0, 40, 116) }, { V(230, 80, 2), V(0, 40, -116) }, { V(2, 80, 230), V(116, 40, 0) }, { V(2, 80, 230), V(-116, 40, 0) } } do
		solid(w[1], CF(O + w[2]), hex("000000")).Transparency = 1
	end
	-- the plaza: one big lamp everyone gathers under, and the huts around it
	solid(V(30, 0.4, 30), CF(O + V(0, 0.2, 0)) * A(0, math.pi / 4, 0), hex("3E4E7A"), "Cobblestone")
	lamp(O, 16, true)
	for i = 1, 7 do
		local ang = i / 7 * math.pi * 2 + 0.3
		local at = O + V(math.cos(ang) * 40, 0, math.sin(ang) * 40)
		Grounds.stump(CFrame.lookAt(at, V(O.X, 0, O.Z)), m, rng)
		Grounds.shroom(CFrame.lookAt(at, V(O.X, 0, O.Z)) * CF(6.6, 0, -2), 1.4, m, i % 2 == 0)
		Grounds.shroom(CFrame.lookAt(at, V(O.X, 0, O.Z)) * CF(-6.4, 0, 1), 1, m)
	end
	for i = 1, 6 do -- small lamps along the paths out
		local ang = i / 6 * math.pi * 2
		lamp(O + V(math.cos(ang) * 22, 0, math.sin(ang) * 22), 7, true)
	end
	-- the oil: a black sea along the north edge, glossy enough to show the lamps
	local oil = solid(V(228, 0.4, 40), CF(O + V(0, 0.05, -94)), hex("07070D"), "Glass")
	oil.Reflectance, oil.CanCollide = 0.35, false
	-- the old pipe the imps hang around
	Grounds.pipe(CF(O + V(98, 2, -52)) * A(0, 0, math.pi / 2) * A(0.3, 0, 0), 28, 4, m)
	Grounds.pipe(CF(O + V(92, 0, -66)), 24, 4.4, m, true)
	Grounds.pyxis(CF(O + V(17, 0, 24)) * A(0, 0.5, 0), m)
	for _, t in { { 88, 40, 40, 7 }, { -92, -20, 52, 8 }, { -40, 96, 36, 6 }, { 60, 92, 44, 7 } } do Grounds.trunk(CF(O + V(t[1], 0, t[2])), t[3], t[4], rng, m) end
	for _, t in { { 62, 20 }, { 98, -14 }, { -70, 20 }, { -78, 50 }, { 20, 76 }, { -20, 84 }, { 96, 78 }, { -98, 92 } } do Grounds.slabs(CF(O + V(t[1], 0, t[2])), rng:NextNumber(6, 11), rng, m) end
	for _, t in { { 70, 34 }, { -74, 2 }, { 34, 88 }, { -96, 70 }, { 100, 8 }, { 58, -16 }, { -60, 98 } } do Grounds.glowtree(CF(O + V(t[1], 0, t[2])), rng:NextNumber(12, 19), m, rng) end
	for i = 1, 16 do local ang, r = i * 2.4, rng:NextNumber(58, 104) local z = math.sin(ang) * r if z > -66 then Grounds.shroom(CF(O + V(math.cos(ang) * r, 0, z)), rng:NextNumber(0.8, 2), m, i % 5 == 0) end end
	for i, r in { V(-66, 1.5, 72), V(-54, 2.5, 74), V(-64, 1, 58) } do -- the rocks by the third lamp
		Grounds.slabs(CF(O + r * V(1, 0, 1)), 4 + i, rng, m)
	end
	-- the way home: a gate that goes back to the lobby
	local gate = World.pylon(SPAWN - V(0, 4, -10), m, "9FD8FF")
	local back = World.prompt(gate, "Go back", "THE LOBBY", 10)
	Bonds.marble("lowas", O + V(-63, 1.4, 66), m) -- behind the rocks, by the third lamp
	World.label(gate, "THE LAND OF WIND AND SHADE", "7FB2FF", V(0, 10, 0))
	back.Triggered:Connect(function(pl) Adventure.leave(pl) end)

	for i, at in LAMPS do
		local head = lamp(at, 9, false)
		head:SetAttribute("Lamp", i)
		CollectionService:AddTag(head, "HS_FarLamp") -- client/Adventure shows it lit for whoever relit it
		local pr = World.prompt(head, "Relight", "LAMP", 10)
		pr.Triggered:Connect(function(pl) Adventure.relight(pl, i) end)
	end

	for _, c in CONSORTS do
		Adventure.PEOPLE[c.id] = c
		local at = O + c.at
		local model = Folk.new("salamander", "Consort_" .. c.id, CFrame.lookAt(at, V(O.X, at.Y, O.Z + 30)), c.scale)
		model.Parent = m
		c.model = model
		local pr = World.prompt(model.PrimaryPart, "Talk", c.title, 9)
		pr.Triggered:Connect(function(pl) Adventure.talk(pl, c) end)
	end
	m.Parent = workspace:WaitForChild("World")
end

------------------------------------------------------------------ talking
local talking = {} -- player -> { c, node }
local function show(pl, c, id)
	local node = c.nodes[id]
	talking[pl] = { c = c, node = node }
	local labels = {}
	for i, ch in node.choices do labels[i] = ch[1] end
	if node.move then Net.FX:FireAllClients("gesture", { model = c.model, move = node.move }) end -- they act it out (server/Exiles)
	if node.tells then Bonds.find(pl, node.tells) end -- a connection between two people (shared/Bonds)
	Net.FX:FireClient(pl, "talk", { name = c.title, color = c.color or SALAMANDER, text = type(node.text) == "function" and node.text(pl, Data.get(pl)) or node.text, choices = labels, model = c.model })
end
local function near(pl, c)
	local char = pl.Character
	if c.anywhere then return char ~= nil end -- server/Story: Snowman moves; her fight's arena is the range
	return char and (char:GetPivot().Position - c.model:GetPivot().Position).Magnitude <= TALK_RANGE
end

local met = setmetatable({}, { __mode = "k" }) -- player -> { [c] = who they were when it last said so }
function Adventure.talk(pl, c)
	local p = Data.get(pl)
	if not p or not near(pl, c) then return end
	local who = pl.Character:GetAttribute("CharId")
	local line = c.knows and (c.knows[who] or Characters.list[who] and Characters.list[who].sign and c.knows.troll) -- it knows them by sight (server/Life, server/Drift)
	met[pl] = met[pl] or {}
	if line and met[pl][c] ~= who then
		met[pl][c] = who
		c.nodes._knows = { text = line, choices = { { "...", to = c.start } } }
		return show(pl, c, "_knows")
	end
	show(pl, c, c.start(p))
end
function Adventure.with(c) -- somebody who is talking to them now, and hasn't walked off
	for pl, t in talking do if t.c == c and pl.Parent and near(pl, c) then return pl end end
	return nil
end
function Adventure.person(key, id, g) -- one of the cast, out of { node = { text, { choice, node }... , tells = } }, typed the way they type
	local bare = Research.quirk(id, ".") == "" -- they type no full stops: a line for each sentence instead
	local c = { id = key, title = Characters.list[id].name:upper(), color = Characters.list[id].color, start = function() return "hello" end, nodes = {} }
	for name, n in g do
		local choices = {}
		for i = 2, #n do table.insert(choices, { n[i][1], to = n[i][2] }) assert(g[n[i][2]], "Adventure: " .. key .. "." .. name .. " leads nowhere") end
		table.insert(choices, { "See you around." })
		c.nodes[name] = { text = Research.quirk(id, bare and n[1]:gsub("([%.%?!]) ", "%1\n") or n[1]), choices = choices, tells = n.tells }
	end
	return c
end
Adventure.show = show -- server/Story starts conversations of its own (the Crew, Snowman) with the same window

function Adventure.hush(pl) -- something has started: the window goes
	if not talking[pl] then return end
	talking[pl] = nil
	Net.FX:FireClient(pl, "talk", { close = true })
end

function Adventure.choose(pl, i) -- the client's pick; 0 or anything invalid just ends the conversation
	local t, p = talking[pl], Data.get(pl)
	talking[pl] = nil
	local ch = t and p and type(i) == "number" and t.node.choices[i]
	if not ch or not near(pl, t.c) then
		Net.FX:FireClient(pl, "talk", { close = true })
		return true
	end
	if ch.act then
		ch.act(pl, p)
		Data.push(pl)
	end
	local to = type(ch.to) == "function" and ch.to(p) or ch.to
	if to then show(pl, t.c, to) else Net.FX:FireClient(pl, "talk", { close = true }) end
	return true
end

function Adventure.relight(pl, i)
	local p = Data.get(pl)
	if not p then return end
	if a(p).quest ~= "started" then
		Data.toast(pl, "IT'S COLD AND DARK. SOMEONE IN THE VILLAGE MIGHT KNOW WHY.", "7FB2FF")
		return
	end
	if a(p).lit["l" .. i] then return end -- string keys: a DataStore refuses a numbered list with gaps
	a(p).lit["l" .. i] = true
	local n = litCount(p)
	Data.toast(pl, n < 3 and ("LAMP " .. n .. " OF 3") or "ALL THREE LAMPS ARE BURNING · TELL THE LAMPLIGHTER", "A8CCFF")
	Data.push(pl)
end

------------------------------------------------------------------ in and out
-- id -> { spawn, name, color }: the Lands you can walk about in. server/Lands adds the other three.
Adventure.places = { lowas = { spawn = SPAWN, name = "THE LAND OF WIND AND SHADE", color = "7FB2FF" } }
local function out(pl) return Adventure.places[pl:GetAttribute("Floor") or ""] ~= nil and pl:GetAttribute("Safe") ~= nil end
function Adventure.go(pl, id) -- from the lobby, or from one Land to the next
	local place = Adventure.places[id]
	if not place or pl:GetAttribute("Run") or pl:GetAttribute("Match") or not pl.Character or pl:GetAttribute("Safe") and not out(pl) then return end
	Adventure.hush(pl)
	pl:SetAttribute("Floor", id)
	pl:SetAttribute("Safe", place.spawn) -- where falling off or respawning puts you (Main, client/Main)
	pl:SetAttribute("Zone", "adv_" .. id)
	Place(pl.Character, CF(place.spawn))
	Data.toast(pl, place.name, place.color)
end
function Adventure.enter(pl) Adventure.go(pl, "lowas") end

function Adventure.leave(pl, stay) -- stay: something else is about to move them (the gate button)
	if not out(pl) then return end
	Adventure.hush(pl)
	pl:SetAttribute("Floor", nil)
	pl:SetAttribute("Safe", nil)
	pl:SetAttribute("Zone", nil)
	if not stay and pl.Character then Place(pl.Character, CF(Content.LOBBY_SPAWN)) end
end

------------------------------------------------------------------ the imps at the old pipe
local spawnImp
local function impDied(e)
	local pl = e.lastAttacker
	local p = pl and Data.get(pl)
	if p then
		Data.addGrist(pl, e.def.grist)
		p.Kills += 1 -- the same kill goals as a session (server/Runs)
		Data.bump(pl, "kills")
		if a(p).impQuest == "started" and (a(p).imps or 0) < IMPS then
			a(p).imps = (a(p).imps or 0) + 1
			Data.toast(pl, a(p).imps < IMPS and ("IMPS " .. a(p).imps .. " OF " .. IMPS) or "THE PIPE IS QUIET · TELL THE WORRIED ONE", "A8CCFF")
		end
		Data.push(pl)
	end
	task.delay(12, spawnImp, math.random(1, 50)) -- they always come back
end
function spawnImp(i)
	local at = PIPE + V(math.cos(i * 1.3) * 9, 3, math.sin(i * 1.3) * 9 + 8)
	Enemies.spawn("imp", CF(at), ZONE, { grist = Content.grist[1], leash = PIPE, leashR = 38, onDeath = impDied })
end
function Adventure.spawnImps() for i = 1, 4 do spawnImp(i) end end

Players.PlayerRemoving:Connect(function(pl) talking[pl] = nil end)
Adventure.CONSORTS = CONSORTS
return Adventure
