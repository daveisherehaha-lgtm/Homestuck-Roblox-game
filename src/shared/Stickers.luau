--[[ STICKERS. The artists draw them; nothing in this file or in the game does. K.LIST is empty until the first one is in, and the game says so wherever it
would show them. How to put one in is in STICKERS.md, and it is one line here:

	{ id = "ghost", name = "OH NO", image = 0, set = "faces", rare = "common", text = "When it all goes wrong.", from = { stat = "wins", n = 5 } },

	id      short, a to z and digits, never changed afterwards: saves keep it          image   the number of the picture, uploaded to the group
	set     which of K.SETS it is filed under                                          rare    which of K.RARE: a colour and a word. It does nothing else
	from    how somebody comes by it (K.HOW below). Without one it is given by hand: an event, the admin panel (server/Stickers.give)
	hidden  true: not in the window until it's theirs, for secrets                     over    the holiday key it can be had in, for an event's own

A sticker never does anything in a fight. A save keeps `Stickers` (id -> when), `Quick` (the four to hand) and `Face.stickers` (up to six on the profile). ]]

local RunService = game:GetService("RunService")
local Characters = require(script.Parent.Characters)
local Progress = require(script.Parent.Progress)
local Mastery = require(script.Parent.Mastery)
local Social = require(script.Parent.Social)

local K = {}

K.SETS = { -- in the order they stand in the window. One with nothing in it isn't shown
	{ id = "faces", name = "FACES" },
	{ id = "kids", name = "KIDS" },
	{ id = "trolls", name = "TROLLS" },
	{ id = "guardians", name = "GUARDIANS" },
	{ id = "foes", name = "FOES" },
	{ id = "things", name = "THINGS" },
	{ id = "events", name = "EVENTS" },
}
K.RARE = {
	common = { name = "COMMON", color = "C9C4D8", at = 1 },
	uncommon = { name = "UNCOMMON", color = "4AC925", at = 2 },
	rare = { name = "RARE", color = "3FD2E8", at = 3 },
	mythic = { name = "ONE OF A KIND", color = "F2C84B", at = 4 },
}
K.QUICK = 4 -- to hand in a session: one each for 1 to 4, and for the four ways of a d-pad
K.SPOTS = 6 -- round the picture on a profile
K.WAIT, K.BOSS_WAIT = 3, 8 -- seconds between two of somebody's, and while a boss is up
K.HEAR = 220 -- studs: nobody further off is told
K.SHOW = 2.6 -- seconds one stays up

K.LIST = {
}

--[[ The ways to come by one. Each looks at the save alone: { have, need, what it says }. Several in one `from` have to be true together. ]]
K.HOW = {
	start = function() return 1, 1, "Everybody has it." end, -- start = true
	stat = function(p, v, from) return Progress.stat(p, v), from.n or 1, from.say or "Keep playing." end, -- stat = "wins", n = 5, say = "Win 5 sessions."
	badge = function(p, v) return Social.wears(p, v) and 1 or 0, 1, "Comes with the badge " .. Social.badge[v].name .. "." end,
	mastery = function(p, v, from) -- mastery = "john", level = 5. Or mastery = "any": the best of them
		if v ~= "any" then return Mastery.level(p, v), from.level or 1, "Level " .. (from.level or 1) .. " of " .. Characters.list[v].name .. "'s mastery." end
		local best = 0
		for _, id in Characters.order do best = math.max(best, Mastery.level(p, id)) end
		return best, from.level or 1, "Level " .. (from.level or 1) .. " of anybody's mastery."
	end,
	boss = function(p, v, from) return ((p.Discoveries or {})[v] or {}).beaten or 0, from.times or 1, from.say or "Beat them." end, -- boss = "blackking": any foe in shared/Content
	room = function(p, v) return p.Bots and p.Bots.best or 0, v, "Clear room " .. v .. " in PvBots." end,
	floor = function(p, v, from) return (p.Clears or {})[v] or 0, from.times or 1, from.say or "Clear that floor." end, -- floor = "lowas"
	memory = function(p, v) return (p.Memories or {})[v] and 1 or 0, 1, "Something in the Dream Bubbles." end,
	secret = function(p, v) return (p.White or {})[v] and 1 or 0, 1, "A secret." end,
	quest = function(p, v) return ((p.Adventure or {})[v] or {}).quest == "done" and 1 or 0, 1, "Somebody in a Land needs a hand." end, -- quest = "lolar"
	god = function(p, v) return p.Owned[v .. "_GT"] and 1 or 0, 1, "Reach God Tier as " .. Characters.list[v].name .. "." end,
}

------------------------------------------------------------------ reading them
if RunService:IsStudio() and script.Parent:FindFirstChild("StickersTest") then -- blank cards to test with. Only the test copies have that file (tools/solo.ps1)
	for _, d in require(script.Parent.StickersTest) do table.insert(K.LIST, d) end
end
K.list = {}
for i, d in K.LIST do
	assert(type(d.id) == "string" and d.id:match("^[%l%d]+$"), "a sticker's id is a to z and digits: " .. tostring(d.id))
	assert(not K.list[d.id], "two stickers called " .. d.id)
	assert(K.RARE[d.rare], d.id .. ": no such rarity")
	assert(type(d.name) == "string" and type(d.image) == "number" and type(d.text) == "string", d.id .. " wants a name, a text and the number of its image")
	local filed = false
	for _, s in K.SETS do filed = filed or s.id == d.set end
	assert(filed, d.id .. ": no such set")
	local known = d.from == nil
	for how in d.from or {} do known = known or K.HOW[how] ~= nil end
	assert(known, d.id .. ": nobody could ever get it that way")
	d.at = i
	K.list[d.id] = d
end
function K.live() return #K.LIST > 0 end -- false until the artists have put the first one in

function K.has(p, id) return K.list[id] ~= nil and p.Stickers ~= nil and p.Stickers[id] ~= nil end
function K.count(p) local n = 0 for _, d in K.LIST do if K.has(p, d.id) then n += 1 end end return n end
function K.toward(p, d) -- have, need and the words; nil for one that is only ever given
	if not d.from then return nil end
	local have, need, say = 0, 0, {}
	for how, v in d.from do
		local f = K.HOW[how]
		if not f then continue end
		local h, n, s = f(p, v, d.from)
		have, need = have + math.min(h, n), need + n
		table.insert(say, s)
	end
	return have, need, table.concat(say, " ")
end
function K.earned(p, d) -- and not in a holiday that's over
	if d.over and Social.holidayKey() ~= d.over then return false end
	local have, need = K.toward(p, d)
	return have ~= nil and have >= need
end
function K.quick(p) -- the four to hand, with only what is theirs
	local out = {}
	for _, id in p.Quick or {} do if #out < K.QUICK and K.has(p, id) and not table.find(out, id) then table.insert(out, id) end end
	return out
end
function K.shown(p) -- on their profile: { [the place, as a word] = id }. As words, for a list with holes in it doesn't survive being saved
	local out = {}
	for i = 1, K.SPOTS do
		local id = p.Face and p.Face.stickers and p.Face.stickers[tostring(i)]
		if id and K.has(p, id) then out[tostring(i)] = id end
	end
	return out
end
Progress.extra.stickers = K.count

do -- self-check: the rules, on a sticker that is never in the list
	local p = { Owned = {}, Stats = {}, Clears = { battlefield = 3 }, Discoveries = { imp = { beaten = 2 } }, Bots = { best = 7 }, Mastery = {} }
	assert(select(1, K.toward(p, { from = { stat = "wins", n = 5 } })) == 3 and not K.earned(p, { from = { stat = "wins", n = 5 } }), "3 of 5")
	assert(K.earned(p, { from = { boss = "imp", times = 2 } }) and K.earned(p, { from = { room = 7 } }) and not K.earned(p, { from = { room = 8 } }), "a boss, a room")
	assert(not K.earned(p, { from = { room = 7, boss = "ogre" } }), "both, not either")
	assert(not K.earned(p, {}) and K.earned(p, { from = { start = true } }), "given, or everybody's")
	assert(#K.quick({ Quick = { "nobody", "nothing" } }) == 0 and next(K.shown({ Face = { stickers = { ["1"] = "nothing" } } })) == nil, "what isn't a sticker isn't worn")
end

return K
