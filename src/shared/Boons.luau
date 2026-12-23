--[[ Every session boon: what it is called, what it does, who can be offered it, and how three of them are dealt. shared/Progress hands these on
(Progress.boons, boonOrder, rarity, rollBoons), so ask it, not this. server/Boons makes the ones that do something at a certain moment happen.

Kinds, besides the plain ones:
- pact (PACT): strong, and it costs you something for the rest of the session. Never more than one on the table at a time.
- needs (FUSION): only turns up once you hold both of the boons it names. This is what a build is made of.
- aspect (ASPECT): only for characters of that aspect.
- who (YOURS): one character's own, tied to one of their abilities. %s in its text is that ability's name (Boons.text fills it in).
`mods` are plain numbers, summed by server/Data.mod. Nothing here is sold, and rolls are free.
A new one must be worth about as much as its neighbours of the same rarity: roughly 12% (Common), 25% (Rare) or 40% (Epic, FUSION) when its moment comes. ]]

local Characters = require(script.Parent.Characters)

local B = {}
B.rarity = {
	Common = { weight = 54, color = "1E6FB0" }, Rare = { weight = 28, color = "7A2BC8" }, Epic = { weight = 10, color = "F2A400" }, Pact = { weight = 8, color = "BD2438" },
	Fusion = { color = "2E9E3A" }, Aspect = { color = "40DDE2" }, Yours = { color = "E7C94B" }, -- these three have their own odds (B.roll)
}
B.order = {}
B.list = {}
local function add(id, b)
	b.id = id
	table.insert(B.order, id)
	B.list[id] = b
end

add("edge", { name = "Keen Edge", rarity = "Common", mods = { dmg = 0.12 }, text = "+12% damage." })
add("hide", { name = "Thick Hide", rarity = "Common", mods = { hp = 25 }, text = "+25 max health." })
add("quick", { name = "Quick Study", rarity = "Common", mods = { cdr = 0.1 }, text = "Abilities recharge 10% faster." })
add("eye", { name = "Sharp Eye", rarity = "Common", mods = { crit = 0.08 }, text = "+8% critical chance." })
add("overflow", { name = "Overflow", rarity = "Common", mods = { aspect = 0.25 }, text = "Your Aspect Vial fills 25% faster." })
add("feet", { name = "Light Feet", rarity = "Common", mods = { speed = 0.08 }, text = "+8% move speed." })
add("purse", { name = "Heavy Purse", rarity = "Common", mods = { grist = 0.25 }, text = "+25% grist this session." })
add("opener", { name = "First Word", rarity = "Common", mods = {}, max = 2, text = "Hits on anyone still above 90% health deal 35% more." })
add("closer", { name = "Last Word", rarity = "Common", mods = {}, max = 2, text = "Hits on anyone below 30% health deal 30% more." })
add("potluck", { name = "Potluck", rarity = "Common", mods = {}, max = 2, text = "Beating someone heals you, and any friend near you, for 4." })
add("leech", { name = "Leech Thread", rarity = "Rare", mods = { lifesteal = 0.05 }, text = "Heal for 5% of the damage you deal." })
add("arc", { name = "Loose Current", rarity = "Rare", mods = { arc = 0.2 }, text = "Hits have a 20% chance to leap to another enemy." })
add("volatile", { name = "Volatile", rarity = "Rare", mods = { blast = 1 }, text = "Enemies you defeat explode." })
add("cruel", { name = "Cruel Finish", rarity = "Rare", mods = { critMult = 0.5 }, text = "Critical hits deal 50% more." })
add("brace", { name = "Braced", rarity = "Rare", mods = { armor = 0.12 }, text = "Take 12% less damage." })
add("afterimage", { name = "Afterimage", rarity = "Rare", mods = { afterimage = 1 }, max = 1, text = "Your next hit after a dodge is a critical." })
add("crowd", { name = "Outnumbered", rarity = "Rare", mods = {}, max = 1, text = "+7% damage for every enemy close to you, up to 35%." })
add("duelist", { name = "Single Combat", rarity = "Rare", mods = {}, max = 1, text = "+30% damage while only one enemy is close to you." })
add("climb", { name = "On a Roll", rarity = "Rare", mods = {}, max = 1, text = "+1% damage with every hit, up to 35%. Getting hurt starts it over." })
add("afterword", { name = "Afterword", rarity = "Rare", mods = {}, max = 1, text = "The first swing after an ability deals 80% more." })
add("briar", { name = "Briar", rarity = "Rare", mods = {}, max = 2, text = "Whenever you are hurt, everyone close to you takes 20." })
add("quake", { name = "Quake", rarity = "Epic", mods = { quake = 1 }, text = "Heavy attacks send out a shockwave." })
add("ember", { name = "Everburn", rarity = "Epic", mods = { ember = 1 }, text = "Your hits set enemies alight." })
add("dawn", { name = "Second Dawn", rarity = "Epic", mods = { dawn = 1 }, max = 1, text = "Once per floor, survive a fatal hit at 40% health." })
add("glass", { name = "Glass Crown", rarity = "Epic", mods = { dmg = 0.5, hp = -30 }, max = 1, text = "+50% damage, but 30 less max health." })
add("kindle", { name = "Quick Hands", rarity = "Epic", mods = {}, max = 1, text = "Every critical hit takes half a second off your abilities." })

------------------------------------------------------------------ pacts
add("heavyhand", { name = "Heavy Hand", rarity = "Pact", mods = {}, max = 1, text = "Heavy attacks deal 80% more. Light attacks deal 25% less." })
add("hourglass", { name = "Cracked Hourglass", rarity = "Pact", mods = { cdr = 0.3, armor = -0.2 }, max = 1, text = "Abilities recharge 30% faster. You take 20% more damage." })
add("miser", { name = "Miser's Deal", rarity = "Pact", mods = { grist = 1, dmg = -0.15 }, max = 1, text = "Twice the grist. 15% less damage." })
add("openvial", { name = "Open Vial", rarity = "Pact", mods = { aspect = 1, hp = -25 }, max = 1, text = "Your Aspect Vial fills twice as fast. 25 less max health." })
add("lookback", { name = "Never Look Back", rarity = "Pact", mods = { speed = 0.18, dmg = 0.2, noblock = 1 }, max = 1, text = "+18% speed, +20% damage. Blocking stops nothing." })
add("borrowed", { name = "Borrowed Time", rarity = "Pact", mods = { dmg = 0.4 }, max = 1, text = "+40% damage. You bleed until the gate opens, though never to death." })

------------------------------------------------------------------ fusions
add("wildfire", { name = "Wildfire", rarity = "Fusion", needs = { "arc", "ember" }, mods = { arc = 0.15 }, text = "Hits leap 15% more often, and whoever they reach burns." })
add("chain", { name = "Chain Reaction", rarity = "Fusion", needs = { "volatile", "ember" }, mods = {}, text = "Your explosions set everyone they reach alight and hit twice as hard." })
add("nightshift", { name = "Night Shift", rarity = "Fusion", needs = { "leech", "hide" }, mods = {}, text = "Below 40% health, you heal for 15% more of the damage you deal." })
add("perfect", { name = "Perfect Read", rarity = "Fusion", needs = { "eye", "cruel" }, mods = {}, text = "Every fourth hit is a critical." })
add("twoplaces", { name = "In Two Places", rarity = "Fusion", needs = { "afterimage", "feet" }, mods = {}, text = "Your dodge leaves someone behind, who goes off a moment later for 45." })
add("aftershock", { name = "Aftershock", rarity = "Fusion", needs = { "quake", "overflow" }, mods = { quake = 0.5 }, text = "The shockwave is half as strong again, and fills your vial by 3 for everyone it hits." })
add("speeddial", { name = "Speed Dial", rarity = "Fusion", needs = { "quick", "afterword" }, mods = {}, text = "One time in four, an ability is ready again at once." })
add("immovable", { name = "Immovable", rarity = "Fusion", needs = { "brace", "briar" }, mods = {}, text = "A hit you block goes back to everyone close, three times over." })
add("moneytalks", { name = "Money Talks", rarity = "Fusion", needs = { "purse", "edge" }, mods = {}, text = "+1% damage for every 60 grist you earn this session, up to 35%." })

------------------------------------------------------------------ one for each aspect
local function aspect(a, name, color, text, mods) add("as_" .. a, { name = name, rarity = "Aspect", aspect = a, color = color, mods = mods or {}, max = 1, text = text }) end
aspect("breath", "Tailwind", "47DFF9", "Every ability pushes enemies off you and makes you 25% faster for 3 seconds.")
aspect("light", "House Rules", "F0B020", "For one second in every four, all your hits are criticals.")
aspect("time", "On the Beat", "B70D0E", "Every fourth ability makes the others ready again.")
aspect("space", "Everything Falls In", "3A3A44", "Abilities drag everyone nearby towards you.")
aspect("life", "Evergreen", "4E9C2C", "While nobody has hurt you for 4 seconds, heal 1% of your health each second.")
aspect("doom", "Fine Print", "2E6A2E", "Four seconds after you first hit someone, they take 25% of it all again.")
aspect("blood", "Bad Blood", "A01820", "The less health you have, the harder you hit: up to 40% more.")
aspect("heart", "Another You", "C8287A", "One hit in five, another you hits as well, for half.")
aspect("mind", "Foregone Conclusion", "06A878", "Dodge something that would have hit you, and deal 50% more for 3 seconds.")
aspect("void", "Nobody There", "1E3A8A", "After 4 seconds without being hurt, your next hit deals two and a half times as much.")
aspect("hope", "Say It and It's True", "D0B820", "+22% damage while your Aspect Vial is at least half full.")
aspect("rage", "Not Laughing Now", "6A2A9A", "Beating someone gives +9% damage for 6 seconds. It stacks to five.")

------------------------------------------------------------------ one for each character: { the ability, what it now also does, name }
-- What an ability can also do (server/Boons `also`), with the numbers in one place.
B.ALSO = {
	crit = "Your next hit after %s is a critical.", vial = "%s also fills your Aspect Vial by 10.", rush = "%s leaves you 35%% faster for 3 seconds.",
	guard = "%s leaves you taking 35%% less damage for 3 seconds.", heal = "%s also heals you for 6%% of your health.", burst = "%s also goes off around you for 30.",
	fury = "You deal 25%% more for 4 seconds after %s.", quick = "Everyone you beat takes 1.5 seconds off %s.", stun = "%s also stuns everyone close to you for a second.",
}
B.OWN = {
	john = { 2, "rush", "Do the Windy Thing" }, rose = { 2, "vial", "Further Reading" }, dave = { 1, "crit", "Sick Entrance" }, jade = { 1, "quick", "Good Dog" },
	jane = { 2, "guard", "Mise en Place" }, roxy = { 2, "crit", "Now You See Me" }, dirk = { 1, "fury", "Already Decided" }, jake = { 2, "guard", "A Spot of Fisticuffs" },
	aradia = { 1, "quick", "0nce M0re" }, vriska = { 1, "vial", "Eight Times Over" }, karkat = { 2, "heal", "Louder" }, kanaya = { 1, "heal", "Colour Matched" },
	terezi = { 2, "fury", "Case Closed" }, sollux = { 1, "vial", "Two at Once" }, nepeta = { 1, "quick", "Second Pounce" }, equius = { 1, "stun", "Too Much" },
	gamzee = { 2, "vial", "Again, Louder" }, tavros = { 1, "guard", "Head Down" }, eridan = { 2, "crit", "Steady Aim" }, feferi = { 1, "vial", "Undertow" },
	damara = { 1, "fury", "No Hard Feelings" }, rufioh = { 1, "rush", "Tail Feathers" }, mituna = { 2, "burst", "Loose Wiring" }, kankri = { 1, "guard", "Not Finished" },
	meulin = { 1, "stun", "Bear Hug" }, porrim = { 1, "heal", "Tailored" }, latula = { 1, "burst", "Hard Landing" }, aranea = { 1, "quick", "And Another Thing" },
	kurloz = { 1, "stun", "The Other Wall" }, horuss = { 2, "burst", "At the Gallop" }, cronus = { 1, "rush", "Making an Exit" }, meenah = { 1, "fury", "Pay Up" },
	bro = { 1, "burst", "Gone Already" }, mom = { 2, "guard", "Not a Hair" }, grandpa = { 1, "quick", "Old Hand" }, dad = { 1, "heal", "Proud Already" },
}
for _, id in Characters.order do
	local o = B.OWN[id]
	add("own_" .. id, { name = o[3], rarity = "Yours", who = id, slot = o[1], also = o[2], mods = {}, max = 1, text = B.ALSO[o[2]] })
end

------------------------------------------------------------------ reading them
function B.color(b) return b.color or B.rarity[b.rarity].color end
function B.aspectOf(id) local c = Characters.list[id] return c and c.classpect:match(" of (%a+)$") and c.classpect:match(" of (%a+)$"):lower() end
function B.text(b, form) -- in words. form: "O" or "GT", for the name of the ability
	if b.who then
		local f = Characters.form(b.who, form or "O")
		return (string.format(b.text, f and f.abilities[b.slot] and f.abilities[b.slot].name or "your ability"):gsub("^%l", string.upper))
	end
	if b.needs then return B.list[b.needs[1]].name .. " + " .. B.list[b.needs[2]].name .. ": " .. b.text:sub(1, 1):lower() .. b.text:sub(2) end
	return b.text
end
function B.pairs(id, have) -- the boon you already hold that this one would join up with
	for _, f in B.list do
		if f.needs and not have[f.id] then
			for i, n in f.needs do if n == id and not have[id] and have[f.needs[3 - i]] then return B.list[f.needs[3 - i]].name end end
		end
	end
end
local function open(b, have) return not (b.max or b.needs) or (have[b.id] or 0) < (b.max or 1) end

-- Three different ones. have = { [id] = count }; who = the character playing. Chances: a fusion you are ready for 45%, one of your own 25%.
function B.roll(rng, have, who, rich) -- rich: nothing common, and your own come easier
	local out, pool, fuse, mine, mind = {}, {}, {}, {}, who and B.aspectOf(who)
	for _, id in B.order do
		local b = B.list[id]
		if not open(b, have) then continue end
		if b.needs then if have[b.needs[1]] and have[b.needs[2]] then table.insert(fuse, id) end
		elseif b.who or b.aspect then if b.who == who and who or b.aspect == mind and mind then table.insert(mine, id) end
		else table.insert(pool, id) end
	end
	if #fuse > 0 and rng:NextNumber() < 0.45 then table.insert(out, fuse[rng:NextInteger(1, #fuse)]) end
	if #mine > 0 and rng:NextNumber() < (rich and 0.75 or 0.25) then table.insert(out, mine[rng:NextInteger(1, #mine)]) end
	local pact = false
	while #out < 3 and #pool > 0 do
		local want, pick = rng:NextNumber() * 100, "Common"
		for _, r in { "Epic", "Pact", "Rare" } do
			want -= B.rarity[r].weight
			if want < 0 then pick = r break end
		end
		if pick == "Pact" and pact then pick = "Common" end
		if rich and pick == "Common" then pick = rng:NextNumber() < 0.5 and "Epic" or "Rare" end
		pact = pact or pick == "Pact"
		local fit = {}
		for i, id in pool do if B.list[id].rarity == pick then table.insert(fit, i) end end
		if #fit == 0 then for i, id in pool do if B.list[id].rarity ~= "Pact" then table.insert(fit, i) end end end
		if #fit == 0 then break end
		table.insert(out, table.remove(pool, fit[rng:NextInteger(1, #fit)]))
	end
	return out
end

do -- self-check: three different ones, nobody else's, no fusion too early, at most one pact, every text fits a card
	local rng, everyone = Random.new(3), 0
	for id in Characters.list do assert(B.OWN[id], "no boon of their own: " .. id) everyone += 1 end
	assert(#Characters.order == everyone)
	for i = 1, 600 do
		local who = Characters.order[i % everyone + 1]
		local have = i % 3 == 0 and { arc = 1, ember = 1, dawn = 1 } or i % 3 == 1 and { glass = 1, dawn = 1 } or {}
		local r, pacts = B.roll(rng, have, who), 0
		assert(#r == 3 and r[1] ~= r[2] and r[2] ~= r[3] and r[1] ~= r[3], "three different boons")
		for _, id in r do
			local b = B.list[id]
			assert(not (b.max and have[id]), "one-time boon offered twice")
			assert(not b.who or b.who == who, "somebody else's boon")
			assert(not b.aspect or b.aspect == B.aspectOf(who), "another aspect's boon")
			assert(not b.needs or have[b.needs[1]] and have[b.needs[2]], "a fusion too early")
			if b.rarity == "Pact" then pacts += 1 end
		end
		assert(pacts <= 1, "two pacts at once")
	end
	for _, b in B.list do
		if b.needs then assert(B.list[b.needs[1]] and B.list[b.needs[2]], b.id) end
		assert(#B.text(b) <= 118, "too long for its card: " .. b.id)
	end
	assert(B.pairs("ember", { arc = 1 }) == "Loose Current" and not B.pairs("ember", { ember = 1, arc = 1 }))
end

return B
