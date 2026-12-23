--[[ What sets a God Tier apart in a session: one trait each (shared/Ascents `trait` tells the player), and once per session they get up again.
A God Tier only stays dead if the death was heroic or just (05530); being hit by an underling is neither.
Sessions only: a strife between players is even on purpose, so nothing here happens in one. Combat calls these; none of it is known there. ]]

local Net = require(game:GetService("ReplicatedStorage").Shared.Net)
local Combat = require(script.Parent.Combat)
local Data = require(script.Parent.Data)

local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local GodTier = {}
local risen = setmetatable({}, { __mode = "k" }) -- player -> the session they got up in

local function who(pl) -- whose God Tier they are, in a session
	local c = pl.Character
	return c and c:GetAttribute("Form") == "GT" and pl:GetAttribute("Run") and not pl:GetAttribute("Match") and c:GetAttribute("CharId") or nil
end

-- A blow about to land: how much harder it hits, and whether it was a critical one.
local BLOW = {}
function BLOW.rose(pl, e, st, mult, crit) -- her first on anybody
	e.foreseen = e.foreseen or {}
	if e.foreseen[pl] then return mult, crit end
	e.foreseen[pl] = true
	return crit and mult or mult * (1.5 + Data.mod(pl, "critMult")), true
end
function BLOW.jade(pl, e, st, mult, crit, root) return mult * (1 + 0.25 * math.clamp(((e.root.Position - root.Position) * FLAT).Magnitude / 60, 0, 1)), crit end
function BLOW.roxy(pl, e, st, mult, crit)
	local t = os.clock()
	local quiet = t - (st.quietT or 0) > 3
	st.quietT = t
	if quiet then Combat.fx("gift", { id = "roxy", pos = e.root.Position }) end
	return quiet and mult * 1.5 or mult, crit
end
function BLOW.dirk(pl, e, st, mult, crit) return e.hum.Health < e.hum.MaxHealth * 0.25 and mult * 1.25 or mult, crit end
function BLOW.vriska(pl, e, st, mult, crit)
	st.eighth = (st.eighth or 0) % 8 + 1
	if st.eighth < 8 then return mult, crit end
	Combat.fx("gift", { id = "vriska", pos = e.root.Position })
	return mult * 2, crit
end
function Combat.gift(pl, e, opts, st, mult, crit)
	if opts.proc or opts.echo or e.dummyImmune then return mult, crit end
	local id = who(pl)
	local f, root = id and BLOW[id], Combat.rootOf(pl)
	if f and root then return f(pl, e, st, mult, crit, root) end
	return mult, crit
end

-- A foe one of them has just beaten.
local BEAT = {}
function BEAT.jane(pl, e)
	local root = Combat.rootOf(pl)
	if not root or e.dummy then return end
	for _, o in Combat.playersNear(root.Position, 40) do
		local r, h = Combat.rootOf(o)
		if r and Combat.sameSide(pl, o) and h.Health < h.MaxHealth then
			h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.04)
			Combat.fx("gift", { id = "jane", pos = r.Position })
		end
	end
end
function BEAT.aradia(pl, e)
	local at, best, near = e.root.Position, nil, 16
	for _, o in Combat.enemiesNear(at, 16, pl) do
		local d = (o.root.Position - at).Magnitude
		if o ~= e and d < near + o.radius then best, near = o, d end
	end
	if not best then return end
	local dmg = math.clamp(e.def.dmg * (e.dmgScale or 1) * 1.5, 8, 60)
	Combat.fx("gift", { id = "aradia", pos = at, to = best.root.Position })
	task.delay(0.35, function() if best.alive and best.root.Parent then Combat.damageEnemy(best, dmg, pl.Parent and pl or nil, { proc = true, knock = 20, dir = best.root.Position - at }) end end)
end
function Combat.beaten(pl, e)
	local f = BEAT[who(pl)]
	if f then f(pl, e) end
end

local DODGE = {}
function DODGE.john(pl, st, root)
	Combat.fx("gift", { id = "john", pos = root.Position })
	for _, e in Combat.enemiesNear(root.Position, 11, pl) do
		if not e.def.boss then
			local d = (e.root.Position - root.Position) * FLAT
			e.root.AssemblyLinearVelocity = (d.Magnitude > 0.1 and d.Unit or V(0, 0, 1)) * 60 + V(0, 22, 0)
			e.stunUntil = math.max(e.stunUntil, os.clock() + 0.4)
		end
	end
end
function DODGE.dave(pl, st)
	local t, any = os.clock(), false
	for slot, untilT in st.cds do
		if untilT > t then
			any = true
			st.cds[slot] = untilT - 1
			Net.FX:FireClient(pl, "cdcut", { slot = slot, by = 1 })
		end
	end
	if any then Combat.fx("gift", { id = "dave", pos = Combat.rootOf(pl).Position }) end
end
function Combat.dodged(pl, st, root)
	local f = DODGE[who(pl)]
	if f then f(pl, st, root) end
end

table.insert(Combat.damageHooks, function(pl, amount, hum)
	local id = who(pl)
	if id == "roxy" then Combat.state(pl).quietT = os.clock() end
	return id == "jake" and hum.Health < hum.MaxHealth / 3 and amount * 0.75 or amount
end)

-- They would have died just now. True if they didn't.
function Combat.rise(pl, st, root, hum)
	local id = who(pl)
	if not id or risen[pl] == pl:GetAttribute("Run") then return false end
	risen[pl] = pl:GetAttribute("Run")
	st.iframe = os.clock() + 2.5
	hum.Health = hum.MaxHealth * 0.5
	Combat.fx("godrise", { char = pl.Character, id = id })
	for _, e in Combat.enemiesNear(root.Position, 16, pl) do -- room to stand up in
		if not e.def.boss then e.root.AssemblyLinearVelocity = ((e.root.Position - root.Position) * FLAT + V(0.01, 0, 0)).Unit * 55 + V(0, 20, 0) end
	end
	return true
end
function GodTier.spent(pl) return risen[pl] ~= nil and risen[pl] == pl:GetAttribute("Run") end

return GodTier
