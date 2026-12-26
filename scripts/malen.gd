class_name Malen
extends Control
## Grundlage aller Anzeigen: Kästen, Schrift, Symbole, Trickgeld-Sprüche, Sprechblase
var b: Buehne
var bold: Font = load("res://assets/fonts/titel.woff2")
var body: Font = load("res://assets/fonts/text.woff2")
var safe_k := 1.0
var _say := ""
var _say_t := 0.0
var _pops: Array[Dictionary] = []
var _btn := {}                    # Name -> Rect2
static var _sb := {}
const CREAM := Color("fff6e4")
const INK := Color("22303a")
const TEAL := Color("1c8c86")
const RED := Color("dc4a3a")
const MUST := Color("f0aa28")
const GRAU := Color("6b6a5e")
const MITTE := HORIZONTAL_ALIGNMENT_CENTER

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; process_mode = PROCESS_MODE_ALWAYS
func say(s: String, t := 3.4) -> void: _say = s; _say_t = t
## Spruch im Bild: steigt auf und verschwindet
func pop(p: Vector3, s: String, eur := 0, mal := 1) -> void:
	# Schnell gesammelte Münzen zählen in einem Spruch hoch
	if s == "" and _pops.size() and _pops[-1].s == "" and _pops[-1].t < .6: _pops[-1].e += eur; _pops[-1].t = .08; _pops[-1].p = p; return
	_pops.append({"p": p, "s": s, "e": eur, "m": mal, "t": 0.0}); if _pops.size() > 6: _pops.pop_front()
func _process(dt: float) -> void:
	dt /= maxf(.01, Engine.time_scale) if not Buehne.test() else 1.0; _say_t -= dt; for e in _pops.duplicate(): e.t += dt; if e.t > 1.5: _pops.erase(e)

func area() -> Rect2: var i := b.info; return Rect2(Vector2(i.get("l", 0.0), i.get("t", 0.0)) * safe_k, size - Vector2(float(i.get("l", 0.0)) + float(i.get("r", 0.0)), float(i.get("t", 0.0)) + float(i.get("b", 0.0)) * .6) * safe_k)
func box(r: Rect2, c: Color, rad := 14, line := Color(0, 0, 0, 0), lw := 0) -> void:
	var k := [c, rad, line, lw]
	if not _sb.has(k):
		if _sb.size() > 300: _sb.clear()
		var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(rad); s.border_color = line; s.set_border_width_all(lw); s.anti_aliasing_size = .8; _sb[k] = s
	draw_style_box(_sb[k], r)
func txt(f: Font, p: Vector2, s: String, z: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void: draw_string(f, p, s, al, w, z, c)
func rand(f: Font, p: Vector2, s: String, z: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, dick := 9, rc := INK) -> void: draw_string_outline(f, p, s, al, w, z, dick, rc); draw_string(f, p, s, al, w, z, c)
func wide(f: Font, s: String, z: int) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func on_screen(p: Vector3) -> Vector2: return b.cam.unproject_position(p)
## Balken mit fünf Sternen: füllt sich mit den Punkten
func _balken(r: Rect2, punkte: int, plan: Dictionary) -> void:
	box(Rect2(r.position + Vector2(0, 3), r.size), Color(INK, .35), 20); box(r, INK, 20); var st: Array = plan.get("sterne", [1, 2, 3, 4, 5]); var top := float(st[4]); var w := r.size.x - 44; var x0 := r.position.x + 20; var y := r.get_center().y
	var stellen := []; for i in 5: stellen.append((i + 1) / 5.0)
	# Gleichmäßig verteilt, damit man jeden Stern gut sieht
	var k := 0.0
	for i in 5:
		if punkte >= st[i]: k = stellen[i]; continue
		var von := 0.0 if i == 0 else float(st[i - 1]); k = i * .2 + .2 * clampf((punkte - von) / maxf(1, float(st[i]) - von), 0, 1); break
	draw_line(Vector2(x0, y), Vector2(x0 + w, y), Color(CREAM, .18), 9, true); if k > .01: draw_line(Vector2(x0, y), Vector2(x0 + w * k, y), MUST if top > 0 else TEAL, 9, true)
	for i in 5: var an: bool = punkte >= st[i]; _star(Vector2(x0 + w * stellen[i], y), 13, INK); _star(Vector2(x0 + w * stellen[i], y), 10.5, MUST if an else Color("6d7a84"))
static func euro(n: int) -> String:
	var s := str(n); var o := ""
	while s.length() > 3: o = "." + s.right(3) + o; s = s.left(-3)
	return s + o + " €"
## Knopf mit Schatten. Gibt die Fläche unter dem Namen frei
func knopf(n: String, r: Rect2, s: String, c := MUST, z := 18, an := true) -> void:
	box(Rect2(r.position + Vector2(0, 4), r.size), INK, int(minf(25, r.size.y / 2))); box(r, c, int(minf(25, r.size.y / 2))); txt(bold, r.position + Vector2(0, r.size.y / 2 + z * .36), s, z, INK, MITTE, r.size.x); if an: _btn[n] = r
func hat(p: Vector2) -> String:
	for n: String in _btn: if (_btn[n] as Rect2).has_point(p): return n
	return ""

func blase(a: Rect2, y: float) -> void:
	if _say_t <= 0: return
	var z := 19; var sw := wide(body, _say, z) + 40; if sw > a.size.x - 16: z = 15; sw = wide(body, _say, z) + 32
	var al := minf(1, _say_t * 3); box(Rect2(a.get_center().x - sw / 2, y, sw, 40), Color(INK, .88 * al), 20); txt(body, Vector2(a.get_center().x - sw / 2, y + 27), _say, z, Color(CREAM, al), MITTE, sw)
func pops() -> void:
	for e in _pops:
		var q: float = e.t; var k := lerpf(.3, 1, 1 - pow(1 - minf(1, q * 5), 3)) * (1 + .25 * maxf(0, .2 - absf(q - .2)) * 5); var al := clampf((1.5 - q) * 3, 0, 1); var p := on_screen(e.p) - Vector2(0, 34 + q * 34); var a := area(); p.x = clampf(p.x, a.position.x + 90, a.end.x - 90); p.y = maxf(p.y, a.position.y + 84)
		draw_set_transform(p, sin(q * 14) * .05 * maxf(0, 1 - q * 2), Vector2.ONE * k); rand(bold, Vector2(-200, 0), e.s, 22, Color(CREAM, al), MITTE, 400, 10, Color(INK, al))
		if e.e > 0: rand(bold, Vector2(-200, 24), "+" + euro(e.e) + ("  x%d" % e.m if e.m > 1 else ""), 20, Color(MUST, al), MITTE, 400, 9, Color(INK, al))
		draw_set_transform(Vector2.ZERO)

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
		"seife":
			box(Rect2(p + Vector2(-13, -4) * k, Vector2(26, 15) * k), Color("ff9fb8", al), int(6 * k)); box(Rect2(p + Vector2(-9, -1) * k, Vector2(18, 5) * k), Color("ffd0dc", al), int(2 * k))
			for e: Vector3 in [Vector3(-8, -10, 4), Vector3(1, -13, 5.5), Vector3(10, -9, 3.4)]: draw_circle(p + Vector2(e.x, e.y) * k, e.z * k, Color("8fd8ee", al), true, -1, true); draw_circle(p + Vector2(e.x - e.z * .3, e.y - e.z * .3) * k, e.z * .3 * k, Color(1, 1, 1, al), true, -1, true)
		"feder":
			var q := PackedVector2Array(); for i in 9: q.append(p + Vector2(-8 if i % 2 else 8, 11 - i * 2.3) * k)
			draw_polyline(q, Color("7c8b98", al), 3 * k, true); box(Rect2(p + Vector2(-11, -13) * k, Vector2(22, 5) * k), Color(RED, al), 2); box(Rect2(p + Vector2(-11, 10) * k, Vector2(22, 4) * k), c, 2)
		"pflanze":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 2) * k, p + Vector2(9, 2) * k, p + Vector2(6, 13) * k, p + Vector2(-6, 13) * k]), Color("c8694a", al))
			for e: Vector3 in [Vector3(-6, -3, 6), Vector3(6, -3, 6), Vector3(0, -8, 7)]: draw_circle(p + Vector2(e.x, e.y) * k, e.z * k, Color("4fa566", al), true, -1, true)
			for x: float in [-3, 3]: draw_circle(p + Vector2(x, -4) * k, 2.2 * k, Color(1, 1, 1, al), true, -1, true); draw_circle(p + Vector2(x, -4) * k, 1.1 * k, Color(INK, al), true, -1, true)
		"magnet":
			draw_arc(p + Vector2(0, 0) * k, 8.5 * k, 0, PI, 18, Color(RED, al), 7 * k, true)
			for x: float in [-8.5, 8.5]: box(Rect2(p + Vector2(x - 3.5, -6) * k, Vector2(7, 7) * k), Color(RED, al), 0); box(Rect2(p + Vector2(x - 3.5, -12) * k, Vector2(7, 6) * k), Color("a9b6c4", al), 1)
		"schuhe":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -8) * k, p + Vector2(-3, -8) * k, p + Vector2(3, 0) * k, p + Vector2(12, 3) * k, p + Vector2(13, 8) * k, p + Vector2(-12, 8) * k]), c); L.call(Vector2(-12, 10), Vector2(13, 10), 3.5); for i in 2: L.call(Vector2(-19, -4 + i * 6), Vector2(-15, -4 + i * 6), 2.4)
		"rakete":
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -14) * k, p + Vector2(6, -5) * k, p + Vector2(6, 7) * k, p + Vector2(-6, 7) * k, p + Vector2(-6, -5) * k]), c); draw_circle(p + Vector2(0, -3) * k, 2.6 * k, INK, true, -1, true)
			for x: float in [-1, 1]: draw_colored_polygon(PackedVector2Array([p + Vector2(x * 6, 0) * k, p + Vector2(x * 11, 9) * k, p + Vector2(x * 6, 7) * k]), Color(RED, al))
			draw_colored_polygon(PackedVector2Array([p + Vector2(-4, 8) * k, p + Vector2(4, 8) * k, p + Vector2(0, 15) * k]), Color(MUST, al))
		"rudi":
			draw_circle(p, 10 * k, c, true, -1, true); for x: float in [-8, 8]: draw_circle(p + Vector2(x, -8) * k, 4 * k, c, true, -1, true); draw_circle(p + Vector2(x * .5, -1) * k, 4 * k, INK, true, -1, true); draw_circle(p + Vector2(x * .5, -1.5) * k, 1.6 * k, Color(1, 1, 1), true, -1, true)
			draw_circle(p + Vector2(0, 5) * k, 2.2 * k, INK, true, -1, true)
		"garten": _icon("pflanze", p, c, k, al)
		"palast", "krone":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 8) * k, p + Vector2(-13, -7) * k, p + Vector2(-6, 0) * k, p + Vector2(0, -11) * k, p + Vector2(6, 0) * k, p + Vector2(13, -7) * k, p + Vector2(13, 8) * k]), c)
		"haus":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-13, -1) * k, p + Vector2(1, -13) * k, p + Vector2(14, 1) * k]), c); box(Rect2(p + Vector2(-9, -2) * k, Vector2(19, 13) * k), c, 2); box(Rect2(p + Vector2(-2, 3) * k, Vector2(6, 8) * k), INK, 1)
		"hammer": L.call(Vector2(-9, 11), Vector2(4, -4), 4); draw_colored_polygon(PackedVector2Array([p + Vector2(-3, -9) * k, p + Vector2(4, -14) * k, p + Vector2(14, -3) * k, p + Vector2(8, 2) * k]), c)
		"pinguin":
			draw_circle(p + Vector2(0, 2) * k, 10 * k, INK, true, -1, true); draw_circle(p + Vector2(0, -6) * k, 7 * k, INK, true, -1, true); draw_circle(p + Vector2(0, 4) * k, 7 * k, c, true, -1, true); for x: float in [-3, 3]: draw_circle(p + Vector2(x, -7) * k, 2.4 * k, c, true, -1, true); draw_circle(p + Vector2(x, -7) * k, 1.1 * k, INK, true, -1, true)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-3.5, -4) * k, p + Vector2(3.5, -4) * k, p + Vector2(0, 0) * k]), Color(MUST, al))
		"rempel": L.call(Vector2(-13, 6), Vector2(-3, 6), 2.6); L.call(Vector2(-14, 0), Vector2(-6, 0), 2.6); L.call(Vector2(-13, -6), Vector2(-3, -6), 2.6); draw_colored_polygon(PackedVector2Array([p + Vector2(0, -11) * k, p + Vector2(13, 0) * k, p + Vector2(0, 11) * k, p + Vector2(4, 0) * k]), c)
		"eis":
			for i in 3: var d := Vector2.from_angle(i * PI / 3) * 11; L.call(d, -d, 2.6); for q: float in [-1, 1]: var e := d * q * .62; L.call(e, e + Vector2.from_angle(d.angle() + (0.0 if q > 0 else PI) + .8) * 5, 2); L.call(e, e + Vector2.from_angle(d.angle() + (0.0 if q > 0 else PI) - .8) * 5, 2)
		"dunkel": draw_circle(p + Vector2(0, -3) * k, 8 * k, c, true, -1, true); box(Rect2(p + Vector2(-4, 5) * k, Vector2(8, 6) * k), c, 2); draw_line(p + Vector2(-12, 10) * k, p + Vector2(12, -13) * k, Color(RED, al), 3.4 * k, true)
		"enten": _icon("ente", p + Vector2(-6, 3) * k, INK, k * .72, al); _icon("ente", p + Vector2(7, -3) * k, INK, k * .72, al)
		"riesig": _icon("sack", p, c, k * 1.35, al); draw_arc(p + Vector2(0, 5) * k, 4 * k, .9, TAU - .9, 12, INK, 2 * k, true)
		"mond": draw_circle(p, 11 * k, Color("ffe6a8", al), true, -1, true); for e: Vector3 in [Vector3(-4, -3, 2.6), Vector3(4, 1, 3), Vector3(-2, 6, 1.8)]: draw_circle(p + Vector2(e.x, e.y) * k, e.z * k, Color("e0b96a", al), true, -1, true)
		"doppelt": for x: float in [-6, 6]: draw_circle(p + Vector2(x, -5) * k, 5 * k, c, true, -1, true); draw_arc(p + Vector2(x, 10) * k, 6 * k, PI, TAU, 14, c, 6 * k, true)
		"zwerg": draw_circle(p + Vector2(0, 0) * k, 3.4 * k, c, true, -1, true); draw_arc(p + Vector2(0, 9) * k, 3.4 * k, PI, TAU, 10, c, 4 * k, true); for x: float in [-1, 1]: L.call(Vector2(x * 14, -9), Vector2(x * 8, -3), 2.6); L.call(Vector2(x * 8, -3), Vector2(x * 8.5, -8), 2.4); L.call(Vector2(x * 8, -3), Vector2(x * 13, -2.5), 2.4)
		"eile":
			box(Rect2(p + Vector2(-11, 6) * k, Vector2(22, 6) * k), c, 2); draw_arc(p + Vector2(0, 5) * k, 6 * k, PI, TAU, 16, Color(RED, al), 7 * k, true); for x: float in [-1, 0, 1]: L.call(Vector2(x * 11, -8 - (3 if x == 0 else 0)), Vector2(x * 14, -11 - (4 if x == 0 else 0)), 2.6)
		"knall": _icon("dyn", p, c, k, al)
		"muede": for i in 3: txt(bold, p + Vector2(-12 + i * 8, 9 - i * 7) * k, "Z", int((10 + i * 4) * k), c)
		"geld": draw_circle(p, 11 * k, Color(MUST, al), true, -1, true); draw_circle(p, 8 * k, Color("ffd76a", al), true, -1, true); txt(bold, p + Vector2(-10, 5) * k, "€", int(14 * k), Color("8a4a08", al), HORIZONTAL_ALIGNMENT_CENTER, 20 * k)
		"uhr": draw_circle(p, 11 * k, c, true, -1, true); draw_circle(p, 8 * k, INK, true, -1, true); L.call(Vector2.ZERO, Vector2(0, -5.5), 2.2); L.call(Vector2.ZERO, Vector2(4, 2), 2.2); L.call(Vector2(-4, -14), Vector2(4, -14), 3)
		"schacht": box(Rect2(p + Vector2(-12, -10) * k, Vector2(24, 20) * k), c, int(4 * k)); for i in 3: draw_line(p + Vector2(-8, -5 + i * 5) * k, p + Vector2(8, -5 + i * 5) * k, INK, 2.6 * k, true)
		"saug": draw_circle(p, 12 * k, c, true, -1, true); draw_arc(p, 8.5 * k, 0, TAU, 24, INK, 1.6 * k, true); for x: float in [-3.6, 3.6]: draw_circle(p + Vector2(x, -3) * k, 1.9 * k, INK, true, -1, true); draw_circle(p + Vector2(0, 4) * k, 2.6 * k, Color(RED, al), true, -1, true)
		"strauss": L.call(Vector2(2, -9), Vector2(0, 2), 4); draw_circle(p + Vector2(-3, 5) * k, 8 * k, c, true, -1, true); draw_circle(p + Vector2(3, -10) * k, 4.5 * k, c, true, -1, true); draw_colored_polygon(PackedVector2Array([p + Vector2(6, -12) * k, p + Vector2(14, -9) * k, p + Vector2(6, -7) * k]), Color(MUST, al)); draw_circle(p + Vector2(4, -11) * k, 1.3 * k, INK, true, -1, true)
		"maske": draw_circle(p, 11 * k, c, true, -1, true); box(Rect2(p + Vector2(-12, -6) * k, Vector2(24, 9) * k), INK if c != INK else CREAM, int(4 * k)); for x: float in [-4.4, 4.4]: draw_circle(p + Vector2(x, -1.6) * k, 2.7 * k, Color(1, 1, 1, al), true, -1, true); draw_circle(p + Vector2(x, -1.6) * k, 1.3 * k, INK, true, -1, true)
		"pfeife": draw_circle(p + Vector2(-3, 3) * k, 8.5 * k, c, true, -1, true); draw_colored_polygon(PackedVector2Array([p + Vector2(-4, -5.5) * k, p + Vector2(13, -5.5) * k, p + Vector2(13, 0) * k, p + Vector2(4, 1) * k]), c); draw_circle(p + Vector2(-3, 3) * k, 3.4 * k, Color(RED, al), true, -1, true); for x: float in [-1, 0, 1]: L.call(Vector2(-3 + x * 6, -9 + absf(x)), Vector2(-4 + x * 9, -14 + absf(x) * 2), 2.2)
		"riegel": box(Rect2(p + Vector2(-9, -2) * k, Vector2(18, 14) * k), c, int(3 * k)); draw_arc(p + Vector2(0, -2) * k, 6 * k, PI, TAU, 16, c, 3.4 * k, true); draw_circle(p + Vector2(0, 4) * k, 2.4 * k, INK if c != INK else CREAM, true, -1, true)
		"kleber": for e: Vector3 in [Vector3(-6, 3, 6), Vector3(5, 4, 7), Vector3(0, -3, 7)]: draw_circle(p + Vector2(e.x, e.y) * k, e.z * k, Color("ff7fb0", al), true, -1, true); draw_circle(p + Vector2(-2, -5) * k, 2.4 * k, Color(1, 1, 1, al * .8), true, -1, true)
		"donut": draw_circle(p, 11 * k, Color("d99a5c", al), true, -1, true); draw_circle(p, 9.4 * k, Color("ff8fb8", al), true, -1, true); draw_circle(p, 3.8 * k, INK if c == CREAM else CREAM, true, -1, true); for i in 6: var d := Vector2.from_angle(i * 1.05 + .3) * 6.6; L.call(d, d + Vector2.from_angle(i * 2.1) * 2.4, 1.8)
		"waldi": _icon("hund", p, c, k, al)
		"sohlen": _icon("schuhe", p, c, k, al)
		"seil": L.call(Vector2(0, -15), Vector2(0, 2), 2.4); draw_circle(p + Vector2(0, 1) * k, 5 * k, c, true, -1, true); draw_arc(p + Vector2(0, 12) * k, 5 * k, PI, TAU, 12, c, 6 * k, true)
		"geist": draw_circle(p + Vector2(0, -3) * k, 9 * k, c, true, -1, true); box(Rect2(p + Vector2(-9, -3) * k, Vector2(18, 12) * k), c, 0); for i in 3: draw_circle(p + Vector2(-6 + i * 6, 9) * k, 3 * k, c, true, -1, true); for x: float in [-3.4, 3.4]: draw_circle(p + Vector2(x, -4) * k, 2 * k, INK if c != INK else CREAM, true, -1, true)
		"alarm": _icon("eile", p, c, k, al)
		"pokal": draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -12) * k, p + Vector2(8, -12) * k, p + Vector2(5, 0) * k, p + Vector2(-5, 0) * k]), c); L.call(Vector2(0, 0), Vector2(0, 8), 3); box(Rect2(p + Vector2(-7, 7) * k, Vector2(14, 5) * k), c, 2); for x: float in [-1, 1]: draw_arc(p + Vector2(x * 8, -7) * k, 3.6 * k, 0, TAU, 12, c, 2 * k, true)
		"marke": _star(p, 13 * k, c); draw_circle(p, 4.4 * k, INK if c != INK else CREAM, true, -1, true)
		"motor": draw_circle(p, 9 * k, c, true, -1, true); for i in 8: var d := Vector2.from_angle(i * PI / 4); L.call(d * 8, d * 12.5, 4); draw_circle(p, 3.8 * k, INK if c != INK else CREAM, true, -1, true)
		"stange": box(Rect2(p + Vector2(-13, -4) * k, Vector2(26, 8) * k), c, int(3 * k)); for x: float in [-9, 0, 9]: draw_colored_polygon(PackedVector2Array([p + Vector2(x - 4, -4) * k, p + Vector2(x + 4, -4) * k, p + Vector2(x, -13) * k]), c)
		"polster": box(Rect2(p + Vector2(-12, -9) * k, Vector2(24, 18) * k), c, int(7 * k)); L.call(Vector2(-7, -4), Vector2(7, 4), 2); draw_circle(p, 2.4 * k, INK if c != INK else CREAM, true, -1, true)
		"sirene": box(Rect2(p + Vector2(-11, 6) * k, Vector2(22, 6) * k), c, 2); draw_arc(p + Vector2(0, 5) * k, 6 * k, PI, TAU, 16, Color("4aa3ff", al), 7 * k, true); for x: float in [-1, 1]: L.call(Vector2(x * 11, -8), Vector2(x * 14, -11), 2.4); L.call(Vector2(0, -10), Vector2(0, -15), 2.4)
		"netz": for i in 4: L.call(Vector2(-12 + i * 8, -12), Vector2(-12 + i * 8, 12), 2); L.call(Vector2(-12, -12 + i * 8), Vector2(12, -12 + i * 8), 2)
		"hubi": draw_circle(p + Vector2(-2, 2) * k, 7.5 * k, c, true, -1, true); L.call(Vector2(2, 1), Vector2(14, -2), 3.4); L.call(Vector2(-14, -9), Vector2(10, -9), 2.6); L.call(Vector2(-2, -9), Vector2(-2, -4), 2.4); L.call(Vector2(-9, 12), Vector2(5, 12), 2.4); draw_circle(p + Vector2(-5, 1) * k, 3 * k, Color("8fd8ee", al), true, -1, true)
		"roller": for x: float in [-8, 8]: draw_circle(p + Vector2(x, 8) * k, 4.6 * k, c, true, -1, true); L.call(Vector2(-8, 6), Vector2(4, 6), 4); L.call(Vector2(8, 8), Vector2(4, -9), 3); L.call(Vector2(1, -10), Vector2(8, -10), 3); box(Rect2(p + Vector2(-11, -3) * k, Vector2(9, 5) * k), c, 2)
		"torte": draw_circle(p + Vector2(0, -2) * k, 9 * k, Color(1, .98, .92, al), true, -1, true); box(Rect2(p + Vector2(-12, 2) * k, Vector2(24, 7) * k), Color("d99a5c", al), int(3 * k)); draw_circle(p + Vector2(0, -10) * k, 3.4 * k, Color(RED, al), true, -1, true)
