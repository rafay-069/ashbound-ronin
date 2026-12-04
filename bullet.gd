extends CharacterBody2D

const SPARK_SCENE := preload("res://spark.tscn")
const SPEED := 500.0
const LIFETIME := 3.0

var direction := Vector2.RIGHT
var bounces_left := 3
var age := 0.0
var damage := 1
var speed := SPEED
var piercing := false
var hit_ids := {}

func _ready() -> void:
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	age += delta
	if age > LIFETIME:
		queue_free()
		return

	var hit := move_and_collide(direction * speed * delta)
	if hit == null:
		return

	var other := hit.get_collider() as Node
	if other and other.has_method("take_damage"):
		var oid := other.get_instance_id()
		if piercing and hit_ids.has(oid):
			global_position += direction * speed * delta
			return
		hit_ids[oid] = true
		other.call("take_damage", damage)

		var spark = SPARK_SCENE.instantiate()
		spark.global_position = global_position
		get_tree().current_scene.add_child(spark)
		if piercing:
			return
		queue_free()
		return

	direction = direction.bounce(hit.get_normal())
	rotation = direction.angle()
	bounces_left -= 1
	if bounces_left < 0:
		queue_free()
