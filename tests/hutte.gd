extends "res://tests/hilfe.gd"
## Die Bude: Auswahl, Ausbau, Abrechnung
func _ready() -> void:
	groesse(); await wait(.1); Kasse.best = {0: [2, 18000], 1: [3, 44000]}; Kasse.gespielt = {0: 2, 1: 1}; Kasse.dreh = {0: "eis", 1: "enten", 4: "riesig"}; Kasse.geld = 34500
	var b := Bude.new(); add_child(b); await wait(1.5); await snap("h_wahl"); ok(b.hud._btn.has("ort5"), "Sechs Orte"); b.geh("ausbau"); await wait(1.2); await snap("h_ausbau")
	await tipp((b.hud._btn["kauf_schuhe"] as Rect2).get_center()); ok(Kasse.hat("schuhe") and Kasse.geld == 26500, "Schuhe gekauft"); await wait(.6); await snap("h_kauf"); b.kaufe("palast"); ok(not Kasse.hat("palast"), "Palast zu teuer"); await wait(.3); await snap("h_teuer")
	b.queue_free(); for n: String in Kasse.AUSBAU: Kasse.teile[n] = true
	for i in 6: Kasse.best[i] = [2, 1]
	b = Bude.new(); add_child(b); await wait(1.5); await snap("h_palast"); b.queue_free()
	b = Bude.new(); b.bilanz = {"heil": true, "beute": 26000, "trick": 5400, "mal": 1.5, "dreh": "eis", "summe": 47100, "sterne": [true, false, true], "ziele": ["Beute heimgebracht", "Ganzer Tresor leer", "Kein Alarm"], "saecke": 3, "voll": 5, "ort": 0, "neu": true}
	add_child(b); await wait(4.6); await snap("h_bilanz"); print("Fehler: ", bad); print("ENDE")
