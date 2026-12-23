--[[ Skins on the server: buying one, putting one on, and what a whole collection gives (shared/Skins says what there is). The client only ever asks by
name; the price, what has to be earned first, the holiday and whose it is are all decided here. Looks only. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local K = require(Shared.Skins)
local Shop = require(Shared.Shop)
local Data = require(script.Parent.Data)
local Avatar = require(script.Parent.Avatar)
local Runs = require(script.Parent.Runs)
local Pvp = require(script.Parent.Pvp)

local Skins = {}

local function first(who) return Characters.list[who].name:match("^%S+") end
local function busy(pl) return Runs.get(pl) or Pvp.inMatch(pl) or Avatar.trial[pl] end

function Skins.buy(pl, id)
	local p, d = Data.get(pl), type(id) == "string" and K.list[id]
	if not p or not d then return false, "There's no such thing." end
	if K.has(p, id) then return false, "That's yours already." end
	if not d.cost then return false, d.get.text end
	local why = K.where(p, id)
	if why then return false, why end
	if not p.Owned[d.who .. "_O"] then return false, "Alchemize " .. first(d.who) .. " first." end
	local price = K.price(id)
	if p.Grist < price then return false, string.format("That's %d grist. You have %d.", price, p.Grist) end
	Data.addGrist(pl, -price)
	p.Skins[id] = true
	Data.push(pl)
	task.spawn(Data.save, pl)
	return true, d.name .. " is yours."
end

function Skins.dress(pl, who, id) -- id: a skin, or nil for their usual clothes
	local p = Data.get(pl)
	if not p or type(who) ~= "string" or not Characters.list[who] then return false, "Unknown character." end
	if id ~= nil then
		local d = type(id) == "string" and K.list[id]
		if not d or d.who ~= who then return false, "That isn't theirs." end
		if not K.has(p, id) then return false, "You haven't got that one." end
	end
	if busy(pl) then return false, "Leave your session first." end
	if pl:GetAttribute("Transforming") then return false, "Still transforming." end
	p.Wear[who] = id
	if p.Selected == who and pl.Character then task.spawn(Avatar.apply, pl) end
	Data.push(pl)
	return true, id and first(who) .. " is wearing it." or first(who) .. " is in the usual clothes."
end

function Skins.plate(pl, id) -- collect a whole collection's grist and its plate; after that, put the plate on or take it off
	local p, d = Data.get(pl), type(id) == "string" and K.plates[id]
	if not p or not d then return false, "There's no such plate." end
	if d.own and not K.gotPlate(p, id) then return false, "There's no such plate." end
	if d.mastery and not K.gotPlate(p, id) then return false, "That's for the fifth level of " .. first(d.mastery) .. "'s mastery." end
	if not K.gotPlate(p, id) then
		if not K.whole(p, id) then return false, string.format("%d of %d so far.", K.count(p, d.ids), #d.ids) end
		p.SkinPay[id] = true
		p.Plate = id
		Data.addGrist(pl, d.pay * #d.ids)
		task.spawn(Data.save, pl)
		if pl.Character and not pl:GetAttribute("Transforming") and not busy(pl) then Avatar.apply(pl) end
		return true, string.format("+%d grist, and a plate for your name.", d.pay * #d.ids)
	end
	if busy(pl) then return false, "Leave your session first." end
	if pl:GetAttribute("Transforming") then return false, "Still transforming." end
	p.Plate = p.Plate ~= id and id or nil
	Avatar.apply(pl)
	Data.push(pl)
	return true, p.Plate and "On your name." or "Taken off."
end

------------------------------------------------------------------ outfits: who, in what, with which plate, kept under a number to put on again
function Skins.keep(pl, n)
	local p = Data.get(pl)
	if not p or type(n) ~= "number" or n % 1 ~= 0 or n < 1 or n > Shop.slots(p) then return false, "There's no such slot." end
	local who = p.Selected
	local worn = K.worn(p, who)
	p.Outfits = p.Outfits or {}
	p.Outfits[tostring(n)] = { who = who, form = p.Form, skin = worn and worn.id or nil, plate = K.plated(p) and p.Plate or nil }
	Data.push(pl)
	return true, "Kept."
end
function Skins.wearOutfit(pl, n, select) -- select: server/Main's own way of becoming somebody, with all its refusals
	local p = Data.get(pl)
	local o = p and type(n) == "number" and n <= Shop.slots(p) and (p.Outfits or {})[tostring(n)]
	if not o or not Characters.list[o.who] then return false, "Nothing is kept there." end
	local skin = o.skin and K.list[o.skin] and K.list[o.skin].who == o.who and K.has(p, o.skin) and o.skin or nil
	local wore, plate = p.Wear[o.who], p.Plate
	p.Wear[o.who], p.Plate = skin, o.plate and K.plates[o.plate] and K.gotPlate(p, o.plate) and o.plate or nil
	local ok, m = select(pl, o.who, p.Owned[o.who .. "_" .. tostring(o.form)] and o.form or "O", true)
	if not ok then p.Wear[o.who], p.Plate = wore, plate end
	return ok, m
end

return Skins
