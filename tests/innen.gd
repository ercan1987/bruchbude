extends "res://tests/hilfe.gd"
## Bilder einzelner Level: wie man es sieht, dann aufgeklappt von oben. `innen 390x844 7 14 22`
func _ready() -> void:
	groesse(); await wait(.1); var l := []; for a in OS.get_cmdline_user_args(): if a.is_valid_int(): l.append(int(a))
	for n: int in l:
		Game.level = n; Game.plan = Levels.plan(n); await neu(); g.hud.visible = true; await wait(2.2); await snap("i%d_a" % n); g.set_process(false); g.hud.visible = false; g.city.want_open = true; for j in 40: g.city._process(.05)
		var b := Basis(Vector3.RIGHT, -1.05); var q: Rect2 = g.city.haus; var w := maxf(q.size.x * (1.0 if get_window().size.x > get_window().size.y else 2.3), q.size.y * 1.8); g.cam.basis = b; g.cam.position = g.city.mitte + b.z * (w * 1.9 + 8); g.sun.directional_shadow_max_distance = 120; await snap("i%d_o" % n)
	print("Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " Dreiecke ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); print("Fehler: ", bad); print("ENDE")
