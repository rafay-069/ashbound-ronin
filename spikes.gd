extends Area2D

@export var counts_as_hit := true

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.die(counts_as_hit)
