extends "res://tests/bruch.gd"
## Titel, Kopfzeile und Ende in der gewählten Bildgröße
func _ready() -> void:
	await wait(.1); Game.best = {0: [2, 18000], 1: [3, 44000]}; Game.nr = 2; await neu(); await wait(2.5); await snap("t_titel")
	await tipp(g.hud._btn["ort2"].get_center()); await wait(1); print("OK     " if g.state == "spiel" else "FEHLER ", "Karte startet"); g.raise(false, Vector3.ZERO); g.hud.say("Hol dir die Beute aus der Hundehütte zurück!"); g.me.position = Vector3(12, 0, 9); await wait(1.5); await snap("t_spiel")
	g.trunk = 21000; g.finish(true); await wait(2); await snap("t_ende"); print("OK     " if g.hud._btn.has("weiter") else "FEHLER ", "Knopf weiter"); print("ENDE")
