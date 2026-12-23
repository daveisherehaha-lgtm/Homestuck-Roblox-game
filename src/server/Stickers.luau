--[[ Stickers (shared/Stickers has the rules, and the list, which is the artists'): getting them, the four to hand, the ones on a profile, and using one.
A client only ever names a sticker. Whether it is theirs, whether it is to hand and whether they have waited is decided here, and only people near enough
to see it are told. Nothing here touches a fight. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local K = require(Shared.Stickers)
local Data = require(script.Parent.Data)
local Runs = require(script.Parent.Runs)

local Stickers = {}

function Stickers.give(pl, id) -- the way in for anything that hands one out: an event, a scene, the admin panel. False if it's nobody's or they have it
	local p = Data.get(pl)
	if not p or not K.list[id] or K.has(p, id) then return false end
	p.Stickers = p.Stickers or {}
	p.Stickers[id] = os.time()
	p.Quick = p.Quick or {}
	if #K.quick(p) < K.QUICK then table.insert(p.Quick, id) end -- the first few are to hand at once: nobody has to find a window to use one
	Net.FX:FireClient(pl, "stickernew", { id = id })
	Data.pushSoon(pl)
	return true
end
function Stickers.check(pl) -- anything they have earned since last time
	local p = Data.get(pl)
	if not p then return end
	for _, d in K.LIST do if not K.has(p, d.id) and K.earned(p, d) then Stickers.give(pl, d.id) end end
end

function Stickers.hand(pl, id) -- to hand, or put back
	local p = Data.get(pl)
	if not p or type(id) ~= "string" or not K.has(p, id) then return false, "You haven't got that one." end
	local now = K.quick(p)
	local at = table.find(now, id)
	if at then table.remove(now, at) elseif #now >= K.QUICK then return false, "Four to hand. Put one back first." else table.insert(now, id) end
	p.Quick = now
	Data.push(pl)
	return true
end
function Stickers.stick(pl, id, spot) -- on their profile: into a place, or off it. No place named: the first free one, or off if it's on there
	local p = Data.get(pl)
	if not p or type(id) ~= "string" or not K.has(p, id) then return false, "You haven't got that one." end
	local now, was = K.shown(p), nil
	for i, x in now do if x == id then was = i end end
	if spot == nil then
		if not was then for i = 1, K.SPOTS do if not now[tostring(i)] then spot = i break end end end
		if not was and not spot then return false, "Six on a page. Take one off first." end
	elseif type(spot) ~= "number" or spot % 1 ~= 0 or spot < 1 or spot > K.SPOTS then
		return false, "There's no such place."
	end
	if was then now[was] = nil end
	if spot and was ~= tostring(spot) then now[tostring(spot)] = id end
	p.Face = p.Face or {}
	p.Face.stickers = now
	Data.push(pl)
	return true
end

local last = setmetatable({}, { __mode = "k" }) -- player -> when they last used one
function Stickers.use(pl, id)
	local p, char = Data.get(pl), pl.Character
	local hum, root = char and char:FindFirstChildOfClass("Humanoid"), char and char.PrimaryPart
	if not p or type(id) ~= "string" or not table.find(K.quick(p), id) then return false, "That one isn't to hand." end
	if not hum or hum.Health <= 0 or not root then return false end
	local run = Runs.get(pl)
	local boss = run ~= nil and run.boss ~= nil and run.boss.alive or pl:GetAttribute("Match") ~= nil -- somebody is trying to read a fight
	local t = os.clock()
	if t - (last[pl] or -99) < (boss and K.BOSS_WAIT or K.WAIT) then return false, "Give the last one a moment." end
	last[pl] = t
	local d = { char = char, id = id, small = boss or nil }
	for _, o in Players:GetPlayers() do
		local at = o.Character and o.Character.PrimaryPart
		if o == pl or at and (at.Position - root.Position).Magnitude < K.HEAR then Net.FX:FireClient(o, "sticker", d) end
	end
	return true
end

function Stickers.build()
	if not K.live() then return end -- none drawn yet: nothing to look for
	task.spawn(function()
		while true do
			task.wait(5)
			for _, pl in Players:GetPlayers() do Stickers.check(pl) end
		end
	end)
end

return Stickers
