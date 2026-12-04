extends CharacterBody2D

@export var speed := 108.0
@export var hp := 3
@export var ledge_ahead := 16.0
@export var art_faces_right := true

const GRAVITY := 1400.0
const MAX_FALL := 900.0

var dir := -1.0

@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("enemy")
	if Game.hard_mode:
		speed *= 1.3
	$Hurtbox.body_entered.connect(_on_hurtbox_body_entered)

func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

	if is_on_floor():
		ledge_check.position.x = dir * ledge_ahead
		ledge_check.force_raycast_update()
		if is_on_wall() or not ledge_check.is_colliding():
			dir = -dir

	velocity.x = dir * speed
	move_and_slide()
	sprite.flip_h = (dir < 0.0) == art_faces_right

func take_damage(amount: int) -> void:
	hp -= amount
	DmgNum.spawn(self, amount)
	if hp <= 0:
		Sfx.play("boom")
		queue_free()
		return

	modulate = Color(3, 3, 3)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)

func _on_hurtbox_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.die()
