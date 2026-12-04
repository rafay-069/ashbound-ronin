extends Area2D

const SPEED := 230.0
const LIFE := 3.0

var dir := Vector2.RIGHT
var time := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	time += delta
	if time > LIFE:
		queue_free()
		return
	position += dir * SPEED * delta

func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.die()
	queue_free()
