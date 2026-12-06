class_name LevelConfig
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var difficulty: String = "Easy"
@export var description: String = ""
@export var recipe_id: String = "RECIPE_001" # "RECIPE_001", "RECIPE_002", or "RECIPE_003"
@export var initial_chrono_energy: int = 3
@export var limited_resources: bool = false
@export var allow_recipe_switch: bool = false
@export var tutorial_enabled: bool = true
