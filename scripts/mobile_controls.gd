extends Control

var move_vector := Vector2.ZERO
var glide_pressed := false
var _jump_queued := false
var _dash_queued := false
var _attack_queued := false
var _touch_roles: Dictionary = {}
var _mouse_role := ""

const JOYSTICK_RADIUS := 76.0
const BUTTON_RADIUS := 43.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_roles[event.index] = _role_at(event.position)
			_apply_role(event.index, event.position)
		else:
			_release_role(event.index)
	elif event is InputEventScreenDrag:
		if _touch_roles.has(event.index):
			_apply_role(event.index, event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_mouse_role = _role_at(event.position)
			_apply_mouse(event.position)
		else:
			_release_mouse()
	elif event is InputEventMouseMotion and _mouse_role != "":
		_apply_mouse(event.position)

func _role_at(pos: Vector2) -> String:
	var size := get_viewport_rect().size
	var stick_center := Vector2(118.0, size.y - 125.0)
	if pos.distance_to(stick_center) <= 112.0 or (pos.x < size.x * 0.38 and pos.y > size.y * 0.48):
		return "stick"
	var jump_center := Vector2(size.x - 82.0, size.y - 116.0)
	var glide_center := Vector2(size.x - 184.0, size.y - 82.0)
	var dash_center := Vector2(size.x - 82.0, size.y - 220.0)
	var attack_center := Vector2(size.x - 184.0, size.y - 220.0)
	if pos.distance_to(jump_center) <= 62.0:
		return "jump"
	if pos.distance_to(glide_center) <= 62.0:
		return "glide"
	if pos.distance_to(dash_center) <= 62.0:
		return "dash"
	if pos.distance_to(attack_center) <= 62.0:
		return "attack"
	return ""

func _apply_role(index: int, pos: Vector2) -> void:
	var role: String = _touch_roles.get(index, "")
	if role == "stick":
		var center := Vector2(118.0, get_viewport_rect().size.y - 125.0)
		move_vector = ((pos - center) / JOYSTICK_RADIUS).limit_length(1.0)
	elif role == "jump":
		_jump_queued = true
	elif role == "glide":
		glide_pressed = true
	elif role == "dash":
		_dash_queued = true
	elif role == "attack":
		_attack_queued = true

func _release_role(index: int) -> void:
	var role: String = _touch_roles.get(index, "")
	if role == "stick":
		move_vector = Vector2.ZERO
	elif role == "glide":
		glide_pressed = false
	_touch_roles.erase(index)

func _apply_mouse(pos: Vector2) -> void:
	if _mouse_role == "stick":
		var center := Vector2(118.0, get_viewport_rect().size.y - 125.0)
		move_vector = ((pos - center) / JOYSTICK_RADIUS).limit_length(1.0)
	elif _mouse_role == "jump":
		_jump_queued = true
	elif _mouse_role == "glide":
		glide_pressed = true
	elif _mouse_role == "dash":
		_dash_queued = true
	elif _mouse_role == "attack":
		_attack_queued = true

func _release_mouse() -> void:
	if _mouse_role == "stick":
		move_vector = Vector2.ZERO
	elif _mouse_role == "glide":
		glide_pressed = false
	_mouse_role = ""

func consume_jump() -> bool:
	var result := _jump_queued
	_jump_queued = false
	return result

func consume_dash() -> bool:
	var result := _dash_queued
	_dash_queued = false
	return result

func consume_attack() -> bool:
	var result := _attack_queued
	_attack_queued = false
	return result

func _draw() -> void:
	var size := get_viewport_rect().size
	var stick := Vector2(118.0, size.y - 125.0)
	draw_circle(stick, JOYSTICK_RADIUS, Color(0.04, 0.08, 0.07, 0.42))
	draw_arc(stick, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.78, 0.91, 0.79, 0.75), 3.0)
	draw_circle(stick + move_vector * 43.0, 29.0, Color(0.72, 0.88, 0.70, 0.8))
	_draw_button(Vector2(size.x - 82.0, size.y - 116.0), "JUMP", Color(0.25, 0.72, 0.42))
	_draw_button(Vector2(size.x - 184.0, size.y - 82.0), "GLIDE", Color(0.24, 0.58, 0.82))
	_draw_button(Vector2(size.x - 82.0, size.y - 220.0), "DASH", Color(0.86, 0.55, 0.20))
	_draw_button(Vector2(size.x - 184.0, size.y - 220.0), "ATTACK", Color(0.82, 0.20, 0.18))

func _draw_button(center: Vector2, label: String, tint: Color) -> void:
	draw_circle(center, BUTTON_RADIUS, Color(tint.r, tint.g, tint.b, 0.78))
	draw_arc(center, BUTTON_RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.9), 3.0)
	draw_string(ThemeDB.fallback_font, center + Vector2(-22, 5), label, HORIZONTAL_ALIGNMENT_CENTER, 48, 13, Color.WHITE)
