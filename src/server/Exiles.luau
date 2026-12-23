--[[ The Exiles in the lobby (their bodies are client/Exiles), and Doc Scratch in the Trophy Hall (client/Scratch).
THE WAYWARD VAGABOND stands in Can Town as he built it (act 2, panels 00695, 00696 and 00711): cans with the names in marker, a city hall
roofed with two books, a firefly in amber for a light, chalk roads with chalk names, blue trees. His soda cans have no brand on them here.
THE PEREGRINE MENDICANT stands by a heap of mailboxes (act 3, 00892 and 00895_1) with one letter she can't leave her post to deliver. Taking
it to the Mayor and coming back pays once. Progress lives in profile.Exiles.mail: nil, "carrying", "delivered", "paid".
THE AIMLESS RENEGADE holds court in the far corner (01110): a crate marked JUDGE, a jury of empty shells, tape round the lot. THE WINDSWEPT
QUESTANT stands at the campfire the four of them share (act 4, 01396 and 01450), next to Can Town. Those two only talk.
DOC SCRATCH receives visitors in the reading room (the room itself is server/Gallery's). He says nothing untrue, and leaves out what he likes.
Conversations run on server/Adventure's window. The lines are written for this game. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Adventure = require(script.Parent.Adventure)
local Story = require(script.Parent.Story)

local Exiles = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local PAY = 75
local TOWN, POST, COURT, FIRE = V(24, 0, 55.5), V(-24, 0, 56), Content.COURT, V(48, 0, 54)

local m = Instance.new("Model")
m.Name = "Exiles"
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local function deco(size, cf, color, mat, props) return K.part(size, cf, hex(color), mat, m, props) end
local function solid(size, cf, color, mat) return deco(size, cf, color, mat, { CanCollide = true }) end
local function write(part, face, text, color, ppx) -- handwriting on one face
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence, sg.MaxDistance = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, ppx or 50, 0.6, 70
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, true, Enum.Font.PatrickHand, text, hex(color)
	t.Parent, sg.Parent = sg, part
end

------------------------------------------------------------------ Can Town
local GROUND = 0.3 -- the top of its slab
local function can(x, z, level, word, turn) -- a tin with a paper label
	local at = CF(TOWN + V(x, GROUND + 0.7 + level * 1.4, z)) * A(0, turn or 0, 0)
	K.cyl(1.4, 1.2, at, hex("9A9A9C"), "Metal", m, { CanCollide = true })
	K.cyl(0.08, 1.26, at * CF(0, 0.66, 0), hex("6E6E72"), "Metal", m)
	if word then
		K.cyl(0.8, 1.24, at, hex("D0D0CC"), "SmoothPlastic", m)
		write(deco(V(1.1, 0.7, 0.05), at * CF(0, 0, -0.62), "D0D0CC"), Enum.NormalId.Front, word, "8A3030", 60)
	end
end
local function soda(x, z, level, flat)
	local at = CF(TOWN + V(x, GROUND + (flat and 0.32 or 0.55 + level * 1.1), z)) * (flat and A(0, flat, math.pi / 2) or CF())
	K.cyl(1.1, 0.64, at, hex("E8489A"), "SmoothPlastic", m)
	K.cyl(1.14, 0.5, at, hex("D8D8DC"), "Metal", m)
	K.cyl(0.2, 0.66, at * CF(0, 0.1, 0), hex("F4E0EA"), "SmoothPlastic", m)
end
local function chalk(points, dashed) -- a line on the slab through { x, z }
	for i = 1, #points - 1 do
		local a, b = TOWN + V(points[i][1], GROUND + 0.03, points[i][2]), TOWN + V(points[i + 1][1], GROUND + 0.03, points[i + 1][2])
		local n = dashed and math.max(1, math.floor((b - a).Magnitude / 0.9)) or 1
		for k = 0, n - 1 do
			local p, q = a:Lerp(b, k / n), a:Lerp(b, (k + (dashed and 0.5 or 1)) / n)
			deco(V(0.12, 0.05, (q - p).Magnitude + (dashed and 0 or 0.1)), CFrame.lookAt((p + q) / 2, q), "B4B4B0", nil, { CastShadow = false })
		end
	end
end
local function street(x, z, w, yaw, text) -- a name in chalk, read from the lounge side
	write(deco(V(0.9, 0.04, w), CF(TOWN + V(x, GROUND + 0.02, z)) * A(0, yaw - math.pi / 2, 0), "3A3640", nil, { CastShadow = false }), Enum.NormalId.Top, text, "D8D8D4", 40)
end
local function road(points, w) -- both kerbs and the dashes down the middle
	for s = -1, 1 do
		local line = {}
		for i, p in points do
			local a, b = points[math.max(i - 1, 1)], points[math.min(i + 1, #points)]
			local d = V(b[1] - a[1], 0, b[2] - a[2]).Unit
			line[i] = { p[1] - d.Z * s * w / 2, p[2] + d.X * s * w / 2 }
		end
		chalk(line, s == 0)
	end
end
local function tree(x, z) -- blue crayon on an orange stalk
	local at = CF(TOWN + V(x, GROUND, z)) * A(0, x * 3, 0)
	deco(V(0.18, 0.6, 0.18), at * CF(0, 0.3, 0), "C06A20")
	for i = 0, 2 do K.ball(0.75, at * CF(math.cos(i * 2.1) * 0.25, 0.85 + i * 0.12, math.sin(i * 2.1) * 0.25), hex(i == 1 and "1874B8" or "2C96D8"), "SmoothPlastic", m) end
end

local function buildTown()
	solid(V(18, GROUND, 13), CF(TOWN + V(0, GROUND / 2, 0)), "3A3640", "Slate")
	-- city hall: two rows of cans, a yellow book and a grey one leaned together for a roof, a plant pot on the ridge
	for i, w in { "MAYO", "BEANS", "CHEESE" } do for l = 0, 1 do can(1.2 + (i - 1) * 1.7, 4.6, l, l == 0 and w or ({ "SOUP", nil, "GRAVY" })[i]) end end
	for i, w in { "POTATO", "RICE" } do for l = 0, 1 do can(1.2 + (i - 1) * 3.4, 2.9, l, l == 0 and w or nil, 0) end end
	for s = -1, 1, 2 do
		local at = CF(TOWN + V(2.9 + s * 1.25, GROUND + 3.55, 3.7)) * A(0, 0, -s * 0.72)
		solid(V(3.5, 0.3, 3.9), at, s < 0 and "E0C82E" or "8C8C90")
		deco(V(3.3, 0.32, 3.7), at * CF(0.12 * -s, -0.12, 0), "E8E4D8") -- the pages
		if s > 0 then deco(V(1.1, 0.05, 1.5), at * CF(0, 0.16, 0), "6A6A70") end
	end
	K.cyl(0.8, 0.9, CF(TOWN + V(2.9, GROUND + 5.05, 3.7)), hex("B84A30"), "SmoothPlastic", m)
	deco(V(0.5, 1.1, 0.12), CF(TOWN + V(2.9, GROUND + 5.85, 3.7)) * A(0, 0.4, 0.2), "A8402E")
	local amber = K.ball(1, CF(TOWN + V(2.9, GROUND + 0.5, 1.9)), hex("FFB400"), "Glass", m, { Transparency = 0.25 })
	K.light(amber, hex("FFC850"), 13, 1.1)
	K.ball(0.3, amber.CFrame, hex("FFF6C0"), "Neon", m, K.NEON)
	-- the town
	for _, c in { { -2.4, 4.6, 0, "PEAS" }, { -4, 4.9, 0, "MUSTARD" }, { -3.2, 4.8, 1, "HAM" }, { -6.6, 4.4, 0, "CORN" }, { -6.6, 4.4, 1, "BREAD" }, { -6.6, 4.4, 2, "SQUASH" }, { 7.4, 4.2, 0, "YAMS" }, { 7.4, 4.2, 1 }, { 7.2, 0.6, 0, "OLIVES" } } do
		can(c[1], c[2], c[3], c[4], c[1] * 0.03)
	end
	for _, s in { { -8.1, 4.2, 0 }, { -8.1, 4.2, 1 }, { -8.1, 4.2, 2 }, { 8.4, 2.4, 0 }, { 8.4, 2.4, 1 }, { 5.8, -3.6, 0 }, { 6.7, -4.4, 0, 0.7 } } do soda(s[1], s[2], s[3], s[4]) end
	road({ { -8.8, 1.2 }, { -6, 1.6 }, { -3.6, 0.4 }, { -1, -1.6 }, { 1.6, -2.4 }, { 4.6, -1.6 }, { 8.8, -1.8 } }, 1.8)
	road({ { -1.4, -6.4 }, { -1.8, -4.6 }, { -3, -2.6 } }, 1.5)
	chalk({ { 1.4, -1 }, { 1.4, 1.2 }, { 4.4, 1.2 }, { 4.4, -0.4 } })
	street(2.9, 0.2, 2.6, math.pi, "CITY HALL")
	street(-6.6, -0.6, 3, math.pi + 0.05, "CAN PKWY")
	street(4, -5, 3, math.pi, "CAN DRIVE")
	for _, t in { { -7.6, -1.8 }, { -6, -2.4 }, { -7.6, -4 }, { 0.6, -4.6 }, { 2, -5.4 }, { 7.8, -0.2 }, { -0.8, 1.6 } } do tree(t[1], t[2]) end
end

------------------------------------------------------------------ the mail
local function mailbox(cf, number) -- a rural mailbox on its side in the grass: the opening faces -Z of cf
	solid(V(2.2, 1.4, 3.6), cf * CF(0, 0.7, 0), "9A9A9C", "Metal")
	K.cyl(3.6, 2.2, cf * CF(0, 1.4, 0) * A(math.pi / 2, 0, 0), hex("9A9A9C"), "Metal", m)
	K.cyl(0.06, 1.9, cf * CF(0, 1.4, -1.81) * A(math.pi / 2, 0, 0), hex("3E3E42"), "SmoothPlastic", m)
	deco(V(1.9, 1.3, 0.06), cf * CF(0, 0.76, -1.81), "3E3E42")
	deco(V(0.1, 1.5, 0.35), cf * CF(1.16, 1.7, 0.4), "E8380A") -- the flag, a red 1
	deco(V(0.1, 0.35, 0.6), cf * CF(1.16, 2.3, 0.22), "E8380A")
	if number then write(deco(V(0.05, 0.8, 1.6), cf * CF(-1.11, 0.8, 0), "9A9A9C", "Metal"), Enum.NormalId.Left, number, "4A4A4E", 50) end
end
local function buildPost()
	mailbox(CF(POST + V(-3.8, 0, 2)) * A(0, 0.5, 0), "413")
	mailbox(CF(POST + V(-6.2, 0, -0.6)) * A(0, 1.1, 0), "612")
	mailbox(CF(POST + V(-4.6, 2.35, 1.2)) * A(0, -0.3, 0.06), "1025")
	mailbox(CF(POST + V(3.6, 0.9, 3)) * A(0.35, -0.7, 0.2), "111")
	for i = 0, 5 do deco(V(1.1, 0.04, 0.7), CF(POST + V(-2 + i * 0.9 - (i % 2) * 0.6, 0.03 + i * 0.012, -1.6 + (i * 5 % 4) * 0.5)) * A(0, i * 1.3, 0), i % 3 == 0 and "B49E74" or "E4E0D4") end
end

------------------------------------------------------------------ the court, and the campfire
local function buildCourt()
	local bench = CFrame.lookAt(COURT + V(-3.6, 0, 1.6), COURT + V(-7.6, 0, 7)) -- faces the middle of the lobby
	local crate = solid(V(4.6, 2.2, 2.6), bench * CF(0, 1.1, 0), "A8923A", "WoodPlanks")
	for _, s in { -2.2, 2.2 } do deco(V(0.3, 2.3, 2.7), bench * CF(s, 1.15, 0), "7E6C28", "Wood") end
	write(deco(V(3, 1.1, 0.04), crate.CFrame * CF(0, 0.1, -1.31), "A8923A", "Wood"), Enum.NormalId.Front, "JUDGE", "111111", 40)
	-- the jury: twelve shells standing in a red tray
	local tray = bench * CF(0.4, 0, -5)
	solid(V(4.4, 0.7, 1.7), tray * CF(0, 0.35, 0), "B8202A")
	write(deco(V(2.2, 0.6, 0.04), tray * CF(0, 0.35, -0.86), "B8202A"), Enum.NormalId.Front, "JURY", "111111", 50)
	for i = 0, 11 do
		local at, h = tray * CF(-1.75 + i % 6 * 0.7, 0.7, i < 6 and 0.4 or -0.35), 1 + (i * 5 % 4) * 0.16
		K.cyl(h, 0.42, at * CF(0, h / 2, 0), hex("8C8478"), "Metal", m)
		K.ball(0.42, at * CF(0, h, 0), hex("6A645C"), "Metal", m)
	end
	-- a work lamp on a pole, so that the court can be read
	local pole = COURT + V(4.6, 0, -2.6)
	K.cyl(7.5, 0.3, CF(pole + V(0, 3.75, 0)), hex("2A2A2E"), "Metal", m, { CanCollide = true })
	local lamp = deco(V(1.5, 0.7, 0.9), CFrame.lookAt(pole + V(-0.3, 7.6, 0.3), COURT + V(-3.6, 1, 1.6)), "FFF2C8", "Neon", K.NEON)
	K.light(lamp, hex("FFF0CC"), 20, 0.9)
	-- the tape: three posts and two lengths of it, sagging
	local posts = { COURT + V(-7.5, 0, -4), COURT + V(1.5, 0, -5.5), COURT + V(8, 0, 1.5) }
	for i, p in posts do
		K.cyl(3.6, 0.35, CF(p + V(0, 1.8, 0)), hex("2A2A2E"), "Metal", m, { CanCollide = true })
		local q = posts[i + 1]
		if q then
			local n = 6
			for k = 0, n - 1 do
				local function at(t) return p:Lerp(q, t) + V(0, 3.1 - math.sin(t * math.pi) * 0.7, 0) end
				local a, b = at(k / n), at((k + 1) / n)
				local strip = deco(V(0.06, 0.62, (b - a).Magnitude + 0.04), CFrame.lookAt((a + b) / 2, b), "E8C800", nil, { CastShadow = false })
				if k % 2 == 0 then write(strip, Enum.NormalId.Left, "CAUTION", "111111", 50) write(strip, Enum.NormalId.Right, "CAUTION", "111111", 50) end
			end
		end
	end
end
local function buildFire()
	for i = 0, 8 do -- a ring of stones, no two alike
		local a = i / 9 * math.pi * 2
		deco(V(1, 0.6 + i % 3 * 0.15, 0.8), CF(FIRE + V(math.cos(a) * 1.8, 0.25, math.sin(a) * 1.8)) * A(0.2 * (i % 2), a * 1.7, 0.15), i % 2 == 0 and "5A4A46" or "4A3C3A", "Slate")
	end
	for i = 0, 2 do K.cyl(2.4, 0.4, CF(FIRE + V(0, 0.45, 0)) * A(0, i * 1.05, 0) * A(1.25, 0, 0), hex("5A3A22"), "Wood", m) end
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat, fire.Color, fire.SecondaryColor = 6, 10, hex("FF8A2A"), hex("FFD24A")
	local coals = deco(V(1.3, 0.3, 1.3), CF(FIRE + V(0, 0.35, 0)) * A(0, 0.5, 0), "FF6A1A", "Neon", K.NEON)
	fire.Parent = coals
	K.light(coals, hex("FF9A4A"), 12, 0.5)
	solid(V(3.4, 1.5, 1.8), CF(FIRE + V(-3.6, 0.7, 2.6)) * A(0, -0.9, 0.08), "5A4038", "Slate") -- something to sit on
end

------------------------------------------------------------------ talking
local function e(p) p.Exiles = p.Exiles or {} return p.Exiles end
local BYE = { "Goodbye." }
local PEOPLE = {
	{ id = "vagabond", title = "THE WAYWARD VAGABOND", color = "C8B48C", at = TOWN + V(-1.8, GROUND, -4.2), face = V(0, 0, -1), scale = 1, shell = "141414",
		start = function(p) return e(p).mail == "carrying" and "letter" or "hello" end,
		nodes = {
			hello = { text = "Halt! Or don't. Everybody is welcome in Can Town. Mind the trees, they are very small and they are doing their best.",
				choices = { { "Who are you?", to = "who" }, { "What is this place?", to = "town" }, BYE } },
			who = { text = "I am the Mayor. It says so on the sash. Most of it says so already, and I added the rest myself. That is called an election.",
				choices = { { "What is this place?", to = "town" }, { "Who were you before?", to = "before" }, BYE } },
			town = { text = "This is City Hall. That is Can Parkway. Every citizen has a vote and also a lid. Nobody here has to fight anybody. That is the first law, and so far it is the only one.",
				choices = { { "Is there a king?", to = "king" }, { "It's a good town.", to = "good" }, BYE } },
			king = { text = "NO. No kings. We had one of those where I come from. There was a lot of marching, and then there were not a lot of us. A town should have a mayor and some soup.",
				choices = { { "It's a good town.", to = "good" }, BYE } },
			before = { text = "A farmer, for a bit. Then a pawn, for much too long. Then nobody, in a desert. Mayor is best.", choices = { { "Is there a king?", to = "king" }, BYE } },
			good = { text = "You see it! I will put it in the records. The records are a can. It is a very full can.", choices = { BYE }, move = "cheer" },
			letter = { text = "Is that... mail? For the Mayor? The Mayor is me!",
				choices = { { "Hand over the letter.", to = "read", act = function(pl, p) Exiles.deliver(pl, p) end }, { "Not yet." } } },
			read = { text = "It is an application to live in Can Town. It is filled in very neatly. Under OCCUPATION it says MAIL. We need mail! Tell them yes. Tell them there is a can with their name on it!",
				choices = { { "I'll tell them.", to = nil } }, move = "cheer" },
		} },
	{ id = "mendicant", title = "THE PEREGRINE MENDICANT", color = "9FB4E8", at = POST + V(0, 0, -2), face = V(0, 0, -1), scale = 1.25, shell = "ECECEC",
		start = function(p)
			local s = e(p).mail
			return s == "carrying" and "waiting" or s == "delivered" and "done" or s == "paid" and "after" or "hello"
		end,
		nodes = {
			hello = { text = "Good evening. If you are here to post something, the slot is at the front. If you are here to collect something, I will need to see a name.",
				choices = { { "Do you need a hand?", to = "job" }, { "Whose parcel is that?", to = "parcel" }, BYE } },
			parcel = { text = "It has an address on it, and I am going to take it there. It has been a while. There was a palace in the way, and then a war, and then a desert. None of that is the parcel's fault.",
				choices = { { "Do you need a hand?", to = "job" }, { "And the sword?", to = "sword" }, BYE } },
			sword = { text = "Payment, for a job I did not do. I kept it. Somebody ought to know where it is.", choices = { { "Do you need a hand?", to = "job" }, BYE } },
			job = { text = "Perhaps. I have one letter, and I can't leave the post while mail is still coming in. The address says: The Mayor, City Hall, Can Town. It is on the other side of those couches.",
				choices = { { "I'll deliver it.", to = "go", act = function(pl, p) if not e(p).mail then e(p).mail = "carrying" Data.toast(pl, "ONE LETTER, FOR THE MAYOR OF CAN TOWN", "9FB4E8") end end }, { "Not right now." } } },
			go = { text = "Thank you. Hand it to the Mayor and nobody else. Please don't bend it.", choices = { BYE }, move = "cheer" },
			waiting = { text = "The Mayor, City Hall, Can Town. You will know it by the cans.", choices = { BYE } },
			done = { text = "They read it? What did they say?",
				choices = { { "There's a can with your name on it.", to = "paid", act = function(pl, p) Exiles.pay(pl, p) end } } },
			paid = { text = "...Oh. Good. That is good. Here, the going rate, and a little over. You are a real mail carrier today.", choices = { BYE }, move = "cheer" },
			after = { text = "All quiet. I walk over to Can Town in the evenings, when the mail is in. They named a street after me. It is a very short street.", choices = { { "And the sword?", to = "sword" }, BYE } },
		} },
	{ id = "renegade", title = "THE AIMLESS RENEGADE", color = "FFE300", at = COURT, face = V(-0.6, 0, 0.8), scale = 1.1, shell = "141414",
		start = function() return "hello" end,
		nodes = {
			hello = { text = "HALT. This area is under caution. You can tell by the tape. You can tell by me, as I am also under the tape.",
				choices = { { "What's going on here?", to = "court" }, { "Who are you?", to = "who" }, { "Moving along, officer." } } },
			court = { text = "Court is in session. Today: loitering. Yesterday: loitering. The jury is very experienced in loitering, being shells, and they have not once been late.",
				choices = { { "Am I in trouble?", to = "trouble" }, { "Who are you?", to = "who" }, { "Moving along, officer." } } },
			who = { text = "The law. There was a city, and I kept it in order. Then there was a desert, and I kept that in order. You would be amazed how tidy it was when I left.",
				choices = { { "Am I in trouble?", to = "trouble" }, { "Do you know the Mayor?", to = "mayor" }, { "Moving along, officer." } } },
			trouble = { text = "That depends. Have you, at any time, jumped on a public couch? Take your time. ...The jury finds you honest. Case dismissed.",
				choices = { { "Thank you, your honour." } }, move = "hello" },
			mayor = { text = "We met over a misunderstanding, with things thrown from both sides. I surrendered. Best decision this court ever made. There was soup.",
				choices = { { "Moving along, officer." } }, move = "cheer" },
		} },
	{ id = "questant", title = "THE WINDSWEPT QUESTANT", color = "DCDCDC", at = FIRE + V(3.2, 0, -2.6), face = V(-0.72, 0, -0.7), scale = 1.35, shell = "ECECEC",
		start = function() return "hello" end,
		nodes = {
			hello = { text = "You have come a long way. Sit down, if you like. The fire does not ask what you were before.",
				choices = { { "What were you before?", to = "before" }, { "What is the crown for?", to = "crown" }, BYE } },
			before = { text = "Taller, I think. It was mostly the chair.", choices = { { "What is the crown for?", to = "crown" }, { "Do you miss it?", to = "miss" }, BYE } },
			crown = { text = "It is made of mailboxes. I am keeping it for somebody who would never ask me for one. That is how you can tell.",
				choices = { { "What were you before?", to = "before" }, BYE }, move = "cheer" },
			miss = { text = "I miss the people. There were a great many of them, and I knew their names. Now there are four of us, and I know their names. It is the same work.", choices = { BYE }, move = "hello" },
		} },
	{ id = "docscratch", title = "DOC SCRATCH", color = "0CD83E", at = Content.GALLERY + V(44, 0, -66), face = V(-0.62, 0, 0.78), scale = 1.25, shell = "F2F2F4",
		start = function() return "hello" end,
		nodes = {
			hello = { text = "Good evening. You are precisely on time. I would say so whenever you arrived, and it would always be true. Please, make yourself comfortable. I am an excellent host.",
				choices = { { "Whose hall is this?", to = "hall" }, { "Who are you?", to = "who" }, { "Good evening, Doc." } } },
			hall = { text = "It belongs to a man who liked to be seen beside what he had caught. You have been kind enough to keep adding to it. The documents on these walls are the ones you found yourself.",
				choices = { { "Is this every room?", to = "rooms" }, { "Who are you?", to = "who" }, { "Good evening, Doc." } }, move = "cheer" },
			who = { text = "A guardian, by occupation. I know nearly everything, and I never tell lies. You may want to give some thought to how those two facts get along.",
				choices = { { "Isn't leaving things out a lie?", to = "omit" }, { "Whose hall is this?", to = "hall" }, { "Good evening, Doc." } } },
			omit = { text = "No. It is manners. If I told you everything I know, you would have nothing to do, and I would have nobody to talk to.",
				choices = { { "Is this every room?", to = "rooms" }, { "Good evening, Doc." } } },
			rooms = { text = "What an interesting question. I will not lie to you, so please take careful note that I have changed the subject. Do have one of the sweets.",
				choices = { { "I noticed.", to = "noticed" }, { "Good evening, Doc." } }, move = "cheer" },
			noticed = { text = "I know. I have been looking forward to it.", choices = { { "Good evening, Doc." } }, move = "hello" },
		} },
}

function Exiles.deliver(pl, p)
	if e(p).mail ~= "carrying" then return end
	e(p).mail = "delivered"
	Data.toast(pl, "DELIVERED. TELL THE MAIL CARRIER.", "C8B48C")
end
function Exiles.pay(pl, p)
	if e(p).mail ~= "delivered" then return end
	e(p).mail = "paid"
	Data.addGrist(pl, PAY)
	Data.toast(pl, "THE MAIL GOT THROUGH · +" .. PAY .. " GRIST", "9FB4E8")
end

function Exiles.build()
	buildTown()
	buildPost()
	buildCourt()
	buildFire()
	for _, c in PEOPLE do
		c.model = Story.carapacian(c.id, c.scale, CFrame.lookAlong(c.at + V(0, 3, 0), c.face), function(model)
			for _, d in model:GetDescendants() do if d:IsA("BasePart") then d.Color = hex(c.shell) end end -- seen only where sculpted bodies can't be drawn
		end, c.at.Y)
		local pr = World.prompt(c.model:FindFirstChild("HumanoidRootPart"), "Talk", c.title, 9)
		pr.Triggered:Connect(function(pl)
			Net.FX:FireAllClients("gesture", { model = c.model, move = "hello" })
			Adventure.talk(pl, c)
		end)
	end
	m.Parent = workspace:WaitForChild("World")
end

do -- self-check: every reply leads somewhere that exists
	for _, c in PEOPLE do for id, n in c.nodes do for _, ch in n.choices do assert(not ch.to or c.nodes[ch.to], c.id .. "." .. id .. " leads nowhere") end end end
end

Exiles.PEOPLE = PEOPLE
return Exiles
