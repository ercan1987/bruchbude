class_name City
extends Node3D
## Grundlage für jeden Ort: Bodenplatte, Wege, Sichtlinien, Bauteile, aufklappendes Haus. Die Orte selbst liegen in scripts/orte
const W := 88
const H := 72
const OZ := -4.0                  # Nordkante der Platte
const C := .5
const CREAM := "f4e6cb"
const TEAL := "1c8c86"
const RED := "dc4a3a"
const MUST := "f0aa28"
const PLUM := "5b3a63"
const MINT := "9fd8bd"
const PINK := "f2a59b"
const SKY := "8cc7e0"
const WOOD := "c98f58"
const INK := "2a3140"
var walk := PackedByteArray()     # 1 = versperrt
var sight := PackedByteArray()    # 1 = undurchsichtig
var astar := AStarGrid2D.new()
var hunt := AStarGrid2D.new()     # für Wachen: gesetzte Wände sind teuer, aber zu durchbrechen
var k := Kit.new()                # alles, was fest steht
var shade := Image.create(W * 2, H * 2, false, Image.FORMAT_L8)
var panels: Array[Dictionary] = []
var lid: Node3D
var open := 0.0
var want_open := false
var signs: Array[Label3D] = []
var boat: Node3D
# ---------- Das legt jeder Ort selbst fest ----------
var g: Game
var haus := Rect2(14, 6, 16, 12)  # dieser Bereich klappt auf, sobald man nahe kommt
var mitte := Vector3(22, 0, 12)   # Mitte des Dachs
var wh := 3.0                     # Höhe der Außenwände
var pfeil := Vector3(22, 6, 15)   # hierhin zeigt der erste Pfeil
var start := Vector3(10.6, 0, 20.2)
var auto := Vector3(9, 0, 22)
var forbid: Array[Rect2] = []     # hier darf man nicht gesehen werden
var werkzeug := {"dyn": 2, "wand": 3, "ente": 2}
var runden: Array = []            # Wege der Wachen
var wache := {}                   # Aussehen der Wachen, leer = üblich
var beute: Array = []             # [Art, x, z, Wert]
var linsen: Array[Dictionary] = []
var linse_aus := 0.0              # so lange sind die Kameras blind
var dinge: Array[Dictionary] = [] # alles, was man benutzen kann
var tore := {}                    # Türen: Name -> {node, a, b, dreh}
var hunde: Array = []             # [Platz, Hütte, Runde]
var pinguine: Array = []          # Plätze
var strauss: Array = []           # [Nest, Gehege]
var saug: Array = []              # Plätze der Saugroboter
var polizei := [12.0, 34.0, 60.0, 90.0] # Sekunden nach dem Alarm
var auftakt := "Schleich zur Hintertür, hinter dem Café."
var stern2 := "Alles mitgenommen"
var stern3 := "Kein Alarm"
var tipps: Array = ["Die Ente lockt Wachen weg."]
var laub := ["4fa566", "3d8f57"]  # Farben der Bäume im Park
var amb := Color.WHITE            # Lichtstimmung
var sonne := Color("fff0d2")
var himmel := Color("1c5f55")
var eltern: Node3D                # Wände hängen hieran, sonst am Ort selbst
var extra := true                 # zufällige Zusatzbeute hinlegen
var flach := false                # keine weichen Schatten eintragen (für Bewegliches)
var kappe := {CREAM: TEAL}        # Farbe der Mauerkrone je Wandfarbe
func _bau() -> void: pass
func ziel() -> String: return "Hol die Beute"
func hinweis() -> String: return ""
func drittes() -> bool: return not g.alarm
func rechtzeitig() -> bool: return true
func genommen(_l: Dictionary) -> void: pass
func tick(_dt: float) -> void: pass
func schub(_p: Vector3) -> Vector3: return Vector3.ZERO
## Rutschige Stelle? Am Glatteistag überall
func glatt(p: Vector3) -> bool: return g.dr("eis") or eisig(p)
func eisig(_p: Vector3) -> bool: return false
## Zufällige freie Stelle in einem Bereich, vom Start aus erreichbar
func platz(r: Rect2, versuche := 30) -> Vector3:
	for i in versuche: var p := Vector3(randf_range(r.position.x, r.end.x), 0, randf_range(r.position.y, r.end.y)); if not blocked(p) and not blocked(p + Vector3(.5, 0, 0)) and not blocked(p - Vector3(.5, 0, 0)) and not blocked(p + Vector3(0, 0, .5)) and not blocked(p - Vector3(0, 0, .5)): return p
	return Vector3(-1, 0, 0)
func verboten(p: Vector3) -> bool:
	for r in forbid: if r.has_point(Vector2(p.x, p.z)): return true
	return false

func cell(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / C), floori((p.z - OZ) / C))
func at(q: Vector2i) -> Vector3: return Vector3((q.x + .5) * C, 0, (q.y + .5) * C + OZ)
func inside(q: Vector2i) -> bool: return q.x >= 0 and q.y >= 0 and q.x < W and q.y < H
func blocked(p: Vector3) -> bool: var q := cell(p); return not inside(q) or walk[q.y * W + q.x] == 1
func opaque(p: Vector3) -> bool: var q := cell(p); return not inside(q) or sight[q.y * W + q.x] == 1

func fill(a: Vector2, b: Vector2, w: int, s: int) -> void:
	for y in range(floori((a.y - OZ) / C + .01), ceili((b.y - OZ) / C - .01)):
		for x in range(floori(a.x / C + .01), ceili(b.x / C - .01)):
			if x < 0 or y < 0 or x >= W or y >= H: continue
			walk[y * W + x] = w; sight[y * W + x] = s; astar.set_point_solid(Vector2i(x, y), w == 1); hunt.set_point_solid(Vector2i(x, y), w == 1); hunt.set_point_weight_scale(Vector2i(x, y), 1.0)
## Selbst gesetzte Wand eintragen
func bar(a: Vector2, b: Vector2) -> void:
	fill(a, b, 1, 1)
	for y in range(floori((a.y - OZ) / C + .01), ceili((b.y - OZ) / C - .01)):
		for x in range(floori(a.x / C + .01), ceili(b.x / C - .01)): if inside(Vector2i(x, y)): hunt.set_point_solid(Vector2i(x, y), false); hunt.set_point_weight_scale(Vector2i(x, y), 26.0)
## Hindernis eintragen, dazu ein weicher Schatten auf dem Boden
func solid(x0: float, z0: float, x1: float, z1: float, high := true) -> void:
	fill(Vector2(x0, z0), Vector2(x1, z1), 1, 1 if high else 0); dark(x0, z0, x1, z1)
func dark(x0: float, z0: float, x1: float, z1: float, l := 0.0) -> void:
	if flach: return
	shade.fill_rect(Rect2i(Vector2i(roundi(x0 * 4), roundi((z0 - OZ) * 4)), Vector2i(maxi(1, roundi((x1 - x0) * 4)), maxi(1, roundi((z1 - z0) * 4)))), Color(l, l, l))

## Freie Sicht zwischen zwei Punkten am Boden
func sees(a: Vector3, b: Vector3) -> bool:
	var d := b - a; d.y = 0; var l := d.length(); var s := ceili(l / .2)
	for i in range(1, s): if opaque(a + d * i / s): return false
	return true
## Kann eine Figur geradeaus dorthin laufen?
func clear(a: Vector3, b: Vector3) -> bool:
	var d := b - a; d.y = 0; var l := d.length(); if l < .01: return true
	var s := ceili(l / .2); var o := Vector3(-d.z, 0, d.x) / l * .24
	for i in range(0, s + 1):
		var p := a + d * i / s
		if blocked(p + o) or blocked(p - o): return false
	return true
func greifbar(a: Vector3, b: Vector3) -> bool: return clear(a, b) or (a.distance_to(b) < .7 and sees(a, b))
func free_near(q: Vector2i) -> Vector2i:
	if inside(q) and not astar.is_point_solid(q): return q
	for r in range(1, 9):
		var best := Vector2i(-1, -1); var bd := 1e9
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				var e := q + Vector2i(x, y); var d := Vector2(x, y).length_squared()
				if maxi(absi(x), absi(y)) == r and inside(e) and not astar.is_point_solid(e) and d < bd: bd = d; best = e
		if best.x >= 0: return best
	return Vector2i(-1, -1)
## Weg mit geglätteten Ecken. Ist das Ziel versperrt, führt er so nah heran wie möglich
func path(a: Vector3, b: Vector3, ram := false) -> PackedVector3Array:
	var o := PackedVector3Array(); var qa := free_near(cell(a)); var qb := free_near(cell(b))
	if qa.x < 0 or qb.x < 0: return o
	var ids := (hunt if ram else astar).get_id_path(qa, qb, true); if ids.is_empty(): return o
	var pts := PackedVector3Array(); for q: Vector2i in ids: pts.append(at(q))
	if ids[-1] == cell(b) and not blocked(b): pts[-1] = Vector3(b.x, 0, b.z)
	var p := Vector3(a.x, 0, a.z); var i := 0
	while i < pts.size():
		var j := mini(pts.size() - 1, i + 24)
		while j > i and not clear(p, pts[j]): j -= 1
		o.append(pts[j]); p = pts[j]; i = j + 1
	return o

func _ready() -> void:
	walk.resize(W * H); sight.resize(W * H); shade.fill(Color.WHITE)
	astar.region = Rect2i(0, 0, W, H); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update()
	hunt.region = astar.region; hunt.diagonal_mode = astar.diagonal_mode; hunt.update()
	_bau()
	add_child(k.node()); _shade_tex()

func _shade_tex() -> void:
	# Klein rechnen und wieder groß ziehen gibt einen billigen weichen Schatten
	var s := shade.duplicate() as Image; s.resize(W, H, Image.INTERPOLATE_BILINEAR); s.resize(W / 2, H / 2, Image.INTERPOLATE_BILINEAR); s.resize(W * 2, H * 2, Image.INTERPOLATE_CUBIC)
	var m := Kit.material(); m.set_shader_parameter("g_shade", ImageTexture.create_from_image(s)); m.set_shader_parameter("g_rect", Vector4(0, OZ, W * C, H * C))

## Bodenplatte mit Straße. Im Süden Meer oder Park
func platte(sued := "meer", boden := "e3d3b5", rand := "cdb48c", gras := "8cc06e") -> void:
	var stone := Kit.col(boden, .15); var w := W * C
	k.box(Vector3(w / 2, -.62, 13), Vector3(w + .8, 1.2, 34.6), Kit.col(rand, .2), .25, 3)
	k.box(Vector3(w / 2, -.05, 12.8), Vector3(w, .1, 33.6), stone, .04)
	# Fahrbahn und Gehwegkanten
	k.box(Vector3(w / 2, 0.0, 24), Vector3(w, .03, 6), Kit.col("5f6a7a", .25), .01)
	for z: float in [20.9, 27.1]: k.box(Vector3(w / 2, .03, z), Vector3(w, .1, .22), Kit.col("f3ead6", .3), .04)
	for i in 11: k.box(Vector3(2.2 + i * 4, .02, 24), Vector3(1.7, .025, .16), Kit.col("f7edd6", .3), .01)
	for i in 7: k.box(Vector3(18.6, .02, 21.7 + i * .78), Vector3(2.6, .025, .42), Kit.col("f7edd6", .3), .01)
	# Platten auf dem Gehweg
	for i in 22: k.box(Vector3(1 + i * 2, .004, 19.7), Vector3(1.9, .02, 2.0), Kit.col("ecdcbd" if i % 2 else "e6d3b0", .15), .02)
	for i in 22: k.box(Vector3(1 + i * 2, .004, 28.4), Vector3(1.9, .02, 2.2), Kit.col("e6d3b0" if i % 2 else "ecdcbd", .15), .02)
	if sued == "meer": _meer(w)
	else: _park(w, gras)
	# Matte und Werkzeug drumherum: Die Stadt ist ein Bausatz auf dem Basteltisch
	var mp := PlaneMesh.new(); mp.size = Vector2(170, 130); var mt := MeshInstance3D.new(); mt.mesh = mp; mt.position = Vector3(22, -1.24, 14); var mm := ShaderMaterial.new(); mm.shader = load("res://shaders/mat.gdshader"); mt.material_override = mm; mt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mt)
	var t := Kit.new(); var r := Basis(Vector3.UP, .5) * Basis(Vector3.RIGHT, PI / 2)
	t.lathe(Vector3(50, -.3, -2), [[0, 0], [.9, 0], [.9, 18], [.86, 18.2], [.3, 20.6], [0, 21.6]], Kit.col(MUST, .5), 6, r); t.lathe(Vector3(50, -.3, -2) + r * Vector3(0, 20.3, 0), [[.36, 0], [.0, 1.4]], Kit.col(INK, .4), 10, r)
	# Gießast mit Bauteilen
	var g := Kit.col("e9e2d4", .5); t.box(Vector3(-7, -.95, 12), Vector3(.35, .35, 22), g, .15, 2).box(Vector3(-13, -.95, 12), Vector3(.35, .35, 22), g, .15, 2)
	for i in 5:
		t.box(Vector3(-10, -.95, 1.2 + i * 5.4), Vector3(6, .35, .35), g, .15, 2)
		if i < 4: t.box(Vector3(-10, -.95, 3.9 + i * 5.4), Vector3(3.2, .3, 2.2), g, .12, 2).box(Vector3(-7.8, -.95, 3.9 + i * 5.4), Vector3(1.6, .2, .2), g, .08)
	add_child(t.node())
## Meer und Kaimauer
func _meer(w: float) -> void:
	k.box(Vector3(w / 2, .06, 29.75), Vector3(w, .22, .45), Kit.col("fff3dd", .3), .08, 2); solid(0, 29.5, w, 32, false)
	var sea := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(w + .5, 6.2); sea.mesh = pm; sea.position = Vector3(w / 2, .0, 33); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/wasser.gdshader"); sea.material_override = sm; sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sea)
	var rim := Kit.new(); rim.box(Vector3(w / 2, -.68, 33.2), Vector3(w + .8, 1.3, 6.2), Kit.col("0f7f8c", .8), .2, 3); add_child(rim.node())
	var bk := Kit.new(); bk.box(Vector3(0, .12, 0), Vector3(3.4, .7, 1.5), Kit.col(RED, .6), .34, 3, Basis.IDENTITY, Vector2(1.1, 1.2)).box(Vector3(0, .48, 0), Vector3(2.9, .1, 1.2), Kit.col(WOOD), .04).cyl(Vector3(.3, .4, 0), .06, 2.8, Kit.col(CREAM)).box(Vector3(-.55, 1.8, 0), Vector3(1.5, 2.0, .06), Kit.col(CREAM, .2), .03, 1, Basis(Vector3.UP, .25), Vector2(.12, 1))
	boat = bk.node(); boat.position = Vector3(33, 0, 32.4); boat.rotation.y = .2; add_child(boat)
func _park(w: float, gras: String) -> void:
	k.box(Vector3(w / 2, -.62, 33.1), Vector3(w + .8, 1.2, 6.2), Kit.col("cdb48c", .2), .25, 3); k.box(Vector3(w / 2, -.03, 32.8), Vector3(w, .12, 6.6), Kit.col(gras, .1), .05)
	solid(0, 29.5, w, 32, false); shade.fill_rect(Rect2i(0, int((29.5 - OZ) * 4), W * 2, 12), Color(.93, .93, .93))
	for i in 9: baum(2.5 + i * 4.9, 31.6 + (i % 3) * .9, .85 + (i % 2) * .3, false, laub[0], laub[1])
	for i in 14: k.ball(Vector3(1.2 + i * 3.2, .04, 30.6 + (i * 7 % 5) * .8), Vector3(.12, .1, .12), Kit.col([PINK, MUST, CREAM][i % 3], .3), 6)

## Die Goldene Nase: mit Brille und Schnurrbart
static func nase(q: Kit, p: Vector3, s: float) -> void:
	var gd := Kit.col("ffc53a", .92); var ink := Kit.col(INK, .7); var hr := Kit.col("6e3b25", .3)
	q.box(p + Vector3(0, .95, 0) * s, Vector3(.8, 1.2, .7) * s, gd, .22 * s, 3, Basis(Vector3.RIGHT, -.3), Vector2(.5, .4)); q.ball(p + Vector3(0, .62, .36) * s, Vector3(.5, .36, .42) * s, gd, 16)
	for x: float in [-1, 1]:
		q.ball(p + Vector3(x * .4, .54, .18) * s, Vector3(.26, .24, .3) * s, gd, 12); q.lathe(p + Vector3(x * .66, 1.35, .22) * s, [[.38 * s, -.05 * s], [.47 * s, -.05 * s], [.47 * s, .06 * s], [.38 * s, .06 * s], [.38 * s, -.05 * s]], ink, 18, Basis(Vector3.RIGHT, PI / 2 - .3)); q.lathe(p + Vector3(x * .66, 1.35, .2) * s, [[0, 0], [.4 * s, 0], [.4 * s, .02 * s], [0, .03 * s]], Kit.col("b9e2ee", .95), 16, Basis(Vector3.RIGHT, PI / 2 - .3))
		q.ball(p + Vector3(x * .36, .26, .34) * s, Vector3(.42, .19, .2) * s, hr, 12, Basis(Vector3.BACK, -x * .2)); q.ball(p + Vector3(x * .78, .3, .28) * s, Vector3(.24, .11, .13) * s, hr, 10, Basis(Vector3.BACK, x * .55))
	q.box(p + Vector3(0, 1.4, .24) * s, Vector3(.42, .1, .1) * s, ink, .03 * s, 1)

## Kugelbaum
func baum(x: float, z: float, s := 1.0, fest := true, a := "4fa566", b := "3d8f57") -> void:
	var p := Vector3(x, 0, z); k.lathe(p, [[.2 * s, 0], [.13 * s, .3 * s], [.12 * s, 1.4 * s]], Kit.col("a87a48", .15), 8)
	k.ball(p + Vector3(0, 1.9, 0) * s, Vector3(.95, .85, .95) * s, Kit.col(a, .15), 12); k.ball(p + Vector3(.45, 2.5, .1) * s, Vector3(.65, .6, .65) * s, Kit.col(b, .15), 10); k.ball(p + Vector3(-.4, 2.55, -.2) * s, Vector3(.6, .55, .6) * s, Kit.col(a, .15), 10)
	if fest: solid(x - .3, z - .3, x + .3, z + .3, false)
## Säulenbaum
func zypresse(x: float, z: float, h := 3.0, c := "2f7d58") -> void:
	k.lathe(Vector3(x, 0, z), [[.12, 0], [.12, .3], [.42, .4], [.5, .9], [.4, h * .6], [.18, h * .9], [0, h]], Kit.col(c, .15), 10); solid(x - .3, z - .3, x + .3, z + .3, false)
## Hecke als Sichtschutz
func hecke(x0: float, z0: float, x1: float, z1: float, h := 1.6, c := "3d8f57") -> void:
	k.box(Vector3((x0 + x1) / 2, h / 2, (z0 + z1) / 2), Vector3(x1 - x0, h, z1 - z0), Kit.col(c, .1), .2, 2); var lx := x1 - x0 > z1 - z0; var n := maxi(1, roundi(maxf(x1 - x0, z1 - z0) / 1.1))
	for i in n: var t := (i + .5) / n; k.ball(Vector3(lerpf(x0, x1, t) if lx else (x0 + x1) / 2, h, (z0 + z1) / 2 if lx else lerpf(z0, z1, t)), Vector3(.62 if lx else (x1 - x0) * .52, .2, (z1 - z0) * .52 if lx else .62), Kit.col("4fa566" if i % 2 else c, .1), 8)
	solid(x0, z0, x1, z1)
## Heller Fleck am Boden unter einer Lampe
func schein(x: float, z: float, r: float, c := Color(1, .75, .35, .55)) -> void:
	var pm := PlaneMesh.new(); pm.size = Vector2(r, r) * 2; var m := MeshInstance3D.new(); m.mesh = pm; m.position = Vector3(x, .07, z); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/schein.gdshader"); sm.set_shader_parameter("col", c); m.material_override = sm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)

func sign_text(t: String, p: Vector3, s: float, col: Color, par: Node = null, rot := Vector3.ZERO) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = load("res://assets/fonts/titel.woff2"); l.font_size = 96; l.outline_size = 0; l.pixel_size = s / 96.0; l.modulate = col; l.position = p; l.rotation = rot; l.shaded = false; l.double_sided = false
	(par if par else self as Node).add_child(l); signs.append(l); return l

func window(x: float, y: float, z: float, w := 1.0, h := 1.3, side := false, sill := CREAM) -> void:
	var b := Basis(Vector3.UP, PI / 2) if side else Basis.IDENTITY; var p := Vector3(x, y, z)
	k.box(p, Vector3(w + .26, h + .26, .16), Kit.col(sill), .06, 1, b); k.box(p + b * Vector3(0, 0, .05), Vector3(w, h, .12), Kit.col("35607a", .95), .05, 1, b)
	k.box(p + b * Vector3(0, 0, .1), Vector3(.07, h, .1), Kit.col(sill), .02, 1, b); k.box(p + b * Vector3(0, -h / 2 - .1, .12), Vector3(w + .45, .12, .32), Kit.col(sill), .05, 1, b)

func awning(x0: float, x1: float, y: float, z: float, a: String, b := CREAM) -> void:
	var m := roundi((x1 - x0) / .5); var w := (x1 - x0) / m
	for i in m:
		var c := Kit.col(a if i % 2 == 0 else b, .3); var x := x0 + (i + .5) * w
		k.box(Vector3(x, y, z + .55), Vector3(w * .99, .09, 1.35), c, .04, 1, Basis(Vector3.RIGHT, .42)); k.cyl(Vector3(x, y - .5, z + 1.17), w * .49, .2, c, 10, Basis.IDENTITY, .03)

func house(x0: float, z0: float, x1: float, z1: float, h: float, wall: String, roof: String, kind := "walm") -> void:
	var w := x1 - x0; var d := z1 - z0; var m := Vector3((x0 + x1) / 2, h / 2, (z0 + z1) / 2)
	k.box(m, Vector3(w, h, d), Kit.col(wall, .2), .28, 3); k.box(Vector3(m.x, .22, m.z), Vector3(w + .16, .5, d + .16), Kit.col("d9c3a0", .2), .1, 2)
	if kind == "walm":
		k.box(Vector3(m.x, h + .06, m.z), Vector3(w + .7, .28, d + .7), Kit.col(CREAM), .13, 2)
		k.box(Vector3(m.x, h + .95, m.z), Vector3(w + .5, 1.6, d + .5), Kit.col(roof, .3), .22, 3, Basis.IDENTITY, Vector2(.45 if w > d else .12, .12 if w > d else .45))
	elif kind == "flach":
		k.box(Vector3(m.x, h + .12, m.z), Vector3(w + .4, .5, d + .4), Kit.col(roof, .3), .2, 2); k.box(Vector3(m.x, h + .3, m.z), Vector3(w - .5, .2, d - .5), Kit.col("e8dcc4", .1), .05)
	elif kind == "kuppel":
		k.box(Vector3(m.x, h + .06, m.z), Vector3(w + .5, .3, d + .5), Kit.col(CREAM), .13, 2); k.ball(Vector3(m.x, h + .1, m.z), Vector3(w * .42, w * .36, d * .42), Kit.col(roof, .5), 20); k.lathe(Vector3(m.x, h + w * .34, m.z), [[.1, 0], [.12, .5], [.26, .65], [.1, .85], [0, 1.1]], Kit.col(MUST, .7), 10)
	solid(x0, z0, x1, z1)

func palm(x: float, z: float, h := 3.6, a := 0.0) -> void:
	var p := Vector3(x, 0, z); var lean := Vector3(cos(a), 0, sin(a)) * .12
	for i in 6: k.lathe(p + lean * i * i * .16 + Vector3(0, h * i / 6.0, 0), [[.19 - i * .012, 0], [.13 - i * .01, h / 6.0 + .04]], Kit.col("b98a55" if i % 2 else "a87a48", .15), 9)
	var top := p + lean * 5.8 + Vector3(0, h, 0)
	for i in 8:
		var b := Basis(Vector3.UP, TAU * i / 8 + a); var g := Kit.col("3f9a5b" if i % 2 else "57b06a", .3)
		k.box(top + b * Vector3(.5, .16, 0), Vector3(1.05, .09, .42), g, .04, 1, b * Basis(Vector3.FORWARD, -.25)); k.box(top + b * Vector3(1.28, .02, 0), Vector3(.8, .08, .34), g, .04, 1, b * Basis(Vector3.FORWARD, .55)); k.box(top + b * Vector3(1.72, -.36, 0), Vector3(.5, .07, .2), g, .03, 1, b * Basis(Vector3.FORWARD, 1.05))
	for i in 3: k.ball(top + Basis(Vector3.UP, i * 2.1) * Vector3(.2, -.08, 0), Vector3.ONE * .15, Kit.col("7a4d2b", .4), 8)
	k.box(p + Vector3(0, .12, 0), Vector3(1.0, .28, 1.0), Kit.col(CREAM), .12, 2); solid(x - .4, z - .4, x + .4, z + .4, false)

func lamp(x: float, z: float) -> void:
	var p := Vector3(x, 0, z); k.lathe(p, [[.2, 0], [.2, .1], [.09, .25], [.055, .4], [.05, 2.7], [.1, 2.8]], Kit.col(TEAL, .5), 10); k.ball(p + Vector3(0, 3.0, 0), Vector3(.24, .27, .24), Kit.col("fff0c2", .8), 12); k.lathe(p + Vector3(0, 3.2, 0), [[.2, 0], [.05, .14], [0, .2]], Kit.col(TEAL, .5), 10); dark(x - .2, z - .2, x + .2, z + .2)

func tub(x: float, z: float, c: String) -> void:
	k.lathe(Vector3(x, 0, z), [[.24, 0], [.34, .42], [.38, .44], [.38, .54], [.3, .55]], Kit.col(c, .4), 12)
	for i in 5: k.ball(Vector3(x, .72, z) + Basis(Vector3.UP, i * 1.26) * Vector3(.16, .05 * (i % 2), 0), Vector3(.2, .22, .2), Kit.col("4fa566" if i % 2 else "3d8f57", .2), 8)
	for i in 4: k.ball(Vector3(x, .92, z) + Basis(Vector3.UP, i * 1.6 + .4) * Vector3(.18, 0, 0), Vector3.ONE * .08, Kit.col(PINK if i % 2 else MUST, .4), 7)
	solid(x - .3, z - .3, x + .3, z + .3, false)

func bench(x: float, z: float, rot := 0.0) -> void:
	var b := Basis(Vector3.UP, rot); var p := Vector3(x, 0, z)
	for i in 3: k.box(p + b * Vector3(0, .48, -.18 + i * .18), Vector3(1.7, .08, .14), Kit.col(WOOD), .03, 1, b)
	for i in 2: k.box(p + b * Vector3(0, .72 + i * .2, -.32), Vector3(1.7, .14, .07), Kit.col(WOOD), .03, 1, b)
	for s: float in [-.65, .65]: k.box(p + b * Vector3(s, .24, -.03), Vector3(.1, .48, .5), Kit.col(TEAL, .5), .04, 1, b)
	solid(x - .8, z - .3, x + .8, z + .3, false)

# ---------- Bauteile ----------
## Wandstück, das man wegsprengen kann
func panel(x0: float, z0: float, x1: float, z1: float, h: float, wall: String, sink := 0.0, deco := "") -> Dictionary:
	var q := Kit.new(); var w := x1 - x0; var d := z1 - z0; var m := Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); var alongx := w > d
	q.box(Vector3(0, h / 2, 0), Vector3(w, h, d), Kit.col(wall, .22), .07, 2); q.box(Vector3(0, h - .06, 0), Vector3(w + (.0 if alongx else .14), .2, d + (.14 if alongx else .0)), Kit.col(kappe.get(wall, INK), .45), .06, 1)
	if h > 2: q.box(Vector3(0, .25, 0), Vector3(w + (.0 if alongx else .12), .5, d + (.12 if alongx else .0)), Kit.col("e0bf8d", .2), .05)
	var b := Basis.IDENTITY if alongx else Basis(Vector3.UP, PI / 2); var o := (d if alongx else w) / 2
	if deco == "fenster":
		for s: float in [1, -1]:
			q.box(b * Vector3(0, 1.6, s * o), Vector3(1.24, 1.64, .12), Kit.col("fff6e4"), .05, 1, b); q.box(b * Vector3(0, 1.6, s * (o + .04)), Vector3(1.0, 1.4, .1), Kit.col("35607a", .95), .05, 1, b)
			for t in 3: q.box(b * Vector3(-.3 + t * .3, 1.6, s * (o + .1)), Vector3(.05, 1.4, .05), Kit.col(MUST, .7), .02, 1, b)
	elif deco == "saeule": q.lathe(b * Vector3(0, 0, o + .12), [[.42, 0], [.42, .18], [.3, .26], [.27, 2.5], [.38, 2.62], [.42, 2.8], [.42, 3.0], [0, 3.0]], Kit.col("fff6e4", .4), 16)
	elif deco == "riss":
		# Bröckelnde Stelle: hier lohnt sich Dynamit
		for e: Array in [[-.5, 1.9, .7, .36], [.15, 1.6, .6, .34], [-.2, 1.25, .62, .34], [.42, 1.05, .5, .32], [-.45, .85, .5, .3], [.1, 2.2, .5, .3]]: q.box(b * Vector3(e[0], e[1], o + .02), Vector3(e[2], e[3], .08), Kit.col("c8694a", .15), .04, 1, b)
	var nd := q.node(); nd.position = m; (eltern if eltern else self as Node3D).add_child(nd); solid(x0, z0, x1, z1)
	var p := {"node": nd, "a": Vector2(x0, z0), "b": Vector2(x1, z1), "sink": sink, "wall": wall, "h": h}
	panels.append(p); return p

func row(x0: float, z0: float, x1: float, z1: float, parts: int, h: float, wall: String, sink := 0.0, deco: Array = []) -> void:
	for i in parts:
		var a := Vector2(x0, z0); var b := Vector2(x1, z1)
		if x1 - x0 > z1 - z0: a.x = snappedf(lerpf(x0, x1, float(i) / parts), .5); b.x = snappedf(lerpf(x0, x1, float(i + 1) / parts), .5)
		else: a.y = snappedf(lerpf(z0, z1, float(i) / parts), .5); b.y = snappedf(lerpf(z0, z1, float(i + 1) / parts), .5)
		panel(a.x, a.y, b.x, b.y, h, wall, sink, deco[i] if i < deco.size() else "")

func floor_tiles(x0: float, z0: float, x1: float, z1: float, s: float, a: String, b: String) -> void:
	for i in roundi((x1 - x0) / s): for j in roundi((z1 - z0) / s): k.box(Vector3(x0 + (i + .5) * s, .012, z0 + (j + .5) * s), Vector3(s * .985, .03, s * .985), Kit.col(a if (i + j) % 2 else b, .6), .012)

## Etwas Verschlossenes eintragen. dreh = Winkel beim Öffnen, schiebe = Weg beim Öffnen
func tor(id: String, nd: Node3D, a: Vector2, b: Vector2, dreh := 1.9, schiebe := Vector3.ZERO) -> void: tore[id] = {"node": nd, "a": a, "b": b, "dreh": dreh, "schiebe": schiebe}; fill(a, b, 1, 1)
func oeffne(id: String, laut := false) -> void:
	var t: Dictionary = tore[id]; if not t.has("grund"): t.grund = t.node.rotation.y
	g.flags[id] = true; fill(t.a, t.b, 0, 0); var c := Vector3((t.a.x + t.b.x) / 2, 0, (t.a.y + t.b.y) / 2)
	if laut: t.node.visible = false; return
	Sfx.play("auf"); g.puff(c, 3); var tw := create_tween(); tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if t.schiebe != Vector3.ZERO: tw.tween_property(t.node, "position", t.node.position + t.schiebe, .6)
	else: tw.tween_property(t.node, "rotation:y", float(t.grund) + float(t.dreh), .5)
## Offene Tür wieder zusperren
func schliesse(id: String) -> void:
	var t: Dictionary = tore[id]; g.flags.erase(id); fill(t.a, t.b, 1, 1); t.node.visible = true; Sfx.play("deckel", 0, 1.3); var tw := create_tween(); tw.tween_property(t.node, "rotation:y", float(t.get("grund", 0.0)), .22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
## Fertige Tür mit Schloss, von beiden Seiten zu knacken
func tuer(id: String, a: Vector2, b: Vector2, farbe: String, text := "Schloss knacken", zeit := 2.2, sturz := "", h := 2.5) -> void:
	var lx := b.x - a.x > b.y - a.y; var l := b.x - a.x if lx else b.y - a.y; var c := Vector3((a.x + b.x) / 2, 0, (a.y + b.y) / 2); var bs := Basis.IDENTITY if lx else Basis(Vector3.UP, -PI / 2)
	var q := Kit.new(); q.box(Vector3(l / 2, h / 2, 0), Vector3(l - .04, h, .22), Kit.col(farbe, .5), .08, 2); q.box(Vector3(l / 2, h * .68, 0), Vector3(l * .54, h * .28, .3), Kit.col("35607a", .9), .04)
	for s: float in [-1, 1]: q.ball(Vector3(l - .25, h * .44, s * .16), Vector3.ONE * .09, Kit.col(MUST, .9), 10)
	var nd := q.node(); nd.basis = bs; nd.position = Vector3(a.x, 0, c.z) if lx else Vector3(c.x, 0, a.y); add_child(nd); tor(id, nd, a, b)
	if sturz != "": k.box(c + Vector3(0, h + .28, 0), Vector3(l + .1, .5, .5) if lx else Vector3(.5, .5, l + .1), Kit.col(sturz, .2), .07)
	var o := Vector3(0, 0, .85) if lx else Vector3(.85, 0, 0)
	dinge.append({"id": id, "at": c + Vector3(0, 1.4, 0), "stand": c - o, "stand2": c + o, "r": 11.0, "far": .7, "time": zeit, "label": text, "icon": "dietrich", "tat": oeffne.bind(id)})


func _process(dt: float) -> void:
	if boat: boat.position.y = sin(Time.get_ticks_msec() * .0011) * .06; boat.rotation.z = sin(Time.get_ticks_msec() * .0009) * .04
	var o := move_toward(open, 1.0 if want_open else 0.0, dt / .9)
	if o == open or not lid: return
	open = o; var e := ease(o, -2.2); lid.visible = o < .97; lid.position = mitte + Vector3(0, wh, 0) + Vector3(-5 * e, 9 * e, -9 * e); lid.rotation = Vector3(-.9 * e, 0, .35 * e); lid.scale = Vector3.ONE * (1 - .55 * e)
	for p: Dictionary in panels: if p.sink > 0 and is_instance_valid(p.node): p.node.position.y = -p.sink * smoothstep(.15, .95, o)

## Alles Sprengbare im Umkreis. Liefert die Stücke, damit sie davonfliegen können
func blast(p: Vector3, r: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in panels.duplicate():
		var c := Vector2(clampf(p.x, e.a.x, e.b.x), clampf(p.z, e.a.y, e.b.y))
		if c.distance_to(Vector2(p.x, p.z)) < r: remove(e); out.append(e)
	return out
func remove(e: Dictionary) -> void: panels.erase(e); fill(e.a, e.b, 0, 0); (e.node as Node3D).queue_free()

## Selbst gesetzte Wand: sucht die schmalere Richtung und füllt die Lücke bis zu den Mauern
func fit(p: Vector3) -> Dictionary:
	var q := cell(p); if not inside(q) or walk[q.y * W + q.x] == 1: return {}
	var best := {}
	for ax: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var a := 0; var b := 0; var ea := false; var eb := false
		while a < 9 and not ea:
			if blocked(at(q - ax * (a + 1))): ea = true
			else: a += 1
		while b < 9 and not eb:
			if blocked(at(q + ax * (b + 1))): eb = true
			else: b += 1
		var l := a + b + 1; var shut := ea and eb and l <= 9
		if not shut: a = mini(a, 2); b = mini(b, 2); l = a + b + 1
		if best.is_empty() or (shut and not best.shut) or (shut == best.shut and l < best.l): best = {"shut": shut, "l": l, "a": Vector2(q - ax * a) * C + Vector2(0, OZ), "b": Vector2(q + ax * b + Vector2i.ONE) * C + Vector2(0, OZ), "x": ax.x == 1}
	return best
