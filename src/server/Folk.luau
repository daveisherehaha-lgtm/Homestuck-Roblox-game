--[[ Somebody of client/Consorts standing in a place: what the server puts down for the sculpted body to stand in for (client/Creatures does the
same for the Exiles and the Crew). The coloured lump is seen only where sculpted bodies can't be drawn. ]]

local CollectionService = game:GetService("CollectionService")
local B = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Builders"))

local Folk = {}
local V, CF = Vector3.new, CFrame.new
local TALL = { salamander = 3.4, turtle = 3.2, crocodile = 4.6, iguana = 3.9 }
Folk.COLOR = { salamander = "E0B020", turtle = "E04CC0", crocodile = "D82018", iguana = "2478E0" }

function Folk.new(kind, name, cf, scale, look) -- cf: the ground they stand on, looking the way they look
	scale = scale or 1
	local h = TALL[kind] * scale
	local m = Instance.new("Model")
	m.Name = name
	m:SetAttribute("Kind", kind)
	m:SetAttribute("Look", look or 1)
	local root = B.part({ Name = "HumanoidRootPart", Size = V(1.4 * scale, h, 1.4 * scale), CFrame = cf * CF(0, h / 2, 0), Transparency = 1, Parent = m })
	local hum = Instance.new("Humanoid")
	hum.RequiresNeck, hum.BreakJointsOnDeath, hum.EvaluateStateMachine, hum.HipHeight = false, false, false, 0
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.Parent = m
	local lump = B.ellipsoid(V(1.3 * scale, h, 1.2 * scale), Folk.COLOR[kind], root.CFrame, m)
	lump.CanCollide, lump.CanQuery, lump.CanTouch, lump.Anchored = false, false, false, true
	m.PrimaryPart = root
	m:ScaleTo(scale) -- so that the sculpted body comes out this size; what is above was made at it
	root.Size, root.CFrame, lump.Size, lump.CFrame = V(1.4 * scale, h, 1.4 * scale), cf * CF(0, h / 2, 0), V(1.3 * scale, h, 1.2 * scale), cf * CF(0, h / 2, 0)
	CollectionService:AddTag(m, "HS_Sculpted")
	return m
end
return Folk
