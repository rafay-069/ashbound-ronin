extends CharacterBody2D

signal health_changed(hp: int, max_hp: int)
signal defeated

@export var max_hp := 75
@export var arena_left := 96.0
@export var arena_right := 1056.0

const GRAVITY := 1400.0
const WALK_SPEED := 70.0
const CHARGE_SPEED := 470.0
const SLAM_JUMP := 620.0
const ATTACKS := ["charge", "slam", "charge", "summon"]
const WAVE_SCENE := preload("res://spike_wave.tscn")
const BAT_SCENE := preload("res://bat.tscn")
const ATTACKS2 := ["charge", "slam", "charge", "slam", "summon"]

var hp := 0
var phase2 := false
var base_modulate := Color.WHITE
var dir := -1.0
var state := "waiting"
var hard_mult := 1.0
var state_time := 0.0
var next_attack := 0
var left_ground := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $Hurtbox

func _ready() -> void:
	if Game.hard_mode:
		max_hp = 99
		hard_mult = 1.25
	hp = max_hp
	if Game.boss_king_hp > 0:
		hp = mini(Game.boss_king_hp, max_hp)
		if hp * 2 <= max_hp:
			phase2 = true
			base_modulate = Color(1.3, 0.75, 0.75)
			modulate = base_modulate
	add_to_group("enemy")
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	sprite.play("idle")

func start() -> void:
	health_changed.emit(hp, max_hp)
	set_state("walk")

func angry() -> bool:
	return hp * 2 <= max_hp

func speed_mult() -> float:
	return 1.55 if angry() else 1.0

func set_state(new_state: String) -> void:
	state = new_state
	state_time = 0.0
	sprite.speed_scale = 1.0
	match new_state:
		"walk":
			sprite.play("run")
		"windup":
			sprite.play("idle")
			flash(Color(2.5, 0.6, 0.6))
		"charge":
			sprite.play("run")
			sprite.speed_scale = 2.0
		"slam":
			velocity.y = -SLAM_JUMP
			left_ground = false
			sprite.play("idle")
		"summon":
			sprite.play("hit")
			summon_bats()
		"enraged":
			sprite.play("hit")
		"recover":
			sprite.play("idle")
		"dead":
			sprite.play("death")

func face_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and absf(player.global_position.x - global_position.x) > 4.0:
		dir = signf(player.global_position.x - global_position.x)

func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, 900.0)
	state_time += delta
	match state:
		"waiting", "dead":
			velocity.x = 0.0
		"enraged":
			velocity.x = 0.0
			if state_time > 1.0:
				set_state("walk")
		"walk":
			face_player()
			velocity.x = dir * WALK_SPEED * speed_mult() * hard_mult
			if state_time > (0.83 if angry() else 1.24):
				var list: Array = ATTACKS2 if phase2 else ATTACKS
				var attack: String = list[next_attack % list.size()]
				next_attack += 1
				if attack == "charge":
					set_state("windup")
				else:
					set_state(attack)
		"windup":
			velocity.x = 0.0
			face_player()
			if state_time > (0.37 if angry() else 0.56):
				set_state("charge")
		"charge":
			velocity.x = dir * CHARGE_SPEED * speed_mult() * hard_mult
			if (is_on_wall() and state_time > 0.1) or state_time > 3.0:
				set_state("recover")
		"slam":
			velocity.x = 0.0
			if not is_on_floor():
				left_ground = true
			elif left_ground and state_time > 0.15:
				slam_land()
				set_state("recover")
		"summon":
			velocity.x = 0.0
			if state_time > 0.8:
				set_state("recover")
		"recover":
			velocity.x = 0.0
			if state_time > (0.43 if angry() else 0.64):
				set_state("walk")
	move_and_slide()
	if state != "dead":
		sprite.flip_h = dir < 0.0

func slam_land() -> void:
	Sfx.play("boom")
	spawn_waves()

	if phase2:
		get_tree().create_timer(0.28).timeout.connect(_second_waves)
		get_tree().create_timer(0.5).timeout.connect(_third_waves)

func _second_waves() -> void:
	if state != "dead":
		spawn_waves()

func _third_waves() -> void:
	if state != "dead":
		spawn_waves()

func spawn_waves() -> void:
	for side in [-1.0, 1.0]:
		var wave = WAVE_SCENE.instantiate()
		wave.direction = side
		wave.speed = 410.0 if angry() else 300.0
		wave.min_x = arena_left
		wave.max_x = arena_right
		wave.position = Vector2(global_position.x + side * 50.0, global_position.y + 54.0)
		get_parent().add_child(wave)

func summon_bats() -> void:
	var alive := get_tree().get_nodes_in_group("boss_bats").size()
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var center := player.global_position.x if player else global_position.x
	for side in [-1.0, 1.0]:
		if alive >= (5 if phase2 else 3):
			return
		var bat = BAT_SCENE.instantiate()
		bat.position = Vector2(clampf(center + side * 180.0, arena_left + 60.0, arena_right - 60.0), 200.0)
		bat.patrol_distance = 120.0
		bat.add_to_group("boss_bats")
		get_parent().get_node("Enemies").add_child(bat)
		alive += 1

func flash(color: Color) -> void:
	modulate = color
	create_tween().tween_property(self, "modulate", base_modulate, 0.25)

func take_damage(amount: int) -> void:
	if state == "waiting" or state == "dead" or state == "enraged":
		return
	hp -= amount
	Game.boss_king_hp = hp
	DmgNum.spawn(self, amount, -120.0)
	health_changed.emit(maxi(hp, 0), max_hp)
	flash(Color(3, 3, 3))
	if hp <= 0:
		die()
	elif not phase2 and hp * 2 <= max_hp:
		enter_phase2()

func enter_phase2() -> void:
	phase2 = true
	base_modulate = Color(1.3, 0.75, 0.75)
	modulate = base_modulate
	set_state("enraged")
	Sfx.play("boom")
	get_tree().call_group("game", "show_message", "THE KING FIGHTS HARDER!", 2.0)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("add_trauma"):
		player.add_trauma(0.5)

func die() -> void:
	Game.boss_king_hp = -1
	set_state("dead")
	hurtbox.set_deferred("monitoring", false)
	set_deferred("collision_layer", 0)
	Sfx.play("boom")
	for bat in get_tree().get_nodes_in_group("boss_bats"):
		bat.queue_free()
	defeated.emit()

func _on_hurtbox_body_entered(body) -> void:
	if state != "dead" and body.is_in_group("player"):
		body.die()
