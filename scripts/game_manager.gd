extends Control


# =========================================================
# ASSETS
# =========================================================

const RADISH_TEXTURES = {
	"FRESH": preload("res://assets/ingredients/radish/Radish_Fresh.png"),
	"RESTED": preload("res://assets/ingredients/radish/Radish_Rested.png"),
	"MATURE": preload("res://assets/ingredients/radish/Radish_Mature.png"),
	"OVERCOOKED": preload("res://assets/ingredients/radish/Radish_Overcooked.png")
}

const MUSHROOM_TEXTURES = {
	"FRESH": preload("res://assets/ingredients/mushroom/Mushroom_Fresh.png"),
	"RESTED": preload("res://assets/ingredients/mushroom/Mushroom_Rested.png"),
	"MATURE": preload("res://assets/ingredients/mushroom/Mushroom_Mature.png"),
	"OVERCOOKED": preload("res://assets/ingredients/mushroom/Mushroom_Overcooked.png")
}

const CHEF_TEXTURES = {
	"COOKING": preload("res://assets/characters/chef/chef_cooking.png"),
	"VICTORY": preload("res://assets/characters/chef/chef_victory.png"),
	"FAILURE": preload("res://assets/characters/chef/chef_failure.png")
}

const MILO_TEXTURES = {
	"HAPPY": preload("res://assets/characters/milo/milo_happy.png"),
	"THINKING": preload("res://assets/characters/milo/milo_thinking.png"),
	"WARNING": preload("res://assets/characters/milo/milo_warning.png"),
	"NEUTRAL": preload("res://assets/characters/milo/milo_neutral.png"),
	"CONFUSED": preload("res://assets/characters/milo/milo_confused.png")
}


# =========================================================
# RUN & GAME STATE
# =========================================================

enum RunStatus { IN_PROGRESS, WON, FAILED }

var run_status: RunStatus = RunStatus.IN_PROGRESS
var current_turn: int = 1

	# Active recipe IDs: RECIPE_001, RECIPE_002, or RECIPE_003.
var active_recipe: String = "RECIPE_002"

# Independent ingredient states
var radish_state: String = "FRESH"
var radish_prepared: bool = false
var radish_phase_locked: bool = false
var radish_prep_turn: int = 0
var radish_cooked: bool = false
var radish_quality: int = 0

var mushroom_state: String = "FRESH"
var mushroom_prepared: bool = false
var mushroom_phase_locked: bool = false
var mushroom_prep_turn: int = 0
var mushroom_cooked: bool = false
var mushroom_quality: int = 0

# Multi-ingredient combination status
var ingredients_combined: bool = false
var combination_turn: int = 0
var combined_radish_state: String = ""
var combined_mushroom_state: String = ""

# Overall cooked status and quality
var dish_cooked: bool = false
var dish_quality: int = 0
var recipe_committed: bool = false

# Selected ingredient for PREP ("RADISH" or "MUSHROOM")
var selected_ingredient: String = "RADISH"

var attempt_count: int = 1


# =========================================================
# TUTORIAL STATE (SEPARATE FROM GAMEPLAY SNAPSHOTS)
# =========================================================

var tutorial_active: bool = true
var tutorial_step: int = 1


# =========================================================
# PERSISTENT EXPERIMENT KNOWLEDGE (OUTSIDE SNAPSHOTS)
# =========================================================

var timeline_history: Array = []
var best_quality: int = -1
var best_state: String = ""
var best_turn: int = 0
var cook_attempts: int = 0
var rewinds_used: int = 0


# =========================================================
# CHRONO ENERGY
# =========================================================

var chrono_energy: int = 3


# =========================================================
# TIMELINE SNAPSHOTS (REWINDABLE GAMEPLAY STATE)
# =========================================================

var timeline: Array = []


# =========================================================
# UI REFERENCES
# =========================================================

@onready var turn_label: Label = %TurnLabel
@onready var wait_button: Button = %WaitButton
@onready var prep_button: Button = %PrepButton
@onready var combine_button: Button = %CombineButton
@onready var cook_button: Button = %CookButton
@onready var rewind_button: Button = %RewindButton
@onready var commit_button: Button = %CommitButton
@onready var retry_button: Button = %RetryButton
@onready var ingredient_option: OptionButton = %IngredientOption

@onready var mushroom_label: Label = %MushroomLabel # Radish text header
@onready var mushroom_status_label: Label = %MushroomStatusLabel # Mushroom text header
@onready var radish_footer_label: Label = %RadishFooterLabel
@onready var mushroom_footer_label: Label = %MushroomFooterLabel
@onready var radish_card: PanelContainer = %RadishCard
@onready var mushroom_card: PanelContainer = %MushroomCard
@onready var radish_selected_tag: Label = %RadishSelectedTag
@onready var mushroom_selected_tag: Label = %MushroomSelectedTag

@onready var quality_label: Label = %QualityLabel
@onready var chrono_energy_label: Label = %ChronoEnergyLabel
@onready var radish_display: TextureRect = %RadishDisplay
@onready var mushroom_display: TextureRect = %MushroomDisplay
@onready var feedback_label: Label = %FeedbackLabel

@onready var recipe_title_label: Label = %RecipeTitleLabel
@onready var recipe_switch_button: Button = %RecipeSwitchButton
@onready var recipe_req_label: Label = %RecipeReqLabel
@onready var recipe_status_label: Label = %RecipeStatusLabel
@onready var recipe_status_value_label: Label = %RecipeStatusValueLabel
@onready var recipe_missing_label: Label = %RecipeMissingLabel

@onready var details_toggle_button: Button = %DetailsToggleButton
@onready var details_panel: VBoxContainer = %DetailsPanel
@onready var best_quality_label: Label = %BestQualityLabel
@onready var cook_attempts_label: Label = %CookAttemptsLabel
@onready var rewinds_used_label: Label = %RewindsUsedLabel
@onready var timeline_list: VBoxContainer = %TimelineList

@onready var tutorial_panel: PanelContainer = %TutorialPanel
@onready var tutorial_step_label: Label = %TutorialStepLabel
@onready var tutorial_text_label: Label = %TutorialTextLabel
@onready var milo_tutorial_avatar: TextureRect = %MiloTutorialAvatar
@onready var skip_tutorial_button: Button = %SkipTutorialButton
@onready var replay_tutorial_button: Button = %ReplayTutorialButton
@onready var tutorial_arrow: Node2D = %TutorialArrow

@onready var chef_portrait: TextureRect = %ChefPortrait

@onready var pause_button: Button = %PauseButton
@onready var kitchen_background: TextureRect = %KitchenBackground
@onready var anomaly_background: TextureRect = %AnomalyBackground
@onready var anomaly_background_dim: ColorRect = %AnomalyBackgroundDim
@onready var pause_overlay: Control = %PauseOverlay
@onready var pause_modal: PanelContainer = %PauseModal
@onready var resume_button: Button = %ResumeButton
@onready var pause_menu_button: Button = %PauseMenuButton
@onready var pause_settings_button: Button = %PauseSettingsButton
@onready var pause_settings_modal: PanelContainer = %PauseSettingsModal
@onready var pause_volume_slider: HSlider = %PauseVolumeSlider
@onready var pause_volume_label: Label = %PauseVolumeLabel
@onready var pause_settings_back_button: Button = %PauseSettingsBackButton

@onready var completion_overlay: Control = %CompletionOverlay
@onready var completion_header: Label = %CompletionHeader
@onready var completion_level_title: Label = %CompletionLevelTitle
@onready var completion_quality_label: Label = %CompletionQualityLabel
@onready var completion_message: Label = %CompletionMessage
@onready var completion_next_button: Button = %CompletionNextButton
@onready var completion_replay_button: Button = %CompletionReplayButton
@onready var completion_level_select_button: Button = %CompletionLevelSelectButton

@onready var radish_lock_icon: TextureRect = %RadishLockIcon
@onready var mushroom_lock_icon: TextureRect = %MushroomLockIcon

@onready var menu_button: Button = %MenuButton
@onready var confirm_menu_modal: PanelContainer = %ConfirmMenuModal
@onready var confirm_cancel_button: Button = %ConfirmCancelButton
@onready var confirm_ok_button: Button = %ConfirmOkButton


# =========================================================
# INITIALIZATION
# =========================================================

func _ready():
	AudioManager.play_music("gameplay")
	wait_button.pressed.connect(_on_wait_pressed)
	prep_button.pressed.connect(_on_prep_pressed)
	combine_button.pressed.connect(_on_combine_pressed)
	cook_button.pressed.connect(_on_cook_pressed)
	rewind_button.pressed.connect(_on_rewind_pressed)
	commit_button.pressed.connect(_on_commit_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	recipe_switch_button.pressed.connect(_on_recipe_switch_pressed)

	if ingredient_option:
		ingredient_option.item_selected.connect(_on_ingredient_selected)

	if details_toggle_button:
		details_toggle_button.pressed.connect(_on_details_toggle_pressed)

	if skip_tutorial_button:
		skip_tutorial_button.pressed.connect(_on_skip_tutorial_pressed)
	if replay_tutorial_button:
		replay_tutorial_button.pressed.connect(_on_replay_tutorial_pressed)

	if menu_button:
		menu_button.pressed.connect(_on_menu_pressed)
	if confirm_cancel_button:
		confirm_cancel_button.pressed.connect(_on_confirm_cancel_pressed)
	if confirm_ok_button:
		confirm_ok_button.pressed.connect(_on_confirm_ok_pressed)

	if pause_button:
		pause_button.pressed.connect(_on_pause_pressed)
	if resume_button:
		resume_button.pressed.connect(_on_resume_pressed)
	if pause_menu_button:
		pause_menu_button.pressed.connect(_on_pause_menu_pressed)
	if pause_settings_button:
		pause_settings_button.pressed.connect(_on_pause_settings_pressed)
	if pause_settings_back_button:
		pause_settings_back_button.pressed.connect(_on_pause_settings_back_pressed)
	if pause_volume_slider:
		pause_volume_slider.value_changed.connect(_on_pause_volume_changed)
		pause_volume_slider.set_value_no_signal(AudioManager.get_master_volume_percent())
		_update_pause_volume_label(AudioManager.get_master_volume_percent())

	if completion_next_button:
		completion_next_button.pressed.connect(_on_completion_next_pressed)
	if completion_replay_button:
		completion_replay_button.pressed.connect(_on_completion_replay_pressed)
	if completion_level_select_button:
		completion_level_select_button.pressed.connect(_on_completion_level_select_pressed)

	_apply_current_level_config()
	reset_attempt()
	update_timeline_display()

	if OS.has_environment("CHRONO_RUN_TESTS"):
		_run_acceptance_tests()


# =========================================================
# PAUSE MENU FUNCTIONALITY
# =========================================================

func _input(event: InputEvent):
	# Route completion-dialog mouse clicks here as a fallback for embedded
	# viewports where Control GUI mouse picking can be intercepted upstream.
	if completion_overlay and completion_overlay.visible and event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			if completion_next_button.visible and completion_next_button.get_global_rect().has_point(mouse_event.position):
				get_viewport().set_input_as_handled()
				_on_completion_next_pressed()
				return
			if completion_replay_button.get_global_rect().has_point(mouse_event.position):
				get_viewport().set_input_as_handled()
				_on_completion_replay_pressed()
				return
			if completion_level_select_button.get_global_rect().has_point(mouse_event.position):
				get_viewport().set_input_as_handled()
				_on_completion_level_select_pressed()
				return

	if event.is_action_pressed("ui_cancel"):
		if completion_overlay and completion_overlay.visible:
			get_viewport().set_input_as_handled()
		elif pause_settings_modal and pause_settings_modal.visible:
			_on_pause_settings_back_pressed()
		elif pause_overlay and pause_overlay.visible:
			resume_game()
		elif confirm_menu_modal and confirm_menu_modal.visible:
			_on_confirm_cancel_pressed()
		else:
			pause_game()

func _on_pause_pressed():
	pause_game()

func _on_resume_pressed():
	resume_game()

func _on_pause_menu_pressed():
	resume_game()
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _on_pause_settings_pressed():
	if pause_settings_modal:
		pause_settings_modal.visible = true
		pause_modal.visible = false
		pause_settings_back_button.grab_focus()

func _on_pause_settings_back_pressed():
	if pause_settings_modal:
		pause_settings_modal.visible = false
		pause_modal.visible = true
		pause_settings_button.grab_focus()

func _on_pause_volume_changed(value: float):
	AudioManager.set_master_volume_percent(value)
	_update_pause_volume_label(value)

func _update_pause_volume_label(value: float):
	if pause_volume_label:
		pause_volume_label.text = "Master Volume: " + str(int(value)) + "%"

func pause_game():
	if pause_overlay:
		pause_settings_modal.visible = false
		pause_modal.visible = true
		pause_overlay.visible = true
		get_tree().paused = true

func resume_game():
	if pause_overlay:
		pause_overlay.visible = false
		get_tree().paused = false


# =========================================================
# LEVEL COMPLETION OVERLAY
# =========================================================

func _show_level_complete_screen():
	if not completion_overlay:
		return

	# A win dialog must remain interactive even when the game was paused before
	# the commit action (the audio autoload continues while SceneTree is paused).
	get_tree().paused = false

	var current_lvl_id = LevelManager.current_level_id
	var cfg = LevelManager.get_level(current_lvl_id)
	completion_level_title.text = cfg.display_name
	completion_quality_label.text = "Result: Perfect Cook (Quality " + str(dish_quality) + " / 100)"

	var next_id = LevelManager.get_next_level_id(current_lvl_id)
	if current_lvl_id == "level_03":
		completion_header.text = "ALL LEVELS COMPLETE!"
		completion_header.modulate = Color(0.55, 0.36, 0.08)
		completion_message.text = "You conquered the Final Timeline and stabilized Chrono Kitchen!"
		completion_next_button.visible = false
	else:
		completion_header.text = "LEVEL COMPLETED!"
		completion_header.modulate = Color(0.25, 0.46, 0.2)
		completion_message.text = "Next level unlocked in Story Mode!"
		completion_next_button.visible = true

	completion_overlay.visible = true
	if completion_next_button.visible:
		completion_next_button.grab_focus()

func _on_completion_next_pressed():
	var current_lvl_id = LevelManager.current_level_id
	var next_id = LevelManager.get_next_level_id(current_lvl_id)
	if next_id != "":
		# Hide the modal immediately, then reset the new level after the button
		# signal finishes. Keeping this scene alive also preserves the original
		# in-place level flow used by this project.
		get_tree().paused = false
		if completion_overlay:
			completion_overlay.visible = false
		call_deferred("_start_next_level", next_id)
	else:
		get_tree().paused = false
		get_tree().call_deferred("change_scene_to_file", "res://scenes/level_select.tscn")

func _start_next_level(next_id: String):
	LevelManager.set_current_level(next_id)
	_apply_current_level_config()
	reset_attempt()

func _on_completion_replay_pressed():
	if completion_overlay:
		completion_overlay.visible = false
	reset_attempt()

func _on_completion_level_select_pressed():
	if completion_overlay:
		completion_overlay.visible = false
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


# =========================================================
# LEVEL CONFIG APPLICATION
# =========================================================

func _apply_current_level_config():
	var cfg = LevelManager.get_current_level()
	active_recipe = cfg.recipe_id
	tutorial_active = cfg.tutorial_enabled
	var use_anomaly_background = cfg.id == "level_03"
	kitchen_background.visible = not use_anomaly_background
	anomaly_background.visible = use_anomaly_background
	anomaly_background_dim.visible = use_anomaly_background
	if recipe_switch_button:
		recipe_switch_button.visible = cfg.allow_recipe_switch


# =========================================================
# MENU NAVIGATION & CONFIRMATION
# =========================================================

func _on_menu_pressed():
	if confirm_menu_modal:
		confirm_menu_modal.visible = true

func _on_confirm_cancel_pressed():
	if confirm_menu_modal:
		confirm_menu_modal.visible = false

func _on_confirm_ok_pressed():
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


# =========================================================
# DETAILS PANEL TOGGLE
# =========================================================

func _on_details_toggle_pressed():
	if details_panel:
		details_panel.visible = not details_panel.visible
		details_toggle_button.text = "DETAILS [ON]" if details_panel.visible else "DETAILS [OFF]"


# =========================================================
# TUTORIAL CONTROLS
# =========================================================

func _on_skip_tutorial_pressed():
	tutorial_active = false
	update_ui()

func _on_replay_tutorial_pressed():
	tutorial_active = true
	tutorial_step = 1
	update_ui()


# =========================================================
# INGREDIENT SELECTION & PREPARATION
# =========================================================

func _on_ingredient_selected(index: int):
	if index == 0:
		selected_ingredient = "RADISH"
	else:
		selected_ingredient = "MUSHROOM"

	if ingredient_option and ingredient_option.selected != index:
		ingredient_option.selected = index

	# Selection alone never mutates food states or advances time!
	feedback_label.text = "Selected " + selected_ingredient + ". (PREP prepares & locks its current phase without advancing time)"
	feedback_label.modulate = Color(0.4, 0.9, 1.0)
	update_ui()


func _on_recipe_switch_pressed():
	if run_status != RunStatus.IN_PROGRESS or dish_cooked or recipe_committed:
		return
	if active_recipe == "RECIPE_002":
		active_recipe = "RECIPE_001"
	else:
		active_recipe = "RECIPE_002"

	tutorial_step = 1
	update_ui()


func _on_prep_pressed():
	if run_status != RunStatus.IN_PROGRESS:
		return
	if dish_cooked:
		feedback_label.text = "Cannot prep: dish is already cooked."
		feedback_label.modulate = Color(1.0, 0.4, 0.4)
		return

	if selected_ingredient == "RADISH":
		if radish_prepared:
			feedback_label.text = "Radish is already prepared and phase-locked."
			feedback_label.modulate = Color(1.0, 0.7, 0.4)
			return
		if radish_state == "OVERCOOKED":
			feedback_label.text = "Cannot prep: Radish is overcooked!"
			feedback_label.modulate = Color(1.0, 0.4, 0.4)
			return
		radish_prepared = true
		radish_phase_locked = true
		radish_prep_turn = current_turn
		save_snapshot()
		log_event("Turn " + str(current_turn) + " — PREP RADISH — " + radish_state + " [LOCKED]")
		feedback_label.text = "PREPPED Radish! Phase LOCKED at " + radish_state + ". (Time did not advance)"
		feedback_label.modulate = Color(0.4, 1.0, 0.6)

		# Tutorial progression
		if tutorial_active and active_recipe == "RECIPE_002" and tutorial_step == 2:
			tutorial_step = 3

		update_ui()

	elif selected_ingredient == "MUSHROOM":
		if mushroom_prepared:
			feedback_label.text = "Mushroom is already prepared and phase-locked."
			feedback_label.modulate = Color(1.0, 0.7, 0.4)
			return
		if mushroom_state == "OVERCOOKED":
			feedback_label.text = "Cannot prep: Mushroom is overcooked!"
			feedback_label.modulate = Color(1.0, 0.4, 0.4)
			return
		mushroom_prepared = true
		mushroom_phase_locked = true
		mushroom_prep_turn = current_turn
		save_snapshot()
		log_event("Turn " + str(current_turn) + " — PREP MUSHROOM — " + mushroom_state + " [LOCKED]")
		feedback_label.text = "PREPPED Mushroom! Phase LOCKED at " + mushroom_state + ". (Time did not advance)"
		feedback_label.modulate = Color(0.4, 1.0, 0.6)

		# Tutorial progression
		if tutorial_active and active_recipe == "RECIPE_002" and tutorial_step == 1:
			tutorial_step = 2

		update_ui()


func _on_combine_pressed():
	if run_status != RunStatus.IN_PROGRESS:
		return
	if dish_cooked:
		feedback_label.text = "Cannot combine: dish is already cooked."
		feedback_label.modulate = Color(1.0, 0.4, 0.4)
		return
	if ingredients_combined:
		feedback_label.text = "Ingredients already combined."
		feedback_label.modulate = Color(1.0, 0.7, 0.4)
		return

	# Validation
	if not radish_prepared or not mushroom_prepared:
		var missing = []
		if not radish_prepared: missing.append("Radish")
		if not mushroom_prepared: missing.append("Mushroom")
		feedback_label.text = "Cannot combine: " + " & ".join(missing) + " not prepared!"
		feedback_label.modulate = Color(1.0, 0.4, 0.4)
		return

	if radish_state == "OVERCOOKED" or mushroom_state == "OVERCOOKED":
		feedback_label.text = "Cannot combine: one or more ingredients are overcooked!"
		feedback_label.modulate = Color(1.0, 0.4, 0.4)
		return

	ingredients_combined = true
	combination_turn = current_turn
	combined_radish_state = radish_state
	combined_mushroom_state = mushroom_state

	save_snapshot()
	log_event("Turn " + str(current_turn) + " — COMBINE — R:" + radish_state + " + M:" + mushroom_state)
	feedback_label.text = "COMBINED! Radish (" + combined_radish_state + ") + Mushroom (" + combined_mushroom_state + ") mixed."
	feedback_label.modulate = Color(1.0, 0.85, 0.3)

	# Tutorial progression
	if tutorial_active and active_recipe == "RECIPE_002" and tutorial_step == 3:
		tutorial_step = 4

	update_ui()


# =========================================================
# ACTIONS: WAIT, COOK, REWIND, COMMIT, RETRY
# =========================================================

func _on_wait_pressed():
	if run_status != RunStatus.IN_PROGRESS:
		return
	if dish_cooked:
		return

	current_turn += 1
	update_ingredient_states()
	save_snapshot()
	log_event("Turn " + str(current_turn) + " — WAIT — R:" + radish_state + " M:" + mushroom_state)
	if radish_phase_locked and mushroom_phase_locked:
		feedback_label.text = "Turn " + str(current_turn) + ": Time advanced. Both ingredients are phase-locked."
	elif radish_phase_locked:
		feedback_label.text = "Turn " + str(current_turn) + ": Time advanced. Radish is locked (" + radish_state + "); Mushroom aged to " + mushroom_state + "."
	elif mushroom_phase_locked:
		feedback_label.text = "Turn " + str(current_turn) + ": Time advanced. Mushroom is locked (" + mushroom_state + "); Radish aged to " + radish_state + "."
	else:
		feedback_label.text = "Turn " + str(current_turn) + ": Time advanced. Both ingredients aged together."
	feedback_label.modulate = Color(0.9, 0.9, 0.95)

	# Tutorial progression
	if tutorial_active and active_recipe == "RECIPE_002":
		if tutorial_step == 4 and radish_state == "MATURE":
			tutorial_step = 5

	update_ui()


func _on_cook_pressed():
	if run_status != RunStatus.IN_PROGRESS:
		return
	if dish_cooked:
		return

	dish_cooked = true
	radish_cooked = true
	mushroom_cooked = true

	# Calculate quality
	if active_recipe == "RECIPE_003":
		# Chrono Feast is stricter than Double Harvest: both target phases must
		# be locked into the combination on exactly Turn 5.
		if (ingredients_combined and combination_turn == 5
			and radish_prepared and mushroom_prepared
			and combined_radish_state == "MATURE"
			and combined_mushroom_state == "RESTED"):
			dish_quality = 100
		else:
			dish_quality = 70 if ingredients_combined else 30
	elif active_recipe == "RECIPE_002":
		# Recipe 002: Double Harvest requirements:
		# Radish MATURE (100) + Mushroom RESTED (70) combined and prepared = 100 quality
		# Note: Mushroom can be RESTED either when combined or when cooked.
		if ingredients_combined and radish_prepared and mushroom_prepared:
			var m_is_rested = (mushroom_state == "RESTED" or combined_mushroom_state == "RESTED")
			var r_is_mature = (radish_state == "MATURE" or combined_radish_state == "MATURE")
			if r_is_mature and m_is_rested:
				dish_quality = 100
			elif radish_state == "MATURE" or mushroom_state == "MATURE" or mushroom_state == "RESTED" or combined_mushroom_state == "RESTED":
				dish_quality = 70
			elif radish_state == "OVERCOOKED" or mushroom_state == "OVERCOOKED":
				dish_quality = 10
			else:
				dish_quality = 40
		else:
			# Not combined or not prepared: penalty
			if radish_state == "OVERCOOKED" or mushroom_state == "OVERCOOKED":
				dish_quality = 10
			else:
				dish_quality = 30
	else:
		# Recipe 001: Perfect Radish (single ingredient scoring)
		if radish_state == "FRESH":
			dish_quality = 40
		elif radish_state == "RESTED":
			dish_quality = 70
		elif radish_state == "MATURE":
			dish_quality = 100
		elif radish_state == "OVERCOOKED":
			dish_quality = 10

	save_snapshot()
	cook_attempts += 1
	if dish_quality > best_quality:
		best_quality = dish_quality
		best_state = "R:" + radish_state + "/M:" + mushroom_state
		best_turn = current_turn

	log_event("Turn " + str(current_turn) + " — COOK — " + best_state + " — QUALITY " + str(dish_quality))

	if dish_quality == 100:
		feedback_label.text = "PERFECT COOK! Quality is 100. Press COMMIT to win!"
		feedback_label.modulate = Color(0.4, 1.0, 0.5)
	else:
		feedback_label.text = "Cooked with Quality " + str(dish_quality) + "/100. Use REWIND to fix timing."
		feedback_label.modulate = Color(1.0, 0.7, 0.4)

	update_ui()


func _on_rewind_pressed():
	if run_status != RunStatus.IN_PROGRESS:
		return
	if chrono_energy <= 0:
		return
	if timeline.size() <= 1:
		return

	# Decrement persistent Chrono Energy (never refunded)
	chrono_energy -= 1
	rewinds_used += 1

	var from_turn = current_turn

	# Remove active snapshot
	timeline.pop_back()

	# Restore previous snapshot
	var previous_state = timeline.back()
	load_snapshot(previous_state)

	# Persistent knowledge log: record rewind event
	log_event("Turn " + str(from_turn) + " -> " + str(current_turn) + " — REWIND — R:" + radish_state + " M:" + mushroom_state)
	feedback_label.text = "REWOUND to Turn " + str(current_turn) + ". (Energy remaining: " + str(chrono_energy) + ")"
	feedback_label.modulate = Color(0.4, 0.9, 1.0)
	update_ui()


func _on_commit_pressed():
	if run_status != RunStatus.IN_PROGRESS:
		return
	if not check_recipe_requirements_met():
		return

	recipe_committed = true
	run_status = RunStatus.WON
	save_snapshot()
	log_event("Turn " + str(current_turn) + " — COMMIT — WON (100 Quality)")
	feedback_label.text = "VICTORY! Recipe committed with 100 Quality!"
	feedback_label.modulate = Color(0.3, 1.0, 0.4)

	# Record permanent progression
	ProgressionManager.record_level_completion(LevelManager.current_level_id, dish_quality)
	if tutorial_active:
		tutorial_active = false

	update_ui()
	_show_level_complete_screen()


func _on_retry_pressed():
	attempt_count += 1
	log_event("--- ATTEMPT " + str(attempt_count) + " ---")
	reset_attempt()


# =========================================================
# ATTEMPT MANAGEMENT
# =========================================================

func reset_attempt():
	current_turn = 1

	radish_state = "FRESH"
	radish_prepared = false
	radish_phase_locked = false
	radish_prep_turn = 0
	radish_cooked = false
	radish_quality = 0

	mushroom_state = "FRESH"
	mushroom_prepared = false
	mushroom_phase_locked = false
	mushroom_prep_turn = 0
	mushroom_cooked = false
	mushroom_quality = 0

	ingredients_combined = false
	combination_turn = 0
	combined_radish_state = ""
	combined_mushroom_state = ""

	dish_cooked = false
	dish_quality = 0
	recipe_committed = false

	run_status = RunStatus.IN_PROGRESS
	var cfg = LevelManager.get_current_level()
	chrono_energy = cfg.initial_chrono_energy
	active_recipe = cfg.recipe_id
	timeline.clear()
	save_snapshot()
	update_ui()


func check_recipe_requirements_met() -> bool:
	if recipe_committed or not dish_cooked or dish_quality != 100:
		return false

	if active_recipe == "RECIPE_003":
		return (
			ingredients_combined and combination_turn == 5
			and radish_prepared and mushroom_prepared
			and combined_radish_state == "MATURE"
			and combined_mushroom_state == "RESTED"
			and dish_quality == 100
		)
	elif active_recipe == "RECIPE_002":
		var m_is_rested = (mushroom_state == "RESTED" or combined_mushroom_state == "RESTED")
		var r_is_mature = (radish_state == "MATURE" or combined_radish_state == "MATURE")
		return (
			ingredients_combined
			and radish_prepared
			and mushroom_prepared
			and r_is_mature
			and m_is_rested
			and dish_quality == 100
		)
	else:
		return (
			radish_state == "MATURE"
			and dish_quality == 100
		)


func check_failure_condition() -> bool:
	if run_status == RunStatus.WON:
		return false

	var can_rewind = (chrono_energy > 0 and timeline.size() > 1)

	# Suboptimal cooked dish with no rewind recovery
	if dish_cooked and not check_recipe_requirements_met():
		if not can_rewind:
			return true

	# Overcooked required ingredients with no rewind recovery
	if not dish_cooked and not can_rewind:
		if active_recipe == "RECIPE_003" or active_recipe == "RECIPE_002":
			if radish_state == "OVERCOOKED" or mushroom_state == "OVERCOOKED":
				return true
			# If mushroom is MATURE and not already combined at RESTED, it cannot satisfy RESTED requirement
			if mushroom_state == "MATURE" and (not ingredients_combined or combined_mushroom_state != "RESTED"):
				return true
		else:
			if radish_state == "OVERCOOKED":
				return true

	return false


# =========================================================
# TIMELINE HISTORY & PERSISTENT KNOWLEDGE
# =========================================================

func log_event(entry: String):
	timeline_history.append(entry)
	if timeline_history.size() > 50:
		timeline_history.pop_front()
	update_timeline_display()


func update_timeline_display():
	if not timeline_list:
		return
	for child in timeline_list.get_children():
		child.queue_free()
	if timeline_history.is_empty():
		var empty_label = Label.new()
		empty_label.text = "Your actions will appear here."
		empty_label.add_theme_font_size_override("font_size", 12)
		empty_label.add_theme_color_override("font_color", Color(0.38, 0.29, 0.2, 1))
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		timeline_list.add_child(empty_label)
		return

	var start_idx = max(0, timeline_history.size() - 20)
	for i in range(start_idx, timeline_history.size()):
		var entry_text = timeline_history[i]
		var lbl = Label.new()
		lbl.text = entry_text
		lbl.add_theme_font_size_override("font_size", 12)
		if entry_text.begins_with("---"):
			lbl.add_theme_color_override("font_color", Color(0.85, 0.68, 0.28))
		elif entry_text.find("COMMIT") != -1:
			lbl.add_theme_color_override("font_color", Color(0.65, 0.82, 0.53))
		elif entry_text.find("COOK") != -1:
			lbl.add_theme_color_override("font_color", Color(0.91, 0.82, 0.62))
		elif entry_text.find("COMBINE") != -1:
			lbl.add_theme_color_override("font_color", Color(0.88, 0.70, 0.35))
		elif entry_text.find("PREP") != -1:
			lbl.add_theme_color_override("font_color", Color(0.55, 0.80, 0.72))
		elif entry_text.find("REWIND") != -1:
			lbl.add_theme_color_override("font_color", Color(0.43, 0.79, 0.86))
		else:
			lbl.add_theme_color_override("font_color", Color(0.91, 0.86, 0.74))
		timeline_list.add_child(lbl)


# =========================================================
# INGREDIENT AGING
# =========================================================

func update_ingredient_states():
	if dish_cooked:
		return

	var natural_phase: String = "FRESH"
	if current_turn <= 2:
		natural_phase = "FRESH"
	elif current_turn <= 4:
		natural_phase = "RESTED"
	elif current_turn <= 6:
		natural_phase = "MATURE"
	else:
		natural_phase = "OVERCOOKED"

	if not radish_phase_locked:
		radish_state = natural_phase
	if not mushroom_phase_locked:
		mushroom_state = natural_phase


# =========================================================
# SNAPSHOTS
# =========================================================

func save_snapshot():
	var snapshot = {
		"turn": current_turn,
		"active_recipe": active_recipe,
		"radish_state": radish_state,
		"radish_prepared": radish_prepared,
		"radish_phase_locked": radish_phase_locked,
		"radish_prep_turn": radish_prep_turn,
		"radish_cooked": radish_cooked,
		"radish_quality": radish_quality,
		"mushroom_state": mushroom_state,
		"mushroom_prepared": mushroom_prepared,
		"mushroom_phase_locked": mushroom_phase_locked,
		"mushroom_prep_turn": mushroom_prep_turn,
		"mushroom_cooked": mushroom_cooked,
		"mushroom_quality": mushroom_quality,
		"ingredients_combined": ingredients_combined,
		"combination_turn": combination_turn,
		"combined_radish_state": combined_radish_state,
		"combined_mushroom_state": combined_mushroom_state,
		"dish_cooked": dish_cooked,
		"dish_quality": dish_quality,
		"recipe_committed": recipe_committed
	}
	timeline.append(snapshot)


func load_snapshot(snapshot):
	current_turn = snapshot["turn"]
	active_recipe = snapshot.get("active_recipe", "RECIPE_002")
	radish_state = snapshot.get("radish_state", "FRESH")
	radish_prepared = snapshot.get("radish_prepared", false)
	radish_phase_locked = snapshot.get("radish_phase_locked", false)
	radish_prep_turn = snapshot.get("radish_prep_turn", 0)
	radish_cooked = snapshot.get("radish_cooked", false)
	radish_quality = snapshot.get("radish_quality", 0)

	mushroom_state = snapshot.get("mushroom_state", "FRESH")
	mushroom_prepared = snapshot.get("mushroom_prepared", false)
	mushroom_phase_locked = snapshot.get("mushroom_phase_locked", false)
	mushroom_prep_turn = snapshot.get("mushroom_prep_turn", 0)
	mushroom_cooked = snapshot.get("mushroom_cooked", false)
	mushroom_quality = snapshot.get("mushroom_quality", 0)

	ingredients_combined = snapshot.get("ingredients_combined", false)
	combination_turn = snapshot.get("combination_turn", 0)
	combined_radish_state = snapshot.get("combined_radish_state", "")
	combined_mushroom_state = snapshot.get("combined_mushroom_state", "")

	dish_cooked = snapshot.get("dish_cooked", false)
	dish_quality = snapshot.get("dish_quality", 0)
	recipe_committed = snapshot.get("recipe_committed", false)

	if dish_cooked:
		run_status = RunStatus.WON if recipe_committed else RunStatus.IN_PROGRESS
	else:
		run_status = RunStatus.IN_PROGRESS


# =========================================================
# UI & TUTORIAL UPDATES
# =========================================================

func update_ui():
	# Evaluate failure condition if currently in progress
	if run_status == RunStatus.IN_PROGRESS and check_failure_condition():
		run_status = RunStatus.FAILED

	turn_label.text = "TURN: " + str(current_turn)

	# -------------------------------------------------------------
	# Radish Card UI
	# -------------------------------------------------------------
	# Keep the header width stable; lock and cooked states are shown by the
	# dedicated icon and footer so both ingredient cards keep equal dimensions.
	mushroom_label.text = "RADISH: " + radish_state

	if radish_lock_icon:
		radish_lock_icon.visible = radish_phase_locked

	if radish_footer_label:
		if ingredients_combined:
			radish_footer_label.text = "COMBINED (" + combined_radish_state + ")"
			radish_footer_label.modulate = Color(1.0, 0.85, 0.3)
		elif radish_phase_locked:
			radish_footer_label.text = "LOCKED (" + radish_state + ") • PREPPED"
			radish_footer_label.modulate = Color(0.4, 1.0, 0.6)
		elif radish_prepared:
			radish_footer_label.text = "PREPPED (Ready to Combine)"
			radish_footer_label.modulate = Color(0.4, 1.0, 0.6)
		else:
			radish_footer_label.text = "NOT PREPPED"
			radish_footer_label.modulate = Color(0.8, 0.85, 0.9)

	if RADISH_TEXTURES.has(radish_state):
		radish_display.texture = RADISH_TEXTURES[radish_state]
	if dish_cooked:
		radish_display.modulate = Color(1.0, 0.88, 0.7)
	elif radish_prepared:
		radish_display.modulate = Color(0.95, 1.0, 1.0)
	else:
		radish_display.modulate = Color(1.0, 1.0, 1.0)

	# -------------------------------------------------------------
	# Mushroom Card UI
	# -------------------------------------------------------------
	mushroom_status_label.text = "MUSHROOM: " + mushroom_state

	if mushroom_lock_icon:
		mushroom_lock_icon.visible = mushroom_phase_locked

	if mushroom_footer_label:
		if ingredients_combined:
			mushroom_footer_label.text = "COMBINED (" + combined_mushroom_state + ")"
			mushroom_footer_label.modulate = Color(1.0, 0.85, 0.3)
		elif mushroom_phase_locked:
			mushroom_footer_label.text = "LOCKED (" + mushroom_state + ") • PREPPED"
			mushroom_footer_label.modulate = Color(0.4, 1.0, 0.6)
		elif mushroom_prepared:
			mushroom_footer_label.text = "PREPPED (Ready to Combine)"
			mushroom_footer_label.modulate = Color(0.4, 1.0, 0.6)
		else:
			mushroom_footer_label.text = "NOT PREPPED"
			mushroom_footer_label.modulate = Color(0.8, 0.85, 0.9)

	if MUSHROOM_TEXTURES.has(mushroom_state):
		mushroom_display.texture = MUSHROOM_TEXTURES[mushroom_state]
	if dish_cooked:
		mushroom_display.modulate = Color(1.0, 0.88, 0.7)
	elif mushroom_prepared:
		mushroom_display.modulate = Color(0.95, 1.0, 1.0)
	else:
		mushroom_display.modulate = Color(1.0, 1.0, 1.0)

	# -------------------------------------------------------------
	# Card Selection Highlighting
	# -------------------------------------------------------------
	var is_radish_selected = (selected_ingredient == "RADISH")
	if radish_card:
		radish_card.theme_type_variation = "ChronoSelectedIngredient" if is_radish_selected else "ChronoUnselectedIngredient"
	if mushroom_card:
		mushroom_card.theme_type_variation = "ChronoSelectedIngredient" if not is_radish_selected else "ChronoUnselectedIngredient"

	if radish_selected_tag:
		radish_selected_tag.visible = is_radish_selected
	if mushroom_selected_tag:
		mushroom_selected_tag.visible = not is_radish_selected

	if ingredient_option:
		var target_idx = 0 if is_radish_selected else 1
		if ingredient_option.selected != target_idx:
			ingredient_option.selected = target_idx

	# Quality & Energy
	quality_label.text = "QUALITY: " + str(dish_quality) + " / 100"
	chrono_energy_label.text = "CHRONO ENERGY: " + str(chrono_energy)

	# Recipe UI
	if active_recipe == "RECIPE_003":
		recipe_title_label.text = "RECIPE 003: CHRONO FEAST"
		recipe_req_label.text = "Radish: MATURE | Mushroom: RESTED | PREP both | COMBINE on T5"
	elif active_recipe == "RECIPE_002":
		recipe_title_label.text = "RECIPE 002: DOUBLE HARVEST"
		recipe_req_label.text = "Radish: MATURE | Mushroom: RESTED | Both Prepped & Combined"
	else:
		recipe_title_label.text = "RECIPE 001: PERFECT RADISH"
		recipe_req_label.text = "Target: Radish | Required State: MATURE | Target Quality: 100"

	# Recipe status logic
	if run_status == RunStatus.WON:
		recipe_status_value_label.text = "COMPLETE"
		recipe_status_value_label.modulate = Color(0.27, 0.48, 0.24)
		recipe_missing_label.text = "Requirement: Recipe fulfilled and committed!"
		recipe_missing_label.modulate = Color(0.27, 0.48, 0.24)
	elif check_recipe_requirements_met():
		recipe_status_value_label.text = "READY TO COMMIT"
		recipe_status_value_label.modulate = Color(0.56, 0.4, 0.1)
		recipe_missing_label.text = "Requirement: All requirements satisfied! Press COMMIT."
		recipe_missing_label.modulate = Color(0.56, 0.4, 0.1)
	else:
		recipe_status_value_label.text = "INCOMPLETE"
		recipe_status_value_label.modulate = Color(0.38, 0.29, 0.2)
		recipe_missing_label.modulate = Color(0.38, 0.29, 0.2)

		if active_recipe == "RECIPE_003":
			if not dish_cooked:
				if not radish_prepared or not mushroom_prepared:
					recipe_missing_label.text = "Missing: PREP both ingredients at their required phases."
				elif not ingredients_combined:
					recipe_missing_label.text = "Missing: COMBINE both ingredients exactly on Turn 5."
				elif combination_turn != 5:
					recipe_missing_label.text = "Timing missed: COMBINE must happen on Turn 5."
				else:
					recipe_missing_label.text = "Targets: Radish MATURE and Mushroom RESTED at the Turn 5 COMBINE."
			else:
				recipe_missing_label.text = "Chrono Feast needs the exact Turn 5 combination and 100 quality. REWIND to retry."
		elif active_recipe == "RECIPE_002":
			if not dish_cooked:
				if not radish_prepared and not mushroom_prepared:
					recipe_missing_label.text = "Requirement Missing: Prepare both Radish and Mushroom."
				elif not radish_prepared:
					recipe_missing_label.text = "Requirement Missing: Select and prepare Radish."
				elif not mushroom_prepared:
					recipe_missing_label.text = "Requirement Missing: Select and prepare Mushroom."
				elif not ingredients_combined:
					recipe_missing_label.text = "Requirement Missing: Combine both ingredients before cooking."
				else:
					recipe_missing_label.text = "Target timing: Radish MATURE (T5-6) & Mushroom RESTED (T3-4)."
			else:
				recipe_missing_label.text = "Cooked quality was " + str(dish_quality) + "/100. REWIND to try again."
		else:
			if not dish_cooked:
				if radish_state == "MATURE":
					recipe_missing_label.text = "Radish is MATURE! COOK now."
				else:
					recipe_missing_label.text = "Missing: Radish must be MATURE (current: " + radish_state + ")."
			else:
				recipe_missing_label.text = "Missing: Radish cooked at " + radish_state + " (" + str(dish_quality) + " pts)."

	# Experiment knowledge panel
	if best_quality >= 0:
		best_quality_label.text = "Best Quality: " + str(best_quality) + " (" + best_state + ", T" + str(best_turn) + ")"
	else:
		best_quality_label.text = "Best Quality: None"

	cook_attempts_label.text = "Cook Attempts: " + str(cook_attempts)
	rewinds_used_label.text = "Rewinds Used: " + str(rewinds_used)

	# Update Chef character sprite
	if chef_portrait:
		if run_status == RunStatus.WON:
			chef_portrait.texture = CHEF_TEXTURES["VICTORY"]
		elif run_status == RunStatus.FAILED:
			chef_portrait.texture = CHEF_TEXTURES["FAILURE"]
		else:
			chef_portrait.texture = CHEF_TEXTURES["COOKING"]

	# Update Tutorial UI
	update_tutorial_ui()

	# Button disabled states
	if run_status == RunStatus.WON or run_status == RunStatus.FAILED:
		wait_button.disabled = true
		prep_button.disabled = true
		combine_button.disabled = true
		cook_button.disabled = true
		rewind_button.disabled = true
		commit_button.disabled = true
		retry_button.disabled = false
		recipe_switch_button.disabled = true
	else:
		wait_button.disabled = dish_cooked
		cook_button.disabled = dish_cooked
		recipe_switch_button.disabled = dish_cooked

		# PREP button
		var can_prep_selected = false
		if not dish_cooked:
			if selected_ingredient == "RADISH" and not radish_prepared and radish_state != "OVERCOOKED":
				can_prep_selected = true
			elif selected_ingredient == "MUSHROOM" and not mushroom_prepared and mushroom_state != "OVERCOOKED":
				can_prep_selected = true
		prep_button.disabled = not can_prep_selected

		# COMBINE button
		combine_button.disabled = (
			dish_cooked
			or ingredients_combined
			or not radish_prepared
			or not mushroom_prepared
			or radish_state == "OVERCOOKED"
			or mushroom_state == "OVERCOOKED"
		)

		# REWIND button
		rewind_button.disabled = (chrono_energy <= 0 or timeline.size() <= 1)

		# COMMIT button
		commit_button.disabled = not check_recipe_requirements_met()
		retry_button.disabled = false

	_apply_level_one_tutorial_gate()


func _apply_level_one_tutorial_gate() -> void:
	if not tutorial_active or active_recipe != "RECIPE_001" or run_status != RunStatus.IN_PROGRESS:
		return
	var target_action := _level_one_tutorial_action()
	wait_button.disabled = target_action != "WAIT"
	prep_button.disabled = true
	combine_button.disabled = true
	cook_button.disabled = target_action != "COOK"
	rewind_button.disabled = target_action != "REWIND" or chrono_energy <= 0 or timeline.size() <= 1
	commit_button.disabled = target_action != "COMMIT" or not check_recipe_requirements_met()
	retry_button.disabled = true


func _level_one_tutorial_action() -> String:
	if dish_cooked:
		return "COMMIT" if check_recipe_requirements_met() else "REWIND"
	if radish_state == "OVERCOOKED":
		return "REWIND"
	return "COOK" if radish_state == "MATURE" else "WAIT"


func update_tutorial_ui():
	if not tutorial_panel:
		return

	if not tutorial_active:
		_set_tutorial_pointer(null)
		tutorial_panel.visible = false
		if replay_tutorial_button:
			replay_tutorial_button.visible = true
		return

	tutorial_panel.visible = true
	if replay_tutorial_button:
		replay_tutorial_button.visible = false

	if active_recipe == "RECIPE_001":
		if run_status == RunStatus.FAILED:
			tutorial_step = 4
			tutorial_step_label.text = "LEVEL 1 TUTORIAL • RECOVERY"
			tutorial_text_label.text = "This attempt has ended. Press RETRY to start again, or skip the tutorial."
			milo_tutorial_avatar.texture = MILO_TEXTURES["CONFUSED"]
			_set_tutorial_pointer(retry_button)
		elif dish_cooked:
			if check_recipe_requirements_met():
				tutorial_step = 3
				tutorial_step_label.text = "LEVEL 1 TUTORIAL • STEP 3 OF 3 — COMMIT"
				tutorial_text_label.text = "Perfect! Press COMMIT to complete the recipe."
				milo_tutorial_avatar.texture = MILO_TEXTURES["HAPPY"]
				_set_tutorial_pointer(commit_button)
			else:
				tutorial_step = 4
				tutorial_step_label.text = "LEVEL 1 TUTORIAL • RECOVERY — REWIND"
				tutorial_text_label.text = "Quality is " + str(dish_quality) + ". Press REWIND to restore the previous turn and try again."
				milo_tutorial_avatar.texture = MILO_TEXTURES["CONFUSED"]
				_set_tutorial_pointer(rewind_button)
		elif radish_state == "OVERCOOKED":
			tutorial_step = 4
			tutorial_step_label.text = "LEVEL 1 TUTORIAL • RECOVERY — REWIND"
			tutorial_text_label.text = "Radish is overcooked. Press REWIND to return to the previous turn."
			milo_tutorial_avatar.texture = MILO_TEXTURES["CONFUSED"]
			_set_tutorial_pointer(rewind_button)
		elif radish_state == "MATURE":
			tutorial_step = 2
			tutorial_step_label.text = "LEVEL 1 TUTORIAL • STEP 2 OF 3 — COOK"
			tutorial_text_label.text = "Radish is MATURE. Press COOK to evaluate the recipe."
			milo_tutorial_avatar.texture = MILO_TEXTURES["HAPPY"]
			_set_tutorial_pointer(cook_button)
		else:
			tutorial_step = 1
			tutorial_step_label.text = "LEVEL 1 TUTORIAL • STEP 1 OF 3 — WAIT"
			tutorial_text_label.text = "Radish is " + radish_state + " on Turn " + str(current_turn) + ". Press WAIT until it reaches MATURE."
			milo_tutorial_avatar.texture = MILO_TEXTURES["THINKING"]
			_set_tutorial_pointer(wait_button)
		return

	_set_tutorial_pointer(null)

	# Recipe 002 Step-by-step Interactive Tutorial with Milo
	tutorial_step_label.text = "MILO'S BRIEFING — STEP " + str(tutorial_step) + " OF 5"
	match tutorial_step:
		1:
			tutorial_text_label.text = "MILO: \"Welcome to the kitchen, Chef! Your mission is Double Harvest (100 quality). Ingredients age with WAIT: FRESH (T1-2) -> RESTED (T3-4) -> MATURE (T5-6). WAIT until Mushroom reaches RESTED, then select it and click PREP to lock its phase!\""
			if milo_tutorial_avatar:
				milo_tutorial_avatar.texture = MILO_TEXTURES["NEUTRAL"]
		2:
			tutorial_text_label.text = "MILO: \"Mushroom is phase-locked! Next, WAIT until Radish reaches MATURE, select RADISH, and click PREP to lock it.\""
			if milo_tutorial_avatar:
				milo_tutorial_avatar.texture = MILO_TEXTURES["THINKING"]
		3:
			tutorial_text_label.text = "MILO: \"Both ingredients are prepped at target phases (Mushroom RESTED, Radish MATURE). Now click COMBINE to mix them!\""
			if milo_tutorial_avatar:
				milo_tutorial_avatar.texture = MILO_TEXTURES["HAPPY"]
		4:
			tutorial_text_label.text = "MILO: \"Combined perfectly! Now click COOK to evaluate dish quality.\""
			if milo_tutorial_avatar:
				milo_tutorial_avatar.texture = MILO_TEXTURES["THINKING"]
		5:
			tutorial_text_label.text = "MILO: \"100 Quality achieved! Click COMMIT to finalize your dish and win!\""
			if milo_tutorial_avatar:
				milo_tutorial_avatar.texture = MILO_TEXTURES["HAPPY"]


func _set_tutorial_pointer(target: Control) -> void:
	if not tutorial_arrow:
		return
	if target == null:
		tutorial_arrow.call("clear_target")
	else:
		tutorial_arrow.call("point_to", target)


# =========================================================
# ACCEPTANCE TEST RUNNER (TRIGGERED VIA CHRONO_RUN_TESTS)
# =========================================================

func _run_acceptance_tests():
	print("CHRONO_RUN_TESTS detected. Running acceptance tests...")
	var test_save_existed = FileAccess.file_exists(ProgressionManager.SAVE_PATH)
	var original_test_save = FileAccess.get_file_as_string(ProgressionManager.SAVE_PATH) if test_save_existed else ""
	if test_save_existed:
		assert(ProgressionManager.load_progression(), "SAVE1: existing save loads")
		assert(ProgressionManager.highest_unlocked_level >= 1, "SAVE2: existing progress retained")
	var out_path = ProjectSettings.globalize_path("res://acceptance_results.txt")
	var f = FileAccess.open(out_path, FileAccess.WRITE)
	if f:
		f.store_line("=== P8.1 ACCEPTANCE TESTS START ===")

	# -------------------------------------------------------------
	# Test A & B: Both ingredients display, age independently & store states
	# -------------------------------------------------------------
	reset_attempt()
	assert(current_turn == 1, "A1")
	assert(radish_state == "FRESH" and mushroom_state == "FRESH", "A2")
	_on_wait_pressed() # Turn 2
	assert(radish_state == "FRESH" and mushroom_state == "FRESH", "A3")
	_on_wait_pressed() # Turn 3
	assert(radish_state == "RESTED" and mushroom_state == "RESTED", "A4")
	f.store_line("Test A & B (Display & Independent Aging): PASSED")

	# -------------------------------------------------------------
	# Test C: PREP selects intended ingredient, locks phase, without advancing time
	# -------------------------------------------------------------
	reset_attempt()
	_on_ingredient_selected(0) # Radish
	var turn_before_prep = current_turn
	_on_prep_pressed()
	assert(current_turn == turn_before_prep, "C1")
	assert(radish_prepared == true and mushroom_prepared == false, "C2")
	assert(radish_phase_locked == true and mushroom_phase_locked == false, "C2b")
	assert(timeline_history.back().find("PREP RADISH") != -1, "C3")

	_on_ingredient_selected(1) # Mushroom
	_on_prep_pressed()
	assert(current_turn == turn_before_prep, "C4")
	assert(mushroom_prepared == true, "C5")
	assert(mushroom_phase_locked == true, "C5b")
	assert(timeline_history.back().find("PREP MUSHROOM") != -1, "C6")
	f.store_line("Test C (PREP Select, Phase-Lock & No Time Advance): PASSED")

	# -------------------------------------------------------------
	# Test D: COMBINE blocked until both prepared and valid
	# -------------------------------------------------------------
	reset_attempt()
	assert(combine_button.disabled == true, "D1")
	_on_ingredient_selected(0)
	_on_prep_pressed() # Only Radish prepped
	assert(combine_button.disabled == true, "D2")
	_on_combine_pressed()
	assert(ingredients_combined == false, "D3")
	f.store_line("Test D (COMBINE Blocked Until Prepped): PASSED")

	# -------------------------------------------------------------
	# Test E: Valid combination records both states and turn
	# -------------------------------------------------------------
	_on_ingredient_selected(1)
	_on_prep_pressed() # Now Mushroom prepped
	assert(combine_button.disabled == false, "E1")
	_on_combine_pressed()
	assert(ingredients_combined == true, "E2")
	assert(combination_turn == 1, "E3")
	assert(combined_radish_state == "FRESH" and combined_mushroom_state == "FRESH", "E4")
	assert(timeline_history.back().find("COMBINE") != -1, "E5")
	f.store_line("Test E (Valid Combination Recorded): PASSED")

	# -------------------------------------------------------------
	# Test F: Invalid and duplicate combinations handled safely
	# -------------------------------------------------------------
	var hist_len = timeline_history.size()
	_on_combine_pressed() # Duplicate combine attempt
	assert(timeline_history.size() == hist_len, "F1")
	f.store_line("Test F (Duplicate COMBINE Handled Safely): PASSED")

	# -------------------------------------------------------------
	# Test G: All required actions appear in Timeline History
	# -------------------------------------------------------------
	var has_wait = false
	var has_prep = false
	var has_comb = false
	for entry in timeline_history:
		if entry.find("WAIT") != -1: has_wait = true
		if entry.find("PREP") != -1: has_prep = true
		if entry.find("COMBINE") != -1: has_comb = true
	assert(has_wait and has_prep and has_comb, "G1")
	f.store_line("Test G (Action History Logging): PASSED")

	# -------------------------------------------------------------
	# Test H: REWIND restores both ingredients and flags while keeping energy & knowledge
	# -------------------------------------------------------------
	reset_attempt()
	_on_ingredient_selected(0)
	_on_prep_pressed() # Prep Radish at Turn 1
	_on_ingredient_selected(1)
	_on_prep_pressed() # Prep Mushroom at Turn 1
	_on_combine_pressed() # Combined at Turn 1
	_on_wait_pressed() # Turn 2
	var energy_before = chrono_energy
	var rewinds_used_before = rewinds_used
	_on_rewind_pressed() # Rewind back to Turn 1 combined
	assert(current_turn == 1, "H1")
	assert(chrono_energy == energy_before - 1, "H2")
	assert(rewinds_used == rewinds_used_before + 1, "H3")
	assert(ingredients_combined == true, "H4")
	assert(radish_prepared == true and mushroom_prepared == true, "H5")
	assert(radish_phase_locked == true and mushroom_phase_locked == true, "H6")
	f.store_line("Test H (REWIND Restores Both Ingredients, Locks & Flags): PASSED")

	# -------------------------------------------------------------
	# Test I: COMMIT is blocked until every recipe requirement is satisfied
	# -------------------------------------------------------------
	reset_attempt()
	active_recipe = "RECIPE_002"
	_on_cook_pressed() # Cook Turn 1 FRESH uncombined
	assert(dish_quality < 100, "I1")
	assert(commit_button.disabled == true, "I2")
	_on_commit_pressed()
	assert(run_status != RunStatus.WON, "I3")
	f.store_line("Test I (COMMIT Blocked When Unmet): PASSED")

	# -------------------------------------------------------------
	# Test J: Valid Double Harvest recipe can be cooked, committed and won
	# -------------------------------------------------------------
	reset_attempt()
	active_recipe = "RECIPE_002"
	# Step 1: Wait to Turn 3 (Mushroom RESTED, Radish RESTED)
	_on_wait_pressed() # Turn 2
	_on_wait_pressed() # Turn 3
	assert(mushroom_state == "RESTED", "J1")
	# Step 2: Prep Mushroom at RESTED (locks Mushroom at RESTED)
	_on_ingredient_selected(1)
	_on_prep_pressed()
	assert(mushroom_phase_locked == true, "J1b")
	# Step 3: Advance to Turn 5 (Radish reaches MATURE while Mushroom stays RESTED)
	_on_wait_pressed() # Turn 4
	_on_wait_pressed() # Turn 5
	assert(radish_state == "MATURE", "J2a")
	assert(mushroom_state == "RESTED", "J2b")
	# Step 4: Prep Radish at MATURE (locks Radish at MATURE)
	_on_ingredient_selected(0)
	_on_prep_pressed()
	assert(radish_phase_locked == true, "J2c")
	# Step 5: Combine when both are prepped and at required phases
	_on_combine_pressed()
	assert(ingredients_combined == true, "J2d")
	assert(combined_mushroom_state == "RESTED" and combined_radish_state == "MATURE", "J2e")
	# Step 6: Cook combined dish
	_on_cook_pressed()
	assert(dish_quality == 100, "J3")
	assert(commit_button.disabled == false, "J4")
	_on_commit_pressed()
	assert(run_status == RunStatus.WON, "J5")
	assert(recipe_committed == true, "J6")
	f.store_line("Test J (Double Harvest Valid Cook, Commit & Win): PASSED")

	# -------------------------------------------------------------
	# Test K: RETRY resets both ingredients without erasing persistent history
	# -------------------------------------------------------------
	var prev_hist_size = timeline_history.size()
	var prev_best = best_quality
	_on_retry_pressed()
	assert(current_turn == 1 and radish_state == "FRESH" and mushroom_state == "FRESH", "K1")
	assert(radish_prepared == false and mushroom_prepared == false and ingredients_combined == false, "K2")
	assert(radish_phase_locked == false and mushroom_phase_locked == false, "K2b")
	assert(dish_cooked == false and dish_quality == 0 and recipe_committed == false, "K3")
	assert(best_quality == prev_best, "K4")
	assert(timeline_history.size() > prev_hist_size, "K5")
	f.store_line("Test K (RETRY Resets Both Without Erasing History): PASSED")

	# -------------------------------------------------------------
	# Test L: Recipe 001 Perfect Radish still works and commits
	# -------------------------------------------------------------
	reset_attempt()
	active_recipe = "RECIPE_001"
	_on_wait_pressed() # Turn 2
	_on_wait_pressed() # Turn 3
	_on_wait_pressed() # Turn 4
	_on_wait_pressed() # Turn 5 MATURE
	assert(radish_state == "MATURE", "L1")
	_on_cook_pressed()
	assert(dish_quality == 100, "L2")
	assert(commit_button.disabled == false, "L3")
	_on_commit_pressed()
	assert(run_status == RunStatus.WON, "L4")
	f.store_line("Test L (Recipe 001 Perfect Radish Intact): PASSED")

	# -------------------------------------------------------------
	# Test M: UI Nodes & assets
	# -------------------------------------------------------------
	assert(radish_display != null and mushroom_display != null, "M1")
	assert(prep_button != null and combine_button != null, "M2")
	assert(recipe_switch_button != null, "M3")
	assert(tutorial_panel != null and details_panel != null, "M4")
	f.store_line("Test M (UI Nodes & Asset Integration): PASSED")

	# -------------------------------------------------------------
	# Test N: Tutorial progression, skip & replay controls
	# -------------------------------------------------------------
	reset_attempt()
	active_recipe = "RECIPE_002"
	tutorial_active = true
	tutorial_step = 1
	_on_ingredient_selected(1) # Select Mushroom
	assert(selected_ingredient == "MUSHROOM", "N1")
	assert(radish_prepared == false and mushroom_prepared == false, "N2") # Selection alone changed nothing
	_on_prep_pressed()
	assert(tutorial_step == 2, "N3") # Advanced after Mushroom prepped
	_on_ingredient_selected(0) # Select Radish
	_on_prep_pressed()
	assert(tutorial_step == 3, "N4") # Advanced after Radish prepped
	_on_wait_pressed() # Turn 2
	_on_wait_pressed() # Turn 3
	_on_combine_pressed()
	assert(tutorial_step == 4, "N5") # Advanced after COMBINE
	_on_skip_tutorial_pressed()
	assert(tutorial_active == false and tutorial_panel.visible == false, "N6") # Skip tutorial
	_on_replay_tutorial_pressed()
	assert(tutorial_active == true and tutorial_step == 1 and tutorial_panel.visible == true, "N7") # Replay tutorial
	f.store_line("Test N (Tutorial Progression, Skip & Replay): PASSED")

	# -------------------------------------------------------------
	# Test O: Details panel toggle
	# -------------------------------------------------------------
	assert(details_panel.visible == false, "O1")
	_on_details_toggle_pressed()
	assert(details_panel.visible == true, "O2")
	_on_details_toggle_pressed()
	assert(details_panel.visible == false, "O3")
	f.store_line("Test O (Details Panel Toggle): PASSED")

	# -------------------------------------------------------------
	# Test P: Return to Menu confirmation modal
	# -------------------------------------------------------------
	assert(confirm_menu_modal.visible == false, "P1")
	_on_menu_pressed()
	assert(confirm_menu_modal.visible == true, "P2")
	_on_confirm_cancel_pressed()
	assert(confirm_menu_modal.visible == false, "P3")
	f.store_line("Test P (Return to Menu Confirmation Modal): PASSED")

	# -------------------------------------------------------------
	# Test Q: All P8 scenes and critical nodes exist
	# -------------------------------------------------------------
	assert(ResourceLoader.exists("res://scenes/main_menu.tscn"), "Q1")
	assert(ResourceLoader.exists("res://scenes/story_intro.tscn"), "Q2")
	assert(ResourceLoader.exists("res://scenes/orientation.tscn"), "Q3")
	assert(ResourceLoader.exists("res://assets/ui/chrono_kitchen_logo.png"), "Q4")
	f.store_line("Test Q (P8 Scenes and Logo Asset Exist): PASSED")

	# -------------------------------------------------------------
	# Test R: Phase-Lock Timing Scenario (Mushroom RESTED + Radish MATURE)
	# -------------------------------------------------------------
	reset_attempt()
	active_recipe = "RECIPE_002"
	# Advance to Turn 3 (Mushroom RESTED, Radish RESTED)
	_on_wait_pressed() # Turn 2
	_on_wait_pressed() # Turn 3
	assert(mushroom_state == "RESTED" and radish_state == "RESTED", "R1")
	# Select Mushroom and PREP (locks Mushroom at RESTED without advancing time)
	_on_ingredient_selected(1)
	_on_prep_pressed()
	assert(mushroom_phase_locked == true, "R2")
	assert(mushroom_state == "RESTED", "R3")
	assert(current_turn == 3, "R4")
	# Advance time: WAIT until Radish reaches MATURE (Turn 5)
	_on_wait_pressed() # Turn 4
	assert(mushroom_state == "RESTED", "R5") # Locked: did not advance to MATURE
	assert(radish_state == "RESTED", "R6")
	_on_wait_pressed() # Turn 5
	assert(mushroom_state == "RESTED", "R7") # Still locked at RESTED
	assert(radish_state == "MATURE", "R8") # Radish aged normally to MATURE
	# Select Radish and PREP (locks Radish at MATURE)
	_on_ingredient_selected(0)
	_on_prep_pressed()
	assert(radish_phase_locked == true, "R9")
	assert(radish_state == "MATURE", "R10")
	# Advance one more turn: neither locked ingredient should advance
	_on_wait_pressed() # Turn 6
	assert(mushroom_state == "RESTED", "R11")
	assert(radish_state == "MATURE", "R12")
	# COMBINE and COOK produce 100 quality and COMMIT works
	_on_combine_pressed()
	assert(ingredients_combined == true, "R13")
	_on_cook_pressed()
	assert(dish_quality == 100, "R14")
	assert(commit_button.disabled == false, "R15")
	_on_commit_pressed()
	assert(run_status == RunStatus.WON, "R16")
	f.store_line("Test R (Mushroom RESTED + Radish MATURE Phase-Lock Scenario): PASSED")

	# -------------------------------------------------------------
	# Test S: WAIT advances unlocked ingredients but never advances locked ingredients
	# -------------------------------------------------------------
	reset_attempt()
	# Prep Radish at Turn 1 (locks Radish at FRESH)
	_on_ingredient_selected(0)
	_on_prep_pressed()
	assert(radish_phase_locked == true and radish_state == "FRESH", "S1")
	assert(mushroom_phase_locked == false and mushroom_state == "FRESH", "S2")
	# Advance turns all the way to Turn 7
	for t in range(6):
		_on_wait_pressed()
	assert(current_turn == 7, "S3")
	assert(radish_state == "FRESH", "S4") # Never aged past FRESH
	assert(mushroom_state == "OVERCOOKED", "S5") # Unlocked mushroom aged all the way to OVERCOOKED
	f.store_line("Test S (WAIT Advances Unlocked but Preserves Locked Phase): PASSED")

	# -------------------------------------------------------------
	# Test T: Snapshot / REWIND and RETRY behavior for phase locks
	# -------------------------------------------------------------
	reset_attempt()
	_on_wait_pressed() # Turn 2
	_on_ingredient_selected(1)
	_on_prep_pressed() # Lock Mushroom at FRESH (Turn 2)
	assert(mushroom_phase_locked == true, "T1")
	_on_wait_pressed() # Turn 3
	_on_wait_pressed() # Turn 4
	var pre_rewind_energy = chrono_energy
	_on_rewind_pressed() # Rewind to Turn 3
	assert(mushroom_phase_locked == true and mushroom_state == "FRESH", "T2")
	_on_rewind_pressed() # Rewind to Turn 2 (when prepped/locked)
	assert(mushroom_phase_locked == true and mushroom_state == "FRESH", "T3")
	_on_rewind_pressed() # Rewind to Turn 2 before prep
	assert(mushroom_phase_locked == false and mushroom_prepared == false, "T4")
	assert(chrono_energy == pre_rewind_energy - 3, "T5")
	_on_retry_pressed()
	assert(radish_phase_locked == false and mushroom_phase_locked == false, "T6")
	f.store_line("Test T (Phase Lock REWIND & RETRY Lifecycle): PASSED")

	# -------------------------------------------------------------
	# Test U: P8.1 Asset Integrations and Validation
	# -------------------------------------------------------------
	assert(RADISH_TEXTURES["FRESH"] != null and RADISH_TEXTURES["RESTED"] != null, "U1")
	assert(RADISH_TEXTURES["MATURE"] != null and RADISH_TEXTURES["OVERCOOKED"] != null, "U2")
	assert(MUSHROOM_TEXTURES["FRESH"] != null and MUSHROOM_TEXTURES["RESTED"] != null, "U3")
	assert(MUSHROOM_TEXTURES["MATURE"] != null and MUSHROOM_TEXTURES["OVERCOOKED"] != null, "U4")
	assert(prep_button.icon != null, "U5")
	assert(combine_button.icon != null, "U6")
	assert(wait_button.icon != null, "U7")
	assert(cook_button.icon != null, "U8")
	assert(rewind_button.icon != null, "U9")
	assert(commit_button.icon != null, "U10")
	assert(retry_button.icon != null, "U11")
	assert(confirm_menu_modal.z_index >= 10, "U12")
	assert(chef_portrait != null and chef_portrait.texture != null, "U13")
	assert(CHEF_TEXTURES["COOKING"] != null and CHEF_TEXTURES["VICTORY"] != null and CHEF_TEXTURES["FAILURE"] != null, "U14")
	assert(MILO_TEXTURES["HAPPY"] != null and MILO_TEXTURES["THINKING"] != null and MILO_TEXTURES["WARNING"] != null, "U15")
	f.store_line("Test U (P8.1 Asset Integrations & Icon Bindings): PASSED")

	# -------------------------------------------------------------
	# Test V: Phase 1 Pause Menu & Locking UI
	# -------------------------------------------------------------
	assert(pause_button != null and pause_overlay != null and resume_button != null and pause_menu_button != null, "V1")
	assert(pause_overlay.visible == false, "V2")
	assert(get_tree().paused == false, "V3")
	_on_pause_pressed()
	assert(pause_overlay.visible == true, "V4")
	assert(get_tree().paused == true, "V5")
	_on_resume_pressed()
	assert(pause_overlay.visible == false, "V6")
	assert(get_tree().paused == false, "V7")
	assert(radish_lock_icon != null and mushroom_lock_icon != null, "V8")
	f.store_line("Test V (Phase 1 Pause Menu & Lock Icons): PASSED")

	# -------------------------------------------------------------
	# Test W: Phase 2 Level Management, Progression & Limited Resources
	# -------------------------------------------------------------
	# W1: ProgressionManager starts fresh
	ProgressionManager.reset_to_defaults()
	assert(ProgressionManager.highest_unlocked_level == 1, "W1a")
	assert(ProgressionManager.is_level_unlocked(1) == true, "W1b")
	assert(ProgressionManager.is_level_unlocked(2) == false, "W1c")
	assert(ProgressionManager.is_level_unlocked(3) == false, "W1d")
	assert(ProgressionManager.game_completed == false, "W1e")
	assert(ProgressionManager.completed_levels.is_empty(), "W1f")
	assert(ProgressionManager.best_qualities.is_empty(), "W1g")

	# W2: Level configurations
	var cfg1 = LevelManager.get_level("level_01")
	var cfg2 = LevelManager.get_level("level_02")
	var cfg3 = LevelManager.get_level("level_03")
	assert(cfg1 != null and cfg1.recipe_id == "RECIPE_001" and cfg1.initial_chrono_energy == 3, "W2a")
	assert(cfg2 != null and cfg2.recipe_id == "RECIPE_002" and cfg2.initial_chrono_energy == 3, "W2b")
	assert(cfg3 != null and cfg3.recipe_id == "RECIPE_003" and cfg3.initial_chrono_energy == 1 and cfg3.limited_resources == true, "W2c")

	# W3: Completing Level 1 unlocks Level 2
	ProgressionManager.record_level_completion("level_01", 100)
	assert(ProgressionManager.highest_unlocked_level == 2, "W3a")
	assert(ProgressionManager.is_level_unlocked(2) == true, "W3b")
	assert(ProgressionManager.is_level_unlocked(3) == false, "W3c")
	assert(ProgressionManager.get_best_quality("level_01") == 100, "W3d")

	# W4: Completing Level 2 unlocks Level 3
	ProgressionManager.record_level_completion("level_02", 100)
	assert(ProgressionManager.highest_unlocked_level == 3, "W4a")
	assert(ProgressionManager.is_level_unlocked(3) == true, "W4b")
	assert(ProgressionManager.is_level_completed("level_02") == true, "W4c")

	# W5: Completing Level 3 sets game_completed
	ProgressionManager.record_level_completion("level_03", 100)
	assert(ProgressionManager.game_completed == true, "W5a")
	assert(ProgressionManager.is_level_completed("level_03") == true, "W5b")

	# W6: Save and reload persistence
	assert(ProgressionManager.save_progression() == true, "W6a")
	ProgressionManager.reset_to_defaults()
	assert(ProgressionManager.highest_unlocked_level == 1, "W6b")
	assert(ProgressionManager.load_progression() == true, "W6c")
	assert(ProgressionManager.highest_unlocked_level == 3, "W6d")
	assert(ProgressionManager.game_completed == true, "W6e")
	assert(ProgressionManager.get_best_quality("level_01") == 100, "W6f")
	assert(ProgressionManager.get_best_quality("level_02") == 100, "W6g")

	# W7: Corrupted / invalid save handled safely
	var orig_save_content = FileAccess.get_file_as_string(ProgressionManager.SAVE_PATH)
	var bad_file = FileAccess.open(ProgressionManager.SAVE_PATH, FileAccess.WRITE)
	if bad_file:
		bad_file.store_string("[corrupted garbage !!! non-cfg")
		bad_file.close()
	var load_corrupt_res = ProgressionManager.load_progression()
	# Corrupt load returns false without crashing, maintaining in-memory state
	assert(load_corrupt_res == false, "W7a")
	assert(ProgressionManager.highest_unlocked_level == 3, "W7b")
	# Restore good save
	var restore_file = FileAccess.open(ProgressionManager.SAVE_PATH, FileAccess.WRITE)
	if restore_file:
		restore_file.store_string(orig_save_content)
		restore_file.close()
	ProgressionManager.load_progression()

	# W8: Level 3 Limited Resources solvable simulation
	ProgressionManager.reset_to_defaults()
	ProgressionManager.record_level_completion("level_01", 100)
	ProgressionManager.record_level_completion("level_02", 100)
	LevelManager.set_current_level("level_03")
	_apply_current_level_config()
	reset_attempt()
	assert(chrono_energy == 1, "W8a")
	assert(active_recipe == "RECIPE_003", "W8b")
	# Execute solution path:
	_on_wait_pressed() # T2
	_on_wait_pressed() # T3: Mushroom RESTED, Radish RESTED
	_on_ingredient_selected(1)
	_on_prep_pressed() # Lock Mushroom at RESTED
	_on_wait_pressed() # T4
	_on_wait_pressed() # T5: Radish MATURE
	_on_ingredient_selected(0)
	_on_prep_pressed() # Lock Radish at MATURE
	_on_combine_pressed()
	assert(combination_turn == 5, "W8b2")
	_on_cook_pressed()
	assert(dish_quality == 100, "W8c")
	assert(commit_button.disabled == false, "W8d")
	assert(chrono_energy == 1, "W8e") # 0 rewinds spent, 1 allowed margin
	# Same phases/quality do not satisfy Chrono Feast when combined on another turn.
	combination_turn = 4
	assert(check_recipe_requirements_met() == false, "W8e2")
	combination_turn = 5
	_on_commit_pressed()
	assert(run_status == RunStatus.WON, "W8f")
	assert(ProgressionManager.is_level_completed("level_03") and ProgressionManager.game_completed, "W8f2")
	assert(completion_overlay.visible == true, "W8g")
	assert(completion_next_button.visible == false, "W8h") # No next level after Level 3

	# W9: Level completion modal controls
	_on_completion_replay_pressed()
	assert(completion_overlay.visible == false, "W9a")
	assert(run_status == RunStatus.IN_PROGRESS, "W9b")

	# Restore Level 1 for standard startup
	LevelManager.set_current_level("level_01")
	_apply_current_level_config()
	reset_attempt()

	f.store_line("Test W (Phase 2 Level Progression, Selection & Limited Resources): PASSED")

	# Test X: Safe, confirmed progression reset preserves story intro choice.
	ProgressionManager.intro_completed = true
	var intro_before_reset = ProgressionManager.intro_completed
	ProgressionManager.record_level_completion("level_01", 100)
	ProgressionManager.record_level_completion("level_02", 100)
	ProgressionManager.record_level_completion("level_03", 100)
	assert(ProgressionManager.reset_progression_confirmed(), "X1")
	assert(ProgressionManager.highest_unlocked_level == 1, "X2")
	assert(ProgressionManager.completed_levels.is_empty(), "X3")
	assert(ProgressionManager.best_qualities.is_empty(), "X4")
	assert(ProgressionManager.game_completed == false, "X5")
	assert(ProgressionManager.intro_completed == intro_before_reset, "X6")
	assert(ProgressionManager.load_progression(), "X7")
	assert(ProgressionManager.highest_unlocked_level == 1 and ProgressionManager.completed_levels.is_empty(), "X8")
	f.store_line("Test X (Confirmed Reset, Intro Preserved & Reset Persistence): PASSED")

	f.store_line("=== ALL P8 ACCEPTANCE TESTS PASSED ===")
	f.close()
	# Acceptance tests exercise persistence but leave the developer's save exactly as found.
	if test_save_existed:
		var restore_test_save = FileAccess.open(ProgressionManager.SAVE_PATH, FileAccess.WRITE)
		assert(restore_test_save != null, "SAVE3: existing save can be restored")
		restore_test_save.store_string(original_test_save)
		restore_test_save.close()
		ProgressionManager.load_progression()
	else:
		var generated_save_absolute = ProjectSettings.globalize_path(ProgressionManager.SAVE_PATH)
		if FileAccess.file_exists(ProgressionManager.SAVE_PATH):
			DirAccess.remove_absolute(generated_save_absolute)
	get_tree().quit(0)
