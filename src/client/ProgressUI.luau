--[[ Interface for everything in shared/Progress: upgrades, goals, the pinned next goal, boon cards and the hit counter.
UI.luau calls this once with its own building blocks (kit), so these screens look and behave like the rest. ]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Progress = require(Shared.Progress)
local Boons = require(Shared.Boons)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)

local C, new, text, button, tween, hex, SZ = S.C, S.new, S.text, S.button, S.tween, S.hex, S.SIZE
local player = Players.LocalPlayer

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

	------------------------------------------------------------------ GOALS (three a day, plus lifetime milestones)
	local goalMenu, gBody = window(860, 540, "TOTEM LATHE // GOALS", C.sylladex)
	menus.goals = goalMenu
	local resetL = text({ Text = "", Size = UDim2.fromOffset(310, 16), Position = UDim2.fromOffset(16, 10), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = gBody })
	text({ Text = "LIFETIME", Size = UDim2.fromOffset(300, 16), Position = UDim2.fromOffset(338, 10), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, Parent = gBody })
	local function goalList(x, w)
		return new("ScrollingFrame", { Size = UDim2.new(0, w, 1, -60), Position = UDim2.fromOffset(x, 32), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 6, ScrollBarImageColor3 = C.ink, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = gBody },
			{ new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
				new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }) })
	end
	local dailyList, mileList = goalList(12, 310), goalList(334, 514)
	local goalMsg = text({ Text = "", Size = UDim2.new(1, -28, 0, 16), Position = UDim2.new(0, 14, 1, -22), FontFace = S.BOLD, TextSize = SZ.caption, Parent = gBody })

	function UI.showGoals()
		local p = UI.profile
		if not p then return end
		for _, list in { dailyList, mileList } do
			for _, ch in list:GetChildren() do if ch:IsA("GuiObject") then ch:Destroy() end end
		end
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
			local b = button({ Text = (g.done and "CLAIM " or "") .. "+" .. g.reward .. " GRIST", Size = day and UDim2.new(1, -30, 0, 38) or UDim2.fromOffset(160, 38),
				Position = day and UDim2.new(0, 16, 1, -48) or UDim2.new(1, -170, 0, 16) }, function()
				local ok, msg = request("claim", g.kind, g.id)
				showMessage(goalMsg, ok, msg)
			end, g.done and "command" or "plain")
			b.Active = g.done
			b.Parent = f
		end
		if dailies == 0 then
			text({ Text = "All of today's goals are done. New ones arrive tomorrow.", Size = UDim2.new(1, -14, 0, 40), TextWrapped = true, Parent = dailyList })
		end
	end

	-- The goal closest to finished stays on screen, so there is always a next thing.
	local track = button({ Text = "", Size = UDim2.fromOffset(286, 44), Position = UDim2.new(1, -302, 0, 92), Visible = false }, function()
		if not player:GetAttribute("Run") then UI.open("goals") end
	end)
	track.Parent = gui
	local trackT = text({ Text = "", Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 5), FontFace = S.BOLD, TextSize = SZ.caption,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = track })
	local trackBack = new("Frame", { Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 27), BackgroundColor3 = C.page, BorderSizePixel = 0, Parent = track })
	local trackFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.sburb, BorderSizePixel = 0, Parent = trackBack })

	function UI.refreshProgress(p, goalBtn, upBtn) -- after every profile update
		if upMenu.Visible then UI.showUpgrades() end
		if goalMenu.Visible then UI.showGoals() end
		local ready, afford, top = 0, 0, nil
		for _, g in Progress.goals(p) do
			if g.done then ready += 1 end
			top = top or g
		end
		for _, id in Progress.upgradeOrder do
			local cost = Progress.upgradeCost(id, p.Upgrades[id] or 0)
			if cost and p.Grist >= cost then afford += 1 end
		end
		goalBtn.Text = "==> GOALS" .. (ready > 0 and string.format(" · %d DONE", ready) or "")
		upBtn.Text = "==> UPGRADES" .. (afford > 0 and string.format(" · %d READY", afford) or "")
		track.Visible = top ~= nil and not (Kit.short() and player:GetAttribute("Run")) -- on a phone the boons need its place
		if not top then return end
		trackT.Text = top.done and string.format("DONE: %s · +%d", top.text:upper(), top.reward) or string.format("%s · %d/%d", top.text:upper(), top.have, top.need)
		trackFill.BackgroundColor3 = top.done and C.health or C.sburb
		tween(trackFill, 0.3, { Size = UDim2.fromScale(top.have / top.need, 1) })
	end

	------------------------------------------------------------------ BOONS (pick one of three, without stopping the fight)
	local boonF = new("Frame", { Name = "BoonOffer", Size = UDim2.fromOffset(290, 322), Position = UDim2.new(1, -306, 0.5, -160), BackgroundTransparency = 1, Visible = false, Parent = gui })
	local boonHead = center({ Text = "", Size = UDim2.new(1, 0, 0, 24), FontFace = S.HEAVY, TextSize = SZ.heading, TextColor3 = C.white,
		BackgroundTransparency = 0, BackgroundColor3 = C.ink, Parent = boonF })
	local pad = UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled
	local keys = pad and { "<", "v", ">" } or { "1", "2", "3" } -- D-pad on a controller
	local cards = {}
	local STEP = 86
	for i = 1, 3 do
		local b = button({ Text = "", Size = UDim2.new(1, 0, 0, 78), Position = UDim2.fromOffset(0, 32 + (i - 1) * STEP) }, function() UI.pickBoon(i) end)
		b.Parent = boonF
		local band = new("Frame", { Size = UDim2.new(0, 44, 1, 0), BorderSizePixel = 0, Parent = b })
		cards[i] = { b = b, band = band,
			key = center({ Text = keys[i], Size = UDim2.fromScale(1, 1), FontFace = S.HEAVY, TextSize = 26, Parent = band }),
			pair = center({ Text = "PAIR", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -18), FontFace = S.BOLD, TextSize = 11, BackgroundTransparency = 0, BackgroundColor3 = C.ink, TextColor3 = S.P.green, Visible = false, Parent = band }),
			name = text({ Text = "", Size = UDim2.new(1, -110, 0, 20), Position = UDim2.fromOffset(54, 8), FontFace = S.HEAVY, TextSize = SZ.heading, Parent = b }),
			rarity = text({ Text = "", Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -68, 0, 8), TextXAlignment = Enum.TextXAlignment.Right, FontFace = S.BOLD, TextSize = 10, Parent = b }),
			text = text({ Text = "", Size = UDim2.new(1, -62, 0, 40), Position = UDim2.fromOffset(54, 30), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = b }) }
	end
	local rerollB = button({ Text = "", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 292), TextSize = SZ.caption }, function() UI.pickBoon(4) end)
	rerollB.Parent = boonF
	local touch
	local function placeBoons() -- touch: the cards go up and the reroll beside them, clear of the fight buttons
		touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		boonF.Position = touch and UDim2.new(1, -306, 0, Kit.short() and 80 or 142) or UDim2.new(1, -306, 0.5, -160)
		STEP = touch and Kit.short() and 81 or 86 -- a phone's Dodge is right under the third
		for i, c in cards do c.b.Position = UDim2.fromOffset(0, 32 + (i - 1) * STEP) end
		rerollB.Position = touch and UDim2.fromOffset(-136, 118) or UDim2.fromOffset(0, 292)
		rerollB.Size = touch and UDim2.fromOffset(122, 78) or UDim2.new(1, 0, 0, 28)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(placeBoons)
	Kit.sized(placeBoons)
	local chips = new("Frame", { Size = UDim2.fromOffset(520, 28), Position = UDim2.new(0, 134, 1, -174), BackgroundTransparency = 1, Parent = gui },
		{ new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	UI.boonChips = chips -- client/Hud puts them beside MENU on a phone

	function UI.pickBoon(i)
		if boonF.Visible and gui.Enabled then task.spawn(request, i == 4 and "reroll" or "boon", i) end
	end
	local shown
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
		boonF.Visible = d.offer ~= nil
		if not d.offer then shown = nil return end
		boonHead.Text = "CHOOSE A BOON" .. (d.more > 0 and string.format(" · %d MORE", d.more) or "")
		rerollB.Visible, rerollB.Text = d.rerolls > 0, string.format(touch and "REROLL\n%d LEFT" or "[4] REROLL · %d LEFT", d.rerolls)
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
			if sig ~= shown then -- deal the cards in from the edge, one after another
				local home = UDim2.fromOffset(0, 32 + (i - 1) * STEP)
				c.b.Position = home + UDim2.fromOffset(340, 0)
				task.delay((i - 1) * 0.09, tween, c.b, 0.4, { Position = home }, Enum.EasingStyle.Back)
			end
		end
		shown = sig
	end

	------------------------------------------------------------------ hit counter
	local comboL = text({ Text = "", Size = UDim2.fromOffset(260, 80), Position = UDim2.new(0.5, 190, 0.36, 0), FontFace = S.COMIC, TextSize = 66,
		TextColor3 = C.white, TextStrokeTransparency = 1, Rotation = -7, Parent = gui })
	local comboPop, hits, hitT = new("UIScale", { Parent = comboL }), 0, 0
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
