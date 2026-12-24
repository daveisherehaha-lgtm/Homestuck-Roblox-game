# The films, shot by shot. from: seconds after the white blink of the take. Every length is a multiple of .4: the score is written on the same grid (score.py).
# One person in all of them, and whoever stands against them. Two cards and the title; nothing is ever written over a picture.
def S(take, start, sec, **o): return {"take": take, "from": start, "sec": sec, **o}
def black(sec): return {"black": 1, "sec": sec}
def card(text, sec, **o): return {"card": text, "sec": sec, **o}
F, G, U, W = {"land": "fire"}, {"land": "gold"}, {"land": "sun", "sat": .72, "con": 1.0}, {"land": "snow", "gam": 1.3}
FAST, BLEND = {"smooth": 0}, {"smooth": "blend"} # BLEND: where small lights drift by; made-up pictures between tear them
TRAILER = [
    card("SUPA DUPA GAMES", 3.2, px=24, track=16, mark="open"),
    S("lowas", .95, 4.8, fadein=20, mark="lowas"), S("lowas", 19.8, 3.2, fadeout=5),
    card("THE WORLD ENDS", 3.2, mark="card1"),
    S("lohac", 1.3, 3.2, fadein=10, mark="lohac", **F), S("lohac", 12.6, 2.4, **F), S("lolar", 1.7, 3.2, mark="lolar", **U), S("lofaf", 1.6, 2.4, mark="lofaf", **W), S("lofaf", 7.6, 2.4, **W),
    S("prospit3", 1.6, 5.6, fadeout=10, mark="prospit", **G, **BLEND),
    card("THE GAME DOES NOT", 3.2, mark="card2"),
    S("king3", .6, 8.0, fadein=14, mark="reveal", at=(.5, .25), **BLEND), S("king", 9.85, 4.8, mark="king"), S("king", 15.2, 2.4, mark="small"), S("king", 20.8, 3.2, fadeout=5), black(.8),
    S("fight1", 2.45, .8, mark="war", **FAST), S("fight3", 1.5, 1.2, jolt=1, **F, **FAST), S("fight1", 6.95, 1.6, jolt=1, **FAST), S("fight3", 10.25, .8, **F, **FAST), S("fight1", 4.9, .4, jolt=1, **FAST), S("fight3", 11.4, 1.2, **F, **FAST),
    S("fight1", 11.9, 1.2, jolt=1, **FAST), S("fight3", 12.7, .8, **F, **FAST), S("fight2", .7, 1.6, mark="duel", **FAST), S("fight2", 8.3, 1.2, jolt=1, **FAST), S("fight2", 2.2, .8, jolt=1, **FAST), S("fight2", 10.4, .8, jolt=1, **FAST), black(.8),
    S("king2", 10.7, 3.2, fadein=14, mark="down"), S("king2", 16.0, 2.8, mark="stand", at=(.5, .1)),
    S("rise", .55, 1.2, mark="rise", **FAST), S("king", 13.8, .8), S("rise", 2.55, 3.6, **FAST), S("soar", .7, 3.2, mark="soar", **G), S("god", .6, 2.4, mark="ascend"), S("god", 5.6, 2.8), S("god", 10.2, 1.6),
    S("god", 14.6, 1.6, mark="dive", **FAST), S("god", 17.5, 1.6, jolt=1, fadeout=3, to="white", mark="hit", **FAST), black(1.2),
    {"title": 1, "sec": 8.0, "mark": "title"}]
WORLDS = [S("v_lowas", 1.0, 3.6, fadein=16, zoom=(1.12, 1.12), at=(.5, .9), mark="open"), S("v_lohac", 1.0, 2.8, **F), S("v_lolar", 1.0, 2.8, **U), S("v_lofaf", 1.2, 2.4, zoom=(1.15, 1.15), at=(.5, 1), **W), S("v_prospit", 1.0, 4.4, mark="gold", **G, **BLEND), S("v_soar", .7, 2.8, mark="soar", **G), S("v_lowas", 11.6, 2.4, mark="face", fadeout=4), black(.8), {"title": 1, "sec": 5.6, "mark": "title"}]
KING = [S("v_king2", .6, 7.2, fadein=16, mark="open", **BLEND), S("v_king", 9.2, 4.0, mark="king"), S("v_king2", 17.0, 1.6, mark="small"),
    S("v_fight", 1.3, 1.2, mark="war", jolt=1, **FAST), S("v_fight", 8.8, 1.2, jolt=1, **FAST), S("v_fight", 5.5, .8, jolt=1, **FAST), S("v_fight", 17.4, 1.2, jolt=1, **FAST), S("v_fight", 21.0, 1.2, jolt=1, fadeout=3, **FAST), black(.8), {"title": 1, "sec": 5.6, "mark": "title"}]
GOD = [S("v_rise", .6, 2.8, fadein=16, mark="open"), S("v_rise", 3.6, 1.2, mark="rise", soft=4, **FAST), S("v_king", 12.3, .8), S("v_rise", 5.6, 3.6, **FAST), S("v_soar", 1.2, 2.8, mark="soar", **G), S("v_god", .8, 2.4), S("v_god", 5.4, 2.4), S("v_god", 9.8, 1.2), S("v_god", 12.6, 1.6, mark="dive", **FAST), S("v_god", 15.5, 1.6, jolt=1, fadeout=3, to="white", mark="hit", **FAST), black(.8), {"title": 1, "sec": 5.6, "mark": "title"}]
T = (1080, 1920)
EDITS = {"trailer": {"size": (1920, 1080), "bar": 138, "shots": TRAILER}, "worlds": {"size": T, "shots": WORLDS}, "king": {"size": T, "shots": KING}, "god": {"size": T, "shots": GOD}}
def marks(name): # when each marked shot begins, and how long the film is
    t, m = 0.0, {}
    for s in EDITS[name]["shots"]:
        if "mark" in s: m[s["mark"]] = round(t, 3)
        t += s["sec"]
    return m, round(t, 3)
if __name__ == "__main__":
    for n in EDITS: print(n, *marks(n))
