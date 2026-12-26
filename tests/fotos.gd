extends "res://tests/hilfe.gd"
## Bilder von jedem Ort: Übersicht, aufgeklappt, nah. Mit Zahl nur einen: `fotos 640x360 2`
func _ready() -> void:
	await wait(.1); var nur := -1
	for a in OS.get_cmdline_user_args(): if a.is_valid_int(): nur = int(a)
	for i in Game.ORTE.size():
		if nur >= 0 and i != nur: continue
		Game.nr = i; var t0 := Time.get_ticks_msec(); await neu(); print(Game.ORTE[i][0], ": ", Time.get_ticks_msec() - t0, " ms, Beute ", g.total, ", Teile ", g.city.panels.size())
		g.set_process(false); g.hud.visible = false; await foto("%d_weit" % i, Vector3(22, 0, 13), 78)
		g.state = "spiel"; g.cam.position.y += 0; g.city.want_open = true; for j in 40: g.city._process(.05)
		if i == 4: g.city.set("_da", true); g.city.set("ankunft", 9.0); g.city.get("zug").position.x = 0; for j in 3: g.city._process(.01)
		await foto("%d_offen" % i, g.city.mitte + Vector3(0, 0, 1), 46)
	print("Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " Dreiecke ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); print("ENDE")
func foto(n: String, z: Vector3, d: float) -> void:
	var b := Basis(Vector3.UP, .35) * Basis(Vector3.RIGHT, -.87); g.cam.basis = b; g.cam.position = z + b.z * d; g.sun.directional_shadow_max_distance = d + 26; await snap(n)
