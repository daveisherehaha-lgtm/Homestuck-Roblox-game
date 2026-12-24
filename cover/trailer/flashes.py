# Does the preview video strobe? The rule for photosensitive viewers: no more than three flashes in any second on a quarter of the picture.
# ffmpeg -i video.mp4 -vf "scale=16:9:flags=area,format=gray" -f rawvideo luma.raw   then   python -I flashes.py luma.raw   (Blender's python has numpy; 30 pictures a second, or say how many as the last word)
import sys
import numpy as np
FPS = int(sys.argv[2]) if len(sys.argv) > 2 else 30
def check(v, name):
    L = (v.reshape(-1, 144).astype(float) / 255) ** 2.2 # a flash is a pair of opposite changes of 10% or more, the darker of the two under .8
    m = np.zeros(L.shape)
    for c in range(144):
        x = L[:, c]; lo = hi = x[0]; d = 0
        for i in range(1, len(x)):
            if d >= 0: hi = max(hi, x[i])
            if d <= 0: lo = min(lo, x[i])
            if d >= 0 and hi - x[i] >= .1 and x[i] < .8: m[i, c] = 1; d = -1; lo = x[i]
            elif d <= 0 and x[i] - lo >= .1 and lo < .8: m[i, c] = 1; d = 1; hi = x[i]
    w = np.array([(m[max(0, i - FPS + 1):i + 1].sum(0) > 6).mean() for i in range(len(L))])
    print(name, "changes", int(m.sum()), "| worst share of the picture %.2f at %.1f s" % (w.max(), w.argmax() / FPS), "| over the limit at", sorted(set(np.round(np.where(w >= .25)[0] / FPS, 1).tolist())))
s = np.zeros((60, 144), np.uint8); s[(np.arange(60) // 3) % 2 == 0] = 255
check(s, "a made-up strobe (has to fail):"); check(np.fromfile(sys.argv[1], np.uint8), "the video:")
