class_name Levels
extends RefCounted
## Endlose Level. Aus der Nummer entsteht immer derselbe Plan, deshalb sind Rekorde vergleichbar.
## Jeder Zehnerblock ist eine Welt: Level 5 ist eine Flucht, Level 10 ein Meisterstück
## Mechanik: ab Level, Preis im Schwierigkeitsbudget, höchstens, Titel, Erklärung, Symbol
const MECH := {
	"wache": [2, 2.0, 5, "Wachen", "Bleib aus dem gelben Licht. Von hinten kannst du sie einsacken.", "rempel"],
	"kamera": [4, 1.6, 3, "Kameras", "Der Stromkasten macht sie eine Weile blind.", "blitz"],
	"schluessel": [6, 1.2, 1, "Schlüssel", "Er hängt am Gürtel einer Wache. Wirf sie um!", "dietrich"],
	"laser": [7, 1.4, 4, "Laser", "Warte, bis sie kurz ausgehen.", "blitz"],
	"schacht": [8, 0.0, 1, "Lüftungsschacht", "Kriech ungesehen hinein und hinaus.", "schacht"],
	"hund": [9, 2.6, 2, "Wachhund", "Er riecht dich. Wurst hilft.", "hund"],
	"dreh": [11, 1.0, 1, "Dreh", "Heute ist etwas anders.", "eis"],
	"band": [12, .8, 2, "Fließband", "Es schiebt dich mit, die Wachen auch.", "keks"],
	"flitzer": [13, 3.0, 2, "Flitzer", "Rennt schneller als du. Seife!", "schuhe"],
	"tiere": [14, 0.0, 1, "Pinguine", "Anfassen, dann laufen sie nach.", "pinguin"],
	"stempel": [16, 1.4, 3, "Stempel", "Erst schauen, dann durch die Tür.", "hand"],
	"zeit": [17, 1.5, 1, "Zeitdruck", "Schaff es, bevor die Zeit um ist.", "uhr"],
	"brocken": [18, 3.0, 2, "Brocken", "Fällt nicht um. Nur Sack, Seife oder Knall helfen.", "sack"],
	"eis": [22, .8, 2, "Kühlraum", "Auf Eis rutschst du weiter, als du willst.", "eis"],
	"saug": [24, 2.0, 2, "Saugroboter", "Saugt dir Beute vom Rücken. Ihm nach!", "saug"],
	"dreh2": [26, 1.5, 1, "Doppeldreh", "Heute sind zwei Dinge anders.", "mond"],
	"strauss": [28, 3.5, 1, "Gisela zu Besuch", "Die Straußendame schläft. Noch.", "strauss"]}
const WERT := {"sack": 2000, "kerze": 2000, "vase": 3000, "helm": 3000, "fisch": 3000, "bild": 4000, "gold": 5000, "krone": 5000, "kette": 6000, "banane": 6000, "stein": 12000, "rezept": 12000, "ei": 12000, "klo": 14000, "nase": 16000}
const MEISTER := [[34000, "stein", "den Riesendiamanten"], [44000, "nase", "die Goldene Nase"], [37000, "klo", "das goldene Klo"], [33500, "rezept", "Omas Geheimrezept"], [61000, "", ""], [46000, "ei", "das Goldei"]]
const WELTEN := ["Basteltisch", "Malkasten", "Nachttisch", "Küchentisch", "Modelleisenbahn", "Gefrierfach"]
static var _merk := {}

## 0 am Anfang, nähert sich 1. Level 45 liegt bei 0,63
static func haerte(n: int) -> float: return 1.0 - exp(-(n - 1) / 45.0)
static func welt(n: int) -> int: return (n - 1) / 10
static func faktor(n: int) -> float: return 1.0 + .02 * (n - 1)

static func plan(n: int) -> Dictionary:
	var i := Kasse.linie * 1000000 + n
	if not _merk.has(i): _merk[i] = _bau(n) if Kasse.linie == 0 else Dienstplan.wache(n) if Kasse.linie == 1 else Dienstplan.polizei(n)
	return (_merk[i] as Dictionary).duplicate(true)
## Was ist neu in diesem Level? [ab, Preis, höchstens, Titel, Erklärung, Symbol]
static func neues(p: Dictionary) -> Array:
	if p.neu == "flucht": return [5, 0, 1, "Flucht", "Lenken, springen, Säcke festhalten!", "auto"]
	return [MECH, Dienstplan.WACHE, Dienstplan.POLIZEI][int(p.get("linie", 0))][p.neu]
## Ort ohne Level, für Tests
static func frei(i: int, d := "") -> Dictionary: return {"n": 0, "art": "frei", "ort": i, "name": Game.ORTE[i][0], "drehs": [d] if d != "" else [], "neu": "", "h": .2, "tempo": 1.0, "sicht": 1.0, "zone": .52, "zeiger": 3.7, "schloss": 1.0, "ziel": {"art": "frei", "wert": 0, "text": ""}, "total": 0, "zeit": 0, "par": 60, "saat": i, "polizei": []}

static func _bau(n: int) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = hash("bruchbude-%d" % n); var h := haerte(n); var k := (n - 1) % 10 + 1; var f := faktor(n)
	var p := {"n": n, "saat": r.randi(), "h": h, "drehs": [], "neu": "", "ort": -1, "tempo": .86 + .46 * h, "sicht": .84 + .36 * h, "zone": .66 - .34 * h, "zeiger": 3.1 + 2.0 * h, "schloss": 1.0 + .4 * h, "zeit": 0,
		"polizei": [20.0 - 11 * h, 42.0 - 18 * h, 66.0 - 26 * h, 92.0 - 34 * h]}
	for m: String in MECH: if MECH[m][0] == n: p.neu = m
	if k == 5: return _flucht(p, r, h, f)
	if k == 10: return _meister(p, r, h, f)
	# ---------- Budget verteilen: erst das Neue, dann bunt gemischt ----------
	p.art = "bruch"; var d := (2.4 + 21.0 * h + n * .03) * (.74 + .035 * k); var zahl := {}; for m: String in MECH: zahl[m] = 0
	if n > 1: zahl.wache = 1; d -= 2.0
	if p.neu != "": zahl[p.neu] = maxi(1, zahl[p.neu]); d -= MECH[p.neu][1]
	if p.neu == "dreh2": zahl.dreh = 1
	var pool := []; for m: String in MECH: if MECH[m][0] < n: pool.append(m)
	for i in 40:
		if d <= .4 or pool.is_empty(): break
		# Wachen kommen öfter dran als alles andere
		var m: String = "wache" if r.randf() < .3 and "wache" in pool else pool[r.randi() % pool.size()]; var e: Array = MECH[m]
		if zahl[m] >= e[2] or e[1] > d + .5 or (m == "dreh2" and zahl.dreh == 0) or (m == "tiere" and r.randf() < .85) or (m == "zeit" and r.randf() < .5): continue
		if m in ["flitzer", "brocken"] and zahl.flitzer + zahl.brocken >= zahl.wache: continue
		zahl[m] += 1; d -= e[1]
	if n >= 8 and r.randf() < .5: zahl.schacht = 1
	p.zahl = zahl
	# ---------- Gebäude ----------
	var z := clampi(2 + int((2.4 + 21.0 * h + n * .03) / 2.7) + r.randi_range(-1, 1), 2, 12); if n <= 2: z = 2
	elif n == 3: z = 3
	elif n <= 6: z = mini(z, 4)
	var form: Array = [2, 1]; for q: Array in [[3, 1], [2, 2], [3, 2], [4, 2], [3, 3], [4, 3]]: if q[0] * q[1] <= z: form = q
	if form == [3, 1] and n > 8 and r.randf() < .5: form = [2, 2]
	p.raeume = form; z = form[0] * form[1]
	var themen: Array = OrtLevel.THEMEN.keys(); var t: String = themen[(n * 5 + welt(n) * 3) % themen.size()]; if zahl.tiere: t = "eisdiele" if r.randf() < .5 else "zoohandel"
	if zahl.eis and r.randf() < .5: t = "eisdiele"
	p.thema = t; var th: Dictionary = OrtLevel.THEMEN[t]; p.name = th.namen[r.randi() % (th.namen as Array).size()]; p.farbe = th.schild
	for i in zahl.dreh + zahl.dreh2:
		var l: Array = Kasse.DREHS.keys(); l.erase("eile" if n < 20 else ""); l.erase("doppelt" if zahl.wache > 2 else ""); if p.drehs.has("dunkel"): l.erase("mond")
		if p.drehs.has("mond"): l.erase("dunkel")
		for q: String in p.drehs: l.erase(q)
		p.drehs.append(l[r.randi() % l.size()])
	# ---------- Beute ----------
	var b := []; var sum := 0; var kinds: Array = th.beute
	for i in int(z * 1.25) + 3: var a: String = kinds[r.randi() % kinds.size()]; var we := int(roundf(WERT[a] * f / 100.0) * 100); b.append([a, we]); sum += we
	var haupt: String = th.haupt; var hw := int(roundf(WERT[haupt] * f / 500.0) * 500)
	if n > 1: b.append([haupt, hw]); sum += hw
	p.haupt = haupt if n > 1 else ""; p.beute = b; p.tiere = 0
	if zahl.tiere: p.tiere = 3 + int(h * 3); sum += int(p.tiere) * 4000
	p.total = sum; p.par = 26 + 7 * z + 5 * b.size()
	var w := int(snappedf(sum * (.42 + .13 * h), 500)); p.ziel = {"art": "beute", "wert": w, "text": "Beute für %s" % Malen.euro(w)}
	if zahl.tiere: p.ziel = {"art": "tiere", "wert": p.tiere, "text": "Rette alle %d Pinguine" % p.tiere}
	elif n > 5 and r.randf() < .3: p.ziel = {"art": "haupt", "wert": hw, "kind": haupt, "text": "Klau %s" % Beute.NAME.get(haupt, "das Prachtstück")}
	if zahl.zeit: p.zeit = int(p.par * (1.25 - .35 * h)) + 12; p.ziel.text += " in %d Sekunden" % p.zeit
	p.sterne = _stufen(p, w if p.ziel.art == "beute" else int(sum * .3)); return p

static func _flucht(p: Dictionary, r: RandomNumberGenerator, h: float, f: float) -> Dictionary:
	var n: int = p.n; p.art = "flucht"; p.strecke = welt(n) % 6 if n > 5 else 0; p.name = "Flucht: " + str(Fahrt.WELT[p.strecke].name); p.farbe = "c23f30"; p.neu = "flucht" if n == 5 else ""
	p.total = int(snappedf(22000 * f, 500)); p.laenge = 420 + int(minf(780, n * 11.0)) / 30 * 30; if n >= 15: var l := ["dunkel", "eis", "mond", "enten", "riesig", "doppelt", "knall"]; p.drehs = [l[r.randi() % l.size()]] if r.randf() < .75 else []
	p.cops = 1 + int(h * 8 + n * .01); p.ziel = {"art": "flucht", "wert": 0, "text": "Bring das Geld nach Hause"}; p.par = 40; p.beute = []
	var top: float = p.total + float(p.laenge) * (13 + 8 * h); p.sterne = [0, int(snappedf(top * .55, 100)), int(snappedf(top * .72, 100)), int(snappedf(top * .88, 100)), int(snappedf(top * (1.0 + .12 * h), 100))]; return p

static func _meister(p: Dictionary, r: RandomNumberGenerator, h: float, f: float) -> Dictionary:
	var n: int = p.n; p.art = "meister"; p.faktor = snappedf(f, .1); p.ort = (n / 10 - 1) % 6; var e: Array = MEISTER[p.ort]; p.name = Game.ORTE[p.ort][0]; p.farbe = Game.ORTE[p.ort][3]; p.total = int(e[0] * p.faktor); p.par = 75; p.beute = []
	p.ziel = {"art": "haupt", "wert": 0, "kind": e[1], "text": "Klau " + str(e[2])} if e[1] != "" else {"art": "beute", "wert": int(snappedf(25000 * p.faktor, 500)), "text": "Beute für %s" % Malen.euro(int(snappedf(25000 * p.faktor, 500)))}
	if n > 60: var l: Array = Kasse.DREHS.keys(); p.drehs = [l[r.randi() % l.size()]]
	p.sterne = _stufen(p, int(snappedf(p.total * .32, 100))); return p

## Punkte für 1 bis 5 Sterne. Voll wird es nur mit fast aller Beute, leise und flott
static func _stufen(p: Dictionary, erst: int) -> Array:
	var top: float = p.total * 1.25 + 3500 + 2500 * p.h; var o := [erst]
	for q: float in [.5, .64, .79, .93 + .07 * p.h]: o.append(maxi(int(snappedf(top * q, 100)), int(o[-1]) + 1000))
	return o
## Wie viele Sterne für so viele Punkte? Ohne erreichtes Ziel keinen
static func sterne(p: Dictionary, punkte: int, ziel: bool) -> int:
	if not ziel: return 0
	var s := 1; for i in range(1, 5): if punkte >= p.sterne[i]: s = i + 1
	return s
