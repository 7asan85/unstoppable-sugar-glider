extends CanvasLayer

var player: CharacterBody3D
var camera_pivot: Node3D
var move_touch_id := -1
var look_touch_id := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var look_sensitivity := 0.0045
var joystick_base: ColorRect
var joystick_knob: ColorRect

func setup(target: CharacterBody3D, pivot: Node3D) -> void:
	player = target
	camera_pivot = pivot
	_build_joystick()

func _build_joystick() -> void:
	joystick_base = ColorRect.new()
	joystick_base.color = Color(0.12, 0.20, 0.16, 0.34)
	joystick_base.size = Vector2(142, 142)
	joystick_base.position = Vector2(42, -184)
	joystick_base.anchor_top = 1.0
	joystick_base.anchor_bottom = 1.0
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joystick_base)
	joystick_knob = ColorRect.new()
	joystick_knob.color = Color(0.65, 0.88, 0.72, 0.72)
	joystick_knob.size = Vector2(58, 58)
	joystick_knob.position = Vector2(42, -184) + Vector2(42, 42)
	joystick_knob.anchor_top = 1.0
	joystick_knob.anchor_bottom = 1.0
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joystick_knob)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and event.position.y > get_viewport().get_visible_rect().size.y * 0.42 and move_touch_id == -1:
				move_touch_id = event.index
				move_origin = event.position
				_update_move(event.position)
			elif event.position.x >= get_viewport().get_visible_rect().size.x * 0.48 and event.position.y < get_viewport().get_visible_rect().size.y * 0.72 and look_touch_id == -1:
				look_touch_id = event.index
		else:
			if event.index == move_touch_id:
				move_touch_id = -1
				move_vector = Vector2.ZERO
				joystick_knob.position = Vector2(84, -142)
				_release_movement()
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			_update_move(event.position)
		elif event.index == look_touch_id:
			_rotate_camera(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.position.x >= get_viewport().get_visible_rect().size.x * 0.48 and event.position.y < get_viewport().get_visible_rect().size.y * 0.72:
			look_touch_id = -2
		elif not event.pressed and look_touch_id == -2:
			look_touch_id = -1
	elif event is InputEventMouseMotion and look_touch_id == -2 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_rotate_camera(event.relative)

func _update_move(position: Vector2) -> void:
	var delta := position - move_origin
	move_vector = delta.limit_length(58.0) / 58.0
	var deadzone := 0.18
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_forward")
	Input.action_release("move_back")
	if absf(move_vector.x) > deadzone:
		Input.action_press("move_right" if move_vector.x > 0.0 else "move_left", absf(move_vector.x))
	if absf(move_vector.y) > deadzone:
		Input.action_press("move_back" if move_vector.y > 0.0 else "move_forward", absf(move_vector.y))
	joystick_knob.position = Vector2(42, -184) + Vector2(42, 42) + move_vector * 42.0

func _release_movement() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(action)

func _rotate_camera(relative: Vector2) -> void:
	if camera_pivot == null:
		return
	camera_pivot.rotation.y -= relative.x * look_sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - relative.y * look_sensitivity, deg_to_rad(-55.0), deg_to_rad(28.0))
