extends Node2D

@export var level_number := 1
@export var next_scene := "res://level_2.tscn"
@export var level_name := ""

const LEVEL_COUNT := 7
const SKY_WIDTH := 1280.0
const SKY_SCROLL := 0.3

@onready var message: Label = $UI/Message
@onready var timer_label: Label = get_node_or_null("UI/TimerLabel")
@onready var ember_label: Label = get_node_or_null("UI/EmberLabel")
@onready var sky: TextureRect = get_node_or_null("Background/Sky")
@onready var level: TileMapLayer = $Level
@onready var fade: ColorRect = get_node_or_null("UI/Fade")
@onready var key_icon: Node2D = get_node_or_null("UI/KeyIcon")

const FADE_TIME := 0.4
const PARS := {1: 50.0, 2: 55.0, 3: 65.0, 4: 60.0, 5: 70.0, 6: 65.0, 7: 120.0}
const PAN_TIME := 0.8
const SHOW_KEY_TIME := 1.4

var message_tween: Tween

func _ready() -> void:
	add_to_group("game")
	Game.begin_level(scene_file_path)
	apply_checkpoint()
	set_music()

	if has_node("Darkness"):
		$Player.light.energy = 1.25
	fit_camera_to_level()
	show_message("Level %d of %d: %s\nReach the door at the far end!" % [level_number, LEVEL_COUNT, level_name], 3.5)
	if key_icon:
		key_icon.hide()

	if fade:
		fade.color.a = 1.0
		create_tween().tween_property(fade, "color:a", 0.0, FADE_TIME)
	var pm = preload("res://pause_menu.gd").new()
	add_child(pm)

func apply_checkpoint() -> void:
	var cp := Game.checkpoint_for(scene_file_path)
	if cp != Vector2.ZERO:
		$Player.global_position = cp

func set_music() -> void:
	var track := "strings"
	if level_number >= 5:
		track = "bows"
	Sfx.set_track(track)

func format_time(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]

func fit_camera_to_level() -> void:
	var cam: Camera2D = $Player/Camera2D
	var cell := Vector2(level.tile_set.tile_size) * level.scale
	var used := level.get_used_rect()
	cam.limit_left = int(used.position.x * cell.x)
	cam.limit_top = int(used.position.y * cell.y)
	cam.limit_right = int(used.end.x * cell.x)
	cam.limit_bottom = int(used.end.y * cell.y)

func show_message(text: String, seconds: float = 2.5) -> void:
	message.text = text
	message.show()
	if message_tween:
		message_tween.kill()
	message_tween = create_tween()
	message_tween.tween_interval(seconds)
	message_tween.tween_callback(message.hide)

func spawn_key() -> void:
	var key = get_node_or_null("Key")
	if key == null:
		return
	var player = $Player
	var cam: Camera2D = player.get_node("Camera2D")
	player.freeze(true)
	$Enemies.process_mode = Node.PROCESS_MODE_DISABLED
	show_message("A key appeared! Grab it on your way back.", 4.0)
	var start := cam.global_position
	cam.top_level = true
	cam.global_position = start
	var tween := create_tween()
	tween.tween_property(cam, "global_position", key.global_position, PAN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(key.appear)
	tween.tween_interval(SHOW_KEY_TIME)
	tween.tween_property(cam, "global_position", player.global_position, PAN_TIME * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(end_key_cutscene)

func end_key_cutscene() -> void:
	var player = $Player
	var cam: Camera2D = player.get_node("Camera2D")
	cam.top_level = false
	cam.position = Vector2.ZERO
	player.freeze(false)
	$Enemies.process_mode = Node.PROCESS_MODE_INHERIT

func key_collected() -> void:
	show_message("Got the key! Big-bounce (S) up to the locked gate.", 3.5)
	if key_icon:
		key_icon.show()
		key_icon.scale = Vector2.ZERO
		create_tween().tween_property(key_icon, "scale", Vector2(3, 3), 0.4).set_delay(0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func level_complete() -> void:
	var par: float = PARS.get(level_number, 60.0)
	var stars := 1
	if Game.run_time <= par:
		stars = 3
	elif Game.run_time <= par * 1.7:
		stars = 2
	Game.record_result(level_number, Game.run_time, stars)
	Game.clear_checkpoint(scene_file_path)
	if next_scene.ends_with("boss.tscn"):
		show_message("The King awaits...", 2.0)
		go_to_next_scene(0.5)
	else:
		show_message("Room clear! Time %s - Stars: %d/3 - Deaths: %d" % [format_time(Game.run_time), stars, Game.run_deaths], 2.2)
		go_to_next_scene(2.2)

func go_to_next_scene(delay: float) -> void:
	var tween := create_tween()
	tween.tween_interval(delay)
	if fade:
		tween.tween_property(fade, "color:a", 1.0, FADE_TIME)
	tween.tween_callback(get_tree().change_scene_to_file.bind(next_scene))

func _process(delta: float) -> void:
	Game.run_time += delta
	if timer_label:
		timer_label.text = format_time(Game.run_time)
		var par2: float = PARS.get(level_number, 60.0)
		if Game.run_time <= par2:
			timer_label.modulate = Color(0.55, 1.0, 0.6)
		elif Game.run_time <= par2 * 1.7:
			timer_label.modulate = Color(1.0, 0.9, 0.5)
		else:
			timer_label.modulate = Color(1.0, 0.55, 0.5)
	if ember_label:
		ember_label.text = "Embers: %d/3" % Game.embers_in_level(scene_file_path)

	var cam := get_viewport().get_camera_2d()
	if cam and sky:
		sky.position.x = -fposmod(cam.get_screen_center_position().x * SKY_SCROLL, SKY_WIDTH)

func _unhandled_input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo and key_event.keycode == KEY_R:
		get_tree().reload_current_scene()
