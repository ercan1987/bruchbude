class_name Blende
extends CanvasLayer
## Kreisblende: zu, Szene tauschen, wieder auf
static var da: Blende
var r := ColorRect.new()
var m := ShaderMaterial.new()
static func zu(tree: SceneTree, f: Callable) -> void:
	if not is_instance_valid(da): da = Blende.new(); tree.root.add_child(da)
	da._lauf(f)
func _ready() -> void:
	layer = 60; process_mode = PROCESS_MODE_ALWAYS; m.shader = load("res://shaders/blende.gdshader"); r.material = m; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(r)
func _k(v: float) -> void: m.set_shader_parameter("k", v); m.set_shader_parameter("asp", r.size.x / maxf(1, r.size.y))
func _lauf(f: Callable) -> void:
	r.visible = true; var tw := create_tween(); tw.set_ignore_time_scale(true); tw.tween_method(_k, 1.0, 0.0, .3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); await tw.finished
	_k(-.1); await get_tree().process_frame; f.call(); for i in 3: await get_tree().process_frame
	tw = create_tween(); tw.set_ignore_time_scale(true); tw.tween_method(_k, 0.0, 1.05, .5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); await tw.finished; r.visible = false
