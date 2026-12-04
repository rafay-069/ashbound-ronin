extends Area2D

const SPARK_SCENE := preload("res://spark.tscn")

@export var partner: NodePath
@export var tint := Color(1.0, 0.55, 0.15)
@export var receive_only := false

const CLEAR_DISTANCE := 90.0

var latched := false

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("portal")
	sprite.modulate = tint

	var sparkles = get_node_or_null("Sparkles")
	if sparkles:
		sparkles.modulate = tint
	body_entered.connect(_on_body_entered)

	var pulse := create_tween().set_loops()
	pulse.tween_property(sprite, "scale", sprite.scale * 1.12, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(sprite, "scale", sprite.scale, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _process(delta: float) -> void:
	sprite.rotation += delta * 1.5
	if latched:
		var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
		if player and player.is_on_floor() and global_position.distance_to(player.global_position) > CLEAR_DISTANCE:
			latched = false

func _on_body_entered(body) -> void:
	if not body.is_in_group("player"):
		return
	if latched:
		return
	if receive_only:
		return
	var other := get_node_or_null(partner)
	if other == null or other == self:
		return
	latched = true
	other.latched = true
	body.global_position = other.global_position
	Sfx.play("pickup")
	if body.has_method("add_trauma"):
		body.add_trauma(0.12)
	var spark = SPARK_SCENE.instantiate()
	spark.global_position = other.global_position
	get_tree().current_scene.add_child(spark)
	other.arrive_flash()

func arrive_flash() -> void:
	var flash := create_tween()
	sprite.modulate = Color(3, 3, 3)
	flash.tween_property(sprite, "modulate", tint, 0.35)
