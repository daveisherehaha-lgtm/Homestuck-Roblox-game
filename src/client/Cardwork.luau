--[[ What a card's background and its badges look like, wherever they are drawn: the card (client/Trollian) and the profile (client/Profile). ]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared.Social)
local Marks = require(Shared.Marks)
local Stick = require(Shared.Stickers)
local S = require(script.Parent.Style)

local new, text, hex = S.new, S.text, S.hex
local CENTER = Enum.TextXAlignment.Center
local U2, O = UDim2.new, UDim2.fromOffset
local Cardwork = {}

local PATTERN = { -- drawn in flat pieces, in the darker of its two colours
	plain = function(f, col) new("Frame", { Size = U2(1, 0, 0, 14), Position = U2(0, 0, 1, -14), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end,
	checks = function(f, col) for x = 0, 21 do for y = 0, 1 do if (x + y) % 2 == 0 then new("Frame", { Size = O(20, 20), Position = O(x * 20, 104 + y * 20), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end end end,
	dots = function(f, col) for i = 0, 34 do local s = 4 + (i * 7) % 4 * 3 new("Frame", { Size = O(s, s), Position = O((i * 137) % 420, (i * 59) % 136), Rotation = 45, BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end,
	slashes = function(f, col) for i = 0, 8 do new("Frame", { Size = O(18, 260), Position = O(150 + i * 38, -60), Rotation = 24, BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end,
	bars = function(f, col) for i = 0, 10 do new("Frame", { Size = U2(0, 14, 0, 30 + (i * 53) % 90), Position = U2(0, 8 + i * 40, 1, 0), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }) end end,
}
PATTERN.sign = function(f, col, b) -- somebody's sign, all over (shared/Mastery, shared/Marks)
	for i = 0, 13 do
		local r = i // 7
		Marks.draw(new("Frame", { Size = O(44, 44), Position = O(i % 7 * 66 - r * 33 + 4, r * 70 + 14), Rotation = -14, BackgroundTransparency = 1, Parent = f }), b.mastery, 0.11, col)
	end
end
function Cardwork.token(parent, id, size, at, z) -- a badge: its sign on a square stood on its corner
	local b = K.badge[id]
	local col = hex(b.color)
	local f = new("Frame", { Name = "Token", Size = O(size, size), Position = at, BackgroundTransparency = 1, ZIndex = z, Parent = parent })
	new("Frame", { Size = UDim2.fromScale(0.72, 0.72), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z, Parent = f }, { S.border() })
	text({ Text = b.glyph, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, FontFace = S.BOLD, TextSize = size * 0.5, TextColor3 = S.onColor(col), ZIndex = (z or 1) + 1, Parent = f })
	return f
end
function Cardwork.pattern(f, back) PATTERN[back.pattern](f, hex(back.dark), back) end -- drawn for a frame of 424 by 144
function Cardwork.page(f, back, w, h) -- for a whole page: a sign is drawn large, the rest are repeated down it
	if back.pattern == "sign" then
		for i = 0, 14 do
			local r = i // 3
			Marks.draw(new("Frame", { Size = O(96, 96), Position = O((i % 3) * 164 - 24 + r % 2 * 40, r * 112 - 20), Rotation = -14, BackgroundTransparency = 1, Parent = f }), back.mastery, 0.1, hex(back.dark))
		end
		return
	end
	for i = 0, math.ceil(h / 144) do Cardwork.pattern(new("Frame", { Size = O(w, 144), Position = O(0, i * 144 - 72), BackgroundTransparency = 1, ClipsDescendants = true, Parent = f }), back) end
end

function Cardwork.sticker(parent, id, props) -- the artists' picture and nothing round it. One with no picture yet (the test copies have some) says so in plain words
	local d = Stick.list[id]
	props.Name, props.BackgroundTransparency, props.BorderSizePixel, props.Parent = "Sticker", 1, 0, parent
	if d.image > 0 then
		props.Image, props.ScaleType = "rbxassetid://" .. d.image, Enum.ScaleType.Fit
		return new("ImageLabel", props)
	end
	props.BackgroundTransparency, props.BackgroundColor3 = 0, Color3.fromRGB(190, 190, 196)
	local f = new("Frame", props, { S.border(Color3.fromRGB(90, 90, 98), 1) })
	new("TextLabel", { Text = "TEST\n" .. d.name .. "\nNO ART", Size = UDim2.fromScale(0.9, 0.8), Position = UDim2.fromScale(0.05, 0.1), BackgroundTransparency = 1, TextScaled = true, FontFace = S.BOLD, TextColor3 = Color3.fromRGB(70, 70, 78), ZIndex = props.ZIndex or 1, Parent = f })
	return f
end

return Cardwork
