extends Area2D

const SPARK_SCENE := preload("res://spark.tscn")

var key := ""
var t := 0.0

@onready var visual: Node2D = $Visual

func _ready() -> void:
	var root: Node = self
	while root.get_parent() and not root.has_method("level_complete"):
		root = root.get_parent()
	key = str(root.scene_file_path) + "/" + name
	if Game.has_ember(key):
		queue_free()
		return
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	t += delta
	visual.position.y = sin(t * 2.2) * 5.0
	visual.rotation = sin(t * 1.3) * 0.15

func _on_body_entered(body) -> void:
	if not body.is_in_group("player"):
		return
	if Game.collect_ember(key):
		Sfx.play("pickup")
		var spark = SPARK_SCENE.instantiate()
		spark.global_position = global_position
		get_tree().current_scene.add_child(spark)
		queue_free()
