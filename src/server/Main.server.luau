-- Server entry point: builds the world and wires players, remotes and lobby interactions.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Owners = require(Shared.Owners)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)

local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Avatar = require(script.Parent.Avatar)
local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local CS = require(script.Parent.CompanionsServer)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)
local Dreams = require(script.Parent.Dreams)
local Reverie = require(script.Parent.Reverie) -- the memories in them that can be dreamt again
local Adventure = require(script.Parent.Adventure)
local Lands = require(script.Parent.Lands) -- the other three Lands
local Drift = require(script.Parent.Drift) -- the Dream Bubbles that come and go
local Bonds = require(script.Parent.Bonds)
local Story = require(script.Parent.Story)
local Training = require(script.Parent.Training)
local Gallery = require(script.Parent.Gallery)
local Archive = require(script.Parent.Archive)
local Life = require(script.Parent.Life)
local Rooms = require(script.Parent.Rooms)
local Denizens = require(script.Parent.Denizens)
local Exiles = require(script.Parent.Exiles)
local Hangout = require(script.Parent.Hangout)
local Research = require(script.Parent.Research)
local Ascents = require(script.Parent.Ascents)
local Cards = require(script.Parent.Cards)
local Skins = require(script.Parent.Skins)
local Shop = require(script.Parent.Shop)
local Mastery = require(script.Parent.Mastery)
local Social = require(script.Parent.Social)
local Stickers = require(script.Parent.Stickers)
local Party = require(script.Parent.Party)
local Guide = require(script.Parent.Guide)
require(script.Parent.BossFights) -- what is said in them, and what the ground does in their second half
require(script.Parent.GodTier) -- what they do differently in a session, hooked onto Combat

World.setupLighting()
local lobby = World.buildLobby()
function Pvp.fetch(pl) -- out of wherever they are, to be put on a gate
	Pvp.unwatch(pl)
	Ascents.leave(pl, true)
	Story.leave(pl, true) -- first: a Snowman fight would otherwise put you back to sleep
	Dreams.wake(pl, true)
	Denizens.leave(pl, true) -- before the two places his doors are in: it hands back where you came in
	Adventure.leave(pl, true)
	Training.leave(pl, true)
	Archive.leave(pl, true)
	Gallery.leave(pl, true)
end
Pvp.init(lobby.pvpPads)
Dreams.build()
Adventure.build()
Adventure.spawnImps()
Lands.build()
Drift.build()
Rooms.build()
Life.build()
Story.build()
Gallery.build()
Archive.build()
Denizens.build()
Exiles.build()
Hangout.build()
Social.build()
Stickers.build()
Party.build()
Bonds.marble("lobby", Vector3.new(-62.5, 0.4, 62.5), workspace.World.Lobby)
Bonds.marble("study", require(Shared.Hangout).STUDY + Vector3.new(-18.6, 0.5, -13.6), workspace.World.Lobby) -- behind the safe

Training.build() -- the practice dummies moved up to the rooftop

-- Studio-only testing shortcuts (] grant, [ skip to boss); live servers refuse them.
local devCommands = game:GetService("RunService"):IsStudio() and {
	grant = function(pl)
		Data.addGrist(pl, 20000)
		Data.addXP(pl, Content.rungXP(12))
	end,
	prime = Runs.devPrime,
	boss = Runs.devSkip,
	next = Runs.devNext,
	invade = Runs.devInvade,
	ult = Combat.devFill,
	file = Research.dev,
	anc = Archive.dev,
	asc = Ascents.dev,
}

------------------------------------------------------------------ lobby interactions
local function openMenu(menu, tab)
	return function(pl) Net.FX:FireClient(pl, "openmenu", { menu = menu, tab = tab }) end
end
lobby.prompts.characters.Triggered:Connect(openMenu("characters", "O"))
lobby.prompts.companions.Triggered:Connect(openMenu("companions"))
lobby.prompts.upgrades.Triggered:Connect(openMenu("upgrades"))
lobby.prompts.goals.Triggered:Connect(openMenu("goals"))
lobby.prompts.donate.Triggered:Connect(function(pl) Net.FX:FireClient(pl, "opendonate", {}) end)
lobby.prompts.album.Triggered:Connect(function(pl) Net.FX:FireClient(pl, "openalbum", {}) end)
lobby.prompts.wardrobe.Triggered:Connect(function(pl) Net.FX:FireClient(pl, "openwardrobe", {}) end)
lobby.prompts.trollian.Triggered:Connect(function(pl) Net.FX:FireClient(pl, "opentrollian", { tab = "boards" }) end)
lobby.prompts.watch.Triggered:Connect(Pvp.watch)

-- The lobby gates (server/Pvp) start every mode; these are the ones that live outside Pvp.
local function each(enter) return function(list) for _, pl in list do task.spawn(enter, pl) end end end
Pvp.setStart("session", Runs.startParty)
Pvp.setStart("pvbots", Runs.startBots)
Pvp.setStart("adventure", each(Adventure.enter))
Pvp.setStart("dreams", each(Dreams.enter))
Pvp.setStart("training", each(Training.enter))

lobby.prompts.secret.Triggered:Connect(function(pl)
	local p = Data.get(pl)
	if not p then return end
	if not p.Secrets.lilcal then
		p.Secrets.lilcal = true
		Data.checkUnlocks(pl)
		Data.push(pl)
	end
	Data.toast(pl, "...", "E00707")
end)

for _, entry in Content.lore do
	lobby.lore[entry.id].Triggered:Connect(function(pl)
		local p = Data.get(pl)
		if not p then return end
		Net.FX:FireClient(pl, "lore", entry)
		if not p.Lore[entry.id] then
			p.Lore[entry.id] = true
			Data.addGrist(pl, 50)
		end
	end)
end

local padDebounce = {}
lobby.returnPad.Touched:Connect(function(hit)
	local pl = Players:GetPlayerFromCharacter(hit.Parent)
	if pl and not padDebounce[pl] then
		padDebounce[pl] = true
		Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN))
		task.delay(1, function() padDebounce[pl] = nil end)
	end
end)

local function updatePester()
	local lines = { "<b>pesterchum</b>", "", "CHUMROLL:" }
	for _, pl in Players:GetPlayers() do
		local h, c = pl:GetAttribute("Handle"), pl:GetAttribute("TextColor")
		if h and c then table.insert(lines, string.format('<font color="#%s">● %s</font>%s', c, h, Owners.is(pl) and ' <font color="#A6FF45">★</font> <b>SUPABURB OWNER</b>' or "")) end
	end
	lobby.pester.Text = table.concat(lines, "\n")
end

------------------------------------------------------------------ players
local function onCharacter(pl, char)
	local hum = char:WaitForChild("Humanoid")
	char:WaitForChild("HumanoidRootPart")
	if not char.Parent then char.AncestryChanged:Wait() end
	while pl.Parent and not Data.get(pl) do task.wait(0.1) end
	if not pl.Parent or pl.Character ~= char then return end
	Combat.state(pl).blocking = false
	Avatar.apply(pl)
	-- wait, as loadFloor does: the client owns its new character and would report the lobby spawn over our move
	task.delay(0.6, function()
		local run = Runs.get(pl)
		if run and pl.Character == char then Runs.placeAtSpawn(run, pl) end
	end)
	task.delay(0.6, function() -- asleep or adventuring: dying keeps you where you were (server/Dreams, server/Adventure)
		local safe = pl:GetAttribute("Safe")
		if safe and pl.Character == char then Place(char, CFrame.new(safe)) end
	end)
	hum.Died:Connect(function() Runs.onDeath(pl) end)
	updatePester()
end

local function onPlayer(pl)
	pl.DevEnableMouseLock = false -- client/Aim has one of its own, for phones and controllers too
	pl.CharacterAdded:Connect(function(char) onCharacter(pl, char) end)
	if pl.Character then task.spawn(onCharacter, pl, pl.Character) end
	Data.load(pl)
	local p = Data.get(pl)
	if p then p.Own = {} end -- what passes give is asked for afresh, never read from a save
	Data.push(pl)
	Shop.check(pl)
end
Players.PlayerAdded:Connect(onPlayer)
for _, pl in Players:GetPlayers() do task.spawn(onPlayer, pl) end
Players.PlayerRemoving:Connect(function(pl)
	task.spawn(Social.write, pl) -- the boards first: it reads the profile before that is let go
	Data.release(pl)
	task.defer(updatePester)
end)

------------------------------------------------------------------ choosing who you play
local function select(pl, id, form, quick)
	local p = Data.get(pl)
	if not p then return false, "Still loading your profile." end
	if type(id) ~= "string" or not Characters.list[id] then return false, "Unknown character." end
	form = form == "GT" and "GT" or "O"
	if not p.Owned[id .. "_" .. form] then return false, "Not owned yet." end
	if Runs.get(pl) then return false, "Leave your session first." end
	if Pvp.inMatch(pl) then return false, "Finish your strife first." end
	if pl:GetAttribute("Transforming") then return false, "Still transforming." end
	if Avatar.trial[pl] then return false, "Not in the middle of this." end
	p.Selected, p.Form = id, form
	Combat.reset(pl)
	task.spawn(Avatar.transform, pl, quick)
	Data.push(pl)
	updatePester()
	return true, Characters.list[id].name .. (form == "GT" and " · God Tier" or "") .. " selected."
end

-- The Quest Bed is for whoever you are playing: asleep on it they face their trial (server/Ascents), or wake as what they already are.
-- The Alchemiter is the one place in the lobby to change character.
lobby.prompts.godtier.Triggered:Connect(function(pl)
	local p = Data.get(pl)
	if not p then return end
	local c = Characters.list[p.Selected]
	if not c.gtRung then return Data.toast(pl, string.upper(c.name) .. " NEVER REACHED GOD TIER IN CANON.", "FF5A5A") end
	if p.Form == "GT" then return Data.toast(pl, "ALREADY GOD TIER.", "FFC94D") end
	if p.Owned[p.Selected .. "_GT"] then return select(pl, p.Selected, "GT", p.Prefs and p.Prefs.cinematics == "Short") end
	local ok, msg = Ascents.start(pl)
	if not ok then Data.toast(pl, string.upper(msg), "FF5A5A") Net.FX:FireClient(pl, "openfile", { id = p.Selected }) end
end)
function Ascents.become(pl, id) local p = Data.get(pl) return select(pl, id, "GT", p.Prefs and p.Prefs.cinematics == "Short") end

------------------------------------------------------------------ remotes
Net.Action.OnServerEvent:Connect(Combat.handleAction)

local lastReq, lastRead = {}, {}
local READS = { board = true, week = true, card = true } -- asked for by screens on their own: counted apart, so that they never turn away something the player pressed
Net.Request.OnServerInvoke = function(pl, cmd, a, b, c, d)
	local t = os.clock()
	local last = READS[cmd] and lastRead or lastReq
	if (last[pl] or 0) > t - 0.15 then return false, "Slow down." end
	last[pl] = t
	local p = Data.get(pl)
	if not p then return false, "Still loading your profile." end
	if cmd == "profile" then
		Data.push(pl)
		return true
	elseif cmd == "dev" then
		local fn = devCommands and devCommands[a]
		if fn then fn(pl, b) end
		return fn ~= nil
	elseif cmd == "buy" then
		return Data.buy(pl, a, b)
	elseif cmd == "preview" then
		return Avatar.preview(pl, a, b, c, d)
	elseif cmd == "select" then
		return select(pl, a, b, c == true) -- c: the player's "short cinematics" setting
	elseif cmd == "guide" then
		return Guide.ask(pl, a)
	elseif cmd == "pin" then
		return Guide.pin(pl, a)
	elseif cmd == "prefs" then
		Data.setPrefs(pl, a)
		return true
	elseif cmd == "upgrade" then
		if Runs.get(pl) or Pvp.inMatch(pl) then return false, "Leave your session first." end
		return Data.upgrade(pl, a)
	elseif cmd == "claim" then
		if a == "week" or a == "holiday" or a == "together" then return Social.claim(pl, a, b) end
		return Data.claim(pl, a, b)
	elseif cmd == "party" then
		return Party.ask(pl, a, b)
	elseif cmd == "board" then
		return Social.rows(pl, a)
	elseif cmd == "week" then
		return Social.week(pl)
	elseif cmd == "card" then
		return Social.card(pl, a)
	elseif cmd == "face" then
		return Social.face(pl, a, b)
	elseif cmd == "sticker" then -- a: use, hand or stick
		if a == "use" then return Stickers.use(pl, b) elseif a == "hand" then return Stickers.hand(pl, b) elseif a == "stick" then return Stickers.stick(pl, b, c) end
		return false, "Unknown."
	elseif cmd == "boon" then
		return Runs.takeBoon(pl, a)
	elseif cmd == "reroll" then
		return Runs.reroll(pl)
	elseif cmd == "depth" then
		if Runs.get(pl) then return false, "Leave your session first." end
		p.PickDepth = p.PickDepth % p.Depth + 1
		Data.push(pl)
		return true
	elseif cmd == "equip" then
		return CS.equip(pl, a)
	elseif cmd == "unequip" then
		return CS.unequip(pl, a)
	elseif cmd == "follow" then
		if a ~= "Close" and a ~= "Loose" then return false, "Unknown mode." end
		p.Follow = a
		pl:SetAttribute("Follow", a)
		Data.push(pl)
		return true
	elseif cmd == "enter" then
		if pl:GetAttribute("Transforming") then return false, "Still transforming." end
		if Pvp.inMatch(pl) then return false, "Finish your strife first." end
		Pvp.fetch(pl)
		Runs.enterGate(pl)
		return true
	elseif cmd == "ready" then
		Pvp.ready(pl)
		return true
	elseif cmd == "document" then
		return Gallery.read(pl, a, b)
	elseif cmd == "track" then
		if Archive.isOurs(a) then return Archive.track(pl, a) end
		return Research.track(pl, a)
	elseif cmd == "heirloom" then
		return Archive.carry(pl, a)
	elseif cmd == "alchemize" then
		return Cards.make(pl, a)
	elseif cmd == "code" then
		return Cards.type(pl, a)
	elseif cmd == "wear" then
		return Cards.wear(pl, a)
	elseif cmd == "wield" then
		return Cards.wield(pl, a)
	elseif cmd == "page" then
		return Cards.claim(pl, a)
	elseif cmd == "skin" then
		return Skins.buy(pl, a)
	elseif cmd == "dress" then
		return Skins.dress(pl, a, b)
	elseif cmd == "plate" then
		return Skins.plate(pl, a)
	elseif cmd == "outfit" then
		if a == "keep" then return Skins.keep(pl, b) end
		return Skins.wearOutfit(pl, b, select)
	elseif cmd == "archive" then
		return Archive.enter(pl)
	elseif cmd == "ascend" then
		return Ascents.start(pl)
	elseif cmd == "answer" then
		return Research.answer(pl, a, b)
	elseif cmd == "title" then
		local ok, msg
		if type(a) == "string" and a:sub(1, 2) == "m_" then ok, msg = Mastery.title(pl, a) elseif Archive.isOurs(a) then ok, msg = Archive.title(pl, a) else ok, msg = Research.title(pl, a) end
		if ok then Avatar.title(pl) end
		return ok, msg
	elseif cmd == "emote" then
		local e, p = Progress.emote(a), Data.get(pl)
		if not (e and p and e.has(p) and pl.Character) then return false, "Locked." end
		Combat.fx("emote", { char = pl.Character, pose = e.pose or e.poseOf(p), dur = e.dur })
		return true
	elseif cmd == "finish" then
		return Mastery.finish(pl, a)
	elseif cmd == "unwatch" then
		return Pvp.unwatch(pl)
	elseif cmd == "talk" then
		return Adventure.choose(pl, a)
	elseif cmd == "pvpmode" then
		return Pvp.setMode(pl, a)
	elseif cmd == "seek" then
		return Pvp.seek(pl, a)
	elseif cmd == "rematch" then
		return Pvp.rematch(pl)
	elseif cmd == "leavegate" then
		Pvp.stepOff(pl)
		return true
	elseif cmd == "leave" and pl:GetAttribute("Dreaming") then Reverie.left(pl) return true
	elseif cmd == "leave" then
		if Archive.turnBack(pl) or Ascents.leave(pl) then return true end
		Runs.leave(pl)
		Pvp.leave(pl)
		return true
	end
	return false, "Unknown request."
end
Players.PlayerRemoving:Connect(function(pl) lastReq[pl], lastRead[pl] = nil, nil end)
require(script.Parent.Owner).build(lobby) -- the owners' dashboard. Last: it knows its way round everything above
