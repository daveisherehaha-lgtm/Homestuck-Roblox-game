--[[ Where the two Denizens live (shared/Denizens says who they are and how they lie). Each is a chamber of its own, far from everything:
Typheus at the bottom of the old pipe on the Land of Wind and Shade (07083, 07084: blue rock, a teal wall full of pipes), once the imps are out of it;
Yaldabaoth behind the door with a keyhole in the room behind the Trophy Hall's fireplace (05993, 08053 to 08059: red stone, a path between fires),
for whoever has opened the last depth. He was the Denizen of the boy who became the one standing in that room.
The server builds the rock and makes the body solid; client/Lairs brings it to life for each player. Nobody fights him: you can ask him for an audience (server/Audience). ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local Content = require(Shared.Content)
local Exhibits = require(Shared.Exhibits)
local Den = require(Shared.Denizens)
local Data = require(script.Parent.Data)
local Place = require(script.Parent.Place)
local World = require(script.Parent.World)
local Audience = require(script.Parent.Audience)

local Denizens = {}
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex
local R = 112 -- how wide a chamber is, from its middle
local home = {} -- player -> { safe, zone }: where they came in from, handed back when they leave

-- open: whether this save may go in. shut: what they are told if not. back: where the way out puts them.
local WAYS = {
	typheus = { floor = "33447C", stone = "41418C", wall = "1C5052", crack = "05060F", glow = "7FB2FF", back = Content.ADVENTURE + V(63, 4, -44),
		open = function(p) return p.Adventure.impQuest == "done" end, shut = "SOMETHING DOWN THERE IS BREATHING. THE IMPS WON'T LET YOU NEAR IT." },
	yaldabaoth = { floor = "A01A0C", stone = "6A1208", wall = "6A180A", crack = "7A2404", glow = "FFC060", back = Content.GALLERY + V(-7, 4, -57),
		open = Exhibits.arrived, shut = "LOCKED. IT OPENS FOR SOMEBODY WHO HAS BEEN ALL THE WAY DOWN." },
}

local function chamber(id)
	local def, way, O = Den.list[id], WAYS[id], Den.list[id].at
	local m = Instance.new("Model")
	m.Name = "Lair_" .. id
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local function deco(size, cf, color, mat, props) return K.part(size, cf, hex(color), mat, m, props) end
	local function lamp(p, range, bright, color) -- light with nothing to see it come from
		K.light(deco(V(0.4, 0.4, 0.4), CF(O + p), way.glow, nil, { Transparency = 1, CastShadow = false }), hex(color or way.glow), range, bright)
	end
	local function spike(cf, w, h, color, mat) -- a four-sided point standing on cf; turn cf over and it hangs
		for s = 0, 3 do
			local p = Instance.new("CornerWedgePart")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Color, p.Material, p.Size = hex(color), mat or Enum.Material.SmoothPlastic, V(w / 2, h, w / 2)
			p.CFrame = cf * A(0, s * math.pi / 2, 0) * CF(-w / 4, h / 2, w / 4)
			p.Parent = m
		end
	end
	K.cyl(4, R * 2 + 20, CF(O + V(0, -2, 0)), hex(way.floor), "Slate", m, { CanCollide = true })
	for i = 1, 28 do -- the wall: rock to a third of the way up, and the dark above it
		local a = (i + 0.5) / 28 * math.pi * 2
		local cf = CF(O) * A(0, a, 0)
		local tone = hex(way.wall):Lerp(Color3.new(), (i * 7 % 5) * 0.025)
		K.part(V(28, 70, 6), cf * CF(0, 33, R + i % 3), tone, "Slate", m, { CanCollide = true })
		K.part(V(28, 120, 6), cf * CF(0, 126, R + i % 3), Color3.new(), "SmoothPlastic", m, { CanCollide = true })
	end
	K.cyl(2, R * 2 + 20, CF(O + V(0, 186, 0)), Color3.new(), "SmoothPlastic", m)
	local rng = Random.new(#id)
	for i = 1, 26 do -- broken ground, clear of the way in
		local a = rng:NextNumber(-2.5, 2.5) + math.pi / 2
		local far = rng:NextNumber(78, 104)
		local p = O + V(math.cos(a) * far, 0, math.sin(a) * far)
		deco(V(rng:NextNumber(8, 20), rng:NextNumber(3, 11), rng:NextNumber(8, 16)), CF(p) * A(rng:NextNumber(-0.25, 0.25), a, rng:NextNumber(-0.25, 0.25)), way.stone, "Slate", { CanCollide = true })
	end
	for i = 1, 16 do -- splits in the floor
		local a = i / 16 * math.pi * 2 + rng:NextNumber(-0.15, 0.15)
		local far = rng:NextNumber(60, 84)
		if math.abs(math.cos(a) * far) < 12 and math.sin(a) < 0 then continue end
		local cf = CF(O + V(math.cos(a) * far, 0.03, math.sin(a) * far)) * A(0, rng:NextNumber(0, 3), 0)
		for k = -1, 1 do deco(V(4 - math.abs(k) * 1.4, 0.08, 13), cf * CF(k * 1.6, 0, k * 11) * A(0, k * 0.4, 0), way.crack, id == "yaldabaoth" and "Neon" or "SmoothPlastic", K.NEON) end
	end

	if id == "typheus" then
		-- the pipes in the wall; the end of his tail is up one of them
		for _, q in { { 48, 44, 13 }, { -30, 52, 20 }, { 82, 50, 19 }, { -72, 28, 17 }, { 2, 78, 15 }, { -96, 60, 18 }, { 98, 22, 13 } } do
			local z = math.sqrt((R - 3) ^ 2 - q[1] ^ 2)
			local at = O + V(q[1], q[2], z)
			local cf = CFrame.lookAt(at, V(O.X, at.Y, O.Z)) * A(math.pi / 2, 0, 0)
			K.cyl(7, q[3] * 1.35, cf, hex("35363C"), "Slate", m)
			K.cyl(7.4, q[3], cf, Color3.new(), "SmoothPlastic", m)
		end
		for _, s in { -1, 1 } do K.cyl(60, 5, CF(O + V(s * 66, 30, 88)), hex("2C2E36"), "Metal", m, { CanCollide = true }) end
	else
		for i = 1, 46 do -- the cave behind him, lit from somewhere further in: rounded rock, yellow low down and dark by the top (05994)
			local a, y = rng:NextNumber(-1.75, 1.75), rng:NextNumber(0, 1) ^ 1.3 * 92
			local far = R - 6 - rng:NextNumber(0, 5)
			local tone = hex("FFB52A"):Lerp(hex("D8500E"), math.clamp(y / 40 + rng:NextNumber(-0.3, 0.3), 0, 1)):Lerp(hex("3A0C04"), math.clamp((y - 34) / 46, 0, 1))
			local rock = deco(V(rng:NextNumber(26, 52), rng:NextNumber(14, 34), 12), CF(O) * A(0, a, 0) * CF(0, y, far) * A(0, 0, rng:NextNumber(-0.4, 0.4)), "000000", "Slate", { Color = tone, CastShadow = false })
			Instance.new("SpecialMesh", rock).MeshType = Enum.MeshType.Sphere
		end
		for i, a in { -1.25, -0.72, 0.62, 0.95, 1.5 } do -- the ways further in
			local w, h = 10 + i * 5 % 7, 26 + i * 7 % 13
			local hole = deco(V(w, h, 6), CF(O) * A(0, a, 0) * CF(0, 14 + i * 5 % 9, R - 12), "120201", nil, { CastShadow = false })
			Instance.new("SpecialMesh", hole).MeshType = Enum.MeshType.Sphere
		end
		for i = 1, 34 do -- stone teeth, hanging and standing
			local a, up = rng:NextNumber(-1.7, 1.7), i % 4 == 0
			local cf = CF(O) * A(0, a, 0) * CF(0, up and 0 or rng:NextNumber(52, 78), R - rng:NextNumber(14, 24)) * A(0, math.pi / 2, 0)
			spike(up and cf or cf * A(math.pi, 0, 0), rng:NextNumber(5, 10), rng:NextNumber(12, up and 22 or 40), i % 3 == 0 and "C85A14" or "4A0C04", Enum.Material.Slate)
		end
		for i = 0, 4 do -- the fires beside the path (08055)
			for _, s in { -1, 1 } do
				local at = O + V(s * (15 + i % 2 * 4), 0, -104 + i * 13)
				for k = 1, 5 do
					local h = 4 + (i * 3 + k * 5) % 5
					local cf = CF(at + V((k - 3) * 1.5, -0.2, k % 2 * 1.4)) * A(0, math.pi / 2 + (k - 3) * 0.2, 0) * A(0.09 * (k - 3), 0, 0)
					spike(cf, 2.4, h * 1.25, "D8480A", Enum.Material.Neon)
					spike(cf * CF(-0.4, 0, 0), 1.9, h * 0.6, "FFB22E", Enum.Material.Neon)
				end
				if i % 2 == 0 then lamp(V(at.X - O.X, 5, at.Z - O.Z), 34, 0.3, "FF7A2A") end
			end
		end
	end
	for i = -3, 3 do -- the wall behind him, and a little on the ground in front; what falls on him is client/Lairs' business
		lamp(V(math.sin(i * 0.42) * 86, 32, math.cos(i * 0.42) * 86), 60, 1, id == "typheus" and "A8E8E0" or nil)
	end
	for _, s in { -1, 1 } do lamp(V(s * 44, 16, -72), 50, id == "typheus" and 0.6 or 0.18) end

	-- his body, as far as anybody can walk into it: balls along the line he lies on
	local path = def.path
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		if a[2] > 40 then continue end
		local n = math.max(1, math.ceil((V(a[1], a[2], a[3]) - V(b[1], b[2], b[3])).Magnitude / a[4]))
		for k = 0, n - 1 do
			local t = k / n
			K.ball((a[4] + (b[4] - a[4]) * t) * 2, CF(O + V(a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t)), Color3.new(), "SmoothPlastic", m, { Transparency = 1, CanCollide = true, CastShadow = false })
		end
	end

	local gate = World.pylon(O + V(0, 0, -104), m, way.glow)
	World.prompt(gate, "Go back", id == "typheus" and "THE OLD PIPE" or "THE TROPHY HALL", 9).Triggered:Connect(function(pl) Denizens.leave(pl) end)
	Audience.build(id, O + V(9, 0, -80), m, def.color)
	m.Parent = workspace:WaitForChild("World")
end

------------------------------------------------------------------ in and out
function Denizens.enter(pl, id, guest) -- guest: whatever their save says (server/OwnerPlaces)
	local p, def, way = Data.get(pl), Den.list[id], WAYS[id]
	local safe = pl:GetAttribute("Safe")
	-- only from the place his door is in, so a session or a strife can't be walked out of this way
	if not p or not safe or not pl.Character or pl:GetAttribute("Denizen") or pl:GetAttribute("Run") or pl:GetAttribute("Match") then return end
	if not guest and not way.open(p) then return Data.toast(pl, way.shut, def.color) end
	home[pl] = { safe = safe, zone = pl:GetAttribute("Zone") }
	pl:SetAttribute("Zone", nil) -- or the imps up at the pipe would still be after them (server/Enemies)
	pl:SetAttribute("Safe", def.at + Den.SPAWN) -- where falling or respawning puts you (Main, client/Main)
	pl:SetAttribute("Denizen", id) -- client/Lairs puts him there while this is set
	Place(pl.Character, CFrame.lookAt(def.at + Den.SPAWN, def.at + V(0, 4, 0)))
	Data.toast(pl, def.name, def.color)
end
function Denizens.leave(pl, stay) -- stay: something else is about to move them (the gate button)
	local id = pl:GetAttribute("Denizen")
	if not id then return end
	pl:SetAttribute("Denizen", nil)
	pl:SetAttribute("Safe", home[pl] and home[pl].safe)
	pl:SetAttribute("Zone", home[pl] and home[pl].zone)
	home[pl] = nil
	if not stay and pl.Character then Place(pl.Character, CF(WAYS[id].back)) end
end
Players.PlayerRemoving:Connect(function(pl) home[pl] = nil end)

function Denizens.build()
	for id in Den.list do chamber(id) end
	local doors = Instance.new("Model")
	doors.Name = "LairDoors"
	doors.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local function deco(size, cf, color, mat, props) return K.part(size, cf, hex(color), mat, doors, props) end
	-- the mouth of the old pipe (server/Adventure lays the pipe itself)
	local mouth = K.cyl(0.6, 3.5, CF(Content.ADVENTURE + V(69.8, 2, -52)) * A(0, 0, math.pi / 2), Color3.new(), "SmoothPlastic", doors, { CanQuery = true })
	World.prompt(mouth, "Climb in", "THE OLD PIPE", 11).Triggered:Connect(function(pl) Denizens.enter(pl, "typheus") end)
	-- the door with a keyhole, on the left as you come through the fireplace
	local cf = CF(Content.GALLERY + V(-11.9, 0, -58)) * A(0, -math.pi / 2, 0) -- faces -Z of cf: into the room
	local door = deco(V(5.4, 9, 0.6), cf * CF(0, 4.5, 0), "6E0E08", "Slate", { CanCollide = true, CanQuery = true })
	for _, s in { -1, 1 } do
		deco(V(1.5, 10.4, 1.1), cf * CF(s * 3.4, 5.2, -0.1), "8E1A10", "Slate")
		for y = 1.5, 9, 1.5 do deco(V(1.7, 0.3, 1.3), cf * CF(s * 3.4, y, -0.1), "3A0604", "Slate") end
	end
	deco(V(9.4, 1.6, 1.4), cf * CF(0, 11, -0.1), "8E1A10", "Slate")
	deco(V(4.4, 2.6, 1.2), cf * CF(0, 12.8, -0.1), "8E1A10", "Slate")
	deco(V(3, 0.5, 1.5), cf * CF(0, 12.4, -0.1), "3A0604", "Slate")
	K.cyl(0.2, 1.3, cf * CF(0, 5, -0.32) * A(math.pi / 2, 0, 0), Color3.new(), "SmoothPlastic", doors)
	deco(V(0.62, 1.7, 0.2), cf * CF(0, 4, -0.32), "000000")
	World.prompt(door, "Unlock", "A DOOR WITH A KEYHOLE", 8).Triggered:Connect(function(pl) Denizens.enter(pl, "yaldabaoth") end)
	doors.Parent = workspace:WaitForChild("World")
end

return Denizens
