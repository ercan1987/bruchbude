class_name OrtLevel
extends City
## Gebäude aus dem Baukasten: Räume, Türen, Fallen, Möbel und Beute entstehen aus dem Levelplan. Gleiche Nummer, gleiches Haus
const THEMEN := {
	"juwelier": {"namen": ["Juwelier Protzig", "Glitzer & Söhne", "Brillant-Brigitte"], "wand": "ead8c0", "innen": "7a4a86", "boden": [["6b4a7a", "5b3a63"], ["f6efe0", "e4d3c0"]], "dach": "5b3a63", "schild": "8a4a9a", "deko": ["vitrine", "vitrine", "tresen", "saeule"], "beute": ["kette", "krone", "sack", "vase"], "haupt": "stein", "wappen": "stein", "licht": 0},
	"kaufhaus": {"namen": ["Kaufhaus Krempel", "Ramsch & Rabatz", "Schnäppchen-Schorsch"], "wand": "f5d58a", "innen": "d9825f", "boden": [["f6efe0", "f0dcc0"], ["e0b48c", "d6a67c"]], "dach": "c23f30", "schild": "c23f30", "deko": ["regal", "regal", "kiste", "tresen"], "beute": ["vase", "bild", "sack", "kerze"], "haupt": "stein", "wappen": "sack", "licht": 0},
	"schloss": {"namen": ["Schloss Angeberstein", "Burg Bröckel", "Villa Etepetete"], "wand": "cfc7b8", "innen": "8f7a68", "boden": [["8a8f98", "7c818b"], ["a8623f", "97563a"]], "dach": "3b4a86", "schild": "3b4a86", "deko": ["ritter", "kamin", "schrank", "saeule"], "beute": ["krone", "kerze", "helm", "bild"], "haupt": "nase", "wappen": "krone", "licht": 2},
	"labor": {"namen": ["Labor Dr. Knall", "Institut für Quatsch", "Schlaubergerei"], "wand": "e2ecee", "innen": "6fa3ad", "boden": [["e8f2f2", "d3e4e6"], ["9fc4c4", "8db4b6"]], "dach": "1c8c86", "schild": "1c8c86", "deko": ["kessel", "schreibtisch", "schrank", "kessel"], "beute": ["sack", "vase", "gold"], "haupt": "rezept", "wappen": "kessel", "licht": 1},
	"spielzeug": {"namen": ["Spielzeug Quietsch", "Puppen-Paul", "Bauklotz & Töchter"], "wand": "a5dcc2", "innen": "e8705c", "boden": [["ffe9b0", "ffdc8c"], ["bfe4f2", "a9d6e8"]], "dach": "e8574a", "schild": "e8574a", "deko": ["regal", "bauklotz", "kiste", "bauklotz"], "beute": ["sack", "helm", "krone"], "haupt": "ei", "wappen": "ente", "licht": 0},
	"baeckerei": {"namen": ["Bäckerei Krümel", "Torten-Torsten", "Backhaus Mehlig"], "wand": "f3c6a8", "innen": "b9794f", "boden": [["f6e6cf", "ecd5b4"], ["d9a873", "cc9a64"]], "dach": "8a4a2c", "schild": "b06a2c", "deko": ["ofen", "tresen", "regal", "ofen"], "beute": ["sack", "kerze", "gold"], "haupt": "rezept", "wappen": "keks", "licht": 0},
	"post": {"namen": ["Postamt Schnarch", "Paketzentrum Weg", "Briefe & Beulen"], "wand": "f7c65a", "innen": "5f6a7a", "boden": [["d8d2c4", "cbc4b4"], ["9aa7b5", "8b98a7"]], "dach": "3f77c4", "schild": "3f77c4", "deko": ["kiste", "regal", "schreibtisch", "kiste"], "beute": ["sack", "bild", "gold"], "haupt": "stein", "wappen": "brief", "licht": 0},
	"amt": {"namen": ["Finanzamt Fies", "Amt für Ämter", "Behörde Nr. 7"], "wand": "c3ccd4", "innen": "6f7f92", "boden": [["b9c4c9", "aab6bc"], ["8f5e7c", "7d4f6c"]], "dach": "5f6a7a", "schild": "5f6a7a", "deko": ["schreibtisch", "schrank", "schreibtisch", "pflanze"], "beute": ["sack", "sack", "gold", "bild"], "haupt": "klo", "wappen": "muenze", "licht": 1},
	"eisdiele": {"namen": ["Eisdiele Brrr", "Eiscafé Zitter", "Kühlhaus Klapper"], "wand": "f5b8c8", "innen": "7fb8d8", "boden": [["fff6f0", "f5d5dc"], ["d3eef7", "bfe2ef"]], "dach": "e8709a", "schild": "e8709a", "deko": ["truhe", "tresen", "tisch", "truhe"], "beute": ["fisch", "sack", "vase"], "haupt": "ei", "wappen": "stieleis", "licht": 0},
	"zoohandel": {"namen": ["Zoohandlung Zausel", "Tierheim Trubel", "Flossen & Federn"], "wand": "b5d69a", "innen": "9a6a45", "boden": [["e8dcb4", "dccd9e"], ["b0cf94", "a2c286"]], "dach": "2f7d58", "schild": "2f7d58", "deko": ["kaefig", "kiste", "regal", "kaefig"], "beute": ["fisch", "banane", "sack"], "haupt": "ei", "wappen": "pinguin", "licht": 0},
	"hotel": {"namen": ["Hotel Nix", "Pension Schnorchel", "Grand Hotel Teuer"], "wand": "f0a878", "innen": "7a4a72", "boden": [["8f5e7c", "7d4f6c"], ["f6efe0", "8fcfc4"]], "dach": "7a4a72", "schild": "7a4a72", "deko": ["bett", "sofa", "schrank", "tisch"], "beute": ["kette", "kerze", "bild"], "haupt": "klo", "wappen": "klo", "licht": 1},
	"fabrik": {"namen": ["Dosenwerk Dengel", "Schraubenfabrik Locker", "Knopffabrik Zwirn"], "wand": "d99a78", "innen": "8a5a44", "boden": [["c9c3b6", "bcb5a7"], ["9aa0a8", "8d939c"]], "dach": "8a4a2c", "schild": "8a4a2c", "deko": ["kessel", "ofen", "kiste", "schrank"], "beute": ["gold", "sack", "helm"], "haupt": "rezept", "wappen": "zahnrad", "licht": 1},
	"museum": {"namen": ["Sockenmuseum", "Museum für Löcher", "Galerie Klecks"], "wand": "f0cfc6", "innen": "b0506e", "boden": [["5b3a63", "68466f"], ["f6efe0", "e4b9bd"]], "dach": "b0506e", "schild": "b0506e", "deko": ["vitrine", "saeule", "ritter", "vitrine"], "beute": ["bild", "vase", "helm"], "haupt": "nase", "wappen": "nase", "licht": 0}}
## Möbel: Breite, Tiefe, verdeckt die Sicht
const MOEBEL := {"vitrine": [1.2, .9, false], "tresen": [2.8, .9, false], "saeule": [.9, .9, true], "regal": [2.2, .6, true], "kiste": [1.3, 1.0, false], "ritter": [.9, .8, false], "kamin": [2.2, .7, true], "schrank": [1.5, .7, true], "kessel": [1.4, 1.3, true], "schreibtisch": [1.9, 1.0, false], "bauklotz": [1.5, .9, true], "ofen": [1.8, 1.0, true], "pflanze": [.8, .8, false], "truhe": [2.2, .9, false], "tisch": [1.5, 1.2, false], "kaefig": [1.4, .9, false], "bett": [1.5, 2.1, false], "sofa": [2.2, .9, false]}
var p := {}
var r := RandomNumberGenerator.new()
var th := {}
var xs: Array[float] = []
var zs: Array[float] = []
var cols := 2
var reihen := 1
var raeume: Array[Dictionary] = []    # rect, mitte, tresor, eis, band
var kanten: Array[Dictionary] = []    # a, b (-1 = draußen), typ, at, lx, w
var tresor := -1
var laser: Array[Dictionary] = []
var stempel: Array[Dictionary] = []
var baender: Array = []               # [Rect2, Richtung, Material]
var strom := 0.0
var _t := 0.0

## Gegenseite: Man spielt Wache oder Polizei
func gegen() -> bool: return p.get("linie", 0) > 0
static func neu(plan: Dictionary) -> OrtLevel: var o := OrtLevel.new(); o.p = plan; o._planen(); return o

# ---------- Grundriss ----------
func _planen() -> void:
	r.seed = p.saat; th = THEMEN[p.thema]; cols = p.raeume[0]; reihen = p.raeume[1]; extra = false; wh = 2.8
	var b: Array[float] = []; var su := .5; for i in cols: b.append(snappedf(r.randf_range(5.5, 7.5) if cols < 4 else r.randf_range(5.5, 6.5), .5)); su += b[-1]
	var x := clampf(snappedf(22 - su / 2 + r.randf_range(-3, 3), .5), 6.0, 38.0 - su); for i in cols + 1: xs.append(x); if i < cols: x += b[i]
	var ti: Array[float] = []; var st := .5; for i in reihen: ti.append(snappedf([r.randf_range(7, 8), r.randf_range(5.5, 6.5), 5.0][reihen - 1], .5)); st += ti[-1]
	var z := 18.0 - st; for i in reihen + 1: zs.append(z); if i < reihen: z += ti[i]
	haus = Rect2(xs[0], zs[0], su, st); mitte = Vector3(xs[0] + su / 2, 0, zs[0] + st / 2); forbid = [Rect2(xs[0] + .5, zs[0] + .5, su - 1, st - 1)]
	for q in reihen: for c in cols: var re := Rect2(xs[c] + .5, zs[q] + .5, xs[c + 1] - xs[c] - .5, zs[q + 1] - zs[q] - .5); raeume.append({"rect": re, "mitte": Vector3(re.get_center().x, 0, re.get_center().y), "eis": false, "nr": raeume.size()})
	# Tresorraum in einer hinteren Ecke, bei einer Reihe an einem Ende
	if p.haupt != "": tresor = 0 if r.randf() < .5 else cols - 1
	_verbinden(); _eingaenge()
	var links := r.randf() < .5; auto = Vector3(clampf(xs[0] + 1.6 if links else xs[-1] - 1.4, 4, 40), 0, 22); start = auto + Vector3(2.4 if links else -2.4, 0, -1.8)
	var rein: Dictionary = kanten.filter(func(e: Dictionary) -> bool: return e.a == -1)[0]; pfeil = rein.at + Vector3(0, 3.2, 0)
	werkzeug = {}; var n: int = p.n
	if n >= 2: werkzeug["ente"] = 2
	if p.zahl.hund: werkzeug["wurst"] = 2 + int(p.zahl.hund)
	if n >= 4: werkzeug["seife"] = 2
	if n >= 6: werkzeug["dyn"] = 1 + int(p.h > .4) + int(p.h > .7)
	if n >= 3 and p.zahl.wache > 2: werkzeug["wand"] = 1
	var licht: int = th.licht if r.randf() < .7 else r.randi() % 3
	match licht:
		1: amb = Color(.98, .86, .86); sonne = Color("ffc890"); himmel = Color("4a3550")
		2: amb = Color(.56, .60, .94); sonne = Color("8fa4ff"); himmel = Color("12253a")
	kappe = {th.wand: th.dach, th.innen: "f4e6cb"}; auftakt = Levels.neues(p)[4] if p.neu != "" else p.ziel.text; tipps = ["Leise gibt es einen dicken Bonus.", "Mit Seife stoppst du sogar die Schnellen.", "Schwere Beute macht dich langsam.", "Hechten befreit dich aus dem Griff."]
	stern2 = "Leer geräumt"
	var looks := [{"coat": "6b4a7a", "hatc": PLUM}, {"coat": "54616e", "hatc": "b0506e", "bart": "d9d3c8"}, {"coat": "3f6f5a", "hatc": "2a4a3a", "bart": "8a5a3c"}, {"coat": "7a4a3a", "hatc": "4a2a20"}]; wache = {"belt": "2a2a35", "hat": "kappe", "bart": "6b4030", "fat": 1.12, "nose": 1.2}; wache.merge(looks[r.randi() % 4], true)

func _verbinden() -> void:
	var paare := []; for i in raeume.size():
		if i % cols < cols - 1: paare.append([i, i + 1])
		if i / cols < reihen - 1: paare.append([i, i + cols])
	_mischen(paare); var gr := range(raeume.size()); var rest := []; var zum_tresor := []
	for e: Array in paare:
		if tresor in e: zum_tresor.append(e); continue
		if gr[e[0]] == gr[e[1]]: rest.append(e); continue
		var alt: int = gr[e[1]]; for i in gr.size(): if gr[i] == alt: gr[i] = gr[e[0]]
		_kante(e[0], e[1], "offen")
	# Ein paar Rundwege, damit man Wachen ausweichen kann
	for e: Array in rest: if r.randf() < .55: _kante(e[0], e[1], "offen")
	if zum_tresor.size(): var e: Array = zum_tresor[0]; _kante(e[0], e[1], "offen" if gegen() else "schluessel" if p.zahl.schluessel else "tresor" if p.n >= 3 else "offen")
	# Fallen in die Durchgänge
	var frei := kanten.filter(func(e: Dictionary) -> bool: return e.typ == "offen"); _mischen(frei); var arten := []; for i in p.zahl.laser: arten.append("laser")
	for i in p.zahl.stempel: arten.append("stempel")
	if p.n >= 12 and p.h > .3 and not gegen(): arten.append("tuer")
	_mischen(arten); for i in mini(arten.size(), maxi(1, frei.size() - (1 if frei.size() > 2 else 0))): if i < frei.size(): frei[i].typ = arten[i]
func _mischen(a: Array) -> void: for i in range(a.size() - 1, 0, -1): var j := r.randi() % (i + 1); var q: Variant = a[i]; a[i] = a[j]; a[j] = q
func _kante(a: int, b: int, typ: String) -> void:
	var w := 1.5 if typ in ["tresor", "schluessel", "tuer"] else 2.0; var ra: Rect2 = raeume[a].rect; var rb: Rect2 = raeume[b].rect; var lx := b - a == cols and not (cols == 1 and reihen == 1); if b == a + 1 and a / cols == b / cols: lx = false
	var at: Vector3
	if lx: at = Vector3(snappedf(clampf(ra.get_center().x + r.randf_range(-1.6, 1.6), ra.position.x + 1.2 + w / 2, ra.end.x - 1.2 - w / 2), .5) + (.25 if w == 1.5 else 0.0), 0, rb.position.y - .25)
	else: at = Vector3(rb.position.x - .25, 0, snappedf(clampf(ra.get_center().y + r.randf_range(-1.2, 1.2), ra.position.y + .8 + w / 2, ra.end.y - .8 - w / 2), .5) + (.25 if w == 1.5 else 0.0))
	kanten.append({"a": a, "b": b, "typ": typ, "at": at, "lx": lx, "w": w})
func _eingaenge() -> void:
	# Vorne immer einer, ab Level 3 noch einer hinten oder an der Seite
	var vorne := range((reihen - 1) * cols, reihen * cols).filter(func(i: int) -> bool: return i != tresor); var i: int = vorne[r.randi() % vorne.size()]; var typ := "offen" if p.n == 1 or p.art == "besuch" else "tuer"; _aussen(i, "s", typ)
	for mal in 0 if p.n < 3 else 2 if gegen() and raeume.size() >= 6 else 1:
		var o := []; for q in raeume.size():
			if q == tresor: continue
			if mal and q == kanten[-1].b: continue
			if q < cols and zs[0] > 1.4: o.append([q, "n"])
			if q % cols == 0 and q != i: o.append([q, "w"])
			if q % cols == cols - 1 and q != i: o.append([q, "o"])
		if o.size(): var e: Array = o[r.randi() % o.size()]; _aussen(e[0], e[1], typ if p.art == "besuch" else "tuer")
func _aussen(i: int, seite: String, typ: String) -> void:
	var re: Rect2 = raeume[i].rect; var w := 1.5; var lx := seite in ["n", "s"]; var at: Vector3
	if lx: at = Vector3(snappedf(re.get_center().x + r.randf_range(-1, 1), .5) + .25, 0, zs[-1] + .25 if seite == "s" else zs[0] + .25)
	else: at = Vector3(xs[0] + .25 if seite == "w" else xs[-1] + .25, 0, snappedf(re.get_center().y + r.randf_range(-.7, .7), .5) + .25)
	kanten.append({"a": -1, "b": i, "typ": typ, "at": at, "lx": lx, "w": w, "seite": seite})

# ---------- Bauen ----------
func _bau() -> void:
	platte("meer" if r.randf() < .5 else "park", ["e3d3b5", "dcd6c6", "d8cdb8"][r.randi() % 3]); var gr: String = ["b9c9a4", "cfd0c4", "a9cc86", "c9c3b6"][r.randi() % 4]; k.box(Vector3(22, .002, 7.6), Vector3(43.6, .02, 21.6), Kit.col(gr, .1), .02)
	_drumherum(); _boeden(); _waende(); _moebel(); _dach()
	for e in kanten: _oeffnung(e)
	_fallen(); _schacht(); _beute_hin(); _leute()
func _drumherum() -> void:
	var bunt := [PINK, SKY, MINT, "f5d58a", "f0b48a", "b9a2d0", CREAM]; var dach := ["c9563f", "4d7ea0", TEAL, "b8503c", "7a4a72", "a84b3b"]; var x := .4
	while x < 40:
		var w := snappedf(r.randf_range(4.2, 7), .5); w = minf(w, 43.6 - x); if w > 3: house(x, -3.6, x + w, -.4, r.randf_range(3, 5), bunt[r.randi() % 7], dach[r.randi() % 6], ["walm", "flach", "kuppel", "walm"][r.randi() % 4]); for i in 2: window(x + w * (.28 + .44 * i), 2.1, -.36, .8, 1.0)
		x += w + .5
	# Nachbarn links und rechts, wenn Platz ist
	for s: Array in [[.4, xs[0] - 3.0], [xs[-1] + 3.5, 43.6]]:
		var w: float = minf(s[1] - s[0], 8.0); if w < 3.4: continue
		var x0: float = s[0] if s[0] < 1 else 43.6 - w; var z0 := r.randf_range(7, 11); house(x0, snappedf(z0, .5), x0 + w, 17.5, r.randf_range(3, 4.6), bunt[r.randi() % 7], dach[r.randi() % 6], ["walm", "flach"][r.randi() % 2])
		for i in 2: window(x0 + w * (.3 + .4 * i), 1.9, 17.54, 1.0, 1.2)
		if z0 > 8.5: baum(x0 + w / 2, z0 - 3.4, 1.0)
	for i in 3: lamp(5 + i * 16.5 + r.randf_range(-1, 1), 20.55)
	for i in 3: bench(8.5 + i * 13.5, 28.9, PI)
	for i in 4: var q := r.randf_range(3, 41); if absf(q - auto.x) > 3: tub(q, 19.0, [TEAL, RED, MUST][i % 3]) if kanten.all(func(e: Dictionary) -> bool: return absf(e.at.x - q) > 1.8 or e.at.z < 17) else null

func _boeden() -> void:
	for i in raeume.size():
		var q: Rect2 = raeume[i].rect; var f: Array = th.boden[(i / cols + i) % 2]; if i == tresor: f = ["8796a8", "78889b"]
		if p.zahl.eis and i != tresor and raeume.filter(func(e: Dictionary) -> bool: return e.eis).size() < p.zahl.eis and (i % 2 == p.saat % 2 or raeume.size() < 4): raeume[i].eis = true
		if raeume[i].eis: k.box(Vector3(q.get_center().x, .014, q.get_center().y), Vector3(q.size.x, .03, q.size.y), Kit.col("dff3fa", .95), .01); for j in 4: k.cyl(Vector3(r.randf_range(q.position.x + 1, q.end.x - 1), .02, r.randf_range(q.position.y + 1, q.end.y - 1)), r.randf_range(.5, .95), .02, Kit.col("c4e6f2", .97), 16)
		else: var nx := roundi(q.size.x / 1.15); var nz := roundi(q.size.y / 1.15); for a in nx: for c in nz: k.box(Vector3(q.position.x + (a + .5) * q.size.x / nx, .012, q.position.y + (c + .5) * q.size.y / nz), Vector3(q.size.x / nx * .985, .03, q.size.y / nz * .985), Kit.col(f[(a + c) % 2], .55), .012)
	for e in kanten: k.box(e.at + Vector3(0, .013, 0), Vector3(e.w, .03, .54) if e.lx else Vector3(.54, .03, e.w), Kit.col("b98a55", .3), .01)

## Wandzug mit Lücken an den Öffnungen
func _zug(a: Vector2, b: Vector2, h: float, farbe: String, sink: float, deko: Array) -> void:
	var lx := b.x - a.x > b.y - a.y; var von := a.x if lx else a.y; var bis := b.x if lx else b.y; var quer := a.y if lx else a.x; var lue := []
	for e in kanten: if e.lx == lx and absf((e.at.z if lx else e.at.x) - .25 - quer) < .1: var m: float = e.at.x if lx else e.at.z; if m > von and m < bis: lue.append([m - e.w / 2, m + e.w / 2])
	lue.sort_custom(func(q: Array, w: Array) -> bool: return q[0] < w[0]); lue.append([bis, bis]); var s := von
	for l: Array in lue:
		var ln: float = l[0] - s
		if ln > .2: var t := maxi(1, roundi(ln / 2.7)); var de := []; for i in t: de.append(deko[r.randi() % deko.size()] if ln / t > 1.7 else ""); row(s, a.y, l[0], b.y, t, h, farbe, sink, de) if lx else row(a.x, s, b.x, l[0], t, h, farbe, sink, de)
		s = l[1]
func _waende() -> void:
	var x0 := xs[0]; var x1 := xs[-1]; var z0 := zs[0]; var z1 := zs[-1]; var w: String = th.wand; var i: String = th.innen
	_zug(Vector2(x0, z0), Vector2(x1 + .5, z0 + .5), wh, w, 0, ["", "", "fenster"]); _zug(Vector2(x0, z1), Vector2(x1 + .5, z1 + .5), wh, w, 1.8, ["fenster", "fenster", "", "riss"])
	_zug(Vector2(x0, z0 + .5), Vector2(x0 + .5, z1), wh, w, 0, ["", "fenster"]); _zug(Vector2(x1, z0 + .5), Vector2(x1 + .5, z1), wh, w, 1.8, ["fenster", "", "riss"])
	for q in range(1, reihen): for c in cols: _zug(Vector2(xs[c] + (.5 if c == 0 else 0.0), zs[q]), Vector2(xs[c + 1], zs[q] + .5), 1.15, i if tresor not in [(q - 1) * cols + c, q * cols + c] else "8796a8", 0, [""])
	for c in range(1, cols): for q in reihen: _zug(Vector2(xs[c], zs[q] + .5), Vector2(xs[c] + .5, zs[q + 1]), 1.15, i if tresor not in [q * cols + c, q * cols + c - 1] else "8796a8", 0, [""])

func _oeffnung(e: Dictionary) -> void:
	var a: Vector2; var b: Vector2; if e.lx: a = Vector2(e.at.x - e.w / 2, e.at.z - .25); b = Vector2(e.at.x + e.w / 2, e.at.z + .25)
	else: a = Vector2(e.at.x - .25, e.at.z - e.w / 2); b = Vector2(e.at.x + .25, e.at.z + e.w / 2)
	var id := "t%d" % kanten.find(e); var o := Vector3(0, 0, 1) if e.lx else Vector3(1, 0, 0)
	match str(e.typ):
		"tuer":
			if e.a == -1: tuer(id, a, b, th.schild, "Schloss knacken", 2.0 * p.schloss, "", 2.2); dinge[-1].r = 9.0
			else: tuer(id, a, b, WOOD, "Tür knacken", 1.5, "", 1.1); dinge[-1].r = 6.0
		"tresor", "schluessel":
			tuer(id, a, b, "a9b6c4", "Tresor knacken", 3.6 * p.schloss, "", 1.3); dinge[-1].icon = "tresor"; dinge[-1].r = 7.0
			if e.typ == "schluessel": dinge[-1].braucht = "schluessel"; dinge[-1].time = .5; dinge[-1].label = "Aufschließen"; dinge[-1].icon = "dietrich"
			k.box(e.at + Vector3(0, .02, 0) - o * 1.0, Vector3(1.5, .02, .8) if e.lx else Vector3(.8, .02, 1.5), Kit.col(MUST, .4), .005)
		"laser": var v := Vector3(e.w / 2, 0, 0) if e.lx else Vector3(0, 0, e.w / 2); _laser(e.at - v, e.at + v, r.randf() * 3.9)
		"stempel": _stempel(e.at, e.lx, r.randf() * 3.2)

# ---------- Möbel ----------
func _belegt(q: Rect2, i: int) -> bool:
	for e in kanten:
		if e.a != i and e.b != i: continue
		if q.grow(.05).intersects(Rect2(e.at.x - e.w / 2 - .3, e.at.z - 1.7, e.w + .6, 3.4) if e.lx else Rect2(e.at.x - 1.7, e.at.z - e.w / 2 - .3, 3.4, e.w + .6)): return true
	return false
func _moebel() -> void:
	for i in raeume.size():
		var q: Rect2 = raeume[i].rect; var arten: Array = th.deko if i != tresor else ["schrank", "schrank"]; var x := q.position.x + .15
		if p.zahl.band > baender.size() and i != tresor and q.size.x > 5 and not raeume[i].eis: _band(Rect2(q.position.x, snappedf(q.get_center().y - .75, .5), q.size.x, 1.5), Vector2(1 if r.randf() < .5 else -1, 0)); raeume[i].band = true
		while x < q.end.x - .8:
			var a: String = arten[r.randi() % arten.size()]; var m: Array = MOEBEL[a]
			if x + m[0] > q.end.x - .1: x += .5; continue
			var f := Rect2(x, q.position.y, m[0], m[1]); if _belegt(f, i) or r.randf() < .22 or (raeume[i].has("band") and m[1] > 1.1): x += .5; continue
			_stell(a, f.get_center().x, q.position.y + m[1] / 2 + .05, 0.0); x += m[0] + r.randf_range(.1, .5)
		# An den Seiten nur Niedriges
		for s: float in [-1, 1]:
			var a: String = arten[r.randi() % arten.size()]; var m: Array = MOEBEL[a]; if r.randf() < .45 or q.size.y < 4.6 or m[0] > 2.3 or raeume[i].has("band") or a == "bett": continue
			var cz: float = q.end.y - m[0] / 2 - .3; var cx: float = q.position.x + m[1] / 2 + .05 if s < 0 else q.end.x - m[1] / 2 - .05; if not _belegt(Rect2(cx - m[1] / 2, cz - m[0] / 2, m[1], m[0]), i): _stell(a, cx, cz, -s * PI / 2)
		if not raeume[i].has("band") and not raeume[i].eis and i != tresor and r.randf() < .6: k.box(Vector3(q.get_center().x, .03, q.get_center().y), Vector3(q.size.x * .5, .04, q.size.y * .42), Kit.col(th.schild, .1), .02); k.box(Vector3(q.get_center().x, .04, q.get_center().y), Vector3(q.size.x * .43, .04, q.size.y * .35), Kit.col(th.schild, .1).lightened(.18), .02)
func _stell(a: String, x: float, z: float, rot: float) -> void:
	var m: Array = MOEBEL[a]; k.tf = Transform3D(Basis(Vector3.UP, rot), Vector3(x, 0, z)); var ho := Kit.col(WOOD, .3); var cr := Kit.col(CREAM, .5); var me := Kit.col("a9b6c4", .7); var ink := Kit.col(INK, .5); var bunt := [PINK, MINT, SKY, MUST, RED, TEAL]; var w: float = m[0]; var t: float = m[1]
	match a:
		"vitrine": k.box(Vector3(0, .4, 0), Vector3(w - .1, .8, t - .1), Kit.col(th.schild, .4), .08, 2); k.box(Vector3(0, 1.05, 0), Vector3(w - .2, .55, t - .2), Kit.col("c9ecef", .97), .05, 1); k.ball(Vector3(0, .95, .05), Vector3(.16, .14, .16), Kit.col(["ffc53a", "ff7fa8", "6fd0e8"][r.randi() % 3], .95), 8)
		"tresen": k.box(Vector3(0, .5, 0), Vector3(w - .1, 1.0, t - .15), ho, .1, 2); k.box(Vector3(0, 1.03, 0), Vector3(w, .12, t), Kit.col(th.schild, .7), .05, 2); k.box(Vector3(-w * .28, 1.25, 0), Vector3(.5, .36, .4), ink, .06, 1)
		"saeule": k.lathe(Vector3.ZERO, [[.4, 0], [.4, .15], [.3, .22], [.28, 1.1], [.36, 1.2], [.36, 1.32], [0, 1.32]], cr, 14)
		"regal": k.box(Vector3(0, .75, -t * .2), Vector3(w, 1.5, t * .6), ho, .05, 1); for y: float in [.35, .8, 1.25]: k.box(Vector3(0, y - .16, .02), Vector3(w - .1, .06, t - .05), cr, .02); for j in 5: k.box(Vector3(-w / 2 + .3 + j * (w - .6) / 4, y + .02, .08), Vector3(.28, .28, .26), Kit.col(bunt[r.randi() % 6], .5), .06, 1)
		"kiste": k.box(Vector3(-.2, .4, 0), Vector3(.8, .8, .8), ho, .07, 1, Basis(Vector3.UP, .15)); k.box(Vector3(.38, .27, .1), Vector3(.54, .54, .54), Kit.col("d9a873", .2), .06, 1, Basis(Vector3.UP, -.25)); k.box(Vector3(-.15, 1.0, 0), Vector3(.5, .44, .5), Kit.col("d9a873", .2), .05, 1, Basis(Vector3.UP, .5))
		"ritter": var g := Kit.col("b9c4d0", .92); k.cyl(Vector3.ZERO, .42, .1, cr, 14); k.lathe(Vector3(0, .1, 0), [[.16, 0], [.28, .3], [.33, .75], [.24, 1.0], [0, 1.05]], g, 12); k.lathe(Vector3(0, 1.1, 0), [[.22, 0], [.24, .28], [.1, .46], [0, .48]], g, 12); k.lathe(Vector3(.4, .1, .1), [[.035, 0], [.035, 1.8]], ho, 6); k.lathe(Vector3(.4, 1.85, .1), [[.1, 0], [0, .34]], g, 6)
		"kamin": k.box(Vector3(0, .8, -.05), Vector3(w, 1.6, t - .15), Kit.col("e0bf8d", .2), .08, 2); k.box(Vector3(0, 1.66, 0), Vector3(w + .2, .14, t), cr, .05, 1); k.box(Vector3(0, .5, t * .32), Vector3(w * .5, .8, .16), Kit.col("ff9a3c", 1.0), .08, 2)
		"schrank":
			for j in 2: k.box(Vector3((j - .5) * w * .5, .8, 0), Vector3(w * .48, 1.6, t - .1), me, .06, 1); k.ball(Vector3((j - .5) * w * .5 + (.2 - j * .4), .85, t / 2 - .02), Vector3.ONE * .05, Kit.col(MUST, .9), 6)
		"kessel": k.lathe(Vector3.ZERO, [[.4, 0], [.62, .15], [.66, .9], [.5, 1.25], [.2, 1.35], [0, 1.36]], me, 16); k.cyl(Vector3(0, 1.3, 0), .14, .5, Kit.col(RED, .6), 10); k.cyl(Vector3(0, .7, .62), .16, .1, cr, 12, Basis(Vector3.RIGHT, PI / 2)); k.lathe(Vector3.ZERO, [[.67, .5], [.69, .56], [.67, .62]], Kit.col(MUST, .7), 16)
		"schreibtisch": k.box(Vector3(0, .4, 0), Vector3(w - .1, .8, t - .2), ho, .08, 2); k.box(Vector3(0, .84, 0), Vector3(w, .1, t), Kit.col("e0b48c", .4), .04, 1); k.box(Vector3(-.3, 1.15, -.1), Vector3(.62, .44, .09), ink, .04, 1); k.box(Vector3(.5, .98, .1), Vector3(.4, .18, .5), cr, .03)
		"bauklotz":
			for j in 4: k.box(Vector3([-.42, .4, 0.0, -.05][j], [.36, .36, 1.05, 1.62][j], 0), Vector3.ONE * [.72, .72, .66, .5][j], Kit.col(bunt[(j + r.randi()) % 6], .6), .1, 2, Basis(Vector3.UP, j * .3))
		"ofen": k.box(Vector3(0, .8, 0), Vector3(w - .1, 1.6, t - .1), me, .14, 3); k.box(Vector3(0, .7, t / 2 - .06), Vector3(w * .6, .6, .1), Kit.col("ff9a3c", 1.0), .06, 2); k.box(Vector3(0, 1.2, t / 2), Vector3(w * .66, .1, .1), ink, .03); k.cyl(Vector3(w * .28, 1.6, -.1), .16, .5, ink, 10)
		"pflanze": k.lathe(Vector3.ZERO, [[.2, 0], [.3, .4], [.32, .5], [.24, .5]], Kit.col("c8694a", .3), 12); for j in 5: k.ball(Vector3(cos(j * 1.26) * .16, .8 + (j % 2) * .22, sin(j * 1.26) * .16), Vector3(.18, .28, .16), Kit.col(["4fa566", "3d8f57"][j % 2], .2), 8)
		"truhe": k.box(Vector3(0, .5, 0), Vector3(w, 1.0, t), Kit.col("ffffff", .6), .12, 3); k.box(Vector3(0, 1.0, 0), Vector3(w - .2, .08, t - .2), Kit.col("bfe4f2", .97), .03, 1); for j in 4: k.ball(Vector3(-w * .33 + j * w * .22, 1.04, 0), Vector3(.18, .12, .2), Kit.col(["ff9fb8", "fff6e4", "9fd8bd", "6e3b25"][j], .5), 9)
		"tisch": k.cyl(Vector3.ZERO, .08, .74, me, 8); k.cyl(Vector3(0, .72, 0), .6, .08, cr, 18); for s: float in [-1, 1]: k.cyl(Vector3(s * .55, 0, .35), .2, .48, Kit.col(th.schild, .4), 12)
		"kaefig": k.box(Vector3(0, .1, 0), Vector3(w, .2, t), ho, .05, 1); k.box(Vector3(0, 1.12, 0), Vector3(w, .1, t), ho, .04, 1); for j in 6: k.box(Vector3(-w / 2 + .1 + j * (w - .2) / 5, .62, t / 2 - .06), Vector3(.05, .95, .05), me, .015); k.ball(Vector3(-.1, .4, 0), Vector3(.24, .22, .22), Kit.col(["f0923a", "9fd8bd", "f2a59b"][r.randi() % 3], .3), 9); k.ball(Vector3(.1, .55, .06), Vector3(.13, .13, .13), Kit.col("fff6e4", .3), 8)
		"bett": k.box(Vector3(0, .3, 0), Vector3(w, .5, t - .1), cr, .14, 3); k.box(Vector3(0, .46, .25), Vector3(w + .05, .34, t * .62), Kit.col(th.schild, .3), .14, 3); k.box(Vector3(0, .62, -t / 2 + .35), Vector3(w * .7, .2, .45), Kit.col("ffffff", .2), .09, 3); k.box(Vector3(0, .6, -t / 2 + .06), Vector3(w + .1, 1.1, .16), ho, .06, 1)
		"sofa": k.box(Vector3(0, .32, .05), Vector3(w, .5, t - .1), Kit.col(th.schild, .3), .18, 3); k.box(Vector3(0, .68, -t * .32), Vector3(w, .75, .28), Kit.col(th.schild, .3), .13, 3); for s: float in [-.5, .5]: k.box(Vector3(s * w * .5, .62, .08), Vector3(w * .42, .14, t * .6), Kit.col(th.schild, .3).lightened(.2), .06, 2)
	k.tf = Transform3D.IDENTITY; var hx := (w if absf(sin(rot)) < .5 else t) / 2; var hz := (t if absf(sin(rot)) < .5 else w) / 2; solid(x - hx + .04, z - hz + .04, x + hx - .04, z + hz - .04, m[2])

func _dach() -> void:
	lid = Node3D.new(); add_child(lid); lid.position = mitte + Vector3(0, wh, 0); var q := Kit.new(); var w := haus.size.x; var t := haus.size.y; var d := Kit.col(th.dach, .35)
	q.box(Vector3(0, .14, 0), Vector3(w + .8, .34, t + .8), Kit.col(CREAM, .4), .14, 3); q.box(Vector3(0, .5, 0), Vector3(w + .2, .5, t + .2), Kit.col(th.wand, .2), .14, 2)
	match int(p.saat) % 3:
		0: q.box(Vector3(0, .78, 0), Vector3(w - .7, .14, t - .7), d, .05, 1); q.box(Vector3(w * .28, 1.15, -t * .2), Vector3(2, .8, 1.4), Kit.col("a9b6c4", .5), .12, 2)
		1: q.box(Vector3(0, 1.35, 0), Vector3(w - .2, 1.5, t - .2), d, .22, 3, Basis.IDENTITY, Vector2(.72, .2))
		2: for i in cols: q.box(Vector3(xs[i] + (xs[i + 1] - xs[i]) / 2 - mitte.x + .25, 1.2, 0), Vector3(xs[i + 1] - xs[i] - .15, 1.2, t - .3), d if i % 2 == 0 else Kit.col(th.dach, .35).lightened(.12), .16, 2, Basis.IDENTITY, Vector2(.3, .9))
	var oben := 2.0 if int(p.saat) % 3 == 1 else .9 if int(p.saat) % 3 == 0 else 1.7; q.tf = Transform3D(Basis(Vector3.UP, .25).scaled(Vector3.ONE * 3.0), Vector3(-w * .12 if int(p.saat) % 3 == 0 else 0.0, oben, 0)); _wappen(q, th.wappen); q.tf = Transform3D.IDENTITY
	var br := minf(w - 1, 3.0 + str(p.name).length() * .56); q.box(Vector3(0, .62, t / 2 + .28), Vector3(br, 1.1, .4), Kit.col(th.schild, .5), .18, 3); lid.add_child(q.node()); sign_text(str(p.name).to_upper(), Vector3(0, .6, t / 2 + .5), minf(.82, (br - .8) / (str(p.name).length() * .66)), Color(CREAM), lid)
static func _wappen(q: Kit, a: String) -> void:
	match a:
		"kessel": q.lathe(Vector3.ZERO, [[.2, 0], [.42, .1], [.45, .55], [.2, .8], [.14, 1.1], [.2, 1.15]], Kit.col("9fe0d0", .95), 16); q.ball(Vector3(.1, 1.35, 0), Vector3.ONE * .13, Kit.col("eefaff", .95), 8); q.ball(Vector3(-.12, 1.6, .05), Vector3.ONE * .09, Kit.col("eefaff", .95), 8)
		"ente": var t := q.tf; Kram.form(q, "ente", .32); q.tf = t
		"brief": q.box(Vector3(0, .42, 0), Vector3(1.1, .75, .16), Kit.col(City.CREAM, .4), .05, 2, Basis(Vector3.RIGHT, -.2)); q.box(Vector3(0, .5, .09), Vector3(.62, .62, .05), Kit.col("e4d3b8", .4), .03, 1, Basis(Vector3.RIGHT, -.2) * Basis(Vector3.BACK, PI / 4)); q.ball(Vector3(0, .42, .13), Vector3(.13, .13, .05), Kit.col(City.RED, .6), 10)
		"muenze": q.cyl(Vector3(0, .5, -.1), .5, .2, Kit.col("ffc53a", .9), 24, Basis(Vector3.RIGHT, PI / 2), .05); q.box(Vector3(0, .5, .12), Vector3(.12, .5, .06), Kit.col("b8761a", .8), .02); q.box(Vector3(0, .5, .12), Vector3(.36, .1, .06), Kit.col("b8761a", .8), .02)
		"stieleis": q.box(Vector3(0, .75, 0), Vector3(.62, .95, .26), Kit.col("ff9fb8", .6), .12, 3); q.box(Vector3(0, 1.02, 0), Vector3(.64, .43, .28), Kit.col("6e3b25", .6), .12, 3); q.box(Vector3(0, .15, 0), Vector3(.16, .4, .08), Kit.col(City.WOOD), .03, 1)
		"pinguin": Pinguin.form(q)
		"zahnrad": q.cyl(Vector3(0, .5, -.1), .4, .2, Kit.col("a9b6c4", .85), 18, Basis(Vector3.RIGHT, PI / 2)); q.cyl(Vector3(0, .5, .05), .16, .1, Kit.col(City.RED, .6), 12, Basis(Vector3.RIGHT, PI / 2)); for i in 8: q.box(Vector3(cos(i * PI / 4) * .45, .5 + sin(i * PI / 4) * .45, 0), Vector3(.17, .17, .2), Kit.col("a9b6c4", .85), .03, 1, Basis(Vector3.BACK, i * PI / 4))
		_: Beute.form(q, a)

# ---------- Fallen ----------
func _laser(a: Vector3, b: Vector3, takt: float) -> void:
	var nd := Node3D.new(); add_child(nd); var l := a.distance_to(b); var lx := absf(b.x - a.x) > absf(b.z - a.z); var q := Kit.new(); for e: Vector3 in [a - (a + b) / 2, b - (a + b) / 2]: q.box(e + Vector3(0, .6, 0), Vector3(.2, 1.2, .2), Kit.col(INK, .5), .06, 2); q.ball(e + Vector3(0, 1.25, 0), Vector3.ONE * .11, Kit.col(RED, .9), 8)
	nd.position = (a + b) / 2; nd.add_child(q.node()); var s := Kit.new(); for y: float in [.3, .65, 1.0]: s.box(Vector3(0, y, 0), Vector3(l, .055, .055) if lx else Vector3(.055, .055, l), Kit.col("ff3b2e", 1.0), .02)
	s.box(Vector3(0, .05, 0), Vector3(l, .02, .22) if lx else Vector3(.22, .02, l), Kit.col("ff9a86", 1.0), .01); var st := s.node(false); nd.add_child(st); laser.append({"at": nd.position, "node": nd, "strahl": st, "takt": takt, "lx": lx, "hl": l / 2})
func _stempel(at: Vector3, lx: bool, takt: float) -> void:
	var b := Basis.IDENTITY if lx else Basis(Vector3.UP, PI / 2); for s: float in [-1, 1]: k.box(at + b * Vector3(s * 1.02, 1.2, 0), Vector3(.2, 2.4, .24), Kit.col(MUST, .5), .06, 2, b)
	k.box(at + Vector3(0, 2.45, 0), Vector3(2.3, .4, .7), Kit.col(MUST, .5), .12, 2, b); k.box(at + Vector3(0, .035, 0), Vector3(1.8, .02, 1.3), Kit.col(RED, .3), .005, 1, b)
	var q := Kit.new(); q.cyl(Vector3(0, .3, 0), .13, 1.6, Kit.col("b9c4d0", .9), 10); q.cyl(Vector3.ZERO, .78, .36, Kit.col(RED, .6), 20); q.cyl(Vector3(0, -.03, 0), .64, .06, Kit.col(CREAM, .5), 20); var n := q.node(); n.position = at + Vector3(0, 1.6, 0); add_child(n); stempel.append({"at": at, "node": n, "takt": takt, "unten": false})
func _band(q: Rect2, dir: Vector2) -> void:
	var pm := PlaneMesh.new(); pm.size = q.size; var m := MeshInstance3D.new(); m.mesh = pm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var c := q.get_center(); m.position = Vector3(c.x, .06, c.y); m.rotation.y = 0.0 if dir.x > 0 else PI; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/band.gdshader"); sm.set_shader_parameter("len", q.size.x); sm.set_shader_parameter("amb", Vector3(amb.r, amb.g, amb.b)); m.material_override = sm; add_child(m); baender.append([q, dir, sm])
func schub(q: Vector3) -> Vector3:
	for b: Array in baender: if (b[0] as Rect2).has_point(Vector2(q.x, q.z)): return Vector3(b[1].x, 0, b[1].y) * (1.7 + p.h)
	return Vector3.ZERO
func eisig(q: Vector3) -> bool:
	for e in raeume: if e.eis and (e.rect as Rect2).has_point(Vector2(q.x, q.z)): return true
	return false
func _innen() -> Array: return raeume.filter(func(e: Dictionary) -> bool: return e.nr != tresor)
func _fallen() -> void:
	var l := _innen(); _mischen(l)
	for i in mini(p.zahl.kamera, l.size()): var q: Rect2 = l[i].rect; var links := r.randf() < .5; linsen.append({"at": Vector3(q.position.x + .3 if links else q.end.x - .3, 2.1, q.position.y + .3), "look": .75 if links else -.75, "swing": .55 + .3 * p.h, "reach": 5.0 + 1.6 * p.h})
	if p.zahl.kamera + p.zahl.laser > 0:
		# Stromkasten in einem Raum ohne Kamera, wenn es geht
		for i in range(l.size() - 1, -1, -1):
			var q: Rect2 = l[i].rect; var ok := false
			for v in 8:
				var x := r.randf_range(q.position.x + .7, q.end.x - .7); var st := Vector3(x, 0, q.end.y - .5); if _belegt(Rect2(x - .4, q.end.y - .6, .8, .6), l[i].nr) or blocked(st) or blocked(st - Vector3(0, 0, .5)): continue
				k.box(Vector3(x, .62, q.end.y - .1), Vector3(.8, .9, .22), Kit.col("a9b6c4", .6), .07, 2); for j in 3: k.box(Vector3(x - .22 + j * .22, 1.12, q.end.y - .1), Vector3(.1, .16, .2), Kit.col([RED, MUST, TEAL][j], .8), .03, 1)
				dinge.append({"id": "strom", "at": Vector3(x, 1.3, q.end.y - .2), "stand": st, "r": 8.0, "far": .6, "time": 1.0, "label": "Strom abstellen", "icon": "blitz", "immer": true, "wenn": func() -> bool: return strom <= 0 and not g.alarm, "tat": func() -> void: strom = 30.0 - 10.0 * p.h; linse_aus = maxf(linse_aus, strom); g.hud.say("Kameras und Laser sind aus."); Sfx.play("auf")}); ok = true; break
			if ok: break
func _schacht() -> void:
	if not p.zahl.schacht: return
	# Von draußen hinten oder seitlich in einen Raum weit weg vom Eingang
	var l := _innen(); _mischen(l)
	for e: Dictionary in l:
		var q: Rect2 = e.rect; var a := Vector3(-1, 0, 0); var b := a; var dr := Vector3.ZERO
		if e.nr % cols == 0: a = Vector3(xs[0] - .6, 0, snappedf(q.get_center().y, .5) + .25); b = Vector3(q.position.x + .5, 0, a.z); dr = Vector3(1, 0, 0)
		elif e.nr % cols == cols - 1: a = Vector3(xs[-1] + 1.1, 0, snappedf(q.get_center().y, .5) + .25); b = Vector3(q.end.x - .5, 0, a.z); dr = Vector3(-1, 0, 0)
		elif e.nr < cols and zs[0] > 1.4: a = Vector3(snappedf(q.get_center().x, .5) + .25, 0, zs[0] - .6); b = Vector3(a.x, 0, q.position.y + .5); dr = Vector3(0, 0, 1)
		if a.x < 0 or blocked(a) or blocked(b) or kanten.any(func(o: Dictionary) -> bool: return o.at.distance_to((a + b) / 2) < 1.7): continue
		for s: Array in [[a + dr * .33, dr], [b - dr * .33, -dr]]: var bs := Basis.looking_at(s[1]); k.box(s[0] + Vector3(0, .42, 0), Vector3(1.0, .8, .12), Kit.col("8796a8", .7), .05, 1, bs); for j in 4: k.box(s[0] + Vector3(0, .18 + j * .16, 0) - s[1] * .08, Vector3(.78, .06, .05), Kit.col(INK, .5), .015, 1, bs)
		dinge.append({"id": "schacht", "at": (a + b) / 2 + Vector3(0, 1.2, 0), "stand": a, "stand2": b, "r": 7.0, "far": .5, "time": .25, "label": "Durchkriechen", "icon": "schacht", "immer": true, "tat": func() -> void: g.krieche(b if g.me.position.distance_to(a) < g.me.position.distance_to(b) else a)}); return

# ---------- Beute und Leute ----------
var _orte: Array[Vector3] = []
func _platz(q: Rect2, ab := 1.15) -> Vector3:
	for i in 60:
		var v := Vector3(r.randf_range(q.position.x + .6, q.end.x - .6), 0, r.randf_range(q.position.y + .6, q.end.y - .6)); if schub(v) != Vector3.ZERO and i < 40: continue
		if blocked(v) or blocked(v + Vector3(.45, 0, 0)) or blocked(v - Vector3(.45, 0, 0)) or blocked(v + Vector3(0, 0, .45)) or blocked(v - Vector3(0, 0, .45)) or _orte.any(func(o: Vector3) -> bool: return o.distance_to(v) < ab) or kanten.any(func(e: Dictionary) -> bool: return e.at.distance_to(v) < 1.2): continue
		_orte.append(v); return v
	return Vector3(q.get_center().x, 0, q.get_center().y)
## Nächster freier Fleck zu einem gewünschten
func _frei(v: Vector3) -> Vector3:
	for i in 40: var w := v + Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * i * .09; if not blocked(w): return w
	return v
func _beute_hin() -> void:
	var l := _innen(); var rein: int = kanten.filter(func(e: Dictionary) -> bool: return e.a == -1)[0].b
	if tresor >= 0: var v: Vector3 = raeume[tresor].mitte; k.cyl(v + Vector3(0, .02, 0), .8, .1, Kit.col(MUST, .7), 20); _orte.append(v); beute.append([p.haupt, v.x, v.z, p.beute[-1][1]])
	var rest: Array = p.beute.slice(0, p.beute.size() - (1 if p.haupt != "" else 0))
	for i in rest.size():
		# Im Tresorraum liegt immer noch etwas mehr, im Eingang wenig
		var q: Dictionary = raeume[tresor] if tresor >= 0 and i < 2 else l[(i * 7 + int(p.saat)) % l.size()]; if q.nr == rein and l.size() > 2 and r.randf() < .6: q = l[r.randi() % l.size()]
		var v := _platz(q.rect); beute.append([rest[i][0], v.x, v.z, rest[i][1]])
	for i in int(p.tiere): pinguine.append(_platz(l[(i * 3 + 1) % l.size()].rect))
func _leute() -> void:
	var l := _innen(); var nachbar := {}; for e: Dictionary in l: nachbar[e.nr] = []
	for e in kanten: if e.a >= 0 and e.typ in ["offen", "laser", "stempel"] and e.a != tresor and e.b != tresor: nachbar[e.a].append(e.b); nachbar[e.b].append(e.a)
	for i in int(p.zahl.wache):
		if i == 2 or (i == 4 and r.randf() < .5):
			# Diese Wache dreht draußen ihre Runde
			var a := _frei(Vector3(xs[0] - 1.3, 0, 19.4)); var b := _frei(Vector3(xs[-1] + 1.9, 0, 19.4)); runden.append([a, b, _frei(Vector3(b.x, 0, maxf(1.0, zs[0] - 1.0))), b]); continue
		var q: int = l[(i * 2 + int(p.saat) % 3) % l.size()].nr; var w := []; var vor := -1
		for s in 2 + r.randi() % 3 + int(p.h * 2):
			w.append(_platz(raeume[q].rect, .3)); var na: Array = nachbar[q].filter(func(z: int) -> bool: return z != vor); if na.is_empty(): na = nachbar[q]
			if na.is_empty(): w.append(_platz(raeume[q].rect, .3)); break
			vor = q; q = na[r.randi() % na.size()]
		runden.append(w)
	for i in int(p.zahl.hund):
		var q: Dictionary = l[(i * 3 + 2) % l.size()]; var hu := _platz(q.rect, .8); k.lathe(hu, [[.5, .02], [.62, .1], [.6, .26], [.46, .16], [0, .08]], Kit.col([RED, SKY][i % 2], .3), 16); var w := []; for s in 3: w.append(_platz(q.rect, .3))
		for na: int in nachbar[q.nr]: w.append(_platz(raeume[na].rect, .3))
		hunde.append([w[0], hu, w])
	if p.zahl.strauss: var q: Dictionary = l.filter(func(e: Dictionary) -> bool: return e.rect.get_area() > 20)[0] if l.any(func(e: Dictionary) -> bool: return e.rect.get_area() > 20) else l[0]; strauss.append([_platz(q.rect, 1.0), q.rect])
	for i in int(p.zahl.saug): saug.append(_platz(l[(i * 2 + 1) % l.size()].rect, .8))

func ziel() -> String:
	if gegen(): return ""
	if not verboten(g.me.position) and g.trunk == 0: return "Rein da: " + str(p.name)
	if p.zahl.schluessel and not g.flags.has("schluessel") and tresor >= 0 and p.ziel.art == "haupt": return "Hol den Schlüssel von der Wache"
	return "Schnapp dir die Beute"
func hinweis() -> String: return "Strom aus: noch %d s" % ceili(strom) if strom > 0 and not g.alarm else ""
func genommen(l: Dictionary) -> void: for b in g.birds: if (b.revier as Rect2).has_point(Vector2(l.at.x, l.at.z)): b.wecke()

func _platt(q: Vector3) -> void:
	var um := func(o: Vector3) -> bool: return absf(o.x - q.x) < .85 and absf(o.z - q.z) < .85
	if um.call(g.me.position) and g.fig.platt <= 0 and g.flug < 0: g.fig.platt = 1.7; g.knocked = 1.5; g.way.clear(); g.job = {}; g._drop(); g.puff(q, 5); g.shake = .5; g.hud.say("Plattgedrückt!", 2)
	for x in g.guards: if um.call(x.position) and x.fig.platt <= 0: x.fig.platt = 4.5; x.stun(5.5); g.frech("Briefmarke!", 800, x.position)
func tick(dt: float) -> void:
	_t += dt; var vor := strom; strom = maxf(0, strom - dt); if vor > 0 and strom == 0 and not g.alarm: g.hud.say("Der Strom ist wieder da!"); Sfx.play("klick", 4, .5)
	if verboten(g.me.position): pfeil = raeume[tresor].mitte + Vector3(0, 2.4, 0) if tresor >= 0 else mitte
	var schnell := 1.0 + .35 * float(p.h)
	for e in laser:
		var f := fmod(_t * schnell + float(e.takt), 3.9); var an := strom <= 0 and not g.alarm and f < 2.1; e.strahl.visible = an or (f > 3.55 and strom <= 0 and not g.alarm and fmod(_t, .12) < .05); if not an or g.flug >= 0: continue
		var q := g.me.position; var quer := absf(q.z - e.at.z) if e.lx else absf(q.x - e.at.x); var laengs := absf(q.x - e.at.x) if e.lx else absf(q.z - e.at.z); if quer < .26 and laengs < e.hl + .1: g.hud.say("Laser erwischt!"); Sfx.play("pfiff"); g.raise(false, q)
	for e in stempel:
		var f := fmod(_t * schnell + float(e.takt), 3.2); e.node.position.y = lerpf(1.6, .2, f / .1) if f < .1 else .2 if f < .45 else lerpf(.2, 1.6, smoothstep(.45, 1.3, f)) if f < 1.3 else 1.6 + (sin(f * 60) * .05 if f > 2.6 else 0.0)
		if f < .3 and not e.unten: e.unten = true; _platt(e.at); if e.at.distance_to(g.me.position) < 9: Sfx.play("stampf", 2 - e.at.distance_to(g.me.position) * .9)
		if f > .5: e.unten = false
	for b: Array in baender: (b[2] as ShaderMaterial).set_shader_parameter("lauf", _t * (1.7 + p.h))
func _process(dt: float) -> void: super(dt); for e in laser: e.node.visible = open > .35

## Prüft, ob alles erreichbar ist: Türen auf, dann muss jedes Stück vom Auto aus zu Fuß gehen
func pruefe() -> Array[String]:
	var o: Array[String] = []; for id: String in tore: fill(tore[id].a, tore[id].b, 0, 0)
	for e: Array in beute + pinguine.map(func(v: Vector3) -> Array: return ["pinguin", v.x, v.z, 0]): var z := Vector3(e[1], 0, e[2]); var w := path(start, z); if w.is_empty() or w[-1].distance_to(z) > .9 or not greifbar(w[-1], z): o.append("%s bei %.1f/%.1f nicht erreichbar" % [e[0], e[1], e[2]])
	for w: Array in runden: for v: Vector3 in w: if blocked(v): o.append("Wache steht in der Wand %s" % v)
	if blocked(start): o.append("Start versperrt")
	return o
