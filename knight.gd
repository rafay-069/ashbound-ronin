extends CharacterBody2D

const GRAVITY := 1400.0
const PATROL_SPEED := 45.0
const CHASE_SPEED := 85.0
const LEAP_SPEED_X := 175.0
const LEAP_SPEED_Y := 640.0
const SPARK_SCENE := preload("res://spark.tscn")

var hp := 6
var speed_mult := 1.0
var dir := -1.0
var state := "guard"
var time := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var sword: Area2D = $Sword

func _ready() -> void:
	add_to_group("enemy")
	if Game.hard_mode:
		speed_mult = 1.3
		hp = 8
	$Hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	sword.body_entered.connect(_on_sword_body_entered)
	sword.monitoring = false
	sprite.play("idle")

func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, 900.0)
	time += delta
	sword.position.x = dir * 26.0
	var player = get_tree().get_first_node_in_group("player") as Node2D
	match state:
		"guard":
			var chasing := false
			if player and is_on_floor():
				var dx: float = player.global_position.x - global_position.x
				var dy: float = player.global_position.y - global_position.y
				if absf(dx) < 190.0 and absf(dx) > 4.0 and dy < -36.0:
					dir = 1.0 if dx > 0.0 else -1.0
					state = "leap"
					time = 0.0
					velocity.y = -LEAP_SPEED_Y
					velocity.x = dir * LEAP_SPEED_X
					sword.monitoring = true
					sprite.play("hit")
				elif absf(dx) < 260.0 and absf(dy) < 90.0:
					chasing = true
					if absf(dx) > 4.0:
						dir = 1.0 if dx > 0.0 else -1.0
			if state == "guard":
				if is_on_floor():
					ledge_check.position.x = dir * 16.0
					ledge_check.force_raycast_update()
					if is_on_wall() or not ledge_check.is_colliding():
						dir = -dir
				velocity.x = dir * (CHASE_SPEED if chasing else PATROL_SPEED) * speed_mult
				sprite.play("run")
				if player and absf(player.global_position.x - global_position.x) < 170.0 and absf(player.global_position.y - global_position.y) < 50.0:
					dir = 1.0 if player.global_position.x > global_position.x else -1.0
					state = "windup"
					time = 0.0
					velocity.x = 0.0
					sprite.play("idle")
		"leap":
			velocity.x = dir * LEAP_SPEED_X
			if is_on_floor() and time > 0.25:
				sword.monitoring = false
				state = "rest"
				time = 0.0
				velocity.x = 0.0
				sprite.play("idle")
		"windup":
			velocity.x = 0.0
			if time > 0.32:
				state = "swing"
				time = 0.0
				sword.monitoring = true
				sprite.play("hit")
		"swing":
			velocity.x = 0.0
			if time > 0.45:
				sword.monitoring = false
				state = "rest"
				time = 0.0
		"rest":
			velocity.x = 0.0
			sprite.play("idle")
			if time > 0.6:
				state = "guard"
	move_and_slide()
	sprite.flip_h = dir < 0.0

func take_damage(amount: int) -> void:
	if state == "guard" or state == "windup" or state == "leap":
		Sfx.play("hit")
		var spark = SPARK_SCENE.instantiate()
		spark.global_position = global_position + Vector2(dir * 16.0, -6)
		get_tree().current_scene.add_child(spark)
		return
	hp -= amount
	DmgNum.spawn(self, amount)
	modulate = Color(3, 3, 3)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.2)
	if hp <= 0:
		Sfx.play("boom")
		queue_free()

func _on_hurtbox_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.die()

func _on_sword_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.die()
