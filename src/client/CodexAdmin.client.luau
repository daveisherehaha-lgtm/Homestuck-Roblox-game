local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("CodexAdminRemote")
local Characters = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Characters"))

local created = false
local panel, toggle, statusLabel
local selectedId, selectedForm = "john", "O"
local abilityButtons = {}

local BG = Color3.fromRGB(13, 13, 24)
local PANEL = Color3.fromRGB(23, 22, 38)
local PURPLE = Color3.fromRGB(177, 122, 255)
local BLUE = Color3.fromRGB(104, 184, 255)
local TEXT = Color3.fromRGB(237, 235, 240)
local MUTED = Color3.fromRGB(166, 160, 185)
local GREEN = Color3.fromRGB(117, 224, 158)

local function corner(o, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = o
end

local function stroke(o, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency = color, thickness or 1, 0.15
	s.Parent = o
end

local function makeLabel(parent, text, size, pos, color, font)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color or TEXT
	l.Font = font or Enum.Font.Gotham
	l.TextSize = size or 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Position, l.Size = pos, UDim2.new(1, -20, 0, (size or 14) + 8)
	l.Parent = parent
	return l
end

local function makeButton(parent, text, pos, size, color, callback)
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.BackgroundColor3 = color or Color3.fromRGB(51, 45, 77)
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = TEXT
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Position, b.Size = pos, size
	b.Parent = parent
	corner(b, 6)
	b.Activated:Connect(callback)
	return b
end

local function send(cmd, payload)
	remote:FireServer(cmd, payload)
end

local function setStatus(text, color)
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = color or MUTED
	end
end

local function updateAbilities()
	local c = Characters.form(selectedId, selectedForm)
	for i = 1, 3 do
		local a = c and c.abilities and c.abilities[i]
		if abilityButtons[i] then
			abilityButtons[i].Text = a and ("A" .. i .. "  " .. a.name) or ("A" .. i .. "  —")
			abilityButtons[i].BackgroundColor3 = a and Color3.fromRGB(59, 67, 105) or Color3.fromRGB(40, 39, 53)
			abilityButtons[i].TextColor3 = a and TEXT or MUTED
		end
	end
end

local function createPanel()
	if created then return end
	created = true

	local gui = Instance.new("ScreenGui")
	gui.Name = "CodexAdminPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 200
	gui.Parent = player:WaitForChild("PlayerGui")

	toggle = makeButton(gui, "ADMIN  [F4]", UDim2.new(1, -188, 0, 14), UDim2.fromOffset(174, 38), Color3.fromRGB(66, 42, 99), function()
		panel.Visible = not panel.Visible
	end)
	stroke(toggle, PURPLE, 1)

	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -14, 0, 60)
	panel.Size = UDim2.fromOffset(430, 690)
	panel.BackgroundColor3 = PANEL
	panel.BorderSizePixel = 0
	panel.Parent = gui
	corner(panel, 10)
	stroke(panel, PURPLE, 2)

	local title = makeLabel(panel, "DEVELOPER ADMIN // TEST CONSOLE", 17, UDim2.fromOffset(16, 10), TEXT, Enum.Font.GothamBold)
	title.Size = UDim2.new(1, -60, 0, 26)
	local sub = makeLabel(panel, "Studio-only access · server validated · F4 toggles", 11, UDim2.fromOffset(17, 35), BLUE, Enum.Font.Gotham)
	sub.Size = UDim2.new(1, -30, 0, 20)
	local close = makeButton(panel, "×", UDim2.new(1, -42, 0, 10), UDim2.fromOffset(30, 28), Color3.fromRGB(79, 49, 72), function()
		panel.Visible = false
	end)
	close.TextSize = 20

	local actions = Instance.new("Frame")
	actions.BackgroundTransparency = 1
	actions.Position, actions.Size = UDim2.fromOffset(14, 66), UDim2.fromOffset(402, 148)
	actions.Parent = panel
	local grid = Instance.new("UIGridLayout")
	grid.CellSize, grid.CellPadding = UDim2.fromOffset(126, 32), UDim2.fromOffset(8, 7)
	grid.Parent = actions

	local function action(text, cmd, color)
		return makeButton(actions, text, UDim2.new(), UDim2.fromOffset(126, 32), color or Color3.fromRGB(51, 45, 77), function()
			send(cmd)
		end)
	end
	action("GRANT EVERYTHING", "grantEverything", Color3.fromRGB(72, 96, 72))
	action("FILL ASPECT", "maxAspect", Color3.fromRGB(83, 64, 111))
	action("FULL HEAL", "heal", Color3.fromRGB(55, 91, 82))
	action("SPAWN 8 IMPS", "spawnDummies", Color3.fromRGB(82, 65, 54))
	action("BLACK KING", "spawnBlackKing", Color3.fromRGB(74, 61, 42))
	action("JACK NOIR", "spawnJackNoir", Color3.fromRGB(57, 57, 70))
	action("CLEAR ENEMIES", "clearEnemies", Color3.fromRGB(92, 51, 58))
	action("VICTORY ANIM", "playVictory", Color3.fromRGB(64, 74, 110))
	action("TEST SPEED", "speed", Color3.fromRGB(59, 83, 104))
	action("RESET CHARACTER", "reset", Color3.fromRGB(71, 59, 86))
	makeButton(actions, "SHOWCASE: BRO", UDim2.new(), UDim2.fromOffset(126, 32), Color3.fromRGB(110, 78, 30), function() -- on this client only
		if require(script.Parent:WaitForChild("Showcase")).open("bro") then panel.Visible = false
		else setStatus("Close the menu first: the showcase opens from the lobby.", Color3.fromRGB(255, 174, 110)) end
	end)

	statusLabel = makeLabel(panel, "Ready. Grant everything first, then pick a character.", 11, UDim2.fromOffset(16, 220), MUTED, Enum.Font.Gotham)
	statusLabel.Size = UDim2.new(1, -30, 0, 28)
	statusLabel.TextWrapped = true

	local selectedLabel = makeLabel(panel, "SELECTED: JOHN · ORIGINAL", 13, UDim2.fromOffset(16, 248), TEXT, Enum.Font.GothamBold)
	selectedLabel.Size = UDim2.new(1, -30, 0, 22)

	local abilityTitle = makeLabel(panel, "REAL COMBAT ABILITIES (full vial is auto-filled)", 11, UDim2.fromOffset(16, 272), BLUE, Enum.Font.GothamBold)
	abilityTitle.Size = UDim2.new(1, -30, 0, 18)

	local abilities = Instance.new("Frame")
	abilities.BackgroundTransparency = 1
	abilities.Position, abilities.Size = UDim2.fromOffset(14, 294), UDim2.fromOffset(402, 34)
	abilities.Parent = panel
	local abilityGrid = Instance.new("UIGridLayout")
	abilityGrid.CellSize, abilityGrid.CellPadding = UDim2.fromOffset(126, 32), UDim2.fromOffset(8, 0)
	abilityGrid.Parent = abilities
	for i = 1, 3 do
		abilityButtons[i] = makeButton(abilities, "A" .. i, UDim2.new(), UDim2.fromOffset(126, 32), Color3.fromRGB(59, 67, 105), function()
			send("cast", { slot = i })
		end)
	end

	local rosterTitle = makeLabel(panel, "ROSTER // click O or GT to transform", 11, UDim2.fromOffset(16, 340), PURPLE, Enum.Font.GothamBold)
	rosterTitle.Size = UDim2.new(1, -30, 0, 18)

	local roster = Instance.new("ScrollingFrame")
	roster.Name = "Roster"
	roster.Position, roster.Size = UDim2.fromOffset(14, 362), UDim2.fromOffset(402, 300)
	roster.BackgroundColor3 = BG
	roster.BorderSizePixel = 0
	roster.ScrollBarThickness = 6
	roster.CanvasSize = UDim2.fromOffset(0, 0)
	roster.Parent = panel
	corner(roster, 6)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 4)
	list.Parent = roster
	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		roster.CanvasSize = UDim2.fromOffset(0, list.AbsoluteContentSize.Y + 8)
	end)

	for _, id in Characters.order do
		local c = Characters.list[id]
		local row = Instance.new("Frame")
		row.BackgroundColor3 = Color3.fromRGB(28, 27, 45)
		row.BorderSizePixel = 0
		row.Size = UDim2.new(1, -8, 0, 34)
		row.Parent = roster
		corner(row, 5)

		local name = makeLabel(row, c.name, 11, UDim2.fromOffset(8, 3), TEXT, Enum.Font.GothamBold)
		name.Size = UDim2.new(1, -142, 1, -6)
		local o = makeButton(row, "O", UDim2.new(1, -126, 0, 3), UDim2.fromOffset(54, 28), Color3.fromRGB(52, 79, 89), function()
			selectedId, selectedForm = id, "O"
			selectedLabel.Text = "SELECTED: " .. c.name:upper() .. " · ORIGINAL"
			updateAbilities()
			send("select", { id = id, form = "O" })
		end)
		o.TextSize = 11
		local gtColor = c.forms.GT and Color3.fromRGB(94, 67, 113) or Color3.fromRGB(48, 47, 57)
		local gt = makeButton(row, "GT", UDim2.new(1, -66, 0, 3), UDim2.fromOffset(54, 28), gtColor, function()
			if not c.forms.GT then
				setStatus(c.name .. " has no canon God Tier form.", Color3.fromRGB(255, 174, 110))
				return
			end
			selectedId, selectedForm = id, "GT"
			selectedLabel.Text = "SELECTED: " .. c.name:upper() .. " · GOD TIER"
			updateAbilities()
			send("select", { id = id, form = "GT" })
		end)
		gt.TextSize = 11
	end

	updateAbilities()
end

remote.OnClientEvent:Connect(function(kind, data)
	if kind == "status" and data then
		setStatus(data.text or "Done.", Color3.fromHex(data.color or "EDEBF0"))
	end
end)

if RunService:IsStudio() or player:GetAttribute("CodexAdmin") == true then
	createPanel()
else
	player:GetAttributeChangedSignal("CodexAdmin"):Connect(function()
		if player:GetAttribute("CodexAdmin") == true then createPanel() end
	end)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F4 and panel then
		panel.Visible = not panel.Visible
	end
end)