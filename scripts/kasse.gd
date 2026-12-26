class_name Kasse
extends RefCounted
## Alles, was bleibt: Geld, Rekorde und Sterne je Level, Ausbauten der Bude
const DATEI := "user://bruchbude.cfg"
## Name, Preis, was es bringt, Spruch beim Kauf
const AUSBAU := {
	"schuhe": ["Flitzeschuhe", 8000, "Schneller laufen und hechten", "Riecht streng, läuft schnell."],
	"sack": ["Riesensack", 12000, "Mehr Beute auf den Rücken", "Da passt sogar Oma rein."],
	"seife": ["Seifenküche", 16000, "Immer Seife dabei, auch im Auto", "Blubb."],
	"rakete": ["Raketenauto", 24000, "Turbo auf der Flucht", "TÜV? Welcher TÜV?"],
	"feder": ["Sprungfeder", 32000, "Über jede Mauer springen", "Boing!"],
	"rudi": ["Waschbär Rudi", 45000, "Klaut mit und schleppt zum Auto", "Rudi zieht ein. Mit Sack und Pfote."],
	"garten": ["Gärtnerei", 60000, "Tarnung als Topfpflanze", "Du bist jetzt ein Gummibaum."],
	"magnet": ["Geldmagnet", 80000, "Zieht Beute durch die Wand", "Alles, was glänzt, kommt mit."],
	"palast": ["Bruchpalast", 250000, "Goldturm. Bringt nichts, muss sein", "Von der Bruchbude zum Palast!"]}
const AUSBAU_WACHE := {
	"sohlen": ["Dienstschuhe", 8000, "Schneller laufen und hechten", "Quietschen kaum noch."],
	"pfeife": ["Trillerpfeife", 12000, "Öfter pfeifen, Diebe erstarren länger", "Trillerlliii!"],
	"kleber": ["Klebefallen", 18000, "Mehr Kaugummi zum Auslegen", "Frisch gekaut."],
	"donut": ["Donutbude", 26000, "Donuts für den Turbo-Sprint", "Mit extra Streuseln."],
	"waldi": ["Wachhund Waldi", 42000, "Schnappt sich Diebe am Hosenboden", "Waldi meldet sich zum Dienst. Wuff."],
	"alarm": ["Alarmanlage", 64000, "Abgeschlossene Türen halten länger", "Düdeldüdel!"],
	"pokal": ["Goldene Wache", 250000, "Riesenstatue. Bringt nichts, muss sein", "Mitarbeiter des Jahrhunderts!"]}
const AUSBAU_POLIZEI := {
	"motor": ["Dicker Motor", 8000, "Schneller dran an den Gaunern", "Wrumm."],
	"stange": ["Rammbock", 14000, "Rammen macht mehr Beulen", "Dotz!"],
	"polster": ["Polsterung", 20000, "Dein Auto hält mehr aus", "Weich wie ein Sofa."],
	"sirene": ["Lalülala", 28000, "Öfter freie Bahn mit Sirene", "Alle Mann zur Seite!"],
	"netz": ["Fangnetze", 40000, "Mehr Netze zum Werfen", "Selbst gehäkelt."],
	"hubi": ["Hubschrauber", 70000, "Wirft Farbbeutel auf die Gauner", "Flapp flapp flapp."],
	"marke": ["Goldene Marke", 250000, "So groß wie ein Haus. Muss sein", "Sheriff von ganz Spielzeugstadt!"]}
## Name, (ungenutzt), was anders ist
const DREHS := {
	"eis": ["Glatteis", 1.5, "Alle rutschen. Du auch!"],
	"dunkel": ["Stromausfall", 1.3, "Stockfinster. Wachen sehen schlecht."],
	"enten": ["Entenplage", 1.2, "Überall Enten. Alle abgelenkt."],
	"riesig": ["Riesenbeute", 2.2, "Doppelt so groß, doppelt so schwer."],
	"mond": ["Mondtag", 1.4, "Alles hüpft. Hechten geht über Mauern!"],
	"doppelt": ["Doppelschicht", 1.8, "Doppelt so viele Wachen."],
	"zwerg": ["Schrumpftag", 1.4, "Du bist winzig. Kaum einer sieht dich."],
	"eile": ["Großalarm", 2.0, "Die Polizei ist schon unterwegs. Schnell!"],
	"knall": ["Knalltag", 1.2, "Neun Stangen Dynamit. Viel Spaß!"],
	"muede": ["Nachtschicht", 1.1, "Die Wachen nicken dauernd ein."],
	"geld": ["Geldregen", 1.0, "Es regnet Münzen. Sammel sie ein!"]}
const PREIS := [1, 2, 4, 7, 12]   # Vielfaches je Stufe
## Drei Levellinien: 0 Dieb, 1 Wachdienst, 2 Polizei. Alles darunter gilt immer für die gewählte Linie, die anderen liegen in _ab
const LINIEN := [["Dieb", "maske", "dc4a3a"], ["Wache", "pfeife", "7b4fa0"], ["Polizei", "marke", "3f77c4"]]
static var linie := 0
static var _ab := {}
static var geld := 0
static var gesamt := 0
static var teile := {}            # Ausbau -> Stufe
static var level := {}            # Nummer -> [Sterne, Punkte]
static var hoch := 1              # bis hierhin frei
static var versuche := {}         # Nummer -> Fehlversuche in Folge
static var ziele := {}            # Meisterstücke, die schon im Garten stehen
static var _da := false

static func hat(n: String) -> bool: return stufe(n) > 0
static func stufe(n: String) -> int: return int(teile.get(n, 0))
static func ausbau() -> Dictionary: return [AUSBAU, AUSBAU_WACHE, AUSBAU_POLIZEI][linie]
static func held() -> Dictionary: return [Game.HERO, Dienst.WACHE, Dienst.POLIZEI][linie]
static func hoechstens(n: String) -> int: return 1 if n in ["palast", "pokal", "marke"] else 5
## Preis der nächsten Stufe, 0 = fertig
static func preis(n: String) -> int: return 0 if stufe(n) >= hoechstens(n) else int(ausbau()[n][1]) * int(PREIS[stufe(n)])
## Andere Linie wählen: eigener Fortschritt, eigene Kasse, eigener Ausbau
static func waehle(l: int) -> void:
	if l == linie: return
	_ab[linie] = _stand(); linie = l; var q: Dictionary = _ab.get(l, {}); geld = int(q.get("geld", 0)); gesamt = int(q.get("gesamt", 0)); hoch = maxi(1, int(q.get("hoch", 1))); level = q.get("level", {}); teile = q.get("teile", {}); versuche = q.get("versuche", {})
static func _stand() -> Dictionary: return {"geld": geld, "gesamt": gesamt, "hoch": hoch, "level": level, "teile": teile, "versuche": versuche}
## Wie weit ist eine Linie? Für die Knöpfe auf der Karte
static func weit(l: int) -> int: return hoch if l == linie else int((_ab.get(l, {}) as Dictionary).get("hoch", 1))
static func lade() -> void:
	if _da: return
	_da = true; var c := ConfigFile.new(); if Buehne.test() or c.load(DATEI) != OK: return
	geld = int(c.get_value("kasse", "geld", 0)); gesamt = int(c.get_value("kasse", "gesamt", 0)); hoch = maxi(1, int(c.get_value("kasse", "hoch", 1)))
	var l: Variant = c.get_value("level", "alle", {}); if l is Dictionary: level = l
	for i in Game.ORTE.size(): if c.get_value("ziele", str(i), false): ziele[i] = true
	for n: String in AUSBAU: var w: Variant = c.get_value("teile", n, 0); if int(w) > 0: teile[n] = mini(int(w), hoechstens(n))
	for i: int in [1, 2]: var q: Variant = c.get_value("linien", str(i), {}); if q is Dictionary: _ab[i] = q
	waehle(clampi(int(c.get_value("linien", "zuletzt", 0)), 0, 2))
static func sichere() -> void:
	if Buehne.test(): return
	var c := ConfigFile.new(); _ab[linie] = _stand(); var d: Dictionary = _ab.get(0, {}); c.set_value("kasse", "geld", d.get("geld", 0)); c.set_value("kasse", "gesamt", d.get("gesamt", 0)); c.set_value("kasse", "hoch", d.get("hoch", 1)); c.set_value("level", "alle", d.get("level", {}))
	for i: int in ziele: c.set_value("ziele", str(i), true)
	var te: Dictionary = d.get("teile", {}); for n: String in te: c.set_value("teile", n, te[n])
	for i: int in [1, 2]: if _ab.has(i): c.set_value("linien", str(i), _ab[i])
	c.set_value("linien", "zuletzt", linie); c.save(DATEI)
static func plus(n: int) -> void: geld += n; gesamt += n; sichere()
static func kaufe(n: String) -> bool:
	var p := preis(n); if p == 0 or geld < p: return false
	geld -= p; teile[n] = stufe(n) + 1; sichere(); return true
static func sterne(n: int) -> int: return int(level.get(n, [0, 0])[0])
static func punkte(n: int) -> int: return int(level.get(n, [0, 0])[1])
static func alle_sterne() -> int:
	var s := 0; for n: int in level: s += int(level[n][0])
	return s
static func versuch(n: int) -> void: versuche[n] = versuche.get(n, 0) + 1

## Nach dem Level: Punkte zusammenzählen, Rekord und Sterne merken, Geld auszahlen
static func abrechnung(d: Dictionary, anteil: float, trick: int, heil: bool) -> Dictionary:
	var p: Dictionary = d.plan; var zeilen := []; var beute := int(int(d.beute) * (anteil if heil else .1)); zeilen.append(["Beute" if heil else "Kleingeld aus der Socke", beute]); if trick > 0: zeilen.append(["Trickgeld", trick])
	if heil and p.art != "flucht":
		if not d.alarm: var l := int(snappedf(p.total * .25, 100)); zeilen.append(["Leise-Bonus", l])
		var t := int(maxf(0, float(p.par) - float(d.zeit))) * 80; if t > 0: zeilen.append(["Tempo-Bonus", t])
	return _buche(p, zeilen, heil)
## Punkte festhalten: Rekord, Sterne, nächstes Level, Geld. Zeilen sind [Text, Punkte]
static func _buche(p: Dictionary, zeilen: Array, heil: bool) -> Dictionary:
	var n: int = p.n; var summe := 0; for z: Array in zeilen: summe += int(z[1])
	var st := Levels.sterne(p, summe, heil) if n > 0 else 0; var vor := punkte(n); var q := {"n": n, "heil": heil, "zeilen": zeilen, "summe": summe, "sterne": st, "vorher": sterne(n), "rekord": heil and summe > vor, "alt": vor, "erstes": heil and not level.has(n), "plan": p}
	if n > 0:
		if heil:
			level[n] = [maxi(sterne(n), st), maxi(vor, summe)]; hoch = maxi(hoch, n + 1); versuche.erase(n)
			if p.art == "meister": ziele[int(p.ort)] = true
		else: versuch(n)
	plus(summe); return q
