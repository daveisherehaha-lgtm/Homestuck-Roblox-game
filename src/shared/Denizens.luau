--[[ The two Denizens the comic draws: Typheus, John's, and Yaldabaoth, Caliborn's. Echidna, Cetus, Hephaestus and the others are only ever
talked about, so they have no bodies here and must not be given any.
What both sides of the game need to know: where each one lives, and the line his body lies along. client/Denizens sculpts him on it,
server/Denizens builds his chamber round it and makes it solid, client/Lairs lets him in when you arrive.

path: { x, y, z, radius } in studs from his chamber's middle, from the top of his neck to the tip of his tail. He faces -Z, where you come in. ]]

local V = Vector3.new

local D = {}
D.SPAWN, D.STAND = V(0, 4, -92), V(0, 3, -58) -- where you arrive, and where he can hear you
D.list = {
	typheus = { name = "TYPHEUS", color = "2BE03A", at = V(9000, 0, 9000),
		path = { { 0, 84, -7, 9.2 }, { -1, 77, -6, 9.3 }, { 3, 66, -3, 9.6 }, { 8, 54, 1, 10.3 }, { 10.5, 42, 2, 10.9 }, { 9.5, 30, -1, 11.4 }, { 4, 19, -9, 11.8 }, { -8, 12.2, -17, 12 },
			{ -21, 12, -15, 11.8 }, { -29, 11.6, -3, 11.4 }, { -25, 11.2, 11, 11 }, { -11, 10.8, 22, 10.6 }, { 7, 10.3, 28, 10.1 }, { 26, 9.6, 22, 9.4 }, { 38, 8.8, 8, 8.6 }, { 50, 7.9, 15, 7.7 },
			{ 49, 7, 34, 6.8 }, { 28, 6.4, 47, 6.2 }, { 0, 5.9, 50, 5.7 }, { -28, 5.3, 45, 5.1 }, { -48, 4.7, 48, 4.5 }, { -46, 4.1, 62, 3.9 }, { -20, 3.6, 68, 3.4 }, { 10, 3.2, 67, 3 },
			{ 36, 3.4, 66, 2.8 }, { 53, 7, 68, 2.6 }, { 60, 19, 74, 2.4 }, { 57, 34, 85, 2 }, { 48, 44, 98, 0.9 } } },
	yaldabaoth = { name = "YALDABAOTH", color = "FFB020", at = V(-9000, 0, -9000),
		path = { { 0, 84, -8, 9.4 }, { 0, 77, -6, 9.5 }, { -1.5, 65, -2, 9.8 }, { -4, 53, 1, 10.3 }, { -6.5, 41, 1, 10.9 }, { -8, 29, -3, 11.5 }, { -5, 18.5, -11, 12.1 }, { 5, 12.6, -18, 12.4 },
			{ 18, 12.3, -15, 12.2 }, { 26, 11.9, -3, 11.8 }, { 23, 11.4, 11, 11.3 }, { 9, 11, 21, 10.8 }, { -10, 10.4, 27, 10.3 }, { -29, 9.8, 21, 9.6 }, { -39, 9, 6, 8.9 }, { -52, 8.2, 11, 8 },
			{ -52, 7.4, 30, 7.2 }, { -30, 6.7, 44, 6.5 }, { 0, 6.1, 48, 5.9 }, { 30, 5.5, 41, 5.3 }, { 50, 4.9, 44, 4.7 }, { 46, 4.3, 59, 4.1 }, { 16, 3.8, 64, 3.6 }, { -16, 3.3, 62, 3.1 },
			{ -40, 2.8, 66, 2.6 }, { -50, 2.3, 77, 2.1 }, { -36, 1.8, 85, 1.6 }, { -18, 1.1, 82, 0.8 } } },
}

--[[ An audience (server/Audience). wedges: how many the floor round him is cut into (a multiple of 5: `clear` of every five are left alone, or fewer if it picks one twice);
warn: seconds from red to breath; near, reach: where a wedge begins and ends; breath, stamp: what they do to you; speed: of the ring; side: how far round to either side
the words hang (radians), and between which distances from his middle; hangs: how long one waits for you; first, again: grist.
verses: how many words, seconds between what he does, and what that is, in turn. ]]
D.AUDIENCE = { wedges = 20, warn = 1.7, near = 26, reach = 108, breath = 26, stamp = 18, stampWarn = 1, speed = 40, side = 0.95, wordsFrom = 44, wordsTo = 74, hangs = 9, first = 800, again = 150,
	verses = {
		{ words = 4, every = 4.4, clear = 2, does = { { "breath" } } },
		{ words = 5, every = 3.8, clear = 2, does = { { "breath" }, { "stamp" }, { "roof" } } },
		{ words = 6, every = 3.6, clear = 1, does = { { "breath" }, { "stamp", "roof" }, { "breath", "stamp" } } },
	} }

do -- self-check: nobody lies through the floor, and he gets thinner all the way down
	for id, d in D.list do
		local widest = 0
		for i, p in d.path do
			assert(#p == 4 and p[2] >= p[4], id .. " goes through the floor at " .. i)
			widest = math.max(widest, p[4])
		end
		assert(d.path[#d.path][4] < 1 and widest > 11, id .. " has no tail")
	end
end

return D
