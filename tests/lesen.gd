extends Node
## Lädt jedes Skript einzeln, damit der erste echte Schreibfehler sichtbar wird
func _ready() -> void:
	for n: String in ["kit", "sfx", "malen", "kasse", "blende", "buehne", "beute", "car", "figure", "city", "guard", "hund", "pinguin", "strauss", "schwein", "rudi", "kram", "hud", "game", "fahrt_hud", "fahrt", "bude_hud", "bude", "orte/bank", "orte/museum", "orte/villa", "orte/fabrik", "orte/zug", "orte/zoo"]: print("-- ", n); load("res://scripts/%s.gd" % n)
	print("ENDE")
