--[[ One visual language for the whole game: the main menu's. Comic panels on paper (heavy void outlines, square corners),
dark computer panels on void, lime for the thing that is selected or ready, comic lettering for names and numbers and
monospace for everything the Sburb system says. The title bar's colour says which in-comic program a window is.
Rules: no rounded corners, no gradients, no soft shadows. Character colours are their canon text colours.
Spacing is a 4px grid. Type scale: display 30 / title 20 / heading 15 / body 13 / caption 11. ]]
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local S = {}

local function hex(c) return typeof(c) == "Color3" and c or Color3.fromHex(c) end
S.hex = hex

S.C = {
	ink = hex("090910"), paper = hex("EDEBF0"), page = hex("C9C4D8"), frame = hex("453E66"), dim = hex("5E5878"),
	white = hex("FFFFFF"),
	sburb = hex("A6FF45"), -- SBURB client chrome (session, settings, profile)
	pester = hex("E7C94B"), -- Pesterchum chumroll (characters)
	sylladex = hex("40DDE2"), -- captchalogue cards (companions, inventory)
	grist = hex("1E6FB0"), health = hex("2E9E3A"), danger = hex("BD2438"), gold = hex("E7C94B"),
}
local C = S.C
-- The menu world's palette (main menu, opening, database). Each colour has one job:
S.P = {
	void = hex("090910"), -- backgrounds
	paper = hex("EDEBF0"), -- comic panels and text on void
	green = hex("A6FF45"), -- the Sburb system speaking; the selected thing
	blood = hex("BD2438"), -- warnings and danger
	dream = hex("8D7CEB"), -- dreams, God Tier, distance
	cyan = hex("40DDE2"), -- glitches and corrupted data
	gold = hex("E7C94B"), -- rewards, prices, Prospit
	dusk = hex("29253D"), -- panel bodies on void
}
-- Three voices: the machine (FONT / BOLD / HEAVY, monospaced), the comic (COMIC), the interface (CLEAN). PIXEL is for tiny labels.
S.COMIC = Font.new("rbxasset://fonts/families/Bangers.json")
S.CLEAN = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
S.PIXEL = Font.new("rbxasset://fonts/families/PressStart2P.json")
S.FONT = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium)
S.BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
S.HEAVY = S.COMIC -- names, numbers and headings are lettered, not typed
S.SIZE = { display = 30, title = 20, heading = 15, body = 13, caption = 11 }

local click = Instance.new("Sound")
click.SoundId, click.Volume, click.SoundGroup, click.Parent = "rbxassetid://12221967", 0.35, require(script.Parent.Audio).group, SoundService -- Roblox library "button.wav"

function S.new(class, props, children)
	local o = Instance.new(class)
	for k, v in props do
		if k ~= "Parent" then o[k] = v end
	end
	for _, c in children or {} do c.Parent = o end
	if props.Parent then o.Parent = props.Parent end
	return o
end
local new = S.new

function S.tween(o, t, p, style)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end

function S.border(color, thick) -- the ink outline every surface shares
	return new("UIStroke", { Color = color or C.ink, Thickness = thick or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
end

function S.pad(px) return new("UIPadding", { PaddingLeft = UDim.new(0, px), PaddingRight = UDim.new(0, px), PaddingTop = UDim.new(0, px), PaddingBottom = UDim.new(0, px) }) end

function S.text(props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.FontFace = props.FontFace or S.FONT
	props.TextColor3 = props.TextColor3 or C.ink
	props.TextSize = props.TextSize or S.SIZE.body
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	props.BorderSizePixel = 0
	return new("TextLabel", props)
end

-- kind: "command" (lime block, "==> " prefix, the one primary action), "plain" (paper with ink border), "tab"
function S.button(props, onClick, kind)
	kind = kind or "plain"
	local label = props.Text or ""
	props.Text = kind == "command" and ("==> " .. label) or label
	props.FontFace = props.FontFace or S.BOLD
	props.TextSize = props.TextSize or S.SIZE.body
	props.AutoButtonColor = false
	props.BorderSizePixel = 0
	local base = props.BackgroundColor3 or (kind == "command" and S.P.green or C.paper)
	local fg = props.TextColor3 or C.ink
	props.BackgroundColor3, props.TextColor3 = base, fg
	if kind == "command" then props.FontFace, props.TextSize = S.COMIC, math.max(props.TextSize, 20) end
	local b = new("TextButton", props, { S.border(C.ink, kind == "command" and 3 or 2) })
	local accent = kind == "command" and C.paper or S.P.green
	b.MouseEnter:Connect(function() if b.Active then S.tween(b, 0.12, { BackgroundColor3 = b:GetAttribute("Hover") and hex(b:GetAttribute("Hover")) or accent }) end end)
	b.MouseLeave:Connect(function() S.tween(b, 0.18, { BackgroundColor3 = b:GetAttribute("Base") and hex(b:GetAttribute("Base")) or base }) end)
	b.Activated:Connect(function()
		if not b.Active then return end
		click.PlaybackSpeed = 0.94 + math.random() * 0.12
		SoundService:PlayLocalSound(click)
		b.BackgroundColor3 = b:GetAttribute("Base") and hex(b:GetAttribute("Base")) or base -- the click may hide the button before the pointer leaves it
		onClick(b)
	end)
	return b
end
function S.setCommand(b, label) b.Text = "==> " .. label end
function S.enable(b, on) -- a command that cannot be used right now goes grey
	b.Active = on
	b.BackgroundColor3 = on and S.P.green or C.page
	b:SetAttribute("Base", (on and S.P.green or C.page):ToHex())
end

-- A program window: title bar in the program's colour, paper body. Returns window, body.
function S.window(props, title, barColor, onClose)
	props.BackgroundColor3 = C.paper
	props.BorderSizePixel = 0
	local w = new("Frame", props, { S.border(C.ink, 5) })
	local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = barColor or C.sburb, BorderSizePixel = 0, Parent = w })
	new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = bar })
	S.text({ Text = title, Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(10, 0), FontFace = S.COMIC, TextSize = 20,
		TextColor3 = S.onColor(barColor or C.sburb), Parent = bar })
	for i = 0, 11 do -- a strip of board along the title
		new("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.new(1, -134 + i * 8, 0, 5 + i % 2 * 8), BackgroundColor3 = C.ink, BorderSizePixel = 0, Parent = bar })
	end
	if onClose then
		local x = S.button({ Name = "Close", Text = "X", Size = UDim2.fromOffset(20, 18), Position = UDim2.new(1, -24, 0, 4), TextSize = 12 }, onClose)
		x.Parent = bar
	end
	local body = new("Frame", { Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Parent = w })
	return w, body
end

function S.rule(props) -- 2px ink divider
	props.BackgroundColor3 = props.BackgroundColor3 or C.ink
	props.BorderSizePixel = 0
	props.Size = props.Size or UDim2.new(1, 0, 0, 2)
	return new("Frame", props)
end

-- Readable text on top of a canon colour (some text colours are very dark, some very light).
function S.onColor(c)
	c = hex(c)
	return (0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B) > 0.45 and C.ink or C.white -- perceived brightness
end
assert(S.onColor("0715CD") == C.white and S.onColor("F2A400") == C.ink and S.onColor("EDEBF0") == C.ink, "onColor contrast")

return S
