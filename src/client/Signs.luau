-- The ancestors' signs on this side (shared/Ancestors has the strokes): draw(parent, id, size in pixels, line width, colour) puts one in the middle of a frame.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local An = require(Shared.Ancestors)
local S = require(script.Parent.Style)

local Signs = {}
function Signs.draw(parent, id, size, wide, color)
	local f = S.new("Frame", { Name = "Sign", Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = parent })
	for _, stroke in An.signs[An.list[id].sign] do
		for i = 1, #stroke - 1 do
			local a, b = Vector2.new(stroke[i][1], -stroke[i][2]) * size / 2, Vector2.new(stroke[i + 1][1], -stroke[i + 1][2]) * size / 2
			local mid, d = (a + b) / 2, b - a
			S.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, mid.X, 0.5, mid.Y), Size = UDim2.fromOffset(d.Magnitude + wide * 0.8, wide), Rotation = math.deg(math.atan2(d.Y, d.X)),
				BackgroundColor3 = S.hex(color or An.list[id].color), BorderSizePixel = 0, Parent = f })
		end
	end
	return f
end
return Signs
