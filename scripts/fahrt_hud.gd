class_name FahrtHud
extends Malen
## Anzeige der Flucht: Säcke, Weg bis nach Hause, Seife und Turbo
var f: Fahrt
func on_screen(p: Vector3) -> Vector2: return b.cam.unproject_position(f.verbogen(p))
func _draw() -> void:
	_btn.clear(); var a := area(); var eng := a.size.x < 620; var p := a.position + Vector2(12, 12)
	# Säcke auf dem Dach
	var n := f.voll; var bw := 22 + n * 27.0; box(Rect2(p + Vector2(0, 3), Vector2(bw, 42)), Color(INK, .35), 21); box(Rect2(p, Vector2(bw, 42)), CREAM, 21)
	for i in n: var da := i < f.saecke; _icon("sack", p + Vector2(24 + i * 27, 22), Color("b98a55") if da else Color("d5cdbb"), 1.05 if da else .8)
	var e := euro(int(f.d.beute) * f.saecke / f.voll); var ew := wide(bold, e, 19) + 26; var q := p + Vector2(bw + 8, 0) if not eng else p + Vector2(0, 48); box(Rect2(q, Vector2(ew, 42 if not eng else 34)), TEAL, 17); txt(bold, q + Vector2(13, 28 if not eng else 24), e, 19, CREAM)
	var rechts := q.x + ew; var g := f.trick + int(f.d.trick); if g > 0: var m := "Trick " + euro(g); var mw := wide(body, m, 17) + 24; var r := Vector2(q.x + ew + 8, q.y + (5 if not eng else 2)); box(Rect2(r, Vector2(mw, 31)), Color("ff9fb8"), 15); txt(body, r + Vector2(12, 21), m, 17, INK); rechts = r.x + mw
	var t := Rect2(a.end.x - 52, a.position.y + 12, 40, 40); _btn["ton"] = t; box(t, CREAM, 20); _icon("ton" if Sfx.on else "stumm", t.get_center(), INK)
	# Weg nach Hause
	var w := minf(280, a.end.x - 84 - rechts - 34) if not eng else a.size.x - 76; var y := a.position.y + (33 if not eng else 112); var x0 := a.end.x - 84 - w if not eng else a.position.x + 30; var k := clampf(f.s / f.laenge, 0, 1)
	draw_line(Vector2(x0, y), Vector2(x0 + w, y), Color(INK, .55), 11, true); draw_line(Vector2(x0, y), Vector2(x0 + w * k, y), MUST, 7, true); draw_circle(Vector2(x0 + w, y), 17, CREAM, true, -1, true); _icon("haus", Vector2(x0 + w, y), RED, .85); draw_circle(Vector2(x0 + w * k, y), 13, RED, true, -1, true); _icon("auto", Vector2(x0 + w * k, y), CREAM, .62)
	# Polizei von hinten
	for c in f.cops:
		var rel: float = c.s - f.s
		if c.st == "raus": continue
		if rel < -4.0: var u := Vector2(clampf(on_screen(Vector3(c.x, 0, -f.s)).x, a.position.x + 30, a.end.x - 30), a.end.y - (24 if not eng else 130)); var bl := fmod(f.clock, .3) < .15; draw_circle(u, 17, Color("3f77c4") if bl else RED, true, -1, true); draw_colored_polygon(PackedVector2Array([u + Vector2(-8, 5), u + Vector2(8, 5), u + Vector2(0, -9)]), CREAM)
		elif c.st == "zielt": var u := on_screen(Vector3(c.x, 2.6, -c.s)); draw_circle(u, 19, RED, true, -1, true); txt(bold, u + Vector2(-20, 9), "!", 25, CREAM, MITTE, 40); var r := signf(f.x - c.x); draw_colored_polygon(PackedVector2Array([u + Vector2(r * 24, -9), u + Vector2(r * 24, 9), u + Vector2(r * 38, 0)]), RED)
	for o in f.dinge: if o.art == "sack": var u := on_screen(Vector3(o.x, o.y + 2.2, -o.s)); draw_colored_polygon(PackedVector2Array([u + Vector2(-14, -16), u + Vector2(14, -16), u + Vector2(0, 5)]), MUST)
	# Knöpfe
	var ry := a.end.y - (66 if not eng else 86); _rund("seife", Vector2(a.end.x - 62, ry), "seife" if f.d.dreh != "knall" else "dyn", f.seife, "Werfen")
	if Kasse.hat("rakete"): _rund("turbo", Vector2(a.end.x - 162, ry) if not eng else Vector2(a.position.x + 62, ry), "rakete", f.raketen, "Turbo")
	if f.clock < 2.6: var al := clampf(minf(f.clock * 4, (2.6 - f.clock) * 3), 0, 1); rand(bold, Vector2(a.position.x, a.get_center().y - 40), f.w.name, 24 if eng else 34, Color(CREAM, al), MITTE, a.size.x, 12, Color(INK, al))
	pops(); blase(a, a.end.y - (120 if not eng else 190))
	if f.state == "gestoppt": rand(bold, Vector2(a.position.x, a.get_center().y), "Gestoppt!", 52, RED, MITTE, a.size.x, 16, CREAM)
func _rund(n: String, q: Vector2, ic: String, k: int, s: String) -> void:
	_btn[n] = Rect2(q - Vector2(48, 48), Vector2(96, 96)); draw_circle(q + Vector2(0, 4), 42, Color(INK, .4), true, -1, true); draw_circle(q, 42, CREAM if k else Color(CREAM, .5), true, -1, true); _icon(ic, q + Vector2(0, -5), INK, 1.35, 1.0 if k else .4); txt(body, q + Vector2(-40, 30), s, 13, INK, MITTE, 80); draw_circle(q + Vector2(31, -29), 14, RED if k else Color("9aa3a8"), true, -1, true); txt(bold, q + Vector2(17, -23), str(k), 15, CREAM, MITTE, 28)
func druck(n: String) -> void:
	match n:
		"ton": Sfx.toggle()
		"seife": f.wirf_seife()
		"turbo": f.zuende()
