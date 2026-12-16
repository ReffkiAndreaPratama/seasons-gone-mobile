extends Control
## Virtual analog joystick for touch screens (Android).
##
## It drives the ui_left / ui_right / ui_up / ui_down actions with analog
## strengths, so the existing player_character.gd movement code keeps working
## without any change. Multi-touch aware: only the finger that started inside
## the joystick area controls it.

signal moved(value: Vector2)

const ACTIONS: Array[StringName] = [&"ui_left", &"ui_right", &"ui_up", &"ui_down"]

@export var max_radius: float = 38.0
@export var dead_zone: float = 0.18
@export var knob_radius: float = 18.0

var _touch_index: int = -1
var _mouse_active: bool = false
var _knob_offset: Vector2 = Vector2.ZERO
var _value: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		if event.index == _touch_index:
			_update_from_position(event.position)
	elif not DisplayServer.is_touchscreen_available():
		# Mouse support helps when testing the build on a desktop.
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _touch_index == -1 and _is_inside(event.position):
				_mouse_active = true
				_update_from_position(event.position)
			elif not event.pressed and _mouse_active:
				_mouse_active = false
				_release()
		elif event is InputEventMouseMotion and _mouse_active:
			_update_from_position(event.position)


## Releases every action and forgets the current touch. Call it before
## pausing or opening a menu.
func cancel() -> void:
	_touch_index = -1
	_mouse_active = false
	_release()


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and _touch_index == -1 and _is_inside(event.position):
		_touch_index = event.index
		_update_from_position(event.position)
	elif not event.pressed and event.index == _touch_index:
		_touch_index = -1
		_release()


func _is_inside(position: Vector2) -> bool:
	return get_global_rect().has_point(position)


func _update_from_position(position: Vector2) -> void:
	var center: Vector2 = get_global_rect().get_center()
	var delta: Vector2 = position - center
	if delta.length() > max_radius:
		delta = delta.normalized() * max_radius
	_knob_offset = delta

	var raw: Vector2 = delta / max_radius
	var length: float = raw.length()
	if length < dead_zone:
		_value = Vector2.ZERO
	else:
		var scaled: float = (length - dead_zone) / (1.0 - dead_zone)
		_value = raw.normalized() * minf(scaled, 1.0)

	_apply_actions()
	moved.emit(_value)
	queue_redraw()


func _apply_actions() -> void:
	_set_action(&"ui_left", maxf(-_value.x, 0.0))
	_set_action(&"ui_right", maxf(_value.x, 0.0))
	_set_action(&"ui_up", maxf(-_value.y, 0.0))
	_set_action(&"ui_down", maxf(_value.y, 0.0))


func _set_action(action: StringName, strength: float) -> void:
	if strength > 0.01:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _release() -> void:
	_knob_offset = Vector2.ZERO
	_value = Vector2.ZERO
	for action in ACTIONS:
		Input.action_release(action)
	moved.emit(_value)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	draw_circle(center, max_radius + 10.0, Color(0.04, 0.07, 0.05, 0.35))
	draw_circle(center, max_radius + 5.0, Color(1.0, 1.0, 1.0, 0.06))
	draw_arc(center, max_radius + 5.0, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.22), 1.5, true)
	draw_circle(center + _knob_offset, knob_radius, Color(0.72, 0.86, 0.62, 0.75))
	draw_arc(center + _knob_offset, knob_radius, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.35), 1.0, true)
