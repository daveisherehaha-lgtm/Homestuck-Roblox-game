--[[ The player's live settings and key bindings. Everything reads Settings.values / Settings.keys; change them only through
Settings.set / Settings.bind so listeners hear about it and the server saves it. ]]

local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Prefs = require(Shared.Prefs)
local Net = require(Shared.Net)

local start = Prefs.clean(nil)
local Settings = { values = start.values, keys = start.keys }
local listeners, dirty = {}, false

function Settings.onChange(fn) table.insert(listeners, fn) fn() end -- runs now and after every change
local function changed(save)
	for _, fn in listeners do task.spawn(fn) end
	if not save or dirty then return end
	dirty = true
	task.delay(0.8, function() -- a burst of clicks is one save
		dirty = false
		for _ = 1, 4 do -- the server limits how fast requests may come
			local ok, saved = pcall(Net.Request.InvokeServer, Net.Request, "prefs", { values = Settings.values, keys = Settings.keys })
			if ok and saved then return end
			task.wait(0.4)
		end
	end)
end

local loaded = false
function Settings.load(saved) -- the first profile that arrives
	if loaded then return end
	loaded = true
	local c = Prefs.clean(saved)
	for k, v in c.values do Settings.values[k] = v end -- in place: other modules hold these tables
	for k, v in c.keys do Settings.keys[k] = v end
	changed(false)
end

function Settings.set(name, value)
	if Settings.values[name] == value or not table.find(Prefs.values[name][2], value) then return end
	Settings.values[name] = value
	changed(true)
end

function Settings.bind(action, keyName) -- a key that is already taken swaps with its old owner
	if not Prefs.key(keyName) then return false end
	for other, k in Settings.keys do
		if k == keyName then Settings.keys[other] = Settings.keys[action] end
	end
	Settings.keys[action] = keyName
	changed(true)
	return true
end
function Settings.resetKeys()
	for _, a in Prefs.actions do Settings.keys[a[1]] = a[3] end
	changed(true)
end

local PRETTY = { MouseButton1 = "CLICK", LeftShift = "SHIFT", RightShift = "R-SHIFT", LeftAlt = "ALT", CapsLock = "CAPS", Backquote = "`" }
local PAD = { ButtonL3 = "L-STICK", ButtonR3 = "R-STICK", ButtonR2 = "RT", ButtonR1 = "RB", ButtonL2 = "LT", ButtonL1 = "LB", ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y", DPadUp = "D-PAD UP", ButtonSelect = "VIEW" }
function Settings.keyName(name) return PRETTY[name] or name:upper() end
function Settings.padName(name) return PAD[name] or name end
function Settings.label(action) -- what to press for an action on the device in use
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		for _, a in Prefs.actions do if a[1] == action then return Settings.padName(a[4]) end end
	end
	return Settings.keyName(Settings.keys[action])
end
local TURN = { 0.4, 0.7, 1, 1.5, 2.2 }
Settings.onChange(function() UserInputService.MouseDeltaSensitivity = TURN[Settings.values.camera] end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function() changed(false) end)

return Settings
