# The promo videos, shot by shot. Takes: L_ are wide, P_ upright (tools/film makes them, NEXT_CLAUDE.md says how). B is a beat at 150 to the minute.
B = .4
def s(take, start, sec, **o): return {"take": take, "from": start, "sec": sec, **o}
def black(sec): return {"take": None, "sec": sec}
def w(t, sec, text, x, y, px, style="pop", fill="FFFFFF", **o): return {"t": t, "sec": sec, "text": text, "x": x, "y": y, "px": px, "style": style, "fill": fill, **o}
def name(t, sec, text, fill, px=190, y=.70, **o): return w(t, sec, text, .5, y, px, fill=fill, ring=max(5, px // 22), **{"rot": -.05, **o})
def title(t, sec, x, y, px, every): return {"t": t, "sec": sec, "text": "", "x": x, "y": y, "px": px, "style": "title", "every": every}
EDITS = {}
# ==== 1: who are you picking
big = [("DAVE", "E00707", "P_roster2", 14.45), ("VRISKA", "005682", "P_roster", 3.45), ("GAMZEE", "2B0057", "P_roster", 8.75), ("TEREZI", "008282", "P_roster", 2.05),
    ("JADE", "4AC925", "P_roster2", 19.55), ("KARKAT", "626262", "P_roster2", 13.2), ("ROSE", "B536DA", "P_roster", 10.4), ("JOHN", "0715CD", "L_lohac", 7.0)]
quick = [("ARADIA", "A10000", "P_roster", 21.15), ("DIRK", "F2A400", "P_roster2", 7.9), ("JANE", "00D5F2", "P_roster2", 11.0), ("NEPETA", "416600", "P_roster2", 6.2),
    ("KANAYA", "008141", "P_roster2", 4.4), ("ROXY", "FF6FF2", "P_roster", 12.2), ("JAKE", "1F9400", "P_roster", 18.2), ("FEFERI", "77003C", "P_roster", 24.3)]
last = [("P_boss", 21.2, .5), ("L_rise", 11.6, .45), ("L_rise", 21.0, .52), ("P_boss", 13.9, .5)]
sh = [s("P_line", 1.5, 4 * B, speed=.62, zoom=(1.02, 1.02)), s("P_line", 6.0, 4 * B, speed=1.4, zoom=(1.02, 1.02))]; ws = [w(.0, 4 * B, "36 characters", .5, .2, 92, "cap"), w(4 * B, 4 * B, "who are you picking", .5, .2, 92, "cap")]; t = 8 * B
for i, (n, c, k, at) in enumerate(big): sh.append(s(k, at, 2 * B, punch=.12, **({"at": (.95, .75), "zoom": (1.3, 1.34)} if n == "VRISKA" else {"at": (.53, .5)}))); ws.append(name(t, 2 * B, n, c, 200, .70, rot=-.05 if i % 2 else .04)); t += 2 * B
for i, (n, c, k, at) in enumerate(quick): sh.append(s(k, at, B, punch=.10)); ws.append(name(t, B, n, c, 190, .70, rot=-.05 if i % 2 else .04)); t += B
for k, at, x in last: sh.append(s(k, at, B, punch=.12, at=(x, .5))); t += B
sh += [black(4 * B), s("P_dream", 4.0, 5 * B, zoom=(1.0, 1.04), dim=.6)]; ws += [title(t, 9 * B, .5, .26, 118, B / 2), w(t + 4 * B, 5 * B, "soon on roblox", .5, .35, 64, "cap"), w(t + 5 * B, 4 * B, "(comment your main)", .5, .392, 48, "cap")]
EDITS["pick"] = {"size": (1080, 1920), "shots": sh, "words": ws}
# ==== 2: the friends
EDITS["friends"] = {"size": (1080, 1920), "shots": [s("P_king", .4, 3.0, zoom=(1, 1.08)), s("P_king", 3.75, 2.8, zoom=(1.02, 1.02)), s("P_boss", 4.75, 1.4, zoom=(1.0, 1.12), at=(.5, .4)),
    s("P_boss", 1.1, 3.4, zoom=(1.02, 1.02)), s("P_king", 15.2, 2.6, zoom=(1.0, 1.10), at=(.45, .6)), s("P_boss", 12.9, 1.5, punch=.1), black(.8), s("P_party", 1.0, 2.0, zoom=(1.0, 1.04), dim=.6)],
    "words": [w(.15, 2.85, "final boss. one life left", .5, .19, 76, "cap"), w(3.0, 2.8, "everybody LOCK IN", .5, .19, 84, "cap"), w(7.3, 3.3, "my friends", .5, .19, 84, "cap"),
        w(10.7, 2.5, "the one person carrying", .5, .19, 76, "cap"), title(14.7, 2.8, .5, .26, 118, .1), w(15.7, 1.8, "soon on roblox", .5, .35, 64, "cap")]}
# ==== 3: the doors
sh = [s("P_dream", .1, 8 * B, zoom=(1.02, 1.02))]
for at in (2.95, 7.35, 11.75, 16.3, 20.9, 25.1): sh.append(s("P_walks", at, 2 * B, punch=.05, zoom=(1.02, 1.05)))
for k, at in (("L_walks2", 3.2), ("L_walks2", 7.4), ("L_walks2", 16.4), ("L_walks", 12.9), ("L_walks2", 20.6), ("L_w_lowas", 1.8), ("L_walks2", 25.2), ("L_walks", 17.3)): sh.append(s(k, at, B, punch=.05, at=(.5, .5)))
sh += [s("P_king", 1.0, 6 * B, zoom=(1.0, 1.06)), s("P_boss", 16.75, 9 * B, zoom=(1.0, 1.04)), s("P_boss", 12.9, 4 * B, punch=.1), s("P_boss", 8.6, 3 * B, punch=.1), black(4 * B), s("P_dream", 4.4, 4 * B, zoom=(1.0, 1.04), dim=.6)]
EDITS["doors"] = {"size": (1080, 1920), "shots": sh, "words": [w(.2, 3.0, "me and 3 friends", .5, .2, 88, "cap"), w(8 * B, 12 * B, "every door is a new planet", .5, .2, 70, "cap"),
    w(28 * B + .2, 6 * B - .2, "do NOT open the last one", .5, .2, 74, "cap"), title(50 * B, 8 * B, .5, .26, 118, B / 2), w(54 * B, 4 * B, "soon on roblox", .5, .35, 64, "cap")]}
# ==== the release
def strip(sec, *p): return {"take": [(k, at, {"at": (x, .42), "zoom": (1.0, 1.05)}) for k, at, x in p], "sec": sec, "every": B, "color": "black"}
OLD = "../../trailer-takes-2026-12-24/raw2/"
sh = [s("L_lobby", 7.75, 12 * B, zoom=(1.0, 1.03), fadein=20), s("L_dream", .1, 8 * B, zoom=(1.0, 1.04)), s("L_prospit", .75, 9 * B, zoom=(1.0, 1.03)), s("L_lobby", 1.2, 3 * B, zoom=(1.35, 1.35), at=(.5, .4))] # 32 beats: 12.8 s
sh += [s("L_walks", a, 4 * B, zoom=(1.0, 1.03), punch=.04) for a in (3.0, 7.7, 12.3, 16.9)] # 16
sh += [s(k, a, 2 * B, zoom=(1.0, 1.02), punch=.04) for k, a in (("L_walks", 22.0), ("L_walks", 26.8), ("L_walks2", 11.4), ("L_walks2", 7.0), ("L_walks2", 2.9), ("L_walks2", 16.0), ("L_walks2", 24.9), ("L_w_lowas", 1.6))] # 16: 25.6 s
sh += [s("L_solo", .4, 4 * B, punch=.08), s("L_solo", 6.7, 4 * B, punch=.08), s("L_solo", 13.0, 4 * B, punch=.08), s("L_lohac", 6.62, 4 * B, punch=.08)] # 16: 32 s
sh += [strip(4 * B, ("P_roster", 3.95, .5), ("P_roster2", 13.1, .5), ("P_roster", 8.9, .5)), strip(4 * B, ("P_roster2", 7.7, .5), ("P_roster", 12.2, .5), ("P_roster2", 10.9, .5)), strip(4 * B, ("P_roster", 2.0, .5), ("P_roster2", 4.3, .5), ("P_roster2", 6.0, .5)), strip(4 * B, ("P_roster", 21.0, .5), ("P_roster", 24.1, .5), ("P_roster", 18.1, .5))] # 38.4 s
sh += [s(OLD + k, a, n * B, punch=.05, zoom=(1.24, 1.29) if k[0] == "b" else (1.03, 1.08), at=(.5, .43)) for k, a, n in (("bosses2", .7, 2), ("bosses", 15.9, 2), ("bosses3", 6.5, 2), ("bosses3", 10.7, 2), ("typh", 9.9, 4))] # 12: 43.2 s
sh += [s("L_party", .3, 6 * B, zoom=(1.0, 1.04)), s("L_lobby", 4.6, 4 * B, zoom=(1.02, 1.02)), s("L_party", 9.2, 4 * B, zoom=(1.02, 1.02)), s("L_party", 6.0, 4 * B, zoom=(1.02, 1.06))] # 18: 50.4 s
sh += [s("L_king", .85, 6 * B, zoom=(1.0, 1.05)), s("L_king", 4.0, 6 * B, zoom=(1.0, 1.04)), s("L_king", 6.75, 7 * B, zoom=(1.02, 1.02)), s("L_king", 9.8, 3 * B, zoom=(1.0, 1.10))] # 22: 59.2 s
sh += [s("L_rise", .05, 8 * B, zoom=(1.0, 1.05)), s("L_rise", 4.1, 2 * B), s("L_rise", 8.0, 3 * B), s("L_rise", 15.3, 3 * B)] # 16: 65.6 s
sh += [s("L_king", 13.5, 2 * B, punch=.1), s("L_king", 24.5, 2 * B, punch=.1), s("L_king", 19.1, 2 * B, punch=.1), s("L_lohac", 11.2, 2 * B, punch=.1), s("L_ults", .9, 6 * B, punch=.05), s("L_ults", 8.5, 3 * B, punch=.05), s("L_ults", 13.9, 3 * B, punch=.05)] # 20: 73.6 s
sh += [s(k, a, B, punch=.1) for k, a in (("L_king", 25.4), ("L_solo", 1.6), ("L_ults", 2.8), ("L_solo", 7.6), ("L_king", 14.0), ("L_solo", 14.2), ("L_lohac", 7.2), ("L_rise", 5.6))] # 8: 76.8 s
sh += [black(4 * B), s("L_dream", 4.5, 9 * B, zoom=(1.0, 1.04), dim=.55), s("L_lobby", 5.0, 3 * B, zoom=(1.25, 1.25), at=(.5, .6)), black(B)]
who = [(64, "DAVE", "E00707"), (68, "ROSE", "B536DA"), (72, "JADE", "4AC925"), (76, "JOHN", "0715CD")]
trio = [(80, ("VRISKA", "005682"), ("KARKAT", "626262"), ("GAMZEE", "2B0057")), (84, ("DIRK", "F2A400"), ("ROXY", "FF6FF2"), ("JANE", "00D5F2")), (88, ("TEREZI", "008282"), ("KANAYA", "008141"), ("NEPETA", "416600")), (92, ("ARADIA", "A10000"), ("FEFERI", "77003C"), ("JAKE", "1F9400"))]
E0 = 192 * B
EDITS["release"] = {"size": (1920, 1080), "shots": sh, "bars": [(0, 32 * B, .11), (126 * B, 148 * B, .11)], "words":
    [w(3 * B, 8 * B, "FOUR FRIENDS", .5, .80, 74, "quiet"), w(13 * B, 6 * B, "ONE GAME THAT ENDS THE WORLD", .5, .80, 74, "quiet"), w(21 * B, 7 * B, "NOBODY READ THE INSTRUCTIONS", .5, .80, 74, "quiet")]
    + [w(b * B, 4 * B, n, x, .80, 180, fill=c, ring=8, rot=r) for (b, n, c), x, r in zip(who, (.18, .82, .18, .82), (-.06, .05, -.05, .06))]
    + [w((b + j) * B, (4 - j) * B, n, (j + .5) / 3, .86, 120, fill=c, ring=6, rot=(-.05, .03, -.03)[j]) for b, *p in trio for j, (n, c) in enumerate(p)]
    + [w(109 * B, 8 * B, "you can also just hang out", .5, .88, 62, "cap")]
    + [title(E0, 13 * B, .5, .22, 200, B / 2), w(E0 + 4 * B, 9 * B, "OUT NOW ON ROBLOX", .5, .40, 80), w(E0 + 6 * B, 7 * B, "a homestuck fan game. homestuck is by andrew hussie", .5, .93, 30, "cap")]}
# the same, for as long as the game is still private
EDITS["release-soon"] = {**EDITS["release"], "words": [{**x, "text": x["text"].replace("OUT NOW ON", "COMING SOON TO")} for x in EDITS["release"]["words"]]}
if __name__ == "__main__":
    for k, e in EDITS.items(): print(k, round(sum(x["sec"] for x in e["shots"]), 2), "s", len(e["shots"]), "shots")
