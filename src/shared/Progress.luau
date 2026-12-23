--[[ Everything there is to work towards: permanent upgrades, session boons, daily and lifetime goals, and depths
(harder sessions that pay more). Pure data and rules, shared so menus show exactly what the server enforces.
Nothing here is sold for Robux, and boon rolls are free. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Research = require(Shared.Research)
local Ancestors = require(Shared.Ancestors)

local P = {}

------------------------------------------------------------------ permanent upgrades (bought with grist)
-- `mod` is what the upgrade or boon adds to; server/Data.mod sums them up. `show` formats the total for menus.
P.upgradeOrder = { "power", "vitality", "focus", "fortune", "vial", "salvage", "stride", "siphon", "insight" }
P.upgrades = {
	power = { name = "Power", mod = "dmg", per = 0.04, max = 10, text = "damage", pct = true },
	vitality = { name = "Vitality", mod = "hp", per = 8, max = 10, text = "max health" },
	focus = { name = "Focus", mod = "cdr", per = 0.03, max = 8, text = "ability recharge", pct = true },
	fortune = { name = "Fortune", mod = "crit", per = 0.02, max = 8, text = "critical chance", pct = true },
	vial = { name = "Deep Vial", mod = "aspect", per = 0.06, max = 8, text = "Aspect gain", pct = true },
	salvage = { name = "Salvage", mod = "grist", per = 0.06, max = 8, text = "session grist", pct = true },
	stride = { name = "Stride", mod = "speed", per = 0.02, max = 5, text = "move speed", pct = true },
	siphon = { name = "Siphon", mod = "siphon", per = 1, max = 5, text = "health per kill" },
	insight = { name = "Insight", mod = "reroll", per = 1, max = 3, text = "to boon rerolls per session", base = 900 },
}
function P.upgradeCost(id, level) -- price of the next level, or nil when it is maxed
	local u = P.upgrades[id]
	if not u or level >= u.max then return nil end
	return math.floor((u.base or 120) * 1.55 ^ level / 10) * 10
end

------------------------------------------------------------------ boons (pick one of three; they last for the session)
P.rarity = { Common = { weight = 60, color = "1E6FB0" }, Rare = { weight = 30, color = "7A2BC8" }, Epic = { weight = 10, color = "F2A400" } }
P.boonOrder = { "edge", "hide", "quick", "eye", "overflow", "feet", "purse", "leech", "arc", "volatile", "cruel", "brace", "afterimage", "quake", "ember", "dawn", "glass" }
P.boons = {
	edge = { name = "Keen Edge", rarity = "Common", mods = { dmg = 0.12 }, text = "+12% damage." },
	hide = { name = "Thick Hide", rarity = "Common", mods = { hp = 25 }, text = "+25 max health." },
	quick = { name = "Quick Study", rarity = "Common", mods = { cdr = 0.1 }, text = "Abilities recharge 10% faster." },
	eye = { name = "Sharp Eye", rarity = "Common", mods = { crit = 0.08 }, text = "+8% critical chance." },
	overflow = { name = "Overflow", rarity = "Common", mods = { aspect = 0.25 }, text = "Your Aspect Vial fills 25% faster." },
	feet = { name = "Light Feet", rarity = "Common", mods = { speed = 0.08 }, text = "+8% move speed." },
	purse = { name = "Heavy Purse", rarity = "Common", mods = { grist = 0.25 }, text = "+25% grist this session." },
	leech = { name = "Leech Thread", rarity = "Rare", mods = { lifesteal = 0.05 }, text = "Heal for 5% of the damage you deal." },
	arc = { name = "Loose Current", rarity = "Rare", mods = { arc = 0.2 }, text = "Hits have a 20% chance to leap to another enemy." },
	volatile = { name = "Volatile", rarity = "Rare", mods = { blast = 1 }, text = "Enemies you defeat explode." },
	cruel = { name = "Cruel Finish", rarity = "Rare", mods = { critMult = 0.5 }, text = "Critical hits deal 50% more." },
	brace = { name = "Braced", rarity = "Rare", mods = { armor = 0.12 }, text = "Take 12% less damage." },
	afterimage = { name = "Afterimage", rarity = "Rare", mods = { afterimage = 1 }, max = 1, text = "Your next hit after a dodge is a critical." },
	quake = { name = "Quake", rarity = "Epic", mods = { quake = 1 }, text = "Heavy attacks send out a shockwave." },
	ember = { name = "Everburn", rarity = "Epic", mods = { ember = 1 }, text = "Your hits set enemies alight." },
	dawn = { name = "Second Dawn", rarity = "Epic", mods = { dawn = 1 }, max = 1, text = "Once per floor, survive a fatal hit at 40% health." },
	glass = { name = "Glass Crown", rarity = "Epic", mods = { dmg = 0.5, hp = -30 }, max = 1, text = "+50% damage, but 30 less max health." },
}
for id, a in Ancestors.list do -- the heirlooms (shared/Ancestors): never rolled, carried in from the start
	P.boons[Ancestors.PREFIX .. id] = { name = a.heirloom.name, rarity = "Epic", mods = a.heirloom.mods, max = 1, text = a.heirloom.text }
end
-- Three different boons, weighted by rarity. `have` = { [id] = count }, so one-time boons are not offered twice.
function P.rollBoons(rng, have)
	local pool = {}
	for _, id in P.boonOrder do
		local b = P.boons[id]
		if not b.max or (have[id] or 0) < b.max then table.insert(pool, id) end
	end
	local out = {}
	while #out < 3 and #pool > 0 do
		local want, pick = rng:NextNumber() * 100, "Common"
		if want < P.rarity.Epic.weight then pick = "Epic" elseif want < P.rarity.Epic.weight + P.rarity.Rare.weight then pick = "Rare" end
		local fit = {}
		for i, id in pool do if P.boons[id].rarity == pick then table.insert(fit, i) end end
		local i = #fit > 0 and fit[rng:NextInteger(1, #fit)] or rng:NextInteger(1, #pool)
		table.insert(out, table.remove(pool, i))
	end
	return out
end

------------------------------------------------------------------ depths: win one to open the next
P.MAX_DEPTH = 8
function P.depth(d) -- enemy health, enemy damage, grist reward, chance that an underling is a Prime
	return { hp = 1 + 0.35 * (d - 1), dmg = 1 + 0.18 * (d - 1), grist = 1 + 0.35 * (d - 1), prime = 0.05 + 0.02 * d }
end

------------------------------------------------------------------ goals
local function count(t, suffix)
	local n = 0
	for k in t do if not suffix or k:sub(-#suffix) == suffix then n += 1 end end
	return n
end
P.extra = {} -- stats counted somewhere that needs this file itself: key -> function(p) (shared/Cards)
function P.stat(p, key) -- lifetime value of a goal's stat
	if P.extra[key] then return P.extra[key](p) end
	if key == "kills" then return p.Kills
	elseif key == "floors" then return p.FloorsCleared
	elseif key == "wins" then return p.Clears.battlefield or 0
	elseif key == "characters" then return count(p.Owned, "_O")
	elseif key == "godtiers" then return count(p.Owned, "_GT")
	elseif key == "companions" then return count(p.Comps)
	elseif key == "depth" then return p.Depth
	elseif key == "memories" then return count(p.Memories or {}) -- server/Dreams
	elseif key == "files" then return Research.complete(p)
	elseif key == "rooms" then return (p.Bots or {}).best or 0 -- shared/Bots: the furthest room cleared
	elseif key == "cards" then return count((p.Crew or {}).cards or {}) -- server/Story
	elseif key == "quests" then -- server/Adventure and server/Story
		local a, c = p.Adventure or {}, p.Crew or {}
		local n = (a.quest == "done" and 1 or 0) + (a.impQuest == "done" and 1 or 0) + (c.paid and 1 or 0)
		for _, land in { "lolar", "lohac", "lofaf" } do if a[land] and a[land].quest == "done" then n += 1 end end -- server/Lands
		return n
	end
	return p.Stats[key] or 0
end

P.dailyPool = {
	{ id = "d_kills", stat = "kills", n = 40, text = "Defeat 40 underlings", reward = 300 },
	{ id = "d_floors", stat = "floors", n = 4, text = "Clear 4 floors", reward = 350 },
	{ id = "d_win", stat = "wins", n = 1, text = "Win a session", reward = 500 },
	{ id = "d_primes", stat = "primes", n = 3, text = "Defeat 3 Primes", reward = 400 },
	{ id = "d_crits", stat = "crits", n = 50, text = "Land 50 critical hits", reward = 300 },
	{ id = "d_boons", stat = "boons", n = 6, text = "Take 6 boons", reward = 300 },
	{ id = "d_ults", stat = "ults", n = 4, text = "Use 4 ultimates", reward = 350 },
	{ id = "d_dmg", stat = "dmg", n = 8000, text = "Deal 8000 damage", reward = 350 },
	{ id = "d_pvp", stat = "pvp", n = 2, text = "Fight 2 strifes", reward = 350 },
}
function P.today() return os.time() // 86400 end
function P.daily(day) -- the same three for everyone, so friends chase them together
	local rng, pool, out = Random.new(day), table.clone(P.dailyPool), {}
	for i = 1, 3 do out[i] = table.remove(pool, rng:NextInteger(1, #pool)) end
	return out
end

P.milestones = {
	{ id = "kills", stat = "kills", text = "Defeat %d underlings", steps = { 50, 250, 1000, 5000 }, rewards = { 200, 600, 1500, 5000 } },
	{ id = "floors", stat = "floors", text = "Clear %d floors", steps = { 5, 25, 100, 300 }, rewards = { 250, 700, 2000, 5000 } },
	{ id = "wins", stat = "wins", text = "Win %d sessions", steps = { 1, 5, 20, 60 }, rewards = { 400, 1000, 3000, 8000 } },
	{ id = "depth", stat = "depth", text = "Open depth %d", steps = { 2, 4, 6, 8 }, rewards = { 500, 1500, 3500, 8000 } },
	{ id = "rooms", stat = "rooms", text = "Clear room %d in PvBots", steps = { 5, 10, 20, 30 }, rewards = { 500, 1200, 3500, 8000 } },
	{ id = "primes", stat = "primes", text = "Defeat %d Primes", steps = { 5, 30, 120 }, rewards = { 300, 1000, 3500 } },
	{ id = "characters", stat = "characters", text = "Own %d characters", steps = { 6, 10, 16, 22, 36 }, rewards = { 300, 800, 2000, 6000, 15000 } },
	{ id = "godtiers", stat = "godtiers", text = "Ascend %d of your characters", steps = { 1, 4, 10 }, rewards = { 800, 2500, 8000 } },
	{ id = "companions", stat = "companions", text = "Befriend %d companions", steps = { 3, 5, 7 }, rewards = { 300, 800, 2000 } },
	{ id = "files", stat = "files", text = "Complete %d character files", steps = { 1, 5, 15, 36 }, rewards = { 500, 2000, 6000, 15000 } },
	{ id = "sgrades", stat = "sgrades", text = "Earn %d S grades", steps = { 1, 5, 20 }, rewards = { 500, 1500, 5000 } },
	{ id = "pvpwins", stat = "pvpwins", text = "Win %d strifes", steps = { 1, 10, 50 }, rewards = { 400, 1500, 5000 } },
	{ id = "memories", stat = "memories", text = "Remember %d things in the Dream Bubbles", steps = { 3, 7 }, rewards = { 300, 900 } },
	{ id = "quests", stat = "quests", text = "Finish %d quests out in the world", steps = { 1, 3, 6 }, rewards = { 300, 1200, 2000 } },
	{ id = "bonds", stat = "bonds", text = "Find out what %d pairs of people are to each other", steps = { 5, 15, 35 }, rewards = { 300, 1000, 3000 } },
	{ id = "secrets", stat = "secrets", text = "Solve %d secrets", steps = { 1, 5, 10, 17 }, rewards = { 200, 800, 2000, 6000 } },
	{ id = "album", stat = "album", text = "Captchalogue %d cards", steps = { 20, 60, 120, 200 }, rewards = { 300, 1000, 3000, 8000 } },
	{ id = "skins", stat = "skins", text = "Have %d skins in the wardrobe", steps = { 3, 10, 25, 50 }, rewards = { 300, 1000, 3000, 8000 } },
	{ id = "cards", stat = "cards", text = "Find %d playing cards that aren't yours", steps = { 4 }, rewards = { 800 } },
}

local Shop = require(script.Parent.Shop)
-- Emotes earned out in the world, not bought: the server checks has(p) before anyone sees one (client/Poses plays them).
P.emotes = {
	{ id = "glub", name = "GLUB", pose = "emote_glub", dur = 1.4, hint = "Speak to the smallest salamander in its own language.",
		has = function(p) return (p.Adventure or {}).glubbed == true end },
	{ id = "lamp", name = "LAMPLIGHTER", pose = "emote_lamp", dur = 2.2, hint = "Relight the far lamps of the salamander village.",
		has = function(p) return (p.Adventure or {}).quest == "done" end },
	{ id = "deal", name = "THE DEAL", pose = "emote_deal", dur = 1.8, hint = "Get paid by people who don't pay.",
		has = function(p) return (p.Crew or {}).paid == true end },
	{ id = "dream", name = "SLEEPWALK", pose = "emote_dream", dur = 3, hint = "Remember everything in the Dream Bubbles.",
		has = function(p) return (p.Secrets or {}).dreamer == true end },
	{ id = "encore", name = "ENCORE", pose = "emote_encore", dur = 2.2, hint = "Find out what Dad keeps locked up.",
		has = function(p) return (p.Secrets or {}).safe == true end },
	{ id = "signature", name = "SIGNATURE", dur = 2.6, hint = "Complete the file of whoever you are being.", -- their own entrance
		poseOf = function(p) return p.Form == "GT" and "show_bouncy" or "show_" .. Characters.list[p.Selected].idle end,
		has = function(p) return Research.percent(p, p.Selected) >= 100 end },
}
-- Six plain ones that come with a pass, if the owners ever put it on sale (shared/Shop)
P.moves = {
	{ id = "star", name = "STAR JUMPS", pose = "emote_star", dur = 2.6 }, { id = "pushup", name = "PUSH-UPS", pose = "emote_pushup", dur = 3.6 },
	{ id = "salute", name = "SALUTE", pose = "emote_salute", dur = 2 }, { id = "shrug", name = "SHRUG", pose = "emote_shrug", dur = 1.6 },
	{ id = "twirl", name = "TWIRL", pose = "emote_twirl", dur = 1.6 }, { id = "sit", name = "TAKE A SEAT", pose = "emote_sit", dur = 9 },
}
for _, e in P.moves do e.has = function(p) return Shop.owns(p, "moves") end end
function P.emote(id) for _, l in { P.emotes, P.moves } do for _, e in l do if e.id == id then return e end end end end

-- Every unfinished or unclaimed goal: { kind, id, text, have, need, reward, done }, closest to finished first.
function P.goals(p)
	local out = {}
	if p.Daily.day == P.today() then
		for _, q in P.daily(p.Daily.day) do
			local have = p.Daily.prog[q.stat] or 0
			if not p.Daily.claimed[q.id] then
				table.insert(out, { kind = "daily", id = q.id, text = q.text, have = math.min(have, q.n), need = q.n, reward = q.reward, done = have >= q.n })
			end
		end
	end
	for _, m in P.milestones do
		local step = (p.Miles[m.id] or 0) + 1
		local need = m.steps[step]
		if need then
			local have = P.stat(p, m.stat)
			table.insert(out, { kind = "mile", id = m.id, text = string.format(m.text, need), have = math.min(have, need), need = need,
				reward = m.rewards[step], done = have >= need, step = step, steps = #m.steps })
		end
	end
	table.sort(out, function(a, b)
		local fa, fb = a.have / a.need, b.have / b.need
		if fa ~= fb then return fa > fb end
		return a.id < b.id
	end)
	return out
end

do -- self-check: prices climb, rolls are distinct and respect one-time boons, goals finish exactly at their target
	for _, id in P.upgradeOrder do
		local u = P.upgrades[id]
		for l = 1, u.max - 1 do assert(P.upgradeCost(id, l) > P.upgradeCost(id, l - 1), "upgrade price must climb: " .. id) end
		assert(P.upgradeCost(id, u.max) == nil, "maxed upgrade has no price: " .. id)
	end
	local rng = Random.new(1)
	for _ = 1, 200 do
		local r = P.rollBoons(rng, { glass = 1, dawn = 1 })
		assert(#r == 3 and r[1] ~= r[2] and r[2] ~= r[3] and r[1] ~= r[3], "three different boons")
		for _, id in r do assert(id ~= "glass" and id ~= "dawn", "one-time boon offered twice") end
	end
	assert(#P.boonOrder + #Ancestors.order == count(P.boons) and #P.upgradeOrder == count(P.upgrades), "an entry is missing from its order list")
	for _, m in P.milestones do assert(#m.steps == #m.rewards, "milestone rewards: " .. m.id) end
	local p = { Kills = 49, FloorsCleared = 0, Clears = {}, Owned = {}, Comps = {}, Depth = 1, Stats = {}, Miles = {}, Daily = { day = -1, prog = {}, claimed = {} } }
	local function kills() for _, g in P.goals(p) do if g.id == "kills" then return g end end end
	assert(not kills().done, "49/50 is not done")
	assert(P.stat(p, "quests") == 0 and P.stat(p, "cards") == 0 and P.stat(p, "memories") == 0, "an old save counts nothing")
	local q = { Adventure = { quest = "done", impQuest = "started" }, Crew = { paid = true, cards = { clubs = true, hearts = true } }, Memories = { derse = true } }
	assert(P.stat(q, "quests") == 2 and P.stat(q, "cards") == 2 and P.stat(q, "memories") == 1, "world goals count")
	p.Kills = 50
	assert(kills().done, "50/50 is done")
	p.Miles.kills = 1
	assert(kills().need == 250, "the next step follows a claim")
end

------------------------------------------------------------------ the Echeladder and the rooftop
-- Every rung climbed pays grist; a strife drill wave cleared on the rooftop (server/Training) pays XP.
function P.rungGrist(rung) return 25 * rung end
function P.drillXP(wave) return 40 + 25 * wave end
-- What wave n of a drill sends: imps always, then basilisks, ogres and liches as the waves climb. `hp` scales them up.
function P.drillWave(n)
	local list = {}
	local function add(id, k) for _ = 1, k do table.insert(list, id) end end
	add("imp", math.min(8, 3 + math.ceil(n / 2)))
	add("basilisk", n >= 3 and math.min(3, math.floor((n - 1) / 2)) or 0)
	add("ogre", n >= 4 and math.min(3, math.floor(n / 4)) or 0)
	add("lich", n >= 5 and math.min(2, math.floor(n / 5)) or 0)
	return list, 1 + 0.15 * math.max(0, n - 5)
end
assert(#P.drillWave(1) == 4 and #P.drillWave(5) == 10 and math.abs(select(2, P.drillWave(9)) - 1.6) < 1e-6, "drill waves")

return P
