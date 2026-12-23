--[[ The captchalogue album on the server (shared/Cards says what there is). Objects lie about on the floors they belong to, for anybody there who
hasn't got them; the alchemiter joins cards for grist, or copies one from its code; trinkets are worn two at a time and count as a boon from the
start of a session; a weapon somebody made is the one they carry; and a page of the album pays when half of it is there and when all of it is.
Everything is decided and paid for here. A client only ever sends ids, "&&", "||" and codes. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local K = require(Shared.Cards)
local Things = require(Shared.Things)
local Characters = require(Shared.Characters)
local Data = require(script.Parent.Data)
local Research = require(script.Parent.Research)
local Avatar = require(script.Parent.Avatar)
local Bonds = require(script.Parent.Bonds)

local Cards = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local PAPER = "EDEBF0"
local MOST = 2 -- objects on a floor
local STRAY = 0.4 -- how often a floor with nothing of its own has something that belongs somewhere else
local rng = Random.new()

local function note(pl, text) Net.FX:FireClient(pl, "pester", { player = pl, lines = { { handle = "SYLLADEX", initials = "CARD", color = "1A7A80", text = text } } }) end
local function busy(pl) return pl:GetAttribute("Run") or pl:GetAttribute("Match") end

------------------------------------------------------------------ finding
local function give(pl, id) -- true the first time
	local p = Data.get(pl)
	if not p or K.has(p, id) then return false end
	p.Cards[id] = true
	Data.push(pl) -- client/Album sees the new card in it and shows it
	return true
end
local function lay(run, id, at)
	local c, put = K.list[id], Research.put
	local m = Instance.new("Model")
	m.Name = "Card_" .. id
	put.stand(at, "40DDE2", m)
	Things.build(id, CF(at + V(0, 2.9, 0)) * A(0, rng:NextNumber(-0.6, 0.6), 0), m, 1.15)
	local grab = put.part(V(2, 2, 2), CF(at + V(0, 2.6, 0)), PAPER, "SmoothPlastic", m, 1)
	grab.Name = "Look"
	put.prompt(grab, "Captchalogue", c.name, 9, function(pl)
		if not run.players[pl] then return end
		if give(pl, id) then note(pl, c.name .. ". " .. c.note) else Data.toast(pl, "ALREADY IN YOUR ALBUM", "40DDE2") end
		for other in run.players do if other.Parent and Data.get(other) and not K.has(Data.get(other), id) then return end end
		m:Destroy() -- everybody here has it
	end)
	m.Parent = run.floor.model
end
function Cards.wanted(run) -- what somebody here still lacks, from this place first, in any order
	local here, stray = {}, {}
	for id, c in K.list do
		if c.page ~= "objects" then continue end
		local lacking = false
		for pl in run.players do
			local p = pl.Parent and Data.get(pl)
			lacking = lacking or p ~= nil and not K.has(p, id)
		end
		if lacking then table.insert(table.find(c.at, run.fid) and here or stray, id) end
	end
	table.sort(here) table.sort(stray)
	rng:Shuffle(here)
	if #here == 0 and #stray > 0 and rng:NextNumber() < STRAY then here = { stray[rng:NextInteger(1, #stray)] } end
	for i = #here, MOST + 1, -1 do here[i] = nil end
	return here
end
Research.listen("furnish", function(run, _, taken)
	if run.obj == "boss" or run.obj == "rest" then return end
	for _, id in Cards.wanted(run) do
		local at = Research.put.clearing(run, taken)
		if at then lay(run, id, at) end
	end
end)

------------------------------------------------------------------ the alchemiter
local function pay(pl, id, cost)
	local p, c = Data.get(pl), K.list[id]
	if K.has(p, id) then return false, "You have the " .. c.name .. " already." end
	if p.Grist < cost then return false, string.format("%s takes %d grist. You have %d.", c.name, cost, p.Grist) end
	p.Grist -= cost
	give(pl, id)
	task.spawn(Data.save, pl)
	return true, "You make " .. c.name .. ".", id
end
local NOTHING = { "The alchemiter hums, and wants two million of a grist nobody has heard of. You decide against it.", "What comes up on the screen has too many handles. You press CANCEL.",
	"It would work, but only as a hat for somebody with no head.", "It makes a noise like a disappointed uncle and gives the cards back.", "It could be made. It should not be made." }
function Cards.make(pl, parts)
	local p = Data.get(pl)
	if busy(pl) then return false, "There's no alchemiter here." end
	if type(parts) ~= "table" or #parts ~= 3 and #parts ~= 5 then return false, "Put in two cards or three." end
	local clean = {}
	for i = 1, #parts do
		local v = parts[i]
		if i % 2 == 0 then
			if v ~= "&&" and v ~= "||" then return false, "&& or ||, nothing else." end
		elseif type(v) ~= "string" or not K.list[v] or not K.has(p, v) then return false, "You haven't got that card." end
		clean[i] = v
	end
	local id = K.result(clean)
	if not id then return false, NOTHING[rng:NextInteger(1, #NOTHING)] end
	return pay(pl, id, K.cost(id))
end
function Cards.type(pl, code)
	if busy(pl) then return false, "There's no alchemiter here." end
	if type(code) ~= "string" or #code ~= 8 then return false, "A code is eight characters." end
	if code == "00000000" then return true, Bonds.secret(pl, "generic") and "A small green cube comes out. It is perfectly generic." or "Another cube. You put it with the other one." end
	local id = K.fromCode(code)
	if not id then return false, "The card comes out with holes in it. They don't mean anything." end
	if not K.copies(id) then return false, "It's a real code, but it isn't for something you can make." end
	return pay(pl, id, K.copyCost(id))
end

------------------------------------------------------------------ worn and carried
function Cards.wear(pl, id) -- on, or off again
	local p = Data.get(pl)
	local c = type(id) == "string" and K.list[id]
	if not (c and c.trinket and K.has(p, id)) then return false, "You haven't got that trinket." end
	if busy(pl) then return false, "Leave your session first." end
	local i = table.find(p.Trinkets, id)
	if i then
		table.remove(p.Trinkets, i)
		Data.push(pl)
		return true, "Put away."
	end
	for k, other in p.Trinkets do -- one to a place: it takes the other one's
		if K.list[other] and K.list[other].trinket.on == c.trinket.on then
			p.Trinkets[k] = id
			Data.push(pl)
			return true, "Worn in place of " .. K.list[other].name .. "."
		end
	end
	if #p.Trinkets >= K.SLOTS then return false, "You can wear " .. K.SLOTS .. ". Take one off first." end
	table.insert(p.Trinkets, id)
	Data.push(pl)
	return true, "Worn from the start of every session."
end
function Cards.wield(pl, id) -- the same again puts their own back
	local p = Data.get(pl)
	local c = type(id) == "string" and K.list[id]
	if not (c and c.weapon and K.has(p, id)) then return false, "You haven't got that weapon." end
	if busy(pl) then return false, "Leave your session first." end
	if pl:GetAttribute("Transforming") then return false, "Still transforming." end
	local on = p.Looks[c.weapon] ~= id
	p.Looks[c.weapon] = on and id or nil
	if p.Selected == c.weapon then Avatar.apply(pl) end
	Data.push(pl)
	local who = Characters.list[c.weapon].name:match("^%S+")
	return true, on and who .. " carries the " .. c.name .. " now." or who .. " has the usual one back."
end
Research.listen("arm", function(pl) -- a session is starting (Runs)
	local p = Data.get(pl)
	if not p then return end
	local places, n = {}, 0
	for _, id in p.Trinkets do
		local c = K.list[id]
		if c and c.trinket and K.has(p, id) and not places[c.trinket.on] and n < K.SLOTS then
			places[c.trinket.on] = true
			n += 1
			Data.boons(pl)[K.boon(p, id)] = 1
		end
	end
end)

------------------------------------------------------------------ what a page pays
function Cards.claim(pl, page)
	local p, ok = Data.get(pl), false
	for _, d in K.pages do ok = ok or d.id == page end
	if not ok then return false, "There's no such page." end
	local sum, step = K.owed(p, page)
	if sum == 0 then return false, "Nothing to collect here yet." end
	p.CardPay[page] = step
	Data.addGrist(pl, sum)
	task.spawn(Data.save, pl)
	return true, "+" .. sum .. " grist."
end

Cards.give, Cards.shared = give, K
return Cards
