--[[ Renders every player's companions locally (smooth, visible to everyone) from the "Companions"
attribute. Each one follows with a spring, has a personality idle, flanks its owner in combat,
reacts to hits, talks occasionally, and acts out the assists the server reports. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local B = require(Shared.Builders)
local Companions = require(Shared.Companions)
local SpriteDefs = require(Shared.CompanionSprites)
local Net = require(Shared.Net)
local FX = require(script.Parent.FX)
local Pester = require(script.Parent.Pester)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local Strife = require(script.Parent.Strife)
local U = require(script.Parent.Underlings)

local Comps = {}
local V = Vector3.new
local entries = {}
local folder = Instance.new("Folder")
folder.Name = "Companions"
folder.Parent = workspace
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

-- Talking: a sprite with a "talk" frame (CompanionSprites) flips to it and back while the words come out;
-- one without just squashes from the top, like a jaw going up and down. Used by companions and consorts.
local talking = {} -- model -> until
function Comps.talk(model, seconds)
	if model and model.PrimaryPart then talking[model] = os.clock() + seconds end
end
RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for model, untilT in talking do
		local bb = model.PrimaryPart and model.PrimaryPart:FindFirstChild("Sprite")
		if not bb then talking[model] = nil continue end
		local open = t < untilT and math.floor(t * 8) % 2 == 0
		local frame = model:GetAttribute("Sprite_talk")
		local rest = model:GetAttribute("Sprite_" .. (model:GetAttribute("SpriteState") or "idle")) or model:GetAttribute("Sprite_idle")
		for _, name in { "SpriteMain", "SpriteGlow" } do
			local im = bb:FindFirstChild(name)
			if not im then continue end
			if frame then
				im.Image = open and frame or rest
			elseif name == "SpriteMain" then
				im.Size, im.Position = UDim2.fromScale(1, open and 0.93 or 1), UDim2.fromScale(0, open and 0.07 or 0)
			end
		end
		if t >= untilT then talking[model] = nil end
	end
end)

function Comps.busy() return false end -- client/Main: the main menu is up
local function say(e, text) -- companions talk in the Pesterchum window, only to their owner
	if e.owner ~= Players.LocalPlayer then return end
	Comps.talk(e.model, math.clamp(#text * 0.06, 0.8, 3))
	Pester.show({ { initials = e.def.name:sub(1, 2):upper(), color = e.def.glow or e.def.color, text = text } })
end

local function sparkle(pos, color, n)
	for _ = 1, n or 5 do
		local p = B.ball(0.35, color, CFrame.new(pos + V(math.random() - 0.5, 0, math.random() - 0.5) * 3), folder)
		p.Material, p.CanQuery, p.CanTouch, p.CastShadow = Enum.Material.Neon, false, false, false
		game:GetService("TweenService"):Create(p, TweenInfo.new(0.9), { CFrame = p.CFrame + V(0, 3, 0), Transparency = 1 }):Play()
		game:GetService("Debris"):AddItem(p, 1)
	end
end

local function make(player, id, slot)
	local def = Companions.list[id]
	local model, anim = B.companion(def, id)
	model.Parent = folder
	return { owner = player, id = id, def = def, model = model, anim = anim, core = model.PrimaryPart, slot = slot,
		sprite = model.PrimaryPart:FindFirstChild("Sprite"),
		spriteMain = model.PrimaryPart:FindFirstChild("Sprite", true) and model.PrimaryPart.Sprite:FindFirstChild("SpriteMain"),
		spriteGlow = model.PrimaryPart:FindFirstChild("Sprite", true) and model.PrimaryPart.Sprite:FindFirstChild("SpriteGlow"),
		state = "idle",
		pos = nil, last = nil, still = os.clock(), nextLine = os.clock() + math.random(15, 40) }
end

local function setSpriteState(e, state)
	if e.state == state then return end
	e.state = state
	local image = e.model:GetAttribute("Sprite_" .. state) or e.model:GetAttribute("Sprite_idle")
	if e.spriteMain and image then e.spriteMain.Image = image end
	if e.spriteGlow and image then e.spriteGlow.Image = image end
	e.model:SetAttribute("SpriteState", state)
end

function Comps.sync()
	local want = {}
	for _, pl in Players:GetPlayers() do
		local list = string.split(pl:GetAttribute("Companions") or "", ",")
		for slot, id in list do
			if Companions.list[id] then want[pl.UserId .. ":" .. id] = { pl, id, slot } end
		end
	end
	for key, e in entries do
		if not want[key] then
			e.model:Destroy()
			entries[key] = nil
		end
	end
	for key, w in want do
		if not entries[key] then entries[key] = make(w[1], w[2], w[3]) else entries[key].slot = w[3] end
	end
end

local function entryFor(player, id)
	return player and entries[player.UserId .. ":" .. id]
end

do -- arriving somewhere new: the first companion you have out says something about it (shared/Companions places)
	local me = Players.LocalPlayer
	local last
	local function place()
		local zone = me:GetAttribute("Zone")
		return me:GetAttribute("Hideout") and "crew" or (zone and zone:sub(1, 5) == "felt_" and "felt")
			or (not me:GetAttribute("Run") and ({ dreams = true, lowas = true, lolar = true, lohac = true, lofaf = true })[me:GetAttribute("Floor") or ""] and me:GetAttribute("Floor")) or nil
	end
	local function arrive()
		local now = place()
		if now == last then return end
		last = now
		if not now then return end
		task.delay(1.6, function()
			if place() ~= now then return end
			local first = (me:GetAttribute("Companions") or ""):match("^[^,]+")
			local e = first and entryFor(me, first)
			local line = e and e.def.places and e.def.places[now]
			if line then say(e, line) end
		end)
	end
	for _, a in { "Floor", "Zone", "Hideout" } do me:GetAttributeChangedSignal(a):Connect(arrive) end

	-- somebody big turns up, or you are somebody they know: whichever of them has a word for it says it
	local function remark(field, key)
		for id in (me:GetAttribute("Companions") or ""):gmatch("[^,]+") do
			local e = entryFor(me, id)
			local line = e and e.def[field] and e.def[field][key]
			if line then say(e, line) e.cheer = os.clock() return true end
		end
		return false
	end
	Net.FX.OnClientEvent:Connect(function(kind, d)
		if kind ~= "bossintro" or not d.model or (me:GetAttribute("Run") or me:GetAttribute("Zone")) ~= d.run then return end
		local who = d.model:GetAttribute("Kind")
		task.delay(4.4, function() if d.model.Parent and not remark("bosses", who) then remark("bosses", "any") end end) -- after the entrance
	end)
	local greeted = {} -- once a visit for each pair of them
	local function meet()
		local who = me.Character and me.Character:GetAttribute("CharId")
		if not who or me:GetAttribute("Run") or me:GetAttribute("Match") then return end
		local key = who .. ":" .. (me:GetAttribute("Companions") or "")
		if greeted[key] then return end
		greeted[key] = true
		remark("friends", who)
	end
	task.spawn(function() while true do task.wait(6) if not FX.inCinematic() and not Comps.busy() then meet() end end end)
end

function Comps.react(d)
	local e = entryFor(d.player, d.comp)
	if not e or not e.pos then return end
	local t = os.clock()
	if d.kind == "strike" then
		e.dashTo, e.dashUntil = d.pos, t + 0.35
	elseif d.kind == "heal" then
		sparkle(e.pos, "6BDB52", 3)
	elseif d.kind == "burst" then
		sparkle(e.pos, e.def.glow, 10)
		say(e, e.def.lines[1])
	elseif d.kind == "guard" then
		local root = e.owner.Character and e.owner.Character:FindFirstChild("HumanoidRootPart")
		if root then e.pos = root.Position + root.CFrame.LookVector * 2.5 + V(0, 1, 0) end
		sparkle(e.pos, "4AC925", 8)
		say(e, "*growl*")
	elseif d.kind == "taunt" then
		e.dashTo, e.dashUntil = d.pos, t + 4
		sparkle(d.pos, "FF4040", 6)
	end
end

local function ground(pos, char)
	rayParams.FilterDescendantsInstances = { folder, char }
	local hit = workspace:Raycast(pos + V(0, 6, 0), V(0, -30, 0), rayParams)
	return hit and hit.Position.Y
end

RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	local cam = workspace.CurrentCamera
	for _, e in entries do
		local char = e.owner.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then continue end
		local side = e.slot == 1 and -1 or 1
		local loose = e.owner:GetAttribute("Follow") == "Loose"
		local far = loose and 6 or 1 -- beside you, not behind: behind you is where the camera is, and it filled the screen from there
		local moving = hum.MoveDirection.Magnitude > 0.1
		if moving then e.still = t end
		local idle = t - e.still > 3
		local ct = e.owner:GetAttribute("CombatT")
		local inCombat = ct and workspace:GetServerTimeNow() - ct < 4
		local hitT = e.owner:GetAttribute("HitT")
		local justHit = hitT and workspace:GetServerTimeNow() - hitT < 0.6
		local float = e.def.move == "float"
		local pers = e.def.personality

		local target
		if inCombat then
			local right = cam.CFrame.RightVector * V(1, 0, 1) -- beside them as you see them, whichever way they swing: never over somebody's face
			target = root.Position + (right.Magnitude > 0.1 and right.Unit or root.CFrame.RightVector) * side * 5
		elseif idle and pers == "sit" then
			target = (root.CFrame * CFrame.new(side * 1.8, -1.2, -1.5)).Position
		elseif idle and pers == "curl" then
			target = (root.CFrame * CFrame.new(side * 2.5, -1.8, 0.5)).Position
		else
			target = (root.CFrame * CFrame.new(side * (loose and 6 or 4), 0, justHit and 1.5 or far)).Position
		end
		if float then
			local lift = (pers == "hover" and 3 or 1.6) + math.sin(t * 2 + e.slot) * (idle and pers == "curl" and 0.1 or 0.35)
			target += V(0, lift, 0)
		else
			local y = ground(target, char)
			if y then
				local hop = (moving and pers == "hop") and math.abs(math.sin(t * 7 + e.slot)) * 0.7 or 0
				target = V(target.X, y + (e.id == "lilcal" and 1.6 or 1) + hop, target.Z)
			end
		end
		local dashing = e.dashUntil and t < e.dashUntil
		if dashing then target = e.dashTo + V(0, float and 1 or 0, 0) end
		local state = dashing and "attack" or (moving and "walk" or (idle and pers == "sit" and "sit" or "idle"))
		if state == "walk" and math.floor(t * 5) % 2 == 1 and e.model:GetAttribute("Sprite_walk2") then state = "walk2" end
		setSpriteState(e, state)

		if not e.pos or (e.pos - target).Magnitude > 80 then e.pos = target end
		e.last = e.pos
		e.pos = e.pos:Lerp(target, 1 - math.exp(-dt * (dashing and 14 or 6)))

		local vel = (e.pos - e.last) / math.max(dt, 1e-3)
		local look = V(vel.X, 0, vel.Z)
		if pers == "stare" and cam then
			look = V(cam.CFrame.Position.X - e.pos.X, 0, cam.CFrame.Position.Z - e.pos.Z)
		elseif look.Magnitude < 1 then
			look = root.CFrame.LookVector
		end
		local cf = CFrame.lookAt(e.pos, e.pos + look.Unit)
		if pers == "bob" and idle then cf *= CFrame.Angles(0, t * 1.5, 0) end
		local small = (e.owner:GetAttribute("Run") or e.owner:GetAttribute("Dreaming")) and 0.6 or 1 -- in a fight it is not the biggest thing on the page
		if e.sprite and e.small ~= small then
			e.full, e.lift = e.full or e.sprite.Size, e.lift or e.sprite.StudsOffset
			e.sprite.Size, e.sprite.StudsOffset, e.small = UDim2.fromScale(e.full.X.Scale * small, e.full.Y.Scale * small), e.lift * small, small
		end
		if e.cheer and t - e.cheer < 1.2 then cf *= CFrame.new(0, math.abs(math.sin((t - e.cheer) * 7.85)) * 1.1, 0) end -- pleased, or alarmed
		if justHit and not dashing then cf *= CFrame.Angles(math.sin(t * 40) * 0.08, 0, 0) end
		e.core.CFrame = cf
		if e.spriteGlow then e.spriteGlow.ImageTransparency = 0.52 + math.sin(t * 3 + e.slot) * 0.08 end

		local flap = idle and 5 or 12
		for _, a in e.anim do
			local p, base, mode, i = a[1], a[2], a[3], a[4]
			if mode == "tail" then
				p.CFrame = cf * base * CFrame.new(math.sin(t * 3 - i * 0.7) * 0.22 * i, 0, 0)
			elseif mode == "wing" then
				p.CFrame = cf * base * CFrame.Angles(0, 0, i * math.sin(t * flap) * 0.5)
			elseif mode == "flop" then
				p.CFrame = cf * base * CFrame.Angles(math.sin(t * 2 + i) * 0.15, 0, 0)
			elseif mode == "dangle" then
				p.CFrame = cf * base * CFrame.Angles(math.sin(t * 1.3 + i) * 0.06, 0, 0)
			elseif mode == "step" then
				p.CFrame = cf * base * CFrame.new(0, moving and math.max(0, math.sin(t * 10 + i * math.pi)) * 0.2 or 0, 0)
			else
				p.CFrame = cf * base
			end
		end

	end
end)

-- A new companion: a slip at the side like a new card's (client/Album), which waits for a quiet moment in a fight. It used to take the whole screen for five seconds.
local showing = false
local function unlocked(d)
	local def = d and Companions.list[d.id]
	local sprite = d and SpriteDefs[d.id]
	if not def or not sprite then return end
	while showing do task.wait(0.1) end
	showing = true
	local W, H = 380, 124
	local O = UDim2.fromOffset
	local color = B.hex(Companions.rarityColor[def.rarity])
	local slip = S.new("Frame", { Name = "NewCompanion", Size = O(W, H), BackgroundColor3 = S.C.paper, BorderSizePixel = 0, Visible = false, ZIndex = 6, Parent = FX.ui.gui }, { S.border(S.C.ink, 4) })
	local back = S.new("Frame", { Size = O(104, H - 12), Position = O(6, 6), BackgroundColor3 = S.P.dusk, BorderSizePixel = 0, Parent = slip }, { S.border() })
	local k = math.min(92 / (sprite.width or 180), (H - 28) / (sprite.height or 200))
	S.new("ImageLabel", { BackgroundTransparency = 1, Image = sprite.idle, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -3), Size = O((sprite.width or 180) * k, (sprite.height or 200) * k), ZIndex = 2, Parent = back })
	S.new("Frame", { Size = UDim2.new(1, 0, 0, 7), Position = UDim2.new(0, 0, 1, -7), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 3, Parent = back })
	S.text({ Text = "NEW COMPANION · " .. def.rarity:upper(), Size = O(W - 130, 16), Position = O(120, 8), FontFace = S.BOLD, TextSize = S.SIZE.caption, TextColor3 = S.C.dim, Parent = slip })
	S.text({ Text = def.name:upper(), Size = O(W - 130, 26), Position = O(120, 24), FontFace = S.COMIC, TextSize = 24, Parent = slip })
	S.text({ Text = def.ability, Size = O(W - 130, H - 60), Position = O(120, 54), FontFace = S.CLEAN, TextSize = S.SIZE.body, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = slip })
	Kit.legible(slip, 1.2)
	Kit.turn(slip)
	slip.Position, slip.Visible = Kit.out(W, 0.68), true
	Audio.play("select", 0.6)
	S.tween(slip, 0.3, { Position = Kit.home(W, H, 0.68) })
	task.wait(4.5) -- what it does has to be read
	S.tween(slip, 0.25, { Position = Kit.out(W, 0.68) })
	task.wait(0.3)
	Kit.over(slip)
	slip:Destroy()
	showing = false
end

-- Lil Cal's own reveal (server/Runs CAL_WINS): the lights go out, and each time they come back he is closer, laughing. Then his card.
local function calReveal()
	local gui = S.new("ScreenGui", { Name = "CalReveal", IgnoreGuiInset = true, DisplayOrder = 130, ResetOnSpawn = false, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	S.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = S.P.void, BorderSizePixel = 0, Parent = gui })
	local view = S.new("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 190, 200), LightColor = Color3.new(1, 1, 1), LightDirection = V(-0.4, -1, 0.8), Visible = false, ZIndex = 2, Parent = gui })
	view.CurrentCamera = S.new("Camera", { FieldOfView = 40, Parent = view })
	local ok, cal = pcall(U.new, "lilcal", 1)
	if ok then
		cal.PrimaryPart.CFrame = CFrame.identity
		for _, m in cal:GetDescendants() do -- joints don't move parts in a viewport, so stand him up by hand
			if m:IsA("Motor6D") then m.Part1.Anchored, m.Part1.CFrame = true, m.C0 * m.C1:Inverse() end
		end
		cal.Parent = view
	end
	task.wait(1.1)
	for i, shot in { { 24, 3.4, "HAA HAA" }, { 12, 4.2, "HEE HEE" }, { 4.2, 5.1, "HOO HOO" } } do
		view.CurrentCamera.CFrame = CFrame.lookAt(V(0, shot[2], -shot[1]), V(0, shot[2], 0))
		view.Visible = true
		Strife.sound("thunder", 0.4, 0.5 + i * 0.15)
		local laugh = S.text({ Text = shot[3], AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(i % 2 == 0 and 0.76 or 0.24, 0.2 + i * 0.16), Size = UDim2.fromScale(0.4, 0.2), Rotation = i % 2 == 0 and 7 or -7, FontFace = S.COMIC, TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = B.hex("E00707"), ZIndex = 3, Parent = gui }, {})
		S.new("UIStroke", { Color = S.P.paper, Thickness = 5, Parent = laugh })
		task.wait(i == 3 and 1.6 or 0.9)
		view.Visible = false
		laugh:Destroy()
		task.wait(0.25)
	end
	gui:Destroy()
	unlocked({ id = "lilcal" })
end

Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "companionUnlock" then
		task.wait(0.3) -- a boss that earns one falls in a scene of its own, sent alongside: let that finish first
		while FX.inCinematic() do task.wait(0.1) end
		unlocked(d)
	end
	if kind == "calReveal" then task.spawn(calReveal) end
end)

task.spawn(function()
	while true do
		Comps.sync()
		task.wait(0.5)
	end
end)

return Comps

