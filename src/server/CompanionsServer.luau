--[[ What each equipped companion actually does in combat. Visuals live on the client
(client/CompanionsClient) so movement is smooth; the effects are decided here. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Companions = require(Shared.Companions)
local Combat = require(script.Parent.Combat)
local Data = require(script.Parent.Data)

local CS = {}
local timers = {} -- [player] = { [compId] = nextTime }

local function equipped(player, id)
	local p = Data.get(player)
	return p and table.find(p.Equipped, id) ~= nil
end

local function act(player, comp, kind, pos)
	Combat.fx("compact", { player = player, comp = comp, kind = kind, pos = pos })
end

function CS.pickupRadius(player)
	return equipped(player, "salamander") and 20 or 10
end

-- Turtle: flat reduction. Becsprite: intercept big hits.
table.insert(Combat.damageHooks, function(player, amount, hum)
	if equipped(player, "turtle") then amount *= 0.82 end
	if equipped(player, "becsprite") and amount > hum.MaxHealth * 0.15 then
		local t = timers[player] or {}
		timers[player] = t
		if (t.becIntercept or 0) <= os.clock() then
			t.becIntercept = os.clock() + 20
			amount *= 0.35
			act(player, "becsprite", "guard")
		end
	end
	return amount
end)

function CS.equip(player, id)
	local p = Data.get(player)
	if not p or not Companions.list[id] or not p.Comps[id] then return false, "Locked." end
	if table.find(p.Equipped, id) then return false, "Already equipped." end
	if #p.Equipped >= Companions.MAX then return false, "Two companions at once. Unequip one first." end
	table.insert(p.Equipped, id)
	player:SetAttribute("Companions", table.concat(p.Equipped, ","))
	Data.push(player)
	return true, Companions.list[id].name .. " equipped."
end

function CS.unequip(player, id)
	local p = Data.get(player)
	local i = p and table.find(p.Equipped, id)
	if not i then return false, "Not equipped." end
	table.remove(p.Equipped, i)
	player:SetAttribute("Companions", table.concat(p.Equipped, ","))
	Data.push(player)
	return true, Companions.list[id].name .. " unequipped."
end

task.spawn(function()
	while true do
		task.wait(0.5)
		local t = os.clock()
		for _, player in Players:GetPlayers() do
			local p = Data.get(player)
			local root, hum = Combat.rootOf(player)
			if not p or not root then continue end
			if player:GetAttribute("Match") or player:GetAttribute("Visit") then continue end -- a Strife match is fought on equal terms: companions only watch
			local tm = timers[player] or {}
			timers[player] = tm
			local rung = Data.rung(player)
			for _, id in p.Equipped do
				if (tm[id] or 0) > t then continue end
				if id == "nannasprite" then
					tm[id] = t + 10
					for _, pl in Combat.playersNear(root.Position, 40) do
						local _, h = Combat.rootOf(pl)
						if h and h.Health < h.MaxHealth then h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.06) end
					end
					act(player, id, "heal")
				elseif id == "jaspersprite" then
					if hum.Health < hum.MaxHealth * 0.35 and (tm.nineLives or 0) <= t then
						tm.nineLives = t + 30
							hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.35)
						act(player, id, "burst")
					elseif hum.Health < hum.MaxHealth then
							hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.09)
						act(player, id, "heal")
					end
					tm[id] = t + 6
				elseif id == "davesprite" then
					local targets = Combat.enemiesNear(root.Position, 35)
					local best, bd = nil, math.huge
					for _, e in targets do
						local d = (e.root.Position - root.Position).Magnitude
						if not e.dummy and d < bd then best, bd = e, d end
					end
					if not best and targets[1] then best = targets[1] end
					if best then
						tm[id] = t + 3
						act(player, id, "strike", best.root.Position)
						task.delay(0.3, function()
							Combat.damageEnemy(best, 20 * (1 + (rung - 1) * 0.04), nil)
						end)
					end
				elseif id == "lilcal" then
					local near = Combat.enemiesNear(root.Position, 30)
					if #near > 0 then
						tm[id] = t + 12
						local calPos = root.Position + root.CFrame.RightVector * 4
						for _, e in near do
							if not e.def.boss then e.tauntPos, e.tauntUntil = calPos, t + 6 end
						end
						act(player, id, "taunt", calPos)
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(pl) timers[pl] = nil end)

return CS

