class_name KarteHud
extends Malen
## Anzeige der Karte: Nummern, Sterne, Levelfenster und Auswertung
var k: Karte
var auf := 0.0
var _klang := 0
func _process(dt: float) -> void: super(dt); auf += dt
func _draw() -> void:
	_btn.clear(); var a := area(); _karte(a)
	match k.modus:
		"start": _start(a)
		"bilanz": _bilanz(a)
func level_bei(p: Vector2) -> int:
	var o := 0; var bd := 44.0
	for n in range(maxi(1, int(k.roll) - 5), int(k.roll) + 14):
		for v: Vector3 in [Karte.platz(n) + Vector3(0, .3, 0), Karte.platz(n) + Vector3(signf(Karte.platz(n).x + .001) * 2.45, .8, -.3)]: var d := on_screen(v).distance_to(p); if d < bd: bd = d; o = n
	return o
func sterne(m: Vector2, n: int, r: float, da: int, leer := Color("d5cdbb")) -> void: for i in n: _star(m + Vector2((i - (n - 1) * .5) * r * 2.15, 0), r, MUST if i < da else leer)

func _karte(a: Rect2) -> void:
	var eng := a.size.x < a.size.y; var gr := on_screen(Karte.platz(int(k.roll) + 1) + Vector3(1, 0, 0)).distance_to(on_screen(Karte.platz(int(k.roll) + 1))) / 20.0
	for n in range(maxi(1, int(k.roll) - 6), int(k.roll) + 15):
		var p := on_screen(Karte.platz(n) + Vector3(0, .42, 0)); if p.y < -30 or p.y > size.y + 30: continue
		var frei := n <= Kasse.hoch; var z := int((25 if n < 100 else 20) * gr)
		if n != k.held_n or k.huepf >= 0: rand(bold, p + Vector2(-60, z * .36), str(n), z, CREAM if frei else Color("8b8878"), MITTE, 120, int(8 * gr) if frei else 0, INK)
		else: rand(bold, p + Vector2(-60, 38 * gr), str(n), int(z * .8), CREAM, MITTE, 120, int(8 * gr), INK)
		if Kasse.level.has(n):
			var m := p + Vector2(0, (28.0 if n != k.held_n else 48.0) * gr); for i in 5: var q := m + Vector2((i - 2) * 11.5 * gr, -absf(i - 2) * 2.2 * gr); _star(q + Vector2(0, 1.5), 7.4 * gr, INK); _star(q, 6.0 * gr, MUST if i < Kasse.sterne(n) else Color("9aa3a8"))
	# Weltname am Lineal
	for w in range(maxi(1, int(k.roll) / 10), int(k.roll) / 10 + 3): var p := on_screen(Vector3(0, .3, -w * 10 * Karte.S + Karte.S / 2)); if p.y > -20 and p.y < size.y: var s := "Welt %d: %s" % [w + 1, Levels.WELTEN[Karte.tisch(w)]]; var b2 := wide(bold, s, 17) + 34; box(Rect2(p.x - b2 / 2, p.y - 15, b2, 32), INK, 16); txt(bold, Vector2(p.x - b2 / 2, p.y + 7), s, 17, MUST, MITTE, b2)
	# Kopfzeile
	var y := a.position.y + 12; var t := Rect2(a.end.x - 52, y, 40, 40); _btn["ton"] = t; box(t, CREAM, 20); _icon("ton" if Sfx.on else "stumm", t.get_center(), INK)
	var e := euro(Kasse.geld); var ew := wide(bold, e, 20) + 28; box(Rect2(a.end.x - 60 - ew, y + 3, ew, 40), Color(INK, .4), 20); box(Rect2(a.end.x - 60 - ew, y, ew, 40), TEAL, 20); txt(bold, Vector2(a.end.x - 60 - ew + 14, y + 27), e, 20, CREAM)
	var st := str(Kasse.alle_sterne()); var sw := wide(bold, st, 20) + 50; box(Rect2(a.position.x + 12, y + 3, sw, 40), Color(INK, .4), 20); box(Rect2(a.position.x + 12, y, sw, 40), CREAM, 20); _star(Vector2(a.position.x + 33, y + 20), 13, MUST); txt(bold, Vector2(a.position.x + 50, y + 27), st, 20, INK)
	if k.roll < 2.4 and k.modus == "karte": var al := clampf(2.4 - k.roll, 0, 1); var tz := int(minf(a.size.x * .125, 64)); var ty := y + (100 if eng else 58) + tz; rand(bold, Vector2(a.position.x, ty + 5), "BRUCHBUDE", tz, Color(INK, al), MITTE, a.size.x, 14, Color(INK, al)); rand(bold, Vector2(a.position.x, ty), "BRUCHBUDE", tz, Color(RED, al), MITTE, a.size.x, 12, Color(CREAM, al))
	if k.modus != "karte": return
	_linien(a)
	# Fußzeile: Bude und Weiterspielen
	var fy := a.end.y - 72; var kann := Kasse.ausbau().keys().filter(func(i: String) -> bool: return Kasse.preis(i) > 0 and Kasse.geld >= Kasse.preis(i)).size(); var bw := 118.0; var gw := minf(300, a.size.x - bw - 36); var x := a.position.x + 12.0 if eng else a.get_center().x - (bw + gw + 12) / 2
	knopf("bude", Rect2(x, fy, bw, 56), ["      Bude", "      Stube", "      Revier"][Kasse.linie], CREAM, 18 if Kasse.linie == 0 else 16); _icon("haus", Vector2(x + 28, fy + 28), RED, 1.0); if kann: draw_circle(Vector2(x + bw - 6, fy + 4), 14, RED, true, -1, true); txt(bold, Vector2(x + bw - 26, fy + 10), str(kann), 16, CREAM, MITTE, 40)
	knopf("spielen", Rect2(x + bw + 12, fy + sin(b.t * 4) * 2, gw, 56), "Level %d spielen" % Kasse.hoch, MUST, 21)
	if absf(k.roll - Kasse.hoch) > 5.5: var q := Vector2(a.end.x - 40, fy - 46); var ob := 1.0 if k.roll > Kasse.hoch else -1.0; _btn["zurueck"] = Rect2(q - Vector2(30, 30), Vector2(60, 60)); draw_circle(q, 25, CREAM, true, -1, true); draw_colored_polygon(PackedVector2Array([q + Vector2(-11, -5 * ob), q + Vector2(11, -5 * ob), q + Vector2(0, 10 * ob)]), RED)
	blase(a, fy - 56)

## Umschalter: Dieb, Wachdienst, Polizei
func _linien(a: Rect2) -> void:
	var eng := a.size.x < 700; var w := minf(a.size.x - 24, 400.0) / 3; var x0 := a.get_center().x - w * 1.5; var y := a.position.y + (64 if eng else 12); box(Rect2(x0 - 4, y - 1, w * 3 + 8, 48), Color(INK, .55), 24)
	for i in 3:
		var e: Array = Kasse.LINIEN[i]; var an := i == Kasse.linie; var r := Rect2(x0 + i * w + 2, y + 2, w - 4, 42); if not an: _btn["linie%d" % i] = r.grow(3)
		box(r, Color(e[2]) if an else Color(CREAM, .16), 21, CREAM if an else Color(0, 0, 0, 0), 3 if an else 0); var s: String = e[0]; var z := 16; while z > 10 and wide(bold, s, z) > w - 50: z -= 1
		var tw := wide(bold, s, z); var mx := r.get_center().x - tw / 2 - 13; _icon(e[1], Vector2(mx + 1, r.get_center().y), CREAM, .82); txt(bold, Vector2(mx + 18, r.get_center().y + z * .36), s, z, CREAM)
func _fenster(a: Rect2, h: float) -> Rect2:
	var q := 1 - pow(1 - clampf(auf * 3.2, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, size), Color(INK, .4 * q)); var w := minf(420, a.size.x - 24); h = minf(h, a.size.y - 16); var r := Rect2(a.get_center().x - w / 2 if a.size.x < 760 else a.end.x - w - 40, a.get_center().y - h / 2 + (1 - q) * 420, w, h); box(Rect2(r.position + Vector2(0, 7), r.size), Color(INK, .5), 28); box(r, CREAM, 28); return r
## Vor dem Level: Ziel, Neues, Drehs, Rekord
func _start(a: Rect2) -> void:
	var p := Levels.plan(k.wahl); var neu: bool = p.neu != ""; var dr: Array = p.drehs; var zeilen := int(neu) + int(dr.size() > 0); var r := _fenster(a, 318.0 + zeilen * 66); var o := r.position; var w := r.size.x; var f := r.size.y / (318.0 + zeilen * 66); var c := Color(p.farbe)
	box(Rect2(o + Vector2(0, 0), Vector2(w, 82 * f)), c, 28); draw_rect(Rect2(o + Vector2(0, 40 * f), Vector2(w, 42 * f)), c); txt(bold, o + Vector2(24, 36 * f), "Level %d" % k.wahl, 27, CREAM); var nz := 18; while nz > 12 and wide(body, p.name, nz) > w - 48: nz -= 1
	txt(body, o + Vector2(24, 65 * f), p.name, nz, Color(CREAM, .92)); var x := Rect2(r.end.x - 50, o.y + 10, 38, 38); _btn["zu"] = x.grow(6); draw_circle(x.get_center(), 18, Color(INK, .35), true, -1, true); for s: float in [-1, 1]: draw_line(x.get_center() + Vector2(-7, -7 * s), x.get_center() + Vector2(7, 7 * s), CREAM, 3.4, true)
	var y := o.y + 100 * f; var ic: String = {"beute": "sack", "haupt": "krone", "tiere": "pinguin", "flucht": "auto", "fang": "maske", "schutz": "krone", "stopp": "auto", "boss": "krone"}[p.ziel.art]; draw_circle(Vector2(o.x + 44, y + 22 * f), 22, TEAL, true, -1, true); _icon(ic, Vector2(o.x + 44, y + 22 * f), CREAM, 1.0); txt(body, Vector2(o.x + 78, y + 14 * f), "Ziel", 14, GRAU); var zt: String = p.ziel.text; var zz := 19; while zz > 12 and wide(bold, zt, zz) > w - 98: zz -= 1
	txt(bold, Vector2(o.x + 78, y + 36 * f), zt, zz, INK); y += 58 * f
	if neu: var m: Array = Levels.neues(p); _zeile(Rect2(o.x + 16, y, w - 32, 58 * f), Color("ffe2a0"), m[5], "Neu: " + str(m[3]), m[4]); y += 66 * f
	if dr.size(): var e: Array = Kasse.DREHS[dr[0]]; _zeile(Rect2(o.x + 16, y, w - 32, 58 * f), Color("cfe3f2"), dr[0], "Heute: " + " + ".join(dr.map(func(i: String) -> String: return Kasse.DREHS[i][0])), e[2]); y += 66 * f
	# Rekord und Sterne
	var da := Kasse.sterne(k.wahl); sterne(Vector2(o.x + w / 2, y + 24 * f), 5, 17 * minf(1, f + .1), da); var re := Kasse.punkte(k.wahl); txt(body, Vector2(o.x, y + 64 * f), ("Dein Rekord: %s" % _pkt(re)) + ("   Nächster Stern: %s" % _pkt(p.sterne[da]) if da > 0 and da < 5 else "") if re else "5 Sterne ab %s Punkten" % _pkt(p.sterne[4]), 15, GRAU, MITTE, w)
	knopf("los", Rect2(o.x + 24, r.end.y - 74 * f, w - 48, 56 * f), "Los!", MUST, 24, auf > .25)
	if Kasse.versuche.get(k.wahl, 0) >= 2: txt(body, Vector2(o.x, r.end.y - 82 * f), ["Die Wachen sind schon etwas müde.", "Die Diebe sind schon etwas müde.", "Die Gauner sind schon etwas müde."][Kasse.linie], 14, Color("2f7d58"), MITTE, w)
func _zeile(r: Rect2, c: Color, ic: String, t: String, s: String) -> void:
	box(r, c, 16); var m := Vector2(r.position.x + 30, r.get_center().y); draw_circle(m, 20, INK, true, -1, true); _icon(ic, m, CREAM, .88); var z := 17; while z > 11 and wide(bold, t, z) > r.size.x - 72: z -= 1
	txt(bold, Vector2(r.position.x + 60, m.y - 4), t, z, INK); z = 14; while z > 9 and wide(body, s, z) > r.size.x - 72: z -= 1
	txt(body, Vector2(r.position.x + 60, m.y + 16), s, z, Color("5c5b50"))
static func _pkt(n: int) -> String: return Malen.euro(n).trim_suffix(" €")

## Nach dem Level: Punkte laufen hoch, Sterne springen auf
func _bilanz(a: Rect2) -> void:
	var q := k.bilanz; var t := k.uhr; auf = t - .35; var z: Array = q.zeilen; var r := _fenster(a, 316.0 + z.size() * 28); var o := r.position; var w := r.size.x; var f := r.size.y / (316.0 + z.size() * 28); var heil: bool = q.heil; var p: Dictionary = q.plan
	txt(bold, o + Vector2(0, 42 * f), ("Level %d geschafft!" % q.n) if heil else str(q.get("grund", "Gestoppt!")), 28, TEAL if heil else RED, MITTE, w); var s0 := 1.0 + z.size() * .28; var su := int(int(q.summe) * clampf((t - s0) / 1.3, 0, 1)); var y := o.y + 92 * f
	# Sterne: jeder springt auf, sobald die Punkte seine Marke erreichen
	var n := 0
	for i in 5:
		var an: bool = heil and i < q.sterne and t > s0 and su >= mini(p.sterne[i], q.summe); if an: n += 1
		var m := Vector2(o.x + w / 2 + (i - 2) * 58, y + absf(i - 2) * 6 * f); var gr := 25.0 - absf(i - 2) * 2; var seit := t - float(get_meta("st%d" % i, t)); if an and not has_meta("st%d" % i): set_meta("st%d" % i, t); Sfx.play("kasse", -1, 1 + i * .13); b.shake = .25
		_star(m + Vector2(0, 3), gr + 4, INK); _star(m, gr * (1 + (maxf(0, .5 - seit * 1.6) if an else 0.0)), MUST if an else Color("d5cdbb"))
	y = o.y + 146 * f
	for i in z.size(): var al := clampf((t - .9 - i * .28) * 4, 0, 1); txt(body, Vector2(o.x + 28, y + i * 28 * f), z[i][0], 17, Color(GRAU, al)); txt(bold, Vector2(o.x + 28, y + i * 28 * f), "+ " + _pkt(z[i][1]), 18, Color(INK, al), HORIZONTAL_ALIGNMENT_RIGHT, w - 56)
	y += z.size() * 28 * f + 34 * f; txt(bold, Vector2(o.x, y), _pkt(su), int(44 * minf(1, f + .1)), INK, MITTE, w); y += 24 * f; var fertig := t > s0 + 1.5
	if fertig and heil: txt(bold if q.rekord else body, Vector2(o.x, y), ("Neuer Rekord!" if q.alt > 0 else "Erster Rekord!") if q.rekord else "Dein Rekord: %s" % _pkt(Kasse.punkte(q.n)), 17, Color("c2557a") if q.rekord else GRAU, MITTE, w)
	elif fertig: txt(body, Vector2(o.x, y), "Kleingeld ist trotzdem in der Kasse." if Kasse.linie == 0 else "Der Trostpreis ist trotzdem in der Kasse.", 15, GRAU, MITTE, w)
	if fertig and heil and q.sterne < 5 and not q.rekord or fertig and heil and q.sterne < 5: txt(body, Vector2(o.x, y + 22 * f), "%d. Stern ab %s" % [q.sterne + 1, _pkt(p.sterne[q.sterne])], 14, GRAU, MITTE, w)
	var bw := (w - 52) / 2; knopf("nochmal", Rect2(o.x + 20, r.end.y - 68 * f, bw, 50 * f), "Noch mal", Color("e4dac4") if heil else MUST, 18, t > .9); knopf("weiter", Rect2(o.x + 32 + bw, r.end.y - 68 * f, bw, 50 * f), "Weiter" if heil else "Karte", MUST if heil else Color("e4dac4"), 18, t > .9)

func druck(n: String) -> void:
	if n.begins_with("linie"): k.linie(int(n.substr(5))); return
	match n:
		"ton": Sfx.toggle()
		"bude": k.bude()
		"spielen": k.oeffne(Kasse.hoch)
		"zurueck": k.ziel = Kasse.hoch + .2; Sfx.play("klick")
		"zu": k.zu()
		"los": k.los(k.wahl)
		"nochmal": k.los(int(k.bilanz.n))
		"weiter":
			if k.bilanz.heil: k.weiter()
			else: k.zu()
