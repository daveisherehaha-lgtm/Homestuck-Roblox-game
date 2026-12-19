-- Sprite art for companions: real Homestuck sprites (homestuck.net walkaround/misc sprite archives),
-- uploaded privately to the user's account. Source PNGs are kept in companion_assets/.
-- States: idle, walk (walk2 alternates with it when present), sit, attack. Missing states fall back to idle.

local NANNA = "rbxassetid://119511337265997"
local JASPER = "rbxassetid://78243277788604"
local DAVE = "rbxassetid://118905203270709"
local BEC = "rbxassetid://108764745008198"
local SAL_IDLE, SAL_WALK = "rbxassetid://87288112857490", "rbxassetid://101311484726967"
local TURTLE = "rbxassetid://125005745441482"
local CAL_IDLE = "rbxassetid://80801435847149"
local CAL_WALK_A, CAL_WALK_B = "rbxassetid://111195848777146", "rbxassetid://101697283452437"

return {
	nannasprite = { idle = NANNA, walk = NANNA, sit = NANNA, attack = NANNA, width = 150, height = 240, offset = 2.1 },
	jaspersprite = { idle = JASPER, walk = JASPER, sit = JASPER, attack = JASPER, width = 250, height = 150, offset = 1.8 },
	salamander = { idle = SAL_IDLE, walk = SAL_WALK, sit = SAL_IDLE, attack = SAL_WALK, width = 100, height = 160, offset = 1.2 },
	turtle = { idle = TURTLE, walk = TURTLE, sit = TURTLE, attack = TURTLE, width = 130, height = 160, offset = 1.0 },
	davesprite = { idle = DAVE, walk = DAVE, sit = DAVE, attack = DAVE, width = 165, height = 135, offset = 2.0 },
	becsprite = { idle = BEC, walk = BEC, sit = BEC, attack = BEC, width = 140, height = 180, offset = 1.5 },
	lilcal = { idle = CAL_IDLE, walk = CAL_WALK_A, walk2 = CAL_WALK_B, sit = CAL_WALK_A, attack = CAL_IDLE, width = 170, height = 250, offset = 2.8 },
}
