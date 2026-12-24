# The preview video's score, made from nothing but SUPABURB's own eight notes (shared/Hangout THEME). Original: no samples, nobody else's tune.
# "C:/Program Files/Blender Foundation/Blender 5.1/5.1/python/bin/python.exe" -I music.py out.wav      (Blender's python has numpy)
import sys, wave
import numpy as np
SR, LEN = 44100, 59.5
N = int(SR * LEN)
rng = np.random.default_rng(413)
DRY, WET = np.zeros((N, 2)), np.zeros((N, 2)) # WET goes through the hall
THEME = [0, 3, 7, 10, 12, 15, 14, 19]
def hz(s): return 261.626 * 2 ** (s / 12)
def T(d): return np.arange(int(d * SR)) / SR
def put(t, sig, vol=1.0, pan=0.0, wet=.3):
    i = int(t * SR)
    if i < 0: sig, i = sig[-i:], 0
    sig = sig[: N - i]
    s = np.stack([sig * np.cos((pan + 1) * np.pi / 4), sig * np.sin((pan + 1) * np.pi / 4)], 1) * vol * 1.414
    DRY[i:i + len(sig)] += s * (1 - wet * .5); WET[i:i + len(sig)] += s * wet
def noise(d): return rng.standard_normal(int(d * SR))
def filt(x, lo=0, hi=20000, order=4):
    f = np.fft.rfftfreq(len(x), 1 / SR); g = np.ones(len(f))
    if lo: g *= 1 / (1 + (lo / np.maximum(f, 1)) ** order)
    if hi < 20000: g *= 1 / (1 + (f / hi) ** order)
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))
def swell(n, a, r): # up over a seconds, down over the last r
    e = np.ones(n); k = min(n, int(a * SR)); e[:k] = np.linspace(0, 1, k) ** 1.5
    k = min(n, int(r * SR)); e[-k:] *= np.linspace(1, 0, k) ** 1.5; return e
def tail(sig, r=.01): k = min(len(sig), int(r * SR)); sig = sig.copy(); sig[-k:] *= np.linspace(1, 0, k); return sig
CACHE = {}
def saws(s, d, hi, det=(-9, -3, 4, 10)): # a section playing one note
    key = (s, d, hi, det)
    if key not in CACHE:
        t = T(d); out = np.zeros(len(t))
        for c in det: out += 2 * ((hz(s) * 2 ** (c / 1200) * t * (1 + .0006 * np.sin(2 * np.pi * 5.1 * t + c)) + rng.random()) % 1) - 1
        CACHE[key] = filt(out / len(det), 30, hi)
    return CACHE[key]
# ---- instruments
def piano(t, s, v=.3, wet=.55, pan=0):
    x = T(3.2); f = hz(s); k = sum(a * np.sin(2 * np.pi * f * m * (1 + .0004 * m * m) * x) * np.exp(-x * (1.1 + .9 * m)) for m, a in ((1, 1), (2, .55), (3, .3), (4, .16), (5, .09), (6, .05)))
    put(t, tail(k + .25 * filt(noise(3.2), 800, 3000) * np.exp(-x / .012), .3), v, pan, wet)
def pad(t, d, notes, v=.12, hi=1400, a=.5, r=.6):
    for i, s in enumerate(notes): x = saws(s, d, hi); put(t, x * swell(len(x), a, r), v, (-.7, .7, -.3, .3, 0)[i % 5], .5)
def choir(t, d, notes, v=.12, a=.35, r=.5): # an "ah": the same section through three resonances
    for i, s in enumerate(notes):
        x = saws(s, d, 5000, (-14, -5, 6, 13)); y = filt(x, 500, 950, 6) * 1.5 + filt(x, 1000, 1500, 6) + filt(x, 2400, 3100, 6) * .6
        put(t, y * swell(len(y), a, r), v, (-.8, .8, -.4, .4)[i % 4], .7)
def spic(t, s, v=.2, d=.2, hi=3800, pan=0): # short bows
    x = saws(s, d, hi); n = len(x); put(t, x * np.minimum(np.arange(n) / (SR * .006), 1) * np.exp(-np.arange(n) / SR / .07), v, pan, .28)
def brass(t, s, d, v=.25, hi=3000, pan=0):
    x = saws(s, d, hi) * .7 + saws(s, d, hi * .4) * .5; n = len(x); put(t, np.tanh(1.8 * x * np.minimum(np.arange(n) / (SR * .03), 1) * swell(n, .001, min(.18, d * .5))), v, pan, .4)
def braam(t, s=-24, d=2.6, v=.6):
    x = T(d); b = np.exp(-x / (d * .42)) * np.minimum(x / .03, 1); out = np.zeros(len(x))
    for k, a in ((0, 1), (12, .8), (19, .4), (24, .35)): w = saws(s + k, d, 6000, (-16, -6, 5, 17)); out += a * (filt(w, 30, 420) * (1 - b) + w * b)
    put(t, tail(np.tanh(2.6 * out) * np.minimum(x / .02, 1) * np.exp(-x / (d * .55)), .3), v, 0, .5)
def boom(t, v=1.0, low=31):
    x = T(3); put(t, tail(np.tanh(2.4 * np.sin(2 * np.pi * (low * x + 75 * .10 * (1 - np.exp(-x / .10)))) * np.exp(-x / .75)), .4), .75 * v, 0, .25)
    put(t, tail(filt(noise(3), 120, 5200) * np.exp(-x / .22), .3), .16 * v, 0, .9)
def taiko(t, v=1.0, f=62, pan=0):
    for k in range(3): # three players, never quite together
        x = T(.9); g = f * (1 + .05 * (k - 1)); put(t + rng.random() * .010, np.sin(2 * np.pi * (g * x + 55 * .03 * (1 - np.exp(-x / .03)))) * np.exp(-x / .17) + .5 * filt(noise(.9), 250, 3500) * np.exp(-x / .022), .26 * v, pan + .4 * (k - 1), .35)
def snare(t, v=1.0): x = T(.4); put(t, filt(noise(.4), 700, 9500) * np.exp(-x / .08) + .7 * np.sin(2 * np.pi * 185 * x) * np.exp(-x / .06), .22 * v, 0, .35)
def hat(t, v=1.0): x = T(.12); put(t, filt(noise(.12), 7500) * np.exp(-x / .02), .09 * v, .3, .1)
def crash(t, v=1.0): x = T(2.6); put(t, tail(filt(noise(2.6), 3500) * np.exp(-x / .7), .4), .13 * v, 0, .4)
def riser(t0, t1, v=1.0):
    n = noise(t1 - t0); x = np.linspace(0, 1, len(n))
    put(t0, (filt(n, 400, 3000) * (1 - x) + filt(n, 3000, 14000) * x) * x ** 2.2, .26 * v, 0, .3)
    put(t0, np.sin(2 * np.pi * np.cumsum(110 * 2 ** (x * 3)) / SR) * x ** 2.5, .16 * v, 0, .4)
def suck(t, d=.9, v=1.0): x = T(d); put(t - d, filt(noise(d), 1500, 11000) * (x / d) ** 4, .28 * v, 0, .3) # backwards into a hit
def whoosh(t, d=.6, v=1.0, pan=0): x = np.linspace(0, 1, int(d * SR)); put(t - d * .6, filt(noise(d)[:len(x)], 300, 4500) * np.sin(np.pi * x) ** 3, .26 * v, pan, .35)
def glitch(t, d, v=1.0): # digital dirt: held samples and square blips
    n = int(d * SR); s = np.zeros(n); i = 0
    while i < n: k = int(rng.uniform(.008, .05) * SR); s[i:i + k] = rng.choice([0, 1, 1]) * np.sign(np.sin(2 * np.pi * rng.choice([90, 180, 410, 1300, 2600]) * np.arange(len(s[i:i + k])) / SR)) * rng.uniform(.3, 1); i += k
    put(t, s + .4 * np.repeat(rng.standard_normal(n // 12 + 1), 12)[:n], .085 * v, rng.uniform(-.5, .5), .2)
def tick(t, v=1.0): x = T(.05); put(t, np.sin(2 * np.pi * 2400 * x) * np.exp(-x / .004) + .6 * np.sin(2 * np.pi * 900 * x) * np.exp(-x / .01), .2 * v, .1, .35)
def heart(t, v=1.0):
    for dt, a in ((0, 1), (.22, .7)): x = T(.5); put(t + dt, np.sin(2 * np.pi * (46 * x + 1.2 * (1 - np.exp(-x / .03)))) * np.exp(-x / .11), .7 * a * v, 0, .15)
CM, AB, EB, BB, FM, G = [-12, 0, 3, 7], [-16, -4, 0, 3], [-9, -5, 3, 7], [-14, -2, 2, 5], [-7, -4, 0, 5], [-17, -5, -1, 2]
MEL = {0: THEME, 1: [-4, 0, 3, 7, 8, 12, 10, 15], 2: [3, 7, 10, 15, 14, 12, 10, 7], 3: [-2, 2, 5, 10, 9, 14, 12, 17], 4: [5, 8, 12, 17, 15, 12, 8, 5], 5: [7, 11, 14, 19, 17, 14, 11, 7]}
# ==== 0.0 the machine finds a session, and something is wrong
x = saws(-36, 8.2, 220); put(0, x * swell(len(x), 1.2, .3), .5, 0, .3)
for k in range(26): x = T(.02); put(.05 + k * .05, np.sin(2 * np.pi * rng.choice([1800, 2100]) * x) * np.exp(-x / .005), .06, rng.uniform(-.3, .3), .2)
glitch(1.3, 1.2, 1.3); suck(2.5, .6)
for i, s in enumerate((0, 3, 7, 10)): t = 2.5 + i * .5; boom(t, .55, 38); glitch(t, .13, 1.6); piano(t, s - 12, .34); piano(t, s, .22) # the four of them
for k in range(28): tick(4.55 + k * .045, .22)
riser(4.5, 6.0, .7)
# ==== 6.0 the board falls into place
boom(6, 1.15); crash(6, .8); braam(6, -24, 2.4, .42)
for k in range(10): taiko(6.4 + k * .16, .28 + .03 * k, 60 + 5 * k, rng.uniform(-.6, .6))
whoosh(8, 1.2)
# ==== 8.0 four Lands: the theme, slowly, and everything grows under it
for b, (ch, m) in enumerate(((CM, 0), (AB, 1), (EB, 2), (BB, 3), (AB, 1))):
    t = 8 + 2 * b
    pad(t, 2.3, ch, .10 + .02 * b, 1000 + 350 * b); choir(t, 2.3, [s + 12 for s in ch[1:]], .05 + .022 * b)
    for i, s in enumerate(MEL[m]): piano(t + i * .25, s + (12 if b < 4 else 0), .27, .6, -.25 + .07 * i)
    if b: 
        for k in range(16): spic(t + k * .125, ch[1 + k % 3] , .05 + .025 * b, .2, 2000 + 500 * b, .4 * (-1) ** k)
    boom(t, .38 + .06 * b); whoosh(t, .5, .7, .4 * (-1) ** b)
for k in range(8): tick(12 + k * .25, .8) # Dave's Land
for k in range(8): taiko(16 + k * .25, .25 + .08 * k)
riser(16, 18); suck(18, .8)
# ==== 18.0 the ones who are waiting
for t, s, v in ((18, -24, .72), (20, -28, .6), (21, -26, .6), (22, -29, .62), (23, -24, .7), (24.5, -28, .75)): braam(t, s, 1.9, v); boom(t, .85); taiko(t, .9, 55); crash(t, .4); whoosh(t, .4, .7)
for k in range(64):
    t = 18 + k * .125; spic(t, (-24, -24, -12, -24, -21, -24, -12, -17)[k % 8], .22 + .002 * k, .2, 1500 + 25 * k, .3 * (-1) ** k)
    if k % 8 in (3, 6): taiko(t, .4 + .004 * k, 70)
# ==== 26.0 Typheus
boom(26, 1.0, 28); x = saws(-36, 6, 300); put(26, x * swell(len(x), .8, .8), .55, 0, .4)
choir(26, 4.2, [-12, -5, 0, 1], .11, 2.2, .6); pad(26.5, 3.6, [-24, -12, -11], .12, 900, 2.6, .3)
riser(27, 29, .5); braam(29, -31, 3.0, .85); boom(29, 1.2, 27); crash(29, .7) # his head
for t in (31, 31.75, 32.5): heart(t, .95)
piano(31, 0, .2); piano(31.5, 3, .2); piano(32, 7, .22); piano(32.5, 10, .24)
# ==== 33.0 waking up
riser(33, 36, 1.25); 
for i, t in enumerate((33, 33.75, 34.5, 35.25)): boom(t, .5 + .1 * i); choir(t, .95, [s + 12 + (0, 3, 5, 7)[i] for s in (-12, 0, 7)], .10 + .03 * i, .1, .2); whoosh(t, .4)
for k in range(24): snare(33 + k * .125, .1 + .035 * k)
for k in range(8): snare(35.5 + k * .0625, .7)
# ==== 36.0 war: the theme in the brass, a bar to each of its eight notes
for b, (ch, m) in enumerate(((CM, 0), (AB, 1), (EB, 2), (BB, 3), (CM, 0), (AB, 1), (FM, 4), (G, 5))):
    t, hot = 36 + 2 * b, b >= 4
    boom(t, 1.05 if b % 4 == 0 else .7); crash(t, .9 if b % 2 == 0 else .5)
    pad(t, 2.1, [ch[0] - 12] + ch, .13, 2200, .02, .15); choir(t, 2.1, [s + 12 for s in ch[1:]] + ([ch[1] + 24] if hot else []), .15, .05, .2)
    for i, s in enumerate(MEL[m]):
        d = .3 if i < 7 else .42; brass(t + i * .25, s, d, .30, 3400); brass(t + i * .25, s - 12, d, .24, 1800, -.3)
        if hot: spic(t + i * .25, s + 24, .2, .3, 7000, .4); brass(t + i * .25, s + 12, d, .13, 5000, .3)
    for k in range(16):
        spic(t + k * .125, ch[(0, 1, 2, 3)[k % 4]] + (12 if k % 8 > 3 else 0), .22, .2, 4200, .5 * (-1) ** k); spic(t + k * .125, ch[0] - 12, .24, .2, 1400); hat(t + k * .125, .9 if k % 4 == 2 else .5)
    for q in range(4): taiko(t + q * .5, 1.0 if q % 2 == 0 else .7, 56)
    for o in ((.375, .875, 1.25, 1.75) if not hot else (.25, .375, .75, .875, 1.25, 1.375, 1.625, 1.75, 1.875)): taiko(t + o, .5, 82, .3)
    snare(t + .5, 1.1); snare(t + 1.5, 1.1)
for t in (39, 40, 41, 43, 45, 47, 49): braam(t, -24, 1.0, .22)
riser(49.5, 52, 1.1); 
for k in range(16): snare(50 + k * .125, .25 + .05 * k)
# ==== 52.0 nothing. Then the name: a letter, a note
boom(52, 1.0); suck(52.75, .5, .7)
for i, s in enumerate(THEME): t = 52.75 + i * .25; taiko(t, 1.0, 66); boom(t, .32, 40); piano(t, s, .42, .6); piano(t, s - 12, .36, .6); brass(t, s, .28, .16, 2600)
boom(54.75, 1.2); crash(54.75, 1); braam(54.75, -24, 2.4, .5); choir(54.75, 2.2, [0, 7, 12, 15, 19], .13, .02, 1.6); pad(54.75, 2.2, [-24, -12, 0, 7], .13, 2400, .02, 1.6)
# ==== 57.0 he is already here
heart(57.0, 1.0); glitch(57.0, .1, 1.2); suck(58.0, .7, 1.1); braam(58.0, -30, 1.5, .95); boom(58.0, 1.25, 26); glitch(58.0, .25, 1.4)
# ---- the hall, the levels, the end
n = int(2.6 * SR); x = np.arange(n) / SR; size = 1 << (N + n).bit_length(); hall = np.zeros_like(WET)
for c in (0, 1): ir = filt(rng.standard_normal(n), 180, 6500, 2) * np.exp(-x / .62) * np.minimum(x / .012, 1); ir /= np.sqrt((ir ** 2).sum()); hall[:, c] = np.fft.irfft(np.fft.rfft(WET[:, c], size) * np.fft.rfft(ir, size), size)[:N]
mix = DRY + hall * .75
def gate(t0, t1, k): # near silence: what still rings from before is cut
    i, j, f = int(t0 * SR), int(t1 * SR), int(.05 * SR); g = np.full(j - i, k); g[:f] = np.linspace(1, k, f); mix[i:j] *= g[:, None]
for c in (0, 1): mix[:, c] = filt(mix[:, c], 28) - .45 * filt(mix[:, c], 0, 70, 2) # less rumble, so that the tune has room
# how loud each part is, in dB, measured above the rumble; the war is the loudest thing but the name
PARTS = [(0, 2.5, -24), (2.5, 6, -18), (6, 8, -14), (8, 12, -20), (12, 16, -17), (16, 18, -14.5), (18, 26, -13), (26, 29, -18), (29, 31, -12), (31, 33, -23), (33, 36, -15), (36, 44, -11), (44, 52, -9.5), (52, 52.7, -16), (52.7, 54.75, -12), (54.75, 57, -10), (57, 58, -20), (58, LEN, -10)]
gain = np.ones(N)
for a, b, db in PARTS:
    i, j = int(a * SR), int(b * SR); rms = np.sqrt((filt(mix[i:j].mean(1), 120) ** 2).mean()); gain[i:j] = 10 ** (db / 20) / rms
k = int(.03 * SR); gain = np.convolve(np.pad(gain, k, "edge"), np.hanning(2 * k + 1) / np.hanning(2 * k + 1).sum(), "valid")
mix = np.tanh(mix * gain[:, None] * 1.1)
gate(52.35, 52.7, .12); gate(56.8, 57.0, .1)
mix[-int(.35 * SR):] *= np.linspace(1, 0, int(.35 * SR))[:, None]
mix *= .84 / np.abs(mix).max()
with wave.open(sys.argv[1], "wb") as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype("<i2").tobytes())
print("peak %.2f rms %.3f" % (np.abs(mix).max(), np.sqrt((mix ** 2).mean())))
