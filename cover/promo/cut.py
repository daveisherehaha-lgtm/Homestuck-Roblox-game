# Cuts a film: an edit (edits.py) is a list of shots, silences and cards. 24 pictures a second, graded, a little grain. Nothing is written over a picture.
# python -I cut.py <edit> <folder with the takes> <score.wav> <out.mp4> [ending]          (Blender's python has numpy)
import os, sys, re, hashlib, subprocess, concurrent.futures as cf
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
FF = os.path.expandvars(r"%LOCALAPPDATA%\Medal\recorder-2641.2933.1\ffmpeg7.exe")
FONTS = os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\version-f4c79f07a7ec40d0\content\fonts")
FPS = 24
ENC = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "10", "-pix_fmt", "yuv420p", "-r", str(FPS)]
def run(a, **k): return subprocess.run([FF, "-hide_banner", "-nostdin", "-v", "error", "-y"] + a, check=True, **k)
def offsets(takes): return {l.split()[0]: float(l.split()[1]) for l in open(f"{takes}/offsets.txt") if len(l.split()) == 2 and l.split()[1] != "none"}
# ---- the look: what each place leans to, then the same print for all of them
LAND = {"night": "colorbalance=rs=-.02:bs=.03:rh=.03:bh=-.03", "fire": "colorbalance=rs=.02:bs=-.01:rh=.04:bh=-.05", "sun": "colorbalance=rs=.02:bs=.02:rh=.05:bh=-.06",
    "snow": "colorbalance=gs=.01:bs=.02:rh=.02", "gold": "colorchannelmixer=rr=.98:gr=.15:gg=.92:br=.03"}
def look(o, W, H):
    h = o.get("h", H); v = LAND[o.get("land", "night")] + f",eq=contrast={o.get('con', 1.05)}:saturation={o.get('sat', .88)}:gamma={o.get('gam', 1.15)},curves=all='0/0 0.10/0.085 0.5/0.51 0.85/0.85 1/0.95'"
    v = f"{v},format=gbrp,split[a][b];[b]curves=all='0/0 0.55/0 1/1',gblur=sigma=26[c];[a][c]blend=all_mode=screen:all_opacity=0.45,vignette=PI/5.2,noise=alls=5:allf=t"
    return v
def size(p): m = re.search(r" (\d{3,4})x(\d{3,4})[ ,]", subprocess.run([FF, "-hide_banner", "-i", p], capture_output=True, text=True).stderr); return int(m[1]), int(m[2])
def shot(job):
    s, k, W, H, BAR, takes, tmp, off, ending = job; out = f"{tmp}/{hashlib.md5(repr((s, k, W, H, BAR, LAND[s.get('land', 'night')], (ending, TITLE) if s.get('title') else 0, VERSION)).encode()).hexdigest()[:14]}.mp4" # a shot that hasn't changed isn't cut again
    if os.path.exists(out): return out
    done, out = out, f"{out[:-4]}-{os.getpid()}.part.mp4"
    PH = H - 2 * BAR
    if s.get("title") or s.get("card"): letters(s, k, W, H, out, ending)
    elif s.get("black"): run(["-f", "lavfi", "-i", f"color=c=black:s={W}x{H}:r={FPS}", "-frames:v", str(k)] + ENC + [out])
    else:
        src = f"{takes}/{s['take']}.mp4"; sw, sh = size(src); sp = s.get("speed", 1); z0, z1 = s.get("zoom", (1.0, 1.0)); ax, ay = s.get("at", (.5, .5)); f = max(W / sw, PH / sh)
        z = f"({z0}+{z1 - z0}*n/{max(k, 1)})"; jolt = 26 * s.get("jolt", 0)
        t = "minterpolate=fps=24:mi_mode=mci:mc_mode=obmc:me_mode=bilat:mb_size=16:search_param=16:scd=none" if s.get("smooth", 1) == 1 else "minterpolate=fps=24:mi_mode=blend" if s.get("smooth") == "blend" else "null"; first = "null" if s.get("smooth", 1) else "fps=24" # the pictures between are made last, of what is left after cropping
        v = f"setpts=(PTS-STARTPTS)/{sp},{first},scale=w='2*ceil({sw * f / 2:.3f}*{z})':h='2*ceil({sh * f / 2:.3f}*{z})':eval=frame:flags=lanczos,"
        v += f"crop={W}:{PH}:'clip((iw-{W})*{ax}+{jolt}*exp(-n/3)*sin(n*2.3),0,iw-{W})':'clip((ih-{PH})*{ay}+{jolt}*exp(-n/3)*cos(n*2.9),0,ih-{PH})',setsar=1,{t}," + (f"tmix=frames={s['soft']}," if s.get('soft') else '') + look(s, W, PH) # soft: this many pictures run together, for a burst of light that flickers
        v += f",tpad=stop_mode=clone:stop_duration=1,trim=end_frame={k},setpts=PTS-STARTPTS"
        for n, d, c in (("in", s.get("fadein"), "black"), ("in", s.get("flash"), "white")):
            if d: v += f",fade=t=in:s=0:n={d}:color={c}"
        if s.get("fadeout"): v += f",fade=t=out:s={k - s['fadeout']}:n={s['fadeout']}:color={s.get('to', 'black')}"
        if BAR: v += f",pad={W}:{H}:0:{BAR}:black"
        run(["-ss", f"{max(0, off[s['take']] + s['from']):.3f}", "-t", f"{k / FPS * sp + .4:.3f}", "-i", src, "-map", "0:v:0", "-vf", v + ",format=yuv420p", "-an"] + ENC + [out])
    os.replace(out, done); return done
VERSION, TITLE = 6, 2
# ---- lettering: thin letters set wide apart, which drift a little further apart while they stand
def glyph(ch, font, px):
    d = int(px * 2.2) // 2 * 2; b = run(["-f", "lavfi", "-i", f"color=c=black:s={d}x{d}", "-frames:v", "1", "-vf", f"drawtext=fontfile={font}:text='{ch}':fontsize={px}:fontcolor=white:x={px // 2}:y={px // 2}-ascent+{px},format=gray", "-f", "rawvideo", "-"], capture_output=True, cwd=FONTS).stdout
    m = np.frombuffer(b, np.uint8).reshape(d, d).astype(np.float32) / 255; on = np.where(m.max(0) > .02)[0]
    return m[:, on[0]:on[-1] + 1] if len(on) else None
GL = {}
def line(W, H, text, font, px, track, cy): # one line as a mask, drawn at twice the size so that it can move by less than a pixel
    q = 2; g = []
    for ch in text:
        if (ch, font, px) not in GL: GL[ch, font, px] = glyph({"’": "’"}.get(ch, ch), font, px * q) if ch != " " else None
        g.append(GL[ch, font, px])
    w = [px * q * .28 if m is None else m.shape[1] for m in g]; w = [a - px * q * {"PA": .15, "AB": .05}.get(text[i:i + 2], 0) for i, a in enumerate(w)]; total = sum(w) + track * q * (len(g) - 1); x = W * q / 2 - total / 2; h = g[0].shape[0]; M = np.zeros((h, W * q), np.float32)
    for m, a in zip(g, w):
        if m is not None:
            i = int(np.floor(x)); f = x - i; p = np.pad(m, ((0, 0), (0, 1))) * (1 - f) + np.pad(m, ((0, 0), (1, 0))) * f; j0, j1 = max(i, 0), min(i + p.shape[1], W * q); M[:, j0:j1] = np.maximum(M[:, j0:j1], p[:, j0 - i:j1 - i])
        x += a + track * q
    M = M[: h // 2 * 2].reshape(h // 2, 2, W, 2).mean((1, 3)); y = int(cy - px); F = np.zeros((H, W), np.float32); F[y:y + M.shape[0]] = M[: H - y]; return F
def soft(m, r): # a blur, worked out at a quarter of the size
    h, w = m.shape[0] // 4, m.shape[1] // 4; a = blur(m.reshape(h, 4, w, 4).mean((1, 3)), r / 4); y, x = (np.arange(h * 4) + .5) / 4 - .5, (np.arange(w * 4) + .5) / 4 - .5; j, i = np.clip(y.astype(int), 0, h - 2), np.clip(x.astype(int), 0, w - 2); v = np.float32(y - j)[:, None]; u = np.float32(x - i)[None]
    b = a[j] * (1 - v) + a[j + 1] * v; return b[:, i] * (1 - u) + b[:, i + 1] * u
def blur(m, r):
    s = np.fft.rfft2(m); fy, fx = np.fft.fftfreq(m.shape[0])[:, None], np.fft.rfftfreq(m.shape[1])[None]; return np.fft.irfft2(s * np.exp(-2 * (np.pi * r) ** 2 * (fx ** 2 + fy ** 2)), m.shape)
def ease(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)
def letters(s, k, W, H, out, ending): # only the strip with the letters in it is worked out; the rest is black, with the same grain
    wr = subprocess.Popen([FF, "-hide_banner", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=limited"] + ENC + [out], stdin=subprocess.PIPE)
    r = np.random.default_rng(413); tall = H > W; title = s.get("title"); sec = k / FPS; mid = int(H * (.47 if title else .5)); half = (420 if title else 80) // 4 * 4; Y = min(max(mid - half, 0), H - 2 * half); B = 2 * half; cy = mid - Y; ink = np.float32
    yy, xx = np.mgrid[0:B, 0:W].astype(ink); grain = [r.standard_normal((H, W, 1), ink) * 1.7 for _ in range(5)]; col = np.arange(W, dtype=ink)[None]
    if title:
        px, tr = (84, 20) if tall else (124, 58); hz = np.exp(-(((xx - W / 2) / (W * .42)) ** 2 + ((yy - cy) / (H * (.07 if tall else .14))) ** 2)); D = np.stack([r.uniform(0, W, 70), r.uniform(B * .2, B * .8, 70), r.uniform(.3, 1, 70), r.uniform(0, 7, 70)], 1); M5 = "Montserrat-Medium.ttf"
        end = line(W, B, ending, M5, 27 if tall else 26, 11 if tall else 14, cy + (112 if tall else 138)); by = line(W, B, "A HOMESTUCK FAN GAME", M5, 17 if tall else 16, 5 if tall else 6, cy + (190 if tall else 226)) + line(W, B, "HOMESTUCK IS BY ANDREW HUSSIE", M5, 17 if tall else 16, 5 if tall else 6, cy + (222 if tall else 256))
    for n in range(k):
        t = n / FPS; gone = ink(1 - ease((t - sec + .8) / .7))
        if title:
            m = line(W, B, "SUPABURB", M5, px, tr + 1.5 * t, cy); on = ink(ease(t / .9)); sw = np.exp(-((col - W * (-.15 + 1.4 * ease((t - .5) / 2.6))) / (W * .07)) ** 2)
            f = m * (.80 + .35 * sw) * on; gl = soft(m * (.35 + 1.2 * sw), 16) * ink(1.3 * on + 1.6 * np.exp(-t / .5)); fire = ink(1.1 * np.exp(-t / .35))
            C = np.stack([f + gl * .42 + hz * (.035 * on + .20 * fire), f * .98 + gl * .62 + hz * (.055 * on + .28 * fire), f * .96 + gl + hz * (.11 * on + .42 * fire)], 2)
            for x, y, b, p in D: # dust in the light
                i, j = int(y - 5 * t * b) % (B - 2), int(x + 7 * t * np.sin(p)) % (W - 2); a = .32 * b * on * hz[i, j] * (.6 + .4 * np.sin(p + t * 1.7)); C[i:i + 2, j:j + 2] += a * np.float32([.7, .85, 1])
            C += (end * ink(.82 * ease((t - s.get("end", 1.8)) / .8)) + by * ink(.42 * ease((t - s.get("end", 1.8) - 1.2) / .8)))[..., None]
        else:
            m = line(W, B, s["card"], "Montserrat-Medium.ttf", s.get("px", 34), s.get("track", 22) + 1.1 * t, cy + 8); C = ((m * .88 + soft(m, 9) * .35) * ink(ease(t / .7)))[..., None] * np.float32([.95, .98, 1.0])
        P = np.roll(grain[n % 5], (n * 37 % H, n * 91 % W), (0, 1)).repeat(3, 2); P[Y:Y + B] += np.clip(C * gone, 0, 1) * 245; wr.stdin.write(np.clip(P, 0, 255).astype(np.uint8).tobytes())
    wr.stdin.close(); wr.wait()
def main(name, takes, score, out, ending="COMING SOON TO ROBLOX"):
    import edits
    e = edits.EDITS[name]; W, H = e["size"]; tmp = os.environ.get("CUTS") or os.path.join(os.path.dirname(out), "_cuts"); os.makedirs(tmp, exist_ok=True); off = offsets(takes); jobs, t = [], 0.0
    for s in e["shots"]: jobs.append((s, int(round((t + s["sec"]) * FPS)) - int(round(t * FPS)), W, H, e.get("bar", 0), takes, tmp, off, ending)); t += s["sec"]
    with cf.ThreadPoolExecutor(int(os.environ.get("N", 3))) as ex: parts = list(ex.map(shot, jobs))
    lst = f"{tmp}/{name}{len(ending)}.txt"; open(lst, "w").write("".join(f"file '{os.path.basename(p)}'\n" for p in parts))
    if score == "-": print(name, "shots cut, %.1f s" % t); return
    run(["-f", "concat", "-safe", "0", "-i", lst, "-i", score, "-map", "0:v", "-map", "1:a", "-af", "loudnorm=I=-15:TP=-1.5:LRA=20,aresample=48000,alimiter=limit=0.72:level=0:attack=3:release=90",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-maxrate", "18M", "-bufsize", "30M", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "256k", "-aac_tns", "0", "-t", f"{t:.3f}", "-movflags", "+faststart", out])
    print(out, "%.1f s, %.1f MB" % (t, os.path.getsize(out) / 1e6))
if __name__ == "__main__": main(*sys.argv[1:])
