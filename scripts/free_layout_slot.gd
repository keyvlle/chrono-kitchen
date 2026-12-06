@tool
extends Control

var _child_control: Control

func _ready() -> void:
	_child_control = get_child(0) as Control if get_child_count() > 0 else null
	if _child_control:
		_child_control.minimum_size_changed.connect(update_minimum_size)
		_child_control.visibility_changed.connect(_sync_child_visibility)
	_sync_child_visibility()
	set_process(true)

func _process(_delta: float) -> void:
	_sync_child_visibility()

func _get_minimum_size() -> Vector2:
	if is_instance_valid(_child_control):
		return _child_control.get_combined_minimum_size()
	return Vector2.ZERO

func _sync_child_visibility() -> void:
	if is_instance_valid(_child_control) and visible != _child_control.visible:
		visible = _child_control.visible