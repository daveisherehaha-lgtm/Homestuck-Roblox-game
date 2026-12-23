--[[ Everything an owner can do, once. The dashboard's buttons, the command line and the server's checks all read this list, so a button and a command can
never mean different things, and nothing gets a button without the server knowing what it takes.

	act(id, section, name, what it takes, what it does, more)
	id       also the command: /goto dave
	takes    { kind, label, opt = true }...  The kinds are in A.kinds. One marked opt may be left out
	more     ask   the server always asks "are you sure" first (some others ask when they would interrupt somebody: server/OwnerActs)
	         test  it happens to you alone, behind the test shield: nothing it pays, unlocks or counts is saved (server/Data.shield)
	         here  the client does it by itself, because nothing but this screen changes (client/OwnerPages)
	         wait  seconds before the same one again
	         hush  not worth a line in the history

What an action does is in server/OwnerActs, under the same id. ]]

local Players = game:GetService("Players")
local Shared = script.Parent
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Events = require(Shared.Events)
local Skins = require(Shared.Skins)
local Ascents = require(Shared.Ascents)
local Ancestors = require(Shared.Ancestors)
local Denizens = require(Shared.Denizens)

local A = { list = {}, by = {}, places = {}, place = {} }

A.sections = { -- in the order they stand down the side. icon: client/OwnerPages
	{ id = "overview", name = "OVERVIEW", icon = "eye", say = "What is going on on this server right now." },
	{ id = "players", name = "PLAYERS", icon = "pawn", say = "Who is here, where they are, and what you can do for them." },
	{ id = "teleports", name = "TELEPORTS", icon = "gate", say = "Every place in the game, one press away." },
	{ id = "server", name = "SERVER", icon = "tower", say = "Announcements, sessions, and what to do before an update." },
	{ id = "events", name = "EVENTS", icon = "star", say = "Try anything that can happen. Only you see it, and none of it is saved." },
	{ id = "tests", name = "TESTING", icon = "flask", say = "Characters, fights and screens, tried on a copy of your save." },
	{ id = "info", name = "GAME INFO", icon = "book", say = "What is in the game, and the numbers worth copying." },
	{ id = "settings", name = "SETTINGS", icon = "gear", say = "Your own arrival, favourites and this window." },
	{ id = "history", name = "HISTORY", icon = "clock", say = "What the owners did on this server, and whether it worked." },
}

------------------------------------------------------------------ places
local function place(id, group, name, kind, key) A.place[id] = { id = id, group = group, name = name, kind = kind, key = key, n = #A.places } table.insert(A.places, A.place[id]) end
-- kind and key are what server/OwnerPlaces finds it by: the place's own way in, a session floor, or something that stands in the lobby
A.groups = { "THE LOBBY", "ON FOOT", "HIDDEN", "THE SKIES", "THE KIDS' LANDS", "THE KIDS' HOMES", "THE TROLLS' HIVES", "THE TROLLS' LANDS" }
place("lobby", "THE LOBBY", "Main lobby", "lobby")
place("gate", "THE LOBBY", "The Sburb gates", "spot", "gate")
place("alchemiter", "THE LOBBY", "Alchemiter", "spot", "characters")
place("wardrobifier", "THE LOBBY", "Wardrobifier", "spot", "wardrobe")
place("questbed", "THE LOBBY", "Quest Bed", "spot", "godtier")
place("terminal", "THE LOBBY", "Trollian terminal", "spot", "trollian")
place("study", "THE LOBBY", "Dad's study", "spot", "study")
place("court", "THE LOBBY", "The court", "spot", "court")
place("lowas", "ON FOOT", "Land of Wind and Shade", "land", "lowas")
place("lolar", "ON FOOT", "Land of Light and Rain", "land", "lolar")
place("lohac", "ON FOOT", "Land of Heat and Clockwork", "land", "lohac")
place("lofaf", "ON FOOT", "Land of Frost and Frogs", "land", "lofaf")
place("dreams", "ON FOOT", "Dream Bubbles", "dreams")
place("rooftop", "ON FOOT", "Rooftop training deck", "rooftop")
place("trophies", "ON FOOT", "Trophy Hall", "gallery")
place("archive", "ON FOOT", "Ancestor Archive", "archive")
for _, land in { "lowas", "lolar", "lohac", "lofaf" } do place(land .. "-room", "HIDDEN", "Under " .. Content.floors[land].name, "room", land) end
for _, id in { "typheus", "yaldabaoth" } do place(id, "HIDDEN", id:sub(1, 1):upper() .. id:sub(2) .. "'s chamber", "denizen", assert(Denizens.list[id]) and id) end
place("backroom", "HIDDEN", "The Midnight Crew's back room", "backroom")

A.floors = {} -- the session floors, by group: a visit is a private one with nobody on it
do
	local groups = { prospit = 4, derse = 4, veil = 4, battlefield = 4, dreambubble = 4, dirkroom = 6, jakeisland = 6 }
	for id in Content.floors do
		groups[id] = groups[id] or Content.HIVES[id] and 7 or Content.TROLL_FLOORS[id] and 8 or (id:sub(-5) == "house" or id:sub(-3) == "apt") and 6 or 5
		table.insert(A.floors, id)
	end
	table.sort(A.floors, function(a, b)
		if groups[a] ~= groups[b] then return groups[a] < groups[b] end
		return Content.floors[a].name < Content.floors[b].name
	end)
	local arenas = { mesa = true, roof = true } -- only ever fought on by two sides: somewhere to look at, not a floor of a session
	for _, id in A.floors do place(A.place[id] and id .. "-floor" or id, A.groups[groups[id]], Content.floors[id].name .. (A.place[id] and " · session floor" or ""), "floor", id) end
	for i = #A.floors, 1, -1 do if arenas[A.floors[i]] then table.remove(A.floors, i) end end
end
table.sort(A.places, function(a, b) -- a group stays together
	if a.group ~= b.group then return table.find(A.groups, a.group) < table.find(A.groups, b.group) end
	return a.n < b.n
end)

------------------------------------------------------------------ what an action can take. choices: { value, name }..., the only ones the server accepts
local function named(ids, name) local out = {} for i, id in ids do out[i] = { id, name(id) } end return out end
local bosses, foes = {}, {}
for id, d in Content.enemies do -- not the ancestors, who need their own page, nor Snowman, who can't be beaten, nor Stitch's doll
	if d.boss and id ~= "snowman" and id ~= "effigy" and (id == "condesce" or not Ancestors.list[id]) then table.insert(bosses, id) end
end
table.sort(bosses, function(a, b) return Content.enemies[a].name < Content.enemies[b].name end)
for i, inv in Content.invasions do foes[i] = inv.id end
local spots = {}
for i, p in A.places do spots[i] = { p.id, p.name } end
local seasons = {}
for id in Skins.seasons do table.insert(seasons, id) end
table.sort(seasons)
A.kinds = {
	place = { "place", spots },
	floor = { "floor", named(A.floors, function(id) return Content.floors[id].name end) },
	foe = { "visitor", named(foes, function(id) for _, inv in Content.invasions do if inv.id == id then return inv.both or Content.enemies[inv.enemy].name end end end) },
	boss = { "boss", named(bosses, function(id) return Content.enemies[id].name end) },
	event = { "event", named(Events.order, function(id) return Events.list[id].name end) },
	twist = { "twist", named(Events.twistOrder, function(id) return Events.twists[id].name end) },
	season = { "holiday", named(seasons, function(id) return Skins.seasons[id].name end) },
	who = { "character", named(Characters.order, function(id) return Characters.list[id].name end) },
	god = { "god tier", named(Ascents.order, function(id) return Characters.list[id].name end) },
	ancestor = { "ancestor", named(Ancestors.order, function(id) return Ancestors.list[id].short end) },
	form = { "form", { { "O", "Original" }, { "GT", "God Tier" } } },
	slot = { "slot", { { 1, "Ability 1" }, { 2, "Ability 2" }, { 3, "Ability 3" }, { "ult", "Ultimate" } } },
	minutes = { "minutes", { { 10, "10 minutes" }, { 30, "30 minutes" }, { 60, "An hour" }, { 240, "4 hours" } } },
	soon = { "minutes", { { 1, "1 minute" }, { 2, "2 minutes" }, { 5, "5 minutes" }, { 10, "10 minutes" }, { 15, "15 minutes" }, { 30, "30 minutes" } } },
	prize = { "reward", { { "rung", "A rung on the Echeladder" }, { "companion", "A companion" }, { "badge", "A badge" }, { "file", "A repaired file" }, { "bond", "A connection" },
		{ "mastery", "A mastery level" }, { "mastered", "Mastered (level 10)" }, { "sticker", "A sticker" }, { "cal", "Lil Cal's scene" } } },
	ending = { "ending", { { "win", "Victory" }, { "lose", "Defeat" } } },
	screen = { "screen", { { "characters", "Characters" }, { "files", "Files" }, { "album", "Album" }, { "companions", "Companions" }, { "upgrades", "Upgrades" }, { "goals", "Goals" }, { "profile", "Profile" },
		{ "trollian", "Trollian" }, { "wardrobe", "Wardrobe" }, { "mastery", "Mastery" }, { "stickers", "Stickers" }, { "bonds", "Connections" }, { "emotes", "Emotes" }, { "settings", "Settings" } } },
	notice = { "notice", { { "toast", "A line at the top" }, { "banner", "An announcement" }, { "arrival", "An owner arriving" }, { "pester", "A Pesterchum message" }, { "order", "A command" } } },
	player = { "player" }, -- a user id. "me" on the command line
	run = { "session" }, -- the id of a session that is going on
	kept = { "user id" }, -- somebody who is being kept out
	text = { "words" },
}
A.TEXT = 140 -- letters in an announcement, a message or a reason
function A.choices(kind) return A.kinds[kind][2] end -- nil: a player, a session or words

-- Is this something the action can take? Returns ok, the value to use. For the server; what the client says about it is only for typing.
function A.check(kind, v)
	if kind == "text" then
		if type(v) ~= "string" or #v > A.TEXT * 4 or not utf8.len(v) or utf8.len(v) > A.TEXT then return false end
		v = v:gsub("[%c<>]", " "):match("^%s*(.-)%s*$")
		return v ~= "", v
	elseif kind == "player" then
		if type(v) ~= "number" or v ~= v then return false end
		for _, pl in Players:GetPlayers() do if pl.UserId == v then return true, pl end end
		return false
	elseif kind == "kept" then return type(v) == "number" and v % 1 == 0, v
	elseif kind == "run" then return type(v) == "string" and #v < 20, v end
	for _, c in A.kinds[kind][2] do if c[1] == v then return true, v end end
	return false
end

------------------------------------------------------------------ the actions
local function act(id, sec, name, takes, say, more)
	local a = { id = id, sec = sec, name = name, takes = takes, say = say }
	for k, v in more or {} do a[k] = v end
	A.by[id] = a
	table.insert(A.list, a)
end
local WHO, ME = { "player", "who" }, { "player", "who", opt = true } -- ME: you, if nobody is named

act("goto", "players", "GO TO THEM", { WHO }, "Puts you beside somebody, wherever they are. In a session you only look in: nothing there can hit you, and you can't hit anything.")
act("map", "players", "GO TO THEIR MAP", { WHO }, "Puts you at the start of the place they are in, not beside them.")
act("bring", "players", "BRING THEM HERE", { WHO }, "Puts somebody beside you. Asks first if that takes them out of a session, and never takes anybody out of a strife.")
act("send", "players", "SEND TO ANOTHER PLAYER", { WHO, { "player", "to whom" } }, "Puts one player beside another, if that is a place anybody can walk into.")
act("lobby", "players", "BACK TO THE LOBBY", { ME }, "Puts you, or somebody else, back in the lobby.")
act("spectate", "players", "SPECTATE", { WHO }, "Your camera follows somebody. You stay where you are.")
act("unspectate", "players", "STOP SPECTATING", {}, "Gives you your own camera back.", { hush = true })
act("heal", "players", "HEAL OR REVIVE", { ME }, "Full health, or back on their feet at once if they are down. Not in a strife.")
act("unstick", "players", "RESET A STUCK CHARACTER", { ME }, "A new body in the same place, for somebody who is frozen or fallen through. Costs no dream self. Not in a strife.")
act("notify", "players", "SEND A MESSAGE", { WHO, { "text", "message" } }, "A message only they see. Roblox filters the words, as it does in chat.", { wait = 2 })
act("kick", "players", "KICK", { WHO, { "text", "reason", opt = true } }, "Off this server. Their progress is saved, and they can come straight back.", { ask = true })
act("keepout", "players", "KEEP OUT FOR A WHILE", { WHO, { "minutes", "how long" }, { "text", "reason", opt = true } }, "Kicked, and not let back into this server until the time is up. Other servers aren't affected.", { ask = true })
act("letin", "players", "LET BACK IN", { { "kept", "who" } }, "Lets somebody back in before their time is up.")

act("visit", "teleports", "TELEPORT", { { "place", "where" } }, "To any place in the game. A session floor opens as a private one with nobody on it, behind the test shield.")

act("announce", "server", "ANNOUNCE", { { "text", "message" } }, "A banner on everybody's screen on this server. Roblox filters the words, as it does in chat.", { ask = true, wait = 6 })
act("maintenance", "server", "WARN OF AN UPDATE", { { "soon", "in how long" } }, "Tells everybody the server is closing for an update, and when. It doesn't close anything itself.", { ask = true, wait = 6 })
act("saveall", "server", "SAVE EVERYBODY NOW", {}, "Saves every player's progress at once, instead of at the next two minutes. For just before an update.", { wait = 30 })
act("gather", "server", "EVERYBODY TO THE LOBBY", {}, "Ends every session and brings everybody back. Strifes are left to finish.", { ask = true, wait = 6 })
act("endsession", "server", "END A SESSION", { { "run", "which" } }, "Everybody in it goes back to the lobby. What they have collected so far is theirs.")
act("quiet", "server", "INTRUDERS ON OR OFF", {}, "Whether Jack Noir, the Crew and the rest may drop in on sessions on this server.")

act("floor", "events", "TEST A FLOOR", { { "floor", "floor" }, { "event", "event", opt = true }, { "twist", "twist", opt = true } }, "A private session on one floor, with the event and the twist you pick.", { test = true })
act("encounter", "events", "RARE ENCOUNTER", { { "foe", "who" } }, "Somebody who hardly ever turns up, now: in your test session, or a new one where they belong.", { test = true })
act("boss", "events", "BOSS FIGHT", { { "boss", "who" } }, "A private session with one boss in it: the entrance, both halves of the fight and the ending.", { test = true })
act("nextfloor", "events", "NEXT FLOOR", {}, "Your test session goes on to its next floor, transition and all.", { test = true })
act("weaken", "events", "WEAKEN THE BOSS", {}, "The boss of your test session drops to 5%, to see how it ends.", { test = true })
act("season", "events", "HOLIDAY", { { "season", "which" } }, "Its goals and its clothes, for you alone, whatever the date is.", { test = true })
act("reward", "events", "REWARD", { { "prize", "which" } }, "Earns you one on the copy of your save, so that you see what a player sees.", { test = true, wait = 1 })

act("endtest", "tests", "END THE TEST", {}, "Your test session closes, the practice enemies go, and you have your own save back exactly as it was.")
act("shield", "tests", "TEST SHIELD UP", {}, "From now on you play on a copy of your save. Nothing counts until you end the test.")
act("play", "tests", "PLAY AS", { { "who", "character" }, { "form", "form", opt = true } }, "Anybody, unlocked or not. One you don't own is only for the length of the test.")
act("ascend", "tests", "GOD TIER ARRIVAL", { { "god", "who" } }, "The whole ascension, uncut, as if they had just earned it.", { test = true })
act("trial", "tests", "GOD TIER TRIAL", { { "god", "who" } }, "Their trial at the Quest Bed, whatever your save says.", { test = true })
act("page", "tests", "ANCESTOR'S PAGE", { { "ancestor", "who" } }, "Into the archive and through an ancestor's page, whatever your save says.", { test = true })
act("ability", "tests", "USE AN ABILITY", { { "slot", "which" } }, "Fills your Aspect Vial and uses it. In the lobby or a test, never in a real session.", { hush = true })
act("aspect", "tests", "FILL THE ASPECT VIAL", {}, "Ready for an ultimate. In the lobby or a test, never in a real session.", { hush = true })
act("speed", "tests", "TEST SPEED", {}, "Runs you at 60, until you press it again. In the lobby or a test, never in a real session.")
act("imps", "tests", "PRACTICE IMPS", {}, "Eight of them that don't fight back and get up again. In the lobby or a test.")
act("clearfoes", "tests", "CLEAR PRACTICE ENEMIES", {}, "Takes the practice enemies away. Never anybody else's.")
act("pose", "tests", "VICTORY POSE", {}, "The comic victory animation.", { hush = true })
act("ending", "tests", "VICTORY OR DEFEAT", { { "ending", "which" } }, "The end of a session: the page, the camera and the results.", { hush = true, wait = 3 })
act("notice", "tests", "NOTIFICATION", { { "notice", "which" } }, "Shows you one of each kind. Nobody else sees it.", { hush = true })
act("grant", "tests", "GRANT EVERYTHING", {}, "Everything there is to have, and rung 50. In a test it goes when the test does; otherwise your save keeps it.")
act("screen", "tests", "OPEN A SCREEN", { { "screen", "which" } }, "Any of the game's windows, from anywhere.", { here = true })
act("showcase", "tests", "SHOWCASE: BRO", {}, "Bro's model on its turntable, on this screen only.", { here = true })

for _, a in A.list do -- self-check: everything has a section and takes something we know how to check
	local ok = false
	for _, s in A.sections do ok = ok or s.id == a.sec end
	assert(ok and #a.say > 0, "no section: " .. a.id)
	for i, t in a.takes do assert(A.kinds[t[1]] and (not a.takes[i + 1] or not t.opt or a.takes[i + 1].opt), "takes: " .. a.id) end
end
assert(A.check("text", "  hi  ") and select(2, A.check("text", " hi ")) == "hi" and not A.check("text", "") and not A.check("text", string.rep("a", 141)) and not A.check("text", {}), "words")
assert(A.check("boss", "blackking") and not A.check("boss", "mindfang") and not A.check("boss", 5) and not A.check("place", "nowhere") and A.check("place", "prospit") and not A.check("player", 0 / 0), "choices")

return A
