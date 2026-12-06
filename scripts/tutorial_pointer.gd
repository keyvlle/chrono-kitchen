extends Node2D

var target: Control
var _phase := 0.0

const OUTLINE := Color(0.24, 0.17, 0.11, 0.95)
const ARROW_FILL := Color(1.0, 0.76, 0.23, 1.0)


func point_to(control: Control) -> void:
	target = control
	visible = is_instance_valid(target)
	set_process(visible)
	queue_redraw()


func clear_target() -> void:
	target = null
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	if not is_instance_valid(target) or not target.is_visible_in_tree():
		clear_target()
		return
	_phase += delta * 4.5
	var rect := target.get_global_rect()
	global_position = Vector2(rect.get_center().x, rect.position.y - 23.0)
	queue_redraw()


func _draw() -> void:
	var bob := sin(_phase) * 3.0
	var shaft_start := Vector2(0, -15.0 + bob)
	var shaft_end := Vector2(0, 2.0 + bob)
	draw_line(shaft_start, shaft_end, OUTLINE, 8.0, true)
	draw_line(shaft_start, shaft_end, ARROW_FILL, 4.0, true)
	var tip := Vector2(0, 13.0 + bob)
	var arrow := PackedVector2Array([
		Vector2(-9.0, 2.0 + bob),
		Vector2(9.0, 2.0 + bob),
		tip
	])
	draw_colored_polygon(arrow, OUTLINE)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5.0, 3.0 + bob),
		Vector2(5.0, 3.0 + bob),
		tip - Vector2(0, 3.0)
	]), ARROW_FILL)
