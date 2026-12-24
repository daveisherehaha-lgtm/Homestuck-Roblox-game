# The instruments of the promo videos: those of ../trailer/music.py (nothing sampled, nobody else's tune), and the small, loud, silly ones TikTok needs.
# start(seconds), then play things, then finish(out.wav, [(from, to, dB), ...]).
import wave
import numpy as np
SR = 44100
rng = np.random.default_rng(413)
THEME = [0, 3, 7, 10, 12, 15, 14, 19]
def start(length):
    global N, DRY, WET, LEN
    LEN = length; N = int(SR * length); DRY, WET = np.zeros((N, 2)), np.zeros((N, 2)) # WET goes through the hall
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
# ---- the new ones
def kick(t, v=1.0): x = T(.32); put(t, np.tanh(3 * np.sin(2 * np.pi * (48 * x + 170 * .022 * (1 - np.exp(-x / .022)))) * np.exp(-x / .12)) + .3 * filt(noise(.32), 2000) * np.exp(-x / .004), .5 * v, 0, .04)
def sub(t, s, d, v=1.0, to=None): # a long 808, sliding if told where
    x = T(d); f = hz(s) * np.ones(len(x))
    if to is not None: f *= 2 ** (np.clip((x - d * .5) / (d * .3), 0, 1) * (to - s) / 12)
    put(t, tail(np.tanh(2.6 * np.sin(2 * np.pi * np.cumsum(f * (1 + 1.6 * np.exp(-x / .018))) / SR) * np.exp(-x / (d * .9))), .03), .42 * v, 0, .02)
def clap(t, v=1.0):
    for dt in (0, .011, .023): x = T(.22); put(t + dt, filt(noise(.22), 900, 7000) * np.exp(-x / (.012 if dt < .02 else .075)), .2 * v, 0, .3)
def chip(t, s, d=.14, v=.12, duty=.25, pan=0): # a square wave, as in the oldest games
    x = T(d); put(t, tail(np.where((hz(s) * x * (1 + .004 * np.sin(2 * np.pi * 6 * x))) % 1 < duty, 1.0, -1.0) * np.exp(-x / (d * .8)), .01), v, pan, .18)
def bell(t, s, v=.1, pan=0): x = T(.9); put(t, np.sin(2 * np.pi * hz(s) * x + 2.2 * np.sin(2 * np.pi * hz(s) * 3.5 * x) * np.exp(-x / .08)) * np.exp(-x / .22), v, pan, .35)
def slam(t, v=1.0): # lettering landing
    x = T(.35); put(t, np.tanh(4 * np.sin(2 * np.pi * (70 * x + 130 * .02 * (1 - np.exp(-x / .02)))) * np.exp(-x / .07)) + .8 * filt(noise(.35), 500, 6000) * np.exp(-x / .025), .32 * v, 0, .22)
def shing(t, v=1.0): x = T(.8); put(t, sum(np.sin(2 * np.pi * f * x) for f in (3110, 4270, 5530, 7010)) * np.exp(-x / .16) + filt(noise(.8), 5000) * np.exp(-x / .05), .035 * v, .25, .4)
def tuba(t, s, d=.26, v=.4): x = saws(s, d, 420, (-3, 3)); n = len(x); put(t, np.tanh(2 * x) * swell(n, .02, .09), v, 0, .08)
def pluck(t, s, v=.25, pan=0): x = T(.35); put(t, sum(a * np.sin(2 * np.pi * hz(s) * m * x) * np.exp(-x * 9 * m) for m, a in ((1, 1), (2, .6), (3, .35), (4, .2))), v, pan, .25)
def honk(t, v=1.0, s=5): # a clown's horn
    x = T(.42); f = hz(s) * (1 + .10 * np.exp(-x / .03) - .16 * np.clip((x - .26) / .16, 0, 1)); p = np.cumsum(f) / SR
    y = np.tanh(3 * (2 * (p % 1) - 1)) + .5 * np.sign(np.sin(2 * np.pi * p * 2)); y = filt(y, 350, 2600, 3) + .4 * filt(y, 1100, 1700, 6)
    put(t, y * swell(len(x), .012, .10), .34 * v, 0, .08)
def finish(out, parts, holes=(), low=.45, drive=1.15, room=.5): # room: how long the hall rings, in seconds
    n = int(4.4 * room * SR); x = np.arange(n) / SR; size = 1 << (N + n).bit_length(); hall = np.zeros_like(WET)
    for c in (0, 1): ir = filt(rng.standard_normal(n), 180, 6500, 2) * np.exp(-x / room) * np.minimum(x / .012, 1); ir /= np.sqrt((ir ** 2).sum()); hall[:, c] = np.fft.irfft(np.fft.rfft(WET[:, c], size) * np.fft.rfft(ir, size), size)[:N]
    mix = DRY + hall * .7
    for t0, t1, k in holes: # near silence: what still rings is cut
        i, j, f = int(t0 * SR), int(t1 * SR), int(.012 * SR); g = np.full(j - i, k); g[:f] = np.linspace(1, k, f); mix[i:j] *= g[:, None]
    for c in (0, 1): mix[:, c] = filt(mix[:, c], 28) - low * filt(mix[:, c], 0, 60, 2)
    gain = np.ones(N)
    for a, b, db in parts:
        i, j = int(a * SR), min(int(b * SR), N); rms = np.sqrt((filt(mix[i:j].mean(1), 120) ** 2).mean()); gain[i:j] = 10 ** (db / 20) / max(rms, 1e-5)
    k = int(.012 * SR); w = np.hanning(2 * k + 1); gain = np.convolve(np.pad(gain, k, "edge"), w / w.sum(), "valid")
    mix = np.tanh(mix * gain[:, None] * drive); mix[-int(.3 * SR):] *= np.linspace(1, 0, int(.3 * SR))[:, None]; mix *= .86 / np.abs(mix).max()
    with wave.open(out, "wb") as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype("<i2").tobytes())
    print(out, "%.1f s" % LEN)
