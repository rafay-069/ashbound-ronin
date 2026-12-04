extends StaticBody2D

const BOLT_SCENE := preload("res://ebolt.tscn")
const RANGE := 430.0
const GAP := 2.3

var hp := 2
var time := 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("enemy")
	$Hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	time = randf() * GAP

func _process(delta: float) -> void:
	time += delta
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var d: Vector2 = player.global_position - global_position
	sprite.flip_h = d.x < 0.0
	if time >= GAP and d.length() < RANGE:
		time = 0.0
		fire(d)

func fire(d: Vector2) -> void:
	Sfx.play("laser")
	var bolt = BOLT_SCENE.instantiate()
	bolt.global_position = global_position + Vector2(signf(d.x) * 22.0, -6.0)
	bolt.dir = d.normalized()
	get_tree().current_scene.add_child(bolt)
	sprite.scale = Vector2(1.65, 1.35)
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2(1.5, 1.5), 0.25)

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
