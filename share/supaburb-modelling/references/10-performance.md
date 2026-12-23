# Performance: budgets and limits

## Hard limits

| Limit | Value | What happens |
|---|---|---|
| triangles in one mesh | 20,000 | it won't build. Split it into two groups on one joint |
| unfinished meshes a client can hold | about 7 | the eighth is refused. `Carve` queues at 4 |
| place setting | "Allow Mesh / Image APIs" on | off, nothing sculpts and the plain bodies show |

## Characters

**The ceiling is what Jack Noir costs: 68,998 triangles, ink included.** Count all the meshes, body and ink.

Where others came out:

| | Triangles |
|---|---|
| Clover | 33,000 |
| Crowbar | 40,440 |
| Fin | 45,024 |
| Squarewave | 48,912 |
| Stitch | 52,584 |
| Yaldabaoth (about 100 studs tall) | 55,400 |
| Cans | 64,692 |
| Snowman | 66,560 |
| Black King | 67,680 |
| Bro | 68,792 |
| the Condesce | 69,330 |
| Lord English | 69,970 |

Don't aim for the ceiling. Itchy costs 32,308 and Doc Scratch about 26,000, and nobody misses anything. An enemy that comes in crowds should be far below.

**Where triangles get wasted:**
- ink on things too small to have a line (it doubles them);
- 20-sided fingers: 8 to 10 is enough;
- blobs with n = 16 for buttons;
- `plate` on small pieces: it costs about 60 for each corner;
- smooth tubes of 40 steps where nothing bends.

**Where they are worth it:** the outline of the head and hat against the sky, big curves on the body, striped things (mesh columns = clean edges).

## Draw calls

Each group is two parts: body and ink. So:
- **Merge everything that moves together into one group.** This was the largest win here. An ogre went from 91 parts to 22, an imp from 46 to 24, and a room with 12 imps and 4 ogres went from 33 to 60 frames a second.
- Copies share a mesh. Always make them with `U.new` or `Moons.put`, never by building again.
- Five looks of one kind are five sets of meshes. Six imps are fine because imps are everywhere.

A fight was measured at about 360,000 triangles and 174 draw calls, fine on a PC. Treat that as the ceiling: new work must not push it up.

## Building takes time

The first build of a character takes 2 to 4.5 seconds, spread over frames. So:
- build **before** the fight, in the background. `Creatures.luau` does this for enemies, one at a time, and moves a kind that is already on screen to the front;
- never build in answer to something the player has just done;
- show the plain body until the mesh is ready;
- if the player leaves, stop building.

## Maps

Triangles and draw calls as measured from the landing:

| Place | Triangles | Calls |
|---|---|---|
| Caves and Silence | 48,000 | 137 |
| Jade's | 59,000 | 78 |
| Roxy's | 85,000 | 134 |
| Dave's roof | 88,000 | 145 |
| Light and Rain | 105,000 | |
| Dream Bubble | 111,000 | 118 |
| Krypton | 112,000 | 81 |
| Jane's | 128,000 | 139 |
| Jake's | 170,000 | 78 |

- Aim for about 100,000 from the landing. Then **walk the floor and look again**. Light and Rain is 105,000 at the landing and 400,000 to 530,000 on the way through, which is over budget and still a fault.
- No ink and no cast shadows on scenery.
- Build a piece once and clone it. `Moons.put` does.
- `Moons.luau` dresses pieces within 700 studs. `Far.luau` hides whole places that are too far off to see.
- Rubble, tufts and pebbles are better as one sculpted heap, cloned, than as dozens of loose Parts (a judgement, not something measured here).

## Counting

Before building, count the shapes. `groups` is what your `parts` function returns. (Written for this guide from the source's own fields; not run.)

```lua
local n = 0
for _, g in groups do
	for _, s in g.shapes do -- s is { shape, opts }
		n += #s[1].T * ((s[2] or {}).ink == 0 and 1 or 2)
	end
end
print(n, "triangles with ink")
```

For a whole view, use Studio's own render statistics with the camera where a player's would be. Look once with the thing there and once without.
