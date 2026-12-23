--[[ Parties: up to four people who want the same thing. Whoever starts one leads it. When the leader steps on a gate the others are asked along, and it puts
them on it (Pvp.join); in a strife between teams two of a party are on one side (Pvp). People who came in through Roblox's own Party are in one here at once.
Player attributes carry it to the clients: Party (its number) and PartyLead. Also what the owner of a private server can do with it. ]]

local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local K = require(Shared.Social)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)
local Social = require(script.Parent.Social)

local Party = {}
local groups, nextId = {}, 0 -- id -> { players, the leader first }
local asks = setmetatable({}, { __mode = "k" }) -- player -> { [who asked] = until when }
local ASK = 60
local function of(pl) return groups[pl:GetAttribute("Party") or 0] end
local function tell(list, text, color, but) for _, o in list do if o ~= but then Data.toast(o, text, color or "9FD8FF") end end end
local function mark(id)
	local g = groups[id]
	if g and #g < 2 then groups[id] = nil end
	for i, o in g or {} do
		local still = groups[id] ~= nil
		o:SetAttribute("Party", still and id or nil)
		o:SetAttribute("PartyLead", still and i == 1 or nil)
	end
end
local function add(lead, pl)
	local id = lead:GetAttribute("Party")
	if not groups[id or 0] then nextId += 1 id = nextId groups[id] = { lead } end
	table.insert(groups[id], pl)
	mark(id)
end
function Party.leave(pl, how)
	local id = pl:GetAttribute("Party")
	local g = groups[id or 0]
	if not g then return false, "You aren't in a party." end
	table.remove(g, table.find(g, pl))
	pl:SetAttribute("Party", nil)
	pl:SetAttribute("PartyLead", nil)
	tell(g, pl.DisplayName:upper() .. (how or " LEFT THE PARTY"))
	mark(id)
	return true
end
function Party.invite(pl, uid)
	local o, g = Social.who(uid), of(pl)
	if not o or o == pl then return false, "They aren't here." end
	if g and table.find(g, o) then return false, "They're in it already." end
	if g and #g >= K.PARTY then return false, "Four is a party. Five is a mob." end
	local mine = asks[o] or {}
	asks[o] = mine
	if (mine[pl] or 0) > os.clock() then return false, "Asked. Give them a minute." end
	mine[pl] = os.clock() + ASK
	Net.FX:FireClient(o, "partyask", { id = pl.UserId, name = pl.DisplayName, dur = ASK })
	return true, "Asked " .. o.DisplayName .. "."
end
function Party.accept(pl, uid)
	local o = Social.who(uid)
	local mine = asks[pl]
	if not o or not mine or (mine[o] or 0) < os.clock() then return false, "That invitation has run out." end
	mine[o] = nil
	local g = of(o)
	if g and (#g >= K.PARTY or table.find(g, pl)) then return false, "It's full." end
	if of(pl) then Party.leave(pl) end
	add(o, pl)
	tell(of(o), pl.DisplayName:upper() .. " JOINED THE PARTY", "A6FF45")
	return true, "You're in."
end
function Party.kick(pl, uid)
	local g, o = of(pl), Social.who(uid)
	if not g or g[1] ~= pl or not o or o == pl or not table.find(g, o) then return false, "That's for the leader." end
	Party.leave(o, " IS OUT OF THE PARTY")
	Data.toast(o, "YOU ARE OUT OF THE PARTY", "FF5A5A")
	return true
end
function Party.go(pl) -- to wherever the leader is standing
	local g = of(pl)
	if not g or g[1] == pl then return false, "You aren't following anybody." end
	return Pvp.join(pl, g[1])
end
function Party.same(a, b) local g = of(a) return g ~= nil and table.find(g, b) ~= nil end
Pvp.together = Party.same

------------------------------------------------------------------ a private server: whoever owns it can call everybody together, and keep intruders out of the sessions
local quiet = false
function Runs.quiet() return quiet end
function Party.quiet() -- on or off. Also an owner's to say (server/OwnerActs)
	quiet = not quiet
	workspace:SetAttribute("Quiet", quiet or nil)
	tell(Players:GetPlayers(), quiet and "NOBODY WILL DROP IN ON A SESSION HERE" or "ANYBODY MIGHT DROP IN ON A SESSION AGAIN", "FFC94D")
	return quiet
end
function Party.host(pl)
	if game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0 then return pl.UserId == game.PrivateServerOwnerId end
	return RunService:IsStudio() and workspace:GetAttribute("TestHost") == pl.UserId
end
function Party.hosted(pl, what)
	if not Party.host(pl) then return false, "Only on a private server of your own." end
	if what == "call" then
		local root, n = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"), 0
		if not root or Runs.get(pl) or Pvp.inMatch(pl) then return false, "Finish this one first." end
		Pvp.fetch(pl)
		Place(pl.Character, CFrame.new(Content.LOBBY_SPAWN))
		for _, o in Players:GetPlayers() do
			if o == pl or not o.Character or Runs.get(o) or not Pvp.free(o) then continue end
			n += 1
			Pvp.fetch(o)
			Place(o.Character, CFrame.new(Content.LOBBY_SPAWN + Vector3.new(math.sin(n * 0.9) * 7, 0, math.cos(n * 0.9) * 7)))
			Data.toast(o, pl.DisplayName:upper() .. " CALLED EVERYBODY TOGETHER", "FFC94D")
		end
		return true, n == 0 and "Nobody is free just now." or n .. (n == 1 and " person" or " people") .. " called."
	elseif what == "quiet" then
		Party.quiet()
		return true
	end
	return false, "Unknown."
end

function Party.ask(pl, what, uid)
	if what == "invite" then return Party.invite(pl, uid)
	elseif what == "accept" then return Party.accept(pl, uid)
	elseif what == "leave" then return Party.leave(pl)
	elseif what == "kick" then return Party.kick(pl, uid)
	elseif what == "go" then return Party.go(pl)
	elseif what == "call" or what == "quiet" then return Party.hosted(pl, what) end
	return false, "Unknown."
end

function Party.build()
	Players.PlayerRemoving:Connect(function(pl) if of(pl) then Party.leave(pl) end end)
	local function came(pl)
		pl:SetAttribute("Host", Party.host(pl) or nil)
		local id = pl.PartyId
		if id == "" then return end
		for _, o in SocialService:GetPlayersByPartyId(id) do -- the first of them to have arrived leads
			local g = of(o)
			if o ~= pl and not of(pl) and (not g or #g < K.PARTY) then add(g and g[1] or o, pl) end
		end
	end
	Players.PlayerAdded:Connect(came)
	for _, pl in Players:GetPlayers() do came(pl) end
	task.spawn(function() -- the leader has stepped on a gate, or picked something else to do there
		local told = setmetatable({}, { __mode = "k" })
		while true do
			task.wait(1)
			for _, g in groups do
				local lead = g[1]
				local gate, mode = Pvp.gateOf(lead)
				local now = gate and gate .. mode
				if now == told[lead] then continue end
				told[lead] = now
				for i = 2, #g do
					if now and Pvp.gateOf(g[i]) ~= gate then Net.FX:FireClient(g[i], "partygate", { name = lead.DisplayName, gate = gate, mode = mode })
					else Net.FX:FireClient(g[i], "partygate", {}) end
				end
			end
		end
	end)
end

return Party
