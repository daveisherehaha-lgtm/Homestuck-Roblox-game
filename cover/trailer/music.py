# The preview video's music, made from nothing but SUPABURB's own eight notes (shared/Hangout THEME). Original: no samples, nobody else's tune.
# Blender's python has numpy: "C:/Program Files/Blender Foundation/Blender 5.1/5.1/python/bin/python.exe" -I music.py out.wav
import sys, wave
import numpy as np
SR, LEN = 44100, 52.8
N = int(SR * LEN)
rng = np.random.default_rng(413)
BUS = {k: np.zeros((N, 2)) for k in ("music", "drums", "fx")}
THEME = [0, 3, 7, 10, 12, 15, 14, 19]
BAR = 1.6 # 150 bpm: a cut is always on a beat (0.4) of it
def hz(s): return 261.626 * 2 ** (s / 12)
def put(bus, t, sig, vol=1.0, pan=0.0):
    i = int(t * SR)
    if i >= N: return
    sig = sig[: N - i]
    BUS[bus][i:i + len(sig), 0] += sig * vol * np.cos((pan + 1) * np.pi / 4) * 1.414
    BUS[bus][i:i + len(sig), 1] += sig * vol * np.sin((pan + 1) * np.pi / 4) * 1.414
def env(n, a, d, hold=0.0): # attack, then dies away with time constant d after hold seconds
    t = np.arange(n) / SR
    e = np.minimum(t / max(a, 1e-4), 1) * np.where(t < hold, 1, np.exp(-(t - hold) / d))
    k = min(n, 300); e[-k:] *= np.linspace(1, 0, k)
    return e
def tone(f, dur, kind="saw", bright=6000, detune=0.0):
    t = np.arange(int(dur * SR)) / SR
    out = np.zeros(len(t))
    for d in ([-detune, 0, detune] if detune else [0]):
        g = f * 2 ** (d / 1200); ph = rng.random() * 6.28 if detune else 0
        k = 1
        while g * k < min(bright * 2.2, 16000) and k < 40:
            a = 1 / k * np.exp(-(g * k / bright) ** 2)
            if kind == "square": a = a if k % 2 else 0
            if a: out += a * np.sin(2 * np.pi * g * k * t + ph * k)
            k += 1
    return out / (3 if detune else 1) * (1.4 if detune else 1)
def bell(f, dur):
    t = np.arange(int(dur * SR)) / SR
    return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t / d) for m, a, d in ((1, 1, .9), (2.0, .45, .5), (3.01, .22, .25), (5.4, .1, .09)))
def noise(dur): return rng.standard_normal(int(dur * SR))
def band(x, lo, hi):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(X * (1 / (1 + (lo / np.maximum(f, 1)) ** 4)) * (1 / (1 + (f / hi) ** 4)), len(x))
# ---- drums
def kick():
    t = np.arange(int(.34 * SR)) / SR
    return np.tanh(2.2 * np.sin(2 * np.pi * (48 * t + 150 * .035 * (1 - np.exp(-t / .035)))) * np.exp(-t / .13)) + .25 * band(noise(.34), 2000, 9000) * np.exp(-t / .006)
def snare():
    t = np.arange(int(.3 * SR)) / SR
    return .9 * band(noise(.3), 900, 9000) * np.exp(-t / .075) + .6 * np.sin(2 * np.pi * 195 * t) * np.exp(-t / .05)
def hat(d): t = np.arange(int(.2 * SR)) / SR; return band(noise(.2), 7000, 16000) * np.exp(-t / d)
K, SN, HC, HO = kick(), snare(), hat(.018), hat(.07)
kicks = []
def boom(t, v=1.0):
    x = np.arange(int(1.8 * SR)) / SR
    put("fx", t, np.tanh(2 * np.sin(2 * np.pi * (34 * x + 70 * .12 * (1 - np.exp(-x / .12)))) * np.exp(-x / .5)), .62 * v)
    put("fx", t, band(noise(1.8), 300, 7000) * np.exp(-x / .33), .20 * v)
def whoosh(t_end, dur=.45, v=1.0, pan=0): # arrives at t_end
    n = noise(dur); x = np.linspace(0, 1, len(n))
    s = band(n, 500, 2500) * (1 - x) + band(n, 1500, 9000) * x
    put("fx", t_end - dur, s * x ** 2.4, .32 * v, pan)
def riser(t0, t1):
    n = noise(t1 - t0); x = np.linspace(0, 1, len(n)); tt = np.arange(len(n)) / SR
    put("fx", t0, band(n, 1500, 12000) * x ** 2, .22)
    put("fx", t0, np.sin(2 * np.pi * np.cumsum(180 * 2 ** (x * 3)) / SR) * x ** 2, .13)
    k = t0
    while k < t1 - .01: # the roll gets twice as fast in its second half
        put("drums", k, SN, .12 + .42 * (k - t0) / (t1 - t0)); k += .2 if k < (t0 + t1) / 2 else .1
# ---- harmony: Cm, Ab, Bb, G. The theme bends to each
CH = [(-24, [0, 3, 7, 10], THEME), (-28, [-4, 0, 3, 7], [-4, 0, 3, 7, 8, 12, 10, 15]), (-26, [-2, 2, 5, 9], [-2, 2, 5, 9, 10, 14, 12, 17]), (-29, [-5, -1, 2, 5], [-5, -1, 2, 5, 7, 11, 14, 19])]
def pad(t, dur, ch, v, bright=1500):
    for i, s in enumerate(CH[ch][1]):
        x = tone(hz(s - (12 if i == 0 else 0)), dur, "saw", bright, 11); n = len(x)
        e = np.minimum(np.linspace(0, dur / .25, n), 1) * np.minimum(np.linspace(dur / .25, 0, n), 1)
        put("music", t, x * e, v, (-.6, .6, -.25, .25)[i])
def bass(t, ch, bars=1.0):
    root = CH[ch][0]
    for k in range(int(bars * 8)):
        x = tone(hz(root + (12 if k % 4 == 3 else 0)), .19, "saw", 900) + .8 * np.sin(2 * np.pi * hz(root) * np.arange(int(.19 * SR)) / SR)
        put("music", t + k * .2, np.tanh(1.4 * x * env(len(x), .004, .12, .06)), .30)
def lead(t, notes, v=.2, up=12, step=.2, fat=True):
    for i, s in enumerate(notes):
        long = step * (2.2 if i == len(notes) - 1 else 1.05)
        x = tone(hz(s + up), long, "saw" if fat else "square", 5200, 9 if fat else 0)
        x = x * env(len(x), .004, .22, .09)
        put("music", t + i * step, x, v, .12)
        put("music", t + i * step + .3, x, v * .28, -.7); put("music", t + i * step + .6, x, v * .12, .7)
def arp(t, ch, v=.075, up=12, bars=1.0):
    c = CH[ch][1]
    for k in range(int(bars * 16)):
        s = c[(k * 3) % 4] + 12 * ((k // 4) % 2) + up
        x = tone(hz(s), .1, "square", 4200); put("music", t + k * .1, x * env(len(x), .002, .05), v, .7 * (-1) ** k)
def chime(t, notes, step, v=.26, up=12):
    for i, s in enumerate(notes):
        b = bell(hz(s + up), 2.4); put("music", t + i * step, b, v, -.35 + .1 * i); put("music", t + i * step + .4, b, v * .3, .5)
def beat(t0, bars, hard=False):
    for q in range(int(bars * 4)):
        t = t0 + q * .4
        put("drums", t, K, .85); kicks.append(t)
        if q % 2: put("drums", t, SN, .5)
        for h in range(4): put("drums", t + h * .1, HO if h == 2 else HC, .22 if h == 2 else .11, .25)
        if hard and q % 4 == 3: put("drums", t + .3, SN, .3); put("drums", t + .2, K, .5)
# ---- the arrangement
chime(0, THEME, .4); pad(0, 3.2, 0, .055); pad(3.2, 1.6, 1, .06); chime(3.2, CH[1][2][:8], .2, .2) # the lobby
pad(4.8, 1.6, 2, .07, 2200); pad(6.4, 1.6, 3, .08, 3000); arp(4.8, 2, .05); arp(6.4, 3, .075); chime(4.8, CH[2][2], .2, .16); riser(5.2, 8.0)
MEL = [THEME, CH[1][2], CH[2][2], CH[3][2]]
ANS = [[19, 15, 12, 15, 14, 12, 10, 7], [15, 12, 8, 12, 10, 8, 7, 3], [17, 14, 10, 14, 12, 10, 9, 5], [19, 14, 11, 14, 17, 14, 11, 7]]
def drop(t0, bars, hard):
    b = 0
    while b < bars:
        n = min(1, bars - b); ch = b % 4; t = t0 + b * BAR
        beat(t, n, hard); bass(t, ch, n); pad(t, BAR * n, ch, .05, 3200); arp(t, ch, .06, 12 if b < 8 else 24, n)
        notes = (MEL if (b // 4) % 2 == 0 else ANS)[ch][: int(8 * n)]
        lead(t, notes, .19)
        if hard: lead(t, notes, .09, 24, .2, False)
        b += 1
drop(8.0, 13, False)
pad(28.8, 3.2, 0, .075, 1300); pad(32.0, 3.2, 1, .085, 1900); pad(35.2, .8, 3, .11, 3500) # the moons, and waking up
chime(28.8, THEME, .4, .3); chime(32.0, CH[1][2], .2, .2); riser(33.0, 36.0)
drop(36.0, 7.5, True)
pad(48.0, 4.8, 0, .085, 1800); chime(48.0, THEME, .2, .3); chime(49.8, [24], .2, .36); chime(49.8, [0, 12], .01, .22) # the cover
# ---- what happens on screen
for t in (8.0, 36.0, 48.0): boom(t, 1.25)
for t in (9.6, 12.8, 16.0, 19.2, 22.4, 24.8, 27.2): boom(t, .55) # a name
for t in (12.0, 15.2, 18.4, 21.6, 24.0, 26.4, 28.8, 30.4, 32.0): whoosh(t, .4, .8, .3) # a new place
for t in (4.8, 48.0): whoosh(t, .8, 1.1)
for t in (33.6, 38.4, 40.8, 41.6, 42.4, 44.0): boom(t, .8)
# ---- the mix: everything makes room for the kick
duck = np.ones(N)
for t in kicks:
    i = int(t * SR); n = min(int(.26 * SR), N - i); duck[i:i + n] = np.minimum(duck[i:i + n], .42 + .58 * np.linspace(0, 1, n) ** .8)
mix = BUS["music"] * duck[:, None] * 1.15 + BUS["drums"] * .82 + BUS["fx"] * .9
room = np.zeros_like(mix); dry = BUS["music"] + .25 * BUS["fx"]
for d, g in ((.031, .16), (.047, .14), (.073, .11), (.113, .08), (.171, .05)):
    k = int(d * SR); room[k:, 0] += dry[:-k, 1] * g; room[k:, 1] += dry[:-k, 0] * g
mix = mix + room
level = np.interp(np.arange(N) / SR, [0, 4.8, 7.9, 8.0, 28.7, 28.9, 35.9, 36.0, 48.0, 48.1, LEN], [.5, .58, .8, .92, .92, .55, .85, 1, 1, .8, .8]) # quiet, loud, quiet, louder
mix = mix * level[:, None]
mix = np.tanh(mix / np.percentile(np.abs(mix), 99.9) * .85)
fade = np.ones(N); f = int(1.6 * SR); fade[-f:] = np.linspace(1, 0, f) ** 1.5
mix = mix * fade[:, None] * .89 / np.abs(mix).max()
with wave.open(sys.argv[1], "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype("<i2").tobytes())
print("peak %.2f rms %.3f" % (np.abs(mix).max(), np.sqrt((mix ** 2).mean())))
