class_name Saug
extends Node3D
## Saugroboter: fährt stur geradeaus, saugt das oberste Beutestück vom Rücken und haut damit ab
var g: Game
var look := 0.0
var state := "fahrt"              # fahrt, flieht, pause
var hat := -1
var body: Node3D
var _t := randf() * 9
var _w := 0.0
func _ready() -> void:
	look = randi() % 4 * PI / 2; body = Kit.stueck(Kit.lager("saug", func(k: Kit) -> void:
		k.lathe(Vector3.ZERO, [[0, .05], [.42, .05], [.5, .12], [.5, .26], [.44, .33], [0, .35]], Kit.col("e6edf3", .85), 22); k.lathe(Vector3.ZERO, [[.505, .15], [.515, .19], [.505, .23]], Kit.col("dc4a3a", .7), 22); k.cyl(Vector3(0, .33, -.08), .13, .07, Kit.col("63e6ff", 1.0), 14)
		for s: float in [-1, 1]: k.ball(Vector3(s * .14, .32, .3), Vector3(.075, .085, .05), Kit.col("ffffff", .8), 8); k.ball(Vector3(s * .14, .33, .345), Vector3(.035, .045, .02), Kit.col("22262f", .7), 7))); add_child(body)
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt; if g.state != "spiel": return
	var p := g.me.position; var d := position.distance_to(p); var sp := 0.0; _w -= dt
	match state:
		"fahrt":
			sp = 1.7; if d < .85 and g.flug < 0 and g.knocked <= 0 and _w <= 0:
				if g.bag.size(): hat = g.bag.pop_back(); var l := g.loot[hat]; l.node.reparent(body); l.node.position = Vector3(0, .36, 0); l.node.rotation = Vector3.ZERO; state = "flieht"; _w = 9; Sfx.play("magnet", 0, 1.4); g.hud.say("Der Saugroboter hat deine Beute! Ihm nach!")
				else: _w = 2; Sfx.play("noot", -4, 1.8)
		"flieht":
			sp = 3.4; if (d < 1.0 and (g.hecht > 0 or _w < 8)) or _w <= 0: _lass()
		"pause": if _w <= 0: state = "fahrt"
	if sp > 0:
		var v := Vector3(sin(look), 0, cos(look)); var n := position + v * sp * dt
		if g.city.blocked(n + v * .5) or g.city.blocked(n + v * .4 + Vector3(v.z, 0, -v.x) * .4) or g.city.blocked(n + v * .4 - Vector3(v.z, 0, -v.x) * .4):
			look += PI / 2 * (1 if randf() < .5 else -1); if randf() < .3: look += randf_range(-.6, .6)
		else: position = n
	rotation.y = lerp_angle(rotation.y, look, 1 - exp(-8 * dt)); body.position.y = absf(sin(_t * 20)) * .02 * sp; body.rotation.z = sin(_t * 30) * .05 if state == "flieht" else 0.0
func _lass() -> void:
	var l := g.loot[hat]; l.node.reparent(g); l.node.position = Vector3(position.x, 0, position.z); l.node.scale = Vector3.ONE * l.gr; l.at = l.node.position; l.erase("mine"); l.cool = .3; hat = -1; state = "pause"; _w = 4; Sfx.play("plopp"); g.frech("Ausgespuckt!", 300, position)
