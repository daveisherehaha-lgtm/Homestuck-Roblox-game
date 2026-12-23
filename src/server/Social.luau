--[[ The week's goals, the holiday's, the count everybody adds to, badges, the card others see and the boards (shared/Social has the rules).
A board keeps one whole number per player in an ordered store, under their user id, written with UpdateAsync and never downwards; what is shown is a copy
fetched every few minutes. The numbers come from the profile this server owns, never from a client, and a profile that isn't being saved writes nothing.
With no stores (an unpublished place) the boards show whoever is on this server, and say so. ]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local BadgeService = game:GetService("BadgeService")
local UserService = game:GetService("UserService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Characters = require(Shared.Characters)
local Progress = require(Shared.Progress)
local Content = require(Shared.Content)
local Research = require(Shared.Research)
local FoeFiles = require(Shared.FoeFiles)
local Ancestors = require(Shared.Ancestors)
local Mastery = require(Shared.Mastery)
local Skins = require(Shared.Skins)
local Cards = require(Shared.Cards)
local Stick = require(Shared.Stickers)
local K = require(Shared.Social)
local Data = require(script.Parent.Data)

local Social = {}
local TEST = game:GetService("RunService"):IsStudio() -- a playtest reads the real boards and never adds to them

------------------------------------------------------------------ the stores
local stores, together = {}, nil
local function store(b, week) -- the week's board is a new one every week
	local name = "HS_Board_" .. b.id .. (b.weekly and "_" .. (week or K.week()) or "")
	if stores[name] == nil then
		local ok, s = pcall(DataStoreService.GetOrderedDataStore, DataStoreService, name)
		stores[name] = ok and s or false
	end
	return stores[name] or nil
end
pcall(function() together = DataStoreService:GetDataStore("HS_Together_v1") end)
Social.live = false -- true once a store has answered
local function budget(kind) local ok, n = pcall(DataStoreService.GetRequestBudgetForRequestType, DataStoreService, kind) return ok and n or 0 end

------------------------------------------------------------------ writing: when something changed, every few minutes and on the way out
local wrote = setmetatable({}, { __mode = "k" }) -- player -> { [board] = the last value written }
local ALL = table.clone(K.boards) table.insert(ALL, K.spent)
local function write(pl, only) -- only: one board, and not all of them
	local p = Data.real(pl) -- never what a test paid
	if not p or p._noSave or TEST or pl.UserId <= 0 then return end
	local mine = wrote[pl] or {}
	wrote[pl] = mine
	for _, b in only and { only } or ALL do
		local v, key = math.floor(b.of(p)), b.id .. (b.weekly and K.week() or "")
		local s = v > 0 and mine[key] ~= v and store(b)
		if not s then continue end
		local ok = pcall(s.UpdateAsync, s, tostring(pl.UserId), function(old) if old and old >= v then return nil end return v end)
		if ok then mine[key] = v end
	end
end

------------------------------------------------------------------ reading
local boards = {} -- id -> { rows = { { id, name, value } }, at }
local names = {} -- user id -> display name
local function nameThem(ids)
	local want = {}
	for _, id in ids do if not names[id] and #want < 100 then table.insert(want, id) end end
	if #want == 0 then return end
	local ok, got = pcall(UserService.GetUserInfosByUserIdsAsync, UserService, want)
	for _, u in ok and got or {} do names[u.Id] = u.DisplayName end
end
local function read(b)
	local s = store(b)
	if not s or budget(Enum.DataStoreRequestType.GetSortedAsync) < 1 then return false end
	local ok, pages = pcall(s.GetSortedAsync, s, false, K.TOP)
	if not ok then return false end
	Social.live = true
	local rows, ids = {}, {}
	for _, e in pages:GetCurrentPage() do
		local id = tonumber(e.key)
		if id then table.insert(rows, { id = id, value = e.value }) table.insert(ids, id) end
	end
	nameThem(ids)
	for _, r in rows do r.name = names[r.id] or "?" end
	boards[b.id] = { rows = rows, week = b.weekly and K.week() or nil }
	return true
end
function Social.board(id) -- what to show of one: the fetched rows, with everybody on this server at what they have now
	local b
	for _, x in ALL do if x.id == id then b = x end end
	if not b then return nil end
	local by, out = {}, {}
	local kept = boards[id]
	for _, r in kept and (not b.weekly or kept.week == K.week()) and kept.rows or {} do by[r.id] = { id = r.id, name = r.name, value = r.value } end
	for _, pl in Players:GetPlayers() do
		local p = Data.real(pl)
		local v = p and math.floor(b.of(p)) or 0
		if v > 0 then by[pl.UserId] = { id = pl.UserId, name = pl.DisplayName, value = math.max(v, by[pl.UserId] and by[pl.UserId].value or 0), here = true } end
	end
	for _, r in by do table.insert(out, r) end
	table.sort(out, function(x, y) if x.value ~= y.value then return x.value > y.value end return x.id < y.id end)
	while #out > K.TOP do table.remove(out) end
	return out
end

------------------------------------------------------------------ the count everybody adds to
local total, pending, week = 0, 0, K.week() -- the last known, what this server still has to add, and the week they are about
local function flush()
	if K.week() ~= week then total, pending, week = 0, 0, K.week() end -- what was still waiting belonged to a week that is over
	if not together then return end
	local add, about = TEST and 0 or pending, week
	pending -= add
	local ok, now = pcall(together.UpdateAsync, together, "w" .. about, function(old) return (type(old) == "number" and old or 0) + add end)
	if about ~= week then return end
	if ok and type(now) == "number" then total, Social.live = now, true else pending += add end
end
function Social.total() return K.week() == week and total + pending or 0 end

------------------------------------------------------------------ the week and the holiday, on a profile
local function roll(p) -- last week's progress goes the first time anybody looks
	if not p.Week or p.Week.n ~= K.week() then p.Week = { n = K.week(), prog = {}, claimed = {}, together = 0 } end
	local key = K.holidayKey(nil, p)
	if key and (not p.Holiday or p.Holiday.key ~= key) then p.Holiday = { key = key, prog = {}, claimed = {} } end
end
local function said(pl) -- badges earned since last time, told once. Kept, so that nobody is told again on the next visit
	local p = Data.get(pl)
	if not p then return end
	p.Badges = p.Badges or {}
	for _, b in K.badges do
		if K.wears(p, b.id) and not p.Badges[b.id] then
			p.Badges[b.id] = true
			Net.FX:FireClient(pl, "badge", { id = b.id })
			if b.roblox and not Data.shielded(pl) then task.spawn(pcall, BadgeService.AwardBadgeAsync, BadgeService, pl.UserId, b.roblox) end
		end
	end
end

local before = Data.onBump
Data.onBump = function(pl, stat, n)
	if before then before(pl, stat, n) end
	local p = Data.get(pl)
	if not p then return end
	roll(p)
	if stat == "kills" and not Data.shielded(pl) then pending += n end
	local key, holiday = K.holidayKey(nil, p)
	local function add(to, list, what)
		local was = to.prog[stat] or 0
		to.prog[stat] = was + n
		for _, g in list do
			if g.stat == stat and was < g.n and was + n >= g.n then Data.toast(pl, what .. ": " .. g.text:upper() .. ". COLLECT IT IN TROLLIAN.", "3DA53D") end
		end
	end
	add(p.Week, K.weekly(p.Week.n), "THIS WEEK'S GOAL")
	if key and p.Holiday then add(p.Holiday, K.holidays[holiday], "HOLIDAY GOAL") end
end

function Social.claim(pl, kind, id)
	local p = Data.get(pl)
	if not p then return false end
	roll(p)
	if kind == "together" then
		local owed, step = K.togetherOwed(p, Social.total())
		if owed <= 0 then return false, "Nothing to collect yet." end
		p.Week.together = step
		Data.addGrist(pl, owed)
		task.spawn(Data.save, pl)
		return true, "+" .. owed .. " grist, from everybody."
	end
	for _, g in K.goals(p) do
		if g.kind == kind and g.id == id then
			if g.claimed then return false, "Already collected." end
			if not g.done then return false, "Not finished yet." end
			(kind == "week" and p.Week or p.Holiday).claimed[id] = true
			Data.addGrist(pl, g.reward)
			task.spawn(Data.save, pl)
			return true, "+" .. g.reward .. " grist."
		end
	end
	return false, "That isn't on just now."
end

------------------------------------------------------------------ the card
function Social.face(pl, what, id) -- choose a background, or pin a badge or take it down
	local p = Data.get(pl)
	if not p or type(id) ~= "string" then return false, "Unknown." end
	local now = K.face(p)
	if what == "back" then
		if not K.back[id] then return false, "There's no such background." end
		if not K.has(p, id) then return false, K.back[id].own and "That isn't yours." or K.back[id].mastery and "Comes with the ninth level of " .. K.from(K.back[id]) .. "." or "Comes with the badge " .. K.from(K.back[id]) .. "." end
		now.back = id
	elseif what == "pin" then
		if not K.badge[id] then return false, "There's no such badge." end
		local at = table.find(now.pins, id)
		if at then table.remove(now.pins, at)
		elseif not K.wears(p, id) then return false, K.badge[id].text
		elseif #now.pins >= K.PINS then return false, "Three at a time. Take one down first."
		else table.insert(now.pins, id) end
	elseif what == "fav" then
		if not Characters.list[id] or not p.Owned[id .. "_O"] then return false, "Unlock them first." end
		now.fav = id
	elseif what == "hide" then -- on or off
		if not K.section[id] then return false, "There's no such part." end
		now.hide[id] = not now.hide[id] or nil
	elseif what == "num" then
		if not K.stat[id] then return false, "Unknown." end
		local at = table.find(now.nums, id)
		if at then table.remove(now.nums, at) elseif #now.nums >= K.NUMS then return false, "Three at a time. Take one off first." else table.insert(now.nums, id) end
	else return false, "Unknown." end
	p.Face = now
	Data.push(pl)
	return true
end
local function who(uid) -- somebody on this server, by user id
	if type(uid) ~= "number" then return nil end
	for _, o in Players:GetPlayers() do if o.UserId == uid then return o end end
end
Social.who = who
local function topOf(p) -- the three they are best at
	local all = {}
	for i, who in Characters.order do
		local lv = Mastery.level(p, who)
		if lv > 0 then table.insert(all, { who = who, level = lv, i = i }) end
	end
	table.sort(all, function(a, b) if a.level ~= b.level then return a.level > b.level end return a.i < b.i end)
	return { all[1], all[2], all[3] }
end
function Social.card(pl, uid) -- what anybody may see of anybody on this server. A part its owner has hidden is never sent, except to its owner
	local o = who(uid)
	local p = o and Data.get(o)
	if not p then return false, "They've left." end
	local t = p.Title and (Mastery.titled(p.Title) or Research.files[p.Title] or FoeFiles.files[FoeFiles.of(p.Title) or ""] or Ancestors.list[Ancestors.of(p.Title) or ""])
	local stats = {}
	for i, s in K.STATS do stats[i] = s[2](p) end
	local face = K.face(p)
	local hide, nums = face.hide, {}
	local function show(id) return o == pl or not hide[id] end
	if not show("best") then for i, s in K.STATS do if s[3] == "depth" or s[3] == "rooms" then stats[i] = "-" end end end
	for i, id in face.nums do nums[i] = { K.stat[id][1], not show("best") and (id == "depth" or id == "rooms") and "-" or K.stat[id][2](p) } end
	local fav = face.fav or p.Selected
	local worn = Skins.worn(p, fav)
	return true, { hide = hide, best = show("best") and K.best(p) or nil, nums = show("numbers") and nums or nil, stickers = show("stickers") and Stick.shown(p) or nil,
		fav = show("fav") and { who = fav, picked = face.fav ~= nil, skin = show("skin") and worn and worn.id or nil, level = show("mastery") and Mastery.level(p, fav) or nil, look = Cards.look(p, fav) } or nil,
		mastery = show("mastery") and { total = Mastery.total(p), levels = Mastery.levels(p), top = topOf(p) } or nil,
		id = o.UserId, name = o.DisplayName, user = o.Name, rung = Content.rung(p.XP), title = show("title") and t and t.title or nil, back = face.back, pins = show("badges") and face.pins or {},
		badges = show("badges") and Progress.extra.badges(p) or nil, stats = stats, char = p.Selected, form = p.Form, handle = Characters.list[p.Selected].handle }
end
function Social.rows(pl, id) -- for the window: rows, whether it is everybody or only this server, and this week's count
	local rows = type(id) == "string" and Social.board(id)
	if not rows then return false, "There's no such board." end
	return true, { rows = rows, live = Social.live }
end
function Social.week(pl) return true, { total = Social.total(), live = Social.live } end

------------------------------------------------------------------ the clock behind all of it
function Social.build()
	local function came(pl)
		for _ = 1, 60 do if Data.get(pl) or not pl.Parent then break end task.wait(1) end
		local p = Data.get(pl)
		if p then roll(p) said(pl) Data.push(pl) end
	end
	Players.PlayerAdded:Connect(came)
	for _, pl in Players:GetPlayers() do task.spawn(came, pl) end
	task.spawn(function() -- once a minute: time played, new badges, and the count
		while true do
			task.wait(60)
			for _, pl in Players:GetPlayers() do
				local p = Data.get(pl)
				if p then p.Stats.minutes = (p.Stats.minutes or 0) + 1 roll(p) said(pl) end
			end
			flush()
		end
	end)
	task.spawn(function() -- a board every half a minute, and everybody's own numbers after each round of them
		flush()
		while true do
			for _, b in K.boards do read(b) task.wait(30) end
			for _, pl in Players:GetPlayers() do write(pl) end
		end
	end)
	task.spawn(function() -- the spenders have a clock of their own: once a minute
		while true do
			for _, pl in Players:GetPlayers() do write(pl, K.spent) end
			read(K.spent)
			task.wait(60)
		end
	end)
	game:BindToClose(flush)
end
Social.write = write -- on the way out (Main), before the profile goes
Social.told = said

return Social
