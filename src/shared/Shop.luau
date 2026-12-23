--[[ What is sold for Robux. The owner decided on 23 December 2026 to sell, and says they have permission for Homestuck. Each thing goes on sale by itself once its `pass`
has a number; while every `pass` is empty, no player sees any of this.

Read before filling one in (looked up on 24 December 2026, the pages are in HANDOFF.md):
- Roblox's rules say that using somebody else's characters needs their permission, and that passes based on them need a licence for sales as well. Nothing here is
  Homestuck's: no character, outfit, sign, name or line of it is behind a pass. What is here is plain patterns and plain movements.
- The passes change no fight and save nobody time. Grist does save time: the owner asked for it on 23 December 2026. It is the same grist that foes drop, it can't buy a
  God Tier or anything that has to be earned first, and strifes between players ignore upgrades.
- Nothing is left to chance, and since grist can be bought, nothing that grist pays for may be: Roblox has rules of its own for that.
- Emotes, skins, badges, titles and backgrounds that are earned in the game stay earned: they are never sold as well.

To put one on sale: make a pass on the Creator Hub (Monetization, Passes) for the experience it is played in, set its price there, copy its ID into `pass`, publish. server/Shop asks Roblox who owns it every time somebody joins;
that is never saved, so a refund or a trial running out needs nothing doing. ]]

local K = {}

K.items = {
	{ id = "patron", name = "PATRON", pass = 2129224143, color = "F2C84B", glyph = "★", say = "A gold plate for your name and a gold background for your card. Mostly it's a thank you." },
	{ id = "moves", name = "SIX MORE EMOTES", pass = 2129989879, color = "4AC925", glyph = "♪", say = "Star jumps, push-ups, a salute, a shrug, a twirl, and sitting down for a bit." },
	{ id = "backs", name = "FOUR CARD BACKGROUNDS", pass = 2129037889, color = "35BDF2", glyph = "◆", say = "Polka dots, chequers, a racing stripe and a skyline, for the card people see." },
	{ id = "slots", name = "NINE MORE OUTFIT SLOTS", pass = 2132864341, color = "D65CB0", glyph = "■", say = "Everybody keeps three outfits in the wardrobe. This makes it twelve." },
}
-- Grist, which can be bought again and again: a developer product each (Monetization, Developer Products), its ID in `product`. The amounts are here, the prices at Roblox.
K.packs = {
	{ id = "handful", name = "A HANDFUL", grist = 1000, product = 3750965932, gems = 1 },
	{ id = "sack", name = "A SACK", grist = 3000, product = 3750966161, gems = 3 },
	{ id = "barrow", name = "A WHEELBARROW", grist = 8000, product = 3750966290, gems = 5 },
	{ id = "hoard", name = "A HOARD", grist = 20000, product = 3750966420, gems = 8 },
}
-- Donations: products as well. They give nothing but a thank you that everybody here sees, and they count on the board in the lobby.
K.gifts = {
	{ id = "gift10", robux = 10, product = 3750966721 },
	{ id = "gift50", robux = 50, product = 3750966868 },
	{ id = "gift100", robux = 100, product = 3750967021 },
	{ id = "gift500", robux = 500, product = 3750967162 },
	{ id = "gift1000", robux = 1000, product = 3750967331 },
}
function K.packOf(product) -- the pack or the donation a product stands for
	if product == nil then return nil end
	for _, list in { K.packs, K.gifts } do for _, d in list do if d.product == product then return d end end end
	return nil
end
function K.giving() for _, d in K.gifts do if d.product then return true end end return false end
function K.packing() for _, d in K.packs do if d.product then return true end end return false end
K.item = {}
for _, d in K.items do K.item[d.id] = d end
K.SLOTS, K.MORE = 3, 12

function K.owns(p, id) return p ~= nil and p.Own ~= nil and p.Own[id] == true end
function K.selling(id) if id then return K.item[id].pass ~= nil end for _, d in K.items do if d.pass then return true end end return false end
function K.slots(p) return K.owns(p, "slots") and K.MORE or K.SLOTS end

do -- self-check
	assert(not K.owns({}, "patron") and K.slots({}) == 3 and K.slots({ Own = { slots = true } }) == 12, "nobody has what they haven't got")
	for i, d in K.packs do assert(d.grist > 0 and (i == 1 or d.grist > K.packs[i - 1].grist) and (d.product == nil or K.packOf(d.product) == d), "one product, one pack: " .. d.id) end
	for i, d in K.gifts do assert(d.robux > 0 and not d.grist and (d.product == nil or K.packOf(d.product) == d), "one product, one donation: " .. d.id) end
	assert(K.packOf(nil) == nil, "no product is no pack")
	for _, d in K.items do assert(d.pass == nil or type(d.pass) == "number" and d.pass > 0, "a pass is a number: " .. d.id) end
end

return K
