--[[ What an owner types, understood: "boss jack noir", "goto me", "announce Hello". The words are those of shared/OwnerActions, so the line knows exactly the
actions there are and what each takes; it isn't a language and runs nothing by itself.
	Line.read(text, choices)   returns { act, args, need, rest, err }: need is the number of the thing it still waits for, rest what was typed of it
	Line.offer(text, choices)  what could come next: { { text to put in the line, what it is, say, ready } ... }, the best first
choices(kind) gives { value, name, other words }... as things stand now (client/Owner). ]]

local List = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("OwnerActions"))
local Line = {}

local function low(s) return (tostring(s):lower():gsub("[^%w%s]", ""):gsub("%s+", " "):gsub("^ ", "")) end
local function words(c) return { low(c[1]), low(c[2]), c[3] and low(c[3]) or nil } end

function Line.read(text, choices)
	local id, rest = text:gsub("^%s*/?", ""):match("^(%S+)%s*(.*)$")
	local a = id and List.by[id:lower()]
	if not a then return { err = id and "There's no command called " .. id .. "." or nil } end
	local out = { act = a, args = {}, rest = rest }
	for i, t in a.takes do
		if rest == "" then
			if not t.opt then out.need = i end
			out.at = i
			return out
		end
		if t[1] == "text" then out.args[i], rest = rest, "" out.rest = "" continue end
		local best, len = nil, 0 -- the longest of its names that the line goes on with
		local r = low(rest) .. " "
		for _, c in choices(t[1]) do
			for _, w in words(c) do if w ~= "" and #w > len and r:sub(1, #w + 1) == w .. " " then best, len = c, #w end end
		end
		if not best then
			if t.opt and a.takes[i + 1] then out.args[i] = false continue end -- perhaps it is the next one's
			out.need, out.at, out.rest = i, i, rest
			local any = false
			for _, c in choices(t[1]) do for _, w in words(c) do any = any or w:find(low(rest), 1, true) ~= nil end end
			if not any then out.err = "No " .. List.kinds[t[1]][1] .. " like \"" .. rest .. "\"." end
			return out
		end
		out.args[i] = best[1]
		local n, k = 0, 0 -- as much of what was typed as the name was long, whatever stood between its letters
		while n < len and k < #rest do k += 1 n = #low(rest:sub(1, k)) end
		while rest:sub(k + 1, k + 1):match("[^%w%s]") do k += 1 end
		rest = rest:sub(k + 1):gsub("^%s+", "")
		out.rest = rest
	end
	if rest ~= "" then out.err = "Too much: \"" .. rest .. "\" doesn't belong to it." end
	return out
end

function Line.syntax(a)
	local s = "/" .. a.id
	for _, t in a.takes do s ..= t.opt and " [" .. t[2] .. "]" or " <" .. t[2] .. ">" end
	return s
end

function Line.offer(text, choices, most)
	local out = {}
	local function add(...) if #out < (most or 7) then table.insert(out, { ... }) end end
	local r = Line.read(text, choices)
	if r.act then
		local t = r.at and r.act.takes[r.at]
		if not t then return { { text, r.act.name, r.act.say, true } } end
		local head = "/" .. r.act.id
		local typed = text:gsub("^%s*/?%S+%s*", "")
		head ..= " " .. typed:sub(1, #typed - #r.rest)
		if t.opt and r.rest == "" then add(text, r.act.name, r.act.say, true) end
		local q = low(r.rest)
		for pass = 1, 2 do -- those that begin with it before those that only have it in them
			for _, c in t[1] ~= "text" and choices(t[1]) or {} do
				local at
				for _, w in words(c) do local f = w:find(q, 1, true) if f then at = math.min(at or 99, f) end end
				if at and (at == 1) == (pass == 1) then
					local full = head .. c[2]
					add(full .. (r.act.takes[r.at + 1] and " " or ""), c[2], c[3] or List.kinds[t[1]][1], r.act.takes[r.at + 1] == nil or r.act.takes[r.at + 1].opt == true)
				end
			end
		end
		if t[1] == "text" then add(text, r.act.name, "Type the " .. t[2] .. ", then Enter", false) end
		return out
	end
	local q = low(text:gsub("^%s*/", ""))
	for pass = 1, 3 do -- a command that begins with it, one that is called it, one that is about it
		for _, a in List.list do
			local hit = pass == 1 and a.id:sub(1, #q) == q or pass == 2 and low(a.name):find(q, 1, true) ~= nil or pass == 3 and #q > 2 and low(a.say):find(q, 1, true) ~= nil
			local had = false
			for _, o in out do had = had or o[5] == a end
			if hit and not had then add("/" .. a.id .. (a.takes[1] and " " or ""), a.name, Line.syntax(a), a.takes[1] == nil or a.takes[1].opt == true, a) end
		end
	end
	if #q > 1 and text:sub(1, 1) ~= "/" then -- anything else with that name
		for _, p in List.places do if low(p.name):find(q, 1, true) then add("/visit " .. p.name, p.name, "Teleport · " .. p.group:lower(), true) end end
		for _, c in choices("player") do if low(c[2]):find(q, 1, true) or c[3] and low(c[3]):find(q, 1, true) then add("/goto " .. c[2], c[2], "Go to them", true) end end
		for _, k in { "boss", "foe", "who", "event" } do
			local id = ({ boss = "boss", foe = "encounter", who = "play", event = nil })[k]
			for _, c in id and choices(k) or {} do if low(c[2]):find(q, 1, true) then add("/" .. id .. " " .. c[2], List.by[id].name .. ": " .. c[2], List.by[id].say, true) end end
		end
	end
	return out
end

do -- self-check
	local function ch(k) return k == "player" and { { 7, "Dave", "helladave" }, { 8, "Dave Two", "dt" } } or List.choices(k) or {} end
	local r = Line.read("/boss jack noir", ch)
	assert(r.act.id == "boss" and r.args[1] == "jacknoir" and not r.need and not r.err, "a boss by name")
	r = Line.read("send dave two dave", ch) assert(r.args[1] == 8 and r.args[2] == 7, "the longer name first")
	r = Line.read("notify helladave hello, you!", ch) assert(r.args[1] == 7 and r.args[2] == "hello, you!", "words are left alone")
	r = Line.read("floor lowas", ch) assert(r.args[1] == "lowas" and not r.need, "what may be left out may be left out")
	r = Line.read("floor lowas " .. List.choices("twist")[1][2], ch) assert(r.args[2] == false and r.args[3] == List.choices("twist")[1][1], "and skipped")
	assert(Line.read("boss nobody", ch).err and Line.read("nope", ch).err and Line.read("boss", ch).need == 1 and Line.read("heal dave zzz", ch).err, "what is wrong is said")
	assert(Line.offer("/bo", ch)[1][1] == "/boss " and Line.offer("/boss jack", ch)[1][1] == "/boss Jack Noir" and Line.offer("prospit", ch)[1] ~= nil, "offers")
end

return Line
