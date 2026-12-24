# Cuts a promo video: an edit is a list of shots, words and panels (see edits.py). Everything is drawn here: no After Effects, no stock, no generated pictures.
# python -I cut.py <edit> <folder with the takes> <score.wav> <out.mp4>          (Blender's python has numpy)
import os, sys, hashlib, subprocess, concurrent.futures as cf
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
FF = os.path.expandvars(r"%LOCALAPPDATA%\Medal\recorder-2641.2933.1\ffmpeg7.exe")
FONTS = os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\version-f4c79f07a7ec40d0\content\fonts")
COMIC, SANS = "Bangers-Regular.ttf", "BuilderSans-ExtraBold.otf"
FPS = 30
def run(a, **k): return subprocess.run([FF, "-hide_banner", "-nostdin", "-v", "error", "-y"] + a, check=True, **k)
# ---- shots
def cover(sw, sh, W, H, z0, z1, k, ax, ay, punch): # filters: fill W x H, zoom z0>z1 over k frames, looking at ax, ay; punch is a jolt on the first frames
    f = max(W / sw, H / sh); z = f"({z0}+{z1 - z0}*n/{max(k, 1)}+{punch}*exp(-n/2.2))"; sk = 90 * punch
    return (f"scale=w='2*ceil({sw * f / 2:.3f}*{z})':h='2*ceil({sh * f / 2:.3f}*{z})':eval=frame:flags=bicubic:in_range=full:out_range=limited,"
            f"crop={W}:{H}:'clip((iw-{W})*{ax}+{sk}*exp(-n/3)*sin(n*2.3),0,iw-{W})':'clip((ih-{H})*{ay}+{sk}*exp(-n/3)*cos(n*2.9),0,ih-{H})',setsar=1")
SIZES = {}
def size(p):
    if p not in SIZES:
        e = subprocess.run([FF, "-hide_banner", "-i", p], capture_output=True, text=True).stderr; import re
        m = re.search(r" (\d{3,4})x(\d{3,4})[ ,]", e); SIZES[p] = (int(m[1]), int(m[2]))
    return SIZES[p]
def clip(src, k, W, H, o, out, at=0.0):
    sw, sh = size(src); sp = o.get("speed", 1); z0, z1 = o.get("zoom", (1.02, 1.06)); ax, ay = o.get("at", (.5, .5))
    v = f"setpts=(PTS-STARTPTS)/{sp},fps={FPS}," + cover(sw, sh, W, H, z0, z1, k, ax, ay, o.get("punch", 0)) + f",tpad=stop_mode=clone:stop_duration=1,trim=end_frame={k},setpts=PTS-STARTPTS"
    if o.get("flash"): v += ",fade=t=in:s=0:n=7:color=white"
    if o.get("fadein"): v += f",fade=t=in:s=0:n={o['fadein']}"
    if o.get("fadeout"): v += f",fade=t=out:s={k - o['fadeout']}:n={o['fadeout']}"
    run(["-ss", str(at), "-t", str(k / FPS * sp + .5), "-i", src, "-map", "0:v:0", "-vf", v + ",format=yuv420p", "-an", "-c:v", "libx264", "-preset", "ultrafast", "-crf", "8", "-r", str(FPS), out])
def shot(job):
    i, s, k, W, H, takes, tmp = job; key = hashlib.md5(repr((s, k, W, H)).encode()).hexdigest()[:12]; out = f"{tmp}/{key}.mp4" # a shot that hasn't changed isn't cut again
    if os.path.exists(out + ".ok"): return out
    if s["take"] is None: run(["-f", "lavfi", "-i", f"color=c={s.get('color', 'black')}:s={W}x{H}:r={FPS}", "-frames:v", str(k), "-vf", "format=yuv420p", "-c:v", "libx264", "-preset", "ultrafast", "-crf", "8", out])
    elif isinstance(s["take"], list): # a strip of the page: panels side by side, each dropped in on its beat
        n = len(s["take"]); g = 14; pw = (W - g * (n + 1)) // n // 2 * 2; ph = H - 2 * g; ins, fl = [], []
        for j, (t, at, o) in enumerate(s["take"]):
            p = f"{tmp}/{key}_{j}.mp4"; d = int(round(j * s["every"] * FPS)); clip(f"{takes}/{t}.mp4", k - d, pw, ph, {"punch": .10, **o}, p, at); ins += ["-i", p]
            y = f"{g}-if(lt(t-{d / FPS:.4f},.1),(1-(t-{d / FPS:.4f})/.1)*{ph}*{1 if j % 2 else -1}*-1,0)"
            fl.append(f"[{j}:v]setpts=PTS+{d}/{FPS}/TB[p{j}];[b{j}][p{j}]overlay=x={g + j * (pw + g)}:y='{y}':eof_action=pass:enable='gte(t,{d / FPS - .001:.4f})'[b{j + 1}]")
        run(ins + ["-filter_complex", f"color=c={s.get('color', 'white')}:s={W}x{H}:r={FPS}[b0];" + ";".join(fl), "-map", f"[b{n}]", "-frames:v", str(k), "-c:v", "libx264", "-preset", "ultrafast", "-crf", "8", "-pix_fmt", "yuv420p", out])
    else: clip(f"{takes}/{s['take']}.mp4", k, W, H, s, out, s["from"])
    open(out + ".ok", "w").close(); return out
# ---- lettering: a mask from the font, coloured here. Three drawings of every word, swapped while it stands, as a comic's lines boil
def mask(text, font, px, border, rot):
    w = int(len(text) * px * .75 + 6 * border + px); h = int(px * 1.5 + 6 * border); d = int(np.hypot(w, h) * abs(np.sin(rot)) + h) // 2 * 2 + 4; w = w // 2 * 2
    esc = text.replace("\\", "\\\\").replace("'", "’").replace(":", "\\:").replace("%", "\\%").replace(",", "\\,")
    # ffmpeg cuts a leaning last letter off where the next would begin: so a dot is written a good way after it, and wiped
    dot = f"drawtext=fontfile={font}:text='{esc}       .':fontsize={px}:fontcolor=white:borderw={border}:bordercolor=white:x={px // 2 + 3 * border}:y=(h-lh)/2"
    v = dot + (f",rotate={rot}:bilinear=1:c=black" if rot else ""); w += int(px * 2.6) // 2 * 2
    b = run(["-f", "lavfi", "-i", f"color=c=black:s={w}x{d}", "-frames:v", "1", "-vf", v + ",format=gray", "-f", "rawvideo", "-"], capture_output=True, cwd=FONTS).stdout
    m = np.frombuffer(b, np.uint8).reshape(d, w).astype(np.float32) / 255; on = np.where(m.max(0) > .02)[0]; gaps = np.where(np.diff(on) > px * .7)[0]
    m = m[:, on[0]:on[gaps[-1]] + 1]; return m if m.shape[1] % 2 == 0 else np.pad(m, ((0, 0), (0, 1)))
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32)
WORDS = {}
def word(text, font, px, fill, ring, ink, rot): # (picture, alpha), trimmed. ring: the light line round a dark colour; ink: the black one round that
    key = (text, font, px, fill, ring, ink, rot)
    if key not in WORDS:
        layers = []
        if ink: layers.append((mask(text, font, px, ring + ink, rot), rgb("0A0A0A")))
        if ring: layers.append((mask(text, font, px, ring, rot), rgb("FFFFFF")))
        layers.append((mask(text, font, px, 0, rot), rgb(fill)))
        h, w = max(l[0].shape[0] for l in layers), max(l[0].shape[1] for l in layers); pic = np.zeros((h, w, 3), np.float32); al = np.zeros((h, w), np.float32)
        for m, c in layers:
            y, x = (h - m.shape[0]) // 2, (w - m.shape[1]) // 2; m = np.pad(m, ((y, h - m.shape[0] - y), (x, w - m.shape[1] - x))); pic = pic * (1 - m[..., None]) + c * m[..., None]; al = al + m * (1 - al)
        ys, xs = np.where(al.max(1) > 0)[0], np.where(al.max(0) > 0)[0]; WORDS[key] = pic[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1], al[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1, None]
    return WORDS[key]
def stamp(f, pic, al, cx, cy, a=1.0):
    h, w = al.shape[:2]; y, x = int(cy - h / 2), int(cx - w / 2); y0, x0, y1, x1 = max(y, 0), max(x, 0), min(y + h, f.shape[0]), min(x + w, f.shape[1])
    if y1 <= y0 or x1 <= x0: return
    p, m, r = pic[y0 - y:y1 - y, x0 - x:x1 - x], al[y0 - y:y1 - y, x0 - x:x1 - x] * a, f[y0:y1, x0:x1]; f[y0:y1, x0:x1] = (r * (1 - m) + p * m).astype(np.uint8) if pic is not None else r
POP = (1.55, 1.18, .94, 1.03)
def say(f, n, w, W, H): # one line of lettering, n frames after it came
    left = w["frames"] - n; px = w["px"]; rot = w.get("rot", 0.0); a = 1.0; cx, cy = w["x"] * W, w["y"] * H
    if w["style"] == "pop":
        s = POP[n] if n < len(POP) else 1; b = (n // 5) % 3; r = round(rot + (0, .010, -.008)[b], 4); cx += (0, 2, -1)[b]; cy += (0, -1, 2)[b]
        pic, al = word(w["text"], COMIC, int(px * s), w["fill"], w.get("ring", 0), w.get("ink", max(4, px // 14)), r)
    elif w["style"] == "cap": pic, al = word(w["text"], SANS, px, w["fill"], 0, w.get("ink", max(3, px // 11)), 0) # as typed on a phone
    else: # quiet: small capitals that come and go
        a = min(1, n / 8, left / 8); pic, al = word(w["text"], COMIC, px, w["fill"], 0, 3, 0)
    stamp(f, pic, al, cx, cy, a)
def tile(f, ch, dark, cx, cy, s, rot): # a letter of the title, on its card, as the game's own title has them
    k = (ch, dark, s, round(rot, 3))
    if k not in WORDS:
        m = mask(ch, COMIC, int(s * .86), 0, rot); on = np.where(m.max(1) > .02)[0]; m = m[on[0]:on[-1] + 1]; d = int(s * 1.5); yy, xx = np.mgrid[0:d, 0:d] - d / 2; u, v = xx * np.cos(rot) + yy * np.sin(rot), -xx * np.sin(rot) + yy * np.cos(rot); r = np.maximum(abs(u), abs(v))
        al = np.clip(s / 2 - r + .5, 0, 1); rim = np.clip(r - (s / 2 - s * .035) + .5, 0, 1); lo, hi = np.float32(12), np.float32(246)
        g = np.where(True, lo if dark else hi, 0) * (1 - rim) + (hi if dark else lo) * rim; M = np.zeros((d, d), np.float32); h, w = min(d, m.shape[0]), min(d, m.shape[1])
        M[(d - h) // 2:(d - h) // 2 + h, (d - w) // 2:(d - w) // 2 + w] = m[(m.shape[0] - h) // 2:(m.shape[0] - h) // 2 + h, (m.shape[1] - w) // 2:(m.shape[1] - w) // 2 + w]
        g = g * (1 - M) + (hi if dark else lo) * M; WORDS[k] = np.repeat(g[..., None], 3, 2).astype(np.float32), al[..., None].astype(np.float32)
    stamp(f, *WORDS[k], cx, cy)
def title(f, n, w, W, H):
    s = w["px"]
    for i, ch in enumerate("SUPABURB"):
        m = n - int(round(i * w["every"] * FPS))
        if m < 0: continue
        z = POP[m] if m < len(POP) else 1; b = ((n // 5) + i) % 3; tile(f, ch, i % 2 == 1, w["x"] * W + (i - 3.5) * s * 1.02, w["y"] * H + (0, 5, -7, 3, -4, 7, -2, 6)[i] * s / 150, int(s * z), (-.05, .04, -.03, .05, -.04, .03, -.05, .04)[i] + (0, .012, -.010)[b])
def main(name, takes, score, out):
    import edits
    e = edits.EDITS[name]; W, H = e["size"]; tmp = os.path.join(os.path.dirname(out), "_" + name.split("-")[0]); os.makedirs(tmp, exist_ok=True)
    jobs, dims, t = [], [], 0.0
    for i, s in enumerate(e["shots"]): k = int(round((t + s["sec"]) * FPS)) - int(round(t * FPS)); jobs.append((i, s, k, W, H, takes, tmp)); dims += [s.get("dim", 0)] * k; t += s["sec"]
    with cf.ThreadPoolExecutor(3) as ex: parts = list(ex.map(shot, jobs))
    open(f"{tmp}/{name}.txt", "w").write("".join(f"file '{os.path.basename(p)}'\n" for p in parts)); total = int(round(t * FPS))
    words = [{**w, "a": int(round(w["t"] * FPS)), "frames": int(round(w["sec"] * FPS))} for w in e["words"]]; bars = e.get("bars", [])
    rd = subprocess.Popen([FF, "-v", "error", "-f", "concat", "-safe", "0", "-i", f"{tmp}/{name}.txt", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    wr = subprocess.Popen([FF, "-hide_banner", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", score, "-map", "0:v", "-map", "1:a", "-af", "loudnorm=I=-14:TP=-1.5:LRA=14,aresample=48000,alimiter=limit=0.70:level=0:attack=2:release=60",
        "-vf", "scale=out_color_matrix=bt709:out_range=limited", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-maxrate", "16M", "-bufsize", "28M", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "256k", "-aac_tns", "0", "-shortest", "-movflags", "+faststart", out], stdin=subprocess.PIPE)
    for n in range(total):
        b = rd.stdout.read(W * H * 3)
        if len(b) < W * H * 3: print("short at", n, "of", total); break
        f = np.frombuffer(b, np.uint8).reshape(H, W, 3).copy(); sec = n / FPS
        if dims[n]: f = (f * np.float32(dims[n])).astype(np.uint8) # darkened, for the lettering on top
        for a, z, h in bars: # the cinema's shape, for the parts that hold their breath; it opens in a fifth of a second
            k = np.clip((sec - a) / .5, 0, 1) if a else 1; k *= np.clip((z - sec) / .13, 0, 1); q = int(h * H * k)
            if q: f[:q] = 0; f[-q:] = 0
        for w in words:
            if w["a"] <= n < w["a"] + w["frames"]: (title if w["style"] == "title" else say)(f, n - w["a"], w, W, H)
        wr.stdin.write(f.tobytes())
    wr.stdin.close(); wr.wait(); rd.wait(); print(out, "%.1f s, %.1f MB" % (total / FPS, os.path.getsize(out) / 1e6))
if __name__ == "__main__": main(*sys.argv[1:5])
