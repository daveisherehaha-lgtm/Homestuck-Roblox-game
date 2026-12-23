--[[ Puts a Denizen in his chamber (server/Denizens) while this player is in it. He is only built when somebody goes to see him, which takes
a couple of seconds, so the light on him comes up when he is there. Local, and gone when you leave. ]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Sets)
local Den = require(Shared.Denizens)
local Net = require(Shared.Net)
local S = require(script.Parent.Style)
local UI = require(script.Parent.UI)
local U = require(script.Parent.Underlings)

local V, CF = Vector3.new, CFrame.new
local me = Players.LocalPlayer
local lair -- { id, folder, body } while you are in one

-- What you make of him. A Denizen speaks so that only his own player understands (pages 7897 and 8986).
local WORDS = {
	typheus = {
		mine = "The noise turns over and there are words inside it, and they are for you.\n\nHe has been awake for a while. He is not angry about the oil. He says there is a Choice, and that you will know it when it comes, because it won't feel like one. Then he asks if there is any wind left up there.\n\nYou tell him you're working on it.",
		other = "It is one long sound, like every pipe on this planet clearing its throat. There is a pattern in it. You are nearly sure it is polite.\n\nWhatever he is saying, it isn't for you. This is the Land of Wind and Shade, and he is waiting for its Heir.",
	},
	yaldabaoth = {
		other = "You can't look straight at him. When he speaks the light gets louder.\n\nHe only ever had one player, and only that player could understand him. He offered him two roads, and one of them was to walk away.\n\nYou came in past the one he took.",
	},
}

local function close()
	if lair then lair.folder:Destroy() lair = nil end
end
local function open(id)
	close()
	local def, folder = Den.list[id], Instance.new("Folder")
	folder.Name = "Lair"
	folder.Parent = workspace
	local mine = { id = id, folder = folder }
	lair = mine
	local stand = K.part(V(1, 1, 1), CF(def.at + Den.STAND), S.P.void, nil, folder, { Transparency = 1, CastShadow = false })
	local pr = S.new("ProximityPrompt", { ActionText = "Listen", ObjectText = def.name, MaxActivationDistance = 26, RequiresLineOfSight = false, Enabled = false, Parent = stand })
	mine.pr = pr
	pr.Triggered:Connect(function()
		if not mine.body or mine.busy then return end
		mine.busy, pr.Enabled = true, false
		U.play(mine.body, "speak")
		task.wait(2.6)
		if lair ~= mine then return end
		local own = me.Character and me.Character:GetAttribute("CharId") == "john"
		UI.lore(def.name, own and WORDS[id].mine or WORDS[id].other)
		task.wait(4.6) -- he straightens up again
		mine.busy, pr.Enabled = false, true
	end)
	task.spawn(function()
		local ok, body = pcall(U.new, id, 1)
		if not ok then warn("[Lairs] couldn't build " .. id .. ": " .. tostring(body)) end -- meshes not allowed here: he is only a sound
		if lair ~= mine then if ok then body:Destroy() end return end
		if not ok then return end
		mine.body = body
		body:PivotTo(CF(def.at))
		body.Parent = folder
		local lights = {}
		local function light(parent, color, range, bright) table.insert(lights, { S.new("PointLight", { Color = S.hex(color), Range = range, Brightness = 0, Shadows = false, Parent = parent }), bright }) end
		local face = body:FindFirstChild(id == "typheus" and "static0" or "glow")
		if face then light(face, id == "typheus" and "D8FFE0" or "FFE0A0", 60, id == "typheus" and 0.35 or 0.45) end
		for _, p in { V(0, 60, -42), V(-20, 26, -48), V(26, 30, -40) } do
			light(K.part(V(0.4, 0.4, 0.4), CF(def.at + p), S.P.void, nil, folder, { Transparency = 1, CastShadow = false }), id == "typheus" and "E8FFF0" or "FFD8B0", 60, id == "typheus" and 0.32 or 0.26)
		end
		for _, l in lights do TweenService:Create(l[1], TweenInfo.new(2.2, Enum.EasingStyle.Sine), { Brightness = l[2] }):Play() end
		pr.Enabled = true
	end)
end

local function sync() local id = me:GetAttribute("Denizen") if id and Den.list[id] then open(id) else close() end end
Net.FX.OnClientEvent:Connect(function(k, d) -- an audience with him: nobody presses Listen meanwhile, and he leans into it
	if k ~= "audience" or not lair or d.id ~= lair.id then return end
	lair.busy = d.k ~= "over"
	if lair.pr then lair.pr.Enabled = d.k == "over" end
	if lair.body and (d.k == "verse" or d.k == "stamp") then U.play(lair.body, "speak") end
end)
me:GetAttributeChangedSignal("Denizen"):Connect(sync)
sync()

return {}
