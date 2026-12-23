--[[ What an underling leaves behind (pages 2099, 2306, 2783): grist as the comic draws it. Most kinds are a gem cut in five; chalk is a cube,
amber and tar are drops, mercury is a blob. One mesh a kind, built once and cloned. Until they are ready, or if meshes are switched off
in the place's settings, there is a plain cube instead. ]]

local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Content = require(Shared.Content)
local Sculpt = require(script.Parent.Sculpt)

local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local UP = A(math.pi / 2, 0, 0) -- a ring lying flat
local SHAPE = { Chalk = "cube", Marble = "cube", Amber = "drop", Tar = "drop", Mercury = "blob" }
local WHITE = Color3.new(1, 1, 1)

local function rings(list, n)
	local out = {}
	for i, q in list do out[i] = { cf = CF(0, q[1], 0) * UP * A(0, 0, q[3] or 0), rx = q[2], ry = q[2] } end
	return Sculpt.shape():loft(out, n)
end
local MAKE = {
	gem = function() return rings({ { 0.62, 0 }, { 0.12, 0.66 }, { -0.3, 0.6 }, { -0.44, 0.4 } }, 5), 5 end,
	cube = function() return rings({ { 0.44, 0.62, math.pi / 4 }, { -0.44, 0.62, math.pi / 4 } }, 4), 4 end,
	drop = function() return rings({ { 0.78, 0 }, { 0.5, 0.14 }, { 0.2, 0.33 }, { -0.08, 0.45 }, { -0.32, 0.4 }, { -0.5, 0.22 }, { -0.56, 0 } }, 14) end,
	blob = function() return rings({ { 0.3, 0 }, { 0.26, 0.34 }, { 0.12, 0.6 }, { -0.08, 0.64 }, { -0.24, 0.42 }, { -0.3, 0 } }, 16) end,
}

local ready = {} -- colour -> MeshPart
local function build(name, color)
	local base = B.hex(color):Lerp(Color3.new(), name == "Tar" and 0 or 0.3) -- it glows: written full it would burn out
	local shape, sides = MAKE[SHAPE[name] or "gem"]()
	if sides then -- every facet its own shade, the way a cut stone catches light
		for i, t in shape.T do t.c = ({ base:Lerp(WHITE, 0.3), base, base:Lerp(WHITE, 0.2), base:Lerp(Color3.new(), 0.4), base:Lerp(WHITE, 0.08) })[(sides == 5 and (i > 5 and math.ceil((i - 5) / 2) + 2 or i) or math.ceil(i / 2)) % 5 + 1] end
	end
	local made = require(script.Parent.Carve)({ { shape, { color = base, crease = sides and 10 or nil, ink = 0 } } })
	made.body.Name = "Grist"
	made.body.Material = name == "Tar" and Enum.Material.SmoothPlastic or Enum.Material.Neon
	made.body.CastShadow = false
	ready[color] = made.body
end
task.spawn(function()
	for _, g in Content.grist do
		local ok, why = pcall(build, g[1], g[2])
		if not ok then warn("Grist: " .. tostring(why)) end
	end
	local function cut(cube) -- the piles in the lobby (server/World): cubes until here
		local p = ready[cube:GetAttribute("Grist")]
		if not p then return end
		p = p:Clone()
		p.Size, p.CFrame, p.Parent = p.Size * cube.Size.X * 1.1, cube.CFrame, cube
		cube.Transparency = 1
	end
	CollectionService:GetInstanceAddedSignal("HS_Grist"):Connect(cut)
	for _, cube in CollectionService:GetTagged("HS_Grist") do cut(cube) end
end)

return function(color, parent)
	local p = ready[color] and ready[color]:Clone()
	if not p then return nil end
	p.Size *= 1.15
	p.Parent = parent
	return p
end
