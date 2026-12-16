extends CharacterBody3D

const RUN_SPEED := 7.0
const GROUND_ACCEL := 34.0
const AIR_ACCEL := 17.0
const JUMP_SPEED := 10.5
const GRAVITY := 22.0
const GLIDE_GRAVITY := 2.8
const GLIDE_MAX_FALL_SPEED := 3.2
const GLIDE_FORWARD_BONUS := 1.5
const DASH_SPEED := 17.0
const DASH_DURATION := 0.30
const TURN_SPEED := 10.0

var health := 3
var in_thermal := false
var is_gliding := false
var controls: Control
var dash_time_left := 0.0
var dash_direction := Vector3.FORWARD

func _physics_process(delta: float) -> void:
	var move_input := Vector2.ZERO
	if is_instance_valid(controls):
		move_input = controls.get("move_vector")
	# Keyboard fallback: up/W is forward, down/S is backward.
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_input.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_input.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_input.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_input.y += 1.0
	move_input = move_input.limit_length(1.0)

	# Screen joystick up (negative Y) maps to world forward (-Z).
	var move_direction := Vector3(move_input.x, 0.0, move_input.y)
	var on_ground := is_on_floor()
	is_gliding = not on_ground and _glide_is_held()

	if move_direction.length() > 0.12 and dash_time_left <= 0.0:
		# The model faces local -Z, so negate X when converting movement to yaw.
		var target_yaw := atan2(-move_direction.x, -move_direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, TURN_SPEED * delta))

	if dash_time_left > 0.0:
		dash_time_left = maxf(0.0, dash_time_left - delta)
		velocity.x = dash_direction.x * DASH_SPEED
		velocity.z = dash_direction.z * DASH_SPEED
	else:
		var acceleration := GROUND_ACCEL if on_ground else AIR_ACCEL
		var target_speed := RUN_SPEED + (GLIDE_FORWARD_BONUS if is_gliding else 0.0)
		velocity.x = move_toward(velocity.x, move_direction.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, move_direction.z * target_speed, acceleration * delta)

	if on_ground:
		if velocity.y < 0.0:
			velocity.y = 0.0
	else:
		if is_gliding:
			velocity.y = maxf(velocity.y - GLIDE_GRAVITY * delta, -GLIDE_MAX_FALL_SPEED)
			if in_thermal:
				velocity.y = minf(velocity.y + 10.0 * delta, 3.5)
		else:
			velocity.y -= GRAVITY * delta

	if _consume_jump() and on_ground:
		velocity.y = JUMP_SPEED
	if _consume_dash() and dash_time_left <= 0.0:
		dash_time_left = DASH_DURATION
		dash_direction = move_direction.normalized() if move_direction.length() > 0.1 else Vector3(0, 0, -1)
		velocity.y = maxf(velocity.y, 2.2)

	move_and_slide()

func _consume_jump() -> bool:
	if is_instance_valid(controls):
		return controls.call("consume_jump")
	return Input.is_key_pressed(KEY_SPACE)

func consume_attack() -> bool:
	if is_instance_valid(controls):
		return controls.call("consume_attack")
	return Input.is_key_pressed(KEY_E)

func _consume_dash() -> bool:
	if is_instance_valid(controls):
		return controls.call("consume_dash")
	return Input.is_key_pressed(KEY_SHIFT)

func _glide_is_held() -> bool:
	if is_instance_valid(controls):
		return bool(controls.get("glide_pressed"))
	return Input.is_key_pressed(KEY_F)

func _process(_delta: float) -> void:
	var rig := get_node_or_null("VisualRig") as Node3D
	if rig == null:
		return
	var t := float(Time.get_ticks_msec()) / 1000.0
	var tail := rig.get_node_or_null("Tail") as Node3D
	var head := rig.get_node_or_null("Head") as Node3D
	if tail:
		tail.rotation.z = sin(t * 1.6) * 0.12
		tail.rotation.x = 0.12 + sin(t * 1.2) * 0.05
	if head:
		head.rotation.x = sin(t * 0.9) * 0.018
	rig.position.y = 0.025 + sin(t * 1.8) * 0.018
