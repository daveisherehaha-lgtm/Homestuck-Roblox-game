--[[ What people do together and in front of each other: goals for the week and for the holidays, the count everybody adds to, badges, the card others see
when they look you up, and the boards. Pure data and rules, shared so that the window (client/Trollian) shows what the server (server/Social) enforces.
Nothing here is sold, and nothing here makes anybody stronger: it pays grist, or it is for show. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Progress = require(Shared.Progress)
local Shop = require(script.Parent.Shop)
local Skins = require(Shared.Skins)
local Characters = require(Shared.Characters)
local Mastery = require(Shared.Mastery)

local K = {}
local function count(t) local n = 0 for _ in t or {} do n += 1 end return n end

------------------------------------------------------------------ the week (it turns over on Thursday at midnight, UTC)
function K.week(t) return (t or os.time()) // 604800 end
function K.weekLeft(t) return 604800 - (t or os.time()) % 604800 end -- in seconds

local POOL = {
	{ id = "w_kills", stat = "kills", n = 300, text = "Defeat 300 underlings", reward = 1200 },
	{ id = "w_floors", stat = "floors", n = 20, text = "Clear 20 floors", reward = 1200 },
	{ id = "w_wins", stat = "wins", n = 4, text = "Win 4 sessions", reward = 1500 },
	{ id = "w_together", stat = "together", n = 2, text = "Win 2 sessions with somebody else in them", reward = 1500 },
	{ id = "w_primes", stat = "primes", n = 20, text = "Defeat 20 Primes", reward = 1200 },
	{ id = "w_pvp", stat = "pvp", n = 8, text = "Fight 8 strifes", reward = 1200 },
	{ id = "w_ults", stat = "ults", n = 20, text = "Use 20 ultimates", reward = 1000 },
	{ id = "w_sgrades", stat = "sgrades", n = 1, text = "Earn an S grade", reward = 1500 },
}
function K.weekly(week) -- the same three for everybody
	local rng, pool, out = Random.new(week * 77 + 3), table.clone(POOL), {}
	for i = 1, 3 do out[i] = table.remove(pool, rng:NextInteger(1, #pool)) end
	return out
end

-- Two more while one of the comic's holidays is on (the days are shared/Skins')
K.holidays = {
	halloween = { { id = "h_primes", stat = "primes", n = 13, text = "Defeat 13 Primes", reward = 1000 }, { id = "h_floors", stat = "floors", n = 13, text = "Clear 13 floors", reward = 1000 } },
	perigee = { { id = "h_together", stat = "together", n = 3, text = "Win 3 sessions with somebody else in them", reward = 1500 }, { id = "h_kills", stat = "kills", n = 612, text = "Defeat 612 underlings", reward = 1500 } },
	fourthirteen = { { id = "h_kills", stat = "kills", n = 413, text = "Defeat 413 underlings", reward = 1413 }, { id = "h_wins", stat = "wins", n = 4, text = "Win 4 sessions", reward = 1413 } },
	sixtwelve = { { id = "h_kills", stat = "kills", n = 612, text = "Defeat 612 underlings", reward = 1612 }, { id = "h_pvp", stat = "pvp", n = 6, text = "Fight 6 strifes", reward = 1612 } },
}
-- p: a profile. One with _season on it is a copy the owners are testing a holiday with (server/Owner)
function K.holiday(t, p) if p and p._season then return p._season end for id in K.holidays do if Skins.inSeason(id, t) then return id end end end
function K.holidayKey(t, p) -- one to a year. The one over New Year belongs to the year it began in
	local id = K.holiday(t, p)
	if not id then return nil end
	local d = os.date("!*t", t or os.time())
	return id .. (Skins.seasons[id].from > Skins.seasons[id].to and d.month < 7 and d.year - 1 or d.year), id
end

function K.goals(p) -- the week's and the holiday's, the way Progress.goals gives the day's
	local out = {}
	local function add(kind, list, from)
		for _, g in list do
			local have = from.prog[g.stat] or 0
			table.insert(out, { kind = kind, id = g.id, text = g.text, have = math.min(have, g.n), need = g.n, reward = g.reward, done = have >= g.n, claimed = from.claimed[g.id] == true })
		end
	end
	if p.Week and p.Week.n == K.week() then add("week", K.weekly(p.Week.n), p.Week) end
	local key, id = K.holidayKey(nil, p)
	if key and p.Holiday and p.Holiday.key == key then add("holiday", K.holidays[id], p.Holiday) end
	return out
end

------------------------------------------------------------------ all together: every underling anybody beats, on any server, goes on one count for the week
K.TOGETHER = { share = 25, steps = { 500, 2500, 10000, 50000 }, rewards = { 300, 600, 1200, 2500 } }
function K.togetherStep(total) local n = 0 for i, s in K.TOGETHER.steps do if total >= s then n = i end end return n end
function K.togetherOwed(p, total) -- grist, and the step it is for
	local w = p.Week
	if not w or w.n ~= K.week() or (w.prog.kills or 0) < K.TOGETHER.share then return 0, 0 end
	local owed, to = 0, K.togetherStep(total)
	for i = (w.together or 0) + 1, to do owed += K.TOGETHER.rewards[i] end
	return owed, to
end

------------------------------------------------------------------ badges. `roblox` is the id of the same badge on Roblox, once somebody has made it there
K.badges = {
	{ id = "entered", name = "PLAYER OF SBURB", text = "Clear a floor.", stat = "floors", n = 1, glyph = "◆", color = "4AC925" },
	{ id = "won", name = "THE ULTIMATE REWARD", text = "Win a session.", stat = "wins", n = 1, glyph = "★", color = "F2A400" },
	{ id = "veteran", name = "SESSION AFTER SESSION", text = "Win 20 sessions.", stat = "wins", n = 20, glyph = "★", color = "E00707" },
	{ id = "deep", name = "AS DEEP AS IT GOES", text = "Open depth 8.", stat = "depth", n = 8, glyph = "◎", color = "2B0057" },
	{ id = "thousand", name = "UNDERLING PROBLEM", text = "Defeat 1000 underlings.", stat = "kills", n = 1000, glyph = "♠", color = "626262" },
	{ id = "primes", name = "PRIME CUTS", text = "Defeat 30 Primes.", stat = "primes", n = 30, glyph = "♠", color = "A10000" },
	{ id = "together", name = "BETTER WITH TWO", text = "Win 5 sessions with somebody else in them.", stat = "together", n = 5, glyph = "♣", color = "4AC925" },
	{ id = "sgrade", name = "STRAIGHT S", text = "Earn 5 S grades.", stat = "sgrades", n = 5, glyph = "S", color = "0715CD" },
	{ id = "strife", name = "STRIFE!", text = "Win a strife.", stat = "pvpwins", n = 1, glyph = "♦", color = "BD2438" },
	{ id = "champion", name = "THE BEST THERE IS", text = "Win 50 strifes.", stat = "pvpwins", n = 50, glyph = "♦", color = "F2A400" },
	{ id = "rooms", name = "TWENTY FLIGHTS UP", text = "Clear room 20 in PvBots.", stat = "rooms", n = 20, glyph = "■", color = "F2A400" },
	{ id = "god", name = "HOW IT FEELS TO FLY", text = "Reach God Tier with somebody.", stat = "godtiers", n = 1, glyph = "☁", color = "3FD2E8" },
	{ id = "gods", name = "TEN OUT OF TEN", text = "Reach God Tier with all ten who can.", stat = "godtiers", n = 10, glyph = "☁", color = "F0C83C" },
	{ id = "file", name = "THOROUGH", text = "Complete 5 character files.", stat = "files", n = 5, glyph = "❖", color = "008282" },
	{ id = "files", name = "KNOWS EVERYBODY", text = "Complete all 36 character files.", stat = "files", n = 36, glyph = "❖", color = "77003C" },
	{ id = "bonds", name = "THE SHIPPING WALL", text = "Find out what 15 pairs of people are to each other.", stat = "bonds", n = 15, glyph = "♥", color = "416600" },
	{ id = "secrets", name = "NOBODY TOLD ME", text = "Solve 10 secrets.", stat = "secrets", n = 10, glyph = "◐", color = "6A2AB8" },
	{ id = "mastery", name = "NOBODY DOES IT BETTER", text = "Master a character.", stat = "mastered", n = 1, glyph = "◉", color = "E7C94B" },
	{ id = "masteries", name = "FULL DANCE CARD", text = "Master 10 characters.", stat = "mastered", n = 10, glyph = "◉", color = "FF9A1E" },
	{ id = "everybody", name = "ALL OF THEM, PROPERLY", text = "Master all 36 characters.", stat = "mastered", n = 36, glyph = "◉", color = "13121C" },
	{ id = "album", name = "CAPTCHALOGUED", text = "Have 60 cards in the album.", stat = "album", n = 60, glyph = "◈", color = "FF067C" },
	{ id = "albums", name = "FULL SYLLADEX", text = "Have 200 cards in the album.", stat = "album", n = 200, glyph = "◈", color = "4AC925" },
	{ id = "companions", name = "GOOD COMPANY", text = "Befriend 7 companions.", stat = "companions", n = 7, glyph = "♪", color = "00D5F2" },
	{ id = "skins", name = "DRESSED FOR IT", text = "Have 25 skins.", stat = "skins", n = 25, glyph = "✿", color = "FF6FF2" },
	{ id = "quests", name = "GOOD NEIGHBOUR", text = "Finish 6 quests out in the world.", stat = "quests", n = 6, glyph = "☆", color = "1F9400" },
	{ id = "dreamer", name = "LIGHT SLEEPER", text = "Remember 7 things in the Dream Bubbles.", stat = "memories", n = 7, glyph = "○", color = "8A3AD8" },
	{ id = "chumroll", name = "THE WHOLE CHUMROLL", text = "Have all 36 characters.", stat = "characters", n = 36, glyph = "◆", color = "F2A400" },
}
K.badge = {}
for _, b in K.badges do K.badge[b.id] = b end
function K.wears(p, id) local b = K.badge[id] return b ~= nil and Progress.stat(p, b.stat) >= b.n end
Progress.extra.badges = function(p) local n = 0 for _, b in K.badges do if K.wears(p, b.id) then n += 1 end end return n end

------------------------------------------------------------------ the card people see: a background and up to three badges. Every background but the first comes with a badge
K.PINS = 3
K.backs = {
	{ id = "plain", name = "PESTERCHUM", color = "E7C94B", dark = "B8901E", pattern = "plain" },
	{ id = "sburb", name = "SBURB", color = "4AC925", dark = "2A8A12", pattern = "checks", badge = "entered" },
	{ id = "skaia", name = "SKAIA", color = "8FD8FF", dark = "F4FAFF", pattern = "dots", badge = "won" },
	{ id = "strife", name = "STRIFE", color = "BD2438", dark = "7A0E1C", pattern = "slashes", badge = "strife" },
	{ id = "derse", name = "DERSE", color = "4A1A8A", dark = "2B0057", pattern = "bars", badge = "dreamer" },
	{ id = "prospit", name = "PROSPIT", color = "F0C83C", dark = "C89A1E", pattern = "bars", badge = "quests" },
	{ id = "troll", name = "TROLLIAN", color = "626262", dark = "3A3A42", pattern = "slashes", badge = "bonds" },
	{ id = "furthest", name = "THE FURTHEST RING", color = "13121C", dark = "4A3A7A", pattern = "dots", badge = "secrets" },
	{ id = "green", name = "FELT", color = "1F7A2E", dark = "0E4A1A", pattern = "checks", badge = "rooms" },
	{ id = "god", name = "GOD TIER", color = "FF9A1E", dark = "F2C84B", pattern = "slashes", badge = "god" },
	-- these come with passes, if the owners ever sell any (shared/Shop). Plain patterns: nothing of the comic's is sold
	{ id = "patron", name = "PATRON", color = "F2C84B", dark = "FFE9A0", pattern = "dots", own = "patron" },
	{ id = "polka", name = "POLKA", color = "F06A8A", dark = "FFFFFF", pattern = "dots", own = "backs" },
	{ id = "chequers", name = "CHEQUERS", color = "F4F1E8", dark = "20202A", pattern = "checks", own = "backs" },
	{ id = "racing", name = "RACING STRIPE", color = "1E6FB0", dark = "FFFFFF", pattern = "slashes", own = "backs" },
	{ id = "skyline", name = "SKYLINE", color = "F58A4A", dark = "4A2A5A", pattern = "bars", own = "backs" },
}
for _, who in Characters.order do -- one for each of them, from the ninth level of their mastery (shared/Mastery): their colour, with their sign all over it
	local c = Characters.list[who]
	table.insert(K.backs, { id = Mastery.TITLE .. who, name = c.name:match("^%S+"):upper(), color = c.color, dark = Color3.fromHex(c.color):Lerp(Color3.new(), 0.45):ToHex(), pattern = "sign", mastery = who })
end
K.back = {}
for _, b in K.backs do K.back[b.id] = b end
function K.has(p, id) local b = K.back[id] return b ~= nil and (not b.own or Shop.owns(p, b.own)) and (b.badge == nil or K.wears(p, b.badge)) and (b.mastery == nil or Mastery.owns(p, b.mastery, "back")) end
function K.from(b) return b.own and Shop.item[b.own].name or b.mastery and b.name .. "'S MASTERY" or b.badge and K.badge[b.badge].name or "" end -- what a background comes with
function K.face(p) -- what is on somebody's card now, with only what is still theirs
	local c, pins = p.Face or {}, {}
	for _, id in c.pins or {} do if #pins < K.PINS and K.wears(p, id) then table.insert(pins, id) end end
	local hide, nums = {}, {}
	for _, x in K.SECTIONS do if c.hide and c.hide[x.id] then hide[x.id] = true end end
	for _, id in c.nums or { "wins", "kills", "together" } do if #nums < K.NUMS and K.stat[id] then table.insert(nums, id) end end
	return { back = K.has(p, c.back or "") and c.back or "plain", pins = pins, hide = hide, nums = nums,
		stickers = c.stickers, -- shared/Stickers says which of them are theirs
		fav = c.fav and p.Owned[c.fav .. "_O"] and c.fav or nil } -- nobody picked yet: whoever they are playing
end

------------------------------------------------------------------ the profile (client/Profile): the same card, opened out. What of it other people see is the player's own choice
K.SECTIONS = {
	{ id = "fav", name = "FAVOURITE CHARACTER", note = "Hidden: your own picture." },
	{ id = "skin", name = "THEIR OUTFIT", note = "The skin you have on them." },
	{ id = "title", name = "TITLE", note = "Chosen in FILES and MASTERY." },
	{ id = "badges", name = "BADGES", note = "Pinned, and how many." },
	{ id = "best", name = "HIGHEST FLOOR", note = "Still counts for the boards." },
	{ id = "mastery", name = "MASTERY", note = "And the three you're best at." },
	{ id = "numbers", name = "NUMBERS", note = "Any three you like." },
	{ id = "stickers", name = "STICKERS", note = "Round your favourite." },
}
K.section = {}
for _, x in K.SECTIONS do K.section[x.id] = x end
K.NUMS = 3
--[[ The highest floor. Two ladders: PvBots' rooms, which go on for ever, and the depths of a session. Of each the game keeps the furthest somebody has been
(p.Bots.reached, p.Reach) and the furthest they have finished (p.Bots.best, p.Reach.won), written by server/Runs alone. ]]
function K.reached(p, depth, floor, of, won) -- write down where somebody is, if it is further than ever. Returns true if it was
	local r = p.Reach or K.reach(p)
	local function worth(d, n, w) return d * 100 + (w and 99 or n) end
	if worth(depth, floor, won) <= worth(r.depth, r.floor, r.won) then return false end
	p.Reach = { depth = depth, floor = floor, of = of, won = won or false }
	return true
end
function K.reach(p) -- a save from before it was kept says how deep they may go, and so what they have won
	if p.Reach then return p.Reach end
	local d = p.Depth or 1
	return d > 1 and { depth = d - 1, floor = 4, of = 4, won = true } or { depth = 0, floor = 0, of = 4, won = false }
end
function K.best(p)
	local room, r = p.Bots and p.Bots.best or 0, K.reach(p)
	return { room = room, reached = math.max(room, p.Bots and p.Bots.reached or 0), depth = r.depth, floor = r.floor, of = r.of, won = r.won }
end
do -- self-check
	local p = { Depth = 1, Bots = { best = 3 } }
	assert(K.best(p).reached == 3 and K.best(p).depth == 0, "nothing yet")
	assert(K.reached(p, 1, 2, 4) and not K.reached(p, 1, 1, 4) and K.reached(p, 1, 4, 4) and K.reached(p, 1, 4, 4, true) and not K.reached(p, 1, 4, 4), "further only")
	assert(K.reached(p, 2, 1, 4) and p.Reach.depth == 2 and not p.Reach.won, "deeper counts for more")
	assert(K.reach({ Depth = 4 }).depth == 3 and K.reach({ Depth = 4 }).won, "an older save")
end

------------------------------------------------------------------ the boards. A value only ever goes up; `show` is how it reads
-- What the board by the tip jar shows (client/Shop): Robux spent here, on grist, passes and donations. Not one of Trollian's, and it earns nothing.
K.spent = { id = "spent", name = "TOP SPENDERS", of = function(p) return p.Spent or 0 end, color = "E7C94B" }
K.boards = {
	{ id = "xp", name = "ECHELADDER", unit = "XP", of = function(p) return p.XP end, show = function(v) return "RUNG " .. Content.rung(v) end, color = "4A92F7" },
	{ id = "wins", name = "SESSIONS WON", of = function(p) return Progress.stat(p, "wins") end, color = "4AC925" },
	{ id = "pvp", name = "STRIFES WON", of = function(p) return Progress.stat(p, "pvpwins") end, color = "BD2438" },
	{ id = "rooms", name = "DEEPEST ROOM", of = function(p) return Progress.stat(p, "rooms") end, show = function(v) return "ROOM " .. v end, color = "F2A400" },
	{ id = "finds", name = "THINGS FOUND", of = function(p) -- pages, cards, clothes, secrets and who is what to whom, one point each
		return Progress.stat(p, "album") + Progress.stat(p, "skins") + Progress.stat(p, "secrets") + Progress.stat(p, "bonds") + Progress.stat(p, "files") * 5 end, color = "FF067C" },
	{ id = "week", name = "THIS WEEK", weekly = true, of = function(p) return p.Week and p.Week.n == K.week() and p.Week.prog.kills or 0 end,
		show = function(v) return v .. " BEATEN" end, color = "8A3AD8" },
}
K.TOP = 25

------------------------------------------------------------------ parties
K.PARTY = 4

K.STATS = { -- what a card says about somebody: label, value, id
	{ "SESSIONS WON", function(p) return Progress.stat(p, "wins") end, "wins" },
	{ "WON TOGETHER", function(p) return Progress.stat(p, "together") end, "together" },
	{ "UNDERLINGS", function(p) return p.Kills end, "kills" },
	{ "DEPTH", function(p) return p.Depth end, "depth" },
	{ "STRIFES WON", function(p) return Progress.stat(p, "pvpwins") end, "pvpwins" },
	{ "BEST ROOM", function(p) return Progress.stat(p, "rooms") end, "rooms" },
	{ "CHARACTERS", function(p) return Progress.stat(p, "characters") end, "characters" },
	{ "GOD TIERS", function(p) return Progress.stat(p, "godtiers") end, "godtiers" },
	{ "FILES", function(p) return Progress.stat(p, "files") end, "files" },
	{ "CARDS", function(p) return Progress.stat(p, "album") end, "album" },
	{ "SKINS", function(p) return Progress.stat(p, "skins") end, "skins" },
	{ "HOURS", function(p) return math.floor((p.Stats.minutes or 0) / 6) / 10 end, "hours" },
}
K.stat = {}
for _, s in K.STATS do K.stat[s[3]] = s end

do -- self-check
	local function at(y, m, d) return os.time({ year = y, month = m, day = d, hour = 12 }) end
	assert(K.holidayKey(at(2026, 12, 24)) == "perigee2026" and K.holidayKey(at(2027, 1, 3)) == "perigee2026" and K.holidayKey(at(2027, 4, 13)) == "fourthirteen2027" and K.holidayKey(at(2026, 8, 1)) == nil, "holidays")
	for id in K.holidays do assert(Skins.seasons[id], "no such holiday: " .. id) end
	for id in Skins.seasons do assert(K.holidays[id], "a holiday with nothing to do: " .. id) end
	for _, b in K.backs do assert(not b.badge or K.badge[b.badge], "a background nobody can earn: " .. b.id) end
	assert(count(K.badge) == #K.badges and count(K.back) == #K.backs, "two with one id")
	local w = K.weekly(2900)
	assert(w[1].id ~= w[2].id and w[2].id ~= w[3].id and w[1].id ~= w[3].id, "three different ones")
	local p = { Week = { n = K.week(), prog = { kills = 24 }, claimed = {} } }
	assert(K.togetherOwed(p, 1e9) == 0, "nobody is paid for watching")
	p.Week.prog.kills = 25
	assert(K.togetherOwed(p, 499) == 0 and K.togetherOwed(p, 2500) == 900, "two steps, two payments")
	p.Week.together = 1
	assert(K.togetherOwed(p, 2500) == 600, "a step is paid once")
end

return K
