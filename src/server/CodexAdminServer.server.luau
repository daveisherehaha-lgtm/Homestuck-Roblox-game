local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local shared = RS:WaitForChild("Shared")
local Characters = require(shared:WaitForChild("Characters"))
local Companions = require(shared:WaitForChild("Companions"))
local Cards = require(shared:WaitForChild("Cards"))
local Stick = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Stickers)
local Content = require(shared:WaitForChild("Content"))
local Net = require(shared:WaitForChild("Net"))

local serverFolder = SSS:WaitForChild("Server")
local Data = require(serverFolder:WaitForChild("Data"))
local Avatar = require(serverFolder:WaitForChild("Avatar"))
local Combat = require(serverFolder:WaitForChild("Combat"))
local Enemies = require(serverFolder:WaitForChild("Enemies"))
local Runs = require(serverFolder:WaitForChild("Runs"))

local oldPreview = SSS:FindFirstChild("CodexAnimationPreviewRunner")
if oldPreview then oldPreview:Destroy() end

local remote = RS:FindFirstChild("CodexAdminRemote")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "CodexAdminRemote"
	remote.Parent = RS
end

local OWNER_USER_IDS = { [266002121] = true, [3992502386] = true } -- the developers (helladave, DOWNRIGHTCH33KY): the panel works for them in published servers
local function isAdmin(player)
	return RunService:IsStudio() or OWNER_USER_IDS[player.UserId] == true
end

local function status(player, text, color)
	remote:FireClient(player, "status", { text = text, color = color or "EDEBF0" })
end

local function rootOf(player)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return nil, nil, nil end
	return root, hum, char
end

local function grantEverything(player)
	local p = Data.get(player)
	if not p then return false, "Profile is still loading." end
	p.Grist = 999999
	p.XP = Content.rungXP(50)
	for id, c in Characters.list do
		p.Owned[id .. "_O"] = true
		if c.forms.GT then p.Owned[id .. "_GT"] = true end
	end
	for _, id in Companions.order do p.Comps[id] = true end
	for id, c in Cards.list do if not c.has and not c.given then p.Cards[id] = true end end
	for _, d in Stick.LIST do p.Stickers[d.id] = p.Stickers[d.id] or os.time() end
	p.Depth = math.max(p.Depth or 1, 5)
	p.PickDepth = p.Depth
	Data.checkUnlocks(player, true)
	Data.refreshBody(player, true)
	Data.push(player)
	return true, "Everything unlocked: roster, God Tiers, companions, grist, and rung 50."
end

local function selectCharacter(player, id, form)
	local p = Data.get(player)
	local c = Characters.list[id]
	if not p or not c then return false, "Unknown character." end
	form = form == "GT" and "GT" or "O"
	if form == "GT" and not c.forms.GT then form = "O" end
	p.Owned[id .. "_O"] = true
	if form == "GT" then p.Owned[id .. "_GT"] = true end
	p.Selected, p.Form = id, form
	Combat.reset(player)
	if Runs.get(player) then pcall(Runs.leave, player) end
	task.spawn(Avatar.transform, player, true)
	Data.push(player)
	return true, c.name .. " · " .. (form == "GT" and "God Tier" or "Original")
end

local function clearEnemies()
	local doomed = {}
	for enemy in Combat.enemies do if not enemy.pvp then table.insert(doomed, enemy) end end -- pvp entries are players
	for _, enemy in doomed do
		enemy.alive = false
		if enemy.model and enemy.model.Parent then enemy.model:Destroy() end
		Combat.enemies[enemy] = nil
	end
end

local function spawnDummies(player)
	local root = rootOf(player)
	if not root then return false, "Your character is not ready." end
	for i = 1, 8 do
		local x = (i - 4.5) * 4
		Enemies.spawn("imp", root.CFrame * CFrame.new(x, 0, -18), "admin", {
			dummy = true,
			hpScale = 5,
			grist = Content.grist[2],
		})
	end
	return true, "Spawned 8 practice imps."
end

local function spawnBoss(player, id)
	local root = rootOf(player)
	if not root then return false, "Your character is not ready." end
	id = id == "jacknoir" and "jacknoir" or "blackking"
	Enemies.spawn(id, root.CFrame * CFrame.new(0, 0, -28), "admin", {
		quiet = true,
		hpScale = 2,
	})
	return true, "Spawned " .. id .. "."
end

local function playVictory(player)
	local _, hum, char = rootOf(player)
	if not hum then return false, "Your character is not ready." end
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	for _, track in animator:GetPlayingAnimationTracks() do
		if track.Name == "Codex_ComicVictory" then track:Stop(0.1) end
	end
	local anim = char:FindFirstChild("Codex_ComicVictory_Animation") or Instance.new("Animation")
	anim.Name = "Codex_ComicVictory_Animation"
	anim.AnimationId = "rbxassetid://107379796892986"
	anim.Parent = char
	local track = animator:LoadAnimation(anim)
	track.Name = "Codex_ComicVictory"
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = false
	track:Play(0.1, 1, 1)
	return true, "Playing Comic Victory."
end

local function cast(player, slot)
	local root, hum, char = rootOf(player)
	if not root then return false, "Your character is not ready." end
	slot = tonumber(slot)
	if slot ~= 1 and slot ~= 2 and slot ~= 3 then return false, "Use ability slots 1, 2, or 3." end
	local st = Combat.state(player)
	st.aspect = 100
	Net.State:FireClient(player, "aspect", 100)
	Combat.cast(player, st, char, root, root.CFrame.LookVector, slot)
	return true, "Cast ability " .. slot .. " with a full Aspect Vial."
end

local function resetCharacter(player)
	Combat.reset(player)
	player:LoadCharacter()
	return true, "Character reset."
end

local function runCommand(player, cmd, payload)
	if cmd == "grantEverything" then return grantEverything(player) end
	if cmd == "select" then return selectCharacter(player, payload and payload.id, payload and payload.form) end
	if cmd == "cast" then return cast(player, payload and payload.slot) end
	if cmd == "playVictory" then return playVictory(player) end
	if cmd == "spawnDummies" then return spawnDummies(player) end
	if cmd == "spawnBlackKing" then return spawnBoss(player, "blackking") end
	if cmd == "spawnJackNoir" then return spawnBoss(player, "jacknoir") end
	if cmd == "clearEnemies" then clearEnemies() return true, "Cleared all enemies." end
	if cmd == "heal" then
		local _, hum = rootOf(player)
		if not hum then return false, "Your character is not ready." end
		hum.Health = hum.MaxHealth
		return true, "Fully healed."
	end
	if cmd == "maxAspect" then
		local st = Combat.state(player)
		st.aspect = 100
		Net.State:FireClient(player, "aspect", 100)
		return true, "Aspect Vial filled."
	end
	if cmd == "speed" then
		local _, hum = rootOf(player)
		if not hum then return false, "Your character is not ready." end
		local on = not player:GetAttribute("CodexAdminSpeed")
		player:SetAttribute("CodexAdminSpeed", on)
		hum.WalkSpeed = on and 60 or Data.speed(player)
		return true, on and "Test speed enabled." or "Normal speed restored."
	end
	if cmd == "reset" then return resetCharacter(player) end
	return false, "Unknown admin command."
end

local function setupPlayer(player)
	player:SetAttribute("CodexAdmin", isAdmin(player))
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do setupPlayer(player) end

remote.OnServerEvent:Connect(function(player, cmd, payload)
	if not isAdmin(player) then return end
	local ok, message = runCommand(player, cmd, payload)
	status(player, message, ok and "9FD8FF" or "FF6B6B")
end)

return true