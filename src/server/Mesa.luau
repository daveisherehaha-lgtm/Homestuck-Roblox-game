--[[ The Beat Mesa, on the Land of Heat and Clockwork: a plateau shaped like a record, standing on gears over the lava (act 5 act 2:
page 5528 from the side, 5529 from above). A place to strife. The record is turning, slowly: it carries whoever stands on it, more the
further out they are, and the middle hardly at all. The gears at the spindle are the only cover, so it is the same for everyone.
The gears it stands on, the lava and the light coming down are the client's (client/Arena, BUILD.mesa). ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local K = require(Shared.Sets)
local V, CF, A, hex = Vector3.new, CFrame.new, CFrame.Angles, B.hex

local Mesa = {}
Mesa.R = 60
Mesa.TURN = 0.08 -- radians a second: nearly 5 studs a second at the rim (a player runs 18)
function Mesa.build(O, m)
	local R = Mesa.R
	local disc = K.cyl(5, R * 2, CF(O + V(0, -2.5, 0)), hex("3A323C"), nil, m, { CanCollide = true, CanQuery = true })
	disc.Name = "Record"
	disc.AssemblyAngularVelocity = V(0, Mesa.TURN, 0) -- anchored: the record stays, and what stands on it is carried
	m.PrimaryPart = disc
	m:SetAttribute("Turn", Mesa.TURN)
	for i = 0, 8 do -- the grooves, each band a hair above the one outside it
		K.cyl(0.1, (R - 1 - i * 5) * 2, CF(O + V(0, i * 0.012 - 0.04, 0)), hex(i % 2 == 0 and "6A5C6C" or "4C414E"), nil, m, { CastShadow = false })
	end
	-- the light lying across it, as drawn: two bright wedges, brown either side of them. It stays put while the record turns
	for s = -1, 1, 2 do
		for i = 0, 8 do
			local r = 17 + i * 4.8
			K.part(V(r * 0.8, 0.05, 4.8), CF(O + V(0, 0.07, s * r)), hex("7E5054"), nil, m, { CastShadow = false })
			K.part(V(r * 0.52, 0.05, 4.8), CF(O + V(0, 0.085, s * r)), hex("A87A6C"), nil, m, { CastShadow = false })
			K.part(V(r * 0.2, 0.05, 4.8), CF(O + V(0, 0.1, s * r)), hex("F4ECC8"), nil, m, { CastShadow = false })
		end
	end
	K.cyl(0.1, 29, CF(O + V(0, 0.1, 0)), hex("D8240C"), nil, m, { CastShadow = false }) -- the label
	K.cyl(0.1, 14, CF(O + V(0, 0.14, 0)), hex("2A2A12"), nil, m, { CastShadow = false })
	-- the spindle: gears stacked round it
	for i, g in { { 10, "B8281A" }, { 8.4, "E8402A" }, { 9.4, "9A1E14" }, { 7, "E8402A" } } do
		K.gear(CF(O + V(0, i * 2.2 - 1.1, 0)) * A(math.pi / 2, 0, 0) * A(0, 0, i * 0.4), g[1], hex(g[2]), hex("5A120C"), m, 2.2)
	end
	K.cyl(8.8, 9, CF(O + V(0, 4.4, 0)), hex("7A1810"), "Metal", m, { CanCollide = true, CanQuery = true })
	for i = 1, 24 do -- nobody goes over the edge
		local a = i / 24 * math.pi * 2
		B.part({ Size = V(R * 0.28, 60, 2), CFrame = CF(O) * A(0, a, 0) * CF(0, 30, R + 0.4), Transparency = 1, Parent = m })
	end
end

return Mesa
