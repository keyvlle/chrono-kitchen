extends Node

const TRACK_PATHS := {
	"main_menu": "res://assets/sound/bgm/MainMenu.mp3",
	"level_selection": "res://assets/sound/bgm/LevelSelection.mp3",
	"gameplay": "res://assets/sound/bgm/Gameplay.mp3"
}
const SETTINGS_PATH := "user://audio_settings.cfg"
const BUTTON_SFX_PATH := "res://assets/sound/sfx/ui_button_click.wav"
const BUTTON_SFX_PLAYER_COUNT := 4
const MUSIC_BUS := "Music"
const SFX_BUS := "SFX"
const SILENT_DB := -80.0

var _player: AudioStreamPlayer
var _button_sfx: AudioStream
var _button_sfx_players: Array[AudioStreamPlayer] = []
var _next_button_sfx_player := 0
var _current_track := ""
var _master_volume_percent := 100.0


func _ready() -> void:
	_ensure_audio_buses()
	get_tree().node_added.connect(_on_scene_node_added)
	call_deferred("_connect_existing_buttons")
	_setup_button_sfx()
	_player = AudioStreamPlayer.new()
	_player.name = "BackgroundMusicPlayer"
	_player.bus = MUSIC_BUS
	add_child(_player)
	_load_volume_setting()
	_apply_master_volume()


func _ensure_audio_buses() -> void:
	var music_bus_index := _get_or_create_bus(MUSIC_BUS)
	_get_or_create_bus(SFX_BUS)
	var leveler := AudioEffectCompressor.new()
	leveler.threshold = -18.0
	leveler.ratio = 2.5
	leveler.gain = 3.0
	leveler.attack_us = 80.0
	leveler.release_ms = 300.0
	AudioServer.add_bus_effect(music_bus_index, leveler)
	var ducking := AudioEffectCompressor.new()
	ducking.threshold = -30.0
	ducking.ratio = 8.0
	ducking.attack_us = 1000.0
	ducking.release_ms = 220.0
	ducking.sidechain = SFX_BUS
	AudioServer.add_bus_effect(music_bus_index, ducking)


func _get_or_create_bus(bus_name: StringName) -> int:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index >= 0:
		return bus_index
	AudioServer.add_bus()
	bus_index = AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, "Master")
	return bus_index


func _setup_button_sfx() -> void:
	_button_sfx = load(BUTTON_SFX_PATH) as AudioStream
	if _button_sfx == null:
		push_warning("Could not load button SFX: %s" % BUTTON_SFX_PATH)
		return

	for index in range(BUTTON_SFX_PLAYER_COUNT):
		var sfx_player := AudioStreamPlayer.new()
		sfx_player.name = "ButtonSFXPlayer%d" % index
		sfx_player.bus = SFX_BUS
		sfx_player.volume_db = 3.0
		add_child(sfx_player)
		_button_sfx_players.append(sfx_player)


func _connect_existing_buttons() -> void:
	_connect_buttons_recursive(get_tree().root)


func _connect_buttons_recursive(node: Node) -> void:
	if node is BaseButton:
		_connect_button_sfx(node)
	for child in node.get_children():
		_connect_buttons_recursive(child)


func _on_scene_node_added(node: Node) -> void:
	if node is BaseButton:
		_connect_button_sfx(node)


func _connect_button_sfx(button: BaseButton) -> void:
	if not button.pressed.is_connected(_play_button_sfx):
		button.pressed.connect(_play_button_sfx)


func _play_button_sfx() -> void:
	if _button_sfx == null or _button_sfx_players.is_empty():
		return
	var player := _button_sfx_players[_next_button_sfx_player]
	_next_button_sfx_player = (_next_button_sfx_player + 1) % _button_sfx_players.size()
	player.stream = _button_sfx
	player.play()

func play_music(track_name: String) -> void:
	if not TRACK_PATHS.has(track_name):
		push_warning("Unknown BGM track: %s" % track_name)
		return
	if _current_track == track_name and _player.playing:
		return

	var stream := load(TRACK_PATHS[track_name]) as AudioStreamMP3
	if stream == null:
		push_error("Could not load BGM track: %s" % TRACK_PATHS[track_name])
		return
	stream.loop = true
	_player.stream = stream
	_current_track = track_name
	_player.play()


func set_master_volume_percent(value: float) -> void:
	_master_volume_percent = clampf(value, 0.0, 100.0)
	_apply_master_volume()
	_save_volume_setting()


func get_master_volume_percent() -> float:
	return _master_volume_percent


func _apply_master_volume() -> void:
	var master_bus_idx := AudioServer.get_bus_index("Master")
	if master_bus_idx < 0:
		return
	var volume_db := SILENT_DB
	if _master_volume_percent > 0.0:
		volume_db = linear_to_db(_master_volume_percent / 100.0)
	AudioServer.set_bus_volume_db(master_bus_idx, volume_db)


func _load_volume_setting() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		_master_volume_percent = clampf(float(config.get_value("audio", "master_volume_percent", 100.0)), 0.0, 100.0)


func _save_volume_setting() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		config = ConfigFile.new()
	config.set_value("audio", "master_volume_percent", _master_volume_percent)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("Could not save audio settings: %s" % error_string(error))



