class_name StreifeHud
extends FahrtHud
## Anzeige im Streifenwagen: Beulen, Ziel, Weg bis zur Tischkante, Zustand der Gauner, Netz und Sirene
var ziel_t := 0.0
var sahne := 0.0
func _process(dt: float) -> void: super(dt); ziel_t = maxf(0, ziel_t - dt); sahne = maxf(0, sahne - dt)
func _draw() -> void:
	_btn.clear(); var q := f as Streife; var a := area(); var eng := a.size.x < 620; var p := a.position + Vector2(12, 12); var plan: Dictionary = q.d.plan
	if sahne > 0:
		var al := clampf(sahne * 1.6, 0, 1); for i in 13: var m := Vector2(fmod(i * .371 + .13, 1.0) * size.x, fmod(i * .233 + .2, .82) * size.y + (2.4 - sahne) * 26); var r := (54.0 + (i * 37 % 60)) * (.75 if eng else 1.0); draw_circle(m, r, Color(1, .985, .94, al), true, -1, true); draw_circle(m + Vector2(-r * .25, -r * .3), r * .4, Color(1, 1, 1, al), true, -1, true)
	# Beulen: so viel hält das Auto noch aus
	var n := q.voll; var sch := minf(24.0, 150.0 / n); var bw := 24 + n * sch; box(Rect2(p + Vector2(0, 3), Vector2(bw, 40)), Color(INK, .35), 20); box(Rect2(p, Vector2(bw, 40)), CREAM, 20)
	for i in n: var da := i < q.saecke; _icon("auto", p + Vector2(12 + sch * .5 + i * sch, 21), Color("3f77c4") if da else Color("d5cdbb"), .74 if da else .6)
	var fs := ("%d / %d gestoppt" % [q.gestoppt, plan.ziel.wert]) if plan.ziel.art == "stopp" else str(plan.name); var ok := q.ziel_da(); var fz := 16; while fz > 11 and wide(bold, fs, fz) > 190: fz -= 1
	var fw := wide(bold, fs, fz) + 44; var fp := p + Vector2(bw + 8, 4) if eng else p + Vector2(0, 46); var gz := 1 + .12 * minf(1, ziel_t) * absf(sin(ziel_t * 9)); if eng and fp.x + fw > a.end.x - 60: fp = p + Vector2(0, 92)
	box(Rect2(fp, Vector2(fw * gz, 32)), Color("63d68a") if ok else INK, 16); _icon("maske" if plan.ziel.art == "stopp" else "krone", fp + Vector2(19, 16), INK if ok else MUST, .68); txt(bold, fp + Vector2(34, 22), fs, fz, INK if ok else CREAM)
	var bp := p + Vector2(bw + 8, 0) if not eng else p + Vector2(0, 46); var bal := minf(236, a.size.x - (190 if eng else 0)); _balken(Rect2(bp, Vector2(bal, 40)), q.punkte(), plan); var pk := KarteHud._pkt(q.punkte()); txt(bold, Vector2(bp.x + bal + 11, bp.y + 28), pk, 20, CREAM); var rechts := bp.x + bal + 16 + wide(bold, pk, 20)
	var t := Rect2(a.end.x - 52, a.position.y + 12, 40, 40); _btn["ton"] = t; box(t, CREAM, 20); _icon("ton" if Sfx.on else "stumm", t.get_center(), INK)
	# Weg bis zur Tischkante
	var w := minf(260, a.end.x - 84 - rechts - 40) if not eng else a.size.x - 76; var y := a.position.y + (33 if not eng else 118 + (34 if fp.y > p.y + 80 else 0)); var x0 := a.end.x - 84 - w if not eng else a.position.x + 30; var k := clampf(q.s / q.laenge, 0, 1); var knapp := k > .75 and not ok
	draw_line(Vector2(x0, y), Vector2(x0 + w, y), Color(INK, .55), 11, true); draw_line(Vector2(x0, y), Vector2(x0 + w * k, y), RED if knapp else MUST, 7, true); draw_circle(Vector2(x0 + w, y), 16, CREAM, true, -1, true); for i in 4: draw_rect(Rect2(Vector2(x0 + w - 8 + (i % 2) * 8, y - 8 + (i / 2) * 8), Vector2(8, 8)), INK if (i % 2) == (i / 2) else CREAM); draw_circle(Vector2(x0 + w * k, y), 13, Color("3f77c4"), true, -1, true); _icon("auto", Vector2(x0 + w * k, y), CREAM, .62)
	# Gauner: Zustand und Abstand
	for c in q.cops:
		if c.st == "raus" or (c.fremd or c.art == "doppel") and c.hp >= c.max: continue
		var u := on_screen(Vector3(c.x, c.y + (5.2 if c.art == "boss" else 3.2 if c.art in ["laster", "seifer", "torte"] else 2.7), -c.s)); var g := clampf(16.0 / maxf(8.0, c.lead), .45, 1.0); var bb := (92.0 if c.art == "boss" else 54.0) * g + 10; if u.y < a.position.y + 150 and eng: u.y = maxf(u.y, a.position.y + 150)
		box(Rect2(u.x - bb / 2 - 3, u.y - 7, bb + 6, 14), INK, 7); box(Rect2(u.x - bb / 2, u.y - 4, maxf(6, bb * clampf(c.hp / c.max, 0, 1)), 8), RED if c.art == "boss" else MUST, 4)
		if c.bremst > .7: draw_circle(u + Vector2(0, -28), 19, RED, true, -1, true); txt(bold, u + Vector2(-20, -19), "!", 25, CREAM, MITTE, 40)
	var ry := a.end.y - (66 if not eng else 86); if q.netze > 0 or q.d.plan.n >= 2: _rund("seife", Vector2(a.end.x - 62, ry), "netz", q.netze, "Netz")
	if q.raketen > 0 or q.d.plan.n >= 3: _rund("turbo", Vector2(a.end.x - 162, ry) if not eng else Vector2(a.position.x + 62, ry), "sirene", q.raketen, "Sirene")
	if q.clock < 2.6: var al := clampf(minf(q.clock * 4, (2.6 - q.clock) * 3), 0, 1); rand(bold, Vector2(a.position.x, a.get_center().y - 40), str(plan.name), 24 if eng else 34, Color(CREAM, al), MITTE, a.size.x, 12, Color(INK, al))
	pops(); blase(a, a.end.y - (120 if not eng else 190))
	if q.state in ["gestoppt", "jubel"]: rand(bold, Vector2(a.position.x, a.get_center().y), q._grund if q.state == "gestoppt" else "Gestoppt!", 40 if eng else 52, RED if q.state == "gestoppt" else TEAL, MITTE, a.size.x, 16, CREAM)
