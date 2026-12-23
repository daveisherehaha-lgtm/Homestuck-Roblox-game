--[[ Leaves out what is too far away to see. Every place in the game stands in the same world, thousands of studs apart, and Roblox drew all of them all
the time: a third of the triangles and two fifths of the draw calls of a fight went on floors nobody was on.
The world's still parts are sorted into cubes CELL studs wide. A cube further than REACH from the camera and from your own body has its parts made
invisible on this client only (LocalTransparencyModifier), and signs get a distance past which they aren't drawn. Nothing is moved, unparented or made passable, so scripts and floors never notice. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CELL, REACH = 1000, 2600 -- a cube's corner is 870 from its middle, so nothing nearer than 1700 is ever left out
local BIG = 600 -- a sky or a sea: leave it
local SIGNS = 1700 -- how far a sign (SurfaceGui) without a limit of its own is drawn. Each costs more than a tree

local cells = {} -- [cube] = { mid, hidden, parts = { [part] = true, or 1 while it is left out } }
local home = {} -- [part] = its cube

local function add(p)
	if p:IsA("SurfaceGui") then
		if p.MaxDistance == 0 then p.MaxDistance = SIGNS end
		return
	end
	if home[p] or not p:IsA("BasePart") or not p.Anchored or p.Transparency >= 1 or p.Size.Magnitude > BIG or p.Name == "FireplaceDark" then return end
	local up = p.Parent
	if up and (up:HasTag("HS_Frog") or up.Parent and up.Parent:HasTag("HS_Frog")) then return end -- client/Adventure hides those itself
	local at = p.Position
	local x, y, z = math.round(at.X / CELL), math.round(at.Y / CELL), math.round(at.Z / CELL)
	local key = x .. "," .. y .. "," .. z
	local c = cells[key]
	if not c then
		c = { mid = Vector3.new(x, y, z) * CELL, hidden = false, parts = {} }
		cells[key] = c
	end
	c.parts[p], home[p] = true, c
	if c.hidden and p.LocalTransparencyModifier == 0 then c.parts[p], p.LocalTransparencyModifier = 1, 1 end
end
local function remove(p)
	local c = home[p]
	if c then c.parts[p], home[p] = nil, nil end
end

local function set(c, hidden)
	c.hidden = hidden
	for p, was in c.parts do
		if hidden and p.LocalTransparencyModifier == 0 then c.parts[p], p.LocalTransparencyModifier = 1, 1
		elseif not hidden and was == 1 then c.parts[p], p.LocalTransparencyModifier = true, 0 end
	end
end

task.spawn(function()
	local world = workspace:WaitForChild("World")
	world.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") or d:IsA("SurfaceGui") then task.delay(1, function() if d:IsDescendantOf(world) then add(d) end end) end -- many are put in the world first and in their place after
	end)
	world.DescendantRemoving:Connect(remove)
	for _, d in world:GetDescendants() do add(d) end
	-- After the camera has moved for this frame, so that a cut or a teleport never shows an empty place
	RunService:BindToRenderStep("HS_Far", Enum.RenderPriority.Last.Value + 1, function()
		local eye = workspace.CurrentCamera.CFrame.Position
		local char = Players.LocalPlayer.Character
		local me = char and char.PrimaryPart and char.PrimaryPart.Position or eye
		for key, c in cells do
			local hidden = (c.mid - eye).Magnitude > REACH and (c.mid - me).Magnitude > REACH
			if hidden ~= c.hidden then set(c, hidden) end
			if next(c.parts) == nil then cells[key] = nil end
		end
	end)
end)

return nil
