extends "res://tests/hilfe.gd"
## Karte, Levelstart, Abrechnung und die Bude mit dem Ausbau
func _ready() -> void:
	groesse(); await wait(.1); Kasse.level = {}; for n in range(1, 13): Kasse.level[n] = [1 + (n * 7) % 5, 9000 + n * 2300]
	Kasse.hoch = 13; Kasse.geld = 34500; Kasse.teile = {}; Kasse.ziele = {0: true}
	var k := Karte.new(); add_child(k); await wait(2.0); await snap("h_karte"); ok(k.hud._btn.has("bude"), "Knopf zur Bude"); k.ziel = 4; await wait(2.0); await snap("h_karte2"); k.ziel = 9; await wait(2.0); await snap("h_karte3"); k.oeffne(13); await wait(1.2); await snap("h_start"); k.zu(); k.oeffne(10); await wait(1.5); await snap("h_start10"); k.zu(); k.oeffne(5); await wait(1.5); await snap("h_start5"); k.zu(); k.oeffne(14); ok(k.modus == "karte", "Level 14 noch zu"); k.queue_free()
	var p := Levels.plan(12); k = Karte.new(); k.bilanz = Kasse.abrechnung({"plan": p, "beute": int(p.total * .9), "alarm": false, "zeit": 50.0}, 1.0, 2400, true); add_child(k); await wait(4.2); await snap("h_bilanz"); print("   ", k.bilanz.summe, " Sterne ", k.bilanz.sterne); k.queue_free()
	k = Karte.new(); k.bilanz = Kasse.abrechnung({"plan": Levels.plan(13), "beute": 9000, "alarm": true, "zeit": 50.0}, .4, 400, false); add_child(k); await wait(3.0); await snap("h_weg"); ok(Kasse.hoch == 13, "Verloren bringt nicht weiter"); k.queue_free()
	Kasse.geld = 34500; var b := Bude.new(); add_child(b); await wait(1.5); await snap("h_bude"); var pr := Kasse.preis("schuhe")
	await tipp((b.hud._btn["kauf_schuhe"] as Rect2).get_center()); ok(Kasse.stufe("schuhe") == 1 and Kasse.geld == 34500 - pr, "Schuhe gekauft"); ok(Kasse.preis("schuhe") > pr, "Stufe 2 kostet mehr"); await wait(.6); await snap("h_kauf"); b.kaufe("palast"); ok(not Kasse.hat("palast"), "Palast zu teuer"); await wait(.3); await snap("h_teuer"); b.queue_free()
	for n: String in Kasse.AUSBAU: Kasse.teile[n] = Kasse.hoechstens(n)
	for i in 6: Kasse.ziele[i] = true
	b = Bude.new(); add_child(b); await wait(1.5); await snap("h_palast"); b.queue_free(); print("Fehler: ", bad); print("ENDE")
