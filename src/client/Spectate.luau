--[[ Watching a strife (server/Pvp sets the player's Watch attribute to a match id): the camera follows a fighter still
standing, a strip at the top says who, NEXT moves to the next fighter and STOP ends it. Your own character stays put. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local P, new = S.P, S.new

local gui = new("ScreenGui", { Name = "Spectate", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40, Enabled = false,
	Parent = player:WaitForChild("PlayerGui") })
local strip = new("Frame", { Size = UDim2.fromOffset(440, 52), Position = UDim2.new(0.5, -220, 0, 64), BackgroundColor3 = P.void,
	BorderSizePixel = 0, Parent = gui }, { S.border(P.paper, 3) })
S.text({ Text = "SPECTATING", Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(12, 6), FontFace = S.BOLD,
	TextSize = S.SIZE.caption, TextColor3 = P.blood, Parent = strip })
local who = S.text({ Text = "", Size = UDim2.fromOffset(230, 26), Position = UDim2.fromOffset(12, 20), FontFace = S.COMIC,
	TextSize = S.SIZE.title, TextColor3 = P.paper, TextTruncate = Enum.TextTruncate.AtEnd, Parent = strip })

local index = 1
local function fighters(id)
	local list = {}
	for _, pl in Players:GetPlayers() do
		local hum = pl:GetAttribute("Match") == id and pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then table.insert(list, { pl = pl, hum = hum }) end
	end
	table.sort(list, function(a, b) return a.pl.UserId < b.pl.UserId end)
	return list
end
S.button({ Text = "NEXT", Size = UDim2.fromOffset(84, 32), Position = UDim2.fromOffset(250, 10), FontFace = S.COMIC, TextSize = S.SIZE.title, Parent = strip },
	function() index += 1 end)
S.button({ Text = "STOP", Size = UDim2.fromOffset(84, 32), Position = UDim2.fromOffset(344, 10), FontFace = S.COMIC, TextSize = S.SIZE.title,
	BackgroundColor3 = P.blood, TextColor3 = P.paper, Parent = strip }, function() UI.request("unwatch") end)

local function ownSubject()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then camera.CameraSubject = hum end
end

RunService.RenderStepped:Connect(function()
	local id = player:GetAttribute("Watch")
	gui.Enabled = id ~= nil
	if not id then return end
	local list = fighters(id)
	if #list == 0 then who.Text = "WAITING FOR THE ARENA…" return end
	index = (index - 1) % #list + 1
	local f = list[index]
	who.Text = f.pl.DisplayName:upper()
	who.TextColor3 = f.pl:GetAttribute("TextColor") and S.hex(f.pl:GetAttribute("TextColor")) or P.paper
	if camera.CameraSubject ~= f.hum then camera.CameraSubject = f.hum end
end)
player:GetAttributeChangedSignal("Watch"):Connect(function()
	if not player:GetAttribute("Watch") then ownSubject() end
	index = 1
end)
player.CharacterAdded:Connect(function(char) -- Roblox does this itself, except when a cinematic has the camera: then it would stay on the old body
	if char:WaitForChild("Humanoid", 15) and player.Character == char and not player:GetAttribute("Watch") then ownSubject() end
end)

return {}
