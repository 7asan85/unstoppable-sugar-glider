extends Node

var player: CharacterBody3D
var camera_pivot: Node3D
var move_touch_id := -1
var look_touch_id := -1
var action_touch_ids: Dictionary = {}
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var look_sensitivity := 0.0045
var joystick_base: ColorRect
var joystick_knob: ColorRect

func setup(target: CharacterBody3D, pivot: Node3D) -> void:
	player = target
	camera_pivot = pivot
	set_process_input(true)
	_build_joystick()
	_build_action_visuals()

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
	joystick_knob.position = Vector2(84, -142)
	joystick_knob.anchor_top = 1.0
	joystick_knob.anchor_bottom = 1.0
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joystick_knob)

func _build_action_visuals() -> void:
	_add_visual_button("JUMP", Vector2(-220, -104))
	_add_visual_button("GLIDE", Vector2(-120, -104))
	_add_visual_button("DASH", Vector2(-170, -204))

func _add_visual_button(caption: String, offset: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(88, 76)
	button.add_theme_font_size_override("font_size", 18)
	button.modulate = Color(1, 1, 1, 0.82)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + 88
	button.offset_bottom = offset.y + 76
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(button)

func _input(event: InputEvent) -> void:
	var view_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			var action := _action_at(event.position, view_size)
			if action != "":
				action_touch_ids[event.index] = action
				player.set_mobile_action(action, true)
			elif event.position.x < view_size.x * 0.48 and event.position.y > view_size.y * 0.42 and move_touch_id == -1:
				move_touch_id = event.index
				move_origin = event.position
				_update_move(event.position)
			elif event.position.x >= view_size.x * 0.48 and event.position.y < view_size.y * 0.72 and look_touch_id == -1:
				look_touch_id = event.index
		else:
			if action_touch_ids.has(event.index):
				player.set_mobile_action(action_touch_ids[event.index], false)
				action_touch_ids.erase(event.index)
			if event.index == move_touch_id:
				move_touch_id = -1
				move_vector = Vector2.ZERO
				joystick_knob.position = Vector2(84, -142)
				player.set_mobile_move(Vector2.ZERO)
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			_update_move(event.position)
		elif event.index == look_touch_id:
			_rotate_camera(event.relative)

func _action_at(pos: Vector2, size: Vector2) -> String:
	if Rect2(Vector2(size.x - 220.0, size.y - 104.0), Vector2(88, 76)).has_point(pos):
		return "jump"
	if Rect2(Vector2(size.x - 120.0, size.y - 104.0), Vector2(88, 76)).has_point(pos):
		return "glide"
	if Rect2(Vector2(size.x - 170.0, size.y - 204.0), Vector2(88, 76)).has_point(pos):
		return "dash"
	return ""

func _update_move(position: Vector2) -> void:
	var delta := position - move_origin
	move_vector = delta.limit_length(58.0) / 58.0
	if is_instance_valid(player):
		player.set_mobile_move(Vector2(move_vector.x, -move_vector.y))
	joystick_knob.position = Vector2(84, -142) + move_vector * 42.0

func _rotate_camera(relative: Vector2) -> void:
	if camera_pivot == null:
		return
	camera_pivot.rotation.y -= relative.x * look_sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - relative.y * look_sensitivity, deg_to_rad(-55.0), deg_to_rad(28.0))
