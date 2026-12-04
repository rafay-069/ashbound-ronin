extends Area2D

@export var power := 1150.0

@onready var pad: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body) -> void:
	if not body.is_in_group("player"):
		return
	body.velocity.y = -power
	Sfx.play("pickup")

	pad.scale = Vector2(2.0, 0.8)
	create_tween().tween_property(pad, "scale", Vector2(2, 2), 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
