--[[ The game's light and film grade don't show a colour as it is written (darks sink, neon burns). These charts correct for it: { shows as, written as },
read off paint chips in Studio under Arena's look for the hives. lit: for a part the light falls on. glowing: for a neon one. ]]
local Paint = {}
Paint.GLOWING = { { 0, 0 }, { 4, 28 }, { 16, 48 }, { 41, 64 }, { 84, 80 }, { 134, 96 }, { 181, 112 }, { 215, 128 }, { 252, 160 }, { 255, 175 } }
Paint.LIT = { { 0, 0 }, { 5, 16 }, { 11, 32 }, { 21, 48 }, { 36, 64 }, { 51, 80 }, { 68, 96 }, { 86, 112 }, { 104, 128 }, { 142, 160 }, { 175, 192 }, { 191, 224 }, { 207, 255 }, { 255, 255 } }
function Paint.mixed(c, chart)
	local function one(x)
		x *= 255
		for i = 2, #chart do
			local a, b = chart[i - 1], chart[i]
			if x <= b[1] then return (a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1])) / 255 end
		end
		return 1
	end
	return Color3.new(one(c.R), one(c.G), one(c.B))
end
function Paint.lit(c) return Paint.mixed(c, Paint.LIT) end
function Paint.glowing(c) return Paint.mixed(c, Paint.GLOWING) end
return Paint
