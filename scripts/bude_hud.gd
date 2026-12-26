class_name BudeHud
extends Malen
## Ausbau der Bude: jede Verbesserung in bis zu fünf Stufen
var h: Bude
var wackel := ""
var wt := 0.0
func _process(dt: float) -> void: super(dt); wt = maxf(0, wt - dt)
func _draw() -> void:
	_btn.clear(); var a := area(); var y := a.position.y + 12
	var g := euro(Kasse.geld); var gw := wide(bold, g, 22) + 30; var gr := Rect2(a.end.x - gw - 60, y, gw, 40); box(Rect2(gr.position + Vector2(0, 3), gr.size), Color(INK, .4), 20); box(gr, TEAL, 20); txt(bold, gr.position + Vector2(15, 28), g, 22, CREAM)
	var to := Rect2(a.end.x - 52, y, 40, 40); _btn["ton"] = to; box(to, CREAM, 20); _icon("ton" if Sfx.on else "stumm", to.get_center(), INK); knopf("karte", Rect2(a.position.x + 12, y, 124, 44), "Karte", MUST, 18)
	var tall := a.size.x < a.size.y; var l: Array = Kasse.ausbau().keys(); var sp := 1 if tall else 3; var gap := 8.0; var zl := ceili(l.size() / float(sp)); var ch := clampf((a.size.y * .60 - gap * zl) / zl, 50, 66) if tall else clampf((a.size.y * .5 - gap * zl) / zl, 50, 70); var cw := minf(330, (a.size.x - 24 - gap * (sp - 1)) / sp) if not tall else minf(440, a.size.x - 24); var x0 := a.get_center().x - (cw * sp + gap * (sp - 1)) / 2; var y0 := a.end.y - 14 - (ch + gap) * zl
	for i in l.size():
		var n: String = l[i]; var e: Array = Kasse.ausbau()[n]; var st := Kasse.stufe(n); var p := Kasse.preis(n); var kann := p > 0 and Kasse.geld >= p; var r := Rect2(x0 + (i % sp) * (cw + gap), y0 + (i / sp) * (ch + gap), cw, ch); if wackel == n and wt > 0: r.position.x += sin(wt * 50) * 5
		if p > 0: _btn["kauf_" + n] = r
		box(Rect2(r.position + Vector2(0, 4), r.size), INK, 16); box(r, Color("cfe6c8") if p == 0 else CREAM if kann else Color("cfc8b8"), 16, MUST if kann else Color(0, 0, 0, 0), 4 if kann else 0); var m := Vector2(r.position.x + 31, r.get_center().y); draw_circle(m, 22, TEAL if st or kann else Color("8b8878"), true, -1, true); _icon(n, m, CREAM, 1.0)
		var preis := "Fertig" if p == 0 else (str(p / 1000) + "k €" if p < 1000000 else "%.1f Mio" % (p / 1e6)); var pw := wide(bold, preis, 17); txt(bold, Vector2(r.position.x + 60, m.y - 3), e[0], 16, INK, HORIZONTAL_ALIGNMENT_LEFT, cw - 86 - pw)
		var z := 13; var platz := cw - 68 - (62 if Kasse.hoechstens(n) > 1 else 0); while z > 9 and wide(body, e[2], z) > platz: z -= 1
		txt(body, Vector2(r.position.x + 60, m.y + 16), e[2], z, Color("5c5b50")); txt(bold, Vector2(r.end.x - pw - 13, m.y - 3), preis, 17, Color("2f7d58") if p == 0 else INK if kann else RED)
		if Kasse.hoechstens(n) > 1: for j in 5: draw_circle(Vector2(r.end.x - 18 - (4 - j) * 11, m.y + 12), 4.2, TEAL if j < st else Color("b5ae9d"), true, -1, true)
	blase(a, y0 - 52); pops()

func druck(n: String) -> void:
	if n == "ton": Sfx.toggle()
	elif n == "karte": h.karte()
	elif n.begins_with("kauf_"): h.kaufe(n.substr(5))
