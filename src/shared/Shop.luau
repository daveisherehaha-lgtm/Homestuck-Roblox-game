--[[ What is sold for Robux. The owner decided on 23 December 2026 to sell, and says they have permission for Homestuck. Each thing goes on sale by itself once its `pass`
has a number; while every `pass` is empty, no player sees any of this.

Read before filling one in (looked up on 24 December 2026, the pages are in HANDOFF.md):
- Roblox's rules say that using somebody else's characters needs their permission, and that passes based on them need a licence for sales as well. Nothing here is
  Homestuck's: no character, outfit, sign, name or line of it is behind a pass. What is here is plain patterns and plain movements.
- Nothing here changes a fight, saves anybody time, or is left to chance. It stays that way (PLAN.md, phase 10).
- Emotes, skins, badges, titles and backgrounds that are earned in the game stay earned: they are never sold as well.

To put one on sale: make a pass on the Creator Hub (Monetization, Passes) for the experience it is played in, set its price there, copy its ID into `pass`, publish. server/Shop asks Roblox who owns it every time somebody joins;
that is never saved, so a refund or a trial running out needs nothing doing. ]]

local K = {}

K.items = {
	{ id = "patron", name = "PATRON", pass = nil, color = "F2C84B", glyph = "★", say = "A gold plate for your name and a gold background for your card. Mostly it's a thank you." },
	{ id = "moves", name = "SIX MORE EMOTES", pass = nil, color = "4AC925", glyph = "♪", say = "Star jumps, push-ups, a salute, a shrug, a twirl, and sitting down for a bit." },
	{ id = "backs", name = "FOUR CARD BACKGROUNDS", pass = nil, color = "35BDF2", glyph = "◆", say = "Polka dots, chequers, a racing stripe and a skyline, for the card people see." },
	{ id = "slots", name = "NINE MORE OUTFIT SLOTS", pass = nil, color = "D65CB0", glyph = "■", say = "Everybody keeps three outfits in the wardrobe. This makes it twelve." },
}
K.item = {}
for _, d in K.items do K.item[d.id] = d end
K.SLOTS, K.MORE = 3, 12

function K.owns(p, id) return p ~= nil and p.Own ~= nil and p.Own[id] == true end
function K.selling(id) if id then return K.item[id].pass ~= nil end for _, d in K.items do if d.pass then return true end end return false end
function K.slots(p) return K.owns(p, "slots") and K.MORE or K.SLOTS end

do -- self-check
	assert(not K.owns({}, "patron") and K.slots({}) == 3 and K.slots({ Own = { slots = true } }) == 12, "nobody has what they haven't got")
	for _, d in K.items do assert(d.pass == nil or type(d.pass) == "number" and d.pass > 0, "a pass is a number: " .. d.id) end
end

return K
