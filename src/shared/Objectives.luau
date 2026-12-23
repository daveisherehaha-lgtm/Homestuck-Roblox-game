--[[ What there is to do next, in one place: the first steps a new player is shown, the main objective, what people in the Lands have asked for, what whoever
you are playing could still prove, and the goals of the week, the day and a lifetime. Nothing is counted here: every line reads what the save already keeps.
profile.Guide = { n = { [part] = times }, off = true once put away, paid = true once the first steps have paid }; profile.Pin = the key of the pinned line.
An entry: { key, group, text, note, have, need, pays, done = can be collected, kind + id = what to claim }. Shown by client/ProgressUI; server/Guide counts. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)
local Research = require(Shared.Research)
local Social = require(Shared.Social)
local Mastery = require(Shared.Mastery)

local O = {}

------------------------------------------------------------------ the first steps. They may be done in any order; the first one that isn't finished is the one on the screen
O.PAY = 150
-- a part: { id, how many, what it says, key = the action whose key is shown (shared/Prefs) }. has: read from the save instead of counted
local function part(id, n, text, key, has) return { id = id, n = n, text = text, key = key, has = has } end
O.guide = {
	{ title = "BE SOMEBODY", text = "You start out as John. Rose, Dave and Jade are yours as well, and there are more to earn.", parts = { part("characters", 1, "Look at the characters") }, open = "characters", button = "CHARACTERS" },
	{ title = "HIT SOMETHING", text = "Any target will do, and so will thin air. The imps up in ROOFTOP TRAINING never hit back.", parts = { part("light", 3, "Attack", "light"), part("heavy", 1, "Heavy attack", "heavy") } },
	{ title = "DON'T GET HIT", text = "Dodge to be somewhere else, or hold block when there is nowhere to go.", parts = { part("dodge", 1, "Dodge", "dodge"), part("block", 1, "Block", "block") } },
	{ title = "USE THEIR POWERS", text = "An ability has to recharge before it works again. The ultimate waits for a full Aspect Vial, and hitting things fills it.", parts = { part("ability", 2, "Use an ability", "ability1") } },
	{ title = "ENTER A SESSION", text = "Take the SBURB GATE. Boons are free, you pick one of three, and they last until the session ends.",
		parts = { part("boon", 1, "Take a boon", nil, function(p) return p.Stats.boons or 0 end), part("floor", 1, "Clear a floor", nil, function(p) return p.FloorsCleared end) }, open = "gate", button = "SBURB GATE" },
	{ title = "SPEND SOME GRIST", text = "Foes drop it. It pays for characters, and for upgrades that count for everybody you play, for good.",
		parts = { part("upgrade", 1, "Buy an upgrade", nil, function(p) return next(p.Upgrades) and 1 or 0 end) }, open = "upgrades", button = "UPGRADES" },
	{ title = "MEET THE ALCHEMITER", text = "Two cards make a third thing. Look for a thread of light in a session: there is an object under it.", parts = { part("album", 1, "Open the alchemiter") }, open = "album", button = "ALCHEMITER" },
	{ title = "PICK SOMETHING TO DO", text = "GOALS has all of it in one place. Pin a line there and it stays on your screen.", parts = { part("goals", 1, "Open GOALS") }, open = "goals", button = "GOALS" },
}
O.counted = {} -- the parts somebody has to tell us about
for _, s in O.guide do for _, d in s.parts do if not d.has then O.counted[d.id] = d.n end end end

function O.part(p, d) return math.min(d.has and d.has(p) or p.Guide.n[d.id] or 0, d.n) end
function O.step(p) -- the step to show and how many are finished; no step once all of them are
	local at, n = nil, 0
	for _, s in O.guide do
		local whole = true
		for _, d in s.parts do whole = whole and O.part(p, d) >= d.n end
		if whole then n += 1 else at = at or s end
	end
	return at, n
end
function O.guiding(p) return p.Guide ~= nil and not p.Guide.off end

------------------------------------------------------------------ the main objective
local function main(p)
	local wins, king = p.Clears.battlefield or 0, p.KingDefeated == true
	local e = { key = "main", group = "MAIN", have = 0, need = 1 }
	if wins < 1 then e.text, e.note, e.pays = "Win a session", "Through the SBURB GATE, and all the way to the last floor.", "OPENS DEPTH 2"
	elseif not king then e.text, e.note, e.pays = "Beat the Black King", "He is on the last floor, unless Jack Noir got there first.", "SOMEBODY JOINS YOU"
	elseif p.Depth < Progress.MAX_DEPTH then
		e.text, e.note, e.pays = "Win at depth " .. p.Depth, "Choose the depth in the lobby of a session. Deeper is harder, and pays more.", "OPENS DEPTH " .. p.Depth + 1
		e.have, e.need = p.Depth - 1, Progress.MAX_DEPTH - 1
	else
		e.text, e.note = "Complete every character file", "You have been as deep as it goes. What's left is finding out who they all were."
		e.have, e.need = Research.complete(p), #Characters.order
	end
	return e
end

------------------------------------------------------------------ what somebody out there has asked for
local function count(t) local n = 0 for _ in t or {} do n += 1 end return n end
local function land(id, need, ask, text, back)
	return { key = id, need = need, pays = 150, where = Content.floors[id].name, ask = ask, text = text, back = back,
		read = function(p) local s = (p.Adventure or {})[id] or {} return s.quest, count(s.got) end }
end
O.quests = {
	{ key = "lamps", need = 3, pays = 150, where = Content.floors.lowas.name, ask = "The lamplighter is worried about the dark", text = "Relight the far lamps", back = "Tell the lamplighter.",
		read = function(p) local a = p.Adventure or {} return a.quest, count(a.lit) end },
	{ key = "pipe", need = 5, pays = 120, where = Content.floors.lowas.name, ask = "Somebody by the huts is worried in general", text = "Clear the imps off the old pipe", back = "Tell the Worried One.",
		read = function(p) local a = p.Adventure or {} return a.impQuest, a.imps or 0 end },
	land("lolar", 1, "The turtles are listening for a tune", "Play the rain its tune", "Go back to whoever asked."),
	land("lohac", 3, "Something at the exchange has stopped being on time", "Stop the three clocks", "Go back to the exchange."),
	land("lofaf", 5, "The frog keeper's count is wrong", "Find the five frogs", "Go back to the keeper."),
	{ key = "cards", need = 4, where = "All over", ask = "Somebody has been dropping playing cards", text = "Pick up four playing cards", back = "A door in the lobby is expecting you.",
		read = function(p) local c = p.Crew or {} local n = count(c.cards) return c.paid and "done" or n > 0 and "started" or nil, n end },
}
local function world(p, out)
	for _, q in O.quests do
		local state, have = q.read(p)
		if state == "done" then continue end
		local on = state == "started"
		have = on and math.min(have, q.need) or 0
		table.insert(out, { key = "quest:" .. q.key, group = "OUT THERE", text = on and q.text or q.ask, note = on and have >= q.need and q.back or q.where .. ".", have = have, need = q.need,
			pays = q.pays and "+" .. q.pays .. " GRIST" or nil, fresh = not on })
	end
end

------------------------------------------------------------------ whoever you are being
local function own(p, out)
	local id = p.Selected
	local f, group = Research.files[id], "AS " .. Characters.list[id].name:upper()
	if not f then return end
	local file = p.Files[id] or {}
	if not Research.has(p, id, "play") then
		table.insert(out, { key = "own:play", group = group, text = "Clear " .. Research.PLAY .. " floors as them", note = "For their file.", have = math.min(file.play or 0, Research.PLAY), need = Research.PLAY })
	end
	if not Research.has(p, id, "master") then table.insert(out, { key = "own:master", group = group, text = f.master.text, note = "For their file.", have = 0, need = 1 }) end
	for i, c in Mastery.list[id].five do
		if not Mastery.done(p, id, i) then
			table.insert(out, { key = "own:" .. i, group = group, text = c.text, note = "Mastery.", have = Mastery.has(p, id, i), need = Mastery.need(id, i), pays = "+" .. Mastery.CHALLENGE .. " MASTERY" })
			break -- one at a time; the rest are in their file
		end
	end
end

------------------------------------------------------------------ all of it
local function goal(g, group, out)
	table.insert(out, { key = g.kind .. ":" .. g.id, group = group, text = g.text, have = g.have, need = g.need, pays = "+" .. g.reward .. " GRIST", done = g.done, kind = g.kind, id = g.id })
end
function O.list(p) -- what the NOW page shows: main, out there, as them, this week
	local out = { main(p) }
	world(p, out)
	own(p, out)
	for _, g in Social.goals(p) do if not g.claimed then goal(g, g.kind == "week" and "THIS WEEK" or "THE HOLIDAY", out) end end
	return out
end
function O.find(p, key) -- one line by its key, the day's and a lifetime's goals too; nil once it is over
	for _, e in O.list(p) do if e.key == key then return e end end
	local out = {}
	for _, g in Progress.goals(p) do goal(g, g.kind == "daily" and "TODAY" or "LIFETIME", out) end
	for _, e in out do if e.key == key then return e end end
end
function O.next(p) -- the one line that stays on the screen: something to collect, what was pinned, the first win, and then whatever is closest to finished
	local goals = {}
	for _, g in Progress.goals(p) do goal(g, g.kind == "daily" and "TODAY" or "LIFETIME", goals) end
	if goals[1] and goals[1].done then return goals[1] end
	local pin = p.Pin and O.find(p, p.Pin)
	if pin then return pin, true end
	local m = main(p)
	return m.key == "main" and (p.Clears.battlefield or 0) < 1 and m or goals[1] or m
end

do -- self-check
	local p = { Guide = { n = {} }, Kills = 0, FloorsCleared = 0, Clears = {}, Owned = {}, Comps = {}, Files = {}, Cards = {}, Skins = {}, Secrets = {}, Bonds = {}, Memories = {}, Lore = {}, Crew = {}, Selected = "john", Form = "O", Depth = 1, Stats = {}, Upgrades = {}, Miles = {}, Daily = { day = -1, prog = {}, claimed = {} } }
	local s, n = O.step(p)
	assert(s == O.guide[1] and n == 0 and O.guiding(p), "a new save starts at the first step")
	p.Guide.n.characters = 5
	assert(O.step(p) == O.guide[2] and O.part(p, O.guide[1].parts[1]) == 1, "and goes on to the second")
	assert(O.next(p).key == "main" and O.list(p)[1].text == "Win a session", "the first thing to do is to win")
	p.Clears.battlefield, p.KingDefeated = 1, true
	assert(O.list(p)[1].pays == "OPENS DEPTH 2", "then the depths")
	p.Adventure = { quest = "started", lit = { a = true, b = true, c = true }, lofaf = { quest = "done", got = {} } }
	assert(O.find(p, "quest:lamps").have == 3 and not O.find(p, "quest:lofaf") and O.find(p, "quest:lohac").fresh, "quests are read from the save")
	p.Pin = "mile:kills"
	assert(O.next(p).done, "something to collect goes before the pin")
	p.Miles.wins, p.Miles.quests = 1, 1
	assert(select(2, O.next(p)) == true and O.next(p).group == "LIFETIME", "a lifetime goal can be pinned")
	local seen = {}
	for _, e in O.list(p) do assert(not seen[e.key] and e.need > 0 and e.have <= e.need, "bad line: " .. e.key) seen[e.key] = true end
end

return O
