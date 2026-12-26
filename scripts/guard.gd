class_name Guard
extends Node3D
## Wachleute und Polizei: Runde laufen, stutzen, nachsehen, jagen, Wände einrennen
var g: Game
var cop := false
var tempo := 1.0                  # Schwierigkeit
var art := ""                     # flitzer: rennt schneller als du, brocken: fällt nicht um
var schluessel := false
var bund: Node3D
var _nickt := false
var fig: Figure
var route: Array[Vector3] = []
var ri := 0
var state := "runde"              # runde, hin, jagd, benommen
var way := PackedVector3Array()
var goal := Vector3.ZERO
var wait := 0.0
var sus := 0.0                    # Verdacht 0 bis 1
var dizzy := 0.0
var look := 0.0
var reach := 7.0
var fov := 1.15
var cone := MeshInstance3D.new()
var _re := 0.0
var _lost := 0.0
var _n := randi() % 2
var stoss := Vector3.ZERO
var steig := 0.0
var _nick := randf_range(4, 14)   # Nachtschicht: bis zum nächsten Nickerchen

func _ready() -> void:
	fig = Figure.make({"coat": "3f77c4", "belt": City.CREAM, "hat": "helm", "hatc": City.CREAM, "bart": "2a2a2a" if randf() < .5 else "b8703c", "nose": randf_range(.9, 1.4), "fat": randf_range(.9, 1.15)} if cop else g.city.wache if g.city.wache.size() else {"coat": "6b4a7a", "belt": "2a2a35", "hat": "kappe", "hatc": City.PLUM, "bart": "6b4030", "fat": 1.18, "nose": 1.15})
	if art != "": fig.free(); fig = Figure.make({"coat": "f0923a", "belt": "f4e6cb", "hat": "haar", "hair": "c23f30", "scarf": "dc4a3a", "fat": .74, "nose": .8} if art == "flitzer" else {"coat": "3a3f4c", "belt": "f0aa28", "hat": "helm", "hatc": "2a2a35", "bart": "2a2a2a", "fat": 1.42, "nose": 1.6, "brow": -.5})
	if art == "brocken": fig.scale = Vector3.ONE * 1.28
	if art == "flitzer": tempo *= 1.36; reach *= .86
	if schluessel: bund = Kit.stueck(Kit.lager("schluesselbund", func(k: Kit) -> void: k.lathe(Vector3(0, 0, 0), [[.11, -.03], [.15, 0], [.11, .03], [.09, 0], [.11, -.03]], Kit.col("ffc53a", .95), 12, Basis(Vector3.BACK, PI / 2)); for i in 3: k.box(Vector3(0, -.24, (i - 1) * .1), Vector3(.05, .3, .06), Kit.col("ffc53a", .95), .02, 1, Basis(Vector3.RIGHT, (i - 1) * .4)); k.ball(Vector3(0, -.05, (i - 1) * .06), Vector3.ONE * .06, Kit.col("ffd76a", .95), 6))); bund.position = Vector3(.42, .5, 0); bund.scale = Vector3.ONE * 1.5; fig.body.add_child(bund)
	add_child(fig); cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cone.top_level = true; cone.mesh = ArrayMesh.new()
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/kegel.gdshader"); cone.material_override = m; add_child(cone); look = rotation.y; rotation.y = 0; fig.rotation.y = look; fig.face = look
	if route.size(): _go(route[0])

func awake() -> bool: return dizzy <= 0
func _go(p: Vector3) -> void: goal = p; way = g.city.path(position, p, true); _re = .3

## Etwas gehört: hingehen und nachsehen
func hear(p: Vector3) -> void:
	if awake() and not (state == "jagd" and _lost < .5): state = "hin"; wait = 4; _go(p); Sfx.play("hm", -4)
func stun(s: float, bag := false) -> void:
	if schluessel and not _nickt: g.schluessel_los(self)
	_nickt = false
	dizzy = s; state = "benommen"; sus = 0; fig.dizzy = true; way.clear()
	if bag and not is_instance_valid(fig.bagged):
		var k := Kit.new(); k.lathe(Vector3.ZERO, [[.4, 0], [.43, .1], [.42, .5], [.3, .72], [.1, .78], [.16, .92], [0, .9]], Kit.col("c9a36a", .1), 14); k.lathe(Vector3.ZERO, [[.14, .74], [.17, .77], [.14, .8]], Kit.col(City.RED), 12)
		fig.bagged = k.node(); fig.bagged.position = Vector3(0, .92, 0); fig.body.add_child(fig.bagged)

## Durch die Luft fliegen lassen: Rempler, Seife, Knall. Wer rutscht, reißt andere mit
func umwerfen(v: Vector3, s := 4.0, hoch := 4.0) -> void: stun(maxf(s, dizzy)); stoss = Vector3(v.x, 0, v.z); steig = hoch; fig.position.y = maxf(fig.position.y, .01)
func _stossen(dt: float) -> void:
	if fig.position.y > 0 or steig > 0: steig -= 18 * dt; fig.position.y = maxf(0, fig.position.y + steig * dt); fig.drall = 9.0 if fig.position.y > 0 else 0.0; if fig.position.y == 0: steig = 0; g.puff(position, 2)
	if stoss.length() < .3: return
	var n := position + stoss * dt
	if g.city.blocked(n + stoss.normalized() * .25): stoss *= -.35
	else: position = n
	if stoss.length() > 2.2:
		for x in g.guards: if x != self and x.awake() and x.position.distance_to(position) < 1.0: x.umwerfen(stoss * .85, 5); g.frech("Strike!", 700, x.position); Sfx.play("kegel", 2)
	stoss = stoss.move_toward(Vector3.ZERO, dt * (3.0 if g.city.glatt(position) else 7.5))

func sees_player() -> bool:
	if g.unsichtbar(): return false
	var d := g.me.position - position; d.y = 0; var l := d.length()
	if l > reach or not awake(): return false
	if l > .9 and absf(angle_difference(look, atan2(d.x, d.z))) > fov * .5: return false
	return g.city.sees(position, g.me.position)

func _process(dt: float) -> void:
	if g.state != "spiel": fig.speed = 0; cone.visible = false; return
	dt = minf(dt, .05); var sp := 0.0
	var sb := g.city.schub(position) * dt; if sb != Vector3.ZERO and not g.city.blocked(position + sb + sb.normalized() * .24): position += sb
	_stossen(dt)
	if g.dr("muede") and not cop and state == "runde":
		_nick -= dt
		if _nick <= 0: _nick = randf_range(9, 17); _nickt = true; stun(randf_range(4, 7))
	if dizzy > 0:
		dizzy -= dt
		if dizzy <= 0:
			fig.dizzy = false
			if is_instance_valid(fig.bagged): fig.bagged.queue_free()
			state = "jagd" if g.alarm else "hin"; goal = g.last_seen if g.alarm else position; wait = 2; Sfx.play("hm")
	else:
		var see := sees_player()
		if see and (g.alarm or g.shady()):
			var l := position.distance_to(g.me.position); sus += dt * lerpf(3.2, .95, l / reach) * (3.0 if g.alarm else 1.0) * (.35 if g.tarn > 0 else 1.0)
			if sus > .25 and sus - dt * 3.3 <= .25: Sfx.play("hm", -6)
			if sus >= 1 and state != "jagd": state = "jagd"; Sfx.play("pfiff"); g.raise(cop, position)
			if g.alarm: g.last_seen = g.me.position; g.seen = .6
		else: sus = maxf(0, sus - dt * .45)
		if g.alarm and state in ["runde"]: state = "jagd"; _go(g.last_seen)
		match state:
			"runde":
				if way.is_empty():
					wait -= dt; look += sin(g.t * 1.6) * dt * .9
					if wait <= 0 and route.size(): ri = (ri + 1) % route.size(); wait = .9; _go(route[ri])
				else: sp = 1.65 * tempo if sus < .2 else .0
				if sus >= .2 and see: _face(g.me.position, dt)
			"starr": wait -= dt; if wait <= 0: state = "runde"
			"hin":
				if way.is_empty():
					wait -= dt; look += sin(g.t * 2.3) * dt * 2
					if wait <= 0: state = "jagd" if g.alarm else "runde"; wait = 0; if route.size(): _go(route[ri])
				else: sp = 2.5 * tempo
			"jagd":
				_re -= dt; _lost = 0.0 if see else _lost + dt
				if see or g.seen > 0:
					if _re <= 0 and _wall().is_empty(): _go(g.me.position if see else g.last_seen)
				elif g.unsichtbar() and way.is_empty(): look += sin(g.t * 5 + position.x) * dt * 4
				elif way.is_empty():
					# Spur verloren: in der Nähe suchen
					look += sin(g.t * 3 + position.x) * dt * 2.4; wait -= dt
					if wait <= 0: wait = randf_range(.6, 1.6); _go(g.last_seen + Vector3(randf_range(-7, 7), 0, randf_range(-6, 6)))
				sp = (3.05 if cop else 2.8) * tempo * (.82 if art == "brocken" else 1.0)
		if sp > 0 and way.size(): sp = _walk(sp, dt)
		if state == "jagd" and position.distance_to(g.me.position) < .85 and see and g.hecht <= 0: g.grab(dt)
	fig.speed = sp; fig.hurry = state == "jagd"; fig.face = look; _n += 1
	if _n % 2 == 0: _cone()

func _face(p: Vector3, dt: float) -> void: var d := p - position; look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-7 * dt))
func _walk(sp: float, dt: float) -> float:
	var d := way[0] - position; d.y = 0
	if d.length() < .12:
		way.remove_at(0)
		return sp * .8
	# Steht eine gesetzte Wand im Weg, wird sie eingerannt
	var nx := position + d.normalized() * minf(sp * dt, d.length())
	if g.city.blocked(position + d.normalized() * .35) and not g.city.blocked(position) and _wall():
		_ram_t -= dt
		if _ram_t <= 0: _ram_t = .8; _ram()
		return 0
	if g.city.blocked(nx) and not g.city.blocked(position):
		if _re <= 0: _go(goal)
		_re -= dt; return 0
	position = nx; _face(way[0], dt); return sp

var _ram_t := 0.0
func _wall() -> Dictionary:
	for e: Dictionary in g.city.panels:
		if e.get("mine", false) and Vector2(clampf(position.x, e.a.x, e.b.x), clampf(position.z, e.a.y, e.b.y)).distance_to(Vector2(position.x, position.z)) < .7: return e
	return {}
func _ram() -> void:
	var e := _wall()
	e.hp -= .8; var n: Node3D = e.node; look = atan2(n.position.x - position.x, n.position.z - position.z); Sfx.play("wand", -4, 1.3)
	var tw := n.create_tween(); n.rotation.z = .07; tw.tween_property(n, "rotation:z", 0.0, .3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if e.hp <= 0: g.shatter(e, position); _go(goal)

func _cone() -> void:
	cone.visible = awake(); if not cone.visible: return
	var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var N := 15
	var o := position + Vector3(0, .06, 0); v.append(o); uv.append(Vector2.ZERO)
	for i in N:
		var w := look + (float(i) / (N - 1) - .5) * fov; var d := Vector3(sin(w), 0, cos(w)); var l := .3
		while l < reach and not g.city.opaque(position + d * l): l += .25
		v.append(o + d * minf(l, reach)); uv.append(Vector2(l / reach, 0)); if i: ix.append_array([0, i, i + 1])
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	(cone.mesh as ArrayMesh).clear_surfaces(); (cone.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	(cone.material_override as ShaderMaterial).set_shader_parameter("col", Color("e8432e", .95) if state == "jagd" else Color("f58a1f", .95).lerp(Color("e8432e", .95), clampf(sus, 0, 1)) if sus > .05 else Color("ffd94a", .8))
