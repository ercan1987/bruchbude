class_name DienstHud
extends Hud
## Anzeige für Wache und Razzia: wer klaut gerade, wer knackt eine Tür, wo läuft einer davon
func _d() -> Dienst: return g as Dienst
func ziel_icon() -> String: return "maske" if g.plan.ziel.art == "fang" else "krone"
func trost() -> String: return "Fürs Mitrennen gibt es trotzdem etwas:"
func goal() -> String:
	var d := _d(); var x := d.gauner.filter(func(q: Gauner) -> bool: return q.dieb())
	if g.plan.art == "besuch": return "Schnapp den mit der Beute!" if x.any(func(q: Gauner) -> bool: return q.beute.size() > 0) else "Schau, wer was einsteckt"
	if x.any(func(q: Gauner) -> bool: return q.art == "boss"): return "Schnapp dir den Boss!"
	if x.any(func(q: Gauner) -> bool: return q.beute.size() > 0): return "Haltet den Dieb!"
	if x.any(func(q: Gauner) -> bool: return q.state == "knackt" and not q.drin()): return "Da knackt einer die Tür!"
	if d.razzia: return "Keiner darf raus!"
	if x.is_empty(): return "Gleich kommt der Nächste" if d.schlange.size() else "Alle geschnappt!"
	return "Fang die Diebe"
func _world() -> void:
	var d := _d()
	for r: Array in _rings: var p := on_screen(r[0]); draw_arc(p, 14 + r[1] * 90, 0, TAU, 40, Color(MUST, 1 - r[1]), 4, true)
	var feld := area().grow(-46); feld.position.y += 74; feld.size.y -= 190
	for x in d.gauner:
		if not x.lebt(): continue
		var p := on_screen(x.position + Vector3(0, 3.1 if x.art == "boss" else 1.5 if x.art == "waschbaer" else 2.15, 0))
		if x.starr > 0: for i in 3: var w := g.t * 4 + i * 2.1; draw_circle(p + Vector2(cos(w) * 20, sin(w) * 7), 5, MUST if not x.fremd else CREAM, true, -1, true)
		if x.verdeckt(): continue
		var voll := x.beute.size() > 0
		if not feld.has_point(p):
			var c := feld.get_center(); var r := (p - c).normalized(); var q := p.clamp(feld.position, feld.end); draw_circle(q, 19, INK, true, -1, true); draw_circle(q, 16, RED if voll else MUST, true, -1, true); var n := Vector2(-r.y, r.x); draw_colored_polygon(PackedVector2Array([q + r * 30, q + r * 17 + n * 9, q + r * 17 - n * 9]), RED if voll else MUST); _icon("sack" if voll else "maske", q, CREAM, .72); continue
		if x.state == "knackt": var w := x.work / d.knackzeit(x); draw_circle(p, 16, INK, true, -1, true); draw_arc(p, 13, -PI / 2, -PI / 2 + TAU * clampf(w, .02, 1), 30, MUST, 5, true); _icon("dietrich", p, CREAM, .6)
		elif x.state in ["anlauf", "stuermt"]: _mark(p, "!", RED, 1)
		elif voll and x.starr <= 0: _mark(p, "!", RED, 1)
		if x.leben > 1: for i in x.leben: draw_circle(p + Vector2((i - (x.leben - 1) * .5) * 13, -24), 5, INK, true, -1, true); draw_circle(p + Vector2((i - (x.leben - 1) * .5) * 13, -24), 3.6, RED, true, -1, true)
	if g.plan.ziel.art == "schutz": for l in g.loot: if l.kind == g.plan.haupt and not l.has("weg") and not l.has("mine"): var p := on_screen(l.at + Vector3(0, 1.7, 0)); draw_circle(p, 14, INK, true, -1, true); _icon("krone", p, MUST, .72)
	var me := on_screen(g.me.position + Vector3(0, 2.1, 0)); if d.sprint > 0: draw_arc(me + Vector2(0, -14), 15, -PI / 2, -PI / 2 + TAU * d.sprint / 6, 30, Color("ff8fb8"), 6, true)
	_aufgaben(g.nearest_job().get("id", ""))
