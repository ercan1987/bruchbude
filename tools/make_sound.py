"""Erzeugt alle Klänge und die Musik nach assets/sfx. Braucht numpy und ffmpeg."""
import numpy as np, subprocess, os, wave
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); R = 32000; rng = np.random.default_rng(4)
T = lambda d: np.arange(int(R * d)) / R
env = lambda t, a, d: np.minimum(t / a, 1) * np.exp(-t / d)
sine = lambda f, t: np.sin(2 * np.pi * np.cumsum(np.broadcast_to(f, t.shape)) / R)
def lp(x, f):
    X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X / (1 + (q / f) ** 4), len(x))
def bp(x, a, b): return lp(x, b) - lp(x, a)
def save(n, x, ogg=False, gain=.8):
    x = x / max(1e-9, np.abs(x).max()) * gain; f = f"/tmp/{n}.wav"
    w = wave.open(f, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes()); w.close()
    if ogg: subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f, "-c:a", "libvorbis", "-q:a", "4", f"assets/sfx/{n}.ogg"], check=True)
    else: os.replace(f, f"assets/sfx/{n}.wav") if os.stat("/tmp").st_dev == os.stat("assets").st_dev else subprocess.run(["cp", f, f"assets/sfx/{n}.wav"], check=True)
def put(a, x, s):
    i = int(s * R); m = min(len(x), len(a) - i)
    if m > 0: a[i:i + m] += x[:m]
t = T(.09); save("schritt", bp(rng.normal(size=len(t)), 200, 1400) * env(t, .003, .018), gain=.35)
t = T(.5); save("beute", sine(1318, t) * env(t, .003, .09) + np.roll(sine(1976, t) * env(t, .003, .14), int(.07 * R)))
t = T(1.6); n = rng.normal(size=len(t)); save("bumm", lp(n, 420) * env(t, .004, .35) * 3 + sine(90 * np.exp(-t * 3) + 32, t) * env(t, .003, .4) * 1.4 + bp(n, 900, 5000) * env(t, .002, .07))
t = T(.12); save("klick", bp(rng.normal(size=len(t)), 1500, 6000) * env(t, .001, .008) + sine(720, t) * env(t, .001, .02) * .5, gain=.5)
t = T(1.0); save("auf", (sine(98, t) + .5 * sine(196, t)) * env(t, .02, .3) + np.roll(sine(784, t) * env(t, .002, .25) * .5, int(.25 * R)) + bp(rng.normal(size=len(t)), 300, 900) * env(t, .1, .2) * .3)
t = T(.34); f = 430 + 160 * np.sin(np.pi * np.minimum(t / .2, 1)); q = np.sign(sine(f, t)) * .6 + sine(f * 2, t); save("ente", bp(q, 500, 2600) * env(t, .01, .1))
t = T(.4); save("wand", lp(rng.normal(size=len(t)), 700) * env(t, .002, .05) * 2 + sine(150 * np.exp(-t * 4) + 60, t) * env(t, .002, .09) * 2)
t = T(.6); save("deckel", bp(rng.normal(size=len(t)), 300, 2200) * np.sin(np.pi * np.minimum(t / .6, 1)) ** 2 + sine(300 + 500 * t, t) * .15 * np.sin(np.pi * t / .6), gain=.5)
t = T(.45); save("pfiff", sine(1900 + 160 * np.sign(np.sin(t * 150)), t) * np.minimum(1, t / .02) * np.minimum(1, (.45 - t) / .05), gain=.5)
t = T(.3); save("hm", (sine(330 + 220 * t / .3, t) + .4 * sine(660 + 440 * t / .3, t)) * np.sin(np.pi * t / .3), gain=.45)
t = T(2.0); f = 640 + 200 * np.sign(np.sin(2 * np.pi * t * 1.0)); save("sirene", lp(np.sign(sine(f, t)) * .5 + sine(f, t), 1800), True, .4)
t = T(1.0); save("glocke", sum(sine(k * 1180, t) / k for k in (1, 2.76, 5.4)) * (np.exp(-((t * 14) % 1) * 3)), True, .35)
t = T(.7); save("plopp", sine(240 + 900 * np.exp(-t * 26), t) * env(t, .002, .05))
t = T(1.2); save("motor", lp(np.sign(sine(60 + 90 * t, t)) + rng.normal(size=len(t)) * .3, 700) * np.minimum(1, t / .1) * np.minimum(1, (1.2 - t) / .4))
a = np.zeros(int(R * 2.2))
for i, f in enumerate([523, 659, 784, 1047, 784, 1047]): t = T(.6); put(a, (sine(f, t) + .4 * sine(f * 2, t) + .3 * sine(f / 2, t)) * env(t, .005, .16), i * .13)
save("sieg", a)
a = np.zeros(int(R * 1.8))
for i, f in enumerate([392, 370, 349, 262]): t = T(.8); put(a, lp(np.sign(sine(f + 6 * np.sin(t * 30), t)), 1400) * env(t, .01, .22), i * .26)
save("pech", a)
# ---------- Musik: Zupfbass, Schnipsen, Vibraphon ----------
def bass(f, d=.42): t = T(d); return (sine(f, t) + .45 * sine(2 * f, t) + .2 * sine(3 * f, t)) * env(t, .004, .17)
def vib(f, d=1.3): t = T(d); return (sine(f, t) + .25 * sine(4 * f, t) * np.exp(-t * 9)) * env(t, .003, .4) * (1 + .3 * np.sin(2 * np.pi * 5.5 * t))
def snap(): t = T(.12); return bp(rng.normal(size=len(t)), 1700, 4200) * env(t, .001, .016) * 2.2
def hat(): t = T(.05); return bp(rng.normal(size=len(t)), 6000, 13000) * env(t, .001, .009) * 1.6
def kick(): t = T(.25); return sine(150 * np.exp(-t * 28) + 46, t) * env(t, .002, .09) * 1.8
def brush(): t = T(.2); return bp(rng.normal(size=len(t)), 900, 7000) * env(t, .004, .045)
def horn(f, d=.3): t = T(d); return lp(np.sign(sine(f, t)) + np.sign(sine(f * 1.006, t)), 1700) * np.minimum(1, t / .02) * np.minimum(1, np.maximum(0, d - t) / .06) * .35
m = lambda n: 440 * 2 ** ((n - 69) / 12)
def song(bpm, bars, hot):
    b = 60 / bpm; L = int(R * b * 4 * bars); a = np.zeros(L + R * 2); sw = .66
    P = [[38, 41, 45, 44], [43, 46, 50, 48], [38, 41, 45, 47], [45, 44, 43, 40]]
    for k in range(bars):
        p = P[k % 4]; z = k * 4 * b
        for i in range(4):
            put(a, bass(m(p[i])) * .95, z + i * b)
            if (k * 4 + i) % 3 == 2 or hot: put(a, bass(m(p[i] + (12 if hot else 1)), .2) * .45, z + (i + sw) * b)
            if i % 2: put(a, snap() * .5, z + i * b)
            put(a, hat() * .22, z + i * b); put(a, hat() * .15, z + (i + sw) * b)
            if hot: put(a, kick(), z + i * b); put(a, brush() * .5, z + (i + .5) * b)
        mel = [[(0, 74), (.66, 77), (1.66, 81)], [(2, 79), (2.66, 77), (3, 74)], [(0, 74), (.66, 77), (1.66, 80), (2.66, 81)], [(1, 76), (2, 73)]][k % 4] if (k // 4) % 2 == 0 or hot else [[(2.66, 86)], [], [(1.66, 84), (2, 81)], []][k % 4]
        for s, n in mel: put(a, vib(m(n)) * .33, z + s * b)
        if hot:
            for s in ((0, .66) if k % 2 else (1.66, 3)): 
                for n in (62, 65, 69): put(a, horn(m(n + (5 if k % 4 == 1 else 0))), z + s * b)
    a[:len(a) - L] += a[L:]; return a[:L]
save("schleichen", song(104, 8, False), True, .6); save("jagd", song(156, 8, True), True, .6)
# ---------- Fahrt: schnelles Blech mit Offbeat. Bude: gemütliches Zupfen und Pfeifen ----------
def snare(): t = T(.18); return (bp(rng.normal(size=len(t)), 700, 6500) * env(t, .001, .05) + sine(190, t) * env(t, .001, .04) * .6) * 1.5
def chop(f, d=.11): t = T(d); return lp(np.sign(sine(f, t)) * .6 + sine(f * 2, t), 2600) * env(t, .003, .05) * .5
def brass(f, d): t = T(d); return lp(np.sign(sine(f * (1 + .004 * np.sin(2 * np.pi * 5.5 * t)), t)) + .6 * np.sign(sine(f * .5, t)), 2300) * np.minimum(1, t / .015) * np.minimum(1, np.maximum(0, d - t) / .05) * .42
def pfeife(f, d): t = T(d); return (sine(f * (1 + .006 * np.sin(2 * np.pi * 5 * t) * np.minimum(1, t / .2)), t) + bp(rng.normal(size=len(t)), f * .9, f * 1.1) * .25) * np.minimum(1, t / .04) * np.minimum(1, np.maximum(0, d - t) / .08)
def zupf(f, d=.9): t = T(d); return (sine(f, t) + .5 * sine(2 * f, t) * np.exp(-t * 6) + .25 * sine(3 * f, t) * np.exp(-t * 10)) * env(t, .003, .2)
def rund(a, L): a[:len(a) - L] += a[L:]; return a[:L]
def fahrt(bpm=174):
    b = 60 / bpm; C = [("d", 38, (62, 65, 69)), ("d", 38, (62, 65, 69)), ("g", 43, (62, 67, 70)), ("a", 45, (61, 64, 69)), ("d", 38, (62, 65, 69)), ("f", 41, (60, 65, 69)), ("g", 43, (62, 67, 70)), ("a", 45, (61, 64, 67))] * 2
    M = [[(0, 74, .5), (.5, 74, .5), (1, 77, .5), (1.5, 81, 1.2), (3, 79, .5), (3.5, 77, .5)], [(0, 76, .5), (.5, 77, .5), (1, 74, 1.5), (3, 69, .9)], [(0, 70, .5), (.5, 74, .5), (1, 79, 1.0), (2.5, 77, .5), (3, 74, .9)], [(0, 73, .5), (.5, 76, .5), (1, 81, 2.2)],
         [(0, 81, .5), (.5, 81, .5), (1, 77, .5), (1.5, 74, 1.2), (3, 77, .5), (3.5, 79, .5)], [(0, 81, 1.0), (1, 84, .5), (1.5, 81, 1.0), (3, 77, .9)], [(0, 82, .5), (.5, 81, .5), (1, 79, .5), (1.5, 77, .5), (2, 76, .5), (2.5, 74, .5), (3, 73, .9)], [(0, 74, 1.0), (1.5, 69, .5), (2, 74, 1.6)]]
    L = int(R * b * 4 * len(C)); a = np.zeros(L + R * 2)
    for k, (_, w, ch) in enumerate(C):
        z = k * 4 * b
        for i in range(8): put(a, bass(m(w + (0, 0, 7, 7, 12, 12, 7, 5)[i]), .3) * .85, z + i * b / 2)
        for i in range(4):
            put(a, kick() * (1 if i % 2 == 0 else .45), z + i * b); put(a, hat() * .3, z + i * b); put(a, hat() * .22, z + (i + .5) * b)
            if i % 2: put(a, snare() * .55, z + i * b)
            for n in ch: put(a, chop(m(n)) * .7, z + (i + .5) * b)
        if k % 8 == 7: [put(a, snare() * (.25 + .1 * i), z + (2.5 + i * .25) * b) for i in range(6)]
        for s, n, d in M[k % 8]:
            put(a, brass(m(n), d * b * .92) * (.75 if k < 8 else .55), z + s * b)
            if k >= 8: put(a, vib(m(n + 12)) * .2, z + s * b); put(a, brass(m(n - (5 if n % 12 in (2, 9) else 4)), d * b * .92) * .35, z + s * b)
    return rund(a, L)
def bude(bpm=98):
    b = 60 / bpm; C = [(48, (60, 64, 67, 72)), (45, (57, 60, 64, 69)), (41, (57, 60, 65, 69)), (43, (55, 59, 62, 67))] * 2 + [(41, (57, 60, 65, 69)), (43, (55, 59, 62, 67)), (48, (60, 64, 67, 72)), (43, (55, 59, 62, 65))]
    M = {0: [(0, 79, 1), (1, 76, .5), (1.5, 79, .5), (2, 84, 1.8)], 1: [(0, 83, .5), (.5, 81, .5), (1, 79, 1), (2, 76, 1.8)], 2: [(0, 77, 1), (1, 76, .5), (1.5, 77, .5), (2, 81, 1.8)], 3: [(0, 79, 2.6)], 6: [(0, 81, 1), (1, 79, .5), (1.5, 77, .5), (2, 76, 1), (3, 77, .8)], 7: [(0, 74, 2.4)], 8: [(0, 81, 1), (1, 81, .5), (1.5, 79, .5), (2, 77, 1.8)], 9: [(0, 83, 1), (1, 81, .5), (1.5, 79, .5), (2, 86, 1.8)], 10: [(0, 84, 2.8)]}
    L = int(R * b * 4 * len(C)); a = np.zeros(L + R * 2)
    for k, (w, ch) in enumerate(C):
        z = k * 4 * b; put(a, bass(m(w), .6) * .8, z); put(a, bass(m(w + 7), .5) * .6, z + 2 * b)
        for i, j in enumerate((0, 2, 1, 3, 2, 1, 3, 2)): put(a, zupf(m(ch[j])) * (.42 if i % 2 == 0 else .3), z + (i // 2 + (.62 if i % 2 else 0)) * b)
        for i in range(4): put(a, hat() * .14, z + (i + .62) * b); put(a, snap() * .3, z + i * b) if i % 2 else None
        for s, n, d in M.get(k, []): put(a, pfeife(m(n), d * b * .95) * .3, z + s * b)
    return rund(a, L)
save("fahrt", fahrt(), True, .62); save("bude", bude(), True, .55)
