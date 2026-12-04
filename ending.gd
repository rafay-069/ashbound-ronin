extends "res://intro.gd"

const ENDING := "The King is defeated.\n\n" \
	+ "The curse fades... your arms and legs come back...\n" \
	+ "...and you are human again.\n\n" \
	+ "You really did\n" \
	+ "[b][color=#ffd54a]bounce back[/color][/b]."

func _init() -> void:
	story_text = ENDING
	next_scene = "res://menu.tscn"
	morph_word = "human again"
	reverse = true
