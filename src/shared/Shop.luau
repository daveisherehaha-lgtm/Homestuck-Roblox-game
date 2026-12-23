--[[ What could be sold for Robux one day. NOTHING IS ON SALE: every `pass` below is empty, and while it is, no player sees any of this.

Read before filling one in (looked up on 24 December 2026, the pages are in HANDOFF.md):
- Homestuck isn't ours. Roblox's rules say that using somebody else's characters needs their permission, paid or not, and that passes based on them need a licence for
  sales as well. So nothing here is Homestuck's: no character, outfit, sign, name or line of it is ever behind a pass. What is here is plain patterns and plain movements.
- Selling anything at all inside a fan game still draws attention to it. Whether to, is the owners' decision and nobody else's.
- Nothing here changes a fight, saves anybody time, or is left to chance. It stays that way (PLAN.md, phase 10).
- Emotes, skins, badges, titles and backgrounds that are earned in the game stay earned: they are never sold as well.

To put one on sale: make a pass on the Creator Hub (Monetization, Passes), copy its ID into `pass`, publish. server/Shop asks Roblox who owns it every time somebody joins;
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
