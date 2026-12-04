extends Area2D

@export var range_px := 56.0
@export var speed := 1.6

var start_x := 0.0
var t := 0.0

func _ready() -> void:
	start_x = position.x
	t = randf() * TAU
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	t += delta
	position.x = start_x + sin(t * speed) * range_px

func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.die(true)
