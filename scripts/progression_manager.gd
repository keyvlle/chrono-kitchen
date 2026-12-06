extends Node

const SAVE_PATH = "user://chrono_kitchen_save.cfg"
const CURRENT_SAVE_VERSION = 1

var save_version: int = CURRENT_SAVE_VERSION
var highest_unlocked_level: int = 1
var completed_levels: Array[String] = []
var best_qualities: Dictionary = {} # level_id (String) -> int
var game_completed: bool = false
var intro_completed: bool = false

func _ready():
	load_progression()

func reset_to_defaults():
	save_version = CURRENT_SAVE_VERSION
	highest_unlocked_level = 1
	completed_levels = []
	best_qualities = {}
	game_completed = false
	intro_completed = false

func reset_progression_confirmed() -> bool:
	# Reset only progression. The story intro is a one-time onboarding choice.
	var previous = {
		"save_version": save_version,
		"highest_unlocked_level": highest_unlocked_level,
		"completed_levels": completed_levels.duplicate(),
		"best_qualities": best_qualities.duplicate(true),
		"game_completed": game_completed,
		"intro_completed": intro_completed
	}
	reset_to_defaults()
	intro_completed = previous["intro_completed"]
	if save_progression():
		return true
	save_version = previous["save_version"]
	highest_unlocked_level = previous["highest_unlocked_level"]
	completed_levels = previous["completed_levels"]
	best_qualities = previous["best_qualities"]
	game_completed = previous["game_completed"]
	intro_completed = previous["intro_completed"]
	return false

func load_progression() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		reset_to_defaults()
		return false

	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	if err != OK:
		push_warning("Failed to parse save file or save file corrupted. Keeping current/default data.")
		return false

	# Safely read version
	var file_version = config.get_value("meta", "version", 1)
	if typeof(file_version) != TYPE_INT:
		file_version = 1
	save_version = file_version

	# Safely read highest unlocked level
	var highest = config.get_value("progress", "highest_unlocked_level", 1)
	if typeof(highest) == TYPE_INT and highest >= 1 and highest <= 3:
		highest_unlocked_level = highest
	else:
		highest_unlocked_level = 1

	# Safely read completed levels
	var completed = config.get_value("progress", "completed_levels", [])
	completed_levels.clear()
	if typeof(completed) == TYPE_ARRAY:
		for item in completed:
			if typeof(item) == TYPE_STRING:
				completed_levels.append(item)

	# Safely read best qualities
	var qualities = config.get_value("progress", "best_qualities", {})
	best_qualities.clear()
	if typeof(qualities) == TYPE_DICTIONARY:
		for k in qualities.keys():
			var val = qualities[k]
			if typeof(val) == TYPE_INT or typeof(val) == TYPE_FLOAT:
				best_qualities[str(k)] = int(val)

	game_completed = bool(config.get_value("progress", "game_completed", false))
	intro_completed = bool(config.get_value("progress", "intro_completed", false))

	# Ensure consistency: if level 3 completed, game_completed must be true
	if "level_03" in completed_levels:
		game_completed = true

	# Ensure highest_unlocked_level is consistent with completed_levels
	if "level_02" in completed_levels:
		highest_unlocked_level = max(highest_unlocked_level, 3)
	elif "level_01" in completed_levels:
		highest_unlocked_level = max(highest_unlocked_level, 2)

	return true

func save_progression() -> bool:
	var config = ConfigFile.new()
	config.set_value("meta", "version", CURRENT_SAVE_VERSION)
	config.set_value("progress", "highest_unlocked_level", highest_unlocked_level)
	config.set_value("progress", "completed_levels", completed_levels)
	config.set_value("progress", "best_qualities", best_qualities)
	config.set_value("progress", "game_completed", game_completed)
	config.set_value("progress", "intro_completed", intro_completed)

	var temp_path = SAVE_PATH + ".tmp"
	var err = config.save(temp_path)
	if err != OK:
		push_error("Failed to stage progression save at " + temp_path)
		return false
	var target_absolute = ProjectSettings.globalize_path(SAVE_PATH)
	var temp_absolute = ProjectSettings.globalize_path(temp_path)
	var backup_absolute = ProjectSettings.globalize_path(SAVE_PATH + ".bak_p21_" + str(Time.get_ticks_usec()))
	var had_existing_save = FileAccess.file_exists(SAVE_PATH)
	if had_existing_save and DirAccess.rename_absolute(target_absolute, backup_absolute) != OK:
		push_error("Could not preserve the previous progression save before replacing it.")
		return false
	if DirAccess.rename_absolute(temp_absolute, target_absolute) != OK:
		if had_existing_save:
			DirAccess.rename_absolute(backup_absolute, target_absolute)
		push_error("Could not safely install the staged progression save.")
		return false
	return true

func is_level_unlocked(level_index: int) -> bool:
	if level_index == 1:
		return true
	return level_index <= highest_unlocked_level

func is_level_completed(level_id: String) -> bool:
	return level_id in completed_levels

func get_best_quality(level_id: String) -> int:
	if level_id in best_qualities:
		return best_qualities[level_id]
	return 0

func record_level_completion(level_id: String, quality: int):
	# Update best quality (never lower it)
	var current_best = get_best_quality(level_id)
	if quality > current_best:
		best_qualities[level_id] = quality

	# Add to completed list
	if not (level_id in completed_levels):
		completed_levels.append(level_id)

	# Unlock progression
	if level_id == "level_01":
		highest_unlocked_level = max(highest_unlocked_level, 2)
	elif level_id == "level_02":
		highest_unlocked_level = max(highest_unlocked_level, 3)
	elif level_id == "level_03":
		game_completed = true

	save_progression()

func mark_intro_completed():
	intro_completed = true
	save_progression()
