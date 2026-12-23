--[[ The Ancestor Archive on the server (shared/Ancestors says who and what). A storybook lies open in the reading room of the Trophy Hall, by Doc Scratch, whose
story it is; the archive is the room inside it: his green study (05965, 05966), seven alcoves and a page standing in each. This file
  - lets each of them be discovered, in a way of their own (FINDING), and pays for how far their file has come;
  - builds the room (ROOM) and the places on the other side of the pages (SCENES);
  - runs a fight inside a page (PAGES). Whoever opens a page goes in first; anybody else in the archive can follow until it starts, and the rest is theirs too.
Clients are only shown things: client/Archive stands the figures in the alcoves, client/AncestorFX draws the blows (server/AncestorFights decides them). ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Net = require(Shared.Net)
local Content = require(Shared.Content)
local An = require(Shared.Ancestors)
local Paint = require(Shared.Paint)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local Research = require(script.Parent.Research)
local Bonds = require(script.Parent.Bonds)
local Adventure = require(script.Parent.Adventure)
local Gallery = require(script.Parent.Gallery)
local Hangout = require(script.Parent.Hangout)

local Archive = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local O = Content.ARCHIVE
local SPAWN = O + V(0, 4, 24)
local ROOM = 40 -- how far a page reaches from its middle
local rng = Random.new()

local m = Instance.new("Model")
m.Name = "Archive"
m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local function sign3d(id, cf, size, color, parent, thick, mat) -- their sign, cut from bars, facing -Z of cf
	for _, stroke in An.signs[An.list[id].sign] do
		for i = 1, #stroke - 1 do
			local a, b = V(-stroke[i][1], stroke[i][2], 0) * size / 2, V(-stroke[i + 1][1], stroke[i + 1][2], 0) * size / 2
			K.part(V(thick, thick * 0.5, (b - a).Magnitude + thick * 0.8), cf * CFrame.lookAt((a + b) / 2, b, V(0, 0, -1)), hex(color), mat or "SmoothPlastic", parent, { CastShadow = false })
		end
	end
end
Archive.sign3d = sign3d

------------------------------------------------------------------ FINDING
local function file(p, id)
	p.Anc[id] = p.Anc[id] or {}
	return p.Anc[id]
end
local function note(pl, text) Net.FX:FireClient(pl, "pester", { player = pl, lines = { { handle = "ARCHIVE", initials = "ARC", color = "0A7A3A", text = text } } }) end
local function settle(pl, p, id) -- pays for how far a file has come; each step once
	local f, pct, a, new = file(p, id), An.percent(p, id), An.list[id], false
	for _, step in An.STEPS do
		if pct < step.at or (f.paid or 0) >= step.at then continue end
		f.paid, new = step.at, true
		Data.addGrist(pl, step.grist)
		if step.at == 100 then
			Data.toast(pl, a.short .. ": ARCHIVE COMPLETE · +" .. step.grist .. " GRIST", "E7C94B")
			Data.toast(pl, "HEIRLOOM: " .. a.heirloom.name:upper() .. ". Carry it from their file.", "E7C94B")
			if not p.Heirloom then p.Heirloom = id end
			Net.FX:FireClient(pl, "fileDone", { id = An.PREFIX .. id })
			if p.Track == An.PREFIX .. id then p.Track = nil end
		else Data.toast(pl, string.format("%s: %d%% · +%d GRIST", a.short, step.at, step.grist), "2ED73A") end
	end
	if new then task.spawn(Data.save, pl) end
end
function Archive.find(pl, id, piece) -- true the first time
	local p = Data.get(pl)
	if not p or An.has(p, id, piece) then return false end
	local f, a = file(p, id), An.list[id]
	if piece == "won" then f.won = (f.won or 0) + 1 elseif piece == "work" then f.work = a.n else f[piece] = true end
	if piece == "found" then
		Net.FX:FireClient(pl, "ancestor", { id = id })
		task.delay(3.5, note, pl, a.found[1] .. ". " .. a.found[2])
	else
		for _, d in An.pieces do if d.id == piece then Data.toast(pl, string.format("%s · %s · +%d%%", a.short, d.name, d.worth), "2ED73A") end end
		if piece == "page" then note(pl, a.page[1] .. ". " .. a.page[2]) end
	end
	settle(pl, p, id)
	Data.push(pl)
	return true
end
local function wants(pl, id, piece) -- they have heard of it, and haven't got it
	local p = pl.Parent and Data.get(pl)
	return p and An.told(p, id) and not An.has(p, id, piece) and p or nil
end
local function anybody(run, id, piece)
	for pl in run.players do if wants(pl, id, piece) and (piece == "found" or An.has(Data.get(pl), id, "found")) then return true end end
	return false
end

local function thing(id, at, parent, name, object, build, go) -- something of theirs on a floor, with the light over it that such things have
	local put = Research.put
	local model = Instance.new("Model")
	model.Name = name .. "_" .. id
	put.stand(at, An.list[id].glow, model)
	build(CF(at) * A(0, rng:NextNumber(-0.6, 0.6), 0), model)
	local grab = put.part(V(2, 2, 2), CF(at + V(0, 2.6, 0)), "EDEBF0", "SmoothPlastic", model, 1)
	grab.Name = "Look"
	put.prompt(grab, name == "AncPage" and "Read" or "Pick up", object, 9, go)
	model.Parent = parent
	return model
end
local function book(cf, parent, id, s) -- black, with their sign burned into the cover
	s = s or 1
	K.part(V(1.7, 2.3, 0.44) * s, cf, hex("0C0C10"), "SmoothPlastic", parent)
	K.part(V(1.56, 2.14, 0.3) * s, cf * CF(0.12 * s, 0, 0), hex("E6E0CC"), "SmoothPlastic", parent)
	sign3d(id, cf * CF(0, 0, -0.24 * s), 1.1 * s, An.list[id].glow, parent, 0.11 * s, "Neon")
end
local function leaf(cf, parent, id) -- a loose page
	K.part(V(1.9, 2.5, 0.08), cf * CF(0, 3, 0), hex("E6E0CC"), "SmoothPlastic", parent)
	for i = 0, 4 do for s = -1, 1, 2 do K.part(V(i == 4 and 0.8 or 1.4, 0.07, 0.02), cf * CF(i == 4 and -0.3 or 0, 3.1 - i * 0.26, s * 0.05), hex("4A3A2A"), "SmoothPlastic", parent) end end
	for s = -1, 1, 2 do sign3d(id, cf * CF(0, 3.75, s * 0.05) * A(0, s > 0 and math.pi or 0, 0), 0.6, An.list[id].color, parent, 0.08) end
end
local STONES = { "highblood", "mindfang", "darkleer", "dualscar" } -- the signs on Equius's floor; the arrow is the one to open

Research.hook.furnish = function(run, here, taken) -- a floor is ready
	if run.obj == "boss" or run.obj == "rest" then return end
	local floor, spot = run.floor.model, function() return Research.put.clearing(run, taken) end
	if run.fid == An.list.mindfang.floor and anybody(run, "mindfang", "found") then
		local at = spot()
		if at then
			thing("mindfang", at, floor, "Journal", "AN OLD JOURNAL", function(cf, parent) book(cf * CF(0, 3, 0) * A(-0.2, 0, 0.12), parent, "mindfang", 1.2) end, function(pl)
				if not Archive.find(pl, "mindfang", "found") then Data.toast(pl, "YOU HAVE READ IT", "2A9AE0") end
			end)
		end
	elseif run.fid == An.list.redglare.floor and anybody(run, "redglare", "found") then
		local at = spot()
		if at then
			thing("redglare", at, floor, "Evidence", "THE HEAD OF A CANE", function(cf, parent)
				local c = cf * CF(0, 3, 0)
				K.part(V(0.5, 0.7, 1.5), c, hex("E4E4EA"), "SmoothPlastic", parent) K.part(V(0.4, 0.24, 1.1), c * CF(0, -0.44, -0.24) * A(0.25, 0, 0), hex("E4E4EA"), "SmoothPlastic", parent)
				for s = -1, 1, 2 do
					K.part(V(0.12, 0.7, 0.16), c * CF(s * 0.2, 0.56, 0.5) * A(-0.7, 0, 0), hex("E4E4EA"), "SmoothPlastic", parent)
					K.ball(0.2, c * CF(s * 0.24, 0.12, -0.3), hex("E00000"), "Neon", parent)
				end
				K.cyl(1.2, 0.36, c * CF(0, -0.9, 0.5), hex("B8202A"), "SmoothPlastic", parent)
			end, function(pl)
				local p = wants(pl, "redglare", "found")
				if not p then return Data.toast(pl, "SOMEBODY'S OLD CANE", "20D0D0") end
				file(p, "redglare").proof = true
				Data.toast(pl, "EVIDENCE COLLECTED · TAKE IT TO THE COURT IN THE LOBBY", "20D0D0")
				Data.push(pl)
			end)
		end
	elseif run.fid == An.list.darkleer.floor and anybody(run, "darkleer", "found") then
		local order = table.clone(STONES)
		rng:Shuffle(order)
		for _, id in order do
			local at = spot()
			if not at then continue end
			local crypt = Instance.new("Model")
			crypt.Name = "Crypt_" .. id
			local c = CFrame.lookAt(at, V(run.origin.X, at.Y, run.origin.Z))
			local slab = K.part(V(4.4, 5.6, 1.1), c * CF(0, 2.7, 0), hex("4E5058"), "Slate", crypt, { CanCollide = true })
			K.part(V(5.4, 0.8, 2.4), c * CF(0, 0.3, 0), hex("3A3C44"), "Slate", crypt, { CanCollide = true })
			sign3d(id, c * CF(0, 3.2, -0.6), 2.4, "A8B4E8", crypt, 0.24, "Neon")
			local opened = false
			Research.put.prompt(slab, "Open", "A CRYPT", 9, function(pl)
				if id == "darkleer" then
					if not Archive.find(pl, "darkleer", "found") then Data.toast(pl, "NOBODY HOME", "4A6AF0") end
				elseif not opened then
					opened = true
					Data.toast(pl, "NOT EMPTY", "E81414")
					Enemies.spawn("ogre", c * CF(0, 6, -7), run.id, { grist = Content.grist[8] })
				end
			end)
			crypt.Parent = floor
		end
	end
	for id, a in An.list do
		if a.second ~= run.fid or not anybody(run, id, "page") then continue end
		local at = spot()
		if at then
			thing(id, at, floor, "AncPage", "SOMETHING ABOUT " .. a.short, function(cf, parent) leaf(cf, parent, id) end, function(pl)
				local p = Data.get(pl)
				if not p or not An.has(p, id, "found") then return Data.toast(pl, "YOU DON'T KNOW WHO THIS IS ABOUT YET", a.glow) end
				if not Archive.find(pl, id, "page") then Data.toast(pl, "ALREADY IN THE ARCHIVE", a.glow) end
			end)
		end
	end
end

local streaks = setmetatable({}, { __mode = "k" }) -- player -> { far = in a row on Eridan's floor, air = on Tavros's floor, floor = whose }
Research.hook.killed = function(run, e, pl, aloft)
	local root = pl and Combat.rootOf(pl)
	if not root then return end
	local key = run.id .. ":" .. run.floorIdx
	local s = streaks[pl]
	if not s or s.key ~= key then s = { key = key, far = 0, air = 0 } streaks[pl] = s end
	if run.fid == An.list.dualscar.floor and wants(pl, "dualscar", "found") then
		s.far = (e.root.Position - root.Position).Magnitude >= 38 and s.far + 1 or 0
		if s.far >= 3 then Archive.find(pl, "dualscar", "found") elseif s.far > 0 then Data.toast(pl, "A GOOD SHOT · " .. s.far .. " OF 3", "C050E0") end
	elseif run.fid == An.list.summoner.floor and aloft and (pl:GetAttribute("Companions") or "") ~= "" then
		local p = wants(pl, "summoner", "found")
		if not p or not An.has(p, "mindfang", "page") then return end
		s.air += 1
		if s.air >= 5 then Archive.find(pl, "summoner", "found") else Data.toast(pl, "SOMETHING STIRS THE AIR · " .. s.air .. " OF 5", "FF9A30") end
	end
end
Research.hook.cleared = function(run)
	if run.fid ~= An.list.condesce.floor then return end
	for pl in run.players do
		local p = wants(pl, "condesce", "found")
		if p and p.Discoveries.condesce and (p.Discoveries.condesce.beaten or 0) > 0 then task.delay(2.5, Archive.find, pl, "condesce", "found") end
	end
end
Research.hook.count = function(pl, stat, n) -- the research: whatever they did just now, for everybody it counts for
	local p = Data.get(pl)
	if stat == "hurt" then stat = "taken" end
	for id, a in An.list do
		if a.stat ~= stat or not An.has(p, id, "found") or An.has(p, id, "work") then continue end
		local f = file(p, id)
		f.work = stat == "streak" and math.max(f.work or 0, n) or (f.work or 0) + (n or 1)
		if f.work >= a.n then f.work = 0 Archive.find(pl, id, "work") end
	end
end
local honks = setmetatable({}, { __mode = "k" })
Hangout.onHonk = function(pl) -- eight, with no more than six seconds between them. Thirteen is a miracle (shared/Bonds)
	local h = honks[pl]
	if not h or os.clock() - h.t > 6 then h = { n = 0 } honks[pl] = h end
	h.n, h.t = h.n + 1, os.clock()
	if h.n >= 13 then honks[pl] = nil Bonds.secret(pl, "honk") elseif h.n == 8 and wants(pl, "highblood", "found") then Archive.find(pl, "highblood", "found") elseif h.n >= 3 then Data.toast(pl, ("HONK"):rep(h.n - 2, " "), "8A3AF0") end
end
function Archive.court(pl) -- the crate marked JUDGE, in the lobby
	local p = Data.get(pl)
	if not p then return end
	if An.has(p, "redglare", "found") then return Data.toast(pl, "CASE CLOSED", "20D0D0") end
	if not (p.Anc.redglare or {}).proof then return Data.toast(pl, "THE COURT HAS NO EVIDENCE BEFORE IT", "E8C800") end
	Data.toast(pl, "THE JURY IS UNANIMOUS. IT IS TWELVE SHELLS.", "E8C800")
	Archive.find(pl, "redglare", "found")
end

------------------------------------------------------------------ requests (server/Main)
function Archive.isOurs(key) return An.of(key) ~= nil end
function Archive.track(pl, key)
	local id = An.of(key)
	local p = Data.get(pl)
	if not An.told(p, id) then return false, "Nothing leads there yet." end
	if An.percent(p, id) >= 100 then return false, "That file is complete." end
	p.Track = key
	Data.push(pl)
	return true, "Following. Your next session goes there."
end
Research.hook.route = function(p, usual) -- the way to whatever is missing: where they are found, then where their page went
	local id = An.of(p.Track)
	if not id then return end
	local want = not An.has(p, id, "found") and An.list[id].floor or not An.has(p, id, "page") and An.list[id].second or An.list[id].floor
	if want == "dreambubble" then local out = table.clone(usual) out[2] = want return out end
	for _, route in Content.routes do if table.find(route.floors, want) then return table.clone(route.floors) end end
end
function Archive.title(pl, key)
	local id = An.of(key)
	local p = Data.get(pl)
	if An.percent(p, id) < 100 then return false, "Finish their file first." end
	p.Title = key
	Data.push(pl)
	return true, An.list[id].title
end
function Archive.carry(pl, id) -- false: none
	local p = Data.get(pl)
	if id ~= false and not (type(id) == "string" and An.list[id] and An.percent(p, id) >= 100) then return false, "Finish their file first." end
	if pl:GetAttribute("Run") then return false, "Leave your session first." end
	p.Heirloom = id or nil
	Data.push(pl)
	return true, id and "Yours from the start of every session." or "Put away."
end
Research.hook.arm = function(pl) -- a session is starting (Runs)
	local p = Data.get(pl)
	if p and p.Heirloom and An.percent(p, p.Heirloom) >= 100 then Data.boons(pl)[An.PREFIX .. p.Heirloom] = 1 end
end

------------------------------------------------------------------ ROOM
local GREEN, PANEL, TRIM, DARK = hex("1A5230"), hex("236B40"), hex("2ED73A"), hex("0C2E18")
local function wallPiece(size, cf, color, mat, parent) return B.part({ Size = size, CFrame = cf, Color = color, Material = mat or "SmoothPlastic", Parent = parent or m }) end
Archive.R = 34 -- the alcoves stand on this circle; client/Archive uses the same numbers
function Archive.alcove(i) return CF(O) * A(0, math.rad((4 - i) * 40), 0) * CF(0, 0, -Archive.R) * A(0, math.pi, 0) end -- faces the middle
local function buildRoom()
	K.cyl(2, 92, CF(O + V(0, -1, 0)), hex("123C22"), "SmoothPlastic", m, { CanCollide = true })
	for i = 0, 3 do K.cyl(0.06, 40 - i * 9, CF(O + V(0, 0.03 + i * 0.01, 0)), hex(i % 2 == 0 and "2E8450" or "1E6238"), "Fabric", m) end
	for i = 1, 27 do -- panelling, all the way round
		local c = CF(O) * A(0, i / 27 * math.pi * 2, 0) * CF(0, 0, -43)
		wallPiece(V(10.4, 30, 1.4), c * CF(0, 15, 0), GREEN)
		for _, q in { { 6, 9 }, { 19, 13 } } do
			K.part(V(8, q[2], 0.3), c * CF(0, q[1], 0.8), PANEL, "SmoothPlastic", m)
			for s = -1, 1, 2 do
				K.part(V(0.22, q[2], 0.2), c * CF(s * 4, q[1], 1), hex("3D9460"), "SmoothPlastic", m)
				K.part(V(8.2, 0.22, 0.2), c * CF(0, q[1] + s * q[2] / 2, 1), hex("3D9460"), "SmoothPlastic", m)
			end
		end
		K.part(V(10.4, 0.8, 1), c * CF(0, 11.4, 1), hex("3D9460"), "SmoothPlastic", m)
	end
	K.cyl(1.6, 92, CF(O + V(0, 30.6, 0)), DARK, "SmoothPlastic", m)
	for i = 0, 5 do K.light(K.part(V(0.4, 0.4, 0.4), CF(O + V(math.cos(i * 1.05) * 20, 22, math.sin(i * 1.05) * 20)), DARK, nil, m, { Transparency = 1 }), hex("D8FFE0"), 60, 0.17) end
	for i, id in An.order do
		local a, c = An.list[id], Archive.alcove(i)
		K.cyl(1, 10, c * CF(0, 0.5, 0), DARK, "SmoothPlastic", m, { CanCollide = true })
		K.cyl(0.14, 10.3, c * CF(0, 0.9, 0), TRIM, "Neon", m, { CastShadow = false })
		wallPiece(V(15, 21, 0.8), c * CF(0, 10.5, 7), hex("C4BEAA")) -- the page itself, blank until somebody is found
		for s = -1, 1, 2 do
			K.cyl(21, 1.5, c * CF(s * 8, 10.5, 6), hex("103C20"), "SmoothPlastic", m, { CanCollide = true })
			K.ball(2, c * CF(s * 8, 21.6, 6), TRIM, "SmoothPlastic", m)
		end
		K.part(V(17.4, 1.4, 1.6), c * CF(0, 21.4, 6.4), hex("103C20"), "SmoothPlastic", m)
		-- a rail to stand at, with the way in on it
		local desk = K.part(V(4, 0.4, 2.2), c * CF(0, 3.2, -8) * A(-0.45, 0, 0), hex("103C20"), "SmoothPlastic", m, { CanCollide = true, CanQuery = true })
		K.cyl(3, 0.7, c * CF(0, 1.5, -8), hex("103C20"), "SmoothPlastic", m, { CanCollide = true })
		K.part(V(3, 0.1, 1.6), desk.CFrame * CF(0, 0.24, 0), hex("E6E0CC"), "SmoothPlastic", m)
		local way = World.prompt(desk, "Step into the page", "ALCOVE " .. i, 8)
		way.Name, way.HoldDuration = "Way", 0.4
		way.Triggered:Connect(function(pl) Archive.step(pl, id) end)
	end
	-- the way out, under the clock (05966): no two alcoves share that side
	local c = CF(O + V(0, 0, 40)) * A(0, 0, 0)
	K.part(V(4.4, 15, 2.4), c * CF(0, 7.5, 0), hex("103C20"), "SmoothPlastic", m, { CanCollide = true })
	K.part(V(5.2, 1, 3), c * CF(0, 15.4, 0), hex("3D9460"), "SmoothPlastic", m)
	K.cyl(0.3, 3.2, c * CF(0, 12.4, -1.3) * A(math.pi / 2, 0, 0), hex("8FF0A0"), "SmoothPlastic", m)
	for _, h in { { 0.4, 1.3 }, { 2.4, 1 } } do K.part(V(0.16, h[2], 0.1), c * CF(0, 12.4, -1.5) * A(0, 0, h[1]) * CF(0, h[2] / 2, 0), DARK, "SmoothPlastic", m) end
	K.cyl(3.4, 0.12, c * CF(0, 7.6, -1.2), hex("8FF0A0"), "Metal", m)
	K.ball(1.3, c * CF(0, 5.6, -1.2), hex("E8FFE8"), "SmoothPlastic", m)
	local mat = K.cyl(0.12, 6, CF(O + V(0, 0.1, 32)), hex("A6FF45"), "Neon", m, { CanQuery = true, CastShadow = false })
	World.prompt(mat, "Close the book", "THE READING ROOM", 8).Triggered:Connect(function(pl) Archive.leave(pl) end)
	-- the book itself, in the reading room, on a stand of its own; and the crate in the lobby's court
	local at = CF(Content.GALLERY + V(26, 0, -66)) * A(0, math.pi * 0.86, 0)
	K.cyl(3, 0.9, at * CF(0, 1.5, 0), hex("3A2620"), "Wood", m, { CanCollide = true })
	local top = K.part(V(4, 0.3, 2.8), at * CF(0, 3.1, 0) * A(-0.4, 0, 0), hex("3A2620"), "Wood", m, { CanQuery = true })
	for s = -1, 1, 2 do
		K.part(V(1.8, 0.24, 2.4), top.CFrame * CF(s * 0.92, 0.28, 0) * A(0, 0, s * 0.1), hex("E6E0CC"), "SmoothPlastic", m)
		K.part(V(1.95, 0.1, 2.6), top.CFrame * CF(s * 0.98, 0.17, 0), hex("0E7A34"), "SmoothPlastic", m)
	end
	for i, id in An.order do
		local s, r = (i - 1) % 2, (i - 1) // 2
		sign3d(id, top.CFrame * CF(-1.35 + (i <= 4 and s or s + 2) * 0.88, 0.44, i <= 4 and 0.5 - r * 1 or 0.5 - (r - 2) * 1) * A(math.pi / 2, 0, 0), 0.6, An.list[id].color, m, 0.08)
	end
	K.light(top, hex("9CFFB0"), 10, 0.7)
	World.label(top, "THE ANCESTOR ARCHIVE", "2ED73A", V(0, 3.4, 0))
	World.prompt(top, "Open the book", "THE ANCESTOR ARCHIVE", 8).Triggered:Connect(function(pl) Archive.enter(pl) end)
	local judge = K.part(V(4, 2, 2.4), CFrame.lookAt(Content.COURT + V(-3.6, 1.2, 1.6), Content.COURT + V(-7.6, 1.2, 7)), GREEN, nil, m, { Transparency = 1, CanQuery = true })
	World.prompt(judge, "Present evidence", "THE COURT", 7).Triggered:Connect(Archive.court)
end

------------------------------------------------------------------ in and out
function Archive.enter(pl)
	if pl:GetAttribute("Archive") then return true end
	if pl:GetAttribute("Run") or pl:GetAttribute("Match") or not pl.Character or pl:GetAttribute("Transforming") then return false, "Not from here." end
	if pl:GetAttribute("Safe") and not pl:GetAttribute("Gallery") then return false, "Go back to the lobby first." end
	pl:SetAttribute("Gallery", nil)
	pl:SetAttribute("Safe", SPAWN)
	pl:SetAttribute("Archive", true)
	Place(pl.Character, CFrame.lookAt(SPAWN, SPAWN - V(0, 0, 10)))
	Data.push(pl)
	Data.toast(pl, "THE ANCESTOR ARCHIVE", "2ED73A")
	return true
end

------------------------------------------------------------------ PAGES
local TALK = { -- what they say first. `go` starts it.
	mindfang = { "Oh, good. A reader. I was starting to think I'd been writing to myself. Shall we find out if you're a lucky one?",
		{ { "Is that your journal?", "It is, and you've had your hands all over it. Everything in there is true, except the parts where I come off badly. Those I made up." }, { "Roll them." } } },
	dualscar = { "Who let you aboard? Did she send you? You can tell me if she sent you. Did she say anything about me?",
		{ { "She calls you her rival.", "Her rival! Not her nuisance? She used the word? No. No, it's a trick, it is always a trick. Get off my ship." }, { "Nobody sent me." } } },
	redglare = { "Order. The court has read the charges, and there are a lot of them. You have the right to a speedy trial. I am the trial.",
		{ { "What are the charges?", "Trespass, piracy, reading other people's mail, and standing where a dragon is about to be. How do you plead? It isn't important, I only like to ask." }, { "Not guilty." } } },
	darkleer = { "You should not have come. I would ask you to leave, politely, and I have ordered myself to be firm about it. Do excuse the perspiration.",
		{ { "You don't have to fight me.", "That is what I said, once. It was the best thing I ever did, and I have been sorry ever since, and never for the right reason. Stand up straight, please." }, { "I'll stay." } } },
	highblood = { "Somebody comes into my house on their own two feet. Must be here to make me laugh. So go on. MAKE ME LAUGH.",
		{ { "Tell him a joke.", "...That's what the last one said. You even stood where he was standing. IT WASN'T FUNNY THEN." }, { "I don't know any jokes." } } },
	summoner = { "They told us all to keep our heads down. I had to, or they'd have seen the wings. You won't find anybody down here who is still doing it. Are you with us, or are you in the way?",
		{ { "I'm with you.", "Then you'll want to know what you're getting into. Come on. Nobody follows me who can't keep up, and I'd like to be wrong about you." }, { "I'm in the way." } } },
	condesce = { "So you're the one who's been going through my old photos. Cute. I'm still here, you know. The rest of them are only paper.",
		{ { "You lost a whole planet.", "I put it down for a minute. You know how many I had? You don't, and neither did I. Somebody get this off my bridge." }, { "Not for long." } } },
}
local slots, open, inside = {}, {}, {} -- slot -> page; ancestor -> a page people can still follow into; player -> page

local SCENES = {}
local function stop(pg) -- the page is over and everyone has gone
	if pg.gone then return end
	pg.gone = true
	slots[pg.slot] = nil
	if open[pg.id] == pg then open[pg.id] = nil end
	if pg.e then
		Combat.enemies[pg.e] = nil
		pg.e.alive = false
		if pg.e.model.Parent then pg.e.model:Destroy() end
	end
	task.delay(1.5, function() pg.arena:Destroy() end)
end
local function out(pl, stay) -- back into the archive
	local pg = inside[pl]
	if not pg then return end
	inside[pl], pg.players[pl] = nil, nil
	pl:SetAttribute("Zone", nil)
	if pg.died[pl] then pg.died[pl]:Disconnect() end
	Adventure.hush(pl)
	if pl.Parent then
		pl:SetAttribute("Safe", SPAWN)
		if not stay and pl.Character then
			local i = table.find(An.order, pg.id)
			local c = Archive.alcove(i) * CF(0, 4, -14)
			Place(pl.Character, CFrame.lookAt(c.Position, V(O.X, c.Y, O.Z)) * A(0, math.pi, 0))
			Data.refreshBody(pl, true)
		end
		Data.push(pl)
	end
	if not next(pg.players) then stop(pg) end
end
local function won(pg, mercy)
	if pg.over then return end
	pg.over = true
	local e, a = pg.e, An.list[pg.id]
	local by = e.lastAttacker
	local root, hum = nil, nil
	if by then root, hum = Combat.rootOf(by) end
	local near = root and ((root.Position - e.root.Position) * V(1, 0, 1)).Magnitude or 99
	local up = root ~= nil and root.Position.Y - pg.o.Y > hum.HipHeight + root.Size.Y / 2 + 1.6
	local secs = os.clock() - pg.t0
	for pl in pg.players do
		local p = Data.get(pl)
		if not p or not An.has(p, pg.id, "found") then continue end -- here with somebody else: they had the fight, not the file
		local caught = pg.caught[pl] or {}
		local goal
		if pg.id == "mindfang" then goal = not caught.dice elseif pg.id == "highblood" then goal = not caught.terror elseif pg.id == "condesce" then goal = not caught.beams
		elseif pg.id == "redglare" then goal = secs <= 100 elseif pg.id == "darkleer" then goal = mercy == true
		elseif pl ~= by then goal = false elseif pg.id == "dualscar" then goal = near <= 13 else goal = up end
		local again = An.has(p, pg.id, "won")
		if again then p.Anc[pg.id].won += 1 else Archive.find(pl, pg.id, "won") end
		if goal then Archive.find(pl, pg.id, "goal") end
		local as = pl.Character and pl.Character:GetAttribute("CharId")
		if table.find(a.heirs, as) then Archive.find(pl, pg.id, "heir") end
		if again then Data.addGrist(pl, 60) Data.toast(pl, "+60 GRIST", "2ED73A") end
		task.spawn(Data.save, pl)
	end
	Combat.fx("pageend", { model = e.model, pos = pg.o, id = pg.id, title = mercy and "HE LOWERS THE BOW" or "THE PAGE IS CLOSED", text = a.last, zone = pg.zone, mercy = mercy })
	task.delay(7, function() for pl in table.clone(pg.players) do out(pl) end end)
end

local function begin(pg)
	if pg.t0 or pg.gone then return end
	pg.t0 = os.clock() + 4
	if open[pg.id] == pg then open[pg.id] = nil end
	local e, n = pg.e, 0
	for _ in pg.players do n += 1 end
	e.hum.MaxHealth *= 1 + 0.6 * (n - 1)
	e.hum.Health = e.hum.MaxHealth
	for pl in pg.players do Adventure.hush(pl) Data.refreshBody(pl, true) end
	Combat.enemies[e] = true
	e.dummyImmune = nil
	e.born, e.lastAct = os.clock() + 4, os.clock() + 4
	Combat.fx("bossintro", { model = e.model, at = e.root.Position, title = e.def.title, sub = An.list[pg.id].foe, run = pg.zone })
	e.stunUntil = os.clock() + 4
	if pg.id ~= "darkleer" then return end
	-- the last arrow: at a fifth of his health he draws it on whoever is nearest and can't let go. Four seconds without a blow, and he puts the bow down.
	e.minHp = e.hum.MaxHealth * 0.2
	e.hum.HealthChanged:Connect(function(h)
		if pg.last or h > e.minHp + 1 then return end
		pg.last = true
		task.spawn(function()
			while e.busy and e.alive do task.wait() end
			if not e.alive then return end
			e.busy, e.stunUntil = true, 0
			e.hum:MoveTo(e.root.Position)
			Combat.fx("page", { model = e.model, act = "last", shapes = {}, warn = 6.5, pos = e.root.Position })
			for pl in pg.players do Data.toast(pl, "HE HAS YOU IN HIS SIGHTS. HE ISN'T LETTING GO.", "A8B4E8") end
			local function aim() -- he keeps it on whoever is nearest
				local best, far
				for pl in pg.players do
					local r = Combat.rootOf(pl)
					local d = r and (r.Position - e.root.Position).Magnitude
					if d and (not far or d < far) then best, far = r, d end
				end
				if best then Enemies.faceTo(e, best.Position) end
			end
			local t = os.clock()
			while e.alive and not pg.gone and os.clock() - t < 2.5 do aim() RunService.Heartbeat:Wait() end -- time to see what is happening
			e.minHp, e.hum.Health = nil, math.max(e.hum.Health, 1)
			local calm, hp = os.clock(), e.hum.Health
			while e.alive and not pg.gone and os.clock() - calm < 4 do
				RunService.Heartbeat:Wait()
				aim()
				if e.hum.Health < hp then -- somebody hit him: then it is a fight after all, to the end
					Combat.fx("pageoff", { model = e.model })
					Combat.fx("page", { model = e.model, act = "loosed", shapes = {}, warn = 0, pos = e.root.Position })
					e.busy = false
					return
				end
			end
			if not e.alive or pg.gone then return end
			Combat.enemies[e] = nil
			e.stunUntil = math.huge
			won(pg, true)
		end)
	end)
end

local function into(pl, pg)
	local n = 0
	for _ in pg.players do n += 1 end
	pg.players[pl], inside[pl] = true, pg
	pl:SetAttribute("Safe", pg.o + V(0, 4, 26))
	pl:SetAttribute("Zone", pg.zone)
	Place(pl.Character, CFrame.lookAt(pg.o + V(n * 5 * (n % 2 == 0 and 1 or -1), 4, 26), pg.o + V(0, 4, 0)))
	local hum = pl.Character:FindFirstChildOfClass("Humanoid")
	pg.died[pl] = hum.Died:Connect(function()
		if pg.over then return end
		Data.toast(pl, "THE PAGE TURNS BACK", An.list[pg.id].glow)
		pg.died[pl]:Disconnect()
		out(pl, true) -- Main brings them back at Safe: the archive
	end)
	Combat.fx("pageopen", { pos = pg.o, id = pg.id, player = pl })
end
function Archive.step(pl, id)
	local p = Data.get(pl)
	if not p or inside[pl] or not pl:GetAttribute("Archive") or not pl.Character then return end
	local pg = open[id]
	if pg and next(pg.players) then return into(pl, pg) end -- after somebody
	if not An.has(p, id, "found") then return Data.toast(pl, "THE PAGE IS BLANK", "2ED73A") end
	local slot = 1
	while slots[slot] do slot += 1 end
	local o = Content.PAGES + V(slot * 400, 0, 0)
	pg = { id = id, slot = slot, o = o, players = {}, died = {}, caught = {}, zone = "page_" .. id .. "_" .. pl.UserId }
	slots[slot], open[id] = pg, pg
	pg.arena = Instance.new("Model")
	pg.arena.Name = "Page_" .. id
	pg.arena.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	SCENES.floor(o, pg.arena)
	SCENES[id](o, pg.arena)
	for _, q in pg.arena:GetDescendants() do -- so that the colours come out as they are written
		if not q:IsA("BasePart") then continue end
		if q.Name == "Sky" then q.Material, q.Color = Enum.Material.Neon, Paint.glowing(q.Color) elseif q.Material ~= Enum.Material.Neon then q.Color = Paint.lit(q.Color) end
	end
	pg.arena.Parent = workspace:WaitForChild("World")
	local exit = pg.arena:FindFirstChild("Out")
	World.prompt(exit, "Close the page", "THE ARCHIVE", 7).Triggered:Connect(function(who) if inside[who] == pg then out(who) end end)
	local e = Enemies.spawn(id, CFrame.lookAt(o + V(0, 6, -8), o + V(0, 6, 16)), pg.zone, { quiet = true, floor = o, onDeath = function() won(pg) end,
		over = id == "condesce" and { acts = { { id = "beams", every = 14, late = 4, warn = 1.8, dur = 9, spin = 0.62, dmg = 0.8 } } } or nil })
	pg.e, e.room = e, ROOM
	e.struck = function(who, what) pg.caught[who] = pg.caught[who] or {} pg.caught[who][what] = true end
	e.stunUntil, e.dummyImmune = math.huge, true
	Combat.enemies[e] = nil -- not until it starts
	into(pl, pg)
	Data.toast(pl, "ANYONE IN THE ARCHIVE CAN FOLLOW YOU IN UNTIL IT STARTS", "2ED73A")
	local t, a = TALK[id], An.list[id]
	local go = { t[2][2][1], act = function() begin(pg) end }
	local c = { title = a.short, color = a.glow, anywhere = true, model = e.model, start = function() return "hello" end,
		nodes = { hello = { text = t[1], choices = { { t[2][1][1], to = "more" }, go } }, more = { text = t[2][1][2], choices = { go } } } }
	task.delay(3.4, function() if inside[pl] == pg and not pg.t0 then Adventure.show(pl, c, "hello") end end)
	task.delay(27, begin, pg) -- they have waited long enough
end
function Archive.turnBack(pl) -- the button: out of the page, into the room
	if not inside[pl] then return false end
	out(pl)
	return true
end
function Archive.leave(pl, stay) -- stay: something else is about to move them (the gate button)
	if not pl:GetAttribute("Archive") then return end
	out(pl, true)
	pl:SetAttribute("Archive", nil)
	pl:SetAttribute("Safe", nil)
	if not stay and pl.Character then
		Gallery.enter(pl)
		Place(pl.Character, CF(Content.GALLERY + V(30, 4, -66)))
	end
end
Players.PlayerRemoving:Connect(function(pl) out(pl, true) end)

------------------------------------------------------------------ SCENES: a page each. Flat colours and black, as the tale is drawn; the floor is always the same clear round.
function SCENES.floor(o, parent)
	for i = 0, 23 do -- nobody walks off the paper
		local c = CF(o) * A(0, i / 24 * math.pi * 2, 0) * CF(0, 0, -(ROOM + 3))
		K.part(V(12, 40, 1), c * CF(0, 20, 0), Color3.new(), nil, parent, { Transparency = 1, CanCollide = true, CastShadow = false })
	end
	local exit = K.cyl(0.12, 4, CF(o + V(0, 0.08, ROOM - 4)), hex("A6FF45"), "Neon", parent, { CanQuery = true, CastShadow = false })
	exit.Name = "Out"
	for i = 0, 4 do K.light(K.part(V(0.4, 0.4, 0.4), CF(o + V(i == 0 and 0 or math.cos(i * 1.57) * 26, 24, i == 0 and 0 or math.sin(i * 1.57) * 26)), Color3.new(), nil, parent, { Transparency = 1 }), hex("FFFFFF"), 60, 0.2) end
end
local function ground(o, parent, color, mat) K.cyl(4, ROOM * 2 + 8, CF(o + V(0, -2, 0)), hex(color), mat or "SmoothPlastic", parent, { CanCollide = true }) end
local function sky(o, parent, bands, far) -- { from height, to height, colour }..., like sheets of cut paper standing round it
	for _, b in bands do
		for i = 0, 19 do
			local c = CF(o) * A(0, i / 20 * math.pi * 2, 0) * CF(0, 0, -(far or 92))
			K.part(V((far or 92) * 0.33, b[2] - b[1], 1), c * CF(0, (b[1] + b[2]) / 2, 0), hex(b[3]), nil, parent, { CastShadow = false, Name = "Sky" })
		end
	end
end
local function moons(o, parent) -- Alternia's two
	K.ball(16, CF(o + V(-46, 58, -66)), hex("E8508A"), "Neon", parent, { CastShadow = false })
	K.ball(8, CF(o + V(-14, 70, -76)), hex("5AD04A"), "Neon", parent, { CastShadow = false })
end
local function ship(o, parent, id, wood, sail, rail) -- a deck, its rail, and two masts beyond it
	ground(o, parent, wood, "WoodPlanks")
	for i = -5, 5 do K.part(V(0.16, 0.05, math.sqrt(math.max((ROOM + 3) ^ 2 - (i * 7.4) ^ 2, 0)) * 2), CF(o + V(i * 7.4, 0.03, 0)), hex("05060A"), nil, parent) end
	for i = 0, 35 do
		local c = CF(o) * A(0, i / 36 * math.pi * 2, 0) * CF(0, 0, -(ROOM + 2.4))
		K.cyl(3.6, 0.6, c * CF(0, 1.8, 0), hex(rail), "SmoothPlastic", parent)
		K.part(V(7.7, 0.5, 0.8), c * CF(0, 3.7, 0), hex(rail), "SmoothPlastic", parent)
	end
	for _, z in { -52, 56 } do
		K.cyl(64, 2.6, CF(o + V(0, 28, z)), hex("0A0A10"), "SmoothPlastic", parent)
		for k = 0, 1 do
			K.cyl(44 - k * 14, 1, CF(o + V(0, 26 + k * 22, z)) * A(0, 0, math.pi / 2), hex("0A0A10"), "SmoothPlastic", parent)
			K.part(V(40 - k * 14, 17, 0.6), CF(o + V(0, 35.5 + k * 21, z + 1)) * A(0.08, 0, 0), hex(sail), "SmoothPlastic", parent)
		end
		sign3d(id, CF(o + V(0, 35.5, z + (z < 0 and 1.8 or -0.4))) * A(0, z < 0 and math.pi or 0, 0), 13, An.list[id].glow, parent, 1.1, "Neon")
	end
	K.cyl(0.5, 178, CF(o + V(0, -7, 0)), hex("07131C"), "SmoothPlastic", parent) -- the sea
end
function SCENES.mindfang(o, parent)
	ship(o, parent, "mindfang", "2E4A6C", "0A3A66", "1A3048")
	sky(o, parent, { { -8, 16, "12406E" }, { 16, 44, "0C2A50" }, { 44, 96, "081A36" } })
	moons(o, parent)
	for i = 0, 6 do -- plunder
		local a = 0.5 + i * 0.9
		local c = CF(o + V(math.cos(a) * 38, 0, math.sin(a) * 38)) * A(0, a, 0)
		if i % 2 == 0 then K.part(V(3.4, 2.2, 2.2), c * CF(0, 1.1, 0), hex("0E1A2A"), "Wood", parent) K.part(V(3.6, 0.4, 2.4), c * CF(0, 2.3, 0), hex("E7C94B"), "SmoothPlastic", parent)
		else for k = 0, 3 do K.ball(1.2, c * CF(k % 2 * 1.2, 0.5 + k // 2, k // 2 * 0.4), hex("2A9AE0"), "Glass", parent) end end
	end
end
function SCENES.dualscar(o, parent)
	ship(o, parent, "dualscar", "4C3460", "4A0A5A", "301A40")
	sky(o, parent, { { -8, 20, "4E1A6C" }, { 20, 50, "34104E" }, { 50, 96, "1E0A30" } })
	for i = 0, 17 do -- cloud, low and heavy
		local a = i * 2.4
		K.ball(16 + i % 4 * 6, CF(o + V(math.cos(a) * (80 + i % 3 * 4), 46 + i % 5 * 5, math.sin(a) * (80 + i % 3 * 4))), hex(i % 2 == 0 and "280E3C" or "3E1A58"), "SmoothPlastic", parent, { CastShadow = false, Name = "Sky" })
	end
end
function SCENES.redglare(o, parent)
	ground(o, parent, "0E5A5E", "SmoothPlastic")
	for i = 0, 3 do K.cyl(0.05, 70 - i * 18, CF(o + V(0, 0.02 + i * 0.012, 0)), hex(i % 2 == 0 and "0A4448" or "0E5A5E"), "SmoothPlastic", parent) end
	sign3d("redglare", CF(o + V(0, 0.1, 0)) * A(math.pi / 2, 0, 0), 22, "B80E14", parent, 1.4)
	sky(o, parent, { { -4, 22, "5A0A0C" }, { 22, 52, "8E1216" }, { 52, 96, "B81A1E" } })
	for ring = 0, 2 do -- the gallery: black shapes and bright horns
		local n = 26 + ring * 4
		K.cyl(0.1, 0.1, CF(o), Color3.new(), nil, parent)
		for i = 0, n - 1 do
			local a = i / n * math.pi * 2 + ring * 0.1
			if ring == 0 and math.abs(math.sin(a) + 1) < 0.12 then continue end
			local c = CF(o) * A(0, a, 0) * CF(0, 1 + ring * 4.5, -(48 + ring * 6))
			K.ball(3.6, c * CF(0, 3.2, 0), hex("060608"), "SmoothPlastic", parent, { CastShadow = false })
			K.part(V(4.2, 3.6, 2), c * CF(0, 0.4, 0), hex("060608"), "SmoothPlastic", parent, { CastShadow = false })
			local h, t = 1.4 + (i * 7 % 5) * 0.5, 0.15 + (i * 3 % 4) * 0.2
			for s = -1, 1, 2 do K.part(V(0.5, h, 0.5), c * CF(s * 0.9, 4.8 + h / 2, 0) * A(0, 0, -s * t), hex(i % 3 == 0 and "F6BE0C" or "F26A10"), "SmoothPlastic", parent, { CastShadow = false }) end
		end
	end
	local desk = CF(o + V(0, 0, -47)) -- where His Tyranny would sit
	K.part(V(20, 16, 6), desk * CF(0, 8, 0), hex("083034"), "SmoothPlastic", parent)
	K.part(V(22, 1, 7), desk * CF(0, 16.4, 0), hex("20D0D0"), "SmoothPlastic", parent)
	K.cyl(3, 2, desk * CF(5, 18.4, 0) * A(0, 0, 1.2), hex("060608"), "SmoothPlastic", parent)
end
function SCENES.darkleer(o, parent)
	ground(o, parent, "4A5078", "Slate")
	sky(o, parent, { { -4, 60, "10142C" } }, 58)
	K.cyl(2, 120, CF(o + V(0, 58, 0)), hex("06070E"), "Slate", parent)
	for i = 0, 33 do -- the walls of it, and what hangs off the roof
		local a, d = i / 34 * math.pi * 2, 47 + i * 5 % 4 * 1.6
		local h = 12 + i * 7 % 5 * 6
		K.part(V(11, h, 10), CF(o + V(math.cos(a) * d, h / 2 - 1, math.sin(a) * d)) * A(0.12, a * 3, 0.1 - i % 3 * 0.1), hex(i % 2 == 0 and "343A60" or "424A78"), "Slate", parent)
		if i % 2 == 0 then K.part(V(3, 10 + i % 5 * 3, 3), CF(o + V(math.cos(a * 2.6) * (d * 0.75), 50, math.sin(a * 2.6) * (d * 0.75))) * A(0, a, 0.05), hex("2A3054"), "Slate", parent) end
	end
	local bench = CF(o + V(-27, 0, -26)) * A(0, math.rad(45), 0) -- his work, and hers
	K.part(V(11, 0.8, 4), bench * CF(0, 4, 0), hex("3A3C50"), "Metal", parent, { CanCollide = true })
	for _, x in { -5, 5 } do K.part(V(0.8, 4, 3.6), bench * CF(x, 2, 0), hex("2A2C3C"), "Metal", parent, { CanCollide = true }) end
	for i, q in { { -2.6, 1 }, { -1, 0.9 } } do K.cyl(1.8, q[2], bench * CF(q[1], 4.9, 0) * A(0, 0, math.pi / 2), hex(i == 1 and "8C94B8" or "6A7298"), "Metal", parent) end -- an arm, nearly finished
	K.ball(1, bench * CF(0.2, 4.9, 0), hex("8C94B8"), "Metal", parent)
	for k = -1, 1 do K.part(V(0.9, 0.2, 0.2), bench * CF(1, 4.9, k * 0.3), hex("6A7298"), "Metal", parent) end
	K.ball(2, bench * CF(3.8, 5.4, 0), hex("FFFFFF"), "Neon", parent) -- the oracle
	K.light(K.part(V(0.2, 0.2, 0.2), bench * CF(3.8, 7, 0), Color3.new(), nil, parent, { Transparency = 1 }), hex("E0E8FF"), 24, 1.2)
	for i = 0, 5 do -- broken bows: he can't help it
		local a = 2.2 + i * 0.5
		K.part(V(0.3, 0.3, 4 + i % 3), CF(o + V(math.cos(a) * 37, 0.3, math.sin(a) * 37)) * A(0, i * 1.7, 0), hex("4A6AF0"), "SmoothPlastic", parent)
	end
end
function SCENES.highblood(o, parent)
	ground(o, parent, "1E0A34", "SmoothPlastic")
	for i = 0, 11 do K.part(V(ROOM * 2, 0.05, 0.4), CF(o + V(0, 0.03, 0)) * A(0, i / 12 * math.pi, 0), hex("2B0F4A"), nil, parent) end
	sky(o, parent, { { -4, 34, "2B0057" }, { 34, 60, "1E003E" } }, 58)
	K.cyl(2, 120, CF(o + V(0, 60, 0)), hex("10001F"), "SmoothPlastic", parent)
	local PAINT = { "A10000", "A15000", "A1A100", "416600", "008141", "008282", "005682", "000056", "6A006A", "77003C" }
	local r = Random.new(413)
	for i = 1, 74 do -- floor to ceiling, in everybody's colour
		local a, y = r:NextNumber(0, math.pi * 2), r:NextNumber(3, 40)
		local c = CF(o) * A(0, a, 0) * CF(0, y, -55.6 + i * 0.004)
		local col = hex(PAINT[(i - 1) % #PAINT + 1])
		K.cyl(0.3, r:NextNumber(2, 7), c * A(math.pi / 2, 0, 0), col, "SmoothPlastic", parent, { CastShadow = false })
		K.part(V(r:NextNumber(0.5, 1.2), r:NextNumber(4, 14), 0.3), c * CF(r:NextNumber(-1, 1), -4, 0), col, "SmoothPlastic", parent, { CastShadow = false })
	end
	for i = 0, 9 do
		local a = (i + 0.5) / 10 * math.pi * 2
		K.cyl(58, 5, CF(o + V(math.cos(a) * 49, 29, math.sin(a) * 49)), hex("14002A"), "SmoothPlastic", parent)
	end
	local t = CF(o + V(0, 0, -44)) -- the throne (05414)
	K.part(V(16, 4, 10), t * CF(0, 2, 0), hex("14002A"), "SmoothPlastic", parent)
	K.part(V(11, 5, 6), t * CF(0, 6, 0), hex("5A1AA0"), "SmoothPlastic", parent)
	K.part(V(11, 22, 1.6), t * CF(0, 15, -2.6), hex("5A1AA0"), "SmoothPlastic", parent)
	for s = -1, 1, 2 do K.part(V(1.8, 5, 6), t * CF(s * 6, 9, 0), hex("3E0F78"), "SmoothPlastic", parent) K.ball(3, t * CF(s * 5.4, 27, -2.6), hex("8A3AF0"), "SmoothPlastic", parent) end
	sign3d("highblood", t * CF(0, 17, -1.6) * A(0, math.pi, 0), 7, "E8D8FF", parent, 0.6)
end
function SCENES.summoner(o, parent)
	ground(o, parent, "6A2A0A", "Slate")
	sky(o, parent, { { -6, 14, "FF7A1E" }, { 14, 36, "D8280E" }, { 36, 62, "A00E10" }, { 62, 98, "5E060C" } })
	for i = 0, 25 do -- smoke and fire
		local a, y = i * 2.4, i % 5 * 11
		K.ball(18 + i % 4 * 7, CF(o + V(math.cos(a) * (70 + i % 3 * 6), y, math.sin(a) * (70 + i % 3 * 6))), hex(({ "C01A10", "8E0E10", "E8481A", "6A0A0E" })[i % 4 + 1]), "SmoothPlastic", parent, { CastShadow = false, Name = "Sky" })
	end
	for i = 0, 11 do -- the cavalry's banners
		local c = CF(o) * A(0, (i + 0.5) / 12 * math.pi * 2, 0) * CF(0, 0, -(ROOM + 6 + i % 3 * 3))
		K.cyl(22, 0.6, c * CF(0, 9, 0) * A(0, 0, (i % 3 - 1) * 0.06), hex("0A0606"), "SmoothPlastic", parent)
		K.part(V(7, 9, 0.3), c * CF(3.4, 15, 0), hex(i % 2 == 0 and "A15000" or "0A0606"), "SmoothPlastic", parent, { CastShadow = false })
		sign3d("summoner", c * CF(3.4, 15, 0.4) * A(0, math.pi, 0), 4.6, i % 2 == 0 and "0A0606" or "FF9A30", parent, 0.45)
	end
	for i = 0, 8 do K.part(V(3 + i % 3, 1 + i % 2, 3), CF(o + V(math.cos(i * 2.1) * 39, 0.3, math.sin(i * 2.1) * 39)) * A(0.3, i, 0.2), hex("4A1C08"), "Slate", parent) end
end
function SCENES.condesce(o, parent)
	ground(o, parent, "C00A0E", "SmoothPlastic")
	for i = 0, 2 do K.cyl(0.05, 76 - i * 22, CF(o + V(0, 0.02 + i * 0.012, 0)), hex(i % 2 == 0 and "A0060A" or "C00A0E"), "SmoothPlastic", parent) end
	sign3d("condesce", CF(o + V(0, 0.1, 0)) * A(math.pi / 2, 0, 0), 20, "FFFFFF", parent, 1)
	sky(o, parent, { { -4, 12, "8E0408" }, { 12, 34, "04040A" }, { 34, 62, "8E0408" } }, 56)
	K.cyl(2, 116, CF(o + V(0, 62, 0)), hex("6A0206"), "SmoothPlastic", parent)
	local r = Random.new(612)
	for _ = 1, 90 do -- stars, through the glass
		local c = CF(o) * A(0, r:NextNumber(0, math.pi * 2), 0) * CF(0, r:NextNumber(13, 33), -53.6)
		K.ball(r:NextNumber(0.2, 0.6), c, hex("FFFFFF"), "Neon", parent, { CastShadow = false })
	end
	for i = 0, 19 do K.part(V(1, 24, 1.4), CF(o) * A(0, i / 20 * math.pi * 2, 0) * CF(0, 23, -53), hex("5A0004"), "SmoothPlastic", parent) end
	-- the Helmsman's place, let down from the roof (05960): cables, and no more of him than the light
	for i = 0, 17 do
		local a, d = i * 2.4, 1 + i % 5 * 1.7
		local lean = A(0.12 * math.sin(i * 1.7), 0, 0.14 * math.cos(i * 2.3))
		K.cyl(34 - i % 4 * 2, 1 + i % 3 * 0.5, CF(o + V(math.cos(a) * d, 45, math.sin(a) * d)) * lean, hex(i % 2 == 0 and "6A0A3E" or "90145A"), "SmoothPlastic", parent, { CastShadow = false })
	end
	K.ball(4, CF(o + V(-1.6, 27, 0)), hex("FF1A1A"), "Neon", parent, { CastShadow = false })
	K.ball(4, CF(o + V(1.6, 27, 0)), hex("2A3AFF"), "Neon", parent, { CastShadow = false })
end

function Archive.build()
	buildRoom()
	m.Parent = workspace:WaitForChild("World")
end

------------------------------------------------------------------ shortcuts for testing (Main's "dev" command)
do -- Studio's dev command (Main), and a test on a shielded profile (server/Owner)
	function Archive.dev(pl, a) -- { id, piece or "all" or "forget" or "proof" }
		local p = Data.get(pl)
		if type(a) ~= "table" or not An.list[a.id] then return end
		if a.piece == "forget" then p.Anc[a.id] = nil if p.Heirloom == a.id then p.Heirloom = nil end Data.push(pl)
		elseif a.piece == "proof" then file(p, a.id).proof = true
		else for _, d in An.pieces do if a.piece == "all" or a.piece == d.id then Archive.find(pl, a.id, d.id) end end end
	end
	function Archive.peek() -- the pages that are open: for the test hook
		return slots, inside, begin
	end
end

return Archive
