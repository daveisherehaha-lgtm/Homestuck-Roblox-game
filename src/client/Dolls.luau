--[[ Posed figures of the roster for the menu world: the player's own avatar in each character's outfit, with the weapon
and idle that go with it. The server dresses them (Avatar.preview); each is asked for once and kept. ]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Poses = require(script.Parent.Poses)

local Dolls = {}
local cache, busy = {}, false

local function prepare(model, id, form)
	local c = Characters.list[id]
	local root, hum = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	hum.EvaluateStateMachine = false -- it stands where it is put
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local hand = model:FindFirstChild("RightHand")
	if hand then B.weapon(c.weapon, B.hex(c.weaponColor), hand, c.model) end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.Anchored = false, false, false, true, p == root end
	end
	model:SetAttribute("Idle", c.idle)
	model:SetAttribute("Flying", form == "GT" or nil)
	model.Name = "Doll_" .. id
	local hl = Instance.new("Highlight") -- turned on to make a silhouette of it
	hl.Enabled, hl.FillTransparency, hl.DepthMode, hl.Parent = false, 0, Enum.HighlightDepthMode.Occluded, model
	return { model = model, root = root, hl = hl, id = id, form = form, h = hum.HipHeight + root.Size.Y / 2 }
end

function Dolls.peek(id, form) return cache[id .. form] end -- without waiting
function Dolls.get(id, form) -- yields; nil if the server never answers
	local key = id .. form
	while busy do
		if cache[key] then break end
		task.wait()
	end
	if cache[key] then return cache[key] end
	busy = true
	for _ = 1, 12 do
		local sent, ok, model = pcall(Net.Request.InvokeServer, Net.Request, "preview", id, form)
		if sent and ok and model then cache[key] = prepare(model:Clone(), id, form) end
		task.wait(0.18) -- the server limits how fast requests may come
		if cache[key] then break end
		task.wait(0.3)
	end
	busy = false
	return cache[key]
end

function Dolls.put(doll, cf, parent) -- stands it on a floor at cf
	doll.root.CFrame = cf * CFrame.new(0, doll.h + (doll.form == "GT" and 0.7 or 0), 0)
	if doll.model.Parent ~= parent then
		doll.model.Parent = parent
		Poses.track(doll.model)
	end
end
function Dolls.pose(doll, name, dur) if Poses.has(name) then Poses.play(doll.model, name, dur or 2.4) end end
function Dolls.silhouette(doll, on, fill, edge)
	doll.hl.Enabled = on
	if on then doll.hl.FillColor, doll.hl.OutlineColor = fill, edge end
end
function Dolls.remove(doll) doll.model.Parent = nil end

return Dolls
