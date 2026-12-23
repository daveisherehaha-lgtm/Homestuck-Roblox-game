--[[ Menu and ambience audio: three buses (music, ambience, sfx), looping layers that cross-fade between moods, one-shot
interface sounds, and short original motifs (the SUPABURB theme and one cue per aspect) played note by note.
Recordings come only from the two libraries Roblox licenses for every experience: APM Music and Pro Sound Effects,
plus Roblox's own "electronicpingshort". All IDs were looked up and loaded in Studio on 2026-12-18. ]]

local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Settings = require(script.Parent.Settings)

local Audio = {}
local folder = Instance.new("Folder")
folder.Name = "HSAudio"
folder.Parent = SoundService

local function wire(from, to)
	local w = Instance.new("Wire")
	w.SourceInstance, w.TargetInstance, w.Parent = from, to, from
end
local out = Instance.new("AudioDeviceOutput")
out.Parent = folder
local bus = {}
for _, name in { "music", "ambience", "sfx" } do
	local f = Instance.new("AudioFader")
	f.Name, f.Parent = name, folder
	wire(f, out)
	bus[name] = f
end
local legacy = Instance.new("SoundGroup") -- combat and transformation sounds use Sound objects; this puts them on the same slider
legacy.Name, legacy.Parent = "HS_SFX", SoundService
Audio.group = legacy
Settings.onChange(function()
	for name, f in bus do f.Volume = (Settings.values[name] / 5) ^ 1.6 * 1.4 end
	legacy.Volume = (Settings.values.sfx / 4) ^ 1.6
end)

local function player(id, to)
	local p = Instance.new("AudioPlayer")
	p.Asset, p.Volume, p.Parent = "rbxassetid://" .. id, 0, folder
	wire(p, to)
	return p
end

------------------------------------------------------------------ looping layers
local LAYER = {
	music = { 9042861090, "music" }, -- APM "Cosmic Swirl"
	wind = { 9114625745, "ambience" }, hum = { 9119807688, "ambience" }, choir = { 9114792221, "music" },
	ghosts = { 9114228832, "ambience" }, machine = { 9117868129, "ambience" },
}
-- how loud each layer sits in each mood; a layer that is not listed fades out
local MOOD = {
	off = {},
	boot = { machine = 0.5, hum = 0.12 },
	corrupt = { machine = 0.25, ghosts = 0.5, hum = 0.4 },
	reveal = { wind = 0.5, music = 0.5 },
	menu = { wind = 0.4, hum = 0.12, music = 0.6 },
	database = { wind = 0.18, hum = 0.1, music = 0.25, choir = 0.3 },
	dread = { ghosts = 0.8, wind = 0.5, hum = 0.35 },
	game = { wind = 0.16 },
	-- places outside a session (picked from the player's attributes below)
	dreams = { choir = 0.3, music = 0.28, wind = 0.1 },
	lowas = { wind = 0.55, hum = 0.14 },
	lolar = { wind = 0.2, choir = 0.24, music = 0.14 }, lohac = { machine = 0.34, hum = 0.24 }, lofaf = { wind = 0.42, choir = 0.16 },
	crew = { hum = 0.22, machine = 0.06 },
	felt = { ghosts = 0.4, hum = 0.28, wind = 0.08 },
}
local layers, mood = {}, "off"
for name, l in LAYER do
	local p = player(l[1], bus[l[2]])
	p.Looping = true
	layers[name] = p
end
for m, set in MOOD do for name in set do assert(LAYER[name], "unknown audio layer " .. name .. " in mood " .. m) end end

function Audio.mood(name, fade)
	mood = name
	local want = MOOD[name]
	for layer, p in layers do
		local v = want[layer] or 0
		if v > 0 and not p.IsPlaying then p:Play() end
		TweenService:Create(p, TweenInfo.new(fade or 2, Enum.EasingStyle.Sine), { Volume = v }):Play()
		if v == 0 and p.IsPlaying then
			task.delay((fade or 2) + 0.1, function() if not MOOD[mood][layer] then p:Stop() end end)
		end
	end
end
function Audio.current() return mood end

-- Out in the world (server/Dreams, server/Adventure, server/Story), the game's quiet wind gives way to the place's own.
-- Only "game" and the place moods are swapped here, so the menu, the intro and cinematics keep theirs.
do
	local me = game:GetService("Players").LocalPlayer
	local PLACE = { dreams = true, lowas = true, lolar = true, lohac = true, lofaf = true, crew = true, felt = true }
	task.spawn(function()
		while true do
			task.wait(1)
			if mood ~= "game" and not PLACE[mood] then continue end
			local zone = me:GetAttribute("Zone")
			local want = me:GetAttribute("Hideout") and "crew" or (zone and zone:sub(1, 5) == "felt_" and "felt")
				or (PLACE[me:GetAttribute("Floor") or ""] and me:GetAttribute("Floor")) or "game"
			if want ~= mood then Audio.mood(want, 3) end
		end
	end)
end

------------------------------------------------------------------ one-shots
local SHOT = { -- id, volume, pitch spread (so nothing repeats exactly)
	type = { 9113146979, 0.5, 0.08 }, beep = { 9113880400, 0.35, 0.02 }, hover = { 9113880475, 0.16, 0.14 }, select = { 9114302479, 0.4, 0.03 },
	back = { 9119717523, 0.6, 0.06 }, static = { 9125999159, 0.4, 0.1 }, tear = { 9126000747, 0.45, 0.1 }, glitch = { 9113398718, 0.4, 0.12 },
	zap = { 9114277757, 0.4, 0.15 }, whoosh = { 9126228629, 0.55, 0.08 }, portal = { 9119805670, 0.7, 0.04 }, impact = { 9125404320, 0.9, 0.05 },
	whomp = { 9126088284, 0.8, 0.05 }, sparkle = { 9119447936, 0.5, 0.04 }, windup = { 9116227631, 0.5, 0.03 }, deny = { 9113085665, 0.3, 0.04 },
	thud = { 9116329927, 0.7, 0.12 }, crack = { 9126069838, 0.6, 0.06 }, pulse = { 9119855527, 0.6, 0.02 }, ping = { 12221990, 0.4, 0 },
	honk1 = { 9113438364, 0.45, 0.12 }, honk2 = { 9113438365, 0.45, 0.12 }, honk3 = { 9113438679, 0.45, 0.12 }, scratch = { 9118086936, 0.5, 0.05 },
	creak = { 9116604192, 0.7, 0.04 }, coins = { 9113849583, 0.7, 0.08 }, -- the lobby's hangouts (client/Hangout), looked up on 2026-12-22
}
function Audio.play(name, vol, speed, life)
	local s = SHOT[name]
	local p = player(s[1], bus.sfx)
	p.Volume = s[2] * (vol or 1)
	p.PlaybackSpeed = (speed or 1) * (1 + (math.random() - 0.5) * 2 * s[3])
	p:Play()
	Debris:AddItem(p, life or 6)
	return p
end

-- A record playing somewhere in the world, in time with everyone else's (client/Hangout). `level` is how loud the record itself is,
-- whatever the volume, so the lights can follow it with the music turned down.
function Audio.deck()
	local arm = Instance.new("AudioFader")
	arm.Volume, arm.Parent = 0, folder
	wire(arm, bus.music)
	local p = Instance.new("AudioPlayer")
	p.Volume, p.Looping, p.Parent = 1, true, folder
	wire(p, arm)
	local meter = Instance.new("AudioAnalyzer")
	meter.Parent = folder
	wire(p, meter)
	local token = 0
	return {
		play = function(id, since) -- nil lifts the needle
			token += 1
			local my = token
			p:Stop()
			if not id then return end
			p.Asset = "rbxassetid://" .. id
			task.spawn(function()
				local function at() return (workspace:GetServerTimeNow() - since) % p.TimeLength end
				for _ = 1, 100 do
					if my ~= token then return end
					if p.IsReady and p.TimeLength > 0 then break end
					task.wait(0.1)
				end
				if p.TimeLength <= 0 then return end -- it never loaded: the floor keeps time without it
				p.TimePosition = at()
				p:Play()
				while my == token do -- a machine that stalls falls behind the rest: put it back on the beat
					task.wait(3)
					if my == token and math.abs(p.TimePosition - at()) > 0.25 and math.abs(p.TimePosition - at()) < p.TimeLength - 1 then p.TimePosition = at() end
				end
			end)
		end,
		volume = function(v) arm.Volume = v end,
		level = function() return meter.PeakLevel end,
		player = p,
	}
end

------------------------------------------------------------------ original motifs
-- Notes are semitones above the sample's own pitch. The theme is eight notes: one for each letter of SUPABURB (Content.TITLE).
Audio.THEME = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Hangout")).THEME
function Audio.note(semi, vol, instrument)
	Audio.play(instrument or "ping", vol, 2 ^ (semi / 12), 3)
end
local CUE = { -- aspect = { notes, seconds between them, pitch, accent }
	Breath = { { 0, 7, 12, 16 }, 0.09, 0, "whoosh" }, Light = { { 0, 4, 7, 11, 16 }, 0.07, 2, "sparkle" }, Time = { { 0, 0, 3, 0, 0, 7 }, 0.12, -3, "thud" },
	Space = { { 0, 5, 10, 15 }, 0.16, -5, "portal" }, Life = { { 0, 4, 9, 12 }, 0.1, 3, "sparkle" }, Void = { { 0, -1, -2, -7 }, 0.18, -7, "whomp" },
	Heart = { { 0, 3, 7, 3 }, 0.1, 1, "pulse" }, Hope = { { 0, 5, 9, 12, 17 }, 0.09, 2, "sparkle" }, Mind = { { 0, 6, 1, 7 }, 0.12, 0, "zap" },
	Blood = { { 0, 3, 5, 3, 0 }, 0.11, -5, "pulse" }, Rage = { { 0, 1, 0, 1, 6 }, 0.14, -8, "glitch" }, Doom = { { 0, 6, 12, 18 }, 0.07, -6, "crack" },
	Guardian = { { 0, 12, 0, 12 }, 0.06, -2, "whoosh" },
}
function Audio.cue(aspect, gt)
	local c = CUE[aspect] or CUE.Guardian
	Audio.play(c[4], 0.6)
	for i, n in c[1] do
		task.delay((i - 1) * c[2], function()
			Audio.note(n + c[3], 0.8)
			if gt then Audio.note(n + c[3] + 12, 0.5) end
		end)
	end
end
Audio.CUE = CUE

task.spawn(function() -- warm the cache so the first click is not silent
	local temp = {}
	for _, s in SHOT do table.insert(temp, player(s[1], bus.sfx)) end
	ContentProvider:PreloadAsync(temp)
	for _, p in temp do p:Destroy() end
end)

return Audio
