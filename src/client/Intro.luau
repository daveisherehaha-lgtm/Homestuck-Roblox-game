--[[ The opening. Full version, about 30 seconds: machine start-up, session detection, corruption and silhouettes, the board
falling into place, the four kids, the title, the menu. Later launches get the 3 second version.
One thread runs the script; skipping cancels it and finish() puts everything where the menu expects it. ]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = require(Shared.Characters)
local Content = require(Shared.Content)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local World = require(script.Parent.MenuWorld)
local Dolls = require(script.Parent.Dolls)

local P, new, text, V, CF = S.P, S.new, S.text, Vector3.new, CFrame.new
local Intro = { playing = false }
local CAST = { "john", "rose", "dave", "jade" }
local HALL = V(0, -700, 0) -- the dark place under the world where the silhouettes wait

local function ease(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end

function Intro.play(full, onDone)
	Intro.playing = true
	local gui = new("ScreenGui", { Name = "HSIntro", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 20, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local black = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = gui })
	local term = new("Frame", { Size = UDim2.fromOffset(900, 560), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 3, Parent = gui })
	Kit.fit(new("UIScale", { Parent = term }), 900, 560, 40)
	local card = new("Frame", { Size = UDim2.fromOffset(520, 110), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 48, 1, -70), BackgroundColor3 = P.paper, BorderSizePixel = 0, Visible = false, ZIndex = 6, Parent = gui }, { S.border(P.void, 4) })
	Kit.fit(new("UIScale", { Parent = card }), 900, 560, 40)
	local cardBar = new("Frame", { Size = UDim2.new(0, 14, 1, 0), BorderSizePixel = 0, ZIndex = 7, Parent = card })
	local cardName = text({ Text = "", Size = UDim2.new(1, -40, 0, 64), Position = UDim2.fromOffset(32, 6), FontFace = S.COMIC, TextSize = 58, TextColor3 = P.void, ZIndex = 7, Parent = card })
	local cardSub = text({ Text = "", Size = UDim2.new(1, -40, 0, 24), Position = UDim2.fromOffset(34, 74), FontFace = S.BOLD, TextSize = 17, ZIndex = 7, Parent = card })
	local skipL = text({ Text = UserInputService.PreferredInput == Enum.PreferredInput.Touch and "TAP TO SKIP" or "ANY KEY SKIPS", Size = UDim2.new(1, -64, 0, 20), Position = UDim2.new(0, 0, 1, -32),
		TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.PIXEL, TextSize = 10, TextColor3 = P.dream, ZIndex = 8, Parent = gui })

	local stageDoll -- who is on the stage right now
	local hall = {} -- what was built for the silhouettes
	local thread, keys, finished
	local function finish()
		if finished then return end
		finished = true
		keys:Disconnect()
		for _, p in hall do p:Destroy() end
		for _, id in CAST do local d = Dolls.peek(id, "O") if d then Dolls.silhouette(d, false) Dolls.remove(d) end end
		World.assemble(true)
		World.settleLetters()
		World.stageNeutral()
		World.surge(0)
		World.clearStage(false)
		Audio.mood("menu", 1.5)
		Settings.set("introSeen", true)
		S.tween(black, 0.35, { BackgroundTransparency = 1 })
		term:Destroy() card:Destroy() skipL:Destroy()
		task.delay(0.5, gui.Destroy, gui)
		Intro.playing = false
		onDone()
	end

	------------------------------------------------------------ terminal
	local lines = {}
	local function line(s, color, size, cps)
		for _, l in lines do l.Position -= UDim2.fromOffset(0, 30) end
		local l = text({ Text = "", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 500), FontFace = S.BOLD, TextSize = size or 20, TextColor3 = color or P.green, ZIndex = 4, Parent = term })
		table.insert(lines, l)
		Kit.type(l, s, cps or 60, true)
		return l
	end
	local function drop(cover) -- the black screen turns out to be a checkerboard, and its squares fall off
		local NX, NY, left = 14, 8, 0
		black.BackgroundTransparency = 1
		for x = 0, NX - 1 do
			for y = 0, NY - 1 do
				local c = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((x + 0.5) / NX, (y + 0.5) / NY), Size = UDim2.new(1 / NX, 2, 1 / NY, 2),
					BackgroundColor3 = (x + y) % 2 == 0 and P.void or Color3.fromRGB(20, 19, 34), BorderSizePixel = 0, ZIndex = 2, Parent = gui })
				local d = math.sqrt((x - NX / 2 + 0.5) ^ 2 + (y - NY / 2 + 0.5) ^ 2) * cover + math.random() * cover * 2
				task.delay(d, function()
					S.tween(c, 0.7, { Position = c.Position + UDim2.fromScale(0, 1.2), Rotation = math.random(-140, 140), Size = UDim2.new(0.4 / NX, 0, 0.4 / NY, 0) }, Enum.EasingStyle.Quad).Completed:Wait()
					c:Destroy()
				end)
			end
		end
	end
	local function title(gap) -- one letter, one note
		for i = 1, World.letterCount() do
			World.dropLetter(i)
			task.delay(World.LETTER_FALL, function()
				Audio.note(Audio.THEME[i], 1)
				Audio.note(Audio.THEME[i] - 12, 0.7)
				Audio.play("thud", 0.5)
				World.shake(0.35)
			end)
			task.wait(gap)
		end
		task.wait(World.LETTER_FALL)
		Audio.play("impact")
		Audio.play("sparkle", 0.7)
		World.ripple()
		World.shake(1.6)
		for i = 1, World.letterCount(), 2 do World.burst(World.letterPoint(i) - V(0, 0, 4), i % 4 == 1 and P.green or P.dream, 24) end
	end

	local function short()
		Audio.mood("boot", 0.2)
		line("> SKAIANET BIOS 4.13 ............ OK", P.green, 20, 160)
		line("> SESSION STILL THERE ........... SOMEHOW", P.green, 20, 160)
		line("> WELCOME BACK", P.paper, 20, 120)
		task.wait(0.25)
		World.hideLetters()
		World.shot("title", 0.01)
		Audio.mood("reveal", 1)
		Audio.play("whoosh")
		for _, l in lines do l:Destroy() end
		drop(0.035)
		task.wait(0.35)
		title(0.05)
		task.wait(0.5)
	end

	local function long()
		---- 1. the machine wakes up
		Audio.mood("boot", 2.5)
		World.hideLetters()
		local cursor = text({ Text = "_", Size = UDim2.fromOffset(40, 30), Position = UDim2.fromOffset(0, 500), FontFace = S.BOLD, TextSize = 22, TextColor3 = P.green, ZIndex = 4, Parent = term })
		for i = 1, 5 do cursor.Visible = i % 2 == 1 task.wait(0.28) end
		cursor:Destroy()
		Audio.play("beep")
		line("SKAIANET SYSTEMS  BIOS v4.13", P.paper, 22, 70)
		line("MEMORY ............ 612K OK", nil, nil, 90)
		line("PAST .............. FOUND", nil, nil, 90)
		line("FUTURE ............ FOUND (DAMAGED)", P.gold, nil, 90)
		line("GRAVITY ........... OPTIONAL", nil, nil, 90)
		task.wait(0.35)
		---- 2. it finds a session
		line("", nil, nil, 999)
		line("C:\\SBURB> scan /sessions", P.paper, nil, 30)
		for i = 1, 3 do task.wait(0.22) Audio.play("beep", 0.6, 1 + i * 0.06) line("  . . .", P.dream, nil, 200) end
		Audio.play("sparkle", 0.6)
		line("1 SESSION DETECTED", P.green, 24, 50)
		line("PLAYERS EXPECTED: 4     PLAYERS PRESENT: " .. #Players:GetPlayers(), P.paper, nil, 80)
		line("CLIENT ACCEPTED: " .. Players.LocalPlayer.DisplayName:upper(), P.paper, nil, 60)
		task.wait(0.45)
		line("WARNING: SOMETHING ELSE IS ALREADY RUNNING", P.blood, 22, 45)
		task.wait(0.5)
		---- 3. it goes wrong, and there are people in it
		Audio.mood("corrupt", 0.6)
		local original = {}
		for _, l in lines do original[l] = l.Text end
		for i = 1, 14 do
			for l, s in original do l.Text = Kit.corrupt(s, i / 14) if Settings.values.flashes and math.random() < 0.3 then l.TextColor3 = math.random() < 0.5 and P.cyan or P.blood end end
			if i % 4 == 1 then Audio.play("static", 0.5) Kit.bars(gui, 0.14, 8) end
			task.wait(0.06)
		end
		for _, l in lines do l:Destroy() end
		table.clear(lines)
		local backdrop = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false, Size = V(500, 300, 1), CFrame = World.origin + HALL + V(0, 0, 40), Color = P.void, Material = Enum.Material.SmoothPlastic, Parent = workspace })
		table.insert(hall, backdrop)
		for i, id in CAST do
			local doll, c = Dolls.peek(id, "O"), Characters.list[id]
			local at = HALL + V((i - 2.5) * -14, 0, 0)
			if doll then
				local tint = S.hex(c.color):Lerp(P.paper, 0.25)
				Dolls.put(doll, World.origin * CF(at), workspace)
				Dolls.silhouette(doll, true, P.void, tint)
				local glow = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false, Size = V(0.4, 9, 9), Shape = Enum.PartType.Cylinder, CFrame = World.origin * CF(at + V(0, 4, 5)) * CFrame.Angles(0, math.pi / 2, 0),
					Color = tint:Lerp(P.void, 0.55), Material = Enum.Material.Neon, Parent = workspace })
				table.insert(hall, glow)
				Dolls.pose(doll, "show_" .. c.idle, 2)
			end
			local t0, side = os.clock(), i % 2 == 0 and 1 or -1
			World.direct(function()
				local k = os.clock() - t0
				return at + V(side * (3 - k * 2), 2.4 + i % 3, -8.5 + k * 1.6), at + V(0, 3.4, 0), 52, side * 0.07
			end)
			black.BackgroundTransparency = 1
			Audio.play("tear", 0.7)
			Audio.play("pulse", 0.5, 0.8 + i * 0.1, 1.2)
			Kit.bars(gui, 0.2, 12)
			local label = text({ Text = "", Size = UDim2.fromScale(1, 0.12), Position = UDim2.fromScale(0, side == 1 and 0.78 or 0.1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.PIXEL, TextSize = 30, TextColor3 = P.paper, ZIndex = 5, Parent = gui })
			for j = 1, 9 do
				label.Text = Kit.corrupt(c.name:upper(), 0.75 - j * 0.055)
				task.wait(0.07)
			end
			label:Destroy()
			black.BackgroundTransparency = 0
			task.wait(0.07)
		end
		for _, p in hall do p:Destroy() end
		for _, id in CAST do local d = Dolls.peek(id, "O") if d then Dolls.silhouette(d, false) Dolls.remove(d) end end
		Kit.type(text({ Text = "", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 26, TextColor3 = P.green, ZIndex = 5, Parent = term }), "YOU MAY WANT TO HOLD ON TO SOMETHING", 32, true)
		task.wait(0.6)
		term:ClearAllChildren()
		---- 4. the board
		Audio.mood("reveal", 2.5)
		Audio.play("whoosh", 1, 0.7)
		World.clearStage(true)
		World.assemble()
		local t0 = os.clock()
		World.direct(function() -- in over the empty middle while the checks rain down around the camera
			local k = ease((os.clock() - t0) / 5)
			return V(34 - 54 * k, 64 - 52 * k, -104 + 70 * k), V(0, 34 * (1 - k) + 2, 30 * (1 - k)), 84 - 24 * k, 0.16 * (1 - k)
		end)
		drop(0.07)
		for i = 1, 14 do task.wait(0.2) Audio.play("thud", 0.28, 0.8 + i * 0.05) end
		task.wait(1)
		Audio.play("impact", 0.7)
		World.ripple()
		World.shake(1)
		task.wait(0.6)
		---- 5. the cast
		for i, id in CAST do
			local doll, c = Dolls.peek(id, "O"), Characters.list[id]
			local color = S.hex(c.color)
			if stageDoll then Dolls.remove(stageDoll) end
			stageDoll = doll
			if doll then
				Dolls.put(doll, World.stage * CFrame.Angles(0, (i % 2 == 0 and -1 or 1) * 0.3, 0), workspace)
				Dolls.pose(doll, "show_" .. c.idle, 1.6)
			end
			World.stageColor(color:Lerp(P.paper, 0.2))
			World.ring(V(0, 2.3, 0), 22, color:Lerp(P.paper, 0.3), 0.8)
			World.burst(V(0, 5, 0), color:Lerp(P.paper, 0.4), 26)
			Audio.cue(c.classpect:match(" of (%a+)$"))
			Audio.play("whoosh", 0.5, 1.2)
			local s0, side = os.clock(), i % 2 == 0 and 1 or -1
			World.direct(function()
				local k = os.clock() - s0
				local e = 1 - math.exp(-k * 3)
				return V(side * (9 - e * 4), 3.4 + i % 2 * 2.6, -13 + e * 3.5), V(side * 2.6, 5.2, 0), 60 - e * 10, side * (0.12 - e * 0.07)
			end)
			cardName.Text, cardSub.Text = c.name:upper(), (c.handle .. "  //  " .. c.classpect):upper()
			cardBar.BackgroundColor3, cardSub.TextColor3 = color, color:Lerp(P.void, 0.2)
			card.AnchorPoint = Vector2.new(side == 1 and 0 or 1, 1)
			local rest = side == 1 and UDim2.new(0, 48, 1, -70) or UDim2.new(1, -48, 1, -70)
			card.Visible, card.Rotation, card.Position = true, side * -2, rest + UDim2.fromOffset(side * -160, 0)
			S.tween(card, 0.3, { Position = rest })
			task.wait(1.35)
		end
		card.Visible = false
		if stageDoll then Dolls.remove(stageDoll) end
		---- 6. the name
		World.stageNeutral()
		World.shot("title", 1.1)
		Audio.play("windup")
		task.wait(1.1)
		title(0.16)
		local tag = text({ Text = "", Size = UDim2.fromScale(1, 0.06), Position = UDim2.fromScale(0, 0.8), TextXAlignment = Enum.TextXAlignment.Center, FontFace = S.BOLD, TextSize = 22, TextColor3 = P.paper, TextStrokeTransparency = 0.4, ZIndex = 5, Parent = gui })
		Kit.type(tag, Content.TAGLINE, 40, true)
		task.wait(1.4)
	end

	local armed = os.clock() + 0.4 -- the key that started the replay must not also skip it
	keys = UserInputService.InputBegan:Connect(function(i)
		local ty = i.UserInputType
		if os.clock() < armed or not (ty == Enum.UserInputType.Keyboard or ty == Enum.UserInputType.MouseButton1 or ty == Enum.UserInputType.Touch or ty.Name:sub(1, 7) == "Gamepad") then return end
		if coroutine.status(thread) ~= "dead" then task.cancel(thread) end
		Audio.play("back")
		finish()
	end)
	thread = task.spawn(function()
		local ok, err = pcall(full and long or short)
		if not ok then warn("[Intro]", err) end
		finish()
	end)
end

function Intro.prefetch() for _, id in CAST do Dolls.get(id, "O") end end

return Intro
