# Putting stickers in

Everything round the stickers is built: collecting them, the window, the four to hand, holding one up in a session, sticking them on a profile, saving.
**There are no stickers yet.** `K.LIST` in `src/shared/Stickers.luau` is empty, and the game says "awaiting artwork" until the first one is in. The artists draw them. Nobody else fills the gap: no placeholder, no generated picture, no borrowed panel.

## What an artist hands over
- A PNG, square, 512 by 512, with a see-through background.
- The drawing goes nearly to the edge (leave about 16 px). It is shown as small as 62 px, so thick lines and one clear idea.
- A white cut-out edge, if they want one, is part of the drawing. The game adds none.
- In the game it stands on a white card with a coloured burst behind it, and bare on a profile.
- Roblox checks every picture. No real people, brands, blood, cigarettes, alcohol or swearing.
- Its name and a line about it (under 60 letters).

## Putting one in
1. Upload the PNG to the **group** Supa Dupa Games as an *Image* (create.roblox.com, or the Asset Manager in Studio). Anybody else's upload would not show in the group's game.
2. Take the number of the **image**, not of the decal.
3. Keep the PNG in the repo, in `sticker_assets/<id>.png`.
4. Add one line to `K.LIST` in `src/shared/Stickers.luau`:

```lua
{ id = "ohno", name = "OH NO", image = 1234567890, set = "faces", rare = "common", text = "When it all goes wrong.", from = { stat = "wins", n = 5, say = "Win 5 sessions." } },
```
(The number is an example. Never write one that isn't a real upload.)

5. Build, look at it in the window, over a head and on a profile.

`id` never changes afterwards: saves keep it. The order in the list is the order in the window. A mistake in a line stops the game in Studio with a sentence that says what is wrong with it.

## How somebody gets one (`from`)
| Write | They get it when |
|---|---|
| `start = true` | at once, everybody |
| `stat = "wins", n = 5` | a number reaches `n` (`wins`, `kills`, `crits`, `depth`, `rooms`, `pvpwins`, any name `Progress.stat` knows) |
| `badge = "strife"` | they have that badge (`Social.BADGES`) |
| `mastery = "rose", level = 10` | that level of her mastery; `mastery = "any"` for anybody's |
| `boss = "blackking", times = 1` | they have beaten that foe so often |
| `floor = "lowas", times = 1` | they have cleared that floor so often |
| `room = 10` | they have cleared that room of PvBots |
| `god = "john"` | they have reached God Tier as John |
| `memory`, `secret`, `quest` | something found in the Dream Bubbles, one of the secrets, somebody's errand done |
| *(no `from`)* | only when it is given: `Stickers.give(player, id)` in `server/Stickers` |

Two in one `from` have to be true together. `say` puts it in better words. `hidden = true` keeps it out of the window until they have it. `over = "<key>"` is for a holiday's own (`Social.holidayKey()` gives the key): once the holiday is over nobody new gets it, and nobody loses it.

`rare` is `common`, `uncommon`, `rare` or `mythic`: a colour and a word, nothing more. `set` is one of `K.SETS`; a set with nothing in it isn't shown, and a new one is one line there.

## The rules it keeps
- A sticker does nothing in a fight and cannot be bought.
- The server decides whether it is theirs, whether it is to hand and whether they have waited: 3 seconds, 8 while a boss is up or in a strife, and smaller there.
- Only players within 220 studs are told. Anybody can turn other people's off in the settings.

## Trying it without art
`tools/solo.ps1` and part 14 of the two-player tests put blank grey cards in (`tools/StickersTest.luau`). They say TEST and NO ART on them, and no real build ever has them: `shared/Stickers` only reads that file in Studio, and `build.ps1` doesn't know it.
