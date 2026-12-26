class_name Waldi
extends Node3D
## Wachhund auf unserer Seite: läuft mit, schnappt sich den nächsten Dieb am Hosenboden und hält ihn fest
var g: Dienst
var body := Node3D.new()
var state := "mit"                # mit, jagt, haelt
var opfer: Gauner
var look := 0.0
var way := PackedVector3Array()
var _re := 0.0
var _pause := 4.0
var _t := 0.0
static func form(k: Kit) -> void:
	var c1 := Kit.col("b5793f", .25); var c2 := Kit.col("f1e2c8", .25); var ink := Kit.col("22262f", .7)
	k.ball(Vector3(0, .42, .14), Vector3(.24, .24, .32), c1, 14); k.ball(Vector3(0, .42, -.26), Vector3(.22, .22, .3), c1, 14); k.ball(Vector3(0, .36, .1), Vector3(.18, .2, .3), c2, 10); k.lathe(Vector3(0, .58, .34), [[.16, -.05], [.19, 0], [.16, .05]], Kit.col("7b4fa0", .6), 12, Basis(Vector3.RIGHT, .9))
	k.ball(Vector3(0, .76, .46), Vector3(.2, .19, .2), c1, 12); k.ball(Vector3(0, .69, .66), Vector3(.12, .1, .15), c2, 10); k.ball(Vector3(0, .74, .79), Vector3(.05, .045, .045), ink, 8)
	for s: float in [-1, 1]: k.ball(Vector3(s * .09, .82, .63), Vector3(.032, .042, .025), ink, 7); k.ball(Vector3(s * .21, .7, .42), Vector3(.06, .19, .11), Kit.col("8a5a30", .2), 9, Basis(Vector3.BACK, s * .25)); for z: float in [-.36, .24]: k.ball(Vector3(s * .13, .1, z), Vector3(.075, .13, .1), c1, 8)
	k.lathe(Vector3(0, .5, -.5), [[.05, 0], [.035, .3], [0, .36]], c1, 7, Basis(Vector3.RIGHT, -.7))
func _ready() -> void: body.add_child(Kit.stueck(Kit.lager("waldi", form))); add_child(body)
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt; _re -= dt; _pause -= dt; var sp := 0.0; if g.state != "spiel": return
	if state != "mit" and (not is_instance_valid(opfer) or not opfer.dieb()): state = "mit"; opfer = null; _pause = 7.0 - Kasse.stufe("waldi")
	match state:
		"mit":
			if position.distance_to(g.me.position) <= 1.6: way.clear()
			else:
				sp = 4.6; if _re <= 0: _re = .4; way = g.city.path(position, g.me.position)
			if _pause <= 0:
				_pause = .5; var bd := 7.0 + Kasse.stufe("waldi")
				for x in g.gauner: var d := x.position.distance_to(position); if x.dieb() and x.starr <= 0 and x.state != "seil" and x.art not in ["geist", "boss"] and not (x.art == "langfinger" and x.beute.is_empty()) and d < bd: bd = d; opfer = x
				if opfer: state = "jagt"; _re = 0; Sfx.play("wuff", 1)
		"jagt":
			sp = 5.4; if _re <= 0: _re = .25; way = g.city.path(position, opfer.position)
			if position.distance_to(opfer.position) < .9: state = "haelt"; opfer.starr = 1.8 + .35 * Kasse.stufe("waldi"); opfer.way.clear(); Sfx.play("wuff", 2, 1.3); g.hud.pop(position + Vector3(0, 1.4, 0), "Schnapp!")
		"haelt": look = atan2(opfer.position.x - position.x, opfer.position.z - position.z); body.rotation.z = sin(_t * 30) * .12; if opfer.starr <= 0: state = "mit"; opfer = null; _pause = 7.0 - Kasse.stufe("waldi")
	if way.size() and sp > 0:
		var d := way[0] - position; d.y = 0; if d.length() < .12: way.remove_at(0)
		else: position += d.normalized() * minf(d.length(), sp * dt); look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-12 * dt))
	body.rotation.y = look; body.position.y = absf(sin(_t * 12)) * .12 * minf(1, sp) if way.size() else 0.0; if state != "haelt": body.rotation.z = 0
