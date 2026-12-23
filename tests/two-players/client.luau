-- Each player's half of the two-player test: mutes everything, then does what the server script asks (remotes, moving, what this player sees).
local function hush(s) if s:IsA("Sound") or s:IsA("SoundGroup") or s:IsA("AudioPlayer") then s.Volume = 0 s:GetPropertyChangedSignal("Volume"):Connect(function() if s.Volume ~= 0 then s.Volume = 0 end end) end end
for _, r in { workspace, game:GetService("SoundService"), game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Lighting") } do
	for _, d in r:GetDescendants() do hush(d) end
	r.DescendantAdded:Connect(hush)
end

local RS, Log, pl = game:GetService("ReplicatedStorage"), game:GetService("LogService"), game:GetService("Players").LocalPlayer
local errs, talks, heard, fxs = {}, {}, {}, {}
Log.MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError and not m:find("CoreGui", 1, true) and not m:find("StarterScript", 1, true) then table.insert(errs, m) end end)
task.spawn(function() require(RS:WaitForChild("Shared"):WaitForChild("Net")).FX.OnClientEvent:Connect(function(k, d) table.insert(fxs, k) if k == "talk" and not d.close then table.insert(talks, d.name) end end) end)
task.spawn(function() require(RS:WaitForChild("Shared"):WaitForChild("Net")).Hangout.OnClientEvent:Connect(function(k, d) table.insert(heard, k .. " " .. tostring(d)) end) end)
RS:WaitForChild("TwoR", 60).OnClientInvoke = function(cmd, ...)
	if cmd == "req" then -- one more try if it came right behind another request, as the game's own menus do
		local r = RS:FindFirstChild("Request", true)
		local a, b = r:InvokeServer(...)
		if not a and b == "Slow down." then task.wait(0.2) a, b = r:InvokeServer(...) end
		return a, b
	elseif cmd == "go" then pl.Character:PivotTo(CFrame.new((...)))
	elseif cmd == "clear" then table.clear(talks) table.clear(heard) table.clear(fxs)
	elseif cmd == "talks" then return talks
	elseif cmd == "fx" then return fxs
	elseif cmd == "spenders" then -- the first line of the board by the tip jar, as it hangs there
		local p = workspace:FindFirstChild("SpenderBoard", true)
		local g = p and p:FindFirstChild("Screen")
		if not g then return "no board" end
		local row for _, f in g:GetChildren() do if f:IsA("Frame") and f.Position.Y.Offset == 60 then row = f end end
		local out = {} for _, t in row and row:GetChildren() or {} do if t:IsA("TextLabel") then table.insert(out, t.Text) end end
		return out[2] and out[2] .. " " .. out[3]
	elseif cmd == "owner" then return RS:FindFirstChild("Owner", true):InvokeServer(...)
	elseif cmd == "claim" then pl:SetAttribute("Owner", true) workspace:SetAttribute("TestOwners", "-1,-2")
	elseif cmd == "plates" then -- whose head has the owners' nameplate, as seen from here, and is it showing
		local out = {}
		for _, bb in pl.PlayerGui:GetChildren() do
			if bb.Name == "OwnerPlate" then
				local who = bb.Adornee and game:GetService("Players"):GetPlayerFromCharacter(bb.Adornee.Parent)
				table.insert(out, (who and who.UserId or "nobody") .. (bb.Enabled and " shown" or " hidden"))
			end
		end
		return out
	elseif cmd == "marks" then -- the names with an OWNER badge in Trollian's list and on the whole profile of ...
		local UI = require(pl.PlayerScripts.Client.UI)
		UI.openTrollian("here") task.wait(1.5)
		local out = {}
		local function look(g) for _, m in pl.PlayerGui[g]:GetDescendants() do if m.Name == "OwnerMark" then table.insert(out, m.Parent.Text) end end end
		look("Trollian") UI.openShowcase((...)) task.wait(1.5) look("Profile") UI.close()
		return out
	elseif cmd == "setting" then require(pl.PlayerScripts.Client.Settings).set(...)
	elseif cmd == "news" then local b = pl.PlayerGui:FindFirstChild("OwnerNews") return b and #b:GetChildren()
	elseif cmd == "old" then RS:FindFirstChild("CodexAdminRemote", true):FireServer(...)
	elseif cmd == "attack" then require(RS.Shared.Net).Action:FireServer("light", pl.Character:GetPivot().LookVector)
	elseif cmd == "watching" then
		local s = workspace.CurrentCamera.CameraSubject
		local m = s and s:FindFirstAncestorOfClass("Model")
		return m and m.Name
	elseif cmd == "fuzz" then -- rubbish of every kind at every remote there is. Says how many calls that was
		local deep = {} deep.a = { { {} } }
		local junk = { 0 / 0, math.huge, -1, "", "x", string.rep("z", 5000), true, {}, deep, { 1, 2, 3 }, { id = "john", form = {}, slot = 0 / 0 }, Vector3.new(0 / 0, 0, 0), CFrame.new(), workspace, pl, Enum.KeyCode.A }
		local cmds = { "do", "get", "set", "light", "heavy", "cast", "dodge", "block", "dev", "equip", "select", "claim", "party", "wear", "enter", "boon", "note", "deck", "grantEverything" }
		local n = 0
		for _, r in RS:GetDescendants() do
			if r == RS.TwoR or not (r:IsA("RemoteEvent") or r:IsA("RemoteFunction") or r:IsA("UnreliableRemoteEvent")) then continue end
			if r.Name == "FX" or r.Name == "State" then continue end -- the server never listens to these
			for i, j in junk do
				local calls = { { j }, { cmds[i % #cmds + 1], j }, { cmds[(i * 3) % #cmds + 1], j, junk[(i * 5) % #junk + 1] } }
				for _, c in calls do
					n += 1
					if r:IsA("RemoteFunction") then task.spawn(pcall, r.InvokeServer, r, table.unpack(c)) else pcall(r.FireServer, r, table.unpack(c)) end
				end
				task.wait(0.16)
			end
			for _, c in cmds do n += 1 if r:IsA("RemoteFunction") then task.spawn(pcall, r.InvokeServer, r, c) task.wait(0.16) else pcall(r.FireServer, r, c) end end
		end
		return n
	elseif cmd == "errors" then return errs
	elseif cmd == "heard" then return heard
	elseif cmd == "fire" then require(RS.Shared.Net).Hangout:FireServer(...)
	elseif cmd == "burst" then for _ = 1, (...) do require(RS.Shared.Net).Hangout:FireServer("note", 5) end
	elseif cmd == "lobby" then -- ENTER SESSION, once the opening is over: prompts don't show behind the main menu
		local C, t = pl.PlayerScripts:WaitForChild("Client"), os.clock()
		local Menu, UI = require(C.Menu), require(C.UI)
		while UI.menuOpen and os.clock() - t < 70 do Menu.play() task.wait(0.5) end
		task.wait(1)
		return not UI.menuOpen
	elseif cmd == "stand" then -- there, facing that, with the camera behind: a prompt only answers when it is on screen
		local at, look = ...
		pl.Character.Humanoid.Sit = false
		pl.Character:PivotTo(CFrame.lookAt(at, Vector3.new(look.X, at.Y, look.Z)))
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		workspace.CurrentCamera.CFrame = CFrame.lookAt(at + (at - look).Unit * 9 + Vector3.new(0, 4, 0), look)
	elseif cmd == "use" then -- hold a prompt down, and say how often it went off
		local p, n = ..., 0
		local c = p.Triggered:Connect(function() n += 1 end)
		p:InputHoldBegin() task.wait(p.HoldDuration + 0.2) p:InputHoldEnd() task.wait(0.4)
		c:Disconnect()
		return n
	elseif cmd == "deck" then -- how far this player's record is from where it should be, in seconds
		local h = workspace.World.Hangout
		for _, d in game:GetDescendants() do
			if d:IsA("AudioPlayer") and d.Looping and d.IsPlaying and d.TimeLength > 0 and d.Asset:find(tostring(require(RS.Shared.Hangout).RECORDS[math.max(1, h:GetAttribute("Record"))].id), 1, true) then
				return d.TimePosition - (workspace:GetServerTimeNow() - h:GetAttribute("Since")) % d.TimeLength
			end
		end
		return nil
	elseif cmd == "lit" then
		local n = 0
		for _, t in workspace.World.Hangout.DanceFloor:GetChildren() do if t:IsA("BasePart") and t.Material == Enum.Material.Neon then n += 1 end end
		return n
	elseif cmd == "tags" then -- [name] = how high up the Echeladder it hangs
		local seen = {}
		for _, d in workspace:GetChildren() do
			local g = d:IsA("BasePart") and d:FindFirstChildOfClass("BillboardGui")
			local l = g and g:FindFirstChildOfClass("TextLabel")
			if l then seen[l.Text:match("^%s*(.-)%s*$")] = d.Position.Y end
		end
		return seen
	elseif cmd == "strip" then -- how many fighters the bar across the top shows
		local g, n = pl.PlayerGui:FindFirstChild("Strife"), 0
		local top = g and g:FindFirstChildOfClass("Frame")
		for _, f in top and top.Visible and top:GetChildren() or {} do if f:IsA("Frame") then n += 1 end end
		return n
	elseif cmd == "why" then -- what could keep a prompt from answering
		local p = ... local at, cam = p.Parent.Position, workspace.CurrentCamera
		local _, seen = cam:WorldToViewportPoint(at)
		local open = {} for _, g in pl.PlayerGui:GetChildren() do if g:IsA("ScreenGui") and g.Enabled and g:FindFirstChildWhichIsA("Frame") then local n = 0 for _, c in g:GetChildren() do if c:IsA("GuiObject") and c.Visible then n += 1 end end if n > 0 then table.insert(open, g.Name) end end end
		return ("%.1f studs off, on screen %s, camera %s %.0f studs off, prompts %s, windows %s"):format((pl.Character:GetPivot().Position - at).Magnitude, tostring(seen), cam.CameraType.Name, (cam.CFrame.Position - at).Magnitude, tostring(game:GetService("ProximityPromptService").Enabled), table.concat(open, ","))
	elseif cmd == "pagemenu" then for _, d in pl.PlayerGui:GetDescendants() do if d:IsA("TextLabel") or d:IsA("TextButton") then if d.Text:find("LEAVE THE PAGE", 1, true) and d.Visible then return true end end end return false
	elseif cmd == "echo" then local g = pl.PlayerGui:FindFirstChild("EchoTag") return g and g.T.Text or nil
	elseif cmd == "prompton" then local q = (...):FindFirstChildOfClass("ProximityPrompt") return q ~= nil and q.Enabled
	elseif cmd == "skin" then -- what somebody looks like from here: the skin, how many pieces drift round them, the plate over their head
		local c, n = (...).Character, 0
		local root, f = c and c:FindFirstChild("HumanoidRootPart"), workspace:FindFirstChild("SkinFX")
		for _, p in f and root and f:GetChildren() or {} do if p.Size.Magnitude > 0.05 and (p.Position - root.Position).Magnitude < 7 then n += 1 end end
		local plate = c and c:FindFirstChild("Plate", true)
		return { id = c and c:GetAttribute("Skin"), n = n, plate = plate and plate.Text, idle = c and c:GetAttribute("SkinIdle") }
	elseif cmd == "window" then -- is that one open
		for _, w in pl.PlayerGui[(...)]:GetChildren() do if w:IsA("Frame") and w.Visible then return true end end
		return false
	elseif cmd == "shut" then require(pl.PlayerScripts.Client.UI).close()
	elseif cmd == "marked" then local c = (...).Character return c ~= nil and c:FindFirstChild("Mark", true) ~= nil
	elseif cmd == "set" then require(pl.PlayerScripts.Client.Settings).set(...)
	elseif cmd == "pop" then local g = pl.PlayerGui:FindFirstChild("StickerPop") local c = g and g.Adornee and g.Adornee.Parent return c and c.Name
	elseif cmd == "popwide" then local g = pl.PlayerGui:FindFirstChild("StickerPop") return g and g.Size.X.Scale
	elseif cmd == "fxseen" then local n = 0 for _, k in fxs do if k == (...) then n += 1 end end return n
	elseif cmd == "profile" then -- somebody's page, opened from here: every word on it
		require(pl.PlayerScripts.Client.UI).openShowcase((...))
		task.wait(2.5)
		local o = {}
		local function shown(x) while x and x:IsA("GuiObject") do if not x.Visible then return false end x = x.Parent end return true end
		for _, d in pl.PlayerGui.Profile:GetDescendants() do if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and shown(d) then table.insert(o, d.Text) end end
		return table.concat(o, " / "):upper()
	elseif cmd == "slip" then -- what the slip at the side says
		local f = pl.PlayerGui.HS:FindFirstChild("Slip", true)
		return f and f.Visible and f:FindFirstChildOfClass("TextLabel").Text or nil
	elseif cmd == "spectate" then -- what watching looks like from here (client/Spectate). ...: the arena, if there is one
		local g, floor, cam = pl.PlayerGui.Spectate, ..., workspace.CurrentCamera
		local sub = cam.CameraSubject
		local body = sub and sub:IsA("Humanoid") and sub.Parent
		local whose = body and game.Players:GetPlayerFromCharacter(body)
		local bars, top, n = 0, pl.PlayerGui:FindFirstChild("Strife"), 0
		top = top and top:FindFirstChildOfClass("Frame")
		for _, f in top and top.Visible and top:GetChildren() or {} do if f:IsA("Frame") then bars += 1 end end
		for _, x in floor and floor:GetDescendants() or {} do if x:IsA("BasePart") and x.LocalTransparencyModifier < 1 then n += 1 end end
		local who = "" for _, x in g:GetDescendants() do if x:IsA("TextLabel") and x.TextSize >= 20 and x.Parent:IsA("Frame") then who = x.Text end end
		return { on = g.Enabled, who = who, subject = whose and whose.Name or tostring(sub), fighter = whose ~= nil and whose ~= pl and whose:GetAttribute("Match") ~= nil, own = whose == pl,
			seen = body ~= nil and body:FindFirstChild("HumanoidRootPart") ~= nil and body.HumanoidRootPart.Position.Magnitude > 400, floor = n, bars = bars }
	elseif cmd == "load" then -- frames, memory and how much there is to draw
		local n, t = 0, os.clock()
		while os.clock() - t < 2 do game:GetService("RunService").RenderStepped:Wait() n += 1 end
		local parts = 0 for _, x in workspace:GetDescendants() do if x:IsA("BasePart") then parts += 1 end end
		return ("%d frames a second, %d MB, %d parts"):format(n / 2, game:GetService("Stats"):GetTotalMemoryUsageMb(), parts)
	elseif cmd == "has" then local m = ... return m ~= nil and m:IsDescendantOf(workspace)
	elseif cmd == "sees" then local p = game.Players:FindFirstChild((...)) local c = p and p.Character return c ~= nil and c.PrimaryPart ~= nil and pl.Character ~= nil and (c:GetPivot().Position - pl.Character:GetPivot().Position).Magnitude < 60 end
end
