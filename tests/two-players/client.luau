-- Each player's half of the two-player test: mutes everything, then does what the server script asks (remotes, moving, what this player sees).
local function hush(s) if s:IsA("Sound") or s:IsA("SoundGroup") or s:IsA("AudioPlayer") then s.Volume = 0 s:GetPropertyChangedSignal("Volume"):Connect(function() if s.Volume ~= 0 then s.Volume = 0 end end) end end
for _, r in { workspace, game:GetService("SoundService"), game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Lighting") } do
	for _, d in r:GetDescendants() do hush(d) end
	r.DescendantAdded:Connect(hush)
end

local RS, Log, pl = game:GetService("ReplicatedStorage"), game:GetService("LogService"), game:GetService("Players").LocalPlayer
local errs, talks = {}, {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError and not m:find("CoreGui", 1, true) and not m:find("StarterScript", 1, true) then table.insert(errs, m) end end)
task.spawn(function() require(RS:WaitForChild("Shared"):WaitForChild("Net")).FX.OnClientEvent:Connect(function(k, d) if k == "talk" and not d.close then table.insert(talks, d.name) end end) end)
RS:WaitForChild("TwoR", 60).OnClientInvoke = function(cmd, ...)
	if cmd == "req" then -- one more try if it came right behind another request, as the game's own menus do
		local r = RS:FindFirstChild("Request", true)
		local a, b = r:InvokeServer(...)
		if not a and b == "Slow down." then task.wait(0.2) a, b = r:InvokeServer(...) end
		return a, b
	elseif cmd == "go" then pl.Character:PivotTo(CFrame.new((...)))
	elseif cmd == "clear" then table.clear(talks)
	elseif cmd == "talks" then return talks
	elseif cmd == "errors" then return errs
	elseif cmd == "strip" then -- how many fighters the bar across the top shows
		local g, n = pl.PlayerGui:FindFirstChild("Strife"), 0
		local top = g and g:FindFirstChildOfClass("Frame")
		for _, f in top and top.Visible and top:GetChildren() or {} do if f:IsA("Frame") then n += 1 end end
		return n
	elseif cmd == "has" then local m = ... return m ~= nil and m:IsDescendantOf(workspace)
	elseif cmd == "sees" then local p = game.Players:FindFirstChild((...)) local c = p and p.Character return c ~= nil and c.PrimaryPart ~= nil and pl.Character ~= nil and (c:GetPivot().Position - pl.Character:GetPivot().Position).Magnitude < 60 end
end
