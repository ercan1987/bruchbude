class_name OrtFabrik
extends City
## Keksfabrik: Fließbänder schieben alles mit, auch dich. Goldkekse fahren im Kreis, Stempel drücken platt, was darunter steht
const WAND := "eab98c"
const INNEN := "b9794f"
const RING := Rect2(13, 4.5, 18, 8)           # Außenkante des Rundbands, 1,5 breit
const RAUS := Rect2(3.5, 13, 20.5, 1.5)       # Band nach draußen
var tempo := 1.9
var halt := 0.0                   # Not-Aus: so lange steht alles
var lauf := 0.0
var baender: Array[ShaderMaterial] = []
var stempel: Array[Dictionary] = []
var kekse := MultiMeshInstance3D.new()
var _t := 0.0

func _init() -> void:
	haus = Rect2(8, 2, 28, 16); mitte = Vector3(22, 0, 10); pfeil = Vector3(29.75, 3.2, 18); auftakt = "Goldkekse vom Band schnappen. Achtung, Stempel!"; forbid = [Rect2(8.5, 2.5, 27, 15)]
	start = Vector3(4.6, 0, 20.2); auto = Vector3(5, 0, 22); werkzeug = {"dyn": 1, "seife": 2, "ente": 3}; kappe = {WAND: "8a4a2c", INNEN: "6e3b25"}
	sonne = Color("ffe6bd"); himmel = Color("5a4a3a"); stern2 = "Alle Goldkekse und das Rezept"
	tipps = ["Mit dem Not-Aus stehen die Bänder still.", "Das Band links fährt dich direkt nach draußen.", "Lock die Wachen mit der Ente unter einen Stempel."]
	runden = [[Vector3(31, 0, 15.8), Vector3(11, 0, 15.8), Vector3(10.6, 0, 9), Vector3(11, 0, 15.8)], [Vector3(12, 0, 3.4), Vector3(32.6, 0, 3.5), Vector3(33, 0, 13.6), Vector3(32.6, 0, 3.5)]]
	wache = {"coat": "f7f3ea", "belt": "dc4a3a", "hat": "helm", "hatc": "f0aa28", "bart": "5a3a28", "fat": 1.25, "nose": 1.3}
	beute = [["rezept", 22, 8.2, 12000], ["sack", 34.4, 9.0, 2000], ["sack", 34.6, 10.2, 2000]]; for i in 7: beute.append(["keks", 14 + i, 5.2, 2500])
	linsen = [{"at": Vector3(35.0, 2.2, 13.0), "look": -2.2, "swing": .6, "reach": 6.0}]

func _bau() -> void:
	platte("meer", "d3cfc6", "a39a8a")
	k.box(Vector3(22, .002, 8), Vector3(43.6, .02, 21), Kit.col("b9b8b2", .15), .02); for i in 5: k.box(Vector3(39.4, .01, 4.4 + i * 2.8), Vector3(4, .015, .14), Kit.col(CREAM, .2), .005)
	house(.6, -3.6, 9, -.2, 4.4, "d9825f", "8a4a2c"); house(10, -3.6, 18, -.2, 3.4, "c9b7a0", INK, "flach"); house(19, -3.6, 27, -.2, 4.2, "d9825f", "8a4a2c"); house(28, -3.6, 35, -.2, 3.6, "b8c4c9", TEAL, "flach"); house(36, -3.6, 43.4, -.2, 4.6, "e3a06f", "8a4a2c")
	for x: float in [2.6, 5, 7.2, 12, 14, 16, 21, 23, 25, 30, 33, 38, 41]: window(x, 2.2, -.16, 1, 1)
	for x: float in [4.4, 24.8, 38]: lamp(x, 20.55)
	for x: float in [12.4, 43]: palm(x, 28.7, 3.6, x)
	for x: float in [22, 36]: bench(x, 28.9, PI)
	# Hof: Silos, Mehlsäcke, Lieferwagen
	for z: float in [4, 7.6]: k.lathe(Vector3(40, 0, z), [[1.4, 0], [1.4, 3.6], [1.3, 3.8], [.3, 4.6], [0, 4.7]], Kit.col("dfe5e8", .7), 18); k.lathe(Vector3(40, 1.6, z), [[1.43, 0], [1.45, .1], [1.43, .7]], Kit.col(RED if z < 5 else MUST, .5), 18); solid(38.7, z - 1.3, 41.3, z + 1.3)
	for e: Array in [[38.4, 14], [39.2, 14.2], [38.8, 13.4], [38.8, 14]]: k.box(Vector3(e[0], .28 + (.45 if e[1] == 14 and e[0] == 38.8 else 0.0), e[1]), Vector3(.95, .5, .7), Kit.col(CREAM, .1), .2, 3)
	solid(38, 13, 39.8, 14.6, false); k.box(Vector3(2, .5, 6), Vector3(1.6, 1.0, 1.6), Kit.col(WOOD), .08); k.box(Vector3(1.8, 1.4, 6.1), Vector3(1.1, .8, 1.1), Kit.col(WOOD), .08, 1, Basis(Vector3.UP, .3)); solid(1.2, 5.2, 2.8, 6.8); baum(2, 10, .9); baum(41.6, 17, .9)
	_halle(); _baender(); _tueren()
	for e: Array in [[17.6, 5.25, 0.0], [26.4, 5.25, 1.3], [18.6, 11.75, .6], [25.4, 11.75, 1.9]]: _stempel(e[0], e[1], e[2])

func ziel() -> String:
	if not verboten(g.me.position): return "Brich in die Keksfabrik ein"
	return "Schnapp dir Goldkekse vom Band" if g.flags.has("rezept") else "Klau Omas Geheimrezept und Goldkekse"
func hinweis() -> String: return "Not-Aus: noch %d s" % ceili(halt) if halt > 0 else ""

func _halle() -> void:
	floor_tiles(8.5, 2.5, 35.5, 17.5, 1.5, "f0e2cb", "e6d3b4")
	row(8, 2, 12, 2.5, 1, wh, WAND); row(13.5, 2, 36, 2.5, 6, wh, WAND, 0, ["fenster", "", "fenster", "", "fenster", ""]); row(8, 2.5, 8.5, 13, 3, wh, WAND, 0, ["fenster", "", "fenster"]); row(8, 14.5, 8.5, 17.5, 1, wh, WAND)
	row(8, 17.5, 29, 18, 7, wh, WAND, 1.95, ["fenster", "", "fenster", "", "fenster", "", "fenster"]); row(30.5, 17.5, 36, 18, 2, wh, WAND, 1.95, ["", "fenster"]); row(35.5, 2.5, 36, 17.5, 5, wh, WAND, 1.95, ["", "fenster", "riss", "", "fenster"])
	k.box(Vector3(8.25, 2.55, 13.75), Vector3(.55, .9, 1.6), Kit.col(WAND, .2), .06); for i in 5: k.box(Vector3(8.1, 1.75, 13.17 + i * .29), Vector3(.05, .75, .25), Kit.col(RED if i % 2 else CREAM, .5), .02)
	# Rezeptkammer auf der Insel
	row(20, 6.5, 24, 7, 1, 1.15, INNEN); row(20, 7, 20.5, 9.5, 1, 1.15, INNEN); row(23.5, 7, 24, 9.5, 1, 1.15, INNEN); row(20, 9.5, 21.25, 10, 1, 1.15, INNEN); row(22.75, 9.5, 24, 10, 1, 1.15, INNEN)
	fill(Vector2(21.0, 9.5), Vector2(21.5, 10), 1, 1); fill(Vector2(22.5, 9.5), Vector2(23, 10), 1, 1)
	k.cyl(Vector3(22, .02, 8.2), .6, .1, Kit.col(MUST, .7), 20); k.box(Vector3(22, .02, 8.2), Vector3(2.6, .03, 2.2), Kit.col(RED, .1), .01)
	# Öfen und Teigkessel
	for x: float in [16.6, 26.2]: k.box(Vector3(x + .6, .9, 8.4), Vector3(2.2, 1.8, 2.2), Kit.col("b9c4d0", .7), .2, 3); k.box(Vector3(x + .6, .8, 9.5), Vector3(1.4, .8, .1), Kit.col("ff9a3c", 1.0), .06, 2); k.box(Vector3(x + .6, 1.5, 9.52), Vector3(1.5, .16, .16), Kit.col(INK, .5), .05); k.cyl(Vector3(x + .6, 1.8, 8.0), .3, .8, Kit.col("8796a8", .7), 12); solid(x - .5, 7.3, x + 1.7, 9.5)
	for x: float in [15.4, 28.4]: k.lathe(Vector3(x, 0, 9.0 if x < 20 else 7.6), [[.3, 0], [.55, .15], [.6, .7], [.55, .72], [.5, .5], [0, .55]], Kit.col("b9c4d0", .85), 14); k.lathe(Vector3(x, .5, 9.0 if x < 20 else 7.6), [[.5, 0], [.2, .16], [0, .12]], Kit.col("e8c48a", .5), 12)
	# Regale im Norden, Kekskisten im Süden
	for i in 4: k.box(Vector3(18 + i * 3.4, .5, 16.9), Vector3(1.4, 1.0, .9), Kit.col([PINK, MINT, SKY, MUST][i], .3), .08, 2); k.lathe(Vector3(18 + i * 3.4, 1.0, 16.9), [[0, 0], [.34, 0], [.34, .1], [0, .16]], Kit.col("c98a4a", .4), 12); solid(17.3 + i * 3.4, 16.4, 18.7 + i * 3.4, 17.5, false)
	# Büro mit Lohnkasse
	row(33, 7.5, 35.5, 8, 1, 1.15, INNEN); row(33, 11, 35.5, 11.5, 1, 1.15, INNEN); k.box(Vector3(35, .45, 9.6 - .1), Vector3(.7, .9, 1.4), Kit.col(WOOD, .4), .08, 2); solid(34.9, 8.8, 35.5, 10.2, false)
	# Dach: Sägezahn, Schornsteine und Riesenkeks
	lid = Node3D.new(); add_child(lid); lid.position = mitte + Vector3(0, wh, 0); var q := Kit.new(); q.box(Vector3(0, .14, 0), Vector3(28.8, .36, 16.8), Kit.col("8a4a2c", .3), .14, 3)
	for i in 5: q.box(Vector3(-11 + i * 5.5, .95, 0), Vector3(5.2, 1.4, 15.8), Kit.col("d9825f" if i % 2 else "e3a06f", .3), .14, 2, Basis.IDENTITY, Vector2(.3, .96)); q.box(Vector3(-10 + i * 5.5, 1.02, 0), Vector3(.12, .9, 13), Kit.col("7cc4cf", .95), .04, 1, Basis(Vector3.BACK, -PI / 2 + 1.96 - PI / 2 + PI / 2))
	for x: float in [-10.5, -7.5]: q.lathe(Vector3(x, .8, -5), [[.8, 0], [.62, 3.4], [.75, 3.5], [.75, 3.8], [.5, 3.8], [.5, 3.4]], Kit.col("c8694a", .2), 16); q.lathe(Vector3(x, 3.2, -5), [[.7, 0], [.71, .05], [.68, .5]], Kit.col(CREAM, .3), 16)
	var kc := Kit.col("d99a55", .4); q.cyl(Vector3(0, 3.6, 5.6), 2.1, .5, kc, 30, Basis(Vector3.RIGHT, PI / 2), .2); for i in 11: q.ball(Vector3(cos(i * 2.4) * .55 * sqrt(i + .3), 3.6 + sin(i * 2.4) * .55 * sqrt(i + .3), 6.1), Vector3(.22, .22, .1), Kit.col("6e3b25", .6), 8)
	q.box(Vector3(0, .95, 7.9), Vector3(11, 1.2, .5), Kit.col(RED, .5), .2, 3); lid.add_child(q.node()); sign_text("KEKSFABRIK KRÜMEL", Vector3(0, .92, 8.17), .84, Color(CREAM), lid)

func _band(r: Rect2, dir: Vector2) -> void:
	var lx := absf(dir.x) > 0; var pm := PlaneMesh.new(); var l := r.size.x if lx else r.size.y; var b := r.size.y if lx else r.size.x; pm.size = Vector2(l, b); var m := MeshInstance3D.new(); m.mesh = pm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c := r.get_center(); m.position = Vector3(c.x, .06, c.y); m.rotation.y = 0.0 if dir.x > 0 else PI if dir.x < 0 else -PI / 2 if dir.y > 0 else PI / 2
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/band.gdshader"); sm.set_shader_parameter("len", l); m.material_override = sm; add_child(m); baender.append(sm)

func _baender() -> void:
	var x0 := RING.position.x; var z0 := RING.position.y; var x1 := RING.end.x; var z1 := RING.end.y
	_band(Rect2(x0, z0, x1 - x0 - 1.5, 1.5), Vector2(1, 0)); _band(Rect2(x1 - 1.5, z0, 1.5, z1 - z0 - 1.5), Vector2(0, 1)); _band(Rect2(x0 + 1.5, z1 - 1.5, x1 - x0 - 1.5, 1.5), Vector2(-1, 0)); _band(Rect2(x0, z0 + 1.5, 1.5, z1 - z0 - 1.5), Vector2(0, -1)); _band(RAUS, Vector2(-1, 0))
	# Rollen am Ende des Bandes nach draußen
	k.box(Vector3(3.3, .05, 13.75), Vector3(.5, .1, 1.7), Kit.col(MUST, .5), .04); k.box(Vector3(24.2, .05, 13.75), Vector3(.5, .1, 1.7), Kit.col(MUST, .5), .04)
	# Gewöhnliche Kekse fahren als Schmuck mit
	var q := Kit.new(); q.lathe(Vector3.ZERO, [[0, 0], [.22, 0], [.26, .04], [.26, .09], [0, .15]], Kit.col("d99a55", .3), 9); for i in 4: q.ball(Vector3(cos(i * 2.4) * .13, .12, sin(i * 2.4) * .13), Vector3(.04, .03, .04), Kit.col("6e3b25", .5), 5)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q.mesh(); mm.instance_count = 44; kekse.multimesh = mm; kekse.material_override = Kit.material(); kekse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(kekse)

## Punkt auf der Mittellinie des Rundbands, s in Metern
func rund(s: float) -> Vector3:
	var a := RING.grow(-.75); var w := a.size.x; var h := a.size.y; s = fposmod(s, 2 * (w + h))
	if s < w: return Vector3(a.position.x + s, 0, a.position.y)
	s -= w; if s < h: return Vector3(a.end.x, 0, a.position.y + s)
	s -= h; if s < w: return Vector3(a.end.x - s, 0, a.end.y)
	return Vector3(a.position.x, 0, a.end.y - (s - w))
func schub(p: Vector3) -> Vector3:
	if halt > 0: return Vector3.ZERO
	var q := Vector2(p.x, p.z)
	if RAUS.has_point(q): return Vector3(-3.0, 0, 0)
	if not RING.has_point(q) or RING.grow(-1.5).has_point(q): return Vector3.ZERO
	if q.y < RING.position.y + 1.5 and q.x < RING.end.x - 1.5: return Vector3(tempo, 0, 0)
	if q.x >= RING.end.x - 1.5 and q.y < RING.end.y - 1.5: return Vector3(0, 0, tempo)
	if q.y >= RING.end.y - 1.5 and q.x >= RING.position.x + 1.5: return Vector3(-tempo, 0, 0)
	return Vector3(0, 0, -tempo)

func _stempel(x: float, z: float, takt: float) -> void:
	for s: float in [-1, 1]: k.box(Vector3(x, 1.2, z + s * .9), Vector3(.24, 2.4, .2), Kit.col(MUST, .5), .06, 2); solid(x - .2, z + s * .9 - .1, x + .2, z + s * .9 + .1, false)
	k.box(Vector3(x, 2.45, z), Vector3(.7, .4, 2.1), Kit.col(MUST, .5), .12, 2); k.box(Vector3(x, .065, z), Vector3(1.4, .02, 1.42), Kit.col(RED, .3), .005)
	var q := Kit.new(); q.cyl(Vector3(0, .3, 0), .12, 1.6, Kit.col("b9c4d0", .9), 10); q.cyl(Vector3.ZERO, .62, .34, Kit.col(RED, .6), 20); q.cyl(Vector3(0, -.03, 0), .5, .06, Kit.col(CREAM, .5), 20); var n := q.node(); n.position = Vector3(x, 1.6, z); add_child(n); stempel.append({"at": Vector3(x, 0, z), "node": n, "takt": takt, "unten": false})

func _tueren() -> void:
	tuer("tuer", Vector2(12, 2), Vector2(13.5, 2.5), RED, "Schloss knacken", 2.2, WAND); tuer("tuer2", Vector2(29, 17.5), Vector2(30.5, 18), RED, "Schloss knacken", 2.2)
	tuer("kammer", Vector2(21.5, 9.5), Vector2(22.5, 10), PLUM, "Rezeptkammer knacken", 3.2, "", 1.1); dinge[-1].icon = "tresor"; dinge[-1].stand2 = Vector3(22, 0, 9); dinge[-1].stand = Vector3(22, 0, 10.5); dinge[-1].r = 7.0
	k.box(Vector3(34, 1.0, 8.05), Vector3(.7, .7, .2), Kit.col(MUST, .6), .08, 2); k.cyl(Vector3(34, 1.0, 8.12), .24, .16, Kit.col(RED, .9), 16, Basis(Vector3.RIGHT, PI / 2))
	dinge.append({"id": "notaus", "at": Vector3(34, 1.6, 8.1), "stand": Vector3(34, 0, 8.7), "r": 8.0, "far": .6, "time": .6, "label": "Not-Aus drücken", "icon": "hand", "immer": true, "wenn": func() -> bool: return halt <= 0, "tat": func() -> void: halt = 18; Sfx.play("plopp", 3, .6); g.hud.say("Alles steht. 18 Sekunden Ruhe!")})

func _platt(p: Vector3) -> void:
	var um := func(q: Vector3) -> bool: return absf(q.x - p.x) < .72 and absf(q.z - p.z) < .78
	if um.call(g.me.position) and g.fig.platt <= 0: g.fig.platt = 1.9; g.knocked = 1.7; g.way.clear(); g.job = {}; g._drop(); g.puff(p, 5); g.shake = .5; g.hud.say("Plattgedrückt!")
	for x in g.guards: if um.call(x.position) and x.fig.platt <= 0: x.fig.platt = 4.5; x.stun(5.5); g.puff(p, 5); g.hud.say("Eine Wache in Keksform!")

func tick(dt: float) -> void:
	halt = maxf(0, halt - dt)
	for l in g.loot: if l.kind == "rezept" and l.has("mine"): g.flags["rezept"] = true
	if halt > 0: return
	lauf += dt * tempo; _t += dt
	for e in stempel:
		var f := fmod(_t + float(e.takt), 3.2); var y := 1.6
		if f < .1: y = lerpf(1.6, .2, f / .1)
		elif f < .45: y = .2
		elif f < 1.3: y = lerpf(.2, 1.6, smoothstep(.45, 1.3, f))
		elif f > 2.6: y = 1.6 + sin(f * 60) * .05
		e.node.position.y = y
		if f < .3 and not e.unten:
			e.unten = true; _platt(e.at); if e.at.distance_to(g.me.position) < 9: Sfx.play("stampf", 2 - e.at.distance_to(g.me.position) * .9)
		elif f > .5: e.unten = false

func _process(dt: float) -> void:
	super(dt)
	if g.state != "spiel" and halt <= 0: lauf += minf(dt, .05) * tempo
	for i in baender.size(): baender[i].set_shader_parameter("lauf", lauf if i < 4 else lauf / tempo * 3.0)
	var mm := kekse.multimesh
	for i in 44:
		var p := rund(i * 47.0 / 44 * .98 + lauf) if i < 34 else Vector3(23.6 - fposmod((i - 34) * 2.0 + lauf / tempo * 3.0, 20), 0, 13.75)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.7), p + Vector3(sin(i * 5.0) * .3, .07, cos(i * 3.0) * .3)))
	var n := 0
	for l in g.loot:
		if l.kind != "keks": continue
		n += 1; if l.has("mine") or l.has("lose") or not is_instance_valid(l.node): continue
		l.at = rund(n * 6.6 + lauf); l.node.position = l.at + Vector3(0, .07, 0); l.node.rotation.y = lauf; l["fest"] = true
