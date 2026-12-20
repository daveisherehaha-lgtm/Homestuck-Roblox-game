-- Sprite art for companions: real Homestuck sprites (homestuck.net walkaround/misc sprite archives),
-- uploaded to the Supa Dupa Games group (980596196), which owns the game, so they load in its places. Source PNGs are kept in companion_assets/.
-- States: idle, walk (walk2 alternates with it when present), sit, attack, talk (mouth open; CompanionsClient flips to it
-- while a companion or consort speaks, and squashes the sprite instead when there is none). Missing states fall back to idle.

local NANNA = "rbxassetid://140270762950600"
local JASPER = "rbxassetid://81227355899129"
local DAVE = "rbxassetid://94001860330466"
local BEC = "rbxassetid://107101760889778"
local SAL_IDLE, SAL_WALK = "rbxassetid://135132647833045", "rbxassetid://107293506321069"
local TURTLE = "rbxassetid://77374610484695"
local CAL_IDLE = "rbxassetid://121279514035395"
local CAL_WALK_A, CAL_WALK_B = "rbxassetid://111738561183414", "rbxassetid://120582203206905"

return {
	nannasprite = { idle = NANNA, walk = NANNA, sit = NANNA, attack = NANNA, width = 150, height = 240, offset = 2.1 },
	jaspersprite = { idle = JASPER, walk = JASPER, sit = JASPER, attack = JASPER, width = 250, height = 150, offset = 1.8 },
	salamander = { idle = SAL_IDLE, walk = SAL_WALK, sit = SAL_IDLE, attack = SAL_WALK, width = 100, height = 160, offset = 1.2 },
	turtle = { idle = TURTLE, walk = TURTLE, sit = TURTLE, attack = TURTLE, width = 130, height = 160, offset = 1.0 },
	davesprite = { idle = DAVE, walk = DAVE, sit = DAVE, attack = DAVE, width = 165, height = 135, offset = 2.0 },
	becsprite = { idle = BEC, walk = BEC, sit = BEC, attack = BEC, width = 140, height = 180, offset = 1.5 },
	lilcal = { idle = CAL_IDLE, walk = CAL_WALK_A, walk2 = CAL_WALK_B, sit = CAL_WALK_A, attack = CAL_IDLE, width = 170, height = 250, offset = 2.8 },
}
