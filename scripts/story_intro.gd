extends Control

@onready var panel_title_label: Label = %PanelTitleLabel
@onready var panel_text_label: Label = %PanelTextLabel
@onready var milo_section: PanelContainer = %MiloSection
@onready var milo_avatar: TextureRect = %MiloAvatar
@onready var milo_text_label: Label = %MiloTextLabel
@onready var back_button: Button = %BackButton
@onready var continue_button: Button = %ContinueButton
@onready var skip_button: Button = %SkipButton

const MILO_TEXTURES = {
	"HAPPY": preload("res://assets/characters/milo/milo_happy.png"),
	"THINKING": preload("res://assets/characters/milo/milo_thinking.png"),
	"WARNING": preload("res://assets/characters/milo/milo_warning.png"),
	"NEUTRAL": preload("res://assets/characters/milo/milo_neutral.png"),
	"CONFUSED": preload("res://assets/characters/milo/milo_confused.png")
}

var current_panel: int = 1
const TOTAL_PANELS: int = 4

const PANELS_DATA = {
	1: {
		"title": "THE STRANGE KITCHEN",
		"text": "You are a wandering chef who has awakened in a mysterious kitchen. Something is wrong: the same day keeps repeating.",
		"has_milo": false,
		"milo_text": "",
		"milo_mood": "NEUTRAL",
		"btn_text": "CONTINUE"
	},
	2: {
		"title": "A DAY THAT REPEATS",
		"text": "Every dish leaves a trace in time. You can rewind to learn from your mistakes, but every rewind consumes Chrono Energy.",
		"has_milo": false,
		"milo_text": "",
		"milo_mood": "THINKING",
		"btn_text": "CONTINUE"
	},
	3: {
		"title": "YOUR NEW ASSISTANT",
		"text": "A small kitchen assistant named Milo flickers to life beside you.\n\n\"Chef, we've tried this recipe many times. The good news is that we can learn from our mistakes.\n\nThis time, let's use our time wisely. We need to prepare the perfect dish before the kitchen repeats the day again.\"",
		"has_milo": true,
		"milo_text": "MILO: \"Let's work together to master time in this kitchen!\"",
		"milo_mood": "HAPPY",
		"btn_text": "CONTINUE"
	},
	4: {
		"title": "YOUR FIRST MISSION: DOUBLE HARVEST",
		"text": "Prepare Radish and Mushroom, combine them at the right time, cook the dish, and commit the recipe.\n\n• Radish must be MATURE when cooked (Turns 5-6).\n• Mushroom must be RESTED when cooked (Turns 3-4).\n• Both ingredients must be prepared.\n• Both ingredients must be successfully combined.\n• Final dish quality must reach 100.\n• COMMIT finalizes a successful dish.",
		"has_milo": true,
		"milo_text": "MILO: \"Follow the recipe requirements closely, Chef!\"",
		"milo_mood": "THINKING",
		"btn_text": "CONTINUE TO ORIENTATION"
	}
}

func _ready():
	AudioManager.play_music("level_selection")
	back_button.pressed.connect(_on_back_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	skip_button.pressed.connect(_on_skip_pressed)
	update_panel_display()

func update_panel_display():
	var data = PANELS_DATA[current_panel]
	panel_title_label.text = data["title"]
	panel_text_label.text = data["text"]
	continue_button.text = data["btn_text"]
	
	if data["has_milo"]:
		milo_section.visible = true
		milo_text_label.text = data["milo_text"]
		var mood = data.get("milo_mood", "HAPPY")
		if milo_avatar and MILO_TEXTURES.has(mood):
			milo_avatar.texture = MILO_TEXTURES[mood]
	else:
		milo_section.visible = false

	# On panel 1, BACK returns to main menu
	back_button.text = "MAIN MENU" if current_panel == 1 else "BACK"

func _on_back_pressed():
	if current_panel > 1:
		current_panel -= 1
		update_panel_display()
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_continue_pressed():
	if current_panel < TOTAL_PANELS:
		current_panel += 1
		update_panel_display()
	else:
		get_tree().change_scene_to_file("res://scenes/orientation.tscn")

func _on_skip_pressed():
	# Skip intro goes to orientation (never directly to gameplay)
	get_tree().change_scene_to_file("res://scenes/orientation.tscn")
