--[[ The Midnight Crew's storyline, which nobody is told about. Four playing cards are hidden around the game: the deuce of clubs
in the lobby, a diamond in the Derse dream bubble, a heart under the third hut in the salamander village, and a spade in the Felt's
hidden room. With all four, a black door in the lobby opens on the Crew's back room. Spades Slick offers a deal. Diamonds Droog
explains the job: take the eight ball from the Felt's room. Taking it brings Snowman, the Felt's eight ball. You can put it back,
or you can fight her. You can't kill her: her life holds the universe up (canon), so the fight ends when she yields. Slick pays
according to what you did. Conversations run on server/Adventure's dialogue system. Progress lives in profile.Crew:
{ cards = {}, deal, job = "eightball", outcome = "spared"/"beaten", paid }. Lines are written for this game; the Crew insult
people creatively instead of swearing. ]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local Research = require(script.Parent.Research)
local World = require(script.Parent.World)
local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local Dreams = require(script.Parent.Dreams)
local Adventure = require(script.Parent.Adventure)

local Story = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local CARD_GRIST, SPARED_PAY, BEATEN_PAY = 25, 100, 400
local YIELD = 0.3 -- Snowman stops fighting at this much health
local HIDE = Content.CREW
local HIDE_SPAWN = HIDE + V(0, 4, 14)

local m = Instance.new("Model")
m.Name = "Story"
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local function solid(size, cf, color, mat, parent) return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = parent or m }) end
local function deco(size, cf, color, mat, props, parent) return K.part(size, cf, color, mat, parent or m, props) end
local function crew(p) p.Crew.cards = p.Crew.cards or {} return p.Crew end
local function cardCount(p) local n = 0 for _ in crew(p).cards do n += 1 end return n end

------------------------------------------------------------------ the cards
local CARDS = {
	{ id = "clubs", suit = "♣", red = false, title = "THE DEUCE OF CLUBS",
		text = "Face down on the board, where nobody looks. On the back, in very small handwriting: MIDNIGHT. Then, smaller: please return to Deuce." },
	{ id = "diamonds", suit = "♦", red = true, title = "A DIAMOND",
		text = "Tucked into the Derse tower like a bookmark. It smells of expensive cologne. Somebody has drawn a very neat moustache on the jack." },
	{ id = "hearts", suit = "♥", red = true, title = "A HEART",
		text = "Stuck under the third hut, exactly where the salamander said. It is bent, like it was held by a very large hand." },
	{ id = "spades", suit = "♠", red = false, title = "THE ACE OF SPADES",
		text = "On the Felt's own table, stabbed clean through the middle. Whoever left it wanted the Felt to find it. Somebody broke in here before you." },
}
local function card(c, cf)
	local p = deco(V(1.3, 0.06, 1.8), cf, hex("F4F2EA"), "SmoothPlastic", { CanQuery = true })
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.CanvasSize, sg.LightInfluence = Enum.NormalId.Top, Vector2.new(130, 180), 0.4
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextScaled = UDim2.fromScale(1, 1), 1, c.suit, true
	t.Font, t.TextColor3 = Enum.Font.GothamBold, c.red and hex("BD2438") or hex("111111")
	t.Parent, sg.Parent = sg, p
	local pr = World.prompt(p, "Pick up", "A PLAYING CARD", 7)
	pr.Triggered:Connect(function(pl) Story.takeCard(pl, c) end)
end

function Story.takeCard(pl, c)
	local p = Data.get(pl)
	if not p then return end
	Net.FX:FireClient(pl, "lore", { title = c.title, text = c.text })
	if crew(p).cards[c.id] then return end
	crew(p).cards[c.id] = true
	Research.check(pl)
	local n = cardCount(p)
	Data.addGrist(pl, CARD_GRIST)
	Data.toast(pl, "CARD " .. n .. " OF 4", c.red and "BD2438" or "EDEBF0")
	if n == 2 then
		task.delay(4, Data.toast, pl, "A MESSAGE FROM NOBODY: QUIT TOUCHING OUR CARDS.", "BD2438")
	elseif n == 4 then
		task.delay(4, Data.toast, pl, "SOMEWHERE IN THE LOBBY, A DOOR IS EXPECTING YOU.", "BD2438")
	end
	Data.push(pl)
end

------------------------------------------------------------------ the Crew
local function carapacian(kind, scale, cf, extra, floor) -- a Dersite in a black suit, standing still
	local d = Instance.new("HumanoidDescription")
	d.HeadColor, d.TorsoColor = hex("1A1A1A"), hex("141414")
	d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = hex("141414"), hex("141414"), hex("101010"), hex("101010")
	local model = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	model:ScaleTo(scale)
	local hum = model:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for _, part in model:GetDescendants() do if part:IsA("BasePart") then part.Anchored = part.Name == "HumanoidRootPart" end end
	local root = model:FindFirstChild("HumanoidRootPart")
	model:PivotTo(cf + V(0, (floor or HIDE.Y) + root.Size.Y / 2 + hum.HipHeight - cf.Y, 0)) -- feet on the floor, whatever the size
	if extra then extra(model) end
	model:SetAttribute("Kind", kind) -- client/Creatures puts the sculpted body on, as it does for the fights
	CollectionService:AddTag(model, "HS_Sculpted")
	model.Parent = m
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://507766388" -- Roblox's stock idle (as server/Enemies)
	local ok, track = pcall(function() return hum:FindFirstChildOfClass("Animator"):LoadAnimation(anim) end)
	if ok and track then track.Looped = true track:Play() end
	return model
end
local function badge(model, suit, red) -- the suit on the lapel, so you can tell them apart across the room
	local torso = model:FindFirstChild("UpperTorso")
	local p = deco(V(0.6, 0.6, 0.05), torso.CFrame * CF(0.35 * torso.Size.X, 0.2 * torso.Size.Y, -torso.Size.Z / 2 - 0.03), hex("F4F2EA"))
	p.Anchored = false
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = torso, p, p
	p.Parent = model
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.CanvasSize, sg.LightInfluence = Enum.NormalId.Front, Vector2.new(60, 60), 0.2
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextScaled, t.Font = UDim2.fromScale(1, 1), 1, suit, true, Enum.Font.GothamBold
	t.TextColor3 = red and hex("BD2438") or hex("111111")
	t.Parent, sg.Parent = sg, p
end
local function hold(model, size, color, mat) -- something in the right hand
	local hand = model:FindFirstChild("RightHand")
	local p = deco(size, hand.CFrame * CF(0, -0.2, -size.Z / 2), hex(color), mat)
	p.Anchored = false
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = hand, p, p
	p.Parent = model
end

local BYE = { "Leave." }
local CREW = {
	{ id = "slick", kind = "spades", title = "SPADES SLICK", color = "2B2B2B", suit = "♠", scale = 1.05, at = CF(HIDE + V(0, 3, -8)) * A(0, math.pi, 0),
		item = { V(0.12, 0.25, 1.4), "D0D0D8", "Metal" },
		start = function(p)
			local c = crew(p)
			if c.paid then return "after" end
			if c.outcome == "spared" then return "spared" end
			if c.outcome == "beaten" then return "beaten" end
			if c.deal then return "working" end
			return "intro"
		end,
		nodes = {
			intro = { text = "So you're the one going through my cards. You've got nerve, kid. Nerve I can use.",
				choices = { { "Who are you?", to = "who" }, { "What do you want?", to = "deal" }, BYE } },
			who = { text = "Spades Slick. This is my crew. We run the night, and some of the day, when the day isn't looking.",
				choices = { { "What do you want?", to = "deal" }, BYE } },
			deal = { text = "The Felt have something of mine. Everything they have is mine, technically. You do a job, you get paid. You say no, you walk out that door and forget what green looks like.",
				choices = { { "Deal.", to = "dealt", act = function(_, p) crew(p).deal = true end }, { "No deal.", to = "nodeal" } } },
			dealt = { text = "Good. Talk to Droog. He does the explaining. I do the yelling.", choices = { BYE } },
			nodeal = { text = "Then get out of my sight, you damp little bag of grist. Door's behind you. Come back when you grow a spine.", choices = { BYE } },
			working = { text = "Why are you still standing in my room. Droog told you the job. Go and do the job.", choices = { BYE } },
			spared = { text = "You put it BACK? You had the eight ball in your hand and you put it back? ...Fine. You're alive, which is more than I bet on. Here. Don't spend it all on manners.",
				choices = { { "Thanks, I think.", to = "after", act = function(pl, p) Story.pay(pl, p, SPARED_PAY) end } } },
			beaten = { text = "You beat Snowman. You actually beat her, and you didn't pocket her. That's smart. The last ball goes in last, kid. Here. You earned it.",
				choices = { { "Pleasure doing business.", to = "after", act = function(pl, p) Story.pay(pl, p, BEATEN_PAY) end } } },
			after = { text = "You again. The crew's got a long memory. That's a compliment. Mostly.", choices = { BYE } },
		} },
	{ id = "droog", kind = "diamonds", title = "DIAMONDS DROOG", color = "BD2438", suit = "♦", scale = 1.2, at = CF(HIDE + V(-12, 3, -2)) * A(0, -math.pi / 2, 0),
		start = function(p)
			local c = crew(p)
			if c.outcome then return "after" end
			if c.job then return "reminder" end
			if c.deal then return "job" end
			return "cool"
		end,
		nodes = {
			cool = { text = "Slick's the one you want. I'm only here to make the room look expensive.", choices = { BYE } },
			job = { text = "Here's the job. The Felt keep a little room in the dreams, under a step that isn't there. There's an eight ball on the table. Bring it here.",
				choices = { { "Why the eight ball?", to = "why" }, { "Got it.", to = "go", act = function(_, p) crew(p).job = "eightball" end } } },
			why = { text = "Because the eight ball goes in last. Hold the last ball and nobody gets to finish the game. Also, the boss wants it, and the boss is very loud about wanting things.",
				choices = { { "Got it.", to = "go", act = function(_, p) crew(p).job = "eightball" end } } },
			go = { text = "One more thing. If a tall lady in green asks you to put it down, think about it. Think hard.", choices = { BYE } },
			reminder = { text = "The step that isn't there. On the way to the Battlefield. Try not to look surprised when you fall.", choices = { BYE } },
			after = { text = "You did fine. Don't let it go to your head. There isn't much room in there.", choices = { BYE } },
		} },
	{ id = "boxcars", kind = "hearts", title = "HEARTS BOXCARS", color = "BD2438", suit = "♥", scale = 1.45, at = CF(HIDE + V(10, 3, -14)) * A(0, math.pi * 0.85, 0),
		start = function() return "hello" end,
		nodes = {
			hello = { text = "This is the vault. It belongs to somebody you don't want to meet. I have been cracking it for a very long time.",
				choices = { { "Can I help?", to = "help" }, { "What's inside?", to = "inside" }, BYE } },
			help = { text = "No. You would have to be very strong and very patient. You are one of those.", choices = { BYE } },
			inside = { text = "If I knew that, I wouldn't have to crack it.", choices = { BYE } },
		} },
	{ id = "deuce", kind = "clubs", title = "CLUBS DEUCE", color = "2B2B2B", suit = "♣", scale = 0.8, at = CF(HIDE + V(6, 3, -2)) * A(0, math.pi * 1.2, 0),
		start = function(p) return crew(p).cards.clubs and "card" or "hello" end,
		nodes = {
			hello = { text = "Hey! Hey. Are you new? I'm new. I've been new for a really long time.",
				choices = { { "What do you do here?", to = "job" }, BYE } },
			card = { text = "Hey, that's my card! You found my card! I wrote my name on it so it would come back. And it did. Kind of. You can keep it. No you can't. Yes you can.",
				choices = { { "What do you do here?", to = "job" }, BYE } },
			job = { text = "I'm in charge of clubs. I have a club. It's this one. It's not really a club, it's more of a feeling.", choices = { BYE } },
		} },
}

function Story.pay(pl, p, amount)
	if crew(p).paid then return end
	crew(p).paid = true
	Data.addGrist(pl, amount)
	Data.addXP(pl, amount == BEATEN_PAY and 300 or 150)
	Data.toast(pl, "THE MIDNIGHT CREW PAYS · +" .. amount .. " GRIST", "BD2438")
end

------------------------------------------------------------------ the back room and the door to it
local function buildHideout()
	local o = HIDE
	solid(V(44, 2, 44), CF(o + V(0, -1, 0)), hex("2A1C16"), "WoodPlanks")
	solid(V(44, 2, 44), CF(o + V(0, 15, 0)), hex("0E0C0C"), "Slate")
	for _, w in { { V(44, 16, 2), V(0, 7, -22) }, { V(44, 16, 2), V(0, 7, 22) }, { V(2, 16, 44), V(22, 7, 0) }, { V(2, 16, 44), V(-22, 7, 0) } } do
		solid(w[1], CF(o + w[2]), hex("1E3A2A"), "Fabric")
	end
	-- the card table under one lamp: everything else stays in the dark
	K.cyl(0.6, 10, CF(o + V(0, 3, -3)), hex("5A1820"), "Fabric", m, { CanCollide = true })
	K.cyl(2.6, 1.4, CF(o + V(0, 1.3, -3)), hex("1A1210"), "Wood", m, { CanCollide = true })
	for i = 0, 11 do deco(V(1.6, 0.35, 0.5), CF(o + V(0, 3.3, -3)) * A(0, i / 12 * math.pi * 2, 0) * CF(0, 0, -5), hex("4A2A1A"), "Wood") end -- the rail round it
	for i = 0, 3 do -- a chair a head, pushed back
		local c = CF(o + V(0, 0, -3)) * A(0, i * math.pi / 2 + 0.6, 0) * CF(0, 0, -8.2) * A(0, (i % 2 - 0.5) * 0.4, 0)
		solid(V(3, 0.5, 3), c * CF(0, 2.2, 0), hex("5A1820"), "Leather")
		for _, x in { -1.3, 1.3 } do
			for _, z in { -1.3, 1.3 } do deco(V(0.35, 2.2, 0.35), c * CF(x, 1.1, z), hex("2A1810"), "Wood") end
			deco(V(0.35, 4, 0.35), c * CF(x, 4.2, -1.4) * A(0.1, 0, 0), hex("2A1810"), "Wood")
		end
		for y = 0, 2 do deco(V(2.7, 0.5, 0.25), c * CF(0, 3.6 + y * 1.1, -1.42 - y * 0.1), hex("2A1810"), "Wood") end
	end
	for i, q in { { "F4F2EC", 0.2 }, { "F4F2EC", 0.6 }, { "F4F2EC", -0.3 }, { "F4F2EC", 1.4 } } do deco(V(0.7, 0.04, 1), CF(o + V(1.4 + i * 0.35, 3.33 + i * 0.012, -4.6 + i * 0.1)) * A(0, q[2], 0), hex(q[1])) end
	-- what a gang keeps in the back: cabinets with everybody's name in, crates, a coat stand, boards along the wall, and the plan of the next job
	for i = 0, 2 do
		local c = CF(o + V(-20, 0, -14 + i * 3.4)) * A(0, -math.pi / 2, 0)
		solid(V(3, 6.4, 2.4), c * CF(0, 3.2, 0), hex(i == 1 and "3E4A44" or "46524C"), "Metal")
		for y = 0, 3 do deco(V(2.6, 1.3, 0.14), c * CF(0, 0.9 + y * 1.52, -1.24), hex("56645C"), "Metal") deco(V(0.9, 0.2, 0.2), c * CF(0, 1.1 + y * 1.52, -1.36), hex("C9A227"), "Metal") end
	end
	for _, q in { { -16, 17, 4, 0.2, 0 }, { -11.5, 18, 3.2, -0.3, 0 }, { -15.6, 17, 2.8, 0.7, 4 } } do
		local c = CF(o + V(q[1], q[5] + q[3] / 2, q[2])) * A(0, q[4], 0)
		solid(V(q[3], q[3], q[3]), c, hex("6A4A2C"), "WoodPlanks")
		for _, s in { -1, 1 } do deco(V(q[3] + 0.2, 0.5, q[3] + 0.2), c * CF(0, s * (q[3] / 2 - 0.3), 0), hex("4A3220"), "Wood") deco(V(0.5, q[3], q[3] + 0.2), c * CF(s * (q[3] / 2 - 0.3), 0, 0), hex("4A3220"), "Wood") end
	end
	for _, z in { -20.8, 20.8 } do deco(V(42, 3.4, 0.4), CF(o + V(0, 1.7, z)), hex("3A2418"), "Wood") deco(V(42, 0.4, 0.6), CF(o + V(0, 3.5, z)), hex("5A3A24"), "Wood") end
	for _, x in { -20.8, 20.8 } do deco(V(0.4, 3.4, 42), CF(o + V(x, 1.7, 0)), hex("3A2418"), "Wood") deco(V(0.6, 0.4, 42), CF(o + V(x, 3.5, 0)), hex("5A3A24"), "Wood") end
	local plan = CF(o + V(-6, 7.6, -20.7))
	deco(V(11, 6, 0.3), plan, hex("6A4A2C"), "Wood") deco(V(10.4, 5.4, 0.4), plan, hex("9A7A50"), "Fabric")
	for i, q in { { -3.6, 1, 2.4, 1.7 }, { 0.2, 1.3, 2, 1.4 }, { 3.4, 0.6, 2.2, 1.8 }, { -1.8, -1.4, 2.4, 1.6 }, { 2.2, -1.6, 1.8, 1.4 } } do
		deco(V(q[3], q[4], 0.1), plan * CF(q[1], q[2], 0.26) * A(0, 0, (i % 3 - 1) * 0.08), i % 2 == 0 and hex("EDEBF0") or hex("C8DCEC"))
		K.ball(0.24, plan * CF(q[1], q[2] + q[4] / 2 - 0.15, 0.36), hex("E00707"), nil, m)
	end
	for _, q in { { -1.7, 1.15, 2, 0.1 }, { 1.8, 0.95, 1.8, -0.2 }, { -2.6, -0.2, 2.2, 0.9 }, { 0.3, -1.5, 2.4, 0 }, { 2.8, -0.5, 1.9, 1.1 } } do deco(V(q[3], 0.07, 0.07), plan * CF(q[1], q[2], 0.4) * A(0, 0, q[4]), hex("E00707")) end
	for i = 1, 5 do -- stacks of chips
		for k = 1, 2 + i % 3 do
			K.cyl(0.12, 0.7, CF(o + V(-2.4 + i * 0.9, 3.3 + k * 0.13, -1.6 + (i % 2) * 0.7)), i % 2 == 0 and hex("BD2438") or hex("D8D4C8"), "SmoothPlastic", m)
		end
	end
	for _, c in { V(-18, 10, -18), V(18, 10, -18), V(-18, 10, 18), V(18, 10, 18) } do -- wall lamps: dim, warm, enough to see faces by
		local sconce = deco(V(1.2, 1.6, 0.6), CF(o + c * V(1, 1, 1.15)), hex("C9A227"), "Metal")
		K.light(sconce, hex("FFC98A"), 26, 0.9)
		K.cyl(1.7, 1.5, CF(o + c * V(1, 1, 1.09) + V(0, 0.9, 0)), hex("8A5A28"), "Neon", m, K.NEON)
		for _, y in { 0, 1.8 } do K.cyl(0.2, 1.8, CF(o + c * V(1, 1, 1.09) + V(0, y, 0)), hex("2A1810"), "Metal", m) end
	end
	for i, q in { { 0.4, 4.6 }, { 0.4, 3.8 }, { 0.4, 2.8 }, { 0.5, 1.6 }, { 0.8, 0.7 } } do K.cyl(q[1], q[2], CF(o + V(0, 11 + i * 0.36, -3)), hex(i == 5 and "C9A227" or "2A6A3A"), "Metal", m) end
	local lampHead = K.cyl(0.3, 4, CF(o + V(0, 11, -3)), hex("FFE8B0"), "Neon", m, K.NEON)
	K.light(lampHead, hex("FFE2A8"), 22, 1.6)
	deco(V(0.1, 3, 0.1), CF(o + V(0, 12.5, -3)), hex("111111"))
	-- the vault Boxcars is working on
	local vault = K.cyl(1.2, 12, CF(o + V(10, 7, -21)) * A(math.pi / 2, 0, 0), hex("5A5A64"), "Metal", m)
	vault.CanCollide = true
	K.cyl(0.8, 13.4, CF(o + V(10, 7, -20.9)) * A(math.pi / 2, 0, 0), hex("42424C"), "Metal", m)
	K.cyl(0.4, 9.4, CF(o + V(10, 7, -20.3)) * A(math.pi / 2, 0, 0), hex("6C6C78"), "Metal", m)
	for i = 1, 12 do K.cyl(0.4, 0.8, CF(o + V(10, 7, -20.3)) * A(0, 0, i * math.pi / 6) * CF(0, 5.4, 0) * A(math.pi / 2, 0, 0), hex("8A8A96"), "Metal", m) end -- its bolts
	for i = 0, 4 do deco(V(0.45, 3.2, 0.45), CF(o + V(10, 7, -19.4)) * A(0, 0, i * math.pi * 0.4) * CF(0, 1.6, 0), hex("C9A227"), "Metal") K.ball(0.8, CF(o + V(10, 7, -19.4)) * A(0, 0, i * math.pi * 0.4) * CF(0, 3.2, 0), hex("C9A227"), "Metal", m) end -- and the wheel
	K.cyl(1.4, 1.4, CF(o + V(10, 7, -19.6)) * A(math.pi / 2, 0, 0), hex("C9A227"), "Metal", m)
	K.cyl(0.5, 1.8, CF(o + V(14, 9.4, -20)) * A(math.pi / 2, 0, 0), hex("1A1A20"), "Metal", m) K.cyl(0.6, 1, CF(o + V(14, 9.4, -20)) * A(math.pi / 2, 0, 0), hex("D8D4C8"), "Metal", m)
	World.label(vault, "SOMEBODY ELSE'S VAULT", "C9A227", V(0, 8, 0))
	-- the way out
	local door = solid(V(4, 8, 0.6), CF(o + V(0, 4, 21.6)), hex("0A0A0A"), "Wood")
	World.prompt(door, "Leave", "THE LOBBY", 8).Triggered:Connect(function(pl) Story.leave(pl) end)

	for _, c in CREW do
		c.model = carapacian(c.kind, c.scale, c.at, function(model)
			badge(model, c.suit, c.color ~= "2B2B2B")
			if c.item then hold(model, c.item[1], c.item[2], c.item[3]) end
			local h = Instance.new("Highlight") -- inked edges, or a black carapace in a dark room is only a hole
			h.FillTransparency, h.OutlineColor, h.DepthMode = 1, hex("EDEBF0"), Enum.HighlightDepthMode.Occluded
			h.Parent = model
		end)
		local pr = World.prompt(c.model:FindFirstChild("HumanoidRootPart"), "Talk", c.title, 10)
		pr.Triggered:Connect(function(pl) Adventure.talk(pl, c) end)
	end

	-- the door in the lobby: black, unlabelled, in a corner of the board nothing else uses
	local lobbyDoor = solid(V(4, 8, 0.6), CF(-64, 4, -40) * A(0, math.pi / 2, 0), hex("0A0A0A"), "Wood")
	for _, z in { -42.4, -37.6 } do deco(V(1, 9, 0.8), CF(-64, 4.5, z), hex("2A1810"), "Wood") end
	deco(V(1, 1, 5.6), CF(-64, 9, -40), hex("2A1810"), "Wood")
	for _, q in { { 6.1, 2.6 }, { 2.3, 3.4 } } do deco(V(0.14, q[2], 2.8), CF(-63.66, q[1], -40), hex("1A1618"), "Wood") deco(V(0.18, q[2] - 0.5, 2.3), CF(-63.64, q[1], -40), hex("0A0A0A"), "Wood") end
	deco(V(0.2, 0.7, 1.6), CF(-63.55, 6.4, -40), hex("3A3438"), "Metal") -- the slot somebody looks at you through
	deco(V(0.4, 0.4, 0.2), CF(-63.6, 4, -41.3), hex("C9A227"), "Metal")
	World.prompt(lobbyDoor, "Knock", "A DOOR", 8).Triggered:Connect(function(pl) Story.knock(pl) end)
end

function Story.knock(pl, guest) -- guest: whatever their save says, and it isn't written in it (server/OwnerPlaces)
	local p = Data.get(pl)
	if not p or pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe") or not pl.Character then return end
	if not guest and cardCount(p) < 4 then
		Data.toast(pl, "NOBODY ANSWERS. YOU FEEL WATCHED.", "BD2438")
		return
	end
	pl:SetAttribute("Safe", HIDE_SPAWN)
	pl:SetAttribute("Hideout", true)
	Place(pl.Character, CFrame.lookAt(HIDE_SPAWN, HIDE + V(0, 4, -8)))
	if not guest and not crew(p).seen then
		crew(p).seen = true
		Data.toast(pl, "THE MIDNIGHT CREW", "BD2438")
		Data.push(pl)
	end
end

------------------------------------------------------------------ Snowman
local fights = {} -- player -> { e, arena }
local slots = {}
local SNOW = { id = "snowman", title = "SNOWMAN", color = "1E5A30", anywhere = true,
	start = function() return "intro" end,
	nodes = {
		intro = { text = "Put it down.",
			choices = { { "Who are you?", to = "who" }, { "Put it back.", to = "spare", act = function(pl, p) Story.spare(pl, p) end }, { "Make me.", to = nil, act = function(pl) Story.fight(pl) end } } },
		who = { text = "Snowman. The eight ball. The one who goes in last. You're standing on my table, and you're holding my number.",
			choices = { { "Put it back.", to = "spare", act = function(pl, p) Story.spare(pl, p) end }, { "Make me.", to = nil, act = function(pl) Story.fight(pl) end } } },
		spare = { text = "Good. Tell Slick he still owes me, and that he always will. Now wake up.", choices = { { "Wake up.", to = nil, act = function(pl) Story.endFight(pl) end } } },
		wake = { text = "Leaving already? Put it down on your way out.", choices = { { "Wake up.", to = nil, act = function(pl) Story.endFight(pl) end } } },
		yield = { text = "Enough. You've made your point, and if I go down, so does everything else. Keep the ball. Tell Slick it changes nothing.",
			choices = { { "Wake up.", to = nil, act = function(pl, p) crew(p).outcome = "beaten" Research.check(pl) Story.endFight(pl) end } } },
	} }

local function buildTable(o, parent) -- a pool table the size of a room, a clock that won't stop, and nothing else
	local function s(size, cf, color, mat) return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = parent }) end
	s(V(110, 4, 64), CF(o + V(0, -2, 0)), hex("2E7A3A"), "Fabric")
	for _, r in { { V(118, 4, 4), V(0, 1, 34) }, { V(118, 4, 4), V(0, 1, -34) }, { V(4, 4, 72), V(57, 1, 0) }, { V(4, 4, 72), V(-57, 1, 0) } } do
		s(r[1], CF(o + r[2]), hex("4A2A1A"), "Wood")
	end
	for _, w in { { V(130, 60, 2), V(0, 30, 44) }, { V(130, 60, 2), V(0, 30, -44) }, { V(2, 60, 90), V(64, 30, 0) }, { V(2, 60, 90), V(-64, 30, 0) } } do
		s(w[1], CF(o + w[2]), hex("000000")).Transparency = 1
	end
	for _, q in { V(-54, 0.02, -31), V(0, 0.02, -32), V(54, 0.02, -31), V(-54, 0.02, 31), V(0, 0.02, 32), V(54, 0.02, 31) } do
		K.cyl(0.1, 6, CF(o + q), hex("050505"), "SmoothPlastic", parent)
	end
	for _, q in { V(-54, 1, -31), V(0, 1, -33), V(54, 1, -31), V(-54, 1, 31), V(0, 1, 33), V(54, 1, 31) } do K.cyl(0.3, 7.4, CF(o + q * V(1, 0, 1)), hex("C9A227"), "Metal", parent) end -- brass round each pocket
	for _, z in { -1, 1 } do
		K.part(V(48, 1.6, 0.6), CF(o + V(-27, 1.2, z * 31.9)), hex("246230"), "Fabric", parent) K.part(V(48, 1.6, 0.6), CF(o + V(27, 1.2, z * 31.9)), hex("246230"), "Fabric", parent) -- the cushions
		for i = -3, 3 do if i ~= 0 then K.part(V(0.9, 0.1, 0.9), CF(o + V(i * 13.4, 3.02, z * 34)) * A(0, math.pi / 4, 0), hex("EDEBF0"), nil, parent) end end
		K.part(V(0.6, 1.6, 54), CF(o + V(z * 54.9, 1.2, 0)), hex("246230"), "Fabric", parent)
		for i = -1, 1 do K.part(V(0.9, 0.1, 0.9), CF(o + V(z * 57, 3.02, i * 15)) * A(0, math.pi / 4, 0), hex("EDEBF0"), nil, parent) end
	end
	K.part(V(0.3, 0.06, 60), CF(o + V(-27, 0.04, 0)), hex("CFE8D0"), nil, parent) K.cyl(0.08, 1, CF(o + V(27, 0.04, 0)), hex("CFE8D0"), nil, parent)
	K.cyl(0.7, 32.4, CF(o + V(0, 26, -60.2)) * A(math.pi / 2, 0, 0), hex("4A2A1A"), "Wood", parent)
	local clock = K.cyl(0.8, 30, CF(o + V(0, 26, -60)) * A(math.pi / 2, 0, 0), hex("EDEBF0"), "SmoothPlastic", parent)
	K.light(clock, hex("FFF6E0"), 60, 0.6)
	for i = 1, 12 do K.part(V(0.6, 2, 0.4), CF(o + V(0, 26, -59.4)) * A(0, 0, i * math.pi / 6) * CF(0, 12.5, 0), K.INK, "SmoothPlastic", parent) end
	K.part(V(0.6, 10, 0.4), CF(o + V(0, 26, -59.2)) * CF(0, 5, 0), K.INK, "SmoothPlastic", parent)
	local exit = s(V(4, 0.4, 4), CF(o + V(0, 0.2, 26)), hex("EDEBF0"), "Neon")
	exit.Name = "Wake"
	for _, x in { -30, 0, 30 } do
		local lamp = K.cyl(1, 8, CF(o + V(x, 22, 0)), hex("1E3A22"), "Metal", parent)
		K.light(lamp, hex("FFE8B0"), 40, 1.2)
	end
end

function Story.takeBall(pl)
	local p = Data.get(pl)
	if not p or fights[pl] or not pl.Character then return end
	if crew(p).job ~= "eightball" or crew(p).outcome then
		Data.toast(pl, "IT DOESN'T FEEL LIKE YOURS TO TAKE.", "2E9A4A")
		return
	end
	local slot = 1
	while slots[slot] do slot += 1 end
	slots[slot] = pl
	local o = Content.FELT + V(slot * 300, 0, 0)
	local arena = Instance.new("Model")
	arena.Name = "FeltTable"
	arena.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	buildTable(o, arena)
	arena.Parent = workspace:WaitForChild("World")
	World.prompt(arena.Wake, "Wake up", "THE DREAM BUBBLES", 8).Triggered:Connect(function(who)
		if who ~= pl then return end
		if fights[pl] and not fights[pl].done and Combat.enemies[fights[pl].e] then return Data.toast(pl, "SHE ISN'T FINISHED WITH YOU.", "2E9A4A") end
		Story.endFight(pl)
	end)
	local zone = "felt_" .. pl.UserId
	pl:SetAttribute("Floor", nil)
	pl:SetAttribute("Safe", o + V(0, 4, 16))
	pl:SetAttribute("Zone", zone)
	Place(pl.Character, CFrame.lookAt(o + V(0, 4, 16), o + V(0, 4, 0)))
	local e = Enemies.spawn("snowman", CFrame.lookAt(o + V(0, 6, 4), o + V(0, 6, 16)), zone, { quiet = true, floor = o })
	e.table = V(55, 0, 32) -- to its rails (buildTable): the balls come back off them
	e.hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) -- she can't die: the universe goes with her
	e.minHp = e.hum.MaxHealth * YIELD
	local edge = Instance.new("Highlight")
	edge.FillTransparency, edge.OutlineColor, edge.DepthMode = 1, hex("EDEBF0"), Enum.HighlightDepthMode.Occluded
	edge.Parent = e.model
	e.stunUntil = math.huge
	Combat.enemies[e] = nil -- nobody can hit her until the fight starts (Story.fight)
	e.dummyImmune = true
	local f = { e = e, arena = arena, slot = slot, o = o, talk = setmetatable({ model = e.model }, { __index = SNOW }) }
	fights[pl] = f
	e.hum.HealthChanged:Connect(function(h)
		if f.done or h > e.minHp + 1 then return end
		f.done = true
		Combat.enemies[e] = nil
		e.alive, e.stunUntil = false, math.huge
		task.delay(0.6, function()
			if fights[pl] == f then Adventure.show(pl, f.talk, "yield") end
		end)
	end)
	local died
	died = pl.Character:FindFirstChildOfClass("Humanoid").Died:Connect(function()
		died:Disconnect()
		if fights[pl] ~= f or f.done then return end
		Data.toast(pl, "SNOWMAN LETS YOU WAKE UP. THE BALL IS BACK ON THE TABLE.", "2E9A4A")
		Story.endFight(pl)
	end)
	Data.toast(pl, "THE FELT", "2E9A4A")
	task.delay(1.2, function() if fights[pl] == f then Adventure.show(pl, f.talk, "intro") end end)
end

function Story.fight(pl)
	local f = fights[pl]
	if not f or f.done then return end
	Combat.enemies[f.e] = true
	f.e.dummyImmune = nil
	Combat.fx("bossintro", { model = f.e.model, at = f.e.root.Position, title = "SNOWMAN", sub = Content.enemies.snowman.sub, run = pl:GetAttribute("Zone") })
	f.e.stunUntil = os.clock() + 4 -- hold still for the intro
end

function Story.spare(pl, p)
	crew(p).outcome = "spared"
	Research.check(pl)
	local f = fights[pl]
	if f then f.done = true end
end

function Story.endFight(pl, stay) -- back to the dream bubbles, whatever happened (stay: leaving for somewhere else)
	local f = fights[pl]
	if not f then return end
	fights[pl] = nil
	slots[f.slot] = nil
	Combat.enemies[f.e] = nil
	f.e.alive = false
	f.e.model:Destroy()
	task.delay(1, function() f.arena:Destroy() end)
	pl:SetAttribute("Zone", nil)
	pl:SetAttribute("Safe", nil)
	if not stay and pl.Parent and pl.Character then Dreams.enter(pl) end
	local p = Data.get(pl)
	if p and crew(p).outcome then Data.toast(pl, "GO AND TELL SLICK.", "BD2438") end
	if p then Data.push(pl) end
end

------------------------------------------------------------------ in and out
function Story.leave(pl, stay) -- the back room's door, the gate button, or leaving the game
	if fights[pl] then
		fights[pl].done = true
		Story.endFight(pl, stay)
	end
	if pl:GetAttribute("Hideout") then
		pl:SetAttribute("Hideout", nil)
		pl:SetAttribute("Safe", nil)
		if not stay and pl.Character then Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN)) end
	end
end
Players.PlayerRemoving:Connect(function(pl)
	local f = fights[pl]
	if f then
		fights[pl] = nil
		slots[f.slot] = nil
		Combat.enemies[f.e] = nil
		f.e.model:Destroy()
		f.arena:Destroy()
	end
end)

function Story.build()
	buildHideout()
	card(CARDS[1], CF(-58, 0.04, -30) * A(0, 0.4, 0)) -- the lobby, by the west rail
	local derse = Dreams.MEMORIES[4].c
	card(CARDS[2], derse * CF(0, 1.43, -2) * A(0, 1, 0)) -- on the dreamer's bed (server/Dreams' Derse set)
	local hutA = 3 / 7 * math.pi * 2 + 0.3 -- server/Adventure's third hut
	card(CARDS[3], CF(Content.ADVENTURE + V(math.cos(hutA) * 47, 0.04, math.sin(hutA) * 47)) * A(0, 2, 0))
	local felt = Dreams.hidden
	card(CARDS[4], felt * CF(-3.6, 2.73, 4.3) * A(0, 0.3, 0)) -- on the felt, clear of the cue ball
	local ball = deco(V(1.4, 1.4, 1.4), felt * CF(2.2, 3.1, 2.6), hex("000000"), nil, { Transparency = 1, CanQuery = true })
	World.prompt(ball, "Take", "THE EIGHT BALL", 7).Triggered:Connect(function(pl) Story.takeBall(pl) end)
	m.Parent = workspace:WaitForChild("World")
end

Story.CARDS, Story.CREW, Story.SNOW, Story.fights, Story.carapacian = CARDS, CREW, SNOW, fights, carapacian
return Story
