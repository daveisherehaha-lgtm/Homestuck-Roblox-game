# Finding panels, looking in Studio, comparing

## 1. Panels

The project keeps its comic tools in `tools/comic/`. If your copy has them, use those. If not, copy this skill's `scripts/comic/` to `tools/comic/` in the repo: they expect to be two folders below its root and keep their index in `references/comic/`. They need Git Bash (for `bash`, `perl` and `curl`).

```bash
bash tools/comic/panels.sh                                  # once: gets the index
perl tools/comic/find.pl '(?i)diamonds droog' 25            # pages whose text has the words
perl tools/comic/pages.pl 1905 1910                         # what those pages say
bash tools/comic/panels.sh references/droog 1905 1972       # download the panels of these pages
```

- Page numbers are those in homestuck.com's addresses.
- `[S]` pages are Flash and have no panel.
- If the index of pages comes out empty, the site was rebuilt. A comment in `panels.sh` says what to look for.
- The headers in the source name panels by file (`act2_00494`, `02766`), and those are the best place to start for anybody already made.
- **Panels and the index are the comic's.** They stay in `references/`, out of git, out of the game and out of this skill. Don't put its text in code or messages.

## 2. A sheet

From PowerShell, in the repo's root. `scripts/` is this skill's own folder.

```powershell
& ".claude\skills\supaburb-modelling\scripts\sheet.ps1" "references\droog" "references\droog-sheet.png" 4 450
```

Folder, output, columns, width of a cell. It tiles every picture in the folder with its name above it, in order of name (so call them `1_...`, `2_...`). Give full paths if a relative one fails: .NET doesn't always start in the folder PowerShell is in.

Then look at the sheet with the Read tool.

## 3. Zoom and measure

```powershell
& ".claude\skills\supaburb-modelling\scripts\zoom.ps1" "C:\full\path\panel.gif" 210 40 120 200 5 "C:\full\path\zoom.png"
```

Panel, x, y, width, height, scale, output. Hard pixels, so you can count: `(pixels in the zoom) / scale + x or y` is the place in the panel.

What to write down for a character: y of crown, chin (or bottom of the head), shoulder, belt, hem, sole; x of both edges of each mass. Then turn them into shares of the height and multiply by the height in studs.

## 4. Build and open

```powershell
& ".\tools\solo.ps1" myTest      # builds a muted throwaway copy and opens it in Studio
& ".\tools\solo.ps1" -Close      # closes the one it opened, never another
```

If your copy has no `solo.ps1`: `& ".\build.ps1" -Out "$env:TEMP\test.rbxlx"`, open that, and mute Studio yourself.

- Never build over a place somebody has open, and don't close a Studio you didn't open.
- **Mute every test.** People are using the computer.
- Never edit scripts in Studio. Change `src/`, build again.

## 5. The stage

With the Roblox Studio MCP connected, check that you have the right Studio (`list_roblox_studios`), then run this in the Edit datamodel:

```lua
local U = require(game.StarterPlayer.StarterPlayerScripts.Client.Underlings)
local stage = Instance.new("Model") stage.Name = "Stage" stage.Parent = workspace
local function P(size, cf, col)
	local p = Instance.new("Part") p.Anchored = true p.Size = size p.CFrame = cf
	p.Color = Color3.fromHex(col) p.Material = Enum.Material.SmoothPlastic p.Parent = stage
end
P(Vector3.new(80, 1, 40), CFrame.new(0, 999.5, 0), "E8E8EC") -- floor
P(Vector3.new(80, 40, 1), CFrame.new(0, 1020, 12), "C8C8CC") -- wall behind
game.Lighting.ClockTime = 14
for _, k in { { "jacknoir", 13 }, { "imp", 7.5 }, { "NEW_A", 3 }, { "NEW_B", -2 } } do
	local m = U.new(k[1], 1)
	m.Name = k[1] m:PivotTo(CFrame.new(k[2], 1000, 0)) m.Parent = stage
	task.wait()
end
```

Put your kinds in for `NEW_A` and `NEW_B`. `U.new(kind, variant)` takes the look's number.

Models face -Z. The camera stands at -Z and looks to +Z, so the model's right hand is on the left of the picture.

`screen_capture` takes a `camera_position` and a `look_at_position`. For a ten-stud character at x = 3:

| View | Camera | Looks at |
|---|---|---|
| line-up, game distance | `[1, 1005.5, -10]` | `[1, 1004.3, 0]` |
| front | `[3, 1005.5, -16]` | `[3, 1005, 0]` |
| three-quarter | `[-8, 1006.5, -12]` | `[3, 1005, 0]` |
| side | `[-13, 1005.5, 0]` | `[3, 1005, 0]` |
| face | `[3, 1008.6, -5]` | `[3, 1008.4, 0]` |
| from above, as the game's camera sees it | `[3, 1014, -18]` | `[3, 1004, 0]` |

For the back, the wall is in the way: turn the model instead, `m:PivotTo(CFrame.new(3, 1000, 0) * CFrame.Angles(0, math.pi, 0))`. For the side, move the others out of the line. The first row is from the project's own routine; the rest are starting points to adjust.

## 6. The comparison sheet

Save the shots next to the panels in one folder, `1_panel_full`, `2_front`, `3_panel_face`, `4_face` and so on, so that each pair lies side by side, and run `sheet.ps1`. Then go through `13-checklist.md` with the picture in front of you.

A quick silhouette test: put a `Highlight` in the model with `FillColor` black and `FillTransparency` 0, in front of the light wall. (Not tried while writing this guide.)

## 7. Moving

On the stage, in Edit mode, the idle runs already. For the rest:

```lua
U.attack(m, 0.8)      -- 0.8 s of wind-up
U.hurt(m)
U.die(m)
```

Take shots at the wind-up's end, at the strike, in the middle of a step and after the death. The bad frames are there.

## 8. In the game

Start Play. From a script or the keyboard: in the menu wait about 4 seconds, Return, 5 seconds, Return, 3 seconds. In a session `[` skips to the boss, and again brings it down to 5%; `]` gives grist and rung 12. F4 in the lobby is the admin panel, where people like Bro have a showcase. These work in Studio only.

Collect errors while you test:

```lua
game:GetService("LogService").MessageOut:Connect(function(text, kind)
	if kind == Enum.MessageType.MessageError then warn("SEEN: " .. text) end
end)
```

Scripts run through the MCP get their own fresh copy of each module. So the state of the running game isn't in them: drive the game through its remotes and keys.

What to see for a new enemy: it stands on the floor at the right size; the plain body is hidden; walk, attack, hurt, death; the wind-up you see matches when the damage comes; it reads on a dark and a bright Land; no errors.

For a map: the landing, a full turn, all four edges, the way to the landmark, one floor fought to the end.

## 9. Show and write down

Show the owner the sheet, say what you think is still weakest, and wait for an answer before the next pair. In `HANDOFF.md`: what is new, triangle count, what was checked in Studio and how, what was not.
