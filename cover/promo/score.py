# The music of the promo videos, from the game's own eight notes. python -I score.py pick|friends|doors|release out.wav     The cuts lie on these beats (edits.py).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import synth as S
from synth import *
B = .4
CM, AB, EB, BB, FM, G = [-12, 0, 3, 7], [-16, -4, 0, 3], [-9, -5, 3, 7], [-14, -2, 2, 5], [-7, -4, 0, 5], [-17, -5, -1, 2]
MEL = {0: THEME, 1: [-4, 0, 3, 7, 8, 12, 10, 15], 2: [3, 7, 10, 15, 14, 12, 10, 7], 3: [-2, 2, 5, 10, 9, 14, 12, 17], 4: [5, 8, 12, 17, 15, 12, 8, 5], 5: [7, 11, 14, 19, 17, 14, 11, 7]}
def brk(t, bars, v=1.0, fill=True): # a broken beat, sixteenths of B/4... played a little unevenly, as hands do
    for b in range(bars):
        o = t + b * 4 * B; h = lambda: float(rng.normal(0, .004))
        for p in ((0, 2.5) if b % 2 == 0 else (0, .75, 2.5)): kick(o + p * B, v)
        for p in (1, 3): snare(o + p * B, 1.35 * v); clap(o + p * B, .8 * v)
        for p in (1.75, 2.25, 3.75): snare(o + p * B + h(), .38 * v * rng.uniform(.7, 1.1))
        for p in range(8): hat(o + p * B / 2 + h(), v * (1.1 if p % 2 else .7))
        if fill and b == bars - 1:
            for p in range(8): snare(o + (2 + p / 4) * B, v * (.4 + .1 * p))
def riff(t, chords, v=1.0, hi=False): # the theme on an old game machine, a bar to a chord
    for b, (ch, m) in enumerate(chords):
        o = t + b * 4 * B; sub(o, ch[0] - 12, 2.4 * B, .9 * v); sub(o + 2.5 * B, ch[0] - 12, 1.4 * B, .8 * v, chords[(b + 1) % len(chords)][0][0] - 12)
        for i, s in enumerate(MEL[m]): chip(o + i * B / 2, s + 12, .17, .15 * v, .25, .25); chip(o + i * B / 2 + B * .75, s + 12, .12, .05 * v, .125, -.5); brass(o + i * B / 2, s, B * .48, .13 * v, 3200)
        if hi:
            for i in range(16): chip(o + i * B / 4, ch[1 + i % 3] + 24, .07, .05 * v, .125, -.4)
        choir(o, 4 * B, [x + 12 for x in ch[1:]], .05 * v, .03, .2)
def hit(t, v=1.0): slam(t, v); whoosh(t, .25, .5 * v)
def name_card(t, soft=False): # the title: a letter to a half beat, then the chord
    for i, s in enumerate(THEME): o = t + i * B / 2; slam(o, .8); piano(o, s, .4, .5); piano(o, s - 12, .34, .5); chip(o, s + 12, .2, .08)
    o = t + 4 * B; boom(o, 1.1); crash(o, .9); braam(o, -24, 2.2, .4); choir(o, 2.0, [0, 7, 12, 15, 19], .13, .02, 1.4); pad(o, 2.0, [-24, -12, 0, 7], .13, 2400, .02, 1.4)
C8 = ((CM, 0), (AB, 1), (EB, 2), (BB, 3))
def pick():
    start(45 * B)
    x = [(CM, 0), (AB, 1)]
    for b, (ch, m) in enumerate(x):
        for i, s in enumerate(MEL[m]): chip((b * 4 + i / 2) * B, s, .2, .10, .5)
        pad(b * 4 * B, 4 * B, ch, .06, 700, .2, .2)
    for i in range(8): tick(i * B, .8); hat((i + .5) * B, .7)
    hit(0, .7); hit(4 * B, .8); riser(3 * B, 8 * B, .9); suck(8 * B, .5)
    for i in range(8): snare((6 + i / 4) * B, .2 + .1 * i)
    t = 8 * B; boom(t, .9); crash(t, .9); brk(t, 4); riff(t, C8, 1)
    for i in range(8): hit(t + i * 2 * B, .9); shing(t + i * 2 * B, .8)
    t = 24 * B; crash(t, .8); brk(t, 2, 1.1); riff(t, C8[:2], 1.1, True)
    for i in range(8): hit(t + i * B, .8)
    t = 32 * B; riser(t, t + 4 * B, 1.1)
    for i in range(16): snare(t + i * B / 4, .4 + .06 * i); kick(t + i * B / 4, .5) if i % 2 == 0 else None
    for i in range(4): braam(t + i * B, (-24, -23, -21, -17)[i], .6, .4); hit(t + i * B, 1)
    name_card(36 * B); honk(43.5 * B, .9)
    return [(0, 8 * B, -19), (8 * B, 24 * B, -10.5), (24 * B, 36 * B, -9.5), (36 * B, 40 * B, -14), (40 * B, 45 * B, -13)], [(35.9 * B, 36 * B, .05)], 45 * B
def friends():
    start(17.5)
    x = saws(-36, 7.2, 260); put(0, x * swell(len(x), .3, .05), .5, 0, .3); braam(0, -24, 2.6, .5); boom(0, .8)
    for i, ch in enumerate((CM, AB, BB)): choir(i * 2.4, 2.5, [s + 12 for s in ch], .12 + .04 * i, .4, .3); pad(i * 2.4, 2.5, ch, .12, 1500, .3, .2)
    for i in range(18): spic(i * .4, (-12, -12, 0, -9)[i % 4], .2 + .01 * i, .3, 2400); 
    for i in range(7): heart(.2 + i * .95, .7)
    for i, s in enumerate((0, 3, 7, 10, 12, 15)): piano(3.0 + i * .4, s, .3)
    boom(3.0, .8); braam(5.8, -26, 1.4, .8); boom(5.8, 1); riser(5.2, 7.2, 1.2)
    for i in range(11): taiko(5.8 + i * .125, .5 + .06 * i)
    t = 7.2 + .30; q = .29 # the band next door
    for i in range(20):
        o = t + i * q
        if o > 13.0: break
        tuba(o, (-24, -17, -21, -17)[i % 4], .2) if i % 2 == 0 else [pluck(o, n, .16, .3) for n in (0, 4, 7)]
        if i % 8 in (0, 1, 2, 4, 5, 6): pluck(o, (12, 7, 12, 0, 16, 14, 12, 0)[i % 8], .3, -.2)
        if i % 2: hat(o, .7)
    honk(10.6, 1.0); honk(10.6 + .42, .8, 3)
    t = 13.2; kick(t); braam(t, -24, 1.4, .6); boom(t, .9); crash(t, .8)
    for i in range(12): snare(t + i * .125, .5 + .05 * i); kick(t + i * .25, .9) if i < 6 else None
    for i, s in enumerate(MEL[2] + [7, 12, 15, 19]): brass(t + i * .125, s, .12, .3)
    for i, s in enumerate(THEME): slam(14.7 + i * .1, .7); piano(14.7 + i * .1, s, .36)
    boom(15.5, 1); choir(15.5, 1.8, [0, 7, 12, 15], .12, .02, 1.2); honk(16.7, 1)
    return [(0, 5.8, -14.5), (5.8, 7.2, -11), (7.2, 13.2, -16), (13.2, 14.7, -10.5), (14.7, 15.5, -14), (15.5, 17.5, -14)], [(7.2, 7.46, .0), (14.62, 14.7, .05)], None
def doors():
    start(58 * B)
    for b, (ch, m) in enumerate(C8[:2]):
        for i, s in enumerate(MEL[m]): piano((b * 4 + i / 2) * B, s + 12, .28)
        pad(b * 4 * B, 4.2 * B, ch, .10, 1100, .3, .3); choir(b * 4 * B, 4.2 * B, [s + 12 for s in ch[1:]], .05 + .03 * b, .3, .3)
    riser(4 * B, 8 * B, .8); suck(8 * B, .6)
    t = 8 * B; boom(t, 1); crash(t); brk(t, 3, .95); riff(t, C8[:3], 1)
    for i in range(6): whoosh(t + i * 2 * B, .4, 1, .4 * (-1) ** i); bell(t + i * 2 * B, (12, 15, 19, 22, 24, 27)[i], .16)
    t = 20 * B; crash(t, .8); brk(t, 2, 1.05); riff(t, (C8[3], (FM, 4)), 1.05, True)
    for i in range(8): whoosh(t + i * B, .25, .9, .4 * (-1) ** i); slam(t + i * B, .5)
    t = 28 * B; boom(t, .9, 28); x = saws(-36, 6 * B, 260); put(t, x * swell(len(x), .1, .1), .5, 0, .4)
    for i in range(3): heart(t + .1 + i * .75, 1)
    choir(t, 6 * B, [-12, -5, 0, 1], .09, 1.6, .1); riser(t + 3 * B, t + 6 * B, 1); suck(t + 6 * B, .5)
    t = 34 * B; boom(t, 1.1); braam(t, -24, 2.6, .6); crash(t)
    for i, s in enumerate(THEME): choir(t + i * B, B * 1.2, [s, s + 7, s + 12], .16, .04, .1); brass(t + i * B, s, B * .9, .3, 3000); brass(t + i * B, s - 12, B * .9, .3, 1700); taiko(t + i * B, 1); taiko(t + (i + .5) * B, .6, 80)
    boom(t + 8 * B, .9)
    t = 43 * B; crash(t); brk(t, 2, 1.1); riff(t, (C8[0], (G, 5)), 1.1, True); braam(t, -24, 1.2, .5); braam(t + 4 * B, -29, 1, .5)
    name_card(50 * B)
    return [(0, 8 * B, -18), (8 * B, 20 * B, -11.5), (20 * B, 28 * B, -10.5), (28 * B, 34 * B, -17), (34 * B, 43 * B, -11), (43 * B, 50 * B, -9.5), (50 * B, 54 * B, -14), (54 * B, 58 * B, -13)], [(27.9 * B, 28 * B, .1), (49.8 * B, 50 * B, .05)], None
def release():
    start(209 * B)
    for b, (ch, m) in enumerate(C8 + ((AB, 1), (FM, 4), (G, 5))): # four friends, quietly
        t = b * 4 * B; pad(t, 4.4 * B, ch, .06 + .012 * b, 700 + 200 * b, .4, .5)
        for i, s in enumerate(MEL[m]): 
            if b > 1 or i % 2 == 0: piano(t + i * B / 2, s + (12 if b < 4 else 0), .25, .65, -.25 + .07 * i)
        if b > 2: choir(t, 4.3 * B, [s + 12 for s in ch[1:]], .02 * b, .3, .3)
        if b > 4: [spic(t + k * B / 4, ch[1 + k % 3], .06 + .03 * (b - 4), .2, 2400, .4 * (-1) ** k) for k in range(16)]
    riser(22 * B, 28.8 * B, .9); [taiko((24 + k / 2) * B, .25 + .08 * k) for k in range(9)]
    pluck(29.4 * B, 7, .3); pluck(30 * B, 6, .3); pluck(30.6 * B, 5, .3); honk(31.2 * B, .8) # one of them has seen the instructions
    t = 32 * B; boom(t, 1.2); crash(t); brk(t, 4, .95); riff(t, C8, 1); brk(t + 16 * B, 4, 1); riff(t + 16 * B, (C8[0], C8[1], (FM, 4), (G, 5)), 1, True) # the doors
    for i in range(4): whoosh(t + i * 4 * B, .5, 1.1); crash(t + i * 4 * B, .4)
    for i in range(8): whoosh(t + (16 + 2 * i) * B, .35, .9, .4 * (-1) ** i)
    t = 64 * B; crash(t); boom(t); brk(t, 4, 1.05); riff(t, C8, 1.05) # the four, by name
    for i in range(4): hit(t + i * 4 * B, 1.1); shing(t + i * 4 * B); braam(t + i * 4 * B, C8[i][0][0] - 12, 1, .25)
    t = 80 * B; crash(t, .8); brk(t, 4, 1.05); riff(t, ((CM, 0), (AB, 1), (FM, 4), (G, 5)), 1.05, True)
    for b in range(4): [hit(t + (4 * b + j) * B, .9) for j in range(3)]
    t = 96 * B; brk(t, 3, .8, False) # who is waiting
    for i in range(5): braam(t + 2 * i * B, (-24, -28, -26, -29, -24)[i], 1.2 if i < 4 else 2, .7); boom(t + 2 * i * B, .8); taiko(t + 2 * i * B, 1)
    riser(t + 8 * B, t + 12 * B, .8)
    t = 108 * B # downstairs, the dance floor
    for b in range(5):
        ch = ((CM, 0), (AB, 1), (FM, 4), (BB, 3), (CM, 0))[b][0]
        for q in range(4):
            if b == 4 and q > 1: break
            kick(t + (4 * b + q) * B, .8); hat(t + (4 * b + q + .5) * B, 1.6); clap(t + (4 * b + q) * B, .7) if q % 2 else None
            sub(t + (4 * b + q + .5) * B, ch[0] - 12, .4 * B, .7); [chip(t + (4 * b + q + .5) * B, n + 12, .12, .07, .5, .3) for n in ch[1:]]
        for i, s in enumerate(MEL[(0, 1, 4, 3, 0)[b]][: 8 if b < 4 else 4]): bell(t + (4 * b + i / 2) * B, s + 12, .20, -.2)
    honk(t + 6 * B, 1); honk(t + 7 * B, .8, 7); honk(t + 8 * B, .9, 3); honk(t + 9 * B, .9, 5)
    t = 126 * B; boom(t, 1.1, 28); x = saws(-36, 22 * B, 260); put(t, x * swell(len(x), .5, .1), .55, 0, .4) # and the king
    for i in range(9): heart(t + .3 + i * .95, .95)
    for b, ch in enumerate(([-12, -5, 0, 3], [-12, -4, 0, 3], [-12, -5, 2, 3], [-13, -5, -1, 2], [-13, -5, -1, 2])): choir(t + b * 4 * B, 4.4 * B, ch, .06 + .02 * b, .5, .4); spic(t + b * 4 * B, -24, .4, .5, 1200)
    for i, s in enumerate((0, 3, 7, 10)): piano(t + (12.5 + i * 1.7) * B, s, .34); piano(t + (12.5 + i * 1.7) * B, s - 12, .28) # four faces, four notes
    braam(t + 19 * B, -26, 1.3, .7); riser(t + 15 * B, t + 22 * B, 1.1); suck(t + 22 * B, .7)
    t = 148 * B; boom(t, 1.2); crash(t); braam(t, -24, 2.6, .5) # waking up
    for i, s in enumerate(THEME): choir(t + i * 2 * B, 2.3 * B, [s, s + 7, s + 12], .16, .05, .2); brass(t + i * 2 * B, s, 1.9 * B, .28, 3000); brass(t + i * 2 * B, s - 12, 1.9 * B, .28, 1700); taiko(t + i * 2 * B, 1); taiko(t + (i * 2 + 1) * B, .7, 80); [spic(t + (i * 2 + k / 4) * B, (-12, 0, 3, 7)[k % 4], .22, .2, 4200, .5 * (-1) ** k) for k in range(8)]
    for a in (8, 10, 13): boom(t + a * B, .8); crash(t + a * B, .6)
    for i in range(16): snare(t + (12 + i / 4) * B, .15 + .06 * i)
    t = 164 * B; crash(t); boom(t); brk(t, 5, 1.15); riff(t, ((CM, 0), (AB, 1), (EB, 2), (FM, 4), (G, 5)), 1.15, True); [taiko(t + k * B / 2, .8 if k % 2 == 0 else .4, 60) for k in range(40)] # war
    for a in (0, 2, 4, 6, 8, 14, 17): braam(t + a * B, -24, 1, .3); hit(t + a * B, 1)
    t = 184 * B; crash(t); riser(t, t + 8 * B, 1.1); brk(t, 2, 1.2); riff(t, ((CM, 0), (G, 5)), 1.15, True)
    for i in range(8): hit(t + i * B, 1); braam(t + i * B, (-24, -23, -21, -19, -17, -16, -14, -13)[i], .5, .3)
    for i in range(16): snare(t + (4 + i / 4) * B, .5 + .05 * i)
    name_card(192 * B); boom(196 * B, .6); [piano((200 + i) * B, s + 12, .22, .7) for i, s in enumerate((12, 10, 7, 3))]
    honk(205.4 * B, 1.1); honk(206.4 * B, 1.0, 3); honk(207.2 * B, 1.0, 7)
    q = lambda a, b, d: (a * B, b * B, d)
    return [q(0, 12, -22), q(12, 28.9, -18), q(28.9, 32, -20), q(32, 48, -12), q(48, 64, -11), q(64, 80, -11), q(80, 96, -10.5), q(96, 108, -11.5), q(108, 126, -14), q(126, 138, -19), q(138, 148, -16), q(148, 164, -11.5), q(164, 184, -9.5), q(184, 192, -9), q(192, 196, -14), q(196, 205, -13), q(205, 209, -15)], [q(28.9, 29.3, .04), q(31.85, 32, .05), q(107.9, 108, .1), q(191.8, 192, .04), q(204.6, 205.3, .05)], None
parts, holes, cut = globals()[sys.argv[1]]()
finish(sys.argv[2], parts, holes)
