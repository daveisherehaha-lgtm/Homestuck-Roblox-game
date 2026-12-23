--[[ Getting an owner (or somebody they move) anywhere in the game, and back out (shared/OwnerActions lists the places). Nothing here has coordinates of
its own: a place is entered by its own way in, a floor is a private session, and beside somebody is wherever there is ground next to them.

Looking in: somebody in a session, a trial or a page can't simply be joined, so an owner goes as a visitor (player attribute `Visit`, the user id of
who they are with). They have no Run and no Zone, so no foe looks at them; Combat neither hurts them nor lets them hit; and they follow along to the
next floor until whoever it is goes home. Spectating is only the camera (attribute `Eye`, client/Spectate). ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Acts = require(Shared.OwnerActions)
local Study = require(Shared.Hangout)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local Combat = require(script.Parent.Combat)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)
local Dreams = require(script.Parent.Dreams)
local Adventure = require(script.Parent.Adventure)
local Rooms = require(script.Parent.Rooms)
local Story = require(script.Parent.Story)
local Training = require(script.Parent.Training)
local Gallery = require(script.Parent.Gallery)
local Archive = require(script.Parent.Archive)
local Denizens = require(script.Parent.Denizens)

local Places = {}
local V, CF = Vector3.new, CFrame.new
local prompts -- the lobby's, by name (server/World.buildLobby)

------------------------------------------------------------------ where somebody is
-- kind: lobby, strife, session, visit, or the kind of a place; id: the place's, if anybody can walk in; text: for people
function Places.at(pl)
	local function a(name) return pl:GetAttribute(name) end
	local function place(id, text) return { kind = Acts.place[id].kind, id = id, text = text or Acts.place[id].name } end
	local zone, floor = a("Zone") or "", a("Floor")
	if a("Match") then
		local m = Pvp.matches[a("Match")]
		return { kind = "strife", text = "Strife" .. (m and " · " .. m.def.name or "") }
	end
	local run = Runs.get(pl)
	if run then
		return { kind = "session", run = run, text = (run.test and (run.test.look and "Private visit" or "Test session") or run.bots and "PvBots · room " .. run.bots.room or "Session · floor " .. run.floorIdx .. " of " .. #run.floors) .. " · " .. Content.floors[run.fid].name }
	end
	if a("Visit") then
		local o = Players:GetPlayerByUserId(a("Visit"))
		return { kind = "visit", text = "Looking in on " .. (o and o.DisplayName or "somebody") }
	end
	if a("Archive") then return zone:sub(1, 5) == "page_" and { kind = "page", text = "On an ancestor's page" } or place("archive") end
	if zone:sub(1, 7) == "ascent_" then return { kind = "trial", text = "God Tier trial" } end
	if zone:sub(1, 5) == "felt_" then return { kind = "table", text = "At Snowman's table" } end
	if a("Denizen") then return place(a("Denizen")) end
	if a("Gallery") then return place("trophies") end
	if a("Hideout") then return place("backroom") end
	if a("Room") and Acts.place[a("Room") .. "-room"] then return place(a("Room") .. "-room") end
	if floor and Acts.place[floor] then return place(floor) end
	return place("lobby")
end
local OPEN = { lobby = true, spot = true, land = true, room = true, dreams = true, rooftop = true, gallery = true, archive = true } -- anybody may be brought here
function Places.open(at) return OPEN[at.kind] == true end

------------------------------------------------------------------ a spot to stand on
local function people() -- whoever is standing about is neither ground nor in the way
	local out = { Combat.enemyFolder }
	for _, pl in Players:GetPlayers() do table.insert(out, pl.Character) end
	return out
end
function Places.stand(at) -- the nearest spot beside `at` with ground under it, room over it and nothing between, or nil
	local ray, box = RaycastParams.new(), OverlapParams.new()
	ray.FilterDescendantsInstances, ray.RespectCanCollide = people(), true
	box.FilterDescendantsInstances, box.RespectCanCollide = ray.FilterDescendantsInstances, true
	for _, r in { 5, 7, 3.5, 10 } do
		for i = 0, 7 do
			local out = V(math.cos(i * math.pi / 4) * r, 0, math.sin(i * math.pi / 4) * r)
			local up = at + V(0, 1.5, 0)
			if workspace:Raycast(up, out, ray) then continue end
			local hit = workspace:Raycast(up + out, V(0, -14, 0), ray)
			if not hit or hit.Normal.Y < 0.7 then continue end
			local spot = hit.Position + V(0, 3.4, 0)
			if #workspace:GetPartBoundsInBox(CF(spot + V(0, 0.4, 0)), V(2.4, 4.6, 2.4), box) == 0 then return spot end
		end
	end
	return nil
end
local function put(pl, spot, face)
	Place(pl.Character, face and (V(face.X, spot.Y, face.Z) - spot).Magnitude > 0.5 and CFrame.lookAt(spot, V(face.X, spot.Y, face.Z)) or CF(spot))
end

------------------------------------------------------------------ looking in, and watching
local with = {} -- visitor -> { o = who they are with, key = which floor of theirs }
local function keyOf(o) return table.concat({ tostring(o:GetAttribute("Run")), tostring(o:GetAttribute("Zone")), tostring(o:GetAttribute("Floor")), tostring(o:GetAttribute("Safe")) }, "|") end
local function unvisit(pl)
	if not with[pl] then return end
	with[pl] = nil
	for _, k in { "Visit", "Floor", "Safe" } do pl:SetAttribute(k, nil) end
end
local function unwatch(pl)
	if not pl:GetAttribute("Eye") then return end
	pl:SetAttribute("Eye", nil)
	pl.ReplicationFocus = nil
end
Places.unwatch = unwatch
function Places.watch(pl, o)
	if pl:GetAttribute("Match") or Runs.get(pl) then return false, "Not from the middle of a fight." end
	if not Combat.rootOf(o) then return false, o.DisplayName .. " has no body just now. Try again in a moment." end
	Pvp.unwatch(pl)
	pl:SetAttribute("Eye", o.UserId)
	pl.ReplicationFocus = Combat.rootOf(o)
	return true, "Watching " .. o.DisplayName .. "."
end

------------------------------------------------------------------ in and out
function Places.why(pl) -- nil, or why this player can't be moved now
	if not Combat.rootOf(pl) then return pl.DisplayName .. " has no body just now. Try again in a moment." end
	if pl:GetAttribute("Transforming") then return pl.DisplayName .. " is in the middle of a scene. Try again in a moment." end
	if pl:GetAttribute("Match") then return pl.DisplayName .. " is in a strife. Being taken out of one counts as losing it, so it has to finish first." end
end
function Places.clear(pl) -- out of wherever they are (Places.why first). The next thing puts them somewhere
	unwatch(pl)
	unvisit(pl)
	if Runs.get(pl) then Runs.leave(pl) end
	if pl:GetAttribute("Room") then Rooms.leave(pl) end
	Pvp.seek(pl, nil)
	Pvp.fetch(pl)
end
function Places.lobby(pl)
	Places.clear(pl)
	Place(pl.Character, CF(Content.LOBBY_SPAWN))
end

local GO = {
	lobby = function() end,
	spot = function(pl, key)
		local at = key == "gate" and Content.GATE_PAD + V(0, 3, 12) or key == "study" and Study.STUDY + V(0, 3, 0) or key == "court" and Content.COURT + V(0, 3, 8)
			or prompts and prompts[key] and prompts[key].Parent:IsA("BasePart") and prompts[key].Parent.Position
		local spot = at and Places.stand(at)
		if not spot then return false end
		put(pl, spot, at)
	end,
	land = function(pl, key) Adventure.go(pl, key) end,
	room = function(pl, key) Adventure.go(pl, key) Rooms.enter(pl, key) end,
	dreams = function(pl) Dreams.enter(pl) end,
	rooftop = function(pl) Training.enter(pl) end,
	gallery = function(pl) Gallery.enter(pl) end,
	archive = function(pl) return Archive.enter(pl) end,
	denizen = function(pl, key)
		if key == "typheus" then Adventure.go(pl, "lowas") else Gallery.enter(pl) end -- where his door is, so that the way out leads back there
		Denizens.enter(pl, key, true)
	end,
	backroom = function(pl) Story.knock(pl, true) end,
}
function Places.enter(pl, id) -- any place but a session floor. False if they aren't there afterwards: then they are in the lobby
	local p = Acts.place[id]
	Places.lobby(pl)
	local ok = GO[p.kind](pl, p.key)
	local at = Places.at(pl)
	if ok == false or p.kind ~= "spot" and at.id ~= id then
		Places.lobby(pl)
		return false, p.name .. " can't be reached just now. You're in the lobby."
	end
	return true, p.name .. "."
end

function Places.beside(pl, o) -- next to somebody, as whoever anybody would be there, or as a visitor
	local root = Combat.rootOf(o)
	if not root then return false, o.DisplayName .. " has no body just now. Try again in a moment." end
	local at = Places.at(o)
	if at.kind == "strife" then return Places.watch(pl, o) end
	if at.kind == "visit" then return false, o.DisplayName .. " is only looking in on somebody themself." end
	local spot = Places.stand(root.Position)
	if not spot then return false, "There's no ground beside " .. o.DisplayName .. " just now. Try again in a moment." end
	if Places.open(at) then
		local here = Places.at(pl)
		if here.id ~= at.id or here.kind == "visit" then
			local ok, why = Places.enter(pl, at.id)
			if not ok then return false, why end
		end
	else
		Places.lobby(pl)
		with[pl] = { o = o, key = keyOf(o) }
		pl:SetAttribute("Visit", o.UserId)
		pl:SetAttribute("Floor", o:GetAttribute("Floor"))
		pl:SetAttribute("Safe", spot) -- where falling or respawning puts them (Main, client/Main)
	end
	put(pl, spot, root.Position)
	return true, "Beside " .. o.DisplayName .. "."
end
function Places.map(pl, o) -- the start of where somebody is
	local at = Places.at(o)
	if at.id then return Places.enter(pl, at.id) end
	local run = at.run
	if not run or not run.floor then return Places.beside(pl, o) end
	local ok, why = Places.beside(pl, o)
	local spot = ok and Places.stand(run.floor.spawn.Position)
	if not spot then return ok, why end
	pl:SetAttribute("Safe", spot)
	put(pl, spot, run.origin)
	return true, "The start of " .. Content.floors[run.fid].name .. "."
end

function Places.build(lobby)
	prompts = lobby.prompts
	local fetch = Pvp.fetch
	function Pvp.fetch(pl) unwatch(pl) unvisit(pl) fetch(pl) end -- the gate button and the rest find a visitor in a lobby like anybody
	Players.PlayerRemoving:Connect(function(pl) with[pl] = nil end)
	task.spawn(function() -- once a second: along to the next floor, home when they have gone home, and nobody left watching an empty place
		while true do
			task.wait(1)
			for pl, w in with do
				if not pl.Parent then with[pl] = nil continue end
				local at = w.o.Parent and Places.at(w.o)
				if not at or at.id or at.kind == "strife" then
					Places.lobby(pl)
					Data.toast(pl, w.o.DisplayName:upper() .. " HAS GONE. YOU'RE BACK IN THE LOBBY", "9FD8FF")
				elseif keyOf(w.o) ~= w.key or at.run and at.run.floorIdx ~= w.idx and w.idx then
					task.wait(1) -- the new floor, and whoever is on it, have to be there first
					if with[pl] == w and Combat.rootOf(pl) and w.o.Parent and not Places.beside(pl, w.o) then Places.lobby(pl) end
				end
				if with[pl] and at and at.run then with[pl].idx = at.run.floorIdx end
			end
			for _, pl in Players:GetPlayers() do
				local id = pl:GetAttribute("Eye")
				if not id then continue end
				local o
				for _, q in Players:GetPlayers() do if q.UserId == id then o = q end end
				if not o or pl:GetAttribute("Run") or pl:GetAttribute("Match") then unwatch(pl) else pl.ReplicationFocus = Combat.rootOf(o) or pl.ReplicationFocus end
			end
		end
	end)
end

return Places
