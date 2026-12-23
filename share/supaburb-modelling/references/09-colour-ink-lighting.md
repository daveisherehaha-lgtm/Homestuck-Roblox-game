# Colour, ink and Roblox lighting

## The palette

- A black shell is **0B0B0D**, not 000000. White marks are FFFFFF.
- Sample colours off the panel, don't remember them. Zoom with `zoom.ps1` and read a flat area, away from the edges of a GIF.
- Use colour only where the comic does. On the Crew that is the tie, the eyes and the buttons, so those are what you see.
- Look for the rule behind the colours (the imp's outfit follows its cap).
- Flat colour, hard edges, no gradients, no textures.

## Ink

| On | Ink |
|---|---|
| black things | leave `inkColor` out: `Sculpt` picks a grey (70, 70, 76). A black outline on black disappears |
| coloured things | `darker(colour, 0.7)` |
| Bro's skin, shirt and hair | nearly black, 0A0A0C, as the panels draw people |
| dark cloth on a pale person | 4A4A52 on 19191D |
| dark steel | 7C7C84 on 121214 |
| eyes, teeth, chalk | none |
| buildings and land | none |

Thickness on characters: 0.05 for a black shell, 0.02 to 0.035 for small things. On Bro 0.03 to 0.04 for skin, clothes and hair, 0.022 for hands and gloves, 0.007 for his shades. A button with a 0.05 line is all line.

If you want a stronger line, look first at whether the shapes underneath step apart enough. Ink follows edges. It can't make them.

## Light and planes

- **`facing = PAPER`** for a mark that should be as white in shade as in sun.
- **`facing = SHADE`** for a hole.
- **`crease`** keeps an edge sharp. Lower means more edges stay. Metal 38, hair 34, shirt 44, skin 60.
- **`soft`** evens out the light. 0.05 to 0.25. The first Bro was softened so far that his folds and planes, all of them modelled, were ironed flat again. If you can't see the folds you made, turn it down before you add more.
- Material: SmoothPlastic. For matte cloth `mat = Enum.Material.Rubber`: smooth plastic's highlight makes dark trousers look wet.
- **Never paint light or shadow.** The second Midnight Crew had the comic's rim light on it as white triangles, and looked like shiny plastic with torn edges.

## The colours you write are not the colours you see

Roblox's exposure, light and grading change what you write. For large painted scenery that matters so much that there is a chart, measured in Studio.

```lua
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
```

Use:
- `Paint.lit(c)` for anything under the light. **Give it the colour you want to see; it returns the colour to write.**
- `Paint.glowing(c)` for Neon.

What that means in practice:
- Each pair in the chart is { the value you want to see, the value to write }.
- **Lit surfaces come out darker than written,** so write them lighter: to see 104, write 128; to see 175, write 192; to see 207 or more, write 255.
- **Neon does two things.** Darks have to be written lighter (to see 41, write 64), and brights much darker (to see 252, write 160). Above 175 everything is white and blooms. A desert once painted as plain neon whited out the screen, and window greens glowed like lamps.
- White lines on Neon have to be a mid grey, or the bloom eats the line. That is why the effects' white is 7E7E82.

The charts were measured under one light (the look used for the trolls' hives). Under another light they are a good start and not the truth. `Alternia.register` and `Alternia.paint` apply them already. Applying them twice makes everything muddy.

Characters don't use the charts. Their colours are written as they are, and judged where they will be seen.

**Judge a colour where it will be seen.** The Exiles stand in the lobby, which is bright and warm. Their colours are written 0.8 times down for it, and they look too dark on the grey test stage. That is correct. The Felt's colours were pulled apart from each other, because greens that differ on paper came out the same.

## Glass and transparency

- `Glass` renders dark, sometimes black, against these skies. For something clear, use SmoothPlastic with Transparency.
- See-through meshes don't sort well behind one another. Use one layer, not three.

## Effects

From the house rules at the top of `src/client/Ink.luau`, for anything a character throws, swings or bleeds light from:
- a **shape**, not a glow: something you could draw with a pen;
- it comes off the character, from the hand or the blade;
- drawn frames, held for two, not a smooth fade;
- gone within half a second;
- his own: nobody else has that shape;
- its cost has a limit.

## Checking

Look at every new model in three lights: the grey stage, a dark Land, a bright Land. What to look for:
- black on black: is the outline still there against a night sky?
- white on white: does the shirt have an edge against a pale floor?
- does anything glare as you walk round it?
