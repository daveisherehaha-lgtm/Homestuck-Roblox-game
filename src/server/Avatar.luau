--[[ Dresses a player's own avatar as their selected Homestuck character: the player keeps their body,
face, hair and accessories, and wears the character's catalog shirt and pants (Characters.outfit).
A character with no catalog clothing falls back to its canon colours on the torso and legs. A skin (shared/Skins) takes the place of the outfit, in either form. ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Cards = require(Shared.Cards)
local Builders = require(Shared.Builders)
local Net = require(Shared.Net)
local Research = require(Shared.Research)
local FoeFiles = require(Shared.FoeFiles)
local Ancestors = require(Shared.Ancestors)
local Skins = require(Shared.Skins)
local Mastery = require(Shared.Mastery)
local Marks = require(Shared.Marks)
local Data = require(script.Parent.Data)

local Avatar = {}
Avatar.trial = setmetatable({}, { __mode = "k" }) -- player -> who they are trying to rise as: God Tier while it lasts (server/Ascents)

local function gui(class, props, parent)
	local g = Instance.new(class)
	for k, v in props do g[k] = v end
	g.Parent = parent
	return g
end

local hornIds = {} -- so a previous troll's horns never stick to the next character
for _, c in Characters.list do
	if c.horns then hornIds[tonumber(c.horns)] = true end
end

local own = setmetatable({}, { __mode = "k" }) -- player -> their own avatar, fetched once
local came = setmetatable({}, { __mode = "k" }) -- player -> what they had on before anybody dressed them, for when it can't be fetched
local function ownLook(player, hum)
	came[player] = came[player] or hum:GetAppliedDescription()
	if not own[player] and player.UserId > 0 then
		local ok, d = pcall(Players.GetHumanoidDescriptionFromUserId, Players, player.UserId)
		if ok then own[player] = d else warn("[Avatar] couldn't load " .. player.Name .. "'s avatar, keeping the look they came in with:", d) end
	end
	-- if the lookup failed (it retries next time), start from what they came in with: from what they wear now, pieces of the last outfit would stay on
	return (own[player] or came[player]):Clone()
end

local function keepAccessory(a) -- hair always stays; layered 3D clothing would hide the costume
	return (a.AccessoryType == Enum.AccessoryType.Hair or not a.IsLayered) and not hornIds[a.AssetId]
end
assert(keepAccessory({ AccessoryType = Enum.AccessoryType.Hair, IsLayered = true, AssetId = 1 }), "layered hair must stay")
assert(not keepAccessory({ AccessoryType = Enum.AccessoryType.Jacket, IsLayered = true, AssetId = 1 }), "jackets go")
assert(keepAccessory({ AccessoryType = Enum.AccessoryType.Hat, IsLayered = false, AssetId = 1 }), "hats stay")

local LIMBS = { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }
local function dress(player, hum, c, form, skin) -- the player's own look wearing character c's outfit, or one of their skins (shared/Skins)
	local look = form == "GT" and c.gtLook or c.look
	local desc = ownLook(player, hum)
	local keep = {}
	for _, a in desc:GetAccessories(true) do
		if keepAccessory(a) and not (skin and skin.bare and a.AccessoryType ~= Enum.AccessoryType.Hair) then table.insert(keep, a) end
	end
	if c.horns then -- troll horns join the player's own hats, lifted and enlarged a little so big hair can't bury them
		table.insert(keep, { AssetId = tonumber(c.horns), AccessoryType = Enum.AccessoryType.Hat, IsLayered = false,
			Position = Vector3.new(0, 0.3, 0), Scale = Vector3.one * 1.15 })
	end
	for i, w in skin and skin.wear or {} do
		local o = w[3] or {}
		table.insert(keep, { AssetId = w[2], AccessoryType = Enum.AccessoryType[w[1]], IsLayered = o.layer ~= nil, Order = o.layer and o.layer * 10 + i or nil,
			Position = o.pos, Rotation = o.turn, Scale = o.size and Vector3.one * o.size or nil })
	end
	desc:SetAccessories(keep, true)
	desc.GraphicTShirt = 0
	for k, v in c.outfit or {} do desc[k] = v end
	if skin then
		desc.Shirt, desc.Pants = skin.shirt or 0, skin.pants or 0
	elseif form == "GT" then -- God Tier clothes and hood replace the everyday outfit
		for k, v in c.gtOutfit or {} do desc[k] = v end
	end
	if desc.Pants == 0 then
		local legs = Builders.hex(look.legs)
		desc.LeftLegColor, desc.RightLegColor = legs, legs
	end
	if desc.Shirt == 0 then -- no catalog clothing for this character: canon colours instead
		local torso, arms = Builders.hex(look.torso), Builders.hex(look.arms)
		desc.TorsoColor, desc.LeftArmColor, desc.RightArmColor = torso, arms, arms
	end
	if skin and skin.body then -- somebody who isn't flesh any more
		for _, k in LIMBS do desc[k] = Builders.hex(skin.body) end
	end
	return desc
end

-- try-on model for the Characters menu; parented to PlayerGui so only this player receives it
function Avatar.preview(player, id, form, skinId, uid) -- a skin can be tried on before it is theirs. uid: on somebody else here, for their profile
	local c = Characters.list[id]
	if not c or not (form == "O" or (form == "GT" and c.forms.GT)) then return false end
	local whose = type(uid) == "number" and Players:GetPlayerByUserId(uid) or player
	local hum = whose.Character and whose.Character:FindFirstChildOfClass("Humanoid")
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not hum or not pg then return false end
	local skin = type(skinId) == "string" and Skins.list[skinId] or nil
	if skin and skin.who ~= id then return false end
	local ok, model = pcall(Players.CreateHumanoidModelFromDescription, Players, dress(whose, hum, c, form, skin), hum.RigType)
	if not ok then warn("[Avatar] preview failed for " .. c.name .. ":", model) return false end
	local old = pg:FindFirstChild("HSPreview")
	if old then old:Destroy() end
	model.Name = "HSPreview"
	if form == "GT" and c.gtGear then Builders.gear(model, c.gtGear, c.gearColors) end
	model:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- no floating name tag
	model.Parent = pg
	return true, model
end

local function under(p, c, form) -- the line under a name: the title they chose to wear (shared/Research), or their classpect
	local worn = p.Title and (Mastery.titled(p.Title) or Research.files[p.Title] or FoeFiles.files[FoeFiles.of(p.Title) or ""] or Ancestors.list[Ancestors.of(p.Title) or ""])
	return worn and "- " .. worn.title .. " -" or (form == "GT" and "GOD TIER · " or "") .. c.classpect:upper()
end
function Avatar.title(player) -- after choosing a title
	local p, head = Data.get(player), player.Character and player.Character:FindFirstChild("Head")
	local tag = head and head:FindFirstChild("HSTag")
	local label = tag and tag:FindFirstChild("Under")
	if p and label then label.Text = under(p, Characters.list[p.Selected], player.Character:GetAttribute("Form")) end
end

function Avatar.mark(player) -- their sign beside the name, from the first level of their mastery; edged in gold from the last
	local p, head = Data.get(player), player.Character and player.Character:FindFirstChild("Head")
	local tag = head and head:FindFirstChild("HSTag")
	if not p or not tag then return end
	local old = tag:FindFirstChild("Mark")
	if old then old:Destroy() end
	if not Mastery.owns(p, p.Selected, "mark") then return end
	local col, gold = Builders.hex(Mastery.color(p.Selected)), Mastery.mastered(p, p.Selected)
	local mark = gui("Frame", { Name = "Mark", Size = UDim2.new(0.6, 0, 0.6, 0), SizeConstraint = Enum.SizeConstraint.RelativeYY, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, -4, 0, 0), BackgroundColor3 = col,
		BorderColor3 = gold and Builders.hex("F2C84B") or Color3.new(), BorderSizePixel = gold and 3 or 2 }, tag)
	Marks.draw(gui("Frame", { Size = UDim2.fromScale(0.78, 0.78), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, mark), p.Selected, 0.12, col.R * 0.299 + col.G * 0.587 + col.B * 0.114 < 0.55 and Color3.new(1, 1, 1) or Color3.new())
end

function Avatar.apply(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local p = Data.get(player)
	if not hum or not p then return end
	local c = Characters.list[p.Selected] or Characters.list.john
	local form = (c.forms.GT and (Avatar.trial[player] == p.Selected or p.Form == "GT" and p.Owned[p.Selected .. "_GT"])) and "GT" or "O"
	local skin = not Avatar.trial[player] and Skins.worn(p, p.Selected) or nil -- a trial is faced as who they are
	local desc = dress(player, hum, c, form, skin)
	local ok, err = pcall(hum.ApplyDescription, hum, desc)
	if not ok then
		warn("[Avatar] ApplyDescription failed (check catalog IDs for " .. (skin and skin.id or c.name) .. "):", err)
		if skin then -- something of it has gone from the catalog: the usual outfit instead
			skin = nil
			desc = dress(player, hum, c, form)
			pcall(hum.ApplyDescription, hum, desc)
		end
	end
	if not char.Parent then return end

	for _, n in { "Weapon", "HSTag", "HSGear" } do
		local old = char:FindFirstChild(n, true)
		while old do old:Destroy(); old = char:FindFirstChild(n, true) end
	end

	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if hand then Builders.weapon(c.weapon, Builders.hex(c.weaponColor), hand, Cards.look(p, p.Selected)) end
	if form == "GT" and c.gtGear then Builders.gear(char, c.gtGear, c.gearColors) end

	local color = Builders.hex(c.color)
	local torsoPart = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if c.sign and torsoPart and desc.Shirt == 0 and not skin then -- troll sign in their blood colour, unless a catalog shirt carries it
		local sg = gui("SurfaceGui", { Name = "HSTag", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = 50 }, torsoPart)
		Marks.draw(gui("Frame", { Size = UDim2.fromScale(0.6, 0.6), SizeConstraint = Enum.SizeConstraint.RelativeXX, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), BackgroundTransparency = 1 }, sg), p.Selected, 0.1, color)
	end

	local head = char:FindFirstChild("Head")
	if head then
		local bb = gui("BillboardGui", { Name = "HSTag", Size = UDim2.fromOffset(220, 44), StudsOffset = Vector3.new(0, 2.6, 0),
			MaxDistance = 80, AlwaysOnTop = false }, head)
		local plate = Skins.plated(p) -- for a whole collection of skins: a coloured plate round the name
		if plate then
			local back = Builders.hex(plate.color)
			local dark = back.R * 0.299 + back.G * 0.587 + back.B * 0.114 < 0.55
			gui("TextLabel", { Name = "Plate", Size = UDim2.new(1, 0, 0.6, 0), BackgroundColor3 = back, BorderColor3 = Color3.new(0, 0, 0), BorderSizePixel = 2, Font = Enum.Font.Code,
				Text = plate.left .. " " .. c.handle .. " " .. plate.right, TextColor3 = dark and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), TextScaled = true }, bb)
		else
			gui("TextLabel", { Size = UDim2.new(1, 0, 0.6, 0), BackgroundTransparency = 1, Font = Enum.Font.Code,
				Text = c.handle .. " [" .. c.initials .. "]", TextColor3 = color, TextStrokeTransparency = 0.4,
				TextStrokeColor3 = Color3.new(1, 1, 1), TextScaled = true }, bb)
		end
		gui("TextLabel", { Name = "Under", Size = UDim2.new(1, 0, 0.4, 0), Position = UDim2.fromScale(0, 0.6), BackgroundTransparency = 1,
			Font = Enum.Font.Code, Text = under(p, c, form),
			TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.5, TextScaled = true }, bb)
		Avatar.mark(player)
	end
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	if form == "GT" and torsoPart then -- restrained aspect glow, not particle spam
		gui("PointLight", { Name = "HSTag", Color = color, Range = 10, Brightness = 0.7 }, torsoPart)
	end

	local rung = Data.rung(player)
	Data.refreshBody(player, true)

	char:SetAttribute("CharId", p.Selected)
	char:SetAttribute("Form", form)
	char:SetAttribute("Idle", c.idle)
	char:SetAttribute("Skin", skin and skin.id or nil) -- client/SkinFX
	char:SetAttribute("SkinIdle", skin and skin.idle or nil) -- client/Poses
	player:SetAttribute("Handle", c.handle)
	player:SetAttribute("Initials", c.initials)
	player:SetAttribute("TextColor", c.color)
	player:SetAttribute("Rung", rung)
	player:SetAttribute("Companions", table.concat(p.Equipped, ","))
	player:SetAttribute("Follow", p.Follow)
end

-- Character switch with a cinematic. The player is anchored and can't act (Combat checks Transforming) until it ends;
-- the outfit swaps at the reveal, when every client's effect is covering the body. Switching only happens in the lobby.
function Avatar.transform(player, quick)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local p = Data.get(player)
	if not root or not p then Avatar.apply(player) return end
	local form = (p.Form == "GT" and p.Owned[p.Selected .. "_GT"]) and "GT" or "O"
	local tl = quick and Characters.TRANSFORM.quick or Characters.TRANSFORM[form]
	player:SetAttribute("Transforming", true)
	root.AssemblyLinearVelocity = Vector3.zero
	root.Anchored = true
	local base = root.CFrame
	Net.FX:FireAllClients("transform", { char = char, id = p.Selected, form = form, quick = quick })
	if form == "GT" and not quick then -- ascension: rise during the build-up, settle back at the end
		game:GetService("TweenService"):Create(root, TweenInfo.new(tl.reveal, Enum.EasingStyle.Sine), { CFrame = base + Vector3.new(0, 3.5, 0) }):Play()
	end
	task.wait(tl.reveal)
	if player.Character == char then Avatar.apply(player) end
	task.wait(tl.total - tl.reveal - 0.5)
	if form == "GT" and not quick and root.Parent then
		game:GetService("TweenService"):Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { CFrame = base }):Play()
	end
	task.wait(0.5)
	if root.Parent then root.Anchored = false end
	player:SetAttribute("Transforming", nil)
end

function Avatar.showcase(player)
	Net.FX:FireClient(player, "showcase", {})
end

return Avatar
