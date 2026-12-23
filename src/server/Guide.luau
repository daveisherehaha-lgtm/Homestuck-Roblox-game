--[[ The first steps (shared/Objectives): counts the presses and the windows a new player tries, pays once when all of it is done, and keeps what is pinned.
Somebody who had played before there were first steps starts with them put away (Data.load); GOALS can bring them back. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local O = require(Shared.Objectives)
local Data = require(script.Parent.Data)
local Combat = require(script.Parent.Combat)
require(script.Parent.Ascents) -- it sets Combat.onAct, and this goes round it

local Guide = {}
local WINDOWS = { characters = true, album = true, goals = true } -- the parts a client may report: looking at something

function Guide.count(pl, id)
	local p = Data.get(pl)
	local most = O.counted[id]
	if not p or not most or not O.guiding(p) then return end
	local n = p.Guide.n
	if (n[id] or 0) >= most then return end
	n[id] = (n[id] or 0) + 1
	Data.push(pl)
end

local was = Combat.onAct
Combat.onAct = function(pl, kind)
	if was then was(pl, kind) end
	Guide.count(pl, kind)
end

function Guide.ask(pl, what)
	local p = Data.get(pl)
	if WINDOWS[what] then Guide.count(pl, what) return true end
	if what == "off" then p.Guide.off = true
	elseif what == "on" then p.Guide.off, p.Guide.n = nil, {}
	elseif what == "collect" then
		if O.step(p) then return false, "Not finished yet." end
		p.Guide.off = true
		if not p.Guide.paid then
			p.Guide.paid = true
			Data.addGrist(pl, O.PAY)
			Data.toast(pl, "FIRST STEPS DONE · +" .. O.PAY .. " GRIST", "A6FF45")
			task.spawn(Data.save, pl)
		end
	else return false, "Unknown." end
	Data.push(pl)
	return true
end

function Guide.pin(pl, key) -- the same line again takes it off
	local p = Data.get(pl)
	if type(key) ~= "string" or #key > 40 or not O.find(p, key) then return false, "That one is over." end
	p.Pin = p.Pin ~= key and key or nil
	Data.push(pl)
	return true, p.Pin and "Pinned." or "Taken off."
end

return Guide
