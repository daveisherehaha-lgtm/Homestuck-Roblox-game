--[[ Persistent profiles. All currency changes happen here, server-side only.
A save belongs to one visit at a time. Loading writes a `_lock` into it, every save renews the lock and the last one takes
it out. A server that finds somebody else's lock waits, and a save whose lock is no longer ours is never written, so two
servers can't undo or copy each other's progress. ]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Companions = require(Shared.Companions)
local Progress = require(Shared.Progress)
local Prefs = require(Shared.Prefs)
local Research = require(Shared.Research)
local FoeFiles = require(Shared.FoeFiles)
local Ancestors = require(Shared.Ancestors)
local Mastery = require(Shared.Mastery)

local Data = {}
local profiles = {}
local real = {} -- player -> their own profile, while the one in `profiles` is a copy to test with (Data.shield)
-- what each player did this session, for the results screen. Runs starts a fresh one per session.
local tallies = setmetatable({}, { __mode = "k" })
function Data.newTally(player) tallies[player] = { grist = 0, xp = 0, kills = 0, dmg = 0, falls = 0 } end
function Data.tally(player, key, n)
	local t = tallies[player]
	if t and key then t[key] += n end
	return t
end

local store
local okStore = pcall(function()
	store = DataStoreService:GetDataStore("HS_Profiles_v1")
end)
if not okStore then warn("[Data] DataStore unavailable (publish the place and enable API access). Progress won't save.") end

local function default()
	return {
		Grist = 0, XP = 0, Kills = 0, FloorsCleared = 0, KingDefeated = false,
		Owned = { john_O = true, rose_O = true, dave_O = true, jade_O = true },
		Comps = { nannasprite = true }, Equipped = { "nannasprite" }, Follow = "Close",
		Selected = "john", Form = "O", Clears = {}, Lore = {}, Secrets = {}, Memories = {}, Adventure = {}, Bonds = {}, White = {}, Ghosts = {}, BondPay = 0, Crew = {}, Exiles = {}, Training = {}, Bots = { best = 0 }, Discoveries = {}, Files = {}, Ascent = {}, Foes = {}, Anc = {},
		Cards = {}, Trinkets = {}, Looks = {}, CardPay = {}, -- shared/Cards
		Skins = {}, Wear = {}, SkinPay = {}, -- shared/Skins
		Mastery = {}, -- shared/Mastery
		Stickers = {}, Quick = {}, -- shared/Stickers
		Badges = {}, Face = {}, Outfits = {}, -- shared/Social. Week and Holiday are made when they begin
		Guide = { n = {} }, -- shared/Objectives
		Reverie = { best = {}, day = {}, par = {} }, -- server/Reverie
		Upgrades = {}, Stats = {}, Miles = {}, Daily = { day = 0, prog = {}, claimed = {} }, Depth = 1, PickDepth = 1,
	}
end

local function daily(p) -- today's goals; yesterday's progress is dropped the first time anyone looks
	if p.Daily.day ~= Progress.today() then p.Daily = { day = Progress.today(), prog = {}, claimed = {} } end
	return p.Daily
end

local AUTOSAVE = 120
local STALE = AUTOSAVE * 3 -- a lock nobody has renewed for this long belongs to a server that crashed
local WAIT = 40 -- how long to wait for another server to finish its last save
local writing = 0 -- saves on their way out; closing waits for them

local function update(player, change) -- one UpdateAsync, tried three times. `change` may run more than once and must not yield.
	local err
	for try = 1, 3 do
		local ok, res = pcall(store.UpdateAsync, store, "u" .. player.UserId, change)
		if ok then return true, res end
		err = res
		if try < 3 then task.wait(2 ^ try / 2) end
	end
	warn("[Data] store failed for", player.Name, err)
	return false
end
local function lockOf(id) return { id = id, t = os.time() } end
local function claim(player, id) -- "ok" and the save, "busy" while another server has it, or "failed"
	local busy
	local ok, res = update(player, function(old)
		old = old or {}
		local lock = old._lock
		-- Studio takes the save over at once: a stopped playtest doesn't always get to let go of it
		busy = lock ~= nil and lock.id ~= id and os.time() - lock.t < STALE and not RunService:IsStudio()
		if busy then return nil end
		old._lock = lockOf(id)
		return old, { player.UserId }
	end)
	if not ok then return "failed" end
	return busy and "busy" or "ok", res
end
local function letGo(player, id) -- gives the save back unchanged
	update(player, function(old)
		if not old or not old._lock or old._lock.id ~= id then return nil end
		old._lock = nil
		return old, { player.UserId }
	end)
end

function Data.load(player)
	local p = default()
	if store then
		local id = HttpService:GenerateGUID(false) -- one per visit, so coming straight back waits for the last visit's save too
		local t0 = os.clock()
		local state, res = claim(player, id)
		while state == "busy" and player.Parent and os.clock() - t0 < WAIT do
			task.wait(4)
			state, res = claim(player, id)
		end
		if state == "busy" then
			player:Kick("Your progress is still being saved on another server. Nothing is lost: come back in a few minutes.")
			return
		elseif state == "ok" then
			for k, v in res do p[k] = v end
			if not res.Guide and (p.Kills > 0 or p.FloorsCleared > 0) then p.Guide.off = true end -- they know how this goes (server/Guide)
			p._lock = id
			for key in table.clone(p.Owned) do -- characters that have left the roster
				if not Characters.form(key:match("^(.-)_(%a+)$")) then p.Owned[key] = nil end
			end
			for id in table.clone(p.Files) do if not Research.files[id] then p.Files[id] = nil end end
			for id in table.clone(p.Ascent) do if not Characters.form(id, "GT") then p.Ascent[id] = nil end end
			for id in table.clone(p.Foes) do if not FoeFiles.files[id] then p.Foes[id] = nil end end
			if not (Research.files[p.Track or ""] or FoeFiles.of(p.Track) or Ancestors.of(p.Track)) then p.Track = nil end
			if not (Mastery.titled(p.Title) or Research.files[p.Title or ""] or FoeFiles.of(p.Title) or Ancestors.of(p.Title)) then p.Title = nil end
			for id in table.clone(p.Anc) do if not Ancestors.list[id] then p.Anc[id] = nil end end
			if p.Heirloom and not Ancestors.list[p.Heirloom] then p.Heirloom = nil end
			if not p.Owned[p.Selected .. "_" .. p.Form] then p.Selected, p.Form = "john", "O" end
			if not player.Parent then letGo(player, id) end
		else -- never overwrite a save we failed to read
			p._noSave = true
			warn("[Data] load failed for", player.Name, "- this session will not save")
		end
	else
		p._noSave = true
	end
	if not player.Parent then return end -- left while it was loading: kept, it would never be released, and autosave would write it over newer progress
	profiles[player] = p
	daily(p)
	Data.checkUnlocks(player, true)
	return p
end

-- settings and key bindings: whatever the client sends is cleaned down to known values before it is kept
function Data.setPrefs(player, prefs) profiles[player].Prefs = Prefs.clean(prefs) end

function Data.get(player)
	return profiles[player]
end

local function bare(p) -- a copy without the fields that are only for this server
	local copy = table.clone(p)
	copy._noSave, copy._lock = nil, nil
	return copy
end
function Data.save(player, last)
	local p = real[player] or profiles[player]
	if not p or p._noSave or not store then return false end
	local lost
	writing += 1
	local wrote = update(player, function(old)
		lost = not old or not old._lock or old._lock.id ~= p._lock
		if lost then return nil end
		local copy = bare(p) -- taken here, so what is written is never older than what it replaces
		copy._lock = not last and lockOf(p._lock) or nil
		return copy, { player.UserId }
	end)
	writing -= 1
	if lost and not last and (real[player] or profiles[player]) == p and not p._noSave then
		p._noSave = true
		warn("[Data]", player.Name, "is playing on another server now; this one stops saving")
		player:Kick("Your progress was opened on another server, so this one stopped saving it.")
	end
	return wrote and not lost -- whether it is safely in the store
end

-- A Studio playtest of the Roblox place itself: the saves are real there and the purchases are not, so server/Shop gives and counts nothing. A test copy has no saves, and goes through with it.
function Data.pretend(player)
	local p = real[player] or profiles[player]
	return RunService:IsStudio() and p ~= nil and not p._noSave
end

-- Something somebody paid for (server/Shop): n grist, or 0 for a donation, and the Robux it was, which the board of spenders counts. True only once it is in the store: until then Roblox is told "not yet" and asks again, and the receipt kept beside the
-- grist sees to it that it is paid once. It goes into the real save, also while a test is on. Yields. Second result: whether it was new.
function Data.paid(player, receipt, n, robux)
	local p = real[player] or profiles[player]
	local studio = RunService:IsStudio() -- a test copy: nothing is saved there, and nothing is charged
	if not p or p._noSave and not studio then return false end
	p.Paid = p.Paid or {}
	local new = not table.find(p.Paid, receipt)
	if new then
		table.insert(p.Paid, receipt)
		if #p.Paid > 100 then table.remove(p.Paid, 1) end
		p.Grist += n
		p.Spent = (p.Spent or 0) + math.max(0, math.floor(robux or 0))
		if real[player] then profiles[player].Grist += n end
		Data.push(player)
	end
	return Data.save(player) or studio and p._noSave == true, new
end

function Data.release(player)
	Data.save(player, true)
	profiles[player], real[player] = nil, nil
end

------------------------------------------------------------------ the test shield (server/Owner)
-- While it is up a player goes on with a copy of their profile. Everything a test pays, unlocks or counts lands in the copy; what is saved, and
-- what the boards read, is the profile from before. Taking it down throws the copy away.
local function deep(t) local o = {} for k, v in t do o[k] = type(v) == "table" and deep(v) or v end return o end
function Data.shielded(player) return real[player] ~= nil end
function Data.real(player) return real[player] or profiles[player] end
function Data.shield(player, on)
	if not profiles[player] or (real[player] ~= nil) == on then return false end
	if on then
		real[player] = profiles[player]
		profiles[player] = deep(profiles[player])
	else
		profiles[player], real[player] = real[player], nil
	end
	Data.push(player)
	return true
end

function Data.rung(player)
	local p = profiles[player]
	return p and Content.rung(p.XP) or 1
end

function Data.push(player)
	local p = profiles[player]
	if not p then return end
	daily(p)
	local snap = bare(p)
	snap.Rung = Content.rung(p.XP)
	snap.Saving = not p._noSave
	snap.Shield = real[player] ~= nil
	Net.State:FireClient(player, "profile", snap)
end

local soon = setmetatable({}, { __mode = "k" })
function Data.pushSoon(player) -- for things that change many times a minute
	if soon[player] then return end
	soon[player] = true
	task.delay(2, function() soon[player] = nil if player.Parent then Data.push(player) end end)
end

local function toast(player, text, color, small)
	Net.FX:FireClient(player, "toast", { text = text, color = color, small = small })
end
Data.toast = toast
function Data.news(player, text, color, small) -- nothing to do with the fight they are in: it waits until the floor is done (client/Kit held)
	Net.FX:FireClient(player, "toast", { text = text, color = color, small = small, later = true })
end

------------------------------------------------------------------ bonuses: permanent upgrades plus this session's boons
local boons = setmetatable({}, { __mode = "k" }) -- player -> { [boonId] = count }
function Data.boons(player)
	boons[player] = boons[player] or {}
	return boons[player]
end
function Data.clearBoons(player) boons[player] = nil end

function Data.mod(player, key)
	local p, n = profiles[player], 0
	for id, level in p and p.Upgrades or {} do
		local u = Progress.upgrades[id]
		if u and u.mod == key then n += u.per * level end
	end
	for id, c in boons[player] or {} do n += (Progress.boons[id].mods[key] or 0) * c end
	return n
end

function Data.speed(player) return 18 * (1 + Data.mod(player, "speed")) end
function Data.maxHealth(player) return 100 + (Data.rung(player) - 1) * 6 + Data.mod(player, "hp") end
function Data.refreshBody(player, heal) -- after anything that changes health or speed
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local gained = Data.maxHealth(player) - hum.MaxHealth
	hum.MaxHealth += gained
	hum.Health = heal and hum.MaxHealth or math.clamp(hum.Health + math.max(gained, 0), 1, hum.MaxHealth)
	hum.WalkSpeed = Data.speed(player)
	local base = hum:GetAttribute("JumpBase") or hum.JumpHeight
	hum:SetAttribute("JumpBase", base)
	hum.JumpHeight = base * (1 + Data.mod(player, "jump"))
end

-- Count something towards goals. Kills, floors and wins have their own lifetime totals; the rest live in Stats.
local OWN_TOTAL = { kills = true, floors = true, wins = true }
function Data.bump(player, stat, n)
	local p = profiles[player]
	if not p then return end
	n = n or 1
	if not OWN_TOTAL[stat] then p.Stats[stat] = (p.Stats[stat] or 0) + n end
	if Data.onBump then Data.onBump(player, stat, n) end -- set by Research
	local d = daily(p)
	local was = d.prog[stat] or 0
	d.prog[stat] = was + n
	for _, q in Progress.daily(d.day) do
		if q.stat == stat and was < q.n and was + n >= q.n then Data.news(player, "GOAL COMPLETE: " .. q.text .. ". Claim it in GOALS.", "3DA53D") end
	end
end

function Data.claim(player, kind, id)
	local p = profiles[player]
	daily(p)
	for _, g in Progress.goals(p) do
		if g.kind == kind and g.id == id then
			if not g.done then return false, "Not finished yet." end
			if kind == "daily" then p.Daily.claimed[id] = true else p.Miles[id] = g.step end
			Data.addGrist(player, g.reward)
			task.spawn(Data.save, player)
			return true, "+" .. g.reward .. " grist."
		end
	end
	return false, "Already claimed."
end

function Data.upgrade(player, id)
	local p = profiles[player]
	if type(id) ~= "string" or not Progress.upgrades[id] then return false, "Unknown upgrade." end
	local level = p.Upgrades[id] or 0
	local cost = Progress.upgradeCost(id, level)
	if not cost then return false, "Already at its best." end
	if p.Grist < cost then return false, "Not enough grist." end
	p.Grist -= cost
	p.Upgrades[id] = level + 1
	Data.refreshBody(player)
	Data.push(player)
	task.spawn(Data.save, player)
	return true, Progress.upgrades[id].name .. " is now level " .. (level + 1) .. "."
end

function Data.addGrist(player, n)
	local p = profiles[player]
	if not p then return end
	p.Grist = math.max(0, p.Grist + math.floor(n))
	if n > 0 then Data.tally(player, "grist", math.floor(n)) end
	Data.push(player)
end
function Data.earn(player, n) Data.addGrist(player, n * (1 + Data.mod(player, "grist"))) end -- grist found in a session

function Data.addXP(player, n)
	local p = profiles[player]
	if not p then return end
	local before = Content.rung(p.XP)
	p.XP += math.floor(n)
	Data.tally(player, "xp", math.floor(n))
	local after = Content.rung(p.XP)
	if after > before then
		local grist, opens = 0, {} -- every rung climbed pays (shared/Progress), and some open a God Tier
		for r = before + 1, after do grist += Progress.rungGrist(r) end
		for _, id in Characters.order do
			local c = Characters.list[id]
			if c.gtRung and c.gtRung > before and c.gtRung <= after then table.insert(opens, c.name:match("^%S+"):upper()) end
		end
		p.Grist += grist
		Data.tally(player, "grist", grist)
		Data.news(player, "ECHELADDER: climbed to rung " .. after .. "! +" .. grist .. " GRIST", "FFC94D")
		player:SetAttribute("Rung", after)
		Data.checkUnlocks(player)
		Data.refreshBody(player, true)
		Net.FX:FireClient(player, "levelup", { rung = after, from = before, grist = grist, opens = opens })
	end
	Data.push(player)
end


function Data.checkUnlocks(player, silent)
	local p = profiles[player]
	if not p then return end
	for _, id in Companions.order do
		local u = Companions.list[id].unlock
		if not p.Comps[id] then
			local ok = u.type == "free"
				or (u.type == "clear" and (p.Clears[u.floor] or 0) > 0)
				or (u.type == "runs" and p.FloorsCleared >= u.count)
				or (u.type == "rung" and Content.rung(p.XP) >= u.rung)
				or (u.type == "king" and p.KingDefeated)
				or (u.type == "secret" and p.Secrets[u.key])
				or (u.alt and p.Secrets[u.alt]) -- a second way in (server/Adventure)
			if ok then
				p.Comps[id] = true
				if not silent then
					Data.news(player, "COMPANION UNLOCKED: " .. Companions.list[id].name, Companions.rarityColor[Companions.list[id].rarity])
					Net.FX:FireClient(player, "companionUnlock", {
						id = id,
						name = Companions.list[id].name,
						rarity = Companions.list[id].rarity,
						color = Companions.rarityColor[Companions.list[id].rarity],
						desc = Companions.list[id].desc,
						ability = Companions.list[id].ability,
						line = Companions.list[id].lines[1],
					})
				end
			end
		end
	end
end

-- Purchase rules, kept pure so the self-check below can test them. Returns cost, or nil + reason.
local function buyCheck(p, id, form)
	local c = Characters.list[id]
	if not p or not c or (form ~= "O" and form ~= "GT") or not c.forms[form] then return nil, "Unknown character." end
	if p.Owned[id .. "_" .. form] then return nil, "Already owned." end
	if form == "GT" then return nil, "Nobody buys a God Tier. See their file." end -- server/Ascents gives them out
	if c.need and Progress.stat(p, c.need.stat) < c.need.n then return nil, c.need.text .. " first." end
	local lock = Research.lock(p, id, form)
	if lock then return nil, lock .. " first." end
	if p.Grist < c.price then return nil, "Not enough grist." end
	return c.price
end

-- Character purchase. Server validates everything.
function Data.buy(player, id, form)
	local p, c = profiles[player], Characters.list[id]
	local cost, err = buyCheck(p, id, form)
	if not cost then return false, err end
	p.Grist -= cost
	p.Owned[id .. "_" .. form] = true
	Data.push(player)
	task.spawn(Data.save, player)
	return true, c.name .. " alchemized."
end

do -- self-check of the purchase rules; errors at server start if a rule breaks
	local p = default()
	p.Grist = 5000
	local K = Characters.list
	assert(buyCheck(p, "john", "O") == nil, "starter already owned")
	local function know(id) -- everything there is to find out as somebody else
		p.Clears[Research.files[id].home] = 1
		p.Files[id] = { item = true, echo = true, page = true, talk = true, trial = true }
	end
	assert(buyCheck(p, "karkat", "O") == nil, "grist alone never buys a troll")
	know("karkat")
	assert(buyCheck(p, "karkat", "O") == K.karkat.price, "troll purchasable once their file is repaired")
	assert(buyCheck(p, "karkat", "GT") == nil, "no invented God Tier")
	p.XP, p.Ascent.john = Content.rungXP(K.john.gtRung), { deed = 1e3, bed = true }
	know("john")
	assert(buyCheck(p, "john", "GT") == nil, "no God Tier for grist, whatever else you have")
	p.Grist = K.bro.price
	assert(buyCheck(p, "bro", "O") == nil, "grist alone never buys a guardian")
	know("bro")
	assert(buyCheck(p, "bro", "O") == nil, "nor does knowing him")
	p.Clears.battlefield = K.bro.need.n
	assert(buyCheck(p, "bro", "O") == K.bro.price, "a guardian once the goal is met")
	p.Grist = K.karkat.price - 1
	assert(buyCheck(p, "karkat", "O") == nil, "can't buy one grist short")
end

task.spawn(function()
	while true do
		task.wait(AUTOSAVE)
		for player in profiles do task.spawn(Data.save, player) end
	end
end)

game:BindToClose(function()
	for player in profiles do task.spawn(Data.release, player) end
	local t0 = os.clock()
	while (writing > 0 or next(profiles)) and os.clock() - t0 < 25 do task.wait(0.1) end -- Roblox allows 30 seconds
end)

return Data

