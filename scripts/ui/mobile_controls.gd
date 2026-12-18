extends Control
class_name MobileControls

var move_vector := Vector2.ZERO
var sprint_pressed := false
var _stick_touch := -1
var _look_touch := -1
var _jump_requested := false
var _interact_requested := false
var _stick_origin := Vector2.ZERO
var _stick_position := Vector2.ZERO

const STICK_RADIUS := 72.0


func _ready() -> void:
	visible = OS.has_feature("mobile")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(visible)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if _inside_stick_area(event.position):
				_stick_touch = event.index
				_stick_origin = event.position
				_stick_position = event.position
				_update_move_vector()
				queue_redraw()
			elif _inside_button_area(event.position):
				_interact_requested = true
			elif _inside_jump_area(event.position):
				_jump_requested = true
		else:
			if event.index == _stick_touch:
				_stick_touch = -1
				move_vector = Vector2.ZERO
				queue_redraw()
			if event.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == _stick_touch:
			_stick_position = event.position
			_update_move_vector()
			queue_redraw()
		elif event.position.x > size.x * 0.38 and event.index != _look_touch:
			_look_touch = event.index


func consume_interaction() -> bool:
	var requested := _interact_requested
	_interact_requested = false
	return requested


func consume_jump() -> bool:
	var requested := _jump_requested
	_jump_requested = false
	return requested


func _update_move_vector() -> void:
	var offset := _stick_position - _stick_origin
	if offset.length() > STICK_RADIUS:
		offset = offset.normalized() * STICK_RADIUS
	move_vector = Vector2(offset.x, offset.y) / STICK_RADIUS


func _inside_stick_area(point: Vector2) -> bool:
	return point.x < size.x * 0.42 and point.y > size.y * 0.48


func _inside_button_area(point: Vector2) -> bool:
	return point.x > size.x * 0.72 and point.y > size.y * 0.62


func _inside_jump_area(point: Vector2) -> bool:
	return point.x > size.x * 0.48 and point.x <= size.x * 0.72 and point.y > size.y * 0.62


func _draw() -> void:
	if not visible:
		return
	var stick_center := _stick_origin if _stick_touch >= 0 else Vector2(106.0, size.y - 112.0)
	var knob_center := _stick_position if _stick_touch >= 0 else stick_center
	draw_circle(stick_center, STICK_RADIUS, Color(0.12, 0.10, 0.09, 0.38))
	draw_arc(stick_center, STICK_RADIUS, 0.0, TAU, 48, Color(0.95, 0.82, 0.62, 0.75), 3.0)
	draw_circle(knob_center, 30.0, Color(0.79, 0.53, 0.31, 0.8))
	var button_center := Vector2(size.x - 96.0, size.y - 105.0)
	draw_circle(button_center, 60.0, Color(0.43, 0.23, 0.16, 0.78))
	draw_arc(button_center, 60.0, 0.0, TAU, 48, Color(0.98, 0.82, 0.62), 3.0)
	draw_string(ThemeDB.fallback_font, button_center + Vector2(-25.0, 7.0), "USE", HORIZONTAL_ALIGNMENT_CENTER, 50.0, 19, Color.WHITE)
	var jump_center := Vector2(size.x - 230.0, size.y - 105.0)
	draw_circle(jump_center, 48.0, Color(0.43, 0.23, 0.16, 0.7))
	draw_arc(jump_center, 48.0, 0.0, TAU, 48, Color(0.98, 0.82, 0.62), 3.0)
	draw_string(ThemeDB.fallback_font, jump_center + Vector2(-29.0, 6.0), "JUMP", HORIZONTAL_ALIGNMENT_CENTER, 58.0, 16, Color.WHITE)
