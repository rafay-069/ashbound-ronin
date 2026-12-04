extends Control

const FIRST_SCENE := "res://intro.tscn"
const LEVEL_SCENES := ["res://main.tscn", "res://level_2.tscn", "res://level_3.tscn", "res://level_4.tscn", "res://level_5.tscn", "res://level_6.tscn", "res://boss.tscn"]
const SKY_WIDTH := 1280.0
const SKY_SPEED := 14.0

@onready var main_buttons: Control = $MainButtons
@onready var settings_panel: Control = $SettingsPanel
@onready var levels_panel: Control = $LevelsPanel
@onready var play_button: Button = $MainButtons/Play
@onready var music_slider: HSlider = $SettingsPanel/Box/MusicSlider
@onready var sfx_slider: HSlider = $SettingsPanel/Box/SfxSlider
@onready var fullscreen_check: CheckButton = $SettingsPanel/Box/Fullscreen
@onready var title: Control = $Title
@onready var sky: TextureRect = $Sky
@onready var fade: ColorRect = $Fade
@onready var login_panel: PanelContainer = $LoginPanel
@onready var login_header: Label = $LoginPanel/Box/Header
@onready var profile_select: OptionButton = $LoginPanel/Box/ProfileRow/ProfileSelect
@onready var name_edit: LineEdit = $LoginPanel/Box/NameEdit
@onready var pass_edit: LineEdit = $LoginPanel/Box/PassEdit
@onready var login_msg: Label = $LoginPanel/Box/Msg
@onready var login_hint: Label = $LoginPanel/Box/Hint
@onready var ronin: AnimatedSprite2D = $Ronin
@onready var ball: Sprite2D = $Ball

var time := 0.0
var leaving := false
var hard_b: CheckButton
var player_label: Label

func _ready() -> void:
	play_button.pressed.connect(play)
	$MainButtons/Levels.pressed.connect(open_levels)
	$LevelsPanel/Box/Back.pressed.connect(close_levels)
	for i in range(1, 8):
		var b: Button = $LevelsPanel/Box.get_node("Level" + str(i))
		b.pressed.connect(goto_level.bind(i))
	$MainButtons/Settings.pressed.connect(open_settings)
	$MainButtons/Quit.pressed.connect(get_tree().quit)
	$SettingsPanel/Box/Back.pressed.connect(close_settings)

	music_slider.value = Sfx.music_volume * 100.0
	sfx_slider.value = Sfx.sfx_volume * 100.0
	fullscreen_check.button_pressed = Sfx.fullscreen
	music_slider.value_changed.connect(func(v: float): Sfx.set_music_volume(v / 100.0))
	sfx_slider.value_changed.connect(func(v: float): Sfx.set_sfx_volume(v / 100.0))
	sfx_slider.drag_ended.connect(func(_changed: bool): Sfx.play("pickup"))
	fullscreen_check.toggled.connect(Sfx.set_fullscreen)

	for b in [play_button, $MainButtons/Levels, $MainButtons/Settings, $MainButtons/Quit, $SettingsPanel/Box/Back]:
		b.focus_entered.connect(Sfx.play.bind("text"))
		b.mouse_entered.connect(b.grab_focus)

	settings_panel.hide()
	levels_panel.hide()
	hard_b = CheckButton.new()
	hard_b.text = "Hard Mode"
	hard_b.custom_minimum_size = Vector2(0, 40)
	hard_b.button_pressed = Game.hard_mode
	hard_b.disabled = not Game.results.has(7)
	if hard_b.disabled:
		hard_b.text = "Hard Mode (beat the King to unlock)"
	hard_b.toggled.connect(func(on: bool): Game.hard_mode = on; Game.save_progress())
	$MainButtons.add_child(hard_b)
	var player_row := HBoxContainer.new()
	player_row.alignment = BoxContainer.ALIGNMENT_CENTER
	player_row.add_theme_constant_override("separation", 10)
	player_label = Label.new()
	player_label.add_theme_font_size_override("font_size", 20)
	player_label.add_theme_color_override("font_color", Color(1, 0.9, 0.7))
	var switch_b := Button.new()
	switch_b.text = "Switch Player"
	switch_b.custom_minimum_size = Vector2(0, 40)
	switch_b.pressed.connect(on_switch_pressed)
	player_row.add_child(player_label)
	player_row.add_child(switch_b)
	$MainButtons.add_child(player_row)
	play_button.grab_focus.call_deferred()

	fade.color.a = 1.0
	create_tween().tween_property(fade, "color:a", 0.0, 0.6)
	var float_tween := create_tween().set_loops()
	float_tween.tween_property(title, "position:y", title.position.y - 8.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	float_tween.tween_property(title, "position:y", title.position.y, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var glow := create_tween().set_loops()
	glow.tween_property(title, "modulate", Color(1.12, 1.08, 1.0), 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	glow.tween_property(title, "modulate", Color.WHITE, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var motes := CPUParticles2D.new()
	motes.name = "EmberMotes"
	motes.amount = 26
	motes.lifetime = 7.0
	motes.preprocess = 7.0
	motes.position = Vector2(size.x * 0.5, size.y + 20.0)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(size.x * 0.55, 30)
	motes.direction = Vector2(0, -1)
	motes.spread = 24.0
	motes.gravity = Vector2(0, -12)
	motes.initial_velocity_min = 14.0
	motes.initial_velocity_max = 34.0
	motes.scale_amount_min = 0.14
	motes.scale_amount_max = 0.3
	motes.color = Color(1.0, 0.62, 0.25, 0.55)
	motes.texture = load("res://sprites/puff.png")
	add_child(motes)
	move_child(motes, 2)

	$LoginPanel/Box/BtnRow/LoginBtn.pressed.connect(on_login_pressed)
	$LoginPanel/Box/BtnRow/CreateBtn.pressed.connect(on_create_pressed)
	profile_select.item_selected.connect(on_profile_selected)
	pass_edit.text_submitted.connect(func(_t: String): on_login_pressed())
	name_edit.text_submitted.connect(func(_t: String): pass_edit.grab_focus())
	var bob := create_tween().set_loops()
	bob.tween_property(ronin, "position:y", ronin.position.y - 9.0, 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(ronin, "position:y", ronin.position.y, 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var bounce := create_tween().set_loops()
	bounce.tween_property(ball, "position:y", ball.position.y - 30.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	bounce.tween_property(ball, "position:y", ball.position.y, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	refresh_auth()

func _process(delta: float) -> void:
	time += delta
	sky.position.x = -fposmod(time * SKY_SPEED, SKY_WIDTH)

func play() -> void:
	if leaving:
		return
	leaving = true
	Sfx.play("pickup")
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.4)
	tween.tween_callback(get_tree().change_scene_to_file.bind(FIRST_SCENE))

func open_levels() -> void:
	main_buttons.hide()
	levels_panel.show()
	for i in range(1, 8):
		var b: Button = $LevelsPanel/Box.get_node("Level" + str(i))
		b.disabled = i > 1 and not Game.results.has(i - 1)
		b.text = str(b.get_meta("base"))
		if Game.results.has(i):
			b.text += "  [%d/3 stars]" % int(Game.results[i]["stars"])
		if i <= 6:
			b.text += "  (Embers %d/3)" % Game.embers_in_level(LEVEL_SCENES[i - 1])
	$LevelsPanel/Box/Level1.grab_focus()

func close_levels() -> void:
	levels_panel.hide()
	main_buttons.show()
	play_button.grab_focus()

func goto_level(i: int) -> void:
	if leaving:
		return
	leaving = true
	Sfx.play("pickup")
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.4)
	tween.tween_callback(get_tree().change_scene_to_file.bind(LEVEL_SCENES[i - 1]))

func open_settings() -> void:
	main_buttons.hide()
	settings_panel.show()
	music_slider.grab_focus()

func close_settings() -> void:
	Sfx.save_settings()
	settings_panel.hide()
	main_buttons.show()
	play_button.grab_focus()

func refresh_auth() -> void:
	var logged := Game.current_player != ""
	login_panel.visible = not logged
	if logged:
		main_buttons.show()
		player_label.text = "Playing as: " + Game.current_player
		hard_b.button_pressed = Game.hard_mode
		hard_b.disabled = not Game.results.has(7)
		hard_b.text = "Hard Mode (beat the King to unlock)" if hard_b.disabled else "Hard Mode"
		play_button.grab_focus.call_deferred()
		return
	main_buttons.hide()
	settings_panel.hide()
	levels_panel.hide()
	profile_select.clear()
	for n in Game.player_names:
		profile_select.add_item(str(n))
	login_msg.text = ""
	pass_edit.text = ""
	if Game.player_names.is_empty():
		login_header.text = "Create Your Account"
		login_hint.text = "First time here - make your player profile. Your stars, embers and times are saved per player."
		profile_select.disabled = true
	else:
		login_header.text = "Player Login"
		login_hint.text = "Pick your player and log in - or type a new name and create an account."
		profile_select.disabled = false
		if profile_select.item_count > 0:
			profile_select.select(0)
			name_edit.text = profile_select.get_item_text(0)
	name_edit.grab_focus.call_deferred()

func on_profile_selected(index: int) -> void:
	name_edit.text = profile_select.get_item_text(index)
	pass_edit.grab_focus()

func on_login_pressed() -> void:
	var player := name_edit.text.strip_edges()
	var err := Game.login(player, pass_edit.text)
	if err == "NO_SUCH_PLAYER":
		login_msg.text = "No player named \"%s\" yet - tap Create Account to make it." % player
		return
	if err != "":
		login_msg.text = err
		return
	Sfx.play("pickup")
	refresh_auth()

func on_create_pressed() -> void:
	var err := Game.create_profile(name_edit.text, pass_edit.text)
	if err != "":
		login_msg.text = err
		return
	Sfx.play("pickup")
	refresh_auth()

func on_switch_pressed() -> void:
	Game.logout()
	Sfx.play("text")
	refresh_auth()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if settings_panel.visible:
			close_settings()
			get_viewport().set_input_as_handled()
		elif levels_panel.visible:
			close_levels()
			get_viewport().set_input_as_handled()
