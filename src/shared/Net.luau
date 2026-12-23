-- Remotes. Server creates them; clients wait for them.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local isServer = RunService:IsServer()
local folder = RS:FindFirstChild("Remotes")
if not folder then
	if isServer then
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = RS
	else
		folder = RS:WaitForChild("Remotes")
	end
end

local function get(name, class)
	local r = folder:FindFirstChild(name)
	if r then return r end
	if not isServer then return folder:WaitForChild(name) end
	r = Instance.new(class)
	r.Name = name
	r.Parent = folder
	return r
end

return {
	Action = get("Action", "RemoteEvent"), -- client -> server: combat input
	FX = get("FX", "RemoteEvent"), -- server -> clients: effects, cinematics, toasts
	State = get("State", "RemoteEvent"), -- server -> client: profile snapshot / hud
	Hangout = get("Hangout", "RemoteEvent"), -- both ways: the piano, the horns, the record, the safe (server/Hangout)
	Request = get("Request", "RemoteFunction"), -- client -> server: menus (buy, select, equip...)
	Owner = get("Owner", "RemoteFunction"), -- owner -> server: the dashboard. server/Owner checks who is asking every time
}
