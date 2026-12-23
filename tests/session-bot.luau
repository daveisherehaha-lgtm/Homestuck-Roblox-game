-- Fights a whole session by itself: walks, swings, uses abilities, picks boons, takes the gates, meets the boss; _G.L is what happened. In a tools/solo.ps1 copy: require(game.ReplicatedStorage.Shared.SessionBot)() on the Client, out of the main menu.
-- Server first, for a certain route: TestHook:Invoke("force", "none", "jane"). Then Client: _G.play("jane") (their id). Then Server, once the attribute Run is set and 3 s later: TestHook:Invoke("brief", true).
-- Then Client: return _G.till(55), again until it says done. Next one: _G.gen += 1, Request "leave", 3.5 s, _G.lives = nil table.clear(_G.L).
local RS, H = game.ReplicatedStorage, game:GetService("HttpService")
local Net = require(RS.Shared.Net) local R = RS:FindFirstChild("Request", true)
local pl = game.Players.LocalPlayer
for _, g in pl.PlayerGui:GetDescendants() do if g:IsA("TextButton") and g.Text == "×" then _G.x = g end end
RS.CodexAdminRemote:FireServer("grantEverything")
local L = {} _G.L = L
local t0 = os.clock()
local function say(s) table.insert(L, ("%d %s"):format(os.clock() - t0, s)) end
game:GetService("LogService").MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then say("ERROR " .. m:sub(1, 300)) end end)
local res, offer
Net.FX.OnClientEvent:Connect(function(k, d) if k == "results" then res = d say(("RESULTS win=%s boss=%s floors=%s/%s grade=%s secs=%s falls=%s"):format(tostring(d.win), tostring(d.boss), tostring(d.floors), tostring(d.total), tostring(d.grade), tostring(d.seconds), tostring(d.me and d.me.falls))) end end)
Net.State.OnClientEvent:Connect(function(k, d) if k == "boons" then offer = d.offer end end)
local V = Vector3.new
_G.gen = 0 -- raise it to stop a bot that is still playing
_G.fight = function()
	res = nil _G.gen += 1 local mine = _G.gen
	local last, stuck, at0, lastA, lastB, hp0, deaths = nil, 0, V(), {0,0,0}, 0, nil, 0
	local taken, fights, saw = 0, 0, {}
	local best, bestT = nil, os.clock()
	while not res and _G.gen == mine do
		task.wait(0.12)
		local b = workspace:GetAttribute("Brief") b = b and H:JSONDecode(b)
		local c = pl.Character local hum = c and c:FindFirstChildOfClass("Humanoid") local root = c and c:FindFirstChild("HumanoidRootPart")
		if not b or not root or not hum then continue end
		if b.idx ~= last then last = b.idx say(("floor %d/%d %s: %s event=%s lives=%s hp=%d/%d"):format(b.idx, b.of, b.fid, b.obj, tostring(b.event), tostring(b.lives), hum.Health, hum.MaxHealth)) best = nil bestT = os.clock() end
		if b.lives ~= _G.lives then if _G.lives and b.lives < _G.lives then say("fell, lives " .. b.lives) end _G.lives = b.lives end
		for _, f in b.foes do if not saw[f[1]] then saw[f[1]] = true say("met " .. f[1] .. " hp " .. f[3]) end end
		local key = (b.have or 0) .. "/" .. (b.want or 0) .. (b.open and "open" or "") .. #b.pylons
		if key ~= best then best = key bestT = os.clock() elseif os.clock() - bestT > 60 and b.obj ~= "boss" then say("NO PROGRESS for a minute " .. key .. " foes " .. #b.foes .. " me " .. tostring(root.Position) .. " o " .. table.concat(b.o, ",")) bestT = os.clock() end
		if offer and os.clock() - lastB > 1 then lastB = os.clock() task.spawn(function() R:InvokeServer("boon", 1) end) end
		local p = root.Position
		local foe, fd = nil, 1e9 for _, f in b.foes do local d = (V(f[2][1], f[2][2], f[2][3]) - p).Magnitude if d < fd then foe, fd = f, d end end
		local goal
		if b.gate then goal = V(b.gate[1], b.gate[2], b.gate[3])
		elseif #b.pylons > 0 then local y = b.pylons[1] goal = V(y[1], y[2], y[3])
		elseif b.obj == "harvest" and #b.orbs > 0 and fd > 7 then local n = 1e9 for _, o in b.orbs do local q = V(o[1], o[2], o[3]) if (q - p).Magnitude < n then n = (q - p).Magnitude goal = q end end
		elseif foe then goal = V(foe[2][1], foe[2][2], foe[2][3]) if fd < 5 then goal = nil end end
		if goal and ((goal - p) * V(1, 0, 1)).Magnitude > 4 then hum:MoveTo(goal)
			if (p - at0).Magnitude < 0.6 then stuck += 1 if stuck % 6 == 0 then hum.Jump = true end if stuck > 40 then stuck = 0 say(("stuck at %d,%d,%d going to %d,%d,%d on %s"):format(p.X - b.o[1], p.Y - b.o[2], p.Z - b.o[3], goal.X - b.o[1], goal.Y - b.o[2], goal.Z - b.o[3], b.fid)) c:PivotTo(CFrame.new(goal + V(0, 5, 3))) end else stuck = 0 end
		else hum:MoveTo(p) end
		at0 = p
		if foe and fd < 26 then
			local d = (V(foe[2][1], foe[2][2], foe[2][3]) - p) if d.Magnitude < 0.1 then d = V(0, 0, -1) end d = d.Unit
			Net.Action:FireServer("light", d) fights += 1
			for i = 1, 3 do if os.clock() - lastA[i] > 2 + i then lastA[i] = os.clock() Net.Action:FireServer("ability", d, i) break end end
			if fights % 25 == 0 then Net.Action:FireServer("dodge", d) end
		end
	end
	say("done")
end
_G.play = function(id)
	R:InvokeServer("select", id, "O", true) task.wait(1.6)
	local a, m = R:InvokeServer("enter") task.wait(1.6) local x, y = R:InvokeServer("ready")
	say(id .. " enter " .. tostring(a) .. " " .. tostring(m) .. " ready " .. tostring(x) .. " " .. tostring(y))
	task.spawn(function() local ok, e = pcall(_G.fight) if not ok then say("BOT BROKE " .. e) end end)
end
_G.till = function(s) local t = os.clock() while os.clock() - t < s do local l = _G.L[#_G.L] if l and (l:find("done$") or l:find("BROKE")) then break end task.wait(0.3) end return table.concat(_G.L, "\n") end
