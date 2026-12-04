extends Area2D

var key := ""

@onready var flag: Sprite2D = $Sprite2D

func _ready() -> void:
	var root: Node = self
	while root.get_parent() and not root.has_method("level_complete"):
		root = root.get_parent()
	key = str(root.scene_file_path)

	set_lit(Game.checkpoint_for(key) == global_position)
	body_entered.connect(_on_body_entered)

func set_lit(on: bool) -> void:
	flag.modulate = Color(1, 1, 1) if on else Color(0.45, 0.45, 0.5)

func _on_body_entered(body) -> void:
	if not body.is_in_group("player"):
		return
	if Game.checkpoint_for(key) != global_position:
		Game.set_checkpoint(key, global_position)
		Sfx.play("pickup")
	set_lit(true)
