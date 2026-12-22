--[[ The lobby's places to hang around in: where they stand, the records on Dave's turntables and the rungs of the Echeladder.
server/Hangout builds them and keeps the rules; client/Hangout draws what differs from player to player and plays the sound. ]]
local V, CF = Vector3.new, CFrame.new
local X = {}

------------------------------------------------------------------ Dave's turntables (the desk itself is server/World's)
X.DESK = CFrame.lookAt(V(-40, 0, 36), V(-39, 0, 35.4))
X.FLOOR = X.DESK * CF(0, 0, -12.6) -- the middle of the dance floor in front of it
X.TILES, X.TILE = 5, 3.2
X.EAR = { 24, 78 } -- full volume up to here, nothing past there
X.RECORDS = { -- APM Music, looked up and loaded in Studio on 2026-12-22; `bpm` only steps the lights when nothing can be heard
	{ id = 1847591635, name = "RED DECK", bpm = 92, colors = { "E00707", "EDEBF0", "3A0A12" } },
	{ id = 1836654525, name = "WHITE DECK", bpm = 104, colors = { "EDEBF0", "40DDE2", "16202E" } },
	{ id = 1836160504, name = "GREEN DECK", bpm = 112, colors = { "4AC925", "E7C94B", "10240C" } },
}

------------------------------------------------------------------ the study
X.STUDY = V(-14, 6, 107) -- the middle of its floor, 40 by 30: walls on the west and the south
X.PIANO = CF(X.STUDY + V(-12, 0, 13)) -- against the south wall; you play it from its -Z side
X.KEYS = 20 -- semitones on its keyboard, up from C
X.THEME = { 0, 3, 7, 10, 12, 15, 14, 19 } -- SUPABURB's eight notes, semitones up from C: the intro plays them, and so must you (client/Audio)
X.REACH = 16 -- how far from the piano you can play it
X.FLAT = { [1] = true, [3] = true, [6] = true, [8] = true, [10] = true } -- the black keys of an octave
X.STEPS = { [0] = 0, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6 } -- semitone -> line of the stave (a flat sits with the note above it)
for s, up in { [1] = 1, [3] = 2, [6] = 4, [8] = 5, [10] = 6 } do X.STEPS[s] = up end
function X.stave(semi) return semi // 12 * 7 + X.STEPS[semi % 12] end

------------------------------------------------------------------ the Echeladder: act 2 (page 2305) up to act 4 (page 3791), bottom to top
X.LADDER = CFrame.lookAt(V(61.5, 0, -27), V(60.5, 0, -26.65))
X.RUNG_H, X.RUNGS, X.WIDE = 1.28, 50, 11 -- Content.rung stops at 50
X.names = { -- { name, rung, lettering }. The comic shows 2 to 9, 15 and 16 only before he has reached them, so their colours are ours
	{ "GREENTIKE", "4CD600", "F4FF3A" }, { "JUVESQUIRT", "1FB6C9", "EDFFFF" }, { "PLUCKY TOT", "FFA51E", "7A2A00" }, { "FIDGETY BOPPER", "7A3FD0", "FFD6FF" },
	{ "ANKLEBITER", "F0578A", "FFF0F6" }, { "CHAMP-FRY", "FFE36A", "B04A00" }, { "PESKY URCHIN", "2C4AA8", "9FE0FF" }, { "NIPPER CADET", "8A9A3A", "F6FFD0" },
	{ "BRAVESPROUT", "1F8A4C", "C8FFD8" }, { "COOL BUCKAROO", "B0FFFF", "5A5A5A" }, { "KNEEHIGH PILGRIM", "F22C26", "FFFFFF" }, { "MOPPET OF DESTINY", "D684D8", "6A00FF" },
	{ "GADABOUT PIPSQUEAK", "E4FF00", "8A8A00" }, { "BOY-SKYLARK", "40FF1A", "0A7A0A" }, { "RUMPUS BUSTER", "A04A1E", "FFD8A0" }, { "LODESTAR YOUTH", "24308A", "FFE96A" },
	{ "STOUTRUNT", "C6FF17", "00908A" }, { "MR. SNOOZYPRINCE MCSLEEPYPANTS", "D6D6D6", "B101AF" }, { "CALLOUSED TENDERFOOT", "751B6E", "FFFFFF" }, { "OVERBITE UPSTART", "B4AFEF", "1200B0" },
	{ "BRITCHES RIPPER", "D80000", "FF9A9A" }, { "SCAMPERMASTER", "DEC69B", "0A8A2A" }, { "YOU ARE THE STAR.", "EAFF00", "101010" }, { "ITS YOU", "EAFF00", "101010" },
	{ "JUNGLEGYM SWASHBUCKLER", "1200FF", "FFBA00" }, { "UNREAL HEIR", "FFC600", "FFFFFF" }, { "RASCALSPRAT", "78DD6D", "E00000" }, { "RUNGJUMPIN' RAGAMUFFIN", "BF7000", "FFB423" },
	{ "SCURRYWART", "FF92C6", "C01AA8" }, { "SHARKBAIT SPARKPLUG", "000000", "E6D300" }, { "ECTOBIOLOBABYSITTER", "2D8A00", "FFFFFF" },
}
function X.rung(n) -- past the last rung the comic names, a rung is only its number
	local r = X.names[n]
	if r then return r[1], r[2], r[3] end
	return "RUNG " .. n, n % 2 == 0 and "4A92F7" or "C7E6FF", n % 2 == 0 and "FFFFFF" or "1A4A9A"
end
return X
