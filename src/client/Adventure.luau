--[[ The client side of server/Adventure: consorts hop in place (they're anchored sprites; only this client sees them move),
and the far lamps show lit for whoever relit them, since each player's quest is their own. ]]

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Adventure = {}
local lit = {}

function Adventure.profile(p)
	lit = p.Adventure and p.Adventure.lit or {}
	for _, head in CollectionService:GetTagged("HS_FarLamp") do
		local on = lit["l" .. head:GetAttribute("Lamp")] == true
		head.Material = on and Enum.Material.Neon or Enum.Material.Glass
		head.Color = on and Color3.fromHex("4E7FD0") or Color3.fromHex("2A3450")
		local light = head:FindFirstChildOfClass("PointLight")
		if light then light.Enabled = on end
	end
end
CollectionService:GetInstanceAddedSignal("HS_FarLamp"):Connect(function() Adventure.profile({ Adventure = { lit = lit } }) end)

local homes = {}
RunService.RenderStepped:Connect(function()
	local cam, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for i, model in CollectionService:GetTagged("HS_Consort") do
		homes[model] = homes[model] or model:GetPivot()
		local home = homes[model]
		if (home.Position - cam).Magnitude < 160 then
			model:PivotTo(home * CFrame.new(0, math.abs(math.sin(t * 2.2 + i * 1.7)) * 0.5, 0))
		end
	end
end)

return Adventure
