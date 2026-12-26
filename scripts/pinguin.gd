class_name Pinguin
extends Node3D
## Läuft hinterher, sobald man ihn anfasst, und springt von allein ins Auto
var g: Game
var nr := 0
var worth := 4000
var state := "stand"              # stand, mit, sprung, auto
var platz := 0                    # Stelle in der Schlange
var look := randf() * TAU
var body: Node3D
var _t := randf() * 9
var _wart := randf() * 3
var _ziel := Vector3.ZERO
var _heim := Vector3.ZERO
static var spur := PackedVector3Array()   # Weg des Anführers

static func form(k: Kit) -> void:
	var ink := Kit.col("2a3140", .6); var w := Kit.col("fff6e4", .4); var o := Kit.col("f0923a", .5)
	k.lathe(Vector3.ZERO, [[0, .06], [.22, .08], [.32, .26], [.3, .52], [.24, .7], [.23, .82], [.17, .96], [0, 1.02]], ink, 14); k.ball(Vector3(0, .38, .1), Vector3(.24, .31, .24), w, 12); k.ball(Vector3(0, .8, .09), Vector3(.17, .12, .16), w, 10)
	k.lathe(Vector3(0, .78, .22), [[.07, 0], [0, .17]], o, 8, Basis(Vector3.RIGHT, PI / 2 + .1))
	for s: float in [-1, 1]: k.ball(Vector3(s * .085, .86, .215), Vector3(.035, .045, .025), Kit.col("22262f", .8), 7); k.ball(Vector3(s * .34, .46, 0), Vector3(.06, .22, .13), ink, 8, Basis(Vector3.BACK, s * .35)); k.ball(Vector3(s * .13, .04, .1), Vector3(.11, .05, .17), o, 8)
static func stueck() -> MeshInstance3D: return Kit.stueck(Kit.lager("pinguin", form))

func _ready() -> void: body = stueck(); add_child(body); _heim = position; _ziel = position; if nr == 0: spur.clear()
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt; var sp := 0.0
	if g.state != "spiel" or state in ["sprung", "auto"]: return
	if state == "stand":
		_wart -= dt; if _wart <= 0: _wart = randf_range(1, 4); var q := _heim + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.4, 1.4)); if not g.city.blocked(q) and g.city.clear(position, q): _ziel = q
		sp = _geh(_ziel, .8, dt, .15)
		if g.near(position, 1.15) and g.flug < 0 and g.city.clear(position, g.me.position):
			state = "mit"; platz = 0; for x in g.pingu: if x != self and x.state == "mit": platz += 1
			if platz == 0: spur = PackedVector3Array([position, g.me.position])
			Sfx.play("noot", 0, randf_range(.95, 1.25)); g.hud.pop(position + Vector3(0, .6, 0), "Komm mit!"); if platz == 0: g.hud.say("Der Pinguin läuft dir nach. Ab zum Auto!")
	else:
		if platz == 0 and (spur.is_empty() or spur[-1].distance_to(g.me.position) > .22): spur.append(g.me.position); if spur.size() > 260: spur = spur.slice(spur.size() - 200)
		var i := maxi(0, spur.size() - 1 - (platz + 1) * 4); var z: Vector3 = spur[i] if spur.size() else g.me.position; z.y = 0
		var weit := position.distance_to(z); sp = _geh(z, clampf(weit * 3.2, 0, 7.5), dt, .12)
		if position.distance_to(g.city.auto) < 3.6: _rein()
	body.rotation.z = sin(_t * 11) * .16 * minf(1, sp); body.position.y = absf(sin(_t * 11)) * .06 * minf(1, sp) * (4 if g.dreh == "mond" else 1); var lieg := 1.25 if sp > 4.6 or (sp > 1 and g.city.glatt(position)) else 0.0
	body.rotation.x = lerpf(body.rotation.x, lieg, 1 - exp(-9 * dt)); rotation.y = look; if state == "mit" and randf() < dt * .16: Sfx.play("noot", -8, randf_range(.9, 1.4))
func _geh(z: Vector3, tempo: float, dt: float, nah: float) -> float:
	var d := z - position; d.y = 0; if d.length() < nah: return 0
	position += d.normalized() * minf(d.length(), tempo * dt); look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-10 * dt)); return tempo
func _rein() -> void:
	state = "sprung"; for x in g.pingu: if x.state == "mit" and x.platz > platz: x.platz -= 1
	var b := stueck(); b.position = position; g.add_child(b); visible = false; g.ins_auto(b, worth); state = "auto"; g.frech("Pinguin an Bord!", 200, g.city.auto); Sfx.play("noot", 0, 1.3)
