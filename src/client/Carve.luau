--[[ Sculpt.build, with patience. A client can only hold about seven editable meshes at once, and each is freed the moment it is finished, so when a
lot is being built at the same time (a lobby loading, a skin's effects, a floor's horizon) one of them is refused. It used to stay missing for
the whole visit. This waits for room and tries again. Use it instead of calling Sculpt.build: Carve(list). It yields, as Sculpt.build does. ]]

local Sculpt = require(script.Parent.Sculpt)
local TRIES, PAUSE = 60, 0.12
local worked, hopeless = false, false -- hopeless: nothing was ever built, so meshes are switched off in the place's settings

local busy = 0 -- how many are being built now: no more than four, so that it is rarely refused at all

local function build(list, cell)
	for try = 1, TRIES do
		local ok, out = pcall(Sculpt.build, list, cell)
		if ok then worked = true return out end
		if hopeless or try == TRIES or not string.find(tostring(out), "no EditableMesh", 1, true) then
			if try == TRIES and not worked then hopeless = true end
			error(out, 0)
		end
		task.wait(PAUSE + math.random() * PAUSE) -- not all of them again at the same instant
	end
	return nil
end

return function(list, cell) -- cell: see Sculpt.build
	while busy >= 4 do task.wait() end
	busy += 1
	local ok, out = pcall(build, list, cell)
	busy -= 1
	if not ok then error(out, 0) end
	return out
end
