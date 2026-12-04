extends "res://main.gd"

const FIGHT_DELAY := 2.0

@onready var king = $King
@onready var boss_bar: Control = $UI/BossBar
@onready var health: ProgressBar = $UI/BossBar/Health

var boss_name: Label
var knight_name: Label
var hearts_bar: HeartsBar

func _ready() -> void:
	super()
	var player = $Player
	player.boss_hearts = 3
	player.boss_max_hearts = 3
	player.hearts_changed.connect(_on_player_hearts)
	hearts_bar = HeartsBar.new()
	hearts_bar.position = Vector2(14, 10)
	hearts_bar.size = Vector2(150, 36)
	hearts_bar.total = 3
	hearts_bar.left = 3
	$UI.add_child(hearts_bar)
	Sfx.set_track("bows")
	show_message("THE KING\nSlash him to break the curse!", 3.0)
	boss_bar.hide()
	boss_name = Label.new()
	boss_name.text = "THE KING"
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name.add_theme_font_size_override("font_size", 22)
	boss_name.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_name.offset_left = -100
	boss_name.offset_right = 100
	boss_name.offset_top = 8
	boss_name.hide()
	$UI.add_child(boss_name)
	knight_name = Label.new()
	knight_name.text = "THE RONIN"
	knight_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	knight_name.add_theme_font_size_override("font_size", 16)
	knight_name.add_theme_color_override("font_color", Color(0.85, 0.9, 0.98))
	knight_name.set_anchors_preset(Control.PRESET_CENTER_TOP)
	knight_name.offset_left = -140
	knight_name.offset_right = 140
	knight_name.offset_top = 38
	knight_name.hide()
	$UI.add_child(knight_name)
	king.health_changed.connect(_on_king_health)
	king.defeated.connect(_on_king_defeated)
	get_tree().create_timer(FIGHT_DELAY).timeout.connect(start_fight)

func start_fight() -> void:
	boss_bar.show()
	boss_name.show()
	king.start()
	var player = $Player
	if player and player.has_method("become_knight"):
		player.become_knight()
	knight_name.show()
	get_tree().create_timer(3.0).timeout.connect(knight_name.hide)
	if Game.total_embers() >= 18:
		show_message("Ember Blast ready - right-click when charged!", 3.0)

func _on_player_hearts(current: int, _maximum: int) -> void:
	if hearts_bar:
		hearts_bar.set_left(current)

func _on_king_health(hp: int, max_hp: int) -> void:
	health.max_value = max_hp
	health.value = hp

func _on_king_defeated() -> void:
	var par: float = PARS.get(level_number, 60.0)
	var stars := 1
	if Game.run_time <= par:
		stars = 3
	elif Game.run_time <= par * 1.7:
		stars = 2
	Game.record_result(level_number, Game.run_time, stars)
	Game.clear_checkpoint(scene_file_path)
	show_message("The King is defeated!", 3.0)
	go_to_next_scene(2.5)

class HeartsBar:
	extends Control
	var total := 3
	var left := 3

	func set_left(n: int) -> void:
		left = n
		queue_redraw()

	func _draw() -> void:
		for i in total:
			var cx := 18.0 + i * 34.0
			var col := Color(1, 0.25, 0.32) if i < left else Color(0.3, 0.22, 0.25, 0.55)
			draw_circle(Vector2(cx - 6, 13), 7, col)
			draw_circle(Vector2(cx + 6, 13), 7, col)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 12.5, 15), Vector2(cx + 12.5, 15), Vector2(cx, 32)]), col)
