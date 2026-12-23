--[[ The nine sections of the Owner Dashboard (client/Owner has the window). A page is rows of panels that wrap, on the grey of a comic's page: white
panels, heavy ink, a black caption with the title. Anything with a button is made from shared/OwnerActions, so it can't promise what the server doesn't do.

	P_[section](body, page)   draws it;   what changes by itself is in a `live` part, drawn again only when what it shows has changed ]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local List = require(Shared.OwnerActions)
local Owners = require(Shared.Owners)
local Content = require(Shared.Content)
local Characters = require(Shared.Characters)
local Companions = require(Shared.Companions)
local Cards = require(Shared.Cards)
local Skins = require(Shared.Skins)
local Bonds = require(Shared.Bonds)
local Ascents = require(Shared.Ascents)
local S = require(script.Parent.Style)
local Kit = require(script.Parent.Kit)
local Tag = require(script.Parent.OwnerTag)
local Line = require(script.Parent.OwnerLine)

local P, C, new, text, hex, SZ = S.P, S.C, S.new, S.text, S.hex, S.SIZE
local O = UDim2.fromOffset
local LILAC = hex("DAD3EE")
local PRESETS = { "The server restarts soon. Finish what you're doing!", "Welcome to SUPABURB! Thanks for playing.", "Test night: tell us about anything odd you see.", "Everybody to the gates. One big session!" }

return function(Owner)
	local Pages, P_ = {}, {}
	local lives = {} -- { frame, sign, draw }: the parts of this page that keep up with the server

	------------------------------------------------------------------ the pieces
	local function with(base, props) for k, v in props or {} do base[k] = v end return base end -- all of it before it has a parent: a size changed afterwards left letters where they had been
	local function flow(parent, gap, props) -- children in a row that wraps, as high as it needs to be
		return new("Frame", with({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = parent }, props),
			{ new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, gap or 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
	end
	local function column(parent, gap, props)
		return new("Frame", with({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = parent }, props), { new("UIListLayout", { Padding = UDim.new(0, gap or 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	end
	local function scroll(parent, props)
		return new("ScrollingFrame", with({ Name = "Scroll", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 10, ScrollBarImageColor3 = P.void, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false, Parent = parent }, props), { new("UIListLayout", { Padding = UDim.new(0, 18), SortOrder = Enum.SortOrder.LayoutOrder }),
			new("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 22), PaddingTop = UDim.new(0, 20), PaddingBottom = UDim.new(0, 20) }) })
	end
	local function caption(parent, title, w) -- the black box with the title, over the panel's top edge
		local f = new("Frame", { Name = "Caption", Size = O(w or 10, 28), AutomaticSize = w and Enum.AutomaticSize.None or Enum.AutomaticSize.X, Position = O(-6, -14), Rotation = -1, BackgroundColor3 = P.void, BorderSizePixel = 0, ZIndex = 3, Parent = parent }, { new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) })
		text({ Text = title, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, FontFace = S.COMIC, TextSize = 20, TextColor3 = P.green, ZIndex = 3, Parent = f })
	end
	local function panel(parent, title, width, props) -- a white panel; returns the column inside it. width: a share of the row
		local f = new("Frame", with({ Name = title or "Panel", Size = UDim2.new(width or 1, width and width < 1 and -9 or 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = P.paper, BorderSizePixel = 0, Parent = parent }, props), { S.border(P.void, 3) })
		if title then caption(f, title) end
		return column(f, 8, { Size = UDim2.new(1, -28, 0, 0), Position = O(14, title and 22 or 12) }), new("Frame", { Name = "Foot", Size = O(1, 14), BackgroundTransparency = 1, LayoutOrder = 9999 }), f
	end
	local function inside(parent, title, width, props) local col, foot, f = panel(parent, title, width, props) foot.Parent = col return col, f end
	local function note(parent, s, props)
		return text(with({ Text = s, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = S.CLEAN, TextSize = 15, TextWrapped = true, TextColor3 = P.void, Parent = parent }, props))
	end
	local function btn(parent, label, w, fn, col, props)
		local p = { Text = label, Size = typeof(w) == "UDim2" and w or O(w or 120, 38), FontFace = S.COMIC, TextSize = 18, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = col or P.paper, TextColor3 = col and S.onColor(col) or P.void, Parent = parent }
		return S.button(with(p, props), fn)
	end
	local function doer(parent, id, args, w, label, props) -- a button for one action, with what it needs already known
		local a = List.by[id]
		local b = btn(parent, label or a.name, w, function() Owner.run(id, args and table.clone(args)) end, Owner.RISK[id] and P.blood or nil, props)
		b.Name = "Do_" .. id
		return b
	end
	local function tile(parent, k, v, w, col) -- one number
		local f = new("Frame", { Size = typeof(w) == "UDim2" and w or O(w or 130, 58), BackgroundColor3 = col or P.paper, BorderSizePixel = 0, Parent = parent }, { S.border(P.void, 3) })
		text({ Text = k, Size = UDim2.new(1, -16, 0, 14), Position = O(10, 6), FontFace = S.BOLD, TextSize = SZ.caption, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		local _, _, phone = Owner.size()
		return text({ Text = v, Size = UDim2.new(1, -14, 0, 30), Position = O(10, 22), FontFace = S.COMIC, TextSize = phone and 22 or 26, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	end
	local function copy(parent, k, v, w) -- something to copy: Roblox has no clipboard for a game, so pressing it marks it all for Ctrl+C
		local f = new("Frame", { Size = typeof(w) == "UDim2" and w or O(w or 250, 34), BackgroundTransparency = 1, Parent = parent })
		text({ Text = k, Size = UDim2.new(0.42, -4, 1, 0), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		local b = Owner.field({ Name = "Copy", Text = tostring(v), TextEditable = false, Size = UDim2.new(0.58, -4, 0, 28), Position = UDim2.new(0.42, 0, 0, 3), FontFace = S.FONT, TextSize = 14, ClipsDescendants = true, Parent = f })
		b.Focused:Connect(function() task.defer(function() b.SelectionStart, b.CursorPosition = 1, #b.Text + 1 end) end)
		return f
	end
	local function live(parent, sign, draw, make) -- draw(frame, info) again whenever sign(info) says something else
		local e = { sign = sign, draw = draw, make = make or function() return column(parent, 8) end }
		table.insert(lives, e)
		return e
	end
	local function beat(e, force)
		local i = Owner.info
		if not i then
			if not e.f then e.f = e.make() note(e.f, "LOADING…", { FontFace = S.COMIC, TextSize = SZ.title, TextColor3 = C.dim }) end
			return
		end
		local s = e.sign(i)
		if s == e.last and not force then return end
		e.last = s
		if e.f then e.f:Destroy() end
		e.f = e.make()
		e.draw(e.f, i)
	end

	-- An action with everything it takes to choose, and the button. fixed: what is known already. Used on the pages and in a panel of its own (Owner.form)
	local function controls(parent, a, fixed, done, w)
		local args, first = table.clone(fixed or {}), nil
		local row = flow(parent, 8)
		for i, t in a.takes do
			if args[i] ~= nil then continue end
			local kind, label = t[1], t[2]:upper()
			if kind == "text" then
				local box = Owner.field({ Name = "Words", PlaceholderText = t[2]:sub(1, 1):upper() .. t[2]:sub(2) .. (t.opt and " (you can leave it out)" or ""), Size = UDim2.new(1, 0, 0, 38), LayoutOrder = i, Parent = row }, nil)
				box:GetPropertyChangedSignal("Text"):Connect(function()
					if utf8.len(box.Text) and utf8.len(box.Text) > List.TEXT then box.Text = box.Text:sub(1, utf8.offset(box.Text, List.TEXT + 1) - 1) end
					args[i] = box.Text ~= "" and box.Text or nil
				end)
				if a.id == "announce" or a.id == "notify" then
					for k, s in a.id == "announce" and PRESETS or {} do btn(row, s, UDim2.new(0.5, -5, 0, 30), function() box.Text = s end, LILAC, { FontFace = S.CLEAN, TextSize = 14, LayoutOrder = i }) end
				end
				first = first or box
			else
				local list = Owner.choices(kind)
				local now = not t.opt and list[1] or nil
				if kind == "player" and #list > 1 and now[1] == Players.LocalPlayer.UserId and not t.opt then now = list[2] end
				args[i] = now and now[1] or nil
				local b
				local function show() b.Text = ((w or 190) < 150 and "" or label .. ":  ") .. (now and (now[2] == "me" and "YOU" or now[2]) or t.opt and (kind == "player" and "YOU" or kind == "form" and "ORIGINAL" or "ANY") or "NOBODY") .. "  ▼" end
				b = S.button({ Name = "Pick_" .. kind, Text = "", Size = O(w or 190, 38), LayoutOrder = i, FontFace = S.CLEAN, TextSize = 15, BackgroundColor3 = LILAC, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row }, function()
					local offers = table.clone(Owner.choices(kind))
					if t.opt then table.insert(offers, 1, { "", kind == "player" and "YOU" or kind == "form" and "ORIGINAL" or "ANY" }) end
					Owner.pick(label, offers, function(v, n) now = v ~= "" and { v, n } or nil args[i] = now and v or nil if row.Parent then show() end end, args[i])
				end)
				show()
			end
		end
		local go = btn(row, "GO", O(a.takes[1] and 84 or 120, 38), function()
			for i, t in a.takes do if args[i] == nil and not t.opt then return Owner.notice(false, "It still needs: " .. t[2] .. ".") end end
			Owner.drop()
			Owner.run(a.id, table.clone(args), done)
		end, Owner.RISK[a.id] and P.blood or P.green, { LayoutOrder = 99, Name = "Go_" .. a.id })
		return go, first
	end
	local function card(parent, id, wide)
		local a = List.by[id]
		local _, _, phone = Owner.size()
		local col = inside(parent, a.name, wide and 1 or 0.5, { LayoutOrder = #parent:GetChildren() })
		note(col, a.say, not wide and { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, phone and 44 or 40), TextYAlignment = Enum.TextYAlignment.Top } or nil) -- so that two side by side are as high as each other
		controls(col, a, nil, nil, a.takes[3] and (phone and 176 or 200) or a.takes[2] and (phone and 96 or 136) or phone and 190 or 230)
	end
	local function heading(parent, s) return text({ Text = s, Size = UDim2.new(1, 0, 0, 26), FontFace = S.COMIC, TextSize = 24, TextColor3 = P.void, Parent = parent }) end

	-- The rest of what an action needs, in a panel over the page
	function Owner.form(a, fixed, done)
		local args = table.clone(fixed or {})
		for i, t in a.takes do -- what has a list comes first, one list after the other; words are for last
			if args[i] ~= nil or t[1] == "text" then continue end
			local list = Owner.choices(t[1])
			if t[1] == "player" then for k = #list, 1, -1 do if list[k][1] == args[1] then table.remove(list, k) end end end
			if #list == 0 then return Owner.notice(false, "There's nobody else here to choose.") end
			return Owner.pick(a.name .. " · " .. t[2]:upper(), list, function(v)
				args[i] = v
				if a.takes[i + 1] then Owner.form(a, args, done) else Owner.run(a.id, args, done) end
			end)
		end
		if args[#a.takes] ~= nil then return Owner.run(a.id, args, done) end
		local col = column(Owner.lay(a.name, 560, a.id == "announce" and 330 or 230, Owner.RISK[a.id] and hex("FF8A98") or P.green), 12)
		note(col, a.say)
		local go, box = controls(col, a, args, done, 240)
		if box then
			box.FocusLost:Connect(function(enter) if enter and box.Text ~= "" then args[#a.takes] = box.Text Owner.drop() Owner.run(a.id, args, done) end end)
			task.defer(function() box:CaptureFocus() end)
		else Owner.focus(go) end
	end

	------------------------------------------------------------------ OVERVIEW
	local function going(parent, i, short) -- the sessions and strifes there are
		if #i.sessions == 0 and #i.strifes == 0 then note(parent, "Nobody is in a session or a strife just now.", { TextColor3 = C.dim }) end
		for _, s in i.sessions do
			local r = new("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = s.kind == "SESSION" and LILAC or hex("F6E7A8"), BorderSizePixel = 0, Parent = parent }, { S.border(P.void, 2) })
			new("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = s.kind == "SESSION" and P.dream or P.gold, BorderSizePixel = 0, Parent = r })
			text({ Text = s.floor .. "  ·  " .. s.kind .. (s.of and " " .. s.idx .. " OF " .. s.of or " · ROOM " .. s.idx), Size = UDim2.new(1, -230, 0, 24), Position = O(16, 5), FontFace = S.COMIC, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			local what = s.boss and s.boss.name .. " " .. math.ceil(s.boss.hp / math.max(s.boss.max, 1) * 100) .. "%" or s.need and s.text .. " " .. s.have .. "/" .. s.need or s.text or ""
			text({ Text = table.concat(s.who, ", ") .. "  ·  " .. what .. (s.event and "  ·  " .. s.event or "") .. (s.twist and "  ·  " .. s.twist or ""), Size = UDim2.new(1, -230, 0, 20), Position = O(16, 32), FontFace = S.CLEAN, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			local someone
			for _, p in i.players do if p.run == s.id and p.id ~= i.me.id then someone = p.id end end
			if someone then btn(r, "LOOK IN", O(94, 36), function() Owner.run("goto", { someone }) end, nil, { Position = UDim2.new(1, -206, 0, 13) }) end
			btn(r, "END", O(94, 36), function() if s.kind ~= "SESSION" and s.id == i.me.run then Owner.run("endtest") else Owner.run("endsession", { s.id }) end end, P.blood, { Position = UDim2.new(1, -104, 0, 13) })
		end
		for _, m in i.strifes do
			local r = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = hex("F3C6CC"), BorderSizePixel = 0, Parent = parent }, { S.border(P.void, 2) })
			text({ Text = "STRIFE · " .. m.name, Size = UDim2.new(0.4, -20, 1, 0), Position = O(16, 0), FontFace = S.COMIC, TextSize = 18, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			text({ Text = table.concat(m.who, " vs "), Size = UDim2.new(0.6, -12, 1, 0), Position = UDim2.fromScale(0.4, 0), FontFace = S.CLEAN, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
		end
	end
	local function goingSign(i)
		local s = {}
		for _, x in i.sessions do table.insert(s, table.concat({ x.id, x.floor, x.idx, x.text or "", x.have or 0, x.boss and math.ceil(x.boss.hp / x.boss.max * 20) or "", x.event or "", #x.who }, "|")) end
		for _, m in i.strifes do table.insert(s, m.id .. table.concat(m.who)) end
		return table.concat(s, ";")
	end
	local function troubles(f, i)
		if #i.errors == 0 then note(f, "Nothing has gone wrong on this server.", { TextColor3 = C.health }) end
		for k = #i.errors, math.max(1, #i.errors - 4), -1 do
			local e = i.errors[k]
			note(f, os.date("%H:%M", e.t) .. (e.n > 1 and "  ×" .. e.n or "") .. "  " .. e.text, { FontFace = S.FONT, TextSize = 12, TextColor3 = P.blood })
		end
	end
	function P_.overview(page)
		local pg = scroll(page)
		local _, _, phone = Owner.size()
		live(pg, function(i) return table.concat({ #i.players, #i.sessions, #i.strifes, i.up // 60, i.fps // 4, i.saving }, "|") end, function(f, i)
			local w = UDim2.new(1 / 6, -11, 0, 58)
			tile(f, "PLAYERS", #i.players .. " / " .. i.max, w, P.green)
			tile(f, "SESSIONS", tostring(#i.sessions), w)
			tile(f, "STRIFES", tostring(#i.strifes), w)
			tile(f, "SERVER UP", Owner.clock(i.up), w)
			tile(f, "FRAMES", i.fps .. (phone and "" or " A SECOND"), w, i.fps < 45 and hex("F3C6CC") or nil)
			tile(f, "SAVING", i.saving .. " OF " .. #i.players, w, i.saving < #i.players and hex("F6E7A8") or nil)
		end, function() return flow(pg, 12, { LayoutOrder = 1 }) end)
		local two = flow(pg, 16, { LayoutOrder = 2 })
		local left = inside(two, "GOING ON NOW", 0.62)
		live(left, goingSign, going)
		local right = inside(two, "YOU", 0.38)
		live(right, function(i) return table.concat({ i.me.where, tostring(i.me.test), tostring(i.me.eye), tostring(i.quiet), i.holiday or "", i.visitor or "", i.ghost or "" }, "|") end, function(f, i)
			note(f, i.me.where, { FontFace = S.COMIC, TextSize = 22 })
			local r = flow(f, 8)
			doer(r, "lobby", {}, UDim2.new(0.5, -5, 0, 38), "TO THE LOBBY")
			btn(r, "TELEPORTS", UDim2.new(0.5, -5, 0, 38), function() Owner.go("teleports") end)
			btn(r, "ANNOUNCE", UDim2.new(0.5, -5, 0, 38), function() Owner.run("announce") end)
			if i.me.test then btn(r, "END THE TEST", UDim2.new(0.5, -5, 0, 38), function() Owner.run("endtest") end, P.gold) elseif i.me.eye then doer(r, "unspectate", {}, UDim2.new(0.5, -5, 0, 38)) else btn(r, "TEST SOMETHING", UDim2.new(0.5, -5, 0, 38), function() Owner.go("events") end) end
			local function fact(k, v) note(f, k .. "  " .. v, { TextSize = 14 }) end
			fact("HOLIDAY", i.holiday or "none today")
			fact("VISITOR IN THE LANDS", i.visitor or "nobody")
			fact("GHOST IN THE BUBBLES", i.ghost or "nobody")
			fact("INTRUDERS IN SESSIONS", i.quiet and "kept out" or "allowed")
		end)
		live(inside(pg, "WHAT WENT WRONG", 1, { LayoutOrder = 3 }), function(i) local e = i.errors[#i.errors] return #i.errors .. (e and e.text .. e.n or "") end, troubles)
	end

	------------------------------------------------------------------ PLAYERS
	local picked, sought = nil, "" -- who is looked at, and what was typed
	function P_.players(page, arg)
		if arg then picked = arg end
		local _, _, phone = Owner.size()
		local wide = phone and 236 or 300
		local left = new("Frame", { Size = UDim2.new(0, wide, 1, 0), BackgroundColor3 = P.dusk, BorderSizePixel = 0, Parent = page })
		local q = Owner.field({ Name = "Search", Text = sought, PlaceholderText = "Look for a player", Size = UDim2.new(1, -24, 0, 36), Position = O(12, 12), Parent = left })
		local listing = scroll(left, { Size = UDim2.new(1, 0, 1, -56), Position = O(0, 56) })
		listing.UIListLayout.Padding = UDim.new(0, 8)
		listing.UIPadding.PaddingTop, listing.UIPadding.PaddingLeft = UDim.new(0, 6), UDim.new(0, 12)
		local card_ = scroll(page, { Size = UDim2.new(1, -wide, 1, 0), Position = O(wide, 0) })
		local rows, person
		local function show(id) picked = id beat(rows, true) beat(person, true) end
		rows = live(listing, function(i)
			local s = { sought, tostring(picked) }
			for _, p in i.players do table.insert(s, table.concat({ p.id, tostring(p.char), p.mode, math.ceil(p.hp / math.max(p.max, 1) * 10) }, "|")) end
			return table.concat(s, ";")
		end, function(f, i)
			local n = 0
			for _, p in i.players do
				if not (p.name .. " " .. p.user .. " " .. p.id):lower():find(sought:lower(), 1, true) then continue end
				n += 1
				local on = p.id == picked
				local b = S.button({ Name = "P" .. p.id, Text = "", Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = on and P.green or P.paper, Parent = f }, function() show(p.id) end)
				local c = p.char and Characters.list[p.char]
				new("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = c and hex(c.color) or C.dim, BorderSizePixel = 0, Parent = b })
				text({ Text = p.name .. (p.id == i.me.id and "  (YOU)" or ""), Size = UDim2.new(1, p.owner and -54 or -24, 0, 24), Position = O(18, 6), FontFace = S.COMIC, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
				if p.owner then Tag.star(24, { Position = UDim2.new(1, -32, 0, 4), Parent = b }) end
				text({ Text = p.loading and "STILL LOADING" or p.mode .. " · " .. (c and c.name:match("^%S+") or "?"), Size = UDim2.new(1, -24, 0, 16), Position = O(18, 30), FontFace = S.CLEAN, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
				new("Frame", { Size = UDim2.new(1, -8, 0, 4), Position = UDim2.new(0, 8, 1, -4), BackgroundColor3 = P.void, BorderSizePixel = 0, Parent = b }, { new("Frame", { Size = UDim2.fromScale(math.clamp(p.hp / math.max(p.max, 1), 0, 1), 1), BackgroundColor3 = p.hp > p.max * 0.3 and C.health or P.blood, BorderSizePixel = 0 }) })
			end
			if n == 0 then note(f, "Nobody here is called that.", { TextColor3 = P.paper }) end
		end)
		q:GetPropertyChangedSignal("Text"):Connect(function() sought = q.Text beat(rows) end)
		person = live(card_, function(i)
			local p
			for _, x in i.players do if x.id == picked then p = x end end
			return p and table.concat({ p.id, p.mode, p.where, tostring(p.char), tostring(p.test), p.hp // 5 }, "|") or "nobody" .. #i.players
		end, function(f, i)
			local p
			for _, x in i.players do if x.id == picked then p = x end end
			if not p then p = i.players[1] for _, x in i.players do if x.id ~= i.me.id then p = x break end end picked = p and p.id if not p then return end task.defer(beat, rows, true) end
			local me = p.id == i.me.id
			local c = p.char and Characters.list[p.char]
			local top = inside(f, nil, 1)
			local head = new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Parent = top })
			if p.owner then Tag.chrome({ Text = p.name, Size = UDim2.new(1, -170, 0, 34), TextSize = 32, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head }, 3) else text({ Text = p.name, Size = UDim2.new(1, -170, 0, 34), FontFace = S.COMIC, TextSize = 32, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head }) end
			text({ Text = "@" .. p.user .. (p.owner and Owners.IDS[p.id] and "  ·  SUPABURB OWNER" or ""), Size = UDim2.new(1, -170, 0, 16), Position = O(2, 34), FontFace = S.BOLD, TextSize = 13, TextColor3 = C.dim, Parent = head })
			copy(head, "USER ID", p.id, O(166, 34)).Position = UDim2.new(1, -166, 0, 0)
			local facts = flow(top, 8)
			local w = UDim2.new(0.25, -7, 0, 54)
			tile(facts, "PLAYING AS", c and c.name:match("^%S+") .. (p.form == "GT" and " · GT" or "") or "?", w)
			tile(facts, "RUNG", tostring(p.rung or "?"), w)
			tile(facts, "HEALTH", p.hp .. "/" .. p.max, w)
			tile(facts, "PING", p.ping .. " MS", w)
			note(top, p.where .. (p.test and "  ·  TESTING, NOTHING SAVED" or "") .. (not p.saving and "  ·  PROGRESS ISN'T SAVING HERE" or ""), { FontFace = S.BOLD, TextSize = 14 })
			local acts = flow(inside(f, me and "YOURSELF" or "DO SOMETHING", 1), 8)
			local bw = UDim2.new(1 / 3, -7, 0, 40)
			local function a(id, args, label) return doer(acts, id, args, bw, label) end
			if me then
				a("lobby", {}, "TO THE LOBBY") a("heal", {}, "HEAL OR REVIVE") a("unstick", {}, "RESET MY CHARACTER")
			else
				a("goto", { p.id }, "GO TO THEM") a("map", { p.id }, "GO TO THEIR MAP") a("spectate", { p.id })
				a("bring", { p.id }, "BRING HERE") a("send", { p.id }, "SEND TO…") a("lobby", { p.id }, "SEND TO THE LOBBY")
				a("heal", { p.id }, "HEAL OR REVIVE") a("unstick", { p.id }, "RESET IF STUCK") a("notify", { p.id }, "MESSAGE…")
				if not Owners.IDS[p.id] then
					btn(acts, "KICK…", bw, function() Owner.form(List.by.kick, { p.id }) end, P.blood, { Name = "Do_kick" })
					btn(acts, "KEEP OUT…", bw, function() Owner.form(List.by.keepout, { p.id }) end, P.blood, { Name = "Do_keepout" })
				end
			end
			local two = flow(f, 16)
			local l, r = inside(two, "PROGRESS", 0.5), inside(two, "GAME ATTRIBUTES", 0.5)
			note(l, "LOADING…", { Name = "W" }) note(r, "LOADING…", { Name = "W" })
			task.spawn(function()
				local d = Owner.fetch("player", p.id)
				if not d or not l.Parent then return end
				l.W:Destroy() r.W:Destroy()
				local function line(parent, k, v)
					local x = new("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Parent = parent })
					text({ Text = k, Size = UDim2.fromScale(0.5, 1), FontFace = S.BOLD, TextSize = 12, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = x })
					text({ Text = v, Size = UDim2.fromScale(0.5, 1), Position = UDim2.fromScale(0.5, 0), FontFace = S.BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = x })
				end
				for _, x in d.progress or {} do line(l, x[1], x[2]) end
				for _, x in d.attrs do line(r, x[1], x[2]) end
			end)
		end, function() return column(card_, 24) end)
	end

	------------------------------------------------------------------ TELEPORTS
	local group, seek = nil, ""
	function P_.teleports(page)
		local pg = scroll(page)
		local function where(parent, p, w, star)
			local fav = table.find(Owner.prefs.fav, p.id) ~= nil
			local b = btn(parent, "", w, function() Owner.run("visit", { p.id }) end, nil, { Name = "Go_" .. p.id })
			new("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = p.kind == "floor" and P.dream or p.group == "HIDDEN" and P.gold or P.green, BorderSizePixel = 0, Parent = b })
			text({ Text = p.name, Size = UDim2.new(1, star and -52 or -22, 1, 0), Position = O(14, 0), FontFace = S.CLEAN, TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
			if star then
				S.button({ Name = "Fav", Text = fav and "★" or "☆", Size = O(34, 34), Position = UDim2.new(1, -36, 0, 2), FontFace = S.CLEAN, TextSize = 22, BackgroundColor3 = fav and P.green or P.paper, Parent = b }, function() Owner.set("fav", p.id) end).UIStroke:Destroy()
			end
			return b
		end
		local fast = inside(pg, "QUICK", 1, { LayoutOrder = 1 })
		local row = flow(fast, 8)
		doer(row, "lobby", {}, 150, "TO THE LOBBY").BackgroundColor3 = P.green
		local ids = table.clone(Owner.prefs.fav)
		for _, id in Owner.prefs.recent do if not table.find(ids, id) and #ids < 12 and id ~= "lobby" then table.insert(ids, id) end end
		for _, id in ids do if List.place[id] then where(row, List.place[id], 236, table.find(Owner.prefs.fav, id) ~= nil) end end
		if #ids == 0 then note(row, "Your favourites and the last places you went come here. Press a star to keep a place.", { Size = UDim2.new(1, -170, 0, 38), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = C.dim }) end
		local all = inside(pg, "EVERY PLACE", 1, { LayoutOrder = 2 })
		local q = Owner.field({ Name = "Search", Text = seek, PlaceholderText = "Look for a place", Size = UDim2.new(1, 0, 0, 38), Parent = all })
		local chips = flow(all, 6)
		local shelf
		local function draw()
			if shelf then shelf:Destroy() end
			shelf = column(all, 10, { LayoutOrder = 5 })
			local rows, n = {}, 0
			for _, p in List.places do
				if group and seek == "" and p.group ~= group or not (p.name .. " " .. p.group .. " " .. p.id):lower():find(seek:lower(), 1, true) then continue end
				n += 1
				if not rows[p.group] then heading(shelf, p.group) rows[p.group] = flow(shelf, 8) end
				where(rows[p.group], p, UDim2.new(1 / 3, -7, 0, 38), true)
			end
			if n == 0 then note(shelf, "There's no place like that.", { TextColor3 = C.dim }) end
		end
		local paints = {}
		local function chip(name, g)
			local b, paint = Kit.chip({ Text = name, Size = O(10, 30), AutomaticSize = Enum.AutomaticSize.X, FontFace = S.COMIC, TextSize = 16, Parent = chips }, function() group, seek = g, "" q.Text = "" for k, f in paints do f(k == (g or 1)) end draw() end)
			S.pad(10).Parent = b
			b.UIPadding.PaddingTop, b.UIPadding.PaddingBottom = UDim.new(), UDim.new()
			paints[g or 1] = paint
			paint(group == g)
		end
		chip("ALL", nil)
		for _, g in List.groups do chip(g, g) end
		q:GetPropertyChangedSignal("Text"):Connect(function() seek = q.Text draw() end)
		draw()
		local players = inside(pg, "BETWEEN PLAYERS", 1, { LayoutOrder = 3 })
		note(players, List.by.send.say)
		controls(players, List.by.send, nil, nil, 230)
	end

	------------------------------------------------------------------ SERVER
	function P_.server(page)
		local pg = scroll(page)
		card(pg, "announce", true)
		live(inside(pg, "SESSIONS", 1, { LayoutOrder = 10 }), goingSign, going)
		local two = flow(pg, 16, { LayoutOrder = 20 })
		for _, id in { "maintenance", "saveall", "gather" } do card(two, id) end
		live(inside(two, "INTRUDERS", 0.5, { LayoutOrder = 30 }), function(i) return tostring(i.quiet) end, function(f, i)
			note(f, List.by.quiet.say .. " They are " .. (i.quiet and "kept out." or "allowed."), { Size = UDim2.new(1, 0, 0, 52), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Top })
			doer(f, "quiet", {}, 190, i.quiet and "LET THEM IN AGAIN" or "KEEP THEM OUT")
		end)
		live(inside(pg, "KEPT OUT", 1, { LayoutOrder = 30 }), function(i) local s = {} for _, k in i.kept do table.insert(s, k.id .. "|" .. k.left // 60) end return table.concat(s, ";") end, function(f, i)
			if #i.kept == 0 then note(f, "Nobody is being kept out of this server.", { TextColor3 = C.dim }) end
			for _, k in i.kept do
				local r = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = f })
				text({ Text = k.name .. " (" .. k.id .. ")  ·  " .. math.ceil(k.left / 60) .. " more minutes", Size = UDim2.new(1, -150, 1, 0), FontFace = S.CLEAN, TextSize = 16, Parent = r })
				doer(r, "letin", { k.id }, 140, nil, { Position = UDim2.new(1, -140, 0, 1) })
			end
		end)
		live(inside(pg, "THIS SERVER", 1, { LayoutOrder = 40 }), function(i) return i.job .. i.saving end, function(f, i)
			local r = flow(f, 12)
			local w = UDim2.new(0.5, -7, 0, 34)
			copy(r, "KIND", i.kind, w) copy(r, "PLACE VERSION", i.version, w) copy(r, "SERVER ID", i.job ~= "" and i.job or "none in Studio", w) copy(r, "SAVES", i.saving .. " of " .. #i.players .. " players", w)
		end)
	end

	------------------------------------------------------------------ EVENTS and TESTING
	local function tests(page, ids, wide)
		local pg = scroll(page)
		live(pg, function(i) return tostring(i.me.test) .. tostring(i.me.run) .. i.me.where end, function(f, i)
			local r = new("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = i.me.test and P.gold or P.void, BorderSizePixel = 0, Parent = f }, { S.border(P.void, 3) })
			local ink = i.me.test and P.void or P.paper
			text({ Text = i.me.test and "TEST ON: NOTHING YOU DO IS SAVED" or "NO TEST IS RUNNING", Size = UDim2.new(1, -190, 0, 28), Position = O(16, 6), FontFace = S.COMIC, TextSize = 23, TextColor3 = i.me.test and ink or P.green, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			text({ Text = i.me.test and "You're on a copy of your save. Ending the test throws the copy away. " .. i.me.where or "Anything here starts one by itself. It happens to you alone, on a copy of your save.", Size = UDim2.new(1, -190, 0, 20), Position = O(16, 34), FontFace = S.CLEAN, TextSize = 14, TextColor3 = ink, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			if i.me.test then btn(r, "END THE TEST", O(150, 40), function() Owner.run("endtest") end, P.void, { Position = UDim2.new(1, -164, 0, 11), TextColor3 = P.gold, Name = "Do_endtest" }) else doer(r, "shield", {}, 150, "SHIELD UP", { Position = UDim2.new(1, -164, 0, 11) }) end
		end, function() return column(pg, 8, { LayoutOrder = 1 }) end)
		for _, id in wide or {} do card(pg, id, true) end
		local two = flow(pg, 16, { LayoutOrder = 50 })
		for _, id in ids do card(two, id) end
	end
	function P_.events(page) tests(page, { "encounter", "boss", "nextfloor", "weaken", "season", "reward" }, { "floor" }) end
	function P_.tests(page) tests(page, { "play", "ability", "ascend", "trial", "page", "notice", "ending", "screen", "aspect", "speed", "imps", "clearfoes", "pose", "grant", "showcase", "unstick" }) end

	------------------------------------------------------------------ GAME INFO
	function P_.info(page)
		local pg = scroll(page)
		local function count(t) local n = 0 for _ in t do n += 1 end return n end
		local top = flow(pg, 12, { LayoutOrder = 1 })
		local w = UDim2.new(0.2, -11, 0, 58)
		for _, x in { { "CHARACTERS", #Characters.order }, { "GOD TIERS", #Ascents.order }, { "SESSION FLOORS", #List.floors }, { "BOSSES TO TEST", #List.choices("boss") }, { "RARE VISITORS", #List.choices("foe") },
			{ "FLOOR EVENTS", #List.choices("event") }, { "COMPANIONS", #Companions.order }, { "CARDS", count(Cards.list) }, { "SKINS", count(Skins.list) }, { "CONNECTIONS", #Bonds.order } } do tile(top, x[1], tostring(x[2]), w) end
		live(inside(pg, "WORTH COPYING", 1, { LayoutOrder = 2 }), function(i) return i.job end, function(f, i)
			note(f, "Press a number to mark all of it, then Ctrl+C.", { TextColor3 = C.dim })
			local r = flow(f, 12)
			local h = UDim2.new(0.5, -7, 0, 34)
			copy(r, "GAME (UNIVERSE)", i.universe, h) copy(r, "PLACE", i.place, h) copy(r, "PLACE VERSION", i.version, h) copy(r, "SERVER ID", i.job ~= "" and i.job or "none in Studio", h)
			for id, name in Owners.IDS do copy(r, name, id, h) end
		end)
		local c = inside(pg, "EVERY COMMAND", 1, { LayoutOrder = 3 })
		note(c, "Type them at the bottom of this window. <this> has to be there, [this] can be left out. Names work as they are written in the game; \"me\" is you. Tab finishes a word, Enter does it.", { TextColor3 = C.dim })
		for _, sec in List.sections do
			local any = false
			for _, a in List.list do
				if a.sec ~= sec.id then continue end
				if not any then any = true heading(c, sec.name) end
				local r = S.button({ Text = "", Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = P.paper, Parent = c }, function() Owner.type("/" .. a.id .. (a.takes[1] and " " or "")) end)
				text({ Text = Line.syntax(a), Size = UDim2.new(0.4, -14, 1, 0), Position = O(12, 0), FontFace = S.BOLD, TextSize = 13, TextWrapped = true, Parent = r })
				text({ Text = a.say, Size = UDim2.new(0.6, -10, 1, 0), Position = UDim2.fromScale(0.4, 0), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, Parent = r })
			end
		end
	end

	------------------------------------------------------------------ SETTINGS
	function P_.settings(page)
		local pg = scroll(page)
		local function switch(parent, name, say, on, fn)
			local r = new("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Parent = parent })
			text({ Text = name, Size = UDim2.new(1, -120, 0, 24), FontFace = S.COMIC, TextSize = 20, Parent = r })
			text({ Text = say, Size = UDim2.new(1, -120, 0, 32), Position = O(0, 24), FontFace = S.CLEAN, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = r })
			btn(r, on and "ON" or "OFF", O(100, 40), fn, on and P.green or C.page, { Position = UDim2.new(1, -104, 0, 6), TextSize = 22, Name = "Switch_" .. name })
		end
		local o = inside(pg, "YOURS", 1, { LayoutOrder = 1 })
		local p = Owner.prefs
		switch(o, "ANNOUNCE ME", "When you join a server, everybody there sees A SUPABURB OWNER HAS ENTERED. Once each time you join, never for a respawn or a change of map.", p.announce ~= false, function() Owner.set("announce", p.announce == false) end)
		switch(o, "THE STAR IN THE CORNER", "Opens this window with a click. F4 does the same, and so does holding the right stick on a controller. On a touch screen it always stays.", p.corner ~= false, function() Owner.set("corner", p.corner == false) end)
		btn(o, "SEE YOUR ARRIVAL", 220, function() Owner.run("notice", { "arrival" }) end, P.green)
		local f = inside(pg, "FAVOURITE PLACES", 1, { LayoutOrder = 2 })
		if #p.fav == 0 then note(f, "None yet. Press the star beside a place in TELEPORTS.", { TextColor3 = C.dim }) end
		local r = flow(f, 8)
		for _, id in p.fav do if List.place[id] then btn(r, List.place[id].name .. "  ×", O(240, 36), function() Owner.set("fav", id) end, nil, { FontFace = S.CLEAN, TextSize = 15 }) end end
		local w = inside(pg, "THE OWNERS", 1, { LayoutOrder = 3 })
		note(w, "Exactly two accounts, by their Roblox user ids, in src/shared/Owners.luau. Both can do everything here. The server checks it again for every single thing.")
		for id, name in Owners.IDS do copy(w, name, id, O(420, 34)) end
		live(w, function(i) return tostring(i.me.owner) end, function(fr, i) note(fr, i.me.owner and "✓ You are one of them." or "You aren't one of them: Studio lets everybody try this window. A published server wouldn't.", { FontFace = S.BOLD, TextSize = 14, TextColor3 = i.me.owner and C.health or P.blood }) end)
		local k = inside(pg, "KEYS", 1, { LayoutOrder = 4 })
		for _, x in { { "F4", "Opens and closes this window" }, { "/", "Straight to the command line, when the window is open" }, { "TAB, ENTER, UP, DOWN", "Finish a word, do it, choose another. UP on an empty line brings the last one back" }, { "ESC OR X", "Closes what is in front" }, { "CONTROLLER", "Hold the right stick to open. LB and RB change section, B goes back" } } do
			local l = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Parent = k })
			text({ Text = x[1], Size = O(200, 22), FontFace = S.BOLD, TextSize = 14, Parent = l })
			text({ Text = x[2], Size = UDim2.new(1, -210, 1, 0), Position = O(206, 0), FontFace = S.CLEAN, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, Parent = l })
		end
	end

	------------------------------------------------------------------ HISTORY
	local only = "all"
	function P_.history(page)
		local pg = scroll(page)
		local top = flow(pg, 8, { LayoutOrder = 1 })
		local e
		for _, x in { { "all", "EVERYTHING" }, { "failed", "WHAT FAILED" }, { "mine", "ONLY MINE" } } do
			btn(top, x[2], 160, function() only = x[1] Owner.go("history") end, only == x[1] and P.green or nil)
		end
		btn(top, "REFRESH", 120, function() task.spawn(Owner.fetch, "log") end)
		e = live(inside(pg, "ON THIS SERVER", 1, { LayoutOrder = 2 }), function() local l = Owner.log[#Owner.log] return only .. #Owner.log .. (l and l.t .. l.what or "") end, function(f)
			local n = 0
			for k = #Owner.log, 1, -1 do
				local l = Owner.log[k]
				if only == "failed" and l.ok or only == "mine" and l.id ~= Players.LocalPlayer.UserId then continue end
				n += 1
				if n > 80 then break end
				local r = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = l.ok and P.paper or hex("F3C6CC"), BorderSizePixel = 0, LayoutOrder = n, Parent = f })
				new("Frame", { Size = UDim2.new(0, 6, 1, -4), BackgroundColor3 = l.ok and C.health or P.blood, BorderSizePixel = 0, Parent = r })
				text({ Text = os.date("%H:%M:%S", l.t), Size = O(76, 20), Position = O(14, 2), FontFace = S.FONT, TextSize = 13, TextColor3 = C.dim, Parent = r })
				text({ Text = l.what .. (l.on and "  ·  " .. l.on or ""), Size = UDim2.new(1, -240, 0, 20), Position = O(92, 2), FontFace = S.BOLD, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				text({ Text = l.who, Size = O(140, 20), Position = UDim2.new(1, -146, 0, 2), FontFace = S.COMIC, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				text({ Text = (l.ok and "Worked. " or "Didn't. ") .. l.msg:gsub("\n", " "), Size = UDim2.new(1, -100, 0, 18), Position = O(92, 21), FontFace = S.CLEAN, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				S.rule({ Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Parent = r })
			end
			if n == 0 then note(f, "Nothing yet.", { TextColor3 = C.dim }) end
		end)
		return e
	end

	------------------------------------------------------------------ for client/Owner
	function Pages.open(id, _, page)
		table.clear(lives)
		P_[id](page, Owner.arg)
		for _, e in lives do beat(e) end
	end
	function Pages.refresh(id, body, redraw)
		if redraw and (id == "teleports" or id == "settings") then -- a favourite, a switch: the page itself is different
			local s = body:FindFirstChild("Scroll", true)
			local at = s and s.CanvasPosition
			for _, x in body:GetChildren() do x:Destroy() end
			local page = new("Frame", { Name = "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = body })
			Pages.open(id, body, page)
			s = at and page:FindFirstChild("Scroll", true)
			if s then task.defer(function() s.CanvasPosition = at end) end
			return
		end
		for _, e in lives do beat(e) end
	end
	for _, s in List.sections do assert(P_[s.id], "no page for " .. s.id) end
	return Pages
end
