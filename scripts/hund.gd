class_name Hund
extends Node3D
## Wachhund: riecht im Umkreis, bellt die Wachen herbei und klaut Beute vom Rücken. Für Wurst vergisst er alles
var g: Game
var nr := 0
var hut := Vector3.ZERO
var route: Array = []
var ri := 0
var state := "runde"              # runde, jagd, klau, wurst, satt
var way := PackedVector3Array()
var goal := Vector3.ZERO
var wait := 0.0
var sus := 0.0
var look := 0.0
var reach := 4.4
var body := Node3D.new()
var head: Node3D
var tail: Node3D
var legs: Array[Node3D] = []
var ring := MeshInstance3D.new()
var loot := -1                    # geklautes Beutestück
var _re := 0.0
var _bell := 0.0
var _lost := 0.0
var _t := randf() * 9
var _n := 0
var stoss := Vector3.ZERO

func _ready() -> void:
	var c1 := Kit.col(["8a5a3c", "e9e2d4"][nr % 2], .25); var c2 := Kit.col(["e9d2ae", "3a3f4c"][nr % 2], .25); var ink := Kit.col("22262f", .7)
	var k := Kit.new(); k.ball(Vector3(0, .5, .12), Vector3(.27, .27, .34), c1, 14); k.ball(Vector3(0, .5, -.24), Vector3(.25, .25, .3), c1, 14); k.ball(Vector3(.06, .58, -.12), Vector3(.22, .2, .22), c2, 10)
	k.lathe(Vector3(0, .66, .32), [[.17, -.05], [.2, 0], [.17, .05]], Kit.col(City.RED, .6), 12, Basis(Vector3.RIGHT, .9)); body.add_child(k.node()); add_child(body)
	var h := Kit.new(); h.ball(Vector3(0, .1, .05), Vector3(.27, .25, .26), c1, 14); h.ball(Vector3(0, .02, .3), Vector3(.17, .14, .2), c2, 12); h.ball(Vector3(0, .1, .49), Vector3(.1, .08, .08), ink, 10)
	for s: float in [-1, 1]: h.ball(Vector3(s * .11, .2, .25), Vector3(.06, .075, .04), Kit.col("ffffff", .7), 8); h.ball(Vector3(s * .105, .2, .285), Vector3(.03, .042, .02), ink, 7); h.ball(Vector3(s * .27, .08, .0), Vector3(.07, .2, .13), c2, 10, Basis(Vector3.BACK, s * .35))
	head = h.node(); head.position = Vector3(0, .74, .4); body.add_child(head)
	var tk := Kit.new(); tk.lathe(Vector3.ZERO, [[.06, 0], [.055, .2], [.0, .38]], c2, 8, Basis(Vector3.RIGHT, -.7)); tail = tk.node(); tail.position = Vector3(0, .62, -.46); body.add_child(tail)
	for i in 4: var b := Kit.new(); b.ball(Vector3(0, .1, .02), Vector3(.09, .15, .11), c1 if i % 2 else c2, 8); var n := b.node(); add_child(n); legs.append(n)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ring.top_level = true; ring.mesh = ArrayMesh.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/kegel.gdshader"); ring.material_override = m; add_child(ring)
	if route.size(): _go(route[0])

func _go(p: Vector3) -> void: goal = p; way = g.city.path(position, p); _re = .3
func bell() -> void:
	Sfx.play("wuff", 5, .9 if nr % 2 == 0 else 1.25); g.hud.ring(position); _bell = 1.1
	for x in g.guards: if x.position.distance_to(position) < 15 and not x.cop: x.hear(g.me.position)
## Knall: ab in die Hütte
func angst() -> void: _lass(); state = "satt"; wait = 9; _go(hut)
func _lass() -> void:
	if loot < 0: return
	var l := g.loot[loot]; l.node.reparent(g); l.node.position = Vector3(position.x, 0, position.z); l.node.rotation = Vector3.ZERO; l.node.scale = Vector3.ONE; l.at = l.node.position; l.erase("mine"); l.cool = .4; loot = -1

func riecht() -> bool:
	var l := position.distance_to(g.me.position); return l < reach and g.flug < 0 and g.city.verboten(g.me.position) and (l < 1.4 or g.city.sees(position, g.me.position))
func umwerfen(v: Vector3) -> void: _lass(); state = "satt"; wait = 6; way.clear(); stoss = v; Sfx.play("wuff", 2, 1.7)
func _wurst() -> Dictionary:
	for d in g.ducks: if d.has("wurst") and position.distance_to(d.node.position) < 11: return d
	return {}

func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt
	if g.state != "spiel": ring.visible = false; _pose(0, dt); return
	if stoss.length() > .3:
		var q := position + stoss * dt; if not g.city.blocked(q): position = q
		look += dt * 14; stoss = stoss.move_toward(Vector3.ZERO, dt * 7); _pose(2, dt); return
	var sp := 0.0; _re -= dt; _bell -= dt; var see := riecht(); var w := _wurst()
	if w.size() and state in ["runde", "jagd"]: state = "wurst"; sus = 0; _go(w.node.position); Sfx.play("wuff", 0, 1.5)
	match state:
		"runde":
			if see: sus += dt * (1.6 if g.me.position.distance_to(position) < 2.5 else .95); look = lerp_angle(look, atan2(g.me.position.x - position.x, g.me.position.z - position.z), 1 - exp(-6 * dt))
			else: sus = maxf(0, sus - dt * .5)
			if sus >= 1: state = "jagd"; _lost = 0; bell(); _go(g.me.position)
			elif sus > .15: pass
			elif way.is_empty():
				wait -= dt; if wait <= 0 and route.size(): ri = (ri + 1) % route.size(); wait = randf_range(1.2, 3); _go(route[ri])
			else: sp = 1.45
		"jagd":
			sp = 4.05 * lerpf(1.0, g.plan.tempo, .4); _lost = 0.0 if see else _lost + dt
			if _bell <= 0: bell()
			if _re <= 0: _go(g.me.position)
			if _lost > 2.6 or not g.city.verboten(g.me.position): state = "runde"; sus = 0; wait = .5; way.clear()
			elif position.distance_to(g.me.position) < .95: _biss()
		"klau":
			sp = 3.5
			if way.is_empty(): _lass(); state = "satt"; wait = 5; g.hud.say("Hol dir die Beute aus der Hundehütte zurück!")
		"wurst":
			sp = 4.2
			if w.is_empty(): state = "satt"; wait = 12; way.clear()
			elif way.is_empty() or position.distance_to(w.node.position) < .75:
				sp = 0; way.clear(); look = lerp_angle(look, atan2(w.node.position.x - position.x, w.node.position.z - position.z), 1 - exp(-9 * dt)); w.node.scale = Vector3.ONE * clampf(w.t / 6.0, .3, 1)
		"satt":
			sp = 2.6; if way.is_empty(): wait -= dt; sp = 0
			if wait <= 0: state = "runde"; sus = 0
	if way.size() and sp > 0:
		var d := way[0] - position; d.y = 0
		if d.length() < .12: way.remove_at(0)
		else: position += d.normalized() * minf(sp * dt, d.length()); look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-10 * dt))
	else: sp = 0
	_pose(sp, dt); _n += 1
	if _n % 2 == 0: _kreis()

func _biss() -> void:
	sus = 0
	if g.bag.size():
		loot = g.bag.pop_back(); var l := g.loot[loot]; l.node.reparent(head); l.node.position = Vector3(0, -.12, .5); l.node.rotation = Vector3.ZERO; l.node.scale = Vector3.ONE * .7
		state = "klau"; _go(hut); Sfx.play("wuff", 3, 1.4); g.hud.say("He! Der Hund hat deine Beute!")
	else:
		state = "satt"; wait = 5; way.clear(); g.knocked = 1.2; g.way.clear(); g.job = {}; Sfx.play("wuff", 4, .8); Sfx.play("pech", -12, 1.6); g.puff(g.me.position, 4); g.hud.say("Autsch, die Hose!")

func _pose(sp: float, dt: float) -> void:
	rotation.y = look; var m := clampf(sp / 3.0, 0, 1.3); var a := _t * (3 + sp * 4.2); body.position.y = absf(sin(a)) * .12 * m; body.rotation.x = sin(a) * .1 * m
	for i in 4: var s := a + (0.0 if i in [0, 3] else PI); legs[i].position = Vector3(-.16 if i % 2 == 0 else .16, maxf(0, sin(s)) * .16 * m, (.28 if i < 2 else -.32) + cos(s) * .16 * m)
	tail.rotation.z = sin(_t * (16.0 if state in ["wurst", "satt", "klau"] else 5.0)) * .6
	var hz := .74; if state == "wurst" and sp == 0: hz = .42 + absf(sin(_t * 9)) * .08
	head.position.y = lerpf(head.position.y, hz, 1 - exp(-10 * dt)); head.rotation.x = lerpf(head.rotation.x, .5 if hz < .6 else (sin(_t * 2) * .12 + (.25 if state == "runde" and sp > 0 else 0.0)), 1 - exp(-8 * dt))

## Riechkreis am Boden
func _kreis() -> void:
	ring.visible = state in ["runde", "jagd"]; if not ring.visible: return
	var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var N := 25; var o := position + Vector3(0, .055, 0); v.append(o); uv.append(Vector2.ZERO)
	for i in N:
		var w := TAU * i / (N - 1); var d := Vector3(sin(w), 0, cos(w)); var l := .3
		while l < reach and not g.city.opaque(position + d * l): l += .3
		v.append(o + d * minf(l, reach)); uv.append(Vector2(l / reach, 0)); if i: ix.append_array([0, i, i + 1])
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix; (ring.mesh as ArrayMesh).clear_surfaces(); (ring.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	(ring.material_override as ShaderMaterial).set_shader_parameter("col", Color("e8432e", .8) if state == "jagd" else Color("ffd94a", .45).lerp(Color("f58a1f", .8), clampf(sus, 0, 1)))
