extends Node

@export var deadzone := 0.25

func _ready() -> void:
	_bind("left", [KEY_A, KEY_LEFT], -1, JOY_AXIS_LEFT_X, -1.0)
	_bind("right", [KEY_D, KEY_RIGHT], -1, JOY_AXIS_LEFT_X, 1.0)
	_bind("up", [KEY_W, KEY_UP], -1, JOY_AXIS_LEFT_Y, -1.0)
	_bind("down", [KEY_S, KEY_DOWN], -1, JOY_AXIS_LEFT_Y, 1.0)
	_bind("shield", [KEY_SPACE], JOY_BUTTON_A)
	_bind("hint", [KEY_H], JOY_BUTTON_X)
	_bind("view", [KEY_C], JOY_BUTTON_Y)
	_bind("menu", [KEY_ESCAPE], JOY_BUTTON_START)

func _bind(action: String, keys: Array, button := -1, axis := -1, dir := 0.0) -> void:
	InputMap.add_action(action, deadzone)
	var events: Array[InputEvent] = []
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		events.append(e)
	if button >= 0:
		var b := InputEventJoypadButton.new()
		b.button_index = button
		events.append(b)
	if axis >= 0:
		var m := InputEventJoypadMotion.new()
		m.axis = axis
		m.axis_value = dir
		events.append(m)
	for event in events:
		InputMap.action_add_event(action, event)
