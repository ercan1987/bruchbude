#!/usr/bin/env python3
"""Webversion ohne Godot bauen: tauscht in docs/index.pck Skripte und Shader aus.

web/packen.py                  -> docs/ aktualisieren
web/packen.py --test bruch DIR -> Testversion nach DIR, startet tests/bruch.tscn (Name muss fünf Zeichen haben)

Klänge, Schriften, Projekteinstellungen und main.tscn kommen fertig aus dem alten Paket. Wer daran etwas ändert, braucht web/bauen.sh.
"""
import hashlib, pathlib, re, shutil, struct, sys
R = pathlib.Path(__file__).resolve().parent.parent
D = R / "docs"

def read(b):
    base, o = struct.unpack("<QQ", b[24:40]); out = {}
    n, = struct.unpack("<I", b[o:o + 4]); o += 4
    for _ in range(n):
        l, = struct.unpack("<I", b[o:o + 4]); p = b[o + 4:o + 4 + l].rstrip(b"\0").decode(); o += 4 + l
        off, size = struct.unpack("<QQ", b[o:o + 16]); o += 36; out[p] = b[base + off:base + off + size]
    return out

def write(head, files):
    head = bytearray(head[:112]); body = b""; ent = []
    for p in sorted(files):
        d = files[p]; body += b"\0" * (-len(body) % 16); ent.append((p, len(body), d)); body += d
    body += b"\0" * (-len(body) % 16); head[32:40] = struct.pack("<Q", 112 + len(body)); t = struct.pack("<I", len(ent))
    for p, off, d in ent:
        q = p.encode(); q += b"\0" * (-len(q) % 4); t += struct.pack("<I", len(q)) + q + struct.pack("<QQ", off, len(d)) + hashlib.md5(d).digest() + struct.pack("<I", 0)
    return bytes(head) + body + t

def main():
    test = sys.argv[2] if len(sys.argv) > 2 and sys.argv[1] == "--test" else None
    old = (D / "index.pck").read_bytes(); f = read(old)
    f = {p: d for p, d in f.items() if not p.startswith(("scripts/", "shaders/", "tests/"))}
    dirs = ["scripts", "shaders"] + (["tests"] if test else []); classes = []
    for s in dirs:
        for q in sorted((R / s).rglob("*")):
            if q.suffix not in (".gd", ".gdshader", ".tscn"): continue
            p = q.relative_to(R).as_posix(); f[p] = q.read_bytes(); src = q.read_text()
            c = re.search(r"^class_name (\w+)", src, re.M); e = re.search(r"^extends (\w+)", src, re.M)
            if q.suffix == ".gd" and c: classes.append((c[1], e[1], p))
    for q in sorted((R / "assets/sfx").glob("*.ogg")):   # neue Musik, die Godot noch nie importiert hat
        p = q.relative_to(R).as_posix()
        if p + ".import" not in f: f[p] = q.read_bytes()
    f[".godot/global_script_class_cache.cfg"] = ("list=[" + ", ".join('{\n"base": &"%s",\n"class": &"%s",\n"icon": "",\n"is_abstract": false,\n"is_tool": false,\n"language": &"GDScript",\n"path": "res://%s"\n}' % (e, c, p) for c, e, p in sorted(classes)) + "]\n").encode()
    to = D
    if test:
        to = pathlib.Path(sys.argv[3]); to.mkdir(parents=True, exist_ok=True); a, b = b"res://scenes/main.tscn", b"res://tests/%s.tscn" % test.encode(); assert len(a) == len(b); assert a in f["project.binary"]
        f["project.binary"] = f["project.binary"].replace(a, b)
        for q in D.iterdir():
            if q.name not in ("index.pck", "index.html") and not (to / q.name).exists(): (to / q.name).symlink_to(q)
    new = write(old, f); assert read(new) == f; (to / "index.pck").write_bytes(new)
    h = re.sub(r'"index\.pck":\d+', '"index.pck":%d' % len(new), (D / "index.html").read_text())
    if test: h = h.replace('"args":[]', '"args":["--","--test"%s]' % "".join(',"%s"' % x for x in sys.argv[4:]))
    (to / "index.html").write_text(h); print("Paket: %d Dateien, %.0f kB" % (len(f), len(new) / 1e3))
main()
