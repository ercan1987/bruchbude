class_name Strauss
extends Node3D
## Straußendame Gisela: schläft auf dem Goldei. Wer es nimmt, wird gerammt. Alle anderen auch
var g: Game
var nest := Vector3.ZERO
var revier := Rect2()
var state := "schlaf"             # schlaf, sauer, anlauf, renn, benommen
var look := .6
var rumpf := Node3D.new()
var hals: Node3D
var beine: Array[Node3D] = []
var _t := 0.0
var _w := 0.0
var _d := Vector3.ZERO
var _wege := PackedVector3Array()
var _wut := 0.0

func _ready() -> void:
	var k := Kit.new(); var f := Kit.col("5b3a63", .2); k.ball(Vector3(0, 1.35, -.05), Vector3(.62, .55, .8), f, 16); for i in 7: k.ball(Vector3((i % 3 - 1) * .28, 1.62 + (i % 2) * .1, -.75 - (i / 3) * .12), Vector3(.2, .26, .16), Kit.col([City.CREAM, City.PINK][i % 2], .15), 9)
	for s: float in [-1, 1]: k.ball(Vector3(s * .58, 1.38, 0), Vector3(.16, .36, .52), Kit.col("7a4a72", .2), 10)
	rumpf.add_child(k.node()); add_child(rumpf)
	var h := Kit.new(); var c := Kit.col("f2b8a0", .3); for i in 6: h.ball(Vector3(0, i * .23, sin(i * .5) * .1), Vector3(.13 - i * .008, .17, .13 - i * .008), c, 9)
	h.ball(Vector3(0, 1.42, .1), Vector3(.2, .17, .23), c, 12); h.box(Vector3(0, 1.38, .4), Vector3(.2, .08, .3), Kit.col(City.MUST, .5), .035, 2, Basis.IDENTITY); for s: float in [-1, 1]: h.ball(Vector3(s * .13, 1.5, .2), Vector3(.075, .09, .06), Kit.col("ffffff", .7), 9); h.ball(Vector3(s * .135, 1.5, .25), Vector3(.035, .045, .025), Kit.col("22262f", .8), 7); h.box(Vector3(s * .13, 1.6, .2), Vector3(.18, .04, .08), Kit.col(City.INK, .3), .015, 1, Basis(Vector3.BACK, -s * .4))
	for i in 3: h.lathe(Vector3((i - 1) * .06, 1.55, 0), [[.025, 0], [0, .24]], Kit.col(City.PLUM, .3), 5, Basis(Vector3.BACK, (1 - i) * .3))
	hals = h.node(); hals.position = Vector3(0, 1.55, .62); rumpf.add_child(hals)
	for s: float in [-1, 1]: var b := Kit.new(); b.lathe(Vector3(0, -1.0, 0), [[.06, 0], [.05, .5], [.1, 1.0]], c, 8); b.box(Vector3(0, -1.0, .1), Vector3(.2, .09, .4), c, .04, 2); var n := b.node(); n.position = Vector3(s * .24, 1.05, 0); add_child(n); beine.append(n)

func wecke() -> void:
	if state != "schlaf": return
	state = "sauer"; _w = .9; _wut = 26; Sfx.play("noot", 5, .45); g.shake = .5; g.hud.pop(position + Vector3(0, 2.2, 0), "KRAAAH!"); g.hud.say("Gisela ist wach! Weich im letzten Moment aus.", 4)
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt; var sp := 0.0; if g.state != "spiel": return
	var p := g.me.position; var zu := p - position; zu.y = 0
	match state:
		"sauer":
			look = lerp_angle(look, atan2(zu.x, zu.z), 1 - exp(-6 * dt)); _w -= dt; _wut -= dt
			if _wut <= 0: state = "heim"; _wege = g.city.path(position, nest)
			elif _w <= 0:
				if zu.length() < 9 and g.city.clear(position, p): state = "anlauf"; _w = .6; Sfx.play("quiek", -4, .7)
				else: _w = .5; _wege = g.city.path(position, p)
			elif _wege.size(): sp = _lauf(3.6, dt)
		"anlauf":
			look = lerp_angle(look, atan2(zu.x, zu.z), 1 - exp(-9 * dt)); _w -= dt; sp = 7; if _w <= 0: state = "renn"; _d = Vector3(sin(look), 0, cos(look)); _w = 1.5
		"renn":
			sp = 9.5; _w -= dt; var n := position + _d * sp * dt
			if g.city.blocked(n + _d * .6): _rums(n + _d * .6)
			else: position = n
			if zu.length() < 1.25 and g.flug < 0 and g.knocked <= 0 and g.hecht <= 0: g.knocked = 1.5; g.vv = _d * 9; g.way.clear(); g.job = {}; g._drop(); g.fig.platt = .4; g.shake = .8; Sfx.play("rums", 4); g.hud.pop(p, "Straußenrempler!")
			for x in g.guards: if x.awake() and x.position.distance_to(position) < 1.3: x.umwerfen(_d * 9, 7, 6); g.frech("Strauß-Strike!", 700, x.position); Sfx.play("kegel", 2)
			for x in g.dogs: if x.stoss.length() < .3 and x.position.distance_to(position) < 1.2: x.umwerfen(_d * 8)
			if _w <= 0: state = "sauer"; _w = .8
		"benommen": _w -= dt; if _w <= 0: state = "sauer"; _w = .4
		"heim":
			if _wege.is_empty(): state = "sitzt"
			else: sp = _lauf(2.2, dt)
	_pose(sp, dt)
func _lauf(tempo: float, dt: float) -> float:
	var d := _wege[0] - position; d.y = 0
	if d.length() < .15: _wege.remove_at(0); return tempo
	position += d.normalized() * minf(d.length(), tempo * dt); look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-8 * dt)); return tempo
## Kopf voran in die Wand: Was sich wegsprengen lässt, bricht weg
func _rums(q: Vector3) -> void:
	state = "benommen"; _w = 2.6; Sfx.play("rums", 5, .8); g.shake = .9; g.puff(position + _d, 6)
	for e: Dictionary in g.city.panels.duplicate():
		if Vector2(clampf(q.x, e.a.x, e.b.x), clampf(q.z, e.a.y, e.b.y)).distance_to(Vector2(q.x, q.z)) < .8: g.shatter(e, position); g.frech("Neuer Durchgang!", 300, position); break
func _pose(sp: float, dt: float) -> void:
	rotation.y = look; var m := clampf(sp / 6.0, 0, 1.2); var a := _t * (3 + sp * 1.7); var liegt := state in ["schlaf", "sitzt"]
	rumpf.position.y = lerpf(rumpf.position.y, -.78 if liegt else absf(sin(a)) * .16 * m, 1 - exp(-8 * dt)); rumpf.rotation.z = sin(_t * 6) * .2 if state == "benommen" else 0.0; rumpf.scale.y = 1 + sin(_t * 1.6) * .03
	hals.rotation.x = lerpf(hals.rotation.x, 1.25 + sin(_t * 1.6) * .05 if state == "schlaf" else .75 if state in ["renn", "anlauf"] else sin(_t * 3) * .1, 1 - exp(-7 * dt))
	for i in 2: beine[i].visible = not liegt; beine[i].rotation.x = sin(a + i * PI) * .85 * m
