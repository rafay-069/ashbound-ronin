extends CanvasLayer

var resume_b: Button

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)
	var title_label := Label.new()
	title_label.text = "PAUSED"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 40)
	box.add_child(title_label)
	resume_b = Button.new()
	resume_b.text = "Resume"
	resume_b.pressed.connect(set_open.bind(false))
	box.add_child(resume_b)
	var restart_b := Button.new()
	restart_b.text = "Restart Level"
	restart_b.pressed.connect(restart)
	box.add_child(restart_b)
	var menu_b := Button.new()
	menu_b.text = "Quit to Menu"
	menu_b.pressed.connect(to_menu)
	box.add_child(menu_b)

func set_open(on: bool) -> void:
	visible = on
	get_tree().paused = on
	if on:
		resume_b.grab_focus()

func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func to_menu() -> void:
	get_tree().paused = false
	var current := get_tree().current_scene
	if current and current.scene_file_path == "res://boss.tscn":
		Game.boss_king_hp = -1
	get_tree().change_scene_to_file("res://menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo and (key_event.keycode == KEY_ESCAPE or key_event.keycode == KEY_P):
		set_open(not visible)
