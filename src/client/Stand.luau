--[[ The turning stand in a window: the player's own avatar, dressed as somebody in one of their outfits, standing the way they stand. The wardrobe, the mastery
window and the profile all have one. Drag it to turn it.
Stand.new({ parent = the panel it fills, alive = function() is it on the screen }) ->
  show(who, skin, uid, look)  skin: a skin's id, or nil for their usual clothes. uid: on somebody else on this server, look: what they carry       play(clip, dur)  one of client/Poses' clips, once
  ready()          is somebody on it         note, view  the line at its foot and the picture         clear() ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Characters = require(Shared.Characters)
local Cards = require(Shared.Cards)
local Skins = require(Shared.Skins)
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local Poses = require(script.Parent.Poses)
local SkinFX = require(script.Parent.SkinFX)

local V, new = Vector3.new, S.new
local KEEP = 12
local Stand = {}

local kept, order = {}, {} -- the last dozen, so that going back to one is at once. All the stands share them
local using = {} -- model -> the stand that has it
local function drop(key) if using[kept[key]] then using[kept[key]].clear() end kept[key]:Destroy() kept[key] = nil table.remove(order, table.find(order, key)) end
Players.LocalPlayer.CharacterAppearanceLoaded:Connect(function() for _, key in table.clone(order) do if not using[kept[key]] then drop(key) end end end)

function Stand.new(o)
	local view = new("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(165, 165, 175), LightColor = S.C.white, LightDirection = V(-0.5, -1, 0.8), ZIndex = 2, Parent = o.parent })
	local world = new("WorldModel", { Parent = view })
	local cam = new("Camera", { FieldOfView = 34, CFrame = CFrame.lookAt(V(0, 0.9, -13), V(0, 0.15, 0)), Parent = view })
	view.CurrentCamera = cam
	local note = S.text({ Text = "", Size = UDim2.new(1, -16, 0, 14), Position = UDim2.new(0, 8, 1, -20), FontFace = S.BOLD, TextSize = S.SIZE.caption, TextColor3 = S.C.white, ZIndex = 3, Parent = o.parent })
	local self = { note = note, view = view, yaw = 0.35 }
	local shown, wanted, dragging, clip = nil, 0, nil, nil

	view.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = i.Position.X end end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then self.yaw += (i.Position.X - dragging) * 0.012 dragging = i.Position.X end
	end)
	UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = nil end end)

	function self.clear()
		if not shown then return end
		if shown.fx then shown.fx.destroy() end
		if shown.model then shown.model.Parent = nil using[shown.model] = nil end
		shown = nil
	end
	function self.show(who, skin, uid, look)
		local key = who .. ":" .. (skin or "") .. (uid and ":" .. uid or "")
		if shown and shown.key == key and not shown.failed then return end
		self.clear()
		wanted += 1
		clip = nil
		local mine, token = { key = key, who = who, skin = skin and Skins.list[skin], motors = {} }, wanted
		shown = mine
		note.Text = "FINDING IT IN YOUR SIZE..."
		task.spawn(function()
			if not kept[key] then
				local ok, m
				for try = 1, 4 do -- quick clicks can hit the server's request limit
					ok, m = UI.request("preview", who, "O", skin, uid)
					if token ~= wanted then return end
					if ok then break end
					task.wait(0.25 * try)
					if token ~= wanted then return end
				end
				if not ok or not m then note.Text = "IT WON'T COME OUT OF THE WARDROBE." mine.failed = true return end
				if not kept[key] then -- another stand may have asked for the same one meanwhile
					kept[key] = m:Clone()
					local hand, c = kept[key]:FindFirstChild("RightHand"), Characters.list[who]
					if hand then B.weapon(c.weapon, S.hex(c.weaponColor), hand, (uid and look or not uid and UI.profile and Cards.look(UI.profile, who)) or c.model) end
					table.insert(order, key)
					if #order > KEEP then drop(order[1]) end
				end
			end
			if shown ~= mine then return end
			local m = kept[key]
			if using[m] then using[m].clear() end -- another window's, and that one isn't open
			mine.model, using[m] = m, self
			m:PivotTo(CFrame.new())
			m.Parent = world
			for joint, part in Poses.JOINTS do
				local at = m:FindFirstChild(part)
				mine.motors[joint] = at and at:FindFirstChild(joint)
			end
			mine.fx = mine.skin and mine.skin.fx and SkinFX.new(mine.skin.fx, world)
			note.Text = "DRAG TO TURN"
		end)
	end
	function self.ready() return shown ~= nil and shown.model ~= nil end
	function self.play(name, dur) if Poses.has(name) then clip = { p = Poses.get(name), t = os.clock(), dur = dur } end end

	RunService.RenderStepped:Connect(function()
		if not shown or not shown.model or not o.alive() then return end
		local t = os.clock()
		local at = CFrame.Angles(0, self.yaw + math.sin(t * 0.5) * 0.25, 0)
		shown.model:PivotTo(at)
		local idle = Poses.idle(shown.skin and shown.skin.idle or Characters.list[shown.who].idle, t)
		local k = clip and (t - clip.t) / clip.dur
		if k and k >= 1 then clip, k = nil, nil end
		local w = k and math.clamp(math.min(k, 1 - k) * 8, 0, 1) -- in and out of it
		for joint, motor in shown.motors do
			local rest = idle[joint] or CFrame.identity
			motor.Transform = k and rest:Lerp(Poses.sample(clip.p, joint, k) or CFrame.identity, w) or rest
		end
		if shown.fx then
			local parts, cfs = shown.fx.step(t, at, 1, cam.CFrame.Position)
			for i, p in parts do p.CFrame = cfs[i] end
		end
	end)
	return self
end

return Stand
