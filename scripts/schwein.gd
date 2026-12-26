class_name Schwein
extends Node3D
## Sparschwein auf der Flucht: läuft weg, bis man es erwischt. Dann regnet es Münzen
var g: Game
var way := PackedVector3Array()
var look := randf() * TAU
var _t := 0.0
var _re := 0.0
var _q := 0.0
func _ready() -> void:
	var gd := Kit.col("ff9fb8", .9); var m := Kit.lager("schwein", func(k: Kit) -> void:
		k.ball(Vector3(0, .42, 0), Vector3(.34, .32, .42), gd, 16); k.cyl(Vector3(0, .42, .36), .13, .12, Kit.col("f27f9c", .8), 12, Basis(Vector3.RIGHT, PI / 2)); k.box(Vector3(0, .74, 0), Vector3(.07, .04, .26), Kit.col("6b2f42", .4), .015)
		for s: float in [-1, 1]: k.ball(Vector3(s * .05, .43, .485), Vector3.ONE * .022, Kit.col("6b2f42", .5), 6); k.ball(Vector3(s * .15, .54, .33), Vector3(.045, .055, .03), Kit.col("22262f", .8), 7); k.lathe(Vector3(s * .19, .66, .16), [[.09, 0], [0, .16]], gd, 7, Basis(Vector3.BACK, -s * .4)); for z: float in [-.2, .2]: k.cyl(Vector3(s * .17, 0, z), .075, .18, gd, 8)
		for i in 5: k.ball(Vector3(sin(i * 1.3) * .06, .5 + i * .02, -.42 - i * .03), Vector3.ONE * .03, gd, 6))
	add_child(Kit.stueck(m))
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt; if g.state != "spiel": return
	var d := position.distance_to(g.me.position); _re -= dt; _q -= dt; var sp := 0.0
	if d < 1.0 and g.flug < 0: platze(); return
	if d < 5.5 and not g.unsichtbar():
		sp = 3.7 if g.dreh != "zwerg" else 2.8; if _q <= 0: _q = randf_range(.6, 1.4); Sfx.play("quiek", -5, randf_range(1.1, 1.5))
		if _re <= 0 or way.is_empty():
			# Beste von ein paar Richtungen: weit weg vom Dieb
			_re = .7; var best := -1e9; for i in 10:
				var z := position + Vector3(cos(i * .63), 0, sin(i * .63)) * 5.0; if z.x < 1.5 or z.x > 42.5 or z.z < 1 or z.z > 28.6 or g.city.blocked(z): continue
				var w := z.distance_to(g.me.position) + randf() * 1.5 - (3.0 if not g.city.clear(position, z) else 0.0); if w > best: best = w; way = g.city.path(position, z)
	elif way.size(): sp = 1.2
	if way.size() and sp > 0:
		var v := way[0] - position; v.y = 0
		if v.length() < .12: way.remove_at(0)
		else: position += v.normalized() * minf(v.length(), sp * dt); look = lerp_angle(look, atan2(v.x, v.z), 1 - exp(-12 * dt))
	rotation = Vector3(sin(_t * 18) * .12 * minf(1, sp), look, 0); position.y = absf(sin(_t * 12)) * .12 * minf(1, sp)
func platze() -> void:
	Sfx.play("klirr", 3); g.puff(position, 6); g.geld(position, 10, 6); g.frech("Schwein gehabt!", 1000, position); for i in 12: var p := g.city.platz(Rect2(position.x - 2.4, position.z - 2.4, 4.8, 4.8), 6); if p.x >= 0: g.muenze_hin(p, randf_range(1, 4))
	queue_free()
