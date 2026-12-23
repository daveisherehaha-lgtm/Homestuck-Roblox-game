--[[ Skins on the server: buying one, putting one on, and what a whole collection gives (shared/Skins says what there is). The client only ever asks by
name; the price, what has to be earned first, the holiday and whose it is are all decided here. Looks only. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local K = require(Shared.Skins)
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
	if not p.SkinPay[id] then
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

return Skins
