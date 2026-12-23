--[[ Puts a character somewhere. Always this, never PivotTo by itself: a seat is welded to whoever sits on it, so moving a seated player
took the lobby's sofa along to the floor and held them there, frozen, for the whole session. ]]
return function(char, cf)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if seat then
		local weld = seat:FindFirstChild("SeatWeld")
		if weld then weld:Destroy() end
		hum.Sit = false
	end
	char:PivotTo(cf)
end
