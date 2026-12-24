--[[ The memories in the Dream Bubbles that can be dreamt again (server/Reverie runs them, client/Reverie shows them): one short game in each of the
six, about half a minute, one thing to do. Anybody in the bubble is in it. par is a good score; what is saved is p.Reverie = { best, day, par }. ]]
local L = {}

L.PAY, L.PER, L.CAP, L.ALL = 40, 6, 160, 600 -- grist, the first time each day: this much, so much a point, no more than; and once for all six at par
L.order = { "egbert", "frogs", "lohac", "derse", "prospit", "battlefield" }
L.list = {
	egbert = { name = "CAKE WEATHER", how = "Catch the cakes. Not the red boxes.", dur = 45, par = 18, color = "2ED0F0",
		note = "It is his birthday and it is raining cake. The ones in the red box are from the wrong baker." },
	frogs = { name = "THE RIGHT FROG", how = "Catch the %s ones.", dur = 45, par = 10, color = "4AC925",
		note = "Somebody has to breed a universe out of these, so it had better be the right one." },
	lohac = { name = "DON'T TOUCH THE FLOOR", how = "Get the record. The gears sink.", dur = 50, par = 10, color = "F2A400",
		note = "The floor is lava. It was always lava. That's the land." },
	derse = { name = "DREAMSELF", how = "Fly where you look. Go through the rings.", dur = 45, par = 14, color = "B07AFF",
		note = "Your dreamself can fly. It has been waiting for you to remember." },
	prospit = { name = "CLOUD READING", how = "Watch the cloud. Then stand on what it showed, in order.", dur = 60, par = 14, color = "F0C000",
		note = "The clouds over Skaia show you what's coming. All you have to do is do it." },
	battlefield = { name = "MOVE LIKE A KNIGHT", how = "Two and one. Take the black pawns.", dur = 50, par = 12, color = "C9C4D8",
		note = "Gold is where you stand, green is where a knight may go." },
}
L.frogs = { { "GREEN", "4AC925" }, { "BLUE", "2E7BE0" }, { "PINK", "F06AB8" }, { "GOLD", "F0C030" }, { "WHITE", "EDEBF0" } }

function L.pay(n) return math.min(L.CAP, L.PAY + math.max(0, n) * L.PER) end
L.N = 6 -- squares along the board
local STEP = { { 1, 2 }, { 2, 1 }, { -1, 2 }, { -2, 1 }, { 1, -2 }, { 2, -1 }, { -1, -2 }, { -2, -1 } }
L.blocked = { [33] = true, [34] = true } -- where the king and queen stand
function L.moves(sq) -- squares are 1 to 36, along the rows; where a knight on this one may go
	local x, z, out = (sq - 1) % L.N, (sq - 1) // L.N, {}
	for _, s in STEP do
		local a, b = x + s[1], z + s[2]
		if a >= 0 and a < L.N and b >= 0 and b < L.N and not L.blocked[b * L.N + a + 1] then table.insert(out, b * L.N + a + 1) end
	end
	return out
end
do -- a knight can get from any square to any other, or somebody would be stuck
	local seen, todo = { [1] = true }, { 1 }
	while #todo > 0 do
		for _, to in L.moves(table.remove(todo)) do if not seen[to] then seen[to] = true table.insert(todo, to) end end
	end
	local n = 0
	for _ in seen do n += 1 end
	assert(n == L.N * L.N - 2, "Reveries: a square no knight can reach")
	for _, id in L.order do assert(L.list[id], "Reveries: " .. id) end
end
return L
