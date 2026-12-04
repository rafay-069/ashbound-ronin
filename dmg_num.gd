class_name DmgNum
extends Label

const FONT := preload("res://fonts/PixelOperator8-Bold.ttf")
const MAX_ACTIVE := 24

static var pool: Array = []
static var live: Array = []

static func spawn(target: Node, amount: int, y_off := -52.0) -> void:
	if target == null or not target.is_inside_tree():
		return
	pool = pool.filter(func(l) -> bool: return is_instance_valid(l))
	live = live.filter(func(l) -> bool: return is_instance_valid(l))
	if live.size() >= MAX_ACTIVE:
		return
	var scene := target.get_tree().current_scene
	if scene == null:
		return
	var label: Label
	if pool.is_empty():
		label = Label.new()
		label.add_theme_font_override("font", FONT)
		label.add_theme_font_size_override("font_size", 17)
		label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		label.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
		label.add_theme_constant_override("outline_size", 5)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.z_index = 60
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		label = pool.pop_back()
	live.append(label)
	label.text = str(amount)
	label.modulate = Color(1, 1, 1, 1)
	label.scale = Vector2(0.6, 0.6)
	label.size = Vector2(48, 24)
	label.position = target.global_position + Vector2(-24, y_off)
	scene.add_child(label)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 36.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.25).set_delay(0.35)
	tween.chain().tween_callback(_release.bind(label))

static func _release(label: Label) -> void:
	live.erase(label)
	if is_instance_valid(label):
		if label.is_inside_tree():
			label.get_parent().remove_child(label)
		pool.append(label)
