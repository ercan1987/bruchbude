class_name Buehne
extends Node3D
## Grundlage für alles, was ein 3D-Bild zeigt (Bruch, Fahrt, Bude): Kamera, Sonne, Grafik-Automatik, Staub und Trümmer, Szenenwechsel
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var tilt := ColorRect.new()
var ui := CanvasLayer.new()
var anzeige: Malen
var info := {}                    # Gerät: Schärfe, Finger statt Maus, Ränder
var t := 0.0
var shake := 0.0
var bits: Array[Dictionary] = []
static var guete := -1            # Grafikstufe, gilt über Szenen hinweg
static var _pech := {}            # Stufe -> wie oft zu langsam
var _lahm := 0
var _flott := 0
var _fps := PackedFloat32Array()
var _ft := 0.0
var _fl := 0
var _weg := false
var _lupe := 0.0

static func test() -> bool: return "--test" in OS.get_cmdline_user_args()

func aufbau(h: Malen, himmel: Color, sonne: Color, amb: Color) -> void:
	process_mode = PROCESS_MODE_ALWAYS; Engine.time_scale = 1.0 if not test() else Engine.time_scale
	for a: Array in [["links", KEY_A, KEY_LEFT], ["rechts", KEY_D, KEY_RIGHT], ["hoch", KEY_W, KEY_UP], ["runter", KEY_S, KEY_DOWN]]:
		if InputMap.has_action(a[0]): continue
		InputMap.add_action(a[0])
		for c: int in [a[1], a[2]]: var ek := InputEventKey.new(); ek.physical_keycode = c; InputMap.action_add_event(a[0], ek)
	var m := Kit.material(); m.set_shader_parameter("g_amb", Vector3(amb.r, amb.g, amb.b)); m.set_shader_parameter("g_biege", Vector3.ZERO)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = himmel; var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	sun.rotation_degrees = Vector3(-52, -48, 0); sun.light_color = sonne; sun.shadow_enabled = true; sun.shadow_normal_bias = 2.0; sun.shadow_bias = .06; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.shadow_blur = 1.6; add_child(sun)
	cam.fov = 24; cam.near = 6; cam.far = 170; add_child(cam); cam.make_current()
	var tm := ShaderMaterial.new(); tm.shader = load("res://shaders/tilt.gdshader"); tilt.material = tm; tilt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); tilt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anzeige = h; h.b = self; add_child(ui); ui.add_child(tilt); ui.add_child(h)
	get_window().size_changed.connect(_fit); _fit(); _level(guete if guete >= 0 else 1 if info.get("coarse", false) else 0)

func _fit() -> void:
	if not is_inside_tree(): return
	if OS.has_feature("web"):
		var j: Variant = JavaScriptBridge.eval("window.bruchbude ? JSON.stringify(window.bruchbude.info()) : ''", true)
		if j is String and j != "": var d: Variant = JSON.parse_string(j); if d is Dictionary: info = d
	var w := get_window(); var px := Vector2(w.size); if px.x < 8 or px.y < 8: return
	var css := px / float(info.get("dpr", 1.0)); var m := minf(css.x, css.y); var k := clampf(430.0 / m, .55, 1.4) if m < 620 else clampf(720.0 / m, .6, 1.2)
	w.content_scale_size = Vector2i(css * k); anzeige.safe_k = k; _scale3d()

## Andere Szene mit Kreisblende. bau liefert den neuen Knoten
func tausche(bau: Callable) -> void:
	if _weg: return
	_weg = true; Sfx.loop("glocke", false); Sfx.loop("sirene", false)
	if test(): _jetzt.call_deferred(bau); return
	Blende.zu(get_tree(), _jetzt.bind(bau))
func _jetzt(bau: Callable) -> void:
	Engine.time_scale = 1.0 if not test() else Engine.time_scale
	var p := get_parent(); var tree := get_tree(); var war := tree.current_scene == self; if tree.root.size_changed.is_connected(_fit): tree.root.size_changed.disconnect(_fit)
	p.remove_child(self); var n: Node = bau.call(); p.add_child(n); if war: tree.current_scene = n
	queue_free()

## Kurze Zeitlupe für große Momente
func lupe(s: float, tempo := .35) -> void: if not test(): Engine.time_scale = tempo; _lupe = s
func zittern(ms: int) -> void: if OS.has_feature("web") and info.get("coarse", false) and Sfx.on: JavaScriptBridge.eval("navigator.vibrate&&navigator.vibrate(%d)" % ms, true)

func grund(dt: float) -> float:
	t += dt; _measure(); if _lupe > 0: _lupe -= dt / Engine.time_scale; if _lupe <= 0: Engine.time_scale = 1.0
	dt = minf(dt, .05); shake = maxf(0, shake - dt * 1.6); _bits(dt); anzeige.queue_redraw(); return dt

# ---------- Staub, Trümmer, Münzen ----------
func puff(p: Vector3, n: int, s := 1.0) -> void:
	for i in n:
		var hell := i % 3 > 0; var nd := Kit.stueck(Kit.lager("puff%d" % int(hell), func(q: Kit) -> void: q.ball(Vector3.ZERO, Vector3.ONE, Kit.col("fff4de" if hell else "f3d9b0", .05), 8)), false); nd.scale = Vector3.ONE * randf_range(.18, .42) * s; nd.position = p + Vector3(randf_range(-.6, .6), randf_range(.1, .7), randf_range(-.6, .6)) * s; add_child(nd)
		var tw := nd.create_tween().set_parallel(); tw.tween_property(nd, "position", nd.position + Vector3(randf_range(-1, 1), randf_range(.6, 1.8), randf_range(-1, 1)) * s, .8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); tw.tween_property(nd, "scale", Vector3.ONE * .01, .8).set_ease(Tween.EASE_IN); tw.chain().tween_callback(nd.queue_free)
func wirf(m: Mesh, p: Vector3, v: Vector3, s := 1.0, dauer := 4.5) -> MeshInstance3D:
	var n := Kit.stueck(m); n.position = p; n.scale = Vector3.ONE * s; add_child(n); bits.append({"node": n, "v": v, "s": Vector3(randf(), randf(), randf()) * 9, "t": dauer, "k": s}); return n
static func muenze() -> ArrayMesh: return Kit.lager("muenze", func(q: Kit) -> void: q.cyl(Vector3(0, 0, -.05), .3, .1, Kit.col("ffc53a", .9), 16, Basis(Vector3.RIGHT, PI / 2), .03); q.box(Vector3.ZERO, Vector3(.08, .28, .14), Kit.col("e08a1a", .8), .02))
static func schein() -> ArrayMesh: return Kit.lager("schein", func(q: Kit) -> void: q.box(Vector3.ZERO, Vector3(.62, .03, .34), Kit.col("8fd0a0", .3), .01); q.cyl(Vector3(0, .005, 0), .1, .02, Kit.col(City.CREAM, .3), 10))
## Geld spritzt in alle Richtungen
func geld(p: Vector3, n: int, kraft := 5.0) -> void:
	for i in n: wirf(muenze() if i % 3 else schein(), p + Vector3(0, .6, 0), Vector3(randf_range(-1, 1) * kraft * .6, randf_range(.7, 1.3) * kraft, randf_range(-1, 1) * kraft * .6), 1.0, randf_range(1.1, 1.8))
func _bits(dt: float) -> void:
	for b in bits.duplicate():
		var n: Node3D = b.node; b.t -= dt
		if not is_instance_valid(n): bits.erase(b); continue
		if n.position.y > .14 or b.v.y > 0: b.v.y -= 20 * dt; n.position += b.v * dt; n.rotation += b.s * dt
		if n.position.y < .14 and b.v.y < 0: n.position.y = .14; b.v = Vector3(b.v.x * .5, -b.v.y * .35 if b.v.y < -2 else 0.0, b.v.z * .5); b.s *= .4
		if b.t < .6: n.scale = Vector3.ONE * maxf(.01, b.t / .6) * float(b.get("k", 1.0))
		if b.t <= 0: bits.erase(b); n.queue_free()

# ---------- Leistung ----------
const NOSH := .6
const LV := [[4.0, true, true], [1.5, true, true], [1.1, true, false], [.8, true, false], [.8, false, false], [.5, false, false]]
func _scale3d() -> void: var s := get_window().size; get_viewport().scaling_3d_scale = clampf(sqrt(float(LV[maxi(0, guete)][0]) * 1e6 / maxf(1, s.x * s.y)), .3, 1)
func tag(v: float) -> void: Kit.material().set_shader_parameter("g_day", v)
func _level(i: int) -> void:
	guete = clampi(i, 0, LV.size() - 1); sun.shadow_enabled = LV[guete][1]; tag(.085 if LV[guete][1] else NOSH); tilt.visible = LV[guete][2]; _scale3d(); _fps.clear(); _ft = -1.0
func _measure() -> void:
	var n := Time.get_ticks_usec(); var ms := (n - _fl) / 1000.0; _fl = n
	if ms > 1000 or _weg or test(): return
	_ft += ms / 1000; if _ft < 0: return
	_fps.append(ms)
	if _ft < 2.5: return
	var f := _fps.size() / _ft; _fps.clear(); _ft = 0
	# Im Hintergrund drosselt der Browser, das sagt nichts über das Gerät
	if OS.has_feature("web") and not JavaScriptBridge.eval("document.visibilityState==='visible'&&document.hasFocus()", true): _lahm = 0; return
	var lahm := f < 45 and not (f > 28.5 and f < 31.5 and guete >= 3); _lahm = _lahm + 1 if lahm else 0; _flott = _flott + 1 if f > 56 else 0
	if _lahm >= (2 if f > 25 else 1) and guete < LV.size() - 1: _pech[guete] = _pech.get(guete, 0) + 1; _lahm = 0; _flott = 0; _level(guete + 1)
	elif _flott >= 4 and guete > (1 if info.get("coarse", false) else 0) and _pech.get(guete - 1, 0) < 2: _flott = 0; _level(guete - 1)   # War nur ein Ruckler: wieder schöner
