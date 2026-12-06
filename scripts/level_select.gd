extends Control

@export_group("Editable Level Selection Copy")
@export var progress_complete_text := "TIMELINE STABILIZED! (ALL 3 LEVELS COMPLETED)"
@export var progress_format := "STORY PROGRESS: {count} / 3 LEVELS COMPLETED"
@export var status_completed_text := "STATUS: COMPLETED"
@export var status_unlocked_text := "STATUS: UNLOCKED"
@export var status_locked_text := "STATUS: LOCKED"
@export var best_quality_format := "Best Quality: {quality} / 100"
@export var best_quality_empty_text := "Best Quality: None"
@export var locked_requirement_text := "Complete previous level to unlock"
@export var available_button_text := "COOK"
@export var completed_button_text := "REPLAY"
@export var locked_button_text := "LOCKED"

@onready var title_label: Label = %TitleLabel
@onready var progress_summary_label: Label = %ProgressSummaryLabel
@onready var back_button: Button = %BackButton
@onready var replay_intro_button: Button = %ReplayIntroButton

@onready var level_1_status: Label = %Level1Status
@onready var level_1_quality: Label = %Level1Quality
@onready var level_1_play_button: Button = %Level1PlayButton

@onready var level_2_status: Label = %Level2Status
@onready var level_2_quality: Label = %Level2Quality
@onready var level_2_play_button: Button = %Level2PlayButton

@onready var level_3_status: Label = %Level3Status
@onready var level_3_quality: Label = %Level3Quality
@onready var level_3_play_button: Button = %Level3PlayButton

func _ready():
	AudioManager.play_music("level_selection")
	back_button.pressed.connect(_on_back_pressed)
	replay_intro_button.pressed.connect(_on_replay_intro_pressed)
	level_1_play_button.pressed.connect(func(): _on_play_level_pressed("level_01"))
	level_2_play_button.pressed.connect(func(): _on_play_level_pressed("level_02"))
	level_3_play_button.pressed.connect(func(): _on_play_level_pressed("level_03"))

	refresh_ui()

func refresh_ui():
	# Update summary
	if ProgressionManager.game_completed:
		progress_summary_label.text = progress_complete_text
		progress_summary_label.add_theme_color_override("font_color", Color(0.31, 0.48, 0.28))
	else:
		var completed_count = ProgressionManager.completed_levels.size()
		progress_summary_label.text = progress_format.format({"count": completed_count})
		progress_summary_label.add_theme_color_override("font_color", Color(0.56, 0.40, 0.14))

	# Setup Level 1
	_setup_level_card(1, "level_01", level_1_status, level_1_quality, level_1_play_button)

	# Setup Level 2
	_setup_level_card(2, "level_02", level_2_status, level_2_quality, level_2_play_button)

	# Setup Level 3
	_setup_level_card(3, "level_03", level_3_status, level_3_quality, level_3_play_button)

func _setup_level_card(
	level_idx: int, level_id: String,
	status_lbl: Label, quality_lbl: Label, play_btn: Button
):
	var is_unlocked = ProgressionManager.is_level_unlocked(level_idx)
	var is_completed = ProgressionManager.is_level_completed(level_id)
	var best_q = ProgressionManager.get_best_quality(level_id)

	if is_completed:
		status_lbl.text = status_completed_text
		status_lbl.add_theme_color_override("font_color", Color(0.31, 0.48, 0.28))
		quality_lbl.text = best_quality_format.format({"quality": best_q})
		quality_lbl.visible = true
		play_btn.text = completed_button_text
		play_btn.disabled = false
	elif is_unlocked:
		status_lbl.text = status_unlocked_text
		status_lbl.add_theme_color_override("font_color", Color(0.20, 0.43, 0.40))
		quality_lbl.text = best_quality_empty_text
		quality_lbl.visible = true
		play_btn.text = available_button_text
		play_btn.disabled = false
	else:
		status_lbl.text = status_locked_text
		status_lbl.add_theme_color_override("font_color", Color(0.52, 0.30, 0.22))
		quality_lbl.text = locked_requirement_text
		quality_lbl.visible = true
		play_btn.text = locked_button_text
		play_btn.disabled = true

func _on_play_level_pressed(level_id: String):
	var idx = 1
	if level_id == "level_02": idx = 2
	elif level_id == "level_03": idx = 3

	# Verify level is unlocked
	if not ProgressionManager.is_level_unlocked(idx):
		push_warning("Attempted to start locked level: " + level_id)
		return

	LevelManager.set_current_level(level_id)
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_replay_intro_pressed():
	get_tree().change_scene_to_file("res://scenes/story_intro.tscn")
