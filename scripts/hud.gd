class_name Hud
extends Malen
## Anzeige im Bruch: Ziel, Beute, Werkzeuge, Symbole über den Dingen. Wenig Text, große Flächen zum Tippen
var g: Game
var full := 0.0
var end_t := 0.0
var puls := 0.0                   # Schloss: 1 = Treffer, -1 = daneben
var ziel_t := 0.0
var _rings: Array = []
const TOOLS := {"dyn": ["Dynamit", "Sprengt jede Mauer. Sehr laut!"], "wand": ["Wand", "Sperrt einen Weg ab und passt sich ein."], "ente": ["Quakente", "Lockt Wachen an."], "wurst": ["Wurst", "Lenkt Hunde ab."], "seife": ["Seife", "Wer drauftritt, rutscht aus. Du flitzt."], "feder": ["Feder", "Zeig, wo du landen willst."], "pflanze": ["Tarnung", ""], "magnet": ["Magnet", ""], "pfeife": ["Pfeife", ""], "kleber": ["Kaugummi", "Wer drauftritt, klebt fest."], "donut": ["Donut", ""]}

func ring(p: Vector3) -> void: _rings.append([p, 0.0])
func _process(dt: float) -> void:
	super(dt); full = maxf(0, full - dt); end_t += dt; puls = move_toward(puls, 0, dt * 3); ziel_t = maxf(0, ziel_t - dt)
	for r: Array in _rings.duplicate(): r[1] += dt; if r[1] > 1: _rings.erase(r)

func ziel_icon() -> String: return "krone" if g.plan.ziel.art == "haupt" else "pinguin" if g.plan.ziel.art == "tiere" else "sack"
func trost() -> String: return "In der Socke war aber noch was versteckt:"
func goal() -> String:
	if g.last() >= g.cap: return "Rucksack voll! Ab zum Auto"
	if g.bag.size(): return "Bring die Beute zum Auto"
	if g.pingu.any(func(x: Pinguin) -> bool: return x.state == "mit"): return "Bring die Pinguine zum Auto"
	if g.ziel_da(): return "Abhauen oder noch mehr holen?" if g.left() else "Steig ein und hau ab!"
	return g.city.ziel()

func _draw() -> void:
	_btn.clear(); var a := area()
	if g.state == "ende": _end(a); return
	if g.state != "spiel": pops(); return
	_world(); _top(a); _tools(a); pops()
	if not g.drehs.is_empty() and g.clock < 3.6: _dreh(a)
	if g.caught > .02:
		var p := on_screen(g.me.position + Vector3(0, 1, 0)); draw_arc(p, 46, -PI / 2, -PI / 2 + TAU, 40, Color(INK, .5), 9, true); draw_arc(p, 46, -PI / 2, -PI / 2 + TAU * g.caught, 40, RED, 9, true); rand(bold, p + Vector2(-120, -60), "Hechten!" if g.hecht_cd <= 0 else "Lauf!", 26, CREAM, MITTE, 240)

## Karte zum Dreh des Tages, läuft beim Start einmal durchs Bild
func _dreh(a: Rect2) -> void:
	var e: Array = Kasse.DREHS[g.drehs[0]]; var name_ := " + ".join(g.drehs.map(func(i: String) -> String: return Kasse.DREHS[i][0])); var q := g.clock; var k := 1 - pow(1 - clampf(q * 2.6, 0, 1), 3); k -= pow(clampf((q - 3.0) / .6, 0, 1), 2); var w := minf(330, a.size.x - 30); var r := Rect2(a.get_center().x - w / 2, a.position.y + lerpf(-120, 70 if a.size.x > 620 else 152, k), w, 92)
	box(Rect2(r.position + Vector2(0, 5), r.size), Color(INK, .5), 22); box(r, MUST, 22, CREAM, 4); var m := r.position + Vector2(48, 46); draw_circle(m, 33, INK, true, -1, true); _icon(g.drehs[0], m, CREAM, 1.5)
	txt(body, r.position + Vector2(92, 28), "Heute", 15, INK); var nz := 23; while nz > 12 and wide(bold, name_, nz) > w - 106: nz -= 1
	txt(bold, r.position + Vector2(92, 54), name_, nz, INK); var sz := 15; while sz > 10 and wide(body, e[2], sz) > w - 106: sz -= 1
	txt(body, r.position + Vector2(92, 77), e[2], sz, INK)

func _world() -> void:
	for r: Array in _rings:
		var p := on_screen(r[0]); draw_arc(p, 14 + r[1] * 90, 0, TAU, 40, Color(MUST, 1 - r[1]), 4, true)
	# Beute und Auto anzeigen
	var goal_at := Vector3.ZERO
	if g.bag.size() or (g.ziel_da() and g.left() == 0) or g.pingu.any(func(x: Pinguin) -> bool: return x.state == "mit"): goal_at = g.city.auto + Vector3(0, 2.6, 0)
	elif g.trunk == 0 and not g.flags.has("dk") and g.city.open < .1: goal_at = g.city.pfeil
	if goal_at != Vector3.ZERO: _arrow(goal_at)
	for x in g.guards:
		var p := on_screen(x.position + Vector3(0, 2.05, 0))
		if x.dizzy > 0:
			if g.dr("muede") and x.stoss.length() < .1 and not is_instance_valid(x.fig.bagged): txt(bold, p + Vector2(-8 + sin(g.t * 2) * 5, -fmod(g.t * 14, 16)), "Zz", 17, CREAM)
			else: for i in 3: var w := g.t * 4 + i * 2.1; draw_circle(p + Vector2(cos(w) * 20, sin(w) * 7), 5, MUST, true, -1, true)
		elif x.state == "jagd": _mark(p, "?" if g.unsichtbar() else "!", RED, 1)
		elif x.sus > .05 or x.state == "hin": _mark(p, "?", MUST, x.sus)
	for x in g.guards: if x.schluessel and x.dizzy <= 0: var p := on_screen(x.position + Vector3(0, 2.75, 0)); draw_circle(p, 13, MUST, true, -1, true); _icon("dietrich", p, INK, .72)
	for x in g.lenses: if x.sus > .05: _mark(on_screen(x.position + Vector3(0, 2.8, 0)), "?", MUST, x.sus)
	for x in g.dogs:
		var p := on_screen(x.position + Vector3(0, 1.55, 0))
		if x.state in ["jagd", "klau"]: _mark(p, "!", RED, 1)
		elif x.state in ["wurst", "satt"]: _heart(p + Vector2(0, sin(g.t * 6) * 3))
		elif x.sus > .05: _mark(p, "?", MUST, x.sus)
	for x in g.birds:
		var p := on_screen(x.position + Vector3(0, 3.4, 0))
		if x.state == "schlaf": txt(bold, p + Vector2(-10 + sin(g.t * 2) * 6, 40 - fmod(g.t * 14, 18)), "Zzz", 20, CREAM)
		elif x.state == "anlauf": _mark(p, "!", RED, 1)
	var me := on_screen(g.me.position + Vector3(0, 2.1, 0))
	if full > 0: rand(bold, me + Vector2(-80, -6), "Voll!", 20, CREAM, MITTE, 160)
	if g.tarn > 0: draw_arc(me + Vector2(0, -14), 15, -PI / 2, -PI / 2 + TAU * g.tarn / 12, 30, Color("63b877"), 6, true)
	if g.armed == "feder": var a := on_screen(g.me.position + Vector3(0, .8, 0)); var z := on_screen(g.spot); var h := on_screen((g.me.position + g.spot) / 2 + Vector3(0, 5, 0)); for i in 12: var k := (i + .5) / 12; draw_circle(a.lerp(h, k).lerp(h.lerp(z, k), k), 4, MUST if g.spot_ok else RED, true, -1, true)
	var nah: String = g.nearest_job().get("id", "")
	_aufgaben(nah)
func _aufgaben(nah: String) -> void:
	for j in g.jobs():
		var p := on_screen(j.at); var hot: bool = g.job.get("id", "") == j.id; var r := 25.0; var pul := 1 + sin(g.t * 5) * .05
		if hot and g.knackt(): _schloss(p, j); continue
		draw_circle(p + Vector2(0, 3), r * pul, Color(INK, .35), true, -1, true); draw_circle(p, r * pul, CREAM, true, -1, true); draw_circle(p, (r - 4) * pul, RED if j.id == "auto" else TEAL, true, -1, true); _icon(j.icon, p)
		if hot and j.time > 0 and g.work > 0: draw_arc(p, r + 5, -PI / 2, -PI / 2 + TAU * g.work / j.time, 40, MUST, 7, true)
		elif (j.id == nah and g.me.position.distance_to(j.stand) < 5) or j.id == "auto": var w := wide(body, j.label, 15) + 20; box(Rect2(p.x - w / 2, p.y + r + 5, w, 24), Color(INK, .82), 12); txt(body, Vector2(p.x - w / 2, p.y + r + 22), j.label, 15, CREAM, MITTE, w)

## Schloss: Zeiger im grünen Feld erwischen
func _schloss(p: Vector2, j: Dictionary) -> void:
	var r := 46.0 + maxf(0, puls) * 5; p += Vector2(sin(g.t * 60) * 4, 0) * maxf(0, -puls); draw_circle(p + Vector2(0, 4), r + 9, Color(INK, .4), true, -1, true); draw_circle(p, r + 8, INK, true, -1, true); draw_circle(p, r - 10, CREAM if puls >= 0 else Color("f2b0a6"), true, -1, true)
	draw_arc(p, r - 1, g.zone - g.plan.zone - PI / 2, g.zone + g.plan.zone - PI / 2, 16, Color("63d68a"), 14, true); var d := Vector2.from_angle(g.zeiger() - PI / 2); draw_line(p + d * (r - 14), p + d * (r + 8), MUST, 7, true)
	draw_arc(p, r - 16, -PI / 2, -PI / 2 + TAU * minf(1, g.work / j.time), 40, TEAL, 8, true); _icon(j.icon, p, INK, 1.2 + maxf(0, puls) * .4)
	var s := "Tippen bei Grün!" if b.info.get("coarse", false) else "Klick bei Grün!"; var w := wide(body, s, 16) + 24; box(Rect2(p.x - w / 2, p.y + r + 14, w, 27), Color(INK, .85), 13); txt(body, Vector2(p.x - w / 2, p.y + r + 33), s, 16, CREAM, MITTE, w)

func _mark(p: Vector2, s: String, c: Color, k: float) -> void:
	draw_circle(p, 15, Color(INK, .85), true, -1, true); draw_arc(p, 13, -PI / 2, -PI / 2 + TAU * clampf(k, .03, 1), 30, c, 5, true); txt(bold, p + Vector2(-20, 7), s, 18, c, MITTE, 40)
func _heart(p: Vector2) -> void:
	for s: float in [-1, 1]: draw_circle(p + Vector2(s * 5, 0), 6.5, RED, true, -1, true)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-10.5, 3), p + Vector2(10.5, 3), p + Vector2(0, 14)]), RED)
func _arrow(w: Vector3) -> void:
	var p := on_screen(w); var r := area().grow(-52); r.position.y += 40; r.size.y -= 120
	if r.has_point(p): p.y += sin(g.t * 5) * 6 - 20; draw_colored_polygon(PackedVector2Array([p + Vector2(-19, -20), p + Vector2(19, -20), p + Vector2(0, 9)]), CREAM); draw_colored_polygon(PackedVector2Array([p + Vector2(-13, -17), p + Vector2(13, -17), p + Vector2(0, 3)]), RED); return
	var c := r.get_center(); var d := (p - c).normalized(); var q := p.clamp(r.position, r.end); draw_circle(q, 24, CREAM, true, -1, true); draw_circle(q, 20, RED, true, -1, true)
	var n := Vector2(-d.y, d.x); draw_colored_polygon(PackedVector2Array([q + d * 13, q - d * 8 + n * 10, q - d * 8 - n * 10]), CREAM)

func _top(a: Rect2) -> void:
	var s := goal(); var gg := 18; while gg > 12 and wide(body, s, gg) > a.size.x - (128 if a.size.x < 620 else 420): gg -= 1
	var w := wide(body, s, gg) + 52; var p := a.position + Vector2(12, 12); box(Rect2(p + Vector2(0, 3), Vector2(w, 40)), Color(INK, .35), 20); box(Rect2(p, Vector2(w, 40)), CREAM, 20); draw_circle(p + Vector2(21, 20), 8, RED, true, -1, true); txt(body, p + Vector2(38, 26), s, gg, INK)
	var narrow := a.size.x < 620; var bw0 := minf(236, a.size.x - 118) if narrow else 236.0; var q := Vector2(a.end.x - bw0 - 108, a.position.y + 12) if not narrow else a.position + Vector2(12, 58); var ew := bw0; _balken(Rect2(q, Vector2(bw0, 40)), g.punkte(), g.plan); var x := q.x + ew
	var fs := g.fortschritt(); var da := g.ziel_da(); var fw := wide(bold, fs, 16) + 44; var fp := Vector2(p.x, p.y + 46) if not narrow else Vector2(p.x, q.y + 46); var gz := 1 + .12 * minf(1, ziel_t) * absf(sin(ziel_t * 9)); box(Rect2(fp, Vector2(fw * gz, 32)), Color("63d68a") if da else INK, 16); _icon(ziel_icon(), fp + Vector2(19, 16), INK if da else MUST, .68); txt(bold, fp + Vector2(34, 22), fs, 16, INK if da else CREAM)
	# Getragenes und Trickgeld
	var cy := q.y + 47; var br := 0.0; if narrow: x = a.end.x - 12
	for l: Array in [[g.carried(), "+ "], [g.trick, "Trick "]]: br += wide(body, str(l[1]) + euro(l[0]), 17) + 30 if l[0] else 0.0
	if narrow and fp.x + fw + 8 > x - br: cy += 36
	for l: Array in [[g.carried(), "+ ", MUST], [g.trick, "Trick ", Color("ff9fb8")]]:
		if l[0] == 0: continue
		var m := str(l[1]) + euro(l[0]); var bw := wide(body, m, 17) + 24
		if narrow: x -= bw; box(Rect2(Vector2(x, cy), Vector2(bw, 30)), l[2], 15); txt(body, Vector2(x + 12, cy + 21), m, 17, INK); x -= 6
		else: x -= bw; box(Rect2(Vector2(x, q.y + 46), Vector2(bw, 30)), l[2], 15); txt(body, Vector2(x + 12, q.y + 67), m, 17, INK); x -= 8
	var t := Rect2(a.end.x - 52, a.position.y + 12, 40, 40); _btn["ton"] = t; box(t, CREAM, 20); _icon("ton" if Sfx.on else "stumm", t.get_center(), INK)
	var mm := Rect2(a.end.x - 98, a.position.y + 12, 40, 40) if not narrow else Rect2(a.end.x - 52, a.position.y + 60, 40, 40); _btn["heim"] = mm; box(mm, CREAM, 20); _icon("haus", mm.get_center(), INK, .95)
	var tief := 0.0
	if g.alarm:
		var next: float = g.city.polizei[mini(g.waves, 3)] - g.alarm_t; var l := "Polizei in %d s" % ceili(next) if g.waves < 4 else "Alles voller Polizei"; var lw := wide(bold, l, 18) + 34; var c := Vector2(a.get_center().x - lw / 2, a.position.y + (12 if not narrow else 140)); if not narrow and (c.x < p.x + w + 10 or c.x + lw > q.x - 8): c.y += 46; tief = 46.0
		box(Rect2(c, Vector2(lw, 38)), RED if fmod(g.t, .8) < .5 else Color("b5372a"), 19); txt(bold, c + Vector2(17, 26), l, 18, CREAM)
	elif g.city.hinweis() == "" and g.shady() and (g.city.open > .3 or g.city.verboten(g.me.position)) and (g.drehs.is_empty() or g.clock > 3.6): var l := "Hier darf dich keiner sehen"; var lw := wide(body, l, 15) + 26; var c := Vector2(a.get_center().x - lw / 2, a.position.y + (14 if a.size.x > 940 else 98 if not narrow else 140)); box(Rect2(c, Vector2(lw, 30)), Color(INK, .82), 15); txt(body, c + Vector2(13, 21), l, 15, MUST)
	var hw := g.city.hinweis(); if g.plan.zeit > 0: hw = "Noch %d s" % maxi(0, ceili(g.plan.zeit - g.clock)) + ("  ·  " + hw if hw != "" else "")
	if hw != "":
		var lw := wide(bold, hw, 17) + 34; var c := Vector2(a.get_center().x - lw / 2, a.position.y + (60 if not narrow else 140) + (46.0 if g.alarm and narrow else tief)); box(Rect2(c, Vector2(lw, 36)), INK, 18); txt(bold, c + Vector2(17, 24), hw, 17, MUST)
	blase(a, a.end.y - (150 if a.size.x > 620 else 226))

func _tools(a: Rect2) -> void:
	var names := g.tools.keys(); var n0 := names.size(); var eng := a.size.x < 620; var s := minf(76, (a.size.x - 24 - (0.0 if eng else 230.0)) / n0 - 8); var gap := 8.0; var x := a.get_center().x - (s * n0 + gap * (n0 - 1)) / 2; var y := a.end.y - s - 14; var klein := s < 66
	for i in n0:
		var n: String = names[i]; var r := Rect2(x + i * (s + gap), y, s, s); var on: bool = g.armed == n; var k: int = g.tools[n]; if on: r.position.y -= 8
		_btn[n] = r.grow(4); box(Rect2(r.position + Vector2(0, 4), r.size), Color(INK, .4), 18); box(r, MUST if on else CREAM if k else Color(CREAM, .5), 18, INK if on else Color(0, 0, 0, 0), 3 if on else 0); _icon(n, r.get_center() + Vector2(0, 0 if klein else -7), INK, 1.05 if klein else 1.25, .35 if k == 0 else 1.0)
		if not klein: txt(body, r.position + Vector2(0, s - 8), TOOLS[n][0], 13, INK, MITTE, s)
		var c := r.position + Vector2(s - 8, 8); draw_circle(c, 13, RED if k else Color("9aa3a8"), true, -1, true); txt(bold, c + Vector2(-13, 6), str(k), 14, CREAM, MITTE, 26)
	if g.armed != "":
		var h: String = TOOLS[g.armed][1]; if g.armed != "feder": h += " Tipp auf eine Stelle." if g.info.get("coarse", false) else " Klick auf eine Stelle."
		var w := wide(body, h, 16) + 30; box(Rect2(a.get_center().x - w / 2, y - 48, w, 32), Color(INK, .88), 16); txt(body, Vector2(a.get_center().x - w / 2 + 15, y - 27), h, 16, CREAM)
	# Hechten: großer runder Knopf für den Daumen
	var q := Vector2(a.end.x - 58, a.end.y - (66 if not eng else s + 72)); var voll := 1 - g.hecht_cd / g.hecht_zeit(); var not_ := g.caught > .02 and g.hecht_cd <= 0; var rr := 40.0 * (1 + (.12 * sin(g.t * 16) if not_ else 0.0))
	_btn["hecht"] = Rect2(q - Vector2(48, 48), Vector2(96, 96)); draw_circle(q + Vector2(0, 4), rr, Color(INK, .4), true, -1, true); draw_circle(q, rr, RED if not_ else CREAM if voll >= 1 else Color(CREAM, .6), true, -1, true); if voll < 1: draw_arc(q, rr - 4, -PI / 2, -PI / 2 + TAU * voll, 36, MUST, 7, true)
	_icon("rempel", q + Vector2(1, -5), CREAM if not_ else INK, 1.35); txt(body, q + Vector2(-40, 27), "Hechten", 13, CREAM if not_ else INK, MITTE, 80)

func _end(a: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(INK, .45 * minf(1, end_t * 2))); var k := 1 - pow(1 - minf(1, end_t * 1.6), 3); var w := minf(430, a.size.x - 24); var h := 290.0; var r := Rect2(a.get_center().x - w / 2, a.get_center().y - h / 2 + (1 - k) * 300, w, h)
	box(Rect2(r.position + Vector2(0, 7), r.size), Color(INK, .5), 28); box(r, CREAM, 28); var o := r.position; txt(bold, o + Vector2(0, 54), str(g.flags.get("grund", "Erwischt!")), 34, RED, MITTE, w)
	txt(body, o + Vector2(0, 88), trost(), 16, GRAU, MITTE, w); txt(bold, o + Vector2(0, 138), "+ " + euro(int(int(g.flags.socke) * minf(1, maxf(0, end_t - .4) / .8))), 40, TEAL, MITTE, w)
	txt(body, o + Vector2(0, 178), "Tipp: " + str(g.city.tipps[int(g.clock) % g.city.tipps.size()]), 15, GRAU, MITTE, w); var bw := (w - 52) / 2
	for i in 2: knopf(["nochmal", "heim"][i], Rect2(o.x + 20 + i * (bw + 12), o.y + h - 68, bw, 50), ["Noch mal", "Karte"][i], MUST if i == 0 else Color("e4dac4"), 18, end_t > .7)

func druck(n: String) -> void:
	match n:
		"nochmal": g.wechsel(Game.level)
		"heim": g.heim()
		"ton": Sfx.toggle()
		"hecht": g.hechte()
		_: g.arm(n)

func job_at(p: Vector2) -> Dictionary:
	var o := {}; var bd := 40.0
	for j in g.jobs(): var d := minf(on_screen(j.at).distance_to(p), on_screen(j.at - Vector3(0, 1.2, 0)).distance_to(p) + 8); if d < bd: bd = d; o = j
	return o
