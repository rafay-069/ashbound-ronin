extends Node

var collected := {}
var run_time := 0.0
var run_deaths := 0
var current_level := ""
var results := {}
var checkpoints := {}
var hard_mode := false
var boss_king_hp := -1

var current_player := ""
var player_names: Array = []
var pass_hashes := {}
var unclaimed := {}

const SAVE_PATH := "user://progress.cfg"
const PROFILES_PATH := "user://profiles.cfg"

func _ready() -> void:
	load_profiles()

func profile_file(player: String) -> String:
	return "user://progress_" + player.to_lower().validate_filename() + ".cfg"

func pass_hash(player: String, password: String) -> int:
	return (player.to_lower() + "::" + password).hash()

func load_profiles() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PROFILES_PATH) == OK:
		player_names = cfg.get_value("meta", "names", [])
		pass_hashes = cfg.get_value("auth", "hashes", {})
		unclaimed = cfg.get_value("auth", "unclaimed", {})
		return
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var legacy := ConfigFile.new()
	if legacy.load(SAVE_PATH) != OK:
		return
	var embers: Array = legacy.get_value("progress", "embers", [])
	var saved_results: Dictionary = legacy.get_value("progress", "results", {})
	if embers.is_empty() and saved_results.is_empty():
		return
	player_names = ["Player 1"]
	unclaimed["Player 1"] = true
	for k in embers:
		if not str(k).begins_with("res://level_7.tscn"):
			collected[k] = true
	hard_mode = legacy.get_value("progress", "hard_mode", false)
	for k in saved_results.keys():
		var n := int(k)
		if n == 8:
			n = 7
		elif n < 1 or n > 6:
			continue
		results[n] = {"time": saved_results[k][0], "stars": saved_results[k][1]}
	current_player = "Player 1"
	save_progress()
	current_player = ""
	collected = {}
	results = {}
	hard_mode = false
	save_profiles()

func save_profiles() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "names", player_names)
	cfg.set_value("auth", "hashes", pass_hashes)
	cfg.set_value("auth", "unclaimed", unclaimed)
	cfg.save(PROFILES_PATH)

func create_profile(player: String, password: String) -> String:
	player = player.strip_edges()
	if player.length() < 2 or player.length() > 16:
		return "Name needs 2 to 16 characters."
	if password.length() < 3:
		return "Password needs at least 3 characters."
	for n in player_names:
		if str(n).to_lower() == player.to_lower():
			return "That name is taken - log in instead."
	var file := profile_file(player)
	for n in player_names:
		if profile_file(str(n)) == file:
			return "That name is too close to another player."
	player_names.append(player)
	pass_hashes[player] = pass_hash(player, password)
	save_profiles()
	current_player = player
	collected = {}
	results = {}
	hard_mode = false
	save_progress()
	return ""

func login(player: String, password: String) -> String:
	player = player.strip_edges()
	var found := ""
	for n in player_names:
		if str(n).to_lower() == player.to_lower():
			found = str(n)
	if found == "":
		return "NO_SUCH_PLAYER"
	if unclaimed.has(found):
		if password.length() < 3:
			return "Set a password (3+ characters) to claim this player."
		pass_hashes[found] = pass_hash(found, password)
		unclaimed.erase(found)
		save_profiles()
		current_player = found
		load_progress()
		return ""
	if int(pass_hashes.get(found, -1)) != pass_hash(found, password):
		return "Wrong password."
	current_player = found
	load_progress()
	return ""

func logout() -> void:
	current_player = ""
	collected = {}
	results = {}
	hard_mode = false

func set_checkpoint(path: String, pos: Vector2) -> void:
	checkpoints[path] = pos

func checkpoint_for(path: String) -> Vector2:
	return checkpoints.get(path, Vector2.ZERO)

func clear_checkpoint(path: String) -> void:
	checkpoints.erase(path)

func save_progress() -> void:
	if current_player == "":
		return
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "embers", collected.keys())
	var saved := {}
	for k in results.keys():
		saved[str(k)] = [results[k]["time"], results[k]["stars"]]
	cfg.set_value("progress", "results", saved)
	cfg.set_value("progress", "hard_mode", hard_mode)
	cfg.set_value("progress", "version", 2)
	cfg.save(profile_file(current_player))

func load_progress() -> void:
	collected = {}
	results = {}
	hard_mode = false
	if current_player == "":
		return
	var cfg := ConfigFile.new()
	if cfg.load(profile_file(current_player)) != OK:
		return
	for k in cfg.get_value("progress", "embers", []):
		if not str(k).begins_with("res://level_7.tscn"):
			collected[k] = true
	hard_mode = cfg.get_value("progress", "hard_mode", false)
	var version: int = cfg.get_value("progress", "version", 1)
	var saved: Dictionary = cfg.get_value("progress", "results", {})
	for k in saved.keys():
		var n := int(k)
		if version < 2:
			if n == 8:
				n = 7
			elif n < 1 or n > 6:
				continue
		elif n < 1 or n > 7:
			continue
		results[n] = {"time": saved[k][0], "stars": saved[k][1]}

func begin_level(path: String) -> void:
	if current_level != path:
		if path != "res://boss.tscn":
			boss_king_hp = -1
		current_level = path
		run_time = 0.0
		run_deaths = 0

func register_death() -> void:
	run_deaths += 1

func collect_ember(key: String) -> bool:
	if collected.has(key):
		return false
	collected[key] = true
	save_progress()
	return true

func has_ember(key: String) -> bool:
	return collected.has(key)

func embers_in_level(path: String) -> int:
	var n := 0
	for k in collected.keys():
		if k.begins_with(path):
			n += 1
	return n

func total_embers() -> int:
	return collected.size()

func record_result(level_number: int, time: float, stars: int) -> void:
	var prev = results.get(level_number, null)
	if prev == null or stars > prev["stars"] or (stars == prev["stars"] and time < prev["time"]):
		results[level_number] = {"time": time, "stars": stars}
		save_progress()
