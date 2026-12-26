class_name OrtMuseum
extends City
## Museum: Die Halle darf jeder betreten, die Säle dahinter nicht. Laser blinken an den Durchgängen und wandern um die Goldene Nase
const WAND := "f0cfc6"
const INNEN := "c98a94"
const PAUSE := 25.0
var laser: Array[Dictionary] = [] # {a, b, node, an, takt, ...}
var strom := 0.0                  # so lange sind alle Laser aus
var _t := 0.0

func _init() -> void:
	haus = Rect2(10, 3, 24, 15); mitte = Vector3(22, 0, 10.5); pfeil = Vector3(22, 5, 17); forbid = [Rect2(10.5, 3.5, 23, 8.2)]
	auftakt = "Durch die Halle darfst du spazieren. Dahinter nicht."; start = Vector3(6.8, 0, 20.2); auto = Vector3(8, 0, 22); werkzeug = {"dyn": 1, "seife": 2, "ente": 3}; kappe = {WAND: "b0506e", INNEN: PLUM}
	stern2 = "Alle Schätze mitgenommen"; tipps = ["Im Büro kannst du den Strom für die Laser abstellen.", "Durch die Halle darfst du einfach spazieren.", "Die Nase ist schwer. Nimm sie zuletzt."]
	runden = [[Vector3(13, 0, 14.6), Vector3(31, 0, 13.4), Vector3(22, 0, 16.6)], [Vector3(30.5, 0, 13.4), Vector3(30.5, 0, 8.5), Vector3(30.5, 0, 13.4), Vector3(13.8, 0, 13.4), Vector3(13.8, 0, 8), Vector3(13.8, 0, 13.4)]]
	wache = {"coat": "54616e", "belt": "2a2a35", "hat": "kappe", "hatc": "b0506e", "bart": "d9d3c8", "fat": 1.05, "nose": 1.5}
	beute = [["nase", 22, 7.4, 20000], ["krone", 19.2, 5.0, 5000], ["vase", 25.2, 10.2, 3000], ["helm", 12, 5.0, 3000], ["helm", 15.6, 5.0, 3000], ["bild", 11.7, 9.6, 4000], ["bild", 16.0, 10.4, 4000], ["sack", 32.4, 10.2, 2000]]
	linsen = [{"at": Vector3(11.2, 2.2, 11.0), "look": 2.3, "swing": .6, "reach": 6.0}]

func _bau() -> void:
	platte("park", "dcd6c6", "b9b094", "93c572")
	k.box(Vector3(22, .002, 7), Vector3(43.6, .02, 21), Kit.col("a3cf80", .1), .02); k.box(Vector3(22, .006, 1.4), Vector3(43, .02, 2.2), Kit.col("e6dcc2", .15), .02)
	for x: float in [7.6, 36.2]: k.box(Vector3(x, .006, 9.6), Vector3(2.4, .02, 18.2), Kit.col("e6dcc2", .15), .02)
	# Häuser hinten, Bäume im Park
	house(1, -3.6, 8, -.2, 4.4, SKY, "4d7ea0"); house(9, -3.6, 15.6, -.2, 3.8, "f5d58a", "b8503c"); house(16.6, -3.6, 21, -.2, 5, PINK, RED, "kuppel"); house(22, -3.6, 29, -.2, 3.6, MINT, CREAM, "flach"); house(30, -3.6, 36, -.2, 4.6, "f0b48a", "a84b3b"); house(37, -3.6, 43, -.2, 4, "b9a2d0", "7a4a72")
	for x: float in [2.8, 6, 11, 14, 24, 27, 31.6, 34.6, 38.6, 41.4]: window(x, 2.3, -.16, .8, 1.1)
	for e: Vector3 in [Vector3(2.4, 4, 1.1), Vector3(4.6, 8, .9), Vector3(1.8, 12, 1.2), Vector3(4.4, 16.4, 1), Vector3(39.6, 4.4, 1.1), Vector3(42, 8.6, 1), Vector3(39.4, 12, .9), Vector3(42.2, 16, 1.2)]: baum(e.x, e.y, e.z)
	for x: float in [5, 24.8, 38]: lamp(x, 20.55)
	for x: float in [11.4, 13.4, 30.6, 32.6]: zypresse(x, 18.75, 2.3)
	bench(3.2, 14.2, PI / 2); bench(40.6, 14, -PI / 2); for x: float in [8.5, 22, 36]: bench(x, 28.9, PI)
	_brunnen(39.8, 8.4); _innen(); _aussen(); _schaltkasten()
	tuer("tuer", Vector2(29.5, 3), Vector2(31, 3.5), "b0506e", "Schloss knacken", 2.2, WAND)
	# Laser: drei Durchgänge im Takt, zwei wandern durch den Saal der Nase
	_laser(Vector3(20, 0, 11.75), Vector3(24, 0, 11.75), 0.0); _laser(Vector3(17.25, 0, 6), Vector3(17.25, 0, 8.5), 1.3); _laser(Vector3(26.75, 0, 6), Vector3(26.75, 0, 8.5), 2.6)
	_laser(Vector3(22, 0, 3.6), Vector3(22, 0, 7.3), 0.0, 1.0); _laser(Vector3(22, 0, 7.6), Vector3(22, 0, 11.3), 0.0, -1.0)

func ziel() -> String:
	if g.flags.has("nase"): return "Weg mit dem Ding!"
	return "Hol die Goldene Nase" if verboten(g.me.position) else "Klau die Goldene Nase aus dem Museum"
func hinweis() -> String: return "Laser aus: noch %d s" % ceili(strom) if strom > 0 and not g.alarm else ""

func _brunnen(x: float, z: float) -> void:
	k.lathe(Vector3(x, 0, z), [[1.5, 0], [1.6, .1], [1.6, .5], [1.35, .55], [1.3, .3], [0, .3]], Kit.col(CREAM, .4), 20); k.lathe(Vector3(x, .3, z), [[1.32, 0], [0, .06]], Kit.col("5cc3d6", .95), 20); k.lathe(Vector3(x, .3, z), [[.25, 0], [.16, .3], [.14, .9], [.7, 1.1], [.72, 1.2], [0, 1.15]], Kit.col(CREAM, .4), 16); k.ball(Vector3(x, 1.6, z), Vector3(.2, .3, .2), Kit.col("8fdcea", .95), 10); solid(x - 1.5, z - 1.5, x + 1.5, z + 1.5, false)

func _aussen() -> void:
	row(10, 3, 29.5, 3.5, 6, wh, WAND); row(31, 3, 34, 3.5, 1, wh, WAND); row(10, 3.5, 10.5, 17.5, 5, wh, WAND, 0, ["fenster", "", "fenster", "", "fenster"])
	row(10, 17.5, 20.5, 18, 5, wh, WAND, 1.95, ["fenster", "saeule", "fenster", "saeule", "saeule"]); row(23.5, 17.5, 34, 18, 5, wh, WAND, 1.95, ["saeule", "saeule", "fenster", "saeule", "fenster"])
	row(33.5, 3.5, 34, 17.5, 5, wh, WAND, 1.95, ["", "riss", "", "fenster", "fenster"])
	row(10.5, 11.5, 12.5, 12, 1, 1.15, INNEN); row(15, 11.5, 20, 12, 2, 1.15, INNEN); row(24, 11.5, 29.5, 12, 2, 1.15, INNEN); row(31.5, 11.5, 33.5, 12, 1, 1.15, INNEN)
	for x: float in [17, 26.5]: row(x, 3.5, x + .5, 6, 1, 1.15, INNEN); row(x, 8.5, x + .5, 11.5, 1, 1.15, INNEN)
	# Dach mit Giebel und Riesennase
	lid = Node3D.new(); add_child(lid); lid.position = mitte + Vector3(0, wh, 0); var q := Kit.new()
	q.box(Vector3(0, .14, 0), Vector3(24.8, .36, 15.8), Kit.col("fff6e4", .3), .14, 3); q.box(Vector3(0, .5, -.4), Vector3(23.6, .5, 14.2), Kit.col(WAND, .2), .14, 2); q.box(Vector3(0, .74, -.4), Vector3(22.4, .1, 13), Kit.col("e3beb6", .1), .04)
	q.box(Vector3(0, 1.35, 7.0), Vector3(12, 2.2, 1.4), Kit.col("fff6e4", .3), .12, 2, Basis.IDENTITY, Vector2(.1, 1)); q.box(Vector3(0, .72, 7.95), Vector3(7.6, 1.1, .36), Kit.col("b0506e", .5), .16, 2)
	for s: float in [-1, 1]: q.ball(Vector3(s * 8, .7, -1.5), Vector3(1.9, 1.3, 1.9), Kit.col("7cc4cf", .95), 18); q.cyl(Vector3(s * 8, .7, -1.5), 2.05, .2, Kit.col(CREAM, .3), 20)
	q.cyl(Vector3(0, .75, 1.6), 2.3, .5, Kit.col("b0506e", .5), 24); nase(q, Vector3(0, 1.2, 1.6), 2.5)
	lid.add_child(q.node()); sign_text("MUSEUM", Vector3(0, .69, 8.15), .9, Color(CREAM), lid)

func _innen() -> void:
	floor_tiles(10.5, 12, 33.5, 17.5, 1.1, "f6efe0", "e4b9bd"); floor_tiles(10.5, 3.5, 17, 11.5, 1, "7a9a86", "6b8b78"); floor_tiles(17.5, 3.5, 26.5, 11.5, 1, "5b3a63", "68466f"); floor_tiles(27, 3.5, 33.5, 11.5, 1, "d9b98b", "caa673")
	k.box(Vector3(22, .03, 14.8), Vector3(3, .05, 5.2), Kit.col("b0506e", .1), .02)
	# Saal der Nase: Podest mit Stufe, Vorhänge
	k.cyl(Vector3(22, .02, 7.4), 1.15, .1, Kit.col(CREAM, .5), 24); k.cyl(Vector3(22, .1, 7.4), .8, .08, Kit.col(MUST, .7), 24)
	for x: float in [18.4, 20.8, 23.2, 25.6]: k.box(Vector3(x, 1.4, 3.62), Vector3(1.4, 2.5, .22), Kit.col("b0506e", .2), .1, 2); k.box(Vector3(x, 2.6, 3.7), Vector3(1.7, .22, .3), Kit.col(MUST, .7), .08, 1)
	for e: Vector2 in [Vector2(19.2, 5), Vector2(25.2, 10.2)]: k.cyl(Vector3(e.x, .01, e.y), .5, .09, Kit.col(CREAM, .5), 18)
	# Rittersaal
	for x: float in [12, 13.8, 15.6]: k.cyl(Vector3(x, .01, 5.0 if x != 13.8 else 4.4), .5, .09, Kit.col(CREAM, .5), 18)
	_ritter(13.8, 4.3); _ritter(16.4, 6.0 - 1.4)
	for z: float in [6.4, 9.6]: k.box(Vector3(10.62, 1.7, z), Vector3(.12, 1.0, 1.3), Kit.col(MUST, .8), .04); k.box(Vector3(10.68, 1.7, z), Vector3(.1, .78, 1.08), Kit.col(TEAL if z < 8 else RED, .3), .02)
	# Büro
	k.box(Vector3(32.4, .45, 5.6), Vector3(1.0, .9, 1.8), Kit.col(WOOD, .4), .1, 2); k.box(Vector3(32.3, 1.02, 5.6), Vector3(.1, .4, .7), Kit.col(INK, .6), .04); solid(31.9, 4.7, 33, 6.5, false); for i in 2: k.box(Vector3(27.5, .75, 9.3 + i * .85), Vector3(.6, 1.5, .8), Kit.col([MINT, SKY][i], .4), .06)
	solid(27, 8.9, 27.9, 10.6, false)
	# Halle: Dinosaurier, Bänke, Kasse
	_dino(Vector3(28.6, 0, 15)); bench(13.4, 16.6, PI); bench(17.6, 16.6, PI); tub(11.2, 12.7, "b0506e"); tub(32.8, 16.8, "b0506e")
	k.box(Vector3(18.6, .5, 13.4), Vector3(1.6, 1.0, .8), Kit.col(WOOD, .4), .1, 2); k.box(Vector3(18.6, 1.04, 13.4), Vector3(1.8, .1, 1.0), Kit.col("b0506e", .7), .05, 2); solid(17.8, 13, 19.4, 14, false)

func _ritter(x: float, z: float) -> void:
	var m := Kit.col("b9c4d0", .92); var p := Vector3(x, .08, z); k.lathe(p, [[.16, 0], [.3, .3], [.36, .8], [.26, 1.1], [0, 1.15]], m, 12); k.lathe(p + Vector3(0, 1.1, 0), [[.24, 0], [.27, .3], [.12, .5], [0, .52]], m, 12); k.box(p + Vector3(0, 1.36, .22), Vector3(.32, .06, .12), Kit.col(INK, .5), .02); k.ball(p + Vector3(0, 1.75, -.04), Vector3(.07, .2, .2), Kit.col(RED, .3), 8)
	for s: float in [-1, 1]: k.ball(p + Vector3(s * .42, .72, .06), Vector3(.13, .16, .14), m, 8)
	k.lathe(p + Vector3(.5, 0, .1), [[.04, 0], [.04, 2.1]], Kit.col(WOOD), 6); k.lathe(p + Vector3(.5, 2.05, .1), [[.12, 0], [0, .4]], m, 6); solid(x - .3, z - .3, x + .3, z + .3, false)

## Knochengerüst in der Halle
func _dino(p: Vector3) -> void:
	var c := Kit.col("fff6e4", .4); k.box(p + Vector3(0, .1, 0), Vector3(6.4, .2, 1.9), Kit.col(PLUM, .4), .08, 2)
	for i in 15: var t := i / 14.0; var x := lerpf(2.9, -2.3, t); var y := .7 + sin(t * PI) * .75 + maxf(0, t - .72) * 3.2; k.ball(p + Vector3(x, y, 0), Vector3(.17, .12 + sin(t * PI) * .06, .12 + sin(t * PI) * .06), c, 8)
	for i in 5: for s: float in [-1, 1]: k.lathe(p + Vector3(.7 - i * .42, 1.36, s * .04), [[.05, 0], [.06, .4], [.04, .8]], c, 6, Basis(Vector3.RIGHT, PI + s * .42))
	for x: float in [.85, -.95]: for s: float in [-1, 1]: k.lathe(p + Vector3(x, .2, s * .42), [[.13, 0], [.06, .12], [.06, 1.0], [.12, 1.1], [0, 1.16]], c, 8, Basis(Vector3.RIGHT, -s * .2))
	k.box(p + Vector3(-2.75, 2.25, 0), Vector3(1.05, .42, .5), c, .16, 3); k.box(p + Vector3(-2.85, 1.92, 0), Vector3(.85, .14, .4), c, .06, 2)
	for s: float in [-1, 1]: k.ball(p + Vector3(-2.5, 2.38, s * .24), Vector3(.1, .1, .05), Kit.col(INK, .5), 8)
	for i in 4: k.box(p + Vector3(-3.15 + i * .18, 2.03, .2), Vector3(.07, .12, .05), Kit.col("ffffff", .6), .02)
	solid(p.x - 3.2, p.z - .9, p.x + 3.2, p.z + .9, false)

func _schaltkasten() -> void:
	k.box(Vector3(28.2, 1.4, 3.62), Vector3(.9, 1.1, .24), Kit.col("a9b6c4", .6), .07, 2); for i in 3: k.box(Vector3(27.95 + i * .25, 1.45, 3.78), Vector3(.12, .34, .12), Kit.col([RED, MUST, TEAL][i], .8), .04, 1, Basis(Vector3.RIGHT, -.4))
	dinge.append({"id": "strom", "at": Vector3(28.2, 1.9, 3.8), "stand": Vector3(28.2, 0, 4.4), "r": 9.0, "far": .6, "time": 1.6, "label": "Strom abstellen", "icon": "blitz", "immer": true, "wenn": func() -> bool: return strom <= 0 and not g.alarm, "tat": func() -> void: strom = PAUSE; linse_aus = PAUSE; Sfx.play("plopp", 2, .6); g.hud.say("Laser und Kamera sind aus. Beeil dich!")})

func _laser(a: Vector3, b: Vector3, takt: float, wandern := 0.0) -> void:
	var nd := Node3D.new(); add_child(nd); var l := a.distance_to(b); var lx := absf(b.x - a.x) > absf(b.z - a.z); var bs := Basis(Vector3.FORWARD, -PI / 2) if lx else Basis(Vector3.RIGHT, PI / 2)
	var p := Kit.new(); for e: Vector3 in [a - (a + b) / 2, b - (a + b) / 2]: p.box(e + Vector3(0, .6, 0), Vector3(.2, 1.2, .2), Kit.col(INK, .5), .06, 2); p.ball(e + Vector3(0, 1.25, 0), Vector3.ONE * .11, Kit.col(RED, .9), 8)
	nd.position = (a + b) / 2; nd.add_child(p.node())
	var s := Kit.new(); for y: float in [.3, .65, 1.0]: s.lathe(Vector3(0, y, 0) - (Vector3(l / 2, 0, 0) if lx else Vector3(0, 0, l / 2)), [[.028, 0], [.028, l]], Kit.col("ff3b2e", 1.0), 5, bs)
	s.box(Vector3(0, .05, 0), Vector3(l, .02, .22) if lx else Vector3(.22, .02, l), Kit.col("ff9a86", 1.0), .01)
	var st := s.node(false); nd.add_child(st); laser.append({"a": a, "b": b, "node": nd, "strahl": st, "takt": takt, "wander": wandern, "an": true, "lx": lx})

func tick(dt: float) -> void:
	_t += dt; var vor := strom; strom = maxf(0, strom - dt)
	if vor > 0 and strom == 0: g.hud.say("Die Laser sind wieder an!"); Sfx.play("klick", 4, .5)
	for l in g.loot: if l.kind == "nase" and l.has("mine"): g.flags["nase"] = true
	for e in laser:
		var an := strom <= 0 and not g.alarm; var warn := false
		if e.wander != 0: e.node.position.x = 22 + sin(_t * .68) * 4.0 * float(e.wander)
		else: var f := fmod(_t + float(e.takt), 3.9); warn = f > 3.55 or f < 0; an = an and f < 2.1
		e.an = an; e.strahl.visible = an or (warn and strom <= 0 and not g.alarm and fmod(_t, .12) < .05)
		if not an: continue
		var p := g.me.position; var c: Vector3 = e.node.position; var hl: float = e.a.distance_to(e.b) / 2
		var quer := absf(p.z - c.z) if e.lx else absf(p.x - c.x); var laengs := absf(p.x - c.x) if e.lx else absf(p.z - c.z)
		if quer < .26 and laengs < hl + .1: g.hud.say("Laser erwischt!"); Sfx.play("pfiff"); g.raise(false, p)

func _process(dt: float) -> void:
	super(dt)
	for e in laser: e.node.visible = open > .35
