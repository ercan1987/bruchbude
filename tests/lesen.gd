extends Node
## Lädt jedes Skript einzeln, damit der erste echte Schreibfehler sichtbar wird
func _ready() -> void:
	for n: String in ["game", "kit", "sfx", "car", "figure", "city", "guard", "hund", "hud", "orte/bank", "orte/museum", "orte/villa", "orte/fabrik", "orte/zug"]: print("-- ", n); load("res://scripts/%s.gd" % n)
	print("ENDE")
