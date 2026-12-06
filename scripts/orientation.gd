extends Control

@onready var back_button: Button = %BackButton
@onready var cook_button: Button = %CookButton
@onready var skip_button: Button = %SkipButton

func _ready():
	AudioManager.play_music("level_selection")
	back_button.pressed.connect(_on_back_pressed)
	cook_button.pressed.connect(_on_cook_pressed)
	skip_button.pressed.connect(_on_skip_pressed)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/story_intro.tscn")

func _on_cook_pressed():
	ProgressionManager.mark_intro_completed()
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _on_skip_pressed():
	ProgressionManager.mark_intro_completed()
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")
