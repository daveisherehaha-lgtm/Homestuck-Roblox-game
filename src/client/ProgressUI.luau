--[[ Interface for everything in shared/Progress: upgrades, goals, the pinned next goal, boon cards and the hit counter.
UI.luau calls this once with its own building blocks (kit), so these screens look and behave like the rest. ]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Progress = require(Shared.Progress)
local Boons = require(Shared.Boons)
local Objectives = require(Shared.Objectives)
local Characters = require(Shared.Characters)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Settings = require(script.Parent.Settings)
local Audio = require(script.Parent.Audio)

local C, new, text, button, tween, hex, SZ = S.C, S.new, S.text, S.button, S.tween, S.hex, S.SIZE
local player = Players.LocalPlayer
local function onPad() return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad end

return function(UI, kit)
	local gui, menus, window, card, center, ink, request = kit.gui, kit.menus, kit.window, kit.card, kit.center, kit.ink, kit.request

	local function showMessage(label, ok, msg)
		label.Text, label.TextColor3 = msg and msg:upper() or "", ok and C.health or C.danger
	end

	------------------------------------------------------------------ UPGRADES (permanent, bought with grist)
	local upMenu, uBody = window(860, 540, "PUNCH DESIGNIX // UPGRADES", C.gold)
	menus.upgrades = upMenu
	text({ Text = "UPGRADES LAST FOREVER AND APPLY TO EVERY CHARACTER.", Size = UDim2.new(1, -28, 0, 16), Position = UDim2.fromOffset(14, 10),
		FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = uBody })
	local upMsg = text({ Text = "", Size = UDim2.new(1, -28, 0, 16), Position = UDim2.new(0, 14, 1, -22), FontFace = S.BOLD, TextSize = SZ.caption, Parent = uBody })

	local function bonus(u, level)
		return string.format(u.pct and "+%d%% %s" or "+%d %s", math.floor(u.per * level * (u.pct and 100 or 1) + 0.5), u.text)
	end
	local upRows = {}
	for i, id in Progress.upgradeOrder do
		local u = Progress.upgrades[id]
		local f = card({ Size = UDim2.fromOffset(268, 144), Position = UDim2.fromOffset(14 + (i - 1) % 3 * 282, 32 + (i - 1) // 3 * 152),
			BackgroundColor3 = i % 2 == 0 and C.white or C.paper, Parent = uBody })
		text({ Text = u.name:upper(), Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 8), FontFace = S.HEAVY, TextSize = SZ.title, Parent = f })
		local r = { pips = {} }
		r.now = text({ Text = "", Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 34), FontFace = S.BOLD, TextSize = SZ.body, Parent = f })
		r.next = text({ Text = "", Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 52), TextSize = SZ.caption, TextColor3 = C.dim, Parent = f })
		for l = 1, u.max do
			r.pips[l] = new("Frame", { Size = UDim2.fromOffset(248 / u.max - 4, 10), Position = UDim2.fromOffset(10 + (l - 1) * 248 / u.max, 76),
				BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = f })
		end
		r.buy = button({ Text = "", Size = UDim2.new(1, -20, 0, 38), Position = UDim2.new(0, 10, 1, -46) }, function()
			local ok, msg = request("upgrade", id)
			showMessage(upMsg, ok, msg)
		end, "command")
		r.buy.Parent = f
		upRows[id] = r
	end
	function UI.showUpgrades()
		local p = UI.profile
		if not p then return end
		for id, r in upRows do
			local u, level = Progress.upgrades[id], p.Upgrades[id] or 0
			local cost = Progress.upgradeCost(id, level)
			r.now.Text = level > 0 and bonus(u, level):upper() or "NOT STARTED"
			r.next.Text = cost and "NEXT: " .. bonus(u, level + 1) or "AT ITS BEST"
			for l, pip in r.pips do pip.BackgroundColor3 = l <= level and C.gold or C.page end
			local can = cost ~= nil and p.Grist >= cost
			S.setCommand(r.buy, cost and cost .. " GRIST" or "MAXED")
			S.enable(r.buy, can)
		end
	end

	------------------------------------------------------------------ GOALS: what to do now (shared/Objectives), three a day, and a lifetime of them
	local goalMenu, gBody = window(860, 540, "TOTEM LATHE // GOALS", C.sylladex)
	menus.goals = goalMenu
	local pages, tabs, page = {}, {}, "now"
	for i, t in { { "now", "WHAT NOW" }, { "goals", "TODAY AND LIFETIME" } } do
		pages[t[1]] = new("Frame", { Name = t[1], Size = UDim2.new(1, 0, 1, -72), Position = UDim2.fromOffset(0, 46), BackgroundTransparency = 1, Visible = i == 1, Parent = gBody })
		tabs[t[1]] = button({ Name = "Tab" .. i, Text = t[2], Size = UDim2.fromOffset(200, 30), Position = UDim2.fromOffset(14 + (i - 1) * 208, 8), TextSize = SZ.heading }, function() page = t[1] UI.showGoals() end)
		tabs[t[1]].Parent = gBody
	end
	local resetL = text({ Text = "", Size = UDim2.fromOffset(310, 16), Position = UDim2.fromOffset(16, 2), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = pages.goals })
	text({ Text = "LIFETIME · PRESS A REWARD TO KEEP THAT GOAL ON YOUR SCREEN", Size = UDim2.fromOffset(500, 16), Position = UDim2.fromOffset(338, 2), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = pages.goals })
	local function goalList(on, x, w, y)
		return new("ScrollingFrame", { Size = UDim2.new(0, w, 1, -y), Position = UDim2.fromOffset(x, y), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = pages[on] },
			{ new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
				new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }) })
	end
	local dailyList, mileList = goalList("goals", 12, 310, 22), goalList("goals", 334, 514, 22)
	local nowLeft, nowRight = goalList("now", 12, 412, 0), goalList("now", 436, 412, 0)
	local goalMsg = text({ Text = "", Size = UDim2.new(1, -28, 0, 16), Position = UDim2.new(0, 14, 1, -22), FontFace = S.BOLD, TextSize = SZ.caption, Parent = gBody })
	local again = button({ Name = "FirstStepsAgain", Text = "SHOW THE FIRST STEPS", Size = UDim2.fromOffset(200, 30), Position = UDim2.new(1, -214, 0, 8), TextSize = SZ.heading }, function()
		if request("guide", "on") then UI.close() end
	end)
	again.Parent = gBody

	local TINT = { MAIN = C.sburb, ["OUT THERE"] = C.sylladex, ["THIS WEEK"] = C.gold, ["THE HOLIDAY"] = C.danger } -- whoever you are being gets their own colour
	local function clear(list) for _, ch in list:GetChildren() do if ch:IsA("GuiObject") then ch:Destroy() end end end
	local function showNow(p)
		clear(nowLeft) clear(nowRight)
		local heads = {}
		for i, e in Objectives.list(p) do
			local list = (e.group == "MAIN" or e.group == "OUT THERE") and nowLeft or nowRight
			local tint = TINT[e.group] or hex(Characters.list[p.Selected].color)
			if not heads[e.group] then
				heads[e.group] = true
				text({ Text = e.group, Size = UDim2.new(1, -14, 0, 20), FontFace = S.COMIC, TextSize = SZ.title, LayoutOrder = i * 2 - 1, Parent = list })
			end
			local f = card({ Name = e.key, Size = UDim2.new(1, -14, 0, 84), LayoutOrder = i * 2, BackgroundColor3 = e.done and C.white or C.paper, Parent = list })
			new("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = tint, BorderSizePixel = 0, Parent = f })
			text({ Text = e.text .. ".", Size = UDim2.new(1, -124, 0, 36), Position = UDim2.fromOffset(16, 6), FontFace = S.CLEAN, TextSize = 16, TextWrapped = true, TextColor3 = e.fresh and C.dim or C.ink, Parent = f })
			text({ Text = e.note or "", Size = UDim2.new(1, -124, 0, 16), Position = UDim2.fromOffset(16, 43), FontFace = S.CLEAN, TextSize = 13, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
			local back = new("Frame", { Size = UDim2.new(1, -184, 0, 8), Position = UDim2.fromOffset(16, 66), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = f })
			new("Frame", { Size = UDim2.fromScale(e.have / e.need, 1), BackgroundColor3 = e.done and C.health or C.sburb, BorderSizePixel = 0, Parent = back })
			text({ Text = string.format("%d/%d", e.have, e.need), Size = UDim2.fromOffset(52, 14), Position = UDim2.new(1, -160, 0, 63), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = f })
			text({ Text = e.pays or "", Size = UDim2.fromOffset(94, 30), Position = UDim2.new(1, -104, 0, 8), FontFace = S.BOLD, TextSize = SZ.caption, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, Parent = f })
			local pinned = p.Pin == e.key
			button({ Name = "Pin", Text = e.done and "CLAIM" or pinned and "PINNED" or "PIN", Size = UDim2.fromOffset(94, 32), Position = UDim2.new(1, -104, 1, -42), TextSize = SZ.heading }, function()
				if e.done then showMessage(goalMsg, request("claim", e.kind, e.id)) else showMessage(goalMsg, request("pin", e.key)) end
			end, (e.done or pinned) and "command" or "plain").Parent = f
		end
	end

	function UI.showGoals()
		local p = UI.profile
		if not p then return end
		UI.guided("goals")
		for id, f in pages do
			f.Visible = id == page
			tabs[id].BackgroundColor3, tabs[id].TextColor3 = id == page and C.ink or C.paper, id == page and C.paper or C.ink
			tabs[id]:SetAttribute("Base", tabs[id].BackgroundColor3:ToHex())
		end
		again.Visible = not Objectives.guiding(p)
		if page == "now" then return showNow(p) end
		clear(dailyList) clear(mileList)
		local left, dailies = 86400 - os.time() % 86400, 0
		resetL.Text = string.format("TODAY · NEW GOALS IN %dH %02dM", left // 3600, left % 3600 // 60)
		for i, g in Progress.goals(p) do
			local day = g.kind == "daily"
			if day then dailies += 1 end
			local side = day and -30 or -196 -- milestones keep their claim button on the right
			local f = card({ Size = UDim2.new(1, -14, 0, day and 120 or 70), LayoutOrder = i, BackgroundColor3 = g.done and C.white or C.paper, Parent = day and dailyList or mileList })
			new("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = g.done and C.health or C.page, BorderSizePixel = 0, Parent = f })
			text({ Text = g.text:upper(), Size = UDim2.new(1, side, 0, 20), Position = UDim2.fromOffset(16, 8), FontFace = S.BOLD,
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
			local back = new("Frame", { Size = UDim2.new(1, side, 0, 10), Position = UDim2.fromOffset(16, 32), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = f })
			new("Frame", { Size = UDim2.fromScale(g.have / g.need, 1), BackgroundColor3 = g.done and C.health or C.sburb, BorderSizePixel = 0, Parent = back })
			text({ Text = string.format("%d/%d", g.have, g.need) .. (g.steps and string.format("   STEP %d OF %d", g.step, g.steps) or ""), Size = UDim2.new(1, side, 0, 14),
				Position = UDim2.fromOffset(16, 48), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = f })
			local key = g.kind .. ":" .. g.id
			local b = button({ Text = (g.done and "CLAIM " or p.Pin == key and "PINNED " or "") .. "+" .. g.reward .. " GRIST", Size = day and UDim2.new(1, -30, 0, 38) or UDim2.fromOffset(160, 38),
				Position = day and UDim2.new(0, 16, 1, -48) or UDim2.new(1, -170, 0, 16) }, function()
				if g.done then showMessage(goalMsg, request("claim", g.kind, g.id)) else showMessage(goalMsg, request("pin", key)) end
			end, (g.done or p.Pin == key) and "command" or "plain")
			b.Parent = f
		end
		if dailies == 0 then
			text({ Text = "All of today's goals are done. New ones arrive tomorrow.", Size = UDim2.new(1, -14, 0, 40), TextWrapped = true, Parent = dailyList })
		end
	end

	------------------------------------------------------------------ the first steps: one panel where the pinned goal goes, until they are done or put away
	local SHUT = 28
	local steps = card({ Name = "FirstSteps", Size = UDim2.fromOffset(286, SHUT), Position = UDim2.new(1, -302, 0, 92), Visible = false, Parent = gui })
	local shut, atStep = false, nil
	local head = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, SHUT), BackgroundColor3 = C.sburb, BorderSizePixel = 0, Parent = steps })
	local headT = text({ Text = "", Size = UDim2.new(1, -86, 1, 0), Position = UDim2.fromOffset(10, 0), FontFace = S.COMIC, TextSize = 18, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
	local skip = button({ Name = "Skip", Text = "SKIP", TextSize = 12 }, function() request("guide", "off") end)
	skip.Parent = head
	local inner = new("Frame", { Size = UDim2.new(1, -20, 0, 0), Position = UDim2.fromOffset(10, SHUT + 6), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = steps },
		{ new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local stepName = text({ Text = "", Size = UDim2.new(1, 0, 0, 22), FontFace = S.COMIC, TextSize = SZ.title, LayoutOrder = 1, Parent = inner })
	local stepText = text({ Text = "", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, LayoutOrder = 2, Parent = inner })
	local TOUCH = { light = "HIT", heavy = "HEAVY", dodge = "DODGE", block = "BLOCK" } -- what the buttons on a touch screen say (Main.client)
	local stepParts = {}
	for i = 1, 2 do
		local f = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 2 + i, Parent = inner })
		stepParts[i] = { f = f, box = new("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(2, 5), BorderSizePixel = 0, Parent = f }, { S.border() }),
			t = text({ Text = "", Size = UDim2.new(1, -110, 1, 0), Position = UDim2.fromOffset(26, 0), FontFace = S.BOLD, Parent = f }),
			key = center({ Text = "", Size = UDim2.fromOffset(78, 20), Position = UDim2.new(1, -80, 0, 2), BackgroundTransparency = 0, BackgroundColor3 = C.ink, TextColor3 = S.P.green, FontFace = S.BOLD, TextSize = 12, Parent = f }) }
	end
	local function goStep()
		local at = UI.profile and Objectives.step(UI.profile)
		if not at then request("guide", "collect") elseif at.open == "gate" then request("enter") elseif at.open == "album" then UI.openAlbum("make") elseif at.open then UI.open(at.open) end
	end
	local stepB = button({ Name = "StepGo", Text = "", Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 5, TextSize = 18 }, goStep, "command")
	stepB.Parent = inner
	function UI.stepGo() if steps.Visible and stepB.Visible then goStep() end end -- client/Pad
	local function fitSteps() steps.Size = UDim2.fromOffset(286, shut and SHUT or SHUT + 16 + inner.AbsoluteSize.Y / math.max(head.AbsoluteSize.X / 286, 0.01)) inner.Visible = not shut end
	inner:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitSteps)
	Kit.sized(function() -- a thumb needs more to put it away with
		SHUT = Kit.short() and 50 or 28
		head.Size, inner.Position = UDim2.new(1, 0, 0, SHUT), UDim2.fromOffset(10, SHUT + 6)
		stepB.Size = UDim2.new(1, 0, 0, Kit.short() and 50 or 34)
		skip.Size, skip.Position = UDim2.fromOffset(Kit.short() and 76 or 50, SHUT - 8), UDim2.new(1, Kit.short() and -80 or -56, 0, 4)
		fitSteps()
	end)
	head.Activated:Connect(function() shut = not shut fitSteps() end)
	local function guideUp(p) return Objectives.guiding(p) and not UI.offering and not player:GetAttribute("Match") and not player:GetAttribute("Dreaming") and not (Kit.short() and player:GetAttribute("Run")) end
	function UI.guided(id) -- a window that is one of the steps has been opened
		local p = UI.profile
		if not p or not Objectives.guiding(p) or (p.Guide.n[id] or 0) >= Objectives.counted[id] then return end
		task.spawn(request, "guide", id)
	end
	local function paintSteps(p)
		local at, n = Objectives.step(p)
		local run = player:GetAttribute("Run") ~= nil
		steps.Visible = guideUp(p) and not (run and (not at or at.open and at.open ~= "gate")) -- nobody goes shopping in the middle of a fight
		if not steps.Visible then return end
		headT.Text = string.format("FIRST STEPS · %d OF %d", n, #Objectives.guide)
		stepName.Text = at and at.title or "THAT IS ALL OF THEM"
		stepText.Text = at and at.text or "The rest is more fun to find out."
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		for i, r in stepParts do
			local d = at and at.parts[i]
			r.f.Visible = d ~= nil
			if not d then continue end
			local have = Objectives.part(p, d)
			r.box.BackgroundColor3 = have >= d.n and C.sburb or C.white
			r.t.Text = d.text .. (d.n > 1 and string.format(" %d/%d", have, d.n) or "")
			local key = d.key and (touch and TOUCH[d.key] or not touch and Settings.label(d.key))
			r.key.Visible, r.key.Text = key ~= nil and key ~= false, key or ""
		end
		stepB.Visible = not at or at.open ~= nil and not run
		S.setCommand(stepB, (onPad() and "[^] " or "") .. (not at and (p.Guide.paid and "DONE" or "COLLECT " .. Objectives.PAY .. " GRIST") or at.button or ""))
		local id = at and at.title or ""
		if atStep and atStep ~= id then
			Audio.play("select", 0.7)
			head.BackgroundColor3 = C.white
			tween(head, 0.6, { BackgroundColor3 = C.sburb })
		end
		atStep = id
		fitSteps()
	end
	Settings.onChange(function() if UI.profile then paintSteps(UI.profile) end end) -- another key, or another device

	-- One goal stays on screen, so there is always a next thing (shared/Objectives.next says which).
	local track = button({ Text = "", Size = UDim2.fromOffset(286, 44), Position = UDim2.new(1, -302, 0, 92), Visible = false }, function()
		if not player:GetAttribute("Run") then UI.open("goals") end
	end)
	track.Parent = gui
	local trackT = text({ Text = "", Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 5), FontFace = S.CLEAN, TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = track })
	local trackBack = new("Frame", { Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 27), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = track })
	local trackFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.sburb, BorderSizePixel = 0, Parent = trackBack })

	function UI.refreshProgress(p, goalBtn, upBtn) -- after every profile update
		if upMenu.Visible then UI.showUpgrades() end
		if goalMenu.Visible then UI.showGoals() end
		paintSteps(p)
		local ready, afford = 0, 0
		for _, g in Progress.goals(p) do if g.done then ready += 1 end end
		for _, id in Progress.upgradeOrder do
			local cost = Progress.upgradeCost(id, p.Upgrades[id] or 0)
			if cost and p.Grist >= cost then afford += 1 end
		end
		if goalBtn then
			goalBtn.Text = "==> GOALS" .. (ready > 0 and string.format(" · %d DONE", ready) or "")
			upBtn.Text = "==> UPGRADES" .. (afford > 0 and string.format(" · %d READY", afford) or "")
		end
		local top, pinned = Objectives.next(p)
		track.Visible = not steps.Visible and not player:GetAttribute("Run") and not player:GetAttribute("Match") -- a fight has its own objective
		trackT.Text = (top.done and "DONE" or pinned and "PINNED" or top.group) .. " · " .. top.text .. (top.done and " · " .. top.pays or top.need > 1 and string.format(" · %d/%d", top.have, top.need) or "")
		trackFill.BackgroundColor3 = top.done and C.health or C.sburb
		tween(trackFill, 0.3, { Size = UDim2.fromScale(top.have / top.need, 1) })
	end

	------------------------------------------------------------------ BOONS (pick one of three, without stopping the fight: while blows fall they wait, folded into one strip)
	local boonF = new("Frame", { Name = "BoonOffer", Size = UDim2.fromOffset(290, 322), Position = UDim2.new(1, -306, 0.5, -160), BackgroundTransparency = 1, Visible = false, Parent = gui })
	local boonHead = center({ Text = "", Size = UDim2.new(1, 0, 0, 24), FontFace = S.HEAVY, TextSize = SZ.heading, TextColor3 = C.white,
		BackgroundTransparency = 0, BackgroundColor3 = C.ink, Parent = boonF })
	local function key(i) return onPad() and ({ "<", "v", ">", "^" })[i] or tostring(i) end -- the D-pad on a controller
	local cards = {}
	local STEP = 86
	for i = 1, 3 do
		local b = button({ Text = "", Size = UDim2.new(1, 0, 0, 78), Position = UDim2.fromOffset(0, 32 + (i - 1) * STEP) }, function() UI.pickBoon(i) end)
		b.Parent = boonF
		local band = new("Frame", { Size = UDim2.new(0, 44, 1, 0), BorderSizePixel = 0, Parent = b })
		cards[i] = { b = b, band = band,
			key = center({ Text = key(i), Size = UDim2.fromScale(1, 1), FontFace = S.HEAVY, TextSize = 26, Parent = band }),
			pair = center({ Text = "PAIR", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -18), FontFace = S.BOLD, TextSize = 11, BackgroundTransparency = 0, BackgroundColor3 = C.ink, TextColor3 = S.P.green, Visible = false, Parent = band }),
			name = text({ Text = "", Size = UDim2.new(1, -110, 0, 20), Position = UDim2.fromOffset(54, 8), FontFace = S.HEAVY, TextSize = SZ.heading, Parent = b }),
			rarity = text({ Text = "", Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -68, 0, 8), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 10, Parent = b }),
			text = text({ Text = "", Size = UDim2.new(1, -62, 0, 40), Position = UDim2.fromOffset(54, 30), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = b }) }
	end
	local rerollB = button({ Text = "", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 292), TextSize = SZ.caption }, function() UI.pickBoon(4) end)
	rerollB.Parent = boonF
	local waitB = button({ Name = "BoonWaiting", Text = "", Size = UDim2.fromOffset(290, 40), TextSize = SZ.heading, Visible = false }, function() UI.pickBoon(1) end, "command")
	waitB.Parent = gui
	local touch, offer
	local function sayReroll() rerollB.Text = string.format(touch and "REROLL\n%d LEFT" or "[" .. key(4) .. "] REROLL · %d LEFT", offer and offer.rerolls or 0) end
	local function placeBoons() -- touch: the cards go up and the reroll beside them, clear of the fight buttons
		for i, c in cards do c.key.Text = key(i) end
		touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		boonF.Position = touch and UDim2.new(1, -306, 0, Kit.short() and 80 or 142) or UDim2.new(1, -306, 0.5, -160)
		STEP = touch and Kit.short() and 81 or 86 -- a phone's Dodge is right under the third
		for i, c in cards do c.b.Position = UDim2.fromOffset(0, 32 + (i - 1) * STEP) end
		rerollB.Position = touch and UDim2.fromOffset(-136, 118) or UDim2.fromOffset(0, 292)
		rerollB.Size = touch and UDim2.fromOffset(122, 78) or UDim2.new(1, 0, 0, 28)
		waitB.Size = touch and UDim2.fromOffset(230, 52) or UDim2.fromOffset(290, 40)
		waitB.Position = touch and UDim2.new(1, -246, 0, Kit.short() and 80 or 142) or UDim2.new(1, -306, 1, -68)
		sayReroll()
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(placeBoons)
	Kit.sized(placeBoons)
	local chips = new("Frame", { Size = UDim2.fromOffset(520, 28), Position = UDim2.new(0, 134, 1, -174), BackgroundTransparency = 1, Parent = gui },
		{ new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	UI.boonChips = chips -- client/Hud puts them beside MENU on a phone

	local shown, opened = nil, -99
	function UI.dealt() return boonF.Visible end
	local function deal() -- the cards come in from the edge, one after another
		for i, c in cards do
			local home = UDim2.fromOffset(0, 32 + (i - 1) * STEP)
			c.b.Position = home + UDim2.fromOffset(340, 0)
			task.delay((i - 1) * 0.09, tween, c.b, 0.4, { Position = home }, Enum.EasingStyle.Back)
		end
	end
	local function foldBoons()
		local busy = Kit.brawl() and os.clock() - opened > 8 and not (boonF.Visible and os.clock() - (Kit.brawlT or 0) < 1.5) -- not out from under a finger
		local up = offer ~= nil and not busy
		if up and not boonF.Visible then deal() end
		if offer and not up and not waitB.Visible then Audio.play("select", 0.5) end
		boonF.Visible, waitB.Visible = up, offer ~= nil and not up
		waitB.Text = "==> " .. (offer and offer.more > 0 and offer.more + 1 .. " BOONS" or "A BOON") .. (touch and " · TAP" or " WAITING · [" .. key(1) .. "] LOOK")
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(foldBoons)
	Kit.onBrawl(function() foldBoons() if offer and Kit.brawl() then task.delay(1.6, foldBoons) end end)

	function UI.pickBoon(i)
		if not gui.Enabled or not offer then return end
		if boonF.Visible then task.spawn(request, i == 4 and "reroll" or "boon", i) return end
		opened = os.clock() -- folded: the first press only shows them
		foldBoons()
		task.delay(8.1, foldBoons)
	end
	function UI.setBoons(d)
		for _, ch in chips:GetChildren() do if ch:IsA("GuiObject") then ch:Destroy() end end
		for i, id in Progress.boonOrder do -- what you hold, as small cards above your health
			local n = d.have[id]
			if not n then continue end
			local b = Progress.boons[id]
			local col = hex(Boons.color(b))
			S.border().Parent = center({ Text = b.name:sub(1, 1) .. (n > 1 and n or ""), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 0, BackgroundColor3 = col,
				TextColor3 = S.onColor(col), FontFace = S.HEAVY, TextSize = SZ.heading, LayoutOrder = i, Parent = chips })
		end
		offer, UI.offering = d.offer and d, d.offer ~= nil
		local wasUp = boonF.Visible
		foldBoons()
		if UI.profile then UI.refreshProgress(UI.profile) end -- the first steps make room for them
		if not d.offer then shown = nil return end
		boonHead.Text = "CHOOSE A BOON" .. (d.more > 0 and string.format(" · %d MORE", d.more) or "")
		rerollB.Visible = d.rerolls > 0
		sayReroll()
		local sig = table.concat(d.offer, ",") .. d.more
		for i, c in cards do
			local b = Progress.boons[d.offer[i] or ""]
			c.b.Visible = b ~= nil
			if not b then continue end
			local col = hex(Boons.color(b))
			local with = Boons.pairs(b.id, d.have) -- the other half of a fusion is already yours
			local say = Boons.text(b, player.Character and player.Character:GetAttribute("Form")) .. (with and " Joins " .. with .. "." or "")
			c.pair.Visible, c.text.TextSize = with ~= nil, #say > 100 and 12 or #say > 74 and 13 or 14
			c.band.BackgroundColor3, c.key.TextColor3 = col, S.onColor(col)
			c.name.Text, c.text.Text = b.name:upper(), say
			c.rarity.Text, c.rarity.TextColor3 = b.rarity:upper(), ink(col)
		end
		if sig ~= shown and wasUp then deal() end
		shown = sig
	end

	------------------------------------------------------------------ hit counter
	local comboL = text({ Text = "", Size = UDim2.fromOffset(260, 80), FontFace = S.COMIC, TextSize = 54, -- at the left edge: the boons are dealt on the right, and the middle is for whoever you're hitting
		TextColor3 = C.white, TextStrokeTransparency = 1, Rotation = -7, Parent = gui })
	local comboPop, hits, hitT = new("UIScale", { Parent = comboL }), 0, 0
	Kit.sized(function() -- a phone has MENU and the thumb there
		comboL.Position = Kit.short() and UDim2.new(0.5, -430, 0.36, 0) or UDim2.new(0, 24, 0.33, 0)
		comboL.TextXAlignment = Kit.short() and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
	end)
	function UI.comboHit(crit)
		local t = os.clock()
		hits = t - hitT < 2.5 and hits + 1 or 1
		hitT = t
		if hits < 3 then return end
		comboL.Text = hits .. " HITS"
		comboL.TextColor3 = hits >= 50 and S.P.green or (hits >= 20 and C.gold or C.white)
		comboL.TextTransparency, comboL.TextStrokeTransparency = 0, 0
		comboPop.Scale = crit and 1.5 or 1.2
		tween(comboPop, 0.25, { Scale = 1 })
		task.delay(2.2, function()
			if t == hitT then tween(comboL, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 }) end
		end)
	end
end
