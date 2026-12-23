--[[ The two owners of SUPABURB, by Roblox user id, and nowhere else: names can change, ids can't. Both can do exactly the same.
Checked against Roblox on 23 December 2026: both are in the group Supa Dupa Games (980596196), helladave as its owner (Supa) and DOWNRIGHTCH33KY as Dopa.

Only the server asks Owners.is, and it asks again for every single thing an owner does (server/Owner). What a client sees is the player attribute `Owner`,
which the server sets: it decides what is drawn and nothing else. ]]

local RunService = game:GetService("RunService")

local Owners = {}

Owners.IDS = {
	[266002121] = "helladave",
	[3992502386] = "DOWNRIGHTCH33KY",
}
Owners.TITLE = "SUPABURB OWNER"

-- Studio's test players have ids of their own (-1, -2), so there everybody may try the dashboard, as with the panel before it. A test that needs an
-- ordinary player sets workspace.TestOwners to the ids that may ("-1", or "none"). A published server never looks at any of this.
function Owners.is(player)
	if Owners.IDS[player.UserId] then return true end
	if not RunService:IsStudio() then return false end
	local only = workspace:GetAttribute("TestOwners")
	return only == nil or table.find(string.split(only, ","), tostring(player.UserId)) ~= nil
end

do -- self-check
	local n = 0
	for id, name in Owners.IDS do
		n += 1
		assert(type(id) == "number" and id > 0 and id % 1 == 0 and type(name) == "string", "an owner is a user id")
	end
	assert(n == 2, "exactly two owners")
end

return Owners
