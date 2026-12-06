extends Control

@onready var start_button: Button = %StartButton
@onready var settings_button: Button = %SettingsButton
@onready var exit_button: Button = %ExitButton
@onready var reset_progress_button: Button = %ResetProgressButton
@onready var reset_progress_dialog: ConfirmationDialog = %ResetProgressDialog
@onready var settings_modal: PanelContainer = %SettingsModal
@onready var settings_dimmer: ColorRect = %SettingsDimmer
@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value_label: Label = %VolumeValueLabel
@onready var settings_back_button: Button = %SettingsBackButton
@onready var logo_rect: TextureRect = %LogoRect

func _ready():
	AudioManager.play_music("main_menu")
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	reset_progress_button.pressed.connect(_on_reset_progress_pressed)
	reset_progress_dialog.confirmed.connect(_on_reset_progress_confirmed)
	settings_back_button.pressed.connect(_on_settings_back_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)

	volume_slider.set_value_no_signal(AudioManager.get_master_volume_percent())
	volume_value_label.text = str(int(AudioManager.get_master_volume_percent())) + "%"

	if OS.has_environment("CHRONO_RUN_TESTS"):
		_run_menu_tests()

func _on_start_pressed():
	if ProgressionManager.intro_completed:
		get_tree().change_scene_to_file("res://scenes/level_select.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/story_intro.tscn")

func _on_settings_pressed():
	settings_dimmer.visible = true
	settings_modal.visible = true
	settings_back_button.grab_focus()

func _on_settings_back_pressed():
	settings_modal.visible = false
	settings_dimmer.visible = false
	settings_button.grab_focus()

func _unhandled_input(event: InputEvent):
	if settings_modal.visible and event.is_action_pressed("ui_cancel"):
		_on_settings_back_pressed()
		get_viewport().set_input_as_handled()

func _on_volume_changed(val: float):
	volume_value_label.text = str(int(val)) + "%"
	AudioManager.set_master_volume_percent(val)

func _on_exit_pressed():
	get_tree().quit(0)

func _on_reset_progress_pressed():
	reset_progress_dialog.popup_centered()

func _on_reset_progress_confirmed():
	if not ProgressionManager.reset_progression_confirmed():
		push_error("Progress reset failed; the previous save was retained.")

func _run_menu_tests():
	print("Running main menu self-checks...")
	assert(logo_rect != null and logo_rect.texture != null, "Menu: Logo loaded")
	assert(start_button != null and settings_button != null and exit_button != null, "Menu: Buttons exist")
	# Test settings open and close
	_on_settings_pressed()
	assert(settings_modal.visible == true, "Menu: Settings modal opened")
	_on_settings_back_pressed()
	assert(settings_modal.visible == false, "Menu: Settings modal closed")
	var save_before_cancel = FileAccess.get_file_as_string(ProgressionManager.SAVE_PATH) if FileAccess.file_exists(ProgressionManager.SAVE_PATH) else ""
	var unlocked_before_cancel = ProgressionManager.highest_unlocked_level
	var completed_before_cancel = ProgressionManager.completed_levels.duplicate()
	_on_reset_progress_pressed()
	assert(reset_progress_dialog.visible == true, "Menu: Reset confirmation opened")
	reset_progress_dialog.hide()
	assert(ProgressionManager.highest_unlocked_level == unlocked_before_cancel, "Menu: Cancel keeps unlocked progress")
	assert(ProgressionManager.completed_levels == completed_before_cancel, "Menu: Cancel keeps completion records")
	var save_after_cancel = FileAccess.get_file_as_string(ProgressionManager.SAVE_PATH) if FileAccess.file_exists(ProgressionManager.SAVE_PATH) else ""
	assert(save_before_cancel == save_after_cancel, "Menu: Cancel does not change save file")
	print("Main menu checks passed!")
	get_tree().quit(0)
