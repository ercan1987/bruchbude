extends Node
## Handgriffe für alle Tests: warten, tippen, hinlaufen, Bilder machen
var g: Game
var bad := 0
var schlau := false                # hechtet sich frei, wenn eine Wache zupackt
func ok(b: bool, t: String) -> void: print("OK     " if b else "FEHLER ", t); bad += 0 if b else 1
## Spielzeit statt Uhrzeit: Beim Testen läuft alles langsamer
func wait(s: float) -> void:
	while s > 0: await get_tree().process_frame; s -= minf(get_process_delta_time(), .05)
func snap(n: String) -> void:
	for i in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if OS.has_feature("web"): JavaScriptBridge.eval("window.__snap('%s','%s')" % [n, Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer())], true)
	else: get_viewport().get_texture().get_image().save_png("/tmp/b_%s.png" % n)
func tipp(p: Vector2, hold := .06) -> void:
	var q := get_window().get_final_transform() * p
	for d: bool in [true, false]: var e := InputEventScreenTouch.new(); e.index = 0; e.position = q; e.pressed = d; Input.parse_input_event(e); Input.flush_buffered_events(); await wait(hold)
func auf(p: Vector3) -> void: await tipp(g.cam.unproject_position(p))
func hin(p: Vector3, s := 14.0) -> bool:
	g.job = {}; g._walk_to(p); var e := g.clock + s
	while g.clock < e and g.state == "spiel":
		if g.near(p, .35): return true
		if g.way.is_empty(): g._walk_to(p)
		if schlau and g.caught > .12: g.hechte(); g._walk_to(p)
		await get_tree().process_frame
	return false
func tu(id: String, s := 12.0) -> bool:
	for j in g.jobs():
		if j.id == id:
			g.take(j); var e := g.clock + s
			while g.clock < e and g.job.size() and g.state == "spiel": await get_tree().process_frame
			return true
	return false
func neu() -> void:
	if g: g.queue_free(); await get_tree().process_frame
	if Game.plan.is_empty(): Game.level = 0; Game.plan = Levels.frei(0)
	Game.direkt = true; g = load("res://scenes/main.tscn").instantiate(); add_child(g); await wait(.4)
func ort(i: int, d := "") -> void: Game.level = 0; Game.plan = Levels.frei(i, d)
func groesse() -> void:
	for a in OS.get_cmdline_user_args(): if a.contains("x") and a.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(a.split("x")[0]), int(a.split("x")[1]))

func blind(b: bool) -> void: get_viewport().disable_3d = b; Engine.time_scale = 3.0 if b else 1.0
func bild(n: String) -> void: blind(false); g.hud.visible = true; await wait(.3); await snap(n); blind(true)
func warte(f: Callable, s := 20.0) -> bool:
	var e := g.clock + s
	while g.clock < e and g.state == "spiel":
		if f.call(): return true
		await get_tree().process_frame
	return false
func los(i: int, d := "") -> void: Game.nur_bruch = true; ort(i, d); await neu(); blind(true); await wait(.2)
func weg_mit(n: Array) -> void: for i: int in n: g.guards[i].stun(999)
func finde(art: String) -> Node:
	for c in get_children(): if c.get_script() and c.get_script().get_global_name() == art: return c
	return null
