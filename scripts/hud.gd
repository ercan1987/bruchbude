class_name Hud
extends Control
## Anzeige: Ziel, Beute, Werkzeuge, Symbole über den Dingen. Wenig Text, große Flächen zum Tippen
var g: Game
var bold: Font = load("res://assets/fonts/titel.woff2")
var body: Font = load("res://assets/fonts/text.woff2")
var safe_k := 1.0
var full := 0.0
var end_t := 0.0
var _say := ""
var _say_t := 0.0
var _rings: Array = []
var _sb := {}
var _btn := {}                    # Name -> Rect2
const CREAM := Color("fff6e4")
const INK := Color("22303a")
const TEAL := Color("1c8c86")
const RED := Color("dc4a3a")
const MUST := Color("f0aa28")
const TOOLS := {"dyn": ["Dynamit", "Sprengt jede Mauer. Sehr laut!"], "wand": ["Wand", "Sperrt einen Weg ab und passt sich ein."], "ente": ["Quakente", "Lockt Wachen an."], "wurst": ["Wurst", "Lenkt Hunde ab."]}

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; process_mode = PROCESS_MODE_ALWAYS
func say(s: String, t := 3.4) -> void: _say = s; _say_t = t
func ring(p: Vector3) -> void: _rings.append([p, 0.0])
func _process(dt: float) -> void:
	_say_t -= dt; full = maxf(0, full - dt); end_t += dt
	for r: Array in _rings.duplicate(): r[1] += dt; if r[1] > 1: _rings.erase(r)

func area() -> Rect2: var i := g.info; return Rect2(Vector2(i.get("l", 0.0), i.get("t", 0.0)) * safe_k, size - Vector2(float(i.get("l", 0.0)) + float(i.get("r", 0.0)), float(i.get("t", 0.0)) + float(i.get("b", 0.0)) * .6) * safe_k)
func box(r: Rect2, c: Color, rad := 14, line := Color(0, 0, 0, 0), lw := 0) -> void:
	var k := [c, rad, line, lw]
	if not _sb.has(k): var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(rad); s.border_color = line; s.set_border_width_all(lw); s.anti_aliasing_size = .8; if _sb.size() > 200: _sb.clear()
	if not _sb.has(k): var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(rad); s.border_color = line; s.set_border_width_all(lw); s.anti_aliasing_size = .8; _sb[k] = s
	draw_style_box(_sb[k], r)
func txt(f: Font, p: Vector2, s: String, z: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void: draw_string(f, p, s, al, w, z, c)
func wide(f: Font, s: String, z: int) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func on_screen(p: Vector3) -> Vector2: return g.cam.unproject_position(p)
func euro(n: int) -> String: var s := str(n); return (s.left(-3) + "." + s.right(3) if n > 999 else s) + " €"

func goal() -> String:
	if g.last() >= Game.CAP: return "Rucksack voll! Ab zum Auto"
	if g.bag.size(): return "Bring die Beute zum Auto"
	if g.trunk > 0: return "Noch mal rein oder abhauen?" if g.left() else "Steig ein und hau ab!"
	return g.city.ziel()

func _draw() -> void:
	_btn.clear(); var a := area()
	if g.state == "titel": _title(a); return
	if g.state == "ende": _end(a); return
	if g.state != "spiel": return
	_world(); _top(a); _tools(a)
	if g.caught > .02:
		var p := on_screen(g.me.position + Vector3(0, 1, 0)); draw_arc(p, 46, -PI / 2, -PI / 2 + TAU, 40, Color(INK, .5), 9, true); draw_arc(p, 46, -PI / 2, -PI / 2 + TAU * g.caught, 40, RED, 9, true); txt(bold, p + Vector2(-80, -60), "Lauf!", 26, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 160)

func _world() -> void:
	for r: Array in _rings:
		var p := on_screen(r[0]); draw_arc(p, 14 + r[1] * 90, 0, TAU, 40, Color(MUST, 1 - r[1]), 4, true)
	# Beute und Auto anzeigen
	var goal_at := Vector3.ZERO
	if g.bag.size() or (g.trunk > 0 and g.left() == 0): goal_at = g.city.auto + Vector3(0, 2.6, 0)
	elif g.trunk == 0 and not g.flags.has("dk") and g.city.open < .1: goal_at = g.city.pfeil
	if goal_at != Vector3.ZERO: _arrow(goal_at)
	for x in g.guards:
		var p := on_screen(x.position + Vector3(0, 2.05, 0))
		if x.dizzy > 0: for i in 3: var w := g.t * 4 + i * 2.1; draw_circle(p + Vector2(cos(w) * 20, sin(w) * 7), 5, MUST, true, -1, true)
		elif x.state == "jagd": _mark(p, "!", RED, 1)
		elif x.sus > .05 or x.state == "hin": _mark(p, "?", MUST, x.sus)
	for x in g.lenses: if x.sus > .05: _mark(on_screen(x.position + Vector3(0, 2.8, 0)), "?", MUST, x.sus)
	for x in g.dogs:
		var p := on_screen(x.position + Vector3(0, 1.55, 0))
		if x.state in ["jagd", "klau"]: _mark(p, "!", RED, 1)
		elif x.state in ["wurst", "satt"]: _heart(p + Vector2(0, sin(g.t * 6) * 3))
		elif x.sus > .05: _mark(p, "?", MUST, x.sus)
	var me := on_screen(g.me.position + Vector3(0, 2.1, 0))
	if full > 0: txt(bold, me + Vector2(-80, -6), "Voll!", 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 160)
	for j in g.jobs():
		var p := on_screen(j.at); var hot: bool = g.job.get("id", "") == j.id; var r := 25.0; var pul := 1 + sin(g.t * 5) * .05
		draw_circle(p + Vector2(0, 3), r * pul, Color(INK, .35), true, -1, true); draw_circle(p, r * pul, CREAM, true, -1, true); draw_circle(p, (r - 4) * pul, RED if j.id == "auto" else TEAL, true, -1, true); _icon(j.icon, p)
		if hot and j.time > 0 and g.work > 0: draw_arc(p, r + 5, -PI / 2, -PI / 2 + TAU * g.work / j.time, 40, MUST, 7, true)
		elif g.me.position.distance_to(j.stand) < 5 or j.id == "auto": var w := wide(body, j.label, 15) + 20; box(Rect2(p.x - w / 2, p.y + r + 5, w, 24), Color(INK, .82), 12); txt(body, Vector2(p.x - w / 2, p.y + r + 22), j.label, 15, CREAM, HORIZONTAL_ALIGNMENT_CENTER, w)

func _mark(p: Vector2, s: String, c: Color, k: float) -> void:
	draw_circle(p, 15, Color(INK, .85), true, -1, true); draw_arc(p, 13, -PI / 2, -PI / 2 + TAU * clampf(k, .03, 1), 30, c, 5, true); txt(bold, p + Vector2(-20, 7), s, 18, c, HORIZONTAL_ALIGNMENT_CENTER, 40)

func _heart(p: Vector2) -> void:
	for s: float in [-1, 1]: draw_circle(p + Vector2(s * 5, 0), 6.5, RED, true, -1, true)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-10.5, 3), p + Vector2(10.5, 3), p + Vector2(0, 14)]), RED)
func _arrow(w: Vector3) -> void:
	var p := on_screen(w); var r := area().grow(-52); r.position.y += 40; r.size.y -= 120
	if r.has_point(p): p.y += sin(g.t * 5) * 6 - 20; draw_colored_polygon(PackedVector2Array([p + Vector2(-19, -20), p + Vector2(19, -20), p + Vector2(0, 9)]), CREAM); draw_colored_polygon(PackedVector2Array([p + Vector2(-13, -17), p + Vector2(13, -17), p + Vector2(0, 3)]), RED); return
	var c := r.get_center(); var d := (p - c).normalized(); var q := p.clamp(r.position, r.end); draw_circle(q, 24, CREAM, true, -1, true); draw_circle(q, 20, RED, true, -1, true)
	var n := Vector2(-d.y, d.x); draw_colored_polygon(PackedVector2Array([q + d * 13, q - d * 8 + n * 10, q - d * 8 - n * 10]), CREAM)

func _top(a: Rect2) -> void:
	var s := goal(); var w := wide(body, s, 18) + 52; var p := a.position + Vector2(12, 12); box(Rect2(p + Vector2(0, 3), Vector2(w, 40)), Color(INK, .35), 20); box(Rect2(p, Vector2(w, 40)), CREAM, 20); draw_circle(p + Vector2(21, 20), 8, RED, true, -1, true); txt(body, p + Vector2(38, 26), s, 18, INK)
	var e := euro(g.trunk); var ew := wide(bold, e, 22) + 28; var narrow := a.size.x < 620; var q := Vector2(a.end.x - ew - 108, a.position.y + 12) if not narrow else a.position + Vector2(12, 60)
	box(Rect2(q, Vector2(ew, 40)), TEAL, 20); txt(bold, q + Vector2(14, 28), e, 22, CREAM)
	if g.bag.size(): var b := "+ " + euro(g.carried()); var bw := wide(body, b, 17) + 24; box(Rect2(Vector2(q.x + ew - bw if not narrow else q.x + ew + 8, q.y + (46 if not narrow else 5)), Vector2(bw, 30)), MUST, 15); txt(body, Vector2((q.x + ew - bw if not narrow else q.x + ew + 8) + 12, q.y + (67 if not narrow else 26)), b, 17, INK)
	var m := Rect2(a.end.x - 52, a.position.y + 12, 40, 40); _btn["ton"] = m; box(m, CREAM, 20); _icon("ton" if Sfx.on else "stumm", m.get_center(), INK)
	var mm := Rect2(a.end.x - 98, a.position.y + 12, 40, 40) if not narrow else Rect2(a.end.x - 52, a.position.y + 60, 40, 40); _btn["liste"] = mm; box(mm, CREAM, 20); _icon("liste", mm.get_center(), INK)
	var tief := 0.0
	if g.alarm:
		var next: float = g.city.polizei[mini(g.waves, 3)] - g.alarm_t; var l := "Polizei in %d s" % ceili(next) if g.waves < 4 else "Alles voller Polizei"; var lw := wide(bold, l, 18) + 34; var c := Vector2(a.get_center().x - lw / 2, a.position.y + (12 if not narrow else 108)); if not narrow and c.x < p.x + w + 10: c.y += 46; tief = 46.0
		box(Rect2(c, Vector2(lw, 38)), RED if fmod(g.t, .8) < .5 else Color("b5372a"), 19); txt(bold, c + Vector2(17, 26), l, 18, CREAM)
	elif g.city.hinweis() == "" and g.shady() and (g.city.open > .3 or g.city.verboten(g.me.position)): var l := "Hier darf dich keiner sehen"; var lw := wide(body, l, 15) + 26; var c := Vector2(a.get_center().x - lw / 2, a.position.y + (14 if a.size.x > 900 else 60 if not narrow else 108)); box(Rect2(c, Vector2(lw, 30)), Color(INK, .82), 15); txt(body, c + Vector2(13, 21), l, 15, MUST)
	var hw := g.city.hinweis()
	if hw != "":
		var lw := wide(bold, hw, 17) + 34; var c := Vector2(a.get_center().x - lw / 2, a.position.y + (60 if not narrow else 108) + (46.0 if g.alarm and narrow else tief)); box(Rect2(c, Vector2(lw, 36)), INK, 18); txt(bold, c + Vector2(17, 24), hw, 17, MUST)
	if _say_t > 0:
		var sw := wide(body, _say, 19) + 40; var al := minf(1, _say_t * 3); var y := a.end.y - 150; box(Rect2(a.get_center().x - sw / 2, y, sw, 40), Color(INK, .88 * al), 20); txt(body, Vector2(a.get_center().x - sw / 2 + 20, y + 27), _say, 19, Color(CREAM, al))

func _tools(a: Rect2) -> void:
	var names := g.tools.keys(); var s := 76.0; var x := a.get_center().x - (s * names.size() + 10 * (names.size() - 1)) / 2; var y := a.end.y - s - 14
	for i in names.size():
		var n: String = names[i]; var r := Rect2(x + i * (s + 10), y, s, s); var on: bool = g.armed == n; var k: int = g.tools[n]; if on: r.position.y -= 8
		_btn[n] = r.grow(4); box(Rect2(r.position + Vector2(0, 4), r.size), Color(INK, .4), 18); box(r, MUST if on else CREAM if k else Color(CREAM, .5), 18, INK if on else Color(0, 0, 0, 0), 3 if on else 0); _icon(n, r.get_center() + Vector2(0, -7), INK, 1.25, .35 if k == 0 else 1.0)
		txt(body, r.position + Vector2(0, s - 8), TOOLS[n][0], 13, INK, HORIZONTAL_ALIGNMENT_CENTER, s); var c := r.position + Vector2(s - 8, 8); draw_circle(c, 13, RED if k else Color("9aa3a8"), true, -1, true); txt(bold, c + Vector2(-13, 6), str(k), 14, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 26)
	if g.armed != "":
		var h: String = TOOLS[g.armed][1]
		h += " Tipp auf eine Stelle." if g.info.get("coarse", false) else " Klick auf eine Stelle."; var w := wide(body, h, 16) + 30; box(Rect2(a.get_center().x - w / 2, y - 48, w, 32), Color(INK, .88), 16); txt(body, Vector2(a.get_center().x - w / 2 + 15, y - 27), h, 16, CREAM)

## Titel mit Auswahl: jeder Ort eine Karte
func _title(a: Rect2) -> void:
	var tall := a.size.x < a.size.y; var n := Game.ORTE.size(); var al := HORIZONTAL_ALIGNMENT_CENTER if tall else HORIZONTAL_ALIGNMENT_LEFT; var z := int(minf(a.size.x * (.125 if tall else .1), 84)); var gap := 10.0
	var cw := minf(430, a.size.x - 28) if tall else minf(210, (a.size.x - 40 - gap * (n - 1)) / n); var ch := clampf((a.size.y * .6 - gap * (n - 1)) / n, 62, 84) if tall else 142.0
	var x0 := a.get_center().x - (cw if tall else cw * n + gap * (n - 1)) / 2; var y0 := a.end.y - 26 - (ch * n + gap * (n - 1) if tall else ch)
	var x := a.position.x if tall else x0; var w := a.size.x if tall else -1.0; var y := a.position.y + (a.size.y * .13 if tall else z + 18.0)
	for o: Vector2 in [Vector2(0, 7), Vector2(0, 4)]: draw_string_outline(bold, Vector2(x, y) + o, "BRUCHBUDE", al, w, z, 16, INK)
	draw_string_outline(bold, Vector2(x, y), "BRUCHBUDE", al, w, z, 14, CREAM); txt(bold, Vector2(x, y), "BRUCHBUDE", z, RED, al, w)
	var s := "Such dir einen Bruch aus!"; var sy := y0 - 14; draw_string_outline(bold, Vector2(x + (0.0 if tall else 4.0), sy), s, al, w, 20, 9, INK); txt(bold, Vector2(x + (0.0 if tall else 4.0), sy), s, 20, CREAM, al, w)
	for i in n:
		var e: Array = Game.ORTE[i]; var c := Color(e[3]); var r := Rect2(x0 + (0.0 if tall else i * (cw + gap)), y0 + (i * (ch + gap) if tall else 0.0), cw, ch); var st: int = Game.best.get(i, [0, 0])[0]; _btn["ort%d" % i] = r
		box(Rect2(r.position + Vector2(0, 5), r.size), INK, 20); box(r, CREAM, 20, MUST if i == Game.nr else CREAM, 4)
		if tall:
			var m := Vector2(r.position.x + ch / 2, r.get_center().y); draw_circle(m, ch * .36, c, true, -1, true); _icon(e[2], m, CREAM, 1.25)
			txt(bold, Vector2(r.position.x + ch + 2, m.y - 4), e[0], 19, INK); txt(body, Vector2(r.position.x + ch + 2, m.y + 18), e[1], 15, Color("6b6a5e"))
			for j in 3: _star(Vector2(r.end.x - 70 + j * 24, m.y - 10), 9, MUST if j < st else Color("d5cdbb"))
		else:
			var f := clampf(cw / 190, .6, 1); var m := Vector2(r.get_center().x, r.position.y + 38); draw_circle(m, 27, c, true, -1, true); _icon(e[2], m, CREAM, 1.3)
			txt(bold, Vector2(r.position.x, r.position.y + 88), e[0], int(19 * f), INK, HORIZONTAL_ALIGNMENT_CENTER, cw); txt(body, Vector2(r.position.x, r.position.y + 107), e[1], int(14.5 * f), Color("6b6a5e"), HORIZONTAL_ALIGNMENT_CENTER, cw)
			for j in 3: _star(Vector2(m.x - 22 + j * 22, r.position.y + 124), 8.5, MUST if j < st else Color("d5cdbb"))

func _end(a: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(INK, .45 * minf(1, end_t * 2))); var k := 1 - pow(1 - minf(1, end_t * 1.6), 3); var w := minf(430, a.size.x - 24); var h := 336.0; var r := Rect2(a.get_center().x - w / 2, a.get_center().y - h / 2 + (1 - k) * 300, w, h)
	box(Rect2(r.position + Vector2(0, 7), r.size), Color(INK, .5), 28); box(r, CREAM, 28); var win: bool = g.flags.sieg
	var o := r.position; txt(bold, o + Vector2(0, 54), "Abgehauen!" if win else str(g.flags.get("grund", "Erwischt!")), 34, TEAL if win else RED, HORIZONTAL_ALIGNMENT_CENTER, w)
	var n := int(g.trunk * minf(1, maxf(0, end_t - .4) / 1.1)) if win else 0; txt(bold, o + Vector2(0, 112), euro(n), 46, INK, HORIZONTAL_ALIGNMENT_CENTER, w)
	var got := g.stars(); var goals := [["Beute im Auto", got[0]], [g.city.stern2, got[1]], [g.city.stern3, got[2]]]
	for i in 3:
		var y := o.y + 146 + i * 32; var on: bool = goals[i][1]; _star(Vector2(o.x + w / 2 - 104, y + 8), 13, MUST if on else Color("d5cdbb")); txt(body, Vector2(o.x + w / 2 - 80, y + 15), goals[i][0], 18, INK if on else Color("8b8878"))
	if not win: txt(body, o + Vector2(0, 256), "Die Beute im Auto ist auch weg." if g.trunk else "Tipp: " + str(g.city.tipps[int(g.clock) % g.city.tipps.size()]), 14, Color("6b6a5e"), HORIZONTAL_ALIGNMENT_CENTER, w)
	else: txt(body, o + Vector2(0, 256), "Zeit %d:%02d" % [int(g.clock) / 60, int(g.clock) % 60], 15, Color("6b6a5e"), HORIZONTAL_ALIGNMENT_CENTER, w)
	var bw := (w - 52) / 2; var last := Game.nr == Game.ORTE.size() - 1
	for i in 2:
		var b := Rect2(o.x + 20 + i * (bw + 12), o.y + h - 68, bw, 50); if end_t > .7: _btn[["nochmal", "weiter"][i]] = b
		var l: String = ["Noch mal", "Auswahl" if last else "Nächster Ort"][i]; var hot := i == (1 if win else 0); box(Rect2(b.position + Vector2(0, 4), b.size), INK, 25); box(b, MUST if hot else Color("e4dac4"), 25); txt(bold, b.position + Vector2(0, 33), l, 18, INK, HORIZONTAL_ALIGNMENT_CENTER, bw)

func tap(p: Vector2) -> bool:
	for n: String in _btn:
		if not (_btn[n] as Rect2).has_point(p): continue
		match n:
			"nochmal": g.wechsel(Game.nr)
			"weiter":
				if Game.nr == Game.ORTE.size() - 1: g.wechsel(0, false)
				else: g.wechsel(Game.nr + 1)
			"liste": g.wechsel(Game.nr, false)
			"ton": Sfx.toggle()
			_:
				if n.begins_with("ort"):
					var i := int(n.right(1))
					if i == Game.nr: g.start()
					else: g.wechsel(i)
				else: g.arm(n)
		return true
	return g.state != "spiel"

func job_at(p: Vector2) -> Dictionary:
	var b := {}; var bd := 40.0
	for j in g.jobs(): var d := minf(on_screen(j.at).distance_to(p), on_screen(j.at - Vector3(0, 1.2, 0)).distance_to(p) + 8); if d < bd: bd = d; b = j
	return b

func _star(p: Vector2, r: float, c: Color) -> void:
	var a := PackedVector2Array()
	for i in 10: a.append(p + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * .46))
	draw_colored_polygon(a, c)

func _icon(n: String, p: Vector2, c := CREAM, k := 1.0, al := 1.0) -> void:
	c.a *= al; var L := func(a: Vector2, b: Vector2, w: float) -> void: draw_line(p + a * k, p + b * k, c, w * k, true); draw_circle(p + a * k, w * k * .5, c, true, -1, true); draw_circle(p + b * k, w * k * .5, c, true, -1, true)
	match n:
		"dietrich": draw_arc(p + Vector2(-5, -4) * k, 5 * k, 0, TAU, 20, c, 3.5 * k, true); L.call(Vector2(-1, 0), Vector2(9, 9), 3.5); L.call(Vector2(5, 5), Vector2(8, 2), 3)
		"tresor":
			draw_arc(p, 10 * k, 0, TAU, 26, c, 3.5 * k, true)
			for i in 3: L.call(Vector2.from_angle(i * PI / 3) * 7, -Vector2.from_angle(i * PI / 3) * 7, 2.5)
		"blitz": draw_colored_polygon(PackedVector2Array([p + Vector2(3, -13) * k, p + Vector2(-8, 2) * k, p + Vector2(-1, 2) * k, p + Vector2(-3, 13) * k, p + Vector2(8, -3) * k, p + Vector2(1, -3) * k]), c)
		"auto":
			box(Rect2(p + Vector2(-13, -2) * k, Vector2(26, 9) * k), c, 4); box(Rect2(p + Vector2(-7, -9) * k, Vector2(14, 9) * k), c, 4)
			for x: float in [-7, 7]: draw_circle(p + Vector2(x, 8) * k, 4 * k, c, true, -1, true)
		"sack": draw_circle(p + Vector2(0, 4) * k, 9 * k, c, true, -1, true); draw_colored_polygon(PackedVector2Array([p + Vector2(-3, -4) * k, p + Vector2(-7, -12) * k, p + Vector2(7, -12) * k, p + Vector2(3, -4) * k]), c)
		"ton", "stumm":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-10, -4), p + Vector2(-5, -4), p + Vector2(1, -9), p + Vector2(1, 9), p + Vector2(-5, 4), p + Vector2(-10, 4)]), c)
			if n == "ton": for r: float in [6, 10]: draw_arc(p + Vector2(1, 0), r, -.8, .8, 10, c, 2.4, true)
			else: draw_line(p + Vector2(5, -4), p + Vector2(12, 4), c, 2.6, true); draw_line(p + Vector2(12, -4), p + Vector2(5, 4), c, 2.6, true)
		"dyn":
			for x: float in [-8, 0, 8]: box(Rect2(p + Vector2(x - 3.5, -8) * k, Vector2(7, 20) * k), Color(RED, al), 3)
			box(Rect2(p + Vector2(-13, -1) * k, Vector2(26, 5) * k), c, 2); draw_arc(p + Vector2(6, -10) * k, 6 * k, PI, TAU * .9, 12, c, 2.4 * k, true); _star(p + Vector2(13, -13) * k, 6 * k, Color(MUST, al))
		"wand":
			box(Rect2(p + Vector2(-15, -11) * k, Vector2(30, 22) * k), Color(RED, al), 4)
			for x: float in [-9, 0, 9]: draw_line(p + Vector2(x - 3, 8) * k, p + Vector2(x + 3, -8) * k, Color(CREAM, al), 4 * k, true)
			for x: float in [-13, 7]: box(Rect2(p + Vector2(x, 9) * k, Vector2(7, 4) * k), c, 2)
		"ente": var y := Color("ffcf3f", al); draw_circle(p + Vector2(-2, 5) * k, 9 * k, y, true, -1, true); draw_circle(p + Vector2(5, -6) * k, 6.5 * k, y, true, -1, true); draw_colored_polygon(PackedVector2Array([p + Vector2(10, -8) * k, p + Vector2(17, -4) * k, p + Vector2(10, -2) * k]), Color("f07a28", al)); draw_circle(p + Vector2(6, -8) * k, 1.4 * k, c, true, -1, true); draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 2) * k, p + Vector2(-16, -4) * k, p + Vector2(-10, 10) * k]), y)
		"wurst":
			var ps := PackedVector2Array(); for i in 9: ps.append(p + Vector2((i - 4) * 3.4, 5 - cos((i - 4) * .36) * 9) * k)
			draw_polyline(ps, Color("c8553d", al), 9 * k, true); for e: Vector2 in [ps[0], ps[8]]: draw_circle(e, 4.5 * k, Color("c8553d", al), true, -1, true)
		"liste": for i in 3: draw_circle(p + Vector2(-8, (i - 1) * 7), 2, c, true, -1, true); draw_line(p + Vector2(-3, (i - 1) * 7), p + Vector2(10, (i - 1) * 7), c, 3, true)
		"nase":
			L.call(Vector2(0, -3), Vector2(0, 2), 6); draw_circle(p + Vector2(0, 3) * k, 4.5 * k, c, true, -1, true)
			for x: float in [-7, 7]: draw_arc(p + Vector2(x, -5) * k, 5 * k, 0, TAU, 20, c, 2.4 * k, true); L.call(Vector2(x * .25, 9), Vector2(x * 1.25, 8), 4.5)
		"hund":
			draw_circle(p + Vector2(0, 0) * k, 9 * k, c, true, -1, true); for x: float in [-9, 9]: L.call(Vector2(x, -4), Vector2(x * 1.1, 5), 5.5)
			draw_circle(p + Vector2(0, 4) * k, 3 * k, INK, true, -1, true); for x: float in [-3.5, 3.5]: draw_circle(p + Vector2(x, -2) * k, 1.5 * k, INK, true, -1, true)
		"keks": draw_circle(p, 11 * k, c, true, -1, true); for i in 5: draw_circle(p + Vector2.from_angle(i * 2.4 + .4) * (2.5 + i * 1.3) * k, 1.9 * k, Color("8a4a1c"), true, -1, true)
		"zug":
			box(Rect2(p + Vector2(-13, -2) * k, Vector2(25, 9) * k), c, 3); box(Rect2(p + Vector2(-13, -10) * k, Vector2(10, 12) * k), c, 3); box(Rect2(p + Vector2(4, -9) * k, Vector2(5, 9) * k), c, 1)
			for x: float in [-8, 0, 8]: draw_circle(p + Vector2(x, 9) * k, 3.6 * k, c, true, -1, true)
		"hand": box(Rect2(p + Vector2(-7, -2) * k, Vector2(14, 12) * k), c, 5); for i in 4: L.call(Vector2(-5.2 + i * 3.5, 2), Vector2(-5.2 + i * 3.5, -9 + absf(i - 1.5) * 1.5), 3)
