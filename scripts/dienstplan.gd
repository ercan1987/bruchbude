class_name Dienstplan
extends RefCounted
## Levelpläne für die beiden Gegenlinien: Wachdienst (Diebe fangen) und Polizei (Fluchtautos jagen, Verstecke stürmen).
## Wie bei den Dieben gilt: gleiche Nummer, gleiches Level
## Neuerung: ab Level, Preis im Budget, höchstens, Titel, Erklärung, Symbol
const WACHE := {
	"dieb": [1, 1.0, 9, "Diebe", "Lauf sie um oder hechte drauf. Dann sind sie dran!", "maske"],
	"pfeife": [2, 0.0, 0, "Trillerpfeife", "Ein Pfiff, und alle in der Nähe erstarren.", "pfeife"],
	"riegel": [3, 0.0, 0, "Türen abschließen", "Sperr zu, dann sitzen sie in der Falle.", "riegel"],
	"flitzer": [4, 1.7, 4, "Skater", "Schneller als du. Erst pfeifen, dann packen.", "schuhe"],
	"besuch": [5, 0.0, 0, "Besuchertag", "Wer trägt was raus? Wirf nur die Langfinger um!", "hand"],
	"topf": [6, 1.5, 3, "Wanderpflanze", "Topfpflanzen laufen nicht. Eigentlich.", "pflanze"],
	"kleber": [7, 0.0, 0, "Klebefalle", "Leg Kaugummi auf ihren Weg.", "kleber"],
	"seil": [8, 1.3, 4, "Von oben", "Sie seilen sich durchs Dach ab.", "seil"],
	"brocken": [9, 2.2, 3, "Brocken", "Den musst du zweimal umhechten.", "sack"],
	"coup": [10, 0.0, 0, "Der große Coup", "Die ganze Bande kommt, der Boss vorneweg.", "krone"],
	"dreh": [11, 1.0, 1, "Dreh", "Heute ist etwas anders.", "eis"],
	"seife": [12, 1.6, 3, "Seifenwerfer", "Auf der Flucht wird es rutschig.", "seife"],
	"knall": [13, 1.8, 2, "Sprengmeister", "Macht sich seine Tür selbst.", "dyn"],
	"waschbaer": [14, 2.4, 2, "Waschbärbande", "Klein, schnell und immer zu dritt.", "rudi"],
	"band": [16, .8, 2, "Fließband", "Es schiebt alle mit, dich auch.", "keks"],
	"kollege": [17, 2.0, 2, "Falscher Kollege", "Echte Kollegen tragen keine Maske.", "doppelt"],
	"donut": [19, 0.0, 0, "Donut", "Ein Bissen, und du rennst wie der Blitz.", "donut"],
	"eis": [21, .8, 2, "Kühlraum", "Auf Eis rutscht jeder.", "eis"],
	"schacht": [23, 1.2, 3, "Lüftungsschacht", "Auch Diebe kennen den Weg.", "schacht"],
	"dreh2": [26, 1.5, 1, "Doppeldreh", "Heute sind zwei Dinge anders.", "mond"],
	"geist": [28, 2.6, 2, "Gespenst", "Unterm Bettlaken geht er durch Wände.", "geist"]}
## Wie viel ist ein Fang wert?
const KOPF := {"dieb": 1.0, "seil": 1.0, "schacht": 1.1, "flitzer": 1.4, "topf": 1.3, "brocken": 1.8, "seife": 1.3, "knall": 1.4, "waschbaer": .5, "kollege": 1.5, "geist": 1.7, "langfinger": 1.2, "boss": 4.0}
const POLIZEI := {
	"limo": [1, 1.0, 9, "Verfolgungsjagd", "Fahr ihnen hinten drauf, bis sie anhalten!", "auto"],
	"netz": [2, 0.0, 0, "Fangnetz", "Bremst den Gauner vor dir.", "netz"],
	"sirene": [3, 0.0, 0, "Lalülala", "Freie Bahn und Vollgas.", "sirene"],
	"roller": [4, 1.2, 5, "Rollerbande", "Klein und wendig.", "roller"],
	"razzia": [5, 0.0, 0, "Razzia", "Raus aus dem Auto! Keiner entkommt.", "marke"],
	"seifer": [6, 1.4, 4, "Seifenkiste", "Macht die Straße rutschig.", "seife"],
	"laster": [7, 1.8, 3, "Kistenlaster", "Verliert dauernd Kisten.", "zug"],
	"doppel": [8, 1.6, 2, "Welcher war es?", "Nur einer hat Säcke auf dem Dach. Ramm den richtigen!", "doppelt"],
	"torte": [9, 1.6, 3, "Tortenwerfer", "Sahne auf der Scheibe!", "torte"],
	"boss": [10, 0.0, 0, "Dicker Fisch", "Riesig, zäh und richtig sauer.", "krone"],
	"dreh": [11, 1.0, 1, "Dreh", "Heute ist etwas anders.", "eis"],
	"rakete": [13, 2.0, 3, "Raketenauto", "Zischt davon, sobald du nah bist.", "rakete"],
	"panzer": [16, 2.2, 3, "Kissenpanzer", "Schluckt viele Beulen. Sirene hilft.", "sack"],
	"konvoi": [18, 1.5, 1, "Konvoi", "Sie kommen alle auf einmal.", "doppelt"],
	"dreh2": [26, 1.5, 1, "Doppeldreh", "Heute sind zwei Dinge anders.", "mond"]}
const WERT_AUTO := {"limo": 1.0, "roller": .8, "seifer": 1.2, "laster": 1.5, "doppel": 1.4, "torte": 1.3, "rakete": 1.5, "panzer": 1.7, "boss": 5.0}
const BOSSE := [["Der Entenlaster", "ente"], ["Das Farbmonster", "farbtopf"], ["Der Schreckwecker", "wecker"], ["Die rasende Tasse", "tasse"], ["Der Kofferkönig", "koffer"], ["Das Eismonster", "stieleis"]]
const DREHS := ["eis", "dunkel", "enten", "riesig", "mond", "geld"]
const DREHS_AUTO := ["dunkel", "eis", "mond", "enten", "riesig", "knall"]

static func _kopf(l: int, n: int) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = hash("bruchbude-%d-%d" % [l, n]); var h := Levels.haerte(n)
	return {"linie": l, "n": n, "saat": r.randi(), "h": h, "drehs": [], "neu": "", "ort": -1, "tempo": .88 + .42 * h, "sicht": 1.0, "zone": .66, "zeiger": 3.1, "schloss": 1.0, "zeit": 0, "polizei": [], "tiere": 0, "haupt": "", "beute": [], "f": Levels.faktor(n), "r": r}
static func _drehen(p: Dictionary, r: RandomNumberGenerator, zahl: int, aus: Array) -> void:
	for i in zahl:
		var l := aus.duplicate(); for q: String in p.drehs: l.erase(q)
		if p.drehs.has("dunkel"): l.erase("mond")
		if p.drehs.has("mond"): l.erase("dunkel")
		p.drehs.append(l[r.randi() % l.size()])
## Haus aus dem Baukasten, ohne alles, was nur Diebe stört
static func _haus(p: Dictionary, r: RandomNumberGenerator, z: int) -> void:
	var zahl := {}; for m: String in Levels.MECH: zahl[m] = 0
	p.zahl = zahl; var form: Array = [2, 1]; for q: Array in [[3, 1], [2, 2], [3, 2], [4, 2], [3, 3], [4, 3]]: if q[0] * q[1] <= z: form = q
	if form == [3, 1] and r.randf() < .5: form = [2, 2]
	p.raeume = form; var themen: Array = OrtLevel.THEMEN.keys(); p.thema = themen[(int(p.n) * 5 + Levels.welt(p.n) * 3 + 4 * int(p.linie)) % themen.size()]; var th: Dictionary = OrtLevel.THEMEN[p.thema]; p.name = th.namen[r.randi() % (th.namen as Array).size()]; p.farbe = th.schild
static func _schaetze(p: Dictionary, r: RandomNumberGenerator, anz: int, haupt: bool) -> void:
	var th: Dictionary = OrtLevel.THEMEN[p.thema]; var kinds: Array = th.beute; var b := []; var su := 0; var f: float = p.f
	for i in anz: var a: String = kinds[r.randi() % kinds.size()]; var w := int(roundf(Levels.WERT[a] * f / 100.0) * 100); b.append([a, w]); su += w
	if haupt: var w := int(roundf(Levels.WERT[th.haupt] * f / 500.0) * 500); b.append([th.haupt, w]); su += w; p.haupt = th.haupt
	p.beute = b; p.wert = su

# ---------- Wachdienst ----------
static func wache(n: int) -> Dictionary:
	var p := _kopf(1, n); var r: RandomNumberGenerator = p.r; p.erase("r"); var h: float = p.h; var k := (n - 1) % 10 + 1; for m: String in WACHE: if WACHE[m][0] == n: p.neu = m
	var d := (5.0 + 24.0 * h + n * .04) * (.78 + .03 * k); var truppe: Array = []
	if k == 5: return _besuch(p, r, d)
	var z := clampi(1 + int(d / 3.8) + r.randi_range(-1, 1), 2, 9); if n <= 3: z = 2 if n < 3 else 3
	_haus(p, r, z)
	# ---------- Bande zusammenstellen ----------
	if n == 1: truppe = ["dieb", "dieb", "dieb", "dieb"]
	else:
		var pool := []; for m: String in WACHE: if WACHE[m][0] < n and WACHE[m][2] > 0: pool.append(m)
		var da := {}; if p.neu != "" and WACHE[p.neu][2] > 0: truppe.append(p.neu); da[p.neu] = 1; d -= WACHE[p.neu][1]; if p.neu in ["seil", "flitzer", "topf"]: truppe.append(p.neu); da[p.neu] = 2; d -= WACHE[p.neu][1]
		if p.neu == "dreh2": truppe.append("dreh"); da["dreh"] = 1
		if k == 10: d *= .8
		for i in 60:
			if d < 1.0 or truppe.size() > 20: break
			var m: String = "dieb" if r.randf() < .34 else pool[r.randi() % pool.size()]; var e: Array = WACHE[m]
			if da.get(m, 0) >= e[2] or e[1] > d + .4 or (m == "dreh2" and not da.has("dreh")): continue
			truppe.append(m); da[m] = da.get(m, 0) + 1; d -= e[1]
		while truppe.filter(func(m: String) -> bool: return KOPF.has(m)).size() < 5: truppe.append("dieb")
	for m: String in ["band", "eis"]: p.zahl[m] = truppe.count(m)
	_drehen(p, r, truppe.count("dreh") + truppe.count("dreh2"), DREHS)
	truppe = truppe.filter(func(m: String) -> bool: return KOPF.has(m)); p.zahl.schacht = int(truppe.has("schacht") or truppe.has("waschbaer") and r.randf() < .5)
	for i in range(truppe.size() - 1, 0, -1): var j := r.randi() % (i + 1); var q: Variant = truppe[i]; truppe[i] = truppe[j]; truppe[j] = q
	if p.neu in truppe: truppe.erase(p.neu); truppe.insert(0, p.neu)
	p.art = "wache"; p.kollegen = 1 + r.randi() % 2 if truppe.has("kollege") else 0
	if k == 10: p.art = "coup"; p.name = "Der große Coup: " + str(p.name); p.farbe = "3a2a4a"; truppe.insert(truppe.size() / 2, "boss")
	# ---------- Wellen: immer mehr gleichzeitig ----------
	var gleich := 2 + int(h * 4.2 + n * .012 + .3); if n == 1: gleich = 1
	p.gleich = mini(7, gleich); p.trupps = truppe; p.pause = 5.0 - 3.0 * h; _schaetze(p, r, z + 3, n > 3 or k == 10)
	var schutz: bool = k == 10 or (n > 6 and p.haupt != "" and r.randf() < .3); return _ziel_fang(p, schutz)
static func _ziel_fang(p: Dictionary, schutz: bool) -> Dictionary:
	var h: float = p.h; var su := 0; var kopf := int(roundf(2400 * float(p.f) / 100.0) * 100); var zahl := 0; p.kopf = kopf
	for m: String in p.trupps: su += int(kopf * KOPF[m]) * (3 if m == "waschbaer" else 1); zahl += 3 if m == "waschbaer" else 1
	p.koepfe = zahl; p.total = su; var not_ := maxi(2, ceili(zahl * (.6 + .15 * h))); if p.n == 1: not_ = 2
	p.ziel = {"art": "fang", "wert": not_, "text": "Fang %d von %d Dieben" % [not_, zahl]}
	if schutz: p.ziel = {"art": "schutz", "wert": 0, "kind": p.haupt, "text": "Beschütze %s" % Beute.NAME.get(p.haupt, "das Prachtstück")}
	p.par = int(12 + zahl * (6.5 - 2.2 * h) + 2 * (p.raeume[0] * p.raeume[1])); var erst := int(snappedf(su * (float(not_) / zahl if not schutz else .35) * .85, 100))
	var top: float = su * 1.24 + float(p.wert) * .27 + 1800; p.sterne = _stufen(erst, top, h); return p
static func _stufen(erst: int, top: float, h: float) -> Array:
	var o := [erst]; for q: float in [.5, .66, .81, .93 + .06 * h]: o.append(maxi(int(snappedf(top * q, 100)), int(o[-1]) + 800))
	return o
## Level 5 jeder Welt: viele harmlose Gäste, ein paar Langfinger
static func _besuch(p: Dictionary, r: RandomNumberGenerator, d: float) -> Dictionary:
	var n: int = p.n; var h: float = p.h; _haus(p, r, clampi(3 + int(d / 5.0), 3, 8)); p.art = "besuch"; p.farbe = "c2557a"; p.name = "Besuchertag: " + str(p.name); p.neu = "besuch" if n == 5 else ""
	var diebe := 4 + int(h * 6 + n * .02); p.trupps = []; for i in diebe: p.trupps.append("langfinger")
	p.gaeste = 5 + int(h * 9); p.gleich = 2 + int(h * 2.4); p.pause = 4.0 - 2.0 * h; p.kollegen = 0; if n > 11 and r.randf() < .6: _drehen(p, r, 1, ["enten", "riesig", "mond", "eis"])
	_schaetze(p, r, int(p.raeume[0]) * int(p.raeume[1]) + 5, true); return _ziel_fang(p, false)

# ---------- Polizei ----------
static func polizei(n: int) -> Dictionary:
	var p := _kopf(2, n); var r: RandomNumberGenerator = p.r; p.erase("r"); var h: float = p.h; var k := (n - 1) % 10 + 1; for m: String in POLIZEI: if POLIZEI[m][0] == n: p.neu = m
	var d := (2.8 + 15.0 * h + n * .03) * (.78 + .03 * k)
	if k == 5: return _razzia(p, r, d)
	p.art = "jagd"; p.strecke = (Levels.welt(n) + 4 + (n % 3 if n > 5 else 0)) % 6; p.farbe = "3f77c4"; var autos := []; var da := {}
	if n == 1: autos = ["limo", "limo", "limo"]
	else:
		var pool := []; for m: String in POLIZEI: if POLIZEI[m][0] < n and POLIZEI[m][2] > 0: pool.append(m)
		if p.neu != "" and POLIZEI[p.neu][2] > 0: autos.append(p.neu); da[p.neu] = 1; d -= POLIZEI[p.neu][1]
		if p.neu == "dreh2": autos.append("dreh"); da["dreh"] = 1
		if p.neu == "roller": autos.append("roller"); da["roller"] = 2; d -= 1
		if k == 10: d *= .45
		for i in 60:
			if d < 1.0 or autos.size() > 13: break
			var m: String = "limo" if r.randf() < .3 else pool[r.randi() % pool.size()]; var e: Array = POLIZEI[m]
			if da.get(m, 0) >= e[2] or e[1] > d + .4 or (m == "dreh2" and not da.has("dreh")): continue
			autos.append(m); da[m] = da.get(m, 0) + 1; d -= e[1]
		while autos.filter(func(m: String) -> bool: return WERT_AUTO.has(m)).size() < (3 if n < 4 else 4): autos.append("limo")
	_drehen(p, r, autos.count("dreh") + autos.count("dreh2"), DREHS_AUTO); p.gleich = 1 + int(h * 2.6 + .45) + (2 if autos.has("konvoi") else 0); if n < 4: p.gleich = 1
	autos = autos.filter(func(m: String) -> bool: return WERT_AUTO.has(m)); if p.neu in autos: autos.erase(p.neu); autos.insert(0, p.neu)
	p.name = str(Fahrt.WELT[p.strecke].name)
	if k == 10: var b: Array = BOSSE[(n / 10 - 1) % 6]; p.art = "boss"; p.name = b[0]; p.boss = b[1]; p.farbe = "3a2a4a"; autos.append("boss")
	p.trupps = autos; var kopf := int(roundf(4500 * float(p.f) / 100.0) * 100); p.kopf = kopf; var su := 0; for m: String in autos: su += int(kopf * WERT_AUTO[m])
	p.total = su; p.koepfe = autos.size(); var not_ := maxi(1, ceili(autos.size() * (.55 + .15 * h))) if n > 1 else 1; p.ziel = {"art": "stopp", "wert": not_, "text": "Stopp %d von %d Gaunern" % [not_, autos.size()]}
	if k == 10: p.ziel = {"art": "boss", "wert": 1, "text": "Stopp " + _wen(p.name)}
	var lang := 300.0; for m: String in autos: lang += {"boss": 460.0, "panzer": 220.0, "laster": 200.0, "roller": 110.0}.get(m, 180.0) * (1.0 - .13 * (p.gleich - 1))
	p.laenge = int(minf(1500, lang * (1.05 - .15 * h))) / 30 * 30; p.par = 60; var top: float = su * 1.42 + float(p.laenge) * (9 + 3 * h); p.sterne = _stufen(int(snappedf(su * float(not_) / autos.size() * .8, 100)) if k != 10 else int(kopf * 4.5), top, h); return p
static func _wen(s: String) -> String: return s.replace("Der ", "den ").replace("Die ", "die ").replace("Das ", "das ")
## Level 5 jeder Welt: aussteigen und ein Versteck stürmen
static func _razzia(p: Dictionary, r: RandomNumberGenerator, d: float) -> Dictionary:
	var n: int = p.n; var h: float = p.h; _haus(p, r, clampi(3 + int(d / 3.6), 3, 9)); p.art = "razzia"; p.farbe = "2a4a86"; p.name = "Razzia: " + str(p.name); p.neu = "razzia" if n == 5 else ""
	var arten := ["dieb", "dieb", "flitzer"]; for e: Array in [[8, "topf"], [14, "brocken"], [22, "seife"], [32, "geist"], [36, "waschbaer"]]: if n > e[0]: arten.append(e[1])
	p.trupps = []; for i in 6 + int(h * 12 + n * .02): p.trupps.append(arten[r.randi() % arten.size()])
	p.gleich = 99; p.pause = 0.0; p.kollegen = 0; if n > 11 and r.randf() < .6: _drehen(p, r, 1, DREHS)
	_schaetze(p, r, p.trupps.size() + 2, false); return _ziel_fang(p, false)
