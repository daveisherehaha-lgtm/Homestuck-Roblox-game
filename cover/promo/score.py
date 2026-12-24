# The music of the films, on the game's own eight notes, for an orchestra that synth.py plays. Nothing sampled, nobody else's tune.
# python -I score.py trailer|worlds|king|god out.wav          The marks come from edits.py, so a hit in the music is always the cut in the picture.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, edits, synth as Y
from synth import *
B = .8 # a slow beat; the war goes at twice the pace on the same grid
# ---- a few more players
def low(t, d, s=-24, v=.3, a=1.2, r=1.2, hi=320): # basses, held
    for k, o in ((0, 1), (12, .5), (7, .25)): x = saws(s + k, d, hi); put(t, x * swell(len(x), a, r), v * o, (-.3, .3, 0)[k % 3], .45)
def strings(t, d, notes, v=.10, a=.6, r=.8, hi=2300): # the whole section, leaning into the note
    for i, s in enumerate(notes): x = saws(s, d, hi, (-13, -6, -1, 5, 12)); n = len(x); put(t, x * swell(n, a, r) * (.75 + .25 * np.sin(np.linspace(0, np.pi, n))), v, (-.75, -.35, .1, .45, .8)[i % 5], .6)
def solo(t, s, d, v=.2, hi=2600): # one horn, far away
    x = T(d); f = hz(s) * (1 + .004 * np.sin(2 * np.pi * 4.6 * x) * np.clip(x / 1.2, 0, 1)); p = 2 * np.pi * np.cumsum(f) / SR; y = sum(np.sin(p * m) * a for m, a in ((1, 1), (2, .6), (3, .42), (4, .2), (5, .12), (6, .06))); put(t, filt(np.tanh(1.1 * y), 80, hi) * swell(len(x), .14, min(.7, d * .4)), v, -.15, .75)
def wind(t, d, v=.05, lo=250, hi=900): x = filt(noise(d), lo, hi); g = .55 + .45 * np.sin(np.linspace(0, d * .9, len(x)) + 1); put(t, x * g * swell(len(x), 1.2, 1.2), v, -.3, .4); put(t, filt(noise(d), lo, hi)[:len(x)] * (1.1 - g) * swell(len(x), 1.2, 1.2), v, .4, .4)
def drums(t, bars, v=1.0, b=B / 2, roll=False): # taikos, in fours at the quick pace: big ones on the beat, small ones between
    pat = (1, 0, .35, .5, .85, 0, .45, .6, .95, .3, 0, .5, .85, .4, .55, .7)
    for k in range(bars):
        for i, a in enumerate(pat):
            if a: taiko(t + (k * 16 + i) * b / 4, a * v, 58 if a > .8 else 84, (0, -.4, .4, .2)[i % 4])
        if roll and k == bars - 1: [taiko(t + (k * 16 + 8 + i) * b / 4, (.5 + .08 * i) * v, 92) for i in range(8)]
def bows(t, d, ch, v=.16, b=B / 8, top=0): # short bows that never rest
    seq = [ch[0] + 12, ch[1] + 12, ch[2] + 12, ch[1] + 12, ch[3] + 12, ch[2] + 12, ch[1] + 12, ch[2] + 12]
    for i in range(int(round(d / b))): a = 1.25 if i % 4 == 0 else .8; spic(t + i * b, seq[i % 8] + top, v * a, .2, 3600, .45 * (-1) ** i); spic(t + i * b, seq[i % 8] - 12, v * .8 * a, .2, 1700, -.2) if i % 2 == 0 else None
def hymn(t, notes, step, v=1.0): # the theme, with everybody
    for i, s in enumerate(notes):
        d = step * 1.08; brass(t + i * step, s, d, .26 * v, 3000, -.2); brass(t + i * step, s - 12, d, .28 * v, 1500, .25); choir(t + i * step, d * 1.1, [s, s + 7, s + 12], .10 * v, .05, .25); strings(t + i * step, d * 1.1, [s + 12, s + 19], .06 * v, .05, .3, 4200)
def end(t, d): # the title: one blow, then what is left ringing, and four notes over it
    suck(t, 1.0, .8); boom(t, 1.3, 27); braam(t, -24, 3.6, .55); crash(t, .8); choir(t, min(d, 5), [0, 7, 12, 15, 19], .10, .02, 3.6); low(t, d, -24, .30, .05, 3.0); strings(t, d, [-12, 0, 7, 12], .07, .05, 3.2, 1500)
    for i, s in enumerate((12, 15, 14, 19)): o = t + 1.6 + i * .8; piano(o, s, .30, .8); piano(o, s - 12, .16, .8)
def trailer():
    m, L = edits.marks("trailer"); start(L)
    low(0, 4.6, -24, .22, 2.0, 1.0); wind(0, 36, .045); piano(1.0, -12, .22, .9); piano(1.0, 0, .16, .9)
    t = m["lowas"] # alone in the first world: the theme, a note at a time
    strings(t, 5.2, [-24, -12, -5, 0], .06, 2.0, 1.2, 900); strings(t + 4.8, 3.6, [-16, -4, 0, 3], .07, .8, 1.0, 1100)
    for i, s in enumerate(THEME): piano(t + .4 + i * .8, s + 12, .30, .8, -.2 + .05 * i); piano(t + .4 + i * .8, s, .12, .8) if i % 2 == 0 else None
    t = m["card1"]; boom(t, .55, 30); low(t, 3.6, -28, .28, .1, 1.5); [piano(t + 1.6 + i * .8, s, .22, .9) for i, s in enumerate((7, 3))]
    t = m["lohac"]; ch = ((CM, 5.6, 0), (AB, 3.2, 1), (FM, 4.8, 4)) # the worlds: strings, and a clock under them
    for c, d, k in ch:
        boom(t, .35, 34); strings(t, d + .6, c + [c[3] + 12], .085, .35, .8, 1900); low(t, d + .4, c[0] - 12, .20, .2, .6); choir(t, d + .4, [x + 12 for x in c[1:]], .035, .8, .8)
        for i in range(int(d / .4)): piano(t + i * .4, MEL[k][i % 8] + 12, .17 + .02 * (i % 2 == 0), .7, .3 * (-1) ** i); tick(t + i * .4, .28)
        t += d
    t = m["prospit"]; hymn(t, [3, 7, 10], 1.6, .62); strings(t, 5.6, [-21, -9, 3, 7, 15], .12, .5, .8, 3200); choir(t, 5.6, [3, 7, 10, 15], .10, 1.2, .8); low(t, 5.6, -33, .3, .3, .6); boom(t, .7, 32); [bell(t + i * .4, s + 12, .10, .4 * (-1) ** i) for i, s in enumerate((3, 7, 10, 15, 14, 12, 10, 7, 3, 7, 10, 15))]; [taiko(t + 4 + i * .2, .25 + .08 * i) for i in range(8)]
    t = m["card2"]; boom(t, 1.0, 28); low(t, 3.4, -31, .4, .03, 1.2); [piano(t + .8 + i * .8, s - 12, .26, .9) for i, s in enumerate((8, 7))]
    t = m["reveal"]; low(t, 8.4, -36, .5, 2.0, .6, 240); wind(t, 19, .05, 120, 500); [heart(t + i * 1.6, .8) for i in range(5)] # somebody is behind you
    choir(t + 2.4, 5.8, [-12, -5, 0, 1], .075, 2.4, .5); strings(t + 4, 4.4, [12, 13], .035, 3.2, .3, 4500); solo(t + 1.6, -12, 1.6, .16); solo(t + 3.2, -9, 1.6, .16); solo(t + 4.8, -13, 2.8, .18)
    t = m["king"]
    for i, s in enumerate((-24, -23, -28)): braam(t + i * 1.6, s, 2.0, .55 + .1 * i); boom(t + i * 1.6, .8, 29); taiko(t + i * 1.6 + 1.2, .5); taiko(t + i * 1.6 + 1.4, .7)
    choir(t, 4.8, [-12, -5, 0, 1], .10, .3, .3)
    t = m["small"]; braam(t, -24, 2.6, .8); boom(t, 1); bows(t, 5.6, [-12, -5, 0, 3], .10); riser(t, t + 5.6, 1.0); choir(t + 2.4, 3.2, [-12, 0, 1, 7], .12, 1.6, .05); [taiko(t + 2.4 + i * .2, .3 + .05 * i) for i in range(16)]
    t = m["war"]; boom(t, 1.2); crash(t); drums(t, 4, 1.0); braam(t, -24, 1.4, .4)
    for i, (c, k) in enumerate(((CM, 0), (AB, 1), (FM, 4), (G, 5))): o = t + i * 1.6; bows(o, 1.6, c, .17); low(o, 1.7, c[0] - 12, .4, .02, .2); [brass(o + j * .4, s - 12, .36, .27, 2600) for j, s in enumerate(MEL[k][1::2])]; choir(o, 1.6, [x + 12 for x in c[1:]], .06, .03, .2); boom(o, .6)
    a = t; [(slam(a + d, .6), whoosh(a + d, .3, .6)) for d in (.8, 2.0, 3.6, 4.4, 4.8, 6.0, 7.2)] # the cuts
    t = m["duel"]; crash(t); boom(t, 1.1); drums(t, 3, 1.15, roll=True)
    for i, (s, d) in enumerate(((-24, 1.6), (-23, 1.2), (-21, .8), (-17, .8))): o = t + (0, 1.6, 2.8, 3.6)[i]; braam(o, s, d + .3, .7); boom(o, .8); slam(o, .8); bows(o, d, [s + 12, s + 19, s + 24, s + 25], .18, top=0); choir(o, d, [s + 24, s + 31, s + 36], .10, .02, .1)
    t = m["down"]; x = T(4.6); put(t - .8, np.sin(2 * np.pi * 3150 * x) * np.exp(-x / 1.1), .018, 0, .5); boom(t - .8, 1.3, 25) # the blow, and the ringing after it
    [heart(t + .2 + i * 1.25, .95 - .06 * i) for i in range(5)]; low(t, 6.0, -36, .3, .5, .8, 200); strings(t, 6.2, [-12, 0], .035, 1.5, .5, 700)
    for i, s in enumerate((0, 3, 7, 10, 12)): piano(t + .8 + i * .8, s + 12, .24 + .02 * i, .9)
    t = m["stand"]; strings(t, 2.9, [-12, 0, 3, 7, 12], .10, 2.6, .05, 2600); choir(t + .6, 2.2, [0, 7, 12], .08, 2.0, .05); riser(t, m["rise"], .9)
    t = m["rise"]; W = t + 3.1 # the light, and at W the white
    boom(t, 1.0); drums(t, 2, .7); bows(t, 3.2, CM, .16, B / 8); strings(t, 3.3, [-12, 0, 7, 12, 15], .12, .4, .05, 4200); choir(t, 3.3, [0, 7, 12, 15], .12, 1.6, .05); low(t, 3.3, -24, .4, .05, .1); [solo(t + i * .8, s, .8, .2) for i, s in enumerate((0, 3, 7, 10))]; riser(t + .6, W, 1.3); [taiko(t + 1.6 + i * .1, .3 + .05 * i, 80) for i in range(16)]
    boom(W, 1.5, 27); crash(W, 1.3); braam(W, -24, 2.4, .45); hymn(W, [12], 2.3, 1.1); choir(W, 2.4, [0, 7, 12, 19, 24], .14, .02, .6)
    t = m["soar"]; k = 0 # the theme at full height, all the way to the dive
    N8 = [(0, 1.6), (3, 1.6), (7, 1.6), (10, 1.6), (12, 1.6), (15, 2.0)]
    for i, (s, d) in enumerate(N8):
        c = (CM, CM, EB, EB, AB, G)[i]; hymn(t, [s], d, 1.05); bows(t, d, c, .15); low(t, d + .1, c[0] - 12, .42, .02, .2); boom(t, .7 if i % 2 == 0 else .35); drums(t, 1, .95); crash(t, .7) if i % 2 == 0 else None; t += d
    t = m["dive"]; crash(t); riser(t - .4, m["hit"], 1.3); brass(t, 14, .8, .4); brass(t + .8, 19, .8, .45); choir(t, 1.6, [7, 14, 19, 23], .15, .02, .05); [taiko(t + i * .1, .5 + .04 * i, 76) for i in range(16)]; whoosh(t + 1.0, 1.2, 1.4)
    t = m["hit"]; boom(t, 1.6, 26); braam(t, -29, 1.8, .9); slam(t, 1.2); crash(t, 1.2); choir(t, 1.6, [-5, 7, 11, 14, 19], .15, .01, .05); [slam(t + .4 * i, .7) for i in (1, 2, 3)]; [taiko(t + .4 * i, 1.1) for i in range(4)]
    end(m["title"], 7.6)
    e = lambda k: m[k]
    return [(0, e("lowas"), -27), (e("lowas"), e("card1"), -21), (e("card1"), e("lohac"), -23), (e("lohac"), e("prospit"), -18), (e("prospit"), e("card2"), -14.5), (e("card2"), e("reveal"), -20), (e("reveal"), e("king"), -20), (e("king"), e("small"), -14), (e("small"), e("war") - .8, -14), (e("war") - .8, e("war"), -30), (e("war"), e("duel"), -11.5), (e("duel"), e("down") - .8, -10.5), (e("down") - .8, e("stand"), -21), (e("stand"), e("rise"), -18), (e("rise"), W, -13), (W, e("soar"), -11.5), (e("soar"), e("dive"), -11), (e("dive"), e("hit"), -10.5), (e("hit"), e("hit") + 1.6, -10), (e("hit") + 1.6, e("title"), -34), (e("title"), L, -15.5)], [(e("war") - .75, e("war"), .03), (e("title") - 1.15, e("title"), .03)]
def worlds():
    m, L = edits.marks("worlds"); start(L); t = 0; wind(0, 19, .045); low(0, 4, -24, .2, 2, .8)
    for i, s in enumerate(THEME[:8]): piano(.4 + i * .4, s + 12, .28, .8, -.2 + .05 * i)
    t = 0
    for c, d, k in ((CM, 3.6, 0), (AB, 2.8, 1), (FM, 2.8, 4), (BB, 2.4, 3)):
        boom(t, .4, 34) if t else None; strings(t, d + .6, c + [c[3] + 12], .08 if t else .05, .4 if t else 2.0, .8, 1900); low(t, d + .4, c[0] - 12, .2, .2 if t else 2.0, .6); choir(t, d + .4, [x + 12 for x in c[1:]], .04, .8, .6) if t else None
        if t: [piano(t + i * .4, MEL[k][i % 8] + 12, .19, .7, .3 * (-1) ** i) for i in range(int(round(d / .4)))]; [tick(t + i * .4, .25) for i in range(int(round(d / .4)))]
        t += d
    [taiko(m["gold"] - 1.6 + i * .2, .2 + .08 * i) for i in range(8)]; riser(m["gold"] - 2.4, m["gold"], .7)
    t = m["gold"]; boom(t, 1); crash(t, .6); hymn(t, [3, 7, 10], 1.47, .8); strings(t, 4.4, [-21, -9, 3, 7, 15], .12, .1, .6, 3200); low(t, 4.4, -33, .35, .05, .5); [bell(t + i * .4, s + 12, .09, .4 * (-1) ** i) for i, s in enumerate((3, 7, 10, 15, 14, 12, 10, 7, 3, 7, 10))]
    t = m["soar"]; boom(t, 1); crash(t, .8); hymn(t, [12, 15], 1.4, 1); bows(t, 2.8, AB, .15); drums(t, 1, .9); drums(t + 1.6, 1, .8); low(t, 2.8, -28, .4, .02, .3)
    t = m["face"]; hymn(t, [14], 2.3, .9); strings(t, 2.4, [-17, -5, 7, 11, 14], .12, .05, .05, 3000); riser(t, t + 2.4, 1); [taiko(t + .8 + i * .2, .4 + .07 * i) for i in range(8)]; low(t, 2.4, -29, .4, .02, .1)
    end(m["title"], 5.4); g, s, f, z = m["gold"], m["soar"], m["face"], m["title"]
    return [(0, 3.6, -21), (3.6, g, -17.5), (g, s, -13.5), (s, f, -11.5), (f, z - .8, -12.5), (z - .8, z, -34), (z, L, -15.5)], [(z - .75, z, .03)]
def king():
    m, L = edits.marks("king"); start(L); low(0, 7.6, -36, .5, 2.0, .5, 240); wind(0, 13, .05, 120, 500); [heart(.4 + i * 1.6, .85) for i in range(4)]
    [piano(.8 + i * .8, s, .24, .9) for i, s in enumerate((12, 15, 14, 7))]; choir(2.6, 4.8, [-12, -5, 0, 1], .08, 2.4, .3); strings(3.6, 3.8, [12, 13], .035, 3, .1, 4500); solo(4.4, -13, 2.8, .18); suck(m["king"], 1.2, .8)
    t = m["king"]
    for i, s in enumerate((-24, -23, -28)): d = (0, 1.6, 2.8)[i]; braam(t + d, s, 1.9, .65 + .1 * i); boom(t + d, .9, 29); taiko(t + d + 1.0, .6); taiko(t + d + 1.2, .8)
    choir(t, 4, [-12, -5, 0, 1], .10, .3, .3)
    t = m["small"]; braam(t, -24, 1.7, .7); boom(t, 1); bows(t, 1.6, [-12, -5, 0, 3], .14); riser(t - 1, t + 1.6, 1.1); [taiko(t + i * .1, .3 + .05 * i) for i in range(16)]
    t = m["war"]; crash(t); drums(t, 4, 1.15)
    for d0, s, d, k in ((0, -24, 1.2, 0), (1.2, -23, 1.2, 1), (2.4, -21, .8, 0), (3.2, -17, 1.2, 4), (4.4, -16, 1.2, 5)): o = t + d0; braam(o, s, d + .3, .6); boom(o, .9); slam(o, .8); bows(o, d, [s + 12, s + 19, s + 24, s + 27], .17); choir(o, d, [s + 24, s + 31, s + 36], .10, .02, .1); [brass(o + j * .4, s + 24 + q, .36, .25, 2800) for j, q in enumerate((0, 3, 7)[:int(round(d / .4))])]
    end(m["title"], 5.4); k, w, z = m["king"], m["war"], m["title"]
    return [(0, k, -20), (k, w, -13), (w, z - .8, -10.5), (z - .8, z, -34), (z, L, -15.5)], [(z - .75, z, .03)]
def god():
    m, L = edits.marks("god"); start(L); low(0, 3.2, -36, .4, 1.0, .4, 240); [heart(.3 + i * 1.2, .95) for i in range(2)]; [piano(.4 + i * .8, s + 12, .28, .9) for i, s in enumerate((0, 3, 7))]; strings(.8, 2.1, [-12, 0, 7], .08, 1.9, .02, 2200); riser(.8, 2.8, .7)
    t = m["rise"]; W = t + 3.1; boom(t, 1.1); drums(t, 2, .8); bows(t, 3.2, CM, .16); strings(t, 3.3, [-12, 0, 7, 12, 15], .12, .4, .05, 4200); choir(t, 3.3, [0, 7, 12, 15], .12, 1.6, .05); low(t, 3.3, -24, .4, .05, .1); [solo(t + i * .8, s, .8, .2) for i, s in enumerate((0, 3, 7, 10))]; riser(t + .6, W, 1.3); [taiko(t + 1.6 + i * .1, .3 + .05 * i, 80) for i in range(16)]
    boom(W, 1.5, 27); crash(W, 1.3); braam(W, -24, 2.4, .45); hymn(W, [12], 2.3, 1.1); choir(W, 2.4, [0, 7, 12, 19, 24], .14, .02, .6); t = m["soar"]
    for i, (s, d) in enumerate(((0, 1.4), (3, 1.4), (7, 1.2), (10, 1.2), (12, 1.2), (15, 1.2), (14, 1.2))): c = (CM, CM, EB, EB, AB, FM, G)[i]; hymn(t, [s], d, 1.05); bows(t, d, c, .15); low(t, d + .1, c[0] - 12, .42, .02, .2); boom(t, .7 if i % 2 == 0 else .35); drums(t, 1, .95); crash(t, .7) if i % 2 == 0 else None; t += d
    t = m["dive"]; crash(t); riser(t - .4, m["hit"], 1.3); brass(t, 14, .8, .4); brass(t + .8, 19, .8, .45); choir(t, 1.6, [7, 14, 19, 23], .15, .02, .05); [taiko(t + i * .1, .5 + .04 * i, 76) for i in range(16)]
    t = m["hit"]; boom(t, 1.6, 26); braam(t, -29, 1.8, .9); slam(t, 1.2); crash(t, 1.2); choir(t, 1.6, [-5, 7, 11, 14, 19], .15, .01, .05); [slam(t + .4 * i, .7) for i in (1, 2, 3)]; [taiko(t + .4 * i, 1.1) for i in range(4)]
    end(m["title"], 5.4); r, s, h, z = m["rise"], m["soar"], m["hit"], m["title"]
    return [(0, r, -20), (r, W, -13), (W, s, -11.5), (s, h, -11), (h, z - .8, -10), (z - .8, z, -34), (z, L, -15.5)], [(z - .75, z, .03)]
parts, holes = globals()[sys.argv[1]](); finish(sys.argv[2], [(a, b, d - 3.5) for a, b, d in parts], holes, drive=1.0, room=1.15) # quieter into the last stage, so that the drums keep their edge
