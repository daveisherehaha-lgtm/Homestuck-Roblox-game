--[[ God Tier: nobody buys it. The ten who rise in the comic each have five steps to take, and the last is a trial of their own
(server/Ascents checks and runs everything, client/Ascents draws the trials). Kept in profile.Ascent[id] = { deed = how many so far, bed = true, tries }.
Rising itself is profile.Owned[id .. "_GT"], as it always was, so whoever had a God Tier before there were trials still has it.
The places are the comic's: John's quest bed in his land (4980), the crypts in the middle of the two moons (5465, 7517, 9403). The words are ours.
What moves in a trial is worked out from the clock here, by both sides, so what a player sees is what the server judges. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local Research = require(Shared.Research)

local As = {}
local V = Vector3.new
local TAU = math.pi * 2
local CRYPT = { prospit = "the crypt in the middle of Prospit's moon", derse = "the crypt in the middle of Derse's moon" }

-- floor: where they rise. deed: what they have to do as them, over as many sessions as it takes. trial: { name, what to do, lives }. trait: what sets their God Tier apart in a session (server/GodTier).
As.list = {
	john = { floor = "lowas", place = "his quest bed, in the Land of Wind and Shade", deed = { stat = "air", n = 25, text = "Beat 25 foes from the air" },
		trial = { "DO THE WINDY THING", "Fly through every ring before the storm closes it.", 3 }, trait = { "WIND AT HIS BACK", "Dodging throws back everyone who was close enough to hit him." },
		entry = "He was tricked into sleeping on it. He woke up in blue pajamas, with a very long hood, and the wind did what he asked. He thinks they're nice pajamas." },
	rose = { floor = "derse", place = CRYPT.derse, deed = { stat = "dodge", n = 60, text = "Dodge 60 blows" },
		trial = { "THE PATH THAT ENDS WELL", "Watch which lights come on, in order. Then stand on them in that order.", 3 }, trait = { "SHE SAW IT COMING", "Her first blow on anybody is always a critical hit." },
		entry = "She had been told it was a coin toss. She spent years learning to see which way the coin would land, and says it was the least interesting thing about it." },
	dave = { floor = "derse", place = CRYPT.derse, deed = { stat = "streak", n = 6, best = true, text = "Beat 6 foes within 4 seconds" },
		trial = { "FOUR OF YOU", "Stand on a gear when the hand comes round. Your past selves do what you did. Hold all four at once.", 3 }, trait = { "BORROWED TIME", "Every dodge takes a second off everything he is waiting for." },
		entry = "He went looking for a bomb and found a bed. He didn't make a thing of it. The cape is red and he has not said a word about the cape." },
	jade = { floor = "prospit", place = CRYPT.prospit, deed = { stat = "far", n = 80, text = "Beat 80 foes from a distance" },
		trial = { "BRING EVERYTHING", "Shrink each world and carry it to its place on the deck. Mind the meteors.", 4 }, trait = { "NO SUCH THING AS FAR", "The further away a foe is, the harder she hits them: up to a quarter more." },
		entry = "She slept through most of it, until she didn't. Then she picked up four planets and a battlefield, put them in her pocket, and flew the lot out of there." },
	jane = { floor = "prospit", place = CRYPT.prospit, deed = { stat = "low", n = 25, text = "Beat 25 foes while under a third of your health" },
		trial = { "NOT ON HER WATCH", "Five flowers, and all of them are dying. Stand by one to mend it. Don't lose any.", 2 }, trait = { "HER HEALTH IS CATCHING", "Everyone near her on her side mends a little when she beats a foe." },
		entry = "The heiress to a baking empire, and she can call anyone back once. She has been asked not to start with the salads." },
	roxy = { floor = "derse", place = CRYPT.derse, deed = { stat = "boons", n = 20, text = "Take 20 boons" },
		trial = { "NOTHING TO SEE", "Six things are lying about. Carry them back one by one. Stay out of the lights.", 3 }, trait = { "NOBODY THERE", "After three seconds without a blow given or taken, her next one lands from nowhere, half as hard again." },
		entry = "She was told a rogue of her kind could do completely astonishing things. She started with a cube. It was a perfectly generic one, and she had made it out of nothing at all." },
	dirk = { floor = "derse", place = CRYPT.derse, deed = { stat = "primes", n = 10, text = "Beat 10 Primes" },
		trial = { "WHICH ONE IS YOU", "Seven of you, and one has the heart. Watch where it goes, then cut that one.", 3 }, trait = { "THE LAST CUT", "A foe under a quarter of its health takes a quarter more from him." },
		entry = "A Prince destroys, and his is Heart. There have always been too many of him. He is learning which of them to be, and he does not enjoy the tights." },
	jake = { floor = "prospit", place = CRYPT.prospit, deed = { stat = "ults", n = 12, text = "Let loose 12 ultimates" },
		trial = { "BELIEVE", "Stay in the ring. The ghosts can't hurt you: don't flinch. Block the ones that are really there.", 3 }, trait = { "HOPE AGAINST HOPE", "Under a third of his health he takes a quarter less from everything." },
		entry = "They all told him he could be extremely powerful one day. He heard it so often he stopped listening. Then he believed something for half a minute, and it lit up the sky." },
	aradia = { floor = "derse", place = CRYPT.derse, deed = { stat = "kills", n = 200, text = "Beat 200 foes" },
		trial = { "HOLD HIM STILL", "Strike each time the ring closes on Jack Noir. Miss too often and he is loose.", 4 }, trait = { "IT ISN'T OVER WHEN IT'S OVER", "A foe she beats strikes once more at whoever is next to it." },
		entry = "She rose from the crypt of Derse, alive for the first time in ages, and the first thing she did was hold Jack Noir in one moment. She was smiling the whole time." },
	vriska = { floor = "lomat", place = "the Land of Maps and Treasure", deed = { stat = "crits", n = 150, text = "Land 150 critical hits" },
		trial = { "ALL THE LUCK", "Eight dice. Stop every one of them on the 8.", 8 }, trait = { "ALL OF IT", "Every eighth blow she lands is worth double. She counts." },
		entry = "She got there first, and she'll tell you so. It took dying somewhere nobody would come and look. She never says that part." },
}
As.order = {}
for _, id in Characters.order do if As.list[id] then table.insert(As.order, id) end end
As.R = 40 -- how far a trial's ground reaches
As.SPAWN = V(0, 4, 30)
As.REST = 5 -- seconds between waking up there and the start, and before another go
function As.at(slot) return V(-9000, 0, -16000) + V(slot * 420, 0, 0) end

------------------------------------------------------------------ how far somebody has come
As.STEPS = { "file", "rung", "deed", "bed", "trial" }
local function got(p, id) return p.Ascent and p.Ascent[id] or {} end
function As.risen(p, id) return p.Owned[id .. "_GT"] == true end
function As.done(p, id, step)
	if As.risen(p, id) then return true end
	if step == "file" then return Research.percent(p, id) >= Research.NEED.GT.pct end
	if step == "rung" then return Content.rung(p.XP) >= Characters.list[id].gtRung end
	if step == "deed" then return (got(p, id).deed or 0) >= As.list[id].deed.n end
	if step == "bed" then return got(p, id).bed == true end
	return false
end
function As.next(p, id) -- the first thing still to do, or nil
	for _, step in As.STEPS do if not As.done(p, id, step) then return step end end
end
function As.wanting(p, id) -- everything done but finding the place: that is when it is there to be found
	return As.list[id] ~= nil and p.Owned[id .. "_O"] == true and As.next(p, id) == "bed"
end
function As.ready(p, id) return As.list[id] ~= nil and p.Owned[id .. "_O"] == true and As.next(p, id) == "trial" end
function As.count(p, id) local n = 0 for _, step in As.STEPS do if As.done(p, id, step) then n += 1 end end return n end
function As.say(p, id, step) -- a step in words, with how far it has come
	local a, c = As.list[id], Characters.list[id]
	local first = c.name:match("^%S+")
	if step == "file" then return string.format("Repair their file to %d%% (%d%%)", Research.NEED.GT.pct, Research.percent(p, id))
	elseif step == "rung" then return string.format("Reach Echeladder rung %d (%d)", c.gtRung, Content.rung(p.XP))
	elseif step == "deed" then return string.format("%s, as %s (%d/%d)", a.deed.text, first, math.min(got(p, id).deed or 0, a.deed.n), a.deed.n)
	elseif step == "bed" then return "Find where they rise: " .. a.place
	else return "Lie down on the Quest Bed in the lobby, as " .. first .. ", and get through " .. a.trial[1] end
end

------------------------------------------------------------------ the trials' moving parts. o is always the middle of the ground; these are offsets from it. t: seconds since it started.
local function round(r, a, y) return V(math.cos(a) * r, y or 0, math.sin(a) * r) end
As.round = round
As.john = { n = 12, live = 4.2, r = 6 }
function As.john.ring(i, t) return round(15 + i * 7 % 17, i * 2.3, 9 + i * 5 % 14) + V(math.sin(t * 0.9 + i) * 4, math.cos(t * 0.8 + i * 2) * 2.5, 0) end
As.rose = { pads = 6, r = 6.5, rounds = { 2, 3, 4, 5 }, show = 0.95, step = 2.1 }
function As.rose.pad(i) return round(15, i / 6 * TAU) end
As.dave = { loop = 8, hold = 1.4, r = 5, reach = 34, wide = 1.8, tall = 6 }
local GEARS = { 45, 115, 185, 250 }
function As.dave.gear(i) return round(22, math.rad(GEARS[i])) end
function As.dave.hand(t) return t / 8 * TAU end -- once round every loop
As.jade = { n = 5, r = 6, home = 4.5, secs = 70, every = 1.25, warn = 0.95, blast = 5 }
function As.jade.world(i, t) return round(29, i / 5 * TAU + 0.3, 5 + math.sin(t * 1.3 + i * 2)) end
function As.jade.place(i) return round(9, -i / 5 * TAU) end
As.jane = { n = 5, r = 6, secs = 45, mend = 46 }
function As.jane.bed(i) return round(17, i / 5 * TAU - math.pi / 2) end
function As.jane.fade(i, t) return (5 + 3.4 * math.sin(t * 0.55 + i * 1.9)) * (0.85 + t / 90) end -- how fast it goes, a second
As.roxy = { n = 6, r = 5, light = 7, home = V(0, 0, 28), secs = 80 }
function As.roxy.thing(i) return round(30, -math.pi / 2 + (i - 3.5) * 0.62) end
function As.roxy.beam(i, t) return V(math.sin(t * (0.5 + i * 0.13) + i * 2.1) * 27, 0, math.cos(t * (0.71 - i * 0.09) + i) * 19 - 6) end
As.dirk = { n = 7, r = 9, rounds = 5, show = 1.3, pick = 8 }
function As.dirk.spot(i) return round(16, i / 7 * TAU) end
function As.dirk.swaps(round_) return 3 + round_ * 2, 0.85 - round_ * 0.09 end -- how many, and how long each takes
As.jake = { n = 16, r = 6, from = 38 }
function As.jake.gap(i) return 2.2 - i * 0.055 end
As.aradia = { n = 24, r = 15, win = 0.24 }
function As.aradia.beat(i) return 2 + i * 1.12 - i * i * 0.011 end -- when the ring closes for the i-th time: each a little sooner after the last
As.vriska = { n = 8, r = 9, secs = 80 }
function As.vriska.spot(i) return round(17, i / 8 * TAU) end
function As.vriska.face(i, t) return math.floor(t / (0.62 - i * 0.03) + i * 3) % 8 + 1 end

do -- self-check
	assert(#As.order == 10, "ten of them rise")
	for id, a in As.list do
		local c = Characters.list[id]
		assert(c.forms.GT and c.gtRung, id .. " has a God Tier")
		assert(Content.floors[a.floor] and table.find(Content.routes[id].floors, a.floor), id .. "'s own session goes there")
		assert(table.find(Research.STATS, a.deed.stat) and a.deed.n > 0 and #a.trial == 3 and #a.trait == 2 and As[id], "missing something: " .. id)
	end
	for id, c in Characters.list do assert((c.forms.GT ~= nil) == (As.list[id] ~= nil), id .. ": only those who rise") end
	for i = 2, As.aradia.n do assert(As.aradia.beat(i) - As.aradia.beat(i - 1) > As.aradia.win * 2 + 0.05, "beats don't run into each other") end
	local p = { Owned = { john_O = true }, XP = 0, Clears = {}, Files = {}, Ascent = {} }
	assert(As.next(p, "john") == "file" and not As.wanting(p, "john") and As.count(p, "john") == 0)
	p.Files.john, p.Clears[Research.files.john.home] = { item = true, echo = true, page = true, talk = true, trial = true }, 1
	assert(As.next(p, "john") == "rung")
	p.XP = Content.rungXP(Characters.list.john.gtRung)
	assert(As.next(p, "john") == "deed")
	p.Ascent.john = { deed = As.list.john.deed.n }
	assert(As.wanting(p, "john") and not As.ready(p, "john"))
	p.Ascent.john.bed = true
	assert(As.ready(p, "john") and As.count(p, "john") == 4)
	assert(not As.ready(p, "aradia"), "not somebody you haven't got")
	p.Owned.john_GT = true
	assert(not As.next(p, "john") and As.count(p, "john") == 5)
end

return As
