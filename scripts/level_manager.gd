extends Node

const LevelConfigClass = preload("res://scripts/level_config.gd")

var levels: Dictionary = {}
var current_level_id: String = "level_01"

func _ready():
	_init_levels()

func _init_levels():
	# Level 1: The First Harvest
	var l1 = LevelConfigClass.new()
	l1.id = "level_01"
	l1.display_name = "LEVEL 1 | FIRST HARVEST"
	l1.difficulty = "Easy"
	l1.description = "Learn ingredient aging and phase timing with Radish. Cook at MATURE for 100 quality."
	l1.recipe_id = "RECIPE_001"
	l1.initial_chrono_energy = 3
	l1.limited_resources = false
	l1.allow_recipe_switch = false
	l1.tutorial_enabled = true
	levels["level_01"] = l1

	# Level 2: Double Harvest
	var l2 = LevelConfigClass.new()
	l2.id = "level_02"
	l2.display_name = "LEVEL 2 | DOUBLE HARVEST"
	l2.difficulty = "Medium"
	l2.description = "Coordinate Radish and Mushroom with PREP and COMBINE at their recipe phases."
	l2.recipe_id = "RECIPE_002"
	l2.initial_chrono_energy = 3
	l2.limited_resources = false
	l2.allow_recipe_switch = false
	l2.tutorial_enabled = true
	levels["level_02"] = l2

	# Level 3: The Final Timeline
	var l3 = LevelConfigClass.new()
	l3.id = "level_03"
	l3.display_name = "LEVEL 3 | CHRONO FEAST"
	l3.difficulty = "Hard"
	l3.description = "Prepare MATURE Radish and RESTED Mushroom. COMBINE on Turn 5, cook to 100, then COMMIT."
	l3.recipe_id = "RECIPE_003"
	l3.initial_chrono_energy = 1 # Limited Resources: tested and proven solvable (perfect play requires 0 rewinds, 1 gives margin)
	l3.limited_resources = true
	l3.allow_recipe_switch = false
	l3.tutorial_enabled = false
	levels["level_03"] = l3

func get_level(level_id: String) -> Resource:
	if level_id in levels:
		return levels[level_id]
	return levels["level_01"]

func get_current_level() -> Resource:
	return get_level(current_level_id)

func set_current_level(level_id: String):
	if level_id in levels:
		current_level_id = level_id

func get_next_level_id(level_id: String) -> String:
	if level_id == "level_01":
		return "level_02"
	elif level_id == "level_02":
		return "level_03"
	return ""
