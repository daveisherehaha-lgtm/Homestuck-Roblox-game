-- Plays any of the ten God Tier trials to its end, honestly: it stands where a player would and presses when they would. In a tools/solo.ps1 copy: require(game.ReplicatedStorage.Shared.TrialsBot)() on the Client, out of the main menu.
-- Then: _G.go("dave") return _G.wait_(60)   -- john rose dave jade jane roxy dirk jake aradia vriska. Rose and Jane take longer than a minute: call _G.wait_ again.
_G.errs = {} game:GetService("LogService").MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError then table.insert(_G.errs, m) end end)
local RS, RunS = game.ReplicatedStorage, game:GetService("RunService")
local As, Net = require(RS.Shared.Ascents), require(RS.Shared.Net)
local pl = game.Players.LocalPlayer
local V, TAU = Vector3.new, math.pi * 2
local st = {}
local function hit() Net.Action:FireServer("light", workspace.CurrentCamera.CFrame.LookVector) end
local function block(on) Net.Action:FireServer("block", on and workspace.CurrentCamera.CFrame.LookVector or nil, on) end
RunS.Heartbeat:Connect(function()
	local g = st.g
	if not g or not g.t0 or not pl.Character then return end
	local t = workspace:GetServerTimeNow() - g.t0
	if t < 0 then return end
	local p = g.goal and g.goal(t)
	if p then pl.Character:PivotTo(CFrame.new(g.o + p) * pl.Character:GetPivot().Rotation) pl.Character.HumanoidRootPart.AssemblyLinearVelocity = V() end
end)
local up = V(0, 3.2, 0)
local function T() return workspace:GetServerTimeNow() - st.g.t0 end
local function till(t) while st.g.t0 and T() < t do task.wait() end end
local B = {}
function B.john(g) g.on.ring = function(d) g.goal = function(t) return As.john.ring(d.i, t) end end end
function B.rose(g)
	g.on.path = function(d) g.path = d.path end
	g.on.walk = function(d) local path = g.path task.spawn(function() for i = 1, d.n do g.goal = function() return As.rose.pad(path[i]) + up end till(d.t + i * As.rose.step + 0.25) end end) end
end
function B.dave(g)
	g.on.loop = function(d)
		local pick for i = 1, 4 do if not d.held[i] and not d.held[tostring(i)] then pick = i break end end
		g.goal = function(t) t -= d.t if t > 7.2 then return As.dave.gear(pick) + up end local a = As.dave.hand(t) + math.pi return V(math.cos(a) * 18, 3.2, math.sin(a) * 18) end
	end
end
function B.jade(g)
	local home, i = {}, 1
	local function seek() i = nil for k = 1, 5 do if not home[k] then i = k break end end g.goal = i and function(t) return As.jade.world(i, t) end end
	seek() g.on.take = function(d) g.goal = function() return As.jade.place(d.i) + up end end
	g.on.home = function(d) home[d.i] = true seek() end g.on.drop = seek
end
function B.jane(g) g.goal = function() return As.jane.bed(1) + up end g.on.hp = function(d) local lo, k = 1e9, 1 for i, h in d.hp do if h > 0 and h < lo then lo, k = h, i end end g.goal = function() return As.jane.bed(k) + up end end end
function B.roxy(g)
	local home = {}
	local function seek() local i for k = 1, 6 do if not home[k] then i = k break end end g.goal = i and function() return As.roxy.thing(i) + up end end
	seek() g.on.take = function() g.goal = function() return As.roxy.home + up end end g.on.home = function(d) home[d.i] = true seek() end g.on.drop = seek
end
function B.dirk(g)
	g.goal = function() return up end
	g.on.shuffle = function(d) task.spawn(function()
		local slot = {} for i = 1, 7 do slot[i] = i end
		for _, s in d.swaps do slot[s[1]], slot[s[2]] = slot[s[2]], slot[s[1]] end
		local go = d.t + As.dirk.show + #d.swaps * d.each
		g.goal = function(t) return t > go + 0.1 and As.dirk.spot(slot[d.real]) + up or up end
		till(go + 0.9) hit()
	end) end
end
function B.jake(g) g.goal = function() return up end g.on.charge = function(d) block(d.real) end end
function B.aradia(g) g.goal = function() return up + V(0, 0, 9) end task.spawn(function() for i = 1, As.aradia.n do while not g.t0 do task.wait() end till(As.aradia.beat(i) - 0.03) if st.g ~= g then return end hit() end end) end
function B.vriska(g) local V8 = As.vriska task.spawn(function() while not g.t0 do task.wait() end till(0) for i = 1, 8 do g.goal = function() return V8.spot(i) + V(0, 4, 0) end till(T() + 0.6)
	local t = T() + 0.12 while V8.face(i, t - 0.08) ~= 8 or V8.face(i, t + 0.08) ~= 8 do t += 0.02 end till(t - 0.02) hit() till(T() + 0.6) end end) end
Net.FX.OnClientEvent:Connect(function(kind, d)
	if kind == "ascended" then st.up = true return end
	if kind ~= "ascent" then return end
	if d.k == "in" then st.o = d.o
	elseif d.k == "ready" then st.tries = d.tries local g = { o = st.o, t0 = d.t0, on = {} } st.g = g B[d.id](g)
	elseif d.k == "miss" then table.insert(st.miss, d.text) elseif d.k == "over" then st.over = d.won if st.g then st.g.goal, st.g.t0 = nil, nil end
	elseif d.k == "out" then st.g = nil st.out = true
	elseif st.g and st.g.on[d.k] then st.g.on[d.k](d) end
end)
_G.go = function(id)
	local R = RS:FindFirstChild("Request", true)
	st.miss, st.over, st.out, st.up, st.tries = {}, nil, nil, nil, 0
	R:InvokeServer("dev", "asc", { id = id, piece = "forget" }) task.wait(0.4) R:InvokeServer("dev", "asc", { id = id, piece = "all" }) task.wait(0.8)
	R:InvokeServer("select", id, "O", true) task.wait(2.5)
	return tostring(select(1, R:InvokeServer("ascend")))
end
_G.report = function() return ("won=%s tries=%s misses=[%s] out=%s risen=%s form=%s errs=%s"):format(tostring(st.over), tostring(st.tries), table.concat(st.miss, "; "), tostring(st.out), tostring(st.up), tostring(pl.Character and pl.Character:GetAttribute("Form")), table.concat(_G.errs, " / ")) end
_G.wait_ = function(s) local t = os.clock() while os.clock() - t < s and not st.up do task.wait(0.2) end return _G.report() end
