-- Puts skins on dolls of your own avatar in rows of six, to photograph. Run on the Client of a solo copy (Studio MCP), after leaving the main menu and "grantEverything".
-- IDS: { { "john", "john_mastery" }, ... }. Then screen_capture with camera_position {-13.5, 2001 + 20 * row, -40}, look_at_position {-13.5, 2000.3 + 20 * row, 0}, row from 0.
local IDS = { { "john", "john_mastery" }, { "rose", "rose_mastery" } }
local R = game.ReplicatedStorage:FindFirstChild("Request", true)
local rack = Instance.new("Model") rack.Name = "Rack" rack.Parent = workspace
local w = Instance.new("Part") w.Anchored = true w.Size = Vector3.new(200, 300, 1) w.Position = Vector3.new(-12, 2080, 8) w.Color = Color3.fromRGB(200, 200, 206) w.Material = "SmoothPlastic" w.Parent = workspace
for i, x in IDS do
	local ok, a, m = pcall(function() return R:InvokeServer("preview", x[1], "O", x[2]) end)
	if ok and a and typeof(m) == "Instance" then
		local c = m:Clone() c.Name = x[2] c.HumanoidRootPart.Anchored = true
		c:PivotTo(CFrame.new(-((i - 1) % 6) * 5.4, 2000 + ((i - 1) // 6) * 20, 0) * CFrame.Angles(0, 0.3, 0)) c.Parent = rack
	end
	task.wait(1.2)
end
for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false end end
game:GetService("RunService").RenderStepped:Connect(function()
	local L = game.Lighting L.ClockTime = 14 L.Brightness = 2 L.Ambient = Color3.fromRGB(130, 130, 135) L.FogEnd = 1e6 workspace.CurrentCamera.FieldOfView = 30
	for _, e in L:GetChildren() do if e:IsA("PostEffect") then e.Enabled = false elseif e:IsA("Atmosphere") then e.Density = 0 end end
end)
return #rack:GetChildren()
