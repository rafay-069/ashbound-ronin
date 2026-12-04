extends StaticBody2D

const SPARK_SCENE := preload("res://spark.tscn")

var hp := 3

@onready var cracks: Sprite2D = $Cracks

func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		Sfx.play("boom")
		var spark = SPARK_SCENE.instantiate()
		spark.global_position = global_position
		get_tree().current_scene.add_child(spark)
		queue_free()
	else:
		cracks.modulate.a = 0.65 if hp == 2 else 1.0
		Sfx.play("hit")
