extends "res://tests/hilfe.gd"
## Gegenüberstellung: alle Diebe und alle Gaunerautos nebeneinander, dazu Waldi
func _ready() -> void:
	groesse(); await wait(.1); Kasse.waehle(1); var d: Dienst = Game.neu(1); g = d; add_child(d); await wait(.3); d.set_process(false); d.hud.visible = false; for w in d.walkers: w.fig.visible = false
	for c in d.cars + [d.flee]: c.visible = false
	var i := 0; for art: String in ["dieb", "flitzer", "topf", "brocken", "seife", "knall", "waschbaer", "kollege", "echt", "geist", "langfinger", "boss"]:
		var x := d._dazu(art, Vector3(5.0 + i * 1.75, 0, 20.0), "starr"); x.set_process(false); if x.fig: x.fig.face = .35; x.fig.rotation.y = .35
		else: x.leib.rotation.y = .35
		if art == "topf": x.position.x += .0
		i += 1
	var w2 := Waldi.new(); w2.g = d; w2.position = Vector3(26, 0, 20); d.add_child(w2); w2.set_process(false)
	i = 0; for art: String in ["limo", "roller", "seifer", "laster", "torte", "rakete", "panzer", "doppel"]: var c := Streife.gaunerwagen(art); c.position = Vector3(5.5 + (i % 4) * 5.4, 0, 23.6 + (i / 4) * 2.7); d.add_child(c); i += 1
	i = 0; for b: Array in Dienstplan.BOSSE: var c := Streife.gaunerwagen("boss", b[1]); c.scale = Vector3.ONE * 1.32; c.rotation.y = 2.2; c.position = Vector3(5.5 + (i % 3) * 7.6, 0, 9 + (i / 3) * 5.0); d.add_child(c); i += 1
	d.city.visible = false; var q := Basis(Vector3.UP, .12) * Basis(Vector3.RIGHT, -.62); d.cam.basis = q; d.cam.position = Vector3(15.5, 0, 22.4) + q.z * 44; d.sun.directional_shadow_max_distance = 80; await snap("reihe_1"); d.cam.position = Vector3(14, 1.5, 11.5) + q.z * 50; await snap("reihe_2"); print("ENDE")
