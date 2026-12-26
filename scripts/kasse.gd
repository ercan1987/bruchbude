class_name Kasse
extends RefCounted
## Alles, was bleibt: Geld, Sterne, Ausbauten der Bude und der Dreh je Ort
const DATEI := "user://bruchbude.cfg"
## Name, Preis, was es bringt, Spruch beim Kauf
const AUSBAU := {
	"schuhe": ["Flitzeschuhe", 8000, "Schneller und öfter hechten", "Riecht streng, läuft schnell."],
	"sack": ["Riesensack", 12000, "Mehr Beute auf den Rücken", "Da passt sogar Oma rein."],
	"seife": ["Seifenküche", 16000, "Immer Seife dabei, auch im Auto", "Blubb."],
	"rakete": ["Raketenauto", 24000, "Turbo auf der Flucht", "TÜV? Welcher TÜV?"],
	"feder": ["Sprungfeder", 32000, "Über jede Mauer springen", "Boing!"],
	"rudi": ["Waschbär Rudi", 45000, "Klaut mit und schleppt zum Auto", "Rudi zieht ein. Mit Sack und Pfote."],
	"garten": ["Gärtnerei", 60000, "Tarnung als Topfpflanze", "Du bist jetzt ein Gummibaum."],
	"magnet": ["Geldmagnet", 80000, "Zieht Beute durch die Wand", "Alles, was glänzt, kommt mit."],
	"palast": ["Bruchpalast", 250000, "Goldturm. Bringt nichts, muss aber sein", "Von der Bruchbude zum Palast!"]}
## Name, Geldfaktor, was anders ist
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
static var geld := 0
static var best := {}             # Ort -> [Sterne, Beute]
static var teile := {}
static var dreh := {}             # Ort -> Dreh, "" = normal
static var gespielt := {}         # Ort -> wie oft
static var gesamt := 0
static var _da := false

static func hat(n: String) -> bool: return teile.has(n)
static func lade() -> void:
	if _da: return
	_da = true; var c := ConfigFile.new(); if Buehne.test() or c.load(DATEI) != OK: return
	geld = int(c.get_value("kasse", "geld", 0)); gesamt = int(c.get_value("kasse", "gesamt", 0))
	for i in Game.ORTE.size():
		var b: Variant = c.get_value("best", str(i), []); if b is Array and (b as Array).size() == 2: best[i] = b
		var d: Variant = c.get_value("dreh", str(i), ""); if d is String and DREHS.has(d): dreh[i] = d
		var n: Variant = c.get_value("gespielt", str(i), 0); if n is int and n > 0: gespielt[i] = n
	for n: String in AUSBAU: if c.get_value("teile", n, false): teile[n] = true
static func sichere() -> void:
	if Buehne.test(): return
	var c := ConfigFile.new(); c.set_value("kasse", "geld", geld); c.set_value("kasse", "gesamt", gesamt)
	for i: int in best: c.set_value("best", str(i), best[i])
	for i: int in dreh: c.set_value("dreh", str(i), dreh[i])
	for i: int in gespielt: c.set_value("gespielt", str(i), gespielt[i])
	for n: String in teile: c.set_value("teile", n, true)
	c.save(DATEI)
static func plus(n: int) -> void: geld += n; gesamt += n; sichere()
static func sterne(i: int, n: int, beute: int) -> void: var b: Array = best.get(i, [0, 0]); best[i] = [maxi(b[0], n), maxi(b[1], beute)]
static func kaufe(n: String) -> bool:
	if hat(n) or geld < AUSBAU[n][1]: return false
	geld -= AUSBAU[n][1]; teile[n] = true; sichere(); return true
## Nach jedem Versuch ein neuer Dreh. Nie zweimal derselbe hintereinander
static func wuerfle(i: int) -> void:
	gespielt[i] = gespielt.get(i, 0) + 1; var l: Array = DREHS.keys(); l.erase(dreh.get(i, "")); for j: int in dreh: if j != i and l.size() > 4: l.erase(dreh[j])
	dreh[i] = l.pick_random(); sichere()
static func faktor(i: int) -> float: var d: String = dreh.get(i, ""); return DREHS[d][1] if d != "" else 1.0
