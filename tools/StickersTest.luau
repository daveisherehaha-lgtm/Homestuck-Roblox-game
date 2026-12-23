-- Blank cards for trying the sticker systems in the test copies (tools/solo.ps1, the two-player tests). They are not stickers, they have no pictures and
-- they are drawn as grey squares that say so. Never put into src/: the real list is shared/Stickers, and it belongs to the artists.
return {
	{ id = "testa", name = "BLANK A", image = 0, set = "faces", rare = "common", text = "A blank card. Everybody has it.", from = { start = true } },
	{ id = "testb", name = "BLANK B", image = 0, set = "faces", rare = "uncommon", text = "A blank card for beating somebody.", from = { stat = "kills", n = 3, say = "Beat 3 underlings." } },
	{ id = "testc", name = "BLANK C", image = 0, set = "things", rare = "rare", text = "A blank card for a mastery.", from = { mastery = "rose", level = 2 } },
	{ id = "testd", name = "BLANK D", image = 0, set = "events", rare = "mythic", text = "A blank card that is only ever given." },
	{ id = "teste", name = "BLANK E", image = 0, set = "things", rare = "common", text = "A blank card nobody hears of first.", hidden = true, from = { boss = "blackking" } },
	{ id = "testf", name = "BLANK F", image = 0, set = "events", rare = "rare", text = "A blank card from a holiday that is over.", over = "none2020", from = { start = true } },
}
