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
static func hoechstens(n: String) -> int: return 1 if n == "palast" else 5
## Preis der nächsten Stufe, 0 = fertig
static func preis(n: String) -> int: return 0 if stufe(n) >= hoechstens(n) else int(AUSBAU[n][1]) * int(PREIS[stufe(n)])
static func lade() -> void:
	if _da: return
	_da = true; var c := ConfigFile.new(); if Buehne.test() or c.load(DATEI) != OK: return
	geld = int(c.get_value("kasse", "geld", 0)); gesamt = int(c.get_value("kasse", "gesamt", 0)); hoch = maxi(1, int(c.get_value("kasse", "hoch", 1)))
	var l: Variant = c.get_value("level", "alle", {}); if l is Dictionary: level = l
	for i in Game.ORTE.size(): if c.get_value("ziele", str(i), false): ziele[i] = true
	for n: String in AUSBAU: var w: Variant = c.get_value("teile", n, 0); if int(w) > 0: teile[n] = mini(int(w), hoechstens(n))
static func sichere() -> void:
	if Buehne.test(): return
	var c := ConfigFile.new(); c.set_value("kasse", "geld", geld); c.set_value("kasse", "gesamt", gesamt); c.set_value("kasse", "hoch", hoch); c.set_value("level", "alle", level)
	for i: int in ziele: c.set_value("ziele", str(i), true)
	for n: String in teile: c.set_value("teile", n, teile[n])
	c.save(DATEI)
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
	var p: Dictionary = d.plan; var n: int = p.n; var zeilen := []; var beute := int(int(d.beute) * (anteil if heil else .1)); zeilen.append(["Beute" if heil else "Kleingeld aus der Socke", beute]); if trick > 0: zeilen.append(["Trickgeld", trick])
	var summe := beute + trick
	if heil and p.art != "flucht":
		if not d.alarm: var l := int(snappedf(p.total * .25, 100)); zeilen.append(["Leise-Bonus", l]); summe += l
		var t := int(maxf(0, float(p.par) - float(d.zeit))) * 80; if t > 0: zeilen.append(["Tempo-Bonus", t]); summe += t
	var st := Levels.sterne(p, summe, heil) if n > 0 else 0; var vor := punkte(n); var q := {"n": n, "heil": heil, "zeilen": zeilen, "summe": summe, "sterne": st, "vorher": sterne(n), "rekord": heil and summe > vor, "alt": vor, "erstes": heil and not level.has(n), "plan": p}
	if n > 0:
		if heil:
			level[n] = [maxi(sterne(n), st), maxi(vor, summe)]; hoch = maxi(hoch, n + 1); versuche.erase(n)
			if p.art == "meister": ziele[int(p.ort)] = true
		else: versuch(n)
	plus(summe); return q
