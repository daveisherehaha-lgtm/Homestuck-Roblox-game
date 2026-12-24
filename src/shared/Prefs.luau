--[[ Player preferences: every setting and key binding, with the only values each may hold.
The client edits them (client/Settings), the server cleans and saves them with the profile (Data.setPrefs). ]]

local Prefs = {}

-- name = { default, { allowed values } }
Prefs.values = {
	cinematics = { "Full", { "Full", "Short" } },
	shake = { true, { true, false } },
	flashes = { true, { true, false } }, -- false: no glitch bars, strobes or full-screen flashes
	events = { true, { true, false } }, -- the menu world's occasional surprises
	size = { 1, { 0.85, 1, 1.15 } },
	camera = { 3, { 1, 2, 3, 4, 5 } }, -- how far the mouse turns the view (client/Settings)
	music = { 3, { 0, 1, 2, 3, 4, 5 } },
	ambience = { 4, { 0, 1, 2, 3, 4, 5 } },
	sfx = { 4, { 0, 1, 2, 3, 4, 5 } },
	ownerjoin = { true, { true, false } }, -- false: no announcement when an owner joins (client/OwnerNews)
	stickers = { true, { true, false } }, -- false: nobody else's pop up (shared/Stickers)
	introSeen = { false, { true, false } },
}

-- { id, label, default key, gamepad button (fixed) }
Prefs.actions = {
	{ "light", "ATTACK", "MouseButton1", "ButtonR2" },
	{ "heavy", "HEAVY ATTACK", "V", "ButtonR1" },
	{ "dodge", "DODGE", "C", "ButtonB" },
	{ "block", "BLOCK", "F", "ButtonL2" },
	{ "ability1", "ABILITY 1", "Q", "ButtonX" },
	{ "ability2", "ABILITY 2", "E", "ButtonY" },
	{ "ability3", "ULTIMATE", "R", "ButtonL1" },
	{ "fly", "FLY (GOD TIER)", "G", "DPadUp" },
	{ "sticker", "STICKERS", "T", "ButtonL3" },
	{ "lock", "LOCK CAMERA", "LeftShift", "ButtonR3" },
}

-- keys the game or Roblox already uses for something else
local RESERVED = { W = true, A = true, S = true, D = true, Space = true, Escape = true, Slash = true, Tab = true, Return = true, Unknown = true, LeftControl = true,
	One = true, Two = true, Three = true, Four = true, I = true, O = true, Up = true, Down = true, Left = true, Right = true, LeftBracket = true, RightBracket = true }
local names = { MouseButton1 = Enum.UserInputType.MouseButton1 }
for _, k in Enum.KeyCode:GetEnumItems() do
	if not RESERVED[k.Name] and k.Value < 1000 then names[k.Name] = k end -- 1000 and up are gamepad buttons
end
function Prefs.key(name) return names[name] end -- the Enum item to bind, or nil if that key may not be used

local SPARE = { "T", "Y", "H", "B", "N" } -- for an action that is newer than the save, when its key has already been given to something else
function Prefs.clean(t) -- anything missing, unknown or malformed falls back to its default
	t = type(t) == "table" and t or {}
	local inV, inK = type(t.values) == "table" and t.values or {}, type(t.keys) == "table" and t.keys or {}
	local out, used = { values = {}, keys = {} }, {}
	for name, spec in Prefs.values do
		local v = inV[name]
		out.values[name] = v ~= nil and table.find(spec[2], v) and v or spec[1]
		if v == false and table.find(spec[2], false) then out.values[name] = false end
	end
	local any = next(inK) ~= nil
	if any and inK.lock == nil then -- a save from before the camera could be locked. Shift is what everybody tries for it, so a dodge that is still on Shift moves over
		inK = table.clone(inK)
		local taken = {}
		for _, b in Prefs.actions do if inK[b[1]] ~= nil then taken[inK[b[1]]] = true end end
		local function spare(first)
			if not taken[first] then return first end
			for _, k in SPARE do if not taken[k] and k ~= "T" then return k end end
			return "LeftAlt"
		end
		if inK.dodge == "LeftShift" then
			inK.dodge = spare("C")
			taken[inK.dodge], taken.LeftShift = true, nil
		end
		inK.lock = spare("LeftShift")
	end
	for _, a in Prefs.actions do
		if not any or inK[a[1]] ~= nil then continue end
		local taken = {}
		for _, b in Prefs.actions do if inK[b[1]] ~= nil then taken[inK[b[1]]] = true end end
		if taken[a[3]] and a[1] == "sticker" then
			inK = table.clone(inK)
			for _, k in SPARE do if not taken[k] then inK[a[1]] = k break end end
		end
	end
	for _, a in Prefs.actions do
		local k = inK[a[1]]
		k = type(k) == "string" and names[k] and k or a[3]
		out.keys[a[1]] = k
		if used[k] then -- two actions on one key: the whole set goes back to defaults
			for _, b in Prefs.actions do out.keys[b[1]] = b[3] end
			break
		end
		used[k] = true
	end
	return out
end

do -- self-check
	local c = Prefs.clean({ values = { shake = false, size = 9, music = 0 }, keys = { heavy = "Z", block = "W" } })
	assert(c.values.shake == false and c.values.size == 1 and c.values.music == 0 and c.values.flashes == true, "prefs values")
	assert(c.keys.heavy == "Z" and c.keys.block == "F", "prefs keys")
	local old = Prefs.clean({ keys = { light = "MouseButton1", heavy = "T", dodge = "LeftShift", block = "F", ability1 = "Q", ability2 = "E", ability3 = "R", fly = "G" } }).keys
	assert(old.heavy == "T" and old.sticker == "Y", "a save from before there were stickers keeps its keys")
	assert(old.dodge == "C" and old.lock == "LeftShift", "Shift locks the camera now")
	local own = Prefs.clean({ keys = { light = "MouseButton1", heavy = "C", dodge = "LeftShift", block = "F", ability1 = "Q", ability2 = "E", ability3 = "R", fly = "G", sticker = "T" } }).keys
	assert(own.heavy == "C" and own.dodge == "Y" and own.lock == "LeftShift", "a key somebody chose stays theirs")
	assert(Prefs.clean({ keys = { heavy = "Q" } }).keys.heavy == "V", "duplicate keys reset")
	assert(Prefs.clean("junk").keys.light == "MouseButton1", "junk is ignored")
end

return Prefs
