-- Server entry point: builds the world and wires players, remotes and lobby interactions.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)

local Data = require(script.Parent.Data)
local World = require(script.Parent.World)
local Avatar = require(script.Parent.Avatar)
local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local CS = require(script.Parent.CompanionsServer)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)
local Dreams = require(script.Parent.Dreams)
local Adventure = require(script.Parent.Adventure)
local Story = require(script.Parent.Story)
local Training = require(script.Parent.Training)

World.setupLighting()
local lobby = World.buildLobby()
Pvp.init(lobby.pvpPads)
Runs.sign = lobby.gateSign
Dreams.build()
Adventure.build()
Adventure.spawnImps()
Story.build()

Training.build() -- the practice dummies moved up to the rooftop

-- Studio-only testing shortcuts (] grant, [ skip to boss); live servers refuse them.
local devCommands = game:GetService("RunService"):IsStudio() and {
	grant = function(pl)
		Data.addGrist(pl, 20000)
		Data.addXP(pl, Content.rungXP(12))
	end,
	prime = Runs.devPrime,
	boss = Runs.devSkip,
}

------------------------------------------------------------------ lobby interactions
local function openMenu(menu, tab)
	return function(pl) Net.FX:FireClient(pl, "openmenu", { menu = menu, tab = tab }) end
end
lobby.prompts.characters.Triggered:Connect(openMenu("characters", "O"))
lobby.prompts.companions.Triggered:Connect(openMenu("companions"))
lobby.prompts.upgrades.Triggered:Connect(openMenu("upgrades"))
lobby.prompts.goals.Triggered:Connect(openMenu("goals"))
lobby.prompts.training.Triggered:Connect(Training.enter)
lobby.prompts.watch.Triggered:Connect(Pvp.watch)

-- The plaza's two solo pads take you once you have stood on them a moment.
do
	local STAND = 1.5
	local enter = { adventure = Adventure.enter, dreams = Dreams.enter }
	local since = {} -- [player] = { pad id, when they stepped on }
	task.spawn(function()
		while true do
			task.wait(0.25)
			for _, pl in Players:GetPlayers() do
				local r, on = Combat.rootOf(pl), nil
				if r and not (pl:GetAttribute("Run") or pl:GetAttribute("Match") or pl:GetAttribute("Safe")) then
					for id, pad in lobby.soloPads do
						local d = r.Position - pad.at
						if Vector3.new(d.X, 0, d.Z).Magnitude < 5 and math.abs(d.Y) < 8 then on = id end
					end
				end
				local s = since[pl]
				if not on then since[pl] = nil
				elseif not s or s[1] ~= on then since[pl] = { on, os.clock() }
				elseif os.clock() - s[2] >= STAND then
					since[pl] = nil
					enter[on](pl)
				end
			end
			for pl in since do if not pl.Parent then since[pl] = nil end end
		end
	end)
end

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
		pl.Character:PivotTo(CFrame.new(Content.LOBBY_SPAWN))
		task.delay(1, function() padDebounce[pl] = nil end)
	end
end)

local function updatePester()
	local lines = { "<b>pesterchum</b>", "", "CHUMROLL:" }
	for _, pl in Players:GetPlayers() do
		local h, c = pl:GetAttribute("Handle"), pl:GetAttribute("TextColor")
		if h and c then table.insert(lines, string.format('<font color="#%s">● %s</font>', c, h)) end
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
		if safe and pl.Character == char then char:PivotTo(CFrame.new(safe)) end
	end)
	hum.Died:Connect(function() Runs.onDeath(pl) end)
	updatePester()
end

local function onPlayer(pl)
	pl.DevEnableMouseLock = false -- Shift is dodge
	pl.CharacterAdded:Connect(function(char) onCharacter(pl, char) end)
	if pl.Character then task.spawn(onCharacter, pl, pl.Character) end
	Data.load(pl)
	Data.push(pl)
end
Players.PlayerAdded:Connect(onPlayer)
for _, pl in Players:GetPlayers() do task.spawn(onPlayer, pl) end
Players.PlayerRemoving:Connect(function(pl)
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
	p.Selected, p.Form = id, form
	Combat.reset(pl)
	task.spawn(Avatar.transform, pl, quick)
	Data.push(pl)
	updatePester()
	return true, Characters.list[id].name .. (form == "GT" and " · God Tier" or "") .. " selected."
end

-- The Quest Bed ascends whoever you are playing: it buys their God Tier if it can, then wakes you in it.
-- The Alchemiter is the one place in the lobby to change character.
lobby.prompts.godtier.Triggered:Connect(function(pl)
	local p = Data.get(pl)
	if not p then return end
	local c = Characters.list[p.Selected]
	if not c.gtRung then return Data.toast(pl, string.upper(c.name) .. " NEVER REACHED GOD TIER IN CANON.", "FF5A5A") end
	if p.Form == "GT" then return Data.toast(pl, "ALREADY GOD TIER.", "FFC94D") end
	if not p.Owned[p.Selected .. "_GT"] then
		local ok, msg = Data.buy(pl, p.Selected, "GT")
		if not ok then return Data.toast(pl, string.upper(msg), "FF5A5A") end
	end
	select(pl, p.Selected, "GT", p.Prefs and p.Prefs.cinematics == "Short")
end)

------------------------------------------------------------------ remotes
Net.Action.OnServerEvent:Connect(Combat.handleAction)

local lastReq = {}
Net.Request.OnServerInvoke = function(pl, cmd, a, b, c)
	local t = os.clock()
	if (lastReq[pl] or 0) > t - 0.15 then return false, "Slow down." end
	lastReq[pl] = t
	local p = Data.get(pl)
	if not p then return false, "Still loading your profile." end
	if cmd == "profile" then
		Data.push(pl)
		return true
	elseif cmd == "dev" then
		local fn = devCommands and devCommands[a]
		if fn then fn(pl) end
		return fn ~= nil
	elseif cmd == "buy" then
		return Data.buy(pl, a, b)
	elseif cmd == "preview" then
		return Avatar.preview(pl, a, b)
	elseif cmd == "select" then
		return select(pl, a, b, c == true) -- c: the player's "short cinematics" setting
	elseif cmd == "prefs" then
		Data.setPrefs(pl, a)
		return true
	elseif cmd == "upgrade" then
		if Runs.get(pl) or Pvp.inMatch(pl) then return false, "Leave your session first." end
		return Data.upgrade(pl, a)
	elseif cmd == "claim" then
		return Data.claim(pl, a, b)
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
		Pvp.unwatch(pl)
		Story.leave(pl, true) -- first: a Snowman fight would otherwise put you back to sleep
		Dreams.wake(pl, true)
		Adventure.leave(pl, true)
		Training.leave(pl, true)
		Runs.enterGate(pl)
		return true
	elseif cmd == "ready" then
		Runs.ready(pl)
		Pvp.ready(pl)
		return true
	elseif cmd == "emote" then
		local e, p = Progress.emote(a), Data.get(pl)
		if not (e and p and e.has(p) and pl.Character) then return false, "Locked." end
		Combat.fx("emote", { char = pl.Character, pose = e.pose, dur = e.dur })
		return true
	elseif cmd == "unwatch" then
		return Pvp.unwatch(pl)
	elseif cmd == "talk" then
		return Adventure.choose(pl, a)
	elseif cmd == "pvpmode" then
		return Pvp.setMode(pl, a)
	elseif cmd == "leavegate" then
		Runs.leaveGate(pl)
		Pvp.stepOff(pl)
		return true
	elseif cmd == "leave" then
		Runs.leave(pl)
		Pvp.leave(pl)
		return true
	end
	return false, "Unknown request."
end
Players.PlayerRemoving:Connect(function(pl) lastReq[pl] = nil end)
